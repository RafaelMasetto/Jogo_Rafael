class_name BattleHUD
extends CanvasLayer
## Battle interface: turn order, unit sheet, combat log and buttons.
## All built in code so it is easy to read and change (style in ui_style.gd).

signal end_turn_requested
signal wait_requested
signal retreat_requested
signal restart_requested
## Ability button (Shield Wall, War Cry...).
signal ability_requested(id: String)

## The interface around the board, in canvas pixels: the right panel's width (from the screen's right
## edge), the top bar's height and the room the bottom bar takes under the board (see Battle._layout()).
const SIDE_PANEL_WIDTH := 456.0
const TOP_BAR_HEIGHT := 68.0
const BOTTOM_BAR_HEIGHT := 112.0
## The turn order in the top bar: where it starts (after the title and the round) and the room each
## portrait takes, separation included.
const QUEUE_LEFT := 430.0
const QUEUE_ENTRY_WIDTH := 44.0

var _root: Control
var _round_label: Label
var _queue_box: HBoxContainer
var _portrait: TextureRect
var _name_label: Label
var _class_label: Label
var _hp_bar: ProgressBar
var _hp_label: Label
var _stat_labels := {}
var _weapon_label: Label
var _weapon_desc: Label
var _log: RichTextLabel
var _hint: Label
var _btn_wait: Button
var _btn_end: Button
var _btn_retreat: Button
var _ability_box: HBoxContainer
var _shield_label: Label
var _talent_label: Label
var _injury_label: Label
var _confirm_overlay: ColorRect
var _tooltip: PanelContainer
var _tooltip_label: Label
var _end_overlay: ColorRect
var _end_title: Label
var _end_body: Label
var _end_scroll: ScrollContainer
var _end_button: Button
var _end_panel: PanelContainer
var _bottom_bar: PanelContainer
var _shown_unit: BattleUnit = null


func _ready() -> void:
	layer = 10
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UIStyle.make_theme()
	add_child(_root)
	_build_top_bar()
	_build_side_panel()
	_build_bottom_bar()
	_tooltip = UIStyle.tooltip_panel()
	_tooltip_label = UIStyle.label("", 15)
	_tooltip.add_child(_tooltip_label)
	_root.add_child(_tooltip)
	_build_confirm_panel()
	_build_end_panel()
	# A window resized, or the interface size changed: keep the end window fitted and centered.
	_root.resized.connect(_on_root_resized)


func _unhandled_key_input(event: InputEvent) -> void:
	# Esc closes the retreat window without retreating.
	if _confirm_overlay.visible and event.is_pressed() and (event as InputEventKey).keycode == KEY_ESCAPE:
		_confirm_overlay.visible = false
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if _tooltip.visible:
		_place_tooltip()


# ------------------------------------------------------------------ API used by the battle

func set_round(n: int) -> void:
	_round_label.text = tr("Round %d") % n


func log_message(text: String) -> void:
	_log.append_text(text + "\n")
	if Game.print_battle_log:
		print("  | ", _strip_bbcode(text))


## Strips the color tags ([color=...]) to print to the console.
static func _strip_bbcode(text: String) -> String:
	var re := RegEx.create_from_string("\\[/?[a-z]+(=[^\\]]*)?\\]")
	return re.sub(text, "", true)


