extends Node

## Looks that stand as a still until their Gemini sheet is painted (none now: the boars' were, until step 26a).
const STILL_LOOKS := ["mine_badger", "white_hound", "hunting_eagle", "coursers", "bronze_bird", "old_bronze", "bronze_bird_soot", "bronze_bird_salt", "bronze_bird_steel",
	"old_bronze_green", "old_bronze_black", "old_bronze_gold", "drowned_man", "drowned_woman", "drowned_soldier", "drowned_carter", "drowned_monk", "pond_master", "pond_master_catfish", "pond_master_pike",
	"bronze_shrike", "bronze_shrike_masked", "bronze_shrike_rust", "rusalka", "rusalka_bride", "rusalka_black",
	"chudo_biter", "chudo_biter_horned", "chudo_biter_scarred", "chudo_burner", "chudo_burner_crested", "chudo_burner_cracked", "chudo_old_head", "chudo_hand"]
## One of a kind, and so with one look (CLAUDE.md): the Chudo-Yudo has one old head, and one hand with the finger.
const ONE_OF_A_KIND := ["chudo_old_head", "chudo_hand"]
## The owner, 2026-12-25: three kinds at least in every group (the wolf, the warg, the dire wolf), and every kind of beast or monster has at least three looks, more if possible. These older ones are still owed them (docs/todo.md): take each out once it has three.
const OWED_LOOKS := ["warg", "spider_broodmother", "spiderling", "spitting_spider", "great_boar", "razorback", "gold_ant", "ant_soldier", "ant_queen"]
## Automated test of the enemy factions and their lairs:
## - every faction builds its warbands at every tier, with the right races, gear and looks;
## - the undead never waver or flee; goblins dodge free attacks; maces and fangs pierce armor;
## - beasts never drop items; faction gear never shows up in markets; enemy races never in taverns;
## - step 23a: the campaign's stages bring stronger warbands and lairs, and the new enemies;
## - step 23b: the late game's gear: where it is sold, who wears it, its pictures;
## - step 23c: the named pieces: each found once, in late lairs' hoards and on late chiefs, kept by the saves;
## - lairs are placed where they belong, send out warbands (never more than their cap),
##   can be destroyed or held after a retreat, and come back in saves (old saves get lairs too).
##
## Run (uses a separate save folder, never the real saves):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/factions_test.tscn

var _failures: Array = []
var _checks := 0
var _rng := RandomNumberGenerator.new()
var _battles: Array = []


func _ready() -> void:
	SaveSystem.save_dir = "user://saves_teste"
	Loc.set_language("en", false)  # the checks read English texts
	_rng.seed = 77
	_test_warbands()
	_test_combatants()
	_test_battle_rules()
	_test_loot_and_markets()
	_test_lair_placement()
	_test_lair_spawning()
	_test_lair_battles()
	_test_saves()
	_test_campaign_stages()
	_test_late_gear()
	_test_orcs_threat()  # step 23e-3
	_test_faction_gear()  # step 23f
	_test_orc_kinds()  # step 23h-4
	_test_goblin_kinds()  # step 23h-5
	_test_undead_kinds()  # step 23h-6
	_test_ants()  # step 29
	_test_birds()  # step 41i
	_test_pond()  # step 41j
	_test_looks()
	_test_named_pieces()
	_test_weapon_grades()  # step 33a
	_test_armor_grades()  # step 33e
	_test_warbands_by_step()  # step 33g
	_test_late_beasts()
	_test_beast_actions()
	_test_boars()  # step 26
	_test_band_sizes()  # step 44a
	for b in _battles:
		b.free()
	if _failures.is_empty():
		print("FACTIONS TEST: PASSED (%d checks)" % _checks)
		get_tree().quit(0)
	else:
		print("FACTIONS TEST: FAILED")
		for f in _failures:
			print("  - ", f)
		get_tree().quit(1)


func _check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(what)


func _world(preset: String, seed_value: int) -> WorldState:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var w := WorldState.new()
	w.generate(rng, WorldSettings.from_preset(preset))
	return w


## Step 44a (BandSize): warbands and garrisons scale with the company, each with a size of its own; the few stay few; whoever is
## left after a fight is not joined by others; what a contract pays; the words; the saves.
func _test_band_sizes() -> void:
	# The rule: the list times the company over the size it was tuned for; a small company meets fewer, to half at the least.
	_check(BandSize.count(7, 2, 5) == 7 and BandSize.count(7, 2, 8) == 11 and BandSize.count(7, 2, 20) == 28 and BandSize.count(7, 2, 4) == 6,
		"Raiders against 5, 8, 20 and 4")
	_check(BandSize.count(8, 4, 8) == 8 and BandSize.count(8, 4, 4) == 4 and BandSize.count(8, 4, 1) == 4, "Robber knights are tuned for 8; half the list at the least")
	_check(BandSize.count(7, 2, 8, 0.5) == 6 and BandSize.count(7, 2, 8, 2.0) == 22, "stragglers and a host of them")
	_check(BandSize.count(13, 2, 60, 2.5) == BandSize.MOST, "never more than a battle can bear")
	_check(BandSize.count(7, 2, 5, 1.0, 12) == 12 and BandSize.count(7, 2, 20, 1.0, 12) == 12, "a number of its own does not scale")
	_check(BandSize.count(3, 0, 4, 0.5) == 2 and BandSize.count(1, 0, 4, 0.5) == 1 and BandSize.count(7, 2, 0) == 7, "two at the least; no company: the list")
	# Its size: every kind turns up about as often as it should; hosts only where they may be; a garrison never keeps to a number.
	var dice := _seeded(44)
	var seen := {}
	for i in 4000:
		var r := BandSize.roll(dice, 3, 8, true)
		seen[r["size"]] = int(seen.get(r["size"], 0)) + 1
		var span: Array = BandSize.OWN_NUMBERS[3]
		if (r["size"] == "own") != (int(r["own"]) > 0) or (int(r["own"]) > 0 and (int(r["own"]) < int(span[0]) or int(r["own"]) > int(span[1]))) \
				or (r["size"] == "host" and (float(r["share"]) < 2.0 or float(r["share"]) > 2.5)):
			_check(false, "a size out of its bounds: %s" % [r])
			break
	for kind in BandSize.KINDS:
		_check(absf(int(seen.get(kind, 0)) / 40.0 - float(BandSize.KINDS[kind]["weight"])) < 3.0, "%s: %d of 4000" % [kind, int(seen.get(kind, 0))])
	var quiet := true
	for i in 1000:
		var early := BandSize.roll(dice, 5, 11, false)
		var lair := BandSize.roll(dice, 5, 11, true, true)
		quiet = quiet and early["size"] != "host" and int(early["own"]) <= 11 and lair["size"] != "own"
	_check(quiet, "no hosts and no great number of their own in the first days, no garrison with one at all")
	# Who they are: every faction and strength at many sizes: the number asked for, only its own kits, its leader there, the few few.
	for faction in GameData.FACTIONS:
		for tier in GameData.MAX_TIER + 1:
			var list := GameData.roll_army(faction, tier, _seeded(tier))
			var few := list.filter(func(k): return BandSize.is_few(k))
			var ok := BandSize.field(list, list.size()) == list
			for n in [2, 4, list.size() + 1, list.size() * 2, 30]:
				var there := BandSize.field(list, n)
				var heads := there.filter(func(k): return BandSize.is_few(k)).size()
				ok = ok and there.size() == n and there.all(func(k): return list.has(k)) and there == BandSize.field(list, n)
				if few.size() < list.size():
					ok = ok and (heads >= 1) == (not few.is_empty()) and heads <= few.size() + maxi(0, floori(log(float(n) / list.size()) / log(2.0))) + (0 if n >= list.size() else 1)
			_check(ok, "%s %d: the band at other sizes" % [faction, tier])
	var great := BandSize.field(["orc_warlord", "orc_warrior", "orc_warrior", "orc_axe_hurler"], 16)
	_check(great.count("orc_warlord") == 3 and great.count("orc_warrior") > great.count("orc_axe_hurler") * 1.5, "four times the band: two more warlords, the rest as the list has them (%s)" % [great])
	# A band on the map, against the company as it is now.
	var kept := Game.company
	Game.company = []
	for i in 5:
		Game.company.append(Combatant.create_recruit("farmer", _rng))
	var band := EnemyParty.create(901, 2, _seeded(5), "bandits")
	_check(band.headcount() == band.army.size() and band.fielded() == band.army, "five fighters meet the list as it is")
	Game.company.append_array(Game.company.duplicate())
	_check(band.headcount() == band.army.size() * 2 and band.fielded().size() == band.headcount(), "ten meet twice as many")
	_check(band.paid_count() == roundi(band.army.size() * 1.5), "and a contract pays for half of what the company's size added")
	var fast := band.pace(16.0)
	band.set_size({"size": "host", "share": 2.0, "own": 0})
	_check(band.headcount() == BandSize.count(band.army.size(), 2, 10, 2.0) and band.pace(16.0) == fast * 0.75, "a host: twice that, a quarter slower")
	_check(band.rough_army().ends_with("several times the company") or band.rough_army().ends_with("about twice the company"), "in words: %s" % band.rough_army())
	_check(BandSize.against_text(3, 10) == "far fewer than the company" and BandSize.against_text(8, 10) == "fewer than the company"
		and BandSize.against_text(10, 10) == "about as many as the company" and BandSize.against_text(15, 10) == "more than the company"
		and BandSize.against_text(20, 10) == "about twice the company" and BandSize.against_text(30, 10) == "several times the company", "the words for a number against the company's")
	_check(BandSize.color(10, 10) != BandSize.color(15, 10) and BandSize.color(15, 10) != BandSize.color(20, 10), "and the colours")
	# Saved, with its size; an older save's band has the fighters it had, and so has one that fought.
	var again := EnemyParty.from_dict(JSON.parse_string(JSON.stringify(band.to_dict())))
	_check(again.size == "host" and again.share == 2.0 and not again.numbered and again.fielded() == band.fielded(), "a band's size is saved")
	var old := band.to_dict()
	for key in ["size", "share", "own", "numbered"]:
		old.erase(key)
	var aged := EnemyParty.from_dict(old)
	_check(aged.numbered and aged.fielded() == band.army, "an older save's band keeps the fighters it had")
	band.left_with(["raider", "raider"])
	_check(band.headcount() == 2 and band.fielded() == ["raider", "raider"] and band.pace(16.0) == 16.0
		and EnemyParty.from_dict(JSON.parse_string(JSON.stringify(band.to_dict()))).headcount() == 2, "whoever is left after a fight is not joined by others")
	# Lairs the same; their ranks fill again when they grow with the stage.
	var w := _world("medium", 4401)
	var lair: Lair = w.lairs[0]
	lair.set_size({"size": "large", "share": 1.5, "own": 0})
	_check(lair.headcount() == BandSize.count(lair.garrison.size(), lair.fight_tier(), 10, 1.5) and lair.fielded().size() == lair.headcount(), "a garrison scales")
	var lair_again := Lair.from_dict(JSON.parse_string(JSON.stringify(lair.to_dict())))
	_check(lair_again.size == "large" and lair_again.headcount() == lair.headcount(), "and is saved with its size")
	lair.left_with([lair.garrison[0]])
	_check(lair.headcount() == 1, "after a fight, whoever is left")
	w.player_pos = Vector2(-99999, -99999)
	w._grow_lairs(2)
	_check(not lair.numbered and lair.headcount() > 1, "and a stronger garrison comes to it with the next stage")
	# A new world's bands: sizes of many kinds, no host in the first days; from day 10 on there may be one, but not by the first settlement.
	_check(w.parties.all(func(p): return p.size != "host" and (p.own == 0 or p.own <= maxi(BandSize.LEAST, p.army.size()))), "no host on the first day")
	var sizes := {}
	var hosts_far := true
	for i in 400:
		var p := w.spawn_party(_rng, 1, "bandits", null, 20.0)
		if p != null:
			sizes[p.size] = true
			hosts_far = hosts_far and (p.size != "host" or Vector2(p.home).distance_to(Vector2(w.towns[0].cell)) >= BandSize.HOST_GAP)
	_check(sizes.size() == BandSize.KINDS.size() and hosts_far, "later all kinds roam (%s), the hosts far from where the campaign began" % [sizes.keys()])
	# Every kind has its tooltip, a lair's too.
	for kind in BandSize.KINDS:
		_check(BandSize.tip(kind, 20 if kind == "own" else 0, false) != "" and BandSize.tip(kind, 0, false, true) != "", "%s: a tooltip" % kind)
	Game.company = kept


# ------------------------------------------------------------------ warbands and combatants

func _test_warbands() -> void:
	for faction in GameData.FACTIONS:
		var sizes: Array = []
		for tier in GameData.MAX_TIER + 1:
			var total := 0
			for i in 20:
				var army := GameData.roll_army(faction, tier, _rng)
				total += army.size()
				if army.is_empty() or not army.all(func(id): return GameData.KITS.has(id)):
					_failures.append("%s tier %d: a bad army %s" % [faction, tier, army])
			sizes.append(total / 20.0)
			var p := EnemyParty.create(1, tier, _rng, faction)
			_check(p.faction == faction and p.tier == tier and not p.army.is_empty(), "%s tier %d: the warband builds" % [faction, tier])
			_check(p.display_name != "" and not p.display_name.contains("%"), "%s: the warband has a name (%s)" % [faction, p.display_name])
			_check(p.leader != null and p.army.has(p.leader.kit_id), "%s: its token is one of its own" % faction)
		_check(sizes[GameData.MAX_TIER] > sizes[0], "%s: stronger tiers are bigger (%s)" % [faction, sizes])
	var orcs := EnemyParty.create(1, 2, _rng, "orcs")
	_check(orcs.display_name == "War party" and orcs.leader.race_id == "orc", "a strong orc band is a war party, with no leader (33g)")
	var host := EnemyParty.create(1, 3, _rng, "orcs")
	_check(host.display_name.begins_with("Blood host, under ") and host.chief_class() == "orc_warlord", "a blood host goes under its warlord (%s)" % host.display_name)
	_check(EnemyParty.create(1, 0, _rng, "wolves").display_name == "A wolf pack", "a wolf pack has no chief's name")
	_check(EnemyParty.create(1, 0, _rng, "nobody").faction == "bandits", "an unknown faction falls back to bandits")


