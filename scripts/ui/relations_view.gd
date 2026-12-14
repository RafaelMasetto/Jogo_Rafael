class_name RelationsView
extends VBoxContainer
## The Relations window (H, or the top bar's button): the company's standing (Reputation) with every
## noble house and its settlements, the free settlements, and the latest deeds that changed it.
## Lives inside the world map window (see WorldHUD.show_relations).

signal closed

const PANEL_SIZE := Vector2(940, 0)
const COLUMNS := 3
## How many of the latest deeds it lists.
const DEEDS := 8

const CARD_BG := Color(0.1, 0.078, 0.06)
const CARD_BORDER := Color(0.35, 0.27, 0.19)


func _init() -> void:
	add_theme_constant_override("separation", 10)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rebuild()


func _rebuild() -> void:
	UIStyle.clear_children(self)
	var title := UIStyle.label(tr("Glory and relations"), 28, UIStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.tooltip_text = Glossary.tip("glory") + "\n" + Glossary.tip("standing")  # step 21f
	title.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(title)
	_add_header()
	var intro := UIStyle.wrapped_label(tr("How the noble houses and the settlements see the company. Fulfilled contracts raise it, failed ones lower it; serving a house cools its rivals. Better standing means better pay and prices, and more work."), 14, UIStyle.MUTED)
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(intro)
	for h in Game.world.houses:
		add_child(_house_card(h))
	var free: Array = Game.world.towns.filter(func(t): return Game.world.house_by_id(t.house_id) == null)
	if not free.is_empty():
		var card := _card()
		var col := _column(card)
		col.add_child(UIStyle.label(tr("Free settlements"), 17, UIStyle.GOLD))
		col.add_child(_town_grid(free))
		add_child(card)
	add_child(_deeds())
	var close := UIStyle.button(tr("Close  [Esc]"), 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func(): closed.emit())
	add_child(close)


## The company's Glory: its tier, its points, a bar to the next tier and what the tier brings.
func _add_header() -> void:
	var card := _card()
	var col := _column(card)
	add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	row.add_child(UIStyle.label("★ " + Glory.tier_name(Game.glory), 20, UIStyle.GOLD))
	var points := UIStyle.label(tr("Glory: %d") % Game.glory, 15, UIStyle.TEXT)
	points.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.tooltip_text = Glory.tiers_tip(Game.glory)  # step 21c: every tier and what wins Glory
	card.name = "GloryHeader"  # step 21f: --show-tip
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	points.tooltip_text = card.tooltip_text
	points.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(points)
	var next := Glory.next_threshold(Game.glory)
	var t := Glory.tier(Game.glory)
	if next > 0:
		var start := int(Glory.TIERS[t][0])
		row.add_child(_progress_bar(float(Game.glory - start) / float(next - start)))
		row.add_child(UIStyle.label(tr("%s at %d") % [Loc.t(Glory.TIERS[t + 1][1]), next], 14, UIStyle.MUTED))
	col.add_child(UIStyle.wrapped_label(Glory.tier_text(t).left(1).to_upper() + Glory.tier_text(t).substr(1) + ".", 13, UIStyle.MUTED))


## A bar filled to "share" (0 to 1), in gold.
func _progress_bar(share: float) -> Control:
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(180, 12)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.draw.connect(func():
		var r := Rect2(Vector2.ZERO, bar.size)
		bar.draw_rect(r, Color(0.05, 0.04, 0.03))
		bar.draw_rect(Rect2(1, 2, (r.size.x - 2) * clampf(share, 0.0, 1.0), r.size.y - 4), UIStyle.GOLD)
		bar.draw_rect(r, CARD_BORDER, false, 1.0))
	return bar


## A house: its banner, name and standing, its rivals and allies, and its settlements.
func _house_card(house: NobleHouse) -> Control:
	var card := _card()
	var col := _column(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	var banner := TextureRect.new()
	banner.texture = PixelArt.banner_texture(house.sigil, house.color, house.charge_color)
	banner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	banner.custom_minimum_size = Vector2(22, 28)
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(banner)
	var name := UIStyle.trimmed_label(house.display_name, 18, UIStyle.TEXT)
	name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name.tooltip_text = house.display_name + "\n" + tr("A noble house holds a castle and the settlements of its lands. A contract done for any of them raises your standing with the house, and its rivals think less of you; its castles give work, and their surgeon, only to a company of renown it likes.")  # step 21c
	row.add_child(name)
	var value := Game.house_reputation(house.id)
	row.add_child(_standing_bar(value))
	var standing := UIStyle.label(Reputation.text(value), 16, Reputation.color(value))
	standing.custom_minimum_size.x = 150
	standing.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	standing.tooltip_text = Reputation.levels_tip()  # step 21c
	standing.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(standing)
	var friends: Array = []
	var foes: Array = []
	for other in house.relations:
		var other_house := Game.world.house_by_id(int(other))
		if other_house == null:
			continue
		if int(house.relations[other]) == NobleHouse.RIVAL:
			foes.append(other_house.display_name)
		elif int(house.relations[other]) == NobleHouse.ALLY:
			friends.append(other_house.display_name)
	var ties: Array = []
	if not foes.is_empty():
		ties.append(tr("Rivals: %s") % ", ".join(foes))
	if not friends.is_empty():
		ties.append(tr("Allies: %s") % ", ".join(friends))
	if not ties.is_empty():
		col.add_child(UIStyle.wrapped_label("   ·   ".join(ties), 13, UIStyle.MUTED))
	col.add_child(_town_grid(Game.world.towns.filter(func(t): return t.house_id == house.id)))
	return card


## Settlements in columns: "Ashford (village)  Liked (+12)".
func _town_grid(towns: Array) -> Control:
	var grid := GridContainer.new()
	grid.columns = COLUMNS
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 2)
	for t in towns:
		var town: Town = t
		var cell := HBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_constant_override("separation", 6)
		var name := UIStyle.trimmed_label("%s (%s)" % [town.display_name, town.kind_name().to_lower()], 13, UIStyle.TEXT)
		name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_child(name)
		var value := Game.town_reputation(town)
		var standing := UIStyle.label(Reputation.text(value), 13, Reputation.color(value))
		standing.tooltip_text = tr("%s: contract pay and sales ×%.2f, purchases ÷%.2f.") % [town.display_name, Reputation.factor(value), Reputation.factor(value)] + "\n" + Reputation.levels_tip()  # step 21c
		standing.mouse_filter = Control.MOUSE_FILTER_PASS
		cell.add_child(standing)
		name.tooltip_text = WorldHUD.kind_tip(town)
		grid.add_child(cell)
	return grid


## A bar from -100 to +100, filled from the middle towards the standing, in its level's colour.
func _standing_bar(value: int) -> Control:
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(140, 12)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.draw.connect(func():
		var r := Rect2(Vector2.ZERO, bar.size)
		bar.draw_rect(r, Color(0.05, 0.04, 0.03))
		var mid := r.size.x / 2.0
		var w := mid * absf(value) / float(Reputation.MAX)
		var x := mid if value >= 0 else mid - w
		bar.draw_rect(Rect2(x, 2, w, r.size.y - 4), Reputation.color(value))
		bar.draw_line(Vector2(mid, 0), Vector2(mid, r.size.y), CARD_BORDER, 1.0)
		bar.draw_rect(r, CARD_BORDER, false, 1.0))
	return bar


## The latest deeds: "Day 4 · a contract fulfilled · Ashford +12, House Zlatogor +5".
func _deeds() -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.add_child(UIStyle.label(tr("Latest deeds"), 17, UIStyle.GOLD))
	var events: Array = Game.reputation_events.slice(maxi(0, Game.reputation_events.size() - DEEDS))
	events.reverse()
	if events.is_empty():
		col.add_child(UIStyle.label(tr("Nothing yet: nobody knows the company."), 13, UIStyle.MUTED))
	for e in events:
		var parts: Array = []
		var town_id := int(e.get("town_id", -1))
		if town_id >= 0 and town_id < Game.world.towns.size() and int(e.get("change", 0)) != 0:
			parts.append("%s %+d" % [Game.world.towns[town_id].display_name, int(e["change"])])
		var house := Game.world.house_by_id(int(e.get("house_id", -1)))
		if house != null and int(e.get("house_change", 0)) != 0:
			parts.append("%s %+d" % [house.display_name, int(e["house_change"])])
		var good := int(e.get("change", 0)) + int(e.get("house_change", 0)) >= 0
		col.add_child(UIStyle.trimmed_label("%s  ·  %s  ·  %s" % [tr("Day %d") % int(e.get("day", 1)),
			Reputation.why_text(str(e.get("why", ""))), ", ".join(parts)], 13, UIStyle.GOOD if good else UIStyle.BAD))
	return col


func _card() -> PanelContainer:
	var card := PanelContainer.new()
	var box := UIStyle.box(CARD_BG, CARD_BORDER, 2)
	box.set_content_margin_all(8)
	card.add_theme_stylebox_override("panel", box)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return card


func _column(card: PanelContainer) -> VBoxContainer:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	card.add_child(col)
	return col
