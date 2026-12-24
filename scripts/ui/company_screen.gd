class_name CompanyScreen
extends VBoxContainer
## Company screen: each mercenary's sheet, gear, stash and leveling up, and the skill tree
## (which takes the sheet's place; the list on the left stays to switch mercenaries).
## Lives inside the world map window (see WorldHUD.show_company).

signal closed

const PANEL_SIZE := Vector2(1040, 690)
## Colours of the tree's skills: learned (background), can be learned now (border) and locked (text).
const LEARNED := Color(0.42, 0.31, 0.14)
const CAN_LEARN := Color(0.55, 0.66, 0.36)
const LOCKED_TEXT := Color(0.5, 0.46, 0.38)
## The branch's painted icon before its name on the tree (step 14a), as tall as a skill's button.
const BRANCH_ICON := 24
## Step 18b: eight columns. The tree is wider than the sheet (the window grows with it, to nearly the whole 1280), and a
## skill's name takes two lines of its button.
const TREE_WIDTH := 966.0
const TREE_NAME_WIDTH := 186.0
const TREE_GAP := 4
const NODE_HEIGHT := 35.0
const NODE_FONT := 12
## Step 40a: the width of the stripe in the player's colour on a fighter's button.
const PLAYER_STRIPE := 5.0

## Step 44b: the orders the list may stand in, for a company of any size; the company itself keeps the order they joined in.
const ORDERS := ["joined", "level", "health", "weapon", "player"]
static var order_by := "joined"
var _roster_scroll: ScrollContainer

var selected := 0
var _picks: Array = []   # stats chosen in the level-up in progress
var _skill_pick := ""   # skill selected on the tree (learned or not)
var tree_open := false   # the skill tree instead of the sheet
var pet_open := false   # step 43a: the page of the animal they lead
var pet_second := false  # step 43d: of the one on the Second leash


func _init(start_index := 0, open_tree := false) -> void:
	selected = start_index
	tree_open = open_tree
	add_theme_constant_override("separation", 8)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rebuild()


## Step 40e: as the captain's company is now, on the same fighter and page.
func look_again() -> void:
	_rebuild()


func _rebuild() -> void:
	var was_at := _roster_scroll.scroll_vertical if _roster_scroll != null and is_instance_valid(_roster_scroll) else -1
	UIStyle.clear_children(self)
	if Game.company.is_empty():
		add_child(UIStyle.label(tr("Nobody in the company."), 18))
		_add_close_button()
		return
	selected = clampi(selected, 0, Game.company.size() - 1)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	head.add_child(UIStyle.title(tr("Company"), 28))
	var sub := UIStyle.label(tr("Gold: %d   ·   Wages: %d/day   ·   Stash: %d %s") % [
		Game.gold, Game.total_wages(), Game.stash.size(), tr("item") if Game.stash.size() == 1 else tr("items")], 14, UIStyle.MUTED)
	sub.tooltip_text = Glossary.tip("gold") + "\n" + wages_tip() + "\n" + tr("Stash: what the company carries and nobody wears; give it to someone with Equip.")  # step 21f
	sub.mouse_filter = Control.MOUSE_FILTER_PASS
	var fame := UIStyle.label("★ %s  (%s)" % [Glory.tier_name(Game.glory), tr("Glory: %d") % Game.glory], 14, UIStyle.GOLD)
	fame.tooltip_text = Glossary.tip("glory") + "\n" + tr("Glory and relations: how the houses and settlements see the company  [H]")
	fame.mouse_filter = Control.MOUSE_FILTER_PASS
	head.add_child(sub)
	head.add_child(fame)
	add_child(head)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 12)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(body)
	body.add_child(_build_roster())
	if tree_open:
		body.add_child(_build_tree(_tree_of()))
	elif pet_open and _pet_shown(Game.company[selected]) != null:
		body.add_child(_build_pet(Game.company[selected]))
	else:
		pet_open = false
		body.add_child(_build_detail(Game.company[selected]))
	_add_close_button()
	_keep_place.call_deferred(was_at)


func _add_close_button() -> void:
	var close := UIStyle.button(tr("Close  [Esc]"), 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func(): closed.emit())
	add_child(close)


# ------------------------------------------------------------------ list on the left

## Step 44b: the list stays where it was scrolled to; opened on somebody far down it, it shows them.
func _keep_place(was_at: int) -> void:
	if _roster_scroll == null or not is_instance_valid(_roster_scroll) or not _roster_scroll.is_inside_tree():
		return
	await get_tree().process_frame  # the list has its height only then
	if _roster_scroll == null or not is_instance_valid(_roster_scroll):
		return
	if was_at >= 0:
		_roster_scroll.scroll_vertical = was_at
		return
	var b := _roster_scroll.find_child("Member_%d" % selected, true, false) as Control
	if b != null:
		_roster_scroll.ensure_control_visible(b)


## The places in the company, in the list's order ("by": ORDERS). Whoever is alike stays in the order they joined.
static func in_order(by: String) -> Array:
	var places := range(Game.company.size())
	var key := func(i: int):
		var m: Combatant = Game.company[i]
		match by:
			"level":
				return -m.level
			"health":  # the worst off first
				return float(m.hp) / maxi(1, m.max_hp) - (1.0 if not m.injuries.is_empty() else 0.0)
			"weapon":  # with a bow last, and alike together
				return "%d%s" % [1 if m.weapon()["ranged"] else 0, m.weapon_family()]
			"player":
				return m.player
		return 0
	places.sort_custom(func(a, b):
		var ka = key.call(a)
		var kb = key.call(b)
		return ka < kb if ka != kb else a < b)
	return places


static func order_name(by: String) -> String:
	match by:
		"level":
			return Loc.t("By level")
		"health":
			return Loc.t("The wounded first")
		"weapon":
			return Loc.t("By weapon")
		"player":
			return Loc.t("By player")
	return Loc.t("As they joined")


