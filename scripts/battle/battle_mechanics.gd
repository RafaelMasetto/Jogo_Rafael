extends RefCounted
## Step 38a (docs/monster_kits.md): the shared mechanics of the monsters' kits, each built once for every kit that uses it.
## Battle holds one (Battle.mech) and calls it at the right moments; the kits' actions (38b on) call the functions here:
##
##   Summon      summon(), edge_cells(), cells_round(), bodies_near(), take_body()
##   Aura        GameData.AURAS: aura(), steadfast(), kept_by_leader(), aura_lines()
##   Bond        GameData.BONDS: bond_of(), break_bonds()
##   Interpose   stand_guard(), interposer()
##   Burrow      burrow(), surface_cells(), surface()
##   Leap        leap_cells(), leap()
##   Charge      run_path(), charge_into(); run_through(), charge_through()
##   Cocoon      wrap(), cut_free()
##   Ground      lay_ground(), extra_steps(), end_on_ground() (the tiles are BattleGrid.ground)
##   Taunt       taunt() (as Call them out, from afar)
##   Rise again  GameData.REASSEMBLE: note_fall(), raise_bones(), scatter_bones()
##   Armor wear  knock_armor()
##   The goblins scapegoat(), whip(), crack_the_whip(), loose(), net_them(), royal_flight(), counting() (step 38h)
##   The orcs    order_prey(), blood_oath(), make_an_example(), orc_kill(), drive_them_forward(), hunt_the_chief(), plant_banner(),
##               tear_down(), earth_shaker() (step 38g)
##   The undead  locked_up(), shot_stopped(), follow(), chill(), oath(), raise_the_fallen(), wake_the_host() (step 38f)
##   The boars   toss(), barge(), run_plans(), shake_off() (step 38e)
##   The pond    is_water(), by_water(), drown(), swim(), sluice_cells(), walk_to_water(), drink_in() (step 41j)
##   The birds   bronze_rain(), take_wing(), flutter(), din(), clatter(), foul_cells() (step 41i)
##   The spiders reel_in(), acid_spatter(), burn(), scuttle_cells(), scuttle(), spawn(), silk_cells(), poison_turns() (step 38d)
##   The wolves  back_off(), circle_cells(), circle(), hunt_prey(), call_the_hunt(), break_bone(), fling() (step 38c)
##   The ants    grip(), check_holds(), haul_cell(), haul(), scent_hits(), rally(), rally_scent(), call_the_brood() (step 38b)
## and what several of them need: AP lost for more than a turn (weaken()).
##
## The rules' tests run without a scene: whatever shows or says something checks for one (_say, _float).

## Where a fighter under the ground is: off the board, near nobody.
const UNDERGROUND := Vector2i(-2000, -2000)

var battle: Battle
## The skeletons that may stand up again: {"unit", "cell", "round" (when they rise)}.
var bones: Array = []
## Everyone who fell in this battle, where they lie: {"unit", "cell"} (a corpse raised is taken out, see take_body).
var fallen: Array = []
## Step 38h: the snares a goblin snarer set, which hold whoever steps in for the rest of that turn: tile -> true.
var deep_snares := {}


func _init(owner_battle: Battle) -> void:
	battle = owner_battle


func _say(text: String) -> void:
	if battle.hud != null:
		battle.hud.log_message(text)


func _float(u: BattleUnit, text: String, color := Color(0.95, 0.85, 0.5)) -> void:
	if battle.hud != null:
		battle._float_text(u, text, color, 26.0)


func _name(u: BattleUnit) -> String:
	return battle._name_bb(u) if battle.hud != null else u.data.display_name


# ------------------------------------------------------------------ summon

## Puts a new fighter of a kit on the field at "cell" (free: see edge_cells, cells_round), at the warband's strength. It acts
## from the next round. It is not of the warband that came: it leaves no loot, and does not march on with the survivors.
func summon(kit_id: String, team: int, cell: Vector2i) -> BattleUnit:
	var enemy := team == GameData.TEAM_ENEMY
	var c: Combatant = battle._create_army([kit_id], enemy, battle.enemy_tier if enemy else 0, [], false)[0]
	var u := BattleUnit.new()
	(battle.entities if battle.entities != null else battle).add_child(u)
	u.setup(c, team, cell, battle.grid.cell_to_world(cell), not enemy)
	u.summoned = true
	battle.number_of(u)
	battle.units.append(u)
	battle.refresh_fog()
	if u.is_inside_tree():
		u.modulate.a = 0.0
		u.create_tween().tween_property(u, "modulate:a", 1.0, 0.4)
	return u


## Up to "count" free tiles on the board's edge, the nearest to "near" first.
func edge_cells(near: Vector2i, count: int) -> Array:
	var cells: Array = []
	for x in battle.grid.width:
		for y in battle.grid.height:
			if x == 0 or y == 0 or x == battle.grid.width - 1 or y == battle.grid.height - 1:
				cells.append(Vector2i(x, y))
	return _nearest_free(cells, near, count)


## Up to "count" free tiles within "tiles" of "center", the nearest first.
func cells_round(center: Vector2i, count: int, tiles := 3) -> Array:
	return _nearest_free(_within(center, tiles), center, count)


func _within(center: Vector2i, tiles: int) -> Array:
	var cells: Array = []
	for dy in range(-tiles, tiles + 1):
		var w := tiles - absi(dy)
		for dx in range(-w, w + 1):
			cells.append(center + Vector2i(dx, dy))
	return cells


func _nearest_free(cells: Array, near: Vector2i, count: int) -> Array:
	var free := cells.filter(func(c): return battle.grid.is_walkable(c) and battle.unit_at(c) == null)
	free.sort_custom(func(a, b): return [BattleGrid.manhattan(a, near), a.x, a.y] < [BattleGrid.manhattan(b, near), b.x, b.y])
	return free.slice(0, count)


## The bodies within "tiles" of "u" that could be raised (nobody standing on them, no wagon), of either side, the nearest first.
func bodies_near(u: BattleUnit, tiles: int) -> Array:
	var list := fallen.filter(func(f): return is_instance_valid(f["unit"]) and not f["unit"].data.is_object() \
		and BattleGrid.manhattan(f["cell"], u.cell) <= tiles and battle.grid.is_walkable(f["cell"]) and battle.unit_at(f["cell"]) == null)
	list.sort_custom(func(a, b): return BattleGrid.manhattan(a["cell"], u.cell) < BattleGrid.manhattan(b["cell"], u.cell))
	return list


## The body is gone from the ground (it was raised): it cannot be raised twice.
func take_body(body: Dictionary) -> void:
	fallen.erase(body)
	bones = bones.filter(func(b): return b["unit"] != body["unit"])
	body["unit"].hide()
	_mark_bones()


# ------------------------------------------------------------------ aura and bond

## The auras (GameData.AURAS) that reach "u" now: [skill, rule] each, a skill once whoever has it.
func auras_on(u: BattleUnit) -> Array:
	var list: Array = []
	for id in GameData.AURAS:
		var rule: Dictionary = GameData.AURAS[id]
		var kin: bool = GameData.kin_of(u.data.kit_id) == str(rule["kin"])
		if not kin and not (rule.has("learned") and (u.handler != null or u.pet_unit != null or u.pet_unit2 != null)):
			continue
		var learned := str(rule.get("learned", ""))  # step 43e: a tamed leader's skill, for its handler and the company's other animals
		if battle.units.any(func(o): return o != u and o.team == u.team and o.is_alive() and not o.is_fleeing() and not o.out_of_it() and o.data.knows(id) \
				and BattleGrid.manhattan(o.cell, u.cell) <= int(rule["range"]) and (kin or (o.data.knows(learned) and (u.handler != null or o.handler == u)))):
			list.append([id, rule])
	return list


## What the auras on "u" add to a thing ("hit", "defense", "resolve"): [[skill, amount], ...].
func aura_lines(u: BattleUnit, key: String) -> Array:
	var list: Array = []
	for a in auras_on(u):
		if int(a[1].get(key, 0)) != 0:
			list.append([a[0], int(a[1][key])])
	return list


func aura(u: BattleUnit, key: String) -> int:
	var total := 0
	for line in aura_lines(u, key):
		total += int(line[1])
	return total


## Never wavers: no test of nerve at all while the leader's aura holds.
func steadfast(u: BattleUnit) -> bool:
	return auras_on(u).any(func(a): return a[1].get("steadfast", false))


## May be shaken, but does not run while the leader's aura holds.
func kept_by_leader(u: BattleUnit) -> bool:
	return auras_on(u).any(func(a): return a[1].get("no_flight", false))


## The bond (a GameData.BONDS rule) between the fallen "dead" and "u"; {} for none.
func bond_of(dead: BattleUnit, u: BattleUnit) -> Dictionary:
	if u.team != dead.team or u == dead:
		return {}
	for id in GameData.BONDS:
		var rule: Dictionary = GameData.BONDS[id]
		if dead.data.knows(id) and GameData.kin_of(u.data.kit_id) == str(rule["kin"]) and str(rule.get("race", u.data.race_id)) == u.data.race_id:
			return rule
	return {}


## The leader fell: what its bonds take off its kin at once (their test of nerve comes with the fall's, Battle._morale_after_death).
func break_bonds(dead: BattleUnit) -> void:
	for u in battle.units:
		var rule := bond_of(dead, u)
		if int(rule.get("ap", 0)) > 0:
			weaken(u, int(rule["ap"]), int(rule["turns"]))
	# Step 38d: the young run once nobody of the kind they follow is left (KITS "flees_without").
	for u in battle.units:
		var needs := str(GameData.KITS.get(u.data.kit_id, {}).get("flees_without", ""))
		if u.team == dead.team and needs != "" and dead.data.knows(needs) and not u.is_fleeing() \
				and not battle.units.any(func(o): return o.team == u.team and o.is_alive() and o.data.knows(needs)):
			u.set_morale(GameData.Morale.FLEEING)
			_float(u, Loc.t("Fleeing!"), Color(0.96, 0.95, 0.88))
			_say(Loc.t("%s runs, its mother dead.") % _name(u))


## "u" loses "ap" at the start of each of its next "turns" turns (-1: for the rest of the battle).
func weaken(u: BattleUnit, ap: int, turns: int) -> void:
	u.weakened.append({"ap": ap, "turns": turns})
	_say((Loc.t("%s will lose %d AP a turn for the rest of the battle.") % [_name(u), ap]) if turns < 0 \
		else Loc.t("%s will lose %d AP on each of their next %d turns.") % [_name(u), ap, turns])


## At the start of "u"'s turn: the AP it has lost to that now, a turn of it spent.
func pay_weakness(u: BattleUnit) -> int:
	var lost := u.weakness()
	for w in u.weakened:
		if int(w["turns"]) > 0:
			w["turns"] = int(w["turns"]) - 1
	u.weakened = u.weakened.filter(func(w): return int(w["turns"]) != 0)
	return lost


# ------------------------------------------------------------------ interpose and taunt

## Until its next turn, the first blow meant for one of its side next to it lands on "u" instead, and it strikes back.
func stand_guard(u: BattleUnit) -> void:
	u.interposing = true
	u.queue_redraw()


## Who takes the blow "attacker" means for "target" (a blow, not a shot): the one standing guard next to it; null for nobody.
func interposer(attacker: BattleUnit, target: BattleUnit, ranged: bool) -> BattleUnit:
	if ranged or attacker.team == target.team:
		return null
	for o in battle.units:
		if o != target and o != attacker and o.team == target.team and o.interposing and o.is_alive() and not o.is_fleeing() \
				and not o.out_of_it() and BattleGrid.manhattan(o.cell, target.cell) == 1:
			return o
	return null


## On its next turn "target" can strike nobody but "u" (the rule of Call them out, which this shares).
func taunt(u: BattleUnit, target: BattleUnit) -> void:
	target.called_by = u


# ------------------------------------------------------------------ burrow

## Digs in: off the field until its next turn. Nobody sees, reaches or counts on it; it still stands for its side.
func burrow(u: BattleUnit) -> void:
	u.burrowed_at = u.cell
	u.buried = true
	u.cell = UNDERGROUND
	u.rooted = false
	u.netted = false
	u.visible = false
	battle.revealed.erase(u)
	battle.refresh_fog()


## Where it may come up: every free tile within "tiles" of where it dug in; if there is none, the nearest free ones.
func surface_cells(u: BattleUnit, tiles := GameData.BURROW_TILES) -> Array:
	var most: int = battle.grid.width + battle.grid.height
	if u.data.knows("digs_deeper"):
		tiles += GameData.DEEPER_TILES  # step 43e
	var cells := _nearest_free(_within(u.burrowed_at, tiles), u.burrowed_at, 1000)
	while cells.is_empty() and tiles < most:
		tiles += 1
		cells = _nearest_free(_within(u.burrowed_at, tiles), u.burrowed_at, 1000)
	return cells


## Comes up at "cell": where it stands from now on, its turn to take.
func surface(u: BattleUnit, cell: Vector2i) -> void:
	u.buried = false
	u.come_up()
	u.cell = cell
	u.position = battle.grid.cell_to_world(cell)
	u.visible = true
	battle._moved_at[u] = battle.round_number
	battle.refresh_fog()
	if battle.shown(u):
		_float(u, Loc.t("Out of the ground!"))
		_say(Loc.t("%s bursts out of the ground!") % _name(u))


# ------------------------------------------------------------------ leap and charge

## The tiles next to "target" a leap of "tiles" can land on, the nearest first. "in_line": only straight along a row or a
## column with no tree or rock on the way (a warg's); otherwise over whatever is there (a spider's).
func leap_cells(u: BattleUnit, target: BattleUnit, tiles: int, in_line := false) -> Array:
	if u.rooted:
		return []
	var cells := BattleGrid.DIRS.map(func(d): return target.cell + d).filter(func(c): return battle.grid.is_walkable(c) \
		and battle.unit_at(c) == null and BattleGrid.manhattan(c, u.cell) <= tiles and (not in_line or _open_line(u.cell, c)))
	cells.sort_custom(func(a, b): return [BattleGrid.manhattan(a, u.cell), a.x, a.y] < [BattleGrid.manhattan(b, u.cell), b.x, b.y])
	return cells


func _open_line(a: Vector2i, b: Vector2i) -> bool:
	if a.x != b.x and a.y != b.y:
		return false
	var step := (b - a).sign()
	var c := a
	while c != b:
		c += step
		if battle.grid.blocked.has(c):
			return false
	return true


## Leaps to "cell" (one of leap_cells): over everyone, with no free attack on the way.
func leap(u: BattleUnit, cell: Vector2i) -> void:
	u.moved = true
	if u.wall_kept:
		u.set_shield_wall(false)
	await u.take_off()
	await u.move_along([cell], battle.grid, true)
	await u.land(battle.perch_height(cell))
	_arrived(u)


func _arrived(u: BattleUnit) -> void:
	battle._moved_at[u] = battle.round_number
	battle._spring_snare(u)
	battle.refresh_fog()
	if u == battle.current:
		battle.grid.set_active_cell(u.cell)


## The way a straight run takes to a tile next to "target", up to "tiles" long: along a row or a column, every tile free.
## [] when it cannot (too near for a run, too far, something in the way).
## "from": how far from the target it ends (1: beside it; 2 for a long axe, step 38f).
func run_path(u: BattleUnit, target: BattleUnit, tiles: int, from := 1) -> Array:
	var gap := BattleGrid.manhattan(u.cell, target.cell) - from
	if u.rooted or gap < 1 or gap > tiles or not (u.cell.x == target.cell.x or u.cell.y == target.cell.y):
		return []
	var step := (target.cell - u.cell).sign()
	var path: Array = []
	for i in range(1, gap + 1):
		var c := u.cell + step * i
		if not battle.grid.is_walkable(c) or battle.unit_at(c) != null:
			return []
		path.append(c)
	return path


## Runs along the path at no AP (the action paid for it). Free attacks, levelled spears, snares and a Halt! stop it as they
## stop any move: that is the answer to a charge. True if it got to the end.
func _run(u: BattleUnit, path: Array) -> bool:
	if path.is_empty():
		return u.is_alive()
	u.running = true
	u.run_broken = false
	await battle.perform_move(u, path)
	u.running = false
	return u.is_alive() and battle.units.has(u) and u.cell == path[-1] and not u.run_broken


