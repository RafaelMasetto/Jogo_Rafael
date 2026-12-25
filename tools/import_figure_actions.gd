extends SceneTree
## Step 25: bakes the people's attack and death clips from Gemini (see art_source/gemini/figures_prompts.md). For each
## paper-doll set with an actions sheet in art_source/gemini/figures/<set>/:
##   actions_bare.png   the bare body, 6 by 5 frames on white: row 1 a one-handed slash, 2 a thrust, 3 a two-handed swing,
##                      4 a bow shot, 5 a death
##   <layer>.png        the same sheet with only that thing added: a worn layer of the set (top-gambeson, head-helmet,
##                      hair-hair-1-short-beard...), a weapon (weapon-<art>) or a shield (shield-<look>)
## The difference of a sheet and the bare one is the thing's own frames. Each frame is cut onto the set's canvas (its
## bare.png), anchored by the legs, and written as a strip, as tools/import_animations.gd writes PixelLab's:
##   assets/units/paperdoll/<set>/anim/<clip>/<layer>.png   clips attack_slash, attack_thrust, attack_heavy, attack_shoot,
##                                                          death; a thing seen only in some rows gets only those clips
##   assets/units/paperdoll/<set>/anim/anims.json          the clips added ("gemini": true), the others kept
## Paperdoll.animations() plays a person's attack clip (their weapon's family) and death when every part of them has
## frames in it, and the battle's lunge and topple otherwise.
## Step 27: a set may have more sheets, each in its own folder with the same names (SHEETS): sheet B, in <set>/b/, is the
## guards and the shield (rows: a one-handed guard, a two-handed guard, braced behind a shield, a shield punch, thrown back
## and down). Its stances' clips loop their last HOLD frames while the stance lasts ("hold" in the manifest).
## Sheet C, in <set>/c/, is the spears and polearms (2026-12-17, docs/weapon_motions.md): a two-handed thrust (C1), the
## polearm's long cut (C6), the one-handed spear thrust overhand over a shield (C7), hook and pull (C3), bracing for a
## charge (C5). A bare sheet may be saved as PNG, JPEG or WebP (actions_bare.*).
##
## Usage (from the project folder; then let Godot import the strips):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/import_figure_actions.gd [-- SET ... [sheet=12/axes ...]]
## (sheet=FOLDER bakes only that sheet of the sets named, as c or 12/axes: a whole set takes minutes; with layer=NAME, as
## layer=shield-wooden, only that layer of a sheet baked before, about half a minute, and several may run at once. A new
## sheet the quick way: layer=bare first, which clears its clips and writes the body and the manifest; then its layers, side by side)
## A layer painted over the sheet's mannequin (actions_mannequin.png, tools/make_mannequin.gd; from sheet 4 of the elf woman
## on, the owner's choice of 2026-12-18) is cut by its colour, not by its difference: the bake sees it by the green.
## (pilot=DIR also cuts the mannequin pilot's pictures, pilot-<layer>.*, painted over actions_mannequin.png, by their colour
## instead of their difference, and writes their strips to DIR/<clip>/, out of the game's art, to compare; 2026-12-18)
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import

const SOURCE := "res://art_source/gemini/figures/"
const OUT := "res://assets/units/paperdoll/"
const COLS := 6
const ROWS := 5
## Each sheet's folder (under the set's) and its rows' clips, top to bottom.
const SHEETS := {
	"": ["attack_slash", "attack_thrust", "attack_heavy", "attack_shoot", "death"],
	"b": ["guard_one", "guard_two", "brace", "shield_punch", "thrown_back"],
	"c": ["attack_thrust_two", "attack_pole_cut", "attack_thrust_over", "attack_hook", "brace_spear"],
}
## The 12-frame sheets (2026-12-17, art_source/gemini/figures_12frame_plan.md): in <set>/12/<folder>/, 6 by 4 cells, two
## clips of 12 frames each (rows 1-2 and rows 3-4, read like a book). "" is a half not painted (yet).
## The big weapons' sheets hold ONE clip (the owner, 2026-12-18: a greatsword held up had no room in a cell four fifths
## figure): 6 by 2 cells, the figure small in the lower half of each, its folder named for its clip; their clips keep
## ABOVE_12 more pixels over the set's canvas for the blade (anims.json "above"), the room the battle's MARGIN gives.
const SHEETS_12 := {
	"swords": ["sword_slash", "sword_parry"], "swords2": ["sword_riposte", "sword_feint"],
	"greatsword_slash": ["greatsword_slash"], "greatsword_headsman": ["greatsword_headsman"],
	"greatsword_parry": ["greatsword_parry"], "greatsword_riposte": ["greatsword_riposte"],
	"axes": ["axe_chop", "axe_hook"], "axes2": ["axe_kindling", ""],
	"greataxe_strike": ["greataxe_strike"], "greataxe_roundhouse": ["greataxe_roundhouse"],
	"greataxe_kindling": ["greataxe_kindling"],
	"maces": ["mace_bash", "mace_daze"], "maces2": ["mace_nerve", ""],
	"flail": ["flail_bash", "flail_daze"], "maul_bash": ["maul_bash"], "maul_daze": ["maul_daze"], "maul_nerve": ["maul_nerve"],
	"daggers": ["dagger_stab", "dagger_gap"], "daggers2": ["dagger_kindness", "sickle_stab"],
	"spear_thrust": ["spear_thrust"], "spear_thrust_two": ["spear_thrust_two"], "spear_brace": ["spear_brace"],
	"spear_sweep": ["spear_sweep"], "spear_stake": ["spear_stake"], "spear_stake_two": ["spear_stake_two"],
	"pole_cut": ["pole_cut"], "pole_hook": ["pole_hook"],
	"bows": ["bow_shoot", "bow_rain"], "crossbows": ["crossbow_shoot", "crossbow_reload"],
	"throws": ["throw_over", "throw_flick"], "shield": ["shield_wall", "shield_bash"], "body": ["die", "punch"],
	"freehand": ["collar", "dirt"], "tricks": ["net", "snare"], "voice": ["war_cry", "horn"], "care": ["bind", "call_out"],
}
const FRAMES_12 := 12
const ABOVE_12 := 32
## A clip whose weapon stands higher still: the glaive held straight up, 12 pixels over that room (2026-12-25).
const ABOVE_12_BY_CLIP := {"pole_cut": 48}
## And on each side of the canvas: a greatsword held level at full reach, swept to the left or right of her (6a, 2026-12-18).
const SIDE_12 := 32
## A 12-frame clip's frame time: half a 6-frame clip's, so a move lasts the same; heavier moves and stances slower.
const TIME_12 := 0.035
const TIME_12_BY_CLIP := {"greatsword_slash": 0.045, "greatsword_headsman": 0.05, "greataxe_strike": 0.045,
	"greataxe_roundhouse": 0.05, "maul_bash": 0.05, "maul_daze": 0.05, "maul_nerve": 0.05, "die": 0.05, "bow_shoot": 0.04, "bow_rain": 0.045,
	"crossbow_shoot": 0.04, "crossbow_reload": 0.05, "sword_parry": 0.045, "greatsword_parry": 0.045, "shield_wall": 0.045,
	"spear_brace": 0.045}
