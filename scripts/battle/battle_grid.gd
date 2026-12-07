class_name BattleGrid
extends Node2D
## Grid quadrado do campo de batalha: terreno, obstáculos, caminhos e destaques.
##
## Toda a matemática de "casas" fica aqui. Se um dia quisermos um grid
## hexagonal, é este arquivo que muda (vizinhos, distância e desenho).

const TILE := 64
const DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

var width := 0
var height := 0
var blocked := {}     # Vector2i -> true (casas que ninguém pisa)
var obstacles := {}   # Vector2i -> "arvore" | "pedra"
var terrain := {}     # Vector2i -> "grama" | "flores" | "estrada"

var _tile_tex := {}
var _move_cells: Array = []
var _attack_cells: Array = []
var _path_cells: Array = []
## Casas do caminho em que o passo sai da zona de controle inimiga (pontos em laranja).
var _risky_cells: Array = []
## Casas azuis coladas em inimigos: sair delas provoca ataque livre (borda âmbar).
var _zoc_cells: Dictionary = {}
var _active_cell := Vector2i(-1, -1)
var _hover_cell := Vector2i(-1, -1)


## Gera um mapa aleatório com árvores e pedras (e uma estrada no "campo").
## kind: "campo", "floresta" ou "colinas" — muda a quantidade de obstáculos.
## As duas colunas de cada borda ficam livres para o posicionamento das tropas.
func generate(rng: RandomNumberGenerator, w: int, h: int, kind: String = "campo") -> void:
	width = w
	height = h
	var min_obstacles := 6
	var max_obstacles := 10
	var tree_chance := 0.55
	if kind == "floresta":
		min_obstacles = 13
		max_obstacles = 17
		tree_chance = 0.9
	elif kind == "colinas":
		min_obstacles = 9
		max_obstacles = 13
		tree_chance = 0.2

	terrain.clear()
	for y in h:
		for x in w:
			terrain[Vector2i(x, y)] = "flores" if rng.randf() < 0.12 else "grama"
	if kind == "campo":
		var road_y := rng.randi_range(2, h - 3)
		for x in w:
			terrain[Vector2i(x, road_y)] = "estrada"
			if x < w - 1 and rng.randf() < 0.3:
				road_y = clampi(road_y + (1 if rng.randf() < 0.5 else -1), 1, h - 2)
				terrain[Vector2i(x, road_y)] = "estrada"

	for attempt in 100:
		blocked.clear()
		obstacles.clear()
		var wanted := rng.randi_range(min_obstacles, max_obstacles)
		var tries := 0
		while obstacles.size() < wanted and tries < 500:
			tries += 1
			var c := Vector2i(rng.randi_range(2, w - 3), rng.randi_range(0, h - 1))
			if blocked.has(c) or terrain[c] == "estrada":
				continue
			blocked[c] = true
			obstacles[c] = "arvore" if rng.randf() < tree_chance else "pedra"
		if _all_connected():
			break

	_tile_tex.clear()
	for c in terrain:
		_tile_tex[c] = PixelArt.ground_texture(terrain[c], rng.randi_range(0, 3))
	queue_redraw()


# ------------------------------------------------------------------ geometria

func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < width and c.y < height


func is_walkable(c: Vector2i) -> bool:
	return in_bounds(c) and not blocked.has(c)


## Posição dos "pés" de quem está na casa (parte de baixo, centralizada).
func cell_to_world(c: Vector2i) -> Vector2:
	return Vector2(c.x * TILE + TILE / 2.0, c.y * TILE + TILE - 4.0)


func world_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.y / TILE))


func cell_rect(c: Vector2i) -> Rect2:
	return Rect2(c.x * TILE, c.y * TILE, TILE, TILE)


static func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


# ------------------------------------------------------------------ caminhos

