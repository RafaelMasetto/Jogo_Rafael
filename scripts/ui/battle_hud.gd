class_name BattleHUD
extends CanvasLayer
## Battle interface: turn order, unit sheet, combat log and buttons.
## All built in code so it is easy to read and change (style in ui_style.gd).

signal end_turn_requested
signal wait_requested
signal retreat_requested
signal restart_requested
## Step 40d: the captain does not wait for a friend's orders any more.
signal play_on_requested
## Step 44d: the button (or O) that hands fighters to the AI or takes them back; and what was chosen in its window (Battle._on_own_chosen).
signal own_requested
signal own_chosen(what: String)
## Ability button (Shield Wall, War Cry...).
signal ability_requested(id: String)
## Step 23h-1: an item of the bag picked to take out (its place in the bag).
signal bag_swap_requested(index: int)
## The mouse went over a portrait in the turn order (null: it left it).
signal queue_hovered(unit: BattleUnit)
## Step 44b: a click on a portrait in the turn order: the view goes to them.
signal queue_clicked(unit: BattleUnit)
## Right click on a portrait in the turn order: that unit's full sheet.
signal sheet_requested(unit: BattleUnit)

## The interface around the board, in canvas pixels: the right panel's width (from the screen's right
## edge), the top bar's height and the room the bottom bar takes under the board (see Battle._layout()).
const SIDE_PANEL_WIDTH := 456.0
const TOP_BAR_HEIGHT := 68.0
const BOTTOM_BAR_HEIGHT := 112.0
## The painted icon on an ability button (step 14a).
const ABILITY_ICON := 28
## The width of an action's button when there are eight or more (step 18d).
const CROWDED_WIDTH := 46
## The room all of them share then, beside the turn buttons (step 18e).
const CROWDED_ROOM := 441
## The turn order in the top bar: where it starts (after the title and the round) and the room each
## portrait takes, separation included.
const QUEUE_LEFT := 430.0
const QUEUE_ENTRY_WIDTH := 44.0

var _root: Control
var _round_label: Label
## The round being fought (step 38b: what lasts a number of rounds is told by it).
var battle_round := 0
## Step 46c: the sleepers are those before the hut, whom no blow wakes.
var hut_night := false
## Step 34d: the time of day the battle is fought at (by day, dawn, dusk or night) and what its light costs sight.
var _light_label: Label
var light := 0
var light_kind := "day"
var _queue_box: HBoxContainer
var _portrait: TextureRect
var _name_label: Label
var _class_label: Label
var _hp_bar: ProgressBar
var _hp_label: Label
var _stat_labels := {}
var _stat_names := {}  # step 21d: the panel's stat names, by key
## Step 19c: the side panel's "Fatigue" name, whose tooltip follows the unit shown.
var _weapon_label: Label
var _weapon_desc: Label
var _log: RichTextLabel
var _hint: Label
var _btn_wait: Button
var _btn_end: Button
var _btn_retreat: Button
var _ability_box: HBoxContainer
var _shield_label: Label
var _skill_label: Label
var _injury_label: Label
var _confirm_overlay: ColorRect
var _tooltip: PanelContainer
## Step 39b: a tip (Tips), over the foot of the side panel (Battle._tip_tick opens it and takes it away).
var tip: TipView
var _tooltip_label: Label
var _end_overlay: ColorRect
var _end_title: Label
var _end_body: Label
var _end_scroll: ScrollContainer
var _end_button: Button
var _end_panel: PanelContainer
## Under the title: _end_body (the summary), _end_table (each man's deeds), _end_after (the fallen, loot...).
var _end_content: VBoxContainer
var _end_table: GridContainer
var _end_after: Label
const END_NAME_WIDTH := 210.0
const END_NUMBER_WIDTH := 72.0
var _bottom_bar: PanelContainer
var _shown_unit: BattleUnit = null
## The turn order's entries: [unit, its frame's style, its usual border colour, its usual border width].
var _queue_entries: Array = []
## The unit under the mouse on the board, whose portrait is lit up (see highlight_in_queue).
var _queue_lit: BattleUnit = null
## Under the mouse in the turn order (so a rebuilt queue can let go of it).
var _queue_hover: BattleUnit = null
## The full sheet (right click on a unit): a dark overlay with a panel; any click closes it.
var _sheet_overlay: ColorRect
var _sheet_box: VBoxContainer
var _sheet_panel: PanelContainer
var _sheet_scroll: ScrollContainer

## A question before an action (ask()): its window, texts, and what "yes" does.
var _ask_overlay: ColorRect
var _ask_title: Label
var _ask_text: Label
var _ask_yes: Button
var _ask_no: Button
var _ask_action := Callable()
## Step 23h-1: the Bag window (open_bag): which item to take out.
var _bag_overlay: ColorRect
var _bag_box: VBoxContainer
## Where the tooltip goes when it is not following the mouse (Tab picked a target): canvas point, or x < 0.
var _tooltip_anchor := Vector2(-1, -1)

## Step 40a: whose fighter the side panel shows, and the name called when the mouse changes hands.
var _player_tag: Label
var _call_panel: PanelContainer
var _call_label: Label
## Real seconds left to it (0: none is up).
var _call_left := 0.0
var _board := Rect2()
## How long the call stays, in real seconds whatever the battle's speed.
const CALL_TIME := 1.0
const CALL_FADE := 0.25
## The most of it one frame takes: a slow one (the battle opening) must not swallow the call before it is seen.
const CALL_FRAME := 0.05

const QUEUE_LIT_BORDER := Color(1.0, 0.97, 0.85)


func _ready() -> void:
	layer = 10
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UIStyle.make_theme()
	UIStyle.smooth_text(_root)
	add_child(_root)
	_build_top_bar()
	_build_side_panel()
	_build_bottom_bar()
	_build_call()
	_tooltip = UIStyle.tooltip_panel()
	_tooltip_label = UIStyle.label("", 15)
	_tooltip.add_child(_tooltip_label)
	_root.add_child(_tooltip)
	tip = TipView.new()
	_root.add_child(tip)
	_build_confirm_panel()
	_build_ask_panel()
	_build_bag_panel()
	_build_sheet_panel()
	_build_end_panel()
	# A window resized, or the interface size changed: keep the end window fitted and centered.
	_root.resized.connect(_on_root_resized)


func _unhandled_key_input(event: InputEvent) -> void:
	# Esc closes the retreat window without retreating, and the full sheet.
	if not event.is_pressed() or (event as InputEventKey).keycode != KEY_ESCAPE:
		return
	if _sheet_overlay.visible:
		_sheet_overlay.visible = false
		get_viewport().set_input_as_handled()
	elif _ask_overlay.visible:
		_ask_overlay.visible = false
		get_viewport().set_input_as_handled()
	elif _bag_overlay.visible:
		_bag_overlay.visible = false
		get_viewport().set_input_as_handled()
	elif _confirm_overlay.visible:
		_confirm_overlay.visible = false
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_call_tick(delta / maxf(Engine.time_scale, 0.01))
	if _show_named_tip():  # step 21f: --show-tip holds the tooltip by its control
		pass
	elif _tooltip.visible:
		_place_tooltip()


# ------------------------------------------------------------------ API used by the battle

## Step 34d: the battle's light (GameData.light_sight's number, light_kind's name), beside the round.
func set_light(amount: int, kind: String) -> void:
	light = amount
	light_kind = kind
	var names := {"day": tr("By day"), "dawn": tr("Dawn"), "dusk": tr("Dusk"), "night": tr("Night")}
	_light_label.text = names.get(kind, "")
	_light_label.tooltip_text = tr("Fought by day: everyone sees as far as their Sight.") if amount == 0 \
		else tr("Fought at %s: everyone sees %d tile(s) less than their Sight; the undead see in the dark. Night is 21:00 to 5:00 (3 less), dawn 5:00 to 7:00 and dusk 18:00 to 21:00 (1 less).") % [str(names.get(kind, "")).to_lower(), absi(amount)]


## Step 46c: a night at the burning river, which is light enough.
func set_river_light() -> void:
	_light_label.text = tr("Night")
	_light_label.tooltip_text = tr("Fought at night, by the light of the burning river: everyone sees as far as their Sight.")


func set_round(n: int) -> void:
	battle_round = n
	_round_label.text = tr("Round %d") % n


## Step 34a: marks the name of someone out of sight in a log line (Battle._name_bb); a line that names nobody else, only
## the unseen, is left out (`someone unseen stops to catch their breath` says nothing).
const UNSEEN_MARK := "\u2063"


func log_message(text: String) -> void:
	if text.contains(UNSEEN_MARK) and not text.contains("[url=unit:"):
		return
	text = text.replace(UNSEEN_MARK, "")
	if not Game.debug_fast:
		_log.append_text(Glossary.linked(text) + "\n")  # step 21a: the terms in it explain themselves on hover
	if Game.print_battle_log:
		print("  | ", _strip_bbcode(text))


## The unit a name in the log stands for ("unit:<instance id>"), or null (gone, or not a name).
static func log_unit(meta: Variant) -> BattleUnit:
	var text := str(meta)
	if not text.begins_with("unit:"):
		return null
	var obj := instance_from_id(int(text.get_slice(":", 1)))
	return obj as BattleUnit if obj is BattleUnit else null


## Strips the color tags ([color=...]) to print to the console.
static func _strip_bbcode(text: String) -> String:
	var re := RegEx.create_from_string("\\[/?[a-z]+(=[^\\]]*)?\\]")
	return re.sub(text, "", true)


## Step 34a: whether the player sees a unit (Battle.shown); an enemy out of sight is a hooded `?` in the turn order.
var is_shown: Callable = func(_u): return true
## Step 44d: whether this PC's player has left a fighter to the AI (Battle.on_their_own).
var is_on_own: Callable = func(_u): return false
## Step 42c: whether they stand in the smoke of a pot; the battle says.
var in_smoke: Callable = func(_u): return false
## Step 43d: a half-wild animal's chance to hold itself back, in %.
var battle_nerve: Callable = func(_u): return 0
var _btn_own: Button
var _some_on_own := false
## The hooded portrait of an enemy out of sight.
const UNSEEN_COLOR := Color(0.16, 0.13, 0.12)


func update_queue(current: BattleUnit, queue: Array) -> void:
	UIStyle.clear_children(_queue_box)
	_queue_entries.clear()
	# The portrait under the mouse is about to go: let go of it (its unit stops being lit up).
	if _queue_hover != null:
		_queue_hover = null
		queue_hovered.emit(null)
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
		if not is_shown.call(u):  # step 34a: someone acts, not who or where
			sb.bg_color = UNSEEN_COLOR
			var q := UIStyle.label("?", 22, UIStyle.MUTED)
			q.custom_minimum_size = Vector2(32, 40)
			q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			q.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			q.mouse_filter = Control.MOUSE_FILTER_IGNORE
			box.add_child(q)
			box.tooltip_text = tr("An enemy out of sight: they act here, but no one of the company sees who, or where.")
			_queue_entries.append([u, sb, sb.border_color, sb.get_border_width(SIDE_TOP)])
			_queue_box.add_child(box)
			continue
		box.tooltip_text = "%s (%s)" % [u.data.display_name, u.data.full_title()]
		if u.ally:
			box.tooltip_text += " — " + (tr("must survive") if u.vip else tr("ally"))
		if u.is_fleeing():
			box.modulate = Color(1, 1, 1, 0.5)
			box.tooltip_text += " — " + tr("fleeing")
		var pic := TextureRect.new()
		pic.texture = PixelArt.bust(u.portrait)
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST  # pixel art, sharp (the interface's text is smoothed)
		pic.custom_minimum_size = Vector2(32, 40)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(pic)
		if u.is_company() and Players.shared():  # step 40a: whose fighter, a stripe under the portrait
			var stripe := ColorRect.new()
			stripe.name = "PlayerStripe"
			stripe.color = Players.color(u.data.player)
			stripe.custom_minimum_size = Vector2(0, 5)
			stripe.size_flags_vertical = Control.SIZE_SHRINK_END
			stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
			box.add_child(stripe)
			box.tooltip_text += "\n" + tr("Player: %s") % Players.name_of(u.data.player)
		if is_on_own.call(u):  # step 44d
			var mark := UIStyle.label(tr("AI"), 12, UIStyle.GOLD)
			mark.name = "OwnMark"
			mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			box.add_child(mark)
			box.tooltip_text += "\n" + tr("On their own: the AI gives their orders until you take them back (O).")
		box.tooltip_text += "\n" + tr("Click: shows where they stand. Right click: full sheet")
		box.mouse_entered.connect(func():
			_queue_hover = u
			queue_hovered.emit(u))
		box.mouse_exited.connect(func():
			if _queue_hover == u:
				_queue_hover = null
				queue_hovered.emit(null))
		box.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
				sheet_requested.emit(u)
			elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				queue_clicked.emit(u))  # step 44b
		_queue_entries.append([u, sb, sb.border_color, sb.get_border_width(SIDE_TOP)])
		_queue_box.add_child(box)
	_light_queue()
	if shown < list.size():
		var more := UIStyle.label("+%d" % (list.size() - shown), 15, UIStyle.MUTED)
		more.tooltip_text = tr("%d more act later this round.") % (list.size() - shown)
		more.mouse_filter = Control.MOUSE_FILTER_PASS
		_queue_box.add_child(more)


