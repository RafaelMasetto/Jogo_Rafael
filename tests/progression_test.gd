extends Node
## Automated test of progression: XP, levels, gear, stash, market,
## saves with that data and old saves (version 1) that still load.
##
## Run (uses a separate save folder, never the real saves):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/progression_test.tscn
## With "-- --showcase", leaves a sample campaign in slot 3 of user://saves_teste
## (levels to spend, a full stash) for taking screenshots.

var _failures: Array = []
var _checks := 0


func _ready() -> void:
	SaveSystem.save_dir = "user://saves_teste"
	Loc.set_language("en", false)  # the checks read English texts
	_test_levels()
	_test_skill_tree()
	_test_gear()
	_test_market()
	_test_town_races()
	_test_saves()
	_test_art()
	_test_company_ui()
	_test_breakdowns()
	_test_large_company()  # step 44b
	if OS.get_cmdline_user_args().has("--showcase"):
		_make_showcase()
	if _failures.is_empty():
		print("PROGRESSION TEST: PASSED (%d checks)" % _checks)
		get_tree().quit(0)
	else:
		print("PROGRESSION TEST: FAILED")
		for f in _failures:
			print("  - ", f)
		get_tree().quit(1)


func _check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(what)


func _new_campaign(seed_value: int) -> void:
	Game.debug_seed = seed_value
	Game.new_campaign()


# ------------------------------------------------------------------ levels

func _test_levels() -> void:
	_new_campaign(11)
	var m: Combatant = Game.company[0]
	var wage_before := m.wage
	_check(m.gain_xp(60, Game.rng) == 0 and m.level == 1, "60 XP does not level up")
	_check(m.gain_xp(60, Game.rng) == 1 and m.level == 2, "120 XP: level 2")
	_check(m.level_ups == 1 and m.wage == wage_before + GameData.WAGE_PER_LEVEL, "a level to spend and a higher wage")
	_check(m.level_rolls.size() == GameData.LEVEL_UP_STATS.size(), "increases rolled for every stat")
	for stat in GameData.LEVEL_UP_STATS:
		var roll: int = m.level_rolls.get(stat[0], -1)
		var span := m.rise_range(stat[0])
		_check(roll >= span.x and roll <= span.y, "%s increase within its Prowess range" % stat[1])

	_check(m.level_lessons.size() == 2 and m.level_lessons[0] != m.level_lessons[1], "two stats rise by themselves (step 22c)")
	m.level_lessons = ["max_hp", "melee_skill"]
	_check(not Game.level_up(m, []), "must pick one stat")
	_check(not Game.level_up(m, ["initiative", "resolve"]), "only one")
	_check(not Game.level_up(m, ["max_hp"]), "not one that rises already")
	_check(not Game.level_up(m, ["gold"]), "does not accept a made-up stat")
	var before := {"max_hp": m.max_hp, "hp": m.hp, "melee_skill": m.melee_skill, "initiative": m.initiative}
	var rolls := m.level_rolls.duplicate()
	_check(Game.level_up(m, ["initiative"]), "level up: the two practised, and the one picked")
	_check(m.max_hp == before["max_hp"] + rolls["max_hp"] and m.hp == before["hp"] + rolls["max_hp"], "max and current health go up")
	_check(m.melee_skill == before["melee_skill"] + rolls["melee_skill"], "attack goes up")
	_check(m.initiative == before["initiative"] + rolls["initiative"], "initiative goes up")
	_check(m.level_ups == 0 and m.level_rolls.is_empty(), "nothing left to spend")

	var gained := m.gain_xp(GameData.XP_FOR_LEVEL[GameData.MAX_LEVEL] + 5000, Game.rng)
	_check(m.level == m.max_level() and m.max_level() == 99 and gained == 97, "huge XP stops at the max level, 99")
	# Levels 3 to 10 are picked; above 10 a veteran's level raises every stat at once (step 18a).
	_check(m.level_ups == 8 and not m.level_rolls.is_empty(), "several levels stacked up (%d)" % m.level_ups)
	_check(Game.level_up(m, [_free_pick(m)]) and not m.level_rolls.is_empty() and m.level_lessons.size() == 2,
		"after spending one, the next one is already rolled")
	_check(m.next_level_xp() == -1, "the max level has no next one")


# ------------------------------------------------------------------ skill tree

func _test_skill_tree() -> void:
	# Data: every branch has exactly one skill per tier, and the skills use only known bonuses.
	for branch in GameData.SKILL_BRANCHES:
		var info: Dictionary = GameData.SKILL_BRANCHES[branch]
		_check(GameData.SKILL_GROUPS.has(info["group"]), "branch %s is in a known group" % branch)
		_check(GameData.SKILL_TIER_LEVELS == [2, 3, 4, 5, 6, 7, 9, 11], "eight tiers, at levels 2, 3, 4, 5, 6, 7, 9 and 11 (18a)")
		for tier in range(1, GameData.SKILL_TIER_LEVELS.size() + 1):
			var found: Array = GameData.SKILLS.keys().filter(func(id): return GameData.SKILLS[id]["branch"] == branch and int(GameData.SKILLS[id]["tier"]) == tier)
			# The weapon types' (18b), the fighting styles' (18c), the roles' (18f) and the armor's (20a-3) have a skill at each of the
			# eight tiers. The others keep the levels of before (2, 4, 6): tiers 1, 3 and 5. A background's branch has two (tiers 1 and 3).
			var wanted := 1 if [1, 3, 5].has(tier) or ["weapons", "styles", "roles", "armor"].has(info["group"]) else 0
			if branch == "undead":  # step 38f: all from the grave
				wanted = 14 if tier == 1 else 0
			if branch == "goblin":  # step 38h: from their kits
				wanted = 11 if tier == 1 else 0
			if branch == "handling":  # step 43d: five, for four backgrounds
				wanted = 1 if [1, 2, 3, 4, 6].has(tier) else 0
			if info["group"] == "animals":  # step 43c: five each, at levels 3 to 7
				wanted = 1 if tier >= 2 and tier <= 6 else 0
			if branch == "orc":  # step 23e-3: Blood fury and Too stubborn to fall, from birth
				wanted = 13 if tier == 1 else 0  # (step 38g: and the ranks' eleven)
			if info["group"] == "calling" and tier == 5:
				wanted = 0
			if branch == "beast":  # step 23e: all at tier 1, from birth (the kits' "skills"; step 23e-2: Tearing jaws, Elder)
				wanted = 52 if tier == 1 else 0  # step 46b: the heads' four; step 46a: On a neck; 41j: the pond's six; 41i: the bronze birds' six; 43f: the peoples' own four; 43b: the breeds' five; 43a: the dogs' three; step 26: Headlong charge, Ripping tusks, Dies hard; 38b: the ants' six, 38c: the wolves' four, 38d: the spiders' three, 38e: the boars' three (and Thick hide gone)
			_check(found.size() == wanted, "branch %s has %d skill at tier %d (%s)" % [branch, wanted, tier, found])
		var rule = info["when"]
		var families: Array = rule if rule is Array else [rule]
		for when in families:
			_check(when == "" or ["light", "medium", "heavy", "shield", "two_handed", "free_hand", "two_weapons"].has(when) or GameData.WEAPON_FAMILIES.has(when), "branch %s: known rule %s" % [branch, when])
	for id in GameData.SKILLS:
		var t: Dictionary = GameData.SKILLS[id]
		_check(GameData.SKILL_BRANCHES.has(t["branch"]), "skill %s is in a known branch" % id)
		_check(str(t.get("name", "")) != "" and str(t.get("desc", "")) != "", "skill %s has a name and description" % id)
		for key in t.get("mods", {}):
			_check(GameData.SKILL_MOD_KEYS.has(key), "skill %s: known bonus %s" % [id, key])
		for action in t.get("acts", {}):  # step 18b
			_check(action == "plain" or GameData.ACTIONS.has(action), "skill %s: betters a known action (%s)" % [id, action])
			for key in t["acts"][action]:
				_check(GameData.SKILL_ACT_KEYS.has(key), "skill %s: known change to an action (%s)" % [id, key])
	for weapon_id in GameData.WEAPONS:
		_check(GameData.WEAPON_FAMILIES.has(str(GameData.WEAPONS[weapon_id].get("family", ""))), "weapon %s has a known type" % weapon_id)
	for armor_id in GameData.ARMORS:
		var a: Dictionary = GameData.ARMORS[armor_id]
		_check((a["slot"] == "chest") == a.has("type"), "%s: body armors and only they have a light/heavy type" % armor_id)
	_test_backgrounds_data()
	_test_traits()
	_test_prowess()
	_test_practice()
	_test_endurance()
	_test_gear_fatigue()
	_test_kit_levels()
	_test_kit_skills()
	_test_more_skills()
	_test_skill_pool()
	_test_animals_grow()  # step 43c
	# The old skills keep the levels they had before the tree.
	var old_levels := {"sturdy": 2, "quick_learner": 2, "broad_back": 2, "fleet_footed": 2, "shieldbearer": 2,
		"fearless": 4, "sentinel": 4, "brute_force": 6, "executioner": 6, "war_cry": 6}
	for id in old_levels:
		_check(Combatant.skill_level(id) == old_levels[id], "%s still unlocks at level %d" % [id, old_levels[id]])

	# Rules: the level and points; no skill needs the one before it (step 12d).
	var m := Combatant.create("swordsman", Game.rng, false)
	m.level = 9
	m.skill_points = 3
	_check(m.learn_skill("flurry") and m.learn_skill("whole_blade") and m.learn_skill("sword_drills"), "a branch's skills, in any order")
	_check(not m.can_learn_skill("dodge") and m.skill_points == 0, "no points left")
	m.skill_points = 1
	m.level = 2
	_check(m.can_learn_skill("dodge") and not m.can_learn_skill("light_step"), "level 2: tier 1 only")
	var open_branches := GameData.SKILL_BRANCHES.keys().filter(func(b): return m.branch_open(b)).size()
	_check(m.learnable_skills().size() == open_branches - 1, "every other open branch's tier 1 can be learned (%d)" % m.learnable_skills().size())

	# Bonuses follow the gear.
	var s := Combatant.create("swordsman", Game.rng, false)
	s.traits = []  # skills alone (a Lucky or Cautious trait would add Defense too)
	s.skills = ["true_edge", "crossed_steel", "dodge", "iron_hide", "quick_reflexes"]
	s.set_gear("right_hand", "sword")
	s.set_gear("chest", "chainmail")
	s.endurance = 100  # step 35a: Room 0, the plain edges
	s.test_load = 26  # a mail kit: the Light skills at half (5 past 21), the Heavy ones at none (10 short of 36)
	var armor := s.total_armor()
	_check(s.skill_active("true_edge") and s.skill_mod("hit") == 5 and s.skill_mod("defense") == 4,
		"with a sword in a mail kit (Load 26): True edge works, Slip aside gives 4 of its 8 Defense (%d)" % s.skill_mod("defense"))
	var pieces := func(): return s.equipment.values().reduce(func(sum, id): return sum + int(GameData.item(id).get("armor", 0)), 0)
	_check(not s.knows("iron_hide") and armor == pieces.call() + s.skill_mod("armor") and s.armor_type() == "medium", "chainmail is medium armor now (20a-3): no iron hide")
	s.set_gear("chest", "plate_armor")
	s.test_load = 52  # a plate kit
	_check(s.knows("iron_hide") and not s.skill_active("dodge") and s.total_armor() == roundi(pieces.call() * GameData.IRON_HIDE_SHARE) + s.skill_mod("armor"),
		"iron hide works in plate: 15%% more points (%d), dodge doesn't" % s.total_armor())
	s.set_gear("chest", "leather_armor")
	s.test_load = 6
	_check(s.total_armor() == pieces.call() + s.skill_mod("armor"), "leather: no iron hide")
	_check(s.skill_mod("defense") == 8 and s.skill_mod("ranged_defense") == 8, "leather: dodge adds its Defense")
	_check(s.current_initiative() == s.initiative + 20, "quick reflexes: +20 Initiative at a light Load")
	s.unequip("chest")
	_check(s.armor_type() == "light" and s.skill_active("dodge"), "no body armor counts as light")
	s.test_load = -1
	s.set_gear("right_hand", "crossbow")
	_check(s.weapon_family() == "crossbow" and s.branch_active("crossbows") and not s.branch_active("bows") and not s.branch_active("swords"),
		"a crossbow works the crossbows branch, not the bows one (18b)")

	# Old mercenaries who learned a tier-2 skill before the tree keep it.
	var veteran := Combatant.create("archer", Game.rng, false)
	veteran.level = 4
	veteran.skills = ["eagle_eye"]
	var copy := Combatant.from_dict(JSON.parse_string(JSON.stringify(veteran.to_dict())))
	_check(copy.has_skill("eagle_eye") and not copy.has_skill("arcing_shot"), "a tier-2 skill learned before the tree stays")


# ------------------------------------------------------------------ gear

func _test_gear() -> void:
	_new_campaign(12)
	var m: Combatant = Game.company[0]
	# The old swordsman's gear (a recruit's depends on the dice): sword, chainmail, helmet, wooden shield.
	for slot in ["right_hand", "chest", "head", "left_hand"]:
		m.set_gear(slot, str(GameData.KITS["swordsman"][slot]))
	_check(m.gear("right_hand") == "sword" and m.gear("chest") == "chainmail" and m.gear("head") == "helmet" and m.gear("left_hand") == "wooden_shield", "the class's starting gear")
	_check(m.total_armor() == 108 and m.gear_fatigue() == 25, "armor 108 (chainmail 84, helmet 24) and fatigue 25 (sword 4 + chainmail 12 + helmet 3 + shield 6)")
	_check(m.current_initiative() == m.initiative + m.skill_mod("initiative") + m.gear_bonus("initiative"),
		"the gear takes nothing off Initiative (step 19b)")
	_check(m.max_fatigue() == maxi(GameData.MIN_FATIGUE_POOL, m.endurance - m.fatigue_penalty()), "the fatigue pool: Endurance less the gear's fatigue")

	Game.stash.append("broadsword")
	_check(Game.equip_from_stash(m, 0), "equip from the stash")
	_check(m.gear("right_hand") == "broadsword" and Game.stash == ["sword"], "the old sword goes back to the stash")
	_check(Game.unequip_to_stash(m, "head") and m.gear("head") == "" and Game.stash.has("helmet"), "remove the helmet")
	_check(m.total_armor() == 84, "no helmet: armor 84")
	_check(not Game.unequip_to_stash(m, "right_hand") and m.gear("right_hand") == "broadsword", "the weapon slot cannot be left empty")
	_check(not Game.unequip_to_stash(m, "head"), "does not remove what is not worn")
	Game.stash.append("plate_armor")
	_check(Game.equip_from_stash(m, Game.stash.find("plate_armor")) and m.gear("chest") == "plate_armor", "put on plate armor")
	_check(m.total_armor() == 165 and m.gear_fatigue() == 35, "plate: armor 165, fatigue 35 (broadsword 5, plate 24, shield 6)")
	_check(not Game.equip_from_stash(m, 99), "an invalid index does not equip")

	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var bandit := Combatant.create("raider", rng, true)
	bandit.set_gear("right_hand", "axe")  # whichever of the raider's weapons it rolled
	bandit.upgrade_gear(rng, 1.0)
	_check(bandit.gear("right_hand") == "horsemans_axe" and bandit.gear("chest") == "boiled_jack" and bandit.gear("head") == "helmet",
		"a strong warband upgrades its gear (33e: the leather cuirass up its own path, to the boiled jack)")
	_test_slots()
	_test_bag()
	_test_quivers()
	_test_thrown()


## Step 23h-3: thrown weapons: the left hand for anyone, not a second weapon nor a shield, their action, the kits that
## carry them with spares in the bag, the stash's Equip, each people's own.
func _test_thrown() -> void:
	var thrown: Array = GameData.WEAPONS.keys().filter(func(id): return GameData.is_thrown(id))
	_check(thrown.size() == 26, "twenty-six thrown weapons (%d; steps 23h-4 to 23h-6: the orcs', goblins' and undead's grades; 33c: four more of men's)" % thrown.size())
	for id in thrown:
		_check(GameData.item_slot(id) == "left_hand" and GameData.weapon_throws(id) > 0 and GameData.item_actions(id) == ["throw"]
			and GameData.item_summary(id).contains("throws a battle") and PixelArt.item_texture(id) != null,
			"%s: the left hand, its throws, the Throw action, its words and a picture" % id)
	_check(not GameData.is_loot_only("javelin") and not GameData.is_loot_only("throwing_axe") and GameData.item("orc_heavy_javelin")["faction"] == "orc"
		and GameData.item("goblin_darts")["faction"] == "goblin", "men's in the markets, the orcs' and goblins' their own")
	_check(GameData.weapon_throws("goblin_darts") > GameData.weapon_throws("javelin") and int(GameData.WEAPONS["orc_heavy_javelin"]["max_dmg"]) > int(GameData.WEAPONS["javelin"]["max_dmg"]),
		"goblins' lighter, more of them; orcs' heavier")
	var rng := RandomNumberGenerator.new()
	rng.seed = 2303
	var m := Combatant.create("swordsman", rng, false)
	m.skills = []
	m.set_gear("right_hand", "sword")
	m.set_gear("left_hand", "")
	_check(m.can_equip("javelin") and not m.can_equip("javelin", "right_hand") and not m.can_hold_second(), "anyone may hold a javelin in the left hand (no skill), never in the right")
	m.set_gear("left_hand", "javelin")
	_check(m.holds_thrown() and not m.has_two_weapons() and not m.has_shield() and m.action_ids().has("throw") and m.hand_of("throw") == "left_hand"
		and m.hand_of("slash") == "right_hand" and m.shield_defense(false) == 0, "a javelin: Throw from the left hand, not a second weapon, no shield")
	m.set_gear("right_hand", "greatsword")
	_check(not m.can_equip("javelin") and m.equip_block_reason("javelin").contains("throw"), "not beside a two-handed weapon")
	# Kits: the raider without a shield throws javelins, a spare in the bag; the goblin sneak darts, knives in the bag.
	var raiders := 0
	for i in 20:
		var r := Combatant.create("raider", rng, true)
		if r.holds_thrown():
			raiders += 1
			_check(r.gear("left_hand") == "javelin", "a raider's thrown weapon is a javelin")
		_check(r.bag_ids().has("javelin"), "every raider has a spare javelin in the bag")
	_check(raiders > 0, "some raiders carry javelins (%d of 20)" % raiders)
	var orc := Combatant.create("orc_warrior", rng, true, "orc")
	_check(orc.bag_ids() == ["orc_heavy_javelin"] and (orc.gear("left_hand") == "orc_throwing_axe" or orc.has_shield() or orc.is_two_handed() or orc.has_two_weapons()), "an orc tusker throws orc axes, a heavy javelin spare")
	var gob := Combatant.create("goblin_skirmisher", rng, true, "goblin")
	_check(gob.bag_ids() == ["goblin_throwing_knives"] and (gob.gear("left_hand") == "goblin_darts" or gob.has_shield() or gob.has_two_weapons()), "a goblin sneak throws darts, knives spare")
	# The stash's Equip puts a javelin in the left hand and the shield in the stash.
	var stash_before: Array = Game.stash.duplicate()
	m.set_gear("right_hand", "sword")
	m.set_gear("left_hand", "wooden_shield")
	Game.stash = ["javelin"]
	_check(Game.equip_from_stash(m, 0) and m.gear("left_hand") == "javelin" and Game.stash == ["wooden_shield"], "Equip: the javelin in the left hand, the shield to the stash")
	Game.stash = stash_before


## Step 23h-2: quivers: the items, what each weapon needs, who is born with one, the reasons, an old save's archers.
func _test_quivers() -> void:
	for id in ["arrow_quiver", "great_quiver", "bolt_case", "great_bolt_case"]:
		_check(GameData.item_slot(id) == "usable" and GameData.item_shots(id) > 0 and GameData.item_ammo(id) != ""
			and GameData.item_summary(id).contains("shots") and GameData.item_desc(id) != "" and PixelArt.item_texture(id) != null,
			"%s: a usable item with its shots, its words and an icon" % id)
	_check(GameData.item_shots("great_quiver") > GameData.item_shots("arrow_quiver") and GameData.item_shots("great_bolt_case") > GameData.item_shots("bolt_case"),
		"the great ones hold more")
	for id in GameData.WEAPONS:
		var family := str(GameData.WEAPONS[id].get("family", ""))
		_check(GameData.ammo_needed(id) == ("arrow" if family == "bow" else "bolt" if family == "crossbow" else ""), "%s needs %s" % [id, GameData.ammo_needed(id)])
	var rng := RandomNumberGenerator.new()
	rng.seed = 2302
	var m := Combatant.create("swordsman", rng, false)
	m.set_gear("right_hand", "bow")
	m.set_gear("usable", "")
	_check(m.ammo_needed() == "arrow" and m.ammo_shots() == 0 and m.ammo_block_reason().contains("No arrows"), "a bow without a quiver: no arrows, and the reason says so")
	m.set_gear("usable", "bolt_case")
	_check(m.ammo_shots() == 0 and m.ammo_block_reason().contains("no use"), "bolts are no use to a bow")
	m.set_gear("usable", "")
	m.supply_ammo()
	_check(m.gear("usable") == "arrow_quiver" and m.ammo_block_reason() == "" and m.ammo_shots() == 12, "supply_ammo gives the plain quiver: 12 shots")
	m.set_gear("right_hand", "sword")
	m.set_gear("usable", "")
	m.supply_ammo()
	_check(m.gear("usable") == "" and m.ammo_block_reason() == "", "a sword needs nothing and gets nothing")
	# Every kit and recruit born with a bow or a crossbow carries its quiver, upgraded or not.
	var unarmed: Array = []
	for kit_id in GameData.KITS:
		for i in 3:
			var c := Combatant.create(kit_id, rng, true, "human", 5)
			c.upgrade_gear(rng, 1.0)
			if c.ammo_needed() != "" and c.ammo_block_reason() != "":
				unarmed.append(kit_id)
	_check(unarmed.is_empty(), "every archer kit carries its arrows or bolts (missing: %s)" % ", ".join(unarmed))
	var shooters := 0
	for bg in GameData.BACKGROUNDS:
		for i in 3:
			var r := Combatant.create_recruit(bg, rng)
			if r.ammo_needed() != "":
				shooters += 1
				_check(r.ammo_block_reason() == "", "a %s recruit with a %s has its quiver" % [bg, r.gear("right_hand")])
	_check(shooters > 0, "some recruits are born with a bow or a crossbow (%d)" % shooters)
	# The Company screen: a bow with nothing to shoot shows in red, and says why.
	var company_before: Array = Game.company.duplicate()
	m.set_gear("right_hand", "crossbow")
	m.set_gear("usable", "")
	Game.company = [m]
	var screen := CompanyScreen.new(0)
	add_child(screen)
	var warn: Label = screen.find_child("NoAmmo", true, false)
	_check(warn != null and warn.text.contains("no bolts") and warn.tooltip_text.contains("usable-item slot"), "the sheet warns of a crossbow with no bolts")
	screen.queue_free()
	Game.company = company_before


## Step 23h-1: the bag and the usable-item slot: who has them, the rules of a swap, wear, the save, and the Company screen.
func _test_bag() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2301
	var m := Combatant.create("swordsman", rng, false)
	m.display_name = "Bag Tester"
	_check(m.has_slot("usable") and m.has_bag() and m.bag.is_empty() and m.gear("usable") == "", "a person has the usable slot and an empty bag")
	var wolf := Combatant.create("wolf", rng, true)
	_check(not wolf.has_bag() and not wolf.bag_put("dagger"), "a beast has no bag")
	m.set_gear("right_hand", "sword")
	m.set_gear("left_hand", "wooden_shield")
	_check(m.bag_put("spear", 3) and m.bag_put("helmet") and m.bag_put("dagger") and m.bag_full() and not m.bag_put("axe"),
		"the bag holds %d items, no more" % GameData.BAG_SIZE)
	_check(m.bag_ids() == ["spear", "helmet", "dagger"] and m.bag_wear(0) == 3, "each item keeps its wear")
	_check(m.action_ids().has(GameData.BAG_ACTION) and m.action_ids().back() == GameData.REST_ACTION, "a full bag brings the Bag action, before Catch breath")
	# Out of battle any piece swaps; in battle no armor.
	_check(m.bag_swap_block_reason(1, true) != "" and m.bag_swap_block_reason(1) == "", "a helmet swaps only outside a fight")
	# A two-handed spear? The spear is one-handed: it swaps with the sword, the shield stays.
	m.set_wear("right_hand", 2)
	_check(m.swap_from_bag(0, true) and m.gear("right_hand") == "spear" and m.gear("left_hand") == "wooden_shield"
		and m.bag_ids()[0] == "sword" and m.bag_wear(0) == 2 and int(m.armor_wear.get("right_hand", 0)) == 3,
		"a swap: the spear in hand as worn as it was, the sword in its place in the bag with its own wear")
	# A two-handed weapon needs room for the shield.
	m.bag[2] = {"id": "greatsword", "lost": 0}
	_check(m.bag_swap_block_reason(2) != "", "a two-handed weapon from a full bag: no room for the shield (%s)" % m.bag_swap_block_reason(2))
	m.bag_take(1)  # the helmet out
	var at := m.bag_ids().find("greatsword")
	_check(m.swap_from_bag(at) and m.gear("right_hand") == "greatsword" and m.gear("left_hand") == "" and m.bag_ids().has("wooden_shield")
		and m.bag_ids().has("spear") and m.bag.size() == 3, "with room, the greatsword comes out and the spear and shield go in")
	_check(m.bag_swap_block_reason(m.bag_ids().find("wooden_shield")) != "", "no shield beside a two-handed weapon")
	# The save.
	var copy := Combatant.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	_check(copy.bag == m.bag and copy.gear_slots().has("usable"), "the bag goes through a save whole")
	var old := m.to_dict()
	old.erase("bag")
	_check(Combatant.from_dict(old).bag.is_empty(), "an older save loads with an empty bag")
	var junk := m.to_dict()
	junk["bag"].append({"id": "no_such_thing", "lost": 0})
	_check(Combatant.from_dict(junk).bag.size() == 3, "an item that no longer exists is dropped")
	_check(SaveSystem.SAVE_VERSION >= 46, "the save version is 46 or later")
	# Game: the stash and the bag; wear mends; the smith; a member who goes for good leaves the bag in the stash.
	var stash_before: Array = Game.stash.duplicate()
	var wear_before: Dictionary = Game.stash_wear.duplicate(true)
	var company_before: Array = Game.company.duplicate()
	Game.stash = ["axe"]
	Game.stash_wear = {"axe": [4]}
	var n := Combatant.create("swordsman", rng, false)
	n.display_name = "Bag Keeper"
	Game.company = [n]
	_check(Game.stash_to_bag(n, 0) and Game.stash.is_empty() and n.bag_ids() == ["axe"] and n.bag_wear(0) == 4, "the stash's axe goes into the bag, worn")
	Game._mend_all(3)
	_check(n.bag_wear(0) == 1, "what is in the bag mends on the road")
	_check(Game.smith_cost() > 0, "the smith counts what is in the bag")
	_check(Game.bag_to_stash(n, 0) and Game.stash == ["axe"] and Game.stash_entry_wear(0) == 1 and n.bag.is_empty(), "back in the stash, as worn")
	n.set_gear("head", "hood")
	_check(Game.wear_to_bag(n, "head") and n.gear("head") == "" and n.bag_ids() == ["hood"], "a worn piece goes into the bag")
	_check(not Game.wear_to_bag(n, "right_hand"), "the right hand is never left empty")
	n.bag.clear()
	n.bag_put("dagger")
	Game.stay_gone(n)
	_check(Game.stash.has("dagger") and n.bag.is_empty(), "one who leaves for good leaves the bag's items in the stash")
	# The Company screen: the bag under the gear, Wear and Stash, To bag.
	Game.company = [n]
	Game.stash = ["spear"]
	Game.stash_wear = {}
	var screen := CompanyScreen.new(0)
	add_child(screen)
	_check(screen.find_child("Slot_usable", true, false) != null and screen.find_child("BagHead", true, false) != null, "the sheet shows the usable slot and the bag")
	var head: Label = screen.find_child("BagHead", true, false)
	_check(head != null and head.tooltip_text == Glossary.tip("bag") and Glossary.tip("bag").contains(str(GameData.BAG_SIZE)), "the bag's line explains it, with its numbers")
	var to_bag: Button = screen.find_child("StashToBag_0", true, false)
	if to_bag != null:
		to_bag.pressed.emit()
	_check(n.bag_ids() == ["spear"] and Game.stash.is_empty(), "To bag on the stash puts the spear in the bag")
	var item: Button = screen.find_child("BagItem_0", true, false)
	var menu: PopupMenu = screen.find_child("BagMenu_0", true, false)
	_check(item != null and item.tooltip_text.contains("Spear") and menu != null and not menu.is_item_disabled(0) and menu.get_item_text(0).contains("replaces"),
		"the bag's row: a button for the spear, its menu offers Wear (and says what it replaces)")
	var held := n.gear("right_hand")
	if menu != null:
		menu.id_pressed.emit(CompanyScreen.BAG_WEAR)
	_check(n.gear("right_hand") == "spear" and n.bag_ids() == [held], "Wear swaps it with the weapon in hand")
	menu = screen.find_child("BagMenu_0", true, false)
	if menu != null:
		menu.id_pressed.emit(CompanyScreen.BAG_STASH)
	_check(n.bag.is_empty() and Game.stash == [held], "To the stash empties the bag into the stash")
	screen.queue_free()
	Game.company = company_before
	Game.stash = stash_before
	Game.stash_wear = wear_before


