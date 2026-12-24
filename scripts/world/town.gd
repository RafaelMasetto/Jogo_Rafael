class_name Town
extends RefCounted
## A settlement on the world map: a village, town, city or castle.
## Villages, towns and cities have a tavern with recruits and a market; castles have a
## quartermaster instead and belong to a noble house. Every settlement posts contracts on its board.

const KINDS := ["village", "town", "city", "castle"]
const KIND_NAMES := {"village": "Village", "town": "Town", "city": "City", "castle": "Castle"}
## How many recruits the tavern has (castles: none).
const RECRUITS := {"village": Vector2i(1, 2), "town": Vector2i(2, 4), "city": Vector2i(3, 5), "castle": Vector2i(0, 0)}
## How many items the market has.
const MARKET_SIZE := {"village": Vector2i(2, 3), "town": Vector2i(4, 6), "city": Vector2i(6, 9), "castle": Vector2i(4, 6)}
## Step 42b: how many pieces an arms shop lays out (docs/facilities.md), only this many when there is none of what they are made of; new ones after so many days.
const SHOP_SIZE := Vector2i(4, 7)
const SHOP_SIZE_SHORT := 2
const SHOP_DAYS := 5
## How often each grade is laid out, by the settlement's wealth (Facilities.Wealth). The late game's gear only from Hard times on, as ever.
const SHOP_GRADES := [{"quality": 1}, {"quality": 1}, {"quality": 3, "professional": 1}, {"quality": 3, "professional": 3, "masterwork": 2}]
## The common market is Common gear; now and then (one new stock in FIND_CHANCE) a single better piece, far more seldom (one in FIND_FINE of those) a
## Professional one, at FIND_PRICE times what a shop asks.
const FIND_CHANCE := 12
const FIND_FINE := 6
const FIND_PRICE := 1.5
## How many contract offers the board posts (see offer_count).
const CONTRACT_OFFERS := {"village": Vector2i(1, 2), "town": Vector2i(2, 2), "city": Vector2i(3, 3), "castle": Vector2i(2, 2)}

## Index in WorldState.towns (set when the world is generated or loaded).
var id := 0
var display_name := ""
var kind := "town"
var cell := Vector2i.ZERO
## WorldState.Region where it stands.
var region := 0
## Owning noble house (id), or -1 for a free settlement.
var house_id := -1
## Most common race in the settlement besides humans (id from GameData.RACES; see WorldState.assign_town_races()).
var favored_race := ""
var recruits: Array = []
var recruits_day := -100
## The offers on the contract board (see Game._make_offer).
var contract_offers: Array = []
## Items for sale in the market (ids from GameData.WEAPONS / ARMORS).
var market: Array = []
var market_day := -100
## Step 42b: the better piece among the market's, "" for none; and what each arms shop has laid out: its kind (Facilities) -> {"stock": ids, "day"}.
var find := ""
var shops := {}
## Step 42c: the last day the company gave alms here (0: never).
var alms_day := 0
## Step 42f: the fighting pit's bouts (Pit) [{"foe", "animal", "done"}], the day they were laid out, and who of the company went in on which day {name: day}.
var bouts: Array = []
var pit_day := -100
var pit_fought := {}
## Step 42d: the trophy house's orders (Trophies), and since when; what the merchants' hall has for sale (Goods.restock_hall), {id: loads}, and since when.
var orders: Array = []
var orders_day := 0
var hall := {}
var hall_day := -100
## Sacked by a raid (ContractTypes "defense"): no recruits or market until this day.
var sacked_until := -1
## Step 28a: who hands out its contracts (Givers): {"name", "female", "role", "personality"}; rolled when first needed
## (Givers.of), then kept.
var giver: Dictionary = {}
## Step 32a (Trade): what stands around it and makes its wares, [{"id": Attachments.PLACES, "cell": where on the map}];
## its store of each ware, in days of its needs, {ware: days}; and the levels the company saw on its last visit, {ware:
## Trade.Level}, with the day (-1: never).
var attachments: Array = []
var stores: Dictionary = {}
var seen: Dictionary = {}
var seen_day := -1
## Step 42a (Facilities): its wealth (Facilities.Wealth; -1: not drawn yet), the places drawn for it besides the basics of its kind, and those the
## company was told of before it ever came.
var wealth := -1
var facilities: Array = []
var heard: Array = []
## Step 42e (Fortunes): the wealth its land gave it; what has happened to it since it was last weighed, {why: points}, and that day; what is being built,
## [{"id", "opens": the day, "again"}]; and what has shut, the last one last. And what the company saw there last: its places and its wealth (-1: before this step, or
## never: what is there now counts).
var roots := -1
var fortune := {}
var fortune_day := 0
var works: Array = []
var shut: Array = []
var seen_places: Array = []
var seen_wealth := -1
## Step 43a: the animals its kennel sells (Pets), and the day they came.
var kennel: Array = []
var kennel_day := -100
## Step 32d: the last season whose Star-iron blade was sold (Gifts.season_of), -1 for none.
var blade_sold := -1
## Step 32f (Goods): the trade goods for sale, {id: loads}, and the day they were laid out; what the company has sold here lately,
## {id: [loads, the day]}.
var goods: Dictionary = {}
var goods_day := -100
var glut: Dictionary = {}