## Runs straight at "target" and strikes it with "action" at the end. True if the blow landed.
func charge_into(u: BattleUnit, target: BattleUnit, tiles: int, action: String) -> bool:
	var path := run_path(u, target, tiles, rush_end(u))
	if path.is_empty() or not await _run(u, path):
		return false
	if not battle.units.has(target) or not target.is_alive() or not battle.may_strike(u, target):
		return false
	return await battle._resolve_attack(u, target, false, 0, action)


## Step 38f: how far from its prey "u"'s run ends: 2 tiles with a Long reach.
func rush_end(u: BattleUnit) -> int:
	return 2 if u.data.knows("long_reach") else 1


## A run straight along "dir" through the enemies in the way: {"path" (the free tiles before the first), "struck" (up to "most"
## of them, in order), "end" (the first empty tile behind them)}, all within "tiles". {} when there is nobody to run through,
## or no room behind them.
func run_through(u: BattleUnit, dir: Vector2i, tiles: int, most := 99) -> Dictionary:
	if u.rooted:
		return {}
	var path: Array = []
	var struck: Array = []
	for i in range(1, tiles + 1):
		var c := u.cell + dir * i
		if not battle.grid.is_walkable(c):
			return {}
		var there := battle.unit_at(c)
		if there == null:
			if not struck.is_empty():
				return {"path": path, "struck": struck, "end": c}
			path.append(c)
			continue
		if there.team == u.team or there.data.is_object() or there.out_of_it() or struck.size() >= most:
			return {}
		struck.append(there)
	return {}


## Runs through (a plan of run_through): each one in the way is struck with "action", and it ends on the empty tile behind.
## What stops the run up to the first of them stops it all.
func charge_through(u: BattleUnit, plan: Dictionary, action: String) -> void:
	if plan.is_empty() or not await _run(u, plan["path"]):
		return
	for e in plan["struck"]:
		if u.is_alive() and battle.units.has(u) and battle.units.has(e) and e.is_alive():
			await battle._resolve_attack(u, e, false, 0, action)
	if not u.is_alive() or not battle.units.has(u) or battle.unit_at(plan["end"]) != null:
		return
	u.steps_taken += plan["struck"].size() + 1
	await u.move_along([plan["end"]], battle.grid)
	_arrived(u)


# ------------------------------------------------------------------ cocoon

## Wraps "target": out of the fight (it neither acts nor can be struck, and holds nobody), poisoned at the start of each of
## its turns, until one of its side next to it cuts it free (the action cut_free).
func wrap(target: BattleUnit) -> void:
	target.cocooned = true
	target.clear_stances()
	target.rooted = false
	target.netted = false
	target.refresh_silk()
	_float(target, Loc.t("Cocooned!"))
	_say(Loc.t("%s is wrapped in silk: out of the fight until a friend next to them cuts them free.") % _name(target))


func unwrap(target: BattleUnit) -> void:
	target.cocooned = false
	target.refresh_silk()


# ------------------------------------------------------------------ the ground

## Covers the tiles with "kind" (GameData.GROUND): "web" to the end of the battle, "acid" to the end of the next round. It does
## nothing to the side that laid it.
func lay_ground(cells: Array, kind: String, team: int) -> void:
	var rounds := int(GameData.GROUND[kind]["rounds"])
	for c in cells:
		if battle.grid.is_walkable(c):
			battle.grid.set_ground(c, kind, team, battle.round_number + rounds if rounds > 0 else 0)


## What lies on "cell" for "u" ("" for nothing, or its own side's).
func ground_for(u: BattleUnit, cell: Vector2i) -> String:
	var g: Dictionary = battle.grid.ground.get(cell, {})
	if g.is_empty() or int(g["team"]) == u.team or (g["kind"] == "web" and u.data.heel_gift("tame_spider") > 0):  # (step 43e)
		return ""
	return str(g["kind"])


## The tiles that cost "u" another tile's AP to step on (a flyer goes over them).
func slow_cells(u: BattleUnit) -> Dictionary:
	var cells := {}
	if not u.data.can_fly():
		cells = battle.grid.mud.duplicate()  # step 41d: a bog's mud, whoever they are
		for c in battle.grid.ground:
			if ["web", "barbs", "flood"].has(ground_for(u, c)):
				cells[c] = true
	return cells


func extra_steps(u: BattleUnit, path: Array) -> int:
	if battle.grid.ground.is_empty() and battle.grid.mud.is_empty():
		return 0
	var slow := slow_cells(u)
	return path.filter(func(c): return slow.has(c)).size()


## The end of "u"'s turn on such a tile. "was_held": it could not move this turn (whoever is netted by the web gets one turn to
## walk off it). The acid weakens and never kills, as a poison.
func end_on_ground(u: BattleUnit, was_held: bool) -> void:
	if not u.is_alive() or u.out_of_it():
		return
	match ground_for(u, u.cell):
		"web":
			if was_held:
				return
			if u.heels:
				battle._stands_firm(u)
				return
			u.rooted = true
			u.netted = true
			u.queue_redraw()
			_float(u, Loc.t("Netted!"))
			_say(Loc.t("%s stops on the web and sticks to it: no moving on their next turn.") % _name(u))
		"acid":
			burn(u)
		"fire" when BattleBridge.is_head(u):
			pass  # step 46b: it is at home in it
		"fire":  # step 42c
			Flasks.burn(battle, u, GameData.FIRE_AFTER)
		"barbs":  # step 41i
			if not u.data.can_fly():
				barb(u)
		"filth":
			foul(u)


## Acid on someone: a little Health (never the last), and the body armor down a condition.
func burn(u: BattleUnit, more := 0) -> void:
	var lost := mini(battle.rng.randi_range(GameData.ACID_DAMAGE.x, GameData.ACID_DAMAGE.y) + more, u.data.hp - 1)
	if lost > 0:
		u.data.hp -= lost
		_float(u, "-%d" % lost, Color(0.6, 0.85, 0.4))
		_say(Loc.t("The acid burns %s: %d Health lost.") % [_name(u), lost])
	knock_armor(u)
	u.queue_redraw()


# ------------------------------------------------------------------ rise again

## Someone fell, to a blow of "kind" ("cut", "pierce", "blunt"): remembered where they lie, and whether their bones may stand up
## again (GameData.REASSEMBLE: once a battle, unless a blunt blow broke them).
func note_fall(u: BattleUnit, kind: String) -> void:
	u.set_heaped(false)  # step 38f
	fallen.append({"unit": u, "cell": u.cell})
	if u.risen or kind == GameData.REASSEMBLE_BROKEN_BY or not u.data.knows(GameData.REASSEMBLE):
		return
	bones.append({"unit": u, "cell": u.cell, "round": battle.round_number + 1})
	_mark_bones()
	_say(Loc.t("The bones of %s still stir: scatter them, or they stand up again next round.") % _name(u))


## The enemy's bones "u" stands on, {} for none.
func bones_under(u: BattleUnit) -> Dictionary:
	for b in bones:
		if b["cell"] == u.cell and b["unit"].team != u.team:
			return b
	return {}


func scatter_bones(u: BattleUnit) -> void:
	var b := bones_under(u)
	if b.is_empty():
		return
	bones.erase(b)
	_mark_bones()
	_float(u, Loc.t("Bones scattered!"))
	_say(Loc.t("%s kicks the bones of %s apart: they will not stand up again.") % [_name(u), _name(b["unit"])])


## The bones whose round has come and that have a tile to stand on: their own, or a free one next to it.
func ready_bones() -> Array:
	return bones.filter(func(b): return int(b["round"]) <= battle.round_number and not _rising_cells(b).is_empty())


func _rising_cells(b: Dictionary) -> Array:
	return cells_round(b["cell"], 1, 1)


## The start of a round: they stand up again, with a share of their Health and whatever armor the first fall left them.
func raise_bones() -> void:
	for b in ready_bones():
		var cells := _rising_cells(b)
		if cells.is_empty():
			continue  # the one before took the last tile
		var u: BattleUnit = b["unit"]
		bones.erase(b)
		fallen = fallen.filter(func(f): return f["unit"] != u)
		u.risen = true
		u.data.hp = maxi(1, roundi(u.data.max_hp * GameData.REASSEMBLE_HEALTH))
		u.set_morale(GameData.Morale.STEADY)
		u.cell = cells[0]
		u.position = battle.grid.cell_to_world(u.cell)
		if battle.entities != null and u.get_parent() == battle.corpses:
			u.reparent(battle.entities)
		battle.units.append(u)
		u.stand_up()
		battle.refresh_fog()
		if battle.shown(u):
			_float(u, Loc.t("Rises again!"), Color(0.75, 0.9, 1.0))
			_say(Loc.t("%s pulls itself together and stands up again.") % _name(u))
	_mark_bones()


func _mark_bones() -> void:
	battle.grid.set_bones(bones.map(func(b): return b["cell"]))


# ------------------------------------------------------------------ armor wear

## Knocks a layer of "target"'s armor ("head" or the body's) down to the next condition, whatever its points (a broken one gives
## out). Returns the points it lost.
func knock_armor(target: BattleUnit, head := false) -> int:
	var condition := target.layer_condition(head)
	if condition < 0:
		return 0
	var left := 0
	if condition < GameData.ARMOR_CONDITIONS.size() - 1:
		# The most points that are still of the next condition: just under this one's least share.
		left = maxi(0, ceili(float(GameData.ARMOR_CONDITIONS[condition][0]) * target.layer_whole(head) - 0.0001) - 1)
	var lost := target.layer_now(head) - left
	if head:
		target.head_lost += lost
	else:
		target.armor_lost += lost
	target.queue_redraw()
	var now := target.layer_condition(head)
	_float(target, Loc.t("Armor eaten!"), Color(0.75, 0.78, 0.82))
	_say((Loc.t("%s's helmet: %s now (%d points lost).") if head else Loc.t("%s's armor: %s now (%d points lost).")) \
		% [_name(target), GameData.condition_name(now).to_lower(), lost])
	return lost


# ------------------------------------------------------------------ the ants (step 38b)

## "u"'s jaws close on "target" and hold: it cannot move while they do (check_holds).
func grip(u: BattleUnit, target: BattleUnit) -> void:
	target.held_by = u
	target.rooted = true
	target.queue_redraw()


## Whether "u" still holds "target": beside it, on its feet, neither off balance nor dazed, nor running.
func holds(u: BattleUnit, target: BattleUnit) -> bool:
	return battle.units.has(u) and u.is_alive() and not u.is_fleeing() and not u.out_of_it() and (u.ap_penalty <= 0 or u.data.knows("dead_weight") or u.data.knows("does_not_let_go")) \
		and BattleGrid.manhattan(u.cell, target.cell) == 1


# ------------------------------------------------------------------ the company's animals (step 43a, Pets)

## Where the animal at "u"'s heel can be loosed to: the free tiles it can run to within UNLEASH_TILES.
func loose_cells(u: BattleUnit) -> Array:
	return _runs(u.cell, GameData.UNLEASH_TILES).keys()


## The free tiles within "tiles" steps of "from" over open ground nobody stands on: tile -> the tile before it.
func _runs(from: Vector2i, tiles: int) -> Dictionary:
	var before := {}
	var edge: Array = [from]
	for _i in tiles:
		var next: Array = []
		for c in edge:
			for d in BattleGrid.DIRS:
				var to: Vector2i = c + d
				if to != from and not before.has(to) and battle.grid.is_walkable(to) and battle.unit_at(to) == null:
					before[to] = c
					next.append(to)
		edge = next
	return before


## Looses the animal: it stands at "cell", under the orders of whoever plays its handler, and acts from the next round. Loosed again after
## a call to heel it is the same fighter, as tired and as hurt as it was.
## "second": the one on the Second leash (step 43d).
func unleash(u: BattleUnit, cell: Vector2i, second := false) -> void:
	var sheet := u.leashed2 if second else u.leashed
	if second:
		u.leashed2 = null
		u.data.second_at_heel = false
	else:
		u.leashed = null
		u.data.at_heel = false
	sheet.player = u.data.player
	var a := u.pet_unit2 if second else u.pet_unit
	if a == null:
		a = BattleUnit.new()
		(battle.entities if battle.entities != null else battle).add_child(a)
		a.setup(sheet, u.team, u.cell, battle.grid.cell_to_world(u.cell))
		a.handler = u
		if second:
			u.pet_unit2 = a
		else:
			u.pet_unit = a
		battle.number_of(a)
	a.visible = true
	a.cell = cell
	a.position = battle.grid.cell_to_world(cell)
	battle.units.append(a)
	if a.data.knows("lies_flat") and battle.fog and battle.grid.cover_beside(cell):
		a.low = true  # step 43b
	if a.data.knows("loosed_running") and a.acted_round != battle.round_number and not battle.turn_queue.has(a):
		battle.turn_queue.push_front(a)  # step 43c
	battle.refresh_fog()
	_float(u, Loc.t("Go!"), Color(1.0, 0.85, 0.4))
	_say(Loc.t("%s looses %s.") % [_name(u), _name(a)])
	if Pets.is_tamed(sheet) and not u.looked and u.is_alive() and u.data.knows("let_them_look"):  # step 43d
		u.looked = true
		_say(Loc.t("%s lets them look at it.") % _name(u))
		for e in battle.enemies_of(u).filter(func(o): return o.is_alive() and not o.out_of_it() and BattleGrid.manhattan(o.cell, cell) <= GameData.LOOK_RANGE):
			battle.morale_check(e, GameData.NERVE_BONUS)
	if battle.hud != null:
		battle.hud.update_queue(battle.current, battle.turn_queue)


## "a": which of theirs (null: the one from the usable-item slot).
func call_to_heel(u: BattleUnit, a: BattleUnit = null) -> void:
	if a == null:
		a = u.pet_unit
	_say(Loc.t("%s calls %s to heel.") % [_name(u), _name(a)])
	battle.units.erase(a)
	battle.turn_queue.erase(a)
	battle.revealed.erase(a)
	battle.last_seen.erase(a)
	a.visible = false
	a.held_by = null
	a.rooted = false
	a.low = false
	a.watching = null
	a.swatting = false
	a.sicced = null
	if a == u.pet_unit2:
		u.leashed2 = a.data
		u.data.second_at_heel = true
	else:
		u.leashed = a.data
		u.data.at_heel = true
	check_holds()
	battle.refresh_fog()
	if battle.hud != null:
		battle.hud.update_queue(battle.current, battle.turn_queue)


## An animal fell: its handler alone tests their nerve.
func animal_fell(a: BattleUnit) -> void:
	if a.handler.is_alive() and battle.units.has(a.handler):
		battle.morale_check(a.handler, GameData.MORALE_BONUS_ALLY_DIED)


## A handler fell: the animal on the leash tears loose beside them, and whichever it is tests its nerve, hard; if it holds, it goes for whoever did it
## (Faithful).
func handler_fell(u: BattleUnit, killer: BattleUnit) -> void:
	if u.on_leash().any(func(p): return p.has_skill("will_not_leave_them")) or u.pack().any(func(a): return a.data.has_skill("will_not_leave_them") \
			and battle.units.has(a) and BattleGrid.manhattan(a.cell, u.cell) <= GameData.LEAVE_TILES):
		not_left[u.data] = true  # step 43c
	for second in [false, true]:
		if (u.leashed2 if second else u.leashed) != null:
			var free := cells_round(u.cell, 1, 2)
			if free.is_empty():
				continue  # it lies down beside them
			unleash(u, free[0], second)
			_say(Loc.t("%s tears loose from %s's hand.") % [_name(u.pet_unit2 if second else u.pet_unit), _name(u)])
		var a := u.pet_unit2 if second else u.pet_unit
		if a == null or not a.is_alive() or not battle.units.has(a):
			continue
		a.avenges = killer
		battle.morale_check(a, GameData.HANDLER_FELL)


