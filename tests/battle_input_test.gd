extends Node
## The battle's keys and clicks, sent as real input events to a real battle (the standalone one):
## Tab and Shift+Tab pick targets even with a button focused, Enter strikes with the picked action (none picked:
## nothing), F1 and Esc open and close the key list, and a click on an enemy out of reach walks there and strikes
## (or asks first).
## Run: godot --headless --path . res://tests/battle_input_test.tscn

const BATTLE_SCENE := preload("res://scenes/battle.tscn")
## The AI plays the first round, so the lines close in and there are enemies to strike.
const SEED := 4

var _checks := 0
var _failures: Array = []
var _battle: Battle


func _ready() -> void:
	Loc.set_language("en", false)
	Engine.time_scale = 8.0
	Game.debug_seed = SEED
	Game.autoplay_rounds = 1
	BattleSettings.auto_end_turn = true  # not saved: only this run
	BattleSettings.anim_speed = 1.0
	_battle = BATTLE_SCENE.instantiate()
	add_child(_battle)
	await _test_keys()
	await _test_camera()
	_test_fog_in_battle()
	await _test_speed()
	_test_log()
	await _test_aiming()
	await _test_hit_effects()
	await _test_fatigue()
	await _test_four_abilities_fit()
	await _test_bag()
	await _test_ammo_shot()
	await _test_throw()
	await _test_spotted()
	await _test_lie_low()
	await _test_battle_tips()
	_test_tooltip_audit()
	_battle.queue_free()
	await get_tree().process_frame
	await _test_third_actions()
	await _test_fighting_styles()
	await _test_shared_mechanics()
	await _test_big_board()  # step 44b
	await _test_animals()  # step 43a
	await _test_on_their_own()  # step 44d
	await _test_breeds()  # step 43b
	await _test_peoples_own()  # step 43f
	await _test_taming()  # step 43d
	await _test_ambushed()
	await _test_camp_at_night()
	await _test_bridge()  # step 46a
	await _test_hut()  # step 46a
	await _test_placing()
	_check(is_equal_approx(Engine.time_scale, 8.0) and is_equal_approx(BattleUnit.time_factor, 1.0),
		"the battle over, the speed it began with comes back (%.1f)" % Engine.time_scale)
	if _failures.is_empty():
		print("BATTLE INPUT TEST: PASSED (%d checks)" % _checks)
	else:
		for f in _failures:
			print("FAIL: ", f)
		print("BATTLE INPUT TEST: FAILED (%d of %d checks)" % [_failures.size(), _checks])
	get_tree().quit(0 if _failures.is_empty() else 1)


func _check(condition: bool, what: String) -> void:
	_checks += 1
	if not condition:
		_failures.append(what)


## Waits (in real frames) until it is a player's turn with someone to strike, or the battle ends.
func _wait_for_player_turn() -> bool:
	for _i in 6000:
		await get_tree().process_frame
		if _battle.state == Battle.State.ENDED:
			return false
		if _battle.state == Battle.State.PLAYER_INPUT and not _battle.strike_targets(_battle.current).is_empty():
			return true
		if _battle.state == Battle.State.PLAYER_INPUT:
			_press(KEY_SPACE)  # nobody to strike yet: pass the turn
	return false


func _press(key: Key, shift := false) -> void:
	var down := InputEventKey.new()
	down.keycode = key
	down.physical_keycode = key
	down.pressed = true
	down.shift_pressed = shift
	get_viewport().push_input(down)
	var up := down.duplicate()
	up.pressed = false
	get_viewport().push_input(up)


func _test_keys() -> void:
	var ready := await _wait_for_player_turn()
	_check(ready, "a player's turn with an enemy to strike comes")
	if not ready:
		return
	var hud := _battle.hud
	var targets := _battle.strike_targets(_battle.current)

	# A button with focus (the last one clicked) must not swallow Tab or Enter.
	var focused := Button.new()
	hud.add_child(focused)
	focused.grab_focus()

	_press(KEY_TAB)
	_check(_battle._key_target == targets[0], "Tab picks the best target first")
	if targets.size() > 1:
		_press(KEY_TAB)
		_check(_battle._key_target == targets[1], "Tab again: the next one")
		_press(KEY_TAB, true)
		_check(_battle._key_target == targets[0], "Shift+Tab: back to the first")
	_press(KEY_TAB, true)
	_check(_battle._key_target == targets[-1], "Shift+Tab from the first wraps round to the last")
	_press(KEY_TAB)
	_check(_battle._key_target == targets[0], "and Tab wraps round to the first")
	_check(hud._tooltip.visible and hud._tooltip_label.text.contains(targets[0].data.display_name),
		"the picked enemy's tooltip shows, by it")

	_press(KEY_F1)
	_check(hud.is_sheet_open(), "F1 opens the key list")
	var help: Button = hud.find_child("HelpButton", true, false)
	_check(help != null, "the key list has a Help button")
	if help != null:  # step 39c
		help.pressed.emit()
		_check(hud.is_sheet_open() and Tips.TIPS.keys().all(func(id): return hud.find_child("HelpText_" + id, true, false) != null), "Help lists every tip in a battle too")
	_press(KEY_TAB)
	_check(_battle._key_target == targets[0], "with a window open, Tab does nothing")
	_press(KEY_ESCAPE)
	_check(not hud.is_sheet_open(), "Esc closes it")

	# Step 17a: the action first. With none picked, Enter and a click do nothing but say so.
	var target: BattleUnit = targets[0]
	var acting := _battle.current
	var ap := acting.ap
	acting.picked = ""
	_press(KEY_ENTER)
	_battle._on_board_click(target.cell)
	_check(_battle.state == Battle.State.PLAYER_INPUT and acting.ap == ap and hud._hint.text.contains("Pick an action first"),
		"with no action picked, Enter and a click on an enemy only say to pick one")
	_press(KEY_1)
	var plain: String = _battle.abilities_for(acting)[0]["id"]
	_check(Battle.is_plain(plain) and _battle.picked_action() == plain, "key 1 picks the weapon's own blow (%s)" % plain)
	_check(hud._ability_box.get_child(0).button_pressed, "its button shows it picked")
	# Enter strikes the picked enemy: at once, or after a walk, or a question first.
	var risky: bool = not _battle.can_attack(acting, target, acting.cell) \
		and not _battle.strike_plan(acting, target)["risk"]["threats"].is_empty()
	_press(KEY_ENTER)
	if risky:
		_check(hud.is_ask_open(), "Enter on a target behind a free attack asks first")
		_press(KEY_ESCAPE)
		_check(not hud.is_ask_open() and _battle.state == Battle.State.PLAYER_INPUT and acting.ap == ap,
			"Esc on the question: nothing happens")
	else:
		_check(_battle.state == Battle.State.BUSY, "Enter strikes the picked enemy")
		for _i in 3000:
			await get_tree().process_frame
			if _battle.state != Battle.State.BUSY or _battle.current != acting:
				break
		_check(acting.ap < ap or _battle.current != acting or not acting.is_alive(), "the blow was paid for")
		_check(acting.picked == plain, "the blow stays picked for the next one")
	focused.queue_free()


## Step 34b: Spotted! A fighter walking down a clear lane toward an enemy out of sight halts on the tile where it comes into
## sight, keeps the action points of the steps not taken, and the log names it. (The rest of both sides is set aside for
## the test, and the lane cleared of trees and rocks.)
func _test_spotted() -> void:
	var ready := await _wait_for_turn()
	_check(ready, "spotted: a player's turn comes")
	if not ready:
		return
	var b := _battle
	var mover := b.current
	var foe: BattleUnit = null
	for u in b.units:
		if u.team != mover.team and not u.data.is_object():
			foe = u
			break
	if foe == null or mover.team != GameData.TEAM_PLAYER:
		return
	var kept := b.units.duplicate()
	b.units = [mover, foe]
	var x := 12
	for y in b.grid.height:
		b.grid.blocked.erase(Vector2i(x, y))
		b.grid.obstacles.erase(Vector2i(x, y))
	var s := b.sight_of(mover)
	_place(mover, Vector2i(x, 1))
	_place(foe, Vector2i(x, 1 + s + 2))
	b.revealed.clear()  # seen striking earlier in the battle: not for this test
	b.refresh_fog()
	_check(not b.shown(foe), "spotted: the enemy starts out of sight (%d tiles off, sight %d)" % [s + 2, s])
	mover.ap = mover.data.max_ap
	mover.fatigue = 0
	mover.free_steps = 0
	var ap := mover.ap
	var path: Array = [Vector2i(x, 2), Vector2i(x, 3), Vector2i(x, 4), Vector2i(x, 5)]
	await b.perform_move(mover, path)
	_check(mover.cell == Vector2i(x, 3), "spotted: the move stops on the tile where the enemy comes into sight (%s)" % mover.cell)
	_check(mover.ap == ap - 2 * b.step_ap(mover), "spotted: the steps not taken keep their AP (%d of %d)" % [mover.ap, ap])
	_check(b.shown(foe) and foe.visible, "spotted: the enemy is now seen")
	_check(b.hud._log.get_parsed_text().contains("Spotted:"), "spotted: the log names who was spotted")
	# Walking on toward an enemy already in sight: no stop.
	await b.perform_move(mover, [Vector2i(x, 4)])
	_check(mover.cell == Vector2i(x, 4), "spotted: an enemy already in sight stops nobody")
	b.units = kept
	b.refresh_fog()

## Step 44b: a battle of sixty: a larger board, opened at half size with a step of the wheel each way; a click on the turn order and C move the view.
func _test_big_board() -> void:
	var kept := [Game.debug_enemy_faction, Game.debug_enemy_tier, Game.debug_seed, Game.debug_company_size, Game.debug_band_size]
	Game.debug_enemy_faction = "bandits"
	Game.debug_enemy_tier = 3
	Game.debug_seed = 44
	Game.debug_company_size = 30
	Game.debug_band_size = "even"
	var b: Battle = BATTLE_SCENE.instantiate()
	b.set_process(false)
	add_child(b)
	var small := _battle
	_battle = b
	_check(b.units.size() >= 58 and b.map_size == BattleGrid.size_for(b._debug_fighters(), Vector2i(24, 16)) and b.map_size.x > 24
		and b.grid.width == b.map_size.x and b.board_pixels() == Vector2(b.map_size) * BattleGrid.TILE, "big board: %d fighters on %s" % [b.units.size(), b.map_size])
	if b.fit_zoom < 0.45:
		_check(b.zoom_steps() == [b.fit_zoom, 0.5, 1.0] and b.zoom == 0.5 and b.close_up(), "big board: opened at half size (%s)" % [b.zoom_steps()])
		var at := b.view_rect.get_center()
		_mouse_button(MOUSE_BUTTON_WHEEL_DOWN, at, true)
		_check(is_equal_approx(b.zoom, b.fit_zoom) and not b.close_up(), "big board: the wheel down shows all of it")
		_check(b.board_to_screen(b.board_pixels()).x <= b.view_rect.end.x + 1.5 and b.board_to_screen(b.board_pixels()).y <= b.view_rect.end.y + 1.5, "big board: to its corners")
		_mouse_button(MOUSE_BUTTON_WHEEL_DOWN, at, true)
		_check(is_equal_approx(b.zoom, b.fit_zoom), "big board: and no farther")
		_mouse_button(MOUSE_BUTTON_WHEEL_UP, at, true)
		_check(b.zoom == 0.5, "big board: the wheel up, a step closer")
		_mouse_button(MOUSE_BUTTON_WHEEL_UP, at, true)
		_check(b.zoom == 1.0, "big board: and close up")
		_mouse_button(MOUSE_BUTTON_WHEEL_DOWN, at, true)
		var who: BattleUnit = b.units.filter(func(u): return u.is_company() and u != b.current)[-1]
		b.hud.queue_clicked.emit(who)
		for _i in 90:
			await get_tree().process_frame
		_check(b.cam_center.distance_to(b._clamp_center(who.position, b.zoom)) < 2.0, "big board: a click on the turn order brings the view to them")
		if b.current != null and b.shown(b.current):
			_press(KEY_C)
			for _i in 90:
				await get_tree().process_frame
			_check(b.cam_center.distance_to(b._clamp_center(b.current.position, b.zoom)) < 2.0, "big board: C, to whoever acts")
	_battle = small
	b.queue_free()
	await get_tree().process_frame
	Game.debug_enemy_faction = kept[0]
	Game.debug_enemy_tier = kept[1]
	Game.debug_seed = kept[2]
	Game.debug_company_size = kept[3]
	Game.debug_band_size = kept[4]


## Step 43a in a real battle: the animal loosed with its key and a click, commanded on its own turn, sent to fetch, called back; the panel's words.
func _test_animals() -> void:
	var kept := [Game.debug_enemy_faction, Game.debug_enemy_tier, Game.debug_seed, Game.autoplay_rounds]
	Game.debug_enemy_faction = "bandits"
	Game.debug_enemy_tier = 1
	Game.debug_seed = 43
	Game.autoplay_rounds = 0
	Game.debug_pets = ["war_dog", "war_dog", "war_dog", "war_dog", "war_dog"]
	var b: Battle = BATTLE_SCENE.instantiate()
	add_child(b)
	_battle = b
	for _i in 12:
		if not await _wait_for_turn() or b.current.leashed != null:
			break
		_press(KEY_SPACE)
		await get_tree().process_frame
	var h := b.current
	_check(h.leashed != null and b.hud._stance_text(h).contains("at their heel"), "animals: a handler's turn, and the panel names the dog")
	if h.leashed == null:
		return
	var index := -1
	var list: Array = b.abilities_for(h)
	for i in list.size():
		if list[i]["id"] == "unleash":
			index = i
	_check(index >= 0, "animals: an action to loose it")
	var ap := h.ap
	_press(KEY_1 + index)
	_check(b.picked_action() == "unleash", "animals: its key picks the action")
	var to: Vector2i = b.pick_cells(h, "unleash")[0]
	b._on_board_click(to)
	await _idle()
	var dog := h.pet_unit
	_check(dog != null and b.units.has(dog) and dog.cell == to and h.ap == ap - 3, "animals: a click looses it there, for 3 AP")
	_check(not b.turn_queue.has(dog), "animals: it acts from the next round")
	for _i in 60:
		if not await _wait_for_turn() or b.current == dog:
			break
		_press(KEY_SPACE)
		await get_tree().process_frame
	_check(b.current == dog and b.state == Battle.State.PLAYER_INPUT, "animals: and then its turn is the player's")
	if b.current == dog:
		_check(b.hud._stance_text(dog).contains("Led by %s" % h.data.display_name), "animals: the panel says whose it is")
		var foe: BattleUnit = b.units.filter(func(u): return u.team != dog.team and not u.data.is_object())[0]
		var free: Array = b.mech.loose_cells(dog)
		foe.data.hp = 0
		await b._kill_unit(foe, dog)
		b.mech.fallen[-1]["cell"] = free[0]
		var weapon: String = foe.data.gear("right_hand")
		h.data.bag = []
		dog.ap = dog.data.max_ap
		dog.moved = false
		_check(b.pick_cells(dog, "fetch").has(free[0]), "animals: a fallen enemy within its run (%s)" % b.ability_block_reason(dog, "fetch"))
		var home := dog.cell
		await b.use_ability(dog, "fetch", null, free[0])
		_check(h.data.bag.size() == 1 and h.data.bag[0]["id"] == weapon and dog.cell == home and dog.ap == dog.data.max_ap - 4, "animals: brought to the bag, and the dog back where it was (%s)" % [h.data.bag])
		_check(b.pick_cells(dog, "fetch").is_empty(), "animals: once")
		dog.cell = h.cell + Vector2i(1, 0)
		h.ap = h.data.max_ap
		_check(b.ability_targets(h, "call_to_heel") == [dog], "animals: beside its handler it can be called back")
		b.mech.call_to_heel(h)
		_check(not b.units.has(dog) and not dog.visible and h.leashed == dog.data, "animals: off the field")
	b.queue_free()
	await get_tree().process_frame
	Engine.time_scale = 8.0
	Game.debug_pets = []
	Game.debug_enemy_faction = kept[0]
	Game.debug_enemy_tier = kept[1]
	Game.debug_seed = kept[2]
	Game.autoplay_rounds = kept[3]


## Step 43d in a real battle: a noose thrown with its key and a click, and a half-wild wolf's turn.
func _test_taming() -> void:
	var kept := [Game.debug_enemy_faction, Game.debug_enemy_tier, Game.debug_seed, Game.autoplay_rounds]
	Game.debug_enemy_faction = "wolves"
	Game.debug_enemy_tier = 0
	Game.debug_seed = 45
	Game.autoplay_rounds = 0
	Game.debug_cage = true
	Game.debug_pets = ["tame_wolf", "tame_wolf", "tame_wolf", "tame_wolf", "tame_wolf"]
	var b: Battle = BATTLE_SCENE.instantiate()
	add_child(b)
	_battle = b
	for _i in 12:  # the hunter is the one who knows how
		if not await _wait_for_turn() or Taming.is_tamer(b.current.data):
			break
		_press(KEY_SPACE)
		await get_tree().process_frame
	var h := b.current
	_check(h != null and Taming.is_tamer(h.data) and b.actions_of(h).has("noose"), "taming: a hunter with the catch-pole")
	var prey: BattleUnit = b.units.filter(func(u): return u.team == GameData.TEAM_ENEMY and u.is_alive())[0]
	var beside: Array = b.mech.loose_cells(h).filter(func(c): return BattleGrid.manhattan(c, h.cell) == 1)
	prey.cell = beside[0]
	prey.position = b.grid.cell_to_world(prey.cell)
	prey.data.hp = 4
	prey.netted = true
	b.refresh_fog()
	h.data.level = 30
	h.ap = 9
	var index := -1
	var list: Array = b.abilities_for(h)
	for i in list.size():
		if list[i]["id"] == "noose":
			index = i
	_check(index >= 0 and str(list[index]["desc"]).contains("cage"), "taming: an action that says what it takes")
	var before := b.units.size()
	for seed_value in 100:
		b.rng.seed = seed_value
		if b.rng.randi_range(1, 100) <= Taming.NOOSE_MOST:
			b.rng.seed = seed_value
			break
	b._order({"do": "use", "id": "noose", "target": prey.number})
	await _idle()
	_check(b.caught == prey.data and b.units.size() == before - 1 and not prey.visible and h.ap == 4, "taming: caught alive, for 5 AP")
	# Its handler's own wolf, badly hurt: the turn is its own.
	if h.leashed == null:
		var other: Array = b.units.filter(func(u): return u.leashed != null)
		h = other[0]
	b.mech.unleash(h, b.mech.loose_cells(h)[0])
	var wolf := h.pet_unit
	wolf.data.hp = 3
	wolf.data.resolve = -200
	var asked := false
	for i in 60:
		if not await _wait_for_turn() or b.state == Battle.State.ENDED:
			break
		if wolf.acted_round >= 0 and wolf.acted_round == b.round_number:
			break
		asked = asked or b.current == wolf
		for seed_value in 100:  # whoever comes next, the dice say it forgets itself
			b.rng.seed = seed_value
			if b.rng.randi_range(1, 100) > 5:
				b.rng.seed = seed_value
				break
		_press(KEY_SPACE)
		await get_tree().process_frame
	_check(not asked or not wolf.is_alive(), "taming: a wolf gone wild asks nobody for orders")
	b.queue_free()
	await get_tree().process_frame
	Engine.time_scale = 8.0
	Game.debug_pets = []
	Game.debug_cage = false
	Game.debug_enemy_faction = kept[0]
	Game.debug_enemy_tier = kept[1]
	Game.debug_seed = kept[2]
	Game.autoplay_rounds = kept[3]


## Step 44d in a real battle: a turn, one fighter, or everybody handed to the AI and taken back; each turn of theirs is one order.
func _test_on_their_own() -> void:
	var kept := [Game.debug_enemy_faction, Game.debug_enemy_tier, Game.debug_seed, Game.autoplay_rounds]
	Game.debug_enemy_faction = "bandits"
	Game.debug_enemy_tier = 1
	Game.debug_seed = 44
	Game.autoplay_rounds = 0
	Game.debug_pets = ["war_dog"]
	var b: Battle = BATTLE_SCENE.instantiate()
	b.keep_record = true
	add_child(b)
	_battle = b
	_check(await _wait_for_turn(), "own: a player's turn")
	var u := b.current
	var orders := b.record.orders.size()
	_press(KEY_O)
	_check(b.hud.is_dialog_open() and b.hud.find_child("Own_turn", true, false) != null and b.hud.find_child("Own_all", true, false) != null
		and b.hud.find_child("Own_back", true, false) == null, "own: O asks who")
	(b.hud.find_child("Own_turn", true, false) as Button).pressed.emit()
	_check(b.record.orders.size() == orders + 1 and b.record.orders[-1] == {"do": "auto", "unit": u.number} and not b.hud.is_dialog_open(), "own: this turn: one order")
	_check(b.on_own.is_empty() and not b.my_turn(), "own: nothing kept, and the AI is at it")
	await _idle()
	_check(b.current != u and b.state == Battle.State.PLAYER_INPUT, "own: its turn over, the next one is the player's")
	# One of them until taken back.
	var one := b.current
	b._on_own_chosen("one")
	_check(b.on_their_own(one) and b.hud._some_on_own and b.hud._stance_text(one).contains("On their own"), "own: until taken back, said on the panel")
	var round := b.round_number
	var asked := {}
	for _i in 4000:
		await get_tree().process_frame
		if b.state == Battle.State.ENDED or b.round_number > round + 1:
			break
		if b.state == Battle.State.PLAYER_INPUT and not b.on_their_own(b.current):
			asked[b.current] = true
			_press(KEY_SPACE)
	_check(not asked.has(one) and asked.size() >= 3, "own: never asked for an order, the others are (%d)" % asked.size())
	_check(b.record.orders.filter(func(o): return o["do"] == "auto" and o["unit"] == one.number).size() >= 2, "own: an order each turn, for the record")
	# An animal does as its handler.
	var led: Array = b.units.filter(func(x): return x.leashed != null)
	if not led.is_empty():
		b.on_own.clear()
		b.on_own[led[0]] = true
		b.mech.unleash(led[0], b.mech.loose_cells(led[0])[0])
		_check(b.on_their_own(led[0].pet_unit), "own: and their dog with them")
	# Everybody; then O takes them back while others act.
	if await _wait_for_turn():
		b._on_own_chosen("all")
		_check(b._my_fighters().all(b.on_their_own), "own: everybody")
		for _i in 30:
			await get_tree().process_frame
		if b.state != Battle.State.ENDED:
			_check(b.hud.find_child("OnTheirOwn", true, false).disabled == false and b.hud.find_child("OwnMark", true, false) != null, "own: marked in the turn order, the button still there")
			for _i in 600:
				if b.state == Battle.State.BUSY:
					break
				await get_tree().process_frame
			_press(KEY_O)
			_check(b.on_own.is_empty() and not b.hud._some_on_own, "own: O while others act takes them all back")
			_check(await _wait_for_turn() or b.state == Battle.State.ENDED, "own: and the player is asked again")
	_check(b.order_refusal({"do": "auto", "unit": 999}) != "", "own: refused for whoever does not act")
	b.queue_free()
	await get_tree().process_frame
	Engine.time_scale = 8.0
	Game.debug_pets = []
	Game.debug_enemy_faction = kept[0]
	Game.debug_enemy_tier = kept[1]
	Game.debug_seed = kept[2]
	Game.autoplay_rounds = kept[3]


