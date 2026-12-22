extends Node
## Step 32 (docs/trade.md): settlements' attachments and trade (Trade, the game's own code), tried on generated worlds. For
## each preset it makes some worlds and runs their days, and prints: how many attachments a world has for each ware, the
## worlds where a ware is made nowhere, how many varieties repeat; how often a ware is None, Short, Enough or Plenty, with
## the carts and with none; the carts on the road at a time; how often the levels change; the widest price ratio between two
## places a cart's reach apart; the slowest day and world, in milliseconds; and (step 32b) how the carts fare among the
## world's own warbands, which roam and grow as in a campaign, one of them falling every third day (any of them, as if to a
## company that never looks at the carts): how many trips, how many carts
## were attacked, robbed and saved by their guards; (32c) how often an
## attachment is burnt or taken, how many are so at a time, how many settlements ask for goods; (32e) for each season the days went
## through (`--days=240` for a year), the prices of food and of the rest against the usual.
##
## Usage (from the project folder; about ten seconds a preset at 8 worlds; presets can run side by side, nothing is saved):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tools/trade_sim.tscn -- [--worlds=8]
##       [--days=120] [--presets=small,medium,large] [--one=medium:1]
## --one=PRESET:SEED prints one world, settlement by settlement.

const WARM_UP := 30

var worlds := 8
var days := 120
var presets: Array = WorldSettings.PRESET_ORDER.duplicate()
var one := ""


func _ready() -> void:
	Loc.set_language("en", false)
	for arg in OS.get_cmdline_user_args():
		var value := str(arg).get_slice("=", 1)
		match str(arg).get_slice("=", 0):
			"--worlds": worlds = maxi(1, int(value))
			"--days": days = maxi(WARM_UP + 1, int(value))
			"--presets": presets = Array(value.split(",", false))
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


func _share(levels: Array) -> String:
	var n := 0.0
	for v in levels:
		n += v
	return " ".join(range(4).map(func(i): return "%s %2d%%" % [Trade.LEVEL_NAMES[i], roundi(100.0 * levels[i] / n)]))


