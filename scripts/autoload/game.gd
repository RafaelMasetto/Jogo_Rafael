extends Node
## Campaign state.
##
## It is an "autoload" (Project > Project Settings > Globals): it exists all the time,
## even when the scene changes between the world map and a battle. That is why the company,
## the gold and the map are kept here. Use it from any script: Game.gold, Game.company...
##
## Debug options (write them after "--" on the command line):
##   --seed=N             same campaign/battle every time
##   --speed=N            speeds up game time
##   --autoplay           the AI controls your company in battles
##   --auto-travel        on the map, the company hunts the nearest warband on its own
##   --open-town          opens the first town at start
##   --quit-on-end        (standalone battle) quits when the battle ends
##   --quit-after=S       quits after S seconds and prints a summary
##   --screenshot=FILE    saves a screenshot (see --screenshot-delay=S) and quits
##   --new-game           skips the main menu and starts a new campaign
##   --load=SLOT          skips the main menu and loads a save (autosave, slot_1, slot_2, slot_3)
##   --save-dir=FOLDER    uses another save folder (default: user://saves; with --auto-travel: user://saves_teste)
##   --open-menu=WHICH    opens a window at start (for screenshots): pause, save, load,
##                        company, talents (the company's talent tree), quest (the contract window),
##                        market (together with --open-town), retreat (in battle)
##                        or options (in the main menu, or with --new-game on the map)
##   --lang=CODE          plays in that language this time only (en, pt_BR), without changing the setting
##   --retreat-round=N    (with --autoplay) the company retreats on round N of every battle
##   --battle-log         prints the combat log to the console (for tests)
##   --autoplay-rounds=N  the AI plays for the company only in the first N rounds (for screenshots)
##   --mouse=X,Y          puts the mouse at that screen point before the screenshot (see --screenshot)
##   --world=PRESET       world preset for new campaigns: small, medium (default), large,
##                        frozen_north, civilized, wild_lands
##   --world-seed=N       generates the same world every time (like --seed, for the map only)
##   --houses=N           number of noble houses in new worlds
##   --enemies=FACTION[:TIER]  (standalone battle) fights that faction (bandits, orcs, goblins,
##                        undead, wolves, spiders) at that strength (0-3; default 2)
##   --map-zoom=Z         the world map starts at zoom Z (0.5, 1 or 2; for screenshots)
##   --map-focus=X,Y      the world map camera starts on that cell and stays there (for screenshots)
##   --battle-climate=C   (standalone battle) temperate, snow or desert ground
##   --battle-terrain=K   (standalone battle) field, forest, hills or lair
##   --window-size=WxH    opens a window of that size this time only (to test screen sizes; see
##                        tools/window_shots.ps1), ignoring the saved display settings
##   --ui-scale=F         interface size this time only (1, 0.9, 0.8 or 0.7; see DisplaySettings)
##   --grant-xp=N         a new campaign starts with N XP for every mercenary (for testers and
##                        screenshots of level-ups and the talent tree; 450 XP = level 4)
##   --take-contract      a new campaign starts with the starting settlement's contract taken
##                        (for testers and screenshots of the contract window)

signal log_added(text: String)

const MENU_SCENE := "res://scenes/main_menu.tscn"
const WORLD_SCENE := "res://scenes/world_map.tscn"
const BATTLE_SCENE := "res://scenes/battle.tscn"
const MAX_COMPANY := 10
const START_GOLD := 350
const START_COMPANY := ["swordsman", "swordsman", "spearman", "archer"]
## Fraction of max health recovered per day (traveling / camping).
const HEAL_PER_DAY := 0.2
const HEAL_PER_DAY_CAMPING := 0.4
## Inn cost per wounded mercenary.
const REST_COST_PER_WOUNDED := 6
## The fewest and the most days a contract allows (see contract_days).
const CONTRACT_MIN_DAYS := 4
const CONTRACT_MAX_DAYS := 10

var rng := RandomNumberGenerator.new()
var world: WorldState = null
var company: Array = []
## Stash: stored items (ids from GameData.WEAPONS / ARMORS) that nobody is using.
var stash: Array = []
var gold := 0
var time_days := 1.25
var contract: Dictionary = {}
var log_lines: Array = []
var pending_battle: Dictionary = {}
var encounter_grace := 0.0
var game_over := false
var battles_won := 0

var debug_seed := -1
var autoplay := false
var auto_travel := false
var open_town := false
var quit_on_end := false
var screenshot_path := ""
var screenshot_delay := 1.5
var start_new_game := false
var start_load_slot := ""
var open_menu := ""
var debug_retreat_round := 0
var print_battle_log := false
var autoplay_rounds := 0
## --mouse=X,Y: the battle pretends the mouse is there (to capture the tooltips).
var screenshot_mouse := Vector2(-1, -1)
## --world=, --world-seed=, --houses=: the world of new campaigns started without the setup screen.
var debug_world_preset := "medium"
var debug_world_seed := 0
var debug_houses := -1
var debug_enemy_faction := ""
var debug_enemy_tier := 2
## --map-zoom=Z: the world map starts at this zoom (0.5 shows a whole small map; for screenshots).
var debug_map_zoom := 0.0
## --map-focus=X,Y: the world map camera starts on this cell instead of following the company.
var debug_map_focus := Vector2i(-1, -1)
## --battle-climate=C, --battle-terrain=K: the standalone battle's battlefield (for screenshots).
var debug_battle_climate := "temperate"
var debug_battle_terrain := "field"
## --grant-xp=N: XP every mercenary of a new campaign starts with.
var debug_grant_xp := 0
## --take-contract: a new campaign starts with the starting settlement's contract taken.
var debug_take_contract := false