func _test_combatants() -> void:
	for kit_id in GameData.KITS:
		var info: Dictionary = GameData.KITS[kit_id]
		var c := Combatant.create(kit_id, _rng, true)
		_check(c.race_id == GameData.kit_race(kit_id), "%s is born a %s" % [kit_id, c.race_id])
		_check(GameData.WEAPONS.has(c.gear("right_hand")) and (not info.has("weapons") or info["weapons"].has(c.gear("right_hand"))),
			"%s wields one of its weapons (%s)" % [kit_id, c.gear("right_hand")])
		_check(PixelArt.unit_texture(c, GameData.TEAM_ENEMY) != null, "%s has a figure" % kit_id)
		if c.is_beast():
			_check(c.gear("chest") == "" and c.gear("head") == "" and c.gear("left_hand") == "" and GameData.is_natural(c.gear("right_hand")),
				"%s: a beast has fangs and wears nothing" % kit_id)
			_check(info["art"].has(c.look_id) and (ResourceLoader.exists(PixelArt.BEAST_DIR + c.look_id + ".png") or PixelArt.is_code_beast(c.look_id)),
				"%s: has a beast look (%s)" % [kit_id, c.look_id])  # (step 29: or one drawn in code until painted)
			_check(c.display_name == GameData.BEAST_LOOK_NAMES[c.look_id], "%s is named by its look (%s)" % [kit_id, c.display_name])
			var scale := float(PixelArt.SCALE) if PixelArt.is_code_beast(c.look_id) else PixelArt.BEAST_SCALE  # step 29: code drawings at theirs
			_check(is_equal_approx(PixelArt.pixel_scale(PixelArt.unit_texture(c, GameData.TEAM_ENEMY)), scale),
				"%s is drawn at the beasts' scale" % kit_id)
			_check(c.total_armor() == int(info["natural_armor"]) + c.skill_mod("armor"), "%s: its hide is its armor (and its Thick hide, 23e)" % kit_id)
	var skeleton := Combatant.create("skeleton", _rng, true)
	_check(skeleton.display_name == "Skeleton" and skeleton.is_fearless(), "a skeleton is nameless and fearless")
	_check(Combatant.create("draugr", _rng, true).is_fearless(), "a draugr is fearless")
	_check(not Combatant.create("orc_warrior", _rng, true).is_fearless(), "an orc can be frightened")
	var orc := Combatant.create("orc_warrior", _rng, true)
	_check(orc.has_trait("thick_skin") and orc.total_armor() == int(GameData.item(orc.gear("chest")).get("armor", 0)) + int(GameData.item(orc.gear("head")).get("armor", 0)) + int(GameData.item(orc.gear("legs")).get("armor", 0)) + int(GameData.item(orc.gear("feet")).get("armor", 0)) + 24, "orcs have thick skin (24 armor points)")
	# The same orc in a different team colour, and an orc vs a human: different figures.
	var human := Combatant.create("raider", _rng, true)
	human.set_gear("right_hand", orc.gear("right_hand"))
	human.set_gear("chest", orc.gear("chest"))
	human.set_gear("head", orc.gear("head"))
	human.set_gear("left_hand", orc.gear("left_hand"))
	human.hair_color = orc.hair_color
	_check(PixelArt.unit_texture(orc, 1).get_image().get_data() != PixelArt.unit_texture(human, 1).get_image().get_data(),
		"an orc does not look like a human")
	var goblin := Combatant.create("goblin_skirmisher", _rng, true)
	for slot in GameData.GEAR_SLOTS:
		goblin.set_gear(slot, human.gear(slot))  # the same gear, so only the body differs
	for person in [goblin, human]:
		person.sex = "male"
		person.set_gear("head", "")  # a goblin's tall red cap would stand above a man's hood
	_check(PixelArt.unit_texture(goblin, 1).get_image().get_data() != PixelArt.unit_texture(human, 1).get_image().get_data(),
		"a goblin does not look like a man")
	# Their bodies (a hair look or a tall cap can stand above a man's head).
	var sets := Paperdoll._sets()
	_check(int(sets["goblin_male"]["feet"]) - int(sets["goblin_male"]["top"]) < int(sets["human_male"]["feet"]) - int(sets["human_male"]["top"]),
		"goblins are shorter than men")
	# Enemy races stay out of the company.
	for race_id in ["orc", "goblin", "skeleton", "draugr", "beast"]:
		_check(not GameData.other_races().has(race_id) and not GameData.playable_races().has(race_id),
			"%s is never a settlement's people or a recruit" % race_id)
	var town := Town.new()
	town.favored_race = "elf"
	var rolled := {}
	for i in 600:
		rolled[town.roll_race(_rng)] = true
	_check(rolled.keys().all(func(r): return GameData.playable_races().has(r)), "taverns offer only playable races")
	_check(not orc.can_equip("bite") and orc.can_equip("orc_axe"), "nobody can wield fangs")


# ------------------------------------------------------------------ battle rules

func _make_battle() -> Battle:
	var b := Battle.new()
	b.grid = BattleGrid.new()
	b.add_child(b.grid)
	b.grid.width = Battle.MAP_W
	b.grid.height = Battle.MAP_H
	_battles.append(b)
	return b


func _add_unit(b: Battle, kit_id: String, team: int, cell: Vector2i) -> BattleUnit:
	var c := Combatant.create(kit_id, _rng, team == GameData.TEAM_ENEMY)
	c.traits = GameData.race(c.race_id).get("fixed_traits", []).duplicate()  # the race's rules alone, no random traits
	c.skills = GameData.KITS[kit_id].get("skills", []).duplicate()  # only the kit's own: a level 2 raider learns one at random
	c.melee_skill = 60
	c.melee_defense = 10
	c.resolve = 40
	var u := BattleUnit.new()
	b.add_child(u)
	u.setup(c, team, cell, Vector2.ZERO)
	b.units.append(u)
	return u


func _test_battle_rules() -> void:
	var b := _make_battle()
	var merc := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(3, 3))
	var bones := _add_unit(b, "skeleton", GameData.TEAM_ENEMY, Vector2i(4, 3))
	bones.data.resolve = -200  # would fail every check
	for i in 30:
		b.morale_check(bones, -100)
	_check(bones.morale == GameData.Morale.STEADY, "the undead never waver, whatever happens")
	_check(b.morale_chance(bones, -100) == 5, "(even with no chance at all to pass)")

	# Piercing (step 20a-1): the flanged mace lets 10% more of a blow through the armor, a sword nothing more.
	var lord := _add_unit(b, "draugr_lord", GameData.TEAM_ENEMY, Vector2i(5, 5))
	lord.data.set_gear("right_hand", "flanged_mace")
	var armor := merc.data.total_armor()
	var mult := b.damage_mult(lord, merc)
	var own := lord.data.skill_mod("pierce") * GameData.PIERCE_THROUGH  # what the lord's own skills add
	_check(is_equal_approx(lord.data.armor_through().x, GameData.WEAPON_ARMOR["mace"][0] + 2 * GameData.PIERCE_THROUGH + own) and armor >= 0 and mult > 0.0, "a flanged mace lets 10% more through")
	lord.data.set_gear("right_hand", "rusted_sword")
	_check(is_equal_approx(lord.data.armor_through().x, GameData.WEAPON_ARMOR["sword"][0] + own), "a rusted sword does not pierce")

	# Nimble: free attacks against goblins are harder.
	var gob := _add_unit(b, "goblin_skirmisher", GameData.TEAM_ENEMY, Vector2i(2, 3))
	var raider := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(3, 4))
	gob.data.melee_defense = raider.data.melee_defense
	gob.data.set_gear("left_hand", raider.data.gear("left_hand"))
	var vs_goblin := b.hit_chance(merc, gob, merc.cell, gob.cell, true)
	var vs_raider := b.hit_chance(merc, raider, merc.cell, raider.cell, true)
	_check(vs_goblin == vs_raider - GameData.NIMBLE_DODGE - GameData.GREASED_DODGE or vs_goblin == 5, "goblins dodge free attacks (%d vs %d)" % [vs_goblin, vs_raider])
	var normal_goblin := b.hit_chance(merc, gob, merc.cell)
	var normal_raider := b.hit_chance(merc, raider, merc.cell)
	_check(normal_goblin == normal_raider, "but not ordinary attacks")


# ------------------------------------------------------------------ loot and markets

func _test_loot_and_markets() -> void:
	var b := _make_battle()
	b.rng.seed = 3
	b._enemy_roster = []
	for kit_id in ["wolf", "wolf", "warg", "giant_spider", "spider_broodmother"]:
		b._enemy_roster.append(Combatant.create(kit_id, _rng, true))
	var any_item := false
	for i in 200:
		if not b._roll_item_loot().is_empty():
			any_item = true
	_check(not any_item, "beasts never drop items")
	b._enemy_roster = []
	for kit_id in ["orc_warlord", "orc_warrior", "draugr", "goblin_boss", "skeleton"]:
		b._enemy_roster.append(Combatant.create(kit_id, _rng, true))
	var dropped := {}
	for i in 200:
		for id in b._roll_item_loot():
			dropped[id] = true
	_check(not dropped.is_empty() and dropped.keys().all(func(id): return GameData.item_slot(id) != "" and not GameData.is_natural(id) and not GameData.is_basic(id)),
		"orcs, goblins and the undead drop their gear")
	_check(dropped.keys().any(func(id): return GameData.is_loot_only(id)), "faction weapons come from the battlefield")
	for kind in Town.KINDS:
		var town := Town.new()
		town.kind = kind
		var sold := {}
		for i in 60:
			town.refresh_market(_rng, i)
			for id in town.market:
				sold[id] = true
		_check(not sold.keys().any(func(id): return GameData.is_natural(id) or GameData.is_loot_only(id)),
			"a %s's market never sells fangs or faction gear" % kind)


# ------------------------------------------------------------------ lairs

func _test_lair_placement() -> void:
	var kinds_seen := {}
	var barrows_north := 0
	var barrows := 0
	var nests_forest := 0
	var nests := 0
	for seed_value in range(1, 13):
		var w := _world("medium", seed_value * 31)
		_check(w.lairs.size() >= w.lair_target() - 1 and w.lairs.size() <= w.lair_target() + w.lairs.filter(func(l): return [Lair.ROOST, Lair.POND].has(l.kind)).size(),
			"lairs %d vs %d (seed %d)" % [w.lairs.size(), w.lair_target(), seed_value])
		var ok := true
		for l in w.lairs:
			var lair: Lair = l
			kinds_seen[lair.kind] = true
			if not w.is_walkable(lair.cell) or w.river.has(lair.cell) or w.road.has(lair.cell):
				ok = false
			for t in w.towns:
				if Vector2(t.cell).distance_to(Vector2(lair.cell)) < WorldState.LAIR_SETTLEMENT_GAP:
					ok = false
			for other in w.lairs:
				if other != lair and Vector2(other.cell).distance_to(Vector2(lair.cell)) < WorldState.LAIR_GAP:
					ok = false
			if w.astar.get_id_path(w.towns[0].cell, lair.cell).is_empty():
				ok = false
			var faction_classes := _faction_classes(lair.faction())
			if lair.garrison.is_empty() or not lair.garrison.all(func(id): return faction_classes.has(id)):
				ok = false
			if lair.kind == "undead_barrow":
				barrows += 1
				if w.region_at(lair.cell) == WorldState.Region.NORTH or w.climate_at(lair.cell) == WorldState.Climate.SNOW:
					barrows_north += 1
			if lair.kind == "spider_nest":
				nests += 1
				if w.terrain_at(lair.cell) == WorldState.Terrain.FOREST:
					nests_forest += 1
		_check(ok, "lairs stand on open, reachable ground away from settlements and each other (seed %d)" % seed_value)
		# Step 23g: only the lairs whose people roam from the first day have a band out.
		var roaming: int = w.lairs.filter(func(l): return WorldState.faction_open(l.faction(), 0.0, 0)).size()
		_check(w.parties.filter(func(p): return p.lair_id >= 0).size() == roaming, "each lair of a people that roams starts with one band out (seed %d)" % seed_value)
		var beside := true
		for p in w.parties:
			if p.lair_id < 0:
				continue
			var lair := w.lair_by_id(p.lair_id)
			var d := Vector2(w.world_to_cell(p.pos)).distance_to(Vector2(lair.cell))
			if p.home != lair.cell or d < 1.5 or d > 4.5 or not w.is_walkable(w.world_to_cell(p.pos)):
				beside = false
		_check(beside, "each lair's band starts beside it, not on top of its icon (seed %d)" % seed_value)
	_check(kinds_seen.size() == Lair.KINDS.size(), "every kind of lair shows up (%s)" % [kinds_seen.keys()])
	_check(barrows > 0 and barrows_north * 2 >= barrows, "barrows lie mostly in the north (%d of %d)" % [barrows_north, barrows])
	_check(nests > 0 and nests_forest * 2 >= nests, "spider nests lie mostly in forests (%d of %d)" % [nests_forest, nests])
	var low := WorldSettings.from_preset("medium")
	low.enemy_density = 1
	var high := WorldSettings.from_preset("medium")
	high.enemy_density = 3
	var w_low := WorldState.new()
	w_low.settings = low
	w_low.width = 80
	w_low.height = 50
	var w_high := WorldState.new()
	w_high.settings = high
	w_high.width = 80
	w_high.height = 50
	_check(w_low.lair_target() < w_high.lair_target(), "more enemies means more lairs")


## Every class a faction's warbands can have.
func _faction_classes(faction: String) -> Dictionary:
	var out := {}
	for tier in GameData.FACTIONS[faction]["tiers"]:
		for entry in tier:
			out[entry[0] if entry is Array else entry] = true
	return out


func _test_lair_spawning() -> void:
	var w := _world("medium", 404)
	w.player_pos = Vector2(-1000, -1000)  # far from every lair
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var over_cap := false
	var spawned_from_lair := false
	for day in range(1, 90):
		# Warbands get destroyed now and then, so the lairs keep sending new ones.
		if day % 5 == 0 and not w.parties.is_empty():
			w.remove_party(w.parties[rng.randi() % w.parties.size()].id)
		var before := w.parties.size()
		w.update_spawns(float(day), rng)
		for p in w.parties.slice(before):
			if p.lair_id >= 0:
				spawned_from_lair = true
				var lair := w.lair_by_id(p.lair_id)
				_check(lair != null and p.faction == lair.faction() and p.home == lair.cell,
					"a lair's band is of its faction and roams around it")
		for l in w.lairs:
			if w.bands_of(l) > l.max_bands():
				over_cap = true
		if w.parties.size() > w.party_target() + 1:
			over_cap = true
	_check(spawned_from_lair, "lairs send out new warbands")
	_check(not over_cap, "no lair has more bands out than its cap, and the map never overflows")
	# Destroyed lairs come back elsewhere, in time.
	var count := w.lairs.size()
	w.remove_lair(w.lairs[0].id)
	w.remove_lair(w.lairs[0].id)
	for day in range(90, 140):
		w.update_spawns(float(day), rng)
	_check(w.lairs.size() > count - 2, "new lairs appear after some are destroyed (%d -> %d)" % [count - 2, w.lairs.size()])


func _test_lair_battles() -> void:
	Game.debug_seed = 33
	Game.new_campaign()
	var lair: Lair = Game.world.lairs[0]
	var gold := Game.gold
	Game.pending_battle = {"party_id": -1, "lair_id": lair.id, "party_name": "the " + lair.kind_name().to_lower(),
		"enemies": lair.garrison.duplicate(), "tier": lair.tier, "terrain": "lair", "loot": 150, "battle_seed": 1}
	var left: Array = [lair.garrison[0]]
	Game.finish_battle(GameData.Outcome.RETREAT, {"enemies_left": left}, false)
	_check(Game.world.lair_by_id(lair.id) == lair and lair.garrison == left, "after a retreat, the survivors hold the lair")
	Game.pending_battle = {"party_id": -1, "lair_id": lair.id, "party_name": "the lair",
		"enemies": lair.garrison.duplicate(), "tier": lair.tier, "terrain": "lair", "loot": 150, "battle_seed": 1}
	Game.finish_battle(GameData.Outcome.VICTORY, {}, false)
	_check(Game.world.lair_by_id(lair.id) == null, "a won lair battle destroys the lair")
	_check(Game.gold == gold + 150, "and wins its loot")
	_check(Game.log_lines.any(func(l): return l.contains("is destroyed")), "the log tells the lair is gone")
	# The lair's battlefield is crowded.
	var grid := BattleGrid.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	grid.generate(rng, Battle.MAP_W, Battle.MAP_H, "lair", "snow")
	_check(grid.obstacles.size() >= 14, "a lair's battlefield is crowded (%d obstacles)" % grid.obstacles.size())
	grid.free()


# ------------------------------------------------------------------ saves