## Still recovering from a raid that sacked it?
func is_sacked(day: int) -> bool:
	return day < sacked_until


## Step 32a: the company sees its market: the levels it will remember (the map's tooltip).
func remember_wares(day: int) -> void:
	seen = {}
	for ware in Trade.WARES:
		seen[ware] = Trade.level(self, ware)
	seen_day = day


func kind_name() -> String:
	return Loc.t(KIND_NAMES.get(kind, "Town"))


## How many offers the board wants on a given day: villages post 1 or 2 (it changes every few days).
func offer_count(on_day: int) -> int:
	var r: Vector2i = CONTRACT_OFFERS.get(kind, Vector2i(2, 2))
	return r.x + absi(hash([id, on_day / 5])) % (r.y - r.x + 1)


func has_tavern() -> bool:
	return kind != "castle"


## Who hands out contracts here: "Reeve Adela", "Guild master Tobias" (step 28a, Givers).
func giver_title() -> String:
	return Givers.title(Givers.of(self))


## Refreshes the mercenaries available in the tavern. A famous company (see Glory) draws "extra" more,
## who come with "xp" experience (their levels still to choose) and ask a fifth more per level.
func refresh_recruits(rng: RandomNumberGenerator, day: int, extra := 0, xp := 0) -> void:
	recruits.clear()
	var count: Vector2i = RECRUITS.get(kind, RECRUITS["town"])
	var n := rng.randi_range(count.x, count.y)
	if count.y > 0:  # castles have no tavern
		n += extra
	for i in n:
		# The race first: some backgrounds are a race's or a region's own (step 22b).
		var race_id := roll_race(rng)
		var background_id := GameData.roll_background(kind, rng, WorldNames.region_key(region), race_id)
		var r := Combatant.create_recruit(background_id, rng, race_id)
		if xp > 0:
			var levels := r.gain_xp(xp, rng)
			r.hire_price = roundi(r.hire_price * (1.0 + 0.2 * levels))
		recruits.append(r)
	recruits_day = day


## Step 43a: the kennel's animals: as many as the settlement's wealth keeps, of the kinds its region has.
func refresh_kennel(rng: RandomNumberGenerator, day: int) -> void:
	kennel.clear()
	var kinds := Pets.sold_in(WorldNames.region_key(region), favored_race if kind != "castle" else "")
	var total: int = kinds.reduce(func(sum, k): return sum + int(Pets.KINDS[k]["stock"]), 0)
	for i in int(Pets.FOR_SALE[clampi(wealth, 0, Pets.FOR_SALE.size() - 1)]):
		var at := rng.randi_range(1, total)
		for k in kinds:
			at -= int(Pets.KINDS[k]["stock"])
			if at <= 0:
				kennel.append(Pets.make(k, rng, kennel.map(func(p): return p.display_name)))
				break
	kennel_day = day


## Relative chance of each race showing up in the tavern (the town's people weigh more).
func race_weights() -> Dictionary:
	var weights := {}
	for id in GameData.playable_races():
		var w := int(GameData.RACES[id]["frequency"])
		if id == favored_race:
			w *= GameData.FAVORED_RACE_MULT
		weights[id] = w
	return weights


## Rolls a recruit's race.
func roll_race(rng: RandomNumberGenerator) -> String:
	var weights := race_weights()
	var total := 0
	for id in weights:
		total += int(weights[id])
	var roll := rng.randi_range(1, total)
	for id in weights:
		roll -= int(weights[id])
		if roll <= 0:
			return id
	return "human"


