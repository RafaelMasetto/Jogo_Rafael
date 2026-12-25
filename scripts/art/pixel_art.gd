class_name PixelArt
extends RefCounted
## Generates all of the prototype's pixel art directly in code.
##
## Each sprite is a "drawing" made of letters: each letter is a palette color
## and "." is transparent. Drawings are stacked in layers (body, helmet,
## weapon...) and then get an automatic dark outline.
## Once we have hand-drawn art, just swap these functions for
## load("res://art/....png").

## Each drawing pixel becomes SCALE x SCALE pixels on screen.
const SCALE := 4

## Humanoids with paper-doll art (every race and sex but undead women) are
## stacked from layers by Paperdoll, so their gear shows; the 16x20 drawings below are the fallback.

## Beasts (wolves, wargs, giant spiders): PixelLab figures, one PNG per look ("wolf_black.png"; its animations in anim/),
## facing right and cropped to the figure (see tools/import_beasts.gd). They have no team clothing:
## the ring at their feet shows the side. On-screen scale: more detailed than the code figures.
const BEAST_DIR := "res://assets/units/beasts/"
const BEAST_SCALE := 2.0

static var _cache := {}

# ---------------------------------------------------------------- characters
# 16x20 canvas, facing right. Body letters:
# s skin, k shaded skin, e eye, h hair, c/C clothing (team color),
# b belt, y buckle/gold, p/P pants, f boots.
const BODY := [
	"................",
	"................",
	"................",
	".......hhh......",
	"......hhhhh.....",
	"......hhhss.....",
	"......hhses.....",
	"......hssss.....",
	".......kss......",
	".....Cccccc.....",
	"....CCcccccc....",
	"....CCcccccc....",
	"....kCcccccs....",
	".....bbbbyb.....",
	".....Cccccc.....",
	"......pp.pp.....",
	"......PP.pp.....",
	"......PP.pp.....",
	".....fff.fff....",
	"................",
]

# m/M/l metal (normal, shadow, highlight)
const HELMET := [
	"................",
	"................",
	".......mmm......",
	"......mlmmm.....",
	"......mmmmM.....",
	".....MMMMMMM....",
	"..........M.....",
]

# u/U hood (color depends on the team)
const HOOD := [
	"................",
	"................",
	"................",
	"......uuuu......",
	".....uuuuuu.....",
	".....Uuuu.......",
	".....Uuu........",
	".....Uuu........",
	".....UUu........",
	".....UU.........",
]

const CLOSED_HELMET := [
	"................",
	"................",
	".......mmm......",
	"......mlmmm.....",
	"......mmmmM.....",
	".....MMMMMMM....",
	"......mmMeM.....",
	"......mmmmM.....",
	".......mmM......",
]

# Armor over the clothing (the team color still shows on the arms).
# d/D leather
const LEATHER := [
	"................", "................", "................", "................", "................",
	"................", "................", "................", "................",
	"................",
	"......dddD......",
	"......dddD......",
	"......dddD......",
]

const CHAIN_MAIL := [
	"................", "................", "................", "................", "................",
	"................", "................", "................", "................",
	".......mMm......",
	"......mMmMm.....",
	"......MmMmM.....",
	"......mMmMm.....",
	"................",
	"......MmMmM.....",
]

const PLATE := [
	"................", "................", "................", "................", "................",
	"................", "................", "................", "................",
	"......mlmmM.....",
	"......llmmmM....",
	"......lmmmmM....",
	"......mmmmM.....",
	"................",
	"......MmMmM.....",
]

const BODY_ARMOR_SPRITES := {"leather_armor": LEATHER, "chainmail": CHAIN_MAIL, "plate_armor": PLATE, "scale_coat": CHAIN_MAIL, "coat_of_plates": PLATE,
	"boiled_jack": LEATHER, "riveted_mail": CHAIN_MAIL, "full_plate": PLATE,  # step 23b: borrowed
	"gilded_hauberk": CHAIN_MAIL, "coat_of_twelve_necks": CHAIN_MAIL, "the_iron_saint": PLATE}  # step 23c

const MASK := [
	"................",
	"................",
	"................",
	"................",
	"................",
	"................",
	"................",
	"........uuu.....",
	"........uu......",
]

const PLUME := [
	"....rrr.........",
	".....rrrr.......",
]

# ---------------------------------------------------------------- races
# Dwarves: beard (hair color) over the armor; then the figure loses 2 leg rows
# (see DWARF_CUT_FROM), becoming shorter and stockier.
const DWARF_BEARD := [
	"................", "................", "................", "................",
	"................", "................", "................",
	"........hhh.....",
	".......hhhhh....",
	".......hhhhh....",
	"........hhh.....",
	".........h......",
]
## Rows removed from the dwarves' legs (starting at this one, how many).
const DWARF_CUT_FROM := 15
const DWARF_CUT_ROWS := 2

# Elves: pointed ear sticking out at the back of the head (shows even over the hood).
const ELF_EARS := [
	"................", "................", "................", "................",
	"....s...........",
	"....ss..........",
	".....s..........",
]

# Orcs: a tusk jutting up from the jaw (x, bone).
const ORC_TUSKS := [
	"................", "................", "................", "................",
	"................", "................", "................",
	"..........x.....",
	"..........x.....",
]

# Goblins: big ears sticking far out at the back of the head (over the hood too);
# then the figure loses 3 rows (see GOBLIN_CUT_FROM), smaller even than a dwarf.
const GOBLIN_EARS := [
	"................", "................", "................",
	"..s.............",
	"...ss...........",
	"....ss..........",
	".....s..........",
]
const GOBLIN_CUT_FROM := 14
const GOBLIN_CUT_ROWS := 3

# Skeletons: a tall eye socket and a gap in the teeth on the skull, and a bare ribcage
# (bone rows with dark gaps, g) over the clothing; armor still goes on top.
const SKELETON_BONES := [
	"................", "................", "................", "................",
	"................",
	".........e......",
	"................",
	"................",
	".........g......",
	".....ssssss.....",
	"....kggggggg....",
	"....kgssssss....",
	"....kggggggs....",
	"................",
	".....kssssk.....",
]

# Winged: beak (a) and wings folded on the back (v/V, feather color), drawn before the body.
const BIRD_BEAK := [
	"................", "................", "................", "................",
	"................", "................",
	"...........a....",
	"...........aa...",
]

const WINGS := [
	"................", "................", "................", "................",
	"................", "................",
	"....v...........",
	"...vvv..........",
	"..vvvvv.........",
	"..vvVvv.........",
	".vvvVv..........",
	".vvVVv..........",
	".vVVv...........",
	"..vVV...........",
	"..vV............",
	"...V............",
]

# w/W wood, x bowstring
const SWORD := [
	"................",
	"................",
	"................",
	"............l...",
	"............lm..",
	"............lm..",
	"............lm..",
	"............lm..",
	"............lm..",
	"............lm..",
	"............lm..",
	"...........yyyy.",
	"............w...",
	"............y...",
]

const SPEAR := [
	"............l...",
	"...........mlm..",
	"...........mlm..",
	"............m...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............W...",
	"............W...",
	"............W...",
	"............W...",
	"............W...",
]

const AXE := [
	"................",
	"................",
	"................",
	"................",
	"................",
	"............wm..",
	"............wml.",
	"............wml.",
	"............wml.",
	"............wm..",
	"............w...",
	"............w...",
	"............w...",
	"............W...",
	"............W...",
]

const BOW := [
	"................",
	"................",
	"................",
	"................",
	"................",
	"............w...",
	"............xw..",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............x.w.",
	"............xw..",
	"............w...",
]

const LONGSWORD := [
	"................",
	"............l...",
	"............lm..",
	"...........llm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmM..",
	"..........yyyyy.",
	"............w...",
	"............y...",
]

const WAR_SPEAR := [
	"............l...",
	"...........mlm..",
	"..........mmlmm.",
	"...........mlm..",
	"............m...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............w...",
	"............W...",
	"............W...",
	"............W...",
	"............W...",
	"............W...",
]

const GREAT_AXE := [
	"................",
	"................",
	"................",
	"................",
	"............w...",
	"...........mwm..",
	"..........mmwml.",
	"..........mmwml.",
	"..........mmwml.",
	"...........mwm..",
	"............w...",
	"............w...",
	"............w...",
	"............W...",
	"............W...",
	"............W...",
]

const LONGBOW := [
	"................",
	"................",
	"............w...",
	"............xw..",
	"............x.w.",
	"............x.w.",
	"............x..w",
	"............x..w",
	"............x..w",
	"............x..w",
	"............x..w",
	"............x..w",
	"............x..w",
	"............x..w",
	"............x.w.",
	"............x.w.",
	"............xw..",
	"............w...",
]