## Step 43f in a real battle, through the actions themselves: the badger, the white hound, the eagle and the pair of coursers.
func _test_peoples_own() -> void:
	var kept := [Game.debug_enemy_faction, Game.debug_enemy_tier, Game.debug_seed, Game.autoplay_rounds]
	Game.debug_enemy_faction = "bandits"
	Game.debug_enemy_tier = 2
	Game.debug_seed = 46
	Game.autoplay_rounds = 0
	Game.debug_no_fog = true
	Game.debug_pets = ["mine_badger", "white_hound", "hunting_eagle", "coursers"]
	var b: Battle = BATTLE_SCENE.instantiate()
	add_child(b)
	_battle = b
	_check(await _wait_for_turn(), "peoples: a turn comes")
	for x in range(6, 19):
		for y in range(2, 14):
			for d in [b.grid.blocked, b.grid.obstacles]:
				d.erase(Vector2i(x, y))
			b.grid.terrain[Vector2i(x, y)] = "grass"
	var corner := 0
	for u in b.units:
		_place(u, Vector2i(corner % b.grid.width, 0 if corner < b.grid.width else b.grid.height - 1))
		corner += 2
	var led: Array = b.units.filter(func(u): return u.leashed != null)
	var foes: Array = b.units.filter(func(u): return u.team == GameData.TEAM_ENEMY and not u.data.weapon()["ranged"])
	_check(led.size() == 4 and foes.size() >= 2, "peoples: four led, and enemies to try them on")
	for e in foes:
		e.data.max_hp = 500
		e.data.hp = 500
		e.data.skills = []
		e.data.traits = []
	var foe: BattleUnit = foes[0]
	var other: BattleUnit = foes[1]
	var hits := func(u: BattleUnit, target: BattleUnit, ranged := false) -> Dictionary:
		var out := {}
		for line in b.mech.animal_hits(u, target, u.cell, ranged):
			out[line[0]] = line[1]
		return out
	# On the leash, one by one; then loosed.
	var by := {}
	for h in led:
		var kind: String = h.data.pet.kit_id
		h.data.race_id = "human"
		var resolve: int = h.data.current_resolve()
		var steps := b.turn_free_steps(h)
		_place(h, Vector2i(7, 3 + by.size() * 3))
		foe.from_hiding = true
		var surprised := b.from_hiding(foe, h)
		foe.from_hiding = false
		b.mech.unleash(h, b.mech.loose_cells(h)[0])
		by[kind] = [h, h.pet_unit]
		h.pet_unit.data.max_hp = 200
		h.pet_unit.data.hp = 200
		_check(h.data.current_resolve() == resolve - (Pets.CALM if kind == "white_hound" else 0), "peoples: %s, and Resolve" % kind)
		_check(b.turn_free_steps(h) == steps - (Pets.START if kind == "coursers" else 0), "peoples: %s, and a free tile" % kind)
		_check(surprised == (kind != "mine_badger"), "peoples: %s, and a blow from hiding" % kind)
	var ready := func(u: BattleUnit) -> void:
		u.ap = 9
		u.cooldowns = {}
		u.fatigue = 0
	# The badger: under everybody, gone to ground, its skin, the straps.
	var pet: BattleUnit = by["mine_badger"][1]
	_place(pet, Vector2i(9, 4))
	_place(foe, Vector2i(12, 4))
	_place(other, Vector2i(18, 13))
	ready.call(pet)
	await b.use_ability(pet, "come_up_under", foe)
	_check(BattleGrid.manhattan(pet.cell, foe.cell) == 1 and pet.visible and pet.modulate.a > 0.9, "peoples: up from below, beside him")
	ready.call(pet)
	await b.use_ability(pet, "go_to_ground")
	var bow: BattleUnit = b.units.filter(func(u): return u.team == GameData.TEAM_ENEMY and u.data.weapon()["ranged"])[0]
	_check(pet.stance() == "go_to_ground" and b.hit_chance(bow, pet, bow.cell) == 0 and hits.call(foe, pet)["go_to_ground"] == -GameData.EARTH_LESS and b.hud._stance_text(pet).contains("Gone to ground"), "peoples: gone to ground")
	pet.clear_stances()
	_check(not pet.earthed, "peoples: ... until its next turn")
	await _until(func(): await b._resolve_attack(foe, pet), func(): return pet.skin_count > 0)
	_check(pet.skin_round == b.round_number and pet.skin_count == 1, "peoples: it turns in its skin, once a round")
	foe.data.set_gear("chest", "chainmail")
	foe.armor_lost = 0
	var whole := [foe.body_now(), foe.data.hp]
	pet.data.skills.append("rip_the_straps")
	await _until(func():
		ready.call(pet)
		whole[1] = foe.data.hp
		await b.use_ability(pet, "rip_the_straps", foe), func(): return foe.body_now() < whole[0])
	_check(whole[0] - foe.body_now() >= mini(whole[0], 24) and foe.data.hp == whole[1], "peoples: the straps: armor gone, and no wound")
	_place(pet, Vector2i(2, 13))
	# The white hound: no free attack on it; the far cry, somebody led astray, the third cry.
	pet = by["white_hound"][1]
	_place(pet, Vector2i(10, 7))
	_place(foe, Vector2i(11, 7))
	_check(b.zoc_threats(pet, pet.cell).is_empty() and not b.ability_targets(pet, "far_cry").has(foe), "peoples: it treads on nothing; too near to hear it from far away")
	_place(foe, Vector2i(15, 7))
	_check(b.ability_targets(pet, "far_cry").has(foe) and b.mech.voice_nerve(pet, foe, true) == GameData.NERVE_BONUS - GameData.FAR_CRY_TILE, "peoples: five tiles, one harder")
	_check(b.mech.astray_way(pet, foe).size() == GameData.ASTRAY_TILES and b.ability_targets(pet, "lead_astray").has(foe), "peoples: two tiles to follow it")
	await _until(func():
		ready.call(pet)
		foe.set_morale(GameData.Morale.STEADY)
		_place(foe, Vector2i(15, 7))
		await b.use_ability(pet, "lead_astray", foe), func(): return foe.cell != Vector2i(15, 7))
	_check(BattleGrid.manhattan(foe.cell, pet.cell) == 3, "peoples: led astray, two tiles nearer")
	pet.data.skills.append("the_third_cry")
	_check(not b.ability_targets(pet, "the_third_cry").has(foe), "peoples: nobody shaken")
	foe.set_morale(GameData.Morale.SHAKEN)
	ready.call(pet)
	await b.use_ability(pet, "the_third_cry", foe)
	_check(foe.frozen, "peoples: the third cry")
	foe.frozen = false
	foe.set_morale(GameData.Morale.STEADY)
	_place(pet, Vector2i(4, 13))
	# The eagle: it flies, stoops from three tiles or more, and its wings.
	pet = by["hunting_eagle"][1]
	_place(pet, Vector2i(9, 9))
	_place(foe, Vector2i(11, 9))
	_check(pet.data.can_fly() and not b.ability_targets(pet, "stoop").has(foe) and hits.call(foe, pet)["on_the_wing"] == -GameData.WING_LESS, "peoples: on the wing; too low to stoop")
	_place(foe, Vector2i(14, 9))
	ready.call(pet)
	await b.use_ability(pet, "stoop", foe)
	_check(BattleGrid.manhattan(pet.cell, foe.cell) == 2, "peoples: out of the sky, and up again")
	_place(pet, Vector2i(13, 9))
	pet.data.skills.append("beats_about")
	await _until(func():
		ready.call(pet)
		await b.use_ability(pet, "wings_in_the_face", foe), func(): return foe.winged)
	_check(foe.winged and not b.exerts_zoc(foe) and hits.call(foe, pet)["beats_about"] == -GameData.BEATEN_LESS and b.hud._stance_text(foe).contains("Wings"), "peoples: wings in the face: no free attack from him")
	pet.data.skills.append("drop_a_stone")
	ready.call(pet)
	var had: int = foe.data.hp
	var owed: int = foe.ap_penalty
	await b.use_ability(pet, "drop_a_stone", foe)
	_check(had - foe.data.hp >= GameData.STONE_DAMAGE.x and had - foe.data.hp <= GameData.STONE_DAMAGE.y and foe.ap_penalty == owed + GameData.STONE_AP, "peoples: a stone, no roll")
	_place(pet, Vector2i(6, 13))
	# The coursers: two bites, one each, between them, the pace.
	pet = by["coursers"][1]
	_place(pet, Vector2i(10, 11))
	_place(foe, Vector2i(11, 11))
	_check(b.mech.both_bite(pet) and b.following_odds(pet, foe, "bite").size() == 2, "peoples: two of them")
	pet.data.hp = 90
	_check(not b.mech.both_bite(pet), "peoples: one hangs back below half")
	pet.data.skills.append("littermates")
	_check(b.mech.both_bite(pet), "peoples: ... not of littermates")
	_check(b.ability_targets(pet, "one_each").is_empty(), "peoples: one each takes two")
	_place(other, Vector2i(10, 9))
	_check(b.mech.other_mark(pet, foe) == other, "peoples: the second, two tiles off")
	had = foe.data.hp + other.data.hp
	await _until(func():
		ready.call(pet)
		await b.use_ability(pet, "one_each", foe), func(): return foe.data.hp + other.data.hp < had)
	_check(foe.data.hp + other.data.hp < had, "peoples: one each")
	ready.call(pet)
	await b.use_ability(pet, "between_them", foe)
	var man: BattleUnit = by["coursers"][0]
	_check(foe.between and hits.call(man, foe)["between_them"] == GameData.BETWEEN_HIT and not hits.call(pet, foe).has("between_them") and not hits.call(man, foe, true).has("between_them"), "peoples: between them, for everybody else's blows")
	pet.data.skills.append("set_the_pace")
	_place(man, Vector2i(10, 12))
	ready.call(pet)
	var easy := b.turn_free_steps(man)
	await b.use_ability(pet, "set_the_pace", man)
	_check(b.turn_free_steps(man) == easy + GameData.PACE_TILES, "peoples: three light steps")
	# Led by its own people.
	var nerve := b.mech.nerve_of(pet)
	_check(not hits.call(pet, foe).has("own_people"), "peoples: a man's coursers")
	man.data.race_id = "centaur"
	_check(hits.call(pet, foe)["own_people"] == GameData.OWN_PEOPLE_HIT and b.mech.nerve_of(pet) == nerve + GameData.OWN_PEOPLE_RESOLVE, "peoples: a centaur's do better")
	# Step 45a: war shoes: whoever a centaur's Trample pushes is off balance.
	man.data.skills.append("trample")
	man.data.set_gear("hooves", "war_shoes")
	_place(man, Vector2i(12, 6))
	_place(foe, Vector2i(13, 6))
	for u in b.units:
		if u != man and u != foe and u.cell.y >= 5 and u.cell.y <= 7:
			_place(u, Vector2i(u.cell.x, 13))
	foe.data.set_gear("hooves", "")
	foe.heels = false
	man.trampled = false
	man.steps_taken = GameData.TRAMPLE_TILES
	owed = foe.ap_penalty
	await b._origin_on_hit(man, foe, false, false)
	_check(man.trampled and foe.cell == Vector2i(14, 6) and foe.ap_penalty == owed + GameData.SWEEP_AP, "war shoes: trampled, pushed and off balance")
	b.queue_free()
	await get_tree().process_frame
	Game.debug_pets = []
	Game.debug_no_fog = false
	Game.debug_enemy_faction = kept[0]
	Game.debug_enemy_tier = kept[1]
	Game.debug_seed = kept[2]
	Game.autoplay_rounds = kept[3]


## Step 43b in a real battle, through the actions themselves: a sheepdog's watch and the bite that answers a blow, an elkhound's bay, a caracal's claws in an
## archer's hand, a hog's gap in a line.
func _test_breeds() -> void:
	var kept := [Game.debug_enemy_faction, Game.debug_enemy_tier, Game.debug_seed, Game.autoplay_rounds]
	Game.debug_enemy_faction = "bandits"
	Game.debug_enemy_tier = 2
	Game.debug_seed = 45
	Game.autoplay_rounds = 0
	Game.debug_no_fog = true
	Game.debug_pets = ["steppe_sheepdog", "war_hog", "caracal"]
	var b: Battle = BATTLE_SCENE.instantiate()
	add_child(b)
	_battle = b
	_check(await _wait_for_turn(), "breeds: a turn comes")
	var led: Array = b.units.filter(func(u): return u.leashed != null)
	_check(led.size() == 3, "breeds: three led")
	for x in range(8, 17):  # a clear meadow for them
		for y in range(3, 13):
			for d in [b.grid.blocked, b.grid.obstacles]:
				d.erase(Vector2i(x, y))
			b.grid.terrain[Vector2i(x, y)] = "grass"
	var corner := 0
	for u in b.units:
		_place(u, Vector2i(corner % b.grid.width, 0 if corner < b.grid.width else b.grid.height - 1))
		corner += 2
	var foes: Array = b.units.filter(func(u): return u.team == GameData.TEAM_ENEMY and not u.data.weapon()["ranged"])
	var by := func(kind: String) -> Array:
		for h in led:
			if h.data.pet.kit_id == kind:
				if h.pet_unit == null:
					_place(h, Vector2i(10, 6))
					b.mech.unleash(h, b.mech.loose_cells(h)[0])
				h.pet_unit.ap = 9
				h.pet_unit.fatigue = 0
				h.pet_unit.cooldowns = {}
				return [h, h.pet_unit]
		return []
	# The watch: struck by hand, whoever did it is bitten at once.
	var pair: Array = by.call("steppe_sheepdog")
	_place(pair[1], Vector2i(9, 6))
	_place(foes[0], Vector2i(11, 6))
	pair[0].data.hp = pair[0].data.max_hp
	await b.use_ability(pair[1], "watch_over", pair[0])
	_check(pair[1].watching == pair[0] and b.hud._stance_text(pair[1]).contains("Watches over"), "breeds: on watch, and the panel says so")
	foes[0].data.max_hp = 500
	foes[0].data.hp = 500
	await b._resolve_attack(foes[0], pair[0])
	_check(pair[1].watching == null and BattleGrid.manhattan(pair[1].cell, foes[0].cell) == 1, "breeds: it is at his side (%s, he is at %s)" % [pair[1].cell, foes[0].cell])
	await b._resolve_attack(foes[0], pair[0])
	_check(pair[1].watching == null, "breeds: once")
	_place(pair[0], Vector2i(2, 5))
	_place(pair[1], Vector2i(2, 7))
	# The hog: a line of three, and the middle one moved out of it.
	pair = by.call("war_hog")
	_place(pair[0], Vector2i(2, 9))
	_place(pair[1], Vector2i(12, 8))
	for i in 3:
		foes[i].data.max_hp = 500
		foes[i].data.hp = 500
		_place(foes[i], Vector2i(13, 7 + i))
	await _until(func():
		pair[1].ap = 9
		pair[1].cooldowns = {}
		pair[1].fatigue = 0
		await b.use_ability(pair[1], "shoulder_a_gap", foes[1]), func(): return pair[1].cell == Vector2i(13, 8))
	_check(pair[1].cell == Vector2i(13, 8) and foes[1].cell != Vector2i(13, 8), "breeds: the hog stands where he stood")
	_place(pair[1], Vector2i(4, 9))
	# The caracal: an archer's hand.
	pair = by.call("caracal")
	_place(pair[0], Vector2i(4, 11))
	var bows: Array = b.units.filter(func(u): return u.team == GameData.TEAM_ENEMY and u.data.weapon()["ranged"])
	if not bows.is_empty():
		var bow: BattleUnit = bows[0]
		bow.data.max_hp = 500
		bow.data.hp = 500
		_place(bow, Vector2i(14, 11))
		_place(pair[1], Vector2i(11, 11))
		await b.use_ability(pair[1], "over_their_heads", bow)
		_check(BattleGrid.manhattan(pair[1].cell, bow.cell) == 1, "breeds: over their heads, beside the archer")
		await _until(func():
			pair[1].ap = 9
			pair[1].cooldowns = {}
			pair[1].fatigue = 0
			await b.use_ability(pair[1], "go_for_the_hand", bow), func(): return bow.hand_hurt)
		_check(bow.hand_hurt and b.ammo_reason(bow) != "", "breeds: no shot from that hand")
		# Step 43c, learned: the shot that does not arrive.
		pair[1].data.skills.append("out_of_the_air")
		_place(pair[1], Vector2i(4, 10))
		await b.use_ability(pair[1], "out_of_the_air")
		_check(pair[1].swatting and b.hit_chance(bow, pair[0], bow.cell) == 0 and b.hud._stance_text(pair[1]).contains("Eyes up"), "learned: the first shot is as good as lost")
		var whole: int = pair[0].data.hp
		await b._resolve_attack(bow, pair[0])
		_check(pair[0].data.hp == whole and not pair[1].swatting and b.hit_chance(bow, pair[0], bow.cell) > 0, "learned: out of the air, once")
	# Step 42c: a pot thrown by a click, and another out of the bag.
	var thrower: BattleUnit = pair[0]
	thrower.data.pet = null
	thrower.data.set_gear("usable", "smoke_pot")
	thrower.data.bag.clear()
	thrower.data.bag_put("waking_salts", 0)
	thrower.ap = 9
	thrower.fatigue = 0
	await b.use_ability(thrower, "throw_smoke", null, thrower.cell)
	_check(b.grid.smoke.has(thrower.cell) and thrower.data.gear("usable") == "" and thrower.ap == 5, "flasks: smoke at their feet, and the pot is gone")
	_check(b.hud._stance_text(thrower).contains("In the smoke") and b.grid._smoke_layer != null, "flasks: the panel says so, and it is drawn")
	_check(b.swap_from_bag(thrower, 0) and thrower.data.action_ids().has("break_the_salts"), "flasks: the next one out of the bag")
	thrower.fatigue = 50
	await b.use_ability(thrower, "break_the_salts", thrower)
	_check(thrower.fatigue <= 10 and thrower.data.gear("usable") == "", "flasks: awake")
	b.round_number += GameData.SMOKE_ROUNDS
	Flasks.clear_smoke(b)
	# Step 43c: the sheepdog that bites back twice, and drives them off; the hog's tusks along a line; what a mastiff drags out.
	pair = by.call("steppe_sheepdog")
	pair[1].data.skills.append_array(["the_whole_flock", "teaches_manners", "drive_them_off"])
	_place(pair[0], Vector2i(10, 6))
	_place(pair[1], Vector2i(9, 6))
	_place(foes[1], Vector2i(16, 12))
	_place(foes[2], Vector2i(16, 11))
	_place(foes[0], Vector2i(11, 6))
	foes[0].ap_penalty = 0
	foes[0].heels = false
	pair[0].data.max_hp = 500
	pair[0].data.hp = 500
	pair[1].data.max_hp = 500
	pair[1].data.hp = 500
	await b.use_ability(pair[1], "watch_over", pair[0])
	await b._resolve_attack(foes[0], pair[0])
	_check(pair[1].watching == pair[0] and foes[0].ap_penalty >= GameData.MANNERS_AP, "learned: still on watch, and he has been taught manners (%d)" % foes[0].ap_penalty)
	await b._resolve_attack(foes[0], pair[0])
	_check(pair[1].watching == null, "learned: twice, no more")
	_place(pair[1], Vector2i(12, 8))
	_place(foes[0], Vector2i(13, 8))
	_place(foes[1], Vector2i(12, 9))
	await _until(func():
		pair[1].ap = 9
		pair[1].cooldowns = {}
		pair[1].fatigue = 0
		await b.use_ability(pair[1], "drive_them_off"), func(): return foes[0].cell != Vector2i(13, 8) or foes[1].cell != Vector2i(12, 9))
	_check(foes[0].cell == Vector2i(14, 8) or foes[1].cell == Vector2i(12, 10), "learned: driven off (%s, %s)" % [foes[0].cell, foes[1].cell])
	_place(pair[1], Vector2i(2, 7))
	pair = by.call("war_hog")
	pair[1].data.skills.append("rake_the_line")
	_place(pair[1], Vector2i(12, 8))
	for i in 3:
		_place(foes[i], Vector2i(13, 7 + i))
		foes[i].ap_penalty = 0
		foes[i].heels = false
	await _until(func():
		pair[1].ap = 9
		pair[1].cooldowns = {}
		pair[1].fatigue = 0
		await b.use_ability(pair[1], "rake_the_line", foes[1]), func(): return foes.slice(0, 3).all(func(e): return e.ap_penalty > 0))
	_check(foes.slice(0, 3).all(func(e): return e.ap_penalty > 0), "learned: the whole line off balance")
	foes[1].held_by = null
	foes[1].rooted = false
	foes[1].ap_penalty = 0
	b.mech.grip(pair[1], foes[1])  # (any jaws will do)
	await b.mech.drag_out(pair[1], foes[1])
	_check(pair[1].cell == Vector2i(10, 8) and foes[1].cell == Vector2i(11, 8) and foes[1].held_by == pair[1] and foes[1].rooted, "learned: dragged out two tiles, still held (%s, %s)" % [pair[1].cell, foes[1].cell])
	b.queue_free()
	await get_tree().process_frame
	Engine.time_scale = 8.0
	Game.debug_pets = []
	Game.debug_no_fog = false
	Game.debug_enemy_faction = kept[0]
	Game.debug_enemy_tier = kept[1]
	Game.debug_seed = kept[2]
	Game.autoplay_rounds = kept[3]


## Step 36c: a battle that begins with an ambush: the company in a column in the middle, the enemy on both sides, beside cover and lying low
## out of their near sight, the slow caught off guard and last to act.
func _test_ambushed() -> void:
	Game.debug_ambush = true
	var kept := [Game.debug_enemy_faction, Game.debug_enemy_tier, Game.debug_battle_terrain, Game.debug_seed]
	var hidden := 0
	var all := 0
	for run in [["bandits", "forest", 3], ["goblins", "field", 4], ["wolves", "hills", 5]]:
		Game.debug_enemy_faction = run[0]
		Game.debug_enemy_tier = 1
		Game.debug_battle_terrain = run[1]
		Game.debug_seed = run[2]
		var b: Battle = BATTLE_SCENE.instantiate()
		b.set_process(false)
		add_child(b)
		var ours := b.units.filter(func(u): return u.team == GameData.TEAM_PLAYER)
		var theirs := b.units.filter(func(u): return u.team == GameData.TEAM_ENEMY)
		_check(ours.size() == b._player_start and theirs.size() == b._enemy_roster.size(), "ambush: everybody has a tile (%s)" % [run])
		var rows := b.ambush.rows
		_check(ours.all(func(u): return u.cell.y == rows.x or u.cell.y == rows.y) and ours.all(func(u): return absi(u.cell.x - Battle.MAP_W / 2) <= 5), "ambush: the company in a column two wide (%s)" % [run])
		var above := theirs.filter(func(u): return u.cell.y < rows.x).size()
		_check(above > 0 and above < theirs.size() and absi(above * 2 - theirs.size()) <= 2, "ambush: the enemy on both sides (%d of %d above)" % [above, theirs.size()])
		_check(theirs.all(func(u): return ours.all(func(o): return BattleGrid.manhattan(o.cell, u.cell) >= BattleAmbush.NEAR or o == b.current)), "ambush: none nearer than 3 tiles")
		for u in theirs:
			all += 1
			if not b.shown(u):
				hidden += 1
		var caught := ours.filter(func(u): return u.off_guard)
		var order := [b.current] + b.turn_queue
		_check(caught.all(func(u): return order.find(u) >= order.size() - caught.size()), "ambush: whoever is caught off guard acts last")
		_check(caught.all(func(u): return b.target_defense(theirs[0], u, false) == 0), "ambush: and has no defense until then (step 36f)")
		if not caught.is_empty():
			_check(b.hud._stance_text(caught[-1]).contains("Caught off guard"), "ambush: and the panel says so")
		_check(b.hud._log.get_parsed_text().contains("lying in wait on both sides"), "ambush: said in the log")
		_check(BattleAmbush.ready_chance(ours[0]) >= 10 and BattleAmbush.ready_chance(ours[0]) <= 90, "ambush: a chance to be ready")
		b.queue_free()
		await get_tree().process_frame
	_check(hidden * 10 >= all * 8, "ambush: nearly all of them unseen at the start (%d of %d)" % [hidden, all])
	Game.debug_ambush = false
	Game.debug_enemy_faction = kept[0]
	Game.debug_enemy_tier = kept[1]
	Game.debug_battle_terrain = kept[2]
	Game.debug_seed = kept[3]