func _ready() -> void:
	var quit_after := 0.0
	var save_dir_given := false
	Loc.load_language()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--lang="):
			Loc.set_language(arg.get_slice("=", 1), false)
		elif arg == "--autoplay":
			autoplay = true
		elif arg == "--auto-travel":
			auto_travel = true
		elif arg == "--open-town":
			open_town = true
		elif arg == "--quit-on-end":
			quit_on_end = true
		elif arg == "--new-game":
			start_new_game = true
		elif arg.begins_with("--load="):
			start_load_slot = arg.get_slice("=", 1)
		elif arg.begins_with("--open-menu="):
			open_menu = arg.get_slice("=", 1)
		elif arg.begins_with("--save-dir="):
			SaveSystem.save_dir = arg.get_slice("=", 1)
			save_dir_given = true
		elif arg.begins_with("--autoplay-rounds="):
			autoplay_rounds = int(arg.get_slice("=", 1))
		elif arg.begins_with("--mouse="):
			var xy := arg.get_slice("=", 1).split(",")
			if xy.size() == 2:
				screenshot_mouse = Vector2(float(xy[0]), float(xy[1]))
		elif arg == "--battle-log":
			print_battle_log = true
		elif arg.begins_with("--world="):
			debug_world_preset = arg.get_slice("=", 1)
		elif arg.begins_with("--grant-xp="):
			debug_grant_xp = maxi(0, int(arg.get_slice("=", 1)))
		elif arg == "--take-contract":
			debug_take_contract = true
		elif arg.begins_with("--world-seed="):
			debug_world_seed = int(arg.get_slice("=", 1))
		elif arg.begins_with("--houses="):
			debug_houses = int(arg.get_slice("=", 1))
		elif arg.begins_with("--enemies="):
			var spec := arg.get_slice("=", 1)
			debug_enemy_faction = spec.get_slice(":", 0)
			if spec.contains(":"):
				debug_enemy_tier = int(spec.get_slice(":", 1))
		elif arg.begins_with("--map-zoom="):
			debug_map_zoom = float(arg.get_slice("=", 1))
		elif arg.begins_with("--map-focus="):
			var cell := arg.get_slice("=", 1).split(",")
			if cell.size() == 2:
				debug_map_focus = Vector2i(int(cell[0]), int(cell[1]))
		elif arg.begins_with("--battle-climate="):
			debug_battle_climate = arg.get_slice("=", 1)
		elif arg.begins_with("--battle-terrain="):
			debug_battle_terrain = arg.get_slice("=", 1)
		elif arg.begins_with("--retreat-round="):
			debug_retreat_round = int(arg.get_slice("=", 1))
		elif arg.begins_with("--seed="):
			debug_seed = int(arg.get_slice("=", 1))
		elif arg.begins_with("--speed="):
			Engine.time_scale = float(arg.get_slice("=", 1))
		elif arg.begins_with("--screenshot="):
			screenshot_path = arg.get_slice("=", 1)
		elif arg.begins_with("--screenshot-delay="):
			screenshot_delay = float(arg.get_slice("=", 1))
		elif arg.begins_with("--quit-after="):
			quit_after = float(arg.get_slice("=", 1))
		elif arg.begins_with("--window-size="):
			DisplaySettings.forced_size = DisplaySettings.parse_size(arg.get_slice("=", 1))
		elif arg.begins_with("--ui-scale="):
			DisplaySettings.forced_ui_scale = float(arg.get_slice("=", 1))
	# The test robot must never overwrite the saves of whoever is playing.
	if auto_travel and not save_dir_given:
		SaveSystem.save_dir = "user://saves_teste"
	# Window mode, size and interface size. Screenshot runs keep a plain 1280x720 window unless a test
	# option asks for another size, so their pictures can be compared.
	if screenshot_path == "":
		DisplaySettings.load_and_apply()
	elif DisplaySettings.forced_size != Vector2i.ZERO:
		DisplaySettings.apply()
	elif DisplaySettings.forced_ui_scale > 0.0:
		DisplaySettings.apply_ui_scale()
	# Dragging the window bigger or smaller changes the smallest interface size it allows.
	get_tree().root.size_changed.connect(DisplaySettings.apply_ui_scale)
	if screenshot_path != "":
		_take_screenshot_later()
	if quit_after > 0.0:
		get_tree().create_timer(quit_after, true, false, true).timeout.connect(_quit_with_summary)



# ------------------------------------------------------------------ campaign