const GREATSWORD := [
	"............l...",
	"............lm..",
	"...........llm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmm..",
	"...........lmM..",
	".........yyyyyyy",
	"............w...",
	"............w...",
	"............W...",
	"...........yyy..",
]

# Goblin shiv: a short jagged blade.
const DAGGER := [
	"................", "................", "................", "................",
	"................", "................", "................", "................",
	"............l...",
	"............lm..",
	"............lm..",
	"...........yyy..",
	"............w...",
	"............y...",
]

# Spiked club and flanged mace: a heavy head (m spikes or flanges) on a short haft.
const CLUB := [
	"................", "................", "................", "................",
	"...........m.m..",
	"...........www..",
	"..........mwwwm.",
	"...........wWw..",
	"..........mwwwm.",
	"...........www..",
	"............w...",
	"............w...",
	"............w...",
	"............W...",
	"............W...",
]

# Orc cleaver: a broad slab of iron.
const CLEAVER := [
	"................", "................", "................", "................",
	"................",
	"............lll.",
	"............lmml",
	"............lmml",
	"............lmmM",
	"............lmM.",
	"............w...",
	"............w...",
	"............w...",
	"............W...",
]

## Drawing of each weapon ("sprite" key in GameData.WEAPONS).
const WEAPON_SPRITES := {
	"sword": SWORD,
	"broadsword": LONGSWORD,
	"greatsword": GREATSWORD,
	"spear": SPEAR,
	"war_spear": WAR_SPEAR,
	"axe": AXE,
	"war_axe": GREAT_AXE,
	"bow": BOW,
	"longbow": LONGBOW,
	"dagger": DAGGER,
	"club": CLUB,
	"cleaver": CLEAVER,
}

# Shields: held in front of the chest (drawn before the weapon).
const ROUND_SHIELD := [
	"................", "................", "................", "................", "................",
	"................", "................", "................", "................",
	".......WWW......",
	"......WwwwW.....",
	"......WwmwW.....",
	"......WwMwW.....",
	"......WwwwW.....",
	".......WWW......",
]

const HEATER_SHIELD := [
	"................", "................", "................", "................", "................",
	"................", "................", "................", "................",
	"......MmmmM.....",
	"......MccCM.....",
	"......McyCM.....",
	"......MccCM.....",
	".......McM......",
	"........M.......",
]

## Drawing of each shield (the shield's "look" key in GameData.ARMORS).
const SHIELD_SPRITES := {"wooden": ROUND_SHIELD, "reinforced": HEATER_SHIELD, "heater": HEATER_SHIELD, "tower": HEATER_SHIELD}

# ---------------------------------------------------------------- scenery
# r/R/l rock; g/G/L tree canopy; t/T trunk
const ROCK := [
	"................",
	"................",
	"................",
	"................",
	"................",
	"......lll.......",
	"....llrrrrr.....",
	"...lrrrrrrrr....",
	"..lrrrrrrrrrR...",
	"..rrrrrrrrrRR...",
	"..rrrrrrrrRRRR..",
	".rrrrrrrrRRRRR..",
	".RrrrrrrRRRRRR..",
	"..RRRRRRRRRRR...",
	"................",
	"................",
]

const TREE := [
	"................",
	"......LLLL......",
	"....LLLLgggg....",
	"...LLgggLgggG...",
	"..LLggggggggGG..",
	"..LgggLgggggGG..",
	".LggggggggggGGG.",
	".gggggggLgggGGG.",
	".ggLgggggggGGGG.",
	".gggggggggGGGGG.",
	"..gggggggGGGGG..",
	"..GgggggGGGGGG..",
	"...GGGGGGGGGG...",
	".....GGtTGG.....",
	"......ttT.......",
	"......ttT.......",
	"......ttT.......",
	".....tttTT......",
	"....tt...TT.....",
	"................",
]

# ---------------------------------------------------------------- world map
const MINI_TREE := [
	"..L..",
	".LLg.",
	"LLggG",
	"LggGG",
	"gggGG",
	".GGG.",
	"..t..",
]

const HILL := [
	"...hhh...",
	".hhhhhHH.",
	"hhhhhHHHH",
]

# m/M/l rock, s/S snow
const MOUNTAIN := [
	"......sS......",
	".....sssS.....",
	"....smmsSM....",
	"...mmmmmMMM...",
	"...mmmmmMMM...",
	"..mmmlmmMMMM..",
	"..mmmmmmMMMM..",
	".mmmmmmMMMMMM.",
	".mmlmmmMMMMMM.",
	"mmmmmmMMMMMMMM",
	"mmmmmMMMMMMMMM",
]

# b/B tower roof, f flag, s/S stone, d door
const TOWER := [
	"..ff.",
	"..b..",
	".bbb.",
	"bbbbB",
	".sss.",
	".sSs.",
	".sss.",
	".sdS.",
	".sdS.",
]

# r/R roof, w/W wall, d door
const HOUSE := [
	"...r...",
	"..rrR..",
	".rrrRR.",
	"rrrrRRR",
	".wwwWW.",
	".wdwWW.",
	".wdwWW.",
]

# x fletching, w shaft, m/l tip
const ARROW := [
	"..........",
	".xx....m..",
	".xwwwwwml.",
	".xx....m..",
	"..........",
]
## Step 23d: a glob of venom (the spitting spider's missile), flying head first with a trail.
const SPIT := [
	"..........",
	"...d.dGG..",
	".d.dGGlLG.",
	"...d.dGG..",
	"..........",
]