## Step 46a: the Kalinov bridge: the ground, the heads as far as their necks, the shove of whole files, whoever holds it all back and what it costs, the river, the far end.
func _test_bridge() -> void:
	Game.debug_chudo = 2
	Game.debug_company_size = 8
	Game.debug_seed = 4
	Game.autoplay_rounds = 0
	_battle = BATTLE_SCENE.instantiate()
	add_child(_battle)
	var b := _battle
	var br := b.bridge
	var heads := b.units.filter(func(u): return BattleBridge.is_head(u))
	var ours := b.units.filter(func(u): return u.is_company())
	_check(heads.size() == 10 and br.head_count() == 9 and br.hand() != null and ours.size() == 8, "bridge: nine heads and the hand on the second night, and everybody of ours has a tile")
	_check(b.grid.width == BattleBridge.BOARD.x and not b.fog, "bridge: a field of its own, lit by the river")
	var flame := Vector2i(12, 2)
	_check(not b.grid.is_walkable(flame) and not b.grid.solid(flame) and b.grid.solid(Vector2i(br.front, 8)) and b.grid.is_walkable(Vector2i(12, 8)), "bridge: nobody walks into the river, all see over it; the body is in the way")
	_check(b.tile_tip(flame, 0).contains("burning river") and b.tile_tip(Vector2i(br.front, 8), 0).contains("Chudo-Yudo"), "bridge: both say what they are")
	_check(heads.all(func(u): return br.within_neck(u.cell)) and heads.any(func(u): return b.grid.obstacles.get(u.cell, "") == "flames"), "bridge: each head within its neck, some over the river")
	for u in heads:
		var ways := b.move_flood(u, 6)
		_check(ways.keys().all(func(c): return c == u.cell or (br.within_neck(c) and b.unit_at(c) == null and b.can_land(u, c))), "bridge: and it goes no farther")
		_check(b.immovable(u) and u.data.is_fearless(), "bridge: not pushed, not frightened")
	_check(heads.any(func(u): return b.move_flood(u, 6).keys().any(func(c): return b.grid.obstacles.get(c, "") == "flames")), "bridge: over the river too")
	# The shove: two of ours behind one another, before the breast. (On the player's turn: until then the heads are at theirs.)
	_check(await _wait_for_turn(), "bridge: the player's turn comes")
	for u in heads:
		_place(u, Vector2i(br.front + heads.find(u) % 4, BattleBridge.PLANKS.x - 1 - heads.find(u) / 4))
	for u in ours:
		_place(u, Vector2i(2, ours.find(u) + 2))
	_place(ours[0], Vector2i(br.front - 1, 8))
	_place(ours[1], Vector2i(br.front - 2, 8))
	_check(br.file(8) == [ours[0], ours[1]] and br.file(7).is_empty(), "bridge: a file of two before it")
	var was := br.front
	b.round_number = 2
	await br.heave()
	_check(br.front == was, "bridge: only every other round")
	b.round_number = 3
	await br.heave()
	_check(br.front == was - 1 and ours[0].cell == Vector2i(was - 2, 8) and ours[1].cell == Vector2i(was - 3, 8), "bridge: it comes a tile nearer, and the two go back together")
	_check(b.grid.solid(Vector2i(was - 1, 8)) and b.grid.is_walkable(Vector2i(was + BattleBridge.BODY.x - 1, 8)), "bridge: the body lies where it lies now, and the planks behind it are free")
	_check(heads.all(func(u): return br.within_neck(u.cell)), "bridge: the heads went with it")
	ours[1].heels = true
	ours[1].fatigue = 0
	await br.heave()
	_check(br.front == was - 1 and ours[1].fatigue == BattleBridge.HOLD_BREATH, "bridge: one with their heels in the mud holds all of it, for %d breath" % ours[1].fatigue)
	ours[1].fatigue = ours[1].max_fatigue
	await br.heave()
	_check(br.front == was - 2, "bridge: ... but not without breath")
	# The river.
	_place(ours[2], Vector2i(12, BattleBridge.PLANKS.x))
	_place(ours[3], Vector2i(12, BattleBridge.PLANKS.x + 1))
	ours[2].data.hp = 60
	ours[2].data.max_hp = 60
	ours[2].heels = false
	for id in ["deck_legs", "ironback", "rooted"]:
		ours[2].data.skills.erase(id)
	ours[2].data.set_gear("hooves", "")
	var wet := await b._push(ours[3], ours[2])
	_check(not wet and ours[2].cell == Vector2i(12, BattleBridge.PLANKS.x) and (60 - ours[2].data.hp in range(BattleBridge.SCORCH.x, BattleBridge.SCORCH.y + 1) or b._firm), "bridge: pushed into the river: burned, and out again (%d)" % (60 - ours[2].data.hp))
	# Step 46b. The stumps: a head felled hangs before the breast, grows again in two rounds with half its Health, unless it is burned or the hand is gone.
	for u in ours:
		_place(u, Vector2i(2, ours.find(u) + 2))
		for id in ["heels_in_the_mud"]:
			u.heels = false
	var hand := br.hand()
	var biter: BattleUnit = heads.filter(func(u): return u.data.kit_id == "chudo_biter")[0]
	var neck: int = br.heads.find(biter)
	_check(b.move_flood(hand, 6).size() == 1, "bridge: the hand lies where it lies")
	biter.data.hp = 0
	await b._kill_unit(biter)
	_check(br.stumps.has(neck) and br.open_stumps() == [neck] and int(br.stumps[neck]["grows"]) == b.round_number + BattleBridge.REGROW, "bridge: a head falls, and its stump has a time")
	br.grow_back()
	_check(br.stumps.has(neck), "bridge: not before it")
	b.round_number += BattleBridge.REGROW
	br.grow_back()
	var again: BattleUnit = br.heads[neck]
	_check(not br.stumps.has(neck) and again != biter and again.data.kit_id == "chudo_biter" and again.data.hp == roundi(again.data.max_hp * BattleBridge.REGROWN) and br.within_neck(again.cell), "bridge: then the same kind of head, with half its Health")
	# A brand: from the brazier, and from a friend's; the stump burned stays one.
	_place(ours[4], BattleBridge.BRAZIERS[0] + Vector2i.LEFT)
	_place(ours[5], BattleBridge.BRAZIERS[0] + Vector2i(-2, 0))
	_check(br.brand_here(ours[4]) and not br.brand_here(ours[5]) and b.actions_of(ours[4]).has("take_a_brand") and not b.actions_of(ours[5]).has("take_a_brand"), "bridge: a brand beside the brazier")
	var sure := b.hit_chance(ours[4], again, ours[4].cell)
	ours[4].brand = true
	_check(b.hit_chance(ours[4], again, ours[4].cell) < sure or sure <= 5, "bridge: it costs attention")
	_check(br.brand_here(ours[5]) and not br.brand_here(ours[4]), "bridge: ... or lit from a friend's")
	again.data.hp = 0
	await b._kill_unit(again)
	_place(ours[4], Vector2i(br.front - 1, int(br.stumps[neck]["row"])))
	_check(b.actions_of(ours[4]).has("burn_the_stump"), "bridge: it can be burned from before the breast")
	br.burn(br.stumps_beside(ours[4].cell)[0], ours[4])
	b.round_number += 5
	br.grow_back()
	_check(br.stumps.has(neck) and br.open_stumps().is_empty(), "bridge: burned, nothing comes of it")
	# A fire pot, and a wound while a head swallows its fire.
	var burners: Array = heads.filter(func(u): return u.data.kit_id == "chudo_burner")
	var health := (burners[0] as BattleUnit).data.hp
	burners[0].gathered = true
	_check(b.mech.act_range(burners[0], "breathe_fire") == 8 and b.mech.act_range(burners[1], "breathe_fire") == 4, "bridge: a swallowed fire goes twice as far")
	br.choke(burners[0])
	_check(not burners[0].gathered and burners[0].data.hp < health, "bridge: the wrong way, it burns the head itself")
	burners[1].data.hp = 0
	await b._kill_unit(burners[1])
	var other: int = br.heads.find(burners[1])
	br.pot([br.stump_cell(other) + Vector2i.LEFT], ours[4])
	_check(br.stumps[other]["burned"], "bridge: a fire pot burns a stump")
	# Without the hand no head comes back, and a battle with no head up is over only then.
	burners[2].data.hp = 0
	await b._kill_unit(burners[2])
	_check(br.lives(), "bridge: an open stump and the hand: it is not over")
	hand.data.hp = 0
	await b._kill_unit(hand)
	b.round_number += 5
	br.grow_back()
	_check(not br.regrows() and not br.lives() and br.open_stumps().size() == 1, "bridge: the hand gone, what is down stays down")
	# The end of the bridge.
	for u in ours:
		_place(u, Vector2i(2, ours.find(u) + 2))
	while not br.crossed and br.front > 0:
		await br.heave()
	_check(br.crossed and br.front == BattleBridge.RIVER.x - 1, "bridge: on the bank, and the night is lost")
	b.queue_free()
	await get_tree().process_frame
	Game.debug_chudo = 0
	Game.debug_company_size = 0


## Step 46c: the third night: half the company asleep before the hut, no noise wakes them, something thrown does (one, two more, everybody; one thing a round), or a
## hand on the shoulder; what a night leaves behind it.
func _test_hut() -> void:
	Game.debug_chudo = 3
	Game.debug_company_size = 13
	Game.debug_seed = 4
	Game.autoplay_rounds = 0
	_battle = BATTLE_SCENE.instantiate()
	add_child(_battle)
	var b := _battle
	var br := b.bridge
	_check(b.camp is BattleHut and br.head_count() == 12 and br.front == BattleBridge.START + BattleBridge.FARTHER, "hut: twelve heads, and farther off than the other nights")
	_check(b.grid.solid(Vector2i(br.front + 3, 8)) and b.grid.is_walkable(Vector2i(BattleBridge.START, 8)) and BattleHut.cells().all(func(c): return not b.grid.is_walkable(c)), "hut: the body and the hut are where they are")
	var hut: BattleHut = b.camp
	var ours := b.units.filter(func(u): return u.is_company())
	var beds := hut.sleepers()
	_check(ours.size() == 13 and beds.size() == 6, "hut: six of thirteen asleep (%d)" % beds.size())
	_check(beds.all(func(u): return not beds.any(func(o): return BattleGrid.manhattan(o.cell, u.cell) == 1)), "hut: none within reach of another")
	_check(b.tile_tip(BattleHut.HUT.position, 0).contains("Asleep before it: 6"), "hut: it says who sleeps before it")
	_check(await _wait_for_turn(), "hut: the player's turn comes")
	var up: BattleUnit = ours.filter(func(u): return not u.asleep)[0]
	hut.noise()
	_check(hut.sleepers().size() == 6, "hut: the fight does not wake them")
	_check(b.actions_of(up).has("throw_at_the_hut") and b.action_desc(up, "throw_at_the_hut").contains(hut.next_awake()[0].data.display_name), "hut: something to throw, and it says whom it wakes")
	hut.throw_at(up)
	_check(hut.sleepers().size() == 5 and hut.down().size() == 6 and not b.actions_of(up).has("throw_at_the_hut"), "hut: the first wakes one, who is getting up; one thing a round")
	_place(up, beds.filter(func(u): return u.asleep)[0].cell + Vector2i.UP)
	hut.heard(up)
	var by_din := 5 - hut.sleepers().size()
	_check(by_din >= 1, "hut: a din close by wakes those near it")
	for u in ours.filter(func(o): return o.groggy and beds.has(o)):
		u.groggy = false
		u.set_asleep(true)
	b.round_number += 1
	hut.throw_at(up)
	_check(hut.sleepers().size() == 4, "hut: the second wakes two more")
	b.round_number += 1
	hut.throw_at(up)
	_check(hut.sleepers().is_empty() and hut.thrown == 3 and not hut.can_throw(up), "hut: the boot wakes everybody")
	hut.all_up()
	_check(hut.down().is_empty(), "hut: on their feet with the new round")
	# With nobody else on their feet, the quiet wakes them.
	beds[0].set_asleep(true)
	hut.all_up()
	_check(beds[0].asleep, "hut: they sleep on while somebody stands")
	for u in ours:
		u.set_asleep(true)
	hut.all_up()
	_check(hut.down().is_empty(), "hut: ... and wake when nobody does")
	_check(BattleBridge.after_night(1, 0, true) == {"night": 2, "lost": 0, "burned": false, "over": ""} and BattleBridge.after_night(3, 1, true)["over"] == "won", "hut: a night held, and the next has more heads; the third is the last")
	_check(BattleBridge.after_night(2, 0, false) == {"night": 2, "lost": 1, "burned": true, "over": ""} and BattleBridge.after_night(2, 2, false)["over"] == "gone", "hut: a night lost: the village burns, and it comes again with as many; three lost, and there is nothing left")
	_check([1, 2, 3].all(func(n): return br.farewell(true)["body"] != "") and br.farewell(false)["title"] != br.farewell(true)["title"], "hut: the end window has its words")
	b.queue_free()
	await get_tree().process_frame
	Game.debug_chudo = 0
	Game.debug_company_size = 0


## Step 36d: a camp by night: the fire and its light, the company up in its lines round it; the company caught asleep, its sleepers down until the
## first blow, out of the first round, shaken awake, their heavier armor half buckled; a garrison asleep.
func _test_camp_at_night() -> void:
	var kept := [Game.debug_enemy_faction, Game.debug_enemy_tier, Game.debug_battle_terrain, Game.debug_seed, Game.debug_battle_hour]
	Game.debug_enemy_faction = "bandits"
	Game.debug_enemy_tier = 1
	Game.debug_battle_terrain = "forest"
	Game.debug_battle_hour = 23
	Game.debug_seed = 6
	Game.autoplay_rounds = 0
	for state in ["up", "asleep", "lair"]:
		Game.debug_camp = state
		_battle = BATTLE_SCENE.instantiate()
		add_child(_battle)
		var b := _battle
		var ours := b.units.filter(func(u): return u.team == GameData.TEAM_PLAYER)
		var theirs := b.units.filter(func(u): return u.team == GameData.TEAM_ENEMY)
		var fire := b.grid.fire
		_check(ours.size() == b._player_start and theirs.size() == b._enemy_roster.size(), "camp: everybody has a tile (%s)" % state)
		if state == "up":  # step 36f: the fire kicked out
			_check(b.camp.down().is_empty() and b.grid.fire.x < 0 and not b.grid.lit(ours[0].cell), "camp: the watch saw them: everybody up, the fire out")
			_check(b.hud._log.get_parsed_text().contains("The watch saw them"), "camp: said in the log")
			b.queue_free()
			await get_tree().process_frame
			continue
		_check(fire.x >= 0 and not b.grid.is_walkable(fire) and b.unit_at(fire) == null and b.grid.lit(fire + Vector2i(2, 1)) and not b.grid.lit(fire + Vector2i(3, 1)),
			"camp: a fire nobody stands on, its light three tiles round (%s)" % state)
		_check(b.tile_tip(fire, GameData.TEAM_PLAYER).contains("camp's fire"), "camp: the fire's tooltip")
		var watcher: BattleUnit = ours[0]
		_check(b.sight_to(watcher, fire) == watcher.data.sight() and b.sight_of(watcher) == watcher.data.sight() - 3, "camp: what the fire lights is seen as by day")
		var side: Array = ours if state == "asleep" else theirs
		var other: Array = theirs if state == "asleep" else ours
		var down: Array = side.filter(func(u): return u.asleep)
		_check(down.size() == side.size() - NightWatch.quarter(side.size()), "camp: one in four on their feet (%s: %d of %d down)" % [state, down.size(), side.size()])
		_check(down.all(func(u): return BattleGrid.manhattan(u.cell, fire) <= BattleCamp.SLEEP_FAR + 1 and (u._down == 1.0 if u.horse_bodied() else u.sprite.rotation != 0.0)), "camp: the others lie round the fire (a centaur on his belly)")
		_check(other.all(func(u): return u == b.current or side.all(func(o): return BattleGrid.manhattan(o.cell, u.cell) >= (BattleCamp.NEAR if state == "asleep" else BattleCamp.CREEP))), "camp: the attackers four tiles off at least, the company three")
		_check(down.all(func(u): return not b.turn_queue.has(u) and b.current != u and not b.exerts_zoc(u)), "camp: the sleepers are out of the first round")
		var sleeper: BattleUnit = down[0]
		_check(b.target_defense(other[0], sleeper, false) == 0 and b.hud._stance_text(sleeper).contains("Asleep"), "camp: asleep, no defense")
		_check(down.all(func(u): return (u.unbuckled > 0) == ["medium_armor", "heavy_armor"].has(GameData.armor_path(u.data.gear("chest")))), "camp: medium and heavy body armor half buckled")
		sleeper.data.set_gear("chest", "chainmail")
		sleeper.unbuckled = 0
		var whole := sleeper.body_now()
		sleeper.unbuckle()
		_check(sleeper.body_now() == floori(whole / 2.0), "camp: half of the points (%d of %d)" % [sleeper.body_now(), whole])
		var mate: BattleUnit = side.filter(func(u): return not u.asleep)[0]
		for d in BattleGrid.DIRS:
			if b.grid.is_walkable(sleeper.cell + d) and b.unit_at(sleeper.cell + d) == null:
				_place(mate, sleeper.cell + d)
				break
		mate.ap = mate.data.max_ap
		_check(b.can_use_ability(mate, "shake_awake") and b.ability_targets(mate, "shake_awake").has(sleeper), "camp: a friend beside a sleeper can shake them awake")
		await b.use_ability(mate, "shake_awake", sleeper)
		_check(not sleeper.asleep and b.turn_queue[0] == sleeper and mate.ap == mate.data.max_ap - 2 and sleeper.sprite.rotation == 0.0, "camp: awake, and next to act, for 2 AP")
		b.camp.noise()
		_check(side.all(func(u): return not u.asleep) and down[1].groggy and b.hud._stance_text(down[1]).contains("Getting up"), "camp: the first blow wakes them all; they are getting up")
		_check(b.target_defense(other[0], down[1], false) == 0, "camp: with no defense until they are up (step 36f)")
		b.camp.all_up()
		_check(b.camp.down().is_empty(), "camp: up by the second round")
		b.queue_free()
		await get_tree().process_frame
	Game.debug_camp = ""
	Game.debug_enemy_faction = kept[0]
	Game.debug_enemy_tier = kept[1]
	Game.debug_battle_terrain = kept[2]
	Game.debug_seed = kept[3]
	Game.debug_battle_hour = kept[4]


## Step 36e: the company's own ambush: the band in a column, the company hidden round it, each fighter placed with a click (or not, and why), Tab
## for the next, Space to begin; then the band's slow act last and none of them sees anybody.
func _test_placing() -> void:
	var kept := [Game.debug_enemy_faction, Game.debug_enemy_tier, Game.debug_battle_terrain, Game.debug_seed]
	Game.debug_enemy_faction = "bandits"
	Game.debug_enemy_tier = 1
	Game.debug_battle_terrain = "forest"
	Game.debug_seed = 8
	Game.debug_laid = true
	Game.autoplay_rounds = 0
	_battle = BATTLE_SCENE.instantiate()
	add_child(_battle)
	await get_tree().process_frame
	var b := _battle
	var ours := b.units.filter(func(u): return u.team == GameData.TEAM_PLAYER)
	var theirs := b.units.filter(func(u): return u.team == GameData.TEAM_ENEMY)
	_check(b.state == Battle.State.PLACING and b.round_number == 0 and b.current != null and b.current.is_company(), "placing: before the first round, one of the company picked")
	_check(theirs.all(func(u): return u.cell.y == b.ambush.rows.x or u.cell.y == b.ambush.rows.y) and theirs.size() == b._enemy_roster.size(), "placing: the band in its column")
	_check(ours.size() == b._player_start and ours.all(func(u): return b.ambush.place_block_reason(u, u.cell) == "" and u.low), "placing: the company already hidden, each where they may be (%s)" % [ours.map(func(u): return b.ambush.place_block_reason(u, u.cell))])
	_check(ours.all(func(u): return u.cell.y < b.ambush.rows.x) and b.ambush.places_for(ours[0]).any(func(c): return c.y > b.ambush.rows.y), "placing: together on one side, the other open to them")
	_check(not b.hud._btn_end.disabled and b.hud._btn_end.text.contains("Begin") and b.hud._btn_retreat.disabled, "placing: only Begin")
	var us := b.current
	var free := b.ambush.places_for(us).filter(func(c): return c != us.cell)
	_check(not free.is_empty() and b.grid._move_cells.size() == free.size() + 1, "placing: the tiles are marked (%d)" % free.size())
	b._on_board_click(free[-1])
	_check(us.cell == free[-1] and us.low and us.low_cell == us.cell and b.current == us and b._place_tip(us.cell, us).contains("tiles from the band"), "placing: a click puts them there, lying low")
	var column: Vector2i = theirs[0].cell
	b._on_board_click(column + Vector2i(0, 0))
	_check(us.cell == free[-1] and b.hud._hint.text != "", "placing: not on the band")
	_check(b.ambush.place_block_reason(us, Vector2i(0, 0)) != "" and b.ambush.place_block_reason(us, ours[1].cell).contains("already"), "placing: nor too far, nor on a friend")
	us.data.test_load = 50
	_check(b.ambush.places_for(us).all(func(c): return b.ambush.distance(c) > 5), "placing: in heavy armor, only from 6 tiles")
	us.data.test_load = -1
	b._next_to_place(1)
	_check(b.current != us and b.current.is_company(), "placing: Tab, the next")
	b._on_board_click(us.cell)
	_check(b.current == us, "placing: a click picks a fighter")
	b._end_placing()
	_check(b.round_number == 1 and b.hud._log.get_parsed_text().contains("The ambush is sprung"), "placing: Space, and the first round begins")
	var caught := theirs.filter(func(u): return u.off_guard)
	var order := [b.current] + b.turn_queue
	_check(caught.all(func(u): return order.find(u) >= order.size() - caught.size()) and ours.all(func(u): return not u.off_guard), "placing: the band's slow act last")
	_check(ours.all(func(u): return u == b.current or not b.side_sees(GameData.TEAM_ENEMY, u)), "placing: and none of them sees anybody")
	b.queue_free()
	await get_tree().process_frame
	Game.debug_laid = false
	Game.debug_enemy_faction = kept[0]
	Game.debug_enemy_tier = kept[1]
	Game.debug_battle_terrain = kept[2]
	Game.debug_seed = kept[3]


## Step 39b: the tips in battle: each at its moment, one a turn, BATTLE_MOST a battle; Space closes one before it ends the turn;
## none on the enemies' turns or under a window.
func _test_battle_tips() -> void:
	var ready := await _wait_for_turn()
	_check(ready, "tips: a player's turn comes")
	if not ready or _battle.current.team != GameData.TEAM_PLAYER:
		return
	var b := _battle
	var tip := b.hud.tip
	_check(tip.id == "" and b._tips_read == 0, "no tip has come in a headless battle")
	var us := b.current
	var foe: BattleUnit = null
	for u in b.units:
		if u.team != us.team and not u.data.is_object():
			foe = u
			break
	if foe == null:
		return
	var kept := [Tips.on, Tips.read, Tips.forced, Tips.only, Tips.last_read, b.units.duplicate(), us.cell, foe.cell, b.round_number, us.morale, foe.morale, us.data.equipment.duplicate()]
	b.set_process(false)  # the tips move on only when the test says so
	Tips.on = true
	Tips.read = {}
	Tips.only = ""
	Tips.forced = true
	b.units = [us, foe]
	var x := 12
	for dx in [-1, 0, 1]:
		for y in b.grid.height:
			b.grid.blocked.erase(Vector2i(x + dx, y))
			b.grid.obstacles.erase(Vector2i(x + dx, y))
	foe.low = false
	foe.playing_dead = false
	foe.set_morale(GameData.Morale.STEADY)
	us.set_morale(GameData.Morale.STEADY)
	us.data.set_gear("right_hand", "spear")
	us.data.set_gear("left_hand", "")
	foe.data.set_gear("right_hand", "club")
	b._armor_struck = false
	b.round_number = 1
	var see := func(distance: int) -> void:
		_place(us, Vector2i(x, 1))
		_place(foe, Vector2i(x, 1 + distance))
		b.revealed.clear()
		b.refresh_fog()

	see.call(b.sight_of(us) + 3)
	_check(b.due_tip() == "sight", "nobody in sight: the tip about seeing (%s)" % b.due_tip())
	see.call(3)
	_check(b.due_tip() == "strike", "an enemy in sight: how to strike (%s)" % b.due_tip())
	Tips.read = {"strike": true}
	_check(b.due_tip() == "", "... and nothing more to say yet (%s)" % b.due_tip())
	see.call(1)
	_check(b.due_tip() == "edge", "an enemy beside them: the amber edge (%s)" % b.due_tip())
	see.call(3)
	b._armor_struck = true
	_check(b.due_tip() == "armor", "armor struck: the armor's (%s)" % b.due_tip())
	b._armor_struck = false
	foe.set_morale(GameData.Morale.SHAKEN)
	_check(b.due_tip() == "morale", "a nerve gone: the morale's (%s)" % b.due_tip())
	foe.set_morale(GameData.Morale.STEADY)
	us.data.set_gear("left_hand", "wooden_shield")
	us.ap = us.data.max_ap
	us.fatigue = 0
	_check(b.due_tip() == "", "a shield in the first round: not yet")
	b.round_number = 2
	_check(b.due_tip() == "gear", "a shield from the second round on: the gear's (%s)" % b.due_tip())
	b.round_number = 1
	us.data.set_gear("left_hand", "")
	us.data.set_gear("right_hand", "bow")
	us.data.set_gear("usable", "arrow_quiver")
	_check(b.due_tip() == "shoot" or not b.can_attack(us, foe, us.cell), "a bow with somebody to shoot: the shot's (%s)" % b.due_tip())
	_check(b.can_attack(us, foe, us.cell), "... and there is somebody")
	us.data.set_gear("right_hand", "spear")

	# Shown, hidden under a window and while others act, closed by Space, one a turn, so many a battle.
	Tips.read = {}
	b._tip_tick(0.2)
	_check(tip.visible and tip.id == "strike", "the tip shows")
	var end_button := b.hud._bottom_bar.get_global_rect()
	_check(not tip.get_global_rect().intersects(end_button) and tip.size.y < 260.0, "... clear of the actions (%s)" % tip.get_global_rect())
	b.hud.open_keys()
	b._tip_tick(0.2)
	_check(tip.id == "" and not Tips.read.has("strike"), "a window takes it away; hardly seen, it is not read")
	_press(KEY_ESCAPE)
	b._tip_tick(0.2)
	_check(tip.id == "strike", "... and it is back")
	_press(KEY_SPACE)
	_check(tip.id == "" and Tips.read.has("strike") and b.state == Battle.State.PLAYER_INPUT and b.current == us, "Space closes it, and the turn goes on")
	b._armor_struck = true
	_check(b.due_tip() == "", "one a turn")
	b._tip_turn = ""
	_check(b.due_tip() == "armor", "on another turn the next")
	b._tips_read = Tips.BATTLE_MOST
	_check(b.due_tip() == "", "and only so many in a battle")
	b._tips_read = 0
	b._tip_tick(TipView.READ_AFTER)
	b.state = Battle.State.BUSY
	b._tip_tick(0.1)
	_check(tip.id == "" and Tips.read.has("armor"), "acting counts as having read it")
	b._tip_turn = ""
	Tips.read = {}
	b._tip_tick(0.1)
	_check(tip.id == "", "none while somebody acts")
	b.state = Battle.State.PLAYER_INPUT

	b.units = kept[5]
	_place(us, kept[6])
	_place(foe, kept[7])
	b.round_number = kept[8]
	us.set_morale(kept[9])
	foe.set_morale(kept[10])
	us.data.equipment = kept[11]
	b._armor_struck = false
	b.refresh_fog()
	Tips.on = kept[0]
	Tips.read = kept[1]
	Tips.forced = kept[2]
	Tips.only = kept[3]
	Tips.last_read = kept[4]
	b.set_process(true)