## What the animals add to a blow's chance: [[skill, amount], ...]. A dog underfoot, a mastiff on the arm, a faithful one after its handler's killer.
func animal_hits(u: BattleUnit, target: BattleUnit, from_cell: Vector2i, ranged := false) -> Array:
	var list: Array = []
	if ranged and target.bayed:  # step 43b
		list.append(["bay", GameData.BAY_HIT_MORE if target.bayed_more else GameData.BAY_HIT])
	if ranged and target.data.knows("low_to_the_ground"):  # step 43c
		list.append(["low_to_the_ground", -GameData.GROUND_LESS])
	if u.pack().any(func(a): return a.data.knows("two_on_one") and battle.units.has(a) and not a.is_fleeing() and BattleGrid.manhattan(a.cell, target.cell) == 1):
		list.append(["two_on_one", GameData.TWO_ON_ONE_HIT])
	if u.sicced != null and u.sicced == target:  # step 43d
		list.append(["sic", GameData.SIC_HIT])
	if u.handler != null and u.data.knows("one_of_the_pack") and u.handler.is_alive() and battle.units.has(u.handler) and BattleGrid.manhattan(u.handler.cell, target.cell) == 1:
		list.append(["one_of_the_pack", GameData.OF_THE_PACK_HIT])
	if Pets.led_by_own(u.data, u.handler.data if u.handler != null else null):  # step 43f
		list.append(["own_people", GameData.OWN_PEOPLE_HIT])
	if not ranged and target.data.knows("on_the_wing"):
		list.append(["on_the_wing", -GameData.WING_LESS])
	if not ranged and target.earthed:
		list.append(["go_to_ground", -GameData.EARTH_LESS])
	if not ranged and target.between and not (u.data.knows("two_of_them")):  # (those two have their hands full with being there)
		list.append(["between_them", GameData.BETWEEN_MORE if target.between_more else GameData.BETWEEN_HIT])
	if u.beaten:
		list.append(["beats_about", -GameData.BEATEN_LESS])
	if u.data.knows("feels_the_thread") and (target.netted or target.held_by != null or target.rooted):  # step 43e
		list.append(["feels_the_thread", GameData.THREAD_HIT])
	if GameData.kit_race(u.data.kit_id) == "beast" and target.data.heel_gift("tame_warg") > 0:
		list.append(["tame_warg", -Pets.WARG_FEAR])
	if ranged and battle.units.any(func(o): return o.broadside and o != target and o.team == target.team and o.is_alive() and not o.is_fleeing() and BattleGrid.manhattan(o.cell, target.cell) == 1):
		list.append(["broadside", -GameData.BROADSIDE_LESS])
	if not ranged and target.data.heel_gift("tame_boar") > 0:
		list.append(["tame_boar", -Pets.BRISTLES])
	if target.bayed and u.data.knows("follows_its_voice"):
		list.append(["follows_its_voice", GameData.VOICE_HIT])
	if u.kept_by != null and u.kept_by == target:
		list.append(["hold_at_bay", -GameData.HELD_OFF_LESS])
	if u.stood_off != null:
		list.append(["stand_him_off", -GameData.STAND_OFF_LESS])
	if not ranged and not target.data.trappings.is_empty() and GameData.kit_race(u.data.kit_id) == "beast" and Pets.gear_sum(target.data, "beasts") > 0:
		list.append(["spiked_collar", -Pets.gear_sum(target.data, "beasts")])
	if u.held_by != null and u.held_by.data.knows("dead_weight"):
		list.append(["dead_weight", -(GameData.ARM_LESS_MORE if u.held_by.data.knows("jaws_of_the_pit") else GameData.ARM_LESS)])
	var dogs := [] if target.data.knows("underfoot") else battle.units.filter(func(o): return o.team != u.team and o.is_alive() and not o.is_fleeing() and o.data.knows("underfoot") \
			and BattleGrid.manhattan(o.cell, from_cell) == 1)
	if not dogs.is_empty():
		list.append(["underfoot", -(GameData.UNDERFOOT_MORE if dogs.any(func(o): return o.data.knows("in_everybodys_way")) else GameData.UNDERFOOT_LESS)])
	if u.avenges != null and u.avenges == target and u.data.knows("faithful"):
		list.append(["faithful", GameData.FAITHFUL_HIT])
	return list


## Whoever "u" holds is free (a mastiff let go because it was hurt).
func let_go(u: BattleUnit) -> void:
	for o in battle.units:
		if o.held_by == u:
			o.held_by = null
			o.rooted = o.netted
			o.queue_redraw()
			_float(o, Loc.t("Let go!"), Color(0.6, 0.9, 0.55))
			_say(Loc.t("The jaws let %s go.") % _name(o))


## The bodies whose weapon has been fetched: Combatant -> true (it is no loot any more).
var fetched := {}


## What "u" can fetch: the tile of a fallen enemy -> the way there (tiles). Its handler must be on the field with room in the bag for a weapon.
func fetch_ways(u: BattleUnit) -> Dictionary:
	var out := {}
	var h := u.handler
	if h == null or not h.is_alive() or not battle.units.has(h) or h.data.bag_full():
		return out
	var before := _runs(u.cell, GameData.FETCH_TILES + (GameData.SOFT_MOUTH_TILES if u.data.knows("soft_mouth") else 0))  # step 43c
	for f in fallen:
		if not is_instance_valid(f["unit"]) or f["unit"].team == u.team or fetched.has(f["unit"].data) or out.has(f["cell"]):
			continue
		var id: String = f["unit"].data.gear("right_hand")
		if GameData.is_natural(id) or GameData.item(id).is_empty() or not (before.has(f["cell"]) or f["cell"] == u.cell):
			continue
		var way: Array = []
		var at: Vector2i = f["cell"]
		while at != u.cell:
			way.push_front(at)
			at = before[at]
		out[f["cell"]] = way
	return out


func fetch(u: BattleUnit, cell: Vector2i) -> void:
	var way: Array = fetch_ways(u)[cell]
	var home := u.cell
	var body: Dictionary = fallen.filter(func(f): return is_instance_valid(f["unit"]) and f["cell"] == cell and f["unit"].team != u.team and not fetched.has(f["unit"].data) \
		and not GameData.is_natural(f["unit"].data.gear("right_hand")))[0]
	var id: String = body["unit"].data.gear("right_hand")
	if not way.is_empty():  # there and back: too quick to be struck at
		await u.move_along(way, battle.grid)
		battle.grid.take_dropped(cell)
		var back := way.slice(0, way.size() - 1)
		back.reverse()
		await u.move_along(back + [home], battle.grid)
	fetched[body["unit"].data] = true
	u.handler.data.bag_put(id, roundi(GameData.item_points(id) * 0.4))
	_say(Loc.t("%s brings %s the %s of the fallen: it is in the bag.") % [_name(u), _name(u.handler), GameData.item_name(id).to_lower()])


# ---- the breeds (step 43b)

## Bays at "target": seen by the whole company until the end of its next turn, and easier to shoot.
func bay(u: BattleUnit, target: BattleUnit) -> void:
	target.bayed = true
	target.bayed_more = target.bayed_more or u.data.knows("tells_them_where")  # step 43c
	_give_away(target)
	_float(u, Loc.t("Bays!"), Color(1.0, 0.85, 0.4))
	_say(Loc.t("%s bays at %s: everybody knows where they are.") % [_name(u), _name(target)])


func _give_away(e: BattleUnit) -> void:
	if e.low:
		battle._break_cover(e)
	if battle.fog:
		battle.revealed[e] = "next"
	battle.settle_fog()


## Finds by the nose every enemy hidden within NOSE_RANGE.
func nose_down(u: BattleUnit) -> void:
	_float(u, Loc.t("Nose down!"), Color(1.0, 0.85, 0.4))
	var found := battle.enemies_of(u).filter(func(e): return e.is_alive() and not e.buried and BattleGrid.manhattan(e.cell, u.cell) <= GameData.NOSE_RANGE \
		and (e.low or not battle.side_sees(u.team, e)))
	for e in found:
		_give_away(e)
		_float(e, Loc.t("Found!"))
		_say(Loc.t("%s has found %s.") % [_name(u), _name(e)])
	if found.is_empty():
		_say(Loc.t("%s casts about, and finds nobody hidden near.") % _name(u))


## Turn the quarry: where a hit drives "target": to the free tile beside it nearest the handler, if nearer than now; with no handler on the field, straight away.
func turn_cell(u: BattleUnit, target: BattleUnit) -> Vector2i:
	var h := u.handler
	if h == null or not h.is_alive() or not battle.units.has(h):
		return battle.push_cell(u, target)
	var best := Battle.NO_CELL
	var near := BattleGrid.manhattan(target.cell, h.cell)
	for d in BattleGrid.DIRS:
		var c: Vector2i = target.cell + d
		if battle.grid.is_walkable(c) and battle.unit_at(c) == null and BattleGrid.manhattan(c, h.cell) < near:
			best = c
			near = BattleGrid.manhattan(c, h.cell)
	return best


func turn_quarry(u: BattleUnit, target: BattleUnit) -> void:
	var to := turn_cell(u, target)
	if to == Battle.NO_CELL or target.data.is_object():
		return
	if battle.immovable(target, true):
		battle._stands_firm(target)
		return
	_say(Loc.t("%s turns %s.") % [_name(u), _name(target)])
	await _shift(target, to)


## Somebody made to change tiles: torn off a stake, out of the wall.
func _shift(o: BattleUnit, to: Vector2i) -> void:
	o.rooted = false
	if o.wall_kept:
		o.set_shield_wall(false)
	await o.move_along([to], battle.grid)
	o.settle(battle.perch_height(to))
	battle._spring_snare(o)
	check_holds()


## The first blow by hand at somebody a sheepdog watches over: it goes for whoever struck, if it can get beside him, and bites.
func watch_bites(target: BattleUnit, attacker: BattleUnit) -> void:
	for o in battle.units.duplicate():
		if o.watching != target or o.team == attacker.team or not o.is_alive() or o.is_fleeing() or o.out_of_it() or not battle.units.has(o):
			continue
		if not attacker.is_alive() or not battle.units.has(attacker):
			return
		if BattleGrid.manhattan(o.cell, attacker.cell) > 1:
			if o.rooted:
				continue
			var before := _runs(o.cell, GameData.WATCH_TILES)
			var beside := BattleGrid.DIRS.map(func(d): return attacker.cell + d).filter(func(c): return before.has(c))
			if beside.is_empty():
				continue
			var way: Array = []
			var at: Vector2i = beside[0]
			while at != o.cell:
				way.push_front(at)
				at = before[at]
			o.watching = null  # (while it bites, it watches nobody)
			await o.move_along(way, battle.grid)
			_arrived(o)
		o.watching = null
		_float(o, Loc.t("Not them!"), Color(1.0, 0.82, 0.45))
		_say(Loc.t("%s goes for whoever struck %s.") % [_name(o), _name(target)])
		await battle.free_attack(o, attacker)
		if o.data.knows("teaches_manners") and attacker.is_alive() and battle.units.has(attacker):  # step 43c
			battle._lose_ap(attacker, GameData.MANNERS_AP)
		o.watch_left -= 1
		if o.watch_left > 0 and o.is_alive() and battle.units.has(o) and target.is_alive():
			o.watching = target


## Whom a sheepdog guards: the one it watches over, else its handler, else itself.
func ward_of(u: BattleUnit) -> BattleUnit:
	if u.watching != null and battle.units.has(u.watching) and u.watching.is_alive():
		return u.watching
	return u.handler if u.handler != null and battle.units.has(u.handler) and u.handler.is_alive() else u


func stand_off(u: BattleUnit, target: BattleUnit) -> void:
	target.stood_off = ward_of(u)
	_float(target, Loc.t("Stood off!"))
	_say(Loc.t("%s stands %s off: not a step nearer to %s.") % [_name(u), _name(target), _name(target.stood_off)])


## The tiles shut to somebody stood off: besides those in his way already, whichever are next to the one the dog guards.
func shut_off(u: BattleUnit, shut: Dictionary) -> Dictionary:
	var out := shut.duplicate()
	if battle.units.has(u.stood_off) and u.stood_off.is_alive():
		for d in BattleGrid.DIRS:
			if u.stood_off.cell + d != u.cell:
				out[u.stood_off.cell + d] = true
	return out


## Shoulder a gap: how "target" would be shoved aside, {"to", "mate" (a neighbour shoved along, or null), "mate_to"}; {} when neither side has room.
func gap_plan(u: BattleUnit, target: BattleUnit) -> Dictionary:
	if BattleGrid.manhattan(u.cell, target.cell) != 1 or target.data.is_object():
		return {}
	var ahead := target.cell - u.cell
	var sides := [Vector2i(ahead.y, ahead.x), Vector2i(-ahead.y, -ahead.x)]
	var free := func(c: Vector2i) -> bool: return battle.grid.is_walkable(c) and battle.unit_at(c) == null
	for side in sides:
		if free.call(target.cell + side):
			return {"to": target.cell + side, "mate": null, "mate_to": Battle.NO_CELL}
	for side in sides:
		var mate := battle.unit_at(target.cell + side)
		if mate != null and mate.team == target.team and not mate.data.is_object() and not battle.immovable(mate) and free.call(target.cell + side * 2):
			return {"to": target.cell + side, "mate": mate, "mate_to": target.cell + side * 2}
	return {}


func open_gap(u: BattleUnit, target: BattleUnit) -> void:
	var plan := gap_plan(u, target)
	if plan.is_empty():
		return
	if battle.immovable(target, true):
		battle._stands_firm(target)
		return
	var ground := target.cell
	_say(Loc.t("%s shoulders a gap in the line.") % _name(u))
	if plan["mate"] != null:
		await _shift(plan["mate"], plan["mate_to"])
	await _shift(target, plan["to"])
	battle._lose_ap(target, battle.ap_lost(u, "sweep"))
	if u.is_alive() and battle.units.has(u) and not u.rooted and battle.unit_at(ground) == null:
		await u.move_along([ground], battle.grid)
		_arrived(u)


## The beasts within a squeal's reach, of either side.
func beasts_near(u: BattleUnit) -> Array:
	return battle.units.filter(func(o): return o != u and o.is_alive() and not o.out_of_it() and GameData.kit_race(o.data.kit_id) == "beast" \
		and BattleGrid.manhattan(o.cell, u.cell) <= GameData.SQUEAL_RANGE + (GameData.SQUEAL_MORE if u.data.knows("ear_splitting") else 0))


func squeal(u: BattleUnit) -> void:
	_float(u, Loc.t("Squeals!"), Color(1.0, 0.85, 0.4))
	_say(Loc.t("%s squeals, and nothing on four legs or eight wants to be near it.") % _name(u))
	for o in beasts_near(u):
		battle.morale_check(o, GameData.NERVE_BONUS + (GameData.SQUEAL_NERVE if u.data.knows("ear_splitting") else 0))


# ---- what they learn (step 43c)

## The company's people whose animal would not leave them where they fell: Combatant -> true (Battle.survive_chance).
var not_left := {}


## How far an action reaches, with what they have learned of it.
func act_range(u: BattleUnit, id: String) -> int:
	return (2 if id == "breathe_fire" and u.gathered else 1) * (int(GameData.ACTIONS[id]["range"]) + int(u.data.act_mod(id, "range")))


## From how far their animal comes to heel ("a": this one; null: the farthest of them).
func heel_tiles(u: BattleUnit, a: BattleUnit = null) -> int:
	return GameData.CALL_TILES if ([a] if a != null else u.pack()).any(func(o): return o.data.knows("comes_when_called")) else 1


# ---- taming (step 43d, Taming)

## Whether a noose would hold this one: a beast somebody can tame, under a third of its Health, and held, netted or off balance.
func noosable(e: BattleUnit) -> bool:
	return Taming.can_tame(null, e.data) and e.is_alive() and e.data.hp < e.data.max_hp * Taming.NOOSE_BELOW and seized(e)


# ---- the tamed monsters' thirds (step 43e)

## Whom a silk bandage would help: hurt or bleeding, not wrapped yet, and no undead nor thing.
func wants_silk(o: BattleUnit) -> bool:
	return not o.silked and not o.salted and not o.data.has_trait("undead") and (o.data.hp < o.data.max_hp or o.bleed_turns > 0)


