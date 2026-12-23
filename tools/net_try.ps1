# Step 40d (docs/coop.md): two games on this PC playing one company together, through the real windows and a real connection that only
# this PC can reach (tests/net_try.gd). Each case is a captain's game and a friend's; both must be content, and where both
# played a battle to its end, it must be the same battle turn by turn.
#
#   & .\tools\net_try.ps1                          every case, three at a time (about a minute)
#   & .\tools\net_try.ps1 -Cases whole,leaves      only these
#   & .\tools\net_try.ps1 -Cases whole -Shots C:\folder      with windows, and pictures of what each side sees
#
# Neither game touches the saves nor the settings of this PC: each has a user folder of its own, in the temporary folder.
# Exit code: 0 when every case went well, 1 otherwise.
param(
    [string[]]$Cases = @("map", "hands", "whole", "leaves", "apart", "laid", "liar", "taken", "captain", "version", "no"),
    [int]$Most = 3,
    [string]$Shots = "",
    [int]$TimeoutSec = 130
)

$root = Split-Path -Parent $PSScriptRoot
$godot = Join-Path $root "tools\godot\Godot_v4.7.2-stable_win64_console.exe"
if (-not (Test-Path $godot)) { Write-Output "No Godot at $godot (see the README)."; exit 1 }
$logs = Join-Path $env:TEMP "laminas_net_try"
$headless = if ($Shots -eq "") { "--headless " } else { "" }
if ($Shots -ne "") { New-Item -ItemType Directory -Force $Shots | Out-Null }

function Stop-Game($p) {
    # The console launcher starts the real Godot as a child: stop both, and only these.
    if (-not $p.HasExited) {
        Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)" -ErrorAction SilentlyContinue |
            ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
        Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue
    }
}

$names = @($Cases | ForEach-Object { $_ -split "," })
$queue = New-Object System.Collections.Queue
$names | ForEach-Object { $queue.Enqueue($_) }
$running = @()
$bad = @()
$port = Get-Random -Minimum 30000 -Maximum 60000
$appdata = $env:APPDATA
$start = Get-Date
while ($queue.Count -gt 0 -or $running.Count -gt 0) {
    while ($queue.Count -gt 0 -and $running.Count -lt $Most) {
        $case = $queue.Dequeue()
        $port++
        $games = @()
        New-Item -ItemType Directory -Force "$logs\$case" | Out-Null
        Remove-Item "$logs\$case\map.*" -ErrorAction SilentlyContinue
        foreach ($side in @("captain", "friend")) {
            $dir = Join-Path $logs "$case-$side"
            New-Item -ItemType Directory -Force "$dir\appdata" | Out-Null
            $env:APPDATA = "$dir\appdata"
            $more = if ($Shots -ne "") { " --window-size=1280x720 `"--shots=$Shots`"" } else { "" }
            $p = Start-Process -FilePath $godot -ArgumentList "$headless--path `"$root`" res://tests/net_try.tscn -- --side=$side --case=$case --port=$port `"--share=$logs\$case`"$more" `
                -NoNewWindow -PassThru -RedirectStandardOutput "$dir\out.txt" -RedirectStandardError "$dir\err.txt"
            $env:APPDATA = $appdata
            $games += [pscustomobject]@{ Process = $p; Dir = $dir; Side = $side }
        }
        $running += [pscustomobject]@{ Case = $case; Games = $games; Until = (Get-Date).AddSeconds($TimeoutSec) }
    }
    Start-Sleep -Milliseconds 300
    foreach ($r in @($running)) {
        if ((Get-Date) -gt $r.Until) { $r.Games | ForEach-Object { Stop-Game $_.Process } }
        if (@($r.Games | Where-Object { -not $_.Process.HasExited }).Count -gt 0) { continue }
        $well = $true
        $battles = @{}
        foreach ($g in $r.Games) {
            $text = @(Get-Content "$($g.Dir)\out.txt", "$($g.Dir)\err.txt" -Encoding UTF8 -ErrorAction SilentlyContinue)
            $wrong = @($text | Where-Object { $_ -match "^NET .*: FAIL|SCRIPT ERROR|Parse Error|Invalid call|Invalid access" })
            if ($wrong.Count -gt 0 -or -not ($text -match "^NET $($r.Case) $($g.Side): OK")) { $well = $false }
            $wrong | Select-Object -First 8 | ForEach-Object { Write-Output "    $_" }
            $battles[$g.Side] = @($text | Where-Object { $_ -match ": battle " } | ForEach-Object { $_ -replace "^.*: battle ", "" })
        }
        # Every battle the friend saw to its end is one of the captain's, the same turn by turn.
        $strange = @($battles["friend"] | Where-Object { $battles["captain"] -notcontains $_ })
        if ($strange.Count -gt 0) { $well = $false; Write-Output "    not the same battle: friend $($strange -join '; ') | captain $($battles['captain'] -join '; ')" }
        Write-Output "NET $($r.Case): $(if ($well) { 'well' } else { 'NOT WELL (see ' + $logs + ')' }), $(@($battles['friend']).Count) battle(s) the same to the end"
        if (-not $well) { $bad += $r.Case }
        $running = @($running | Where-Object { $_.Case -ne $r.Case })
    }
}
Write-Output ""
$secs = [int]((Get-Date) - $start).TotalSeconds
if ($bad.Count -gt 0) { Write-Output "NOT WELL in ${secs}s: $($bad -join ', ')"; exit 1 }
Write-Output "All $($names.Count) cases went well in ${secs}s."
exit 0
