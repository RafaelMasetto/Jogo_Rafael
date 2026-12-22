class_name Trade
extends RefCounted
## Step 32a (docs/trade.md): what settlements make, use and lack. Every settlement has **attachments** (Attachments)
## chosen from the land around it, each making one of eight **wares**; a **store** of each ware, in days of its needs, which
## shows as one of four **levels** (None, Short, Enough, Plenty), and the level sets the price and what is on sale (Supplies).
## The towns' merchants carry what one place has plenty of to where it is short: for now out of sight (WorldState.carts);
## step 32b puts their carts on the map.
##
## Nothing here is rolled with the campaign's dice: the same map always gets the same attachments.

const WARES := ["grain", "meat", "fish", "herbs", "cloth", "hides", "timber", "iron"]
const WARE_NAMES := {"grain": "Grain", "meat": "Meat", "fish": "Fish", "herbs": "Herbs", "cloth": "Cloth", "hides": "Hides",
	"timber": "Timber", "iron": "Iron"}
## What a ware goes into, of what follows its level today (step 32d adds the gear).
const WARE_USES := {
	"grain": "bread, sacks of grain and hardtack",
	"meat": "salt pork and the pack mule",
	"fish": "dried fish",
	"herbs": "herbs and salves and the surgeon's chest",
	"cloth": "bandages",
	"hides": "straps, boots and saddles, which the merchants carry",
	"timber": "carts",
	"iron": "tool rolls and smith's kits",
}

enum Level { NONE, SHORT, ENOUGH, PLENTY }
const LEVEL_NAMES := ["None", "Short", "Enough", "Plenty"]
const LEVEL_COLORS := [Color(0.88, 0.42, 0.34), Color(0.9, 0.68, 0.36), Color(0.78, 0.74, 0.66), Color(0.58, 0.8, 0.5)]
## The days of its needs in store from which a settlement has a ware at each level, and the most it holds.
const LEVEL_DAYS := [0.0, 1.5, 5.0, 12.0]
const MOST_DAYS := 20.0
## What the level does to a price.
const PRICE := [1.8, 1.35, 1.0, 0.7]

## How many attachments a settlement has, what it uses of each ware a day, and the carts its merchants send out.
const PLACES := {"village": 1, "town": 2, "city": 3, "castle": 1}
const USES := {"village": 1.0, "town": 2.0, "city": 4.0, "castle": 1.5}
const CARTS := {"village": 0, "town": 1, "city": 2, "castle": 0}
## The wares each kind of settlement can make.
const NOT_MADE_IN := {"castle": ["fish", "herbs", "cloth", "hides"], "city": ["meat", "timber"]}

## What an attachment makes a day; the share of its needs a settlement covers by itself, whatever it is.
const MADE := 8.0
const BY_ITSELF := 0.6
## Under this many days of store the people make do with less and the store slowly comes back, by this much a day: so a
## ware nobody brings settles at Short, and None is always somebody's doing (a sack, for now).
const MAKE_DO_DAYS := 5.0
const RECOVER_DAYS := 3.0
const RECOVER := 0.2

## The carts: tiles of open ground a day; how far they go, one way, in days; what they carry, of how many wares, each way;
## how many days of store must part two places for a trip; how many in a hundred are robbed (until step 32b's warbands).
const CART_SPEED := 10.0
const CART_REACH := 3.0
const CART_LOAD := 40.0
const CART_WARES := 3
const CART_GAP := 6.0
const CART_ROBBED := 15
## The days a new world's trade runs before the campaign begins, so its markets look lived in.
const RUN_IN_DAYS := 30

## How far around a settlement its land is looked at, and how far its attachments stand from it, in tiles.
const RADIUS := 4
const SITE_NEAR := 2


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