## The seven slots (step 8a): the tables, the bodies that have them and the saves that carry them.
func _test_slots() -> void:
	_check(GameData.GEAR_SLOTS.size() == 11 and GameData.GEAR_SLOTS.all(func(s): return GameData.SLOT_NAMES.has(s)), "nine slots (23h-1: the usable item; 33e: the hands), each with a name")
	_check(GameData.BODY_TYPES["humanoid"] == GameData.GEAR_SLOTS.filter(func(s): return s != "barding" and s != "hooves"), "a humanoid has all but a centaur's two")
	for id in GameData.ARMORS:
		_check(GameData.GEAR_SLOTS.has(GameData.item_slot(id)) and GameData.item_slot(id) != "right_hand", "%s goes in a known slot" % id)
	for id in GameData.WEAPONS:
		_check(GameData.item_slot(id) == ("left_hand" if GameData.is_thrown(id) else "right_hand"), "%s goes in the right hand (thrown ones in the left, 23h-3)" % id)
	for kit_id in GameData.KITS:
		var c: Dictionary = GameData.KITS[kit_id]
		for key in ["weapon", "body", "shield"]:
			_check(not c.has(key), "class %s: no old gear key %s" % [kit_id, key])
		for slot in ["chest", "head", "left_hand"]:
			var id := str(c.get(slot, ""))
			_check(id == "" or GameData.item_slot(id) == slot, "class %s: %s in its own slot" % [kit_id, id])

	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var m := Combatant.create("swordsman", rng, false)
	_check(m.gear("legs") == "wool_trousers" and m.gear("feet") == "leather_boots" and m.gear("accessory") == "", "born in wool trousers and leather boots, no accessory")
	m.set_gear("head", "")
	_check(not m.equipment.has("head"), "an empty slot leaves the dictionary")
	m.set_gear("head", "hood")
	_check(m.gear("head") == "hood" and m.gear_slots() == GameData.BODY_TYPES["humanoid"], "set_gear puts it on; a man has nine slots")
	var copy := Combatant.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	_check(copy.equipment == m.equipment and not m.to_dict().has("weapon_id"), "the equipment goes through a save whole, without the old fields")
	var junk := m.to_dict()
	junk["equipment"]["legs"] = "helmet"  # a helmet on the legs, and a slot that does not exist
	junk["equipment"]["tail"] = "hood"
	var cleaned := Combatant.from_dict(junk)
	_check(cleaned.gear("legs") == "" and not cleaned.equipment.has("tail"), "items in the wrong slot are dropped on load")

	# A version 17 save: the four old fields go into their slots; the three new ones stay empty.
	var old := m.to_dict()
	old.erase("equipment")
	old["weapon_id"] = "sword"
	old["body_id"] = "leather_armor"
	old["head_id"] = "helmet"
	old["shield_id"] = "wooden_shield"
	var loaded := Combatant.from_dict(old)
	_check(loaded != null and loaded.gear("right_hand") == "sword" and loaded.gear("chest") == "leather_armor"
		and loaded.gear("head") == "helmet" and loaded.gear("left_hand") == "wooden_shield" and loaded.equipment.size() == 6,
		"a version 17 save loads into the new slots")
	_check(loaded.initiative == m.initiative, "an old save keeps its initiative")
	_test_legs_and_feet()
	_test_barding()  # step 45a
	_test_accessories()
	_test_icons_and_missing_art()

	# A centaur has a barding and hooves in place of legs and feet (step 45a); a beast changes nothing but keeps its fangs.
	var centaur := Combatant.create("spearman", rng, false, "centaur")
	_check(centaur.body_type() == "centaur" and not centaur.has_slot("legs") and not centaur.has_slot("feet")
		and centaur.has_slot("barding") and centaur.has_slot("hooves") and centaur.gear_slots().size() == 9, "a centaur has nine slots too")
	_check(centaur.can_equip("chainmail") and centaur.unequip("legs") == "", "a centaur wears a chest piece, has no legs to undress")
	var wolf := Combatant.create("wolf", rng, true)
	_check(wolf.body_type() == "beast" and wolf.gear_slots().is_empty() and GameData.is_natural(wolf.gear("right_hand")), "a wolf keeps its fangs and has no slots")
	_check(not wolf.can_equip("sword") and not wolf.can_equip("hood") and wolf.equip("hood") == "" and wolf.gear("head") == "",
		"a wolf puts nothing on")
	_check(wolf.equip_block_reason("hood") != "", "and says why (%s)" % wolf.equip_block_reason("hood"))
	_check(GameData.item_fits("chainmail", "humanoid") and GameData.item_fits("chainmail", "centaur") and not GameData.item_fits("chainmail", "beast"),
		"item_fits follows the body's slots")
	var wolf_copy := Combatant.from_dict(wolf.to_dict())
	_check(wolf_copy != null and wolf_copy.gear("right_hand") == wolf.gear("right_hand"), "a saved wolf keeps its fangs")


## Step 45a: what a centaur wears on the horse's half: who can, what it is worth beside a person's legs and feet, the wear, the bag, old saves.
func _test_barding() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 451
	var horse := Combatant.create("spearman", rng, false, "centaur")
	var man := Combatant.create("spearman", rng, false, "human")
	_check(horse.gear("hooves") == "plain_shoes" and horse.gear("barding") == "" and horse.gear("legs") == "" and horse.gear("feet") == "", "born in plain shoes, and nothing else")
	for id in GameData.ARMORS:
		var theirs := GameData.is_centaur_gear(id)
		if theirs and not GameData.is_basic(id):
			_check(horse.can_equip(id) and not man.can_equip(id) and man.equip_block_reason(id).contains("only a centaur"), "%s: a centaur's alone" % id)
			_check(not GameData.gear_for_sale().has(id) and GameData.item_details(id).contains("only a centaur"), "%s: in no shop's common stock, and it says whose it is" % id)
		if ["legs", "feet"].has(GameData.item_slot(id)):
			_check(not horse.can_equip(id) and not theirs, "%s: no centaur's" % id)
	# Each barding is a person's legs and feet of the grade together.
	for i in 4:
		var id := str(GameData.ARMOR_PATHS["barding"][i])
		var legs := str(GameData.ARMOR_PATHS["legs"][i])
		var feet := str(GameData.ARMOR_PATHS["feet"][i])
		for key in ["armor", "fatigue"]:
			_check(int(GameData.item(id)[key]) == int(GameData.item(legs)[key]) + int(GameData.item(feet)[key]), "%s: %s of %s and %s together" % [id, key, legs, feet])
	# A whole kit of a grade weighs and holds on a centaur what it does on a person.
	for grade in range(1, 4):
		var loads: Array = []
		for c in [Combatant.create("spearman", rng, false, "human"), Combatant.create("spearman", rng, false, "centaur")]:
			c.gear_to_grade(grade, rng)
			loads.append([c.armor_load(), c.total_armor() - c.skill_mod("armor")])
		_check(loads[0] == loads[1], "grade %d: the same Load and armor on both (%s)" % [grade, loads])
	# Its points are the body's, after the chest's.
	horse.set_gear("chest", "chainmail")
	horse.set_gear("barding", "mail_trapper")
	var chest := int(GameData.item("chainmail")["armor"])
	_check(horse.body_armor() >= chest + 50 and horse.armor_breakdown().contains("Mail trapper 50"), "the body's armor, and it is told: %s" % horse.armor_breakdown())
	horse.wear_armor(chest + 10)
	_check(horse.piece_left("chest") == 0 and horse.piece_left("barding") == 40, "the chest wears down first, then the barding")
	horse.armor_wear.clear()
	# The shoes.
	var walk := horse.step_fatigue()
	horse.set_gear("hooves", "light_shoes")
	_check(horse.step_fatigue() == maxi(1, walk - 1), "light shoes: a tile costs 1 fatigue less")
	# The saddlebags: two places more, and what no longer fits goes to the stash.
	Game.stash.clear()
	Game.stash_wear.clear()
	Game.company = [horse]
	horse.bag.clear()
	horse.set_gear("barding", "saddlebags")
	for id in ["axe", "dagger", "club", "helmet", "hood"]:
		_check(horse.bag_put(id), "%s in the saddlebags" % id)
	_check(horse.bag_full() and horse.bag_size() == 5 and man.bag_size() == GameData.BAG_SIZE, "five, no more")
	_check(Combatant.from_dict(JSON.parse_string(JSON.stringify(horse.to_dict()))).bag.size() == 5, "five through a save")
	Game.stash = ["mail_trapper"]
	_check(Game.equip_from_stash(horse, 0) and horse.bag_ids() == ["axe", "dagger", "club"] and Game.stash.has("hood") and Game.stash.has("helmet") and Game.stash.has("saddlebags"), "a trapper on: the last two and the bags to the stash: %s" % [Game.stash])
	horse.set_gear("barding", "saddlebags")
	Game.stash.clear()
	_check(Game.wear_to_bag(horse, "barding") and horse.bag.size() == 3 and Game.stash == ["saddlebags"] and horse.gear("barding") == "", "into their own bag, already full: they end in the stash, and are not lost")
	# Older saves: plain shoes, no barding. Shoes taken off stay off.
	var old := horse.to_dict()
	old["equipment"].erase("barding")
	old["equipment"].erase("hooves")
	var back := Combatant.from_dict(old)
	_check(back.gear("hooves") == "plain_shoes" and back.gear("barding") == "", "a centaur of an older save")
	horse.set_gear("hooves", "")
	_check(Combatant.from_dict(horse.to_dict()).gear("hooves") == "", "barefoot stays barefoot")
	Game.company = []
	Game.stash.clear()


## Legs and feet are items (step 8b): everyone's basic pair, the better ones, saves, markets and the figure.
func _test_legs_and_feet() -> void:
	for id in GameData.ARMORS:
		var a: Dictionary = GameData.ARMORS[id]
		if GameData.is_basic(id):
			_check(["legs", "feet", "hooves"].has(a["slot"]) and int(a["armor"]) == 0 and int(a["fatigue"]) == 0, "%s: basic, no fatigue, no armor" % id)
	for race_id in GameData.RACES:
		var pair := GameData.basic_pair(race_id)
		if race_id == "centaur":
			_check(pair == {"hooves": "plain_shoes"} and GameData.is_basic("plain_shoes"), "a centaur is born shod (step 45a)")
			continue
		_check(GameData.item_slot(pair["legs"]) == "legs" and GameData.item_slot(pair["feet"]) == "feet"
			and GameData.is_basic(pair["legs"]) and GameData.is_basic(pair["feet"]), "%s: a basic pair of legs and feet" % race_id)
	var stats := {"leather_leggings": [15, 2], "mail_chausses": [30, 8], "hobnailed_boots": [12, 3]}  # step 33b-1: armor x3
	for id in stats:
		_check(GameData.item(id)["armor"] == stats[id][0] and GameData.item(id)["fatigue"] == stats[id][1] and not GameData.is_basic(id),
			"%s: armor %d, fatigue %d" % [id, stats[id][0], stats[id][1]])

	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var born := {"orc_warrior": ["hide_leggings", "fur_boots"], "goblin_skirmisher": ["patched_trousers", "foot_wraps"],
		"skeleton": ["grave_rags", "rotted_boots"], "draugr": ["grave_rags", "rotted_boots"], "archer": ["wool_trousers", "leather_boots"]}
	for kit_id in born:
		if not GameData.KITS.has(kit_id):
			_check(false, "class %s exists" % kit_id)
			continue
		var c := Combatant.create(kit_id, rng, true)
		_check([c.gear("legs"), c.gear("feet")] == born[kit_id], "%s is born in %s" % [kit_id, born[kit_id]])
	_check(Combatant.create("spearman", rng, false, "centaur").gear("legs") == "", "a centaur wears no trousers")
	_check(Combatant.create("wolf", rng, true).equipment.keys() == ["right_hand"], "a wolf wears nothing")

	# The pieces count: armor and fatigue over every slot.
	var m := Combatant.create("archer", rng, false)
	var armor := m.total_armor()
	var fatigue := m.gear_fatigue()
	m.equip("mail_chausses")
	m.equip("hobnailed_boots")
	_check(m.total_armor() == armor + 42 and m.gear_fatigue() == fatigue + 11, "chausses and hobnailed boots: +42 armor, +11 fatigue")
	_check(Game.unequip_to_stash(m, "feet") and m.gear("feet") == "", "boots can be taken off")
	var upgraded := Combatant.create("raider", rng, true)
	upgraded.upgrade_gear(rng, 1.0)
	_check(upgraded.gear("legs") == "leather_leggings" and upgraded.gear("feet") == "hobnailed_boots", "a strong warband wears better leggings and boots")

	# Saves: from before legs and feet were items, everyone gets the basic pair; an empty slot stays empty after.
	var bare := Combatant.create("swordsman", rng, false)
	bare.unequip("legs")
	var d := bare.to_dict()
	_check(d["equipment"].has("legs") and d["equipment"]["legs"] == "", "an empty slot is saved as empty")
	_check(Combatant.from_dict(JSON.parse_string(JSON.stringify(d))).gear("legs") == "", "an undressed slot stays undressed")
	var v18 := bare.to_dict()
	v18["equipment"].erase("legs")
	v18["equipment"].erase("feet")
	var v18_loaded := Combatant.from_dict(v18)
	_check(v18_loaded.gear("legs") == "wool_trousers" and v18_loaded.gear("feet") == "leather_boots"
		and v18_loaded.total_armor() == bare.total_armor() and v18_loaded.current_initiative() == bare.current_initiative(),
		"a version 18 save gets its basic pair, and no stat moves")
	var orc_dict := Combatant.create("orc_warrior", rng, true).to_dict()
	orc_dict["equipment"].erase("legs")
	orc_dict["equipment"].erase("feet")
	_check(Combatant.from_dict(orc_dict).gear("legs") == "hide_leggings", "an old orc gets hide leggings back")

	# The figure shows them; the stash keeps them, but no market buys or sells the basic ones.
	var doll := Combatant.create("swordsman", rng, false)
	var dressed := PixelArt.unit_texture(doll, GameData.TEAM_PLAYER).get_image().get_data()
	doll.unequip("legs")
	var no_trousers := PixelArt.unit_texture(doll, GameData.TEAM_PLAYER).get_image().get_data()
	doll.equip("mail_chausses")
	var chausses := PixelArt.unit_texture(doll, GameData.TEAM_PLAYER).get_image().get_data()
	_check(dressed != no_trousers and chausses != no_trousers and chausses != dressed, "the figure shows the trousers, bare legs and the chausses")
	for id in ["wool_trousers", "leather_leggings", "mail_chausses", "hobnailed_boots", "fur_boots"]:
		var tex := PixelArt.item_texture(id)
		_check(tex != null and tex.get_width() > 0, "icon for %s" % id)
	_new_campaign(19)
	var town: Town = Game.world.towns[0]
	for day in 30:
		town.refresh_market(Game.rng, day)
		_check(not town.market.any(func(id): return GameData.is_basic(id)), "no market stocks basic clothes (day %d)" % day)
	Game.stash.clear()
	Game.stash.append("wool_trousers")
	var gold := Game.gold
	_check(not Game.sell_item(town, 0) and Game.stash == ["wool_trousers"] and Game.gold == gold, "nobody buys worn trousers")
	Game.stash.clear()

## Accessories (step 8c): their bonuses, who wears them, where they come from, and the sheet.
func _test_accessories() -> void:
	var bonuses := {"bone_amulet": {"resolve": 10}, "silver_ring": {"initiative": 10}, "bronze_medallion": {"resolve": 15, "initiative": 5}}
	for id in bonuses:
		_check(GameData.item_slot(id) == "accessory" and GameData.is_rare(id) and GameData.item(id)["bonus"] == bonuses[id],
			"%s: an accessory with %s" % [id, bonuses[id]])
		var tex := PixelArt.item_texture(id)
		_check(tex != null and tex.get_width() > 0 and tex.get_image().get_used_rect().size.x > 4, "icon for %s" % id)
	_check(GameData.item_summary("bronze_medallion") == "medallion (Professional), Resolve +15, Initiative +5", "the summary lists the bonus (%s)" % GameData.item_summary("bronze_medallion"))

	var rng := RandomNumberGenerator.new()
	rng.seed = 33
	var m := Combatant.create("archer", rng, false)
	var init := m.current_initiative()
	var resolve := m.current_resolve()
	m.equip("silver_ring")
	_check(m.current_initiative() == init + 10 and m.current_resolve() == resolve, "a silver ring: +10 Initiative")
	_check(m.equip("bone_amulet") == "silver_ring" and m.current_resolve() == resolve + 10 and m.current_initiative() == init,
		"a bone amulet takes the ring's place: +10 Resolve")
	m.equip("bronze_medallion")
	_check(m.current_resolve() == resolve + 15 and m.current_initiative() == init + 5, "a bronze medallion: +15 Resolve, +5 Initiative")
	var copy := Combatant.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	_check(copy.gear("accessory") == "bronze_medallion" and copy.current_resolve() == m.current_resolve(), "the medallion goes through a save")
	_check(Game.unequip_to_stash(m, "accessory") and m.current_resolve() == resolve, "taken off, the bonus goes")

	# The raider chief wears the amulet and is as brave as before it (class Resolve 50 + 10).
	_check(GameData.kit_stat_mid("raider_chief", "resolve") == 50, "the chief's Resolve range is around 50")
	var chief := Combatant.create("raider_chief", rng, true)
	_check(chief.gear("accessory") == "bone_amulet" and chief.current_resolve() == chief.resolve + 10 + chief.skill_mod("resolve"), "the raider chief wears a bone amulet")

	# Only the strongest warbands carry medallions, now and then.
	var medallions := 0
	var weak := 0
	for i in 200:
		var a := Combatant.create("raider", rng, true)
		a.upgrade_gear(rng, 0.6)
		if a.gear("accessory") == "bronze_medallion":
			medallions += 1
		var b := Combatant.create("raider", rng, true)
		b.upgrade_gear(rng, 0.4)
		if b.gear("accessory") != "":
			weak += 1
	_check(medallions > 10 and medallions < 60 and weak == 0, "medallions only in the strongest warbands, now and then (%d of 200)" % medallions)

	# Rare in markets of towns and up, never in a village's.
	_new_campaign(20)
	var in_towns := 0
	for t in Game.world.towns:
		var town: Town = t
		for day in 20:
			town.refresh_market(Game.rng, day)
			var found: int = town.market.filter(func(id): return GameData.item_slot(id) == "accessory" and id != town.find).size()
			if town.kind == "village":
				_check(found == 0, "no accessories in %s's market" % town.display_name)
			in_towns += found
	_check(in_towns > 0, "accessories turn up in towns' markets (%d times)" % in_towns)

	# The sheet shows the bonus.
	var merc: Combatant = Game.company[0]
	merc.set_gear("accessory", "bone_amulet")
	var screen := CompanyScreen.new(0)
	add_child(screen)
	_check(_has_label(screen, "(+10 gear)") and _has_label(screen, "Resolve +10"), "the sheet shows the amulet's +10 Resolve")
	screen.queue_free()
	merc.set_gear("accessory", "")

## Step 21b: every stat's breakdown adds up to what the sheet shows, names its sources, and the gear compares with what is worn.
func _test_breakdowns() -> void:
	_new_campaign(21)
	var sums_ok := true
	var own_first := true
	for i in 40:
		var r := Combatant.create_recruit(GameData.BACKGROUNDS.keys()[i % GameData.BACKGROUNDS.size()], Game.rng)
		for stat in GameData.STAT_NAMES:
			var parts := r.stat_breakdown(stat)
			var total := 0
			for p in parts:
				total += int(p[1])
			if total != r.sheet_value(stat) or parts.any(func(p): return str(p[0]) == "other"):
				sums_ok = false
				print("  breakdown: ", r.background_id, " ", stat, " ", parts, " vs ", r.sheet_value(stat))
			if str(parts[0][0]) != "own":
				own_first = false
	_check(sums_ok, "forty recruits: every stat's breakdown sums to the sheet's number, nothing unexplained")
	_check(own_first, "a breakdown starts with their own")
	var m: Combatant = Game.company[0]
	m.injuries = []
	m.scars = []
	m.set_gear("left_hand", "wooden_shield") if GameData.item("wooden_shield").size() > 0 else null
	var before := m.melee_skill
	m.add_injury("wounded_arm", "melee_skill", -10, 4.0)
	m.add_scar("maimed_hand")
	var parts := m.stat_breakdown("melee_skill")
	_check(parts.has(["Wounded arm", -10]) and parts.has(["Maimed hand", -8]) and int(parts[0][1]) == before,
		"Attack: own as before, the injury and the scar (%s)" % str(parts))
	_check(m.breakdown_text("melee_skill").begins_with("Attack %d: %d own, -10 Wounded arm, -8 Maimed hand" % [m.melee_skill, before]),
		"the text: %s" % m.breakdown_text("melee_skill"))
	if m.has_shield():
		var shield := GameData.item_name(m.gear("left_hand"))
		_check(m.stat_breakdown("melee_defense").any(func(p): return str(p[0]) == shield and int(p[1]) == m.shield_defense(false)),
			"Defense names the shield and what it adds")
	var tip := CompanyScreen.stat_tip(m, "melee_skill")
	_check(tip.contains(m.breakdown_text("melee_skill")) and tip.contains(Glossary.tip("melee_skill")), "the stat's tooltip: the breakdown, then the glossary")
	_check(CompanyScreen.wage_tip(m).contains("%d gold a day" % m.wage) and CompanyScreen.wage_tip(m).contains(Glossary.tip("wages")), "the wage's tooltip")
	# The gear: full numbers, and the difference from what is worn.
	_check(GameData.item_details("axe").begins_with(GameData.item_name("axe") + ": ") and GameData.item_details("axe").contains(GameData.item_desc("axe")),
		"an item's details: name, numbers, what it is")
	_check(GameData.item_compare("axe", "axe").ends_with("the same numbers."), "the same item: the same numbers")
	var diff := int(GameData.item("axe")["max_dmg"]) - int(GameData.item("sword")["max_dmg"])
	_check(GameData.item_compare("axe", "sword").begins_with("Against Sword: ") and (diff == 0 or GameData.item_compare("axe", "sword").contains("most damage %+d" % diff)),
		"an axe against a sword: %s" % GameData.item_compare("axe", "sword"))
	_check(GameData.item_compare("wooden_shield", "").begins_with("Against nothing worn there: defense +"), "a shield against nothing: all a gain")
	# On the screen.
	Game.stash.clear()
	Game.stash.append("axe")
	var screen := CompanyScreen.new(0)
	add_child(screen)
	var ok := true
	for stat in GameData.STAT_NAMES:
		var l := screen.find_child("Stat_" + stat, true, false) as Label
		if l == null or not l.tooltip_text.begins_with(m.breakdown_text(stat)):
			ok = false
			print("  sheet: ", stat, " ", l.tooltip_text.substr(0, 60) if l != null else "missing")
	_check(ok, "every stat on the sheet opens with its breakdown")
	var title := screen.find_child("TitleLine", true, false) as Label
	_check(title != null and title.tooltip_text == CompanyScreen.wage_tip(m), "the title line explains the wage")
	var compare := screen.find_child("Compare_0", true, false) as Label
	_check(compare != null and compare.text.contains(GameData.item_compare("axe", m.gear("right_hand"))), "the stash row compares with what is worn")
	screen.queue_free()
	Game.stash.clear()

