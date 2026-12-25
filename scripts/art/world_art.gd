class_name WorldArt
extends RefCounted
## Ready-made world map art (PixelLab), one art pixel per screen pixel at zoom 1.
##
## Everything here lives in assets/world/ and is optional: where a piece is missing, the map
## keeps drawing PixelArt's code tiles and icons.
##
## Ground: five kinds of ground (water, ice, moor, snow, sand), joined two at a time by Wang
## tilesets ("<lower>_<upper>.png" with a ".json" beside it). Each tile is chosen by the ground at
## its four corners. The map's terrain is per cell, so the ground is drawn on a grid shifted by
## half a tile: each ground tile sits on a cell corner, and its four corners are the four cells
## around that point (the "dual grid"). The tilesets were made in a chain, so a ground looks the
## same in every set it is part of.
##
## The world map's land itself is LandPainter's (step 41b).
##
## Icons: "<kind>.png" for settlements (village, town, city, castle) and lairs.

const DIR := "res://assets/world/"
const TILE := 32

## The ground tilesets: [file, lower ground, upper ground].
const GROUND_SETS := [
	["water_grass", "water", "moor"],
	["moor_snow", "moor", "snow"],
	["sand_moor", "sand", "moor"],
	["ice_snow", "ice", "snow"],
	["water_sand", "water", "sand"],
	# Battlefields: a muddy road through each climate's ground (see battle_ground_kind).
	["road_moor", "road", "moor"],
	["road_snow", "road", "snow"],
	["road_sand", "road", "sand"],
]

## Where no tileset joins the grounds at a corner (three grounds meet there, or a pair without a
## set, like moorland and ice), a few of them are drawn as a stand-in of the same family: frozen
## and open water stand in for each other, and the three lands for one another. Water never
## stands in for land, so shores stay where they are. Swapping water costs a little less than
## swapping land, which shows more.
const GROUND_FAMILY := {
	"water": ["water", "ice"],
	"ice": ["ice", "water"],
	"moor": ["moor", "snow", "sand"],
	"snow": ["snow", "moor", "sand"],
	"sand": ["sand", "moor", "snow"],
	"road": ["road"],
}
const WATER_SWAP_COST := 1.0
const LAND_SWAP_COST := 1.1

## Settlement icon suffixes by WorldState.Region (Heartlands, North, West, East, South, Desert):
## the Heartlands use the plain icons.
const REGION_SUFFIX := ["", "_north", "_west", "_east", "_south", "_desert"]

## The banner marker colours (see house_icon); kept in step with tools/snap_palette.gd.
const BANNER_MARKERS := ["ff0000", "a00000", "ffff00", "a0a000"]

static var _sets := {}
static var _textures := {}
static var _ground_cache := {}


## The ground of a cell: lakes and rivers freeze in the snow.
static func ground_kind(terrain: int, climate: int) -> String:
	if terrain == WorldState.Terrain.WATER:
		return "ice" if climate == WorldState.Climate.SNOW else "water"
	match climate:
		WorldState.Climate.SNOW:
			return "snow"
		WorldState.Climate.DESERT:
			return "sand"
	return "moor"


## The ground of a battlefield cell. terrain: the battle grid's "grass", "flowers", "road" or "sand";
## climate: "temperate", "snow" or "desert".
static func battle_ground_kind(terrain: String, climate: String) -> String:
	if terrain == "water":  # step 41d: a bog's pools
		return "ice" if climate == "snow" else "water"
	if terrain == "road" or terrain == "sand":  # (sand in any climate: the fighting pit's floor, step 42f)
		return terrain
	match climate:
		"snow":
			return "snow"
		"desert":
			return "sand"
	return "moor"