## The 12-frame stances: their last frames looped while the stance lasts.
const HOLD_12 := {"sword_parry": 4, "greatsword_parry": 4, "shield_wall": 4, "spear_brace": 4}
const CLIP_TIME := {"attack_slash": 0.07, "attack_thrust": 0.07, "attack_heavy": 0.09, "attack_shoot": 0.08, "death": 0.1,
	"guard_one": 0.09, "guard_two": 0.09, "brace": 0.09, "shield_punch": 0.07, "thrown_back": 0.09,
	"attack_thrust_two": 0.08, "attack_pole_cut": 0.09, "attack_thrust_over": 0.07, "attack_hook": 0.09, "brace_spear": 0.09}
## The owner, 2026-12-16: on the sheets painted from the human man's poses, two rows hold frames that break the motion:
## the thrust's frame 5 draws the fist back across the chest, onto the shield (it looks held in the striking hand), and
## the two-handed swing's frame 3 sends the weapon back to the upper left, away from the enemy, and its frame 6 leaves it
## flat at the hip. Those frames are left out of the clips (the frames kept, counted from 0). A set whose bare sheet was
## painted from the new description of those rows (figures_prompts.md, *Fixes for the next sheets*) is not listed.
const OLD_POSE_SETS := ["human_male", "human_female", "dwarf_male"]
const KEEP_FRAMES := {"attack_thrust": [0, 1, 2, 3, 5], "attack_heavy": [0, 1, 3, 4]}
## A set's own frames to keep (a frame may be shown twice), for a row with one bad frame: the dwarf woman's sheet C row 3
## crouches in frame 4 where the overhand thrust's hit should be held (kept by the owner, 2026-12-17), so the hit shows twice.
## The human man's two-handed swing (the owner, 2026-12-17): his frame 3 is the lower wind-up (the fists at the shoulder) and
## frame 2 the higher one (over the head), so they play 3 before 2; his frame 6 stays out (flat at the hip).
const KEEP_FRAMES_BY_SET := {"dwarf_female": {"attack_thrust_over": [0, 1, 2, 2, 4, 5]},
	"human_male": {"attack_heavy": [0, 2, 1, 3, 4]},
	# The elf woman's sword parry (sheet 1, 2026-12-17): her frames 11 and 12 drop the guard to her chest, so the held loop
	# (its last 4 frames) would flicker; it loops her roof, frames 9 and 10 (the sword level over her head), instead. Her
	# frame 8 is a beat with the shield arm, the sword kept ready at her chest.
	# Her last kindness (sheet 5, 2026-12-18): frame 1 stands with the arms hanging and the figure a little bigger, not in
	# the guard; frame 12 is the guard, so it opens the clip too.
	"elf_female": {"sword_parry": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 8, 9],
		"dagger_kindness": [11, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]}}
## The stances: their last frames are the held guard, looped while the stance lasts.
const HOLD := {"guard_one": 3, "guard_two": 3, "brace": 3}
## How far a pixel must change to belong to the added thing: finer for what is worn (a coat close to the skin's colour),
## coarser for weapons (a blade crossing the body's outline).
const TOLERANCE_WORN := 0.06
## The width every sheet is cut at (the size of the first sheets, which the numbers here were tuned on).
const SHEET_WIDTH := 1344
## Sets whose worn sheets were saved another way than their bare sheet (the owner, 2026-12-16: the bare one as Gemini's
## 1344-wide picture, the worn ones as its 2688-wide JPEG, shrunk by tools/sheet_to_png.gd): every pixel of the body
## differs a little, and at 0.06 the hood and the trousers carried ghosts of her torso and face over the other layers.
const TOLERANCE_WORN_BY_SET := {"dwarf_female": 0.14}
const TOLERANCE_HELD := 0.16
## Specks of difference smaller than this (in the sheet's pixels) are the body's outline shifting, not the thing.
const MIN_SPECK := 30
## A row whose layer frames have fewer pixels than this in all (on the set's canvas) has no such thing: no clip for it.
const MIN_ROW_PIXELS := 12
## ... and at least this share of the busiest row's: a held thing (weapon, shield) is asked for in some rows only, and the
## others keep a ghost of the body's outline; a worn thing is in every row.
const ROW_SHARE := 0.25
const ROW_SHARE_HELD := 0.5
## A frame of a written weapon or shield row drawing under this share of the row's mean is said to be empty.
const EMPTY_FRAME_SHARE := 0.25


## The grid of the sheet being baked (6 by 5 for sheets A, B and C, 6 by 4 for the 12-frame ones, 6 by 2 for a one-clip one) and its frames a clip.
var _cols := COLS
var _rows := ROWS
var _per_clip := COLS
var _above := 0  # a one-clip 12-frame sheet: the pixels its clips keep over the set's canvas (ABOVE_12)
var _side := 0  # and on each side of it (SIDE_12)
var _only_layer := ""  # layer=shield-wooden: that layer alone, the sheet's others and the manifest left as they are
var _nobody := PackedByteArray()  # the white round the bare sheet's figures, worked out once a sheet (_mend_hidden_fist)
var _pilot_out := ""  # pilot=DIR: where the mannequin pilot's strips go


func _init() -> void:
	var wanted := []
	var only_sheets := []  # sheet=12/axes: that sheet alone (one set's whole bake takes minutes)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("sheet="):
			only_sheets.append(a.trim_prefix("sheet="))
		elif a.begins_with("pilot="):
			_pilot_out = a.trim_prefix("pilot=")
		elif a.begins_with("layer="):
			_only_layer = a.trim_prefix("layer=")
		else:
			wanted.append(a)
	var root := ProjectSettings.globalize_path(SOURCE)
	var done := 0
	for set_id in DirAccess.get_directories_at(root):
		if not wanted.is_empty() and not wanted.has(set_id):
			continue
		var any := false
		for sheet in SHEETS:
			if not only_sheets.is_empty() and not only_sheets.has(sheet):
				continue
			if _bare_path(root.path_join(set_id).path_join(sheet)) != "":
				any = _import_sheet(set_id, sheet) or any
		for folder in SHEETS_12:
			if not only_sheets.is_empty() and not only_sheets.has("12/" + folder):
				continue
			if _bare_path(root.path_join(set_id).path_join("12").path_join(folder)) != "":
				any = _import_sheet(set_id, "12/" + folder) or any
		if any:
			done += 1
	print("%d sets with action clips" % done)
	quit()


