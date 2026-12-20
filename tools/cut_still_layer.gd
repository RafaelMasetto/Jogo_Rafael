extends SceneTree
## The Gemini figures pilot (2026-12-20, art_source/gemini/gemini_figures_pilot_prompts.md): cuts a still paper-doll layer
## that Gemini painted over a set's still mannequin (tools/make_mannequin.gd on art_source/gemini/figures/refs/<set>_bare.png)
## back onto the set's canvas, and fits it to the set's idle, walk and hit as tools/import_animations.gd fits PixelLab's
## layers (without rewriting anims.json, which also holds the Gemini clips). Writes
##   assets/units/paperdoll/<set>/<layer>.png                 the layer, on the set's canvas
##   assets/units/paperdoll/<set>/anim/<idle|walk|hit>/<layer>.png   the layer fitted to each frame
##   <painted>_check.png                                      the bare body with the layer, six times, to look at
## The paper doll then draws the item with it in that set (Paperdoll.set_layers: a set's own "top-<id>" or "head-<look>").
##
## How it reads the picture: the mannequin is the set's bare body enlarged six times, and Gemini gives it back stretched to
## its own size, so each art pixel of the canvas is a block of the painting. The stretch is checked by the mannequin's
## greens (a small search around it, scored on where the bare body is and is not); then each art pixel is read from the
## middle of its block: white or green is nothing, anything else is the layer, its colour the mean of what is there.
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_still_layer.gd -- PAINTED MANNEQUIN SET LAYER
## e.g. -- art_source/gemini/pilot/elf_female_top-chainmail.jpeg art_source/gemini/pilot/elf_female_still_mannequin.png elf_female top-chainmail
## Then let Godot import the new pictures (--import).

const AnimFit := preload("res://tools/anim_fit.gd")
const ANIM_SOURCE := "res://art_source/pixellab/anims/"
const OUT := "res://assets/units/paperdoll/"
## The refs are the bare body enlarged this many times.
const ZOOM := 6
## Samples across the middle of a block, each way, and how far out from the centre they go (a fraction of the block).
const SAMPLES := 5
const SPREAD := 0.3

const NOTHING := 0
const LAYER := 1
const GREEN := 2


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	if args.size() != 4:
		push_error("give PAINTED MANNEQUIN SET LAYER")
		quit(1)
		return
	var painted := _load(_abs(args[0]))
	var mannequin := _load(_abs(args[1]))
	var set_id := str(args[2])
	var layer_name := str(args[3])
	var set_dir := ProjectSettings.globalize_path(OUT + set_id)
	var bare := _load(set_dir.path_join("bare.png"))
	if painted == null or mannequin == null or bare == null:
		push_error("cannot load the painting, the mannequin or %s/bare.png" % set_id)
		quit(1)
		return
	# Where the mannequin's picture sits on the canvas: its figure is the bare body's, ZOOM times.
	var body := bare.get_used_rect()
	var drawn := _non_white(mannequin)
	if drawn.size != body.size * ZOOM:
		push_error("the mannequin's figure is %s, not %s times the bare body's %s" % [drawn.size, ZOOM, body.size])
		quit(1)
		return
	var origin := Vector2(body.position) - Vector2(drawn.position) / ZOOM  # the canvas point at the mannequin's (0, 0)
	var stretch := Vector2(painted.get_size()) / Vector2(mannequin.get_size())
	var fit := _register(painted, bare, origin, stretch)
	print("%s: block %.2f x %.2f, offset %s, %d%% of the body's samples green or covered" % [
		layer_name, fit["scale"].x * ZOOM, fit["scale"].y * ZOOM, fit["offset"], fit["match"]])
	var layer := Image.create(bare.get_width(), bare.get_height(), false, Image.FORMAT_RGBA8)
	var pixels := 0
	for cy in bare.get_height():
		for cx in bare.get_width():
			var c := _read(painted, _centre(Vector2i(cx, cy), origin, fit), fit["scale"] * ZOOM)
			if c.a > 0.0:
				layer.set_pixel(cx, cy, c)
				pixels += 1
	if pixels == 0:
		push_error("%s: nothing but white and green in the painting" % layer_name)
		quit(1)
		return
	layer.save_png(set_dir.path_join(layer_name + ".png"))
	print("%s: %d pixels, %s" % [layer_name, pixels, layer.get_used_rect()])
	_check(bare, layer, _abs(args[0]).get_basename() + "_check.png")
	_fit_animations(set_id, set_dir, bare, layer, layer_name)
	quit(0)