## "Humans and dwarves" (or just "Humans" if the town has no people set).
func people_text() -> String:
	if kind == "castle":
		return Loc.t("Soldiers and servants")
	if favored_race == "" or favored_race == "human":
		return Loc.t("Humans")
	return Loc.t("Humans and %s") % Loc.t(str(GameData.race(favored_race)["plural"])).to_lower()


## Step 33a: how often a weapon of each grade is rolled into each kind of market's stock (missing: never). Villages sell
## Common only, and since step 42b towns and cities too: better gear is the arms shops' (SHOP_GRADES), and the castles' quartermasters', who
## favour the dearer. Masterwork is the late game's ("late", below); Named is never sold.
const MARKET_GRADES := {
	"village": {"common": 4},
	"town": {"common": 4},
	"city": {"common": 4},
	"castle": {"common": 2, "quality": 3, "professional": 3},
}
## Step 35c: the only settlements where heavy body armor is sold, at any grade and stage: by their armourers (42b) and quartermasters.
const HEAVY_ARMOR_KINDS := ["city", "castle"]


## Refreshes the market stock. Expensive items show up less often.
## Step 42b: Common gear everywhere, and hardly ever something better ("find"); castle quartermasters keep the good stuff.
## Step 23b: the late game's gear ("late") in castles only, from Hard times on ("stage", WorldState.stage), more often in Dark times.
func refresh_market(rng: RandomNumberGenerator, day: int, stage := 0) -> void:
	var catalog: Array = []
	var weights: Array = []
	var total := 0
	for id in GameData.WEAPONS.keys() + GameData.ARMORS.keys():
		if GameData.is_natural(id) or GameData.is_loot_only(id) or GameData.is_basic(id):
			continue  # beasts' fangs, faction gear and everyone's basic clothes never show up in a market
		if GameData.is_centaur_gear(id):
			continue  # step 45a: laid out apart (lay_barding)
		if GameData.item_ammo(id) != "" or GameData.is_flask(id):
			continue  # step 23h-2: quivers are always on sale, outside the dice (below)
		if GameData.is_heavy_body(id) and (not HEAVY_ARMOR_KINDS.has(kind) or kind != "castle"):
			continue  # step 35c; 42b: the armourer's
		var price := int(GameData.item(id)["price"])
		var w := 4 if price <= 120 else (2 if price <= 300 else 1)
		if GameData.is_late(id):
			if not late_gear_sold(stage):
				continue
			catalog.append(id)
			weights.append(1 if stage < 2 or GameData.is_rare(id) else 2)
			total += weights[-1]
			continue
		if GameData.is_rare(id):
			if kind == "village" or (kind != "castle" and GameData.item_grade(id) != "common"):
				continue  # accessories: towns and up only, and seldom (42b: the better ones in castles)
			catalog.append(id)
			weights.append(1)
			total += 1
			continue
		var grade := GameData.item_grade(id)
		if grade != "":  # step 33a: weapons by their grade (MARKET_GRADES); 33e: armor, shields and accessories too
			var gw := int(MARKET_GRADES.get(kind, MARKET_GRADES["town"]).get(grade, 0))
			if gw > 0:
				catalog.append(id)
				weights.append(gw)
				total += gw
			continue
		match kind:
			"village":
				if price > 120:
					continue
			"city":
				w = 3 if price <= 120 else (3 if price <= 300 else 2)
			"castle":
				if price < 60:
					continue
				w = 2 if price <= 120 else (3 if price <= 300 else 3)
		catalog.append(id)
		weights.append(w)
		total += w
	# Step 32d: more of what is made of a ware there is plenty of, less of what is short, nothing of what there is none of.
	total = 0
	for i in weights.size():
		weights[i] = int(weights[i]) * int(Trade.GEAR_STOCK[Trade.level(self, Trade.item_ware(str(catalog[i])))])
		total += int(weights[i])
	market.clear()
	var size: Vector2i = MARKET_SIZE.get(kind, MARKET_SIZE["town"])
	for i in rng.randi_range(size.x, size.y):
		if total <= 0:
			break
		var roll := rng.randi_range(1, total)
		for j in catalog.size():
			roll -= int(weights[j])
			if roll <= 0:
				market.append(catalog[j])
				break
	find = ""
	if kind != "castle" and rng.randi_range(1, FIND_CHANCE) == 1:  # step 42b
		var grade := "professional" if rng.randi_range(1, FIND_FINE) == 1 else "quality"
		var better := GameData.gear_for_sale().filter(func(id): return GameData.item_grade(id) == grade and not GameData.is_heavy_body(id))
		find = str(better[rng.randi() % better.size()])
		market.append(find)
	# Step 23h-2: every market sells arrows and bolts; cities and castles the great quivers too.
	market.append_array(GameData.BASIC_AMMO.values())
	if kind == "city" or kind == "castle":
		market.append_array(["great_quiver", "great_bolt_case"])
	Gifts.fill_market(self, rng, day, stage)  # step 32d
	market.append_array(lay_barding("", day, stage))  # step 45a
	market_day = day


