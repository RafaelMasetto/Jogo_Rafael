class_name MarketView
extends VBoxContainer
## A town's market: buy items and sell what is in the stash. Step 42b: or one of its arms shops ("shop", Facilities.TRADES), which deals only in its trade.
## Lives inside the world map window (see WorldHUD.show_market).

signal closed
signal company_requested

const PANEL_SIZE := Vector2(1000, 600)

var town: Town
var shop := ""


func _init(for_town: Town, for_shop := "") -> void:
	town = for_town
	shop = for_shop
	add_theme_constant_override("separation", 8)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_rebuild()


func _rebuild() -> void:
	UIStyle.clear_children(self)
	var title := UIStyle.title(tr("%s Market") % town.display_name if shop == "" else "%s, %s" % [Facilities.name_of(shop, town), town.display_name], 28)
	title.name = "MarketTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if shop != "":
		title.tooltip_text = Facilities.tip(shop)
		title.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(title)
	var sub := UIStyle.label((tr("Gold: %d   ·   The market pays half price for gear and supplies.") if shop == "" else tr("Gold: %d   ·   Buys flasks at half price, glands and wax at twice their worth.") if shop == "alchemist" else tr("Gold: %d   ·   Buys jewels at half price, and silver, gold and stones for half as much again as a market.") if shop == "goldsmith" else tr("Gold: %d   ·   Buys only what is of its trade, at half price.")) % Game.gold, 14, UIStyle.MUTED)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.tooltip_text = Glossary.tip("gold") + "\n" + tr("Prices here: what an item is worth, divided by your standing's factor (%.2f); what you sell, half its worth times the factor.") % Game.price_factor(town)  # step 21f
	sub.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(sub)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 16)
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(cols)
	var laid := town.wares_of(shop)
	cols.add_child(_build_list(tr("For sale"), _sorted_indices(laid), laid, true))
	cols.add_child(VSeparator.new())
	var ours := _sorted_indices(Game.stash)
	if shop != "":
		ours = ours.filter(func(i): return Facilities.trade_of(str(Game.stash[i])) == shop)
	cols.add_child(_build_list(tr("Your stash"), ours, Game.stash, false))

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
	var order := {"right_hand": 0, "chest": 1, "head": 2, "legs": 3, "feet": 4, "usable": 5, "barding": 7, "hooves": 8}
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
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 4)
	scroll.add_child(list)
	col.add_child(scroll)
	# Step 30a: the supplies first, then the gear.
	if shop == "":
		if not buying:  # step 32f: what the company carries only to sell comes first; for sale, the goods after the supplies
			_add_goods_rows(list, buying)
		_add_supply_rows(list, buying)
		if buying:
			_add_goods_rows(list, buying)
	elif Goods.SHOP_BUYS.has(shop) and not buying:
		_add_goods_rows(list, false)  # step 42c: the glands and the wax; 42d: a goldsmith's silver and gold
	if indices.is_empty():
		if shop != "" and not buying and list.get_child_count() > 0:
			return col  # step 42d: no jewels to sell, but silver there is
		var empty_text := tr("No gear for sale. The stock changes every few days.") if buying else tr("Nothing of this trade in your stash.") if shop != "" \
			else tr("No gear in your stash. Items come from battle loot.")
		list.add_child(UIStyle.label(empty_text, 13, UIStyle.MUTED))
		return col
	if shop == "":
		list.add_child(UIStyle.label(tr("Gear"), 15, UIStyle.GOLD))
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
		var price := Game.buy_price(town, id, shop) if buying else Game.sell_price(town, id, lost)
		var b := UIStyle.button((tr("Buy  %d") if buying else tr("Sell  %d")) % price, 140)
		b.tooltip_text = price_tip(town, id, buying, lost, shop)  # step 21c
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
		UIStyle.deed(b, "buy_item" if buying else "sell_item")
		row.add_child(b)
		list.add_child(row)
	return col