func update_queue(current: BattleUnit, queue: Array) -> void:
	UIStyle.clear_children(_queue_box)
	var list: Array = []
	if current != null and is_instance_valid(current) and current.is_alive():
		list.append(current)
	list.append_array(queue)
	# As many as the top bar has room for; the rest are counted ("+3").
	var room := maxi(4, floori((UIStyle.screen_size().x - QUEUE_LEFT) / QUEUE_ENTRY_WIDTH))
	var shown := list.size() if list.size() <= room else room - 1
	for i in shown:
		var u: BattleUnit = list[i]
		var box := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.29, 0.11, 0.09)
		if u.team == GameData.TEAM_PLAYER:
			sb.bg_color = Color(0.12, 0.24, 0.12) if u.ally else Color(0.1, 0.19, 0.31)
		sb.border_color = Color(0.95, 0.76, 0.3) if i == 0 else Color(0.42, 0.35, 0.28)
		if u.vip and i > 0:
			sb.border_color = Color(0.85, 0.68, 0.3)
		sb.set_border_width_all(3 if i == 0 else 2)
		sb.set_content_margin_all(2)
		box.add_theme_stylebox_override("panel", sb)
		box.tooltip_text = "%s (%s)" % [u.data.display_name, u.data.full_title()]
		if u.ally:
			box.tooltip_text += " — " + (tr("must survive") if u.vip else tr("ally"))
		if u.is_fleeing():
			box.modulate = Color(1, 1, 1, 0.5)
			box.tooltip_text += " — " + tr("fleeing")
		var pic := TextureRect.new()
		pic.texture = u.portrait
		pic.custom_minimum_size = Vector2(32, 40)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(pic)
		_queue_box.add_child(box)
	if shown < list.size():
		var more := UIStyle.label("+%d" % (list.size() - shown), 15, UIStyle.MUTED)
		more.tooltip_text = tr("%d more act later this round.") % (list.size() - shown)
		more.mouse_filter = Control.MOUSE_FILTER_PASS
		_queue_box.add_child(more)


func show_unit(u: BattleUnit) -> void:
	if u == null or not is_instance_valid(u) or u.data == null:
		return
	_shown_unit = u
	var d := u.data
	var w := d.weapon()
	_portrait.texture = u.portrait
	_name_label.text = d.display_name
	var side := tr("Enemy")
	if u.team == GameData.TEAM_PLAYER:
		side = tr("Your company")
		if u.ally:
			side = tr("Ally, must survive") if u.vip else tr("Ally")
			if u.data.is_object():
				side = tr("Cargo, guard it")
	_class_label.text = tr("%s  ·  Level %d  ·  %s") % [d.full_title(), d.level, side]
	_hp_bar.max_value = d.max_hp
	_hp_bar.value = d.hp
	_hp_bar.add_theme_stylebox_override("fill", UIStyle.flat(GameData.hp_color(float(d.hp) / float(d.max_hp))))
	_hp_label.text = tr("Health: %d / %d") % [d.hp, d.max_hp]
	var ap_now := u.ap if u.active else d.max_ap
	_stat_labels["ap"].text = "%d / %d" % [ap_now, d.max_ap]
	_stat_labels["armor"].text = str(d.total_armor())
	_stat_labels["melee"].text = str(d.melee_skill)
	_stat_labels["defense"].text = _defense_text(u, false)
	_stat_labels["ranged"].text = str(d.ranged_skill)
	_stat_labels["ranged_defense"].text = _defense_text(u, true)
	_stat_labels["initiative"].text = str(d.current_initiative())
	if int(w["min_range"]) == d.max_range():
		_stat_labels["range"].text = str(d.max_range())
	else:
		_stat_labels["range"].text = "%d-%d" % [w["min_range"], d.max_range()]
	_stat_labels["resolve"].text = str(d.morale_resolve())
	_stat_labels["morale"].text = GameData.morale_name(u.morale, u.data.is_female())
	var morale_colors := [UIStyle.TEXT, Color(0.96, 0.72, 0.22), UIStyle.BAD]
	_stat_labels["morale"].add_theme_color_override("font_color", morale_colors[u.morale])
	_weapon_label.text = tr("%s  —  damage %d-%d, %d AP") % [GameData.item_name(d.weapon_id), d.weapon_damage().x, d.weapon_damage().y, d.attack_ap()]
	_weapon_desc.text = GameData.item_desc(d.weapon_id)
	_shield_label.visible = d.has_shield()
	if d.has_shield():
		_shield_label.text = tr("%s: defense +%d, ranged +%d") % [GameData.item_name(d.shield_id), d.shield_defense(false), d.shield_defense(true)]
		if u.shield_wall:
			_shield_label.text += "  ·  " + tr("Shield Wall (+%d)") % (GameData.SHIELD_WALL_BONUS + d.talent_mod("shield_wall"))
	# Race trait (always) and talents (if any).
	var race_trait := GameData.race_trait(d.race_id)
	var trait_text := tr("Trait: %s") % race_trait["name"] if race_trait["name"] != "" else ""
	if d.has_trait("flight") and not d.can_fly():
		trait_text += " " + tr("(too heavy to fly)")
	elif u.free_steps > 0 and u.active:
		trait_text += " " + tr("(%d free tile(s))") % u.free_steps
	if not d.talents.is_empty():
		trait_text += ("  ·  " if trait_text != "" else "") + tr("Talents: %s") % d.talent_names()
	_talent_label.visible = trait_text != ""
	_talent_label.text = trait_text
	_talent_label.tooltip_text = race_trait["desc"]
	_talent_label.mouse_filter = Control.MOUSE_FILTER_PASS
	_injury_label.visible = not d.injuries.is_empty()
	_injury_label.text = tr("Wounded: %s") % ", ".join(d.injuries.map(func(inj): return d.injury_text(inj)))


