extends Node
## Step 32's design (docs/trade.md): the draft of settlements' attachments, production and trade, tried on the worlds the
## game really makes, before any of it is in the game. For each preset and seed it generates a world, gives every
## settlement its attachments from the land around it (nothing random: the same map always gives the same), then runs the
## days: each settlement makes and uses its wares, and its carts carry what it has plenty of to whoever nearby lacks it.
## It prints, for each preset: how many attachments of each kind a world has, the worlds where a ware is made nowhere, how
## often a ware is Plenty, Enough, Short or None (with the carts, and with none), the carts on the road at a time, and
## the best buy-here-sell-there a company could make.
##
## Usage (from the project folder; a preset takes a few seconds):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tools/trade_sim.tscn -- [--worlds=10]
##       [--days=120] [--presets=small,medium,large] [--lost=0.15] [--made=8] [--home=0.6] [--load=40] [--gap=6]
##       [--village-carts=0] [--one=medium:1]
## --lost: the share of carts that warbands take; --made: what an attachment makes a day; --home: the share of its own
## needs every settlement covers by itself; --load: what a cart carries; --gap: how many days of store must part two places
## for a trip to be worth it; --village-carts: carts a village sends out (towns have 1, cities 2); --one=PRESET:SEED
## prints one world, settlement by settlement.

const WARES := ["grain", "meat", "fish", "herbs", "cloth", "hides", "timber", "iron"]
## An attachment: the ware it makes, the kinds of settlement that have it, and how well a site suits it (_suits).
const ATTACHMENTS := {
	"farms": {"ware": "grain", "kinds": ["village", "town", "city", "castle"]},
	"herds": {"ware": "meat", "kinds": ["village", "town", "castle"]},
	"fishery": {"ware": "fish", "kinds": ["village", "town", "city"]},
	"herb_garden": {"ware": "herbs", "kinds": ["village", "town", "city"]},
	"weavers": {"ware": "cloth", "kinds": ["village", "town", "city"]},
	"tannery": {"ware": "hides", "kinds": ["village", "town", "city"]},
	"woodcutters": {"ware": "timber", "kinds": ["village", "town", "castle"]},
	"mine": {"ware": "iron", "kinds": ["village", "town", "city", "castle"]},
}
const HOW_MANY := {"village": 1, "town": 2, "city": 3, "castle": 1}
const USES := {"village": 1.0, "town": 2.0, "city": 4.0, "castle": 1.5}
var carts_of := {"village": 0, "town": 1, "city": 2, "castle": 0}
const RADIUS := 4
const CART_SPEED := 10.0  # open-field tiles a day
const REACH := 3.0        # days one way
var load_size := 40.0
var least_gap := 6.0
const CARGO := 3          # wares a cart carries at once, each way
const LEVELS := ["None", "Short", "Enough", "Plenty"]
const FROM_DAYS := [0.0, 1.5, 5.0, 12.0]  # days of its needs in store, from which a ware is at each level
const PRICE := [1.8, 1.35, 1.0, 0.7]
const FULL := 20.0        # days of its needs a store holds at most

var worlds := 10
var days := 120
var presets: Array = ["small", "medium", "large", "frozen_north", "civilized", "wild_lands"]
var lost := 0.15
var made := 8.0
var home := 0.6
var one := ""


func _ready() -> void:
	Loc.set_language("en", false)
	for arg in OS.get_cmdline_user_args():
		var value := str(arg).get_slice("=", 1)
		match str(arg).get_slice("=", 0):
			"--worlds": worlds = maxi(1, int(value))
			"--days": days = maxi(40, int(value))
			"--presets": presets = Array(value.split(",", false))
			"--lost": lost = float(value)
			"--made": made = float(value)
			"--home": home = float(value)
			"--load": load_size = float(value)
			"--gap": least_gap = float(value)
			"--village-carts": carts_of["village"] = int(value)
			"--one": one = value
	if one != "":
		_print_one(one.get_slice(":", 0), int(one.get_slice(":", 1)))
	else:
		for p in presets:
			_run_preset(str(p))
	get_tree().quit()


func _world(preset: String, s: int) -> WorldState:
	var rng := RandomNumberGenerator.new()
	rng.seed = s
	var w := WorldState.new()
	w.generate(rng, WorldSettings.from_preset(preset))
	return w