## Step 30a: the supplies in a list: what the market sells (Buy, as many as wanted) or what the company carries (Sell).
func _add_supply_rows(list: VBoxContainer, buying: bool) -> void:
	var head := UIStyle.label(tr("Supplies"), 15, UIStyle.GOLD)
	head.tooltip_text = "\n".join(Supplies.TYPES.map(func(t): return Glossary.tip(t)))
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	list.add_child(head)
	var count := 0
	if buying:
		list.add_child(wares_row(town))  # step 32a
		# Step 30e: the beasts of burden, one of each at most.
		for id in Supplies.BEASTS:
			var cost := Game.beast_price(town, id)
			if cost <= 0 or Game.beasts.has(id) or not (Supplies.BEASTS[id]["sold_in"] as Array).has(town.kind):  # (step 42d: the rest is the stables')
				continue
			var bb := _supply_row(list, id, Supplies.beast_name(id), Supplies.beast_tip(id), tr("Buy  %d") % cost)
			bb.name = "BuyBeast_" + id
			bb.disabled = Game.gold < cost
			bb.tooltip_text = tr("Worth %d gold; here times %.2f; your standing divides it by %.2f.") % [int(Supplies.BEASTS[id]["price"]),
				Trade.price_factor(town, Supplies.ware_of(id)), Game.price_factor(town)] + "\n" + ware_line(town, Supplies.ware_of(id))
			bb.pressed.connect(func():
				_ask("buy_beast", id)
				_rebuild())
			UIStyle.deed(bb, "buy_beast")
		var piece := Game.kit_for_sale(town)  # step 32d: a piece of the company's kit
		if piece != "":
			var kb := _supply_row(list, piece, Gifts.kit_name(piece), Gifts.kit_tip(piece), tr("Buy  %d") % Game.kit_price(town, piece))
			kb.name = "BuyKit_" + piece
			kb.disabled = Game.gold < Game.kit_price(town, piece)
			kb.tooltip_text = tr("Worth %d gold; your standing in %s divides it by %.2f.") % [int(Gifts.KIT[piece]["price"]), town.display_name, Game.price_factor(town)]
			kb.pressed.connect(func():
				_ask("buy_kit", piece)
				_rebuild())
			UIStyle.deed(kb, "buy_kit")
		for id in Supplies.sold_at(town, Game.day()):
			var price := Game.supply_price(town, id)
			var b := _supply_row(list, id, Supplies.kind_name(id), Supplies.kind_tip(id), tr("Buy  %d") % price)
			b.name = "BuySupply_" + str(id)
			b.disabled = Game.gold < price
			b.tooltip_text = supply_price_tip(town, id, true)
			b.pressed.connect(func():
				_ask("buy_supply", id)
				_rebuild())
			UIStyle.deed(b, "buy_supply")
			count += 1
		if count == 0:
			var none := tr("No food for sale: the settlement was sacked.") if town.is_sacked(Game.day()) else tr("No supplies for sale here.")
			list.add_child(UIStyle.label(none, 13, UIStyle.MUTED))
		return
	for id in Game.beasts:
		var sb := _supply_row(list, id, Supplies.beast_name(id), Supplies.beast_tip(id), tr("Sell  %d") % Game.beast_sell_price(town, id))
		sb.name = "SellBeast_" + str(id)
		sb.tooltip_text = tr("The market pays half of what it sells it for.")
		sb.pressed.connect(func():
			_ask("sell_beast", id)
			_rebuild())
		UIStyle.deed(sb, "sell_beast")
	for i in Game.supplies.size():
		var e: Dictionary = Game.supplies[i]
		var id := str(e["kind"])
		var b := _supply_row(list, id, Supplies.entry_text(e, Game.day()), Supplies.kind_tip(id), tr("Sell  %d") % Game.supply_sell_price(town, i))
		b.name = "SellSupply_%d" % i
		b.tooltip_text = supply_price_tip(town, id, false)
		b.pressed.connect(func():
			_ask("sell_supply", id, i)
			_rebuild())
		UIStyle.deed(b, "sell_supply")
		count += 1
	if count == 0 and Game.beasts.is_empty():
		list.add_child(UIStyle.label(tr("The company carries no supplies."), 13, UIStyle.MUTED))


