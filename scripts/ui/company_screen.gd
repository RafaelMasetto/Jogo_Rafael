class_name CompanyScreen
extends VBoxContainer
## Company screen: each mercenary's sheet, gear, stash and leveling up.
## Lives inside the world map window (see WorldHUD.show_company).

signal closed

const PANEL_SIZE := Vector2(1040, 690)

var selected := 0
var _picks: Array = []   # stats chosen in the level-up in progress
var _talent_pick := ""   # marked talent (not learned yet)


func _init(start_index := 0) -> void:
	selected = start_index
	add_theme_constant_override("separation", 8)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rebuild()


func _rebuild() -> void:
	UIStyle.clear_children(self)
	if Game.company.is_empty():
		add_child(UIStyle.label(tr("Nobody in the company."), 18))
		_add_close_button()
		return
	selected = clampi(selected, 0, Game.company.size() - 1)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	head.add_child(UIStyle.label(tr("Company"), 28, UIStyle.GOLD))
	var sub := UIStyle.label(tr("Gold: %d   ·   Wages: %d/day   ·   Stash: %d %s") % [
		Game.gold, Game.total_wages(), Game.stash.size(), tr("item") if Game.stash.size() == 1 else tr("items")], 14, UIStyle.MUTED)
	head.add_child(sub)
	add_child(head)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(body)
	body.add_child(_build_roster())
	body.add_child(_build_detail(Game.company[selected]))
	_add_close_button()


func _add_close_button() -> void:
	var close := UIStyle.button(tr("Close  [Esc]"), 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func(): closed.emit())
	add_child(close)


# ------------------------------------------------------------------ list on the left

func _build_roster() -> Control:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(250, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for i in Game.company.size():
		var m: Combatant = Game.company[i]
		var b := Button.new()
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 48)
		if i == selected:
			b.add_theme_stylebox_override("normal", UIStyle.box(Color(0.37, 0.27, 0.19), UIStyle.GOLD, 2))
		b.pressed.connect(_select.bind(i))
		# Content drawn on top of the button (portrait + two lines of text).
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 8
		row.add_theme_constant_override("separation", 8)
		var pic := TextureRect.new()
		pic.texture = PixelArt.unit_texture(m, GameData.TEAM_PLAYER)
		pic.custom_minimum_size = Vector2(28, 36)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(pic)
		var lines := VBoxContainer.new()
		lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lines.alignment = BoxContainer.ALIGNMENT_CENTER
		lines.add_theme_constant_override("separation", 0)
		var pending := m.level_ups > 0 or m.talent_points > 0
		var mark := "  ▲" if pending else ""
		lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_line := UIStyle.trimmed_label(m.display_name + mark, 14, UIStyle.GOLD if pending else UIStyle.TEXT)
		name_line.mouse_filter = Control.MOUSE_FILTER_IGNORE  # the click belongs to the button
		lines.add_child(name_line)
		var sub_text := tr("%s · level %d · %d/%d") % [m.full_title(), m.level, m.hp, m.max_hp]
		if not m.injuries.is_empty():
			sub_text += " · " + tr("wounded")
		var sub_line := UIStyle.trimmed_label(sub_text, 13, UIStyle.BAD if not m.injuries.is_empty() else UIStyle.MUTED)
		sub_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lines.add_child(sub_line)
		row.add_child(lines)
		b.add_child(row)
		list.add_child(b)
	return scroll


func _select(index: int) -> void:
	selected = index
	_picks.clear()
	_talent_pick = ""
	_rebuild()


# ------------------------------------------------------------------ sheet on the right