## Lights up this unit's portrait in the turn order (the mouse is on it on the board); null: none.
func highlight_in_queue(u: BattleUnit) -> void:
	if u == _queue_lit:
		return
	_queue_lit = u
	_light_queue()


func _light_queue() -> void:
	for entry in _queue_entries:
		var sb: StyleBoxFlat = entry[1]
		var lit: bool = _queue_lit != null and entry[0] == _queue_lit
		sb.border_color = QUEUE_LIT_BORDER if lit else entry[2]
		sb.set_border_width_all(3 if lit else int(entry[3]))


func show_unit(u: BattleUnit) -> void:
	if Game.debug_fast:
		return
	if u == null or not is_instance_valid(u) or u.data == null:
		return
	_shown_unit = u
	var d := u.data
	_portrait.texture = PixelArt.bust(u.portrait)
	_name_label.text = d.display_name
	_player_tag.visible = u.is_company() and Players.shared()  # step 40a
	if _player_tag.visible:
		Players.set_tag(_player_tag, d)
	_class_label.text = tr("%s  ·  Level %d  ·  %s") % [d.full_title(), d.level, _side_text(u)]
	_hp_bar.max_value = d.max_hp
	_hp_bar.value = d.hp
	_hp_bar.add_theme_stylebox_override("fill", UIStyle.bar_fill(GameData.hp_color(float(d.hp) / float(d.max_hp))))
	_hp_label.text = tr("Health: %d / %d") % [d.hp, d.max_hp]
	var values := _stat_values(u)
	for key in values:
		_stat_labels[key].text = values[key]
	_stat_labels["morale"].add_theme_color_override("font_color", MORALE_COLORS[u.morale])
	_stat_labels["fatigue"].add_theme_color_override("font_color", UIStyle.BAD if u.is_exhausted() else UIStyle.TEXT)
	for key in _stat_labels:  # step 21d: every stat with its numbers and where they come from (19c, 20a-1: fatigue, armor)
		var tip := stat_tip(u, key)
		_stat_labels[key].tooltip_text = tip
		if _stat_names.has(key):
			_stat_names[key].tooltip_text = tip
	var hp_tip := tr("Health %d of %d.") % [d.hp, d.max_hp] + "\n" + d.breakdown_text("max_hp") + "\n" + Glossary.tip("max_hp")
	_hp_bar.tooltip_text = hp_tip
	_hp_label.tooltip_text = hp_tip
	_weapon_label.text = tr("%s  —  damage %d-%d, %d AP") % [GameData.item_name(d.gear("right_hand")), d.weapon_damage().x, d.weapon_damage().y, d.attack_ap()]
	_weapon_desc.text = GameData.item_desc(d.gear("right_hand"))
	_weapon_label.tooltip_text = weapon_tip(u)  # step 21d
	if d.ammo_needed() != "":  # step 23h-2: the shots left, or why there are none
		_weapon_label.text += "  ·  " + ammo_text(u)
		_weapon_label.tooltip_text += "\n" + ammo_tip(u)
	if d.worn_out("right_hand"):  # step 20a-2
		_weapon_desc.text = tr("Worn out: %d%% less damage until it is mended.") % roundi(100 * (1.0 - GameData.WORN_WEAPON_DAMAGE)) \
			+ ("\n" + _weapon_desc.text if _weapon_desc.text != "" else "")
	if d.has_two_weapons() or d.holds_thrown():  # step 18d: the left hand's, in place of the first one's words
		d.hand = "left_hand"
		_weapon_desc.text = tr("Left hand: %s") % (tr("%s  —  damage %d-%d, %d AP") \
			% [GameData.item_name(d.gear("left_hand")), d.weapon_damage().x, d.weapon_damage().y, d.attack_ap()])
		d.hand = ""
		if d.holds_thrown():  # step 23h-3: the throws left
			_weapon_desc.text += "  ·  " + tr("%d of %d throws left") % [maxi(0, GameData.weapon_throws(d.gear("left_hand")) - u.throws), GameData.weapon_throws(d.gear("left_hand"))]
	_shield_label.text = ""
	if d.has_shield():
		_shield_label.text = tr("%s: defense +%d, ranged +%d") % [GameData.item_name(d.gear("left_hand")), u.shield_now(false), u.shield_now(true)]
		if u.shield_wall:
			_shield_label.text += "  ·  " + tr("Shield Wall (+%d)") % (GameData.SHIELD_WALL_BONUS + d.skill_mod("shield_wall"))
	var state := _stance_text(u)  # step 17b: a stance, or what a blow left
	if state != "":
		_shield_label.text += ("  ·  " if _shield_label.text != "" else "") + state
	_shield_label.visible = _shield_label.text != ""
	_shield_label.tooltip_text = marks_tip(u, true)  # step 21d: the shield and every mark, one a line
	# Traits and skills (if any).
	var trait_text := tr("Traits: %s") % d.trait_names() if not d.traits.is_empty() else ""
	if d.has_trait("flight") and not d.can_fly():
		trait_text += " " + tr("(too heavy to fly)")
	elif u.free_steps > 0 and u.active:
		trait_text += " " + tr("(%d free tile(s))") % u.free_steps
	if not d.skills.is_empty():
		trait_text += ("  ·  " if trait_text != "" else "") + tr("Skills: %s") % d.skill_names()
	_skill_label.visible = trait_text != ""
	_skill_label.text = trait_text
	_skill_label.tooltip_text = d.traits_tooltip()
	_skill_label.mouse_filter = Control.MOUSE_FILTER_PASS
	_injury_label.visible = not d.injuries.is_empty() or not d.scars.is_empty()
	var hurt_lines: Array = []
	if not d.injuries.is_empty():
		hurt_lines.append(tr("Wounded: %s") % ", ".join(d.injuries.map(func(inj): return d.injury_text(inj))))
	if not d.scars.is_empty():  # step 20d
		hurt_lines.append(scars_line(d))
	_injury_label.text = "\n".join(hurt_lines)
	_injury_label.tooltip_text = injuries_tip() + ("\n\n" + scars_tip() if not d.scars.is_empty() else "")  # step 20c
	_injury_label.mouse_filter = Control.MOUSE_FILTER_PASS


## Step 23h-2: "arrows 8 / 12" (the shots left this battle), or "no arrows".
static func ammo_text(u: BattleUnit) -> String:
	var d := u.data
	if d.ammo_shots() <= 0:
		return Loc.t("no %s") % GameData.ammo_word(d.ammo_needed())
	return "%s %d / %d" % [GameData.ammo_word(d.ammo_needed()), maxi(0, d.ammo_shots() - u.shots), d.ammo_shots()]


## Step 23h-2: where the shots come from, and what happens when they run out.
static func ammo_tip(u: BattleUnit) -> String:
	var d := u.data
	if d.ammo_shots() <= 0:
		return d.ammo_block_reason()
	return Loc.t("%s: %d shots a battle, %d shot so far. Each shot or Aimed shot takes one, a Rain of arrows %d; out of them, the weapon cannot shoot until the battle is over, and the quiver is full again after it.") \
		% [GameData.item_name(d.gear("usable")), d.ammo_shots(), u.shots, GameData.RAIN_ARROWS]


## Step 21d: a stat's tooltip on the panel and the sheet, by its key (_stat_entries): its number and where it comes from
## in this battle, then what it is (the glossary).
func stat_tip(u: BattleUnit, key: String) -> String:
	var d := u.data
	match key:
		"fatigue":
			return fatigue_tip(u)
		"armor":
			return armor_tip(u)
		"ap":
			return tr("%d of %d this turn.") % [u.ap if u.active else d.max_ap, d.max_ap] + "\n" + Glossary.tip("ap")
		"melee":
			return CompanyScreen.stat_tip(d, "melee_skill")
		"ranged":
			return CompanyScreen.stat_tip(d, "ranged_skill")
		"initiative":
			return CompanyScreen.stat_tip(d, "initiative")
		"resolve":
			return CompanyScreen.stat_tip(d, "resolve")
		"defense", "ranged_defense":
			var ranged := key == "ranged_defense"
			var stat := "ranged_defense" if ranged else "melee_defense"
			var lines: Array = [d.breakdown_text(stat)]
			var extra := defense_parts(u, ranged)
			if not extra.is_empty():
				lines.append(tr("In this battle: %s.") % ", ".join(extra.map(func(p): return "%+d %s" % [int(p[1]), str(p[0])])))
			lines.append(Glossary.tip(stat))
			return "\n".join(lines)
		"range":
			return tr("Range %s: %s.") % [_stat_values(u)["range"], GameData.item_name(d.gear("right_hand"))] + "\n" + Glossary.tip("range")
		"morale":
			return GameData.morale_name(u.morale, d.is_female()) + "\n" + Glossary.tip("morale")
		"sight":
			return sight_tip(d, light)
	return ""


## Step 34a: the sight's tooltip (the battle's panel and sheet, the company's sheet): the number, where it comes from, what it is.
static func sight_tip(d: Combatant, light := 0) -> String:
	var parts: Array = [Loc.t("%d for everyone") % GameData.SIGHT_BASE]
	for p in d.sight_parts():
		parts.append("%s %+d" % [str(p[0]), int(p[1])])
	if light != 0:  # step 34d
		parts.append(Loc.t("the undead see in the dark") if d.has_trait("undead") else Loc.t("the dark %+d") % light)
	var lines: Array = [Loc.t("Sight %d: %s.") % [GameData.battle_sight(d, light), ", ".join(parts)]]
	var raw: int = GameData.SIGHT_BASE + d.sight_parts().reduce(func(a, p): return a + int(p[1]), 0) + (0 if d.has_trait("undead") else light)
	if raw < GameData.SIGHT_MIN:
		lines.append(Loc.t("Never less than %d.") % GameData.SIGHT_MIN)
	lines.append(Glossary.tip("sight"))
	return "\n".join(lines)


