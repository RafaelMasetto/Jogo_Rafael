class_name BattleAmbush
extends RefCounted
## Step 36c: a battle that begins with the company caught on the march (docs/hiding_and_surprise.md): a column two wide in the
## middle of the board, the enemy lying low beside cover on both sides of it, NEAR to FAR tiles off, and whoever of the company
## fails an Initiative test caught off guard: last to act in the first round.

const NEAR := 4
const FAR := 7
## The chance to be ready: the Initiative less this, between 10 and 90%.
const READY_LESS := 50
## How far off each kind would lie, when there is cover there.
const SHOOTER_AT := 5
const CHIEF_AT := 6

var battle: Battle
var rows := Vector2i(7, 8)


func _init(owner_battle: Battle) -> void:
	battle = owner_battle


## The column: two rows in the middle (on the road, where there is one near it), filled from the middle out: a wagon, whoever must live
## and the shooters inside, the rest at its two ends. "groups": [[combatants, allies], ...].
func march(groups: Array) -> void:
	var mid := Battle.MAP_W / 2
	for y in range(6, 9):
		if str(battle.grid.terrain.get(Vector2i(mid, y), "")) == "road":
			rows = Vector2i(y, y + 1)
	var all: Array = []
	for g in groups:
		for c in g[0]:
			all.append([c, g[1], 0 if c.is_object() else 1 if c.weapon()["ranged"] else 2])
	var order := range(all.size())
	order.sort_custom(func(a, b): return all[a][2] < all[b][2] or (all[a][2] == all[b][2] and a < b))
	var slots: Array = []
	for i in Battle.MAP_W:
		var x := mid + (ceili(i / 2.0) if i % 2 == 1 else -i / 2)
		for y in [rows.x, rows.y]:
			var c := Vector2i(x, y)
			if battle.grid.is_walkable(c):
				slots.append(c)
	for i in order:
		if not slots.is_empty():
			battle.put(all[i][0], GameData.TEAM_PLAYER, slots.pop_front(), all[i][1])


## The enemy: the shooters first, the chief last and farthest, a side each in turn; each beside cover, out of its own near sight, lying
## low. With no such tile left, wherever it can stand at that distance.
func hide(enemies: Array) -> void:
	var column := battle.units.filter(func(u): return u.team == GameData.TEAM_PLAYER).map(func(u): return u.cell)
	var spots: Array = [[], []]
	for x in Battle.MAP_W:
		for y in Battle.MAP_H:
			var c := Vector2i(x, y)
			if not battle.grid.is_walkable(c) or battle.unit_at(c) != null or (y >= rows.x and y <= rows.y):
				continue
			var d: int = column.map(func(o): return BattleGrid.manhattan(o, c)).min()
			if d >= NEAR and d <= FAR + 2:
				spots[0 if y < rows.x else 1].append([c, d])
	var order := range(enemies.size())
	order.sort_custom(func(a, b):
		var ra := _rank(enemies[a])
		var rb := _rank(enemies[b])
		return ra < rb or (ra == rb and a < b))
	var placed := [0, 0]
	for i in order:
		var c: Combatant = enemies[i]
		var u := battle.put(c, GameData.TEAM_ENEMY, Battle.NO_CELL)
		var side := 0 if placed[0] < placed[1] or (placed[0] == placed[1] and battle.rng.randf() < 0.5) else 1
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
		u.face_towards(battle.grid.cell_to_world(Vector2i(Battle.MAP_W / 2, rows.x)))
		spots[side].remove_at(best)
		placed[side] += 1
		u.low = battle.fog and battle.grid.cover_beside(u.cell) and not GameData.kin_of(c.kit_id) == "undead"
		if not c.weapon()["ranged"]:
			u.low_rounds = BattleAI.LIE_LOW_ROUNDS - 1  # one turn to let them come, then out
	for u in battle.units:
		if u.team == GameData.TEAM_PLAYER:
			battle.last_seen[u] = u.cell  # they watched the company come


## 0 a shooter, 1 a fighter, 2 the chief.
static func _rank(c: Combatant) -> int:
	return 2 if GameData.KITS.get(c.kit_id, {}).get("leader", false) else 0 if c.weapon()["ranged"] else 1


## The chance that "u" is ready when it breaks, in %.
static func ready_chance(u: BattleUnit) -> int:
	return clampi(u.data.current_initiative() - READY_LESS, 10, 90)


## Who of the company is caught off guard: last to act in the first round (Battle._start_round). Returns their units.
func catch_off_guard() -> Array:
	var caught: Array = []
	for u in battle.units:
		if u.team == GameData.TEAM_PLAYER and not u.data.is_object() and battle.rng.randi_range(1, 100) > ready_chance(u):
			u.off_guard = true
			caught.append(u)
	return caught