## What lies within RADIUS tiles of a cell: each terrain, the water, the cold and the dry, as shares of those tiles.
static func land_around(w: WorldState, cell: Vector2i) -> Dictionary:
	var out := {"grass": 0.0, "forest": 0.0, "hills": 0.0, "mountain": 0.0, "water": 0.0, "cold": 0.0, "dry": 0.0}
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
			return minf(0.8, float(l["water"]) * 4.0) if l["water"] > 0.03 else 0.0
		"herbs":
			return (float(l["forest"]) * 0.8 + float(l["grass"]) * 0.45) * mild
		"cloth":
			return 0.5 * open
		"hides":
			return 0.35 * open + 0.6 * float(l["forest"])
		"timber":
			return minf(1.0, float(l["forest"]) * 1.6) if l["forest"] > 0.12 else 0.0
		"iron":
			return float(l["hills"]) + float(l["mountain"]) * 1.8 if l["hills"] + l["mountain"] > 0.08 else 0.0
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
		for ware in wares[t.id]:
			var race: String = "" if t.kind == "castle" else t.favored_race
			var pick := ""
			for id in Attachments.varieties(ware, race, WorldNames.region_key(t.region)):
				if pick == "" or int(used.get(id, 0)) < int(used.get(pick, 0)):
					pick = id
			used[pick] = int(used.get(pick, 0)) + 1
			var cell := _site(w, t.cell, ware, taken)
			taken[cell] = true
			t.attachments.append({"id": pick, "cell": cell})
		first_stores(t)


## Where an attachment stands: the nearest free tile of the land its ware comes from (a fishery's on the shore), or else
## the nearest free tile; the settlement's own cell when there is none.
static func _site(w: WorldState, from: Vector2i, ware: String, taken: Dictionary) -> Vector2i:
	var best := from
	var best_score := INF
	for dy in range(-RADIUS, RADIUS + 1):
		for dx in range(-RADIUS, RADIUS + 1):
			var c := from + Vector2i(dx, dy)
			var d := Vector2(dx, dy).length()
			if d < SITE_NEAR or d > RADIUS + 0.5 or not w.is_walkable(c) or taken.has(c) or w.river.has(c) or w.road.has(c) or w.track.has(c):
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


static func price_factor(t: Town, ware: String) -> float:
	return float(PRICE[level(t, ware)]) if WARES.has(ware) else 1.0


## A day passes: every settlement makes and uses its wares, and the carts set out and come home.
static func daily(w: WorldState, day: int) -> void:
	for t in w.towns:
		_make_and_use(t)
	_run_carts(w, day)
	for t in w.towns:
		for ware in WARES:
			t.stores[ware] = _tidy(clampf(t.stores[ware], 0.0, MOST_DAYS))


## Two decimals, as a number a save writes and reads back the same (snappedf leaves some a digit off).
static func _tidy(x: float) -> float:
	return roundf(x * 100.0) / 100.0


static func _make_and_use(t: Town) -> void:
	if t.stores.is_empty():
		first_stores(t)
	for ware in WARES:
		var s: float = t.stores[ware]
		if s >= MAKE_DO_DAYS:
			s -= 1.0 - BY_ITSELF
		elif s < RECOVER_DAYS:
			s = minf(RECOVER_DAYS, s + RECOVER)
		t.stores[ware] = _tidy(s)
	for a in t.attachments:
		t.stores[Attachments.ware_of(str(a["id"]))] += MADE / float(USES.get(t.kind, 1.0))


## Raiders sack a settlement (Game._sack): they eat and burn its food, and carry off much of the rest.
static func sack(t: Town) -> void:
	for ware in WARES:
		t.stores[ware] = 0.0 if ware in ["grain", "meat", "fish"] else minf(float(t.stores.get(ware, 0.0)), RECOVER_DAYS)


## Runs a world's trade for a while, so the campaign (or an older save) does not begin with every cart at home.
static func run_in(w: WorldState, last_day: int) -> void:
	for i in RUN_IN_DAYS:
		daily(w, last_day - RUN_IN_DAYS + i)


# ------------------------------------------------------------------ the carts, out of sight until step 32b

## Each town's merchants have a cart, each city's two (WorldState.carts, made when first needed). A cart at home goes where
## a round trip does the most good, with up to CART_WARES wares out and as many back.
## A cart: {"home": town id, "to": town id or -1 (at home), "arrives" and "back": the days, "turned": on its way back,
## "robbed": 0, or 1 on the way out, 2 on the way back, "load": {ware: how much}}.
static func _run_carts(w: WorldState, day: int) -> void:
	if w.carts.is_empty():
		for t in w.towns:
			for i in int(CARTS.get(t.kind, 0)):
				w.carts.append(_at_home(t.id))
	for i in w.carts.size():
		var c: Dictionary = w.carts[i]
		var home: Town = w.towns[c["home"]]
		if c["to"] < 0:
			_set_out(w, c, home, day, i)
			continue
		var dest: Town = w.towns[c["to"]]
		if not c["turned"] and day >= c["arrives"]:
			c["turned"] = true
			if c["robbed"] == 1:
				c["load"] = {}  # nothing arrives, and there is nothing to trade for the way back
			else:
				_unload(dest, c["load"])
				c["load"] = _take(dest, _cargo(dest, home))
				if c["robbed"] == 2:
					c["load"] = {}
		if day >= c["back"]:
			_unload(home, c["load"])
			w.carts[i] = _at_home(home.id)


