class_name Trade
extends RefCounted
## Step 32a (docs/trade.md): what settlements make, use and lack. Every settlement has **attachments** (Attachments)
## chosen from the land around it, each making one of eight **wares**; a **store** of each ware, in days of its needs, which
## shows as one of four **levels** (None, Short, Enough, Plenty), and the level sets the price and what is on sale (Supplies).
## The towns' merchants carry what one place has plenty of to where it is short, on carts that cross the map
## (WorldState.carts, TradeCart; step 32b), where warbands rob them and the company can save them.
##
## Nothing here is rolled with the campaign's dice: the same map always gets the same attachments.

const WARES := ["grain", "meat", "fish", "herbs", "cloth", "hides", "timber", "iron"]
const WARE_NAMES := {"grain": "Grain", "meat": "Meat", "fish": "Fish", "herbs": "Herbs", "cloth": "Cloth", "hides": "Hides",
	"timber": "Timber", "iron": "Iron"}
## What a ware goes into (step 32d: the gear too, item_ware).
const WARE_USES := {
	"grain": "bread, sacks of grain and hardtack",
	"meat": "salt pork and the pack mule",
	"fish": "dried fish",
	"herbs": "herbs and salves and the surgeon's chest",
	"cloth": "bandages, tunics, gambesons and hoods",
	"hides": "leather armor, gloves, leggings and boots",
	"timber": "carts, bows, crossbows, arrows, shields, spears and polearms",
	"iron": "tools, blades, axes and maces, mail, plate and helmets",
}

enum Level { NONE, SHORT, ENOUGH, PLENTY }
const LEVEL_NAMES := ["None", "Short", "Enough", "Plenty"]
const LEVEL_COLORS := [Color(0.88, 0.42, 0.34), Color(0.9, 0.68, 0.36), Color(0.78, 0.74, 0.66), Color(0.58, 0.8, 0.5)]
## The days of its needs in store from which a settlement has a ware at each level, and the most it holds.
const LEVEL_DAYS := [0.0, 1.5, 5.0, 12.0]
const MOST_DAYS := 20.0
## What the level does to a price.
const PRICE := [1.8, 1.35, 1.0, 0.7]

## Step 32d, the gear, gently (the owner's answer): what a level does to its price, and how often it turns up in a market
## (against 2 for Enough).
const GEAR_PRICE := [1.25, 1.15, 1.0, 0.9]
const GEAR_STOCK := [0, 1, 2, 4]

## How many attachments a settlement has, what it uses of each ware a day, and the carts its merchants send out.
const PLACES := {"village": 1, "town": 2, "city": 3, "castle": 1}
const USES := {"village": 1.0, "town": 2.0, "city": 4.0, "castle": 1.5}
const CARTS := {"village": 0, "town": 1, "city": 2, "castle": 0}
## The wares each kind of settlement can make.
const NOT_MADE_IN := {"castle": ["fish", "herbs", "cloth", "hides"], "city": ["meat", "timber"]}

## What an attachment makes a day; the share of its needs a settlement covers by itself, whatever it is.
const MADE := 8.0
const BY_ITSELF := 0.6
## Step 32e, the seasons (spring, summer, autumn, winter), in place of step 31b's price for all food alike: how much of MADE an
## attachment makes of its ware; how much of its needs of food a settlement covers by itself (its own gardens, coops and
## snares: more than it eats in autumn, little in winter); and what a winter's day takes from a store of food nobody fills. A
## fishery on snow-bound water makes nothing in winter.
const SEASON_MADE := {
	"grain": [0.1, 1.0, 2.2, 0.0], "meat": [0.4, 1.0, 1.8, 0.15], "fish": [0.6, 1.0, 1.2, 0.2], "herbs": [1.0, 1.4, 0.8, 0.1],
	"cloth": [1.4, 1.0, 0.9, 0.8], "hides": [0.9, 0.9, 1.2, 1.1], "timber": [0.9, 0.8, 1.0, 1.4], "iron": [1.0, 1.0, 1.0, 0.8],
}
const FOOD_WARES := ["grain", "meat", "fish"]
const FOOD_BY_ITSELF := [0.3, 0.6, 1.3, 0.1]
const WINTER_TAKES := 0.06
## Under this many days of store the people make do with less and the store slowly comes back, by this much a day: so a
## ware nobody brings settles at Short, and None is always somebody's doing (a sack, for now).
const MAKE_DO_DAYS := 5.0
const RECOVER_DAYS := 3.0
const RECOVER := 0.2

