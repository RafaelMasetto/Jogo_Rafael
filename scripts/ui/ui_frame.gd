class_name UIFrame
extends StyleBox
## Step 24b: the interface's own look, painted (Gemini, art_source/gemini/ui_frames_prompts.md; cut by
## tools/cut_ui_frames.gd into assets/ui/frames/): the company's kit. Windows are the oak lid of its war chest,
## with iron straps and brass corner guards; buttons are brass-bound leather; titles hang on an oak plaque with iron
## ends; the journal and the events are written on a page of its ledger; headers and rules are an iron strap; bars
## sit in an oak trough; tooltips and small panels are stitched leather. Each picture is sliced in nine: its corners
## kept, its studded and riveted sides repeated along the edge, its plain middle stretched.
## (Step 24a drew all this in code; the owner found it "not looking good at all".)
## UIStyle hands these out (make_theme, title, header, parchment...), so every window takes them.

enum Kind { WINDOW, BUTTON, PLATE, RULE, PARCHMENT, BAR, TOOLTIP, DIVIDER, STRIP, TABLE, CONTRACT }

const DIR := "res://assets/ui/frames/"
const WOOD := Color(0.137, 0.106, 0.078)
const BRASS := Color(0.6, 0.45, 0.24)
const PAPER := Color(0.8, 0.71, 0.54)
## A pressed button's face sinks by this, and its words with it.
const LIP := 2
## Below this size (either way) a window is drawn in the small leather frame: the oak one would cover it.
const WINDOW_MIN := 64.0
## The oak frame reaches this far outside the window's rect, so its border is mostly outside the content margin.
const WINDOW_OUTSET := 7.0
## A strip (a low bar along a screen's edge, step 24c) is the oak frame at this scale: half as thick.
const STRIP_SCALE := 0.5

## Each picture's slices: [left, top, right, bottom] kept as they are, in picture pixels.
const SLICES := {
	"window": [27, 27, 27, 27],
	"button": [10, 10, 10, 10],
	"plaque": [36, 0, 36, 0],
	"page": [62, 62, 22, 22],
	"leather": [13, 13, 13, 13],
	"trough": [4, 4, 4, 4],
	"strap": [6, 0, 6, 0],
	# Step 28e (tools/cut_negotiation.gd): the giver's counting table (its walnut rim) and the contract's vellum (its
	# scalloped top, the pricked margins, the fold at its foot).
	"negotiation/table": [26, 26, 28, 30],
	"negotiation/contract": [70, 30, 70, 60],
}
## Step 28e: the table and the contract are drawn smaller than painted, their rims thinner.
const TABLE_SCALE := 0.8
const CONTRACT_SCALE := 0.85

@export var kind: Kind = Kind.WINDOW
## The face's colour: kept for what asks for it (the old code-drawn look); the painted pieces have their own.
@export var face := WOOD
## The rim's colour: likewise.
@export var rim := BRASS
## A button pressed (sunk) rather than standing.
@export var pressed := false
## The picture's tint: a hovered button is lit, a pressed one shaded, a disabled one dimmed.
@export var tint := Color.WHITE

static var _textures := {}


static func make(k: Kind, face_color: Color = WOOD, rim_color: Color = BRASS, is_pressed := false) -> UIFrame:
	var f := UIFrame.new()
	f.kind = k
	f.face = face_color
	f.rim = rim_color
	f.pressed = is_pressed
	match k:
		Kind.WINDOW:
			f.set_content_margin_all(14)
		Kind.TOOLTIP:
			f.set_content_margin_all(10)
			f.tint = Color(0.72, 0.68, 0.64)
		Kind.BUTTON:
			f.content_margin_left = 8
			f.content_margin_right = 8
			# The words sink with the face.
			f.content_margin_top = 6 + (LIP if is_pressed else 0)
			f.content_margin_bottom = 6 + (0 if is_pressed else LIP)
		Kind.PLATE:
			f.content_margin_left = 40
			f.content_margin_right = 40
			f.content_margin_top = 8
			f.content_margin_bottom = 5
		Kind.RULE:
			f.content_margin_left = 0
			f.content_margin_right = 0
			f.content_margin_top = 0
			f.content_margin_bottom = 9
		Kind.PARCHMENT:
			f.content_margin_left = 18
			f.content_margin_right = 18
			f.content_margin_top = 14
			f.content_margin_bottom = 14
		Kind.BAR:
			f.set_content_margin_all(2)
		Kind.STRIP:
			f.set_content_margin_all(9)
		Kind.TABLE:
			# Inside the walnut rim, on the cloth.
			f.content_margin_left = 26
			f.content_margin_right = 28
			f.content_margin_top = 24
			f.content_margin_bottom = 28
		Kind.CONTRACT:
			# Inside the pricked margins, below the scallops and above the fold.
			f.content_margin_left = 58
			f.content_margin_right = 58
			f.content_margin_top = 28
			f.content_margin_bottom = 52
		Kind.DIVIDER:
			# A separator draws its box as high as the box's least size: room for the coin.
			f.content_margin_top = 7
			f.content_margin_bottom = 7
	return f