## Step 36a: lying low in a real battle: the button only beside cover, its cost, the half-clear figure and the mark's tooltip, the enemy
## who no longer sees them, the tiles they are seen from under the mouse, an enemy who walks up finds them, what gives them away.
func _test_lie_low() -> void:
	var ready := await _wait_for_turn()
	_check(ready, "lie low: a player's turn comes")
	if not ready or _battle.current.team != GameData.TEAM_PLAYER:
		return
	var b := _battle
	var us := b.current
	var foe: BattleUnit = null
	for u in b.units:
		if u.team != us.team and not u.data.is_object():
			foe = u
			break
	if foe == null:
		return
	var kept := b.units.duplicate()
	b.units = [us, foe]
	var x := 12
	for dx in [-1, 0, 1]:
		for y in b.grid.height:
			b.grid.blocked.erase(Vector2i(x + dx, y))
			b.grid.obstacles.erase(Vector2i(x + dx, y))
			b.grid.terrain[Vector2i(x + dx, y)] = "grass"
	us.data.traits = []
	us.data.background_id = "watchman"
	us.data.test_load = 10
	foe.data.traits = []
	foe.low = false
	_place(us, Vector2i(x, 2))
	_place(foe, Vector2i(x, 7))
	b.revealed.clear()
	b.refresh_fog()
	us.ap = us.data.max_ap
	us.fatigue = 0
	us.resting = false
	_check(b.side_sees(foe.team, us) and not b.actions_of(us).has("lie_low"), "lie low: in the open, seen, and no such action")
	b.grid.obstacles[Vector2i(x + 1, 2)] = "fence"
	_check(not b.actions_of(us).has("lie_low"), "lie low: a fence is too low")
	b.grid.obstacles[Vector2i(x + 1, 2)] = "rock"
	b.grid.blocked[Vector2i(x + 1, 2)] = true
	_check(b.actions_of(us).has("lie_low") and b.can_use_ability(us, "lie_low"), "lie low: beside a rock, it is open (%s)" % b.ability_block_reason(us, "lie_low"))
	_check(b.action_desc(us, "lie_low").contains("2 tile(s) away here (light Load 2)"), "lie low: the button says from how near (%s)" % b.action_desc(us, "lie_low"))
	await b.use_ability(us, "lie_low")
	_check(us.low and us.ap == us.data.max_ap - 3, "lie low: 3 AP")
	_check(not b.side_sees(foe.team, us) and b.shown(us) and us.visible, "lie low: the enemy five tiles off no longer sees them; the company does")
	_check(us.sprite.self_modulate.a < 1.0 and not us.low_seen, "lie low: drawn half clear, the eye closed")
	_check(b.hud.marks_tip(us).contains("seen only from 2 tile(s) away (light Load 2)"), "lie low: the mark's tooltip (%s)" % b.hud.marks_tip(us))
	_check(b.hud._log.get_parsed_text().contains("lies low"), "lie low: said in the log")
	_check(b.last_seen.get(us) == us.cell, "lie low: the enemy remembers where they dropped out of sight")
	_check(b.ability_block_reason(us, "lie_low") == "Already lying low.", "lie low: not twice")
	await b.use_ability(us, GameData.REST_ACTION)
	_check(us.low, "lie low: catching their breath keeps them down")
	us.resting = false
	foe.ap = foe.data.max_ap
	foe.fatigue = 0
	foe.free_steps = 0
	await b.perform_move(foe, [Vector2i(x, 6), Vector2i(x, 5), Vector2i(x, 4), Vector2i(x, 3)])
	_check(foe.cell == Vector2i(x, 4) and b.side_sees(foe.team, us) and us.low_seen, "lie low: an enemy walking up finds them 2 tiles off, and stops (%s)" % foe.cell)
	_check(b.hud.marks_tip(us).contains("An enemy sees them"), "lie low: found, the tooltip says so")
	_place(foe, Vector2i(x, 7))
	b.refresh_fog()
	us.ap = us.data.max_ap
	await b.perform_move(us, [Vector2i(x, 3)])
	_check(not us.low and b.side_sees(foe.team, us) and us.sprite.self_modulate.a == 1.0, "lie low: a step gives them away")
	_place(us, Vector2i(x, 2))
	us.low = true
	b.refresh_fog()
	b.reveal(us)
	_check(not us.low and b.side_sees(foe.team, us), "lie low: a blow gives them away")
	_check(b.hide_block_reason(us).contains("struck this turn"), "lie low: nobody strikes and vanishes in the same turn")
	# Step 36b: a rush out of hiding keeps the surprise for a blow by hand.
	b.revealed.clear()
	b.refresh_fog()
	us.data.set_gear("right_hand", "sword")
	_place(us, Vector2i(x, 2))
	_place(foe, Vector2i(x, 5))
	us.low = true
	b.refresh_fog()
	us.ap = us.data.max_ap
	us.free_steps = 0
	var plan := b.strike_plan(us, foe)
	_check(plan["path"].size() == 2 and b._approach_tooltip(us, foe, plan).contains("From hiding:") and b.walk_steps == -1, "rush: the way there says it surprises (%s)" % [plan])
	await b.perform_move(us, plan["path"])
	_check(us.cell == Vector2i(x, 4) and us.rush == 2 and not us.low and b.hit_chance(us, foe, us.cell) == int(plan["chance"]), "rush: beside the enemy, the odds as promised (%d)" % b.hit_chance(us, foe, us.cell))
	b.hud._log.clear()
	await b.use_ability(us, us.data.action_ids()[0], foe)
	_check(b.hud._log.get_parsed_text().contains("strikes from hiding") and us.rush == -1 and not us.from_hiding, "rush: the blow is a surprise, once")
	_place(us, Vector2i(x, 2))
	# Step 36b: the first blow from hiding, for one attack.
	b.revealed.clear()
	b.last_seen.clear()
	us.data.set_gear("right_hand", "bow")
	us.data.set_gear("left_hand", "")
	us.data.set_gear("usable", "arrow_quiver")
	us.data.skills = []
	us.shots = 0
	foe.data.max_hp = 500
	foe.data.hp = 500
	foe.data.resolve = -200  # sure to fail the test
	foe.set_morale(GameData.Morale.STEADY)
	_place(foe, Vector2i(x, 6))
	var shaken := false
	var spent := true
	for i in 40:
		us.low = false
		b.revealed.clear()
		b.refresh_fog()
		us.low = true
		b.refresh_fog()
		us.ap = us.data.max_ap
		us.fatigue = 0
		us.shots = 0
		var hp := foe.data.hp
		await b.use_ability(us, us.data.action_ids()[0], foe)
		spent = spent and not us.low and not us.from_hiding
		if foe.data.hp < hp:
			shaken = foe.morale != GameData.Morale.STEADY
			break
	_check(b.hud._log.get_parsed_text().contains("strikes from hiding"), "first blow: said in the log")
	_check(spent, "first blow: spent, hit or miss")
	_check(shaken, "first blow: a hit tests the Resolve of someone hardly hurt")
	_check(int(b._tally["company"].get("from_hiding", 0)) > 0, "first blow: counted for the balance runs")
	b.revealed.clear()
	us.low = true
	b.refresh_fog()
	b._shield_wound(foe, us, 0)
	_check(not us.low, "lie low: being hit gives them away")
	us.data.test_load = -1
	b.units = kept
	b.refresh_fog()


## Step 34a: in a real battle the fog is on: the veil over what the company does not see, every enemy drawn exactly when
## the company sees them (or saw them strike), the turn order's portraits hooded for the hidden.
func _test_fog_in_battle() -> void:
	var b := _battle
	b.refresh_fog()
	_check(b.fog and b.grid.veil_on and not b.seen_cells.is_empty(), "fog: on in a real battle, the veil drawn")
	var right := true
	var hidden := 0
	for u in b.units:
		if u.team == GameData.TEAM_PLAYER:
			right = right and u.visible and b.shown(u)
			continue
		var should: bool = b.revealed.has(u) or (b.seen_cells.has(u.cell) and (not u.low or b._found_by(GameData.TEAM_PLAYER, u)))
		right = right and b.shown(u) == should and u.visible == should
		if not should:
			hidden += 1
	_check(right, "fog: the company always shown, each enemy shown exactly when seen")
	var hooded := 0
	for entry in b.hud._queue_entries:
		if not b.shown(entry[0]):
			hooded += 1
	var in_queue := ([b.current] + b.turn_queue).filter(func(u): return u != null and not b.shown(u)).size()
	_check(hooded == mini(in_queue, b.hud._queue_entries.size()), "fog: a hooded ? in the turn order for each hidden enemy (%d)" % hooded)
	_check(b.strike_targets(b.current).all(func(e): return b.shown(e)), "fog: Tab offers only enemies in sight")
	_check(b.battle_hour == 12 and b.light() == 0 and b.hud._light_label.text == "By day" and b.hud._light_label.tooltip_text != "",
		"night: the standalone battle is fought at noon, said beside the round with its tooltip")

## Step 34-0: the bigger board's camera, with real input: it opens on the whole board, the wheel goes close up where the
## mouse is and back, a right drag moves the view (and opens no sheet), a right click that does not move opens one,
## the view never leaves the board, whoever acts is brought into view, and the tile under the mouse counts only inside it.
func _test_camera() -> void:
	var ready := await _wait_for_player_turn()
	_check(ready, "camera: a player's turn comes")
	if not ready:
		return
	var b := _battle
	var size := b.board_pixels()
	_check(size == Vector2(24, 16) * BattleGrid.TILE, "camera: the board is 24 by 16 tiles")
	_check(b.fit_zoom <= 1.0 and is_equal_approx(b.zoom, b.fit_zoom) and not b.close_up(), "camera: the battle opens on the whole board (zoom %.2f)" % b.zoom)
	_check(b.view_rect.size.is_equal_approx((size * b.fit_zoom).floor()), "camera: the view holds the whole board at that zoom")
	_check(b.board_to_screen(Vector2.ZERO).distance_to(b.view_rect.position) < 1.5 and b.board_to_screen(size).distance_to(b.view_rect.end) < 1.5,
		"camera: the board's corners on the view's corners")
	if b.fit_zoom >= 1.0:
		return  # a canvas big enough shows it all at full size: no close up
	# The wheel: close up, the board point under the mouse staying under it.
	var at := b.view_rect.position + b.view_rect.size * Vector2(0.3, 0.6)
	var under := b.screen_to_board(at)
	_mouse_button(MOUSE_BUTTON_WHEEL_UP, at, true)
	_check(b.close_up() and is_equal_approx(b.zoom, 1.0), "camera: the wheel up goes close up, at full size")
	_check(b.screen_to_board(at).distance_to(under) < 1.5, "camera: where the mouse was, the same spot of the board stays under it")
	# The view never leaves the board.
	b.pan_by(Vector2(99999, 99999))
	_check(b.screen_to_board(b.view_rect.end).distance_to(size) < 1.5, "camera: pushed past the corner, the view stops at the board's edge")
	b.pan_by(Vector2(-99999, -99999))
	_check(b.screen_to_board(b.view_rect.position).distance_to(Vector2.ZERO) < 1.5, "camera: and at the other corner")
	# A right drag moves the view and opens no sheet.
	var mid := b.view_rect.get_center()
	var before := b.cam_center
	_mouse_button(MOUSE_BUTTON_RIGHT, mid, true)
	var motion := InputEventMouseMotion.new()
	motion.button_mask = MOUSE_BUTTON_MASK_RIGHT
	motion.position = mid - Vector2(80, 40)
	motion.relative = Vector2(-80, -40)
	_battle._unhandled_input(motion)
	_mouse_button(MOUSE_BUTTON_RIGHT, mid - Vector2(80, 40), false)
	_check(b.cam_center.distance_to(before + Vector2(80, 40)) < 1.5, "camera: a right drag moves the view (%s to %s)" % [before, b.cam_center])
	_check(not b.hud.is_sheet_open(), "camera: a drag opens no sheet")
	# Whoever acts is brought into view.
	b.follow(b.current)
	for _i in 120:
		await get_tree().process_frame
	var spot := b.board_to_screen(b.current.position)
	_check(b.view_rect.has_point(spot), "camera: close up, whoever acts is brought into view")
	# A right click that does not move: a picked action back first (a thrust may still be affordable), then their sheet.
	b.current.picked = ""
	var cell_mid := b.board_to_screen(b.grid.cell_rect(b.current.cell).get_center())
	Game.screenshot_mouse = cell_mid
	_check(b._mouse_cell() == b.current.cell, "camera: the tile under the mouse, close up")
	_mouse_button(MOUSE_BUTTON_RIGHT, cell_mid, true)
	_mouse_button(MOUSE_BUTTON_RIGHT, cell_mid, false)
	_check(b.hud.is_sheet_open(), "camera: a right click without a drag opens the sheet")
	_press(KEY_ESCAPE)
	Game.screenshot_mouse = Vector2(4, 4)
	_check(b._mouse_cell() == Vector2i(-1, -1), "camera: outside the view, no tile is under the mouse")
	Game.screenshot_mouse = Vector2(-1, -1)
	# Z: back to the whole board.
	_press(KEY_Z)
	_check(not b.close_up() and is_equal_approx(b.zoom, b.fit_zoom), "camera: Z goes back to the whole board")
	_check(b.board_to_screen(Vector2.ZERO).distance_to(b.view_rect.position) < 1.5, "camera: all of it in view again")


func _mouse_button(button: MouseButton, at: Vector2, pressed: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.position = at
	e.global_position = at
	e.pressed = pressed
	# Straight to the battle, in canvas pixels (pushed through the viewport, a headless window of another size would
	# move them), as the map's test sends its wheel.
	_battle._unhandled_input(e)
	if button == MOUSE_BUTTON_WHEEL_UP or button == MOUSE_BUTTON_WHEEL_DOWN:
		var up := e.duplicate()
		up.pressed = false
		_battle._unhandled_input(up)


## Step 18b: the third actions in a battle of their own, held at a player's turn (nobody else acts meanwhile): what each hit
## leaves, the answers and the masteries, and a Rain of arrows picked, aimed at a tile with a click and asked about friends.
func _test_third_actions() -> void:
	Game.autoplay_rounds = 0
	_battle = BATTLE_SCENE.instantiate()
	add_child(_battle)
	if not await _wait_for_turn():
		_check(false, "the second battle reaches a player's turn")
		return
	var us := _battle.current
	var foes: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_ENEMY)
	var mates: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_PLAYER and u != us)
	var foe: BattleUnit = foes[0]
	var other: BattleUnit = foes[1]
	var mate: BattleUnit = mates[0]
	_battle.grid.blocked = {}
	_battle.grid.obstacles = {}
	# Everyone else in the far corner; ours with nothing that gets in the way.
	var x := 0
	for u in _battle.units:
		_place(u, Vector2i(x % 12, 7 - x / 12))
		x += 1
	for u in _battle.units:
		u.data.traits = []
		u.data.skills = []
		u.data.max_hp = 500
		u.data.hp = 500
		u.data.set_gear("left_hand", "")
		u.data.set_gear("right_hand", "sword")
		u.max_fatigue = 500
	us.data.melee_skill = 200  # 95% whatever the skills
	us.data.ranged_skill = 200
	us.data.equipment["right_hand"] = "spear"
	_place(us, Vector2i(3, 2))
	_place(foe, Vector2i(4, 2))
	# Spear: staked to the ground.
	await _until_hit(us, "stake_down", foe, func(): return foe.rooted)
	_check(foe.rooted and _battle.move_steps(foe, 9) == 0, "a hit of Stake down pins the target")
	_check(_battle.hud._stance_text(foe).contains("Staked to the ground"), "and its sheet says so")
	foe.rooted = false
	# Axe: the shield splits.
	foe.data.set_gear("left_hand", "wooden_shield")
	us.data.set_gear("right_hand", "axe")
	await _until_hit(us, "make_kindling", foe, func(): return foe.shield_split)
	_check(foe.shield_split and foe.shield_now(false) == 5, "a hit of Make kindling splits the shield for good")
	foe.data.set_gear("left_hand", "")
	# Mace: the nerve, and the dents.
	foe.data.resolve = -200  # 5% to hold
	us.data.set_gear("right_hand", "club")
	await _until_hit(us, "break_their_nerve", foe, func(): return foe.morale != GameData.Morale.STEADY)
	_check(foe.morale == GameData.Morale.SHAKEN, "a hit of Break their nerve costs one step of morale")
	foe.set_morale(GameData.Morale.STEADY)
	# Step 33b-2: the cleaver's open wound, the polearm's hook, the flail's whirl.
	foe.data.set_gear("chest", "")
	foe.data.set_gear("head", "")
	foe.bleed = 0
	foe.bleed_turns = 0
	us.data.set_gear("right_hand", "cleaver")
	await _until_hit(us, "open_the_wound", foe, func(): return foe.bleed_turns > 0)
	_check(foe.bleed_turns > 0 and _battle.hud._log.get_parsed_text().contains("grievous wound"), "a hit of Open the wound on bare flesh bleeds, and the log says so")
	foe.bleed = 0
	foe.bleed_turns = 0
	var hp_before := foe.data.hp
	await _until_hit(us, "hack_away", foe, func(): return foe.data.hp < hp_before)
	_check(foe.data.hp < hp_before, "Hack away chops")
	foe.data.hp = foe.data.max_hp
	foe.bleed = 0
	foe.bleed_turns = 0
	us.data.set_gear("right_hand", "goblin_pole_cleaver")
	_place(foe, Vector2i(5, 2))
	await _until_hit(us, "pull_down", foe, func(): return foe.cell == Vector2i(4, 2))
	_check(foe.cell == Vector2i(4, 2) and foe.ap_penalty > 0, "a hit of Pull down drags the target a tile closer, off balance")
	foe.ap_penalty = 0
	us.data.set_gear("right_hand", "flail")
	us.data.skills = ["whirl"]
	us.cooldowns = {}
	us.ap = us.data.max_ap
	us.fatigue = 0
	await _battle.use_ability(us, "whirl")
	_check(us.whirling, "Whirl: the stance is taken")
	_place(foe, Vector2i(5, 2))
	foe.ap = foe.data.max_ap
	us.ap = us.data.max_ap
	var auto_end := BattleSettings.auto_end_turn
	BattleSettings.auto_end_turn = false  # our turn stays open while the enemy is walked in
	await _battle.perform_move(foe, [Vector2i(4, 2)])
	BattleSettings.auto_end_turn = auto_end
	_check(us.whirl_struck.has(foe), "whoever steps next to a whirling flail draws a free blow")
	us.clear_stances()
	us.data.skills = []
	us.data.set_gear("right_hand", "club")
	_place(foe, Vector2i(4, 2))
	foe.data.set_gear("chest", "chainmail")
	us.data.skills = ["dent_the_plate"]
	foe.armor_lost = 0
	_battle.force_part = "body"
	var club_wear := _battle.wear_range(us, foe).x
	await _until(func(): await _battle._resolve_attack(us, foe), func(): return foe.armor_lost > 0)
	_check(foe.armor_lost >= club_wear + GameData.DENT_WEAR, "a blunt hit wears the armor %d points more (%d)" % [GameData.DENT_WEAR, foe.armor_lost])
	foe.armor_lost = 0
	foe.data.hp = foe.data.max_hp
	# Step 20b: a hit on the head wears the helmet alone, does a quarter more, and says so.
	us.data.skills = []
	foe.data.set_gear("head", "closed_helmet")
	foe.head_lost = 0
	_battle.force_part = "head"
	await _until(func(): await _battle._resolve_attack(us, foe), func(): return foe.head_lost > 0)
	_check(foe.head_lost > 0 and foe.armor_lost == 0, "a head hit wears the helmet, not the body (%d off the helmet)" % foe.head_lost)
	_check(_battle.hud._log.get_parsed_text().contains("on the head"), "the log says the hit landed on the head")
	_battle.force_part = ""
	foe.head_lost = 0
	foe.data.set_gear("head", "")
	foe.data.hp = foe.data.max_hp
	# Step 20c: a heavy blow injures on the spot, by its kind and the part it hit, says so, and the end window names it.
	foe.data.injuries.clear()
	_battle.force_injury = "yes"
	_battle.force_scar = "no"  # (a lasting scar would take the injury's place, one time in twenty)
	us.data.injuries.clear()
	_check(_battle._injure(foe, us, us.data.max_hp, true, "") and us.data.injuries.size() == 1, "a heavy blow injures")
	var club_kind := _battle.attack_kind(foe)
	_check(Battle.injuries_for(club_kind, true).has(str(us.data.injuries[0]["id"])), "the injury fits the blow's kind (%s) and the head" % club_kind)
	_check(_battle.hud._log.get_parsed_text().contains("is injured"), "the log tells the injury")
	_check(not _battle._injure(foe, us, 1, false, ""), "a light blow never injures, whatever the roll")
	_battle.force_injury = ""
	_battle.force_scar = ""
	_check(_battle._hurt_in_battle.has(us.data), "the end window will name it")
	us.data.tick_injuries(99.0)
	_battle._hurt_in_battle.clear()
	# Step 20d: a blow of half their Health or more may scar for good, by its kind and part; the mood drops; never a light one.
	_battle.force_scar = "yes"
	var scar_mood := us.data.mood
	var scar_id := Battle.scar_for(_battle.attack_kind(foe), false)
	_check(_battle._injure(foe, us, us.data.max_hp, false, "") and us.data.scars.has(scar_id), "a heavy blow scars for good (%s)" % scar_id)
	_check(us.data.mood < scar_mood and _battle._scarred_in_battle.get(us.data, "") == scar_id, "the mood drops, and the end window will name it")
	_check(_battle.hud._log.get_parsed_text().contains("scarred for good"), "the log says so")
	_check(not _battle._scar(foe, us, 1, false, ""), "a light blow never scars")
	_battle.force_scar = ""
	for id in us.data.scars.duplicate():  # undo it, for the checks after
		var undo: Dictionary = GameData.LASTING_INJURIES[id]["stats"]
		for stat in undo:
			us.data.set(stat, int(us.data.get(stat)) - int(undo[stat]))
	us.data.scars.clear()
	us.data.tick_injuries(99.0)
	us.max_fatigue = us.data.max_fatigue()
	_battle._scarred_in_battle.clear()
	us.set_morale(GameData.Morale.STEADY)
	us.set_morale(GameData.Morale.STEADY)
	# Step 20a-2: a shield worn out breaks, its wall with it; a weapon worn out does a quarter less; every attack wears it.
	foe.data.set_gear("left_hand", "wooden_shield")
	foe.data.set_wear("left_hand", GameData.item_points("wooden_shield") - 1)
	foe.set_shield_wall(true)
	_battle._wear_shield(foe)
	_check(not foe.data.has_shield() and not foe.shield_wall and _battle.hud._log.get_parsed_text().contains("breaks apart"),
		"a shield worn out breaks, its wall with it")
	var whole := us.data.weapon_damage()
	us.data.set_wear("right_hand", 999)
	_check(us.data.worn_out("right_hand") and us.data.weapon_damage().y == roundi(whole.y * GameData.WORN_WEAPON_DAMAGE),
		"a weapon worn out does a quarter less")
	# Step 20a-3: what the armor branches do during a hit.
	foe.data.set_gear("chest", "chainmail")
	var foe_endurance := foe.data.endurance
	foe.data.endurance = 100  # step 35a: Room 0
	foe.data.test_load = 30  # a mail kit: the Medium skills in full
	foe.data.skills = ["mail_takes_it"]
	foe.mail_took = false
	var held := _battle._armor_skills_on_hit(us, foe, Vector2i(6, 10), 1, 50)
	_check(held.x == 0 and held.y == 16 and foe.mail_took, "the mail takes it: nothing through, all on the mail (%s)" % held)
	_check(_battle._armor_skills_on_hit(us, foe, Vector2i(6, 10), 1, 50) == Vector2i(6, 10), "... once between their turns")
	foe.data.skills = ["spread_the_blow"]
	foe.spread_used = 0
	_check(_battle._armor_skills_on_hit(us, foe, Vector2i(5, 99), 1, 50).y == foe.body_now() - 1, "spread the blow: the armor keeps a point, once a battle")
	foe.data.set_gear("chest", "")  # the light armor's next
	foe.data.test_load = 6
	foe.data.skills = ["only_a_scratch"]
	_check(_battle._armor_skills_on_hit(us, foe, Vector2i(8, 10), 45, 50) == Vector2i(4, 5), "only a scratch: a hit within 10 of its chance does half")
	_check(_battle._armor_skills_on_hit(us, foe, Vector2i(8, 10), 20, 50) == Vector2i(8, 10), "... a clean hit does all")
	foe.data.skills = ["step_aside"]
	foe.stepped = false
	_place(foe, us.cell + Vector2i(1, 0))
	var spot := foe.cell
	await _battle._step_aside(foe, us)
	_check(foe.cell != spot and foe.stepped, "a step aside: back one tile after a miss")
	foe.data.skills = []
	foe.data.test_load = -1
	foe.data.endurance = foe_endurance
	us.data.set_wear("right_hand", 0)
	await _battle._resolve_attack(us, foe)
	_check(int(us.data.armor_wear.get("right_hand", 0)) >= GameData.WEAPON_USE_WEAR, "an attack wears the weapon")
	us.data.set_wear("right_hand", 0)
	# Dagger: hit, and slip away.
	us.data.set_gear("right_hand", "dagger")
	us.data.skills = ["knife_and_smoke"]
	await _until(func(): await _battle._resolve_attack(us, foe), func(): return us.slipping)
	_check(us.slipping and _battle.zoc_threats(us, us.cell).is_empty(), "after a dagger's hit nobody strikes them as they leave")
	us.slipping = false
	# Axe: the swing that fells goes on into the next, once a turn.
	us.data.set_gear("right_hand", "axe")
	us.data.skills = ["carry_through"]
	_place(other, Vector2i(3, 1))
	var other_hp := other.data.hp
	await _until(func():
		foe.data.hp = 1
		us.carried = false
		await _battle._resolve_attack(us, foe), func(): return not foe.is_alive())
	_check(us.carried, "felling someone swings on into the next enemy")
	_check(not _battle.units.has(foe) and other.is_alive() and other.data.hp <= other_hp, "the fallen one is gone, the next still stands")
	# Sword: the first miss is answered, once; with the Sword song every one, and each hit adds Defense.
	us.data.set_gear("right_hand", "sword")
	us.data.skills = ["answering_steel"]
	us.ap = 9
	await _battle.use_ability(us, "answering_steel")
	_check(us.stance() == "answering_steel" and us.ap == 6, "the stance is up, for 3 AP (step 18h)")
	other.data.melee_skill = -100  # 5% to hit
	await _until(func(): await _battle._resolve_attack(other, us), func(): return not us.answering)
	_check(not us.answering, "a blow that misses is answered, and the stance is spent")
	us.data.skills = ["answering_steel", "sword_song"]
	us.answering = true
	us.song = 0
	await _until(func(): await _battle._resolve_attack(other, us), func(): return us.song >= GameData.SONG_MAX)
	_check(us.answering and us.song == GameData.SONG_MAX, "with the Sword song it stays up, and hits add 5 Defense, up to 15 (%d)" % us.song)
	us.clear_stances()
	us.song = 0
	# Crossbow: the bolt goes on.
	us.data.set_gear("right_hand", "crossbow")
	us.data.set_gear("usable", "bolt_case")  # step 23h-2
	us.data.skills = ["bolt_through"]
	_place(other, Vector2i(6, 2))
	var back: BattleUnit = foes[2]
	_place(back, Vector2i(7, 2))
	back.data.hp = 500
	await _until_hit(us, "bolt_through", other, func(): return back.data.hp < 500)
	_check(back.data.hp < 500, "a bolt that goes through wounds the one behind")
	_check(int(us.cooldowns.get("bolt_through", 0)) == 2, "and the crossbow waits")
	# Bow: the rain, picked with its key, asks about the friend under it, then falls on everyone there.
	us.data.set_gear("right_hand", "bow")
	us.data.set_gear("usable", "arrow_quiver")
	us.shots = 0
	us.data.skills = ["rain_of_arrows"]
	us.cooldowns = {}
	us.ap = us.data.max_ap
	_place(mate, Vector2i(6, 1))
	_battle.state = Battle.State.PLAYER_INPUT
	_battle._refresh_player_view()
	_press(KEY_3)
	_check(_battle.picked_action() == "rain_of_arrows" and _battle.hud._hint.text.contains("click the tile"), "the rain is picked: click a tile")
	var ap := us.ap
	_battle._on_board_click(Vector2i(1, 2))
	_check(us.ap == ap and us.cell == Vector2i(3, 2), "with it picked a click too near neither shoots nor walks")
	_battle._on_board_click(Vector2i(6, 2))
	_check(_battle.hud.is_ask_open() and us.ap == ap, "a friend under it: it asks first")
	_press(KEY_ESCAPE)
	_check(not _battle.hud.is_ask_open() and us.ap == ap, "Esc: no arrow flies")
	us.data.skills.append("eagle_eye")
	var mate_hp := mate.data.hp
	_battle._on_board_click(Vector2i(6, 2))
	_check(us.ap < ap, "with an Eagle eye, no question")
	for _i in 3000:
		await get_tree().process_frame
		if _battle.state != Battle.State.BUSY:
			break
	_check(us.picked == "" and int(us.cooldowns.get("rain_of_arrows", 0)) == 3 and mate.data.hp == mate_hp,
		"it fell, the friend unhurt; the pick is taken back and it waits 3 turns")
	# A friend hit by one's own rain brings neither XP nor deeds.
	us.data.skills = ["rain_of_arrows"]
	var dealt: int = _battle.deeds_of(us.data)["dealt"]
	var earned: int = _battle._xp.get(us.data, 0)
	await _until(func(): await _battle._resolve_attack(us, mate, false, 0, "rain_of_arrows"), func(): return mate.data.hp < mate_hp)
	_check(mate.data.hp < mate_hp and _battle.deeds_of(us.data)["dealt"] == dealt and int(_battle._xp.get(us.data, 0)) == earned,
		"an arrow in a friend's back earns nothing")
	_battle.queue_free()
	await get_tree().process_frame


