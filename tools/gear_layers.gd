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
##   fit [ID ...]   measures the women's painted chest pieces against each woman's body, without cutting: how many art pixels stand
##             outside it, and how many in the widest row; "TOO WIDE" past FIT_ROW or FIT_ALL (the owner, 2026-12-22: four repaints
##             were still the men's shape). Do this before a cut; what is too wide goes back to the queue. A straight box can
##             pass, and a winged woman's wings hide her sides: look at the picture as well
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
## A chest piece is too wide on somebody past so many pixels outside the body in one row, both sides together, or in all (the
## tunic and the leather armor the owner approved: 3 and 14; pauldrons and a long skirt need a little more).
const FIT_ROW := 5
const FIT_ALL := 40
## The sheets: who is on them, in order (top row left to right, then the bottom row), and how they read in the prompt.
const SHEETS := {
	"men": {"cols": 3, "sets": ["human_male", "dwarf_male", "elf_male", "winged_male", "orc_male", "goblin_male"]},
	"men_dead": {"cols": 4, "sets": ["human_male", "dwarf_male", "elf_male", "winged_male", "orc_male", "goblin_male", "skeleton", "draugr_male"]},
	"women": {"cols": 3, "sets": ["human_female", "dwarf_female", "elf_female", "winged_female", "orc_female", "goblin_female"]},
	# The undead's armor (the owner, 2026-12-22: the company may wear it, orcs and goblins never): the free peoples and the dead.
	"free_men_dead": {"cols": 3, "sets": ["human_male", "dwarf_male", "elf_male", "winged_male", "skeleton", "draugr_male"]},
	"free_women": {"cols": 2, "sets": ["human_female", "dwarf_female", "elf_female", "winged_female"]},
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
	"orc_female": "an orc woman, with tusks, her build here as slim as the human woman's",
	"goblin_female": "a goblin woman, small and wiry, with big ears and long thin arms",
}
const STYLE_NAME := {"men": "men sheet", "men_dead": "men and dead sheet", "women": "women sheet",
	"free_men_dead": "free men and dead sheet", "free_women": "free women sheet"}
## The women's chest pieces attach one already painted that follows each woman's body, for the fit alone (the owner, 2026-12-22: the
## men's picture as the only example still pulled four of the repaints broad and boxy): plate for plate, mail for the rest.
const FIT_PLATE := "full_plate"
const FIT_SOFT := "chainmail"
## What each of those four, and the orc pot plates, went wrong at, said again in its own prompt.
const REPAINT := {
	"old_breastplate": "On the last try the breastplate was a straight box from the armpits to the belt, and too wide on the winged " +
		"woman. Here its iron is **beaten round to her**: it curves out over the bust, then draws in to a waist clearly narrower than " +
		"her chest, and the gambeson's skirt flares again over the hips.",
	"plate_armor": "On the last try the round shoulder plates were as big as the men's and the orc woman's stood up beside her cheeks. " +
		"Here each pauldron is a **small smooth cap, no bigger than her own shoulder**, its top level with the base of her neck, and " +
		"the breastplate rises over the bust and draws in at the waist above its two lames.",
	"duellists_brigandine": "On the last try the sleeves were as thick as a man's and the orc woman wore a man's coat, twice her width. " +
		"Here the coat is **the closest-fitting of them all**, a fencer's doublet cut to her: slim sleeves no thicker than her own " +
		"arms, a narrow waist under the sword belt, a short skirt over the hips; its collar is low and leaves her neck and head free.",
	"orc_pot_plates": "On the last try it was the orc man's armor on every woman, half again as wide as she is. Here the pots are " +
		"**smaller and fewer**, beaten to her: one curved plate over the bust, small ones overlapping down a narrow waist, a little pot " +
		"bottom for a cap on each shoulder, a short fringe of plates over the hips. As crude as the men's, and as close as mail.",
	"the_iron_saint": "On the last try the shoulder plates bulged past her on both sides and the harness hid her waist. Here it is " +
		"**massive by its thick dark iron and its deep-cut robe folds, not by its width**: the pauldrons are layered but small and " +
		"close to her shoulders, the folds of the robe run in toward a clear waist and out again, the edges clean and whole.",
}
const SLOT_PREFIX := {"chest": "top", "legs": "bottoms", "feet": "shoes", "head": "head"}


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	match str(args[0]) if not args.is_empty() else "":
		"make":
			for sheet in SHEETS:
				_make(sheet, SHEETS[sheet]["sets"], layout(sheet).values())
			for sheet in MIXED:
				var sets: Array = MIXED[sheet]["figures"].map(func(f): return f[0])
				_make(sheet, sets, places_of(sets, int(MIXED[sheet]["cols"])))
		"prompts":
			_prompts()
		"fit":
			_fit(args.slice(1))
		"cut":
			_cut(args.slice(1))
		_:
			push_error("give make, prompts, fit [ID ...] or cut [ID ...]")
			quit(1)
			return
	quit(0)


