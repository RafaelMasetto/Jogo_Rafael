extends SceneTree
## Cuts a beast's action sheet painted in Gemini (step 37, art_source/gemini/beast_actions_prompts.md) into the frames of
## its own actions' clips, which tools/import_beast_animations.gd bakes beside its idle, walk, bite and death:
##   art_source/pixellab/anims_beasts/<look>/<clip>/frame_NNN.png
## The sheet is on white, 6 columns, the beast facing right, two rows of six a clip (twelve frames, read like a book).
##
## The rows are found by where the beasts are, not by dividing the sheet: Gemini leaves uneven gaps between them, and may
## paint a row too many (the black spider's six copies of the stance): name the rows to use, counted from 1.
##
## The look's own standing figure (the first frame of its idle, cut by tools/cut_beast_sheet.gd) gives the size and the
## place: the sheet is shrunk so that its first frame, the stance, stands as tall (one scale for the whole sheet: a later
## stance may be painted lower), and each clip set so that its first frame stands there. A frame whose feet are above its row's ground line stays above it (a leap).
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_beast_actions.gd -- SHEET LOOK CLIP[,CLIP] [rows=1,2,4,5] [white=0.88] [silk=web] [like=attack] [scale=0.429] [solid=CLIP] [stance=CLIP] [tone=yes] [air=yes] [check=FILE.png]
## air: "yes" for a look that hangs in the air (the hunting eagle): a wing may reach lower than the talons of the stance, and is not pushed up for it.
## silk: the clips with white silk or pale spray, whose light pixels are kept (the pale fringe is cleared only beside the
## outline). like: the look's clip whose first frame has the pose of this sheet's first frame ("attack" when the sheet
## starts from the crouch before the bite, as the black spider's; the idle otherwise): the size is taken from it.
## scale: the shrink itself, when neither fits (a sheet B that starts from a lowered head takes its sheet A's). check: a picture of the look's idle and bite over the new clips, four times their size, to judge them by.
## solid: the clips where a big lump of silk must not be taken for a gap (the broodmother's egg sac): only an enclosed
## white as pure as the sheet's is cleared.
## stance: the clips whose first frame came spoiled (the pale dire wolf's ears cut off at the sheet's top): their last frame,
## the same stance, stands in for it (give the scale too, as the first frame's height is wrong).
## tone: "yes" when the whole coat came with a tint (the grey wolf's second sheet, a brownish mauve): its greys are shifted,
## dark, middle and light each by its own difference, to those of the look's idle; strong colours (mouth, eyes) stay.
## Then run tools/import_beast_animations.gd and Godot's --import.

const SheetWhite := preload("res://tools/sheet_white.gd")
const ANIMS := "res://art_source/pixellab/anims_beasts/"
const COLS := 6
const MIN_PATCH := 20
## How light an enclosed patch must be to be the background in a clip with solid silk (solid=).
const PURE_WHITE := 0.965
## A row of the picture belongs to a band of beasts when it has more than this many painted pixels (JPEG specks have fewer).
const BAND_PIXELS := 6
## A speck touching the cell's side edge, smaller than this, is the neighbour's paw or silk.
const SPILL := 60
const ZOOM := 4
## How light the dark, middle and light greys of a coat are (tone=yes).
const TONES := [0.15, 0.45, 0.78]
const GREY := Color(0.42, 0.42, 0.42)


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	if args.size() < 3:
		print("Usage: ... --script res://tools/cut_beast_actions.gd -- SHEET LOOK CLIP[,CLIP] [rows=1,2,4,5] [white=0.88] [silk=CLIP] [like=attack] [check=FILE.png]")
		quit(1)
		return
	quit(0 if _cut(String(args[0]), String(args[1]), String(args[2]).split(","), _options(args.slice(3))) else 1)


func _options(rest: Array) -> Dictionary:
	var out := {}
	for a in rest:
		var parts := String(a).split("=", true, 1)
		out[parts[0]] = parts[1] if parts.size() > 1 else ""
	return out