func _test_saves() -> void:
	var w := _world("large", 1234)
	var text := JSON.stringify(w.to_dict())
	var loaded := WorldState.from_dict(JSON.parse_string(text))
	_check(loaded != null and JSON.stringify(loaded.to_dict()) == text, "a world with lairs saves and loads the same")
	var kept := loaded.lairs.size() == w.lairs.size()
	for p in loaded.parties:
		var original := w.party_by_id(p.id)
		if original == null or original.faction != p.faction or original.lair_id != p.lair_id:
			kept = false
	_check(kept, "lairs and the warbands' factions are kept")
	# A world saved before version 8: no lairs, warbands without faction.
	var old: Dictionary = JSON.parse_string(text)
	old.erase("lairs")
	old.erase("next_lair_id")
	old.erase("next_lair_day")
	for pd in old["parties"]:
		pd.erase("faction")
		pd.erase("lair_id")
	var a := WorldState.from_dict(old.duplicate(true))
	var b := WorldState.from_dict(old.duplicate(true))
	_check(a != null and not a.lairs.is_empty(), "an old world gets lairs when loaded")
	_check(a.parties.all(func(p): return p.faction == "bandits" and p.lair_id == -1), "an old world's warbands are bandits")
	_check(JSON.stringify(a.to_dict()) == JSON.stringify(b.to_dict()), "an old world always gets the same lairs")
	var broken: Dictionary = JSON.parse_string(text)
	broken["lairs"] = [{"kind": "dragon_lair", "cell": [3, 3], "garrison": ["raider"]}, {"kind": "goblin_den", "cell": [5, 5], "garrison": []}]
	var c := WorldState.from_dict(broken)
	_check(c != null and c.lairs.is_empty(), "broken lairs are dropped")


# ------------------------------------------------------------------ step 23a: the campaign's stages

func _test_campaign_stages() -> void:
	_check(GameData.MAX_TIER == 5 and EnemyParty.TIER_NAMES.size() == 6 and GameData.TIER_LEVELS.size() == 6,
		"six strengths, Weak to Legendary, each with its levels")
	for faction in GameData.FACTIONS:
		_check((GameData.FACTIONS[faction]["tiers"] as Array).size() == GameData.MAX_TIER + 1, "%s has a warband for every strength" % faction)
	# Every people faction brings a new chief in the late tiers, and new fighters in the middle ones.
	var late_chiefs := {"bandits": "robber_baron", "orcs": "orc_warchief", "goblins": "goblin_overseer", "undead": "barrow_king"}
	var legend_chiefs := {"bandits": "renegade_captain", "orcs": "orc_great_warchief", "goblins": "goblin_king", "undead": "barrow_king"}  # (33g)
	for faction in late_chiefs:
		for tier in [4, 5]:
			var army := GameData.roll_army(faction, tier, _rng)
			var chief: String = late_chiefs[faction] if tier == 4 else legend_chiefs[faction]
			_check(army.has(chief), "%s: a %s leads a %s warband" % [faction, chief, EnemyParty.TIER_NAMES[tier]])
		_check(GameData.KITS[late_chiefs[faction]].get("leader", false), "%s is a chief" % late_chiefs[faction])
		_check(not GameData.roll_army(faction, 1, _rng).has(late_chiefs[faction]), "%s: no %s in a Medium warband" % [faction, late_chiefs[faction]])
	for kit_id in ["bandit_brute", "deserter", "bandit_crossbowman", "orc_bloodrager", "orc_ironback", "goblin_cutthroat",
			"goblin_sharpshooter", "skeleton_archer", "grave_legionary", "draugr_champion"]:
		var found := false
		for faction in GameData.FACTIONS:
			for tier in GameData.FACTIONS[faction]["tiers"]:
				for entry in tier:
					if (entry is Array and entry[0] == kit_id) or (entry is String and entry == kit_id):
						found = true
		_check(found, "%s fights in some warband" % kit_id)
	# Chiefs of the late campaign come stronger than the ones before them.
	var baron := Combatant.create("robber_baron", _rng, true, "human", 5)
	var chief := Combatant.create("raider_chief", _rng, true, "human", 3)
	_check(baron.level > chief.level and baron.total_armor() > chief.total_armor(), "a robber baron outranks a raider chief (lv %d against %d)" % [baron.level, chief.level])
	# The stages: by the days or by Glory, whichever comes first.
	_check(WorldState.stage(1.0, 0) == 0 and WorldState.stage(29.0, 0) == 0, "the first month is the early days")
	_check(WorldState.stage(30.0, 0) == 1 and WorldState.stage(70.0, 0) == 2, "hard times on day 30, dark times on day 70")
	_check(WorldState.stage(5.0, int(Glory.TIERS[Glory.ON_THE_ROADS][0])) == 1, "a company Known on the roads brings hard times sooner")
	_check(WorldState.stage(5.0, int(Glory.TIERS[Glory.IN_THE_HALLS][0])) == 2, "a company Sung in the halls brings dark times sooner")
	_check(WorldState.stage_name(2) == "Dark times" and WorldState.stage_tip(1.0, 0).contains("day 30"), "the stage has a name and a tooltip")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var early := {}
	var late := {}
	for i in 200:
		early[WorldState.band_tier(0, 5.0, rng)] = true
		late[WorldState.band_tier(2, 80.0, rng)] = true
	_check(early.keys().all(func(t): return t <= 1), "the first days bring only weak and medium warbands (%s)" % [early.keys()])
	_check(late.has(5) and late.has(4) and late.keys().all(func(t): return t >= 2), "dark times bring deadly and legendary warbands (%s)" % [late.keys()])
	# Lairs grow with the stage, never past the strongest, never with the company at the door.
	var w := _world("large", 4321)
	w.player_pos = Vector2(-10000, -10000)
	var before := {}
	for lair in w.lairs:
		before[lair.id] = lair.tier
	w.update_spawns(80.0, rng, 0)
	w.update_spawns(80.1, rng, 0)
	var grew := true
	for lair in w.lairs:
		if before.has(lair.id) and lair.tier != mini(GameData.MAX_TIER, int(Lair.KINDS[lair.kind]["tier"]) + 2):
			grew = false
	_check(grew, "in dark times every lair's garrison is two strengths above its kind's")
	_check(w.lairs.all(func(l): return l.garrison.size() >= GameData.roll_army(l.faction(), int(Lair.KINDS[l.kind]["tier"]), rng).size()),
		"a grown garrison is no smaller")
	# Glory opens the late targets.
	_check(Glory.max_target_tier(int(Glory.TIERS[Glory.IN_THE_HALLS][0]), "town") == 4, "Sung in the halls: deadly targets")
	_check(Glory.max_target_tier(int(Glory.TIERS[Glory.LEGEND][0]), "town") == 5, "A legend: legendary targets")
	_check(Glory.max_target_tier(0, "town") == 2 and Glory.max_target_tier(int(Glory.TIERS[Glory.ON_THE_ROADS][0]), "village") == 3, "the early caps are unchanged")

# ------------------------------------------------------------------ step 23b: the late game's gear

func _test_late_gear() -> void:
	# Step 23f: the factions' legendary grade is theirs, never sold.
	var late: Array = (GameData.WEAPONS.keys() + GameData.ARMORS.keys()).filter(func(id): return GameData.is_late(id) and GameData.item(id).get("faction", "") == "")
	_check(late.size() >= 18, "the late game has its gear (%d pieces)" % late.size())
	for id in late:
		_check(int(GameData.item(id)["price"]) >= (190 if GameData.priced_by_armor(id) else 250), "%s is dear (%d)" % [id, int(GameData.item(id)["price"])])
		_check(PixelArt.item_texture(id) != null, "%s has an icon" % id)
		_check(GameData.item_details(id).contains("Masterwork"), "%s says where it is found" % id)
		_check(not GameData.is_loot_only(id) and not GameData.is_basic(id), "%s can be bought" % id)
	# Each masterwork weapon is better than the one it follows in its family.
	for pair in [["broadsword", "knights_sword"], ["ranseur", "partisan"], ["broad_axe", "dane_axe"], ["longbow", "war_bow"],
			["heavy_crossbow", "arbalest"], ["war_mace", "morning_star"], ["stiletto", "rondel_dagger"], ["great_hammer", "knights_maul"]]:
		var a := GameData.item(pair[0])
		var b := GameData.item(pair[1])
		_check(GameData.UPGRADES.get(pair[0], "") == pair[1] and int(b["max_dmg"]) > int(a["max_dmg"]) and a["family"] == b["family"],
			"%s follows %s, and hits harder" % [pair[1], pair[0]])
	for pair in [["plate_armor", "full_plate"], ["bascinet", "great_helm"], ["mail_mittens", "plate_gauntlets"]]:  # (33e: along the paths)
		_check(GameData.UPGRADES.get(pair[0], "") == pair[1], "%s follows %s" % [pair[1], pair[0]])
	_check(int(GameData.item("full_plate")["armor"]) > int(GameData.item("plate_armor")["armor"]), "knight's plate outdoes the plate cuirass")
	_check(int(GameData.item("tower_shield")["ranged_defense"]) > int(GameData.item("reinforced_shield")["ranged_defense"]), "a tower shield stops more arrows")
	# Markets: late gear only by quartermasters, from Hard times on (step 42b: elsewhere in rich settlements' shops).
	for kind in Town.KINDS:
		for stage in 3:
			var town := Town.new()
			town.kind = kind
			var sold := {}
			for i in 80:
				town.refresh_market(_rng, i, stage)
				for id in town.market:
					sold[id] = true
			var any_late := sold.keys().any(func(id): return GameData.is_late(id))
			var should := town.late_gear_sold(stage)
			_check(any_late == should, "a %s's market in stage %d: late gear %s" % [kind, stage, "sold" if should else "never"])
	_check(not Town.new().late_gear_sold(2) or Town.new().kind != "village", "never in a village")
	# Who wears it: only the deadly and legendary warbands.
	var worn_low := false
	var worn_high := false
	for i in 120:
		var low := Combatant.create("raider_chief", _rng, true, "human", 3)
		low.upgrade_gear(_rng, 0.6)
		var high := Combatant.create("robber_baron", _rng, true, "human", 5)
		high.upgrade_gear(_rng, 0.9)
		for slot in GameData.GEAR_SLOTS:
			if GameData.is_late(low.gear(slot)) and not GameData.KITS["raider_chief"].values().has(low.gear(slot)):
				worn_low = true
			if GameData.is_late(high.gear(slot)):
				worn_high = true
	_check(not worn_low, "a very strong warband never upgrades to the late game's gear")
	_check(worn_high, "a legendary warband's chief wears some")
	# The figures: the new pieces on every people, and the new shields drawn.
	for race_id in ["human", "orc", "goblin", "skeleton", "draugr"]:
		var c := Combatant.create("robber_baron", _rng, true, race_id)
		for pair in [["chest", "full_plate"], ["head", "great_helm"], ["legs", "plate_greaves"], ["feet", "sabatons"], ["left_hand", "tower_shield"]]:
			c.set_gear(pair[0], pair[1])
		_check(PixelArt.unit_texture(c, GameData.TEAM_ENEMY) != null, "a %s in knight's plate and a tower shield has a figure" % race_id)
	_check(Paperdoll.shield_image("heater").get_size() != Paperdoll.shield_image("tower").get_size(), "the heater and the tower shield are drawn apart")

# ------------------------------------------------------------------ step 33a: weapon grades

## Step 33e: armor, shields and accessories on their paths: each piece at its grade, priced in its band, each grade a step
## up (more armor, defense or bonus), the late ones Masterwork, the heavy path's fatigue, closed helmets' cost to shooting,
## the hands slot, the markets by grade.
func _test_armor_grades() -> void:
	var bands := {"common": [0, 90], "quality": [110, 200], "professional": [250, 400], "masterwork": [450, 750], "named": [1100, 99999]}
	var on_paths := {}
	var worth := func(id: String) -> int:
		var a := GameData.item(id)
		match str(a["slot"]):
			"left_hand":
				return int(a["defense"]) + int(a["ranged_defense"])
			"accessory":
				return GameData.item_bonus(id, "resolve") + GameData.item_bonus(id, "initiative")
		return int(a["armor"])
	for path in GameData.ARMOR_PATHS:
		var line: Array = GameData.ARMOR_PATHS[path]
		_check(line.size() == GameData.GRADES.size(), "the %s path has a place at each grade" % path)
		_check(GameData.ARMOR_KIND_NAMES.has(path), "the %s path has a name" % path)
		_check(not line.has(""), "the %s path has a piece at every grade (33f: %s)" % [path, line])
		for k in range(1, line.size() - 1):
			_check(GameData.UPGRADES.get(str(line[k - 1]), "") == str(line[k]), "%s climbs to %s" % [line[k - 1], line[k]])
		var last := ""
		for i in line.size():
			var id := str(line[i])
			if id == "":
				continue
			_check(GameData.ARMORS.has(id) and not on_paths.has(id), "%s is a piece, on one path only" % id)
			on_paths[id] = true
			var grade := str(GameData.GRADES[i])
			_check(GameData.item_grade(id) == grade, "%s is %s (%s)" % [id, grade, GameData.item_grade(id)])
			_check(GameData.is_late(id) == (grade == "masterwork"), "%s: Masterwork, and only it, is the late game's" % id)
			_check(GameData.is_unique(id) == (grade == "named"), "%s: Named, and only it, is one of a kind" % id)
			var price := int(GameData.item(id)["price"])
			if GameData.priced_by_armor(id):  # step 35c: by what it gives, no band but the Named's
				_check(last == "" or price > int(GameData.item(last)["price"]), "%s costs more than %s" % [id, last])
				_check(grade != "named" or price >= 1100, "%s, a Named piece, is dear" % id)
			else:
				_check(price >= int(bands[grade][0]) and price <= int(bands[grade][1]), "%s costs %d, in the %s band" % [id, price, grade])
			_check(PixelArt.item_texture(id) != null, "%s has an icon" % id)
			if last != "":
				_check(int(worth.call(id)) > int(worth.call(last)), "%s: %s holds more than %s" % [path, id, last])
			last = id
	# Step 35c, priced by what it gives: at each grade light < medium < heavy, and each point dearer the heavier it is.
	var per := func(id: String) -> float:
		return float(GameData.item(id)["price"]) / float(GameData.item(id)["armor"])
	for i in 4:
		var row: Array = ["light_armor", "medium_armor", "heavy_armor"].map(func(p): return str(GameData.ARMOR_PATHS[p][i]))
		for k in [1, 2]:
			_check(int(GameData.item(row[k])["price"]) > int(GameData.item(row[k - 1])["price"]) and per.call(row[k]) > per.call(row[k - 1]),
				"%s costs more than %s, and more a point" % [row[k], row[k - 1]])
	_check(GameData.item_details("coat_of_plates").contains("only by the armourers of cities and castles") and GameData.item_details("full_plate").contains("in rich settlements, by the armourer")
		and not GameData.item_details("chainmail").contains("Heavy body armor"), "heavy body armor says where it is sold")
	for kind in Town.KINDS:
		var place := Town.new()
		place.kind = kind
		var heavy_seen := false
		for day in 60:
			place.refresh_market(_rng, day, 2)
			heavy_seen = heavy_seen or place.market.any(func(id): return GameData.is_heavy_body(str(id)))
		_check(heavy_seen == (kind == "castle"), "heavy body armor in a %s's market: %s (step 42b: the quartermaster's only)" % [kind, heavy_seen])
		place.wealth = Facilities.Wealth.RICH
		var forged := place.shop_catalog("armourer", 2).keys()
		_check(forged.any(func(id): return GameData.is_heavy_body(id)) == Town.HEAVY_ARMOR_KINDS.has(kind), "and by a %s's armourer" % kind)
	_check(MarketView.price_tip(Town.new(), "chainmail", true).contains("its points (84)") and not MarketView.price_tip(Town.new(), "sword", true).contains("its points"),
		"the price's tooltip says an armor's worth goes by its points")
	# Every piece people make is on a path, but the clothes (the tunic, the hood, the basic pair) and the quivers.
	for id in GameData.ARMORS:
		if GameData.is_basic(id) or id in ["tunic", "hood", "saddlebags"] or ["usable", "hooves"].has(GameData.item_slot(id)):
			_check(GameData.item_grade(id) == "", "%s has no grade" % id)
		elif str(GameData.item(id).get("faction", "")) == "" and not GameData.item(id).get("tale", false):  # (step 46d: a tale's piece stands beside its path's own)
			_check(on_paths.has(id), "%s, a piece people make, is on a path" % id)
		else:
			_check(GameData.item_grade(id) != "", "%s, of a people's own, has a grade" % id)
	_check(GameData.item_grade("orc_hide_jerkin") == "common" and GameData.item_grade("orc_black_warplate") == "masterwork"
		and GameData.item_grade("crown_helm_of_hrafn") == "named", "the peoples' own armor by their ladder")
	# The next grade of a weight beats the one below; the heavy path costs more fatigue than the medium one a grade up.
	for i in range(0, 4):
		var heavy := str(GameData.ARMOR_PATHS["heavy_armor"][i])
		var medium := str(GameData.ARMOR_PATHS["medium_armor"][i + 1])
		_check(int(GameData.item(heavy)["fatigue"]) > int(GameData.item(medium)["fatigue"]) + 4,
			"%s is far more tiring than %s, a grade up" % [heavy, medium])
	_check(int(GameData.item("coat_of_plates")["fatigue"]) == 20 and int(GameData.item("full_plate")["fatigue"]) == 28, "the heavy path's fatigue")
	# Closed helmets: their wearers shoot and throw worse; better visors, less; open ones not at all.
	_check(GameData.helm_ranged_hit("closed_helmet") == GameData.CLOSED_HELM_RANGED_HIT and GameData.helm_ranged_hit("great_helm") == GameData.CLOSED_HELM_RANGED_HIT_FINE
		and GameData.helm_ranged_hit("helmet") == 0 and GameData.helm_ranged_hit("barrow_visor") < 0 and GameData.helm_ranged_hit("") == 0,
		"closed helmets cost shots and throws")
	_check(GameData.item_summary("closed_helmet").begins_with("closed helmet (Quality)") and GameData.item_summary("closed_helmet").contains("-10 to hit with shots and throws")
		and GameData.item_details("closed_helmet").contains("narrow sight"), "a closed helmet says what it costs")
	_check(GameData.item_summary("chainmail").begins_with("medium armor (Professional)") and GameData.item_summary("silver_ring").begins_with("ring (Quality)")
		and GameData.item_summary("reinforced_shield").begins_with("round shield (Professional)"), "the summary names the kind and grade")
	var tip := GameData.item_details("scale_coat")
	_check(tip.contains("Grade: Quality, 2 of 5") and tip.contains("it holds more") and tip.contains("Next up its path: Chainmail (Professional)"), "an armor's tooltip explains its grade")
	_check(GameData.item_details("bone_amulet").contains("now and then in towns"), "an accessory is sold now and then")
	# The hands: a slot of their own on a body, on the gear lists, worn and worn down with the body.
	_check(GameData.GEAR_SLOTS.has("hands") and GameData.BODY_TYPES["humanoid"].has("hands") and GameData.slot_name("hands") == "Hands", "a hands slot")
	var m := Combatant.create_recruit("hunter", _rng, "human")
	_check(m.has_slot("hands") and m.gear("hands") == "", "people have hands, bare at first")
	var before := m.total_armor()
	var head_before := m.head_armor()
	m.set_gear("hands", "mail_mittens")
	_check(m.total_armor() == before + 17 and m.head_armor() == head_before and m.body_armor() == before - head_before + 17,
		"mittens add to the body's armor (%d to %d)" % [before, m.total_armor()])
	_check(GameData.item_details("leather_gloves").contains("counts with the body's"), "gloves say where their armor counts")
	var loaded := Combatant.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	_check(loaded.gear("hands") == "mail_mittens", "the hands are saved")
	# Markets: armor by grade now; never a Named piece, the late ones only where late gear is sold.
	var village := Town.new()
	village.kind = "village"
	var seen := {}
	var dice := RandomNumberGenerator.new()
	for day in 40:
		dice.seed = day
		village.refresh_market(dice, day, 0)
		for id in village.market:
			if id != village.find:  # (step 42b)
				seen[id] = true
	for id in seen:
		var grade := GameData.item_grade(str(id))
		_check(grade == "" or grade == "common", "a village sells only Common gear (%s is %s)" % [id, grade])