func _build_detail(m: Combatant) -> Control:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)

	# Header: portrait, name, level and XP
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	top.add_child(UIStyle.portrait(PixelArt.unit_texture(m, GameData.TEAM_PLAYER), Vector2(56, 70)))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	info.add_child(UIStyle.label(m.display_name, 22, UIStyle.GOLD))
	info.add_child(UIStyle.label(tr("%s  ·  Level %d  ·  %d gold per day") % [m.full_title(), m.level, m.wage], 14))
	var xp_row := HBoxContainer.new()
	xp_row.add_theme_constant_override("separation", 8)
	var next := m.next_level_xp()
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(220, 10)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_theme_stylebox_override("background", UIStyle.flat(Color(0.12, 0.1, 0.08)))
	bar.add_theme_stylebox_override("fill", UIStyle.flat(Color(0.55, 0.45, 0.85)))
	if next < 0:
		bar.max_value = 1
		bar.value = 1
	else:
		var prev: int = GameData.XP_FOR_LEVEL[m.level]
		bar.max_value = next - prev
		bar.value = m.xp - prev
	xp_row.add_child(bar)
	xp_row.add_child(UIStyle.label(tr("XP %d / %s") % [m.xp, str(next) if next >= 0 else tr("max")], 13, UIStyle.MUTED))
	info.add_child(xp_row)
	var race_trait := GameData.race_trait(m.race_id)
	var trait_text := "%s — %s: %s" % [m.race_name(), race_trait["name"], race_trait["desc"]]
	if m.has_trait("flight") and not m.can_fly():
		trait_text += " " + tr("Too heavy to fly in %s.") % GameData.item_name(m.body_id).to_lower()
	info.add_child(UIStyle.wrapped_label(trait_text, 13, Color(0.7, 0.82, 0.95)))
	if not m.talents.is_empty():
		info.add_child(UIStyle.wrapped_label(tr("Talents: %s") % m.talent_names(), 13, Color(0.85, 0.78, 0.55)))
	if not m.injuries.is_empty():
		var texts: Array = m.injuries.map(func(inj): return m.injury_text(inj))
		info.add_child(UIStyle.wrapped_label(tr("Wounded: %s") % ", ".join(texts), 13, UIStyle.BAD))
	top.add_child(info)
	col.add_child(top)

	# Stats and gear side by side
	var mid := HBoxContainer.new()
	mid.add_theme_constant_override("separation", 20)
	mid.add_child(_build_stats(m))
	mid.add_child(_build_gear(m))
	col.add_child(mid)

	# First the level's stats; then the talent.
	if m.level_ups > 0:
		col.add_child(_build_level_up(m))
	elif m.talent_points > 0:
		col.add_child(_build_talents(m))

	col.add_child(HSeparator.new())
	col.add_child(_build_stash(m))
	return col


func _build_stats(m: Combatant) -> Control:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 2)
	var weight := m.weight_penalty()
	var rows := [
		[tr("Health"), "%d / %d" % [m.hp, m.max_hp]],
		[tr("Attack"), str(m.melee_skill)],
		[tr("Defense"), _defense_text(m, false)],
		[tr("Aim"), str(m.ranged_skill)],
		[tr("Ranged Def."), _defense_text(m, true)],
		[tr("Initiative"), tr("%d  (%d − %d weight)") % [m.current_initiative(), m.initiative, weight] if weight > 0 else str(m.initiative)],
		[tr("Resolve"), str(m.resolve)],
		[tr("Armor"), str(m.total_armor())],
	]
	for r in rows:
		grid.add_child(UIStyle.label(r[0], 14, UIStyle.MUTED))
		grid.add_child(UIStyle.label(r[1], 14))
	return grid


## "25  (+10 shield)" when there is a shield; otherwise just the number.
static func _defense_text(m: Combatant, ranged: bool) -> String:
	var extra := m.shield_defense(ranged)
	if extra == 0:
		return str(m.defense(ranged))
	return Loc.t("%d  (+%d shield)") % [m.defense(ranged), extra]


func _build_gear(m: Combatant) -> Control:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 4)
	for slot in GameData.GEAR_SLOTS:
		var id := m.gear(slot)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(_item_icon(id))
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.add_theme_constant_override("separation", 0)
		text.add_child(UIStyle.label("%s: %s" % [GameData.slot_name(slot), GameData.item_name(id) if id != "" else "—"], 14))
		var summary := GameData.item_summary(id)
		if slot == "shield" and id == "" and m.is_two_handed():
			summary = tr("the two-handed weapon takes both hands")
		text.add_child(UIStyle.wrapped_label(summary, 13, UIStyle.MUTED))
		row.add_child(text)
		if slot != "weapon" and id != "":
			var off := UIStyle.small_button(tr("Remove"), 80)
			off.tooltip_text = tr("Puts it in the stash.")
			off.pressed.connect(_unequip.bind(slot))
			row.add_child(off)
		box.add_child(row)
	return box


func _build_level_up(m: Combatant) -> Control:
	var panel := PanelContainer.new()
	var style := UIStyle.box(Color(0.2, 0.16, 0.08), UIStyle.GOLD, 2)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", style)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 10)
	var extra := "  " + tr("(%d more after this one)") % (m.level_ups - 1) if m.level_ups > 1 else ""
	var title := UIStyle.wrapped_label(tr("▲ Level up! Pick %d stats%s:") % [GameData.LEVEL_UP_PICKS, extra], 15, UIStyle.GOLD)
	title_row.add_child(title)
	var confirm := UIStyle.small_button(tr("Confirm (%d/%d)") % [_picks.size(), GameData.LEVEL_UP_PICKS], 180)
	confirm.disabled = _picks.size() != GameData.LEVEL_UP_PICKS
	confirm.pressed.connect(_confirm_level_up)
	title_row.add_child(confirm)
	col.add_child(title_row)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	for stat in GameData.LEVEL_UP_STATS:
		var field: String = stat[0]
		var b := UIStyle.small_button("%s  +%d" % [tr(stat[1]), int(m.level_rolls.get(field, 0))], 0)
		b.clip_text = true  # a long stat name must not widen the window
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
		b.button_pressed = _picks.has(field)
		b.toggled.connect(_toggle_pick.bind(field))
		grid.add_child(b)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(grid)
	return panel


