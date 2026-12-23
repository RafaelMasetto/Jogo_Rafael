extends Node
## Step 30g: a month's march, to weigh the supplies' first guesses (docs/supplies.md). A new company sets out with what
## a new campaign gives it and marches day after day: most of the day on the road, the night in camp (where it eats at
## midnight, hunts and forages), through the game's own Game.advance_time, so eating, hunger, spoiling, mending with
## tools, healing with medicine, the beasts' fodder and the land's yield all run as they do in play. Every few days a
## battle wears the company (a share of everyone's Health and armour lost) and leaves its loot (Game.take_battle_supplies);
## every few days a market (the start settlement, at its own prices) tops the supplies up when they run low, buying as a
## careful player would. It prints a line a day and a summary: what each supply cost a day in units and gold, against
## the wages; the nights hungry; the days without tools or medicine; the days overloaded.
##
## Usage (from the project folder; a run takes a few seconds; its saves go to user://saves_march, not the tests'):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tools/march_sim.tscn -- [--days=30]
##       [--company=4] [--seed=1] [--terrain=grass|forest|hills|desert] [--hunter] [--herbalist] [--blacksmith]
##       [--mule] [--cart] [--battle-every=5] [--hurt=0.4] [--wear=0.3] [--foes=6] [--faction=bandits]
##       [--market-every=7] [--no-market] [--quiet] [--start-day=181]
## Step 44c: --money=early|middle|late|famous: what a company of that size earns and spends (docs/company_size.md, *Money and food*). It meets bands of
## the phase's strength, as many as such a band has against it (BandSize), sells what they leave, is paid for every other one, hires in place of its
## dead, and the summary ends with a MONEY line: gold a day in and out, and what is left for gear. MONEY_PHASES has the phases, with the losses the
## balance runs showed.
## Step 31e: the march goes through the seasons (it starts in early spring, or on --start-day), and the summary has a
## line for each season it saw: food eaten and from the land, supplies' gold, hungry nights, days overloaded, the pace.

var days := 30
var company_size := 4
var seed_value := 1
var terrain := "grass"
var with := {}
var battle_every := 5
var hurt := 0.4
var wear := 0.3
var foes := 6
var faction := "bandits"
var market_every := 7
var quiet := false
## Step 31e: the day the march starts (1, early spring; 181, the first winter).
var start_day := 1
## What a careful player keeps: buy food under FOOD_LOW days up to FOOD_GOAL, tools and medicine under their LOW.
const FOOD_LOW := 4
const FOOD_GOAL := 10
const TOOLS_LOW := 10
const MEDICINE_LOW := 10
## Step 44c. "day" it begins, "tier" of the bands, "level" of the company, its "glory"; "hurt" and "dead": the share of the company's Health, and of its
## people, a won battle costs.
const MONEY_PHASES := {
	"early": {"day": 5, "tier": 1, "level": 2, "glory": 30, "hurt": 0.3, "dead": 0.03},
	"middle": {"day": 40, "tier": 2, "level": 5, "glory": 120, "hurt": 0.35, "dead": 0.05},
	"late": {"day": 85, "tier": 3, "level": 8, "glory": 400, "hurt": 0.35, "dead": 0.05},
	"famous": {"day": 130, "tier": 4, "level": 11, "glory": 1100, "hurt": 0.35, "dead": 0.05},
}
var phase := ""
var money := {"gold": 0.0, "items": 0.0, "contracts": 0.0, "hires": 0.0}
## A day's share on the road; the rest in camp (the night).
const ROAD_SHARE := 0.65
const STEP := 0.05


func _ready() -> void:
	SaveSystem.save_dir = "user://saves_march"
	Loc.set_language("en", false)
	for arg in OS.get_cmdline_user_args():
		var value := str(arg).get_slice("=", 1)
		match str(arg).get_slice("=", 0):
			"--days": days = int(value)
			"--company": company_size = clampi(int(value), 1, Game.MOST_TOLD)
			"--seed": seed_value = int(value)
			"--terrain": terrain = value
			"--hunter", "--herbalist", "--blacksmith", "--mule", "--cart": with[str(arg).trim_prefix("--")] = true
			"--battle-every": battle_every = int(value)
			"--hurt": hurt = float(value)
			"--wear": wear = float(value)
			"--foes": foes = int(value)
			"--faction": faction = value
			"--market-every": market_every = int(value)
			"--no-market": market_every = 0
			"--quiet": quiet = true
			"--money": phase = value if MONEY_PHASES.has(value) else "middle"
			"--start-day": start_day = maxi(1, int(value))
	if phase != "":
		start_day = int(MONEY_PHASES[phase]["day"])
		hurt = float(MONEY_PHASES[phase]["hurt"])
	_run()
	get_tree().quit()