func silk_bandage(u: BattleUnit, target: BattleUnit) -> void:
	var back := mini(GameData.SILK_HEALTH, target.data.max_hp - target.data.hp)
	target.data.hp += back
	target.silked = true
	target.bleed = 0
	target.bleed_turns = 0
	target.queue_redraw()
	_float(target, "+%d" % back, Color(0.6, 0.9, 0.55))
	_say(Loc.t("%s spins its silk over %s's wound: %d Health back.") % [_name(u), _name(target), back])


## The ground goes from under somebody who stands on it.
func undermine(u: BattleUnit, target: BattleUnit) -> void:
	if target.heels:
		battle._stands_firm(target)
		return
	target.rooted = true
	target.queue_redraw()
	_float(target, Loc.t("Undermined!"))
	_say(Loc.t("%s takes the ground from under %s, who sinks to the knees in it.") % [_name(u), _name(target)])
	battle._lose_ap(target, GameData.UNDERMINE_AP)


## A weapon spat on: a quarter less damage from it for the battle.
func etch(target: BattleUnit) -> void:
	target.etched = target.data.gear("right_hand")
	_float(target, Loc.t("The blade smokes!"), Color(0.6, 0.85, 0.4))
	_say(Loc.t("The spit eats at %s's %s: %d%% less damage for the rest of the battle.") % [_name(target), GameData.item_name(target.etched).to_lower(), roundi(100.0 * (1.0 - GameData.ETCHED_DAMAGE))])


## Whether somebody holds a weapon worth spitting on, not eaten yet.
func armed(e: BattleUnit) -> bool:
	var id := e.data.gear("right_hand")
	return id != "" and not GameData.is_natural(id) and not GameData.is_basic(id) and e.etched != id and not e.data.is_object()


## Carry them out: where "u" would run with "o", {"way", "beside"}: of the tiles it can run to, the one that leaves the friend farthest from every enemy; {}
## when nowhere is farther than now.
func carry_plan(u: BattleUnit, o: BattleUnit) -> Dictionary:
	if u.rooted or o.rooted or o.data.is_object() or o.cocooned or BattleGrid.manhattan(u.cell, o.cell) != 1:
		return {}
	var foes := battle.known_enemies(u).filter(func(e): return e.is_alive() and not e.is_fleeing() and not e.data.is_object())
	if foes.is_empty():
		return {}
	var far := func(c: Vector2i) -> int: return foes.map(func(e): return BattleGrid.manhattan(e.cell, c)).min()
	var before := _runs(u.cell, GameData.CARRY_TILES)
	var best := {}
	var best_key := []
	for c in before:
		for d in BattleGrid.DIRS:
			var to: Vector2i = c + d
			if not battle.grid.is_walkable(to) or not (to == u.cell or to == o.cell or battle.unit_at(to) == null):
				continue
			var key := [-far.call(to), -far.call(c), c.x, c.y, to.x, to.y]
			if far.call(to) > far.call(o.cell) and (best.is_empty() or key < best_key):
				best = {"to": c, "beside": to}
				best_key = key
	if best.is_empty():
		return {}
	var way: Array = []
	var at: Vector2i = best["to"]
	while at != u.cell:
		way.push_front(at)
		at = before[at]
	best["way"] = way
	return best


func carry_out(u: BattleUnit, o: BattleUnit) -> void:
	var plan := carry_plan(u, o)
	if plan.is_empty():
		return
	_say(Loc.t("%s takes %s up in its jaws and carries them out of it.") % [_name(u), _name(o)])
	o.wall_kept = false
	o.set_shield_wall(false)
	await u.move_along(plan["way"], battle.grid)
	await o.move_along([plan["beside"]], battle.grid)
	o.settle(battle.perch_height(plan["beside"]))
	_arrived(u)
	_arrived(o)
	check_holds()


## The noose: caught, it leaves the field for the cage; missed, it goes for whoever tried.
func noose(u: BattleUnit, target: BattleUnit) -> void:
	var chance := Taming.noose_chance(u.data, target.data)
	var roll := battle.rng.randi_range(1, 100)
	u.face_towards(target.position)
	if roll > chance:
		_float(u, Loc.t("Slipped it!"))
		_say(Loc.t("%s throws the noose at %s (%d%%, rolled %d), and it slips it.") % [_name(u), _name(target), chance, roll])
		if not target.out_of_it():
			await battle.free_attack(target, u)
		return
	_float(target, Loc.t("Caught!"), Color(0.6, 0.9, 0.55))
	_say(Loc.t("%s throws the noose over %s (%d%%, rolled %d) and draws it tight: caught alive.") % [_name(u), _name(target), chance, roll])
	battle.cage_open = false
	battle.caught = target.data
	battle.caught_by = u.data
	battle._add_xp(u.data, GameData.XP_PER_KILL)
	battle.units.erase(target)
	battle.turn_queue.erase(target)
	battle.revealed.erase(target)
	battle.last_seen.erase(target)
	target.visible = false
	check_holds()
	battle.settle_fog()
	if battle.hud != null:
		battle.hud.update_queue(battle.current, battle.turn_queue)


## Whether a half-wild animal forgets itself this turn: badly hurt, it tests its nerve (Resolve, and WILD_NERVE), unless its handler stands and has it by the
## chain.
func goes_wild(u: BattleUnit) -> bool:
	if not u.is_animal() or u.has_waited or u.is_fleeing() or u.out_of_it() or not Pets.half_wild(u.data) or u.data.hp >= u.data.max_hp * GameData.WILD_BELOW:
		return false
	if u.handler.is_alive() and battle.units.has(u.handler) and u.handler.data.knows("whip_and_chain"):
		return false
	return battle.rng.randi_range(1, 100) > wild_nerve(u)


## The chance that it does not, in %.
func wild_nerve(u: BattleUnit) -> int:
	return clampi(nerve_of(u) + GameData.WILD_NERVE, 5, 95)


## Whom it would go for: whoever is nearest, friend or foe.
func wild_prey(u: BattleUnit) -> BattleUnit:
	var best: BattleUnit = null
	var best_key := []
	for o in battle.units:
		if o == u or not o.is_alive() or o.data.is_object() or o.buried or o.cocooned:
			continue
		var key := [BattleGrid.manhattan(o.cell, u.cell), o.number]
		if best == null or key < best_key:
			best = o
			best_key = key
	return best


## Its turn when it has gone wild: to the nearest, and bites while it has the AP and the breath.
func run_wild(u: BattleUnit) -> void:
	u.gone_wild = true
	_float(u, Loc.t("Wild!"), Color(1.0, 0.55, 0.3))
	_say("[color=#ff9a50]%s[/color]" % Loc.t("%s has forgotten whose it is: it goes for whoever is nearest.") % _name(u))
	var prey := wild_prey(u)
	if prey == null:
		return
	if BattleGrid.manhattan(prey.cell, u.cell) > 1 and not u.rooted:
		var flood := battle.move_flood(u, battle.move_steps(u, u.ap))
		var best := u.cell
		var best_key := []
		for c in flood:
			var key := [BattleGrid.manhattan(c, prey.cell), int(flood[c]["dist"]), c.x, c.y]
			if best_key.is_empty() or key < best_key:
				best = c
				best_key = key
		if best != u.cell:
			await battle.perform_move(u, BattleGrid.path_to(flood, best))
	while u.is_alive() and battle.units.has(u) and prey.is_alive() and battle.units.has(prey) and BattleGrid.manhattan(prey.cell, u.cell) == 1 \
			and u.ap >= u.data.attack_ap() and battle.can_afford(u, battle.blow_fatigue(u)):
		u.ap -= u.data.attack_ap()
		battle._spend_fatigue(u, battle.blow_fatigue(u))
		await battle._resolve_attack(u, prey)


## Two hunters: the bite, then the handler's own blow, if they can reach the same enemy.
func two_hunters(u: BattleUnit, target: BattleUnit) -> void:
	await battle._resolve_attack(u, target, false, 0, "two_hunters")
	if second_hunter(u, target):
		await battle.free_attack(u.handler, target)


## Whether the handler could strike this one too.
func second_hunter(u: BattleUnit, target: BattleUnit) -> bool:
	var h := u.handler
	return h != null and h.is_alive() and battle.units.has(h) and not h.is_fleeing() and not h.out_of_it() and target.is_alive() and battle.units.has(target) \
		and not bool(h.data.weapon()["ranged"]) and battle.reaches(h, target.cell, h.cell)


## The company's animals beside "u" that a Mends the paw would help.
func hurt_animal(o: BattleUnit) -> bool:
	return o.is_animal() and o.data.hp < o.data.max_hp and not o.salted


func mend_paw(u: BattleUnit, target: BattleUnit) -> void:
	var back := mini(GameData.PAW_HEALTH, target.data.max_hp - target.data.hp)
	target.data.hp += back
	target.queue_redraw()
	_float(target, "+%d" % back, Color(0.6, 0.9, 0.55))
	_say(Loc.t("%s sees to %s's hurt: %d Health back.") % [_name(u), _name(target), back])


func sic(u: BattleUnit, target: BattleUnit) -> void:
	_float(u, Loc.t("Sic!"), Color(1.0, 0.85, 0.4))
	for a in u.pack():
		a.sicced = target
		_say(Loc.t("%s points %s at %s.") % [_name(u), _name(a), _name(target)])


## The Resolve their nerve is tested with: an animal of One temper has its handler's, when that is higher.
func nerve_of(u: BattleUnit) -> int:
	var own := u.data.current_resolve() + (GameData.OWN_PEOPLE_RESOLVE if Pets.led_by_own(u.data, u.handler.data if u.handler != null else null) else 0)  # (step 43f)
	if u.handler != null and u.data.knows("one_temper") and u.handler.is_alive() and battle.units.has(u.handler):
		return maxi(own, u.handler.data.current_resolve())
	return own


## Whether a thick ruff would halve the next wound.
func ruff_ready(u: BattleUnit) -> bool:
	return u.data.knows("thick_ruff") and (u.ruff_round != battle.round_number or u.ruff_count < (2 if u.data.knows("winter_coat") else 1))


## The turn of somebody held by a mastiff that shakes the arm begins.
func shake_held(u: BattleUnit) -> void:
	if u.held_by == null or not holds(u.held_by, u) or not u.held_by.data.knows("shakes_the_arm") or u.data.hp <= 1:
		return
	var lost := mini(GameData.SHAKE_HEALTH, u.data.hp - 1)
	u.data.hp -= lost
	u.queue_redraw()
	_float(u, "-%d" % lost, Color(1.0, 0.42, 0.35))
	_say(Loc.t("%s shakes %s by the arm: %d Health.") % [_name(u.held_by), _name(u), lost])


## Its turn ends beside cover, with nobody at its side: a caracal is gone again.
func gone_again(u: BattleUnit) -> void:
	if u.low or not battle.fog or not u.data.knows("gone_again") or u.is_fleeing() or not battle.grid.cover_beside(u.cell) \
			or battle.enemies_of(u).any(func(e): return e.is_alive() and BattleGrid.manhattan(e.cell, u.cell) == 1):
		return
	u.low = true
	battle.settle_fog()
	_float(u, Loc.t("Gone!"), Color(0.72, 0.86, 0.78))


func set_quarry(u: BattleUnit, target: BattleUnit) -> void:
	u.quarry = target
	u.quarry_until = battle.round_number + 1


## Whom a cold nose would do good: a friend shaken, fleeing or tired.
func wants_nose(o: BattleUnit) -> bool:
	return o.morale != GameData.Morale.STEADY or (o.fatigue >= GameData.NOSE_FATIGUE and not o.data.never_tires())


func cold_nose(u: BattleUnit, target: BattleUnit) -> void:
	_say(Loc.t("%s pushes its nose into %s's hand.") % [_name(u), _name(target)])
	target.add_fatigue(-mini(GameData.NOSE_FATIGUE, target.fatigue))
	if target.morale != GameData.Morale.STEADY:
		battle._recover_step(target)
		_say(Loc.t("%s takes heart.") % _name(target))
	_float(target, Loc.t("Good dog!"), Color(0.6, 0.9, 0.55))


## Where a mastiff steps back to with whoever it holds: straight away from them (NO_CELL: something is in the way).
func drag_cell(u: BattleUnit, target: BattleUnit) -> Vector2i:
	var to := u.cell + (u.cell - target.cell)
	return to if BattleGrid.manhattan(u.cell, target.cell) == 1 and battle.grid.is_walkable(to) and battle.unit_at(to) == null else Battle.NO_CELL


func drag_out(u: BattleUnit, target: BattleUnit) -> void:
	if battle.immovable(target, true):
		battle._stands_firm(target)
		return
	_say(Loc.t("%s drags %s out by the arm.") % [_name(u), _name(target)])
	for _i in GameData.DRAG_TILES:
		var to := drag_cell(u, target)
		if to == Battle.NO_CELL or target.held_by != u or not target.is_alive():
			break
		var left := u.cell
		target.held_by = null  # (its jaws do not let go while it moves)
		await u.move_along([to], battle.grid)
		await _shift(target, left)
		if target.is_alive() and battle.units.has(target) and holds(u, target):
			grip(u, target)
	_arrived(u)
	battle.settle_fog()


func hold_at_bay(u: BattleUnit, target: BattleUnit) -> void:
	if target.heels:
		battle._stands_firm(target)
		return
	target.rooted = true
	target.kept_by = u
	target.queue_redraw()
	_float(target, Loc.t("At bay!"))
	_say(Loc.t("%s holds %s at bay: no way round it, and no hitting it.") % [_name(u), _name(target)])


## Rake the line: the one in front of it, then whoever stands at their two sides.
func line_of(u: BattleUnit, target: BattleUnit) -> Array:
	var ahead := target.cell - u.cell
	var out: Array = [target]
	for side in [Vector2i(ahead.y, ahead.x), Vector2i(-ahead.y, -ahead.x)]:
		var o := battle.unit_at(target.cell + side)
		if o != null and o.team != u.team and o.is_alive():
			out.append(o)
	return out


## The caracal that would strike the next shot at "target" out of the air: the target itself, or one beside it.
func swatter(target: BattleUnit) -> BattleUnit:
	if target.swatting:
		return target
	for o in battle.mates_beside(target):
		if o.swatting and o.is_alive() and not o.is_fleeing():
			return o
	return null


## A shot at "target" is past: if a caracal took it, that was its one.
func swat(target: BattleUnit, shooter: BattleUnit) -> void:
	var cat := swatter(target)
	if cat == null:
		return
	cat.swatting = false
	cat.queue_redraw()
	_float(cat, Loc.t("Swat!"), Color(1.0, 0.85, 0.4))
	_say(Loc.t("%s leaps, and %s's shot is on the ground in two pieces.") % [_name(cat), _name(shooter)])


# ---- the peoples' own (step 43f)

## Up from below: into the ground here, and out of it beside "target".
func come_up(u: BattleUnit, target: BattleUnit, cell: Vector2i) -> void:
	_say(Loc.t("%s goes into the ground, and the earth runs toward %s.") % [_name(u), _name(target)])
	u.moved = true
	await u.dig_in()
	u.come_up()
	u.cell = cell
	u.position = battle.grid.cell_to_world(cell)
	_float(u, Loc.t("Up from below!"), Color(1.0, 0.82, 0.45))
	_arrived(u)


## Loose skin: whoever has wounded it by hand from the next tile is clawed at once.
func turn_in_skin(u: BattleUnit, foe: BattleUnit) -> void:
	if not u.data.knows("loose_skin") or not u.is_alive() or not battle.units.has(u) or u.is_fleeing() or u.out_of_it() or not foe.is_alive() or not battle.units.has(foe) \
			or BattleGrid.manhattan(u.cell, foe.cell) != 1:
		return
	if u.skin_round != battle.round_number:
		u.skin_round = battle.round_number
		u.skin_count = 0
	if u.skin_count >= (2 if u.data.knows("turns_and_turns") else 1):
		return
	u.skin_count += 1
	_float(u, Loc.t("Turns in its skin!"), Color(1.0, 0.82, 0.45))
	await battle.free_attack(u, foe)


func rip_straps(u: BattleUnit, target: BattleUnit) -> void:
	var claws := u.data.weapon_damage()
	_float(target, Loc.t("The straps!"), Color(0.75, 0.78, 0.82))
	battle._wear_armor(u, target, battle.rng.randi_range(claws.x, claws.y) * GameData.STRAPS_TIMES, "right_hand")


