extends SceneTree
## Copies the painted battlefield pieces (step 16) from art_source/pixellab/battle_pieces/<climate>/<name>.png into
## assets/world/battle_pieces/<climate>/<name>.png, and writes assets/world/battle_pieces/pieces.json, which the
## game reads (an exported game cannot list a folder): per climate, each piece's size and kind.
##
## Each piece is cropped to what is drawn. A piece drawn up to its canvas edge (PixelLab sometimes fills the whole
## square: ruts, trampled mud) would show a hard square edge on the ground, so its last FADE pixels are thinned
## out with a fixed dither that grows towards the edge, leaving a ragged border.
##
## Kinds (by name, see KINDS): "road" pieces lie on and beside the road, "grass" ones anywhere off it, "feature"
## ones (a fire ring, a cart wheel) one or two to a field, away from the deployment columns (BattleGrid.scatter_pieces);
## "unused" ones never (see KINDS).
##
## Usage (from the project folder), then import the new pictures:
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/import_battle_pieces.gd
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import

const SOURCE := "res://art_source/pixellab/battle_pieces/"
const OUT := "res://assets/world/battle_pieces/"
const FADE := 8
## Name prefix -> kind; a name matching none is "grass". "unused" pieces are imported but never scattered: in the
## game they read as obstacles (tall, dark or hard-edged at 2x: stones, tufts, weeds) or as holes and noisy squares
## (the ruts, the trampled mud): a piece must be flat, low-contrast and small enough not to look like either.
const KINDS := {
	"puddle": "road", "hoof": "road", "mud_stain": "road", "bootprints": "road",
	"fire": "feature", "cart": "feature", "plank": "feature", "arrow": "feature",
	"rag": "feature", "grain": "feature", "shards": "feature", "horseshoe": "feature",
	"shield": "feature", "cloak": "feature", "spear": "feature", "bones": "feature", "skull": "feature",
	"cloth": "feature", "dagger": "feature",
	"purse": "feature", "trophy": "feature", "cleaver": "feature", "hand": "feature",
	"chain": "feature", "bundle": "feature", "eggs": "feature", "barrel": "feature", "blanket": "feature",
	"sack": "feature", "pot": "feature", "shoe": "feature", "bucket": "feature", "pitchfork": "feature",
	"ladle": "feature", "firewood": "feature",
	"stones_cluster": "unused", "stone_mossy": "unused", "tuft_dark": "unused", "weeds_dry": "unused",
	"ruts_straight": "unused", "ruts_curve": "unused", "trampled_mud": "unused", "bare_patch": "unused", "dust_cracked": "unused",
	"shale": "unused", "rocks_crumbled": "unused", "tombstone": "unused",
}


func _init() -> void:
	var manifest := {}
	var src := ProjectSettings.globalize_path(SOURCE)
	var climates := Array(DirAccess.get_directories_at(src))
	climates.sort()
	for climate in climates:
		var out_dir := ProjectSettings.globalize_path(OUT).path_join(climate)
		DirAccess.make_dir_recursive_absolute(out_dir)
		var pieces := {}
		var files := Array(DirAccess.get_files_at(src.path_join(climate)))
		files.sort()
		for file in files:
			if not str(file).ends_with(".png"):
				continue
			var img := Image.load_from_file(src.path_join(climate).path_join(file))
			img.convert(Image.FORMAT_RGBA8)
			var faded := _fade_edges(img)
			var used := img.get_used_rect()
			if used.size == Vector2i.ZERO:
				continue
			img = img.get_region(used)
			var name := str(file).get_basename()
			img.save_png(out_dir.path_join(name + ".png"))
			pieces[name] = {"size": [img.get_width(), img.get_height()], "kind": kind_of(name)}
			print("%s/%s: %dx%d, %s%s" % [climate, name, img.get_width(), img.get_height(), kind_of(name),
				" (edges thinned)" if faded else ""])
		manifest[climate] = pieces
	var file := FileAccess.open(ProjectSettings.globalize_path(OUT + "pieces.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest, "\t", true) + "\n")
	quit(0)


static func kind_of(name: String) -> String:
	for prefix in KINDS:
		if name.begins_with(prefix):
			return KINDS[prefix]
	return "grass"


## If anything is drawn on the canvas's outer row or column, thins out the last FADE pixels towards each edge with
## an ordered dither (a pixel d px from the edge survives where its threshold is below d / FADE). True if it did.
static func _fade_edges(img: Image) -> bool:
	var w := img.get_width()
	var h := img.get_height()
	var touches := false
	for i in w:
		touches = touches or img.get_pixel(i, 0).a > 0.0 or img.get_pixel(i, h - 1).a > 0.0
	for j in h:
		touches = touches or img.get_pixel(0, j).a > 0.0 or img.get_pixel(w - 1, j).a > 0.0
	if not touches:
		return false
	var bayer := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
	for y in h:
		for x in w:
			var d := mini(mini(x, y), mini(w - 1 - x, h - 1 - y))
			if d >= FADE:
				continue
			var threshold: float = (bayer[(y % 4) * 4 + x % 4] + 0.5) / 16.0
			if threshold >= float(d) / FADE:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	return true
