extends RefCounted
## Step 45c: lays a barding painted on the centaur at rest (tools/cut_centaur_gear.py, centaur/barding/cut/<sex>_<piece>.png) along the horse in every frame of its moves.
## Used by tools/import_centaurs.gd.
##
## The horse's back tells how: on each frame the line of its coat's topmost pixels, from the rump to the waist, is held against the one at rest. Lengthwise the piece is
## stretched between the rump and the waist; up and down each of its columns goes as the back goes there, by a line with three knots (the rump, the middle, the waist),
## so that it tilts and bends with a gallop and its pattern stays whole. In front of the waist it goes with the waist. The body of whoever wears it is never covered: the
## near arm passes before it, and where the arm hung at rest, a hole in the painting, the piece's own stuff is laid.

const CANVAS := Vector2i(120, 88)
## The coat's colours (the frames' palette), the row the back is never above, and the column of the waist at rest.
const COAT := [Color8(201, 168, 115), Color8(160, 127, 80), Color8(224, 192, 136), Color8(221, 203, 159)]
const BACK_FROM := 39
const BACK_TO := 64
const WAIST := 73
## A patch of skin smaller than this is a leg's light, not an arm.
const SKIN := 14
## Where the stuff for the arm's hole is taken from, the first of these that has some: so far left, so far up.
const PATCH := [[9, 1], [10, 1], [8, 1], [11, 2], [12, 2], [13, 2], [7, 0], [14, 3], [6, 0], [15, 3]]

var rest: Image
var _back := {}
var _rump := 0


func _init(rest_pose: Image) -> void:
	rest = rest_pose
	_back = back_of(rest)
	_rump = rump_of(_back)


## The piece as it was painted, ready to be laid: the painter's stray white specks off its edge, the hole of the near arm filled.
func whole(piece: Image) -> Image:
	var clean := piece.duplicate() as Image
	for y in CANVAS.y:
		for x in CANVAS.x:
			var c := piece.get_pixel(x, y)
			if c.a > 0.5 and minf(c.r, minf(c.g, c.b)) > 0.88 and _round(Vector2i(x, y)).any(func(p): return piece.get_pixelv(p).a < 0.5) \
					and _round(Vector2i(x, y)).all(func(p): return piece.get_pixelv(p).a < 0.5 or piece.get_pixelv(p).get_luminance() < 0.7):
				clean.set_pixel(x, y, Color(0, 0, 0, 0))
	var arm := _grown(_skin_of(rest))
	var out := clean.duplicate() as Image
	for y in range(BACK_FROM + 1, 72):
		var on: Array = range(CANVAS.x).filter(func(x): return clean.get_pixel(x, y).a > 0.5)
		if on.size() < 2:
			continue
		for x in range(int(on[0]) + 1, mini(int(on[-1]), WAIST)):
			if clean.get_pixel(x, y).a > 0.5 or not arm.has(Vector2i(x, y)):
				continue
			for by in PATCH:
				var c := clean.get_pixel(x - int(by[0]), y - int(by[1]))
				if c.a > 0.5:
					out.set_pixel(x, y, c)
					break
	return out


## The columns of the rump on the frames of a move, each the middle one of itself and its neighbours: one frame misread does not make the piece jump. "loop": the last
## frame leads into the first.
func rumps(frames: Array, loop: bool) -> Array:
	var found: Array = frames.map(func(f): return rump_of(back_of(f)))
	var out: Array = []
	for i in found.size():
		var three: Array = [-1, 0, 1].map(func(k): return found[posmod(i + k, found.size()) if loop else clampi(i + k, 0, found.size() - 1)])
		three.sort()
		out.append(three[1])
	return out


## A piece (whole) on a frame: "waist", how far the waist has gone from the rest pose; "rump", the column of the rump there.
func lay(piece: Image, frame: Image, waist: Vector2i, rump: int) -> Image:
	var knots := _knots(back_of(frame), rump, waist)
	var skin := _skin_of(frame)
	var arm := _grown(skin)
	var out := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	for x in CANVAS.x:
		var from := x - waist.x
		if x < WAIST + waist.x:
			from = _rump + (roundi((x - rump) * float(WAIST - _rump) / float(WAIST + waist.x - rump)) if x >= rump else x - rump)
		if from < 0 or from >= CANVAS.x:
			continue
		var by := roundi(_along(knots, from))
		for y in CANVAS.y:
			var p := Vector2i(x, y)
			if y - by < 0 or y - by >= CANVAS.y or piece.get_pixel(from, y - by).a < 0.5 or skin.has(p):
				continue
			var here := frame.get_pixelv(p)
			if arm.has(p) and here.a > 0.5 and here.r + here.g + here.b < 0.43:
				continue  # the arm's own outline
			if here.a > 0.5 or _round(p).any(func(q): return frame.get_pixelv(q).a > 0.5):
				out.set_pixelv(p, piece.get_pixel(from, y - by))
	return out


