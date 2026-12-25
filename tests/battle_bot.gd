extends RefCounted
## Step 40c: plays the company's side of a real battle by orders (Battle.give_order), as a player would, choosing by dice of
## its own: blows, walks, every kind of action, waiting, the bag. For the co-op tests (tests/coop_test.gd) and the check between two PCs
## (tests/coop_check.gd): what matters is that every kind of order is given, not that it is played well.

const BATTLE_SCENE := preload("res://scenes/battle.tscn")

## The battles played: Game's tester options for each. Every people, every way a battle begins, and one on a larger board.
const BATTLES := {
	"bandits": {"debug_enemy_faction": "bandits", "debug_enemy_tier": 2},
	"orcs": {"debug_enemy_faction": "orcs", "debug_enemy_tier": 3, "debug_company_level": 6, "debug_company_gear": 2},
	"goblins": {"debug_enemy_faction": "goblins", "debug_enemy_tier": 3, "debug_company_level": 5, "debug_company_gear": 1},
	"undead": {"debug_enemy_faction": "undead", "debug_enemy_tier": 3, "debug_company_level": 6, "debug_company_gear": 2, "debug_battle_hour": 23},
	"wolves": {"debug_enemy_faction": "wolves", "debug_enemy_tier": 2, "debug_company_level": 4, "debug_battle_climate": "snow"},
	"spiders": {"debug_enemy_faction": "spiders", "debug_enemy_tier": 3, "debug_company_level": 5, "debug_battle_terrain": "forest"},
	"boars": {"debug_enemy_faction": "boars", "debug_enemy_tier": 2, "debug_company_level": 4},
	"ants": {"debug_enemy_faction": "ants", "debug_enemy_tier": 3, "debug_company_level": 6, "debug_company_gear": 2, "debug_battle_climate": "desert"},
	"ambushed": {"debug_enemy_faction": "goblins", "debug_enemy_tier": 1, "debug_ambush": true, "debug_battle_terrain": "forest"},
	"laid": {"debug_enemy_faction": "bandits", "debug_enemy_tier": 1, "debug_laid": true, "debug_battle_terrain": "forest"},
	"bridge": {"debug_chudo": 3, "debug_company_size": 12, "debug_company_level": 8, "debug_company_gear": 3},  # step 46a; 46c: the third night, half of them asleep
	"asleep": {"debug_enemy_faction": "bandits", "debug_enemy_tier": 1, "debug_camp": "asleep", "debug_battle_hour": 23, "debug_battle_terrain": "forest"},
	"lair": {"debug_enemy_faction": "undead", "debug_enemy_tier": 1, "debug_camp": "lair", "debug_battle_hour": 23, "debug_battle_terrain": "lair"},
	"allies": {"debug_enemy_faction": "bandits", "debug_enemy_tier": 2, "debug_allies": ["militia", "militia", "militia_archer"], "debug_vip": true},
	"large": {"debug_enemy_faction": "bandits", "debug_enemy_tier": 2, "debug_company_size": 16, "debug_band_size": "even", "debug_company_level": 5},  # step 44b: a larger board
	"animals": {"debug_enemy_faction": "bandits", "debug_enemy_tier": 2, "debug_company_level": 4, "debug_pets": ["war_dog", "bull_mastiff", "war_dog"]},  # step 43a
	"tamed": {"debug_enemy_faction": "wolves", "debug_enemy_tier": 1, "debug_company_level": 4, "debug_pets": ["tame_wolf", "tame_spider:7:silk_bandage", "tame_warg:7:cull_the_stray", "tame_ant_soldier:7:carry_them_out"], "debug_cage": true},  # steps 43d and 43e
	"peoples": {"debug_enemy_faction": "orcs", "debug_enemy_tier": 2, "debug_company_level": 4,
		"debug_pets": ["mine_badger:7:rip_the_straps", "white_hound:7:the_third_cry", "hunting_eagle:7:drop_a_stone", "coursers:7:set_the_pace"]},  # step 43f
	"pit": {"bout": 0},  # step 42f: a bout, of a campaign's
	"pit_beasts": {"bout": 1},
}

## Real seconds a battle may take before it counts as stuck.
const STUCK := 240.0


## Sets the game up for one of BATTLES, as the tester options would.
static func set_up(name: String, dice: int) -> void:
	for option in BattleRecord.OPTIONS:
		Game.set(option, CLEAN[option])
	Game.pending_battle = {}
	Game.debug_seed = dice
	if BATTLES[name].has("bout"):
		set_up_bout(dice, int(BATTLES[name]["bout"]))
		return
	for option in BATTLES[name]:
		Game.set(option, BATTLES[name][option])
	Game.debug_players = ["Ana", "Bia"]


