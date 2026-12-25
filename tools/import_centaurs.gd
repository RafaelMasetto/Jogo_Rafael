extends SceneTree
## Puts the centaurs into the paper dolls (2026-12-23): their bodies and their four moves come from Gemini
## (art_source/gemini/centaur/frames/<sex>_<idle|gallop|hit|death>.png, tools/cut_centaur_sheets.py: twelve frames of 120 by 88,
## the feet on row 80), and **their human half is the human man's or woman's own top half, pixel for pixel**, so what was
## painted on the humans from the waist up sits on them as it is: helmets and hoods, hair, and the chest pieces down to
## the waist (their skirts would have to fall over a horse's shoulders: stand-ins, "lent" in the manifest, until they are
## painted for them). **A chest piece painted for them** (tools/cut_centaur_gear.py, centaur/gear/cut/<sex>_<piece>.png, on this
## very canvas; the first two 2026-12-24) takes the lent one's place, skirt and all: above the waist it is fitted as those are, and
## its skirt goes with the waist, whole, over the horse's shoulders and behind the near arm (_skirt).
##
## **The bardings** (step 45c; centaur/barding/cut/<sex>_<piece>.png) are painted on the same canvas and laid along the horse by tools/lay_barding.gd.
##
## It writes, like tools/import_paperdoll.gd and tools/import_animations.gd together:
##   assets/units/paperdoll/centaur_<sex>/bare.png and the lent layers, still
##   assets/units/paperdoll/centaur_<sex>/anim/<idle|walk|hit|death>/<layer>.png, strips of twelve, and anim/anims.json ("walk"
##     is the gallop)
##   their entries in assets/units/paperdoll/manifest.json
## What is on the head goes with the head, whole (it is found on each frame). The chest pieces are pulled along with the body
## (tools/anim_fit.gd) while the arms hang as they did; where the arms leave the body (POSES: a blow taken, the woman's
## gallop) the piece's body leans with the back, from the waist to the neck, and each sleeve is laid along its own arm. In the death
## the whole human half turns over (FALLS, _fall): the trunk lies along its spine, what is on the head turns with it. Run after either of those, then import the new pictures:
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/import_centaurs.gd
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import

