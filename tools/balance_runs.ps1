# Balance runs (step 17e): many standalone battles played by the AI on both sides (--autoplay), for each enemy
# faction and strength, over a few seeds, with the AI using every action of the gear and again as before step 17
# (--plain-ai: the plain blow, the Shield Wall and the War Cry only). Writes one CSV line per battle (the result,
# the rounds, who is left, and how often each action was used, counted from the battle log) and prints a summary
# per faction, strength and mode: the company's wins, the rounds, the enemies left, the actions per battle.
#
# Usage (from the project folder; one battle takes about 7 seconds):
#   powershell -ExecutionPolicy Bypass -File tools\balance_runs.ps1 [-Seeds 6] [-Factions bandits,orcs] [-Strengths 1,2,3] [-Out FILE.csv]
#
# The battles run one after another (they share the test save folder).

param(
    [int]$Seeds = 6,
    [string[]]$Factions = @("bandits", "orcs", "goblins", "undead", "wolves", "spiders"),
    [int[]]$Strengths = @(1, 2, 3),
    [string[]]$Modes = @("actions", "plain"),
    [string]$Out = (Join-Path $env:TEMP "laminas_balance.csv")
)

$root = Split-Path -Parent $PSScriptRoot
$godot = Join-Path $root "tools\godot\Godot_v4.7.2-stable_win64_console.exe"
# Log lines that mark an action (the attacks log "X uses NAME."; the stances their own line).
$stances = @{ "raises the shield" = "Shield Wall"; "raises the blade" = "Parry"; "levels the spear" = "Spearwall";
    "war cry" = "War Cry" }
$rows = @()
foreach ($faction in $Factions) {
    foreach ($strength in $Strengths) {
        foreach ($mode in $Modes) {
            for ($seed = 1; $seed -le $Seeds; $seed++) {
                $gameArgs = @("--headless", "--path", $root, "res://scenes/battle.tscn", "--", "--lang=en", "--autoplay",
                    "--speed=30", "--quit-on-end", "--battle-log", "--seed=$seed", "--enemies=${faction}:$strength",
                    "--save-dir=user://saves_teste")
                if ($mode -eq "plain") { $gameArgs += "--plain-ai" }
                $text = (& $godot @gameArgs 2>&1 | Out-String)
                $result = [regex]::Match($text, "RESULT: (\w+) \| rounds=(\d+) \| players_alive=(\d+) \| enemies_alive=(\d+)")
                if (-not $result.Success) {
                    Write-Host ("{0,-8} {1} {2,-7} seed {3}: no result" -f $faction, $strength, $mode, $seed)
                    continue
                }
                $used = @{}
                foreach ($m in [regex]::Matches($text, "\| .+? uses (.+?)\.\r?\n")) { $used[$m.Groups[1].Value] = 1 + [int]$used[$m.Groups[1].Value] }
                foreach ($k in $stances.Keys) {
                    $n = ([regex]::Matches($text, [regex]::Escape($k))).Count
                    if ($n -gt 0) { $used[$stances[$k]] = $n }
                }
                $rows += [pscustomobject]@{
                    faction = $faction; strength = $strength; mode = $mode; seed = $seed
                    result = $result.Groups[1].Value; rounds = [int]$result.Groups[2].Value
                    players_alive = [int]$result.Groups[3].Value; enemies_alive = [int]$result.Groups[4].Value
                    actions = (($used.Keys | Sort-Object | ForEach-Object { "$_=$($used[$_])" }) -join ";")
                }
                Write-Host ("{0,-8} {1} {2,-7} seed {3}: {4,-8} rounds {5,2}  ours {6}  theirs {7}" -f $faction, $strength, $mode,
                    $seed, $result.Groups[1].Value, $result.Groups[2].Value, $result.Groups[3].Value, $result.Groups[4].Value)
            }
        }
    }
}
$rows | Export-Csv -Path $Out -NoTypeInformation -Encoding UTF8
Write-Host ""
Write-Host "Summary (wins of the company / battles, average rounds, average enemies left):"
foreach ($g in ($rows | Group-Object faction, strength, mode)) {
    $wins = @($g.Group | Where-Object { $_.result -eq "VICTORY" }).Count
    $rounds = ($g.Group | Measure-Object rounds -Average).Average
    $left = ($g.Group | Measure-Object enemies_alive -Average).Average
    Write-Host ("{0,-24} wins {1}/{2}  rounds {3,5:N1}  enemies left {4,4:N1}" -f $g.Name, $wins, $g.Count, $rounds, $left)
}
Write-Host ""
Write-Host "Actions used per battle (mode 'actions'):"
$totals = @{}
$battles = @($rows | Where-Object { $_.mode -eq "actions" }).Count
foreach ($r in ($rows | Where-Object { $_.mode -eq "actions" })) {
    foreach ($pair in ($r.actions -split ";")) {
        if ($pair -eq "") { continue }
        $kv = $pair -split "="
        $totals[$kv[0]] = [int]$totals[$kv[0]] + [int]$kv[1]
    }
}
foreach ($k in ($totals.Keys | Sort-Object)) {
    Write-Host ("  {0,-16} {1,5:N2}" -f $k, ($totals[$k] / [math]::Max(1, $battles)))
}
Write-Host ""
Write-Host "CSV: $Out"