func _build_roster() -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	if Game.company.size() > 1:
		var pick := OptionButton.new()
		pick.name = "RosterOrder"
		pick.focus_mode = Control.FOCUS_NONE
		pick.add_theme_font_size_override("font_size", 13)
		pick.tooltip_text = tr("The order of this list. The company itself stays as it is.")
		var orders: Array = ORDERS.filter(func(o): return o != "player" or Players.shared())
		if not orders.has(order_by):
			order_by = "joined"
		for o in orders:
			pick.add_item(order_name(o))
		pick.select(orders.find(order_by))
		pick.item_selected.connect(func(i: int):
			order_by = orders[i]
			_rebuild())
		col.add_child(pick)
	var scroll := ScrollContainer.new()
	_roster_scroll = scroll
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(scroll)
	scroll.custom_minimum_size = Vector2(250, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for i in in_order(order_by):
		var m: Combatant = Game.company[i]
		var b := Button.new()
		b.name = "Member_%d" % i
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(0, 48)
		if i == selected:
			b.add_theme_stylebox_override("normal", UIStyle.button_box("hover"))
		b.pressed.connect(_select.bind(i))
		# Content drawn on top of the button (portrait + two lines of text).
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 8
		row.add_theme_constant_override("separation", 8)
		var pic := TextureRect.new()
		pic.texture = PixelArt.bust(PixelArt.unit_texture(m, GameData.TEAM_PLAYER))
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST  # pixel art, sharp (the interface's text is smoothed)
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
		var pending := m.level_ups > 0 or m.skill_points > 0 or m.pet_pending()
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
		# Mood (step 15a): a dot in its colour; the word and what moves it on hover.
		var mood_dot := UIStyle.label("●", 14, Mood.color(m.mood))
		mood_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mood_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mood_dot.custom_minimum_size = Vector2(18, 0)
		row.add_child(mood_dot)
		b.tooltip_text = Mood.tooltip(m.mood)
		if Players.shared():  # step 40a: whose they are, a stripe down the left edge
			b.tooltip_text = Players.tip(m) + "\n\n" + b.tooltip_text
			var stripe := ColorRect.new()
			stripe.name = "PlayerStripe"
			stripe.color = Players.color(m.player)
			stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stripe.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
			stripe.offset_right = PLAYER_STRIPE
			b.add_child(stripe)
		b.add_child(row)
		list.add_child(b)
	# Those away for a while (step 15c), below the roster: not buttons, they are not in the company.
	var away := AwayList.build()
	if away != null:
		list.add_child(away)
	return col


func _select(index: int) -> void:
	selected = index
	_picks.clear()
	_skill_pick = ""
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
	info.add_child(_name_row(m))
	var title_line := UIStyle.label(tr("%s  ·  Level %d  ·  %d gold per day") % [m.full_title(), m.level, m.wage], 14)
	title_line.name = "TitleLine"
	title_line.tooltip_text = wage_tip(m)  # step 21b
	title_line.mouse_filter = Control.MOUSE_FILTER_PASS
	info.add_child(title_line)
	if m.background_desc() != "":
		info.add_child(UIStyle.wrapped_label(m.background_desc(), 13, UIStyle.MUTED))
	var xp_row := HBoxContainer.new()
	xp_row.add_theme_constant_override("separation", 8)
	var next := m.next_level_xp()
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(220, 10)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UIStyle.frame_bar(bar, Color(0.12, 0.1, 0.08), Color(0.55, 0.45, 0.85))  # step 24a: framed
	if next < 0:
		bar.max_value = 1
		bar.value = 1
	else:
		var prev: int = GameData.XP_FOR_LEVEL[m.level]
		bar.max_value = next - prev
		bar.value = m.xp - prev
	xp_row.add_child(bar)
	var xp_label := UIStyle.label(tr("XP %d / %s") % [m.xp, str(next) if next >= 0 else tr("max")], 13, UIStyle.MUTED)
	xp_row.mouse_filter = Control.MOUSE_FILTER_STOP
	xp_row.tooltip_text = level_tip(m) + "\n" + Glossary.tip("xp")  # step 21b
	xp_row.add_child(xp_label)
	info.add_child(xp_row)
	var mood_line := UIStyle.label(tr("Mood: %s (%d)") % [Mood.level_name(m.mood), m.mood], 13, Mood.color(m.mood))
	mood_line.mouse_filter = Control.MOUSE_FILTER_STOP
	mood_line.tooltip_text = Mood.tooltip(m.mood)
	if m.hungry_days > 0:  # step 30b
		var mood_row := HBoxContainer.new()
		mood_row.add_theme_constant_override("separation", 12)
		mood_row.add_child(mood_line)
		var hunger := UIStyle.label(tr("Hungry: %d nights") % m.hungry_days, 13, UIStyle.BAD)
		hunger.name = "HungerLine"
		hunger.mouse_filter = Control.MOUSE_FILTER_STOP
		hunger.tooltip_text = Supplies.hunger_text(m.hungry_days)
		mood_row.add_child(hunger)
		info.add_child(mood_row)
	else:
		info.add_child(mood_line)
	info.add_child(UIStyle.trait_row(m, 13, "%s —" % m.race_name()))
	if m.has_trait("flight") and not m.can_fly():
		info.add_child(UIStyle.wrapped_label(tr("Too heavy to fly in %s.") % GameData.item_name(m.gear("chest")).to_lower(), 13, Color(0.7, 0.82, 0.95)))
	# Skills (the ones that don't work with this gear in grey) and the way to the tree.
	var skill_row := HBoxContainer.new()
	skill_row.add_theme_constant_override("separation", 8)
	var skill_text := RichTextLabel.new()
	skill_text.bbcode_enabled = true
	skill_text.fit_content = true
	skill_text.scroll_active = false
	skill_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	skill_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skill_text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	skill_text.add_theme_font_size_override("normal_font_size", 13)
	skill_text.text = _skills_bbcode(m)
	skill_row.add_child(skill_text)
	var tree_button := UIStyle.small_button(tr("Skill tree"), 130, 13)
	tree_button.tooltip_text = tr("See every skill: by weapon, by armor and by role.")
	tree_button.pressed.connect(_open_tree)
	skill_row.add_child(tree_button)
	info.add_child(skill_row)
	if not m.injuries.is_empty():
		var texts: Array = m.injuries.map(func(inj): return m.injury_text(inj))
		var hurt := UIStyle.wrapped_label(tr("Wounded: %s") % ", ".join(texts), 13, UIStyle.BAD)
		hurt.tooltip_text = BattleHUD.injuries_tip()  # step 20c
		hurt.mouse_filter = Control.MOUSE_FILTER_PASS
		info.add_child(hurt)
	if not m.scars.is_empty():  # step 20d
		info.add_child(BattleHUD.scars_label(m))
	top.add_child(info)
	col.add_child(top)

	# Stats and gear side by side
	var mid := HBoxContainer.new()
	mid.add_theme_constant_override("separation", 20)
	mid.add_child(_build_stats(m))
	mid.add_child(_build_gear(m))
	col.add_child(mid)

	# First the level's stats; then the skill, on the tree.
	if m.level_ups > 0:
		col.add_child(_build_level_up(m))
	elif m.skill_points > 0:
		col.add_child(_build_skill_prompt(m))

	col.add_child(HSeparator.new())
	col.add_child(_build_stash(m))
	return col


## The name, and when several play (step 40a) whose they are and the button that hands them over.
func _name_row(m: Combatant) -> Control:
	var name_label := UIStyle.label(m.display_name, 22, UIStyle.GOLD)
	if not Players.shared():
		return name_label
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.add_child(name_label)
	var mark := Players.tag(m, 15)
	mark.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(mark)
	var next := Players.after(m.player)
	var give := UIStyle.small_button(tr("Hand to %s") % Players.name_of(next), 0, 13)
	give.name = "HandOver"
	give.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	give.tooltip_text = tr("From now on %s plays this fighter. Nothing else about them changes, and they can be handed back at any time.") % Players.name_of(next)
	give.pressed.connect(func():
		Game.give_fighter(m, next)
		_rebuild())
	UIStyle.deed(give)
	row.add_child(give)
	return row


func _build_stats(m: Combatant) -> Control:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 0 if not GameData.is_veteran_level(m.level + 1) else 2)  # the bars part them
	var rows := [
		[tr("Health"), "%d / %d" % [m.hp, m.max_hp], "max_hp"],
		[tr("Attack"), str(m.melee_skill), "melee_skill"],
		[tr("Defense"), _defense_text(m, false), "melee_defense"],
		[tr("Aim"), str(m.ranged_skill), "ranged_skill"],
		[tr("Ranged Def."), _defense_text(m, true), "ranged_defense"],
		[tr("Initiative"), _bonus_text(m.current_initiative(), m.gear_bonus("initiative")), "initiative"],
		[tr("Resolve"), _bonus_text(m.current_resolve(), m.gear_bonus("resolve") + m.blessing()), "resolve"],
		[tr("Endurance"), tr("%d  (pool %d)") % [m.endurance, m.max_fatigue()] if m.fatigue_penalty() > 0 else str(m.endurance), "endurance", m.breakdown_text("endurance") + "\n" + endurance_tip(m)],
		[tr("Armor"), BattleHUD.armor_value(m, m.body_left(), m.head_left()), "", BattleHUD.armor_tip_for(m, m.body_left(), m.head_left())],  # step 20a-1; step 20b: body and head
		[tr("Sight"), str(m.sight()), "", BattleHUD.sight_tip(m)],  # step 34a
		[tr("Load", "armor"), BattleHUD.load_value(m), "", BattleHUD.load_tip(m)],  # step 35a ("Load" alone is the menu's)
	]
	for r in rows:
		# The name, its Prowess flames (what they mean on hover), and the practice gathered in a thin bar under them.
		var name_cell := HBoxContainer.new()
		name_cell.add_theme_constant_override("separation", 4)
		var name_label := UIStyle.label(r[0], 14, UIStyle.MUTED)
		var tip := str(r[3]) if r.size() > 3 else stat_tip(m, r[2])  # step 21b: its numbers and where they come from, then the glossary's text
		if r[2] != "" and not GameData.is_veteran_level(m.level + 1):
			tip += ("\n\n" if tip != "" else "") + practice_tip(m, r[2])
		if tip != "":
			name_label.name = "Stat_" + str(r[2])
			name_label.tooltip_text = tip
			name_label.mouse_filter = Control.MOUSE_FILTER_PASS
		name_cell.add_child(name_label)
		if r[2] != "" and m.prowess_flames(r[2]) > 0:
			var flames := UIStyle.label(m.flames_text(r[2]), 13, Flames.COLOR)
			flames.tooltip_text = prowess_tip(m, r[2])
			flames.mouse_filter = Control.MOUSE_FILTER_PASS
			name_cell.add_child(flames)
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 0)
		cell.add_child(name_cell)
		if r[2] != "" and not GameData.is_veteran_level(m.level + 1):
			cell.add_child(_practice_bar(m, r[2], tip))
		grid.add_child(cell)
		var value_label := UIStyle.label(r[1], 14)
		if tip != "":
			value_label.tooltip_text = tip
			value_label.mouse_filter = Control.MOUSE_FILTER_PASS
		grid.add_child(value_label)
	return grid


