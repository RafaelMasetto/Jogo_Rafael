class_name LandPainter
extends RefCounted
## The world map's land, drawn in one piece (step 41b, docs/world_map_overhaul.md). The map's rules live on tiles; its picture does not:
## the tiles become smooth fields (how many tiles deep inside the mountains, the woods, the lakes one stands), the ground is laid by them through
## ragged edges (shaders/world_ground.gdshader), and painted pieces of many sizes stand on it wherever the fields want them, overlapping,
## drawn from the back to the front (shaders/world_pieces.gdshader). Nothing has to match an edge, so nothing can fail to.
##
## It is drawn once, off screen, into one picture (`paint`), kept while the campaign is open: again only when the snow line moves or a lair
## comes or goes. Every choice is drawn from the land itself, so a map always looks the same, and nothing is saved.
##
## The pieces are cut by tools/cut_world_map.py, which says which of them make up each land; what goes where, and how close, is decided here.

const T := 32.0                 # pixels to a tile
const FINE := 4                 # samples to a tile, in the fields
const WAY_FINE := 8             # the same, for the rivers and roads
const DEEP := 8.0               # no field goes further than this many tiles
const FAR_OFF := -9.0           # a field where there is none of its kind anywhere
const ROAD_HALF := 0.25         # half a road's width, in tiles
const TRACK_HALF := 0.16
const RIVER_HALF := 0.31
const WAY_REACH := 0.95         # how far from a road or a river its field is known, in tiles
const DIR := "res://assets/world/map/"
## In the order of WorldState.Region: the land a piece or a ground belongs to.
const GROUND_CELL := 200        # a ground's side on grounds.png, and the mud's place there (tools/cut_world_map.py, GROUNDS)
const MUD_ROW := 12
const LANDS := ["heartlands", "north", "west", "east", "south", "desert"]

static var _places := {}        # a sheet of settlements, lairs or attachments -> Array of Rect2 (step 41g, SettlementArt)
static var _parts := {}         # land -> part -> Array of Rect2 (places on the sheet)
static var _sheet: Texture2D
static var _planned: LandPainter
static var _planned_key := 0
static var _picture: ImageTexture
static var _picture_key := 0
static var _easel: SubViewport  # the picture being drawn
static var _easel_key := 0

var world: WorldState
var width := 0
var height := 0
var rng := RandomNumberGenerator.new()

## The fields, FINE samples to a tile: above 0 inside, about as many tiles deep as the number says.
var mount := PackedFloat32Array()
var wood := PackedFloat32Array()
var lake := PackedFloat32Array()
var hill := PackedFloat32Array()
var fen := PackedFloat32Array()     # the swamps (step 41d)
var blend := PackedFloat32Array()   # which wood grows here: firs below 0.1, broadleaf above
var height_map := PackedFloat32Array()
var ridges := PackedFloat32Array()
var rise := PackedFloat32Array()
## WAY_FINE samples to a tile: above 0 on the river, or on the road.
var river := PackedFloat32Array()
var road := PackedFloat32Array()
var track := PackedFloat32Array()   # the village tracks alone (the road's field has them too)
var lands := PackedByteArray()      # a tile's index in LANDS

## The pieces, back to front: where the foot stands (pixels), which piece, how dark its shadow, how light it is, whether mirrored.
var feet := PackedVector2Array()
var rects: Array[Rect2] = []
var shadows := PackedFloat32Array()
var lights := PackedFloat32Array()
var mirrored := PackedByteArray()
var kinds := PackedStringArray()

var _land_maps := {}
var _sort := PackedFloat32Array()
var _thrones := PackedVector2Array()  # where the great mountains stand
var _clear := PackedVector2Array()    # settlements, in tiles
var _halves := PackedVector2Array()   # half their pictures' width and height, in tiles (step 41g)
var _yards := PackedVector2Array()    # what stands around them


## The land's pieces, laid out (kept until another world is asked for).
static func plan(w: WorldState) -> LandPainter:
	var key := land_key(w)
	if _planned == null or _planned_key != key:
		_planned = LandPainter.new()
		_planned.world = w
		_planned._lay_out()
		_planned_key = key
	_planned.world = w
	return _planned


## What the layout depends on. (Not the lairs nor the snow: they come and go over the same land.)
static func land_key(w: WorldState) -> int:
	var sites: Array = []
	for t in w.towns:
		sites.append(t.cell)
		sites.append(t.kind)
		for a in t.attachments:
			sites.append(a["cell"])
	return hash([w.width, w.height, w.terrain, w.climate, w.region, w.river_lines, w.road_lines, w.track_lines, sites])


## What the picture depends on: the land, the lairs, what became of the settlements, and the snow.
static func picture_key(w: WorldState) -> int:
	return hash([land_key(w), SettlementArt.state_key(w, Game.day()), snuggest(w.snow_cover), w.season == Seasons.Season.WINTER])


## The snow's cover as far as the picture cares: the line moves by a fiftieth of the land at a time.
static func snuggest(cover: float) -> int:
	return ceili(cover * 50.0)