## Step 42f: a bout of the fighting pit; "animal": 0 a person's, 1 the animal on their leash.
static func set_up_bout(dice: int, animal: int) -> void:
	Game.new_campaign(null, ["Ana", "Bia"])
	var rng := RandomNumberGenerator.new()
	rng.seed = dice
	Game.company = [Pit.fighter(5, rng)]
	Game.company[0].pet = Pit.beast(5, rng)
	var foe := Pit.beast(5, rng) if animal > 0 else Pit.fighter(5, rng)
	Game.pending_battle = {"battle_seed": 77 + dice, "terrain": "pit", "climate": "temperate", "faction": "", "tier": 0, "enemies": [foe.kit_id], "party_name": foe.display_name, "loot": 0,
		"party_id": -1, "bout": {"foe": foe.to_dict(), "animal": animal, "town": 0, "index": 0, "stake": 10, "prize": 10}}


const CLEAN := {"autoplay": false, "autoplay_rounds": 0, "debug_retreat_round": 0, "debug_plain_ai": false, "debug_no_fog": false,
	"debug_no_hiding": false, "debug_no_company_hiding": false, "debug_flasks": false, "debug_allies": [], "debug_skills": [], "debug_company_level": 1,
	"debug_company_size": 0, "debug_band_size": "", "debug_pets": [], "debug_cage": false, "debug_company_gear": 0, "debug_company_armor": "", "debug_vip": false, "debug_battle_climate": "temperate",
	"debug_battle_terrain": "field", "debug_battle_hour": 12, "debug_ambush": false, "debug_laid": false, "debug_camp": "",
	"debug_enemy_faction": "", "debug_enemy_tier": 2, "debug_players": [], "debug_chudo": 0}


## A battle of a campaign's: the company and the people it escorts as they are, one of them to be kept alive, a legendary band whose
## chief may carry a named piece, and everything else a battle asks of the campaign (BattleRecord.take).
static func set_up_campaign(dice: int) -> void:
	tidy()
	Game.debug_seed = dice
	Game.new_campaign(null, ["Ana", "Bia"])
	var rng := RandomNumberGenerator.new()
	rng.seed = dice
	for m in Game.company:
		m.gain_xp(2500, rng)
		while m.level_ups > 0 and m.apply_level_up(["melee_skill", "max_hp", "resolve"], rng):
			pass
		m.learn_as_kit(rng)
		m.grudge = "orcs"
	Game.company[0].tired_until = Game.time_days + 1.0
	Game.company[1].hungry_days = 3
	Game.company[2].add_injury("wounded_arm", "melee_skill", -10, 4.0)
	Game.company[3].bag_put("axe")
	Game.found_uniques = GameData.unique_ids().slice(0, 3)
	Game.stash = [GameData.unique_ids()[4], "axe"]
	var people: Array = [Combatant.create("militia", rng, false), Combatant.create("militia_archer", rng, false)]
	Game.pending_battle = {"battle_seed": 4021337, "terrain": "hills", "climate": "temperate", "faction": "orcs", "tier": 4,
		"enemies": GameData.roll_army("orcs", 4, rng).slice(0, 7), "party_name": "orcs", "loot": 100,
		"allies": people + [{"class": "militia", "race": "human"}], "vip": people[0], "party_id": 3, "cart_merchant": people[1]}


static func tidy() -> void:
	for option in BattleRecord.OPTIONS:
		Game.set(option, CLEAN[option])
	Game.pending_battle = {}
	Game.players = []


## Plays the battle Game is set up for, retreating once "rounds" are over (0: to the end). Returns the battle, over; the
## caller frees it. Without its log and panels, which take half the time (and may not matter: it is played again with them).
static func play(host: Node, dice: int, rounds := 0) -> Battle:
	var b: Battle = BATTLE_SCENE.instantiate()
	Game.debug_fast = true
	b.keep_record = true
	b.watch_fog = true
	host.add_child(b)
	var rng := RandomNumberGenerator.new()
	rng.seed = dice
	var began := Time.get_ticks_msec()
	while b.state != Battle.State.ENDED and Time.get_ticks_msec() - began < STUCK * 1000.0:
		await host.get_tree().process_frame
		if b.state == Battle.State.PLACING or b.state == Battle.State.PLAYER_INPUT:
			var o := next_order(b, rng)
			if rounds > 0 and b.round_number > rounds:
				o = {"do": "retreat", "unit": b.current.number}
			if not b.give_order(o):
				push_error("the bot's order was refused: %s: %s" % [o, b.order_refusal(BattleOrder.clean(o))])
				break
	Game.debug_fast = false
	return b


## Plays a record again. "poke": with the log and the panels, and looking at things meanwhile, as a player's mouse does: none of it may
## change the battle. Without it, as fast as it goes.
static func play_again(host: Node, record: Dictionary, poke := false) -> Battle:
	var b: Battle = BATTLE_SCENE.instantiate()
	b.watch_fog = true
	b.play_again(record)
	b.keep_record = true
	Game.debug_fast = not poke
	host.add_child(b)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var began := Time.get_ticks_msec()
	while not b.replay.done and Time.get_ticks_msec() - began < STUCK * 1000.0:
		await host.get_tree().process_frame
		if poke and b.state != Battle.State.ENDED and b.current != null:
			look_around(b, rng)
	Game.screenshot_mouse = Vector2(-1, -1)
	Game.debug_fast = false
	return b


