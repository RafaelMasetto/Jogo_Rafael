extends SceneTree
## Step 10b, the free test: can today's paper-doll layers follow an animation of the bare master without
## PixelLab drawing them on every frame?
##
## For each frame of the bare animation, a motion field says where each block of the body came from in the
## rest pose (the master's rotation, on which every item was drawn): block matching, BLOCK px blocks, searched
## within +-SEARCH px, then smoothed. Each item layer is pulled through that field (backward warp, so no holes);
## blocks with no body (a hood's edge, a sleeve past the arm) take the nearest body block's move. The weapon is
## placed at the hand: the frame pixel whose source lands nearest the rest pose's hand.
##
## Writes a sheet: today's figure at 1.5x and 2x, then the bare frames, then the dressed frames, at 2x.
## Usage: godot --headless --path . --script res://tools/anim_fit_test.gd -- [--frames=DIR] [--set=human_male]
##        [--items=bottoms-wool-trousers,shoes-leather-boots,top-gambeson,hair-hair-1-short-beard,head-hood]
##        [--weapon=short_sword] [--out=FILE.png] [--strip=FILE.png] [--zoom=2] [--clip=bottoms,shoes]

const BLOCK := 4
const SEARCH := 10
const BACKGROUND := Color8(38, 36, 34)

var _rest: Image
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
	_rest = _load(frames_dir.path_join("rest.png"))
	var game_bare := _load(set_dir + "bare.png")
	if _rest == null or game_bare == null:
		push_error("missing rest.png or the set's bare.png")
		quit(1)
		return
	_w = _rest.get_width()
	_h = _rest.get_height()
	print("rest %dx%d, game bare %dx%d, same pixels: %s" % [_w, _h, game_bare.get_width(), game_bare.get_height(),
		_same(_rest, game_bare)])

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
	var hand := _near_hand(_rest)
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

	var today := _dress(_rest, layers, weapon, hand)
	var dressed: Array = []
	for f in frames:
		var field := _field(f)
		var img: Image = f.duplicate()
		for k in layers.size():
			var moved := _warp(layers[k], field)
			if clipped[k]:
				_clip(moved, f, 1)
			_stack(img, moved)
		var h := _moved_hand(f, field, hand)
		if weapon != null:
			_place_weapon(img, weapon, h)
		dressed.append(img)
		print("frame %d: mean move %.2f px, hand at %s" % [dressed.size() - 1, _mean_move(f, field), h])

	_save_sheet(out, today, frames, dressed)
	if strip_out != "":
		var strip := Image.create(_w * dressed.size(), _h, false, Image.FORMAT_RGBA8)
		for k in dressed.size():
			strip.blit_rect(dressed[k], Rect2i(0, 0, _w, _h), Vector2i(k * _w, 0))
		strip.save_png(ProjectSettings.globalize_path(strip_out))
	quit(0)


## Where each block of the frame came from in the rest pose: Array (rows) of Array (cols) of Vector2i, the
## offset to add to a frame pixel to find its rest pixel.
func _field(f: Image) -> Array:
	var cols := ceili(_w / float(BLOCK))
	var rows := ceili(_h / float(BLOCK))
	var field: Array = []
	var known: Array = []
	for by in rows:
		var row: Array = []
		var krow: Array = []
		for bx in cols:
			var best := Vector2i.ZERO
			var found := false
			var opaque := 0
			for y in range(by * BLOCK, mini((by + 1) * BLOCK, _h)):
				for x in range(bx * BLOCK, mini((bx + 1) * BLOCK, _w)):
					if f.get_pixel(x, y).a > 0.5:
						opaque += 1
			if opaque >= 3:
				var best_cost := INF
				for dy in range(-SEARCH, SEARCH + 1):
					for dx in range(-SEARCH, SEARCH + 1):
						var cost := _cost(f, bx, by, dx, dy) + 0.02 * (absi(dx) + absi(dy))
						if cost < best_cost:
							best_cost = cost
							best = Vector2i(dx, dy)
				found = true
			row.append(best)
			krow.append(found)
		field.append(row)
		known.append(krow)
	field = _smooth(field, known)
	return _fill(field, known)


## How badly a frame block matches the rest pose moved by (dx, dy): colour difference, and a full penalty
## where one is opaque and the other not.
func _cost(f: Image, bx: int, by: int, dx: int, dy: int) -> float:
	var total := 0.0
	var n := 0
	for y in range(by * BLOCK, mini((by + 1) * BLOCK, _h)):
		for x in range(bx * BLOCK, mini((bx + 1) * BLOCK, _w)):
			var a := f.get_pixel(x, y)
			var sx := x + dx
			var sy := y + dy
			var b := Color(0, 0, 0, 0)
			if sx >= 0 and sy >= 0 and sx < _w and sy < _h:
				b = _rest.get_pixel(sx, sy)
			if (a.a > 0.5) != (b.a > 0.5):
				total += 1.5
			elif a.a > 0.5:
				total += absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)
			n += 1
	return total / maxf(n, 1)