# ------------------------------------------------------------------ attachments from the land

## What lies within RADIUS tiles of a settlement, as shares of those tiles, and how near the water is.
func _land(w: WorldState, t: Town) -> Dictionary:
	var out := {"grass": 0.0, "forest": 0.0, "hills": 0.0, "mountain": 0.0, "water": 0.0, "cold": 0.0, "dry": 0.0}
	var n := 0.0
	for dy in range(-RADIUS, RADIUS + 1):
		for dx in range(-RADIUS, RADIUS + 1):
			var c := t.cell + Vector2i(dx, dy)
			if dx * dx + dy * dy > RADIUS * RADIUS or not w.in_bounds(c):
				continue
			n += 1.0
			if w.river.has(c) or w.terrain_at(c) == WorldState.Terrain.WATER:
				out["water"] += 1.0
			else:
				match w.terrain_at(c):
					WorldState.Terrain.GRASS: out["grass"] += 1.0
					WorldState.Terrain.FOREST: out["forest"] += 1.0
					WorldState.Terrain.HILLS: out["hills"] += 1.0
					WorldState.Terrain.MOUNTAIN: out["mountain"] += 1.0
			match w.climate_at(c):
				WorldState.Climate.SNOW: out["cold"] += 1.0
				WorldState.Climate.DESERT: out["dry"] += 1.0
	for k in out:
		out[k] /= maxf(1.0, n)
	return out


## How well a site suits an attachment (0: it cannot be there).
func _suits(id: String, l: Dictionary) -> float:
	var mild: float = 1.0 - float(l["cold"]) - float(l["dry"])
	match id:
		"farms": return float(l["grass"]) * (0.25 + 0.75 * mild) if l["grass"] > 0.2 else 0.0
		"herds": return (float(l["grass"]) * 0.7 + float(l["hills"]) * 0.8) * (0.6 + 0.4 * mild)
		"fishery": return minf(1.0, float(l["water"]) * 5.0) if l["water"] > 0.03 else 0.0
		"herb_garden": return (float(l["forest"]) * 0.6 + float(l["grass"]) * 0.3) * mild
		"weavers": return 0.45 * (float(l["grass"]) + float(l["hills"]))
		"tannery": return 0.3 * (float(l["grass"]) + float(l["hills"])) + 0.5 * float(l["forest"])
		"woodcutters": return float(l["forest"]) * 1.1 if l["forest"] > 0.15 else 0.0
		"mine": return float(l["hills"]) * 1.2 + float(l["mountain"]) * 2.0 if l["hills"] + l["mountain"] > 0.08 else 0.0
	return 0.0


## Every settlement's attachments, {Town: [ids]}. First each ware gets the settlement that suits it best (as
## WorldState.assign_town_races does with the peoples), so none is missing where the land allows it; then each settlement
## fills its places with what suits it best, a ware already common in the world weighing less.
func _attach(w: WorldState) -> Dictionary:
	var out := {}
	var score := {}
	var count := {}
	for id in ATTACHMENTS:
		count[id] = 0
	for t in w.towns:
		out[t] = []
		var l := _land(w, t)
		score[t] = {}
		for id in ATTACHMENTS:
			score[t][id] = _suits(id, l) if (ATTACHMENTS[id]["kinds"] as Array).has(t.kind) else 0.0
	for id in ATTACHMENTS:
		var best: Town = null
		for t in w.towns:
			if out[t].size() < int(HOW_MANY[t.kind]) and score[t][id] > 0.0 and (best == null or score[t][id] > score[best][id]):
				best = t
		if best != null:
			out[best].append(id)
			count[id] += 1
	for place in 3:
		for t in w.towns:
			if place >= int(HOW_MANY[t.kind]) or out[t].size() > place:
				continue
			var pick := ""
			var pick_score := 0.0
			for id in ATTACHMENTS:
				if out[t].has(id):
					continue
				var v: float = score[t][id] / (1.0 + 0.25 * int(count[id]))
				if v > pick_score:
					pick_score = v
					pick = id
			if pick != "":
				out[t].append(pick)
				count[pick] += 1
	return out


# ------------------------------------------------------------------ the days