const AnimFit := preload("res://tools/anim_fit.gd")
const LayBarding := preload("res://tools/lay_barding.gd")
const FRAMES := "res://art_source/gemini/centaur/frames/"
const OUT := "res://assets/units/paperdoll/"
const PAINTED := "res://art_source/gemini/centaur/gear/cut/"
const BARDINGS := "res://art_source/gemini/centaur/barding/cut/"
const CANVAS := Vector2i(120, 88)
const FEET := 80
## The middle of what stands on the ground: between the fore and the hind hooves, not under the man.
const CENTRE := 59
## The game's names for their moves, and the seconds a frame.
const MOVES := {"idle": ["idle", 0.11], "walk": ["gallop", 0.045], "hit": ["hit", 0.035], "death": ["death", 0.09]}
## Where the human's canvas lies on theirs, the row his waist is on (his canvas), and the columns between which his chest
## piece stops there: outside them hang the arms, whose sleeves and gloves go on down.
const HUMAN := {
	"male": {"at": Vector2i(35, 7), "waist": 40, "torso": [33, 44]},
	"female": {"at": Vector2i(34, 8), "waist": 39, "torso": [34, 44]},
}
## How far below the waist a chest piece's hem may hang, ragged, over the coat.
const HEM := 3
## The moves whose arms leave the body: on each frame how far the waist has gone from the rest pose, and where the two hands
## are (read off the frames by eye). The far hand is where a shield is held: in the gallop it does not swing with the arm.
const POSES := {
	"male hit": {
		"waist": [[0, 0], [0, 0], [0, 0], [0, 1], [0, -1], [0, 2], [0, 2], [0, 2], [0, 4], [0, 1], [0, 0], [0, 0]],
		"near": [[66, 52], [66, 52], [54, 36], [64, 52], [65, 47], [66, 50], [67, 53], [67, 53], [67, 55], [67, 52], [66, 53], [66, 53]],
		"elbow": [[64, 44], [62, 43], [58, 41], [60, 45], [59, 45], [62, 43], [63, 45], [63, 45], [64, 44], [64, 42], [64, 42], [64, 42]],  # (his bare chest hides the near one from _elbow)
		"far": [[82, 49], [87, 47], [89, 35], [88, 44], [87, 42], [86, 48], [88, 52], [86, 52], [85, 52], [85, 49], [83, 50], [83, 50]],
	},
	"female hit": {
		"waist": [[0, 0], [0, -1], [-1, -1], [-1, 0], [0, 0], [0, 5], [1, 8], [1, 4], [1, 1], [1, 0], [0, 0], [0, 0]],
		"near": [[66, 53], [64, 53], [73, 32], [71, 40], [70, 49], [68, 57], [61, 59], [64, 54], [64, 52], [67, 52], [67, 53], [66, 53]],
		"far": [[81, 50], [85, 45], [88, 41], [85, 44], [85, 46], [85, 53], [87, 58], [84, 53], [84, 51], [84, 49], [83, 50], [81, 50]],
	},
	"female walk": {
		"waist": [[-6, 1], [-7, 0], [-6, 0], [-5, 0], [-4, 0], [-6, 1], [-5, 1], [-6, 2], [-2, 0], [-2, 0], [-5, 0], [-6, 1]],
		"near": [[60, 52], [60, 51], [58, 49], [55, 49], [56, 47], [82, 45], [83, 45], [80, 48], [76, 50], [74, 49], [68, 51], [64, 52]],
		"far": [[77, 51], [78, 49], [81, 46], [85, 44], [85, 43], [59, 43], [63, 42], [62, 42], [63, 42], [64, 43], [75, 49], [75, 49]],
		"shield": [[77, 50], [77, 49], [79, 47], [80, 46], [80, 46], [79, 46], [78, 46], [77, 47], [76, 47], [76, 48], [76, 49], [76, 50]],
	},
}
## The fall (2026-12-25), in which the human half turns right over: read off every frame by eye, where the waist and the neck are, the middle of the head and how far
## it has turned (degrees, clockwise), the shoulder, elbow and hand of each arm. "drop": rows the painted frame is let down, for its folded legs to stay on the ground
## (the rest is told as painted). "skirt": how far a chest piece's skirt has turned. "withers": where the horse's back ends, by frame, once
## the waist has sunk beside it: the barding hangs from there.
const FALLS := {
	"male": {
		"drop": [0, 0, 0, 0, 0, 0, 0, 0, 1, 2, 2, 2],
		"waist": [[74, 47], [75, 48], [75, 48], [76, 55], [76, 56], [76, 57], [76, 57], [75, 57], [74, 60], [73, 61], [75, 58], [75, 58]],
		"neck": [[73.5, 35], [71, 34], [77, 38], [78, 44], [80, 46], [79, 48], [84, 50], [84, 51], [85, 55], [85, 57], [86, 57], [86, 57]],
		"head": [[73, 28, 0], [67, 27, -20], [80.5, 33, 0], [81, 38, 0], [84, 40, 10], [82.5, 42, 5], [88, 45, 15], [88.5, 46.5, 20], [91, 53, 45], [91, 56, 60], [92, 57.5, 80], [92, 57.5, 80]],
		"skirt": [0, 0, 0, 0, 0, 0, 5, 5, 15, 20, 30, 30],
		"withers": {6: [76, 54], 7: [75, 54], 8: [74, 53], 9: [73, 53], 10: [75, 52], 11: [75, 52]},
		"near": [[[67, 36], [64.5, 44], [66, 52]], [[67, 36], [59, 41], [54, 33]], [[70, 38], [68, 45], [78, 42]], [[71, 43], [63, 48], [62, 56]], [[73, 45], [72, 55], [74, 64]],
			[[72, 46], [72, 56], [74, 65]], [[76, 45], [69, 46], [73, 55]], [[78, 45], [69, 46], [67, 55]], [[80, 50], [72, 47], [65, 54]], [[80, 52], [71, 49], [65, 55]],
			[[80, 53], [74, 58], [77, 68]], [[80, 53], [74, 58], [77, 68]]],
		"far": [[[79, 36], [81, 43], [82.5, 50]], [[78, 35], [82, 38], [89, 31]], [[82, 40], [84, 47], [89, 53]], [[84, 46], [86, 52], [92, 58]], [[84, 48], [84, 55], [85, 63]],
			[[83, 50], [84, 56], [87, 63]], [[86, 53], [88, 59], [95, 65]], [[87, 55], [91, 60], [99, 63]], [[86, 60], [92, 63], [99, 66]], [[84, 62], [90, 65], [98, 68]],
			[[84, 60], [84, 67], [96, 67]], [[84, 60], [84, 67], [96, 67]]],
	},
	"female": {
		"drop": [0, 0, 0, 0, 0, 0, 0, 5, 6, 6, 6, 6],
		"waist": [[74, 47], [74, 47], [73, 46], [73, 46], [74, 46], [73, 51], [74, 56], [74, 50], [75, 50], [74, 51], [71, 53], [71, 54]],
		"neck": [[73, 36], [71, 37], [69, 35], [68, 36], [69, 35], [72, 39], [76, 42], [75, 38], [78, 39], [80, 43], [82, 54], [81, 55]],
		"head": [[72.5, 28.5, 0], [63.5, 31, -10], [62, 29, -10], [59.5, 31, -10], [62.5, 28.5, -20], [70.5, 32, 0], [76, 36, 0], [76, 31, 0], [82, 35, 10], [85, 41, 15], [89, 54, 60], [88, 58, 70]],
		"skirt": [0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 15, 15],
		"withers": {10: [73, 47], 11: [73, 47]},
		"near": [[[67, 37], [65, 45], [66.5, 52.5]], [[67, 39], [58, 44], [60, 52]], [[65, 38], [57, 41], [46, 40]], [[64, 38], [55, 40], [44, 42]], [[64, 37], [58, 43], [58, 52]],
			[[67, 41], [62, 48], [67, 56]], [[71, 43], [63, 49], [61, 58]], [[69, 40], [64, 46], [64, 53]], [[71, 40], [64, 46], [64, 53]], [[73, 43], [67, 49], [67, 58]],
			[[78, 52], [78, 61], [87, 67]], [[77, 54], [77, 64], [89, 67]]],
		"far": [[[78, 38], [79.5, 44.5], [80.5, 50.5]], [[77, 35], [83, 38], [88, 42]], [[76, 35], [79, 36], [87, 29]], [[75, 34], [81, 35], [89, 37]], [[77, 36], [82, 39], [87, 41]],
			[[77, 46], [80, 49], [85, 52]], [[80, 50], [83, 54], [88, 58]], [[79, 46], [81, 49], [84, 53]], [[80, 48], [81, 51], [84, 56]], [[84, 47], [85, 55], [92, 63]],
			[[84, 59], [88, 62], [97, 64]], [[84, 60], [93, 62], [101, 64]]],
	},
}
## Their blows and shots (2026-12-25, art_source/gemini/centaur_blows_prompts.md), each imported once it is painted, cut and told here: the frame it lands on.
const BLOW_CLIPS := {"thrust": 7, "shoot": 8, "cut": 7, "heavy": 7, "throw": 7, "crossbow": 6, "hooves": 7}
const BLOW_TIME := 0.05
## "male thrust": told as POSES are, off the painted frames ("waist", "near", "far", and "elbow" where the near one is not found by itself), and besides them "aim": how
## far the weapon has turned in the fist on each frame, in degrees, clockwise; 0 as it is held at rest (level, its point at the enemy; a bow upright). Paperdoll turns it.
## "head": by frame (from 0), how far the head has gone, where an arm before it misleads _find(); "unseen": the frames it is wholly behind the arms on, hair and helmet with it.
## "slide": how far a long shaft has run forward through the near fist (the thrust: the far hand carries it out); "gone": the frame a thrown thing leaves the hand on.
const BLOWS := {
	"male thrust": {
		"waist": [[0, 0], [-1, 0], [-1, 2], [-2, 3], [-1, 2], [-1, 2], [-3, 3], [-2, 2], [0, 0], [-1, 0], [0, 0], [-1, 0]],
		"near": [[65, 52], [67, 50], [65, 50], [61, 50], [61, 48], [66, 48], [65, 48], [65, 48], [65, 50], [66, 50], [65, 53], [64, 53]],
		"elbow": [[64, 44], [60, 42], [58, 42], [56, 41], [57, 40], [60, 40], [59, 40], [61, 39], [59, 42], [60, 41], [63, 44], [62, 44]],
		"far": [[82, 50], [85, 47], [84, 47], [85, 50], [88, 50], [92, 50], [95, 50], [97, 49], [86, 45], [85, 46], [82, 51], [81, 50]],
		"aim": [0, -9, -9, -1, 4, 4, 5, 3, -12, -10, 0, 0],
		"slide": [0, 0, 0, 0, 2, 2, 6, 8, 3, 0, 0, 0],
	},
	"male shoot": {
		"waist": [[0, 0], [0, 1], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 1], [0, 1], [0, 0]],
		"near": [[66, 52], [69, 50], [81, 38], [78, 35], [70, 32], [71, 32], [71, 32], [63, 28], [65, 29], [69, 51], [68, 53], [66, 53]],
		"elbow": [[64, 44], [62, 42], [69, 43], [68, 42], [58, 36], [58, 35], [58, 35], [59, 40], [58, 40], [62, 44], [64, 44], [64, 44]],
		"far": [[83, 50], [89, 40], [89, 39], [88, 35], [95, 36], [96, 35], [96, 35], [95, 33], [97, 35], [87, 49], [87, 50], [83, 50]],
		"aim": [0, 0, 0, 0, 0, 0, 0, 0, 0, 10, 5, 0],
	},
	"male cut": {
		"head": {3: [-1, 0], 4: [-1, 1], 5: [3, 3]},
		"waist": [[0, 0], [0, 0], [0, 0], [0, 0], [0, 1], [-2, 1], [-2, 2], [-2, 3], [-2, 3], [-1, 2], [0, 0], [0, 0]],
		"near": [[65, 53], [68, 38], [63, 28], [62, 25], [62, 22], [69, 25], [88, 54], [83, 56], [83, 57], [66, 46], [64, 51], [65, 53]],
		"elbow": [[64, 44], [58, 42], [58, 39], [56, 36], [57, 33], [60, 33], [77, 46], [74, 47], [73, 46], [60, 40], [61, 43], [62, 44]],
		"far": [[83, 50], [87, 37], [87, 38], [87, 40], [87, 40], [86, 43], [85, 47], [84, 47], [85, 46], [85, 45], [84, 49], [81, 50]],
		"aim": [0, -50, -100, -115, -125, -80, 25, 45, 40, 10, 0, 0],
	},
	"male heavy": {
		"head": {4: [-2, 2], 5: [1, 4]}, "unseen": [5],
		"waist": [[0, 0], [0, 0], [0, 0], [0, 0], [0, 1], [-2, 3], [-5, 4], [-3, 5], [-2, 4], [-2, 3], [0, 1], [0, 0]],
		"near": [[66, 53], [78, 51], [81, 38], [82, 32], [71, 21], [79, 24], [85, 57], [80, 59], [83, 57], [64, 45], [79, 52], [66, 53]],
		"elbow": [[64, 44], [68, 45], [69, 45], [68, 41], [60, 30], [75, 33], [75, 51], [72, 51], [73, 49], [60, 40], [68, 45], [64, 44]],
		"far": [[83, 50], [85, 47], [87, 37], [88, 32], [72, 21], [82, 26], [88, 57], [83, 59], [85, 57], [68, 49], [86, 49], [83, 50]],
		"aim": [0, -30, -55, -80, -140, -70, 25, 35, 30, 10, -15, 0],
	},
	"male throw": {
		"head": {5: [-3, 0]},
		"waist": [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [1, 0], [0, 0], [0, 0], [0, 0]],
		"near": [[65, 53], [57, 33], [56, 30], [53, 28], [42, 29], [54, 26], [94, 33], [87, 53], [85, 56], [64, 53], [66, 51], [65, 53]],
		"elbow": [[64, 44], [61, 42], [60, 41], [57, 38], [51, 36], [56, 36], [82, 33], [78, 44], [77, 46], [61, 43], [61, 43], [62, 44]],
		"far": [[82, 50], [86, 49], [96, 34], [93, 41], [93, 41], [89, 45], [82, 47], [81, 51], [83, 49], [83, 50], [82, 51], [81, 50]],
		"aim": [0, -10, -10, -15, -10, -20, 0, 0, 0, 0, 0, 0],
		"gone": 7,
	},
	"male crossbow": {
		"waist": [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0], [1, 1], [0, 0], [0, 0], [0, 1], [0, 1], [0, 1], [0, 0]],
		"near": [[66, 52], [76, 51], [73, 40], [74, 35], [74, 35], [70, 40], [75, 40], [75, 47], [73, 48], [69, 45], [69, 47], [66, 53]],
		"elbow": [[64, 44], [66, 44], [59, 40], [60, 35], [60, 35], [59, 38], [62, 39], [64, 42], [63, 43], [62, 35], [60, 41], [64, 44]],
		"far": [[83, 50], [89, 50], [91, 43], [91, 38], [91, 38], [89, 41], [92, 43], [85, 55], [84, 56], [82, 58], [87, 49], [83, 50]],
		"aim": [0, -5, 10, 10, 10, -4, 9, 35, 38, 45, 7, 0],
	},
	"male hooves": {
		"waist": [[0, 0], [-1, 1], [-1, 3], [0, -3], [-1, -5], [0, 0], [0, 0], [0, 2], [-1, 2], [2, 1], [0, 0], [0, 0]],
		"near": [[65, 53], [65, 51], [65, 55], [57, 41], [50, 35], [65, 45], [62, 48], [61, 49], [62, 53], [65, 53], [64, 53], [65, 53]],
		"elbow": [[64, 44], [62, 43], [62, 46], [62, 35], [56, 38], [59, 40], [61, 41], [62, 42], [61, 43], [64, 44], [63, 44], [62, 44]],
		"far": [[82, 50], [83, 49], [84, 52], [87, 40], [87, 32], [86, 44], [82, 46], [85, 48], [84, 50], [85, 50], [84, 48], [81, 50]],
		"aim": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
	},
}
## The arms at rest, on the centaur's canvas: shoulder, elbow, hand.
const ARMS := {
	"male": {"near": [Vector2(67, 36), Vector2(64.5, 44), Vector2(66, 52)], "far": [Vector2(79, 36), Vector2(81, 43), Vector2(82.5, 50)]},
	"female": {"near": [Vector2(67, 37), Vector2(65, 45), Vector2(66.5, 52.5)], "far": [Vector2(78, 38), Vector2(79.5, 44.5), Vector2(80.5, 50.5)]},
}
## The row of the neck, on the human's canvas.
const NECK := 28
## The head, neck and all, on the human's canvas.
const HEAD := Rect2i(33, 14, 13, 13)