## The line of the back: column -> the row of its topmost coat, away from any arm.
func back_of(f: Image) -> Dictionary:
	var arm := _grown(_skin_of(f))
	var back := {}
	for x in range(20, WAIST - 1):
		var rows: Array = range(BACK_FROM, BACK_TO).filter(func(y): return _is_coat(f.get_pixel(x, y)) and not arm.has(Vector2i(x, y)))
		if rows.size() >= 2:
			back[x] = int(rows[0])
	return back


## The column where the back begins: the first of four together that are up at its height.
func rump_of(back: Dictionary) -> int:
	var rows: Array = back.keys().filter(func(x): return x >= 30 and x <= 62).map(func(x): return back[x])
	rows.sort()
	rows = rows.slice(0, 8)
	if rows.is_empty():
		return _rump
	var low: float = (rows[(rows.size() - 1) / 2] + rows[rows.size() / 2]) / 2.0 + 5.0
	for x in range(20, WAIST):
		if range(4).all(func(k): return back.has(x + k) and back[x + k] <= low):
			return x
	return _rump


## How far down the back has gone at the rump, in the middle and at the waist: least squares over its columns, those far off the line counting less each round; the waist
## is known.
func _knots(back: Dictionary, rump: int, waist: Vector2i) -> Array:
	var points: Array = []
	for x in range(_rump + 2, WAIST - 9):
		var on := roundi(rump + (x - _rump) * float(WAIST + waist.x - rump) / float(WAIST - _rump))
		if _back.has(x) and back.has(on):
			points.append([_shares(x), float(back[on] - _back[x]), 1.0])
	points.append([[0.0, 0.0, 6.0], 6.0 * waist.y, 1.0])
	var at := [float(waist.y), float(waist.y), float(waist.y)]
	for _i in 12:
		var m := [[0.001, 0.0, 0.0], [0.0, 0.001, 0.0], [0.0, 0.0, 0.001]]
		var v := [0.0, 0.0, 0.0]
		for p in points:
			for i in 3:
				v[i] += p[0][i] * p[1] * p[2]
				for j in 3:
					m[i][j] += p[0][i] * p[0][j] * p[2]
		at = _solve(m, v)
		for p in points.slice(0, -1):
			p[2] = 1.0 / maxf(1.0, absf(p[0][0] * at[0] + p[0][1] * at[1] + p[0][2] * at[2] - p[1]))
	return at


## How much of each knot a column at rest goes by.
func _shares(x: int) -> Array:
	var t := clampf((x - _rump) / float(WAIST - _rump), 0.0, 1.0) * 2.0
	return [1.0 - t, t, 0.0] if t <= 1.0 else [0.0, 2.0 - t, t - 1.0]


func _along(knots: Array, x: int) -> float:
	var s := _shares(x)
	return s[0] * knots[0] + s[1] * knots[1] + s[2] * knots[2]


static func _solve(m: Array, v: Array) -> Array:
	for i in 3:
		for j in 3:
			if j == i:
				continue
			var k: float = m[j][i] / m[i][i]
			for c in 3:
				m[j][c] -= k * m[i][c]
			v[j] -= k * v[i]
	return [v[0] / m[0][0], v[1] / m[1][1], v[2] / m[2][2]]


static func _is_coat(c: Color) -> bool:
	return c.a > 0.5 and COAT.any(func(k): return absf(c.r - k.r) + absf(c.g - k.g) + absf(c.b - k.b) < 0.157)


static func _round(p: Vector2i) -> Array:
	return [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN].map(func(d): return p + d).filter(func(q): return Rect2i(Vector2i.ZERO, CANVAS).has_point(q))


## The skin of the human half, a set of points: patches of it, not single lights on a leg.
var _skins := {}


func _skin_of(f: Image) -> Dictionary:
	if _skins.has(f):
		return _skins[f]
	var left := {}
	for y in CANVAS.y:
		for x in CANVAS.x:
			var c := f.get_pixel(x, y)
			if c.a > 0.5 and c.r > 0.5 and c.r - c.b > 0.17 and c.g < c.r * (0.83 if c.r > 0.9 else 0.75):  # (its brightest lights are paler than any coat)
				left[Vector2i(x, y)] = true
	var out := {}
	while not left.is_empty():
		var todo: Array = [left.keys()[0]]
		left.erase(todo[0])
		var patch: Array = []
		while not todo.is_empty():
			var p: Vector2i = todo.pop_back()
			patch.append(p)
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var q := p + Vector2i(dx, dy)
					if left.has(q):
						left.erase(q)
						todo.append(q)
		if patch.size() >= SKIN:
			for p in patch:
				out[p] = true
	_skins[f] = out
	return out


static func _grown(points: Dictionary) -> Dictionary:
	var out := points.duplicate()
	for p in points:
		for q in _round(p):
			out[q] = true
	return out