func _import_sheet(set_id: String, sheet: String) -> bool:
	var twelve := sheet.begins_with("12/")
	var clips: Array = SHEETS_12[sheet.trim_prefix("12/")] if twelve else SHEETS[sheet]
	_cols = COLS
	_rows = clips.size() * 2 if twelve else ROWS
	_per_clip = FRAMES_12 if twelve else COLS
	_above = int(ABOVE_12_BY_CLIP.get(clips[0], ABOVE_12)) if twelve and clips.size() == 1 else 0
	# Every 12-frame clip keeps room on each side: a flail's ball flung out at full reach left the 76-pixel canvas too.
	_side = SIDE_12 if twelve else 0
	var src := ProjectSettings.globalize_path(SOURCE).path_join(set_id).path_join(sheet)
	var set_dir := ProjectSettings.globalize_path(OUT).path_join(set_id)
	var rest := _load(set_dir.path_join("bare.png"))
	if rest == null:
		push_error("%s: no paper-doll set" % set_id)
		return false
	var bare := _load(_bare_path(src))
	# Every sheet at the width the cutting was tuned on (MIN_SPECK, MAX_HOLE, the tolerances): Gemini's own JPEG is twice
	# as wide, and at that size every stray speck of the body's outline was four times the pixels and passed for part of
	# the thing (the elf woman's sheet 2, 2026-12-17). Shrunk smoothly, the JPEG's noise averages out too.
	# A one-clip sheet laid into doubled cells (tools/make_tall_sheet.gd) is worked on twice as wide, so the figure in it is
	# still the size the cutting was tuned on.
	var width := work_width(_above > 0)
	if bare.get_width() > width:
		bare.resize(width, roundi(bare.get_height() * float(width) / bare.get_width()), Image.INTERPOLATE_LANCZOS)
	var cell := Vector2i(bare.get_width() / _cols, bare.get_height() / _rows)
	var stand := rest.get_used_rect()
	var bare_cells: Array = []
	for k in _cols * _rows:
		bare_cells.append(_clear_white(bare.get_region(_cell_rect(k, cell))))
	var scale := float(stand.size.y) / (bare_cells[0] as Image).get_used_rect().size.y
	# Where each frame goes: its legs' middle, from the bare figure.
	var anchors: Array = []
	for k in _cols * _rows:
		var img: Image = bare_cells[k]
		anchors.append(_legs_mid(img, img.get_used_rect()))
	for clip in clips:
		if clip == "" or not _only_layer in ["", "bare"]:
			continue
		var d := set_dir.path_join("anim").path_join(clip)
		if DirAccess.dir_exists_absolute(d):
			for f in DirAccess.get_files_at(d):
				DirAccess.remove_absolute(d.path_join(f))
		DirAccess.make_dir_recursive_absolute(d)
	_nobody = PackedByteArray()
	var body_rects: Array = []
	for img in bare_cells:
		body_rects.append((img as Image).get_used_rect())
	if _only_layer in ["", "bare"]:
		_write(set_dir, clips, "bare", bare_cells, body_rects, anchors, scale, cell, rest.get_size(), stand)
	var layers := 0
	# One sheet per layer name: when a repaint was saved under another extension (weapon-hammer.jpeg beside the old
	# weapon-hammer.png), the newest file wins and the bake says so, rather than the alphabetical last one quietly.
	var newest := {}
	for file in DirAccess.get_files_at(src):
		# Not layers: the bare sheet, the mannequin (tools/make_mannequin.gd) and the mannequin pilot's pictures.
		if not (file.get_extension().to_lower() in ["png", "jpg", "jpeg", "webp"]) or file.begins_with("actions_"):
			continue
		if _only_layer != "" and file.get_basename() != _only_layer:
			continue
		if file.begins_with("pilot-") and _pilot_out == "":
			continue
		var key := file.get_basename()
		if newest.has(key):
			var other: String = newest[key]
			var keep := file if FileAccess.get_modified_time(src.path_join(file)) >= FileAccess.get_modified_time(src.path_join(other)) else other
			print("%s: two sheets named %s (%s, %s): baking the newer, %s; delete the other" % [set_id, key, other, file, keep])
			newest[key] = keep
		else:
			newest[key] = file
	for file in newest.values():
		var name := (file as String).get_basename()
		var dressed := _load(src.path_join(file))
		if dressed.get_size() != bare.get_size():
			dressed.resize(bare.get_width(), bare.get_height(), Image.INTERPOLATE_LANCZOS)  # Gemini's big JPEG: smoothly, so its noise averages out
		var pilot := name.begins_with("pilot-")
		var kind := name.trim_prefix("pilot-")  # what it is: weapon-..., shield-..., hair-..., or a worn thing
		var held := kind.begins_with("weapon-")
		var layer: Image
		var keyed := pilot or _on_mannequin(dressed)
		if keyed:
			layer = _by_colour(dressed)
			if kind.begins_with("shield-"):
				_mend_hidden_fist(layer, dressed, bare)
		else:
			layer = _difference(bare, dressed, TOLERANCE_HELD if held else float(TOLERANCE_WORN_BY_SET.get(set_id, TOLERANCE_WORN)), not held)
		# Cut by colour, a thing has no holes to fill: what it surrounds is the mannequin's green (a fist in a sleeve).
		if keyed:
			pass
		elif not held and not kind.begins_with("shield-") and not kind.begins_with("hair-"):
			_fill_enclosed(layer, dressed, MAX_HOLE)
		elif kind.begins_with("hair-"):
			_fill_enclosed(layer, dressed, MAX_HOLE_HAIR)  # silver or pale hair over pale skin: pinholes, not the face
		# A held thing flung out past its cell's right edge, over the white beside the next frame (the flail's ball at full
		# reach, 2026-12-18), is followed across the edge before each cell keeps its main parts, so the next frame does not
		# keep a stray piece of it.
		# Cut by colour (2026-12-25), each piece across an edge goes whole to the figure it hangs on, to either side: a spear's butt or hair streaming
		# behind her had been left to the frame before. Cut by difference, the old way, to the right only.
		var loose := held or kind.begins_with("hair-")
		var beside: Array = _pieces_across(layer, cell, body_rects) if keyed and loose and twelve else []
		var side_reach: Array = reaches(layer, cell, _cols, _rows) if beside.is_empty() and held and twelve else []
		# What is cut by colour has no ghosts of the body's outline: its small pieces are its own (a shaft seen behind a fist).
		_keep_main_parts(layer, cell, HELD_PART_SHARE if keyed and held else MAIN_PART_SHARE)
		var left := 0 if beside.is_empty() else reach_width(cell)
		var right := 0 if beside.is_empty() and side_reach.is_empty() else reach_width(cell)
		var mids: Array = anchors.map(func(mid: float) -> float: return mid + left)
		var cells: Array = []
		var bodies: Array = []
		# A weapon sheet is played in one row, so a long blade may be painted on past its row's top, over the white of
		# the row above (the owner, 2026-12-17): its frames are cut taller, with what crosses the edge joined on.
		# (A one-clip sheet's tall cells leave the blade room in its own cell: nothing to follow.)
		var reach: Array = _overhangs(layer, cell) if held and _above == 0 else []
		var up := 0 if reach.is_empty() else _overhang(cell)
		for k in _cols * _rows:
			var big := Image.create(left + cell.x + right, cell.y + up, false, Image.FORMAT_RGBA8)
			if up > 0:
				big.blit_rect(reach[k], Rect2i(Vector2i.ZERO, (reach[k] as Image).get_size()), Vector2i(left, 0))
			big.blit_rect(layer, _cell_rect(k, cell), Vector2i(left, up))
			if not beside.is_empty():
				big.blend_rect(beside[k], Rect2i(Vector2i.ZERO, (beside[k] as Image).get_size()), Vector2i(0, up))
			elif right > 0:
				big.blit_rect(side_reach[k], Rect2i(Vector2i.ZERO, (side_reach[k] as Image).get_size()), Vector2i(left + cell.x, up))
			cells.append(big)
			var body: Rect2i = body_rects[k]
			bodies.append(Rect2i(body.position + Vector2i(left, up), body.size))
		layers += _write(set_dir, clips, name, cells, bodies, mids, scale, cell, rest.get_size(), stand)
	if not _only_layer in ["", "bare"]:
		print("%s (sheet %s): %s alone, %d clips" % [set_id, sheet, _only_layer, layers])
		return true
	# The clips in the set's manifest, beside PixelLab's.
	var path := set_dir.path_join("anim").path_join("anims.json")
	var manifest = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else {}
	if not manifest is Dictionary:
		manifest = {}
	for r in clips.size():
		if clips[r] == "":
			continue
		var entry := {"frames": _kept(set_id, clips[r]).size(), "time": _clip_time(clips[r]), "gemini": true}
		if HOLD.has(clips[r]) or HOLD_12.has(clips[r]):
			entry["hold"] = HOLD.get(clips[r], HOLD_12.get(clips[r], 0))
		if twelve:
			entry["twelve"] = true
		if _above > 0:
			entry["above"] = _above
		if _side > 0:
			entry["side"] = _side
		manifest[clips[r]] = entry
	var out := FileAccess.open(path, FileAccess.WRITE)
	out.store_string(JSON.stringify(manifest, "\t", false) + "\n")
	print("%s%s: action clips for the body and %d layer clips" % [set_id, " (sheet " + sheet + ")" if sheet != "" else "", layers])
	return true