## Where each set of a sheet stands: the offset from its canvas to the sheet's art pixels (feet on the cell's ground line,
## the body's middle on the cell's middle).
static func layout(sheet: String) -> Dictionary:
	var sets: Array = SHEETS[sheet]["sets"]
	var places := places_of(sets, int(SHEETS[sheet]["cols"]))
	var out := {}
	for i in sets.size():
		out[sets[i]] = places[i]
	return out


## The same for any list of sets, which may repeat (the mixed sheets), in order.
static func places_of(sets: Array, cols: int) -> Array:
	var cell := Vector2i(SHEET.x / cols, SHEET.y / 2)
	var margin := (SHEET.x - cell.x * cols) / 2
	var out: Array = []
	for i in sets.size():
		var set_id := str(sets[i])
		var bare := _bare(set_id)
		var body := bare.get_used_rect()
		var centre := int(Paperdoll._sets()[set_id]["center_x"])
		var col := i % cols
		var row := i / cols
		var x := margin + col * cell.x + cell.x / 2
		var ground := row * cell.y + cell.y - GROUND
		out.append(Vector2i(x - centre, ground - (body.end.y - 1)))
	return out


func _make(sheet: String, sets: Array, places: Array) -> void:
	var mannequins := Image.create(SHEET.x * ZOOM, SHEET.y * ZOOM, false, Image.FORMAT_RGBA8)
	mannequins.fill(Color.WHITE)
	var dressed := Image.create(SHEET.x, SHEET.y, false, Image.FORMAT_RGBA8)
	dressed.fill(Color.WHITE)
	for i in sets.size():
		var set_id := str(sets[i])
		var at: Vector2i = places[i]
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
## The undead's armor has sheets of its own, with nobody on them who never wears it.
static func sheets_for(sets: Array, id := "") -> Array:
	var out := []
	if str(GameData.item(id).get("faction", "")) == "undead":
		if _painted(id + "_men") != "":
			out.append("men")  # painted before those sheets were made; the dead's are on the mixed sheet (MIXED)
		elif sets.any(func(s): return not str(s).ends_with("_female")):
			out.append("free_men_dead")
		if sets.any(func(s): return str(s).ends_with("_female")):
			out.append("free_women")
		return out
	if sets.any(func(s): return s == "skeleton" or s == "draugr_male") or (id != "" and _painted(id + "_men_dead") != ""):
		out.append("men_dead")  # (or painted with the dead before 2026-12-22, when they were thought to wear it)
	elif sets.any(func(s): return str(s).ends_with("_male")):
		out.append("men")
	if sets.any(func(s): return str(s).ends_with("_female")):
		out.append("women")
	return out