## The carts: tiles of open ground a day; how far they go, one way, in days; what they carry, of how many wares, each way;
## how many days of store must part two places for a trip; the days of rest between trips, by season (the roads are bad in
## winter); their guards, by the settlement they belong to.
const CART_SPEED := 10.0
const CART_REACH := 3.0
const CART_LOAD := 40.0
const CART_WARES := 3
const CART_GAP := 6.0
const CART_REST := [1, 0, 0, 3]
const CART_GUARDS := {"town": 2, "city": 3}
## Warbands (step 32b): who robs carts, from how many tiles they see one, how near the walls it is safe, how long the robbery
## takes, in days (the company's chance to come), and how long a band leaves the carts alone after one.
const ROBBERS := ["bandits", "orcs", "goblins"]
const CART_SIGHT := 6.0
const CART_REACHED := 0.6
const SAFE_NEAR := 1.5
const ATTACK_DAYS := 0.5
const SATED_DAYS := 4.0
## How often the robbers win when nobody comes, by the band's strength (Weak to Legendary).
const ROB_CHANCE := [0.4, 0.65, 0.9, 1.0, 1.0, 1.0]
## A cart lost for good (the company let its merchant fall) is built again in so many days.
const LOST_DAYS := 10
## What the company gets for a cart it saves: gold, and more by the band's strength; the standing with the cart's own
## settlement and with the one it trades with.
const RESCUE_GOLD := 40
const RESCUE_GOLD_PER_TIER := 25
const RESCUE_STANDING := 4
const RESCUE_STANDING_OTHER := 2
## A band's robbed wares, as supplies for the company that beats it: the kind, for each full share of a cart (CART_LOAD / 3).
## Hides and timber are of no use on the road: they come as goods to sell (step 32f, booty_goods).
const BOOTY := {"grain": "grain", "meat": "salt_pork", "fish": "dried_fish", "herbs": "herbs", "cloth": "bandages", "iron": "tool_roll"}
## Trouble at the attachments (step 32c): from which day; how many at once, one for so many settlements; the chance a day, in a
## hundred, that a band of robbers near one goes for it, and from how many tiles; how long it takes to burn one, how long it
## makes nothing, how long a band holds one if nobody comes; from what strength a band holds rather than burns (half the
## time); what is left in the settlement's store at once, in days; the standing for freeing or saving one unasked.
const TROUBLE_FROM := 8
const TROUBLE_PER_TOWNS := 9.0
const TROUBLE_CHANCE := 14
const TROUBLE_REACH := 9.0
const BURN_DAYS := 0.5
const BURNT_DAYS := 10
const HOLD_DAYS := 20.0
const HOLD_TIER := 1
const BURNT_LEAVES := 1.0
const HELD_LEAVES := 3.0
const SAVED_STANDING := 3
## How long news of it is worth telling, in days, and how many tiles a day it travels.
const NEWS_DAYS := 15
const NEWS_SPEED := 15.0
## "Bring us grain" (step 32c): the units a village asks for, by ware (hides and timber are no supplies yet), and how many
## times as much by the kind of settlement; what it pays, by its level there, as a multiple of what the goods are worth, and
## on top; the chance in a hundred, for each OFFER_DAYS, that a ware only Short is asked for.
const BRING_UNITS := {"grain": 30, "meat": 20, "fish": 20, "herbs": 15, "cloth": 20, "iron": 20}
const BRING_TIMES := {"village": 1.0, "castle": 1.0, "town": 1.5, "city": 2.0}
const BRING_PAY := [2.5, 2.0]
const BRING_BONUS := [90, 60]
const BRING_SHORT_CHANCE := 6
## The days a new world's trade runs before the campaign begins, so its markets look lived in.
const RUN_IN_DAYS := 30

## How far around a settlement its land is looked at, and how far its attachments stand from it, in tiles.
const RADIUS := 4
const SITE_NEAR := 2
const SITE_NEAR_CITY := 3  # (a city's walls reach further, step 41g)


static func ware_name(ware: String) -> String:
	return Loc.t(str(WARE_NAMES.get(ware, ware)))


static func level_name(level: int) -> String:
	return Loc.t(LEVEL_NAMES[clampi(level, 0, 3)])


static func level_for(days_in_store: float) -> int:
	var out := 0
	for i in LEVEL_DAYS.size():
		if days_in_store >= float(LEVEL_DAYS[i]):
			out = i
	return out


# ------------------------------------------------------------------ attachments from the land

## Step 41d: the attachments that work a swamp.
const BOG_PLACES := ["bog_cutters", "bog_iron_diggers", "eel_weirs"]


## What lies within RADIUS tiles of a cell: each terrain, the water, the cold and the dry, as shares of those tiles.
static func land_around(w: WorldState, cell: Vector2i) -> Dictionary:
	var out := {"grass": 0.0, "forest": 0.0, "hills": 0.0, "mountain": 0.0, "water": 0.0, "bog": 0.0, "cold": 0.0, "dry": 0.0}
	var n := 0.0
	for dy in range(-RADIUS, RADIUS + 1):
		for dx in range(-RADIUS, RADIUS + 1):
			var c := cell + Vector2i(dx, dy)
			if dx * dx + dy * dy > RADIUS * RADIUS or not w.in_bounds(c):
				continue
			n += 1.0
			out[_land_of(w, c)] += 1.0
			match w.climate_at(c):
				WorldState.Climate.SNOW:
					out["cold"] += 1.0
				WorldState.Climate.DESERT:
					out["dry"] += 1.0
	for k in out:
		out[k] /= maxf(1.0, n)
	return out


static func _land_of(w: WorldState, c: Vector2i) -> String:
	if w.river.has(c):
		return "water"
	match w.terrain_at(c):
		WorldState.Terrain.FOREST:
			return "forest"
		WorldState.Terrain.HILLS:
			return "hills"
		WorldState.Terrain.MOUNTAIN:
			return "mountain"
		WorldState.Terrain.WATER:
			return "water"
		WorldState.Terrain.SWAMP:
			return "bog"  # step 41d
	return "grass"


## How well a land suits the making of a ware (0: it cannot be made there).
static func suits(ware: String, l: Dictionary) -> float:
	var mild: float = maxf(0.0, 1.0 - float(l["cold"]) - float(l["dry"]))
	var open: float = float(l["grass"]) + float(l["hills"])
	match ware:
		"grain":
			return float(l["grass"]) * (0.25 + 0.75 * mild) if l["grass"] > 0.2 else 0.0
		"meat":
			return (float(l["grass"]) * 0.7 + float(l["hills"]) * 0.8) * (0.6 + 0.4 * mild)
		"fish":
			return minf(0.8, float(l["water"]) * 4.0 + float(l["bog"]) * 1.5) if l["water"] + l["bog"] > 0.03 else 0.0
		"herbs":
			return (float(l["forest"]) * 0.8 + float(l["grass"]) * 0.45 + float(l["bog"]) * 1.4) * mild
		"cloth":
			return 0.5 * open
		"hides":
			return 0.35 * open + 0.6 * float(l["forest"])
		"timber":
			return minf(1.0, float(l["forest"]) * 1.6) if l["forest"] > 0.12 else 0.0
		"iron":
			return float(l["hills"]) + float(l["mountain"]) * 1.8 + float(l["bog"]) * 0.8 if l["hills"] + l["mountain"] + l["bog"] > 0.08 else 0.0
	return 0.0