## Step 33g: six warbands per people, each its own kind and named; gear fixed at the warband's grade (its leader one up),
## no leader below Very strong; no orc with a bow, dagger or crossbow, no goblin with a maul; a lair holds its own step,
## more of them; an old save's orc bows and archers mapped.
func _test_warbands_by_step() -> void:
	for faction in ["bandits", "orcs", "goblins", "undead"]:
		var bands: Array = GameData.FACTIONS[faction].get("bands", [])
		_check(bands.size() == GameData.MAX_TIER + 1, "%s: a named warband for every strength" % faction)
		var names := {}
		for tier in GameData.MAX_TIER + 1:
			names[str(bands[tier])] = true
			var army := GameData.roll_army(faction, tier, _seeded(tier))
			var leaders := army.filter(func(k): return bool(GameData.KITS[k].get("leader", false)))
			_check(leaders.is_empty() == (tier < 3), "%s %s: a leader only from Very strong on (%s)" % [faction, bands[tier], leaders])
			for kit_id in army:
				var leader := bool(GameData.KITS[kit_id].get("leader", false))
				var c := Combatant.create(str(kit_id), _seeded(tier * 31 + army.find(kit_id)), true, GameData.kit_race(str(kit_id)), tier)
				var want := GameData.warband_grade(tier, leader)
				c.gear_to_grade(want, _seeded(5))
				for slot in ["right_hand", "left_hand", "chest", "head", "accessory"]:
					var id := c.gear(slot)
					var line := GameData.grade_line(id)
					if id == "" or line.is_empty() or str(GameData.item(str(line[0])).get("faction", "")) != GameData.race_maker(c.race_id):
						continue  # (an orc chief's man-made amulet stays as it is: they climb only their own make)
					_check(line.find(id) == mini(want, line.size() - 1), "%s %s: %s carries %s at grade %d" % [faction, bands[tier], kit_id, id, want])
				var w := c.weapon()
				if faction == "orcs":
					_check(not (str(w.get("family", "")) in ["bow", "crossbow", "dagger"]), "no orc carries a bow, crossbow or dagger (%s)" % c.gear("right_hand"))
				if faction == "goblins":
					_check(not (str(w.get("family", "")) == "mace" and bool(w.get("two_handed", false))), "no goblin swings a maul (%s)" % c.gear("right_hand"))
		_check(names.size() == bands.size(), "%s: six different warbands" % faction)
	_check(not GameData.KITS.has("orc_archer") and not GameData.WEAPONS.has("horn_bow"), "the orcs' archers and bows are gone")
	_check(GameData.warband_grade(0) == 0 and GameData.warband_grade(2) == 1 and GameData.warband_grade(3) == 2 and GameData.warband_grade(3, true) == 3
		and GameData.warband_grade(4) == 2 and GameData.warband_lift(4) == 0.5 and GameData.warband_grade(4, true) == 3
		and GameData.warband_grade(5) == 3 and GameData.warband_grade(5, true) == 3, "the grades by strength (33h: Deadly Professional, half Masterwork), the leader one up, Masterwork at most")
	# The same fighter, Weak and Deadly: a club and a tunic, then a war mace-like Masterwork and real armor.
	var low := Combatant.create("raider", _seeded(9), true, "human", 0)
	low.gear_to_grade(0, _seeded(9))
	var high := Combatant.create("raider", _seeded(9), true, "human", 4)
	high.gear_to_grade(3, _seeded(9))  # (a legendary raider)
	_check(GameData.item_grade(low.gear("chest")) == "common" and GameData.item_grade(high.gear("chest")) == "masterwork"
		and GameData.item_grade(high.gear("head")) == "masterwork", "a legendary raider wears Masterwork (%s, %s)" % [high.gear("chest"), high.gear("head")])
	# A thug keeps his tunic at Common; a strong band puts on leggings and boots.
	var thug := Combatant.create("thug", _seeded(2), true, "human", 0)
	thug.gear_to_grade(0, _seeded(2))
	_check(thug.gear("chest") == "tunic" and GameData.is_basic(thug.gear("legs")), "a thug wears a tunic and his own trousers")
	var raider := Combatant.create("raider", _seeded(2), true, "human", 2)
	raider.gear_to_grade(1, _seeded(2))
	_check(raider.gear("legs") == "splinted_leggings" and raider.gear("feet") == "iron_toed_boots", "a raider of a strong band wears Quality leggings and boots")
	# Names on the map: the kind of band, and its leader's name from Very strong on; the tooltip says what it is.
	_check(EnemyParty.create(1, 0, _seeded(1), "bandits").display_name == "Thugs", "a weak bandit band is Thugs")
	_check(WorldMap.band_line("bandits", 2).contains("warband 3 of 6") and WorldMap.band_line("bandits", 2).contains("Quality")
		and WorldMap.band_line("bandits", 2).contains("no leader") and WorldMap.band_line("wolves", 2) == "", "the band's tooltip line")
	# Lairs: their own step, more of them, a leader at most once.
	for faction in ["bandits", "orcs", "goblins", "undead"]:
		for lair_tier in [2, 3, 5]:
			var step := GameData.garrison_step(faction, lair_tier)
			var g := GameData.roll_garrison(faction, lair_tier, _seeded(lair_tier))
			var band := GameData.roll_army(faction, step, _seeded(lair_tier))
			_check(g.size() > band.size(), "%s lair %d: more fighters than its band (%d against %d)" % [faction, lair_tier, g.size(), band.size()])
			var band_leaders := band.filter(func(k): return bool(GameData.KITS[k].get("leader", false))).size()
			_check(g.filter(func(k): return bool(GameData.KITS[k].get("leader", false))).size() == band_leaders, "%s lair %d: no more leaders than its band" % [faction, lair_tier])
	_check(GameData.garrison_step("bandits", 3) == 2 and GameData.garrison_step("wolves", 3) == 3, "a people's lair fights as the band it sends")
	_check(JSON.stringify(GameData.roll_garrison("orcs", 3, _seeded(4))) == JSON.stringify(GameData.roll_garrison("orcs", 3, _seeded(4))), "a garrison is the same for the same dice")
	# Old saves: the orcs' bows become their throwing weapons, in the hand an axe; their archers hurlers.
	var old := {"stash": ["horn_bow", "orc_thunder_bow"], "army": ["orc_archer"], "company": [{"equipment": {"right_hand": "orc_great_bow"}}]}
	var moved: Dictionary = SaveSystem.migrate_orc_bows(old)
	_check(moved["stash"] == ["orc_heavy_javelin", "orc_chiefs_skewer"] and moved["army"] == ["orc_spear_hurler"]
		and moved["company"][0]["equipment"]["right_hand"] == "orc_hewer", "an old save's orc bows and archers are mapped (%s)" % [moved])
	_check(SaveSystem.SAVE_VERSION >= 57, "save version 57")
	# Step 33h: the AI fixes the balance runs found: a pure shove is set aside for a real blow; an autoplay battle ends.
	_check(BattleAI._pure_push("shield_shove") and not BattleAI._pure_push("slash") and not BattleAI._pure_push("bash"), "a shove is told from a blow")
	_check(Battle.AUTOPLAY_MAX_ROUNDS >= 100, "an autoplay battle has a round limit")


func _test_weapon_grades() -> void:
	# Every weapon people make is on exactly one path, at its grade; the paths hold only real weapons.
	var bands := {"common": [0, 90], "quality": [110, 200], "professional": [250, 400], "masterwork": [450, 750], "named": [1100, 99999]}
	var on_paths := {}
	for path in GameData.WEAPON_PATHS:
		var line: Array = GameData.WEAPON_PATHS[path]
		var thrown := line.any(func(id): return id != "" and GameData.is_thrown(id))
		_check(line.size() == (3 if thrown else GameData.GRADES.size()), "the %s path has a weapon place at each grade" % path)
		for i in line.size():
			var id := str(line[i])
			if id == "":
				continue
			_check(GameData.WEAPONS.has(id) and not on_paths.has(id), "%s is a weapon, on one path only" % id)
			on_paths[id] = true
			var grade := str(GameData.GRADES[i])
			_check(GameData.item_grade(id) == grade, "%s is %s" % [id, grade])
			_check(GameData.is_late(id) == (grade == "masterwork"), "%s: Masterwork, and only it, is the late game's" % id)
			_check(GameData.is_unique(id) == (grade == "named"), "%s: Named, and only it, is one of a kind" % id)
			var price := int(GameData.item(id)["price"])
			_check(price >= int(bands[grade][0]) and price <= int(bands[grade][1]), "%s costs %d, in the %s band" % [id, price, grade])
	# Step 33c: every path full, each grade a clear step (a fifth more average damage at least), climbed by UPGRADES.
	for path in GameData.WEAPON_PATHS:
		var line: Array = GameData.WEAPON_PATHS[path]
		_check(not line.has(""), "the %s path has a weapon at every grade (%s)" % [path, line])
		for i in range(1, line.size()):
			var a := GameData.item(str(line[i - 1]))
			var b := GameData.item(str(line[i]))
			var avg_a := (int(a.get("min_dmg", 0)) + int(a.get("max_dmg", 0))) / 2.0
			var avg_b := (int(b.get("min_dmg", 0)) + int(b.get("max_dmg", 0))) / 2.0
			_check(avg_b >= avg_a * 1.15, "%s: %s hits clearly harder than %s (%.1f against %.1f)" % [path, line[i], line[i - 1], avg_b, avg_a])
			_check(i >= line.size() - 1 and line.size() == 5 or GameData.UPGRADES.get(str(line[i - 1]), "") == str(line[i]),
				"%s climbs to %s" % [line[i - 1], line[i]])
			_check(PixelArt.item_texture(str(line[i])) != null, "%s has an icon" % line[i])
	for id in GameData.WEAPONS:
		if GameData.is_natural(id):
			_check(GameData.item_grade(id) == "", "%s, a natural weapon, has no grade" % id)
		elif str(GameData.item(id).get("faction", "")) == "" and not GameData.item(id).get("tale", false):
			_check(on_paths.has(id), "%s, a weapon people make, is on a path" % id)
		else:
			# The peoples' own: by their ladder, four grades, the last their late one; their named pieces Named.
			var grade := GameData.item_grade(id)
			_check(grade != "" and (grade == "named") == GameData.is_unique(id), "%s has a grade (%s)" % [id, grade])
			if not GameData.is_unique(id):
				_check((grade == "masterwork") == GameData.is_late(id), "%s: its people's last grade is Masterwork" % id)
	_check(GameData.item_grade("orc_cleaver") == "common" and GameData.item_grade("orc_butcher_slab") == "quality"
		and GameData.item_grade("orc_maw_cleaver") == "masterwork" and GameData.item_grade("the_toll_taker") == "named",
		"the orc cleaver's ladder: Common to Masterwork; the Toll-taker Named")
	_check(GameData.item_grade("chainmail") == "professional" and GameData.item_grade("fangs") == "", "armor has its grade (33e); fangs have none")
	_check(GameData.next_on_path("sword") == "arming_sword" and GameData.next_on_path("mercy_of_saint_ilse") == ""
		and GameData.next_on_path("woodcutter_axe") == "war_axe", "the next weapon up a path")
	_check(not GameData.is_late("battle_axe") and GameData.item_grade("battle_axe") == "professional", "the battle axe is Professional now")
	# Shown: the summary names the grade, the tooltip says what it is, where it is sold and what comes next.
	_check(GameData.item_summary("broadsword").begins_with("sword (Professional)"), "the summary names the grade")
	var tip := GameData.item_details("sword")
	_check(tip.contains("Grade: Common, 1 of 5") and tip.contains("Sold in every market") and tip.contains("Next up its path: Arming sword (Quality)"),
		"the tooltip explains the grade")
	_check(GameData.item_details("knights_sword").contains("Grade: Masterwork") and not GameData.item_details("knights_sword").contains("Sold in every"),
		"a Masterwork weapon's tooltip leaves the selling to its late line")
	# Markets: Common weapons only, but for the rare find (step 42b); castles' quartermasters up to Professional.
	for kind in Town.KINDS:
		var town := Town.new()
		town.kind = kind
		var grades := {}
		for i in 80:
			town.refresh_market(_rng, i, 0)
			for id in town.market:
				if GameData.WEAPONS.has(id) and id != town.find:
					grades[GameData.item_grade(id)] = true
		if kind != "castle":
			_check(grades.keys() == ["common"], "a %s's market sells Common weapons only (%s)" % [kind, grades.keys()])
		else:
			_check(grades.has("common") and grades.has("quality") and grades.has("professional") and not grades.has("named")
				and not grades.has("masterwork"), "a %s sells Common to Professional weapons early on (%s)" % [kind, grades.keys()])


