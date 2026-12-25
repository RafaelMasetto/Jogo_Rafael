class_name BattleGrid
extends Node2D
## Square grid of the battlefield: terrain, obstacles, paths and highlights.
##
## All the "tile" math lives here. If we ever want a hex grid,
## this is the file that changes (neighbors, distance and drawing).

const TILE := 64
const DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
## Separate lanes (sharing no tile) a generated field always has from one deployment edge to the other.
const MIN_LANES := 3

var width := 0
var height := 0
var blocked := {}     # Vector2i -> true (tiles nobody can step on)
var obstacles := {}   # Vector2i -> "tree" | "rock" | "fence" | "hut" | "crates" (the last three at a settlement)
var terrain := {}     # Vector2i -> "grass" | "flowers" | "road" | "water" and "mud" (a bog's)
## Step 41d: a bog's mud: a step onto it costs a second tile's AP, to everybody but flyers (Mechanics.slow_cells).
var mud := {}
## "temperate", "snow" or "desert" (the colours of the ground and obstacles).
var climate := "temperate"

var _tile_tex := {}
var _move_cells: Array = []
var _attack_cells: Array = []
var _path_cells: Array = []
## Path tiles where the step leaves the enemy zone of control (orange dots).
var _risky_cells: Array = []
## Blue tiles next to enemies: leaving them provokes a free attack (amber border).
var _zoc_cells: Dictionary = {}
## Tiles the enemies can strike next turn (a red tint while Alt is held; see Battle.enemy_reach_cells).
var _threat_cells: Dictionary = {}
## Step 18b: the tiles a picked Rain of arrows would fall on, round the one under the mouse.
var _area_cells: Array = []
var _active_cell := Vector2i(-1, -1)
var _hover_cell := Vector2i(-1, -1)


## Generates a random map with trees and rocks (and a road on the "field").
## kind: "field", "forest", "hills", "bog" (step 41d: pools nobody stands in, mud, a few drowned trees), "lair" (the most crowded) or "settlement" (fighting at a settlement's
## walls: fences, huts and stacked crates, a track through it) — changes the amount and kind of obstacles.
## climate: "temperate", "snow" or "desert" — changes the ground and obstacle colours.
## faction: at a lair, whose it is (GameData.FACTIONS), for the painted pieces it leaves about (field_set).
## Each side's front and back columns stay clear for deploying the troops (deploy_columns).
## The numbers of obstacles below were set on the old 12 by 8 board, whose 8 middle columns took them; a bigger board
## takes as many more as it has room for (obstacle_scale), so the ground is as crowded as it was.
func generate(rng: RandomNumberGenerator, w: int, h: int, kind: String = "field", new_climate: String = "temperate",
		faction: String = "") -> void:
	width = w
	height = h
	climate = new_climate
	var min_obstacles := 6
	var max_obstacles := 10
	var tree_chance := 0.55
	if kind == "forest":
		min_obstacles = 13
		max_obstacles = 17
		tree_chance = 0.9
	elif kind == "hills":
		min_obstacles = 9
		max_obstacles = 13
		tree_chance = 0.2
	elif kind == "lair":
		# The ground around a lair: crowded with rocks and trees, few open lanes.
		min_obstacles = 14
		max_obstacles = 18
		tree_chance = 0.45
	elif kind == "settlement":
		min_obstacles = 11
		max_obstacles = 15
	elif kind == "bog":  # (besides the pools)
		min_obstacles = 4
		max_obstacles = 7
		tree_chance = 1.0

	mud.clear()
	if kind == "pit":
		_lay_pit(rng)
		return
	if kind == "kalinov":  # step 46a
		BattleBridge.lay(self, rng)
		return
	terrain.clear()
	for y in h:
		for x in w:
			terrain[Vector2i(x, y)] = "flowers" if rng.randf() < 0.12 else "grass"
	if kind == "field" or kind == "settlement":
		var road_y := rng.randi_range(2, h - 3)
		for x in w:
			terrain[Vector2i(x, road_y)] = "road"
			if x < w - 1 and rng.randf() < 0.3:
				road_y = clampi(road_y + (1 if rng.randf() < 0.5 else -1), 1, h - 2)
				terrain[Vector2i(x, road_y)] = "road"

	# A layout is kept when every free tile can be reached and MIN_LANES separate lanes cross the field: a wall with
	# a single gap let one enemy in the gap shut the melee out (a bug report, 2026-12-10). A field that keeps failing
	# gets fewer obstacles (one fewer every 10 tries), and an empty one if nothing works.
	var good := false
	var k := obstacle_scale(w, h)
	var clear := deploy_columns(w)
	var lanes := min_lanes(h)
	for attempt in 100:
		blocked.clear()
		obstacles.clear()
		if kind == "bog":
			_dig_pools(rng, maxi(0, roundi(rng.randi_range(POOLS.x, POOLS.y) * k) - int(attempt / 10.0)), clear)
		var pools := obstacles.size()
		var wanted := maxi(0, int(round(rng.randi_range(min_obstacles, max_obstacles) * k)) - int(attempt / 10.0 * k))
		var tries := 0
		while obstacles.size() - pools < wanted and tries < 500 * k:
			tries += 1
			var c := Vector2i(rng.randi_range(0, w - 1), rng.randi_range(0, h - 1))
			if blocked.has(c) or terrain[c] == "road" or clear.has(c.x):
				continue
			blocked[c] = true
			obstacles[c] = _settlement_obstacle(rng) if kind == "settlement" else ("tree" if rng.randf() < tree_chance else "rock")
		if _all_connected() and lanes_across(lanes) >= lanes:
			good = true
			break
	if not good:
		blocked.clear()
		obstacles.clear()
	if kind == "bog":
		for c in obstacles:
			if obstacles[c] == "pool":
				terrain[c] = "water"
		_spread_mud(rng, clear)

	_tile_tex.clear()
	for c in terrain:
		_tile_tex[c] = PixelArt.ground_texture(terrain[c], rng.randi_range(0, 3), climate)
	# The painted pieces get their own random numbers, seeded from the field's, so the battle's rolls stay the same.
	scatter_pieces(kind, rng.state, faction)
	queue_redraw()


## Step 41d: a bog's pools, how many on the old board and how many tiles each; and how much of the ground that is left is mud.
const POOLS := Vector2i(3, 4)
const POOL_TILES := Vector2i(2, 5)
const MUD_SHARE := 0.24