## With `-- --only=top-chainmail,top-gambeson`: just these layers are fitted and written again, in seconds.
var _only: PackedStringArray = []
## With `-- --sex=male --moves=death`: just that one's moves are written again, and nothing but their strips and their lines in anims.json: the two can run side by side.
var _sex := ""
var _moves: PackedStringArray = []


func _init() -> void:
	var path := ProjectSettings.globalize_path(OUT + "manifest.json")
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			_only = arg.trim_prefix("--only=").split(",")
		elif arg.begins_with("--sex="):
			_sex = arg.trim_prefix("--sex=")
		elif arg.begins_with("--moves="):
			_moves = arg.trim_prefix("--moves=").split(",")
	for sex in HUMAN:
		if _sex != "" and sex != _sex:
			continue
		var info := _import(str(sex), manifest["sets"]["human_" + sex])
		if info.is_empty():
			quit(1)
			return
		manifest["sets"]["centaur_" + sex] = info
	if not _moves.is_empty():
		quit(0)
		return
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(_whole(manifest), "\t", false) + "\n")
	quit(0)


## JSON gives every number back as a float: whole ones are written whole again, as the rest of the file is.
func _whole(v: Variant) -> Variant:
	if v is Dictionary:
		var d := {}
		for k in v:
			d[k] = _whole(v[k])
		return d
	if v is Array:
		return v.map(_whole)
	return int(v) if v is float and v == floorf(v) else v