func _cut(path: String, look: String, clips: PackedStringArray, options: Dictionary) -> bool:
	var white := float(options.get("white", "0.88"))
	var silk: PackedStringArray = String(options.get("silk", "")).split(",", false)
	var like := String(options.get("like", "idle"))
	var still := Image.load_from_file(ProjectSettings.globalize_path(ANIMS + look + "/" + like + "/frame_000.png"))
	var sheet := Image.load_from_file(path)
	if still == null or sheet == null:
		push_error("cannot read %s" % (path if sheet == null else look + "'s idle"))
		return false
	still.convert(Image.FORMAT_RGBA8)
	sheet.convert(Image.FORMAT_RGBA8)
	var bands := _bands(sheet, white)
	var rows: Array = []
	for r in String(options.get("rows", "")).split(",", false):
		rows.append(int(r) - 1)
	if rows.is_empty():
		rows = range(bands.size())
	if rows.size() != clips.size() * 2 or rows.max() >= bands.size():
		push_error("%s: %d rows of beasts found, %d used, %d needed (rows=...)" % [path, bands.size(), rows.size(), clips.size() * 2])
		return false
	var stand := still.get_used_rect()
	var done := {}
	var solids: PackedStringArray = String(options.get("solid", "")).split(",", false)
	var spoiled: PackedStringArray = String(options.get("stance", "")).split(",", false)
	var scale := float(options.get("scale", "0"))
	for i in clips.size():
		var solid := solids.has(clips[i])
		var frames: Array = _row(sheet, bands[rows[i * 2]], white, 0, solid) + _row(sheet, bands[rows[i * 2 + 1]], white, COLS - 1, solid)
		var first: Dictionary = frames[0]
		if scale == 0.0:
			scale = float(stand.size.y) / (first["used"] as Rect2i).size.y
		var shift := stand.get_center().x - _mid(first) * scale
		var dir := ProjectSettings.globalize_path(ANIMS + look).path_join(clips[i])
		DirAccess.make_dir_recursive_absolute(dir)
		for f in DirAccess.get_files_at(dir):
			DirAccess.remove_absolute(dir.path_join(f))
		var placed: Array[Image] = []
		for n in frames.size():
			var f: Dictionary = frames[n]
			var part := SheetWhite.shrink(f["image"], scale)
			if silk.has(clips[i]):
				_clear_outline_fringe(part)
			else:
				SheetWhite.clear_fringe(part)
			var out := Image.create(still.get_width(), still.get_height(), false, Image.FORMAT_RGBA8)
			var at := Vector2i(roundi(_mid(f) * scale + shift - part.get_width() / 2.0),
				stand.end.y - part.get_height() - roundi((float(f["lift"]) if options.has("air") else maxf(0.0, f["lift"])) * scale))
			if at.y < 0 or at.x < 0 or at.x + part.get_width() > out.get_width():
				print("  %s frame %d leaves the canvas: %s at %s" % [clips[i], n + 1, part.get_size(), at])
			out.blend_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), at)
			placed.append(out)
		if spoiled.has(clips[i]):
			placed[0] = placed[-1].duplicate()
		done[clips[i]] = placed
		print("%s %s: %d frames (scale %.3f)" % [look, clips[i], placed.size(), scale])
	if options.has("tone"):
		_match_tone(look, done)
	for clip in done:
		for n in (done[clip] as Array).size():
			(done[clip][n] as Image).save_png(ProjectSettings.globalize_path(ANIMS + look).path_join("%s/frame_%03d.png" % [clip, n]))
	if options.has("check"):
		_check(look, done, String(options["check"]))
	return true


## The rows of beasts: where the picture has paint, from top to bottom, as (first row of pixels, height).
func _bands(sheet: Image, white: float) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var start := -1
	for y in sheet.get_height() + 1:
		var count := 0
		if y < sheet.get_height():
			for x in sheet.get_width():
				if not SheetWhite.is_white(sheet.get_pixel(x, y), white):
					count += 1
		if count > BAND_PIXELS and start < 0:
			start = y
		elif count <= BAND_PIXELS and start >= 0:
			if y - start > 40:  # a drop falling alone is no row
				out.append(Vector2i(start, y - start))
			start = -1
	return out


