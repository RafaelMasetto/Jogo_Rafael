class_name BattleAI
extends RefCounted
## Simple combat AI. Used by the enemies, by the company's allies (see Allies), by anyone who is
## fleeing and, in --autoplay mode, by your company too.
##
## Each turn it repeats, while it has AP:
##   1. If fleeing, runs to its own map edge (and escapes if already on it).
##   2. If it can already attack someone from here, attacks the best target.
##   3. Otherwise, looks for a reachable tile it can attack from and goes there.
##   4. Otherwise, advances toward the nearest enemy (archers keep their distance).
## Paths avoid leaving enemies' sides (zone of control) and, when that is not possible,
## the AI weighs the risk of taking a free attack.
## A VIP (an escort's client) only strikes at whoever is in reach and otherwise keeps safe, near its
## own side; the enemies go for them first.
## Actions (step 17d): every attack the gear brings is weighed like the plain blow (best_action: its chance and
## damage, what a hit leaves, per AP spent; a Roundhouse adds up everyone it reaches), so a mace dazes, an axe hooks
## a big shield, a bow aims at a hard target. It shouts (War Cry) at the start if several nearby allies are
## wavering, and with AP left over at the end takes a stance (take_stance): a Spearwall when enemies are coming, a
## Parry against blows, the Shield Wall when arrows are about too.

## Fatigue (step 19d): every attack is weighed less its fatigue, dearer the more tired it would leave them (FATIGUE_PRICE
## points of damage a point of fatigue, up to (1 + TIRED_WEIGHT) times that when spent), so a tired fighter takes the
## cheaper blow and the heavy specials wait for a target worth them. It catches its breath when it cannot attack this
## turn and is tired (REST_WHEN_TIRED of its pool spent) or cannot afford its blow, and at the end of a turn with more
## fatigue than the next turn gives back; never with an enemy next to it, who would strike first.
## Distance (in tiles) of an enemy for a stance to be worth it.
const SHIELD_WALL_THREAT := 4
## How much each AP a hit takes off the target's next turn is worth, in points of damage.
const AP_DENIED_VALUE := 2.0
## Step 19d, see above.
const FATIGUE_PRICE := 0.1
## Step 18b (first guesses): what a step of morale lost and a turn staked down are worth, in points of damage, how much more
## than an enemy a friend under the arrows weighs, and the blow's chance below which Answering steel pays.
const NERVE_VALUE := 8.0
const ROOT_VALUE := 4.0
const FRIEND_WEIGHT := 1.5
const ANSWER_BELOW := 65  # step 18h: 60 before, and it never came
## Step 18e: what drawing an enemy off a weaker friend is worth, in points of damage.
const CALL_OUT_VALUE := 4.0
## Step 20a-1: what a point of armor worn is worth, in points of Health taken (it lets later blows land whole).
const ARMOR_WEAR_VALUE := 0.4
## Step 18g-2: how near an enemy on foot must come for a snare to be worth setting.
const SNARE_NEAR := 5
## Step 18h: when it trades places with a friend (_trade_places): the friend below this share of their Health, the
## trader at least this share above them.
const TRADE_HURT := 0.4
const TRADE_MARGIN := 0.3
const TIRED_WEIGHT := 3.0
const REST_WHEN_TIRED := 0.5

var battle: Battle


func _init(owner_battle: Battle) -> void:
	battle = owner_battle


func take_turn(unit: BattleUnit) -> void:
	if should_catch_breath(unit):  # step 19c: too tired to strike, and nobody next to them to strike first
		await battle.use_ability(unit, GameData.REST_ACTION)
		return
	await _help_out(unit)  # step 38a
	await _brood_start(unit)  # step 38b
	await _pack_start(unit)  # step 38c
	await _web_start(unit)  # step 38d
	await _flock_start(unit)  # step 41i
	await _pond_start(unit)  # step 41j
	await _bridge_start(unit)  # step 46b
	await _tusk_start(unit)  # step 38e
	await _grave_start(unit)  # step 38f
	await _orc_start(unit)  # step 38g
	await _goblin_start(unit)  # step 38h
	await _handler_start(unit)  # step 43a
	await _animal_start(unit)  # step 43b
	if unit.resting:
		return
	if unit.buried:
		return
	if not unit.is_fleeing() and _should_war_cry(unit):
		await battle.use_ability(unit, "war_cry")
	await _skill_start(unit)  # step 18e
	_draw_spare(unit)  # step 23h-3
	await _fight(unit)
	if battle.is_over() or not unit.is_alive() or not battle.units.has(unit) or unit.is_fleeing():
		return
	await _off_the_fire(unit)  # step 42c
	if battle.is_over() or not unit.is_alive() or not battle.units.has(unit):
		return
	var stance := "" if unit.low else take_stance(unit)  # (step 36a: a shield raised would give them away)
	if stance != "":
		await battle.use_ability(unit, stance)
	await _skill_end(unit)  # step 18e
	if battle.is_over() or not unit.is_alive() or not battle.units.has(unit):
		return
	if should_rest_at_end(unit):  # step 19d: nothing more to do, nobody next to it: the breath is free
		await battle.use_ability(unit, GameData.REST_ACTION)


## Step 42c: nobody ends a turn in fire or acid who can step off it with nobody at their side: to the nearest tile that does not burn.
func _off_the_fire(unit: BattleUnit) -> void:
	if unit.rooted or not ["fire", "acid", "barbs", "filth"].has(battle.mech.ground_for(unit, unit.cell)) or not battle.zoc_threats(unit, unit.cell).is_empty():
		return
	var flood := battle.move_flood(unit, battle.move_steps(unit, unit.ap))
	var best := unit.cell
	var best_key := []
	for c in flood:
		if c == unit.cell or ["fire", "acid", "barbs", "filth"].has(battle.mech.ground_for(unit, c)):
			continue
		var key := [int(flood[c]["dist"]), c.x, c.y]
		if best == unit.cell or key < best_key:
			best = c
			best_key = key
	if best != unit.cell:
		await battle.perform_move(unit, BattleGrid.path_to(flood, best))


## Step 38a: a friend in a cocoon beside it is cut free first (one more to fight), and an enemy's bones under its feet are
## scattered before they stand up again.
func _help_out(unit: BattleUnit) -> void:
	if unit.is_fleeing() or unit.vip:
		return
	while battle.can_use_ability(unit, "shake_awake"):  # step 36d: one more to fight at once
		await battle.use_ability(unit, "shake_awake", battle.ability_targets(unit, "shake_awake")[0])
	if battle.can_use_ability(unit, "cut_free"):
		await battle.use_ability(unit, "cut_free", battle.ability_targets(unit, "cut_free")[0])
	if battle.can_use_ability(unit, "scatter_bones"):
		await battle.use_ability(unit, "scatter_bones")
	if battle.can_use_ability(unit, "tear_it_down") and _adjacent_enemies(unit, unit.cell) == 0:
		await battle.use_ability(unit, "tear_it_down")  # step 38g
	if battle.can_use_ability(unit, "wrench_free") and _adjacent_enemies(unit, unit.cell) > 0 and unit.ap - battle.ability_ap(unit, "wrench_free") >= unit.data.attack_ap():
		await battle.use_ability(unit, "wrench_free")  # step 38f


## Step 43a, whoever leads an animal (the company's, when the AI plays it): looses it once an enemy is near enough for it to reach by its next
## turn, on the tile nearest to them; calls it back when it is badly hurt, beside them, and no longer at anybody's throat.
const LOOSE_WITHIN := 8
const HEEL_BELOW := 0.35
const SIC_WITHIN := 4


func _handler_start(unit: BattleUnit) -> void:
	if unit.is_fleeing():
		return
	for id in ["unleash", "unleash_second"]:  # (step 43d: the second leash's)
		var sheet: Combatant = unit.leashed if id == "unleash" else unit.leashed2
		if sheet == null or sheet.hp <= sheet.max_hp * HEEL_BELOW or not battle.can_use_ability(unit, id):
			continue
		var foes := battle.known_enemies(unit).filter(func(e): return e.is_alive() and not e.data.is_object())
		if foes.is_empty() or not foes.any(func(e): return BattleGrid.manhattan(e.cell, unit.cell) <= LOOSE_WITHIN):
			break
		var best := Battle.NO_CELL
		var best_key := []
		for c in battle.pick_cells(unit, id):
			var key := [foes.map(func(e): return BattleGrid.manhattan(e.cell, c)).min(), c.x, c.y]
			if best == Battle.NO_CELL or key < best_key:
				best = c
				best_key = key
		await battle.use_ability(unit, id, null, best)
	if battle.can_use_ability(unit, "mends_the_paw"):  # step 43d
		var hurt := battle.ability_targets(unit, "mends_the_paw").filter(func(o): return o.data.max_hp - o.data.hp >= GameData.PAW_HEALTH)
		if not hurt.is_empty():
			await battle.use_ability(unit, "mends_the_paw", hurt[0])
	if battle.can_use_ability(unit, "call_to_heel"):
		for a in battle.ability_targets(unit, "call_to_heel").filter(func(o): return o.data.hp <= o.data.max_hp * HEEL_BELOW):
			if battle.can_use_ability(unit, "call_to_heel"):
				await battle.use_ability(unit, "call_to_heel", a)
	if battle.can_use_ability(unit, "sic") and unit.ap - battle.ability_ap(unit, "sic") >= unit.data.attack_ap():  # step 43d: at whoever is nearest to an animal of theirs
		var marks := battle.ability_targets(unit, "sic").filter(func(e): return not e.is_fleeing())
		var near := func(e: BattleUnit) -> Array: return [unit.pack().map(func(a): return BattleGrid.manhattan(a.cell, e.cell)).min(), e.data.hp, e.number]
		if not marks.is_empty():
			marks.sort_custom(func(a, b): return near.call(a) < near.call(b))
			if near.call(marks[0])[0] <= SIC_WITHIN:
				await battle.use_ability(unit, "sic", marks[0])


## Step 43b, the breeds before they bite: an elkhound noses about when nobody is known, and bays at the enemy most worth shooting while somebody of its
## side can shoot; a war hog squeals when more beasts would hear it on the other side than on its own; a sheepdog watches over the friend worst off among
## those with an enemy beside them.
func _animal_start(unit: BattleUnit) -> void:
	if not unit.is_animal() or unit.is_fleeing() or Game.debug_plain_ai:
		return
	var foes := battle.known_enemies(unit)
	if foes.is_empty() and battle.can_use_ability(unit, "nose_down"):
		await battle.use_ability(unit, "nose_down")
	if battle.can_use_ability(unit, "bay") and battle.units.any(func(o): return o.team == unit.team and o.is_alive() and bool(o.data.weapon()["ranged"])):
		var marks := battle.ability_targets(unit, "bay").filter(func(e): return not e.bayed and not e.is_fleeing())
		if not marks.is_empty():
			marks.sort_custom(func(a, b): return [BattleGrid.manhattan(a.cell, unit.cell), a.number] < [BattleGrid.manhattan(b.cell, unit.cell), b.number])
			await battle.use_ability(unit, "bay", marks[0])
	if battle.can_use_ability(unit, "squeal"):
		var near := battle.mech.beasts_near(unit)
		var theirs := near.filter(func(o): return o.team != unit.team and not battle.feels_no_fear(o)).size()
		if theirs >= 2 and theirs * 2 > near.size():
			await battle.use_ability(unit, "squeal")
	if battle.can_use_ability(unit, "cold_nose"):  # step 43c: for whoever has lost heart, or is spent while there is time for a bite too
		var shaken := battle.ability_targets(unit, "cold_nose").filter(func(o): return o.morale != GameData.Morale.STEADY \
			or (o.fatigue * 2 > o.max_fatigue and unit.ap >= battle.ability_ap(unit, "cold_nose") + unit.data.attack_ap()))
		if not shaken.is_empty():
			await battle.use_ability(unit, "cold_nose", shaken[0])
	if battle.can_use_ability(unit, "carry_them_out"):  # step 43e: a friend badly hurt, with an enemy at them
		var sinking := battle.ability_targets(unit, "carry_them_out").filter(func(o): return o.data.hp * 3 < o.data.max_hp and _adjacent_enemies(o, o.cell) > 0)
		if not sinking.is_empty():
			await battle.use_ability(unit, "carry_them_out", sinking[0])
	if battle.can_use_ability(unit, "silk_bandage") and (_adjacent_enemies(unit, unit.cell) == 0 or unit.ap >= battle.ability_ap(unit, "silk_bandage") + unit.data.attack_ap()):
		var bleeding := battle.ability_targets(unit, "silk_bandage").filter(func(o): return o.data.max_hp - o.data.hp >= GameData.SILK_HEALTH)
		if not bleeding.is_empty():
			await battle.use_ability(unit, "silk_bandage", bleeding[0])
	if battle.can_use_ability(unit, "broadside") and stance_leaves_blow(unit, "broadside") and foes.any(func(e): return e.is_alive() and not e.is_fleeing() and bool(e.data.weapon()["ranged"])) \
			and not battle.mates_beside(unit).is_empty():
		await battle.use_ability(unit, "broadside")
	if battle.can_use_ability(unit, "set_the_pace"):  # step 43f: for whoever has farthest to walk to a fight, once the pair has a bite left or nobody to bite
		var walkers := battle.ability_targets(unit, "set_the_pace").filter(func(o): return not o.paced and not o.is_fleeing() and not bool(o.data.weapon()["ranged"]) and _adjacent_enemies(o, o.cell) == 0)
		if not walkers.is_empty() and _adjacent_enemies(unit, unit.cell) == 0 and not foes.is_empty() and BattleGrid.manhattan(unit.cell, foes[0].cell) > 5:
			await battle.use_ability(unit, "set_the_pace", walkers[0])
	if battle.can_use_ability(unit, "go_to_ground") and stance_leaves_blow(unit, "go_to_ground") and foes.filter(func(e): return e.is_alive() and not e.is_fleeing() \
			and (bool(e.data.weapon()["ranged"]) or BattleGrid.manhattan(e.cell, unit.cell) == 1)).size() >= 2:
		await battle.use_ability(unit, "go_to_ground")
	if battle.can_use_ability(unit, "out_of_the_air") and foes.filter(func(e): return e.is_alive() and not e.is_fleeing() and bool(e.data.weapon()["ranged"])).size() >= 2 \
			and battle.units.any(func(o): return o.team == unit.team and o != unit and o.is_alive() and BattleGrid.manhattan(o.cell, unit.cell) == 1):
		await battle.use_ability(unit, "out_of_the_air")
	if battle.can_use_ability(unit, "watch_over"):
		var friends := battle.ability_targets(unit, "watch_over").filter(func(o): return _adjacent_enemies(o, o.cell) > 0)
		if not friends.is_empty():
			friends.sort_custom(func(a, b): return [float(a.data.hp) / a.data.max_hp, a.number] < [float(b.data.hp) / b.data.max_hp, b.number])
			await battle.use_ability(unit, "watch_over", friends[0])


