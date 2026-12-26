# Cuts the paintings of the places you enter (step 14b, art_source/gemini/places/) or of the events (step 15f,
# art_source/gemini/event_pictures/) into the strips the game shows, in assets/illustrations/places/ or
# assets/illustrations/events/ (tools/cut_place.gd: a 3:1 strip, 1080x360, painted, JPEG).
#
# Usage, from the project folder:   tools\cut_places.ps1            (every place painting)
#                                   tools\cut_places.ps1 town_west,city_west  (only these, comma-separated)
#                                   tools\cut_places.ps1 -Set events          (every event painting)
#
# $Centers keeps where each strip sits (its middle, 0 the top, 1 the bottom; 0.5 if not listed): raise a
# picture whose top is cut (a keep, a banner) by giving it a smaller number. $Names gives the game's name
# to a painting saved under another (a second try kept, say); other tries (town_west_2) are skipped.
param([string[]]$Only = @(), [ValidateSet('places', 'events')][string]$Set = 'places')

$Centers = @{
    # places
    castle_heartlands = 0.4; castle_north = 0.4; castle_south = 0.4; castle_east = 0.45
    city_heartlands = 0.45; town_heartlands = 0.45
    encounter_orcs = 0.42; lair_orc_warcamp = 0.44
    town_desert = 0.42; castle_desert = 0.42; game_over = 0.45
    lair_boar_wallow = 0.41; encounter_boars = 0.47  # step 26: the razorback's ridge and the great boar's crest whole
    encounter_ants = 0.6; lair_ant_hill = 0.51  # step 29: the big ant and the spilled gold; the queen in the tunnel whole
    place_weaponsmith = 0.42; place_armourer = 0.39; place_leatherworker = 0.42; place_bowyer = 0.43  # step 42b: shown slimmer still
    place_church_heartlands = 0.5; place_church_north = 0.48; place_church_west = 0.5; place_church_east = 0.53; place_church_south = 0.48; place_church_desert = 0.49; place_alchemist = 0.52  # step 42c
    tavern_north = 0.52; tavern_west = 0.42; tavern_east = 0.55; tavern_south = 0.58; tavern_desert = 0.58; tavern_heartlands = 0.6  # 2026-12-24: a tavern and a market for every region
    market_north = 0.38; market_west = 0.415; market_east = 0.42; market_south = 0.385; market_desert = 0.395; market_heartlands = 0.44  # shown in a slimmer band, their heads in its middle
    place_goldsmith = 0.435  # step 42d: a shop, shown slimmer still
    place_fighting_pit = 0.54  # step 42f: every head whole in the window's slimmer band, the hawk-headed man's above all
    place_kennel = 0.49; place_inn = 0.55; place_smith = 0.55; place_surgeon = 0.56  # steps 42a, 43a: every head whole, in the windows' slimmer band too
    # events
    kalinov_rumour = 0.43; kalinov_elder = 0.5; kalinov_night_one = 0.56; kalinov_morning = 0.54; kalinov_night_two = 0.45; kalinov_night_three = 0.58; road_wisps = 0.6; road_bog_man = 0.53; camp_sinking = 0.53; camp_bolotnik = 0.52; battle_mire_keeps = 0.53  # step 46d: the map in beer and the hawk's head; all six heads and the company's feet; the hawk on the hill whole
    tavern_bully = 0.42; battle_dying_enemy = 0.6; battle_trophy_banner = 0.46; battle_widow_son = 0.38
    road_gallows_crow = 0.39; town_plague_gates = 0.43; battle_banshee = 0.37; road_leshy = 0.38
    road_nokk = 0.52; camp_alp = 0.455; camp_wild_hunt = 0.455
    town_late_load = 0.62; town_hidden_grain = 0.65; town_two_guilds = 0.45; town_amber_seller = 0.53; road_empty_cart = 0.54
    battle_widow_son_dead = 0.54; town_widow_return_dead = 0.48; return_married_back = 0.58; road_gallows_crow_grave = 0.55; camp_grave_goods = 0.68; town_stolen_silver = 0.57; camp_wild_hunt_rider = 0.5
    camp_rats = 0.57; camp_wet_sack = 0.56; road_empty_cart_alive = 0.53; road_empty_cart_robbers = 0.55; road_farmers_cart = 0.58
    road_smuggler = 0.57; town_hungry_village = 0.62
    road_man_in_ditch_ambush = 0.4; road_man_in_ditch_carter = 0.59; road_nokk_rescue = 0.59
    # 2026-12-24: the second scenes left, and the beasts' four (heads whole in the event window's 620x190 too)
    battle_captive_guide_gully = 0.395; battle_legion_tomb_pay = 0.59; battle_legion_tomb_wakes = 0.6; camp_grave_goods_polisher = 0.437
    town_plague_gates_inside = 0.62; town_sweetheart_wedding = 0.605; town_two_guilds_smashed = 0.608
    road_boginka = 0.58  # the hawk's head and the boots both
    camp_beast_gift = 0.55; road_sheep_gone = 0.62; town_child_beast = 0.585; town_lord_beast = 0.58
}
$Names = @{ lair_wolf_den_snow = 'lair_wolf_den' }

$root = Split-Path $PSScriptRoot -Parent
$src = Join-Path $root $(if ($Set -eq 'events') { 'art_source/gemini/event_pictures' } else { 'art_source/gemini/places' })
$dst = Join-Path $root "assets/illustrations/$Set"
New-Item -ItemType Directory -Force $dst | Out-Null
$todo = @()
foreach ($file in Get-ChildItem $src -File | Where-Object { $_.Extension -in '.jpeg', '.jpg', '.png' }) {
    $name = if ($Names.ContainsKey($file.BaseName)) { $Names[$file.BaseName] } else { $file.BaseName }
    if ($name -match '_\d+$') { continue }  # another try (town_west_2): only through $Names
    if ($Only.Count -gt 0 -and $name -notin $Only -and $file.BaseName -notin $Only) { continue }
    $center = if ($Centers.ContainsKey($name)) { $Centers[$name] } else { 0.5 }
    $todo += "$($file.FullName)@$center"
    $todo += (Join-Path $dst "$name.jpg")
}
if ($todo.Count -eq 0) { Write-Host 'No paintings to cut.'; exit 1 }
$godot = Join-Path $root 'tools/godot/Godot_v4.7.2-stable_win64_console.exe'
& $godot --headless --path $root --script res://tools/cut_place.gd -- @todo 2>&1 | Select-String '->|Could not'