## A row's six frames, their white cleared: {"image", "used", "lift": how far its lowest pixel is above the row's ground}.
## The ground is where the row's stance stands ("stance": a clip's first frame, or its last): silk may hang lower than the feet.
func _row(sheet: Image, band: Vector2i, white: float, stance: int, solid: bool) -> Array:
	var cell := sheet.get_width() / COLS
	var out := []
	var edges := _edges(sheet, band, white)
	for c in COLS:
		var img := sheet.get_region(Rect2i(edges[c], band.x, edges[c + 1] - edges[c], band.y))
		if solid:
			# The white outside first, then only the enclosed patches as pure as the sheet itself (between the legs).
			img = SheetWhite.clear(SheetWhite.clear(img, white, img.get_width() * img.get_height()), PURE_WHITE, MIN_PATCH)
		else:
			img = SheetWhite.clear(img, white, MIN_PATCH)
		_drop_spill(img)
		var used := img.get_used_rect()
		used.position.x += edges[c] - c * cell  # measured from its own cell's edge, wherever it was cut
		out.append({"image": img, "used": used})
	var ground: int = (out[stance]["used"] as Rect2i).end.y
	for f in out:
		f["lift"] = ground - (f["used"] as Rect2i).end.y
	return out


## Where a row's cells are cut apart: at the sheet's even columns, or, where a beast reaches over one (the ant queen's gaster),
## in the nearest gap between the two beasts, if there is one close by.
func _edges(sheet: Image, band: Vector2i, white: float) -> Array[int]:
	var cell := sheet.get_width() / COLS
	var out: Array[int] = [0]
	for c in range(1, COLS):
		var at := c * cell
		for off in cell / 8:
			if _clear_column(sheet, band, white, c * cell - off):
				at = c * cell - off
				break
			if _clear_column(sheet, band, white, c * cell + off):
				at = c * cell + off
				break
		out.append(at)
	out.append(cell * COLS)
	return out


func _clear_column(sheet: Image, band: Vector2i, white: float, x: int) -> bool:
	for y in range(band.x, band.x + band.y):
		if not SheetWhite.is_white(sheet.get_pixel(x, y), white):
			return false
	return true


## Small pieces touching a side edge of the cell (a neighbour's paw or thread) and JPEG specks, cleared.
func _drop_spill(img: Image) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var seen := PackedByteArray()
	seen.resize(w * h)
	for y in h:
		for x in w:
			if seen[y * w + x] or img.get_pixel(x, y).a < 0.5:
				continue
			var piece: Array[Vector2i] = []
			var todo: Array[Vector2i] = [Vector2i(x, y)]
			seen[y * w + x] = 1
			var side := false
			while not todo.is_empty():
				var p: Vector2i = todo.pop_back()
				piece.append(p)
				side = side or p.x == 0 or p.x == w - 1
				for dy in [-1, 0, 1]:
					for dx in [-1, 0, 1]:
						var q := p + Vector2i(dx, dy)
						if q.x < 0 or q.y < 0 or q.x >= w or q.y >= h or seen[q.y * w + q.x] or img.get_pixelv(q).a < 0.5:
							continue
						seen[q.y * w + q.x] = 1
						todo.append(q)
			if piece.size() < (SPILL if side else 5):
				for p in piece:
					img.set_pixelv(p, Color(0, 0, 0, 0))


## The middle of a frame's beast across its cell.
func _mid(f: Dictionary) -> float:
	var used: Rect2i = f["used"]
	return used.position.x + used.size.x / 2.0


## The pale fringe cleared only where it lies between the clear and a dark outline: silk is pale too, but has none.
func _clear_outline_fringe(img: Image) -> void:
	var gone: Array[Vector2i] = []
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a < 0.5 or minf(c.r, minf(c.g, c.b)) < 0.62 or maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) > 0.12:
				continue
			var clear := false
			var dark := false
			for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q: Vector2i = Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height() or img.get_pixelv(q).a < 0.5:
					clear = true
				elif img.get_pixelv(q).get_luminance() < 0.3:
					dark = true
			if clear and dark:
				gone.append(Vector2i(x, y))
	for p in gone:
		img.set_pixelv(p, Color(0, 0, 0, 0))