## Starts a new campaign in a world made from "settings" (null: the --world flags or the Medium preset).
## A fixed seed in the settings (or --seed) gives the same world every time.
func new_campaign(settings: WorldSettings = null) -> void:
	if settings == null:
		settings = debug_world_settings()
	if settings.world_seed > 0:
		rng.seed = settings.world_seed
	elif debug_seed >= 0:
		rng.seed = debug_seed
	else:
		rng.randomize()
	world = WorldState.new()
	world.generate(rng, settings)
	company.clear()
	for class_id in START_COMPANY:
		company.append(Combatant.create(class_id, rng, false))
	if debug_grant_xp > 0:
		# Its own dice, so the world and the company stay the same as without the flag.
		var dice := RandomNumberGenerator.new()
		dice.seed = hash([rng.seed, "grant_xp"])
		for m in company:
			m.gain_xp(debug_grant_xp, dice)
	stash.clear()
	gold = START_GOLD
	time_days = 1.25
	contract = {}
	log_lines.clear()
	pending_battle = {}
	encounter_grace = 0.0
	game_over = false
	battles_won = 0
	add_log(tr("The company sets out from %s in search of fortune.") % world.towns[0].display_name)
	if debug_take_contract and not world.towns.is_empty():
		# No dice are rolled here, so the world and the company stay the same as without the flag.
		_refresh_contract_offer(world.towns[0])
		accept_contract(world.towns[0])
	autosave()


## World settings from the --world, --world-seed and --houses flags (Medium by default).
func debug_world_settings() -> WorldSettings:
	var s := WorldSettings.from_preset(debug_world_preset)
	if debug_world_seed > 0:
		s.world_seed = debug_world_seed
	if debug_houses >= 0:
		s.houses = debug_houses
		s.castles = maxi(s.castles, debug_houses)
	s.clamp_values()
	return s


func add_log(text: String) -> void:
	var line := "[color=#9a8a70]%s[/color]  %s" % [tr("Day %d") % day(), text]
	log_lines.append(line)
	if log_lines.size() > 200:
		log_lines.pop_front()
	log_added.emit(line)


func day() -> int:
	return floori(time_days)


func hour() -> int:
	return floori(fposmod(time_days, 1.0) * 24.0)


func period_name() -> String:
	var h := hour()
	if h < 5:
		return tr("before dawn")
	if h < 12:
		return tr("morning")
	if h < 18:
		return tr("afternoon")
	if h < 21:
		return tr("evening")
	return tr("night")


func total_wages() -> int:
	var total := 0
	for m in company:
		total += m.wage
	return total


func wounded_count() -> int:
	var n := 0
	for m in company:
		if m.hp < m.max_hp:
			n += 1
	return n


## Makes time pass: heals the wounded, pays wages on each new day
## and lets the world spawn new warbands.
func advance_time(dd: float, camping: bool) -> void:
	var old_day := day()
	time_days += dd
	encounter_grace = maxf(0.0, encounter_grace - dd)
	var rate := HEAL_PER_DAY_CAMPING if camping else HEAL_PER_DAY
	for m in company:
		var merc: Combatant = m
		if merc.hp >= merc.max_hp:
			merc.heal_buffer = 0.0
			continue
		merc.heal_buffer += merc.max_hp * rate * dd
		var whole := floori(merc.heal_buffer)
		if whole > 0:
			merc.hp = mini(merc.max_hp, merc.hp + whole)
			merc.heal_buffer -= whole
	# Injuries heal with time (twice as fast when camping).
	for m in company:
		var merc: Combatant = m
		for healed in merc.tick_injuries(dd * (2.0 if camping else 1.0)):
			add_log(tr("%s has recovered: %s.") % [merc.display_name, healed])
	for d in range(old_day + 1, day() + 1):
		_pay_wages(d)
	if world != null:
		world.update_spawns(time_days, rng)
	if day() > old_day:
		if world != null:
			_check_contract()
		autosave()


func _pay_wages(on_day: int) -> void:
	if company.is_empty():
		return
	var total := total_wages()
	if gold >= total:
		gold -= total
		add_log(tr("Wages for day %d paid: %d gold.") % [on_day, total])
		return
	gold = 0
	var deserter: Combatant = company[rng.randi() % company.size()]
	company.erase(deserter)
	add_log("[color=#ff8a70]%s[/color]" % tr("No gold for wages! %s deserted the company.") % deserter.display_name)
	if company.is_empty():
		game_over = true


# ------------------------------------------------------------------ towns

func visit_town(town: Town) -> void:
	if day() - town.recruits_day >= 3:
		town.refresh_recruits(rng, day())
	if day() - town.market_day >= 3:
		town.refresh_market(rng, day())
	_refresh_contract_offer(town)
	autosave()


func hire(town: Town, index: int) -> void:
	if index < 0 or index >= town.recruits.size():
		return
	var recruit: Combatant = town.recruits[index]
	if gold < recruit.hire_price or company.size() >= MAX_COMPANY:
		return
	gold -= recruit.hire_price
	company.append(recruit)
	town.recruits.remove_at(index)
	add_log(tr("%s (%s) joined the company for %d gold.") % [recruit.display_name, recruit.full_title(), recruit.hire_price])


# ------------------------------------------------------------------ gear, levels and market