## The sets a piece is cut for: those still without art for it, and those cut before (a repaint cuts them again), of the
## peoples who can wear it (GameData.fits_race).
static func wearers(id: String, missing: Dictionary, record: Dictionary) -> Array:
	var sets: Array = (missing.get(id, {}) as Dictionary).keys()
	for s in record.get(id, []):
		if not s in sets:
			sets.append(s)
	# (The centaurs' have sheets of their own: art_source/gemini/centaur_gear_prompts.md.)
	return sets.filter(func(s): return WHO.has(s) and GameData.fits_race(id, Paperdoll._race_of(s)))


## Sheets of one people or two in several pieces, a piece a figure ([set, piece], in order): for armor few wear.
const MIXED := {
	"dead_chest": {"cols": 3, "figures": [["skeleton", "barrow_mail"], ["skeleton", "barrow_plate"], ["skeleton", "deathless_plate"],
		["draugr_male", "barrow_mail"], ["draugr_male", "barrow_plate"], ["draugr_male", "deathless_plate"]]},
}


## Pictures whose figures Gemini drew off their places, each otherwise true to its mannequin: how far, in art pixels.
const SHIFTS := {
	"deathless_plate_free_women": {"human_female": Vector2(-17.25, 0), "dwarf_female": Vector2(17.25, 0),
		"elf_female": Vector2(-17.25, 0), "winged_female": Vector2(17.25, 0)},
}


## An orcs' or goblins' picture not painted yet waits for their new bodies (docs/todo.md): painted then on a sheet of that
## people alone, several pieces a picture, as nobody else wears it.
static func waits_for_bodies(id: String, sheet: String) -> bool:
	return ["orc", "goblin"].has(str(GameData.item(id).get("faction", ""))) and _painted("%s_%s" % [id, sheet]) == ""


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
		var sets := wearers(id, missing, cut)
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
		for sheet in sheets_for(sets, id):
			if waits_for_bodies(id, sheet):
				text.append("*The %s's picture waits for the people's new bodies: only they wear it.*" % ("women" if sheet == "women" else "men"))
				text.append("")
				continue
			var women: bool = sheet in ["women", "free_women"]
			var target := "art_source/gemini/gear_layers/%s_%s.png" % [id, sheet]
			var attach := ["art_source/gemini/gear_layers/mannequins_%s.png" % sheet, "art_source/gemini/gear_layers/dressed_%s.png" % sheet]
			if lead != "":
				attach.append(lead)
			var fit := (FIT_PLATE if str(item.get("type", "")) == "heavy" or id == "old_breastplate" else FIT_SOFT) if women and GameData.item_slot(id) == "chest" else ""
			if fit == id:
				fit = ""
			if fit != "":
				attach.append("art_source/gemini/gear_layers/%s_women.png" % fit)
			text.append("<!-- paint: %s | attach: %s | prefix: Create an image, 16:9. | note: %s, %s -->" % [
				target, "; ".join(attach), name, {"free_men_dead": "men and the dead", "free_women": "women"}.get(sheet, sheet.replace("_", " and the "))])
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
					"body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender%s): fit each one.") \
					% (", the orc strong, the goblin small" if sheet == "women" else "")
				if fit != "":
					body += ("\n\nThe fourth attached picture is another armor of this game, **already right on %s**: take " +
						"from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it " +
						"draws in at the waist. Yours sits exactly as close.") % ("these same six women" if sheet == "women" else \
						"these same four women (and on two others, who are not in yours)")
				body += ("\n\n**Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at " +
					"most one square** outside her green outline on either side; the **small white gap between her near arm and her waist " +
					"stays white and open**; it is narrowest at the waist; her neck and her whole head stay green." + (" The **orc woman's " +
					"mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's." if sheet == "women" else "")) if GameData.item_slot(id) == "chest" else ""
				if REPAINT.has(id):
					body += "\n\n" + str(REPAINT[id])
			text.append(_quote(body))
			text.append("")
			pictures += 1
			if lead == "":
				lead = target
	for sheet in MIXED:
		text.append_array(_mixed_prompt(sheet, all))
		pictures += 1
	var file := FileAccess.open(PROMPTS, FileAccess.WRITE)
	file.store_string("\n".join(text).strip_edges() + "\n")
	print("%d pieces, %d pictures" % [n, pictures])


