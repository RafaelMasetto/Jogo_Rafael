class_name MapToken
extends Node2D
## Token on the world map: the company or an enemy warband.

const SCALE := 2.0

var sprite: Sprite2D
var ring_color := Color.WHITE
var badge := ""          # short text under the token: the company's size, or a word for a warband's
var highlight := false   # golden diamond: contract target
## A ready-made map token picture (WorldArt.token), drawn one art pixel per pixel. Otherwise the
## picture is a battle figure, drawn at half its battle size.
var native := false


func setup(texture: Texture2D, color: Color, is_native := false) -> void:
	ring_color = color
	native = is_native
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.centered = false
		sprite.position = Vector2(0, 8)
		add_child(sprite)
	set_texture(texture)
	queue_redraw()


func set_texture(texture: Texture2D) -> void:
	sprite.texture = texture
	var s := texture.get_size()
	sprite.offset = Vector2(-s.x / 2.0, -s.y)
	var k := _scale()
	sprite.scale = Vector2(k * signf(sprite.scale.x if sprite.scale.x != 0.0 else 1.0), k)


func face(dir_x: float) -> void:
	if absf(dir_x) > 0.01 and sprite != null:
		sprite.scale.x = _scale() * (1.0 if dir_x > 0.0 else -1.0)


## On the map a battle figure is half its battle size (this also applies to ready-made unit
## art); a map token picture is drawn as it is.
func _scale() -> float:
	if native:
		return 1.0
	return SCALE * PixelArt.pixel_scale(sprite.texture) / PixelArt.SCALE


func _draw() -> void:
	var radius := 20.0 if native else 15.0
	draw_set_transform(Vector2(0, 6), 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, 0.35))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, ring_color, 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if highlight:
		var c := Vector2(0, -50 if native else -42)
		draw_colored_polygon(PackedVector2Array([
			c + Vector2(0, -7), c + Vector2(6, 0), c + Vector2(0, 7), c + Vector2(-6, 0)]), Color(0.95, 0.76, 0.3))
	if badge != "":
		var font := ThemeDB.fallback_font
		# Wide enough for a word ("Throngs", "Multidões"), centred under the token.
		draw_string_outline(font, Vector2(-50, 26), badge, HORIZONTAL_ALIGNMENT_CENTER, 100, 13, 4, Color(0.05, 0.03, 0.03))
		draw_string(font, Vector2(-50, 26), badge, HORIZONTAL_ALIGNMENT_CENTER, 100, 13, Color(1, 0.92, 0.85))