## 2026-12-23: the centaurs, painted in Gemini, their human half the humans' own (tools/import_centaurs.gd).
func _test_centaurs(rng: RandomNumberGenerator) -> void:
	var sexes := {}
	for i in 40:
		sexes[Combatant.create_recruit("steppe_runner", rng, "centaur").sex] = true
	_check(sexes.size() == 2, "centaurs are men and women")
	for sex in ["male", "female"]:
		var c := Combatant.create("spearman", rng, false, "centaur")
		c.sex = sex
		c.hair_look = 0
		for slot in ["chest", "head", "left_hand"]:
			c.set_gear(slot, "")
		c.set_gear("right_hand", "")
		var set_id := "centaur_" + str(sex)
		_check(Paperdoll.set_for(c) == set_id, "a %s centaur is drawn from its own layers" % sex)
		var bare := PixelArt.unit_texture(c, 0)
		var human := Combatant.create("spearman", rng, false, "human")
		human.sex = sex
		_check(bare.get_height() > PixelArt.unit_texture(human, 0).get_height() and bare.get_width() > 50, "a centaur is taller than a man, and long")
		var anims := PixelArt.unit_animations(c, 0)
		_check(["idle", "walk", "hit"].all(func(a): return int(anims.get(a, {}).get("frames", 0)) == 12), "a centaur breathes, gallops and flinches in twelve frames")
		_check(int(anims.get("death", {}).get("frames", 0)) == 12, "... and falls in twelve (2026-12-25)")
		c.set_gear("right_hand", "spear")
		# (frame by frame: how wide a frame is goes by the blow of what they hold)
		var fallen: Array = [anims, PixelArt.unit_animations(c, 0)].map(func(a: Dictionary) -> Array:
			var strip: Image = a["death"]["texture"].get_image()
			var wide := strip.get_width() / 12
			return range(12).map(func(i: int) -> Vector2i: return strip.get_region(Rect2i(i * wide, 0, wide, strip.get_height())).get_used_rect().size))
		_check(fallen[0] == fallen[1], "the fallen let go of the spear")
		c.set_gear("right_hand", "")
		# Every layer they have is laid along the fall, and on its last frame each lies low: what was on the head has come down with it.
		for file in DirAccess.get_files_at("res://assets/units/paperdoll/%s/anim/idle" % set_id):
			if not file.ends_with(".png.import"):
				continue
			var part := file.trim_suffix(".import")
			var fall := "res://assets/units/paperdoll/%s/anim/death/%s" % [set_id, part]
			_check(ResourceLoader.exists(fall), "%s: %s falls too" % [set_id, part])
			var strip: Image = (load(fall) as Texture2D).get_image()
			var last := strip.get_region(Rect2i(11 * 120, 0, 120, 88)).get_used_rect()
			_check(strip.get_width() == 12 * 120 and last.size.y > 4 and last.position.y >= 44, "%s: %s lies on the ground (from row %d)" % [set_id, part, last.position.y])
		var pictures := {bare.get_image().get_data(): true}
		for gear in [["chest", "chainmail"], ["head", "kettle_hat"], ["right_hand", "spear"], ["left_hand", "wooden_shield"]]:
			c.set_gear(gear[0], gear[1])
			pictures[PixelArt.unit_texture(c, 0).get_image().get_data()] = true
		_check(pictures.size() == 5, "what a centaur wears and holds shows")
		# The humans' helmets sit on them pixel for pixel.
		var hat := Paperdoll._layer(set_id, "head-kettle-hat", "")
		var human_hat := Paperdoll._layer("human_" + str(sex), "head-kettle-hat", "")
		_check(hat.get_region(hat.get_used_rect()).get_data() == human_hat.get_region(human_hat.get_used_rect()).get_data(), "a centaur's kettle hat is the human's own")
		# In a small portrait: not the whole horse made small.
		var bust := PixelArt.bust(PixelArt.unit_texture(c, 0))
		_check(bust is AtlasTexture and bust.get_width() < bust.get_height() and bust.get_height() == PixelArt.unit_texture(c, 0).get_height(), "a centaur's portrait is upright")
		_check(PixelArt.bust(PixelArt.unit_texture(human, 0)) == PixelArt.unit_texture(human, 0), "a man's is his picture")
	# 2026-12-25: the clip of their blow, by what they hold; whichever is painted plays, with the weapon turned in the fist (centaur_blows_prompts.md).
	var armed := Combatant.create("spearman", rng, false, "centaur")
	for pair in [["spear", "thrust"], ["hunting_bow", "shoot"], ["crossbow", "crossbow"], ["sword", "cut"], ["club", "cut"], ["greatsword", "heavy"], ["", "hooves"]]:
		armed.set_gear("right_hand", pair[0])
		_check(Paperdoll.blow_clip(armed) == pair[1], "a centaur with %s: %s (%s)" % [pair[0] if pair[0] != "" else "nothing", pair[1], Paperdoll.blow_clip(armed)])
	for w in GameData.WEAPONS:
		armed.set_gear("right_hand", w)
		_check(["thrust", "shoot", "cut", "heavy", "throw", "crossbow", "hooves"].has(Paperdoll.blow_clip(armed)), "%s has its way of striking" % w)
	for sex in ["male", "female"]:
		var clips := Paperdoll.animations_of("centaur_" + str(sex))
		for clip in clips:
			if bool(clips[clip].get("blow", false)):
				_check(clips[clip]["aim"].size() == 12 and clips[clip]["hands"].size() == 12 and int(clips[clip]["strike"]) in range(5, 10), "the %s's %s is told whole" % [sex, clip])
	var bar := Image.create(20, 3, false, Image.FORMAT_RGBA8)
	bar.fill(Color.RED)
	for turn in [[0.0, Vector2i(20, 3)], [90.0, Vector2i(3, 20)], [180.0, Vector2i(20, 3)]]:
		var sheet := Image.create(60, 60, false, Image.FORMAT_RGBA8)
		Paperdoll._lay_turned(sheet, bar, Vector2i(2, 1), Vector2i(30, 30), turn[0])
		_check(sheet.get_used_rect().size == turn[1] and sheet.get_pixel(30, 30) == Color.RED, "a weapon turned by %d degrees keeps its length, and stays in the fist (%s)" % [turn[0], sheet.get_used_rect()])
	var slant := Image.create(60, 60, false, Image.FORMAT_RGBA8)
	Paperdoll._lay_turned(slant, bar, Vector2i(2, 1), Vector2i(30, 30), 45.0)
	_check(slant.get_used_rect().size.x in range(13, 18) and slant.get_pixel(40, 40) == Color.RED and slant.get_pixel(20, 20).a == 0.0, "... and by 45 it points down to the right (%s)" % slant.get_used_rect())
	var missing := Paperdoll.missing_layers()
	# 2026-12-24: every chest piece they can wear is painted for them, skirts and all (tools/cut_centaur_gear.py): none is lent by the humans any more.
	var chests: Array = GameData.ARMORS.keys().filter(func(id): return GameData.item_slot(id) == "chest" and GameData.fits_race(id, "centaur") \
			and ResourceLoader.exists("res://assets/units/paperdoll/centaur_male/top-%s.png" % str(id).replace("_", "-")))
	_check(chests.size() == 19, "the centaurs have nineteen chest pieces of their own (%d)" % chests.size())
	for sex in ["male", "female"]:
		var set_id := "centaur_" + str(sex)
		_check((Paperdoll._sets()[set_id].get("lent", []) as Array).is_empty(), "nothing the %s centaur wears is lent" % sex)
		# How much of a layer lies over the horse's chest, between the arms and below the waist's ragged hem: a lent piece stops there (under 10 pixels).
		var skirt := func(img: Image) -> int:
			return range(68, 80).reduce(func(sum, x): return sum + range(52, 60).filter(func(y): return img.get_pixel(x, y).a > 0.5).size(), 0)
		for piece in chests:
			var part := "top-" + str(piece).replace("_", "-")
			_check(not missing.get(piece, {}).has(set_id), "the %s centaur's %s is painted for them" % [sex, piece])
			var own := Paperdoll._layer(set_id, part, "")
			_check(skirt.call(own) > (40 if piece in ["chainmail", "gambeson", "scale_coat", "tunic"] else 10), "the %s's %s falls over the horse's shoulders (%d pixels)" % [sex, piece, skirt.call(own)])
			for move in ["idle", "walk", "hit"]:
				var strip: Image = (load("res://assets/units/paperdoll/%s/anim/%s/%s.png" % [set_id, move, part]) as Texture2D).get_image()
				var wide := strip.get_width() / 12
				_check(range(12).all(func(i): return strip.get_region(Rect2i(i * wide, 0, wide, strip.get_height())).get_used_rect().size.y >= own.get_used_rect().size.y - 7),
					"the %s's %s keeps its skirt through every frame of the %s" % [sex, piece, move])
	# Step 45c: the bardings, painted for them, laid along the horse in every move (tools/lay_barding.gd), under the chest piece, the arm before them.
	_check(Paperdoll.WORN_ORDER.find("barding") < Paperdoll.WORN_ORDER.find("chest"), "the chest piece's skirt falls over the barding")
	for sex in ["male", "female"]:
		var set_id := "centaur_" + str(sex)
		var c := Combatant.create("spearman", rng, false, "centaur")
		c.sex = str(sex)
		c.set_gear("chest", "")
		c.set_gear("barding", "")
		var plain := PixelArt.unit_texture(c, 0).get_image().get_data()
		for id in GameData.ARMORS:
			if GameData.item_slot(id) != "barding":
				continue
			var layer := "barding-" + str(id).replace("_", "-")
			c.set_gear("barding", id)
			_check(not missing.has(id) and PixelArt.unit_texture(c, 0).get_image().get_data() != plain, "%s shows on the %s centaur" % [id, sex])
			var still := (load("res://assets/units/paperdoll/%s/%s.png" % [set_id, layer]) as Texture2D).get_image()
			var body := (load("res://assets/units/paperdoll/%s/bare.png" % set_id) as Texture2D).get_image()
			var skin := 0
			var hidden := 0
			for y in range(40, 58):
				for x in range(60, 72):
					var on := body.get_pixel(x, y)
					if on.a > 0.5 and on.r > 0.5 and on.r - on.b > 0.17 and on.g < on.r * (0.83 if on.r > 0.9 else 0.75):
						skin += 1
						hidden += 1 if still.get_pixel(x, y).a > 0.5 else 0
			_check(skin > 30 and hidden == 0, "%s: the %s's near arm hangs before it (%d of %d hidden)" % [id, sex, hidden, skin])
			var least := 1 << 30
			var most := 0
			for move in ["idle", "walk", "hit"]:
				var strip := (load("res://assets/units/paperdoll/%s/anim/%s/%s.png" % [set_id, move, layer]) as Texture2D).get_image()
				_check(strip.get_width() == 12 * 120 and strip.get_height() == 88, "%s, %s: twelve frames of the %s" % [id, move, sex])
				for i in 12:
					var on := 0
					for y in range(30, 80):
						for x in range(i * 120, (i + 1) * 120):
							on += 1 if strip.get_pixel(x, y).a > 0.5 else 0
					least = mini(least, on)
					most = maxi(most, on)
			_check(least * 1.6 > most, "%s lies whole on the %s in every frame (%d to %d pixels)" % [id, sex, least, most])
	_check(not missing.get("sabatons", {}).has("centaur_male") and not missing.get("kettle_hat", {}).has("centaur_male"),
		"nobody asks for a centaur's boots, nor for the helmets he has")


## Step 8d: every item has an icon, and the list of art still missing is right.
func _test_icons_and_missing_art() -> void:
	for id in GameData.WEAPONS.keys() + GameData.ARMORS.keys():
		if GameData.is_natural(id):
			continue  # fangs never reach a stash or a market
		var tex := PixelArt.item_texture(id)
		var used := tex.get_image().get_used_rect().size if tex != null else Vector2i.ZERO
		_check(used.x >= 3 and used.y >= 3, "%s has an icon (%s)" % [id, used])
	var missing := Paperdoll.missing_layers()
	# Group A of the missing gear (2026-12-11): the human man and woman have their own armour, helmets, legs and
	# feet; the other sets still borrow (art_source/pixellab/variants.md).
	var group_a := ["leather_armor", "chainmail", "plate_armor", "helmet", "closed_helmet", "leather_leggings", "mail_chausses", "hobnailed_boots"]
	for id in ["leather_leggings", "mail_chausses", "hobnailed_boots"]:
		_check(not missing.get(id, {}).has("human_male") and not missing.get(id, {}).has("human_female"),
			"%s has its own art on humans (the other sets get theirs from step 33f-2's Gemini sheets)" % id)
	for id in group_a:
		var slot := GameData.item_slot(id)
		var parts := Paperdoll.set_layers("human_female", "", slot, id)
		_check(parts.size() == 1 and str(parts[0][1]) == "" and str(parts[0][0]).ends_with(id.replace("_", "-")),
			"a human draws %s with its own layer, not a recoloured stand-in (%s)" % [id, parts])
		_check(not missing.has(id) or not missing[id].has("human_male"), "%s is no longer missing on the human man" % id)
	_check(Paperdoll.set_layers("orc_male", "orc", "chest", "gambeson") == [["top-orc-bone-armor", ""]],
		"an orc's chosen look (bone armour for any chest piece) is not replaced by a layer of the same name")
	# (Step 33f-2 paints the free peoples' chainmail one by one: whoever has none yet borrows, whoever has it wears it.)
	for set_id in ["dwarf_male", "dwarf_female", "elf_male", "winged_male", "winged_female"]:
		var own := ResourceLoader.exists("res://assets/units/paperdoll/%s/top-chainmail.png" % set_id)
		_check(Paperdoll.set_layers(set_id, "", "chest", "chainmail") == ([["top-chainmail", ""]] if own else [["top-gambeson", "mail"]]),
			"the %s wears its own chainmail when it has one, else the gambeson recoloured" % set_id)
	for id in ["wool_trousers", "leather_boots", "hide_leggings", "fur_boots", "patched_trousers", "foot_wraps", "grave_rags", "rotted_boots", "gambeson"]:
		_check(not missing.has(id), "%s has its own art wherever it is worn" % id)
	var other := Paperdoll.missing_other_art()
	# Step 33f-2: Gemini's armor sheets A to D gave every accessory, glove and market shield its own picture; only the
	# goblins' pot lid (a buckler's look, drawn in code) is left.
	_check(other["accessories"] == [] and other["shields"] == ["goblin_pot_lid"],
		"drawn in code: only the goblins' pot-lid buckler (%s)" % [other])
	for id in ["buckler", "steel_buckler", "spiked_buckler", "duellists_buckler", "the_masters_buckler", "wooden_shield",
			"iron_rimmed_shield", "reinforced_shield", "bossed_war_shield", "the_sea_kings_board", "board_heater",
			"painted_heater", "heater_shield", "knights_heater", "the_last_blazon", "wicker_pavise", "boarded_pavise",
			"iron_faced_pavise", "tower_shield", "the_doorward"]:
		var path: String = Paperdoll.WEAPON_DIR + id + ".png"
		_check(str(GameData.ARMORS[id].get("picture", "")) == id and ResourceLoader.exists(path),
			"the %s has its own Gemini picture" % id)
		if ResourceLoader.exists(path):
			var file := (load(path) as Texture2D).get_image()
			var held := Paperdoll.shield_picture(GameData.ARMORS[id])
			_check(held != null and held.get_size() == file.get_size(), "the %s is held as that picture" % id)
			_check(Paperdoll.item_icon(id) != null and Paperdoll.item_icon(id).get_size() == file.get_used_rect().size,
				"the %s's icon is that picture" % id)
	_check(Paperdoll.shield_picture(GameData.ARMORS["the_doorward"]).get_size().y > Paperdoll.shield_picture(GameData.ARMORS["buckler"]).get_size().y * 2,
		"a tower shield stands far taller than a buckler")
	for id in ["leather_gloves", "riveted_gloves", "mail_mittens", "plate_gauntlets", "the_saints_hands"]:
		var path: String = Paperdoll.ITEM_ICON_DIR + id + ".png"
		_check(ResourceLoader.exists(path), "the %s has its painted icon" % id)
		if ResourceLoader.exists(path):
			var file := (load(path) as Texture2D).get_image()
			_check(Paperdoll.item_icon(id) != null and Paperdoll.item_icon(id).get_size() == file.get_used_rect().size,
				"the %s's icon is that picture" % id)
			_check(PixelArt.item_texture(id).get_size() == Vector2(file.get_used_rect().size), "the %s's market and company icon is that picture" % id)
	# 2026-12-13: the three accessories' icons (Pixel Engine), loaded as they are; 2026-12-16 the Tusk of the First Chief.
	for id in ["bone_amulet", "silver_ring", "bronze_medallion", "tusk_of_the_first_chief"]:
		var icon := Paperdoll.item_icon(id)
		var file := (load(Paperdoll.ITEM_ICON_DIR + id + ".png") as Texture2D).get_image()
		_check(icon != null and icon.get_size() == file.get_used_rect().size and icon.get_size().x >= 20,
			"the %s has its own icon (%s)" % [id, icon.get_size() if icon != null else Vector2i.ZERO])
		_check(PixelArt.item_texture(id).get_size() == Vector2(icon.get_size()), "the %s's market and company icon is that picture" % id)
	# 2026-12-11: the war axe, greatsword and the two round shields have their own PixelLab pictures.
	for id in ["war_axe", "greatsword"]:
		_check(not other["weapons"].has(id) and str(GameData.WEAPONS[id]["art"]) == id, "the %s has its own picture, not a recoloured one" % id)
	for look in ["wooden", "reinforced"]:
		var pic := Paperdoll.shield_image(look)
		var file := (load("res://assets/units/weapons/%s_shield.png" % look) as Texture2D).get_image()
		_check(pic != null and pic.get_size() == file.get_size() and pic.get_size().y > 17,
			"the %s shield is drawn from its picture (%s), not in code" % [look, pic.get_size() if pic != null else Vector2i.ZERO])
	# 2026-12-16: pictures of their own (PixelLab, Pixflux) for the woodcutter's axe, the orc great cleaver and the legion
	# bow, held in the still figure and shown as the icon; the painted attack clips still swing the borrowed "art".
	for id in ["woodcutter_axe", "orc_great_cleaver", "legion_bow"]:
		var w: Dictionary = GameData.WEAPONS[id]
		var file := (load(Paperdoll.WEAPON_DIR + id + ".png") as Texture2D).get_image()
		_check(not other["weapons"].has(id) and Paperdoll.still_art(w) == id and Paperdoll.still_tint(w) == "",
			"the %s is drawn from its own picture" % id)
		_check(Paperdoll.item_icon(id) != null and Paperdoll.item_icon(id).get_size() == file.get_used_rect().size,
			"the %s's icon is that picture" % id)
		_check(str(w["art"]) != id and ResourceLoader.exists(Paperdoll.WEAPON_DIR + str(w["art"]) + ".png"),
			"the %s's attack clips keep the borrowed layer (%s)" % [id, w["art"]])
	# 2026-12-17: Gemini's sheet A (art_source/gemini/weapons_prompts.md), cut by tools/cut_weapon_sheet.gd: the
	# masterwork and late market weapons hold and show their own picture, untinted; their attacks keep the borrowed art.
	for id in ["broadsword", "knights_sword", "rondel_dagger", "battle_axe", "morning_star", "war_spear", "partisan",
			"dane_axe", "longbow", "war_bow", "arbalest"]:
		var w: Dictionary = GameData.WEAPONS[id]
		var path: String = Paperdoll.WEAPON_DIR + id + ".png"
		_check(ResourceLoader.exists(path) and Paperdoll.still_art(w) == id and Paperdoll.still_tint(w) == ""
			and not other["weapons"].has(id), "the %s is drawn from its own Gemini picture" % id)
		if ResourceLoader.exists(path):
			var file := (load(path) as Texture2D).get_image()
			_check(Paperdoll.item_icon(id) != null and Paperdoll.item_icon(id).get_size() == file.get_used_rect().size
				and file.get_height() >= 12, "the %s's icon is that picture (%s)" % [id, file.get_size()])
		_check(str(w["art"]) != id, "the %s's attack clips keep the borrowed layer (%s)" % [id, w["art"]])
	# The arbalest is a crossbow by its family, not its picture's name: held level, not upright like a bow.
	var held := {}
	for id in ["arbalest", "war_bow"]:
		var archer := _armed(id)
		var set_id: String = Paperdoll.set_for(archer)
		held[id] = Paperdoll._held(archer, set_id, Paperdoll._sets()[set_id]).get_used_rect().size
	_check(held["arbalest"].x > held["arbalest"].y and held["war_bow"].x < held["war_bow"].y,
		"the arbalest is held level and the war bow upright (%s, %s)" % [held["arbalest"], held["war_bow"]])
	# The enemies' weapons (sheets I to Q, 2026-12-22): every one its own picture.
	var foreign: Array = GameData.WEAPONS.keys().filter(func(id): return ["orc", "goblin", "undead"].has(str(GameData.WEAPONS[id].get("faction", ""))))
	var borrowed: Array = foreign.filter(func(id): return Paperdoll.still_art(GameData.WEAPONS[id]) != id or Paperdoll.still_tint(GameData.WEAPONS[id]) != "" \
		or not ResourceLoader.exists(Paperdoll.WEAPON_DIR + str(id) + ".png"))
	_check(foreign.size() >= 94 and borrowed.is_empty(), "every enemy weapon has its own picture (%d, borrowed: %s)" % [foreign.size(), borrowed])
	# The PixelLab weapons shrunk to the figures' scale (2026-12-17, tools/weapon_art.gd): each picture is its length tall.
	var lengths: Dictionary = preload("res://tools/weapon_art.gd").LENGTHS
	var wrong := []
	for art in lengths:
		var pic := (load(Paperdoll.WEAPON_DIR + str(art) + ".png") as Texture2D).get_image()
		if pic.get_used_rect().size.y != int(lengths[art]):
			wrong.append("%s %d" % [art, pic.get_used_rect().size.y])
	_check(wrong.is_empty(), "every PixelLab weapon is drawn at its length (%s)" % [wrong])
	_check(int(lengths["short_sword"]) < 30 and int(lengths["dagger"]) < 18 and int(lengths["spear"]) < 50,
		"a sword, a dagger and a spear are about their true length beside a 45 px man")
	var lumberjack := _armed("woodcutter_axe")
	_check(PixelArt.unit_animations(lumberjack, GameData.TEAM_PLAYER).has("attack"), "a man with the woodcutter's axe still swings it with painted frames")
	# Sheet E of the action icons (2026-12-16): sixteen pictures of their own, no longer borrowed.
	const SHEET_E := ["bite", "gore", "spit", "hamstring", "drag_down", "web", "blinding_spit", "bowl_over", "throw", "use_bag", "roundhouse"]
	for id in SHEET_E:
		_check(str(GameData.ACTIONS[id].get("icon", "")) == id, "the action %s shows its own picture (sheet E)" % id)
	for b in ["medium_armor", "beast", "orc"]:
		_check(SkillIcons.branch_picture(b) == SkillIcons.picture(b) and SkillIcons.picture(b) != null, "the branch %s has its own emblem (sheet E)" % b)
	for id in ["venom", "blood_fury"]:
		_check(SkillIcons.skill_icon(id) == SkillIcons.picture(id) and SkillIcons.skill_mark(id) == 0, "%s shows its own icon, unmarked (sheet E)" % id)
	# Step 14a: a painted icon for every skill branch and every battle ability; a skill borrows its branch's,
	# marked with its tier, unless it has its own.
	var no_icon: Array = GameData.SKILL_BRANCHES.keys().filter(func(b): return SkillIcons.branch_picture(b) == null)
	_check(no_icon.is_empty(), "every skill branch has its icon (missing: %s)" % ", ".join(no_icon))
	# Step 17a: the actions that are more than a plain blow keep 12f's painted icons (the plain blows show the weapon).
	for id in GameData.ACTIONS:
		var icon := str(GameData.ACTIONS[id].get("icon", ""))
		_check(icon != "", "the action %s names its picture (17f)" % id)
		var pic := SkillIcons.ability_icon(id)
		if ["aimed_shot", "shield_bash", "shield_wall", "war_cry"].has(id) or SHEET_E.has(id):  # painted in 14a, and sheet E
			_check(pic != null and pic.get_width() == SkillIcons.SIZE, "the action %s has its own %d px icon" % [id, SkillIcons.SIZE])
		elif pic != null:  # the 17f sheet, once the owner has painted it (art_source/gemini/action_icons_prompts.md)
			_check(pic.get_width() == SkillIcons.SIZE, "the action %s's painted icon is %d px" % [id, SkillIcons.SIZE])
	# The owner, 2026-12-19: a picture for every skill (art_source/gemini/skill_pictures_*_prompts.md, 16 sheets).
	# Step 38b: the monsters' new passives wait for the owner to paint them (monster_icons_prompts.md): take each out once it is in.
	var no_own: Array = GameData.SKILLS.keys().filter(func(s): return SkillIcons.picture(s) == null)
	no_own = no_own.filter(func(s): return not ["bronze_wings", "startled_by_din", "feathers_of_bronze", "first_of_the_flock",
		"waterlogged", "does_not_let_go", "never_dry", "keeper_of_the_drowned", "wet_hair", "nobody_strikes_her_first", "deaf_as_bronze", "arrows_bring_it_down", "on_a_neck", "full_jaws", "fire_in_the_throat", "thinks_for_the_others", "puts_heads_back"].has(s))  # step 41i: waiting for bronze_birds_prompts.md
	_check(no_own.is_empty(), "every skill has its own picture (missing: %s)" % ", ".join(no_own))
	var bad_size: Array = GameData.SKILLS.keys().filter(func(s): return SkillIcons.picture(s) != null and SkillIcons.picture(s).get_width() != SkillIcons.SIZE)
	_check(bad_size.is_empty(), "every skill's picture is %d px (not: %s)" % [SkillIcons.SIZE, ", ".join(bad_size)])
	_check(SkillIcons.skill_icon("keep_at_bay") == SkillIcons.picture("keep_at_bay") and SkillIcons.skill_mark("keep_at_bay") == 0,
		"Keep at bay shows its own picture, with no tier numeral")
	for id in ["bay", "nose_down", "run_down", "turn_the_quarry", "watch_over", "stand_him_off", "shoulder_a_gap", "squeal", "over_their_heads", "go_for_the_hand", "drag_him_out",
			"hold_at_bay", "end_of_the_course", "drive_them_off", "rake_the_line", "out_of_the_air", "noose", "sic", "mends_the_paw", "two_hunters", "silk_bandage", "undermine",
			"cull_the_stray", "broadside", "eat_the_blade", "carry_them_out", "come_up_under", "go_to_ground", "rip_the_straps", "far_cry", "lead_astray", "the_third_cry",
			"stoop", "wings_in_the_face", "drop_a_stone", "one_each", "between_them", "set_the_pace"]:
		_check(str(GameData.ACTIONS[id].get("icon", "")) == id and SkillIcons.ability_icon(id) != null, "the action %s shows its own picture (the pets' sheets B to L)" % id)
	for b in ["pet_war_dog", "pet_bull_mastiff", "pet_elkhound", "pet_wolfhound", "pet_steppe_sheepdog", "pet_war_hog", "pet_caracal", "bg_houndsman", "pet_mine_badger", "pet_white_hound",
			"pet_hunting_eagle", "pet_coursers", "pet_tame_wolf", "bg_bear_leader", "handling", "pet_bond", "pet_drill", "pet_tame_boar", "pet_tame_spider", "pet_tame_spitter", "pet_tame_ant", "pet_tame_ant_soldier", "pet_tame_warg", "pet_tame_great_boar"]:
		_check(SkillIcons.branch_picture(b) == SkillIcons.picture(b) and SkillIcons.picture(b) != null, "the branch %s has its own emblem (the pets' sheets C to N)" % b)
	for id in ["formic_spray", "haul_away", "burrow", "crushing_hold", "lock_jaws", "shield_the_brood", "rally_scent", "call_the_brood", "mark_for_the_brood", "cut_free",
			"harry", "circle_the_prey", "lunge", "call_the_hunt", "bone_breaker", "dread_howl", "shake_and_fling", "scatter_bones", "pounce", "reel_in", "acid_spatter", "scuttle_back", "spawn", "cocoon", "silk_the_ground"]:
		_check(str(GameData.ACTIONS[id].get("icon", "")) == id and SkillIcons.ability_icon(id) != null, "the action %s shows its own picture (the monsters' sheets A to C)" % id)
	for id in ["stab_and_scurry", "shoot_from_behind", "eye_shot", "leg_cut", "whip_them_on", "behind_you_lads", "crack_the_whip", "loose",
			"throne_of_shields", "bring_me_its_head", "the_kings_teeth", "shiny_ones_first", "net_them"]:
		_check(str(GameData.ACTIONS[id].get("icon", "")) == id and SkillIcons.ability_icon(id) != null, "the action %s shows its own picture (the goblins' sheets I to K)" % id)
	_check(SkillIcons.branch_picture("goblin") == SkillIcons.picture("goblin_branch") and SkillIcons.picture("goblin_branch") != null, "the goblins have their own emblem (sheet I)")
	for b in ["cleavers", "flails", "polearms"]:  # sheet F (cleaver_flail_polearm_icons_prompts.md)
		_check(SkillIcons.branch_picture(b) == SkillIcons.picture(b) and SkillIcons.picture(b) != null, "the branch %s has its own emblem (sheet F)" % b)
	for id in ["strike", "open_the_wound", "hack_away", "whirl", "pull_down", "cleave_the_helm"]:
		_check(str(GameData.ACTIONS[id].get("icon", "")) == id and SkillIcons.ability_icon(id) != null, "the action %s shows its own picture (sheet F)" % id)
	_check(SkillIcons.skill_icon("war_cry") == SkillIcons.picture("war_cry") and SkillIcons.skill_mark("war_cry") == 0,
		"War cry, a skill with its own icon, shows it unmarked")
	_check(SkillIcons.picture("no_such_branch") == null and SkillIcons.icon_rect(null, 24).custom_minimum_size == Vector2(24, 24),
		"no picture: an empty box of the same size, so rows stay aligned")

# ------------------------------------------------------------------ market

func _test_market() -> void:
	_new_campaign(13)
	var town: Town = Game.world.towns[0]
	town.attachments = []  # step 32d: no gift, and enough of every ware: the usual prices and stock
	for ware in Trade.WARES:
		town.stores[ware] = 6.0
	Game.visit_town(town)
	var rolled: Array = town.market.filter(func(id): return GameData.item_ammo(id) == "" and id != town.find and not GameData.is_centaur_gear(id))
	_check(rolled.size() >= 4 and rolled.size() <= 6, "market with 4 to 6 items by the dice (%s)" % [rolled])
	_check(town.market.has("arrow_quiver") and town.market.has("bolt_case"), "and arrows and bolts always (23h-2)")
	for id in town.market:
		_check(GameData.item_slot(id) != "", "market item exists: %s" % id)
	Game.stash.clear()
	Game.gold = 0
	_check(not Game.buy_item(town, 0), "no gold, no buying")
	Game.gold = 10000  # (the price pass: gear is dear)
	var id: String = town.market[0]
	var size_before := town.market.size()
	var cost := Game.buy_price(town, id)
	_check(Game.gold >= cost and Game.buy_item(town, 0), "buy")
	_check(Game.gold == 10000 - cost and Game.stash == [id] and town.market.size() == size_before - 1,
		"gold deducted and item in the stash")
	# The owner's price pass (2026-12-19): gear costs 3 to 4 times its worth, by grade; it still sells for half its worth.
	_check(Game.buy_price(town, "sword") == 240 and Game.buy_price(town, "arming_sword") == roundi(int(GameData.item("arming_sword")["price"]) * 3.5)
		and Game.buy_price(town, "broadsword") == int(GameData.item("broadsword")["price"]) * 4 and Game.buy_price(town, "knights_sword") == int(GameData.item("knights_sword")["price"]) * 4,
		"a market asks 3, 3.5 and 4 times the worth by grade")
	_check(Game.buy_price(town, "arrow_quiver") == int(GameData.item("arrow_quiver")["price"]) and Game.buy_price(town, "tunic") == 45,
		"quivers keep their price; ungraded clothes three times")
	_check(MarketView.price_tip(town, "broadsword", true).contains("4.0 times") and MarketView.price_tip(town, "broadsword", true).contains("Professional"),
		"the price's tooltip says why it is dear")
	var gold_before := Game.gold
	_check(Game.sell_item(town, 0), "sell")
	_check(Game.gold == gold_before + GameData.sell_price(id) and Game.stash.is_empty() and town.market.has(id),
		"sells for half and the item goes up for sale")
	_check(GameData.sell_price("sword") == 40, "a sword resells for 40")
	var day := Game.day()
	Game.visit_town(town)
	_check(town.market_day == day, "the stock does not change in the same week")


# ------------------------------------------------------------------ saves