## Pools of a few tiles each, off the deploying columns: obstacles nobody stands in, over which everybody sees and shoots (see solid).
func _dig_pools(rng: RandomNumberGenerator, count: int, clear: Array) -> void:
	for i in count:
		var c := Vector2i(rng.randi_range(0, width - 1), rng.randi_range(0, height - 1))
		for k in rng.randi_range(POOL_TILES.x, POOL_TILES.y):
			if in_bounds(c) and not clear.has(c.x):
				blocked[c] = true
				obstacles[c] = "pool"
			c += DIRS[rng.randi() % DIRS.size()]


## Mud in patches: the pools' edges first, then runs of it here and there. The deploying columns stay dry, so no side begins stuck.
func _spread_mud(rng: RandomNumberGenerator, clear: Array) -> void:
	var dry: Array = []
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			if not blocked.has(c) and not clear.has(x):
				dry.append(c)
	var wanted := roundi(dry.size() * MUD_SHARE)
	for c in dry:
		if mud.size() < wanted and DIRS.any(func(d): return obstacles.get(c + d, "") == "pool") and rng.randf() < 0.45:
			mud[c] = true
	for tries in 400:
		if mud.size() >= wanted or dry.is_empty():
			break
		var c: Vector2i = dry[rng.randi() % dry.size()]
		for k in rng.randi_range(2, 5):
			if mud.size() < wanted and in_bounds(c) and not blocked.has(c) and not clear.has(c.x):
				mud[c] = true
			c += DIRS[rng.randi() % DIRS.size()]
	for c in mud:
		terrain[c] = "mud"


## Is there something on this tile that stands in the way of a shot, a look or a man's back? (A pool is not.)
func solid(c: Vector2i) -> bool:
	return blocked.has(c) and not ["pool", "flames"].has(obstacles.get(c, ""))


## Step 42f: the fighting pit (BattlePit): a round floor of sand in the middle, PIT_RING tiles to its edge each way, a fence round it, and no way out of it.
const PIT_RING := Vector2i(5, 4)


## How far from the middle of the ring "c" is: up to 1 on its floor, more outside.
static func pit_depth(c: Vector2i, w: int, h: int) -> float:
	var d := Vector2(c - Vector2i(w / 2, h / 2)) / (Vector2(PIT_RING) + Vector2(0.5, 0.5))
	return d.length()


func _lay_pit(rng: RandomNumberGenerator) -> void:
	terrain.clear()
	blocked.clear()
	obstacles.clear()
	_tile_tex.clear()
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			var floor_here := pit_depth(c, width, height) <= 1.0
			terrain[c] = "sand" if floor_here else "road"
			_tile_tex[c] = PixelArt.ground_texture(terrain[c], rng.randi_range(0, 3), "desert" if floor_here else climate)
			if floor_here:
				continue
			blocked[c] = true
			for dx in [-1, 0, 1]:
				for dy in [-1, 0, 1]:
					if pit_depth(c + Vector2i(dx, dy), width, height) <= 1.0:
						obstacles[c] = "fence"
	pieces.clear()
	queue_redraw()


## Step 34-0 (the owner, 2026-12-19): on the bigger board the armies deploy nearer the middle, each three columns deep,
## their front lines DEPLOY_GAP tiles apart (they meet in the second or third round); behind them is room to flank, to
## fall back and to flee. On the old 12-wide board this gives the old columns (the edges).
const DEPLOY_GAP := 11


## Step 44b (the owner, 2026-12-23): the board grows with the battle: TILES_EACH tiles for each fighter on it at the start, both sides, three
## wide to two high, and never smaller than "least" (Battle.MAP_W by MAP_H, which sight, hiding and ambushes were tuned on) nor larger than MOST_TILES.
const TILES_EACH := 12.0
const MOST_TILES := Vector2i(72, 48)


static func size_for(fighters: int, least: Vector2i) -> Vector2i:
	if fighters * TILES_EACH <= least.x * least.y:
		return least
	var w := ceili(sqrt(fighters * TILES_EACH * 1.5) / 2.0) * 2
	return Vector2i(clampi(w, least.x, MOST_TILES.x), clampi(roundi(w / 3.0) * 2, least.y, MOST_TILES.y))


## The front column of the side on the left (the company's) or on the right (the enemy's), on a board "w" wide.
static func front_column(w: int, left: bool) -> int:
	var f := maxi(1, floori((w - 1 - DEPLOY_GAP) / 2.0))
	return f if left else w - 1 - f


## The columns kept clear of trees and rocks for deploying: each side's back and front (the reserve column, a step ahead,
## may have some).
static func deploy_columns(w: int) -> Array:
	var left := front_column(w, true)
	var right := front_column(w, false)
	return [left - 1, left, right, right + 1]


## How many times the old board's obstacles a board takes: its tiles out of the deploying columns against the old 12
## by 8 board's 64 (8 columns of 8).
static func obstacle_scale(w: int, h: int) -> float:
	return maxf(1.0, (w - 4) * h / 64.0)


## How many separate lanes must cross a board "h" tall: MIN_LANES on the old 8 rows, as many more on more.
static func min_lanes(h: int) -> int:
	return maxi(MIN_LANES, floori(MIN_LANES * h / 8.0))


# ------------------------------------------------------------------ painted pieces (step 16)

## Painted ground details that block nothing (ruts, puddles, stones, tufts, a fire ring, a cart wheel), drawn over
## the ground and under the obstacles and the people. Each is {"texture", "pos" (top-left on the board, screen
## px), "flip"}. Their pictures and kinds: assets/world/battle_pieces/ (tools/import_battle_pieces.gd).
var pieces: Array = []
const PIECES_DIR := "res://assets/world/battle_pieces/"
## Art pixels are drawn this big, like the ground tiles (32 art px on the 64 px tile).
const PIECE_SCALE := 2.0
## Chance of a road piece on each road tile; grass pieces per tile of the field; features per field.
const ROAD_PIECE_CHANCE := 0.45
const GRASS_PIECES_PER_TILE := 0.1
## Tries per grass piece wanted, before giving up on a crowded field.
const GRASS_TRIES := 4
const FEATURES := Vector2i(1, 2)
const LAIR_FEATURES := Vector2i(2, 4)
static var _piece_manifest := {}


## The pieces painted for a set: a climate ("temperate", "snow", "desert") or a field's own set ("forest", "hills",
## "settlement", "lair_<faction>"): name -> {"size": [w, h], "kind": "road" | "grass" | "feature" | "unused"}.
static func pieces_of(set_id: String) -> Dictionary:
	if _piece_manifest.is_empty() and FileAccess.file_exists(PIECES_DIR + "pieces.json"):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(PIECES_DIR + "pieces.json"))
		_piece_manifest = parsed if parsed is Dictionary else {}
	return _piece_manifest.get(set_id, {})