## Writes a layer's strips, one per clip whose row has it; returns how many. A row has it when it draws at least
## ROW_SHARE of what the layer's busiest row draws: a weapon asked for in one row leaves a few stray pixels in the others.
func _write(set_dir: String, clips: Array, name: String, cells: Array, bodies: Array, anchors: Array, scale: float, cell: Vector2i,
		size: Vector2i, stand: Rect2i) -> int:
	var strips: Array = []
	var counts: Array = []
	var frames_of: Array = []
	var set_id := set_dir.get_file()
	for r in clips.size():
		var keep: Array = _kept(set_id, clips[r])
		# A one-clip sheet's frames are taller by _above, all of it over the set's canvas, and wider by _side on each side:
		# the figure where it always is.
		var tall := Vector2i(size.x + _side * 2, size.y + _above)
		var raised := Rect2i(stand.position + Vector2i(_side, _above), stand.size)
		var strip := Image.create(tall.x * keep.size(), tall.y, false, Image.FORMAT_RGBA8)
		var pixels := 0
		var per_frame: Array = []
		for i in keep.size():
			var k: int = r * _per_clip + int(keep[i])
			var frame := _place(cells[k], bodies[k], anchors[k], scale, tall, raised)
			per_frame.append(_count(frame))
			pixels += per_frame[-1]
			strip.blit_rect(frame, Rect2i(Vector2i.ZERO, tall), Vector2i(tall.x * i, 0))
		strips.append(strip)
		frames_of.append(per_frame)
		counts.append(pixels * _per_clip / maxi(1, keep.size()))  # per frame, as if all: a row cut to fewer frames still weighs the same
	var busiest: int = counts.max()
	var written := 0
	for r in clips.size():
		if clips[r] == "":
			continue
		var kind := name.trim_prefix("pilot-")
		if name == "bare" or (counts[r] >= MIN_ROW_PIXELS and counts[r] >= busiest * (ROW_SHARE_HELD if kind.begins_with("weapon-") or kind.begins_with("shield-") else ROW_SHARE)):
			var dir := set_dir.path_join("anim").path_join(clips[r])
			if name.begins_with("pilot-"):
				dir = _pilot_out.path_join(clips[r])
				DirAccess.make_dir_recursive_absolute(dir)
			(strips[r] as Image).save_png(dir.path_join(name + ".png"))
			written += 1
			# A held thing Gemini left out of a frame (the elf's old spear, row 1, frame 5): said, to paint again.
			if kind.begins_with("weapon-") or kind.begins_with("shield-"):
				var mean := float(counts[r]) / _per_clip
				for i in (frames_of[r] as Array).size():
					if frames_of[r][i] < mean * EMPTY_FRAME_SHARE:
						print("%s: %s, %s, frame %d is (nearly) empty: paint it again" % [set_id, name, clips[r], int(_kept(set_id, clips[r])[i]) + 1])
	return written