## Step 21d: what this battle adds to a defense beyond the sheet's (_defense_text's parts): the shield's wear, the Shield
## Wall, a Parry, the Sword song, the skills of the moment; as [[source, amount], ...].
func defense_parts(u: BattleUnit, ranged: bool) -> Array:
	var d := u.data
	var parts: Array = []
	var worn := u.shield_now(ranged) - d.shield_defense(ranged)
	if worn != 0:
		parts.append([tr("the shield split"), worn])
	if u.shield_wall and d.has_shield():
		parts.append([tr("Shield Wall"), GameData.SHIELD_WALL_BONUS + d.skill_mod("shield_wall")])
	if u.parrying and (not ranged or d.act_mod("parry", "arrows") > 0):
		parts.append([tr("Parry"), _parry(u)])
	if not ranged and u.song > 0:
		parts.append([GameData.skill_name("sword_song") if GameData.SKILLS.has("sword_song") else tr("Sword song"), u.song])
	for bonus in u.role_defenses(ranged):
		parts.append([GameData.skill_name(str(bonus[0])), int(bonus[1])])
	return parts


## Step 21d: the weapon's tooltip: the item's full numbers, then their own blow with it (skills and wear included).
func weapon_tip(u: BattleUnit) -> String:
	var d := u.data
	var dmg := d.weapon_damage()
	var lines: Array = [GameData.item_details(d.gear("right_hand"))]
	lines.append(tr("Their blow: damage %d-%d, %d AP, from their weapon, skills and wear.") % [dmg.x, dmg.y, d.attack_ap()])
	return "\n".join(lines)


## Step 21d: every mark on a unit, one a line, each saying what it does (the marks over the figures and the panel's line):
## its morale when not steady, the shield (with "shield": its numbers), and what a stance or a blow left (_stance_text).
func marks_tip(u: BattleUnit, shield := false) -> String:
	var lines: Array = []
	var d := u.data
	if shield and d.has_shield():
		lines.append(GameData.item_details(d.gear("left_hand")))
	if u.shield_wall and d.has_shield():
		lines.append(tr("Shield Wall: +%d to both Defenses until their next turn; it costs %d AP.") % [GameData.SHIELD_WALL_BONUS + d.skill_mod("shield_wall"), GameData.SHIELD_WALL_AP])
	if u.morale == 1:
		lines.append(tr("Shaken: %d%% less sure to hit, and %d%% easier to hit. On their turn they may rally, by their Resolve.") % [GameData.MORALE_HIT_PENALTY[1], GameData.MORALE_DEFENSE_PENALTY[1]])
	elif u.morale == 2:
		lines.append(tr("Fleeing: runs for the edge of the field, %d%% easier to hit, and may rally on their turn.") % GameData.MORALE_DEFENSE_PENALTY[2])
	var stance := _stance_text(u)
	if stance != "":
		lines.append_array(stance.split("  ·  "))
	if u.low and not u.low_seen:  # step 36b
		lines.append(tr("Their first blow or shot from here is a surprise: +%d%% to hit, %d%% more damage, no parry, and a hit tests the target's Resolve.") % [GameData.SURPRISE_HIT, roundi(100.0 * GameData.SURPRISE_DAMAGE)])
	if u.rhythm > 0:  # step 35b
		lines.append(tr("Rhythm: %d attacks have missed them in a row: +%d to both Defenses (a Light armor skill, for its share at their Load); an attack that lands ends it.") % [u.rhythm, u.rhythm_defense()])
	return "\n".join(lines)


## Steady, shaken, fleeing.
const MORALE_COLORS := [UIStyle.TEXT, Color(0.96, 0.72, 0.22), UIStyle.BAD]


## Whose side the unit is on, as the sheet says it.
func _side_text(u: BattleUnit) -> String:
	if u.team != GameData.TEAM_PLAYER:
		return tr("Enemy")
	if not u.ally:
		return tr("Your company")
	if u.data.is_object():
		return tr("Cargo, guard it")
	return tr("Ally, must survive") if u.vip else tr("Ally")


## The stats of the side panel and the full sheet, by key (see STAT_ENTRIES), as shown.
func _stat_values(u: BattleUnit) -> Dictionary:
	var d := u.data
	var ap_now := u.ap if u.active else d.max_ap
	var range_text := str(d.max_range())
	if d.min_range() != d.max_range():
		range_text = "%d-%d" % [d.min_range(), d.max_range()]
	return {
		"ap": "%d / %d" % [ap_now, d.max_ap],
		"armor": armor_value(u.data, u.body_now(), u.head_now()),  # step 20a-1: left of whole; step 20b: body and head
		"melee": str(d.melee_skill),
		"defense": _defense_text(u, false),
		"ranged": str(d.ranged_skill),
		"ranged_defense": _defense_text(u, true),
		"initiative": str(d.current_initiative()),
		"range": range_text,
		"sight": str(GameData.battle_sight(d, light)),  # step 34a; 34d: less at night
		"resolve": str(d.current_resolve()),
		"morale": GameData.morale_name(u.morale, d.is_female()),
		"fatigue": "—" if d.never_tires() else "%d / %d" % [u.fatigue, u.max_fatigue],
	}


## Step 19c: the fatigue's tooltip on the sheet: what it is, the numbers and where they come from, what changes them.
func fatigue_tip(u: BattleUnit) -> String:
	var d := u.data
	if d.never_tires():
		return tr("Fatigue: the undead never tire.")
	var lines: Array = [tr("Fatigue %d of %d: the effort spent this battle. Steps and actions add to it; an action that would take it past the most is greyed out, and at the most they are exhausted and can only catch their breath.") % [u.fatigue, u.max_fatigue]]
	lines.append(tr("The most, %d: Endurance %d less %d for the gear's fatigue.") % [u.max_fatigue, d.endurance, d.fatigue_penalty()])
	lines.append(tr("A tile costs %d; %d comes back at the start of each turn, %d more with Catch breath.") % [d.step_fatigue(), d.turn_fatigue_recovery(), d.catch_breath_recovery()])
	if d.fatigue_skill_names() != "":  # step 19d
		lines.append(tr("Their skills change it: %s.") % d.fatigue_skill_names())
	lines.append(tr("Slows them: half of it comes off their Initiative in the next round's order."))
	return "\n".join(lines)


## Step 20c: the injuries' tooltip (the battle's panel and sheet, the company's sheet): what they are, where they come from,
## how they heal.
static func injuries_tip() -> String:
	return Glossary.tip("injury")  # step 21a: the glossary's text



## Step 20d: "Scarred for good: Lost eye (-10 Aim, -5 Ranged Def.)".
static func scars_line(d: Combatant) -> String:
	return Loc.t("Scarred for good: %s") % ", ".join(d.scars.map(func(id): return Combatant.scar_text(id)))


## Step 20d: the lasting injuries' tooltip: what they are and where they come from.
static func scars_tip() -> String:
	return Glossary.tip("scar")  # step 21a: the glossary's text



## Step 20d: the lasting injuries' line, in their own colour, with its tooltip (the battle sheet, the company's, the tavern).
static func scars_label(d: Combatant, font_size := 13) -> Label:
	var l := UIStyle.wrapped_label(scars_line(d), font_size, UIStyle.SCAR)
	l.tooltip_text = scars_tip()
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	return l


## Step 20a-1: the armor's tooltip on the panel and the sheet: what it is, its points and where they come from, what changes them.
func armor_tip(u: BattleUnit) -> String:
	return armor_tip_for(u.data, u.body_now(), u.head_now()) + "\n\n" + load_tip(u.data)  # step 35a: the Load too


## Step 35a: "31, medium": the Load and the band it falls in by the plain edges.
static func load_value(d: Combatant) -> String:
	var names := {"light": Loc.t("light"), "medium": Loc.t("medium"), "heavy": Loc.t("heavy")}
	return Loc.t("%d, %s") % [d.armor_load(), names[d.load_band()]]


## Step 35a: the Load's tooltip (the Company screen, the battle's Armor row): the number and each piece's share, how much
## of each armor branch works for them now and between which Loads, their Room and where it comes from; then the glossary.
static func load_tip(d: Combatant) -> String:
	var parts: Array = []
	for slot in GameData.LOAD_SLOTS:
		var w := int(GameData.item(d.gear(slot)).get("fatigue", 0))
		if w > 0:
			parts.append("%s %d" % [Loc.t(str(GameData.SLOT_NAMES[slot])).to_lower(), w])
	var lines: Array = [Loc.t("Load %d: the weight of their armor (%s).") % [d.armor_load(), ", ".join(parts) if not parts.is_empty() else Loc.t("none")]]
	for band in GameData.LOAD_BANDS:
		var span := d.band_span(band)
		var name := GameData.branch_name(band + "_armor")
		var where := Loc.t("full up to %d") % span.y if band == "light" else (Loc.t("full from %d") % span.x if band == "heavy" 
			else Loc.t("full from %d to %d") % [span.x, span.y])
		lines.append(Loc.t("%s skills: %s for them; now %d%%.") % [name, where, roundi(d.band_strength(band) * 100)])
	lines.append(Loc.t("Endurance %d gives them a Room of %+d: each band widens by 1 for every %d Endurance above 100 (narrows below), at most %d.") \
		% [d.endurance, d.load_room(), GameData.ROOM_STEP, GameData.ROOM_MAX])
	lines.append(Glossary.tip("load"))
	return "\n".join(lines)


## Step 20b: the sheet's armor value: "20 / 28" for the body, with the head beside it when there is a helmet ("20 / 28,
## head 8 / 8").
static func armor_value(d: Combatant, body_now: int, head_now: int) -> String:
	if d.total_armor() <= 0:
		return "0"
	if d.head_armor() <= 0:
		return "%d/%d" % [body_now, d.body_armor()]
	# Step 23b: without the spaces, so the late game's armor ("76/76, head 22/22") fits the battle panel's column.
	return Loc.t("%d/%d, head %d/%d") % [body_now, d.body_armor(), head_now, d.head_armor()]


## The same for anyone, outside a battle too (the company's sheet): the body's "body_now" and the head's "head_now" points.
static func armor_tip_for(d: Combatant, body_now: int, head_now: int) -> String:
	var whole := d.total_armor()
	var head_line := Loc.t("A hit lands on the head %d%% of the time in melee, %d%% for a shot (some actions aim higher): it does %d%% more and meets the helmet alone.") % [GameData.HEAD_HIT_MELEE, GameData.HEAD_HIT_RANGED, roundi((GameData.HEAD_DAMAGE - 1.0) * 100)] if d.has_head() else ""
	if whole <= 0:
		var none := Loc.t("Armor: none. Every blow lands on Health whole.")
		return none + "\n" + head_line if head_line != "" else none
	var lines: Array = [Loc.t("Armor %d of %d: it keeps blows off the flesh while it holds. Its condition (Whole, Scuffed, Worn, Battered, Broken, by the points left) decides how much of a weapon's penetration still reaches Health; the rest wears it down (faster under axes and maces); once it is gone, blows land on Health whole.") % [body_now + head_now, whole]]
	if d.has_head():  # step 20b: two layers
		lines.append(Loc.t("Body %d of %d (body armor, legs, feet and the rest); head %d of %d (the helmet).") % [body_now, d.body_armor(), head_now, d.head_armor()])
	# Step 33b-1: each layer's condition and what it lets through.
	lines.append(Loc.t("Body: %s") % GameData.condition_tip(GameData.armor_condition(body_now, d.body_armor())))
	if d.has_head() and d.head_armor() > 0:
		lines.append(Loc.t("Head: %s") % GameData.condition_tip(GameData.armor_condition(head_now, d.head_armor())))
	if d.has_head():
		lines.append(head_line)
	lines.append(Loc.t("From: %s.") % d.armor_breakdown())
	lines.append(Loc.t("Worn pieces stay worn after the battle, until mended: a little each day on the road and more in camp while the tools last, all at once at a smith in a town or city."))
	return "\n".join(lines)


