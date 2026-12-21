extends RefCounted
## Clearing the white around a figure on a Gemini sheet, shared by the cutters of painted sheets on white
## (tools/cut_beast_sheet.gd, tools/cut_body_sheet.gd).


## The white around the figure made clear: a flood from the image's edges through near-white pixels only, then any
## enclosed patch of white at least `min_patch` pixels big (between the legs, under an arm: too big to be a highlight).
static func clear(img: Image, white_floor: float = 0.88, min_patch: int = 20) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var stack: Array[Vector2i] = []
	for x in w:
		stack.append(Vector2i(x, 0))
		stack.append(Vector2i(x, h - 1))
	for y in h:
		stack.append(Vector2i(0, y))
		stack.append(Vector2i(w - 1, y))
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or seen[p.y * w + p.x]:
			continue
		seen[p.y * w + p.x] = 1
		if not is_white(img.get_pixel(p.x, p.y), white_floor):
			continue
		img.set_pixel(p.x, p.y, Color(0.1, 0.06, 0.04, 0.0))
		stack.append(p + Vector2i.RIGHT)
		stack.append(p + Vector2i.LEFT)
		stack.append(p + Vector2i.DOWN)
		stack.append(p + Vector2i.UP)
	for y in h:
		for x in w:
			if seen[y * w + x] or not is_white(img.get_pixel(x, y), white_floor):
				continue
			var patch: Array[Vector2i] = []
			var todo: Array[Vector2i] = [Vector2i(x, y)]
			while not todo.is_empty():
				var p: Vector2i = todo.pop_back()
				if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or seen[p.y * w + p.x] or not is_white(img.get_pixel(p.x, p.y), white_floor):
					continue
				seen[p.y * w + p.x] = 1
				patch.append(p)
				todo.append_array([p + Vector2i.RIGHT, p + Vector2i.LEFT, p + Vector2i.DOWN, p + Vector2i.UP])
			if patch.size() >= min_patch:
				for p in patch:
					img.set_pixel(p.x, p.y, Color(0.1, 0.06, 0.04, 0.0))
	return img


## The sheet's white (and the near-white of its edges), never a cream fur or a pale skin.
static func is_white(c: Color, white_floor: float = 0.88) -> bool:
	return minf(c.r, minf(c.g, c.b)) >= white_floor and maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) <= 0.08


## A frame shrunk by `scale` with hard edges: each pixel either the painted colour, opaque, or clear.
static func shrink(frame: Image, scale: float) -> Image:
	var used := frame.get_used_rect()
	var part := frame.get_region(used)
	part.resize(maxi(1, roundi(used.size.x * scale)), maxi(1, roundi(used.size.y * scale)), Image.INTERPOLATE_CUBIC)
	for y in part.get_height():
		for x in part.get_width():
			var c := part.get_pixel(x, y)
			part.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0) if c.a > 0.5 else Color(0, 0, 0, 0))
	return part


## The pale fringe a shrink leaves at the edge of a figure painted on white (the white blended into the outline), and the
## slivers of white between a limb and the body: light, greyish pixels that touch the clear around them, cleared, again
## and again while any are left (up to `passes` times). A pale skin or fur is kept: it is coloured, or does not touch the edge.
static func clear_fringe(img: Image, light: float = 0.62, passes: int = 3) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	for _pass in passes:
		var gone: Array[Vector2i] = []
		for y in h:
			for x in w:
				var c := img.get_pixel(x, y)
				if c.a < 0.5:
					continue
				var lo := minf(c.r, minf(c.g, c.b))
				var hi := maxf(c.r, maxf(c.g, c.b))
				if lo < light or hi - lo > 0.12:
					continue
				for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					var q: Vector2i = Vector2i(x, y) + d
					if q.x < 0 or q.y < 0 or q.x >= w or q.y >= h or img.get_pixel(q.x, q.y).a < 0.5:
						gone.append(Vector2i(x, y))
						break
		if gone.is_empty():
			break
		for p in gone:
			img.set_pixel(p.x, p.y, Color(0, 0, 0, 0))
	return img