## Draws the land off screen, under `host`, and hands it to `done`: at once when it is the picture already kept; else first as it is being
## drawn, then finished.
static func paint(w: WorldState, host: Node, done: Callable) -> void:
	var key := picture_key(w)
	if _picture != null and _picture_key == key:
		done.call(_picture)
		return
	if is_instance_valid(_easel) and not _easel.is_queued_for_deletion() and _easel_key == key:
		return  # already at it
	var plan_ := plan(w)
	var size := Vector2i(w.width, w.height) * int(T)
	var view := SubViewport.new()
	view.size = size
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var maps := plan_._maps()
	var ground := ColorRect.new()
	ground.size = Vector2(size)
	ground.material = _material("res://shaders/world_ground.gdshader", maps)
	view.add_child(ground)
	var pieces := Node2D.new()
	pieces.material = _material("res://shaders/world_pieces.gdshader", maps)
	pieces.draw.connect(plan_._draw_pieces.bind(pieces))
	view.add_child(pieces)
	host.add_child(view)
	_easel = view
	_easel_key = key
	done.call(view.get_texture())  # shown as it is drawn, so not one frame goes without a land
	await RenderingServer.frame_post_draw
	if not is_instance_valid(view):
		return  # the map was left before its picture was done
	var image := view.get_texture().get_image()
	if image != null and not image.is_empty():
		# So it does not glitter when the map is seen from far. (On another thread: the map goes on meanwhile.)
		var task := WorkerThreadPool.add_task(image.generate_mipmaps)
		while not WorkerThreadPool.is_task_completed(task):
			await RenderingServer.frame_post_draw
		WorkerThreadPool.wait_for_task_completion(task)
	if not is_instance_valid(view):
		return
	if _easel != view:  # another day's snow is being drawn already
		view.queue_free()
		return
	if image == null or image.is_empty():
		return  # nothing to keep: the easel itself stays on the map
	_picture = ImageTexture.create_from_image(image)
	_picture_key = key
	done.call(_picture)
	view.queue_free()


static func _material(path: String, maps: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(path)
	for name in maps:
		m.set_shader_parameter(name, maps[name])
	return m


# ------------------------------------------------------------------ the pieces' sheet

static func sheet() -> Texture2D:
	if _sheet == null:
		_sheet = load(DIR + "pieces.png")
	return _sheet


## The places on the sheet of a land's pieces for a part ("peak", "hill", "fir"...); [] when that land has none.
static func part(land: int, name: String) -> Array:
	_read_places()
	return _parts[LANDS[land]].get(name, [])


## The places on the sheet of what a painted sheet of settlements, parts, lairs or attachments holds, in its order; [] while it is not painted.
static func places(name: String) -> Array:
	_read_places()
	return _places.get(name, [])


static func _read_places() -> void:
	if not _parts.is_empty():
		return
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DIR + "pieces.json"))
	for l in all:
		var lists := {}
		for p in all[l]:
			lists[p] = all[l][p].map(func(r): return Rect2(r[0], r[1], r[2], r[3]))
		if l == "places":
			_places = lists
		else:
			_parts[l] = lists


# ------------------------------------------------------------------ the fields

func _lay_out() -> void:
	width = world.width
	height = world.height
	rng.seed = hash([world.terrain, world.climate])
	_find_lands()
	for t in world.towns:
		_clear.append(Vector2(t.cell) + Vector2(0.5, 0.5))
		_halves.append(SettlementArt.place(world, t).size / T / 2.0)
		for a in t.attachments:
			_yards.append(Vector2(a["cell"]) + Vector2(0.5, 0.5))
	_find_ways()
	_find_fields()
	_raise_mountains()
	_lay_hills()
	_grow_woods()
	_fill_fens()
	_dress_shores()
	_line_roads()
	_dress_open_land()
	_put_in_order()


func _find_lands() -> void:
	lands.resize(width * height)
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			var land := world.region_at(c)
			var climate := world.climate_at(c)
			if climate == WorldState.Climate.SNOW:
				land = WorldState.Region.NORTH
			elif climate == WorldState.Climate.DESERT:
				land = WorldState.Region.DESERT
			elif land == WorldState.Region.NORTH or land == WorldState.Region.DESERT:
				land = WorldState.Region.HEARTLANDS  # (the North below its snow has the Heartlands' woods and hills)
			lands[y * width + x] = land


## How far each tile's middle is inside a terrain (above 0) or outside it (below), in tiles.
func _depth(terrain: int) -> PackedFloat32Array:
	var n := width * height
	var inside := PackedFloat32Array()
	var outside := PackedFloat32Array()
	inside.resize(n)
	outside.resize(n)
	var any := false
	for i in n:
		var here := world.terrain[i] == terrain
		any = any or here
		inside[i] = DEEP if here else 0.0
		outside[i] = 0.0 if here else DEEP
	if not any:
		inside.fill(FAR_OFF)
		return inside
	_spread(inside)
	_spread(outside)
	for i in n:
		inside[i] = inside[i] - 0.5 if inside[i] > 0.0 else 0.5 - outside[i]
	return inside


## Each tile's distance to the nearest 0, walking straight and slantwise: once down the map, once up.
func _spread(d: PackedFloat32Array) -> void:
	for y in height:
		for x in width:
			var i := y * width + x
			var v := d[i]
			if v == 0.0:
				continue
			if x > 0:
				v = minf(v, d[i - 1] + 1.0)
			if y > 0:
				v = minf(v, d[i - width] + 1.0)
				if x > 0:
					v = minf(v, d[i - width - 1] + 1.414)
				if x < width - 1:
					v = minf(v, d[i - width + 1] + 1.414)
			d[i] = v
	for y in range(height - 1, -1, -1):
		for x in range(width - 1, -1, -1):
			var i := y * width + x
			var v := d[i]
			if v == 0.0:
				continue
			if x < width - 1:
				v = minf(v, d[i + 1] + 1.0)
			if y < height - 1:
				v = minf(v, d[i + width] + 1.0)
				if x < width - 1:
					v = minf(v, d[i + width + 1] + 1.414)
				if x > 0:
					v = minf(v, d[i + width - 1] + 1.414)
			d[i] = v