## Total defense (stat + shield + wall); in parentheses, how much of it comes from the shield.
## Step 17b: what a stance or a blow left on the unit until its next turn ("" if nothing): Parry, Spearwall, a
## hooked shield, AP it will lose.
func _stance_text(u: BattleUnit) -> String:
	var parts: Array = []
	if is_on_own.call(u):  # step 44d
		parts.append(tr("On their own: the AI gives their orders until you take them back (O)."))
	for p in u.on_leash():  # step 43a
		parts.append(tr("%s at their heel (%s). %s") % [p.display_name, Pets.kind_name(p.kit_id).to_lower(), Pets.leash_text(p.kit_id, p)])
	if u.is_animal():
		parts.append(tr("Led by %s") % u.handler.data.display_name)
		if Pets.half_wild(u.data):  # step 43d
			parts.append(tr("Half wild: under %d Health it may go for whoever is nearest (%d%% to hold itself back each turn)") % [ceili(u.data.max_hp * GameData.WILD_BELOW), battle_nerve.call(u)])
	if u.broadside:  # step 43e
		parts.append(tr("Broadside: shots at whoever is next to it are %d%% less sure") % GameData.BROADSIDE_LESS)
	if u.etched != "" and u.data.gear("right_hand") == u.etched:
		parts.append(tr("The blade is eaten: %d%% less damage for the rest of the battle") % roundi(100.0 * (1.0 - GameData.ETCHED_DAMAGE)))
	if u.earthed:  # step 43f
		parts.append(tr("Gone to ground: no shot hits it, and blows by hand are %d%% less sure") % GameData.EARTH_LESS)
	if u.winged:
		parts.append(tr("Wings in the face: gives nobody a free attack until the end of their next turn") + ((", " + tr("and strikes %d%% less surely") % GameData.BEATEN_LESS) if u.beaten else ""))
	if u.between:
		parts.append(tr("One of them on each side: blows by hand at them are %d%% surer") % (GameData.BETWEEN_MORE if u.between_more else GameData.BETWEEN_HIT))
	if u.paced:
		parts.append(tr("Coursers at their side: the first %d tiles of their next turn cost no AP") % GameData.PACE_TILES)
	if u.is_animal() and Pets.led_by_own(u.data, u.handler.data):
		parts.append(tr("Led by its own people: %d%% surer to hit, %d more Resolve") % [GameData.OWN_PEOPLE_HIT, GameData.OWN_PEOPLE_RESOLVE])
	if u.sicced != null:
		parts.append(tr("Pointed at %s: %d%% surer of hitting them") % [u.sicced.data.display_name, GameData.SIC_HIT])
	if u.worried:
		parts.append(tr("A dog at the heels: the next step costs %d AP more") % GameData.WORRY_AP)
	if u.brand:  # step 46b
		parts.append(tr("Carries a brand: can burn a stump, and strikes %d%% less surely") % BattleBridge.BRAND_LESS)
	if u.gathered:
		parts.append(tr("Its fire swallowed down: the next breath goes twice as far, unless it is wounded first"))
	if u.named_until >= battle_round and u.named_until > 0:
		parts.append(tr("All at one: every head is %d%% surer to hit them") % BattleBridge.NAMED_HIT)
	if u.brought_down:  # step 41i
		parts.append(tr("Brought down by an arrow: no Dive and no Snatch up until the end of its next turn"))
	if u.half_drowned:  # step 41j
		parts.append(tr("Half drowned: loses the next turn"))
	if u.startled:  # step 41i
		parts.append(tr("Startled by a din: %d%% less sure to hit, no Bronze rain, no Take wing, until the end of its next turn") % GameData.DIN_LESS)
	if u.clattered:
		parts.append(tr("Heartened by a clatter: %d%% surer to hit, until the end of its next turn") % GameData.CLATTER_HIT)
	if u.bayed:  # step 43b
		parts.append(tr("Bayed at: seen by all, and shots at them are %d%% surer") % (GameData.BAY_HIT_MORE if u.bayed_more else GameData.BAY_HIT))
	if u.kept_by != null:  # step 43c
		parts.append(tr("Held at bay by %s: cannot move, and strikes at it %d%% less surely") % [u.kept_by.data.display_name, GameData.HELD_OFF_LESS])
	if u.swatting:
		parts.append(tr("Eyes up: the first shot at it, or at a friend beside it, is struck out of the air"))
	if u.oiled:  # step 42c
		parts.append(tr("Adder oil on the blade: whoever it wounds is poisoned"))
	if in_smoke.call(u):
		parts.append(tr("In the smoke: seen and shot at only from the next tile, and strikes nobody who walks away"))
	if u.hand_hurt:
		parts.append(tr("Claws in the hand: no shot and no throw until the end of their next turn"))
	if u.stood_off != null:
		parts.append(tr("Stood off: cannot step up to %s, and strikes %d%% less surely") % [u.stood_off.data.display_name, GameData.STAND_OFF_LESS])
	if u.watching != null:
		parts.append(tr("Watches over %s: the first to strike them is bitten") % u.watching.data.display_name)
	if u.kneeling:
		parts.append(tr("On their knees: the next blow lands on the head"))
	if u.parrying:
		parts.append(tr("Parrying (+%d against blows)") % _parry(u))
	if u.answering:  # step 18b
		parts.append(tr("Answering steel: strikes back at a miss"))
	if u.song > 0:
		parts.append(tr("Sword song (+%d against blows)") % u.song)
	if u.asleep and hut_night:  # step 46c
		parts.append(tr("Asleep: no defense at all; the fight does not wake them, something thrown at the hut does, or somebody beside them"))
	elif u.asleep:  # step 36d
		parts.append(tr("Asleep: no defense at all; the first blow wakes the camp"))
	elif u.groggy and hut_night:
		parts.append(tr("Getting up: no defense yet; in the fight from the next round, or at once if somebody beside them shakes them awake"))
	elif u.groggy:
		parts.append(tr("Getting up: no defense yet; acts from the second round, or at once if somebody beside them shakes them awake"))
	if u.unbuckled > 0:
		parts.append(tr("Slept in their armor, half buckled: %d of its points do not count") % u.unbuckled)
	if u.off_guard:  # step 36c
		parts.append(tr("Caught off guard: acts last this round, and has no defense until then"))
	if u.low:  # step 36a
		parts.append(tr("Lying low: seen only from %d tile(s) away (%s)") % [u.low_from, u.low_why])
		if u.low_seen and u.team == GameData.TEAM_PLAYER:
			parts.append(tr("An enemy sees them all the same"))
	if u.heels:  # step 18e
		parts.append(tr("Heels in the mud: nothing moves or slows them"))
	if u.called_by != null and is_instance_valid(u.called_by) and u.called_by.is_alive():
		parts.append(tr("Called out by %s: can strike nobody else") % u.called_by.data.display_name)
	if u.horn_by != null and is_instance_valid(u.horn_by) and u.horn_by.is_alive():
		parts.append(tr("The horn (+%d Resolve)") % GameData.HORN_RESOLVE)
	if u.wall_kept:  # step 18c
		parts.append(tr("The wall stands until they move"))
	if u.board_first:
		parts.append(tr("Board first (+%d%% to hit)") % GameData.BOARD_FIRST_HIT)
	if u.read_hit > 0:
		parts.append(tr("Reads the arm (+%d%% to hit)") % u.read_hit)
	if u.opened:
		parts.append(tr("Guard open: no defense against the next attack"))
	if u.slipping:
		parts.append(tr("Slipping away: no free attacks on them"))  # Knife and smoke, Nobody saw a thing
	if u.ran and u.data.knows("moving_target"):  # step 18f
		parts.append(tr("Moving target (+%d Defense, +%d Ranged Def.)") % [GameData.MOVING_DEFENSE, GameData.MOVING_RANGED_DEFENSE])
	if u.data.hp * 2 < u.data.max_hp and u.data.knows("stubborn"):
		parts.append(tr("Back to the wall (+%d Defense and Ranged Def.)") % GameData.CORNERED_DEFENSE)
	if u.stood > 0 and u.cell == u.stone_cell and u.data.knows("standing_stone"):  # step 18g
		parts.append(tr("Standing stone (+%d to both Defenses)") % (u.stood * GameData.STONE_DEFENSE))
	if u.heated and u.data.knows("used_to_the_heat"):
		parts.append(tr("Used to the heat (+%d damage)") % GameData.HEAT_DAMAGE)
	if u.poison > 0:
		parts.append(tr("Poisoned: %d Health at the start of their next %d turn(s)") % [GameData.POISON_DAMAGE, u.poison])
	if u.fury > 0 and u.data.knows("blood_fury"):  # step 23e-3
		parts.append(tr("Blood fury: +%d damage (%d wound(s), up to %d)") % [u.fury * GameData.FURY_DAMAGE, u.fury, GameData.FURY_MOST])
	if u.stubborn_used:
		parts.append(tr("Too stubborn to fall: spent this battle"))
	if u.bleed_turns > 0:  # step 23e-2: Tearing jaws
		parts.append(tr("Bleeding: %d Health at the start of their next %d turn(s), never the last; Bind the wound stops it") % [u.bleed, u.bleed_turns])
	if u.salted:
		parts.append(tr("Salt in the wound: no healing and no breath back"))
	if u.pruned:
		parts.append(tr("Cut: strikes %d%% less surely") % GameData.PRUNED_LESS)
	if u.scars > 0:
		parts.append(tr("Scar tissue (+%d armor)") % (u.scars * GameData.SCAR_POINTS))
	if u.marked_by != null and is_instance_valid(u.marked_by) and u.marked_by.is_alive():
		parts.append(tr("Marked by %s: their allies hit %d%% more often") % [u.marked_by.data.display_name, GameData.MARKED_HIT])
	if u.brood_marked_until > 0 and u.brood_marked_until >= battle_round:  # step 38b
		parts.append(tr("Marked for the brood: every ant hits them %d%% more often, to the end of round %d") % [GameData.BROOD_MARK, u.brood_marked_until])
	if u.rallied_by != null and is_instance_valid(u.rallied_by) and u.rallied_by.is_alive():
		parts.append(tr("Rallied by the queen: +%d to hit and Resolve") % GameData.RALLY_SCENT)
	if u.alarmed_round > 0 and u.alarmed_round >= battle_round:
		parts.append(tr("Alarmed: +%d Initiative in round %d") % [GameData.ALARM_SCENT, u.alarmed_round])
	if u.held_by != null and is_instance_valid(u.held_by):
		parts.append(tr("In the jaws of %s: cannot move until it is killed, pushed off, dazed or knocked off balance") % u.held_by.data.display_name)
	elif u.netted:  # step 18g-2
		parts.append(tr("In the net: cannot move, %d%% easier to hit") % GameData.NETTED_HIT)
	elif u.rooted:
		parts.append(tr("Staked to the ground: cannot move"))
	if u.blinded:
		parts.append(tr("Dirt in the eyes: strikes %d%% less surely") % GameData.DIRT_LESS)
	if u.cocooned:  # step 38a
		parts.append(tr("In a cocoon: out of the fight, poisoned each turn, until a friend next to them cuts them free"))
	if u.interposing:
		parts.append(tr("Stands guard: takes the first blow meant for a friend next to it, and strikes back"))
	if u.heaped:  # step 38f
		parts.append(tr("A heap of bones: cuts, thrusts and arrows do half, blunt blows double"))
	if u.locked:
		parts.append(tr("Shields locked: +%d Defense beside another, and no shot from the front") % GameData.LOCK_DEFENSE)
	if u.barring:
		parts.append(tr("Bars the way: whoever steps next to it is struck and goes no farther"))
	if u.shield_fouled:
		parts.append(tr("A pilum in the shield: it counts for nothing until wrenched free"))
	if u.cold_grip:
		parts.append(tr("A cold hand on the arm: no breath back until the end of their next turn"))
	if u.frozen:
		parts.append(tr("Frozen with dread: loses the next turn"))
	if u.cold_until >= battle_round and u.cold_until > 0:
		parts.append(tr("Chilled: -%d Initiative, %d%% less to hit, to the end of round %d") % [u.cold_initiative, u.cold_hit, u.cold_until])
	if u.ducked:  # step 38h
		parts.append(tr("Behind another goblin: +%d Defense against arrows and throws") % GameData.HIDDEN_SHOT_DEFENSE)
	if u.hiding:
		parts.append(tr("Behind its lads: the first attack lands on one of them"))
	if u.throned:
		parts.append(tr("Throne of shields: +%d Defense, +%d for the goblins beside it") % [GameData.THRONE_DEFENSE, GameData.THRONE_MATES])
	if u.whipped_turns > 0:
		parts.append(tr("Whipped: %d more AP a turn, %d turn(s) left") % [GameData.CRACK_AP, u.whipped_turns])
	if u.shiny_until >= battle_round and u.shiny_until > 0:
		parts.append(tr("Shiny: every goblin has +%d%% to hit them, to the end of round %d") % [GameData.SHINY_HIT, u.shiny_until])
	if u.head_until >= battle_round and u.head_until > 0:
		parts.append(tr("The king wants their head: every goblin has +%d%% to hit them, to the end of round %d") % [GameData.HEAD_HIT_BONUS, u.head_until])
	if u.frenzied:  # step 38g
		parts.append(tr("Blood frenzy: +%d damage, -%d Defense, %d Health back for each blow that wounds") % [GameData.FRENZY_DAMAGE, GameData.FRENZY_DEFENSE, GameData.FRENZY_HEALTH])
	if u.advancing:
		parts.append(tr("Iron advance: free attacks do half and do not stop it"))
	if u.oath_until >= battle_round and u.oath_until > 0:
		parts.append(tr("Blood oath: +%d damage, to the end of round %d") % [GameData.OATH_DAMAGE, u.oath_until])
	if u.heartened_until >= battle_round and u.heartened_until > 0:
		parts.append(tr("Heartened by the example: +%d Resolve, to the end of round %d") % [GameData.EXAMPLE_RESOLVE, u.heartened_until])
	if u.hunted_until >= battle_round and u.hunted_until > 0:
		parts.append(tr("Hunted: every orc has +%d%% to hit them, to the end of round %d") % [GameData.HUNTED_HIT, u.hunted_until])
	if u.gift_ap > 0:
		parts.append(tr("%d more AP on its next turn") % u.gift_ap)
	if u.deathless_used:
		parts.append(tr("Deathless: spent this battle"))
	if u.at_bay:  # step 38e
		parts.append(tr("At bay: gores whoever steps next to it"))
	if u.bristled:
		parts.append(tr("Bristling: its next blow does %d more damage") % (GameData.WORSE_DAMAGE if u.data.knows("worse_when_hurt") else GameData.BRISTLING_DAMAGE))
	if u.enraged():
		parts.append(tr("Blind rage: %d more AP a turn, never wavers, -%d Defense") % [GameData.RAGE_AP, GameData.RAGE_DEFENSE])
	if u.bone_broken:  # step 38c
		parts.append(tr("A broken bone: %d AP less every turn for the rest of the battle") % GameData.BROKEN_BONE_AP)
	if u.weakness() - (GameData.BROKEN_BONE_AP if u.bone_broken else 0) > 0:
		parts.append(tr("Weakened: %d AP less at the start of their turn") % (u.weakness() - (GameData.BROKEN_BONE_AP if u.bone_broken else 0)))
	if u.playing_dead:
		parts.append(tr("Plays dead: left alone while someone else is near"))
	if u.shield_split:
		parts.append(tr("Shield split: it defends half"))
	if u.spearwall:
		parts.append(tr("Levelled spear"))
	if u.shield_hooked:
		parts.append(tr("Shield hooked aside"))
	if u.ap_penalty > 0:
		parts.append(tr("Reeling: -%d AP next turn") % u.ap_penalty)
	if u.is_exhausted():
		parts.append(tr("Exhausted"))  # step 19c
	return "  ·  ".join(parts)


