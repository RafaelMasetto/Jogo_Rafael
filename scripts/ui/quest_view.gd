class_name QuestView
extends VBoxContainer
## The contract window: what the company was hired to do, the warband it hunts and where it is,
## who gave the contract and where they are, the reward, the days left and the progress.
## Without a contract it points to the nearest settlement, where work is found.
## Lives inside the world map window (see WorldHUD.show_quest); opens from the top bar's contract
## button or with J. It grows into the contracts journal in the next step (several contracts).

signal closed
## "Show on map": the map camera goes to this map point and marks it; "what" names it in the hint.
signal show_on_map(pos: Vector2, what: String)

const PANEL_SIZE := Vector2(780, 0)
## A step of the progress list: done, the one to do now, or one for later.
enum Step { DONE, NOW, LATER }

const CARD_BG := Color(0.1, 0.078, 0.06)
const CARD_BORDER := Color(0.35, 0.27, 0.19)
const LATER_COLOR := Color(0.43, 0.38, 0.31)


func _init() -> void:
	add_theme_constant_override("separation", 10)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rebuild()


func _rebuild() -> void:
	UIStyle.clear_children(self)
	var title := UIStyle.label(tr("Contract"), 28, UIStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	if Game.contract.is_empty():
		_build_no_contract()
	else:
		_build_contract(Game.contract)
	var close := UIStyle.button(tr("Close  [Esc]"), 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func(): closed.emit())
	add_child(close)


# ------------------------------------------------------------------ a contract

func _build_contract(c: Dictionary) -> void:
	var done: bool = c.get("done", false)
	var giver := Game.contract_town()
	var town_name := str(c.get("town", ""))
	var task := tr("Destroy the warband marked ◆ on the map, then return to %s for the pay.") % town_name
	if done:
		task = tr("The warband is beaten. Return to %s to collect the pay.") % town_name
	var task_label := UIStyle.wrapped_label(task, 15, UIStyle.TEXT)
	task_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(task_label)

	# The terms: reward, time left and when it was taken.
	var terms := HBoxContainer.new()
	terms.add_theme_constant_override("separation", 10)
	add_child(terms)
	terms.add_child(_term(tr("Reward"), tr("%d gold") % int(c.get("reward", 0)), UIStyle.GOLD, ""))
	var days_left := Game.contract_days_left()
	if done:
		terms.add_child(_term(tr("Time left"), tr("Done"), UIStyle.GOOD, tr("the pay waits for you")))
	else:
		var urgent := UIStyle.BAD if days_left <= 1 else (UIStyle.GOLD if days_left <= 2 else UIStyle.TEXT)
		terms.add_child(_term(tr("Time left"), Game.days_left_text(days_left), urgent,
			tr("until the end of day %d") % int(c.get("due_day", Game.day()))))
	terms.add_child(_term(tr("Taken"), tr("Day %d") % int(c.get("accepted_day", Game.day())), UIStyle.TEXT,
		tr("today") if int(c.get("accepted_day", -1)) == Game.day() else ""))

	# The warband and the settlement that pays, side by side.
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 10)
	add_child(cards)
	cards.add_child(_target_card(c))
	cards.add_child(_giver_card(giver, town_name, tr("Given by")))

	add_child(_progress(c, giver))


## A small box: a caption, a big value and an optional note under it.
func _term(caption: String, value: String, color: Color, note: String) -> Control:
	var card := _card()
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 0)
	card.add_child(col)
	col.add_child(UIStyle.trimmed_label(caption, 13, UIStyle.MUTED))
	col.add_child(UIStyle.trimmed_label(value, 20, color))
	if note != "":
		col.add_child(UIStyle.trimmed_label(note, 12, UIStyle.MUTED))
	return card


## The warband: its picture, name, strength, fighters, where it is and a "Show on map" button.
func _target_card(c: Dictionary) -> Control:
	var card := _card()
	var col := _card_column(card, tr("Target"))
	var party := Game.contract_target()
	var faction := str(c.get("faction", party.faction if party != null else "bandits"))
	# The faction's map token, not the chief's figure: the company only knows what the rumours say.
	var picture := WorldArt.token(faction)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	if picture != null:
		var frame := UIStyle.portrait(picture, Vector2(44, 56))
		frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		if party == null:
			frame.modulate = Color(0.55, 0.5, 0.45)  # beaten: faded
		row.add_child(frame)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 1)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	info.add_child(UIStyle.wrapped_label(str(c.get("party_name", "")), 17, UIStyle.TEXT))
	info.add_child(UIStyle.wrapped_label(GameData.faction_name(faction), 13, UIStyle.MUTED))
	if party == null:
		var when := int(c.get("done_day", -1))
		var beaten := tr("Beaten on day %d.") % when if when > 0 else tr("Beaten.")
		info.add_child(UIStyle.wrapped_label(beaten, 14, UIStyle.GOOD))
		_fill(col)
		return card
	# Never the exact strength or how many: only rumours, in words (Game.rough_estimate).
	info.add_child(UIStyle.wrapped_label(tr("By the rumours: %s") % Game.estimate_text(Game.offer_estimate(c)), 13, UIStyle.MUTED))
	col.add_child(UIStyle.wrapped_label(tr("Distance: %s") % Game.direction_text(Game.world.player_pos, party.pos), 13, UIStyle.TEXT))
	var near := Game.nearest_town(party.pos)
	if near != null:
		col.add_child(UIStyle.wrapped_label(tr("Near: %s (%s)") % [near.display_name, near.kind_name().to_lower()], 13, UIStyle.TEXT))
	_fill(col)
	col.add_child(_map_button(party.pos, str(c.get("party_name", ""))))
	return card


