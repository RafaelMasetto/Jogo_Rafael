# Runs the test suites one after another, each with a time limit, and says plainly how each ended.
#
# Why: headless Godot does not always quit after a script error (a parse error, a bad dictionary key); it waits forever
# with no output, and a session waiting on it looks stuck (the owner, 2026-12-15: "It's been happening a lot").
# This runner stops a suite that runs past its limit (only the Godot it started itself, never another session's),
# prints the script errors it caught and the failed checks, and ends with one line per suite.
#
#   & .\tools\run_tests.ps1                      # all nine, in the order of CLAUDE.md
#   & .\tools\run_tests.ps1 -Suites factions_test,combat_test
#   & .\tools\run_tests.ps1 -TimeoutSec 600      # a slower PC
#   & .\tools\run_tests.ps1 -AtOnce 4            # four side by side, each in a save folder of its own (its own APPDATA), so they cannot clash
#
# Exit code: 0 when every suite passed, 1 otherwise.
param(
    [string[]]$Suites = @("save_roundtrip", "progression_test", "combat_test", "world_test", "factions_test",
        "translation_test", "contracts_test", "battle_input_test", "coop_test"),
    [int]$TimeoutSec = 420,
    [int]$AtOnce = 1
)

# Side by side (step 43d): this script once more for each suite, as jobs, each with an APPDATA of its own: Godot keeps "user://" there.
if ($AtOnce -gt 1 -and $Suites.Count -gt 1) {
    $me = $PSCommandPath
    $jobs = @()
    foreach ($suite in $Suites) {
        while (@($jobs | Where-Object { $_.State -eq "Running" }).Count -ge $AtOnce) { Start-Sleep -Milliseconds 500 }
        $own = Join-Path $env:TEMP "laminas_tests\appdata_$suite"
        New-Item -ItemType Directory -Force $own | Out-Null
        $jobs += Start-Job -Name $suite -ArgumentList $me, $suite, $TimeoutSec, $own -ScriptBlock {
            param($script, $one, $limit, $folder)
            $env:APPDATA = $folder
            $env:LAMINAS_SIDE_BY_SIDE = "1"
            & $script -Suites $one -TimeoutSec $limit
        }
    }
    $jobs | Wait-Job | Out-Null
    $bad = 0
    foreach ($j in $jobs) {
        $said = @(Receive-Job $j) | Where-Object { $_ -ne "" -and $_ -ne "Summary:" -and $_ -notmatch "^  \S+ : " }
        $said | ForEach-Object { Write-Output $_ }
        if (-not ($said -match "TEST: PASSED")) { $bad++ }
        Remove-Job $j
    }
    Write-Output ""
    Write-Output $(if ($bad -eq 0) { "All $($Suites.Count) passed." } else { "$bad of $($Suites.Count) did not pass." })
    exit ([int]($bad -gt 0))
}

$root = Split-Path -Parent $PSScriptRoot
$godot = Join-Path $root "tools\godot\Godot_v4.7.2-stable_win64_console.exe"
if (-not (Test-Path $godot)) { Write-Output "No Godot at $godot (see the README)."; exit 1 }
$logs = Join-Path $env:TEMP "laminas_tests"
New-Item -ItemType Directory -Force $logs | Out-Null

# Another session's Godot running tests at the same time shares the test save folder: say so (never stop it).
$others = Get-CimInstance Win32_Process -Filter "Name LIKE 'Godot%'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -match "res://tests/" }
if ($others -and -not $env:LAMINAS_SIDE_BY_SIDE) {
    Write-Output "Note: another Godot is running tests now (pid $(($others | ForEach-Object ProcessId) -join ', ')); results may clash."
}

$summary = @()
$allPassed = $true
foreach ($suite in $Suites) {
    $out = Join-Path $logs "$suite.out"
    $err = Join-Path $logs "$suite.err"
    $start = Get-Date
    $p = Start-Process -FilePath $godot -ArgumentList "--headless --path `"$root`" res://tests/$suite.tscn" `
        -NoNewWindow -PassThru -RedirectStandardOutput $out -RedirectStandardError $err
    # Wait, but give up at once when Godot says a script failed to load: it would only sit there until the limit.
    $finished = $false
    $broken = $false
    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    while (-not $finished -and (Get-Date) -lt $deadline) {
        $finished = $p.WaitForExit(2000)
        if (-not $finished -and (Select-String -Path $out, $err -Pattern 'Failed to load script|Parse Error|Compile Error' -Quiet -ErrorAction SilentlyContinue)) {
            Start-Sleep -Seconds 3  # let it print the rest
            $finished = $p.HasExited
            $broken = -not $finished
            break
        }
    }
    if (-not $finished) {
        # The console launcher starts the real Godot as a child: stop both, and only these.
        Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)" -ErrorAction SilentlyContinue |
            ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
        Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
    }
    $secs = [int]((Get-Date) - $start).TotalSeconds
    $text = @(Get-Content $out, $err -ErrorAction SilentlyContinue)
    $verdict = $text | Where-Object { $_ -match "TEST: (PASSED|FAILED)" } | Select-Object -Last 1
    $errors = $text | Where-Object { $_ -match "SCRIPT ERROR|Parse Error|Invalid call|Invalid access|Invalid get|Cannot call|Identifier .* not declared" } |
        Select-Object -Unique -First 8
    $failures = $text | Where-Object { $_ -match "^\s+- " } | Select-Object -First 15
    if ($broken) {
        $line = "$suite : STOPPED after ${secs}s: a script did not load (see the error below)"
    } elseif (-not $finished) {
        $line = "$suite : STOPPED after ${TimeoutSec}s with no result (a script error, or a loop)"
    } elseif ($verdict) {
        $line = "$suite : $($verdict.Trim()) in ${secs}s"
    } else {
        $line = "$suite : ENDED WITH NO RESULT in ${secs}s (a script error?)"
    }
    Write-Output $line
    foreach ($l in $errors) { Write-Output "    error: $($l.Trim())" }
    foreach ($l in $failures) { Write-Output "    $($l.Trim())" }
    if (-not ($finished -and $verdict -match "PASSED")) {
        $allPassed = $false
        Write-Output "    (full output: $out)"
    }
    $summary += $line
}
Write-Output ""
Write-Output "Summary:"
$summary | ForEach-Object { Write-Output "  $_" }
exit ([int](-not $allPassed))