## The widest a sheet is cut at: SHEET_WIDTH, or twice that for a one-clip sheet, whose cells tools/make_tall_sheet.gd
## doubled around the figure as it was painted.
static func work_width(one_clip: bool) -> int:
	return SHEET_WIDTH * (2 if one_clip else 1)


## How far a held thing may reach past its cell's right edge, over the white beside the next frame: a third of a cell.
static func reach_width(cell: Vector2i) -> int:
	return cell.x / 3


## Per cell, what of a held thing's layer crosses its right edge into the next cell (an image each_width wide, its
## left column against the cell's right edge): only the pixels joined to the cell's own across the edge. They are taken
## out of layer, so the next frame does not keep them. The last column has nothing beside it: empty images.
static func reaches(layer: Image, cell: Vector2i, cols: int, rows: int) -> Array:
	var rw := reach_width(cell)
	var out: Array = []
	var taken: Array = []
	for k in cols * rows:
		var img := Image.create(rw, cell.y, false, Image.FORMAT_RGBA8)
		out.append(img)
		if k % cols == cols - 1:
			continue
		var x1 := (k % cols + 1) * cell.x
		var y0 := (k / cols) * cell.y
		var seen := {}
		var todo: Array = []
		for y in range(y0, y0 + cell.y):
			if layer.get_pixel(x1 - 1, y).a <= 0.1:
				continue
			for dy in [-1, 0, 1]:
				var p := Vector2i(x1, y + dy)
				if p.y >= y0 and p.y < y0 + cell.y and not seen.has(p) and layer.get_pixelv(p).a > 0.1:
					seen[p] = true
					todo.append(p)
		while not todo.is_empty():
			var p: Vector2i = todo.pop_back()
			img.set_pixel(p.x - x1, p.y - y0, layer.get_pixelv(p))
			taken.append(p)
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var q: Vector2i = p + Vector2i(dx, dy)
					if q.x >= x1 and q.x < x1 + rw and q.y >= y0 and q.y < y0 + cell.y and not seen.has(q) and layer.get_pixelv(q).a > 0.1:
						seen[q] = true
						todo.append(q)
	for p in taken:
		layer.set_pixelv(p, Color(0, 0, 0, 0))
	return out


## Per cell, the pieces of a layer that cross an edge between two cells of a row and belong to that cell's figure, those parts of them that lie outside
## it (an image reach_width wider than the cell on each side); they are taken out of the layer. A piece belongs to the figure it is nearest to: a butt
## begins at its own fist, however far it runs into the next cell. As near to both, to the one with more of it.
func _pieces_across(layer: Image, cell: Vector2i, bodies: Array) -> Array:
	var rw := reach_width(cell)
	var out: Array = []
	for k in _cols * _rows:
		out.append(Image.create(cell.x + rw * 2, cell.y, false, Image.FORMAT_RGBA8))
	for row in _rows:
		var y0 := row * cell.y
		var seen := {}
		for col in range(1, _cols):
			for y in range(y0, y0 + cell.y):
				var from := Vector2i(col * cell.x, y)
				if seen.has(from) or layer.get_pixelv(from).a < 0.5 or layer.get_pixel(from.x - 1, y).a < 0.5:
					continue
				var piece: Array[Vector2i] = [from]
				seen[from] = true
				var i := 0
				while i < piece.size():
					for dy in [-1, 0, 1]:
						for dx in [-1, 0, 1]:
							var q: Vector2i = piece[i] + Vector2i(dx, dy)
							if q.x < 0 or q.x >= layer.get_width() or q.y < y0 or q.y >= y0 + cell.y or seen.has(q) or layer.get_pixelv(q).a < 0.5:
								continue
							seen[q] = true
							piece.append(q)
					i += 1
				var best := -1
				var best_far := INF
				var best_share := 0
				for c in [col - 1, col]:
					var body: Rect2i = bodies[row * _cols + c]
					body.position += Vector2i(c * cell.x, y0)
					var far := INF
					var share := 0
					for p in piece:
						var dx := maxi(0, maxi(body.position.x - p.x, p.x - body.end.x + 1))
						var dy := maxi(0, maxi(body.position.y - p.y, p.y - body.end.y + 1))
						far = minf(far, dx + dy)
						share += 1 if p.x / cell.x == c else 0
					if far < best_far or (far == best_far and share > best_share):
						best = c
						best_far = far
						best_share = share
				for p in piece:
					if p.x / cell.x == best:
						continue
					var at := Vector2i(p.x - best * cell.x + rw, p.y - y0)
					if at.x >= 0 and at.x < cell.x + rw * 2:
						(out[row * _cols + best] as Image).set_pixelv(at, layer.get_pixelv(p))
					layer.set_pixelv(p, Color(0, 0, 0, 0))
	return out


## How far a weapon may reach up into the row above: a quarter of a cell.
func _overhang(cell: Vector2i) -> int:
	return cell.y / 4


## Per cell, what of a weapon layer crosses its top edge into the row above (an image `_overhang` high, its bottom row
## against the cell's top): only the pixels joined to the cell's own across the edge. They are taken out of `layer`, so
## the frame above does not keep the tip at its feet. Nothing crosses: empty images, the frames as before.
func _overhangs(layer: Image, cell: Vector2i) -> Array:
	var ov := _overhang(cell)
	var out: Array = []
	var taken: Array = []
	for k in _cols * _rows:
		var img := Image.create(cell.x, ov, false, Image.FORMAT_RGBA8)
		out.append(img)
		var r := k / _cols
		if r == 0:
			continue
		var x0 := (k % _cols) * cell.x
		var y0 := r * cell.y
		var seen := {}
		var todo: Array = []
		for x in range(x0, x0 + cell.x):
			if layer.get_pixel(x, y0).a <= 0.1:
				continue
			for dx in [-1, 0, 1]:
				var p := Vector2i(x + dx, y0 - 1)
				if p.x >= x0 and p.x < x0 + cell.x and not seen.has(p) and layer.get_pixelv(p).a > 0.1:
					seen[p] = true
					todo.append(p)
		while not todo.is_empty():
			var p: Vector2i = todo.pop_back()
			img.set_pixel(p.x - x0, p.y - (y0 - ov), layer.get_pixelv(p))
			taken.append(p)
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var q := p + Vector2i(dx, dy)
					if q.x >= x0 and q.x < x0 + cell.x and q.y >= y0 - ov and q.y < y0 and not seen.has(q) and layer.get_pixelv(q).a > 0.1:
						seen[q] = true
						todo.append(q)
	for p in taken:
		layer.set_pixelv(p, Color(0, 0, 0, 0))
	return out