## Step 18b: what their Parry gives (more with The whole blade).
func _parry(u: BattleUnit) -> int:
	return GameData.PARRY_BONUS + int(u.data.act_mod("parry", "bonus"))


func _defense_text(u: BattleUnit, ranged: bool) -> String:
	var d := u.data
	var wall := GameData.SHIELD_WALL_BONUS + d.skill_mod("shield_wall") if u.shield_wall and d.has_shield() else 0
	if u.parrying and (not ranged or d.act_mod("parry", "arrows") > 0):
		wall += _parry(u)  # a Parry (17b) counts against blows (step 18b: with The whole blade, arrows too)
	if not ranged:
		wall += u.song  # step 18b
	for bonus in u.role_defenses(ranged):
		wall += bonus[1]  # step 18f
	var extra := (0 if u.shield_hooked else u.shield_now(ranged)) + wall
	var total := d.defense(ranged) - d.shield_defense(ranged) + u.shield_now(ranged) + wall
	if extra == 0:
		return str(total)
	return "%d (+%d)" % [total, extra]


func refresh() -> void:
	if _shown_unit != null and is_instance_valid(_shown_unit):
		show_unit(_shown_unit)


## Step 36e: while the player places the company, End turn begins the battle and nothing else can be done.
func set_placing(on: bool) -> void:
	set_player_controls(false, false)
	_btn_end.disabled = not on
	_btn_end.text = tr("Begin  [Space]") if on else tr("End turn  [Space]")
	_btn_end.tooltip_text = tr("Everybody is where you want them: the ambush is sprung.") if on else tr("Key: %s") % tr("Space")
	if on:
		_hint.text = tr("Place your fighters: click one (or Tab), then a blue tile. Space springs the ambush.")
		_round_label.text = tr("Ambush")


func set_player_controls(enabled: bool, can_wait: bool) -> void:
	_btn_end.disabled = not enabled
	_btn_wait.disabled = not (enabled and can_wait)
	_btn_retreat.disabled = not enabled
	_btn_own.disabled = not (enabled or _some_on_own)
	if not enabled:
		_confirm_overlay.visible = false
		_ask_overlay.visible = false
		_bag_overlay.visible = false
		set_abilities([])
	if enabled:
		_hint.text = tr("Your turn! Pick an action below (1, 2...), then click an enemy. Blue: move. Amber border: leaving it gives the enemy a free attack. F1 lists every key.")
	else:
		_hint.text = tr("Please wait... the fighters are acting. Hold Space to hurry them.")


## Step 40d: a friend came, left, or their game no longer agrees.
func net_said(text: String) -> void:
	log_message("[color=#e0b060]%s[/color]" % text)


## Step 40d: the orders come from another PC, or one is on its way there. The captain may still beat a retreat.
func wait_for_player(text: String, can_retreat: bool) -> void:
	_hint.text = text
	_btn_retreat.disabled = not can_retreat
	if can_retreat:
		var alone := UIStyle.button(tr("Play on without them"), 0)
		alone.name = "PlayOnAlone"
		alone.tooltip_text = tr("For a friend who gives no orders: you play their fighters to the end of this battle, and they join the next one.")
		alone.pressed.connect(func(): play_on_requested.emit())
		_ability_box.add_child(alone)


## Step 40d: on a friend's PC the retreat is not theirs to order, nor when the ambush is sprung.
func leave_retreat_to_captain() -> void:
	_btn_retreat.disabled = true
	_btn_retreat.tooltip_text = tr("The retreat is the captain's to order.")


func leave_beginning_to_captain() -> void:
	_btn_end.disabled = true
	_btn_end.tooltip_text = tr("The captain says when the ambush is sprung.")
	_hint.text = tr("Place your fighters: click one (or Tab), then a blue tile. The captain springs the ambush.")


## Action buttons of whoever is acting (step 17a: from the gear). Each item: {"id", "name", "short", "ap", "desc",
## "reason"} (empty "reason" = can be used now), and maybe "picked" (the attack picked: its button stays pressed),
## "note" (why a pickable attack cannot strike from here yet) and "item" (a plain blow: the weapon, whose picture
## it shows). Keys 1, 2... follow the order of the list.
func set_abilities(list: Array) -> void:
	UIStyle.clear_children(_ability_box)
	# The bar keeps the board's width, so the more actions, the smaller their buttons (step 17b: a fighter may have
	# five): up to two show their name and key; from three the key leaves the label (it stays in the tooltip, and
	# still works) and the turn buttons drop theirs too; from four a button with a picture shows only that.
	_compact_turn_buttons(list.size() >= 3)
	var crowded := list.size() >= 8  # step 18d: two weapons, their third actions and more: smaller still
	_ability_box.add_theme_constant_override("separation", 3 if crowded else 8)
	for i in list.size():
		var a: Dictionary = list[i]
		var id: String = a["id"]
		var label: String = tr("%s  [%d]") % [a["short"], i + 1] if list.size() <= 2 else str(a["short"])
		var b := UIStyle.button(label, 0)
		var reason: String = a["reason"]
		b.disabled = reason != ""
		b.tooltip_text = tr("%s (%d AP)\n%s") % [a["name"], a["ap"], a["desc"]]
		if i < 10:  # (the tenth is 0; from there on only the mouse: step 18e)
			b.tooltip_text += "\n" + tr("Key: %d") % ((i + 1) % 10)
		if reason != "":
			b.tooltip_text += "\n" + tr("Not now: %s") % reason
		elif str(a.get("note", "")) != "":
			b.tooltip_text += "\n" + tr("From here: %s") % str(a["note"])
		if a.get("picked", false):
			b.toggle_mode = true
			b.button_pressed = true
			b.tooltip_text += "\n" + (tr("Picked: click a tile. Its key again takes it back.") if Battle.is_area(id) or Battle.kind_of(id) == "step" \
				else tr("Picked: click one of their own side. Its key again takes it back.") if Battle.kind_of(id) == "ally" \
				else tr("Picked: click an enemy. Its key again takes it back."))
		# Its painted icon (step 14a) on the button, and bigger in the tooltip; a plain blow shows its weapon (pixel
		# art, kept sharp).
		var pic := SkillIcons.ability_icon(id)
		var pixel := false
		if pic == null and str(a.get("item", "")) != "":
			pic = PixelArt.item_texture(str(a["item"]))
			pixel = true
		if pic != null:
			b.icon = pic
			b.add_theme_constant_override("icon_max_width", ABILITY_ICON)
			b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if pixel else CanvasItem.TEXTURE_FILTER_LINEAR
			SkillIcons.give_tooltip_icon(b, pic)
			if list.size() >= 4:
				b.text = ""  # the picture alone; the name is in the tooltip
		if crowded:
			# The more there are, the narrower (step 18e), down to a small picture.
			var width := clampi(int(CROWDED_ROOM / float(list.size())) - 3, 22, CROWDED_WIDTH)
			b.custom_minimum_size.x = width
			b.add_theme_constant_override("icon_max_width", mini(ABILITY_ICON, width - 8))
			if pic == null:  # not painted yet: its name, cut to fit (whole in the tooltip)
				b.add_theme_font_size_override("font_size", 11)
				b.clip_text = true
			var margin := 4 if width > 34 else 2
			var boxes := UIStyle._button_boxes()
			for look in boxes:
				var sb: StyleBox = boxes[look]
				sb.content_margin_left = margin
				sb.content_margin_right = margin
				b.add_theme_stylebox_override(look, sb)
		b.pressed.connect(func(): ability_requested.emit(id))
		_ability_box.add_child(b)


## The turn buttons with their keys in the label, or (compact) without them: the keys stay in the tooltips.
func _compact_turn_buttons(compact: bool) -> void:
	_btn_wait.text = tr("Wait") if compact else tr("Wait  [W]")
	_btn_end.text = tr("End turn") if compact else tr("End turn  [Space]")
	_btn_wait.custom_minimum_size.x = 0 if compact else 130
	_btn_end.custom_minimum_size.x = 0 if compact else 210
	_btn_retreat.custom_minimum_size.x = 0 if compact else 90


func set_hint(text: String) -> void:
	_hint.text = text


func is_dialog_open() -> bool:
	return _confirm_overlay.visible or _sheet_overlay.visible or _ask_overlay.visible or _bag_overlay.visible


