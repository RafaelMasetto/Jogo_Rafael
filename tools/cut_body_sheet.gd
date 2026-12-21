extends SceneTree
## Cuts a people's bare body painted in Gemini (the bodies' pilot, art_source/gemini/bodies_prompts.md) into the frames of
## its basics, at its right size, and sets it beside the human and the body it would replace.
##
## The sheet is 6 columns by 4 rows on white, the figure facing the lower right: row 1 the idle (6 frames), rows 2 and 3
## the walk (12, read like a book), row 4 the hit (6). The white around each frame is cleared (tools/sheet_white.gd), every
## frame is shrunk by one scale (its pale fringe from the white then cleared, SheetWhite.clear_fringe), the one that makes the first idle frame stand HEIGHT art pixels tall (feet to crown, the
## human man is 46), and set on the paper-doll set's canvas (assets/units/paperdoll/manifest.json: "canvas", "center_x",
## "feet") with its feet on the set's feet row, across it where it stood in its cell beside the first idle frame. A body
## that does not fit the set's canvas (the orc, half again a human's bulk) gets a bigger square one, the feet kept the
## same height above its bottom edge, the middle in the middle.
##
## It writes, out of the game's art (nothing in the game changes yet: the clothes, hair and gear are fitted to the old
## bodies, and the hands' places in anims.json too):
##   art_source/gemini/bodies/<SET>/<idle|walk|hit>/frame_NNN.png   each frame on the canvas
##   art_source/gemini/bodies/<SET>/<idle|walk|hit>.png             the same side by side
##   art_source/gemini/bodies/<SET>/bare.png                        the standing body (the idle's first frame)
##   art_source/gemini/bodies/<SET>_compare.png                     four times its size, on grey, feet on one line: the
##       human man, the old body, the new one; below, the new idle, walk and hit frames
## and prints the new body's height, width and pixel count beside the human's and the old body's.
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_body_sheet.gd -- SHEET SET HEIGHT [WHITE]
## e.g. art_source/gemini/bodies/orc_male_basics_c.jpeg orc_male 54. WHITE (default 0.88) as in tools/cut_beast_sheet.gd.

const SheetWhite := preload("res://tools/sheet_white.gd")
const COLS := 6
const ROWS := 4
const MIN_PATCH := 20
const MANIFEST := "res://assets/units/paperdoll/manifest.json"
const OUT := "res://art_source/gemini/bodies/"
const ZOOM := 4
const GREY := Color(0.42, 0.42, 0.42)


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	if args.size() < 3:
		print("Usage: ... --script res://tools/cut_body_sheet.gd -- SHEET SET HEIGHT [WHITE]")
		quit(1)
		return
	var set_id := String(args[1])
	var height := int(args[2])
	var white := float(args[3]) if args.size() > 3 else 0.88
	var sets: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))["sets"]
	if not sets.has(set_id):
		push_error("no paper-doll set " + set_id)
		quit(1)
		return
	var info: Dictionary = sets[set_id]
	var sheet := Image.load_from_file(String(args[0]))
	if sheet == null:
		push_error("cannot read " + String(args[0]))
		quit(1)
		return
	sheet.convert(Image.FORMAT_RGBA8)
	var cell := Vector2i(sheet.get_width() / COLS, sheet.get_height() / ROWS)
	var rows := []
	for r in ROWS:
		var row := []
		for c in COLS:
			row.append(SheetWhite.clear(sheet.get_region(Rect2i(c * cell.x, r * cell.y, cell.x, cell.y)), white, MIN_PATCH))
		rows.append(row)
	var clips := {"idle": rows[0], "walk": rows[1] + rows[2], "hit": rows[3]}
	var first: Image = rows[0][0]
	var scale := float(height) / first.get_used_rect().size.y
	var mid0 := _mid(first)

	# Each frame shrunk, and where it goes relative to the anchor (the middle of the feet of the first idle frame).
	var placed := {}
	var left := 0
	var right := 0
	var up := 0
	for clip in clips:
		var list := []
		for frame in clips[clip]:
			var part := SheetWhite.clear_fringe(SheetWhite.shrink(frame, scale))
			var dx := roundi((_mid(frame) - mid0) * scale - part.get_width() / 2.0)
			list.append({"image": part, "dx": dx})
			left = maxi(left, -dx)
			right = maxi(right, dx + part.get_width())
			up = maxi(up, part.get_height())
		placed[clip] = list
	var canvas := Vector2i(int(info["canvas"][0]), int(info["canvas"][1]))
	var cx := int(info["center_x"])
	var feet := int(info["feet"])
	var below := canvas.y - 1 - feet
	if left > cx or right > canvas.x - cx or up > feet + 1:
		var side := maxi(maxi(left, right) * 2 + 2, maxi(canvas.x, up + below + 2))
		canvas = Vector2i(side, side)
		cx = side / 2
		feet = side - 1 - below
		print("%s: the set's canvas is too small for the new body; on a %dx%d one, the middle at %d, the feet on row %d"
			% [set_id, side, side, cx, feet])

	var dir := ProjectSettings.globalize_path(OUT + set_id)
	var strips := {}
	for clip in placed:
		var sub := dir.path_join(clip)
		DirAccess.make_dir_recursive_absolute(sub)
		for f in DirAccess.get_files_at(sub):
			DirAccess.remove_absolute(sub.path_join(f))
		var list: Array = placed[clip]
		var strip := Image.create(canvas.x * list.size(), canvas.y, false, Image.FORMAT_RGBA8)
		for i in list.size():
			var img := Image.create(canvas.x, canvas.y, false, Image.FORMAT_RGBA8)
			var part: Image = list[i]["image"]
			img.blend_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), Vector2i(cx + int(list[i]["dx"]), feet + 1 - part.get_height()))
			img.save_png(sub.path_join("frame_%03d.png" % i))
			strip.blit_rect(img, Rect2i(Vector2i.ZERO, canvas), Vector2i(canvas.x * i, 0))
		strip.save_png(dir + "/" + clip + ".png")
		strips[clip] = strip
		print("%s %s: %d frames" % [set_id, clip, list.size()])
	var bare: Image = strips["idle"].get_region(Rect2i(Vector2i.ZERO, canvas))
	bare.save_png(dir + "/bare.png")

	var human := Image.load_from_file(ProjectSettings.globalize_path("res://assets/units/paperdoll/human_male/bare.png"))
	var old := Image.load_from_file(ProjectSettings.globalize_path("res://assets/units/paperdoll/%s/bare.png" % set_id))
	var hinfo: Dictionary = sets["human_male"]
	print("human man: %s" % _stats(human))
	print("old %s: %s" % [set_id, _stats(old)])
	print("new %s: %s (scale %.4f of the sheet)" % [set_id, _stats(bare), scale])
	_compare([[human, int(hinfo["feet"])], [old, int(info["feet"])], [bare, feet]], strips, feet).save_png(
		ProjectSettings.globalize_path(OUT + set_id + "_compare.png"))
	print("wrote %s and %s_compare.png" % [OUT + set_id, OUT + set_id])
	quit()