## Step 38b, the ants before they fight: the queen calls workers as soon as an enemy is known, marks the one most of the brood can
## get at, and rallies whoever is near once they are at it; a soldier beside a queen (or an ant below half its Health) with an
## enemy at her side guards her first; a worker goes under the ground when an enemy archer nobody has reached stands within its dig.
func _brood_start(unit: BattleUnit) -> void:
	if unit.is_fleeing() or Game.debug_plain_ai:
		return
	var foes := battle.known_enemies(unit).filter(func(e): return e.is_alive() and not e.is_fleeing() and not e.data.is_object())
	if foes.is_empty():
		return
	if battle.can_use_ability(unit, "call_the_brood"):
		await battle.use_ability(unit, "call_the_brood")
	if battle.can_use_ability(unit, "mark_for_the_brood"):
		var prey := mark_pick(unit)
		if prey != null:
			await battle.use_ability(unit, "mark_for_the_brood", prey)
	if battle.can_use_ability(unit, "rally_scent") and battle.mech.rally(unit).filter(func(o): \
			return foes.any(func(e): return BattleGrid.manhattan(e.cell, o.cell) <= 3)).size() >= 2:
		await battle.use_ability(unit, "rally_scent")
	if battle.can_use_ability(unit, "shield_the_brood") and battle.mates_beside(unit).any(func(o): \
			return (o.data.knows("heart_of_the_hill") or o.data.hp * 2 < o.data.max_hp) and _adjacent_enemies(o, o.cell) > 0):
		await battle.use_ability(unit, "shield_the_brood")
	if battle.can_use_ability(unit, "burrow") and should_burrow(unit, foes):
		await battle.use_ability(unit, "burrow")


## Step 38c, the wolves before they fight: a warg howls the pack in when two or more of it can come nearer a prey within 8 tiles;
## a dire wolf howls once two enemies or more can hear it.
func _pack_start(unit: BattleUnit) -> void:
	if unit.is_fleeing() or Game.debug_plain_ai:
		return
	if battle.can_use_ability(unit, "call_the_hunt"):
		var prey: BattleUnit = battle.mech.hunt_prey(unit)
		if BattleGrid.manhattan(prey.cell, unit.cell) <= 8 and battle.units.filter(func(o): return o != unit and o.team == unit.team and o.is_alive() \
				and not o.is_fleeing() and GameData.kin_of(o.data.kit_id) == "wolves" and not battle.mech.hunt_way(o, prey).is_empty()).size() >= 2:
			await battle.use_ability(unit, "call_the_hunt")
	if battle.can_use_ability(unit, "dread_howl") and battle.howl_targets(unit).size() >= 2:
		await battle.use_ability(unit, "dread_howl")


## Step 38d, the spiders before they fight. A spitter with an enemy at its side scuttles off first; it spatters two or more
## together, or one in good armor. A broodmother wraps whoever is caught beside her, then breeds, then silks the side most
## enemies stand on.
func _web_start(unit: BattleUnit) -> void:
	if unit.is_fleeing() or Game.debug_plain_ai:
		return
	if battle.can_use_ability(unit, "scuttle_back") and _adjacent_enemies(unit, unit.cell) > 0:
		var away := scuttle_pick(unit)
		if away != Battle.NO_CELL:
			await battle.use_ability(unit, "scuttle_back", null, away)
	if battle.can_use_ability(unit, "acid_spatter"):
		var at := spatter_pick(unit)
		if at != Battle.NO_CELL:
			await battle.use_ability(unit, "acid_spatter", null, at)
	if battle.can_use_ability(unit, "cocoon"):
		var caught := battle.ability_targets(unit, "cocoon")
		caught.sort_custom(func(a, b): return a.data.hp > b.data.hp)  # the one who would last longest
		await battle.use_ability(unit, "cocoon", caught[0])
	if battle.can_use_ability(unit, "spawn") and _enemy_within(unit, 8):
		await battle.use_ability(unit, "spawn")
	if battle.can_use_ability(unit, "silk_the_ground"):
		var front := silk_pick(unit)
		if front != Battle.NO_CELL:
			await battle.use_ability(unit, "silk_the_ground", null, front)


## Step 46b, the Kalinov bridge. The company: up to one in four take a brand, and whoever has one goes to a stump before anything else. The heads: the hand puts one back; the old
## one laughs when any of them is ailing, and sets all on whoever carries a brand, else whoever most of them can reach; a burning one breathes on two or more in a line,
## swallows its fire when nobody is at it, and breathes at all once it has.
func _bridge_start(unit: BattleUnit) -> void:
	if battle.bridge == null or unit.is_fleeing() or Game.debug_plain_ai:
		return
	var br := battle.bridge
	if not BattleBridge.is_head(unit):
		var ours := battle.units.filter(func(o): return o.team == unit.team and o.is_alive() and not o.is_fleeing())
		if battle.can_use_ability(unit, "take_a_brand") and not unit.data.weapon()["ranged"] and ours.filter(func(o): return o.brand).size() * 4 < ours.size() + 3:
			await battle.use_ability(unit, "take_a_brand")
		if battle.can_use_ability(unit, "throw_at_the_hut") and _adjacent_enemies(unit, unit.cell) == 0:
			await battle.use_ability(unit, "throw_at_the_hut")  # step 46c
		if not unit.brand or not br.regrows() or br.open_stumps().is_empty():
			return
		if br.stumps_beside(unit.cell).is_empty() and not unit.rooted:
			var ways := battle.move_flood(unit, battle.move_steps(unit, unit.ap))
			var to := Battle.NO_CELL
			var to_key := []
			for c in ways:
				if c == unit.cell or not battle.can_land(unit, c):
					continue
				var far: int = br.open_stumps().map(func(n): return BattleGrid.manhattan(c, br.stump_cell(n))).min()
				var key := [0 if not br.stumps_beside(c).is_empty() else far, int(ways[c]["dist"]), c.x, c.y]
				if to == Battle.NO_CELL or key < to_key:
					to = c
					to_key = key
			if to != Battle.NO_CELL and (int(to_key[0]) == 0 or battle.fighting_count(GameData.TEAM_ENEMY) == 0):
				await battle.perform_move(unit, BattleGrid.path_to(ways, to))
		while unit.is_alive() and battle.units.has(unit) and battle.can_use_ability(unit, "burn_the_stump"):
			await battle.use_ability(unit, "burn_the_stump")
		return
	if battle.can_use_ability(unit, "stroke_it_on"):
		await battle.use_ability(unit, "stroke_it_on")
	if battle.can_use_ability(unit, "laugh") and br.heads.filter(func(h): return is_instance_valid(h) and h.is_alive() and (h.ap_penalty > 0 or h.blinded or h.rooted)).size() >= 1:
		await battle.use_ability(unit, "laugh")
	if battle.can_use_ability(unit, "all_at_one"):
		var marks := battle.ability_targets(unit, "all_at_one").filter(func(e): return br.from_body(e.cell) <= BattleBridge.NECK + 1)
		if not marks.is_empty():
			var worth := func(e: BattleUnit) -> Array: return [0 if e.brand else 1, -br.heads.filter(func(h): return is_instance_valid(h) and h.is_alive() and BattleGrid.manhattan(h.cell, e.cell) <= 3).size(), e.data.hp, e.number]
			marks.sort_custom(func(x, y): return worth.call(x) < worth.call(y))
			await battle.use_ability(unit, "all_at_one", marks[0])
	if battle.can_use_ability(unit, "breathe_fire"):
		var lines := battle.ability_targets(unit, "breathe_fire")
		lines.sort_custom(func(x, y): return [-br.in_breath(unit, x).size(), x.number] < [-br.in_breath(unit, y).size(), y.number])
		if not lines.is_empty() and (unit.gathered or br.in_breath(unit, lines[0]).size() >= 2):
			await battle.use_ability(unit, "breathe_fire", lines[0])
	if battle.can_use_ability(unit, "swallow_it_down") and not unit.gathered and int(unit.cooldowns.get("breathe_fire", 0)) <= 1 and _adjacent_enemies(unit, unit.cell) == 0:
		await battle.use_ability(unit, "swallow_it_down")


## Step 41j, the pond before it fights. A master floods the ground when somebody beside him stands dry; badly hurt with two at him, or with nobody to strike, he goes through
## the water: away, or to where somebody can be dragged under. One of the drowned walks whom it holds to the water.
func _pond_start(unit: BattleUnit) -> void:
	if unit.is_fleeing() or Game.debug_plain_ai or GameData.kin_of(unit.data.kit_id) != "drowned":
		return
	if battle.can_use_ability(unit, "pull_to_the_water"):
		await battle.use_ability(unit, "pull_to_the_water", battle.ability_targets(unit, "pull_to_the_water")[0])
	if not unit.is_alive() or not battle.units.has(unit):
		return
	if battle.can_use_ability(unit, "comb_the_water"):  # a rusalka: to whoever has one of her side at them, and the most others round them
		var dry := battle.ability_targets(unit, "comb_the_water").filter(func(e): return not e.data.has_trait("undead"))
		if not dry.is_empty():
			var worth := func(e: BattleUnit) -> Array:
				var cells := battle.area_cells(e.cell)
				return [-battle.known_enemies(unit).filter(func(o): return cells.has(o.cell)).size() - 2 * _adjacent_enemies(e, e.cell), e.number]
			dry.sort_custom(func(x, y): return worth.call(x) < worth.call(y))
			await battle.use_ability(unit, "comb_the_water", dry[0])
	var beside := _adjacent_enemies(unit, unit.cell)
	if battle.can_use_ability(unit, "open_the_sluice") and battle.known_enemies(unit).any(func(e): \
			return BattleGrid.manhattan(e.cell, unit.cell) <= GameData.SLUICE_REACH and not battle.mech.by_water(e.cell) and not e.data.has_trait("undead")):
		await battle.use_ability(unit, "open_the_sluice")
	if battle.can_use_ability(unit, "through_the_water") and (beside == 0 or beside >= 2 and unit.data.hp * 5 < unit.data.max_hp * 2):
		var to := swim_pick(unit, beside == 0)
		if to != Battle.NO_CELL:
			await battle.use_ability(unit, "through_the_water", null, to)


## Where a pond master comes up: "hunting", beside the one worst off of those who can be dragged under, with the fewest others round it; else the farthest from everybody.
func swim_pick(unit: BattleUnit, hunting: bool) -> Vector2i:
	var foes := battle.known_enemies(unit).filter(func(e): return e.is_alive() and not e.is_fleeing() and not e.data.is_object())
	var best := Battle.NO_CELL
	var best_key := []
	for c in battle.mech.swim_cells(unit):
		var key: Array
		if hunting:
			var prey := foes.filter(func(e): return BattleGrid.manhattan(e.cell, c) == 1 and battle.mech.can_drown(e))
			if prey.is_empty():
				continue
			key = [prey.map(func(e): return e.data.hp).min() + 8 * (_adjacent_enemies(unit, c) - 1), c.x, c.y]
		else:
			if foes.is_empty() or _adjacent_enemies(unit, c) > 0:
				continue
			key = [-foes.map(func(e): return BattleGrid.manhattan(e.cell, c)).min(), c.x, c.y]
		if best == Battle.NO_CELL or key < best_key:
			best = c
			best_key = key
	return best