## Median of each known block and its known neighbours, so one stray match does not tear a layer.
func _smooth(field: Array, known: Array) -> Array:
	var out: Array = []
	for by in field.size():
		var row: Array = []
		for bx in field[by].size():
			if not known[by][bx]:
				row.append(field[by][bx])
				continue
			var xs: Array = []
			var ys: Array = []
			for ny in range(by - 1, by + 2):
				for nx in range(bx - 1, bx + 2):
					if ny >= 0 and ny < field.size() and nx >= 0 and nx < field[ny].size() and known[ny][nx]:
						xs.append(field[ny][nx].x)
						ys.append(field[ny][nx].y)
			xs.sort()
			ys.sort()
			row.append(Vector2i(xs[xs.size() / 2], ys[ys.size() / 2]))
		out.append(row)
	return out


## Blocks with no body take the move of the nearest block that has some.
func _fill(field: Array, known: Array) -> Array:
	var out: Array = []
	for by in field.size():
		var row: Array = []
		for bx in field[by].size():
			if known[by][bx]:
				row.append(field[by][bx])
				continue
			var best := Vector2i.ZERO
			var best_d := INF
			for ny in field.size():
				for nx in field[ny].size():
					if known[ny][nx]:
						var d := float((nx - bx) * (nx - bx) + (ny - by) * (ny - by))
						if d < best_d:
							best_d = d
							best = field[ny][nx]
			row.append(best)
		out.append(row)
	return out


func _move_at(field: Array, x: int, y: int) -> Vector2i:
	return field[clampi(y / BLOCK, 0, field.size() - 1)][clampi(x / BLOCK, 0, field[0].size() - 1)]


## The layer pulled through the field: each frame pixel takes the layer's pixel where it came from.
func _warp(layer: Image, field: Array) -> Image:
	var out := Image.create(_w, _h, false, Image.FORMAT_RGBA8)
	for y in _h:
		for x in _w:
			var d := _move_at(field, x, y)
			var sx := x + d.x
			var sy := y + d.y
			if sx >= 0 and sy >= 0 and sx < layer.get_width() and sy < layer.get_height():
				out.set_pixel(x, y, layer.get_pixel(sx, sy))
	return out


## Clears the layer's pixels farther than "reach" px from the frame's body: the bits a block drags along
## where two legs cross, left floating beside the feet.
func _clip(layer: Image, body: Image, reach: int) -> void:
	for y in _h:
		for x in _w:
			if layer.get_pixel(x, y).a == 0.0:
				continue
			var near := false
			for dy in range(-reach, reach + 1):
				for dx in range(-reach, reach + 1):
					var sx := x + dx
					var sy := y + dy
					if sx >= 0 and sy >= 0 and sx < _w and sy < _h and body.get_pixel(sx, sy).a > 0.5:
						near = true
			if not near:
				layer.set_pixel(x, y, Color(0, 0, 0, 0))


func _mean_move(f: Image, field: Array) -> float:
	var total := 0.0
	var n := 0
	for y in _h:
		for x in _w:
			if f.get_pixel(x, y).a > 0.5:
				total += Vector2(_move_at(field, x, y)).length()
				n += 1
	return total / maxf(n, 1)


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


## Where the rest pose's hand went: the body pixel of the frame whose source lands nearest it.
func _moved_hand(f: Image, field: Array, hand: Vector2i) -> Vector2i:
	var best := hand
	var best_d := INF
	for y in _h:
		for x in _w:
			if f.get_pixel(x, y).a > 0.5:
				var src := Vector2i(x, y) + _move_at(field, x, y)
				var d := Vector2(src - hand).length_squared()
				if d < best_d:
					best_d = d
					best = Vector2i(x, y)
	return best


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
## at 2x; row 3 the dressed frames at 2x.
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


func _same(a: Image, b: Image) -> bool:
	if a.get_size() != b.get_size():
		return false
	for y in a.get_height():
		for x in a.get_width():
			if not a.get_pixel(x, y).is_equal_approx(b.get_pixel(x, y)):
				return false
	return true


func _load(path: String) -> Image:
	var abs_path := ProjectSettings.globalize_path(path)
	if not FileAccess.file_exists(abs_path):
		return null
	var img := Image.load_from_file(abs_path)
	if img == null:
		return null
	img.convert(Image.FORMAT_RGBA8)
	return img
