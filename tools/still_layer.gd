extends RefCounted
## Cutting a paper-doll layer that Gemini painted over a mannequin (the Gemini figures pilot, 2026-12-20; the gear layers of
## step 33f-2): the shared part of tools/cut_still_layer.gd (one figure) and tools/gear_layers.gd (a sheet of six or eight).
## The mannequin is the set's bare body enlarged ZOOM times, flat green; Gemini gives it back stretched to its own size, so
## each art pixel of the set's canvas is a block of the painting. register() checks the stretch by the greens, cut() reads
## each art pixel from the middle of its block (white or green is nothing, anything else the layer), saves the layer on the
## set's canvas and fits it to the set's idle, walk and hit as tools/import_animations.gd fits PixelLab's layers (without
## rewriting anims.json, which also holds the Gemini clips).

const AnimFit := preload("res://tools/anim_fit.gd")
const ANIM_SOURCE := "res://art_source/pixellab/anims/"
const OUT := "res://assets/units/paperdoll/"
## The mannequins are the bare bodies enlarged this many times.
const ZOOM := 6
## Samples across the middle of a block, each way, and how far out from the centre they go (a fraction of the block).
const SAMPLES := 5
const SPREAD := 0.3

## A figure this well matched (in %) on Gemini's own stretch is taken to stand on it.
const ON_GRID := 95

const NOTHING := 0
const LAYER := 1
const GREEN := 2


## Cuts the layer of one set from the painting and writes it, fitted, under assets/units/paperdoll/<set>/. `origin` is the
## canvas point at the mannequin picture's (0, 0); `stretch` the painting's size over the mannequin picture's. With
## `check_path`, also writes a picture to look at (the bare body with the layer, beside the layer alone). `known` carries
## the fit from one figure of a picture to the next (a picture has one stretch): empty, the full search runs and fills it;
## filled, only the offset is fine-tuned around it, far quicker. Returns the layer's pixel count (0: nothing found, nothing
## written).
static func cut(painted: Image, set_id: String, layer_name: String, origin: Vector2, stretch: Vector2, check_path := "",
		known := {}) -> int:
	var set_dir := ProjectSettings.globalize_path(OUT + set_id)
	var bare := load_image(set_dir.path_join("bare.png"))
	var fit: Dictionary
	if known.has("scale"):
		fit = register(painted, bare, origin, known["scale"], 0, known["offset"], 4, 1)
	elif known.has("first"):
		# The first figure of a sheet: Gemini's own stretch as it is, when the figure is on it (2026-12-22: a stretch guessed
		# from this one figure, a hair off, put the far side of the sheet most of a pixel off); else a coarse search. Each next
		# figure fine-tunes its own offset around it.
		fit = register(painted, bare, origin, stretch, 0, Vector2.ZERO, 4, 1)
		if int(fit["match"]) < ON_GRID:
			fit = register(painted, bare, origin, stretch, 3, Vector2.ZERO, 12, 6)
		known["scale"] = fit["scale"]
		known["offset"] = fit["offset"]
	else:
		fit = register(painted, bare, origin, stretch)
		known["scale"] = fit["scale"]
		known["offset"] = fit["offset"]
	fit["offset"] = _settle(painted, bare, origin, fit)
	var layer := Image.create(bare.get_width(), bare.get_height(), false, Image.FORMAT_RGBA8)
	var pixels := 0
	for cy in bare.get_height():
		for cx in bare.get_width():
			var c := _read(painted, _centre(Vector2i(cx, cy), origin, fit), fit["scale"] * ZOOM)
			if c.a > 0.0:
				layer.set_pixel(cx, cy, c)
				pixels += 1
	var strays := _drop_neighbours(bare, layer)
	pixels -= strays
	if strays > 0:
		print("%s %s: %d pixels of the next figures left out" % [set_id, layer_name, strays])
	var bright := _highlights(painted, bare, layer, origin, fit, 0.0 if layer_name.begins_with("head-") else BRIGHT)
	pixels += bright + _fill_pinholes(bare, layer)
	if bright > 0:
		print("%s %s: %d white highlights kept" % [set_id, layer_name, bright])
	print("%s %s: block %.2f x %.2f, offset %s, %d%% of the body green or covered, %d pixels" % [set_id, layer_name,
		fit["scale"].x * ZOOM, fit["scale"].y * ZOOM, fit["offset"], fit["match"], pixels])
	if pixels == 0:
		return 0
	layer.save_png(set_dir.path_join(layer_name + ".png"))
	if check_path != "":
		_check(bare, layer, check_path)
	_fit_animations(set_id, set_dir, bare, layer, layer_name)
	return pixels