func _import(sex: String, human: Dictionary) -> Dictionary:
	var set_id := "centaur_" + sex
	var dir := ProjectSettings.globalize_path(OUT + set_id)
	var from := ProjectSettings.globalize_path(OUT + "human_" + sex)
	DirAccess.make_dir_recursive_absolute(dir)
	var fit_info: Dictionary = HUMAN[sex]
	var at: Vector2i = fit_info["at"]
	var moves := {}
	for move in MOVES:
		var strip := _load(ProjectSettings.globalize_path("%s%s_%s.png" % [FRAMES, sex, MOVES[move][0]]))
		if strip == null:
			push_error("%s: no %s" % [set_id, move])
			return {}
		var list: Array = []
		for i in strip.get_width() / CANVAS.x:
			var img := strip.get_region(Rect2i(i * CANVAS.x, 0, CANVAS.x, CANVAS.y))
			if move == "death" and int(FALLS[sex]["drop"][i]) > 0:
				var low := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
				low.blit_rect(img, Rect2i(Vector2i.ZERO, CANVAS), Vector2i(0, int(FALLS[sex]["drop"][i])))
				img = low
			list.append(img)
		moves[move] = list
	for clip in BLOW_CLIPS:
		var strip := _load(ProjectSettings.globalize_path("%s%s_%s.png" % [FRAMES, sex, clip]))
		if strip == null:
			continue
		if not BLOWS.has("%s %s" % [sex, clip]):
			print("%s %s: painted, but its poses are not told in BLOWS yet: left out" % [set_id, clip])
			continue
		moves[clip] = range(strip.get_width() / CANVAS.x).map(func(i): return strip.get_region(Rect2i(i * CANVAS.x, 0, CANVAS.x, CANVAS.y)))
	var rest: Image = moves["idle"][0]
	rest.save_png(dir.path_join("bare.png"))
	_rest = rest
	# The human's layers from the waist up, on the centaur's canvas.
	var layers := {}
	var lent: Array = []
	var skirts := {}  # layer -> the skirt of a piece painted for them, whole
	for file in DirAccess.get_files_at(from):
		var layer := file.get_basename()
		var kind := layer.get_slice("-", 0)
		if not file.ends_with(".png") or not ["head", "hair", "top"].has(kind) or layer.contains("-orc-"):  # (no orc's armor fits them)
			continue
		var piece := _load(from.path_join(file))
		var own: Image = _load(ProjectSettings.globalize_path("%s%s_%s.png" % [PAINTED, sex, layer.trim_prefix("top-").replace("-", "_")])) if kind == "top" else null
		if kind == "top" and own == null:
			_cut_at_waist(piece, fit_info)
			lent.append(layer)
		var img := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
		if own == null:
			img.blit_rect(piece, Rect2i(Vector2i.ZERO, piece.get_size()), at)
		else:
			img = own
			skirts[layer] = _skirt_of(own, sex)
		if not _only.is_empty() and not _only.has(layer):
			continue
		img.save_png(dir.path_join(layer + ".png"))
		layers[layer] = img
	var horse = LayBarding.new(rest)
	var bardings := {}
	for id in GameData.ARMORS:
		var painted: Image = _load(ProjectSettings.globalize_path("%s%s_%s.png" % [BARDINGS, sex, id])) if GameData.item_slot(id) == "barding" else null
		var layer := "barding-" + str(id).replace("_", "-")
		if painted == null or (not _only.is_empty() and not _only.has(layer)):
			continue
		bardings[layer] = horse.whole(painted)
		horse.lay(bardings[layer], rest, Vector2i.ZERO, horse.rumps([rest], false)[0]).save_png(dir.path_join(layer + ".png"))
	var hands: Array = Paperdoll._hands("human_" + sex, human).map(func(p): return p + at)
	var fit = AnimFit.new(rest)
	var head := Rect2i(HEAD.position + at, HEAD.size)
	var anims := {}
	var list_path := dir.path_join("anim/anims.json")
	if not _moves.is_empty() and FileAccess.file_exists(list_path):
		anims = _whole(JSON.parse_string(FileAccess.get_file_as_string(list_path)))
	for move in moves:
		if not _moves.is_empty() and not _moves.has(move):
			continue
		var frames: Array = moves[move]
		if move == "death":
			anims[move] = _fall(sex, frames, layers, skirts, bardings, horse, dir.path_join("anim/death"))
			print("%s death: %d frames, %d layers" % [set_id, frames.size(), layers.size() + bardings.size()])
			continue
		var out := dir.path_join("anim").path_join(move)
		DirAccess.make_dir_recursive_absolute(out)
		var fields: Array = []
		var heads: Array = []
		var frame_hands: Array = []
		var pose: Dictionary = POSES.get("%s %s" % [sex, move], BLOWS.get("%s %s" % [sex, move], {}))
		for f in frames:
			var fld: Array = fit.field(f)
			fields.append(fld)
			var told: Array = (pose.get("head", {}) as Dictionary).get(heads.size(), [])
			heads.append(_find(rest, head, f) if told.is_empty() else Vector2i(told[0], told[1]))
			if pose.is_empty():
				var near: Vector2i = fit.moved_point(f, fld, hands[0])
				var far: Vector2i = fit.moved_point(f, fld, hands[1])
				frame_hands.append([[near.x, near.y], [far.x, far.y]])
			else:
				var i := frame_hands.size()
				frame_hands.append([pose["near"][i], (pose.get("shield", pose["far"]) as Array)[i]])
		_strip(frames).save_png(out.path_join("bare.png"))
		var rumps: Array = horse.rumps(frames, move == "idle" or move == "walk") if not bardings.is_empty() else []
		for layer in bardings:
			var laid: Array = []
			for i in frames.size():
				laid.append(horse.lay(bardings[layer], frames[i], Vector2i(pose["waist"][i][0], pose["waist"][i][1]) if not pose.is_empty() else _waist_move(fields[i], sex), rumps[i]))
			_strip(laid).save_png(out.path_join(layer + ".png"))
		for layer in layers:
			var moved: Array = []
			for i in frames.size():
				if skirts.has(layer):
					var waist := Vector2i(pose["waist"][i][0], pose["waist"][i][1]) if not pose.is_empty() else _waist_move(fields[i], sex)
					var near := Vector2(frame_hands[i][0][0], frame_hands[i][0][1])
					var img := _skirt(skirts[layer], frames[i], sex, heads[i], waist, near, Vector2(pose["elbow"][i][0], pose["elbow"][i][1]) if pose.has("elbow") else Vector2.INF)
					var above: Image = _above_waist(layers[layer], sex)
					above = fit.warp(above, fields[i]) if pose.is_empty() else _dress(above, frames[i], sex, heads[i], pose, i, true)
					img.blend_rect(above, Rect2i(Vector2i.ZERO, CANVAS), Vector2i.ZERO)
					_close_waist(img, sex, waist)
					_cover_shirt(img, frames[i], int(fit_info["waist"]) + at.y + waist.y)
					moved.append(img)
				elif str(layer).begins_with("top") and not pose.is_empty():
					moved.append(_dress(layers[layer], frames[i], sex, heads[i], pose, i))
				elif str(layer).begins_with("top"):
					moved.append(fit.warp(layers[layer], fields[i]))
				else:
					var img := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
					if not i in pose.get("unseen", []):
						img.blend_rect(layers[layer], Rect2i(Vector2i.ZERO, CANVAS), heads[i])
					moved.append(img)
			_strip(moved).save_png(out.path_join(layer + ".png"))
		anims[move] = {"frames": frames.size(), "time": MOVES[move][1] if MOVES.has(move) else BLOW_TIME, "hands": frame_hands}
		if BLOW_CLIPS.has(move):
			anims[move].merge({"blow": true, "strike": BLOW_CLIPS[move], "aim": pose["aim"]})
			for told in ["slide", "gone"]:
				if pose.has(told):
					anims[move][told] = pose[told]
		print("%s %s: %d frames, %d layers, the head moves %s" % [set_id, move, frames.size(), layers.size() + bardings.size(), heads])
	var file := FileAccess.open(list_path, FileAccess.WRITE)
	file.store_string(JSON.stringify(anims, "\t", false) + "\n")
	return {"canvas": [CANVAS.x, CANVAS.y], "center_x": CENTRE, "top": rest.get_used_rect().position.y, "feet": FEET, "bust_x": 66,
		"hands": [[hands[0].x, hands[0].y], [hands[1].x, hands[1].y]], "hair": human["hair"], "items": {}, "lent": lent}


