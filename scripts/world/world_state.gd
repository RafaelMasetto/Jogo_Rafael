class_name WorldState
extends RefCounted
## World map data: terrain, towns, roads and enemy warbands.
## Kept in the Game autoload, so it survives going to battle and back.
## (The map is drawn in world_map.gd; here there are only the data and the rules.)

enum Terrain { GRASS, FOREST, HILLS, MOUNTAIN, WATER }

const W := 56
const H := 36
const TILE := 32
const TOWN_COUNT := 5
const PARTY_TARGET := 7

## How much each terrain slows travel down (1.0 = open field).
const TRAVEL_COST := {Terrain.GRASS: 1.0, Terrain.FOREST: 1.7, Terrain.HILLS: 2.0}
const ROAD_COST := 0.6

var terrain := PackedByteArray()
var road := {}              # Vector2i -> true
var road_lines: Array = []  # PackedVector2Array per road (for drawing)
var towns: Array = []       # Town
var parties: Array = []     # EnemyParty
var player_pos := Vector2.ZERO
var player_path: Array = [] # points (Vector2) still to travel
var astar := AStarGrid2D.new()
var next_party_id := 1
var next_spawn_day := 4.0


func generate(rng: RandomNumberGenerator) -> void:
	for attempt in 30:
		_generate_terrain(rng)
		road.clear()
		_build_astar()
		if _place_towns(rng):
			break
	_build_roads()
	_build_astar()
	assign_town_races()
	player_pos = cell_center(towns[0].cell)
	player_path = []
	parties.clear()
	for tier in [0, 0, 0, 1, 1, 1, 2]:
		spawn_party(rng, tier)


# ------------------------------------------------------------------ queries

func terrain_at(c: Vector2i) -> int:
	if c.x < 0 or c.y < 0 or c.x >= W or c.y >= H:
		return Terrain.MOUNTAIN
	return terrain[c.y * W + c.x]


func is_walkable(c: Vector2i) -> bool:
	var t := terrain_at(c)
	return t != Terrain.WATER and t != Terrain.MOUNTAIN


func travel_cost(c: Vector2i) -> float:
	if road.has(c):
		return ROAD_COST
	return TRAVEL_COST.get(terrain_at(c), 1.0)


func terrain_description(c: Vector2i) -> String:
	if road.has(c):
		return "Road (fast travel)"
	match terrain_at(c):
		Terrain.FOREST:
			return "Forest (slow travel)"
		Terrain.HILLS:
			return "Hills (very slow travel)"
		Terrain.MOUNTAIN:
			return "Mountains (impassable)"
		Terrain.WATER:
			return "Lake (impassable)"
	return "Open field"


## Kind of battlefield, by the terrain where the fight happens.
func battle_terrain(pos: Vector2) -> String:
	var c := world_to_cell(pos)
	if road.has(c):
		return "field"
	match terrain_at(c):
		Terrain.FOREST:
			return "forest"
		Terrain.HILLS:
			return "hills"
	return "field"


func world_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.y / TILE))


func cell_center(c: Vector2i) -> Vector2:
	return Vector2(c.x * TILE + TILE / 2.0, c.y * TILE + TILE / 2.0)


func party_by_id(id: int) -> EnemyParty:
	for p in parties:
		if p.id == id:
			return p
	return null


func remove_party(id: int) -> void:
	var p := party_by_id(id)
	if p != null:
		parties.erase(p)


# ------------------------------------------------------------------ travel

## Path (list of points) from "from" to the center of tile "to_cell".
func find_path(from: Vector2, to_cell: Vector2i) -> Array:
	var from_cell := world_to_cell(from)
	if not is_walkable(to_cell) or not is_walkable(from_cell):
		return []
	var points := astar.get_point_path(from_cell, to_cell)
	var path: Array = []
	for p in points:
		path.append(p)
	if path.size() > 1:
		path.remove_at(0)  # the center of the tile we are already on
	return path


## Walks along "path" spending "tiles" tiles of movement.
## Rough terrain costs more. Removes the points reached from the path.
func travel(pos: Vector2, path: Array, tiles: float) -> Vector2:
	var budget := tiles * TILE
	while budget > 0.001 and not path.is_empty():
		var target: Vector2 = path[0]
		var cost := travel_cost(world_to_cell(pos))
		var reach := budget / cost
		var d := pos.distance_to(target)
		if d <= reach:
			pos = target
			path.pop_front()
			budget -= d * cost
		else:
			pos = pos.move_toward(target, reach)
			budget = 0.0
	return pos


# ------------------------------------------------------------------ warbands