## Total defense (stat + shield + wall); in parentheses, how much of it comes from the shield.
func _defense_text(u: BattleUnit, ranged: bool) -> String:
	var d := u.data
	var wall := GameData.SHIELD_WALL_BONUS + d.talent_mod("shield_wall") if u.shield_wall and d.has_shield() else 0
	var extra := d.shield_defense(ranged) + wall
	var total := d.defense(ranged) + wall
	if extra == 0:
		return str(total)
	return "%d (+%d)" % [total, extra]


func refresh() -> void:
	if _shown_unit != null and is_instance_valid(_shown_unit):
		show_unit(_shown_unit)


func set_player_controls(enabled: bool, can_wait: bool) -> void:
	_btn_end.disabled = not enabled
	_btn_wait.disabled = not (enabled and can_wait)
	_btn_retreat.disabled = not enabled
	if not enabled:
		_confirm_overlay.visible = false
		set_abilities([])
	if enabled:
		_hint.text = tr("Your turn! Blue: move. Red: attack. Amber border: leaving it gives the enemy a free attack. Hover to see the odds.")
	else:
		_hint.text = tr("Please wait... the fighters are acting.")


## Ability buttons of whoever is acting. Each item: {"id", "name", "short", "ap", "desc", "reason"}
## (empty "reason" = can be used now). Keys 1, 2... follow the order of the list.
func set_abilities(list: Array) -> void:
	UIStyle.clear_children(_ability_box)
	for i in list.size():
		var a: Dictionary = list[i]
		var id: String = a["id"]
		var b := UIStyle.button(tr("%s %d AP  [%d]") % [a["short"], a["ap"], i + 1], 150)
		var reason: String = a["reason"]
		b.disabled = reason != ""
		b.tooltip_text = tr("%s (%d AP)\n%s") % [a["name"], a["ap"], a["desc"]]
		if reason != "":
			b.tooltip_text += "\n" + tr("Not now: %s") % reason
		b.pressed.connect(func(): ability_requested.emit(id))
		_ability_box.add_child(b)


func set_hint(text: String) -> void:
	_hint.text = text


func is_dialog_open() -> bool:
	return _confirm_overlay.visible


func open_retreat_dialog() -> void:
	set_tooltip("")
	_confirm_overlay.visible = true


func set_tooltip(text: String) -> void:
	UIStyle.set_tooltip_text(_tooltip_label, text)
	_tooltip.visible = text != ""
	if _tooltip.visible:
		_tooltip.reset_size()
		_place_tooltip()


## "good": victory (golden title); otherwise, red title (retreat or defeat).
func show_end(title: String, good: bool, body: String, button_text: String) -> void:
	set_tooltip("")
	set_player_controls(false, false)
	_hint.text = ""
	_end_title.text = title
	_end_title.add_theme_color_override("font_color", Color(0.95, 0.76, 0.3) if good else UIStyle.BAD)
	_end_body.text = body
	_end_button.text = button_text
	_end_overlay.visible = true
	_fit_end_panel.call_deferred()


## The window grows with the text (big company = long list) and stays centered.
func _fit_end_panel() -> void:
	# A long report (big company, much loot) scrolls instead of running off the screen.
	_end_scroll.custom_minimum_size.y = minf(_end_body.get_combined_minimum_size().y, UIStyle.screen_size().y - 260.0)
	_end_panel.size = Vector2(560, 0)
	_end_panel.reset_size()
	_end_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	_end_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_end_panel.grow_vertical = Control.GROW_DIRECTION_BOTH


