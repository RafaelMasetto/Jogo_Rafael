extends SceneTree
## Step 10b, the free test: can today's paper-doll layers follow an animation of the bare master without
## PixelLab drawing them on every frame? The fitting itself is tools/anim_fit.gd; this draws a sheet to look at:
## today's figure at 1.5x and 2x, then the bare frames, then the dressed frames.
## The weapon goes to the moved near hand, held level as the game does.
## Usage: godot --headless --path . --script res://tools/anim_fit_test.gd -- [--frames=DIR] [--set=human_male]
##        [--items=bottoms-wool-trousers,shoes-leather-boots,top-gambeson,hair-hair-1-short-beard,head-hood]
##        [--weapon=short_sword] [--out=FILE.png] [--strip=FILE.png] [--zoom=2] [--clip=bottoms,shoes]

const AnimFit := preload("res://tools/anim_fit.gd")
const BACKGROUND := Color8(38, 36, 34)

var _w := 0
var _h := 0
## Scale of the sheet's frame rows (--zoom=N); row 1 always shows 1.5x and 2x.
var _zoom := 2.0


func _init() -> void:
	var frames_dir := "res://art_source/pixellab/step10/idle"
	var set_id := "human_male"
	var items := PackedStringArray(["bottoms-wool-trousers", "shoes-leather-boots", "top-gambeson",
		"hair-hair-1-short-beard", "head-hood"])
	var weapon_name := "short_sword"
	var out := "res://art_source/pixellab/step10/fit_test.png"
	var strip_out := ""
	## Layers (by name prefix, e.g. "bottoms,shoes") kept only on or next to the frame's body (--clip=).
	var clip := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		var value := a.get_slice("=", 1)
		if a.begins_with("--frames="):
			frames_dir = value
		elif a.begins_with("--set="):
			set_id = value
		elif a.begins_with("--items="):
			items = value.split(",")
		elif a.begins_with("--weapon="):
			weapon_name = value
		elif a.begins_with("--out="):
			out = value
		elif a.begins_with("--zoom="):
			_zoom = float(value)
		elif a.begins_with("--clip="):
			clip = value.split(",")
		elif a.begins_with("--strip="):
			strip_out = value

	var set_dir := "res://assets/units/paperdoll/%s/" % set_id
	var rest := _load(frames_dir.path_join("rest.png"))
	if rest == null:
		push_error("missing rest.png in " + frames_dir)
		quit(1)
		return
	var fit = AnimFit.new(rest)
	_w = fit.w
	_h = fit.h

	var layers: Array = []
	var clipped: Array = []
	for name in items:
		var img := _load(set_dir + name + ".png")
		if img == null:
			push_warning("no layer " + name)
		else:
			layers.append(img)
			clipped.append(clip.has(name.get_slice("-", 0)))
	var weapon := _load("res://assets/units/weapons/%s.png" % weapon_name)
	var hand := _near_hand(rest)
	print("near hand at rest: ", hand)

	var frames: Array = []
	var i := 0
	while true:
		var f := _load(frames_dir.path_join("frame_%03d.png" % i))
		if f == null:
			break
		frames.append(f)
		i += 1
	if frames.is_empty():
		push_error("no frames in " + frames_dir)
		quit(1)
		return

	var today := _dress(rest, layers, weapon, hand)
	var dressed: Array = []
	for f in frames:
		var field: Array = fit.field(f)
		var img: Image = f.duplicate()
		for k in layers.size():
			var moved: Image = fit.warp(layers[k], field)
			if clipped[k]:
				fit.clip(moved, f)
			_stack(img, moved)
		var h: Vector2i = fit.moved_point(f, field, hand)
		if weapon != null:
			_place_weapon(img, weapon, h)
		dressed.append(img)
		print("frame %d: mean move %.2f px, hand at %s" % [dressed.size() - 1, fit.mean_move(f, field), h])

	_save_sheet(out, today, frames, dressed)
	if strip_out != "":
		var strip := Image.create(_w * dressed.size(), _h, false, Image.FORMAT_RGBA8)
		for k in dressed.size():
			strip.blit_rect(dressed[k], Rect2i(0, 0, _w, _h), Vector2i(k * _w, 0))
		strip.save_png(ProjectSettings.globalize_path(strip_out))
	quit(0)