static func can_make(kind: String, ware: String) -> bool:
	return not (NOT_MADE_IN.get(kind, []) as Array).has(ware)


## Gives every settlement its attachments and its first stores. First each ware goes to the settlement that suits it best
## (as WorldState.assign_town_races does with the peoples), so that none is missing where the land allows it; then each
## settlement fills its places with what suits it, a ware already common in the world weighing less. The variety is the
## one used least so far (Attachments.varieties: the people's own first), so a world hardly repeats itself.
static func assign(w: WorldState) -> void:
	var score := {}  # town id -> {ware: how well}
	var wares := {}  # town id -> its wares
	var count := {}
	for ware in WARES:
		count[ware] = 0
	for t in w.towns:
		var l := land_around(w, t.cell)
		wares[t.id] = []
		score[t.id] = {}
		for ware in WARES:
			score[t.id][ware] = suits(ware, l) if can_make(t.kind, ware) else 0.0
	for ware in WARES:
		var best: Town = null
		for t in w.towns:
			if wares[t.id].size() < int(PLACES.get(t.kind, 1)) and score[t.id][ware] > 0.0 \
					and (best == null or score[t.id][ware] > score[best.id][ware]):
				best = t
		if best != null:
			wares[best.id].append(ware)
			count[ware] += 1
	for place in 3:
		for t in w.towns:
			if place >= int(PLACES.get(t.kind, 1)) or wares[t.id].size() > place:
				continue
			var pick := ""
			var pick_score := 0.0
			for ware in WARES:
				if wares[t.id].has(ware):
					continue
				var v: float = score[t.id][ware] / (1.0 + 0.4 * int(count[ware]))
				if v > pick_score:
					pick_score = v
					pick = ware
			if pick != "":
				wares[t.id].append(pick)
				count[pick] += 1
	var used := {}
	var taken := {}
	for t in w.towns:
		taken[t.cell] = true
	for l in w.lairs:
		taken[l.cell] = true
	for t in w.towns:
		t.attachments = []
		var boggy := float(land_around(w, t.cell)["bog"]) > 0.0
		for ware in wares[t.id]:
			var race: String = "" if t.kind == "castle" else t.favored_race
			var pick := ""
			for id in Attachments.varieties(ware, race, WorldNames.region_key(t.region)):
				if boggy and BOG_PLACES.has(id):  # step 41d: where there is a swamp, the people of the swamp work it
					pick = id
					break
				if pick == "" or int(used.get(id, 0)) < int(used.get(pick, 0)):
					pick = id
			used[pick] = int(used.get(pick, 0)) + 1
			var cell := _site(w, t.cell, ware, taken, boggy and BOG_PLACES.has(pick), SITE_NEAR_CITY if t.kind == "city" else SITE_NEAR)
			taken[cell] = true
			t.attachments.append({"id": pick, "cell": cell})
		first_stores(t)


## Where an attachment stands: the nearest free tile of the land its ware comes from (a fishery's on the shore), or else
## the nearest free tile; the settlement's own cell when there is none.
## "bog": it works a swamp, and stands at its edge or in it (step 41d).
static func _site(w: WorldState, from: Vector2i, ware: String, taken: Dictionary, bog := false, near := SITE_NEAR) -> Vector2i:
	var best := from
	var best_score := INF
	for dy in range(-RADIUS, RADIUS + 1):
		for dx in range(-RADIUS, RADIUS + 1):
			var c := from + Vector2i(dx, dy)
			var d := Vector2(dx, dy).length()
			if d < near or d > RADIUS + 0.5 or not w.is_walkable(c) or taken.has(c) or w.river.has(c) or w.road.has(c) or w.track.has(c):
				continue
			var land := _land_of(w, c)
			var fits := land == "grass"
			match ware:
				"fish":
					fits = _beside(w, c, "water")
				"timber":
					fits = land == "forest"
				"iron":
					fits = land == "hills" or _beside(w, c, "mountain")
				"herbs", "hides":
					fits = land == "forest" or land == "grass"
				"meat", "cloth":
					fits = land == "grass" or land == "hills"
			if bog:
				fits = land == "bog" or _beside(w, c, "bog")
			# Below the settlement stands its name: rather to its sides or above.
			var v := d + (0.0 if fits else 10.0) + (1.5 if dy > 0 and absi(dx) <= 2 else 0.0) + 0.01 * (absi(hash(c)) % 10)
			if v < best_score:
				best_score = v
				best = c
	return best


static func _beside(w: WorldState, c: Vector2i, land: String) -> bool:
	for n in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if w.in_bounds(c + n) and _land_of(w, c + n) == land:
			return true
	return false


# ------------------------------------------------------------------ stores and levels

## A settlement's stores before any trade: full of what it makes, short of the rest.
static func first_stores(t: Town) -> void:
	t.stores = {}
	for ware in WARES:
		t.stores[ware] = 14.0 if makes(t, ware) else RECOVER_DAYS


static func makes(t: Town, ware: String) -> bool:
	return t.attachments.any(func(a): return Attachments.ware_of(str(a["id"])) == ware)


static func level(t: Town, ware: String) -> int:
	return level_for(float(t.stores.get(ware, MAKE_DO_DAYS)))


## Step 32d: the ware a piece of gear is made of ("" for what follows none: accessories).
static func item_ware(id: String) -> String:
	if GameData.WEAPONS.has(id):
		if GameData.weapon_path(id) == "javelin" or ["bow", "crossbow", "spear", "polearm"].has(str(GameData.WEAPONS[id].get("family", ""))):
			return "timber"
		return "iron"
	if not GameData.ARMORS.has(id):
		return ""
	if GameData.is_flask(id):
		return "herbs"  # step 42c
	if ["tunic", "gambeson", "hood"].has(id):
		return "cloth"
	if ["leather_gloves", "leather_leggings", "hobnailed_boots"].has(id):
		return "hides"
	if GameData.is_centaur_gear(id):  # step 45a
		return "cloth" if id == "padded_trapper" else "hides" if ["leather_barding", "saddlebags"].has(id) else "iron"
	match GameData.armor_path(id):
		"light_armor":
			return "hides"
		"round_shield", "heater", "tower_shield":
			return "timber"
		"medium_armor", "heavy_armor", "open_helmet", "closed_helmet", "hands", "legs", "feet", "buckler":
			return "iron"
	return "timber" if GameData.item_slot(id) == "usable" and GameData.item_ammo(id) != "" else ""