## What a white hound's voice is tested with: on top of their Resolve.
func voice_nerve(u: BattleUnit, target: BattleUnit, cry: bool) -> int:
	return GameData.NERVE_BONUS + (GameData.COLD_VOICE if u.data.knows("a_colder_voice") else 0) \
		- (GameData.FAR_CRY_TILE * maxi(0, BattleGrid.manhattan(u.cell, target.cell) - GameData.FAR_CRY_FROM) if cry else 0)


func far_cry(u: BattleUnit, target: BattleUnit) -> void:
	_float(u, Loc.t("The far cry!"), Color(0.75, 0.9, 1.0))
	_say(Loc.t("%s cries, and %s hears it from very far away.") % [_name(u), _name(target)])
	var was := target.morale
	battle.morale_check(target, voice_nerve(u, target, true))
	if target.morale == was:
		_say(Loc.t("%s keeps their nerve.") % _name(target))


## Lead astray: the tiles "target" would follow it over, one nearer at a time.
func astray_way(u: BattleUnit, target: BattleUnit) -> Array:
	var way: Array = []
	var at := target.cell
	for _i in GameData.ASTRAY_MORE if u.data.knows("deeper_into_the_trees") else GameData.ASTRAY_TILES:
		var best := Battle.NO_CELL
		for d in BattleGrid.DIRS:
			var c: Vector2i = at + d
			if battle.grid.is_walkable(c) and battle.unit_at(c) == null and BattleGrid.manhattan(c, u.cell) < BattleGrid.manhattan(at, u.cell) and best == Battle.NO_CELL:
				best = c
		if best == Battle.NO_CELL:
			break
		way.append(best)
		at = best
	return way


func lead_astray(u: BattleUnit, target: BattleUnit) -> void:
	_float(u, Loc.t("This way..."), Color(0.75, 0.9, 1.0))
	if battle.rng.randi_range(1, 100) <= battle.morale_chance(target, voice_nerve(u, target, false)):
		_say(Loc.t("%s sees a white hound turn away, and stays where they are.") % _name(target))
		return
	if battle.immovable(target, true):
		battle._stands_firm(target)
		return
	_say(Loc.t("%s follows the white hound a little way, and could not say why.") % _name(target))
	for c in astray_way(u, target):
		if not target.is_alive() or not battle.units.has(target):
			break
		await _shift(target, c)
	battle.settle_fog()


func third_cry(u: BattleUnit, target: BattleUnit) -> void:
	target.frozen = true
	_float(target, Loc.t("Frozen!"), Color(0.7, 0.88, 1.0))
	_say(Loc.t("%s cries a third time, very softly, and %s hears it at their shoulder: they lose their next turn.") % [_name(u), _name(target)])


func drop_stone(u: BattleUnit, target: BattleUnit) -> void:
	var dmg := battle.rng.randi_range(GameData.STONE_DAMAGE.x, GameData.STONE_DAMAGE.y)
	_float(u, Loc.t("Drops a stone!"), Color(1.0, 0.82, 0.45))
	_say(Loc.t("%s lets a stone fall on %s: [color=#ff8a70]%d damage[/color].") % [_name(u), _name(target), dmg])
	await battle._shield_wound(u, target, dmg)
	if target.is_alive() and battle.units.has(target):
		battle._lose_ap(target, GameData.STONE_AP)


## Whether both of a pair of coursers bite: until they are badly hurt.
func both_bite(u: BattleUnit) -> bool:
	return u.data.knows("two_of_them") and u.data.hp > u.data.max_hp * (GameData.TWO_ABOVE_MORE if u.data.knows("littermates") else GameData.TWO_ABOVE)


## One each: whom the second goes for: the nearest enemy to them besides "target", in sight, near enough.
func other_mark(u: BattleUnit, target: BattleUnit) -> BattleUnit:
	var most := GameData.APART_MORE if u.data.knows("wider_apart") else GameData.APART_TILES
	var near := battle.enemies_of(u).filter(func(e): return e != target and e.is_alive() and not e.out_of_it() and BattleGrid.manhattan(e.cell, u.cell) <= most \
		and (not battle.fog or battle.sees_unit(u, e)))
	near.sort_custom(func(a, b): return [BattleGrid.manhattan(a.cell, u.cell), battle.number_of(a)] < [BattleGrid.manhattan(b.cell, u.cell), battle.number_of(b)])
	return near[0] if not near.is_empty() else null


## Whoever is no longer held (its holder dead, gone, pushed off, dazed or off balance) is free at once: a friend can do it.
func check_holds() -> void:
	for u in battle.units:
		if u.held_by != null and not holds(u.held_by, u):
			u.held_by = null
			u.rooted = u.netted
			u.queue_redraw()
			if not u.rooted:
				_float(u, Loc.t("Let go!"), Color(0.6, 0.9, 0.55))
				_say(Loc.t("%s is free again.") % _name(u))


## Already seized by something: gripped, netted, staked down or off balance.
func seized(u: BattleUnit) -> bool:
	return u.rooted or u.netted or u.ap_penalty > 0


## Where "u" steps back to when it hauls "target" onto its own tile: straight away from it, else to a side. NO_CELL for nowhere.
func haul_cell(u: BattleUnit, target: BattleUnit) -> Vector2i:
	var away := u.cell - target.cell
	for d in [away, Vector2i(away.y, away.x), Vector2i(-away.y, -away.x)]:
		var c: Vector2i = u.cell + d
		if battle.grid.is_walkable(c) and battle.unit_at(c) == null:
			return c
	return Battle.NO_CELL


## The ant steps back and drags "target" onto the tile it leaves. Whoever was gripped stays so, in its jaws now.
func haul(u: BattleUnit, target: BattleUnit) -> void:
	var to := haul_cell(u, target)
	if to == Battle.NO_CELL or target.data.is_object():
		return
	if battle.immovable(target, true):
		battle._stands_firm(target)
		return
	var from := u.cell
	if target.held_by != null:
		target.held_by = u
	if target.wall_kept:
		target.set_shield_wall(false)
	_say(Loc.t("%s drags %s out of the line.") % [_name(u), _name(target)])
	await u.move_along([to], battle.grid)
	await target.move_along([from], battle.grid)
	target.settle(battle.perch_height(from))
	_arrived(target)
	_arrived(u)


## Whether the queen's mark on "target" guides "u" (an ant).
func marked(target: BattleUnit, u: BattleUnit) -> bool:
	return target.brood_marked_until >= battle.round_number and target.brood_marked_until > 0 and target.team != u.team \
		and GameData.kin_of(u.data.kit_id) == "ants"


## Whether a Rally scent works on "u": the queen who gave it still stands.
func rallied(u: BattleUnit) -> bool:
	return u.rallied_by != null and battle.units.has(u.rallied_by) and u.rallied_by.is_alive()


## What the brood's scents and numbers add to "u"'s attack on "target": [[id, %], ...].
func scent_hits(u: BattleUnit, target: BattleUnit, ranged: bool) -> Array:
	var list: Array = []
	if not ranged and u.data.knows("swarm"):
		var others: int = battle.mates_beside(u, target.cell).filter(func(o): return GameData.kin_of(o.data.kit_id) == "ants" or (u.data.knows("a_new_hill") and not o.is_fleeing())).size()
		if others > 0:
			list.append(["swarm", mini(GameData.SWARM_MOST, others * GameData.SWARM_HIT)])
	if u.data.knows("scent_of_blood") and (target.bleed_turns > 0 or target.data.hp * 2 < target.data.max_hp):
		list.append(["scent_of_blood", GameData.SCENT_OF_BLOOD])  # step 38c
	if u.brand:  # step 46b
		list.append(["take_a_brand", -BattleBridge.BRAND_LESS])
	if target.named_until >= battle.round_number and target.named_until > 0 and BattleBridge.is_head(u):
		list.append(["all_at_one", BattleBridge.NAMED_HIT])
	if target.data.knows("nobody_strikes_her_first") and not target.dared.has(u):  # step 41j
		list.append(["nobody_strikes_her_first", -GameData.FIRST_BLOW_LESS])
	if u.startled:  # step 41i
		list.append(["startled_by_din", -GameData.DIN_LESS])
	elif u.clattered:
		list.append(["clatter", GameData.CLATTER_HIT])
	if u.circled == target:
		list.append(["circle_the_prey", GameData.BLIND_SIDE_HIT if u.data.knows("the_blind_side") else GameData.CIRCLE_HIT])
	if u.data.knows("ranked_volley") and ranged and target.volley_round == battle.round_number:  # step 38f
		var before := target.volley.filter(func(o): return o != u).size()
		if before > 0:
			list.append(["ranked_volley", before * GameData.VOLLEY_HIT])
	if u.oath_foe == target:
		list.append(["grave_oath", GameData.OATH_HIT])
	if u.cold_until >= battle.round_number and u.cold_hit > 0:
		list.append(["grave_chill", -u.cold_hit])
	if GameData.kin_of(u.data.kit_id) == "goblins" and target.team != u.team:  # step 38h
		if target.shiny_until >= battle.round_number:
			list.append(["shiny_ones_first", GameData.SHINY_HIT])
		if target.head_until >= battle.round_number:
			list.append(["bring_me_its_head", GameData.HEAD_HIT_BONUS])
	if target.hunted_until >= battle.round_number and GameData.kin_of(u.data.kit_id) == "orcs" and target.team != u.team:
		list.append(["hunt_the_chief", GameData.HUNTED_HIT])  # step 38g
	if rallied(u):
		list.append(["rally_scent", GameData.RALLY_SCENT])
	if marked(target, u):
		list.append(["mark_for_the_brood", GameData.BROOD_MARK])
	return list


## The ants near enough for "u"'s Rally scent (not herself).
func rally(u: BattleUnit) -> Array:
	return battle.units.filter(func(o): return o != u and o.team == u.team and o.is_alive() and not o.out_of_it() \
		and GameData.kin_of(o.data.kit_id) == "ants" and BattleGrid.manhattan(o.cell, u.cell) <= GameData.RALLY_SCENT_RANGE)


func rally_scent(u: BattleUnit) -> void:
	for o in rally(u):
		o.rallied_by = u
		o.add_fatigue(-GameData.RALLY_SCENT_FATIGUE)
	_say(Loc.t("%s gives off a scent that rallies the brood: +%d to hit and Resolve until her next turn.") % [_name(u), GameData.RALLY_SCENT])


## Workers out of the ground at the edge nearest to her.
func call_the_brood(u: BattleUnit) -> void:
	var cells := edge_cells(u.cell, GameData.BROOD_CALL if battle.enemy_tier >= GameData.CALL_FULL_TIER else 1)
	for c in cells:
		summon("gold_ant", u.team, c)
	_say(Loc.t("%s calls the brood: %d more come up out of the ground at the edge of the field.") % [_name(u), cells.size()])


## An ant was wounded and lives: those near it are quicker next round.
func alarm(u: BattleUnit) -> void:
	for o in battle.units:
		if o != u and o.team == u.team and GameData.kin_of(o.data.kit_id) == "ants" and BattleGrid.manhattan(o.cell, u.cell) <= GameData.ALARM_SCENT_RANGE:
			o.alarmed_round = battle.round_number + 1


# ------------------------------------------------------------------ the wolves (step 38c)

## Harry: a tile back from "foe" after the bite, straight away or aside, with no free attack; it stays if there is none.
func back_off(u: BattleUnit, foe: BattleUnit) -> void:
	var to := haul_cell(u, foe)
	if u.rooted or to == Battle.NO_CELL:
		return
	u.moved = true
	await u.move_along([to], battle.grid)
	_arrived(u)


## Circle the prey: the free tiles beside an enemy it stands next to, up to CIRCLE_TILES walked: tile -> the way there.
func circle_cells(u: BattleUnit) -> Dictionary:
	var cells := {}
	if u.rooted:
		return cells
	for e in battle.enemies_of(u).filter(func(o): return o.is_alive() and not o.data.is_object() and BattleGrid.manhattan(o.cell, u.cell) == 1):
		for a in BattleGrid.DIRS:
			var mid: Vector2i = u.cell + a
			if not battle.grid.is_walkable(mid) or battle.unit_at(mid) != null:
				continue
			for b in BattleGrid.DIRS:
				var to: Vector2i = mid + b
				if to != u.cell and BattleGrid.manhattan(to, e.cell) == 1 and battle.grid.is_walkable(to) and battle.unit_at(to) == null:
					cells[to] = [mid, to]
	return cells


## Walks round to "to" (one of circle_cells), with no free attack: whom it circled, it strikes more surely this turn.
func circle(u: BattleUnit, to: Vector2i) -> void:
	var way: Array = circle_cells(u)[to]
	var prey := battle.enemies_of(u).filter(func(e): return e.is_alive() and BattleGrid.manhattan(e.cell, u.cell) == 1 and BattleGrid.manhattan(e.cell, to) == 1)
	u.moved = true
	_say(Loc.t("%s circles %s.") % [_name(u), _name(prey[0])])
	await u.move_along(way, battle.grid)
	u.circled = prey[0]
	_arrived(u)


## Call the hunt: whom the pack goes for: the nearest enemy the warg knows of. null for nobody.
func hunt_prey(u: BattleUnit) -> BattleUnit:
	var foes := battle.known_enemies(u).filter(func(e): return e.is_alive() and not e.is_fleeing() and not e.data.is_object())
	foes.sort_custom(func(a, b): return BattleGrid.manhattan(a.cell, u.cell) < BattleGrid.manhattan(b.cell, u.cell))
	return null if foes.is_empty() else foes[0]


## The way of each of the pack who can come nearer "prey" at once: [[unit, path], ...]. Not whoever has an enemy at its side.
func hunt_way(o: BattleUnit, prey: BattleUnit, tiles := GameData.HUNT_TILES) -> Array:
	if o.rooted or not battle.enemies_of(o).filter(func(e): return BattleGrid.manhattan(e.cell, o.cell) == 1).is_empty():
		return []
	var flood := battle.move_flood(o, tiles)
	var best := o.cell
	for c in flood:
		if BattleGrid.manhattan(c, prey.cell) < BattleGrid.manhattan(best, prey.cell) or (BattleGrid.manhattan(c, prey.cell) == BattleGrid.manhattan(best, prey.cell) \
				and int(flood[c]["dist"]) < int(flood[best]["dist"])):
			best = c
	return [] if best == o.cell else BattleGrid.path_to(flood, best)


## The howl: every other wolf runs up to HUNT_TILES toward the prey at once, for nothing.
func call_the_hunt(u: BattleUnit, prey: BattleUnit) -> void:
	_say(Loc.t("%s howls, and the whole pack closes in on %s.") % [_name(u), _name(prey)])
	for o in battle.units.duplicate():
		if o == u or o.team != u.team or not o.is_alive() or o.is_fleeing() or not (GameData.kin_of(o.data.kit_id) == "wolves" or (o.is_animal() and u.data.knows("they_all_come"))) or not battle.units.has(prey):
			continue
		var way := hunt_way(o, prey)
		if way.is_empty():
			continue
		await _run(o, way)
		o.steps_taken = 0  # not of its own turn


## A Bone-breaker's bite: the first one breaks a bone, and that costs AP every turn for the rest of the battle.
func break_bone(target: BattleUnit) -> void:
	if target.bone_broken:
		return
	target.bone_broken = true
	_float(target, Loc.t("A bone breaks!"), Color(1.0, 0.55, 0.3))
	weaken(target, GameData.BROKEN_BONE_AP, -1)


## Shake and fling: thrown a tile straight away, off balance. Into someone: both off balance, nobody moves. Against a rock or the
## edge: only off balance.
func fling(u: BattleUnit, target: BattleUnit) -> void:
	if battle.immovable(target, true) or target.data.is_object():
		battle._stands_firm(target)
		return
	var there := battle.unit_at(target.cell + (target.cell - u.cell).sign())
	var lost := battle.ap_lost(u, "sweep")
	if there == null:
		await battle._push(u, target)
	elif not there.data.is_object():
		_say(Loc.t("%s is flung into %s.") % [_name(target), _name(there)])
		if not there.data.knows("heavy_with_eggs") and battle._lose_ap(there, lost):
			_float(there, Loc.t("Off balance!"))
	if target.is_alive() and battle._lose_ap(target, lost):
		_float(target, Loc.t("Off balance!"))