## Step 45a: what a centaur alone can wear, on top of the rest of a stock, never in the place of a piece for everybody. Its dice are the place's and the day's own.
## "shop": "" for the market, "armourer" or "leatherworker". Where centaurs live, the market has padded trappers, saddlebags and two of the three kinds of shoes, and
## the arms shops a piece or two of their trade by the settlement's wealth; a harness camp at work puts one or two better pieces in the market; in other cities
## and castles there is a piece one time in ELSEWHERE.
const ELSEWHERE := 5


func lay_barding(shop: String, day: int, stage: int) -> Array:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([cell.x, cell.y, day, shop, "barding"])
	var pick := func(from: Array) -> String: return str(from[dice.randi() % from.size()])
	var line: Array = GameData.ARMOR_PATHS["barding"].filter(func(id): return not GameData.is_unique(id) and (not GameData.is_late(id) or (stage >= 1 and (shop != "" or kind == "castle"))))
	var theirs := favored_race == "centaur" and kind != "castle"
	var out: Array = []
	if shop != "":
		if not theirs:
			return out
		var grades: Dictionary = SHOP_GRADES[clampi(wealth, 0, SHOP_GRADES.size() - 1)]
		var pool := line.filter(func(id): return Facilities.trade_of(id) == shop and (GameData.item_grade(id) == "common" or int(grades.get(GameData.item_grade(id), 0)) > 0))
		for _i in dice.randi_range(1, 2):
			if not pool.is_empty():
				out.append(pick.call(pool))
				pool.erase(out[-1])  # no two alike
		return out
	var shoes := ["light_shoes", "spiked_shoes", "war_shoes"]
	if theirs:
		shoes.remove_at(dice.randi() % shoes.size())
		out = ["padded_trapper", "saddlebags"] + shoes
	if Gifts.at(self).has(Gifts.GIFTS["harness_camp"]):
		var better := line.slice(1)
		for _i in dice.randi_range(1, 2):
			out.append(pick.call(better))
			better.erase(out[-1])
	elif not theirs and (kind == "city" or kind == "castle") and dice.randi_range(1, ELSEWHERE) == 1:
		out.append(pick.call(line + shoes))
	return out


## Step 23b: whether this market sells the late game's gear in this stage of the campaign: the quartermasters', since step 42b.
func late_gear_sold(stage: int) -> bool:
	return kind == "castle" and stage >= 1


# ------------------------------------------------------------------ the arms shops (step 42b, Facilities.TRADES)

## What the shop "id" may lay out here: the pieces of its trade, of the grades this settlement's wealth brings.
func shop_catalog(id: String, stage: int) -> Dictionary:
	var out := {}
	var grades: Dictionary = SHOP_GRADES[clampi(wealth, 0, SHOP_GRADES.size() - 1)]
	for piece in GameData.gear_for_sale():
		if Facilities.trade_of(piece) != id or (GameData.is_heavy_body(piece) and not HEAVY_ARMOR_KINDS.has(kind)):
			continue
		var grade := GameData.item_grade(piece)
		if GameData.is_late(piece) and stage < 1:
			continue
		var w := int(grades.get(grade, 0))
		if grade == "common" and Facilities.TRADES[id].get("common", false):
			w = 1  # a trade with few kinds of pieces
		if w > 0:
			out[piece] = w
	return out