static func gear_factor(t: Town, id: String) -> float:
	var ware := item_ware(id)
	return float(GEAR_PRICE[level(t, ware)]) if ware != "" else 1.0


static func price_factor(t: Town, ware: String) -> float:
	return float(PRICE[level(t, ware)]) if WARES.has(ware) else 1.0


## A day passes: every settlement makes and uses its wares, and the carts that rest at home look for a trip.
static func daily(w: WorldState, day: int) -> void:
	for t in w.towns:
		_make_and_use(t, w, day)
	for t in w.towns:  # step 32d: the gifts that see to a settlement's store, or its neighbours'
		for g in Gifts.working(w, t, day):
			if g.has("floor"):
				t.stores[g["floor"]] = maxf(float(t.stores[g["floor"]]), MAKE_DO_DAYS)
			if g.has("reach"):
				for other in w.towns:
					if Vector2(other.cell).distance_to(Vector2(t.cell)) <= float(g["reach"]["tiles"]) and not other.is_sacked(day):
						other.stores[g["reach"]["ware"]] = maxf(float(other.stores.get(g["reach"]["ware"], 0.0)), MAKE_DO_DAYS)
	trouble(w, day)
	send_out(w, day)
	for t in w.towns:
		for ware in WARES:
			t.stores[ware] = _tidy(clampf(t.stores[ware], 0.0, MOST_DAYS))


## Two decimals, as a number a save writes and reads back the same (snappedf leaves some a digit off).
static func _tidy(x: float) -> float:
	return roundf(x * 100.0) / 100.0


## A settlement's day. With a world, a burnt or held attachment (step 32c) makes nothing: what is left of its ware is used up
## or taken by those who sit in it, and does not come back by itself.
static func _make_and_use(t: Town, w: WorldState = null, day := 0) -> void:
	if t.stores.is_empty():
		first_stores(t)
	var season := Seasons.season(maxi(1, day))
	var no_winter := Gifts.working(w, t, day).any(func(g): return g.has("no_season"))
	var idle := {}
	for a in t.attachments:
		var state := place_state(w, a, day) if w != null else ""
		if state == "burnt" or state == "held":
			idle[Attachments.ware_of(str(a["id"]))] = state
	for ware in WARES:
		var s: float = t.stores[ware]
		if idle.has(ware) and s < MAKE_DO_DAYS:
			t.stores[ware] = _tidy(maxf(0.0, s - (1.0 if idle[ware] == "held" else 0.0)))
			continue
		var home := BY_ITSELF
		if FOOD_WARES.has(ware):
			home = float(FOOD_BY_ITSELF[Seasons.Season.SUMMER if no_winter and ware == "grain" else season])
		if s >= MAKE_DO_DAYS or home > 1.0:
			s += home - 1.0
		elif season == Seasons.Season.WINTER and FOOD_WARES.has(ware):
			s = maxf(0.0, s - WINTER_TAKES)
		elif s < RECOVER_DAYS:
			s = minf(RECOVER_DAYS, s + RECOVER)
		t.stores[ware] = _tidy(s)
	for a in t.attachments:
		if idle.has(Attachments.ware_of(str(a["id"]))):
			continue
		t.stores[Attachments.ware_of(str(a["id"]))] += MADE * season_made(w, a, season) / float(USES.get(t.kind, 1.0))


## Step 32e: how much of its usual an attachment makes in a season.
static func season_made(w: WorldState, a: Dictionary, season: int) -> float:
	var id := str(a["id"])
	var ware := Attachments.ware_of(id)
	if Gifts.GIFTS.get(id, {}).has("no_season"):
		return 1.0
	if ware == "fish" and season == Seasons.Season.WINTER and w != null and w.climate_at(a["cell"]) == WorldState.Climate.SNOW:
		return 0.0
	return float(SEASON_MADE[ware][season])


## Raiders sack a settlement (Game._sack): they eat and burn its food, and carry off much of the rest.
static func sack(t: Town) -> void:
	for ware in WARES:
		t.stores[ware] = 0.0 if ware in ["grain", "meat", "fish"] else minf(float(t.stores.get(ware, 0.0)), RECOVER_DAYS)
	Fortunes.note(t, "sack")  # step 42e


## Runs a world's trade for a while, so the campaign (or an older save) does not begin with every cart at home.
static func run_in(w: WorldState, last_day: int) -> void:
	for i in RUN_IN_DAYS:
		daily(w, last_day - RUN_IN_DAYS + i)
		for step in 4:
			move_carts(w, 0.25, last_day - RUN_IN_DAYS + i)


# ------------------------------------------------------------------ trouble at the attachments (step 32c)

## How an attachment fares: "" (it works), "burning" (a band is setting fire to it), "burnt" or "held". An attachment is
## {"id", "cell"} and, once troubled, "burnt_until" (the day it works again) and "held_by" (EnemyParty.id).
static func place_state(w: WorldState, a: Dictionary, day: int) -> String:
	if int(a.get("burnt_until", -1)) > day:
		return "burnt"
	var band := place_band(w, a)
	if band == null or not band.at_place:
		return ""
	return "held" if band.place_deed == "hold" else "burning"


## The band upon an attachment or on its way to it, or null.
static func place_band(w: WorldState, a: Dictionary) -> EnemyParty:
	var band := w.party_by_id(int(a.get("held_by", -1)))
	return band if band != null and band.place_town >= 0 else null


