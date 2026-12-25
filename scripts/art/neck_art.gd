class_name NeckArt
extends RefCounted
## Step 46a: the neck of a many-headed thing, drawn by code between a painted body and a painted head (docs/chudo_yudo.md), in whole pixels of the figures' own size.
##
## It is laid as scales are: disc over disc from the shoulders to the head, each with a dark rim where it lies on the one before, lit from the upper left, a paler belly on
## the side that hangs. So it bends any way without a seam. A neck is drawn again only when its head has moved: some thirty small stamps, about a millisecond.

## The hide: outline, deep shade, shade, middle, lit, the belly's two. A body's own colours take their place once it is painted.
const HIDE := [Color8(14, 12, 12), Color8(36, 48, 38), Color8(58, 78, 54), Color8(88, 112, 70), Color8(132, 152, 94), Color8(150, 128, 84), Color8(196, 172, 118)]
## How thick it is at the shoulders and behind the head (radii), and how far apart the scales lie.
const THICK := Vector2(11.0, 6.5)
const STEP := 4.0
## Every so many scales one stands up along the back, as a crest.
const CREST := 2

static var _stamps := {}


## The neck's way: from the shoulders it goes up first, and comes into the head from behind and above. "sway": -1 to 1, a slow breath from side to side.
static func way(from: Vector2, to: Vector2, sway := 0.0) -> PackedVector2Array:
	var gap := to - from
	var up := clampf(46.0 - absf(gap.x) * 0.12, 18.0, 46.0)
	var a := from + Vector2(gap.x * 0.08 + sway * 5.0, -up)
	var b := to + Vector2(-26.0 * signf(gap.x if gap.x != 0.0 else -1.0), -16.0 - sway * 3.0)
	var points := PackedVector2Array()
	var last := from
	points.append(from)
	for i in range(1, 241):
		var t := i / 240.0
		var p := from.bezier_interpolate(a, b, to, t)
		if p.distance_to(last) >= STEP:
			points.append(p)
			last = p
	return points


## The picture of a neck between two points of one canvas: {"image", "at": where its corner lies on that canvas}.
static func draw(from: Vector2, to: Vector2, sway := 0.0, hide: Array = HIDE) -> Dictionary:
	var points := way(from, to, sway)
	var box := Rect2(from, Vector2.ZERO)
	for p in points:
		box = box.expand(p)
	box = box.grow(THICK.x + 7.0)
	var corner := Vector2i(box.position.floor())
	var img := Image.create(ceili(box.size.x) + 2, ceili(box.size.y) + 2, false, Image.FORMAT_RGBA8)
	for i in points.size():
		var t := i / maxf(1.0, points.size() - 1.0)
		var along := (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]).normalized()
		var radius := roundi(lerpf(THICK.x, THICK.y, t))
		var stamp := _stamp(radius, posmod(roundi(along.angle() / TAU * 16.0), 16), i % CREST == 0, hide)
		var size: Vector2i = stamp.get_size()
		img.blend_rect(stamp, Rect2i(Vector2i.ZERO, size), Vector2i(points[i].round()) - corner - size / 2)
	return {"image": img, "at": corner}


## One scale: a disc of this radius on a neck that runs this way (a sixteenth of a circle each), with a spine on the back's side or none.
static func _stamp(radius: int, way16: int, spine: bool, hide: Array) -> Image:
	var key := [radius, way16, spine, hide[3]]
	if _stamps.has(key):
		return _stamps[key]
	var along := Vector2.RIGHT.rotated(way16 / 16.0 * TAU)
	# The back is the side that looks up (for a neck that runs straight up, the side away from the head).
	var back := along.orthogonal()
	if back.y > 0.01 or (absf(back.y) <= 0.01 and back.x > 0.0):
		back = -back
	var reach := radius + 6
	var img := Image.create(reach * 2 + 1, reach * 2 + 1, false, Image.FORMAT_RGBA8)
	for y in range(-reach, reach + 1):
		for x in range(-reach, reach + 1):
			var p := Vector2(x, y)
			var far := p.length()
			var side := p.dot(back) / radius
			var on := p.dot(along)
			if spine and side > 0.8 and p.dot(back) < radius + 5.0 and absf(on) <= 1.6 - (p.dot(back) - radius) * 0.25:
				img.set_pixel(x + reach, y + reach, hide[4] if on < 0.0 else hide[1])
				continue
			if far > radius + 0.3:
				continue
			if far > radius - 0.8:
				# The rim: the outline at the sides, only a shade where the next scale begins.
				img.set_pixel(x + reach, y + reach, hide[0] if absf(side) > 0.72 else hide[2])
				continue
			var light := p.dot(Vector2(-0.62, -0.78)) / radius
			var c: Color = hide[3]
			if side < -0.45:
				c = hide[6] if light > -0.35 else hide[5]
			elif light > 0.42:
				c = hide[4]
			elif light < -0.3:
				c = hide[2]
			if on > radius * 0.62 and side >= -0.45:
				c = hide[2] if c == hide[3] else hide[3] if c == hide[4] else c
			img.set_pixel(x + reach, y + reach, c)
	_stamps[key] = img
	return img