## The fall: every layer on every frame of it, as FALLS tells them. What they held is dropped, as with everybody who falls ("drops").
func _fall(sex: String, frames: Array, layers: Dictionary, skirts: Dictionary, bardings: Dictionary, horse, out: String) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(out)
	var at: Vector2i = HUMAN[sex]["at"]
	var rest_waist := Vector2(FALLS[sex]["waist"][0][0], int(HUMAN[sex]["waist"]) + at.y)
	var poses: Array = range(frames.size()).map(func(i): return _pose(sex, i))
	_strip(frames).save_png(out.path_join("bare.png"))
	var rumps: Array = horse.rumps(frames, false)
	for layer in bardings:
		_strip(range(frames.size()).map(func(i): return horse.lay(bardings[layer], frames[i], Vector2i((poses[i]["withers"] - rest_waist).round()), rumps[i]))).save_png(out.path_join(layer + ".png"))
	for layer in layers:
		var laid: Array = []
		for i in frames.size():
			var pose: Dictionary = poses[i]
			if not str(layer).begins_with("top"):
				laid.append(_turned(layers[layer], poses[0]["head"], pose["head"], pose["turn"]))
				continue
			var img := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
			if skirts.has(layer):
				img = _skirt(_turned(skirts[layer], rest_waist, rest_waist, pose["skirt"]), frames[i], sex, Vector2i.ZERO, Vector2i((pose["waist"] - rest_waist).round()), pose["near"][2], pose["near"][1], pose["near"][0])
			_dress_fallen(img, _above_waist(layers[layer], sex) if skirts.has(layer) else layers[layer], frames[i], sex, pose, rest_waist)
			laid.append(img)
		_strip(laid).save_png(out.path_join(layer + ".png"))
	return {"frames": frames.size(), "time": MOVES["death"][1], "drops": true,
		"hands": poses.map(func(p): return [[roundi(p["near"][2].x), roundi(p["near"][2].y)], [roundi(p["far"][2].x), roundi(p["far"][2].y)]])}


## A frame of FALLS in points, let down with the frame.
func _pose(sex: String, i: int) -> Dictionary:
	var told: Dictionary = FALLS[sex]
	var down := Vector2(0, told["drop"][i])
	var point := func(p): return Vector2(p[0], p[1]) + down
	return {"withers": point.call(told["withers"].get(i, told["waist"][i])), "waist": point.call(told["waist"][i]), "neck": point.call(told["neck"][i]), "head": point.call(told["head"][i]), "turn": float(told["head"][i][2]),
		"skirt": float(told["skirt"][i]), "near": told["near"][i].map(point), "far": told["far"][i].map(point)}


## A layer moved so that "from" lands on "to", and turned about it by "degrees": nine points of each pixel vote for its colour. A small turn is none: its pixels stay whole.
func _turned(layer: Image, from: Vector2, to: Vector2, degrees: float) -> Image:
	var img := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	if absf(degrees) <= 10.0:
		img.blend_rect(layer, Rect2i(Vector2i.ZERO, CANVAS), Vector2i((to - from).round()))
		return img
	for y in CANVAS.y:
		for x in CANVAS.x:
			var votes := {}
			for k in 9:
				var p := Vector2(x + (k % 3 - 1) / 3.0, y + (k / 3 - 1) / 3.0) - to
				var q := Vector2i((p.rotated(-deg_to_rad(degrees)) + from).round())
				var c := layer.get_pixelv(q) if Rect2i(Vector2i.ZERO, CANVAS).has_point(q) else Color(0, 0, 0, 0)
				c = c if c.a > 0.5 else Color(0, 0, 0, 0)
				votes[c] = int(votes.get(c, 0)) + 1
			var best := Color(0, 0, 0, 0)
			for c in votes:
				if votes[c] > int(votes.get(best, 0)):
					best = c
			img.set_pixel(x, y, best)
	return img