# ------------------------------------------------------------------ step 23c: named pieces

func _test_named_pieces() -> void:
	var ids := GameData.unique_ids()
	_check(ids.size() >= 12, "a dozen named pieces or more (%d)" % ids.size())
	var slots := {}
	for id in ids:
		slots[GameData.item_slot(id)] = true
		_check(str(GameData.item(id).get("story", "")) != "", "%s has a story" % id)
		_check(GameData.item_details(id).contains("One of a kind"), "%s says it is one of a kind" % id)
		_check(GameData.is_loot_only(id) and not GameData.is_late(id), "%s is never sold" % id)
		_check(PixelArt.item_texture(id) != null, "%s has an icon" % id)
	_check(slots.size() == 9, "named pieces for every slot but the usable item and the hooves (33f: the legs and feet too; 45a: the barding) (%s)" % [slots.keys()])
	var city := Town.new()
	city.kind = "city"
	var sold := false
	for i in 60:
		city.refresh_market(_rng, i, 2)
		if city.market.any(func(id): return GameData.is_unique(id)):
			sold = true
	_check(not sold, "no market ever sells a named piece")
	# Found once: the pick skips what was found and what the company holds.
	var keep_company := Game.company
	var keep_stash := Game.stash
	var keep_found := Game.found_uniques
	Game.company = [Combatant.create("swordsman", _rng, false)]
	Game.stash = []
	Game.found_uniques = []
	var dice := RandomNumberGenerator.new()
	dice.seed = 9
	Game.company[0].set_gear("right_hand", "mercy_of_saint_ilse")
	Game.stash = ["the_doorward"]
	var seen := {}
	for i in 300:
		seen[Game.pick_unique(dice)] = true
	_check(not seen.has("mercy_of_saint_ilse") and not seen.has("the_doorward"), "a piece the company holds is not found again")
	_check(Game.pick_unique(dice, ["accessory"]) in ["tusk_of_the_first_chief", "ring_of_the_drowned_queen"], "a pick can ask for a slot")
	for i in 50:
		_check(not bool(GameData.item(Game.pick_unique(dice, ["right_hand"], 0)).get("ranged", false)), "a melee chief gets no bow")
	var lair := Lair.create(1, "bandit_camp", Vector2i(3, 3), dice)
	lair.tier = 3
	_check(Game.lair_hoard(lair, dice) == "", "a very strong lair keeps no named piece")
	lair.tier = 4
	var hoard := Game.lair_hoard(lair, dice)
	_check(GameData.is_unique(hoard), "a deadly lair's hoard holds one (%s)" % hoard)
	Game.stash = []
	Game.stash_loot([hoard])
	_check(Game.found_uniques == [hoard] and Game.stash == [hoard] and not Game.stash_wear.has(hoard), "looted: found for good, and whole")
	Game.found_uniques = ids.duplicate()
	_check(Game.pick_unique(dice) == "" and Game.lair_hoard(lair, dice) == "", "once all are found, none turns up again")
	# Saves keep them; an older save has found none.
	var d := Game.to_save_dict()
	_check(d.get("found_uniques", []).size() == ids.size(), "a save keeps the pieces found")
	_check(SaveSystem.SAVE_VERSION >= 45, "the save version knows the named pieces")
	# A late chief carries one and always drops it; the rank and file never do.
	Game.found_uniques = []
	Game.stash = []
	var b := _make_battle()
	var carried := 0
	var dropped := 0
	for i in 40:
		b._enemy_roster = b._create_army(["robber_baron", "deserter", "raider"], true, 5)
		var named: Array = []
		for c in b._enemy_roster:
			for slot in GameData.GEAR_SLOTS:
				if GameData.is_unique(c.gear(slot)):
					named.append([c.kit_id, c.gear(slot)])
		if not named.is_empty():
			carried += 1
			_check(named.size() == 1 and named[0][0] == "robber_baron", "only the chief carries a named piece (%s)" % [named])
			if b._roll_item_loot().has(named[0][1]):
				dropped += 1
		var low := b._create_army(["raider_chief", "raider"], true, 3)
		_check(not low.any(func(c): return GameData.GEAR_SLOTS.any(func(s): return GameData.is_unique(c.gear(s)))), "a very strong band's chief carries none")
	_check(carried > 5 and carried < 35, "a legendary chief carries one about half the time (%d of 40)" % carried)
	_check(dropped == carried, "and always leaves it behind")
	Game.company = keep_company
	Game.stash = keep_stash
	Game.found_uniques = keep_found
	var c := Combatant.create("robber_baron", _rng, true)
	c.set_gear("chest", "gilded_hauberk")
	c.set_gear("head", "crown_helm_of_hrafn")
	_check(PixelArt.unit_texture(c, GameData.TEAM_ENEMY) != null, "a figure in the gilded hauberk and the crown-helm")

# ------------------------------------------------------------------ step 23e: the beasts' actions and skills

func _test_beast_actions() -> void:
	# Each beast has a second action besides its bite (or its spit), and skills of its own from birth.
	var own := {"wolf": ["hamstring"], "warg": ["drag_down"], "dire_wolf": ["bone_breaker", "shake_and_fling"], "giant_spider": ["web"],
		"spider_broodmother": ["cocoon"], "spitting_spider": ["blinding_spit"]}
	var skills := {"wolf": ["pack_hunter", "scent_of_blood"], "warg": ["tearing_jaws", "pack_leader"], "dire_wolf": ["bloodlust", "hide_like_iron"],
		"giant_spider": ["venom", "eight_eyes"], "spider_broodmother": ["venom", "mother_of_the_brood"], "spitting_spider": ["venom", "corrosive"]}
	for kit_id in own:
		var beast := Combatant.create(kit_id, _rng, true)
		var acts := beast.action_ids()
		_check((own[kit_id] as Array).all(func(id): return acts.has(id)) and (acts.has("bite") or acts.has("spit")),
			"a %s can %s, besides its own blow (%s)" % [kit_id, own[kit_id], acts])
		_check((skills[kit_id] as Array).all(func(id): return beast.knows(id)), "... and knows %s" % [skills[kit_id]])
		for id in own[kit_id]:
			_check(GameData.ACTIONS.has(id) and GameData.ACTIONS[id].has("on_hit"), "... %s does something besides its damage" % id)
	# Thick hide adds to the hide's armor; Pack hunter is a flanker's bonus.
	# Steps 38c and 38d: three actions of its own for each of the wolves and the spiders, no other monster's, and passives nobody
	# else has (the spiders share their Venom).
	var packs := {"wolf": ["hamstring", "harry", "circle_the_prey"], "warg": ["drag_down", "lunge", "call_the_hunt"],
		"dire_wolf": ["bone_breaker", "dread_howl", "shake_and_fling"], "giant_spider": ["web", "pounce", "reel_in"],
		"spitting_spider": ["blinding_spit", "acid_spatter", "scuttle_back"], "spider_broodmother": ["spawn", "cocoon", "silk_the_ground"],
		"boar": ["bowl_over", "charge", "toss"], "great_boar": ["trample", "stand_at_bay", "shoulder_barge"],
		"razorback": ["razor_sweep", "gouging_run", "shake_it_off"]}
	for kit_id in packs:
		var one := Combatant.create(kit_id, _rng, true)
		_check(one.action_ids().slice(1, 4) == packs[kit_id] and ["bite", "spit", "gore"].has(one.action_ids()[0]), "%s: a bite and three actions of its own (%s)" % [kit_id, one.action_ids()])
		for w in GameData.WEAPONS:
			if w != one.gear("right_hand"):
				_check(not packs[kit_id].any(func(id): return GameData.WEAPONS[w].get("actions", []).has(id)), "%s has none of the %s's" % [w, kit_id])
		_check(GameData.KITS[kit_id]["skills"].size() in [2, 3] and GameData.KITS[kit_id]["skills"].all(func(s): return ["venom", "dies_hard"].has(s) or GameData.KITS.keys().all(func(k): \
			return k == kit_id or Pets.is_kind(k) or not GameData.KITS[k].get("skills", []).has(s))), "%s: two or three passives, its own (but the spiders' Venom, the big boars' Dies hard)" % kit_id)
	_check(Combatant.create("wolf", _rng, true).skill_mod("flank_hit") == 10, "a wolf hunts as a pack: +10 to hit beside a packmate")
	# The spiderling: tiny, quick, of the spiders' kin, in no brood that comes by itself.
	var tiny := Combatant.create("spiderling", _rng, true)
	_check(tiny.max_hp == 10 and tiny.action_ids()[0] == "bite" and GameData.kin_of("spiderling") == "spiders" and tiny.initiative >= 130, "a spiderling: 10 Health, quick, a bite")
	_check(not str(GameData.FACTIONS).contains("spiderling"), "... only ever spawned")
	# Nobody in the company can learn them.
	var merc := Combatant.create_recruit("hunter", _rng, "human")
	_check(not ["pack_hunter", "venom", "tearing_jaws", "elder", "bloodlust", "pack_leader", "swarm"].any(func(id): return merc.in_pool(id)), "no mercenary learns the beasts' skills")
	# Step 23e-2: a deadly or legendary pack's beasts are Elders: harder bites, that go for the gaps.
	for tier in [3, 4, 5]:
		var beast := Combatant.create("wolf", _seeded(7), true, "beast", tier)
		_check(beast.has_skill("elder") == (tier >= GameData.BEAST_ELDER_TIER), "a wolf of a tier %d pack %s an Elder" % [tier, "is" if tier >= GameData.BEAST_ELDER_TIER else "is not"])
	var elder := Combatant.create("wolf", _seeded(7), true, "beast", 5)
	var plain := Combatant.create("wolf", _seeded(7), true, "beast", 0)
	_check(elder.weapon_damage() == plain.weapon_damage() + Vector2i(4, 4), "an Elder bites 4 harder (%s against %s)" % [elder.weapon_damage(), plain.weapon_damage()])
	_check(is_equal_approx(elder.armor_through().x, plain.armor_through().x + 0.10), "... and a tenth more of the bite past the armor (%.2f against %.2f)" % [elder.armor_through().x, plain.armor_through().x])
	var dire_elder := Combatant.create("dire_wolf", _seeded(7), true, "beast", 4)
	_check(is_equal_approx(dire_elder.armor_through().x, 0.30), "a late dire wolf's bite: 30%% past the armor (%.2f)" % dire_elder.armor_through().x)
	# Bigger late packs and broods: three dire wolves and four spitters in a legendary one.
	var lp: Array = GameData.FACTIONS["wolves"]["tiers"][5]
	var lb: Array = GameData.FACTIONS["spiders"]["tiers"][5]
	_check(lp.count("dire_wolf") == 3 and lp.size() == 11 and lb.count("spitting_spider") == 4 and lb.size() == 11,
		"a legendary pack: 11 with 3 dire wolves; a legendary brood: 11 with 4 spitters")
	# A deadly or legendary pack's beasts are born older (and bigger).
	for tier in [3, 5]:
		var young := Combatant.create("wolf", _seeded(7), true, "beast", 0)
		var old := Combatant.create("wolf", _seeded(7), true, "beast", tier)
		_check(old.level == young.level + int(GameData.BEAST_TIER_LEVELS[tier]),
			"a wolf of a tier %d pack is born %d levels up (%d against %d)" % [tier, GameData.BEAST_TIER_LEVELS[tier], old.level, young.level])
	# The battle tells what each does.
	var b := _make_battle()
	var dire := _add_unit(b, "dire_wolf", GameData.TEAM_ENEMY, Vector2i(3, 3))
	var spitter := _add_unit(b, "spitting_spider", GameData.TEAM_ENEMY, Vector2i(3, 5))
	var spider := _add_unit(b, "giant_spider", GameData.TEAM_ENEMY, Vector2i(3, 7))
	for pair in [[dire, "bone_breaker"], [dire, "dread_howl"], [dire, "shake_and_fling"], [spitter, "blinding_spit"], [spider, "web"], [spider, "pounce"], [spider, "reel_in"], [spitter, "acid_spatter"], [spitter, "scuttle_back"]]:
		_check(b.action_desc(pair[0], pair[1]).length() > 40, "the %s's tooltip says what it does" % pair[1])
	for id in ["tearing_jaws", "elder"]:
		_check(str(GameData.SKILLS[id].get("desc", "")).length() > 40 and GameData.SKILLS[id]["branch"] == "beast", "%s: a Beast skill that says what it does" % id)


# ------------------------------------------------------------------ step 23f: each faction's own gear

