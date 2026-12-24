extends Node
## Step 42e: how settlements' wealth moves (Fortunes, the game's own code) on generated worlds with the world's own carts and warbands, and with a company or without one.
## For each world, a line: steps up and down, places built, opened again and shut, and the words of wealth on the first and the last day; then the sums.
##
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tools/fortune_sim.tscn -- [--worlds=6] [--days=120] [--preset=medium] [--contracts=0]
##
## --contracts=N: a company does a contract every N days for one of the three settlements nearest to where the campaign begins (0: no company).

const STEPS := 20

var _dice := RandomNumberGenerator.new()


func _ready() -> void:
	Loc.set_language("en", false)
	var want := {"--worlds": "6", "--days": "120", "--preset": "medium", "--contracts": "0"}
	for arg in OS.get_cmdline_user_args():
		want[str(arg).get_slice("=", 0)] = str(arg).get_slice("=", 1)
	var days := int(want["--days"])
	var sum := {"up": 0, "down": 0, "towns": 0, "shut": 0, "built": 0, "again": 0, "near_up": 0}
	var why := {}
	var usual := {}  # kind -> [points noted in a look, how many looks, their squares]: what a settlement gets by itself, for Fortunes.KEEP
	for s in range(1, int(want["--worlds"]) + 1):
		var rng := RandomNumberGenerator.new()
		rng.seed = s
		_dice.seed = s
		var w := WorldState.new()
		w.generate(rng, WorldSettings.from_preset(str(want["--preset"])))
		Trade.run_in(w, 1)
		Fortunes.begin(w)
		var near := w.towns.duplicate()
		near.sort_custom(func(a, b): return Vector2(a.cell - w.towns[0].cell).length() < Vector2(b.cell - w.towns[0].cell).length())
		near = near.slice(0, 3)
		var first := [0, 0, 0, 0]
		for t in w.towns:
			first[t.wealth] += 1
		var n := {"up": 0, "down": 0, "shut": 0, "built": 0, "again": 0, "near_up": 0}
		for d in range(1, days + 1):
			for i in STEPS:
				Trade.move_carts(w, 1.0 / STEPS, d)
				for p in w.parties:
					p.update(1.0 / STEPS, w, Vector2(-9999, -9999), false, _dice, 1.0, d + float(i) / STEPS)
			if d % 3 == 0 and not w.parties.is_empty():
				w.remove_party(w.parties[_dice.randi() % w.parties.size()].id)
			w.update_spawns(float(d), _dice, 0)
			for t in w.towns:
				if d - t.fortune_day >= Fortunes.LOOK_DAYS and d > Fortunes.LOOK_DAYS:
					var part: Array = usual.get_or_add(t.kind, [0.0, 0, 0.0])
					var p := Fortunes.points(t) - float(t.fortune.get("contract", 0.0)) - float(t.fortune.get("left", 0.0))
					part[0] += p
					part[1] += 1
					part[2] += p * p
			var was := w.towns.map(func(t): return [t.wealth, t.shut.size(), t.works.size(), t.fortune.duplicate()])
			Trade.daily(w, d)
			if int(want["--contracts"]) > 0 and d % int(want["--contracts"]) == 0:
				Fortunes.note(near[_dice.randi() % near.size()], "contract")
			Fortunes.daily(w, d)
			w.cart_news.clear()
			for i in w.towns.size():
				var t: Town = w.towns[i]
				if t.wealth != was[i][0]:
					n["up" if t.wealth > was[i][0] else "down"] += 1
					n["near_up"] += 1 if near.has(t) and t.wealth > was[i][0] else 0
					for k in was[i][3]:
						why[k] = float(why.get(k, 0.0)) + absf(was[i][3][k])
				n["shut"] += maxi(0, t.shut.size() - was[i][1])
				for x in t.works.slice(was[i][2]):
					n["again" if x["again"] else "built"] += 1
		var last := [0, 0, 0, 0]
		for t in w.towns:
			last[t.wealth] += 1
		sum["towns"] += w.towns.size()
		for k in n:
			sum[k] += n[k]
		print("world %d (%d settlements): %s; wealth %s -> %s" % [s, w.towns.size(), n, first, last])
	print("TOTAL in %d days: %s; a step a settlement every %.0f days" % [days, sum, float(days) * sum["towns"] / maxi(1, sum["up"] + sum["down"])])
	print("  what moved them: %s" % ", ".join(why.keys().map(func(k): return "%s %.0f" % [k, why[k]])))
	for kind in usual:
		var part: Array = usual[kind]
		var mean: float = part[0] / part[1]
		print("  %s: %.2f points a look by itself, give or take %.2f" % [kind, mean, sqrt(maxf(0.0, part[2] / part[1] - mean * mean))])
	get_tree().quit()
