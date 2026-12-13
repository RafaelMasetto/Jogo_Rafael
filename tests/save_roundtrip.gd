extends Node
## Automated save and load test.
##
## Builds a "messy" campaign (days gone by, contract accepted, recruit hired,
## company traveling and wounded), saves, swaps it for another campaign, loads and checks
## that EVERYTHING came back the same. Also tests missing, corrupted and other-version saves,
## and an old save (version 5) whose Portuguese ids must come back in English.
##
## Run (uses a separate save folder, never the real saves):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/save_roundtrip.tscn

var _failures: Array = []
var _checks := 0


func _ready() -> void:
	SaveSystem.save_dir = "user://saves_teste"
	Loc.set_language("en", false)  # the checks read English texts
	for slot in SaveSystem.all_slots():
		SaveSystem.delete(slot)
	_run()
	_run_legacy_ids()
	_run_old_traits_home()
	_run_ui()
	for slot in SaveSystem.all_slots():
		SaveSystem.delete(slot)
	if _failures.is_empty():
		print("SAVE/LOAD TEST: PASSED (%d checks)" % _checks)
		get_tree().quit(0)
	else:
		print("SAVE/LOAD TEST: FAILED")
		for f in _failures:
			print("  - ", f)
		get_tree().quit(1)


func _check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(what)


func _snapshot() -> Dictionary:
	return Game.to_save_dict()


## First difference between two saves ("" if they are equal). Numbers are compared
## with a tolerance: Godot's JSON reader may change the last digit of a float.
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


func _run() -> void:
	# --- a campaign with a bit of everything
	Game.debug_seed = 42
	Game.new_campaign()
	var world := Game.world
	var town: Town = world.towns[0]
	Game.visit_town(town)
	_check(not town.recruits.is_empty(), "the starting town has recruits")
	_check(not town.contract_offers.is_empty(), "the starting town has contracts")
	_check(Game.accept_contract(town, 0), "a contract taken")
	Game.hire(town, 0)
	_check(Game.company.size() == 5, "hired a recruit")
	Game.advance_time(1.7, false)  # days go by: wages, healing, new warbands
	for p in world.parties:
		var party: EnemyParty = p
		party.update(0.3, world, world.player_pos, true, Game.rng)  # warbands moving
	world.player_path = world.find_path(world.player_pos, world.towns[1].cell)
	world.player_pos = world.travel(world.player_pos, world.player_path, 3.0)
	_check(not world.player_path.is_empty(), "the company is in the middle of a trip")
	var hurt: Combatant = Game.company[0]
	hurt.hp -= 7
	hurt.heal_buffer = 0.35
	Game.encounter_grace = 0.15
	# Step 20a-1: a worn piece worn, and a worn copy in the stash.
	hurt.set_gear("chest", "chainmail")
	hurt.set_wear("chest", 11)
	Game.stash_add("leather_armor", 5)

	var before := _snapshot()
	OS.delay_msec(40)  # so the save time comes after the autosave
	_check(Game.save_game("slot_2"), "save to slot 2")
	_check(SaveSystem.exists("slot_2"), "the slot 2 file exists")
	_check(SaveSystem.latest_slot() == "slot_2", "slot 2 is the most recent save")
	var meta := SaveSystem.info("slot_2")
	_check(str(meta.get("summary", "")).begins_with("Day %d" % Game.day()), "save summary: %s" % meta.get("summary", ""))
	_check(not FileAccess.file_exists(SaveSystem.slot_path("slot_2") + ".tmp"), "no temporary file left over")

	# What "chance" rolls after saving must repeat after loading.
	var rolls_after_save: Array = []
	for i in 5:
		rolls_after_save.append(Game.rng.randi())

	# --- swap for another campaign and load
	Game.debug_seed = 7
	Game.new_campaign()
	_check(_diff(before, _snapshot()) != "", "the other campaign is different")
	_check(Game.load_game("slot_2", false), "load slot 2")
	var difference := _diff(before, _snapshot())
	_check(difference == "", "loaded campaign identical to the saved one (%s)" % difference)

	var rolls_after_load: Array = []
	for i in 5:
		rolls_after_load.append(Game.rng.randi())
	_check(rolls_after_load == rolls_after_save, "the rolls continue from where they stopped")
	_check(Game.load_game("slot_2", false), "load slot 2 again")

	# --- the loaded world works (paths, warbands, contract)
	world = Game.world
	_check(not world.find_path(world.player_pos, world.towns[2].cell).is_empty(), "paths work after loading")
	_check(Game.contracts.size() == 1 and Game.contract_target_pos(Game.contracts[0]) != Vector2.INF, "the contract's target (warband or lair) exists")
	_check(Game.company[0].hp == Game.company[0].max_hp - 7, "the wounded one is still wounded")
	_check(Game.company[0].armor_wear == {"chest": 11} and Game.stash_entry_wear(Game.stash.find("leather_armor")) == 5, "worn armor stays worn, worn and in the stash (version 41)")
	_check(Game.company[0] is Combatant and Game.company[0].weapon().has("name"), "sheets rebuilt")
	var old_pos := world.player_pos
	world.player_pos = world.travel(world.player_pos, world.player_path, 2.0)
	_check(world.player_pos != old_pos, "the trip can go on")
	Game.advance_time(1.0, false)
	_check(Game.save_game("slot_1"), "save again after playing")

	# --- error cases: nothing may change in the current campaign
	var current := _snapshot()
	_check(not Game.load_game("slot_3", false), "an empty slot does not load")
	_write_raw("slot_3", "{ this is not json")
	_check(not Game.load_game("slot_3", false), "a corrupted save does not load")
	_write_raw("slot_3", JSON.stringify({"meta": {"version": 999}, "world": {}}))
	_check(not Game.load_game("slot_3", false), "a save from another version does not load")
	_write_raw("slot_3", JSON.stringify({"meta": {"version": SaveSystem.SAVE_VERSION}, "world": {"terrain": "AAAA"}}))
	_check(not Game.load_game("slot_3", false), "a save with a broken map does not load")
	_check(_diff(current, _snapshot()) == "", "the current campaign did not change with the errors")

	# --- does not save at the wrong time
	Game.pending_battle = {"party_id": 1}
	_check(not Game.save_game("slot_3"), "does not save during a battle")
	Game.pending_battle = {}
	Game.game_over = true
	_check(not Game.save_game("slot_3"), "does not save after game over")
	Game.game_over = false