## A chest piece (to the waist, sleeves and all) on a body that has turned: its trunk lies along the line from the waist to the neck, what is left bare of the body there
## takes the nearest of its colours, and each sleeve goes along its arm.
func _dress_fallen(img: Image, piece: Image, frame: Image, sex: String, pose: Dictionary, rest_waist: Vector2) -> void:
	var info: Dictionary = HUMAN[sex]
	var at: Vector2i = info["at"]
	var tall: float = rest_waist.y - (NECK + at.y)
	var waist: Vector2 = pose["waist"]
	var spine: Vector2 = pose["neck"] - waist
	var up := spine.normalized()
	var across := Vector2(-up.y, up.x)
	var left := int(info["torso"][0]) + at.x - 1
	var right := int(info["torso"][1]) + at.x + 1
	var bare: Array = []
	for y in CANVAS.y:
		for x in CANVAS.x:
			var p := Vector2(x, y)
			var along := (p - waist).dot(up) / spine.length()
			var side := (p - waist).dot(across)
			if along < -0.6 or along > 1.3 or absf(side) > 9.0 or p.distance_to(pose["head"]) < 5.6 or not _near_body(frame, x, y):
				continue
			var q := Vector2i(roundi(rest_waist.x + side), roundi(rest_waist.y - along * tall))
			var c := piece.get_pixelv(q) if along >= 0.0 and q.x >= left and q.x <= right else Color(0, 0, 0, 0)
			if c.a > 0.5:
				img.set_pixel(x, y, c)
			elif along < 1.0 and frame.get_pixel(x, y).a > 0.5 and img.get_pixel(x, y).a < 0.5:
				bare.append(Vector2i(x, y))
	var from := img.duplicate() as Image
	for p in bare:
		var here := frame.get_pixelv(p)
		var shirt := here.r > 0.25 and maxf(here.r, maxf(here.g, here.b)) - minf(here.r, minf(here.g, here.b)) < 0.05
		if not (shirt or _is_skin(frame, p)) or _down(Vector2(p), pose["near"], 3.2) >= 0.0 or _down(Vector2(p), pose["far"], 3.2) >= 0.0:
			continue
		var c := _nearest(from, p)
		if c.a > 0.5:
			img.set_pixelv(p, c)
	var face := Rect2i(Vector2i((pose["head"] - Vector2(5, 5)).round()), Vector2i(11, 11))
	for side in ["far", "near"]:
		_sleeve(img, piece, frame, ARMS[sex][side], pose[side], side == "near", at, face, true)


## The nearest colour of a piece within five pixels, its dark lines left out.
func _nearest(img: Image, p: Vector2i) -> Color:
	var least := INF
	var best := Color(0, 0, 0, 0)
	for y in range(maxi(0, p.y - 5), mini(CANVAS.y, p.y + 6)):
		for x in range(maxi(0, p.x - 5), mini(CANVAS.x, p.x + 6)):
			var c := img.get_pixel(x, y)
			var gap := Vector2(p).distance_squared_to(Vector2(x, y))
			if c.a > 0.5 and c.get_luminance() > 0.24 and gap < least:
				least = gap
				best = c
	return best


## A chest piece without what hangs below the waist: between the arms it ends in a short ragged hem.
func _cut_at_waist(piece: Image, info: Dictionary) -> void:
	var waist: int = info["waist"]
	for y in range(waist, piece.get_height()):
		for x in piece.get_width():
			if x < int(info["torso"][0]) or x > int(info["torso"][1]):
				continue
			var hem := waist + HEM - (absi(hash(Vector2i(x / 2, 7))) % 3)
			if y >= hem:
				piece.set_pixel(x, y, Color(0, 0, 0, 0))


## The arm and hand of the body at rest, their outline too, below the waist: what a painted skirt lies behind.
func _on_arm(p: Vector2i, sex: String) -> bool:
	var info: Dictionary = HUMAN[sex]
	var at: Vector2i = info["at"]
	if p.x >= int(info["torso"][0]) + at.x and p.x <= int(info["torso"][1]) + at.x:
		return false
	for by in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if _is_skin(_rest, p + by):
			return true
	return false


## The skirt of a piece painted on the centaur at rest: what hangs from the waist down but for the sleeves, and whole: where the near
## hand hung before it (a hole, off the green) it takes the stuff beside it, for the frames in which the arm is elsewhere.
func _skirt_of(piece: Image, sex: String) -> Image:
	var info: Dictionary = HUMAN[sex]
	var at: Vector2i = info["at"]
	var skirt := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	for y in range(int(info["waist"]) + at.y, CANVAS.y):
		var first := -1
		for x in CANVAS.x:
			if piece.get_pixel(x, y).a > 0.5 and not _on_arm(Vector2i(x, y), sex):
				skirt.set_pixel(x, y, piece.get_pixel(x, y))
				first = x if first < 0 else first
		if first < 0:
			continue
		var gap: Array = range(first, int(info["torso"][0]) + at.x + 6).filter(func(x): return skirt.get_pixel(x, y).a < 0.5 and _on_arm(Vector2i(x, y), sex))
		if gap.is_empty():
			continue
		var stuff: Array = []  # the row's own cloth past the hand, without its dark lines
		for x in range(int(gap[-1]) + 1, int(gap[-1]) + 9):
			var c := skirt.get_pixel(x, y)
			if c.a > 0.5 and c.get_luminance() > 0.24:
				stuff.append(c)
		for x in gap:
			if not stuff.is_empty():
				skirt.set_pixel(x, y, stuff[(int(gap[-1]) - int(x)) % stuff.size()])
	_edge(skirt, int(info["waist"]) + at.y)
	return skirt


## The skirt's near edge, which the arm hid: from the waist it slants out to the flap's farthest point in one line, dark as the rest of its
## outline.
func _edge(skirt: Image, waist: int) -> void:
	var firsts := {}
	for y in range(waist, CANVAS.y):
		for x in CANVAS.x:
			if skirt.get_pixel(x, y).a > 0.5:
				firsts[y] = x
				break
	if firsts.is_empty():
		return
	var out: int = firsts.keys()[0]
	for y in firsts:
		if firsts[y] < firsts[out]:
			out = y
	var dark := Color.WHITE
	for y in CANVAS.y:
		for x in CANVAS.x:
			var c := skirt.get_pixel(x, y)
			if c.a > 0.5 and c.get_luminance() < dark.get_luminance():
				dark = c
	for y in range(waist, out):
		if not firsts.has(y):
			continue
		var edge := mini(firsts[y], roundi(lerpf(firsts[waist], firsts[out], (y - waist) / float(maxi(1, out - waist)))))
		var stuff: Array = range(firsts[y], firsts[y] + 8).map(func(x): return skirt.get_pixel(x, y)).filter(func(c): return c.a > 0.5 and c.get_luminance() > 0.24)
		for x in range(edge, int(firsts[y]) + 1):
			if x == edge:
				skirt.set_pixel(x, y, dark)
			elif not stuff.is_empty():
				skirt.set_pixel(x, y, stuff[(int(firsts[y]) - x) % stuff.size()])


## The piece without its skirt: to the waist, and the sleeves as far as they go.
func _above_waist(piece: Image, sex: String) -> Image:
	var info: Dictionary = HUMAN[sex]
	var at: Vector2i = info["at"]
	var above := piece.duplicate() as Image
	for y in range(int(info["waist"]) + at.y, CANVAS.y):
		for x in CANVAS.x:
			if not _on_arm(Vector2i(x, y), sex):
				above.set_pixel(x, y, Color(0, 0, 0, 0))
	return above


