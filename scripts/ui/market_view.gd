class_name MarketView
extends VBoxContainer
## A town's market: buy items and sell what is in the stash.
## Lives inside the world map window (see WorldHUD.show_market).

signal closed
signal company_requested

const PANEL_SIZE := Vector2(1000, 600)

var town: Town


func _init(for_town: Town) -> void:
	town = for_town
	add_theme_constant_override("separation", 8)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rebuild()


func _rebuild() -> void:
	UIStyle.clear_children(self)
	var title := UIStyle.title(tr("%s Market") % town.display_name, 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	var sub := UIStyle.label(tr("Gold: %d   ·   The market pays half price for what you sell.") % Game.gold, 14, UIStyle.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.tooltip_text = Glossary.tip("gold") + "\n" + tr("Prices here: what an item is worth, divided by your standing's factor (%.2f); what you sell, half its worth times the factor.") % Game.price_factor(town)  # step 21f
	sub.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(sub)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 16)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(cols)
	cols.add_child(_build_list(tr("For sale"), _sorted_indices(town.market), town.market, true))
	cols.add_child(VSeparator.new())
	cols.add_child(_build_list(tr("Your stash"), _sorted_indices(Game.stash), Game.stash, false))

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 16)
	var company := UIStyle.button(tr("Company (equip)"), 240)
	company.pressed.connect(func(): company_requested.emit())
	buttons.add_child(company)
	var back := UIStyle.button(tr("Back to town  [Esc]"), 240)
	back.pressed.connect(func(): closed.emit())
	buttons.add_child(back)
	add_child(buttons)


## List indices sorted by type (weapons, armor, helmets, leggings, boots, usable items, the rest) and price.
static func _sorted_indices(items: Array) -> Array:
	var order := {"right_hand": 0, "chest": 1, "head": 2, "legs": 3, "feet": 4, "usable": 5}
	var keys: Array = []
	for i in items.size():
		var slot_order: int = order.get(GameData.item_slot(items[i]), 6)
		var price := int(GameData.item(items[i]).get("price", 0))
		keys.append(slot_order * 100000000 + price * 1000 + i)  # type, then price, then position
	keys.sort()
	return keys.map(func(k): return k % 1000)


func _build_list(heading: String, indices: Array, items: Array, buying: bool) -> Control:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 4)
	col.add_child(UIStyle.header(heading, 17))
	if not buying:  # step 23h-1: what the bags hold is not for sale until it is back in the stash
		var in_bags := 0
		for m in Game.company:
			in_bags += m.bag.size()
		if in_bags > 0:
			var bags := UIStyle.wrapped_label(tr("In the company's bags: %d more (put them in the stash on the Company screen to sell them).") % in_bags, 13, UIStyle.MUTED)
			bags.name = "BagsNote"
			bags.tooltip_text = Glossary.tip("bag")
			bags.mouse_filter = Control.MOUSE_FILTER_PASS
			col.add_child(bags)
	if indices.is_empty():
		var empty_text := tr("Nothing for sale. The stock changes every few days.") if buying \
			else tr("Your stash is empty. Items come from battle loot.")
		col.add_child(UIStyle.label(empty_text, 13, UIStyle.MUTED))
		return col
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	for i in indices:
		var id: String = items[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(CompanyScreen._item_icon(id))
		var text := VBoxContainer.new()
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.add_theme_constant_override("separation", 0)
		text.add_child(UIStyle.wrapped_label(GameData.item_name(id), 14, UIStyle.TEXT))
		var lost := 0 if buying else Game.stash_entry_wear(i)  # step 20a-1
		text.add_child(UIStyle.wrapped_label(GameData.item_summary(id) + ("; " + GameData.worn_text(id, lost) if lost > 0 else ""), 13, UIStyle.MUTED))
		# Step 21c: the full numbers and what it changes from what the company wears.
		var tip := GameData.item_details(id) + ("\n" + GameData.worn_text(id, lost) if lost > 0 else "") + "\n" + company_compare(id)
		for l in text.get_children():
			l.tooltip_text = tip
			l.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(text)
		var price := Game.buy_price(town, id) if buying else Game.sell_price(town, id, lost)
		var b := UIStyle.button((tr("Buy  %d") if buying else tr("Sell  %d")) % price, 140)
		b.tooltip_text = price_tip(town, id, buying, lost)  # step 21c
		b.custom_minimum_size.y = 34
		if buying:
			b.disabled = Game.gold < price
			b.pressed.connect(_buy.bind(i))
		elif GameData.is_basic(id):
			b.text = tr("Not wanted")
			b.disabled = true
			b.tooltip_text = tr("Nobody buys worn everyday clothes.")
		else:
			b.pressed.connect(_sell.bind(i))
		row.add_child(b)
		list.add_child(row)
	col.add_child(scroll)
	return col


## Step 21c: what an item changes for those of the company who wear something in its slot, grouped by what they wear:
## "Roy, Vance: Against Spear: most damage +6, range -1." (a few lines at most).
static func company_compare(id: String) -> String:
	var slot := GameData.item_slot(id)
	var by_worn := {}
	for m in Game.company:
		if not m.gear_slots().has(slot):
			continue
		var worn: String = m.gear(slot)
		if not by_worn.has(worn):
			by_worn[worn] = []
		by_worn[worn].append(m.display_name.get_slice(" ", 0))
	var lines: Array = []
	for worn in by_worn:
		if lines.size() >= 4:
			lines.append(Loc.t("...and others."))
			break
		lines.append("%s: %s" % [", ".join(by_worn[worn]), GameData.item_compare(id, str(worn))])
	return "\n".join(lines)


## Step 21c: where a price comes from: the item's worth and the standing's factor here (and its wear, selling).
static func price_tip(town: Town, id: String, buying: bool, lost := 0) -> String:
	var worth := int(GameData.item(id).get("price", 0))
	var f := Game.price_factor(town)
	if buying:
		return Loc.t("Worth %d gold; your standing in %s divides it by %.2f.") % [worth, town.display_name, f]
	var text := Loc.t("The market pays half its worth (%d of %d), times %.2f for your standing in %s.") % [GameData.sell_price(id), worth, f, town.display_name]
	if lost > 0:
		text += " " + Loc.t("Worn: less, by what it has left.")
	return text


func _buy(index: int) -> void:
	Game.buy_item(town, index)
	_rebuild()


func _sell(index: int) -> void:
	Game.sell_item(town, index)
	_rebuild()
