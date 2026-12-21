extends SceneTree
## Step 33f-2's paper-doll layers, painted in Gemini (the owner, 2026-12-20: figures and gear come from Gemini; seven peoples
## a picture, the men in one, the women in another). One picture per piece and sheet: the peoples' mannequins side by side,
## all wearing the same piece, so it looks the same on everyone; the first picture of a piece (the men's) is attached to
## the next (the women's) to keep it so.
##
##   make      writes art_source/gemini/gear_layers/mannequins_<sheet>.png (the bare bodies, flat green, ZOOM times) and
##             dressed_<sheet>.png (the same peoples in their own clothes, the game's style to copy)
##   prompts   writes art_source/gemini/gear_layers_prompts.md from gear_layers/pieces.md (each piece's description) and
##             the gear still without art of its own (Paperdoll.missing_layers()), for the paint queue
##   cut [ID ...]   cuts every painted picture (all, or those pieces) into each missing set's layer, named as
##             Paperdoll.set_layers looks for it (top-, bottoms-, shoes- or head-<item>), fitted to the idle, walk and hit
##             (tools/still_layer.gd), and writes <picture>_check.png; the sets cut are kept in gear_layers/cut.json, so a
##             repainted picture cuts them again; a picture already cut (its check picture newer) is skipped, unless
##             --again
##
## Usage (from the project folder), then let Godot import the new pictures (--import):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/gear_layers.gd -- make
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/gear_layers.gd -- prompts
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/gear_layers.gd -- cut chainmail

const StillLayer := preload("res://tools/still_layer.gd")
const DIR := "res://art_source/gemini/gear_layers/"
const PROMPTS := "res://art_source/gemini/gear_layers_prompts.md"
const ZOOM := 6
## The sheet in art pixels: 16:9, two rows.
const SHEET := Vector2i(210, 118)
## The feet stand this many pixels above the bottom of their cell; the head pieces have the rest above.
const GROUND := 5
const BODY := Color8(0, 230, 0)
const LINE := Color8(0, 100, 0)
const DARK := 0.33
## The sheets: who is on them, in order (top row left to right, then the bottom row), and how they read in the prompt.
const SHEETS := {
	"men": {"cols": 3, "sets": ["human_male", "dwarf_male", "elf_male", "winged_male", "orc_male", "goblin_male"]},
	"men_dead": {"cols": 4, "sets": ["human_male", "dwarf_male", "elf_male", "winged_male", "orc_male", "goblin_male", "skeleton", "draugr_male"]},
	"women": {"cols": 3, "sets": ["human_female", "dwarf_female", "elf_female", "winged_female", "orc_female", "goblin_female"]},
}
const WHO := {
	"human_male": "a human man, of middling build",
	"dwarf_male": "a dwarf man, short, broad and barrel-chested, with thick arms",
	"elf_male": "an elf man, tall and slender, with long pointed ears swept back",
	"winged_male": "a winged man, of a hawk-headed folk with a hooked beak, his two great feathered wings folded around his sides",
	"orc_male": "an orc man, big and heavy, with huge shoulders, a thick neck and tusks",
	"goblin_male": "a goblin man, small and hunched, with big ears and long thin arms",
	"skeleton": "a skeleton, bare bones",
	"draugr_male": "a draugr, a dead northern warrior, gaunt and withered",
	"human_female": "a human woman, of middling build",
	"dwarf_female": "a dwarf woman, short, broad and sturdy",
	"elf_female": "an elf woman, tall and slender, with long pointed ears swept back",
	"winged_female": "a winged woman, of an owl-like, bird-headed folk with a small beak, her two great feathered wings folded at her sides",
	"orc_female": "an orc woman, tall and strong, with heavy shoulders and tusks",
	"goblin_female": "a goblin woman, small and wiry, with big ears and long thin arms",
}
const STYLE_NAME := {"men": "men sheet", "men_dead": "men and dead sheet", "women": "women sheet"}
const SLOT_PREFIX := {"chest": "top", "legs": "bottoms", "feet": "shoes", "head": "head"}


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	match str(args[0]) if not args.is_empty() else "":
		"make":
			for sheet in SHEETS:
				_make(sheet)
		"prompts":
			_prompts()
		"cut":
			_cut(args.slice(1))
		_:
			push_error("give make, prompts or cut [ID ...]")
			quit(1)
			return
	quit(0)