## Puts an item from the stash on a mercenary; what they were using goes back to the stash.
## Wielding a two-handed weapon also sends the shield to the stash.
func equip_from_stash(merc: Combatant, stash_index: int) -> bool:
	if stash_index < 0 or stash_index >= stash.size():
		return false
	var item_id: String = stash[stash_index]
	if not merc.can_equip(item_id):
		return false
	var old_shield := merc.shield_id
	stash.remove_at(stash_index)
	var old := merc.equip(item_id)
	if old != "":
		stash.append(old)
	if old_shield != "" and merc.shield_id == "" and GameData.item_slot(item_id) == "weapon":
		stash.append(old_shield)
		add_log(tr("%s put the shield away: the new weapon needs both hands.") % merc.display_name)
	return true


## Takes off the armor, helmet or shield and stores it in the stash.
func unequip_to_stash(merc: Combatant, slot: String) -> bool:
	var old := merc.unequip(slot)
	if old == "":
		return false
	stash.append(old)
	return true


func level_up(merc: Combatant, fields: Array) -> bool:
	if not merc.apply_level_up(fields, rng):
		return false
	add_log(tr("%s grew stronger (level %d).") % [merc.display_name, merc.level])
	return true


func learn_talent(merc: Combatant, talent_id: String) -> bool:
	if not merc.learn_talent(talent_id):
		return false
	add_log(tr("%s learned the talent %s.") % [merc.display_name, GameData.talent_name(talent_id)])
	return true


func buy_item(town: Town, index: int) -> bool:
	if index < 0 or index >= town.market.size():
		return false
	var item_id: String = town.market[index]
	var price := int(GameData.item(item_id).get("price", 0))
	if gold < price:
		return false
	gold -= price
	town.market.remove_at(index)
	stash.append(item_id)
	add_log(tr("Bought %s for %d gold.") % [GameData.item_name(item_id), price])
	return true


## Sells an item from the stash (at half price). It goes on sale in the town.
func sell_item(town: Town, stash_index: int) -> bool:
	if stash_index < 0 or stash_index >= stash.size():
		return false
	var item_id: String = stash[stash_index]
	var price := GameData.sell_price(item_id)
	stash.remove_at(stash_index)
	gold += price
	town.market.append(item_id)
	add_log(tr("Sold %s for %d gold.") % [GameData.item_name(item_id), price])
	return true


## How many mercenaries have levels or talents to spend.
func pending_level_ups() -> int:
	var n := 0
	for m in company:
		if m.level_ups > 0 or m.talent_points > 0:
			n += 1
	return n


func rest_cost() -> int:
	return REST_COST_PER_WOUNDED * wounded_count()


## A night at the inn: heals everyone and moves on to 7:00 the next day.
func rest() -> void:
	var cost := rest_cost()
	if cost <= 0 or gold < cost:
		return
	gold -= cost
	for m in company:
		m.hp = m.max_hp
		m.heal_buffer = 0.0
	add_log(tr("The company rested at the inn (%d gold). Everyone is healed.") % cost)
	var morning := floorf(time_days) + 1.0 + 7.0 / 24.0
	# A night in bed counts as camping for injuries (they heal twice as fast).
	advance_time(morning - time_days, true)


## The contract (see accept_contract) holds the offer's fields ("party_id", "party_name", "reward",
## "tier", "leagues", "direction", "days", "faction") and:
##   "town" and "town_id": the settlement that gave it (its name and its index in world.towns);
##   "accepted_day": the day it was taken; "due_day": the last day to defeat the warband;
##   "army_size": how many fighters the warband had then (to count those the company cut down);
##   "est_tier", "est_low", "est_high": what the rumours say of its strength and size (see rough_estimate);
##   "done": the warband is beaten and the pay waits in the giver's settlement; "done_day": when.
func accept_contract(town: Town) -> void:
	if not contract.is_empty() or town.contract_offer.is_empty():
		return
	var offer := town.contract_offer
	var target := world.party_by_id(int(offer["party_id"]))
	contract = offer.duplicate()
	contract["town"] = town.display_name
	contract["town_id"] = town.id
	contract["done"] = false
	contract["accepted_day"] = day()
	contract["due_day"] = day() + int(offer.get("days", contract_days(int(offer.get("leagues", 3)))))
	contract["army_size"] = target.army.size() if target != null else 0
	contract["faction"] = target.faction if target != null else str(offer.get("faction", "bandits"))
	_keep_estimate(contract)
	town.contract_offer = {}
	add_log("[color=#e0b060]%s[/color]" % tr("Contract accepted: deal with %s (%d gold).") % [contract["party_name"], contract["reward"]])


func claim_contract(town: Town) -> void:
	if contract.is_empty() or not contract.get("done", false) or contract_town() != town:
		return
	var reward: int = contract["reward"]
	gold += reward
	add_log("[color=#e0b060]%s[/color]" % tr("Contract reward received: %d gold.") % reward)
	contract = {}


## The top bar's line about the contract.
func contract_status() -> String:
	if contract.is_empty():
		return tr("No contract")
	if contract.get("done", false):
		return tr("Contract fulfilled: collect %d gold in %s") % [contract["reward"], contract["town"]]
	return "%s  ·  %s" % [tr("Contract: deal with %s (%d gold)") % [contract["party_name"], contract["reward"]],
		days_left_text(contract_days_left())]