func _test_faction_gear() -> void:
	# No kit of orcs, goblins or the undead wears or carries a man's piece, nor a piece of another maker.
	var wrong: Array = []
	for kit_id in GameData.KITS:
		var kit: Dictionary = GameData.KITS[kit_id]
		var maker := GameData.race_maker(str(kit.get("race", "")))
		if maker == "":
			continue
		var ids: Array = Array(kit.get("weapons", [])) + [kit.get("own_shield", "")]
		for slot in ["right_hand", "chest", "head", "left_hand"]:
			ids.append(kit.get(slot, ""))
		for id in ids:
			if str(id) != "" and str(GameData.item(str(id)).get("faction", "")) != maker:
				wrong.append("%s: %s" % [kit_id, id])
	_check(wrong.is_empty(), "the orcs', goblins' and undead's kits hold only their own make (wrong: %s)" % [wrong])
	# Every faction's ladder stays within its maker, and ends in a piece of the late game.
	var crossing: Array = []
	for from in GameData.UPGRADES:
		var a := str(GameData.item(str(from)).get("faction", ""))
		var b := str(GameData.item(str(GameData.UPGRADES[from])).get("faction", ""))
		if (a != "" or b != "") and a != b:
			crossing.append("%s>%s" % [from, GameData.UPGRADES[from]])
	_check(crossing.is_empty(), "no upgrade crosses makers (%s)" % [crossing])
	for maker in ["orc", "goblin", "undead"]:
		var items: Array = (GameData.WEAPONS.keys() + GameData.ARMORS.keys()).filter(func(id): return GameData.item(id).get("faction", "") == maker and not GameData.item(id).get("unique", false))
		var slots := {}
		for id in items:
			var where := "thrown" if GameData.is_thrown(id) else GameData.item_slot(id)  # step 23h-3: thrown ones apart from the shields
			slots[where] = int(slots.get(where, 0)) + 1
		_check(items.all(func(id): return GameData.item(id).get("loot_only", false)), "the %s gear is loot only" % maker)
		_check(int(slots.get("chest", 0)) == 4 and int(slots.get("head", 0)) == 4 and int(slots.get("left_hand", 0)) == 4,
			"the %s have four grades of body armor, helmets and shields (%s)" % [maker, slots])
		_check(items.filter(func(id): return GameData.is_late(id)).size() >= 6, "... and a legendary grade of each")
		_check(items.all(func(id): return str(GameData.item(id).get("name", "")) != "" and str(GameData.item(id).get("desc", "")).length() > 15),
			"every %s piece has a name and says what it is" % maker)
	# Their warbands upgrade along their own ladders only, the legendary step only in the late warbands.
	for kit_id in ["orc_ironback", "goblin_overseer", "barrow_king", "skeleton", "goblin_skirmisher"]:
		for seed in 6:
			var m := Combatant.create(kit_id, _seeded(seed), true, GameData.kit_race(kit_id), 5)
			for i in 4:
				m.upgrade_gear(_seeded(seed * 10 + i), 1.0)
			var maker := GameData.race_maker(m.race_id)
			for slot in ["right_hand", "chest", "head", "left_hand"]:
				var id := m.gear(slot)
				if id != "" and str(GameData.item(id).get("faction", "")) != maker:
					wrong.append("%s %s" % [kit_id, id])
	_check(wrong.is_empty(), "a legendary warband's upgraded gear is still its own make (%s)" % [wrong])
	var mid := Combatant.create("orc_warlord", _seeded(4), true, "orc", 2)
	for i in 4:
		mid.upgrade_gear(_seeded(40 + i), 0.5)
	_check(["chest", "head", "right_hand", "left_hand"].all(func(s): return not GameData.is_late(mid.gear(s))), "no legendary piece below the late warbands")
	# A man never steps into an orc's piece; an orc chief never carries a man's named piece.
	var man := Combatant.create("raider", _seeded(5), true, "human", 5)
	man.set_gear("right_hand", "orc_cleaver")
	man.upgrade_gear(_seeded(6), 1.0)
	_check(man.gear("right_hand") == "orc_cleaver", "a raider with a looted cleaver does not climb the orcs' ladder")
	var keep_found: Array = Game.found_uniques.duplicate()
	Game.found_uniques = []
	var picks := {}
	for i in 40:
		picks[Game.pick_unique(_seeded(i), [], -1, "orc")] = true
	Game.found_uniques = keep_found
	_check(picks.keys().all(func(id): return id == "" or GameData.item(id).get("faction", "") == "orc") and picks.has("the_toll_taker"),
		"an orc chief's named piece is an orc's (%s)" % [picks.keys()])
	# The tooltip says who made it, and where its legendary grade is found.
	_check(GameData.item_details("orc_hide_jerkin").contains("Orc make") and GameData.item_details("orc_skullreaver").contains("legendary grade")
		and not GameData.item_details("orc_skullreaver").contains("Masterwork: sold"), "a faction piece's tooltip: its maker, never sold, its grade")
	_test_whose_armor_fits()
	# The pictures: each new body armor borrows a layer until it is painted.
	for id in ["orc_pot_plates", "goblin_lizard_scale", "barrow_plate"]:
		_check(not Paperdoll.worn_layers("", id).is_empty(), "%s borrows a picture" % id)
	var orc := Combatant.create("orc_ironback", _seeded(2), true, "orc")
	_check(PixelArt.unit_texture(orc, GameData.TEAM_ENEMY) != null, "an ironback in his own gear is drawn")


## The owner, 2026-12-22: armor is cut for a body. Orcs' and goblins' fits only them, the undead's (but the grave clothes)
## the free peoples too; weapons, shields and accessories are for anyone.
func _test_whose_armor_fits() -> void:
	var wrong: Array = []
	for race_id in ["human", "dwarf", "elf", "winged", "centaur"]:
		var m := Combatant.create_recruit("hunter", _seeded(3), race_id)
		m.set_gear("right_hand", "sword")
		for id in GameData.ARMORS:
			var maker := str(GameData.item(id).get("faction", ""))
			var slot := GameData.item_slot(id)
			if not m.has_slot(slot) or slot == "left_hand":
				continue
			var fits: bool = not ["chest", "head", "legs", "feet"].has(slot) or maker == "" \
				or (maker == "undead" and not ["grave_wrappings", "grave_cap"].has(id))
			if m.can_equip(id) != fits or (m.equip_block_reason(id) == "") != fits:
				wrong.append("%s %s" % [race_id, id])
	_check(wrong.is_empty(), "the free peoples wear their own armor and the undead's, never an orc's or a goblin's (%s)" % [wrong])
	var man := Combatant.create_recruit("hunter", _seeded(4), "human")
	man.set_gear("right_hand", "sword")
	_check(man.can_equip("crown_helm_of_hrafn") and man.can_equip("orc_door_shield") and man.can_equip("orc_cleaver") and man.can_equip("goblin_shiv"),
		"the barrow king's helm, and anyone's weapons and shields")
	_check(man.equip_block_reason("orc_black_warplate").contains("too big") and man.equip_block_reason("goblin_shadow_mail").contains("too small")
		and man.equip_block_reason("grave_cap").contains("dead"), "and the reason says why it does not fit")
	var before := man.gear("chest")
	man.bag_put("orc_black_warplate")
	_check(not man.swap_from_bag(0) and man.gear("chest") == before and man.bag.size() == 1, "nor is it worn from the bag, where it may be carried")
	var orc := Combatant.create("orc_warrior", _seeded(4), true, "orc")
	_check(orc.can_equip("orc_black_warplate") and not orc.can_equip("chainmail") and not orc.can_equip("goblin_shadow_mail"), "an orc wears only orcs' armor")
	_check(GameData.item_details("orc_hide_jerkin").contains("only orcs can wear it") and GameData.item_details("goblin_red_cap").contains("only goblins can wear it")
		and GameData.item_details("barrow_plate").contains("the company can wear it") and GameData.item_details("grave_cap").contains("only the dead")
		and GameData.fit_tip("orc_cleaver") == "" and GameData.fit_tip("chainmail") == "", "the tooltip says who can wear it")
	# A save from before with somebody in an orc's armor: it goes to the stash, as worn as it was; the rest stays on.
	var keep := {"company": Game.company, "stash": Game.stash.duplicate(), "wear": Game.stash_wear.duplicate(true)}
	Game.company = [man] as Array
	Game.stash.clear()
	Game.stash_wear = {}
	man.set_gear("chest", "orc_scrap_mail")
	man.set_wear("chest", 20)
	man.set_gear("head", "barrow_visor")
	Game._store_misfits(man)
	_check(man.gear("chest") == "" and man.gear("head") == "barrow_visor" and Game.stash == ["orc_scrap_mail"] and Game.stash_entry_wear(0) == 20,
		"an old save's orc mail is taken off into the stash, its wear kept; the barrow visor stays (%s)" % [Game.stash])
	Game._store_misfits(man)
	_check(Game.stash.size() == 1, "and once only")
	_check(load("res://scripts/ui/market_view.gd").company_compare("orc_pot_plates").contains("Nobody"), "the market says nobody can wear it")
	Game.company = keep["company"]
	Game.stash.assign(keep["stash"])
	Game.stash_wear = keep["wear"]


# ------------------------------------------------------------------ step 23e-3: the orcs a real threat

func _test_orcs_threat() -> void:
	# Every orc is born with Blood fury; those of a very strong warband or worse are Too stubborn to fall.
	for tier in [0, 2, 3, 5]:
		var orc := Combatant.create("orc_warrior", _seeded(11), true, "orc", tier)
		_check(orc.has_skill("blood_fury"), "a tier %d orc has Blood fury" % tier)
		_check(orc.has_skill("too_stubborn_to_fall") == (tier >= GameData.ORC_STUBBORN_TIER),
			"a tier %d orc %s too stubborn to fall" % [tier, "is" if tier >= GameData.ORC_STUBBORN_TIER else "is not"])
	_check(not Combatant.create("raider", _seeded(11), true, "human", 5).has_skill("blood_fury"), "a raider has no Blood fury")
	var merc := Combatant.create_recruit("hunter", _rng, "human")
	_check(not ["blood_fury", "too_stubborn_to_fall"].any(func(id): return merc.in_pool(id)), "no mercenary learns the orcs' skills")
	# The orcs' weapons get better with the warband, on their own ladder (step 23f).
	var c := Combatant.create("orc_warrior", _seeded(11), true, "orc", 5)
	c.set_gear("right_hand", "orc_cleaver")
	for i in 3:
		c.upgrade_gear(_seeded(3 + i), 1.0)
	_check(c.gear("right_hand") == "orc_maw_cleaver", "a legendary orc's cleaver can reach the Maw of the Clan (%s)" % c.gear("right_hand"))
	# The late hordes: more bloodragers, skullbreakers and ironbacks, fewer tuskers (step 23h-4: the skullbreakers).
	var legend: Array = GameData.FACTIONS["orcs"]["tiers"][5]
	_check(legend.count("orc_ironback") == 2 and legend.count("orc_bloodrager") == 2 and legend.count("orc_skullbreaker") == 2
		and legend.count("orc_shield_tusk") == 1 and legend.has("orc_great_warchief"), "the great horde: 2 ironbacks, 2 bloodragers, 2 skullbreakers, a shield-tusk, under a great warchief")
	for id in ["blood_fury", "too_stubborn_to_fall"]:
		_check(str(GameData.SKILLS[id].get("desc", "")).length() > 40 and GameData.SKILLS[id]["branch"] == "orc", "%s: an Orc skill that says what it does" % id)


# ------------------------------------------------------------------ step 23h-4: orcs of many kinds

func _test_orc_kinds() -> void:
	var lines := _weapon_lines("orc", ["orc_cleaver", "orc_axe", "spiked_club", "orc_stone_hammer", "orc_great_cleaver", "orc_great_axe",
		"orc_maul", "orc_heavy_javelin", "orc_throwing_axe"])
	_check(lines["one"] >= 4 and lines["two"] >= 3 and lines["thrown"] >= 2, "one-handed, two-handed and thrown lines (%s)" % lines)
	_test_orc_kits()


## Steps 23h-4 and 23h-5: every weapon line of a maker climbs four grades of its own: the same family and grip, each harder
## than the last, the last of the late game. How many lines of each grip.
func _weapon_lines(maker: String, starts: Array) -> Dictionary:
	var lines := {"one": 0, "two": 0, "thrown": 0, "ranged": 0}
	for start in starts:
		var chain: Array = [start]
		while GameData.UPGRADES.has(chain[-1]) and chain.size() < 8:
			chain.append(str(GameData.UPGRADES[chain[-1]]))
		_check(chain.size() == 4, "%s: four grades (%s)" % [start, chain])
		var first := GameData.item(start)
		for i in range(1, chain.size()):
			var a := GameData.item(chain[i - 1])
			var b := GameData.item(chain[i])
			_check(a["family"] == b["family"] and bool(a.get("two_handed", false)) == bool(b.get("two_handed", false))
				and int(b["max_dmg"]) > int(a["max_dmg"]), "%s follows %s in its line, and hits harder" % [chain[i], chain[i - 1]])
		_check(GameData.is_late(chain[-1]) and chain.slice(0, -1).all(func(id): return not GameData.is_late(id)), "%s's line ends in the late game" % start)
		_check(chain.all(func(id): return GameData.item(id).get("faction", "") == maker and PixelArt.item_texture(id) != null),
			"%s's line: %s make, each with an icon" % [start, maker])
		var grip := "thrown" if GameData.is_thrown(start) else ("ranged" if bool(first.get("ranged", false)) \
			else ("two" if bool(first.get("two_handed", false)) else "one"))
		lines[grip] += 1
	return lines


func _test_orc_kits() -> void:
	# The new kinds: a shield line, hurlers with spares, the mauls.
	var tusk := Combatant.create("orc_shield_tusk", _seeded(5), true, "orc", 2)
	_check(tusk.has_shield() and not tusk.is_two_handed(), "a shield-tusk holds a shield")
	for kit_id in ["orc_spear_hurler", "orc_axe_hurler"]:
		var h := Combatant.create(kit_id, _seeded(6), true, "orc", 1)
		_check(h.holds_thrown() and h.bag.size() == 2, "a %s throws, with two spares in the bag" % kit_id)
	var breaker := Combatant.create("orc_skullbreaker", _seeded(7), true, "orc", 3)
	_check(breaker.is_two_handed() and breaker.gear("left_hand") == "", "a skullbreaker swings with both hands")
	for kit_id in ["orc_shield_tusk", "orc_spear_hurler", "orc_axe_hurler", "orc_skullbreaker"]:
		_check(PixelArt.unit_texture(Combatant.create(kit_id, _seeded(8), true, "orc"), GameData.TEAM_ENEMY) != null, "a %s is drawn" % kit_id)
	# Almost no bows: hurlers in every warband, an archer only now and then, in the strong ones.
	var bows := 0
	var throwers := 0
	var kinds := {}
	for tier in GameData.MAX_TIER + 1:
		for i in 12:
			var army: Array = EnemyParty.create(1, tier, _rng, "orcs").army
			bows += army.count("orc_archer")
			throwers += army.count("orc_spear_hurler") + army.count("orc_axe_hurler")
			for kit_id in army:
				kinds[kit_id] = true
		var fixed: Array = Array(GameData.FACTIONS["orcs"]["tiers"][tier]).filter(func(e): return e is String)
		_check(not fixed.has("orc_archer"), "a tier %d horde has no archer for sure" % tier)
	_check(throwers > bows * 4, "the orcs throw far more than they shoot (%d throwers, %d archers)" % [throwers, bows])
	_check(kinds.size() >= 9, "many kinds of orcs in the warbands (%d)" % kinds.size())


# ------------------------------------------------------------------ step 23h-5: goblins of many kinds

func _test_goblin_kinds() -> void:
	var lines := _weapon_lines("goblin", ["goblin_shiv", "goblin_sickle", "goblin_scrap_sword", "goblin_spear", "goblin_pole_cleaver",
		"goblin_bow", "goblin_crank_bow", "goblin_darts", "goblin_throwing_knives"])
	_check(lines["one"] >= 4 and lines["two"] >= 1 and lines["ranged"] >= 2 and lines["thrown"] >= 2,
		"knives, sickles, swords, spears, polearms, bows, crossbows and thrown lines (%s)" % lines)
	_check(GameData.item_actions("goblin_pole_cleaver").has("sweep"), "a goblin polearm sweeps")
	# Their wits: each new kind has its trick, and the AI's actions for it.
	for pair in [["goblin_netter", "cast_the_net"], ["goblin_snarer", "set_a_snare"], ["goblin_cutthroat", "dirt_in_the_eyes"]]:
		var g := Combatant.create(pair[0], _seeded(9), true, "goblin", 2)
		_check(g.knows(pair[1]) and g.action_ids().has(pair[1]), "a %s has %s" % pair)
	var poisoner := Combatant.create("goblin_poisoner", _seeded(9), true, "goblin", 2)
	_check(poisoner.knows("nightshade") and poisoner.holds_thrown(), "a poisoner's blades and knives poison")
	var pole := Combatant.create("goblin_pole_hand", _seeded(9), true, "goblin", 2)
	_check(pole.is_two_handed() and pole.gear("left_hand") == "", "a pole-hand holds its pole with both hands")
	for kit_id in ["goblin_netter", "goblin_snarer", "goblin_poisoner", "goblin_pole_hand"]:
		_check(PixelArt.unit_texture(Combatant.create(kit_id, _seeded(8), true, "goblin"), GameData.TEAM_ENEMY) != null, "a %s is drawn" % kit_id)
	# The gangs: many kinds, a trick in every one.
	var kinds := {}
	for tier in GameData.MAX_TIER + 1:
		var fixed: Array = Array(GameData.FACTIONS["goblins"]["tiers"][tier]).filter(func(e): return e is String)
		_check(fixed.any(func(k): return ["goblin_snarer", "goblin_netter", "goblin_poisoner"].has(k)), "a tier %d gang fights with wits" % tier)
		for i in 12:
			for kit_id in EnemyParty.create(1, tier, _rng, "goblins").army:
				kinds[kit_id] = true
	_check(kinds.size() >= 10, "many kinds of goblins in the gangs (%d)" % kinds.size())