## A question before an action: "yes" runs "action", "no" (or Esc) does nothing.
func ask(title: String, text: String, yes_text: String, no_text: String, action: Callable) -> void:
	set_tooltip("")
	_ask_title.text = title
	_ask_text.text = text
	_ask_yes.text = yes_text
	_ask_no.text = no_text
	_ask_action = action
	_ask_overlay.visible = true
	_fit_ask_panel()
	_fit_ask_panel.call_deferred()  # again once the text is laid out


func _fit_ask_panel() -> void:
	var panel: PanelContainer = _ask_overlay.get_child(0)
	panel.size = Vector2(520, 0)
	panel.reset_size()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)


func is_ask_open() -> bool:
	return _ask_overlay.visible


func is_sheet_open() -> bool:
	return _sheet_overlay.visible


func open_retreat_dialog() -> void:
	set_tooltip("")
	_confirm_overlay.visible = true


## "anchor": a canvas point to put it by (a unit Tab picked); by default it follows the mouse.
func set_tooltip(text: String, anchor := Vector2(-1, -1)) -> void:
	if _show_named_tip():
		return
	_tooltip_anchor = anchor
	UIStyle.set_tooltip_text(_tooltip_label, text)
	_tooltip.visible = text != ""
	if _tooltip.visible:
		_tooltip.reset_size()
		_place_tooltip()


## Step 21f: --show-tip=NAME (window shots): the tooltip of the visible control of that name, in the HUD's own panel
## under it, as if hovered (Godot draws a real tooltip only for a real mouse). Returns true while it shows.
func _show_named_tip() -> bool:
	if Game.debug_show_tip == "":
		return false
	var c := find_child(Game.debug_show_tip, true, false) as Control
	if c == null or not c.is_visible_in_tree() or c.tooltip_text == "":
		return false
	UIStyle.set_tooltip_text(_tooltip_label, c.tooltip_text)
	_tooltip.visible = true
	_tooltip.reset_size()
	var rect := c.get_global_rect()
	var screen := UIStyle.screen_size()
	var pos := Vector2(rect.position.x + 12.0, rect.end.y + 6.0)
	pos.x = clampf(pos.x, 6.0, screen.x - _tooltip.size.x - 6.0)
	if pos.y + _tooltip.size.y > screen.y - 6.0:
		pos.y = maxf(6.0, rect.position.y - _tooltip.size.y - 6.0)
	_tooltip.global_position = pos
	_tooltip.move_to_front()
	return true


## "good": victory (golden title); otherwise, red title (retreat or defeat).
## "body" above, then a table of each man's deeds ("rows": [name, dealt, kills, taken, xp text, alive]),
## then "after" (the fallen, the allies, the loot).
func show_end(title: String, good: bool, body: String, button_text: String, rows: Array = [], after := "") -> void:
	set_tooltip("")
	set_player_controls(false, false)
	_hint.text = ""
	_end_title.text = title
	_end_title.add_theme_color_override("font_color", Color(0.95, 0.76, 0.3) if good else UIStyle.BAD)
	_end_body.text = body
	_fill_end_table(rows)
	_end_after.text = after
	_end_after.visible = after != ""
	_end_button.text = button_text
	_end_overlay.visible = true
	_fit_end_panel.call_deferred()


## Step 21d: what each column of the end window's table counts.
static func end_column_tips() -> Array:
	return [Loc.t("Who fought for the company; the fallen in grey."),
		Loc.t("The damage their blows did to the enemy."),
		Loc.t("The enemies they struck down."),
		Loc.t("The damage blows did to them."),
		Loc.t("XP won: %d for each point of damage dealt, %d a kill, %d each for a victory (none after a retreat); some traits and skills add to it. ▲: a level up waits on the Company screen.") % [
			GameData.XP_PER_DAMAGE, GameData.XP_PER_KILL, GameData.XP_VICTORY]]


## The deeds table: a header and a row per man (the dead greyed), numbers right-aligned.
func _fill_end_table(rows: Array) -> void:
	UIStyle.clear_children(_end_table)
	_end_table.visible = not rows.is_empty()
	if rows.is_empty():
		return
	var headers := [tr("Fighter"), tr("Damage dealt"), tr("Kills"), tr("Damage taken"), tr("XP")]
	var tips := end_column_tips()  # step 21d
	for i in headers.size():
		var h := UIStyle.label(headers[i], 13, UIStyle.MUTED)
		h.tooltip_text = tips[i]
		h.mouse_filter = Control.MOUSE_FILTER_PASS
		h.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if i == 0 else HORIZONTAL_ALIGNMENT_RIGHT
		h.custom_minimum_size = Vector2(END_NAME_WIDTH if i == 0 else END_NUMBER_WIDTH, 0)
		h.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # "Damage dealt" over two lines keeps the columns narrow
		h.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		_end_table.add_child(h)
	for r in rows:
		var alive: bool = r[5]
		var who := UIStyle.label(str(r[0]), 15, UIStyle.TEXT if alive else UIStyle.MUTED)
		who.custom_minimum_size = Vector2(END_NAME_WIDTH, 0)
		who.clip_text = true
		who.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		who.tooltip_text = str(r[0])
		who.mouse_filter = Control.MOUSE_FILTER_PASS
		_end_table.add_child(who)
		for i in range(1, 5):
			var color := UIStyle.TEXT if alive else UIStyle.MUTED
			if i == 4 and str(r[4]).ends_with("▲"):
				color = UIStyle.GOLD
			var cell := UIStyle.label(str(r[i]), 15, color)
			cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			cell.custom_minimum_size = Vector2(END_NUMBER_WIDTH, 0)
			_end_table.add_child(cell)


## The window grows with the text (big company = long list) and stays centered.
func _fit_end_panel() -> void:
	# A long report (big company, much loot) scrolls instead of running off the screen.
	_end_scroll.custom_minimum_size.y = minf(_end_content.get_combined_minimum_size().y, UIStyle.screen_size().y - 260.0)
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
	_board = board
	_place_call()
	bar_width = board.size.x + 12.0


## Step 40a: "Ana: Walter's turn", in their colour over the top of the board, for a moment. It takes no clicks and holds nothing up.
func call_player(u: BattleUnit) -> void:
	if Game.debug_fast:
		return
	_call_label.text = tr("%s: %s's turn") % [Players.name_of(u.data.player), u.data.display_name]
	_call_label.add_theme_color_override("font_color", Players.color(u.data.player))
	_call_panel.visible = true
	_call_panel.modulate.a = 1.0
	_call_panel.reset_size()
	_place_call()
	_call_left = CALL_TIME + CALL_FADE


func _call_tick(real_delta: float) -> void:
	if _call_left <= 0.0 or Game.screenshot_path != "":  # (it stays for a picture)
		return
	_call_left -= minf(real_delta, CALL_FRAME)
	_call_panel.modulate.a = clampf(_call_left / CALL_FADE, 0.0, 1.0)
	_call_panel.visible = _call_left > 0.0


func _place_call() -> void:
	_call_panel.position = Vector2(_board.get_center().x - _call_panel.size.x / 2.0, _board.position.y + 18.0)


func _build_call() -> void:
	_call_panel = PanelContainer.new()
	_call_panel.name = "PlayerCall"
	_call_panel.visible = false
	_call_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_call_panel.add_theme_stylebox_override("panel", UIStyle.box(Color(0.07, 0.055, 0.04, 0.92), UIStyle.GOLD, 2))
	_call_label = UIStyle.label("", 26)
	_call_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_call_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_call_panel.add_child(_call_label)
	_root.add_child(_call_panel)
	# The text is measured a frame late: keep it centered.
	_call_panel.resized.connect(_place_call)


## Step 39b: the tip stands at the foot of the side panel, over the combat log: the board and the actions stay clear.
func place_tip() -> void:
	var screen := UIStyle.screen_size()
	var wide := SIDE_PANEL_WIDTH - 24.0 - 16.0
	tip.place(Vector2(screen.x - SIDE_PANEL_WIDTH + 8.0, screen.y - 24.0), wide, wide)


## Space: closes the tip shown; false when there is none.
func got_tip() -> bool:
	if tip.id == "":
		return false
	tip.got_it()
	return true


## The width layout() gives the bottom bar (the board's): its buttons must fit in it (a container would grow past it).
var bar_width := 0.0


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
	row.add_child(UIStyle.display(UIStyle.label("Lâminas de Aluguel", 24, UIStyle.GOLD)))
	row.add_child(VSeparator.new())
	_round_label = UIStyle.label(tr("Round %d") % 1, 18)
	row.add_child(_round_label)
	_light_label = UIStyle.label("", 16, Color(0.62, 0.69, 0.88))  # step 34d: set by set_light
	_light_label.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(_light_label)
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
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 10)
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_label.clip_text = true
	_name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_row.add_child(_name_label)
	_player_tag = UIStyle.label("", 14)  # step 40a
	_player_tag.name = "PlayerTag"
	_player_tag.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_player_tag.mouse_filter = Control.MOUSE_FILTER_PASS
	_player_tag.visible = false
	name_row.add_child(_player_tag)
	info.add_child(name_row)
	info.add_child(_class_label)
	info.add_child(_hp_bar)
	info.add_child(_hp_label)

	# Step 23b: Armor on a line of its own, over the grid: the late game's armor ("76/76, head 22/22") beside the
	# Portuguese names pushed the panel off the screen.
	var armor_row := HBoxContainer.new()
	armor_row.add_theme_constant_override("separation", 10)
	col.add_child(armor_row)
	var stats := GridContainer.new()
	stats.columns = 4
	stats.add_theme_constant_override("h_separation", 10)
	stats.add_theme_constant_override("v_separation", 2)
	col.add_child(stats)
	for entry in _stat_entries():
		var name_label := UIStyle.label(entry[1], 14, UIStyle.MUTED)
		var value := UIStyle.label("-", 15)
		value.custom_minimum_size = Vector2(56, 0)
		var holder: Control = armor_row if entry[0] == "armor" else stats
		holder.add_child(name_label)
		holder.add_child(value)
		_stat_labels[entry[0]] = value
		value.name = "Stat_" + str(entry[0])  # step 21f: --show-tip
		_stat_names[entry[0]] = name_label  # step 21d: both explain the stat, set in show_unit for the unit shown
		for l in [name_label, value]:
			l.tooltip_text = Glossary.tip(entry[2])
			l.mouse_filter = Control.MOUSE_FILTER_PASS

	_weapon_label = UIStyle.label("", 15, UIStyle.GOLD)
	_weapon_desc = UIStyle.wrapped_label("", 13)
	col.add_child(_weapon_label)
	col.add_child(_weapon_desc)
	_shield_label = UIStyle.wrapped_label("", 13, Color(0.7, 0.82, 0.95))
	_shield_label.visible = false
	col.add_child(_shield_label)
	_skill_label = UIStyle.wrapped_label("", 13, Color(0.85, 0.78, 0.55))
	_skill_label.visible = false
	col.add_child(_skill_label)
	_injury_label = UIStyle.wrapped_label("", 13, UIStyle.BAD)
	_injury_label.visible = false
	col.add_child(_injury_label)
	col.add_child(HSeparator.new())
	col.add_child(UIStyle.header(tr("Combat log"), 15))
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# Names are links ("unit:<instance id>", Battle._name_bb): hovering one lights up its unit, as the turn order does.
	_log.meta_underlined = false
	_log.meta_hover_started.connect(func(meta): queue_hovered.emit(log_unit(meta)))
	_log.meta_hover_ended.connect(func(_meta): queue_hovered.emit(null))
	col.add_child(_log)


