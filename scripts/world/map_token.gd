class_name MapToken
extends Node2D
## Token on the world map: the company or an enemy warband.

const SCALE := 2.0
## PixelLab figures on the map (see _scale()).
const PIXELLAB_SCALE := 0.75

var sprite: Sprite2D
var ring_color := Color.WHITE
var badge := ""          # short text under the token: the company's size, or a word for a warband's
## Step 44a: a warband's word is red the more of them there are than of the company (BandSize.color).
var badge_color := Color(1, 0.92, 0.85)
## Step 32b: the text stands over the token (a cart under attack, with its robbers' own word below).
var badge_above := false
## A contract's target: the kind of contract (ContractTypes), whose marker floats over it; "" for none.
var marker := ""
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


## On the map a code-drawn battle figure is half its battle size, and a PixelLab figure (paper doll or beast)
## is drawn at PIXELLAB_SCALE, the size it had before the battle showed it at 2x (step 10f); a map token
## picture is drawn as it is.
func _scale() -> float:
	if native:
		return 1.0
	var px := PixelArt.pixel_scale(sprite.texture)
	if px != PixelArt.SCALE:
		return PIXELLAB_SCALE
	return SCALE * px / PixelArt.SCALE


func _draw() -> void:
	var radius := 20.0 if native else 15.0
	draw_set_transform(Vector2(0, 6), 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, radius, Color(0, 0, 0, 0.35))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, ring_color, 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if marker != "":
		ContractTypes.draw_marker(self, marker, Vector2(0, -50 if native else -42), 7.0)
	if badge != "":
		var font := ThemeDB.fallback_font
		# Wide enough for a word ("Throngs", "Multidões"), centred under the token.
		var at := Vector2(-50, -30 if badge_above else 26)
		draw_string_outline(font, at, badge, HORIZONTAL_ALIGNMENT_CENTER, 100, 13, 4, Color(0.05, 0.03, 0.03))
		draw_string(font, at, badge, HORIZONTAL_ALIGNMENT_CENTER, 100, 13, badge_color)