## The practice a stat has gathered (step 22c), next to the most practised one: in gold the ones that rise by themselves
## on the next level up, muted the rest.
func _practice_bar(m: Combatant, stat: String, tip: String) -> ProgressBar:
	var order := m.most_practised()
	var bar := ProgressBar.new()
	bar.name = "Practice_" + stat
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(96, 3)
	bar.max_value = float(m.practice[order[0]]) if not order.is_empty() else 1.0
	bar.value = float(m.practice.get(stat, 0.0))
	bar.step = 0.1
	bar.tooltip_text = tip
	bar.mouse_filter = Control.MOUSE_FILTER_PASS
	var leads := order.slice(0, GameData.LEVEL_UP_LESSONS).has(stat)
	bar.add_theme_stylebox_override("background", UIStyle.flat(Color(0.2, 0.17, 0.13)))
	bar.add_theme_stylebox_override("fill", UIStyle.flat(UIStyle.GOLD if leads else Color(0.5, 0.44, 0.34)))
	return bar


## "50  (+10 gear)" when an accessory adds to it; otherwise just the number.
static func _bonus_text(value: int, bonus: int) -> String:
	if bonus == 0:
		return str(value)
	return Loc.t("%d  (+%d gear)") % [value, bonus]


## "25  (+10 shield)" when there is a shield; otherwise just the number.
static func _defense_text(m: Combatant, ranged: bool) -> String:
	var extra := m.shield_defense(ranged)
	if extra == 0:
		return str(m.defense(ranged))
	return Loc.t("%d  (+%d shield)") % [m.defense(ranged), extra]


## Colour of an empty slot's row.
const EMPTY_SLOT_COLOR := Color(0.5, 0.47, 0.42, 0.7)


## One compact row per slot the body has (GameData.GEAR_SLOTS order): icon, slot, item and its numbers
## (cut short to fit; the tooltip has them whole), and Remove on everything but the right hand.
## Empty slots are greyed.
func _build_gear(m: Combatant) -> Control:
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 2)
	for slot in m.gear_slots():
		if slot == "usable" and m.pet != null:
			box.add_child(_pet_row(m, false))  # step 43a
			continue
		if slot == "accessory" and m.second_pet != null:
			box.add_child(_pet_row(m, true))  # step 43d
			continue
		var id := m.gear(slot)
		var empty := id == ""
		var row := HBoxContainer.new()
		row.name = "Slot_" + slot
		row.add_theme_constant_override("separation", 8)
		row.custom_minimum_size.y = 28
		row.add_child(_item_icon(id, 24))
		var slot_label := UIStyle.label(GameData.slot_name(slot), 13, EMPTY_SLOT_COLOR if empty else UIStyle.MUTED)
		slot_label.custom_minimum_size.x = 92
		if ["usable", "hands", "barding", "hooves"].has(slot):  # step 23h-1 (33e: the hands): a new slot, explained
			slot_label.tooltip_text = Glossary.tip(slot)
			slot_label.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(slot_label)
		var summary := GameData.item_summary(id)
		if m.armor_wear.has(slot):  # step 20a-1
			summary += "; " + GameData.worn_text(id, int(m.armor_wear[slot]))
		if slot == "left_hand" and empty and m.is_two_handed():
			summary = tr("the two-handed weapon takes both hands")
		var text := UIStyle.label(GameData.item_name(id) if not empty else "—", 14, EMPTY_SLOT_COLOR if empty else UIStyle.TEXT)
		if summary != "":
			text.text += "  ·  " + summary
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.clip_text = true
		text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		text.tooltip_text = text.text if empty else GameData.item_details(id)  # step 21b: the full numbers
		if m.armor_wear.has(slot):
			text.tooltip_text += "\n" + GameData.worn_text(id, int(m.armor_wear[slot]))
		if slot == "right_hand" and m.ammo_block_reason() != "":  # step 23h-2: a bow with nothing to shoot
			text.name = "NoAmmo"
			text.text = GameData.item_name(id) + "  ·  " + tr("no %s!") % GameData.ammo_word(m.ammo_needed())
			text.add_theme_color_override("font_color", UIStyle.BAD)
			text.tooltip_text += "\n" + m.ammo_block_reason()
		text.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(text)
		if slot != "right_hand" and not empty:
			if m.has_bag():  # step 23h-1
				var bag := UIStyle.small_button(tr("To bag"), 80)
				bag.name = "ToBag_" + slot
				bag.disabled = m.bag_full()
				bag.tooltip_text = tr("The bag is full (%d of %d).") % [m.bag.size(), m.bag_size()] if bag.disabled \
					else tr("Puts it in %s's bag, to swap in battle (%d AP).") % [m.display_name, GameData.BAG_SWAP_AP]
				bag.pressed.connect(_wear_to_bag.bind(slot))
				UIStyle.deed(bag, "wear_to_bag", m)
				row.add_child(bag)
			var off := UIStyle.small_button(tr("Remove"), 80)
			off.tooltip_text = tr("Puts it in the stash.")
			off.pressed.connect(_unequip.bind(slot))
			UIStyle.deed(off, "unequip", m)
			row.add_child(off)
		box.add_child(row)
	if m.has_bag():
		box.add_child(_build_bag(m))
	return box


## Step 43a: the usable-item slot of whoever leads an animal: its picture, its name and Health, all of it on hover; Sheet opens its page, Rest sends it
## to the wagon. "second": the one on the Second leash, in the accessory slot (step 43d).
func _pet_row(m: Combatant, second: bool) -> Control:
	var p := m.second_pet if second else m.pet
	var slot := "accessory" if second else "usable"
	var row := HBoxContainer.new()
	row.name = "Slot_" + slot
	row.add_theme_constant_override("separation", 8)
	row.custom_minimum_size.y = 28
	row.add_child(_pet_picture(p, 24))
	var slot_label := UIStyle.label(GameData.slot_name(slot), 13, UIStyle.MUTED)
	slot_label.custom_minimum_size.x = 92
	slot_label.tooltip_text = GameData.skill_desc("second_leash") if second else Glossary.tip("usable")
	slot_label.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(slot_label)
	var text := UIStyle.label("%s  ·  %d/%d, %s" % [p.display_name, p.hp, p.max_hp, Pets.kind_name(p.kit_id).to_lower()], 14,
		UIStyle.TEXT if p.hp * 2 >= p.max_hp else UIStyle.BAD)
	text.name = "PetLine"
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.clip_text = true
	text.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text.tooltip_text = Pets.tip(p)
	text.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(text)
	var sheet := UIStyle.small_button(tr("Sheet"), 80)
	sheet.name = "PetSheet"
	sheet.tooltip_text = tr("%s's numbers, actions and what it gives on the leash.") % p.display_name
	sheet.pressed.connect(func():
		pet_open = true
		pet_second = second
		_rebuild())
	row.add_child(sheet)
	var off := UIStyle.small_button(tr("Rest"), 80)
	off.name = "RestPet"
	off.tooltip_text = tr("It goes with the wagon, and somebody else may lead it.")
	off.pressed.connect(func():
		_ask("rest_pet", {"second": second})
		_rebuild())
	UIStyle.deed(off, "rest_pet", m)
	row.add_child(off)
	return row


static func _pet_picture(p: Combatant, size: int) -> Control:
	var pic := TextureRect.new()
	pic.texture = PixelArt.unit_texture(p, GameData.TEAM_PLAYER)
	pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pic.custom_minimum_size = Vector2(size, size)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pic