## The stats shown, in pairs per row: [key in _stat_values(), name, its term in the Glossary (step 21a)].
func _stat_entries() -> Array:
	return [
		["armor", tr("Armor"), "armor"],  # step 23b: on its own line, over the grid
		["ap", tr("Action points"), "ap"], ["fatigue", tr("Fatigue"), "fatigue"],
		["melee", tr("Attack"), "melee_skill"], ["defense", tr("Defense"), "melee_defense"],
		["ranged", tr("Aim"), "ranged_skill"], ["ranged_defense", tr("Ranged Def."), "ranged_defense"],
		["initiative", tr("Initiative"), "initiative"], ["resolve", tr("Resolve"), "resolve"],
		["range", tr("Range"), "range"], ["sight", tr("Sight"), "sight"],  # step 34a
		["morale", tr("Morale"), "morale"],
	]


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
	# The hint, and at its right the "?" that lists every key.
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	col.add_child(top)
	_hint = UIStyle.wrapped_label("", 14)
	_hint.custom_minimum_size = Vector2(560, 0)
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_hint)
	_btn_own = UIStyle.small_button("", 0, 14)
	_btn_own.name = "OnTheirOwn"
	_btn_own.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_btn_own.pressed.connect(func(): own_requested.emit())
	top.add_child(_btn_own)
	own_changed(false)
	var keys := UIStyle.small_button("?", 32, 15)
	keys.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	keys.tooltip_text = tr("Every battle key  [F1]")
	keys.pressed.connect(open_keys)
	top.add_child(keys)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	col.add_child(row)
	_ability_box = HBoxContainer.new()
	_ability_box.add_theme_constant_override("separation", 8)
	_ability_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_ability_box)
	_btn_wait = UIStyle.button(tr("Wait  [W]"), 130)
	_btn_wait.tooltip_text = tr("Moves your turn to the end of this round's queue (only before acting).") + "\n" + tr("Key: %s") % "W"
	_btn_wait.pressed.connect(func(): wait_requested.emit())
	row.add_child(_btn_wait)
	_btn_end = UIStyle.button(tr("End turn  [Space]"), 210)
	_btn_end.tooltip_text = tr("Key: %s") % tr("Space")
	_btn_end.pressed.connect(func(): end_turn_requested.emit())
	row.add_child(_btn_end)
	_btn_retreat = UIStyle.button(tr("Retreat"), 90)
	_btn_retreat.tooltip_text = tr("Pull the company out of the fight (asks for confirmation).")
	_btn_retreat.pressed.connect(open_retreat_dialog)
	row.add_child(_btn_retreat)


var _confirm_words := {}


## Step 42f: in the pit nobody retreats: they give up, and the wager with it.
func begin_bout() -> void:
	_btn_retreat.text = tr("Give up")
	_btn_retreat.tooltip_text = tr("End the bout here and lose the wager (asks for confirmation).")
	_confirm_words["title"].text = tr("Give up the bout?")
	_confirm_words["text"].text = tr("The bout is lost, and the wager with it. Nobody strikes after the bell.")
	_confirm_words["yes"].text = tr("Give up")


## Step 46c: whoever leaves the bridge leaves it to the Chudo-Yudo.
func begin_night_at_the_bridge() -> void:
	_confirm_words["title"].text = tr("Leave the bridge?")
	_confirm_words["text"].text = tr("Every enemy next to your men gets a free attack.\nThe Chudo-Yudo crosses, and the night is lost: the village behind you burns.\nTomorrow night it comes again, with as many heads.")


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
	var title := UIStyle.title(tr("Retreat from battle?"), 26)
	_confirm_words["title"] = title
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)
	var survive := int(round(float(GameData.SURVIVE_CHANCE[GameData.Outcome.RETREAT]) * 100.0))
	var text := UIStyle.label(tr("Every enemy next to your men gets a free attack.\nNo loot and no victory XP (damage XP is kept).\nThose who fell have only a %d%% chance of being rescued alive.\nThe warband stays on the map with whoever is left.") % survive, 15)
	_confirm_words["text"] = text
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(text)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	var yes := UIStyle.button(tr("Retreat"), 180)
	_confirm_words["yes"] = yes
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


## The window of ask(): a title, a text and two buttons, filled each time.
func _build_ask_panel() -> void:
	_ask_overlay = ColorRect.new()
	_ask_overlay.color = Color(0, 0, 0, 0.55)
	_ask_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ask_overlay.visible = false
	_root.add_child(_ask_overlay)
	var panel := PanelContainer.new()
	_ask_overlay.add_child(panel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	col.custom_minimum_size = Vector2(480, 0)
	panel.add_child(col)
	_ask_title = UIStyle.title("", 24)
	_ask_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_ask_title)
	_ask_text = UIStyle.wrapped_label("", 15, UIStyle.TEXT)
	_ask_text.custom_minimum_size = Vector2(480, 0)  # (measured before it has a width, it wrapped at every letter)
	_ask_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_ask_text)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	_ask_yes = UIStyle.button("", 200)
	_ask_yes.pressed.connect(func():
		_ask_overlay.visible = false
		var action := _ask_action
		_ask_action = Callable()
		if action.is_valid():
			action.call())
	_ask_no = UIStyle.button("", 200)
	_ask_no.pressed.connect(func(): _ask_overlay.visible = false)
	buttons.add_child(_ask_yes)
	buttons.add_child(_ask_no)
	col.add_child(buttons)


## Step 23h-1: the Bag window's frame, filled by open_bag each time.
func _build_bag_panel() -> void:
	_bag_overlay = ColorRect.new()
	_bag_overlay.name = "BagWindow"
	_bag_overlay.color = Color(0, 0, 0, 0.55)
	_bag_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bag_overlay.visible = false
	_root.add_child(_bag_overlay)
	var panel := PanelContainer.new()
	_bag_overlay.add_child(panel)
	_bag_box = VBoxContainer.new()
	_bag_box.add_theme_constant_override("separation", 10)
	_bag_box.custom_minimum_size = Vector2(560, 0)
	panel.add_child(_bag_box)