## The near hand in the rest pose, as the game finds it (Paperdoll._hands): the lowest point of the left arm.
func _near_hand(bare: Image) -> Vector2i:
	var used := bare.get_used_rect()
	var top := used.position.y
	var height := used.size.y
	var from := top + int(height * 0.42)
	var to := top + int(height * 0.72)
	var left := _w
	for y in range(from, to):
		for x in _w:
			if bare.get_pixel(x, y).a > 0.5:
				left = mini(left, x)
	var lowest := from
	for y in range(from, to):
		for x in range(left, left + 3):
			if bare.get_pixel(x, y).a > 0.5:
				lowest = y
	return Vector2i(left + 2, lowest - 1)


func _dress(body: Image, layers: Array, weapon: Image, hand: Vector2i) -> Image:
	var img: Image = body.duplicate()
	for layer in layers:
		_stack(img, layer)
	if weapon != null:
		_place_weapon(img, weapon, hand)
	return img


## Held level in the near hand, pointing at the enemy, as the game does (Paperdoll._held), grip 4 px up.
func _place_weapon(img: Image, weapon: Image, hand: Vector2i) -> void:
	var w: Image = weapon.duplicate()
	w.rotate_90(CLOCKWISE)
	img.blend_rect(w, Rect2i(Vector2i.ZERO, w.get_size()), hand - Vector2i(4, w.get_height() / 2))


func _stack(img: Image, layer: Image) -> void:
	img.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), Vector2i.ZERO)


## The sheet: row 1 today's figure at 1.5x (nearest, as the game draws it) and at 2x; row 2 the bare frames
## at the zoom; row 3 the dressed frames at the zoom.
func _save_sheet(path: String, today: Image, frames: Array, dressed: Array) -> void:
	var cell := int(_w * maxf(_zoom, 2.0)) + 8
	var cols := maxi(frames.size(), 2)
	var sheet := Image.create(cell * cols + 8, int(_h * 2 + 8) + int(_h * _zoom + 8) * 2 + 8, false, Image.FORMAT_RGBA8)
	sheet.fill(BACKGROUND)
	var a := _scaled(today, 1.5)
	sheet.blend_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i(8, 8 + (_h * 2 - a.get_height())))
	var b := _scaled(today, 2.0)
	sheet.blend_rect(b, Rect2i(Vector2i.ZERO, b.get_size()), Vector2i(8 + cell, 8))
	for k in frames.size():
		var f := _scaled(frames[k], _zoom)
		sheet.blend_rect(f, Rect2i(Vector2i.ZERO, f.get_size()), Vector2i(8 + k * cell, 8 + (_h * 2 + 8)))
		var d := _scaled(dressed[k], _zoom)
		sheet.blend_rect(d, Rect2i(Vector2i.ZERO, d.get_size()), Vector2i(8 + k * cell, 8 + (_h * 2 + 8) + int(_h * _zoom + 8)))
	sheet.save_png(ProjectSettings.globalize_path(path))
	print("wrote ", path)


## Nearest-neighbour scaling, as the game's canvas does (1.5 gives uneven pixels on purpose).
func _scaled(img: Image, s: float) -> Image:
	var out := Image.create(int(img.get_width() * s), int(img.get_height() * s), false, Image.FORMAT_RGBA8)
	for y in out.get_height():
		for x in out.get_width():
			out.set_pixel(x, y, img.get_pixel(int(x / s), int(y / s)))
	return out


func _load(path: String) -> Image:
	var abs_path := ProjectSettings.globalize_path(path)
	if not FileAccess.file_exists(abs_path):
		return null
	var img := Image.load_from_file(abs_path)
	if img == null:
		return null
	img.convert(Image.FORMAT_RGBA8)
	return img
