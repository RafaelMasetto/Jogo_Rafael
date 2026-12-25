class_name BattleBridge
extends RefCounted
## Step 46a: the Kalinov bridge, and what comes over it (docs/chudo_yudo.md). Every fighter stands on one tile, and this changes nothing of that:
## - the Chudo-Yudo's **body is ground**: BODY tiles nobody enters, across the bridge from side to side. It is never struck.
## - each **head is a fighter** on a tile of its own, bound to the body by its neck: never more than NECK tiles from it, over people and over the burning river;
## - every HEAVE_EVERY rounds **all of it moves** a tile toward the company's bank, shoving whole files of people before it. Somebody who has planted their feet holds it
##   back, at the cost of their breath. When it reaches the bank the night is lost.
## What a battle asks of it goes through Battle.bridge (null in every other battle).

const BOARD := Vector2i(30, 18)
## The burning river's columns, the bridge's rows, the body's tiles and the column its breast begins in.
const RIVER := Vector2i(10, 21)
const PLANKS := Vector2i(6, 11)
const BODY := Vector2i(4, 6)
const START := 20
const NECK := 3
const HEAVE_EVERY := 2
## What it costs somebody to hold all of it back: whoever cannot be moved (heels in the mud, spiked shoes, deck legs...).
const HOLD_BREATH := 25
## What the river does to whoever is pushed into it: Health, whatever the armor, and a condition of the armor. They are out again at once.
const SCORCH := Vector2i(8, 14)
## Who comes on each of the three nights.
const NIGHTS := {
	1: {"chudo_biter": 4, "chudo_burner": 2},
	2: {"chudo_biter": 5, "chudo_burner": 3, "chudo_old_head": 1},
	3: {"chudo_biter": 7, "chudo_burner": 4, "chudo_old_head": 1},
}
## Where the necks leave the body, as shares of its picture (which faces left): the first six are the lower row's, for the first night's.
const COLLARS := [Vector2(0.14, 0.46), Vector2(0.20, 0.33), Vector2(0.12, 0.60), Vector2(0.28, 0.22), Vector2(0.15, 0.73), Vector2(0.38, 0.15),
	Vector2(0.24, 0.42), Vector2(0.22, 0.56), Vector2(0.33, 0.31), Vector2(0.25, 0.68), Vector2(0.44, 0.22), Vector2(0.34, 0.47)]
## A head hangs this high over its tile, in the figures' own pixels.
const HANGS := 13

var battle: Battle
var night := 1
## The column of the body's breast.
var front := START
## The heads as they came, the fallen too: the place in the list is the neck.
var heads: Array = []
var crossed := false

var _body: Sprite2D = null
var _necks: Node2D = null


func _init(for_battle: Battle, which: int) -> void:
	battle = for_battle
	night = clampi(which, 1, NIGHTS.size())


# ------------------------------------------------------------------ the ground

## Lays the field on a grid of BOARD: the near bank, the river of fire ("flames": nobody stands in it, and it hides nobody), the bridge, the far bank, the body.
static func lay(grid: BattleGrid, rng: RandomNumberGenerator) -> void:
	grid.terrain.clear()
	grid.blocked.clear()
	grid.obstacles.clear()
	grid.mud.clear()
	grid._tile_tex.clear()
	for y in grid.height:
		for x in grid.width:
			var c := Vector2i(x, y)
			var river := x >= RIVER.x and x <= RIVER.y
			var bridge := river and y >= PLANKS.x and y <= PLANKS.y
			grid.terrain[c] = "planks" if bridge else "flames" if river else "road" if y >= PLANKS.x + 1 and y <= PLANKS.y - 1 else "grass"
			if river and not bridge:
				grid.blocked[c] = true
				grid.obstacles[c] = "flames"
			grid._tile_tex[c] = planks(rng.randi_range(0, 3)) if bridge else ember() if river else PixelArt.ground_texture(grid.terrain[c], rng.randi_range(0, 3), grid.climate)
	# A few stones on the near bank, off the deploying columns and the road to the bridge.
	for i in 7:
		var c := Vector2i(rng.randi_range(0, RIVER.x - 4), rng.randi_range(0, grid.height - 1))
		if grid.terrain[c] == "grass":
			grid.blocked[c] = true
			grid.obstacles[c] = "rock"
	for c in body_cells(START):
		grid.blocked[c] = true
		grid.obstacles[c] = "body"
	grid.pieces.clear()
	grid.queue_redraw()