## White on the mannequin's own body cannot be the background (the body is green): it is the piece's brightest highlight, on polished
## steel or a pale sash. Taken as clear, the skin showed through as pink dots (2026-12-22). A patch of white wholly on the body is
## kept where most of its edge is the piece; one that runs out into the background is kept pixel by pixel where the piece is round
## it on three sides of four, so a body's edge read a little off stays clear; one that is a small gap closed in by the figure
## (between the arm and the waist) stays a gap. Returns how many.
static func _highlights(painted: Image, bare: Image, layer: Image, origin: Vector2, fit: Dictionary, bright: float) -> int:
	var size := bare.get_size()
	var white := {}
	for cy in size.y:
		for cx in size.x:
			var p := Vector2i(cx, cy)
			var c := _pixel(painted, _centre(p, origin, fit))
			if layer.get_pixelv(p).a < 0.5 and not (c.g > c.r + 0.06 and c.g > c.b + 0.06):  # white, or nearly
				white[p] = true
	var kept := 0
	while not white.is_empty():
		var patch := _patch(white, white.keys()[0], false)
		for p in patch:
			white.erase(p)
		var on_body: Array = patch.filter(func(p): return bare.get_pixelv(p).a > 0.5)
		if on_body.is_empty() or (on_body.size() < patch.size() and patch.size() < GAP):
			continue
		var fill: Array = []
		if on_body.size() == patch.size():
			var edge := 0
			var piece := 0
			var light := 0.0
			for p in patch:
				for d in SIDES:
					if not patch.has(p + d):
						edge += 1
						var by := layer.get_pixelv((p + d).clamp(Vector2i.ZERO, size - Vector2i.ONE))
						if by.a > 0.5:
							piece += 1
							light += by.get_luminance()
			if piece * 10 >= edge * 6 and light > bright * piece:
				fill = patch
		for p in fill:
			_keep(painted, layer, p, origin, fit)
		kept += fill.size()
		var more: bool = fill.is_empty()
		while more:  # a patch of several closes from its edge inward
			more = false
			for p in on_body.duplicate():
				var round: Array = SIDES.filter(func(d): return Rect2i(Vector2i.ZERO, size).has_point(p + d) and layer.get_pixelv(p + d).a > 0.5)
				var light: float = round.reduce(func(sum, d): return sum + layer.get_pixelv(p + d).get_luminance(), 0.0)
				if round.size() >= 3 and light > bright * round.size():
					_keep(painted, layer, p, origin, fit)
					on_body.erase(p)
					kept += 1
					more = true
	return kept


## A hole of a few pixels on the body with the piece on every side is no opening: a glint, or a green speck (verdigris) taken for
## the mannequin. It takes the colour round it. Returns how many pixels.
static func _fill_pinholes(bare: Image, layer: Image) -> int:
	var open := {}
	for cy in bare.get_height():
		for cx in bare.get_width():
			if layer.get_pixel(cx, cy).a < 0.5:
				open[Vector2i(cx, cy)] = true
	var filled := 0
	while not open.is_empty():
		var patch := _patch(open, open.keys()[0], false)
		for p in patch:
			open.erase(p)
		if patch.size() > PINHOLE or patch.any(func(p): return bare.get_pixelv(p).a < 0.5):
			continue
		var sum := Color(0, 0, 0, 0)
		var count := 0
		for p in patch:
			for d in SIDES:
				if Rect2i(Vector2i.ZERO, bare.get_size()).has_point(p + d) and not patch.has(p + d):
					sum += layer.get_pixelv(p + d)
					count += 1
		for p in patch:
			layer.set_pixelv(p, Color(sum.r / count, sum.g / count, sum.b / count, 1.0))
		filled += patch.size()
	return filled


