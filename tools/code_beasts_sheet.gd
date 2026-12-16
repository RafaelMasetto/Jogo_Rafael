extends SceneTree
## Step 29: a picture of every beast drawn in code (PixelArt.CODE_BEASTS) beside a grey wolf, each at its on-screen
## scale, on the battlefield's grass, to look at the placeholders before they go in (and to show the painter their size).
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/code_beasts_sheet.gd -- OUT.png


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0] if not args.is_empty() else "user://code_beasts.png"
	var pictures: Array = []  # [image, scale]
	var wolf: Texture2D = load(PixelArt.BEAST_DIR + "wolf_grey.png")
	pictures.append([wolf.get_image(), int(PixelArt.BEAST_SCALE)])
	for look in PixelArt.CODE_BEASTS:
		var c := Combatant.new()
		c.look_id = look
		var tex := PixelArt.unit_texture(c, GameData.TEAM_ENEMY)
		pictures.append([tex.get_image(), int(PixelArt.pixel_scale(tex))])
	var width := 16
	var height := 0
	for p in pictures:
		var img: Image = p[0]
		width += img.get_width() * int(p[1]) + 16
		height = maxi(height, img.get_height() * int(p[1]))
	var sheet := Image.create_empty(width, height + 32, false, Image.FORMAT_RGBA8)
	sheet.fill(Color("5f7f45"))
	var x := 16
	for p in pictures:
		var img: Image = (p[0] as Image).duplicate()
		img.convert(Image.FORMAT_RGBA8)
		var s := int(p[1])
		img.resize(img.get_width() * s, img.get_height() * s, Image.INTERPOLATE_NEAREST)
		sheet.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(x, 16 + height - img.get_height()))  # feet on one line
		x += img.get_width() + 16
	sheet.save_png(out)
	print("Saved ", out)
	quit(0)