## The field's own set of pieces, scattered on top of the climate's (16c): the forest's branches and roots, the
## hills' scree, a settlement's litter, a lair's leavings by its faction. "" for an open field.
static func field_set(kind: String, faction: String = "") -> String:
	match kind:
		"forest", "hills", "settlement":
			return kind
		"lair":
			if faction == "":
				return ""
			return str(BORROWED_LAIR_SETS.get(faction, "lair_" + faction))
	return ""


## Step 29: a lair whose leavings are not drawn yet borrows another's (the gold-ant hill the wolf den's bones, the dead
## gold-diggers' and their camels') until PixelLab draws its own set.
const BORROWED_LAIR_SETS := {"ants": "lair_wolves", "birds": "lair_wolves", "drowned": "lair_undead"}


## Scatters the pieces over this field, from "seed" alone (same seed, same pieces): road pieces along the road,
## grass pieces off it, one or two features away from the deployment columns (two to four at a lair, its own). None covers
## a blocked tile. The field's own set (field_set) is mixed in, twice as likely as the climate's pieces.
## A climate with no pieces painted yet gets none.
func scatter_pieces(kind: String, seed: int, faction: String = "") -> void:
	pieces.clear()
	marks.clear()
	_marks_rng.seed = seed + 16  # the battle's marks (16d) get numbers of their own too
	var by_kind := {"road": [], "grass": [], "feature": []}  # "unused" pieces are left out
	var own := field_set(kind, faction)
	for set_id in [climate, own, own]:
		if set_id == "" or pieces_of(climate).is_empty():
			continue
		var available := pieces_of(set_id)
		var names := available.keys()
		names.sort()
		for name in names:
			if by_kind.has(str(available[name]["kind"])):
				by_kind[str(available[name]["kind"])].append([set_id, name])
	var prng := RandomNumberGenerator.new()
	prng.seed = seed
	var cells: Array = terrain.keys()
	cells.sort()
	for c in cells:
		if terrain[c] == "road" and prng.randf() < ROAD_PIECE_CHANCE:
			_place_piece(prng, by_kind["road"], c)
	var open: Array = cells.filter(func(c): return terrain[c] != "road" and not blocked.has(c) and not mud.has(c))
	if open.is_empty():
		return
	# The features first: they are the field's landmarks (a lair's leavings), and the grass pieces fill in around them.
	var clear := deploy_columns(width)
	var middle: Array = open.filter(func(c): return not clear.has(c.x) and c.x >= 1 and c.x <= width - 2)
	if not middle.is_empty():
		# A lair's features are its own leavings only (the climate's fire rings and cart wheels would crowd them out).
		var feature_list: Array = by_kind["feature"]
		if kind == "lair":
			var own_features := feature_list.filter(func(e): return e[0] == own)
			if not own_features.is_empty():
				feature_list = own_features
		var feature_range := LAIR_FEATURES if kind == "lair" else FEATURES
		# As many more on a bigger board as it has tiles (the counts are the old 12 by 8 board's).
		var features := int(round(prng.randi_range(feature_range.x, feature_range.y) * maxf(1.0, width * height / 96.0)))
		var done := 0
		for i in features * GRASS_TRIES:
			if done >= features:
				break
			if _place_piece(prng, feature_list, middle[prng.randi_range(0, middle.size() - 1)]):
				done += 1
	# Many tries land by a tree or a rock and are dropped, so keep trying (a few times over) until the share is placed.
	var wanted := int(round(width * height * GRASS_PIECES_PER_TILE))
	var placed := 0
	for i in wanted * GRASS_TRIES:
		if placed >= wanted:
			break
		if _place_piece(prng, by_kind["grass"], open[prng.randi_range(0, open.size() - 1)]):
			placed += 1


## One piece of the list ([set, name] pairs, at random) around the tile's centre, if it covers no blocked tile.
## True if placed.
func _place_piece(prng: RandomNumberGenerator, entries: Array, c: Vector2i) -> bool:
	if entries.is_empty():
		return false
	var entry: Array = entries[prng.randi_range(0, entries.size() - 1)]
	var set_id: String = entry[0]
	var name: String = entry[1]
	var info: Dictionary = pieces_of(set_id)[name]
	var size := Vector2(float(info["size"][0]), float(info["size"][1])) * PIECE_SCALE
	var centre := Vector2(c) * TILE + Vector2(TILE, TILE) / 2.0 + Vector2(prng.randf_range(-12, 12), prng.randf_range(-12, 12))
	var pos := (centre - size / 2.0).round()
	var flip := prng.randf() < 0.5
	var rect := Rect2(pos, size)
	if not Rect2(0, 0, width * TILE, height * TILE).encloses(rect):
		return false  # it would spill off the board
	for b in blocked:
		if rect.intersects(cell_rect(b)):
			return false
	for other in pieces:  # never one on top of another
		if rect.intersects(Rect2(other["pos"], other["texture"].get_size() * PIECE_SCALE)):
			return false
	var path := "%s%s/%s.png" % [PIECES_DIR, set_id, name]
	if not ResourceLoader.exists(path):
		return false
	pieces.append({"texture": load(path), "pos": pos, "flip": flip, "name": name, "set": set_id})
	return true

func _draw_pieces() -> void:
	for p in pieces:
		var tex: Texture2D = p["texture"]
		var size := tex.get_size() * PIECE_SCALE
		var pos: Vector2 = p["pos"]
		if p["flip"]:
			draw_set_transform(pos + Vector2(size.x, 0), 0.0, Vector2(-1, 1))
			draw_texture_rect(tex, Rect2(Vector2.ZERO, size), false)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_texture_rect(tex, Rect2(pos, size), false)


# ------------------------------------------------------------------ the battle's marks (step 16d)

## What the battle leaves on the ground, drawn over the painted pieces and under the people: blood spattered where
## blows land ({"kind": "blood", "cell", "drops": [[centre, radius], ...]}) and the weapons the fallen dropped
## ({"kind": "weapon", "cell", "texture", "pos", "rot", "scale", "flip"}). Their own random numbers (seeded with the
## pieces), so the battle's rolls stay the same.
var marks: Array = []
var _marks_rng := RandomNumberGenerator.new()
const BLOOD_MARK := Color(0.4, 0.04, 0.04, 0.75)
## Spatters on one tile at most, and on the whole field: past that the ground is red enough.
const BLOOD_PER_CELL := 4
const BLOOD_MAX := 90
## Dropped weapons lie darkened a little, like the bodies.
const DROPPED_TINT := Color(0.8, 0.78, 0.76)