const PINHOLE := 5
const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
## A patch of white partly off the body and smaller than this is a gap closed in by the figure, not the background round it.
const GAP := 40
## A highlight lies in bright steel or pale cloth; white with darker things round it is a gap seen through (an arm's, beside the
## dark outline), and is left clear. Headwear has no gaps, so there any white closed in is a highlight.
const BRIGHT := 0.45
## A piece's bits farther than this from the body belong to the next figure of the sheet.
const NEAR := 3


static func _keep(painted: Image, layer: Image, p: Vector2i, origin: Vector2, fit: Dictionary) -> void:
	var c := _pixel(painted, _centre(p, origin, fit))
	layer.set_pixelv(p, Color(c.r, c.g, c.b, 1.0))


## The pixels of "cells" (a set of points) joined to "from", by their corners too or by their sides alone (a hole does not leak
## out through a slanting outline).
static func _patch(cells: Dictionary, from: Vector2i, corners := true) -> Array:
	var seen := {from: true}
	var out: Array = [from]
	var i := 0
	while i < out.size():
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				if not corners and dx != 0 and dy != 0:
					continue
				var q: Vector2i = out[i] + Vector2i(dx, dy)
				if cells.has(q) and not seen.has(q):
					seen[q] = true
					out.append(q)
		i += 1
	return out


## Takes out what the canvas caught of the sheet's next figures (2026-12-22: the tip of the helmet below, under the feet; the
## soles above, over the head): every group of pixels no part of which comes within NEAR of the body. Returns how many went.
static func _drop_neighbours(bare: Image, layer: Image) -> int:
	var cells := {}
	for cy in layer.get_height():
		for cx in layer.get_width():
			if layer.get_pixel(cx, cy).a > 0.5:
				cells[Vector2i(cx, cy)] = true
	var whole := Rect2i(Vector2i.ZERO, bare.get_size())
	var gone := 0
	while not cells.is_empty():
		var patch := _patch(cells, cells.keys()[0])
		var near := false
		for p in patch:
			cells.erase(p)
			for dx in range(-NEAR, NEAR + 1):
				for dy in range(-NEAR, NEAR + 1):
					if not near and whole.has_point(p + Vector2i(dx, dy)) and bare.get_pixelv(p + Vector2i(dx, dy)).a > 0.5:
						near = true
		if not near:
			for p in patch:
				layer.set_pixelv(p, Color(0, 0, 0, 0))
			gone += patch.size()
	return gone


## The last few pixels of the offset, settled on the painting's own grid: the offset whose blocks are the most even
## inside (a block read off-centre mixes two art pixels' colours), within 2 painting pixels of the fit found.
static func _settle(painted: Image, bare: Image, origin: Vector2, fit: Dictionary) -> Vector2:
	var area := bare.get_used_rect().grow(6).intersection(Rect2i(Vector2i.ZERO, bare.get_size()))
	var block: Vector2 = fit["scale"] * ZOOM
	var best := Vector2(fit["offset"])
	var least := INF
	for dx in range(-2, 3):
		for dy in range(-2, 3):
			var trial := {"scale": fit["scale"], "offset": Vector2(fit["offset"]) + Vector2(dx, dy)}
			var spread := 0.0
			for cy in range(area.position.y, area.end.y):
				for cx in range(area.position.x, area.end.x):
					var centre := _centre(Vector2i(cx, cy), origin, trial)
					var mean := Color(0, 0, 0)
					var samples: Array[Color] = []
					for i in 3:
						for j in 3:
							var c := _pixel(painted, centre + (Vector2(i, j) - Vector2.ONE) * block * 0.3)
							samples.append(c)
							mean += c
					mean /= 9.0
					for c in samples:
						spread += (c.r - mean.r) ** 2 + (c.g - mean.g) ** 2 + (c.b - mean.b) ** 2
			if spread < least - 0.0001 or (absf(spread - least) <= 0.0001 and absi(dx) + absi(dy) == 0):
				least = spread
				best = Vector2(fit["offset"]) + Vector2(dx, dy)
	return best