## Talent board: mark one (high-level ones show up locked) and click Learn.
func _build_talents(m: Combatant) -> Control:
	var panel := PanelContainer.new()
	var style := UIStyle.box(Color(0.2, 0.16, 0.08), UIStyle.GOLD, 2)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", style)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	panel.add_child(col)
	# Top row: the title (or what the marked talent does) and the Learn button.
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 10)
	var points := tr("%d points") % m.talent_points if m.talent_points > 1 else tr("1 point")
	var text := tr("★ Pick a talent (%s). Click one to see what it does.") % points
	if _talent_pick != "":
		text = "★ %s: %s" % [GameData.talent_name(_talent_pick), GameData.talent_desc(_talent_pick)]
	var title := UIStyle.wrapped_label(text, 14, UIStyle.GOLD)
	title_row.add_child(title)
	var learn := UIStyle.small_button(tr("Learn"), 120)
	learn.disabled = not m.can_learn_talent(_talent_pick)
	learn.pressed.connect(_confirm_talent)
	title_row.add_child(learn)
	col.add_child(title_row)
	var grid := GridContainer.new()
	grid.columns = 3  # talent names run long, in Portuguese most of all
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 4)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for id in m.missing_talents():
		var info: Dictionary = GameData.TALENTS[id]
		var locked := m.level < int(info["level"])
		var b := UIStyle.small_button(GameData.talent_name(id) if not locked else tr("%s (lv. %d)") % [GameData.talent_name(id), info["level"]], 0)
		b.clip_text = true
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
		b.disabled = locked
		b.button_pressed = _talent_pick == id
		b.tooltip_text = GameData.talent_desc(id) if not locked else "%s\n%s" % [GameData.talent_desc(id), tr("Unlocks at level %d.") % info["level"]]
		b.toggled.connect(_toggle_talent.bind(id))
		grid.add_child(b)
	col.add_child(grid)
	return panel


func _build_stash(m: Combatant) -> Control:
	var col := VBoxContainer.new()
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 4)
	col.add_child(UIStyle.label(tr("Stash — click Equip to give it to %s") % m.display_name, 15, UIStyle.GOLD))
	if Game.stash.is_empty():
		col.add_child(UIStyle.label(tr("Empty. Items come from battle loot or town markets."), 13, UIStyle.MUTED))
		return col
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size.y = 100  # at least 3 items visible
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 2)
	scroll.add_child(list)
	for i in Game.stash.size():
		var id: String = Game.stash[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(_item_icon(id))
		# Name and stats on top, what it replaces below; both wrap, so a long item never widens
		# the window.
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.add_theme_constant_override("separation", 0)
		text.add_child(UIStyle.wrapped_label("%s  —  %s" % [GameData.item_name(id), GameData.item_summary(id)], 14, UIStyle.TEXT))
		var current := m.gear(GameData.item_slot(id))
		var replaced := GameData.item_name(current) if current != "" else tr("nothing")
		if GameData.is_two_handed(id) and m.has_shield():
			replaced = tr("%s and the shield") % replaced
		text.add_child(UIStyle.wrapped_label(tr("replaces: %s") % replaced, 13, UIStyle.MUTED))
		row.add_child(text)
		var b := UIStyle.small_button(tr("Equip"), 100)
		b.disabled = not m.can_equip(id)
		b.tooltip_text = m.equip_block_reason(id)
		b.pressed.connect(_equip.bind(i))
		row.add_child(b)
		list.add_child(row)
	col.add_child(scroll)
	return col


static func _item_icon(id: String) -> Control:
	var tr := TextureRect.new()
	tr.custom_minimum_size = Vector2(32, 32)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if id != "":
		tr.texture = PixelArt.item_texture(id)
	return tr


# ------------------------------------------------------------------ actions

func _equip(stash_index: int) -> void:
	Game.equip_from_stash(Game.company[selected], stash_index)
	_rebuild()


func _unequip(slot: String) -> void:
	Game.unequip_to_stash(Game.company[selected], slot)
	_rebuild()


func _toggle_pick(on: bool, field: String) -> void:
	if on and not _picks.has(field) and _picks.size() < GameData.LEVEL_UP_PICKS:
		_picks.append(field)
	elif not on:
		_picks.erase(field)
	_rebuild()


func _confirm_level_up() -> void:
	if Game.level_up(Game.company[selected], _picks):
		_picks.clear()
	_rebuild()


func _toggle_talent(on: bool, id: String) -> void:
	if on:
		_talent_pick = id
	elif _talent_pick == id:
		_talent_pick = ""
	_rebuild()


func _confirm_talent() -> void:
	if Game.learn_talent(Game.company[selected], _talent_pick):
		_talent_pick = ""
	_rebuild()