## The clips' greys shifted to the idle's: the mean colour of the dark, middle and light greys of each, and between those
## three the shift goes smoothly from one to the next.
func _match_tone(look: String, done: Dictionary) -> void:
	var idle: Array[Image] = []
	while FileAccess.file_exists(ProjectSettings.globalize_path(ANIMS + look + "/idle/frame_%03d.png" % idle.size())):
		var img := Image.load_from_file(ProjectSettings.globalize_path(ANIMS + look + "/idle/frame_%03d.png" % idle.size()))
		img.convert(Image.FORMAT_RGBA8)
		idle.append(img)
	var painted: Array[Image] = []
	for clip in done:
		painted.append_array(done[clip])
	var want := _tones(idle)
	var have := _tones(painted)
	var shift: Array[Vector3] = []
	for b in TONES.size():
		shift.append(want[b] - have[b])
	print("  toned: dark %s, middle %s, light %s" % [shift[0] * 255.0, shift[1] * 255.0, shift[2] * 255.0])
	for img in painted:
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a < 0.5 or not _is_grey(c):
					continue
				var l := (c.r + c.g + c.b) / 3.0
				var by := shift[0]
				if l >= TONES[2]:
					by = shift[2]
				elif l >= TONES[1]:
					by = shift[1].lerp(shift[2], (l - TONES[1]) / (TONES[2] - TONES[1]))
				elif l > TONES[0]:
					by = shift[0].lerp(shift[1], (l - TONES[0]) / (TONES[1] - TONES[0]))
				img.set_pixel(x, y, Color(clampf(c.r + by.x, 0, 1), clampf(c.g + by.y, 0, 1), clampf(c.b + by.z, 0, 1), c.a))


## The mean colour of the greys nearest each of TONES.
func _tones(images: Array[Image]) -> Array[Vector3]:
	var sum: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
	var count := [0, 0, 0]
	for img in images:
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a < 0.5 or not _is_grey(c):
					continue
				var l := (c.r + c.g + c.b) / 3.0
				var b := 0 if l < (TONES[0] + TONES[1]) / 2.0 else (1 if l < (TONES[1] + TONES[2]) / 2.0 else 2)
				sum[b] += Vector3(c.r, c.g, c.b)
				count[b] += 1
	for b in sum.size():
		sum[b] /= maxi(1, count[b])
	return sum


func _is_grey(c: Color) -> bool:
	return maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) < 0.22


## The look's idle and bite, then the new clips, a row each, on grey.
func _check(look: String, done: Dictionary, file: String) -> void:
	var rows: Array = []
	for old in ["idle", "attack"]:
		var row: Array[Image] = []
		while true:
			var f := ProjectSettings.globalize_path(ANIMS + look + "/%s/frame_%03d.png" % [old, row.size()])
			if not FileAccess.file_exists(f):
				break
			var img := Image.load_from_file(f)
			img.convert(Image.FORMAT_RGBA8)
			row.append(img)
		rows.append(row)
	for clip in done:
		rows.append((done[clip] as Array).slice(0, 6))
		rows.append((done[clip] as Array).slice(6, 12))
	var size: Vector2i = (rows[0][0] as Image).get_size()
	var out := Image.create(size.x * COLS, (size.y + 2) * rows.size(), false, Image.FORMAT_RGBA8)
	out.fill(GREY)
	for r in rows.size():
		for c in mini(COLS, rows[r].size()):
			out.blend_rect(rows[r][c], Rect2i(Vector2i.ZERO, size), Vector2i(c * size.x, r * (size.y + 2)))
	out.resize(out.get_width() * ZOOM, out.get_height() * ZOOM, Image.INTERPOLATE_NEAREST)
	out.save_png(file)