## A mixed sheet's section: its own list of who stands where in what, then each piece's description, the men's pictures of the
## pieces attached for the design.
func _mixed_prompt(sheet: String, all: Dictionary) -> Array:
	var figures: Array = MIXED[sheet]["figures"]
	var cols := int(MIXED[sheet]["cols"])
	var ids: Array = []
	for f in figures:
		if not f[1] in ids:
			ids.append(f[1])
	var who := func(f): return "%s, in the **%s**" % [WHO[f[0]], str(GameData.item(f[1])["name"]).to_lower()]
	var dir := "art_source/gemini/gear_layers/"
	var attach := [dir + "mannequins_%s.png" % sheet, dir + "dressed_%s.png" % sheet]
	attach.append_array(ids.map(func(id): return dir + id + "_men.png"))
	var style := _style(figures.size(), ", ".join(figures.slice(0, cols).map(who)), ", ".join(figures.slice(cols).map(who)))
	var one := "Add only one thing, the same on every figure: the piece described below, worn as it would sit on a real body and fitted to each one's own build (wider " + \
		"on the broad ones, longer on the tall ones, smaller on the small ones), each the same piece in the same colours, with the same marks and the same wear, " + \
		"only its size and cut fitted to the body. A winged figure's wings stay exactly as they are, mannequin green: the piece passes under them."
	assert(style.contains(one), "the shared text changed: say the mixed sheets' part again")
	style = style.replace(one, ("Add to each figure only the one piece named for it above, one of the %d described below, worn as it would sit on that body: these are the " +
		"dead, gaunt and bony, so it hangs close on narrow shoulders. The figures of one column wear the same piece, the same colours, marks and wear, fitted to each.") % ids.size())
	var body := style
	for i in ids.size():
		body += "\n\n**The %s** (its column is number %d; the %s attached picture shows it on living men: take its design from there, exactly, and only its design, not their bodies). %s" % [
			str(GameData.item(ids[i])["name"]).to_lower(), i + 1, ["third", "fourth", "fifth", "sixth"][i], all[ids[i]]]
	return ["### The skeleton and the draugr in their own armor (`%s`)" % sheet, "",
		"Three pieces on the two of them in one picture; the free men's were painted without them (2026-12-22). Cut with `cut %s`." % sheet, "",
		"<!-- paint: %s%s.png | attach: %s | prefix: Create an image, 16:9. | note: three pieces on the skeleton (top) and the draugr (bottom) -->" % [dir, sheet, "; ".join(attach)], "",
		_quote(body), ""]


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
		var sets := wearers(id, missing, record)
		if sets.is_empty():
			continue
		for sheet in sheets_for(sets, id):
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
				var shift: Vector2 = SHIFTS.get("%s_%s" % [id, sheet], {}).get(set_id, Vector2.ZERO)
				if StillLayer.cut(painted, set_id, layer_name(id), -(Vector2(at) + shift), stretch, "", known) > 0:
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
			_save_record({id: record.get(id, [])})  # after every picture, so a run stopped halfway keeps who was cut
	for sheet in MIXED:
		if only.is_empty() or sheet in only:
			done += _cut_mixed(sheet, again)
	print("%d layers cut" % done)