## A spatter of blood on the tile (a few drops thrown one way; more and bigger after a heavy blow). None on a
## blocked tile (a flyer perched on a rock) or past the caps.
func add_blood(c: Vector2i, heavy := false) -> void:
	if blocked.has(c) or not terrain.has(c) or _count_marks("blood") >= BLOOD_MAX:
		return
	if marks.filter(func(m): return m["kind"] == "blood" and m["cell"] == c).size() >= BLOOD_PER_CELL:
		return
	var r := _marks_rng
	var centre := cell_rect(c).get_center() + Vector2(r.randf_range(-16, 16), r.randf_range(-8, 18))
	var throw := Vector2.RIGHT.rotated(r.randf() * TAU)
	var drops: Array = [[centre.round(), r.randf_range(3.0, 5.0) * (1.4 if heavy else 1.0)]]
	for i in r.randi_range(4, 6) + (3 if heavy else 0):
		var along := r.randf_range(2.0, 18.0 if heavy else 13.0)
		var at := centre + throw * along + throw.orthogonal() * r.randf_range(-4.0, 4.0)
		drops.append([at.round(), maxf(1.0, r.randf_range(1.0, 3.2) * (1.0 - along / 26.0))])
	marks.append({"kind": "blood", "cell": c, "drops": drops})
	queue_redraw()


## The fallen's weapon on the ground beside them, a little ahead of where they faced ("facing": +1 or -1), at the
## figure's own pixel scale, turned at random.
func add_dropped(c: Vector2i, tex: Texture2D, art_scale: float, facing: float) -> void:
	if tex == null:
		return
	var r := _marks_rng
	var pos := cell_rect(c).get_center() + Vector2(facing * r.randf_range(10, 18), r.randf_range(4, 16))
	marks.append({"kind": "weapon", "cell": c, "texture": tex, "pos": pos.round(),
		"rot": r.randf_range(-PI, PI), "scale": art_scale, "flip": r.randf() < 0.5})
	queue_redraw()


## Step 43a: a dog took the weapon that lay on "c".
func take_dropped(c: Vector2i) -> void:
	for m in marks:
		if m["kind"] == "weapon" and m["cell"] == c:
			marks.erase(m)
			queue_redraw()
			return


## Step 18g-2: the snares set on the field: tile -> the team (GameData.TEAM_*) that set it.
var snares := {}


func set_snare(c: Vector2i, team: int) -> void:
	snares[c] = team
	queue_redraw()


func clear_snare(c: Vector2i) -> void:
	snares.erase(c)
	queue_redraw()


## A loop of cord on the ground, with its peg: pale for the company's, reddish for the enemy's.
func _draw_snares() -> void:
	for c in snares:
		var at := cell_rect(c).get_center() + Vector2(0, 10)
		var cord := Color(0.86, 0.78, 0.55) if snares[c] == GameData.TEAM_PLAYER else Color(0.9, 0.45, 0.35)
		draw_set_transform(at, 0.0, Vector2(1.0, 0.5))
		draw_arc(Vector2.ZERO, 15.0, 0.0, TAU, 24, Color(0.1, 0.07, 0.05, 0.85), 5.0)
		draw_arc(Vector2.ZERO, 15.0, 0.0, TAU, 24, cord, 2.5)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_line(at + Vector2(15, 0), at + Vector2(22, -12), Color(0.1, 0.07, 0.05, 0.85), 5.0)
		draw_line(at + Vector2(15, 0), at + Vector2(22, -12), cord, 2.5)


## Step 38g: the banners of bones planted on the field: tile -> the team whose it is.
var banners := {}


func set_banner(c: Vector2i, team: int) -> void:
	banners[c] = team
	queue_redraw()


func clear_banner(c: Vector2i) -> void:
	banners.erase(c)
	queue_redraw()


## A pole with a skull on it, a crossbar of long bones and a torn red rag.
func _draw_banners() -> void:
	var dark := Color(0.1, 0.07, 0.05, 0.9)
	var bone := Color(0.86, 0.8, 0.64)
	for c in banners:
		var foot := cell_rect(c).get_center() + Vector2(0, 22)
		var top := foot + Vector2(0, -58)
		draw_line(foot, top, dark, 8.0)
		draw_line(foot, top, Color(0.42, 0.29, 0.18), 4.0)
		draw_colored_polygon(PackedVector2Array([top + Vector2(-15, 14), top + Vector2(15, 14), top + Vector2(12, 40), top + Vector2(5, 33), top + Vector2(-1, 44), top + Vector2(-7, 34), top + Vector2(-13, 38)]), Color(0.55, 0.12, 0.1))
		draw_line(top + Vector2(-20, 13), top + Vector2(20, 13), dark, 8.0)
		draw_line(top + Vector2(-19, 13), top + Vector2(19, 13), bone, 4.0)
		draw_circle(top, 10.0, dark)
		draw_circle(top, 8.0, bone)
		draw_rect(Rect2(top + Vector2(-4, 5), Vector2(8, 6)), bone)
		draw_circle(top + Vector2(-3, 0), 2.0, dark)
		draw_circle(top + Vector2(3, 0), 2.0, dark)


## Step 38a: what covers the ground (GameData.GROUND, Battle.mech.lay_ground): tile -> {"kind": "web" or "acid", "team" (whose),
## "until" (the last round it is there; 0: the whole battle)}. And the tiles where bones may still stand up.
var ground := {}
var bones: Array = []
## Step 42c: the smoke of a pot (Flasks.smoke): tile -> the last round it hangs there. Drawn over the fighters, on a layer of its own.
var smoke := {}
var _smoke_layer: Node2D = null


func redraw_smoke() -> void:
	if not is_inside_tree():
		return  # (the rules' tests)
	if _smoke_layer == null:
		_smoke_layer = Node2D.new()
		_smoke_layer.z_index = 40
		_smoke_layer.draw.connect(_draw_smoke)
		add_child(_smoke_layer)
	_smoke_layer.queue_redraw()


## Three passes over the whole cloud (its shade, its body, its lit top), so that the tiles run into one another.
func _draw_smoke() -> void:
	const PUFFS := [Vector2(-17, 12), Vector2(15, 14), Vector2(-1, 2), Vector2(-15, -14), Vector2(16, -12), Vector2(2, -22)]
	for layer in [[Vector2(3, 8), 24.0, Color(0.13, 0.13, 0.15, 0.2)], [Vector2.ZERO, 23.0, Color(0.52, 0.51, 0.5, 0.36)], [Vector2(-5, -9), 14.0, Color(0.82, 0.8, 0.77, 0.26)]]:
		for c in smoke:
			var mid := cell_rect(c).get_center()
			for i in PUFFS.size():
				var shift := Vector2(((c.x * 7 + c.y * 13 + i * 5) % 13) - 6, ((c.x * 11 + c.y * 5 + i * 3) % 13) - 6)
				_smoke_layer.draw_circle(mid + PUFFS[i] + shift + layer[0], float(layer[1]) + ((c.x * 3 + c.y * 7 + i * 11) % 7) - 3, layer[2])