## Step 18c: what the fighting styles do when a blow lands or misses, in a battle held still.
func _test_fighting_styles() -> void:
	_battle = BATTLE_SCENE.instantiate()
	add_child(_battle)
	if not await _wait_for_turn():
		_check(false, "the third battle reaches a player's turn")
		return
	var us := _battle.current
	var foes: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_ENEMY)
	var foe: BattleUnit = foes[0]
	var other: BattleUnit = foes[1]
	_battle.grid.blocked = {}
	_battle.grid.obstacles = {}
	var x := 0
	for u in _battle.units:
		_place(u, Vector2i(x % 12, 7 - x / 12))
		x += 1
		u.data.traits = []
		u.data.skills = []
		u.data.max_hp = 500
		u.data.hp = 500
		u.data.set_gear("left_hand", "")
		u.data.set_gear("right_hand", "sword")
		u.max_fatigue = 500
	us.data.melee_skill = 200
	foe.data.melee_skill = -100
	var home := Vector2i(4, 2)
	var side := Vector2i(5, 2)
	var reset := func():
		_place(us, home)
		_place(foe, side)
		foe.ap_penalty = 0
	reset.call()
	# The shield: a shove that staggers and opens the way; a wall that pushes back; the rim after the blade.
	us.data.set_gear("left_hand", "wooden_shield")
	us.data.skills = ["board_first", "shoulder_behind_it"]
	await _until(func():
		reset.call()
		await _battle._resolve_attack(us, foe, false, 0, "shield_shove"), func(): return us.board_first)
	_check(us.board_first and foe.cell == Vector2i(6, 2) and foe.ap_penalty == GameData.DAZE_AP, "a shove that hits pushes, staggers, and opens the way for the blade")
	us.board_first = false
	us.data.skills = ["wall_pushes_back"]
	us.set_shield_wall(true)
	reset.call()
	await _until(func(): await _battle._resolve_attack(foe, us), func(): return foe.cell != side)
	_check(foe.cell == Vector2i(6, 2), "a blow that misses the wall is pushed back")
	us.set_shield_wall(false)
	us.data.skills = ["rim_to_the_teeth"]
	reset.call()
	await _until(func(): await _battle._resolve_attack(us, foe), func(): return us.rimmed)
	_check(us.rimmed and _battle.hud._log.get_parsed_text().contains("shield follows into"), "the rim follows the blade, once a turn")
	# The wall that stands: kept for its fatigue, gone with the first step.
	us.data.skills = ["the_wall_stands"]
	us.set_shield_wall(true)
	us.fatigue = 0
	us.has_waited = false
	_battle._drop_stances(us)
	_check(us.shield_wall and us.wall_kept and us.fatigue == 10, "the wall stands into the next turn, for its fatigue")
	us.ap = 9
	var foe_was := foe.cell
	_place(foe, Vector2i(9, 6))  # far: no free attack to stop the step (step 20b's head roll moved the seeded rolls)
	await _battle.perform_move(us, [Vector2i(4, 1)])
	_check(us.cell == Vector2i(4, 1) and not us.shield_wall, "and drops at the first step (at %s)" % us.cell)
	_place(foe, foe_was)
	us.set_shield_wall(true)
	us.data.skills = []
	_battle._drop_stances(us)
	_check(not us.shield_wall, "without the skill it lasts one turn, as ever")
	us.data.set_gear("left_hand", "")
	# Two hands: a push after the heavy blow, an AP lost at every hit, two at a swing.
	us.data.set_gear("right_hand", "greatsword")
	us.data.skills = ["room_to_swing", "crushing_force"]
	await _until(func():
		reset.call()
		await _battle._resolve_attack(us, foe, false, 0, "overhead_cut"), func(): return foe.cell != side)
	_check(foe.cell == Vector2i(6, 2) and foe.ap_penalty == GameData.CRUSHING_AP, "a Headsman's cut that hits pushes back and costs an AP")
	us.data.skills = ["two_at_a_swing"]
	reset.call()
	_place(other, Vector2i(4, 1))
	other.data.hp = 400  # the weakest beside the target
	us.ap = 9
	us.fatigue = 0
	await _battle.perform_attack(us, foe)
	_check(_battle.hud._log.get_parsed_text().contains("The swing goes on into"), "a plain blow goes on into the one beside")
	_place(other, Vector2i(0, 7))
	# The free hand: round by the collar, a false blow and the next one, the blows read.
	us.data.set_gear("right_hand", "sword")
	reset.call()
	await _until_hit(us, "by_the_collar", foe, func(): return us.cell == side)
	_check(us.cell == side and foe.cell == home and foe.ap_penalty == GameData.DAZE_AP, "by the collar: they trade places, and it costs them 2 AP")
	reset.call()
	await _until_hit(us, "false_blow", foe, func(): return foe.opened)
	_check(foe.opened, "a feint that lands opens the guard")
	await _battle._resolve_attack(us, foe)
	_check(not foe.opened, "for one attack")
	us.data.skills = ["reads_the_arm"]
	us.read_hit = 0
	await _until(func(): await _battle._resolve_attack(foe, us), func(): return us.read_hit >= GameData.READ_MAX)
	_check(us.read_hit == GameData.READ_MAX and _battle.style_hit(us, us.cell) == 30, "each miss read: +10 to hit, up to +30")
	# Two weapons (step 18d): the other hand follows, the axe that fells swings on, the whirl strikes with both.
	us.data.set_gear("left_hand", "axe")
	us.data.skills = ["other_hand_follows"]
	us.cooldowns = {}
	foe.data.hp = 500
	reset.call()
	var told := func(text: String) -> int: return _battle.hud._log.get_parsed_text().count(text)
	var before: int = told.call("other hand follows")
	us.ap = 9
	us.fatigue = 0
	await _battle.perform_attack(us, foe)
	_check(told.call("other hand follows") == before + 1 and us.ap == 5, "after the Slash the axe follows, for no AP")
	await _battle.use_ability(us, "chop", foe)
	_check(told.call("other hand follows") == before + 2 and us.ap == 0, "after the Chop, for the axe's 5 AP, the sword")
	_check(us.data.hand == "" and us.data.forced_hand == "" and us.blow_share == 1.0, "and everything is back as it was")
	us.data.skills = ["carry_through"]
	us.carried = false
	_place(other, Vector2i(4, 1))
	await _until(func():
		us.carried = false
		foe.data.hp = 1
		await _battle._resolve_attack(us, foe), func(): return not foe.is_alive())
	_check(not us.carried, "a kill with the sword does not carry the axe through")
	us.data.skills = ["whirl_of_steel"]
	other.data.hp = 500
	us.ap = 9
	us.cooldowns = {}
	var blows: int = told.call(other.data.display_name)
	await _battle.use_ability(us, "whirl_of_steel")
	_check(us.ap == 3 and told.call(other.data.display_name) >= blows + 2, "the whirl strikes the one beside with both weapons")
	await _test_skill_actions(us, other)
	await _test_role_skills(us, other)
	await _test_origin_skills(us)
	await _test_origin_actions(us)
	await _test_special_moves(us)
	_battle.queue_free()
	await get_tree().process_frame


## Step 25e: the elf woman's special moves in a battle: each plays its own painted clip and wounds on the frame it lands on;
## the Roundhouse strikes both beside her in one swing; a parry holds the sword's painted roof.
func _test_special_moves(us: BattleUnit) -> void:
	var foes: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_ENEMY and u.is_alive()).slice(0, 2)
	if foes.size() < 2:
		foes.append(_battle.mech.summon("raider", GameData.TEAM_ENEMY, Vector2i(9, 9)))
	for u in _battle.units:
		if u != us and not foes.has(u):
			_place(u, Vector2i(18, 1 + _battle.units.find(u) % 8))
	var speed := Engine.time_scale
	Engine.time_scale = 1.5
	us.data.race_id = "elf"
	us.data.sex = "female"
	us.data.hair_look = 0
	for kit in [["left_hand", ""], ["chest", "gambeson"], ["legs", "wool_trousers"], ["feet", "leather_boots"], ["head", ""], ["hands", ""]]:
		us.data.set_gear(kit[0], kit[1])
	us.data.traits = []
	us.data.melee_skill = 400
	us.held_by = null
	us.rooted = false
	var seen := []  # [clip, whether it began anew]
	var at := {"anim": "", "clock": 0.0, "wound": -1, "other": 0, "hp": 0}
	var watch := func() -> void:
		if us.anim != at["anim"] or (us.anim != "idle" and us._anim_clock < at["clock"]):
			seen.append(us.anim)
		at["anim"] = us.anim
		at["clock"] = us._anim_clock
		if at["wound"] < 0 and foes[0].data.hp < at["hp"]:
			at["wound"] = us.sprite.frame + 1
		if at["other"] == 0 and foes[1].data.hp < at["hp"]:
			at["other"] = us.sprite.frame + 1 if us.anim == "roundhouse" else -1
	get_tree().process_frame.connect(watch)
	for t in [["war_axe", "roundhouse", 5], ["greatsword", "overhead_cut", 9], ["war_maul", "daze", 8], ["war_maul", "break_their_nerve", 7],
			["axe", "hook_shield", 10], ["club", "daze", 8], ["dagger", "find_the_gap", 8], ["dagger", "last_kindness", 9]]:
		us.data.set_gear("right_hand", t[0])
		us.data.skills = [t[1]] if ["break_their_nerve", "last_kindness"].has(t[1]) else []
		us.refresh_look()
		_place(us, Vector2i(6, 6))
		_place(foes[0], Vector2i(7, 6))
		_place(foes[1], Vector2i(5, 6))
		for tries in 8:  # (a blow may miss)
			us.ap = us.data.max_ap
			us.fatigue = 0
			us.cooldowns = {}
			for f in foes:
				f.data.max_hp = 500
				f.data.hp = 500
			seen.clear()
			at["wound"] = -1
			at["other"] = 0
			at["hp"] = 500
			await _battle.use_ability(us, t[1], null if t[1] == "roundhouse" else foes[0])
			if at["wound"] >= 0 and (at["other"] != 0 or t[1] != "roundhouse"):
				break
		if t[1] == "roundhouse":
			_check(seen.count("roundhouse") == 1 and not seen.has("attack") and mini(at["wound"], at["other"]) in [4, 5, 6] and maxi(at["wound"], at["other"]) in [6, 7, 8, 9],
				"the Roundhouse is one swing: both are wounded as it goes round, on frames %d and %d (%s)" % [at["wound"], at["other"], str(seen)])
			continue
		_check(seen.count(t[1]) == 1 and not seen.has("attack"), "%s with a %s: her own move, once (%s)" % [t[1], t[0], str(seen)])
		_check(absi(int(at["wound"]) - int(t[2])) <= 1, "... and it wounds as it lands, on frame %d (%d)" % [t[2], at["wound"]])
	get_tree().process_frame.disconnect(watch)
	us.data.skills = []
	us.data.set_gear("right_hand", "sword")
	us.refresh_look()
	us.ap = us.data.max_ap
	us.fatigue = 0
	us.cooldowns = {}
	await _battle.use_ability(us, "parry")
	await get_tree().create_timer(1.0).timeout
	_check(us.parrying and us.anim == "guard" and us.sprite.frame >= 8, "her parry holds the sword over her head (%s %d)" % [us.anim, us.sprite.frame])
	us.play_miss()
	_check(us.anim == "guard" and us.sprite.hframes == 12 and us._anim_end == 8, "a blow parried plays the blade going up")
	await get_tree().create_timer(0.5).timeout
	_check(us.anim == "guard" and us.sprite.frame >= 8, "... and back into the held guard")
	Engine.time_scale = speed


## Step 18e: the skills' actions, some picked and clicked as the player does.
func _test_skill_actions(us: BattleUnit, foe: BattleUnit) -> void:
	var mate: BattleUnit = _battle.units.filter(func(u): return u.team == GameData.TEAM_PLAYER and u != us)[0]
	us.data.set_gear("left_hand", "")
	us.data.set_gear("right_hand", "sword")
	us.data.skills = ["slip_past", "trade_places", "call_them_out", "heels_in_the_mud", "bind_the_wound", "sound_the_horn", "war_cry"]
	_place(us, Vector2i(4, 2))
	_place(foe, Vector2i(5, 2))
	_place(mate, Vector2i(3, 2))
	foe.data.hp = 500
	us.data.hp = 500
	us.set_morale(GameData.Morale.STEADY)
	mate.set_morale(GameData.Morale.STEADY)
	us.cooldowns = {}
	us.fatigue = 0
	us.ap = 9
	_battle.state = Battle.State.PLAYER_INPUT
	_battle._refresh_player_view()
	var told := func(text: String) -> int: return _battle.hud._log.get_parsed_text().count(text)
	var openings: int = told.call("open guard")
	# Slip past, picked with its key: a tile far off does nothing, the one beside is a step with no free attack.
	var keys: Array = _battle.abilities_for(us).map(func(a): return a["id"])
	_press(KEY_1 + keys.find("slip_past"))
	_check(_battle.picked_action() == "slip_past" and _battle.hud._hint.text.contains("free tile next to them"), "slip past is picked, then a tile")
	_battle._on_board_click(Vector2i(8, 5))
	_check(us.cell == Vector2i(4, 2) and us.ap == 9, "not a tile far away")
	_battle._on_board_click(Vector2i(4, 3))
	await _idle()
	_check(us.cell == Vector2i(4, 3) and us.ap == 7 and told.call("open guard") == openings and us.picked == "", "one tile for 2 AP, no free attack, the pick taken back")
	# Trade places with the friend, clicking on them.
	_place(mate, Vector2i(4, 2))
	_press(KEY_1 + keys.find("trade_places"))
	_battle._on_board_click(Vector2i(4, 2))
	await _idle()
	_check(us.cell == Vector2i(4, 2) and mate.cell == Vector2i(4, 3) and us.ap == 4 and told.call("open guard") == openings, "they trade places, 3 AP, no free attack")
	# Bind the friend's wound: some Health back, once.
	mate.data.hp = 100
	_press(KEY_1 + keys.find("bind_the_wound"))
	_battle._on_board_click(Vector2i(4, 3))
	await _idle()
	_check(mate.data.hp >= 106 and mate.data.hp <= 110 and mate.bound and not _battle.can_bind(mate), "6 to 10 Health back, once a battle (%d)" % mate.data.hp)
	# Called out, with no roll; and it lasts until the end of its next turn.
	us.ap = 9
	await _battle.use_ability(us, "call_them_out", foe)
	_check(foe.called_by == us and _battle.hud._stance_text(foe).contains("Called out by"), "called out, and the sheet says by whom")
	foe.called_by = null
	# Heels in the mud: no push, no lost AP, no stake.
	us.heels = false
	await _battle.use_ability(us, "heels_in_the_mud")
	us.ap_penalty = 0
	for effect in ["push", "daze", "root", "swing_round"]:
		await _battle._on_hit_effect(foe, us, effect)
	_check(us.heels and us.cell == Vector2i(4, 2) and us.ap_penalty == 0 and not us.rooted, "heels in the mud: not pushed, slowed, staked nor swung round")
	us.heels = false
	await _battle._on_hit_effect(foe, us, "daze")
	_check(us.ap_penalty == GameData.DAZE_AP, "without them, slowed as ever")
	us.ap_penalty = 0
	# Step 23e: a wolf's Hamstring holds them where they stand; a spider's Venom poisons a wound.
	await _battle._on_hit_effect(foe, us, "hamstring")
	_check(us.rooted and told.call("hamstrung") > 0, "hamstrung: no moving on their next turn, and the log says so")
	us.rooted = false
	foe.data.skills.append("venom")
	us.poison = 0
	_battle._origin_on_wound(foe, us)
	_check(us.poison == GameData.POISON_TURNS, "a bite of a beast with Venom poisons for %d turns" % GameData.POISON_TURNS)
	us.poison = 0
	foe.data.skills.erase("venom")
	# Step 23e-2: a dire wolf's Tearing jaws make a wound bleed; the sheet says so, and Bind the wound stops it.
	foe.data.skills.append("tearing_jaws")
	_battle._origin_on_wound(foe, us)
	_check(us.bleed == GameData.BLEED_DAMAGE and _battle.hud._stance_text(us).contains("Bleeding"), "torn: it bleeds, and the sheet says so")
	foe.data.skills.erase("tearing_jaws")
	us.bound = false
	us.spent = []
	us.ap = 9
	var hp_was: int = us.data.hp
	us.data.hp = mini(us.data.hp, us.data.max_hp - 20)
	if _battle.can_use_ability(us, "bind_the_wound"):
		_check(_battle._friend_tooltip(us, "bind_the_wound", us).contains("Stops the bleeding"), "binding a bleeding wound: the tooltip says it stops")
		await _battle.use_ability(us, "bind_the_wound", us)
		_check(us.bleed == 0 and us.bleed_turns == 0, "bound: the bleeding stops")
	else:
		_check(false, "they could bind their own wound")
	us.data.hp = hp_was
	us.bleed = 0
	us.bleed_turns = 0
	# The horn: the fleeing come back on a roll (95% here), and everyone hears it.
	mate.data.resolve = 200
	mate.set_morale(GameData.Morale.FLEEING)
	await _until(func():
		us.spent = []
		us.ap = 9
		await _battle.use_ability(us, "sound_the_horn"), func(): return mate.morale != GameData.Morale.FLEEING)
	_check(mate.morale == GameData.Morale.SHAKEN and _battle.hears_horn(mate) and _battle.hears_horn(us) and not _battle.hears_horn(foe), "the horn brings one back a step; allies hear it, enemies do not")
	# The War Cry: an enemy with no nerve loses a step.
	foe.data.resolve = -200
	foe.set_morale(GameData.Morale.STEADY)
	await _until(func():
		us.spent = []
		us.ap = 9
		us.fatigue = 0
		await _battle.use_ability(us, "war_cry"), func(): return foe.morale != GameData.Morale.STEADY)
	_check(foe.morale == GameData.Morale.SHAKEN and us.morale == GameData.Morale.STEADY, "the War Cry shakes the enemy, not its own")


## Step 18f: what the roles' skills do in the middle of a move or a blow.
func _test_role_skills(us: BattleUnit, foe: BattleUnit) -> void:
	var mate: BattleUnit = _battle.units.filter(func(u): return u.team == GameData.TEAM_PLAYER and u != us)[0]
	var x := 0
	for u in _battle.units:  # everyone else out of the way
		if u != us and u != foe and u != mate:
			_place(u, Vector2i(11, x))
			x += 1
	for u in [us, foe, mate]:
		u.data.skills = []
		u.data.max_hp = 500
		u.data.hp = 500
		u.data.melee_skill = 60
		u.data.set_gear("left_hand", "")
		u.data.set_gear("right_hand", "sword")
		u.set_morale(GameData.Morale.STEADY)
		u.called_by = null
		u.ap_penalty = 0
		u.rooted = false
		u.slipping = false
		u.heels = false
	var told := func(text: String) -> int: return _battle.hud._log.get_parsed_text().count(text)
	var ready := func(u: BattleUnit, cell: Vector2i):
		_place(u, cell)
		u.ap = 9
		u.free_steps = 0
		u.fatigue = 0
		u.slipping = false
		u.cooldowns = {}
	_battle.state = Battle.State.BUSY
	_place(mate, Vector2i(1, 6))

	# Nobody gets past: a miss stops them too, once.
	us.data.skills = ["nobody_gets_past"]
	us.data.melee_skill = -300
	await _until(func():
		us.held_fast = false
		ready.call(us, Vector2i(4, 2))
		ready.call(foe, Vector2i(5, 2))
		await _battle.perform_move(foe, [Vector2i(6, 2), Vector2i(7, 2)]), func(): return us.held_fast)
	_check(us.held_fast and foe.cell == Vector2i(5, 2) and told.call("bars the way") == 1, "nobody gets past: stopped by a miss")
	await _until(func():
		ready.call(foe, Vector2i(5, 2))
		await _battle.perform_move(foe, [Vector2i(6, 2), Vector2i(7, 2)]), func(): return foe.cell == Vector2i(7, 2))
	_check(foe.cell == Vector2i(7, 2) and told.call("bars the way") == 1, "only once: then a miss lets them go")
	# Through the gap: past the enemy, whose free attacks miss, two tiles on; the seven-league stride pays 1 AP each.
	us.data.skills = ["through_the_gap", "seven_league_stride"]
	foe.data.melee_skill = -300
	await _until(func():
		ready.call(us, Vector2i(4, 2))
		ready.call(foe, Vector2i(5, 2))
		await _battle.perform_move(us, [Vector2i(5, 2), Vector2i(6, 2), Vector2i(7, 2)]), func(): return us.cell == Vector2i(7, 2))
	_check(us.cell == Vector2i(7, 2) and foe.cell == Vector2i(5, 2) and us.ap == 6, "through the gap, 1 AP a tile")
	# Runs them ragged: their miss costs them 1 AP. Sentinel: a free attack that hits costs 2.
	us.data.skills = ["runs_them_ragged"]
	ready.call(us, Vector2i(4, 2))
	foe.ap_penalty = 0
	await _until(func(): await _battle._resolve_attack(foe, us), func(): return foe.ap_penalty > 0)
	_check(foe.ap_penalty == 1, "runs them ragged: 1 AP for the miss")
	us.data.skills = ["sentinel", "scar_tissue", "rides_the_blow"]
	us.data.melee_skill = 300
	foe.ap_penalty = 0
	await _until(func(): await _battle.free_attack(us, foe), func(): return foe.ap_penalty > 0)
	_check(foe.ap_penalty == 2, "sentinel: 2 AP off whoever it catches")
	foe.ap_penalty = 0
	# Wounds that toughen.
	us.scars = 0
	us.rode = false
	foe.data.melee_skill = 300
	await _until(func(): await _battle._resolve_attack(foe, us), func(): return us.scars > 0)
	_check(us.rode and us.scars == 1 and _battle.hud._stance_text(us).contains("Scar tissue (+%d armor)" % GameData.SCAR_POINTS), "a hit ridden, and a scar the sheet shows")
	us.data.hp = 500
	# Nothing wasted: half of a miss's fatigue back, and only of a miss's.
	us.data.skills = ["nothing_wasted"]
	us.data.melee_skill = -300
	await _until(func():
		ready.call(us, Vector2i(4, 2))
		ready.call(foe, Vector2i(5, 2))
		await _battle.use_ability(us, "slash", foe), func(): return told.call("wastes nothing") > 0)
	_check(us.fatigue == 5, "nothing wasted: 5 of 10 back (%d)" % us.fatigue)
	# On my word: the friend beside the enemy strikes too, once a turn; the enemy is marked for them.
	us.data.skills = ["on_my_word", "that_one_first"]
	us.data.melee_skill = 300
	_place(mate, Vector2i(5, 3))
	us.spoke = false
	await _until(func():
		ready.call(us, Vector2i(4, 2))
		await _battle.use_ability(us, "slash", foe), func(): return us.spoke)
	_check(us.spoke and told.call("gives the word") == 1 and foe.marked_by == us, "on my word: the friend strikes too, and the enemy is marked")
	await _battle.use_ability(us, "slash", foe)
	_check(told.call("gives the word") == 1, "once a turn")
	# They know the name, nobody saw a thing: a kill frightens the comrades beside, ends the waits and opens the way.
	var comrade: BattleUnit = _battle.units.filter(func(u): return u.team == GameData.TEAM_ENEMY and u != foe)[0]
	_place(comrade, Vector2i(6, 2))
	comrade.data.resolve = -200
	comrade.set_morale(GameData.Morale.STEADY)
	us.data.skills = ["know_the_name", "nobody_saw"]
	foe.data.hp = 1
	await _until(func():
		ready.call(us, Vector2i(4, 2))
		us.cooldowns = {"parry": 2}
		comrade.set_morale(GameData.Morale.STEADY)
		await _battle.use_ability(us, "slash", foe), func(): return not foe.is_alive())
	_check(us.cooldowns.is_empty() and us.slipping and told.call("Nobody saw") == 1, "nobody saw a thing: the waits over, the way open")
	_check(comrade.morale != GameData.Morale.STEADY, "and the comrade loses a step")