## The attachment a band is upon or goes for, or {}.
static func place_of(w: WorldState, band: EnemyParty) -> Dictionary:
	if band == null or band.place_town < 0 or band.place_town >= w.towns.size():
		return {}
	var list: Array = w.towns[band.place_town].attachments
	return list[band.place_index] if band.place_index >= 0 and band.place_index < list.size() else {}


## Now and then a band of robbers goes for an attachment near it: at most one trouble for each TROUBLE_PER_TOWNS settlements
## at a time, one new a day.
static func trouble(w: WorldState, day: int) -> void:
	if day < TROUBLE_FROM:
		return
	var troubled := 0
	for t in w.towns:
		for a in t.attachments:
			if place_state(w, a, day) != "" or place_band(w, a) != null:
				troubled += 1
	if troubled >= maxi(1, roundi(w.towns.size() / TROUBLE_PER_TOWNS)):
		return
	for band in w.parties:
		if absi(hash([day, band.id, "place"])) % 100 >= TROUBLE_CHANCE or not ROBBERS.has(band.faction) or not band.is_free(day):
			continue
		var best := {}
		var best_d := TROUBLE_REACH * WorldState.TILE
		for t in w.towns:
			if t.is_sacked(day):
				continue
			for i in t.attachments.size():
				var a: Dictionary = t.attachments[i]
				var d: float = band.pos.distance_to(w.cell_center(a["cell"]))
				if d < best_d and place_state(w, a, day) == "" and w.is_walkable(a["cell"]):
					best_d = d
					best = {"town": t.id, "index": i}
		if best.is_empty():
			continue
		var holds: bool = band.tier >= HOLD_TIER and absi(hash([day, band.id, "hold"])) % 2 == 0
		send_to_place(w, band, best["town"], best["index"], "hold" if holds else "burn")
		return


static func send_to_place(w: WorldState, band: EnemyParty, town_id: int, index: int, deed: String) -> void:
	band.place_town = town_id
	band.place_index = index
	band.place_deed = deed
	band.at_place = false
	band.path = []
	w.towns[town_id].attachments[index]["held_by"] = band.id


## The band is there: it starts its fire, or settles in and shuts the place.
static func begin_at_place(w: WorldState, band: EnemyParty, day: int) -> void:
	band.at_place = true
	band.place_left = BURN_DAYS if band.place_deed == "burn" else HOLD_DAYS
	if band.place_deed == "hold":
		_empty_store(w, band, HELD_LEAVES)
		_tell(w, "held", band, day)
	else:
		w.cart_news.append({"what": "burning", "town": band.place_town, "place": place_of(w, band)["id"], "party": band.display_name, "pos": band.pos})


## Its time there is up: the fire has done its work, or those who held it move on by themselves.
static func finish_at_place(w: WorldState, band: EnemyParty, day: int) -> void:
	var a := place_of(w, band)
	if a.is_empty():
		return
	a.erase("held_by")
	if band.place_deed == "burn":
		a["burnt_until"] = day + BURNT_DAYS
		_empty_store(w, band, BURNT_LEAVES)
		_tell(w, "burnt", band, day)


static func _empty_store(w: WorldState, band: EnemyParty, leaves: float) -> void:
	var t: Town = w.towns[band.place_town]
	var ware := Attachments.ware_of(str(place_of(w, band)["id"]))
	if t.stores.is_empty():
		first_stores(t)
	t.stores[ware] = minf(float(t.stores[ware]), leaves)


## Something to tell: at once to a company that sees it (WorldState.cart_news), and as news that travels (WorldState.news).
static func _tell(w: WorldState, what: String, band: EnemyParty, day: int) -> void:
	var place := str(place_of(w, band)["id"])
	Fortunes.note(w.towns[band.place_town], what)  # step 42e: "burnt" or "held"
	w.cart_news.append({"what": what, "town": band.place_town, "place": place, "party": band.display_name, "pos": band.pos})
	w.news = w.news.filter(func(n): return int(n["town"]) != band.place_town or n["place"] != place)
	w.news.append({"what": what, "town": band.place_town, "place": place, "party": band.display_name, "day": day, "told": false})


## The news that has reached a settlement by this day and still holds, the nearest first.
static func news_at(w: WorldState, t: Town, day: int) -> Array:
	var out: Array = []
	for n in w.news:
		if int(n["town"]) >= w.towns.size() or day - int(n["day"]) > NEWS_DAYS:
			continue
		var where: Town = w.towns[int(n["town"])]
		var tiles := Vector2(where.cell).distance_to(Vector2(t.cell))
		if day - int(n["day"]) < floori(tiles / NEWS_SPEED):
			continue
		if Fortunes.NEWS.has(n["what"]):  # step 42e
			if Fortunes.holds(where, n):
				out.append([tiles, n])
		elif where.attachments.any(func(a): return a["id"] == n["place"] and place_state(w, a, day) == n["what"]):
			out.append([tiles, n])
	out.sort_custom(func(a, b): return a[0] < b[0] or (a[0] == b[0] and int(a[1]["day"]) > int(b[1]["day"])))
	return out.map(func(x): return x[1])


static func news_text(w: WorldState, n: Dictionary) -> String:
	if Fortunes.NEWS.has(n["what"]):
		return Fortunes.news_text(w.towns[int(n["town"])], n)  # step 42e
	var place := Attachments.place_name(str(n["place"]))
	var ware := ware_name(Attachments.ware_of(str(n["place"]))).to_lower()
	var town: String = w.towns[int(n["town"])].display_name
	if n["what"] == "held":
		return Loc.t("%s, by %s, is in the hands of %s: there is hardly any %s to be had there.") % [place, town, str(n["party"]), ware]
	return Loc.t("%s, by %s, is burnt to the ground: there is hardly any %s to be had there.") % [place, town, ware]