static func body_cells(at: int) -> Array:
	var out: Array = []
	for x in range(at, at + BODY.x):
		for y in range(PLANKS.x, PLANKS.x + BODY.y):
			out.append(Vector2i(x, y))
	return out


static var _tiles := {}


## A tile of old oak planks laid across the way, charred at their ends, a nail here and there.
static func planks(which: int) -> Texture2D:
	if not _tiles.has(which):
		var dice := RandomNumberGenerator.new()
		dice.seed = hash(["planks", which])
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		for x in 16:
			var plank := x / 4
			var tone := 0.88 + 0.16 * absf(sin(plank * 2.3 + which * 1.7))
			for y in 16:
				var c := Color8(98, 72, 50) if x % 4 != 0 else Color8(38, 28, 24)
				c = Color(c.r * tone, c.g * tone, c.b * tone)
				if x % 4 != 0 and dice.randf() < 0.12:
					c = c.darkened(0.22)
				elif x % 4 == 1:
					c = c.lightened(0.1)
				img.set_pixel(x, y, c)
			if x % 4 == 2 and dice.randf() < 0.5:
				img.set_pixel(x, 3 if dice.randf() < 0.5 else 12, Color8(150, 140, 126))
		_tiles[which] = ImageTexture.create_from_image(img)
	return _tiles[which]


## What lies under the river's fire where its picture is not drawn (a headless battle, the map of the board).
static func ember() -> Texture2D:
	if not _tiles.has("ember"):
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		img.fill(Color8(120, 34, 14))
		_tiles["ember"] = ImageTexture.create_from_image(img)
	return _tiles["ember"]


# ------------------------------------------------------------------ the heads

## Brings the night's heads in, each on its tile.
func bring_in() -> Array:
	var kits: Array = []
	for kit in NIGHTS[night]:
		for i in int(NIGHTS[night][kit]):
			kits.append(kit)
	var roster: Array = battle._create_army(kits, true, GameData.MAX_TIER)
	var spots := _spots()
	for i in roster.size():
		var u := battle.put(roster[i], GameData.TEAM_ENEMY, spots[i])
		if u.sprite != null:
			u.sprite.offset.y -= HANGS
		heads.append(u)
	_join()
	return roster


## Which collar each head's neck comes out of: the highest head's the highest, so that they cross as little as may be.
var _collar_of: Array = []


func _join() -> void:
	var by_height := range(heads.size())
	by_height.sort_custom(func(a, b): return [heads[a].cell.y, -heads[a].cell.x, a] < [heads[b].cell.y, -heads[b].cell.x, b])
	var holes := range(heads.size())
	holes.sort_custom(func(a, b): return COLLARS[a].y < COLLARS[b].y)
	_collar_of.resize(heads.size())
	for k in heads.size():
		_collar_of[by_height[k]] = holes[k]


## Where they begin: a row before the breast, one nearer, one farther; then the river's two sides, then farther out.
func _spots() -> Array:
	var out: Array = []
	for i in BODY.y:
		out.append(Vector2i(front - 1 - i % 2, PLANKS.x + i))
	out += [Vector2i(front - 1, PLANKS.x - 1), Vector2i(front - 1, PLANKS.y + 1), Vector2i(front - 3, PLANKS.x + 1), Vector2i(front - 3, PLANKS.x + 3),
		Vector2i(front + 1, PLANKS.x - 1), Vector2i(front + 1, PLANKS.y + 1)]
	return out


static func is_head(u: BattleUnit) -> bool:
	return u != null and u.data != null and u.data.has_skill("on_a_neck")


## How far a tile is from the nearest of the body's.
func from_body(c: Vector2i, at := -1) -> int:
	var f := front if at < 0 else at
	var dx := maxi(0, maxi(f - c.x, c.x - (f + BODY.x - 1)))
	var dy := maxi(0, maxi(PLANKS.x - c.y, c.y - (PLANKS.x + BODY.y - 1)))
	return dx + dy


## Whether a head may be over this tile: within its neck of the body, not in it; over the river as well as over the planks.
func within_neck(c: Vector2i, at := -1) -> bool:
	var far := from_body(c, at)
	return far >= 1 and far <= NECK and battle.grid.in_bounds(c) and (battle.grid.is_walkable(c) or battle.grid.obstacles.get(c, "") == "flames")


# ------------------------------------------------------------------ the heave