static func look_around(b: Battle, rng: RandomNumberGenerator) -> void:
	match rng.randi_range(0, 30):
		0, 1, 2, 3:
			var c := Vector2i(rng.randi_range(0, b.map_size.x - 1), rng.randi_range(0, b.map_size.y - 1))
			Game.screenshot_mouse = b.board_to_screen(b.grid.cell_to_world(c))
			b._update_hover()
		4:
			b._cycle_target(1)
		5:
			b._alt_shown = not b._alt_shown
			b._refresh_overlay()
		6:
			b.hud.open_sheet(b.units[rng.randi_range(0, b.units.size() - 1)])
			b.hud._sheet_overlay.visible = false
		7:
			b.hud.show_unit(b.units[rng.randi_range(0, b.units.size() - 1)])
		8:
			b.set_zoom(1.0 if rng.randf() < 0.5 else 0.0)
		9:
			b.due_tip()


## An order for whoever acts (or, before the first round of the company's own ambush, a place for somebody).
static func next_order(b: Battle, rng: RandomNumberGenerator) -> Dictionary:
	if b.state == Battle.State.PLACING:
		var ours := b.units.filter(func(o): return o.is_company())
		var who: BattleUnit = ours[rng.randi_range(0, ours.size() - 1)]
		var places := b.ambush.places_for(who)
		if places.is_empty() or (b.record.orders.size() > 2 and rng.randf() < 0.3):
			return {"do": "begin"}
		return {"do": "place", "unit": who.number, "cell": _xy(_one(places, rng))}
	var u := b.current
	var uses: Array = []
	for a in b.abilities_for(u):
		var id := str(a["id"])
		if id == GameData.REST_ACTION or not b.can_use_ability(u, id):
			continue
		match b.kind_of(id):
			"bag":
				for i in u.data.bag.size():
					if u.data.bag_swap_block_reason(i, true) == "":
						uses.append({"do": "bag", "index": i})
			"area":
				for e in b.enemies_of(u):
					uses.append({"do": "use", "id": id, "cell": _xy(e.cell)})
			"step":
				for c in b.pick_cells(u, id):
					uses.append({"do": "use", "id": id, "cell": _xy(c)})
			"attack", "ally":
				for t in b.ability_targets(u, id):
					uses.append({"do": "use", "id": id, "target": b.number_of(t)})
			_:
				uses.append({"do": "use", "id": id})
	var strikes: Array = b.enemies_of(u).map(func(e): return {"do": "strike", "target": b.number_of(e)})
	var walks: Array = _walks(b, u, rng)
	var choices: Array = []
	var roll := rng.randf()
	if roll < 0.04:
		choices = [[{"do": "wait"}]]
	elif roll < 0.1:
		return {"do": "auto", "unit": u.number}  # step 44d: left to the AI for a turn
	elif roll < 0.5:
		choices = [strikes, uses, walks]
	elif roll < 0.85:
		choices = [uses, strikes, walks]
	else:
		choices = [walks, uses]
	for list in choices:
		while not list.is_empty():
			var o: Dictionary = list.pop_at(rng.randi_range(0, list.size() - 1))
			o["unit"] = u.number
			if b.order_refusal(BattleOrder.clean(o)) == "":
				return o
	if u.fatigue > u.max_fatigue / 2 and b.can_use_ability(u, GameData.REST_ACTION):
		return {"do": "use", "id": GameData.REST_ACTION, "unit": u.number}
	return {"do": "end", "unit": u.number}


## A few walks, most of them toward the enemy, so that the lines meet.
static func _walks(b: Battle, u: BattleUnit, rng: RandomNumberGenerator) -> Array:
	var cells: Array = b.reachable.keys().filter(func(c): return c != u.cell)
	if cells.is_empty():
		return []
	var out: Array = [_one(cells, rng)]
	var foes := b.enemies_of(u)
	if not foes.is_empty() and rng.randf() < 0.85:
		var foe: BattleUnit = foes[0]
		for e in foes:
			if BattleGrid.manhattan(e.cell, u.cell) < BattleGrid.manhattan(foe.cell, u.cell):
				foe = e
		var best: Vector2i = cells[0]
		for c in cells:
			if BattleGrid.manhattan(c, foe.cell) < BattleGrid.manhattan(best, foe.cell):
				best = c
		if BattleGrid.manhattan(best, foe.cell) < BattleGrid.manhattan(u.cell, foe.cell):
			out = [best]
	return out.map(func(c): return {"do": "move", "cell": _xy(c)})


static func _one(list: Array, rng: RandomNumberGenerator):
	return list[rng.randi_range(0, list.size() - 1)]


static func _xy(c: Vector2i) -> Array:
	return [c.x, c.y]