## Step 18g: what the backgrounds' and races' skills do in the middle of a move or a blow.
func _test_origin_skills(us: BattleUnit) -> void:
	var foe: BattleUnit = _battle.units.filter(func(u): return u.team == GameData.TEAM_ENEMY)[0]
	var mate: BattleUnit = _battle.units.filter(func(u): return u.team == GameData.TEAM_PLAYER and u != us)[0]
	var x := 0
	for u in _battle.units:
		u.data.skills = []
		u.data.max_hp = 500
		u.data.hp = 500
		u.data.resolve = 60
		u.ap_penalty = 0
		u.called_by = null
		u.marked_by = null
		u.set_morale(GameData.Morale.STEADY)
		if not [us, foe, mate].has(u):
			_place(u, Vector2i(11, x))
			x += 1
	var told := func(text: String) -> int: return _battle.hud._log.get_parsed_text().count(text)
	var ready := func(u: BattleUnit, cell: Vector2i):
		_place(u, cell)
		u.ap = 9
		u.free_steps = 0
		u.fatigue = 0
		u.steps_taken = 0
		u.slipping = false
		u.cooldowns = {}
	_place(mate, Vector2i(1, 6))
	us.data.melee_skill = 300
	foe.data.melee_skill = -300
	# Halt!: they stop beside, and walk on the next time.
	us.data.skills = ["halt"]
	ready.call(us, Vector2i(4, 2))
	us.halted = false
	ready.call(foe, Vector2i(6, 2))
	await _battle.perform_move(foe, [Vector2i(5, 2), Vector2i(5, 3), Vector2i(5, 4)])
	_check(foe.cell == Vector2i(5, 2) and us.halted and told.call("cries halt") == 1, "halt: they stop beside")
	# The pole pushes from two tiles away, once; the trample takes the tile.
	us.data.set_gear("right_hand", "war_spear")
	us.data.skills = ["long_pole"]
	us.poled = false
	await _until(func():
		ready.call(us, Vector2i(4, 2))
		ready.call(foe, Vector2i(6, 2))
		await _battle._resolve_attack(us, foe), func(): return us.poled)
	_check(foe.cell == Vector2i(7, 2), "the long pole: one tile back, from two away")
	us.data.set_gear("right_hand", "sword")
	us.data.skills = ["trample"]
	us.trampled = false
	await _until(func():
		ready.call(us, Vector2i(4, 2))
		ready.call(foe, Vector2i(5, 2))
		us.steps_taken = 3
		await _battle._resolve_attack(us, foe), func(): return us.trampled)
	_check(foe.cell == Vector2i(6, 2) and us.cell == Vector2i(5, 2), "trample: pushed back, and their tile taken")
	foe.data.skills = ["deck_legs"]
	us.data.skills = []
	await _battle._on_hit_effect(us, foe, "push")
	_check(foe.cell == Vector2i(6, 2) and told.call("keeps their feet") == 1, "deck legs: not pushed")
	foe.data.skills = []
	# What a hit leaves, and the sheet says it.
	us.data.skills = ["pruning_cut", "salt_in_the_wound", "nightshade"]
	await _until(func(): await _battle._resolve_attack(us, foe), func(): return foe.poison > 0)
	var says: String = _battle.hud._stance_text(foe)
	_check(foe.pruned and foe.salted and says.contains("Poisoned") and says.contains("Salt in the wound") and says.contains("Cut:"), "cut, salted and poisoned, and the sheet says so (%s)" % says)
	# Killing stroke, and the prop that holds.
	foe.poison = 0
	us.data.skills = ["killing_stroke"]
	var most: int = _battle.damage_range(us, foe).y
	mate.data.skills = ["pit_prop"]
	_place(mate, Vector2i(3, 2))
	ready.call(us, Vector2i(4, 2))
	ready.call(foe, Vector2i(5, 2))
	us.data.hp = 1
	foe.data.melee_skill = 300
	await _until(func(): await _battle._resolve_attack(foe, us), func(): return mate.prop_used)
	_check(us.is_alive() and us.data.hp == 1 and told.call("takes the weight") == 1, "the pit prop holds")
	# Step 26, Dies hard: once a battle, a death blow leaves it 1 Health; the second is not (a boar's; here on us).
	us.data.skills = ["dies_hard"]
	await _until(func(): await _battle._resolve_attack(foe, us), func(): return us.hard_used)
	_check(us.is_alive() and us.data.hp == 1 and told.call("fights on with 1 Health") == 1, "Dies hard: 1 Health left, and the log says so")
	_check(_battle._propped(us, 50) == 50, "... once a battle: the next death blow is not stopped")
	us.data.skills = []
	us.data.hp = 500
	foe.data.melee_skill = -300
	# Makes do: the first wait does not begin; the second does.
	us.data.skills = ["makes_do"]
	us.data.set_gear("right_hand", "club")
	us.made_do = false
	ready.call(us, Vector2i(4, 2))
	await _battle.use_ability(us, "daze", foe)
	_check(us.made_do and not us.cooldowns.has("daze"), "makes do: ready again at once")
	us.ap = 9
	await _battle.use_ability(us, "daze", foe)
	_check(us.cooldowns.has("daze"), "once a battle")
	us.data.set_gear("right_hand", "sword")
	# A shot, then two free tiles.
	us.data.set_gear("right_hand", "bow")
	us.data.set_gear("usable", "arrow_quiver")  # step 23h-2
	us.shots = 0
	us.data.ranged_skill = 300
	us.data.skills = ["loose_and_run"]
	us.loosed = false
	ready.call(us, Vector2i(4, 2))
	ready.call(foe, Vector2i(7, 2))
	await _battle.use_ability(us, "shoot", foe)
	_check(us.free_steps == 2 and us.loosed, "loose and run: two free tiles")
	us.data.set_gear("right_hand", "sword")
	us.free_steps = 0
	# The killing stroke, the gold and the first over the side.
	us.data.skills = ["killing_stroke", "paid_by_the_head", "first_over_the_side"]
	us.killed = false
	mate.set_morale(GameData.Morale.SHAKEN)
	foe.data.hp = most + 1
	await _until(func():
		foe.data.hp = most + 1
		ready.call(us, Vector2i(4, 2))
		ready.call(foe, Vector2i(5, 2))
		await _battle._resolve_attack(us, foe), func(): return not foe.is_alive())
	_check(not foe.is_alive() and _battle._bounty == 5, "a killing stroke, paid by the head")
	_check(mate.morale == GameData.Morale.STEADY, "first over the side: the shaken take heart")


## Step 18g-2: the six new actions, two of them picked and clicked as the player does.
func _test_origin_actions(us: BattleUnit) -> void:
	var foe: BattleUnit = _battle.units.filter(func(u): return u.team == GameData.TEAM_ENEMY)[0]
	var mate: BattleUnit = _battle.units.filter(func(u): return u.team == GameData.TEAM_PLAYER and u != us)[0]
	var told := func(text: String) -> int: return _battle.hud._log.get_parsed_text().count(text)
	for u in [us, foe, mate]:
		u.data.skills = []
		u.data.traits = []
		u.data.max_hp = 500
		u.data.hp = 500
		u.ap_penalty = 0
		u.heels = false
		u.rooted = false
		u.set_morale(GameData.Morale.STEADY)
	us.data.skills = ["cast_the_net", "dirt_in_the_eyes", "set_a_snare", "bitter_draught", "play_dead", "wind_rider"]
	us.data.melee_skill = 300
	foe.data.melee_skill = -300
	us.cooldowns = {}
	us.spent = []
	us.fatigue = 0
	us.ap = 9
	us.picked = ""
	_place(us, Vector2i(4, 2))
	_place(mate, Vector2i(3, 2))
	_place(foe, Vector2i(7, 2))
	_battle.turn_queue.erase(us)
	_battle.current = us  # (the turns have gone round since the first of these tests)
	_battle.state = Battle.State.PLAYER_INPUT
	_battle._refresh_player_view()
	var keys: Array = _battle.abilities_for(us).map(func(a): return a["id"])
	# The snare, picked with its key, on the tile clicked; the enemy who steps there stops.
	_press(KEY_1 + keys.find("set_a_snare"))
	_check(_battle.picked_action() == "set_a_snare", "the snare is picked, then a tile")
	_battle._on_board_click(Vector2i(5, 2))
	await _idle()
	_check(_battle.grid.snares.has(Vector2i(5, 2)) and us.ap == 6 and _battle.uses_left(us, "set_a_snare") == 1, "a snare on the tile, for 3 AP")
	# The draught, on a click.
	mate.fatigue = 35
	_press(KEY_1 + keys.find("bitter_draught"))
	_battle._on_board_click(Vector2i(3, 2))
	await _idle()
	_check(mate.fatigue == 15 and us.ap == 3 and not _battle.can_use_ability(us, "bitter_draught"), "20 fatigue back, once a battle")
	_battle.state = Battle.State.BUSY
	foe.ap = 9
	foe.fatigue = 0
	await _battle.perform_move(foe, [Vector2i(6, 2), Vector2i(5, 2), Vector2i(5, 3)])
	_check(foe.cell == Vector2i(5, 2) and foe.ap_penalty == 2 and not _battle.grid.snares.has(Vector2i(5, 2)) and told.call("steps into a snare") == 1, "the enemy steps into it, stops and loses 2 AP")
	foe.ap_penalty = 0
	# The net and the dirt, until they hit.
	_place(foe, Vector2i(6, 2))
	await _until(func():
		us.spent = []
		us.ap = 9
		us.fatigue = 0
		await _battle.use_ability(us, "cast_the_net", foe), func(): return foe.netted)
	_check(foe.netted and foe.rooted and _battle.hud._stance_text(foe).contains("In the net"), "the net holds, and the sheet says so")
	foe.netted = false
	foe.rooted = false
	_place(foe, Vector2i(5, 2))
	await _until(func():
		us.cooldowns = {}
		us.ap = 9
		us.fatigue = 0
		await _battle.use_ability(us, "dirt_in_the_eyes", foe), func(): return foe.blinded)
	_check(foe.blinded and foe.data.hp == 500 and _battle.hud._stance_text(foe).contains("Dirt in the eyes"), "dirt in the eyes, with no wound")
	foe.blinded = false
	# Playing dead, until the next turn begins.
	us.ap = 9
	await _battle.use_ability(us, "play_dead")
	_check(us.playing_dead and not _battle.may_strike(foe, us) and _battle.hud._stance_text(us).contains("Plays dead"), "dead to the enemy while a friend is near")
	_battle._begin_origin_turn(us)
	_check(not us.playing_dead and told.call("was not dead at all") == 1, "up again with their next turn")
	# The wind.
	us.data.traits = ["flight"]
	us.data.set_gear("chest", "")
	us.free_steps = 0
	us.ap = 9
	await _battle.use_ability(us, "wind_rider")
	_check(us.free_steps == 4 and us.ap == 9, "the wind: four free tiles for no AP")
	us.data.traits = []