## Step 43a: the page of the animal "m" leads: its picture, who leads it, its numbers, its actions and passives, what it gives on the leash.
func _build_pet(m: Combatant) -> Control:
	var p := _pet_shown(m)
	var col := VBoxContainer.new()
	col.name = "PetPage"
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 8)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 14)
	top.add_child(UIStyle.portrait(PixelArt.unit_texture(p, GameData.TEAM_PLAYER), Vector2(96, 76)))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(UIStyle.display(UIStyle.label(p.display_name, 24, UIStyle.GOLD)))
	info.add_child(UIStyle.label(tr("%s, led by %s") % [Pets.kind_name(p.kit_id), m.display_name], 14))
	info.add_child(UIStyle.wrapped_label(Pets.desc(p.kit_id), 13, UIStyle.MUTED))
	top.add_child(info)
	col.add_child(top)
	var numbers := UIStyle.wrapped_label(Pets.numbers(p), 15, UIStyle.TEXT)
	numbers.name = "PetNumbers"
	numbers.tooltip_text = tr("Its numbers in battle. Lost Health comes back a little each day, faster in camp; an inn or a kennel mends it at once. Armor is its hide.")
	numbers.mouse_filter = Control.MOUSE_FILTER_PASS
	col.add_child(numbers)
	if p.hungry_days > 0:
		col.add_child(UIStyle.wrapped_label(tr("Hungry: it does not heal until it is fed."), 14, UIStyle.BAD))
	var grown := HBoxContainer.new()  # step 43c
	grown.add_theme_constant_override("separation", 12)
	var level := UIStyle.wrapped_label(Pets.level_text(p) + "  ·  " + (tr("%d skill point(s) to spend") % p.skill_points if p.skill_points > 0 else tr("no skill point to spend")), 14,
		UIStyle.GOLD if p.skill_points > 0 else UIStyle.TEXT)
	level.name = "PetLevel"
	level.tooltip_text = Pets.level_tip(p)
	level.mouse_filter = Control.MOUSE_FILTER_PASS
	level.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grown.add_child(level)
	var tree := UIStyle.small_button(tr("Open skill tree"), 180)
	tree.name = "PetTree"
	tree.tooltip_text = (tr("What %s has learned and may learn: Bond, every animal's, and its kind's own; nobody has drilled it.") if Pets.is_tamed(p) \
		else tr("What %s has learned and may learn: Bond and Drill, every animal's, and its breed's own.")) % p.display_name
	tree.pressed.connect(_open_tree)
	grown.add_child(tree)
	col.add_child(grown)
	var wears := UIStyle.wrapped_label(" ".join(p.trappings.values().map(func(id): return Pets.gear_text(id))) if not p.trappings.is_empty() else tr("No collar and no coat: a kennel sells them."), 14,
		UIStyle.TEXT if not p.trappings.is_empty() else UIStyle.MUTED)  # step 43b
	wears.name = "PetWears"
	col.add_child(wears)
	col.add_child(UIStyle.wrapped_label(Pets.leash_text(p.kit_id, p), 14, UIStyle.TEXT))
	if Pets.is_tamed(p):  # step 43d
		var wild := UIStyle.wrapped_label(Pets.wild_text(p), 14, UIStyle.BAD if Pets.half_wild(p) else UIStyle.TEXT)
		wild.name = "PetWild"
		col.add_child(wild)
		var manner := UIStyle.wrapped_label(Taming.manner_text(p.kit_id), 14, UIStyle.MUTED)  # step 43e
		manner.name = "PetManner"
		manner.tooltip_text = Taming.gate_tip()
		manner.mouse_filter = Control.MOUSE_FILTER_PASS
		col.add_child(manner)
	col.add_child(UIStyle.header(tr("Loosed"), 15))
	for k in Pets.knacks(p):
		col.add_child(UIStyle.wrapped_label("%s. %s" % k, 14, UIStyle.TEXT))
	col.add_child(UIStyle.wrapped_label(tr("Loosing it costs its handler %d AP, calling it back from beside them %d. It takes its own turns, under your orders. If it falls, it is dead.") % [
		GameData.VOICE_AP if m.has_skill("a_voice_they_know") else int(GameData.ACTIONS["unleash"]["ap"]),
		0 if m.has_skill("a_voice_they_know") else GameData.CALL_AP if p.has_skill("comes_when_called") else int(GameData.ACTIONS["call_to_heel"]["ap"])], 13, UIStyle.MUTED))
	var back := UIStyle.small_button(tr("Back to %s") % m.display_name, 260)
	back.name = "PetBack"
	back.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	back.pressed.connect(func():
		pet_open = false
		_rebuild())
	col.add_child(back)
	return col


## Step 43d: the animal whose page is open (null: they do not lead it any more).
func _pet_shown(m: Combatant) -> Combatant:
	return m.second_pet if pet_second else m.pet


## Step 43d: what is in the cage and who is being raised, under the resting animals: how far it is, and all of it on hover.
func _add_wild_rows(list: VBoxContainer) -> void:
	if not Game.cage.is_empty():
		var beast: Combatant = Game.cage["beast"]
		var free := UIStyle.small_button(tr("Let it go"), 110)
		free.name = "LetGo"
		free.tooltip_text = tr("Opens the cage: the beast is gone for good, and the cage is empty for another.")
		free.pressed.connect(func():
			Taming.let_go()
			_rebuild())
		UIStyle.deed(free)
		list.add_child(_wild_row("Caged", beast, Pets.wild_name(beast.kit_id), Taming.caged_text(), Taming.caged_tip(), free))
	for i in Game.young.size():
		var y: Dictionary = Game.young[i]
		list.add_child(_wild_row("Young_%d" % i, y["beast"], "%s  —  %s" % [y["beast"].display_name, tr("young %s") % Pets.wild_name(y["beast"].kit_id).to_lower()],
			Taming.young_text(y), Taming.young_tip(y["beast"].kit_id), null))


static func _wild_row(id: String, beast: Combatant, title: String, words: String, tip: String, button: Button) -> Control:
	var row := HBoxContainer.new()
	row.name = id
	row.add_theme_constant_override("separation", 8)
	row.add_child(_pet_picture(beast, 32))
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 0)
	for said in [[title, 14, UIStyle.TEXT], [words, 13, UIStyle.MUTED]]:
		var l := UIStyle.wrapped_label(said[0], said[1], said[2])
		l.tooltip_text = tip
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		text.add_child(l)
	row.add_child(text)
	if button != null:
		row.add_child(button)
	return row


## Step 43a: the animals resting with the wagon, above the stash's items, each with Lead. Step 43d: whoever has a Second leash free takes it there.
func _add_pet_rows(list: VBoxContainer, m: Combatant) -> void:
	var second := m.pet != null and m.second_pet == null and m.can_lead_second()
	for i in Game.pets.size():
		var p: Combatant = Game.pets[i]
		var row := HBoxContainer.new()
		row.name = "RestingPet_%d" % i
		row.add_theme_constant_override("separation", 8)
		row.add_child(_pet_picture(p, 32))
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.add_theme_constant_override("separation", 0)
		var line := UIStyle.wrapped_label("%s  —  %s" % [p.display_name, Pets.kind_name(p.kit_id)], 14, UIStyle.TEXT)
		line.tooltip_text = Pets.tip(p)
		line.mouse_filter = Control.MOUSE_FILTER_PASS
		text.add_child(line)
		var numbers := UIStyle.wrapped_label(Pets.numbers(p), 13, UIStyle.MUTED)
		numbers.tooltip_text = Pets.tip(p)
		numbers.mouse_filter = Control.MOUSE_FILTER_PASS
		text.add_child(numbers)
		row.add_child(text)
		var lead := UIStyle.small_button(tr("Lead"), 100)
		lead.name = "LeadPet_%d" % i
		lead.disabled = not m.can_lead()
		var quiver := m.gear("accessory" if second else "usable")
		lead.tooltip_text = (tr("%s leads it on the second leash, in the accessory slot.") if second else tr("%s leads it, in the usable-item slot.")) % m.display_name + (("\n" + tr("%s goes to the stash.") % GameData.item_name(quiver)) if quiver != "" else "") \
			+ (("\n" + tr("%s goes to rest.") % m.pet.display_name) if m.pet != null and not second else "") \
			+ (("\n" + tr("Without %s in that slot, their %s shoots nothing.") % [GameData.ammo_word(m.ammo_needed()), GameData.item_name(m.gear("right_hand")).to_lower()]) if m.ammo_needed() != "" else "")
		lead.pressed.connect(func():
			_ask("lead_pet", {"i": i, "id": p.display_name, "second": second})
			_rebuild())
		UIStyle.deed(lead, "lead_pet", m)
		row.add_child(lead)
		list.add_child(row)


## Step 23h-1: the bag under the gear, in one row (the sheet has no height to spare): "Bag (2 of 3)", then a button per
## item (its icon and name; the item's numbers on hover). A click opens a small menu: Wear (swaps it with what is worn in
## its slot) and Stash.
const BAG_WEAR := 0
const BAG_STASH := 1