# ------------------------------------------------------------------ races in the towns

func _test_town_races() -> void:
	for seed_value in [31, 32, 33]:
		_new_campaign(seed_value)
		var used := {}
		var all_known := true
		# Castles have no people of their own (only the house's soldiers).
		var peopled: Array = Game.world.towns.filter(func(t): return t.kind != "castle")
		for t in peopled:
			var town: Town = t
			if not GameData.other_races().has(town.favored_race):
				all_known = false
			used[town.favored_race] = true
		_check(all_known, "every village, town and city has a people (seed %d)" % seed_value)
		_check(used.size() == mini(GameData.other_races().size(), peopled.size()),
			"each race is the people of some settlement (seed %d)" % seed_value)
		_check(Game.world.towns.all(func(t): return t.kind != "castle" or t.favored_race == ""), "castles have no people")
		# The people are not random: the same map always gives the same result.
		var before: Array = Game.world.towns.map(func(t): return t.favored_race)
		Game.world.assign_town_races()
		_check(Game.world.towns.map(func(t): return t.favored_race) == before, "the towns' people are always the same for the same map")

	var elf_town := Town.new()
	elf_town.favored_race = "elf"
	var dwarf_town := Town.new()
	dwarf_town.favored_race = "dwarf"
	_check(int(elf_town.race_weights()["elf"]) == int(GameData.RACES["elf"]["frequency"]) * GameData.FAVORED_RACE_MULT,
		"the town's people show up 4 times more")
	_check(elf_town.people_text() == "Humans and elves", "text of the town's people")
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var elves_here := 0
	var elves_there := 0
	var humans := 0
	for i in 2000:
		if elf_town.roll_race(rng) == "elf":
			elves_here += 1
		var r := dwarf_town.roll_race(rng)
		if r == "elf":
			elves_there += 1
		elif r == "human":
			humans += 1
	_check(elves_here > elves_there * 2, "many more elves show up in the elven town (%d against %d)" % [elves_here, elves_there])
	_check(humans > 1000, "humans are still the majority (%d of 2000)" % humans)
	elf_town.refresh_recruits(rng, 1)
	_check(elf_town.recruits.all(func(r): return GameData.RACES.has(r.race_id)), "tavern recruits are born with a race")


func _test_saves() -> void:
	_new_campaign(14)
	var town: Town = Game.world.towns[0]
	Game.visit_town(town)
	# An elf and a winged in the company: the race must come back the same from the save.
	Game.company.append(Combatant.create("archer", Game.rng, false, "elf"))
	Game.company.append(Combatant.create("spearman", Game.rng, false, "winged"))
	var m: Combatant = Game.company[1]
	m.gain_xp(300, Game.rng)  # level 3, two levels to spend
	Game.stash.append_array(["longbow", "hood"])
	Game.unequip_to_stash(m, "chest")
	var before := Game.to_save_dict()
	_check(Game.save_game("slot_1"), "save with progression")
	_new_campaign(15)
	_check(Game.load_game("slot_1", false), "load with progression")
	var diff := _diff(before, Game.to_save_dict())
	_check(diff == "", "progression comes back the same from the save (%s)" % diff)
	var loaded: Combatant = Game.company[1]
	_check(loaded.level == 3 and loaded.level_ups == 2 and loaded.level_rolls.size() == GameData.LEVEL_UP_STATS.size(),
		"level and rolls kept")
	_check(loaded.level_lessons == m.level_lessons and loaded.level_lessons.size() == 2, "the level's lessons kept in the save")
	_check(Game.level_up(loaded, [_free_pick(loaded)]), "spend a level after loading")
	_check(Game.stash.has("longbow") and loaded.gear("chest") == "", "stash and gear kept")
	_check(Game.company[-2].race_id == "elf" and Game.company[-1].race_id == "winged", "races kept in the save")
	_check(Game.world.towns.all(func(t): return t.kind == "castle" or t.favored_race != ""), "the towns' people kept in the save")

	# Old save (version 1): no armor/helmet, initiative already reduced, no stash or market.
	# The ids are already English: SaveSystem.read() translates old ids before from_dict() sees them.
	var old := before.duplicate(true)
	old.erase("stash")
	for cd in old["company"]:
		cd["weapon_id"] = "sword"  # version 1 had only the weapon, and a class: everyone a swordsman here
		cd["class_id"] = "swordsman"
		cd.erase("kit_id")
		cd.erase("background_id")
		cd.erase("equipment")
		cd.erase("level_ups")
		cd.erase("level_rolls")
		cd.erase("skills")
		cd.erase("skill_points")
		cd.erase("race_id")
		cd["armor"] = 4
		cd["initiative"] = 100
	var town_races: Array = []
	for td in old["world"]["towns"]:
		town_races.append(td["favored_race"])
		td.erase("market")
		td.erase("market_day")
		td.erase("favored_race")
	old["meta"] = {"version": 1, "saved_unix": 1.0, "summary": "old"}
	_write_json("slot_2", old)
	_check(Game.load_game("slot_2", false), "a version 1 save loads")
	var first: Combatant = Game.company[0]
	var cls: Dictionary = GameData.KITS["swordsman"]
	_check(first.background_id == "border_veteran" and first.kit_id == "", "an old swordsman is a border veteran now")
	_check(first.gear("chest") == cls["chest"] and first.gear("head") == cls["head"] and first.gear("left_hand") == cls.get("left_hand", ""), "an old save gets the class's gear")
	# The old Initiative had the gear's weight taken off (chainmail 6, helmet 1, shield 4): it gets it back, and since
	# step 19b the gear takes nothing off in battle (but for a Quick or Slow trait).
	_check(first.current_initiative() == 100 + 11 + first.trait_mod("initiative"), "the old save's Initiative gets the old gear weight back (step 19b)")
	_check(Game.stash.is_empty(), "an old save starts with an empty stash")
	_check(Game.company.all(func(c): return c.race_id == "human"), "in an old save, everyone becomes human")
	_check(Game.world.towns.map(func(t): return t.favored_race) == town_races, "old save: the towns' people come from the terrain (same as before)")
	var t: Town = Game.world.towns[0]
	Game.visit_town(t)
	_check(not t.market.is_empty(), "old save: the market opens on the next visit")
	_write_json("slot_2", {"meta": {"version": SaveSystem.SAVE_VERSION + 1}, "world": {}})
	_check(not Game.load_game("slot_2", false), "a save from a future version is refused")
	SaveSystem.delete("slot_1")
	SaveSystem.delete("slot_2")


