class_name BattleAmbush
extends RefCounted
## Step 36c: a battle that begins with the company caught on the march (docs/hiding_and_surprise.md): a column two wide in the
## middle of the board, the enemy lying low beside cover on both sides of it, NEAR to FAR tiles off, and whoever of the company
## fails an Initiative test caught off guard: last to act in the first round. Step 36e: or the other way round, a band in the column and
## the company hidden, each of its fighters placed by the player first (Battle.State.PLACING).

const NEAR := 3  # step 36f: one step and a blow away for the light (4 at first: only the shooters struck in the first round)
const FAR := 7
## The chance to be ready: the Initiative less this, between 10 and 90%.
const READY_LESS := 80  # step 36f: 50 at first, half of them ready, and an ambush hardly cost anything
## How far off each kind would lie, when there is cover there.
const SHOOTER_AT := 5
const CHIEF_AT := 6

var battle: Battle
var rows := Vector2i(7, 8)
## Whose ambush it is: the enemy's, or the company's (step 36e).
var hiders := GameData.TEAM_ENEMY


func _init(owner_battle: Battle, team := GameData.TEAM_ENEMY) -> void:
	battle = owner_battle
	hiders = team


func marchers() -> int:
	return GameData.TEAM_PLAYER if hiders == GameData.TEAM_ENEMY else GameData.TEAM_ENEMY


## The column: two rows in the middle (on the road, where there is one near it), filled from the middle out: a wagon, whoever must live
## and the shooters inside, the rest at its two ends. "groups": [[combatants, allies], ...].
func march(groups: Array) -> void:
	var mid := battle.map_size.x / 2
	var half := battle.map_size.y / 2  # step 44b: the middle of this battle's board
	rows = Vector2i(half - 1, half)
	for y in range(half - 2, half + 1):
		if str(battle.grid.terrain.get(Vector2i(mid, y), "")) == "road":
			rows = Vector2i(y, y + 1)
	var all: Array = []
	for g in groups:
		for c in g[0]:
			all.append([c, g[1], 0 if c.is_object() else 1 if c.weapon()["ranged"] else 2])
	var order := range(all.size())
	order.sort_custom(func(a, b): return all[a][2] < all[b][2] or (all[a][2] == all[b][2] and a < b))
	var slots: Array = []
	for i in battle.map_size.x:
		var x := mid + (ceili(i / 2.0) if i % 2 == 1 else -i / 2)
		for y in [rows.x, rows.y]:
			var c := Vector2i(x, y)
			if battle.grid.is_walkable(c):
				slots.append(c)
	for i in order:
		if not slots.is_empty():
			battle.put(all[i][0], marchers(), slots.pop_front(), all[i][1])


## Those who hide: the shooters first, the chief last and farthest, a side each in turn; each beside cover, out of its own near sight, lying
## low. With no such tile left, wherever it can stand at that distance.
func hide(enemies: Array, allies := false) -> void:
	var column := battle.units.filter(func(u): return u.team == marchers()).map(func(u): return u.cell)
	var spots: Array = [[], []]
	var out: Array = []  # step 44b: farther off, for a host too large to lie so near
	for x in battle.map_size.x:
		for y in battle.map_size.y:
			var c := Vector2i(x, y)
			if not battle.grid.is_walkable(c) or battle.unit_at(c) != null or (y >= rows.x and y <= rows.y):
				continue
			var d: int = column.map(func(o): return BattleGrid.manhattan(o, c)).min()
			if d >= NEAR and d <= FAR + 2:
				spots[0 if y < rows.x else 1].append([c, d])
			elif d > FAR + 2:
				out.append([c, d])
	out.sort_custom(func(a, b): return [a[1], a[0].x, a[0].y] < [b[1], b[0].x, b[0].y])
	while mini(spots[0].size(), spots[1].size()) < ceili(enemies.size() / 2.0) + 1 and not out.is_empty():
		var far: Array = out.pop_front()
		spots[0 if far[0].y < rows.x else 1].append(far)
	var order := range(enemies.size())
	order.sort_custom(func(a, b):
		var ra := _rank(enemies[a])
		var rb := _rank(enemies[b])
		return ra < rb or (ra == rb and a < b))
	var placed := [0, 0]
	for i in order:
		var c: Combatant = enemies[i]
		var u := battle.put(c, hiders, Battle.NO_CELL, allies)
		# Step 36f: the company starts on one side, together (its player may spread it): split in two, the column beats it by halves.
		var side := 0 if hiders == GameData.TEAM_PLAYER or placed[0] < placed[1] or (placed[0] == placed[1] and battle.rng.randf() < 0.5) else 1
		if spots[side].is_empty():
			side = 1 - side
		var want := CHIEF_AT if _rank(c) == 2 else SHOOTER_AT if _rank(c) == 0 else NEAR
		var best := -1
		var best_key := INF
		for s in spots[side].size():
			var cell: Vector2i = spots[side][s][0]
			var d: int = spots[side][s][1]
			var key := absf(d - want) + battle.rng.randf() * 0.9 + (0.0 if battle.grid.cover_beside(cell) else 20.0) \
				+ (0.0 if d > battle.hide_distance(u, cell) else 40.0) + (8.0 if d > FAR else 0.0)
			if key < best_key:
				best_key = key
				best = s
		if best < 0:
			battle.units.erase(u)
			battle.drop_unit(u)
			continue
		u.cell = spots[side][best][0]
		u.position = battle.grid.cell_to_world(u.cell)
		u.face_towards(battle.grid.cell_to_world(Vector2i(battle.map_size.x / 2, rows.x)))
		spots[side].remove_at(best)
		placed[side] += 1
		u.low = battle.fog and battle.grid.cover_beside(u.cell) and not GameData.kin_of(c.kit_id) == "undead"
		if not c.weapon()["ranged"]:
			u.low_rounds = BattleAI.LIE_LOW_ROUNDS  # (step 36f: out at once, not a turn later)
	for u in battle.units:
		if u.team == marchers():
			battle.last_seen[u] = u.cell  # they watched them come