## What a tooltip adds about an attachment in trouble ("" when it works).
static func place_state_text(w: WorldState, a: Dictionary, day: int) -> String:
	var band := place_band(w, a)
	match place_state(w, a, day):
		"burnt":
			return Loc.t("Burnt: it makes nothing until day %d.") % int(a["burnt_until"])
		"held":
			return Loc.t("In the hands of %s: it makes nothing until somebody drives them out.") % band.display_name
		"burning":
			return Loc.t("%s: they are setting fire to it! Beat them before it burns down.") % band.display_name
	return ""


## The wares of a settlement it asks a company to bring, worst first: [{"ware", "level", "units", "reward"}] (the reward before
## the standing and the fame).
static func wanted(t: Town, day: int) -> Array:
	var out: Array = []
	for ware in BRING_UNITS:
		var l := level(t, ware)
		if l > Level.SHORT:
			continue
		if l == Level.SHORT and absi(hash([t.id, ware, day / 5, "bring"])) % 100 >= BRING_SHORT_CHANCE:
			continue
		var units := roundi(int(BRING_UNITS[ware]) * float(BRING_TIMES.get(t.kind, 1.0)))
		var kind := Supplies.kind(str(BOOTY[ware]))
		var worth := float(units) / int(kind["units"]) * int(kind["price"])
		out.append({"ware": ware, "level": l, "units": units, "reward": roundi(worth * float(BRING_PAY[l]) + int(BRING_BONUS[l]))})
	out.sort_custom(func(a, b): return a["level"] < b["level"])
	return out


## A company's delivery goes into the settlement's store: so many units of supplies of a ware.
static func receive(t: Town, ware: String, units: int) -> void:
	_unload(t, {ware: float(units) / int(Supplies.kind(str(BOOTY[ware]))["units"]) * (CART_LOAD / CART_WARES)})


# ------------------------------------------------------------------ the carts (step 32b)

## Each town's merchants have a cart, each city's two; made when a world has none.
static func make_carts(w: WorldState) -> void:
	for t in w.towns:
		for i in int(CARTS.get(t.kind, 0)):
			var c := TradeCart.new()
			c.id = w.carts.size()
			c.home = t.id
			w.carts.append(c)
	for c in w.carts:
		_ready_at_home(w, c, 0)


## A cart back at home, resting until "rest_until".
static func _ready_at_home(w: WorldState, c: TradeCart, rest_until: int) -> void:
	c.dest = -1
	c.turned = false
	c.load = {}
	c.path = []
	c.attacker = -1
	c.attack_left = 0.0
	c.contract = -1
	c.pos = w.cell_center(w.towns[c.home].cell)
	c.rest_until = rest_until
	if c.merchant == "":
		c.merchant = c.people(w)[0].display_name


## The carts at home set out, each where a round trip does the most good, with up to CART_WARES wares out and as many back.
static func send_out(w: WorldState, day: int) -> void:
	if w.carts.is_empty():
		make_carts(w)
	for c in w.carts:
		if c.dest >= 0 or day < c.rest_until:
			continue
		var home: Town = w.towns[c.home]
		var dest: Town = null
		var best := 0.0
		for t in w.towns:
			if t == home:
				continue
			var way := cart_days(w, home, t)
			if way > CART_REACH:
				continue
			var v := 0.0
			for ware in _cargo(home, t) + _cargo(t, home):
				v += absf(float(home.stores[ware]) - float(t.stores[ware]))
			v /= 0.6 + way
			if v > best:
				best = v
				dest = t
		if dest != null:
			c.dest = dest.id
			c.load = _take(home, _cargo(home, dest))
			_head_for(w, c, dest)


static func _head_for(w: WorldState, c: TradeCart, t: Town) -> void:
	c.path = w.find_path(c.pos, t.cell)
	if c.path.is_empty() or c.path[-1] != w.cell_center(t.cell):
		c.path.append(w.cell_center(t.cell))


## The carts move on for "dd" days (every step of the clock, Game.advance_time). One with a warband on it stands still.
static func move_carts(w: WorldState, dd: float, day: int) -> void:
	for c in w.carts:
		if not c.on_road():
			continue
		if c.attacker >= 0:
			if w.party_by_id(c.attacker) != null:
				continue
			c.attacker = -1  # the band on it is gone
		if c.path.is_empty():
			_head_for(w, c, w.towns[c.heading()])
		c.pos = w.travel(c.pos, c.path, CART_SPEED * dd)
		if c.path.is_empty():
			_arrive(w, c, day)


static func _arrive(w: WorldState, c: TradeCart, day: int) -> void:
	var home: Town = w.towns[c.home]
	if c.turned:
		_unload(home, c.load)
		_ready_at_home(w, c, day + int(CART_REST[Seasons.season(maxi(1, day))]))
		return
	var dest: Town = w.towns[c.dest]
	_unload(dest, c.load)
	Fortunes.note(dest, "cart")  # step 42e: for both
	Fortunes.note(home, "cart")
	c.turned = true
	c.load = _take(dest, _cargo(dest, home))
	_head_for(w, c, home)


## The cart a warband at "pos" would hunt: the nearest in sight, or null.
static func prey_for(w: WorldState, pos: Vector2) -> TradeCart:
	var best: TradeCart = null
	var best_d := CART_SIGHT * WorldState.TILE
	for c in w.carts:
		var d := pos.distance_to(c.pos)
		if d <= best_d and c.can_be_hunted(w):
			best = c
			best_d = d
	return best


## A warband falls on a cart: both stand still for ATTACK_DAYS.
static func attack(w: WorldState, c: TradeCart, party: EnemyParty) -> void:
	c.attacker = party.id
	c.attack_left = ATTACK_DAYS
	w.cart_news.append({"what": "attacked", "cart": c.id, "party": party.display_name, "pos": c.pos})