## Step 41i, the bronze birds before they fight, and whoever fights them. An old one clatters for two birds or more with somebody to shoot at, or one that cowers; it fouls the
## ground with an enemy near. A bird with an enemy at its side takes wing, and rains on two or more together. The others make a din for two birds, or for one that has them in reach.
func _flock_start(unit: BattleUnit) -> void:
	if unit.is_fleeing() or Game.debug_plain_ai:
		return
	if not battle.mech.din_hears(unit).is_empty() and battle.can_use_ability(unit, "make_a_din") and _adjacent_enemies(unit, unit.cell) < 2:
		var hears := battle.mech.din_hears(unit)
		if hears.size() >= 2 or (unit.ap >= battle.ability_ap(unit, "make_a_din") + unit.data.attack_ap() and BattleGrid.manhattan(hears[0].cell, unit.cell) <= 2):
			await battle.use_ability(unit, "make_a_din")
	if not unit.is_alive() or GameData.kin_of(unit.data.kit_id) != "birds":
		return
	if battle.can_use_ability(unit, "clatter"):
		var flock := battle.mech.flock_of(unit)
		if flock.any(func(o): return o.startled) or (flock.size() >= 2 and _enemy_within(unit, 7)):
			await battle.use_ability(unit, "clatter")
	if battle.can_use_ability(unit, "foul_the_ground") and _enemy_within(unit, GameData.FILTH_REACH):
		await battle.use_ability(unit, "foul_the_ground")
	if battle.can_use_ability(unit, "pick_the_wound"):  # before it flies off: the one nearest to falling
		var hurt := battle.ability_targets(unit, "pick_the_wound")
		hurt.sort_custom(func(x, y): return [x.data.hp, x.number] < [y.data.hp, y.number])
		await battle.use_ability(unit, "pick_the_wound", hurt[0])
		if battle.is_over() or not unit.is_alive() or not battle.units.has(unit):
			return
	if battle.can_use_ability(unit, "take_wing") and _adjacent_enemies(unit, unit.cell) > 0:
		var away := perch_pick(unit, battle.mech.wing_cells(unit))
		if away != Battle.NO_CELL:
			await battle.use_ability(unit, "take_wing", null, away)
	if battle.can_use_ability(unit, "bronze_rain"):
		var at := rain_pick(unit)
		if at != Battle.NO_CELL:
			await battle.use_ability(unit, "bronze_rain", null, at)


## Of these tiles the farthest from its enemies, nobody at its side, that still has one within its shot.
func perch_pick(unit: BattleUnit, cells: Array) -> Vector2i:
	var best := Battle.NO_CELL
	var best_far := 0
	for c in cells:
		if _adjacent_enemies(unit, c) > 0:
			continue
		var near := 99
		for e in battle.known_enemies(unit):
			near = mini(near, BattleGrid.manhattan(e.cell, c))
		if near <= unit.data.max_range() and near > best_far:
			best_far = near
			best = c
	return best


## Where a rain of bronze falls on two enemies or more, the most of them.
func rain_pick(unit: BattleUnit) -> Vector2i:
	var best := Battle.NO_CELL
	var most := 1
	for c in _area_centers(unit, battle.ability_targets(unit, "bronze_rain")):
		var cells := battle.area_cells(c)
		var n := battle.known_enemies(unit).filter(func(e): return e.is_alive() and not e.data.is_object() and cells.has(e.cell)).size()
		if n > most:
			most = n
			best = c
	return best


## Step 38f, the undead before they fight. A lord raises the nearest body, commands whoever is at the enemy's throat, and chills two
## or more round him; a king wakes his host once an enemy is near and speaks to two or more. A champion challenges whoever harms
## its side most. A huscarl takes a hurt neighbour's place. A skeleton about to fall, with no blunt weapon beside it, strikes once
## and falls into a heap.
func _grave_start(unit: BattleUnit) -> void:
	if unit.is_fleeing() or Game.debug_plain_ai:
		return
	if battle.can_use_ability(unit, "wake_the_host") and _enemy_within(unit, 6):
		await battle.use_ability(unit, "wake_the_host")
	if battle.can_use_ability(unit, "word_of_the_king") and battle.mech.foes_within(unit, GameData.WORD_RANGE).filter(func(o): return not battle.feels_no_fear(o)).size() >= 2:
		await battle.use_ability(unit, "word_of_the_king")
	if battle.can_use_ability(unit, "raise_the_fallen"):
		await battle.use_ability(unit, "raise_the_fallen")
	if battle.can_use_ability(unit, "grave_chill") and battle.mech.foes_within(unit, GameData.CHILL_RANGE).size() >= 2:
		await battle.use_ability(unit, "grave_chill")
	if battle.can_use_ability(unit, "command_of_the_dead"):
		var ready := battle.ability_targets(unit, "command_of_the_dead").filter(func(o): return _adjacent_enemies(o, o.cell) > 0 and o.data.kit_id != unit.data.kit_id)
		ready.sort_custom(func(a, b): return a.data.weapon_damage().y > b.data.weapon_damage().y)
		if not ready.is_empty():
			await battle.use_ability(unit, "command_of_the_dead", ready[0])
	if battle.can_use_ability(unit, "champions_challenge"):
		var worst := challenge_pick(unit)
		if worst != null:
			await battle.use_ability(unit, "champions_challenge", worst)
	if battle.can_use_ability(unit, "sworn_swap") and _adjacent_enemies(unit, unit.cell) == 0:
		var friend := trade_pick(unit, "sworn_swap")
		if friend != null:
			await battle.use_ability(unit, "sworn_swap", friend)
	if battle.can_use_ability(unit, "heap_of_bones") and should_heap(unit):
		var pick := best_action(unit)
		if not pick.is_empty() and unit.ap - battle.ability_ap(unit, str(pick[0])) >= battle.ability_ap(unit, "heap_of_bones"):
			await battle.use_ability(unit, pick[0], pick[1], pick[2] if pick.size() > 2 else Battle.NO_CELL)
		if not battle.is_over() and unit.is_alive() and battle.units.has(unit) and battle.can_use_ability(unit, "heap_of_bones"):
			await battle.use_ability(unit, "heap_of_bones")


## Step 38g, the orcs before they fight. A chief calls the clans in once an enemy is near, plants its banner among two or more of
## its own, drives them on when two or more can come nearer, sets them on a chief two or more can get at, swears them in when two
## or more are about to strike, shakes the ground under two or more (and more of them than of its own), and orders a blow worth more
## than its own. An ironback walks through the line to a softer enemy behind it; a bloodrager with somebody to strike goes mad.
func _orc_start(unit: BattleUnit) -> void:
	if unit.is_fleeing() or Game.debug_plain_ai:
		return
	var mech := battle.mech
	if battle.can_use_ability(unit, "gather_the_clans") and _enemy_within(unit, 7):
		await battle.use_ability(unit, "gather_the_clans")
	if battle.can_use_ability(unit, "earth_shaker"):
		var foes := mech.foes_within(unit, 1).size()
		if foes >= 2 and foes > battle.mates_beside(unit).size():
			await battle.use_ability(unit, "earth_shaker")
	if battle.can_use_ability(unit, "bone_banner") and _enemy_within(unit, 5) and mech.orcs_within(unit, GameData.BANNER_RANGE).size() >= 3:
		await battle.use_ability(unit, "bone_banner")
	if battle.can_use_ability(unit, "drive_them_forward") and _enemy_within(unit, 8) and battle.units.filter(func(o): return o != unit and o.team == unit.team \
			and o.is_alive() and not o.is_fleeing() and GameData.kin_of(o.data.kit_id) == "orcs" and not mech.drive_way(o).is_empty()).size() >= 2:
		await battle.use_ability(unit, "drive_them_forward")
	if battle.can_use_ability(unit, "hunt_the_chief"):
		var prey := mech.chief_of(unit)
		if prey.hunted_until < battle.round_number and mech.orcs_within(unit, 99).filter(func(o): return BattleGrid.manhattan(o.cell, prey.cell) <= 3).size() >= 2:
			await battle.use_ability(unit, "hunt_the_chief")
	if battle.can_use_ability(unit, "blood_oath") and mech.orcs_within(unit, GameData.OATH_RANGE).filter(func(o): return _adjacent_enemies(o, o.cell) > 0).size() >= 2:
		await battle.use_ability(unit, "blood_oath")
	if battle.can_use_ability(unit, "bellowed_order"):
		var pick := order_pick(unit)
		if pick != null:
			await battle.use_ability(unit, "bellowed_order", pick)
	if battle.can_use_ability(unit, "iron_advance"):
		var way := advance_pick(unit)
		if not way.is_empty():
			await battle.use_ability(unit, "iron_advance")
			await battle.perform_move(unit, way)
	if unit.is_alive() and battle.can_use_ability(unit, "blood_frenzy") and _adjacent_enemies(unit, unit.cell) > 0 \
			and unit.ap - battle.ability_ap(unit, "blood_frenzy") >= unit.data.attack_ap():
		await battle.use_ability(unit, "blood_frenzy")


## Step 38g: who strikes at a Bellowed order: the one whose free blow is worth the most, if that is more than the chief's own (or the
## chief has nobody to strike).
func order_pick(unit: BattleUnit) -> BattleUnit:
	var worth := func(o: BattleUnit, foe: BattleUnit) -> float: return battle.hit_chance(o, foe, o.cell, Battle.NO_CELL, true) / 100.0 * battle.expected_damage(o, foe)
	var own := battle.mech.order_prey(unit)
	var both := unit.ap - battle.ability_ap(unit, "bellowed_order") >= unit.data.attack_ap()  # its own blow besides
	var most: float = worth.call(unit, own) if own != null and not both else 0.0
	var best: BattleUnit = null
	for o in battle.ability_targets(unit, "bellowed_order"):
		var value: float = worth.call(o, battle.mech.order_prey(o))
		if value > most:
			most = value
			best = o
	return best


## Step 38g: the way an ironback walks through free attacks to: a tile beside an enemy with a bow, a thrown weapon or under half its
## Health (that it can still strike from there this turn, if it has an enemy at its side to strike instead), when whoever stands
## beside it now is none of those. [] for none.
func advance_pick(unit: BattleUnit) -> Array:
	var soft := func(e: BattleUnit) -> bool: return e.is_alive() and not e.is_fleeing() and not e.data.is_object() and (bool(e.data.weapon()["ranged"]) or e.data.hp * 2 < e.data.max_hp)
	var prey := battle.known_enemies(unit).filter(soft)
	if unit.rooted or prey.is_empty() or prey.any(func(e): return BattleGrid.manhattan(e.cell, unit.cell) == 1):
		return []
	var kept := unit.data.attack_ap() if _adjacent_enemies(unit, unit.cell) > 0 else 0
	var steps := battle.move_steps(unit, unit.ap - battle.ability_ap(unit, "iron_advance") - kept, battle.blow_fatigue(unit) + battle.action_fatigue(unit, "iron_advance"))
	if steps <= 0:
		return []
	var flood := battle.move_flood(unit, steps)
	var best := unit.cell
	for c in flood:
		if c != unit.cell and prey.any(func(e): return BattleGrid.manhattan(e.cell, c) == 1) and (best == unit.cell or int(flood[c]["dist"]) < int(flood[best]["dist"])):
			best = c
	if best == unit.cell:
		return []
	var way := BattleGrid.path_to(flood, best)
	return [] if (battle.path_risk(unit, way)["threats"] as Array).is_empty() else way  # an open way needs no advance


## Step 38h, the goblins' leaders before they fight. The king calls his teeth once an enemy is near and asks for the head of whoever
## most of his can get at; an overseer cracks the whip over three or more with an enemy near, has two or more bows let go at one man,
## and new nets brought up; a boss sets them on the best armor two or more can reach, whips on whoever hits hardest at an enemy's side,
## and gets behind its lads with an enemy near.
func _goblin_start(unit: BattleUnit) -> void:
	if unit.is_fleeing() or Game.debug_plain_ai:
		return
	var mech := battle.mech
	if battle.can_use_ability(unit, "the_kings_teeth") and _enemy_within(unit, 7):
		await battle.use_ability(unit, "the_kings_teeth")
	if battle.can_use_ability(unit, "bring_me_its_head"):
		var prey := head_pick(unit)
		if prey != null:
			await battle.use_ability(unit, "bring_me_its_head", prey)
	if battle.can_use_ability(unit, "loose"):
		var mark := loose_pick(unit)
		if mark != null:
			await battle.use_ability(unit, "loose", mark)
	if battle.can_use_ability(unit, "crack_the_whip") and mech.goblins_within(unit, GameData.CRACK_RANGE).filter(func(o): return _enemy_within(o, 4)).size() >= 4:
		await battle.use_ability(unit, "crack_the_whip")
	if battle.can_use_ability(unit, "net_them"):
		await battle.use_ability(unit, "net_them")
	if battle.can_use_ability(unit, "shiny_ones_first"):
		var shiny := mech.shiniest(unit)
		if shiny.shiny_until < battle.round_number and mech.goblins_within(unit, 99).filter(func(o): return BattleGrid.manhattan(o.cell, shiny.cell) <= 3).size() >= 3:
			await battle.use_ability(unit, "shiny_ones_first")
	if battle.can_use_ability(unit, "whip_them_on"):
		var lazy := battle.ability_targets(unit, "whip_them_on").filter(func(o): return o.data.hp > GameData.WHIP_HEALTH * 3 and _enemy_within(o, 2))
		lazy.sort_custom(func(a, b): return a.data.weapon_damage().y > b.data.weapon_damage().y)
		if not lazy.is_empty():
			await battle.use_ability(unit, "whip_them_on", lazy[0])
	if battle.can_use_ability(unit, "behind_you_lads") and _enemy_within(unit, 3) and unit.ap - battle.ability_ap(unit, "behind_you_lads") >= unit.data.attack_ap():
		await battle.use_ability(unit, "behind_you_lads")


