class_name WorldState
extends RefCounted
## Dados do mapa-mundo: terreno, cidades, estradas e bandos inimigos.
## Fica guardado no autoload Game, então sobrevive às idas e vindas da batalha.
## (O desenho do mapa fica em world_map.gd; aqui são só os dados e as regras.)

enum Terrain { GRASS, FOREST, HILLS, MOUNTAIN, WATER }

const W := 56
const H := 36
const TILE := 32
const TOWN_COUNT := 5
const PARTY_TARGET := 7

## Quanto cada terreno atrasa a viagem (1.0 = campo aberto).
const TRAVEL_COST := {Terrain.GRASS: 1.0, Terrain.FOREST: 1.7, Terrain.HILLS: 2.0}
const ROAD_COST := 0.6

var terrain := PackedByteArray()
var road := {}              # Vector2i -> true
var road_lines: Array = []  # PackedVector2Array por estrada (para desenhar)
var towns: Array = []       # Town
var parties: Array = []     # EnemyParty
var player_pos := Vector2.ZERO
var player_path: Array = [] # pontos (Vector2) que faltam percorrer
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


# ------------------------------------------------------------------ consultas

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
		return "Estrada (viagem rápida)"
	match terrain_at(c):
		Terrain.FOREST:
			return "Floresta (viagem lenta)"
		Terrain.HILLS:
			return "Colinas (viagem muito lenta)"
		Terrain.MOUNTAIN:
			return "Montanhas (intransitável)"
		Terrain.WATER:
			return "Lago (intransitável)"
	return "Campo aberto"


## Tipo de campo de batalha conforme o terreno onde o combate acontece.
func battle_terrain(pos: Vector2) -> String:
	var c := world_to_cell(pos)
	if road.has(c):
		return "campo"
	match terrain_at(c):
		Terrain.FOREST:
			return "floresta"
		Terrain.HILLS:
			return "colinas"
	return "campo"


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


# ------------------------------------------------------------------ viagem

## Caminho (lista de pontos) de "from" até o centro da casa "to_cell".
func find_path(from: Vector2, to_cell: Vector2i) -> Array:
	var from_cell := world_to_cell(from)
	if not is_walkable(to_cell) or not is_walkable(from_cell):
		return []
	var points := astar.get_point_path(from_cell, to_cell)
	var path: Array = []
	for p in points:
		path.append(p)
	if path.size() > 1:
		path.remove_at(0)  # o centro da casa onde já estamos
	return path


## Anda ao longo de "path" gastando "tiles" casas de movimento.
## Terrenos difíceis consomem mais. Remove do caminho os pontos alcançados.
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


# ------------------------------------------------------------------ bandos

func spawn_party(rng: RandomNumberGenerator, tier: int) -> EnemyParty:
	for tries in 400:
		var c := Vector2i(rng.randi_range(1, W - 2), rng.randi_range(1, H - 2))
		if not is_walkable(c):
			continue
		# Bandos mais fortes nascem mais longe da companhia.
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


## De tempos em tempos surgem bandos novos (mais fortes com o passar dos dias).
func update_spawns(time_days: float, rng: RandomNumberGenerator) -> void:
	if time_days < next_spawn_day:
		return
	next_spawn_day = time_days + 2.5
	if parties.size() >= PARTY_TARGET:
		return
	var tier := rng.randi_range(0, 1) if time_days < 10.0 else rng.randi_range(1, 2)
	spawn_party(rng, tier)


# ------------------------------------------------------------------ salvar e carregar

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
		"terrain": Marshalls.raw_to_base64(terrain),  # W*H bytes, um por casa
		"road": road_cells,
		"road_lines": lines,
		"towns": town_list,
		"parties": party_list,
		"player_pos": SaveSystem.vec_to_array(player_pos),
		"player_path": SaveSystem.points_to_array(player_path),
		"next_party_id": next_party_id,
		"next_spawn_day": next_spawn_day,
	}


## Reconstrói o mundo salvo. Devolve null se os dados estiverem quebrados.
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
	w._build_astar()  # o mapa de caminhos não é salvo: é recalculado a partir do terreno
	if w.towns.any(func(t): return t.favored_race == ""):
		w.assign_town_races()  # saves da versão 4 ou anterior: escolhe o povo pelo terreno
	return w


# ------------------------------------------------------------------ geração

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

	# Limites por porcentagem: assim todo mapa tem proporções parecidas.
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
	for i in range(names.size() - 1, 0, -1):  # embaralha com o rng da campanha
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


## Raio (em casas) em volta da cidade que conta para decidir o povo dela.
const PEOPLE_RADIUS := 5
## Quanto cada terreno por perto puxa cada raça (montanha: anões; floresta: elfos;
## colinas: alados; campo aberto: centauros).
const RACE_TERRAIN := {
	"anao": {Terrain.MOUNTAIN: 1.0, Terrain.HILLS: 0.4},
	"elfo": {Terrain.FOREST: 1.0},
	"alado": {Terrain.HILLS: 1.0, Terrain.MOUNTAIN: 0.4},
	"centauro": {Terrain.GRASS: 0.35},
}


## Escolhe o povo de cada cidade (além dos humanos) pelo terreno em volta.
## Cada raça ganha ao menos uma cidade; as que sobram ficam com a raça que mais combina.
## Não sorteia nada: o mesmo mapa dá sempre o mesmo resultado (bom para saves antigos).
func assign_town_races() -> void:
	var scores := {}  # Town -> {raça: pontos}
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
	# Primeiro, cada raça fica com a cidade que mais combina com ela (o melhor par de cada vez).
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
	# As cidades que sobraram ficam com a raça que mais combina com o terreno delas.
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


## Liga cada cidade à cidade já conectada mais próxima, pelo caminho mais barato.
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