## A combatant's sprite, assembled in layers according to race, class and team.
## The code drawing (16x20) is for whoever has no paper-doll art: the women of the undead.
static func unit_texture(c: Combatant, team: int) -> Texture2D:
	if c.look_id != "" and ResourceLoader.exists(BEAST_DIR + c.look_id + ".png"):
		return _beast_art(c.look_id)
	if is_code_beast(c.look_id):  # step 29: drawn here until painted
		return _code_beast_art(c.look_id)
	var doll := Paperdoll.texture(c)
	if doll != null:
		return doll
	var look: Dictionary = GameData.KITS.get(c.kit_id, {}).get("look", {})
	var key := "unit|%s|%s|%s|%d|%s" % [c.race_id, c.kit_id + c.background_id, c.gear_key(), team, c.hair_color.to_html()]
	if _cache.has(key):
		return _cache[key]

	var pal := _character_palette()
	pal["h"] = c.hair_color
	if team == GameData.TEAM_PLAYER:
		pal["c"] = Color("3d6aa3")
		pal["C"] = Color("2a4a75")
		pal["u"] = Color("4d6b3b")
		pal["U"] = Color("35492a")
	else:
		pal["c"] = Color("8e3a2c")
		pal["C"] = Color("5f261d")
		pal["u"] = Color("4f4236")
		pal["U"] = Color("362d25")
	_race_palette(pal, c)

	var size := Vector2i(16, 20)
	var layers: Array = []
	if c.race_id == "winged":
		layers.append(WINGS)
	layers.append(BODY)
	if c.race_id == "skeleton":
		layers.append(SKELETON_BONES)
	if BODY_ARMOR_SPRITES.has(c.gear("chest")):
		layers.append(BODY_ARMOR_SPRITES[c.gear("chest")])
	if c.race_id == "dwarf":
		layers.append(DWARF_BEARD)
	var head_look: String = GameData.item(c.gear("head")).get("look", "")
	match head_look:
		"helmet":
			layers.append(HELMET)
		"closed_helmet", "great_helm":
			layers.append(CLOSED_HELMET)
		"hood":
			layers.append(HOOD)
	if head_look != "closed_helmet" and head_look != "great_helm":
		if c.race_id == "elf":
			layers.append(ELF_EARS)
		elif c.race_id == "winged":
			layers.append(BIRD_BEAK)
		elif c.race_id == "goblin":
			layers.append(GOBLIN_EARS)
		elif c.race_id == "orc":
			layers.append(ORC_TUSKS)
	if look.get("mask", false):
		layers.append(MASK)
	if look.get("plume", false):
		layers.append(PLUME)
	var shield_look: String = GameData.item(c.gear("left_hand")).get("look", "")
	if SHIELD_SPRITES.has(shield_look):
		layers.append(SHIELD_SPRITES[shield_look])
	layers.append(WEAPON_SPRITES.get(c.weapon()["sprite"], SWORD))

	var img := _draw_layers(layers, pal, size)
	if c.race_id == "dwarf":
		img = _cut_rows(img, DWARF_CUT_FROM, DWARF_CUT_ROWS)
	elif c.race_id == "goblin":
		img = _cut_rows(img, GOBLIN_CUT_FROM, GOBLIN_CUT_ROWS)
	_add_outline(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## On-screen scale of a combatant sprite (PixelLab art has smaller pixels than the 16x20 drawings).
static func pixel_scale(tex: Texture2D) -> float:
	return float(tex.get_meta("pixel_scale", SCALE))


## A figure's picture for a small portrait: a wide one (a centaur) shows the part that tells who it is (its "bust",
## Paperdoll._frames) instead of shrinking whole; any other is itself.
static func bust(tex: Texture2D) -> Texture2D:
	if tex == null or not tex.has_meta("bust"):
		return tex
	if not tex.has_meta("bust_texture"):
		var part := AtlasTexture.new()
		part.atlas = ImageTexture.create_from_image(tex.get_image())  # (not tex itself: it would hold itself through its meta)
		part.region = tex.get_meta("bust")
		tex.set_meta("bust_texture", part)
	return tex.get_meta("bust_texture")


## Breathing frames of a paper-doll figure, side by side, each the size of unit_texture(), or null
## for the others (beasts, whose own breathing is in unit_animations(), and the 16x20 drawings).
static func unit_idle_strip(c: Combatant, _team: int) -> Texture2D:
	if c.look_id != "":
		return null
	return Paperdoll.idle_strip(c)


## The animations of a figure that has them baked (idle, walk, hit; see Paperdoll.animations() and, for the beasts,
## beast_animations()), or {} (the 16x20 drawings, the wagon, beasts not animated yet).
static func unit_animations(c: Combatant, _team: int) -> Dictionary:
	if c.look_id != "":
		return beast_animations(c.look_id)
	return Paperdoll.animations(c)


## Step 29: beasts with no picture yet, drawn here until PixelLab and Gemini paint them (the owner, 2026-12-16: "draw them
## by code for now, much like the centaur, as placeholders"). Facing right, drawn at the code figures' SCALE: a worker
## is fox-sized beside a wolf, the queen a third bigger. b body, B its shade, h gold dust on the shell, o gold bands,
## l legs and feelers, m mandibles, e eye, w wings.
const CODE_BEASTS := {
	"ant_gold": {"rows": "ant_worker", "pal": {"b": "8a5a1e", "B": "5a3a12", "h": "d9a441", "l": "3a2510", "m": "c9973a", "e": "1b1420"}},
	"ant_red": {"rows": "ant_worker", "pal": {"b": "8e3a22", "B": "5e2414", "h": "c9873a", "l": "2e1a10", "m": "b98a3a", "e": "1b1420"}},
	"ant_soldier": {"rows": "ant_soldier", "pal": {"b": "3a302a", "B": "221c18", "h": "b88a2e", "l": "1e1814", "m": "d9b45a", "e": "c8302a"}},
	"ant_queen": {"rows": "ant_queen", "pal": {"b": "6b4a1f", "B": "432c10", "h": "f0c75a", "o": "e8b23a", "l": "2e1e0c", "m": "e0b850",
		"e": "1b1420", "w": "d8e4f08c"}},
}
const CODE_BEAST_ROWS := {
	"ant_worker": [
		"...............l..l.",
		"..............l..l..",
		"..............bbbb..",
		"..hhhh.......bbbbbb.",
		".hbbbbh..hhh.bbebbbm",
		"hbbbbbbBbbbbbbbbbbmm",
		"BbbbbbbB.BbbB.BbbB.m",
		".BBBBB...lBl.l......",
		"........l.l..l......",
		".......l..l...l.....",
		"......l...l....l....",
		".....l....l.....l...",
	],
	"ant_soldier": [
		"...................l..l...",
		"..................l..l....",
		"................hbbbbh....",
		"...hhhhh.......bbbbbbbb...",
		"..hbbbbbh.....bbbbbebbb...",
		".hbbbbbbbh.hhhbbbbbbbbbmm.",
		"hbbbbbbbbbBbbbbBbbbbbbBmmm",
		"bbbbbbbbbbBbbbbbBbbbbbB..m",
		"BbbbbbbbbB.BbbbB.BBBBB.mm.",
		".BBBBBBBB...lBl.l.........",
		"...........l..l..l........",
		"..........l...l...l.......",
		".........l....l....l......",
		"........l.....l.....l.....",
		"........l.....l.....l.....",
	],
	"ant_queen": [
		".............................l.l..",
		"............................l.l...",
		".................ww........bbbb...",
		"................wwww......bbbbbb..",
		"....hhhhhh.....wwwww.....bbbebbbm.",
		"..hhbbbbbbhh....www.hh..bbbbbbbmm.",
		".hbbbbbbbbbbh..hhbbbbh.bbbbbbbbm..",
		"hboooooooooobh.bbbbbbbBbbbbbbB....",
		"bbbbbbbbbbbbbbBbbbbbbbBBBBBBB.....",
		"boooooooooooobBbbbbbbB............",
		"bbbbbbbbbbbbbbB.BbbbB.............",
		"Boooooooooooob..lBl.l.............",
		".BbbbbbbbbbbB..l..l..l............",
		"..BBBBBBBBBB..l...l...l...........",
		"............l....l....l...........",
		"...........l.....l.....l..........",
		"..........l......l......l.........",
		"..........l......l......l.........",
	],
}


## Step 29: is this look drawn here (no picture of its own yet)?
static func is_code_beast(look_id: String) -> bool:
	return CODE_BEASTS.has(look_id) and not ResourceLoader.exists(BEAST_DIR + look_id + ".png")


static func _code_beast_art(look_id: String) -> Texture2D:
	var key := "code_beast|" + look_id
	if not _cache.has(key):
		var info: Dictionary = CODE_BEASTS[look_id]
		var rows: Array = CODE_BEAST_ROWS[info["rows"]]
		var pal := {}
		for ch in info["pal"]:
			pal[ch] = Color(str(info["pal"][ch]))
		var width := 0
		for r in rows:
			width = maxi(width, str(r).length())
		var img := _draw_layers([rows], pal, Vector2i(width + 2, rows.size() + 2))  # room for the outline
		_add_outline(img)
		_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]


static func _beast_art(look_id: String) -> Texture2D:
	var key := "beast|" + look_id
	if not _cache.has(key):
		var tex: Texture2D = load(BEAST_DIR + look_id + ".png")
		tex.set_meta("pixel_scale", BEAST_SCALE)
		_cache[key] = tex
	return _cache[key]


## A beast's animations (assets/units/beasts/anim/<look>/, written by tools/import_beast_animations.gd): name ->
## {"texture": the frames side by side, "frames": how many, "time": seconds per frame}, as Paperdoll.animations()
## gives a person's; an animation the look lacks is left out. {} for a look with none yet.
static func beast_animations(look_id: String) -> Dictionary:
	var key := "beast_anims|" + look_id
	if not _cache.has(key):
		var animated := {}
		var dir := BEAST_DIR + "anim/" + look_id + "/"
		var baked = null
		if FileAccess.file_exists(dir + "anims.json"):
			baked = JSON.parse_string(FileAccess.get_file_as_string(dir + "anims.json"))
		if baked is Dictionary:
			for anim in baked:
				var tex: Texture2D = load(dir + str(anim) + ".png")
				tex.set_meta("pixel_scale", BEAST_SCALE)
				animated[anim] = {"texture": tex, "frames": int(baked[anim]["frames"]), "time": float(baked[anim]["time"])}
				if baked[anim].has("hold"):
					animated[anim]["hold"] = int(baked[anim]["hold"])  # step 43f: a stance's last frames, looped while it lasts
		_cache[key] = animated
	return _cache[key]


## Each race's own colors (skin, feathers, coat).
static func _race_palette(pal: Dictionary, c: Combatant) -> void:
	match c.race_id:
		"dwarf":
			pal["s"] = Color("e3a98a")
			pal["k"] = Color("b97a5c")
		"elf":
			pal["s"] = Color("f3d9c2")
			pal["k"] = Color("d2ab90")
		"winged":
			# Face and hands covered in feathers, a shade lighter than the plumage.
			pal["s"] = c.hair_color.lightened(0.3)
			pal["k"] = c.hair_color.lightened(0.1)
			pal["v"] = c.hair_color
			pal["V"] = c.hair_color.darkened(0.3)
			pal["a"] = Color("e8a33a")
		"centaur":
			pal["o"] = c.hair_color.lightened(0.18)
			pal["O"] = c.hair_color.darkened(0.15)
			pal["n"] = c.hair_color.darkened(0.35)
		"orc":
			pal["s"] = Color("6f8f3f")
			pal["k"] = Color("4f6b2c")
			pal["e"] = Color("c8302a")  # red eyes
		"goblin":
			pal["s"] = Color("9aac4a")
			pal["k"] = Color("73852f")
			pal["e"] = Color("e8c830")  # yellow eyes
		"skeleton":
			# Bone for skin, legs and feet; empty sockets for eyes; a bare skull for hair.
			pal["s"] = Color("e2dac2")
			pal["k"] = Color("b3aa90")
			pal["e"] = Color("1b1420")
			pal["p"] = Color("d2cab2")
			pal["P"] = Color("a59c84")
			pal["f"] = Color("b3aa90")
			pal["g"] = Color("3a3028")  # gaps between the ribs
		"draugr":
			pal["s"] = Color("8fa0a6")
			pal["k"] = Color("67787f")
			pal["e"] = Color("8fe8ff")  # the cold glow of the barrow


