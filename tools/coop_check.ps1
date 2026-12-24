# Step 40c (docs/coop.md): does a battle come out the same on two PCs? What online battles stand on.
#
# On the first PC:   & .\tools\coop_check.ps1 -Record     plays nineteen battles (every people, every way a battle begins, a large one, one with dogs, one with tamed beasts) and
#                                                        writes them into tests\coop_records\; commit and push them.
# On the other PC:   git pull, then & .\tools\coop_check.ps1     plays them again and holds every turn against the first PC's.
#
#   & .\tools\coop_check.ps1 -Battles orcs,ants          only these
#   & .\tools\coop_check.ps1 -Most 2                     how many at once (by default one fewer than the PC's cores, 4 at most)
#
# Several battles are played at once, each by a Godot of its own; they touch no saves. A few minutes at most.
# Exit code: 0 when every battle came out the same, 1 otherwise.
param(
    [switch]$Record,
    [string[]]$Battles = @("ants", "orcs", "goblins", "undead", "spiders", "wolves", "boars", "bandits", "allies", "asleep", "lair",
        "ambushed", "laid", "large", "animals", "tamed", "peoples", "pit", "pit_beasts"),
    [int]$Most = 0,
    [int]$TimeoutSec = 300
)

$root = Split-Path -Parent $PSScriptRoot
$godot = Join-Path $root "tools\godot\Godot_v4.7.2-stable_win64_console.exe"
if (-not (Test-Path $godot)) { Write-Output "No Godot at $godot (see the README)."; exit 1 }
if ($Most -le 0) { $Most = [Math]::Max(1, [Math]::Min(4, [Environment]::ProcessorCount - 1)) }
$logs = Join-Path $env:TEMP "laminas_coop_check"
New-Item -ItemType Directory -Force $logs | Out-Null

$names = @($Battles | ForEach-Object { $_ -split "," })
$queue = New-Object System.Collections.Queue
$names | ForEach-Object { $queue.Enqueue($_) }
$running = @()
$bad = @()
$start = Get-Date
while ($queue.Count -gt 0 -or $running.Count -gt 0) {
    while ($queue.Count -gt 0 -and $running.Count -lt $Most) {
        $name = $queue.Dequeue()
        $out = Join-Path $logs "$name.out"
        $more = if ($Record) { " --record" } else { "" }
        $p = Start-Process -FilePath $godot -ArgumentList "--headless --path `"$root`" res://tests/coop_check.tscn -- --battles=$name$more" `
            -NoNewWindow -PassThru -RedirectStandardOutput $out -RedirectStandardError (Join-Path $logs "$name.err")
        $running += [pscustomobject]@{ Process = $p; Name = $name; Out = $out; Until = (Get-Date).AddSeconds($TimeoutSec) }
    }
    Start-Sleep -Milliseconds 300
    foreach ($r in $running) {
        if (-not $r.Process.HasExited -and (Get-Date) -gt $r.Until) {
            # The console launcher starts the real Godot as a child: stop both, and only these.
            Get-CimInstance Win32_Process -Filter "ParentProcessId=$($r.Process.Id)" -ErrorAction SilentlyContinue |
                ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
            Stop-Process -Id $r.Process.Id -Force -ErrorAction SilentlyContinue
            $r.Process.WaitForExit(3000) | Out-Null
        }
    }
    foreach ($r in @($running | Where-Object { $_.Process.HasExited })) {
        # The verdict and whatever follows it: where a battle came apart is told over several lines.
        $text = @(Get-Content $r.Out -Encoding UTF8 -ErrorAction SilentlyContinue)
        $at = -1
        for ($i = 0; $i -lt $text.Count; $i++) { if ($text[$i] -match "^COOP CHECK") { $at = $i } }
        if ($at -ge 0) { $text[$at..([Math]::Min($text.Count - 1, $at + 8))] | ForEach-Object { Write-Output $_ } }
        else { Write-Output "COOP CHECK $($r.Name): NO RESULT (see $($r.Out))" }
        if ($at -lt 0 -or $text[$at] -notmatch ": (the same|recorded) ") { $bad += $r.Name }
        $running = @($running | Where-Object { $_.Name -ne $r.Name })
    }
}
$secs = [int]((Get-Date) - $start).TotalSeconds
Write-Output ""
if ($bad.Count -gt 0) { Write-Output "$($names.Count - $bad.Count) of $($names.Count) battles in ${secs}s; NOT: $($bad -join ', ')"; exit 1 }
if ($Record) { Write-Output "All $($names.Count) battles recorded in ${secs}s. Commit tests\coop_records\, push, and run this without -Record on the other PC." }
else { Write-Output "All $($names.Count) battles came out the same, turn by turn, in ${secs}s." }
exit 0