## Where each set of a sheet stands: the offset from its canvas to the sheet's art pixels (feet on the cell's ground line,
## the body's middle on the cell's middle).
static func layout(sheet: String) -> Dictionary:
	var cols := int(SHEETS[sheet]["cols"])
	var sets: Array = SHEETS[sheet]["sets"]
	var cell := Vector2i(SHEET.x / cols, SHEET.y / 2)
	var margin := (SHEET.x - cell.x * cols) / 2
	var out := {}
	for i in sets.size():
		var set_id := str(sets[i])
		var bare := _bare(set_id)
		var body := bare.get_used_rect()
		var centre := int(Paperdoll._sets()[set_id]["center_x"])
		var col := i % cols
		var row := i / cols
		var x := margin + col * cell.x + cell.x / 2
		var ground := row * cell.y + cell.y - GROUND
		out[set_id] = Vector2i(x - centre, ground - (body.end.y - 1))
	return out


func _make(sheet: String) -> void:
	var places := layout(sheet)
	var mannequins := Image.create(SHEET.x * ZOOM, SHEET.y * ZOOM, false, Image.FORMAT_RGBA8)
	mannequins.fill(Color.WHITE)
	var dressed := Image.create(SHEET.x, SHEET.y, false, Image.FORMAT_RGBA8)
	dressed.fill(Color.WHITE)
	for set_id in places:
		var at: Vector2i = places[set_id]
		var bare := _bare(set_id)
		for y in bare.get_height():
			for x in bare.get_width():
				var c := bare.get_pixel(x, y)
				if c.a < 0.5:
					continue
				var p := (Vector2i(x, y) + at) * ZOOM
				mannequins.fill_rect(Rect2i(p, Vector2i(ZOOM, ZOOM)), LINE if (c.r + c.g + c.b) / 3.0 < DARK else BODY)
		var figure := _dressed(set_id)
		dressed.blend_rect(figure, Rect2i(Vector2i.ZERO, figure.get_size()), at)
	dressed.resize(SHEET.x * ZOOM, SHEET.y * ZOOM, Image.INTERPOLATE_NEAREST)
	var dir := ProjectSettings.globalize_path(DIR)
	DirAccess.make_dir_recursive_absolute(dir)
	mannequins.save_png(dir.path_join("mannequins_%s.png" % sheet))
	dressed.save_png(dir.path_join("dressed_%s.png" % sheet))
	print("%s: %d peoples" % [sheet, places.size()])


## A set in its own clothes and its first hair, no headwear: the game's style for that people.
static func _dressed(set_id: String) -> Image:
	var info: Dictionary = Paperdoll._sets()[set_id]
	var img := _bare(set_id).duplicate() as Image
	for slot in ["bottoms", "shoes", "top"]:
		var names: Array = info["items"].get(slot, [])
		if not names.is_empty():
			var layer := Paperdoll._layer(set_id, str(names[0]), "")
			if layer != null:
				img.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), Vector2i.ZERO)
	var hair: Array = info["hair"]
	if not hair.is_empty() and str(hair[0]) != "":
		var layer := Paperdoll._layer(set_id, str(hair[0]), "")
		if layer != null:
			img.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), Vector2i.ZERO)
	return img


static func _bare(set_id: String) -> Image:
	return StillLayer.load_image(ProjectSettings.globalize_path("%s%s/bare.png" % [StillLayer.OUT, set_id]))


## The layer's name for an item, as Paperdoll.set_layers looks for it.
static func layer_name(id: String) -> String:
	return "%s-%s" % [SLOT_PREFIX[GameData.item_slot(id)], id.replace("_", "-")]


## The sheets a piece is painted on: the men's (with the dead when they wear it too) and the women's, those it is missing on.
static func sheets_for(sets: Array) -> Array:
	var out := []
	if sets.any(func(s): return s == "skeleton" or s == "draugr_male"):
		out.append("men_dead")
	elif sets.any(func(s): return str(s).ends_with("_male")):
		out.append("men")
	if sets.any(func(s): return str(s).ends_with("_female")):
		out.append("women")
	return out


## The pieces' descriptions, in painting order: {id: text}, from gear_layers/pieces.md ("## id" then its paragraph).
static func pieces() -> Dictionary:
	var out := {}
	var id := ""
	for line in FileAccess.get_file_as_string(DIR + "pieces.md").split("\n"):
		if line.begins_with("## "):
			id = line.substr(3).strip_edges()
			out[id] = ""
		elif id != "" and line.strip_edges() != "":
			out[id] = (str(out[id]) + " " + line.strip_edges()).strip_edges()
	return out