func set_ground(c: Vector2i, kind: String, team: int, until: int) -> void:
	ground[c] = {"kind": kind, "team": team, "until": until}
	queue_redraw()


## Takes away what lasted until before this round.
func clear_old_ground(round_number: int) -> void:
	for c in ground.keys():
		if int(ground[c]["until"]) > 0 and int(ground[c]["until"]) < round_number:
			ground.erase(c)
			queue_redraw()


func set_bones(cells: Array) -> void:
	bones = cells
	queue_redraw()


## A web: threads from the corners and two rings across them. Acid: a green pool with bubbles. Stirring bones: pale corners round
## the tile (the body lies over its middle).
func _draw_ground() -> void:
	for c in ground:
		var r := cell_rect(c).grow(-2)
		var mid := r.get_center()
		if ground[c]["kind"] == "web":
			var silk := Color(0.92, 0.93, 0.97, 0.75)
			var ends: Array = []
			for i in 8:
				ends.append(mid + Vector2.RIGHT.rotated(TAU * i / 8.0) * r.size.x * 0.5)
				draw_line(mid, ends[i], silk, 1.5)
			for share in [0.4, 0.75]:
				for i in 8:
					draw_line(mid.lerp(ends[i], share), mid.lerp(ends[(i + 1) % 8], share), silk, 1.5)
		elif ground[c]["kind"] == "fire":  # step 42c: scorched ground, and flames
			draw_set_transform(mid, 0.0, Vector2(1.0, 0.72))
			draw_circle(Vector2.ZERO, r.size.x * 0.47, Color(0.12, 0.07, 0.04, 0.6))
			draw_circle(Vector2(0, 2), r.size.x * 0.36, Color(0.85, 0.28, 0.06, 0.45))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for p in [Vector3(-13, 8, 19), Vector3(0, 13, 25), Vector3(13, 7, 17), Vector3(-5, 0, 15), Vector3(7, -4, 13)]:
				var foot: Vector2 = mid + Vector2(p.x, p.y)
				for f in [[1.0, Color(0.9, 0.3, 0.06, 0.9)], [0.62, Color(1.0, 0.68, 0.18, 0.95)], [0.3, Color(1.0, 0.95, 0.7, 0.95)]]:
					var tall: float = p.z * f[0]
					draw_colored_polygon(PackedVector2Array([foot + Vector2(-tall * 0.3, 0), foot + Vector2(-tall * 0.2, -tall * 0.45), foot + Vector2(tall * 0.08, -tall), foot + Vector2(tall * 0.27, -tall * 0.4), foot + Vector2(tall * 0.28, 0)]), f[1])
		elif ground[c]["kind"] == "barbs":  # step 41i: bronze feathers standing in the earth
			for p in [Vector3(-13, 6, -0.35), Vector3(-3, 12, 0.15), Vector3(9, 8, 0.4), Vector3(-7, -6, 0.25), Vector3(5, -3, -0.2), Vector3(14, -8, 0.1)]:
				var foot: Vector2 = mid + Vector2(p.x, p.y)
				var tip: Vector2 = foot + Vector2.UP.rotated(p.z) * 13.0
				var wide: Vector2 = (tip - foot).orthogonal().normalized() * 2.6
				draw_line(foot + Vector2(-3, 1), foot + Vector2(4, 1), Color(0.08, 0.05, 0.03, 0.55), 2.0)
				draw_colored_polygon(PackedVector2Array([foot, foot.lerp(tip, 0.45) + wide, tip, foot.lerp(tip, 0.45) - wide]), Color(0.62, 0.38, 0.13))
				draw_line(foot, tip, Color(0.98, 0.8, 0.45), 1.3)
		elif ground[c]["kind"] == "flood":  # step 41j: thin black water with the grass standing in it
			draw_rect(r.grow(2), Color(0.09, 0.15, 0.17, 0.62))
			for p in [Vector3(-12, -9, 16), Vector3(6, -2, 20), Vector3(-6, 9, 18), Vector3(12, 14, 10)]:
				draw_line(mid + Vector2(p.x - p.z / 2.0, p.y), mid + Vector2(p.x + p.z / 2.0, p.y), Color(0.55, 0.72, 0.74, 0.6), 2.0)
			for p in [Vector2(-17, 3), Vector2(1, -13), Vector2(15, 6)]:
				draw_line(mid + p, mid + p + Vector2(2, -7), Color(0.3, 0.42, 0.16, 0.95), 2.0)
				draw_line(mid + p + Vector2(3, 0), mid + p + Vector2(6, -5), Color(0.36, 0.48, 0.2, 0.95), 2.0)
		elif ground[c]["kind"] == "filth":
			draw_set_transform(mid, 0.0, Vector2(1.0, 0.7))
			for p in [Vector3(-9, 4, 11), Vector3(8, 9, 9), Vector3(4, -9, 10), Vector3(-6, -14, 6)]:
				draw_circle(Vector2(p.x, p.y), p.z, Color(0.33, 0.32, 0.12, 0.6))
				draw_circle(Vector2(p.x - 1.5, p.y - 2.0), p.z * 0.6, Color(0.68, 0.7, 0.42, 0.6))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_set_transform(mid, 0.0, Vector2(1.0, 0.72))
			draw_circle(Vector2.ZERO, r.size.x * 0.46, Color(0.35, 0.62, 0.12, 0.5))
			draw_circle(Vector2(-3, 2), r.size.x * 0.32, Color(0.62, 0.86, 0.22, 0.5))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			for p in [Vector2(-10, -4), Vector2(8, 5), Vector2(2, -9)]:
				draw_arc(mid + p, 3.0, 0.0, TAU, 10, Color(0.85, 0.98, 0.5, 0.9), 1.5)
	for c in bones:
		var r := cell_rect(c).grow(-3)
		for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var at: Vector2 = r.get_center() + corner * r.size / 2.0
			draw_line(at, at - Vector2(corner.x * 16.0, 0), Color(0.78, 0.92, 1.0, 0.95), 3.0)
			draw_line(at, at - Vector2(0, corner.y * 16.0), Color(0.78, 0.92, 1.0, 0.95), 3.0)


func _count_marks(kind: String) -> int:
	return marks.filter(func(m): return m["kind"] == kind).size()