func _run() -> void:
	Game.debug_seed = seed_value
	Game.new_campaign()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	# The company: the campaign's own, cut or grown to size, plain backgrounds unless asked.
	while Game.company.size() > company_size:
		Game.company.pop_back()
	var extra := ["farmer", "watchman", "woodcutter", "miller", "castle_guard", "fair_champion"]
	while Game.company.size() < company_size:
		Game.company.append(Combatant.create_recruit(extra[Game.company.size() % extra.size()], rng, "human"))
	for m in Game.company:
		if ["hunter", "trapper", "herbalist", "blacksmith"].has(m.background_id):
			m.background_id = "farmer"
	var roles := ["hunter", "herbalist", "blacksmith"].filter(func(r): return with.has(r))
	for i in mini(roles.size(), Game.company.size()):
		Game.company[i].background_id = roles[i]
	for b in ["mule", "cart"]:
		if with.has(b):
			Game.beasts.append(b)
	Game.contracts = []
	Game.gold = 100000
	Game.time_days = float(start_day) + 7.0 / 24.0  # 7:00: the road until evening, then camp through midnight
	Game.update_season()
	Game.start_supplies()  # on the start day, so its food keeps from then
	if phase != "":
		Game.glory = int(MONEY_PHASES[phase]["glory"])
		for m in Game.company:
			m.wage += GameData.WAGE_PER_LEVEL * (int(MONEY_PHASES[phase]["level"]) - m.level)
			m.level = int(MONEY_PHASES[phase]["level"])
	var by_season := {}
	var town: Town = Game.world.towns[0]
	Game.town_rep[town.id] = 0
	_place(terrain)
	var used := {"food": 0, "tools": 0, "medicine": 0}
	var bought := {"food": 0, "tools": 0, "medicine": 0}
	var spent := {"food": 0, "tools": 0, "medicine": 0}
	var looted := {"food": 0, "tools": 0, "medicine": 0}
	var land := 0
	var hungry_nights := 0
	var no_tools := 0
	var no_medicine := 0
	var overloaded := 0
	var wages := 0
	print("MARCH: %d days | company %d | %s | %s | battle every %d (hurt %.0f%%, wear %.0f%%, %d %s) | market every %d | %s" % [
		days, Game.company.size(), terrain, ", ".join(with.keys()) if not with.is_empty() else "no specialists",
		battle_every, hurt * 100, wear * 100, foes, faction, market_every, Game.world.towns[0].kind])
	if not quiet:
		print("day | food (days) | tools | medicine | load/limit | pace | hungry | hp | armor worn")
	for day in range(1, days + 1):
		if Game.game_over or Game.company.is_empty():
			print("The company is gone on day %d." % day)
			break
		# A battle: Health and armour lost, the loot taken.
		if battle_every > 0 and day % battle_every == 0:
			for m in Game.company:
				m.hp = maxi(1, m.hp - roundi(m.max_hp * hurt))
				m.wear_armor(roundi(m.total_armor() * wear), 0)
			if phase != "":
				foes = _fight_for_money(rng, town, day / battle_every)
			var haul := Game.take_battle_supplies(faction, foes)
			for id in haul:
				looted[Supplies.type_of(id)] += int(haul[id])
		var spent_before: int = spent["food"] + spent["tools"] + spent["medicine"]
		# A market: topped up as a careful player would.
		if market_every > 0 and day % market_every == 0:
			_shop(town, bought, spent)
		var before := _totals()
		var gold_before := Game.gold
		var season := Seasons.season_name(Game.day())
		if not by_season.has(season):
			by_season[season] = {"days": 0, "food": 0, "land": 0, "gold": 0, "hungry": 0, "overloaded": 0, "pace": 0.0, "cost": 0.0}
		# The road, then the night in camp (midnight falls in camp: eating, hunting, foraging).
		var t := 0.0
		while t < ROAD_SHARE - 0.001:
			Game.advance_time(STEP, false)
			t += STEP
		while t < 1.0 - 0.001:
			Game.advance_time(STEP, true)
			t += STEP
		var land_today := _land_units()
		land += land_today
		wages += maxi(0, gold_before - Game.gold)
		var after := _totals()
		for type in used:
			used[type] += maxi(0, int(before[type]) - int(after[type]) + (land_today if type == "food" else 0))
		hungry_nights += Game.company.filter(func(m): return m.hungry_days > 0).size()
		if Game.supply_total("tools") <= 0 and Game.company.any(func(m): return not m.armor_wear.is_empty()):
			no_tools += 1
		if Game.supply_total("medicine") <= 0 and Game.company.any(func(m): return m.hp < m.max_hp or not m.injuries.is_empty()):
			no_medicine += 1
		if Game.overloaded():
			overloaded += 1
		var row: Dictionary = by_season[season]
		row["days"] += 1
		row["food"] += maxi(0, int(before["food"]) - int(after["food"]) + land_today)
		row["land"] += land_today
		row["gold"] += spent["food"] + spent["tools"] + spent["medicine"] - spent_before
		row["hungry"] += Game.company.filter(func(m): return m.hungry_days > 0).size()
		row["overloaded"] += 1 if Game.overloaded() else 0
		row["pace"] += Game.load_pace()
		row["cost"] += Game.world.travel_cost(Game.world.world_to_cell(Game.world.player_pos))
		if not quiet:
			var hp := 0
			var max_hp := 0
			var worn := 0
			for m in Game.company:
				hp += m.hp
				max_hp += m.max_hp
				worn += m.worn_points()
			print("%3d | %4d (%2d) | %5d | %8d | %5s/%-4d | %.2f | %6d | %d/%d | %d" % [day, Game.supply_total("food"),
				Game.food_days(), Game.supply_total("tools"), Game.supply_total("medicine"),
				Supplies.weight_text(Game.carried_weight()), Game.carry_limit(), Game.load_pace(),
				Game.company.filter(func(m): return m.hungry_days > 0).size(), hp, max_hp, worn])
	var d := float(days)
	print("SUMMARY (a day, over %d days):" % days)
	for type in ["food", "tools", "medicine"]:
		print("  %-8s used %5.1f units (bought %d for %d gold, %.1f gold a day; looted %d)" % [type, used[type] / d, bought[type],
			spent[type], spent[type] / d, looted[type]])
	print("  land    %5.1f units of food a day from hunting and foraging" % (land / d))
	print("  wages   %5.1f gold a day (supplies: %.1f gold a day, %.0f%% of the wages)" % [wages / d,
		(spent["food"] + spent["tools"] + spent["medicine"]) / d,
		100.0 * (spent["food"] + spent["tools"] + spent["medicine"]) / maxf(1.0, wages)])
	print("  hungry nights (members): %d | days without tools (worn gear): %d | without medicine (hurt): %d | overloaded: %d" % [
		hungry_nights, no_tools, no_medicine, overloaded])
	for name in by_season:
		var r: Dictionary = by_season[name]
		var n := float(maxi(1, int(r["days"])))
		print("  %-7s %3d days: food %4.1f a day (land %4.1f) | supplies %4.1f gold a day | hungry %d | overloaded %d | load pace %.2f | ground x%.2f" % [
			name, int(r["days"]), r["food"] / n, r["land"] / n, r["gold"] / n, int(r["hungry"]), int(r["overloaded"]),
			r["pace"] / n, r["cost"] / n])
	if phase != "":
		var supplies := float(spent["food"] + spent["tools"] + spent["medicine"])
		var income: float = money["gold"] + money["items"] + money["contracts"]
		var left: float = (income - wages - supplies - money["hires"]) / d
		print("MONEY: phase=%s company=%d foes=%d | in %.0f a day (loot %.0f, gear sold %.0f, contracts %.0f) | out %.0f (wages %.0f, supplies %.0f, hires %.0f) | left %.0f, %.1f each | hungry=%d overloaded=%d" % [
			phase, company_size, foes, income / d, money["gold"] / d, money["items"] / d, money["contracts"] / d,
			(wages + supplies + money["hires"]) / d, wages / d, supplies / d, money["hires"] / d, left, left / company_size, hungry_nights, overloaded])
	print("MARCH-RESULT: food=%.1f tools=%.1f medicine=%.1f land=%.1f supplies_gold=%.1f wages=%.1f hungry=%d no_tools=%d no_medicine=%d overloaded=%d" % [
		used["food"] / d, used["tools"] / d, used["medicine"] / d, land / d,
		(spent["food"] + spent["tools"] + spent["medicine"]) / d, wages / d, hungry_nights, no_tools, no_medicine, overloaded])