## Busca em largura a partir de "origin", andando no máximo "max_steps" casas
## e desviando de obstáculos e das casas em "occupied".
## Retorna {casa: {"dist": passos, "prev": casa anterior}}.
##
## "danger": casas de onde sair é arriscado (zona de controle inimiga). Se vier
## preenchido, cada casa recebe o caminho com MENOS saídas arriscadas (e, empatando,
## o mais curto), e o resultado ganha "risk" e "path" (ver path_to()).
## "flying": voa por cima de obstáculos e de gente, mas só pousa em casa livre
## (o resultado só traz casas onde dá para pousar, cada uma com o caminho inteiro em "path").
func flood(origin: Vector2i, max_steps: int, occupied: Dictionary, danger: Dictionary = {}, flying := false) -> Dictionary:
	if not danger.is_empty() or flying:
		return _flood_safe(origin, max_steps, occupied, danger, flying)
	var result := {origin: {"dist": 0, "prev": origin}}
	var frontier: Array = [origin]
	while not frontier.is_empty():
		var cur: Vector2i = frontier.pop_front()
		var d: int = result[cur]["dist"]
		if d >= max_steps:
			continue
		for dir in DIRS:
			var n: Vector2i = cur + dir
			if result.has(n) or not is_walkable(n) or occupied.has(n):
				continue
			result[n] = {"dist": d + 1, "prev": cur}
			frontier.append(n)
	return result


## Distância (em passos, ignorando unidades) de cada casa até a fonte mais próxima.
## "flying": conta o caminho por cima dos obstáculos também.
func distance_field(sources: Array, flying := false) -> Dictionary:
	var dist := {}
	var frontier: Array = []
	for s in sources:
		dist[s] = 0
		frontier.append(s)
	while not frontier.is_empty():
		var cur: Vector2i = frontier.pop_front()
		var d: int = dist[cur]
		for dir in DIRS:
			var n: Vector2i = cur + dir
			if dist.has(n) or not in_bounds(n) or (not flying and not is_walkable(n)):
				continue
			dist[n] = d + 1
			frontier.append(n)
	return dist


## Versão de flood() que evita sair de casas perigosas (e que também serve para quem voa).
## Vai em camadas (casas alcançadas com exatamente k passos), guardando para cada casa
## o menor número de saídas arriscadas; no fim, cada casa fica com o menor risco e,
## entre os de mesmo risco, o menor número de passos.
## Quem voa atravessa obstáculos e gente, mas essas casas ficam fora do resultado
## (são só passagem: não dá para parar nelas).
func _flood_safe(origin: Vector2i, max_steps: int, occupied: Dictionary, danger: Dictionary, flying := false) -> Dictionary:
	var layers: Array = [{origin: {"risk": 0, "prev": origin}}]
	for k in range(1, max_steps + 1):
		var prev_layer: Dictionary = layers[k - 1]
		var layer := {}
		for c in prev_layer:
			var cur: Vector2i = c
			var risk: int = prev_layer[cur]["risk"] + (1 if danger.has(cur) else 0)
			for dir in DIRS:
				var n: Vector2i = cur + dir
				if n == origin or not in_bounds(n):
					continue
				if not flying and (not is_walkable(n) or occupied.has(n)):
					continue
				if not layer.has(n) or risk < int(layer[n]["risk"]):
					layer[n] = {"risk": risk, "prev": cur}
		layers.append(layer)

	var result := {origin: {"dist": 0, "prev": origin, "risk": 0, "path": []}}
	for k in range(1, layers.size()):
		var layer: Dictionary = layers[k]
		for c in layer:
			var cell: Vector2i = c
			var risk: int = layer[cell]["risk"]
			if not is_walkable(cell) or occupied.has(cell):
				continue  # (só acontece voando) passa por cima, mas não pousa
			if result.has(cell) and int(result[cell]["risk"]) <= risk:
				continue
			# Refaz o caminho voltando camada por camada.
			var path: Array = [cell]
			var back := cell
			for j in range(k, 1, -1):
				back = layers[j][back]["prev"]
				path.push_front(back)
			result[cell] = {"dist": k, "prev": path[-2] if path.size() > 1 else origin, "risk": risk, "path": path}
	return result


## Reconstrói o caminho até "target" usando o resultado de flood() (sem a origem).
static func path_to(flood_result: Dictionary, target: Vector2i) -> Array:
	var path: Array = []
	if not flood_result.has(target):
		return path
	if flood_result[target].has("path"):
		return flood_result[target]["path"].duplicate()
	var c := target
	while flood_result[c]["prev"] != c:
		path.push_front(c)
		c = flood_result[c]["prev"]
	return path


func _all_connected() -> bool:
	var reached := flood(Vector2i(0, 0), 9999, {})
	return reached.size() == width * height - blocked.size()


# ------------------------------------------------------------------ linha de visão