## What the rumours say about a warband: never its exact strength or size, but two neighbouring
## strengths ("medium to strong": tier_low and the next) and a range of 3 or 4 fighters counts
## (fighters_low to fighters_high), both always including the truth. "blur" blurs it the same way
## each time, so an offer always reads the same.
static func rough_estimate(tier: int, size: int, blur: int) -> Dictionary:
	var h := absi(blur)
	var top := EnemyParty.TIER_NAMES.size() - 1
	var tier_low := clampi(tier - h % 2, 0, top - 1)
	var below := (h / 2) % 3
	var width := 3 + (h / 6) % 2
	var low := maxi(1, size - below)
	return {"tier_low": tier_low, "fighters_low": low, "fighters_high": low + width - 1}


## The rumours about an offer's or a contract's warband (rough_estimate), as the offer stored them;
## offers and contracts from older saves work them out from what they have.
func offer_estimate(d: Dictionary) -> Dictionary:
	if d.has("est_tier") and d.has("est_low") and d.has("est_high"):
		return {"tier_low": int(d["est_tier"]), "fighters_low": int(d["est_low"]), "fighters_high": int(d["est_high"])}
	var size := int(d.get("army_size", 0))
	var party := world.party_by_id(int(d.get("party_id", -1))) if world != null else null
	if size <= 0 and party != null:
		size = party.army.size()
	return rough_estimate(int(d.get("tier", 1)), maxi(1, size), hash([int(d.get("party_id", 0)), str(d.get("town", ""))]))


## "medium to strong, 3 to 6 fighters"
static func estimate_text(est: Dictionary) -> String:
	var top := EnemyParty.TIER_NAMES.size() - 1
	var low := clampi(int(est.get("tier_low", 0)), 0, top - 1)
	var strength := Loc.t("%s to %s") % [Loc.t(EnemyParty.TIER_NAMES[low]).to_lower(), Loc.t(EnemyParty.TIER_NAMES[low + 1]).to_lower()]
	var fighters := Loc.t("%d to %d fighters") % [int(est.get("fighters_low", 1)), int(est.get("fighters_high", 3))]
	return "%s, %s" % [strength, fighters]


## Days a contract allows to beat its warband: 3, and one more for every 2 leagues to it.
static func contract_days(leagues: int) -> int:
	return clampi(3 + ceili(leagues / 2.0), CONTRACT_MIN_DAYS, CONTRACT_MAX_DAYS)


## Days left to beat the contract's warband: 0 on the last day (-1 without a contract).
func contract_days_left() -> int:
	if contract.is_empty():
		return -1
	return int(contract.get("due_day", day())) - day()


## "5 days left", "1 day left", "last day".
static func days_left_text(days: int) -> String:
	if days <= 0:
		return Loc.t("last day")
	if days == 1:
		return Loc.t("1 day left")
	return Loc.t("%d days left") % days


## The warband the contract is after, while it is still out there (null once it is beaten).
func contract_target() -> EnemyParty:
	if contract.is_empty() or contract.get("done", false) or world == null:
		return null
	return world.party_by_id(int(contract.get("party_id", -1)))


## The settlement that gave the contract (and pays for it), or null.
func contract_town() -> Town:
	if contract.is_empty() or world == null:
		return null
	var id := int(contract.get("town_id", -1))
	var name := str(contract.get("town", ""))
	if id >= 0 and id < world.towns.size() and world.towns[id].display_name == name:
		return world.towns[id]
	return town_named(name)


func town_named(name: String) -> Town:
	for t in world.towns:
		if t.display_name == name:
			return t
	return null


## The settlement closest to a map point (null on a map without any).
func nearest_town(pos: Vector2) -> Town:
	var best: Town = null
	var best_dist := INF
	for t in world.towns:
		var d := pos.distance_to(world.cell_center(t.cell))
		if d < best_dist:
			best_dist = d
			best = t
	return best


## "some 4 leagues to the northeast", "about a league to the south" or "close by": where a map
## point lies seen from another (a league is three map cells).
static func direction_text(from: Vector2, to: Vector2) -> String:
	var leagues := roundi(from.distance_to(to) / WorldState.TILE / 3.0)
	if leagues < 1:
		return Loc.t("close by")
	var where := _direction_name(_direction_index(to - from))
	if leagues == 1:
		return Loc.t("about a league to the %s") % where
	return Loc.t("some %d leagues to the %s") % [leagues, where]


## Each new day: a contract whose time ran out, or whose warband is gone, ends without pay.
func _check_contract() -> void:
	if contract.is_empty() or contract.get("done", false):
		return
	if world.party_by_id(int(contract.get("party_id", -1))) == null:
		add_log("[color=#ff8a70]%s[/color]" % tr("%s was not seen again: the contract from %s is void.") % [
			contract["party_name"], contract["town"]])
		contract = {}
	elif day() > int(contract.get("due_day", day())):
		add_log("[color=#ff8a70]%s[/color]" % tr("Time ran out on the contract from %s: %s is still at large. No pay.") % [
			contract["town"], contract["party_name"]])
		contract = {}