## A field of one value a tile, made smooth at FINE samples to a tile.
func _smooth(tiles: PackedFloat32Array) -> PackedFloat32Array:
	var image := Image.create_from_data(width, height, false, Image.FORMAT_RF, tiles.to_byte_array())
	image.resize(width * FINE, height * FINE, Image.INTERPOLATE_CUBIC)
	return image.get_data().to_float32_array()


## Noise over the fields' samples, 0 to 255, with swells this many tiles wide.
func _noise(salt: int, tiles: float) -> PackedByteArray:
	var n := FastNoiseLite.new()
	n.seed = int(rng.seed % 100000) + salt
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.fractal_octaves = 3
	n.frequency = 1.0 / (tiles * FINE)
	return n.get_image(width * FINE, height * FINE).get_data()


func _find_fields() -> void:
	mount = _smooth(_depth(WorldState.Terrain.MOUNTAIN))
	wood = _smooth(_depth(WorldState.Terrain.FOREST))
	lake = _smooth(_depth(WorldState.Terrain.WATER))
	hill = _smooth(_depth(WorldState.Terrain.HILLS))
	fen = _smooth(_depth(WorldState.Terrain.SWAMP))
	var rough := _noise(1, 2.6)
	var spurs := _noise(2, 2.2)
	var mixed := _noise(3, 6.0)
	var n := mount.size()
	blend.resize(n)
	height_map.resize(n)
	ridges.resize(n)
	rise.resize(n)
	for i in n:
		var r := rough[i] / 127.5 - 1.0
		var l := lake[i] + r * 0.18
		var m := mount[i] + r * 0.30
		mount[i] = m
		lake[i] = l
		wood[i] = wood[i] + r * 0.40 - maxf(0.0, m + 0.3) - maxf(0.0, l + 0.35) * 3.0
		hill[i] = hill[i] - r * 0.25 - maxf(0.0, l + 0.5) * 2.0
		fen[i] = minf(fen[i] - r * 0.30, 0.25 - l * 2.0)
		blend[i] = mixed[i] / 127.5 - 1.0
		# One height under everything, from the plain through the hills to the crest, with spurs running down from it.
		var spur := 1.0 - clampf(absf(spurs[i] / 127.5 - 1.0) * 1.7, 0.0, 1.0)
		var up := 1.0 / (1.0 + exp(-(m - 0.15) * 2.2))
		ridges[i] = spur
		rise[i] = up
		height_map[i] = up * (0.72 + 0.5 * spur) + clampf(hill[i] * 0.16, 0.0, 0.2) * (1.0 - up)
	for i in _clear.size():
		var round_it := _halves[i].x + 0.35
		_lower(wood, _clear[i], round_it)
		_lower(hill, _clear[i], round_it)
		_lower(fen, _clear[i], round_it - 0.2)
	for c in _yards:
		_lower(wood, c, 1.0)
		_lower(hill, c, 1.0)
		_lower(fen, c, 0.7)
	for c in world.fords:  # where the river may be crossed has to be found
		_lower(wood, Vector2(c) + Vector2(0.5, 0.9), 1.2)


## A clearing round a place: the field is no higher there than its distance to the rim allows.
func _lower(field: PackedFloat32Array, at: Vector2, radius: float) -> void:
	var w := width * FINE
	for y in range(maxi(0, int((at.y - radius) * FINE)), mini(height * FINE, int((at.y + radius) * FINE) + 1)):
		for x in range(maxi(0, int((at.x - radius) * FINE)), mini(w, int((at.x + radius) * FINE) + 1)):
			var d := Vector2((x + 0.5) / FINE - at.x, ((y + 0.5) / FINE - at.y) * 1.25).length() - radius
			field[y * w + x] = minf(field[y * w + x], d)


func _find_ways() -> void:
	river.resize(width * height * WAY_FINE * WAY_FINE)
	river.fill(-WAY_REACH)
	road = river.duplicate()
	track = river.duplicate()
	for line in world.river_lines:
		var curve := smooth_line(line)
		for i in curve.size() - 1:
			# A spring is a thread; it is a river five tiles on.
			_draw_way(river, curve[i] / T, curve[i + 1] / T, RIVER_HALF * clampf(0.45 + i / 60.0, 0.45, 1.0))
	for line in world.track_lines:
		var curve := smooth_line(line)
		for i in curve.size() - 1:
			_draw_way(road, curve[i] / T, curve[i + 1] / T, TRACK_HALF)
			_draw_way(track, curve[i] / T, curve[i + 1] / T, TRACK_HALF)
	for line in world.road_lines:
		var curve := smooth_line(line)
		for i in curve.size() - 1:
			_draw_way(road, curve[i] / T, curve[i + 1] / T, ROAD_HALF)


func _draw_way(field: PackedFloat32Array, a: Vector2, b: Vector2, half: float) -> void:
	var w := width * WAY_FINE
	var along := b - a
	var length := maxf(along.length_squared(), 0.0001)
	var reach := WAY_REACH + half
	for y in range(maxi(0, int((minf(a.y, b.y) - reach) * WAY_FINE)), mini(height * WAY_FINE, int((maxf(a.y, b.y) + reach) * WAY_FINE) + 1)):
		for x in range(maxi(0, int((minf(a.x, b.x) - reach) * WAY_FINE)), mini(w, int((maxf(a.x, b.x) + reach) * WAY_FINE) + 1)):
			var p := Vector2((x + 0.5) / WAY_FINE, (y + 0.5) / WAY_FINE)
			var d := half - p.distance_to(a + along * clampf((p - a).dot(along) / length, 0.0, 1.0))
			var i := y * w + x
			if d > field[i]:
				field[i] = d