## Until the battle waits for the player again.
## Step 38a: the monsters' shared mechanics at work in a real battle: a leap, a charge and a trample, someone stepping in, a
## cocoon cut open and one whose turn passes, a burrower that comes up on its turn, bones that stand up, someone summoned.
func _test_shared_mechanics() -> void:
	Game.autoplay_rounds = 0
	_battle = BATTLE_SCENE.instantiate()
	add_child(_battle)
	if not await _wait_for_turn():
		_check(false, "the mechanics' battle reaches a player's turn")
		return
	var us := _battle.current
	var foes: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_ENEMY)
	var mates: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_PLAYER and u != us)
	var foe: BattleUnit = foes[0]
	var other: BattleUnit = foes[1]
	var mate: BattleUnit = mates[0]
	_battle.fog = false
	_battle.grid.set_veil({}, false)
	_battle.grid.blocked = {}
	_battle.grid.obstacles = {}
	var x := 0
	for u in _battle.units:
		u.data.traits = []
		u.data.skills = []
		u.data.max_hp = 500
		u.data.hp = 500
		u.data.melee_skill = 300
		u.data.melee_defense = 0
		u.data.set_gear("left_hand", "")
		u.data.set_gear("right_hand", "sword")
		u.visible = true
		_place(u, Vector2i(23, x))
		x += 1
	var mech = _battle.mech
	var told := func(text: String) -> int: return _battle.hud._log.get_parsed_text().count(text)
	_battle.state = Battle.State.BUSY

	# A leap past an enemy's side: no free attack.
	_place(foe, Vector2i(3, 3))
	_place(mate, Vector2i(3, 4))
	_place(us, Vector2i(7, 3))
	var openings: int = told.call("open guard")
	await mech.leap(foe, mech.leap_cells(foe, us, 3, true)[0])
	_check(foe.cell == Vector2i(6, 3) and told.call("open guard") == openings and is_equal_approx(foe.position.x, _battle.grid.cell_to_world(foe.cell).x), "a leap lands beside its prey, with no free attack on the way")

	# A charge: runs at no AP and strikes; a levelled spear on the way stops it.
	_place(foe, Vector2i(3, 3))
	_place(mate, Vector2i(3, 12))
	foe.ap = 1
	foe.fatigue = 0
	us.data.melee_skill = -300
	var hp: int = us.data.hp
	await _until(func():
		_place(foe, Vector2i(3, 3))
		await mech.charge_into(foe, us, 4, ""), func(): return us.data.hp < hp)
	_check(foe.cell == Vector2i(6, 3) and foe.ap == 1 and foe.fatigue == 0 and us.data.hp < hp, "a charge runs up and strikes, its run paid for by the action")
	us.data.melee_skill = 300
	us.data.set_gear("right_hand", "spear")
	hp = us.data.hp
	await _until(func():
		us.spearwall = true
		us.spearwall_struck = []
		_place(foe, Vector2i(3, 3))
		await mech.charge_into(foe, us, 4, ""), func(): return foe.run_broken)
	_check(foe.cell == Vector2i(6, 3) and foe.run_broken, "a levelled one-handed spear stops the charge beside it")
	us.data.melee_skill = 3000  # its thrust always lands but 5 times in 100: a charge it breaks does no harm
	var broken := 0
	for i in 30:
		us.data.hp = 500
		us.spearwall = true
		us.spearwall_struck = []
		_place(foe, Vector2i(3, 3))
		var landed: bool = await mech.charge_into(foe, us, 4, "")
		if foe.run_broken:
			broken += 1
			_check(not landed and us.data.hp == 500, "a broken charge does not strike")
		foe.data.hp = 500
	_check(broken >= 20, "it breaks nearly every charge (%d of 30)" % broken)
	us.data.set_gear("right_hand", "war_spear")
	us.data.melee_skill = 300
	await _until(func():
		us.spearwall = true
		us.spearwall_struck = []
		_place(foe, Vector2i(3, 3))
		await mech.charge_into(foe, us, 4, ""), func(): return foe.cell == Vector2i(5, 3))
	_check(foe.cell == Vector2i(5, 3), "a two-handed one a tile sooner")
	us.data.set_gear("right_hand", "spear")
	us.spearwall = false
	us.data.set_gear("right_hand", "sword")

	# A trample: both in the way struck, and it ends behind them.
	_place(foe, Vector2i(5, 3))
	_place(us, Vector2i(7, 3))
	_place(mate, Vector2i(8, 3))
	us.data.melee_skill = -300
	mate.data.melee_skill = -300
	var blows: int = told.call("rolled")
	await mech.charge_through(foe, mech.run_through(foe, Vector2i(1, 0), 4), "")
	_check(foe.cell == Vector2i(9, 3) and told.call("rolled") >= blows + 2, "a trample strikes the two in its way and ends behind them (%s)" % foe.cell)

	# Someone on guard takes the blow, and strikes back.
	_place(us, Vector2i(5, 6))
	_place(foe, Vector2i(6, 6))
	_place(other, Vector2i(7, 6))
	us.data.melee_skill = 300
	mech.stand_guard(other)
	_check(_battle._guard_lines(us, "slash", foe).size() == 1 and _battle.hud._stance_text(other).contains("Stands guard"), "the odds and the sheet say who stands guard")
	other.data.set_gear("right_hand", "war_spear")
	hp = foe.data.hp
	var steps: int = told.call("steps in front of the blow")
	var back: int = told.call("open guard")
	await _battle._resolve_attack(us, foe)
	_check(foe.data.hp == hp and told.call("steps in front of the blow") == steps + 1 and not other.interposing, "the guard takes the blow meant for the other, once")
	_check(told.call("open guard") == back + 1, "... and strikes back")

	# Step 38b, the ants' actions at work: a hold that lasts, a crush that cannot miss, a haul, a spray, a guard, a scent, a call.
	var kits := {foe: "gold_ant", other: "ant_soldier"}
	for u in kits:
		u.data.kit_id = kits[u]
		u.data.set_gear("right_hand", GameData.KITS[kits[u]]["right_hand"])
		u.data.skills = GameData.KITS[kits[u]]["skills"].duplicate()
	var fresh := func(u: BattleUnit, cell: Vector2i):
		_place(u, cell)
		u.ap = 9
		u.fatigue = 0
		u.cooldowns = {}
		u.spent = []
	us.data.melee_skill = 0
	us.data.set_gear("chest", "chainmail")
	fresh.call(us, Vector2i(5, 6))
	fresh.call(foe, Vector2i(6, 6))
	fresh.call(other, Vector2i(5, 5))
	await _until(func():
		fresh.call(other, Vector2i(5, 5))
		await _battle.use_ability(other, "lock_jaws", us), func(): return us.held_by == other)
	_check(us.rooted and _battle.hud._stance_text(us).contains("In the jaws of"), "held, and the sheet says by whom")
	hp = us.data.hp
	us.armor_lost = 0
	fresh.call(other, Vector2i(5, 5))
	await _battle.use_ability(other, "crushing_hold", us)
	_check(us.data.hp < hp and us.layer_condition(false) >= 1, "crushed: some of it past whole mail, and the mail a condition worse")
	await _until(func():
		fresh.call(foe, Vector2i(6, 6))
		_place(us, Vector2i(5, 6))
		us.rooted = true
		await _battle.use_ability(foe, "haul_away", us), func(): return us.cell == Vector2i(6, 6))
	_check(us.cell == Vector2i(6, 6) and foe.cell == Vector2i(7, 6) and us.held_by == foe and us.rooted, "hauled out of the line, into the worker's own jaws")
	_place(foe, Vector2i(8, 6))
	mech.check_holds()
	_check(not us.rooted and told.call("let") > 0, "it steps off, and he is free")
	hp = us.data.hp
	await _until(func():
		fresh.call(foe, Vector2i(8, 6))
		await _battle.use_ability(foe, "formic_spray", us), func(): return us.data.hp < hp)
	_check(us.data.hp < hp and hp - us.data.hp <= 8, "the spray burns from two tiles off")
	fresh.call(other, Vector2i(8, 7))
	await _battle.use_ability(other, "shield_the_brood")
	_check(other.interposing and other.ap == 6 and _battle.ability_block_reason(other, "shield_the_brood") == "On guard already.", "the soldier shields the brood")
	other.interposing = false
	var queen: BattleUnit = mech.summon("ant_queen", GameData.TEAM_ENEMY, Vector2i(9, 5))
	fresh.call(queen, Vector2i(9, 5))
	await _battle.use_ability(queen, "rally_scent")
	_check(foe.rallied_by == queen and other.rallied_by == queen and _battle.hud._stance_text(foe).contains("Rallied by the queen"), "the queen rallies them")
	queen.ap = 9
	await _battle.use_ability(queen, "mark_for_the_brood", us)
	_place(foe, Vector2i(7, 6))
	_check(_battle.mech.marked(us, foe) and _battle.hud._stance_text(us).contains("Marked for the brood") and _battle._attack_tooltip(foe, us).contains("Mark for the brood"), "she marks him: the sheet and the odds say so")
	queen.ap = 9
	var many: int = _battle.units.size()
	await _battle.use_ability(queen, "call_the_brood")
	_check(_battle.units.size() == many + 1 and _battle.units[-1].position == _battle.grid.cell_to_world(_battle.units[-1].cell), "she calls a worker up")
	queen.ap_penalty = 0
	await _battle._on_hit_effect(us, queen, "off_balance")
	_check(queen.ap_penalty == 0, "nothing knocks her off balance")
	fresh.call(foe, Vector2i(8, 6))
	var figure: Dictionary = foe._anims
	foe._anims = PixelArt.beast_animations("ant_gold")  # (only its kit is an ant's here: the painted clip, for a moment)
	await _battle.use_ability(foe, "burrow")
	_check(foe.buried and foe.resting and foe.ap == 0, "a worker digs itself in, and its turn is over")
	_check(is_zero_approx(foe.modulate.a), "... gone from sight")
	mech.surface(foe, Vector2i(8, 6))
	_check(foe.anim == "burrow" and foe.sprite.frame == 6, "... and it comes up with the second half of its clip")
	await get_tree().create_timer(0.6).timeout
	_check(foe.anim == "idle" and is_equal_approx(foe.modulate.a, 1.0), "... and stands there")
	foe._anims = figure
	foe.refresh_look()
	foe.resting = false
	# Step 38c, the wolves' at work: a bite and back, a circle, a lunge, the hunt, a bone, a fling, a howl, a kill that drives on.
	us.data.melee_skill = -300
	other.data.kit_id = "wolf"
	other.data.set_gear("right_hand", "bite")
	fresh.call(us, Vector2i(5, 10))
	fresh.call(other, Vector2i(6, 10))
	openings = told.call("open guard")
	await _battle.use_ability(other, "harry", us)
	_check(other.cell == Vector2i(7, 10) and other.ap == 5 and told.call("open guard") == openings, "it harries him: a bite, a tile back, no free attack")
	fresh.call(other, Vector2i(6, 10))
	await _battle.use_ability(other, "circle_the_prey", null, Vector2i(5, 11))
	_check(other.cell == Vector2i(5, 11) and other.circled == us and told.call("open guard") == openings and _battle._attack_tooltip(other, us).contains("Circle the prey"), "it circles him, and the odds count it")
	other.data.kit_id = "warg"
	other.data.set_gear("right_hand", "warg_bite")
	fresh.call(other, Vector2i(9, 10))
	await _battle.use_ability(other, "lunge", us)
	_check(other.cell == Vector2i(6, 10) and other.ap == 4, "it lunges in from three tiles off")
	fresh.call(other, Vector2i(12, 10))
	foe.data.kit_id = "wolf"
	fresh.call(foe, Vector2i(12, 12))
	await _battle.use_ability(other, "call_the_hunt")
	_check(BattleGrid.manhattan(foe.cell, us.cell) == 7 and foe.ap == 9 and not foe.running, "it howls, and the wolf runs two tiles at us for nothing (%s)" % foe.cell)
	other.data.kit_id = "dire_wolf"
	other.data.set_gear("right_hand", "dire_bite")
	us.weakened = []
	await _until(func():
		fresh.call(other, Vector2i(6, 10))
		await _battle.use_ability(other, "bone_breaker", us), func(): return us.bone_broken)
	_check(us.weakness() == 2 and _battle.hud._stance_text(us).contains("A broken bone") and not _battle.hud._stance_text(us).contains("Weakened"), "a bone breaks, and the sheet says so")
	us.weakened = []
	us.bone_broken = false
	us.ap_penalty = 0
	await _until(func():
		fresh.call(other, Vector2i(6, 10))
		await _battle.use_ability(other, "shake_and_fling", us), func(): return us.cell != Vector2i(5, 10))
	_check(us.cell == Vector2i(4, 10) and us.ap_penalty == GameData.SWEEP_AP, "flung a tile, off balance")
	us.ap_penalty = 0
	_place(us, Vector2i(5, 10))
	_place(mate, Vector2i(4, 10))
	mate.ap_penalty = 0
	await mech.fling(other, us)
	_check(us.cell == Vector2i(5, 10) and us.ap_penalty == GameData.SWEEP_AP and mate.ap_penalty == GameData.SWEEP_AP, "flung into a friend: both off balance")
	us.ap_penalty = 0
	mate.ap_penalty = 0
	us.data.resolve = -500
	us.set_morale(GameData.Morale.STEADY)
	await _until(func():
		fresh.call(other, Vector2i(6, 10))
		await _battle.use_ability(other, "dread_howl"), func(): return us.morale != GameData.Morale.STEADY)
	_check(us.morale == GameData.Morale.SHAKEN and told.call("the blood runs cold") > 0, "the howl shakes him")
	us.set_morale(GameData.Morale.STEADY)
	mate.set_morale(GameData.Morale.STEADY)
	var was_current := _battle.current
	_battle.current = other
	other.data.skills = ["bloodlust"]
	other.ap = 1
	_battle._origin_on_kill(other, us)
	_check(other.ap == 5, "a kill gives it 4 AP at once")
	_battle.current = was_current
	# Step 38d, the spiders' at work: a pounce, a reel, a cocoon, a corrosive spit, a scuttle, a brood.
	other.data.skills = []
	other.data.kit_id = "giant_spider"
	other.data.set_gear("right_hand", "fangs")
	fresh.call(us, Vector2i(5, 10))
	_place(mate, Vector2i(1, 1))
	fresh.call(other, Vector2i(9, 10))
	await _battle.use_ability(other, "pounce", us)
	_check(BattleGrid.manhattan(other.cell, us.cell) == 1 and not _battle.can_use_ability(other, "pounce"), "it pounces from four tiles off, once")
	us.netted = true
	us.rooted = true
	fresh.call(other, Vector2i(8, 10))
	await _battle.use_ability(other, "reel_in", us)
	_check(us.cell == Vector2i(6, 10) and us.netted and us.rooted and other.ap == 6, "reeled in a tile, still in the web")
	other.data.kit_id = "spider_broodmother"
	other.data.set_gear("right_hand", "brood_fangs")
	await _until(func():
		fresh.call(other, Vector2i(7, 10))
		await _battle.use_ability(other, "cocoon", us), func(): return us.cocooned)
	_check(us.cocooned and other.ap == 3, "caught beside her, he is wrapped")
	mech.unwrap(us)
	us.netted = false
	us.rooted = false
	fresh.call(other, Vector2i(7, 10))
	await _battle.use_ability(other, "spawn")
	var brood: Array = _battle.units.filter(func(u): return u.data.kit_id == "spiderling")
	_check(brood.size() == 2 and brood[0].portrait != null and brood[0].portrait.get_width() > 8, "two spiderlings, with a figure of their own")
	await _battle.use_ability(other, "silk_the_ground", null, Vector2i(6, 10))
	_check(_battle.grid.ground.size() == 3 and other.ap == 0, "she silks the ground before her")
	_battle.grid.ground = {}
	for u in brood:
		_battle.units.erase(u)
		u.queue_free()
	other.data.kit_id = "spitting_spider"
	other.data.set_gear("right_hand", "acid_spit")
	other.data.skills = ["venom", "corrosive"]
	other.data.ranged_skill = 300
	us.data.set_gear("chest", "chainmail")
	us.armor_lost = 0
	await _until(func():
		fresh.call(other, Vector2i(8, 10))
		await _battle.use_ability(other, "spit", us), func(): return us.armor_lost > 0)
	_check(us.layer_condition(false) >= 1 and told.call("armor:") > 0, "a spit that lands takes a condition off his mail, and the log says so")
	fresh.call(other, Vector2i(7, 10))
	openings = told.call("open guard")
	await _battle.use_ability(other, "scuttle_back", null, Vector2i(10, 10))
	_check(other.cell == Vector2i(10, 10) and told.call("open guard") == openings, "it scuttles back three tiles, with no free attack")
	# Step 38e, the boars' at work: a charge, a toss, a barge into a friend, a trample, the bay, a sweep, a gouging run.
	other.data.skills = ["headlong_charge", "bristling"]
	other.data.kit_id = "boar"
	other.data.set_gear("right_hand", "tusks")
	other.data.melee_skill = 300
	us.data.set_gear("right_hand", "sword")
	fresh.call(us, Vector2i(5, 10))
	hp = us.data.hp
	fresh.call(other, Vector2i(9, 10))
	await _battle.use_ability(other, "charge", us)
	_check(other.cell == Vector2i(6, 10) and other.ap == 4, "it charges four tiles off to his side, for the action's AP alone")
	_battle._origin_on_wound(us, other)
	_check(other.bristled and _battle.hud._stance_text(other).contains("Bristling"), "wounded, it bristles, and the sheet says so")
	await _battle._resolve_attack(other, us)
	_check(not other.bristled, "... for one blow")
	await _until(func():
		fresh.call(us, Vector2i(5, 10))
		fresh.call(other, Vector2i(6, 10))
		us.ap_penalty = 0
		await _battle.use_ability(other, "toss", us), func(): return us.cell == Vector2i(7, 10))
	_check(us.cell == Vector2i(7, 10) and us.ap_penalty == GameData.SWEEP_AP, "tossed over its back, off balance")
	other.data.skills = ["dies_hard"]
	other.data.kit_id = "great_boar"
	other.data.set_gear("right_hand", "great_tusks")
	fresh.call(us, Vector2i(5, 10))
	fresh.call(other, Vector2i(6, 10))
	_place(mate, Vector2i(3, 10))
	us.ap_penalty = 0
	mate.ap_penalty = 0
	await mech.barge(other, us)
	_check(us.cell == Vector2i(4, 10) and us.ap_penalty == GameData.SWEEP_AP and mate.ap_penalty == GameData.SWEEP_AP, "barged a tile back into a friend: both off balance")
	us.ap_penalty = 0
	mate.ap_penalty = 0
	fresh.call(other, Vector2i(5, 10))
	await _battle.use_ability(other, "trample", null, Vector2i(4, 10))
	_check(other.cell == Vector2i(2, 10) and other.ap == 3, "it tramples through both of them (%s)" % other.cell)
	fresh.call(other, Vector2i(9, 12))
	await _battle.use_ability(other, "stand_at_bay")
	fresh.call(us, Vector2i(7, 12))
	openings = told.call("open guard")
	await _battle.perform_move(us, [Vector2i(8, 12)])
	_check(told.call("open guard") == openings + 1 and other.bay_struck == [us], "at bay, it gores whoever steps up to it")
	other.clear_stances()
	other.data.kit_id = "razorback"
	other.data.set_gear("right_hand", "razor_tusks")
	fresh.call(us, Vector2i(7, 10))
	fresh.call(other, Vector2i(5, 10))
	await _battle.use_ability(other, "gouging_run", null, Vector2i(6, 10))
	_check(other.cell == Vector2i(8, 10), "it gores him on the run and ends behind him")
	fresh.call(other, Vector2i(6, 10))
	_place(mate, Vector2i(6, 11))
	blows = told.call("rolled")
	await _battle.use_ability(other, "razor_sweep")
	_check(told.call("rolled") >= blows + 2, "its sweep strikes everyone beside it")
	# Step 38f, the undead's at work: a heap, a cold arrow, a barred way, a follower, a cold hand, a swap, the first wound, the last,
	# a lord's command and chill, a king's host, word and due.
	var as_kit := func(u: BattleUnit, kit_id: String, weapon: String, cell: Vector2i):
		u.data.kit_id = kit_id
		u.data.skills = GameData.KITS[kit_id]["skills"].duplicate()
		u.data.set_gear("right_hand", weapon)
		fresh.call(u, cell)
	us.data.melee_skill = 300
	as_kit.call(other, "skeleton", "rusted_sword", Vector2i(9, 12))
	await _battle.use_ability(other, "heap_of_bones")
	_check(other.heaped and other.resting and _battle.hud._stance_text(other).contains("A heap of bones"), "it falls into a heap, and its turn is over")
	other.set_heaped(false)
	other.resting = false
	fresh.call(us, Vector2i(8, 12))
	_place(mate, Vector2i(1, 1))
	other.data.melee_skill = -300
	await _battle.perform_move(us, [Vector2i(7, 12)])
	_check(other.cell == Vector2i(8, 12) and other.dogged_used and told.call("comes after") == 1, "it follows whoever steps away, at once")
	as_kit.call(other, "barrow_warden", "rusted_greatsword", Vector2i(9, 12))
	other.data.melee_skill = -300
	await _battle.use_ability(other, "none_shall_pass")
	fresh.call(us, Vector2i(7, 12))
	await _battle.perform_move(us, [Vector2i(8, 12), Vector2i(8, 11)])
	_check(us.cell == Vector2i(8, 12) and other.bay_struck == [us], "a barred way: a miss, and still he goes no farther (%s)" % us.cell)
	other.clear_stances()
	other.data.melee_skill = 300
	as_kit.call(other, "skeleton_archer", "bone_bow", Vector2i(9, 10))
	other.data.set_gear("usable", "arrow_quiver")
	other.data.ranged_skill = 300
	other.shots = 0
	fresh.call(us, Vector2i(6, 10))
	us.ap_penalty = 0
	await _until(func():
		other.shots = 0
		fresh.call(other, Vector2i(9, 10))
		await _battle.use_ability(other, "grave_cold_arrow", us), func(): return us.cold_until > 0)
	_check(us.ap_penalty >= 1 and us.cold_initiative == 10 and us.volley == [other] and _battle.hud._stance_text(us).contains("Chilled"), "a cold arrow slows him, and the volley counts it")
	us.cold_until = 0
	as_kit.call(other, "draugr", "bearded_axe", Vector2i(7, 10))
	us.fatigue = 0
	await _until(func():
		fresh.call(other, Vector2i(7, 10))
		await _battle.use_ability(other, "grave_grip", us), func(): return us.cold_grip)
	_check(us.fatigue >= 15 and _battle.breath_back(us) == 0, "a cold hand: fatigue, and no breath back")
	us.cold_grip = false
	other.unfeeling_used = false
	hp = other.data.hp
	await _until(func(): await _battle._resolve_attack(us, other), func(): return other.unfeeling_used)
	_check(other.data.hp == hp and told.call("feels nothing") == 1, "its first wound does nothing")
	as_kit.call(foe, "skeleton", "rusted_sword", Vector2i(8, 11))
	as_kit.call(other, "draugr_huscarl", "flanged_mace", Vector2i(8, 12))
	other.data.set_gear("left_hand", "legion_shield")
	await _battle.use_ability(other, "sworn_swap", foe)
	_check(other.cell == Vector2i(8, 11) and foe.cell == Vector2i(8, 12) and other.shield_wall, "a huscarl takes its place, its shield up")
	other.data.set_gear("left_hand", "")
	other.clear_stances()
	as_kit.call(other, "draugr_champion", "barrow_greatsword", Vector2i(7, 10))
	other.deathless_used = false
	other.data.hp = 3
	await _until(func(): await _battle._resolve_attack(us, other), func(): return other.deathless_used)
	_check(other.is_alive() and other.data.hp == 1 and told.call("lose heart") >= 1, "a deathless one stands with 1 Health")
	other.data.hp = 300
	await _battle.use_ability(other, "champions_challenge", us)
	_check(us.called_by == other, "it calls him out")
	us.called_by = null
	as_kit.call(other, "draugr_lord", "flanged_mace", Vector2i(7, 10))
	await _battle.use_ability(other, "command_of_the_dead", foe)
	_check(foe.gift_ap == 4 and _battle.hud._stance_text(foe).contains("4 more AP"), "a lord commands one of his: 4 AP on its next turn")
	foe.gift_ap = 0
	other.ap = 9
	await _battle.use_ability(other, "grave_chill")
	_check(us.cold_hit == 10 and _battle._attack_tooltip(us, other).contains("Grave chill"), "his chill, and the odds say so")
	us.cold_until = 0
	us.cold_hit = 0
	as_kit.call(other, "barrow_king", "flanged_mace", Vector2i(7, 10))
	many = _battle.units.size()
	await _battle.use_ability(other, "wake_the_host")
	_check(_battle.units.size() == many + 3 and _battle.units[-1].data.kit_id == "skeleton", "a king wakes three of his host")
	for u in _battle.units.slice(-3):
		_battle.units.erase(u)
		u.queue_free()
	us.data.resolve = -500
	await _until(func():
		fresh.call(other, Vector2i(7, 10))
		await _battle.use_ability(other, "word_of_the_king"), func(): return us.frozen)
	_check(us.frozen and _battle.hud._stance_text(us).contains("Frozen"), "one word, and he freezes")
	us.frozen = false
	other.data.hp = 100
	hp = us.data.hp
	await _until(func():
		fresh.call(other, Vector2i(7, 10))
		await _battle.use_ability(other, "crowns_due", us), func(): return us.data.hp < hp)
	_check(hp - us.data.hp >= 8 and hp - us.data.hp <= 12 and other.data.hp == 100 + hp - us.data.hp, "the crown's due: what he loses, the king gets")
	# Step 38g, the orcs' at work.
	other.data.race_id = "orc"
	foe.data.race_id = "orc"
	other.data.melee_skill = 300
	us.data.melee_skill = 300
	us.data.max_hp = 300
	us.data.hp = 300
	us.data.resolve = 40
	as_kit.call(other, "orc_warrior", "orc_axe", Vector2i(7, 10))
	us.ap_penalty = 0
	await _until(func():
		fresh.call(other, Vector2i(7, 10))
		await _battle.use_ability(other, "tusk_butt", us), func(): return us.ap_penalty >= 2)
	_check(us.ap_penalty >= 2 and us.orc_hit_round == _battle.round_number, "a tusk butt dazes, and a whelp may prove itself on him now")
	as_kit.call(other, "orc_bloodrager", "orc_great_cleaver", Vector2i(7, 10))
	other.data.max_hp = 300
	other.data.hp = 100
	await _battle.use_ability(other, "blood_frenzy")
	_check(other.frenzied and _battle.hud._stance_text(other).contains("Blood frenzy"), "a bloodrager goes mad")
	await _until(func(): await _battle._resolve_attack(other, us), func(): return other.data.hp > 100)
	_check(other.data.hp >= 105, "... and its blows give it Health back")
	other.frenzied = false
	as_kit.call(other, "orc_ironback", "orc_axe", Vector2i(7, 10))
	other.data.hp = 300
	await _battle.use_ability(other, "iron_advance")
	fresh.call(us, Vector2i(6, 10))
	await _battle.perform_move(other, [Vector2i(8, 10), Vector2i(9, 10)])
	_check(other.advancing and other.cell == Vector2i(9, 10), "an ironback walks through a free attack")
	other.advancing = false
	as_kit.call(other, "orc_shield_tusk", "orc_axe", Vector2i(7, 10))
	other.data.set_gear("left_hand", "orc_hide_shield")
	us.bleed = 0
	us.bleed_turns = 0
	fresh.call(us, Vector2i(6, 10))
	await _until(func():
		fresh.call(other, Vector2i(7, 10))
		await _battle.use_ability(other, "spiked_ram", us), func(): return us.bleed_turns > 0)
	_check(us.bleed == 3 and us.cell == Vector2i(5, 10), "a spiked ram pushes him back and opens a wound (%s)" % us.cell)
	us.bleed = 0
	us.bleed_turns = 0
	as_kit.call(other, "orc_axe_hurler", "orc_axe", Vector2i(8, 10))
	other.data.set_gear("left_hand", "orc_throwing_axe")
	other.throws = 0
	fresh.call(us, Vector2i(6, 10))
	await _battle.use_ability(other, "two_at_once", us)
	_check(other.data.gear("left_hand") == "" and told.call("Two at once") >= 1, "two axes in one throw, and the hand is empty")
	other.throws = 0
	as_kit.call(foe, "orc_warrior", "orc_axe", Vector2i(6, 11))
	foe.data.melee_skill = 300
	foe.ap = 0
	as_kit.call(other, "orc_warlord", "orc_axe", Vector2i(8, 11))
	hp = us.data.hp
	await _until(func():
		fresh.call(other, Vector2i(8, 11))
		await _battle.use_ability(other, "bellowed_order", foe), func(): return us.data.hp < hp)
	_check(us.data.hp < hp and foe.ap == 0, "a bellowed order: it strikes at once, for nothing")
	other.ap = 9
	await _battle.use_ability(other, "blood_oath")
	_check(foe.oath_until == _battle.round_number + 1 and _battle.hud._stance_text(foe).contains("Blood oath"), "the orcs near swear in blood")
	foe.oath_until = -1
	other.oath_until = -1
	_battle.mech.make_an_example(other)
	_check(foe.heartened_until == _battle.round_number + 1 and _battle.hud._stance_text(foe).contains("Heartened"), "an example made gives them heart")
	as_kit.call(other, "orc_warchief", "orc_headtaker", Vector2i(7, 10))
	us.ap_penalty = 0
	us.heels = false
	await _until(func():
		fresh.call(other, Vector2i(7, 10))
		await _battle.use_ability(other, "throw_down", us), func(): return us.ap_penalty >= 5)
	_check(us.ap_penalty >= 5, "thrown down: five AP gone")
	other.ap = 9
	await _battle.use_ability(other, "hunt_the_chief")
	_check(_battle.units.any(func(u): return u.team == GameData.TEAM_PLAYER and u.hunted_until == _battle.round_number + 1 and _battle.hud._stance_text(u).contains("Hunted")), "one of them is hunted")
	for u in _battle.units:
		u.hunted_until = -1
	fresh.call(foe, Vector2i(11, 10))
	fresh.call(other, Vector2i(12, 11))
	await _battle.use_ability(other, "drive_them_forward")
	_check(BattleGrid.manhattan(foe.cell, Vector2i(11, 10)) in [1, 2], "driven forward, it runs (%s)" % foe.cell)
	as_kit.call(other, "orc_great_warchief", "orc_great_cleaver", Vector2i(7, 10))
	many = _battle.units.size()
	await _battle.use_ability(other, "gather_the_clans")
	_check(_battle.units.size() == many + 2 and _battle.units[-1].data.kit_id == "orc_warrior", "the clans send two more")
	for u in _battle.units.slice(-2):
		_battle.units.erase(u)
		u.queue_free()
	other.ap = 9
	await _battle.use_ability(other, "bone_banner")
	_check(_battle.grid.banners.size() == 1 and _battle.mech.near_banner(other), "a banner of bones goes up beside it")
	us.set_morale(GameData.Morale.STEADY)
	fresh.call(us, _battle.grid.banners.keys()[0])
	await _battle.use_ability(us, "tear_it_down")
	_check(_battle.grid.banners.is_empty(), "... and he tears it down (%s)" % _battle.ability_block_reason(us, "tear_it_down"))
	fresh.call(us, Vector2i(6, 10))
	fresh.call(other, Vector2i(7, 10))
	fresh.call(foe, Vector2i(7, 11))
	foe.data.hp = 2
	us.ap_penalty = 0
	hp = us.data.hp
	await _battle.use_ability(other, "earth_shaker")
	_check(hp - us.data.hp >= 3 and hp - us.data.hp <= 6 and us.ap_penalty >= 3 and foe.is_alive() and foe.data.hp == 1, "the earth-shaker: friend and foe, and no friend dies of it")
	foe.data.hp = foe.data.max_hp
	foe.ap_penalty = 0
	foe.heartened_until = -1
	other.heartened_until = -1
	# Step 38h, the goblins' at work.
	other.data.race_id = "goblin"
	foe.data.race_id = "goblin"
	us.data.hp = 300
	as_kit.call(other, "goblin_skirmisher", "goblin_shiv", Vector2i(7, 10))
	fresh.call(us, Vector2i(6, 10))
	fresh.call(foe, Vector2i(11, 11))
	await _battle.use_ability(other, "stab_and_scurry", us)
	_check(BattleGrid.manhattan(other.cell, us.cell) == 2, "a stab, and a tile back (%s)" % other.cell)
	as_kit.call(other, "goblin_sharpshooter", "goblin_crank_bow", Vector2i(9, 10))
	other.data.set_gear("usable", "")
	other.data.supply_ammo()
	other.data.ranged_skill = 300
	us.blinded = false
	await _until(func():
		other.shots = 0
		fresh.call(other, Vector2i(9, 10))
		await _battle.use_ability(other, "eye_shot", us), func(): return us.blinded)
	_check(us.blinded, "an eye shot blinds (%s)" % _battle.ability_block_reason(other, "eye_shot"))
	us.blinded = false
	as_kit.call(other, "goblin_snarer", "goblin_sickle", Vector2i(9, 10))
	await _battle.use_ability(other, "set_a_snare", null, Vector2i(9, 9))
	_check(_battle.mech.deep_snares.has(Vector2i(9, 9)), "a snarer's snare holds")
	us.rooted = false
	fresh.call(us, Vector2i(9, 9))
	_battle._spring_snare(us)
	_check(us.rooted and _battle.mech.deep_snares.is_empty(), "... whoever steps in")
	us.rooted = false
	us.ap_penalty = 0
	as_kit.call(other, "goblin_boss", "goblin_hook_spear", Vector2i(7, 10))
	as_kit.call(foe, "goblin_pole_hand", "goblin_pole_cleaver", Vector2i(8, 10))
	foe.data.hp = 200
	foe.data.max_hp = 200
	fresh.call(us, Vector2i(6, 10))
	await _battle.use_ability(other, "whip_them_on", foe)
	_check(foe.gift_ap == 3 and foe.data.hp == 197, "the whip: AP for blood")
	foe.gift_ap = 0
	await _battle.use_ability(other, "behind_you_lads")
	_check(other.hiding and _battle.hud._stance_text(other).contains("Behind its lads"), "a boss gets behind his lads")
	other.data.hp = 200
	hp = other.data.hp
	await _until(func(): await _battle._resolve_attack(us, other), func(): return foe.data.hp < 197 or other.data.hp < hp)
	_check(not other.hiding and told.call("ducks behind") == 1, "... and the first blow is for one of them")
	other.ap = 9
	us.data.set_gear("chest", "chainmail")
	await _battle.use_ability(other, "shiny_ones_first")
	_check(_battle.units.any(func(u): return u.team == GameData.TEAM_PLAYER and u.shiny_until == _battle.round_number + 1 and _battle.hud._stance_text(u).contains("Shiny")), "a shiny one is picked")
	for u in _battle.units:
		u.shiny_until = -1
	as_kit.call(other, "goblin_overseer", "goblin_barbed_pike", Vector2i(7, 10))
	as_kit.call(foe, "goblin_archer", "goblin_bow", Vector2i(9, 10))
	foe.data.supply_ammo()
	foe.data.ranged_skill = 300
	foe.shots = 0
	hp = us.data.hp
	await _battle.use_ability(other, "loose", us)
	_check(foe.shots == 1, "loose! every bow lets go (%s)" % _battle.ability_block_reason(other, "loose"))
	fresh.call(other, Vector2i(7, 10))
	await _battle.use_ability(other, "crack_the_whip")
	_check(foe.whipped_turns == 2 and _battle.hud._stance_text(foe).contains("Whipped"), "the whip cracks")
	foe.whipped_turns = 0
	as_kit.call(other, "goblin_king", "goblin_barbed_pike", Vector2i(7, 10))
	many = _battle.units.size()
	await _battle.use_ability(other, "the_kings_teeth")
	_check(_battle.units.size() == many + 3 and _battle.units[-1].data.kit_id == "goblin_cutthroat", "the king's teeth: three cutthroats")
	for u in _battle.units.slice(-3):
		_battle.units.erase(u)
		u.queue_free()
	fresh.call(other, Vector2i(7, 10))
	await _battle.use_ability(other, "throne_of_shields")
	_check(other.throned and _battle.hud._stance_text(other).contains("Throne of shields"), "shields go up round him")
	other.clear_stances()
	await _battle.use_ability(other, "bring_me_its_head", us)
	_check(us.head_until == _battle.round_number + 1 and _battle.hud._stance_text(us).contains("their head"), "and he wants a head")
	us.head_until = -1
	other.coward_used = false
	other.data.max_hp = 300
	other.data.hp = 100
	fresh.call(foe, Vector2i(9, 10))
	await _battle.mech.royal_flight(other)
	_check(other.cell == Vector2i(9, 10) and foe.cell == Vector2i(7, 10) and other.coward_used, "badly hurt, he shoves another into his place")
	foe.data.hp = foe.data.max_hp
	other.data.race_id = "human"
	foe.data.race_id = "human"
	foe.data.skills = []
	other.data.skills = []
	us.set_morale(GameData.Morale.STEADY)
	other.data.melee_skill = -300
	us.ap_penalty = 0
	mate.ap_penalty = 0
	us.poison = 0
	_battle.turn_queue = _battle.turn_queue.filter(func(u): return _battle.units.has(u))
	other.data.kit_id = "ant_soldier"
	other.data.set_gear("right_hand", "soldier_mandibles")
	other.data.skills = ["helmet_head", "soldier_caste"]
	foe.data.kit_id = "gold_ant"
	fresh.call(foe, Vector2i(8, 6))
	for u in [_battle.units[-1], queen]:
		_battle.units.erase(u)
		u.queue_free()
	_battle.turn_queue = _battle.turn_queue.filter(func(u): return _battle.units.has(u))
	us.brood_marked_until = 0
	us.armor_lost = 0
	us.data.melee_skill = 300
	for u in kits:
		u.data.skills = []
		u.data.set_gear("right_hand", "sword")
	fresh.call(us, Vector2i(5, 6))

	# A cocoon: cut open by hand; the turn of whoever is inside passes, poisoned.
	_place(mate, Vector2i(5, 7))
	us.set_morale(GameData.Morale.STEADY)
	mech.wrap(mate)
	_check(mate._silk != null and _battle.hud._stance_text(mate).contains("In a cocoon"), "wrapped, and the sheet says so")
	_battle.state = Battle.State.PLAYER_INPUT
	us.ap = 9
	us.fatigue = 0
	_battle._refresh_player_view()
	_battle._on_ability_requested("cut_free")
	_check(_battle.picked_action() == "cut_free", "cutting free is picked like any help")
	_battle._on_board_click(mate.cell)
	await _idle()
	_check(not mate.cocooned and us.ap == 6 and told.call("out of the cocoon") == 1, "cut free for 3 AP with a sword")
	mech.wrap(mate)
	_battle.state = Battle.State.BUSY
	hp = mate.data.hp
	# The burrower's turn after it: it comes up beside someone.
	_place(foe, Vector2i(9, 9))
	mech.burrow(foe)
	_check(not foe.visible and _battle.unit_at(Vector2i(9, 9)) == null, "dug in, it is gone from the board")
	# Bones: they stand up at the start of the next round.
	var dead: BattleUnit = foes[2]
	_place(dead, Vector2i(14, 9))
	dead.data.skills = [GameData.REASSEMBLE]
	dead.data.hp = 0
	await _battle._kill_unit(dead, us, "cut")
	_check(not _battle.units.has(dead) and mech.bones.size() == 1 and _battle.grid.bones == [Vector2i(14, 9)], "it falls, and its bones are marked")
	var come: BattleUnit = mech.summon("wolf", GameData.TEAM_ENEMY, Vector2i(0, 15))
	_check(come.position == _battle.grid.cell_to_world(Vector2i(0, 15)) and come.get_parent() == _battle.entities, "the summoned stand where they came in")
	mech.weaken(us, 2, 1)
	# The rest of this round is only these; then the next round begins, everyone in it.
	_battle.turn_queue = [mate, foe]
	for u in _battle.units:
		u.data.melee_skill = -300
		u.data.initiative = 500 if u == us else 1
	_battle.turn_queue = [mate, foe]
	_battle._end_turn()
	for _i in 6000:
		await get_tree().process_frame
		if _battle.state == Battle.State.PLAYER_INPUT and _battle.current == us:
			break
	_check(_battle.state == Battle.State.PLAYER_INPUT and _battle.current == us, "the round goes on to the next")
	_check(told.call("hangs in the cocoon") >= 1 and mate.data.hp <= hp - GameData.POISON_DAMAGE, "the turn of the wrapped passes, and the poison works")
	_check(not foe.buried and foe.visible and told.call("bursts out of the ground") == 2, "the burrower came up on its turn")
	_check(_battle.units.has(dead) and dead.data.hp == 167 and dead.risen and dead.get_parent() == _battle.entities and mech.bones.is_empty() and _battle.grid.bones.is_empty(),
		"the bones stood up with a third of their Health (%d)" % dead.data.hp)
	_check(is_zero_approx(dead.sprite.rotation) and dead.sprite.modulate == Color.WHITE, "... on their feet")
	_check(us.ap == us.data.max_ap - 2 and us.weakened.is_empty(), "the weakened begin their turn with less AP (%d)" % us.ap)
	_battle.queue_free()
	await get_tree().process_frame