## Contracts from saves before version 11 had no deadline, giver id, warband size or faction:
## they get a fresh deadline from the day they are loaded.
func _upgrade_contract() -> void:
	if contract.is_empty():
		return
	var target := world.party_by_id(int(contract.get("party_id", -1)))
	if not contract.has("town_id"):
		var giver := town_named(str(contract.get("town", "")))
		contract["town_id"] = giver.id if giver != null else -1
	if not contract.has("accepted_day"):
		contract["accepted_day"] = day()
	if not contract.has("due_day"):
		contract["due_day"] = day() + contract_days(int(contract.get("leagues", 6)))
	if not contract.has("army_size"):
		contract["army_size"] = target.army.size() if target != null else 0
	if not contract.has("faction"):
		contract["faction"] = target.faction if target != null else "bandits"
	_keep_estimate(contract)


## Stores the rumours about the warband in an offer or contract that has none yet (older saves).
func _keep_estimate(d: Dictionary) -> void:
	if d.has("est_tier"):
		return
	var est := offer_estimate(d)
	d["est_tier"] = est["tier_low"]
	d["est_low"] = est["fighters_low"]
	d["est_high"] = est["fighters_high"]


func _refresh_contract_offer(town: Town) -> void:
	var offer := town.contract_offer
	if not offer.is_empty():
		var still_exists := world.party_by_id(int(offer["party_id"])) != null
		var taken := not contract.is_empty() and int(contract["party_id"]) == int(offer["party_id"])
		if still_exists and not taken:
			return
	town.contract_offer = {}
	var town_pos := world.cell_center(town.cell)
	var best: EnemyParty = null
	var best_dist := INF
	for p in world.parties:
		var party: EnemyParty = p
		if not contract.is_empty() and party.id == int(contract["party_id"]):
			continue
		var d := party.pos.distance_to(town_pos)
		if d < best_dist:
			best_dist = d
			best = party
	if best == null:
		return
	var reward := 90 + 45 * best.army.size() + 100 * maxi(0, best.tier - 1)
	var leagues := maxi(1, int(round(best_dist / WorldState.TILE / 3.0)))
	# The text is written when it is shown (contract_offer_text), in the player's language.
	town.contract_offer = {
		"party_id": best.id,
		"party_name": best.display_name,
		"reward": reward,
		"tier": best.tier,
		"leagues": leagues,
		"direction": _direction_index(best.pos - town_pos),
		"days": contract_days(leagues),
		"faction": best.faction,
	}
	# Only rumours about its strength and size (see rough_estimate), the same each time it is read.
	var est := rough_estimate(best.tier, best.army.size(), hash([best.id, town.id]))
	town.contract_offer["est_tier"] = est["tier_low"]
	town.contract_offer["est_low"] = est["fighters_low"]
	town.contract_offer["est_high"] = est["fighters_high"]


## The offer on a settlement's contract board, in the current language.
## (Saves before version 8 only have the text written when the offer was made.)
func contract_offer_text(town: Town) -> String:
	var offer := town.contract_offer
	if not offer.has("leagues"):
		return str(offer.get("text", ""))
	var text := tr("%s of %s pays %d gold to deal with %s (%s), last seen some %d leagues to the %s.") % [
		town.giver_title(), town.display_name, int(offer["reward"]), offer["party_name"],
		estimate_text(offer_estimate(offer)), int(offer["leagues"]), _direction_name(int(offer.get("direction", 0)))]
	var days := int(offer.get("days", contract_days(int(offer["leagues"]))))
	return "%s %s" % [text, tr("The company would have %d days to do it.") % days]


## 0 = east, then counterclockwise in steps of 45 degrees.
static func _direction_index(v: Vector2) -> int:
	return posmod(int(round(rad_to_deg(atan2(-v.y, v.x)) / 45.0)), 8)


static func _direction_name(index: int) -> String:
	var names := [Loc.t("east"), Loc.t("northeast"), Loc.t("north"), Loc.t("northwest"), Loc.t("west"),
		Loc.t("southwest"), Loc.t("south"), Loc.t("southeast")]
	return names[posmod(index, 8)]


# ------------------------------------------------------------------ battles

func start_battle(party: EnemyParty) -> void:
	if not pending_battle.is_empty():
		return
	autosave()  # if the game closes mid-fight, it goes back to just before it
	pending_battle = {
		"party_id": party.id,
		"lair_id": -1,
		"faction": party.faction,
		"party_name": party.display_name,
		"enemies": party.army.duplicate(),
		"tier": party.tier,
		"terrain": world.battle_terrain(party.pos),
		"climate": world.battle_climate(party.pos),
		"loot": _roll_gold_loot(party.army),
		"battle_seed": rng.randi(),
	}
	print("BATTLE: day=%.2f | %s (%s) | enemies=%d | company=%d" % [
		time_days, party.display_name, party.strength_name(), party.army.size(), company.size()])
	get_tree().change_scene_to_file.call_deferred(BATTLE_SCENE)