## A line of skin left between the piece's body and its skirt, moved a pixel apart, takes the colour over it.
func _close_waist(img: Image, sex: String, by: Vector2i) -> void:
	var info: Dictionary = HUMAN[sex]
	var at: Vector2i = info["at"] + by
	for x in range(int(info["torso"][0]) + at.x, int(info["torso"][1]) + at.x + 1):
		for y in range(int(info["waist"]) + at.y - 4, int(info["waist"]) + at.y + 3):
			if img.get_pixel(x, y).a < 0.5 and img.get_pixel(x, y - 1).a > 0.5 and (img.get_pixel(x, y + 1).a > 0.5 or img.get_pixel(x, y + 2).a > 0.5):
				img.set_pixel(x, y, img.get_pixel(x, y - 1))


## The woman's grey undershirt, where a frame has turned her chest out from under a painted piece: it takes the piece's nearest colour.
func _cover_shirt(img: Image, frame: Image, waist: int) -> void:
	var bare: Array = []
	for y in range(0, waist + 3):
		for x in range(CENTRE, CANVAS.x):
			var c := frame.get_pixel(x, y)
			if img.get_pixel(x, y).a < 0.5 and c.a > 0.5 and c.r > 0.25 and maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b)) < 0.05:
				bare.append(Vector2i(x, y))
	var from := img.duplicate() as Image
	for p in bare:
		var best := _nearest(from, p)
		if best.a > 0.5:
			img.set_pixelv(p, best)


## How far the waist has gone on a frame with no pose of its own: the middle of what the field says round it.
func _waist_move(fld: Array, sex: String) -> Vector2i:
	var info: Dictionary = HUMAN[sex]
	var at: Vector2i = info["at"]
	var xs: Array = []
	var ys: Array = []
	for y in range(int(info["waist"]) + at.y - 4, int(info["waist"]) + at.y + 9):
		for x in range(int(info["torso"][0]) + at.x, int(info["torso"][1]) + at.x + 1):
			var d: Vector2i = fld[y / AnimFit.BLOCK][x / AnimFit.BLOCK]
			xs.append(-d.x)
			ys.append(-d.y)
	xs.sort()
	ys.sort()
	return Vector2i(xs[xs.size() / 2], ys[ys.size() / 2])


## A painted skirt on a frame: moved with the waist, whole, no farther out than a pixel from the body, and behind the near arm, whose
## skin and outline stay as the frame has them.
func _skirt(skirt: Image, frame: Image, sex: String, head: Vector2i, waist: Vector2i, hand: Vector2, elbow: Vector2, fallen := Vector2.INF) -> Image:
	var rest: Array = ARMS[sex]["near"]
	var shoulder: Vector2 = rest[0] + Vector2(head) if fallen == Vector2.INF else fallen
	var arm := [shoulder, elbow if elbow != Vector2.INF else _elbow(frame, shoulder, hand), hand]
	var img := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	for y in CANVAS.y:
		for x in CANVAS.x:
			var from := Vector2i(x, y) - waist
			if not Rect2i(Vector2i.ZERO, CANVAS).has_point(from) or skirt.get_pixelv(from).a < 0.5 or not _near_body(frame, x, y):
				continue
			var covered := false
			for by in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var p: Vector2i = Vector2i(x, y) + by
				if _is_skin(frame, p) and _down(Vector2(p), arm, 4.2) >= 0.0 and (by == Vector2i.ZERO or frame.get_pixel(x, y).get_luminance() < 0.12):
					covered = true
			if not covered:
				img.set_pixel(x, y, skirt.get_pixelv(from))
	return img


## A chest piece on a frame whose arms leave the body (POSES). Its body first: each row between the neck and the waist moves as
## far as its share of the way between them; then the far sleeve and the near one, each along its arm.
func _dress(piece: Image, frame: Image, sex: String, head: Vector2i, pose: Dictionary, i: int, painted := false) -> Image:
	var info: Dictionary = HUMAN[sex]
	var at: Vector2i = info["at"]
	var neck := NECK + at.y
	var waist := int(info["waist"]) + at.y
	var low := Vector2(pose["waist"][i][0], pose["waist"][i][1])
	var img := Image.create(CANVAS.x, CANVAS.y, false, Image.FORMAT_RGBA8)
	var left := int(info["torso"][0]) + at.x - 1
	var right := int(info["torso"][1]) + at.x + 1
	var from := neck - 3
	var to := waist + (0 if painted else HEM)
	for y in range(from + head.y - 1, to + int(low.y) + 1):
		# The row of the rest pose that lands here.
		var share := clampf((y - (neck + head.y)) / maxf(1.0, (waist + low.y) - (neck + head.y)), -0.3, 1.3)
		var src := roundi(lerpf(neck, waist, share))
		var by := roundi(lerpf(head.x, low.x, clampf(share, 0.0, 1.0)))
		if src < from or src >= to:
			continue
		for x in range(left, right + 1):
			var p := piece.get_pixel(x, src)
			var on := x + by
			if p.a > 0.5 and on >= 0 and on < CANVAS.x and y >= 0 and y < CANVAS.y:
				if _near_body(frame, on, y):
					img.set_pixel(on, y, p)
	for side in ["far", "near"]:
		var rest: Array = ARMS[sex][side]
		var hand := Vector2(pose[side][i][0], pose[side][i][1])
		var share: float = clampf((rest[0].y - neck) / float(waist - neck), 0.0, 1.0)
		var shoulder: Vector2 = rest[0] + Vector2(head).lerp(low, share)
		var elbow := _elbow(frame, shoulder, hand)
		if side == "near" and pose.has("elbow"):
			elbow = Vector2(pose["elbow"][i][0], pose["elbow"][i][1])
		elif side == "far" and pose.has("elbow"):  # (the far one too: it bends as at rest, between where the shoulder and the hand have gone)
			elbow = rest[1] + (shoulder - rest[0] + hand - rest[2]) / 2.0
		_sleeve(img, piece, frame, rest, [shoulder, elbow, hand], side == "near", at, Rect2i(HEAD.position + at + head, HEAD.size), painted)
	return img


## The elbow between a shoulder and a hand: the point from which both halves of the arm lie on skin and are about as long.
var _elbows := {}
var _rest: Image  # the body at rest


func _elbow(frame: Image, shoulder: Vector2, hand: Vector2) -> Vector2:
	var key := [frame.get_instance_id(), hand]
	if _elbows.has(key):
		return _elbows[key]
	var mid := (shoulder + hand) / 2.0
	var best := mid
	var most := -INF
	for dy in range(-12, 13):
		for dx in range(-12, 13):
			var e := mid + Vector2(dx, dy)
			var score := -absf(shoulder.distance_to(e) - 8.5) * 0.35 - absf(e.distance_to(hand) - 8.0) * 0.35
			for k in 9:
				for q in [shoulder.lerp(e, k / 8.0), e.lerp(hand, k / 8.0)]:
					score += 1.0 if _is_skin(frame, Vector2i(q.round())) else -1.0
			if score > most:
				most = score
				best = e
	_elbows[key] = best
	return best


