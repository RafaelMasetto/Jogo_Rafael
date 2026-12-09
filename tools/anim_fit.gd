extends RefCounted
## Fits paper-doll layers to an animation of the bare master (step 10, "the free way").
##
## PixelLab animates only the bare master. For each frame, a motion field says where each block of the body
## came from in the rest pose (the master's rotation, on which every item layer was drawn): block matching,
## BLOCK px blocks searched within +-SEARCH px, smoothed by a median, blocks without body taking the nearest
## body block's move. A layer is then pulled through the field (backward warp: no holes), and a point of the
## rest pose (a hand) is followed to the frame pixel whose source lands nearest it.
##
## It follows parts that slide, not parts that turn: animations must stay near the rest pose (see
## docs/world_art_prompts.md, "The free way"). Used by tools/import_animations.gd and tools/anim_fit_test.gd:
##   var fit = preload("res://tools/anim_fit.gd").new(rest_image)
##   var field: Array = fit.field(frame_image)
##   var moved: Image = fit.warp(layer_image, field)

const BLOCK := 4
const SEARCH := 10

var rest: Image
var w := 0
var h := 0


func _init(rest_pose: Image) -> void:
	rest = rest_pose
	w = rest.get_width()
	h = rest.get_height()


## Where each block of the frame came from in the rest pose: Array (rows) of Array (cols) of Vector2i, the
## offset to add to a frame pixel to find its rest pixel.
func field(f: Image) -> Array:
	var cols := ceili(w / float(BLOCK))
	var rows := ceili(h / float(BLOCK))
	var result: Array = []
	var known: Array = []
	for by in rows:
		var row: Array = []
		var krow: Array = []
		for bx in cols:
			var best := Vector2i.ZERO
			var found := false
			var opaque := 0
			for y in range(by * BLOCK, mini((by + 1) * BLOCK, h)):
				for x in range(bx * BLOCK, mini((bx + 1) * BLOCK, w)):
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
		result.append(row)
		known.append(krow)
	return _fill(_smooth(result, known), known)


## The layer pulled through the field: each frame pixel takes the layer's pixel where it came from.
func warp(layer: Image, fld: Array) -> Image:
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var d := move_at(fld, x, y)
			var sx := x + d.x
			var sy := y + d.y
			if sx >= 0 and sy >= 0 and sx < layer.get_width() and sy < layer.get_height():
				out.set_pixel(x, y, layer.get_pixel(sx, sy))
	return out


## Clears the layer's pixels farther than "reach" px from the frame's body: the bits a block drags along where
## two legs cross, left floating beside the feet. Used on the legs and feet layers.
func clip(layer: Image, body: Image, reach := 1) -> void:
	for y in h:
		for x in w:
			if layer.get_pixel(x, y).a == 0.0:
				continue
			var near := false
			for dy in range(-reach, reach + 1):
				for dx in range(-reach, reach + 1):
					var sx := x + dx
					var sy := y + dy
					if sx >= 0 and sy >= 0 and sx < w and sy < h and body.get_pixel(sx, sy).a > 0.5:
						near = true
			if not near:
				layer.set_pixel(x, y, Color(0, 0, 0, 0))


## Where a point of the rest pose went: the body pixel of the frame whose source lands nearest it.
func moved_point(f: Image, fld: Array, point: Vector2i) -> Vector2i:
	var best := point
	var best_d := INF
	for y in h:
		for x in w:
			if f.get_pixel(x, y).a > 0.5:
				var d := Vector2(Vector2i(x, y) + move_at(fld, x, y) - point).length_squared()
				if d < best_d:
					best_d = d
					best = Vector2i(x, y)
	return best


func mean_move(f: Image, fld: Array) -> float:
	var total := 0.0
	var n := 0
	for y in h:
		for x in w:
			if f.get_pixel(x, y).a > 0.5:
				total += Vector2(move_at(fld, x, y)).length()
				n += 1
	return total / maxf(n, 1)


func move_at(fld: Array, x: int, y: int) -> Vector2i:
	return fld[clampi(y / BLOCK, 0, fld.size() - 1)][clampi(x / BLOCK, 0, fld[0].size() - 1)]


## How badly a frame block matches the rest pose moved by (dx, dy): colour difference, and a full penalty
## where one is opaque and the other not.
func _cost(f: Image, bx: int, by: int, dx: int, dy: int) -> float:
	var total := 0.0
	var n := 0
	for y in range(by * BLOCK, mini((by + 1) * BLOCK, h)):
		for x in range(bx * BLOCK, mini((bx + 1) * BLOCK, w)):
			var a := f.get_pixel(x, y)
			var sx := x + dx
			var sy := y + dy
			var b := Color(0, 0, 0, 0)
			if sx >= 0 and sy >= 0 and sx < w and sy < h:
				b = rest.get_pixel(sx, sy)
			if (a.a > 0.5) != (b.a > 0.5):
				total += 1.5
			elif a.a > 0.5:
				total += absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)
			n += 1
	return total / maxf(n, 1)


## Median of each known block and its known neighbours, so one stray match does not tear a layer.
func _smooth(fld: Array, known: Array) -> Array:
	var out: Array = []
	for by in fld.size():
		var row: Array = []
		for bx in fld[by].size():
			if not known[by][bx]:
				row.append(fld[by][bx])
				continue
			var xs: Array = []
			var ys: Array = []
			for ny in range(by - 1, by + 2):
				for nx in range(bx - 1, bx + 2):
					if ny >= 0 and ny < fld.size() and nx >= 0 and nx < fld[ny].size() and known[ny][nx]:
						xs.append(fld[ny][nx].x)
						ys.append(fld[ny][nx].y)
			xs.sort()
			ys.sort()
			row.append(Vector2i(xs[xs.size() / 2], ys[ys.size() / 2]))
		out.append(row)
	return out


## Blocks with no body take the move of the nearest block that has some.
func _fill(fld: Array, known: Array) -> Array:
	var out: Array = []
	for by in fld.size():
		var row: Array = []
		for bx in fld[by].size():
			if known[by][bx]:
				row.append(fld[by][bx])
				continue
			var best := Vector2i.ZERO
			var best_d := INF
			for ny in fld.size():
				for nx in fld[ny].size():
					if known[ny][nx]:
						var d := float((nx - bx) * (nx - bx) + (ny - by) * (ny - by))
						if d < best_d:
							best_d = d
							best = fld[ny][nx]
			row.append(best)
		out.append(row)
	return out