# ------------------------------------------------------------------ step 41j: the mill-pond; and every enemy's looks

func _test_looks() -> void:
	for faction in GameData.FACTIONS:
		var kinds := {}
		for tier in GameData.FACTIONS[faction]["tiers"]:
			for e in tier:
				kinds[e[0] if e is Array else e] = true
		_check(kinds.size() >= 3, "%s: three kinds at least (%s)" % [faction, kinds.keys()])
	for kit_id in GameData.KITS:
		var kit: Dictionary = GameData.KITS[kit_id]
		if not kit.has("art") or Pets.is_kind(kit_id) or kit["race"] != "beast" or ONE_OF_A_KIND.has(kit_id):
			continue  # (the wagon, the company's own animals; people and the armed dead are dressed, not drawn whole)
		var looks: Array = kit["art"]
		_check((looks.size() >= 3) != OWED_LOOKS.has(kit_id), "%s has %d looks%s" % [kit_id, looks.size(), ": take it off OWED_LOOKS" if looks.size() >= 3 else ", three at least"])
		var pictures := {}
		var names := {}
		for look in looks:
			pictures[(load(PixelArt.BEAST_DIR + look + ".png") as Texture2D).get_image().get_data()] = true
			names[GameData.BEAST_LOOK_NAMES.get(look, "")] = true
		_check(pictures.size() == looks.size() and names.size() == looks.size() and not names.has(""), "%s: each its own picture and its own name" % kit_id)


func _test_pond() -> void:
	_check(not GameData.BEAST_FACTIONS.has("drowned") and ContractTypes.party_types("drowned", true) == ["warband"], "the drowned are no beasts to hunt")
	for tier in GameData.MAX_TIER + 1:
		var army: Array = EnemyParty.create(1, tier, _rng, "drowned").army
		_check(army.size() >= 2 and army.all(func(k): return ["drowned_man", "rusalka", "pond_master"].has(k)) and army.has("pond_master") == (tier >= 2), "%d: %s" % [tier, army])
	var own := {"rusalka": ["song_over_the_water", "comb_the_water", "tickle"], "drowned_man": ["clutch", "pull_to_the_water", "lungful"], "pond_master": ["drag_under", "through_the_water", "open_the_sluice"]}
	for kit_id in own:
		var one := Combatant.create(kit_id, _seeded(4), true)
		_check(one.action_ids().slice(0, 4) == ["clout"] + own[kit_id] and GameData.kin_of(kit_id) == "drowned", "%s: a clout and three actions of its own (%s)" % [kit_id, one.action_ids()])
		for w in GameData.WEAPONS:
			_check(w == one.gear("right_hand") or not own[kit_id].any(func(id): return GameData.WEAPONS[w].get("actions", []).has(id)), "%s has none of the %s's" % [w, kit_id])
		_check(one.has_trait("undead") == (kit_id == "drowned_man"), "%s: dead or not" % kit_id)
	var ponds := 0
	for seed_value in range(1, 9):
		var w := _world("medium", seed_value * 31)
		for l in w.lairs.filter(func(l): return l.kind == Lair.POND):
			ponds += 1
			_check(w.fits_special(Lair.POND, l.cell) and w.terrain_at(l.cell) != WorldState.Terrain.SWAMP, "seed %d: a mill-pond stands by a river or a lake" % seed_value)
	_check(ponds >= 6, "most worlds have one (%d of 8)" % ponds)


# ------------------------------------------------------------------ step 41i: the bronze birds

func _test_birds() -> void:
	_check(GameData.BEAST_FACTIONS.has("birds") and ContractTypes.party_types("birds", true) == ["hunt"], "a flock is hunted")
	for tier in GameData.MAX_TIER + 1:
		var army: Array = EnemyParty.create(1, tier, _rng, "birds").army
		_check(army.size() >= 2 and army.all(func(k): return ["bronze_bird", "bronze_shrike", "old_bronze"].has(k)) and army.has("old_bronze") == (tier >= 2), "a tier %d flock: %s" % [tier, army])
	var own := {"bronze_shrike": ["dive", "snatch_up", "thorn_feather"], "bronze_bird": ["bronze_rain", "take_wing", "pick_the_wound"], "old_bronze": ["wing_of_knives", "foul_the_ground", "clatter"]}
	for kit_id in own:
		var one := Combatant.create(kit_id, _seeded(4), true)
		_check(one.action_ids().slice(1, 4) == own[kit_id] and GameData.kin_of(kit_id) == "birds", "%s: its blow and three actions of its own (%s)" % [kit_id, one.action_ids()])
		for w in GameData.WEAPONS:
			_check(w == one.gear("right_hand") or not own[kit_id].any(func(id): return GameData.WEAPONS[w].get("actions", []).has(id)), "%s has none of the %s's" % [w, kit_id])
		_check(GameData.KITS[kit_id]["skills"].all(func(s): return GameData.SKILLS.has(s) and GameData.KITS.keys().all(func(k): return k == kit_id or not GameData.KITS[k].get("skills", []).has(s))), "%s: passives of its own" % kit_id)
	_check(Combatant.create("bronze_bird", _seeded(4), true).can_fly() and not Combatant.create("old_bronze", _seeded(4), true).can_fly(), "the old one flies no more")
	# The roost: only in a swamp, one to a world, and nothing else in the world moves for it.
	var roosts := 0
	for seed_value in range(1, 13):
		var w := _world("medium", seed_value * 31)
		var found := w.lairs.filter(func(l): return l.kind == Lair.ROOST)
		_check(found.size() <= 1 and found.all(func(l): return w.terrain_at(l.cell) == WorldState.Terrain.SWAMP), "seed %d: a roost stands in a swamp" % seed_value)
		_check(w.lairs.slice(0, w.lair_target() - 1).all(func(l): return Lair.KIND_ORDER.has(l.kind)) or w.lairs.size() < w.lair_target(), "seed %d: after the others" % seed_value)
		roosts += found.size()
		_check(w.add_special(Lair.ROOST, 0.0, 5) == null or found.is_empty(), "never a second one")
		if not found.is_empty():
			w.remove_lair(found[0].id)
			_check(w.add_special(Lair.ROOST, 0.0, 5) != null, "gone, another flock may come")
	_check(roosts >= 4, "most worlds with swamps have their birds (%d of 12)" % roosts)


# ------------------------------------------------------------------ step 29: the gold ants

func _test_ants() -> void:
	# A beast brood, hunted, of the warm dry lands; its hill keeps three times a lair's gold.
	_check(GameData.BEAST_FACTIONS.has("ants") and ContractTypes.BEASTS.has("ants"), "the gold ants are beasts, hunted")
	_check(ContractTypes.party_types("ants", true) == ["hunt"], "a brood is a hunt contract")
	var hill: Dictionary = Lair.KINDS["ant_hill"]
	_check(hill["faction"] == "ants" and int(hill.get("hoard", 1)) == 3 and Lair.KIND_ORDER.has("ant_hill"), "the gold-ant hill keeps a big hoard")
	_check(float(hill["regions"][WorldState.Region.DESERT]) > 1.0 and float(hill["regions"][WorldState.Region.NORTH]) < 1.0, "it likes the desert, not the north")
	for tier in GameData.MAX_TIER + 1:
		var army: Array = EnemyParty.create(1, tier, _rng, "ants").army
		_check(army.size() >= 3 and army.all(func(k): return GameData.KITS[k]["race"] == "beast"), "a tier %d brood: beasts, %d of them" % [tier, army.size()])
		_check(army.has("ant_queen") == (tier >= 3), "a tier %d brood %s a queen" % [tier, "has" if tier >= 3 else "has no"])
	# Each kind: its jaws, its skills, and a figure drawn in code until painted.
	var soldier := Combatant.create("ant_soldier", _seeded(4), true, "human", 2)
	_check(soldier.is_beast() and soldier.action_ids().has("lock_jaws"), "a soldier's jaws lock on")
	_check(GameData.ACTIONS["lock_jaws"]["on_hit"] == "grip", "Lock jaws grips")
	var worker := Combatant.create("gold_ant", _seeded(4), true)
	_check(worker.weapon()["ap"] == 3 and worker.knows("swarm") and not worker.action_ids().has("lock_jaws"), "a worker bites quickly, in a swarm")
	# Step 38b: three actions of its own for each, no other monster's; passives of its own; the queen the worst biter of the three.
	var own := {"gold_ant": ["formic_spray", "haul_away", "burrow"], "ant_soldier": ["lock_jaws", "crushing_hold", "shield_the_brood"],
		"ant_queen": ["rally_scent", "call_the_brood", "mark_for_the_brood"]}
	for kit_id in own:
		var ant := Combatant.create(kit_id, _seeded(4), true)
		_check(ant.action_ids().slice(0, 4) == ["bite"] + own[kit_id], "%s: a bite and three actions of its own (%s)" % [kit_id, ant.action_ids()])
		for w in GameData.WEAPONS:
			if w != ant.gear("right_hand"):
				for id in own[kit_id]:
					_check(not GameData.WEAPONS[w].get("actions", []).has(id), "%s is no other's (%s)" % [id, w])
		var passives: Array = GameData.KITS[kit_id]["skills"]
		_check(passives.size() == 2 and passives.all(func(s): return GameData.KITS.keys().all(func(k): return k == kit_id or Pets.is_kind(k) or not GameData.KITS[k].get("skills", []).has(s))),
			"%s: two passives, its own (%s)" % [kit_id, passives])
	var bites := own.keys().map(func(k): return Combatant.create(k, _seeded(4), true).weapon())
	_check(bites[1]["max_dmg"] > bites[0]["max_dmg"] and bites[1]["max_dmg"] > bites[2]["max_dmg"] and int(bites[2]["hit_bonus"]) == -10, "the soldier bites hardest, the queen is no fighter")
	for kit_id in ["gold_ant", "ant_soldier", "ant_queen"]:
		for look in GameData.KITS[kit_id]["art"]:
			# Drawn in code until Gemini paints it (the gold ant is painted since 2026-12-21, animated in 12-frame clips).
			var painted := ResourceLoader.exists(PixelArt.BEAST_DIR + look + ".png")
			_check((painted or PixelArt.is_code_beast(look)) and GameData.BEAST_LOOK_NAMES.has(look), "%s is drawn in code or painted, and named" % look)
			if painted:
				var anims := PixelArt.beast_animations(look)
				_check(anims.size() >= 5 and int(anims["idle"]["frames"]) == 12 and is_equal_approx(float(anims["walk"]["time"]), 0.03),
						"%s plays 12-frame clips at half the time a frame" % look)
			var u := Combatant.create(kit_id, _seeded(5), true)
			u.look_id = look
			var tex := PixelArt.unit_texture(u, GameData.TEAM_ENEMY)
			_check(tex != null and tex.get_width() >= 20, "%s has a figure (%d wide)" % [look, tex.get_width() if tex else 0])
	# On screen: a painted look and a code drawing have pixels of different sizes (PixelArt.pixel_scale).
	var wt := PixelArt.unit_texture(worker, GameData.TEAM_ENEMY)
	var queen := Combatant.create("ant_queen", _seeded(4), true)
	var qt := PixelArt.unit_texture(queen, GameData.TEAM_ENEMY)
	_check(qt.get_width() * PixelArt.pixel_scale(qt) > wt.get_width() * PixelArt.pixel_scale(wt), "the queen is bigger than a worker")
	_check(PixelArt.lair_texture("ant_hill") != PixelArt.lair_texture("bandit_camp"), "the hill has its own map icon")
	# They carry gold dust: a brood pays more than a wolf pack of the same strength.
	var ants := 0
	var wolves := 0
	for k in GameData.FACTIONS["ants"]["tiers"][2]:
		if k is String:
			ants += int(GameData.KITS[k]["loot"])
	for k in GameData.FACTIONS["wolves"]["tiers"][2]:
		if k is String:
			wolves += int(GameData.KITS[k]["loot"])
	_check(ants > wolves, "a brood carries more gold than a pack (%d against %d)" % [ants, wolves])


# ------------------------------------------------------------------ step 23h-6: the undead of many kinds

