extends SceneTree
## Copies the PixelLab beasts (art_source/pixellab/beasts, gdignored) into assets/units/beasts/,
## facing right (the "east" rotation) and cropped to the figure, so the feet sit on the tile.
##
## Usage (from the project folder):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/import_beasts.gd
## The game picks them up through PixelArt.BEAST_ART (look id -> file).

const LOOKS := {
	# Step 23d: every look stands as the first frame of its Gemini animation sheet (tools/cut_beast_sheet.gd), so the still
	# matches its frames; PixelLab's first pictures stay in the folders beside, under x/.
	"wolf_grey": "wolf_1_grey/gemini/east.png", "wolf_black": "wolf_2_black/gemini/east.png", "wolf_snow": "wolf_3_snow/gemini/east.png",
	"wolf_red": "wolf_4_red/gemini/east.png", "wolf_scarred": "wolf_5_scarred/gemini/east.png", "wolf_mangy": "wolf_6_mangy/gemini/east.png",
	"warg": "wolf_7_warg/gemini/east.png", "wolf_brindled": "wolf_8_brindled/gemini/east.png",
	"spider_black": "spider_1_black/gemini/east.png", "spider_cave": "spider_2_cave/gemini/east.png", "spider_venom": "spider_3_venom/gemini/east.png",
	"spider_skullback": "spider_4_skullback/gemini/east.png",
	# Step 23d: drawn as one picture facing right (PixelLab Pixflux, no character, no other views): "<folder>/east.png".
	"wolf_dire": "wolf_9_dire/east.png", "spider_spitting": "spider_5_spitting/gemini/east.png",
	# The dire wolf's looks: standing figures cut from Gemini's animation sheets (tools/cut_beast_sheet.gd).
	"wolf_dire_tawny": "wolf_10_dire_tawny/east.png", "wolf_dire_pale": "wolf_11_dire_pale/east.png",
	# Step 26: the boars, each standing as the first frame of its Gemini sheet (tools/cut_beast_sheet.gd); PixelLab's first
	# pictures of the brown, great and razorback ones stay beside, in their folders' east.png.
	"boar_brown": "boar_1_brown/gemini/east.png", "boar_black": "boar_2_black/east.png", "boar_grizzled": "boar_3_grizzled/east.png",
	"boar_red": "boar_4_red/east.png", "boar_great": "boar_5_great/gemini/east.png", "boar_great_black": "boar_6_great_black/east.png",
	"boar_razorback": "boar_7_razorback/gemini/east.png", "boar_white": "boar_8_white/east.png",
	# The pilot of figures from Gemini with no PixelLab sprite (2026-12-20): the gold ant, from its two 12-frame sheets.
	"ant_gold": "ant_1_gold/east.png", "ant_red": "ant_2_red/east.png",
	"ant_soldier": "ant_3_soldier/east.png", "ant_queen": "ant_4_queen/east.png",
	# Step 43a: stills shrunk from the dogs' design pictures (tools/still_from_design.py), until their sheets are painted.
	"war_dog": "dog_1_war/east.png", "bull_mastiff": "dog_2_mastiff/east.png",
	# Step 43b: stand-ins, those two recoloured, until the breeds' own designs are painted.
	"elkhound": "dog_3_elkhound/east.png", "wolfhound": "dog_4_wolfhound/east.png", "steppe_sheepdog": "dog_5_sheepdog/east.png",
	"war_hog": "hog_1_war/east.png", "caracal": "cat_1_caracal/east.png",
	# Step 43f: stand-ins, two recoloured hounds and two drawn by hand, until the peoples' own are painted.
	"mine_badger": "badger_1_mine/east.png", "white_hound": "dog_6_white/east.png", "hunting_eagle": "eagle_1_hunting/east.png", "coursers": "dog_7_coursers/east.png",
	"bronze_bird": "bird_1_bronze/east.png", "old_bronze": "bird_2_old/east.png",  # step 41i: drawn by code, until painted
	"bronze_bird_soot": "bird_1_soot/east.png", "bronze_bird_salt": "bird_1_salt/east.png", "bronze_bird_steel": "bird_1_steel/east.png",
	"old_bronze_green": "bird_2_green/east.png", "old_bronze_black": "bird_2_black/east.png", "old_bronze_gold": "bird_2_gold/east.png",
	"chudo_body": "chudo_body/east.png", "chudo_biter": "chudo_biter/east.png", "chudo_biter_horned": "chudo_biter_horned/east.png", "chudo_biter_scarred": "chudo_biter_scarred/east.png",  # step 46a
	"chudo_burner": "chudo_burner/east.png", "chudo_burner_crested": "chudo_burner_crested/east.png", "chudo_burner_cracked": "chudo_burner_cracked/east.png",
	"chudo_old_head": "chudo_old_head/east.png", "chudo_hand": "chudo_hand/east.png",
	"bronze_shrike": "bird_3_shrike/east.png", "bronze_shrike_masked": "bird_3_masked/east.png", "bronze_shrike_rust": "bird_3_rust/east.png",
	"rusalka": "pond_3_rusalka/east.png", "rusalka_bride": "pond_3_bride/east.png", "rusalka_black": "pond_3_black/east.png",
	"drowned_man": "pond_1_man/east.png", "drowned_woman": "pond_1_woman/east.png", "drowned_soldier": "pond_1_soldier/east.png",  # step 41j: the same
	"drowned_carter": "pond_1_carter/east.png", "drowned_monk": "pond_1_monk/east.png",
	"pond_master": "pond_2_master/east.png", "pond_master_catfish": "pond_2_catfish/east.png", "pond_master_pike": "pond_2_pike/east.png",
	"spiderling": "spider_6_spiderling/east.png",  # step 38d: from its two 12-frame sheets
}


func _init() -> void:
	var src_dir := ProjectSettings.globalize_path("res://art_source/pixellab/beasts/")
	var out_dir := ProjectSettings.globalize_path("res://assets/units/beasts/")
	DirAccess.make_dir_recursive_absolute(out_dir)
	for look in LOOKS:
		var source: String = LOOKS[look]
		var path: String = src_dir + (source if source.ends_with(".png") else source + "/x/Idle/rotations/east.png")
		var img := Image.load_from_file(path)
		if img == null:
			print("missing ", path)
			continue
		img.convert(Image.FORMAT_RGBA8)
		var used := img.get_used_rect()
		var out := img.get_region(used)
		out.save_png(out_dir + look + ".png")
		print("%s: %dx%d" % [look, used.size.x, used.size.y])
	quit(0)