## Attacks a lair: the battle is against its garrison, on a crowded field; winning destroys it
## and wins its hoard on top of the usual loot.
func start_lair_battle(lair: Lair) -> void:
	if not pending_battle.is_empty():
		return
	autosave()
	var pos := world.cell_center(lair.cell)
	pending_battle = {
		"party_id": -1,
		"lair_id": lair.id,
		"faction": lair.faction(),
		"party_name": tr("the %s") % lair.kind_name().to_lower(),
		"enemies": lair.garrison.duplicate(),
		"tier": lair.tier,
		"terrain": "lair",
		"climate": world.battle_climate(pos),
		"loot": _roll_gold_loot(lair.garrison) + LAIR_HOARD * lair.tier,
		"battle_seed": rng.randi(),
	}
	print("BATTLE: day=%.2f | %s (lair, %s) | enemies=%d | company=%d" % [
		time_days, lair.kind_name(), lair.strength_name(), lair.garrison.size(), company.size()])
	get_tree().change_scene_to_file.call_deferred(BATTLE_SCENE)


## Gold a lair keeps on top of what its garrison carries, per tier.
const LAIR_HOARD := 60


## Gold the enemies leave behind (each class has an average; beasts leave pelts and trophies).
func _roll_gold_loot(classes: Array) -> int:
	var loot := 0
	for class_id in classes:
		var base: int = GameData.CLASSES[class_id].get("loot", 15)
		loot += base + rng.randi_range(0, int(base * 0.5))
	return loot


## Days without encounters after retreating (so the company can get away from the warband).
const RETREAT_GRACE := 0.5


## Called by the battle when the player goes back to the map. "outcome": GameData.Outcome.
## "report" may bring: "items" (gear collected), "promoted" (who leveled up),
## "injured" (who fell and survived wounded) and "enemies_left" (classes of the enemies who
## got away alive; on a retreat, the warband stays on the map with only them).
## "go_to_map" = false only in the automated tests.
func finish_battle(outcome: int, report: Dictionary = {}, go_to_map := true) -> void:
	var items: Array = report.get("items", [])
	var promoted: Array = report.get("promoted", [])
	var injured: Array = report.get("injured", [])
	var fallen: Array = []
	for m in company.duplicate():
		var merc: Combatant = m
		if merc.hp <= 0:
			fallen.append(merc.display_name)
			company.erase(merc)
	var party_id: int = pending_battle.get("party_id", -1)
	var lair_id: int = pending_battle.get("lair_id", -1)
	var party_name: String = pending_battle.get("party_name", tr("the warband"))
	encounter_grace = 0.2
	match outcome:
		GameData.Outcome.VICTORY:
			battles_won += 1
			var loot: int = pending_battle.get("loot", 0)
			gold += loot
			world.remove_party(party_id)
			add_log(tr("Victory against %s! Loot: %d gold.") % [party_name, loot])
			var lair := world.lair_by_id(lair_id)
			if lair != null:
				world.remove_lair(lair_id)
				add_log("[color=#e0b060]%s[/color]" % tr("The %s is destroyed!") % lair.kind_name().to_lower())
			if not items.is_empty():
				stash.append_array(items)
				var names: Array = items.map(func(id): return GameData.item_name(id))
				add_log(tr("Items collected: %s.") % ", ".join(names))
		GameData.Outcome.RETREAT:
			var lair := world.lair_by_id(lair_id)
			if lair != null:
				# The garrison that survived holds the lair (the fallen are not replaced).
				var holders: Array = report.get("enemies_left", []).filter(func(id): return GameData.CLASSES.has(str(id)))
				if holders.is_empty():
					world.remove_lair(lair_id)
				else:
					lair.garrison = holders
			var party := world.party_by_id(party_id)
			if party != null:
				var left: Array = report.get("enemies_left", []).filter(func(id): return GameData.CLASSES.has(str(id)))
				if left.is_empty():
					world.remove_party(party_id)
				else:
					party.army = left
					party.mode = EnemyParty.Mode.IDLE
					party.idle_left = 0.6
					party.path = []
			add_log("[color=#e0b060]%s[/color]" % tr("The company retreated from %s.") % party_name)
			encounter_grace = RETREAT_GRACE
	# The contract's warband is gone: beaten, or every one of it fell before the company withdrew.
	var target_gone := party_id >= 0 and world.party_by_id(party_id) == null
	if outcome != GameData.Outcome.DEFEAT and target_gone and not contract.is_empty() \
			and not contract.get("done", false) and int(contract["party_id"]) == party_id:
		contract["done"] = true
		contract["done_day"] = day()
		add_log("[color=#e0b060]%s[/color]" % tr("Contract fulfilled! Return to %s to collect %d gold.") % [contract["town"], contract["reward"]])
	for m in company:
		if promoted.has(m.display_name):
			add_log("[color=#e0b060]%s[/color]" % tr("%s reached level %d! Open the Company [I] to choose what to improve.") % [
				m.display_name, m.level])
		if injured.has(m.display_name):
			add_log("[color=#ff8a70]%s[/color]" % Loc.tg("%s fell, but was carried off alive: %s.", m.is_female()) % [m.display_name, m.injury_names()])
	if not fallen.is_empty():
		add_log("[color=#ff8a70]%s[/color]" % tr("Killed in battle: %s.") % ", ".join(fallen))
	if company.is_empty():
		game_over = true
		add_log("[color=#ff8a70]%s[/color]" % tr("The company was wiped out by %s.") % party_name)
	pending_battle = {}
	autosave()
	var top_level := 0
	for m in company:
		top_level = maxi(top_level, m.level)
	print("POST-BATTLE: result=%s | gold=%d | company=%d | day=%.2f | items=%d | stash=%d | max_level=%d | leveled=%d | injured=%d | dead=%d" % [
		["VICTORY", "RETREAT", "DEFEAT"][outcome], gold, company.size(), time_days, items.size(), stash.size(),
		top_level, promoted.size(), injured.size(), fallen.size()])
	if go_to_map:
		get_tree().change_scene_to_file.call_deferred(WORLD_SCENE)


