extends SceneTree
## Step 23e-5: what a won battle leaves, warband by warband, to weigh the late gear's prices against a late campaign's
## income. For each faction and strength it builds many warbands the way a battle does (GameData.roll_army,
## Combatant.create at the tier, Battle.GEAR_UPGRADE_CHANCE, twice for the legendary) and adds up, on average:
## - gold: the kits' "loot" (Game._roll_gold_loot: base + up to half more);
## - items: each slot's piece at Battle.ITEM_DROP_CHANCE, sold at GameData.sell_price, worn as Game.stash_loot wears it
##   (Game.LOOT_WEAR, priced as Game.sell_price does), at a plain market (price factor 1);
## - the late pieces among them ("late"): how many a battle, what they sell for, and what they would cost to buy.
## Named pieces (step 23c) and the basic legs and feet are left out, as the battle leaves them out.
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/loot_stats.gd -- [--rolls=300] [--tiers=3,4,5] [--factions=bandits,orcs]

const DROP := {"right_hand": 0.2, "chest": 0.1, "head": 0.1, "left_hand": 0.15, "legs": 0.1, "feet": 0.1, "accessory": 0.25}  # Battle.ITEM_DROP_CHANCE
const UPGRADE := [0.0, 0.2, 0.4, 0.6, 0.75, 0.9]  # Battle.GEAR_UPGRADE_CHANCE
const LOOT_WEAR := Vector2(0.2, 0.7)  # Game.LOOT_WEAR (a --script run has no autoloads to read them from)
const WORN_SELL_LEAST := 0.2  # Game.WORN_SELL_LEAST


func _init() -> void:
	var rolls := 300
	var tiers: Array = [3, 4, 5]
	var factions: Array = ["bandits", "orcs", "goblins", "undead"]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--rolls="):
			rolls = maxi(1, int(arg.get_slice("=", 1)))
		elif arg.begins_with("--tiers="):
			tiers = Array(arg.get_slice("=", 1).split(",", false)).map(func(s): return int(s))
		elif arg.begins_with("--factions="):
			factions = Array(arg.get_slice("=", 1).split(",", false))
	# A looted piece loses LOOT_WEAR of its points, evenly; Game.sell_price pays WORN_SELL_LEAST and the rest by what is left.
	var wear_mid := (LOOT_WEAR.x + LOOT_WEAR.y) / 2.0
	var worn_share := WORN_SELL_LEAST + (1.0 - WORN_SELL_LEAST) * (1.0 - wear_mid)
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	print("%-10s %4s %6s %7s %7s %7s %7s %9s" % ["faction", "tier", "people", "gold", "items", "late", "late $", "late buy"])
	for faction in factions:
		for tier in tiers:
			var people := 0.0
			var gold := 0.0
			var items := 0.0
			var late_n := 0.0
			var late_sell := 0.0
			var late_buy := 0.0
			for r in rolls:
				var army: Array = GameData.roll_army(faction, tier, rng)
				people += army.size()
				for kit_id in army:
					var base := int(GameData.KITS[kit_id].get("loot", 15))
					gold += base + base * 0.25
					var c := Combatant.create(kit_id, rng, true, GameData.kit_race(kit_id), tier)
					c.upgrade_gear(rng, UPGRADE[clampi(tier, 0, UPGRADE.size() - 1)])
					if tier >= GameData.MAX_TIER:
						c.upgrade_gear(rng, UPGRADE[GameData.MAX_TIER])
					for slot in DROP:
						var id := c.gear(slot)
						if id == "" or GameData.is_natural(id) or GameData.is_basic(id) or GameData.is_unique(id):
							continue
						var share := worn_share if GameData.item_points(id) > 0 else 1.0
						var value := float(DROP[slot]) * GameData.sell_price(id) * share
						items += value
						if GameData.is_late(id):
							late_n += float(DROP[slot])
							late_sell += value
							late_buy += float(DROP[slot]) * int(GameData.item(id).get("price", 0))
			print("%-10s %4d %6.1f %7.0f %7.0f %7.2f %7.0f %9.0f" % [faction, tier, people / rolls, gold / rolls, items / rolls,
				late_n / rolls, late_sell / rolls, late_buy / rolls])
	quit(0)