## The time is up and nobody came. The robbers win by ROB_CHANCE of their strength, and take the load; or else the guards
## drive them off, one robber fewer.
static func finish_attack(w: WorldState, c: TradeCart, party: EnemyParty, now: float) -> void:
	var roll := (absi(hash([c.id, party.id, floori(now * 100.0)])) % 1000) / 1000.0
	if roll < float(ROB_CHANCE[clampi(party.tier, 0, ROB_CHANCE.size() - 1)]):
		rob(w, c, party)
		return
	c.attacker = -1
	if party.army.size() > 1:
		party.army.remove_at(party.army.size() - 1 if party.army[-1] != party.chief_class() else 0)
	w.cart_news.append({"what": "driven_off", "cart": c.id, "party": party.display_name, "pos": c.pos})


## The load goes to the band (EnemyParty.booty) and the cart runs for home, empty.
static func rob(w: WorldState, c: TradeCart, party: EnemyParty) -> void:
	for ware in c.load:
		party.booty[ware] = _tidy(float(party.booty.get(ware, 0.0)) + float(c.load[ware]))
	c.load = {}
	c.attacker = -1
	c.turned = true
	Fortunes.note(w.towns[c.home], "robbed")  # step 42e
	_head_for(w, c, w.towns[c.home])
	w.cart_news.append({"what": "robbed", "cart": c.id, "party": party.display_name, "pos": c.pos})


## What a band robbed, as supplies for the company, {kind: units} (BOOTY).
static func booty_supplies(booty: Dictionary) -> Dictionary:
	var out := {}
	for ware in booty:
		if not BOOTY.has(ware):
			continue
		var kind := str(BOOTY[ware])
		var units := roundi(float(booty[ware]) / (CART_LOAD / CART_WARES) * int(Supplies.kind(kind)["units"]))
		if units > 0:
			out[kind] = units
	return out


## Step 32f: the hides and the timber among a band's booty, as loads to sell, {Goods id: how many}.
static func booty_goods(booty: Dictionary) -> Dictionary:
	var out := {}
	for ware in Goods.RAW_OF:
		var loads := roundi(float(booty.get(ware, 0.0)) / (CART_LOAD / CART_WARES))
		if loads > 0:
			out[Goods.RAW_OF[ware]] = loads
	return out


## A caravan contract is signed (Game._start_escort): one of the settlement's carts at home goes with the company, loaded for
## the destination, off the map until it arrives. null when every cart is out: the merchant hires a wagon.
static func hire(w: WorldState, from: Town, to: Town, contract_id: int) -> TradeCart:
	if w.carts.is_empty():
		make_carts(w)
	for c in w.carts:
		if c.home != from.id or c.dest >= 0:
			continue
		c.dest = to.id
		c.contract = contract_id
		var wares := _cargo(from, to)
		if wares.is_empty():  # nothing the other much lacks: what there is most of
			wares = [WARES.reduce(func(a, b): return b if float(from.stores[b]) > float(from.stores[a]) else a)]
		c.load = _take(from, wares)
		return c
	return null


## The company brought its caravan in: the cart trades there and goes home by itself.
static func deliver(w: WorldState, contract_id: int, day: int) -> void:
	for c in w.carts:
		if c.contract == contract_id:
			c.contract = -1
			c.pos = w.cell_center(w.towns[c.dest].cell)
			_arrive(w, c, day)


## A caravan contract came to nothing: its cart is lost, and built again in LOST_DAYS.
static func lose(w: WorldState, c: TradeCart, day: int) -> void:
	_ready_at_home(w, c, day + LOST_DAYS)


## The wares a cart would take from one settlement to another: those the two are furthest apart in, in days of store.
static func _cargo(from: Town, to: Town) -> Array:
	var gaps: Array = []
	for ware in WARES:
		var gap: float = float(from.stores[ware]) - float(to.stores[ware])
		if gap >= CART_GAP:
			gaps.append([gap, ware])
	gaps.sort_custom(func(a, b): return a[0] > b[0] or (a[0] == b[0] and a[1] < b[1]))
	return gaps.slice(0, CART_WARES).map(func(g): return g[1])


## Loads wares from a settlement's stores: an equal share of the cart each, at most half of what is there.
static func _take(from: Town, wares: Array) -> Dictionary:
	var out := {}
	var use := float(USES.get(from.kind, 1.0))
	for ware in wares:
		var amount := _tidy(minf(CART_LOAD / wares.size(), float(from.stores[ware]) * use * 0.5))
		out[ware] = amount
		from.stores[ware] = _tidy(float(from.stores[ware]) - amount / use)
	return out


static func _unload(to: Town, load: Dictionary) -> void:
	if to.stores.is_empty():
		first_stores(to)
	for ware in load:
		to.stores[ware] = _tidy(minf(MOST_DAYS, float(to.stores[ware]) + float(load[ware]) / float(USES.get(to.kind, 1.0))))


## The days a cart takes between two settlements, by the best way there is (kept in WorldState.cart_ways). INF for those too
## far apart as the crow flies.
static func cart_days(w: WorldState, a: Town, b: Town) -> float:
	var key := Vector2i(mini(a.id, b.id), maxi(a.id, b.id))
	if w.cart_ways.has(key):
		return w.cart_ways[key]
	var out := INF
	if Vector2(a.cell).distance_to(Vector2(b.cell)) <= CART_REACH * CART_SPEED:
		var first: Town = w.towns[key.x]
		var second: Town = w.towns[key.y]
		var cost := 0.0
		var prev := w.cell_center(first.cell)
		for p in w.find_path(prev, second.cell):
			var c := w.world_to_cell(p)
			var step: float = WorldState.ROAD_COST if w.road.has(c) else (WorldState.TRACK_COST if w.track.has(c) \
				else float(WorldState.TRAVEL_COST.get(w.terrain_at(c), 1.0)) * float(WorldState.CLIMATE_COST[w.climate_at(c)]))
			cost += prev.distance_to(p) / WorldState.TILE * step
			prev = p
		out = cost / CART_SPEED if cost > 0.0 else INF
	w.cart_ways[key] = out
	return out


# ------------------------------------------------------------------ texts