## The stretch from the mannequin's pixels to the painting's, checked: the scale and offset (in the painting's pixels) that
## put the most of the painting's greens on the bare body and the fewest off it. A small search around Gemini's own stretch.
static func register(painted: Image, bare: Image, origin: Vector2, stretch: Vector2, scales := 3, around := Vector2.ZERO,
		reach := 12, step := 3) -> Dictionary:
	var inside: Array[Vector2i] = []
	var outside: Array[Vector2i] = []
	var near := bare.get_used_rect().grow(3)
	for cy in range(near.position.y, near.end.y):
		for cx in range(near.position.x, near.end.x):
			if bare.get_pixel(cx, cy).a > 0.5:
				inside.append(Vector2i(cx, cy))
			else:
				outside.append(Vector2i(cx, cy))
	var best := {"score": -INF, "far": INF}
	# Four samples a pixel, near its block's corners, so a block read off-centre scores less: the best fit is the one that
	# keeps every corner in its block. Ties go to the fit nearest Gemini's own stretch.
	var corners := [Vector2(-0.35, -0.35), Vector2(0.35, -0.35), Vector2(-0.35, 0.35), Vector2(0.35, 0.35)]
	for sx in range(-scales, scales + 1):
		for sy in range(-scales, scales + 1):
			var scale := stretch * Vector2(1.0 + sx * 0.005, 1.0 + sy * 0.005)
			var block := scale * ZOOM
			for ox in range(-reach, reach + 1, step):
				for oy in range(-reach, reach + 1, step):
					var fit := {"scale": scale, "offset": around + Vector2(ox, oy)}
					var score := 0
					var covered := 0
					for p in inside:
						var centre := _centre(p, origin, fit)
						for d in corners:
							var k := _class_at(painted, centre + d * block)
							if k == GREEN:
								score += 1
							elif k == NOTHING:
								score -= 2
							if k != NOTHING:
								covered += 1
					for p in outside:
						var centre := _centre(p, origin, fit)
						for d in corners:
							if _class_at(painted, centre + d * block) == GREEN:
								score -= 2
					var far := absi(sx) + absi(sy) + (absi(ox) + absi(oy)) / 3.0
					if score > best["score"] or (score == best["score"] and far < best["far"]):
						best = {"score": score, "far": far, "scale": scale, "offset": around + Vector2(ox, oy),
							"match": 100 * covered / (inside.size() * corners.size())}
	return best


## The middle of a canvas pixel's block in the painting.
static func _centre(p: Vector2i, origin: Vector2, fit: Dictionary) -> Vector2:
	return (Vector2(p) - origin + Vector2(0.5, 0.5)) * ZOOM * Vector2(fit["scale"]) + Vector2(fit["offset"])


## One art pixel, read from the middle of its block: the layer's colour (the mean of its samples) when most samples are
## neither white nor green, else transparent.
static func _read(painted: Image, centre: Vector2, block: Vector2) -> Color:
	var sum := Color(0, 0, 0, 0)
	var count := 0
	var total := 0
	for i in SAMPLES:
		for j in SAMPLES:
			var t := Vector2(i, j) / (SAMPLES - 1) * 2.0 - Vector2.ONE
			var q := centre + t * block * SPREAD
			var c := _pixel(painted, q)
			total += 1
			if _class(c) == LAYER:
				sum += c
				count += 1
	if count * 2 <= total:
		return Color(0, 0, 0, 0)
	var mean := sum / count
	if mean.g > mean.r + 0.06 and mean.g > mean.b + 0.06:
		return Color(0, 0, 0, 0)  # the mannequin's dark green outline, blurred into the thing's edge by the JPEG
	return Color(mean.r, mean.g, mean.b, 1.0)


