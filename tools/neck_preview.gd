extends SceneTree
## Step 46a: lays the Chudo-Yudo out as a battle would, body, necks and heads, with the heads near and far, high and low, to judge the necks by (NeckArt).
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/neck_preview.gd -- OUT.png [BODY.png HEAD.png]
## The two pictures: art_source/pixellab/beasts/chudo_body/east.png and chudo_biter/east.png unless others are named. The body faces left, toward the bank; the head right, as every figure is kept, and is turned here.

const Neck := preload("res://scripts/art/neck_art.gd")
const TILE := 32  # (a tile of the board, in the figures' own pixels)
## Where each neck leaves the body (a share of its picture), and where its head is: tiles from the body's front, and down from its top.
const HEADS := [[Vector2(0.30, 0.20), Vector2(-2.6, 0.2)], [Vector2(0.20, 0.32), Vector2(-3.0, 1.5)], [Vector2(0.14, 0.46), Vector2(-1.7, 2.4)], [Vector2(0.12, 0.60), Vector2(-3.0, 3.5)],
	[Vector2(0.38, 0.14), Vector2(-0.8, -0.9)], [Vector2(0.16, 0.72), Vector2(-1.1, 4.4)]]


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var body := _load(args[1] if args.size() > 2 else "res://art_source/pixellab/beasts/chudo_body/east.png")
	var head := _load(args[2] if args.size() > 2 else "res://art_source/pixellab/beasts/chudo_biter/east.png")
	head.flip_x()  # (kept facing right, as every figure)
	var frames: Array = []
	for f in 3:
		var img := Image.create(330, 260, false, Image.FORMAT_RGBA8)
		img.fill(Color8(78, 82, 66))
		for x in range(0, 330, TILE):
			for y in range(0, 260, TILE):
				if (x / TILE + y / TILE) % 2 == 0:
					img.fill_rect(Rect2i(x, y, TILE, TILE), Color8(84, 88, 72))
		var at := Vector2i(130, 60)
		img.blend_rect(body, Rect2i(Vector2i.ZERO, body.get_size()), at)
		var took := Time.get_ticks_usec()
		for i in HEADS.size():
			var from := Vector2(at) + (HEADS[i][0] as Vector2) * Vector2(body.get_size())
			var sway := sin(i * 1.7 + f * TAU / 3.0)
			var to := Vector2(at) + (HEADS[i][1] as Vector2) * TILE + Vector2(0, sway * 2.0)
			var neck: Dictionary = Neck.draw(from, to, sway)
			var n: Image = neck["image"]
			img.blend_rect(n, Rect2i(Vector2i.ZERO, n.get_size()), neck["at"])
			img.blend_rect(head, Rect2i(Vector2i.ZERO, head.get_size()), Vector2i(to.round()) - Vector2i(head.get_width() - 9, head.get_height() / 2))
		print("frame %d: %d necks in %.2f ms" % [f, HEADS.size(), (Time.get_ticks_usec() - took) / 1000.0])
		frames.append(img)
	var out := Image.create(990, 260, false, Image.FORMAT_RGBA8)
	for f in 3:
		out.blit_rect(frames[f], Rect2i(0, 0, 330, 260), Vector2i(f * 330, 0))
	out.resize(1980, 520, Image.INTERPOLATE_NEAREST)
	out.save_png(args[0])
	quit(0)


func _load(path: String) -> Image:
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	img.convert(Image.FORMAT_RGBA8)
	return img