## Step 38h: whose head the king wants: not asked for already, with two goblins or more within 3 tiles; the most of them, then the
## least Health.
func head_pick(unit: BattleUnit) -> BattleUnit:
	var near := func(e: BattleUnit) -> int: return battle.mech.goblins_within(unit, 99).filter(func(o): return BattleGrid.manhattan(o.cell, e.cell) <= 3).size()
	var prey := battle.ability_targets(unit, "bring_me_its_head").filter(func(e): return e.head_until < battle.round_number and not e.is_fleeing() and near.call(e) >= 2)
	prey.sort_custom(func(a, b): return [near.call(a), -a.data.hp] > [near.call(b), -b.data.hp])
	return null if prey.is_empty() else prey[0]


## Step 38h: whom an overseer has every bow let go at: the one the volley is worth most against, with two bows on them or more.
func loose_pick(unit: BattleUnit) -> BattleUnit:
	var best: BattleUnit = null
	var most := 0.0
	for e in battle.ability_targets(unit, "loose"):
		var bows: Array = battle.mech.shooters_at(unit, e)
		if bows.size() < 2:
			continue
		var worth := 0.0
		for o in bows:
			worth += battle.hit_chance(o, e, o.cell, Battle.NO_CELL, true) / 100.0 * battle.expected_damage(o, e)
		if worth > most:
			most = worth
			best = e
	return best


## Step 38f: whom a champion challenges: not yet called out, not the one beside it already, the hardest hitter within its sight.
func challenge_pick(unit: BattleUnit) -> BattleUnit:
	var best: BattleUnit = null
	var most := -1.0  # (in barrow plate most blows expect to do nothing at all)
	for e in battle.ability_targets(unit, "champions_challenge"):
		if e.is_fleeing() or e.called_by != null or BattleGrid.manhattan(e.cell, unit.cell) == 1:
			continue
		var harm := battle.expected_damage(e, unit) * (1.5 if e.data.weapon()["ranged"] else 1.0)
		if harm > most:
			most = harm
			best = e
	return best


## Step 38f: a skeleton below 40% of its Health, somebody beside it and nobody of them with a blunt weapon.
func should_heap(unit: BattleUnit) -> bool:
	if unit.data.hp * 5 >= unit.data.max_hp * 2:
		return false
	var beside := battle.known_enemies(unit).filter(func(e): return BattleGrid.manhattan(e.cell, unit.cell) == 1)
	return not beside.is_empty() and not beside.any(func(e): return battle.attack_kind(e) == "blunt")


## Step 38e, the boars before they fight: a razorback shakes off what holds it (or its weariness); a badly hurt great boar with two
## or more coming at it stands at bay; a run through people when it is worth more than a gore.
func _tusk_start(unit: BattleUnit) -> void:
	if unit.is_fleeing() or Game.debug_plain_ai:
		return
	if battle.can_use_ability(unit, "shake_it_off") and (battle.mech.burdened(unit) or unit.fatigue * 3 > unit.max_fatigue * 2):
		await battle.use_ability(unit, "shake_it_off")
	if battle.can_use_ability(unit, "stand_at_bay") and unit.data.hp * 2 < unit.data.max_hp and battle.known_enemies(unit).filter(func(e): \
			return battle.exerts_zoc(e) and BattleGrid.manhattan(e.cell, unit.cell) in [2, 3]).size() >= 2:
		await battle.use_ability(unit, "stand_at_bay")
	for id in ["trample", "gouging_run"]:
		if unit.is_alive() and battle.units.has(unit) and battle.can_use_ability(unit, id):
			var way := run_pick(unit, id)
			if way != Battle.NO_CELL:
				await battle.use_ability(unit, id, null, way)


## Step 38e: the few steps that bring a boar into line for a charge or a run through somebody this turn, with the AP left for it;
## [] when it has none of them ready, is in line already, or has an enemy at its side.
func charge_setup(unit: BattleUnit) -> Array:
	if Game.debug_plain_ai or _adjacent_enemies(unit, unit.cell) > 0:
		return []
	var best := unit.cell
	var best_worth := 0.0
	var ways := {}
	for id in ["charge", "gouging_run", "trample", "run_down"]:
		if not unit.data.action_ids().has(id) or int(unit.cooldowns.get(id, 0)) > 0 or not battle.can_afford(unit, battle.action_fatigue(unit, id)):
			continue
		var steps := battle.move_steps(unit, unit.ap - battle.ability_ap(unit, id), battle.action_fatigue(unit, id))
		if steps <= 0:
			continue
		var flood := battle.move_flood(unit, steps)
		var home := unit.cell
		for c in flood:
			if c == home or _adjacent_enemies(unit, c) > 0:
				continue
			unit.cell = c  # as if it stood there (nothing is drawn in between)
			var worth := _charge_worth(unit, id)
			unit.cell = home
			worth -= 0.3 * int(flood[c]["dist"])
			if worth > best_worth:
				best_worth = worth
				best = c
				ways = flood
	return [] if best == unit.cell else BattleGrid.path_to(ways, best)


## Step 38e: what a charge or a run is worth from where it stands: the longest run at the likeliest prey.
func _charge_worth(unit: BattleUnit, id: String) -> float:
	if id != "charge" and id != "run_down":
		return 4.0 if run_pick(unit, id) != Battle.NO_CELL else 0.0
	var most := 0.0
	for e in battle.known_enemies(unit):
		var way: Array = battle.mech.run_path(unit, e, battle.mech.act_range(unit, id))
		if not way.is_empty():
			most = maxf(most, (1.0 + way.size() + battle.hit_chance(unit, e, unit.cell) / 50.0) * float(battle.path_risk(unit, way)["p_pass"]))
	return most


## Step 38e: the way a boar runs through people, or NO_CELL: two or more trampled; one gored on the run only from a tile or more away
## (beside him it gores for less), or to come out beside an archer.
func run_pick(unit: BattleUnit, id: String) -> Vector2i:
	var best := Battle.NO_CELL
	var best_worth := 1.5
	var plans: Dictionary = battle.mech.run_plans(unit, id)
	for c in plans:
		var plan: Dictionary = plans[c]
		if not plan["struck"].all(func(e): return battle.side_sees(unit.team, e)):
			continue
		var worth := float(plan["struck"].size()) + (0.8 if not plan["path"].is_empty() else 0.0)
		if battle.known_enemies(unit).any(func(e): return e.data.weapon()["ranged"] and BattleGrid.manhattan(e.cell, plan["end"]) == 1):
			worth += 0.7
		worth *= float(battle.path_risk(unit, plan["path"])["p_pass"])
		if worth > best_worth:
			best_worth = worth
			best = c
	return best


## Step 38d: the tile farthest from its enemies a spitter can run to (nobody at its side there), still within its spit of one.
func scuttle_pick(unit: BattleUnit) -> Vector2i:
	var best := Battle.NO_CELL
	var best_far := 0
	for c in battle.mech.scuttle_cells(unit):
		if _adjacent_enemies(unit, c) > 0:
			continue
		var near := 99
		for e in battle.known_enemies(unit):
			near = mini(near, BattleGrid.manhattan(e.cell, c))
		if near <= unit.data.max_range() and near > best_far:
			best_far = near
			best = c
	return best


## Step 38d: where a spatter is worth its 6 AP: two enemies or more, or one whose armor is still whole or scuffed.
func spatter_pick(unit: BattleUnit) -> Vector2i:
	var best := Battle.NO_CELL
	var best_worth := 1.9
	for c in _area_centers(unit, battle.ability_targets(unit, "acid_spatter")):
		var cells := battle.area_cells(c)
		var worth := 0.0
		for e in battle.known_enemies(unit):
			if e.is_alive() and not e.data.is_object() and cells.has(e.cell):
				worth += 1.0 + (1.0 if e.layer_condition(false) in [0, 1] and e.layer_whole(false) >= 60 else 0.0)
		if worth > best_worth:
			best_worth = worth
			best = c
	return best


## Step 38d: the side of a broodmother with the most enemies on the three tiles across it that have no web yet; NO_CELL for none.
func silk_pick(unit: BattleUnit) -> Vector2i:
	var best := Battle.NO_CELL
	var most := 0
	for c in battle.pick_cells(unit, "silk_the_ground"):
		var cells: Array = battle.mech.silk_cells(unit, c)
		if cells.any(func(t): return battle.grid.ground.has(t)):
			continue
		var caught := battle.known_enemies(unit).filter(func(e): return cells.has(e.cell) and not e.netted and not e.data.is_object()).size()
		if caught > most:
			most = caught
			best = c
	return best


## Step 38c: the tile a wolf circles to before its bite, or NO_CELL: only with AP for one bite and no more (else a second bite is
## worth more), to the side with the fewest other enemies.
func circle_pick(unit: BattleUnit) -> Vector2i:
	if unit.circled != null or not battle.can_use_ability(unit, "circle_the_prey"):
		return Battle.NO_CELL
	var bite := unit.data.attack_ap()
	var left := unit.ap - battle.ability_ap(unit, "circle_the_prey")
	if left < bite or unit.ap >= bite * 2:
		return Battle.NO_CELL
	var best := Battle.NO_CELL
	for c in battle.mech.circle_cells(unit):
		if best == Battle.NO_CELL or _adjacent_enemies(unit, c) < _adjacent_enemies(unit, best):
			best = c
	return best if best == Battle.NO_CELL or _adjacent_enemies(unit, best) <= _adjacent_enemies(unit, unit.cell) else Battle.NO_CELL


## Step 38b: whom the queen marks: in her sight, not marked yet, the one with the most ants within 4 tiles; the weakest of those.
func mark_pick(unit: BattleUnit) -> BattleUnit:
	var best: BattleUnit = null
	var best_score := 0.0
	for e in battle.ability_targets(unit, "mark_for_the_brood"):
		if e.is_fleeing() or battle.mech.marked(e, unit):
			continue
		var near := battle.units.filter(func(o): return o.team == unit.team and o != unit and o.is_alive() and not o.is_fleeing() \
			and BattleGrid.manhattan(o.cell, e.cell) <= 4).size()
		var score := near + (1.0 - float(e.data.hp) / float(maxi(1, e.data.max_hp)))
		if near > 0 and score > best_score:
			best_score = score
			best = e
	return best


## Step 38b: two at most under the ground at once; nobody beside it to fight already.
func should_burrow(unit: BattleUnit, foes: Array) -> bool:
	if _adjacent_enemies(unit, unit.cell) > 0 or battle.units.filter(func(o): return o.team == unit.team and o.buried).size() >= 2:
		return false
	return foes.any(func(e): return e.data.weapon()["ranged"] and BattleGrid.manhattan(e.cell, unit.cell) > 2 \
		and BattleGrid.manhattan(e.cell, unit.cell) <= GameData.BURROW_TILES + 1 \
		and _adjacent_enemies(e, e.cell) == 0)


## Step 38b: a queen with others of her brood still fighting lets the enemy come: she does not walk up to them.
func _holds_back(unit: BattleUnit) -> bool:
	if battle.camp is BattleHut and unit.is_company() and not battle.camp.down().is_empty():
		return true  # step 46c: nobody goes out on the bridge before the others are up
	return unit.data.knows("heavy_with_eggs") and battle.fighting_count(unit.team) > 1 and _enemy_within(unit, 6)


## Step 38a: where a burrower comes up: beside an archer rather than a melee fighter, with its kin next to the same prey, away
## from the others; near where it dug in if it knows of nobody.
func burrow_exit(unit: BattleUnit) -> Vector2i:
	var best := unit.burrowed_at
	var best_score := -INF
	for c in battle.mech.surface_cells(unit):
		var score := -0.05 * BattleGrid.manhattan(c, unit.burrowed_at)
		var foes := 0
		for e in battle.known_enemies(unit):
			var d := BattleGrid.manhattan(e.cell, c)
			if d != 1:
				score -= 0.1 * mini(d, 8)
				continue
			foes += 1
			score += (6.0 if e.data.weapon()["ranged"] else 3.0) + battle.mates_beside(unit, e.cell).size()
		if foes > 1:
			score -= 2.5 * (foes - 1)
		if score > best_score:
			best_score = score
			best = c
	return best


## Step 23h-3: with the left hand empty (its thrown weapon all thrown) and a spare to throw in the bag, it takes the spare
## out first (the Bag action's AP), if that leaves enough for a throw and no enemy stands next to it (then the weapon in
## hand does better).
func _draw_spare(unit: BattleUnit) -> void:
	var d := unit.data
	if unit.is_fleeing() or d.gear("left_hand") != "" or d.is_two_handed() or not battle.can_use_ability(unit, GameData.BAG_ACTION):
		return
	if battle.known_enemies(unit).any(func(e): return e.is_alive() and BattleGrid.manhattan(e.cell, unit.cell) == 1):
		return
	for i in d.bag.size():
		var id := str(d.bag[i]["id"])
		if GameData.is_thrown(id) and unit.ap >= battle.ability_ap(unit, GameData.BAG_ACTION) + int(GameData.WEAPONS[id]["ap"]):
			battle.swap_from_bag(unit, i)
			return


