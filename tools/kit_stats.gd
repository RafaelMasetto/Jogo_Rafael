extends SceneTree
## Average stats of every kit's fighter (step 13a: rolled in ranges and grown to a level), next to the fixed
## numbers the kits had before step 13a, so the enemies' strength can be compared and tuned (step 13d).
## Each cell is "average (difference from before)"; the last column is the average level. With --skills it lists
## instead how many of each kit know each skill (step 13b), the most common first. With --fatigue (step 19e) it lists
## each kit's Endurance, its gear's fatigue, the pool left, the plain blow's cost, how many blows a fresh pool holds
## and how many come back each turn (the turn's breath over the blow), and the share of the kit with the pool at the
## floor (GameData.MIN_FATIGUE_POOL).
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/kit_stats.gd -- [--rolls=400] [--kits=raider,orc_warlord] [--skills | --fatigue]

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
	var show_fatigue := false
	for arg in OS.get_cmdline_user_args():
		if arg == "--skills":
			show_skills = true
		elif arg == "--fatigue":
			show_fatigue = true
		elif arg.begins_with("--rolls="):
			rolls = maxi(1, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--kits="):
			only = Array(arg.get_slice("=", 1).split(",", false))
	var rng := RandomNumberGenerator.new()
	rng.seed = 13
	var head := "%-20s" % "kit"
	for h in HEADS:
		head += "%14s" % h
	if show_fatigue:
		print("%-20s%8s%8s%8s%8s%10s%10s%8s" % ["kit", "End", "gear", "pool", "blow", "fresh", "a turn", "floor"])
	else:
		print(head + "   level")
	for kit_id in GameData.KITS:
		if not only.is_empty() and not only.has(kit_id):
			continue
		var sums := {}
		var levels := 0.0
		var known := {}
		var tires := {"End": 0.0, "gear": 0.0, "pool": 0.0, "blow": 0.0, "fresh": 0.0, "turn": 0.0, "floor": 0}
		for i in rolls:
			var m := Combatant.create(kit_id, rng, true, GameData.kit_race(kit_id))
			# (The undead and objects never tire: no fatigue numbers for them, but their stats count. Skipping them whole left
			# their sums empty, and the tool stopped on an error and hung, from step 19e to 20a-3.)
			if not m.never_tires() and not m.is_object():
				tires["End"] += m.endurance
				tires["gear"] += m.fatigue_penalty()
				tires["pool"] += m.max_fatigue()
				tires["blow"] += m.blow_fatigue()
				tires["fresh"] += float(m.max_fatigue()) / m.blow_fatigue()
				tires["turn"] += float(m.turn_fatigue_recovery()) / m.blow_fatigue()
				if m.endurance - m.fatigue_penalty() <= GameData.MIN_FATIGUE_POOL:
					tires["floor"] += 1
			# Traits and skills change stats too: count them, as a battle would meet them.
			for stat in STATS:
				sums[stat] = float(sums.get(stat, 0.0)) + float(m.get(stat))
			levels += m.level
			for id in m.skills:
				known[id] = int(known.get(id, 0)) + 1
		if show_fatigue:
			if tires["End"] == 0.0:
				print("%-20s  never tires" % kit_id)
			else:
				print("%-20s%8.0f%8.1f%8.0f%8.1f%10.1f%10.2f%7.0f%%" % [kit_id, tires["End"] / rolls, tires["gear"] / rolls,
					tires["pool"] / rolls, tires["blow"] / rolls, tires["fresh"] / rolls, tires["turn"] / rolls,
					100.0 * tires["floor"] / rolls])
			continue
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