func _on_root_resized() -> void:
	if _end_overlay.visible:
		_fit_end_panel()


## Puts the bottom bar under the board, as wide as it (the battle calls it whenever the board moves).
func layout(board: Rect2) -> void:
	_bottom_bar.position = Vector2(board.position.x - 6.0, board.end.y + 12.0)
	_bottom_bar.size = Vector2(board.size.x + 12.0, 106)


# ------------------------------------------------------------------ building

func _build_top_bar() -> void:
	var bar := PanelContainer.new()
	_root.add_child(bar)
	# Across the top, as wide as the screen.
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = TOP_BAR_HEIGHT
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	bar.add_child(row)
	row.add_child(UIStyle.label("LÂMINAS DE ALUGUEL", 20, UIStyle.GOLD))
	row.add_child(VSeparator.new())
	_round_label = UIStyle.label(tr("Round %d") % 1, 18)
	row.add_child(_round_label)
	row.add_child(VSeparator.new())
	row.add_child(UIStyle.label(tr("Order:"), 15, UIStyle.MUTED))
	_queue_box = HBoxContainer.new()
	_queue_box.add_theme_constant_override("separation", 4)
	row.add_child(_queue_box)


func _build_side_panel() -> void:
	var panel := PanelContainer.new()
	_root.add_child(panel)
	# Down the right edge, from under the top bar to the bottom.
	panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	panel.offset_left = -SIDE_PANEL_WIDTH
	panel.offset_right = -24
	panel.offset_top = TOP_BAR_HEIGHT + 16.0
	panel.offset_bottom = -16
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	col.add_child(head)
	var frame := UIStyle.portrait(null, Vector2(64, 80))
	_portrait = frame.get_child(0)
	head.add_child(frame)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(info)
	_name_label = UIStyle.label("", 20, UIStyle.GOLD)
	_class_label = UIStyle.label("", 14, UIStyle.MUTED)
	_hp_bar = UIStyle.hp_bar(1, 1, Vector2(0, 14))
	_hp_label = UIStyle.label("", 14)
	info.add_child(_name_label)
	info.add_child(_class_label)
	info.add_child(_hp_bar)
	info.add_child(_hp_label)

	var stats := GridContainer.new()
	stats.columns = 4
	stats.add_theme_constant_override("h_separation", 10)
	stats.add_theme_constant_override("v_separation", 2)
	col.add_child(stats)
	var entries := [
		["ap", tr("Action points")], ["armor", tr("Armor")],
		["melee", tr("Attack")], ["defense", tr("Defense")],
		["ranged", tr("Aim")], ["ranged_defense", tr("Ranged Def.")],
		["initiative", tr("Initiative")], ["range", tr("Range")],
		["resolve", tr("Resolve")], ["morale", tr("Morale")],
	]
	for entry in entries:
		stats.add_child(UIStyle.label(entry[1], 14, UIStyle.MUTED))
		var value := UIStyle.label("-", 15)
		value.custom_minimum_size = Vector2(56, 0)
		stats.add_child(value)
		_stat_labels[entry[0]] = value

	_weapon_label = UIStyle.label("", 15, UIStyle.GOLD)
	_weapon_desc = UIStyle.wrapped_label("", 13)
	col.add_child(_weapon_label)
	col.add_child(_weapon_desc)
	_shield_label = UIStyle.wrapped_label("", 13, Color(0.7, 0.82, 0.95))
	_shield_label.visible = false
	col.add_child(_shield_label)
	_talent_label = UIStyle.wrapped_label("", 13, Color(0.85, 0.78, 0.55))
	_talent_label.visible = false
	col.add_child(_talent_label)
	_injury_label = UIStyle.wrapped_label("", 13, UIStyle.BAD)
	_injury_label.visible = false
	col.add_child(_injury_label)
	col.add_child(HSeparator.new())
	col.add_child(UIStyle.label(tr("Combat log"), 15, UIStyle.GOLD))
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_log)