func _level(stock: float, use: float) -> int:
	var d := stock / use
	var out := 0
	for i in FROM_DAYS.size():
		if d >= float(FROM_DAYS[i]):
			out = i
	return out


## Days a cart takes between every two settlements, by road where there is one.
func _distances(w: WorldState) -> Dictionary:
	var out := {}
	for a in w.towns:
		for b in w.towns:
			if a.id >= b.id:
				continue
			var cost := 0.0
			var prev: Vector2 = w.cell_center(a.cell)
			for p in w.find_path(prev, b.cell):
				cost += prev.distance_to(p) / WorldState.TILE * w.travel_cost(w.world_to_cell(p))
				prev = p
			out[Vector2i(a.id, b.id)] = cost / CART_SPEED
			out[Vector2i(b.id, a.id)] = cost / CART_SPEED
	return out


## What a cart would take from one settlement to another: up to CARGO wares, those the two are furthest apart in.
func _cargo(stock: Dictionary, from: Town, to: Town) -> Array:
	var gaps: Array = []
	for ware in WARES:
		var gap: float = stock[from][ware] / USES[from.kind] - stock[to][ware] / USES[to.kind]
		if gap >= least_gap:
			gaps.append([gap, ware])
	gaps.sort_custom(func(a, b): return a[0] > b[0])
	return gaps.slice(0, CARGO).map(func(g): return g[1])


func _take(stock: Dictionary, from: Town, wares: Array) -> Dictionary:
	var out := {}
	for ware in wares:
		out[ware] = minf(load_size / wares.size(), stock[from][ware] * 0.5)
		stock[from][ware] -= out[ware]
	return out


## Runs the days; returns the levels' counts, the carts on the road, the best trades. "trade" false: nobody carts anything.
func _run(w: WorldState, at: Dictionary, dist: Dictionary, trade: bool, rng: RandomNumberGenerator) -> Dictionary:
	var stock := {}
	for t in w.towns:
		stock[t] = {}
		for ware in WARES:
			stock[t][ware] = USES[t.kind] * 8.0
	var carts: Array = []
	for t in w.towns:
		if trade:
			for i in int(carts_of[t.kind]):
				carts.append({"home": t, "to": null, "back": 0.0, "arrives": 0.0, "load": {}})
	var levels := [0, 0, 0, 0]
	var road := 0
	var counted := 0
	var changes := 0
	var last := {}
	var best_gap := 0.0
	var trips := 0
	for d in days:
		for t in w.towns:
			for ware in WARES:
				# Short of it, people make do with less: no more than what the place gives by itself. So a ware nobody brings
				# settles at Short, and None is what a sack, a burnt attachment or a long winter does.
				if stock[t][ware] / float(USES[t.kind]) >= float(FROM_DAYS[2]):
					stock[t][ware] -= float(USES[t.kind]) * (1.0 - home)
			for id in at[t]:
				stock[t][ATTACHMENTS[id]["ware"]] += made
			for ware in WARES:
				stock[t][ware] = clampf(stock[t][ware], 0.0, float(USES[t.kind]) * FULL)
		for c in carts:
			if c["to"] != null:
				var dest_now: Town = c["to"]
				if d >= float(c["arrives"]) and not c.get("turned", false):
					c["turned"] = true
					if c["robbed"] and c["robbed_out"]:
						c["load"] = {}  # nothing arrives, and nothing to buy the way back with
					else:
						for ware in c["load"]:
							stock[dest_now][ware] += c["load"][ware]
						c["load"] = _take(stock, dest_now, _cargo(stock, dest_now, c["home"]))
						if c["robbed"]:
							c["load"] = {}
				if d >= float(c["back"]):
					for ware in c["load"]:
						stock[c["home"]][ware] += c["load"][ware]
					c["load"] = {}
					c["to"] = null
					c["turned"] = false
				continue
			# The settlement where a round trip does the most good: the wares the two are furthest apart in, nearer first.
			var h: Town = c["home"]
			var dest: Town = null
			var best_v := 0.0
			for t in w.towns:
				if t == h or float(dist[Vector2i(h.id, t.id)]) > REACH:
					continue
				var v := 0.0
				for ware in _cargo(stock, h, t) + _cargo(stock, t, h):
					v += absf(stock[h][ware] / USES[h.kind] - stock[t][ware] / USES[t.kind])
				v /= 0.6 + float(dist[Vector2i(h.id, t.id)])
				if v > best_v:
					best_v = v
					dest = t
			if dest == null:
				continue
			var one_way: float = dist[Vector2i(h.id, dest.id)]
			trips += 1
			c["to"] = dest
			c["arrives"] = d + one_way
			c["back"] = d + one_way * 2.0
			c["robbed"] = rng.randf() < lost  # on the way out or on the way back, as likely
			c["robbed_out"] = rng.randf() < 0.5
			c["load"] = _take(stock, h, _cargo(stock, h, dest))
		if d < 30:
			continue
		counted += 1
		for c in carts:
			if c["to"] != null:
				road += 1
		for t in w.towns:
			for ware in WARES:
				var l := _level(stock[t][ware], USES[t.kind])
				levels[l] += 1
				var key := [t.id, ware]
				if last.has(key) and last[key] != l:
					changes += 1
				last[key] = l
		if d % 10 == 0:
			for ware in WARES:
				for a in w.towns:
					for b in w.towns:
						if a != b and float(dist[Vector2i(a.id, b.id)]) <= REACH:
							best_gap = maxf(best_gap, PRICE[_level(stock[b][ware], USES[b.kind])] / PRICE[_level(stock[a][ware], USES[a.kind])])
	return {"levels": levels, "road": float(road) / counted, "changes": float(changes) / counted / w.towns.size(), "best_gap": best_gap,
		"trips": float(trips) / days, "stock": stock}