## Step 44c: a won battle's gold, as the game would give it; returns how many they were. Every other battle is on a contract.
func _fight_for_money(rng: RandomNumberGenerator, town: Town, number: int) -> int:
	var p: Dictionary = MONEY_PHASES[phase]
	var tier := int(p["tier"])
	var list: Array = GameData.FACTIONS[faction]["tiers"][tier]
	var there := BandSize.count(list.size(), tier, Game.strength_in_numbers())
	var army := BandSize.field(GameData.roll_army(faction, tier, rng), there)
	money["gold"] += Game._roll_gold_loot(army)
	for kit_id in army:
		var c := Combatant.create(kit_id, rng, true, GameData.kit_race(kit_id), tier)
		for slot in Battle.ITEM_DROP_CHANCE:
			var id := c.gear(slot)
			if id == "" or GameData.is_natural(id) or GameData.is_basic(id) or GameData.is_unique(id) or rng.randf() >= float(Battle.ITEM_DROP_CHANCE[slot]):
				continue
			money["items"] += Game.sell_price(town, id, roundi(GameData.item_points(id) * rng.randf_range(Game.LOOT_WEAR.x, Game.LOOT_WEAR.y)))
	if number % 2 == 0:
		money["contracts"] += Game.contract_gold(BandSize.paid_count(list.size(), tier, Game.strength_in_numbers()), tier, ContractTypes.TYPES["warband"], town)
	money["hires"] += company_size * float(p["dead"]) * Game.company.reduce(func(sum, m): return sum + m.hire_price, 0) / company_size
	return there