## The stance worth taking with the AP left (step 17d), or "": a Spearwall if melee enemies are coming that are not
## in its reach yet; otherwise, with an enemy near, the Shield Wall when an archer could shoot (it counts against
## arrows too) or the Parry (more against blows), whichever the fighter has.
func take_stance(unit: BattleUnit) -> String:
	if battle.can_use_ability(unit, "throne_of_shields") and _enemy_within(unit, 4):
		return "throne_of_shields"  # step 38h: before a levelled pike
	if not _enemy_within(unit, SHIELD_WALL_THREAT):
		return ""
	if Game.debug_plain_ai:
		return "shield_wall" if battle.can_use_ability(unit, "shield_wall") else ""
	var coming := battle.known_enemies(unit).filter(func(e): return e.is_alive() and not e.is_fleeing() \
		and not e.data.weapon()["ranged"] and not battle.reaches(unit, e.cell, unit.cell) \
		and BattleGrid.manhattan(e.cell, unit.cell) <= SHIELD_WALL_THREAT + 2)
	if not coming.is_empty() and battle.can_use_ability(unit, "spearwall") and stance_leaves_blow(unit, "spearwall"):
		return "spearwall"
	if not coming.is_empty() and battle.can_use_ability(unit, "none_shall_pass"):
		return "none_shall_pass"  # step 38f
	if battle.can_use_ability(unit, "lock_shields") and not battle.mech.locked_up(unit):
		return "lock_shields"
	if not coming.is_empty() and battle.can_use_ability(unit, "stand_at_bay") and stance_leaves_blow(unit, "stand_at_bay"):
		return "stand_at_bay"  # step 38e
	if coming.size() >= 1 and battle.can_use_ability(unit, "whirl") and stance_leaves_blow(unit, "whirl"):
		return "whirl"  # step 33b-2: a flail kept whirling against whoever comes on
	var archers := battle.known_enemies(unit).any(func(e): return e.is_alive() and not e.is_fleeing() and e.data.weapon()["ranged"])
	# Step 18b: Answering steel with someone next to them who may well miss.
	var beside := battle.known_enemies(unit).filter(func(e): return battle.exerts_zoc(e) and BattleGrid.manhattan(e.cell, unit.cell) == 1)
	if beside.any(func(e): return battle.hit_chance(e, unit, e.cell) <= ANSWER_BELOW) and battle.can_use_ability(unit, "answering_steel") \
			and stance_leaves_blow(unit, "answering_steel"):
		return "answering_steel"
	var order := ["shield_wall", "parry"] if archers else ["parry", "shield_wall"]
	for id in order:
		if battle.can_use_ability(unit, id) and stance_leaves_blow(unit, id):
			return id
	return ""


## Step 19e: whether taking the stance "id" still leaves them the breath for their blow at the start of their next
## turn (after the breath that comes back). Without this, a tired shield-bearer walled up every turn with what came
## back and never struck again: two of them stood shield to shield for twenty rounds in an autoplay battle.
func stance_leaves_blow(unit: BattleUnit, id: String) -> bool:
	if unit.data.never_tires():
		return true
	var after := unit.fatigue + battle.action_fatigue(unit, id) - unit.data.turn_fatigue_recovery()
	return after + battle.blow_fatigue(unit) <= unit.max_fatigue


## The best attack it can make from where it stands now (step 17d): [action, target] (target null for one that
## needs none, a Roundhouse; an area action, step 18b, comes as [action, null, tile]), or [] if none. Each is worth its score (action_score) per AP it costs, so a cheap blow
## and a dear one are weighed fairly; a Roundhouse adds up everyone it reaches.
func best_action(unit: BattleUnit, hurting_only := false) -> Array:
	var best: Array = []
	var best_value := -INF
	for id in unit.data.action_ids():
		var kind := str(GameData.ACTIONS.get(id, {}).get("kind", ""))
		if not ["attack", "around", "area"].has(kind) or not battle.can_use_ability(unit, id):
			continue
		if hurting_only and _pure_push(id):
			continue  # step 33h: a blow that does damage, not a shove
		if Game.debug_plain_ai and not Battle.is_plain(id):
			continue  # --plain-ai: as before step 17, for the balance runs (17e)
		var ap := maxi(1, battle.ability_ap(unit, id))
		var targets := battle.ability_targets(unit, id)
		var price := fatigue_price(unit, battle.action_fatigue(unit, id))  # step 19d
		if kind == "around":
			var total := 0.0
			for e in targets:
				total += action_score(unit, e, id) * (2.0 if id == "whirl_of_steel" else 1.0)  # step 18d: both weapons
			if (total - price) / ap > best_value:
				best_value = (total - price) / ap
				best = [id, null]
			continue
		if kind == "area":  # step 18b: every tile near an enemy, its own side weighed against it
			for cell in _area_centers(unit, targets):
				var total := 0.0
				for e in battle.area_targets(unit, cell):
					total += action_score(unit, e, id) * (1.0 if e.team != unit.team else -FRIEND_WEIGHT)
				if total > price and (total - price) / ap > best_value:
					best_value = (total - price) / ap
					best = [id, null, cell]
			continue
		for e in targets:
			var worth := action_score(unit, e, id)
			for other in battle.behind(unit, e, id):  # step 18b: whom a bolt goes on to, if it hits
				worth += action_score(unit, other, id) * battle.hit_chance(unit, e, unit.cell, Battle.NO_CELL, false, id) / 100.0
			var second := battle.second_target(unit, e) if Battle.is_plain(id) else null  # step 18c: Two at a swing
			if second != null:
				worth += action_score(unit, second, id)
			var after := battle.following_odds(unit, e, id)  # step 18d: the other hand's blow
			if not after.is_empty():
				worth += after[0] / 100.0 * (after[1].x + after[1].y) / 2.0
			if worth <= 0.0 and GameData.ACTIONS[id].get("sure", false):
				continue  # step 18e: nobody worth calling out
			var value := (worth - price) / ap
			if value > best_value:
				best_value = value
				best = [id, e]
	return best


## Step 18b: the tiles worth aiming an area action at: those the enemies in reach stand on and those next to them, in reach.
func _area_centers(unit: BattleUnit, targets: Array) -> Array:
	var cells: Array = []
	for e in targets:
		for c in battle.area_cells(e.cell):
			if not cells.has(c) and battle.in_range(unit, c, unit.cell) and (not battle.fog or battle.sees(unit, c)):  # step 34c
				cells.append(c)
	return cells