## Step 36e: how far a tile is from the nearest of the column.
func distance(c: Vector2i) -> int:
	var d := 999
	for o in battle.units:
		if o.team == marchers():
			d = mini(d, BattleGrid.manhattan(o.cell, c))
	return d


## Step 36e: why "u" cannot lie in wait at "c" ("" = they can): beside cover, NEAR to FAR tiles from the column, on either side of it, out of
## its near sight, and nobody else there.
func place_block_reason(u: BattleUnit, c: Vector2i) -> String:
	if not battle.grid.is_walkable(c):
		return battle.tr("Nobody can stand here.")
	var other := battle.unit_at(c)
	if other != null and other != u:
		return battle.tr("Somebody is there already.")
	var d := distance(c)
	if d < NEAR or d > FAR or (c.y >= rows.x and c.y <= rows.y):
		return battle.tr("Only %d to %d tiles from the band, on either side of it.") % [NEAR, FAR]
	if not battle.grid.cover_beside(c):
		return battle.tr("Nothing to hide behind: only beside a tree, a rock, a hut or crates.")
	if d <= battle.hide_distance(u, c):
		return battle.tr("Too near for %s: they would be seen from %d tile(s) away.") % [u.data.display_name, battle.hide_distance(u, c)]
	return ""


## Step 36e: every tile where "u" may lie in wait.
func places_for(u: BattleUnit) -> Array:
	var cells: Array = []
	for x in battle.map_size.x:
		for y in battle.map_size.y:
			if place_block_reason(u, Vector2i(x, y)) == "":
				cells.append(Vector2i(x, y))
	return cells


func place(u: BattleUnit, c: Vector2i) -> bool:
	if place_block_reason(u, c) != "":
		return false
	u.low = false
	u.cell = c
	u.position = battle.grid.cell_to_world(c)
	u.face_towards(battle.grid.cell_to_world(Vector2i(battle.map_size.x / 2, rows.x)))
	u.low = battle.fog
	battle.refresh_fog()
	return true


## 0 a shooter, 1 a fighter, 2 the chief.
static func _rank(c: Combatant) -> int:
	return 2 if GameData.KITS.get(c.kit_id, {}).get("leader", false) else 0 if c.weapon()["ranged"] else 1


## The chance that "u" is ready when it breaks, in %.
static func ready_chance(u: BattleUnit) -> int:
	return clampi(u.data.current_initiative() - READY_LESS, 10, 90)


## Who of the column is caught off guard: last to act in the first round (Battle._start_round). Returns their units.
func catch_off_guard() -> Array:
	var caught: Array = []
	for u in battle.units:
		if u.team == marchers() and not u.data.is_object() and battle.rng.randi_range(1, 100) > ready_chance(u):
			u.off_guard = true
			caught.append(u)
	return caught