# ------------------------------------------------------------------ the mill-pond (step 41j)

## Whether "cell" is water: a pool, or ground a pond master has flooded.
func is_water(cell: Vector2i) -> bool:
	return battle.grid.obstacles.get(cell, "") == "pool" or battle.grid.ground.get(cell, {}).get("kind", "") == "flood"


## Whether whoever stands on "cell" has water beside them, or stands in it.
func by_water(cell: Vector2i) -> bool:
	return is_water(cell) or BattleGrid.DIRS.any(func(d): return is_water(cell + d))


## Who can be dragged under now: beside water, breathing, and not just come up.
func can_drown(u: BattleUnit) -> bool:
	return by_water(u.cell) and not u.data.has_trait("undead") and not u.data.is_object() and not u.frozen and not u.cocooned


## A turn under the water: Health lost whatever the armor, and the next turn gone. Whoever cannot be moved keeps their feet.
func drown(u: BattleUnit, target: BattleUnit) -> void:
	if battle.immovable(target, true):
		battle._stands_firm(target)
		return
	var dmg := battle.rng.randi_range(GameData.DROWN_DAMAGE.x, GameData.DROWN_DAMAGE.y)
	_say(Loc.t("%s goes under with %s. The water closes, and it is a long time before anybody comes up.") % [_name(target), _name(u)])
	await battle._shield_wound(u, target, dmg)
	if target.is_alive() and battle.units.has(target):
		target.frozen = true
		target.half_drowned = true
		_float(target, Loc.t("Half drowned!"), Color(0.6, 0.82, 0.95))


## Through the water: the free tiles beside water within SWIM_TILES, for one who stands beside some.
func swim_cells(u: BattleUnit) -> Array:
	var out: Array = []
	if u.rooted or not by_water(u.cell):
		return out
	for y in range(-GameData.SWIM_TILES, GameData.SWIM_TILES + 1):
		for x in range(-GameData.SWIM_TILES, GameData.SWIM_TILES + 1):
			var c := u.cell + Vector2i(x, y)
			if c != u.cell and absi(x) + absi(y) <= GameData.SWIM_TILES and battle.grid.is_walkable(c) and battle.unit_at(c) == null and by_water(c):
				out.append(c)
	return out


func swim(u: BattleUnit, cell: Vector2i) -> void:
	_say(Loc.t("%s steps into the water as others go down a stair, and comes up somewhere else.") % _name(u))
	u.moved = true
	await u.dig_in()
	u.come_up()
	u.cell = cell
	u.position = battle.grid.cell_to_world(cell)
	_arrived(u)


## The tiles a sluice floods: those round it that somebody could stand on.
func sluice_cells(u: BattleUnit) -> Array:
	var out: Array = []
	for y in range(-GameData.SLUICE_REACH, GameData.SLUICE_REACH + 1):
		for x in range(-GameData.SLUICE_REACH, GameData.SLUICE_REACH + 1):
			var c := u.cell + Vector2i(x, y)
			if absi(x) + absi(y) <= GameData.SLUICE_REACH and battle.grid.is_walkable(c):
				out.append(c)
	return out


## How far "cell" is from the nearest water (99: there is none).
func to_water(cell: Vector2i) -> int:
	var best := 99
	for c in battle.grid.obstacles:
		if battle.grid.obstacles[c] == "pool":
			best = mini(best, BattleGrid.manhattan(c, cell))
	for c in battle.grid.ground:
		if battle.grid.ground[c]["kind"] == "flood":
			best = mini(best, BattleGrid.manhattan(c, cell))
	return best


## Where one of the drowned steps to with whom it holds, who comes onto the tile it leaves: nearer to the water than it stands. NO_CELL when that one is there already.
func walk_cell(u: BattleUnit, target: BattleUnit) -> Vector2i:
	var best := Battle.NO_CELL
	if by_water(target.cell):
		return best
	var least := to_water(u.cell)
	if least >= 99:
		return best
	for d in BattleGrid.DIRS:
		var c: Vector2i = u.cell + d
		if battle.grid.is_walkable(c) and battle.unit_at(c) == null and (to_water(c) < least or best == Battle.NO_CELL and by_water(u.cell)):
			least = mini(least, to_water(c))
			best = c
	return best


func walk_to_water(u: BattleUnit, target: BattleUnit) -> void:
	if battle.immovable(target, true):
		battle._stands_firm(target)
		return
	var to := walk_cell(u, target)
	if to == Battle.NO_CELL:
		return
	var from := u.cell
	target.held_by = null  # (its hands do not open while it walks)
	_say(Loc.t("%s walks %s a little nearer to the water.") % [_name(u), _name(target)])
	await u.move_along([to], battle.grid)
	await target.move_along([from], battle.grid)
	target.settle(battle.perch_height(from))
	_arrived(target)
	_arrived(u)
	if u.is_alive() and target.is_alive() and BattleGrid.manhattan(u.cell, target.cell) == 1:
		grip(u, target)


## The way a rusalka's song walks "target": each step to the free tile beside them that is nearest to water, up to SONG_TILES or the water's edge.
func song_way(target: BattleUnit) -> Array:
	var way: Array = []
	var at := target.cell
	while way.size() < GameData.SONG_TILES and not by_water(at):
		var next := Battle.NO_CELL
		var least := to_water(at)
		for d in BattleGrid.DIRS:
			var c: Vector2i = at + d
			if battle.grid.is_walkable(c) and battle.unit_at(c) == null and to_water(c) < least:
				least = to_water(c)
				next = c
		if next == Battle.NO_CELL:
			break
		way.append(next)
		at = next
	return way


func song(u: BattleUnit, target: BattleUnit) -> void:
	_float(u, Loc.t("Sings..."), Color(0.7, 0.88, 0.95))
	if battle.rng.randi_range(1, 100) <= battle.morale_chance(target, GameData.SONG_NERVE):
		_say(Loc.t("%s hears somebody singing over the water, and stays where they are.") % _name(target))
		return
	if battle.immovable(target, true):
		battle._stands_firm(target)
		return
	_say(Loc.t("%s hears somebody singing over the water, and goes to see who it is.") % _name(target))
	await target.move_along(song_way(target), battle.grid)
	target.settle(battle.perch_height(target.cell))
	_arrived(target)
	check_holds()


func comb_water(u: BattleUnit, target: BattleUnit) -> void:
	_say(Loc.t("%s draws the comb through her hair, and the water runs out of it to %s's feet, and round them.") % [_name(u), _name(target)])
	lay_ground(battle.area_cells(target.cell), "flood", u.team)


func tickle(target: BattleUnit) -> void:
	battle._lose_ap(target, GameData.TICKLE_AP)
	if not target.data.never_tires():
		target.fatigue = mini(target.max_fatigue, target.fatigue + GameData.TICKLE_FATIGUE)
	_float(target, Loc.t("Ha! Ha! Ha!"), Color(0.95, 0.85, 0.5))
	_say(Loc.t("%s laughs until there is no breath left to laugh with.") % _name(target))


## Never dry: at the start of its turn, beside water.
func drink_in(u: BattleUnit) -> void:
	if not u.data.knows("never_dry") or not by_water(u.cell) or u.data.hp >= u.data.max_hp:
		return
	var back := mini(GameData.WATER_HEALTH, u.data.max_hp - u.data.hp)
	u.data.hp += back
	_float(u, "+%d" % back, Color(0.6, 0.85, 0.95))
	_say(Loc.t("The water gives %s back %d Health.") % [_name(u), back])
	u.queue_redraw()


# ------------------------------------------------------------------ the bronze birds (step 41i)

## A bronze feather in somebody: a little Health, never the last.
func barb(u: BattleUnit) -> void:
	var lost := mini(battle.rng.randi_range(GameData.BARB_DAMAGE.x, GameData.BARB_DAMAGE.y), u.data.hp - 1)
	if lost <= 0:
		return
	u.data.hp -= lost
	_float(u, "-%d" % lost, Color(0.95, 0.7, 0.35))
	_say(Loc.t("The bronze feathers cut %s: %d Health lost.") % [_name(u), lost])
	u.queue_redraw()


## The filth round an old one: poisoned, but for the undead.
func foul(u: BattleUnit) -> void:
	if u.data.has_trait("undead"):
		return
	u.poison = maxi(u.poison, GameData.FILTH_TURNS)
	_float(u, Loc.t("Poisoned!"), Color(0.6, 0.85, 0.4))
	_say(Loc.t("%s breathes what the flock has left there, and is poisoned.") % _name(u))
	u.queue_redraw()


## Bronze rain on "cell" and the tiles next to it: a feather in every enemy there, with no roll, and the rest stand in the ground.
func bronze_rain(u: BattleUnit, cell: Vector2i) -> void:
	_say(Loc.t("%s shakes both wings, and it rains bronze.") % _name(u))
	var cells: Array = battle.area_cells(cell)
	for e in battle.enemies_of(u):
		if e.is_alive() and not e.out_of_it() and not e.data.is_object() and cells.has(e.cell):
			barb(e)
	lay_ground(cells, "barbs", u.team)


## Where a bird can fly to on Take wing: any free tile within WING_TILES it can stand on, over whoever is between.
func wing_cells(u: BattleUnit) -> Array:
	var out: Array = []
	if u.rooted:
		return out
	for y in range(-GameData.WING_TILES, GameData.WING_TILES + 1):
		for x in range(-GameData.WING_TILES, GameData.WING_TILES + 1):
			var c := u.cell + Vector2i(x, y)
			if c != u.cell and absi(x) + absi(y) <= GameData.WING_TILES and battle.grid.in_bounds(c) and battle.can_land(u, c):
				out.append(c)
	return out


func take_wing(u: BattleUnit, cell: Vector2i) -> void:
	_say(Loc.t("%s takes wing.") % _name(u))
	await leap(u, cell)


## Bronze wings: wounded by hand, a bird flutters a tile away from whoever did it, once a round, unless it cowers.
func flutter_cell(u: BattleUnit, foe: BattleUnit) -> Vector2i:
	if not u.data.knows("bronze_wings") or u.startled or u.rooted or not u.is_alive() or not battle.units.has(u) or u.is_fleeing() or u.out_of_it() \
			or u.flutter_round == battle.round_number:
		return Battle.NO_CELL
	var to := haul_cell(u, foe)
	return to if to != Battle.NO_CELL and battle.can_land(u, to) else Battle.NO_CELL


func flutter(u: BattleUnit, foe: BattleUnit) -> void:
	var to := flutter_cell(u, foe)
	if to == Battle.NO_CELL:
		return
	u.flutter_round = battle.round_number
	_float(u, Loc.t("Flutters off!"), Color(0.95, 0.8, 0.5))
	await u.move_along([to], battle.grid, true)
	u.settle(battle.perch_height(to))
	_arrived(u)


## Where a shrike sets down whom it snatches: the free tile within SNATCH_TILES of them farthest from their friends, with a free one beside it for itself. {} for nowhere, or
## somebody too heavy (heavy armor, a horse's body) or too well planted.
func snatch_plan(u: BattleUnit, target: BattleUnit) -> Dictionary:
	if target.data.is_object() or target.data.body_type() == "centaur" or GameData.armor_path(target.data.gear("chest")) == "heavy_armor":
		return {}
	var mates: Array = battle.units.filter(func(o): return o != target and o.team == target.team and o.is_alive())
	var best := {}
	var best_key := []
	for y in range(-GameData.SNATCH_TILES, GameData.SNATCH_TILES + 1):
		for x in range(-GameData.SNATCH_TILES, GameData.SNATCH_TILES + 1):
			var c := target.cell + Vector2i(x, y)
			if absi(x) + absi(y) < 2 or absi(x) + absi(y) > GameData.SNATCH_TILES or not battle.grid.is_walkable(c) or battle.unit_at(c) != null:
				continue
			var beside := BattleGrid.DIRS.map(func(d): return c + d).filter(func(n): return battle.grid.is_walkable(n) and battle.unit_at(n) == null)
			if beside.is_empty():
				continue
			var key := [0 if mates.is_empty() else -mates.map(func(o): return BattleGrid.manhattan(o.cell, c)).min(), c.x, c.y]
			if best.is_empty() or key < best_key:
				best = {"to": c, "own": beside[0]}
				best_key = key
	return best


func snatch(u: BattleUnit, target: BattleUnit) -> void:
	if battle.immovable(target, true):
		battle._stands_firm(target)
		return
	var plan := snatch_plan(u, target)
	if plan.is_empty():
		return
	_say(Loc.t("%s has %s by the collar, and they are in the air.") % [_name(u), _name(target)])
	target.held_by = null
	target.rooted = target.netted
	await u.take_off()
	await u.move_along([plan["own"]], battle.grid, true)
	await target.move_along([plan["to"]], battle.grid, true)
	await u.land(battle.perch_height(plan["own"]))
	target.settle(battle.perch_height(plan["to"]))
	_arrived(u)
	_arrived(target)
	check_holds()
	await battle._shield_wound(u, target, battle.rng.randi_range(GameData.SNATCH_DAMAGE.x, GameData.SNATCH_DAMAGE.y))
	if target.is_alive() and battle.units.has(target) and battle._lose_ap(target, battle.ap_lost(u, "sweep")):
		_float(target, Loc.t("Off balance!"))


## The bronze birds a din made by "u" would startle: its enemies', near enough, not cowering yet.
func din_hears(u: BattleUnit) -> Array:
	return battle.units.filter(func(o): return o.team != u.team and o.is_alive() and not o.out_of_it() and not o.startled and o.data.knows("startled_by_din") \
		and BattleGrid.manhattan(o.cell, u.cell) <= GameData.DIN_RANGE)


func din(u: BattleUnit) -> void:
	for o in din_hears(u):
		o.startled = true
		o.clattered = false
		_float(o, Loc.t("Startled!"), Color(0.75, 0.88, 1.0))
		_say(Loc.t("%s cowers from the din: no wing, no rain, and a poor aim until the end of its next turn.") % _name(o))
		o.queue_redraw()


## The birds near enough to an old one to hear it clatter.
func flock_of(u: BattleUnit) -> Array:
	return battle.units.filter(func(o): return o != u and o.team == u.team and o.is_alive() and not o.out_of_it() and o.data.knows("startled_by_din") \
		and BattleGrid.manhattan(o.cell, u.cell) <= GameData.CLATTER_RANGE)


func clatter(u: BattleUnit) -> void:
	_say(Loc.t("%s beats its bronze wings together, and the flock takes heart.") % _name(u))
	for o in flock_of(u):
		o.startled = false
		o.clattered = true
		_float(o, Loc.t("Clatter!"), Color(1.0, 0.85, 0.4))
		o.queue_redraw()


## The tiles an old one fouls: those round it.
func foul_cells(u: BattleUnit) -> Array:
	var out: Array = []
	for y in range(-GameData.FILTH_REACH, GameData.FILTH_REACH + 1):
		for x in range(-GameData.FILTH_REACH, GameData.FILTH_REACH + 1):
			var c := u.cell + Vector2i(x, y)
			if absi(x) + absi(y) <= GameData.FILTH_REACH and battle.grid.in_bounds(c) and battle.grid.is_walkable(c):
				out.append(c)
	return out


# ------------------------------------------------------------------ the spiders (step 38d)

## Reel in: someone in a web dragged a tile nearer (Battle.pull_cell), still in it.
func reel_in(u: BattleUnit, target: BattleUnit) -> void:
	if battle.immovable(target, true):
		battle._stands_firm(target)
		return
	var to := battle.pull_cell(u, target)
	if to == Battle.NO_CELL:
		return
	_say(Loc.t("%s reels %s in on its silk.") % [_name(u), _name(target)])
	await target.move_along([to], battle.grid)
	target.settle(battle.perch_height(to))
	_arrived(target)
	check_holds()


