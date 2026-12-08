class_name WorldArt
extends RefCounted
## Ready-made world map art (PixelLab), one art pixel per screen pixel at zoom 1.
##
## Everything here lives in assets/world/ and is optional: where a piece is missing, the map
## keeps drawing PixelArt's code tiles and icons.
##
## Ground: Wang tilesets ("<lower>_<upper>.png" with a ".json" beside it). Each tile is chosen by
## the terrain at its four corners. The map's terrain is per cell, so the ground is drawn on a
## grid shifted by half a tile: each ground tile sits on a cell corner, and its four corners are
## the four cells around that point (the "dual grid").
##
## Overlays: forests, hills and mountains are pictures drawn over the ground, one per cell
## ("forest_1.png", "forest_2.png"...), so the ground tilesets only need to join ground with water.
##
## Icons: "<kind>.png" for settlements (village, town, city, castle) and lairs.

const DIR := "res://assets/world/"
const TILE := 32

## Ground tilesets in use, by climate: [file, lower terrain, upper terrain]. "land" is any terrain
## but water. A climate without a tileset keeps the code tiles.
const GROUND_SETS := {
	WorldState.Climate.TEMPERATE: ["water_grass", "water", "land"],
}

## Overlay pictures by terrain (the temperate lands only, for now). The numbered variants, and a
## mirrored copy of each, are picked per cell.
const OVERLAYS := {
	WorldState.Terrain.FOREST: "forest",
	WorldState.Terrain.HILLS: "hills",
	WorldState.Terrain.MOUNTAIN: "mountain",
}

static var _sets := {}
static var _textures := {}


## The ground tile for a cell corner, or null if that climate has no tileset (or the files are
## missing). corners: is each of NW, NE, SW, SE the upper terrain?
static func ground_tile(climate: int, corners: Array) -> Dictionary:
	if not GROUND_SETS.has(climate):
		return {}
	var tileset := _load_set(GROUND_SETS[climate][0])
	if tileset.is_empty():
		return {}
	var key := "".join(corners.map(func(u): return "u" if u else "l"))
	var options: Array = tileset["tiles"].get(key, [])
	if options.is_empty():
		return {}
	return {"texture": tileset["texture"], "region": options[0]}


## Is this terrain the upper one of its climate's tileset?
static func is_upper(climate: int, terrain: int) -> bool:
	if not GROUND_SETS.has(climate):
		return true
	var upper: String = GROUND_SETS[climate][2]
	if upper == "land":
		return terrain != WorldState.Terrain.WATER
	return false


static func has_ground(climate: int) -> bool:
	return GROUND_SETS.has(climate) and not _load_set(GROUND_SETS[climate][0]).is_empty()


## The overlay picture for a cell (forest, hills, mountain), or null. variant: any non-negative
## number; picks one of the drawn variants or its mirrored copy.
static func overlay(terrain: int, climate: int, variant: int) -> Texture2D:
	if not OVERLAYS.has(terrain) or climate != WorldState.Climate.TEMPERATE:
		return null
	var options := _variants(OVERLAYS[terrain])
	if options.is_empty():
		return null
	return options[variant % options.size()]


## A settlement or lair icon ("village", "town", "orc_warcamp"...), or null.
static func icon(id: String) -> Texture2D:
	return _texture(DIR + id + ".png")


static func _variants(base: String) -> Array:
	var key := "variants|" + base
	if not _textures.has(key):
		var found: Array = []
		for i in range(1, 10):
			var tex := _texture(DIR + "%s_%d.png" % [base, i])
			if tex == null:
				break
			found.append(tex)
			# A mirrored copy of each picture doubles the variety for free.
			var mirrored := tex.get_image()
			mirrored.flip_x()
			found.append(ImageTexture.create_from_image(mirrored))
		_textures[key] = found
	return _textures[key]


static func _texture(path: String) -> Texture2D:
	if not _textures.has(path):
		_textures[path] = load(path) if ResourceLoader.exists(path) else null
	return _textures[path]


## Loads "<name>.png" and "<name>.json" (PixelLab's tileset metadata: each tile's corners and
## where it sits on the sheet). Returns {} when either is missing.
static func _load_set(file: String) -> Dictionary:
	if _sets.has(file):
		return _sets[file]
	_sets[file] = {}
	var texture := _texture(DIR + file + ".png")
	var meta_path := DIR + file + ".json"
	if texture == null or not FileAccess.file_exists(meta_path):
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
	if not data is Dictionary:
		return {}
	var tiles := {}
	for t in data.get("tileset_data", data).get("tiles", []):
		var c: Dictionary = t["corners"]
		var key := ""
		for side in ["NW", "NE", "SW", "SE"]:
			key += "l" if c[side] == "lower" else "u"
		var box: Dictionary = t["bounding_box"]
		if not tiles.has(key):
			tiles[key] = []
		tiles[key].append(Rect2(box["x"], box["y"], box["width"], box["height"]))
	_sets[file] = {"texture": texture, "tiles": tiles}
	return _sets[file]