func _prompts() -> void:
	var missing := Paperdoll.missing_layers()
	var cut := _cut_record()
	var text := PackedStringArray()
	text.append(FileAccess.get_file_as_string(DIR + "header.md").strip_edges())
	text.append("")
	for sheet in SHEETS:
		var sets: Array = SHEETS[sheet]["sets"]
		var cols := int(SHEETS[sheet]["cols"])
		var top := sets.slice(0, cols).map(func(s): return WHO[s])
		var bottom := sets.slice(cols).map(func(s): return WHO[s])
		text.append("<!-- paint-style: %s -->" % STYLE_NAME[sheet])
		text.append("")
		text.append(_quote(_style(sets.size(), ", ".join(top), ", ".join(bottom))))
		text.append("")
	var n := 0
	var pictures := 0
	var all := pieces()
	for id in all:
		var sets: Array = (missing.get(id, {}) as Dictionary).keys()
		for s in cut.get(id, []):
			if not s in sets:
				sets.append(s)
		if sets.is_empty():
			continue
		sets.sort()
		n += 1
		var item := GameData.item(id)
		var name := str(item.get("name", id))
		var grade := GameData.item_grade(id)
		text.append("### %d. %s (`%s`, %s, %s)" % [n, name, id, GameData.item_slot(id), grade if grade != "" else "basic"])
		text.append("")
		text.append("Cut for: %s (as `%s`)." % [", ".join(sets), layer_name(id)])
		text.append("")
		var lead := ""
		for sheet in sheets_for(sets):
			var target := "art_source/gemini/gear_layers/%s_%s.png" % [id, sheet]
			var attach := ["art_source/gemini/gear_layers/mannequins_%s.png" % sheet, "art_source/gemini/gear_layers/dressed_%s.png" % sheet]
			if lead != "":
				attach.append(lead)
			text.append("<!-- paint: %s | attach: %s | prefix: Create an image, 16:9. | note: %s, %s -->" % [
				target, "; ".join(attach), name, sheet.replace("_", " and the ")])
			text.append("")
			var body := "[the %s above]\n\nThe thing to add: **the %s**. %s" % [STYLE_NAME[sheet], name.to_lower() if not name.begins_with("The ") else name.substr(4), all[id]]
			if lead != "":
				# The owner, 2026-12-21: the women's pieces came out as the men's, broad and boxy, sitting wrong on the women's
				# narrower bodies ("it looks extremely weird"): the men's picture is for the design only, never its shape.
				body += ("\n\nThe third attached picture is the same piece painted on the men, before this one: take from it **only its " +
					"design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it " +
					"reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece " +
					"is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its " +
					"shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her " +
					"chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the " +
					"waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. " +
					"Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for " +
					"the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her " +
					"body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc " +
					"strong, the goblin small): fit each one.")
			text.append(_quote(body))
			text.append("")
			pictures += 1
			if lead == "":
				lead = target
	var file := FileAccess.open(PROMPTS, FileAccess.WRITE)
	file.store_string("\n".join(text).strip_edges() + "\n")
	print("%d pieces, %d pictures" % [n, pictures])


## The shared text of a sheet's prompt.
static func _style(count: int, top: String, bottom: String) -> String:
	return ("The first attached picture redrawn exactly as it is, keep the background pure white: the same %d figures, " +
		"in the same places and the same poses, pixel for pixel, each the same size. Every figure is a mannequin, a flat " +
		"silhouette in two greens only, bright green for the body and dark green for its outline and inner lines, standing " +
		"seen three-quarters from above and facing the lower right. They are, in the top row from left to right: %s; in " +
		"the bottom row from left to right: %s. Keep every mannequin exactly as it is wherever it shows: the same two flat " +
		"greens, no shading, no face, no skin, no hair, no other colour on it.\n\nAdd only one thing, the same on every " +
		"figure: the piece described below, worn as it would sit on a real body and fitted to each one's own build (wider " +
		"on the broad ones, longer on the tall ones, smaller on the small ones), each the same piece in the same colours, " +
		"with the same marks and the same wear, only its size and cut fitted to the body. A winged figure's wings stay " +
		"exactly as they are, mannequin green: the piece passes under them. Draw it in crisp pixel art exactly like the " +
		"second attached picture, which shows the same peoples dressed by this game's own artist (for the style only: do " +
		"not copy their clothes): the same big square pixels, each pixel of a mannequin one pixel of the art, the same " +
		"dark outline, the same few flat shades with hard edges, the light from the upper left. Nothing on the added thing " +
		"is green: no green tint, no green reflection, no green shadow or rim of light on it, and no white outline around " +
		"it; where it covers a figure, the figure does not show through. Which hand is which: the figures face the lower " +
		"right, so each one's RIGHT hand is the one on the LEFT side of the figure. Change nothing else: not a pose, not " +
		"a hand, not a wing, not the mannequins' greens, not the background; no ground, no shadow, no text, no other " +
		"figure.\n\nEvery texture must read at this size, from across a battlefield: mail is a fine even checker of " +
		"single grey pixels; scales are stepped rows of small rounded tiles, each with a pale top edge and a dark tip, the " +
		"rows offset like brickwork, never a checker; plate is broad smooth shapes with one bright highlight and dark " +
		"hollows; leather is flat colour with a few creases and stitch lines; cloth is soft folds. Two pieces of a different " +
		"make must never share a texture.\n\nThe grade must read at a glance: a Common piece is plain, rough and cheap (iron, leather, cord, a " +
		"little rust); a Quality one clean and well made; a Professional one a soldier's pride (bright steel, good leather, " +
		"a little brass); a Masterwork one a master's, mirror-bright, with a maker's mark; a Named one old and famous, the " +
		"one thing on a battlefield you would look at twice.") % [count, top, bottom]


