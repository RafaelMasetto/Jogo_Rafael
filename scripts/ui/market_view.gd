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
	var title := UIStyle.label(tr("%s Market") % town.display_name, 28, UIStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	var sub := UIStyle.label(tr("Gold: %d   ·   The market pays half price for what you sell.") % Game.gold, 14, UIStyle.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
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


## List indices sorted by type (weapons, armor, helmets, leggings, boots, the rest) and price.
static func _sorted_indices(items: Array) -> Array:
	var order := {"right_hand": 0, "chest": 1, "head": 2, "legs": 3, "feet": 4}
	var keys: Array = []
	for i in items.size():
		var slot_order: int = order.get(GameData.item_slot(items[i]), 5)
		var price := int(GameData.item(items[i]).get("price", 0))
		keys.append(slot_order * 100000000 + price * 1000 + i)  # type, then price, then position
	keys.sort()
	return keys.map(func(k): return k % 1000)


func _build_list(heading: String, indices: Array, items: Array, buying: bool) -> Control:
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 4)
	col.add_child(UIStyle.label(heading, 17, UIStyle.GOLD))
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
		row.add_child(text)
		var price := Game.buy_price(town, id) if buying else Game.sell_price(town, id, lost)
		var b := UIStyle.button((tr("Buy  %d") if buying else tr("Sell  %d")) % price, 140)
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


func _buy(index: int) -> void:
	Game.buy_item(town, index)
	_rebuild()


func _sell(index: int) -> void:
	Game.sell_item(town, index)
	_rebuild()
