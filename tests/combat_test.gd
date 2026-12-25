extends Node
## Automated test of the combat rules: line of sight, zone of control,
## morale, injuries, shields and two-handed weapons, skills, races and the result of
## retreating (on the world map).
##
## Run (uses a separate save folder, never the real saves):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/combat_test.tscn

var _failures: Array = []
var _checks := 0
var _rng := RandomNumberGenerator.new()
var _battles: Array = []


func _ready() -> void:
	SaveSystem.save_dir = "user://saves_teste"
	Loc.set_language("en", false)  # the checks read English texts
	_rng.seed = 5
	_test_line_of_sight()
	_test_zone_of_control()
	_test_morale()
	_test_injuries()
	_test_shields()
	_test_skills()
	_test_skill_tree_in_battle()
	_test_races()
	_test_race_movement()
	_test_previews()
	_test_allies()
	_test_campaign_results()
	_test_militia()
	_test_big_battles()  # step 44b
	_test_animals()  # step 43a
	_test_breeds()  # step 43b
	_test_learned()  # step 43c
	_test_taming()  # step 43d
	_test_monsters()  # step 43e
	_test_flasks()  # step 42c
	_test_feedback()
	_test_attack_and_fall()
	_test_battle_pieces()
	_test_battle_marks()
	_test_ai_actions()
	_test_battle_lanes()
	_test_fog()
	_test_load()
	_test_actions()
	_test_fatigue()
	_test_ammo()
	_test_fatigue_ai_and_skills()
	_test_fatigue_tally()
	_test_two_sided_traits()
	_test_background_places()
	_test_battle_practice()
	_test_weapon_branches()
	_test_third_actions()
	_test_fighting_styles()
	_test_two_weapons()
	_test_skill_actions()
	_test_role_skills()
	_test_role_turns()
	_test_origin_skills()
	_test_origin_turns()
	_test_origin_actions()
	_test_enemies_grow()
	_test_armor_wears()
	_test_armor_holds()  # step 33b-1
	_test_new_types()  # step 33b-2
	_test_head_hits()
	_test_battle_injuries()
	_test_lasting_injuries()
	_test_armor_branches()
	_test_shared_mechanics()  # step 38a
	_test_lying_low()
	_test_bog()  # step 41d (last, so the dice of the others fall as they did)
	_test_birds()  # step 41i
	_test_pond()  # step 41j
	_test_third_kinds()
	_test_necks()  # step 46a
	for b in _battles:
		b.free()
	if _failures.is_empty():
		print("COMBAT TEST: PASSED (%d checks)" % _checks)
		get_tree().quit(0)
	else:
		print("COMBAT TEST: FAILED")
		for f in _failures:
			print("  - ", f)
		get_tree().quit(1)


func _check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(what)


## Empty field (12x8), no scene: only for testing the rules.
func _make_battle(rocks: Array = []) -> Battle:
	var b := Battle.new()
	b.fog = false  # step 34a: these tests are of the rules without the fog (_test_fog turns it on)
	b.grid = BattleGrid.new()
	b.add_child(b.grid)
	b.grid.width = Battle.MAP_W
	b.grid.height = Battle.MAP_H
	for c in rocks:
		b.grid.blocked[c] = true
		b.grid.obstacles[c] = "rock"
	_battles.append(b)
	return b


## Combatant with fixed stats (without the class's random variation).
func _add_unit(b: Battle, kit_id: String, team: int, cell: Vector2i) -> BattleUnit:
	var c := Combatant.create(kit_id, _rng, team == GameData.TEAM_ENEMY)
	# Only the race's fixed traits (step 12b): the rules are tested on plain people, not Brave or Quick ones.
	c.traits = GameData.race(c.race_id).get("fixed_traits", []).duplicate()
	c.skills = GameData.KITS[kit_id].get("skills", []).duplicate()  # only the kit's own: a level 2 raider learns one at random
	c.bag.clear()  # step 23h-3: no spares (they would add the Bag action to the lists these tests compare)
	if c.holds_thrown():
		c.set_gear("left_hand", "")
	c.max_ap = GameData.MAX_AP
	c.melee_skill = 60
	c.ranged_skill = 70
	c.melee_defense = 10
	c.ranged_defense = 10
	c.resolve = 40
	c.max_hp = 40
	c.hp = 40
	var u := BattleUnit.new()
	b.add_child(u)
	u.setup(c, team, cell, Vector2.ZERO)
	b.units.append(u)
	return u


func _place_at(b: Battle, u: BattleUnit, cell: Vector2i) -> void:
	u.cell = cell
	u.position = b.grid.cell_to_world(cell)


static func _sorted(cells: Array) -> Array:
	var copy := cells.duplicate()
	copy.sort_custom(func(a, b): return a.x < b.x or (a.x == b.x and a.y < b.y))
	return copy


# ------------------------------------------------------------------ the monsters' shared mechanics (step 38a)

## Step 38a: the rules of Battle.mech without a scene: kin, auras, bonds, who steps in, burrowers and the cocooned out of the
## count, the ways of a leap and a charge, the web's and the acid's tiles, bones, armor knocked down, edges and free tiles.
## (What moves, falls and takes turns is in battle_input_test.)
func _test_shared_mechanics() -> void:
	_check(GameData.kin_of("gold_ant") == "ants" and GameData.kin_of("ant_queen") == "ants" and GameData.kin_of("dire_wolf") == "wolves" \
		and GameData.kin_of("spitting_spider") == "spiders" and GameData.kin_of("razorback") == "boars", "each beast knows its kin")
	_check(GameData.kin_of("skeleton") == "undead" and GameData.kin_of("draugr_lord") == "undead" and GameData.kin_of("raider") == "", "the undead are kin, men are nobody's")
	for id in GameData.BONDS:
		_check(GameData.BONDS[id].has("test") or GameData.BONDS[id].has("ap"), "the bond %s does something" % id)

	# Auras: within reach, for the kin only, never for the leader itself, once however many leaders.
	var b := _make_battle()
	var warg := _add_unit(b, "warg", GameData.TEAM_ENEMY, Vector2i(5, 5))
	var wolf := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(8, 5))
	var spider := _add_unit(b, "giant_spider", GameData.TEAM_ENEMY, Vector2i(5, 8))
	var merc := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(15, 12))
	warg.data.skills = []
	var before := b.morale_chance(wolf, 0)
	warg.data.skills = ["pack_leader"]
	_check(b.morale_chance(wolf, 0) == before + 10 and b.mech.aura(spider, "resolve") == 0 and b.mech.aura(warg, "resolve") == 0, "Pack leader: +10 Resolve to the wolves near, to nobody else")
	_check(b.kept_from_running(wolf) and not b.kept_from_running(spider), "... and they do not run")
	wolf.cell = Vector2i(11, 5)
	_check(b.mech.aura(wolf, "resolve") == 0 and not b.kept_from_running(wolf), "6 tiles away the pack leader is not heard")
	wolf.cell = Vector2i(8, 5)
	var second := _add_unit(b, "warg", GameData.TEAM_ENEMY, Vector2i(8, 8))
	second.data.skills = ["pack_leader"]
	_check(b.mech.aura(wolf, "resolve") == 10, "two pack leaders count once")
	warg.morale = GameData.Morale.FLEEING
	second.data.skills = []
	_check(b.mech.aura(wolf, "resolve") == 0, "a leader on the run leads nobody")
	warg.morale = GameData.Morale.STEADY
	var boar := _add_unit(b, "boar", GameData.TEAM_ENEMY, Vector2i(14, 12))
	var sire := _add_unit(b, "great_boar", GameData.TEAM_ENEMY, Vector2i(14, 10))
	sire.data.skills = []
	var odds := b.hit_chance(boar, merc, boar.cell)
	sire.data.skills = ["sire_of_the_sounder"]
	_check(b.hit_chance(boar, merc, boar.cell) == odds + 5 and b.role_hits(boar, merc, boar.cell, false).has(["sire_of_the_sounder", 5]), "Sire of the sounder: +5 to hit, among the parts of the odds")
	var queen := _add_unit(b, "ant_queen", GameData.TEAM_ENEMY, Vector2i(1, 1))
	var ant := _add_unit(b, "gold_ant", GameData.TEAM_ENEMY, Vector2i(3, 1))
	queen.data.skills = ["heart_of_the_hill"]
	ant.data.resolve = -500
	b.morale_check(ant, -500)
	_check(ant.morale == GameData.Morale.STEADY and b.mech.steadfast(ant), "by the Heart of the hill an ant never wavers")

	# Bonds: whose, and how hard the test; the skeletons lose AP, a draugr does not.
	_check(int(b.mech.bond_of(queen, ant)["test"]) == -30 and b.mech.bond_of(queen, wolf).is_empty() and b.mech.bond_of(ant, queen).is_empty(), "the queen's fall tests her ants, at -30")
	var lord := _add_unit(b, "draugr_lord", GameData.TEAM_ENEMY, Vector2i(20, 1))
	var bony := _add_unit(b, "skeleton", GameData.TEAM_ENEMY, Vector2i(22, 1))
	var draugr := _add_unit(b, "draugr", GameData.TEAM_ENEMY, Vector2i(22, 3))
	lord.data.skills = ["bound_to_him"]
	b.mech.break_bonds(lord)
	_check(bony.weakness() == 2 and draugr.weakness() == 0, "the lord falls: his skeletons lose 2 AP a turn, his draugr none")
	_check(b.mech.pay_weakness(bony) == 2 and b.mech.pay_weakness(bony) == 2 and b.mech.pay_weakness(bony) == 0, "... for two turns")
	b.mech.weaken(merc, 2, -1)
	for i in 5:
		b.mech.pay_weakness(merc)
	_check(merc.weakness() == 2, "a weakness for the whole battle stays")
	merc.weakened = []

	# Interpose: next to the target, against blows and not shots, while it stands guard.
	b = _make_battle()
	merc = _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 5))
	queen = _add_unit(b, "ant_queen", GameData.TEAM_ENEMY, Vector2i(6, 5))
	var soldier := _add_unit(b, "ant_soldier", GameData.TEAM_ENEMY, Vector2i(7, 5))
	_check(b.mech.interposer(merc, queen, false) == null, "nobody on guard, nobody steps in")
	b.mech.stand_guard(soldier)
	_check(b.mech.interposer(merc, queen, false) == soldier and b.mech.interposer(merc, queen, true) == null and b.mech.interposer(merc, soldier, false) == null, "the guard takes a blow for the one beside it: not a shot, nor its own")
	soldier.cell = Vector2i(9, 5)
	_check(b.mech.interposer(merc, queen, false) == null, "... only beside it")

	# Burrow: off the field, still in the fight; it comes up within 5 tiles.
	ant = _add_unit(b, "gold_ant", GameData.TEAM_ENEMY, Vector2i(6, 8))
	b.mech.burrow(ant)
	_check(not b.enemies_of(merc).has(ant) and b.unit_at(Vector2i(6, 8)) == null and b.fighting_count(GameData.TEAM_ENEMY) == 3, "under the ground nobody can reach it, but it still fights for its side")
	_check(not b.shown(ant) and not b.may_strike(merc, ant) and not b.exerts_zoc(ant), "... nor see it, nor is held by it")
	var ups: Array = b.mech.surface_cells(ant)
	_check(ups.all(func(c): return BattleGrid.manhattan(c, Vector2i(6, 8)) <= 5 and b.unit_at(c) == null) and ups.size() > 20, "it can come up on any free tile within 5")
	var archer := _add_unit(b, "raider_archer", GameData.TEAM_PLAYER, Vector2i(4, 9))
	b.ai = BattleAI.new(b)
	var exit: Vector2i = b.ai.burrow_exit(ant)
	_check(BattleGrid.manhattan(exit, archer.cell) == 1, "it comes up beside the archer (%s)" % exit)
	b.mech.surface(ant, exit)
	_check(ant.cell == exit and not ant.buried and b.enemies_of(merc).has(ant), "... and is back on the field")

	# Leap: over people for a spider, along a clear line for a warg.
	b = _make_battle([Vector2i(6, 7)])
	warg = _add_unit(b, "warg", GameData.TEAM_ENEMY, Vector2i(4, 4))
	merc = _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(8, 4))
	_add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(6, 4))
	_check(b.mech.leap_cells(warg, merc, 3, true) == [Vector2i(7, 4)], "a leap in a line lands in front of him, over whoever is between")
	_check(b.mech.leap_cells(warg, merc, 2, true).is_empty() and b.mech.leap_cells(warg, merc, 4).size() == 1 and b.mech.leap_cells(warg, merc, 5).size() == 4, "no farther than it leaps")
	warg.cell = Vector2i(5, 7)
	merc.cell = Vector2i(8, 7)
	_check(b.mech.leap_cells(warg, merc, 3, true).is_empty() and b.mech.leap_cells(warg, merc, 3).has(Vector2i(7, 7)), "a rock on the way stops a leap in a line, not a pounce")
	warg.rooted = true
	_check(b.mech.leap_cells(warg, merc, 5).is_empty(), "held, it leaps nowhere")

	# A charge: straight, every tile free, and at least one of them.
	b = _make_battle([Vector2i(4, 9)])
	boar = _add_unit(b, "boar", GameData.TEAM_ENEMY, Vector2i(4, 4))
	merc = _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(8, 4))
	_check(b.mech.run_path(boar, merc, 4) == [Vector2i(5, 4), Vector2i(6, 4), Vector2i(7, 4)], "a charge runs straight up to him")
	_check(b.mech.run_path(boar, merc, 2).is_empty(), "... no farther than it runs")
	merc.cell = Vector2i(8, 5)
	_check(b.mech.run_path(boar, merc, 9).is_empty(), "... never on a slant")
	merc.cell = Vector2i(5, 4)
	_check(b.mech.run_path(boar, merc, 4).is_empty(), "... and not at someone already beside it")
	merc.cell = Vector2i(4, 11)
	_check(b.mech.run_path(boar, merc, 9).is_empty(), "a rock stops a charge")
	merc.cell = Vector2i(6, 4)
	var next := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(7, 4))
	var plan: Dictionary = b.mech.run_through(boar, Vector2i(1, 0), 4)
	_check(plan["path"] == [Vector2i(5, 4)] and plan["struck"] == [merc, next] and plan["end"] == Vector2i(8, 4), "a trample goes through the two in its way, to the first empty tile")
	_check(b.mech.run_through(boar, Vector2i(1, 0), 3).is_empty() and b.mech.run_through(boar, Vector2i(1, 0), 4, 1).is_empty(), "no room within its run, or one too many: no trample")
	_check(b.mech.run_through(boar, Vector2i(-1, 0), 4).is_empty(), "nobody that way, no trample")
	boar.ap = 0
	_check(not b.can_pay_step(boar), "with no AP it does not walk")
	boar.running = true
	_check(b.can_pay_step(boar) and b.move_steps(boar, 0) > 20, "... but the charge's run is paid for")
	b._pay_step(boar)
	_check(boar.ap == 0 and boar.steps_taken == 1 and boar.fatigue == 0, "... and each tile counts for a Headlong charge")

	# Cocoon: out of the fight, and what a friend can do about it.
	b = _make_battle()
	merc = _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 5))
	var mate := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 6))
	spider = _add_unit(b, "spider_broodmother", GameData.TEAM_ENEMY, Vector2i(6, 5))
	for u in [merc, mate, spider]:
		u.ap = 9
	mate.data.set_gear("right_hand", "sword")
	_check(not b.actions_of(mate).has("cut_free"), "nobody to cut free, no such action")
	b.mech.wrap(merc)
	_check(b.company_fighting() == 1 and b.fighting_count(GameData.TEAM_PLAYER) == 1 and not b.can_attack(spider, merc, spider.cell) and not b.exerts_zoc(merc), "in a cocoon: out of the fight, not struck, holding nobody")
	_check(not b.known_enemies(spider).has(merc) and b.move_steps(merc, 9) == 0, "... nobody goes for them, and they go nowhere")
	_check(b.actions_of(mate)[-1] == "cut_free" and b.ability_targets(mate, "cut_free") == [merc] and b.ability_ap(mate, "cut_free") == 3 and b.can_use_ability(mate, "cut_free"), "a friend beside them can cut them free, 3 AP with a blade")
	mate.data.set_gear("right_hand", "club")
	_check(b.ability_ap(mate, "cut_free") == 4, "4 AP without one")
	_check(b._friend_tooltip(mate, "cut_free", merc).contains("Out of the cocoon") and b.action_desc(mate, "cut_free").contains("3 with a blade"), "the tooltips say so")
	b.mech.wrap(mate)
	_check(b.is_over(), "all in cocoons, the fight is lost")
	b.mech.unwrap(mate)
	b.mech.unwrap(merc)
	_check(not b.is_over() and b.can_attack(spider, merc, spider.cell), "cut free, back in the fight")

	# The ground: a web costs a second tile's AP, holds who stops on it one turn in two; acid burns and eats armor; neither
	# touches the side that laid it.
	b.mech.lay_ground([Vector2i(5, 4), Vector2i(5, 3)], "web", GameData.TEAM_ENEMY)
	merc.free_steps = 0
	merc.ap = 3
	_check(not b.can_pay_step(merc, Vector2i(5, 4)) and b.can_pay_step(merc, Vector2i(4, 5)) and b.can_pay_step(spider, Vector2i(5, 4)), "a step onto the web costs 4 AP, not to the spiders")
	merc.ap = 9
	_check(b.path_steps(merc, [Vector2i(5, 4), Vector2i(5, 3), Vector2i(5, 2)]) == 5, "two webs on a way of three tiles: five tiles' AP")
	var reach := b.move_flood(merc, 3)
	_check(reach.has(Vector2i(5, 4)) and int(reach[Vector2i(5, 4)]["dist"]) == 2 and int(reach[Vector2i(4, 3)]["dist"]) == 3 and not reach.has(Vector2i(5, 3)) and not reach.has(Vector2i(5, 2)), "the ways go round it where they can")
	for c in reach:
		_check(b.path_steps(merc, BattleGrid.path_to(reach, c)) == int(reach[c]["dist"]), "the way to %s costs what it says" % c)
	b._pay_step(merc, Vector2i(5, 4))
	_check(merc.ap == 5, "the web took 4 AP")
	merc.cell = Vector2i(5, 4)
	b.mech.end_on_ground(merc, false)
	_check(merc.rooted and merc.netted, "a turn ended on the web: netted")
	merc.rooted = false
	merc.netted = false
	b.mech.end_on_ground(merc, true)
	_check(not merc.rooted, "... but not again after the turn it was held")
	_check(b.tile_tip(Vector2i(5, 4), GameData.TEAM_PLAYER).contains("Web on the ground") and b.tile_tip(Vector2i(5, 4), GameData.TEAM_ENEMY).contains("Your own side"), "the tile says what it is")
	b.round_number = 3
	b.mech.lay_ground([Vector2i(5, 4)], "acid", GameData.TEAM_ENEMY)
	merc.data.set_gear("chest", "chainmail")
	merc.data.hp = 40
	b.mech.end_on_ground(merc, false)
	_check(merc.data.hp >= 36 and merc.data.hp <= 38 and merc.layer_condition(false) == 1, "a turn ended in acid: 2 to 4 Health and a condition of the armor")
	merc.data.hp = 1
	b.mech.end_on_ground(merc, false)
	_check(merc.data.hp == 1, "acid does not kill")
	b.grid.clear_old_ground(4)
	_check(b.grid.ground.size() == 2, "the acid lasts the next round")
	b.grid.clear_old_ground(5)
	_check(b.grid.ground.keys() == [Vector2i(5, 3)], "... and no longer; the web stays")

	# Armor knocked down a condition at a time, whatever its points, to nothing.
	mate.data.set_gear("chest", "chainmail")
	mate.armor_lost = 0
	for want in [1, 2, 3, 4, -1]:
		b.mech.knock_armor(mate)
		_check(mate.layer_condition(false) == want, "the armor drops to condition %d (%d)" % [want, mate.layer_condition(false)])
	_check(b.mech.knock_armor(mate) == 0, "no armor left, nothing to lose")

	# Bones: once, not after a blunt blow; and scattered by whoever stands on them.
	bony = _add_unit(b, "skeleton", GameData.TEAM_ENEMY, Vector2i(10, 10))
	bony.data.skills = [GameData.REASSEMBLE]
	b.mech.note_fall(bony, "blunt")
	_check(b.mech.bones.is_empty(), "a mace leaves no bones to stand up")
	b.mech.note_fall(bony, "cut")
	_check(b.mech.bones.size() == 1 and b.mech.ready_bones().is_empty(), "a sword does, but not before the next round")
	b.units.erase(bony)
	b.round_number += 1
	_check(b.mech.ready_bones().size() == 1 and b.tile_tip(Vector2i(10, 10), GameData.TEAM_PLAYER).contains("stand up again"), "the next round they are ready, and the tile says so")
	mate.cell = Vector2i(10, 10)
	_check(b.actions_of(mate)[-1] == "scatter_bones" and b.can_use_ability(mate, "scatter_bones") and b.ability_ap(mate, "scatter_bones") == 3, "whoever stands on them can scatter them")
	b.mech.scatter_bones(mate)
	_check(b.mech.bones.is_empty() and not b.actions_of(mate).has("scatter_bones"), "scattered, they stay down")
	bony.risen = true
	b.mech.note_fall(bony, "cut")
	_check(b.mech.bones.is_empty(), "it stands up only once")

	_test_ant_kits()
	_test_wolf_kits()
	_test_spider_kits()
	_test_boar_kits()
	_test_undead_kits()
	_test_orc_kits()
	_test_goblin_kits()

	# Where the summoned come in, and which bodies can be raised.
	var edges: Array = b.mech.edge_cells(Vector2i(3, 5), 3)
	_check(edges.size() == 3 and edges[0] == Vector2i(0, 5) and edges.all(func(c): return c.x == 0), "the nearest tiles of the board's edge (%s)" % [edges])
	var round_cells: Array = b.mech.cells_round(mate.cell, 4)
	_check(round_cells.size() == 4 and round_cells.all(func(c): return BattleGrid.manhattan(c, mate.cell) == 1), "the four tiles beside someone, not their own")
	_check(b.mech.bodies_near(mate, 4).is_empty(), "nobody raises a body someone stands on")
	mate.cell = Vector2i(10, 12)
	_check(b.mech.bodies_near(mate, 4).size() == 3 and b.mech.bodies_near(mate, 1).is_empty(), "... a free one within reach, yes")
	var come: BattleUnit = b.mech.summon("skeleton", GameData.TEAM_ENEMY, Vector2i(2, 2))
	_check(b.units.has(come) and come.summoned and not b._enemies_left().has("skeleton") and b._enemies_left().has("spider_broodmother"), "the summoned fight, but do not march on with the warband")


## Step 38b: the ants' kits by the rules: whom each action can be used on, what the scents and the swarm add, the hold and what
## breaks it, the soldier's head and caste, the queen's weight, and what the AI does with them.
func _test_ant_kits() -> void:
	var b := _make_battle()
	b.ai = BattleAI.new(b)
	b.round_number = 2
	var merc := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 5))
	var ant := _add_unit(b, "gold_ant", GameData.TEAM_ENEMY, Vector2i(6, 5))
	var soldier := _add_unit(b, "ant_soldier", GameData.TEAM_ENEMY, Vector2i(5, 4))
	for u in [merc, ant, soldier]:
		u.ap = 9
	# The spray: two tiles off, past any armor.
	merc.data.set_gear("chest", "chainmail")
	_check(b.damage_range(ant, merc, "formic_spray").x >= 1 and b.wear_range(ant, merc, "formic_spray") == Vector2i.ZERO and b.damage_range(ant, merc, "formic_spray").y <= 5, "the spray does a little, all of it past the mail")
	ant.cell = Vector2i(7, 5)
	_check(b.ability_targets(ant, "formic_spray") == [merc], "... from two tiles off")
	ant.cell = Vector2i(8, 5)
	_check(b.ability_targets(ant, "formic_spray").is_empty(), "... and no farther")
	ant.cell = Vector2i(6, 5)
	# Swarm: +5 for each other ant beside the prey, up to 15, of its own kin only.
	_check(b.mech.scent_hits(ant, merc, false) == [["swarm", 5]] and b.mech.scent_hits(soldier, merc, false).is_empty(), "Swarm: +5 for the other ant beside him, the workers' alone")
	var extra: Array = [Vector2i(4, 5), Vector2i(5, 6)].map(func(c): return _add_unit(b, "gold_ant", GameData.TEAM_ENEMY, c))
	_check(b.mech.scent_hits(ant, merc, false) == [["swarm", 15]], "three others: +15, the most")
	for u in extra:
		b.units.erase(u)
	# The hold: while the soldier stays beside him; what makes it let go.
	_check(b.ability_targets(soldier, "crushing_hold").is_empty() and b.ability_targets(ant, "haul_away").is_empty(), "nobody held: nothing to crush, nobody to haul")
	b.mech.grip(soldier, merc)
	b.mech.check_holds()
	_check(merc.rooted and b.move_steps(merc, 9) == 0 and b.ability_targets(soldier, "crushing_hold") == [merc] and b.ability_targets(ant, "haul_away") == [merc], "held: he cannot move, and can be crushed or hauled")
	_check(b.hit_chance(soldier, merc, soldier.cell, Battle.NO_CELL, false, "crushing_hold") == 100, "a crushing hold cannot miss")
	var whole: int = b.armor_split(soldier, merc, 30).x
	_check(whole == 0 and b.armor_split(soldier, merc, 30, "crushing_hold").x == 10, "a third of it goes past whole mail, where a bite is stopped")
	soldier.ap_penalty = 2
	b.mech.check_holds()
	_check(not merc.rooted and merc.held_by == null, "dazed or off balance, the soldier lets go")
	soldier.ap_penalty = 0
	b.mech.grip(soldier, merc)
	soldier.cell = Vector2i(5, 3)
	b.mech.check_holds()
	_check(not merc.rooted, "pushed off, it lets go")
	soldier.cell = Vector2i(5, 4)
	b.mech.grip(soldier, merc)
	b.units.erase(soldier)
	b.mech.check_holds()
	_check(not merc.rooted, "killed, it lets go")
	b.units.append(soldier)
	# Where it hauls him: straight back, or to a side with something behind it.
	_check(b.mech.haul_cell(ant, merc) == Vector2i(7, 5), "the ant steps straight back")
	b.grid.blocked[Vector2i(7, 5)] = true
	_check([Vector2i(6, 4), Vector2i(6, 6)].has(b.mech.haul_cell(ant, merc)), "... or aside, a rock behind it")
	b.grid.blocked = {}
	# Helmet head: against one enemy, not two, and not a shot.
	var mate := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(12, 12))
	b.force_part = "body"
	soldier.armor_lost = 999
	var alone := b.damage_range(merc, soldier)
	mate.cell = Vector2i(4, 4)
	var pair := b.damage_range(merc, soldier)
	_check(alone.y < pair.y and absi(alone.y - roundi(pair.y * 2.0 / 3.0)) <= 1, "one enemy beside it: a third less; two get round it (%s, %s)" % [alone, pair])
	b.force_part = ""
	mate.cell = Vector2i(12, 12)
	soldier.armor_lost = 0
	# The caste and the queen.
	var queen := _add_unit(b, "ant_queen", GameData.TEAM_ENEMY, Vector2i(20, 3))
	queen.ap = 9
	soldier.data.resolve = -500
	b.morale_check(soldier, -500)
	_check(soldier.morale == GameData.Morale.STEADY, "a soldier never wavers with a queen on the field, however far")
	_check(b.move_steps(queen, 9) == 2 and b.immovable(queen), "heavy with eggs: two tiles, and nothing moves her")
	queen.steps_taken = 2
	_check(not b.can_pay_step(queen) and b.move_steps(queen, 9) == 0, "... a turn, not a move")
	queen.steps_taken = 0
	# Her scents.
	_check(b.ability_block_reason(queen, "rally_scent") == "No ant near enough.", "nobody near, no rally")
	ant.cell = Vector2i(18, 3)
	ant.fatigue = 30
	b.mech.rally_scent(queen)
	_check(ant.rallied_by == queen and ant.fatigue == 20 and b.mech.scent_hits(ant, merc, true) == [["rally_scent", 10]], "rallied: +10 to hit, 10 fatigue back")
	var nerve := b.morale_chance(ant, -40)
	ant.rallied_by = null
	_check(nerve == b.morale_chance(ant, -40) + 10, "... and +10 Resolve")
	merc.brood_marked_until = 3
	_check(b.mech.scent_hits(ant, merc, true) == [["mark_for_the_brood", 15]] and b.mech.scent_hits(merc, ant, false).is_empty(), "marked: every ant +15 to hit him")
	b.round_number = 4
	_check(not b.mech.marked(merc, ant), "... for two rounds")
	b.round_number = 2
	merc.brood_marked_until = 0
	# The alarm: those near a wounded ant, next round.
	ant.cell = Vector2i(6, 5)
	var quick := b.round_initiative_of(soldier)
	b.mech.alarm(ant)
	_check(b.round_initiative_of(soldier) == quick and queen.alarmed_round < 0, "the alarm does nothing yet, nor far away")
	b.round_number = 3
	_check(b.round_initiative_of(soldier) == quick + 10, "... +10 Initiative the next round")
	# The call: at the edge by her, fewer in a weak brood, twice a battle.
	b.enemy_tier = 3
	var before := b.units.size()
	b.mech.call_the_brood(queen)
	_check(b.units.size() == before + 2 and b.units.slice(-2).all(func(u): return u.summoned and BattleGrid.manhattan(u.cell, queen.cell) == 3 and u.data.kit_id == "gold_ant"), "two workers come up at the edge nearest her")
	b.enemy_tier = 1
	b.mech.call_the_brood(queen)
	_check(b.units.size() == before + 3, "one in a weak brood")
	queen.spent = ["call_the_brood", "call_the_brood"]
	_check(not b.can_use_ability(queen, "call_the_brood"), "twice a battle")
	# The AI: whom she marks, that she lets them come, and who goes under for an archer.
	for u in b.units.slice(before):
		b.units.erase(u)
	b.known_enemies(queen)
	merc.cell = Vector2i(17, 4)
	ant.cell = Vector2i(16, 5)
	_check(b.ai.mark_pick(queen) == merc, "she marks the one her ants are at")
	_check(b.ai._holds_back(queen) and b.ai.path_to_approach(queen).is_empty(), "she does not walk up to the enemy while the brood fights")
	merc.brood_marked_until = 4
	_check(b.ai.attack_score(soldier, merc, soldier.cell) > 1.5 * b.ai.attack_score(soldier, mate, soldier.cell), "the soldiers want the one she marked")
	merc.brood_marked_until = 0
	var archer := _add_unit(b, "raider_archer", GameData.TEAM_PLAYER, Vector2i(16, 10))
	_check(b.ai.should_burrow(ant, [merc, archer]) and BattleGrid.manhattan(b.ai.burrow_exit(_under(b, ant)), archer.cell) == 1, "a worker goes under the ground for the archer")
	b.mech.surface(ant, Vector2i(16, 5))
	merc.cell = Vector2i(16, 4)
	_check(not b.ai.should_burrow(ant, [merc, archer]), "... not with an enemy at its side")


## Step 38c: the wolves' kits by the rules: the scent of blood, circling, whom a lunge and a hunt reach, the bone, the hide, and
## what the AI makes of them.
func _test_wolf_kits() -> void:
	var b := _make_battle([Vector2i(10, 12)])
	b.ai = BattleAI.new(b)
	var merc := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 5))
	var wolf := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(6, 5))
	wolf.ap = 9
	_check(b.mech.scent_hits(wolf, merc, false).is_empty(), "no blood, no scent")
	merc.bleed_turns = 1
	_check(b.mech.scent_hits(wolf, merc, false) == [["scent_of_blood", 10]], "a bleeding man: +10")
	merc.bleed_turns = 0
	merc.data.hp = 19
	_check(b.mech.scent_hits(wolf, merc, false) == [["scent_of_blood", 10]], "... or one below half his Health")
	merc.data.hp = 40
	# Circling: beside the same man, two tiles, nobody in the way.
	_check(_sorted(b.mech.circle_cells(wolf).keys()) == [Vector2i(5, 4), Vector2i(5, 6)], "it circles to either side of him (%s)" % [b.mech.circle_cells(wolf).keys()])
	_check(b.pick_cells(wolf, "circle_the_prey").size() == 2 and b.can_use_ability(wolf, "circle_the_prey"), "... as the action's tiles")
	var mate := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 3))
	_check(b.ai.circle_pick(wolf) == Battle.NO_CELL, "with two bites left it bites")
	wolf.ap = 7
	_check(b.ai.circle_pick(wolf) == Vector2i(5, 6), "with one, it circles first, away from his friend")
	wolf.circled = merc
	_check(b.mech.scent_hits(wolf, merc, false) == [["circle_the_prey", 10]] and b.mech.scent_hits(wolf, mate, false).is_empty(), "circled: +10 on him, and on nobody else")
	_check(b.ai.circle_pick(wolf) == Battle.NO_CELL, "... once")
	wolf.circled = null
	wolf.ap = 9
	var early: float = b.ai.action_score(wolf, merc, "harry")
	wolf.ap = 5
	_check(b.ai.action_score(wolf, merc, "harry") > early and b.ai.action_score(wolf, merc, "harry") > b.ai.action_score(wolf, merc, "bite"), "it harries with its last bite of the turn")
	# The lunge: not at someone beside it, straight, up to three tiles.
	var warg := _add_unit(b, "warg", GameData.TEAM_ENEMY, Vector2i(5, 9))
	warg.ap = 9
	_check(b.ability_targets(warg, "lunge") == [merc], "a warg lunges at a man four tiles off in a line, landing beside him")
	warg.cell = Vector2i(5, 10)
	_check(b.ability_targets(warg, "lunge").is_empty(), "... no farther")
	warg.cell = Vector2i(5, 6)
	_check(b.ability_targets(warg, "lunge") == [mate], "... nor at one beside it: over him, at his friend behind")
	_check(b.ability_chance(warg, "lunge", merc) == mini(95, b.hit_chance(warg, merc, warg.cell) + 10), "... at +10 to hit")
	# The hunt: whoever has nobody at its side comes nearer.
	warg.cell = Vector2i(9, 9)
	wolf.cell = Vector2i(10, 10)
	_check(b.mech.hunt_prey(warg) == merc, "the prey is the nearest")
	var way: Array = b.mech.hunt_way(wolf, merc)
	_check(way.size() == 2 and BattleGrid.manhattan(way[-1], merc.cell) == 8, "a wolf comes two tiles nearer (%s)" % [way])
	wolf.cell = Vector2i(6, 5)
	_check(b.mech.hunt_way(wolf, merc).is_empty(), "one already at him stays")
	# The bone: once, for the whole battle; it scars twice as often.
	b.mech.break_bone(merc)
	b.mech.break_bone(merc)
	_check(merc.weakness() == 2 and merc.weakened.size() == 1 and b.mech.pay_weakness(merc) == 2 and merc.weakness() == 2, "a broken bone: 2 AP every turn, once")
	# The hide.
	var dire := _add_unit(b, "dire_wolf", GameData.TEAM_ENEMY, Vector2i(8, 8))
	_check(dire.bleeds() and not dire.bleeds_on() and warg.bleeds_on(), "a dire wolf's wounds do not bleed on")
	merc.data.set_gear("right_hand", "cleaver")
	_check(b.open_grievous(merc, warg, 20) and not b.open_grievous(merc, dire, 20), "... not even a cleaver's")
	_check(b.howl_targets(dire).is_empty(), "nobody near enough to howl at")
	merc.cell = Vector2i(8, 6)
	_check(b.howl_targets(dire) == [merc], "... within four tiles")
	# Every one of them says what it does.
	for pair in [[wolf, "harry"], [wolf, "circle_the_prey"], [warg, "lunge"], [warg, "call_the_hunt"], [dire, "bone_breaker"], [dire, "dread_howl"], [dire, "shake_and_fling"]]:
		_check(b.action_desc(pair[0], pair[1]).length() > 60, "the tooltip says what %s does" % pair[1])


## Step 38d: the spiders' kits by the rules: whom a pounce, a reel and a cocoon reach, where a spitter runs and spatters, the
## silk, the eyes, the mother's venom and what the AI picks.
func _test_spider_kits() -> void:
	var b := _make_battle()
	b.ai = BattleAI.new(b)
	var merc := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 5))
	var mate := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 6))
	var spider := _add_unit(b, "giant_spider", GameData.TEAM_ENEMY, Vector2i(9, 5))
	spider.ap = 9
	_check(b.ability_targets(spider, "pounce") == [merc, mate], "it pounces on either from four tiles off (%s)" % [b.ability_targets(spider, "pounce").size()])
	_check(b.ability_targets(spider, "reel_in").is_empty(), "nobody in a web, nobody to reel in")
	spider.cell = Vector2i(8, 5)
	merc.netted = true
	merc.rooted = true
	_check(b.ability_targets(spider, "reel_in") == [merc] and b.pull_cell(spider, merc) == Vector2i(6, 5), "a man in a web, three tiles off: a tile nearer")
	_check(b.ai.action_score(spider, merc, "reel_in") == 4.5, "... worth more out of his friend's side")
	merc.cell = Vector2i(7, 5)
	_check(b.ability_targets(spider, "reel_in").is_empty(), "... not one already beside it")
	# Eight eyes.
	mate.cell = Vector2i(8, 4)
	_check(b.surround_bonus(merc, spider) == 0, "two beside it gain nothing from each other")
	spider.data.skills = []
	_check(b.surround_bonus(merc, spider) == 10, "... as they would without its eight eyes")
	# The mother: whom she can wrap, her venom, her silk.
	var mother := _add_unit(b, "spider_broodmother", GameData.TEAM_ENEMY, Vector2i(7, 6))
	mother.ap = 9
	_check(b.ability_targets(mother, "cocoon") == [merc], "she wraps whoever is caught beside her")
	merc.netted = false
	merc.rooted = false
	_check(b.ability_targets(mother, "cocoon").is_empty(), "... and nobody who is not")
	_check(b.mech.poison_turns(mother) == 3 and b.mech.poison_turns(spider) == 2, "her venom works three turns, the others' two")
	_check(_sorted(b.mech.silk_cells(mother, Vector2i(7, 5))) == [Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 5)], "her silk: three tiles across her front")
	_check(b.ai.silk_pick(mother) == Vector2i(7, 5), "... on the side her enemy is")
	b.mech.lay_ground(b.mech.silk_cells(mother, Vector2i(7, 5)), "web", GameData.TEAM_ENEMY)
	_check(b.ai.silk_pick(mother) == Battle.NO_CELL and b.grid.ground.size() == 3, "... once a place")
	# Her young: beside her, two at a time, and they run when she is gone.
	b.mech.spawn(mother)
	var young: Array = b.units.slice(-2)
	_check(young.all(func(u): return u.data.kit_id == "spiderling" and u.summoned and BattleGrid.manhattan(u.cell, mother.cell) <= 2), "two spiderlings come out of her")
	_check(b.sense_of(young[0]) == "tremor", "... and feel as she does")
	b.units.erase(mother)
	b.mech.break_bonds(mother)
	_check(young.all(func(u): return u.is_fleeing()) and not spider.is_fleeing(), "she falls, and her young run")
	for u in young:
		b.units.erase(u)
	# The spitter: away from whoever is beside it, a spatter on two or on good armor, a condition a hit.
	var spitter := _add_unit(b, "spitting_spider", GameData.TEAM_ENEMY, Vector2i(12, 5))
	spitter.ap = 9
	b.units.erase(spider)
	merc.cell = Vector2i(13, 5)
	mate.cell = Vector2i(20, 14)
	var off: Vector2i = b.ai.scuttle_pick(spitter)
	_check(BattleGrid.manhattan(off, Vector2i(12, 5)) == 3 and BattleGrid.manhattan(off, merc.cell) == 4, "it scuttles as far as it can still spit from (%s)" % off)
	_check(b.ai.spatter_pick(spitter) == Battle.NO_CELL, "one man in a jerkin is not worth a spatter")
	merc.data.set_gear("chest", "chainmail")
	_check(b.ai.spatter_pick(spitter) != Battle.NO_CELL, "a man in mail is")
	var hp := merc.data.hp
	b.mech.acid_spatter(spitter, Vector2i(14, 5))
	_check(merc.data.hp < hp and merc.layer_condition(false) == 1 and b.grid.ground[Vector2i(14, 5)]["kind"] == "acid", "the spatter burns him, eats at his mail and stays on the ground")
	_check(b.ability_block_reason(spitter, "acid_spatter") == "", "... with somebody in its reach")


## Step 38e: the boars' kits by the rules: whom a charge and a run through reach, the bay, the bristles, the rage, the sire, what
## it shakes off, and what the AI picks.
func _test_boar_kits() -> void:
	var b := _make_battle()
	b.ai = BattleAI.new(b)
	var merc := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 5))
	var boar := _add_unit(b, "boar", GameData.TEAM_ENEMY, Vector2i(9, 5))
	boar.ap = 9
	_check(b.ability_targets(boar, "charge") == [merc], "a boar charges a man four tiles off")
	boar.cell = Vector2i(9, 6)
	_check(b.ability_targets(boar, "charge").is_empty(), "... not on a slant")
	boar.cell = Vector2i(9, 5)
	var plain: float = b.ai.action_score(boar, merc, "charge")
	merc.spearwall = true
	merc.data.set_gear("right_hand", "spear")
	_check(b.ai.action_score(boar, merc, "charge") < plain, "a levelled spear makes it think twice")
	merc.spearwall = false
	merc.data.set_gear("right_hand", "sword")
	boar.cell = Vector2i(10, 7)
	var line_up: Array = b.ai.charge_setup(boar)
	_check(not line_up.is_empty() and line_up.size() <= 2, "out of line, it steps into it first (%s)" % [line_up])
	boar.cell = line_up[-1] if not line_up.is_empty() else boar.cell
	_check(b.ability_targets(boar, "charge") == [merc], "... and can charge from there")
	boar.cell = Vector2i(6, 5)
	_check(b.ai.charge_setup(boar).is_empty(), "... not with somebody at its side")
	boar.cell = Vector2i(9, 5)
	# Bristling: the next blow after a wound.
	var still := b.damage_range(boar, merc)
	boar.bristled = true
	_check(b.damage_range(boar, merc).y > still.y or b.wear_range(boar, merc).y > 0, "bristling, its next blow is harder")
	_check(b.origin_damage(boar, merc) == 2, "... by 2")
	boar.bristled = false
	# The great boar: through two, never with somebody behind them; its bay; its sire's eye.
	var great := _add_unit(b, "great_boar", GameData.TEAM_ENEMY, Vector2i(4, 5))
	great.ap = 9
	var mate := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(6, 5))
	_check(b.pick_cells(great, "trample") == [Vector2i(5, 5)] and b.ai.run_pick(great, "trample") == Vector2i(5, 5), "it tramples through two to the free tile behind them")
	boar.cell = Vector2i(7, 5)
	_check(b.pick_cells(great, "trample").is_empty() and b.ability_block_reason(great, "trample") == "Nobody to run through that way.", "... not with that tile taken")
	_check(b.mech.aura(boar, "hit") == 5 and b.mech.aura(great, "hit") == 0, "the sire: +5 to the boars near it")
	boar.cell = Vector2i(20, 14)
	great.at_bay = true
	mate.cell = Vector2i(4, 8)
	_check(b.whirl_threats(mate, Vector2i(4, 7), Vector2i(4, 6)) == [great] and great.stance() == "stand_at_bay", "at bay: whoever steps next to it is gored")
	great.bay_struck.append(mate)
	_check(b.whirl_threats(mate, Vector2i(4, 7), Vector2i(4, 6)).is_empty(), "... once each")
	great.clear_stances()
	_check(not great.at_bay and great.bay_struck.is_empty(), "... until its next turn")
	b.units.erase(great)
	# The razorback: one man on the run, its rage, and what it shakes off.
	var razor := _add_unit(b, "razorback", GameData.TEAM_ENEMY, Vector2i(3, 5))
	razor.ap = 9
	mate.cell = Vector2i(12, 12)
	_check(b.pick_cells(razor, "gouging_run") == [Vector2i(4, 5)] and b.ai.run_pick(razor, "gouging_run") == Vector2i(4, 5), "it gores one man on the run and comes out behind him")
	mate.cell = Vector2i(6, 5)
	_check(b.pick_cells(razor, "gouging_run").is_empty(), "... not two")
	mate.cell = Vector2i(12, 12)
	var guard := b.target_defense(merc, razor, false)
	_check(not razor.enraged(), "whole, it keeps its head")
	razor.data.hp = 19
	_check(razor.enraged() and b.target_defense(merc, razor, false) == guard - 10, "below half its Health: enraged, 10 less Defense")
	razor.data.resolve = -500
	b.morale_check(razor, -500)
	_check(razor.morale == GameData.Morale.STEADY, "... and it never wavers")
	razor.rooted = true
	razor.netted = true
	razor.blinded = true
	razor.reeled = 3
	razor.ap = 3
	razor.fatigue = 40
	_check(b.mech.burdened(razor), "held, it has something to shake off")
	b.mech.shake_off(razor)
	_check(not b.mech.burdened(razor) and razor.ap == 6 and razor.fatigue == 25, "it shakes it all off: its AP and 15 fatigue back")
	for pair in [[boar, "charge"], [boar, "toss"], [great, "trample"], [great, "stand_at_bay"], [great, "shoulder_barge"], [razor, "razor_sweep"], [razor, "gouging_run"], [razor, "shake_it_off"]]:
		_check(b.action_desc(pair[0], pair[1]).length() > 60, "the tooltip says what %s does" % pair[1])


## Step 38f: the undead's kits by the rules: the ranks' shields and drill, the volley, the oath, the shield near its lord, the heap, what
## a cold hand and a pilum leave, the long rush, the lords' bodies and reach, and what the AI makes of them.
func _test_undead_kits() -> void:
	var b := _make_battle()
	b.ai = BattleAI.new(b)
	b.round_number = 2
	var merc := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 5))
	var archer := _add_unit(b, "raider_archer", GameData.TEAM_PLAYER, Vector2i(5, 8))
	var legion: Array = [Vector2i(9, 5), Vector2i(9, 6), Vector2i(9, 7)].map(func(c): return _add_unit(b, "grave_legionary", GameData.TEAM_ENEMY, c))
	for u in legion + [merc, archer]:
		u.ap = 9
	# The drill and the locked shields.
	var drill: Array = b.role_defenses(legion[1], false)
	_check(drill == [["legion_drill", 10]] and b.role_defenses(legion[0], false) == [["legion_drill", 5]], "the drill: +5 for each legionary beside it (%s)" % [drill])
	_check(b.can_use_ability(legion[1], "lock_shields"), "with one beside it, it can lock shields")
	legion[1].locked = true
	_check(not b.mech.locked_up(legion[1]), "one shield alone locks nothing")
	legion[0].locked = true
	_check(b.mech.locked_up(legion[1]) and b.role_defenses(legion[1], false).has(["lock_shields", 15]) and legion[1].stance() == "lock_shields", "two do: +15 Defense")
	archer.cell = Vector2i(5, 6)
	_check(b.hit_chance(archer, legion[1], archer.cell) == 0, "a shot from the front does nothing")
	_check(b.hit_chance(archer, legion[1], Vector2i(13, 6)) > 0, "... one from behind does")
	legion[1].clear_stances()
	_check(not legion[1].locked, "... until its next turn")
	legion[0].clear_stances()
	for u in legion.slice(1):
		b.units.erase(u)
	_check(b.ability_block_reason(legion[0], "lock_shields") == "No shield of the rank next to it to lock with.", "alone it cannot")
	# The archers' volley and their cold arrow.
	var bones: Array = [Vector2i(9, 9), Vector2i(9, 10)].map(func(c): return _add_unit(b, "skeleton_archer", GameData.TEAM_ENEMY, c))
	merc.volley = [bones[0]]
	merc.volley_round = 2
	_check(b.mech.scent_hits(bones[1], merc, true) == [["ranked_volley", 10]] and b.mech.scent_hits(bones[0], merc, true).is_empty(), "the second archer at the same man: +10, the first nothing for himself")
	b.round_number = 3
	_check(b.mech.scent_hits(bones[1], merc, true).is_empty(), "... this round only")
	var quick := b.round_initiative_of(merc)
	b.mech.chill(merc, 10, 0, 1)
	_check(b.round_initiative_of(merc) == quick - 10, "a cold arrow slows him")
	b.round_number = 5
	_check(b.round_initiative_of(merc) == quick, "... for a round")
	b.mech.chill(merc, 15, 10, 2)
	_check(b.mech.scent_hits(merc, bones[0], false) == [["grave_chill", -10]], "a grave chill: 10 less to hit")
	merc.cold_until = 0
	# Over the ranks.
	var jav := _add_unit(b, "grave_javelineer", GameData.TEAM_ENEMY, Vector2i(9, 5))
	b.units.erase(legion[0])
	legion[0].cell = Vector2i(7, 5)
	b.units.append(legion[0])
	_check(b.cover_count(jav, merc, jav.cell, merc.cell) == 0 and b.cover_count(bones[0], merc, Vector2i(9, 5), merc.cell) == 1, "a javelineer throws over its own ranks, an archer cannot")
	# The pilum: only at a shield, which then counts for nothing until it is wrenched free.
	jav.data.set_gear("left_hand", "grave_pilum")
	jav.ap = 9
	jav.cell = Vector2i(7, 6)
	merc.cell = Vector2i(6, 5)
	merc.data.set_gear("left_hand", "")
	_check(jav.data.hand_of("pilum_in_the_shield") == "left_hand" and b.ability_targets(jav, "pilum_in_the_shield").is_empty(), "no shield, nothing to foul")
	merc.data.set_gear("left_hand", "wooden_shield")
	_check(b.ability_targets(jav, "pilum_in_the_shield") == [merc], "a shield: from the hand that throws")
	var guard := b.target_defense(jav, merc, false)
	merc.shield_fouled = true
	_check(b.target_defense(jav, merc, false) == guard - merc.data.shield_defense(false) and b.actions_of(merc).has("wrench_free") and b.can_use_ability(merc, "wrench_free"), "fouled, it counts for nothing, and he can wrench it free")
	merc.shield_fouled = false
	jav.data.set_gear("left_hand", "")
	_check(not jav.data.action_ids().has("pilum_in_the_shield"), "with nothing left to throw, no such action")
	for u in [jav, legion[0]] + bones:
		b.units.erase(u)
	# The warden: bars the way; its oath.
	merc.cell = Vector2i(5, 5)
	var warden := _add_unit(b, "barrow_warden", GameData.TEAM_ENEMY, Vector2i(9, 5))
	var skel := _add_unit(b, "skeleton", GameData.TEAM_ENEMY, Vector2i(9, 6))
	warden.barring = true
	_check(b.whirl_threats(merc, Vector2i(7, 5), Vector2i(8, 5)) == [warden], "barring the way, it strikes whoever steps up")
	warden.clear_stances()
	b.mech.oath(skel, merc)
	_check(warden.gift_ap == 3 and b.mech.scent_hits(warden, merc, false) == [["grave_oath", 10]], "its neighbour falls: 3 AP more and +10 on whoever did it")
	warden.gift_ap = 0
	# The heap: half from blades, double from a mace; it holds nobody.
	skel.armor_lost = 999
	merc.data.set_gear("right_hand", "sword")
	var cut := b.damage_range(merc, skel)
	skel.set_heaped(true)
	_check(absi(b.damage_range(merc, skel).y * 2 - cut.y) <= 1 and not b.exerts_zoc(skel), "a heap: a sword does half")
	merc.data.set_gear("right_hand", "club")
	var crush := b.damage_range(merc, skel)
	skel.set_heaped(false)
	_check(absi(crush.y - b.damage_range(merc, skel).y * 2) <= 1, "... a club double")
	skel.data.hp = 10
	skel.cell = Vector2i(6, 5)
	_check(not b.ai.should_heap(skel), "it does not heap up beside a club")
	merc.data.set_gear("right_hand", "sword")
	_check(b.ai.should_heap(skel), "... but beside a sword, badly hurt, yes")
	b.units.erase(skel)
	b.units.erase(warden)
	# The draugr: the huscarl by its lord, the reaver's long rush, the unfeeling and the deathless.
	var huscarl := _add_unit(b, "draugr_huscarl", GameData.TEAM_ENEMY, Vector2i(12, 5))
	var lord := _add_unit(b, "draugr_lord", GameData.TEAM_ENEMY, Vector2i(14, 5))
	_check(b.role_defenses(huscarl, false).has(["lords_shield", 10]) and b.mech.aura(huscarl, "hit") == 5, "within 3 tiles of its lord: +10 Defense, and +5 to hit")
	lord.cell = Vector2i(17, 5)
	_check(b.role_defenses(huscarl, false).is_empty(), "... no farther")
	var reaver := _add_unit(b, "draugr_reaver", GameData.TEAM_ENEMY, Vector2i(10, 5))
	reaver.ap = 9
	_check(b.mech.run_path(reaver, merc, 3, b.mech.rush_end(reaver)) == [Vector2i(9, 5), Vector2i(8, 5), Vector2i(7, 5)] and b.ability_targets(reaver, "raiders_rush") == [merc], "a reaver rushes three tiles and strikes from two away")
	var champion := _add_unit(b, "draugr_champion", GameData.TEAM_ENEMY, Vector2i(7, 8))
	champion.ap = 9
	_check(b.ai.challenge_pick(champion) != null and b.ability_targets(champion, "champions_challenge").has(archer), "a champion challenges whom it sees")
	archer.called_by = champion
	merc.called_by = champion
	_check(b.ai.challenge_pick(champion) == null, "... once each")
	archer.called_by = null
	merc.called_by = null
	# The lord: people's bodies within four tiles, not beasts'.
	for u in [huscarl, reaver, champion]:
		b.units.erase(u)
	lord.cell = Vector2i(10, 10)
	lord.ap = 9
	_check(b.ability_block_reason(lord, "raise_the_fallen") == "No body near enough to raise.", "nobody fallen, nobody to raise")
	var fell := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(12, 10))
	var hound := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(11, 10))
	fell.data.set_gear("right_hand", "war_axe")
	fell.data.set_gear("chest", "chainmail")
	for u in [fell, hound]:
		b.units.erase(u)
		b.mech.note_fall(u, "blunt")
	_check(b.mech.raisable(lord).size() == 1, "a man's body can be raised, a wolf's cannot")
	b.mech.raise_the_fallen(lord)
	var up: BattleUnit = b.units[-1]
	_check(up.team == GameData.TEAM_ENEMY and up.cell == Vector2i(12, 10) and up.data.race_id == "skeleton" and up.data.gear("right_hand") == "war_axe" and up.data.gear("chest") == "chainmail",
		"he stands up a skeleton, in his own mail, his own axe in hand, against his friends")
	_check(up.summoned and up.risen and up.data.display_name.contains(fell.data.display_name) and b.mech.raisable(lord).is_empty() and fell.data.gear("right_hand") == "war_axe", "... once, his name on him, his own gear still his")
	for id in GameData.KITS["draugr_lord"]["actions"] + GameData.KITS["barrow_king"]["actions"]:
		_check(b.action_desc(lord, id).length() > 60, "the tooltip says what %s does" % id)
	# The search (a host stood still for a hundred rounds): at the other side's front with nobody known, it looks on.
	b.fog = true
	var host := _add_unit(b, "skeleton", GameData.TEAM_ENEMY, Vector2i(BattleGrid.front_column(Battle.MAP_W, true), 8))
	b.refresh_fog()
	b.last_seen = {}
	var look: Array = b.search_cells(host)
	_check(not look.is_empty() and look.all(func(c): return c.x <= host.cell.x and not b.enemy_seen_cells.has(c)), "where nobody of its own can see, on the company's side")
	b.fog = false


## Step 38g: the orcs' kits by the rules: the ranks' numbers, what a throw, an advance and a frenzy change, the chiefs' orders, oath,
## hunt and banner, and what the AI makes of them.
func _test_orc_kits() -> void:
	var b := _make_battle()
	b.ai = BattleAI.new(b)
	b.round_number = 3
	var merc := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 5))
	var second := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 6))
	var orc := func(kit_id: String, cell: Vector2i) -> BattleUnit:
		var u := _add_unit(b, kit_id, GameData.TEAM_ENEMY, cell)
		u.ap = 9
		return u
	# The whelp: quick, and bolder at whoever an older orc has hit.
	var whelp: BattleUnit = orc.call("orc_whelp", Vector2i(6, 5))
	_check(b.round_initiative_of(whelp) == whelp.data.current_initiative() + 10, "a whelp is eager: +10 Initiative")
	_check(b.ability_targets(whelp, "prove_yourself").is_empty(), "nobody hit yet, nothing to prove")
	merc.orc_hit_round = 2
	_check(b.ability_targets(whelp, "prove_yourself") == [merc], "an older orc hit him last round: now it may")
	_check(b.hit_chance(whelp, merc, whelp.cell, Battle.NO_CELL, false, "prove_yourself") == mini(95, b.hit_chance(whelp, merc, whelp.cell) + 15), "... at +15")
	merc.armor_lost = 999
	_check(b.damage_range(whelp, merc, "prove_yourself").x == b.damage_range(whelp, merc).x + 2, "... and 2 more damage")
	b.round_number = 4
	_check(b.ability_targets(whelp, "prove_yourself").is_empty(), "two rounds on it is forgotten")
	b.round_number = 3
	b.units.erase(whelp)
	# The tusker's skull and its butt.
	var tusker: BattleUnit = orc.call("orc_warrior", Vector2i(6, 5))
	tusker.data.set_gear("head", "")
	var on_skull := b._blow_outcome(merc, tusker, 30, "", true).x
	tusker.data.skills.erase("thick_skull")
	var on_head := b._blow_outcome(merc, tusker, 30, "", true).x
	tusker.data.skills.append("thick_skull")
	_check(absi(on_skull - roundi(on_head * 0.67)) <= 1, "a thick skull: a third less on the head (%d, %d)" % [on_skull, on_head])
	_check(b.attack_kind(tusker, "tusk_butt") == "blunt" and b.damage_range(tusker, merc, "tusk_butt").y < b.damage_range(tusker, merc).x, "a butt is blunt, and does little")
	# The bloodrager's frenzy.
	var rager: BattleUnit = orc.call("orc_bloodrager", Vector2i(4, 5))
	rager.data.hp = 10
	var plain := b.damage_range(rager, merc)
	rager.frenzied = true
	_check(b.damage_range(rager, merc).x == plain.x + 4 and b.role_defenses(rager, false).has(["blood_frenzy", -15]), "a frenzy: +4 damage, -15 Defense")
	b.mech.blood_drunk(rager)
	_check(rager.data.hp == 15, "... and 5 Health back for a wound")
	rager.frenzied = false
	b.mech.blood_drunk(rager)
	_check(rager.data.hp == 15, "... only while it lasts")
	b.units.erase(rager)
	# The ironback: walks through blows, moved by nobody.
	var iron: BattleUnit = orc.call("orc_ironback", Vector2i(6, 4))
	_check(b.immovable(iron) and not b.immovable(tusker), "nothing pushes an ironback")
	iron.armor_lost = 999
	var full := b.damage_range(merc, iron)
	iron.advancing = true
	_check(absi(b.damage_range(merc, iron).y * 2 - full.y) <= 1, "on its advance a free attack does half")
	var way := [Vector2i(7, 4)]
	iron.cell = Vector2i(6, 5)
	tusker.cell = Vector2i(11, 9)
	_check(b.path_risk(iron, way)["p_pass"] == 1.0 and not b.path_risk(iron, way)["threats"].is_empty(), "... and does not stop it")
	iron.advancing = false
	_check(b.path_risk(iron, way)["p_pass"] < 1.0, "... which it does otherwise")
	iron.cell = Vector2i(6, 4)
	var bowman := _add_unit(b, "raider_archer", GameData.TEAM_PLAYER, Vector2i(3, 4))
	_check(not b.ai.advance_pick(iron).is_empty(), "with an archer behind the line it goes through")
	b.units.erase(bowman)
	_check(b.ai.advance_pick(iron).is_empty(), "... with nobody softer there, no")
	b.units.erase(iron)
	# The shield-tusks.
	var tusks: Array = [Vector2i(8, 5), Vector2i(8, 6)].map(func(c): return orc.call("orc_shield_tusk", c))
	_check(b.role_defenses(tusks[0], false).has(["wall_of_tusks", 10]) and tusks[0].data.action_ids().has("spiked_ram"), "two shield-tusks: +10 Defense each")
	tusks[1].data.set_gear("left_hand", "")
	_check(b.role_defenses(tusks[0], false).is_empty() and not tusks[1].data.action_ids().has("spiked_ram"), "one without its shield: no wall, no ram")
	for u in tusks:
		b.units.erase(u)
	# The hurlers: a tile farther, surer close by, and two axes in one throw.
	var spear: BattleUnit = orc.call("orc_spear_hurler", Vector2i(9, 5))
	spear.data.set_gear("left_hand", "orc_heavy_javelin")
	_check(b.ability_targets(spear, "throw").has(merc) and spear.data.action_ids().has("pinning_throw"), "a strong arm throws four tiles")
	b.units.erase(spear)
	var axer: BattleUnit = orc.call("orc_axe_hurler", Vector2i(8, 5))
	axer.data.set_gear("left_hand", "orc_throwing_axe")
	axer.data.hold("throw")
	_check(not b.origin_hits(axer, merc, Vector2i(8, 5), true).has(["close_throw", 10]) and b.origin_hits(axer, merc, Vector2i(7, 5), true).has(["close_throw", 10]), "+10 to hit within two tiles")
	axer.data.hand = ""
	axer.cell = Vector2i(7, 5)
	_check(b.can_use_ability(axer, "two_at_once") and b.mech.second_mark(axer, merc) == second, "two at once: the second at whoever stands beside the first")
	axer.data.ranged_skill = 60
	for u in [merc, second]:  # (their own dice aside: neither falls to one axe)
		u.data.max_hp = 80
		u.data.hp = 80
		u.data.ranged_defense = 5
	_check(b.ai.best_action(axer) == ["two_at_once", merc] or b.ai.best_action(axer) == ["two_at_once", second], "... and the AI sees what two are worth (%s)" % [b.ai.best_action(axer)])
	axer.throws = GameData.weapon_throws(axer.data.gear("left_hand")) - 1
	_check(b.ability_block_reason(axer, "two_at_once") == "Needs two axes to throw.", "... with two axes to throw")
	b.units.erase(axer)
	# The warlord: an order for whoever has somebody to strike, though its turn is over; an oath; no flight near it.
	var lord: BattleUnit = orc.call("orc_warlord", Vector2i(9, 5))
	tusker.cell = Vector2i(6, 5)
	tusker.ap = 0
	merc.data.hp = 5
	second.cell = Vector2i(6, 6)
	_check(b.mech.order_prey(tusker) == merc and b.ability_targets(lord, "bellowed_order") == [tusker] and b.ai.order_pick(lord) == tusker, "a tusker with no AP left strikes at an order, at the weakest beside it")
	merc.cell = Vector2i(2, 2)
	second.cell = Vector2i(2, 3)
	_check(b.ability_block_reason(lord, "bellowed_order") == "No orc near enough with somebody to strike.", "nobody to strike, no order")
	merc.cell = Vector2i(5, 5)
	second.cell = Vector2i(5, 6)
	var before := b.damage_range(tusker, merc)
	b.mech.blood_oath(lord)
	_check(b.damage_range(tusker, merc).x == before.x + 4 and lord.oath_until == 4, "a blood oath: +4 damage for the orcs near, to the end of the next round")
	b.round_number = 5
	_check(b.damage_range(tusker, merc).x == before.x, "... and no longer")
	b.round_number = 3
	_check(b.kept_from_running(tusker) and not b.kept_from_running(merc), "near the chief no orc runs")
	tusker.cell = Vector2i(3, 5)
	_check(not b.kept_from_running(tusker), "... six tiles off it may")
	b.units.erase(lord)
	# The warchief: the most seasoned is hunted; his due.
	var chief: BattleUnit = orc.call("orc_warchief", Vector2i(9, 5))
	second.data.level = 6
	_check(b.mech.chief_of(chief) == second, "the hunt goes for the most seasoned")
	b.mech.hunt_the_chief(chief)
	_check(b.mech.scent_hits(tusker, second, false) == [["hunt_the_chief", 15]] and b.mech.scent_hits(tusker, merc, false).is_empty() and b.mech.scent_hits(merc, second, false).is_empty(), "every orc has +15 at that one, nobody else")
	tusker.cell = Vector2i(7, 5)
	chief.data.hp = 20
	b.mech.orc_kill(second, tusker)
	_check(chief.data.hp == 25, "an orc near him kills: 5 Health back")
	_check(not b.mech.drive_way(orc.call("orc_warrior", Vector2i(10, 8))).is_empty(), "driven, an orc comes nearer")
	b.units.erase(chief)
	# The great warchief: nobody runs while it lives; the banner, and who tears it down.
	var great: BattleUnit = orc.call("orc_great_warchief", Vector2i(14, 9))
	tusker.cell = Vector2i(6, 5)
	_check(b.kept_from_running(tusker) and b.mech.bond_of(great, tusker) == {"kin": "orcs", "test": -20}, "feared above all, however far")
	var brave := b.morale_chance(tusker, 0)
	b.grid.set_banner(Vector2i(6, 4), GameData.TEAM_ENEMY)
	_check(b.mech.near_banner(tusker) and b.morale_chance(tusker, 0) == mini(95, brave + 10) and not b.mech.near_banner(merc), "a bone banner: +10 Resolve near it")
	b.units.erase(great)
	_check(b.kept_from_running(tusker), "... and nobody near it runs")
	_check(not b.actions_of(merc).has("tear_it_down"), "from two tiles away he cannot reach it")
	merc.cell = Vector2i(6, 3)
	merc.ap = 9
	_check(b.actions_of(merc).has("tear_it_down") and b.can_use_ability(merc, "tear_it_down") and not b.actions_of(tusker).has("tear_it_down") and b.mech.tile_lines(Vector2i(6, 4), GameData.TEAM_PLAYER).size() == 1,
		"beside it he can tear it down, and the tile says so")
	b.mech.tear_down(merc)
	_check(b.grid.banners.is_empty() and not b.kept_from_running(tusker), "torn down, it holds nobody")
	for kit_id in GameData.KITS:
		if GameData.kin_of(kit_id) == "orcs":
			for id in GameData.KITS[kit_id]["actions"]:
				_check(b.action_desc(tusker, id).length() > 60, "the tooltip says what %s does" % id)


## Step 38h: the goblins' kits by the rules: the ranks' passives, the snare that holds, the leaders' whip, hiding place, marks, throne
## and counting, and what the AI makes of them.
func _test_goblin_kits() -> void:
	var b := _make_battle()
	b.ai = BattleAI.new(b)
	b.round_number = 3
	var merc := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 5))
	var archer := _add_unit(b, "raider_archer", GameData.TEAM_PLAYER, Vector2i(3, 5))
	merc.ap = 9
	archer.ap = 9
	var gob := func(kit_id: String, cell: Vector2i) -> BattleUnit:
		var u := _add_unit(b, kit_id, GameData.TEAM_ENEMY, cell)
		u.ap = 9
		return u
	# The sneak: hard to catch on its way.
	var sneak: BattleUnit = gob.call("goblin_skirmisher", Vector2i(6, 5))
	merc.data.melee_skill = 90
	var caught := b.hit_chance(merc, sneak, merc.cell, Battle.NO_CELL, true)
	sneak.data.skills.erase("greased")
	_check(b.hit_chance(merc, sneak, merc.cell, Battle.NO_CELL, true) == caught + 15, "a greased sneak: 15 less for a free attack")
	sneak.data.skills.append("greased")
	# The archer behind another.
	var bow: BattleUnit = gob.call("goblin_archer", Vector2i(8, 5))
	_check(b.role_defenses(bow, true).has(["small_target", 10]) and b.role_defenses(bow, false).is_empty(), "a small target for arrows, not for blows")
	_check(b.ability_block_reason(bow, "shoot_from_behind") == "No goblin next to it to hide behind.", "nobody to hide behind")
	sneak.cell = Vector2i(7, 5)
	_check(b.can_use_ability(bow, "shoot_from_behind") and b.hit_chance(bow, merc, bow.cell, Battle.NO_CELL, false, "shoot_from_behind") > b.hit_chance(bow, merc, bow.cell), "behind a sneak: over its head")
	bow.ducked = true
	_check(b.role_defenses(bow, true).has(["shoot_from_behind", 15]), "... and +15 against arrows until its next turn")
	b.units.erase(bow)
	# The cutthroat: a back with one of its own behind it.
	var knife: BattleUnit = gob.call("goblin_cutthroat", Vector2i(6, 5))
	merc.armor_lost = 999
	sneak.cell = Vector2i(5, 6)
	var front := b.damage_range(knife, merc)
	sneak.cell = Vector2i(4, 5)
	_check(b.damage_range(knife, merc) == front * 2, "a knife in the back: double (%s, %s)" % [front, b.damage_range(knife, merc)])
	_check(b.mech.in_the_back(knife, merc, Vector2i(6, 5)) and not b.mech.in_the_back(knife, merc, Vector2i(5, 4)), "... straight across from one of its own")
	b.units.erase(knife)
	# The sharpshooter, the netter, the poisoner.
	var shot: BattleUnit = gob.call("goblin_sharpshooter", Vector2i(9, 5))
	_check(b.origin_hits(shot, merc, shot.cell, true).has(["patient_aim", 10]) and not b.origin_hits(shot, merc, Vector2i(9, 6), true).has(["patient_aim", 10]), "patient: +10 from where it stands")
	shot.moved = true
	_check(not b.origin_hits(shot, merc, shot.cell, true).has(["patient_aim", 10]), "... if it has not moved")
	b.units.erase(shot)
	var netter: BattleUnit = gob.call("goblin_netter", Vector2i(7, 5))
	_check(not b.origin_hits(netter, merc, netter.cell, true).has(["biggest_first", 10]), "a man in a jerkin is not big")
	merc.data.race_id = "centaur"
	_check(b.origin_hits(netter, merc, netter.cell, true).has(["biggest_first", 10]), "a centaur is")
	merc.data.race_id = "human"
	var poisoner: BattleUnit = gob.call("goblin_poisoner", Vector2i(9, 9))
	_check(b.mech.poison_turns(poisoner) == GameData.POISON_TURNS + 1, "a poisoner's works a turn longer")
	b.units.erase(poisoner)
	# The pole-hand: from two tiles only, and safer behind somebody.
	var pole: BattleUnit = gob.call("goblin_pole_hand", Vector2i(7, 5))
	netter.cell = Vector2i(9, 9)
	sneak.cell = Vector2i(6, 5)
	_check(b.ability_targets(pole, "leg_cut") == [merc] and b.role_defenses(pole, false, Battle.NO_CELL, merc).has(["behind_the_others", 10]), "a leg cut from two tiles, a sneak between them")
	sneak.cell = Vector2i(9, 8)
	_check(b.role_defenses(pole, false, Battle.NO_CELL, merc).is_empty(), "... nobody between them, no cover")
	pole.cell = Vector2i(6, 5)
	_check(b.ability_targets(pole, "leg_cut").is_empty(), "too near for its legs")
	# The boss: the whip and the turn it buys, his lads, the shiny one, no flight near him.
	var boss: BattleUnit = gob.call("goblin_boss", Vector2i(8, 5))
	pole.cell = Vector2i(7, 5)
	b.turn_queue = [merc, pole]
	var health := pole.data.hp
	b.mech.whip(boss, pole)
	_check(pole.data.hp == health - 3 and pole.gift_ap == 3 and b.turn_queue == [pole, merc], "whipped: 3 Health, 3 AP, and its turn comes next")
	_check(not b.mech.can_whip(pole) and not b.mech.can_whip(boss) and b.mech.can_whip(sneak), "... once a turn, and never a leader")
	b.turn_queue = []
	pole.gift_ap = 0
	boss.hiding = true
	_check(b.mech.scapegoat(merc, boss) == pole and b._guard_lines(merc, "slash", boss) is Array, "behind his lads: the first attack is for one of them")
	pole.cell = Vector2i(9, 7)
	_check(b.mech.scapegoat(merc, boss) == null and b.ability_block_reason(boss, "behind_you_lads") == "No goblin next to it to hide behind.", "... if one is beside him")
	boss.hiding = false
	merc.armor_lost = 0
	merc.data.set_gear("chest", "plate_armor")
	_check(b.mech.shiniest(boss) == merc, "the shiny one: the best armor")
	merc.shiny_until = 4
	_check(b.mech.scent_hits(pole, merc, false).has(["shiny_ones_first", 10]) and b.mech.scent_hits(merc, merc, false).is_empty(), "every goblin has +10 at him")
	merc.shiny_until = -1
	_check(b.kept_from_running(pole), "near the boss no goblin runs")
	b.units.erase(boss)
	_check(not b.kept_from_running(pole), "... without him they do")
	# The overseer: counts, looses, brings nets.
	var over: BattleUnit = gob.call("goblin_overseer", Vector2i(10, 7))
	_check(b.kept_from_running(pole), "an overseer counts the dead: few yet")
	for i in 4:
		b.mech.fallen.append({"unit": sneak, "cell": Vector2i(0, i)})
	_check(not b.kept_from_running(pole), "... half of them fallen, they may run")
	b.mech.fallen = []
	_check(b.ability_block_reason(over, "net_them") == "No netter without a net.", "the net is still in hand")
	netter.spent = ["cast_the_net"]
	b.mech.net_them(over)
	_check(netter.spent.is_empty(), "a new net for the netter")
	var bows: Array = [Vector2i(9, 5), Vector2i(9, 4)].map(func(c): return gob.call("goblin_archer", c))
	for u in bows:
		u.data.set_gear("right_hand", "goblin_bow")
		u.data.set_gear("usable", "arrow_quiver")
	over.cell = Vector2i(9, 6)
	merc.armor_lost = 999
	_check(b.mech.shooters_at(over, merc).size() == 2 and b.ability_targets(over, "loose").has(merc) and b.ai.loose_pick(over) != null, "two bows on one man: loose! (%d, %s, %s)" % [b.mech.shooters_at(over, merc).size(), b.ability_targets(over, "loose").size(), b.ai.loose_pick(over)])
	over.cell = Vector2i(10, 7)
	over.data.hp = 30
	b.mech.crack_the_whip(over)
	_check(pole.whipped_turns == 2 and over.whipped_turns == 0, "the whip cracks over those near, not over itself")
	for u in bows + [over]:
		b.units.erase(u)
	# The king: his throne, the head he asks for and what it pays.
	var king: BattleUnit = gob.call("goblin_king", Vector2i(9, 6))
	king.throned = true
	_check(b.role_defenses(king, false).has(["throne_of_shields", 20]) and b.role_defenses(pole, false).has(["throne_of_shields", 10]) and king.stance() == "throne_of_shields", "a throne of shields: +20, and +10 beside it")
	king.clear_stances()
	_check(b.role_defenses(pole, false).is_empty(), "... until his next turn")
	b.mech.bring_me_its_head(king, archer)
	_check(b.mech.scent_hits(pole, archer, false).has(["bring_me_its_head", 15]), "his head: +15")
	pole.gift_ap = 0
	b.mech.goblin_kill(archer, pole)
	_check(pole.gift_ap == 4, "... and 4 AP to whoever brings it")
	# The snare that holds.
	b.grid.set_snare(Vector2i(4, 5), GameData.TEAM_ENEMY)
	b.mech.deep_snares[Vector2i(4, 5)] = true
	_check(b.grid.snares.size() == 1, "a snarer's snare lies there")
	for kit_id in GameData.KITS:
		if GameData.kin_of(kit_id) == "goblins":
			for id in GameData.KITS[kit_id].get("actions", []):
				_check(b.action_desc(pole, id).length() > 60, "the tooltip says what %s does" % id)


func _under(b: Battle, u: BattleUnit) -> BattleUnit:
	b.mech.burrow(u)
	return u


# ------------------------------------------------------------------ the fog of war (step 34a)

## Step 34a: each fighter's sight and where it comes from, what a fighter and the company's side see (trees and rocks
## in the way, the tiles next to them always), enemies shown or hidden, a shot only at what the shooter sees, a striker
## seen until the end of their next turn, the Alt reach and the names in the log for the known only, no fog with --no-fog.
func _test_fog() -> void:
	var b := _make_battle([Vector2i(6, 5)])
	b.fog = true
	var us := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(3, 5))
	var d := us.data
	d.traits = []
	d.set_gear("head", "")
	d.background_id = "watchman"
	_check(d.sight() == GameData.SIGHT_BASE and GameData.SIGHT_BASE == 7 and d.sight_parts().is_empty(), "everyone sees 7 tiles (%d)" % d.sight())
	d.set_gear("head", "closed_helmet")
	_check(d.sight() == 5 and d.sight_parts().size() == 1, "a closed helmet takes 2 away (%d)" % d.sight())
	d.set_gear("head", "great_helm")
	_check(d.sight() == 6, "a great helm (Masterwork, a better visor) 1 (%d)" % d.sight())
	d.set_gear("head", "kettle_hat")
	_check(d.sight() == 7, "an open helmet nothing")
	d.traits = ["keen_eyed"]
	_check(d.sight() == 8, "Keen-eyed adds 1")
	d.traits = ["shortsighted"]
	d.set_gear("head", "closed_helmet")
	_check(d.sight() == 3, "Shortsighted takes 2 (with a closed helmet, 3)")
	d.background_id = "cliff_lookout"
	d.traits = []
	d.set_gear("head", "")
	_check(d.sight() == 9, "a cliff lookout sees 2 farther")
	d.background_id = "watchman"
	_check(GameData.helm_sight("closed_helmet") == -2 and GameData.helm_sight("great_helm") == -1 and GameData.helm_sight("helmet") == 0,
		"what each helmet costs the sight")
	_check(GameData.item_details("closed_helmet").contains("sees 2 tiles less far") and GameData.item_summary("closed_helmet").contains("-2 sight"),
		"a closed helmet's summary and details say so")
	var tip := BattleHUD.sight_tip(d)
	_check(tip.contains("Sight 7") and tip.contains("7 for everyone") and tip.contains("Sight:"), "the sight's tooltip: the number, where it comes from, what it is")

	# What they see: within 7, the rock at (6, 5) in the way, the tiles next to them always.
	_check(b.sees(us, Vector2i(3, 12)) and not b.sees(us, Vector2i(3, 13)), "they see 7 tiles away, not 8")
	_check(not b.sees(us, Vector2i(8, 5)) and b.sees(us, Vector2i(5, 5)), "a rock hides what is behind it")
	b.grid.blocked[Vector2i(3, 4)] = true
	b.grid.obstacles[Vector2i(3, 4)] = "tree"
	_check(not b.sees(us, Vector2i(3, 2)), "a tree hides what is behind it")
	d.traits = ["forest_born"]
	_check(b.sees(us, Vector2i(3, 2)) and not b.sees(us, Vector2i(8, 5)), "the Forest-born see through trees, not rocks")
	d.traits = []
	_check(b.sees(us, Vector2i(4, 6)) and b.sees(us, Vector2i(3, 4)), "the tiles next to them always")
	var view := b.view_of(us)
	_check(view.has(Vector2i(3, 12)) and not view.has(Vector2i(8, 5)) and b.view_of(us) == view, "their view, kept until they move")

	# The side's sight: enemies in it shown, the rest hidden (the turn order's ?, the board, the log, the Alt reach).
	var near := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(3, 9))
	var far := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(3, 14))
	var behind := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(8, 5))
	b.refresh_fog()
	_check(b.shown(near) and not b.shown(far) and not b.shown(behind) and b.shown(us), "within sight shown; too far or behind a rock hidden")
	_check(near.visible and not far.visible and not behind.visible, "the hidden are not drawn")
	_check(b.grid.veiled(Vector2i(3, 14)) and not b.grid.veiled(Vector2i(3, 9)), "the tiles out of sight are under the veil")
	_check(b.shown_unit_at(Vector2i(3, 14)) == null and b.shown_unit_at(Vector2i(3, 9)) == near, "the hidden: nobody there, as the player sees it")
	_check(b._name_bb(far).contains("someone unseen") and b._name_bb(far).contains(BattleHUD.UNSEEN_MARK) and b._name_bb(near).contains(near.data.display_name),
		"in the log the hidden have no name")
	_check(b.tile_tip(Vector2i(3, 14), GameData.TEAM_PLAYER).contains("Out of sight"), "a tile under the veil says so")
	_check(b.side_sees(GameData.TEAM_ENEMY, us) == b.enemy_seen_cells.has(us.cell), "step 34c: the enemy sees by its own fighters' sight")
	var mate := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(3, 13))
	b.refresh_fog()
	_check(b.shown(far), "what an ally sees, the side sees")
	mate.data.hp = 0
	b.units.erase(mate)
	b.refresh_fog()
	_check(not b.shown(far), "and no longer when they are gone")

	# A striker is seen until the end of their next turn (struck in their own turn).
	b.current = far
	b.reveal(far)
	_check(b.shown(far) and far.visible, "an enemy who strikes is seen")
	b._end_reveal(far)
	_check(b.shown(far), "still seen through their next turn")
	b._end_reveal(far)
	b.current = null
	b.refresh_fog()
	_check(not b.shown(far), "and hidden again after it")

	# A shot needs the shooter's own sight.
	var archer := _add_unit(b, "archer", GameData.TEAM_PLAYER, Vector2i(20, 2))
	archer.data.traits = []
	archer.data.background_id = "watchman"
	archer.data.set_gear("head", "")
	var mark := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(20, 8))
	_check(b.reaches(archer, mark.cell, archer.cell), "a bow reaches 6 tiles with its archer seeing them")
	archer.data.set_gear("head", "closed_helmet")
	_check(not b.reaches(archer, mark.cell, archer.cell), "in a closed helmet (sight 5) the archer cannot shoot 6 tiles away")
	b.fog = false
	_check(b.reaches(archer, mark.cell, archer.cell) and b.shown(far), "without the fog (--no-fog), as before")
	b.fog = true
	archer.data.set_gear("head", "")
	_check(not b.enemy_reach_cells(GameData.TEAM_PLAYER).is_empty(), "Alt shows the reach of the enemies in sight")
	for e in [near, mark]:
		b.units.erase(e)
	b.refresh_fog()
	var reach := b.enemy_reach_cells(GameData.TEAM_PLAYER)
	_check(reach.is_empty() and not b.shown(far) and not b.shown(behind), "and not of the hidden (%d tiles)" % reach.size())
	# Step 34b: each side's own sight, and Spotted! (a step bringing new enemies into it).
	b.refresh_fog()
	var seen_by_us := b.sighted_by(GameData.TEAM_PLAYER)
	_check(not seen_by_us.has(far) and not seen_by_us.has(behind), "spotted: the company's side's sight leaves out the hidden")
	var seen_by_them := b.sighted_by(GameData.TEAM_ENEMY)
	_check(seen_by_them.all(func(o): return o.team == GameData.TEAM_PLAYER) and b.enemy_seen_cells.has(far.cell),
		"spotted: the enemy's side has a sight of its own, from its fighters' tiles")
	var before := b.sighted_by(GameData.TEAM_PLAYER)
	_check(not b._spot(us, before), "spotted: nothing new in sight, no stop")
	_place_at(b, far, Vector2i(3, 11))
	b.refresh_fog()
	_check(b._spot(us, before), "spotted: an enemy come into sight stops the move")
	_test_fog_ai()


## Step 34c: the AI by the same rule: it knows only the enemies its side sees (or saw striking) and those it senses, it
## remembers where it last saw them and goes there (else toward their side), a lair's garrison holds its ground at first.
func _test_fog_ai() -> void:
	var b := _make_battle([Vector2i(10, 12)])
	b.fog = true
	var us := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(8, 5))
	var raider := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(18, 5))
	b.refresh_fog()
	_check(not b.known_enemies(raider).has(us) and not b.side_sees(GameData.TEAM_ENEMY, us), "ai: an enemy 10 tiles off does not know the company is there")
	var cells := b.search_cells(raider)
	_check(not cells.is_empty() and cells.all(func(c): return c.x == BattleGrid.front_column(Battle.MAP_W, true)),
		"ai: knowing nobody, it heads for the company's side (its front column)")
	_place_at(b, raider, Vector2i(14, 5))
	b.refresh_fog()
	_check(b.known_enemies(raider).has(us) and b.last_seen.get(us) == us.cell, "ai: in sight, known, and remembered where")
	_place_at(b, raider, Vector2i(18, 5))
	_place_at(b, us, Vector2i(8, 2))
	b.refresh_fog()
	_check(not b.known_enemies(raider).has(us) and b.search_cells(raider) == [Vector2i(8, 5)], "ai: out of sight again, it goes where it last saw them")
	b.revealed[us] = "next"
	b.refresh_fog()
	_check(b.known_enemies(raider).has(us), "ai: a company fighter who strikes is seen by the enemy too")
	b.revealed.clear()
	# The beasts' senses.
	var wolf := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(11, 5))
	_check(b.sense_of(wolf) == "smell" and b.sense_of(raider) == "", "ai: wolves smell, raiders do not")
	_place_at(b, us, Vector2i(9, 5))
	_place_at(b, wolf, Vector2i(11, 6))
	b.grid.blocked[Vector2i(10, 6)] = true
	b.grid.obstacles[Vector2i(10, 6)] = "rock"
	b.grid.blocked[Vector2i(10, 5)] = true
	b.refresh_fog()
	_check(b.senses(wolf, us) and b.known_enemies(wolf).has(us), "ai: a wolf smells the company within 3 tiles, rocks or not")
	_place_at(b, wolf, Vector2i(14, 9))
	_check(not b.senses(wolf, us), "ai: and not farther")
	var spider := _add_unit(b, "giant_spider", GameData.TEAM_ENEMY, Vector2i(11, 7))
	_check(b.sense_of(spider) == "tremor", "ai: spiders feel")
	b.round_number = 5
	_check(not b.senses(spider, us), "ai: a spider does not feel someone standing still")
	b._moved_at[us] = 5
	_check(b.senses(spider, us), "ai: it feels them move, within 4 tiles")
	# A lair's garrison.
	b.garrison = true
	b.round_number = 1
	b.units.erase(wolf)
	b.units.erase(spider)
	_place_at(b, us, Vector2i(2, 14))
	b.refresh_fog()
	_check(b.sighted_by(GameData.TEAM_ENEMY).is_empty() and b.garrison_holding(raider), "ai: a lair's garrison holds its ground, nobody seen")
	b.round_number = Battle.GARRISON_HOLD_ROUNDS + 1
	_check(not b.garrison_holding(raider), "ai: and leaves it after the first rounds")
	b._garrison_roused = false
	b.round_number = 1
	b.reveal(us)
	_check(not b.garrison_holding(raider), "ai: or when a blow is struck")
	# Step 34d: the night (the owner: only the undead see in the dark).
	_check(GameData.light_sight(23) == -3 and GameData.light_sight(3) == -3 and GameData.light_sight(5) == -1 and GameData.light_sight(19) == -1
		and GameData.light_sight(12) == 0 and GameData.light_sight(7) == 0, "night: 3 less at night, 1 at dawn and dusk, none by day")
	_check(GameData.light_kind(22) == "night" and GameData.light_kind(6) == "dawn" and GameData.light_kind(20) == "dusk" and GameData.light_kind(13) == "day",
		"night: the light's names")
	us.data.traits = []
	us.data.set_gear("head", "")
	us.data.background_id = "watchman"
	b.battle_hour = 23
	_check(b.sight_of(us) == 4, "night: a fighter who sees 7 by day sees 4 at night (%d)" % b.sight_of(us))
	var ghoul := _add_unit(b, "draugr", GameData.TEAM_ENEMY, Vector2i(20, 14))
	_check(ghoul.data.has_trait("undead") and b.sight_of(ghoul) == ghoul.data.sight(), "night: the undead see in the dark")
	us.data.set_gear("head", "closed_helmet")
	us.data.traits = ["shortsighted"]
	_check(b.sight_of(us) == GameData.SIGHT_MIN, "night: never below 2")
	_check(BattleHUD.sight_tip(us.data, -3).contains("the dark -3") and BattleHUD.sight_tip(ghoul.data, -3).contains("see in the dark"),
		"night: the sight's tooltip says what the dark takes")
	b.battle_hour = 12
	_check(b.sight_of(ghoul) == ghoul.data.sight(), "night: by day, as their Sight")


# ------------------------------------------------------------------ lying low (step 36a)

## Step 36a (docs/hiding_and_surprise.md): from how near somebody lying low is seen, by their Load, the ground, who they are and the
## dark; seen by each fighter for themselves (a shot too); the beasts' noses; the cover; what the AI does with it, and its search.
func _test_lying_low() -> void:
	var b := _make_battle([Vector2i(8, 4), Vector2i(17, 4)])
	b.fog = true
	b.ai = BattleAI.new(b)
	Combatant.battle_place = []
	Combatant.battle_faction = ""
	var us := _add_unit(b, "archer", GameData.TEAM_PLAYER, Vector2i(8, 5))
	us.data.traits = []
	us.data.background_id = "watchman"
	var d := {}
	for load in [0, 21, 22, 35, 36, 60]:
		us.data.test_load = load
		d[load] = b.hide_distance(us)
	_check(d == {0: 2, 21: 2, 22: 3, 35: 3, 36: 5, 60: 5}, "low: seen from 2, 3 or 5 tiles by the Load (%s)" % [d])
	b.grid.terrain[us.cell] = "road"
	_check(b.hide_distance(us) == 6, "low: a tile farther on a road")
	b.grid.terrain[us.cell] = "grass"
	us.data.test_load = 25
	us.data.traits = ["woods_wise"]
	_check(b.hide_distance(us) == 3, "low: the Woods-wise as anybody outside a forest")
	Combatant.battle_place = ["temperate", "forest"]
	_check(b.hide_distance(us) == 2 and b.hide_text(us) == "medium Load 3, Woods-wise -1", "low: a tile less in one (%s)" % b.hide_text(us))
	us.data.background_id = "thief"
	_check(b.hide_distance(us) == 2, "low: one tile in all for who they are")
	us.data.traits = []
	Combatant.battle_place = []
	_check(b.hide_distance(us) == 2, "low: a Thief anywhere")
	b.battle_hour = 23
	_check(b.hide_distance(us) == 1, "low: a tile less at night")
	us.data.test_load = 10
	_check(b.hide_distance(us) == 1, "low: never under 1")
	Combatant.battle_faction = "undead"
	us.data.background_id = "watchman"
	_check(b.hide_distance(us) == 2, "low: the undead see in the dark")
	Combatant.battle_faction = ""
	b.battle_hour = 12

	# The cover.
	_check(b.can_hide_here(us) and not b.grid.cover_beside(Vector2i(8, 6)), "low: right beside a rock, not two tiles from it")
	for pair in [["tree", true], ["hut", true], ["crates", true], ["fence", false]]:
		b.grid.obstacles[Vector2i(8, 4)] = pair[0]
		_check(b.can_hide_here(us) == pair[1], "low: beside a %s: %s" % pair)
	b.grid.obstacles[Vector2i(8, 4)] = "rock"
	b.fog = false
	_check(not b.can_hide_here(us) and not b.actions_of(us).has("lie_low"), "low: not without the fog")
	b.fog = true
	var wolf := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(8, 3))
	_check(not b.can_hide_here(wolf), "low: beasts do not")
	b.units.erase(wolf)

	# Each sees for themselves.
	var near := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(8, 7))
	var bow := _add_unit(b, "raider_archer", GameData.TEAM_ENEMY, Vector2i(8, 10))
	for u in [near, bow]:
		u.data.traits = []
		u.data.set_gear("head", "")
	b.refresh_fog()
	_check(b.hide_block_reason(us).contains("too near"), "low: not under the eyes of an enemy 2 tiles off")
	us.low = true
	b.refresh_fog()
	_check(b.side_sees(GameData.TEAM_ENEMY, us) and b.sees_unit(near, us) and not b.sees_unit(bow, us), "low: found by the one near, not by the one far")
	_check(not b.reaches(bow, us.cell, bow.cell) and b.reaches(bow, us.cell, Vector2i(6, 5)), "low: no shot at what the archer does not see; from 2 tiles, yes")
	_place_at(b, near, Vector2i(8, 9))
	b.refresh_fog()
	_check(not b.side_sees(GameData.TEAM_ENEMY, us) and not b.sighted_by(GameData.TEAM_ENEMY).has(us) and b.enemy_seen_cells.has(us.cell),
		"low: 4 tiles off nobody sees them, though the tile is in sight")
	_check(b.known_enemies(near).is_empty() and b.search_cells(near) == [us.cell], "low: the AI does not know them, but looks where it last saw them")
	b.last_seen.clear()
	_check(b.search_cells(near) != [us.cell], "low: and nowhere of its own accord")
	_place_at(b, wolf, Vector2i(8, 8))
	b.units.append(wolf)
	b.refresh_fog()
	_check(b.known_enemies(wolf).has(us) and not b.side_sees(GameData.TEAM_ENEMY, us), "low: a wolf smells them within 3 tiles all the same")
	b.units.erase(wolf)
	var tiles := b.watch_cells(us)
	_check(tiles.has(Vector2i(8, 7)) and tiles.has(Vector2i(6, 5)) and not tiles.has(Vector2i(8, 8)) and not tiles.has(Vector2i(8, 3)),
		"low: the tiles they are seen from (none behind the rock)")

	# The AI.
	b.units.erase(near)
	_place_at(b, bow, Vector2i(17, 5))
	b.refresh_fog()
	_check(b.known_enemies(bow).is_empty() and b.ai.waits_in_hiding(bow), "low: an archer who sees nobody, beside cover, lies in wait")
	var knife := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(18, 4))
	knife.data.test_load = 5
	b.refresh_fog()
	_check(b.can_hide_here(knife) and not b.ai.waits_in_hiding(knife), "low: a light melee fighter walks on with the others (step 36f)")
	b.ambush = BattleAmbush.new(b)
	_check(b.ai.waits_in_hiding(knife), "low: but in an ambush")
	b.ambush = null
	b.units.erase(knife)
	bow.low_rounds = BattleAI.LIE_LOW_ROUNDS
	_check(not b.ai.waits_in_hiding(bow), "low: three rounds at most")
	bow.low_rounds = 0
	var heavy := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(17, 3))
	heavy.data.test_load = 40
	_check(not b.ai.waits_in_hiding(heavy), "low: a heavy fighter walks on")
	b.garrison = true
	b.round_number = 1
	b.refresh_fog()
	_check(b.garrison_holding(heavy) and b.ai.waits_in_hiding(heavy), "low: but a lair's garrison holds its ground lying low, heavy or not")
	b.garrison = false
	heavy.data.traits = ["undead"]
	heavy.data.test_load = 0
	_check(not b.ai.waits_in_hiding(heavy), "low: the undead never")
	b.units.erase(heavy)

	# The search never gives up: with the whole of that side in sight and nobody there, the cover nobody has stood beside.
	b.last_seen.clear()
	_place_at(b, bow, Vector2i(2, 5))
	for x in Battle.MAP_W:
		for y in Battle.MAP_H:
			b.enemy_seen_cells[Vector2i(x, y)] = true
	b._combed[GameData.TEAM_ENEMY].clear()
	var covers := b.search_cells(bow)
	_check(not covers.is_empty() and covers.all(func(c): return b.grid.cover_beside(c)), "low: the AI looks beside every cover (%d tiles)" % covers.size())
	for c in covers:
		b._combed[GameData.TEAM_ENEMY][c] = b.round_number
	var more := b.search_cells(bow)
	_check(not more.is_empty() and more.all(func(c): return not covers.has(c)), "low: then beside the others")
	us.data.test_load = -1
	_test_first_blow()


## Step 36b: a blow from hiding: who is surprised and who is not, what it adds to the chance and the damage, no parry, the bigger of it and
## Quick reflexes whole and the other for half, the tooltips' line, a shooter of the AI who waits rather than walk out.
func _test_first_blow() -> void:
	var b := _make_battle([Vector2i(8, 4), Vector2i(17, 4)])
	b.fog = true
	b.ai = BattleAI.new(b)
	b.round_number = 2
	Combatant.battle_place = []
	Combatant.battle_faction = ""
	var us := _add_unit(b, "archer", GameData.TEAM_PLAYER, Vector2i(8, 5))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(8, 9))
	for u in [us, foe]:
		u.data.traits = []
		u.data.skills = []
		u.data.background_id = "watchman"
		u.data.set_gear("head", "")
	us.data.test_load = 10
	us.data.ranged_skill = 60  # away from the 95% the odds stop at
	b.refresh_fog()
	var odds := b.hit_chance(us, foe, us.cell)
	var mult := b.damage_mult(us, foe)
	_check(not b.from_hiding(us, foe) and b.surprise_line(us, foe) == "", "first blow: standing in sight, no surprise")
	us.low = true
	b.refresh_fog()
	_check(b.from_hiding(us, foe), "first blow: lying low, unseen, a surprise")
	_check(b.hit_chance(us, foe, us.cell) == odds + GameData.SURPRISE_HIT and GameData.SURPRISE_HIT == 15, "first blow: +15%% to hit (%d, was %d)" % [b.hit_chance(us, foe, us.cell), odds])
	_check(is_equal_approx(b.damage_mult(us, foe), mult + 0.5) and GameData.SURPRISE_DAMAGE == 0.5, "first blow: half as much damage again")
	_check(b.role_hits(us, foe, us.cell, true).has(["from_hiding", 15]) and GameData.skill_name("from_hiding") == "from hiding", "first blow: named among the parts of the odds")
	_check(b.hit_chance(us, foe, Vector2i(9, 5)) == b.hit_chance(us, foe, Vector2i(9, 5), Battle.NO_CELL, true), "first blow: not after a step")
	# A rush out of hiding, for a blow by hand.
	b.walk_steps = 2
	_check(not b.from_hiding(us, foe), "first blow: no shot after a walk, however short")
	us.data.set_gear("right_hand", "sword")
	_check(b.from_hiding(us, foe) and b.surprise_line(us, foe) != "", "first blow: a sword after a rush of 2 tiles, yes")
	b.walk_steps = GameData.RUSH_FROM_HIDING + 1
	_check(not b.from_hiding(us, foe), "first blow: not after %d" % b.walk_steps)
	b.walk_steps = -1
	us.low = false
	us.rush = 2
	b.refresh_fog()
	_check(b.from_hiding(us, foe), "first blow: on the way, 2 tiles out, still")
	b.walk_steps = 2
	_check(not b.from_hiding(us, foe), "first blow: the tiles add up")
	b.walk_steps = -1
	b._break_cover(us)
	_check(us.from_hiding and us.rush == -1 and b.from_hiding(us, foe), "first blow: the rush goes into the blow")
	us.rush = GameData.RUSH_FROM_HIDING + 1
	b._break_cover(us)
	_check(not us.from_hiding, "first blow: too long a walk, none")
	us.data.set_gear("right_hand", "bow")
	us.low = true
	b.refresh_fog()
	_check(b.surprise_line(us, foe).contains("+15% to hit, 50% more damage, no parry") and b.surprise_line(us, foe).contains("to keep their nerve"),
		"first blow: the tooltip's line (%s)" % b.surprise_line(us, foe))
	_check(b._attack_tooltip(us, foe).contains("(from hiding: +15%)") and b._attack_tooltip(us, foe).contains("From hiding:") and not b.walking_there, "first blow: in the attack's tooltip")
	b.walking_there = true
	_check(not b.from_hiding(us, foe) and b.surprise_line(us, foe) == "", "first blow: nor in the odds of a walk")
	b.walking_there = false

	# No parry (The whole blade parries arrows too).
	foe.data.set_gear("right_hand", "sword")
	foe.data.skills = ["whole_blade"]
	_check(foe.data.act_mod("parry", "arrows") > 0, "first blow: a sword that parries arrows")
	var open_odds := b.hit_chance(us, foe, us.cell)
	foe.parrying = true
	_check(b.parry_bonus(foe) > 0 and b.hit_chance(us, foe, us.cell) == open_odds, "first blow: no parry")
	us.low = false
	b.refresh_fog()
	_check(b.hit_chance(us, foe, us.cell) == open_odds - 15 - b.parry_bonus(foe), "first blow: seen, the parry counts again (%d, from hiding %d, a parry %d)" % [b.hit_chance(us, foe, us.cell), open_odds, b.parry_bonus(foe)])
	foe.parrying = false
	foe.data.skills = []

	# With Quick reflexes: the bigger whole, the other for half.
	us.data.skills = ["quick_reflexes"]
	b.turn_queue = [foe]
	_check(b.yet_to_act(foe) and is_equal_approx(b.damage_mult(us, foe), 1.0 + GameData.FIRST_STRIKE), "first blow: Quick reflexes alone, whole")
	us.low = true
	b.refresh_fog()
	_check(is_equal_approx(b.damage_mult(us, foe), 1.0 + 0.5 + GameData.FIRST_STRIKE / 2.0), "first blow: with it, for half")
	b.turn_queue = []
	us.data.skills = []

	# One blow, whoever strikes it: the mark goes with it out of hiding.
	b._break_cover(us)
	b.refresh_fog()
	_check(not us.low and us.from_hiding and b.from_hiding(us, foe), "first blow: striking, still a surprise")
	us.from_hiding = false
	b._break_cover(us)
	_check(not us.from_hiding, "first blow: from the open, none")

	# Seen by one of theirs, or smelled: no surprise.
	us.low = true
	var scout := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(7, 6))
	b.refresh_fog()
	_check(not b.from_hiding(us, foe), "first blow: one of theirs near enough sees them, nobody is surprised")
	b.units.erase(scout)
	var wolf := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(8, 8))
	b.refresh_fog()
	_check(b.from_hiding(us, foe) and not b.from_hiding(us, wolf), "first blow: a wolf that smells them is not surprised, the raider is")
	b._break_cover(us)
	_check(b.from_hiding(us, foe) and not b.from_hiding(us, wolf), "first blow: nor while they strike")
	us.from_hiding = false
	b.units.erase(wolf)

	# The AI: a shooter with nobody in reach goes to cover on its way, where nobody it knows would see it; one in reach, or with no
	# turns of waiting left, does not.
	b.units.erase(foe)
	b.revealed.clear()
	var bow := _add_unit(b, "raider_archer", GameData.TEAM_ENEMY, Vector2i(18, 7))
	bow.data.traits = []
	bow.ap = bow.data.max_ap
	b.refresh_fog()
	var den: Vector2i = b.ai.cover_pick(bow)
	_check(b.grid.cover_beside(den) and BattleGrid.manhattan(den, us.cell) > b.hide_distance(bow, den), "first blow: the AI's archer finds cover on its way (%s)" % den)
	bow.low_rounds = BattleAI.LIE_LOW_ROUNDS
	_check(b.ai.cover_pick(bow) == Battle.NO_CELL, "first blow: not once it has waited its turns")
	bow.low_rounds = 0
	bow.data.traits = ["undead"]
	_check(b.ai.cover_pick(bow) == Battle.NO_CELL, "first blow: never the undead")
	b.units.erase(bow)
	us.data.test_load = -1


# ------------------------------------------------------------------ the Load (step 35a)

## Step 35a (docs/armor_by_weight.md): the Load is the weight of the armor in the five slots; the armor branches work by
## it, in bands with soft edges, each band widened by the fighter's Room (strength only widens it); a skill with a number
## gives its share, one with none works as a chance; the edge's wear and the screens go by it too.
func _test_load() -> void:
	var m := Combatant.create("swordsman", _rng, false)
	for slot in GameData.LOAD_SLOTS:
		m.set_gear(slot, "")
	m.traits = []
	m.endurance = 100
	_check(m.armor_load() == 0 and m.load_band() == "light", "load: nothing worn weighs nothing")
	for pair in [["chest", "plate_armor"], ["head", "closed_helmet"], ["legs", "plate_greaves"], ["feet", "sabatons"], ["hands", "plate_gauntlets"]]:
		m.set_gear(pair[0], pair[1])
	m.set_gear("right_hand", "greatsword")
	_check(m.armor_load() == 24 + 6 + 12 + 6 + 4 and m.load_band() == "heavy", "load: all five armor slots count, the weapon not (%d)" % m.armor_load())
	# The Room: (Endurance - 100) / 5 within ±5.
	var rooms := []
	for e in [80, 84, 100, 120, 140, 200]:
		m.endurance = e
		rooms.append(m.load_room())
	_check(rooms == [-4, -3, 0, 4, 5, 5], "load: the Room by Endurance (%s)" % [rooms])
	m.endurance = 100
	_check(m.band_span("light") == Vector2i(-1000, 21) and m.band_span("medium") == Vector2i(22, 35) and m.band_span("heavy") == Vector2i(36, 100000),
		"load: the plain bands at Endurance 100")
	m.endurance = 120
	_check(m.band_span("light").y == 25 and m.band_span("medium") == Vector2i(18, 39) and m.band_span("heavy").x == 32, "load: Endurance 120 widens each band by 4")
	m.endurance = 100
	# The soft edges.
	_check(is_equal_approx(Combatant.fade(25, Vector2i(-1000, 25)), 1.0) and is_equal_approx(Combatant.fade(27, Vector2i(-1000, 25)), 0.8)
		and is_equal_approx(Combatant.fade(35, Vector2i(-1000, 25)), 0.0) and is_equal_approx(Combatant.fade(39, Vector2i(43, 100000)), 0.6),
		"load: full in the band, fading over 10 outside it")
	# Growing stronger never takes a tree away.
	var never_less := true
	for load in range(0, 70, 3):
		m.test_load = load
		m.endurance = 60
		var before := {}
		for band in GameData.LOAD_BANDS:
			before[band] = m.band_strength(band)
		for e in range(60, 160, 5):
			m.endurance = e
			for band in GameData.LOAD_BANDS:
				never_less = never_less and m.band_strength(band) >= before[band] - 0.0001
				before[band] = m.band_strength(band)
	_check(never_less, "load: as Endurance grows, no band's strength ever falls, at any Load")
	m.endurance = 100
	# A skill with a number gives its share; At home in anything lends the Medium strength.
	m.skills = ["dodge"]
	m.test_load = 23
	_check(m.skill_mod("defense") == 6 and is_equal_approx(m.skill_strength("dodge"), 0.8), "load: Slip aside at Load 23 gives 6 of its 8 Defense")
	m.test_load = 27
	_check(m.skill_mod("defense") == 3, "load: 3 at Load 27")
	m.test_load = 31
	_check(m.skill_mod("defense") == 0 and not m.knows("dodge"), "load: nothing at Load 31")
	m.skills = ["dodge", "at_home_in_anything"]
	_check(m.skill_mod("defense") == 8 and m.knows("dodge"), "load: At home in anything, full at a medium Load, lends the Light skills its strength")
	m.skills = ["iron_hide"]
	m.test_load = 32
	_check(is_equal_approx(m.iron_hide_share(), 1.0 + 0.15 * 0.6), "load: Iron hide at 60% gives 9% more points")
	m.skills = ["light_step"]
	m.test_load = 10
	_check(m.skill_mod("free_steps") == 1, "light step: one tile more each turn for free (step 35b)")
	m.test_load = 26
	_check(m.step_fatigue() == roundi(GameData.STEP_FATIGUE * 0.5), "load: Light step at half strength takes half the step's fatigue off")
	m.test_load = 52
	_check(m.step_fatigue() == GameData.STEP_FATIGUE, "load: none at a heavy Load")
	m.skills = ["broad_back"]
	_check(m.fatigue_penalty() == m.gear_fatigue() - 12, "load: Broad back in full at Load 52")
	m.test_load = 31
	_check(m.fatigue_penalty() == m.gear_fatigue() - 6, "load: half of it at Load 31 (half strength)")
	# A skill with no number works as a chance.
	var b := _make_battle()
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	u.data.endurance = 100
	u.data.skills = ["thin_air"]
	u.data.test_load = 21
	var always := true
	for i in 20:
		always = always and b.armor_skill_fires(u, "thin_air")
	_check(always, "load: a yes-or-no skill always works at full strength (no roll)")
	u.data.test_load = 28
	var fired := 0
	for i in 1000:
		if b.armor_skill_fires(u, "thin_air"):
			fired += 1
	_check(fired > 230 and fired < 370, "load: at 30% strength it works about 3 times in 10 (%d of 1000)" % fired)
	u.data.test_load = 40
	_check(not b.armor_skill_fires(u, "thin_air"), "load: never at no strength")
	u.data.skills = ["rooted"]
	u.data.test_load = 31
	_check(not b.immovable(u), "load: Rooted at half strength: a preview does not count it")
	var held := 0
	for i in 400:
		if b.immovable(u, true):
			held += 1
	_check(held > 140 and held < 260, "load: a real push stops about half the time (%d of 400)" % held)
	u.data.test_load = -1
	# The screens.
	m.test_load = -1
	m.skills = []
	_check(BattleHUD.load_value(m) == "52, heavy" and BattleHUD.load_tip(m).contains("Load 52") and BattleHUD.load_tip(m).contains("chest 24")
		and BattleHUD.load_tip(m).contains("Room of +0") and BattleHUD.load_tip(m).contains("Load:"), "load: the value and its tooltip (%s)" % BattleHUD.load_value(m))
	_check(GameData.item_details("plate_greaves").contains("Adds 12 to the Load") and not GameData.item_details("sword").contains("Load"),
		"load: an armor piece says what it adds to the Load")
	_check(GameData.branch_hint("light_armor").contains("light Load") and Glossary.term_name("load") == "Load", "load: the branches and the glossary say it")
	# Step 35b, Rhythm (the Light tree's tier 2): every miss on them adds a beat (+3 to both Defenses, up to 5), a hit ends it.
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	u.data.skills = []
	u.data.test_load = 10
	b._keep_rhythm(u, false)
	_check(u.rhythm == 0, "rhythm: no beats without the skill, even at a light Load")
	u.data.skills = ["rhythm"]
	var plain_hit := b.hit_chance(foe, u, foe.cell)
	for i in 7:
		b._keep_rhythm(u, false)
	_check(u.rhythm == GameData.RHYTHM_MOST and u.rhythm_defense() == 15 and u.role_defenses(false).has(["rhythm", 15]) and u.role_defenses(true).has(["rhythm", 15]),
		"rhythm: misses add beats, up to 5: +15 to both Defenses")
	_check(b.hit_chance(foe, u, foe.cell) == plain_hit - 15, "rhythm: the striker's chance falls by it (%d against %d)" % [b.hit_chance(foe, u, foe.cell), plain_hit])
	u.data.test_load = 26
	_check(u.rhythm_defense() == 8, "rhythm: at half the Light band, half of it (%d)" % u.rhythm_defense())
	b._keep_rhythm(u, true)
	_check(u.rhythm == 0 and u.rhythm_defense() == 0 and b.hit_chance(foe, u, foe.cell) == plain_hit, "rhythm: an attack that lands ends it")
	u.data.test_load = 52
	b._keep_rhythm(u, false)
	_check(u.rhythm == 0, "rhythm: no beats at a heavy Load")
	u.data.test_load = -1
	_check(GameData.skill_name("rhythm") == "Rhythm" and Glossary.term_name("rhythm") == "Rhythm" and GameData.skill_branch("rhythm") == "light_armor"
		and GameData.SKILLS["rhythm"]["tier"] == 2 and not GameData.SKILLS.has("not_yet_touched"), "rhythm: a Light skill of tier 2, in Not yet touched's place")
	var old := m.to_dict()
	old["skills"] = ["not_yet_touched"]
	old["skill_pool"] = ["not_yet_touched", "dodge"]
	var back := Combatant.from_dict(old)
	_check(back.skills.has("rhythm") and not back.skills.has("not_yet_touched") and back.skill_pool.has("rhythm") and not back.skill_pool.has("not_yet_touched"),
		"rhythm: a save that knew Not yet touched knows Rhythm (%s)" % [back.skills])
	u.data.skills = []
	# Step 35b, the trees buffed: A step aside's opening, Quick reflexes' first strike, Swings freely's aim.
	u.data.test_load = 10
	foe.data.skills = ["step_aside"]
	foe.data.test_load = 10
	u.rhythm = 0
	var base_hit := b.hit_chance(foe, u, foe.cell)
	b._leave_opening(foe, u)
	_check(b.opening_on(foe, u) == GameData.STEP_ASIDE_OPENING and b.hit_chance(foe, u, foe.cell) == base_hit + GameData.STEP_ASIDE_OPENING,
		"a step aside: a miss leaves the striker open, +10 to hit them (%d against %d)" % [b.hit_chance(foe, u, foe.cell), base_hit])
	b.round_number += 2
	_check(b.opening_on(foe, u) == 0, "... gone after the next round")
	b.round_number -= 2
	foe.openings.clear()
	foe.data.skills = []
	u.data.skills = ["quick_reflexes"]
	var was_current := b.current
	b.current = u
	b.turn_queue.clear()
	b.turn_queue.append(foe)
	var mult := b.damage_mult(u, foe)
	b.turn_queue.clear()
	_check(is_equal_approx(mult, 1.0 + GameData.FIRST_STRIKE) and is_equal_approx(b.damage_mult(u, foe), 1.0),
		"quick reflexes: +10%% damage on a foe who has not acted yet this round, none after (%f)" % mult)
	b.current = was_current
	u.data.skills = ["swings_freely"]
	u.data.test_load = 28
	_check(u.data.skill_mod("hit") == 5, "swings freely: +5 to hit at a medium Load")
	u.data.skills = []
	foe.data.test_load = -1
# ------------------------------------------------------------------ line of sight

## Step 41d: the bog: pools nobody stands in but everybody sees over, mud that costs a second tile's AP (not to who flies), dry ground to begin on,
## and as many ways across as on any field.
func _test_bog() -> void:
	for climate in ["temperate", "snow"]:
		for size in [Vector2i(Battle.MAP_W, Battle.MAP_H), Vector2i(38, 26)]:
			for seed_value in 6:
				var tag := "bog %s %s %d" % [climate, size, seed_value]
				var rng := RandomNumberGenerator.new()
				rng.seed = 900 + seed_value
				var g := BattleGrid.new()
				g.generate(rng, size.x, size.y, "bog", climate)
				var pools: Array = g.obstacles.keys().filter(func(c): return g.obstacles[c] == "pool")
				_check(not pools.is_empty() and g.obstacles.size() > pools.size() and not g.mud.is_empty(), "%s: pools, trees and mud" % tag)
				_check(pools.all(func(c): return not g.is_walkable(c) and not g.can_stand(c, true) and not g.solid(c) and g.terrain[c] == "water"), "%s: nobody stands in a pool" % tag)
				var clear := BattleGrid.deploy_columns(size.x)
				_check(g.mud.keys().all(func(c): return g.is_walkable(c) and not clear.has(c.x)) and pools.all(func(c): return not clear.has(c.x)), "%s: the lines begin on dry ground" % tag)
				_check(g.mud.size() <= size.x * size.y * BattleGrid.MUD_SHARE + 1 and g._all_connected() and g.lanes_across(BattleGrid.min_lanes(size.y)) >= BattleGrid.min_lanes(size.y), "%s: ways across" % tag)
				g.free()
	var b := _make_battle()
	var walker := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(3, 5))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(8, 5))
	for c in [Vector2i(4, 5), Vector2i(4, 4)]:
		b.grid.mud[c] = true
	b.grid.blocked[Vector2i(6, 5)] = true
	b.grid.obstacles[Vector2i(6, 5)] = "pool"
	walker.free_steps = 0
	walker.ap = 3
	_check(not b.can_pay_step(walker, Vector2i(4, 5)) and b.can_pay_step(walker, Vector2i(3, 4)), "a step into mud costs a second tile")
	walker.ap = 9
	_check(b.path_steps(walker, [Vector2i(4, 5), Vector2i(5, 5)]) == 3, "one muddy tile in two: three tiles' AP")
	var reach := b.move_flood(walker, 3)
	for c in reach:
		_check(b.path_steps(walker, BattleGrid.path_to(reach, c)) == int(reach[c]["dist"]), "the way to %s costs what it says" % c)
	b._pay_step(walker, Vector2i(4, 5))
	_check(walker.ap == 9 - 2 * b.step_ap(walker), "and is paid so")
	_check(b.mech.slow_cells(foe).has(Vector2i(4, 5)), "it holds both sides")
	_check(b.grid.clear_line(walker.cell, foe.cell) and not reach.has(Vector2i(6, 5)), "over the pool everybody sees and shoots, and nobody walks")
	foe.cell = Vector2i(5, 5)
	walker.cell = Vector2i(4, 5)
	_check(not b.against_wall(walker, foe), "water at his back is no wall")
	b.grid.obstacles[Vector2i(6, 5)] = "rock"
	_check(b.against_wall(walker, foe), "... a rock is")
	_check(b.tile_tip(Vector2i(4, 4), GameData.TEAM_PLAYER).contains("Mud"), "the mud says what it does")


func _test_line_of_sight() -> void:
	var b := _make_battle()
	var g := b.grid
	_check(g.line_cells(Vector2i(0, 0), Vector2i(4, 0)) == [Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)], "a straight line goes through the tiles in between")
	_check(g.line_cells(Vector2i(0, 0), Vector2i(2, 2)) == [Vector2i(1, 1)], "a diagonal goes through the middle tile")
	_check(g.line_cells(Vector2i(0, 0), Vector2i(1, 1)).is_empty(), "grazing a corner does not count")
	var symmetric := true
	for i in 60:
		var a := Vector2i(_rng.randi_range(0, 11), _rng.randi_range(0, 7))
		var c := Vector2i(_rng.randi_range(0, 11), _rng.randi_range(0, 7))
		if _sorted(g.line_cells(a, c)) != _sorted(g.line_cells(c, a)):
			symmetric = false
	_check(symmetric, "line of sight is the same both ways")

	var archer := _add_unit(b, "archer", GameData.TEAM_PLAYER, Vector2i(2, 3))
	var target := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(5, 3))
	target.data.set_gear("left_hand", "")  # raiders may carry one: these chances are without it
	_check(b.reaches(archer, target.cell, archer.cell), "a bow reaches a target 3 tiles away with a clear path")
	var base := b.hit_chance(archer, target, archer.cell)
	_check(base == 70 - 10 + 0, "base bow chance (no extra distance or cover): %d" % base)
	# Step 33e: a closed helmet costs the shot 10, a great helm (Masterwork, a better visor) 5; an open one nothing.
	var worn_head := archer.data.gear("head")
	archer.data.set_gear("head", "closed_helmet")
	_check(b.hit_chance(archer, target, archer.cell) == base - 10, "a closed helmet costs the shot 10")
	archer.data.set_gear("head", "great_helm")
	_check(b.hit_chance(archer, target, archer.cell) == base - 5, "a great helm costs it 5")
	archer.data.set_gear("head", "kettle_hat")
	_check(b.hit_chance(archer, target, archer.cell) == base, "an open helmet costs nothing")
	archer.data.set_gear("head", worn_head)
	var blocker := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(3, 3))
	_check(b.reaches(archer, target.cell, archer.cell), "people in the way do not block the arrow")
	_check(b.hit_chance(archer, target, archer.cell) == base - GameData.COVER_PENALTY, "people in the way take off 10%")
	b.units.erase(blocker)
	b.grid.blocked[Vector2i(4, 3)] = true
	_check(not b.reaches(archer, target.cell, archer.cell), "a rock in the way blocks the arrow")
	_check(not b.can_attack(archer, target, archer.cell), "no line of sight, no attack")
	var spear := _add_unit(b, "spearman", GameData.TEAM_PLAYER, Vector2i(6, 1))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(6, 3))
	spear.data.set_gear("right_hand", "spear")
	_check(not b.reaches(spear, foe.cell, spear.cell) and b.reaches(spear, Vector2i(6, 2), spear.cell), "a one-handed spear reaches 1 tile")
	spear.data.set_gear("left_hand", "")
	spear.data.set_gear("right_hand", "war_spear")
	_check(b.reaches(spear, foe.cell, spear.cell), "a two-handed spear reaches 2 tiles over a free tile")
	b.grid.blocked[Vector2i(6, 2)] = true
	_check(not b.reaches(spear, foe.cell, spear.cell), "a spear does not go through a rock")
	for id in GameData.WEAPONS:  # the owner, 2026-12-24: one-handed spears 1 tile, two-handed ones 2
		var w: Dictionary = GameData.WEAPONS[id]
		if str(w.get("family", "")) == "spear":
			_check(int(w["max_range"]) == (2 if bool(w.get("two_handed", false)) else 1), "%s: 2 tiles only in two hands" % id)
			_check(int(w["ap"]) == (5 if bool(w.get("two_handed", false)) else 4), "%s: a one-handed thrust costs 4 AP" % id)
			_check(bool(w.get("two_handed", false)) or not str(w.get("desc", "")).contains("2 tiles"), "%s does not say it reaches 2" % id)


# ------------------------------------------------------------------ zone of control

func _test_zone_of_control() -> void:
	var b := _make_battle()
	var merc := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(5, 3))
	var axe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(6, 3))
	var bow := _add_unit(b, "raider_archer", GameData.TEAM_ENEMY, Vector2i(5, 4))
	_check(b.zoc_threats(merc, merc.cell) == [axe], "only the adjacent melee enemy threatens (a bow does not)")
	var risk := b.path_risk(merc, [Vector2i(4, 3), Vector2i(3, 3)])
	var chance: int = b.hit_chance(axe, merc, axe.cell)
	_check(risk["threats"].size() == 1 and risk["threats"][0][0] == axe and risk["threats"][0][1] == chance, "the preview shows who attacks and the chance")
	_check(risk["risky"] == [Vector2i(4, 3)], "only the first step is risky")
	_check(absf(risk["p_pass"] - (1.0 - chance / 100.0)) < 0.0001, "chance to get through = 1 - hit chance")
	axe.set_morale(GameData.Morale.FLEEING)
	_check(b.zoc_threats(merc, merc.cell).is_empty(), "whoever flees has no zone of control")
	axe.set_morale(GameData.Morale.STEADY)
	b.units.erase(bow)

	# A path that goes around: from (2,2) to (4,2) there is a shortcut next to the enemy at (3,3).
	var b2 := _make_battle()
	var walker := _add_unit(b2, "swordsman", GameData.TEAM_PLAYER, Vector2i(2, 2))
	_add_unit(b2, "raider", GameData.TEAM_ENEMY, Vector2i(3, 3))
	var danger := b2.zoc_cells(walker)
	var plain := b2.grid.flood(walker.cell, 4, b2.occupied_cells(walker))
	var safe := b2.grid.flood(walker.cell, 4, b2.occupied_cells(walker), danger)
	_check(plain[Vector2i(4, 2)]["dist"] == 2, "without going around, the path has 2 steps")
	_check(safe[Vector2i(4, 2)]["risk"] == 0 and safe[Vector2i(4, 2)]["dist"] == 4, "going around, 4 steps with no free attack")
	var path := BattleGrid.path_to(safe, Vector2i(4, 2))
	_check(path.size() == 4 and path[-1] == Vector2i(4, 2) and b2.path_risk(walker, path)["threats"].is_empty(), "the path that goes around does not cross a zone of control")
	var short := b2.grid.flood(walker.cell, 2, b2.occupied_cells(walker), danger)
	_check(short[Vector2i(4, 2)]["risk"] == 1 and short[Vector2i(4, 2)]["dist"] == 2, "without AP to go around, the shortcut has risk 1")
	var ok_path := true
	for c in safe:
		var p := BattleGrid.path_to(safe, c)
		if p.size() != int(safe[c]["dist"]):
			ok_path = false
		for i in p.size():
			var prev: Vector2i = walker.cell if i == 0 else p[i - 1]
			if BattleGrid.manhattan(prev, p[i]) != 1:
				ok_path = false
	_check(ok_path, "every path that goes around moves tile by tile")


# ------------------------------------------------------------------ morale

func _test_morale() -> void:
	var b := _make_battle()
	var merc := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(2, 2))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(8, 5))
	_check(b.morale_chance(merc, 30) == 70, "morale: Resolve 40 + 30 = 70%")
	foe.cell = Vector2i(3, 2)
	_check(b.morale_chance(merc, 30) == 65, "adjacent enemy: -5")
	var friend := _add_unit(b, "spearman", GameData.TEAM_PLAYER, Vector2i(2, 3))
	# Now it is 2 against 1: +5 for the advantage and +5 for the adjacent ally.
	_check(b.morale_chance(merc, 30) == 75, "an adjacent ally and outnumbering help: %d" % b.morale_chance(merc, 30))
	_check(b.morale_chance(foe, 30) == 70 - 5 - 5, "the outnumbered side has worse morale")

	var base_attack := b.hit_chance(merc, foe, merc.cell)
	merc.set_morale(GameData.Morale.SHAKEN)
	_check(b.hit_chance(merc, foe, merc.cell) == base_attack - 10, "shaken hits 10% less often")
	merc.set_morale(GameData.Morale.STEADY)
	foe.set_morale(GameData.Morale.FLEEING)
	_check(b.hit_chance(merc, foe, merc.cell) == base_attack + 20, "whoever flees is 20% easier to hit")
	_check(b.fighting_count(GameData.TEAM_ENEMY) == 0 and b.is_over(), "all enemies fleeing ends the fight")
	_check(not b.can_attack(foe, merc, foe.cell), "whoever flees does not attack")
	foe.set_morale(GameData.Morale.STEADY)
	friend.cell = Vector2i(3, 3)  # next to the enemy: helps surround it
	_check(b.surround_bonus(merc, foe) == 10, "an ally next to the target gives the surround bonus")
	friend.set_morale(GameData.Morale.FLEEING)
	_check(b.surround_bonus(merc, foe) == 0 and b.fighting_count(GameData.TEAM_PLAYER) == 1, "a fleeing ally does not help or count as fighting")
	_check(b.flee_edge_x(GameData.TEAM_PLAYER) == 0 and b.flee_edge_x(GameData.TEAM_ENEMY) == Battle.MAP_W - 1, "each side flees through its own edge")


# ------------------------------------------------------------------ injuries

func _test_injuries() -> void:
	var m := Combatant.create("swordsman", _rng, false)
	var attack := m.melee_skill
	m.add_injury("wounded_arm", "melee_skill", -10, 3.0)
	_check(m.melee_skill == attack - 10 and m.has_injury("wounded_arm"), "a wounded arm takes 10 off Attack")
	_check(m.tick_injuries(2.0).is_empty() and m.melee_skill == attack - 10, "not healed yet")
	var healed := m.tick_injuries(1.5)
	_check(healed == ["Wounded arm"] and m.melee_skill == attack and m.injuries.is_empty(), "healed and Attack came back")

	var full := m.max_hp
	m.hp = full
	m.add_injury("broken_ribs", "max_hp", -8, 1.0)
	_check(m.max_hp == full - 8 and m.hp == full - 8, "broken ribs: max health drops and health follows")
	m.tick_injuries(1.0)
	_check(m.max_hp == full and m.hp == full - 8, "when healed, max health comes back (health heals over time)")

	m.add_injury("x", "display_name", -5, 2.0)
	_check(m.injuries.is_empty(), "an injury to a stat that is not allowed is ignored")

	var ids := {}
	for i in GameData.INJURIES.size():
		ids[m.add_random_injury(_rng)] = true
	_check(ids.size() == GameData.INJURIES.size(), "random injuries do not repeat while there are others")

	var d := m.to_dict()
	var loaded := Combatant.from_dict(JSON.parse_string(JSON.stringify(d)))
	_check(loaded != null and loaded.injuries.size() == m.injuries.size() and loaded.melee_skill == m.melee_skill, "injuries survive a save round trip")
	_check(loaded.resolve == m.resolve, "Resolve survives a save round trip")
	loaded.tick_injuries(99.0)
	m.tick_injuries(99.0)
	_check(loaded.to_dict() == m.to_dict(), "loaded and original heal the same way")

	var old := m.to_dict()
	old.erase("resolve")
	old.erase("injuries")
	var migrated := Combatant.from_dict(old)
	_check(migrated.resolve == GameData.kit_stat_mid("swordsman", "resolve"), "an old save without Resolve uses the class's")
	var bad := m.to_dict()
	bad["injuries"] = [{"id": "wounded_arm", "stat": "hire_price", "amount": -10, "days_left": 3}, "junk"]
	_check(Combatant.from_dict(bad).injuries.is_empty(), "an invalid injury in the save is dropped")


# ------------------------------------------------------------------ shields and two-handed weapons

func _test_shields() -> void:
	# Equip: shield only with a one-handed weapon; a two-handed weapon sends the shield to the stash.
	Game.debug_seed = 31
	Game.new_campaign()
	var m: Combatant = Game.company[0]
	m.traits = []  # the shield's numbers alone (no Lucky or Cautious)
	for slot in ["right_hand", "chest", "head", "left_hand"]:  # the old swordsman's gear, whatever the dice gave
		m.set_gear(slot, str(GameData.KITS["swordsman"][slot]))
	_check(m.gear("left_hand") == "wooden_shield", "the swordsman starts with a shield")
	_check(m.defense(false) == m.melee_defense + 10 and m.defense(true) == m.ranged_defense + 10, "wooden shield: +10 to both defenses")
	Game.stash.clear()
	Game.stash.append("greatsword")
	_check(Game.equip_from_stash(m, 0), "wield the greatsword")
	_check(m.gear("right_hand") == "greatsword" and not m.has_shield() and Game.stash.has("wooden_shield") and Game.stash.has("sword"),
		"a two-handed weapon sends the shield to the stash")
	_check(not m.can_equip("wooden_shield") and not Game.equip_from_stash(m, Game.stash.find("wooden_shield")) and Game.stash.has("wooden_shield"),
		"no free hand for the shield")
	_check(m.equip_block_reason("wooden_shield") != "" and m.equip_block_reason("chainmail") == "", "the reason shows up only for the shield")
	_check(Game.equip_from_stash(m, Game.stash.find("sword")) and Game.equip_from_stash(m, Game.stash.find("wooden_shield")) and m.gear("left_hand") == "wooden_shield",
		"back to the sword, the shield comes back")
	_check(Game.unequip_to_stash(m, "left_hand") and not m.has_shield() and Game.stash.has("wooden_shield"), "remove the shield")
	_check(GameData.item_summary("wooden_shield").begins_with("round shield (Common), defense +10") and GameData.item_summary("greatsword").contains("two-handed, fatigue 14;"),
		"summary of the shield and of the two-handed weapon")

	# In battle: shield, shield wall and the war axe that splits shields.
	var b := _make_battle()
	var guard := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(4, 3))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(5, 3))
	foe.data.set_gear("left_hand", "")
	foe.data.set_gear("right_hand", "axe")
	var with_shield := b.hit_chance(foe, guard, foe.cell)
	guard.data.set_gear("left_hand", "")
	var no_shield := b.hit_chance(foe, guard, foe.cell)
	_check(no_shield - with_shield == 10, "a shield takes 10%% off the enemy's hit chance (%d vs %d)" % [with_shield, no_shield])
	_check(not b.abilities_for(guard).any(func(a): return a["id"] == "shield_wall"), "no shield, no wall")
	guard.data.set_gear("left_hand", "wooden_shield")
	_check(b.abilities_for(guard).any(func(a): return a["id"] == "shield_wall") and b.can_use_ability(guard, "shield_wall"), "with a shield, can raise the wall")
	guard.set_shield_wall(true)
	_check(b.hit_chance(foe, guard, foe.cell) == with_shield - GameData.SHIELD_WALL_BONUS, "shield wall: 15% more")
	_check(not b.can_use_ability(guard, "shield_wall"), "the wall does not go up twice")
	foe.data.set_gear("right_hand", "war_axe")
	var cracked := b.hit_chance(foe, guard, foe.cell)
	guard.data.set_gear("left_hand", "")
	guard.set_shield_wall(false)
	_check(cracked == b.hit_chance(foe, guard, foe.cell), "war axe: shield and wall do not count")
	guard.data.set_gear("left_hand", "wooden_shield")
	guard.ap = 3
	_check(not b.can_use_ability(guard, "shield_wall"), "no AP, no wall")
	guard.data.skills.append("quick_wall")
	_check(b.shield_wall_ap(guard) == GameData.SHIELD_WALL_AP - 2 and b.can_use_ability(guard, "shield_wall"), "quick to the wall: cheaper")
	guard.data.skills.append("shieldbearer")
	_check(guard.data.shield_defense(false) == 15 and guard.data.shield_defense(true) == 15, "shieldbearer: the shield defends 50% more")
	guard.set_shield_wall(true)
	guard.set_morale(GameData.Morale.FLEEING)
	_check(not guard.shield_wall and not b.can_use_ability(guard, "shield_wall"), "whoever flees drops the wall")

	# A shield takes nothing off Initiative since step 19b, only off the fatigue pool; AP of two-handed weapons.
	var c := Combatant.create("swordsman", _rng, false)
	var initiative := c.current_initiative()
	var pool := c.max_fatigue()
	c.unequip("left_hand")
	_check(c.current_initiative() == initiative, "the wooden shield takes nothing off Initiative (step 19b)")
	_check(c.max_fatigue() == mini(pool + 6, maxi(GameData.MIN_FATIGUE_POOL, c.endurance - c.fatigue_penalty())),
		"the wooden shield's fatigue (6) comes back to the pool")
	c.set_gear("right_hand", "war_axe")
	c.skills.append("brute_force")
	_check(c.attack_ap() == int(GameData.WEAPONS["war_axe"]["ap"]), "brute force makes nothing cheaper since step 18f")


# ------------------------------------------------------------------ skills

## The skill tree's bonuses in battle: they count only with the right weapon, armor or shield.
func _test_skill_tree_in_battle() -> void:
	var b := _make_battle()
	var hero := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(4, 3))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(5, 3))
	foe.data.set_gear("left_hand", "")
	foe.data.set_gear("chest", "")
	foe.data.set_gear("head", "")
	hero.data.set_gear("right_hand", "sword")

	# Hit: True edge only with a sword in hand.
	var base := b.hit_chance(hero, foe, hero.cell)
	hero.data.skills.append("true_edge")
	_check(b.hit_chance(hero, foe, hero.cell) == base + 5, "true edge: +5 to hit with a sword")
	hero.data.set_gear("right_hand", "axe")
	var axe_base := b.hit_chance(hero, foe, hero.cell)
	hero.data.skills.erase("true_edge")
	_check(b.hit_chance(hero, foe, hero.cell) == axe_base, "true edge does nothing with an axe")
	hero.data.set_gear("right_hand", "sword")

	# Quick blade (AP) with a sword.
	hero.data.skills.append("flurry")
	_check(hero.data.attack_ap() == 3, "flurry: a sword attack costs 3 AP")
	hero.data.set_gear("right_hand", "spear")
	_check(hero.data.attack_ap() == int(GameData.WEAPONS["spear"]["ap"]), "sword skills do nothing with a spear")
	hero.data.set_gear("right_hand", "dagger")
	hero.data.skills.append("quick_stab")
	_check(hero.data.attack_ap() == GameData.MIN_ATTACK_AP, "quick stab: a dagger attack costs 2 AP, never less")
	hero.data.skills = []
	hero.data.set_gear("right_hand", "sword")

	# Damage: Deep bite (axes), on the plain blow only (on a foe with no armor, step 20a-1: the blow lands whole).
	for slot in ["chest", "head", "legs", "feet"]:
		foe.data.set_gear(slot, "")
	hero.data.set_gear("right_hand", "axe")
	var hit := b.damage_range(hero, foe)
	hero.data.skills.append("cleave")
	_check(b.damage_range(hero, foe) == hit + Vector2i(3, 3), "deep bite: +3 damage with the chop")
	_check(b.damage_range(hero, foe, "hook_shield") == hit, "deep bite does nothing for a Hook shield")
	hero.data.skills = []
	foe.data.set_gear("chest", "")

	# Hew: the target's shield counts half against an axe.
	hero.data.set_gear("right_hand", "axe")
	foe.data.set_gear("left_hand", "wooden_shield")
	var shielded := b.hit_chance(hero, foe, hero.cell)
	hero.data.skills.append("hew")
	_check(b.hit_chance(hero, foe, hero.cell) == shielded + 5, "hew: a wooden shield takes 5% off instead of 10%")
	hero.data.skills = []
	foe.data.set_gear("left_hand", "")

	# Flanker: only when another ally is already next to the target.
	hero.data.set_gear("right_hand", "sword")
	hero.data.skills.append("flanker")
	var alone := b.hit_chance(hero, foe, hero.cell)
	var mate := _add_unit(b, "spearman", GameData.TEAM_PLAYER, Vector2i(5, 2))
	_check(b.hit_chance(hero, foe, hero.cell) == alone + 10 + 10, "flanker: +10 on top of the surround bonus")
	b.units.erase(mate)
	hero.data.skills = []

	# Shield brother: allies next to them get +5 Defense (melee only), with a shield in hand.
	var brother := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(4, 2))
	brother.data.set_gear("left_hand", "wooden_shield")
	foe.data.set_gear("right_hand", "axe")
	var guarded := b.hit_chance(foe, hero, foe.cell)
	brother.data.skills.append("shield_brother")
	_check(b.hit_chance(foe, hero, foe.cell) == guarded - 5, "shield brother: an ally next to them is 5% harder to hit")
	brother.data.set_gear("left_hand", "")
	_check(b.hit_chance(foe, hero, foe.cell) == guarded, "shield brother needs a shield")
	b.units.erase(brother)

	# Steady wall: Shield Wall gives 10 more.
	hero.data.set_gear("left_hand", "wooden_shield")
	hero.set_shield_wall(true)
	var wall := b.hit_chance(foe, hero, foe.cell)
	hero.data.skills.append("steady_wall")
	_check(b.hit_chance(foe, hero, foe.cell) == wall - 10 and b.shield_wall_bonus(hero) == GameData.SHIELD_WALL_BONUS + 10, "steady wall: +10 to the wall")
	hero.set_shield_wall(false)
	hero.data.skills = []

	# Sprinter: 1 free tile each turn. Light step: tiles with no fatigue, only in light armor (step 18f).
	hero.data.skills.append("sprinter")
	_check(b.turn_free_steps(hero) == 1, "sprinter: 1 free tile")
	hero.data.skills = []
	var hero_endurance := hero.data.endurance
	hero.data.endurance = 100  # step 35a: Room 0, the plain edges
	hero.data.set_gear("chest", "leather_armor")
	hero.data.test_load = 6
	hero.data.skills.append("light_step")
	_check(b.step_fatigue(hero) == 0 and b.turn_free_steps(hero) == 1, "light step: no fatigue for a tile in leather, and one free tile (35b)")
	hero.data.set_gear("chest", "chainmail")
	hero.data.test_load = 36  # step 35a: a mail kit past the Light skills' fade
	_check(b.step_fatigue(hero) == GameData.STEP_FATIGUE, "light step does nothing in a mail kit (Load 36)")
	hero.data.skills = []

	# Unyielding: Resolve for morale checks in heavy armor.
	hero.data.skills.append("unyielding")
	hero.data.set_gear("chest", "plate_armor")
	hero.data.test_load = 52  # a plate kit
	_check(hero.data.current_resolve() == hero.data.resolve + 10, "unyielding: +10 Resolve in plate")
	hero.data.set_gear("chest", "chainmail")
	hero.data.test_load = 26  # a mail kit, short of the Heavy skills' fade
	_check(hero.data.current_resolve() == hero.data.resolve, "... not in chainmail, medium armor since 20a-3")
	hero.data.skills.append("at_home_in_anything")
	_check(hero.data.current_resolve() == hero.data.resolve + 10, "at home in anything: in medium armor the heavy skills work too")
	hero.data.skills.erase("at_home_in_anything")
	hero.data.set_gear("chest", "")
	hero.data.test_load = 0
	_check(hero.data.current_resolve() == hero.data.resolve, "unyielding does nothing without heavy armor")
	hero.data.skills = []
	hero.data.test_load = -1
	hero.data.endurance = hero_endurance

	# Keep at bay: free attacks with a spear.
	hero.data.set_gear("right_hand", "spear")
	var free_base := b.hit_chance(hero, foe, hero.cell, Battle.NO_CELL, true)
	var normal := b.hit_chance(hero, foe, hero.cell)
	hero.data.skills.append("keep_at_bay")
	_check(b.hit_chance(hero, foe, hero.cell, Battle.NO_CELL, true) == free_base + 15, "keep at bay: free attacks +15 with a spear")
	_check(b.hit_chance(hero, foe, hero.cell) == normal, "keep at bay: normal attacks unchanged")
	hero.data.skills = []


func _test_skills() -> void:
	var m := Combatant.create("archer", _rng, false)
	_check(m.skill_points == 0 and not m.can_learn_skill("sturdy"), "level 1: no skill points")
	m.gain_xp(100, _rng)
	_check(m.level == 2 and m.skill_points == 1, "each level gives 1 skill point")
	_check(not m.can_learn_skill("sentinel"), "a level 4 skill stays locked at level 2")
	var hp := m.max_hp
	_check(m.learn_skill("sturdy") and m.max_hp == hp + 10 and m.hp == hp + 10 and m.skill_points == 0, "sturdy: +10 health")
	_check(not m.learn_skill("quick_learner"), "no points, no learning")
	_check(not m.missing_skills().has("sturdy") and m.missing_skills().size() == GameData.SKILLS.keys().filter(func(id): return m.branch_open(GameData.skill_branch(id))).size() - 1, "a learned skill leaves the list")
	var fearless := Combatant.create("spearman", _rng, false)
	fearless.level = 4
	fearless.skill_points = 2
	var resolve := fearless.resolve
	_check(fearless.learn_skill("fearless") and fearless.resolve == resolve + 10, "fearless: +10 Resolve, without Quick learner first (step 12d)")

	var a := Combatant.create("archer", _rng, false, "elf")  # elf: without the human bonus
	a.traits = []  # no Bright or Dimwitted either
	a.skills.append("quick_learner")
	a.gain_xp(50, _rng)
	_check(a.xp == 60, "quick learner: 20% more XP")
	var human_apprentice := Combatant.create("archer", _rng, false)
	human_apprentice.traits = ["versatile"]  # half of humans have it: this one does, and nothing else
	human_apprentice.skills.append("quick_learner")
	human_apprentice.gain_xp(50, _rng)
	_check(human_apprentice.xp == 65, "human quick learner: 20% + 10% (Versatile) more XP")
	var heavy := Combatant.create("swordsman", _rng, false)
	heavy.traits = []  # no Quick or Slow
	heavy.skills.append("broad_back")
	heavy.endurance = 100  # step 35a: Room 0
	heavy.test_load = 52  # a plate kit
	heavy.set_gear("chest", "plate_armor")  # (chainmail is medium since 20a-3)
	_check(heavy.fatigue_penalty() == heavy.gear_fatigue() - 12, "broad back: plate (24) takes only 12 off the fatigue pool")
	heavy.skills = ["second_skin"]
	heavy.test_load = 30  # a mail kit
	heavy.set_gear("chest", "chainmail")
	var helm_fatigue := int(GameData.item(heavy.gear("head")).get("fatigue", 0))
	_check(heavy.fatigue_penalty() == heavy.gear_fatigue() - int((12 + helm_fatigue) / 3.0), "second skin: chainmail (12) and the helmet take a third less (20a-3, 35b)")
	heavy.skills = ["broad_back"]
	heavy.set_gear("chest", "plate_armor")
	heavy.set_gear("chest", "leather_armor")
	heavy.test_load = 6
	_check(heavy.fatigue_penalty() == heavy.gear_fatigue(), "broad back does nothing in light armor")
	heavy.test_load = -1

	# Save: skills survive the round trip; old saves get points for levels already gained.
	m.skill_points = 1
	var loaded := Combatant.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	_check(loaded.skills == ["sturdy"] and loaded.skill_points == 1 and loaded.max_hp == m.max_hp, "skills survive a save round trip")
	var old := m.to_dict()
	old.erase("skills")
	old.erase("skill_points")
	old["level"] = 4
	var migrated := Combatant.from_dict(old)
	_check(migrated.skill_points == 3 and migrated.skills.is_empty(), "old save: 1 point per level already gained")
	var bad := m.to_dict()
	bad["skills"] = ["sturdy", "sturdy", "fly", 3]
	_check(Combatant.from_dict(bad).skills == ["sturdy"], "repeated or unknown skills are dropped")
	var two := m.to_dict()
	two["equipment"]["right_hand"] = "greatsword"
	two["equipment"]["left_hand"] = "wooden_shield"
	_check(Combatant.from_dict(two).gear("left_hand") == "", "a save with a shield and a two-handed weapon loses the shield")
	var two_old := m.to_dict()  # the same in a version 17 save, with the four old fields
	two_old.erase("equipment")
	two_old["weapon_id"] = "greatsword"
	two_old["body_id"] = m.gear("chest")
	two_old["head_id"] = m.gear("head")
	two_old["shield_id"] = "wooden_shield"
	_check(Combatant.from_dict(two_old).gear("left_hand") == "", "an old save with a shield and a two-handed weapon loses the shield")
	var sw := Combatant.create("swordsman", _rng, false)
	sw.set_gear("left_hand", "")
	var battle_init := sw.current_initiative()
	var sd := sw.to_dict()  # a version 3 save: the old fields, and no shield yet
	sd.erase("equipment")
	sd["weapon_id"] = sw.gear("right_hand")
	sd["body_id"] = sw.gear("chest")
	sd["head_id"] = sw.gear("head")
	var upgraded := Combatant.from_dict(sd)
	# The old Initiative had the shield's weight (4) taken off; it gets it back, and since step 19b nothing takes it off.
	_check(upgraded.gear("left_hand") == "wooden_shield" and upgraded.current_initiative() == battle_init + 4,
		"old save: the swordsman gets the shield and the shield's old weight back on Initiative")

	# In battle.
	var b := _make_battle()
	var archer := _add_unit(b, "archer", GameData.TEAM_PLAYER, Vector2i(0, 3))
	var target := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(5, 3))
	target.data.set_gear("left_hand", "")
	_add_unit(b, "spearman", GameData.TEAM_PLAYER, Vector2i(2, 3))
	var base := b.hit_chance(archer, target, archer.cell)
	_check(b.distance_penalty(archer, 5) == 10 and b.cover_count(archer, target, archer.cell, target.cell) == 1, "distance 5 and one ally in the way")
	archer.data.skills.append("arcing_shot")
	_check(b.hit_chance(archer, target, archer.cell) == base + GameData.COVER_PENALTY, "arcing shot: whoever is in the way does not get in the way")
	archer.data.skills.append("eagle_eye")
	_check(b.hit_chance(archer, target, archer.cell) == base + GameData.COVER_PENALTY + 5, "eagle eye: half the loss from distance")
	_check(archer.data.max_range() == 7 and b.in_range(archer, Vector2i(7, 3), archer.cell), "eagle eye: the bow reaches 1 tile farther")

	var runner := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(6, 5))
	var watcher := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(6, 6))
	var normal := b.hit_chance(watcher, runner, watcher.cell)
	_check(b.hit_chance(watcher, runner, watcher.cell, Battle.NO_CELL, true) == normal, "free attack without skills: same chance")
	runner.data.skills.append("fleet_footed")
	_check(b.hit_chance(watcher, runner, watcher.cell, Battle.NO_CELL, true) == normal - GameData.FREE_ATTACK_DODGE, "fleet-footed: free attacks hit less often")
	_check(b.hit_chance(watcher, runner, watcher.cell) == normal, "fleet-footed does not apply to a regular attack")
	var risk := b.path_risk(runner, [Vector2i(7, 5)])
	_check(risk["threats"][0][1] == normal - GameData.FREE_ATTACK_DODGE, "the path preview uses the free attack skills")

	watcher.data.skills.append("executioner")
	for slot in ["chest", "head", "legs", "feet"]:  # no armor: the bonus must show past the rounding
		runner.data.set_gear(slot, "")
	var full_dmg := b.damage_range(watcher, runner)
	runner.data.hp = int(runner.data.max_hp / 2.0) - 1
	var low_dmg := b.damage_range(watcher, runner)
	_check(low_dmg.y > full_dmg.y and is_equal_approx(b.damage_mult(watcher, runner), 1.0 + GameData.EXECUTIONER_BONUS), "executioner: more damage against someone badly hurt (%s -> %s, mult %.2f, hp %d/%d)" % [full_dmg, low_dmg, b.damage_mult(watcher, runner), runner.data.hp, runner.data.max_hp])

	runner.data.skills.append("fearless")
	runner.set_morale(GameData.Morale.SHAKEN)
	b.morale_check(runner, -500)
	_check(runner.morale == GameData.Morale.SHAKEN, "fearless never flees")

	# War cry (step 18e: at the enemy): only with the skill, an enemy with a nerve nearby, and once per battle.
	var leader := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(9, 1))
	_check(b.ability_block_reason(leader, "war_cry") != "" and not leader.data.action_ids().has("war_cry"), "no skill, no cry")
	leader.data.skills.append("war_cry")
	_check(leader.data.action_ids().has("war_cry") and not b.can_use_ability(leader, "war_cry"), "with the skill, but no enemy nearby")
	var scared := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(9, 3))
	_check(b.can_use_ability(leader, "war_cry") and b.war_cry_targets(leader) == [scared], "an enemy 2 tiles away: can cry out")
	scared.morale = GameData.Morale.FLEEING
	_check(not b.can_use_ability(leader, "war_cry"), "not at one who already flees")
	scared.morale = GameData.Morale.STEADY
	scared.cell = Vector2i(9, 5)
	_check(not b.can_use_ability(leader, "war_cry"), "at 4 tiles the cry does not reach")
	scared.cell = Vector2i(9, 3)
	leader.spent.append("war_cry")
	_check(not b.can_use_ability(leader, "war_cry"), "only one cry per battle")


# ------------------------------------------------------------------ result on the map

# ------------------------------------------------------------------ races

func _test_races() -> void:
	# Sheet: title, list price and gear.
	var dwarf := Combatant.create("swordsman", _rng, false, "dwarf")
	var human := Combatant.create("swordsman", _rng, false)
	dwarf.sex = "male"
	human.sex = "male"
	_check(dwarf.full_title() == "Dwarf Swordsman" and human.full_title() == "Swordsman", "title with the race (human: only the class)")
	dwarf.sex = "female"
	human.sex = "female"
	_check(dwarf.full_title() == "Dwarf Swordswoman" and human.full_title() == "Swordswoman", "a woman's title: %s, %s" % [dwarf.full_title(), human.full_title()])
	Loc.set_language("pt_BR", false)
	_check(dwarf.full_title() == "Espadachim Anã", "a woman's title in Portuguese: %s" % dwarf.full_title())
	Loc.set_language("en", false)
	dwarf.sex = "male"
	human.sex = "male"
	# Men and women among recruits and orcs; the undead and beasts are all drawn as men for now.
	var women := {"human": 0, "orc": 0, "skeleton": 0}
	var dice := RandomNumberGenerator.new()  # its own dice, so the tests after this one roll as before
	dice.seed = 5
	for i in 200:
		women["human"] += int(Combatant.create("spearman", dice, false).is_female())
		women["orc"] += int(Combatant.create("orc_warrior", dice, true).is_female())
		women["skeleton"] += int(Combatant.create("skeleton", dice, true).is_female())
	_check(women["human"] > 70 and women["human"] < 130 and women["orc"] > 50 and women["orc"] < 110 and women["skeleton"] == 0,
		"share of women (about 100, 80 and 0 in 200): %s" % women)
	_check(Combatant.base_price("border_veteran", "human") == 150 and Combatant.base_price("border_veteran", "centaur") == 255,
		"the list price is multiplied by the race")
	_check(Combatant.create("spearman", _rng, false, "race_that_does_not_exist").race_id == "human", "an unknown race becomes human")
	human.equip("chainmail")
	dwarf.equip("chainmail")
	human.equip("helmet")
	dwarf.equip("helmet")
	# Race traits are a chance now (step 12b): these two get theirs, and nothing else.
	human.traits = ["versatile"]
	dwarf.traits = ["thick_skin"]
	_check(dwarf.total_armor() == human.total_armor() + 24, "thick skin: a dwarf has 24 armor points more")
	_check(human.xp_with_bonus(100) == 110 and dwarf.xp_with_bonus(100) == 100, "versatile: a human gains 10% more XP")

	# Winged: the class's chainmail becomes leather (to fly); in heavy armor they do not fly.
	var bird := Combatant.create("swordsman", _rng, false, "winged")
	_check(bird.gear("chest") == "leather_armor" and bird.can_fly(), "a winged swordsman comes in leather and flies")
	bird.equip("chainmail")
	_check(not bird.can_fly(), "a winged in chainmail does not fly")
	bird.equip("gambeson")
	_check(bird.can_fly(), "a winged in a gambeson flies")
	_check(not dwarf.can_fly(), "only the winged fly")

	# Stats: the race changes none (step 12a), so dwarves and elves roll like humans of the same background.
	var sums := {"human": [0, 0, 0], "dwarf": [0, 0, 0], "elf": [0, 0, 0]}
	var n := 300
	for race_id in sums:
		for i in n:
			var m := Combatant.create_recruit("hunter", _rng, race_id)
			sums[race_id][0] += m.resolve
			sums[race_id][1] += m.ranged_skill
			sums[race_id][2] += m.hire_price
	var resolve_gap: float = (sums["dwarf"][0] - sums["human"][0]) / float(n)
	var aim_gap: float = (sums["elf"][1] - sums["human"][1]) / float(n)
	_check(absf(resolve_gap) < 2.0, "dwarves: no more Resolve than humans (%.1f)" % resolve_gap)
	_check(absf(aim_gap) < 2.0, "elves: no more Aim than humans (%.1f)" % aim_gap)
	_check(sums["elf"][2] > sums["human"][2] * 1.4, "elves cost much more than humans")

	# Forest-born: a tree does not block the elf's arrow; a rock does.
	var b := _make_battle()
	b.grid.blocked[Vector2i(4, 3)] = true
	b.grid.obstacles[Vector2i(4, 3)] = "tree"
	var archer := _add_unit(b, "archer", GameData.TEAM_PLAYER, Vector2i(2, 3))
	var target := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(6, 3))
	_check(not b.reaches(archer, target.cell, archer.cell), "a tree blocks the human's arrow")
	archer.data.race_id = "elf"
	archer.data.traits = ["forest_born"]  # a chance for elves: this one has it
	_check(b.reaches(archer, target.cell, archer.cell), "a tree does not block the elf's arrow")
	b.grid.obstacles[Vector2i(4, 3)] = "rock"
	_check(not b.reaches(archer, target.cell, archer.cell), "a rock blocks the elf's arrow")


func _test_race_movement() -> void:
	# Gallop: 2 free tiles at the start of the turn.
	var b := _make_battle()
	var horse := _add_unit(b, "spearman", GameData.TEAM_PLAYER, Vector2i(2, 2))
	horse.data.race_id = "centaur"
	horse.data.traits = ["gallop"]  # every centaur's
	var other := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(0, 0))
	horse.ap = horse.data.max_ap
	horse.free_steps = b.gallop_steps(horse)
	b.turn_queue = [other]
	_check(horse.free_steps == 2 and b.gallop_steps(other) == 0, "only centaurs gallop")
	_check(b.move_steps(horse, 9) == 6 and b.move_steps(other, 9) == 4, "a centaur moves 6 tiles with 9 AP (human 4)")
	_check(b.move_cost(horse, 2) == 0 and b.move_cost(horse, 3) == 2, "the first 2 tiles cost no AP")
	_check(b.move_flood(horse, b.move_steps(horse, horse.ap)).has(Vector2i(8, 2)), "gallop reaches 6 tiles")
	_check(b._can_wait(horse), "a centaur that has not moved can still wait")
	# Step 45a: plate takes one of the free tiles, spiked shoes hold.
	for row in [["", 2], ["padded_trapper", 2], ["mail_trapper", 2], ["saddlebags", 2], ["plate_barding", 1], ["the_fordkeeper", 1]]:
		horse.data.set_gear("barding", row[0])
		_check(b.gallop_steps(horse) == row[1], "%s: %d free tiles" % [row[0] if row[0] != "" else "no barding", row[1]])
	horse.data.set_gear("barding", "")
	_check(not b.immovable(horse), "in plain shoes, it can be pushed")
	horse.data.set_gear("hooves", "spiked_shoes")
	_check(b.immovable(horse), "in spiked ones, not")
	horse.data.set_gear("hooves", "plain_shoes")
	b._pay_step(horse)
	_check(horse.free_steps == 1 and horse.ap == 9, "1st step is free")
	_check(not b._can_wait(horse), "after a free move, it can no longer wait")
	b._pay_step(horse)
	b._pay_step(horse)
	_check(horse.free_steps == 0 and horse.ap == 7, "3rd step already costs 2 AP")
	horse.ap = 1
	_check(not b.can_pay_step(horse), "no free tile and no AP, no move")

	# Flight: a wall of trees in column 3 splits the field (trees are too tall to land on).
	var trees: Array = []
	for y in Battle.MAP_H:
		trees.append(Vector2i(3, y))
	var b2 := _make_battle(trees)
	for c in trees:
		b2.grid.obstacles[c] = "tree"
	var bird := _add_unit(b2, "spearman", GameData.TEAM_PLAYER, Vector2i(2, 3))
	bird.data = Combatant.create("spearman", _rng, false, "winged")
	var walker := _add_unit(b2, "spearman", GameData.TEAM_PLAYER, Vector2i(2, 5))
	var friend := _add_unit(b2, "swordsman", GameData.TEAM_PLAYER, Vector2i(5, 3))
	bird.ap = 9
	walker.ap = 9
	var fly := b2.move_flood(bird, b2.move_steps(bird, bird.ap))
	var walk := b2.move_flood(walker, b2.move_steps(walker, walker.ap))
	_check(fly.has(Vector2i(4, 3)) and not walk.has(Vector2i(4, 3)), "a winged flies over the wall of trees; a walker does not get through")
	_check(not fly.has(Vector2i(3, 3)), "a winged does not land on top of a tree")
	_check(BattleGrid.path_to(fly, Vector2i(4, 3)) == [Vector2i(3, 3), Vector2i(4, 3)], "the flight path goes over the tree")
	_check(fly.has(Vector2i(6, 3)) and not fly.has(friend.cell), "flies over an ally, but does not land on them")
	_check(b2._landing_path(bird, [Vector2i(3, 3)]).is_empty(), "a flight that would end on the tree is cut short")
	bird.ap = 2
	_check(b2._landing_path(bird, [Vector2i(3, 3), Vector2i(4, 3)]).is_empty(), "without AP to reach the other side, it does not take off")
	var field_fly := b2.grid.distance_field([Vector2i(6, 3)], true)
	var field_walk := b2.grid.distance_field([Vector2i(6, 3)])
	_check(int(field_fly.get(Vector2i(2, 3), -1)) == 4 and not field_walk.has(Vector2i(2, 3)), "the AI measures distance over the trees for flyers")
	bird.data.equip("chainmail")
	bird.ap = 9
	_check(not b2.move_flood(bird, b2.move_steps(bird, bird.ap)).has(Vector2i(4, 3)), "a winged in chainmail does not fly over")

	_test_perches()
	_test_passing_allies()


## Flyers land on low obstacles (a rock, a fence, crates), not on tall ones (a tree, a hut).
func _test_perches() -> void:
	var b := _make_battle([Vector2i(4, 1), Vector2i(4, 2), Vector2i(4, 3), Vector2i(4, 4), Vector2i(4, 5)])
	b.grid.obstacles[Vector2i(4, 1)] = "hut"
	b.grid.obstacles[Vector2i(4, 2)] = "tree"
	b.grid.obstacles[Vector2i(4, 4)] = "fence"
	b.grid.obstacles[Vector2i(4, 5)] = "crates"
	var bird := _add_unit(b, "spearman", GameData.TEAM_PLAYER, Vector2i(2, 3))
	bird.data = Combatant.create("spearman", _rng, false, "winged")
	var walker := _add_unit(b, "spearman", GameData.TEAM_PLAYER, Vector2i(2, 6))
	bird.ap = 9
	walker.ap = 9
	var fly := b.move_flood(bird, b.move_steps(bird, bird.ap))
	_check(fly.has(Vector2i(4, 3)) and fly.has(Vector2i(4, 4)) and fly.has(Vector2i(4, 5)),
		"a winged can land on a rock, a fence and crates")
	_check(not fly.has(Vector2i(4, 1)) and not fly.has(Vector2i(4, 2)), "but not on a hut or a tree")
	_check(b.can_land(bird, Vector2i(4, 3)) and not b.can_land(walker, Vector2i(4, 3)), "only a flyer stands on a rock")
	_check(not b.move_flood(walker, b.move_steps(walker, walker.ap)).has(Vector2i(4, 5)), "a walker never stops on crates")
	_check(b._landing_path(bird, [Vector2i(3, 3), Vector2i(4, 3)]) == [Vector2i(3, 3), Vector2i(4, 3)],
		"a flight that ends on a rock is not cut short")
	_check(b.perch_height(Vector2i(4, 3)) == BattleUnit.PERCH_HEIGHT and b.perch_height(Vector2i(3, 3)) == 0.0,
		"up on a perch, on the ground elsewhere")
	var friend := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(4, 4))
	_check(not b.move_flood(bird, b.move_steps(bird, bird.ap)).has(friend.cell), "nobody lands on a perch already taken")
	bird.data.equip("chainmail")
	_check(not b.can_land(bird, Vector2i(4, 3)), "a winged in chainmail cannot fly up onto a rock")


## Everyone passes through their own side's people (not stopping on them), never through enemies or a wagon.
func _test_passing_allies() -> void:
	# A wall of rocks in column 3 with one gap at (3,3).
	var rocks: Array = []
	for y in Battle.MAP_H:
		if y != 3:
			rocks.append(Vector2i(3, y))
	var b := _make_battle(rocks)
	var walker := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(2, 3))
	var friend := _add_unit(b, "spearman", GameData.TEAM_PLAYER, Vector2i(3, 3))
	walker.ap = 9
	var reach := b.move_flood(walker, b.move_steps(walker, walker.ap))
	_check(reach.has(Vector2i(4, 3)) and not reach.has(friend.cell), "walks through the ally in the gap, without stopping on them")
	_check(BattleGrid.path_to(reach, Vector2i(4, 3)) == [Vector2i(3, 3), Vector2i(4, 3)], "the path goes through the ally")
	_check(b._landing_path(walker, [Vector2i(3, 3)]).is_empty(), "a move that would end on the ally is cut short")
	friend.ally = true
	_check(b.move_flood(walker, b.move_steps(walker, walker.ap)).has(Vector2i(4, 3)), "the company passes through its allies too")
	friend.team = GameData.TEAM_ENEMY
	_check(not b.move_flood(walker, b.move_steps(walker, walker.ap)).has(Vector2i(4, 3)), "but never through an enemy")
	_check(b.can_pass_through(friend, b.units[0]) == false, "nor the enemy through the company")
	friend.team = GameData.TEAM_PLAYER
	friend.data = Combatant.create("cargo_wagon", _rng, false)
	_check(not b.move_flood(walker, b.move_steps(walker, walker.ap)).has(Vector2i(4, 3)), "nor through the cargo wagon")
	# Enemies pass through each other too: the one behind reaches past the one in the gap.
	friend.data = Combatant.create("raider", _rng, true)
	friend.team = GameData.TEAM_ENEMY
	walker.cell = Vector2i(0, 0)
	var behind := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(4, 3))
	behind.ap = 9
	_check(b.move_flood(behind, b.move_steps(behind, behind.ap)).has(Vector2i(2, 3)), "an enemy walks through another enemy")


# ------------------------------------------------------------------ allies (step 6a)

## The previews: the way to an enemy out of reach (strike_plan) and the tiles the enemies can strike
## next turn (enemy_reach_cells, the red tint while Alt is held).
func _test_previews() -> void:
	var b := _make_battle()
	var merc := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(2, 3))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(5, 3))
	var plan := b.strike_plan(merc, foe)
	_check(not plan.is_empty() and plan["cell"] == Vector2i(4, 3) and plan["path"] == [Vector2i(3, 3), Vector2i(4, 3)],
		"out of reach: 2 tiles to the tile next to the enemy (%s)" % str(plan.get("path", [])))
	_check(int(plan.get("ap_left", -1)) == merc.data.max_ap - 2 * GameData.MOVE_COST - merc.data.attack_ap(),
		"the AP left after walking and striking")
	_check(int(plan.get("chance", -1)) == b.hit_chance(merc, foe, Vector2i(4, 3)), "the chance is the one from the tile it strikes from")
	foe.cell = Vector2i(3, 3)
	plan = b.strike_plan(merc, foe)
	_check(not plan.is_empty() and plan["path"].is_empty() and int(plan["ap_left"]) == merc.data.max_ap - merc.data.attack_ap(),
		"already in reach: no path, only the blow")
	foe.cell = Vector2i(10, 3)
	_check(b.strike_plan(merc, foe).is_empty(), "too far to walk and strike this turn: no plan")
	foe.cell = Vector2i(5, 3)
	merc.ap = merc.data.attack_ap() + 1
	_check(b.strike_plan(merc, foe).is_empty(), "AP for the blow but not for the steps: no plan")
	merc.ap = merc.data.max_ap

	# What Tab cycles through: the enemies in reach now first, then those it can walk to; none too far away.
	var near := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(2, 4))
	var far := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(11, 7))
	var targets := b.strike_targets(merc)
	_check(targets == [near, foe], "Tab: the enemy in reach, then the one a walk away, not the far one (%d)" % targets.size())
	_check(not targets.has(far), "an enemy out of reach this turn is not offered")
	b.units.erase(near)
	b.units.erase(far)

	# The enemies' reach: a melee raider walks what its AP allows (less the blow) and strikes one tile on.
	var b2 := _make_battle()
	var raider := _add_unit(b2, "raider", GameData.TEAM_ENEMY, Vector2i(11, 4))
	_add_unit(b2, "swordsman", GameData.TEAM_PLAYER, Vector2i(0, 0))
	raider.data.set_gear("right_hand", "axe")
	var steps := b2.turn_free_steps(raider) + floori((raider.data.max_ap - raider.data.attack_ap()) / float(GameData.MOVE_COST))
	var reach := b2.enemy_reach_cells(GameData.TEAM_PLAYER)
	_check(reach.has(Vector2i(11 - steps - 1, 4)) and not reach.has(Vector2i(11 - steps - 2, 4)),
		"the raider's reach: %d steps and one tile on" % steps)
	_check(reach.has(Vector2i(11, 4 - steps - 1)) and not reach.has(Vector2i(10, 4 - steps - 1)), "the reach is a diamond around the raider")
	_check(b2.enemy_reach_cells(GameData.TEAM_ENEMY).has(Vector2i(0, 1)), "the company's reach, for the other side")
	raider.set_morale(GameData.Morale.FLEEING)
	_check(b2.enemy_reach_cells(GameData.TEAM_PLAYER).is_empty(), "whoever flees strikes nobody")


func _test_allies() -> void:
	var b := _make_battle()
	var merc := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(3, 3))
	var friend := _add_unit(b, "militia", GameData.TEAM_PLAYER, Vector2i(5, 2))
	friend.ally = true
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(4, 3))
	foe.data.set_gear("left_hand", "")
	friend.data.set_gear("right_hand", "spear")
	_check(merc.is_company() and not friend.is_company() and not foe.is_company(), "only the company's own take orders")
	_check(b.enemies_of(foe).has(friend) and b.enemies_of(foe).has(merc), "the enemies fight the allies too")
	_check(not b.enemies_of(friend).has(merc) and b.enemies_of(friend) == [foe], "allies fight the company's enemies")
	_check(b.surround_bonus(merc, foe) == 0, "an ally two tiles away does not surround")
	friend.cell = Vector2i(4, 2)
	_check(b.surround_bonus(merc, foe) == 10, "an ally next to the target surrounds it for the company (+10%)")
	_check(b.zoc_cells(foe).has(Vector2i(4, 1)) and b.zoc_threats(foe, Vector2i(5, 2)).has(friend),
		"an ally pins the enemies (zone of control)")
	_check(b.morale_advantage(GameData.TEAM_PLAYER) == GameData.MORALE_PER_ADVANTAGE,
		"allies count in the morale of numbers (2 against 1)")
	_check(b.company_fighting() == 1 and b.allies_fighting() == 1, "the company and its allies are counted apart")
	_check(not b.is_over(), "the fight goes on while the company and the enemy both fight")

	# The end: the battle follows the company, not its allies.
	b._player_roster = [merc.data]
	merc.set_morale(GameData.Morale.FLEEING)
	_check(b.is_over() and b.end_outcome() == GameData.Outcome.RETREAT,
		"the company all fleeing ends the battle, even with allies still fighting")
	merc.set_morale(GameData.Morale.STEADY)
	foe.data.hp = 0
	b.units.erase(foe)
	_check(b.is_over() and b.end_outcome() == GameData.Outcome.VICTORY, "beating the enemies wins, allies or not")
	foe.data.hp = 40
	b.units.append(foe)
	merc.data.hp = 0
	b.units.erase(merc)
	_check(b.is_over() and b.end_outcome() == GameData.Outcome.RETREAT,
		"the company fallen, allies still fighting: they carry the fallen off (a retreat, not a defeat)")
	friend.set_morale(GameData.Morale.FLEEING)
	_check(b.end_outcome() == GameData.Outcome.DEFEAT, "the company fallen and its allies fleeing: a defeat")
	friend.set_morale(GameData.Morale.STEADY)
	b._retreating = true
	_check(b.end_outcome() == GameData.Outcome.DEFEAT, "allies do not save a company that retreats with no one left")

	# The VIP (an escort's client, step 6b): marked, steady under pressure, the enemies' first target.
	var v := _make_battle()
	var guard := _add_unit(v, "swordsman", GameData.TEAM_PLAYER, Vector2i(2, 4))
	var client := _add_unit(v, "merchant", GameData.TEAM_PLAYER, Vector2i(5, 3))
	client.ally = true
	var brute := _add_unit(v, "raider", GameData.TEAM_ENEMY, Vector2i(6, 3))
	brute.data.set_gear("left_hand", "")
	var ai := BattleAI.new(v)
	var plain := ai.attack_score(brute, client, brute.cell)
	v._mark_vip(client.data)
	_check(client.vip and v.vip_unit() == client and not guard.vip, "the client is marked as the VIP")
	_check(ai.attack_score(brute, client, brute.cell) > plain, "the enemies go for the VIP first")
	client.set_morale(GameData.Morale.SHAKEN)
	client.data.resolve = -200
	v.morale_check(client, -100)
	_check(client.morale == GameData.Morale.SHAKEN, "a VIP may be shaken, but never flees")
	client.set_morale(GameData.Morale.STEADY)
	client.ap = client.data.max_ap
	client.free_steps = 0
	brute.cell = Vector2i(6, 2)
	var away := ai.path_to_safety(client)
	_check(not away.is_empty() and BattleGrid.manhattan(away[-1], brute.cell) > BattleGrid.manhattan(client.cell, brute.cell),
		"the VIP keeps away from the enemies (%s)" % [away])

	# A cargo's wagon (step 6c): an object; it takes no turn, pins nobody, surrounds nobody, is not a fighter.
	var w := _make_battle()
	var hand := _add_unit(w, "swordsman", GameData.TEAM_PLAYER, Vector2i(3, 3))
	var cart := _add_unit(w, "cargo_wagon", GameData.TEAM_PLAYER, Vector2i(4, 2))
	cart.ally = true
	var thug := _add_unit(w, "raider", GameData.TEAM_ENEMY, Vector2i(4, 3))
	thug.data.set_gear("left_hand", "")
	w._mark_vip(cart.data)
	_check(cart.data.is_object() and cart.vip and cart.data.total_armor() == 90, "the wagon is an object, the VIP, with thick planks")
	_check(w.surround_bonus(hand, thug) == 0, "a wagon surrounds nobody")
	_check(not w.exerts_zoc(cart) and not w.zoc_cells(thug).has(Vector2i(5, 2)), "a wagon pins nobody")
	_check(w.fighting_count(GameData.TEAM_PLAYER) == 1 and w.allies_fighting() == 0, "a wagon is not a fighter")
	w.hud = null
	w._player_roster = [hand.data]
	hand.set_morale(GameData.Morale.FLEEING)
	_check(w.end_outcome() == GameData.Outcome.RETREAT and w.is_over(), "a wagon alone holds no field")
	hand.set_morale(GameData.Morale.STEADY)
	w.morale_check(cart, -999)
	_check(cart.morale == GameData.Morale.STEADY, "a wagon feels no fear")
	var wai := BattleAI.new(w)
	_check(wai.attack_score(thug, cart, thug.cell) > 0.0, "the enemies can strike at the wagon")

	# Who the battle brings: specs, class ids and Combatants that live on.
	var veteran := Combatant.create("man_at_arms", _rng, false)
	var dead := Combatant.create("militia", _rng, false)
	dead.hp = 0
	var made := b._create_allies([{"class": "militia", "race": "dwarf"}, "militia_archer", {"class": "nobody"}, veteran, dead])
	_check(made.size() == 3, "allies: two made, one kept, the unknown and the dead left out (%d)" % made.size())
	_check(made[0].kit_id == "militia" and made[0].race_id == "dwarf" and made[1].kit_id == "militia_archer"
		and made[2] == veteran, "allies come with their class and race, and kept ones are the same people")
	_check(not made[0].display_name.is_empty() and made[0].wage >= 0, "allies have names")

	# Deployment: allies after the company; a third column when the first two are full.
	var d := _make_battle()
	d.entities = Node2D.new()
	d.add_child(d.entities)
	var company: Array = []
	for i in 20:  # step 34-0: the two columns hold 16 each now
		company.append(Combatant.create(["swordsman", "spearman", "archer"][i % 3], _rng, false))
	var guards: Array = []
	for i in 14:
		guards.append(Combatant.create("militia", _rng, false))
	d._spawn_army(company, GameData.TEAM_PLAYER)
	d._spawn_army(guards, GameData.TEAM_PLAYER, true)
	var allied := d.units.filter(func(u): return u.ally)
	var front := BattleGrid.front_column(Battle.MAP_W, true)
	_check(d.units.size() == 34 and allied.size() == 14, "20 of the company and 14 allies all find a place (%d)" % d.units.size())
	_check(d.units.all(func(u): return u.cell.x >= front - 1 and u.cell.x <= front + 1), "step 34-0: they deploy in the company's three columns near the middle (%d to %d)" % [front - 1, front + 1])
	_check(allied.all(func(u): return u.cell.x <= front + 1) and d.units.filter(func(u): return u.cell.x == front + 1).size() == 2,
		"the allies take the company's side, and a third column once its two are full")
	_check(d.units.filter(func(u): return u.is_company()).size() == 20, "the company stays the company")


## Step 43d (Taming): the noose and its chance, the half-wild turn, the second leash, the handlers' actions, the tamed ones' skills, reading the pack.
func _test_taming() -> void:
	var b := _make_battle()
	b.ai = BattleAI.new(b)
	b.round_number = 2
	var dice := RandomNumberGenerator.new()
	dice.seed = 4304
	var c := Combatant.create_recruit("trapper", dice)
	c.traits = []
	c.skills = []
	c.level = 3
	c.set_gear("right_hand", "sword")
	c.set_gear("usable", "")
	c.set_gear("accessory", "")
	c.pet = Pets.make("tame_wolf", dice)
	c.pet.display_name = "Lupa"
	c.second_pet = Pets.make("war_dog", dice)
	c.second_pet.display_name = "Odo"
	var h := BattleUnit.new()
	b.add_child(h)
	h.setup(c, GameData.TEAM_PLAYER, Vector2i(6, 6), Vector2.ZERO)
	b.number_of(h)
	b.units.append(h)
	h.ap = 9
	# The two leashes.
	_check(h.leashed == c.pet and h.leashed2 == c.second_pet and c.at_heel and c.second_at_heel, "one on each leash")
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(9, 6))
	_check(b.actions_of(h).has("unleash") and b.actions_of(h).has("unleash_second") and not b.actions_of(h).has("call_to_heel"), "each loosed by itself")
	b.mech.unleash(h, Vector2i(8, 6), true)
	var dog := h.pet_unit2
	_check(dog != null and dog.data == c.second_pet and dog.handler == h and h.leashed != null and h.leashed2 == null and not c.second_at_heel and c.at_heel, "the second one loosed, the first still at heel")
	b.mech.unleash(h, Vector2i(7, 7))
	var wolf := h.pet_unit
	_check(h.pack() == [wolf, dog] and h.on_leash().is_empty() and b.company_fighting() == 1, "both on the field, and neither holds it alone")
	dog.cell = Vector2i(6, 7)
	_check(b.ability_targets(h, "call_to_heel") == [dog], "only the one beside them comes to heel")
	b.mech.call_to_heel(h, dog)
	_check(h.leashed2 == dog.data and c.second_at_heel and h.pack() == [wolf], "back on its own leash")
	_check(b.ability_ap(h, "unleash_second") == 3 and b.ability_ap(h, "call_to_heel") == 2, "at the usual price")
	c.skills = ["a_voice_they_know"]
	_check(b.ability_ap(h, "unleash_second") == 1 and b.ability_ap(h, "call_to_heel") == 0, "A voice they know: 1 AP, and nothing")
	c.skills = []
	# The noose: a beast, badly hurt, and held; the kit; its chance.
	var beast := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(6, 5))
	beast.data.level = 1
	_check(not b.actions_of(h).has("noose"), "no noose without the kit")
	b.cage_open = true
	_check(b.actions_of(h).has("noose") and not b.actions_of(foe).has("noose") and not b.actions_of(wolf).has("noose"), "with it, for whoever knows how")
	c.background_id = "farmer"
	_check(not b.actions_of(h).has("noose"), "and for nobody else")
	c.background_id = "trapper"
	_check(b.ability_targets(h, "noose").is_empty() and b.noose_reason(h, beast).contains("third"), "not a wolf in good health: %s" % b.noose_reason(h, beast))
	beast.data.hp = 5
	_check(b.ability_targets(h, "noose").is_empty() and b.noose_reason(h, beast).contains("held"), "nor one that is free to jump: %s" % b.noose_reason(h, beast))
	beast.netted = true
	_check(b.ability_targets(h, "noose") == [beast] and b.can_use_ability(h, "noose"), "hurt and netted: now")
	foe.cell = Vector2i(7, 6)
	foe.data.hp = 1
	foe.netted = true
	_check(b.ability_targets(h, "noose") == [beast], "never a man")
	foe.netted = false
	foe.data.hp = foe.data.max_hp
	foe.cell = Vector2i(12, 6)
	_check(Taming.noose_chance(c, beast.data) == 35, "25% for a wolf, and 5 for each of the two levels between them")
	beast.data.level = 9
	_check(Taming.noose_chance(c, beast.data) == Taming.NOOSE_LEAST, "never hopeless")
	beast.data.level = 1
	c.background_id = "bear_leader"
	_check(Taming.noose_chance(c, beast.data) == 45, "a bear-leader: 10 more")
	c.background_id = "trapper"
	c.level = 40
	_check(Taming.noose_chance(c, beast.data) == Taming.NOOSE_MOST, "never sure")
	c.level = 3
	var tip := b._action_tooltip(h, "noose", beast)
	_check(tip.contains("35%"), "the odds are shown before: %s" % tip)
	_check(["warg", "great_boar", "raider"].all(func(k): return Pets.tame_of(k) == "") and Pets.tame_of("boar") == "tame_boar", "wolves and boars, and nothing of the great kinds")
	for seed_value in 200:  # a throw that lands
		b.rng.seed = seed_value
		if b.rng.randi_range(1, 100) <= 35:
			b.rng.seed = seed_value
			break
	b.mech.noose(h, beast)
	_check(b.caught == beast.data and b.caught_by == c and not b.cage_open and not b.units.has(beast) and beast.is_alive(), "caught alive, and off the field")
	_check(int(b._xp.get(c, 0)) == GameData.XP_PER_KILL and not b.actions_of(h).has("noose"), "worth as much as bringing it down, and the cage is full")
	_check(not b._enemies_left().has("wolf"), "it goes on with no pack")
	b._outcome = GameData.Outcome.VICTORY
	_check(b._keeps_caught(), "a won field: it comes home")
	b._outcome = GameData.Outcome.DEFEAT
	_check(not b._keeps_caught(), "a lost one: it does not")
	# Half wild.
	_check(Pets.half_wild(wolf.data) and not Pets.half_wild(dog.data), "a caught wolf is half wild, a dog never")
	wolf.data.resolve = -100
	b.rng.seed = 3
	_check(not range(30).any(func(_i): return b.mech.goes_wild(wolf)), "in good health it obeys")
	wolf.data.hp = 5
	_check(range(30).any(func(_i): return b.mech.goes_wild(wolf)) and b.mech.wild_nerve(wolf) == 5, "badly hurt, its nerve is tested")
	c.skills = ["whip_and_chain"]
	_check(not range(30).any(func(_i): return b.mech.goes_wild(wolf)), "Whip and chain keeps it to heel")
	c.skills = []
	wolf.data.level = Pets.TAME_AT
	_check(not range(30).any(func(_i): return b.mech.goes_wild(wolf)), "at level %d it is over" % Pets.TAME_AT)
	wolf.data.level = 1
	Pets.set_raised(wolf.data)
	_check(not Pets.half_wild(wolf.data) and wolf.data.has_skill("faithful"), "one raised by hand never was, and is Faithful")
	wolf.data.raised = false
	wolf.cell = Vector2i(7, 7)
	_check(b.mech.wild_prey(wolf) == h, "it goes for the nearest: its own handler (%s)" % b.mech.wild_prey(wolf).data.display_name)
	foe.cell = Vector2i(8, 7)
	_check(b.mech.wild_prey(wolf) == foe, "or an enemy who is nearer still")
	# Sic!, the paw, the skills.
	c.skills = ["sic", "mends_the_paw"]
	h.ap = 9
	var plain := b.hit_chance(wolf, foe, wolf.cell)
	b.mech.sic(h, foe)
	_check(wolf.sicced == foe and dog.sicced == null and b.hit_chance(wolf, foe, wolf.cell) == mini(95, plain + GameData.SIC_HIT), "pointed at him, 15 surer; the one on the leash hears nothing of it")
	wolf.sicced = null
	wolf.cell = Vector2i(6, 7)
	_check(b.ability_targets(h, "mends_the_paw") == [wolf], "a hurt animal beside them")
	b.mech.mend_paw(h, wolf)
	_check(wolf.data.hp == 5 + GameData.PAW_HEALTH, "10 Health back")
	h.cell = Vector2i(7, 7)
	foe.cell = Vector2i(7, 8)
	wolf.cell = Vector2i(6, 8)
	plain = b.hit_chance(wolf, foe, wolf.cell)
	wolf.data.skills.append("one_of_the_pack")
	_check(b.hit_chance(wolf, foe, wolf.cell) == mini(95, plain + GameData.OF_THE_PACK_HIT), "One of the pack: 10 surer beside its handler's enemy")
	_check(b.mech.second_hunter(wolf, foe), "Two hunters: its handler reaches him too")
	h.cell = Vector2i(2, 2)
	_check(not b.mech.second_hunter(wolf, foe), "not from across the field")
	wolf.circled = foe
	plain = b.hit_chance(wolf, foe, wolf.cell)
	wolf.data.skills.append("the_blind_side")
	_check(b.hit_chance(wolf, foe, wolf.cell) == mini(95, plain + 10), "The blind side: 20 instead of 10")
	var boar := Pets.make("tame_boar", dice)
	var armor := boar.total_armor()
	boar.skills = ["caked_in_mud", "a_longer_run", "worse_when_hurt"]
	_check(boar.total_armor() == armor + 12 and int(boar.act_mod("charge", "range")) == 2, "a boar's mud, and its longer run")
	# At the heel: a boar's bristles, a wolf's nose.
	c.pet = boar
	c.at_heel = true
	_check(b.mech.animal_hits(foe, h, foe.cell).has(["tame_boar", -Pets.BRISTLES]) and not b.mech.animal_hits(foe, h, foe.cell, true).has(["tame_boar", -Pets.BRISTLES]), "a boar at the heel: 5 less for a blow, nothing for a shot")
	c.pet = wolf.data
	_check(b._scent_of(h) == Pets.SCENT, "a wolf at the heel smells out the hidden")
	c.at_heel = false
	# Reads the pack: whom a beast would go for, asked without changing anything.
	var pack := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(3, 2))
	pack.ap = 2
	b.rng.seed = 11
	var state := b.rng.state
	_check(b.pack_line(pack) == "", "nobody reads the pack")
	c.skills = ["reads_the_pack"]
	b.state = Battle.State.PLAYER_INPUT
	b._pack_key = []
	_check(b.pack_line(pack).contains(c.display_name) and pack.ap == 2 and b.rng.state == state, "a houndsman does: it means to go for them (%s)" % b.pack_line(pack))
	_check(b.pack_line(foe) == "", "only beasts")
	# What becomes of both.
	b._player_roster = [c]
	c.second_pet.hp = 0
	b._outcome = GameData.Outcome.VICTORY
	var after := b.animals_after()
	_check(after.size() == 2 and after[0]["fate"] == "" and after[1]["fate"] == "fell" and after[1]["pet"] == c.second_pet, "each its own fate")
	# The record tells another PC whether the cage was empty, and who is in it.
	_check(BattleRecord.BATTLE_KEYS.has("cage") and BattleRecord.OPTIONS.has("debug_cage") and str(BattleRecord.parts_of(b)["deeds"]).contains("caught"), "written down for the other PCs")


## Step 43e: the tamed monsters: who may catch which, what each gives on the leash, what they learn, and their thirds.
func _test_monsters() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 4305
	var b := _make_battle()
	b.ai = BattleAI.new(b)
	b.round_number = 2
	b.cage_open = true
	var hand := func(background: String, cell: Vector2i) -> BattleUnit:
		var c := Combatant.create_recruit(background, dice)
		c.traits = []
		c.skills = []
		c.pet = null
		c.set_gear("right_hand", "sword")
		c.set_gear("left_hand", "")
		c.set_gear("chest", "gambeson")
		c.set_gear("usable", "")
		var u := BattleUnit.new()
		b.add_child(u)
		u.setup(c, GameData.TEAM_PLAYER, cell, Vector2.ZERO)
		b.number_of(u)
		b.units.append(u)
		return u
	var h: BattleUnit = hand.call("hunter", Vector2i(6, 6))
	var spider := _add_unit(b, "giant_spider", GameData.TEAM_ENEMY, Vector2i(6, 5))
	spider.data.level = 1
	spider.data.hp = 3
	spider.rooted = true
	# The noose.
	h.data.level = 1
	_check(not b.actions_of(h).has("noose") and b.noose_reason(h, spider).contains("bear-leader"), "a hunter has no noose for a spider: %s" % b.noose_reason(h, spider))
	h.data.background_id = "bear_leader"
	_check(b.ability_targets(h, "noose") == [spider] and Taming.noose_chance(h.data, spider.data) == 15, "a bear-leader has, at 15%")
	for wild in ["warg", "great_boar", "spitting_spider", "ant_soldier", "dire_wolf", "razorback", "spider_broodmother", "ant_queen"]:
		_check(Pets.tame_of(wild) == "", "nobody nooses a %s" % wild)
	b.units.erase(spider)
	# On the leash.
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(7, 6))
	var other := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(5, 6))
	var wolf := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(6, 7))
	var at_heel := func(kind: String) -> void:
		h.data.pet = Pets.make(kind, dice) if kind != "" else null
		h.data.at_heel = kind != ""
	at_heel.call("")
	var crowd := b.surround_bonus(foe, h)
	at_heel.call("tame_great_boar")
	_check(crowd == 20 and b.surround_bonus(foe, h) == 0, "a great boar at the heel: nobody gains from the crowd (%d)" % crowd)
	at_heel.call("tame_warg")
	_check(b.mech.animal_hits(wolf, h, wolf.cell).has(["tame_warg", -Pets.WARG_FEAR]) and not b.mech.animal_hits(foe, h, foe.cell).any(func(l): return l[0] == "tame_warg"), "a warg: beasts strike less surely, people do not")
	at_heel.call("tame_ant_soldier")
	b._lose_ap(h, 4)
	_check(h.ap_penalty == 1, "an ant soldier: 1 AP lost at most")
	h.ap_penalty = 0
	at_heel.call("tame_spider")
	b.mech.lay_ground([Vector2i(9, 9)], "web", GameData.TEAM_ENEMY)
	_check(b.mech.ground_for(h, Vector2i(9, 9)) == "", "a spider: no web on the ground is any trouble")
	at_heel.call("")
	_check(b.mech.ground_for(h, Vector2i(9, 9)) == "web", "without it, it is")
	at_heel.call("tame_spitter")
	foe.poison = 0
	b._origin_on_wound(h, foe)
	_check(foe.poison > 0, "a spitter: its handler's blade poisons")
	at_heel.call("")
	b.units.erase(other)
	b.units.erase(wolf)
	# What they learn.
	var loose := func(kind: String, skill: String, cell: Vector2i) -> BattleUnit:
		if h.pet_unit != null:
			b.units.erase(h.pet_unit)
			h.pet_unit = null
		h.data.pet = Pets.make(kind, dice)
		h.leashed = h.data.pet
		if skill != "":
			h.data.pet.skills.append(skill)
		b.mech.unleash(h, cell)
		h.pet_unit.ap = 9
		return h.pet_unit
	var a: BattleUnit = loose.call("tame_ant", "a_new_hill", Vector2i(8, 6))
	_check(b.mech.scent_hits(a, foe, false).has(["swarm", GameData.SWARM_HIT]), "A new hill: its handler counts for the swarm")
	a.data.skills.append("digs_deeper")
	a.burrowed_at = Vector2i(12, 8)
	_check(b.mech.surface_cells(a).any(func(c): return BattleGrid.manhattan(c, a.burrowed_at) == 8), "Digs deeper: as far as 8 tiles")
	a = loose.call("tame_warg", "", Vector2i(8, 6))
	_check(b.mech.auras_on(h).is_empty(), "a warg leads wolves, not people")
	a.data.skills.append("one_pack")
	_check(b.mech.aura(h, "resolve") == 10 and b.mech.kept_by_leader(h), "One pack: its handler too")
	var stranger: BattleUnit = hand.call("farmer", Vector2i(8, 7))
	_check(b.mech.auras_on(stranger).is_empty(), "nobody else")
	a = loose.call("tame_great_boar", "sire_of_them_all", Vector2i(8, 6))
	_check(b.mech.aura(h, "hit") == 5 and b.mech.act_range(a, "trample") == 3, "Sire of them all: its handler hits more surely")
	a.data.skills.append("a_wider_path")
	_check(b.mech.act_range(a, "trample") == 4, "A wider path")
	a = loose.call("tame_spider", "slow_poison", Vector2i(8, 6))
	_check(b.mech.poison_turns(a) == GameData.POISON_TURNS + 1, "Slow poison: a turn longer")
	a.data.skills.append("feels_the_thread")
	foe.netted = true
	_check(b.mech.animal_hits(a, foe, a.cell).has(["feels_the_thread", GameData.THREAD_HIT]), "Feels the thread: surer of whoever is netted")
	foe.netted = false
	a = loose.call("tame_spitter", "up_the_wall", Vector2i(8, 6))
	_check(b.mech.scuttle_cells(a).keys().any(func(c): return BattleGrid.manhattan(c, a.cell) == 5), "Up the wall: 5 tiles back")
	a = loose.call("tame_ant_soldier", "its_own_queen", Vector2i(8, 6))
	a.data.resolve = -300
	b.rng.seed = 5
	for _i in 20:
		b.morale_check(a, 0)
	_check(a.morale == GameData.Morale.STEADY, "Its own queen: it does not waver while its handler stands")
	a.data.skills.append("any_friend_is_brood")
	stranger.cell = Vector2i(8, 5)
	_check(b.can_use_ability(a, "shield_the_brood"), "Any friend is brood")
	# The thirds.
	a = loose.call("tame_spider", "silk_bandage", Vector2i(8, 6))
	stranger.data.hp = stranger.data.max_hp - 20
	stranger.bleed = 3
	stranger.bleed_turns = 2
	_check(b.ability_targets(a, "silk_bandage") == [stranger], "a hurt friend beside it")
	b.mech.silk_bandage(a, stranger)
	_check(stranger.data.hp == stranger.data.max_hp - 12 and stranger.bleed_turns == 0 and b.ability_targets(a, "silk_bandage").is_empty(), "8 Health and no more blood, once")
	a = loose.call("tame_ant", "undermine", Vector2i(10, 6))
	_check(b.ability_targets(a, "undermine") == [foe], "within 3 tiles")
	b.mech.undermine(a, foe)
	_check(foe.rooted and foe.ap_penalty == GameData.UNDERMINE_AP and b.ability_targets(a, "undermine").is_empty(), "stuck, and slower")
	foe.rooted = false
	foe.ap_penalty = 0
	a = loose.call("tame_warg", "cull_the_stray", Vector2i(8, 6))
	_check(b.ability_targets(a, "cull_the_stray") == [foe], "alone, he is a stray")
	var mate := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(7, 7))
	_check(b.ability_targets(a, "cull_the_stray").is_empty(), "with somebody beside him he is not")
	a = loose.call("tame_great_boar", "broadside", Vector2i(8, 6))
	var bow := _add_unit(b, "raider_archer", GameData.TEAM_ENEMY, Vector2i(14, 5))
	var shot := b.mech.animal_hits(bow, stranger, bow.cell, true).filter(func(l): return l[0] == "broadside").size()
	a.broadside = true
	_check(shot == 0 and b.mech.animal_hits(bow, stranger, bow.cell, true).has(["broadside", -GameData.BROADSIDE_LESS]) and a.stance() == "broadside", "Broadside: a wall for whoever stands beside it")
	_check(not b.mech.animal_hits(bow, a, bow.cell, true).any(func(l): return l[0] == "broadside"), "not for itself")
	a.clear_stances()
	_check(not a.broadside, "until its next turn")
	a = loose.call("tame_spitter", "eat_the_blade", Vector2i(8, 6))
	_check(b.ability_targets(a, "eat_the_blade").has(foe), "a weapon in reach")
	stranger.data.set_gear("chest", "")
	stranger.armor_lost = 999
	var before := b.damage_range(foe, stranger)
	b.mech.etch(foe)
	var after := b.damage_range(foe, stranger)
	_check(after.y < before.y and after.y >= floori(before.y * 0.6) and not b.ability_targets(a, "eat_the_blade").has(foe), "eaten: %s instead of %s, once" % [after, before])
	foe.data.set_gear("right_hand", "axe")
	_check(b.damage_range(foe, stranger).y > after.y, "another weapon is whole")
	a = loose.call("tame_ant_soldier", "carry_them_out", Vector2i(8, 6))
	stranger.cell = Vector2i(8, 7)
	var plan := b.mech.carry_plan(a, stranger)
	var near := func(c: Vector2i) -> int: return [foe, mate, bow].map(func(e): return BattleGrid.manhattan(e.cell, c)).min()
	_check(not plan.is_empty() and near.call(plan["beside"]) > near.call(stranger.cell) and BattleGrid.manhattan(plan["to"], plan["beside"]) == 1 and plan["way"].size() <= GameData.CARRY_TILES, "carried where the enemy is farther (%s)" % [plan])
	stranger.rooted = true
	_check(b.mech.carry_plan(a, stranger).is_empty(), "not somebody held fast")
	_check(Pets.make("tame_warg", dice).raised and not Pets.make("tame_spider", dice).raised, "a tamed warg was raised: there is no other")
	# What a band makes of them.
	_check(Pets.fighter_share("tame_spider") == 0.5 and Pets.fighter_share("tame_warg") == 1.0 and Pets.fighter_share("war_dog") == 0.5, "the great ones are a whole fighter to a band")


## Step 43a (Pets): an animal on the leash, loosed, called back; what the war dog and the bull mastiff do; whoever falls; and what becomes of them.
func _test_animals() -> void:
	var b := _make_battle()
	b.ai = BattleAI.new(b)
	b.round_number = 2
	var dice := RandomNumberGenerator.new()
	dice.seed = 43
	var c := Combatant.create("swordsman", dice, false)
	c.traits = []
	c.skills = []
	c.set_gear("usable", "")
	c.pet = Pets.make("war_dog", dice)
	c.player = 1
	var put := func(on: Battle, who: Combatant, team: int, cell: Vector2i) -> BattleUnit:
		var u := BattleUnit.new()
		on.add_child(u)
		u.setup(who, team, cell, Vector2.ZERO)
		on.number_of(u)
		on.units.append(u)
		return u
	var h: BattleUnit = put.call(b, c, GameData.TEAM_PLAYER, Vector2i(6, 6))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(10, 6))
	h.ap = 9
	_check(h.leashed == c.pet and c.at_heel and h.pet_unit == null and b.units.size() == 2, "it starts at the heel, off the field")
	_check(b.actions_of(h).has("unleash") and not b.actions_of(h).has("call_to_heel") and not b.actions_of(foe).has("unleash"), "its handler can loose it, nobody else")
	var cells := b.pick_cells(h, "unleash")
	_check(cells.size() > 10 and cells.all(func(t): return BattleGrid.manhattan(t, h.cell) <= GameData.UNLEASH_TILES and b.unit_at(t) == null), "onto any free tile within 3 (%d)" % cells.size())
	b.mech.unleash(h, Vector2i(9, 6))
	var dog := h.pet_unit
	_check(dog != null and dog.data == c.pet and dog.cell == Vector2i(9, 6) and dog.is_company() and dog.is_animal() and b.units.has(dog) and h.leashed == null and not c.at_heel, "loosed, it is on the field, one of the company's")
	_check(dog.data.player == 1 and dog.number > 0, "under the orders of whoever plays its handler")
	_check(b.actions_of(dog).has("worry_the_heels") and b.actions_of(dog).has("fetch") and not b.actions_of(dog).has("unleash"), "with its own actions")
	_check(b.company_fighting() == 1 and b.allies_fighting() == 0, "an animal does not hold a field by itself")
	# Underfoot: an enemy beside it is less sure of hitting anybody else.
	foe.cell = Vector2i(8, 6)
	h.cell = Vector2i(7, 6)
	var near := b.hit_chance(foe, h, foe.cell)
	dog.cell = Vector2i(12, 12)
	_check(b.hit_chance(foe, h, foe.cell) == near + GameData.UNDERFOOT_LESS, "Underfoot: 10 less against its handler, once it is gone they come back")
	dog.cell = Vector2i(9, 6)
	_check(b.mech.animal_hits(foe, dog, foe.cell).is_empty(), "but not against the dog itself")
	# Worried: the next step dearer by 2, once.
	foe.ap = 9
	foe.free_steps = 0
	var steps := b.move_steps(foe, 9)
	foe.worried = true
	_check(b.move_steps(foe, 9) == steps - 1 and b.move_cost(foe, 1) == GameData.MOVE_COST + GameData.WORRY_AP, "a dog at the heels: a tile less, the first one dearer")
	b._pay_step(foe, Vector2i(8, 7))
	_check(foe.ap == 9 - GameData.MOVE_COST - GameData.WORRY_AP and not foe.worried, "paid once")
	foe.worried = true
	foe.ap = 3
	_check(not b.can_pay_step(foe) and b.move_steps(foe, 3) == 0, "with 3 AP left, no step at all")
	foe.worried = false
	# Fetch: a fallen enemy's weapon to the handler's bag, no loot after that.
	var dead := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(11, 6))
	b.units.erase(dead)
	dead.data.hp = 0
	b.mech.fallen.append({"unit": dead, "cell": Vector2i(11, 6)})
	var ways := b.mech.fetch_ways(dog)
	_check(ways.keys() == [Vector2i(11, 6)] and ways[Vector2i(11, 6)].size() == 2, "a fallen enemy's weapon within its run (%s)" % [ways])
	var weapon: String = dead.data.gear("right_hand")
	b._enemy_roster = [dead.data]
	c.bag = [{"id": "axe", "lost": 0}, {"id": "axe", "lost": 0}, {"id": "axe", "lost": 0}]
	_check(b.mech.fetch_ways(dog).is_empty(), "not to a full bag")
	c.bag = []
	b.mech.fetched[dead.data] = true
	_check(b.mech.fetch_ways(dog).is_empty() and not range(60).any(func(_i): return b._roll_item_loot().has(weapon)), "fetched once, and no loot any more")
	# To heel and out again: the same fighter, as hurt as it was.
	dog.data.hp = 9
	dog.cooldowns["fetch"] = 2
	_check(b.ability_targets(h, "call_to_heel").is_empty(), "called to heel only from beside them")
	dog.cell = Vector2i(7, 7)
	_check(b.ability_targets(h, "call_to_heel") == [dog], "beside them it is")
	b.mech.call_to_heel(h)
	_check(not b.units.has(dog) and h.leashed == dog.data and c.at_heel and b.actions_of(h).has("unleash"), "on the leash again, out of harm")
	b.mech.unleash(h, Vector2i(7, 7))
	_check(h.pet_unit == dog and dog.data.hp == 9 and dog.cooldowns.get("fetch") == 2 and b.units.count(dog) == 1, "loosed again: the same dog")
	# Its fall: its handler alone tests their nerve; the battle goes on without it.
	var mate := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(6, 7))
	h.data.resolve = -200
	mate.data.resolve = -200
	dog.data.hp = 0
	b.units.erase(dog)
	for _i in 40:
		if h.morale == GameData.Morale.STEADY:
			b.mech.animal_fell(dog)  # (the dice may still hold them once or twice)
	_check(h.morale == GameData.Morale.SHAKEN, "its handler wavers")
	_check(mate.morale == GameData.Morale.STEADY, "nobody else mourns a dog")
	_check(not b.actions_of(h).has("unleash") and not b.actions_of(h).has("call_to_heel"), "and there is nothing left to loose")
	# The mastiff.
	var m := _make_battle()
	m.ai = BattleAI.new(m)
	m.round_number = 2
	var lead := Combatant.create("swordsman", dice, false)
	lead.traits = []
	lead.skills = []
	lead.set_gear("usable", "")
	lead.pet = Pets.make("bull_mastiff", dice)
	var keeper: BattleUnit = put.call(m, lead, GameData.TEAM_PLAYER, Vector2i(6, 6))
	var man := _add_unit(m, "raider", GameData.TEAM_ENEMY, Vector2i(7, 6))
	var guarded := m.hit_chance(man, keeper, man.cell, Battle.NO_CELL, true)
	var plain := m.hit_chance(man, keeper, man.cell)
	m.mech.unleash(keeper, Vector2i(8, 6))
	var big := keeper.pet_unit
	_check(m.hit_chance(man, keeper, man.cell, Battle.NO_CELL, true) == guarded + Pets.GUARD and m.hit_chance(man, keeper, man.cell) == plain, "on the leash it guards its handler from free attacks, and only from those")
	_check(m.ability_targets(big, "to_his_knees").is_empty(), "nobody held: nobody to drag down")
	var free := m.hit_chance(man, keeper, man.cell)
	m.mech.grip(big, man)
	_check(man.rooted and man.held_by == big and m.hit_chance(man, keeper, man.cell) == free - GameData.ARM_LESS, "the arm in its jaws: held fast, and 15 less sure")
	_check(m.ability_targets(big, "to_his_knees") == [man], "now he can be dragged down")
	big.ap_penalty = 3
	m.mech.check_holds()
	_check(man.held_by == big, "Dead weight: off balance, it holds on all the same")
	m.mech.let_go(big)
	_check(man.held_by == null and not man.rooted, "a wound opens its jaws")
	man.kneeling = true
	var struck := m.head_chance(keeper, man)
	_check(struck == 100 and m._roll_head(keeper, man) and not man.kneeling and m.head_chance(keeper, man) < 100, "on the knees: the next blow lands on the head, and only that one")
	# Its handler falls: a loosed one tests its nerve and is surer of the killer; one on the leash tears loose.
	big.data.resolve = 300
	big.ap_penalty = 0
	m.units.erase(keeper)
	var before := m.hit_chance(big, man, big.cell)
	keeper.data.hp = 0
	m.mech.handler_fell(keeper, man)
	big.set_morale(GameData.Morale.STEADY)  # (one time in twenty even the bravest is shaken)
	_check(big.avenges == man and m.hit_chance(big, man, big.cell) == mini(95, before + GameData.FAITHFUL_HIT), "Faithful: after whoever did it")
	_check(m.company_fighting() == 0 and m.is_over(), "but with nobody of the company left the battle is lost")
	var other := Combatant.create("spearman", dice, false)
	other.set_gear("usable", "")
	other.pet = Pets.make("war_dog", dice)
	var second: BattleUnit = put.call(m, other, GameData.TEAM_PLAYER, Vector2i(3, 3))
	second.data.hp = 0
	m.units.erase(second)
	m.mech.handler_fell(second, man)
	_check(second.pet_unit != null and m.units.has(second.pet_unit) and BattleGrid.manhattan(second.pet_unit.cell, Vector2i(3, 3)) <= 2, "on the leash, it tears loose beside them")
	# What becomes of them.
	var fate := func(outcome: int, setup: Callable) -> String:
		var f := _make_battle()
		var o := Combatant.create("swordsman", dice, false)
		o.set_gear("usable", "")
		o.pet = Pets.make("war_dog", dice)
		var u: BattleUnit = put.call(f, o, GameData.TEAM_PLAYER, Vector2i(6, 6))
		f._player_roster = [o]
		f._outcome = outcome
		setup.call(f, u)
		return str(f.animals_after()[0]["fate"])
	var loose := func(cell: Vector2i) -> Callable: return func(f: Battle, u: BattleUnit): f.mech.unleash(u, cell)
	_check(fate.call(GameData.Outcome.VICTORY, loose.call(Vector2i(8, 7))) == "", "a battle won: at its handler's side again, wherever it was")
	_check(fate.call(GameData.Outcome.RETREAT, loose.call(Vector2i(8, 7))) == "lost" and fate.call(GameData.Outcome.RETREAT, loose.call(Vector2i(7, 6))) == ""
		and fate.call(GameData.Outcome.RETREAT, func(_f, _u): pass) == "", "a retreat: left behind, unless beside its handler or on the leash")
	_check(fate.call(GameData.Outcome.DEFEAT, func(_f, _u): pass) == "lost", "a defeat: lost")
	_check(fate.call(GameData.Outcome.VICTORY, func(_f, u): u.data.hp = 0) == "orphan" and fate.call(GameData.Outcome.VICTORY, func(_f, u): u.data.pet.hp = 0) == "fell", "its handler dead, or itself")
	# The winged do not fly with one on the leash; and the AI looses it when an enemy is near, not before.
	var wing := Combatant.create("spearman", dice, false, "winged")
	wing.set_gear("chest", "tunic")
	_check(wing.can_fly(), "one of the winged flies")
	wing.pet = Pets.make("war_dog", dice)
	wing.at_heel = true
	_check(not wing.can_fly(), "but not with a dog on the leash")
	wing.pet = Pets.make("hunting_eagle", dice)
	_check(wing.can_fly() and wing.pet.can_fly(), "with an eagle on the fist, they do (step 43f)")
	wing.pet = Pets.make("war_dog", dice)
	for id in ["unleash", "call_to_heel", "worry_the_heels", "fetch", "take_the_arm", "to_his_knees"]:
		_check(m.action_desc(big, id).length() > 60, "the tooltip says what %s does" % id)


## Step 43b (Pets): the five breeds: what each gives on the leash, its two actions and its passive; collars and coats.
## Step 42c: the alchemist's flasks, without a scene.
func _test_flasks() -> void:
	var b := _make_battle()
	b.ai = BattleAI.new(b)
	b.round_number = 3
	var us := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(3, 4))
	var bow := _add_unit(b, "raider_archer", GameData.TEAM_ENEMY, Vector2i(8, 4))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(4, 4))
	var wolf := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(6, 1))
	for u in b.units:
		b.number_of(u)
	us.ap = 9
	# One use: the action comes with it and goes with it.
	_check(not us.data.action_ids().has("throw_smoke"), "no pot, no throw")
	us.data.set_gear("usable", "smoke_pot")
	_check(us.data.action_ids().has("throw_smoke") and b.can_use_ability(us, "throw_smoke") and b.action_desc(us, "throw_smoke").contains("once used"), "a pot in the slot")
	Flasks.spend(us)
	_check(us.data.gear("usable") == "" and not us.data.action_ids().has("throw_smoke"), "used up")
	_check(Flasks.pot_cells(b, us).has(Vector2i(7, 4)) and not Flasks.pot_cells(b, us).has(Vector2i(8, 4)) and Flasks.pot_cells(b, us).has(us.cell), "thrown up to four tiles")
	# Smoke.
	_check(b.reaches(bow, us.cell, bow.cell) and not b.zoc_threats(us, us.cell).is_empty(), "in the open: shot at, and struck at on leaving")
	Flasks.smoke(b, Vector2i(5, 4))
	_check(b.grid.smoke.size() == 5 and b.grid.smoke.has(foe.cell), "a cloud over five tiles")
	_check(not b.reaches(bow, us.cell, bow.cell), "no shot through it")
	_check(b.zoc_threats(us, us.cell).is_empty(), "whoever stands in it strikes nobody who leaves")
	_check(not b.grid.clear_line(Vector2i(8, 4), Vector2i(6, 4)) and b.grid.clear_line(Vector2i(7, 4), Vector2i(6, 4)), "nobody in it is seen but from the next tile")
	_check(b.grid.clear_line(Vector2i(8, 1), Vector2i(3, 1)), "beside it, all is clear")
	b.fog = true
	b.settle_fog()
	_check(not b.view_of(bow).has(us.cell), "in the fog too")
	b.round_number = 4
	Flasks.clear_smoke(b)
	_check(b.grid.smoke.size() == 5, "it hangs two rounds")
	b.round_number = 5
	Flasks.clear_smoke(b)
	_check(b.grid.smoke.is_empty() and b.view_of(bow).has(us.cell), "... and is gone, and they see again")
	b.fog = false
	# Fire: both sides, never the last Health, whatever the armor; the ground burns on.
	for u in b.units:
		u.data.hp = u.data.max_hp
	Flasks.fire(b, us, foe.cell)
	_check(foe.data.hp <= foe.data.max_hp - GameData.FIRE_DAMAGE.x and us.data.hp <= us.data.max_hp - GameData.FIRE_DAMAGE.x and bow.data.hp == bow.data.max_hp, "it burns whoever stands there, his own side too")
	_check(int(b._deeds[us.data]["dealt"]) == foe.data.max_hp - foe.data.hp and int(b._xp[us.data]) > 0, "only the enemy's burns are to his credit")
	foe.data.hp = 2
	Flasks.burn(b, foe, GameData.FIRE_DAMAGE)
	_check(foe.data.hp == 1, "never the last Health")
	_check(b.mech.ground_for(us, us.cell) == "fire" and b.mech.ground_for(foe, foe.cell) == "fire" and b.mech.tile_lines(foe.cell, GameData.TEAM_PLAYER).size() == 1, "the ground burns for both")
	var hp := us.data.hp
	b.mech.end_on_ground(us, false)
	_check(us.data.hp <= hp - GameData.FIRE_AFTER.x, "a turn ended there costs more")
	wolf.data.resolve = -300
	wolf.set_morale(GameData.Morale.STEADY)
	var ran := false
	for i in 40:
		wolf.set_morale(GameData.Morale.STEADY)
		Flasks.burn(b, wolf, Vector2i(1, 1))
		ran = ran or wolf.morale != GameData.Morale.STEADY
	_check(ran, "beasts lose their nerve")
	b.grid.clear_old_ground(b.round_number + 2)
	_check(b.grid.ground.is_empty(), "burnt out")
	# The oil.
	us.data.set_gear("usable", "adder_oil")
	_check(b.can_use_ability(us, "oil_the_blade"), "an oil on a sword")
	us.data.set_gear("right_hand", "mace")
	_check(b.ability_block_reason(us, "oil_the_blade").contains("blade"), "not on a mace")
	us.data.set_gear("right_hand", "sword")
	b._origin_on_wound(us, foe)
	_check(foe.poison == 0, "a clean blade")
	us.oiled = true
	b._origin_on_wound(us, foe)
	_check(foe.poison == GameData.OIL_TURNS, "an oiled one")
	# The salts.
	us.data.set_gear("usable", "waking_salts")
	us.fatigue = 0
	_check(not b.can_use_ability(us, "break_the_salts"), "nobody needs them")
	us.fatigue = 60
	us.ap_penalty = 4
	us.blinded = true
	_check(b.ability_targets(us, "break_the_salts") == [us], "their own nose will do")
	Flasks.salts(b, us)
	_check(us.fatigue == 60 - GameData.SALTS_FATIGUE and us.ap_penalty == 0 and not us.blinded, "wide awake")
	for id in ["oil_the_blade", "throw_smoke", "throw_fire", "break_the_salts"]:
		_check(Flasks.text(id) != "" and GameData.item_details(GameData.flasks().filter(func(f): return GameData.item_flask(f) == id)[0]).contains(Flasks.text(id)), "%s says what it does" % id)


## Step 43c: what the animals learn, in battle.
func _test_learned() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 434
	var put := func(on: Battle, who: Combatant, team: int, cell: Vector2i) -> BattleUnit:
		who.traits = []
		var u := BattleUnit.new()
		on.add_child(u)
		u.setup(who, team, cell, on.grid.cell_to_world(cell))
		on.number_of(u)
		on.units.append(u)
		return u
	# A handler at 6,6, their animal loosed at "at", an enemy at "foe": [battle, handler, animal, enemy].
	var field := func(kind: String, at: Vector2i, foe: Vector2i) -> Array:
		var b := _make_battle()
		b.ai = BattleAI.new(b)
		b.round_number = 2
		var c := Combatant.create("swordsman", dice, false)
		c.skills = []
		c.set_gear("usable", "")
		c.pet = Pets.make(kind, dice)
		var h: BattleUnit = put.call(b, c, GameData.TEAM_PLAYER, Vector2i(6, 6))
		b.mech.unleash(h, Vector2i(6, 7))
		h.pet_unit.cell = at
		h.pet_unit.ap = 9
		var e := Combatant.create("raider", dice, true)
		e.skills = []
		var enemy: BattleUnit = put.call(b, e, GameData.TEAM_ENEMY, foe)
		return [b, h, h.pet_unit, enemy]
	# Bond.
	var f: Array = field.call("war_dog", Vector2i(7, 6), Vector2i(7, 5))
	var b: Battle = f[0]
	var hits := func(on: Battle, u: BattleUnit, at: BattleUnit, ranged := false) -> Dictionary:
		var out := {}
		for row in on.mech.animal_hits(u, at, u.cell, ranged):
			out[row[0]] = row[1]
		return out
	var before := b.hit_chance(f[1], f[3], f[1].cell)
	f[2].data.skills.append("two_on_one")
	_check(hits.call(b, f[1], f[3]) == {"two_on_one": GameData.TWO_ON_ONE_HIT} and b.hit_chance(f[1], f[3], f[1].cell) == mini(95, before + 8), "two on one")
	f[2].cell = Vector2i(9, 6)
	_check(hits.call(b, f[1], f[3]).is_empty(), "... not from across the field")
	f[1].ap = 9
	_check(not b.can_use_ability(f[1], "call_to_heel") and b.ability_ap(f[1], "call_to_heel") == 2, "too far to call")
	f[2].data.skills.append("comes_when_called")
	_check(b.can_use_ability(f[1], "call_to_heel") and b.ability_ap(f[1], "call_to_heel") == 1, "comes when called, from three tiles, for 1 AP")
	f[2].cell = Vector2i(10, 6)
	_check(not b.can_use_ability(f[1], "call_to_heel"), "... not from four")
	f[1].data.resolve = 90
	f[2].data.resolve = 40
	_check(b.mech.nerve_of(f[2]) == 40, "its own nerve")
	f[2].data.skills.append("one_temper")
	_check(b.mech.nerve_of(f[2]) == f[1].data.current_resolve(), "one temper: its handler's")
	f[2].cell = Vector2i(6, 8)
	_check(is_equal_approx(b.survive_chance(f[1].data, GameData.Outcome.VICTORY), GameData.SURVIVE_CHANCE[GameData.Outcome.VICTORY]), "alone, the odds as ever")
	f[2].data.skills.append("will_not_leave_them")
	b.mech.handler_fell(f[1], f[3])
	_check(is_equal_approx(b.survive_chance(f[1].data, GameData.Outcome.VICTORY), minf(1.0, GameData.SURVIVE_CHANCE[GameData.Outcome.VICTORY] + GameData.LEAVE_CHANCE)), "with a dog beside them, better")
	# Drill.
	f = field.call("war_dog", Vector2i(6, 7), Vector2i(12, 7))
	b = f[0]
	_check(not b.turn_queue.has(f[2]), "loosed, it waits for the next round")
	b.mech.call_to_heel(f[1])
	f[2].data.skills.append_array(["loosed_running", "knows_the_word", "low_to_the_ground"])
	b.mech.unleash(f[1], Vector2i(6, 7))
	_check(b.turn_queue.has(f[2]) and b.turn_queue[0] == f[2], "loosed running: it is next")
	b.turn_queue.erase(f[2])
	f[2].acted_round = b.round_number
	b.mech.call_to_heel(f[1])
	b.mech.unleash(f[1], Vector2i(6, 7))
	_check(not b.turn_queue.has(f[2]), "... never twice in a round")
	_check(b.action_cooldown(f[2], "fetch") == 1 and b.action_cooldown(f[2], "worry_the_heels") == 1, "knows the word: a turn sooner, never none")
	_check(hits.call(b, f[3], f[2], true) == {"low_to_the_ground": -GameData.GROUND_LESS} and hits.call(b, f[3], f[2]).is_empty(), "low to the ground, for shots")
	# The war dog's.
	f = field.call("war_dog", Vector2i(7, 6), Vector2i(7, 5))
	b = f[0]
	_check(hits.call(b, f[3], f[1])["underfoot"] == -GameData.UNDERFOOT_LESS, "underfoot")
	f[2].data.skills.append_array(["in_everybodys_way", "nips_to_the_bone", "soft_mouth", "cold_nose"])
	_check(hits.call(b, f[3], f[1])["underfoot"] == -GameData.UNDERFOOT_MORE, "in everybody's way")
	_check(b.damage_range(f[2], f[3], "worry_the_heels") == b.damage_range(f[2], f[3], "bite") and b.ability_ap(f[2], "fetch") == 2, "nips to the bone; a soft mouth")
	f[1].fatigue = 0
	f[1].set_morale(GameData.Morale.STEADY)
	_check(not b.can_use_ability(f[2], "cold_nose"), "nobody needs its nose")
	f[1].set_morale(GameData.Morale.SHAKEN)
	f[1].fatigue = 40
	_check(b.ability_targets(f[2], "cold_nose") == [f[1]], "shaken and tired")
	b.mech.cold_nose(f[2], f[1])
	_check(f[1].morale == GameData.Morale.STEADY and f[1].fatigue == 40 - GameData.NOSE_FATIGUE, "a cold nose")
	# The mastiff's.
	f = field.call("bull_mastiff", Vector2i(8, 6), Vector2i(9, 6))
	b = f[0]
	f[2].data.skills.append_array(["shakes_the_arm", "jaws_of_the_pit", "wide_as_a_door", "bull_baiter", "drag_him_out"])
	_check(not b.can_use_ability(f[2], "drag_him_out"), "nobody held, nobody dragged")
	b.mech.grip(f[2], f[3])
	_check(hits.call(b, f[3], f[1])["dead_weight"] == -GameData.ARM_LESS_MORE, "jaws of the pit")
	f[3].data.hp = 10
	b.mech.shake_held(f[3])
	_check(f[3].data.hp == 6, "shaken by the arm: 4 Health")
	b.mech.shake_held(f[3])
	b.mech.shake_held(f[3])
	_check(f[3].data.hp == 1, "... never the last one")
	_check(b.action_cooldown(f[2], "to_his_knees") == 1 and b.can_use_ability(f[2], "drag_him_out"), "bull-baiter; and somebody to drag")
	b.grid.blocked[Vector2i(7, 6)] = true
	_check(not b.can_use_ability(f[2], "drag_him_out"), "a rock behind it")
	# The elkhound's.
	f = field.call("elkhound", Vector2i(8, 6), Vector2i(9, 6))
	b = f[0]
	b.mech.bay(f[2], f[3])
	_check(hits.call(b, f[1], f[3], true)["bay"] == GameData.BAY_HIT and hits.call(b, f[2], f[3]).is_empty(), "a bay")
	f[2].data.skills.append_array(["voice_of_the_valley", "tells_them_where", "follows_its_voice", "hold_at_bay"])
	b.mech.bay(f[2], f[3])
	_check(hits.call(b, f[1], f[3], true)["bay"] == GameData.BAY_HIT_MORE and hits.call(b, f[2], f[3]) == {"follows_its_voice": GameData.VOICE_HIT} and b.mech.act_range(f[2], "bay") == 9, "a better one, and its own bite surer")
	b.mech.hold_at_bay(f[2], f[3])
	_check(f[3].rooted and hits.call(b, f[3], f[2]) == {"hold_at_bay": -GameData.HELD_OFF_LESS} and hits.call(b, f[3], f[1]).is_empty(), "held at bay: rooted, and unsure of the hound alone")
	# The wolfhound's.
	f = field.call("wolfhound", Vector2i(2, 5), Vector2i(10, 5))
	b = f[0]
	var free: int = b.turn_free_steps(f[2])
	_check(not b.ability_targets(f[2], "run_down").has(f[3]), "too far to run down")
	f[2].data.skills.append_array(["the_long_run", "nothing_outruns_it", "end_of_the_course"])
	_check(b.ability_targets(f[2], "run_down") == [f[3]] and b.turn_free_steps(f[2]) == free + 1, "the long run, and one more free tile")
	f[2].cell = Vector2i(9, 5)
	_check(not b.can_use_ability(f[2], "end_of_the_course"), "no quarry yet")
	b.mech.set_quarry(f[2], f[3])
	for slot in ["chest", "head", "legs", "feet"]:
		f[3].data.set_gear(slot, "")
	_check(b.can_use_ability(f[2], "end_of_the_course") and b.damage_range(f[2], f[3], "end_of_the_course").y > b.damage_range(f[2], f[3], "bite").y, "the end of the course")
	b.round_number += 2
	_check(not b.can_use_ability(f[2], "end_of_the_course"), "... too late")
	# The sheepdog's ruff.
	f = field.call("steppe_sheepdog", Vector2i(8, 6), Vector2i(9, 6))
	b = f[0]
	f[2].ruff_round = b.round_number
	f[2].ruff_count = 1
	_check(not b.mech.ruff_ready(f[2]), "one wound halved")
	f[2].data.skills.append("winter_coat")
	_check(b.mech.ruff_ready(f[2]), "a winter coat: two")
	f[2].ruff_count = 2
	_check(not b.mech.ruff_ready(f[2]), "... not three")
	# The hog's.
	f = field.call("war_hog", Vector2i(8, 6), Vector2i(9, 6))
	b = f[0]
	var mate: BattleUnit = put.call(b, Combatant.create("raider", dice, true), GameData.TEAM_ENEMY, Vector2i(9, 7))
	put.call(b, Combatant.create("raider", dice, true), GameData.TEAM_ENEMY, Vector2i(10, 6))
	var armor := f[2].data.total_armor() as int
	f[2].data.skills.append_array(["cured_hide", "no_stopping_it", "ear_splitting", "both_shoulders"])
	_check(b.mech.line_of(f[2], f[3]) == [f[3], mate] and f[2].data.total_armor() == armor + 12, "rake the line: him and who stands beside him; a cured hide")
	_check(b.ability_ap(f[2], "shoulder_a_gap") == 4 and b.action_cooldown(f[2], "shoulder_a_gap") == 1, "no stopping it")
	var wolf: BattleUnit = put.call(b, Combatant.create("wolf", dice, true), GameData.TEAM_ENEMY, Vector2i(8, 1))
	_check(b.mech.beasts_near(f[2]) == [wolf], "ear-splitting, five tiles off")
	# The caracal's.
	f = field.call("caracal", Vector2i(7, 6), Vector2i(12, 6))
	b = f[0]
	f[2].data.skills.append_array(["nine_lives", "flown_at_birds", "both_paws"])
	f[2].data.hp = 9
	_check(b._propped(f[2], 30) == 8 and b._propped(f[2], 30) == 30, "nine lives, once")
	_check(b.mech.act_range(f[2], "over_their_heads") == 4, "flown at birds")
	f[2].swatting = true
	_check(b.mech.swatter(f[1]) == f[2] and b.mech.swatter(f[2]) == f[2] and b.hit_chance(f[3], f[1], f[3].cell, Battle.NO_CELL) >= 0, "it watches the sky for both")
	b.mech.swat(f[1], f[3])
	_check(b.mech.swatter(f[1]) == null, "one shot, no more")
	b.fog = true
	b.grid.obstacles[Vector2i(7, 7)] = "tree"
	b.grid.blocked[Vector2i(7, 7)] = true
	b.mech.gone_again(f[2])
	_check(not f[2].low, "it has not learned to vanish")
	f[2].data.skills.append("gone_again")
	b.mech.gone_again(f[2])
	_check(f[2].low == b.grid.cover_beside(f[2].cell) and f[2].low, "gone again")


func _test_breeds() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 431
	var bare := func(kit := "swordsman") -> Combatant:
		var c := Combatant.create(kit, dice, false)
		c.traits = []
		c.skills = []
		c.set_gear("usable", "")
		return c
	var put := func(on: Battle, who: Combatant, team: int, cell: Vector2i) -> BattleUnit:
		var u := BattleUnit.new()
		on.add_child(u)
		u.setup(who, team, cell, on.grid.cell_to_world(cell))
		on.number_of(u)
		on.units.append(u)
		return u
	# A field with one handler and their animal, loosed at "at".
	var field := func(kind: String, at: Vector2i) -> Array:
		var b := _make_battle()
		b.ai = BattleAI.new(b)
		b.round_number = 2
		var c: Combatant = bare.call()
		c.pet = Pets.make(kind, dice)
		var h: BattleUnit = put.call(b, c, GameData.TEAM_PLAYER, Vector2i(6, 6))
		b.mech.unleash(h, Vector2i(6, 7))
		h.pet_unit.cell = at
		h.pet_unit.ap = 9
		return [b, h, h.pet_unit]
	# The leash's gifts, gone once it is loosed.
	var plain: Combatant = bare.call()
	var was := [plain.sight(), plain.current_initiative(), plain.defense(false), plain.defense(true)]
	for row in [["elkhound", 0, Pets.KEEN], ["wolfhound", 1, Pets.QUICK], ["steppe_sheepdog", 2, Pets.SHIELDING], ["steppe_sheepdog", 3, Pets.SHIELDING]]:
		plain.pet = Pets.make(row[0], dice)
		plain.at_heel = true
		var now := [plain.sight(), plain.current_initiative(), plain.defense(false), plain.defense(true)]
		_check(now[row[1]] == was[row[1]] + row[2], "%s on the leash: %s, was %s" % [row[0], now, was])
		plain.at_heel = false
		_check(plain.sight() == was[0] and plain.current_initiative() == was[1] and plain.defense(false) == was[2], "loosed: no gift")
	# The elkhound: bays, noses out, and has no fear of the dead.
	var f: Array = field.call("elkhound", Vector2i(8, 6))
	var b: Battle = f[0]
	var dog: BattleUnit = f[2]
	b.fog = true
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(12, 6))
	var archer: BattleUnit = put.call(b, Combatant.create("archer", dice, false), GameData.TEAM_PLAYER, Vector2i(7, 8))
	b.refresh_fog()
	var shot := b.hit_chance(archer, foe, archer.cell)
	_check(b.ability_targets(dog, "bay") == [foe], "an enemy it sees within six")
	b.mech.bay(dog, foe)
	_check(foe.bayed and b.revealed.get(foe) == "next" and (b.hit_chance(archer, foe, archer.cell) == mini(95, shot + GameData.BAY_HIT)), "bayed at: seen, and shots 10 surer")
	foe.cell = Vector2i(13, 9)
	b.revealed.clear()
	b.grid.obstacles[Vector2i(14, 9)] = "rock"
	foe.low = true
	foe.low_cell = foe.cell
	b.settle_fog()
	dog.cell = Vector2i(10, 7)
	b.mech.nose_down(dog)
	_check(not foe.low and b.side_sees(GameData.TEAM_PLAYER, foe), "nose down: the hidden one is found")
	var dead := _add_unit(b, "skeleton", GameData.TEAM_ENEMY, Vector2i(11, 7))
	dog.data.skills = []
	var tame := b.damage_range(dog, dead)
	dog.data.skills = ["smells_the_grave"]
	_check(b.damage_range(dog, dead).x >= tame.x and b.role_damage(dog, dead) == GameData.GRAVE_DAMAGE and b.role_damage(dog, foe) == 0, "2 more damage to the dead, none to the living")
	# The wolfhound: a run in a line, the quarry turned, two tiles free.
	f = field.call("wolfhound", Vector2i(8, 10))
	b = f[0]
	dog = f[2]
	foe = _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(13, 10))
	_check(b.turn_free_steps(dog) == 2, "long legs: two free tiles")
	_check(b.ability_targets(dog, "run_down") == [foe] and b.mech.run_path(dog, foe, 6).size() == 4, "in line, four tiles to run")
	dog.steps_taken = 4
	var run := b._blow_outcome(dog, foe, 10, "run_down")
	var bite := b._blow_outcome(dog, foe, 14, "bite")
	_check(run == bite, "a damage more a tile")
	foe.set_morale(GameData.Morale.FLEEING)
	run = b._blow_outcome(dog, foe, 10, "run_down")
	bite = b._blow_outcome(dog, foe, 18, "bite")
	_check(run == bite, "twice that to whoever flees")
	foe.set_morale(GameData.Morale.STEADY)
	dog.steps_taken = 0
	dog.cell = Vector2i(12, 10)
	_check(b.mech.turn_cell(dog, foe) == Vector2i(13, 9), "toward its handler, round the hound (%s)" % b.mech.turn_cell(dog, foe))
	b.units.erase(f[1])
	_check(b.mech.turn_cell(dog, foe) == b.push_cell(dog, foe), "with no handler on the field, straight back")
	# The sheepdog: watches over a friend, stands one off, and its ruff.
	f = field.call("steppe_sheepdog", Vector2i(8, 8))
	b = f[0]
	var h: BattleUnit = f[1]
	dog = f[2]
	foe = _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(7, 6))
	_check(b.ability_targets(dog, "watch_over").is_empty(), "nobody to watch over within two")
	dog.cell = Vector2i(6, 8)
	_check(b.ability_targets(dog, "watch_over") == [h], "its handler, two tiles away (the bite itself: battle_input_test)")
	var sure := b.hit_chance(foe, h, foe.cell)
	b.mech.stand_off(dog, foe)
	_check(foe.stood_off == h and b.hit_chance(foe, h, foe.cell) == maxi(5, sure - GameData.STAND_OFF_LESS), "stood off: strikes less surely")
	foe.cell = Vector2i(10, 6)
	foe.ap = 9
	dog.cell = Vector2i(12, 12)
	var flood := b.move_flood(foe, 6)
	_check(not flood.has(Vector2i(7, 6)) and not flood.has(Vector2i(6, 5)) and flood.has(Vector2i(8, 6)), "and cannot step up to its handler")
	dog.data.hp = dog.data.max_hp
	dog.ruff_round = -1
	var first := b._blow_outcome(foe, dog, 30).x
	dog.ruff_round = b.round_number
	dog.ruff_count = 1
	_check(first == ceili(b._blow_outcome(foe, dog, 30).x / 2.0), "a thick ruff: the first wound of a round halved")
	# The war hog: shoulders a gap in a line, squeals, and never loses AP.
	f = field.call("war_hog", Vector2i(8, 10))
	b = f[0]
	h = f[1]
	dog = f[2]
	foe = _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(9, 10))
	var mate := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(9, 11))
	var other := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(9, 9))
	var plan := b.mech.gap_plan(dog, foe)
	_check(plan["mate"] != null and plan["mate_to"].x == 9, "both sides taken: the neighbour goes along")
	b.units.erase(other)
	_check(b.mech.gap_plan(dog, foe) == {"to": Vector2i(9, 9), "mate": null, "mate_to": Battle.NO_CELL}, "one side free: he goes there alone (the shove itself: battle_input_test)")
	b.units.erase(mate)
	b._lose_ap(dog, 3)
	_check(dog.ap_penalty == 0, "lard: no AP lost")
	var wolf := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(11, 10))
	wolf.data.resolve = -300
	_check(b.mech.beasts_near(dog) == [wolf], "the beasts that would hear it")
	for _i in 60:
		if wolf.morale == GameData.Morale.STEADY:
			b.mech.squeal(dog)
	_check(wolf.morale != GameData.Morale.STEADY and foe.morale == GameData.Morale.STEADY, "a squeal: beasts waver, people do not")
	h.leashed = dog.data
	h.data.pet = dog.data
	h.data.at_heel = true
	_check(b.immovable(h), "a hog on the leash: its handler is not pushed")
	# The caracal: over their heads, the hand, and flat beside cover.
	f = field.call("caracal", Vector2i(8, 10))
	b = f[0]
	dog = f[2]
	foe = _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(9, 10))
	var bow := _add_unit(b, "raider_archer", GameData.TEAM_ENEMY, Vector2i(10, 10))
	_check(b.ability_targets(dog, "over_their_heads") == [bow] and b.head_chance(dog, bow, "over_their_heads") == GameData.HEAD_HIT_MELEE + 25, "over whoever is in the way, at the face")
	_check(b.ability_targets(dog, "go_for_the_hand").is_empty(), "no hand of a swordsman's to go for")
	bow.hand_hurt = true
	_check(bow.hand_hurt and b.ammo_reason(bow) != "" and not b.can_attack(bow, f[1], bow.cell), "claws in the hand: no shot")
	var c: Combatant = bare.call()
	c.pet = Pets.make("caracal", dice)
	h = put.call(b, c, GameData.TEAM_PLAYER, Vector2i(3, 3))
	b.fog = true
	var near: int = b.hide_parts(h).map(func(p): return int(p[1])).reduce(func(sum, n): return sum + n, 0)
	h.leashed = null
	c.at_heel = false
	_check(b.hide_parts(h).map(func(p): return int(p[1])).reduce(func(sum, n): return sum + n, 0) == near + 1, "on the leash: its handler seen from a tile nearer")
	h.leashed = c.pet
	b.grid.obstacles[Vector2i(4, 4)] = "rock"
	b.grid.blocked[Vector2i(4, 4)] = true
	b.mech.unleash(h, Vector2i(4, 3))
	_check(h.pet_unit.low, "loosed beside a rock, it lies flat")
	# Collars and coats.
	var pet := Pets.make("bull_mastiff", dice)
	var armor := pet.total_armor()
	var guard := pet.defense(false)
	pet.trappings = {"collar": "spiked_collar", "coat": "mail_coat"}
	_check(pet.total_armor() == armor + 38 and pet.defense(false) == guard + 5 and Pets.tip(pet).contains("Mail coat: armor +38"), "a mail coat and a spiked collar")
	_check(not Pets.gear_fits("mail_coat", Pets.make("caracal", dice)) and Pets.gear_fits("mail_coat", Pets.make("war_hog", dice)), "mail for the strong only")
	var u: BattleUnit = put.call(b, pet, GameData.TEAM_PLAYER, Vector2i(15, 3))
	var biter := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(16, 3))
	_check(b.mech.animal_hits(biter, u, biter.cell).has(["spiked_collar", -10]) and not b.mech.animal_hits(foe, u, foe.cell).has(["spiked_collar", -10]), "spikes: a beast bites it less surely, a man strikes as ever")
	var again := Pets.from_dict(JSON.parse_string(JSON.stringify(pet.to_dict())))
	_check(again.trappings == pet.trappings, "saved")
	var d := pet.to_dict()
	d["trappings"] = {"coat": "spiked_collar", "collar": "crown", "hat": "mail_coat"}
	_check(Pets.from_dict(d).trappings.is_empty(), "nonsense in a save is left out")
	for kind in Pets.KINDS:
		_check(Pets.desc(kind) != "" and Pets.leash_text(kind) != "" and Pets.knacks(Pets.make(kind, dice)).all(func(k): return str(k[1]).length() > 30), "%s: told in words" % kind)


## Step 44b: the board grows with the battle, and everybody finds a place on it, in every kind of opening; the lines start as far apart as on
## the small one; the quicker look for whoever lies low finds the same as the plain one.
func _test_big_battles() -> void:
	var least := Vector2i(Battle.MAP_W, Battle.MAP_H)
	_check(BattleGrid.size_for(0, least) == least and BattleGrid.size_for(32, least) == least, "up to 32 fighters: the board as it was")
	_check(BattleGrid.size_for(40, least) == Vector2i(28, 18) and BattleGrid.size_for(60, least) == Vector2i(34, 22)
		and BattleGrid.size_for(80, least) == Vector2i(38, 26) and BattleGrid.size_for(160, least) == Vector2i(54, 36), "40, 60, 80 and 160: larger")
	_check(BattleGrid.size_for(5000, least) == BattleGrid.MOST_TILES, "and never more than a PC can bear")
	var last := least
	for n in range(33, 280):
		var size := BattleGrid.size_for(n, least)
		if size.x < last.x or size.y < last.y or size.x % 2 != 0 or size.y % 2 != 0 or size.x * size.y < n * BattleGrid.TILES_EACH * 0.93:
			_check(false, "%d fighters: a board of %s" % [n, size])
			break
		last = size
	# Lined up: both sides whole, each on a tile of its own, their fronts as far apart as ever.
	for run in [[10, 30, "forest"], [40, 40, "lair"], [80, 80, "settlement"], [5, 80, "hills"], [40, 40, "bog"]]:
		var b := _big_battle(run[0] + run[1], run[2], 440 + run[0])
		b._spawn_army(_crowd(run[0], false), GameData.TEAM_PLAYER)
		b._spawn_army(_crowd(run[1], true), GameData.TEAM_ENEMY)
		_check(b.units.size() == run[0] + run[1] and _stand_apart(b), "%s: everybody has a tile (%d)" % [run, b.units.size()])
		var left := BattleGrid.front_column(b.map_size.x, true)
		_check(BattleGrid.front_column(b.map_size.x, false) - left == BattleGrid.DEPLOY_GAP + (b.map_size.x - 1 - BattleGrid.DEPLOY_GAP) % 2, "%s: the lines as far apart as on the small board" % [run])
		_check(b.units.all(func(u): return (u.cell.x <= left + 1) if u.team == GameData.TEAM_PLAYER else (u.cell.x >= b.map_size.x - 2 - left)), "%s: each on its own side" % [run])
	# On the march, and asleep in camp.
	for run in [[12, 60], [40, 80]]:
		var b := _big_battle(run[0] + run[1], "forest", 450)
		b.ambush = BattleAmbush.new(b)
		b.ambush.march([[_crowd(run[0], false), false]])
		b.ambush.hide(_crowd(run[1], true))
		_check(b.units.size() == run[0] + run[1] and _stand_apart(b), "ambush, %s: everybody has a tile (%d)" % [run, b.units.size()])
		var rows := b.ambush.rows
		_check(absi(rows.x - b.map_size.y / 2) <= 2, "ambush, %s: the column in the middle of the board" % [run])
		var c := _big_battle(run[0] + run[1], "forest", 451)
		c.camp = BattleCamp.new(c)
		var ours := _crowd(run[0], false)
		c.camp.lay_down([[ours, false]], GameData.TEAM_PLAYER, ours.slice(0, NightWatch.quarter(ours.size())))
		c.camp.come_upon([[_crowd(run[1], true), false]], GameData.TEAM_ENEMY)
		_check(c.units.size() == run[0] + run[1] and _stand_apart(c), "camp, %s: everybody has a tile (%d)" % [run, c.units.size()])
	# Whoever lies low: found by the same fighters as when each is asked in full.
	var f := _big_battle(60, "forest", 460)
	f._spawn_army(_crowd(30, false), GameData.TEAM_PLAYER)
	f._spawn_army(_crowd(30, true), GameData.TEAM_ENEMY)
	f.fog = true
	var same := true
	var found := 0
	var dice := RandomNumberGenerator.new()
	dice.seed = 44
	for round in 30:
		for u in f.units:  # anywhere, near each other
			u.cell = Vector2i(dice.randi_range(8, 20), dice.randi_range(4, 16))
			u.low = dice.randf() < 0.5
		for u in f.units:
			var team := GameData.TEAM_ENEMY if u.team == GameData.TEAM_PLAYER else GameData.TEAM_PLAYER
			var plain := f.units.any(func(o): return o.team == team and o.is_alive() and f.sees_unit(o, u))
			same = same and f._found_by(team, u) == plain
			found += 1 if plain else 0
	_check(same and found > 100 and found < 1700, "whoever lies low is found by the same eyes (%d of 1800)" % found)


func _big_battle(fighters: int, kind: String, seed_value: int) -> Battle:
	var b := _make_battle()
	b.entities = Node2D.new()
	b.add_child(b.entities)
	b.map_size = BattleGrid.size_for(fighters, Vector2i(Battle.MAP_W, Battle.MAP_H))
	b.rng.seed = seed_value
	b.grid.generate(b.rng, b.map_size.x, b.map_size.y, kind, "temperate")
	return b


func _crowd(count: int, enemies: bool) -> Array:
	var kits: Array = ["raider", "raider_archer", "thug"] if enemies else ["swordsman", "archer", "spearman"]
	return range(count).map(func(i): return Combatant.create(kits[i % 3], _rng, enemies))


func _stand_apart(b: Battle) -> bool:
	var taken := {}
	for u in b.units:
		if not b.grid.in_bounds(u.cell) or b.grid.blocked.has(u.cell) or taken.has(u.cell):
			return false
		taken[u.cell] = true
	return true


## Settlements that like the company send their militia (Allies, Game.militia_town).
func _test_militia() -> void:
	Game.debug_seed = 21
	Game.new_campaign()
	var w := Game.world
	var town: Town = null
	for t in w.towns:
		if t.kind == "town" or t.kind == "city":
			town = t
			break
	_check(town != null, "the world has a town")
	if town == null:
		return
	var at_gate := w.cell_center(town.cell) + Vector2(WorldState.TILE, 0)
	Game.town_rep = {}
	_check(Game.militia_town(at_gate) == null, "a Neutral settlement sends nobody")
	Game.town_rep[town.id] = 10
	_check(Game.militia_town(at_gate) == town, "a settlement that likes the company sends its militia")
	var far := w.cell_center(town.cell) + Vector2(WorldState.TILE * 3.0 * Allies.MILITIA_RANGE + 8.0, 0)
	_check(Game.militia_town(far) != town, "more than a league from its walls, it sends nobody")
	Game.town_rep[town.id] = -40
	_check(Game.militia_town(at_gate) == null, "a Hostile settlement sends nobody")
	Game.town_rep[town.id] = 30

	w.player_pos = at_gate
	var state := Game.rng.state
	var battle := {"battle_seed": 77}
	Game._add_militia(battle)
	var again := {"battle_seed": 77}
	Game._add_militia(again)
	_check(Game.rng.state == state, "the militia's races do not move the campaign's dice")
	_check(battle.get("allies", []).size() == Allies.militia_classes(town.kind).size()
		and battle["allies_kind"] == "militia" and battle["allies_from"] == town.display_name,
		"the battle gets the town's militia (%s)" % [battle.get("allies", [])])
	_check(battle["allies"] == again["allies"], "the same battle gets the same militia")
	_check(battle["allies"].all(func(a): return GameData.KITS.has(a["class"]) and GameData.RACES.has(a["race"])),
		"each militiaman has a class and a race")
	_check(Allies.militia_kind("castle") == "men_at_arms" and Allies.militia_classes("castle").has("man_at_arms")
		and Allies.militia_classes("village").size() == 2 and Allies.militia_classes("city").size() == 4,
		"villages send 2, cities 4, castles their men-at-arms")
	_check(Allies.will_join_text("militia", "Ashford") == "The militia of Ashford will fight beside the company."
		and Allies.will_join_text("men_at_arms", "Ashford").begins_with("The men-at-arms of Ashford"),
		"the encounter windows say who will fight beside the company")

	# After the fight: the journal tells the militia's losses.
	var party: EnemyParty = w.parties[0]
	Game.pending_battle = _pending_for(party)
	Game.pending_battle.merge(battle)
	Game.finish_battle(GameData.Outcome.VICTORY, {"allies_fallen": 2}, false)
	_check(Game.log_lines.any(func(l): return l.contains("The militia of %s lost 2 of their own." % town.display_name)),
		"the journal tells how many of the militia fell")
	Game.town_rep = {}


func _pending_for(party: EnemyParty) -> Dictionary:
	return {"party_id": party.id, "party_name": party.display_name, "enemies": party.army.duplicate(),
		"tier": party.tier, "terrain": "field", "loot": 77, "battle_seed": 1}


func _test_campaign_results() -> void:
	Game.debug_seed = 21
	Game.new_campaign()
	var party: EnemyParty = Game.world.parties[0]
	var gold := Game.gold
	var dead: Combatant = Game.company[0]
	var hurt: Combatant = Game.company[1]
	var size := Game.company.size()
	dead.hp = 0
	hurt.hp = 1
	hurt.add_random_injury(_rng)
	party.mode = EnemyParty.Mode.CHASE
	Game.pending_battle = _pending_for(party)
	Game.finish_battle(GameData.Outcome.RETREAT, {"enemies_left": ["raider", "does_not_exist"], "injured": [hurt.display_name]}, false)
	_check(Game.company.size() == size - 1 and not Game.company.has(dead) and Game.company.has(hurt), "retreat: the dead leave, the wounded stay")
	_check(Game.world.party_by_id(party.id) == party and party.army == ["raider"], "retreat: the warband stays on the map with only whoever is left")
	_check(party.mode == EnemyParty.Mode.IDLE and Game.encounter_grace >= Game.RETREAT_GRACE, "retreat: the warband stops and there is time to get away")
	_check(Game.gold == gold and Game.battles_won == 0 and Game.pending_battle.is_empty(), "retreat: no loot and no victory")
	var logged := Game.log_lines.any(func(l): return l.contains("carried off alive") and l.contains(hurt.display_name))
	_check(logged, "the log tells who was rescued wounded")

	# Saves keep the injuries.
	var data := Game.to_save_dict()
	Game.apply_save_dict(JSON.parse_string(JSON.stringify(data)))
	var reloaded: Combatant = null
	for m in Game.company:
		if m.display_name == hurt.display_name:
			reloaded = m
	_check(reloaded != null and reloaded.injuries.size() == 1, "the injury is still there after loading")

	# Time heals (camping, twice as fast).
	reloaded.injuries[0]["days_left"] = 1.0
	Game.advance_time(0.6, true)
	_check(reloaded.injuries.is_empty(), "camping, 0.6 day counts as 1.2 days for the injury")
	_check(Game.log_lines[-1].contains("recovered") or Game.log_lines.any(func(l): return l.contains("recovered")), "the log says when someone heals")

	var party2: EnemyParty = Game.world.parties[0]
	Game.pending_battle = _pending_for(party2)
	gold = Game.gold
	Game.finish_battle(GameData.Outcome.VICTORY, {}, false)
	_check(Game.world.party_by_id(party2.id) == null and Game.gold == gold + 77 and Game.battles_won == 1, "victory: the warband vanishes and the loot comes in")


## Step 7d: heavy blows, each man's deeds for the end window, and names in the log as links to their unit.
func _test_feedback() -> void:
	var b := _make_battle()
	var merc := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(3, 3))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(4, 3))
	_check(b.is_heavy_blow(foe, 12) and not b.is_heavy_blow(foe, 11),
		"a heavy blow takes 30% of the full health or more (12 of 40 is, 11 is not)")

	_check(b.deeds_of(merc.data) == {"dealt": 0, "kills": 0, "taken": 0}, "no deeds yet: zeros")
	b._add_deed(merc.data, "dealt", 9)
	b._add_deed(merc.data, "dealt", 4)
	b._add_deed(merc.data, "kills", 1)
	b._add_deed(foe.data, "taken", 13)
	_check(b.deeds_of(merc.data) == {"dealt": 13, "kills": 1, "taken": 0}, "deeds add up")
	_check(b.deeds_of(foe.data)["taken"] == 13, "damage taken is kept for the one struck")

	var link := b._name_bb(foe)
	_check(link.begins_with("[url=unit:%d]" % foe.get_instance_id()) and link.contains(foe.data.display_name),
		"a name in the log is a link to its unit")
	_check(BattleHUD.log_unit("unit:%d" % foe.get_instance_id()) == foe, "the link leads back to the unit")
	_check(BattleHUD.log_unit("unit:0") == null and BattleHUD.log_unit("http://x") == null,
		"anything else leads nowhere")
	_check(BattleHUD._strip_bbcode(link) == foe.data.display_name, "the console log prints the bare name")


## Step 16a: painted pieces scattered over the field: the same seed gives the same pieces, none covers a blocked
## tile or another piece or spills off the board, features stay out of the deployment columns, unused pieces never
## show, the snow and desert draw on their own sets, and scattering does not touch the battle's own random numbers.
## Every generated field leaves the melee a way through: at least MIN_LANES lanes sharing no tile cross it, so one
## enemy in a gap can't shut a side out (a bug report: a field only the archers could fight on).
func _test_battle_lanes() -> void:
	var g := BattleGrid.new()
	g.width = Battle.MAP_W
	g.height = Battle.MAP_H
	for y in g.height:
		if y != 3:
			g.blocked[Vector2i(5, y)] = true
	_check(g._all_connected() and g.lanes_across(9) == 1, "a wall with one gap: connected, but one lane only")
	g.blocked.erase(Vector2i(5, 6))
	_check(g.lanes_across(9) == 2, "two gaps, two lanes")
	g.blocked.clear()
	_check(g.lanes_across(99) == Battle.MAP_H, "an open field: a lane on every row")
	var worst := 99
	for kind in ["field", "forest", "hills", "lair", "settlement"]:
		for seed in 60:
			var rng := RandomNumberGenerator.new()
			rng.seed = 1000 + seed
			var f := BattleGrid.new()
			f.generate(rng, Battle.MAP_W, Battle.MAP_H, kind, "temperate")
			worst = mini(worst, f.lanes_across(99) if f._all_connected() else 0)
			f.free()
	g.free()
	_check(worst >= BattleGrid.min_lanes(Battle.MAP_H), "300 fields of every kind: at least %d lanes across each (fewest %d)" % [BattleGrid.min_lanes(Battle.MAP_H), worst])
	# Step 34-0: the bigger board's numbers, and the deploying columns kept clear.
	_check(Battle.MAP_W == 24 and Battle.MAP_H == 16, "the board is 24 by 16")
	_check(BattleGrid.front_column(24, true) == 6 and BattleGrid.front_column(24, false) == 17 and BattleGrid.front_column(12, true) == 1 \
		and BattleGrid.front_column(12, false) == 10, "the front lines stand 11 apart (columns 6 and 17); on a 12-wide board, the old edges")
	_check(BattleGrid.deploy_columns(24) == [5, 6, 17, 18] and BattleGrid.min_lanes(16) == 6 and is_equal_approx(BattleGrid.obstacle_scale(24, 16), 5.0)
		and is_equal_approx(BattleGrid.obstacle_scale(12, 8), 1.0), "the clear columns, six lanes on 16 rows, five times the old obstacles")
	var clear_ok := true
	var crowd_ok := true
	for kind in ["field", "forest", "lair"]:
		var rng := RandomNumberGenerator.new()
		rng.seed = 77
		var f := BattleGrid.new()
		f.generate(rng, Battle.MAP_W, Battle.MAP_H, kind, "temperate")
		for c in f.blocked:
			clear_ok = clear_ok and not BattleGrid.deploy_columns(Battle.MAP_W).has(c.x)
		crowd_ok = crowd_ok and f.obstacles.size() >= (25 if kind == "field" else 50)
		f.free()
	_check(clear_ok, "no tree or rock on either side's front and back columns")
	_check(crowd_ok, "the bigger board is as crowded as the old (a field 25 obstacles or more, a forest or lair 50)")


func _test_battle_pieces() -> void:
	var available := BattleGrid.pieces_of("temperate")
	_check(available.size() >= 9, "the temperate pieces are imported (%d)" % available.size())
	_check(available.size() >= 25, "the second temperate set is imported too (%d pieces)" % available.size())
	var total := 0
	var grass_fields := 0
	var kinds := {}
	for seed in [3, 5, 8, 13, 21, 34]:
		var rng := RandomNumberGenerator.new()
		rng.seed = seed
		var g := BattleGrid.new()
		g.generate(rng, Battle.MAP_W, Battle.MAP_H, "field", "temperate")
		var state := rng.state
		g.scatter_pieces("field", 777 + seed)
		var again: Array = g.pieces.map(func(p): return [p["name"], p["pos"], p["flip"]])
		g.scatter_pieces("field", 777 + seed)
		_check(again == g.pieces.map(func(p): return [p["name"], p["pos"], p["flip"]]), "seed %d: the same seed, the same pieces" % seed)
		_check(rng.state == state, "seed %d: scattering leaves the battle's random numbers alone" % seed)
		var board := Rect2(0, 0, g.width * BattleGrid.TILE, g.height * BattleGrid.TILE)
		var ok := true
		for i in g.pieces.size():
			var p: Dictionary = g.pieces[i]
			var r := Rect2(p["pos"], p["texture"].get_size() * BattleGrid.PIECE_SCALE)
			var kind := str(available[p["name"]]["kind"])
			kinds[kind] = true
			ok = ok and board.encloses(r) and kind != "unused"
			for b in g.blocked:
				ok = ok and not r.intersects(g.cell_rect(b))
			for j in range(i + 1, g.pieces.size()):
				ok = ok and not r.intersects(Rect2(g.pieces[j]["pos"], g.pieces[j]["texture"].get_size() * BattleGrid.PIECE_SCALE))
			if kind == "feature":
				var col := int((r.position.x + r.size.x / 2.0) / BattleGrid.TILE)
				ok = ok and col >= 1 and col <= g.width - 2 and not BattleGrid.deploy_columns(g.width).has(col)  # step 34-0
		_check(ok, "seed %d: on the board, off blocked tiles and other pieces, features in the middle" % seed)
		total += g.pieces.size()
		var grass := g.pieces.filter(func(p): return str(available[p["name"]]["kind"]) == "grass").size()
		if grass >= int(round(g.width * g.height * BattleGrid.GRASS_PIECES_PER_TILE)):
			grass_fields += 1
		g.free()
	_check(total >= 12 and kinds.has("road") and kinds.has("grass") and kinds.has("feature"),
		"six fields get pieces of every kind (%d in all)" % total)
	_check(grass_fields >= 5, "the scatter keeps trying until a field has its share of grass pieces (%d of 6 fields)" % grass_fields)
	# Step 16b: the snow and the desert have their own sets, of every kind, and draw only from them.
	for climate in ["snow", "desert"]:
		var own := BattleGrid.pieces_of(climate)
		var seen := {}
		var count := 0
		for seed in [3, 5, 8, 13]:
			var g2 := BattleGrid.new()
			var r2 := RandomNumberGenerator.new()
			r2.seed = seed
			g2.generate(r2, Battle.MAP_W, Battle.MAP_H, "field", climate)
			for p in g2.pieces:
				count += 1
				if own.has(p["name"]) and str(p["texture"].resource_path).contains("/%s/" % climate):
					seen[str(own[p["name"]]["kind"])] = true
				else:
					seen["foreign"] = true
			g2.free()
		_check(own.size() >= 10 and count >= 8 and seen.has("road") and seen.has("grass") and seen.has("feature")
			and not seen.has("foreign"), "%s: its own pieces, of every kind (%d on four fields)" % [climate, count])
	# Step 16c: the forest, the hills and a settlement mix in their own set; a lair's features are its faction's own.
	for kind in ["forest", "hills", "settlement"]:
		var from_own := 0
		for seed in [3, 5, 8, 13]:
			var g3 := BattleGrid.new()
			var r3 := RandomNumberGenerator.new()
			r3.seed = seed
			g3.generate(r3, Battle.MAP_W, Battle.MAP_H, kind, "temperate")
			from_own += g3.pieces.filter(func(p): return p["set"] == kind).size()
			g3.free()
		_check(BattleGrid.field_set(kind) == kind and from_own >= 4, "%s: its own pieces mixed in (%d on four fields)" % [kind, from_own])
	for faction in GameData.FACTIONS:
		var set_id := BattleGrid.field_set("lair", faction)
		var lair_ok := BattleGrid.pieces_of(set_id).size() >= 2
		var leavings := 0
		for seed in [3, 5, 8, 13]:
			var g4 := BattleGrid.new()
			var r4 := RandomNumberGenerator.new()
			r4.seed = seed
			g4.generate(r4, Battle.MAP_W, Battle.MAP_H, "lair", "snow", faction)
			for p in g4.pieces:
				var info: Dictionary = BattleGrid.pieces_of(p["set"])[p["name"]]
				lair_ok = lair_ok and str(info["kind"]) != "unused"
				if str(info["kind"]) == "feature":
					lair_ok = lair_ok and p["set"] == set_id
				if p["set"] == set_id:
					leavings += 1
			g4.free()
		_check(lair_ok and leavings >= 4, "%s lair: its own leavings and no other features (%d on four fields)" % [faction, leavings])
	_check(BattleGrid.field_set("field") == "" and BattleGrid.field_set("lair") == "", "an open field, or a lair of no faction, has no set of its own")


## Step 17d: the AI weighs every action like a blow, per AP: a mace dazes, an axe hooks a big shield, a war axe
## swings round at two, a waiting cooldown sends it back to the plain blow; with AP left it takes the stance that pays.
func _test_ai_actions() -> void:
	var b := _make_battle()
	var ai := BattleAI.new(b)
	var foe := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 3))
	foe.data.set_gear("left_hand", "")
	foe.data.set_gear("right_hand", "sword")
	var mace := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(6, 3))
	mace.data.set_gear("left_hand", "")
	mace.data.set_gear("right_hand", "club")
	mace.ap = mace.data.max_ap
	var pick := ai.best_action(mace)
	_check(pick.size() == 2 and pick[0] == "daze" and pick[1] == foe, "a club dazes rather than bashes (%s)" % str(pick.slice(0, 1)))
	mace.cooldowns["daze"] = 2
	pick = ai.best_action(mace)
	_check(pick.size() == 2 and pick[0] == "bash", "the daze waiting out its cooldown: the plain bash")
	mace.cooldowns.clear()
	_check(ai.action_score(mace, foe, "daze") > ai.action_score(mace, foe, "bash"), "a daze is worth more than the blow alone")

	# An axe against a big shield hooks it.
	foe.data.set_gear("left_hand", "reinforced_shield")
	mace.data.set_gear("right_hand", "axe")
	pick = ai.best_action(mace)
	_check(pick.size() == 2 and pick[0] == "hook_shield", "an axe hooks a reinforced shield aside (%s)" % str(pick.slice(0, 1)))
	foe.data.set_gear("left_hand", "")

	# A war axe with two enemies next to it swings round.
	var other := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(6, 4))
	mace.data.set_gear("right_hand", "war_axe")
	pick = ai.best_action(mace)
	_check(pick.size() == 2 and pick[0] == "roundhouse" and pick[1] == null, "a war axe between two enemies swings round (%s)" % str(pick.slice(0, 1)))
	other.cell = Vector2i(9, 7)
	pick = ai.best_action(mace)
	_check(pick.size() == 2 and pick[0] == "downward_strike", "with one enemy beside it: the plain strike (%s)" % str(pick.slice(0, 1)))

	# Not enough AP for anything: nothing.
	mace.ap = 1
	_check(ai.best_action(mace).is_empty(), "no AP, no action")

	# Stances: a spear with melee enemies coming levels the spearwall; a sword parries; a shield walls up when
	# arrows are about.
	var spear := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(2, 6))
	spear.data.set_gear("left_hand", "")
	spear.data.set_gear("right_hand", "spear")
	spear.ap = spear.data.max_ap
	foe.cell = Vector2i(2, 2)  # 4 tiles away, out of the spear's reach
	_check(ai.take_stance(spear) == "spearwall", "a spearman with an enemy coming levels the spearwall")
	spear.data.set_gear("right_hand", "sword")
	_check(ai.take_stance(spear) == "parry", "a swordsman, no archers about: parry")
	spear.data.set_gear("left_hand", "wooden_shield")
	other.data.set_gear("left_hand", "")
	other.data.set_gear("right_hand", "bow")
	_check(ai.take_stance(spear) == "shield_wall", "with an archer about, the shield wall (it counts against arrows)")
	foe.cell = Vector2i(9, 0)
	other.cell = Vector2i(9, 9)
	_check(ai.take_stance(spear) == "", "nobody near: no stance")
	spear.ap = 1
	_check(ai.take_stance(spear) == "", "no AP left: no stance")


## Step 16d: blood where blows land (capped, off blocked tiles, more after a heavy blow, the battle's rolls
## untouched) and the fallen's weapon on the ground, out of the hand (but still theirs); beasts drop nothing.
func _test_battle_marks() -> void:
	var g := BattleGrid.new()
	var r := RandomNumberGenerator.new()
	r.seed = 21
	g.generate(r, Battle.MAP_W, Battle.MAP_H, "field", "temperate")
	var open: Vector2i = g.terrain.keys().filter(func(c): return not g.blocked.has(c))[0]
	var state := r.state
	for i in 7:
		g.add_blood(open)
	_check(g.marks.size() == BattleGrid.BLOOD_PER_CELL and r.state == state,
		"blood on a tile stops at %d spatters, and the battle's rolls are untouched" % BattleGrid.BLOOD_PER_CELL)
	var drops: Array = g.marks[0]["drops"]
	var near := drops.all(func(d): return d[0].distance_to(g.cell_rect(open).get_center()) < 60.0 and d[1] >= 1.0)
	_check(drops.size() >= 5 and near, "a spatter is a handful of drops thrown around the tile")
	if not g.blocked.is_empty():
		g.add_blood(g.blocked.keys()[0])
		_check(g.marks.size() == BattleGrid.BLOOD_PER_CELL, "no blood on a blocked tile")
	var g2 := BattleGrid.new()
	var r2 := RandomNumberGenerator.new()
	r2.seed = 21
	g2.generate(r2, Battle.MAP_W, Battle.MAP_H, "field", "temperate")
	g2.add_blood(open)
	_check(str(g2.marks[0]["drops"]) == str(drops), "same field, same blood")
	g2.add_blood(open, true)
	_check(g2.marks[1]["drops"].size() > 7, "a heavy blow throws more drops")
	g.free()
	g2.free()

	var b := _make_battle()
	var merc := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(3, 3))
	var sword := merc.data.gear("right_hand")
	var before = merc._anims["idle"]["texture"] if merc._anims.has("idle") else null
	var tex := merc.drop_weapon()
	_check(sword != "" and tex != null and merc.data.gear("right_hand") == sword,
		"the fallen drop their weapon's picture, and keep the weapon itself")
	_check(before != null and merc._anims["idle"]["texture"] != before, "the body no longer holds it")
	b.grid.terrain[Vector2i(3, 3)] = "grass"
	b.grid.add_dropped(Vector2i(3, 3), tex, 2.0, 1.0)
	var m: Dictionary = b.grid.marks[-1]
	_check(m["kind"] == "weapon" and m["pos"].x > b.grid.cell_rect(Vector2i(3, 3)).get_center().x,
		"it lies beside the body, ahead of where they faced")
	var wolf := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(5, 3))
	_check(wolf.drop_weapon() == null, "a beast has nothing to drop")


## Step 10e: a blow leans towards the target; the fallen lie where they fell, under the living, and bleed (not
## the undead nor the wagon); a fallen VIP is still found.
func _test_attack_and_fall() -> void:
	_check(BattleUnit.lean_towards(1.0, -1.0) > 0.0 and BattleUnit.lean_towards(-0.9, 1.0) < 0.0,
		"a blow leans towards the target's side, whichever way the figure faced")
	_check(BattleUnit.lean_towards(0.0, -1.0) < 0.0 and BattleUnit.lean_towards(0.05, 1.0) > 0.0,
		"a target straight above or below: it leans the way it faces")
	var b := _make_battle()
	b.entities = Node2D.new()
	b.add_child(b.entities)
	b.corpses = Node2D.new()
	b.add_child(b.corpses)
	var merc := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(3, 3))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(4, 3))
	for u in [merc, foe]:
		u.reparent(b.entities)
	b.turn_queue = [merc, foe]
	foe.vip = true
	foe.data.hp = 0
	b.lay_down(foe)
	_check(foe.get_parent() == b.corpses and not b.units.has(foe) and not b.turn_queue.has(foe),
		"the fallen leave the field and the turn order, their body in the corpses layer")
	_check(b.vip_unit_any() == foe, "a fallen VIP is still found")
	_check(foe.bleeds() and absf(foe.fall_angle()) == PI / 2.0, "a man bleeds and lies flat")
	_check(signf(foe.fall_angle()) == (1.0 if foe.sprite.scale.x < 0.0 else -1.0), "he falls on his back, away from the way he faced")
	merc.data.traits.append("undead")
	_check(not merc.bleeds(), "the undead do not bleed")
	# Step 23d: a figure with a bite and a death of its own (the dire wolf) plays them; the others lunge and topple.
	var dire := _add_unit(b, "dire_wolf", GameData.TEAM_ENEMY, Vector2i(6, 3))
	dire.lunge(merc.position)  # (not awaited: the clip starts at once)
	_check(dire.anim == "attack", "a dire wolf bites with its own clip")
	var raider := _add_unit(b, "goblin_skirmisher", GameData.TEAM_ENEMY, Vector2i(6, 5))  # goblins have no Gemini clips yet (step 25)
	raider.lunge(merc.position)
	_check(raider.anim != "attack", "a goblin has none yet: he lunges")
	dire.data.hp = 0
	dire.play_death()
	_check(dire.anim == "death" and is_zero_approx(dire.sprite.rotation), "a dire wolf dies with its own clip, not toppled over")
	dire._process(5.0)
	_check(dire.anim == "death" and dire.sprite.frame == dire.sprite.hframes - 1, "... and lies on its last frame")
	# 2026-12-25: so do the centaurs, killed in their sleep too: nothing of the picture stays folded away.
	var runner := BattleUnit.new()
	b.add_child(runner)
	runner.setup(Combatant.create("spearman", RandomNumberGenerator.new(), true, "centaur"), GameData.TEAM_ENEMY, Vector2i(7, 5), Vector2.ZERO)
	runner.set_asleep(true)
	_check(runner.horse_bodied() and runner.sprite.region_enabled, "a centaur asleep lies on his belly")
	runner.data.hp = 0
	runner.play_death()
	_check(runner.anim == "death" and is_zero_approx(runner.sprite.rotation) and not runner.sprite.region_enabled, "killed in his sleep he falls with his own clip, the whole picture of it")
	runner._process(5.0)
	_check(runner.sprite.hframes == 12 and runner.sprite.frame == 11, "... and lies on its last frame")
	runner.free()
	var spitter := _add_unit(b, "spitting_spider", GameData.TEAM_ENEMY, Vector2i(7, 3))
	spitter.play_shot()
	_check(spitter.anim == "attack", "a spitting spider rears up to spit before the glob flies")
	raider.play_shot()
	_check(raider.anim != "attack", "... and shoots at once")
	_test_beast_actions(b, merc)
	_test_sheet_b_poses(b)


## Step 37: a beast's own action plays its own clip (painted in Gemini, tools/cut_beast_actions.gd), comes back to the
## idle by itself, and the health bar stays; a look whose clip is not painted yet plays its plain bite.
## Step 46a: the neck between a body and a head: it begins and ends where it should, goes without a gap, grows thinner, and is there wherever the head goes.
func _test_necks() -> void:
	for to in [Vector2(-90, 10), Vector2(-20, -60), Vector2(-60, 90), Vector2(70, 20), Vector2(0, -40)]:
		var way := NeckArt.way(Vector2.ZERO, to)
		_check(way[0] == Vector2.ZERO and way[-1].distance_to(to) <= NeckArt.STEP + 0.5, "a neck to %s arrives" % to)
		_check(range(1, way.size()).all(func(i): return way[i].distance_to(way[i - 1]) < NeckArt.STEP + 2.0), "... with no gap in it")
		var neck := NeckArt.draw(Vector2.ZERO, to)
		var img: Image = neck["image"]
		var corner: Vector2i = neck["at"]
		_check(way.duplicate().size() > 4 and range(way.size()).all(func(i): return img.get_pixelv(Vector2i(way[i].round()) - corner).a > 0.5), "... and hide all the way")
	_check(NeckArt.THICK.x > NeckArt.THICK.y, "thinner behind the head than at the shoulders")
	_check(NeckArt.way(Vector2.ZERO, Vector2(-90, 10), 1.0) != NeckArt.way(Vector2.ZERO, Vector2(-90, 10), -1.0), "it sways")


## Step 41j: the pond: who can be dragged under and what it costs, the way through the water, the sluice, the hands that do not open, the blade that a waterlogged body feels.
func _test_pond() -> void:
	var b := _make_battle()
	for c in [Vector2i(5, 4), Vector2i(10, 6)]:
		b.grid.blocked[c] = true
		b.grid.obstacles[c] = "pool"
	var man := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(5, 5))
	var dry := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(7, 5))
	var master := _add_unit(b, "pond_master", GameData.TEAM_ENEMY, Vector2i(6, 5))
	var dead := _add_unit(b, "drowned_man", GameData.TEAM_ENEMY, Vector2i(8, 5))
	for u in [master, dead]:
		u.data.skills = GameData.KITS[u.data.kit_id]["skills"].duplicate()
	_check(b.ability_targets(master, "drag_under") == [man], "only whoever has water beside them can be dragged under")
	_check(not b.mech.can_drown(dead) and b.mech.by_water(Vector2i(9, 6)) and not b.mech.by_water(dry.cell), "the dead do not drown; water is water from the next tile")
	man.frozen = true
	_check(b.ability_targets(master, "drag_under").is_empty(), "nor somebody who has just come up")
	man.frozen = false
	_check(b.mech.swim_cells(master).is_empty(), "from dry ground he cannot dive")
	master.cell = Vector2i(4, 4)
	var ways := b.mech.swim_cells(master)
	_check(ways.has(Vector2i(10, 5)) and ways.has(Vector2i(6, 4)) and not ways.has(Vector2i(8, 3)), "through one water and out of another")
	master.data.hp = 20
	b.mech.drink_in(master)
	_check(master.data.hp == 20 + GameData.WATER_HEALTH, "the water gives him back 6")
	master.cell = Vector2i(6, 5)
	b.mech.drink_in(master)
	_check(master.data.hp == 20 + GameData.WATER_HEALTH, "... and dry ground nothing")
	b.mech.lay_ground(b.mech.sluice_cells(master), "flood", master.team)
	_check(b.ability_targets(master, "drag_under").size() == 2 and b.mech.slow_cells(dry).has(dry.cell) and not b.mech.slow_cells(master).has(dry.cell), "the sluice brings the water to them, and slows them and not him")
	_check(b.mech.tile_lines(dry.cell, dry.team).size() == 1, "... and the tile says so")
	b.grid.ground.clear()
	# The hands.
	b.mech.grip(dead, dry)
	dead.ap_penalty = 3
	b.mech.check_holds()
	_check(dry.held_by == dead and dry.rooted, "dazed, one of the drowned holds on")
	_check(b.mech.walk_cell(dead, dry) != Battle.NO_CELL and b.mech.to_water(b.mech.walk_cell(dead, dry)) < b.mech.to_water(dead.cell) and b.ability_targets(dead, "pull_to_the_water") == [dry], "... and knows the way to the water")
	dead.cell = Vector2i(11, 2)
	b.mech.check_holds()
	_check(dry.held_by == null and not dry.rooted, "a tile between them sets anybody free")
	dead.ap_penalty = 0
	# Waterlogged: a blade does it whole, a club two thirds.
	dead.cell = Vector2i(8, 5)
	dead.armor_lost = 999
	var harm := {}
	for w in ["sword", "club"]:
		man.data.set_gear("right_hand", w)
		var with := b.damage_range(man, dead, "").y
		dead.data.skills.erase("waterlogged")
		harm[w] = float(with) / b.damage_range(man, dead, "").y
		dead.data.skills.append("waterlogged")
	_check(is_equal_approx(harm["sword"], 1.0) and harm["club"] < 0.75, "a sword cuts it as anybody, a club sinks in (%s)" % harm)


## The third of the birds and of the pond: the shrike, that carries people off and that an arrow brings down; the rusalka, her song, her comb and her wet hair.
func _test_third_kinds() -> void:
	var b := _make_battle()
	var man := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(5, 5))
	var mate := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(4, 5))
	var shrike := _add_unit(b, "bronze_shrike", GameData.TEAM_ENEMY, Vector2i(6, 5))
	shrike.data.skills = GameData.KITS["bronze_shrike"]["skills"].duplicate()
	man.data.set_gear("chest", "gambeson")
	b.current = shrike
	shrike.ap = 9
	_check(shrike.data.can_fly() and b.mech.din_hears(man).is_empty() and not b.actions_of(man).has("make_a_din"), "a shrike flies, and hears no din")
	var plan := b.mech.snatch_plan(shrike, man)
	_check(BattleGrid.manhattan(plan["to"], man.cell) in [2, 3] and BattleGrid.manhattan(plan["to"], mate.cell) == 4 and BattleGrid.manhattan(plan["own"], plan["to"]) == 1, "it sets him down three tiles off, away from his friend (%s)" % plan)
	_check(b.ability_targets(shrike, "snatch_up") == [man], "it can lift a man in a gambeson")
	man.data.set_gear("chest", "full_plate")
	_check(b.ability_targets(shrike, "snatch_up").is_empty(), "... and not one in plate")
	man.data.set_gear("chest", "gambeson")
	shrike.brought_down = true
	_check(not b.can_use_ability(shrike, "snatch_up") and b.ability_block_reason(shrike, "dive") != "", "brought down by an arrow, neither Dive nor Snatch up")
	# The rusalka.
	b = _make_battle()
	b.grid.blocked[Vector2i(9, 5)] = true
	b.grid.obstacles[Vector2i(9, 5)] = "pool"
	man = _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(5, 5))
	var girl := _add_unit(b, "rusalka", GameData.TEAM_ENEMY, Vector2i(9, 4))
	girl.data.skills = GameData.KITS["rusalka"]["skills"].duplicate()
	_check(b.mech.song_way(man) == [Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 5)], "her song walks him three tiles, to the water's edge (%s)" % [b.mech.song_way(man)])
	_check(b.ability_targets(girl, "song_over_the_water") == [man] and b.ability_targets(girl, "comb_the_water") == [man], "she sings to him, and combs the water to his feet")
	b.mech.comb_water(girl, man)
	_check(b.mech.can_drown(man) and b.ability_targets(girl, "comb_the_water").is_empty() and b.ability_targets(girl, "song_over_the_water").is_empty(), "... and there he stands, in it")
	var aim := b.hit_chance(man, girl, man.cell)
	girl.dared.append(man)
	_check(b.hit_chance(man, girl, man.cell) == mini(95, aim + GameData.FIRST_BLOW_LESS), "the first blow at her falters, the second does not (%d)" % aim)
	girl.armor_lost = 999
	var wet := b.damage_range(man, girl, "").y
	girl.cell = Vector2i(2, 1)
	_check(is_equal_approx(roundf(wet * GameData.DRY_SHARE), float(b.damage_range(man, girl, "").y)) or b.damage_range(man, girl, "").y > wet * 1.4, "on dry land she takes half as much again")
	var breath := man.fatigue
	man.ap_penalty = 0
	b.mech.tickle(man)
	_check(man.ap_penalty == GameData.TICKLE_AP and man.fatigue == breath + GameData.TICKLE_FATIGUE, "tickled: 3 AP and 15 breath gone")


## Step 41i: the bronze birds: the rain and what stands in the ground after it, the din and what it stops, the old one's clatter, filth and plumage, the flutter.
func _test_birds() -> void:
	var b := _make_battle()
	var man := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(5, 5))
	var mate := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(5, 6))
	var bird := _add_unit(b, "bronze_bird", GameData.TEAM_ENEMY, Vector2i(8, 5))
	var other := _add_unit(b, "bronze_bird", GameData.TEAM_ENEMY, Vector2i(9, 7))
	var old := _add_unit(b, "old_bronze", GameData.TEAM_ENEMY, Vector2i(11, 5))
	for u in [bird, other, old]:
		u.data.skills = GameData.KITS[u.data.kit_id]["skills"].duplicate()
	b.current = bird
	bird.ap = 9
	_check(bird.data.can_fly() and b.can_use_ability(bird, "bronze_rain") and b.can_use_ability(bird, "take_wing"), "a bird flies, rains and takes wing (%s)" % b.ability_block_reason(bird, "bronze_rain"))
	b.mech.bronze_rain(bird, man.cell)
	_check(man.data.hp in range(36, 39) and mate.data.hp in range(36, 39), "a rain cuts everybody there for 2 to 4 (%d, %d)" % [man.data.hp, mate.data.hp])
	_check(b.mech.ground_for(man, man.cell) == "barbs" and b.mech.slow_cells(man).has(man.cell) and not b.mech.slow_cells(bird).has(man.cell), "... and stands in the ground: slow to walk on, not to fly over")
	var was := man.data.hp
	b.mech.end_on_ground(man, false)
	_check(man.data.hp < was and b.mech.tile_lines(man.cell, man.team).size() == 1, "... and cuts whoever stays")
	man.data.hp = 1
	b.mech.end_on_ground(man, false)
	_check(man.data.hp == 1, "... never to death")
	man.data.hp = 40
	# A wound is what the beak goes for.
	b.grid.ground.clear()
	bird.cell = Vector2i(6, 5)
	_check(b.ability_targets(bird, "pick_the_wound").is_empty(), "nobody is hurt enough to pick at")
	man.data.hp = 15
	_check(b.ability_targets(bird, "pick_the_wound") == [man], "below half their Health: that one")
	man.data.hp = 40
	bird.cell = Vector2i(8, 5)
	# The din: for whoever is near enough, no beast; it startles what hears it.
	_check(b.actions_of(man).has("make_a_din") and not b.actions_of(old).has("make_a_din") and b.mech.din_hears(man) == [bird], "beside the birds anybody can make a din, and one hears it")
	var aim := b.hit_chance(bird, man, bird.cell)
	b.mech.din(man)
	_check(bird.startled and not other.startled and b.hit_chance(bird, man, bird.cell) == maxi(5, aim - GameData.DIN_LESS), "startled, it shoots 15% worse")
	_check(not b.can_use_ability(bird, "bronze_rain") and not b.can_use_ability(bird, "take_wing") and b.ability_block_reason(bird, "take_wing") != "", "... with no rain and no wing")
	_check(not b.actions_of(man).has("make_a_din"), "once is enough while it cowers")
	b.mech.clatter(old)
	_check(not bird.startled and bird.clattered and b.hit_chance(bird, man, bird.cell) == mini(95, aim + GameData.CLATTER_HIT), "the old one's clatter gives it heart again")
	_check(["war_cry", "shield_bash"].all(func(id): return GameData.DIN_MAKERS.has(id)), "a war cry and a shield's blow are dins too")
	# It flutters back from a wound, once a round, and not while it cowers.
	bird.cell = Vector2i(6, 5)
	bird.startled = true
	_check(b.mech.flutter_cell(bird, man) == Battle.NO_CELL, "cowering, it stays where it is")
	bird.startled = false
	_check(b.mech.flutter_cell(bird, man) == Vector2i(7, 5), "wounded by hand it flutters a tile straight away")
	bird.flutter_round = b.round_number
	_check(b.mech.flutter_cell(bird, man) == Battle.NO_CELL, "... once a round")
	# The old one: half of a shot rings off it; it reaches two tiles; its filth poisons, but not its own.
	var archer := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(5, 8))
	archer.data.set_gear("right_hand", "hunting_bow")
	old.armor_lost = 999
	var shot := b.damage_range(archer, old, "")
	old.data.skills.erase("feathers_of_bronze")
	_check(shot.y * 2 <= b.damage_range(archer, old, "").y + 1, "an arrow does it half the harm (%s)" % shot)
	_check(old.data.max_range() == 2 and not old.data.can_fly(), "a neck like a spear")
	b.mech.lay_ground(b.mech.foul_cells(old), "filth", old.team)
	_check(b.grid.ground.has(old.cell + Vector2i(2, 0)) and b.mech.ground_for(old, old.cell) == "" and b.mech.ground_for(man, old.cell + Vector2i(1, 0)) == "filth", "it fouls two tiles round it")
	man.cell = old.cell + Vector2i(-1, 0)
	b.mech.end_on_ground(man, false)
	_check(man.poison == GameData.FILTH_TURNS, "... and whoever ends a turn there is poisoned")


func _test_beast_actions(b: Battle, merc: BattleUnit) -> void:
	for t in [["wolf", "wolf_black", ["hamstring", "harry"]], ["warg", "warg", ["drag_down", "lunge", "call_the_hunt"]], ["dire_wolf", "wolf_dire", ["bone_breaker", "shake_and_fling", "dread_howl"]],
			["giant_spider", "spider_black", ["web", "pounce", "reel_in"]], ["spitting_spider", "spider_spitting", ["blinding_spit", "acid_spatter"]],
			["wolf", "wolf_grey", ["hamstring", "harry"]], ["dire_wolf", "wolf_dire_pale", ["bone_breaker", "shake_and_fling", "dread_howl"]],
			["giant_spider", "spider_cave", ["web", "pounce", "reel_in"]], ["giant_spider", "spider_venom", ["web", "pounce", "reel_in"]],
			["spider_broodmother", "spider_skullback", ["spawn", "cocoon", "silk_the_ground"]],
			["boar", "boar_brown", ["bowl_over", "charge", "toss"]], ["boar", "boar_black", ["bowl_over", "charge", "toss"]],
			["boar", "boar_grizzled", ["bowl_over", "charge", "toss"]], ["boar", "boar_red", ["bowl_over", "charge", "toss"]],
			["great_boar", "boar_great", ["trample", "shoulder_barge", "stand_at_bay"]], ["great_boar", "boar_great_black", ["trample", "shoulder_barge", "stand_at_bay"]],
			["razorback", "boar_razorback", ["razor_sweep", "gouging_run", "shake_it_off"]], ["razorback", "boar_white", ["razor_sweep", "gouging_run", "shake_it_off"]],
			["gold_ant", "ant_gold", ["formic_spray", "haul_away", "burrow"]], ["gold_ant", "ant_red", ["formic_spray", "haul_away", "burrow"]],
			["ant_soldier", "ant_soldier", ["lock_jaws", "crushing_hold", "shield_the_brood"]],
			["ant_queen", "ant_queen", ["rally_scent", "call_the_brood", "mark_for_the_brood"]],
			["war_dog", "war_dog", ["worry_the_heels"]], ["bull_mastiff", "bull_mastiff", ["take_the_arm", "to_his_knees"]],
			["elkhound", "elkhound", ["bay", "nose_down", "hold_at_bay"]], ["wolfhound", "wolfhound", ["turn_the_quarry", "end_of_the_course"]],
			["steppe_sheepdog", "steppe_sheepdog", ["stand_him_off", "drive_them_off"]], ["war_hog", "war_hog", ["shoulder_a_gap", "squeal", "rake_the_line"]],
			["caracal", "caracal", ["over_their_heads", "go_for_the_hand", "out_of_the_air"]]]:
		var baked := PixelArt.beast_animations(t[1])
		for clip in t[2]:
			_check(baked.has(clip) and int(baked[clip]["frames"]) == 12, "%s has its %s, twelve frames" % [t[1], clip])
	# Step 43f: the peoples' own animals' actions name their clips, which play once they are painted; what is baked of them is twelve frames.
	for t in [["mine_badger", ["go_to_ground", "rip_the_straps"], "burrow"], ["white_hound", ["far_cry", "lead_astray", "the_third_cry"], ""],
			["hunting_eagle", ["stoop", "wings_in_the_face", "drop_a_stone"], ""], ["coursers", ["one_each", "between_them", "set_the_pace"], ""]]:
		_check(t[1].all(func(id): return GameData.ACTIONS[id].get("motion", "") == id), "%s: each action has its own clip's name" % t[0])
		var baked := PixelArt.beast_animations(t[0])
		_check((t[1] + [t[2]]).all(func(clip): return not baked.has(clip) or int(baked[clip]["frames"]) == 12), "%s: what is painted has twelve frames" % t[0])
	# The badger dug in stays down, on its clip's last frames, until the stance ends (a made-up clip, until its own is painted).
	var digger := _add_unit(b, "mine_badger", GameData.TEAM_PLAYER, Vector2i(9, 3))
	var strip := ImageTexture.create_from_image(Image.create(120, 8, false, Image.FORMAT_RGBA8))
	digger._anims = {"idle": {"texture": strip, "frames": 12, "time": 0.1}, "go_to_ground": {"texture": strip, "frames": 12, "time": 0.1, "hold": 4}}
	digger.earthed = true
	digger.refresh_pose()
	digger._process(3.05)
	_check(digger.anim == "go_to_ground" and digger.sprite.frame >= 8, "a badger gone to ground stays in its hollow (frame %d)" % digger.sprite.frame)
	digger.clear_stances()
	_check(digger.anim == "idle", "... and is out of it when the stance ends")
	b.units.erase(digger)
	digger.free()
	var warg := _add_unit(b, "warg", GameData.TEAM_ENEMY, Vector2i(8, 3))
	var bar := warg.bar_top()
	warg.lunge(merc.position, str(GameData.ACTIONS["drag_down"]["motion"]))
	_check(warg.anim == "drag_down", "a warg drags a man down with its own clip")
	_check(is_equal_approx(warg.bar_top(), bar), "... its health bar where it was")
	warg.recover()
	_check(warg.anim == "drag_down", "... which carries it back by itself")
	warg._process(5.0)
	_check(warg.anim == "idle", "... to its idle")
	warg.lunge(merc.position, "web")
	_check(warg.anim == "attack", "a clip the look has not got: its plain bite")
	var spider := _add_unit(b, "spitting_spider", GameData.TEAM_ENEMY, Vector2i(8, 5))
	spider.play_shot(str(GameData.ACTIONS["blinding_spit"]["motion"]))
	_check(spider.anim == "blinding_spit", "the blinding spit is a spray, not the plain spit")


## Step 27: sheet B's clips in battle, with stand-in clips (the art is not painted yet): a stance's pose held and come back
## to, dropped with the stance; the parried and blocked misses; the shield punch; thrown back by a shove; the fallbacks.
func _test_sheet_b_poses(b: Battle) -> void:
	var u := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(2, 6))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(3, 6))
	_check(u._anims.has("idle"), "a swordsman has his idle (PixelLab's)")
	var bare_anims: Dictionary = u._anims.duplicate()
	u.parrying = true
	_check(u.pose == "" and u.anim != "guard", "without a guard clip, Parry leaves the figure as it stood")
	u.parrying = false
	_check(u.miss_clip() == "" or u.data.has_shield(), "without the clips, a missed blow is dodged")
	var tex := ImageTexture.create_from_image(Image.create(60, 10, false, Image.FORMAT_RGBA8))
	for clip in ["guard", "brace", "shield_punch", "thrown_back", "hit"]:
		u._anims[clip] = {"texture": tex, "frames": 6, "time": 0.1}
	u._anims["guard"]["hold"] = 3
	u._anims["brace"]["hold"] = 3
	u.parrying = true
	_check(u.pose == "guard" and u.anim == "guard" and u.sprite.frame == 0, "Parry: into the guard")
	u._process(5.0)
	_check(u.anim == "guard" and u.sprite.frame >= 3, "... then its last three frames held while it lasts (frame %d)" % u.sprite.frame)
	u.play_hurt()
	_check(u.anim == "hit", "a hit while parrying recoils")
	u._process(1.0)
	_check(u.anim == "guard" and u.sprite.frame >= 3, "... and comes back to the held guard, not to the idle")
	_check(u.miss_clip() == "guard", "a blow that misses a parrying man is parried")
	u.play_miss()
	u._process(0.15)
	_check(u.anim == "guard" and u.sprite.frame <= 2, "... the guard's first frames")
	u.clear_stances()
	_check(u.pose == "" and u.anim == "idle", "the stance dropped: back to the idle")
	u.data.set_gear("left_hand", "wooden_shield")
	_check(u.miss_clip() == "brace", "a man with a shield blocks a missed blow")
	u.shield_wall = true
	_check(u.pose == "brace" and u.anim == "brace", "Shield Wall: braced behind the shield")
	u.set_shield_wall(false)
	_check(u.pose == "" and u.anim == "idle", "... dropped")
	u.heels = true
	_check(u.pose == "brace", "Heels in the mud braces too")
	u.heels = false
	u.data.set_gear("left_hand", "")
	u.lunge(foe.position, "shield_punch")
	_check(u.anim == "shield_punch", "a Shield shove plays the shield punch")
	u._process(2.0)
	u.play_hurt(false, true)
	_check(u.anim == "thrown_back", "shoved, swept or dazed: thrown back and down")
	u.play_thrown_back()
	_check(u.anim == "thrown_back", "... also without a wound")
	u._anims = bare_anims
	u.lunge(foe.position, "shield_punch")
	_check(u.anim != "shield_punch", "without the clip, the shove plays the weapon's blow (or the lunge)")
	u.play_hurt(false, true)
	_check(u.anim == "hit" or not u._anims.has("hit"), "... and the shoved recoils as before")
	# Step 25e: an action plays its own clip when the figure has it, the plain blow otherwise; it lands on its own frame.
	_check(u.move_of("roundhouse") == "attack" and u.move_of("") == "attack", "no clip of its own: the plain blow")
	var clip: Dictionary = (u._anims["idle"] as Dictionary).duplicate()
	clip["frames"] = 12
	clip["time"] = 0.05
	_check(is_equal_approx(BattleUnit.strike_time(clip), 0.3), "a blow lands halfway through its clip")
	clip["strike"] = 5
	_check(is_equal_approx(BattleUnit.strike_time(clip), 0.2), "... or on the frame it is painted to")
	u._anims = u._anims.duplicate()
	u._anims["roundhouse"] = clip
	_check(u.move_of("roundhouse") == "roundhouse", "an action with a clip plays it")
	u.begin_sweep("roundhouse")
	u.lunge(foe.position, u.move_of("roundhouse"))
	u._process(0.15)
	var swept := u._anim_clock
	u.lunge(foe.position, u.move_of("roundhouse"))
	_check(u.anim == "roundhouse" and u._anim_clock == swept and swept > 0.0, "the Roundhouse is one swing: the next enemy does not begin it again")
	u.end_sweep()
	u.lunge(foe.position, u.move_of("roundhouse"))
	_check(u._anim_clock == 0.0, "... and the next Roundhouse begins anew")
	u._anims = bare_anims
	for id in GameData.ACTIONS:
		var a: Dictionary = GameData.ACTIONS[id]
		if a.has("motion") and str(GameData.ACTIONS.get(a["motion"], {}).get("motion", "")) == a["motion"]:
			pass  # step 37: a beast's own action, whose clip bears its name (_test_beast_actions); step 43a: a dog's, on a wolf's clip
		elif a.has("motion"):
			_check(Paperdoll.action_clips(u.data).any(func(p): return p[0] == a["motion"]), "%s's motion %s is a clip the figures have" % [id, a["motion"]])
	for id in ["shield_shove", "shield_bash", "sweep", "daze", "bowl_over"]:
		_check(bool(GameData.ACTIONS[id].get("throws_back", false)), "%s throws its target back" % id)


## Step 23h-2: a bow shoots only with arrows: none, the wrong ones, every shot spent, a Rain of arrows' three; the AI's plan;
## a sword never cares.
func _test_ammo() -> void:
	var b := _make_battle()
	var us := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(2, 3))
	us.data.set_gear("left_hand", "")
	us.data.set_gear("right_hand", "bow")
	us.data.set_gear("usable", "")
	us.max_fatigue = 200
	us.ap = us.data.max_ap
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(6, 3))
	var shoot: String = GameData.item_actions("bow")[0]
	_check(not b.can_attack(us, foe, us.cell) and b.ability_block_reason(us, shoot).contains("No arrows") and b.strike_plan(us, foe).is_empty(),
		"no quiver: no shot, the button says why, and no plan to shoot")
	us.data.set_gear("usable", "bolt_case")
	_check(not b.can_attack(us, foe, us.cell) and b.ability_block_reason(us, shoot).contains("no use"), "bolts: still no shot")
	us.data.set_gear("usable", "arrow_quiver")
	_check(b.can_attack(us, foe, us.cell) and b.ability_block_reason(us, shoot) == "" and b.shots_left(us) == 12, "a quiver: 12 shots")
	b._spend_ammo(us, shoot)
	_check(us.shots == 1 and b.shots_left(us) == 11, "a shot takes one")
	us.shots = 10
	us.data.skills = ["rain_of_arrows"]
	_check(Battle.ammo_cost("rain_of_arrows") == GameData.RAIN_ARROWS and b.ability_block_reason(us, "rain_of_arrows").contains("Needs 3"),
		"a Rain of arrows needs %d, and two are not enough" % GameData.RAIN_ARROWS)
	us.shots = 12
	_check(not b.can_attack(us, foe, us.cell) and b.ability_block_reason(us, shoot).contains("Out of arrows"), "every shot spent: out of arrows")
	_check(b.action_ammo_reason(us, shoot) != "" and b.action_ammo_reason(us, "rain_of_arrows") != "", "the ammo's reason, by action")
	us.data.set_gear("right_hand", "sword")
	_check(b.ammo_reason(us) == "" and b.action_ammo_reason(us, "slash") == "", "a sword needs no arrows")
	us.shots = 0
	us.data.skills = []


## Step 19c: fatigue in battle: what steps and actions cost, what can no longer be afforded (and why), exhaustion,
## the walk kept short for the blow, Initiative, the undead, the AI's breath, and the sheet's numbers.
func _test_fatigue() -> void:
	var b := _make_battle()
	var ai := BattleAI.new(b)
	var us := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(3, 3))
	us.data.set_gear("left_hand", "")
	us.data.set_gear("right_hand", "sword")
	us.max_fatigue = 60
	us.ap = us.data.max_ap
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(4, 3))
	foe.data.set_gear("left_hand", "")
	foe.data.set_gear("right_hand", "club")

	# Costs (step 19e's numbers): a tile 4, a sword's blow 10, a two-handed one 20, a dagger's 7; an action its own or
	# the blow's and more.
	_check(us.fatigue == 0 and us.fatigue_left() == 60, "a battle starts fresh")
	_check(b.step_fatigue(us) == GameData.STEP_FATIGUE and b.blow_fatigue(us) == 10, "a tile costs 4, a sword's blow 10")
	_check(b.action_fatigue(us, "slash") == 10 and b.action_fatigue(us, "parry") == 8, "a slash costs the blow's, a parry its own")
	us.data.set_gear("right_hand", "greatsword")
	_check(b.blow_fatigue(us) == GameData.TWO_HANDED_BLOW_FATIGUE and b.action_fatigue(us, "overhead_cut") == 20 + 8,
		"a greatsword's blow 20, its overhead cut 8 more")
	us.data.set_gear("right_hand", "dagger")
	_check(b.blow_fatigue(us) == 7, "a dagger's stab 7")
	_check(GameData.FATIGUE_RECOVERY == 10, "10 comes back each turn (step 19e)")
	us.data.set_gear("right_hand", "sword")
	_check(b.action_fatigue(us, GameData.REST_ACTION) == 0 and b.ability_ap(us, GameData.REST_ACTION) == 0, "catching breath costs nothing")
	for id in GameData.ACTIONS:
		var a: Dictionary = GameData.ACTIONS[id]
		_check(a.has("fatigue") or a.has("fatigue_extra") or a.get("plain", false), "the action %s has its fatigue" % id)

	# Paying: a blow, a step.
	b._pay_step(us)
	_check(us.fatigue == 4, "a step adds 4 fatigue")
	us.free_steps = 1
	b._pay_step(us)
	_check(us.fatigue == 8, "a free tile is free of AP, not of effort")
	us.add_fatigue(-100)
	_check(us.fatigue == 0, "fatigue never goes below 0")
	us.add_fatigue(1000)
	_check(us.fatigue == us.max_fatigue and us.is_exhausted(), "nor past the pool: then they are exhausted")

	# Too tired: greyed out, with the reason; only Catch breath when exhausted.
	_check(b.ability_block_reason(us, "slash").begins_with("Exhausted") and b.can_use_ability(us, GameData.REST_ACTION),
		"exhausted: only catching breath")
	_check(not b.can_attack(us, foe, us.cell) and b.move_steps(us, us.ap) == 0 and not b.can_pay_step(us), "no blow, no step")
	us.fatigue = 55  # 5 left: a parry (8) is too dear
	_check(b.ability_block_reason(us, "parry") == "Too tired: 8 fatigue needed, 5 left.", "too tired: the reason says how much")
	_check(b.move_steps(us, us.ap) == 1, "5 fatigue left: one tile")
	us.fatigue = 40  # 20 left: walking keeps 10 for the blow
	_check(b.move_steps(us, us.ap, b.blow_fatigue(us)) == 2, "walking to strike keeps the breath for the blow (2 tiles)")
	_check(b.can_attack(us, foe, us.cell) and b.can_use_ability(us, "slash"), "with 20 left, a slash")
	_check(b.fatigue_line(us, 12) == "Fatigue: +12 (8 left)", "the tooltips say what it costs and what is left")

	# Initiative: half the fatigue comes off the next round's order.
	_check(b.round_initiative_of(us) == us.data.current_initiative() - 20, "40 fatigue: 20 off Initiative in the next round")

	# The undead never tire.
	var bones := _add_unit(b, "skeleton", GameData.TEAM_ENEMY, Vector2i(8, 6))
	bones.add_fatigue(50)
	_check(bones.fatigue == 0 and b.step_fatigue(bones) == 0 and b.action_fatigue(bones, "slash") == 0 and not bones.is_exhausted(),
		"the undead never tire")

	# Catching breath: always open, once; the turn is over after it.
	us.resting = true
	_check(b.ability_block_reason(us, GameData.REST_ACTION) != "" and b.ability_block_reason(us, "slash") != ""
		and not b._can_still_act(us), "after catching their breath, the turn is over")
	us.resting = false

	# The AI: too tired for a blow and nobody beside it, it catches its breath; with an enemy beside it, not.
	us.fatigue = 55
	_check(not ai.should_catch_breath(us), "beside an enemy, the AI does not stop to breathe (free attacks)")
	foe.cell = Vector2i(9, 0)
	_check(ai.should_catch_breath(us), "too tired to strike and alone: the AI catches its breath")
	us.fatigue = 0
	_check(not ai.should_catch_breath(us), "fresh: it fights")

	# The sheet: numbers and their tooltip.
	var hud := BattleHUD.new()
	us.fatigue = 12
	var values := hud._stat_values(us)
	_check(values["fatigue"] == "12 / 60", "the sheet shows fatigue as 12 / 60")
	_check(hud._stat_values(bones)["fatigue"] == "—" and hud.fatigue_tip(bones).contains("never tire"), "the undead: no fatigue")
	var tip := hud.fatigue_tip(us)
	_check(tip.contains("12 of 60") and tip.contains(str(us.data.endurance)) and tip.contains("Catch breath"),
		"the tooltip: the numbers, where the most comes from, what gives it back")
	# Step 21d: every stat of the panel and the sheet explains itself, its numbers first.
	var tips_ok := true
	for entry in hud._stat_entries():
		var t: String = hud.stat_tip(us, entry[0])
		if t == "" or (not entry[0] in ["fatigue", "armor"] and not t.contains(Glossary.tip(entry[2]))):
			tips_ok = false
			print("  stat tip: ", entry[0], ": ", t.substr(0, 60))
	_check(tips_ok, "every stat on the battle panel has its tooltip, with the glossary's text")
	_check(hud.stat_tip(us, "melee").begins_with(us.data.breakdown_text("melee_skill")), "Attack in battle: the breakdown first")
	us.data.set_gear("left_hand", "wooden_shield")
	us.shield_wall = true
	var wall := hud.defense_parts(us, false)
	_check(wall.any(func(p): return str(p[0]) == "Shield Wall" and int(p[1]) == GameData.SHIELD_WALL_BONUS + us.data.skill_mod("shield_wall"))
		and hud.stat_tip(us, "defense").contains("In this battle: "), "Defense in battle: the Shield Wall named, with its number")
	_check(hud.marks_tip(us).contains("Shield Wall: +"), "the Shield Wall mark says what it does")
	us.shield_wall = false
	us.data.set_gear("left_hand", "")
	us.morale = 1
	_check(hud.marks_tip(us).begins_with("Shaken: %d%% less sure to hit" % GameData.MORALE_HIT_PENALTY[1]), "the shaken mark in numbers")
	us.morale = 0
	_check(hud.weapon_tip(us).begins_with(GameData.item_details("sword")) and hud.weapon_tip(us).contains("Their blow: damage"), "the weapon: the item, then their blow")
	var cols := BattleHUD.end_column_tips()
	_check(cols.size() == 5 and str(cols[4]).contains("%d a kill" % GameData.XP_PER_KILL), "the end window's columns, XP in numbers")
	# The tile under the mouse: an obstacle, a perch, our snare; open ground says nothing.
	var tree := Vector2i(6, 1)
	b.grid.blocked[tree] = true
	b.grid.obstacles[tree] = "tree"
	var rock := Vector2i(6, 2)
	b.grid.blocked[rock] = true
	b.grid.obstacles[rock] = "rock"
	_check(b.tile_tip(tree, GameData.TEAM_PLAYER).contains("nobody can stand here") and b.tile_tip(tree, GameData.TEAM_PLAYER).contains("Forest-born")
		and not b.tile_tip(tree, GameData.TEAM_PLAYER).contains("flyer"), "a tree: in the way, not for the Forest-born, no perch")
	_check(b.tile_tip(rock, GameData.TEAM_PLAYER).contains("A flyer can land on it"), "a rock: a perch")
	var open := Vector2i(7, 4)
	b.grid.blocked.erase(open)
	b.grid.obstacles.erase(open)
	_check(b.tile_tip(open, GameData.TEAM_PLAYER) == "", "open ground: nothing to say")
	b.grid.snares[open] = GameData.TEAM_PLAYER
	_check(b.tile_tip(open, GameData.TEAM_PLAYER).contains("Your snare") and b.tile_tip(open, GameData.TEAM_ENEMY) == "", "our snare shows to us, never to them")
	b.grid.snares.erase(open)
	for c in [tree, rock]:
		b.grid.blocked.erase(c)
		b.grid.obstacles.erase(c)
	hud.free()


## Step 19d: the AI plans with fatigue (prices its attacks, breathes when it cannot strike and is tired, and at the end
## of a turn alone), and the first fatigue skills (Hardy, Quick feet, Firm grip, Second wind).
## Step 19e: the tally behind the balance runs' FATIGUE line: turns, tired and exhausted turns, the share spent, the
## breaths; the undead are left out.
func _test_fatigue_tally() -> void:
	var b := _make_battle()
	var us := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(3, 3))
	us.data.set_gear("right_hand", "sword")
	us.max_fatigue = 40
	var bones := _add_unit(b, "skeleton", GameData.TEAM_ENEMY, Vector2i(8, 6))
	b._note_fatigue_turn(us)  # fresh
	us.fatigue = 20
	b._note_fatigue_turn(us)  # half spent, the blow affordable
	us.fatigue = 36
	b._note_fatigue_turn(us)  # 4 left: too tired for the sword's 8
	us.fatigue = 40
	b._note_fatigue_turn(us)  # exhausted
	b._note_fatigue_turn(bones)
	var t: Dictionary = b._fatigue_tally(GameData.TEAM_PLAYER)
	_check(t["turns"] == 4 and t["tired"] == 1 and t["exhausted"] == 1, "four turns, one tired, one exhausted: %s" % str(t))
	_check(is_equal_approx(t["peak"], 1.0) and is_equal_approx(t["share"], 0.0 + 0.5 + 0.9 + 1.0), "the share spent: %s" % str(t))
	_check(b._fatigue_tally(GameData.TEAM_ENEMY)["turns"] == 0, "the undead are not counted")
	var line := b.fatigue_summary()
	_check(line.begins_with("company turns=4 tired=1 exhausted=1 avg=0.60 peak=1.00 breaths=0 | enemies turns=0"),
		"the FATIGUE line: %s" % line)


func _test_fatigue_ai_and_skills() -> void:
	var b := _make_battle()
	var ai := BattleAI.new(b)
	var us := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(3, 3))
	us.data.skills.clear()
	us.data.set_gear("left_hand", "")
	us.data.set_gear("right_hand", "sword")
	us.max_fatigue = 60
	us.ap = us.data.max_ap
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(4, 3))
	foe.data.set_gear("left_hand", "")
	foe.data.set_gear("right_hand", "club")

	# The price of fatigue: more for a dearer action, and more the more tired it leaves them; none for the undead.
	_check(ai.fatigue_price(us, 16) > ai.fatigue_price(us, 8), "a dearer action has a higher price")
	var fresh := ai.fatigue_price(us, 8)
	us.fatigue = 40
	_check(ai.fatigue_price(us, 8) > fresh, "the same blow weighs more on a tired fighter")
	var bones := _add_unit(b, "skeleton", GameData.TEAM_ENEMY, Vector2i(8, 6))
	_check(ai.fatigue_price(bones, 15) == 0.0, "the undead pay nothing")

	# A tired fighter prefers the cheaper blow: a greatsword's Overhead cut (28) against its plain blow (20).
	us.data.set_gear("right_hand", "greatsword")
	us.fatigue = 0
	var picked_fresh := ai.best_action(us)
	us.fatigue = 30  # 30 left: both affordable, the Overhead cut leaves almost nothing
	var picked_tired := ai.best_action(us)
	_check(not picked_tired.is_empty() and GameData.ACTIONS[picked_tired[0]].get("plain", false),
		"tired, it takes the plain blow (fresh it took %s, tired %s)" % [str(picked_fresh), str(picked_tired)])
	us.data.set_gear("right_hand", "sword")

	# Breathing: at the start of a turn, tired with nobody to strike; never beside an enemy; at the end of a turn alone.
	us.fatigue = 35  # over half the pool spent, but the blow is affordable
	_check(not ai.should_catch_breath(us), "tired with an enemy next to it: it fights on")
	foe.cell = Vector2i(11, 7)
	us.ap = 2  # too few AP to walk up and strike this turn
	_check(ai.should_catch_breath(us), "tired with nobody in reach this turn: it catches its breath")
	us.fatigue = 10
	_check(not ai.should_catch_breath(us), "fresh with nobody in reach: it walks up")
	us.fatigue = 30
	_check(ai.should_rest_at_end(us), "at the end of its turn, alone with 30 fatigue: it catches its breath")
	us.fatigue = GameData.FATIGUE_RECOVERY
	_check(not ai.should_rest_at_end(us), "with no more than the next turn gives back: no breath to waste")
	foe.cell = Vector2i(4, 3)
	us.fatigue = 30
	_check(not ai.should_rest_at_end(us), "an enemy next to it: no breath at the end either")
	us.ap = us.data.max_ap

	# Step 19e: a stance only if it leaves the breath for the next turn's blow (a Parry 8, 10 back, a sword's blow 10).
	us.data.set_gear("left_hand", "wooden_shield")
	us.fatigue = 40  # 40 + 8 - 10 = 38, and 38 + 10 <= 60: the Parry is taken
	_check(ai.stance_leaves_blow(us, "parry") and ai.take_stance(us) != "", "fresh enough: it takes a stance")
	us.fatigue = 55  # 55 + 8 - 10 = 53, and 53 + 10 > 60: no stance, the breath goes to the blow
	_check(not ai.stance_leaves_blow(us, "parry") and not ai.stance_leaves_blow(us, "shield_wall") and ai.take_stance(us) == "",
		"tired: no stance that would leave it unable to strike next turn")
	_check(ai.stance_leaves_blow(bones, "shield_wall"), "the undead never mind")
	us.data.set_gear("left_hand", "")
	us.fatigue = 0

	# Hardy: 5 more back each turn. Quick feet: a tile 1 less. Hips, not arms: a two-handed blow 4 less.
	_check(us.data.turn_fatigue_recovery() == GameData.FATIGUE_RECOVERY and us.data.fatigue_skill_names() == "", "no skills: the plain numbers")
	us.data.skills.append("hardy")
	_check(us.data.turn_fatigue_recovery() == GameData.FATIGUE_RECOVERY + 5, "Hardy: 5 more back each turn")
	us.data.skills.append("quick_feet")
	_check(b.step_fatigue(us) == GameData.STEP_FATIGUE - 1, "Quick feet: a tile costs 1 less")
	us.data.set_gear("right_hand", "greatsword")
	us.data.skills.append("hips_not_arms")
	_check(b.blow_fatigue(us) == GameData.TWO_HANDED_BLOW_FATIGUE - 4 and b.action_fatigue(us, "overhead_cut") == 16 + 8,
		"Hips, not arms: a two-handed blow costs 4 less, and the actions built on it too")
	us.data.set_gear("right_hand", "sword")
	_check(b.blow_fatigue(us) == 10, "Hips, not arms does nothing with a sword")
	_check(us.data.fatigue_skill_names().contains("Hardy") and not us.data.fatigue_skill_names().contains("Hips, not arms"),
		"the tooltip names the fatigue skills that work with the gear")
	for key in ["fatigue_recovery", "step_fatigue", "blow_fatigue"]:
		_check(GameData.SKILL_MOD_KEYS.has(key), "the mod %s is known" % key)

	# Second wind: once a battle, with three quarters of the pool spent, half of it back.
	us.data.skills.append("second_wind")
	us.fatigue = 40  # two thirds: not yet
	b._second_wind(us)
	_check(us.fatigue == 40 and not us.second_wind_used, "Second wind waits for three quarters of the pool")
	us.fatigue = 50
	b._second_wind(us)
	_check(us.fatigue == 20 and us.second_wind_used, "Second wind: half the pool back (50 -> 20)")
	us.fatigue = 55
	b._second_wind(us)
	_check(us.fatigue == 55, "only once a battle")
	var hud := BattleHUD.new()
	_check(hud.fatigue_tip(us).contains("Second wind") and hud.fatigue_tip(us).contains("%d comes back" % (GameData.FATIGUE_RECOVERY + 5)),
		"the sheet's tooltip says what the skills change")
	hud.free()


## Steps 17a and 17b: the gear brings the actions: who has which, in what order, what they cost, whom they reach,
## what they do (stances, a hooked shield, a daze, a sweep, a shove, armor ignored, more damage), cooldowns and
## once a battle; the Techniques skills are gone and give their point back; each item shows its actions.
func _test_actions() -> void:
	var b := _make_battle([Vector2i(6, 3)])
	var axe := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(3, 3))
	axe.data.set_gear("right_hand", "axe")
	axe.data.set_gear("left_hand", "wooden_shield")
	axe.ap = axe.data.max_ap
	var archer := _add_unit(b, "archer", GameData.TEAM_PLAYER, Vector2i(1, 6))
	archer.data.set_gear("right_hand", "bow")
	archer.ap = archer.data.max_ap
	# Catch breath (step 19c) ends every list: checked once below, left out of the lists compared here.
	var ids := func(u): return b.abilities_for(u).map(func(a): return a["id"]).filter(func(id): return id != GameData.REST_ACTION)
	_check(ids.call(axe) == ["chop", "hook_shield", "shield_wall", "shield_shove"], "an axe and a shield: the axe's, then the shield's (%s)" % str(ids.call(axe)))
	_check(ids.call(archer) == ["shoot", "aimed_shot"], "a bow: the shot and the aimed shot, with no skill (%s)" % str(ids.call(archer)))
	_check(b.abilities_for(axe).back()["id"] == GameData.REST_ACTION and b.abilities_for(archer).back()["id"] == GameData.REST_ACTION,
		"everyone can catch their breath, the last action (step 19c)")
	_check(Battle.is_plain("chop") and not Battle.is_plain("aimed_shot") and b.ability_needs_target("chop"),
		"the chop is the plain blow, picked like any attack")
	_check(b.abilities_for(axe)[0]["item"] == "axe" and b.abilities_for(axe)[1]["item"] == "", "a plain blow's button shows its weapon")
	_check(b.ability_ap(axe, "chop") == axe.data.attack_ap(), "the plain blow costs what the weapon's blow costs")
	for family in GameData.FAMILY_ACTIONS:
		_check(Battle.is_plain(GameData.FAMILY_ACTIONS[family][0]), "the %s's first action is its plain blow" % family)
	for w in GameData.WEAPONS:
		var acts := GameData.item_actions(w)
		_check(not acts.is_empty() and acts.all(func(id): return GameData.ACTIONS.has(id)) and Battle.is_plain(acts[0]),
			"every weapon has known actions, its blow first (%s)" % w)
		if not GameData.WEAPONS[w].get("natural", false) and not GameData.is_thrown(w):  # (step 23h-3: a thrown one only throws)
			_check(acts.size() >= 2, "every weapon has more than its blow (%s)" % w)
	for id in GameData.ACTIONS:
		var a: Dictionary = GameData.ACTIONS[id]
		_check(["attack", "around", "area", "stance", "shout", "rest", "step", "ally", "guard", "bag"].has(a.get("kind", "")) and a.has("name") and a.has("short"), "action %s is whole" % id)
	_check(GameData.item_summary("axe").contains("Chop, Hook shield") and GameData.item_summary("wooden_shield").contains("Shield Wall, Shield shove")
		and not GameData.item_summary("chainmail").contains("actions"), "an item's summary lists its actions (17b)")

	# The war axe's Downward strike and Roundhouse (12f's Wide swing): every enemy next to them.
	var war := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(3, 1))
	war.data.set_gear("left_hand", "")
	war.data.set_gear("right_hand", "war_axe")
	war.ap = war.data.max_ap
	_check(ids.call(war) == ["downward_strike", "roundhouse"], "the war axe: downward strike and roundhouse (%s)" % str(ids.call(war)))
	_check(b.ability_block_reason(war, "roundhouse") == "No enemy next to them.", "a roundhouse needs enemies next to them")
	var front := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(4, 3))
	var side := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(3, 4))
	var far := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(8, 6))
	war.cell = Vector2i(4, 4)  # next to the two
	var swing: Array = b.ability_targets(war, "roundhouse")
	_check(swing.size() == 2 and swing.has(front) and swing.has(side) and not swing.has(far), "a roundhouse reaches every enemy next to them")
	_check(b.ability_ap(war, "roundhouse") == war.data.attack_ap() + GameData.ROUNDHOUSE_EXTRA_AP, "a roundhouse costs a blow and 1 AP")
	_check(b.ability_chance(war, "roundhouse", front) == clampi(b.hit_chance(war, front, war.cell) + GameData.ROUNDHOUSE_HIT, 5, 95),
		"a roundhouse hits 10% less often")
	_check(not b.ability_needs_target("roundhouse"), "a roundhouse needs no target")
	war.cell = Vector2i(3, 1)

	# The shield shove: next to them only; pushes straight back if the tile is free.
	_check(b.ability_targets(axe, "shield_shove").size() == 2, "a shove reaches those next to them")
	_check(b.can_use_ability(axe, "shield_shove") and b.can_use_ability(axe, "chop"), "both can be used now")
	_check(b.push_cell(axe, front) == Vector2i(5, 3), "a shove pushes straight back")
	_check(b.push_cell(axe, side) == Vector2i(3, 5), "whatever the side")
	front.cell = Vector2i(5, 3)
	axe.cell = Vector2i(4, 3)  # the rock at (6, 3) is behind the enemy now
	_check(b.push_cell(axe, front) == Battle.NO_CELL, "a rock behind them: no push")
	var ap := axe.ap
	axe.ap = 2
	_check(b.ability_block_reason(axe, "shield_shove").begins_with("Not enough AP"), "a shove needs its 3 AP")
	axe.ap = ap
	axe.data.set_gear("left_hand", "")
	_check(not ids.call(axe).has("shield_shove") and b.ability_block_reason(axe, "shield_shove") == "Needs a shield.", "no shield, no shove")
	_check(not GameData.SHIELD_ACTIONS.has("shield_bash"), "the common shields have no shield bash")
	# Step 17c: the buckler brings the Shield bash and no wall; the woodcutter's axe swings like the war axe.
	axe.data.set_gear("left_hand", "buckler")
	axe.cell = Vector2i(4, 3)
	_check(ids.call(axe) == ["chop", "hook_shield", "shield_bash"], "a buckler: the shield bash, no wall (%s)" % str(ids.call(axe)))
	_check(b.ability_targets(axe, "shield_bash").size() >= 1 and b.can_use_ability(axe, "shield_bash"), "and the bash reaches who is next to them")
	_check(axe.data.shield_defense(false) == 5 and GameData.item_summary("buckler").contains("Shield bash"), "a buckler defends +5, and says what it does")
	axe.data.set_gear("left_hand", "")
	var lumber := Combatant.create("swordsman", _rng, false)
	lumber.set_gear("left_hand", "")
	lumber.set_gear("right_hand", "woodcutter_axe")
	_check(lumber.action_ids() == ["downward_strike", "roundhouse", GameData.REST_ACTION] and lumber.is_two_handed() and lumber.weapon_family() == "axe",
		"the woodcutter's axe: two-handed, downward strike and roundhouse")
	_check(str(GameData.background("woodcutter")["right_hand"]) == "woodcutter_axe" and str(GameData.KITS["raider_chief"]["left_hand"]) == "buckler"
		and GameData.KITS["raider"]["weapons"].has("woodcutter_axe"), "woodcutters start with it, raiders may carry it, their chiefs a buckler")
	_check(int(GameData.item("woodcutter_axe")["price"]) <= 120 and int(GameData.item("buckler")["price"]) <= 120
		and not GameData.is_loot_only("woodcutter_axe") and not GameData.is_loot_only("buckler"), "both cheap enough for a village's market")
	_check(GameData.UPGRADES.get("woodcutter_axe", "") == "war_axe", "a strong warband trades it for a war axe")
	# The man-made mauls (2026-12-18): three tiers of two-handed mace, each harder-hitting and further through armor.
	var mauler := Combatant.create("swordsman", _rng, false)
	mauler.set_gear("left_hand", "")
	var last := {"max_dmg": 0, "pierce": 0}
	for id in ["mallet", "war_maul", "knights_maul"]:
		mauler.set_gear("right_hand", id)
		var m := GameData.item(id)
		_check(mauler.is_two_handed() and mauler.weapon_family() == "mace" and not GameData.is_loot_only(id)
			and int(m["max_dmg"]) > int(last["max_dmg"]) and int(m.get("pierce", 0)) > int(last.get("pierce", 0)),
			"the %s: a two-handed mace, sold, harder and further through armor than the tier below" % id)
		last = m
	_check(int(GameData.item("mallet")["price"]) <= 120 and not GameData.is_late("war_maul") and GameData.is_late("knights_maul"),
		"the mallet cheap enough for a village, the war maul in any town, the knight's maul a masterwork")
	_check(GameData.UPGRADES.get("mallet", "") == "war_maul" and GameData.UPGRADES.get("war_maul", "") == "great_hammer" and GameData.UPGRADES.get("great_hammer", "") == "knights_maul"
		and GameData.KITS["bandit_brute"]["weapons"].has("mallet"), "the mauls climb one ladder, and a brute may swing the mallet")

	# The archer's aimed shot: anyone in reach, at +20%, 2 AP more; the crossbow's point blank: only at 2 tiles.
	var shot: Array = b.ability_targets(archer, "aimed_shot")
	_check(shot.size() > 0 and shot.all(func(e): return b.can_attack(archer, e, archer.cell)), "an aimed shot reaches whoever a shot reaches")
	if not shot.is_empty():
		var target: BattleUnit = shot[0]
		_check(b.ability_chance(archer, "aimed_shot", target) == clampi(b.hit_chance(archer, target, archer.cell) + GameData.AIMED_SHOT_HIT, 5, 95),
			"an aimed shot hits 20% more often")
	_check(b.ability_ap(archer, "aimed_shot") == archer.data.attack_ap() + GameData.AIMED_SHOT_EXTRA_AP, "and costs 2 AP more")
	archer.data.set_gear("right_hand", "crossbow")
	_check(ids.call(archer) == ["shoot", "point_blank"], "a crossbow: its shot and point blank")
	archer.cell = Vector2i(3, 6)  # 2 tiles from the enemy at (3, 4)
	var close: Array = b.ability_targets(archer, "point_blank")
	_check(close == [side], "point blank reaches only who is 2 tiles away (%d)" % close.size())
	archer.data.set_gear("right_hand", "sword")
	_check(ids.call(archer) == ["slash", "parry"], "a sword: slash and parry")

	# Parry: +20 Defense against blows, not arrows; one stance at a time; gone at the next turn.
	var melee_before := b.hit_chance(front, archer, front.cell)
	archer.cell = Vector2i(5, 4)
	melee_before = b.hit_chance(front, archer, front.cell)
	archer.parrying = true
	_check(b.hit_chance(front, archer, front.cell) == maxi(5, melee_before - GameData.PARRY_BONUS), "a parry takes 20% off a blow")
	_check(b.target_defense(far, archer, true) == archer.data.defense(true), "but not off an arrow")
	_check(b.ability_block_reason(archer, "parry") == "Already holding that stance.", "a parry does not go up twice")
	archer.clear_stances()
	_check(not archer.parrying, "the stance drops")

	# Overhead cut (greatsword), Find the gap (dagger), Daze (mace), Hook shield (axe): their numbers.
	var great := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(9, 1))
	great.data.set_gear("left_hand", "")
	great.data.set_gear("right_hand", "greatsword")
	great.ap = great.data.max_ap
	_check(ids.call(great) == ["slash", "overhead_cut"], "a greatsword: slash and overhead cut")
	var plain := b.damage_range(great, front)
	var heavy := b.damage_range(great, front, "overhead_cut")
	_check(heavy.y > plain.y and b.ability_ap(great, "overhead_cut") == great.data.attack_ap() + 1, "an overhead cut hits harder, for 1 AP more")
	front.data.set_gear("chest", "chainmail")
	var stabber := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(9, 3))
	stabber.data.set_gear("left_hand", "")
	stabber.data.set_gear("right_hand", "dagger")
	var raw := stabber.data.weapon_damage()
	var gap := b.damage_range(stabber, front, "find_the_gap")
	_check(gap.y == raw.y and front.data.total_armor() > 0, "find the gap: all of the damage, whatever the armor (%d)" % gap.y)
	front.data.set_gear("left_hand", "wooden_shield")
	axe.data.set_gear("left_hand", "wooden_shield")
	axe.cell = Vector2i(4, 3)
	front.cell = Vector2i(5, 3)
	var with_shield := b.hit_chance(axe, front, axe.cell)
	_check(b.hit_chance(axe, front, axe.cell, Battle.NO_CELL, false, "hook_shield") == clampi(with_shield + front.data.shield_defense(false) - 10, 5, 95),
		"a hook shield ignores the shield, at 10% less to hit")
	front.shield_hooked = true
	_check(b.hit_chance(axe, front, axe.cell) == clampi(with_shield + front.data.shield_defense(false), 5, 95), "a hooked shield counts for nobody")
	front.shield_hooked = false

	# What a hit leaves: a daze or a sweep costs AP at the start of the next turn.
	front.ap_penalty = GameData.DAZE_AP
	_check(front.ap_penalty == 2 and GameData.SWEEP_AP == 3, "a daze 2 AP, a sweep 3")
	var spear := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(9, 8))
	spear.data.set_gear("left_hand", "")
	spear.data.set_gear("right_hand", "war_spear")
	_check(ids.call(spear) == ["thrust", "spearwall", "sweep"], "a war spear: thrust, spearwall and sweep")
	_check(GameData.ACTIONS["sweep"]["no_damage"] and GameData.ACTIONS["shield_shove"]["no_damage"], "a sweep and a shove do no damage")

	# Spearwall: whoever steps into the spear's reach is threatened, once.
	spear.spearwall = true
	var walker := _add_unit(b, "raider", GameData.TEAM_PLAYER, Vector2i(9, 5))
	_check(b.spearwall_threats(walker, Vector2i(9, 5), Vector2i(9, 6)) == [spear], "stepping into the spear's reach (2 tiles) draws the spearwall")
	_check(b.spearwall_threats(walker, Vector2i(9, 6), Vector2i(9, 7)).is_empty(), "already in reach: no second blow")
	var risk := b.path_risk(walker, [Vector2i(9, 6)])
	_check(risk["threats"].size() == 1 and risk["threats"][0][0] == spear and risk["risky"].has(Vector2i(9, 6)), "the path preview warns of it")
	spear.spearwall_struck.append(walker)
	_check(b.spearwall_threats(walker, Vector2i(9, 5), Vector2i(9, 6)).is_empty(), "once a man, until their next turn")

	# Cooldowns count down at the start of the fighter's turns; a once-a-battle action stays spent.
	war.cooldowns["roundhouse"] = 2
	_check(b.ability_block_reason(war, "roundhouse").begins_with("Ready again in 2"), "an action waiting out its cooldown says how long")
	b.count_down_cooldowns(war)
	_check(int(war.cooldowns.get("roundhouse", 0)) == 1, "a turn later: one to go")
	b.count_down_cooldowns(war)
	_check(not war.cooldowns.has("roundhouse"), "two turns later: ready again")
	_check(["overhead_cut", "hook_shield", "daze", "find_the_gap", "point_blank", "sweep", "shield_shove", "roundhouse", "aimed_shot"].all(
		func(id): return int(GameData.ACTIONS[id].get("cooldown", 0)) >= 2), "the special blows have cooldowns (first guesses)")
	war.data.skills.append("war_cry")
	war.spent.append("war_cry")
	_check(ids.call(war) == ["downward_strike", "roundhouse", "war_cry"], "a skill's action comes after the gear's")
	b.count_down_cooldowns(war)
	_check(b.ability_block_reason(war, "war_cry") == "Already shouted this battle.", "once a battle stays spent")

	# The Techniques branch is gone; a member who had learned one gets its point back on loading.
	_check(not GameData.SKILL_BRANCHES.has("techniques") and GameData.RETIRED_SKILLS.all(func(id): return not GameData.SKILLS.has(id)),
		"the Techniques skills are gone")
	var m := Combatant.create("swordsman", _rng, false)
	var d := m.to_dict()
	d["skills"] = ["aimed_shot", "wide_swing"] + m.skills
	d["skill_points"] = 1
	var back := Combatant.from_dict(d)
	_check(back.skill_points == 3 and not back.skills.has("aimed_shot"), "a learned technique's point comes back (%d points)" % back.skill_points)
	_check(Combatant.from_dict(back.to_dict()).skill_points == 3, "only once: saved again, it stays the same")


## Step 22a: the traits that count by where the battle is, who stands next to whom and how one gets away.
func _test_two_sided_traits() -> void:
	var b := _make_battle()
	var hero := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(4, 3))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(5, 3))
	var d := hero.data
	# Lone wolf: +5 alone, -5 with two allies beside; Shoulder to shoulder: +3 for each ally, up to +9.
	d.traits = ["lone_wolf"]
	var plain := b.target_defense(foe, hero, false)
	_check(b.trait_position_defense(hero) == 5, "Lone wolf: +5 Defense with no ally beside")
	var ally1 := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(4, 2))
	_check(b.trait_position_defense(hero) == 0, "Lone wolf: nothing with one ally beside")
	var ally2 := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(4, 4))
	_check(b.trait_position_defense(hero) == -5 and b.target_defense(foe, hero, false) == plain - 10,
		"Lone wolf: -5 Defense with two allies beside, in the blows' defense too")
	d.traits = ["shoulder_to_shoulder"]
	_check(b.trait_position_defense(hero) == 6, "Shoulder to shoulder: +3 for each of two allies")
	var ally3 := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(3, 3))
	var ally4 := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(3, 2))
	_check(b.trait_position_defense(hero) == 9, "Shoulder to shoulder: at most +9")
	for a in [ally1, ally2, ally3, ally4]:
		b.units.erase(a)
	var alone := b.morale_chance(hero, 30)
	d.traits = []
	_check(alone == b.morale_chance(hero, 30) - 10, "Shoulder to shoulder: -10 to morale with no ally beside")
	# Skittish: free attacks at them miss more.
	var free_plain := b.hit_chance(foe, hero, foe.cell, Battle.NO_CELL, true)
	d.traits = ["skittish"]
	_check(b.hit_chance(foe, hero, foe.cell, Battle.NO_CELL, true) == free_plain - 10,
		"Skittish: free attacks at them get 10 less to hit")
	# The battle's place: snow, the desert, the undead, a grudge.
	d.traits = ["winter_born"]
	var blow := d.blow_fatigue()
	var init := d.current_initiative()
	Combatant.battle_place = ["snow", "field"]
	_check(d.current_resolve() == 45 and d.blow_fatigue() == blow - 2, "Winter-born in snow: +5 Resolve, blows tire less")
	Combatant.battle_place = ["desert", "field"]
	_check(d.current_initiative() == init - 10 and d.current_resolve() == 40, "Winter-born in the desert: -10 Initiative")
	d.traits = ["pious"]
	Combatant.battle_place = ["temperate", "field", "undead"]
	_check(d.current_resolve() == 50, "Pious against the undead: +10 Resolve")
	var hit_plain := 0
	Combatant.battle_place = []
	hit_plain = b.hit_chance(hero, foe, hero.cell)
	Combatant.battle_place = ["temperate", "field", "people"]
	_check(b.hit_chance(hero, foe, hero.cell) == hit_plain - 5, "Pious against bandits: -5 to hit")
	d.traits = ["grudge_keeper"]
	d.grudge = "orcs"
	Combatant.battle_faction = "orcs"
	_check(b.hit_chance(hero, foe, hero.cell) == hit_plain + 10, "Grudge-keeper against those who hurt them: +10 to hit")
	Combatant.battle_faction = "goblins"
	_check(d.current_resolve() == 35 and b.hit_chance(hero, foe, hero.cell) == hit_plain, "Grudge-keeper against others: -5 Resolve")
	d.traits = ["homesick"]
	d.home_region = 2
	Combatant.battle_region = 2
	_check(d.current_resolve() == 45, "Homesick at home: +5 Resolve")
	Combatant.battle_region = 3
	_check(d.current_resolve() == 40, "Homesick away: nothing in battle")
	Combatant.battle_place = []
	Combatant.battle_faction = ""
	Combatant.battle_region = -1
	_check(d.current_resolve() == 40, "outside a battle the place counts for nothing")


## Step 22b: the backgrounds' bonuses that count only in a battle fought there.
func _test_background_places() -> void:
	var m := Combatant.create("swordsman", _rng, false)
	m.traits = []
	var cases := [["rat_catcher", "goblins", "hit", 10], ["rat_catcher", "beasts", "hit", 10], ["barrow_warden", "undead", "resolve", 10],
		["salt_boiler", "snow", "initiative", -5], ["salt_boiler", "snow", "resolve", -5]]
	for c in cases:
		m.background_id = c[0]
		Combatant.battle_place = []
		var before := m.skill_mod(c[2])
		Combatant.battle_place = [c[1]]
		_check(m.skill_mod(c[2]) - before == int(c[3]), "%s: %+d %s against or in %s" % [c[0], c[3], c[2], c[1]])
		Combatant.battle_place = ["temperate", "field", "people"]
		_check(m.skill_mod(c[2]) == before, "%s: nothing elsewhere" % c[0])
	m.background_id = "tunnel_digger"
	_check(m.step_fatigue() > 0, "a Tunnel-digger tires on flat ground")
	Combatant.battle_place = ["temperate", "hills", "people"]
	_check(m.step_fatigue() == 0, "... and not on hills")
	# The battle names its enemy for them.
	var b := _make_battle()
	for pair in [["goblins", "goblins"], ["wolves", "beasts"], ["spiders", "beasts"], ["undead", "undead"], ["bandits", "people"]]:
		Game.pending_battle = {"faction": pair[0], "climate": "snow"}
		b._set_trait_place("forest")
		_check(Combatant.battle_place.has(pair[1]) and Combatant.battle_place.has("snow"), "a battle with %s counts as %s" % pair)
	Game.pending_battle = {}
	Combatant.battle_place = []
	Combatant.battle_faction = ""
	Combatant.battle_region = -1


## Step 22c: the battle counts what practises each stat, for the company only.
func _test_battle_practice() -> void:
	var b := _make_battle()
	var hero := _add_unit(b, "swordsman", GameData.TEAM_PLAYER, Vector2i(4, 3))
	var foe := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(5, 3))
	var foe2 := _add_unit(b, "raider", GameData.TEAM_ENEMY, Vector2i(6, 3))
	b.note_practice(hero, "melee_skill")
	b.note_practice(hero, "melee_skill")
	b.note_practice(foe, "melee_skill")
	_check(b._practice == {hero.data: {"melee_skill": 2}}, "the company's deeds are counted, not the enemy's")
	b._spend_fatigue(hero, 12)
	_check(hero.fatigue == 12 and b._practice[hero.data]["endurance"] == 12, "fatigue spent practises Endurance")
	b.turn_queue = [foe, foe2]
	_check(b.ahead_of_most(hero), "acting before both enemies")
	b.turn_queue = [foe2]
	_check(b.ahead_of_most(hero), "... before one of two")
	b.turn_queue = []
	_check(not b.ahead_of_most(hero), "... but not after both")
	foe2.has_waited = true
	b.turn_queue = [foe2]
	_check(not b.ahead_of_most(hero), "one who waited is not outrun")
	var ally := _add_unit(b, "militia", GameData.TEAM_PLAYER, Vector2i(4, 5))
	ally.ally = true
	b.note_practice(ally, "melee_skill")
	_check(not b._practice.has(ally.data), "allies do not practise")
	_check(b.practice_summary().contains("melee_skill=6.0"), "the balance runs' line (%s)" % b.practice_summary())


# ------------------------------------------------------------------ armor that wears down (step 20a-1)

## The blow split between Health and the armor, the armor given out, each piece's wear kept after the battle, mended,
## saved, and the stash's worn copies.
func _test_armor_wears() -> void:
	var b := _make_battle()
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	foe.data.set_gear("chest", "chainmail")
	for slot in ["legs", "feet"]:
		foe.data.set_gear(slot, "")
	_check(foe.armor_max() == 84 and foe.armor_now() == 84, "chainmail: 84 armor points (%d)" % foe.armor_max())
	# A sword lets 20% through and wears the rest at 1.0; step 33b-1: whole mail seals all of it off.
	_check(b.armor_split(u, foe, 20) == Vector2i(0, 20), "a blow of 20 on whole mail: nothing on Health, 20 off the mail (%s)" % b.armor_split(u, foe, 20))
	foe.armor_lost = 76
	_check(b.armor_split(u, foe, 20) == Vector2i(12, 8), "with 8 left the mail gives: what it cannot hold lands whole (%s)" % b.armor_split(u, foe, 20))
	foe.armor_lost = 84
	_check(foe.armor_now() == 0 and b.armor_split(u, foe, 20) == Vector2i(20, 0), "no armor left: the whole blow lands")
	foe.armor_lost = 0
	_check(b.armor_split(u, foe, 20, "find_the_gap") == Vector2i(20, 0), "find the gap: all through, nothing worn")
	u.data.set_gear("right_hand", "axe")
	_check(b.armor_split(u, foe, 20) == Vector2i(0, 26), "an axe on whole mail: nothing through, and the blow wears it at 1.3 (%s)" % b.armor_split(u, foe, 20))
	u.data.set_gear("right_hand", "hammer")
	_check(is_equal_approx(u.data.armor_through().x, GameData.WEAPON_ARMOR["mace"][0] + GameData.PIERCE_THROUGH), "a hammer's pierce: 5% more through")
	u.data.set_gear("right_hand", "sword")
	_check(b._blow_outcome(u, foe, 20) == Vector2i(0, 20), "the blow's outcome: Health and wear")
	_check(b.armor_line(u, foe).contains("84 of 84") and BattleHUD.armor_tip_for(foe.data, 84, 0).contains("Chainmail 84"), "the odds and the tooltip tell the armor")
	# Kept after the battle, on the pieces: the body first, then the legs.
	foe.data.set_gear("legs", "leather_leggings")
	foe.armor_lost = 90
	foe.armor_back = 0
	b._fought_by[foe.data] = foe
	foe.team = GameData.TEAM_PLAYER
	b._keep_wear()
	_check(foe.data.armor_wear == {"chest": 84, "legs": 6}, "90 lost: the mail whole, then 6 off the leggings (%s)" % foe.data.armor_wear)
	_check(foe.data.armor_left() == foe.data.total_armor() - 90, "what is left counts every piece")
	_check(Combatant.from_dict(foe.data.to_dict()).armor_wear == {"chest": 84, "legs": 6}, "saved and loaded worn")
	foe.data.mend_armor(5)
	_check(foe.data.armor_wear == {"chest": 69, "legs": 6}, "mended: the most worn first, 5 points of mending 15 of armor (%s)" % foe.data.armor_wear)
	foe.data.set_gear("chest", "plate_armor")
	_check(not foe.data.armor_wear.has("chest"), "another piece comes whole")
	b._fought_by.clear()
	# The stash's worn copies.
	var kept := Game.stash.duplicate()
	var kept_wear := Game.stash_wear.duplicate(true)
	Game.stash.clear()
	Game.stash_wear.clear()
	Game.stash_add("chainmail", 10)
	Game.stash_add("chainmail")
	Game.stash_add("chainmail", 5)
	_check([0, 1, 2].map(func(i): return Game.stash_entry_wear(i)) == [0, 5, 10], "a whole copy first, then the least worn")
	_check(Game.smith_cost() == roundi(int(GameData.item("chainmail")["price"]) * Game.SMITH_SHARE * 15 / 84.0), "the smith asks by the points lost (%d)" % Game.smith_cost())
	_check(Game.take_stash_wear(2) == 10, "a copy taken out takes its wear")
	Game.stash.remove_at(2)
	Game.stash.remove_at(1)
	_check(Game.stash_entry_wear(0) == 0 or Game.stash_entry_wear(0) == 5, "a copy that left without its wear: the list follows the stash")
	Game.stash.clear()
	Game.stash_wear.clear()
	Game.stash_add("chainmail", 42)
	Game._mend_all(Game.MEND_PER_DAY_CAMPING)
	_check(Game.stash_entry_wear(0) == 42 - Game.MEND_PER_DAY_CAMPING * GameData.ARMOR_SCALE, "the stash mends in camp too (armor three points to one)")
	_check(GameData.worn_text("chainmail", 14).contains("70 of 84"), "worn: 70 of 84 armor left")
	# Step 20a-2: weapons and shields wear too.
	_check(GameData.item_points("sword") == 60 and GameData.item_points("war_axe") == 70 and GameData.item_points("wooden_shield") == 30
		and GameData.item_points("bite") == 0 and GameData.item_points("chainmail") == 84, "durability: a sword 60, a war axe 70, a wooden shield 30, a bite none")
	var smith := u.data
	smith.set_gear("left_hand", "wooden_shield")
	_check(not smith.wear_gear("right_hand", 59) and smith.durability_left("right_hand") == 1 and not smith.worn_out("right_hand"), "59 of 60 worn: still whole enough")
	_check(smith.wear_gear("right_hand", 5) and smith.worn_out("right_hand"), "worn out at 0")
	_check(GameData.worn_text("sword", 60).contains("durability 0 of 60") and GameData.wear_tip("sword").contains("less damage")
		and GameData.wear_tip("wooden_shield").contains("breaks"), "the texts tell durability, and what wears it")
	smith.mend_armor(10)
	_check(smith.durability_left("right_hand") == 10 and not smith.worn_out("right_hand"), "mended like armor")
	_check(Combatant.from_dict(smith.to_dict()).durability_left("right_hand") == 10, "saved and loaded")
	Game.stash.clear()
	Game.stash_wear.clear()
	Game.stash_add("sword", 25)
	_check(Game.stash_entry_wear(0) == 25 and Game.smith_cost() == roundi(80 * Game.SMITH_SHARE * 25 / 60.0), "a worn sword in the stash, and its mending's price")
	Game.stash = kept
	Game.stash_wear = kept_wear


## Step 33b-1: armor that holds: five conditions, each a seal off the weapon's penetration; the dagger and Find the gap;
## every armor point tripled, beasts too; mending and old saves in the new points.
func _test_armor_holds() -> void:
	var c := GameData.armor_condition
	_check([c.call(100, 100), c.call(80, 100), c.call(79, 100), c.call(60, 100), c.call(59, 100), c.call(40, 100), c.call(39, 100),
		c.call(20, 100), c.call(19, 100), c.call(1, 100), c.call(0, 100), c.call(5, 0)] == [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, -1, -1],
		"five conditions: Whole from 80%, Scuffed 60%, Worn 40%, Battered 20%, Broken below; none left, gone")
	_check([0, 1, 2, 3, 4, -1].map(func(i): return roundi(100 * GameData.condition_seal(i))) == [60, 45, 30, 15, 0, 0], "their seals: 60, 45, 30, 15, none")
	var b := _make_battle()
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "mace")
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	foe.data.set_gear("chest", "chainmail")
	for slot in ["legs", "feet"]:
		foe.data.set_gear(slot, "")
	u.data.set_gear("right_hand", "club")  # a blunt weapon: 30% through, wears at 1.3
	var steps := []
	for left in [84, 60, 40, 24, 8]:
		foe.armor_lost = 84 - left
		steps.append(b.armor_split(u, foe, 20).x)
	_check(steps == [0, 0, 0, 3, 14], "a club's 20 on mail: nothing to Health until it is battered, then only past the seal (%s)" % [steps])
	foe.armor_lost = 84 - 24
	_check(foe.layer_condition(false) == 3 and b.armor_line(u, foe).contains("battered"), "the odds name the armor's condition")
	_check(BattleHUD.armor_tip_for(foe.data, 24, 0).contains("Battered: blows reach Health only with more than 15% penetration"),
		"the armor's tooltip tells its condition and what it lets through")
	foe.armor_lost = 0
	# Armor left unmended starts worn: the condition is against the pieces' whole points.
	foe.data.set_wear("chest", 60)
	_check(foe.layer_condition(false) == 3, "mail 60 worn from an earlier fight starts the battle battered")
	foe.data.set_wear("chest", 0)
	# The dagger: 20% through, and Find the gap straight to Health at -20 to hit.
	u.data.set_gear("right_hand", "dagger")
	_check(is_equal_approx(u.data.armor_through().x, 0.2), "a dagger lets 20% through, not 40%")
	_check(b.armor_split(u, foe, 20).x == 0 and b.armor_split(u, foe, 20, "find_the_gap") == Vector2i(20, 0), "whole mail stops a stab; Find the gap goes through all of it")
	_check(b.action_hit(u, "find_the_gap") == -20 and b.action_desc(u, "find_the_gap").contains("20% less to hit"), "Find the gap: -20 to hit")
	u.data.skills = ["seam_finder", "between_the_plates"]
	_check(b.action_hit(u, "find_the_gap") == 0 and b.action_cooldown(u, "find_the_gap") == 1, "Seam-finder and Between the plates: no penalty, every turn")
	u.data.skills = []
	# Every armor point tripled; the beasts' hide by their tier.
	_check(GameData.item_points("chainmail") == 84 and GameData.item_points("gambeson") == 18
		and GameData.item_points("plate_armor") == 165 and GameData.item_points("helmet") == 24, "armor three times: gambeson 18, chainmail 84, plate 165, a helmet 24")
	var hide := func(kit): return int(GameData.KITS[kit].get("natural_armor", 0))
	for line in [["wolf", "warg", "dire_wolf"], ["giant_spider", "spitting_spider", "spider_broodmother"], ["boar", "great_boar", "razorback"],
			["gold_ant", "ant_soldier", "ant_queen"]]:
		_check(hide.call(line[0]) < hide.call(line[1]) and hide.call(line[1]) < hide.call(line[2]), "%s: the stronger, the more hide (%s)" % [line[0], line.map(hide)])
	_check(hide.call("wolf") == 24 and not GameData.SKILLS.has("thick_hide"), "a wolf's hide 24; Thick hide is in the numbers since step 38")
	# Mending: a point of mending is three of armor, one of durability; old saves' armor wear tripled.
	var m := foe.data
	m.set_wear("chest", 30)
	m.set_gear("right_hand", "sword")
	m.set_wear("right_hand", 4)
	_check(m.wear_units() == 14, "30 armor lost is 10 points of mending, 4 of a sword's durability 4 (%d)" % m.wear_units())
	m.mend_armor(5)
	_check(int(m.armor_wear.get("chest", 0)) == 15 and int(m.armor_wear.get("right_hand", 0)) == 4, "5 points of mending: 15 of armor, the most worn first (%s)" % m.armor_wear)
	m.set_wear("chest", 10)
	m.bag = [{"id": "helmet", "lost": 4}, {"id": "dagger", "lost": 4}]
	m.scale_armor_wear(GameData.ARMOR_SCALE)
	_check(int(m.armor_wear["chest"]) == 30 and int(m.armor_wear["right_hand"]) == 4 and int(m.bag[0]["lost"]) == 12 and int(m.bag[1]["lost"]) == 4,
		"an old save's armor wear tripled, a weapon's durability as it was")
	m.bag = []
	m.armor_wear = {}


## Step 33b-2: the cleaver, the flail and the polearm as types: their numbers, the weapons moved, their actions and rules,
## their branches.
func _test_new_types() -> void:
	for family in ["cleaver", "flail", "polearm"]:
		_check(GameData.WEAPON_FAMILIES.has(family) and GameData.WEAPON_ARMOR.has(family) and GameData.WEAPON_KINDS.has(family)
			and GameData.WEAPON_DURABILITY.has(family) and GameData.FAMILY_BLOW_FATIGUE.has(family) and GameData.FAMILY_ACTIONS.has(family),
			"%s: a type with all its numbers" % family)
		var third := str(GameData.THIRD_ACTIONS.get(family, ""))
		_check(GameData.ACTIONS.has(third) and GameData.SKILLS.has(third) and int(GameData.SKILLS[third]["tier"]) == 6, "%s: its third action and its skill (%s)" % [family, third])
	for branch in ["cleavers", "flails", "polearms"]:
		var tiers: Array = GameData.branch_skills(branch).map(func(id): return GameData.skill_tier(id))
		tiers.sort()
		_check(tiers == [1, 2, 3, 4, 5, 6, 7, 8], "the %s branch: eight tiers (%s)" % [branch, tiers])
	_check(GameData.SKILL_TREE_VERSION == 11, "a new tree: everyone's points come back")
	for id in ["cleaver", "orc_cleaver", "orc_butcher_slab", "orc_maw_cleaver", "orc_great_cleaver", "orc_gutripper"]:
		_check(GameData.WEAPONS[id]["family"] == "cleaver", "%s is a cleaver" % id)
	_check(GameData.WEAPONS["flail"]["family"] == "flail" and GameData.WEAPONS["the_toll_taker"]["family"] == "axe", "the flail is a flail; the Toll-taker stays an axe")
	for id in ["goblin_pole_cleaver", "goblin_crows_beak", "goblin_gutting_glaive", "goblin_moonhook"]:
		_check(GameData.WEAPONS[id]["family"] == "polearm" and GameData.item_actions(id) == ["strike", "pull_down", "sweep"], "%s is a polearm" % id)
	_check(GameData.item_details("cleaver").contains("grievous wound") and GameData.item_details("flail").contains("swings around shields")
		and GameData.item_details("goblin_moonhook").contains("A polearm"), "the tooltips say what each type does")
	var b := _make_battle()
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "cleaver")
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	for slot in ["legs", "feet"]:
		foe.data.set_gear(slot, "")
	_check(u.data.action_ids().slice(0, 2) == ["chop", "open_the_wound"], "a cleaver: Chop and Open the wound (%s)" % [u.data.action_ids()])
	u.data.skills = ["hack_away"]
	_check(u.data.action_ids().has("hack_away"), "Hack away with its skill")
	u.data.skills = []
	# Grievous wounds: 6 Health into flesh, 4 with Let it run, any with Open the wound; a sword none.
	_check(b.grievous_min(u) == GameData.GRIEVOUS_MIN and b.grievous_min(u, "open_the_wound") == 1, "a grievous wound from 6 Health, from any with Open the wound")
	u.data.skills = ["let_it_run"]
	_check(b.grievous_min(u) == GameData.GRIEVOUS_MIN_SKILLED, "Let it run: from 4")
	u.data.skills = []
	b.open_grievous(u, foe, 5)
	_check(foe.bleed_turns == 0, "5 Health: no grievous wound")
	b.open_grievous(u, foe, 6)
	_check(foe.bleed_turns == GameData.BLEED_TURNS and foe.bleed == GameData.BLEED_DAMAGE, "6 Health: it bleeds")
	var bleeding := b._blow_outcome(u, foe, 20).x
	foe.bleed_turns = 0
	foe.bleed = 0
	u.data.skills = ["the_butchers_block"]
	foe.bleed_turns = 2
	_check(b._blow_outcome(u, foe, 20).x > bleeding, "the butcher's block: harder on the bleeding")
	foe.bleed_turns = 0
	u.data.skills = []
	var sword := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 4), "sword")
	_check(b.grievous_min(sword) == 0, "a sword opens no grievous wound")
	# Open the wound meets the armor one condition more worn.
	foe.data.set_gear("chest", "chainmail")
	foe.armor_lost = 84 - 24  # battered: seal 15%; one worse, broken: none
	_check(b.armor_split(u, foe, 20, "open_the_wound").x > b.armor_split(u, foe, 20).x, "Open the wound finds the gaps of battered mail")
	foe.armor_lost = 0
	_check(b.action_desc(u, "open_the_wound").contains("one condition more worn"), "and says so")
	# The flail: every flail ignores shields; Whirl strikes whoever steps next to it.
	var flail := _armed(b, GameData.TEAM_ENEMY, Vector2i(7, 3), "flail")
	_check(b.breaks_shield(flail), "a flail swings around shields")
	_check(flail.data.action_ids().slice(0, 2) == ["bash", "daze"], "a flail: Bash and Ring the helm")
	flail.whirling = true
	_check(b.whirl_threats(sword, Vector2i(5, 4), Vector2i(6, 3)).has(flail) and not b.whirl_threats(sword, Vector2i(7, 4), Vector2i(6, 3)).has(flail),
		"a whirling flail strikes whoever steps next to it, not who was there already")
	flail.whirl_struck.append(sword)
	_check(not b.whirl_threats(sword, Vector2i(5, 4), Vector2i(6, 3)).has(flail), "... each once")
	flail.clear_stances()
	_check(not flail.whirling and flail.whirl_struck.is_empty(), "it stops at their next turn")
	_check(b.action_hit(flail, "whirl_blow") == GameData.WHIRL_HIT, "Whirl's free blows: -15")
	flail.data.skills = ["never_still"]
	_check(b.action_hit(flail, "whirl_blow") == GameData.WHIRL_HIT + 10, "Never still: only -5")
	flail.data.skills = []
	var before := b.hit_chance(foe, u, foe.cell)
	foe.wrapped = true
	_check(b.hit_chance(foe, u, foe.cell) == maxi(5, before - GameData.WRAP_LESS), "a wrapped weapon strikes less surely")
	foe.wrapped = false
	# The polearm: Strike and Pull down; the hook drags one tile closer, off balance; Cleave the helm aims at the head.
	var pole := _armed(b, GameData.TEAM_PLAYER, Vector2i(2, 6), "goblin_pole_cleaver")
	var far := _armed(b, GameData.TEAM_ENEMY, Vector2i(4, 6), "sword")
	_check(b.pull_cell(pole, far) == Vector2i(3, 6), "the hook drags a tile closer")
	far.cell = Vector2i(3, 6)
	_check(b.pull_cell(pole, far) == Battle.NO_CELL, "... and not one already next to them")
	_check(b.ap_lost(pole, "pull_down") == GameData.SWEEP_AP, "Pull down: off balance")
	pole.data.skills = ["off_the_horse", "cleave_the_helm"]
	_check(b.ap_lost(pole, "pull_down") == GameData.SWEEP_AP + 1 and b.action_cooldown(pole, "pull_down") == 2, "Off the horse: 1 AP more, sooner again")
	_check(pole.data.action_ids().has("cleave_the_helm") and b.head_chance(pole, far, "cleave_the_helm") == GameData.HEAD_HIT_MELEE + 40, "Cleave the helm: 60% at the head")
	pole.data.skills = ["hedge_and_hook"]
	_check(b.hook_threats(far, Vector2i(3, 9), Vector2i(2, 8)).has(pole) and not b.hook_threats(far, Vector2i(2, 8), Vector2i(2, 7)).has(pole),
		"Hedge and hook: whoever steps into the reach")
	pole.hook_used = true
	_check(not b.hook_threats(far, Vector2i(3, 9), Vector2i(2, 8)).has(pole), "... once between their turns")


## Step 20a-3: the three armor branches' rules (what happens during a hit is played out in the battle input test).
func _test_armor_branches() -> void:
	var b := _make_battle()
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	for slot in ["legs", "feet"]:
		foe.data.set_gear(slot, "")
	_check(GameData.item("scale_coat")["type"] == "medium" and GameData.item("chainmail")["type"] == "medium" and GameData.item("coat_of_plates")["type"] == "heavy"
		and int(GameData.item("tunic")["fatigue"]) == 0, "a scale coat and chainmail are medium, a coat of plates heavy, a tunic weighs nothing")
	_check(GameData.item_summary("scale_coat").begins_with("medium armor"), "the summary says medium")
	# Light: hard to pin (step 35a: by the Load, Room 0; step 35b: no surrounding bonus at all).
	foe.data.endurance = 100
	foe.data.test_load = 6
	foe.data.skills = ["hard_to_pin"]
	var mate := _armed(b, GameData.TEAM_PLAYER, Vector2i(5, 2), "sword")
	_check(b.surround_bonus(u, foe) == 0, "hard to pin: no surrounding bonus (%d)" % b.surround_bonus(u, foe))
	foe.data.test_load = 26
	_check(b.surround_bonus(u, foe) == 5, "... half of it at half strength (%d)" % b.surround_bonus(u, foe))
	foe.data.test_load = 6
	b.units.erase(mate)
	# Medium: well oiled, rings that turn.
	foe.data.set_gear("chest", "chainmail")
	foe.data.test_load = 30  # a mail kit
	foe.data.skills = []
	foe.armor_lost = 70  # step 33b-1: broken mail, 14 of 84 left, so blows find flesh
	var plain := b.armor_split(u, foe, 10)
	foe.data.skills = ["well_oiled"]
	_check(b.armor_split(u, foe, 10).y < plain.y, "well oiled: the armor wears a quarter less (%s against %s)" % [b.armor_split(u, foe, 10), plain])
	foe.data.skills = ["rings_that_turn"]
	_check(b.armor_split(u, foe, 10).x < plain.x, "rings that turn: a sword lets less through")
	u.data.set_gear("right_hand", "club")
	var club := b.armor_split(u, foe, 10)
	foe.data.skills = []
	_check(b.armor_split(u, foe, 10) == club, "... a club as much as ever")
	foe.armor_lost = 0
	u.data.set_gear("right_hand", "sword")
	# Heavy: no gap to find, arrows glance off, the last plate, rooted.
	foe.data.set_gear("chest", "plate_armor")
	foe.data.test_load = 52  # a plate kit
	foe.data.skills = ["no_gap_to_find"]
	_check(b.armor_split(u, foe, 20, "find_the_gap").x < 20 and b.armor_split(u, foe, 20, "find_the_gap").y > 0, "no gap to find: only half goes through")
	foe.data.skills = []
	u.data.set_gear("right_hand", "bow")
	foe.armor_lost = foe.armor_max() - 10  # step 33b-1: broken plate, so an arrow finds flesh
	var shot := b.damage_range(u, foe)
	foe.data.skills = ["arrows_glance_off"]
	_check(b.damage_range(u, foe).y < shot.y, "arrows glance off a man in plate")
	foe.armor_lost = 0
	u.data.set_gear("right_hand", "greatsword")
	foe.data.skills = ["the_last_plate"]
	foe.data.max_hp = 40
	foe.data.hp = 40
	_check(b._blow_outcome(u, foe, 200).x == 10, "the last plate: no hit takes more than a quarter of the Health (%s)" % b._blow_outcome(u, foe, 200))
	foe.armor_lost = foe.armor_max()
	_check(b._blow_outcome(u, foe, 200).x > 10, "... once the armor is below half")
	foe.armor_lost = 0
	foe.data.skills = ["rooted"]
	_check(b.immovable(foe), "rooted: nothing moves them in plate")
	foe.data.set_gear("chest", "chainmail")
	foe.data.test_load = 30
	_check(not b.immovable(foe), "... not in mail")
	foe.data.test_load = -1


# ------------------------------------------------------------------ the AI and balance (step 18h)

## Stronger warbands' people are born higher and learn more; some carry a second weapon, with the skill for it; the AI
## trades places with a friend in trouble; the balance runs' tally.
func _test_enemies_grow() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 18
	var low := 0
	var high := 0
	var two := 0
	var wrong := 0
	for i in 40:
		var weak := Combatant.create("raider", dice, true, "human", 0)
		var strong := Combatant.create("raider", dice, true, "human", 3)
		low += weak.level
		high += strong.level
		for m in [weak, strong]:
			if m.has_two_weapons():
				two += 1
				if not m.has_skill("one_in_each") or not GameData.fits_left_hand(m.gear("left_hand")):
					wrong += 1
	_check(high - low >= 40 * (int(GameData.TIER_LEVELS[3]) - 0.5), "a strength 3 warband's raiders are born %d levels higher (%d against %d)" % [GameData.TIER_LEVELS[3], high, low])
	_check(two > 0 and wrong == 0, "some raiders carry two weapons (%d), always with One in each hand" % two)
	var beast_kit: String = GameData.KITS.keys().filter(func(k): return Combatant.create(k, dice, true).is_beast())[0]
	_check(Combatant.create(beast_kit, dice, true, "human", 3).skills == GameData.KITS[beast_kit].get("skills", []),
		"beasts learn nothing but their kit's, whatever the warband")
	# Trade places: a fresh fighter takes the place of a badly hurt friend at the front.
	var b := _make_battle()
	var ai := BattleAI.new(b)
	var fresh := _armed(b, GameData.TEAM_ENEMY, Vector2i(6, 3), "sword", ["trade_places"])
	var hurt := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	var foe := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	hurt.data.hp = int(hurt.data.max_hp * 0.25)
	_check(ai.trade_pick(fresh) == hurt, "the AI takes the place of a friend at the front with a quarter of their Health")
	hurt.data.hp = hurt.data.max_hp
	_check(ai.trade_pick(fresh) == null, "... but not of a friend still whole")
	hurt.data.hp = int(hurt.data.max_hp * 0.25)
	foe.cell = Vector2i(4, 6)
	_check(ai.trade_pick(fresh) == null, "... nor of one with nobody next to them")
	foe.cell = Vector2i(4, 3)
	fresh.ap = 3
	_check(ai.trade_pick(fresh) == null, "... nor without the AP for a blow after it")
	b.tally(fresh, "trade_places")
	b.tally(fresh, "trade_places")
	b.tally(foe, "halt")
	_check(b.tally_summary() == "company halt=1 | enemies trade_places=2", "the balance runs' line (%s)" % b.tally_summary())


# ------------------------------------------------------------------ the weapon branches (step 18b)

## A fighter with this weapon and these skills, nothing else in the hands, ready to act.
## Step 20b: head hits (the helmet's own layer, a quarter more damage, by chance and action; none on beasts) and the
## weapons' damage kinds (Rings that turn takes every cut; the summaries say the kind; Spread the blow's other layer).
func _test_head_hits() -> void:
	var b := _make_battle()
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	foe.data.set_gear("chest", "chainmail")
	foe.data.set_gear("head", "helmet")
	for slot in ["legs", "feet"]:
		foe.data.set_gear(slot, "")
	# Two layers: the helmet's and the rest.
	_check(foe.data.has_head() and foe.data.head_armor() == 24 and foe.data.body_armor() == 84 and foe.armor_now() == 108,
		"two layers: head 24 (the helmet), body 84 (%d, %d)" % [foe.data.head_armor(), foe.data.body_armor()])
	# Where a hit lands.
	_check(b.head_chance(u, foe) == GameData.HEAD_HIT_MELEE and b.head_chance(u, foe, "overhead_cut") == GameData.HEAD_HIT_MELEE + 20,
		"a blow lands on the head 20%% of the time, the Headsman's cut 40%%")
	var archer := _armed(b, GameData.TEAM_PLAYER, Vector2i(1, 3), "bow")
	_check(b.head_chance(archer, foe) == GameData.HEAD_HIT_RANGED, "a shot 15%")
	var wolf := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(8, 3))
	_check(not wolf.data.has_head() and b.head_chance(u, wolf) == 0 and wolf.data.head_armor() == 0, "a beast is never hit on the head")
	b.force_part = "head"
	_check(not b._roll_head(u, wolf) and b._roll_head(u, foe), "the tests can pick the part (never a head a body lacks)")
	b.force_part = ""
	var heads := 0
	for i in 400:
		if b._roll_head(u, foe):
			heads += 1
	_check(heads > 40 and heads < 130, "rolled, about one hit in five lands on the head (%d of 400)" % heads)
	# A head hit: a quarter more, on the helmet alone.
	_check(b._blow_outcome(u, foe, 20) == Vector2i(0, 20), "a body hit of 20 on whole mail: nothing on Health, 20 off the mail")
	_check(b._blow_outcome(u, foe, 20, "", true) == Vector2i(1, 24),
		"a head hit of 20 is 25: the whole helmet holds 24 and gives, 1 more lands (%s)" % b._blow_outcome(u, foe, 20, "", true))
	foe.head_lost = 24
	_check(foe.head_now() == 0 and foe.body_now() == 84 and b._blow_outcome(u, foe, 20, "", true) == Vector2i(25, 0),
		"the helmet gone: a head hit lands whole, the body's layer untouched")
	_check(b.armor_line(u, foe).contains("Head (20%)") and b.armor_line(u, foe).contains("no helmet"), "the odds give the head's own line")
	foe.head_lost = 0
	_check(b.armor_line(u, foe).contains("helmet -") and b.armor_line(u, foe).contains("24 of 24"), "... with the helmet's wear")
	# Kept after the battle: the helmet its own, the body its own.
	foe.armor_lost = 5
	foe.head_lost = 3
	foe.team = GameData.TEAM_PLAYER
	b._fought_by[foe.data] = foe
	b._keep_wear()
	_check(foe.data.armor_wear == {"chest": 5, "head": 3}, "after the battle, the mail and the helmet each keep their own wear (%s)" % foe.data.armor_wear)
	_check(foe.data.head_left() == 21 and foe.data.body_left() == 79, "and their layers read it back")
	foe.data.wear_armor(50)
	_check(int(foe.data.armor_wear.get("head", 0)) == 3, "body losses never spill onto the helmet")
	foe.data.armor_wear.clear()
	b._fought_by.clear()
	# The sheet: body and head.
	_check(BattleHUD.armor_value(foe.data, 84, 24) == "84/84, head 24/24" and BattleHUD.armor_tip_for(foe.data, 84, 24).contains("head 24 of 24"),
		"the sheet shows both layers, and the tooltip says what each is")
	_check(BattleHUD.armor_value(wolf.data, wolf.body_now(), 0) == "%d/%d" % [wolf.body_now(), wolf.data.body_armor()], "a beast: one layer")
	# Spread the blow: what would break the body's layer goes on the helmet (step 35a: at a medium Load).
	foe.data.endurance = 100
	foe.data.test_load = 30
	foe.data.skills = ["spread_the_blow"]
	foe.spread_used = 0
	foe.armor_lost = 0
	foe.head_lost = 0
	var spread := b._armor_skills_on_hit(u, foe, Vector2i(5, 96), 1, 50)
	_check(spread.y == 83 and foe.head_lost == 13, "spread the blow: the mail keeps a point, the helmet takes the rest (%s, helmet %d)" % [spread, foe.head_lost])
	foe.head_lost = 0
	var second := b._armor_skills_on_hit(u, foe, Vector2i(5, 96), 1, 50)
	foe.head_lost = 0
	var third := b._armor_skills_on_hit(u, foe, Vector2i(5, 96), 1, 50)
	_check(second.y == 83 and third.y == 96 and foe.spread_used == GameData.SPREAD_TIMES, "spread the blow: twice a battle, not a third time (%s, %s)" % [second, third])
	foe.data.skills = []
	foe.head_lost = 0
	# Damage kinds.
	_check(GameData.weapon_kind("sword") == "cut" and GameData.weapon_kind("axe") == "cut" and GameData.weapon_kind("spear") == "pierce" \
		and GameData.weapon_kind("club") == "blunt" and GameData.weapon_kind("dagger") == "pierce" and GameData.weapon_kind("warg_bite") == "blunt",
		"every weapon cuts, pierces or crushes")
	for id in GameData.WEAPONS:
		_check(["cut", "pierce", "blunt"].has(GameData.weapon_kind(id)), "%s has a damage kind" % id)
	_check(b.attack_kind(u) == "cut" and b.attack_kind(u, "shield_bash") == "blunt", "a sword cuts; a shield bash crushes")
	_check(GameData.item_summary("sword").contains("cuts") and GameData.item_summary("helmet").contains("head armor"),
		"the summaries say how a weapon wounds and what a helmet covers")
	foe.data.skills = ["rings_that_turn"]
	foe.armor_lost = 70  # step 33b-1: broken mail (14 of 84), so the cut gets through at all
	var cut := b.armor_split(u, foe, 10)
	u.data.set_gear("right_hand", "spear")
	var thrust := b.armor_split(u, foe, 10)
	foe.data.skills = []
	var bare := b.armor_split(u, foe, 10)
	foe.armor_lost = 0
	_check(cut.x < thrust.x and thrust.x <= bare.x and cut.x < bare.x, "rings that turn: a cut lets 20%% less through, a thrust 10%% (%s, %s, %s)" % [cut, thrust, bare])
	foe.data.test_load = -1


## Step 20c: injuries during battle: the chance by the blow's share of full Health, beasts, the undead and objects, the injury
## by kind and part, the same injury twice, Endurance among the stats, the tooltip.
func _test_battle_injuries() -> void:
	var b := _make_battle()
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	foe.data.max_hp = 40
	foe.data.hp = 40
	_check(b.injury_chance(foe, 9) == 0.0, "a blow under a quarter of full Health never injures")
	_check(is_equal_approx(b.injury_chance(foe, 10), GameData.INJURY_CHANCE_LOW), "a quarter: 25%")
	_check(is_equal_approx(b.injury_chance(foe, 15), 0.5), "three eighths: halfway, 50%% (%.2f)" % b.injury_chance(foe, 15))
	_check(is_equal_approx(b.injury_chance(foe, 30), GameData.INJURY_CHANCE_HIGH), "half or more: 75%")
	var wolf := _add_unit(b, "wolf", GameData.TEAM_ENEMY, Vector2i(8, 3))
	var wolf_hp := wolf.data.max_hp
	_check(b.injury_chance(wolf, ceili(wolf_hp * 0.4)) == 0.0 and is_equal_approx(b.injury_chance(wolf, ceili(wolf_hp * 0.5)), GameData.INJURY_CHANCE_HIGH),
		"a beast only from half its Health")
	var bones := _add_unit(b, "skeleton", GameData.TEAM_ENEMY, Vector2i(8, 6))
	_check(b.injury_chance(bones, 999) == 0.0, "the undead are never injured")
	# Which injury: by kind and part, every one a real injury of a known stat.
	_check(Battle.injuries_for("cut", true) == ["cut_brow", "cut_scalp"] and Battle.injuries_for("blunt", false) == ["cracked_ribs", "bruised_arm"],
		"a cut to the head, a crushing blow to the body")
	for part in GameData.BATTLE_INJURIES:
		for kind in ["cut", "pierce", "blunt"]:
			for id in GameData.BATTLE_INJURIES[part][kind]:
				_check(GameData.INJURIES.has(id) and GameData.INJURY_STATS.has(str(GameData.INJURIES[id]["stat"])), "%s is an injury of a known stat" % id)
	# The same injury twice: the worse penalty, the days added; another stacks; Endurance can be hurt.
	var c := foe.data
	c.injuries.clear()
	var attack := c.melee_skill
	c.add_injury("slashed_arm", "melee_skill", -5, 3.0)
	c.add_injury("slashed_arm", "melee_skill", -10, 4.0)
	_check(c.injuries.size() == 1 and int(c.injury("slashed_arm")["amount"]) == -10 and is_equal_approx(float(c.injury("slashed_arm")["days_left"]), 7.0)
		and c.melee_skill == attack - 10, "the same injury twice: one, the worse penalty, the days added")
	c.add_injury("slashed_arm", "melee_skill", -3, 1.0)
	_check(int(c.injury("slashed_arm")["amount"]) == -10 and c.melee_skill == attack - 10 and is_equal_approx(float(c.injury("slashed_arm")["days_left"]), 8.0),
		"a lighter copy only adds its days")
	c.add_injury("bruised_arm", "melee_skill", -8, 2.0)
	_check(c.injuries.size() == 2 and c.melee_skill == attack - 18, "different injuries stack, even on the same stat")
	var endurance := c.endurance
	c.add_injury("pierced_side", "endurance", -15, 5.0)
	_check(c.endurance == endurance - 15, "an injury can take Endurance")
	c.tick_injuries(10.0)
	_check(c.injuries.is_empty() and c.melee_skill == attack and c.endurance == endurance, "and they all heal")
	_check(BattleHUD.injuries_tip().contains("25%") and BattleHUD.injuries_tip().contains("75%"), "the tooltip gives the chances")


## Step 20d: lasting injuries: their penalty once and for good, never twice, never healed, saved and loaded, by blow, the
## scarred recruits' price, the tooltip.
func _test_lasting_injuries() -> void:
	var c := Combatant.create_recruit("farmer", _rng, "human")
	c.injuries.clear()
	var aim := c.ranged_skill
	var rdef := c.ranged_defense
	var had := c.scars.duplicate()
	c.scars.clear()
	_check(c.add_scar("lost_eye") and c.ranged_skill == aim - 10 and c.ranged_defense == rdef - 5, "a lost eye: -10 Aim, -5 Ranged Def., for good")
	_check(not c.add_scar("lost_eye") and c.ranged_skill == aim - 10, "never the same scar twice")
	_check(not c.add_scar("no_such_scar"), "an unknown scar is refused")
	c.tick_injuries(999.0)
	_check(c.scars == ["lost_eye"] and c.ranged_skill == aim - 10, "scars never heal")
	var back := Combatant.from_dict(c.to_dict())
	_check(back.scars == ["lost_eye"] and back.ranged_skill == c.ranged_skill, "saved and loaded, the penalty not taken twice")
	var old := c.to_dict()
	old.erase("scars")
	_check(Combatant.from_dict(old).scars.is_empty(), "an older save has none")
	_check(Combatant.scar_text("bad_knee").contains("Initiative") and Combatant.scar_text("bad_knee").contains("Endurance"), "the text names every stat it takes")
	var dice := RandomNumberGenerator.new()
	dice.seed = 3
	for id in GameData.LASTING_INJURIES:
		c.add_scar(id)
	_check(c.random_scar(dice) == "", "with every scar, none is left to draw")
	# By blow: the part and the kind.
	_check(Battle.scar_for("cut", true) == "lost_eye" and Battle.scar_for("blunt", true) == "broken_nose" and Battle.scar_for("pierce", false) == "ruined_lung",
		"a blow's scar by part and kind")
	for part in GameData.LASTING_BY_BLOW:
		for kind in GameData.LASTING_BY_BLOW[part]:
			_check(GameData.LASTING_INJURIES.has(GameData.LASTING_BY_BLOW[part][kind]), "%s %s leaves a known scar" % [part, kind])
	for id in GameData.LASTING_INJURIES:
		for stat in GameData.LASTING_INJURIES[id]["stats"]:
			_check(stat in c and int(GameData.LASTING_INJURIES[id]["stats"][stat]) < 0, "%s takes from %s" % [id, stat])
	# Scarred recruits: some, and for less.
	var scarred := 0
	var pick := RandomNumberGenerator.new()
	pick.seed = 11
	for i in 400:
		var r := Combatant.create_recruit("farmer", pick, "human")
		if not r.scars.is_empty():
			scarred += 1
	_check(scarred > 10 and scarred < 70, "about one recruit in twelve comes scarred (%d of 400)" % scarred)
	_check(is_equal_approx(GameData.SCARRED_PRICE, 0.75), "and asks a quarter less")
	_check(BattleHUD.scars_tip().contains("never heals") and BattleHUD.scars_line(back).contains("Lost eye"), "the line and its tooltip")


func _armed(b: Battle, team: int, cell: Vector2i, weapon_id: String, skills: Array = []) -> BattleUnit:
	var u := _add_unit(b, "raider", team, cell)
	u.data.set_gear("left_hand", "")
	u.data.set_gear("chest", "")
	u.data.set_gear("head", "")
	u.data.set_gear("right_hand", weapon_id)
	u.data.set_gear("usable", "")
	u.data.supply_ammo()  # step 23h-2: a bow or a crossbow comes with its quiver
	u.data.skills = skills.duplicate()
	u.ap = u.data.max_ap
	return u


## What each branch's skills do to their weapon's blows and actions, and that they do nothing for another weapon.
func _test_weapon_branches() -> void:
	# The rhythm every branch keeps: tier 1 the plain blow, tier 2 the fatigue, tier 4 every blow, tier 6 the third action.
	for family in GameData.THIRD_ACTIONS:
		var branch: String = GameData.SKILL_BRANCHES.keys().filter(func(id): return str(GameData.SKILL_BRANCHES[id]["when"]) == family)[0]
		_check(GameData.branch_skill(branch, 6) == GameData.THIRD_ACTIONS[family], "%s: tier 6 opens the third action" % branch)
		_check(GameData.SKILLS[GameData.branch_skill(branch, 1)].get("acts", {}).get("plain", {}).get("hit", 0) == 5, "%s: tier 1, the plain blow surer" % branch)
		_check(GameData.SKILLS[GameData.branch_skill(branch, 2)].get("mods", {}).get("blow_fatigue", 0) < 0, "%s: tier 2, less fatigue" % branch)
		_check(GameData.SKILLS[GameData.branch_skill(branch, 4)].get("mods", {}).get("hit", 0) == 5, "%s: tier 4, every blow surer" % branch)
		for w in GameData.WEAPONS:
			if GameData.WEAPONS[w]["family"] != family:
				continue
			var c := Combatant.create("raider", _rng, true)
			c.set_gear("left_hand", "")
			c.set_gear("right_hand", w)
			c.skills = []
			_check(not c.action_ids().has(GameData.THIRD_ACTIONS[family]), "a %s without the skill has no third action" % w)
			c.skills = [GameData.THIRD_ACTIONS[family]]
			_check(c.action_ids()[GameData.item_actions(w).size()] == GameData.THIRD_ACTIONS[family],
				"a %s with it has it, after its own actions" % w)
			_check(GameData.item_summary(w).contains(GameData.action_name(GameData.THIRD_ACTIONS[family])), "%s: its summary names it" % w)

	var b := _make_battle()
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	# Drills: the plain blow only, free attacks with it.
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	var slash := b.hit_chance(u, foe, u.cell)
	var free := b.hit_chance(u, foe, u.cell, Battle.NO_CELL, true)
	u.data.skills = ["sword_drills"]
	_check(b.hit_chance(u, foe, u.cell) == slash + 5 and b.ability_chance(u, "slash", foe) == slash + 5
		and b.hit_chance(u, foe, u.cell, Battle.NO_CELL, true) == free + 5, "sword drills: the Slash, and the free attack it is, +5")
	u.data.set_gear("right_hand", "greatsword")
	_check(b.ability_chance(u, "overhead_cut", foe) == b.hit_chance(u, foe, u.cell) - 20, "but not the Headsman's cut (-15, and none of the +5)")
	# Fatigue, AP and waits.
	u.data.skills = ["loose_wrist", "quick_guard", "whole_blade"]
	_check(u.data.blow_fatigue() == GameData.TWO_HANDED_BLOW_FATIGUE - 2, "loose wrist: 2 fatigue less, with a greatsword too")
	_check(b.ability_ap(u, "overhead_cut") == u.data.attack_ap() and b.action_hit(u, "overhead_cut") == -5, "the Headsman's cut: 1 AP less, 10% surer")
	u.data.set_gear("right_hand", "sword")
	_check(b.ability_ap(u, "parry") == 2 and b.parry_bonus(u) == GameData.PARRY_BONUS + 5, "the Parry: 2 AP and 5% more")
	var archer := _armed(b, GameData.TEAM_ENEMY, Vector2i(8, 3), "bow")
	var arrow := b.target_defense(archer, u, true)
	u.parrying = true
	_check(b.target_defense(archer, u, true) == arrow + 25, "the whole blade: a Parry against arrows too")
	u.parrying = false
	u.data.set_gear("right_hand", "axe")
	_check(b.ability_ap(u, "chop") == int(GameData.WEAPONS["axe"]["ap"]) and u.data.blow_fatigue() == 13, "none of it with an axe")
	u.data.skills = ["hew", "crooked_bite"]
	_check(b.action_cooldown(u, "hook_shield") == 1 and b.action_hit(u, "hook_shield") == 0, "hew: a Hook shield every turn; crooked bite: no penalty")
	_check(b.action_desc(u, "hook_shield").contains("Once a turn.") and not b.action_desc(u, "hook_shield").contains("waits"), "and its tooltip says so")
	u.data.set_gear("right_hand", "club")
	u.data.skills = ["bell_ringer", "long_echo"]
	_check(b.ability_ap(u, "daze") == u.data.attack_ap() and b.ap_lost(u, "daze") == 3 and b.action_cooldown(u, "daze") == 2,
		"ring the helm: no extra AP, 3 AP lost, 2 turns' wait")
	u.data.set_gear("right_hand", "war_spear")
	u.data.skills = ["heel_on_the_shaft", "keep_at_bay"]
	_check(b.ability_ap(u, "spearwall") == 3 and b.ability_ap(u, "sweep") == 3 and b.ap_lost(u, "sweep") == 4, "the war spear's stance and Sweep: cheaper, and 4 AP lost")
	# Find the gap (step 33b-1): all of the damage, -10 to hit instead of -20, every turn.
	foe.data.set_gear("chest", "chainmail")
	u.data.set_gear("right_hand", "dagger")
	u.data.skills = ["between_the_plates"]
	_check(b.damage_range(u, foe, "find_the_gap").y == u.data.weapon_damage().y and b.action_hit(u, "find_the_gap") == -10
		and b.action_cooldown(u, "find_the_gap") == 1, "between the plates: -10 to hit instead of -20, every turn")
	# Bows against light armor, crossbows against heavy.
	u.cell = Vector2i(2, 3)
	u.data.set_gear("right_hand", "bow")
	u.data.skills = []
	foe.armor_lost = foe.armor_max() - int(foe.data.body_armor() * 0.19)  # step 33b-1: broken mail, so a bow finds flesh
	var heavy := b.damage_range(u, foe)
	u.data.skills = ["soft_marks", "heavy_bolts"]
	_check(b.damage_range(u, foe).y > heavy.y, "soft marks (20a-3): more damage with a bow, armor or not")
	foe.armor_lost = 0
	foe.data.set_gear("chest", "")
	u.data.skills = []
	var light := b.damage_range(u, foe)
	u.data.skills = ["soft_marks", "heavy_bolts"]
	_check(b.damage_range(u, foe) == light + Vector2i(3, 3), "soft marks: +3 against no body armor")
	u.data.set_gear("right_hand", "crossbow")
	_check(b.damage_range(u, foe).x == int(GameData.WEAPONS["crossbow"]["min_dmg"]), "heavy bolts: nothing against no armor")
	foe.data.set_gear("chest", "chainmail")
	foe.armor_lost = foe.armor_max() - int(foe.data.body_armor() * 0.25)  # step 33b-1: battered mail
	u.data.skills = []
	var plain_bolt := b.damage_range(u, foe)
	u.data.skills = ["soft_marks", "heavy_bolts"]
	_check(b.damage_range(u, foe).x > plain_bolt.x, "heavy bolts: more against chainmail")
	foe.armor_lost = 0
	# Point blank a tile farther; Dug in only without having moved.
	u.data.skills = ["near_enough", "dug_in"]
	_check(b.ability_targets(u, "point_blank") == [foe], "near enough: point blank at 3 tiles")
	var still := b.hit_chance(u, foe, u.cell)
	u.moved = true
	_check(b.hit_chance(u, foe, u.cell) == still - GameData.DUG_IN_HIT, "dug in: gone once they have moved")
	u.moved = false
	_check(b.hit_chance(u, foe, Vector2i(2, 2)) < still - 10, "nor for a shot planned from another tile")


## The third actions' rules: who they reach, what they leave, the masteries.
func _test_third_actions() -> void:
	var b := _make_battle()
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	# Staked down: no tile to go to, for its enemies' plans too.
	foe.ap = foe.data.max_ap
	_check(b.move_steps(foe, foe.ap) > 0, "free to move")
	foe.rooted = true
	_check(b.move_steps(foe, foe.ap) == 0 and not b.can_pay_step(foe), "staked down: it cannot move")
	# Last kindness: double on the helpless, half on the rest.
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "dagger", ["last_kindness"])
	var raw := u.data.weapon_damage()
	_check(b.damage_range(u, foe, "last_kindness").y == raw.y * 2, "last kindness: double on one staked down")
	foe.rooted = false
	_check(not b.is_helpless(u, foe) and b.damage_range(u, foe, "last_kindness").y == roundi(raw.y * 0.5), "half on a hale one")
	foe.data.hp = 15
	_check(not b.is_helpless(u, foe), "at 15 of 40 Health: not helpless")
	u.data.skills.append("knife_and_smoke")
	_check(b.is_helpless(u, foe), "but it is for one who knows Knife and smoke (below half)")
	foe.data.hp = 9
	u.data.skills = ["last_kindness"]
	_check(b.is_helpless(u, foe), "below a quarter: helpless for anyone")
	foe.data.hp = 40
	foe.ap_penalty = 2
	_check(b.is_helpless(u, foe), "reeling: helpless")
	foe.ap_penalty = 0
	# Knife and smoke: nobody strikes them as they leave.
	_check(b.zoc_threats(u, u.cell) == [foe], "leaving an enemy's side draws a free attack")
	u.slipping = true
	_check(b.zoc_threats(u, u.cell).is_empty() and b.zoc_cells(u).is_empty(), "knife and smoke: it does not")
	u.slipping = false
	# A split shield defends half, for everyone, also under a Hew.
	foe.data.set_gear("left_hand", "wooden_shield")
	var whole := b.target_defense(u, foe, false)
	foe.shield_split = true
	_check(b.target_defense(u, foe, false) == whole - 5 and foe.shield_now(false) == 5, "a split wooden shield: 5 instead of 10")
	u.data.set_gear("right_hand", "war_axe")
	foe.shield_split = false
	var ignored := b.target_defense(u, foe, false)
	foe.shield_split = true
	_check(b.target_defense(u, foe, false) == ignored, "a weapon that ignores shields ignores the split one no more than the whole")
	foe.shield_split = false
	foe.data.set_gear("left_hand", "")
	# The sword's song.
	foe.data.set_gear("chest", "chainmail")
	var before := b.target_defense(u, foe, false)
	foe.song = 10
	_check(b.target_defense(u, foe, false) == before + 10 and b.target_defense(u, foe, true) == foe.data.defense(true), "sword song: against blows only")
	foe.song = 0
	# Hedge of points: the first to step in, with no stance.
	var spear := _armed(b, GameData.TEAM_PLAYER, Vector2i(1, 6), "spear", ["hedge_of_points"])
	var walker := _armed(b, GameData.TEAM_ENEMY, Vector2i(4, 6), "sword")
	_check(b.spearwall_threats(walker, Vector2i(3, 6), Vector2i(2, 6)) == [spear], "hedge of points: whoever steps in is struck")
	spear.spearwall_struck.append(foe)
	_check(b.spearwall_threats(walker, Vector2i(3, 6), Vector2i(2, 6)).is_empty(), "only the first")

	# Rain of arrows: a tile and those next to it, friends too; an Eagle eye spares them.
	var r := _make_battle([Vector2i(4, 3)])
	var bow := _armed(r, GameData.TEAM_PLAYER, Vector2i(2, 3), "bow", ["rain_of_arrows"])
	var mid := _armed(r, GameData.TEAM_ENEMY, Vector2i(6, 3), "sword")
	var side := _armed(r, GameData.TEAM_ENEMY, Vector2i(6, 4), "sword")
	var friend := _armed(r, GameData.TEAM_PLAYER, Vector2i(5, 3), "sword")
	_armed(r, GameData.TEAM_ENEMY, Vector2i(6, 1), "sword")
	_check(Battle.is_area("rain_of_arrows") and r.ability_needs_target("rain_of_arrows"), "the rain is picked, then a tile")
	_check(r.area_cells(Vector2i(0, 0)).size() == 3 and r.area_cells(Vector2i(6, 3)).size() == 5, "five tiles, fewer at the edge")
	var struck := r.area_targets(bow, Vector2i(6, 3))
	_check(struck.size() == 3 and struck.has(mid) and struck.has(side) and struck.has(friend), "everyone there, the friend too (%d)" % struck.size())
	_check(not r.reaches(bow, mid.cell, bow.cell) and r.ability_targets(bow, "rain_of_arrows").has(mid), "over the rock in the way")
	_check(r.ability_chance(bow, "rain_of_arrows", mid) == clampi(r.hit_chance(bow, mid, bow.cell) - 20 + 10, 5, 95),
		"at 20% less to hit, the friend in the way no hindrance")
	_check(r._area_tooltip(bow, "rain_of_arrows", Vector2i(6, 3)).contains("(your own side!)"), "the tooltip warns of the friend")
	var rainer := BattleAI.new(r)
	bow.data.skills.append("eagle_eye")
	_check(r.area_targets(bow, Vector2i(6, 3)).size() == 2, "an eagle eye spares the friend")
	_armed(r, GameData.TEAM_ENEMY, Vector2i(7, 3), "sword")
	_armed(r, GameData.TEAM_ENEMY, Vector2i(6, 2), "sword")
	var pick := rainer.best_action(bow)
	_check(pick.size() == 3 and pick[0] == "rain_of_arrows" and r.area_targets(bow, pick[2]).size() >= 3,
		"the AI rains on a crowd (%s)" % str(pick.slice(0, 1)))
	bow.data.skills = []
	_check(r.ability_block_reason(bow, "rain_of_arrows") == "Needs the skill Rain of arrows.", "without the skill: the reason")

	# Bolt through: those in line behind, one, or two for one dug in; a friend stops it.
	var c := _make_battle()
	var bolt := _armed(c, GameData.TEAM_PLAYER, Vector2i(1, 3), "crossbow", ["bolt_through"])
	var first := _armed(c, GameData.TEAM_ENEMY, Vector2i(4, 3), "sword")
	var second := _armed(c, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	var last := _armed(c, GameData.TEAM_ENEMY, Vector2i(7, 3), "sword")
	_check(c.behind(bolt, first, "bolt_through") == [second] and c.behind(bolt, first, "shoot").is_empty(), "the bolt goes on to the one behind")
	_check(c.through_chance(bolt, "bolt_through", first, second) == clampi(c.ability_chance(bolt, "bolt_through", second) + GameData.COVER_PENALTY, 5, 95),
		"the one it went through is not in its way")
	_check(c._action_tooltip(bolt, "bolt_through", first).contains(second.data.display_name), "the tooltip names them")
	bolt.data.skills.append("dug_in")
	_check(c.behind(bolt, first, "bolt_through") == [second, last], "dug in: a third, two tiles behind")
	second.team = GameData.TEAM_PLAYER
	_check(c.behind(bolt, first, "bolt_through").is_empty(), "a friend behind stops it")
	second.team = GameData.TEAM_ENEMY
	var diagonal := _armed(c, GameData.TEAM_ENEMY, Vector2i(3, 5), "sword")
	var beyond := _armed(c, GameData.TEAM_ENEMY, Vector2i(4, 6), "sword")
	_check(c.behind(bolt, diagonal, "bolt_through").has(beyond), "also on a slant")

	# The AI: a stance that answers, and nerves it can break.
	var a := _make_battle()
	var ai := BattleAI.new(a)
	var blade := _armed(a, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword", ["answering_steel"])
	var striker := _armed(a, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	striker.data.melee_skill = 50
	_check(ai.take_stance(blade) == "answering_steel", "the AI waits behind the blade for one who may well miss")
	striker.data.melee_skill = 95
	_check(ai.take_stance(blade) == "parry", "and parries one who will not")
	blade.data.set_gear("right_hand", "club")
	blade.data.skills = ["break_their_nerve"]
	striker.data.resolve = 10
	var shaken := ai.action_score(blade, striker, "break_their_nerve")
	striker.morale = GameData.Morale.FLEEING
	_check(a.feels_no_fear(striker), "whoever already flees has no nerve left to break")
	striker.morale = GameData.Morale.STEADY
	striker.data.resolve = 90
	_check(shaken > ai.action_score(blade, striker, "break_their_nerve"), "the AI breaks the weaker nerve")


## Step 18c: the fighting styles' rules (what a hit leaves is played out in the battle input test).
func _test_fighting_styles() -> void:
	var b := _make_battle()
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	var archer := _armed(b, GameData.TEAM_ENEMY, Vector2i(9, 3), "bow")
	# Shields: cheaper, less tiring, and a wall that covers those next to it.
	u.data.set_gear("left_hand", "wooden_shield")
	u.data.skills = ["strapped_tight", "quick_wall", "both_hands_busy", "shoulder_behind_it"]
	_check(b.ability_ap(u, "shield_wall") == 1 and b.action_fatigue(u, "shield_wall") == 7, "the wall: 1 AP and 7 fatigue with both styles' skills")
	_check(b.ability_ap(u, "shield_shove") == 2 and b.action_fatigue(u, "shield_shove") == 5 and b.action_hit(u, "shield_shove") == 15, "the shove: 2 AP, 5 fatigue, 15% surer")
	var mate := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 4), "axe")
	var blow := b.target_defense(foe, mate, false)
	var arrow := b.target_defense(archer, mate, true)
	u.data.skills = ["room_behind_it"]
	_check(b.target_defense(foe, mate, false) == blow, "room behind it: nothing until the wall is up")
	u.set_shield_wall(true)
	_check(b.target_defense(foe, mate, false) == blow + 10 and b.target_defense(archer, mate, true) == arrow + 10, "the wall up: +10 to the one beside, against arrows too")
	_check(b.target_defense(foe, mate, false, Vector2i(1, 6)) == blow, "not a few tiles away")
	u.set_shield_wall(false)
	u.data.set_gear("left_hand", "")
	u.data.skills = ["over_the_rim", "rim_and_edge"]
	var bare := b.hit_chance(u, foe, u.cell)
	u.data.set_gear("left_hand", "wooden_shield")
	_check(b.hit_chance(u, foe, u.cell) == bare + 10, "shield and steel: only with the shield on the arm")
	u.data.skills = []
	u.board_first = true
	_check(b.hit_chance(u, foe, u.cell) == bare + 10, "board first: +10 after the shield")
	u.board_first = false
	u.data.set_gear("left_hand", "")
	b.units.erase(mate)

	# The free hand: one foe, not two; the open guard; the two actions.
	u.data.skills = ["one_at_a_time"]
	var alone := b.target_defense(foe, u, false)
	_check(b.foes_beside(u) == 1 and b.hit_chance(u, foe, u.cell) == bare + 5, "one at a time: +5 to hit with one foe beside")
	var third := _armed(b, GameData.TEAM_ENEMY, Vector2i(4, 2), "sword")
	_check(b.target_defense(foe, u, false) == alone - 10 and b.style_hit(u, u.cell) == 0, "two beside: neither the Defense nor the hit")
	b.units.erase(third)
	foe.data.set_gear("left_hand", "wooden_shield")
	foe.set_shield_wall(true)
	foe.opened = true
	_check(b.target_defense(u, foe, false) == 0 and b.target_defense(archer, foe, true) == 0, "an open guard: stat, shield and wall count for nothing")
	_check(b._attack_tooltip(u, foe).contains("guard open"), "and the tooltip says so")
	foe.opened = false
	u.data.skills = ["by_the_collar", "false_blow", "war_cry"]
	_check(u.data.action_ids().slice(0, 5) == ["slash", "parry", "by_the_collar", "false_blow", "war_cry"], "the free hand's actions come after the gear's")
	_check(b.can_swing_round(u, foe), "they can trade places")
	foe.rooted = true
	_check(not b.can_swing_round(u, foe), "not with one staked down")
	foe.rooted = false
	u.data.set_gear("left_hand", "wooden_shield")
	_check(not u.data.action_ids().has("by_the_collar") and u.data.action_ids().has("war_cry"), "with a shield there is no free hand")
	u.data.set_gear("left_hand", "")
	# The AI feints at a guard worth opening, when a blow is left for it; not at one who has none.
	var ai := BattleAI.new(b)
	u.ap = 9
	var worth := ai.action_score(u, foe, "false_blow")
	_check(worth > 2.0, "a feint at a raised wall is worth something (%.1f)" % worth)
	u.ap = 4
	_check(ai.action_score(u, foe, "false_blow") == 0.0, "nothing with no AP left for the blow")
	u.ap = 9
	foe.set_shield_wall(false)
	foe.data.set_gear("left_hand", "")

	# Two-handed weapons: less tiring, sooner again, two at a swing.
	u.data.set_gear("right_hand", "greatsword")
	u.data.skills = ["hips_not_arms", "long_swing", "no_second_thoughts", "two_at_a_swing"]
	_check(u.data.blow_fatigue() == GameData.TWO_HANDED_BLOW_FATIGUE - 4 and b.action_hit(u, "overhead_cut") == -5 and b.action_cooldown(u, "overhead_cut") == 1,
		"the Headsman's cut: 4 fatigue less, 10% surer, every turn")
	_check(b.second_target(u, foe) == null, "nobody beside the target: one blow")
	var beside := _armed(b, GameData.TEAM_ENEMY, Vector2i(4, 2), "sword")
	_check(b.second_target(u, foe) == beside and b._attack_tooltip(u, foe).contains(beside.data.display_name), "one on a slant from it, in reach: the swing goes on, and the tooltip tells")
	beside.cell = Vector2i(3, 3)
	_check(b.second_target(u, foe) == null, "not to one on the other side")
	u.data.set_gear("right_hand", "sword")
	beside.cell = Vector2i(4, 2)
	_check(b.second_target(u, foe) == null, "nor with a one-handed sword")


## Step 18d: two weapons: each action with its own hand's numbers and skills, the blow that follows, the second enemy, the AI.
func _test_two_weapons() -> void:
	var b := _make_battle()
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword", ["one_in_each"])
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	u.data.set_gear("left_hand", "axe")
	_check(u.data.action_ids().slice(0, 4) == ["slash", "parry", "chop", "hook_shield"], "the sword's actions, then the axe's")
	_check(u.data.hand_of("slash") == "right_hand" and u.data.hand_of("chop") == "left_hand" and u.data.hand_of("shield_wall") == "right_hand", "each from its own hand")
	_check(b.ability_ap(u, "slash") == 4 and b.ability_ap(u, "chop") == 5 and b.action_fatigue(u, "chop") == 13 and b.action_fatigue(u, "slash") == 10, "each at its weapon's cost")
	_check(b.damage_range(u, foe, "slash").y == int(GameData.WEAPONS["sword"]["max_dmg"]) and b.damage_range(u, foe, "chop").y == int(GameData.WEAPONS["axe"]["max_dmg"]) and u.data.weapon_damage().y == int(GameData.WEAPONS["sword"]["max_dmg"]), "and damage; the sheet's is the right hand's")
	_check(b.is_main_blow(u, "slash") and not b.is_main_blow(u, "chop"), "only the right hand's blow walks to its target")
	_check(b.abilities_for(u)[2]["item"] == "axe", "the Chop shows the axe")
	# The skills of one weapon stay with it.
	var slash := b.ability_chance(u, "slash", foe)
	var chop := b.ability_chance(u, "chop", foe)
	u.data.skills = ["one_in_each", "axe_drills", "fellers_eye", "cleave", "flurry", "let_the_weight_work"]
	_check(b.ability_chance(u, "slash", foe) == slash and b.ability_chance(u, "chop", foe) == chop + 10, "the axe's skills better the Chop, not the Slash")
	_check(b.damage_range(u, foe, "chop").y == int(GameData.WEAPONS["axe"]["max_dmg"]) + 3 and b.damage_range(u, foe, "slash").y == int(GameData.WEAPONS["sword"]["max_dmg"]), "its damage too")
	_check(b.ability_ap(u, "slash") == 3 and b.ability_ap(u, "chop") == 5 and b.action_fatigue(u, "chop") == 10 and b.action_fatigue(u, "slash") == 10, "and the sword's the Slash")
	_check(u.data.hand == "" and u.data.forced_hand == "", "no hand left at work afterwards")
	u.data.skills = ["one_in_each", "make_kindling", "answering_steel"]
	_check(u.data.action_ids().slice(0, 6) == ["slash", "parry", "answering_steel", "chop", "hook_shield", "make_kindling"], "both third actions")
	u.data.set_gear("left_hand", "broadsword")
	_check(u.data.action_ids().slice(0, 4) == ["slash", "parry", "answering_steel", "catch_breath"], "two swords: the actions once")
	# The other hand follows: 30%, then half, of the damage after armor; only what reaches.
	u.data.set_gear("left_hand", "axe")
	u.data.skills = ["crossed_steel"]
	_check(b.following_odds(u, foe, "slash").is_empty(), "nothing follows without the skill")
	_check(u.data.defense(false) == u.data.melee_defense + 10 and u.data.defense(true) == u.data.ranged_defense, "crossed steel: +10 Defense, not against arrows")
	u.data.skills = ["other_hand_follows"]
	_check(b.following_hand(u, foe, "slash") == "left_hand" and b.following_hand(u, foe, "") == "left_hand" and b.following_hand(u, foe, "hook_shield") == "right_hand",
		"the axe follows the sword, the sword the axe")
	_check(b.following_odds(u, foe, "")[1] == Vector2i(4, 6), "at 30%% of its damage (%s)" % str(b.following_odds(u, foe, "")))
	u.data.skills.append("no_lesser_hand")
	_check(b.following_odds(u, foe, "hook_shield")[1] == Vector2i(6, 9), "then half, whichever hand it is (%s)" % str(b.following_odds(u, foe, "hook_shield")))
	_check(b._attack_tooltip(u, foe).contains("The other hand follows") and b.action_desc(u, "slash").contains("50%"), "the tooltips tell of it")
	_check(b.following_hand(u, foe, "parry") == "" and u.blow_share == 1.0, "nothing follows a stance")
	foe.cell = Vector2i(6, 3)
	u.data.set_gear("right_hand", "spear")
	_check(b.ability_targets(u, "thrust").is_empty() and b.ability_targets(u, "chop").is_empty(), "two tiles away: out of a one-handed spear's reach, and the axe's")
	foe.cell = Vector2i(5, 3)
	_check(b.ability_targets(u, "thrust") == [foe] and b.following_hand(u, foe, "") == "left_hand", "beside them: the spear thrusts, the axe follows")
	# A spear in the left hand holds its reach too.
	u.data.set_gear("right_hand", "sword")
	u.data.set_gear("left_hand", "spear")
	u.spearwall = true
	foe.cell = Vector2i(6, 3)
	_check(b.spearwall_threats(foe, Vector2i(6, 3), Vector2i(5, 3)) == [u], "a levelled spear in the left hand strikes whoever steps beside it")
	u.spearwall = false
	# Eyes on both sides.
	foe.cell = Vector2i(5, 3)
	var second := _armed(b, GameData.TEAM_ENEMY, Vector2i(4, 2), "sword")
	_check(b.surround_bonus(foe, u) == 10, "two beside them: surrounded")
	u.data.skills = ["eyes_on_both_sides"]
	_check(b.surround_bonus(foe, u) == 0, "eyes on both sides: the second gives nothing")
	_armed(b, GameData.TEAM_ENEMY, Vector2i(4, 4), "sword")
	_check(b.surround_bonus(foe, u) == 10, "the third does")
	u.data.set_gear("left_hand", "")
	_check(b.surround_bonus(foe, u) == 20, "without the second weapon both do")
	# The whirl, and the AI with two weapons.
	u.data.set_gear("left_hand", "axe")
	u.data.skills = ["whirl_of_steel", "other_hand_follows"]
	u.ap = 9
	_check(u.data.action_ids().has("whirl_of_steel") and b.ability_ap(u, "whirl_of_steel") == 6, "the whirl: a blow's AP and 2")
	var pick := BattleAI.new(b).best_action(u)
	_check(pick[0] == "whirl_of_steel", "the AI whirls among three (%s)" % pick[0])
	_check(second.is_alive(), "nobody was hurt by weighing it")


## Step 18e: who each skill's action is for, and what it leaves; the AI's use of them (what they do is played in the battle
## input test).
func _test_skill_actions() -> void:
	var b := _make_battle([Vector2i(4, 2)])
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword",
		["slip_past", "trade_places", "call_them_out", "heels_in_the_mud", "bind_the_wound", "sound_the_horn"])
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	var mate := _armed(b, GameData.TEAM_PLAYER, Vector2i(3, 3), "spear")
	for id in ["slip_past", "trade_places", "call_them_out", "heels_in_the_mud", "bind_the_wound", "sound_the_horn"]:
		_check(GameData.SKILLS.has(id) and u.data.action_ids().has(id) and b.action_fatigue(u, id) > 0 and b.action_desc(u, id).length() > 30, "%s: a skill, an action, its fatigue and its words" % id)
		_check(not mate.data.action_ids().has(id) and b.ability_block_reason(mate, id).contains(GameData.skill_name(id)), "%s: only with its skill" % id)
	# Slip past: free tiles beside them only.
	_check(_sorted(b.step_cells(u)) == [Vector2i(4, 4)], "slip past: not onto a rock, a friend or a foe (%s)" % str(b.step_cells(u)))
	u.rooted = true
	_check(b.step_cells(u).is_empty() and b.ability_block_reason(u, "slip_past") == "Staked to the ground.", "nor staked down")
	_check(b.ability_targets(u, "trade_places").is_empty(), "staked down they trade no places either")
	u.rooted = false
	# Trade places and Bind the wound: friends beside them; the wound once a battle, their own too.
	_check(b.ability_targets(u, "trade_places") == [mate], "trade places: the friend beside")
	_check(b.ability_targets(u, "bind_the_wound").is_empty(), "nobody hurt: nothing to bind")
	mate.data.hp = 10
	u.data.hp = 30
	_check(b.ability_targets(u, "bind_the_wound").size() == 2, "the friend's wound, and their own")
	mate.bound = true
	_check(b.ability_targets(u, "bind_the_wound") == [u] and b._friend_tooltip(u, "bind_the_wound", mate).contains("already"), "each once a battle, and the tooltip says so")
	mate.bound = false
	# Called out: nobody else can be struck, whoever plans it.
	var other := _armed(b, GameData.TEAM_PLAYER, Vector2i(5, 4), "sword")
	foe.ap = 9
	_check(b.can_attack(foe, other, foe.cell) and b.ability_targets(foe, "slash").size() == 2, "free to choose between two")
	foe.called_by = u
	_check(not b.can_attack(foe, other, foe.cell) and b.ability_targets(foe, "slash") == [u] and b.strike_plan(foe, other).is_empty(), "called out: only who called")
	var ai := BattleAI.new(b)
	_check(ai.best_target(foe, foe.cell, 9) == u and ai.best_action(foe)[1] == u, "the AI too")
	u.data.hp = 0
	_check(b.can_attack(foe, other, foe.cell), "the caller fallen, free again")
	u.data.hp = 40
	foe.called_by = null
	# Heels in the mud, beside a stance.
	foe.heels = true
	_check(not b.can_swing_round(u, foe), "heels in the mud: not swung round")
	u.heels = true
	_check(b.ability_block_reason(u, "heels_in_the_mud") != "", "not twice")
	u.heels = false
	foe.heels = false
	# The horn's Resolve counts in every morale roll while its blower stands.
	var plain := b.morale_chance(mate, 0)
	mate.horn_by = u
	_check(b.morale_chance(mate, 0) == mini(95, plain + GameData.HORN_RESOLVE), "the horn: +10 to hold their nerve")
	u.data.hp = 0
	_check(not b.hears_horn(mate), "gone with its blower")
	u.data.hp = 40
	mate.horn_by = null
	# The AI: cries at two near, calls a foe off a weaker friend.
	u.data.skills = ["war_cry", "call_them_out"]
	u.ap = 9
	_check(not ai._should_war_cry(u), "one enemy near: the AI keeps its cry")
	_armed(b, GameData.TEAM_ENEMY, Vector2i(6, 3), "sword")
	_check(ai._should_war_cry(u), "two: it cries")
	other.data.hp = 10
	_check(ai.action_score(u, foe, "call_them_out") > 0.0, "it calls a foe off a friend in a worse state")
	other.data.hp = 40
	_check(ai.action_score(u, foe, "call_them_out") == 0.0, "not off one who is not")


## Step 18f: the numbers the roles' skills change: to hit, defense, damage, AP, morale. (What happens in the middle of a blow or
## a move is played in the battle input test.)
func _test_role_skills() -> void:
	var b := _make_battle()
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	var plain := b.hit_chance(u, foe, u.cell)
	var struck := b.hit_chance(foe, u, foe.cell)

	# No two skills of the basic branches do the same thing with numbers alone.
	var seen := {}
	for id in GameData.SKILLS:
		var branch: Dictionary = GameData.SKILL_BRANCHES[GameData.skill_branch(id)]
		if branch["group"] != "roles":
			continue
		for field in ["mods", "stats", "acts"]:
			if GameData.SKILLS[id].has(field):
				var what := str(GameData.SKILLS[id][field])
				_check(not seen.has(what), "%s does not copy %s" % [id, seen.get(what, "")])
				seen[what] = id
		_check(not seen.has(GameData.SKILLS[id]["desc"]), "%s has words of its own" % id)
		seen[GameData.SKILLS[id]["desc"]] = id

	# Vanguard.
	u.data.skills = ["wall_of_one"]
	_check(b.hit_chance(foe, u, foe.cell) == struck, "a wall of one: nothing for one enemy")
	var second := _armed(b, GameData.TEAM_ENEMY, Vector2i(4, 2), "sword")
	var two := b.hit_chance(foe, u, foe.cell)
	u.data.skills = []
	_check(b.hit_chance(foe, u, foe.cell) == two + 3, "a wall of one: +3 for the second")
	u.data.skills = ["brute_force"]
	var bare := u.data.weapon_damage()
	_check(b.damage_range(u, foe) == bare + Vector2i(2, 2), "brute force: +1 damage for each of two")
	u.data.set_gear("right_hand", "bow")
	_check(b.damage_range(u, foe) == u.data.weapon_damage(), "brute force: not with a bow")
	u.data.set_gear("right_hand", "sword")
	u.data.skills = []
	var whole := b.damage_range(foe, u)
	u.data.skills = ["rides_the_blow"]
	_check(b.damage_range(foe, u).y == roundi(whole.y * 2.0 / 3.0), "rides the blow: a third less")
	u.rode = true
	_check(b.damage_range(foe, u) == whole, "only the first one")
	u.rode = false
	u.data.skills = ["nobody_gets_past"]
	var risk := b.path_risk(foe, [Vector2i(6, 3)])
	_check(is_zero_approx(risk["p_pass"]) and b._hold_lines(risk["threats"]).size() == 1, "nobody gets past: the preview and the AI know")
	u.held_fast = true
	_check(b.path_risk(foe, [Vector2i(6, 3)])["p_pass"] > 0.0, "once between their turns")
	b.units.erase(second)

	# Skirmisher.
	u.data.skills = ["running_start"]
	_check(b.hit_chance(u, foe, u.cell) == plain, "running start: not standing still")
	u.steps_taken = 2
	_check(b.hit_chance(u, foe, u.cell) == plain + 10, "after two tiles +10")
	_check(b.hit_chance(u, foe, u.cell, Battle.NO_CELL, true) == plain, "not for a free attack")
	u.steps_taken = 0
	_check(b.hit_chance(u, foe, Vector2i(5, 2)) == plain + 10, "the plan of a walk counts its tiles")
	u.data.skills = ["straggler"]
	_check(b.damage_range(u, foe) == bare + Vector2i(3, 3), "the straggler: +3 against one alone")
	var friend := _armed(b, GameData.TEAM_ENEMY, Vector2i(6, 3), "sword")
	_check(b.damage_range(u, foe) == bare, "not with a friend of theirs beside")
	b.units.erase(friend)
	u.data.skills = ["first_blood"]
	_check(b.damage_range(u, foe) == bare + Vector2i(4, 4), "first blood: +4 at full Health")
	foe.data.hp -= 1
	_check(b.damage_range(u, foe) == bare, "not once hurt")
	foe.data.hp += 1

	# Veteran.
	u.data.skills = ["up_before_dawn"]
	b.round_number = 1
	_check(b.round_initiative_of(u) == u.data.current_initiative() + 30, "up before dawn: +30 in the first round")
	b.round_number = 2
	_check(b.round_initiative_of(u) == u.data.current_initiative(), "and only then")
	u.data.skills = ["their_measure"]
	for i in 5:
		b._take_measure(u, foe)
	_check(b.hit_chance(u, foe, u.cell) == plain + 15, "has their measure: up to +15")
	_check(b.hit_chance(foe, u, foe.cell) == struck, "theirs alone")
	u.data.skills = ["practised_arm"]
	_check(u.data.weapon_damage() == Vector2i(ceili((bare.x + bare.y) / 2.0), bare.y), "practised arm: from the middle up")

	# Survivor.
	u.data.skills = ["stubborn"]
	_check(b.hit_chance(foe, u, foe.cell) == struck, "back to the wall: not at full Health")
	u.data.hp = 19
	_check(b.hit_chance(foe, u, foe.cell) == struck - 10 and u.role_defenses(true) == [["stubborn", 10]], "below half: +10 against blows and arrows")
	u.data.hp = 40
	u.data.skills = ["scar_tissue"]
	u.data.set_gear("chest", "chainmail")
	var armor := u.armor_now()
	for i in 5:
		b._role_on_wound(u)
	_check(u.armor_now() == armor and u.armor_back == 3 * GameData.SCAR_POINTS, "scar tissue: points back for each hit, up to 3 hits (nothing worn yet: nothing to give back)")
	u.armor_lost = 40
	_check(u.armor_now() == mini(u.armor_max(), armor) - 40 + 3 * GameData.SCAR_POINTS, "... and once worn, they count")
	u.armor_lost = 0
	u.armor_back = 0
	u.data.set_gear("chest", "")
	u.scars = 0
	u.data.skills = ["hard_to_bury"]
	_check(is_equal_approx(b.survive_chance(u.data, GameData.Outcome.VICTORY), 1.0) and is_equal_approx(b.survive_chance(u.data, GameData.Outcome.RETREAT), 0.5)
		and is_zero_approx(b.survive_chance(u.data, GameData.Outcome.DEFEAT)), "hard to bury: always after a victory, half the time after a retreat")
	_check(is_equal_approx(b.survive_chance(foe.data, GameData.Outcome.VICTORY), 0.5), "the others as ever")
	_check(Combatant.KIT_SKIPS.has("hard_to_bury"), "no enemy learns it")

	# Leadership.
	u.data.skills = []
	var mate := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 2), "sword")
	plain = b.hit_chance(u, foe, u.cell)
	mate.data.skills = ["watchful_eye"]
	_check(b.hit_chance(u, foe, u.cell) == plain + 5, "watchful eye: the one beside hits more often")
	_check(b.hit_chance(u, foe, u.cell) - b.hit_chance(u, foe, Vector2i(5, 4)) == 5, "from a tile away from them it does not count")
	var nerve := b.morale_chance(u, 0)
	mate.data.skills = ["steady_voice"]
	_check(b.morale_chance(u, 0) == nerve + 10, "steady voice: +10 on the roll")
	mate.cell = Vector2i(0, 3)
	_check(b.voice_bonus(u) == 0, "not four tiles away")
	mate.cell = Vector2i(5, 2)
	mate.data.skills = []
	_check(b.surround_bonus(u, foe) == 10, "one beside the enemy: +10")
	mate.data.skills = ["battle_sense"]
	_check(b.surround_bonus(u, foe) == 20 and b.surround_bonus(mate, foe) == 10, "battle sense: they count as two, for the others")
	foe.data.set_gear("left_hand", "axe")
	foe.data.skills = ["eyes_on_both_sides"]
	_check(b.surround_bonus(u, foe) == 0, "eyes on both sides watch the one who counts as two")
	foe.data.set_gear("left_hand", "")
	foe.data.skills = []
	mate.data.skills = ["nobody_runs"]
	mate.cell = Vector2i(4, 2)
	u.set_morale(GameData.Morale.SHAKEN)
	b.morale_check(u, -500)
	_check(u.morale == GameData.Morale.SHAKEN and b.feels_no_fear(u), "nobody runs: at worst shaken beside them")
	u.set_morale(GameData.Morale.STEADY)
	mate.data.skills = []
	plain = b.hit_chance(mate, foe, mate.cell)
	foe.marked_by = u
	_check(b.hit_chance(mate, foe, mate.cell) == plain + 10, "that one first: +10 for the others")
	_check(b.role_hits(u, foe, u.cell, false).is_empty(), "not for who marked it")
	foe.marked_by = null
	u.data.skills = ["on_my_word"]
	mate.cell = Vector2i(5, 2)
	_check(b.word_mate(u, foe) == mate, "on my word: the ally beside the enemy strikes")
	mate.data.set_gear("right_hand", "bow")
	_check(b.word_mate(u, foe) == null, "not an archer")
	mate.data.set_gear("right_hand", "sword")
	u.spoke = true
	_check(b.word_mate(u, foe) == null, "once a turn")

	# On the move.
	u.data.skills = ["seven_league_stride"]
	u.ap = 5
	_check(b.step_ap(u) == 1 and b.move_steps(u, 5) == 5 and b.move_cost(u, 3) == 3 and b.move_steps(mate, 5) == 2, "seven-league stride: a tile for 1 AP")
	u.data.skills = ["moving_target"]
	b._count_step(u)
	_check(u.role_defenses(false).is_empty(), "moving target: not after one tile")
	b._count_step(u)
	_check(u.role_defenses(false) == [["moving_target", 5]] and u.role_defenses(true) == [["moving_target", 10]], "after two: +5 and +10")
	_check(not b.can_pass_through(u, foe), "an enemy's tile is closed")
	u.data.skills = ["through_the_gap"]
	_check(b.can_pass_through(u, foe) and not b.can_land(u, foe.cell), "through the gap: passed through, not stopped on")
	# Between two rocks, the only way leads through the enemy.
	var narrow := _make_battle([Vector2i(5, 2), Vector2i(5, 4)])
	var thin := _armed(narrow, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword", ["through_the_gap"])
	_armed(narrow, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	_check(narrow.move_flood(thin, 2).has(Vector2i(6, 3)), "two tiles lead past him")
	thin.data.skills = []
	_check(not narrow.move_flood(thin, 2).has(Vector2i(6, 3)), "not without the skill")


## Step 18f: what the roles' skills do at the start of a turn, and after an attack.
func _test_role_turns() -> void:
	var b := _make_battle()
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	var mate := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 2), "sword", ["in_step"])
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	_check(b.breath_back(u) == GameData.FATIGUE_RECOVERY + 3 and b.breath_back(mate) == GameData.FATIGUE_RECOVERY, "in step: 3 more for the one beside")
	mate.data.skills = []
	u.data.skills = ["walks_it_off"]
	_check(b.breath_back(u) == GameData.FATIGUE_RECOVERY + 8, "walks it off: 8 more after a turn without an attack")
	b._begin_attack(u)
	_check(b.breath_back(u) == GameData.FATIGUE_RECOVERY, "not after one")
	u.data.skills = ["clots_fast"]
	u.data.hp = 25
	b._begin_role_turn(u)
	_check(u.data.hp == 25 and not u.struck, "clots fast: nothing above half")
	u.data.hp = 10
	b._begin_role_turn(u)
	_check(u.data.hp == 13, "3 Health back below half")
	u.data.hp = 40
	# What a hit gives.
	u.data.skills = ["in_and_out", "that_one_first"]
	u.free_steps = 0
	b._role_on_hit(u, foe, false, false)
	b._role_on_hit(u, foe, false, false)
	_check(u.free_steps == 1 and foe.marked_by == u, "in and out: one free tile a turn; and the enemy is marked")
	u.darted = false
	b._role_on_hit(u, foe, true, false)
	_check(u.free_steps == 1, "not for an arrow")
	u.data.skills = ["nothing_wasted"]
	_check(u.data.fatigue_skill_names() == "Nothing wasted", "the fatigue's tooltip names it")
	for flag in ["ran", "rode", "held_fast", "darted", "spoke"]:
		u.set(flag, true)
	b._begin_role_turn(u)
	_check(not (u.ran or u.rode or u.held_fast or u.darted or u.spoke), "every turn begins anew")


## Step 18g: the numbers the backgrounds' and races' skills change, one by one (what happens in the middle of a blow or a move is
## played in the battle input test).
func _test_origin_skills() -> void:
	var b := _make_battle()
	b.round_number = 9
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	var plain := b.hit_chance(u, foe, u.cell)
	var struck := b.hit_chance(foe, u, foe.cell)
	var bare := b.damage_range(u, foe)
	var gain := func(skill: String) -> int:
		u.data.skills = [skill]
		return b.hit_chance(u, foe, u.cell) - plain
	var guard := func(skill: String) -> int:
		u.data.skills = [skill]
		return struck - b.hit_chance(foe, u, foe.cell)
	var harm := func(skill: String) -> int:
		u.data.skills = [skill]
		return b.damage_range(u, foe).y - bare.y

	# To hit.
	_check(gain.call("patient_line") == 0, "patient line: not without waiting")
	u.has_waited = true
	_check(gain.call("patient_line") == 10, "after waiting +10")
	u.has_waited = false
	_check(gain.call("blood_trail") == 0, "blood trail: not on the whole")
	foe.data.hp = 19
	_check(gain.call("blood_trail") == 10, "below half +10")
	foe.data.hp = 40
	_check(gain.call("out_of_the_shadows") == 0 and harm.call("out_of_the_shadows") == 0, "out of the shadows: not once they have acted")
	b.turn_queue = [foe]
	_check(gain.call("out_of_the_shadows") == 10 and harm.call("out_of_the_shadows") == 2, "before they act: +10 and +2 damage")
	b.turn_queue = []
	_check(gain.call("knows_both_banners") == 8, "knows both banners: +8 against people")
	foe.data.race_id = "orc"
	_check(gain.call("knows_both_banners") == 3, "+3 against the rest")
	_check(guard.call("held_the_marches") == 10, "held the marches: +10 against orcs")
	foe.data.race_id = "human"
	_check(guard.call("held_the_marches") == 3 and guard.call("wolf_chaser") == 3, "+3 against others")
	foe.data.race_id = "beast"
	_check(guard.call("wolf_chaser") == 10, "wolf chaser: +10 against beasts")
	foe.data.race_id = "human"
	_check(gain.call("the_long_war") == 5 and guard.call("the_long_war") == 5, "the long war, late: +5 and +5")
	b.round_number = 2
	_check(gain.call("the_long_war") == 0, "not before the third round")
	b.round_number = 9
	foe.pruned = true
	u.data.skills = []
	_check(b.hit_chance(foe, u, foe.cell) == struck - 5, "pruning cut: who was cut strikes 5% less surely")
	foe.pruned = false
	_check(guard.call("smoke_and_soot") == 5, "smoke and soot: so does who stands beside it")

	# Defense.
	_check(guard.call("stage_feint") == 15, "stage feint: the first blow 15% less sure")
	u.feinted = true
	_check(guard.call("stage_feint") == 0, "only the first")
	u.feinted = false
	u.tricks[foe] = 10
	_check(guard.call("not_the_same_trick") == 10, "not the same trick: what was learned counts")
	u.tricks = {}
	_check(guard.call("cellar_wise") == 0, "cellar-wise: not in the open")
	b.grid.blocked[Vector2i(4, 2)] = true
	_check(guard.call("cellar_wise") == 5, "+5 for a rock beside")
	_check(guard.call("hold_the_gate") == 0, "hold the gate: one post is no gate")
	var mate := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 4), "sword")
	_check(guard.call("hold_the_gate") == 10, "a rock on one side, an ally on the other: +10")
	b.grid.blocked[Vector2i(4, 4)] = true
	b.grid.blocked[Vector2i(3, 3)] = true
	_check(guard.call("cellar_wise") == 10, "cellar-wise: up to +10")
	b.grid.blocked = {}
	u.data.skills = []
	mate.data.skills = ["keeps_the_flock"]
	_check(b.hit_chance(foe, u, foe.cell) == struck, "keeps the flock: not the whole")
	u.data.hp = 19
	_check(b.hit_chance(foe, u, foe.cell) == struck - 10, "the wounded beside them +10")
	u.data.hp = 40
	mate.data.skills = []
	u.stood = 3
	u.stone_cell = u.cell
	_check(guard.call("standing_stone") == 6, "standing stone: +2 a turn")
	u.stone_cell = Vector2i(0, 0)
	_check(guard.call("standing_stone") == 0, "gone with the first step")

	# Damage.
	_check(harm.call("harvest_swing") == 0, "harvest swing: not the first")
	u.attacks_done = 1
	_check(harm.call("harvest_swing") == 2, "+2 from the second")
	u.steps_taken = 3
	_check(harm.call("thundering_charge") == 0, "the charge is the first attack's")
	u.attacks_done = 0
	_check(harm.call("thundering_charge") == 3, "+1 for each tile")
	u.steps_taken = 9
	_check(harm.call("thundering_charge") == 4, "up to +4")
	u.steps_taken = 0
	u.dived = true
	_check(harm.call("diving_strike") == 4, "diving strike +4")
	u.dived = false
	u.last_hit = foe
	_check(harm.call("notch_and_fell") == 2, "notch and fell: +2 on the same enemy")
	u.last_hit = null
	_check(harm.call("notch_and_fell") == 0, "not on another")
	u.heated = true
	_check(harm.call("used_to_the_heat") == 2, "used to the heat +2")
	u.heated = false
	_check(harm.call("lays_them_to_rest") == 1, "lays them to rest: +1 against the living")
	foe.data.traits = ["undead"]
	_check(harm.call("lays_them_to_rest") >= 3, "a quarter more against the undead")
	foe.data.traits = []
	_check(harm.call("against_the_wall") == 0, "against the wall: not in the open")
	b.grid.blocked[Vector2i(6, 3)] = true
	_check(harm.call("against_the_wall") == 3, "+3 with a rock behind")
	b.grid.blocked = {}
	u.rows = {1: true, 2: true}
	_check(harm.call("row_by_row") == 2, "row by row: +1 for each different enemy")
	u.rows = {1: true, 2: true, 3: true, 4: true, 5: true, 6: true}
	_check(harm.call("row_by_row") == 4, "up to +4")
	u.rows = {}
	_check(harm.call("sharpened_last_night") == 0, "sharpened last night: blunt by now")
	b.round_number = 1
	u.data.skills = []
	mate.data.skills = ["sharpened_last_night"]
	_check(b.damage_range(u, foe).y == bare.y + 1, "the first rounds: +1 for everyone")
	b.round_number = 9
	foe.data.set_gear("chest", "plate_armor")
	foe.data.set_gear("head", "closed_helmet")
	u.data.set_gear("right_hand", "dagger")
	u.data.skills = ["ancestral_steel"]
	_check(b.damage_range(u, foe).x == 4, "ancestral steel: never less than 4")
	u.data.set_gear("right_hand", "sword")
	foe.data.set_gear("chest", "")
	foe.data.set_gear("head", "")
	u.data.skills = []
	mate.data.skills = ["ward_marks"]
	var whole := b.damage_range(foe, mate).y
	_check(b.damage_range(foe, u).y == whole - 2, "ward-marks: 2 less for the ally beside")
	u.ward_spent = true
	_check(b.damage_range(foe, u).y == whole, "once")
	u.ward_spent = false
	mate.data.skills = []

	# Shots.
	var bow := _make_battle()
	bow.round_number = 9
	var archer := _armed(bow, GameData.TEAM_PLAYER, Vector2i(1, 3), "bow")
	var mark := _armed(bow, GameData.TEAM_ENEMY, Vector2i(6, 3), "bow")
	var shot := bow.hit_chance(archer, mark, archer.cell)
	archer.data.skills = ["downwind"]
	_check(bow.hit_chance(archer, mark, archer.cell) == shot + 10, "downwind: +10 with nobody near")
	_check(bow.hit_chance(archer, mark, Vector2i(3, 3)) == bow.hit_chance(archer, mark, Vector2i(3, 3)), "(and it can be asked about another tile)")
	archer.data.skills = []
	mark.data.skills = ["hard_to_see"]
	_check(bow.hit_chance(archer, mark, archer.cell) == shot - 10, "hard to see from afar")
	mark.data.skills = ["sees_it_coming"]
	_check(bow.hit_chance(archer, mark, archer.cell) == 0, "sees it coming: the first shot misses")
	mark.shot_seen = true
	_check(bow.hit_chance(archer, mark, archer.cell) == shot, "the second may not")
	mark.data.skills = []
	var watcher := _armed(bow, GameData.TEAM_PLAYER, Vector2i(1, 5), "bow", ["calls_the_wind"])
	_check(bow.hit_chance(archer, mark, archer.cell) == shot + 5, "calls the wind: +5 for the shots near them")
	watcher.data.skills = ["circle_the_wagons"]
	watcher.cell = Vector2i(1, 4)
	bow.round_number = 1
	var other_shot := bow.hit_chance(mark, archer, mark.cell)
	watcher.data.skills = []
	_check(bow.hit_chance(mark, archer, mark.cell) == other_shot + 10, "circle the wagons: +10 against the first arrows")
	bow.round_number = 9
	watcher.cell = Vector2i(6, 4)
	archer.data.skills = ["sees_the_opening"]
	_check(bow.hit_chance(archer, mark, archer.cell) == shot + 5, "sees the opening: an enemy busy with an ally")
	mark.cell = Vector2i(2, 3)
	_check(not bow.reaches(archer, mark.cell, archer.cell), "a bow does not shoot right beside")
	archer.data.skills = ["parting_shot"]
	_check(bow.reaches(archer, mark.cell, archer.cell) and bow.role_hits(archer, mark, archer.cell, true) == [["parting_shot", -10]], "a parting shot does, 10% less sure")

	# Fatigue, AP and Initiative.
	u.data.skills = []
	var tiring := b.blow_fatigue(u)
	u.data.skills = ["dawn_to_dusk"]
	_check(b.blow_fatigue(u) == tiring - 4 and b.action_fatigue(u, "parry") == 8, "dawn to dusk, late: 4 less for an attack, not for a stance")
	u.data.skills = ["stonefoot"]
	_check(b.blow_fatigue(u) == tiring - 2, "stonefoot: 2 less standing")
	u.steps_taken = 2
	_check(b.blow_fatigue(u) == tiring, "not after two tiles")
	u.steps_taken = 0
	u.data.skills = ["endless_stride"]
	u.free_steps = 2
	_check(b.walk_fatigue(u, 3) == b.step_fatigue(u), "endless stride: the free tiles cost no fatigue")
	u.free_steps = 0
	u.fatigue = 20
	_check(b.round_initiative_of(u) == u.data.current_initiative() - 10, "fatigue slows")
	u.data.skills = ["between_fire_and_sun"]
	_check(b.round_initiative_of(u) == u.data.current_initiative(), "not between fire and sun")
	u.fatigue = 0
	b.round_number = 1
	mate.data.skills = ["raises_the_alarm"]
	u.data.skills = []
	_check(b.round_initiative_of(u) == u.data.current_initiative() + 10, "raises the alarm: +10 for the others")
	_check(b.round_initiative_of(mate) == mate.data.current_initiative(), "not their own")
	b.round_number = 9
	var ap := u.data.attack_ap()
	u.data.ap_less = 2
	_check(u.data.attack_ap() == maxi(GameData.MIN_ATTACK_AP, ap - 2), "clear the stand: the next attack 2 AP less")
	b._begin_attack(u)
	_check(u.data.attack_ap() == ap, "only the next")
	u.data.skills = ["gatehouse_drill"]
	_check(b.ability_ap(u, "parry") == 3, "gatehouse drill: a new stance costs the same")
	u.last_stance = "parry"
	_check(b.ability_ap(u, "parry") == 2, "the one of before costs half")
	mate.data.skills = ["keeps_them_moving"]
	_check(b.turn_free_steps(u) == 1 and b.turn_free_steps(mate) == 0, "keeps them moving: the one beside gets a free tile")


## Step 18g: turns, morale, pushes and walls of people: what these skills begin, end and forbid.
func _test_origin_turns() -> void:
	var b := _make_battle()
	b.round_number = 9
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword")
	var mate := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 4), "sword")
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(5, 3), "sword")
	# The turn's start: poison, the heat, what begins anew; its end: the stone, the salt.
	u.poison = 2
	b._begin_origin_turn(u)
	_check(u.data.hp == 38 and u.poison == 1, "poison: 2 Health a turn")
	u.data.hp = 1
	b._begin_origin_turn(u)
	_check(u.data.hp == 1 and u.poison == 0, "never the last one")
	u.data.hp = 40
	u.fatigue = u.max_fatigue
	b._begin_origin_turn(u)
	_check(u.heated, "more than half spent: hot")
	u.fatigue = 0
	for flag in ["feinted", "shot_seen", "ward_spent", "halted", "twig_used", "dived", "poled", "trampled", "loosed"]:
		u.set(flag, true)
	b._begin_origin_turn(u)
	_check(not (u.feinted or u.shot_seen or u.ward_spent or u.halted or u.twig_used or u.dived or u.poled or u.trampled or u.loosed or u.heated), "every turn begins anew")
	for i in 7:
		b._end_origin_turn(u)
	_check(u.stood == 4, "the stone stands, up to four turns")
	u.cell = Vector2i(3, 3)
	b._end_origin_turn(u)
	_check(u.stood == 0, "and starts again elsewhere")
	u.cell = Vector2i(4, 3)
	u.salted = true
	u.pruned = true
	u.data.hp = 20
	_check(b.breath_back(u) == 0 and not b.can_bind(u), "salt in the wound: no breath, no bandage")
	b._end_origin_turn(u)
	_check(not u.salted and not u.pruned and b.can_bind(u), "until the end of their turn")
	u.data.hp = 40
	foe.data.skills = ["grindstone"]
	_check(b.breath_back(u) == GameData.FATIGUE_RECOVERY - 3, "grindstone: 3 less back beside it")
	foe.data.skills = []
	# What an enemy's death gives.
	u.data.skills = ["clear_the_stand", "light_fingers", "first_over_the_side", "plays_to_the_crowd"]
	mate.fatigue = 12
	mate.killed = false
	b.hud = null
	u.killed = true
	b._origin_on_kill(u, foe)
	_check(u.data.ap_less == 2 and b._picked_over.has(foe.data) and mate.fatigue == 7, "a kill: the next attack cheaper, the gear to take, breath for the crowd")
	u.data.ap_less = 0
	# What a wound leaves.
	u.data.skills = ["nightshade", "row_by_row"]
	foe.data.skills = ["not_the_same_trick"]
	for i in 5:
		b._origin_on_wound(u, foe)
	_check(foe.poison == 2 and u.rows.size() == 1 and int(foe.tricks[u]) == 15, "a wound: poison, one row, the trick learned up to 15")
	foe.poison = 0
	foe.data.traits = ["undead"]
	b._origin_on_wound(u, foe)
	_check(foe.poison == 0, "no poison for the dead")
	# Step 23e-2, Tearing jaws: each wound bleeds 3 more a turn (at most 9), for two turns, never the last Health.
	u.data.skills = ["tearing_jaws"]
	b._origin_on_wound(u, foe)
	_check(foe.bleed == 0, "the undead do not bleed")
	foe.data.traits = []
	for i in 4:
		b._origin_on_wound(u, foe)
	_check(foe.bleed == GameData.BLEED_MOST and foe.bleed_turns == GameData.BLEED_TURNS, "four wounds bleed %d a turn (at most), for %d turns (%d)" % [GameData.BLEED_MOST, GameData.BLEED_TURNS, foe.bleed])
	foe.data.hp = 30
	b._begin_origin_turn(foe)
	_check(foe.data.hp == 21 and foe.bleed_turns == 1, "the turn's start: 9 Health lost (%d)" % foe.data.hp)
	foe.data.hp = 5
	b._begin_origin_turn(foe)
	_check(foe.data.hp == 1 and foe.bleed_turns == 0 and foe.bleed == 0, "never the last one, and it stops")
	foe.data.hp = 40
	u.data.skills = []
	# Step 23e-3, Blood fury: each wound taken, +2 damage, up to +6; Too stubborn to fall: once a battle, 1 Health left.
	foe.data.skills = ["blood_fury"]
	var calm := b.origin_damage(foe, u)
	for i in 5:
		b._origin_on_wound(u, foe)
	_check(foe.fury == GameData.FURY_MOST and b.origin_damage(foe, u) == calm + GameData.FURY_MOST * GameData.FURY_DAMAGE,
		"blood fury: +%d damage after many wounds, no more (%d)" % [GameData.FURY_MOST * GameData.FURY_DAMAGE, b.origin_damage(foe, u) - calm])
	foe.data.skills = ["too_stubborn_to_fall"]
	foe.data.hp = 10
	_check(b._propped(foe, 25) == 9 and foe.stubborn_used, "too stubborn to fall: a killing blow leaves 1 Health")
	_check(b._propped(foe, 25) == 25, "... once a battle")
	foe.data.hp = 40
	foe.data.skills = []
	foe.fury = 0
	# Nerve.
	u.data.skills = ["grave_calm"]
	_check(b.feels_no_fear(u) and not b.war_cry_targets(foe).has(u), "grave calm: no cry reaches them")
	u.data.skills = ["run_for_it"]
	u.set_morale(GameData.Morale.FLEEING)
	_check(b.zoc_threats(u, u.cell).is_empty() and b.zoc_cells(u).is_empty(), "run for it: nobody strikes at their back")
	b._recover_step(u)
	_check(u.morale == GameData.Morale.STEADY, "and steady at once")
	u.data.skills = []
	u.set_morale(GameData.Morale.FLEEING)
	b._recover_step(u)
	_check(u.morale == GameData.Morale.SHAKEN, "the others only shaken")
	mate.data.skills = ["litany"]
	b._litany(u)
	_check(u.morale == GameData.Morale.STEADY and mate.litany_used, "litany: the first shaken is steadied")
	u.set_morale(GameData.Morale.SHAKEN)
	b._litany(u)
	_check(u.morale == GameData.Morale.SHAKEN, "only the first")
	u.set_morale(GameData.Morale.STEADY)
	# Stopped, and not moved.
	mate.data.skills = []
	u.data.skills = ["halt"]
	foe.cell = Vector2i(7, 3)
	foe.ap = 9
	_check(b.halter_at(foe, Vector2i(6, 3), Vector2i(5, 3)) == u, "halt: stopped beside them")
	var risk := b.path_risk(foe, [Vector2i(6, 3), Vector2i(5, 3), Vector2i(5, 4)])
	_check(risk["halted_by"] == u and is_zero_approx(risk["p_pass"]), "the preview and the AI know")
	u.halted = true
	_check(b.halter_at(foe, Vector2i(6, 3), Vector2i(5, 3)) == null, "once between their turns")
	foe.cell = Vector2i(5, 3)
	u.data.skills = ["deck_legs"]
	_check(b.immovable(u) and not b.can_swing_round(foe, u), "deck legs: not swung round")
	u.data.skills = ["iron_chin"]
	u.ap_penalty = 0
	b._lose_ap(u, 3, false)
	_check(u.ap_penalty == 1, "iron chin: 1 AP at most")
	u.data.skills = ["no_twig_snaps"]
	_check(b.path_risk(u, [Vector2i(3, 3)])["threats"].is_empty(), "no twig snaps: the first step away is free")
	u.twig_used = true
	_check(b.path_risk(u, [Vector2i(3, 3)])["threats"].size() == 1, "once a turn")
	# From two tiles away, a push is still one tile.
	u.cell = Vector2i(3, 3)
	_check(b.push_cell(u, foe) == Vector2i(6, 3), "one tile back, from two tiles away too")


## Step 18g-2: the backgrounds' new actions and the Wind rider: who each is for, what stops it, what it changes, and when the AI uses
## it (what they do is played in the battle input test).
func _test_origin_actions() -> void:
	var ids := ["cast_the_net", "dirt_in_the_eyes", "set_a_snare", "bitter_draught", "play_dead", "wind_rider"]
	var b := _make_battle([Vector2i(4, 2)])
	var u := _armed(b, GameData.TEAM_PLAYER, Vector2i(4, 3), "sword", ids)
	var mate := _armed(b, GameData.TEAM_PLAYER, Vector2i(3, 3), "sword")
	var foe := _armed(b, GameData.TEAM_ENEMY, Vector2i(7, 3), "sword")
	for id in ids:
		_check(GameData.SKILLS.has(id) and u.data.action_ids().has(id) and b.action_desc(u, id).length() > 30, "%s: a skill, an action and its words" % id)
		_check(not mate.data.action_ids().has(id) and b.ability_block_reason(mate, id).contains(GameData.skill_name(id)), "%s: only with its skill" % id)
	# The net: three tiles, in plain sight, whatever the weapon.
	_check(b.ability_targets(u, "cast_the_net") == [foe], "the net reaches three tiles")
	b.grid.blocked[Vector2i(5, 3)] = true
	b.grid.obstacles[Vector2i(5, 3)] = "rock"
	_check(b.ability_targets(u, "cast_the_net").is_empty(), "not through a rock")
	b.grid.blocked.erase(Vector2i(5, 3))
	b.grid.obstacles.erase(Vector2i(5, 3))
	foe.cell = Vector2i(8, 3)
	_check(b.ability_targets(u, "cast_the_net").is_empty(), "nor four tiles")
	foe.cell = Vector2i(5, 3)
	var plain := b.hit_chance(mate, foe, mate.cell)
	foe.netted = true
	_check(b.hit_chance(mate, foe, mate.cell) == plain + 10, "in the net: an easy mark for everyone")
	foe.netted = false
	var struck := b.hit_chance(foe, u, foe.cell)
	foe.blinded = true
	_check(b.hit_chance(foe, u, foe.cell) == struck - 20, "dirt in the eyes: 20% less sure")
	foe.netted = true
	b._end_origin_turn(foe)
	_check(not foe.blinded and not foe.netted, "until the end of their turn")
	# The snare: free tiles with none yet, twice.
	_check(_sorted(b.pick_cells(u, "set_a_snare")) == [Vector2i(4, 4)], "a snare on a free tile beside them (%s)" % str(b.pick_cells(u, "set_a_snare")))
	b.grid.snares[Vector2i(4, 4)] = GameData.TEAM_PLAYER
	_check(b.pick_cells(u, "set_a_snare").is_empty(), "one to a tile")
	_check(b._snare_line(foe, [Vector2i(5, 4), Vector2i(4, 4)]) != "" and b._snare_line(u, [Vector2i(4, 4)]) == "", "the enemy's warns, their own does not")
	b.grid.snares.clear()
	_check(b.uses_left(u, "set_a_snare") == 2, "two a battle")
	u.spent = ["set_a_snare", "set_a_snare"]
	_check(b.ability_block_reason(u, "set_a_snare") == "No more of them this battle.", "and no more")
	u.spent = []
	# The draught: the tired beside them.
	_check(b.ability_targets(u, "bitter_draught").is_empty() and b.ability_block_reason(u, "bitter_draught") == "Nobody next to them is tired.", "nobody tired: no draught")
	mate.fatigue = 30
	_check(b.ability_targets(u, "bitter_draught") == [mate] and b._friend_tooltip(u, "bitter_draught", mate).contains("20 fatigue back"), "the tired friend")
	mate.salted = true
	_check(b.ability_targets(u, "bitter_draught").is_empty(), "not with salt in the wound")
	mate.salted = false
	# Playing dead: left alone while someone else is near; no hold on anyone.
	u.playing_dead = true
	_check(not b.may_strike(foe, u) and b.may_strike(foe, mate) and not b.ability_targets(foe, "slash").has(u), "left alone while a friend is near")
	_check(not b.exerts_zoc(u), "and they hold nobody")
	_check(b._attack_tooltip(foe, u).contains("as if dead"), "the tooltip says why")
	mate.cell = Vector2i(0, 7)
	foe.cell = Vector2i(5, 3)
	foe.rooted = true
	_check(b.may_strike(foe, u), "nobody else near enough: struck like anyone")
	foe.rooted = false
	u.playing_dead = false
	mate.cell = Vector2i(3, 3)
	# The wind: only for who can fly.
	_check(b.ability_block_reason(u, "wind_rider") == "Too heavy to fly.", "the wind lifts nobody without wings")
	u.data.traits = ["flight"]
	_check(b.can_use_ability(u, "wind_rider") and b.ability_ap(u, "wind_rider") == 0, "the winged, for no AP")
	u.data.traits = []
	# The AI.
	var ai := BattleAI.new(b)
	_check(ai.action_score(u, foe, "dirt_in_the_eyes") > 0.0 and ai.action_score(u, foe, "cast_the_net") > 0.0, "the AI sees what dirt and a net are worth")
	foe.blinded = true
	foe.rooted = true
	_check(is_zero_approx(ai.action_score(u, foe, "dirt_in_the_eyes")) and is_zero_approx(ai.action_score(u, foe, "cast_the_net")), "and nothing twice")