static func _quote(body: String) -> String:
	var out := PackedStringArray()
	for line in body.split("\n"):
		out.append("> " + line if line != "" else ">")
	return "\n".join(out)


func _cut(only: Array) -> void:
	var again := only.has("--again")
	only.erase("--again")
	var missing := Paperdoll.missing_layers()
	var record := _cut_record()
	var all := pieces()
	var done := 0
	for id in all:
		if not only.is_empty() and not id in only:
			continue
		var sets: Array = (missing.get(id, {}) as Dictionary).keys()
		for s in record.get(id, []):
			if not s in sets:
				sets.append(s)
		for sheet in sheets_for(sets):
			var path := _painted("%s_%s" % [id, sheet])
			if path == "":
				continue
			var check_path := path.get_basename() + "_check.png"
			if not again and FileAccess.file_exists(check_path) and FileAccess.get_modified_time(check_path) >= FileAccess.get_modified_time(path):
				continue  # cut already, and not painted again since
			var painted := StillLayer.load_image(path)
			var stretch := Vector2(painted.get_size()) / Vector2(SHEET * ZOOM)
			var places := layout(sheet)
			var known := {"first": true}
			var check := Image.create(SHEET.x, SHEET.y, false, Image.FORMAT_RGBA8)
			check.fill(Color(0.85, 0.85, 0.82))
			for set_id in places:
				var at: Vector2i = places[set_id]
				var bare := _bare(set_id)
				check.blend_rect(bare, Rect2i(Vector2i.ZERO, bare.get_size()), at)
				if not set_id in sets:
					continue
				if StillLayer.cut(painted, set_id, layer_name(id), -Vector2(at), stretch, "", known) > 0:
					var layer := StillLayer.load_image(ProjectSettings.globalize_path("%s%s/%s.png" % [StillLayer.OUT, set_id, layer_name(id)]))
					check.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), at)
					var cut_sets: Array = record.get(id, [])
					if not set_id in cut_sets:
						cut_sets.append(set_id)
					record[id] = cut_sets
					done += 1
				else:
					push_warning("%s %s: nothing found on the %s" % [id, sheet, set_id])
			check.resize(SHEET.x * 4, SHEET.y * 4, Image.INTERPOLATE_NEAREST)
			check.save_png(check_path)
			_save_record(record)  # after every picture, so a run stopped halfway keeps who was cut
	_save_record(record)
	print("%d layers cut" % done)


static func _save_record(record: Dictionary) -> void:
	var file := FileAccess.open(DIR + "cut.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(record, "\t", true) + "\n")


## The sets already cut for each piece (gear_layers/cut.json).
static func _cut_record() -> Dictionary:
	var path := DIR + "cut.json"
	if not FileAccess.file_exists(path):
		return {}
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


## The painted picture saved for a name (any image extension, or the latest numbered try), "" if none yet.
static func _painted(base: String) -> String:
	var dir := ProjectSettings.globalize_path(DIR)
	for ext in [".png", ".jpg", ".jpeg", ".webp"]:
		if FileAccess.file_exists(dir.path_join(base + ext)):
			return dir.path_join(base + ext)
	var best := ""
	var best_n := 1
	for f in DirAccess.get_files_at(dir):
		var stem := f.get_basename()
		if stem.begins_with(base + "_") and stem.substr(base.length() + 1).is_valid_int() and int(stem.substr(base.length() + 1)) > best_n:
			best_n = int(stem.substr(base.length() + 1))
			best = dir.path_join(f)
	return best