## What an action against this target is worth (step 17d): like attack_score, with the action's chance and damage,
## and what a hit leaves besides: the AP a daze or a sweep takes off (AP_DENIED_VALUE each), a shield hooked aside
## (half its defense, for everyone who strikes after), a push (a little), a shield bash's few points whatever the armor.
func action_score(unit: BattleUnit, target: BattleUnit, id: String) -> float:
	var a: Dictionary = GameData.ACTIONS.get(id, {})
	if id == "champions_challenge" or id == "loose" or id == "bring_me_its_head":
		return 0.0  # step 38f: _grave_start's; step 38h: _goblin_start's
	if id == "bay":
		return 0.0  # step 43b: _animal_start's
	if id == "stand_him_off":  # the last thing of a turn, with too little left to bite
		return 3.0 if target.stood_off == null and not target.is_fleeing() and unit.ap < unit.data.attack_ap() + 3 else 0.0
	if id == "hold_at_bay":  # step 43c: so too, on whoever would walk past it
		return 4.0 if not target.rooted and not target.is_fleeing() and not target.data.weapon()["ranged"] and unit.ap < unit.data.attack_ap() + 3 else 0.0
	if id == "drag_him_out":  # out of their line, into the company's hands
		var ours := battle.units.filter(func(o): return o != unit and o.team == unit.team and o.is_alive() and not o.is_fleeing() and BattleGrid.manhattan(o.cell, unit.cell) <= 2).size()
		return 0.0 if battle.immovable(target) else 2.0 + 2.0 * mini(ours, 3) + 1.5 * battle.mates_beside(target).size()
	# Step 43f, the peoples' own: a voice for whoever may listen, a pair round whoever a friend is at, a stone.
	if id == "far_cry":
		return (1.0 - battle.morale_chance(target, battle.mech.voice_nerve(unit, target, true)) / 100.0) * NERVE_VALUE if not target.is_fleeing() else 0.0
	if id == "lead_astray":
		return (1.0 - battle.morale_chance(target, battle.mech.voice_nerve(unit, target, false)) / 100.0) * (3.0 + 1.5 * battle.mates_beside(target).size())
	if id == "the_third_cry":
		return target.data.max_ap * AP_DENIED_VALUE * 0.6
	if id == "drop_a_stone":
		var stone := (GameData.STONE_DAMAGE.x + GameData.STONE_DAMAGE.y) / 2.0
		return stone + GameData.STONE_AP * AP_DENIED_VALUE + (12.0 if stone >= target.data.hp else 0.0)
	if id == "between_them":
		var at_them := battle.units.filter(func(o): return o != unit and o.team == unit.team and o.is_alive() and not o.is_fleeing() and BattleGrid.manhattan(o.cell, target.cell) == 1).size()
		return 0.0 if target.between or target.is_fleeing() else 2.5 * at_them
	if id == "undermine":  # step 43e: whoever would walk, before they get here
		return 0.0 if target.rooted or target.is_fleeing() or target.data.weapon()["ranged"] or _adjacent_enemies(target, target.cell) > 0 else 5.0
	if id == "mark_for_the_brood":
		return 0.0  # step 38b: _brood_start's
	if ["breathe_fire", "all_at_one"].has(id):
		return 0.0  # step 46b: _bridge_start's
	if id == "call_by_name":
		return (1.0 - battle.morale_chance(target, GameData.NERVE_BONUS) / 100.0) * NERVE_VALUE
	if id == "snatch_up":  # step 41i: out of their line, and a fall
		return battle.hit_chance(unit, target, unit.cell, Battle.NO_CELL, false, id) / 100.0 * (0.1 if battle.immovable(target) else 1.0) \
			* ((GameData.SNATCH_DAMAGE.x + GameData.SNATCH_DAMAGE.y) / 2.0 + battle.ap_lost(unit, "sweep") * AP_DENIED_VALUE + 1.5 * battle.mates_beside(target).size())
	if id == "song_over_the_water":  # step 41j
		return (1.0 - battle.morale_chance(target, GameData.SONG_NERVE) / 100.0) * (4.0 + 1.5 * battle.mates_beside(target).size())
	if id == "tickle":
		return battle.hit_chance(unit, target, unit.cell, Battle.NO_CELL, false, id) / 100.0 * (GameData.TICKLE_AP * AP_DENIED_VALUE + 2.0)
	if id == "pull_to_the_water" or id == "comb_the_water":
		return 0.0  # step 41j: _pond_start's
	if id == "drag_under":
		var under := (GameData.DROWN_DAMAGE.x + GameData.DROWN_DAMAGE.y) / 2.0
		return battle.hit_chance(unit, target, unit.cell, Battle.NO_CELL, false, id) / 100.0 * (0.1 if battle.immovable(target) else 1.0) \
			* (under + target.data.max_ap * AP_DENIED_VALUE * 0.6 + (12.0 if under >= target.data.hp else 0.0))
	if id == "lungful":
		return battle.hit_chance(unit, target, unit.cell, Battle.NO_CELL, false, id) / 100.0 * GameData.COLD_AP * AP_DENIED_VALUE
	if id == "acid_spatter" or id == "bronze_rain":
		return 0.0  # step 38d: _web_start's; step 41i: _flock_start's
	if id == "reel_in":  # step 38d: out of his line, toward its fangs
		return 3.0 + 1.5 * battle.mates_beside(target).size()
	if id == "call_them_out":  # step 18e: only to draw a melee enemy off one of its side in a worse state than itself
		if target.called_by != null or target.is_fleeing() or target.data.weapon()["ranged"]:
			return 0.0
		var weaker := battle.units.any(func(o): return o != unit and o.team == unit.team and o.is_alive() and o.data.hp < unit.data.hp \
			and BattleGrid.manhattan(o.cell, target.cell) == 1)
		return CALL_OUT_VALUE if weaker else 0.0
	var chance := battle.hit_chance(unit, target, unit.cell, Battle.NO_CELL, false, id) / 100.0
	var score := 0.0
	var avg := 0.0
	if id == "shield_bash":
		avg = (GameData.SHIELD_BASH_DAMAGE.x + GameData.SHIELD_BASH_DAMAGE.y) / 2.0
	elif not a.get("no_damage", false):
		var r := battle.damage_range(unit, target, id)
		avg = (r.x + r.y) / 2.0
		var worn := battle.wear_range(unit, target, id)  # step 20a-1: armor worn brings the next blows closer
		score += chance * (worn.x + worn.y) / 2.0 * ARMOR_WEAR_VALUE
	if id == "hack_away":  # step 33b-2: two chops
		score += chance * avg
	if id == "two_at_once":  # step 38g: two axes, the second at whoever stands beside the first
		var other := battle.mech.second_mark(unit, target)
		if other != null:
			var r := battle.damage_range(unit, other, id)
			var w := battle.wear_range(unit, other, id)
			score += battle.hit_chance(unit, other, unit.cell, Battle.NO_CELL, false, id) / 100.0 * (r.x + r.y + (w.x + w.y) * ARMOR_WEAR_VALUE) / 2.0
		else:
			score *= 2.0
	if id == "make_an_example" and battle.damage_range(unit, target, id).y >= target.data.hp:
		score += chance * (8.0 if avg >= target.data.hp else 4.0)
	if id == "skull_splitter":  # what lands on the head more often than a plain blow
		var raw := unit.data.weapon_damage()
		var on_head := battle._blow_outcome(unit, target, (raw.x + raw.y) / 2, id, true)
		score += chance * int(a["head_hit"]) / 100.0 * (on_head.x + on_head.y * ARMOR_WEAR_VALUE - avg)
	if ["skull_splitter", "make_an_example", "eye_shot", "shoot_from_behind"].has(id) and unit.ap < 2 * unit.data.attack_ap():
		score *= float(battle.ability_ap(unit, id)) / unit.data.attack_ap()  # the AP a plain blow would leave buy nothing
	if battle.grievous_min(unit, id) > 0 and target.bleeds_on() and target.bleed_turns <= 0 and avg >= battle.grievous_min(unit, id):
		score += chance * GameData.BLEED_DAMAGE * GameData.BLEED_TURNS * 0.7  # step 33b-2: a grievous wound bleeds on
	score += chance * avg
	if id == "rake_the_line":  # step 43c: and whoever stands at their sides
		for o in battle.mech.line_of(unit, target).slice(1):
			var there := battle.damage_range(unit, o, id)
			score += battle.hit_chance(unit, o, unit.cell, Battle.NO_CELL, false, id) / 100.0 * ((there.x + there.y) / 2.0 + battle.ap_lost(unit, "sweep") * AP_DENIED_VALUE)
	if id == "stoop":  # step 43f: rather on somebody alone than into the middle of them
		score -= 1.5 * battle.mates_beside(target).size()
	if id == "one_each":
		var second := battle.mech.other_mark(unit, target)
		var bite := battle.damage_range(unit, second, id)
		score += battle.hit_chance(unit, second, unit.cell, Battle.NO_CELL, false, id) / 100.0 * (bite.x + bite.y) / 2.0
	if id == "run_down":  # step 43b
		var path: Array = battle.mech.run_path(unit, target, battle.mech.act_range(unit, id))
		score = (score + chance * path.size() * (2 if target.is_fleeing() else 1) + 2.0) * float(battle.path_risk(unit, path)["p_pass"])
	if id == "charge" or id == "raiders_rush":  # step 38e: every tile adds to it, if nothing stops it on the way
		var way: Array = battle.mech.run_path(unit, target, battle.mech.act_range(unit, id), battle.mech.rush_end(unit))
		score = (score + chance * mini(GameData.CHARGE_MAX, way.size()) + 2.0) * float(battle.path_risk(unit, way)["p_pass"])
	if id == "stab_and_scurry":  # step 38h: as a wolf's Harry
		score += 3.0 if unit.ap - battle.ability_ap(unit, id) < unit.data.attack_ap() else -1.0
	if id == "shoot_from_behind":
		score += 2.0 if battle.known_enemies(unit).any(func(e): return e.data.weapon()["ranged"]) else 0.0
	if id == "harry":  # step 38c: the last bite of the turn, then out of reach
		score += 2.5 if unit.ap - battle.ability_ap(unit, id) < unit.data.attack_ap() else -3.0
	if avg >= target.data.hp:
		score += 12.0 * chance
	elif not target.is_fleeing():
		match str(a.get("on_hit", "")):
			"daze":
				score += chance * battle.ap_lost(unit, "daze") * AP_DENIED_VALUE
			"off_balance":
				score += chance * battle.ap_lost(unit, "sweep") * AP_DENIED_VALUE
			"pull":  # step 33b-2: off balance, and dragged closer (a little)
				score += chance * (battle.ap_lost(unit, "pull_down") * AP_DENIED_VALUE + 0.5)
			"hook":
				if target.data.has_shield() and not target.shield_hooked:
					score += chance * target.data.shield_defense(false) / 2.0
			"push":
				score += chance * 1.0
				if id == "drive_them_off" and not battle.immovable(target) and battle.mates_near_foe(unit, target):
					score += chance * 4.0  # step 43c: off a friend's throat
			"swing_round":  # step 18c: the AP it costs them, a little for the place
				score += chance * GameData.DAZE_AP * AP_DENIED_VALUE
			"opened":  # worth what it adds to a blow they can still make this turn
				var left := unit.ap - battle.ability_ap(unit, id)
				if not target.opened and left >= unit.data.attack_ap():
					var now := battle.hit_chance(unit, target, unit.cell)
					var guard := maxi(0, battle.target_defense(unit, target, false))
					score += chance * mini(95 - now, guard) / 100.0 * battle.expected_damage(unit, target)
			"net":  # step 18g-2: as a stake, and everyone hits it more often
				if not target.rooted and not target.data.is_object():
					score += chance * ((1.0 if target.data.weapon()["ranged"] else ROOT_VALUE) + 1.0)
			"eye":  # step 38h: whoever they strike next
				if not target.blinded:
					score += chance * (2.0 + GameData.DIRT_LESS / 100.0 * (target.data.weapon_damage().x + target.data.weapon_damage().y) / 2.0)
			"dirt":  # what it takes off one of the target's blows (its second may go elsewhere, and a fall ends them all)
				if not target.blinded:
					score += chance * GameData.DIRT_LESS / 100.0 * battle.expected_damage(target, unit)
			"root", "hamstring", "grip":  # step 18b (step 29: the gold ants' grip): worth most against one who must walk to strike, little against an archer
				if not target.rooted and not target.data.is_object():
					score += chance * (1.0 if target.data.weapon()["ranged"] else ROOT_VALUE)
			"hand":  # step 43b: a shot or two that will not come
				if not target.hand_hurt:
					score += chance * 7.0
			"gap":
				score += chance * (battle.ap_lost(unit, "sweep") * AP_DENIED_VALUE + 5.0)  # (and the hole in their line)
			"turn":
				if battle.mech.turn_cell(unit, target) != Battle.NO_CELL:
					score += chance * (6.0 if battle.mates_beside(target).size() > 0 else 3.0)  # out of their line, toward its own
			"worry":  # step 43a: worth something against whoever has to walk
				if not target.worried and not target.rooted:
					score += chance * (0.5 if target.data.weapon()["ranged"] else 1.5)
			"knees":
				if not target.kneeling:
					score += chance * (battle.ap_lost(unit, "sweep") * AP_DENIED_VALUE + 3.0)
			"chill":  # step 38f
				score += chance * (GameData.COLD_AP * AP_DENIED_VALUE + 0.5)
			"foul":
				score += chance * target.data.shield_defense(false) / 2.0
			"grave_grip":
				if not target.data.never_tires() and not target.cold_grip:
					score += chance * (5.0 if target.fatigue * 2 > target.max_fatigue else 2.5)
			"drain":
				var due := (GameData.CROWN_DRAIN.x + GameData.CROWN_DRAIN.y) / 2.0
				score += chance * (minf(due, target.data.hp) + minf(due, unit.data.max_hp - unit.data.hp) * 0.7 + (12.0 if due >= target.data.hp else 0.0))
			"ram":  # step 38g
				score += chance * (1.0 + (GameData.BLEED_DAMAGE * GameData.BLEED_TURNS * 0.7 if target.bleeds_on() and target.bleed_turns <= 0 else 0.0))
			"throw_down":
				if not battle.immovable(target) and target.ap_penalty <= 0:
					score += chance * (GameData.DAZE_AP + battle.ap_lost(unit, "sweep")) * AP_DENIED_VALUE
			"toss":  # step 38e: off balance, and behind it
				if not battle.immovable(target):
					score += chance * (battle.ap_lost(unit, "sweep") * AP_DENIED_VALUE + battle.mates_beside(target).size())
			"barge":
				if not battle.immovable(target):
					var dir: Vector2i = (target.cell - unit.cell).sign()
					var row := [battle.unit_at(target.cell + dir), battle.unit_at(target.cell + dir * 2)]
					var hit_one := row.any(func(o): return o != null and o.team != unit.team)
					score += chance * (2.0 + (2.0 * battle.ap_lost(unit, "sweep") * AP_DENIED_VALUE if hit_one else 0.0))
			"cocoon":  # step 38d (mostly _web_start's)
				score += chance * 18.0
			"bone":  # step 38c: every turn from now on
				if not target.bone_broken:
					score += chance * GameData.BROKEN_BONE_AP * AP_DENIED_VALUE * 2.0
			"fling":
				if not battle.immovable(target):
					var there := battle.unit_at(target.cell + (target.cell - unit.cell).sign())
					score += chance * battle.ap_lost(unit, "sweep") * AP_DENIED_VALUE * (2.0 if there != null and there.team != unit.team else 1.0 if there == null else 0.2)
			"haul":  # step 38b: out of their line, among its own
				score += chance * (1.5 + 1.5 * battle.mates_beside(target).size() + battle.mates_beside(unit).size())
			"crush":
				if target.layer_condition(false) >= 0:
					score += chance * 4.0
			"straps":  # step 43f: the armor every blow after it does not meet
				var claws := unit.data.weapon_damage()
				score += chance * minf(target.body_now(), (claws.x + claws.y) / 2.0 * GameData.STRAPS_TIMES) * ARMOR_WEAR_VALUE
			"wings":  # so that whoever is stuck beside them may walk
				if not target.winged:
					score += chance * (2.0 + 1.5 * battle.units.filter(func(o): return o.team == unit.team and o.is_alive() and bool(o.data.weapon()["ranged"]) and BattleGrid.manhattan(o.cell, target.cell) == 1).size())
			"etch":  # step 43e: a quarter of what that weapon has still to do
				score += chance * 5.0
			"splinter":
				if target.data.has_shield() and not target.shield_split:
					score += chance * target.data.shield_defense(false) / 2.0
			"nerve":
				if not battle.feels_no_fear(target):
					score += chance * (1.0 - battle.morale_chance(target, GameData.NERVE_BONUS) / 100.0) * NERVE_VALUE
	if id == "shield_bash":
		score += chance * 1.0  # and its push
	if id == "two_hunters" and battle.mech.second_hunter(unit, target):  # step 43d: the handler's blow with it
		score += battle.hit_chance(unit.handler, target, unit.handler.cell, Battle.NO_CELL, true) / 100.0 * battle.expected_damage(unit.handler, target)
	if target.data.weapon()["ranged"]:
		score += 1.5
	if target.is_fleeing():
		score *= 0.6
	if target.vip:
		score = score * 1.3 + 3.0
	return _scented(unit, target, score)


## Step 38b: the queen's mark draws every ant, the soldiers most.
func _scented(unit: BattleUnit, target: BattleUnit, score: float) -> float:
	if maxi(target.shiny_until, target.head_until) >= battle.round_number and GameData.kin_of(unit.data.kit_id) == "goblins":
		return score * 1.25 + 1.0  # step 38h
	if target.hunted_until >= battle.round_number and GameData.kin_of(unit.data.kit_id) == "orcs":
		return score * 1.25 + 1.0  # step 38g
	if not battle.mech.marked(target, unit):
		return score
	return score * (1.8 if unit.data.knows("soldier_caste") else 1.25) + 1.0


## Step 19d: what spending "cost" fatigue is worth, in points of damage: FATIGUE_PRICE a point, more the more tired it
## would leave them (up to 1 + TIRED_WEIGHT times, with the pool spent). Nothing for the undead, nor for whoever flees.
func fatigue_price(unit: BattleUnit, cost: int) -> float:
	if cost <= 0 or unit.data.never_tires() or Game.debug_plain_ai:
		return 0.0
	var tired := clampf(float(unit.fatigue + cost) / float(maxi(1, unit.max_fatigue)), 0.0, 1.0)
	return cost * FATIGUE_PRICE * (1.0 + TIRED_WEIGHT * tired)


## Whether it may catch its breath at all: not fleeing, not a VIP, not undead, no enemy next to it (who would strike).
func _may_rest(unit: BattleUnit) -> bool:
	if unit.is_fleeing() or unit.data.never_tires() or unit.vip:
		return false
	# Step 33h: an enemy beside it too spent to strike even after its own breath is no threat (two worn-out fighters
	# side by side, each waiting for the other, deadlocked a balance run for a thousand rounds).
	var threats := battle.zoc_threats(unit, unit.cell).filter(func(e): return _could_strike(e))
	return threats.is_empty() and battle.can_use_ability(unit, GameData.REST_ACTION)


## Step 33h: whether "e" could afford its blow at its next turn, with the breath that turn gives back.
func _could_strike(e: BattleUnit) -> bool:
	if e.data.never_tires():
		return true
	return maxi(0, e.fatigue - e.data.turn_fatigue_recovery()) + battle.blow_fatigue(e) <= e.max_fatigue


## Step 19c, widened in 19d: it catches its breath at the start of its turn when it cannot attack anyone this turn
## (from here or after a walk) and either cannot afford its weapon's blow or has REST_WHEN_TIRED of its pool spent; it
## then walks up later with its breath back. Never with an enemy next to it.
func should_catch_breath(unit: BattleUnit) -> bool:
	if not _may_rest(unit):
		return false
	if not battle.can_afford(unit, battle.blow_fatigue(unit)):
		return true
	if Game.debug_plain_ai or unit.fatigue < ceili(unit.max_fatigue * REST_WHEN_TIRED):
		return false
	return best_action(unit).is_empty() and path_to_attack_position(unit).is_empty()