func _build_bag(m: Combatant) -> Control:
	var row := HBoxContainer.new()
	row.name = "Bag"
	row.add_theme_constant_override("separation", 6)
	row.custom_minimum_size.y = 28
	var head := UIStyle.label(tr("Bag (%d of %d)") % [m.bag.size(), m.bag_size()], 13, UIStyle.MUTED if not m.bag.is_empty() else EMPTY_SLOT_COLOR)
	head.name = "BagHead"
	head.custom_minimum_size.x = 124
	head.tooltip_text = Glossary.tip("bag")
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(head)
	if m.bag.is_empty():
		var empty := UIStyle.label(tr("empty: put items in it from the gear or the stash"), 13, EMPTY_SLOT_COLOR)
		empty.tooltip_text = Glossary.tip("bag")
		empty.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(empty)
		return row
	for i in m.bag.size():
		var id := str(m.bag[i]["id"])
		var lost := m.bag_wear(i)
		var worn := m.gear(GameData.item_slot(id))
		var b := UIStyle.small_button(GameData.item_name(id), 0, 13)
		b.name = "BagItem_%d" % i
		b.icon = PixelArt.item_texture(id)
		b.add_theme_constant_override("icon_max_width", 20)
		b.expand_icon = true  # a tall weapon's picture shrinks to the row instead of stretching the button
		b.custom_minimum_size.y = 26
		b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.x = 60
		b.tooltip_text = GameData.item_details(id) + ("\n" + GameData.worn_text(id, lost) if lost > 0 else "") \
			+ "\n" + GameData.item_compare(id, worn) + "\n" + tr("Click: wear it, or put it in the stash.")
		var menu := PopupMenu.new()
		menu.name = "BagMenu_%d" % i
		var why := m.bag_swap_block_reason(i)
		menu.add_item(tr("Wear (replaces %s)") % (GameData.item_name(worn) if worn != "" else tr("nothing")), BAG_WEAR)
		menu.set_item_disabled(menu.get_item_index(BAG_WEAR), why != "")
		menu.set_item_tooltip(menu.get_item_index(BAG_WEAR), why if why != "" else tr("Swaps it with what is worn there (%s), which goes into the bag.") % (GameData.item_name(worn) if worn != "" else tr("nothing")))
		menu.add_item(tr("To the stash"), BAG_STASH)
		menu.set_item_tooltip(menu.get_item_index(BAG_STASH), tr("Puts it in the stash."))
		menu.id_pressed.connect(_bag_menu.bind(i))
		b.add_child(menu)
		b.pressed.connect(func(): menu.popup(Rect2i(Vector2i(b.get_screen_position() + Vector2(0, b.size.y)), Vector2i.ZERO)))
		UIStyle.deed(b, "bag_swap", m)
		row.add_child(b)
	return row


func _bag_menu(choice: int, bag_index: int) -> void:
	if choice == BAG_WEAR:
		_bag_swap(bag_index)
	else:
		_bag_to_stash(bag_index)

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
	# Step 22c: what they practised rises by itself; the player adds one more.
	var lessons: Array = m.level_lessons.map(func(s): return tr(GameData.level_stat_name(s)))
	var title := UIStyle.wrapped_label(tr("▲ Level up! Practice raises %s and %s. Pick one more:") % [lessons[0], lessons[1]], 14, UIStyle.GOLD)
	title.tooltip_text = tr("The two stats they practised most in battle rise by themselves, and their practice is used up; the others keep theirs for the next level.")
	title.mouse_filter = Control.MOUSE_FILTER_PASS
	title_row.add_child(title)
	if m.level_ups > 1:  # levels still waiting
		var more := UIStyle.label("+%d" % (m.level_ups - 1), 14, UIStyle.MUTED)
		more.tooltip_text = tr("(%d more after this one)") % (m.level_ups - 1)
		more.mouse_filter = Control.MOUSE_FILTER_PASS
		title_row.add_child(more)
	var confirm := UIStyle.small_button(tr("Confirm (%d/%d)") % [_picks.size(), GameData.LEVEL_UP_PICKS], 150)
	confirm.disabled = _picks.size() != GameData.LEVEL_UP_PICKS
	confirm.pressed.connect(_confirm_level_up)
	UIStyle.deed(confirm, "level_up", m)
	title_row.add_child(confirm)
	col.add_child(title_row)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	# Each button: the stat now → after, and the gain. A top roll for its range is in gold.
	for stat in GameData.LEVEL_UP_STATS:
		var field: String = stat[0]
		var roll := int(m.level_rolls.get(field, 0))
		var now := int(m.get(field))
		var flames := m.flames_text(field)
		var lesson := m.level_lessons.has(field)
		var span := m.rise_range(field)
		var b := UIStyle.small_button("%s%s  %d → %d" % [tr(stat[1]), (" " + flames) if flames != "" else "", now, now + roll], 0, 12)
		b.clip_text = true  # a long stat name must not widen the window
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
		b.button_pressed = lesson or _picks.has(field)
		b.tooltip_text = tr("+%d (this level rolled %d to %d)") % [roll, span.x, span.y]
		if lesson:  # settled already: shown pressed, not to be clicked
			b.disabled = true
			b.add_theme_stylebox_override("disabled", b.get_theme_stylebox("pressed"))
			b.add_theme_color_override("font_disabled_color", UIStyle.GOLD if roll >= span.y and span.y > span.x else UIStyle.TEXT)
			b.tooltip_text += "\n" + tr("Rises by itself: what they practised most.")
		if flames != "":
			b.tooltip_text += "\n" + prowess_tip(m, field)
		if roll >= span.y and span.y > span.x:
			b.add_theme_color_override("font_color", UIStyle.GOLD)
			b.add_theme_color_override("font_pressed_color", Color(1.0, 0.85, 0.5))
			b.tooltip_text += "\n" + tr("Best possible roll!")
		b.toggled.connect(_toggle_pick.bind(field))
		grid.add_child(b)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(grid)
	return panel


## Points to spend: a short panel that leads to the tree.
func _build_skill_prompt(m: Combatant) -> Control:
	var panel := PanelContainer.new()
	var style := UIStyle.box(Color(0.2, 0.16, 0.08), UIStyle.GOLD, 2)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	var points := tr("%d skill points") % m.skill_points if m.skill_points > 1 else tr("1 skill point")
	row.add_child(UIStyle.wrapped_label(tr("★ %s to spend. Skills grow by weapon, by armor and by role.") % points, 14, UIStyle.GOLD))
	var open := UIStyle.small_button(tr("Open skill tree"), 180)
	open.pressed.connect(_open_tree)
	row.add_child(open)
	return panel


## "Skills: A, B" in BBCode; the ones that don't work with the current gear in grey.
func _skills_bbcode(m: Combatant) -> String:
	if m.skills.is_empty():
		return "[color=#%s]%s[/color]" % [UIStyle.MUTED.to_html(false), tr("No skills yet.")]
	var names: Array = []
	for id in m.skills:
		if m.skill_active(id):
			names.append(GameData.skill_name(id))
		else:
			names.append("[color=#%s]%s[/color]" % [LOCKED_TEXT.to_html(false), GameData.skill_name(id)])
	return "[color=#%s]%s[/color]" % [Color(0.85, 0.78, 0.55).to_html(false), tr("Skills: %s") % ", ".join(names)]


# ------------------------------------------------------------------ skill tree

## The tree: one row per branch (grouped in weapons, armor and roles), up to 8 tiers per row, and below
## it what the selected skill does, with the Learn button.
func _build_tree(m: Combatant) -> Control:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.custom_minimum_size.x = TREE_WIDTH
	col.add_theme_constant_override("separation", 6)

	# Header: who, points, and the way back to the sheet.
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_theme_constant_override("separation", 0)
	titles.add_child(UIStyle.plate(UIStyle.trimmed_label(tr("Skill tree — %s") % m.display_name, 20, UIStyle.GOLD)))
	var points_text := tr("Level %d  ·  skill points: %d") % [m.level, m.skill_points]
	var points_label := UIStyle.label(points_text, 13, UIStyle.GOLD if m.skill_points > 0 else UIStyle.MUTED)
	points_label.mouse_filter = Control.MOUSE_FILTER_STOP
	points_label.tooltip_text = level_tip(m) if not Pets.is_pet(m) else Pets.level_tip(m)  # step 43c
	titles.add_child(points_label)
	top.add_child(titles)
	var back := UIStyle.small_button(tr("Back to the sheet"), 170)
	back.name = "TreeBack"
	back.pressed.connect(_close_tree)
	top.add_child(back)
	col.add_child(top)
	col.add_child(UIStyle.wrapped_label(tr("Every skill always works: there is no gear to think of   ·   ★ learned") if Pets.is_pet(m) else tr("◆ fits the %s   ·   in use: works with the gear they have on now   ·   ★ learned") % m.title().to_lower(), 12))

	# The branches shown: only those open to them (their own background's and race's, never another's: step 12e) with
	# skills from their own pool (step 12d). The columns: only the tiers those branches use (step 18a: eight tiers,
	# filled branch by branch in 18b to 18g).
	var shown := {}
	var all_shown: Array = []
	for group in GameData.SKILL_GROUPS:
		shown[group] = GameData.group_branches(group).filter(func(b): return m.branch_open(b) and _pool_in_branch(m, b))
		all_shown.append_array(shown[group])
	var tiers := GameData.used_tiers(all_shown)

	# Column headers: the level of each tier.
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", TREE_GAP)
	var spacer := Control.new()
	spacer.custom_minimum_size.x = TREE_NAME_WIDTH
	head.add_child(spacer)
	for i in tiers.size():
		var l := UIStyle.label(tr("Level %d") % GameData.SKILL_TIER_LEVELS[int(tiers[i]) - 1], 13, UIStyle.MUTED)
		l.mouse_filter = Control.MOUSE_FILTER_STOP
		l.tooltip_text = tr("Tier %d of 8: its skills can be learned from level %d.") % [tiers[i], GameData.SKILL_TIER_LEVELS[int(tiers[i]) - 1]]
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		head.add_child(l)
	col.add_child(head)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var rows := VBoxContainer.new()
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows.add_theme_constant_override("separation", 2)
	scroll.add_child(rows)
	# When the rows scroll, their bar takes room on the right: the headers give up as much, to stay over their columns.
	var bar := scroll.get_v_scroll_bar()
	var bar_room := Control.new()
	bar_room.visible = false
	head.add_child(bar_room)
	bar.visibility_changed.connect(func():
		bar_room.visible = bar.visible
		bar_room.custom_minimum_size.x = maxf(0.0, bar.size.x - TREE_GAP))
	var suggested: Array = GameData.background(m.background_id).get("branches", [])
	for group in GameData.SKILL_GROUPS:
		var branches: Array = shown[group]
		if branches.is_empty():
			continue
		rows.add_child(UIStyle.label(GameData.skill_group_name(group), 12, UIStyle.GOLD))
		for branch in branches:
			rows.add_child(_tree_row(m, branch, suggested.has(branch), tiers))
	col.add_child(scroll)
	col.add_child(_tree_info(m))
	return col