func _share(levels: Array) -> String:
	var n := 0.0
	for v in levels:
		n += v
	return " ".join(range(4).map(func(i): return "%s %2d%%" % [LEVELS[i], roundi(100.0 * levels[i] / n)]))


func _run_preset(preset: String) -> void:
	var count := {}
	var missing := {}
	for id in ATTACHMENTS:
		count[id] = 0
		missing[id] = 0
	var with_carts := [0, 0, 0, 0]
	var without := [0, 0, 0, 0]
	var road := 0.0
	var changes := 0.0
	var settlements := 0
	var near := 0.0
	var gap := 0.0
	var trips := 0.0
	for s in range(1, worlds + 1):
		var w := _world(preset, s)
		var at := _attach(w)
		var dist := _distances(w)
		settlements += w.towns.size()
		for id in ATTACHMENTS:
			var n := 0
			for t in w.towns:
				n += 1 if at[t].has(id) else 0
			count[id] += n
			missing[id] += 1 if n == 0 else 0
		for a in w.towns:
			var d := INF
			for b in w.towns:
				if a != b:
					d = minf(d, dist[Vector2i(a.id, b.id)])
			near += d
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		var r := _run(w, at, dist, true, rng)
		var r0 := _run(w, at, dist, false, rng)
		for i in 4:
			with_carts[i] += r["levels"][i]
			without[i] += r0["levels"][i]
		road += r["road"]
		changes += r["changes"]
		trips += r["trips"]
		gap = maxf(gap, r["best_gap"])
	print("== %s: %d worlds, %.1f settlements each, the nearest neighbour %.1f cart days away" % [preset, worlds, float(settlements) / worlds, near / settlements])
	print("   attachments a world: " + ", ".join(ATTACHMENTS.keys().map(func(id): return "%s %.1f%s" % [id, float(count[id]) / worlds,
		" (none in %d)" % missing[id] if missing[id] > 0 else ""])))
	print("   no carts:   " + _share(without))
	print("   with carts: " + _share(with_carts))
	print("   on the road at a time %.1f, trips a day %.1f, level changes a settlement a day %.2f, widest price ratio within reach %.2f" % [
		road / worlds, trips / worlds, changes / worlds, gap])


func _print_one(preset: String, s: int) -> void:
	var w := _world(preset, s)
	var at := _attach(w)
	var rng := RandomNumberGenerator.new()
	rng.seed = s
	var r := _run(w, at, _distances(w), true, rng)
	for t in w.towns:
		var parts: Array = []
		for ware in WARES:
			parts.append("%s %s" % [ware, LEVELS[_level(r["stock"][t][ware], USES[t.kind])]])
		print("%-22s %-8s %-16s %-28s %s" % [t.display_name, t.kind, WorldState.region_name(t.region), ", ".join(at[t]), ", ".join(parts)])