# ------------------------------------------------------------------ saving and loading

## Saving is only possible on the world map, with the company alive and out of battle.
func can_save() -> bool:
	return world != null and not game_over and pending_battle.is_empty()


func save_game(slot: String) -> bool:
	if not can_save():
		return false
	var data := to_save_dict()
	data["meta"] = _save_meta()
	return SaveSystem.write(slot, data)


func autosave() -> void:
	if can_save():
		save_game(SaveSystem.AUTOSAVE)


## Loads a save and (by default) opens the world map. If the save is broken,
## returns false and leaves the current campaign untouched.
func load_game(slot: String, go_to_map := true) -> bool:
	var data := SaveSystem.read(slot)
	if data.is_empty() or not apply_save_dict(data):
		return false
	if go_to_map:
		get_tree().change_scene_to_file.call_deferred(WORLD_SCENE)
	return true


## Snapshot of the whole campaign, ready to become JSON.
func to_save_dict() -> Dictionary:
	var members: Array = []
	for m in company:
		members.append(m.to_dict())
	return {
		# The random state goes along: after loading, "chance" carries on from where it stopped.
		# It goes as text because JSON would lose precision on such big numbers.
		"rng_seed": str(rng.seed),
		"rng_state": str(rng.state),
		"world": world.to_dict(),
		"company": members,
		"gold": gold,
		"time_days": time_days,
		"contract": contract.duplicate(),
		"log_lines": log_lines.duplicate(),
		"encounter_grace": encounter_grace,
		"battles_won": battles_won,
		"stash": stash.duplicate(),
	}


func apply_save_dict(d: Dictionary) -> bool:
	var world_data = d.get("world")
	if not world_data is Dictionary:
		return false
	var new_world := WorldState.from_dict(world_data)
	if new_world == null:
		return false
	var new_company: Array = []
	for md in d.get("company", []):
		if md is Dictionary:
			var merc := Combatant.from_dict(md)
			if merc != null:
				new_company.append(merc)
	# From here on the data has been validated: the current campaign can be replaced.
	world = new_world
	company = new_company
	rng.seed = str(d.get("rng_seed", "0")).to_int()  # the seed must come before the state
	rng.state = str(d.get("rng_state", "0")).to_int()
	gold = int(d.get("gold", 0))
	time_days = float(d.get("time_days", 1.25))
	contract = SaveSystem.clean_offer(d.get("contract"))
	_upgrade_contract()
	log_lines.clear()
	for line in d.get("log_lines", []):
		log_lines.append(str(line))
	pending_battle = {}
	encounter_grace = float(d.get("encounter_grace", 0.0))
	battles_won = int(d.get("battles_won", 0))
	stash.clear()
	for item_id in d.get("stash", []):
		if GameData.item_slot(str(item_id)) != "":
			stash.append(str(item_id))
	game_over = company.is_empty()
	return true


## Summary shown on the load screens (not used to rebuild the campaign).
func _save_meta() -> Dictionary:
	var now := Time.get_datetime_dict_from_system()
	var n := company.size()
	return {
		"version": SaveSystem.SAVE_VERSION,
		"saved_unix": Time.get_unix_time_from_system(),
		"saved_text": "%04d-%02d-%02d %02d:%02d" % [now["year"], now["month"], now["day"], now["hour"], now["minute"]],
		# The raw numbers let the load screens write the summary in the player's language.
		"day": day(),
		"gold": gold,
		"members": n,
		"summary": SaveSystem.summary_text(day(), gold, n),
		"leader": company[0].display_name if n > 0 else "",
	}


## Goes back to the main menu (saving first).
func leave_to_menu() -> void:
	autosave()
	get_tree().change_scene_to_file.call_deferred(MENU_SCENE)
	# Only after the scene change: until then the map may still draw one more frame.
	_clear_campaign.call_deferred()


func _clear_campaign() -> void:
	world = null
	company.clear()
	pending_battle = {}


func quit_game() -> void:
	autosave()
	get_tree().quit()


func _notification(what: int) -> void:
	# Closing the window with the "X" also saves.
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		autosave()


# ------------------------------------------------------------------ debugging

func _take_screenshot_later() -> void:
	await get_tree().create_timer(screenshot_delay, true, false, true).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png(screenshot_path)
	print("Screenshot saved to: ", screenshot_path)
	get_tree().quit()


func _quit_with_summary() -> void:
	print("SUMMARY: day=%.2f | gold=%d | company=%d | victories=%d | game_over=%s" % [
		time_days, gold, company.size(), battles_won, game_over])
	get_tree().quit()