## Step 19d: at the end of its turn, with nothing left to do and nobody next to it, it catches its breath when it has
## more fatigue than the start of its next turn will give back (else the breath is wasted, and only clutters the log).
func should_rest_at_end(unit: BattleUnit) -> bool:
	if Game.debug_plain_ai or unit.resting or not _may_rest(unit):
		return false
	return unit.fatigue > unit.data.turn_fatigue_recovery()


## Step 18e: the War Cry frightens enemies now: worth it with two or more near.
func _should_war_cry(unit: BattleUnit) -> bool:
	return battle.can_use_ability(unit, "war_cry") and battle.war_cry_targets(unit).size() >= 2


## Step 18e, before the fight: the horn when its side wavers, a wound bound while nobody is next to them, and an archer caught
## in melee slips to a tile where nobody is. (It does not trade places yet: 18h.)
func _skill_start(unit: BattleUnit) -> void:
	if unit.is_fleeing() or not unit.is_alive() or not battle.units.has(unit):
		return
	if battle.can_use_ability(unit, "sound_the_horn"):
		var wavering := battle.units.filter(func(o): return o.team == unit.team and o.is_alive() and o.morale != GameData.Morale.STEADY and not o.data.is_object())
		if wavering.size() >= 2 or wavering.any(func(o): return o.is_fleeing()):
			await battle.use_ability(unit, "sound_the_horn")
	if battle.can_use_ability(unit, "bitter_draught"):  # step 18g-2: for whoever is half spent, the most tired first
		var tired := battle.ability_targets(unit, "bitter_draught").filter(func(o): return o.fatigue * 2 > o.max_fatigue)
		if not tired.is_empty():
			tired.sort_custom(func(a, b): return a.fatigue > b.fatigue)
			await battle.use_ability(unit, "bitter_draught", tired[0])
	if battle.can_use_ability(unit, "wind_rider") and not battle.known_enemies(unit).is_empty() and best_action(unit).is_empty() \
			and path_to_attack_position(unit).is_empty():
		await battle.use_ability(unit, "wind_rider")  # nobody in reach: the wind may bring them there
	if _adjacent_enemies(unit, unit.cell) == 0:
		await _bind(unit)
		await _trade_places(unit)  # step 18h
	elif unit.data.weapon()["ranged"] and battle.can_use_ability(unit, "slip_past"):
		var away := battle.step_cells(unit).filter(func(c): return _adjacent_enemies(unit, c) == 0)
		if not away.is_empty():
			await battle.use_ability(unit, "slip_past", null, away[0])


## Step 18e, after it, with the AP left: a wound bound, then the heels in the mud with enemies next to them.
func _skill_end(unit: BattleUnit) -> void:
	if battle.is_over() or unit.is_fleeing() or not unit.is_alive() or not battle.units.has(unit):
		return
	await _bind(unit)
	if unit.low:
		return  # step 36a: still
	await _lay_snare(unit)  # step 18g-2
	if battle.can_use_ability(unit, "wrench_free"):  # step 38f: with AP to spare
		await battle.use_ability(unit, "wrench_free")
	if battle.can_use_ability(unit, "shield_the_brood"):  # step 38b: AP to spare beside an ant
		await battle.use_ability(unit, "shield_the_brood")
	if unit.data.hp * 2 < unit.data.max_hp and _adjacent_enemies(unit, unit.cell) > 0 and battle.can_use_ability(unit, "play_dead") \
			and battle.known_enemies(unit).any(func(e): return battle.exerts_zoc(e) and battle.has_other_prey(e, unit)):
		await battle.use_ability(unit, "play_dead")  # badly hurt, with others about to take the blows
		return
	if _adjacent_enemies(unit, unit.cell) > 0 and battle.can_use_ability(unit, "heels_in_the_mud") and stance_leaves_blow(unit, "heels_in_the_mud"):
		await battle.use_ability(unit, "heels_in_the_mud")


## Step 18g-2: a snare between them and the nearest enemy on foot, with nobody beside them yet.
func _lay_snare(unit: BattleUnit) -> void:
	if not battle.can_use_ability(unit, "set_a_snare") or _adjacent_enemies(unit, unit.cell) > 0:
		return
	var coming := battle.known_enemies(unit).filter(func(e): return battle.exerts_zoc(e) and BattleGrid.manhattan(e.cell, unit.cell) <= SNARE_NEAR)
	if coming.is_empty():
		return
	coming.sort_custom(func(a, b): return BattleGrid.manhattan(a.cell, unit.cell) < BattleGrid.manhattan(b.cell, unit.cell))
	var cells := battle.pick_cells(unit, "set_a_snare")
	cells.sort_custom(func(a, b): return BattleGrid.manhattan(a, coming[0].cell) < BattleGrid.manhattan(b, coming[0].cell))
	await battle.use_ability(unit, "set_a_snare", null, cells[0])


## Step 18h: from a quiet tile, takes the place of a friend beside them who is in a worse state at the front: below
## TRADE_HURT of their Health, with enemies next to them, and the trader with more Health left (by TRADE_MARGIN of its
## own) and a melee weapon, so the blows fall on someone fresh who can answer them. The worst hurt first.
func _trade_places(unit: BattleUnit) -> void:
	var friend := trade_pick(unit)
	if friend != null:
		await battle.use_ability(unit, "trade_places", friend)


## The friend to trade places with (see _trade_places), or null.
func trade_pick(unit: BattleUnit, id := "trade_places") -> BattleUnit:  # (step 38f: or a huscarl's Sworn swap)
	if not battle.can_use_ability(unit, id) or unit.data.weapon()["ranged"] or unit.vip:
		return null
	if unit.ap - battle.ability_ap(unit, id) < unit.data.attack_ap():
		return null  # the trade is worth it only with a blow after it
	var mine := float(unit.data.hp) / float(maxi(1, unit.data.max_hp))
	var hurt := battle.ability_targets(unit, id).filter(func(o):
		var theirs := float(o.data.hp) / float(maxi(1, o.data.max_hp))
		return not o.vip and not o.data.is_object() and theirs < TRADE_HURT and mine - theirs >= TRADE_MARGIN \
			and _adjacent_enemies(o, o.cell) > 0)
	if hurt.is_empty():
		return null
	hurt.sort_custom(func(a, b): return a.data.hp < b.data.hp)
	return hurt[0]


## Step 18e: binds the worst wound in reach, if it is below half the Health (step 23e-2: or bleeds hard).
func _bind(unit: BattleUnit) -> void:
	if not battle.can_use_ability(unit, "bind_the_wound"):
		return
	var hurt := battle.ability_targets(unit, "bind_the_wound").filter(func(o): return o.data.hp * 2 < o.data.max_hp \
		or o.bleed >= GameData.BLEED_DAMAGE * 2)
	if hurt.is_empty():
		return
	hurt.sort_custom(func(a, b): return a.data.hp < b.data.hp)
	await battle.use_ability(unit, "bind_the_wound", hurt[0])


func _enemy_within(unit: BattleUnit, distance: int) -> bool:
	for e in battle.known_enemies(unit):
		if e.is_alive() and not e.is_fleeing() and BattleGrid.manhattan(e.cell, unit.cell) <= distance:
			return true
	return false


## Attacks and moves while it has AP (steps 1 to 4 above).
func _fight(unit: BattleUnit) -> void:
	var interrupted := false
	if unit.vip and not unit.is_fleeing():
		await _keep_safe(unit)
		return
	for _i in 6:
		if battle.is_over() or not unit.is_alive() or not battle.units.has(unit):
			return
		if unit.is_fleeing():
			await flee(unit)
			return
		if unit.data.weapon()["ranged"] and battle.ammo_reason(unit) != "" and best_action(unit).is_empty():
			return  # step 33h: nothing left to shoot: it holds its ground (it walked to "firing positions" forever, a foe at its heels)
		var round_to := circle_pick(unit)
		if round_to != Battle.NO_CELL and not Game.debug_plain_ai:  # step 38c
			await battle.use_ability(unit, "circle_the_prey", null, round_to)
			continue
		var pick := best_action(unit)  # step 17d: any of its attacks, the plain blow among them
		# A shove only pushes: with a stance to take instead, the last AP go to the stance (17e: the AI shoved away
		# what it should have spent standing firm).
		if not pick.is_empty() and _pure_push(str(pick[0])) and take_stance(unit) != "":
			# Step 33h: a blow that does damage first, if it has one (a huscarl beside a spent archer shoved, then walled up
			# instead, every turn for a thousand rounds); else take_turn takes the stance next.
			pick = best_action(unit, true)
			if pick.is_empty():
				return
		if not pick.is_empty():
			await battle.use_ability(unit, pick[0], pick[1], pick[2] if pick.size() > 2 else Battle.NO_CELL)
			await battle.get_tree().create_timer(0.2).timeout
			continue
		# A unit already stopped by a free attack does not try to move again this turn.
		if interrupted:
			return
		var line_up := charge_setup(unit)  # step 38e: a boar steps into line first
		if not line_up.is_empty():
			await battle.perform_move(unit, line_up)
			interrupted = unit.cell != line_up[-1]
			if not interrupted:
				await _tusk_start(unit)
			continue
		if waits_in_hiding(unit) and battle.known_enemies(unit).is_empty():  # step 36a
			if not unit.low:
				await battle.use_ability(unit, "lie_low")
			unit.low_rounds += 1
			return
		if battle.garrison_holding(unit):
			return  # step 34c: a lair's garrison holds its ground at first
		# Step 36b: an unseen shooter with nobody it could walk to and shoot this turn stays down for the first shot; one who could, does (a shot
		# now is worth more than a surer one a turn later: the balance runs). The others wait for whoever they know of to come within a rush
		# (RUSH_NEAR tiles), and get up if nobody is that near.
		var unseen := unit.low and waits_in_hiding(unit) and not battle.side_sees(GameData.TEAM_PLAYER if unit.team == GameData.TEAM_ENEMY else GameData.TEAM_ENEMY, unit)
		var attack_path := path_to_attack_position(unit)
		if not attack_path.is_empty():
			await battle.perform_move(unit, attack_path)
			interrupted = unit.cell != attack_path[-1]
			continue
		if unseen and (unit.data.weapon()["ranged"] or _enemy_within(unit, RUSH_NEAR)):
			unit.low_rounds += 1
			return
		var den := cover_pick(unit) if not Game.debug_plain_ai else Battle.NO_CELL
		if den != Battle.NO_CELL:  # step 36b: on its way, into cover
			if den != unit.cell:
				await battle.perform_move(unit, BattleGrid.path_to(battle.move_flood(unit, battle.move_steps(unit, unit.ap)), den))
			if unit.is_alive() and battle.units.has(unit) and battle.can_use_ability(unit, "lie_low"):
				await battle.use_ability(unit, "lie_low")
				unit.low_rounds += 1
				return
			if unit.cell != den:
				interrupted = true
				continue
		var approach := path_to_approach(unit)
		if not approach.is_empty():
			await battle.perform_move(unit, approach)
		return


## Step 36a: how many of its turns in a battle a fighter lies in wait.
const LIE_LOW_ROUNDS := 3
## Step 36b: how near an enemy has to be for a melee fighter to stay down and wait to rush it.
const RUSH_NEAR := 6


## Step 36a: would "unit" lie low here (or stay so) rather than walk on? A shooter (step 36f: the light melee fighters only in an ambush: lying
## low while the others went on, they made their side weaker), or anyone of a lair's garrison that
## still holds its ground; beside cover, for LIE_LOW_ROUNDS turns at most. Never the undead, who do not hide, nor beasts.
func waits_in_hiding(unit: BattleUnit) -> bool:
	if not _may_hide(unit):
		return false
	if not battle.garrison_holding(unit) and not unit.data.weapon()["ranged"] and (unit.data.load_band() != "light" or battle.ambush == null):
		return false
	return unit.low or (battle.can_hide_here(unit) and battle.can_use_ability(unit, "lie_low"))


## Step 36b: the tile beside cover where a shooter with nobody in reach lies low for the first shot: one it can walk to with the AP to lie
## low left, out of the near sight of every enemy it knows, and no more than HIDE_BEHIND tiles behind where it would have walked anyway:
## a shooter who falls behind its line to hide costs its side more than the surprise is worth (the balance runs). NO_CELL if none.
const HIDE_BEHIND := 1.0
const HIDE_AT := 4  # as path_to_approach's archers