func refresh_shop(id: String, rng: RandomNumberGenerator, day: int, stage: int) -> void:
	if id == "alchemist":  # step 42c: a few of each flask, more in a richer place, fewer without herbs
		var flasks: Array = []
		for flask in GameData.flasks():
			var most := 1 + (1 if wealth >= Facilities.Wealth.WELL_OFF else 0) + (1 if Trade.level(self, "herbs") >= Trade.Level.ENOUGH else 0)
			for _i in rng.randi_range(0 if not flasks.is_empty() else 1, most):
				flasks.append(flask)
		shops[id] = {"stock": flasks, "day": day}
		return
	var catalog := shop_catalog(id, stage)
	var stock: Array = []
	var ware := Facilities.trade_ware(id)
	var count := rng.randi_range(SHOP_SIZE.x, SHOP_SIZE.y) if ware == "" or Trade.level(self, ware) != Trade.Level.NONE else SHOP_SIZE_SHORT
	for i in count:
		var total: int = catalog.values().reduce(func(sum, w): return sum + w, 0)
		if total <= 0:
			break
		var at := rng.randi_range(1, total)
		for piece in catalog:
			at -= int(catalog[piece])
			if at <= 0:
				stock.append(piece)
				catalog.erase(piece)  # no two alike
				break
	if id == "bowyer":
		stock.append_array(["great_quiver", "great_bolt_case"])
	if id == "armourer" or id == "leatherworker":
		stock.append_array(lay_barding(id, day, stage))  # step 45a
	shops[id] = {"stock": stock, "day": day}


## Every arms shop here whose stock is old lays out a new one.
func refresh_shops(rng: RandomNumberGenerator, day: int, stage: int) -> void:
	for id in Facilities.TRADES:
		if Facilities.has(self, id) and day - int(shops.get(id, {}).get("day", -100)) >= SHOP_DAYS:
			refresh_shop(id, rng, day, stage)


## What is for sale at a shop, or in the market ("").
func wares_of(shop: String) -> Array:
	if shop == "":
		return market
	return shops[shop]["stock"] if shops.has(shop) else []


static func _shops_from(d) -> Dictionary:
	var out := {}
	if d is Dictionary:
		for id in d:
			if Facilities.TRADES.has(str(id)) and d[id] is Dictionary and d[id].get("stock") is Array:
				out[str(id)] = {"stock": d[id]["stock"].map(func(piece): return str(piece)).filter(func(piece): return GameData.item_slot(piece) != ""),
					"day": int(d[id].get("day", -100))}
	return out


# ------------------------------------------------------------------ save and load

func to_dict() -> Dictionary:
	var people: Array = []
	for r in recruits:
		people.append(r.to_dict())
	return {
		"name": display_name,
		"kind": kind,
		"cell": SaveSystem.cell_to_array(cell),
		"region": region,
		"house_id": house_id,
		"favored_race": favored_race,
		"recruits": people,
		"recruits_day": recruits_day,
		"contract_offers": contract_offers.duplicate(true),
		"sacked_until": sacked_until,
		"market": market.duplicate(),
		"market_day": market_day,
		"find": find,  # step 42b (save version 70)
		"shops": shops.duplicate(true),
		"alms_day": alms_day,  # step 42c (save version 73)
		"bouts": Pit.to_list(bouts),  # step 42f (save version 78)
		"pit_day": pit_day,
		"pit_fought": pit_fought.duplicate(),
		"orders": orders.duplicate(true),  # step 42d (save version 74)
		"orders_day": orders_day,
		"hall": hall.duplicate(),
		"hall_day": hall_day,
		"giver": Givers.of(self).duplicate(),
		"attachments": attachments.map(func(a): return a.merged({"cell": SaveSystem.cell_to_array(a["cell"])}, true)),
		"stores": stores.duplicate(),
		"seen": seen.duplicate(),
		"seen_day": seen_day,
		"wealth": wealth,  # step 42a (save version 68)
		"facilities": facilities.duplicate(),
		"heard": heard.duplicate(),
		"roots": roots,  # step 42e (save version 77)
		"fortune": fortune.duplicate(),
		"fortune_day": fortune_day,
		"works": works.duplicate(true),
		"shut": shut.duplicate(),
		"seen_places": seen_places.duplicate(),
		"seen_wealth": seen_wealth,
		"kennel": Pets.to_list(kennel),  # step 43a (save version 69)
		"kennel_day": kennel_day,
		"blade_sold": blade_sold,
		"goods": goods.duplicate(),
		"goods_day": goods_day,
		"glut": glut.duplicate(true),
	}