func _build_bottom_bar() -> void:
	# Two rows: the hint on top; abilities (on the left) and turn buttons below.
	var bar := PanelContainer.new()
	_root.add_child(bar)
	_bottom_bar = bar  # placed under the board by layout()
	bar.position = Vector2(26, 608)
	bar.size = Vector2(780, 106)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	bar.add_child(col)
	_hint = UIStyle.wrapped_label("", 14)
	_hint.custom_minimum_size = Vector2(750, 0)
	col.add_child(_hint)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	col.add_child(row)
	_ability_box = HBoxContainer.new()
	_ability_box.add_theme_constant_override("separation", 8)
	_ability_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_ability_box)
	_btn_wait = UIStyle.button(tr("Wait  [W]"), 130)
	_btn_wait.tooltip_text = tr("Moves your turn to the end of this round's queue (only before acting).")
	_btn_wait.pressed.connect(func(): wait_requested.emit())
	row.add_child(_btn_wait)
	_btn_end = UIStyle.button(tr("End turn  [Space]"), 210)
	_btn_end.pressed.connect(func(): end_turn_requested.emit())
	row.add_child(_btn_end)
	_btn_retreat = UIStyle.button(tr("Retreat"), 90)
	_btn_retreat.tooltip_text = tr("Pull the company out of the fight (asks for confirmation).")
	_btn_retreat.pressed.connect(open_retreat_dialog)
	row.add_child(_btn_retreat)


## "Retreat from battle?" window (the retreat only happens after confirming).
func _build_confirm_panel() -> void:
	_confirm_overlay = ColorRect.new()
	_confirm_overlay.color = Color(0, 0, 0, 0.55)
	_confirm_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_confirm_overlay.visible = false
	_root.add_child(_confirm_overlay)
	var panel := PanelContainer.new()
	_confirm_overlay.add_child(panel)
	panel.size = Vector2(520, 0)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	panel.add_child(col)
	var title := UIStyle.label(tr("Retreat from battle?"), 26, UIStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	var survive := int(round(float(GameData.SURVIVE_CHANCE[GameData.Outcome.RETREAT]) * 100.0))
	var text := UIStyle.label(tr("Every enemy next to your men gets a free attack.\nNo loot and no victory XP (damage XP is kept).\nThose who fell have only a %d%% chance of being rescued alive.\nThe warband stays on the map with whoever is left.") % survive, 15)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(text)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	var yes := UIStyle.button(tr("Retreat"), 180)
	yes.pressed.connect(func():
		_confirm_overlay.visible = false
		retreat_requested.emit())
	var no := UIStyle.button(tr("Keep fighting"), 220)
	no.pressed.connect(func(): _confirm_overlay.visible = false)
	buttons.add_child(yes)
	buttons.add_child(no)
	col.add_child(buttons)
	panel.reset_size()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)


func _build_end_panel() -> void:
	_end_overlay = ColorRect.new()
	_end_overlay.color = Color(0, 0, 0, 0.6)
	_end_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_end_overlay.visible = false
	_root.add_child(_end_overlay)
	var panel := PanelContainer.new()
	_end_overlay.add_child(panel)
	panel.custom_minimum_size = Vector2(560, 300)
	panel.size = Vector2(560, 300)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	_end_panel = panel
	var col := VBoxContainer.new()
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 16)
	panel.add_child(col)
	_end_title = UIStyle.label("", 44)
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_body = UIStyle.label("", 15)
	_end_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# No autowrap: the lines already come separated, and the window fits the text.
	_end_button = UIStyle.button(tr("New battle"), 220)
	_end_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_end_button.pressed.connect(func(): restart_requested.emit())
	col.add_child(_end_title)
	_end_scroll = ScrollContainer.new()
	_end_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_end_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_end_scroll.add_child(_end_body)
	col.add_child(_end_scroll)
	col.add_child(_end_button)


func _place_tooltip() -> void:
	var mouse := Game.screenshot_mouse if Game.screenshot_mouse.x >= 0.0 else _root.get_local_mouse_position()
	var pos := mouse + Vector2(22, 18)
	var sz := _tooltip.size
	var screen := UIStyle.screen_size()
	pos.x = minf(pos.x, screen.x - sz.x - 6.0)
	pos.y = minf(pos.y, screen.y - sz.y - 6.0)
	_tooltip.position = pos