## The middle of a frame's drawing, across its cell.
func _mid(frame: Image) -> float:
	var used := frame.get_used_rect()
	return used.position.x + used.size.x / 2.0


## "46 tall, 23 wide, 660 pixels" of a body on its canvas.
func _stats(img: Image) -> String:
	img.convert(Image.FORMAT_RGBA8)
	var used := img.get_used_rect()
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5:
				n += 1
	return "%d tall, %d wide, %d pixels" % [used.size.y, used.size.x, n]


## The comparison picture: the standing bodies side by side (each [image, its feet row]), their feet on one line, then
## the new idle, walk and hit, a row each, all ZOOM times their size on grey.
func _compare(stands: Array, strips: Dictionary, feet: int) -> Image:
	var gap := 8
	var top_h := 0
	var top_w := gap
	var lift := 0  # the most any body stands above its feet
	var drop := 0  # the most canvas below the feet
	for s in stands:
		var img: Image = s[0]
		lift = maxi(lift, int(s[1]) + 1)
		drop = maxi(drop, img.get_height() - 1 - int(s[1]))
		top_w += img.get_width() + gap
	top_h = lift + drop
	var strip_w := 0
	var strip_h := 0
	for clip in strips:
		strip_w = maxi(strip_w, strips[clip].get_width())
		strip_h += strips[clip].get_height() + gap
	var w := maxi(top_w, strip_w + gap * 2)
	var h := gap + top_h + gap + strip_h
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	out.fill(GREY)
	var x := gap
	for s in stands:
		var img: Image = s[0]
		img.convert(Image.FORMAT_RGBA8)
		out.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(x, gap + lift - 1 - int(s[1])))
		x += img.get_width() + gap
	# The ground line under the standing bodies.
	out.fill_rect(Rect2i(gap, gap + lift, top_w - gap * 2, 1), GREY.darkened(0.35))
	var y := gap + top_h + gap
	for clip in ["idle", "walk", "hit"]:
		var strip: Image = strips[clip]
		out.blend_rect(strip, Rect2i(Vector2i.ZERO, strip.get_size()), Vector2i(gap, y))
		out.fill_rect(Rect2i(gap, y + feet + 1, strip.get_width(), 1), GREY.darkened(0.35))
		y += strip.get_height() + gap
	out.resize(w * ZOOM, h * ZOOM, Image.INTERPOLATE_NEAREST)
	return out
