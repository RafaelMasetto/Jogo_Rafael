extends Node
## Step 32 (docs/trade.md): settlements' attachments and trade (Trade, the game's own code), tried on generated worlds. For
## each preset it makes some worlds and runs their days, and prints: how many attachments a world has for each ware, the
## worlds where a ware is made nowhere, how many varieties repeat; how often a ware is None, Short, Enough or Plenty, with
## the carts and with none; the carts on the road at a time; how often the levels change; the widest price ratio between two
## places a cart's reach apart; and the slowest day and world, in milliseconds.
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
				Trade._make_and_use(t)
				for ware in Trade.WARES:
					t.stores[ware] = clampf(t.stores[ware], 0.0, Trade.MOST_DAYS)
					if d >= WARM_UP:
						without[Trade.level(t, ware)] += 1
		for t in w.towns:
			Trade.first_stores(t)
		var last := {}
		for d in range(1, days + 1):
			var t1 := Time.get_ticks_msec()
			Trade.daily(w, d)
			slowest = maxi(slowest, Time.get_ticks_msec() - t1)
			if d <= WARM_UP:
				continue
			road += w.carts.filter(func(c): return c["to"] >= 0).size()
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


func _print_one(preset: String, s: int) -> void:
	var w := _world(preset, s)
	Trade.run_in(w, 1)
	for t in w.towns:
		print("%-20s %-8s %-15s %-10s %-62s %s" % [t.display_name, t.kind, WorldNames.region_key(t.region), t.favored_race,
			", ".join(t.attachments.map(func(a): return "%s (%s, %d tiles)" % [Attachments.place_name(a["id"]), Attachments.ware_of(a["id"]),
			roundi(Vector2(a["cell"]).distance_to(Vector2(t.cell)))])),
			" ".join(Trade.WARES.map(func(x): return "%s:%s" % [x, Trade.LEVEL_NAMES[Trade.level(t, x)]]))])