func _draw(ci: RID, rect: Rect2) -> void:
	if rect.size.x < 1.0 or rect.size.y < 1.0:
		return
	match kind:
		Kind.WINDOW:
			if rect.size.x < WINDOW_MIN or rect.size.y < WINDOW_MIN:
				_nine(ci, rect, "leather", true)
			else:
				_nine(ci, rect.grow(WINDOW_OUTSET), "window", true)
		Kind.TOOLTIP:
			_nine(ci, rect, "leather", true)
		Kind.STRIP:
			_draw_scaled(ci, rect, "window", STRIP_SCALE)
		Kind.BUTTON:
			var r := rect
			if pressed:
				r.position.y += LIP
				r.size.y -= LIP
			_nine(ci, r, "button", true)
		Kind.PLATE:
			_draw_plate(ci, rect)
		Kind.RULE:
			var strap := _texture("strap")
			var h := strap.get_height() if strap != null else 6
			_nine(ci, Rect2(rect.position.x, rect.end.y - h - 1.0, rect.size.x, h), "strap", true)
		Kind.DIVIDER:
			_draw_divider(ci, rect)
		Kind.PARCHMENT:
			_nine(ci, rect, "page", false)
		Kind.BAR:
			_nine(ci, rect, "trough", false)
		Kind.TABLE:
			_draw_scaled(ci, rect, "negotiation/table", TABLE_SCALE)
		Kind.CONTRACT:
			_draw_scaled(ci, rect, "negotiation/contract", CONTRACT_SCALE, true)


## Whether a piece's picture is in (step 28e: the table and the contract are drawn in code until theirs are).
static func has_picture(file: String) -> bool:
	return _texture(file) != null


static func _texture(file: String) -> Texture2D:
	if not _textures.has(file):
		# A name with a folder ("negotiation/table") is under assets/ui/, the rest in DIR.
		var path := ("res://assets/ui/" if file.contains("/") else DIR) + file + ".png"
		_textures[file] = load(path) if ResourceLoader.exists(path) else null
	return _textures[file]


## Draws a picture sliced in nine over r: its corners as they are, its sides repeated along the edges (`tiled`) or
## stretched, its middle stretched. A rect smaller than the corners takes only as much of them as fits.
## `stretch_across`: the top and bottom edges stretched even when `tiled` (step 28e: the contract's fold, whose two seal
## slits must not repeat).
func _nine(ci: RID, r: Rect2, file: String, tiled: bool, stretch_across := false) -> void:
	var t := _texture(file)
	if t == null or r.size.x < 1.0 or r.size.y < 1.0:
		return
	var s: Array = SLICES[file]
	var size := t.get_size()
	var tl := Vector2(s[0], s[1])
	var br := Vector2(s[2], s[3])
	# Too small for the corners: keep a share of each, as much as fits.
	var fit := Vector2(minf(1.0, r.size.x / maxf(1.0, tl.x + br.x)), minf(1.0, r.size.y / maxf(1.0, tl.y + br.y)))
	tl = (tl * fit).floor()
	br = (br * fit).floor()
	var mode := RenderingServer.NINE_PATCH_TILE_FIT if tiled else RenderingServer.NINE_PATCH_STRETCH
	var mode_x := RenderingServer.NINE_PATCH_STRETCH if stretch_across else mode
	RenderingServer.canvas_item_add_nine_patch(ci, r, Rect2(Vector2.ZERO, size), t.get_rid(), tl, br, mode_x, mode, false, tint)
	# The middle, stretched rather than repeated, so no seam shows in it.
	var middle := Rect2(r.position + tl, r.size - tl - br)
	var source := Rect2(Vector2(s[0], s[1]), size - Vector2(s[0] + s[2], s[1] + s[3]))
	if middle.size.x > 0.0 and middle.size.y > 0.0 and source.size.x > 0.0 and source.size.y > 0.0:
		RenderingServer.canvas_item_add_texture_rect_region(ci, middle, t.get_rid(), source, tint)


## The title's plaque: drawn as high as the title, its iron ends scaled with it, its board as long as the words.
func _draw_plate(ci: RID, rect: Rect2) -> void:
	var t := _texture("plaque")
	if t == null:
		return
	var scale := rect.size.y / t.get_height()
	if scale <= 0.0:
		return
	RenderingServer.canvas_item_add_set_transform(ci, Transform2D(0.0, Vector2(scale, scale), 0.0, rect.position))
	_nine(ci, Rect2(Vector2.ZERO, Vector2(rect.size.x / scale, t.get_height())), "plaque", false)
	RenderingServer.canvas_item_add_set_transform(ci, Transform2D())


## A picture sliced in nine drawn at a scale: its corners and sides that much thinner (a strip's oak frame).
func _draw_scaled(ci: RID, rect: Rect2, file: String, scale: float, stretch_across := false) -> void:
	RenderingServer.canvas_item_add_set_transform(ci, Transform2D(0.0, Vector2(scale, scale), 0.0, rect.position))
	_nine(ci, Rect2(Vector2.ZERO, rect.size / scale), file, true, stretch_across)
	RenderingServer.canvas_item_add_set_transform(ci, Transform2D())


## A rule between a window's parts: the iron strap across, with its brass coin in the middle.
func _draw_divider(ci: RID, rect: Rect2) -> void:
	var strap := _texture("strap")
	var coin := _texture("coin")
	if strap == null or coin == null:
		return
	var mid := rect.position + rect.size / 2.0
	var h := minf(strap.get_height(), rect.size.y)
	_nine(ci, Rect2(rect.position.x, roundf(mid.y - h / 2.0), rect.size.x, h), "strap", true)
	if rect.size.x >= coin.get_width() * 3.0:
		var c := coin.get_size().min(rect.size)
		RenderingServer.canvas_item_add_texture_rect(ci, Rect2((mid - c / 2.0).round(), c), coin.get_rid(), false, tint)