func cover_pick(unit: BattleUnit) -> Vector2i:
	var none := Battle.NO_CELL
	if unit.low or not _may_hide(unit) or not unit.data.weapon()["ranged"] or battle.ammo_reason(unit) != "" or unit.rooted:
		return none
	var spare := unit.ap - battle.ability_ap(unit, "lie_low")
	if spare < 0 or str(battle.revealed.get(unit, "")) == "this":
		return none
	var known := battle.known_enemies(unit).filter(func(e): return e.is_alive() and not e.data.is_object())
	var sources: Array = known.map(func(e): return e.cell) if not known.is_empty() else battle.search_cells(unit)
	if sources.is_empty():
		return none
	var field := battle.grid.distance_field(sources, unit.data.can_fly())
	var flood := battle.move_flood(unit, battle.move_steps(unit, spare))
	var best := none
	var walk := path_to_approach(unit)
	var best_score := _approach_score(field, unit.cell if walk.is_empty() else walk[-1], HIDE_AT) + HIDE_BEHIND + 0.01
	for c in [unit.cell] + flood.keys():
		var cell: Vector2i = c
		if not battle.grid.cover_beside(cell):
			continue
		var from := battle.hide_distance(unit, cell)
		if known.any(func(e): return BattleGrid.manhattan(e.cell, cell) <= from + 1):
			continue
		var risk := {"p_pass": 1.0, "damage": 0.0} if cell == unit.cell else _risk_of(unit, flood, cell)
		var score := _approach_score(field, cell, HIDE_AT) + (1.0 - float(risk["p_pass"])) * 3.0 + float(risk["damage"]) * 0.3
		if score < best_score - 0.001:
			best_score = score
			best = cell
	return best


## Step 36a: may "unit" lie low at all in this battle (whatever the ground where it stands)?
func _may_hide(unit: BattleUnit) -> bool:
	if Game.debug_no_company_hiding and unit.team == GameData.TEAM_PLAYER:
		return false
	if Game.debug_plain_ai or Game.debug_no_hiding or not battle.fog or unit.is_fleeing() or unit.vip or unit.data.has_trait("undead") or unit.low_rounds >= LIE_LOW_ROUNDS:
		return false
	return GameData.kit_race(unit.data.kit_id) != "beast"


## Step 33h: an action that only pushes and does no damage (the Shield shove).
static func _pure_push(id: String) -> bool:
	return str(GameData.ACTIONS.get(id, {}).get("on_hit", "")) == "push" and bool(GameData.ACTIONS.get(id, {}).get("no_damage", false))


## Best target that can be attacked from "from_cell", or null.
func best_target(unit: BattleUnit, from_cell: Vector2i, available_ap: int) -> BattleUnit:
	if available_ap < unit.data.attack_ap() or unit.is_fleeing() or not battle.can_afford(unit, battle.blow_fatigue(unit)):
		return null
	var best: BattleUnit = null
	var best_score := -INF
	for e in battle.known_enemies(unit):
		var enemy: BattleUnit = e
		if not battle.reaches(unit, enemy.cell, from_cell) or not battle.may_strike(unit, enemy):
			continue
		var score := attack_score(unit, enemy, from_cell)
		if score > best_score:
			best_score = score
			best = enemy
	return best


## Expected damage, with a bonus for the chance of bringing the target down.
func attack_score(unit: BattleUnit, target: BattleUnit, from_cell: Vector2i) -> float:
	battle.walking_there = from_cell != unit.cell and battle.walk_steps < 0  # step 36b (path_to_attack_position says how long the walk is)
	var chance := battle.hit_chance(unit, target, from_cell) / 100.0
	var avg_dmg := battle.expected_damage(unit, target)
	var worn := battle.wear_range(unit, target)  # step 20a-1
	battle.walking_there = false
	var score := chance * (avg_dmg + (worn.x + worn.y) / 2.0 * ARMOR_WEAR_VALUE)
	if avg_dmg >= target.data.hp:
		score += 12.0 * chance
	if unit.data.knows("knife_in_the_back") and battle.mech.in_the_back(unit, target, from_cell) and from_cell != unit.cell:
		score *= 1.8  # step 38h: it goes round to their back
	if target.data.weapon()["ranged"]:
		score += 1.5  # frail archers are preferred targets
	if target.is_fleeing():
		score *= 0.6  # whoever flees no longer threatens anyone
	if battle.bridge != null and (target.gathered or BattleBridge.is_hand(target)):
		score *= 3.0  # step 46b: the hand puts the heads back, and a wound turns a swallowed fire on them
	if target.vip:
		score = score * 1.3 + 3.0  # the one the company must protect: the enemies go for them
	return _scented(unit, target, score)


## Path to the best tile from which it can still attack this turn.
func path_to_attack_position(unit: BattleUnit) -> Array:
	return attack_plan(unit)[0]


## Step 43d, Reads the pack: whom "unit" would go for if its turn came now: whoever it would strike or walk to strike, else the nearest it knows of (null:
## nobody). Nothing is changed by asking.
func prey_of(unit: BattleUnit) -> BattleUnit:
	var had := [unit.ap, unit.free_steps]
	unit.ap = unit.data.max_ap
	unit.free_steps = battle.turn_free_steps(unit)
	var prey := best_target(unit, unit.cell, unit.ap)
	if prey == null:
		prey = attack_plan(unit)[1]
	unit.ap = had[0]
	unit.free_steps = had[1]
	if prey == null:
		var best_key := []
		for e in battle.known_enemies(unit).filter(func(o): return o.is_alive() and not o.data.is_object()):
			var key := [BattleGrid.manhattan(e.cell, unit.cell), e.number]
			if prey == null or key < best_key:
				prey = e
				best_key = key
	return prey


## The same as path_to_attack_position, with whom it is for: [path, enemy] ([[], null]: no such tile).
func attack_plan(unit: BattleUnit) -> Array:
	var w := unit.data.weapon()
	if _holds_back(unit):
		return [[], null]  # step 38b
	if unit.ap < unit.data.attack_ap() or not battle.can_afford(unit, battle.blow_fatigue(unit)):
		return [[], null]
	# Step 19c: walks only as far as leaves the breath for the blow.
	var max_steps := battle.move_steps(unit, unit.ap - unit.data.attack_ap(), battle.blow_fatigue(unit))
	if max_steps <= 0:
		return [[], null]
	var flood := battle.move_flood(unit, max_steps)
	var best_cell := unit.cell
	var best_enemy: BattleUnit = null
	var best_score := -INF
	for c in flood:
		var cell: Vector2i = c
		if cell == unit.cell:
			continue
		var steps: int = flood[c]["dist"]
		var danger := _adjacent_enemies(unit, cell)
		var risk := _risk_of(unit, flood, cell)
		for e in battle.known_enemies(unit):
			var enemy: BattleUnit = e
			if not battle.reaches(unit, enemy.cell, cell) or not battle.may_strike(unit, enemy):
				continue
			# If a free attack stops the path halfway, the planned attack does not happen.
			battle.walk_steps = steps  # step 36b: a rush out of hiding
			var worth := attack_score(unit, enemy, cell)
			battle.walk_steps = -1
			var score: float = worth * float(risk["p_pass"]) - float(risk["damage"]) * 0.7 - steps * 0.3
			if w["ranged"]:
				score -= danger * 4.0
			if score > best_score:
				best_score = score
				best_cell = cell
				best_enemy = enemy
	if best_cell == unit.cell:
		return [[], null]
	return [BattleGrid.path_to(flood, best_cell), best_enemy]


## Path to close in on the enemies.
func path_to_approach(unit: BattleUnit) -> Array:
	if _holds_back(unit):
		return []  # step 38b
	var max_steps := battle.move_steps(unit, unit.ap)
	if max_steps <= 0:
		return []
	var sources: Array = []
	for e in battle.known_enemies(unit):
		if battle.may_strike(unit, e):  # step 18e: called out, it goes for who called
			sources.append(e.cell)
	if unit.data.knows("soldier_caste"):  # step 38b: the soldiers go for whom the queen marked
		var prey := battle.known_enemies(unit).filter(func(e): return battle.mech.marked(e, unit) and battle.may_strike(unit, e))
		if not prey.is_empty():
			sources = prey.map(func(e): return e.cell)
	if sources.is_empty() and battle.fog:
		sources = battle.search_cells(unit)  # step 34c: nobody known: where they were last seen, else toward their side
	if sources.is_empty():
		return []
	# A cargo's wagon draws half of the melee fighters: they go for the loot, not the nearest foe.
	var wagon := _wagon_for(unit)
	if wagon != null:
		sources = [wagon.cell]
	var field := battle.grid.distance_field(sources, unit.data.can_fly())
	# Archers stop at ~4 tiles; two-handed spears and polearms stay at 2 (behind the front line).
	var w := unit.data.weapon()
	var ideal: int = 4 if w["ranged"] else unit.data.max_range()
	var flood := battle.move_flood(unit, max_steps)
	var best_cell := unit.cell
	var best_score := _approach_score(field, unit.cell, ideal)
	for c in flood:
		var cell: Vector2i = c
		var steps: int = flood[c]["dist"]
		var risk := _risk_of(unit, flood, cell)
		var score := _approach_score(field, cell, ideal) + steps * 0.05
		score += float(risk["damage"]) * 0.3 + (1.0 - float(risk["p_pass"])) * 3.0
		if score < best_score - 0.001:
			best_score = score
			best_cell = cell
	if best_cell == unit.cell:
		return []
	return BattleGrid.path_to(flood, best_cell)


## A VIP (an escort's client): strikes at an enemy already in reach, else keeps away from the enemies,
## close to its own side, and strikes if one is in reach there.
func _keep_safe(unit: BattleUnit) -> void:
	var pick := best_action(unit)
	if pick.is_empty():
		var path := path_to_safety(unit)
		if not path.is_empty():
			await battle.perform_move(unit, path)
		if battle.is_over() or not unit.is_alive() or not battle.units.has(unit):
			return
		pick = best_action(unit)
	if not pick.is_empty():
		await battle.use_ability(unit, pick[0], pick[1], pick[2] if pick.size() > 2 else Battle.NO_CELL)


## Path to the safest tile in reach: far from the enemies (up to 6 tiles counts), next to its own
## side, without free attacks on the way.
func path_to_safety(unit: BattleUnit) -> Array:
	var max_steps := battle.move_steps(unit, unit.ap)
	if max_steps <= 0:
		return []
	var flood := battle.move_flood(unit, max_steps)
	var best_cell := unit.cell
	var best_score := _safety_score(unit, unit.cell, 0, 0)
	for c in flood:
		var cell: Vector2i = c
		var score := _safety_score(unit, cell, flood[c]["dist"], int(flood[c].get("risk", 0)))
		if score < best_score - 0.001:
			best_score = score
			best_cell = cell
	if best_cell == unit.cell:
		return []
	return BattleGrid.path_to(flood, best_cell)


## Lower is safer.
func _safety_score(unit: BattleUnit, cell: Vector2i, steps: int, risk: int) -> float:
	var nearest := 99
	for e in battle.known_enemies(unit):
		if e.is_alive() and not e.is_fleeing():
			nearest = mini(nearest, BattleGrid.manhattan(e.cell, cell))
	var friends := 0
	for dir in BattleGrid.DIRS:
		var other := battle.unit_at(cell + dir)
		if other != null and other != unit and other.team == unit.team:
			friends += 1
	return -mini(nearest, 6) * 2.0 - friends * 0.8 + risk * 5.0 + steps * 0.05


## The enemy's cargo wagon this unit goes after (see path_to_approach), or null: half of the melee
## fighters (by their number: step 40c, their names are in each PC's own language) go for it while it stands.
func _wagon_for(unit: BattleUnit) -> BattleUnit:
	if unit.data.weapon()["ranged"] or battle.number_of(unit) % 2 == 1:
		return null
	for e in battle.known_enemies(unit):
		if e.vip and e.data.is_object() and e.is_alive():
			return e
	return null


## Fleeing: runs to its own edge; a unit that starts its turn on it escapes the battle.
func flee(unit: BattleUnit) -> void:
	var edge := battle.flee_edge_x(unit.team)
	if unit.rooted:
		return  # step 18b: staked to the ground, even at the very edge
	if unit.cell.x == edge:
		await battle.escape(unit)
		return
	var max_steps := battle.move_steps(unit, unit.ap)
	if max_steps <= 0:
		return
	var flood := battle.move_flood(unit, max_steps)
	var best_cell := unit.cell
	var best_score := _flee_score(unit, unit.cell, edge, 0, 0)
	for c in flood:
		var cell: Vector2i = c
		var score := _flee_score(unit, cell, edge, flood[c]["dist"], int(flood[c].get("risk", 0)))
		if score < best_score - 0.001:
			best_score = score
			best_cell = cell
	if best_cell != unit.cell:
		await battle.perform_move(unit, BattleGrid.path_to(flood, best_cell))


func _flee_score(unit: BattleUnit, cell: Vector2i, edge: int, steps: int, risk: int) -> float:
	return absi(cell.x - edge) * 3.0 + risk * 4.0 + _adjacent_enemies(unit, cell) * 2.0 + steps * 0.05


## Risk of the path to "cell" (only computed for real if the path leaves a zone of control).
func _risk_of(unit: BattleUnit, flood: Dictionary, cell: Vector2i) -> Dictionary:
	if int(flood[cell].get("risk", 0)) == 0:
		return {"p_pass": 1.0, "damage": 0.0}
	return battle.path_risk(unit, BattleGrid.path_to(flood, cell))


func _approach_score(field: Dictionary, cell: Vector2i, ideal: int) -> float:
	if not field.has(cell):
		return INF
	var d: int = field[cell]
	return absf(float(d - ideal))


func _adjacent_enemies(unit: BattleUnit, cell: Vector2i) -> int:
	var n := 0
	for e in battle.known_enemies(unit):
		if BattleGrid.manhattan(e.cell, cell) == 1:
			n += 1
	return n
