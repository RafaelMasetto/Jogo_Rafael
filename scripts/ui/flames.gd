class_name Flames
extends RefCounted
## The mark of Prowess: a small flame, one to three of them (step 22c; stars before). It is a character of our own
## (MARK, in Unicode's private area), drawn here once and added to the game's font, so it can stand in any text: a
## label, a button, a tooltip, the tavern's line of stats. It takes the text's colour, like any letter.

const MARK := "\uE0F1"
## The flames' colour where they stand alone (the sheet).
const COLOR := Color(1.0, 0.56, 0.2)
## The side of the drawing the font keeps, in pixels; it is scaled to the text's size.
const SIDE := 48
## The flame's outline and the paler tongue cut out of its foot, in a box of 1 by 1.
const OUTLINE: PackedVector2Array = [Vector2(0.56, 0.0), Vector2(0.60, 0.16), Vector2(0.72, 0.30), Vector2(0.83, 0.46),
	Vector2(0.88, 0.63), Vector2(0.84, 0.80), Vector2(0.72, 0.93), Vector2(0.50, 1.0), Vector2(0.28, 0.93), Vector2(0.16, 0.80),
	Vector2(0.12, 0.63), Vector2(0.17, 0.47), Vector2(0.26, 0.34), Vector2(0.30, 0.46), Vector2(0.36, 0.52), Vector2(0.43, 0.42),
	Vector2(0.47, 0.28), Vector2(0.48, 0.13)]
const HOLLOW: PackedVector2Array = [Vector2(0.52, 0.56), Vector2(0.60, 0.68), Vector2(0.64, 0.79), Vector2(0.60, 0.90),
	Vector2(0.50, 0.94), Vector2(0.40, 0.90), Vector2(0.36, 0.79), Vector2(0.42, 0.69)]

static var _font: FontFile


## Adds the flame to the game's font (once).
static func install() -> void:
	if _font != null:
		return
	_font = _make_font()
	var base := ThemeDB.fallback_font
	if base == null:
		return
	var others := base.fallbacks
	others.append(_font)
	base.fallbacks = others


static func _make_font() -> FontFile:
	var img := Image.create(SIDE, SIDE, false, Image.FORMAT_LA8)
	var samples := 3
	for y in SIDE:
		for x in SIDE:
			var inside := 0
			for sy in samples:
				for sx in samples:
					var p := Vector2(x + (sx + 0.5) / samples, y + (sy + 0.5) / samples) / SIDE
					if Geometry2D.is_point_in_polygon(p, OUTLINE) and not Geometry2D.is_point_in_polygon(p, HOLLOW):
						inside += 1
			img.set_pixel(x, y, Color(1, 1, 1, inside / float(samples * samples)))
	var f := FontFile.new()
	f.font_name = "Flames"
	f.fixed_size = SIDE
	f.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_ENABLED
	f.allow_system_fallback = false
	var key := Vector2i(SIDE, 0)
	var glyph := MARK.unicode_at(0)
	f.set_cache_ascent(0, SIDE, SIDE * 0.8)
	f.set_cache_descent(0, SIDE, SIDE * 0.2)
	f.set_texture_image(0, key, 0, img)
	f.set_glyph_advance(0, SIDE, glyph, Vector2(SIDE * 0.74, 0))
	f.set_glyph_offset(0, key, glyph, Vector2(-SIDE * 0.12, -SIDE * 0.78))
	f.set_glyph_size(0, key, glyph, Vector2(SIDE, SIDE) * 0.88)
	f.set_glyph_uv_rect(0, key, glyph, Rect2(0, 0, SIDE, SIDE))
	f.set_glyph_texture_idx(0, key, glyph, 0)
	return f