## A clip's frame time: the 6-frame clips' from CLIP_TIME, the 12-frame ones' from TIME_12_BY_CLIP or TIME_12.
func _clip_time(clip: String) -> float:
	return float(CLIP_TIME[clip]) if CLIP_TIME.has(clip) else float(TIME_12_BY_CLIP.get(clip, TIME_12))


## A sheet folder's bare sheet, whatever it was saved as; "" without one.
func _bare_path(dir: String) -> String:
	for ext in ["png", "jpg", "jpeg", "webp"]:
		if FileAccess.file_exists(dir.path_join("actions_bare." + ext)):
			return dir.path_join("actions_bare." + ext)
	return ""


## The frames of a row that go into its clip (KEEP_FRAMES, KEEP_FRAMES_BY_SET), counted from 0.
func _kept(set_id: String, clip: String) -> Array:
	if KEEP_FRAMES_BY_SET.get(set_id, {}).has(clip):
		return KEEP_FRAMES_BY_SET[set_id][clip]
	if OLD_POSE_SETS.has(set_id) and KEEP_FRAMES.has(clip):
		return KEEP_FRAMES[clip]
	return range(_per_clip)


## A frame (of the body or of a layer) shrunk and set on the set's canvas, its feet on the standing figure's feet, its
## legs' middle on the standing figure's middle. What the layer draws outside the body's box is kept.
func _place(img: Image, body: Rect2i, legs_mid: float, scale: float, size: Vector2i, stand: Rect2i) -> Image:
	var out := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	var box := img.get_used_rect()
	if not box.has_area():
		return out
	var part := img.get_region(box)
	part.resize(maxi(1, roundi(box.size.x * scale)), maxi(1, roundi(box.size.y * scale)), Image.INTERPOLATE_CUBIC)
	for y in part.get_height():
		for x in part.get_width():
			var c := part.get_pixel(x, y)
			part.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0) if c.a > 0.5 else Color(0, 0, 0, 0))
	var x0 := stand.position.x + stand.size.x / 2.0 + (box.position.x - legs_mid) * scale
	var y0 := stand.end.y - (body.end.y - box.position.y) * scale
	out.blend_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), Vector2i(roundi(x0), roundi(y0)))
	return out


## The pixels of `dressed` that differ from `bare`: the added thing, its holes filled (worn things), its specks dropped.
func _difference(bare: Image, dressed: Image, tolerance: float, fill: bool) -> Image:
	var layer := Image.create(bare.get_width(), bare.get_height(), false, Image.FORMAT_RGBA8)
	# The background is the white joined to the sheet's edges, not every light pixel: a light cream coat's highlights
	# are white enough to pass for it, and were left out as holes (the dwarf woman's gambeson, 2026-12-16).
	var outside := _outside(dressed)
	for y in bare.get_height():
		for x in bare.get_width():
			var a := bare.get_pixel(x, y)
			var b := dressed.get_pixel(x, y)
			if not outside[y * bare.get_width() + x] and absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > tolerance * 3.0:
				layer.set_pixel(x, y, Color(b.r, b.g, b.b, 1.0))
	_drop_specks(layer)
	if fill:
		for pass_i in 3:
			var add: Array[Vector2i] = []
			for y in range(1, layer.get_height() - 1):
				for x in range(1, layer.get_width() - 1):
					if layer.get_pixel(x, y).a > 0.5 or outside[y * layer.get_width() + x]:
						continue
					var n := 0
					for d in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]:
						if layer.get_pixelv(Vector2i(x, y) + d).a > 0.5:
							n += 1
					if n >= 5:
						add.append(Vector2i(x, y))
			for p in add:
				var c := dressed.get_pixelv(p)
				layer.set_pixelv(p, Color(c.r, c.g, c.b, 1.0))
	return layer


## The mannequin pilot's cut (2026-12-18): the thing painted over actions_mannequin.png (tools/make_mannequin.gd) is every
## pixel that is neither the background (the white joined to the sheet's edges) nor the mannequin's green. No comparison
## with the bare sheet, so Gemini's small shifts of the figure no longer leave its outline in the layer.
## Green: its green above both its red and its blue by GREEN_MARGIN (the bright and the dark green, and the JPEG's blur of
## them into the white or into each other).
const GREEN_MARGIN := 0.1
## A picture is painted over the mannequin when at least this share of what is drawn on it is the mannequin's green (a
## layer over the mannequin shows half or more of the green figure; one over the bare body, none).
const MANNEQUIN_SHARE := 0.2


func _on_mannequin(dressed: Image) -> bool:
	var drawn := 0
	var green := 0
	for y in range(0, dressed.get_height(), 2):
		for x in range(0, dressed.get_width(), 2):
			var c := dressed.get_pixel(x, y)
			if _white(c):
				continue
			drawn += 1
			if c.g - maxf(c.r, c.b) > 0.25:
				green += 1
	return drawn > 0 and green >= drawn * MANNEQUIN_SHARE


func _by_colour(dressed: Image) -> Image:
	var layer := Image.create(dressed.get_width(), dressed.get_height(), false, Image.FORMAT_RGBA8)
	var outside := _outside(dressed)
	for y in dressed.get_height():
		for x in dressed.get_width():
			if outside[y * dressed.get_width() + x]:
				continue
			var c := dressed.get_pixel(x, y)
			if c.g - maxf(c.r, c.b) > GREEN_MARGIN or _white(c):
				continue
			layer.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0))
	_drop_specks(layer)
	return layer


## How far round that fist the board is mended with it, in the sheet's pixels.
const RIM := 3