## A version 5 save (from before the translation) comes back with English ids.
func _run_legacy_ids() -> void:
	var member := {"class_id": "espadachim", "race_id": "anao", "weapon_id": "espada", "body_id": "cota",
		"head_id": "elmo", "shield_id": "escudo", "talents": ["robusto"],
		"injuries": [{"id": "costelas", "stat": "max_hp", "amount": -8, "days_left": 3}]}
	var old_town := {"name": "Vila Pedrosa", "favored_race": "elfo", "market": ["arco"]}
	_write_raw("slot_3", JSON.stringify({"meta": {"version": 5}, "company": [member],
		"stash": ["machado", "capuz"], "world": {"towns": [old_town]}}))
	var data := SaveSystem.read("slot_3")
	var m: Dictionary = data.get("company", [{}])[0]
	var town: Dictionary = data.get("world", {}).get("towns", [{}])[0]
	_check(m.get("class_id") == "swordsman" and m.get("race_id") == "dwarf", "v5 save: class and race in English")
	_check([m.get("weapon_id"), m.get("body_id"), m.get("head_id"), m.get("shield_id")] == ["sword", "chainmail", "helmet", "wooden_shield"],
		"v5 save: gear in English")
	_check(m.get("talents") == ["sturdy"] and m.get("injuries", [{}])[0].get("id") == "broken_ribs", "v5 save: talents and injuries in English")
	_check(data.get("stash") == ["axe", "hood"], "v5 save: stash in English")
	_check(town.get("favored_race") == "elf" and town.get("market") == ["bow"] and town.get("name") == "Stonebury",
		"v5 save: town people, market and name in English")
	# Saves from before version 9 have no sex or hair look: men, with a look that stays the same.
	var old := Combatant.from_dict(m)
	var again := Combatant.from_dict(m)
	_check(old != null and old.sex == "male" and old.hair_look >= 0 and old.hair_look == again.hair_look,
		"old save: a man with a lasting hair look")
	# Before version 21 everyone had a class: the company's swordsman becomes a border veteran, stats kept.
	_check(old != null and old.background_id == "border_veteran" and old.kit_id == "" and old.title() == "Border veteran",
		"old save: a swordsman is now a border veteran (%s)" % (old.background_id if old else ""))
	var archer := Combatant.from_dict({"class_id": "archer", "weapon_id": "bow", "max_hp": 33, "hp": 30, "ranged_skill": 71})
	_check(archer != null and archer.background_id == "hunter" and archer.ranged_skill == 71 and archer.max_hp == 33,
		"old save: an archer is now a hunter, with the stats it had")
	var guard := Combatant.from_dict({"class_id": "caravan_guard", "weapon_id": "sword"})
	_check(guard != null and guard.kit_id == "caravan_guard" and guard.background_id == "border_veteran",
		"old save: an escort's guard keeps its kit")
	var woman := Combatant.create("spearman", RandomNumberGenerator.new(), false, "elf")
	woman.sex = "female"
	woman.hair_look = 3
	var back := Combatant.from_dict(JSON.parse_string(JSON.stringify(woman.to_dict())))
	_check(back.sex == "female" and back.hair_look == 3, "a woman and her hair look come back from the save")
	# Version 10: the skill tree's new skills come back from the save.
	woman.level = 6
	woman.skill_points = 1
	woman.skills = ["spear_drills", "keep_at_bay", "driven_point", "dodge"]
	var trained := Combatant.from_dict(JSON.parse_string(JSON.stringify(woman.to_dict())))
	_check(trained.skills == ["spear_drills", "keep_at_bay", "driven_point", "dodge"] and trained.skill_points == 1,
		"skill tree skills survive the save")
	_check(SaveSystem.SAVE_VERSION >= 10, "saves with the skill tree are version 10 or later")