## Removes "count" rows starting at "from_row"; the rows above move down (the figure gets shorter).
static func _cut_rows(img: Image, from_row: int, count: int) -> Image:
	var w := img.get_width()
	var h := img.get_height()
	var out := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	out.fill(Color(0, 0, 0, 0))
	out.blit_rect(img, Rect2i(0, 0, w, from_row), Vector2i(0, count))
	var below := from_row + count
	out.blit_rect(img, Rect2i(0, below, w, h - below), Vector2i(0, below))
	return out


## Trees and rocks. climate: "temperate", "snow" (snowy pines, snow-capped rocks)
## or "desert" (olive scrub trees, sandstone).
static func obstacle_texture(kind: String, climate: String = "temperate") -> Texture2D:
	var key := "obstacle|%s|%s" % [kind, climate]
	if _cache.has(key):
		return _cache[key]
	var pal := {
		"r": Color("8a8a86"), "R": Color("5f5f66"), "l": Color("b8b8b0"),
		"g": Color("2f6b35"), "G": Color("214d27"), "L": Color("4a8a44"),
		"t": Color("6b4a2c"), "T": Color("4a321e"),
	}
	if climate == "snow":
		pal["g"] = Color("2b5a3c")
		pal["G"] = Color("1d3f2b")
		pal["L"] = Color("eef3f7")
		pal["l"] = Color("f2f5f8")
	elif climate == "desert":
		pal["g"] = Color("6f8f3a")
		pal["G"] = Color("4f6a28")
		pal["L"] = Color("90ad50")
		pal["r"] = Color("b08e68")
		pal["R"] = Color("7f6448")
		pal["l"] = Color("d2b48c")
	var tex: Texture2D
	if kind == "tree":
		tex = _compose([TREE], pal, Vector2i(16, 20))
	else:
		tex = _compose([ROCK], pal, Vector2i(16, 16))
	_cache[key] = tex
	return tex


static func arrow_texture() -> Texture2D:
	var key := "arrow"
	if _cache.has(key):
		return _cache[key]
	var pal := {"x": Color("e8e0d0"), "w": Color("8a5a32"), "m": Color("a8b0b8"), "l": Color("e4ecf0")}
	var tex := _compose([ARROW], pal, Vector2i(10, 5))
	_cache[key] = tex
	return tex


## Step 23d: the spitting spider's glob of venom (a weapon's "missile": "spit").
static func spit_texture() -> Texture2D:
	var key := "spit"
	if _cache.has(key):
		return _cache[key]
	var pal := {"d": Color("4f7a24"), "G": Color("8db53a"), "L": Color("c8e05c"), "l": Color("e6f5a0")}
	var tex := _compose([SPIT], pal, Vector2i(10, 5))
	_cache[key] = tex
	return tex


## Step 41i: a bronze bird's feather in flight, the spit's shape drawn out in metal.
static func feather_texture() -> Texture2D:
	var key := "feather"
	if _cache.has(key):
		return _cache[key]
	var pal := {"x": Color("7a4a1c"), "w": Color("c98a3a"), "m": Color("e8b65c"), "l": Color("ffe6a0")}
	var tex := _compose([ARROW], pal, Vector2i(10, 5))
	_cache[key] = tex
	return tex