## Step 41d: a tile of a bog's mud (32 art pixels), ragged on the sides where the mud ends. "sides": which of BattleGrid.DIRS' neighbours are mud
## too (a bit each); "variant": 0 to 2; in the snow it is half frozen.
static func mud_tile(sides: int, variant: int, climate: String) -> Texture2D:
	var key := "mud|%d|%d|%s" % [sides, variant, climate]
	if _textures.has(key):
		return _textures[key]
	var grounds: Image = (load(LandPainter.DIR + "grounds.png") as Texture2D).get_image()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var img := Image.create(TILE, TILE, false, Image.FORMAT_RGBA8)
	var from := Vector2i(variant * 53 + 9, LandPainter.MUD_ROW * LandPainter.GROUND_CELL + variant * 47 + 11)
	for y in TILE:
		for x in TILE:
			# How far inside: from each side that is not mud (right, left, down, up, as in BattleGrid.DIRS).
			var deep := 99.0
			for i in 4:
				if not sides & (1 << i):
					deep = minf(deep, float([TILE - 1 - x, x, TILE - 1 - y, y][i]))
			# Rounded where two dry sides meet.
			for pair in [[0, 2, TILE - 1, TILE - 1], [0, 3, TILE - 1, 0], [1, 2, 0, TILE - 1], [1, 3, 0, 0]]:
				if not sides & (1 << int(pair[0])) and not sides & (1 << int(pair[1])):
					deep = minf(deep, 11.0 - Vector2(x, y).distance_to(Vector2(pair[2], pair[3]) + Vector2(11 if pair[2] == 0 else -11, 11 if pair[3] == 0 else -11)) if (absi(x - int(pair[2])) < 11 and absi(y - int(pair[3])) < 11) else 99.0)
			# A lumpy edge: two slow waves and a little grit.
			if deep < 3.2 + 1.8 * sin((x + variant * 9) * 0.55) + 1.6 * sin((y + variant * 5) * 0.75) + rng.randf() * 1.8:
				continue
			var c := grounds.get_pixel(from.x + x, from.y + y).darkened(0.30)
			if climate == "snow":
				c = c.lerp(Color("9fb0bd"), 0.42)
			elif rng.randf() < 0.05:
				c = Color("4d5a5c")  # a wet glint
			if deep < 7.5:
				c = c.darkened(0.18)
			img.set_pixel(x, y, c)
	_textures[key] = ImageTexture.create_from_image(img)
	return _textures[key]


## A battlefield obstacle picture ("battle_tree_1.png", "battle_rock_snow_1.png"...), or null.
## kind: "tree", "rock" or "drowned" (a bog's trees); climate: "temperate", "snow" or "desert" (falls back to the temperate
## pictures); variant: any non-negative number.
static func battle_obstacle(kind: String, climate: String, variant: int) -> Texture2D:
	var suffix := "" if climate == "temperate" else "_" + climate
	var options := _variants("battle_" + kind + suffix)
	if options.is_empty():
		options = _variants("battle_" + kind)
	if options.is_empty():
		return null
	return options[variant % options.size()]


## The ground tile for a cell corner: {texture, region}, or {} where no tileset can draw it (the
## files are missing), which keeps the code tiles. grounds: the ground of the NW, NE, SW and SE
## cells around the corner (see ground_kind).
static func ground_tile(grounds: Array) -> Dictionary:
	var key := ",".join(grounds)
	if not _ground_cache.has(key):
		_ground_cache[key] = _resolve_ground(grounds)
	return _ground_cache[key]


## Finds a tileset for these four corners. Where none joins them as they are, tries every way of
## swapping some corners for stand-ins of their family (see GROUND_FAMILY) and keeps the one that
## changes the fewest corners, so the tile still agrees with its neighbours along most edges.
static func _resolve_ground(grounds: Array) -> Dictionary:
	var choices: Array = []
	var total := 1
	for g in grounds:
		var family: Array = GROUND_FAMILY.get(g, [g])
		choices.append(family)
		total *= family.size()
	var best := {}
	var best_cost := INF
	for index in total:
		# One combination per index: each corner's choice is one digit of the index.
		var combo: Array = []
		var cost := 0.0
		var rest := index
		for i in grounds.size():
			var family: Array = choices[i]
			var kind: String = family[rest % family.size()]
			rest /= family.size()
			combo.append(kind)
			if kind != grounds[i]:
				cost += WATER_SWAP_COST if kind == "water" or kind == "ice" else LAND_SWAP_COST
		if cost >= best_cost:
			continue
		var found := _match_ground(combo)
		if not found.is_empty():
			best = found
			best_cost = cost
	return best