## Opens the real map and uses the pause menu as the player would (Esc and buttons).
func _run_ui() -> void:
	Game.debug_seed = 42
	Game.new_campaign()
	SaveSystem.delete("slot_3")
	var map: WorldMap = (load("res://scenes/world_map.tscn") as PackedScene).instantiate()
	add_child(map)
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	var zoom_before: Vector2 = map.camera.zoom
	map._unhandled_input(wheel)
	if map.camera.zoom == zoom_before:  # already at the closest step: the other way
		wheel.button_index = MOUSE_BUTTON_WHEEL_DOWN
		map._unhandled_input(wheel)
	_check(map.camera.zoom != zoom_before, "the wheel zooms the map")
	map._on_escape()
	_check(map.hud.modal_kind == "pause" and map.modal_open, "Esc opens the pause menu")
	zoom_before = map.camera.zoom
	map._unhandled_input(wheel)
	_check(map.camera.zoom == zoom_before, "but not while a window is open (it scrolls the window only)")
	_check(_press(map.hud, "Save game"), "Save game button exists")
	_check(map.hud.modal_kind == "slots", "Save game opens the slot list")
	_check(_press(map.hud, "Save here"), "Save here button exists (slot 3 empty)")
	_check(SaveSystem.exists("slot_3"), "the button wrote slot 3")
	_check(_has_text(map.hud, "Game saved to slot 3."), "confirmation message shows up")
	_check(not _has_text(map.hud, "Save here"), "slot 3 now offers Overwrite")
	map._on_escape()
	_check(map.hud.modal_kind == "pause", "Esc goes back from the list to the menu")
	map._on_escape()
	_check(map.hud.modal_kind == "" and not map.modal_open, "Esc closes the menu")
	map._on_escape()
	_check(_press(map.hud, "Back to game  [Esc]") and not map.modal_open, "Back to game button closes the menu")
	# The map must keep working on the frame after "Main menu".
	map._on_escape()
	_check(_press(map.hud, "Main menu"), "Main menu button exists")
	_check(Game.world != null, "the campaign is only cleared after the scene change")
	map._process(0.016)
	map.queue_free()


## Presses the (visible) button with this text. Returns false if not found.
func _press(root: Node, text: String) -> bool:
	for node in root.find_children("*", "Button", true, false):
		var b: Button = node
		if b.text == text and b.is_visible_in_tree() and not b.disabled:
			b.pressed.emit()
			return true
	return false


func _has_text(root: Node, text: String) -> bool:
	for node in root.find_children("*", "", true, false):
		if (node is Label or node is Button) and node.text == text and node.is_visible_in_tree():
			return true
	return false


func _write_raw(slot: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(SaveSystem.save_dir)
	var f := FileAccess.open(SaveSystem.slot_path(slot), FileAccess.WRITE)
	f.store_string(text)
	f.close()


## Step 22a (version 31): a save of before knew nobody's home, so the company's people get the region they are in when
## it loads; a save of this version keeps a home it does not know as unknown.
func _run_old_traits_home() -> void:
	var data := Game.to_save_dict()
	data["meta"] = {"version": 30}
	for md in data["company"]:
		md["home_region"] = -1
	_check(Game.apply_save_dict(JSON.parse_string(JSON.stringify(data))), "a version 30 save loads")
	_check(not Game.company.is_empty() and Game.company.all(func(m): return m.home_region == Game.region_here()),
		"a version 30 save: everyone's home is where the company is")
	data["meta"] = {"version": SaveSystem.SAVE_VERSION}
	_check(Game.apply_save_dict(JSON.parse_string(JSON.stringify(data))), "a version 31 save loads")
	_check(Game.company.all(func(m): return m.home_region == -1), "a version 31 save: an unknown home stays unknown")