## Step 32f: the trade goods for sale, or the company's goods and valuables to sell.
func _add_goods_rows(list: VBoxContainer, buying: bool) -> void:
	var stock: Dictionary = town.goods if buying else Game.goods
	if shop != "":
		stock = {}
		for id in Game.goods:
			if Goods.shop_buys(shop, str(id)):
				stock[id] = Game.goods[id]
	if stock.is_empty() or town.is_sacked(Game.day()):
		return
	var head := UIStyle.label(tr("Trade goods") if buying else tr("Goods and valuables"), 15, UIStyle.GOLD)
	head.tooltip_text = Glossary.tip("goods")
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	list.add_child(head)
	var f := Game.price_factor(town)
	for id in stock.keys():
		var n := int(stock[id])
		var price := Goods.buy_price(town, id, Game.day(), f) if buying else Goods.sell_price(town, id, Game.day(), f, shop)
		var text := Goods.good_name(id) + (" (%d)" % n if n > 1 or buying else "") + ", " + (Loc.t("weight %s each") if n > 1 else Loc.t("weight %s")) % Supplies.weight_text(float(Goods.info(id)["weight"]))
		var b := _supply_row(list, id, text, Goods.tip(id), (tr("Buy  %d") if buying else tr("Sell  %d")) % price)
		b.name = ("BuyGood_" if buying else "SellGood_") + str(id)
		b.disabled = buying and Game.gold < price
		b.tooltip_text = Goods.price_tip(town, id, buying, Game.day(), f, shop)
		b.pressed.connect(func():
			if buying:
				_ask("buy_good", id)
			else:
				_ask("sell_good", id)
			_rebuild())
		UIStyle.deed(b, "buy_good" if buying else "sell_good")


## One supply's row: its icon, its line (the tooltip: what it is), and its button, returned to be wired.
func _supply_row(list: VBoxContainer, id: String, text: String, tip: String, button_text: String) -> Button:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(Goods.icon(id) if Goods.is_known(id) else Supplies.icon(id))
	var line := UIStyle.wrapped_label(text, 14, UIStyle.TEXT)
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.tooltip_text = tip
	line.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(line)
	var b := UIStyle.button(button_text, 140)
	b.custom_minimum_size.y = 34
	row.add_child(b)
	list.add_child(row)
	return b


## Step 32a: a settlement's eight wares, each with its level in a word and its colour; hover for what it means.
static func wares_row(town: Town) -> Control:
	var row := HFlowContainer.new()
	row.name = "WaresRow"
	row.add_theme_constant_override("h_separation", 12)
	row.add_theme_constant_override("v_separation", 0)
	for ware in Trade.WARES:
		var l := UIStyle.label("%s: %s" % [Trade.ware_name(ware), Trade.level_name(Trade.level(town, ware)).to_lower()], 13,
			Trade.LEVEL_COLORS[Trade.level(town, ware)])
		l.name = "Ware_" + str(ware)
		l.tooltip_text = Trade.ware_tip(town, ware, Game.world, Game.day())
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(l)
	return row


## Step 32a: the ware behind a price: "Grain here: plenty (×0.70)."
static func ware_line(town: Town, ware: String) -> String:
	return Loc.t("%s here: %s (×%.2f).") % [Trade.ware_name(ware), Trade.level_name(Trade.level(town, ware)).to_lower(), Trade.price_factor(town, ware)]


## Step 30a: where a supply's price comes from: its worth, how much of its ware the settlement has (step 32a), a sack, the
## season, and the standing.
static func supply_price_tip(town: Town, id: String, buying: bool) -> String:
	var worth := int(Supplies.kind(id)["price"])
	var place := Supplies.place_factor(town, id, Game.day())
	var text := Loc.t("Worth %d gold; here times %.2f; your standing divides it by %.2f.") % [worth, place, Game.price_factor(town)] if buying \
		else Loc.t("The market pays half of what it sells it for, by the units left.")
	if town.is_sacked(Game.day()):
		text += "\n" + Loc.t("Sacked: everything costs twice as much, and there is no food.")
	else:
		text += "\n" + ware_line(town, Supplies.ware_of(id))
	var word: String = Seasons.FOOD_WORDS[Seasons.season(Game.day())]
	if buying and Supplies.type_of(id) == "food" and word != "":  # steps 31b and 32e
		text += "\n" + Loc.t("%s: %s.") % [Seasons.season_name(Game.day()), Loc.t(word)]
	return text + _gift_line(town, id)