## The tile of a set joining exactly the grounds of these corners, or {}.
static func _match_ground(grounds: Array) -> Dictionary:
	var kinds := _distinct(grounds)
	if kinds.size() > 2:
		return {}
	for entry in GROUND_SETS:
		if not (kinds.has(entry[1]) or kinds.has(entry[2])):
			continue
		if kinds.size() == 2 and not (kinds.has(entry[1]) and kinds.has(entry[2])):
			continue
		var tileset := _load_set(entry[0])
		if tileset.is_empty():
			continue
		var corner_key := ""
		for g in grounds:
			corner_key += "u" if g == entry[2] else "l"
		var options: Array = tileset["tiles"].get(corner_key, [])
		if not options.is_empty():
			return {"texture": tileset["texture"], "region": options[0]}
	return {}


static func _distinct(items: Array) -> Array:
	var out: Array = []
	for item in items:
		if not out.has(item):
			out.append(item)
	return out


## A settlement or lair icon ("village", "town", "orc_warcamp"...), or null.
static func icon(id: String) -> Texture2D:
	return _texture(DIR + id + ".png")


## A map token picture ("token_company.png", "token_<faction>.png": bandits, orcs, goblins,
## undead, wolves, spiders), facing right, or null. It is trimmed to its drawn pixels, so the
## figures' feet stand on the token's ring.
static func token(id: String) -> Texture2D:
	var key := "token|" + id
	if not _textures.has(key):
		var base := icon("token_" + id)
		var trimmed: Texture2D = base
		if base != null:
			var img := base.get_image()
			var used := img.get_used_rect()
			if used.size.x > 0 and used.size != img.get_size():
				trimmed = ImageTexture.create_from_image(img.get_region(used))
		_textures[key] = trimmed
	return _textures[key]


## A settlement's icon in its region's look ("town_north"), falling back to the plain one
## ("town"), with its banner in a noble house's colours (see house_icon); or null.
static func settlement_icon(kind: String, region: int, field: Color, charge: Color) -> Texture2D:
	if region >= 0 and region < REGION_SUFFIX.size() and REGION_SUFFIX[region] != "":
		var regional := house_icon(kind + REGION_SUFFIX[region], field, charge)
		if regional != null:
			return regional
	return house_icon(kind, field, charge)


## A settlement icon with its banner in a noble house's colours, or null. The banner is drawn in
## marker colours (tools/snap_palette.gd --banner): red for the field, yellow for the charge, each
## with a shade. An icon without markers comes back unchanged.
static func house_icon(id: String, field: Color, charge: Color) -> Texture2D:
	var base := icon(id)
	if base == null:
		return null
	var key := "house|%s|%s|%s" % [id, field.to_html(), charge.to_html()]
	if not _textures.has(key):
		_textures[key] = in_colours(base.get_image(), field, charge)
	return _textures[key]


## A picture with its banner's marker colours turned into a house's.
static func in_colours(img: Image, field: Color, charge: Color) -> Texture2D:
	var paint := {
		BANNER_MARKERS[0]: field,
		BANNER_MARKERS[1]: field.darkened(0.35),
		BANNER_MARKERS[2]: charge,
		BANNER_MARKERS[3]: charge.darkened(0.35),
	}
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var hex := c.to_html(false)
			if paint.has(hex):
				img.set_pixel(x, y, paint[hex])
	return ImageTexture.create_from_image(img)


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