func _draw_marks() -> void:
	for m in marks:
		if m["kind"] == "blood":
			for d in m["drops"]:
				draw_circle(d[0], d[1], BLOOD_MARK, true, -1.0, false)
	for m in marks:  # the weapons over the blood
		if m["kind"] == "weapon":
			var tex: Texture2D = m["texture"]
			var s: float = m["scale"]
			draw_set_transform(m["pos"], m["rot"], Vector2(-s if m["flip"] else s, s))
			draw_texture(tex, -tex.get_size() / 2.0, DROPPED_TINT)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## What stands at a settlement's edge: mostly fences, some huts and stacked crates, a few trees.
static func _settlement_obstacle(rng: RandomNumberGenerator) -> String:
	var roll := rng.randf()
	if roll < 0.45:
		return "fence"
	if roll < 0.65:
		return "hut"
	if roll < 0.85:
		return "crates"
	return "tree"


# ------------------------------------------------------------------ geometry

func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < width and c.y < height


func is_walkable(c: Vector2i) -> bool:
	return in_bounds(c) and not blocked.has(c) and c != fire


## Step 36d: the camp's fire (BattleCamp; Battle.NO_CELL: none): nobody stands on it, shots pass over it, and it lights the tiles round it.
var fire := Vector2i(-1, -1):
	set(value):
		fire = value
		queue_redraw()


## Is "c" in the light of the camp's fire?
func lit(c: Vector2i) -> bool:
	return fire.x >= 0 and manhattan(c, fire) <= BattleCamp.LIGHT


func _draw_fire() -> void:
	if fire.x < 0:
		return
	for x in width:
		for y in height:
			var c := Vector2i(x, y)
			if lit(c):
				draw_rect(cell_rect(c), Color(1.0, 0.66, 0.24, 0.42 - 0.09 * manhattan(c, fire)))
	var at := cell_rect(fire).get_center() + Vector2(0, 8)
	for i in 9:  # the ring of stones
		var a := TAU * i / 9.0
		draw_circle(at + Vector2(cos(a) * 21.0, sin(a) * 10.0), 5.0, Color(0.1, 0.09, 0.09))
		draw_circle(at + Vector2(cos(a) * 21.0, sin(a) * 10.0 - 1.0), 3.8, Color(0.46, 0.44, 0.43))
	for l in [[Vector2(-14, 4), Vector2(12, -5)], [Vector2(-12, -5), Vector2(14, 4)]]:
		draw_line(at + l[0], at + l[1], Color(0.09, 0.06, 0.04), 7.0)
		draw_line(at + l[0], at + l[1], Color(0.36, 0.22, 0.12), 4.0)
	for f in [[13.0, 34.0, Color(0.86, 0.3, 0.1)], [9.0, 25.0, Color(1.0, 0.58, 0.16)], [5.0, 15.0, Color(1.0, 0.9, 0.5)]]:
		draw_colored_polygon(PackedVector2Array([at + Vector2(-f[0], 0), at + Vector2(-f[0] * 0.55, -f[1] * 0.5), at + Vector2(-f[0] * 0.2, -f[1] * 0.42),
			at + Vector2(1.0, -f[1]), at + Vector2(f[0] * 0.45, -f[1] * 0.45), at + Vector2(f[0], 0), at + Vector2(0, 4)]), f[2])


## Obstacles low enough for a flyer to land on and stand over (a rock, a fence, stacked crates); trees and huts
## are too tall.
const PERCHES := ["rock", "fence", "crates"]
## Step 36a: what somebody can lie low beside (a fence is too low).
const COVER := ["tree", "rock", "hut", "crates"]


## Step 36a: is there cover right beside "c"?
func cover_beside(c: Vector2i) -> bool:
	return DIRS.any(func(d): return COVER.has(str(obstacles.get(c + d, ""))))


## Is this obstacle tile one a flyer can land on?
func is_perch(c: Vector2i) -> bool:
	return in_bounds(c) and blocked.has(c) and PERCHES.has(str(obstacles.get(c, "")))


## Can someone stop on this tile (ignoring people)? Open ground, or a perch for a flyer.
func can_stand(c: Vector2i, flying := false) -> bool:
	return is_walkable(c) or (flying and is_perch(c))


## Position of the "feet" of whoever is on the tile (bottom part, centered).
func cell_to_world(c: Vector2i) -> Vector2:
	return Vector2(c.x * TILE + TILE / 2.0, c.y * TILE + TILE - 4.0)


func world_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / TILE), floori(p.y / TILE))


func cell_rect(c: Vector2i) -> Rect2:
	return Rect2(c.x * TILE, c.y * TILE, TILE, TILE)


static func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


# ------------------------------------------------------------------ paths

## Breadth-first search from "origin", walking at most "max_steps" tiles
## and going around obstacles and the tiles in "occupied".
## Returns {tile: {"dist": steps, "prev": previous tile}}.
##
## "danger": tiles that are risky to leave (enemy zone of control). If given,
## each tile gets the path with the FEWEST risky exits (and, on a tie,
## the shortest), and the result gains "risk" and "path" (see path_to()).
## "flying": flies over obstacles and people, but only lands on a free tile or a perch (is_perch)
## (the result only has tiles where it can land, each with the full path in "path").
## "passable": tiles with someone on them who can be walked through but not stopped on (allies).
## "slow": tiles that count as two to step on (step 38a, a web on the ground); "dist" is then what the path costs, in tiles.
func flood(origin: Vector2i, max_steps: int, occupied: Dictionary, danger: Dictionary = {}, flying := false,
		passable: Dictionary = {}, slow: Dictionary = {}) -> Dictionary:
	if not danger.is_empty() or flying or not passable.is_empty() or not slow.is_empty():
		return _flood_safe(origin, max_steps, occupied, danger, flying, passable, slow)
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


## Distance (in steps, ignoring units) from each tile to the nearest source.
## "flying": also counts the path over obstacles.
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