## A fist painted on a shield's inside where the bare figure has none (behind her back in the spear's stab, 2026-12-25): cut away with the
## mannequin's green it would leave a hole through the board, with nobody's hand in it. The hole is closed with the board around it, from its
## edges in; where the bare figure does stand, the green goes as ever and her own arm shows.
func _mend_hidden_fist(layer: Image, dressed: Image, bare: Image) -> void:
	if _nobody.size() != bare.get_width() * bare.get_height():
		_nobody = _outside(bare)
	var w := layer.get_width()
	# The fist's blurred rim is tinted with its green, and would tint the mending: it goes with the fist.
	var rim := {}
	for y in range(RIM, layer.get_height() - RIM):
		for x in range(RIM, w - RIM):
			var c := dressed.get_pixel(x, y)
			if not _nobody[y * w + x] or c.g - maxf(c.r, c.b) <= GREEN_MARGIN:
				continue
			var hers := false  # beside her own body: its outline a pixel off, no hidden fist
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					hers = hers or not _nobody[(y + dy) * w + x + dx]
			if hers:
				continue
			for dy in range(-RIM, RIM + 1):
				for dx in range(-RIM, RIM + 1):
					if _nobody[(y + dy) * w + x + dx]:
						rim[Vector2i(x + dx, y + dy)] = true
	for p in rim:
		layer.set_pixelv(p, Color(0, 0, 0, 0))
	var holes: Array[Vector2i] = []
	for y in range(1, layer.get_height() - 1):
		for x in range(1, w - 1):
			if _nobody[y * w + x] and layer.get_pixel(x, y).a < 0.5 and not _white(dressed.get_pixel(x, y)):
				holes.append(Vector2i(x, y))
	var closing := true
	while closing:
		var add := {}
		var left: Array[Vector2i] = []
		for p in holes:
			var near: Array[Color] = []
			var closed := 0
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var c := layer.get_pixelv(p + Vector2i(dx, dy))
					if c.a > 0.5:
						near.append(c)
					if c.a > 0.5 or not _nobody[(p.y + dy) * w + p.x + dx]:
						closed += 1  # board, or her own body
			if closed >= 4 and near.size() >= 2:  # (3 is a straight edge: the side open to nothing stays; at 5 a round hole's corners stopped it)
				# The middle one by brightness: the board's wood, not a mean of wood and outline.
				near.sort_custom(func(a: Color, b: Color) -> bool: return a.get_luminance() < b.get_luminance())
				add[p] = near[near.size() / 2]
			else:
				left.append(p)
		for p in add:
			layer.set_pixelv(p, add[p])
		holes = left
		closing = not add.is_empty()


## The gaps a worn thing surrounds on every side, filled with the dressed sheet's own colours: where the coat's shadows
## are the colour of the bare body's grey cloth under them, the difference misses them, and the body showed through in
## patches (the dwarf woman, whose bare sheet wears a grey top, 2026-12-16). Only gaps up to MAX_HOLE pixels (not a face
## inside a hood); hair is left out (it frames the face).
const MAX_HOLE := 500
## Hair is left open around the face, but pale hair over pale skin came out full of pinholes (the elf woman's long silver
## hair, 2026-12-17): only those are filled.
const MAX_HOLE_HAIR := 60
## Per frame, the thing is its big pieces (at least this share of the frame's biggest) and what touches them (within
## NEAR_PARTS pixels); the rest is the body's outline drawn a pixel or two off by Gemini, left loose around the figure
## (lines down her legs in the hood's layer, specks around the shield's; the owner, 2026-12-17).
const MAIN_PART_SHARE := 0.15
const NEAR_PARTS := 2
const HELD_PART_SHARE := 0.02


func _keep_main_parts(layer: Image, cell: Vector2i, part_share := MAIN_PART_SHARE) -> void:
	for k in _cols * _rows:
		var rect := _cell_rect(k, cell)
		var w := rect.size.x
		var h := rect.size.y
		var label := PackedInt32Array()
		label.resize(w * h)
		label.fill(-1)
		var sizes: Array[int] = []
		var at_bottom: Array[bool] = []
		for y in h:
			for x in w:
				if label[y * w + x] >= 0 or layer.get_pixel(rect.position.x + x, rect.position.y + y).a < 0.5:
					continue
				var id := sizes.size()
				var n := 0
				var bottom := false
				var todo: Array[Vector2i] = [Vector2i(x, y)]
				label[y * w + x] = id
				while not todo.is_empty():
					var p: Vector2i = todo.pop_back()
					n += 1
					bottom = bottom or p.y == h - 1
					for dy in [-1, 0, 1]:
						for dx in [-1, 0, 1]:
							var q := p + Vector2i(dx, dy)
							if q.x < 0 or q.y < 0 or q.x >= w or q.y >= h or label[q.y * w + q.x] >= 0:
								continue
							if layer.get_pixel(rect.position.x + q.x, rect.position.y + q.y).a < 0.5:
								continue
							label[q.y * w + q.x] = id
							todo.append(q)
				sizes.append(n)
				at_bottom.append(bottom)
		if sizes.size() <= 1:
			continue
		var biggest: int = sizes.max()
		# Big pieces, and what touches a cell's foot: a weapon reaching into the row above starts at that cell's bottom.
		var keep := PackedByteArray()
		keep.resize(sizes.size())
		for i in sizes.size():
			keep[i] = 1 if sizes[i] >= maxi(MIN_SPECK, roundi(biggest * part_share)) or at_bottom[i] else 0
		# Small pieces within NEAR_PARTS of a big one stay (a strand of hair, a buckle, the tip past a fist).
		var near := PackedByteArray()
		near.resize(sizes.size())
		for y in h:
			for x in w:
				var i := label[y * w + x]
				if i < 0 or keep[i] == 0:
					continue
				for dy in range(-NEAR_PARTS, NEAR_PARTS + 1):
					for dx in range(-NEAR_PARTS, NEAR_PARTS + 1):
						var qx := x + dx
						var qy := y + dy
						if qx >= 0 and qy >= 0 and qx < w and qy < h:
							var j := label[qy * w + qx]
							if j >= 0 and keep[j] == 0:
								near[j] = 1
		for y in h:
			for x in w:
				var i := label[y * w + x]
				if i >= 0 and keep[i] == 0 and near[i] == 0:
					layer.set_pixel(rect.position.x + x, rect.position.y + y, Color(0, 0, 0, 0))


func _fill_enclosed(layer: Image, dressed: Image, max_hole: int) -> void:
	var w := layer.get_width()
	var h := layer.get_height()
	var outside := _outside(dressed)
	# Reached from the background without crossing the layer: not a gap.
	var reached := PackedByteArray()
	reached.resize(w * h)
	var stack: Array[Vector2i] = []
	for i in w * h:
		if outside[i]:
			reached[i] = 1
			stack.append(Vector2i(i % w, i / w))
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		for d in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var q: Vector2i = p + d
			if q.x < 0 or q.y < 0 or q.x >= w or q.y >= h or reached[q.y * w + q.x] or layer.get_pixelv(q).a > 0.5:
				continue
			reached[q.y * w + q.x] = 1
			stack.append(q)
	# Each gap left, if small, takes the dressed colours.
	for i in w * h:
		if reached[i] or layer.get_pixel(i % w, i / w).a > 0.5:
			continue
		var gap: Array[Vector2i] = []
		var todo: Array[Vector2i] = [Vector2i(i % w, i / w)]
		reached[i] = 1
		while not todo.is_empty():
			var p: Vector2i = todo.pop_back()
			gap.append(p)
			for d in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
				var q: Vector2i = p + d
				if q.x < 0 or q.y < 0 or q.x >= w or q.y >= h or reached[q.y * w + q.x] or layer.get_pixelv(q).a > 0.5:
					continue
				reached[q.y * w + q.x] = 1
				todo.append(q)
		if gap.size() <= max_hole:
			for p in gap:
				var c := dressed.get_pixelv(p)
				layer.set_pixelv(p, Color(c.r, c.g, c.b, 1.0))