## A branch: its name (◆ if it suits the class; "in use" if the gear turns it on) and its skills.
func _tree_row(m: Combatant, branch: String, suits: bool, tiers: Array) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", TREE_GAP)
	var name_text := GameData.branch_name(branch)
	if suits:
		name_text = "◆ " + name_text
	var active := m.branch_active(branch)
	var in_use: bool = active and ["weapons", "styles", "armor"].has(GameData.SKILL_BRANCHES[branch]["group"])  # the others always work
	# Name and "in use" on one line.
	var name_box := HBoxContainer.new()
	name_box.custom_minimum_size.x = TREE_NAME_WIDTH
	name_box.add_theme_constant_override("separation", 4)
	name_box.mouse_filter = Control.MOUSE_FILTER_PASS
	name_box.tooltip_text = GameData.branch_hint(branch)
	var icon := SkillIcons.icon_rect(SkillIcons.branch_picture(branch), BRANCH_ICON)
	if not active:
		icon.modulate = Color(0.6, 0.6, 0.6)
	name_box.add_child(icon)
	var name_label := UIStyle.trimmed_label(name_text, 13, UIStyle.TEXT if active else UIStyle.MUTED)
	name_label.tooltip_text = GameData.branch_hint(branch)
	name_label.mouse_filter = Control.MOUSE_FILTER_PASS
	name_box.add_child(name_label)
	if in_use:
		var tag := UIStyle.label(tr("in use"), 11, CAN_LEARN)
		tag.mouse_filter = Control.MOUSE_FILTER_PASS
		name_box.add_child(tag)
	row.add_child(name_box)
	# One column per level; a skill not in their pool leaves its place empty (no arrows: no skill needs another).
	for tier in tiers:
		var id := GameData.branch_skill(branch, int(tier))
		if id == "" or not m.in_pool(id):
			var gap := Control.new()
			gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL  # as wide as a skill's button
			row.add_child(gap)
		else:
			row.add_child(_tree_node(m, id))
	return row


## One skill on the tree: learned (gold), can be learned now (green border), locked (dim).
## Every one can be clicked to read it below.
func _tree_node(m: Combatant, id: String) -> Button:
	var learned := m.has_skill(id)
	var text := GameData.skill_name(id)
	if learned:
		text = "★ " + text
	var b := UIStyle.small_button(text, 0, NODE_FONT)
	b.custom_minimum_size.y = NODE_HEIGHT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # two lines (step 18b)
	b.clip_text = true
	b.add_theme_constant_override("line_spacing", -3)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.tooltip_text = GameData.skill_desc(id)
	var bg := Color(0.29, 0.22, 0.15)
	var border := Color(0.63, 0.48, 0.27)
	var color := UIStyle.TEXT
	if learned:
		bg = LEARNED
		border = UIStyle.GOLD
		if not m.skill_active(id):
			bg = LEARNED.darkened(0.35)
			color = UIStyle.MUTED
	elif m.can_learn_skill(id):
		border = CAN_LEARN
	else:
		bg = Color(0.15, 0.13, 0.11)
		border = Color(0.29, 0.24, 0.19)
		color = LOCKED_TEXT
	var width := 3 if id == _skill_pick else 2
	if id == _skill_pick:
		border = Color(1.0, 0.9, 0.65)
	for state in ["normal", "hover", "pressed", "focus"]:
		var sb := UIStyle.box(bg.lightened(0.08) if state == "hover" else bg, border, width)
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		sb.content_margin_left = 4
		sb.content_margin_right = 4
		b.add_theme_stylebox_override(state, sb)
	for key in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(key, color)
	SkillIcons.give_tooltip_icon(b, SkillIcons.skill_icon(id), SkillIcons.skill_mark(id))
	b.pressed.connect(_select_skill.bind(id))
	return b


## Below the tree: what the selected skill does, why it can't be learned yet, and Learn.
func _tree_info(m: Combatant) -> Control:
	var panel := PanelContainer.new()
	var style := UIStyle.box(Color(0.2, 0.16, 0.08), UIStyle.GOLD, 2)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size.y = 68
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 2)
	row.add_child(text)
	var id := _skill_pick
	if id == "":
		var hint := tr("Click a skill to see what it does.")
		if m.skill_points > 0:
			hint += " " + tr("Green borders: can be learned now.")
		else:
			hint += " " + (tr("A skill point comes at levels 3, 5, 7, 9 and 11.") if Pets.is_pet(m) else tr("Each new level gives a skill point."))
		text.add_child(UIStyle.wrapped_label(hint, 14, UIStyle.GOLD))
		return panel
	var branch := GameData.skill_branch(id)
	var pic := SkillIcons.icon_rect(SkillIcons.skill_icon(id), SkillIcons.SIZE, SkillIcons.skill_mark(id))
	row.add_child(pic)
	row.move_child(pic, 0)
	text.add_child(UIStyle.label("%s  ·  %s, %s" % [GameData.skill_name(id), GameData.branch_name(branch),
		tr("level %d") % Combatant.skill_level(id)], 15, UIStyle.GOLD))
	text.add_child(UIStyle.wrapped_label(GameData.skill_desc(id), 14, UIStyle.TEXT))
	var status := ""
	var status_color := UIStyle.MUTED
	if m.has_skill(id):
		if m.skill_active(id) and m.skill_strength(id) < 1.0:  # step 35a: an armor skill partly on, by the Load
			status = tr("Learned; at their Load (%d) it works at %d%%.") % [m.armor_load(), roundi(m.skill_strength(id) * 100)] + " " + GameData.branch_hint(branch)
			status_color = CAN_LEARN
		elif m.skill_active(id):
			status = tr("Learned.")
			status_color = CAN_LEARN
		else:
			status = tr("Learned, but it does nothing with the gear they have on now.") + " " + GameData.branch_hint(branch)
			status_color = UIStyle.BAD
	else:
		status = m.skill_block_reason(id)
		if status == "":
			status = GameData.branch_hint(branch)
			status_color = CAN_LEARN
	text.add_child(UIStyle.wrapped_label(status, 13, status_color))
	if not m.has_skill(id):
		var learn := UIStyle.small_button(tr("Learn"), 120)
		learn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		learn.disabled = not m.can_learn_skill(id)
		learn.pressed.connect(_confirm_skill)
		learn.name = "LearnSkill"
		UIStyle.deed(learn, "learn", Game.company[selected])  # (step 43c: an animal's is its handler's player's)
		row.add_child(learn)
	return panel