static func _class_at(painted: Image, q: Vector2) -> int:
	return _class(_pixel(painted, q))


static func _pixel(img: Image, q: Vector2) -> Color:
	var x := clampi(int(q.x), 0, img.get_width() - 1)
	var y := clampi(int(q.y), 0, img.get_height() - 1)
	return img.get_pixel(x, y)


## White (the background), the mannequin's greens (bright and dark), or the layer.
static func _class(c: Color) -> int:
	if minf(c.r, minf(c.g, c.b)) > 0.85:
		return NOTHING
	if c.g > c.r + 0.1 and c.g > c.b + 0.1:
		return GREEN
	return LAYER


## The layer on its idle, walk and hit, fitted frame by frame as tools/import_animations.gd fits PixelLab's layers.
## Each set's fitter and its frames' warp fields, kept for the run: they are the same for every layer of the set (the
## field is the slow part of fitting).
static var _fitters := {}


static func _fit_animations(set_id: String, set_dir: String, rest: Image, layer: Image, layer_name: String) -> void:
	if not _fitters.has(set_id):
		var fitter = AnimFit.new(rest)
		var anims := {}
		for anim in ["idle", "walk", "hit"]:
			var frames: Array = []
			var dir := ProjectSettings.globalize_path(ANIM_SOURCE).path_join(set_id).path_join(anim)
			while true:
				var f := load_image(dir.path_join("frame_%03d.png" % frames.size()))
				if f == null:
					break
				frames.append(f)
			if not frames.is_empty():
				anims[anim] = {"frames": frames, "fields": frames.map(func(f): return fitter.field(f))}
		_fitters[set_id] = {"fit": fitter, "anims": anims}
	var fit = _fitters[set_id]["fit"]
	var clipped := ["bottoms", "shoes"].has(layer_name.get_slice("-", 0))
	for anim in _fitters[set_id]["anims"]:
		var frames: Array = _fitters[set_id]["anims"][anim]["frames"]
		var fields: Array = _fitters[set_id]["anims"][anim]["fields"]
		var moved: Array = []
		for i in frames.size():
			var img: Image = fit.warp(layer, fields[i])
			if clipped:
				fit.clip(img, frames[i])
			moved.append(img)
		var size: Vector2i = moved[0].get_size()
		var strip := Image.create(size.x * moved.size(), size.y, false, Image.FORMAT_RGBA8)
		for i in moved.size():
			strip.blit_rect(moved[i], Rect2i(Vector2i.ZERO, size), Vector2i(size.x * i, 0))
		var out_dir := set_dir.path_join("anim").path_join(anim)
		DirAccess.make_dir_recursive_absolute(out_dir)
		strip.save_png(out_dir.path_join(layer_name + ".png"))
		print("%s %s: %d frames" % [layer_name, anim, moved.size()])


## The bare body with the layer on it, cropped to the figure and enlarged, beside the layer alone, to look at.
static func _check(bare: Image, layer: Image, path: String) -> void:
	var rect := bare.get_used_rect().merge(layer.get_used_rect()).grow(2)
	var dressed: Image = bare.get_region(rect)
	var alone := Image.create(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8)
	var piece := layer.get_region(rect)
	dressed.blend_rect(piece, Rect2i(Vector2i.ZERO, rect.size), Vector2i.ZERO)
	alone.blend_rect(piece, Rect2i(Vector2i.ZERO, rect.size), Vector2i.ZERO)
	var out := Image.create(rect.size.x * 2 + 2, rect.size.y, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.85, 0.85, 0.82))
	out.blend_rect(dressed, Rect2i(Vector2i.ZERO, rect.size), Vector2i.ZERO)
	out.blend_rect(alone, Rect2i(Vector2i.ZERO, rect.size), Vector2i(rect.size.x + 2, 0))
	out.resize(out.get_width() * 6, out.get_height() * 6, Image.INTERPOLATE_NEAREST)
	out.save_png(path)


static func load_image(path: String) -> Image:
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(path)
	if img == null:
		return null
	img.convert(Image.FORMAT_RGBA8)
	return img