func _run_preset(preset: String) -> void:
	var made := {}
	var missing := {}
	for ware in Trade.WARES:
		made[ware] = 0
		missing[ware] = 0
	var with_carts := [0, 0, 0, 0]
	var without := [0, 0, 0, 0]
	var settlements := 0
	var places := 0
	var repeats := 0
	var own := 0
	var road := 0
	var changes := 0
	var by_season := {}  # season -> [the food's price factors added up, how many, the other wares', how many, Nones, asking]
	var states := {"burnt": 0, "held": 0}
	var bringing := 0
	var fate := {"burning": 0, "burnt": 0, "held": 0, "attacked": 0, "robbed": 0, "driven_off": 0}
	var trips := 0
	var bands := 0
	var gap := 0.0
	var slowest := 0
	var assign_ms := 0
	for s in range(1, worlds + 1):
		var w := _world(preset, s)
		var t0 := Time.get_ticks_msec()
		Trade.assign(w)
		assign_ms = maxi(assign_ms, Time.get_ticks_msec() - t0)
		settlements += w.towns.size()
		var used := {}
		for ware in Trade.WARES:
			var n := w.towns.filter(func(t): return Trade.makes(t, ware)).size()
			made[ware] += n
			missing[ware] += 1 if n == 0 else 0
		for t in w.towns:
			for a in t.attachments:
				places += 1
				repeats += 1 if used.has(a["id"]) else 0
				own += 1 if Attachments.PLACES[a["id"]].has("race") else 0
				used[a["id"]] = true
		for d in days:  # nobody carts anything
			for t in w.towns:
				Trade._make_and_use(t, null, d + 1)
				for ware in Trade.WARES:
					t.stores[ware] = clampf(t.stores[ware], 0.0, Trade.MOST_DAYS)
					if d >= WARM_UP:
						without[Trade.level(t, ware)] += 1
		for t in w.towns:
			Trade.first_stores(t)
		var last := {}
		for d in range(1, days + 1):
			var t1 := Time.get_ticks_msec()
			var resting := w.carts.filter(func(c): return c.dest < 0)
			Trade.daily(w, d)
			trips += resting.filter(func(c): return c.dest >= 0).size() if d > WARM_UP else 0
			_roam(w, d)
			slowest = maxi(slowest, Time.get_ticks_msec() - t1)
			for n in w.cart_news:
				fate[n["what"]] += 1 if d > WARM_UP else 0
			w.cart_news.clear()
			if d <= WARM_UP:
				continue
			bands += w.parties.size()
			var part: Array = by_season.get_or_add(Seasons.season(d), [0.0, 0, 0.0, 0, 0, 0])
			for t in w.towns:
				part[5] += mini(1, Trade.wanted(t, d).size())
				for ware in Trade.WARES:
					var at := 0 if Trade.FOOD_WARES.has(ware) else 2
					part[at] += Trade.price_factor(t, ware)
					part[at + 1] += 1
					part[4] += 1 if Trade.level(t, ware) == Trade.Level.NONE else 0
				bringing += mini(1, Trade.wanted(t, d).size())
				for a in t.attachments:
					var state := Trade.place_state(w, a, d)
					if states.has(state):
						states[state] += 1
			road += w.carts.filter(func(c): return c.on_road()).size()
			for t in w.towns:
				for ware in Trade.WARES:
					var l := Trade.level(t, ware)
					with_carts[l] += 1
					var key := [t.id, ware]
					changes += 1 if last.has(key) and last[key] != l else 0
					last[key] = l
			if d % 10 == 0:
				for a in w.towns:
					for b in w.towns:
						if a != b and Trade.cart_days(w, a, b) <= Trade.CART_REACH:
							for ware in Trade.WARES:
								gap = maxf(gap, Trade.price_factor(b, ware) / Trade.price_factor(a, ware))
	var counted := float((days - WARM_UP) * worlds)
	print("== %s: %d worlds, %.1f settlements each" % [preset, worlds, float(settlements) / worlds])
	print("   places that make it, a world: " + ", ".join(Trade.WARES.map(func(x): return "%s %.1f%s" % [x, float(made[x]) / worlds,
		" (none in %d)" % missing[x] if missing[x] > 0 else ""])))
	print("   attachments a world %.1f, %d%% a people's own, %d%% seen before in their world" % [float(places) / worlds,
		roundi(100.0 * own / places), roundi(100.0 * repeats / places)])
	print("   no carts:   " + _share(without))
	print("   with carts: " + _share(with_carts))
	print("   carts on the road %.1f, level changes a settlement a day %.2f, widest price ratio within reach %.2f, assign %d ms, slowest day %d ms" % [
		road / counted, float(changes) / counted / (float(settlements) / worlds), gap, assign_ms, slowest])
	print("   warbands %.1f; trips a day %.2f; attacked %.1f in a hundred trips, robbed %.1f, driven off %.1f" % [bands / counted, trips / counted,
		100.0 * fate["attacked"] / maxi(1, trips), 100.0 * fate["robbed"] / maxi(1, trips), 100.0 * fate["driven_off"] / maxi(1, trips)])
	print("   attachments (32c): a fire every %.1f days, one taken every %.1f; burnt %.2f and held %.2f at a time; settlements asking for goods %.1f%%" % [
		counted / maxi(1, fate["burnt"]), counted / maxi(1, fate["held"]), states["burnt"] / counted, states["held"] / counted,
		100.0 * bringing / counted / (float(settlements) / worlds)])
	for season in by_season:  # step 32e
		var p: Array = by_season[season]
		print("   %-7s food x%.2f, the rest x%.2f, none of a ware %.1f%%, settlements asking for goods %.1f%%" % [Seasons.NAMES[season], p[0] / p[1],
			p[2] / p[3], 100.0 * p[4] / (p[1] + p[3]), 100.0 * p[5] * Trade.WARES.size() / (p[1] + p[3])])

## A day of the map: the carts and the warbands move, and new bands come, with the company far away.
const STEPS := 40
## A band falls every so many days, as to a company: else the first weak ones would fill the map for good.
const BEATEN_EVERY := 3
var _dice := RandomNumberGenerator.new()


func _roam(w: WorldState, d: int) -> void:
	for i in STEPS:
		var now := d + float(i) / STEPS
		Trade.move_carts(w, 1.0 / STEPS, d)
		for p in w.parties:
			p.update(1.0 / STEPS, w, Vector2(-9999, -9999), false, _dice, 1.0, now)
	if d % BEATEN_EVERY == 0 and not w.parties.is_empty():
		w.remove_party(w.parties[_dice.randi() % w.parties.size()].id)
	w.update_spawns(float(d), _dice, 0)


func _print_one(preset: String, s: int) -> void:
	var w := _world(preset, s)
	Trade.run_in(w, 1)
	for t in w.towns:
		print("%-20s %-8s %-15s %-10s %-62s %s" % [t.display_name, t.kind, WorldNames.region_key(t.region), t.favored_race,
			", ".join(t.attachments.map(func(a): return "%s (%s, %d tiles)" % [Attachments.place_name(a["id"]), Attachments.ware_of(a["id"]),
			roundi(Vector2(a["cell"]).distance_to(Vector2(t.cell)))])),
			" ".join(Trade.WARES.map(func(x): return "%s:%s" % [x, Trade.LEVEL_NAMES[Trade.level(t, x)]]))])