func _write_json(slot: String, data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(SaveSystem.save_dir)
	var f := FileAccess.open(SaveSystem.slot_path(slot), FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()


func _diff(a, b, path := "") -> String:
	var a_num := typeof(a) == TYPE_INT or typeof(a) == TYPE_FLOAT
	var b_num := typeof(b) == TYPE_INT or typeof(b) == TYPE_FLOAT
	if a_num and b_num:
		if absf(float(a) - float(b)) <= 1e-9 * maxf(1.0, absf(float(a))):
			return ""
		return "%s: %s vs %s" % [path, a, b]
	if typeof(a) != typeof(b):
		return "%s: different types" % path
	if a is Dictionary:
		if a.size() != b.size():
			return "%s: different keys" % path
		for key in a:
			if not b.has(key):
				return "%s.%s: missing" % [path, key]
			var d := _diff(a[key], b[key], "%s.%s" % [path, key])
			if d != "":
				return d
		return ""
	if a is Array:
		if a.size() != b.size():
			return "%s: size %d vs %d" % [path, a.size(), b.size()]
		for i in a.size():
			var d := _diff(a[i], b[i], "%s[%d]" % [path, i])
			if d != "":
				return d
		return ""
	return "" if a == b else "%s: %s vs %s" % [path, a, b]


# ------------------------------------------------------------------ art

func _test_art() -> void:
	# Beasts' natural weapons are never items: no icon, nobody in the company wields them.
	var ids: Array = (GameData.WEAPONS.keys() + GameData.ARMORS.keys()).filter(func(id): return not GameData.is_natural(id))
	for id in ids:
		var tex := PixelArt.item_texture(id)
		_check(tex != null and tex.get_width() > 0, "icon for %s" % id)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var m := Combatant.create("spearman", rng, false)
	# (2026-12-22: orcs' and goblins' armor and grave clothes fit only their own, so one of them wears those.)
	var makers := {"orc": Combatant.create("orc_warrior", rng, true, "orc"), "goblin": Combatant.create("goblin_skirmisher", rng, true, "goblin"),
		"undead": Combatant.create("skeleton", rng, true, "skeleton")}
	var horse := Combatant.create("spearman", rng, false, "centaur")  # step 45a
	for id in ids:
		var who: Combatant = horse if GameData.is_centaur_gear(id) else m if GameData.fits_race(id, m.race_id) else makers[GameData.item(id)["faction"]]
		if GameData.item_slot(id) == "left_hand":
			who.equip("sword")  # shield only with a one-handed weapon
		who.equip(id)
		_check(who.gear(GameData.item_slot(id)) == id, "wears %s" % id)
		_check(PixelArt.unit_texture(who, GameData.TEAM_PLAYER) != null, "figure with %s" % id)
	var with_shield := PixelArt.unit_texture(m, GameData.TEAM_PLAYER).get_image()
	m.unequip("left_hand")
	var without := PixelArt.unit_texture(m, GameData.TEAM_PLAYER).get_image()
	_check(with_shield.get_data() != without.get_data(), "the shield shows on the figure")

	# Races: each one with its own drawing, with every class and helmet.
	var heights := {}
	var images := {}
	for race_id in GameData.RACES:
		for kit_id in ["swordsman", "spearman", "archer"]:
			for head in ["", "hood", "closed_helmet"]:
				var c := Combatant.create(kit_id, rng, false, race_id)
				c.set_gear("head", head)
				var tex := PixelArt.unit_texture(c, GameData.TEAM_ENEMY)
				_check(tex != null and tex.get_width() > 0, "figure of %s %s %s" % [race_id, kit_id, head])
		# The same spearman (a man, with the same gear) in each race: PixelLab layers or the code drawing.
		var plain := Combatant.create("spearman", rng, false, race_id)
		plain.hair_color = Color("5a3a22")
		plain.sex = "male"
		plain.set_gear("head", "")
		var img := PixelArt.unit_texture(plain, GameData.TEAM_PLAYER).get_image()
		heights[race_id] = img.get_used_rect().size.y
		images[race_id] = img
	_test_centaurs(rng)
	_check(int(heights["dwarf"]) < int(heights["human"]), "a dwarf is shorter than a human")
	for race_id in GameData.other_races():
		_check(images[race_id].get_data() != images["human"].get_data(), "%s does not look the same as a human" % race_id)
	var code_drawn := Combatant.create("spearman", rng, false, "human")
	code_drawn.sex = "nobody"  # (since the centaurs are painted, 2026-12-23, everybody has art: the code drawing is for a people to come)
	var drawn := PixelArt.unit_texture(code_drawn, 0)
	_check(PixelArt.pixel_scale(drawn) == PixelArt.SCALE, "the code drawing uses the normal scale")
	_check(PixelArt.unit_idle_strip(code_drawn, 0) == null, "a code-drawn figure does not breathe")
	_check(PixelArt.unit_animations(code_drawn, 0).is_empty(), "nor has it animations")

	# Paper-doll figures (PixelLab layers): every race and sex with art, every hair look, and the gear shows.
	var doll := Combatant.create("swordsman", rng, false, "human")
	doll.sex = "male"
	var man := PixelArt.unit_texture(doll, GameData.TEAM_PLAYER)
	_check(PixelArt.pixel_scale(man) == Paperdoll.SCALE, "a paper-doll figure has its own scale")
	# Step 10f: the PixelLab figures fight at a whole 2x (crisp pixels); on the map they keep their old size.
	_check(Paperdoll.SCALE == 2.0 and PixelArt.BEAST_SCALE == 2.0, "paper dolls and beasts are drawn at a whole 2x in battle")
	var token := MapToken.new()
	token.setup(man, Color.WHITE)
	_check(is_equal_approx(token._scale(), MapToken.PIXELLAB_SCALE), "a paper doll's map token keeps its size")
	token.setup(drawn, Color.WHITE)
	_check(is_equal_approx(token._scale(), MapToken.SCALE), "a code-drawn figure's token is half its battle size, as before")
	token.free()
	_check(PixelArt.unit_texture(doll, GameData.TEAM_ENEMY) == man, "the enemy's figure is the same picture (the battle mirrors it)")
	var looks := {}
	for set_id in Paperdoll._sets():
		var info: Dictionary = Paperdoll._sets()[set_id]
		for look in info["hair"].size():
			var c := Combatant.new()
			c.kit_id = "swordsman"
			c.race_id = set_id.get_slice("_", 0)
			c.sex = "female" if set_id.ends_with("_female") else "male"
			c.set_gear("right_hand", "sword")
			c.hair_look = look
			_check(Paperdoll.set_for(c) == set_id, "%s is drawn from its own layers" % set_id)
			var img := PixelArt.unit_texture(c, GameData.TEAM_PLAYER).get_image()
			_check(img.get_height() > 30 and img.get_width() > 20, "%s look %d draws" % [set_id, look])
			looks[img.get_data()] = true
	var total_looks := 0
	for set_id in Paperdoll._sets():
		total_looks += Paperdoll._sets()[set_id]["hair"].size()
	_check(looks.size() == total_looks, "every look of every set is a different figure (%d of %d)" % [looks.size(), total_looks])
	doll.sex = "female"
	_check(PixelArt.unit_texture(doll, GameData.TEAM_PLAYER).get_image().get_data() != man.get_image().get_data(), "a woman does not look like a man")
	doll.sex = "male"
	var dressed := {}
	for body in ["", "gambeson", "leather_armor", "chainmail", "plate_armor"]:
		doll.set_gear("chest", body)
		dressed[PixelArt.unit_texture(doll, GameData.TEAM_PLAYER).get_image().get_data()] = true
	_check(dressed.size() == 5, "each body armour shows on the figure")
	var heads := {}
	for head in ["", "hood", "helmet", "closed_helmet"]:
		doll.set_gear("head", head)
		heads[PixelArt.unit_texture(doll, GameData.TEAM_PLAYER).get_image().get_data()] = true
	_check(heads.size() == 4, "each helmet shows on the figure")
	var still := PixelArt.unit_texture(doll, GameData.TEAM_PLAYER)
	var strip := PixelArt.unit_idle_strip(doll, GameData.TEAM_PLAYER)
	_check(strip != null and strip.get_height() == still.get_height() and strip.get_width() == still.get_width() * Paperdoll.BREATH.size(),
		"paper-doll breathing: frames the size of the standing figure")
	_check(PixelArt.pixel_scale(strip) == PixelArt.pixel_scale(still), "the breathing has the figure's scale")
	for id in GameData.WEAPONS:
		var art := str(GameData.WEAPONS[id].get("art", ""))
		if not GameData.is_natural(id):
			_check(art != "" and ResourceLoader.exists(Paperdoll.WEAPON_DIR + art + ".png"), "%s has a picture to hold" % id)

	# In battle, the dwarf swordsman breathes: the frame changes over time and the portrait stays still.
	var breather := BattleUnit.new()
	breather.setup(Combatant.create("swordsman", rng, false, "dwarf"), GameData.TEAM_PLAYER, Vector2i.ZERO, Vector2.ZERO)
	var first_frame := breather.sprite.frame
	breather._process(0.4)
	_check(breather.sprite.hframes > 1 and breather.sprite.frame != first_frame, "the dwarf swordsman breathes in battle")
	# The idle's frames are cropped around all its animations, so they may be wider than the portrait.
	_check(breather.portrait.get_width() <= breather.sprite.texture.get_width() / breather.sprite.hframes, "the portrait is a single frame")
	breather.free()

	# Animated figures (step 10c): the human man's set has idle, walk and hit baked (tools/import_animations.gd);
	# every item layer is fitted to every frame, and the weapon goes to the hand on each frame.
	var baked := Paperdoll.animations_of("human_male")
	_check(baked.has("idle") and baked.has("walk") and baked.has("hit"), "the human man has idle, walk and hit animations")
	var set_dir := Paperdoll.DIR + "human_male/"
	for file in DirAccess.get_files_at(set_dir):
		if file.ends_with(".png"):
			for anim_name in baked:
				if bool(baked[anim_name].get("gemini", false)):
					continue  # step 25: an action clip has only the layers painted for it so far
				_check(ResourceLoader.exists("%sanim/%s/%s" % [set_dir, anim_name, file]), "%s has a %s strip" % [file, anim_name])
	var walker := Combatant.create("swordsman", rng, false, "human")
	walker.sex = "male"
	walker.set_gear("head", "hood")
	var walker_still := PixelArt.unit_texture(walker, GameData.TEAM_PLAYER)
	_check(not Paperdoll._cache.has("anim|human_male|%d|%s" % [walker.hair_look, walker.gear_key()]),
		"a portrait does not build the animations (only a battle does)")
	var walker_anims := PixelArt.unit_animations(walker, GameData.TEAM_PLAYER)
	for anim_name in ["idle", "walk", "hit"]:
		var a: Dictionary = walker_anims.get(anim_name, {})
		var n := int(baked.get(anim_name, {}).get("frames", 0))
		_check(not a.is_empty() and int(a["frames"]) == n and n > 1 and baked[anim_name]["hands"].size() == n,
			"%s: %d frames, each with its hands" % [anim_name, n])
		if a.is_empty():
			continue
		var tex: Texture2D = a["texture"]
		var idle_tex: Texture2D = walker_anims["idle"]["texture"]
		var frame_w := idle_tex.get_width() / int(walker_anims["idle"]["frames"])
		_check(tex.get_width() == frame_w * n and tex.get_height() == idle_tex.get_height()
			and frame_w >= walker_still.get_width() and tex.get_height() >= walker_still.get_height(),
			"%s: frames the size of the other animations', the standing figure fits in them" % anim_name)
		_check(PixelArt.pixel_scale(tex) == PixelArt.pixel_scale(walker_still), "%s has the figure's scale" % anim_name)
	if walker_anims.has("walk"):
		var w := walker_still.get_width()
		var walk_img: Image = walker_anims["walk"]["texture"].get_image()
		_check(walk_img.get_region(Rect2i(0, 0, w, walk_img.get_height())).get_data()
			!= walk_img.get_region(Rect2i(w * 4, 0, w, walk_img.get_height())).get_data(), "the walk moves")
	walker.set_gear("head", "")
	var bare_headed: Dictionary = PixelArt.unit_animations(walker, GameData.TEAM_PLAYER)
	_check(not bare_headed.is_empty() and bare_headed["idle"]["texture"].get_image().get_data()
		!= walker_anims["idle"]["texture"].get_image().get_data(), "the gear shows on the animation's frames")
	# Step 10d: every set is animated, each layer of it on every frame.
	for set_id in Paperdoll._sets():
		var set_anims := Paperdoll.animations_of(set_id)
		_check(set_anims.has("idle") and set_anims.has("walk") and set_anims.has("hit"), "%s has idle, walk and hit" % set_id)
		for file in DirAccess.get_files_at(Paperdoll.DIR + set_id):
			if file.ends_with(".png"):
				for anim_name in set_anims:
					if bool(set_anims[anim_name].get("gemini", false)):
						continue
					_check(ResourceLoader.exists("%s%s/anim/%s/%s" % [Paperdoll.DIR, set_id, anim_name, file]),
						"%s: %s has a %s strip" % [set_id, file, anim_name])
	var woman := Combatant.create("swordsman", rng, false, "orc")
	woman.sex = "female"
	_check(PixelArt.unit_animations(woman, GameData.TEAM_PLAYER).has("walk"), "an orc woman walks too")
	# Step 25: the people's own attack and death (Gemini's sheets, tools/import_figure_actions.gd), for whoever is drawn whole.
	_check(Paperdoll.attack_clip(_armed("sword")) == "attack_slash" and Paperdoll.attack_clip(_armed("dagger")) == "attack_thrust"
		and Paperdoll.attack_clip(_armed("greatsword")) == "attack_heavy"
		and Paperdoll.attack_clip(_armed("bow")) == "attack_shoot" and Paperdoll.attack_clip(_armed("")) == "attack_slash",
		"each weapon family has its blow: slash, thrust, two-handed swing, shot (bare fists slash)")
	# 2026-12-17: spears thrust from sheet C, two-handed ones with both hands, one-handed ones overhand over the shield, and
	# fall back on sheet A's thrust where a set has no sheet C.
	_check(Paperdoll.attack_clips(_armed("spear")) == ["spear_thrust", "attack_thrust_over", "attack_thrust"]
		and Paperdoll.attack_clips(_armed("war_spear")) == ["spear_thrust_two", "attack_thrust_two", "attack_thrust"]
		and Paperdoll.attack_clips(_armed("sword")) == ["sword_slash", "attack_slash"],
		"a one-handed spear thrusts overhand, a two-handed one with both hands, else sheet A's thrust (each after its 12-frame clip)")
	# 2026-12-17 (figures_12frame_plan.md): each way of fighting has its own 12-frame clip, tried first.
	var twelve := {"sword": "sword_slash", "greatsword": "greatsword_slash", "rusted_greatsword": "greatsword_slash",
		"axe": "axe_chop", "cleaver": "axe_chop", "war_axe": "greataxe_strike", "orc_great_cleaver": "greataxe_strike",
		"club": "mace_bash", "flail": "flail_bash", "orc_maul": "maul_bash", "dagger": "dagger_stab",
		"goblin_sickle": "sickle_stab", "goblin_hookblade": "sickle_stab", "spear": "spear_thrust",
		"war_spear": "spear_thrust_two", "goblin_crows_beak": "pole_hook", "goblin_gutting_glaive": "pole_cut",
		"bow": "bow_shoot", "crossbow": "crossbow_shoot", "javelin": "throw_over", "throwing_axe": "throw_over",
		"goblin_darts": "throw_flick", "goblin_throwing_knives": "throw_flick", "": "punch"}
	var wrong := []
	for weapon in twelve:
		if Paperdoll.twelve_clip(_armed(weapon)) != twelve[weapon]:
			wrong.append("%s: %s" % [weapon, Paperdoll.twelve_clip(_armed(weapon))])
	_check(wrong.is_empty(), "each weapon plays its way of fighting's 12-frame clip %s" % str(wrong))
	var sheets_12: Dictionary = load("res://tools/import_figure_actions.gd").get_script_constant_map()["SHEETS_12"]
	var baked_clips := []
	for folder in sheets_12:
		baked_clips.append_array(sheets_12[folder])
	var unbaked := []
	for weapon in GameData.WEAPONS:
		if str(GameData.WEAPONS[weapon].get("family", "")) == "natural" and weapon != "no_weapon":
			continue
		if not baked_clips.has(Paperdoll.twelve_clip(_armed("" if weapon == "no_weapon" else weapon))):
			unbaked.append(weapon)
	_check(unbaked.is_empty() and sheets_12.size() == 36 and baked_clips.has("die"),
		"every weapon's 12-frame clip has a sheet to be painted on (36 sheets, the death too, the maul's break their nerve 2026-12-19) %s" % str(unbaked))
	# The big weapons' sheets hold one clip each, in tall cells (2026-12-18), their folder named for it.
	var one_clip := []
	for folder in sheets_12:
		if (sheets_12[folder] as Array).size() == 1:
			one_clip.append(folder)
			if sheets_12[folder][0] != folder:
				one_clip.append("(misnamed)")
	_check(one_clip.size() == 18 and one_clip.has("greatsword_slash") and one_clip.has("maul_bash") and one_clip.has("maul_nerve") and one_clip.has("pole_hook")
		and not one_clip.has("(misnamed)"), "the greatswords, great axes, mauls, spears and polearms paint one move a sheet %s" % str(one_clip))
	# A clip painted with room above (its "above") is stacked that much higher, into the frame's margin.
	var frame := Image.create(10 + Paperdoll.MARGIN * 2, 10 + Paperdoll.MARGIN * 2, false, Image.FORMAT_RGBA8)
	var dot := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	dot.set_pixel(0, 0, Color.WHITE)
	Paperdoll._stack(frame, dot, 32)
	_check(frame.get_used_rect().position == Vector2i(Paperdoll.MARGIN, Paperdoll.MARGIN - 32),
		"a big weapon's clip is drawn up into the frame's margin, the figure where it always is")
	var wide := Image.create(10 + Paperdoll.MARGIN * 2, 10 + Paperdoll.MARGIN * 2, false, Image.FORMAT_RGBA8)
	Paperdoll._stack(wide, dot, 32, 32)
	_check(wide.get_used_rect().position == Vector2i(Paperdoll.MARGIN - 32, Paperdoll.MARGIN - 32),
		"and out into its side margins, for a blade held level at full reach")
	_check(load("res://tools/import_figure_actions.gd").get_script_constant_map()["SIDE_12"] <= Paperdoll.MARGIN
		and load("res://tools/import_figure_actions.gd").get_script_constant_map()["ABOVE_12"] <= Paperdoll.MARGIN
		and load("res://tools/import_figure_actions.gd").get_script_constant_map()["ABOVE_12_BY_CLIP"].values().max() <= Paperdoll.MARGIN,
		"the room a big weapon's clip keeps fits in the frame's margin")
	# Step 25d: a one-clip bare sheet laid into doubled cells (tools/make_tall_sheet.gd), and cut at twice the width.
	var painted := Image.create(12, 4, false, Image.FORMAT_RGBA8)
	painted.fill(Color.WHITE)
	painted.set_pixel(0, 0, Color.BLACK)  # frame 1's corner
	painted.set_pixel(11, 3, Color.RED)  # frame 12's corner
	var spread: Image = load("res://tools/make_tall_sheet.gd").spread(painted, "LCCCCCCCCCCR")
	_check(spread != null and spread.get_size() == Vector2i(24, 8) and spread.get_pixel(0, 2) == Color.BLACK
		and spread.get_pixel(23, 7) == Color.RED,
		"a big weapon's bare sheet doubles round its figures: each at the bottom of its cell, to the side it is told")
	_check(load("res://tools/make_tall_sheet.gd").spread(painted, "LCCCCCCCCCCX") == null, "only L, C or R places a frame")
	var bake: GDScript = load("res://tools/import_figure_actions.gd")
	# A flail's ball flung past its cell's right edge (2026-12-18): followed into the frame it belongs to, taken out of
	# the next one, which keeps its own things.
	var flung := Image.create(12, 4, false, Image.FORMAT_RGBA8)
	for x in range(3, 8):
		flung.set_pixel(x, 1, Color.WHITE)  # frame 1's chain, out past x = 6 into frame 2's cell
	flung.set_pixel(10, 3, Color.RED)  # frame 2's own thing, not joined to it
	var beyond: Array = bake.reaches(flung, Vector2i(6, 4), 2, 1)
	_check((beyond[0] as Image).get_pixel(0, 1).a > 0.5 and (beyond[0] as Image).get_pixel(1, 1).a > 0.5
		and flung.get_pixel(6, 1).a == 0.0 and flung.get_pixel(10, 3) == Color.RED and flung.get_pixel(5, 1).a > 0.5,
		"a weapon flung past its frame's right edge is followed into its frame, the next frame's own things kept")
	_check(bake.work_width(true) == 2 * bake.work_width(false),
		"a one-clip sheet is cut twice as wide, its figure the size the cutting was tuned on")
	_check(Paperdoll.DEATH_CLIPS == ["die", "death"], "the death tries the 12-frame fall first")
	# 2026-12-19: the elf woman's maul sheets are baked; every two-handed mace swings their painted maul (CLIP_WEAPON).
	var elf_woman := Combatant.create("swordsman", RandomNumberGenerator.new(), false, "elf")
	elf_woman.sex = "female"
	elf_woman.hair_look = 0
	elf_woman.set_gear("left_hand", "")
	for slot in ["chest", "legs", "feet", "head", "hands"]:
		elf_woman.set_gear(slot, "")
	elf_woman.set_gear("chest", "gambeson")
	elf_woman.set_gear("legs", "wool_trousers")
	elf_woman.set_gear("feet", "leather_boots")
	var elf_anims := Paperdoll.animations_of("elf_female")
	_check(int(elf_anims.get("maul_bash", {}).get("frames", 0)) == 12 and int(elf_anims.get("maul_daze", {}).get("frames", 0)) == 12,
		"the elf woman has the maul's two clips, twelve frames each")
	for id in ["war_maul", "mallet", "knights_maul", "orc_maul"]:
		elf_woman.set_gear("right_hand", id)
		var clip_frames := Paperdoll._action_frames(elf_woman, "elf_female", Paperdoll._sets()["elf_female"], "maul_bash", 12)
		_check(Paperdoll.twelve_clip(elf_woman) == "maul_bash" and clip_frames.size() == 12,
			"an elf woman with a %s swings the painted maul in its twelve frames" % id)
	# 2026-12-21: the maul sheets 9a-9c are baked with every two-handed mace's own layer (its "picture"), and 9c's rising
	# blow (maul_nerve) too: each maul swings its own picture, no longer the war maul's.
	_check(int(elf_anims.get("maul_nerve", {}).get("frames", 0)) == 12, "the elf woman has the maul's rising blow, twelve frames")
	elf_woman.set_gear("right_hand", "war_maul")
	var plain: Dictionary = {}
	for clip in ["maul_bash", "maul_daze", "maul_nerve"]:
		var frames := Paperdoll._action_frames(elf_woman, "elf_female", Paperdoll._sets()["elf_female"], clip, 12)
		plain[clip] = (frames[6] as Image).get_data() if frames.size() == 12 else PackedByteArray()
	for id in ["mallet", "great_hammer", "knights_maul", "anvil_song", "orc_maul", "orc_iron_maul", "orc_rams_head_maul", "orc_gatebreaker"]:
		elf_woman.set_gear("right_hand", id)
		var own := "weapon-" + str(GameData.WEAPONS[id]["picture"])
		for clip in ["maul_bash", "maul_daze", "maul_nerve"]:
			var frames := Paperdoll._action_frames(elf_woman, "elf_female", Paperdoll._sets()["elf_female"], clip, 12)
			_check(ResourceLoader.exists("res://assets/units/paperdoll/elf_female/anim/%s/%s.png" % [clip, own]) and frames.size() == 12
				and (frames[6] as Image).get_data() != plain[clip], "an elf woman's %s swings its own picture in %s" % [id, clip])
	# Step 25e (2026-12-24): each special move plays its own painted clip, landing on its own frame; the plain blow without one.
	var move_sheets := []
	for kind in Paperdoll.SPECIAL_MOVES:
		_check(baked_clips.has(kind), "%s is a weapon's plain clip" % kind)
		for id in Paperdoll.SPECIAL_MOVES[kind]:
			_check(GameData.ACTIONS.has(id), "%s is an action" % id)
			move_sheets.append(Paperdoll.SPECIAL_MOVES[kind][id])
	move_sheets.append_array(Paperdoll.SPECIAL_GUARDS.values())
	_check(move_sheets.all(func(clip): return baked_clips.has(clip)), "every special move has a sheet to be painted on")
	var own_moves := {"war_maul": {"daze": 8, "break_their_nerve": 7}, "greatsword": {"overhead_cut": 9}, "war_axe": {"roundhouse": 5},
		"axe": {"hook_shield": 10}, "club": {"daze": 8}, "flail": {"daze": 8}, "dagger": {"find_the_gap": 8, "last_kindness": 9}, "bow": {"rain_of_arrows": 8}, "goblin_bow": {"rain_of_arrows": 8}}
	for weapon in own_moves:
		elf_woman.set_gear("right_hand", weapon)
		var moves_of := PixelArt.unit_animations(elf_woman, GameData.TEAM_PLAYER)
		for id in own_moves[weapon]:
			var move: Dictionary = moves_of.get(id, {})
			_check(int(move.get("frames", 0)) == 12 and int(move.get("strike", 0)) == own_moves[weapon][id] and move.get("texture") != moves_of["attack"]["texture"],
				"an elf woman's %s: %s has its own twelve frames and lands on frame %d" % [weapon, id, own_moves[weapon][id]])
	elf_woman.set_gear("right_hand", "bow")
	var shot: Dictionary = PixelArt.unit_animations(elf_woman, GameData.TEAM_PLAYER)["attack"]
	_check(int(shot["frames"]) == 12 and int(shot.get("strike", 0)) == 8, "she draws her bow in twelve frames, and the arrow leaves on the eighth")
	elf_woman.set_gear("right_hand", "sword")
	var fencer := PixelArt.unit_animations(elf_woman, GameData.TEAM_PLAYER)
	_check(int(fencer.get("guard", {}).get("frames", 0)) == 12 and int(fencer.get("guard", {}).get("hold", 0)) == 4,
		"her parry is painted: a guard whose last four frames are held")
	_check(not fencer.has("false_blow"), "a move not painted yet has no clip (the plain blow plays)")
	_check(not PixelArt.unit_animations(_armed("greatsword"), GameData.TEAM_PLAYER).has("overhead_cut"), "nor has a man, until his are painted")
	# 2026-12-21: the cutters of sheets painted on white (tools/sheet_white.gd): the white round a figure goes, its colours
	# stay, and the pale fringe a shrink leaves at its edge is cleared while a pale coloured pixel is kept.
	var white_tool := preload("res://tools/sheet_white.gd")
	var on_white := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	on_white.fill(Color.WHITE)
	on_white.fill_rect(Rect2i(4, 4, 4, 4), Color(0.4, 0.6, 0.2))
	white_tool.clear(on_white)
	_check(on_white.get_pixel(0, 0).a == 0.0 and on_white.get_pixel(5, 5).a == 1.0 and on_white.get_used_rect() == Rect2i(4, 4, 4, 4),
		"the white round a on_white figure is cleared, the figure kept")
	on_white.set_pixel(3, 5, Color(0.8, 0.8, 0.8))
	on_white.set_pixel(3, 6, Color(0.95, 0.85, 0.5))
	white_tool.clear_fringe(on_white)
	_check(on_white.get_pixel(3, 5).a == 0.0 and on_white.get_pixel(3, 6).a == 1.0 and on_white.get_pixel(4, 4).a == 1.0,
		"a pale grey fringe at a figure's edge is cleared, a pale coloured pixel and the figure kept")
	# 2026-12-20, the Gemini figures pilot: the elf woman's chainmail and iron helmet, painted over her still mannequin and
	# cut by tools/cut_still_layer.gd, are her own layers, fitted to her idle, walk and hit; her painted blows, which have
	# no frames of them yet, keep the recoloured stand-ins instead of falling back to the lunge.
	_check(Paperdoll.set_layers("elf_female", "", "chest", "chainmail") == [["top-chainmail", ""]],
		"the elf woman wears her own painted chainmail")
	for id in ["helmet", "kettle_hat", "sallet", "barbute"]:
		var own_head: String = "head-" + str(id).replace("_", "-")
		var want: String = own_head if ResourceLoader.exists("res://assets/units/paperdoll/elf_female/%s.png" % own_head) else "head-helmet"
		_check(Paperdoll.set_layers("elf_female", "", "head", id) == [[want, ""]],
			"the elf woman's %s is its own painted layer, or else her painted iron helmet (the look's)" % id)
	for layer in ["top-chainmail", "head-helmet"]:
		for anim in ["idle", "walk", "hit"]:
			var fitted := Paperdoll._layer("elf_female", "anim/%s/%s" % [anim, layer], "")
			var frames := int(elf_anims[anim]["frames"])
			_check(fitted != null and fitted.get_width() == frames * 76 and fitted.get_used_rect().size.x > 0,
				"%s is fitted to the elf woman's %s, %d frames" % [layer, anim, frames])
	_check(Paperdoll.set_layers("elf_female", "", "chest", "chainmail", "maul_bash") == [["top-gambeson", "mail"]]
		and Paperdoll.set_layers("elf_female", "", "head", "helmet", "maul_bash") == [["head-hood", "mail"]],
		"a painted clip with no frames of the new layers keeps the stand-ins")
	elf_woman.set_gear("chest", "chainmail")
	elf_woman.set_gear("head", "helmet")
	_check(Paperdoll._action_frames(elf_woman, "elf_female", Paperdoll._sets()["elf_female"], "maul_bash", 12).size() == 12,
		"an elf woman in the painted chainmail and helmet still swings the painted maul")
	elf_woman.set_gear("chest", "gambeson")
	elf_woman.set_gear("head", "")
	# Step 33f-2 (2026-12-20): the gear's layers painted in Gemini, seven peoples a picture (tools/gear_layers.gd). A helmet
	# looks for its own layer before its look's; the sheets hold every people apart; every piece still without art has its
	# description, so the prompts cover it.
	_check(not ResourceLoader.exists("res://assets/units/paperdoll/elf_female/head-the-bellmans-kettle.png")
		and Paperdoll.set_layers("elf_female", "", "head", "the_bellmans_kettle") == [["head-helmet", ""]]
		and Paperdoll.missing_layers().get("the_bellmans_kettle", {}).has("elf_female")
		or ResourceLoader.exists("res://assets/units/paperdoll/elf_female/head-the-bellmans-kettle.png"),
		"a helmet with no layer of its own wears its look's, and still counts as missing its own")
	var gear := load("res://tools/gear_layers.gd")
	_check(gear.layer_name("sallet") == "head-sallet" and gear.layer_name("mail_chausses") == "bottoms-mail-chausses",
		"a piece's layer is named as the paper doll looks for it, a helmet by its own id")
	var sheet_size: Vector2i = gear.get_script_constant_map()["SHEET"]
	_check(sheet_size.x * 9 == sheet_size.y * 16 or abs(float(sheet_size.x) / sheet_size.y - 16.0 / 9.0) < 0.01,
		"the gear sheets are 16:9, as Gemini paints them")
	for sheet in ["men", "men_dead", "women", "free_men_dead", "free_women"]:
		var places: Dictionary = gear.layout(sheet)
		var boxes: Array = []
		var inside := true
		for set_id in places:
			var body := (Paperdoll._layer(set_id, "bare", "") as Image).get_used_rect()
			var box := Rect2i(body.position + Vector2i(places[set_id]), body.size)
			inside = inside and Rect2i(Vector2i.ZERO, sheet_size).encloses(box)
			for other in boxes:
				inside = inside and not (other as Rect2i).grow(2).intersects(box)
			boxes.append(box)
		_check(inside, "the %s sheet holds every people inside it, apart from each other" % sheet)
	_check(gear.sheets_for(["dwarf_male", "elf_female"]) == ["men", "women"] and gear.sheets_for(["skeleton", "orc_female"]) == ["men_dead", "women"],
		"a piece is painted on the men's sheet (with the dead when they wear it) and the women's")
	# The owner, 2026-12-22: orcs' and goblins' armor is cut for them alone, the undead's fits the free peoples too.
	_check(gear.sheets_for(["skeleton", "elf_male", "elf_female"], "legion_helm") == ["free_men_dead", "free_women"]
		and gear.sheets_for(["elf_male", "elf_female"], "barrow_plate") == ["men", "free_women"],
		"the undead's armor is painted on sheets without the orcs and goblins, who never wear it")
	_check(gear.wearers("orc_pot_plates", {"orc_pot_plates": {"orc_male": ""}}, {"orc_pot_plates": ["human_male", "orc_female"]}) == ["orc_male", "orc_female"],
		"an orc's piece is cut for orcs alone, whoever it was cut for before")
	var lacks := Paperdoll.missing_layers()
	var never: Array = []
	for id in lacks:
		for set_id in lacks[id]:
			if not GameData.fits_race(id, Paperdoll._race_of(set_id)):
				never.append("%s on %s" % [id, set_id])
	_check(never.is_empty(), "no art is asked for on somebody who never wears it (%s)" % [never])
	# Orcs, goblins and the dead show their own people's pieces, not one look for all (2026-12-22), but for the pieces that are that look.
	_check(Paperdoll.set_layers("orc_male", "orc", "head", "orc_bone_cap") == [["head-orc-bone-cap", ""]]
		and Paperdoll.set_layers("orc_female", "orc", "chest", "orc_hide_jerkin") == [["top-orc-hide-jerkin", ""]]
		and Paperdoll.set_layers("goblin_male", "goblin", "chest", "goblin_scrap_shirt") == [["top-goblin-scrap-shirt", ""]]
		and Paperdoll.set_layers("goblin_male", "goblin", "head", "goblin_red_cap") == [["head-goblin-red-cap", ""]]
		and Paperdoll.set_layers("goblin_female", "goblin", "chest", "goblin_patched_jerkin") == [["top-goblin-patched-jerkin", ""]],
		"an orc in a bone cap and a goblin in a ring shirt wear those pieces")
	var mixed: Dictionary = gear.get_script_constant_map()["MIXED"]
	for sheet in mixed:
		var who: Array = mixed[sheet]["figures"].map(func(f): return f[0])
		var at: Array = gear.places_of(who, int(mixed[sheet]["cols"]))
		_check(at.size() == who.size() and mixed[sheet]["figures"].all(func(f): return GameData.fits_race(f[1], Paperdoll._race_of(f[0]))),
			"the %s sheet has a place for every figure, each in a piece they can wear" % sheet)
	for set_id in ["skeleton", "draugr_male"]:
		_check(Paperdoll.has_own_layer(set_id, "barrow_plate") != lacks.get("barrow_plate", {}).has(set_id),
			"the %s's barrow plate is asked for until it is painted on them" % set_id)
	var described: Dictionary = gear.pieces()
	var undescribed: Array = []
	for id in lacks:
		if lacks[id].keys().all(func(s): return str(s).begins_with("centaur_")):
			continue  # theirs are asked for in a file of their own (art_source/gemini/centaur_gear_prompts.md)
		if not described.has(id):
			undescribed.append(id)
	_check(undescribed.is_empty(), "every piece still without art has its description for the Gemini prompts (%s)" % [undescribed])
	var sheet_c: Array = (load("res://tools/import_figure_actions.gd").get_script_constant_map()["SHEETS"] as Dictionary)["c"]
	_check(sheet_c.has("attack_thrust_two") and sheet_c.has("attack_thrust_over") and sheet_c.size() == 5,
		"sheet C's rows hold both spear thrusts")
	var dwarf_anims := Paperdoll.animations_of("dwarf_female")
	_check(int(dwarf_anims.get("attack_thrust_two", {}).get("frames", 0)) == 6 and int(dwarf_anims.get("attack_thrust_over", {}).get("frames", 0)) == 6,
		"the dwarf woman has sheet C's thrusts, six frames each (the overhand one shows its hit twice)")
	var dwarf_woman := func(weapon: String, left := "") -> Combatant:
		var c := Combatant.create("swordsman", RandomNumberGenerator.new(), false, "dwarf")
		c.sex = "female"
		c.hair_look = 0
		c.set_gear("chest", "gambeson")
		c.set_gear("legs", "wool_trousers")
		c.set_gear("feet", "leather_boots")
		c.set_gear("head", "")
		c.set_gear("right_hand", weapon)
		c.set_gear("left_hand", left)
		return c
	_check(int(PixelArt.unit_animations(dwarf_woman.call("spear", "wooden_shield"), GameData.TEAM_PLAYER).get("attack", {}).get("frames", 0)) == 6
		and int(PixelArt.unit_animations(dwarf_woman.call("war_spear"), GameData.TEAM_PLAYER).get("attack", {}).get("frames", 0)) == 6,
		"a dwarf woman thrusts her spears from sheet C, with a shield or two-handed")
	# Step 27: sheet B's clips, by the gear: the two-handed guard for two-handed weapons; the importer's sheets name them.
	var guard_of := func(c: Combatant) -> String:
		return str(Paperdoll.action_clips(c).filter(func(p): return p[0] == "guard")[0][1])
	_check(guard_of.call(_armed("sword")) == "guard_one" and guard_of.call(_armed("")) == "guard_one"
		and guard_of.call(_armed("greatsword")) == "guard_two" and guard_of.call(_armed("war_spear")) == "guard_two",
		"one guard for one hand, another for two")
	var importer: Dictionary = load("res://tools/import_figure_actions.gd").get_script_constant_map()
	var sheet_b: Array = importer["SHEETS"]["b"]
	var named := Paperdoll.action_clips(_armed("sword")).map(func(p): return p[1]) + ["guard_two"]
	_check(sheet_b.size() == 5 and sheet_b.all(func(clip): return named.has(clip) and importer["CLIP_TIME"].has(clip)),
		"sheet B's five rows are clips the figures play, each with its pace")
	_check(importer["HOLD"].keys().all(func(clip): return ["guard_one", "guard_two", "brace"].has(clip)) and importer["HOLD"].size() == 3,
		"the guards and the brace hold their last frames")
	if not Paperdoll.animations_of("human_male").has("guard_one"):  # until 27b paints it
		_check(not PixelArt.unit_animations(_armed("sword", "wooden_shield"), GameData.TEAM_PLAYER).has("guard"),
			"no sheet B yet: no guard clip, the figure stands as before")
	var baked_actions := Paperdoll.animations_of("human_male")
	_check(baked_actions.has("attack_slash") and bool(baked_actions["attack_slash"].get("gemini", false)) and baked_actions.has("death"),
		"the human man has Gemini's action clips")
	# The owner, 2026-12-16: the sets painted from the man's poses leave out the thrust's frame 5 (the fist across the
	# chest, onto the shield) and the two-handed swing's frames 3 and 6 (the weapon back to the upper left, then flat).
	# 2026-12-17: the human man's swing keeps his frame 3 too, played before frame 2 (the lower wind-up first): 5 frames.
	for set_id in ["human_male", "human_female", "dwarf_male"]:
		var set_anims := Paperdoll.animations_of(set_id)
		_check(int(set_anims.get("attack_thrust", {}).get("frames", 0)) == 5 and int(set_anims.get("attack_heavy", {}).get("frames", 0)) == (5 if set_id == "human_male" else 4)
			and int(set_anims.get("attack_slash", {}).get("frames", 0)) == 6,
			"%s: the thrust keeps 5 frames, the two-handed swing 4, the slash all 6" % set_id)
	var greatswordsman := PixelArt.unit_animations(_armed("greatsword"), GameData.TEAM_PLAYER)
	_check(int(greatswordsman.get("attack", {}).get("frames", 0)) == 5, "a man with a greatsword swings in 5 frames (the lower wind-up, then the higher)")
	var heavy_order: Array = load("res://tools/import_figure_actions.gd").get_script_constant_map()["KEEP_FRAMES_BY_SET"]["human_male"]["attack_heavy"]
	_check(heavy_order == [0, 2, 1, 3, 4], "the man's swing plays his frame 3 before his frame 2")
	var spearman := PixelArt.unit_animations(_armed("spear", "wooden_shield"), GameData.TEAM_PLAYER)
	_check(int(spearman.get("attack", {}).get("frames", 0)) == 5, "a man with a spear and a shield thrusts in 5 frames")
	var soldier := _armed("sword", "wooden_shield")
	var soldier_anims := PixelArt.unit_animations(soldier, GameData.TEAM_PLAYER)
	_check(soldier_anims.has("attack") and int(soldier_anims["attack"]["frames"]) == 6 and soldier_anims.has("death")
		and int(soldier_anims["death"]["frames"]) == 6, "a man in gambeson and helmet, sword and shield, slashes and dies with his own frames")
	if soldier_anims.has("attack"):
		var idle_h: int = soldier_anims["idle"]["texture"].get_height()
		var frame_w: int = soldier_anims["idle"]["texture"].get_width() / int(soldier_anims["idle"]["frames"])
		_check(soldier_anims["attack"]["texture"].get_height() == idle_h and soldier_anims["attack"]["texture"].get_width() == frame_w * 6,
			"... his attack's frames the size of his idle's (one crop for all)")
	for weapon in ["spear", "greatsword", "bow"]:
		_check(PixelArt.unit_animations(_armed(weapon), GameData.TEAM_PLAYER).has("attack"), "... and with a %s" % weapon)
	# Step 25b: all of the human man's worn things and hair looks, and most weapons.
	for look in 8:
		var haired := _armed("sword")
		haired.hair_look = look
		_check(PixelArt.unit_animations(haired, GameData.TEAM_PLAYER).has("attack"), "... with hair look %d" % look)
	for kit in [["chest", "chainmail"], ["chest", "leather_armor"], ["chest", "plate_armor"], ["legs", "leather_leggings"],
			["legs", "mail_chausses"], ["feet", "hobnailed_boots"], ["head", "closed_helmet"], ["head", "hood"]]:
		var worn_kit := _armed("sword")
		worn_kit.set_gear(kit[0], kit[1])
		var dressed_anims := PixelArt.unit_animations(worn_kit, GameData.TEAM_PLAYER)
		_check(dressed_anims.has("attack") and dressed_anims.has("death"), "... in %s" % kit[1])
	for weapon in ["axe", "war_axe", "dagger", "club", "cleaver", "hammer", "flail", "crossbow", "morning_star", "orc_cleaver",
			"orc_axe", "spiked_club", "orc_great_cleaver", "goblin_shiv", "goblin_spear"]:
		_check(PixelArt.unit_animations(_armed(weapon), GameData.TEAM_PLAYER).has("attack"), "... with a %s" % weapon)
	# The rest of 25b (2026-12-15): the goblins' and the undead's last weapons and the four other shields.
	for weapon in ["goblin_sickle", "goblin_bow", "rusted_sword", "old_spear", "bearded_axe", "woodcutter_axe"]:
		_check(PixelArt.unit_animations(_armed(weapon), GameData.TEAM_PLAYER).has("attack"), "... with a %s" % weapon)
	for shield in ["buckler", "reinforced_shield", "heater_shield", "tower_shield"]:
		_check(PixelArt.unit_animations(_armed("sword", shield), GameData.TEAM_PLAYER).has("attack"), "... with a %s" % shield)
	# Step 25c: the human woman, painted as the man was: every worn thing, hair look, weapon and shield.
	for look in 8:
		var haired_woman := _armed("sword")
		haired_woman.sex = "female"
		haired_woman.hair_look = look
		var woman_anims := PixelArt.unit_animations(haired_woman, GameData.TEAM_PLAYER)
		_check(woman_anims.has("attack") and woman_anims.has("death"), "a woman with hair look %d slashes and dies with her own frames" % look)
	for kit in [["chest", "chainmail"], ["chest", "leather_armor"], ["chest", "plate_armor"], ["legs", "leather_leggings"],
			["legs", "mail_chausses"], ["feet", "hobnailed_boots"], ["head", "closed_helmet"], ["head", "hood"]]:
		var dressed_woman := _armed("sword")
		dressed_woman.sex = "female"
		dressed_woman.set_gear(kit[0], kit[1])
		_check(PixelArt.unit_animations(dressed_woman, GameData.TEAM_PLAYER).has("attack"), "... a woman in %s" % kit[1])
	for shield in ["wooden_shield", "buckler", "reinforced_shield", "heater_shield", "tower_shield"]:
		var shielded_woman := _armed("sword", shield)
		shielded_woman.sex = "female"
		_check(PixelArt.unit_animations(shielded_woman, GameData.TEAM_PLAYER).has("attack"), "... a woman with a %s" % shield)
	for set_id in ["human_male", "human_female"]:
		var unpainted: Array = []
		for id in GameData.WEAPONS:
			if GameData.is_thrown(id):
				continue  # step 23h-3: held in the left hand, not drawn in the attack clips
			var art := str(GameData.WEAPONS[id].get("art", ""))
			if art != "" and not ["attack_slash", "attack_thrust", "attack_heavy", "attack_shoot"].any(
					func(clip): return ResourceLoader.exists("res://assets/units/paperdoll/%s/anim/%s/weapon-%s.png" % [set_id, clip, art])):
				unpainted.append(id)
			elif art != "" and set_id == "human_female":
				var armed_woman := _armed(id)
				armed_woman.sex = "female"
				_check(PixelArt.unit_animations(armed_woman, GameData.TEAM_PLAYER).has("attack"), "... a woman with a %s" % id)
		_check(unpainted.is_empty(), "every weapon's picture is painted for the %s clips (missing: %s)" % [set_id, unpainted])
	# Step 25d (part): the dwarf man: his bare sheet, every worn thing and hair look, every weapon, four of the five shields.
	for look in 4:
		var bearded := _dwarf("sword")
		bearded.hair_look = look
		var bearded_anims := PixelArt.unit_animations(bearded, GameData.TEAM_PLAYER)
		_check(bearded_anims.has("attack") and bearded_anims.has("death"), "a dwarf with hair look %d slashes and dies with his own frames" % look)
	for weapon in ["sword", "spear", "greatsword", "bow", "axe", "club", "cleaver", "hammer", "flail", "morning_star",
			"orc_cleaver", "orc_axe", "spiked_club", "rusted_sword"]:
		_check(PixelArt.unit_animations(_dwarf(weapon), GameData.TEAM_PLAYER).has("attack"), "... a dwarf with a %s" % weapon)
	var bare_dwarf := _dwarf("sword")
	for slot in ["chest", "legs", "feet", "head"]:
		bare_dwarf.set_gear(slot, "")
	_check(PixelArt.unit_animations(bare_dwarf, GameData.TEAM_PLAYER).has("attack"), "... a dwarf in nothing but his loincloth")
	var dwarf_unpainted: Array = []
	for id in GameData.WEAPONS:
		var art := str(GameData.WEAPONS[id].get("art", ""))
		if art == "" or GameData.is_thrown(id):
			continue  # (step 23h-3: thrown ones are held in the left hand)
		if not PixelArt.unit_animations(_dwarf(id), GameData.TEAM_PLAYER).has("attack"):
			dwarf_unpainted.append(id)
	_check(dwarf_unpainted.is_empty(), "a dwarf attacks with his own frames whatever weapon he holds (not: %s)" % [dwarf_unpainted])
	for shield in ["wooden_shield", "reinforced_shield", "heater_shield", "tower_shield", "buckler"]:  # the buckler: 2026-12-16
		_check(PixelArt.unit_animations(_dwarf("sword", shield), GameData.TEAM_PLAYER).has("attack"), "... a dwarf with a %s" % shield)
	var dual := _armed("sword", "sword")
	_check(not PixelArt.unit_animations(dual, GameData.TEAM_PLAYER).has("attack"), "two weapons: not drawn in the clips yet")
	# The beasts' own animations (tools/import_beast_animations.gd): the looks made so far, on the standing figure's feet.
	for look in ["wolf_grey", "wolf_black", "warg"]:
		var beast := Combatant.create("warg" if look == "warg" else "wolf", rng, true)
		beast.look_id = look
		var beast_anims := PixelArt.unit_animations(beast, GameData.TEAM_ENEMY)
		_check(beast_anims.has("idle") and beast_anims.has("walk") and beast_anims.has("hit"), "%s has idle, walk and hit" % look)
		var beast_still := PixelArt.unit_texture(beast, GameData.TEAM_ENEMY)
		var frame_size := Vector2i.ZERO
		for anim_name in ["idle", "walk", "hit", "attack", "death"]:
			if not beast_anims.has(anim_name):
				continue
			var a: Dictionary = beast_anims[anim_name]
			var tex: Texture2D = a["texture"]
			var n := int(a["frames"])
			var size := Vector2i(tex.get_width() / n, tex.get_height())
			_check(n > 1 and tex.get_width() == size.x * n and (frame_size == Vector2i.ZERO or size == frame_size),
				"%s %s: whole frames, the size of the other animations'" % [look, anim_name])
			frame_size = size
			_check(size.x >= beast_still.get_width() and size.y >= beast_still.get_height(), "%s %s: the standing figure fits" % [look, anim_name])
			_check(PixelArt.pixel_scale(tex) == PixelArt.pixel_scale(beast_still), "%s %s has the figure's scale" % [look, anim_name])
		if beast_anims.has("idle"):
			# The first breath is the standing figure itself, where the still picture stands: nothing jumps.
			var first: Image = beast_anims["idle"]["texture"].get_image().get_region(Rect2i(Vector2i.ZERO, frame_size))
			var used := first.get_used_rect()
			_check(used.end.y == frame_size.y and used.size == Vector2i(beast_still.get_size())
				and used.position.x * 2 + used.size.x == frame_size.x, "%s stands on its feet, centred" % look)
		var runner := BattleUnit.new()
		runner.setup(beast, GameData.TEAM_ENEMY, Vector2i.ZERO, Vector2.ZERO)
		_check(runner.anim == "idle", "%s breathes in battle" % look)
		_check(runner.play_anim("walk") and runner.play_anim("hit"), "%s runs and flinches" % look)
		_check(runner.drop_weapon() == null, "%s drops no fangs" % look)
		runner.free()
	# Step 37: the clips of a beast's own actions have a crop each; every clip is stood on its bottom centre, so it must begin
	# with the beast on its feet where its idle stands, or it would jump.
	for look in ["wolf_black", "wolf_red", "wolf_scarred", "wolf_mangy", "wolf_brindled", "warg", "wolf_dire", "wolf_dire_tawny",
			"wolf_dire_pale", "spider_black", "spider_spitting"]:
		var clips := PixelArt.beast_animations(look)
		for clip in clips:
			if clip in ["idle", "walk", "hit", "attack", "death"]:
				continue
			var tex: Texture2D = clips[clip]["texture"]
			var n := int(clips[clip]["frames"])
			var size := Vector2i(tex.get_width() / n, tex.get_height())
			var used := tex.get_image().get_region(Rect2i(Vector2i.ZERO, size)).get_used_rect()
			_check(tex.get_width() == size.x * n and used.end.y == size.y and absi(used.position.x * 2 + used.size.x - size.x) <= 6,
				"%s %s: whole frames, beginning on its feet where it stands (%s in %s)" % [look, clip, used, size])
			_check(PixelArt.pixel_scale(tex) == PixelArt.pixel_scale(clips["idle"]["texture"]), "%s %s has the figure's scale" % [look, clip])
	var still_beast := Combatant.create("wolf", rng, true)
	still_beast.look_id = "cargo_wagon"
	_check(PixelArt.unit_animations(still_beast, GameData.TEAM_ENEMY).is_empty(), "the wagon has no animations")

	# In battle: the idle plays; a blow plays the recoil once, then the idle; a move walks, then idles.
	var mover := BattleUnit.new()
	mover.setup(walker, GameData.TEAM_PLAYER, Vector2i.ZERO, Vector2.ZERO)
	_check(mover.anim == "idle" and mover.sprite.hframes == int(baked["idle"]["frames"]), "an animated figure idles in battle")
	_check(mover.sprite.offset.y == -mover.sprite.texture.get_height()
		and is_equal_approx(mover.sprite.offset.x, -mover.sprite.texture.get_width() / float(mover.sprite.hframes) / 2.0),
		"the animation stands on the feet, centred")
	_check(mover.play_anim("hit") and mover.anim == "hit" and mover.sprite.frame == 0, "a blow plays the recoil")
	mover._process(float(baked["hit"]["time"]) * 2.5)
	_check(mover.anim == "hit" and mover.sprite.frame == 2, "the recoil goes on frame by frame")
	mover._process(float(baked["hit"]["time"]) * int(baked["hit"]["frames"]))
	_check(mover.anim == "idle", "after the recoil, the idle again")
	mover._moving = true
	mover.play_anim("walk")
	mover._process(0.3)
	_check(mover.anim == "walk", "the walk loops while the unit moves")
	mover._moving = false
	mover._process(0.05)
	_check(mover.anim == "walk", "the walk goes on for a moment between steps")
	mover._process(0.2)
	_check(mover.anim == "idle", "the walk ends in the idle")
	mover.free()


# ------------------------------------------------------------------ company screen (clicks)

func _test_company_ui() -> void:
	_new_campaign(16)
	var m: Combatant = Game.company[0]
	for slot in ["right_hand", "chest", "head", "left_hand"]:  # the old swordsman's gear, whatever the dice gave
		m.set_gear(slot, str(GameData.KITS["swordsman"][slot]))
	m.prowess = {"resolve": 2}  # Prowess only where the clicks below do not look (its stars change the text)
	for id in ["sturdy", "sentinel"]:  # the clicks below use these: make sure they are in the pool
		if not m.skill_pool.has(id):
			m.skill_pool.append(id)
	m.gain_xp(120, Game.rng)
	Game.stash.clear()
	Game.stash.append("axe")
	var screen := CompanyScreen.new(0)
	add_child(screen)
	m.level_lessons = ["melee_skill", "resolve"]  # what they practised most, for the clicks below
	screen._rebuild()
	var max_hp := m.max_hp
	var health_text := "%s  %d → %d" % ["Health", m.max_hp, m.max_hp + int(m.level_rolls["max_hp"])]
	_check(_find_button(screen, health_text) != null, "the stat button shows now → after (%s)" % health_text)
	_check(_find_button(screen, "Resolve %s  " % Flames.MARK.repeat(2)) != null, "a stat with Prowess shows its flames on its button")
	var settled := _find_button(screen, "Attack  ")
	_check(settled != null and settled.disabled and settled.button_pressed, "what they practised is settled: pressed, not to be clicked")
	_check(_find_button(screen, "Confirm (0/1)") != null and _find_button(screen, "Confirm (0/1)").disabled, "Confirm waits for the pick")
	for label in ["Aim", "Health"]:
		var b := _find_button(screen, label + "  ")
		_check(b != null and not b.disabled, "stat button %s" % label)
		if b != null:
			b.button_pressed = true  # fires "toggled", like a click; the second takes the first one's place
	_check(screen._picks == ["max_hp"], "another click changes the pick")
	var confirm := _find_button(screen, "Confirm (1/1)")
	_check(confirm != null and not confirm.disabled, "Confirm unlocks with one picked")
	if confirm != null:
		confirm.pressed.emit()
	_check(m.level_ups == 0 and m.max_hp > max_hp, "clicking Confirm applies the level up")
	_check(_find_button(screen, "Confirm") == null, "the level panel goes away after spending")
	var open := _find_button(screen, "Open skill tree")
	_check(open != null and m.skill_points == 1, "after the stats, the skill prompt shows up")
	if open != null:
		open.pressed.emit()
	_check(screen.tree_open and _find_button(screen, "Back to the sheet") != null, "the prompt opens the skill tree")
	# Every skill of their own pool, and none outside it (step 12d).
	var nodes := 0
	var wrong := 0
	for id in GameData.SKILLS:
		var shown := _find_button(screen, GameData.skill_name(id)) != null
		if m.skill_pool.has(id):
			nodes += int(shown)
		# Buttons are found by how they start: "Stubborn" also finds "Stubborn will", which may be in the pool.
		elif shown and not m.skill_pool.any(func(o): return GameData.skill_name(o).begins_with(GameData.skill_name(id))):
			wrong += 1
	_check(nodes == m.skill_pool.size() and wrong == 0, "the tree shows their pool and nothing else (%d of %d, %d wrong)" % [nodes, m.skill_pool.size(), wrong])
	# Step 14a: each shown branch has its painted icon before its name; a skill's tooltip shows its icon.
	var shown_branches := {}
	for id in m.skill_pool:
		if m.branch_open(GameData.skill_branch(id)):
			shown_branches[GameData.skill_branch(id)] = true
	var drawn := {}
	for r in screen.find_children("*", "TextureRect", true, false):
		if r.texture != null:
			drawn[r.texture] = true
	_check(shown_branches.keys().all(func(b): return drawn.has(SkillIcons.branch_picture(b))),
		"every branch on the tree shows its icon (%d branches)" % shown_branches.size())
	var first_skill := _find_button(screen, GameData.skill_name(m.skill_pool[0]))
	var tip: Object = first_skill._make_custom_tooltip(first_skill.tooltip_text) if first_skill != null and first_skill.has_method("_make_custom_tooltip") else null
	_check(tip is Control and first_skill.get("tip_icon") == SkillIcons.skill_icon(m.skill_pool[0]),
		"a skill's tooltip shows its icon beside what it does")
	if tip is Node:
		tip.free()
	var locked := _find_button(screen, "Sentinel")
	if locked != null:
		locked.pressed.emit()
	var learn := _find_button(screen, "Learn")
	_check(learn != null and learn.disabled and _has_label(screen, "Unlocks at level 4."), "a level 4 skill can be read but not learned")
	var skill := _find_button(screen, "Sturdy")
	if skill != null:
		skill.pressed.emit()
	learn = _find_button(screen, "Learn")
	_check(learn != null and not learn.disabled, "picking a tier-1 skill enables Learn")
	if learn != null:
		learn.pressed.emit()
	_check(m.has_skill("sturdy") and m.skill_points == 0 and _find_button(screen, "Learn") == null and _find_button(screen, "★ Sturdy") != null,
		"clicking Learn teaches the skill and marks it learned")
	var back := _find_button(screen, "Back to the sheet")
	if back != null:
		back.pressed.emit()
	_check(not screen.tree_open and _find_button(screen, "Open skill tree") == null and _find_button(screen, "Skill tree") != null,
		"back on the sheet: no points left, the tree button stays")
	var equip := _find_button(screen, "Equip")
	if equip != null:
		equip.pressed.emit()
	_check(m.gear("right_hand") == "axe" and Game.stash == ["sword"], "clicking Equip swaps the weapon")
	# Seven compact slot rows; Remove only on what is worn, never on the right hand.
	var slots := m.gear_slots()
	var rows := slots.map(func(slot): return screen.find_child("Slot_" + slot, true, false))
	_check(rows.all(func(r): return r != null), "the sheet has a row for each of the eight slots")
	if rows.all(func(r): return r != null):
		for i in rows.size():
			var slot: String = slots[i]
			var has_remove: bool = _find_button(rows[i], "Remove") != null
			_check(has_remove == (slot != "right_hand" and m.gear(slot) != ""), "slot %s: Remove only on worn gear, never the right hand" % slot)
		_check(_has_label(rows[4], "Wool trousers") and _has_label(rows[5], "Leather boots") and _has_label(rows[6], "—"), "trousers and boots on the legs and feet rows, a dash for the empty accessory")
	var chest_row := screen.find_child("Slot_chest", true, false)
	var take_off := _find_button(chest_row, "Remove") if chest_row != null else null
	if take_off != null:
		take_off.pressed.emit()
	_check(m.gear("chest") == "" and Game.stash.has("chainmail"), "clicking Remove stores the armor")
	screen.queue_free()


func _has_label(root: Node, text: String) -> bool:
	for node in root.find_children("*", "Label", true, false):
		var l: Label = node
		if l.text.contains(text) and l.is_inside_tree() and not l.is_queued_for_deletion():
			return true
	return false


func _find_button(root: Node, prefix: String) -> Button:
	for node in root.find_children("*", "Button", true, false):
		var b: Button = node
		if b.text.begins_with(prefix) and b.is_inside_tree() and not b.is_queued_for_deletion():
			return b
	return null


## Step 44b: a company of any size: hired past ten, whoever was away comes back to it, saved whole; the list's orders, and where it was scrolled.
func _test_large_company() -> void:
	_new_campaign(44)
	var town: Town = Game.world.towns[0]
	Game.visit_town(town)
	Game.gold = 1000000
	while Game.company.size() < 30:
		if town.recruits.is_empty():
			town.recruits.append(Combatant.create_recruit("farmer", Game.rng))
		var before := Game.company.size()
		Game.hire(town, 0)
		if Game.company.size() != before + 1:
			break
	_check(Game.company.size() == 30, "thirty hired (%d)" % Game.company.size())
	var twin := Combatant.create_recruit("farmer", Game.rng)
	twin.display_name = Game.company[2].display_name
	Game.join_company(twin)
	var third := Combatant.create_recruit("farmer", Game.rng)
	third.display_name = Game.company[2].display_name
	Game.join_company(third)
	_check(twin.display_name == Game.company[2].display_name + " II" and third.display_name == Game.company[2].display_name + " III", "nobody shares a name: %s" % third.display_name)
	var names := {}
	for m in Game.company:
		names[m.display_name] = true
	_check(names.size() == Game.company.size(), "all of them apart")
	Game.company.resize(30)
	Game.send_away(Game.company[3], 1, "training", 60)
	Game.away[0]["why"] = "none"
	Game.advance_time(2.1, false)
	_check(Game.company.size() == 30 and Game.away.is_empty(), "whoever was away comes back, however many there are")
	var again := Game.to_save_dict()
	_check(Game.apply_save_dict(JSON.parse_string(JSON.stringify(again))) and Game.company.size() == 30, "and all of them are saved")
	for i in Game.company.size():
		Game.company[i].level = 1 + (i * 7) % 11
	Game.company[20].hp = 1
	var by_level := CompanyScreen.in_order("level")
	_check(range(29).all(func(i): return Game.company[by_level[i]].level >= Game.company[by_level[i + 1]].level) and by_level.size() == 30, "by level, the highest first")
	_check(CompanyScreen.in_order("health")[0] == 20 or not Game.company[CompanyScreen.in_order("health")[0]].injuries.is_empty(), "the wounded first")
	_check(CompanyScreen.in_order("joined") == range(30), "as they joined")
	var by_weapon := CompanyScreen.in_order("weapon").map(func(i): return Game.company[i].weapon()["ranged"])
	_check(by_weapon.rfind(false) < by_weapon.find(true) or not by_weapon.has(true), "by weapon, the shooters last")
	for by in CompanyScreen.ORDERS:
		_check(CompanyScreen.order_name(by) != "", "%s: a name" % by)
	CompanyScreen.order_by = "level"
	var screen := CompanyScreen.new(by_level[0])
	var first := screen.find_child("Member_*", true, false) as Button
	_check(first != null and first.name == "Member_%d" % by_level[0] and screen.find_children("Member_*", "Button", true, false).size() == 30, "the screen lists them all, in that order")
	screen._select(by_level[5])
	_check(screen.selected == by_level[5], "a click still picks the fighter it shows")
	screen.free()
	CompanyScreen.order_by = "joined"
	_check(UIStyle.some_names(["A", "B"]) == "A, B" and UIStyle.some_names(["A", "B", "C", "D", "E", "F", "G", "H"]) == "A, B, C, D, E and 3 more", "a line of names, cut short")


# ------------------------------------------------------------------ showcase for screenshots

func _make_showcase() -> void:
	_new_campaign(21)
	var town: Town = Game.world.towns[0]
	Game.visit_town(town)
	Game.gold = 640
	Game.hire(town, 0)
	# Other races, so they show up in the screenshots.
	Game.company.append(Combatant.create("archer", Game.rng, false, "elf"))
	Game.company.append(Combatant.create("spearman", Game.rng, false, "centaur"))
	Game.company.append(Combatant.create("swordsman", Game.rng, false, "dwarf"))
	Game.company.append(Combatant.create("spearman", Game.rng, false, "winged"))
	# Veteran: levels already spent, one skill learned and one point still to spend.
	var vet: Combatant = Game.company[0]
	vet.gain_xp(280, Game.rng)
	vet.apply_level_up([_free_pick(vet)], Game.rng)
	vet.apply_level_up([_free_pick(vet)], Game.rng)
	vet.learn_skill("shieldbearer")
	vet.equip("broadsword")
	vet.equip("plate_armor")
	vet.equip("reinforced_shield")
	vet.equip("bronze_medallion")
	vet.equip("mail_chausses")
	vet.equip("hobnailed_boots")
	Game.company[1].gain_xp(130, Game.rng)
	Game.company[2].equip("closed_helmet")
	Game.company[3].gain_xp(60, Game.rng)
	Game.company[1].hp -= 9
	Game.company[2].hp = 6
	Game.company[2].add_injury("wounded_arm", "melee_skill", -10, 4.0)
	Game.stash.append_array(["silver_ring", "bone_amulet", "axe", "leather_armor", "greatsword", "longbow", "hood", "wooden_shield", "leather_leggings"])
	Game.save_game("slot_3")
	print("Showcase saved to %s" % SaveSystem.slot_path("slot_3"))


## Step 22b: the regions' and races' own backgrounds, the starting company by region, the old ones' heirs.
func _test_home_backgrounds() -> void:
	for id in GameData.BACKGROUNDS:
		var b: Dictionary = GameData.BACKGROUNDS[id]
		for key in b.get("regions", []):
			_check(WorldNames.REGION_KEYS.has(key), "background %s: a real region (%s)" % [id, key])
		for race_id in b.get("races", []):
			_check(GameData.playable_races().has(race_id), "background %s: a real race (%s)" % [id, race_id])
		for tag in b.get("place", {}):
			_check(GameData.TRAIT_PLACES.has(tag), "background %s: a real place (%s)" % [id, tag])
		_check(not (b.has("place") or b.has("mods")) or b.has("perk"), "background %s: its bonus is told in words" % id)
		_check(not bool(b.get("only", false)) or b.has("regions") or b.has("races"), "background %s: an \"only\" one has a home" % id)
		_check(not GameData.branch_skills("bg_" + id).is_empty(), "background %s has skills of its own" % id)
	for old in GameData.OLD_BACKGROUNDS:
		_check(not GameData.BACKGROUNDS.has(old) and GameData.BACKGROUNDS.has(GameData.OLD_BACKGROUNDS[old]),
			"the old %s has an heir" % old)
	# Weights: four times as often at home, an "only" one nowhere else.
	_check(GameData.background_weight("trapper", "village", "north") == 4 * GameData.background_weight("trapper", "village", "south")
		and GameData.background_weight("trapper", "village", "south") > 0, "a Trapper: four times as often in the North, seen elsewhere")
	_check(GameData.background_weight("salt_boiler", "town", "desert") > 0 and GameData.background_weight("salt_boiler", "town", "north") == 0,
		"a Salt-boiler: only in the Desert")
	_check(GameData.background_weight("tunnel_digger", "town", "south", "dwarf") > 0
		and GameData.background_weight("tunnel_digger", "town", "south", "human") == 0, "a Tunnel-digger: a dwarf anywhere, a human only in the North")
	var dice := RandomNumberGenerator.new()
	dice.seed = 22
	for key in WorldNames.REGION_KEYS:
		var own := 0
		for id in GameData.BACKGROUNDS:
			var b: Dictionary = GameData.BACKGROUNDS[id]
			if bool(b.get("only", false)) and b.get("regions", []).has(key):
				own += 1
		_check(own >= 1, "%s has a background found nowhere else" % key)
		for i in 20:
			var four := GameData.roll_start_company(key, dice)
			_check(four.size() == 4 and four[0] != four[1] and four[2] == "watchman" and GameData.START_OWN[key].has(four[3])
				and four.all(func(id): return GameData.BACKGROUNDS.has(id)), "%s: a starting company of four (%s)" % [key, str(four)])
	for race_id in ["dwarf", "elf", "centaur", "winged"]:
		_check(GameData.BACKGROUNDS.values().any(func(b): return b.get("races", []).has(race_id)), "the %s have a background of their own" % race_id)
	# What sets them apart is told after their description; a bandit raider keeps the kit's own words.
	var digger := Combatant.create_recruit("tunnel_digger", dice, "dwarf")
	_check(digger.background_desc().contains("no fatigue"), "a background's perk is in its description")
	_check(Combatant.create("raider", dice, true).background_desc().begins_with("Robbed travellers"), "a bandit raider is no northern Reaver")
	# The old ids of a save become the new ones, everything else as it was.
	for old in GameData.OLD_BACKGROUNDS:
		var m := Combatant.create_recruit(GameData.OLD_BACKGROUNDS[old], dice)
		var saved: Dictionary = JSON.parse_string(JSON.stringify(m.to_dict()))
		saved["background_id"] = old
		var loaded := Combatant.from_dict(saved)
		_check(loaded != null and loaded.background_id == m.background_id and loaded.melee_skill == m.melee_skill
			and loaded.traits == m.traits and loaded.equipment == m.equipment and loaded.skill_pool == m.skill_pool,
			"an old save's %s becomes a %s, unchanged" % [old, m.background_id])


## Step 12a: every background is whole (seven stat ranges, real gear, branches, a pool size, somewhere to show up),
## recruits roll inside the ranges, and races no longer change stats.
func _test_backgrounds_data() -> void:
	var stats := ["max_hp", "melee_skill", "ranged_skill", "melee_defense", "ranged_defense", "initiative", "resolve"]
	var kinds := ["village", "town", "city"]
	for id in GameData.BACKGROUNDS:
		var b: Dictionary = GameData.BACKGROUNDS[id]
		_check(b.has("name") and b.has("plural") and b.has("desc"), "background %s: names and a description" % id)
		var ranges: Dictionary = b.get("stats", {})
		_check(ranges.size() == 7, "background %s: a range for each of the seven stats" % id)
		for stat in stats:
			var span: Array = ranges.get(stat, [1, 0])
			_check(int(span[0]) <= int(span[1]), "background %s: %s's min is not above its max" % [id, stat])
		for stat in b.get("bonus", {}):
			_check(stats.has(stat), "background %s: a bonus to a real stat (%s)" % [id, stat])
		var pool := int(b.get("pool_branches", 0))
		_check(pool >= 3 and pool <= 5, "background %s: a pool of 3 to 5 whole branches (%d)" % [id, pool])
		_check(int(b.get("price", 0)) > 0, "background %s: a price" % id)
		_check(GameData.WEAPONS.has(str(b.get("right_hand", ""))), "background %s: a real weapon" % id)
		for w in b.get("weapons", []):
			_check(GameData.WEAPONS.has(str(w)), "background %s: real weapons to pick from (%s)" % [id, w])
		for slot in ["chest", "head", "left_hand"]:
			var item := str(b.get(slot, ""))
			_check(item == "" or GameData.item_slot(item) == slot, "background %s: %s fits the %s" % [id, item, slot])
		var branches: Array = b.get("branches", [])
		_check(branches.size() == 3, "background %s suggests 3 branches" % id)
		for branch in branches:
			_check(GameData.SKILL_BRANCHES.has(branch), "background %s suggests a real branch (%s)" % [id, branch])
		for kind in b.get("where", {}):
			_check(kinds.has(kind), "background %s shows up in a real kind of settlement (%s)" % [id, kind])
	_test_home_backgrounds()
	for kind in kinds:
		var seen := {}
		var dice := RandomNumberGenerator.new()
		dice.seed = 12
		for i in 300:
			seen[GameData.roll_background(kind, dice)] = true
		_check(seen.size() >= 6, "a %s's tavern offers many backgrounds (%d)" % [kind, seen.size()])
	for kit_id in GameData.KITS:
		var bg := str(GameData.KITS[kit_id].get("background", ""))
		_check(bg == "" or GameData.BACKGROUNDS.has(bg), "kit %s names a real background" % kit_id)

	# Recruits: inside the ranges plus the bonus, the background as title, no kit; the race changes no stat.
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	for id in GameData.BACKGROUNDS:
		var b: Dictionary = GameData.BACKGROUNDS[id]
		for race_id in ["human", "dwarf", "elf", "centaur", "winged"]:
			var r := Combatant.create_recruit(id, dice, race_id)
			var inside := true
			for stat in stats:
				var span: Array = b["stats"][stat]
				var bonus := int(b.get("bonus", {}).get(stat, 0))
				for t in r.traits:  # Tough and Frail move Health once, at birth (step 12b)
					bonus += int(GameData.TRAITS[t].get("stats", {}).get(stat, 0))
				bonus += _scar_mod(r, stat)  # step 20d: a scarred recruit, below the range by the scar
				var value := int(r.get(stat))
				if value < int(span[0]) + bonus or value > int(span[1]) + bonus:
					inside = false
			_check(inside, "a %s %s rolls every stat inside the background's ranges" % [race_id, id])
			_check(r.kit_id == "" and r.background_id == id and r.hp == r.max_hp, "a %s recruit has a background, no kit" % id)
			var list := Combatant.base_price(id, race_id)
			_check(r.hire_price >= maxi(20, floori(list * 0.6)) and r.hire_price <= ceili(list * 1.4) and r.wage >= 3,
				"a %s %s asks within 40%% of the list price (%d of %d)" % [race_id, id, r.hire_price, list])
	var hunter := Combatant.create_recruit("hunter", dice)
	hunter.sex = "female"
	_check(hunter.title() == "Huntress", "a woman's form of the background (%s)" % hunter.title())
	var dwarf := Combatant.create_recruit("farmer", dice, "dwarf")
	_check(dwarf.full_title() == "Dwarf Farmer", "race and background in the title (%s)" % dwarf.full_title())
	for race_id in GameData.RACES:
		_check(not GameData.RACES[race_id].has("mods"), "race %s changes no stat" % race_id)


## Step 12b: the traits table, who rolls what, what each kind of effect does, and traits in a save.
func _test_traits() -> void:
	var kinds := ["good", "bad", "neutral"]
	for id in GameData.TRAITS:
		var t: Dictionary = GameData.TRAITS[id]
		var text: bool = t.has("desc") if bool(t.get("race", false)) else (t.has("gift") and t.has("cost"))  # step 22a: two sides
		_check(t.has("name") and text and kinds.has(str(t.get("kind", ""))), "trait %s: a name, a text (a gift and a cost) and a kind" % id)
		for key in t.get("mods", {}):
			_check(GameData.SKILL_MOD_KEYS.has(key), "trait %s: known bonus %s" % [id, key])
		for stat in t.get("stats", {}):
			_check(["max_hp", "max_ap"].has(stat), "trait %s: a stat it can change once (%s)" % [id, stat])
		for other in t.get("excludes", []):
			_check(GameData.TRAITS.has(other) and GameData.TRAITS[other].get("excludes", []).has(id),
				"trait %s and %s exclude each other both ways" % [id, other])
	for race_id in GameData.RACES:
		var r: Dictionary = GameData.RACES[race_id]
		for id in r.get("fixed_traits", []) + r.get("chance_traits", {}).keys():
			_check(GameData.TRAITS.has(id) and bool(GameData.TRAITS[id].get("race", false)),
				"race %s: its traits are race traits (%s)" % [race_id, id])

	# Rolling: two common ones that never contradict, the race's fixed ones always, the chance ones sometimes.
	var dice := RandomNumberGenerator.new()
	dice.seed = 21
	var dwarves_with_skin := 0
	var ok := true
	for i in 400:
		var t := GameData.roll_traits("dwarf", dice)
		var common := t.filter(func(id): return not GameData.TRAITS[id].get("race", false))
		if common.size() != GameData.COMMON_TRAITS:
			ok = false
		for id in common:
			for other in GameData.TRAITS[id].get("excludes", []):
				if t.has(other):
					ok = false
		dwarves_with_skin += int(t.has("thick_skin"))
	_check(ok, "everyone rolls two common traits, never two that contradict")
	_check(dwarves_with_skin > 200 and dwarves_with_skin < 280, "about 60%% of dwarves have thick skin (%d of 400)" % dwarves_with_skin)
	_check(GameData.roll_traits("winged", dice).has("flight") and GameData.roll_traits("centaur", dice).has("gallop"),
		"the winged always fly, centaurs always gallop")
	_check(Combatant.create("skeleton", dice, true).traits == ["undead"], "the undead get only Undead")
	_check(Combatant.create("wolf", dice, true).traits.is_empty(), "beasts get no traits")
	_check(Combatant.create("orc_warrior", dice, true).traits.size() == 3, "an orc: thick skin and two common traits")
	_check(Combatant.create_recruit("farmer", dice).traits.size() >= 2, "a recruit has at least two traits")

	# Effects: stats once at birth, bonuses always, their own rules (step 22a: two sides each).
	var m := Combatant.create_recruit("farmer", dice)
	m.traits.clear()
	var hp := m.max_hp
	var recovery := m.turn_fatigue_recovery()
	m.give_traits(["light_footed", "deep_breather"])
	_check(m.max_hp == hp - 5 and m.hp == m.max_hp and m.turn_fatigue_recovery() == recovery + 3,
		"Light-footed: -5 Health; Deep breather: +3 fatigue back a turn")
	m.give_traits(["light_footed"])
	_check(m.max_hp == hp - 5, "a trait is never given twice")
	m.traits = ["brave", "charm_bearer", "brawny"]
	_check(m.skill_mod("resolve") == 10 and m.skill_mod("defense") == -2 and m.skill_mod("damage") == 1
		and m.skill_mod("blow_fatigue") == 2, "Brave, Charm-bearer and Brawny count as bonuses, both sides")
	m.traits = ["quick_study"]
	_check(m.xp_with_bonus(100) == 115 and m.skill_mod("resolve") == -5, "Quick study: 15% more XP, -5 Resolve")
	m.traits = ["slow_but_sure"]
	_check(m.xp_with_bonus(100) == 85 and m.skill_mod("resolve") == 5, "Slow but sure: 15% less XP, +5 Resolve")
	m.traits = ["farsighted", "reckless"]
	_check(m.skill_mod("ranged_hit") == 5 and m.skill_mod("melee_hit") == 2 and m.skill_mod("defense") == -5,
		"Farsighted: +5 bows, -3 melee; Reckless +5 melee")
	var ok_sides := true
	for id in GameData.TRAITS:
		var t: Dictionary = GameData.TRAITS[id]
		if bool(t.get("race", false)):
			ok_sides = ok_sides and t.has("desc")
		else:
			ok_sides = ok_sides and t.has("gift") and t.has("cost") and GameData.trait_desc(id).contains(str(t["cost"]))
	_check(ok_sides, "every common trait has a gift and a cost, and its tooltip says both")
	_check(GameData.TRAITS.size() == 31 + 17 and not GameData.TRAITS.has("iron_lungs") and not GameData.TRAITS.has("lucky"),
		"thirty-one common traits; the old ones are gone (%d)" % GameData.TRAITS.size())
	var greedy_wages := 0
	var frugal_wages := 0
	var plain_wages := 0
	for i in 300:
		var r := Combatant.create_recruit("hunter", dice)
		var ratio := float(r.wage) / float(r.hire_price)
		if r.has_trait("grasping"):
			greedy_wages += int(ratio > 0.11)
		elif r.has_trait("thrifty"):
			frugal_wages += int(ratio < 0.09)
		else:
			plain_wages += int(ratio > 0.09 and ratio < 0.11)
	_check(greedy_wages > 0 and frugal_wages > 0, "Grasping asks more each day, Thrifty less (%d, %d)" % [greedy_wages, frugal_wages])

	# Saves: traits kept; an older save rolls them, the same each time it loads.
	var saved := Combatant.create_recruit("monk", dice)
	saved.grudge = "orcs"
	saved.home_region = 3
	saved.days_from_home = 7
	var copy := Combatant.from_dict(JSON.parse_string(JSON.stringify(saved.to_dict())))
	_check(copy.traits == saved.traits and copy.max_hp == saved.max_hp, "traits kept in a save")
	_check(copy.grudge == "orcs" and copy.home_region == 3 and copy.days_from_home == 7, "the grudge and home kept in a save")
	var old := saved.to_dict()
	old.erase("traits")
	var first := Combatant.from_dict(old)
	var second := Combatant.from_dict(old)
	_check(first.traits.size() >= 2 and first.traits == second.traits and first.max_hp == second.max_hp,
		"an older save gets traits, the same every time it loads")
	# Step 22a (save version 31): the old traits become the new; one gone for good is replaced, its Health undone.
	var human := Combatant.create_recruit("farmer", dice)
	human.race_id = "human"
	human.traits = []
	var before := human.to_dict()
	before["traits"] = ["tough", "iron_lungs", "greedy"]
	before["max_hp"] = int(before["max_hp"]) + 5
	before["hp"] = before["max_hp"]
	before["max_ap"] = int(before["max_ap"]) + 1
	var up1 := Combatant.from_dict(JSON.parse_string(JSON.stringify(before)))
	var up2 := Combatant.from_dict(JSON.parse_string(JSON.stringify(before)))
	_check(up1.traits.has("deep_breather") and up1.traits.has("grasping") and not up1.traits.has("tough")
		and up1.traits.size() == 3 and up1.traits == up2.traits,
		"an old save: Iron Lungs and Greedy become Deep breather and Grasping, Tough another trait (%s)" % str(up1.traits))
	var extra: String = up1.traits[2]
	var extra_hp := int(GameData.TRAITS[extra].get("stats", {}).get("max_hp", 0))
	_check(up1.max_ap == human.max_ap and up1.max_hp == human.max_hp + extra_hp and up1.hp == up1.max_hp,
		"an old save: Tough's Health and Iron Lungs' AP taken back")

	_test_trait_clashes(dice)


## Traits that contradict each other never come together: two common ones, nor a race trait and a common one
## (a Keen-eyed elf is never Shortsighted); someone saved with such a pair keeps the first (the race's).
func _test_trait_clashes(dice: RandomNumberGenerator) -> void:
	_check(GameData.traits_clash("farsighted", "shortsighted") and GameData.traits_clash("shortsighted", "farsighted"),
		"Farsighted and Shortsighted clash, either way round")
	_check(GameData.traits_clash("keen_eyed", "shortsighted") and GameData.traits_clash("sharp_eyed", "shortsighted")
		and GameData.traits_clash("ambitious", "slow_but_sure") and GameData.traits_clash("stocky", "light_footed")
		and GameData.traits_clash("proud", "skittish") and GameData.traits_clash("powerful_flanks", "wiry"),
		"race traits clash with their opposites")
	_check(not GameData.traits_clash("brawny", "brave") and not GameData.traits_clash("farsighted", "keen_eyed"),
		"traits that do not contradict each other can come together")
	var ok := true
	var elves_keen := 0
	for race_id in GameData.playable_races():
		for i in 300:
			var t := GameData.roll_traits(race_id, dice)
			for a in t:
				for b in t:
					if a != b and GameData.traits_clash(a, b):
						ok = false
			if race_id == "elf" and t.has("keen_eyed"):
				elves_keen += 1
	_check(ok, "nobody of any race rolls two traits that clash, race ones included")
	_check(elves_keen > 50, "Keen-eyed elves still come up (%d of 300)" % elves_keen)

	var m := Combatant.create_recruit("farmer", dice)
	m.traits.clear()
	var hp := m.max_hp
	m.give_traits(["stocky", "light_footed", "brave"])
	_check(m.max_hp == hp, "Stocky and Light-footed given anyway (an old save): +5 and -5 Health")
	var dropped := m.drop_clashing_traits()
	_check(dropped == ["light_footed"] and m.traits == ["stocky", "brave"] and m.max_hp == hp + 5 and m.hp == m.max_hp,
		"the later of two clashing traits is taken away, and its Health with it")
	var elf := Combatant.create_recruit("hunter", dice)
	elf.traits = ["keen_eyed", "shortsighted", "charm_bearer"]
	var loaded := Combatant.from_dict(JSON.parse_string(JSON.stringify(elf.to_dict())))
	_check(loaded.traits == ["keen_eyed", "charm_bearer"], "a saved Keen-eyed and Shortsighted elf loads as only Keen-eyed")


## Step 12c: the Prowess table, who rolls what, what it does to a level up, and Prowess in a save.
## Step 13a: kits' fighters are rolled in ranges (their background's, with the kit's own over them) and grow to a
## level by their Prowess, spending each level up on their focus stats.
func _test_kit_levels() -> void:
	# Endurance has its own range (GameData.endurance_range, checked in _test_endurance).
	var stats: Array = GameData.LEVEL_UP_STATS.map(func(e): return e[0]).filter(func(s): return s != "endurance")
	var ok := true
	for kit_id in GameData.KITS:
		var ranges := GameData.kit_ranges(kit_id)
		var levels: Array = GameData.KITS[kit_id].get("level", [1, 1])
		for stat in stats:
			if not ranges.has(stat) or int(ranges[stat][0]) > int(ranges[stat][1]):
				ok = false
		if int(levels[0]) < 1 or int(levels[0]) > int(levels[1]) or int(levels[1]) > GameData.XP_FOR_LEVEL.size() - 1:
			ok = false
	_check(ok, "every kit has a range for each of the seven stats and a level it can reach")
	var raider := GameData.kit_ranges("raider")
	_check(raider["max_hp"] == [30, 40] and raider["ranged_skill"] == GameData.BACKGROUNDS["reaver"]["stats"]["ranged_skill"],
		"a raider kit's ranges: its own Health over the raider background's")

	var dice := RandomNumberGenerator.new()
	dice.seed = 1313
	var in_range := true
	var levels_ok := true
	var melee_seen := {}
	var chief_melee := 0.0
	var chief_levels := {}
	for i in 200:
		# Level 1 kits: every stat inside its range, once the traits' own changes are taken off.
		var g := Combatant.create("goblin_skirmisher", dice, true, "goblin")
		if g.level == 1:
			var ranges := GameData.kit_ranges("goblin_skirmisher")
			for stat in stats:
				var v := int(g.get(stat))
				for t in g.traits:
					v -= int(GameData.TRAITS.get(t, {}).get("stats", {}).get(stat, 0))
				if v < int(ranges[stat][0]) or v > int(ranges[stat][1]):
					in_range = false
		var r := Combatant.create("raider", dice, true)
		melee_seen[r.melee_skill] = true
		if r.level < 1 or r.level > 2 or r.xp != GameData.XP_FOR_LEVEL[r.level] or r.skills.size() + r.skill_points != r.level - 1 or r.hp != r.max_hp:
			levels_ok = false
		var chief := Combatant.create("raider_chief", dice, true)
		chief_levels[chief.level] = true
		chief_melee += chief.melee_skill
	_check(in_range, "a level 1 fighter's stats lie inside its kit's ranges")
	_check(levels_ok, "raiders are born at level 1 or 2, with that level's XP, a skill a level and full health")
	_check(melee_seen.size() >= 6, "no two raiders alike: %d different Attacks" % melee_seen.size())
	_check(chief_levels.keys().all(func(l): return l >= 4 and l <= 6) and chief_levels.size() == 3, "raider chiefs are born at level 4 to 6")
	_check(absf(chief_melee / 200.0 - 65.0) <= 4.0, "a raider chief's Attack is about 65 on average, as before (%.1f)" % (chief_melee / 200.0))
	_check(Combatant.create("swordsman", dice, true).level == 1, "the plain test kits stay at level 1")

	# The same dice make the same fighter.
	var a := RandomNumberGenerator.new()
	a.seed = 77
	var b := RandomNumberGenerator.new()
	b.seed = 77
	var one := Combatant.create("orc_warlord", a, true)
	var two := Combatant.create("orc_warlord", b, true)
	_check(one.level == two.level and one.max_hp == two.max_hp and one.melee_skill == two.melee_skill and one.prowess == two.prowess,
		"the same dice make the same warlord")

	# grow_to: each level up goes to the focus stats, by as much as Prowess lets them rise.
	var m := Combatant.create("swordsman", dice, true)
	m.prowess = {"melee_skill": 3}
	var before := {}
	for stat in stats:
		before[stat] = int(m.get(stat))
	m.grow_to(4, ["melee_skill", "max_hp", "melee_defense"], dice)
	var rose := m.melee_skill - int(before["melee_skill"])
	_check(m.level == 4 and m.skill_points == 3 and m.xp == GameData.XP_FOR_LEVEL[4], "grown to level 4: three level ups, three skill points")
	_check(rose >= 9 and rose <= 12, "★★★ Attack rose 3-4 a level (%d in three)" % rose)
	_check(m.melee_defense == int(before["melee_defense"]) + 3 and m.max_hp > int(before["max_hp"]) and m.hp == m.max_hp,
		"Defense and Health, the other focus stats, rose too")
	_check(m.ranged_skill == int(before["ranged_skill"]) and m.resolve == int(before["resolve"]), "stats out of focus did not move")


## Step 13b: a kit's fighter learns a skill for each level up, one its level allows and its gear uses.
func _test_kit_skills() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 1314
	var counts_ok := true
	var fits_ok := true
	var cries := true
	var beasts_learn := false
	var techniques := false
	for i in 300:
		for kit_id in ["raider", "orc_spear_hurler", "raider_chief", "goblin_boss", "draugr_lord", "militia"]:
			var m := Combatant.create(kit_id, dice, true, GameData.kit_race(kit_id))
			var own: Array = GameData.KITS[kit_id].get("skills", []) + GameData.race(m.race_id).get("skills", [])  # step 23e-3: the race's too
			var learned: Array = m.skills.filter(func(id): return not own.has(id))
			if learned.size() != m.level - 1 or m.skill_points != 0:
				counts_ok = false
			for id in learned:
				if Combatant.skill_level(id) > m.level or not m.skill_active(id) \
						or not m.branch_open(GameData.skill_branch(id)) or Combatant.KIT_SKIPS.has(id):
					fits_ok = false
			if GameData.RETIRED_SKILLS.any(func(id): return m.skills.has(id)):
				techniques = true
			if own.has("war_cry") and not m.has_skill("war_cry"):
				cries = false
		for kit_id in ["wolf", "warg", "spider_broodmother"]:
			var beast := Combatant.create(kit_id, dice, true, "beast")  # step 23e: only its kit's own, from birth
			if beast.skills != GameData.KITS[kit_id].get("skills", []):
				beasts_learn = true
	_check(counts_ok, "a kit's fighter learns one skill per level above the first, and keeps no point")
	_check(fits_ok, "every skill a kit's fighter learns: its level allows it, its gear uses it, it is open to them, not an XP skill")
	_check(not techniques, "no one learns the techniques: since step 17a they come with the gear")
	_check(cries, "chiefs keep their War Cry")
	_check(not beasts_learn, "beasts learn no skills but their kit's, not even the warg at level 4-6")

	var a := RandomNumberGenerator.new()
	a.seed = 78
	var b := RandomNumberGenerator.new()
	b.seed = 78
	_check(Combatant.create("goblin_boss", a, true, "goblin").skills == Combatant.create("goblin_boss", b, true, "goblin").skills,
		"the same dice teach the same skills")
	var rookie := Combatant.create("raider", dice, true)
	rookie.level = 1
	rookie.skills = []
	rookie.skill_points = 0
	rookie.learn_as_kit(dice)
	_check(rookie.skills.is_empty(), "a level 1 fighter learns nothing")


func _test_prowess() -> void:
	for stat in GameData.LEVEL_UP_STATS:
		var rises: Array = GameData.PROWESS_RISE.get(stat[0], [])
		_check(rises.size() == 4, "%s: a rise for no Prowess and for 1, 2 and 3 stars" % stat[0])
		for i in range(1, rises.size()):
			_check(int(rises[i][0]) >= int(rises[i - 1][0]) and int(rises[i][1]) > int(rises[i - 1][1]),
				"%s: more stars, a bigger rise (%d)" % [stat[0], i])
	for id in GameData.BACKGROUNDS:
		for stat in GameData.BACKGROUNDS[id].get("prowess", {}):
			_check(GameData.PROWESS_RISE.has(stat), "background %s weights a real stat (%s)" % [id, stat])
	var attack: Array = GameData.PROWESS_RISE["melee_skill"]
	_check(attack[1] == [1, 2] and attack[2] == [2, 3] and attack[3] == [3, 4], "Attack: ★ 1-2, ★★ 2-3, ★★★ 3-4")

	# Rolls: 3 to 5 stats, 1 to 3 stars; a hunter much likelier to have Aim than a farmer.
	var dice := RandomNumberGenerator.new()
	dice.seed = 33
	var ok := true
	var hunters_aim := 0
	var farmers_aim := 0
	for i in 400:
		var p := GameData.roll_prowess("hunter", dice)
		if p.size() < 3 or p.size() > 5 or p.values().any(func(s): return s < 1 or s > 3):
			ok = false
		hunters_aim += int(p.has("ranged_skill"))
		farmers_aim += int(GameData.roll_prowess("farmer", dice).has("ranged_skill"))
	_check(ok, "Prowess in 3 to 5 stats, 1 to 3 stars each")
	var counts := {3: 0, 4: 0, 5: 0}
	for i in 2000:
		counts[GameData.roll_prowess("farmer", dice).size()] += 1
	_check(counts[3] > 1400 and counts[4] > 300 and counts[4] < 500 and counts[5] > 50 and counts[5] < 160,
		"three gifts for most, four for some, five for a rare few (%s)" % str(counts))
	_check(hunters_aim > farmers_aim * 2, "hunters have Prowess in Aim far more often than farmers (%d, %d)" % [hunters_aim, farmers_aim])
	var r := Combatant.create_recruit("monk", dice)
	_check(r.prowess.size() >= 3, "a recruit is born with Prowess")
	_check(Combatant.create("raider", dice, true).prowess.size() >= 3, "a kit's fighter is born with Prowess too (step 13a)")

	# Level ups: each stat's rise follows its stars.
	r.prowess = {"melee_skill": 3}
	_check(r.rise_range("melee_skill") == Vector2i(3, 4) and r.rise_range("ranged_skill") == Vector2i(1, 1),
		"★★★ Attack rises 3-4, Aim without Prowess 1")
	_check(r.flames_text("melee_skill") == Flames.MARK.repeat(3) and r.flames_text("ranged_skill") == "", "Prowess shown as flames")
	var lowest := 9
	var highest := 0
	for i in 200:
		r._roll_level_up(dice)
		lowest = mini(lowest, int(r.level_rolls["melee_skill"]))
		highest = maxi(highest, int(r.level_rolls["melee_skill"]))
	_check(lowest == 3 and highest == 4, "a level up rolls inside the Prowess range (%d to %d)" % [lowest, highest])

	# Saves: kept; an older save of the company rolls it, the same each time it loads.
	r.prowess = {"resolve": 2, "initiative": 1, "max_hp": 3}
	var copy := Combatant.from_dict(JSON.parse_string(JSON.stringify(r.to_dict())))
	_check(copy.prowess == r.prowess, "Prowess kept in a save")
	var old := r.to_dict()
	old.erase("prowess")
	var first := Combatant.from_dict(old)
	_check(first.prowess.size() >= 3 and first.prowess == Combatant.from_dict(old).prowess,
		"an older save gets Prowess, the same every time it loads")


## The first stat a level up leaves to the player (not one of its lessons).
func _free_pick(m: Combatant) -> String:
	for entry in GameData.LEVEL_UP_STATS:
		if not m.level_lessons.has(entry[0]):
			return entry[0]
	return ""


## Step 22c, growing by doing: what practises a stat, the cap, Prowess, the lessons of a level up, the life before for
## those who have not fought, saves, the sheet.
func _test_practice() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 223
	for entry in GameData.LEVEL_UP_STATS:
		var stat: String = entry[0]
		_check(float(GameData.PRACTICE_WORTH.get(stat, 0.0)) > 0.0 and GameData.PRACTICE_FROM.get(stat, []).size() == 2
			and str(GameData.PRACTICE_FROM[stat][1]).count("%d") == 1, "%s: something practises it, and it is told" % stat)
	var m := Combatant.create_recruit("watchman", dice)
	m.prowess = {}
	m.add_practice({"melee_skill": 2, "max_hp": 10})
	_check(m.practice == {"max_hp": 5.0, "melee_skill": 6.0} and m.practice_deeds["melee_skill"] == 2, "two blows, ten damage: their worth")
	m.add_practice({"melee_skill": 100})
	_check(m.practice["melee_skill"] == 6.0 + GameData.PRACTICE_BATTLE_CAP and m.practice_deeds["melee_skill"] == 102, "a battle teaches up to its cap")
	m.practice = {}
	m.prowess = {"melee_skill": 1, "resolve": 2, "initiative": 3}
	m.add_practice({"melee_skill": 100, "resolve": 100, "initiative": 100, "max_hp": 100})
	var cap := GameData.PRACTICE_BATTLE_CAP
	_check(m.practice == {"max_hp": cap, "melee_skill": cap * 1.5, "initiative": cap * 3.0, "resolve": cap * 2.0}, "Prowess gathers it 1.5, 2 and 3 times as fast (%s)" % str(m.practice))
	_check(m.most_practised() == ["initiative", "resolve", "melee_skill", "max_hp"], "the most practised first")

	# A level up: the two most practised rise by themselves and start again; the others keep theirs.
	m.practice_deeds = {"initiative": 5, "melee_skill": 9}
	m.gain_xp(GameData.XP_FOR_LEVEL[2] - m.xp, dice)
	_check(m.level_lessons == ["initiative", "resolve"], "the lessons: the two most practised")
	_check(m.practice == {"max_hp": cap, "melee_skill": cap * 1.5} and m.practice_deeds == {"melee_skill": 9}, "their practice is used up, the rest kept")
	var before := {"initiative": m.initiative, "resolve": m.resolve, "ranged_skill": m.ranged_skill, "melee_skill": m.melee_skill}
	var rolls := m.level_rolls.duplicate()
	_check(m.apply_level_up(["ranged_skill"], dice), "one more, picked")
	_check(m.initiative == before["initiative"] + rolls["initiative"] and m.resolve == before["resolve"] + rolls["resolve"]
		and m.ranged_skill == before["ranged_skill"] + rolls["ranged_skill"] and m.melee_skill == before["melee_skill"], "those three rise, nothing else")
	# Two levels at once: the second takes what the first left.
	m.practice = {"max_hp": 5.0, "melee_skill": 9.0, "resolve": 7.0}
	m.gain_xp(GameData.XP_FOR_LEVEL[4] - m.xp, dice)
	_check(m.level_ups == 2 and m.level_lessons == ["melee_skill", "resolve"], "two levels: the first takes the two most practised")
	m.apply_level_up(["endurance"], dice)
	_check(m.level_lessons.size() == 2 and m.level_lessons[0] == "max_hp" and m.practice.is_empty(), "the second takes what is left, and the life before fills in")

	# Nobody who never fought: the life before. An archer does not learn to swing, nor a brawler to shoot.
	var seen := {}
	var ok := true
	for i in 200:
		var hunter := Combatant.create_recruit("hunter", dice)
		hunter.gain_xp(GameData.XP_FOR_LEVEL[2], dice)
		for s in hunter.level_lessons:
			seen[s] = int(seen.get(s, 0)) + 1
		var champion := Combatant.create_recruit("fair_champion", dice)
		champion.traits = []  # a slow learner would not reach the level
		champion.gain_xp(GameData.XP_FOR_LEVEL[2], dice)
		ok = ok and champion.level_lessons.size() == 2 and not champion.level_lessons.has("ranged_skill")
	_check(not seen.has("melee_skill") and int(seen.get("ranged_skill", 0)) > int(seen.get("resolve", 0)) * 2, "a hunter who comes with a level learned to shoot (%s)" % str(seen))
	_check(ok, "a Fair champion did not")

	# Saves: kept; an older save with a level waiting gets its lessons, the same every time.
	m.practice = {"max_hp": 4.5}
	m.practice_deeds = {"max_hp": 7}
	var copy := Combatant.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	_check(copy.practice == m.practice and copy.practice_deeds == m.practice_deeds and copy.level_lessons == m.level_lessons, "practice and lessons kept in a save")
	var old := m.to_dict()
	for key in ["practice", "practice_deeds", "level_lessons"]:
		old.erase(key)
	var first := Combatant.from_dict(old)
	_check(first.practice.is_empty() and first.level_lessons.size() == 2 and first.level_lessons == Combatant.from_dict(old).level_lessons,
		"an older save: no practice, its waiting level gets two lessons, the same every time")

	# The sheet tells it.
	m.prowess = {"max_hp": 1}
	_check(CompanyScreen.practice_tip(m, "max_hp").contains("7 damage taken") and CompanyScreen.practice_tip(m, "max_hp").contains("1.5 times")
		and CompanyScreen.practice_tip(m, "max_hp").contains("by itself on the next level up"), "a stat's tooltip: the practice, where from, the gift, what it will do")
	_check(CompanyScreen.practice_tip(m, "resolve").contains("none yet"), "... and when there is none")


## Step 19a: Endurance, the eighth stat: rolled at birth by background (or kit) and race on dice of its own, raised
## on level ups, kept in saves, rolled for older ones; its tooltip on the sheet.
func _test_endurance() -> void:
	_check(GameData.STAT_NAMES.has("endurance") and GameData.PROWESS_RISE.has("endurance"), "Endurance is a stat with Prowess")
	_check(GameData.LEVEL_UP_STATS.any(func(s): return s[0] == "endurance") and GameData.LEVEL_UP_STATS.size() == 8,
		"eight stats to pick from on a level up, Endurance among them")
	for id in GameData.BACKGROUNDS:
		var span: Array = GameData.BACKGROUNDS[id].get("endurance", [])
		_check(span.size() == 2 and int(span[0]) <= int(span[1]) and int(span[0]) >= 70 and int(span[1]) <= 120,
			"background %s has an Endurance range (%s)" % [id, str(span)])
		_check(not GameData.BACKGROUNDS[id]["stats"].has("endurance"), "%s: Endurance is not in the shared dice's stats" % id)
	var high: Array = GameData.endurance_range("woodcutter")
	var low: Array = GameData.endurance_range("rat_catcher")
	_check(int(high[0]) > int(low[0]) and int(high[1]) > int(low[1]), "a woodcutter is hardier than a rat-catcher")
	_check(GameData.endurance_range("") == GameData.ENDURANCE_RANGE, "someone of no background rolls the common range")

	# Recruits: in their background's range plus the race's bonus; the same seed makes the same recruit.
	var dice := RandomNumberGenerator.new()
	dice.seed = 1919
	var ok := true
	var dwarves := 0
	var elves := 0
	for i in 60:
		var d := Combatant.create_recruit("farmer", dice, "dwarf")
		var e := Combatant.create_recruit("farmer", dice, "elf")
		var de := d.endurance - _scar_mod(d, "endurance")  # step 20d: a scar's Endurance put back
		var ee := e.endurance - _scar_mod(e, "endurance")
		ok = ok and de >= 92 + 10 and de <= 105 + 10 and ee >= 92 - 5 and ee <= 105 - 5
		dwarves += de
		elves += ee
	_check(ok, "a recruit's Endurance is in their background's range plus their race's bonus")
	_check(dwarves > elves, "dwarves are hardier than elves (%d, %d)" % [dwarves, elves])
	var a := RandomNumberGenerator.new()
	a.seed = 77
	var b := RandomNumberGenerator.new()
	b.seed = 77
	var one := Combatant.create_recruit("thief", a)
	var two := Combatant.create_recruit("thief", b)
	_check(one.endurance == two.endurance and a.state == b.state, "the same seed, the same Endurance")

	# Kits: their own range, the background's, or the common one, plus the race.
	var wolf := Combatant.create("wolf", dice, true)
	_check(wolf.endurance >= 105 and wolf.endurance <= 120, "a wolf rolls the wolves' Endurance (%d)" % wolf.endurance)
	_check(Combatant.create("skeleton", dice, true).endurance >= 100, "a skeleton has its kit's Endurance")
	var orc := Combatant.create("orc_warrior", dice, true)
	_check(orc.endurance >= 85 + 8, "an orc of no background: the common range and the orcs' bonus (%d)" % orc.endurance)

	# Level ups: Endurance can be picked and rises by its roll.
	var m := Combatant.create_recruit("woodcutter", dice)
	var before := m.endurance
	m.gain_xp(GameData.XP_FOR_LEVEL[2], dice)
	_check(m.level_rolls.has("endurance"), "a level up rolls Endurance too")
	var rise := int(m.level_rolls["endurance"])
	m.level_lessons = ["max_hp", "resolve"]
	_check(m.apply_level_up(["endurance"], dice) and m.endurance == before + rise and rise >= 1,
		"picking Endurance on a level up raises it")

	# Saves: kept; an older save rolls it, the same every time it loads, and a level up already rolled gets its roll.
	var copy := Combatant.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	_check(copy.endurance == m.endurance, "Endurance kept in a save")
	var old := m.to_dict()
	old.erase("endurance")
	old["level_rolls"] = {"max_hp": 2, "melee_skill": 1, "ranged_skill": 1, "melee_defense": 1, "ranged_defense": 2,
		"initiative": 3, "resolve": 2}
	old["level_ups"] = 1
	var first := Combatant.from_dict(old)
	var span: Array = GameData.endurance_range("woodcutter")
	_check(first.endurance >= int(span[0]) and first.endurance <= int(span[1]) and first.endurance == Combatant.from_dict(old).endurance,
		"an older save gets Endurance in its range, the same every time it loads")
	_check(first.level_rolls.has("endurance") and first.level_lessons.size() == 2
		and (first.level_lessons.has("endurance") or first.apply_level_up(["endurance"], dice)),
		"an older save's pending level up can pick Endurance")

	# The sheet's tooltip: the number, where it came from, what raises it.
	var dwarf := Combatant.create_recruit("rat_catcher", dice, "dwarf")
	var tip := CompanyScreen.endurance_tip(dwarf)
	_check(tip.contains(str(dwarf.endurance)) and tip.contains("80") and tip.contains("94") and tip.contains("+10"),
		"Endurance's tooltip gives the number, the background's range and the race's bonus")


## Step 19b: the gear's fatigue: every weapon and armor piece has one (accessories and natural weapons none), the
## heavier the more; the pool is Endurance less it, never below the floor; Initiative no longer loses anything to the
## gear; Broad back; flight; the item texts and the sheet's tooltip.
func _test_gear_fatigue() -> void:
	for id in GameData.WEAPONS:
		var w: Dictionary = GameData.WEAPONS[id]
		if w.get("natural", false):
			_check(not w.has("fatigue"), "%s: a natural weapon has no fatigue" % id)
		else:
			_check(int(w.get("fatigue", 0)) > 0, "%s: a weapon has fatigue" % id)
	for id in GameData.ARMORS:
		var a: Dictionary = GameData.ARMORS[id]
		_check(not a.has("weight"), "%s: no weight left (step 19b)" % id)
		_check(a.has("fatigue") == (a["slot"] != "accessory"), "%s: fatigue on everything but accessories" % id)
	var f := func(id: String) -> int: return int(GameData.item(id).get("fatigue", 0))
	_check(f.call("dagger") < f.call("sword") and f.call("sword") < f.call("hammer") and f.call("hammer") < f.call("greatsword"),
		"dagger < sword < war hammer < greatsword")
	_check(f.call("gambeson") < f.call("leather_armor") and f.call("leather_armor") < f.call("chainmail") and f.call("chainmail") < f.call("plate_armor"),
		"gambeson < leather < chainmail < plate")
	_check(f.call("buckler") < f.call("wooden_shield") and f.call("wooden_shield") < f.call("reinforced_shield"), "buckler < wooden < reinforced shield")

	# The pool, its floor and Initiative.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1919
	var m := Combatant.create_recruit("farmer", rng)
	m.skills = []
	m.equipment = {}
	m.set_gear("right_hand", "dagger")
	m.put_on_basic_pair()
	var light := m.max_fatigue()
	var init := m.current_initiative()
	_check(light == m.endurance - 2, "a dagger and trousers: the pool is Endurance less 2 (%d)" % light)
	m.set_gear("right_hand", "greatsword")
	m.set_gear("chest", "plate_armor")
	m.set_gear("head", "closed_helmet")
	m.set_gear("legs", "mail_chausses")
	_check(m.gear_fatigue() == 14 + 24 + 6 + 8 and m.max_fatigue() == maxi(GameData.MIN_FATIGUE_POOL, m.endurance - 52),
		"plate (33e: 24), closed helmet, chausses and a greatsword take 52 off the pool")
	_check(m.current_initiative() == init, "the heaviest gear takes nothing off Initiative")
	m.endurance = 60
	_check(m.max_fatigue() == GameData.MIN_FATIGUE_POOL, "the pool never goes below %d" % GameData.MIN_FATIGUE_POOL)
	m.endurance = 100
	m.skills = ["broad_back"]
	m.set_gear("feet", "sabatons")  # step 35a: a whole plate kit (Load 48), so Broad back works in full
	m.set_gear("hands", "plate_gauntlets")
	_check(m.armor_load() == 48 and m.fatigue_penalty() == m.gear_fatigue() - 12 and m.max_fatigue() == 100 - (m.gear_fatigue() - 12),
		"Broad back halves the plate's share (24 -> 12), in a whole plate kit (Load %d)" % m.armor_load())

	# Flight: the winged fly in leather (fatigue 6), not in chainmail.
	var bird := Combatant.create_recruit("hunter", rng, "winged")
	bird.set_gear("chest", "leather_armor")
	_check(bird.can_fly(), "the winged fly in leather")
	bird.set_gear("chest", "chainmail")
	_check(not bird.can_fly(), "but not in chainmail")
	_check(Combatant.create("swordsman", rng, false, "winged").gear("chest") == "leather_armor", "a winged swordsman swaps chainmail for leather")

	# The texts: items say their fatigue, the sheet's tooltip the pool.
	_check(GameData.item_summary("chainmail").contains("fatigue 12") and GameData.item_summary("sword").contains("fatigue 4")
		and GameData.item_summary("wooden_shield").contains("fatigue 6"), "armor, weapons and shields show their fatigue")
	_check(not GameData.item_summary("bite").contains("fatigue"), "a bite shows none")
	var tip := CompanyScreen.endurance_tip(m)
	_check(tip.contains(str(m.max_fatigue())) and tip.contains(str(m.fatigue_penalty())) and tip.contains("Broad back"),
		"the tooltip gives the pool, what the gear takes and Broad back's share")

	# The oldest saves still get their Initiative back by the old weights (version 1: no body armor or helmet saved).
	var old := Combatant.create("swordsman", rng, false).to_dict()
	for key in ["equipment", "body_id", "head_id", "shield_id"]:
		old.erase(key)
	old["weapon_id"] = "sword"
	old["class_id"] = "swordsman"
	var before := int(old["initiative"])
	var loaded := Combatant.from_dict(old)
	_check(loaded.initiative == before + 6 + 1 + 4, "a version 1 save gets back the old weight of its chainmail, helmet and shield (11)")


## Step 12e: background and race skills belong to their own, skills that raise a stat, and enough to draw from.
func _test_more_skills() -> void:
	for branch in GameData.SKILL_BRANCHES:
		var b: Dictionary = GameData.SKILL_BRANCHES[branch]
		if b.has("background"):
			_check(GameData.BACKGROUNDS.has(str(b["background"])) and b["group"] == "calling", "branch %s belongs to a real background" % branch)
		if b.has("race"):
			_check(GameData.RACES.has(str(b["race"])) and b["group"] == "heritage", "branch %s belongs to a real race" % branch)
	for id in GameData.BACKGROUNDS:
		_check(GameData.SKILL_BRANCHES.has("bg_" + id), "background %s has its own skills" % id)
		var bg_branches: Array = GameData.BACKGROUNDS[id].get("branches", [])
		for branch in bg_branches:
			_check(GameData.SKILL_BRANCHES.has(branch), "background %s suggests a real branch (%s)" % [id, branch])
	for race_id in ["human", "dwarf", "elf", "centaur", "winged"]:
		_check(GameData.SKILL_BRANCHES.has("race_" + race_id), "race %s has its own skills" % race_id)
		var chances: Dictionary = GameData.RACES[race_id].get("chance_traits", {})
		var fixed: Array = GameData.RACES[race_id].get("fixed_traits", [])
		_check(chances.size() + fixed.size() >= 3, "race %s has several race traits (%d)" % [race_id, chances.size() + fixed.size()])
	for id in GameData.SKILLS:
		for stat in GameData.SKILLS[id].get("stats", {}):
			_check(["max_hp", "max_ap"].has(stat), "skill %s raises a stat it can (%s)" % [id, stat])

	# Only their own: a dwarf farmer sees the farmer's and the dwarf's skills, not the hunter's or the elf's.
	var dice := RandomNumberGenerator.new()
	dice.seed = 41
	var m := Combatant.create_recruit("farmer", dice, "dwarf")
	m.level = 6
	m.skill_points = 5
	_check(m.branch_open("bg_farmer") and m.branch_open("race_dwarf") and m.branch_open("swords"), "a dwarf farmer: farmer, dwarf and basic branches")
	_check(not m.branch_open("bg_hunter") and not m.branch_open("race_elf"), "but no hunter or elf branches")
	_check(not m.can_learn_skill("downwind") and m.skill_block_reason("downwind").contains("another background"), "a hunter's skill is not theirs")
	var hp := m.max_hp
	_check(m.learn_skill("dawn_to_dusk") and m.learn_skill("stonefoot") and m.learn_skill("iron_constitution") and m.max_hp == hp,
		"their own skills, learned; since step 18g none of them is a bare number")
	# Step 18g: what these skills do to the sheet.
	m.traits = []
	var attack := m.melee_skill
	m.add_injury("test", "melee_skill", -10, 3.0)
	_check(m.melee_skill == attack - 5, "Iron constitution: an injury weighs half")
	m.tick_injuries(10.0)
	_check(m.melee_skill == attack, "and heals by as much as it took")
	m.skills = ["sack_hauler"]
	_check(m.fatigue_penalty() == maxi(0, m.gear_fatigue() - 5), "Sack-hauler: the gear takes 5 less, never below nothing")
	m.skills = ["slow_fire"]
	_check(m.catch_breath_recovery() == GameData.CATCH_BREATH_RECOVERY + 10, "Slow fire: 10 more with Catch breath")
	m.skills = ["adaptable"]
	m.prowess = {}
	_check(is_equal_approx(m.practice_mult("resolve"), 1.5), "Adaptable: half again the practice")
	m.skills = ["parting_shot"]
	m.set_gear("right_hand", "bow")
	_check(m.min_range() == 1, "Parting shot: a bow shoots right beside them")
	m.skills = []
	_check(m.min_range() == 2, "and not without it")
	for id in ["paid_by_the_head", "light_fingers", "iron_constitution", "adaptable"]:
		_check(Combatant.KIT_SKIPS.has(id), "no enemy learns %s" % id)
	for group in ["calling", "heritage"]:
		var seen := {}
		for id in GameData.SKILLS:
			if GameData.SKILL_BRANCHES[GameData.skill_branch(id)]["group"] == group:
				_check(not seen.has(GameData.SKILLS[id]["desc"]), "%s is like no other" % id)
				seen[GameData.SKILLS[id]["desc"]] = id
	m.set_gear("right_hand", "greatsword")
	m.skills.append("sweeping_blows")
	_check(m.branch_active("two_handed") and m.skill_mod("damage") == 2, "two-handed skills work with a greatsword")
	m.set_gear("right_hand", "sword")
	_check(not m.branch_active("two_handed") and m.skill_mod("damage") == 0, "and not with a sword")
	_test_second_weapon()
	# Step 18c: the hand left free, or the shield in it; never both, and never bare fists or a bow.
	m.set_gear("left_hand", "")
	_check(m.branch_active("duelist") and not m.branch_active("shields"), "a sword alone: the free hand's style")
	m.set_gear("left_hand", "wooden_shield")
	_check(not m.branch_active("duelist") and m.branch_active("shields") and m.branch_active("shield_and_steel"), "a sword and a shield: the two shield styles")
	m.set_gear("left_hand", "")
	for none in ["bow", "greatsword", "no_weapon"]:
		m.set_gear("right_hand", none)
		_check(not m.branch_active("duelist"), "no free hand with %s" % none)
	for ranged in ["bow", "crossbow"]:
		m.set_gear("right_hand", ranged)
		_check(GameData.is_two_handed(ranged) and not m.branch_active("two_handed") and m.branch_active(ranged + "s"),
			"a %s takes two hands but works its own branch, not the two-handed one" % ranged)

	# Enough to draw from: even the best-trained pool of 5 branches leaves most basic branches out (step 18a).
	var most := 0
	for id in GameData.BACKGROUNDS:
		most = maxi(most, int(GameData.BACKGROUNDS[id]["pool_branches"]))
	var basic := GameData.SKILL_BRANCHES.keys().filter(func(b): return not GameData.SKILL_BRANCHES[b].has("background") \
		and not GameData.SKILL_BRANCHES[b].has("race")).size()
	_check(basic > most * 2, "more basic branches (%d) than twice the largest pool (%d)" % [basic, most])


## Step 18d: a weapon in the left hand: who may, which ones, the stash, the sheet's buttons and the saves.
func _test_second_weapon() -> void:
	_new_campaign(18)
	var m: Combatant = Game.company[0]
	m.skills = []
	m.set_gear("right_hand", "sword")
	m.set_gear("left_hand", "wooden_shield")
	_check(not m.can_equip("axe", "left_hand") and not m.can_hold_second(), "no second weapon without the skill")
	m.skills = ["crossed_steel"]
	_check(m.can_hold_second() and m.can_equip("axe", "left_hand"), "any skill of Two weapons allows one")
	_check(["bow", "greatsword", "bite", "wooden_shield"].all(func(id): return not GameData.fits_left_hand(id)), "not a bow, nor one for two hands, nor fangs")
	Game.stash = ["axe", "greatsword"]
	_check(Game.equip_from_stash(m, 0, "left_hand") and m.gear("left_hand") == "axe" and Game.stash.has("wooden_shield") and not Game.stash.has("axe"),
		"the axe goes in the left hand, the shield to the stash")
	_check(m.has_two_weapons() and not m.has_shield() and m.shield_defense(false) == 0, "two weapons are no shield")
	_check(m.branch_active("two_weapons") and m.branch_active("axes") and m.branch_active("swords") and not m.branch_active("shields") and not m.branch_active("duelist"),
		"both weapons' branches work, and their style; not the shield's nor the free hand's")
	_check(m.gear_fatigue() >= 9, "and both weigh on the pool")
	# The saves: kept with the skill; without it (an older tree gives the points back) it waits in the stash.
	var again := Combatant.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	_check(again.gear("left_hand") == "axe", "a save keeps the second weapon")
	var d: Dictionary = JSON.parse_string(JSON.stringify(Game.to_save_dict()))
	d["company"][0]["skill_tree"] = 1
	var in_stash := Game.stash.size()
	_check(Game.apply_save_dict(d) and Game.company[0].gear("left_hand") == "" and Game.stash.has("axe") and Game.stash.size() == in_stash + 1,
		"the skill gone with an old tree, the axe is in the stash")
	m = Game.company[0]
	m.skills = ["crossed_steel"]
	m.set_gear("left_hand", "axe")
	var screen := CompanyScreen.new(0)
	add_child(screen)
	_check(_find_button(screen, "Left hand") != null, "the stash offers the left hand for a one-handed weapon")
	screen.free()
	Game.equip_from_stash(m, Game.stash.find("greatsword"))
	_check(m.gear("right_hand") == "greatsword" and m.gear("left_hand") == "" and Game.stash.count("axe") == 2, "a two-handed weapon sends both others to the stash")
	_check(not m.can_equip("axe", "left_hand"), "and leaves no hand for a second")


## Step 12d: each character's own skill pool: its size, what is always in it, the rules and saves.
## Step 43c: an animal grows by itself to level 11, with five points for its own branches, which nobody else has.
func _test_animals_grow() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 433
	var person := Combatant.create_recruit("hunter", dice)
	for kind in Pets.KINDS:
		var p := Pets.make(kind, dice)
		var before := {}
		for stat in Pets.GROWS[kind]:
			before[stat] = p.get(stat)
		var bite := p.weapon_damage()
		var hide := p.total_armor()
		var wage := p.wage
		_check(p.gain_xp(100, dice) == 1 and p.level == 2 and p.skill_points == 0 and p.level_ups == 0 and p.wage == wage, "%s: level 2, nothing to choose, no wage" % kind)
		_check(before.keys().all(func(s): return p.get(s) > before[s]) and p.hp == p.max_hp and p.total_armor() == hide + Pets.HIDE_RISE, "%s: its gifts have risen" % kind)
		p.gain_xp(150, dice)
		_check(p.level == 3 and p.skill_points == 1, "%s: a point at level 3" % kind)
		p.gain_xp(200, dice)
		_check(p.weapon_damage() == bite + Vector2i(1, 1), "%s: a harder bite at level 4" % kind)
		p.gain_xp(99999, dice)
		_check(p.level == Pets.MAX_LEVEL and p.skill_points == 5 and p.next_level_xp() == -1, "%s: level 11 and five points" % kind)
		var open := GameData.SKILL_BRANCHES.keys().filter(func(b): return p.branch_open(b))
		var tamed: bool = Pets.is_tamed(p)  # step 43d: nobody has drilled a wolf
		_check(open == (["pet_bond", "pet_" + kind] if tamed else ["pet_bond", "pet_drill", "pet_" + kind]), "%s learns from its branches (%s)" % [kind, open])
		_check(p.learnable_skills().size() == (10 if tamed else 15) and not p.can_learn_skill("dodge"), "%s: fifteen to choose from, ten for a tamed one" % kind)
		_check(open.all(func(b): return not person.branch_open(b)) and not Pets.make("caracal" if kind != "caracal" else "war_dog", dice).branch_open("pet_" + kind), "nobody else learns a %s's" % kind)
		var third := str(GameData.branch_skill("pet_" + kind, 6))
		_check(GameData.SKILL_ACTIONS.has(third) and not p.action_ids().has(third) and p.learn_skill(third) and p.action_ids().has(third), "%s: %s is an action once learned" % [kind, third])
		_check(Pets.knacks(p).any(func(k): return k[0] == GameData.action_name(third)) and Pets.action_text(third, p) != "", "%s: its page tells %s" % [kind, third])
		var again := Pets.from_dict(JSON.parse_string(JSON.stringify(p.to_dict())))
		_check(again.level == 11 and again.skill_points == 4 and again.skills == p.skills and again.weapon_damage() == p.weapon_damage(), "%s: saved as it has grown" % kind)
	# What works outside a battle: the leash's gifts doubled, the coat, the mood, the texts.
	for row in [["wolfhound", "at_their_stride", "current_initiative", Pets.QUICK], ["elkhound", "nose_to_the_wind", "sight", Pets.KEEN]]:
		var m := Combatant.create_recruit("farmer", dice)
		m.pet = Pets.make(row[0], dice)
		m.at_heel = true
		var was: int = m.call(row[2])
		var told := Pets.leash_text(row[0], m.pet)
		m.pet.skills.append(row[1])
		_check(m.call(row[2]) == was + row[3] and Pets.leash_text(row[0], m.pet) != told, "%s: twice the gift, and the text says so" % row[1])
	var hog := Pets.make("war_hog", dice)
	hog.trappings = {"coat": "mail_coat"}
	var in_mail := [hog.current_initiative(), hog.total_armor()]
	hog.skills.append("used_to_steel")
	_check(hog.current_initiative() == in_mail[0] + 14 and hog.total_armor() == in_mail[1] + roundi(38 * 0.25), "used to steel: no slower, and a quarter more")
	var glum := Combatant.create_recruit("farmer", dice)
	glum.traits = []
	glum.mood = 50
	glum.pet = Pets.make("war_dog", dice)
	_check(glum.change_mood(-8) == -8, "a blow to the mood")
	glum.pet.skills.append("eats_from_the_hand")
	_check(glum.change_mood(-8) == -4 and glum.change_mood(-1) == -1 and glum.change_mood(4) == 4, "half as bad with a dog at the hand")
	glum.pet.skill_points = 1
	_check(not glum.pet_pending(), "a point and no level for any skill: nothing pending")
	glum.pet.level = 3
	_check(glum.pet_pending(), "a skill to choose")
	# Asked for by its handler's player.
	var kept := Game.company
	Game.company = [glum] as Array[Combatant] if kept.is_typed() else [glum]
	var pick := str(glum.pet.learnable_skills()[0])
	_check(Requests.carry_out("learn", {"who": 0, "name": glum.display_name, "id": pick, "pet": true}) and glum.pet.has_skill(pick) and not glum.has_skill(pick), "learned through a request")
	Game.company = kept


func _test_skill_pool() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 52
	for id in GameData.BACKGROUNDS:
		var r := Combatant.create_recruit(id, dice, "dwarf")
		var count := int(GameData.BACKGROUNDS[id]["pool_branches"])
		var branches := r.pool_branches()
		_check(branches.size() == count, "a %s draws %d whole branches (%s)" % [id, count, branches])
		_check(branches.all(func(br): return GameData.branch_skills(br).all(func(s): return r.skill_pool.has(s))),
			"a %s's branches come whole" % id)
		_check(r.skill_pool.all(func(s): return r.branch_open(GameData.skill_branch(s))), "a %s's pool holds only skills open to them" % id)
		var own := GameData.SKILLS.keys().filter(func(s): return GameData.skill_branch(s) in ["bg_" + id, "race_dwarf"])
		_check(own.all(func(s): return r.skill_pool.has(s)), "a %s's pool always holds their background's and race's skills" % id)
		_check(r.skill_pool.filter(func(s): return GameData.skill_tier(s) == 1).size() >= count,
			"a %s has a choice at level 2" % id)
	# Two of the same background differ.
	var a := Combatant.create_recruit("farmer", dice)
	var b := Combatant.create_recruit("farmer", dice)
	_check(a.skill_pool != b.skill_pool, "two farmers draw different pools")
	# Suggested branches come up more often.
	var suggested := 0
	var others := 0
	for i in 800:
		var r := Combatant.create_recruit("hunter", dice)
		suggested += r.skill_pool.filter(func(s): return GameData.skill_branch(s) == "bows").size()
		others += r.skill_pool.filter(func(s): return GameData.skill_branch(s) == "maces").size()
	_check(suggested > others * 1.7, "a hunter's pool leans to bows, the branch it suggests (%d vs %d)" % [suggested, others])

	# Rules: only the pool, only the level.
	var m := Combatant.create_recruit("rat_catcher", dice)
	m.level = 6
	m.skill_points = 3
	var outside: String = GameData.SKILLS.keys().filter(func(s): return m.branch_open(GameData.skill_branch(s)) and not m.skill_pool.has(s))[0]
	_check(not m.can_learn_skill(outside) and m.skill_block_reason(outside) == "Not in their skill pool.", "a skill outside the pool cannot be learned")
	var third: Array = m.skill_pool.filter(func(s): return GameData.skill_tier(s) == 3)
	if not third.is_empty():
		_check(m.learn_skill(third[0]), "a tier-3 skill needs only the level, not the skills before it")
	m.level = 1
	var first: Array = m.skill_pool.filter(func(s): return GameData.skill_tier(s) == 1 and not m.has_skill(s))
	_check(not m.can_learn_skill(first[0]) and m.skill_block_reason(first[0]).contains("level 2"), "but the level still gates it")
	_check(m.missing_skills().all(func(s): return m.skill_pool.has(s)), "what is left to learn is their pool")

	# Saves: the pool kept; older saves draw one holding every skill already learned, the same each time; the old
	# "talents" and "talent_points" fields still load.
	var copy := Combatant.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	_check(copy.skill_pool == m.skill_pool and copy.skills == m.skills, "the pool and the skills kept in a save")
	var old := m.to_dict()
	old.erase("skill_pool")
	old["talents"] = ["sword_drills"] + old["skills"]
	old.erase("skills")
	old["talent_points"] = 2
	old.erase("skill_points")
	var first_load := Combatant.from_dict(old)
	_check(first_load.skills.has("sword_drills") and first_load.skill_points == 2, "an older save's talents and points load as skills")
	_check(first_load.skill_pool.has("sword_drills") and first_load.skill_pool == Combatant.from_dict(old).skill_pool,
		"an older save draws a pool, the same each time, holding what they learned")
	var kit := Combatant.create("raider", dice, true)
	_check(kit.skill_pool.is_empty() and kit.in_pool("sword_drills"), "kits have no pool and may learn any open skill")
	_test_skill_tree_reset()


## Step 18a: levels to 99, the points' rhythm, the veterans' rises, the reset of a save's skills on an older tree.
func _test_skill_tree_reset() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 1818
	# The XP table: as before to 11, then each level dearer than the last, to 99.
	_check(GameData.XP_FOR_LEVEL.size() == 100 and GameData.XP_FOR_LEVEL.slice(0, 12) == GameData.XP_FIRST_LEVELS,
		"the XP table runs to 99 and keeps the first eleven levels")
	var rising := true
	for l in range(3, 100):
		var step: int = GameData.XP_FOR_LEVEL[l] - GameData.XP_FOR_LEVEL[l - 1]
		var before: int = GameData.XP_FOR_LEVEL[l - 1] - GameData.XP_FOR_LEVEL[l - 2]
		rising = rising and step > before
	_check(rising and GameData.XP_FOR_LEVEL[12] - GameData.XP_FOR_LEVEL[11] == 650, "every level costs more than the last (650 to 12)")
	# The points: one a level to 11, then one every three: 10 by 11, 39 by 99.
	_check(GameData.skill_points_by(11) == 10 and GameData.skill_points_by(99) == 39, "10 points by level 11, 39 by 99")
	_check(not GameData.gives_skill_point(12) and not GameData.gives_skill_point(13) and GameData.gives_skill_point(14)
		and GameData.gives_skill_point(98) and not GameData.gives_skill_point(99), "after 11: levels 14, 17 ... 98")
	_check(GameData.next_point_level(11) == 14 and GameData.next_point_level(98) == -1, "the next point's level")
	# A veteran's level: every stat +1 (more with Prowess), no picks; the points as above.
	var m := Combatant.create_recruit("free_lance", dice)
	m.prowess = {"melee_skill": 3}
	m.gain_xp(GameData.XP_FOR_LEVEL[10] - m.xp, dice)
	_check(m.level == 10 and m.level_ups == 9 and m.skill_points == 9, "to level 10: nine picks, nine points")
	var before := {}
	for entry in GameData.LEVEL_UP_STATS:
		before[entry[0]] = int(m.get(entry[0]))
	m.gain_xp(GameData.XP_FOR_LEVEL[14] - m.xp, dice)
	_check(m.level == 14 and m.level_ups == 9 and m.skill_points == 11, "11 to 14: no picks, a point at 11 and at 14 (%d)" % m.skill_points)
	var each_rose := true
	for entry in GameData.LEVEL_UP_STATS:
		var rise := int(m.get(entry[0])) - int(before[entry[0]])
		var most := 16 if entry[0] == "melee_skill" else 4
		each_rose = each_rose and rise >= 4 and rise <= most
	_check(each_rose, "four veteran levels: every stat +1 each, Attack (★★★) 1 to 4 each")
	_check(m.veteran_rise_range("melee_skill") == Vector2i(1, 4) and m.veteran_rise_range("resolve") == Vector2i(1, 1)
		and m.last_veteran_rise.size() == GameData.LEVEL_UP_STATS.size(), "the veteran's rises by Prowess, the last one kept")
	_check(CompanyScreen.level_tip(m).contains("Next skill point at level 17") and CompanyScreen.level_tip(m).contains("veteran"),
		"the level's tooltip: the next point, the veteran")
	# Kits grow past 10 the same way.
	var chief := Combatant.create("raider", dice, true)
	chief.grow_to(12, [], dice)
	_check(chief.level == 12 and chief.xp == GameData.XP_FOR_LEVEL[12], "a kit grows to 12")

	# A save on an older tree: every point back, the sheet's skill effects undone, a new pool of whole branches.
	var r := Combatant.create_recruit("farmer", dice)
	r.level = 6
	r.skill_points = 5
	r.skill_pool.append("sturdy")
	r.learn_skill("sturdy")
	var hp_with := r.max_hp
	var saved := r.to_dict()
	_check(int(saved["skill_tree"]) == GameData.SKILL_TREE_VERSION and Combatant.from_dict(saved).skills == ["sturdy"],
		"a save on today's tree keeps the skills")
	saved.erase("skill_tree")
	var loaded := Combatant.from_dict(saved)
	_check(loaded.skills.is_empty() and loaded.skill_points == 5 and loaded.max_hp == hp_with - 10,
		"an older tree: the skill unlearned, its point back, its Health gone")
	_check(loaded.pool_branches().size() == int(GameData.BACKGROUNDS["farmer"]["pool_branches"])
		and Combatant.from_dict(saved).skill_pool == loaded.skill_pool, "a new pool of whole branches, the same each load")
	var guard := Combatant.create("raider", dice, true)
	guard.skills = ["sturdy"]
	var gd := guard.to_dict()
	gd.erase("skill_tree")
	_check(Combatant.from_dict(gd).skills == ["sturdy"], "kits keep their skills")
	# Step 18b: a save of the tree before it (version 2), with skills that are gone: every point comes back.
	var bowman := Combatant.create_recruit("hunter", dice)
	bowman.level = 7
	bowman.skill_points = 2
	bowman.skills = ["deadeye", "arcing_shot", "sturdy"]
	var bd := bowman.to_dict()
	bd["skills"] = ["deadeye", "impale", "parry", "sturdy"]
	bd["skill_tree"] = 2
	var back := Combatant.from_dict(bd)
	# Step 18f: Second wind's Health of before goes with its point.
	var tough := Combatant.create_recruit("farmer", dice)
	tough.skills = ["second_wind"]
	var td := tough.to_dict()
	td["skill_tree"] = 6
	td["max_hp"] = tough.max_hp + 10
	td["hp"] = tough.max_hp + 10
	var rested := Combatant.from_dict(td)
	_check(rested.skills.is_empty() and rested.max_hp == tough.max_hp and rested.hp == tough.max_hp and rested.skill_points == tough.skill_points + 1,
		"18f: Second wind's Health is taken back with its point")
	td["skill_tree"] = GameData.SKILL_TREE_VERSION
	_check(Combatant.from_dict(td).max_hp == tough.max_hp + 10, "only from a save of before")
	# Step 18g: a skill that is gone takes its Health with it too.
	td["skill_tree"] = 7
	td["skills"] = ["field_hand"]
	td["max_hp"] = tough.max_hp + 5
	var rested_too := Combatant.from_dict(td)
	_check(rested_too.max_hp == tough.max_hp and rested_too.skill_points == tough.skill_points + 1, "18g: Field hand's Health goes with its point")
	_check(back.skills.is_empty() and back.skill_points == 6, "18b: the points of skills that are gone come back too (%d)" % back.skill_points)


## Step 20d: what a fighter's lasting injuries take off a stat (a negative number, 0 if none).
func _scar_mod(c: Combatant, stat: String) -> int:
	var total := 0
	for id in c.scars:
		total += int(GameData.LASTING_INJURIES[id]["stats"].get(stat, 0))
	return total


## Step 25: a human man dressed in what Gemini has painted for him (gambeson, wool trousers, leather boots, helmet, the
## first hair look), with this weapon and (optionally) this in his left hand.
func _armed(weapon: String, left := "") -> Combatant:
	var c := Combatant.create("swordsman", RandomNumberGenerator.new(), false, "human")
	c.sex = "male"
	c.hair_look = 0
	c.set_gear("chest", "gambeson")
	c.set_gear("legs", "wool_trousers")
	c.set_gear("feet", "leather_boots")
	c.set_gear("head", "helmet")
	c.set_gear("right_hand", weapon)
	c.set_gear("left_hand", left)
	return c


## A dwarf man in everything his set draws as its own (step 25d): gambeson, wool trousers, leather boots, hood.
func _dwarf(weapon: String, left := "") -> Combatant:
	var c := Combatant.create("swordsman", RandomNumberGenerator.new(), false, "dwarf")
	c.sex = "male"
	c.hair_look = 0
	c.set_gear("chest", "gambeson")
	c.set_gear("legs", "wool_trousers")
	c.set_gear("feet", "leather_boots")
	c.set_gear("head", "hood")
	c.set_gear("right_hand", weapon)
	c.set_gear("left_hand", left)
	return c