## Puts the company on a cell of that terrain (and climate, for "desert"), off the roads.
func _place(want: String) -> void:
	var w: WorldState = Game.world
	for y in w.height:
		for x in w.width:
			var c := Vector2i(x, y)
			if w.road.has(c) or w.track.has(c):
				continue
			var t := w.terrain_at(c)
			var cl := w.climate_at(c)
			var ok := false
			match want:
				"forest": ok = t == WorldState.Terrain.FOREST and cl == WorldState.Climate.TEMPERATE
				"hills": ok = t == WorldState.Terrain.HILLS and cl == WorldState.Climate.TEMPERATE
				"desert": ok = cl == WorldState.Climate.DESERT and t == WorldState.Terrain.GRASS
				_: ok = t == WorldState.Terrain.GRASS and cl == WorldState.Climate.TEMPERATE
			if ok:
				w.player_pos = w.cell_center(c)
				return
	print("No %s cell found: the company stays where it is." % want)


func _totals() -> Dictionary:
	return {"food": Game.supply_total("food"), "tools": Game.supply_total("tools"), "medicine": Game.supply_total("medicine")}


## What the land gave last night: the fresh meat and the roots and berries come in after the meal, good from today, so
## the entries that spoil a whole keeping-time from today are last night's, whole.
func _land_units() -> int:
	var n := 0
	for e in Game.supplies:
		var id := str(e["kind"])
		if ["game", "forage"].has(id) and int(e["spoils"]) == Game.day() + Seasons.keeps(int(Supplies.kind(id)["keeps"]), Game.day()):
			n += int(e["units"])
	return n


## The market: food up to FOOD_GOAL days (the cheapest food it sells for its units), tools and medicine up to their LOW.
func _shop(town: Town, bought: Dictionary, spent: Dictionary) -> void:
	var sold := Supplies.sold_at(town, Game.day())
	var cheapest := {}
	for id in sold:
		var type := Supplies.type_of(id)
		var keeps := Seasons.keeps(int(Supplies.kind(id)["keeps"]), Game.day())
		if type == "food" and keeps > 0 and keeps < maxi(FOOD_GOAL, market_every):
			continue  # a careful buyer: nothing that spoils before the next market
		var per_unit := float(Game.supply_price(town, id)) / int(Supplies.kind(id)["units"])
		if not cheapest.has(type) or per_unit < float(cheapest[type][1]):
			cheapest[type] = [id, per_unit]
	var want := {"food": func(): return Game.food_days() < maxi(FOOD_GOAL, market_every + 3),
		"tools": func(): return Game.supply_total("tools") < TOOLS_LOW,
		"medicine": func(): return Game.supply_total("medicine") < MEDICINE_LOW}
	if Game.food_days() >= maxi(FOOD_LOW, market_every + 1):  # enough to reach the next market
		want.erase("food")
	for type in want:
		if not cheapest.has(type):
			continue
		var id: String = cheapest[type][0]
		var guard := 0
		while (want[type] as Callable).call() and guard < 40:
			var price := Game.supply_price(town, id)
			if not Game.buy_supply(town, id):
				break
			bought[type] += int(Supplies.kind(id)["units"])
			spent[type] += price
			guard += 1