## The stretch from the mannequin's pixels to the painting's, checked: the scale and offset (in the painting's pixels) that
## put the most of the painting's greens on the bare body and the fewest off it. A small search around Gemini's own stretch.
func _register(painted: Image, bare: Image, origin: Vector2, stretch: Vector2) -> Dictionary:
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
	for sx in range(-3, 4):
		for sy in range(-3, 4):
			var scale := stretch * Vector2(1.0 + sx * 0.005, 1.0 + sy * 0.005)
			var block := scale * ZOOM
			for ox in range(-12, 13, 3):
				for oy in range(-12, 13, 3):
					var fit := {"scale": scale, "offset": Vector2(ox, oy)}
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
						best = {"score": score, "far": far, "scale": scale, "offset": Vector2(ox, oy),
							"match": 100 * covered / (inside.size() * corners.size())}
	return best


## The middle of a canvas pixel's block in the painting.
func _centre(p: Vector2i, origin: Vector2, fit: Dictionary) -> Vector2:
	return (Vector2(p) - origin + Vector2(0.5, 0.5)) * ZOOM * Vector2(fit["scale"]) + Vector2(fit["offset"])


## One art pixel, read from the middle of its block: the layer's colour (the mean of its samples) when most samples are
## neither white nor green, else transparent.
func _read(painted: Image, centre: Vector2, block: Vector2) -> Color:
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


func _class_at(painted: Image, q: Vector2) -> int:
	return _class(_pixel(painted, q))


func _pixel(img: Image, q: Vector2) -> Color:
	var x := clampi(int(q.x), 0, img.get_width() - 1)
	var y := clampi(int(q.y), 0, img.get_height() - 1)
	return img.get_pixel(x, y)


## White (the background), the mannequin's greens (bright and dark), or the layer.
func _class(c: Color) -> int:
	if minf(c.r, minf(c.g, c.b)) > 0.85:
		return NOTHING
	if c.g > c.r + 0.1 and c.g > c.b + 0.1:
		return GREEN
	return LAYER


## The layer on its idle, walk and hit, fitted frame by frame as tools/import_animations.gd fits PixelLab's layers.
func _fit_animations(set_id: String, set_dir: String, rest: Image, layer: Image, layer_name: String) -> void:
	var fit = AnimFit.new(rest)
	var clipped := ["bottoms", "shoes"].has(layer_name.get_slice("-", 0))
	for anim in ["idle", "walk", "hit"]:
		var frames: Array = []
		var dir := ProjectSettings.globalize_path(ANIM_SOURCE).path_join(set_id).path_join(anim)
		while true:
			var f := _load(dir.path_join("frame_%03d.png" % frames.size()))
			if f == null:
				break
			frames.append(f)
		if frames.is_empty():
			continue
		var moved: Array = []
		for f in frames:
			var img: Image = fit.warp(layer, fit.field(f))
			if clipped:
				fit.clip(img, f)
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
func _check(bare: Image, layer: Image, path: String) -> void:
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


func _non_white(img: Image) -> Rect2i:
	var lo := Vector2i(img.get_width(), img.get_height())
	var hi := Vector2i(-1, -1)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if minf(c.r, minf(c.g, c.b)) < 0.9 and c.a > 0.5:
				lo = Vector2i(mini(lo.x, x), mini(lo.y, y))
				hi = Vector2i(maxi(hi.x, x), maxi(hi.y, y))
	return Rect2i(lo, hi - lo + Vector2i.ONE)


func _load(path: String) -> Image:
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(path)
	if img == null:
		return null
	img.convert(Image.FORMAT_RGBA8)
	return img


func _abs(path: String) -> String:
	return path if path.is_absolute_path() else ProjectSettings.globalize_path("res://" + path)