func _test_undead_kinds() -> void:
	var lines := _weapon_lines("undead", ["rusted_sword", "old_spear", "bearded_axe", "flanged_mace", "rusted_greatsword",
		"barrow_long_axe", "bone_bow", "grave_pilum"])
	_check(lines["one"] >= 4 and lines["two"] >= 2 and lines["ranged"] >= 1 and lines["thrown"] >= 1,
		"swords, spears, axes, maces, greatswords, long axes, bows and pila (%s)" % lines)
	var jav := Combatant.create("grave_javelineer", _seeded(9), true, "skeleton", 1)
	_check(jav.holds_thrown() and jav.bag.size() == 1 and jav.race_id == "skeleton", "a javelineer throws a pilum, a spare in the bag")
	var warden := Combatant.create("barrow_warden", _seeded(9), true, "skeleton", 2)
	_check(warden.is_two_handed() and warden.gear("left_hand") == "", "a barrow warden holds a long sword with both hands")
	var huscarl := Combatant.create("draugr_huscarl", _seeded(9), true, "draugr", 2)
	_check(huscarl.has_shield() and huscarl.race_id == "draugr", "a huscarl holds a shield")
	var reaver := Combatant.create("draugr_reaver", _seeded(9), true, "draugr", 3)
	_check(reaver.is_two_handed() and GameData.item(reaver.gear("right_hand")).get("ignores_shield", false), "a reaver's long axe splits shields")
	for kit_id in ["grave_javelineer", "barrow_warden", "draugr_huscarl", "draugr_reaver"]:
		var u := Combatant.create(kit_id, _seeded(8), true, GameData.kit_race(kit_id))
		_check(u.is_fearless() and PixelArt.unit_texture(u, GameData.TEAM_ENEMY) != null, "a %s is fearless and drawn" % kit_id)
	# Step 38f: one action and one passive of its own for each of the ranks, three actions for the lords; the skeletons' bones.
	var own := {"skeleton": ["heap_of_bones"], "skeleton_archer": ["grave_cold_arrow"], "grave_legionary": ["lock_shields"], "grave_javelineer": ["pilum_in_the_shield"],
		"barrow_warden": ["none_shall_pass"], "draugr": ["grave_grip"], "draugr_huscarl": ["sworn_swap"], "draugr_reaver": ["raiders_rush"], "draugr_champion": ["champions_challenge"],
		"draugr_lord": ["raise_the_fallen", "command_of_the_dead", "grave_chill"], "barrow_king": ["wake_the_host", "word_of_the_king", "crowns_due"]}
	for kit_id in own:
		var kit: Dictionary = GameData.KITS[kit_id]
		var dead := Combatant.create(kit_id, _seeded(8), true, GameData.kit_race(kit_id))
		_check(kit["actions"] == own[kit_id] and own[kit_id].all(func(id): return dead.action_ids().has(id)), "a %s has its own on top of its gear's (%s)" % [kit_id, dead.action_ids()])
		_check(GameData.KITS.keys().all(func(k): return k == kit_id or not GameData.KITS[k].get("actions", []).any(func(id): return own[kit_id].has(id))), "... and nobody else has it")
		_check(kit["skills"].has("reassemble") == (kit["race"] == "skeleton"), "the bones of a %s %s stand up again" % [kit_id, "may" if kit["race"] == "skeleton" else "do not"])
		var mine: Array = kit["skills"].filter(func(s): return s != "reassemble")
		_check(mine.size() == (2 if kit.get("leader", false) else 1) and mine.all(func(s): return GameData.KITS.keys().all(func(k): return k == kit_id or not GameData.KITS[k].get("skills", []).has(s))),
			"... with a passive of its own (%s)" % [mine])
	# Step 38g: the same for the orcs; the passives from their kits alone, whatever else they learn.
	var orcs := {"orc_whelp": [["prove_yourself"], ["eager"]], "orc_warrior": [["tusk_butt"], ["thick_skull"]], "orc_bloodrager": [["blood_frenzy"], ["feeds_on_pain"]],
		"orc_ironback": [["iron_advance"], ["ironback"]], "orc_shield_tusk": [["spiked_ram"], ["wall_of_tusks"]], "orc_spear_hurler": [["pinning_throw"], ["strong_arm"]],
		"orc_axe_hurler": [["two_at_once"], ["close_throw"]], "orc_skullbreaker": [["skull_splitter"], ["trophy_taker"]],
		"orc_warlord": [["bellowed_order", "blood_oath", "make_an_example"], ["fear_of_the_chief"]],
		"orc_warchief": [["drive_them_forward", "throw_down", "hunt_the_chief"], ["warchiefs_due", "fear_of_the_chief"]],
		"orc_great_warchief": [["gather_the_clans", "bone_banner", "earth_shaker"], ["feared_above_all"]]}
	for kit_id in orcs:
		var kit: Dictionary = GameData.KITS[kit_id]
		_check(kit["actions"] == orcs[kit_id][0] and kit["skills"] == orcs[kit_id][1], "a %s has its own kit" % kit_id)
		_check(GameData.KITS.keys().all(func(k): return k == kit_id or not GameData.KITS[k].get("actions", []).any(func(id): return orcs[kit_id][0].has(id))), "... and nobody else its actions")
		for i in 6:
			var orc := Combatant.create(kit_id, _seeded(40 + i), true, "orc")
			var ranks: Array = orc.skills.filter(func(s): return GameData.SKILLS[s].get("kit_only", false))
			_check(orcs[kit_id][0].all(func(id): return orc.action_ids().has(id) or (GameData.ACTIONS[id].has("hand") and not orc.holds_thrown()) or (GameData.ACTIONS[id].has("shield") and not orc.has_shield())) \
				and ranks == orcs[kit_id][1] and orc.knows("blood_fury"), "a %s born with it, no other rank's passive learned (%s)" % [kit_id, ranks])
	# Step 38h: and for the goblins, four of whom keep the trick of a background as theirs.
	var goblins := {"goblin_skirmisher": [["stab_and_scurry"], ["greased"]], "goblin_archer": [["shoot_from_behind"], ["small_target"]],
		"goblin_cutthroat": [["dirt_in_the_eyes"], ["knife_in_the_back"]], "goblin_sharpshooter": [["eye_shot"], ["patient_aim"]], "goblin_netter": [["cast_the_net"], ["biggest_first"]],
		"goblin_snarer": [["set_a_snare"], ["knows_the_ground"]], "goblin_poisoner": [[], ["lingering"]], "goblin_pole_hand": [["leg_cut"], ["behind_the_others"]],
		"goblin_boss": [["whip_them_on", "behind_you_lads", "shiny_ones_first"], ["cowards_master"]], "goblin_overseer": [["crack_the_whip", "loose", "net_them"], ["counts_the_dead"]],
		"goblin_king": [["throne_of_shields", "bring_me_its_head", "the_kings_teeth"], ["royal_coward"]]}
	for kit_id in goblins:
		for i in 6:
			var gob := Combatant.create(kit_id, _seeded(60 + i), true, "goblin")
			var ranks: Array = gob.skills.filter(func(s): return GameData.SKILLS[s].get("kit_only", false))
			_check(goblins[kit_id][0].all(func(id): return gob.action_ids().has(id)) and ranks == goblins[kit_id][1], "a %s has its own kit, and no other rank's (%s)" % [kit_id, ranks])
		_check(GameData.KITS.keys().all(func(k): return k == kit_id or not GameData.KITS[k].get("actions", []).any(func(id): return goblins[kit_id][0].has(id))), "... and nobody else its actions")
	_check(Combatant.create("goblin_poisoner", _seeded(3), true, "goblin").knows("nightshade"), "a poisoner's trick is on its blade")
	var merc := Combatant.create_recruit("hunter", _rng, "human")
	_check(not GameData.SKILLS.keys().filter(func(s): return GameData.skill_branch(s) == "undead").any(func(s): return merc.in_pool(s)) and merc.action_ids().all(func(id): return not str(own).contains(id)),
		"no mercenary learns what the dead know")
	var kinds := {}
	for tier in GameData.MAX_TIER + 1:
		for i in 12:
			for kit_id in EnemyParty.create(1, tier, _rng, "undead").army:
				kinds[kit_id] = true
	_check(kinds.size() >= 10, "many kinds of undead in the hosts (%d)" % kinds.size())


func _seeded(s: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = s
	return r

# ------------------------------------------------------------------ step 23d: the late beasts

func _test_late_beasts() -> void:
	# Only the deadly and legendary packs bring dire wolves; a very strong brood has one spitting spider, the later ones more.
	for tier in GameData.MAX_TIER + 1:
		var wolves: Array = EnemyParty.create(1, tier, _rng, "wolves").army
		var spiders: Array = EnemyParty.create(1, tier, _rng, "spiders").army
		var late := tier >= 4
		_check(wolves.has("dire_wolf") == late, "a tier %d wolf pack %s dire wolves" % [tier, "has" if late else "has no"])
		var spitters: int = [0, 0, 0, 1, 3, 4][tier]
		_check(spiders.count("spitting_spider") == spitters, "a tier %d brood has %d spitting spiders" % [tier, spitters])
	# Each has a look of its own, bigger for the dire wolf than for the warg.
	var dire := Combatant.create("dire_wolf", _rng, true)
	var warg := Combatant.create("warg", _rng, true)
	_check(GameData.KITS["dire_wolf"]["art"].has(dire.look_id) and dire.display_name == GameData.BEAST_LOOK_NAMES[dire.look_id],
		"a dire wolf has one of its looks, and is named by it")
	# Every look of every beast (Gemini's sheets, tools/cut_beast_sheet.gd) breathes, runs, bites, flinches and dies.
	for kit_id in GameData.KITS:
		if GameData.KITS[kit_id].get("race", "") != "beast":
			continue  # (the cargo wagon has a look, and no life)
		for look in GameData.KITS[kit_id].get("art", []):
			if PixelArt.is_code_beast(look):  # step 29: drawn in code, a still, until PixelLab and Gemini paint it
				_check(PixelArt.beast_animations(look).is_empty(), "the %s stands still until it is painted" % look)
				continue
			if STILL_LOOKS.has(look):
				_check(PixelArt.beast_animations(look).is_empty() and load(PixelArt.BEAST_DIR + look + ".png") != null,
					"the %s stands as its still until its sheet is painted" % look)
				continue
			var anims := PixelArt.beast_animations(look)
			var clips := ["idle", "walk", "hit", "attack", "death"].filter(func(c): return anims.has(c))
			# A 30-frame sheet gives a 6-frame walk and a 4-frame death; two 6x4 sheets (the gold ant) 12 frames each.
			var twelve := clips.size() == 5 and int(anims["walk"]["frames"]) == 12
			_check(clips.size() == 5 and (twelve and int(anims["death"]["frames"]) == 12
				or int(anims["walk"]["frames"]) == 6 and int(anims["death"]["frames"]) == 4),
				"the %s (%s) has all five clips (%s)" % [look, kit_id, clips])
	_check(PixelArt.unit_texture(dire, GameData.TEAM_ENEMY).get_height() > PixelArt.unit_texture(warg, GameData.TEAM_ENEMY).get_height(),
		"a dire wolf stands taller than a warg")
	_check(dire.max_hp > warg.max_hp and GameData.WEAPONS["dire_bite"]["max_dmg"] > GameData.WEAPONS["warg_bite"]["max_dmg"],
		"... and is stronger, with a harder bite")
	# The spitting spider spits from afar, a glob of venom rather than an arrow.
	var spit := Combatant.create("spitting_spider", _rng, true)
	_check(spit.look_id == "spider_spitting" and spit.gear("right_hand") == "acid_spit", "a spitting spider has its look and its venom")
	_check(spit.action_ids().has("spit") and not spit.action_ids().has("bite") and not spit.action_ids().has("shoot"),
		"... its attack is a spit")
	_check(GameData.WEAPONS["acid_spit"]["ranged"] and spit.max_range() == 4 and spit.min_range() == 1, "... from 1 to 4 tiles")
	_check(PixelArt.spit_texture() != null and GameData.WEAPONS["acid_spit"].get("missile", "") == "spit", "... flying a glob of venom")
	var b := _make_battle()
	var spider := _add_unit(b, "spitting_spider", GameData.TEAM_ENEMY, Vector2i(3, 3))
	var merc := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(6, 3))
	_check(b.reaches(spider, merc.cell, spider.cell), "a spitting spider reaches a mercenary 3 tiles away")
	_check(not b.reaches(merc, spider.cell, merc.cell), "... who must close in to strike back")


# ------------------------------------------------------------------ step 26: the boars

func _test_boars() -> void:
	# Three kits with their tusks, looks, skills and actions.
	var skills := {"boar": ["headlong_charge", "bristling"], "great_boar": ["dies_hard", "sire_of_the_sounder"],
		"razorback": ["ripping_tusks", "dies_hard", "blind_rage"]}
	var tusks := {"boar": "tusks", "great_boar": "great_tusks", "razorback": "razor_tusks"}
	for kit_id in skills:
		var boar := Combatant.create(kit_id, _rng, true)
		_check(boar.race_id == "beast" and boar.gear("right_hand") == tusks[kit_id] and GameData.weapon_kind(tusks[kit_id]) == "cut",
			"a %s gores with its %s (cutting)" % [kit_id, tusks[kit_id]])
		_check(GameData.KITS[kit_id]["art"].has(boar.look_id) and boar.display_name == GameData.BEAST_LOOK_NAMES[boar.look_id],
			"... has one of its looks, and is named by it (%s)" % boar.display_name)
		_check((skills[kit_id] as Array).all(func(id): return boar.knows(id)), "... knows %s" % [skills[kit_id]])
		var acts := boar.action_ids()
		_check(acts.has("gore") and acts.has("bowl_over") == (kit_id == "boar") and not acts.has("bite"), "... can Gore, and only the wild boar Bowls over (%s)" % [acts])
	var boar := Combatant.create("boar", _rng, true)
	var great := Combatant.create("great_boar", _rng, true)
	var razor := Combatant.create("razorback", _rng, true)
	_check(GameData.KITS["boar"]["stats"]["max_hp"][0] > GameData.KITS["wolf"]["stats"]["max_hp"][0] and boar.total_armor() > int(GameData.KITS["wolf"]["natural_armor"]),
		"a wild boar is harder to kill than a wolf")
	_check(GameData.KITS["boar"]["stats"]["initiative"][1] < GameData.KITS["wolf"]["stats"]["initiative"][0], "... and slower")
	_check(razor.max_hp > great.max_hp and great.max_hp > boar.max_hp and great.total_armor() > boar.total_armor() and razor.total_armor() > great.total_armor(),
		"the great boar and the razorback: bigger, and a thicker hide (%d armor)" % great.total_armor())
	_check(is_equal_approx(GameData.WEAPONS["razor_tusks"].get("through", 0.0), 0.20), "the razor tusks: a fifth past the armor")
	_check(PixelArt.unit_texture(razor, GameData.TEAM_ENEMY).get_height() > PixelArt.unit_texture(boar, GameData.TEAM_ENEMY).get_height(),
		"a razorback stands taller than a wild boar")
	var merc := Combatant.create_recruit("hunter", _rng, "human")
	_check(not ["headlong_charge", "ripping_tusks", "dies_hard"].any(func(id): return merc.in_pool(id)), "no mercenary learns the boars' skills")
	for id in ["headlong_charge", "ripping_tusks", "dies_hard"]:
		_check(str(GameData.SKILLS[id].get("desc", "")).length() > 40 and GameData.SKILLS[id]["branch"] == "beast", "%s: a Beast skill that says what it does" % id)
	# The sounders: a great boar leads from strength 2, razorbacks in the deadly and legendary ones, Elders there too.
	var tiers: Array = GameData.FACTIONS["boars"]["tiers"]
	_check(tiers.size() == 6 and tiers[0].count("boar") == 3 and tiers[2].has("great_boar") and not tiers[3].has("razorback"),
		"a sounder: 3 boars at first, a great boar from strength 2, no razorback before the deadly ones")
	_check(tiers[4].count("razorback") == 2 and tiers[4].size() == 9 and tiers[5].count("razorback") == 3 and tiers[5].size() == 11,
		"a deadly sounder: 9 with 2 razorbacks; a legendary one: 11 with 3")
	for tier in 6:
		var army: Array = EnemyParty.create(1, tier, _rng, "boars").army
		_check(not army.is_empty() and army.all(func(k): return ["boar", "great_boar", "razorback"].has(k)), "a tier %d sounder is all boars (%s)" % [tier, army])
	_check(Combatant.create("boar", _seeded(7), true, "beast", 4).has_skill("elder"), "a deadly sounder's boars are Elders")
	_check(GameData.BEAST_FACTIONS.has("boars") and ContractTypes.party_types("boars", true) == ["hunt"], "a sounder is a beast hunt")
	_check(Lair.KINDS["boar_wallow"]["faction"] == "boars" and Lair.KIND_ORDER.has("boar_wallow") and WorldArt.icon("boar_wallow") != null
		and WorldArt.token("boars") != null, "the boars live in a wallow, with its icon and their token on the map")
	# In battle. Headlong charge: +1 damage to the turn's first attack for each tile moved, up to +4.
	var b := _make_battle()
	var u := _add_unit(b, "boar", GameData.TEAM_ENEMY, Vector2i(3, 3))
	var foe := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(4, 3))
	foe.data.set_gear("chest", "")
	foe.data.set_gear("head", "")  # bare, so the armor does not swallow the difference
	var still := b.damage_range(u, foe)
	u.steps_taken = 3
	_check(b.origin_damage(u, foe) == 3, "a boar that ran 3 tiles gores 3 harder (%d)" % b.origin_damage(u, foe))
	u.steps_taken = 9
	_check(b.origin_damage(u, foe) == 4, "... up to +4")
	u.attacks_done = 1
	_check(b.origin_damage(u, foe) == 0, "... only the turn's first attack")
	u.steps_taken = 0
	u.attacks_done = 0
	# Bowl over (26c): less damage, and the target knocked off balance (AP off its next turn), as the Sweep.
	_check(GameData.ACTIONS["bowl_over"]["on_hit"] == "off_balance" and b.damage_range(u, foe, "bowl_over").y < still.y, "Bowl over: less damage, and off balance (%s against %s)" % [b.damage_range(u, foe, "bowl_over"), still])
	_check(b.action_desc(u, "bowl_over").length() > 40, "... its tooltip says what it does")
	# Ripping tusks: a razorback's wound bleeds.
	var r := _add_unit(b, "razorback", GameData.TEAM_ENEMY, Vector2i(3, 5))
	var bled := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(4, 5))
	b._origin_on_wound(r, bled)
	_check(bled.bleed == GameData.BLEED_DAMAGE and bled.bleed_turns == GameData.BLEED_TURNS, "a razorback's tusks make a wound bleed")
