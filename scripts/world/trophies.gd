class_name Trophies
extends RefCounted
## Step 42d (docs/facilities.md, *Money*): the trophy house: it buys whatever beasts leave for half as much again as a market (Goods.SHOP_BUYS), and has
## **orders**: so many of one thing by a day, for ORDER_PAYS times their worth, all of them or nothing. Nobody signs anything: an order nobody fills lapses.

const ORDER_PAYS := 2.0
## New ones every so many days; how many stand at once, by the settlement's wealth; how long each stands.
const ORDER_DAYS := 10
const ORDERS := [1, 1, 2, 2]
const STANDS := Vector2i(25, 40)
## How many of a thing are asked for, by the least strength of a band that leaves it (its "tier"); the rarer ones are asked for less often.
const COUNT := {0: Vector2i(3, 6), 1: Vector2i(2, 4), 3: Vector2i(1, 2), 5: Vector2i(1, 1)}
const OFTEN := {0: 4, 1: 4, 3: 2, 5: 1}


## Everything beasts leave.
static func parts() -> Array:
	return Goods.VALUABLES.keys().filter(func(id): return ContractTypes.BEASTS.has(Goods.VALUABLES[id]["faction"]))


## The orders of a trophy house, brought up to date: those past their day are gone, and new ones come. The dice are the settlement's and the day's own.
static func refresh(t: Town, day: int) -> void:
	t.orders = open(t, day)
	if t.orders_day > 0 and day - t.orders_day < ORDER_DAYS:
		return
	t.orders_day = day
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([t.cell.x, t.cell.y, day / ORDER_DAYS, "orders"])
	while t.orders.size() < int(ORDERS[clampi(t.wealth, 0, ORDERS.size() - 1)]):
		var pool: Array = []
		for id in parts():
			if t.orders.all(func(o): return o["id"] != id):
				for _i in int(OFTEN[int(Goods.VALUABLES[id]["tier"])]):
					pool.append(id)
		var id: String = pool[dice.randi() % pool.size()]
		var n: Vector2i = COUNT[int(Goods.VALUABLES[id]["tier"])]
		t.orders.append({"id": id, "n": dice.randi_range(n.x, n.y), "by": day + dice.randi_range(STANDS.x, STANDS.y)})


## The orders that still stand.
static func open(t: Town, day: int) -> Array:
	return t.orders.filter(func(o): return int(o["by"]) >= day)


static func pay(o: Dictionary) -> int:
	return roundi(int(Goods.info(str(o["id"]))["worth"]) * int(o["n"]) * ORDER_PAYS)


static func can_fill(o: Dictionary) -> bool:
	return int(Game.goods.get(str(o["id"]), 0)) >= int(o["n"])


static func fill(t: Town, index: int) -> bool:
	if not Facilities.has(t, "trophy_house") or t.is_sacked(Game.day()) or index < 0 or index >= t.orders.size():
		return false
	var o: Dictionary = t.orders[index]
	if int(o["by"]) < Game.day() or not can_fill(o):
		return false
	Game.lose_goods(str(o["id"]), int(o["n"]))
	Game.gold += pay(o)
	t.orders.remove_at(index)
	Game.add_log(Loc.t("An order filled in %s: %s, for %d gold.") % [t.display_name, order_text(o), pay(o)])
	return true


## "Venom glands: 3".
static func order_text(o: Dictionary) -> String:
	return "%s: %d" % [Goods.good_name(str(o["id"])), int(o["n"])]


## The map's tooltip, for a place the company has been to ("" for none).
static func map_line(t: Town) -> String:
	if not Facilities.visited(t) or not Facilities.has(t, "trophy_house"):
		return ""
	var said := open(t, Game.day()).map(func(o): return Loc.t("%s (until day %d)") % [order_text(o), int(o["by"])])
	return "" if said.is_empty() else Loc.t("Orders of its trophy house: %s.") % "; ".join(said)


## The orders of a save: whatever is none is left out.
static func clean(list) -> Array:
	var out: Array = []
	if list is Array:
		for o in list:
			if o is Dictionary and Goods.is_valuable(str(o.get("id", ""))) and int(o.get("n", 0)) > 0:
				out.append({"id": str(o["id"]), "n": int(o["n"]), "by": int(o.get("by", 0))})
	return out