func _build_stash(m: Combatant) -> Control:
	var col := VBoxContainer.new()
	col.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 4)
	col.add_child(UIStyle.header(tr("Stash — click Equip to give it to %s") % m.display_name, 15))
	col.add_child(_supplies_line())
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size.y = 100  # at least 3 items visible
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 2)
	scroll.add_child(list)
	col.add_child(scroll)
	_add_pet_rows(list, m)  # step 43a
	_add_wild_rows(list)  # step 43d
	if Game.stash.is_empty():
		list.add_child(UIStyle.label(tr("No gear. Items come from battle loot or town markets."), 13, UIStyle.MUTED))
		_add_supply_rows(list)
		return col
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
		var lost := Game.stash_entry_wear(i)  # step 20a-1
		var line := UIStyle.wrapped_label("%s  —  %s" % [GameData.item_name(id), GameData.item_summary(id) \
			+ ("; " + GameData.worn_text(id, lost) if lost > 0 else "")], 14, UIStyle.GOLD if GameData.is_unique(id) else UIStyle.TEXT)  # 23c
		line.name = "StashLine_%d" % i  # step 23c: --show-tip
		var current := m.gear(GameData.item_slot(id))
		var misfit := m.misfit_reason(id) if m.has_slot(GameData.item_slot(id)) else ""  # an orc's armor on a man
		# Step 21b: the full numbers, and the difference from what is worn there (or why it is not for them).
		line.tooltip_text = GameData.item_details(id) + ("\n" + GameData.worn_text(id, lost) if lost > 0 else "") \
			+ "\n" + (misfit if misfit != "" else GameData.item_compare(id, current))
		line.mouse_filter = Control.MOUSE_FILTER_PASS
		text.add_child(line)
		var replaced := GameData.item_name(current) if current != "" else tr("nothing")
		if GameData.is_two_handed(id) and m.has_shield():
			replaced = tr("%s and the shield") % replaced
		elif GameData.is_two_handed(id) and m.has_two_weapons():
			replaced = tr("%s and %s") % [replaced, GameData.item_name(m.gear("left_hand"))]
		var replaces := UIStyle.wrapped_label(misfit if misfit != "" else \
			tr("replaces: %s") % replaced + "  ·  " + GameData.item_compare(id, current), 13, UIStyle.MUTED)
		replaces.name = "Compare_%d" % i
		text.add_child(replaces)
		row.add_child(text)
		var b := UIStyle.small_button(tr("Equip"), 100)
		b.disabled = not m.can_equip(id)
		b.tooltip_text = m.equip_block_reason(id)
		b.pressed.connect(_equip.bind(i))
		UIStyle.deed(b, "equip", m)
		row.add_child(b)
		if m.can_hold_second() and GameData.fits_left_hand(id):  # step 18d
			var left := UIStyle.small_button(tr("Left hand"), 100)
			left.disabled = not m.can_equip(id, "left_hand")
			left.tooltip_text = tr("%s wields a two-handed weapon: no hand left for another.") % m.display_name if left.disabled \
				else tr("Wields it in the left hand, beside the other weapon. Replaces: %s.") \
					% (GameData.item_name(m.gear("left_hand")) if m.gear("left_hand") != "" else tr("nothing"))
			left.pressed.connect(_equip.bind(i, "left_hand"))
			UIStyle.deed(left, "equip", m)
			row.add_child(left)
		if m.has_bag():  # step 23h-1
			var bag := UIStyle.small_button(tr("To bag"), 90)
			bag.name = "StashToBag_%d" % i
			bag.disabled = m.bag_full()
			bag.tooltip_text = tr("The bag is full (%d of %d).") % [m.bag.size(), m.bag_size()] if bag.disabled \
				else tr("Puts it in %s's bag, to swap in battle (%d AP).") % [m.display_name, GameData.BAG_SWAP_AP]
			bag.pressed.connect(_stash_to_bag.bind(i))
			UIStyle.deed(bag, "stash_to_bag", m)
			row.add_child(bag)
		list.add_child(row)
	_add_supply_rows(list)
	return col


## Step 30a: the supplies carried, after the gear in the stash, each a thing of its own (sold in markets; spent on the
## road in later parts).
static func _add_supply_rows(list: VBoxContainer) -> void:
	for e in Game.supplies:
		var srow := HBoxContainer.new()
		srow.add_theme_constant_override("separation", 8)
		srow.add_child(Supplies.icon(str(e["kind"])))
		var sline := UIStyle.wrapped_label(Supplies.entry_text(e, Game.day()), 14, UIStyle.TEXT)
		sline.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sline.tooltip_text = Supplies.kind_tip(str(e["kind"]))
		sline.mouse_filter = Control.MOUSE_FILTER_PASS
		srow.add_child(sline)
		list.add_child(srow)


## Step 30a: the supplies the company carries, at the head of the stash: the three counters, and each entry (a sack of
## grain, 30 of 30 food) on hovering them.
static func _supplies_line() -> Control:
	var row := HBoxContainer.new()
	row.name = "SuppliesRow"
	row.add_theme_constant_override("separation", 6)
	for type in Supplies.TYPES:
		row.add_child(Supplies.icon(type, 22))
		var n := Game.supply_total(type)
		var text := Loc.t("%s %d (%d days)") % [Supplies.type_name(type), n, Game.food_days()] if type == "food" \
			else "%s %d" % [Supplies.type_name(type), n]
		var l := UIStyle.label(text, 14, UIStyle.BAD if type == "food" and Game.food_days() < 2 else UIStyle.TEXT)
		var lines: Array = [Glossary.tip(type)]
		for e in Game.supplies:
			if Supplies.type_of(str(e["kind"])) == type:
				lines.append("•  " + Supplies.entry_text(e, Game.day()))
		if lines.size() == 1:
			lines.append(Loc.t("None carried."))
		l.tooltip_text = "\n".join(lines)
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(l)
	# Step 30e: the load against what the company can carry, and its beasts.
	row.add_child(Supplies.icon("load", 22))
	var load_text := Loc.t("Load %s / %d") % [Supplies.weight_text(Game.carried_weight()), Game.carry_limit()]
	if not Game.beasts.is_empty():
		load_text += " (%s)" % ", ".join(Game.beasts.map(func(id): return Supplies.beast_name(id).to_lower()))
	var load := UIStyle.label(load_text, 14,
		UIStyle.BAD if Game.overloaded() else UIStyle.TEXT)
	load.name = "LoadLabel"
	load.tooltip_text = WorldHUD.load_tip()
	load.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(load)
	if not Game.goods.is_empty():  # step 32f: trade goods and valuables, all in one line's tooltip
		var many: int = Game.goods.values().reduce(func(a, b): return a + b, 0)
		var goods := UIStyle.label(Loc.t("Goods %d") % many, 14, UIStyle.GOLD)
		goods.name = "GoodsLabel"
		goods.tooltip_text = Glossary.tip("goods") + "\n" + "\n".join(Game.goods.keys().map(func(g): return "•  %s %d (%s)" % [Goods.good_name(g), int(Game.goods[g]),
			Loc.t("weight %s") % Supplies.weight_text(float(Goods.info(g)["weight"]) * int(Game.goods[g]))]))
		goods.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(goods)
	for id in Game.kit:  # step 32d: the company's kit, an icon each
		var piece := Supplies.icon(id, 22)
		piece.name = "Kit_" + str(id)
		piece.tooltip_text = "%s\n%s" % [Gifts.kit_name(id), Gifts.kit_tip(id)] + ("\n" + Taming.who_text() if id == Taming.POLE else "")
		piece.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(piece)
	return row


static func _item_icon(id: String, size := 32) -> Control:
	var tr := TextureRect.new()
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST  # pixel art, sharp (the interface's text is smoothed)
	tr.custom_minimum_size = Vector2(size, size)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if id != "":
		tr.texture = PixelArt.item_texture(id)
	return tr


# ------------------------------------------------------------------ actions

## Step 40f: asks for something of the fighter shown (Requests): done at once here, or by the captain's PC for a friend.
func _ask(kind: String, values := {}) -> bool:
	return Requests.ask(kind, values.merged({"who": selected, "name": Game.company[selected].display_name}))


func _equip(stash_index: int, in_slot := "") -> void:
	_ask("equip", {"i": stash_index, "id": Game.stash[stash_index], "slot": in_slot})
	_rebuild()


func _unequip(slot: String) -> void:
	_ask("unequip", {"id": slot})
	_rebuild()


# Step 23h-1: the bag.
func _wear_to_bag(slot: String) -> void:
	_ask("wear_to_bag", {"id": slot})
	_rebuild()


func _stash_to_bag(stash_index: int) -> void:
	_ask("stash_to_bag", {"i": stash_index, "id": Game.stash[stash_index]})
	_rebuild()


func _bag_to_stash(bag_index: int) -> void:
	_ask("bag_to_stash", {"i": bag_index, "id": Game.company[selected].bag_ids()[bag_index]})
	_rebuild()


func _bag_swap(bag_index: int) -> void:
	_ask("bag_swap", {"i": bag_index, "id": Game.company[selected].bag_ids()[bag_index]})
	_rebuild()


func _toggle_pick(on: bool, field: String) -> void:
	if on and not _picks.has(field):
		if _picks.size() >= GameData.LEVEL_UP_PICKS:
			_picks.pop_front()  # one pick (step 22c): another stat takes its place
		_picks.append(field)
	elif not on:
		_picks.erase(field)
	_rebuild()


