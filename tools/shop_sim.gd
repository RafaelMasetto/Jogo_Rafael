extends Node
## Step 42b: what a company finds for sale as it goes about, to weigh the arms shops against the markets of before (docs/facilities.md). In each world it
## walks for some days from settlement to settlement, a visit every few days, always to the nearest it has not seen for a while, and counts the gear laid out
## for it by grade: the pieces offered, the day of the first weapon and the first body armor of each grade, and in how many worlds there was any.
##
## Usage (from the project folder; a few seconds a world; its saves go to user://saves_shop):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tools/shop_sim.tscn -- [--worlds=8] [--days=90] [--every=3]

const GRADES := ["quality", "professional", "masterwork"]
const MARKS := [20, 60, 90]


func _ready() -> void:
	SaveSystem.save_dir = "user://saves_shop"
	Loc.set_language("en", false)
	var worlds := 8
	var days := 90
	var every := 3
	for arg in OS.get_cmdline_user_args():
		var value := int(str(arg).get_slice("=", 1))
		match str(arg).get_slice("=", 0):
			"--worlds": worlds = value
			"--days": days = value
			"--every": every = value
	var offered := {}  # [mark, grade] -> pieces
	var first := {}  # [grade, "weapon" or "body"] -> the days
	for mark in MARKS:
		for g in GRADES:
			offered[[mark, g]] = 0
	for w in worlds:
		Game.debug_seed = 100 + w
		Game.new_campaign()
		var town: Town = Game.world.towns[0]
		var last := {}
		var firsts := {}
		for day in range(1, days + 1, every):
			Game.time_days = float(day)
			var next: Town = null
			for t in Game.world.towns:
				if t != town and day - int(last.get(t.id, -100)) >= 12 and (next == null or Vector2(t.cell - town.cell).length() < Vector2(next.cell - town.cell).length()):
					next = t
			if day > 1 and next != null:
				town = next
			last[town.id] = day
			Game.visit_town(town)
			var laid: Array = town.market.duplicate()
			if "shops" in town:
				for id in town.shops:
					laid.append_array(town.shops[id]["stock"])
			for id in laid:
				var g := GameData.item_grade(str(id))
				if not GRADES.has(g):
					continue
				for mark in MARKS:
					if day <= mark:
						offered[[mark, g]] += 1
				var what := "weapon" if GameData.item_slot(id) == "right_hand" else "body" if GameData.item_slot(id) == "chest" else ""
				if what != "" and not firsts.has([g, what]):
					firsts[[g, what]] = day
		for key in firsts:
			first.get_or_add(key, []).append(firsts[key])
	print("SHOPS: %d worlds, a visit every %d days" % [worlds, every])
	for g in GRADES:
		var line := "  %-13s offered by day 20: %4.1f, 60: %5.1f, 90: %5.1f" % [g, float(offered[[20, g]]) / worlds, float(offered[[60, g]]) / worlds, float(offered[[90, g]]) / worlds]
		for what in ["weapon", "body"]:
			var found: Array = first.get([g, what], [])
			found.sort()
			line += " | first %s: day %s (%d of %d worlds)" % [what, str(found[found.size() / 2]) if not found.is_empty() else "-", found.size(), worlds]
		print(line)
	get_tree().quit()