## Version of flood() that avoids leaving dangerous tiles (and also works for flyers and passing allies).
## Goes in layers (tiles reached in exactly k steps), keeping for each tile
## the lowest number of risky exits; at the end, each tile gets the lowest risk and,
## among those with the same risk, the fewest steps.
## Flyers pass over obstacles and people, and everyone passes through "passable" tiles, but the tiles nobody
## can stop on are left out of the result (they are only passed through).
func _flood_safe(origin: Vector2i, max_steps: int, occupied: Dictionary, danger: Dictionary, flying := false,
		passable: Dictionary = {}, slow: Dictionary = {}) -> Dictionary:
	# One layer for each cost: the tiles reached for exactly that much ("from": the cost at the tile before).
	var layers: Array = [{origin: {"risk": 0, "prev": origin, "from": 0}}]
	for _k in max_steps:
		layers.append({})
	for k in range(0, max_steps):
		var prev_layer: Dictionary = layers[k]
		for c in prev_layer:
			var cur: Vector2i = c
			var risk: int = prev_layer[cur]["risk"] + (1 if danger.has(cur) else 0)
			for dir in DIRS:
				var n: Vector2i = cur + dir
				if n == origin or not in_bounds(n):
					continue
				if not flying and (not is_walkable(n) or occupied.has(n)):
					continue
				var at := k + (2 if slow.has(n) else 1)
				if at > max_steps:
					continue
				var layer: Dictionary = layers[at]
				if not layer.has(n) or risk < int(layer[n]["risk"]):
					layer[n] = {"risk": risk, "prev": cur, "from": k}

	var result := {origin: {"dist": 0, "prev": origin, "risk": 0, "path": []}}
	for k in range(1, layers.size()):
		var layer: Dictionary = layers[k]
		for c in layer:
			var cell: Vector2i = c
			var risk: int = layer[cell]["risk"]
			if not can_stand(cell, flying) or occupied.has(cell) or passable.has(cell):
				continue  # passes over (or through), but does not stop
			if result.has(cell) and int(result[cell]["risk"]) <= risk:
				continue
			# Rebuilds the path going back layer by layer.
			var path: Array = [cell]
			var back := cell
			var j := k
			while int(layers[j][back]["from"]) > 0:
				var step: Dictionary = layers[j][back]
				j = int(step["from"])
				back = step["prev"]
				path.push_front(back)
			result[cell] = {"dist": k, "prev": path[-2] if path.size() > 1 else origin, "risk": risk, "path": path}
	return result


## Rebuilds the path to "target" using the result of flood() (without the origin).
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


## How many separate lanes cross the field from the left edge to the right one: paths that share no tile, so a
## man standing in one blocks only that one. A max flow where each free tile lets one path through (each tile
## split into an "in" and an "out" node joined by a capacity of 1), counted up to "enough".
func lanes_across(enough: int) -> int:
	var n := width * height
	var source := 2 * n
	var sink := 2 * n + 1
	var cap := {}  # Vector2i(from, to) -> capacity left
	var next := {}  # node -> [nodes it has an edge with, either way]
	var add := func(a: int, b: int) -> void:
		cap[Vector2i(a, b)] = 1
		if not cap.has(Vector2i(b, a)):
			cap[Vector2i(b, a)] = 0
		if not next.has(a):
			next[a] = []
		if not next.has(b):
			next[b] = []
		next[a].append(b)
		next[b].append(a)
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			if blocked.has(c):
				continue
			var i := y * width + x
			add.call(2 * i, 2 * i + 1)
			for d in DIRS:
				var nb: Vector2i = c + d
				if in_bounds(nb) and not blocked.has(nb):
					add.call(2 * i + 1, 2 * (nb.y * width + nb.x))
			if x == 0:
				add.call(source, 2 * i)
			if x == width - 1:
				add.call(2 * i + 1, sink)
	var lanes := 0
	while lanes < enough:
		# One more path through what capacity is left (breadth first), then take it.
		var prev := {source: source}
		var queue: Array = [source]
		while not queue.is_empty() and not prev.has(sink):
			var a: int = queue.pop_front()
			for b in next.get(a, []):
				if not prev.has(b) and int(cap[Vector2i(a, b)]) > 0:
					prev[b] = a
					queue.append(b)
		if not prev.has(sink):
			break
		var v := sink
		while v != source:
			var u: int = prev[v]
			cap[Vector2i(u, v)] -= 1
			cap[Vector2i(v, u)] += 1
			v = u
		lanes += 1
	return lanes


# ------------------------------------------------------------------ line of sight

## Tiles that the straight line between the centers of "a" and "b" crosses (without the ends).
## Each tile counts as a square a bit smaller than the real one, so grazing
## the corner of a tile does not count. The result is the same from "a" to "b" and from "b" to "a".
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


## Is the line clear of trees and rocks? "ignore_trees": only rocks block (Forest-born).
func clear_line(a: Vector2i, b: Vector2i, ignore_trees := false) -> bool:
	var smoky := not smoke.is_empty() and manhattan(a, b) > 1  # step 42c
	if smoky and (smoke.has(a) or smoke.has(b)):
		return false
	for c in line_cells(a, b):
		if smoky and smoke.has(c):
			return false
		if solid(c) and not (ignore_trees and obstacles.get(c, "") == "tree"):
			return false
	return true


## Tests the segment p0 → p0+d against a box ("slab" method).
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


# ------------------------------------------------------------------ highlights

func set_highlights(move_cells: Array, attack_cells: Array, zoc_cells: Dictionary = {}) -> void:
	_move_cells = move_cells
	_attack_cells = attack_cells
	_zoc_cells = zoc_cells
	queue_redraw()


func set_hover(cell: Vector2i, path: Array, risky: Array = []) -> void:
	_hover_cell = cell
	_path_cells = path
	_risky_cells = risky
	_area_cells = []
	queue_redraw()


## Step 18b: the tiles an area action would strike (after set_hover, which clears them).
func set_area(cells: Array) -> void:
	_area_cells = cells
	queue_redraw()


## Kept apart from the other highlights: clear_highlights() leaves it alone (Battle._refresh_overlay
## clears it when Alt is let go).
func set_threat_cells(cells: Dictionary) -> void:
	_threat_cells = cells
	queue_redraw()


func set_active_cell(cell: Vector2i) -> void:
	_active_cell = cell
	queue_redraw()