## 16x16 ground tile generated with noise. kind: "grass", "flowers" or "road".
## climate "snow" or "desert" turns the grass into snow or sand (and the road into a trodden path).
static func ground_texture(kind: String, variant: int, climate: String = "temperate") -> Texture2D:
	var key := "ground|%s|%d|%s" % [kind, variant, climate]
	if _cache.has(key):
		return _cache[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	if kind == "road":
		img.fill(Color("8d6f4a") if climate != "snow" else Color("a89f96"))
		_speckle(img, rng, Color("765c3c") if climate != "snow" else Color("8e857c"), 34)
		_speckle(img, rng, Color("a2845c") if climate != "snow" else Color("c9c4be"), 18)
		_speckle(img, rng, Color("b5a283"), 4)
	elif climate == "snow":
		img.fill(Color("e6ecf1"))
		_speckle(img, rng, Color("cfd9e2"), 40)
		_speckle(img, rng, Color("f8fbfd"), 20)
		if kind == "flowers":  # tufts of grass poking through
			for i in 3:
				img.set_pixel(rng.randi_range(1, 14), rng.randi_range(1, 14), Color("7d8f6a"))
	elif climate == "desert":
		img.fill(Color("d8bb7c"))
		_speckle(img, rng, Color("c6a666"), 40)
		_speckle(img, rng, Color("e8cf98"), 20)
		if kind == "flowers":  # pebbles and dry scrub
			for i in 3:
				img.set_pixel(rng.randi_range(1, 14), rng.randi_range(1, 14), Color("9a8a5a") if i % 2 == 0 else Color("7f6a4a"))
	else:
		img.fill(Color("5b8a3d"))
		_speckle(img, rng, Color("4d7a33"), 40)
		_speckle(img, rng, Color("6c9b48"), 20)
		for i in 4:  # grass tufts
			var x := rng.randi_range(1, 14)
			var y := rng.randi_range(2, 15)
			img.set_pixel(x, y, Color("7fae55"))
			img.set_pixel(x, y - 1, Color("7fae55"))
			img.set_pixel(x - 1, y - 2, Color("7fae55"))
		if kind == "flowers":
			var colors := [Color("e8d36a"), Color("f2efe6"), Color("c77dd8")]
			for i in 3:
				img.set_pixel(rng.randi_range(1, 14), rng.randi_range(1, 14), colors[rng.randi() % colors.size()])
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Ground colours of the world map by climate (WorldState.Climate): base, dark and light speckles.
const WORLD_GROUND := [
	["5f8f40", "517d36", "70a04c"],  # temperate grass
	["e4eaef", "cbd5de", "f7fafc"],  # snow
	["d6b878", "c4a462", "e6cc92"],  # desert sand
]


## 16x16 world map tile (drawn at scale 2). kind = WorldState.Terrain; climate = WorldState.Climate.
static func world_tile(kind: int, variant: int, climate: int = 0) -> Texture2D:
	var key := "world|%d|%d|%d" % [kind, variant, climate]
	if _cache.has(key):
		return _cache[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var img := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	if kind == WorldState.Terrain.WATER:
		if climate == WorldState.Climate.SNOW:  # frozen over
			img.fill(Color("a9c9df"))
			_speckle(img, rng, Color("98bad2"), 24)
			for i in 2:  # cracks in the ice
				var x := rng.randi_range(1, 10)
				var y := rng.randi_range(1, 14)
				for k in 4:
					img.set_pixel(x + k, clampi(y + (k % 2), 0, 15), Color("dcebf5"))
		else:
			img.fill(Color("3b6ea8") if climate == WorldState.Climate.TEMPERATE else Color("3a86a8"))
			_speckle(img, rng, Color("34629a"), 30)
			for i in 3:  # ripples
				var x := rng.randi_range(1, 11)
				var y := rng.randi_range(1, 14)
				for k in 3:
					img.set_pixel(x + k, y, Color("6a9bd0"))
	elif kind == WorldState.Terrain.MOUNTAIN:
		var desert := climate == WorldState.Climate.DESERT
		img.fill(Color("8a7258") if desert else Color("6e6a58"))
		_speckle(img, rng, Color("765f48") if desert else Color("5f5b4b"), 30)
		var pal := {
			"m": Color("b08e68") if desert else Color("8f8a80"),
			"M": Color("7f6448") if desert else Color("65615a"),
			"l": Color("c9a882") if desert else Color("aaa59a"),
			"s": Color("c9a882") if desert else Color("eef0f2"),
			"S": Color("9e7f5c") if desert else Color("c8ccd4"),
		}
		if climate == WorldState.Climate.SNOW:  # snow reaches further down
			pal["l"] = Color("eef0f2")
			pal["m"] = Color("c8ccd4")
		_overlay(img, [[MOUNTAIN, Vector2i(1, 3)]], pal)
	else:
		var ground: Array = WORLD_GROUND[clampi(climate, 0, 2)]
		img.fill(Color(ground[0]))
		_speckle(img, rng, Color(ground[1]), 36)
		_speckle(img, rng, Color(ground[2]), 18)
		if kind == WorldState.Terrain.HILLS:
			var hill_pal: Dictionary = [
				{"h": Color("86a052"), "H": Color("5d7a38")},
				{"h": Color("f4f7fa"), "H": Color("b6c3cf")},
				{"h": Color("e8cc90"), "H": Color("b48f56")},
			][clampi(climate, 0, 2)]
			_stamp(img, HILL, hill_pal, Vector2i(rng.randi_range(0, 3), rng.randi_range(2, 4)))
			_stamp(img, HILL, hill_pal, Vector2i(rng.randi_range(6, 7), rng.randi_range(9, 11)))
		elif kind == WorldState.Terrain.FOREST:
			var tree_pal: Dictionary = [
				{"g": Color("2f6b35"), "G": Color("214d27"), "L": Color("4a8a44"), "t": Color("4a321e")},
				{"g": Color("2b5a3c"), "G": Color("1d3f2b"), "L": Color("eef3f7"), "t": Color("4a321e")},  # snowy pines
				{"g": Color("6f8f3a"), "G": Color("4f6a28"), "L": Color("90ad50"), "t": Color("6b4a2c")},  # palms and scrub
			][clampi(climate, 0, 2)]
			var trees: Array = [
				[MINI_TREE, Vector2i(rng.randi_range(0, 3), rng.randi_range(0, 1))],
				[MINI_TREE, Vector2i(rng.randi_range(8, 10), rng.randi_range(0, 2))],
				[MINI_TREE, Vector2i(rng.randi_range(1, 4), rng.randi_range(7, 8))],
				[MINI_TREE, Vector2i(rng.randi_range(9, 10), rng.randi_range(8, 8))],
			]
			if climate == WorldState.Climate.DESERT:
				trees = trees.slice(1, 3)  # sparse
			_overlay(img, trees, tree_pal)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## A settlement's map sprite by kind: "village" (two cottages), "town" (tower and houses),
## "city" (walls, towers, many roofs) or "castle" (a keep with the owning house's banner).
static func settlement_texture(kind: String, banner: Color = Color("c23b2b"), banner_charge: Color = Color("e8c95a")) -> Texture2D:
	var key := "settlement|%s|%s|%s" % [kind, banner.to_html(false), banner_charge.to_html(false)]
	if _cache.has(key):
		return _cache[key]
	var pal := {
		"r": Color("a8432f"), "R": Color("7a2f22"), "w": Color("e2d3b0"), "W": Color("b9a682"),
		"d": Color("5a3a22"), "s": Color("9c968a"), "S": Color("77726a"),
		"b": Color("3e5f8f"), "B": Color("2c456a"), "f": banner,
	}
	var img: Image
	match kind:
		"village":
			img = Image.create_empty(16, 10, false, Image.FORMAT_RGBA8)
			img.fill(Color(0, 0, 0, 0))
			_stamp(img, HOUSE, pal, Vector2i(0, 3))
			_stamp(img, HOUSE, pal, Vector2i(8, 1))
		"city":
			img = Image.create_empty(30, 20, false, Image.FORMAT_RGBA8)
			img.fill(Color(0, 0, 0, 0))
			_stamp(img, HOUSE, pal, Vector2i(5, 6))
			_stamp(img, HOUSE, pal, Vector2i(17, 5))
			_stamp(img, TOWER, pal, Vector2i(12, 0))
			_stamp(img, HOUSE, pal, Vector2i(10, 8))
			# Town wall with crenellations, a gate and two corner towers.
			img.fill_rect(Rect2i(0, 14, 30, 6), pal["s"])
			img.fill_rect(Rect2i(0, 18, 30, 2), pal["S"])
			for x in range(0, 30, 2):
				img.set_pixel(x, 13, pal["s"])
			img.fill_rect(Rect2i(13, 16, 4, 4), pal["d"])
			for tx in [0, 25]:
				img.fill_rect(Rect2i(tx, 9, 5, 11), pal["s"])
				img.fill_rect(Rect2i(tx + 3, 9, 2, 11), pal["S"])
				img.fill_rect(Rect2i(tx, 7, 5, 2), pal["b"])
				img.set_pixel(tx + 2, 6, pal["b"])
		"castle":
			img = Image.create_empty(24, 22, false, Image.FORMAT_RGBA8)
			img.fill(Color(0, 0, 0, 0))
			# Keep, two flanking towers, crenellations, gate, and the house banner on a pole.
			img.fill_rect(Rect2i(6, 7, 12, 15), pal["s"])
			img.fill_rect(Rect2i(14, 7, 4, 15), pal["S"])
			for x in range(6, 18, 2):
				img.set_pixel(x, 6, pal["s"])
			for tx in [1, 18]:
				img.fill_rect(Rect2i(tx, 10, 5, 12), pal["s"])
				img.fill_rect(Rect2i(tx + 3, 10, 2, 12), pal["S"])
				for x in range(tx, tx + 5, 2):
					img.set_pixel(x, 9, pal["s"])
			img.fill_rect(Rect2i(10, 16, 4, 6), pal["d"])
			img.set_pixel(9, 11, pal["d"])
			img.set_pixel(14, 11, pal["d"])
			img.fill_rect(Rect2i(11, 0, 1, 6), pal["d"])
			img.fill_rect(Rect2i(12, 0, 5, 3), banner)
			img.set_pixel(14, 1, banner_charge)
			img.set_pixel(12, 3, banner)
		_:
			img = Image.create_empty(20, 14, false, Image.FORMAT_RGBA8)
			img.fill(Color(0, 0, 0, 0))
			_stamp(img, TOWER, pal, Vector2i(8, 0))
			_stamp(img, HOUSE, pal, Vector2i(1, 5))
			_stamp(img, HOUSE, pal, Vector2i(12, 6))
	_add_outline(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Heraldic charges, 5x5 (see NobleHouse.SIGILS).
const SIGIL_DRAWINGS := {
	"lion": [".XX..", "XXXX.", "..XXX", ".XXX.", "X.X.X"],
	"eagle": ["X.X.X", "XXXXX", ".XXX.", "..X..", ".X.X."],
	"tower": ["X.X.X", "XXXXX", ".XXX.", ".X.X.", ".XXX."],
	"boar": ["X....", ".XXX.", "XXXXX", "XXXX.", ".X.X."],
	"stag": ["X...X", ".X.X.", "..X..", ".XXX.", ".X.X."],
	"wolf": ["X..X.", "XXXX.", ".XXXX", "..XX.", ".X.X."],
	"ship": ["..X..", ".XXX.", "..X..", "XXXXX", ".XXX."],
	"crown": ["X.X.X", "XXXXX", "X.X.X", "XXXXX", "....."],
}


## A noble house's banner (9x12, swallowtailed) with its sigil.
static func banner_texture(sigil: String, field: Color, charge: Color) -> Texture2D:
	var key := "banner|%s|%s|%s" % [sigil, field.to_html(false), charge.to_html(false)]
	if _cache.has(key):
		return _cache[key]
	var img := Image.create_empty(9, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	img.fill_rect(Rect2i(0, 0, 9, 10), field)
	for x in [0, 1, 2, 6, 7, 8]:
		img.set_pixel(x, 10, field)
	for x in [0, 1, 7, 8]:
		img.set_pixel(x, 11, field)
	var drawing: Array = SIGIL_DRAWINGS.get(sigil, SIGIL_DRAWINGS["lion"])
	for y in drawing.size():
		var row: String = drawing[y]
		for x in row.length():
			if row[x] == "X":
				img.set_pixel(2 + x, 2 + y, charge)
	_add_outline_grown(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Outline for a drawing that fills its whole canvas: grows the canvas by one pixel on every side first.
static func _add_outline_grown(img: Image) -> void:
	var big := Image.create_empty(img.get_width() + 2, img.get_height() + 2, false, Image.FORMAT_RGBA8)
	big.fill(Color(0, 0, 0, 0))
	big.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(1, 1))
	_add_outline(big)
	img.copy_from(big)


## Town sprite (tower and little houses), 20x14.
# ---------------------------------------------------------------- lairs (placeholders until the world art pass)

const LAIR_DRAWINGS := {
	"bandit_camp": [
		"................",
		"................",
		"....w...........",
		"...tTt..........",
		"..ttTTt.........",
		".ttTdTTt........",
		"ttTddTTTt.......",
		"tTTddTTTTt...f..",
		"TTTddTTTTTt.fFf.",
		"...........wWWw.",
	],
	"orc_warcamp": [
		"..........kr....",
		"..........krr...",
		"..........krrr..",
		"..........k.....",
		".w...w...wk..w..",
		".w...w...wk..w..",
		"wWw.wWw.wWw.wWw.",
		"wWw.wWw.wWw.wWw.",
		"wWwwwWwwwWwwwWww",
		"wWwwwWwwwWwwwWww",
		"WWWWWWWWWWWWWWWW",
	],
	"goblin_den": [
		"...........y....",
		"......sss..yy...",
		"....ssssss.y....",
		"...sssSssssy....",
		"..ssSsddsSss....",
		".sssSdddddSss...",
		".ssSdddddddSs...",
		"sssSdddddddSss..",
		"SSSSdddddddSSSS.",
	],
	"undead_barrow": [
		"................",
		"......s.........",
		".....gsggg......",
		"...gggsggggg....",
		"..ggggsssssggg..",
		".gggggsdddsgggg.",
		".ggggSsdddsSggg.",
		"gggggSsdddsSgggg",
		"GGGGGSSdddSSGGGG",
	],
	"wolf_den": [
		"................",
		".....ssss.......",
		"...sssssss......",
		"..ssSssssss.....",
		".ssSdddSsss.....",
		"sssddddddSss....",
		"ssSddddddSsss...",
		"SSSddddddSSSS...",
		"..b.bb..b..b....",
	],
	"spider_nest": [
		"x.......x......x",
		".x......x.....x.",
		"..x.....x....x..",
		"...xxxxxxxxxxx..",
		"...x....x....x..",
		"xxxx...kkk...xxx",
		"...x..kkkkk..x..",
		"...x...kkk...x..",
		"...xxxxxxxxxxx..",
		"..x.....x....x..",
		".x......x.....x.",
	],
	# Step 29: the gold ants' hill, a mound of pale sand with a dark mouth and gold glinting in the spoil.
	"ant_hill": [
		"................",
		"......aaa.......",
		".....aaoaa......",
		"....aaaaaaa.....",
		"...aaAddAaoa....",
		"..aaoAdddAaaa...",
		".aaaaAdddAaaaa..",
		"aoaAAAAAAAAaaoa.",
		"AAAAAAAAAAAAAAAA",
	],
}
const LAIR_PALETTE := {
	"t": Color("a87a4a"), "T": Color("7a5530"), "r": Color("b03a2a"), "f": Color("f0b030"), "F": Color("e05a20"),
	"w": Color("8a5a32"), "W": Color("5e3c22"), "g": Color("5f8f40"), "G": Color("3f6a30"), "s": Color("8a8a86"),
	"S": Color("5e5e5c"), "d": Color("1b1420"), "b": Color("e8e0c8"), "x": Color("e8e8f0"), "k": Color("2a2228"),
	"y": Color("b8c040"), "a": Color("d2ad66"), "A": Color("9c7a3e"), "o": Color("f2cf4a"),
}


## A lair's icon on the world map (16 pixels wide, drawn at 2x).
static func lair_texture(kind: String) -> Texture2D:
	var key := "lair|" + kind
	if _cache.has(key):
		return _cache[key]
	var rows: Array = LAIR_DRAWINGS.get(kind, LAIR_DRAWINGS["bandit_camp"])
	var img := _draw_layers([rows], LAIR_PALETTE, Vector2i(16, rows.size() + 1))
	_add_outline(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Step 32a: what stands around a settlement and makes a ware, one drawing per ware (docs/trade.md), until their pixel art.
const ATTACHMENT_DRAWINGS := {
	"grain": [
		"..........WW....",
		".........WttW...",
		"........WttttW..",
		"..y..y..wtddtw..",
		".yYy.yY.wtddtw..",
		"yYgyYgyYgyYgyYgy",
		"gyYgyYgyYgyYgyYg",
		"YgyYgyYgyYgyYgyY",
		".GYgyYgyYgyYgG..",
	],
	"meat": [
		"................",
		".....bb.........",
		"..bbbbbb........",
		"..bwbbb....rrr..",
		"..b...b.rrrrr...",
		"w..w..w.rkrrrw..",
		"WwwWwwWwrwwwrWww",
		"W..W..W..W..W..W",
	],
	"fish": [
		"..w.w.w.w.w.....",
		"..WWWWWWWWW.....",
		"..c.c.c.c.c.....",
		"..c.c.c.c.c.....",
		"..W.......W.w...",
		"..W.......W.w...",
		"......wwwwwwwww.",
		".......WWWWWWW..",
	],
	"herbs": [
		"................",
		"..g...g...g.....",
		".gvg.grg.gyg....",
		"..g...g...g.....",
		"..G.g.G.g.G.g...",
		"...gyg.gvg.grg..",
		"w.wgw.w.g.w.gw.w",
		"WwWwWwWwWwWwWwWw",
	],
	"cloth": [
		".......xx.......",
		"..W...xxxx...W..",
		"..WWWWWWWWWWWW..",
		"..WbbWrrrWccWW..",
		"..WbbWrrrWccW...",
		"..WbbWrrrWccW...",
		"..WbbWrrr.ccW...",
		"..W...rrr...W...",
	],
	"hides": [
		"..W....W.W....W.",
		"..WWWWWW.WWWWWW.",
		"..WtttTW.WTttTW.",
		"..WttttW.WttttW.",
		"..WTtttW.WttTtW.",
		"..WtTttW.WtttTW.",
		"..WWWWWW.WWWWWW.",
		"..W....W.W....W.",
	],
	"timber": [
		"............kk..",
		"......w....kSS..",
		".....wow..wSS...",
		"....wwwww.w.....",
		"...wowowow......",
		"..wwwwwwwww.....",
		".wowowowowow....",
		".WWWWWWWWWWW....",
	],
	"iron": [
		".......s........",
		".....sssss......",
		"....ssSSsss.....",
		"...ssWWWWsss....",
		"..ssSWddWSsss...",
		".sssSWddWSSsss..",
		"ssSSSWddWSSSsss.",
		"SSSSSWddWkkSSSSS",
	],
}
const ATTACHMENT_PALETTE := {
	"y": Color("b39a55"), "Y": Color("8a7238"), "b": Color("8a6a4a"), "w": Color("9a6a3c"), "W": Color("5e3c22"),
	"r": Color("a8503c"), "k": Color("3a2c28"), "c": Color("9fb4be"), "g": Color("66794a"), "G": Color("44573a"),
	"v": Color("7f6a98"), "x": Color("e4dcc8"), "t": Color("b98a5a"), "T": Color("8e643c"), "o": Color("d8b080"),
	"s": Color("8f8a82"), "S": Color("625d58"), "d": Color("1b1420"),
}


## Step 32b: a merchant's cart on the map, facing right, at two screen pixels a pixel.
const CART_DRAWING := [
	"..xxxxxxx.............",
	".xXxxXxxXx............",
	".xXxxXxxXx.......kb...",
	".xXxxXxxXx......kbbb..",
	".wwwwwwwwwWWWWbbbbb.b.",
	".wWwWwWwWw....bbbbb...",
	"..kkk.kkk.....bbbbb...",
	".kWoWkWoWk....b.b.b...",
	"..kkk.kkk.....b.b.b...",
]


## Step 32c: over an attachment in trouble: smoke, or the red flag of those who hold it.
const TROUBLE_DRAWINGS := {
	"smoke": [
		"....ss....",
		"..sSSs....",
		"...sSSSs..",
		"....sSSs..",
		"..sSSs....",
		"...sSs....",
		"....rR....",
	],
	"flag": [
		"wrrrrr..",
		"wrRrRrr.",
		"wrrrrr..",
		"wRR.....",
		"w.......",
		"w.......",
		"w.......",
	],
}


static func trouble_texture(what: String) -> Texture2D:
	var key := "trouble|" + what
	if _cache.has(key):
		return _cache[key]
	var rows: Array = TROUBLE_DRAWINGS[what]
	var palette := {"s": Color("8d8780"), "S": Color("5d5853"), "r": Color("c2412e"), "R": Color("e08a35") if what == "smoke" else Color("8a2a20"), "w": Color("8a5a32")}
	var img := _draw_layers([rows], palette, Vector2i(rows[0].length(), rows.size() + 1))
	_add_outline(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func cart_texture() -> Texture2D:
	if _cache.has("trade_cart"):
		return _cache["trade_cart"]
	var palette := ATTACHMENT_PALETTE.duplicate()
	palette["X"] = Color("b9ae92")
	var img := _draw_layers([CART_DRAWING], palette, Vector2i(22, CART_DRAWING.size() + 1))
	_add_outline(img)
	img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
	var tex := ImageTexture.create_from_image(img)
	_cache["trade_cart"] = tex
	return tex


static func attachment_texture(ware: String) -> Texture2D:
	var key := "attachment|" + ware
	if _cache.has(key):
		return _cache[key]
	var rows: Array = ATTACHMENT_DRAWINGS.get(ware, ATTACHMENT_DRAWINGS["grain"])
	var img := _draw_layers([rows], ATTACHMENT_PALETTE, Vector2i(16, rows.size() + 1))
	_add_outline(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func town_texture() -> Texture2D:
	var key := "town"
	if _cache.has(key):
		return _cache[key]
	var pal := {
		"r": Color("a8432f"), "R": Color("7a2f22"), "w": Color("e2d3b0"), "W": Color("b9a682"),
		"d": Color("5a3a22"), "s": Color("9c968a"), "S": Color("77726a"),
		"b": Color("3e5f8f"), "B": Color("2c456a"), "f": Color("c23b2b"),
	}
	var img := Image.create_empty(20, 14, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_stamp(img, TOWER, pal, Vector2i(8, 0))
	_stamp(img, HOUSE, pal, Vector2i(1, 5))
	_stamp(img, HOUSE, pal, Vector2i(12, 6))
	_add_outline(img)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Draws a letter drawing into "img" starting at "offset" (no outline).
static func _stamp(img: Image, rows: Array, palette: Dictionary, offset: Vector2i) -> void:
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var ch: String = row[x]
			var px := offset.x + x
			var py := offset.y + y
			if ch == "." or not palette.has(ch):
				continue
			if px >= 0 and py >= 0 and px < img.get_width() and py < img.get_height():
				img.set_pixel(px, py, palette[ch])


## Draws several drawings on a layer of their own, outlines it and pastes it over "img".
static func _overlay(img: Image, stamps: Array, palette: Dictionary) -> void:
	var layer := Image.create_empty(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	layer.fill(Color(0, 0, 0, 0))
	for s in stamps:
		_stamp(layer, s[0], palette, s[1])
	_add_outline(layer)
	img.blend_rect(layer, Rect2i(0, 0, img.get_width(), img.get_height()), Vector2i.ZERO)


static func _character_palette() -> Dictionary:
	return {
		"s": Color("e8b796"), "k": Color("c48a6a"), "e": Color("2a1d2e"),
		"h": Color("5a3a22"), "b": Color("6b4528"), "y": Color("d8a83a"),
		"p": Color("54483f"), "P": Color("3f352e"), "f": Color("3d2a20"),
		"m": Color("a8b0b8"), "M": Color("6f7882"), "l": Color("e4ecf0"),
		"w": Color("8a5a32"), "W": Color("5e3c22"), "x": Color("e0d8c0"),
		"d": Color("8a6038"), "D": Color("5e4026"),
		"r": Color("b02e2e"),
		"c": Color("3d6aa3"), "C": Color("2a4a75"),
		"u": Color("4d6b3b"), "U": Color("35492a"),
	}


## An item's icon (for the market and the company screen).
## Armor and helmets are shown worn by a figure in gray clothing.
static func item_texture(id: String) -> Texture2D:
	var key := "item|" + id
	if _cache.has(key):
		return _cache[key]
	# The PixelLab art the figures wear, where there is some.
	var art := Paperdoll.item_icon(id)
	if art != null:
		_cache[key] = ImageTexture.create_from_image(art)
		return _cache[key]
	if GameData.item_slot(id) == "accessory":
		# Without its icon (step 8d; Pixel Engine drew the three of 2026-12-13): a small drawn picture.
		_cache[key] = ImageTexture.create_from_image(accessory_image(str(GameData.item(id).get("look", ""))))
		return _cache[key]
	if GameData.item_slot(id) == "hands":  # step 33e: gloves and gauntlets, drawn until 33f's art
		_cache[key] = ImageTexture.create_from_image(glove_image(str(GameData.item(id).get("look", ""))))
		return _cache[key]
	if GameData.item_slot(id) == "usable":  # step 23h-2: a quiver or a bolt case, drawn until it has art
		if GameData.is_flask(id):  # step 42c
			_cache[key] = ImageTexture.create_from_image(flask_image(str(GameData.item(id).get("look", ""))))
			return _cache[key]
		_cache[key] = ImageTexture.create_from_image(quiver_image(str(GameData.item(id).get("look", "")), int(GameData.item(id).get("shots", 0)) > 12))
		return _cache[key]
	var pal := _character_palette()
	pal["c"] = Color("8a8274")
	pal["C"] = Color("666056")
	pal["u"] = Color("7a6244")
	pal["U"] = Color("54432e")
	var layers: Array = []
	var region := Rect2i()
	match GameData.item_slot(id):
		"right_hand":
			layers = [WEAPON_SPRITES.get(GameData.item(id).get("sprite", ""), SWORD)]
		"chest":
			layers = [BODY]
			if BODY_ARMOR_SPRITES.has(id):
				layers.append(BODY_ARMOR_SPRITES[id])
			region = Rect2i(3, 8, 10, 8)
		"head":
			layers = [BODY]
			match GameData.item(id).get("look", ""):
				"helmet":
					layers.append(HELMET)
				"closed_helmet", "great_helm":
					layers.append(CLOSED_HELMET)
				"hood":
					layers.append(HOOD)
			region = Rect2i(4, 1, 8, 9)
		"left_hand":
			# Loose shield: the colored face takes the market's neutral color.
			layers = [SHIELD_SPRITES.get(GameData.item(id).get("look", ""), ROUND_SHIELD)]
	var img := _compose_image(layers, pal, Vector2i(16, 20))
	if region.size == Vector2i.ZERO:
		region = img.get_used_rect()
	var tex := ImageTexture.create_from_image(img.get_region(region))
	_cache[key] = tex
	return tex


## Step 33e: a glove's icon until it has art, 13x13, a right glove seen from the back, fingers up, thumb on the left:
## "leather" (brown), "riveted" (brown with iron studs), "mail" (grey rings), "plate" (bright steel plates) or "gilded"
## (steel with gold). Dark outline, lit from the upper left, like the accessories.
static func glove_image(look: String) -> Image:
	var img := Image.create(13, 13, false, Image.FORMAT_RGBA8)
	var outline := Color("1c1512")
	var base: Color = {"leather": Color("7a5232"), "riveted": Color("6e4a2c"), "mail": Color("8e9098"),
		"plate": Color("c4c8d0"), "gilded": Color("c8ccd4")}.get(look, Color("7a5232"))
	var shade := base.darkened(0.3)
	# The hand: four fingers (columns 4-10, rows 1-6), the back of the hand (rows 6-9), the cuff (rows 9-12), the thumb
	# (columns 1-3, rows 5-8).
	var fill := {}
	for x in range(4, 11):
		for y in range(1, 7):
			if x % 2 == 0 or y >= 3:  # the gaps between the fingers' tips
				fill[Vector2i(x, y)] = true
	for x in range(4, 11):
		for y in range(6, 10):
			fill[Vector2i(x, y)] = true
	for x in range(3, 12):
		for y in range(9, 12):
			fill[Vector2i(x, y)] = true
	for x in range(1, 4):
		for y in range(5, 9):
			if not (x == 1 and y == 8):
				fill[Vector2i(x, y)] = true
	for p in fill:
		var lit: bool = p.x + p.y < 12
		var c: Color = base if lit else shade
		match look:
			"riveted":
				if p.y in [7, 8] and p.x in [5, 7, 9]:
					c = Color("b8bcc4")  # the studs
			"mail":
				if (p.x + p.y) % 2 == 0 and p.y < 9:
					c = c.darkened(0.25)  # the rings
				if p.y >= 9:
					c = Color("6a4a30")  # a leather cuff
			"plate", "gilded":
				if p.y in [3, 6, 9]:
					c = c.darkened(0.35)  # the plates' edges
				if look == "gilded" and (p.y == 10 or p.y == 6):
					c = Color("d8b040")  # the gold bands
		img.set_pixelv(p, c)
	for p in fill:  # the outline around the shape
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q: Vector2i = p + d
			if q.x >= 0 and q.y >= 0 and q.x < 13 and q.y < 13 and not fill.has(q):
				img.set_pixelv(q, outline)
	return img


## An accessory's icon until it has art, 13x13: "ring" (a silver band with a stone), "amulet" (a bone tooth on
## a cord) or "medallion" (a bronze disc on a cord). Dark outline, lit from the upper left, like the shields.
static func accessory_image(look: String) -> Image:
	var img := Image.create(13, 13, false, Image.FORMAT_RGBA8)
	var outline := Color("1c1512")
	var cord := Color("5a3a22")
	match look:
		"ring":
			var centre := Vector2(6, 7)
			for y in 13:
				for x in 13:
					var d := Vector2(x, y).distance_to(centre)
					if d <= 4.6 and d >= 2.2:
						img.set_pixel(x, y, outline if d > 3.9 or d < 2.8 else (Color("d8dae0") if x + y < 13 else Color("8e9098")))
			for p in [Vector2i(5, 1), Vector2i(6, 1), Vector2i(7, 1), Vector2i(5, 2), Vector2i(7, 2)]:
				img.set_pixelv(p, outline)
			img.set_pixel(6, 2, Color("4aa0c8"))  # the stone
		"amulet", "medallion":
			for i in 6:  # the cord, a V from the top corners
				img.set_pixel(1 + i, i, cord)
				img.set_pixel(11 - i, i, cord)
			if look == "amulet":
				var tooth := [Vector2i(6, 6), Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7), Vector2i(5, 8), Vector2i(6, 8),
					Vector2i(7, 8), Vector2i(5, 9), Vector2i(6, 9), Vector2i(6, 10), Vector2i(6, 11)]
				for p in tooth:
					img.set_pixelv(p, Color("e8e0c8") if p.x <= 6 else Color("b8ae94"))
				for p in [Vector2i(5, 6), Vector2i(7, 6), Vector2i(4, 7), Vector2i(8, 7), Vector2i(4, 8), Vector2i(8, 8),
						Vector2i(4, 9), Vector2i(7, 9), Vector2i(5, 10), Vector2i(7, 10), Vector2i(5, 11), Vector2i(7, 11), Vector2i(6, 12)]:
					img.set_pixelv(p, outline)
			else:
				var centre := Vector2(6, 9)
				for y in range(5, 13):
					for x in 13:
						var d := Vector2(x, y).distance_to(centre)
						if d <= 3.6:
							var light := (centre.x - x + centre.y - y) / 6.0
							img.set_pixel(x, y, outline if d > 2.8 else Color("b07a3a").lightened(clampf(light, 0.0, 1.0) * 0.4).darkened(clampf(-light, 0.0, 1.0) * 0.35))
				img.set_pixel(6, 9, Color("6e4a22"))
	return img


## Step 23h-2: a quiver's icon until it has art, 13x13: "quiver" (a leather tube, fletchings out of the top) or
## "bolt_case" (a square case, bolt heads out of the top); "great": fuller, with a brass band. Dark outline, lit from the
## upper left, like the accessories.
static func quiver_image(look: String, great := false) -> Image:
	return _quiver_image(look, great)


## Step 42c: an alchemist's flask until it has art, 13x13: a flat green bottle with a rag ("oil"), a clay pot with grey smoke at its mouth ("smoke") or a lit
## wick ("fire"), a horn with a waxed lid ("salts"). Rows of letters: "." nothing, "o" the outline, the rest each picture's own colours.
const FLASKS := {
	"oil": [{"a": "e8dcc0", "b": "b8a888", "g": "5f9a3a", "G": "3d6b26", "l": "a8d868"},
		["....ooooo....", "....oaabo....", "...oaabbbo...", "....oobo.....", "....oGGo.....", "...ooggoo....", "..olgggGGo...", ".olggggggGo..", ".olggggggGo..", ".ogggggggGo..", ".oggggggGGo..", "..oGGGGGGo...", "...oooooo...."]],
	"smoke": [{"s": "c8c4bc", "S": "8e8a84", "c": "a8683c", "C": "7a4626", "l": "cc8c5a"},
		["..sSs..sS....", ".sSSssSSSs...", "..sS.sSs.....", "....oooo.....", "....oCCo.....", "...olccCo....", "..olcccccCo..", ".olccccccCCo.", ".olccccccCCo.", ".occcccccCCo.", "..occccCCCo..", "...oCCCCCo...", "....ooooo...."]],
	"fire": [{"y": "ffe88a", "r": "f08a28", "R": "c8401c", "c": "8a4a2c", "C": "5e2e1a", "l": "b87048"},
		["......y......", ".....yrR.....", ".....rrR.....", "......R......", "....ooooo....", "...oClcCCo...", "..olcccccCo..", ".olccccccCCo.", ".orrRRrrRRro.", ".olccccccCCo.", "..occccCCCo..", "...oCCCCCo...", "....ooooo...."]],
	"salts": [{"w": "f4f2ea", "W": "c8d4dc", "h": "c8a870", "H": "8e6e3e", "l": "e8d0a0", "r": "b03a2c"},
		["..w..W.......", "...Ww........", "..ooooooo....", ".orrrrrrro...", ".olhhhhhHo...", ".olhhhhhHo...", "..olhhhhHo...", "..olhhhhHo...", "...olhhhHo...", "....olhhHo...", ".....olhHoo..", "......oohHo..", "........ooo.."]],
}


static func flask_image(look: String) -> Image:
	var img := Image.create(13, 13, false, Image.FORMAT_RGBA8)
	var drawn: Array = FLASKS.get(look, FLASKS["oil"])
	for y in 13:
		for x in 13:
			var mark: String = drawn[1][y][x]
			if mark != ".":
				img.set_pixel(x, y, Color("1c1512") if mark == "o" else Color(str(drawn[0][mark])))
	return img


static func _quiver_image(look: String, great: bool) -> Image:
	var img := Image.create(13, 13, false, Image.FORMAT_RGBA8)
	var outline := Color("1c1512")
	var leather := Color("7a4e2c")
	var dark := Color("54331c")
	var band := Color("c09a48") if great else Color("3a2a1c")
	if look == "bolt_case":
		for y in range(4, 13):  # the case
			for x in range(2, 11):
				var edge := x == 2 or x == 10 or y == 4 or y == 12
				img.set_pixel(x, y, outline if edge else (Color("6a5a4a") if x < 6 else Color("4a3e34")))
		for x in range(3, 10):
			img.set_pixel(x, 7, band)
		var heads := [3, 5, 7, 9] if great else [4, 6, 8]
		for x in heads:  # square bolt heads
			img.set_pixel(x, 3, Color("9aa0a8"))
			img.set_pixel(x, 2, outline)
		return img
	var shafts := [4, 6, 8] if great else [5, 7]
	for x in shafts:  # the arrows out of the mouth: red and white fletchings over a shaft
		img.set_pixel(x, 0, Color("c8402c"))
		img.set_pixel(x, 1, Color("e8e0c8"))
		img.set_pixel(x, 2, Color("c8402c"))
		img.set_pixel(x, 3, Color("a07a4a"))
	for y in range(4, 13):  # the tube, upright
		for x in range(3, 10):
			var edge := x == 3 or x == 9 or y == 12
			var fill := Color("a8744a") if x <= 5 else (leather if x <= 7 else dark)
			img.set_pixel(x, y, outline if edge else fill)
	for x in range(3, 10):  # the rim and a band
		img.set_pixel(x, 4, outline)
		if x > 3 and x < 9:
			img.set_pixel(x, 8, band if great else Color("4a2e18"))
	return img


## Draws the layers (bottom to top) and applies the outline.
static func _compose(layers: Array, palette: Dictionary, size: Vector2i) -> ImageTexture:
	return ImageTexture.create_from_image(_compose_image(layers, palette, size))


static func _compose_image(layers: Array, palette: Dictionary, size: Vector2i) -> Image:
	var img := _draw_layers(layers, palette, size)
	_add_outline(img)
	return img


## Draws the layers (bottom to top), without outline. Each layer is a list of
## rows or {"rows": rows, "offset": Vector2i} (see _at()).
static func _draw_layers(layers: Array, palette: Dictionary, size: Vector2i) -> Image:
	var img := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for layer in layers:
		var rows: Array
		var off := Vector2i.ZERO
		if layer is Dictionary:
			rows = layer["rows"]
			off = layer["offset"]
		else:
			rows = layer
		for y in rows.size():
			var row: String = rows[y]
			var py: int = y + off.y
			if py < 0 or py >= size.y:
				continue
			for x in row.length():
				var ch: String = row[x]
				var px: int = x + off.x
				if ch != "." and palette.has(ch) and px >= 0 and px < size.x:
					img.set_pixel(px, py, palette[ch])
	return img


## Paints dark every transparent pixel next to a drawn pixel.
static func _add_outline(img: Image) -> void:
	var outline := Color("1b1420")
	var src: Image = img.duplicate()
	var w := img.get_width()
	var h := img.get_height()
	for y in h:
		for x in w:
			if src.get_pixel(x, y).a > 0.0:
				continue
			for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nx: int = x + d.x
				var ny: int = y + d.y
				if nx >= 0 and ny >= 0 and nx < w and ny < h and src.get_pixel(nx, ny).a > 0.0:
					img.set_pixel(x, y, outline)
					break


static func _speckle(img: Image, rng: RandomNumberGenerator, color: Color, count: int) -> void:
	for i in count:
		img.set_pixel(rng.randi_range(0, 15), rng.randi_range(0, 15), color)