## Acid spatter on "cell" and the tiles next to it: every enemy there burned at once, with no roll, and the acid stays.
func acid_spatter(u: BattleUnit, cell: Vector2i) -> void:
	_say(Loc.t("%s spatters the ground with acid.") % _name(u))
	var cells: Array = battle.area_cells(cell)
	for e in battle.enemies_of(u):
		if e.is_alive() and not e.out_of_it() and not e.data.is_object() and cells.has(e.cell):
			burn(e, GameData.BONE_ACID if u.data.knows("down_to_the_bone") else 0)
	lay_ground(cells, "acid", u.team)


## Where a spitter can scuttle to: free tiles up to SCUTTLE_TILES of walking away (a BattleGrid.flood).
func scuttle_cells(u: BattleUnit) -> Dictionary:
	if u.rooted:
		return {}
	var flood := battle.grid.flood(u.cell, GameData.SCUTTLE_TILES + (GameData.WALL_TILES if u.data.knows("up_the_wall") else 0), battle.occupied_cells(u))
	var out := {}
	for c in flood:
		if c != u.cell:
			out[c] = BattleGrid.path_to(flood, c)
	return out


func scuttle(u: BattleUnit, cell: Vector2i) -> void:
	var way: Array = scuttle_cells(u)[cell]
	u.moved = true
	_say(Loc.t("%s scuttles back out of reach.") % _name(u))
	await u.move_along(way, battle.grid)
	_arrived(u)


## The free tiles by a broodmother her young come out on.
func spawn(u: BattleUnit) -> void:
	var cells := cells_round(u.cell, GameData.SPAWN_COUNT, 2)
	for c in cells:
		summon("spiderling", u.team, c)
	_say(Loc.t("%d spiderlings pour out of %s.") % [cells.size(), _name(u)])


## Silk the ground: the tile picked beside her and the two at its sides, a line across her front.
func silk_cells(u: BattleUnit, cell: Vector2i) -> Array:
	var dir := cell - u.cell
	var side := Vector2i(dir.y, dir.x)
	return [cell, cell + side, cell - side].filter(func(c): return battle.grid.is_walkable(c))


## How many turns "u"'s venom works.
func poison_turns(u: BattleUnit) -> int:
	return GameData.POISON_TURNS + (GameData.MOTHER_VENOM_TURNS if u.data.knows("mother_of_the_brood") else 0) + (GameData.LINGERING_TURNS if u.data.knows("lingering") else 0) \
		+ (GameData.SLOW_POISON_TURNS if u.data.knows("slow_poison") else 0)


# ------------------------------------------------------------------ the boars (step 38e)

## Toss: over its back to the tile behind it, off balance; if that tile is taken, only off balance.
func toss(u: BattleUnit, target: BattleUnit) -> void:
	if battle.immovable(target, true) or target.data.is_object():
		battle._stands_firm(target)
		return
	var to := u.cell + (u.cell - target.cell)
	if battle.grid.is_walkable(to) and battle.unit_at(to) == null:
		_say(Loc.t("%s tosses %s over its back.") % [_name(u), _name(target)])
		target.rooted = false
		if target.wall_kept:
			target.set_shield_wall(false)
		await target.take_off()
		await target.move_along([to], battle.grid, true)
		await target.land(battle.perch_height(to))
		_arrived(target)
		check_holds()
	_off_balance(u, target)


func _off_balance(u: BattleUnit, target: BattleUnit) -> void:
	if target.data.knows("heavy_with_eggs"):
		return
	if target.is_alive() and battle._lose_ap(target, battle.ap_lost(u, "sweep")):
		_float(target, Loc.t("Off balance!"))


## Shoulder barge: up to BARGE_TILES back, away from it; into someone, both are knocked off balance and it stops there.
func barge(u: BattleUnit, target: BattleUnit) -> void:
	var dir := (target.cell - u.cell).sign()
	for _i in GameData.BARGE_TILES:
		var there := battle.unit_at(target.cell + dir)
		if there != null and not there.data.is_object():
			_say(Loc.t("%s crashes into %s.") % [_name(target), _name(there)])
			_off_balance(u, target)
			_off_balance(u, there)
			return
		if not await battle._push(u, target):
			return


## The runs through somebody a boar's action can make now ("range" tiles, "most" people): the tile beside it that way -> the plan
## (run_through).
func run_plans(u: BattleUnit, id: String) -> Dictionary:
	var a: Dictionary = GameData.ACTIONS[id]
	var plans := {}
	for dir in BattleGrid.DIRS:
		var plan := run_through(u, dir, act_range(u, id), int(a.get("most", 99)))
		if not plan.is_empty():
			plans[u.cell + dir] = plan
	return plans


## Whether something holds or slows "u" that it could shake off.
func burdened(u: BattleUnit) -> bool:
	return u.rooted or u.netted or u.blinded or u.wrapped or u.reeled > 0


## Shake it off: free of every net, grip, stake and dirt, the AP a blow cost it this turn back, and some breath.
func shake_off(u: BattleUnit) -> void:
	u.rooted = false
	u.netted = false
	u.held_by = null
	u.blinded = false
	u.wrapped = false
	u.ap += u.reeled
	u.reeled = 0
	u.add_fatigue(-GameData.SHAKE_FATIGUE)
	u.queue_redraw()
	_say(Loc.t("%s shakes itself free of everything that holds it.") % _name(u))


# ------------------------------------------------------------------ the undead (step 38f)

## Whether "u" stands in a locked rank now: its shield locked, and a neighbour's too.
func locked_up(u: BattleUnit) -> bool:
	return u.locked and u.data.has_shield() and lock_mates(u).any(func(o): return o.locked)


## The shielded legionaries beside "u".
func lock_mates(u: BattleUnit) -> Array:
	return battle.mates_beside(u).filter(func(o): return o.data.kit_id == u.data.kit_id and o.data.has_shield() and not o.heaped)


## A shot at a locked rank from the side it faces (the other army's) does nothing: shoot from beside or behind.
func shot_stopped(target: BattleUnit, from: Vector2i) -> bool:
	if not locked_up(target):
		return false
	return from.x < target.cell.x if target.team == GameData.TEAM_ENEMY else from.x > target.cell.x


## Someone stepped from "left" to where they stand now: the dogged ones that were beside them follow onto the tile they left (the
## first of them; once between its turns).
func follow(unit: BattleUnit, left: Vector2i) -> void:
	for e in battle.enemies_of(unit):
		if not e.data.knows("dogged") or e.dogged_used or e.rooted or not battle.exerts_zoc(e) or BattleGrid.manhattan(e.cell, left) != 1 \
				or BattleGrid.manhattan(e.cell, unit.cell) == 1 or not battle.grid.is_walkable(left) or battle.unit_at(left) != null:
			continue
		e.dogged_used = true
		_float(e, Loc.t("Follows!"), Color(0.85, 0.9, 1.0))
		_say(Loc.t("%s comes after %s.") % [_name(e), _name(unit)])
		await e.move_along([left], battle.grid)
		_arrived(e)
		return


## Cold in the bones: slower in the next round (and the one after, "rounds" 2), and surer to miss ("hit").
func chill(target: BattleUnit, initiative: int, hit: int, rounds: int) -> void:
	target.cold_until = maxi(target.cold_until, battle.round_number + rounds)
	target.cold_initiative = maxi(target.cold_initiative, initiative)
	target.cold_hit = maxi(target.cold_hit, hit)
	target.queue_redraw()


## One of the undead fell: the wardens beside it swear against whoever did it.
func oath(dead: BattleUnit, killer: BattleUnit) -> void:
	if GameData.kin_of(dead.data.kit_id) != "undead":
		return
	for o in battle.units:
		if o != dead and o.team == dead.team and o.is_alive() and o.data.knows("grave_oath") and BattleGrid.manhattan(o.cell, dead.cell) == 1:
			o.gift_ap += GameData.OATH_AP
			o.oath_foe = killer if killer != null and killer.team != o.team else o.oath_foe
			_float(o, Loc.t("Grave oath!"), Color(0.75, 0.9, 1.0))
			_say(Loc.t("%s swears on the fallen: %d more AP on its next turn.") % [_name(o), GameData.OATH_AP])


## The bodies a Draugr Lord can raise: people only (no beasts, no wagon), nearest first.
func raisable(u: BattleUnit) -> Array:
	return bodies_near(u, GameData.RAISE_RANGE).filter(func(f): return not f["unit"].data.is_beast() and f["unit"].data.body_type() == "humanoid" \
		and not f["unit"].summoned)


## The nearest of them stands up as a skeleton, in what that body wore and held: against its friends, if it was one of theirs. The
## gear stays the dead one's: nothing of the risen is loot.
func raise_the_fallen(u: BattleUnit) -> void:
	var bodies := raisable(u)
	if bodies.is_empty():
		return
	var body: Dictionary = bodies[0]
	var was: Combatant = body["unit"].data
	take_body(body)
	var risen := summon("skeleton", u.team, body["cell"])
	risen.risen = true  # its bones do not stand up a second time
	for slot in ["right_hand", "left_hand", "chest", "head", "legs", "feet", "hands"]:
		risen.data.set_gear(slot, was.gear(slot) if was.gear(slot) != "" or slot != "right_hand" else risen.data.gear(slot))
	risen.data.set_gear("usable", was.gear("usable"))
	risen.data.supply_ammo()
	risen.data.display_name = Loc.t("%s, risen") % was.display_name
	risen.refresh_look()
	_float(risen, Loc.t("Risen!"), Color(0.75, 0.9, 1.0))
	_say(Loc.t("%s raises a hand, and %s stands up again, dead, on its side.") % [_name(u), was.display_name])


## Three skeletons claw their way out of the ground round the king.
func wake_the_host(u: BattleUnit) -> void:
	var cells := cells_round(u.cell, GameData.HOST_COUNT, 3)
	for c in cells:
		summon("skeleton", u.team, c)
	_say(Loc.t("The ground opens round %s: %d skeletons claw their way out.") % [_name(u), cells.size()])


## Whom a word or a chill of "u"'s reaches: the enemies within "tiles".
func foes_within(u: BattleUnit, tiles: int) -> Array:
	return battle.enemies_of(u).filter(func(o): return o.is_alive() and not o.out_of_it() and not o.data.is_object() and BattleGrid.manhattan(o.cell, u.cell) <= tiles)


## Whether "u" has its lord near (a leader of the undead within LORD_RANGE).
func near_lord(u: BattleUnit) -> bool:
	return battle.units.any(func(o): return o != u and o.team == u.team and o.is_alive() and GameData.kin_of(o.data.kit_id) == "undead" \
		and bool(GameData.KITS.get(o.data.kit_id, {}).get("leader", false)) and BattleGrid.manhattan(o.cell, u.cell) <= GameData.LORD_RANGE)


# ------------------------------------------------------------------ the orcs (step 38g)

func _is_orc(u: BattleUnit) -> bool:
	return GameData.kin_of(u.data.kit_id) == "orcs"


## The orcs of "u"'s side within "tiles" of it, itself among them.
func orcs_within(u: BattleUnit, tiles: int) -> Array:
	return battle.units.filter(func(o): return o.team == u.team and o.is_alive() and not o.out_of_it() and _is_orc(o) and BattleGrid.manhattan(o.cell, u.cell) <= tiles)


## A Blood frenzy: a blow of its that wounded gives it Health back.
func blood_drunk(u: BattleUnit) -> void:
	if u.frenzied:
		_mend(u, GameData.FRENZY_HEALTH)


func _mend(u: BattleUnit, health: int) -> void:
	var back := mini(health, u.data.max_hp - u.data.hp)
	if back <= 0 or not u.is_alive():
		return
	u.data.hp += back
	u.queue_redraw()
	_float(u, "+%d" % back, Color(0.6, 0.9, 0.55))


## Whom a Bellowed order would have "o" strike: the weakest enemy its right hand's weapon reaches; null for nobody, or if "o" is
## no orc or cannot strike.
func order_prey(o: BattleUnit) -> BattleUnit:
	if not _is_orc(o) or o.is_fleeing() or o.out_of_it():
		return null
	var was := o.data.forced_hand
	o.data.forced_hand = "right_hand"
	var foes := battle.enemies_of(o).filter(func(e): return e.is_alive() and battle.may_strike(o, e) and battle.reaches(o, e.cell, o.cell))  # (whatever AP it has left)
	o.data.forced_hand = was
	foes.sort_custom(func(a, b): return a.data.hp < b.data.hp)
	return null if foes.is_empty() else foes[0]


func blood_oath(u: BattleUnit) -> void:
	for o in orcs_within(u, GameData.OATH_RANGE):
		o.oath_until = battle.round_number + 1
		o.queue_redraw()
	_say(Loc.t("%s cuts its palm, and the orcs near it swear on the blood: +%d damage, this round and the next.") % [_name(u), GameData.OATH_DAMAGE])


## Make an example killed: those who saw it test their nerve, and the orcs near take heart.
func make_an_example(u: BattleUnit) -> void:
	_float(u, Loc.t("An example!"), Color(1.0, 0.4, 0.3))
	_say(Loc.t("%s holds up what is left for all to see.") % _name(u))
	for o in orcs_within(u, GameData.EXAMPLE_RANGE):
		o.heartened_until = battle.round_number + 1
	_frighten(u, GameData.EXAMPLE_RANGE, GameData.NERVE_BONUS)


func _frighten(u: BattleUnit, tiles: int, bonus: int) -> void:
	for e in foes_within(u, tiles):
		if not battle.feels_no_fear(e):
			battle.morale_check(e, bonus)


## Somebody fell to "killer": a skullbreaker's trophy frightens those near it, and a warchief near an orc that killed takes his due.
func orc_kill(dead: BattleUnit, killer: BattleUnit) -> void:
	if killer == null or killer.team == dead.team or not _is_orc(killer):
		return
	if killer.is_alive() and killer.data.knows("trophy_taker"):
		_float(killer, Loc.t("A trophy!"), Color(1.0, 0.4, 0.3))
		_say(Loc.t("%s takes a trophy.") % _name(killer))
		_frighten(killer, GameData.TROPHY_RANGE, GameData.TROPHY_BONUS)
	for o in orcs_within(killer, GameData.DUE_RANGE):
		if o.data.knows("warchiefs_due"):
			_mend(o, GameData.DUE_HEALTH)


## The resolve an example made and a bone banner lend "u".
func courage(u: BattleUnit) -> int:
	return (GameData.EXAMPLE_RESOLVE if u.heartened_until >= battle.round_number else 0) + (GameData.BANNER_RESOLVE if near_banner(u) else 0)


## The warchief drives them: every other orc with nobody at its side runs at the enemy nearest to it.
func drive_them_forward(u: BattleUnit) -> void:
	_say(Loc.t("%s drives the orcs forward.") % _name(u))
	for o in battle.units.duplicate():
		if o == u or o.team != u.team or not _is_orc(o) or not o.is_alive() or o.is_fleeing() or not battle.units.has(o):
			continue
		var way := drive_way(o)
		if way.is_empty():
			continue
		await _run(o, way)
		o.steps_taken = 0  # not of its own turn


func drive_way(o: BattleUnit) -> Array:
	var prey := hunt_prey(o)
	return [] if prey == null or BattleGrid.manhattan(prey.cell, o.cell) <= 1 else hunt_way(o, prey, GameData.DRIVE_TILES)


## Whom a warchief hunts: the most seasoned of the enemies it knows of (the highest level, then the most Health).
func chief_of(u: BattleUnit) -> BattleUnit:
	var foes := battle.known_enemies(u).filter(func(e): return e.is_alive() and not e.is_fleeing() and not e.data.is_object() and not e.out_of_it())
	foes.sort_custom(func(a, b): return [a.data.level, a.data.max_hp] > [b.data.level, b.data.max_hp])
	return null if foes.is_empty() else foes[0]


func hunt_the_chief(u: BattleUnit) -> void:
	var prey := chief_of(u)
	if prey == null:
		return
	prey.hunted_until = battle.round_number + 1
	prey.queue_redraw()
	_float(prey, Loc.t("Hunted!"), Color(1.0, 0.4, 0.3))
	_say(Loc.t("%s points at %s: every orc has +%d%% to hit them, this round and the next.") % [_name(u), _name(prey), GameData.HUNTED_HIT])


func gather_the_clans(u: BattleUnit) -> void:
	var cells := edge_cells(u.cell, GameData.CLANS_COUNT)
	for c in cells:
		summon("orc_warrior", u.team, c)
	_say(Loc.t("%s calls the clans: %d more orcs come over the edge of the field.") % [_name(u), cells.size()])