## A path through cell centres (roads, tracks, rivers), as a smooth curve. The path finder moves in straight and diagonal steps, which
## makes staircases: averaging each point with its neighbours eases them into straight diagonals, then cutting every corner rounds the
## bends (Chaikin's method). The ends stay put, so roads still reach the settlements.
static func smooth_line(points: PackedVector2Array) -> PackedVector2Array:
	var line := points
	if line.size() < 3:
		return line
	for k in 3:
		var eased := PackedVector2Array([line[0]])
		for i in range(1, line.size() - 1):
			eased.append((line[i - 1] + line[i] * 2.0 + line[i + 1]) / 4.0)
		eased.append(line[line.size() - 1])
		line = eased
	var cut := PackedVector2Array([line[0]])
	for i in line.size() - 1:
		cut.append(line[i].lerp(line[i + 1], 0.25))
		cut.append(line[i].lerp(line[i + 1], 0.75))
	cut.append(line[line.size() - 1])
	return cut


## A field where one stands (in tiles; beyond the map, what its edge says).
func _at(field: PackedFloat32Array, x: float, y: float) -> float:
	return field[clampi(int(y * FINE), 0, height * FINE - 1) * width * FINE + clampi(int(x * FINE), 0, width * FINE - 1)]


func _way(field: PackedFloat32Array, x: float, y: float) -> float:
	return field[clampi(int(y * WAY_FINE), 0, height * WAY_FINE - 1) * width * WAY_FINE + clampi(int(x * WAY_FINE), 0, width * WAY_FINE - 1)]


## The land here, a little ragged at its borders, so two lands' pieces mix there.
func _land(x: float, y: float) -> int:
	var cx := clampi(int(x + rng.randfn(0.0, 0.5)), 0, width - 1)
	var cy := clampi(int(y + rng.randfn(0.0, 0.5)), 0, height - 1)
	return lands[cy * width + cx]


# ------------------------------------------------------------------ what stands where

## A place (in tiles) on a whole pixel. Every foot is put there before it is asked whether it may stand: a rounding afterwards could
## carry it over the edge of a lake.
static func _px(tiles: float) -> float:
	return roundf(tiles * T) / T


func _pick(land: int, name: String) -> Rect2:
	var all := part(land, name)
	return all[rng.randi() % all.size()] if not all.is_empty() else Rect2()


## `flat`: lies on the ground, so whatever stands in front of its back edge is drawn over it.
func _put(kind: String, place: Rect2, x: float, y: float, dark: float, light := 1.0, mirror := false, flat := false) -> void:
	feet.append(Vector2(roundf(x * T), roundf(y * T)))
	rects.append(place)
	shadows.append(dark)
	lights.append(light)
	mirrored.append(1 if mirror else 0)
	kinds.append(kind)
	_sort.append(y * T - (place.size.y if flat else 0.0))


## Whether a mountain this big may stand with its foot here: its body lies over the mountains' own ground, and hides no way, no lake and no place.
func _may_rise(place: Rect2, x: float, y: float, lean: float) -> bool:
	var w := place.size.x / T
	var h := place.size.y / T
	if _at(lake, x, y) > -0.1 or _way(river, x, y) > -0.12 or _way(road, x, y) > -0.12:
		return false
	for up: float in [0.12, 0.45, 0.8]:
		var half: float = w * (0.42 if up < 0.3 else (0.30 if up < 0.6 else 0.12))
		for side: float in [-1.0, 0.0, 1.0]:
			var px := x + side * half
			var py := y - up * h
			if py < -0.5:
				continue  # above the map's edge
			if _at(mount, px, py) < lean or _at(lake, px, py) > -0.1 or _way(river, px, py) > -0.12 or _way(road, px, py) > -0.12:
				return false
	# Nor does it stand before a settlement.
	for i in _clear.size():
		if absf(x - _clear[i].x) < _halves[i].x + w * 0.42 and y > _clear[i].y - 0.2 and y - h < _clear[i].y + _halves[i].y:
			return false
	return true


## Whether a piece this high with its foot here would hide a great mountain: before one stands only what reaches no higher than its knees.
func _before_throne(x: float, y: float, h: float) -> bool:
	for k in _thrones:
		if absf(x - k.x) < 1.9 and y - k.y > -0.3 and y - k.y < h - 0.75:
			return true
	return false


## Keeps things apart: `taken` holds what stands (by squares of `cell` tiles) with its share of the ground.
func _free(taken: Dictionary, cell: float, x: float, y: float, r: float, squash: float) -> bool:
	var cx := floori(x / cell)
	var cy := floori(y / cell)
	for j in range(-1, 2):
		for i in range(-1, 2):
			for o: Vector3 in taken.get(Vector2i(cx + i, cy + j), []):
				var gap := (r + o.z) / 2.0
				if absf(x - o.x) < gap and absf(y - o.y) < gap * squash:
					return false
	return true


func _take(taken: Dictionary, cell: float, x: float, y: float, r: float) -> void:
	var key := Vector2i(floori(x / cell), floori(y / cell))
	if not taken.has(key):
		taken[key] = []
	taken[key].append(Vector3(x, y, r))


