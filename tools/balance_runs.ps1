# Balance runs (step 17e): many standalone battles played by the AI on both sides (--autoplay), for each enemy
# faction and strength, over a few seeds, with the AI using every action of the gear and again as before step 17
# (--plain-ai: the plain blow, the Shield Wall and the War Cry only). Writes one CSV line per battle (the result,
# the rounds, who is left, and how often each action was used, counted from the battle log) and prints a summary
# per faction, strength and mode: the company's wins, the rounds, the enemies left, the actions per battle.
#
# Usage (from the project folder; one battle takes about 7 seconds):
#   powershell -ExecutionPolicy Bypass -File tools\balance_runs.ps1 [-Seeds 6] [-Factions bandits,orcs] [-Strengths 1,2,3] [-CompanyLevel 4] [-CompanySize 8] [-CompanyGear 2] [-Out FILE.csv]
#
# Step 18h: -CompanyLevel N grows the company to level N with its points spent from its pools (--company-level), so the
# trees are tried on both sides; the actions are counted per side from the battle's "ACTIONS:" line (every action used,
# and the passive skills when they act: halt, nobody_gets_past, poison, runs_them_ragged, answered).
#
# Step 23e: -CompanySize N (up to 10, the five backgrounds over again) and -CompanyGear N (every piece N steps up, as bought
# in the market: 1 the middle game's gear, 2 the late game's) make a late company to try the deadly and legendary warbands.
#
# Step 34e: -Terrain K fights on that ground (field, forest, hills, lair or settlement; `--battle-terrain`; on lair ground the
# garrison holds at first), -Hour H at that hour (`--battle-hour`: 22 for night), -NoFog without the fog of war (`--no-fog`),
# to see what the fog changes on the same seeds. Step 35b: -CompanyArmor light|medium|heavy dresses the company in that build
# (`--company-armor`, with -CompanyGear's grade) and turns its armor skills to that branch.
#
# Step 44a: -BandSize stragglers|small|even|large|host makes the enemies as many as a band of that size against this company
# (--band-size; without it, the list as it is, as before warbands scaled).
#
# The battles run one after another (they share the test save folder).

