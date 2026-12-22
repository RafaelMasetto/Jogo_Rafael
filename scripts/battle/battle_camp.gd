class_name BattleCamp
extends RefCounted
## Step 36d: a battle at a camp by night: its fire, which lights LIGHT tiles round it for both sides, and a side caught asleep round it
## (the company's by a band, or a lair's garrison by the company): the watch on its feet at the edge of the light, the others lying by the
## fire. They wake at the first blow and act from the second round, or at once when somebody beside them shakes them awake. Whoever
## slept fights with body armor of the medium or heavy kinds half buckled.

const LIGHT := 3
## How far from the fire the sleepers lie, and the watch stands; how near the attackers are to the nearest of them.
const SLEEP_FAR := 3
const WATCH_AT := 4
const NEAR := 4
## The company, which picks its moment, creeps nearer to a garrison asleep: one step and a blow.
const CREEP := 3

var battle: Battle
var fire := Battle.NO_CELL


func _init(owner_battle: Battle) -> void:
	battle = owner_battle


## The fire on the free tile nearest to "at".
func light_fire(at: Vector2i) -> void:
	var best := INF
	for x in battle.grid.width:
		for y in battle.grid.height:
			var c := Vector2i(x, y)
			var d := Vector2(c - at).length()
			if d < best and battle.grid.is_walkable(c) and battle.unit_at(c) == null:
				best = d
				fire = c
	battle.grid.fire = fire


## The fire among a side standing in its usual lines.
func light_among(team: int) -> void:
	var sum := Vector2.ZERO
	var ours := battle.units.filter(func(u): return u.team == team)
	for u in ours:
		sum += Vector2(u.cell)
	light_fire(Vector2i((sum / maxf(1.0, ours.size())).round()))


## A side asleep round a fire in the middle of the board, "watch" of them on their feet at the edge of its light. "groups": [[combatants,
## allies], ...].
func lay_down(groups: Array, team: int, watch: Array) -> void:
	light_fire(Vector2i(Battle.MAP_W / 2, Battle.MAP_H / 2))
	var near: Array = []
	var edge: Array = []
	for x in battle.grid.width:
		for y in battle.grid.height:
			var c := Vector2i(x, y)
			if not battle.grid.is_walkable(c):
				continue
			var d := BattleGrid.manhattan(c, fire)
			(near if d <= SLEEP_FAR else edge).append([absf(d - (WATCH_AT if d > SLEEP_FAR else 2)) + battle.rng.randf() * 0.95, c])
	near.sort_custom(func(a, b): return a[0] < b[0])
	edge.sort_custom(func(a, b): return a[0] < b[0])
	for g in groups:
		for c in g[0]:
			var up: bool = watch.has(c) or c.is_object()
			var from: Array = edge if (watch.has(c) and not edge.is_empty()) or near.is_empty() else near
			if from.is_empty():
				continue
			var u := battle.put(c, team, from.pop_front()[1], g[1])
			if not up:
				u.set_asleep(true)
				u.unbuckle()


## The side that comes in the night: on one side of the camp (the company from the left, as always), the melee nearest, NEAR tiles at least
## from everybody there (CREEP for the company).
func come_upon(groups: Array, team: int) -> void:
	var there := battle.units.map(func(u): return u.cell)
	var near := CREEP if team == GameData.TEAM_PLAYER else NEAR
	var spots: Array = []
	for x in battle.grid.width:
		for y in battle.grid.height:
			var c := Vector2i(x, y)
			if not battle.grid.is_walkable(c) or battle.unit_at(c) != null or (c.x >= fire.x if team == GameData.TEAM_PLAYER else c.x <= fire.x):
				continue
			var d: int = there.map(func(o): return BattleGrid.manhattan(o, c)).min()
			if d >= near:
				spots.append([d, c])
	for g in groups:
		for c in g[0]:
			var want := near + 1 if int(c.weapon()["max_range"]) > 1 or c.is_object() else near
			var best := -1
			var best_key := INF
			for i in spots.size():
				var key: float = absf(spots[i][0] - want) * 2.0 + absf(spots[i][1].y - fire.y) * 0.4 + battle.rng.randf()
				if key < best_key:
					best_key = key
					best = i
			if best >= 0:
				battle.put(c, team, spots[best][1], g[1])
				spots.remove_at(best)


## Those still lying down or getting up: not in the fight until the second round.
func down() -> Array:
	return battle.units.filter(func(u): return u.is_alive() and (u.asleep or u.groggy))


## The first blow of the night: everybody wakes (getting up takes them the rest of the round).
func noise() -> void:
	var sleeping := battle.units.filter(func(u): return u.asleep)
	if sleeping.is_empty():
		return
	for u in sleeping:
		u.set_asleep(false)
		u.groggy = true
	battle.refresh_fog()
	if battle.hud != null:
		battle.hud.log_message("[color=#e0b060]%s[/color]" % battle.tr("The camp wakes: they scramble for their weapons."))


## The second round: everybody on their feet.
func all_up() -> void:
	noise()
	for u in battle.units:
		u.groggy = false


## Shaken awake: it acts next.
func shake(u: BattleUnit) -> void:
	u.set_asleep(false)
	u.groggy = false
	battle.turn_queue.push_front(u)
	battle.refresh_fog()