## Cuts a mixed sheet (MIXED), once painted: each figure's piece into its set's layer.
func _cut_mixed(sheet: String, again: bool) -> int:
	var path := _painted(sheet)
	if path == "":
		return 0
	var check_path := path.get_basename() + "_check.png"
	if not again and FileAccess.file_exists(check_path) and FileAccess.get_modified_time(check_path) >= FileAccess.get_modified_time(path):
		return 0
	var figures: Array = MIXED[sheet]["figures"]
	var places := places_of(figures.map(func(f): return f[0]), int(MIXED[sheet]["cols"]))
	var painted := StillLayer.load_image(path)
	var stretch := Vector2(painted.get_size()) / Vector2(SHEET * ZOOM)
	var known := {"first": true}
	var check := Image.create(SHEET.x, SHEET.y, false, Image.FORMAT_RGBA8)
	check.fill(Color(0.85, 0.85, 0.82))
	var done := 0
	for i in figures.size():
		var set_id := str(figures[i][0])
		var id := str(figures[i][1])
		var at: Vector2i = places[i]
		var bare := _bare(set_id)
		check.blend_rect(bare, Rect2i(Vector2i.ZERO, bare.get_size()), at)
		if StillLayer.cut(painted, set_id, layer_name(id), -Vector2(at), stretch, "", known) == 0:
			push_warning("%s %s: nothing found on the %s" % [sheet, id, set_id])
			continue
		var layer := StillLayer.load_image(ProjectSettings.globalize_path("%s%s/%s.png" % [StillLayer.OUT, set_id, layer_name(id)]))
		check.blend_rect(layer, Rect2i(Vector2i.ZERO, layer.get_size()), at)
		var cut_sets: Array = _cut_record().get(id, [])
		if not set_id in cut_sets:
			cut_sets.append(set_id)
		_save_record({id: cut_sets})
		done += 1
	check.resize(SHEET.x * 4, SHEET.y * 4, Image.INTERPOLATE_NEAREST)
	check.save_png(check_path)
	return done


func _fit(only: Array) -> void:
	for id in pieces():
		if (not only.is_empty() and not id in only) or GameData.item_slot(id) != "chest":
			continue
		var sheet: String = "free_women" if str(GameData.item(id).get("faction", "")) == "undead" else "women"
		var places := layout(sheet)
		var path := _painted("%s_%s" % [id, sheet])
		if path == "":
			continue
		var painted := StillLayer.load_image(path)
		var step := Vector2(painted.get_size()) / Vector2(SHEET)
		var parts := PackedStringArray()
		var wide := PackedStringArray()
		for set_id in places:
			var bare := _bare(set_id)
			var body := bare.get_used_rect()
			var all := 0
			var most := 0
			for y in range(body.position.y, body.end.y):
				var first := -1
				var last := -1
				for x in bare.get_width():
					if bare.get_pixel(x, y).a >= 0.5:
						first = x if first < 0 else first
						last = x
				if first < 0:
					continue
				var row := 0
				for x in range(first - 12, last + 13):
					if x >= first and x <= last:
						continue
					var at := (Vector2(Vector2i(x, y) + places[set_id]) + Vector2(0.5, 0.5)) * step
					if at.x < 0 or at.y < 0 or at.x >= painted.get_width() or at.y >= painted.get_height():
						continue
					var c := painted.get_pixelv(Vector2i(at))
					var white := minf(c.r, minf(c.g, c.b)) > 0.84
					var green := c.g > c.r + 0.18 and c.g > c.b + 0.18
					if not white and not green:
						row += 1
				all += row
				most = maxi(most, row)
			parts.append("%s %d (%d)" % [str(set_id).trim_suffix("_female"), all, most])
			if most > FIT_ROW or all > FIT_ALL:
				wide.append(str(set_id).trim_suffix("_female"))
		print("%s: %s%s" % [id, ", ".join(parts), "  TOO WIDE on the " + ", ".join(wide) if not wide.is_empty() else ""])


## Writes these pieces' lines, the others' kept as they are in the file (so two runs with different pieces can go at once).
static func _save_record(lines: Dictionary) -> void:
	var lock := ProjectSettings.globalize_path(DIR + "cut.lock")
	for i in 250:  # one run at a time (2026-12-22: two at once lost lines)
		if DirAccess.make_dir_absolute(lock) == OK:
			break
		OS.delay_msec(20)
	var record := _cut_record()
	record.merge(lines, true)
	var file := FileAccess.open(DIR + "cut.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(record, "\t", true) + "\n")
	file.close()
	DirAccess.remove_absolute(lock)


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