func _is_skin(frame: Image, p: Vector2i) -> bool:
	if not Rect2i(Vector2i.ZERO, frame.get_size()).has_point(p):
		return false
	var c := frame.get_pixelv(p)
	return c.a > 0.5 and c.r > 0.5 and c.r - c.b > 0.17 and c.g < c.r * 0.75


func _near_body(frame: Image, x: int, y: int) -> bool:
	for by in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var p: Vector2i = Vector2i(x, y) + by
		if Rect2i(Vector2i.ZERO, frame.get_size()).has_point(p) and frame.get_pixelv(p).a > 0.5:
			return true
	return false


## Dresses this frame's arm as the arm at rest is dressed: every pixel of bare skin near it takes the colour the piece has as far
## down the arm on skin as light as that (_worn); where the piece leaves the arm bare, so does this. The outline is the frame's own.
func _sleeve(img: Image, piece: Image, frame: Image, rest: Array, now: Array, near: bool, at: Vector2i, face: Rect2i, snug := false) -> void:
	var worn := _worn(piece, rest, near, at)
	var reach := Rect2(now[0], Vector2.ZERO).expand(now[1]).expand(now[2]).grow(5.0)
	for y in range(maxi(0, int(reach.position.y)), mini(CANVAS.y, int(reach.end.y) + 1)):
		for x in range(maxi(0, int(reach.position.x)), mini(CANVAS.x, int(reach.end.x) + 1)):
			if face.has_point(Vector2i(x, y)) or not _is_skin(frame, Vector2i(x, y)):
				continue
			# (Over a painted piece's body, already drawn, only the arm itself: his bare chest is skin too, and lost its pattern to the sleeve.)
			var down := _down(Vector2(x, y), now, 2.7 if snug and img.get_pixel(x, y).a > 0.5 else 5.2)
			if down < 0.0:
				continue
			var c: Color = worn[mini(int(down * BINS), BINS - 1)][_shade(frame.get_pixel(x, y))]
			if c.a > 0.5:
				img.set_pixel(x, y, c)


const BINS := 14


## How far down an arm (shoulder, elbow, hand) a point is, 0 to 1; -1 if it is farther from it than "within".
func _down(p: Vector2, arm: Array, within: float) -> float:
	var least := within
	var down := -1.0
	for k in 2:
		var a: Vector2 = arm[k]
		var d: Vector2 = arm[k + 1] - a
		var t := clampf((p - a).dot(d) / maxf(0.01, d.length_squared()), 0.0, 1.0)
		var gap := p.distance_to(a + d * t)
		if gap < least:
			least = gap
			down = (k + t) / 2.0
	return down


## Skin's three tones: lit, shaded, deep.
func _shade(c: Color) -> int:
	return 0 if c.r > 0.86 else 1 if c.r > 0.66 else 2


var _worn_cache := {}


## What a piece looks like down one arm at rest: by the stretch of the arm and the tone of the skin under it, its commonest colour
## there; clear where it leaves the arm bare. A stretch with no skin of that tone takes the nearest that has.
func _worn(piece: Image, rest: Array, near: bool, at: Vector2i) -> Array:
	var key := [piece.get_instance_id(), near]
	if _worn_cache.has(key):
		return _worn_cache[key]
	var seen: Array = []
	for i in BINS:
		seen.append([{}, {}, {}])
	for y in CANVAS.y:
		for x in CANVAS.x:
			if y > NECK + at.y + 6 and (x > 33 + at.x if near else x < 45 + at.x):
				continue  # the body beside the arm
			if not _is_skin(_rest, Vector2i(x, y)):
				continue
			var down := _down(Vector2(x, y), rest, 3.6)
			if down < 0.0:
				continue
			var c := piece.get_pixel(x, y)
			var tones: Dictionary = seen[mini(int(down * BINS), BINS - 1)][_shade(_rest.get_pixel(x, y))]
			var col := c if c.a > 0.5 else Color(0, 0, 0, 0)
			tones[col] = int(tones.get(col, 0)) + 1
	var out: Array = []
	for i in BINS:
		var row: Array = []
		for tone in 3:
			var best := Color(0, 0, 0, 0)
			var found := false
			for off in [0, -1, 1, -2, 2, -3, 3]:
				for other in [tone, 1, 0, 2]:
					if found or i + off < 0 or i + off >= BINS:
						continue
					var tones: Dictionary = seen[i + off][other]
					var most := 0
					for c in tones:
						if tones[c] > most:
							most = tones[c]
							best = c
					found = most > 0
			row.append(best)
		out.append(row)
	_worn_cache[key] = out
	return out


## How far the head has gone from the rest pose to this frame: it is the top of the figure, whatever the body does; then
## where its picture fits best close by.
func _find(rest: Image, box: Rect2i, frame: Image) -> Vector2i:
	var near := _crown(frame) - _crown(rest)
	var best := near
	var least := INF
	for dy in range(-1, 3):
		for dx in range(-2, 3):
			var by := near + Vector2i(dx, dy)
			var cost := (absf(dx) + absf(dy)) * 0.5
			for y in range(box.position.y, box.end.y):
				for x in range(box.position.x, box.end.x):
					var p := rest.get_pixel(x, y)
					if p.a < 0.5:
						continue
					var to := Vector2i(x, y) + by
					if not Rect2i(Vector2i.ZERO, frame.get_size()).has_point(to):
						cost += 2.0
						continue
					var q := frame.get_pixelv(to)
					cost += 1.5 if q.a < 0.5 else absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b)
			if cost < least:
				least = cost
				best = by
	return best


## The middle of the figure's topmost four rows (over the human half: a tail may fly high too).
func _crown(img: Image) -> Vector2i:
	for y in img.get_height():
		var from := -1
		var to := -1
		for row in range(y, mini(y + 4, img.get_height())):
			for x in range(CENTRE - 9, img.get_width()):
				if img.get_pixel(x, row).a > 0.5:
					from = x if from < 0 else mini(from, x)
					to = maxi(to, x)
		var here := false
		for x in range(CENTRE - 9, img.get_width()):
			here = here or img.get_pixel(x, y).a > 0.5
		if here:
			return Vector2i((from + to) / 2, y)
	return Vector2i.ZERO


func _strip(frames: Array) -> Image:
	var strip := Image.create(CANVAS.x * frames.size(), CANVAS.y, false, Image.FORMAT_RGBA8)
	for i in frames.size():
		strip.blit_rect(frames[i], Rect2i(Vector2i.ZERO, CANVAS), Vector2i(CANVAS.x * i, 0))
	return strip


func _load(path: String) -> Image:
	if not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(path)
	if img != null:
		img.convert(Image.FORMAT_RGBA8)
	return img