## "Iron: Plenty" and what it means here, for the market and the settlement's window; with a world, also what befell those who
## make it (step 32c).
static func ware_tip(t: Town, ware: String, w: WorldState = null, day := 0) -> String:
	var l := level(t, ware)
	var lines: Array = ["%s: %s  (×%.2f)" % [ware_name(ware), level_name(l), float(PRICE[l])]]
	lines.append(Loc.t("Goes into %s.") % Loc.t(str(WARE_USES[ware])))
	lines.append(Loc.t(["There is none here: nothing made of it is for sale, and the market pays well over the usual for it.",
		"There is little of it here: what is made of it is dear.", "There is enough of it here: the usual price.",
		"There is plenty of it here: what is made of it is cheap."][l]))
	var makers: Array = t.attachments.filter(func(a): return Attachments.ware_of(str(a["id"])) == ware).map(func(a): return Attachments.place_name(str(a["id"])))
	lines.append(Loc.t("Made here: %s.") % ", ".join(makers) if not makers.is_empty() else Loc.t("Nobody here makes it: it comes with the merchants' carts, or not at all."))
	if w != null:
		for a in t.attachments:
			if Attachments.ware_of(str(a["id"])) == ware and place_state_text(w, a, day) != "":
				lines.append("%s. %s" % [Attachments.place_name(str(a["id"])), place_state_text(w, a, day)])
	return "\n".join(lines)


## The levels a settlement had when the company was last there, in a line: "plenty of grain, iron; short of cloth".
static func seen_text(seen: Dictionary) -> String:
	var parts: Array = []
	for pair in [[Level.PLENTY, "plenty of %s"], [Level.SHORT, "short of %s"], [Level.NONE, "no %s"]]:
		var names: Array = WARES.filter(func(x): return seen.has(x) and int(seen[x]) == pair[0]).map(func(x): return ware_name(x).to_lower())
		if not names.is_empty():
			parts.append(Loc.t(str(pair[1])) % ", ".join(names))
	return "; ".join(parts)


## "grain, cloth" (the wares of a load, the most first).
static func load_text(load: Dictionary) -> String:
	var wares: Array = load.keys()
	wares.sort_custom(func(a, b): return float(load[a]) > float(load[b]) or (load[a] == load[b] and str(a) < str(b)))
	return ", ".join(wares.map(func(x): return ware_name(str(x)).to_lower()))


## A cart's tooltip on the map: whose it is, where it goes, what it carries, who guards it, and who is on it.
static func cart_tip(w: WorldState, c: TradeCart) -> String:
	var home: Town = w.towns[c.home]
	var lines: Array = [Loc.t("%s's cart, of %s") % [c.merchant, home.display_name]]
	if c.load.is_empty():
		lines.append(Loc.t("Going home to %s, empty.") % home.display_name if c.turned else Loc.t("On the way to %s, empty: it goes to buy.") % w.towns[c.dest].display_name)
	elif c.turned:
		lines.append(Loc.t("Going home to %s with %s.") % [home.display_name, load_text(c.load)])
	else:
		lines.append(Loc.t("On the way to %s with %s.") % [w.towns[c.dest].display_name, load_text(c.load)])
	lines.append(Loc.t("%d guards walk with it.") % c.guards(w))
	var party := w.party_by_id(c.attacker)
	if party != null:
		lines.append(Loc.t("Under attack by %s! Attack them before they are done and its guards fight beside you; save the cart and the merchant pays.") % party.display_name)
	else:
		lines.append(Loc.t("What it carries is cheap where it comes from and wanted where it goes. Bandits, orcs and goblins rob such carts."))
	return "\n".join(lines)


## Every text shown from the tables above, for the translation test.
static func all_texts() -> Array:
	return WARE_NAMES.values() + WARE_USES.values() + LEVEL_NAMES + ["plenty of %s", "short of %s", "no %s",
		"There is none here: nothing made of it is for sale, and the market pays well over the usual for it.",
		"There is little of it here: what is made of it is dear.", "There is enough of it here: the usual price.",
		"There is plenty of it here: what is made of it is cheap."]


# ------------------------------------------------------------------ saves

## A settlement's attachments read back from a save: known ones, on the map.
static func clean_attachments(list) -> Array:
	var out: Array = []
	if list is Array:
		for a in list:
			if a is Dictionary and Attachments.is_place(str(a.get("id", ""))):
				var place := {"id": str(a["id"]), "cell": SaveSystem.array_to_cell(a.get("cell"))}
				for key in ["burnt_until", "held_by"]:  # step 32c (version 60)
					if a.has(key):
						place[key] = int(a[key])
				out.append(place)
	return out


static func clean_stores(d) -> Dictionary:
	var out := {}
	if d is Dictionary:
		for ware in WARES:
			if d.has(ware):
				out[ware] = clampf(float(d[ware]), 0.0, MOST_DAYS)
	return out if out.size() == WARES.size() else {}


## The carts read back, or [] (they are made again, at home) when any of them is broken.
static func clean_carts(w: WorldState, list) -> Array:
	var out: Array = []
	for d in list if list is Array else []:
		var c := TradeCart.from_dict(d, w.towns.size())
		if c == null:
			return []
		c.id = out.size()
		out.append(c)
	for c in out:
		if c.merchant == "" or c.dest < 0:
			_ready_at_home(w, c, c.rest_until)
	return out


## The news read back: known places of settlements that exist.
static func clean_news(list, towns: int) -> Array:
	var out: Array = []
	for n in list if list is Array else []:
		if n is Dictionary and ((["held", "burnt"].has(str(n.get("what", ""))) and Attachments.is_place(str(n.get("place", "")))) \
				or (Fortunes.NEWS.has(str(n.get("what", ""))) and Facilities.KINDS.has(str(n.get("place", ""))))) \
				and int(n.get("town", -1)) >= 0 and int(n["town"]) < towns:
			out.append({"what": str(n["what"]), "town": int(n["town"]), "place": str(n["place"]), "party": str(n.get("party", "")),
				"day": int(n.get("day", 0)), "told": bool(n.get("told", false))})
	return out