## Casas que a linha reta entre os centros de "a" e "b" atravessa (sem as pontas).
## Cada casa conta como um quadrado um pouco menor que o real, então raspar
## o cantinho de uma casa não conta. O resultado é o mesmo de "a" para "b" e de "b" para "a".
func line_cells(a: Vector2i, b: Vector2i) -> Array:
	var cells: Array = []
	var p0 := Vector2(a)
	var d := Vector2(b) - p0
	for y in range(mini(a.y, b.y), maxi(a.y, b.y) + 1):
		for x in range(mini(a.x, b.x), maxi(a.x, b.x) + 1):
			var c := Vector2i(x, y)
			if c == a or c == b:
				continue
			if _segment_hits_box(p0, d, Vector2(c) - Vector2(0.38, 0.38), Vector2(c) + Vector2(0.38, 0.38)):
				cells.append(c)
	return cells


## A linha está livre de árvores e pedras? "ignore_trees": só pedras bloqueiam (Filho do bosque).
func clear_line(a: Vector2i, b: Vector2i, ignore_trees := false) -> bool:
	for c in line_cells(a, b):
		if blocked.has(c) and not (ignore_trees and obstacles.get(c, "") == "arvore"):
			return false
	return true


## Teste do segmento p0 → p0+d contra uma caixa (método das "fatias").
static func _segment_hits_box(p0: Vector2, d: Vector2, lo: Vector2, hi: Vector2) -> bool:
	var t_min := 0.0
	var t_max := 1.0
	for axis in 2:
		if absf(d[axis]) < 0.000001:
			if p0[axis] < lo[axis] or p0[axis] > hi[axis]:
				return false
			continue
		var t1 := (lo[axis] - p0[axis]) / d[axis]
		var t2 := (hi[axis] - p0[axis]) / d[axis]
		t_min = maxf(t_min, minf(t1, t2))
		t_max = minf(t_max, maxf(t1, t2))
		if t_min > t_max:
			return false
	return true


# ------------------------------------------------------------------ destaques

func set_highlights(move_cells: Array, attack_cells: Array, zoc_cells: Dictionary = {}) -> void:
	_move_cells = move_cells
	_attack_cells = attack_cells
	_zoc_cells = zoc_cells
	queue_redraw()


func set_hover(cell: Vector2i, path: Array, risky: Array = []) -> void:
	_hover_cell = cell
	_path_cells = path
	_risky_cells = risky
	queue_redraw()


func set_active_cell(cell: Vector2i) -> void:
	_active_cell = cell
	queue_redraw()


func clear_highlights() -> void:
	_move_cells = []
	_attack_cells = []
	_path_cells = []
	_risky_cells = []
	_zoc_cells = {}
	_active_cell = Vector2i(-1, -1)
	queue_redraw()


func _draw() -> void:
	for c in _tile_tex:
		draw_texture_rect(_tile_tex[c], cell_rect(c), false)

	var line := Color(0, 0, 0, 0.16)
	for x in width + 1:
		draw_line(Vector2(x * TILE, 0), Vector2(x * TILE, height * TILE), line, 1.0)
	for y in height + 1:
		draw_line(Vector2(0, y * TILE), Vector2(width * TILE, y * TILE), line, 1.0)

	for c in _move_cells:
		var r := cell_rect(c).grow(-3)
		draw_rect(r, Color(0.35, 0.65, 1.0, 0.22), true)
		var border := Color(1.0, 0.72, 0.3, 0.8) if _zoc_cells.has(c) else Color(0.6, 0.82, 1.0, 0.55)
		draw_rect(r, border, false, 2.0)
	for c in _attack_cells:
		var r := cell_rect(c).grow(-3)
		draw_rect(r, Color(1.0, 0.3, 0.25, 0.3), true)
		draw_rect(r, Color(1.0, 0.45, 0.35, 0.95), false, 2.0)
	if in_bounds(_active_cell):
		draw_rect(cell_rect(_active_cell).grow(-2), Color(0.95, 0.76, 0.3), false, 3.0)
	for c in _path_cells:
		var center := cell_rect(c).get_center()
		var dot := Color(1.0, 0.55, 0.2, 0.95) if _risky_cells.has(c) else Color(1, 1, 1, 0.85)
		draw_rect(Rect2(center - Vector2(5, 5), Vector2(10, 10)), dot, true)
	if in_bounds(_hover_cell):
		draw_rect(cell_rect(_hover_cell).grow(-1), Color(1, 1, 1, 0.8), false, 2.0)