## The banner goes on the free tile next to its bearer that is farthest from the enemy.
func plant_banner(u: BattleUnit) -> void:
	var cells := cells_round(u.cell, 4, 1)
	if cells.is_empty():
		return
	var foes := battle.known_enemies(u)
	var near := func(c: Vector2i) -> int: return foes.reduce(func(least, e): return mini(least, BattleGrid.manhattan(e.cell, c)), 99)
	cells.sort_custom(func(a, b): return near.call(a) > near.call(b))
	battle.grid.set_banner(cells[0], u.team)
	_say(Loc.t("%s plants a banner of bones: the orcs near it will not run.") % _name(u))


func near_banner(u: BattleUnit) -> bool:
	return not battle.grid.banners.is_empty() and _is_orc(u) and battle.grid.banners.keys().any(func(c): return battle.grid.banners[c] == u.team \
		and BattleGrid.manhattan(c, u.cell) <= GameData.BANNER_RANGE)


## The enemy's banner on "u"'s tile or next to it, NO_CELL for none.
func enemy_banner(u: BattleUnit) -> Vector2i:
	for c in battle.grid.banners:
		if battle.grid.banners[c] != u.team and BattleGrid.manhattan(c, u.cell) <= 1:
			return c
	return Battle.NO_CELL


func tear_down(u: BattleUnit) -> void:
	var c := enemy_banner(u)
	if c == Battle.NO_CELL:
		return
	battle.grid.clear_banner(c)
	_float(u, Loc.t("Torn down!"), Color(0.6, 0.9, 0.55))
	_say(Loc.t("%s tears down the banner of bones.") % _name(u))


## Two at once: the weakest other enemy next to "first" that the second axe reaches; null for none (both go to the first).
func second_mark(u: BattleUnit, first: BattleUnit) -> BattleUnit:
	var near := battle.ability_targets(u, "two_at_once").filter(func(e): return e != first and BattleGrid.manhattan(e.cell, first.cell) == 1)
	near.sort_custom(func(a, b): return a.data.hp < b.data.hp)
	return null if near.is_empty() else near[0]


## Everyone beside it, friend or foe: a little damage past the armor (never the last of a friend's Health) and off balance.
func earth_shaker(u: BattleUnit) -> void:
	for o in battle.units.duplicate():
		if o == u or not battle.units.has(o) or not o.is_alive() or o.out_of_it() or o.data.is_object() or BattleGrid.manhattan(o.cell, u.cell) != 1:
			continue
		var dmg := battle.rng.randi_range(GameData.SHAKER_DAMAGE.x, GameData.SHAKER_DAMAGE.y)
		if o.team == u.team:
			dmg = mini(dmg, o.data.hp - 1)
		if dmg > 0:
			_say(Loc.t("The ground throws %s: [color=#ff8a70]%d damage[/color].") % [_name(o), dmg])
			await battle._shield_wound(u, o, dmg)
		_off_balance(u, o)


# ------------------------------------------------------------------ the goblins (step 38h)

func _is_goblin(u: BattleUnit) -> bool:
	return GameData.kin_of(u.data.kit_id) == "goblins"


func _leads(u: BattleUnit) -> bool:
	return bool(GameData.KITS.get(u.data.kit_id, {}).get("leader", false))


## The goblins of "u"'s side within "tiles" of it, itself among them.
func goblins_within(u: BattleUnit, tiles: int) -> Array:
	return battle.units.filter(func(o): return o.team == u.team and o.is_alive() and not o.out_of_it() and _is_goblin(o) and BattleGrid.manhattan(o.cell, u.cell) <= tiles)


## The goblins next to "u" it can hide behind: none of them a leader.
func lads(u: BattleUnit) -> Array:
	return battle.mates_beside(u).filter(func(o): return _is_goblin(o) and not _leads(o))


## Whether one of "u"'s side stands straight behind "target", seen from "from" (next to it).
func in_the_back(u: BattleUnit, target: BattleUnit, from: Vector2i) -> bool:
	if u.data.weapon()["ranged"] or BattleGrid.manhattan(from, target.cell) != 1:
		return false
	var there := battle.unit_at(target.cell + (target.cell - from))
	return there != null and there != u and there.team == u.team and there.is_alive() and not there.is_fleeing() and not there.data.is_object()


## The big ones: a centaur, an orc, or anyone in heavy armor.
func is_big(u: BattleUnit) -> bool:
	return ["centaur", "orc"].has(u.data.race_id) or (not u.data.is_beast() and not u.data.is_object() and u.data.band_strength("heavy") >= 0.5)


## What a goblin's size, its place behind the others, a hidden shot and a throne of shields add to its Defense: [[id, amount], ...].
func goblin_defenses(u: BattleUnit, ranged: bool, at_cell: Vector2i, attacker: BattleUnit) -> Array:
	var list: Array = []
	if not _is_goblin(u):
		return list
	var cell := u.cell if at_cell == Battle.NO_CELL else at_cell
	if ranged and u.data.knows("small_target"):
		list.append(["small_target", GameData.SMALL_TARGET_DEFENSE])
	if ranged and u.ducked:
		list.append(["shoot_from_behind", GameData.HIDDEN_SHOT_DEFENSE])
	if attacker != null and u.data.knows("behind_the_others") and battle.units.any(func(o): return o != u and o.team == u.team and o.is_alive() \
			and not o.data.is_object() and o.cell != cell and battle.grid.line_cells(attacker.cell, cell).has(o.cell)):
		list.append(["behind_the_others", GameData.BEHIND_DEFENSE])
	if u.throned:
		list.append(["throne_of_shields", GameData.THRONE_DEFENSE])
	elif battle.mates_beside(u, cell).any(func(o): return o.throned):
		list.append(["throne_of_shields", GameData.THRONE_MATES])
	return list


## Who takes the first attack meant for a boss hiding behind its lads: the one of them with the most Health; null for nobody.
func scapegoat(attacker: BattleUnit, target: BattleUnit) -> BattleUnit:
	if not target.hiding or attacker.team == target.team:
		return null
	var near := lads(target)
	near.sort_custom(func(a, b): return a.data.hp > b.data.hp)
	return null if near.is_empty() else near[0]


func can_whip(o: BattleUnit) -> bool:
	return _is_goblin(o) and not _leads(o) and not o.is_fleeing() and not o.out_of_it() and o.gift_ap == 0


## A whip's cut: "health" lost, never the last.
func _lash(o: BattleUnit, health: int) -> void:
	var lost := mini(health, o.data.hp - 1)
	if lost > 0:
		o.data.hp -= lost
		o.queue_redraw()
		_float(o, "-%d" % lost, Color(1.0, 0.42, 0.35))


## Whip them on: a little Health for AP, and its turn comes next if it has not acted yet.
func whip(u: BattleUnit, o: BattleUnit) -> void:
	_lash(o, GameData.WHIP_HEALTH)
	o.gift_ap += GameData.WHIP_AP
	if battle.turn_queue.has(o):
		battle.turn_queue.erase(o)
		battle.turn_queue.push_front(o)
	_say(Loc.t("%s lays the whip on %s: %d more AP on its next turn.") % [_name(u), _name(o), GameData.WHIP_AP])


func crack_the_whip(u: BattleUnit) -> void:
	_say(Loc.t("%s cracks the whip over the goblins near it: %d more AP for %d turns.") % [_name(u), GameData.CRACK_AP, GameData.CRACK_TURNS])
	for o in goblins_within(u, GameData.CRACK_RANGE):
		if o != u:
			_lash(o, GameData.CRACK_HEALTH)
			o.whipped_turns = GameData.CRACK_TURNS


## The best-armored of the enemies "u" knows of; null when nobody is in sight or nobody wears any.
func shiniest(u: BattleUnit) -> BattleUnit:
	var foes := battle.known_enemies(u).filter(func(e): return e.is_alive() and not e.is_fleeing() and not e.data.is_object() and not e.out_of_it() and e.armor_now() > 0)
	foes.sort_custom(func(a, b): return a.armor_now() > b.armor_now())
	return null if foes.is_empty() else foes[0]


func shiny_ones_first(u: BattleUnit) -> void:
	var prey := shiniest(u)
	if prey == null:
		return
	prey.shiny_until = battle.round_number + 1
	prey.queue_redraw()
	_float(prey, Loc.t("Shiny!"), Color(1.0, 0.4, 0.3))
	_say(Loc.t("%s wants what %s wears: every goblin has +%d%% to hit them, this round and the next.") % [_name(u), _name(prey), GameData.SHINY_HIT])


## The goblin archers and sharpshooters who could shoot at "e" from where they stand.
func shooters_at(u: BattleUnit, e: BattleUnit) -> Array:
	return battle.units.filter(func(o): return o != u and o.team == u.team and _is_goblin(o) and o.is_alive() and not o.is_fleeing() and not o.out_of_it() \
		and ["bow", "crossbow"].has(o.data.weapon_family()) and battle.ammo_reason(o) == "" and battle.may_strike(o, e) and battle.reaches(o, e.cell, o.cell))


func loose(u: BattleUnit, e: BattleUnit) -> void:
	_say(Loc.t("%s points at %s, and every bow lets go.") % [_name(u), _name(e)])
	for o in shooters_at(u, e):
		if not e.is_alive() or not battle.units.has(e):
			return
		battle._spend_ammo(o)
		await battle._blow_with(o, e, "right_hand", true)


func spent_netters(u: BattleUnit) -> Array:
	return goblins_within(u, 99).filter(func(o): return o.spent.has("cast_the_net") and o.data.knows("biggest_first"))


func net_them(u: BattleUnit) -> void:
	for o in spent_netters(u):
		o.spent.erase("cast_the_net")
	_say(Loc.t("%s has new nets brought up: the netters can throw again.") % _name(u))


func bring_me_its_head(u: BattleUnit, e: BattleUnit) -> void:
	e.head_until = battle.round_number + 1
	e.queue_redraw()
	_float(e, Loc.t("Marked!"), Color(1.0, 0.4, 0.3))
	_say(Loc.t("%s wants the head of %s: every goblin has +%d%% to hit them, this round and the next.") % [_name(u), _name(e), GameData.HEAD_HIT_BONUS])


## Somebody fell to "killer": the king pays the goblin who brings him the head he asked for.
func goblin_kill(dead: BattleUnit, killer: BattleUnit) -> void:
	if killer == null or killer.team == dead.team or not _is_goblin(killer) or dead.head_until < battle.round_number:
		return
	if killer == battle.current:
		killer.ap += GameData.HEAD_AP
	else:
		killer.gift_ap += GameData.HEAD_AP
	_float(killer, Loc.t("The head!"), Color(1.0, 0.85, 0.4))
	_say(Loc.t("%s has the head the king wanted: %d more AP.") % [_name(killer), GameData.HEAD_AP])


func the_kings_teeth(u: BattleUnit) -> void:
	var cells := edge_cells(u.cell, GameData.TEETH_COUNT)
	for c in cells:
		summon("goblin_cutthroat", u.team, c)
	_say(Loc.t("%s whistles, and %d cutthroats come up out of the tunnels at the edge of the field.") % [_name(u), cells.size()])


## Counts the dead: an overseer on the field, and fewer than half of the goblins that came or were called fallen.
func counting(u: BattleUnit) -> bool:
	if not _is_goblin(u) or not battle.units.any(func(o): return o != u and o.team == u.team and o.is_alive() and not o.is_fleeing() and o.data.knows("counts_the_dead")):
		return false
	var dead := fallen.filter(func(f): return is_instance_valid(f["unit"]) and f["unit"].team == u.team and _is_goblin(f["unit"])).size()
	return dead * 2 < dead + goblins_within(u, 99).size()


## Royal coward: once a battle, wounded below half its Health, it trades places with the goblin within 3 tiles that has the fewest
## enemies near it, if that is a better place than its own.
func royal_flight(u: BattleUnit) -> void:
	if u.coward_used or not u.is_alive() or u.data.hp * 2 >= u.data.max_hp or not u.data.knows("royal_coward"):
		return
	var pressed := func(c: Vector2i) -> int: return battle.enemies_of(u).filter(func(e): return e.is_alive() and not e.is_fleeing() and BattleGrid.manhattan(e.cell, c) <= 1).size()
	var near := goblins_within(u, GameData.COWARD_RANGE).filter(func(o): return o != u and not _leads(o) and battle.can_trade(u, o) and pressed.call(o.cell) < pressed.call(u.cell))
	if near.is_empty():
		return
	near.sort_custom(func(a, b): return pressed.call(a.cell) < pressed.call(b.cell))
	u.coward_used = true
	_float(u, Loc.t("Royal coward!"), Color(0.85, 0.9, 1.0))
	_say(Loc.t("%s shoves %s into its place and scuttles off.") % [_name(u), _name(near[0])])
	await battle._swap(u, near[0])


# ------------------------------------------------------------------ what the player reads

## What a tile's web, acid or stirring bones do, for its tooltip, to the side "team".
func tile_lines(cell: Vector2i, team: int) -> Array:
	var lines: Array = []
	var g: Dictionary = battle.grid.ground.get(cell, {})
	if not g.is_empty():
		if int(g["team"]) == team:
			lines.append(Loc.t("Your own side laid this: it does nothing to them."))
		elif g["kind"] == "web":
			lines.append(Loc.t("Web on the ground: a step onto it costs a second tile's AP, and whoever ends their turn on it is netted (no moving on their next turn, %d%% easier to hit). Flyers pass over it.") % GameData.NETTED_HIT)
		elif g["kind"] == "fire":
			lines.append(Loc.t("The ground burns: whoever ends their turn on it, of either side, loses %d to %d Health (never the last), whatever their armor. Out after round %d.") % [GameData.FIRE_AFTER.x, GameData.FIRE_AFTER.y, int(g["until"])])
		elif g["kind"] == "barbs":  # step 41i
			lines.append(Loc.t("Bronze feathers stand in the ground: a step onto it costs a second tile's AP, and whoever ends their turn on it loses %d to %d Health (never the last). Flyers pass over it. Trodden flat after round %d.") % [GameData.BARB_DAMAGE.x, GameData.BARB_DAMAGE.y, int(g["until"])])
		elif g["kind"] == "flood":  # step 41j
			lines.append(Loc.t("Flooded: a step onto it costs a second tile's AP, and it counts as water: whoever stands in it or beside it can be dragged under. Flyers pass over it. Drained after round %d.") % int(g["until"]))
		elif g["kind"] == "filth":
			lines.append(Loc.t("Fouled ground: whoever ends their turn on it is poisoned for %d turns. Not the undead. Washed out after round %d.") % [GameData.FILTH_TURNS, int(g["until"])])
		else:
			lines.append(Loc.t("Acid on the ground: whoever ends their turn on it loses %d to %d Health (never the last), and their body armor drops a condition. Gone after round %d.") % [GameData.ACID_DAMAGE.x, GameData.ACID_DAMAGE.y, int(g["until"])])
	if battle.grid.mud.has(cell):  # step 41d
		lines.append(Loc.t("Mud: a step onto it costs a second tile's AP, to either side. Flyers pass over it."))
	if battle.grid.smoke.has(cell):  # step 42c
		lines.append(Loc.t("Smoke: nobody sees or shoots into it, out of it or through it, but from the next tile, and whoever stands in it strikes nobody who walks away. Gone after round %d.") % int(battle.grid.smoke[cell]))
	if battle.grid.banners.has(cell):  # step 38g
		lines.append(Loc.t("A banner of bones: the orcs within %d tiles have +%d Resolve and never run while it stands. Someone next to it can tear it down for %d AP.") % [GameData.BANNER_RANGE, GameData.BANNER_RESOLVE, int(GameData.ACTIONS["tear_it_down"]["ap"])])
	for b in bones:
		if b["cell"] == cell and b["unit"].team != team:
			lines.append(Loc.t("The bones of %s: next round they stand up again with a third of their Health, once. Someone standing on them can scatter them for %d AP; a blunt weapon's killing blow leaves none.") % [b["unit"].data.display_name, int(GameData.ACTIONS["scatter_bones"]["ap"])])
	return lines