## At the start of a round: every HEAVE_EVERY rounds the whole of it comes a tile nearer.
func heave() -> void:
	if crossed or battle.round_number <= 1 or battle.round_number % HEAVE_EVERY != 1 or not heads.any(func(u): return u.is_alive() and battle.units.has(u)):
		return
	var files := range(PLANKS.x, PLANKS.x + BODY.y).map(func(y): return file(y))
	# Whoever has planted their feet holds all of it back, while they have the breath for it.
	for u in files.reduce(func(all, f): return all + f, []):
		if not is_head(u) and battle.immovable(u) and u.fatigue + HOLD_BREATH <= u.max_fatigue:
			u.add_fatigue(HOLD_BREATH)
			battle._float_text(u, battle.tr("Holds!"), Color(0.85, 0.9, 1.0))
			battle.hud.log_message(battle.tr("The Chudo-Yudo throws its weight against %s, who has planted their feet, and does not get by (%d fatigue).") % [battle._name_bb(u), HOLD_BREATH])
			return
	for f in files:
		if not f.is_empty() and not _room(f[-1].cell + Vector2i.LEFT):
			battle.hud.log_message(battle.tr("The Chudo-Yudo throws its weight against the crowd before it, and there is nowhere left for them to go."))
			return
	battle.hud.log_message("[color=#ffb070]%s[/color]" % battle.tr("The bridge groans: the Chudo-Yudo heaves itself a step nearer."))
	var next := front - 1
	var gone := {}
	for f in files:
		var back: Array = f.duplicate()
		back.reverse()
		for u in back:  # the hindmost first, to make room
			gone[u] = true
			await u.move_along([u.cell + Vector2i.LEFT], battle.grid, is_head(u))
		if f.any(func(u): return not is_head(u)):
			battle.hud.log_message(battle.tr("%s shoved back.") % ", ".join(f.filter(func(u): return not is_head(u)).map(func(u): return battle._name_bb(u))))
	# The other heads go with it, the foremost first; one that has no room to stays where it is while its neck still reaches, or finds itself another tile.
	var live: Array = heads.filter(func(u): return u.is_alive() and battle.units.has(u) and not gone.has(u))
	live.sort_custom(func(a, b): return [a.cell.x, a.cell.y] < [b.cell.x, b.cell.y])
	for u in live:
		var to: Vector2i = u.cell + Vector2i.LEFT
		if not (within_neck(to, next) and battle.unit_at(to) == null):
			to = u.cell if within_neck(u.cell, next) else _another(u, next)
		if to != u.cell and to != Battle.NO_CELL:
			await u.move_along([to], battle.grid, true)
	for c in body_cells(front):
		battle.grid.blocked.erase(c)
		battle.grid.obstacles.erase(c)
	front = next
	for c in body_cells(front):
		battle.grid.blocked[c] = true
		battle.grid.obstacles[c] = "body"
	battle.grid.queue_redraw()
	battle.mech.check_holds()
	if _body != null:
		var t := _body.create_tween()
		t.tween_property(_body, "position", body_place(), 0.35).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUAD)
		await t.finished
	battle.refresh_fog()
	if front < RIVER.x:
		crossed = true
		battle.hud.log_message("[color=#ff8a70]%s[/color]" % battle.tr("It is over. Its breast is on the bank, and there is nothing behind you but the village."))


## Everybody who stands one behind another from the breast on, in a row of the bridge: they are shoved together.
func file(row: int) -> Array:
	var out: Array = []
	var c := Vector2i(front - 1, row)
	while battle.unit_at(c) != null:
		out.append(battle.unit_at(c))
		c.x -= 1
	return out


func _room(c: Vector2i) -> bool:
	return battle.grid.is_walkable(c) and battle.unit_at(c) == null


## Where a head can go with so many steps: over people and over the river, as far as its neck; as BattleGrid.flood gives it.
func ways(u: BattleUnit, steps: int, danger: Dictionary) -> Dictionary:
	var seen := {u.cell: {"dist": 0, "prev": u.cell, "risk": 0, "path": []}}
	var edge: Array = [u.cell]
	while not edge.is_empty():
		var cur: Vector2i = edge.pop_front()
		if int(seen[cur]["dist"]) >= steps:
			continue
		for dir in BattleGrid.DIRS:
			var n: Vector2i = cur + dir
			if seen.has(n) or not within_neck(n):
				continue
			seen[n] = {"dist": int(seen[cur]["dist"]) + 1, "prev": cur, "risk": int(seen[cur]["risk"]) + (1 if danger.has(cur) else 0), "path": (seen[cur]["path"] as Array) + [n]}
			edge.append(n)
	for c in seen.keys():
		if c != u.cell and battle.unit_at(c) != null:
			seen.erase(c)  # over somebody, but not onto them
	return seen