func clear_highlights() -> void:
	_area_cells = []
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
	_draw_ready_ground()
	_draw_planks()  # step 46a
	_draw_mud()  # step 41d
	_draw_pieces()
	_draw_marks()
	_draw_ground()  # step 38a
	_draw_snares()
	_draw_banners()  # step 38g
	_draw_veil()
	_draw_fire()  # step 36d

	var line := Color(0, 0, 0, 0.16)
	for x in width + 1:
		draw_line(Vector2(x * TILE, 0), Vector2(x * TILE, height * TILE), line, 1.0)
	for y in height + 1:
		draw_line(Vector2(0, y * TILE), Vector2(width * TILE, y * TILE), line, 1.0)

	# On white snow the pale marks vanish, so they are drawn deeper there.
	var snow := climate == "snow"
	var move_fill := Color(0.2, 0.45, 0.95, 0.3) if snow else Color(0.35, 0.65, 1.0, 0.22)
	var move_border := Color(0.2, 0.42, 0.85, 0.85) if snow else Color(0.6, 0.82, 1.0, 0.55)
	var marker := Color(0.12, 0.12, 0.14, 0.85) if snow else Color(1, 1, 1, 0.85)
	_draw_threat(Color(0.85, 0.1, 0.08, 0.3) if snow else Color(0.9, 0.12, 0.08, 0.26))
	for c in _move_cells:
		var r := cell_rect(c).grow(-3)
		draw_rect(r, move_fill, true)
		var border := Color(1.0, 0.72, 0.3, 0.8) if _zoc_cells.has(c) else move_border
		draw_rect(r, border, false, 2.0)
	for c in _attack_cells:
		var r := cell_rect(c).grow(-3)
		draw_rect(r, Color(1.0, 0.3, 0.25, 0.3), true)
		draw_rect(r, Color(1.0, 0.45, 0.35, 0.95), false, 2.0)
	for c in _area_cells:
		var r := cell_rect(c).grow(-3)
		draw_rect(r, Color(1.0, 0.62, 0.2, 0.28), true)
		draw_rect(r, Color(1.0, 0.72, 0.3, 0.95), false, 2.0)
	if in_bounds(_active_cell):
		draw_rect(cell_rect(_active_cell).grow(-2), Color(0.95, 0.76, 0.3), false, 3.0)
	for c in _path_cells:
		var center := cell_rect(c).get_center()
		var dot := Color(1.0, 0.55, 0.2, 0.95) if _risky_cells.has(c) else marker
		draw_rect(Rect2(center - Vector2(5, 5), Vector2(10, 10)), dot, true)
	if in_bounds(_hover_cell):
		draw_rect(cell_rect(_hover_cell).grow(-1), marker, false, 2.0)


# ------------------------------------------------------------------ the veil (step 34a)

## The tiles the company's side sees (Battle.seen_cells); the veil dims every other one. Off (empty, `veil_on` false) without
## the fog.
var seen: Dictionary = {}
var veil_on := false
## The veil's darkness: deep on the tiles out of sight, lighter on those next to a seen one (a soft edge).
const VEIL := Color(0.02, 0.02, 0.05, 0.5)
const VEIL_EDGE := Color(0.02, 0.02, 0.05, 0.3)


func set_veil(cells: Dictionary, on: bool) -> void:
	seen = cells
	veil_on = on
	queue_redraw()


## Is the tile out of the company's side's sight (under the veil)?
func veiled(c: Vector2i) -> bool:
	return veil_on and not seen.has(c)


func _draw_veil() -> void:
	if not veil_on:
		return
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			if seen.has(c):
				continue
			var edge := false
			for d in DIRS:
				if seen.has(c + d):
					edge = true
					break
			draw_rect(cell_rect(c), VEIL_EDGE if edge else VEIL, true)


## The enemies' reach: a red tint, and a red line along its edge so it reads on brown ground too.
func _draw_threat(fill: Color) -> void:
	var edge := Color(1.0, 0.25, 0.18, 0.9)
	for c in _threat_cells:
		var cell: Vector2i = c
		var r := cell_rect(cell)
		draw_rect(r, fill, true)
		if not _threat_cells.has(cell + Vector2i(0, -1)):
			draw_line(r.position, r.position + Vector2(TILE, 0), edge, 2.0)
		if not _threat_cells.has(cell + Vector2i(0, 1)):
			draw_line(r.end - Vector2(TILE, 0), r.end, edge, 2.0)
		if not _threat_cells.has(cell + Vector2i(-1, 0)):
			draw_line(r.position, r.position + Vector2(0, TILE), edge, 2.0)
		if not _threat_cells.has(cell + Vector2i(1, 0)):
			draw_line(r.end - Vector2(0, TILE), r.end, edge, 2.0)


## Step 41d: the bog's mud over the turf, ragged where it ends (WorldArt.mud_tile), under a damp shade that lies on the whole field.
func _draw_mud() -> void:
	if mud.is_empty():
		return
	draw_rect(Rect2(0, 0, width * TILE, height * TILE), Color(0.05, 0.08, 0.06, 0.20) if climate != "snow" else Color(0.10, 0.14, 0.20, 0.14))
	for c in mud:
		var sides := 0
		for i in DIRS.size():
			if mud.has(c + DIRS[i]):
				sides |= 1 << i
		draw_texture_rect(WorldArt.mud_tile(sides, absi(hash(c)) % 3, climate), cell_rect(c), false)


## The world map's ready-made ground (WorldArt) over the code tiles, the same way as on the map:
## one tile on each cell corner, whose corners are the four cells around it, so the road's edges
## blend into the grass, snow or sand. Each 32 px art tile covers a 64 px cell (2 screen pixels per
## art pixel). Where no art can draw a corner, the code tiles show.
## Step 46a: the Kalinov bridge, over the ground's own pictures, with a beam along each side.
func _draw_planks() -> void:
	for c in terrain:
		if terrain[c] != "planks":
			continue
		var r := cell_rect(c)
		draw_texture_rect(_tile_tex[c], r, false)
		for side in [Vector2i.UP, Vector2i.DOWN]:
			if terrain.get(c + side, "") == "flames":
				var beam := Rect2(r.position + Vector2(0, 0 if side == Vector2i.UP else TILE - 10), Vector2(TILE, 10))
				draw_rect(beam, Color(0.13, 0.09, 0.08))
				draw_rect(Rect2(beam.position, Vector2(TILE, 3)), Color(0.36, 0.26, 0.19))


func _draw_ready_ground() -> void:
	var half := TILE / 2.0
	# The corner tiles on the edges stick out half a cell: cut them at the board's edge.
	var board := Rect2(0, 0, width * TILE, height * TILE)
	for vy in height + 1:
		for vx in width + 1:
			var grounds: Array = []
			for cell in [Vector2i(vx - 1, vy - 1), Vector2i(vx, vy - 1), Vector2i(vx - 1, vy), Vector2i(vx, vy)]:
				var c := Vector2i(clampi(cell.x, 0, width - 1), clampi(cell.y, 0, height - 1))
				grounds.append(WorldArt.battle_ground_kind(terrain.get(c, "grass"), climate))
			var tile := WorldArt.ground_tile(grounds)
			if tile.is_empty():
				continue
			var dest := Rect2(vx * TILE - half, vy * TILE - half, TILE, TILE)
			var shown := dest.intersection(board)
			var region: Rect2 = tile["region"]
			var k := region.size / dest.size  # art pixels per screen pixel
			var source := Rect2(region.position + (shown.position - dest.position) * k, shown.size * k)
			draw_texture_rect_region(tile["texture"], shown, source)