func spawn_party(rng: RandomNumberGenerator, tier: int) -> EnemyParty:
	for tries in 400:
		var c := Vector2i(rng.randi_range(1, W - 2), rng.randi_range(1, H - 2))
		if not is_walkable(c):
			continue
		# Stronger warbands spawn farther from the company.
		if Vector2(c).distance_to(player_pos / TILE) < 10.0 + tier * 6.0:
			continue
		var near_town := false
		for t in towns:
			if Vector2(c).distance_to(Vector2(t.cell)) < 7.0:
				near_town = true
				break
		if near_town or astar.get_id_path(towns[0].cell, c).is_empty():
			continue
		var p := EnemyParty.create(next_party_id, tier, rng)
		next_party_id += 1
		p.home = c
		p.pos = cell_center(c)
		parties.append(p)
		return p
	return null


## Every so often new warbands show up (stronger as the days go by).
func update_spawns(time_days: float, rng: RandomNumberGenerator) -> void:
	if time_days < next_spawn_day:
		return
	next_spawn_day = time_days + 2.5
	if parties.size() >= PARTY_TARGET:
		return
	var tier := rng.randi_range(0, 1) if time_days < 10.0 else rng.randi_range(1, 2)
	spawn_party(rng, tier)


# ------------------------------------------------------------------ save and load

func to_dict() -> Dictionary:
	var road_cells: Array = []
	for c in road.keys():
		road_cells.append(SaveSystem.cell_to_array(c))
	var lines: Array = []
	for line in road_lines:
		lines.append(SaveSystem.points_to_array(line))
	var town_list: Array = []
	for t in towns:
		town_list.append(t.to_dict())
	var party_list: Array = []
	for p in parties:
		party_list.append(p.to_dict())
	return {
		"terrain": Marshalls.raw_to_base64(terrain),  # W*H bytes, one per tile
		"road": road_cells,
		"road_lines": lines,
		"towns": town_list,
		"parties": party_list,
		"player_pos": SaveSystem.vec_to_array(player_pos),
		"player_path": SaveSystem.points_to_array(player_path),
		"next_party_id": next_party_id,
		"next_spawn_day": next_spawn_day,
	}


## Rebuilds the saved world. Returns null if the data is broken.
static func from_dict(d: Dictionary) -> WorldState:
	var w := WorldState.new()
	var raw := Marshalls.base64_to_raw(str(d.get("terrain", "")))
	if raw.size() != W * H:
		return null
	w.terrain = raw
	for c in d.get("road", []):
		w.road[SaveSystem.array_to_cell(c)] = true
	for line in d.get("road_lines", []):
		w.road_lines.append(PackedVector2Array(SaveSystem.array_to_points(line)))
	for td in d.get("towns", []):
		if td is Dictionary:
			w.towns.append(Town.from_dict(td))
	if w.towns.is_empty():
		return null
	for pd in d.get("parties", []):
		if pd is Dictionary:
			var party := EnemyParty.from_dict(pd)
			if party != null:
				w.parties.append(party)
	w.player_pos = SaveSystem.array_to_vec(d.get("player_pos"))
	w.player_path = SaveSystem.array_to_points(d.get("player_path"))
	w.next_party_id = int(d.get("next_party_id", 1))
	w.next_spawn_day = float(d.get("next_spawn_day", 4.0))
	w._build_astar()  # the pathfinding map is not saved: it is rebuilt from the terrain
	if w.towns.any(func(t): return t.favored_race == ""):
		w.assign_town_races()  # saves from version 4 or earlier: picks the people by the terrain
	return w


# ------------------------------------------------------------------ generation

func _generate_terrain(rng: RandomNumberGenerator) -> void:
	var elevation := FastNoiseLite.new()
	elevation.seed = rng.randi()
	elevation.frequency = 0.055
	elevation.fractal_octaves = 4
	var moisture := FastNoiseLite.new()
	moisture.seed = rng.randi()
	moisture.frequency = 0.08

	var elev := PackedFloat32Array()
	var moist := PackedFloat32Array()
	elev.resize(W * H)
	moist.resize(W * H)
	for y in H:
		for x in W:
			elev[y * W + x] = elevation.get_noise_2d(x, y)
			moist[y * W + x] = moisture.get_noise_2d(x, y)

	# Thresholds by percentage: this way every map has similar proportions.
	var water_level := _quantile(elev, 0.10)
	var hill_level := _quantile(elev, 0.80)
	var mountain_level := _quantile(elev, 0.91)
	var forest_level := _quantile(moist, 0.68)

	terrain.resize(W * H)
	for i in W * H:
		var t := Terrain.GRASS
		if elev[i] <= water_level:
			t = Terrain.WATER
		elif elev[i] >= mountain_level:
			t = Terrain.MOUNTAIN
		elif elev[i] >= hill_level:
			t = Terrain.HILLS
		elif moist[i] >= forest_level:
			t = Terrain.FOREST
		terrain[i] = t