static func from_dict(d: Dictionary) -> Town:
	var t := Town.new()
	t.display_name = str(d.get("name", "Town"))
	t.kind = str(d.get("kind", "town"))  # saves before version 7: every settlement was a town
	if not t.kind in KINDS:
		t.kind = "town"
	t.cell = SaveSystem.array_to_cell(d.get("cell"))
	t.region = int(d.get("region", 0))
	t.house_id = int(d.get("house_id", -1))
	# Saves without people (version 4 or earlier): WorldState.from_dict() picks them from the terrain.
	t.favored_race = str(d.get("favored_race", ""))
	if not GameData.RACES.has(t.favored_race):
		t.favored_race = ""
	for r in d.get("recruits", []):
		if r is Dictionary:
			var recruit := Combatant.from_dict(r)
			if recruit != null:
				t.recruits.append(recruit)
	t.recruits_day = int(d.get("recruits_day", -100))
	# Saves before version 12 had one offer at most ("contract_offer").
	var offers: Array = d.get("contract_offers") if d.get("contract_offers") is Array else [d.get("contract_offer")]
	for o in offers:
		var offer := SaveSystem.clean_offer(o)
		if not offer.is_empty():
			t.contract_offers.append(offer)
	for item_id in d.get("market", []):
		if GameData.item_slot(str(item_id)) != "":
			t.market.append(str(item_id))
	t.market_day = int(d.get("market_day", -100))  # old saves: the market opens on the next visit
	t.find = str(d.get("find", ""))
	t.shops = _shops_from(d.get("shops"))
	t.alms_day = int(d.get("alms_day", 0))
	t.bouts = Pit.from_list(d.get("bouts"))  # step 42f
	t.pit_day = int(d.get("pit_day", -100))
	t.pit_fought = Pit.clean_fought(d.get("pit_fought"))
	t.orders = Trophies.clean(d.get("orders"))  # step 42d
	t.orders_day = int(d.get("orders_day", 0))
	t.hall = Goods.clean(d.get("hall"))
	t.hall_day = int(d.get("hall_day", -100))
	t.sacked_until = int(d.get("sacked_until", -1))
	# Step 28a (save version 48): older saves have no giver; Givers.of rolls the one it would have had.
	t.giver = Givers.clean(d.get("giver"))
	# Step 32a (save version 58): older saves have no attachments nor stores; WorldState.from_dict gives them theirs.
	t.attachments = Trade.clean_attachments(d.get("attachments"))
	t.stores = Trade.clean_stores(d.get("stores"))
	if d.get("seen") is Dictionary:
		for ware in Trade.WARES:
			if d["seen"].has(ware):
				t.seen[ware] = clampi(int(d["seen"][ware]), 0, 3)
	t.seen_day = int(d.get("seen_day", -1))
	t.wealth = clampi(int(d.get("wealth", -1)), -1, Facilities.Wealth.RICH)  # step 42a (version 68): older saves', drawn by WorldState.from_dict
	t.facilities = Facilities.clean(d.get("facilities"))
	t.heard = Facilities.clean(d.get("heard"))
	t.roots = clampi(int(d.get("roots", t.wealth)), -1, Facilities.Wealth.RICH)  # step 42e (version 77): older saves begin from the wealth they have
	t.fortune = Fortunes.clean_fortune(d.get("fortune"))
	t.fortune_day = int(d.get("fortune_day", -1))
	t.works = Fortunes.clean_works(d.get("works"), t.facilities)
	t.shut = Facilities.clean(d.get("shut")).filter(func(id): return not t.facilities.has(id))
	t.seen_places = Facilities.clean(d.get("seen_places"))
	t.seen_wealth = clampi(int(d.get("seen_wealth", -1)), -1, Facilities.Wealth.RICH)
	t.kennel = Pets.from_list(d.get("kennel"))
	t.kennel_day = int(d.get("kennel_day", -100))
	t.blade_sold = int(d.get("blade_sold", -1))
	t.goods = Goods.clean(d.get("goods"))  # step 32f (version 62)
	t.goods_day = int(d.get("goods_day", -100))
	if d.get("glut") is Dictionary:
		for id in d["glut"]:
			if Goods.is_known(str(id)) and d["glut"][id] is Array and d["glut"][id].size() == 2:
				t.glut[str(id)] = [float(d["glut"][id][0]), int(d["glut"][id][1])]
	return t
