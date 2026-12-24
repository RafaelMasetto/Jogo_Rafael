<#
.SYNOPSIS
    Takes a screenshot of every game window at each screen shape, in each language, to check in one go
    that nothing overflows or gets cut off.

.DESCRIPTION
    The game lays its interface out on a canvas of at least 1280x720 and scales it to the window, so what
    matters for the layout is the screen's shape and the interface size, not its resolution:

        16x9       1280x720, also stands for 1600x900, 1920x1080 and 2560x1440
        1366x768   the common laptop screen
        16x10      1280x800, also stands for 1920x1200 and 2560x1600
        21x9       1720x720, also stands for 2560x1080 and 3440x1440 (ultrawide)
        16x9_ui70  1280x720 at 70% interface size: the canvas of a big screen with a small interface

    Each picture comes from its own run of the game (--screenshot), using the test saves folder
    (user://saves_teste), so your saves and settings are never touched. At the end it writes index.html
    in the output folder: every window side by side at each shape, to look through in a browser.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\window_shots.ps1

    Every window, every shape, English and Portuguese (about 140 pictures; ten minutes or so).

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\window_shots.ps1 -Shapes 21x9 -Windows map,battle -Languages pt_BR

    Only the map and the battle, on an ultrawide screen, in Portuguese.
#>
param(
    # Where the pictures go (created if missing).
    [string]$Out = (Join-Path $env:TEMP "laminas_window_shots"),
    # Screen shapes to take (see above); all by default.
    [string[]]$Shapes = @(),
    # Windows to take (menu, setup, menu_options, menu_load, map, map_snowfall, map_winter, map_autumn (31a), map_cart and encounter_cart (32b), town_trouble and quest_goods (32c), market_goods (32f), pause, options, save, company, company_misfit (whose armor fits whom), company_away, company_pet, pet, kennel, battle_pets (43a), cage, pet_wild, kennel_wild (43d), town_gate, pet_monster, event_beast (43e), town_fortunes (42e), town_pit, bout, bout_animals (42f), battle_peoples, pet_eagle (43f), company_centaur (45a), battle_centaurs (45c), muster, battle_own (44d), weaponsmith, bowyer (42b), levelup,
    # talents, quest, journal, quest_none, relations, town, town_contracts, market, company_hungry (30b), contract_offer, contract_paid, contract_sign, contract_signed, contract_table, castle, quartermaster,
    # encounter, lair, game_over, event, event_tavern, event_page, event_challenge, event_desertion, event_return, event_old_face, event_hunt, event_peddler, event_result, event_supply (30f-2), battle, battle_mid, battle_close (34-0: close up), battle_night (34d), retreat; tip_standing, tip_glory, tip_stat, tip_battle: the longest tooltips, step 21f; tip_day: the day and the stage, 23a; tip_named: a named piece, 23c; tutorial_map, tutorial_warband, tutorial_signed, tutorial_won, tutorial_town, tutorial_contract: the tips, 39a; tutorial_event, tutorial_goods, tutorial_hurt, help, battle_help: 39c; battle_tip_strike, battle_tip_gear: 39b; setup_players, players, company_players, battle_players: 40a; join: 40d); all by default.
    [string[]]$Windows = @(),
    [string[]]$Languages = @("en", "pt_BR")
)

$root = Split-Path -Parent $PSScriptRoot
$godot = Join-Path $root "tools\godot\Godot_v4.7.2-stable_win64_console.exe"
if (-not (Test-Path $godot)) {
    Write-Error "Godot not found at $godot (see the README: How to play)."
    exit 1
}
New-Item -ItemType Directory -Force -Path $Out | Out-Null
$Out = (Resolve-Path $Out).Path

$allShapes = [ordered]@{
    "16x9"      = @("--window-size=1280x720")
    "1366x768"  = @("--window-size=1366x768")
    "16x10"     = @("--window-size=1280x800")
    "21x9"      = @("--window-size=1720x720")
    "16x9_ui70" = @("--window-size=1280x720", "--ui-scale=0.7")
}
# Name, scene ("" = the main menu), seconds to wait, options.
$world = "--world-seed=7"
$allWindows = @(
    @("menu", "", 2, @()),
    @("setup", "", 2, @("--open-menu=setup")),
    @("menu_options", "", 2, @("--open-menu=options")),
    @("menu_load", "", 2, @("--open-menu=load")),
    @("map", "", 3, @("--new-game", $world)),
    @("map_snowfall", "", 3, @("--new-game", $world, "--day=187")),  # step 31a: the snow creeping south
    @("map_winter", "", 3, @("--new-game", $world, "--day=210")),  # step 31a: midwinter, all white
    @("map_cart", "", 3, @("--new-game", $world, "--cart-attack")),  # step 32b: a merchant's cart robbed near the company
    @("encounter_cart", "", 3, @("--new-game", $world, "--cart-attack", "--open-menu=encounter")),  # step 32b
    @("market_goods", "", 3, @("--new-game", $world, "--stash=amber,amber,wolf_pelts,kings_comb,hide_bundle", "--open-town", "--open-menu=market")),  # step 32f
    @("town_trouble", "", 3, @("--new-game", $world, "--trouble", "--open-town")),  # step 32c: attachments held and burnt, goods asked for
    @("quest_goods", "", 3, @("--new-game", $world, "--trouble", "--open-menu=quest")),  # step 32c
    @("map_autumn", "", 3, @("--new-game", $world, "--day=130")),  # step 31a: the autumn tint
    @("pause", "", 3, @("--new-game", $world, "--open-menu=pause")),
    @("options", "", 3, @("--new-game", $world, "--open-menu=options")),
    @("save", "", 3, @("--new-game", $world, "--open-menu=save")),
    @("company_misfit", "", 3, @("--new-game", $world, "--stash=orc_black_warplate,goblin_shadow_mail,barrow_plate,grave_cap", "--open-menu=company", "--show-tip=StashLine_0")),  # 2026-12-22: whose armor fits whom
    @("company", "", 3, @("--new-game", $world, "--stash=axe,wooden_shield,bone_amulet", "--bag=greatsword,helmet,buckler", "--open-menu=company")),  # step 23h-1: a full bag
    @("levelup", "", 3, @("--new-game", $world, "--grant-xp=800", "--open-menu=company")),
    @("company_pet", "", 3, @("--new-game", $world, "--pets=war_dog,bull_mastiff", "--open-menu=company", "--show-tip=PetLine")),  # step 43a: an animal in the usable-item slot
    @("pet", "", 3, @("--new-game", $world, "--pets=bull_mastiff", "--open-menu=pet")),  # its page
    @("kennel", "", 3, @("--new-game", $world, "--pets=war_dog,bull_mastiff", "--open-town=city", "--open-place=kennel")),
    @("cage", "", 3, @("--new-game", $world, "--cage=full", "--pets=tame_wolf", "--open-menu=company", "--show-tip=PetLine")),  # step 43d: a caged wolf and a piglet, a tamed wolf led
    @("pet_wild", "", 3, @("--new-game", $world, "--pets=tame_wolf:3", "--open-menu=pet")),
    @("kennel_wild", "", 3, @("--new-game", $world, "--cage=full", "--pets=tame_boar", "--open-town=city", "--open-place=kennel")),
    @("town_gate", "", 3, @("--new-game", $world, "--pets=tame_spider,tame_wolf", "--open-town=city", "--show-tip=GateLine")),  # step 43e: who waits outside
    @("pet_monster", "", 3, @("--new-game", $world, "--pets=tame_great_boar:7", "--open-menu=pet")),
    @("event_beast", "", 3, @("--new-game", $world, "--pets=tame_wolf", "--event=town_lord_beast")),
    @("battle_centaurs", "res://scenes/battle.tscn", 20, @("--seed=5", "--company-race=centaur", "--company-gear=2", "--company-level=6", "--autoplay-rounds=3", "--speed=4", "--no-fog", "--battle-zoom=1")),  # step 45c
    @("company_centaur", "", 3, @("--new-game", $world, "--open-menu=company_centaur")),  # step 45a
    @("battle_peoples", "res://scenes/battle.tscn", 22, @("--seed=5", "--pets=mine_badger,white_hound,hunting_eagle,coursers", "--autoplay-rounds=4", "--speed=5", "--no-fog")),  # step 43f
    @("pet_eagle", "", 3, @("--new-game", $world, "--pets=hunting_eagle:7:drop_a_stone", "--open-menu=pet")),
    @("town_pit", "", 3, @("--new-game", $world, "--pets=war_dog", "--open-town=city", "--open-place=fighting_pit")),  # step 42f
    @("bout", "", 14, @("--new-game", $world, "--open-town=city", "--open-place=fighting_pit", "--bout=1")),
    @("bout_animals", "", 14, @("--new-game", $world, "--pets=war_dog", "--open-town=city", "--open-place=fighting_pit", "--bout=3")),
    @("town_fortunes", "", 3, @("--new-game", $world, "--fortunes", "--open-town=city", "--show-tip=Wealth")),  # step 42e: being built, and shut
    @("battle_pets", "res://scenes/battle.tscn", 14, @("--seed=5", "--pets=war_dog,bull_mastiff,war_dog", "--autoplay-rounds=2")),
    @("muster", "", 3, @("--new-game", $world, "--company-size=14", "--pets=war_dog,bull_mastiff", "--open-menu=muster:bandits")),  # step 44d: who fights
    @("battle_own", "res://scenes/battle.tscn", 3, @("--seed=5", "--open-menu=own")),  # step 44d: on their own
    @("weaponsmith", "", 3, @("--new-game", $world, "--open-town=city", "--open-place=weaponsmith")),  # step 42b
    @("bowyer", "", 3, @("--new-game", $world, "--stash=bow,javelin,axe", "--open-town=city", "--open-place=bowyer")),
    @("company_away", "", 3, @("--new-game", $world, "--away=harvest", "--open-menu=company")),
    @("talents", "", 3, @("--new-game", $world, "--grant-xp=800", "--open-menu=skills")),
    @("quest", "", 3, @("--new-game", $world, "--take-contract", "--open-menu=quest")),
    @("journal", "", 3, @("--new-game", $world, "--take-contract=3", "--contract-types=bounty,lair,rescue", "--open-menu=quest")),
    @("town_contracts", "", 3, @("--new-game", $world, "--take-contract=2", "--open-town")),
    @("quest_none", "", 3, @("--new-game", $world, "--open-menu=quest")),
    @("relations", "", 3, @("--new-game", $world, "--glory=420", "--open-menu=relations")),
    @("town", "", 3, @("--new-game", $world, "--open-town")),
    @("tip_standing", "", 3, @("--new-game", $world, "--open-town", "--show-tip=StandingRow")),
    @("tip_glory", "", 3, @("--new-game", $world, "--glory=420", "--open-menu=relations", "--show-tip=GloryHeader")),
    @("tip_day", "", 3, @("--new-game", $world, "--show-tip=DayLabel")),  # step 23a: the stage under the day
    @("tip_named", "", 3, @("--new-game", $world, "--stash=the_last_word,crossbow", "--open-menu=company", "--show-tip=StashLine_0")),  # step 23c: a named piece's story
    @("tip_stat", "", 3, @("--new-game", $world, "--open-menu=company", "--show-tip=Stat_melee_defense")),
    @("tip_battle", "res://scenes/battle.tscn", 14, @("--seed=5", "--autoplay-rounds=3", "--show-tip=Stat_armor")),
    @("market", "", 3, @("--new-game", $world, "--open-town", "--open-menu=market")),
    @("company_hungry", "", 3, @("--new-game", $world, "--hungry=5", "--open-menu=company")),  # step 30b: hunger on the Company screen
    @("contract_offer", "", 3, @("--new-game", $world, "--open-town", "--open-menu=contract_offer")),  # step 28a: the giver's talks
    @("contract_paid", "", 3, @("--new-game", $world, "--open-town", "--open-menu=contract_paid")),
    @("contract_sign", "", 3, @("--new-game", $world, "--open-town", "--open-menu=contract_sign")),  # step 28b: the signing
    @("contract_signed", "", 3, @("--new-game", $world, "--open-town", "--open-menu=contract_signed")),
    @("contract_table", "", 3, @("--new-game", $world, "--open-town", "--open-menu=contract_table")),  # step 28c: the table
    @("castle", "", 3, @("--new-game", $world, "--open-town=castle")),
    @("quartermaster", "", 3, @("--new-game", $world, "--open-town=castle", "--open-menu=market")),
    @("encounter", "", 3, @("--new-game", $world, "--open-menu=encounter:orcs")),
    @("encounter_ambush", "", 3, @("--new-game", $world, "--open-menu=encounter:goblins:caught")),  # step 36c
    @("encounter_seen", "", 3, @("--new-game", $world, "--open-menu=encounter:bandits:seen")),
    @("laid", "", 3, @("--new-game", $world, "--open-menu=laid:orcs")),  # step 36e
    @("battle_placing", "res://scenes/battle.tscn", 8, @("--seed=5", "--ambush=ours", "--battle-terrain=forest", "--enemies=bandits:1")),
    @("watch", "", 3, @("--new-game", $world, "--open-menu=watch")),  # step 36d
    @("encounter_asleep", "", 3, @("--new-game", $world, "--open-menu=encounter:goblins:asleep")),
    @("battle_asleep", "res://scenes/battle.tscn", 8, @("--seed=5", "--camp=asleep", "--battle-hour=23", "--battle-terrain=forest", "--enemies=bandits:1")),
    @("battle_ambush", "res://scenes/battle.tscn", 8, @("--seed=5", "--ambush", "--battle-terrain=forest", "--enemies=bandits:1")),
    @("lair", "", 3, @("--new-game", $world, "--open-menu=lair:undead_barrow")),
    @("game_over", "", 3, @("--new-game", $world, "--open-menu=game_over")),
    @("event", "", 3, @("--new-game", $world, "--event=town_fair")),
    @("event_page", "", 3, @("--new-game", $world, "--event=road_man_in_ditch")),
    @("event_tavern", "", 3, @("--new-game", $world, "--event=tavern_bully")),
    @("event_challenge", "", 3, @("--new-game", $world, "--event=town_challenge")),
    @("event_desertion", "", 3, @("--new-game", $world, "--mood=10", "--event=camp_desertion")),
    @("event_return", "", 3, @("--new-game", $world, "--away=training", "--event=return_training")),
    @("event_old_face", "", 3, @("--new-game", $world, "--away=keep", "--event=town_deserter_back")),
    @("event_hunt", "", 3, @("--new-game", $world, "--event=camp_wild_hunt")),
    @("event_peddler", "", 3, @("--new-game", $world, "--event=road_peddler_amulet")),
    @("event_result", "", 3, @("--new-game", $world, "--event=town_beggar_child", "--event-choice=2")),
    @("event_supply", "", 3, @("--new-game", $world, "--event=road_smuggler")),  # step 30f-2: the longest supply event
    @("tutorial_map", "", 3, @("--new-game", $world, "--tips=map")),  # step 39a: the tips
    @("tutorial_warband", "", 3, @("--new-game", $world, "--tips=warband")),
    @("tutorial_signed", "", 3, @("--new-game", $world, "--take-contract", "--tips=signed")),
    @("tutorial_won", "", 3, @("--new-game", $world, "--tips=won")),
    @("tutorial_town", "", 3, @("--new-game", $world, "--open-town", "--tips=town")),
    @("tutorial_contract", "", 3, @("--new-game", $world, "--open-town", "--open-menu=contract_offer", "--tips=contract")),
    @("tutorial_event", "", 3, @("--new-game", $world, "--event=town_fair", "--tips=event")),  # step 39c: the last ten
    @("tutorial_goods", "", 3, @("--new-game", $world, "--open-town", "--tips=goods")),
    @("tutorial_hurt", "", 3, @("--new-game", $world, "--tips=hurt")),
    @("battle_tip_strike", "res://scenes/battle.tscn", 3, @("--seed=5", "--tips=strike")),  # step 39b
    @("battle_tip_gear", "res://scenes/battle.tscn", 3, @("--seed=5", "--tips=gear")),
    @("help", "", 3, @("--new-game", $world, "--open-menu=help")),
    @("battle_help", "res://scenes/battle.tscn", 3, @("--seed=5", "--open-menu=help")),
    @("battle", "res://scenes/battle.tscn", 2, @("--seed=5", "--mouse=700,330")),
    @("battle_mid", "res://scenes/battle.tscn", 14, @("--seed=5", "--autoplay-rounds=3")),
    @("battle_close", "res://scenes/battle.tscn", 2, @("--seed=5", "--battle-zoom=1", "--mouse=700,330")),  # step 34-0: close up
    @("battle_low", "res://scenes/battle.tscn", 14, @("--seed=5", "--open-menu=lie_low", "--battle-terrain=forest")),  # step 36a
    @("battle_first_blow", "res://scenes/battle.tscn", 14, @("--seed=5", "--open-menu=first_blow", "--battle-terrain=forest")),  # step 36b
    @("battle_night", "res://scenes/battle.tscn", 2, @("--seed=5", "--battle-hour=22", "--mouse=700,330")),  # step 34d: a night battle
    @("setup_players", "", 2, @("--open-menu=setup", "--players=Ana,Beatriz")),  # step 40a: a campaign for two
    @("join", "", 2, @("--open-menu=join")),  # step 40d (the rest of playing online: tools/net_try.ps1 -Cases whole -Shots FOLDER)
    @("players", "", 3, @("--new-game", $world, "--players=Ana,Beatriz", "--open-menu=players")),
    @("company_players", "", 3, @("--new-game", $world, "--players=Ana,Beatriz", "--open-menu=company")),
    @("battle_players", "res://scenes/battle.tscn", 3, @("--seed=5", "--players=Ana,Beatriz")),
    @("retreat", "res://scenes/battle.tscn", 3, @("--seed=5", "--open-menu=retreat")),
    @("battle_keys", "res://scenes/battle.tscn", 3, @("--seed=5", "--open-menu=keys"))
)

$shapeNames = @($allShapes.Keys | Where-Object { $Shapes.Count -eq 0 -or $Shapes -contains $_ })
$windowList = @($allWindows | Where-Object { $Windows.Count -eq 0 -or $Windows -contains $_[0] })
$taken = 0
$failed = @()
$ErrorActionPreference = "Continue"
foreach ($w in $windowList) {
    foreach ($shape in $shapeNames) {
        foreach ($lang in $Languages) {
            $file = Join-Path $Out ("{0}_{1}_{2}.png" -f $w[0], $shape, $lang)
            $gameArgs = @("--path", $root)
            if ($w[1] -ne "") { $gameArgs += $w[1] }
            $gameArgs += @("--", "--lang=$lang", "--save-dir=user://saves_teste", "--screenshot=$file",
                "--screenshot-delay=$($w[2])") + $allShapes[$shape] + $w[3]
            Write-Host ("{0,-12} {1,-10} {2,-6}" -f $w[0], $shape, $lang) -NoNewline
            $log = & $godot @gameArgs 2>&1 | ForEach-Object { "$_" }
            $errors = @($log | Where-Object { $_ -match "SCRIPT ERROR|^ERROR:" })
            if ((Test-Path $file) -and $errors.Count -eq 0) {
                Write-Host " ok"
                $taken++
            } else {
                Write-Host " FAILED"
                $errors | Select-Object -First 3 | ForEach-Object { Write-Host "    $_" }
                $failed += "{0} {1} {2}" -f $w[0], $shape, $lang
            }
        }
    }
}

# A page to look through them: one row per window and language, one column per shape.
$html = @("<!DOCTYPE html><html><head><meta charset='utf-8'><title>Window shots</title><style>",
    "body{background:#1b1510;color:#e8dcc0;font-family:sans-serif;margin:16px}",
    "td{vertical-align:top;padding:4px}img{width:420px;border:1px solid #6a5232}",
    "th{text-align:left;color:#e0b060}</style></head><body><h1>Window shots</h1><table><tr><th></th>")
foreach ($shape in $shapeNames) { $html += "<th>$shape</th>" }
$html += "</tr>"
foreach ($w in $windowList) {
    foreach ($lang in $Languages) {
        $html += "<tr><th>$($w[0])<br>$lang</th>"
        foreach ($shape in $shapeNames) {
            $name = "{0}_{1}_{2}.png" -f $w[0], $shape, $lang
            $html += "<td><a href='$name'><img src='$name' loading='lazy'></a></td>"
        }
        $html += "</tr>"
    }
}
$html += "</table></body></html>"
$index = Join-Path $Out "index.html"
Set-Content -Path $index -Value ($html -join "`n") -Encoding UTF8

Write-Host ""
Write-Host "$taken pictures in $Out"
Write-Host "Open $index to look through them."
if ($failed.Count -gt 0) {
    Write-Host "$($failed.Count) failed: $($failed -join ', ')"
    exit 1
}
