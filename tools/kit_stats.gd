extends SceneTree
## Average stats of every kit's fighter (step 13a: rolled in ranges and grown to a level), next to the fixed
## numbers the kits had before step 13a, so the enemies' strength can be compared and tuned (step 13d).
## Each cell is "average (difference from before)"; the last column is the average level. With --skills it lists
## instead how many of each kit know each skill (step 13b), the most common first.
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/kit_stats.gd -- [--rolls=400] [--kits=raider,orc_warlord] [--skills]

const STATS := ["max_hp", "melee_skill", "ranged_skill", "melee_defense", "ranged_defense", "initiative", "resolve"]
const HEADS := ["HP", "Att", "Aim", "Def", "RDef", "Ini", "Res"]

## The kits' fixed stats before step 13a (Health, Attack, Aim, Defense, Ranged Def., Initiative, Resolve).
const BEFORE := {
	"swordsman": [42, 65, 25, 15, 10, 111, 45], "spearman": [38, 60, 25, 10, 10, 99, 40],
	"archer": [32, 40, 65, 5, 15, 110, 35], "raider": [34, 55, 20, 10, 5, 98, 35],
	"raider_archer": [28, 35, 55, 5, 10, 105, 30], "raider_chief": [55, 65, 20, 15, 15, 103, 50],
	"militia": [32, 50, 20, 5, 5, 96, 35], "militia_archer": [28, 30, 50, 5, 10, 100, 30],
	"man_at_arms": [44, 62, 25, 15, 10, 113, 50], "caravan_guard": [38, 58, 25, 10, 10, 106, 45],
	"merchant": [28, 30, 20, 5, 5, 95, 30], "noble": [34, 52, 25, 10, 5, 108, 50],
	"priest": [30, 35, 15, 5, 5, 95, 65], "reeve": [32, 42, 20, 5, 5, 96, 45],
	"cargo_wagon": [80, 0, 0, 0, 10, 0, 100],
	"orc_warrior": [48, 60, 15, 5, 5, 95, 50], "orc_archer": [40, 45, 50, 5, 5, 98, 40],
	"orc_warlord": [66, 70, 15, 10, 10, 104, 65],
	"goblin_skirmisher": [24, 50, 30, 15, 15, 118, 25], "goblin_archer": [20, 30, 55, 10, 15, 120, 20],
	"goblin_boss": [38, 60, 30, 15, 15, 115, 45],
	"skeleton": [28, 50, 10, 10, 25, 88, 100], "draugr": [50, 62, 15, 10, 10, 92, 100],
	"draugr_lord": [70, 70, 15, 15, 15, 98, 100],
	"wolf": [30, 55, 0, 15, 15, 125, 40], "warg": [56, 65, 0, 15, 10, 118, 60],
	"giant_spider": [40, 58, 0, 10, 10, 108, 50], "spider_broodmother": [76, 66, 0, 10, 5, 100, 80],
}


func _init() -> void:
	var rolls := 400
	var only: Array = []
	var show_skills := false
	for arg in OS.get_cmdline_user_args():
		if arg == "--skills":
			show_skills = true
		elif arg.begins_with("--rolls="):
			rolls = maxi(1, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--kits="):
			only = Array(arg.get_slice("=", 1).split(",", false))
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	var head := "%-20s" % "kit"
	for h in HEADS:
		head += "%14s" % h
	print(head + "   level")
	for kit_id in GameData.KITS:
		if not only.is_empty() and not only.has(kit_id):
			continue
		var sums := {}
		var levels := 0.0
		var known := {}
		for i in rolls:
			var m := Combatant.create(kit_id, rng, true, GameData.kit_race(kit_id))
			# Traits and skills change stats too: count them, as a battle would meet them.
			for stat in STATS:
				sums[stat] = float(sums.get(stat, 0.0)) + float(m.get(stat))
			levels += m.level
			for id in m.skills:
				known[id] = int(known.get(id, 0)) + 1
		if show_skills:
			# How many of them know each skill (step 13b), the most common first.
			var ids: Array = known.keys()
			ids.sort_custom(func(a, b): return known[a] > known[b])
			print("%-20s %s" % [kit_id, ", ".join(ids.slice(0, 8).map(func(id): return "%s %d%%" % [id, roundi(100.0 * known[id] / rolls)]))])
			continue
		var line := "%-20s" % kit_id
		var before: Array = BEFORE.get(kit_id, [])
		for s in STATS.size():
			var avg: float = sums[STATS[s]] / rolls
			var cell := "%.0f" % avg
			if s < before.size():
				cell += " (%+.0f)" % (avg - float(before[s]))
			line += "%14s" % cell
		print(line + "   %.1f" % (levels / rolls))
	quit()
