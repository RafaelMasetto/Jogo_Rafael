extends Node
## The battle's keys and clicks, sent as real input events to a real battle (the standalone one):
## Tab and Shift+Tab pick targets even with a button focused, Enter strikes, F1 and Esc open and close
## the key list, and a click on an enemy out of reach walks there and strikes (or asks first).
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
	Game.debug_skills = ["aimed_shot", "shield_bash", "wide_swing"]  # step 12f: everyone knows the techniques
	_battle = BATTLE_SCENE.instantiate()
	add_child(_battle)
	await _test_keys()
	await _test_speed()
	_test_log()
	await _test_aiming()
	await _test_four_abilities_fit()
	_battle.queue_free()
	await get_tree().process_frame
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
	_press(KEY_TAB)
	_check(_battle._key_target == targets[0], "with a window open, Tab does nothing")
	_press(KEY_ESCAPE)
	_check(not hud.is_sheet_open(), "Esc closes it")

	# Enter strikes the picked enemy: at once, or after a walk, or a question first.
	var target: BattleUnit = targets[0]
	var acting := _battle.current
	var ap := acting.ap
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
	focused.queue_free()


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


## Step 12f: an ability with a target: its key starts the aiming, Esc takes it back, a click on a lit enemy uses it.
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
			if _battle.ability_needs_target(list[i]["id"]) and _battle.can_use_ability(_battle.current, list[i]["id"]):
				index = i
				break
		if index < 0:
			_press(KEY_SPACE)  # nothing to aim at yet: pass the turn
			continue
		var id: String = list[index]["id"]
		var acting: BattleUnit = _battle.current
		var ap := acting.ap
		_press(KEY_1 + index)
		_check(_battle._aiming == id, "the ability's key starts picking a target (%s)" % id)
		_press(KEY_ESCAPE)
		_check(_battle._aiming == "" and acting.ap == ap and _battle.state == Battle.State.PLAYER_INPUT, "Esc takes it back, nothing spent")
		_press(KEY_1 + index)
		var target: BattleUnit = _battle.ability_targets(acting, id)[0]
		_battle._on_board_click(target.cell)
		_check(_battle._aiming == "" and (acting.ap < ap or _battle.current != acting), "a click on a lit enemy uses it")
		return
	_check(false, "a turn came with an ability to aim")


## Step 12f: a fighter with a shield and an axe may have four abilities: their buttons still fit the bottom bar.
func _test_four_abilities_fit() -> void:
	var hud := _battle.hud
	for lang in ["en", "pt_BR"]:
		Loc.set_language(lang, false)
		var shorts := [tr("Wall"), tr("Bash"), tr("Cry"), tr("Swing")]
		var ids := ["shield_wall", "shield_bash", "war_cry", "wide_swing"]  # the real ones: their icons count (14a)
		var list: Array = []
		for i in shorts.size():
			list.append({"id": ids[i], "name": shorts[i], "short": shorts[i], "ap": 4, "desc": "", "reason": ""})
		hud.set_player_controls(true, true)
		hud.set_abilities(list)
		await get_tree().process_frame
		await get_tree().process_frame
		var need: float = hud._bottom_bar.get_combined_minimum_size().x
		_check(need <= hud._bottom_bar.size.x + 1.0, "four ability buttons fit the bottom bar in %s (%d of %d)" % [lang, need, hud._bottom_bar.size.x])
		# Step 14a: each shows its painted icon, and the icon again in its tooltip.
		var buttons: Array = hud._ability_box.get_children()
		var iconed := 0
		for i in buttons.size():
			var pic := SkillIcons.ability_icon(ids[i])
			iconed += int(pic != null and buttons[i].icon == pic and buttons[i].get("tip_icon") == pic)
		_check(buttons.size() == 4 and iconed == 4, "every ability button has its icon, also in its tooltip (%s: %d of 4)" % [lang, iconed])
		# The icon really takes room (with expand_icon it did not count toward the width and was squeezed out).
		if not buttons.is_empty():
			var bare := UIStyle.button(buttons[0].text, 0)
			var room: float = buttons[0].get_combined_minimum_size().x - bare.get_combined_minimum_size().x
			bare.free()
			_check(room >= hud.ABILITY_ICON, "the icon takes its room on the button (%s: %d px)" % [lang, room])
		var tip: Object = buttons[0]._make_custom_tooltip(buttons[0].tooltip_text) if not buttons.is_empty() and buttons[0].has_method("_make_custom_tooltip") else null
		_check(tip is Control and tip.get_child_count() == 2, "an ability's tooltip shows its icon beside the text (%s)" % lang)
		if tip is Node:
			tip.free()
	Loc.set_language("en", false)