func _another(u: BattleUnit, at: int) -> Vector2i:
	var best := Battle.NO_CELL
	var best_key := []
	for x in range(at - NECK, at + BODY.x + NECK):
		for y in range(PLANKS.x - NECK, PLANKS.x + BODY.y + NECK):
			var c := Vector2i(x, y)
			if within_neck(c, at) and battle.unit_at(c) == null and not body_cells(at).has(c):
				var key := [BattleGrid.manhattan(c, u.cell), c.x, c.y]
				if best == Battle.NO_CELL or key < best_key:
					best = c
					best_key = key
	return best


## Pushed into the river from the bridge or the bank: scorched, and out again where they stood.
func scorch(u: BattleUnit, by: BattleUnit) -> void:
	battle.hud.log_message(battle.tr("%s goes into the burning river to the knees, and is out again faster.") % battle._name_bb(u))
	battle.mech.knock_armor(u)
	await battle._shield_wound(by, u, battle.rng.randi_range(SCORCH.x, SCORCH.y))


# ------------------------------------------------------------------ what is seen

## The burning river, the body and its necks. Only drawn: nothing in the rules asks them.
func draw_in() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var shader: Shader = load("res://shaders/burning_river.gdshader")
	for rows in [Vector2i(0, PLANKS.x - 1), Vector2i(PLANKS.y + 1, BOARD.y - 1)]:
		var fire := ColorRect.new()
		fire.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fire.position = Vector2(RIVER.x, rows.x) * BattleGrid.TILE
		fire.size = Vector2(RIVER.y - RIVER.x + 1, rows.y - rows.x + 1) * BattleGrid.TILE
		var m := ShaderMaterial.new()
		m.shader = shader
		m.set_shader_parameter("tiles", fire.size / BattleGrid.TILE)
		m.set_shader_parameter("from", Vector2(RIVER.x, rows.x))
		fire.material = m
		battle.board.add_child(fire)
		battle.board.move_child(fire, battle.grid.get_index() + 1)
	_body = Sprite2D.new()
	_body.texture = load("res://assets/units/beasts/chudo_body.png")
	_body.centered = false
	_body.scale = Vector2(2, 2)
	_body.offset = Vector2(-_body.texture.get_width() / 2.0, -_body.texture.get_height())
	_body.position = body_place()
	battle.entities.add_child(_body)
	_necks = NeckLayer.new()
	_necks.bridge = self
	battle.entities.add_child(_necks)
	var dusk := CanvasModulate.new()  # night, and the fire's light on everything
	dusk.color = Color(0.86, 0.68, 0.66)
	battle.add_child(dusk)


func body_place() -> Vector2:
	return Vector2((front + BODY.x / 2.0) * BattleGrid.TILE, (PLANKS.x + BODY.y) * BattleGrid.TILE - 6.0)


## Where a neck leaves the body, on the board.
func collar(i: int) -> Vector2:
	var size := _body.texture.get_size() * 2.0
	return _body.position + Vector2(-size.x / 2.0, -size.y) + (COLLARS[_collar_of[i]] as Vector2) * size


## The necks: each a picture of its own (NeckArt), drawn anew only when its head or the body has moved; sorted with the people by where its head stands.
class NeckLayer extends Node2D:
	var bridge: BattleBridge
	var _sprites: Array = []
	var _was: Array = []

	func _ready() -> void:
		y_sort_enabled = true

	func _process(_delta: float) -> void:
		for i in bridge.heads.size():
			if i >= _sprites.size():
				var s := Sprite2D.new()
				s.centered = false
				s.scale = Vector2(2, 2)
				add_child(s)
				_sprites.append(s)
				_was.append([])
			var from := bridge.collar(i)
			var to := from + Vector2(-34, 20)  # (a fallen head's: a stump, hanging)
			var u = bridge.heads[i]
			var on: bool = is_instance_valid(u) and u.is_alive() and not u.is_queued_for_deletion()
			if on:
				to = u.position + u.sprite.position + Vector2(26, -HANGS * 2 - 34)
			var key := [Vector2i((from / 2.0).round()), Vector2i((to / 2.0).round())]
			if key == _was[i]:
				continue
			_was[i] = key
			var neck := NeckArt.draw(Vector2(key[0]), Vector2(key[1]), sin(i * 1.7))
			var s: Sprite2D = _sprites[i]
			s.texture = ImageTexture.create_from_image(neck["image"])
			var foot: float = (u.position.y if on else bridge.body_place().y) - 1.0
			s.position = Vector2(0, foot)
			s.offset = Vector2(neck["at"]) - Vector2(0, foot / 2.0)