static func _quantile(values: PackedFloat32Array, q: float) -> float:
	var sorted := values.duplicate()
	sorted.sort()
	return sorted[clampi(int(q * (sorted.size() - 1)), 0, sorted.size() - 1)]


func _build_astar() -> void:
	astar.region = Rect2i(0, 0, W, H)
	astar.cell_size = Vector2(TILE, TILE)
	astar.offset = Vector2(TILE / 2.0, TILE / 2.0)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.update()
	for y in H:
		for x in W:
			var c := Vector2i(x, y)
			if is_walkable(c):
				astar.set_point_weight_scale(c, travel_cost(c))
			else:
				astar.set_point_solid(c, true)


func _place_towns(rng: RandomNumberGenerator) -> bool:
	towns.clear()
	var names: Array = GameData.TOWN_NAMES.duplicate()
	for i in range(names.size() - 1, 0, -1):  # shuffles with the campaign's rng
		var j := rng.randi_range(0, i)
		var tmp = names[i]
		names[i] = names[j]
		names[j] = tmp
	var tries := 0
	while towns.size() < TOWN_COUNT and tries < 3000:
		tries += 1
		var c := Vector2i(rng.randi_range(3, W - 4), rng.randi_range(3, H - 4))
		if terrain_at(c) != Terrain.GRASS:
			continue
		var too_close := false
		for t in towns:
			if Vector2(c).distance_to(Vector2(t.cell)) < 11.0:
				too_close = true
				break
		if too_close:
			continue
		if not towns.is_empty() and astar.get_id_path(towns[0].cell, c).is_empty():
			continue
		var town := Town.new()
		town.display_name = names[towns.size()]
		town.cell = c
		towns.append(town)
	return towns.size() == TOWN_COUNT


## Radius (in tiles) around the town that counts when deciding its people.
const PEOPLE_RADIUS := 5
## How much each nearby terrain draws each race (mountain: dwarves; forest: elves;
## hills: winged; open field: centaurs).
const RACE_TERRAIN := {
	"dwarf": {Terrain.MOUNTAIN: 1.0, Terrain.HILLS: 0.4},
	"elf": {Terrain.FOREST: 1.0},
	"winged": {Terrain.HILLS: 1.0, Terrain.MOUNTAIN: 0.4},
	"centaur": {Terrain.GRASS: 0.35},
}


## Picks each town's people (besides humans) by the surrounding terrain.
## Every race gets at least one town; the leftover towns get the race that fits them best.
## Nothing is random: the same map always gives the same result (good for old saves).
func assign_town_races() -> void:
	var scores := {}  # Town -> {race: points}
	for t in towns:
		var town: Town = t
		var s := {}
		for race_id in RACE_TERRAIN:
			s[race_id] = 0.0
		for dy in range(-PEOPLE_RADIUS, PEOPLE_RADIUS + 1):
			for dx in range(-PEOPLE_RADIUS, PEOPLE_RADIUS + 1):
				if dx * dx + dy * dy > PEOPLE_RADIUS * PEOPLE_RADIUS:
					continue
				var kind := terrain_at(town.cell + Vector2i(dx, dy))
				for race_id in RACE_TERRAIN:
					s[race_id] = float(s[race_id]) + float(RACE_TERRAIN[race_id].get(kind, 0.0))
		scores[town] = s
	var free_towns: Array = towns.duplicate()
	var free_races: Array = RACE_TERRAIN.keys()
	# First, each race gets the town that fits it best (the best pair each time).
	while not free_towns.is_empty() and not free_races.is_empty():
		var best_town: Town = null
		var best_race := ""
		var best_score := -1.0
		for t in free_towns:
			for race_id in free_races:
				var score: float = scores[t][race_id]
				if score > best_score:
					best_score = score
					best_town = t
					best_race = race_id
		best_town.favored_race = best_race
		free_towns.erase(best_town)
		free_races.erase(best_race)
	# The leftover towns get the race that best fits their terrain.
	for t in free_towns:
		var rest_town: Town = t
		var pick := ""
		var pick_score := -1.0
		for race_id in RACE_TERRAIN:
			var value: float = scores[rest_town][race_id]
			if value > pick_score:
				pick_score = value
				pick = race_id
		rest_town.favored_race = pick


## Links each town to the nearest already connected town, along the cheapest path.
func _build_roads() -> void:
	road.clear()
	road_lines.clear()
	var connected: Array = [towns[0]]
	for i in range(1, towns.size()):
		var town: Town = towns[i]
		var best: Town = connected[0]
		for other in connected:
			var o: Town = other
			if Vector2(o.cell).distance_to(Vector2(town.cell)) < Vector2(best.cell).distance_to(Vector2(town.cell)):
				best = o
		var line := PackedVector2Array()
		for c in astar.get_id_path(best.cell, town.cell):
			road[c] = true
			line.append(cell_center(c))
		road_lines.append(line)
		connected.append(town)