param(
    [int]$Seeds = 6,
    [string[]]$Factions = @("bandits", "orcs", "goblins", "undead", "wolves", "spiders"),
    [int[]]$Strengths = @(1, 2, 3),
    [string[]]$Modes = @("actions", "plain"),
    [int]$CompanyLevel = 1,
    [int]$CompanySize = 0,
    [int]$CompanyGear = 0,
    [string]$BandSize = "",
    [string]$Terrain = "field",
    [int]$Hour = 12,
    [switch]$NoFog,
    [string]$CompanyArmor = "",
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
                $gameArgs = @("--headless", "--fixed-fps", "5", "--path", $root, "res://scenes/battle.tscn", "--", "--lang=en", "--autoplay",
                    "--speed=300", "--fast", "--quit-on-end", "--battle-log", "--seed=$seed", "--enemies=${faction}:$strength",
                    "--save-dir=user://saves_teste")
                if ($mode -eq "plain") { $gameArgs += "--plain-ai" }
                if ($CompanyLevel -gt 1) { $gameArgs += "--company-level=$CompanyLevel" }
                if ($CompanySize -gt 0) { $gameArgs += "--company-size=$CompanySize" }
                if ($CompanyGear -gt 0) { $gameArgs += "--company-gear=$CompanyGear" }
                if ($BandSize -ne "") { $gameArgs += "--band-size=$BandSize" }  # step 44a
                $gameArgs += @("--battle-terrain=$Terrain", "--battle-hour=$Hour")  # step 34e
                if ($NoFog) { $gameArgs += "--no-fog" }
                if ($CompanyArmor -ne "") { $gameArgs += "--company-armor=$CompanyArmor" }  # step 35b
                $text = (& $godot @gameArgs 2>&1 | Out-String)
                $result = [regex]::Match($text, "RESULT: (\w+) \| rounds=(\d+) \| players_alive=(\d+) \| enemies_alive=(\d+)")
                if (-not $result.Success) {
                    Write-Host ("{0,-8} {1} {2,-7} seed {3}: no result" -f $faction, $strength, $mode, $seed)
                    continue
                }
                # Step 19e: how they tired ("FATIGUE: company turns=.. tired=.. exhausted=.. avg=.. peak=.. breaths=.. | enemies ...").
                $fat = @{}
                foreach ($m in [regex]::Matches($text, "(company|enemies) turns=(\d+) tired=(\d+) exhausted=(\d+) avg=([\d.]+) peak=([\d.]+) breaths=(\d+)")) {
                    $fat[$m.Groups[1].Value] = $m
                }
                $tally = [regex]::Match($text, "ACTIONS: company ([^|\r\n]*)\| enemies ([^\r\n]*)")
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
                    c_turns = [int]$fat["company"].Groups[2].Value; c_tired = [int]$fat["company"].Groups[3].Value
                    c_exhausted = [int]$fat["company"].Groups[4].Value; c_avg = [double]$fat["company"].Groups[5].Value
                    c_peak = [double]$fat["company"].Groups[6].Value; c_breaths = [int]$fat["company"].Groups[7].Value
                    e_turns = [int]$fat["enemies"].Groups[2].Value; e_tired = [int]$fat["enemies"].Groups[3].Value
                    e_exhausted = [int]$fat["enemies"].Groups[4].Value; e_avg = [double]$fat["enemies"].Groups[5].Value
                    e_peak = [double]$fat["enemies"].Groups[6].Value; e_breaths = [int]$fat["enemies"].Groups[7].Value
                    actions = (($used.Keys | Sort-Object | ForEach-Object { "$_=$($used[$_])" }) -join ";")
                    ours = $(if ($tally.Success) { $tally.Groups[1].Value.Trim() } else { "" })
                    theirs = $(if ($tally.Success) { $tally.Groups[2].Value.Trim() } else { "" })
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
Write-Host "Fatigue (step 19e) per side: turns begun too tired for the plain blow or exhausted (% of the turns of those"
Write-Host "who tire), the share of the pool spent at a turn's start (average, and the most), breaths caught per battle:"
foreach ($g in ($rows | Group-Object faction, mode)) {
    $line = "{0,-18}" -f $g.Name
    foreach ($side in @("c", "e")) {
        $turns = ($g.Group | Measure-Object "${side}_turns" -Sum).Sum
        $tired = ($g.Group | Measure-Object "${side}_tired" -Sum).Sum
        $exh = ($g.Group | Measure-Object "${side}_exhausted" -Sum).Sum
        $avg = ($g.Group | Measure-Object "${side}_avg" -Average).Average
        $peak = ($g.Group | Measure-Object "${side}_peak" -Average).Average
        $br = ($g.Group | Measure-Object "${side}_breaths" -Average).Average
        $line += "  {0} tired {1,4:N1}% exh {2,4:N1}% avg {3:N2} peak {4:N2} breaths {5,4:N1}" -f @{c = "ours"; e = "theirs"}[$side],
            (100.0 * $tired / [math]::Max(1, $turns)), (100.0 * $exh / [math]::Max(1, $turns)), $avg, $peak, $br
    }
    Write-Host $line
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
foreach ($side in @("ours", "theirs")) {
    Write-Host ""
    Write-Host "Step 18h, every action and passive per battle ($side side, mode 'actions'):"
    $sum = @{}
    foreach ($r in ($rows | Where-Object { $_.mode -eq "actions" })) {
        foreach ($pair in ($r.$side -split ",")) {
            if ($pair -eq "") { continue }
            $kv = $pair -split "="
            $sum[$kv[0]] = [int]$sum[$kv[0]] + [int]$kv[1]
        }
    }
    foreach ($k in ($sum.Keys | Sort-Object { -$sum[$_] })) {
        Write-Host ("  {0,-22} {1,6:N2}" -f $k, ($sum[$k] / [math]::Max(1, $battles)))
    }
}
Write-Host ""
Write-Host "CSV: $Out"