func _confirm_level_up() -> void:
	if _ask("level_up", {"fields": _picks.duplicate()}) or Game.borrowed:
		_picks.clear()
	_rebuild()


## Step 43c: whose tree is open: the one selected, or from an animal's page, the animal.
func _tree_of() -> Combatant:
	var m: Combatant = Game.company[selected]
	return _pet_shown(m) if pet_open and _pet_shown(m) != null else m


func _open_tree() -> void:
	tree_open = true
	_skill_pick = ""
	_rebuild()


func _close_tree() -> void:
	tree_open = false
	_skill_pick = ""
	_rebuild()


## Clicking a skill on the tree selects it (clicking it again clears the selection).
func _select_skill(id: String) -> void:
	_skill_pick = "" if _skill_pick == id else id
	_rebuild()


## Learns the selected skill; it stays selected, to read what it now does.
func _confirm_skill() -> void:
	_ask("learn", {"id": _skill_pick, "pet": pet_open and Pets.is_pet(_tree_of()), "second": pet_open and pet_second and Pets.is_pet(_tree_of())})
	_rebuild()


## Step 21b: a stat's tooltip on the sheet: its number and where it comes from ("Defense 30: 20 own, +10 Wooden shield"), the
## bonuses to hit that count only in battle (Attack, Aim), then what the stat is and what changes it (the glossary).
static func stat_tip(m: Combatant, stat: String) -> String:
	var lines: Array = [m.breakdown_text(stat)]
	if stat in ["melee_skill", "ranged_skill"]:
		var keys := ["hit", "melee_hit" if stat == "melee_skill" else "ranged_hit"]
		var sources := m.mod_sources(keys)
		if not sources.is_empty():
			var total := 0
			var words: Array = []
			for s in sources:
				total += int(s[1])
				words.append("%+d %s" % [int(s[1]), str(s[0])])
			lines.append(Loc.t("In battle, %+d to hit: %s.") % [total, ", ".join(words)])
	lines.append(Glossary.tip(stat))
	return "\n".join(lines)


## Step 44c: what wages are, and how much of them goes to whoever follows the camp.
static func wages_tip() -> String:
	var tip := Glossary.tip("wages")
	if Game.followers_pay() > 0:
		tip += "\n" + Loc.t("Now, each day: %d for the %d members and %d for the camp followers (%d%% of it, for the %d past ten).") % [Game.member_wages(), Game.company.size(),
			Game.followers_pay(), roundi(Game.FOLLOWERS_SHARE * 100 * (Game.company.size() - Game.COMPANY_ALONE)), Game.company.size() - Game.COMPANY_ALONE]
	return tip


## Step 21b: the wage's tooltip on the sheet's title line: how much, where it came from, what changes it.
static func wage_tip(m: Combatant) -> String:
	return Loc.t("Wage: %d gold a day. It began as a tenth of their price to join, more or less by their traits and background, and rises by %d with each level; some events raise it.") % [m.wage, GameData.WAGE_PER_LEVEL] \
		+ "\n" + Glossary.tip("wages")


## A stat's practice (step 22c): how much, from what, and whether it will rise by itself on the next level up.
static func practice_tip(m: Combatant, stat: String) -> String:
	var points := float(m.practice.get(stat, 0.0))
	var lines: Array = []
	if points <= 0.0:
		lines.append(Loc.t("Practice: none yet. %s") % Loc.t(GameData.PRACTICE_FROM[stat][0]))
	else:
		lines.append(Loc.t("Practice: %d. %s") % [roundi(points), Loc.t(GameData.PRACTICE_FROM[stat][1]) % int(m.practice_deeds.get(stat, 0))])
	if m.prowess_flames(stat) > 0:
		lines.append(Loc.t("Their Prowess %s gathers it %s times as fast.") % [m.flames_text(stat), Loc.decimal(m.practice_mult(stat))])
	var lead := m.most_practised().slice(0, GameData.LEVEL_UP_LESSONS)
	if lead.has(stat):
		lines.append(Loc.t("Among the two practised most: as it stands, it rises by itself on the next level up."))
	else:
		lines.append(Loc.t("The two stats practised most rise by themselves on a level up; you pick one more."))
	return "\n".join(lines)


## What a stat's Prowess means: "Prowess (two flames): rises 2 to 3 on each level up."
static func prowess_tip(m: Combatant, stat: String) -> String:
	var span := m.rise_range(stat)
	var text := Loc.t("Prowess %s: rises %d to %d when a level up raises it, and gathers practice %s times as fast.") % [
		m.flames_text(stat), span.x, span.y, Loc.decimal(m.practice_mult(stat))]
	var vet := m.veteran_rise_range(stat)
	return text + "\n" + Loc.t("As a veteran (above level %d): %d to %d on every level up.") % [GameData.VETERAN_AFTER, vet.x, vet.y] + "\n" + Glossary.tip("prowess")


## The level's tooltip (step 18a), on the sheet's XP line and the tree's points: the level and what the next needs,
## how skill points come and when the next does, what a veteran's level up gives, and the last one's rises.
static func level_tip(m: Combatant) -> String:
	var lines: Array = []
	var next := m.next_level_xp()
	if next < 0:
		lines.append(Loc.t("Level %d, the highest.") % m.level)
	else:
		lines.append(Loc.t("Level %d of %d: %d XP to the next level (%d in all).") % [m.level, GameData.MAX_LEVEL, next - m.xp, next])
	lines.append(Loc.t("Skill points: one each level up to level %d, then one every %d levels.") % [GameData.POINT_EVERY_LEVEL_TO, GameData.VETERAN_POINT_EVERY])
	var point_at := GameData.next_point_level(m.level)
	if point_at > 0:
		lines.append(Loc.t("Next skill point at level %d.") % point_at)
	if m.level < GameData.VETERAN_AFTER:
		lines.append(Loc.t("Each level up: the two stats they practised most in battle rise by themselves, and you pick one more. Above level %d they are a veteran: every stat rises by 1 on each level up, more with Prowess.") % GameData.VETERAN_AFTER)
	else:
		lines.append(Loc.t("A veteran: every stat rises by 1 on each level up, more with Prowess (1 to 2 for %s, 1 to 3 for %s, 1 to 4 for %s).") % [
			Flames.MARK, Flames.MARK.repeat(2), Flames.MARK.repeat(3)])
	if not m.last_veteran_rise.is_empty():
		var parts: Array = []
		for entry in GameData.LEVEL_UP_STATS:
			if m.last_veteran_rise.has(entry[0]):
				parts.append("%s +%d" % [Loc.t(entry[1]), int(m.last_veteran_rise[entry[0]])])
		lines.append(Loc.t("Last level up: %s.") % ", ".join(parts))
	return "\n".join(lines)


## Endurance's tooltip (step 19a): what it is, where the number came from, what changes it.
static func endurance_tip(m: Combatant) -> String:
	var span: Array = GameData.endurance_range(m.background_id, m.kit_id)
	var lines: Array = [Loc.t("Endurance %d: the effort they can give in a battle before tiring. With their gear it sets the most fatigue they can build up.") % m.endurance]
	lines.append(Loc.t("Born with %d to %d from their background.") % [int(span[0]), int(span[1])])
	var race_bonus := int(GameData.race(m.race_id).get("endurance", 0))
	if race_bonus != 0:
		lines.append(Loc.t("%s from their race (%s).") % [("+" if race_bonus > 0 else "") + str(race_bonus), Loc.t(str(GameData.race(m.race_id)["name"]))])
	var rise := m.rise_range("endurance")
	lines.append(Loc.t("Rises %d to %d when a level up raises it.") % [rise.x, rise.y])
	# Step 19b: the pool the gear leaves.
	var gear := m.gear_fatigue()
	var penalty := m.fatigue_penalty()
	if gear > 0:
		var pool_line := Loc.t("Fatigue pool %d: Endurance less %d for the gear's fatigue.") % [m.max_fatigue(), penalty]
		if penalty < gear:
			pool_line += " " + Loc.t("Broad back halves the body armor's.")
		if m.endurance - penalty < GameData.MIN_FATIGUE_POOL:
			pool_line += " " + Loc.t("Never below %d.") % GameData.MIN_FATIGUE_POOL
		lines.append(pool_line)
		lines.append(Loc.t("Lighter gear leaves a bigger pool; each item shows its fatigue."))
	return "\n".join(lines)


## Does any skill of the branch sit in their pool?
static func _pool_in_branch(m: Combatant, branch: String) -> bool:
	return GameData.SKILLS.keys().any(func(id): return GameData.skill_branch(id) == branch and m.in_pool(id))
