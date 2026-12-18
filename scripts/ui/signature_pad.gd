class_name SignaturePad
extends Control
## Step 28b: the line at the foot of a contract where the captain signs with the mouse (docs/negotiation.md, *Signing*).
## Dragging the left button lays ink strokes; a signature counts once its ink is MIN_LENGTH long, so a dot or a dash
## does not. Kept small: each stroke a list of whole points in the pad's own space (SIZE), a point every STEP pixels,
## MAX_POINTS in all, saved on the contract ("signature") and drawn again, scaled, in the journal (draw_strokes).

## The pad's own space: a signature is kept in it, whatever size it is shown at.
const SIZE := Vector2(420, 100)
## A new point once the pen has moved this far.
const STEP := 3.0
## How much ink makes a signature.
const MIN_LENGTH := 120.0
## At most this many points in all (the rest of a very long signature is not kept).
const MAX_POINTS := 400
const INK := Color(0.16, 0.1, 0.06)
## The line the signature sits on, its colour.
const RULE := Color(0.45, 0.33, 0.2, 0.7)

signal changed

## The strokes so far, each a PackedVector2Array in SIZE's space.
var strokes: Array = []
## False once signed: the pad only shows the signature.
var editable := true
var _drawing := false


func _init() -> void:
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_CROSS


func _gui_input(event: InputEvent) -> void:
	if not editable:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_drawing = true
			start_stroke(_to_pad(event.position))
		else:
			_drawing = false
		accept_event()
	elif event is InputEventMouseMotion and _drawing:
		add_point(_to_pad(event.position))
		accept_event()


## Begins a stroke at a point of the pad's space (the mouse, or a test).
func start_stroke(p: Vector2) -> void:
	if point_count() >= MAX_POINTS:
		return
	strokes.append(PackedVector2Array([_clamped(p)]))
	queue_redraw()
	changed.emit()


## Carries the last stroke on to a point, if the pen moved far enough.
func add_point(p: Vector2) -> void:
	if strokes.is_empty() or point_count() >= MAX_POINTS:
		return
	var stroke: PackedVector2Array = strokes[-1]
	p = _clamped(p)
	if stroke[stroke.size() - 1].distance_to(p) < STEP:
		return
	stroke.append(p)
	strokes[-1] = stroke
	queue_redraw()
	changed.emit()


func clear() -> void:
	strokes.clear()
	queue_redraw()
	changed.emit()


func point_count() -> int:
	var n := 0
	for s in strokes:
		n += (s as PackedVector2Array).size()
	return n


## The ink laid, in the pad's space.
func ink_length() -> float:
	return length_of(strokes)


func is_signed() -> bool:
	return ink_length() >= MIN_LENGTH


static func length_of(some_strokes: Array) -> float:
	var total := 0.0
	for s in some_strokes:
		var stroke: PackedVector2Array = s
		for i in range(1, stroke.size()):
			total += stroke[i - 1].distance_to(stroke[i])
	return total


## As saved: each stroke a flat list of whole numbers [x0, y0, x1, y1...].
func to_save() -> Array:
	return strokes_to_save(strokes)


static func strokes_to_save(some_strokes: Array) -> Array:
	var out: Array = []
	for s in some_strokes:
		var flat: Array = []
		for p in (s as PackedVector2Array):
			flat.append(roundi(p.x))
			flat.append(roundi(p.y))
		out.append(flat)
	return out


## A saved signature back as strokes; anything unreadable is left out, and points outside the pad are pulled in.
static func from_save(a) -> Array:
	var out: Array = []
	if not a is Array:
		return out
	for flat in a:
		if not flat is Array:
			continue
		var stroke := PackedVector2Array()
		for i in range(0, flat.size() - 1, 2):
			stroke.append(Vector2(clampf(float(flat[i]), 0.0, SIZE.x), clampf(float(flat[i + 1]), 0.0, SIZE.y)))
		if not stroke.is_empty():
			out.append(stroke)
	return out


## Draws strokes (in SIZE's space) into a rectangle of a canvas item, scaled to fit it, keeping their shape.
static func draw_strokes(ci: CanvasItem, some_strokes: Array, rect: Rect2, color := INK, width := 2.2) -> void:
	var scale := minf(rect.size.x / SIZE.x, rect.size.y / SIZE.y)
	var offset := rect.position + (rect.size - SIZE * scale) / 2.0
	for s in some_strokes:
		var stroke: PackedVector2Array = s
		if stroke.size() == 1:
			ci.draw_circle(offset + stroke[0] * scale, width * 0.6, color)
			continue
		var pts := PackedVector2Array()
		for p in stroke:
			pts.append(offset + p * scale)
		ci.draw_polyline(pts, color, maxf(1.0, width * scale), true)


## A small control showing a saved signature (the journal).
static func view(saved: Array, size: Vector2, color := INK) -> Control:
	var c := Control.new()
	c.custom_minimum_size = size
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	var some := from_save(saved)
	c.draw.connect(func(): draw_strokes(c, some, Rect2(Vector2.ZERO, c.size), color, 2.6))
	return c


## A made-up signature (a looping scrawl and an underline), as saved: for the tests, the screenshots and the contracts
## --take-contract takes.
static func sample() -> Array:
	var scrawl := PackedVector2Array()
	for i in 60:
		var t := float(i) / 59.0
		scrawl.append(Vector2(40.0 + 300.0 * t + 14.0 * cos(t * 22.0), 52.0 - 22.0 * sin(t * 22.0) * (1.0 - t * 0.5)))
	var line := PackedVector2Array([Vector2(60, 78), Vector2(200, 74), Vector2(360, 80)])
	return strokes_to_save([scrawl, line])


## Lays a saved signature on the pad exactly as it was (the tests and screenshots), within MAX_POINTS.
func write(saved: Array) -> void:
	for s in from_save(saved):
		var room := MAX_POINTS - point_count()
		if room <= 0:
			break
		strokes.append((s as PackedVector2Array).slice(0, room))
	queue_redraw()
	changed.emit()


func _draw() -> void:
	var y := size.y * 0.8
	draw_line(Vector2(8, y), Vector2(size.x - 8, y), RULE, 1.5)
	draw_strokes(self, strokes, Rect2(Vector2.ZERO, size))


## A point of the control (the mouse) in the pad's space.
func _to_pad(p: Vector2) -> Vector2:
	var scale := minf(size.x / SIZE.x, size.y / SIZE.y) if size.x > 0.0 and size.y > 0.0 else 1.0
	var offset := (size - SIZE * scale) / 2.0
	return (p - offset) / scale


func _clamped(p: Vector2) -> Vector2:
	return Vector2(clampf(p.x, 0.0, SIZE.x), clampf(p.y, 0.0, SIZE.y))