func _drop_specks(layer: Image) -> void:
	var w := layer.get_width()
	var seen := PackedByteArray()
	seen.resize(w * layer.get_height())
	for y in layer.get_height():
		for x in w:
			if seen[y * w + x] or layer.get_pixel(x, y).a < 0.5:
				continue
			var part: Array[Vector2i] = []
			var todo: Array[Vector2i] = [Vector2i(x, y)]
			while not todo.is_empty():
				var p: Vector2i = todo.pop_back()
				if p.x < 0 or p.y < 0 or p.x >= w or p.y >= layer.get_height() or seen[p.y * w + p.x] or layer.get_pixelv(p).a < 0.5:
					continue
				seen[p.y * w + p.x] = 1
				part.append(p)
				todo.append_array([p + Vector2i.RIGHT, p + Vector2i.LEFT, p + Vector2i.DOWN, p + Vector2i.UP])
			if part.size() < MIN_SPECK:
				for p in part:
					layer.set_pixelv(p, Color(0, 0, 0, 0))


func _legs_mid(frame: Image, used: Rect2i) -> float:
	var lo := used.end.x
	var hi := used.position.x
	for y in range(used.end.y - used.size.y / 4, used.end.y):
		for x in range(used.position.x, used.end.x):
			if frame.get_pixel(x, y).a > 0.5:
				lo = mini(lo, x)
				hi = maxi(hi, x)
	return (lo + hi) / 2.0 if hi >= lo else used.position.x + used.size.x / 2.0


func _clear_white(img: Image) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var stack: Array[Vector2i] = []
	for x in w:
		stack.append_array([Vector2i(x, 0), Vector2i(x, h - 1)])
	for y in h:
		stack.append_array([Vector2i(0, y), Vector2i(w - 1, y)])
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or seen[p.y * w + p.x]:
			continue
		seen[p.y * w + p.x] = 1
		if not _white(img.get_pixel(p.x, p.y)):
			continue
		img.set_pixel(p.x, p.y, Color(0, 0, 0, 0))
		stack.append_array([p + Vector2i.RIGHT, p + Vector2i.LEFT, p + Vector2i.DOWN, p + Vector2i.UP])
	_clear_paper(img)
	return img


## The paper shut in by the figure (between an arm on the hip and the side: the elf woman reaching for an arrow, 2026-12-24), which the
## white from outside does not reach: a patch of pure white this big (in the sheet's pixels) is no eye and no light on the skin.
const PAPER := 30


func _clear_paper(img: Image) -> void:
	var seen := {}
	for y in img.get_height():
		for x in img.get_width():
			var from := Vector2i(x, y)
			if seen.has(from) or img.get_pixel(x, y).a < 0.5 or not _pure_white(img.get_pixel(x, y)):
				continue
			var patch: Array[Vector2i] = [from]
			seen[from] = true
			var i := 0
			while i < patch.size():
				for step in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
					var q: Vector2i = patch[i] + step
					if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height() or seen.has(q) or img.get_pixelv(q).a < 0.5 or not _white(img.get_pixelv(q)):
						continue
					seen[q] = true
					patch.append(q)
				i += 1
			if patch.size() >= PAPER:
				for q in patch:
					img.set_pixelv(q, Color(0, 0, 0, 0))


## Which pixels of a sheet are its background: the white reached from the edges of the picture or of a cell (the cells
## are separated by white), 1 for each.
func _outside(img: Image) -> PackedByteArray:
	var w := img.get_width()
	var h := img.get_height()
	var seen := PackedByteArray()
	seen.resize(w * h)
	var stack: Array[Vector2i] = []
	for x in w:
		stack.append_array([Vector2i(x, 0), Vector2i(x, h - 1)])
	for y in h:
		stack.append_array([Vector2i(0, y), Vector2i(w - 1, y)])
	while not stack.is_empty():
		var p: Vector2i = stack.pop_back()
		if p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or seen[p.y * w + p.x]:
			continue
		if not _pure_white(img.get_pixel(p.x, p.y)):
			continue
		seen[p.y * w + p.x] = 1
		stack.append_array([p + Vector2i.RIGHT, p + Vector2i.LEFT, p + Vector2i.DOWN, p + Vector2i.UP])
	return seen


## The sheet's own white, strictly: a cream coat's palest highlights reach 0.96 to 0.98 and, with the looser _white,
## the background flowed into the coat through any gap in its outline. A background speck that is not quite this white
## does no harm: it differs too little from the bare sheet to join a layer.
func _pure_white(c: Color) -> bool:
	return minf(c.r, minf(c.g, c.b)) >= 0.985 and maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) <= 0.03


func _white(c: Color) -> bool:
	return minf(c.r, minf(c.g, c.b)) >= 0.88 and maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) <= 0.08


func _cell_rect(k: int, cell: Vector2i) -> Rect2i:
	return Rect2i((k % _cols) * cell.x, (k / _cols) * cell.y, cell.x, cell.y)


func _count(img: Image) -> int:
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5:
				n += 1
	return n


## Any picture Gemini gives, whatever its name says (the owner, 2026-12-16: "Save image as" gives a WebP named .png,
## the download button a JPEG): the format read from the file's first bytes.
func _load(path: String) -> Image:
	var bytes := FileAccess.get_file_as_bytes(path)
	if bytes.size() < 12:
		return null
	var img := Image.new()
	var err := ERR_FILE_UNRECOGNIZED
	if bytes[0] == 0x89 and bytes[1] == 0x50:
		err = img.load_png_from_buffer(bytes)
	elif bytes[0] == 0xFF and bytes[1] == 0xD8:
		err = img.load_jpg_from_buffer(bytes)
	elif bytes[0] == 0x52 and bytes[1] == 0x49 and bytes[8] == 0x57 and bytes[9] == 0x45:
		err = img.load_webp_from_buffer(bytes)
	if err != OK:
		push_error("%s: not a picture this tool reads" % path)
		return null
	img.convert(Image.FORMAT_RGBA8)
	return img