## The tiles where a field reaches at least `least` in the middle, in no order.
func _tiles_where(field: PackedFloat32Array, least: float, most := INF) -> PackedVector2Array:
	var out := PackedVector2Array()
	for y in height:
		for x in width:
			var v := _at(field, x + 0.5, y + 0.5)
			if v >= least and v <= most:
				out.append(Vector2(x, y))
	for i in range(out.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t := out[i]
		out[i] = out[j]
		out[j] = t
	return out


## A range is one family of rock, set so close that each stands on the last one's shoulder: the great ones first, where there is room for
## them, then whole stretches, peaks, and crags down to the rim. (Rock is never mirrored: it is lit from the left.)
func _raise_mountains() -> void:
	var inner := _tiles_where(mount, 0.6)
	for c in inner:
		var x := _px(c.x + rng.randf())
		var y := _px(c.y + rng.randf() + 0.6)
		var land := _land(x, y)
		var place := _pick(land, "giant")
		if place.size.x > 0.0 and _far_from_thrones(x, y, 4.6) and _may_rise(place, x, y, 0.0):
			_thrones.append(Vector2(x, y))
			_put("giant", place, x, y, 0.12)
	var great := _thrones.duplicate()
	for c in inner:
		var x := _px(c.x + rng.randf())
		var y := _px(c.y + rng.randf() + 0.4)
		var place := _pick(_land(x, y), "range")
		var near := false
		for k in great:
			near = near or (absf(x - k.x) < 5.2 and absf(y - k.y) < 1.5)
		if place.size.x > 0.0 and not near and _may_rise(place, x, y, -0.1):
			great.append(Vector2(x, y))
			_put("range", place, x, y, 0.12)
	var taken := {}
	var tiles := _tiles_where(mount, -0.4)
	_climb(tiles, 10, "peak", 0.46, 0.46, 0.15, -0.25, taken)
	_climb(tiles, 4, "furred", 0.60, 0.50, -0.2, -0.45, taken)
	_climb(tiles, 22, "low", 0.44, 0.44, -0.15, -0.55, taken)
	# The rim runs out in slopes that are half mountain and half plain, in stones, and in the firs that climb between them.
	var rim := _tiles_where(mount, -1.3, 0.4)
	var strewn := {}
	for c in rim:
		for k in 4:
			var x := _px(c.x + rng.randf())
			var y := _px(c.y + rng.randf())
			var v := _at(mount, x, y)
			if v > 0.35 or v < -0.95 or not _open(x, y, 0.35):
				continue
			var what := "slope" if v > -0.35 and k < 2 else ("stone" if rng.randf() < 1.1 + v else "fir_small")
			if what == "fir_small" and _at(blend, x, y) > 0.35:
				continue
			var land := _land(x, y)
			var place := _pick(land, what)
			var r := place.size.x / T * (0.7 if what == "slope" else 1.0)
			if place.size.x > 0.0 and _free(strewn, 3.0, x, y, r, 0.6) and (what != "slope" or not _hides_way(place, x, y)):
				_take(strewn, 3.0, x, y, r)
				_put(what, place, x, y, 0.16 if what != "fir_small" else 0.24, 1.0 if what != "fir_small" else 1.1, what == "fir_small" and rng.randf() < 0.5)


func _far_from_thrones(x: float, y: float, gap: float) -> bool:
	for k in _thrones:
		if Vector2(x - k.x, (y - k.y) * 1.5).length() < gap:
			return false
	return true


func _climb(tiles: PackedVector2Array, tries: int, what: String, gap: float, squash: float, least: float, lean: float, taken: Dictionary) -> void:
	for k in tries:
		for c in tiles:
			var x := _px(c.x + rng.randf())
			var y := _px(c.y + rng.randf() + 0.25)
			var v := _at(mount, x, y - 0.3)
			if v < least or (what == "furred" and (v > 1.0 or _at(blend, x, y) < -0.1)):
				continue
			var place := _pick(_land(x, y), what)
			var r := place.size.x / T * gap
			if place.size.x <= 0.0 or _before_throne(x, y, place.size.y / T) or not _free(taken, 3.0, x, y, r, squash) or not _may_rise(place, x, y, lean):
				continue
			_take(taken, 3.0, x, y, r)
			_put(what, place, x, y, 0.14)


## Whether one may build here at all: no water, no road, no settlement, by at least `gap` tiles.
func _open(x: float, y: float, gap: float) -> bool:
	if _at(lake, x, y) > -gap or _way(river, x, y) > -gap or _way(road, x, y) > -gap:
		return false
	return _off_places(x, y)


func _hides_way(place: Rect2, x: float, y: float) -> bool:
	for up: float in [0.0, 0.5, 0.9]:
		for side: float in [-0.35, 0.0, 0.35]:
			var px := x + side * place.size.x / T
			var py := y - up * place.size.y / T
			if _way(road, px, py) > -0.05 or _way(river, px, py) > -0.05 or _at(lake, px, py) > -0.05:
				return true
	return false


func _lay_hills() -> void:
	var taken := {}
	var tiles := _tiles_where(hill, -0.45)
	for k in 14:
		for c in tiles:
			var x := _px(c.x + rng.randf())
			var y := _px(c.y + rng.randf() + 0.3)
			if _at(hill, x, y - 0.25) < -0.02 or _at(mount, x, y) > -0.05 or not _open(x, y, 0.25):
				continue
			var place := _pick(_land(x, y), "hill")
			var r := place.size.x / T * 0.60
			if not _free(taken, 3.0, x, y, r, 0.48) or _hides_way(place, x, y):
				continue
			_take(taken, 3.0, x, y, r)
			_put("hill", place, x, y, 0.08, 0.93 + 0.05 * _at(blend, x, y) + rng.randf_range(-0.03, 0.03))


## Tree by tree, close enough to close the crowns inside, thinning to bushes and small ones at the rim. A road through a wood runs in the
## open between the trees, its near edge under the crowns of those that stand before it.
func _grow_woods() -> void:
	var y := 0.0
	var row := 0
	while y < height + 0.4:
		y += 0.27
		row += 1
		var x := -0.2 + 0.24 * (row % 2)
		while x < width + 0.2:
			x += 0.48
			if _at(wood, x, y) < -0.35:
				continue
			var tx := _px(x + rng.randf_range(-0.2, 0.2))
			var ty := _px(y + rng.randf_range(-0.12, 0.12))
			var v := _at(wood, tx, ty)
			if v < -0.1 or (v < 0.25 and rng.randf() < 0.35) or _way(road, tx, ty - 0.1) > -0.14 or _way(river, tx, ty) > -0.12 or _way(river, tx, ty - 0.6) > -0.05 or _at(lake, tx, ty) > -0.1:
				continue  # (a river is never lost behind the crowns before it: it must be seen where it bars the way)
			var land := _land(tx, ty)
			if land == WorldState.Region.DESERT and rng.randf() < 0.35:
				continue
			var broad := _at(blend, tx, ty) > 0.1 + rng.randfn(0.0, 0.18)
			var small := v < 0.3
			var place := _pick(land, ("broad" if broad else "fir") + ("_small" if small else ""))
			var light := (1.12 if land != WorldState.Region.NORTH else 1.0) + 0.10 * _at(blend, tx * 0.7 + 9.0, ty) + rng.randf_range(-0.07, 0.07)
			_put("tree", place, tx, ty, 0.30 if small else 0.16, light, rng.randf() < 0.5)


## Swamps: reeds and tussocks close together, drowned trees in drifts among them, and now and then what somebody left there; reeds run out
## a little over the rim and along the nearest shore. The black water shows between them.
func _fill_fens() -> void:
	var taken := {}
	var tiles := _tiles_where(fen, -0.6)
	for k in 9:
		for c in tiles:
			var x := _px(c.x + rng.randf())
			var y := _px(c.y + rng.randf())
			var v := _at(fen, x, y)
			if v < -0.35 or (v < 0.0 and rng.randf() < 0.6) or not _open(x, y, 0.16) or _at(mount, x, y) > -0.2:
				continue
			var land := _land(x, y)
			var what := "fen"
			if v > 0.05 and _at(blend, x * 1.7 + 5.0, y * 1.7) + rng.randfn(0.0, 0.25) > 0.12:
				what = "fen_tree"
			elif v > 0.2 and rng.randf() < 0.07:
				what = "fen_mark"
			var place := _pick(land, what)
			var r := place.size.x / T * (0.74 if what == "fen_tree" else 1.0)
			if place.size.x <= 0.0 or not _free(taken, 2.0, x, y, r, 0.62) or _way(river, x, y - 0.5) > -0.05 or _way(road, x, y - 0.4) > -0.05:
				continue
			_take(taken, 2.0, x, y, r)
			_put(what, place, x, y, 0.2, 1.06 if land != WorldState.Region.NORTH else 1.0, rng.randf() < 0.5)


## Along lakes and rivers: reeds and rushes in drifts, boulders and shingle where the shore is bare, lilies and stones in the shallows, and now
## and then a leaning alder, a boat drawn up, a torn net. Never at a ford or a bridge, nor where a settlement meets its water.
func _dress_shores() -> void:
	var taken := {}
	var crossings: Array = world.fords.keys() + world.bridges.keys()
	var near := {}  # tiles where nothing may hide the crossing
	for c: Vector2i in crossings:
		for y in range(-1, 2):
			for x in range(-1, 2):
				near[c + Vector2i(x, y)] = true
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			var edge := _at(lake, x + 0.5, y + 0.5)
			var wet := world.river.has(c)
			if near.has(c) or not (wet or (edge > -1.0 and edge < 1.3)):
				continue
			for k in 7:
				var px := _px(x + rng.randf())
				var py := _px(y + rng.randf())
				var l := _at(lake, px, py)
				var r := _way(river, px, py)
				var drift := _at(blend, px * 2.3 + 3.0, py * 2.3)  # reedy shores and bare ones
				var what := ""
				if l > 0.10 and l < 0.55:
					what = "shallow" if drift > -0.05 and rng.randf() < 0.5 else ""
				elif r < -0.04 and ((l > -0.24 and l < -0.03) or (l <= -0.24 and r > -0.20)):
					what = "bank" if rng.randf() < (0.75 if drift > -0.1 else 0.28) else ("shore_mark" if l > -0.24 and rng.randf() < 0.05 else "")
				if what == "" or _way(road, px, py) > -0.2 or _way(road, px, py - 0.5) > -0.05 or _at(mount, px, py) > -0.3 or not _off_places(px, py):
					continue
				# What stands before a river must not hide it.
				if r > -0.4 and what != "shallow" and _way(river, px, py - 0.35) > 0.0:
					continue
				var place := _pick(_land(px, py), what)
				var room := place.size.x / T * (0.85 if drift > 0.1 else 1.5)
				if place.size.x <= 0.0 or not _free(taken, 2.0, px, py, room, 0.55):
					continue
				_take(taken, 2.0, px, py, room)
				_put(what, place, px, py, 0.0 if what == "shallow" else 0.16, 1.05, rng.randf() < 0.5)


## Clear of the settlements and of what stands round them.
func _off_places(x: float, y: float) -> bool:
	for i in _clear.size():
		var half := _halves[i]
		if absf(x - _clear[i].x) < half.x + 0.2 and y > _clear[i].y - half.y and y < _clear[i].y + half.y + 0.5:
			return false
	for c in _yards:
		if Vector2(x - c.x, (y - c.y - 0.2) * 1.3).length() < 0.9:
			return false
	return true


## The roads' verges: every so often a milestone, a shrine, a cairn or whatever the land puts up for those who pass, just off the road; between
## them stones and tufts.
const VERGE_EVERY := Vector2(7.0, 12.0)  # tiles from one to the next


func _line_roads() -> void:
	var taken := {}
	for line in world.road_lines:
		var curve := smooth_line(line)
		var next := rng.randf_range(2.0, VERGE_EVERY.y)
		var walked := 0.0
		for i in curve.size() - 1:
			var a := curve[i] / T
			var b := curve[i + 1] / T
			walked += a.distance_to(b)
			var side := (b - a).orthogonal().normalized() * (1.0 if rng.randf() < 0.5 else -1.0)
			var big := walked >= next
			if not big and rng.randf() > 0.10:
				continue
			var off := rng.randf_range(0.50, 0.62) if big else rng.randf_range(0.36, 0.5)
			var at := Vector2(_px(a.x + side.x * off), _px(a.y + side.y * off + (0.12 if side.y > 0.0 else 0.0)))
			if at.x < 0.3 or at.y < 0.6 or at.x > width - 0.3 or at.y > height - 0.1 or not _off_places(at.x, at.y) or _at(lake, at.x, at.y) > -0.2 \
					or _way(river, at.x, at.y) > -0.25 or _way(road, at.x, at.y) > -0.06 or _at(wood, at.x, at.y) > -0.05 or _at(hill, at.x, at.y) > 0.1 or _at(fen, at.x, at.y) > -0.1:
				continue
			var what := "verge" if big else ("stone" if rng.randf() < 0.35 else "small")
			var place := _pick(_land(at.x, at.y), what)
			# Nothing tall stands on the near side with the road behind it.
			if place.size.x <= 0.0 or not _free(taken, 3.0, at.x, at.y, 1.6 if big else 0.6, 0.9) or (what != "verge" and _way(road, at.x, at.y - place.size.y / T) > 0.05):
				continue
			_take(taken, 3.0, at.x, at.y, 1.6 if big else 0.6)
			_put(what, place, at.x, at.y, 0.24 if big else 0.14, 1.0)
			if big:
				walked = 0.0
				next = rng.randf_range(VERGE_EVERY.x, VERGE_EVERY.y)


## The open land has things on it, a few to a screen: trees by themselves, tufts and boulders, now and then what somebody left; and the
## tilled strips of the villages.
func _dress_open_land() -> void:
	var taken := {}
	for t in world.towns:
		if t.kind == "castle":
			continue
		var wanted := rng.randi_range(3, 5) if t.kind == "village" else rng.randi_range(4, 7)
		for k in 40:
			if wanted <= 0:
				break
			var at := Vector2(t.cell) + Vector2(0.5, 0.9) + Vector2.from_angle(rng.randf() * TAU) * Vector2(rng.randf_range(1.7, 3.2), rng.randf_range(1.4, 2.6))
			var place := _pick(_land(at.x, at.y), "field")
			if place.size.x <= 0.0 or not _bare(at.x, at.y, 0.30) or not _bare(at.x, at.y - 0.8, 0.15) or _hides_way(place, at.x, at.y) or not _free(taken, 3.0, at.x, at.y, 1.25, 0.75):
				continue
			_take(taken, 3.0, at.x, at.y, 1.25)
			_put("field", place, at.x, at.y, 0.0, 0.92, false, true)
			wanted -= 1
	for y in height:
		for x in width:
			if world.terrain[y * width + x] != WorldState.Terrain.GRASS:
				continue
			_dress(x, y, "mark", 0.022, 3.0, 0.24, taken)
			_dress(x, y, "lone", 0.17, 1.2, 0.26, taken)
			_dress(x, y, "small", 0.42, 0.9, 0.14, taken)


func _dress(cx: int, cy: int, what: String, chance: float, room: float, dark: float, taken: Dictionary) -> void:
	if rng.randf() >= chance:
		return
	var x := _px(cx + rng.randf())
	var y := _px(cy + rng.randf())
	if not _bare(x, y, 0.30) or not _free(taken, 3.0, x, y, room, 0.8):
		return
	var place := _pick(_land(x, y), what)
	if place.size.x <= 0.0:
		return
	_take(taken, 3.0, x, y, room)
	_put(what, place, x, y, dark, 0.98, what == "lone" and rng.randf() < 0.5)


## Open land, with nothing of another kind within `gap` tiles.
func _bare(x: float, y: float, gap: float) -> bool:
	return x > 0.2 and y > 0.5 and x < width - 0.2 and y < height and _at(mount, x, y) < -gap and _at(wood, x, y) < -gap and _at(hill, x, y) < -gap * 0.5 and _at(fen, x, y) < -gap and _open(x, y, gap)


## From the back to the front.
func _put_in_order() -> void:
	var order := PackedInt64Array()
	order.resize(_sort.size())
	for i in _sort.size():
		order[i] = (int(_sort[i] * 8.0 + 100000.0) << 24) | i
	order.sort()
	var f := feet
	var p := rects
	var s := shadows
	var l := lights
	var m := mirrored
	var k := kinds
	feet = PackedVector2Array()
	rects = []
	shadows = PackedFloat32Array()
	lights = PackedFloat32Array()
	mirrored = PackedByteArray()
	kinds = PackedStringArray()
	for key in order:
		var i := key & 0xFFFFFF
		feet.append(f[i])
		rects.append(p[i])
		shadows.append(s[i])
		lights.append(l[i])
		mirrored.append(m[i])
		kinds.append(k[i])
	_sort = PackedFloat32Array()


# ------------------------------------------------------------------ drawing

## The fields as pictures for the shaders: the land's, made once, and today's snow.
func _maps() -> Dictionary:
	if _land_maps.is_empty():
		_land_maps = _draw_maps()
	var maps := _land_maps.duplicate()
	var cover := PackedByteArray()
	cover.resize(width * height)
	if world.snow_cover > 0.0:
		for y in height:
			for x in width:
				var c := Vector2i(x, y)
				cover[y * width + x] = 255 if world.snowed(c) or world.climate_at(c) == WorldState.Climate.SNOW else 0
	maps["winter"] = _texture(width, height, Image.FORMAT_R8, cover)
	maps["river_ice"] = world.season == Seasons.Season.WINTER
	return maps


func _draw_maps() -> Dictionary:
	var w := width * FINE
	var h := height * FINE
	var four := PackedFloat32Array()
	var light := PackedFloat32Array()
	four.resize(w * h * 4)
	light.resize(w * h * 4)
	# The height without its small bumps: shrunk to a sample and a half a tile, and made smooth again.
	var soft := Image.create_from_data(w, h, false, Image.FORMAT_RF, height_map.to_byte_array())
	soft.resize(width * 3 / 2, height * 3 / 2, Image.INTERPOLATE_LANCZOS)
	soft.resize(w, h, Image.INTERPOLATE_CUBIC)
	var heights := soft.get_data().to_float32_array()
	for i in w * h:
		var j := i * 4
		four[j] = mount[i]
		four[j + 1] = wood[i]
		four[j + 2] = lake[i]
		four[j + 3] = hill[i]
		light[j] = heights[i]
		light[j + 1] = ridges[i]
		light[j + 2] = rise[i]
		light[j + 3] = blend[i]
	var paths := PackedFloat32Array()
	paths.resize(river.size() * 3)
	for i in river.size():
		paths[i * 3] = river[i]
		paths[i * 3 + 1] = road[i]
		paths[i * 3 + 2] = track[i]
	var noise := FastNoiseLite.new()
	noise.seed = 11
	noise.frequency = 0.03
	noise.fractal_octaves = 4
	return {
		"map_size": Vector2(width, height) * T,
		"fields": _texture(w, h, Image.FORMAT_RGBAF, four.to_byte_array()),
		"relief": _texture(w, h, Image.FORMAT_RGBAF, light.to_byte_array()),
		"fens": _texture(w, h, Image.FORMAT_RF, fen.to_byte_array()),
		"ways": _texture(width * WAY_FINE, height * WAY_FINE, Image.FORMAT_RGBF, paths.to_byte_array()),
		"lands": _texture(width, height, Image.FORMAT_R8, lands),
		"cloud": ImageTexture.create_from_image(noise.get_seamless_image(256, 256)),
		"grounds": load(DIR + "grounds.png"),
	}


static func _texture(w: int, h: int, format: int, data: PackedByteArray) -> ImageTexture:
	return ImageTexture.create_from_image(Image.create_from_data(w, h, false, format, data))


## Whether a piece stands where a lair has been trampled clear.
func in_clearing(i: int) -> bool:
	for l in world.lairs:
		var c := (Vector2(l.cell) + Vector2(0.5, 0.5)) * T
		var d := feet[i] - c
		if absf(d.x) < 34.0 and d.y > -22.0 and d.y < 22.0 + rects[i].size.y * 0.6:
			return true
	return false


func _draw_pieces(on: Node2D) -> void:
	# Only what stands near a lair has to be asked.
	var trampled := {}
	for l in world.lairs:
		for y in range(-2, 4):
			for x in range(-2, 3):
				trampled[l.cell + Vector2i(x, y)] = true
	var guests := SettlementArt.guests(self, Game.day())  # step 41g: among the land's own, by where their feet stand
	var g := 0
	for i in feet.size():
		var foot := feet[i]
		while g < guests.size() and guests[g][0].y <= foot.y:
			_draw_guest(on, guests[g])
			g += 1
		if not trampled.is_empty() and trampled.has(Vector2i(foot / T)) and in_clearing(i):
			continue
		if kinds[i] == "shallow" and world.snowed(Vector2i(foot / T)):
			continue  # under the ice
		_draw_piece(on, sheet(), rects[i], foot, rects[i].size, shadows[i], lights[i], mirrored[i] == 1)
	while g < guests.size():
		_draw_guest(on, guests[g])
		g += 1


func _draw_guest(on: Node2D, guest: Array) -> void:
	var own: Texture2D = guest[2]
	var place: Rect2 = guest[1]
	_draw_piece(on, own if own != null else sheet(), Rect2(Vector2.ZERO, place.size) if own != null else place, guest[0], place.size, guest[3], guest[4])


func _draw_piece(on: Node2D, texture: Texture2D, place: Rect2, foot: Vector2, size: Vector2, dark: float, light: float, mirror := false) -> void:
	var left := foot.x - floorf(size.x / 2.0)
	var turned := Vector2(-size.x if mirror else size.x, size.y)
	if dark > 0.0:  # along the ground to the right of it, half as long as it is high
		on.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-0.5, 0.3333), Vector2(left + 1.0, foot.y)))
		on.draw_texture_rect_region(texture, Rect2(Vector2(0, -size.y), turned), place, Color(0, 0, 0, dark))
		on.draw_set_transform_matrix(Transform2D.IDENTITY)
	on.draw_texture_rect_region(texture, Rect2(Vector2(left, foot.y - size.y), turned), place, Color(light, light, light))