## Step 32d: the gifts that touch a price, on lines of their own.
static func _gift_line(town: Town, id: String) -> String:
	var note := Gifts.price_note(town, id)
	return "\n" + note if note != "" else ""


## Step 32d: the ware a piece of gear is made of, and what it does to its price here ("" for what follows none).
static func gear_line(town: Town, id: String) -> String:
	var ware := Trade.item_ware(id)
	if ware == "":
		return ""
	return "\n" + Loc.t("%s here: %s (×%.2f for gear).") % [Trade.ware_name(ware), Trade.level_name(Trade.level(town, ware)).to_lower(), Trade.gear_factor(town, id)]


## Step 21c: what an item changes for those of the company who wear something in its slot, grouped by what they wear:
## "Roy, Vance: Against Spear: most damage +6, range -1." (a few lines at most).
static func company_compare(id: String) -> String:
	var slot := GameData.item_slot(id)
	var by_worn := {}
	if not Game.company.is_empty() and Game.company.all(func(m): return not GameData.fits_race(id, m.race_id) or (GameData.is_centaur_gear(id) and not m.has_slot(slot))):
		return Loc.t("Nobody in the company can wear it.")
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
		lines.append("%s: %s" % [UIStyle.some_names(by_worn[worn]), GameData.item_compare(id, str(worn))])
	return "\n".join(lines)


## Step 21c: where a price comes from: the item's worth and the standing's factor here (and its wear, selling).
static func price_tip(town: Town, id: String, buying: bool, lost := 0, shop := "") -> String:
	var worth := int(GameData.item(id).get("price", 0))
	var f := Game.price_factor(town)
	if buying:
		var markup := GameData.buy_markup(id)
		if markup > 1.0:  # the owner's price pass: gear is dear to buy, loot is the way to arm a company
			var grade := GameData.item_grade(id)
			var what := Loc.t("%s gear") % GameData.grade_name(grade) if grade != "" else Loc.t("gear")
			var text_buy := Loc.t("Worth %d gold; the market asks %s times that for %s (looting is how a company arms itself cheaply), and your standing in %s divides it by %.2f.") \
				% [worth, String.num(markup, 1), what, town.display_name, f]
			if GameData.priced_by_armor(id):  # step 35c
				text_buy += " " + Loc.t("Armor is worth what it gives: its points (%d), each dearer on a heavier piece, and more if it tires little.") % int(GameData.item(id)["armor"])
			if shop == "" and id == town.find:  # step 42b
				text_buy += "\n" + Loc.t("A rare find for a common market: %s times what a shop would ask.") % String.num(Town.FIND_PRICE, 1)
			return text_buy + gear_line(town, id) + _gift_line(town, id)
		return Loc.t("Worth %d gold; your standing in %s divides it by %.2f.") % [worth, town.display_name, f] + gear_line(town, id) + _gift_line(town, id)
	var text := Loc.t("The market pays half its worth (%d of %d), times %.2f for your standing in %s.") % [GameData.sell_price(id), worth, f, town.display_name]
	if lost > 0:
		text += " " + Loc.t("Worn: less, by what it has left.")
	return text + gear_line(town, id)


## Step 40f: asks for a purchase or a sale here (Requests).
func _ask(kind: String, id: String, index := -1) -> void:
	Requests.ask(kind, {"town": town.id, "id": id, "i": index, "shop": shop})


func _buy(index: int) -> void:
	_ask("buy_item", town.wares_of(shop)[index], index)
	_rebuild()


func _sell(index: int) -> void:
	_ask("sell_item", Game.stash[index], index)
	_rebuild()