## Step 23h-1: the Bag window: each item of the bag ({"id", "lost", "slot", "worn", "reason"}, see Battle.bag_entries),
## with what it replaces; a click on one takes it out for "ap" AP (bag_swap_requested). Esc or Close shuts it.
func open_bag(who: String, entries: Array, ap: int) -> void:
	set_tooltip("")
	UIStyle.clear_children(_bag_box)
	var title := UIStyle.title(tr("%s's bag") % who, 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bag_box.add_child(title)
	var hint := UIStyle.wrapped_label(tr("Take an item out for %d AP: what it replaces goes into the bag in its place. Armor is changed only outside a fight.") % ap, 14, UIStyle.MUTED)
	hint.custom_minimum_size = Vector2(560, 0)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bag_box.add_child(hint)
	for i in entries.size():
		var e: Dictionary = entries[i]
		var id := str(e["id"])
		var row := HBoxContainer.new()
		row.name = "BagItem_%d" % i
		row.add_theme_constant_override("separation", 8)
		row.add_child(CompanyScreen._item_icon(id))
		var worn := str(e["worn"])
		var text := UIStyle.wrapped_label("%s  ·  %s" % [GameData.item_name(id), tr("replaces: %s") % (GameData.item_name(worn) if worn != "" else tr("nothing"))], 14)
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.tooltip_text = GameData.item_details(id) + ("\n" + GameData.worn_text(id, int(e["lost"])) if int(e["lost"]) > 0 else "") \
			+ "\n" + GameData.item_compare(id, worn)
		text.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(text)
		var take := UIStyle.small_button(tr("Take out"), 120)
		take.name = "BagTake_%d" % i
		var reason := str(e["reason"])
		take.disabled = reason != ""
		take.tooltip_text = (tr("Not now: %s") % reason) if reason != "" else tr("Swaps it with what is in the %s slot, for %d AP.") % [GameData.slot_name(str(e["slot"])).to_lower(), ap]
		take.pressed.connect(func():
			_bag_overlay.visible = false
			bag_swap_requested.emit(i))
		row.add_child(take)
		_bag_box.add_child(row)
	var close := UIStyle.button(tr("Close  [Esc]"), 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func(): _bag_overlay.visible = false)
	_bag_box.add_child(close)
	_bag_overlay.visible = true
	_fit_bag_panel()
	_fit_bag_panel.call_deferred()  # again once the text is laid out


## Step 44d: the button's words: to hand fighters over, or, while some are on their own, to take them back.
func own_changed(some: bool) -> void:
	_some_on_own = some
	_btn_own.text = tr("AI: on  [O]") if some else tr("AI  [O]")
	_btn_own.tooltip_text = (tr("Some of the company fight on their own. On your turn: change who. While others act: take them all back.") if some \
		else tr("Let fighters act on their own: the AI gives their orders, for this turn or until you take them back.")) + "\n" + tr("Key: %s") % "O"
	if some:
		_btn_own.disabled = false


## Step 44d: who is handed to the AI: whoever acts ("u"), this turn or until taken back, or all "count" of them. "own": how many are already.
func open_own(u: BattleUnit, count: int, own: int) -> void:
	set_tooltip("")
	UIStyle.clear_children(_bag_box)
	var title := UIStyle.title(tr("On their own"), 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bag_box.add_child(title)
	var text := UIStyle.wrapped_label(tr("The AI gives their orders, as it does the enemy's: it strikes, guards and catches its breath sensibly, but it does not know your plan. The O key takes them back at any time, from their next turn on."), 14, UIStyle.MUTED)
	text.custom_minimum_size = Vector2(560, 0)  # (measured before it has a width, it wrapped at every letter)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bag_box.add_child(text)
	var name := u.data.display_name
	var choices := [["turn", tr("%s, this turn") % name, tr("The rest of this turn; the next is yours again.")],
		["one", tr("%s, until I take them back") % name, tr("Every turn from this one on. The animal they lead does as they do.")]]
	if count > 1:
		choices.append(["all", tr("Everybody (%d)") % count, tr("The whole company, until you take them back.") if not Players.shared() else tr("All your fighters, until you take them back.")])
	if own > 0:
		choices.append(["back", tr("Take back those on their own (%d)") % own, tr("You give all the orders again.")])
	for c in choices:
		var b := UIStyle.button(c[1], 420)
		b.name = "Own_" + c[0]
		b.tooltip_text = c[2]
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.pressed.connect(func():
			_bag_overlay.visible = false
			own_chosen.emit(c[0]))
		_bag_box.add_child(b)
	var close := UIStyle.button(tr("Close  [Esc]"), 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func(): _bag_overlay.visible = false)
	_bag_box.add_child(close)
	_bag_overlay.visible = true
	_fit_bag_panel()
	_fit_bag_panel.call_deferred()  # again once the text is laid out


func _fit_bag_panel() -> void:
	var panel: PanelContainer = _bag_overlay.get_child(0)
	panel.reset_size()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)


func is_bag_open() -> bool:
	return _bag_overlay.visible


## Step 39c: every tip (HelpView), in the sheet's window, from the key list.
func open_help() -> void:
	set_tooltip("")
	UIStyle.clear_children(_sheet_box)
	_sheet_box.add_child(HelpView.new(SHEET_WIDTH, false))
	var hint := UIStyle.label(tr("Click anywhere or press Esc to close."), 13, UIStyle.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sheet_box.add_child(hint)
	_sheet_overlay.visible = true
	_sheet_scroll.scroll_vertical = 0
	_fit_sheet_panel.call_deferred()


## Every battle key (F1 or the "?" button), in the sheet's window.
func open_keys() -> void:
	set_tooltip("")
	UIStyle.clear_children(_sheet_box)
	var title := UIStyle.title(tr("Battle keys"), 22)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sheet_box.add_child(title)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 6)
	var rows := [
		[tr("1, 2..."), tr("Actions, from the gear in hand: an attack is picked first (and stays picked), the rest happen at once. Hover a button: what it does, its cost, its wait")],
		[tr("Left click, blue tile"), tr("Move there")],
		[tr("Left click, enemy"), tr("Use the picked attack; the weapon's own blow walks to the best tile first if it must (asks if the way gives a free attack)")],
		[tr("Hover"), tr("The odds, the cost and the way")],
		[tr("Right click"), tr("Anyone's full sheet")],
		[tr("Mouse wheel, Z"), tr("The whole board, or close up where the mouse is")],
		["C", tr("The view goes to whoever acts (a click on the turn order: to that one)")],
		[tr("Arrows, drag, edge"), tr("Close up: move the view (the arrow keys, dragging with the right or middle button, or the mouse at the window's edge)")],
		[tr("Alt (hold)"), tr("Every enemy's odds and the tiles they can strike next turn")],
		[tr("Tab / Shift+Tab"), tr("Pick the next / previous enemy you can strike this turn")],
		[tr("Enter"), tr("Use the picked attack on the picked enemy")],
		["W", tr("Wait: act at the end of the round")],
		["O", tr("Let whoever acts, or everybody, fight on their own; while others act, take them all back")],
		[tr("Space"), tr("End the turn")],
		[tr("Space (hold)"), tr("While the enemies or allies act: hurry them")],
		["Esc", tr("Close a window; take back the picked attack")],
		["F1", tr("This list")],
	]
	if Game.net.role != Net.Role.OFF:  # step 40f
		rows.insert(rows.size() - 2, ["M", tr("Point at the tile under the mouse: it shows on the other player's screen")])
	for r in rows:
		var key := UIStyle.label(r[0], 15, UIStyle.GOLD)
		key.custom_minimum_size = Vector2(150, 0)
		grid.add_child(key)
		var what := UIStyle.wrapped_label(r[1], 14, UIStyle.TEXT)
		what.custom_minimum_size = Vector2(SHEET_WIDTH - 170.0, 0)
		grid.add_child(what)
	_sheet_box.add_child(grid)
	var help := UIStyle.small_button(tr("Help"), 200)  # step 39c
	help.name = "HelpButton"
	help.tooltip_text = tr("Every tip, to read again.")
	help.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	help.pressed.connect(open_help)
	_sheet_box.add_child(help)
	var hint := UIStyle.label(tr("Click anywhere or press Esc to close."), 13, UIStyle.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sheet_box.add_child(hint)
	_sheet_overlay.visible = true
	_fit_sheet_panel.call_deferred()


## F1: opens the key list, or closes whatever the sheet's window shows.
func toggle_keys() -> void:
	if _sheet_overlay.visible:
		_sheet_overlay.visible = false
	else:
		open_keys()


## The full sheet: built empty here, filled by open_sheet(). A click anywhere, a right click or Esc closes it.
func _build_sheet_panel() -> void:
	_sheet_overlay = ColorRect.new()
	_sheet_overlay.color = Color(0, 0, 0, 0.5)
	_sheet_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sheet_overlay.visible = false
	_sheet_overlay.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			_sheet_overlay.visible = false
			get_viewport().set_input_as_handled())
	_root.add_child(_sheet_overlay)
	_sheet_panel = PanelContainer.new()
	_sheet_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE  # a click on it closes it too
	_sheet_overlay.add_child(_sheet_panel)
	_sheet_scroll = ScrollContainer.new()
	_sheet_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_sheet_panel.add_child(_sheet_scroll)
	_sheet_box = VBoxContainer.new()
	_sheet_box.add_theme_constant_override("separation", 8)
	_sheet_box.custom_minimum_size = Vector2(SHEET_WIDTH, 0)
	_sheet_scroll.add_child(_sheet_box)


const SHEET_WIDTH := 540.0


## Anyone's full sheet (right click on them or their portrait): stats, gear, trait, skills and wounds.
## It only shows: the fight goes on underneath.
func open_sheet(u: BattleUnit) -> void:
	if u == null or not is_instance_valid(u) or u.data == null:
		return
	set_tooltip("")
	_confirm_overlay.visible = false
	UIStyle.clear_children(_sheet_box)
	var d := u.data

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	head.add_child(UIStyle.portrait(u.portrait, Vector2(64, 80)))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	info.add_child(UIStyle.label(d.display_name, 22, UIStyle.GOLD))
	if u.is_company() and Players.shared():
		info.add_child(Players.tag(d))  # step 40a
	info.add_child(UIStyle.wrapped_label(tr("%s  ·  Level %d  ·  %s") % [d.full_title(), d.level, _side_text(u)], 14))
	if d.background_desc() != "":
		info.add_child(UIStyle.wrapped_label(d.background_desc(), 13, UIStyle.MUTED))
	var bar := UIStyle.hp_bar(d.hp, d.max_hp, Vector2(0, 12))
	bar.add_theme_stylebox_override("fill", UIStyle.bar_fill(GameData.hp_color(float(d.hp) / float(d.max_hp))))
	info.add_child(bar)
	var health := UIStyle.label(tr("Health: %d / %d") % [d.hp, d.max_hp], 14)
	health.tooltip_text = tr("Health %d of %d.") % [d.hp, d.max_hp] + "\n" + d.breakdown_text("max_hp") + "\n" + Glossary.tip("max_hp")  # step 21f
	health.mouse_filter = Control.MOUSE_FILTER_PASS
	info.add_child(health)
	head.add_child(info)
	_sheet_box.add_child(head)

	var stats := GridContainer.new()
	stats.columns = 4
	stats.add_theme_constant_override("h_separation", 12)
	stats.add_theme_constant_override("v_separation", 2)
	var values := _stat_values(u)
	var armor_row := HBoxContainer.new()  # step 23b: Armor on its own line, as on the side panel
	armor_row.add_theme_constant_override("separation", 12)
	_sheet_box.add_child(armor_row)
	for entry in _stat_entries():
		var name_label := UIStyle.label(entry[1], 14, UIStyle.MUTED)
		var holder: Control = armor_row if entry[0] == "armor" else stats
		holder.add_child(name_label)
		var value := UIStyle.label(values[entry[0]], 15)
		value.custom_minimum_size = Vector2(70, 0)
		if entry[0] == "morale":
			value.add_theme_color_override("font_color", MORALE_COLORS[u.morale])
		for l in [name_label, value]:  # steps 19c, 20a-1; step 21a: the rest, the glossary's text
			l.tooltip_text = stat_tip(u, entry[0])  # step 21d
			l.mouse_filter = Control.MOUSE_FILTER_PASS
		holder.add_child(value)
	_sheet_box.add_child(stats)

	_sheet_box.add_child(HSeparator.new())
	_sheet_box.add_child(UIStyle.header(tr("Gear"), 16))
	for slot in d.gear_slots():
		var id := d.gear(slot)
		if id == "" and not slot in ["left_hand", "head", "chest"]:
			continue  # empty legs, feet and accessory take no room here (the Company screen shows them)
		_sheet_box.add_child(UIStyle.label("%s: %s" % [GameData.slot_name(slot), GameData.item_name(id) if id != "" else "—"], 14))
		var summary := GameData.item_summary(id)
		if slot == "left_hand" and id == "" and d.is_two_handed():
			summary = tr("the two-handed weapon takes both hands")
		if summary != "":
			_sheet_box.add_child(UIStyle.wrapped_label(summary, 13, UIStyle.MUTED))
	if not d.bag.is_empty():  # step 23h-1
		var bag_line := UIStyle.wrapped_label(tr("Bag: %s") % ", ".join(d.bag_ids().map(func(i): return GameData.item_name(i))), 14)
		bag_line.name = "SheetBag"
		bag_line.tooltip_text = Glossary.tip("bag")
		bag_line.mouse_filter = Control.MOUSE_FILTER_PASS
		_sheet_box.add_child(bag_line)
	if u.shield_wall and d.has_shield():
		_sheet_box.add_child(UIStyle.wrapped_label(tr("Shield Wall (+%d)") % (GameData.SHIELD_WALL_BONUS + d.skill_mod("shield_wall")), 13, Color(0.7, 0.82, 0.95)))
	var state := _stance_text(u)
	if state != "":
		_sheet_box.add_child(UIStyle.wrapped_label(state, 13, Color(0.7, 0.82, 0.95)))

	_sheet_box.add_child(HSeparator.new())
	if not d.traits.is_empty():
		_sheet_box.add_child(UIStyle.trait_row(d, 13, "%s —" % d.race_name()))
		# Each trait spelled out: the sheet is read in the middle of a fight, without hovering.
		for id in d.traits:
			var line := "%s: %s" % [GameData.trait_name(id, d.is_female()), GameData.trait_desc(id)]
			if id == "flight" and not d.can_fly():
				line += " " + tr("(too heavy to fly)")
			_sheet_box.add_child(UIStyle.term_text(line, 12, UIStyle.MUTED))  # step 21f: its terms hoverable
	if d.skills.is_empty():
		_sheet_box.add_child(UIStyle.wrapped_label(tr("No skills yet."), 13, UIStyle.MUTED))
	else:
		_sheet_box.add_child(UIStyle.header(tr("Skills"), 16))
		for id in d.skills:
			var line := "%s — %s" % [GameData.skill_name(id), GameData.skill_desc(id)]
			var part := d.skill_strength(id)
			if part > 0.0 and part < 1.0:  # step 35a: an armor skill partly on, by the Load
				line += " " + tr("(%d%% at their Load)") % roundi(part * 100)
			_sheet_box.add_child(UIStyle.term_text(line, 13, Color(0.85, 0.78, 0.55) if d.skill_active(id) else UIStyle.MUTED))
	if not d.injuries.is_empty():
		var hurt := UIStyle.wrapped_label(tr("Wounded: %s") % ", ".join(d.injuries.map(func(inj): return d.injury_text(inj))), 13, UIStyle.BAD)
		hurt.tooltip_text = injuries_tip()  # step 20c
		hurt.mouse_filter = Control.MOUSE_FILTER_PASS
		_sheet_box.add_child(hurt)
	if not d.scars.is_empty():  # step 20d
		_sheet_box.add_child(scars_label(d))
	var hint := UIStyle.label(tr("Click anywhere or press Esc to close."), 13, UIStyle.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sheet_box.add_child(hint)

	_sheet_overlay.visible = true
	_fit_sheet_panel.call_deferred()


## The sheet grows with its text, up to the screen, and scrolls beyond it; always centered.
func _fit_sheet_panel() -> void:
	_sheet_scroll.custom_minimum_size = Vector2(SHEET_WIDTH, minf(_sheet_box.get_combined_minimum_size().y, UIStyle.screen_size().y - 2.0 * UIStyle.MODAL_MARGIN - 32.0))
	_sheet_panel.size = Vector2.ZERO
	_sheet_panel.reset_size()
	_sheet_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	_sheet_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_sheet_panel.grow_vertical = Control.GROW_DIRECTION_BOTH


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
	# What scrolls: the summary, each man's deeds, and the rest.
	_end_content = VBoxContainer.new()
	_end_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_end_content.add_theme_constant_override("separation", 14)
	_end_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_end_content.add_child(_end_body)
	_end_table = GridContainer.new()
	_end_table.columns = 5
	_end_table.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_end_table.add_theme_constant_override("h_separation", 14)
	_end_table.add_theme_constant_override("v_separation", 3)
	_end_content.add_child(_end_table)
	_end_after = UIStyle.label("", 15)
	_end_after.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_after.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_end_content.add_child(_end_after)
	_end_scroll.add_child(_end_content)
	col.add_child(_end_scroll)
	col.add_child(_end_button)


func _place_tooltip() -> void:
	var mouse := Game.screenshot_mouse if Game.screenshot_mouse.x >= 0.0 else _root.get_local_mouse_position()
	if _tooltip_anchor.x >= 0.0:
		mouse = _tooltip_anchor
	var pos := mouse + Vector2(22, 18)
	var sz := _tooltip.size
	var screen := UIStyle.screen_size()
	pos.x = minf(pos.x, screen.x - sz.x - 6.0)
	pos.y = minf(pos.y, screen.y - sz.y - 6.0)
	_tooltip.position = pos