func _idle() -> void:
	for _i in 3000:
		await get_tree().process_frame
		if _battle.state != Battle.State.BUSY:
			return


func _place(u: BattleUnit, cell: Vector2i) -> void:
	u.cell = cell
	u.position = _battle.grid.cell_to_world(cell)


func _wait_for_turn() -> bool:
	for _i in 6000:
		await get_tree().process_frame
		if _battle.state == Battle.State.PLAYER_INPUT:
			return true
	return false


## Uses an action again and again, its wait and cost given back, until "done" (a blow may miss: 95% at the most).
func _until_hit(u: BattleUnit, id: String, target: BattleUnit, done: Callable) -> void:
	u.data.skills = [id]
	await _until(func():
		u.cooldowns = {}
		u.ap = u.data.max_ap
		u.fatigue = 0
		u.shots = 0  # step 23h-2: a full quiver each try
		await _battle.use_ability(u, id, target), done)


func _until(act: Callable, done: Callable) -> void:
	for _i in 60:
		if done.call():
			return
		await act.call()


func _space(pressed: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_SPACE
	e.physical_keycode = KEY_SPACE
	e.pressed = pressed
	Input.parse_input_event(e)  # through Input, so Input.is_key_pressed sees it held
	Input.flush_buffered_events()


## The animation speed option, Space held during an AI turn, and the beat before each AI blow.
func _test_speed() -> void:
	_check(is_equal_approx(Engine.time_scale, 8.0), "at 1x the battle keeps the speed it began with")
	BattleSettings.anim_speed = 2.0
	_battle._apply_speed()
	_check(is_equal_approx(Engine.time_scale, 16.0) and is_equal_approx(BattleUnit.time_factor, 2.0),
		"at 2x everything runs twice as fast, breathing excepted")

	# Pass turns until the AI plays one; watch for the beat (both lit up) on the way.
	var lit_blow := false
	var hurried := false
	for _i in 8000:
		await get_tree().process_frame
		if _battle.state == Battle.State.ENDED:
			break
		if _battle.state == Battle.State.PLAYER_INPUT:
			_press(KEY_SPACE)  # pass the company's turns
			continue
		if _battle._ai_turn and _battle.state == Battle.State.BUSY:
			var lit := _battle.units.filter(func(u): return u.highlighted)
			if lit.size() == 2 and lit.has(_battle.current):
				lit_blow = true
			if not hurried:
				_space(true)
				await get_tree().process_frame
				await get_tree().process_frame
				_check(_battle.hurrying and is_equal_approx(Engine.time_scale, 16.0 * BattleSettings.HURRY),
					"Space held in an AI turn hurries it (%.1f)" % Engine.time_scale)
				hurried = true
		if hurried and lit_blow:
			break
	_check(hurried, "an AI turn came to hurry")
	_check(lit_blow, "an AI blow lights up the striker and the struck first")
	_space(false)
	for _i in 600:
		await get_tree().process_frame
		if not _battle.hurrying:
			break
	_check(not _battle.hurrying and is_equal_approx(Engine.time_scale, 16.0), "letting go of Space: back to 2x")
	BattleSettings.anim_speed = 1.0
	_battle._apply_speed()


## Step 7d in a real battle: the log shows the rolls, and hovering a name lights up its unit.
func _test_log() -> void:
	var log_text := _battle.hud._log.get_parsed_text()
	_check(log_text.contains("rolled"), "the log shows each roll against the chance")
	if _battle.units.is_empty():
		return
	var u: BattleUnit = _battle.units[-1]
	_battle.hud._log.meta_hover_started.emit("unit:%d" % u.get_instance_id())
	_check(u.highlighted, "hovering a name in the log lights up its unit")
	_battle.hud._log.meta_hover_ended.emit("unit:%d" % u.get_instance_id())
	_check(not u.highlighted, "and leaving it puts it out")


## Step 17a: an action with a target (more than the plain blow: a bow's aimed shot, a shield's bash): its key picks it,
## Esc takes it back, a click on an enemy it reaches uses it, and it stays picked.
func _test_aiming() -> void:
	for _i in 8000:
		await get_tree().process_frame
		if _battle.state == Battle.State.ENDED:
			break
		if _battle.state != Battle.State.PLAYER_INPUT:
			continue
		var list: Array = _battle.abilities_for(_battle.current)
		var index := -1
		for i in list.size():
			var each: String = list[i]["id"]
			if _battle.ability_needs_target(each) and not Battle.is_plain(each) and _battle.can_use_ability(_battle.current, each):
				index = i
				break
		if index < 0:
			_press(KEY_SPACE)  # nothing to aim at yet: pass the turn
			continue
		var id: String = list[index]["id"]
		var acting: BattleUnit = _battle.current
		var ap := acting.ap
		_press(KEY_1 + index)
		_check(_battle.picked_action() == id, "the action's key picks it (%s)" % id)
		_press(KEY_ESCAPE)
		_check(_battle.picked_action() == "" and acting.ap == ap and _battle.state == Battle.State.PLAYER_INPUT, "Esc takes it back, nothing spent")
		_press(KEY_1 + index)
		var target: BattleUnit = _battle.ability_targets(acting, id)[0]
		_battle._on_board_click(target.cell)
		_check(acting.picked == id and (acting.ap < ap or _battle.current != acting), "a click on an enemy it reaches uses it, and it stays picked")
		return
	_check(false, "a turn came with an action to aim")


## Step 17b in a real battle: what a hit leaves (a daze's AP lost at the next turn, a hooked shield, a shove's push)
## and a Spearwall's free attack on whoever walks into reach.
func _test_hit_effects() -> void:
	if _battle.state == Battle.State.ENDED:
		return
	var foes: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_ENEMY and u.is_alive())
	var ours: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_PLAYER and u.is_alive())
	if foes.is_empty() or ours.is_empty():
		_check(false, "fighters left on both sides for the hit effects")
		return
	var foe: BattleUnit = foes[0]
	var us: BattleUnit = ours[0]
	await _battle._on_hit_effect(us, foe, "daze")
	_check(foe.ap_penalty == GameData.DAZE_AP, "a daze leaves the target %d AP short" % GameData.DAZE_AP)
	foe.ap_penalty = 0
	foe.data.set_gear("left_hand", "wooden_shield")
	await _battle._on_hit_effect(us, foe, "hook")
	_check(foe.shield_hooked, "a hook shield leaves the shield hooked aside")
	foe.shield_hooked = false
	# A shove: put them side by side on open ground, then push.
	var spot := Vector2i(-1, -1)
	for y in _battle.grid.height:
		for x in range(1, _battle.grid.width - 2):
			var c := Vector2i(x, y)
			if [c, c + Vector2i(1, 0), c + Vector2i(2, 0)].all(func(t): return not _battle.grid.blocked.has(t) and (_battle.unit_at(t) == null or t == us.cell or t == foe.cell)):
				spot = c
				break
		if spot.x >= 0:
			break
	if spot.x < 0:
		_check(false, "open ground for a shove")
		return
	us.cell = spot
	foe.cell = spot + Vector2i(1, 0)
	foe.position = _battle.grid.cell_to_world(foe.cell)
	await _battle._on_hit_effect(us, foe, "push")
	_check(foe.cell == spot + Vector2i(2, 0), "a shove pushes the target one tile straight back")
	# A Spearwall: the foe holds one; our man walks into its reach and draws the free attack.
	foe.data.set_gear("left_hand", "")
	foe.data.set_gear("right_hand", "spear")
	foe.spearwall = true
	us.cell = foe.cell + Vector2i(-2, 0)
	us.position = _battle.grid.cell_to_world(us.cell)
	us.ap = us.data.max_ap
	var hp_before := us.data.hp
	var before := _battle.hud._log.get_parsed_text().length()
	if not _battle.grid.blocked.has(us.cell) and _battle.unit_at(us.cell + Vector2i(1, 0)) == null:
		await _battle.perform_move(us, [us.cell + Vector2i(1, 0)])
		_check(foe.spearwall_struck.has(us), "walking into a spearwall's reach draws its free attack")
		_check(_battle.hud._log.get_parsed_text().length() > before or us.data.hp < hp_before, "and the log tells of it")
	foe.spearwall = false


## Step 19c in a real battle: a step adds its fatigue; catching breath beside an enemy draws its free attack, gives
## the breath back and ends what the fighter may do this turn.
func _test_fatigue() -> void:
	if _battle.state == Battle.State.ENDED:
		return
	var foes: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_ENEMY and u.is_alive() and not u.data.never_tires())
	var ours: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_PLAYER and u.is_alive() and not u.data.never_tires())
	if foes.is_empty() or ours.is_empty():
		_check(false, "fighters left on both sides for fatigue")
		return
	var foe: BattleUnit = foes[0]
	var us: BattleUnit = ours[0]
	# Open ground for two side by side and a tile to step to.
	var spot := Vector2i(-1, -1)
	for y in _battle.grid.height:
		for x in range(1, _battle.grid.width - 2):
			var c := Vector2i(x, y)
			if [c, c + Vector2i(1, 0), c + Vector2i(0, 1)].all(func(t): return _battle.grid.in_bounds(t) and not _battle.grid.blocked.has(t) \
					and (_battle.unit_at(t) == null or t == us.cell or t == foe.cell)) \
					and _battle.zoc_threats(us, c).all(func(e): return e == foe):  # no other enemy to stop the step
				spot = c
				break
		if spot.x >= 0:
			break
	if spot.x < 0:
		_check(false, "open ground for the fatigue test")
		return
	us.cell = spot
	us.position = _battle.grid.cell_to_world(us.cell)
	foe.cell = spot + Vector2i(1, 0)  # beside them for the breath below; out of the way for the step
	foe.position = _battle.grid.cell_to_world(foe.cell)
	foe.set_morale(GameData.Morale.FLEEING)  # a fleeing foe strikes no free attack: the step goes through
	us.ap = us.data.max_ap
	us.fatigue = 0
	us.free_steps = 0
	us.max_fatigue = 80
	us.spearwall_struck = []
	await _battle.perform_move(us, [spot + Vector2i(0, 1)])
	_check(us.fatigue == GameData.STEP_FATIGUE, "a step in battle adds %d fatigue (%d)" % [GameData.STEP_FATIGUE, us.fatigue])
	# Beside an enemy, tired: catching breath draws the enemy's free attack first, then gives the breath back.
	us.cell = spot
	us.position = _battle.grid.cell_to_world(us.cell)
	foe.cell = spot + Vector2i(1, 0)
	foe.position = _battle.grid.cell_to_world(foe.cell)
	foe.set_morale(GameData.Morale.STEADY)
	us.fatigue = 50
	us.data.hp = us.data.max_hp
	var before := _battle.hud._log.get_parsed_text()
	await _battle._catch_breath(us)
	var told := _battle.hud._log.get_parsed_text().substr(before.length())
	_check(told.contains("catch their breath") and told.contains("open guard"),
		"catching breath beside an enemy: the log tells of it and of the enemy's free attack")
	_check(not us.is_alive() or us.fatigue == 50 - GameData.CATCH_BREATH_RECOVERY, "and %d fatigue comes back (%d)" % [GameData.CATCH_BREATH_RECOVERY, us.fatigue])
	_check(us.resting and us.ap == 0 and not _battle.can_use_ability(us, us.data.action_ids()[0]), "and nothing more this turn")
	us.resting = false
	us.fatigue = 0
	us.ap = us.data.max_ap


## Step 23h-1: the Bag action: its button, its window (armor greyed out), a swap for its AP and fatigue, the log.
func _test_bag() -> void:
	if _battle.state == Battle.State.ENDED:
		return
	var ours: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_PLAYER and u.is_alive() and not u.data.never_tires())
	if ours.is_empty():
		_check(false, "someone of ours for the bag")
		return
	var us: BattleUnit = ours[0]
	var was_right: String = us.data.gear("right_hand")
	var was_left: String = us.data.gear("left_hand")
	var was_current: BattleUnit = _battle.current
	var was_state: int = _battle.state
	us.data.set_gear("right_hand", "sword")
	us.data.set_gear("left_hand", "wooden_shield")
	us.data.bag.clear()
	us.data.bag_put("helmet")
	us.ap = 9
	us.fatigue = 0
	us.resting = false
	_battle.current = us
	_battle.state = Battle.State.PLAYER_INPUT
	_check(us.data.action_ids().has(GameData.BAG_ACTION) and _battle.ability_block_reason(us, GameData.BAG_ACTION).contains("only weapons"),
		"a bag with only a helmet: the Bag action is there, and says why it cannot be used in a fight")
	us.data.bag_put("spear")
	_check(_battle.can_use_ability(us, GameData.BAG_ACTION) and _battle.action_desc(us, GameData.BAG_ACTION).contains("Spear"),
		"with a spear in it, it can, and its tooltip names what the bag holds")
	_battle._on_ability_requested(GameData.BAG_ACTION)
	_check(_battle.hud.is_bag_open() and _battle.hud.is_dialog_open(), "the Bag action opens its window")
	var helmet_take: Button = _battle.hud.find_child("BagTake_0", true, false)
	var spear_take: Button = _battle.hud.find_child("BagTake_1", true, false)
	_check(helmet_take != null and helmet_take.disabled and helmet_take.tooltip_text.contains("armor"), "the helmet cannot come out in a fight, and its button says why")
	_check(spear_take != null and not spear_take.disabled, "the spear can")
	var before: String = _battle.hud._log.get_parsed_text()
	if spear_take != null:
		spear_take.pressed.emit()
	await get_tree().process_frame
	_check(not _battle.hud.is_bag_open() and us.data.gear("right_hand") == "spear" and us.data.bag_ids() == ["helmet", "sword"]
		and us.ap == 9 - GameData.BAG_SWAP_AP and us.fatigue == int(GameData.ACTIONS[GameData.BAG_ACTION]["fatigue"]),
		"the spear comes out for %d AP, the sword goes in (%s, %d AP)" % [GameData.BAG_SWAP_AP, str(us.data.bag_ids()), us.ap])
	_check(_battle.hud._log.get_parsed_text().substr(before.length()).contains("out of the bag"), "the log tells of it")
	# Esc shuts the window.
	_battle.hud.open_bag("x", _battle.bag_entries(us), 3)
	_press(KEY_ESCAPE)
	await get_tree().process_frame
	_check(not _battle.hud.is_bag_open(), "Esc shuts the Bag window")
	us.data.bag.clear()
	us.data.set_gear("right_hand", was_right)
	us.data.set_gear("left_hand", was_left)
	us.refresh_look()
	us.ap = us.data.max_ap
	us.fatigue = 0
	_battle.current = was_current
	_battle.state = was_state


## Step 23h-3: real throws: two javelin throws empty the left hand, the button then says so, a spare comes out of the bag,
## and the battle's end gives back what was thrown.
func _test_throw() -> void:
	if _battle.state == Battle.State.ENDED:
		return
	var ours: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_PLAYER and u.is_alive() and not u.data.never_tires())
	var foes: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_ENEMY and u.is_alive())
	if ours.is_empty() or foes.is_empty():
		_check(false, "fighters on both sides for the throw")
		return
	var us: BattleUnit = ours[0]
	var foe: BattleUnit = foes[0]
	var was_right: String = us.data.gear("right_hand")
	var was_left: String = us.data.gear("left_hand")
	us.data.set_gear("right_hand", "sword")
	us.data.set_gear("left_hand", "javelin")
	us.data.bag.clear()
	us.data.bag_put("javelin")
	us.throws = 0
	us.thrown_away = []
	foe.data.hp = 999
	foe.data.max_hp = 999
	var spot := us.cell
	var foe_spot := foe.cell
	for dir in BattleGrid.DIRS:  # the foe right beside them: a throw always reaches (a javelin's least range is 1)
		var c: Vector2i = us.cell + dir
		if _battle.grid.in_bounds(c) and not _battle.grid.blocked.has(c) and _battle.unit_at(c) == null:
			_place(foe, c)
			break
	_battle._fought_by[us.data] = us
	_check(us.data.action_ids().has("throw") and _battle.throws_left(us) == 2 and _battle.action_desc(us, "throw").contains("2 of 2"),
		"a javelin in the left hand: Throw, 2 throws, and its tooltip says so")
	for i in 2:
		us.ap = 9
		us.fatigue = 0
		us.cooldowns = {}
		if _battle.ability_targets(us, "throw").has(foe):
			await _battle.use_ability(us, "throw", foe)
		else:
			_check(false, "the foe within a throw (%s to %s)" % [us.cell, foe.cell])
			break
	_check(us.data.gear("left_hand") == "" and us.thrown_away.size() == 1 and not us.data.action_ids().has("throw")
		and _battle.hud._log.get_parsed_text().contains("thrown the last"), "two throws: the hand is empty, the javelin lies on the field, the log says so")
	us.ap = 9
	_check(_battle.swap_from_bag(us, 0) and us.data.gear("left_hand") == "javelin" and us.throws == 0 and _battle.throws_left(us) == 2,
		"the spare out of the bag: two more throws")
	_battle._give_back_thrown()
	_check(us.data.bag_ids() == ["javelin"] and us.thrown_away.is_empty(), "at the end the thrown one is picked up, into the bag (the hand is full)")
	us.data.bag.clear()
	us.data.set_gear("right_hand", was_right)
	us.data.set_gear("left_hand", was_left)
	us.refresh_look()
	us.ap = us.data.max_ap
	_place(us, spot)
	if foe.is_alive():
		_place(foe, foe_spot)


## Step 23h-2: a real shot spends an arrow, and the side panel counts what is left.
func _test_ammo_shot() -> void:
	if _battle.state == Battle.State.ENDED:
		return
	var ours: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_PLAYER and u.is_alive())
	var foes: Array = _battle.units.filter(func(u): return u.team == GameData.TEAM_ENEMY and u.is_alive())
	if ours.is_empty() or foes.is_empty():
		_check(false, "fighters on both sides for the shot")
		return
	var us: BattleUnit = ours[0]
	var was_right: String = us.data.gear("right_hand")
	var was_left: String = us.data.gear("left_hand")
	var was_usable: String = us.data.gear("usable")
	us.data.set_gear("left_hand", "")
	us.data.set_gear("right_hand", "bow")
	us.data.set_gear("usable", "arrow_quiver")
	us.shots = 0
	us.ap = 9
	us.fatigue = 0
	await _battle.perform_attack(us, foes[0])
	_check(us.shots == 1, "a shot spends an arrow (%d)" % us.shots)
	_battle.hud.show_unit(us)
	_check(_battle.hud._weapon_label.text.contains("11 / 12") and _battle.hud._weapon_label.tooltip_text.contains("12 shots a battle"),
		"the side panel counts the arrows left, and says where they come from (%s)" % _battle.hud._weapon_label.text)
	us.data.set_gear("usable", "")
	_battle.hud.show_unit(us)
	_check(_battle.hud._weapon_label.text.contains("no arrows"), "with no quiver it says so")
	us.data.set_gear("right_hand", was_right)
	us.data.set_gear("left_hand", was_left)
	us.data.set_gear("usable", was_usable)
	us.shots = 0
	us.refresh_look()
	us.ap = us.data.max_ap


## A fighter with a mace, a shield and the War cry has four actions (step 17a): their buttons still fit the bottom bar.
func _test_four_abilities_fit() -> void:
	var hud := _battle.hud
	# The battle goes on playing (AI turns) while the frames pass: frozen, so no turn clears the bar mid-check.
	var speed := Engine.time_scale
	Engine.time_scale = 0.0
	for lang in ["en", "pt_BR"]:
		Loc.set_language(lang, false)
		var ids := ["bash", "shield_wall", "shield_bash", "war_cry"]  # the real ones: their icons count (14a)
		var list: Array = []
		for i in ids.size():
			var short := tr(str(GameData.ACTIONS[ids[i]]["short"]))
			list.append({"id": ids[i], "name": short, "short": short, "ap": 4, "desc": "", "reason": "", "item": "club" if i == 0 else ""})
		hud.set_player_controls(true, true)
		hud.set_abilities(list)
		await get_tree().process_frame
		await get_tree().process_frame
		var need: float = hud._bottom_bar.get_combined_minimum_size().x
		_check(hud.bar_width > 0.0 and need <= hud.bar_width + 1.0, "four action buttons fit the bottom bar, as wide as the board, in %s (%d of %d)" % [lang, need, hud.bar_width])
		# Step 14a: each shows its painted icon, and the icon again in its tooltip; a plain blow without one (17f's
		# sheet not cut) shows its weapon.
		var buttons: Array = hud._ability_box.get_children()
		var iconed := 0
		for i in buttons.size():
			var pic := SkillIcons.ability_icon(ids[i])
			if pic == null and i == 0:
				pic = PixelArt.item_texture("club")
			iconed += int(pic != null and buttons[i].icon == pic and buttons[i].get("tip_icon") == pic)
		_check(buttons.size() == 4 and iconed == 4, "every ability button has its icon, also in its tooltip (%s: %d of 4)" % [lang, iconed])
		# The icon really takes room (with expand_icon it did not count toward the width and was squeezed out).
		if not buttons.is_empty():
			var bare := UIStyle.button(buttons[0].text, 0)
			var room: float = buttons[0].get_combined_minimum_size().x - bare.get_combined_minimum_size().x
			bare.free()
			if buttons[0].text == "":  # four or more: the picture alone (17b), at its whole size
				room = buttons[0].get_combined_minimum_size().x
			_check(room >= hud.ABILITY_ICON, "the icon takes its room on the button (%s: %d px)" % [lang, room])
		var tip: Object = buttons[0]._make_custom_tooltip(buttons[0].tooltip_text) if not buttons.is_empty() and buttons[0].has_method("_make_custom_tooltip") else null
		_check(tip is Control and tip.get_child_count() == 2, "an ability's tooltip shows its icon beside the text (%s)" % lang)
		if tip is Node:
			tip.free()
		# Step 17b, and the third action since 18b: the most a fighter holds, a sword, a shield, the War cry and the breath:
		# seven buttons still fit.
		var five := ["slash", "parry", "answering_steel", "shield_wall", "shield_shove", "war_cry", "catch_breath"]
		# Step 18d: two weapons with both third actions, the whirl, the War cry and the breath: nine, in smaller buttons.
		var nine := ["slash", "parry", "answering_steel", "chop", "hook_shield", "make_kindling", "whirl_of_steel", "war_cry", "catch_breath"]
		var wide: Array = []
		for i in five.size():
			var label := tr(str(GameData.ACTIONS[five[i]]["short"]))
			wide.append({"id": five[i], "name": label, "short": label, "ap": 4, "desc": "", "reason": "", "item": "sword" if i == 0 else ""})
		hud.set_abilities(wide)
		await get_tree().process_frame
		await get_tree().process_frame
		var room_needed: float = hud._bottom_bar.get_combined_minimum_size().x
		_check(room_needed <= hud.bar_width + 1.0, "seven action buttons fit the bottom bar, as wide as the board, in %s (%d of %d)" % [lang, room_needed, hud.bar_width])
		var crowd: Array = nine.map(func(id):
			var label := tr(str(GameData.ACTIONS[id]["short"]))
			return {"id": id, "name": label, "short": label, "ap": 4, "desc": "", "reason": "", "item": ""})
		hud.set_abilities(crowd)
		await get_tree().process_frame
		await get_tree().process_frame
		room_needed = hud._bottom_bar.get_combined_minimum_size().x
		_check(room_needed <= hud.bar_width + 1.0, "nine action buttons fit too, in %s (%d of %d)" % [lang, room_needed, hud.bar_width])
		# Step 18e: every action skill on top of that: fifteen.
		for id in ["slip_past", "trade_places", "call_them_out", "heels_in_the_mud", "bind_the_wound", "sound_the_horn"]:
			var label := tr(str(GameData.ACTIONS[id]["short"]))
			crowd.append({"id": id, "name": label, "short": label, "ap": 4, "desc": "", "reason": "", "item": ""})
		hud.set_abilities(crowd)
		await get_tree().process_frame
		await get_tree().process_frame
		room_needed = hud._bottom_bar.get_combined_minimum_size().x
		_check(room_needed <= hud.bar_width + 1.0, "even fifteen, in %s (%d of %d)" % [lang, room_needed, hud.bar_width])
	Engine.time_scale = speed
	Loc.set_language("en", false)


## Step 21f: the battle's side panel, the full sheet (one of ours and an enemy) and the end window: every label that
## names a game term has a tooltip.
func _test_tooltip_audit() -> void:
	var audit := preload("res://tests/tooltip_audit.gd")
	var hud := _battle.hud
	var missing: Array = []
	var ours: BattleUnit = null
	var theirs: BattleUnit = null
	for u in _battle.units:
		if u.team == GameData.TEAM_PLAYER and ours == null:
			ours = u
		elif u.team != GameData.TEAM_PLAYER and theirs == null:
			theirs = u
	for u in [ours, theirs]:
		if u == null:
			continue
		hud.show_unit(u)
		missing.append_array(audit.untipped(hud, "panel"))
		hud.open_sheet(u)
		missing.append_array(audit.untipped(hud, "sheet"))
		hud._sheet_overlay.visible = false
	hud.show_end("Victory", true, "", "Continue", [["Ser Test", 30, 1, 12, "50 ▲", true]])
	missing.append_array(audit.untipped(hud, "end"))
	hud._end_overlay.visible = false
	var seen := {}
	for line in missing:
		seen[line] = true
	for line in seen:
		print("  no tooltip: ", line)
	_check(seen.is_empty(), "every label of the battle that names a term has a tooltip (%d without)" % seen.size())