## A settlement: its picture, who rules it, how far it is and a "Show on map" button. Titled by who
## gives contracts there ("The elders of ...") when it gave the company's, else by its own name.
## "fallback_name" names it when it no longer exists on the map (it cannot be shown then).
func _giver_card(town: Town, fallback_name: String, heading: String, is_giver := true) -> Control:
	var card := _card()
	var col := _card_column(card, heading)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	if town != null:
		var frame := UIStyle.portrait(WorldMap.settlement_picture(Game.world, town), Vector2(56, 56))
		frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(frame)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 1)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	if town == null:
		info.add_child(UIStyle.wrapped_label(fallback_name, 17, UIStyle.TEXT))
		_fill(col)
		return card
	var title := tr("%s of %s") % [town.giver_title(), town.display_name] if is_giver else town.display_name
	info.add_child(UIStyle.wrapped_label(title, 17, UIStyle.TEXT))
	info.add_child(UIStyle.wrapped_label("%s %s" % [town.kind_name(), WorldState.region_of(town.region)], 13, UIStyle.MUTED))
	var house := Game.world.house_by_id(town.house_id)
	info.add_child(UIStyle.wrapped_label(house.display_name if house != null else tr("free settlement"), 13, UIStyle.MUTED))
	var town_pos := Game.world.cell_center(town.cell)
	col.add_child(UIStyle.wrapped_label(tr("Distance: %s") % Game.direction_text(Game.world.player_pos, town_pos), 13, UIStyle.TEXT))
	_fill(col)
	col.add_child(_map_button(town_pos, town.display_name))
	return card


## The steps: taken, beat the warband (with a word for how many of it the company has already cut
## down; it never learns how many are left), collect the pay.
func _progress(c: Dictionary, giver: Town) -> Control:
	var done: bool = c.get("done", false)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	col.add_child(UIStyle.label(tr("Progress"), 17, UIStyle.GOLD))
	var town_name := giver.display_name if giver != null else str(c.get("town", ""))
	col.add_child(_step(Step.DONE, tr("Contract taken in %s on day %d") % [town_name, int(c.get("accepted_day", Game.day()))], null))
	var fight_detail: Control = null
	var party := Game.contract_target()
	var band_size := int(c.get("army_size", 0))
	if party != null and band_size > 0:
		var fallen := band_size - party.army.size()
		if fallen > 0:
			fight_detail = UIStyle.wrapped_label(tr("Fallen in earlier fights: %s") % GameData.size_word(fallen), 13, UIStyle.MUTED)
	col.add_child(_step(Step.DONE if done else Step.NOW, tr("Beat the warband"), fight_detail))
	col.add_child(_step(Step.NOW if done else Step.LATER, tr("Collect %d gold in %s") % [int(c.get("reward", 0)), town_name], null))
	return col


## One line of the progress list: a diamond (filled once done), the text and an optional detail.
func _step(state: int, text: String, detail: Control) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var color: Color = UIStyle.GOLD if state != Step.LATER else LATER_COLOR
	var mark := Control.new()
	mark.custom_minimum_size = Vector2(16, 20)
	mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.draw.connect(func():
		var m := mark.size / 2.0
		var pts := PackedVector2Array([m + Vector2(0, -7), m + Vector2(7, 0), m + Vector2(0, 7), m + Vector2(-7, 0)])
		if state == Step.DONE:
			mark.draw_colored_polygon(pts, color)
		pts.append(pts[0])
		mark.draw_polyline(pts, color, 2.0, true))
	row.add_child(mark)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 2)
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var text_color: Color = UIStyle.TEXT if state == Step.NOW else (UIStyle.MUTED if state == Step.DONE else LATER_COLOR)
	lines.add_child(UIStyle.wrapped_label(text, 15, text_color))
	if detail != null:
		lines.add_child(detail)
	row.add_child(lines)
	return row


# ------------------------------------------------------------------ no contract

func _build_no_contract() -> void:
	var text := UIStyle.wrapped_label(tr("The company has no contract. Every village, town, city and castle posts work on its contract board: visit one to take a contract."), 15, UIStyle.TEXT)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(text)
	var near := Game.nearest_town(Game.world.player_pos)
	if near != null:
		var card := _giver_card(near, near.display_name, tr("Nearest settlement"), false)
		add_child(card)


# ------------------------------------------------------------------ pieces

func _card() -> PanelContainer:
	var card := PanelContainer.new()
	var box := UIStyle.box(CARD_BG, CARD_BORDER, 2)
	box.set_content_margin_all(8)
	card.add_theme_stylebox_override("panel", box)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return card


func _card_column(card: PanelContainer, heading: String) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	card.add_child(col)
	col.add_child(UIStyle.label(heading, 15, UIStyle.GOLD))
	return col


## Pushes what comes after it to the bottom of the card (so cards side by side line up).
func _fill(col: VBoxContainer) -> void:
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)


func _map_button(pos: Vector2, what: String) -> Button:
	var b := UIStyle.small_button(tr("Show on map"), 170)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.tooltip_text = tr("Closes this window and moves the map there (C: back to the company).")
	b.pressed.connect(func(): show_on_map.emit(pos, what))
	return b