static func _at_home(town_id: int) -> Dictionary:
	return {"home": town_id, "to": -1, "arrives": 0.0, "back": 0.0, "turned": false, "robbed": 0, "load": {}}


static func _set_out(w: WorldState, c: Dictionary, home: Town, day: int, index: int) -> void:
	var dest: Town = null
	var best := 0.0
	var best_way := 0.0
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
			best_way = way
			dest = t
	if dest == null:
		return
	c["to"] = dest.id
	c["arrives"] = _tidy(day + best_way)
	c["back"] = _tidy(day + best_way * 2.0)
	c["turned"] = false
	var roll := absi(hash([day, home.id, index]))
	c["robbed"] = (1 + (roll / 100) % 2) if roll % 100 < CART_ROBBED else 0
	c["load"] = _take(home, _cargo(home, dest))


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
	for ware in load:
		to.stores[ware] = _tidy(float(to.stores[ware]) + float(load[ware]) / float(USES.get(to.kind, 1.0)))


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

## "Iron: Plenty" and what it means here, for the market and the settlement's window.
static func ware_tip(t: Town, ware: String) -> String:
	var l := level(t, ware)
	var lines: Array = ["%s: %s  (×%.2f)" % [ware_name(ware), level_name(l), float(PRICE[l])]]
	lines.append(Loc.t("Goes into %s.") % Loc.t(str(WARE_USES[ware])))
	lines.append(Loc.t(["There is none here: nothing made of it is for sale, and the market pays well over the usual for it.",
		"There is little of it here: what is made of it is dear.", "There is enough of it here: the usual price.",
		"There is plenty of it here: what is made of it is cheap."][l]))
	var makers: Array = t.attachments.filter(func(a): return Attachments.ware_of(str(a["id"])) == ware).map(func(a): return Attachments.place_name(str(a["id"])))
	lines.append(Loc.t("Made here: %s.") % ", ".join(makers) if not makers.is_empty() else Loc.t("Nobody here makes it: it comes with the merchants' carts, or not at all."))
	return "\n".join(lines)


## The levels a settlement had when the company was last there, in a line: "plenty of grain, iron; short of cloth".
static func seen_text(seen: Dictionary) -> String:
	var parts: Array = []
	for pair in [[Level.PLENTY, "plenty of %s"], [Level.SHORT, "short of %s"], [Level.NONE, "no %s"]]:
		var names: Array = WARES.filter(func(x): return seen.has(x) and int(seen[x]) == pair[0]).map(func(x): return ware_name(x).to_lower())
		if not names.is_empty():
			parts.append(Loc.t(str(pair[1])) % ", ".join(names))
	return "; ".join(parts)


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
				out.append({"id": str(a["id"]), "cell": SaveSystem.array_to_cell(a.get("cell"))})
	return out


static func clean_stores(d) -> Dictionary:
	var out := {}
	if d is Dictionary:
		for ware in WARES:
			if d.has(ware):
				out[ware] = clampf(float(d[ware]), 0.0, MOST_DAYS)
	return out if out.size() == WARES.size() else {}


## The carts read back, or [] (they are made again, at home) when any of them is broken.
static func clean_carts(list, towns: int) -> Array:
	var out: Array = []
	for c in list if list is Array else []:
		if not c is Dictionary or int(c.get("home", -1)) < 0 or int(c["home"]) >= towns or int(c.get("to", -1)) >= towns:
			return []
		var load := {}
		if c.get("load") is Dictionary:
			for ware in c["load"]:
				if WARES.has(str(ware)):
					load[str(ware)] = float(c["load"][ware])
		out.append({"home": int(c["home"]), "to": int(c.get("to", -1)), "arrives": float(c.get("arrives", 0.0)),
			"back": float(c.get("back", 0.0)), "turned": bool(c.get("turned", false)), "robbed": int(c.get("robbed", 0)), "load": load})
	return out
