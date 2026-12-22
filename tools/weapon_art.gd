extends RefCounted
## The weapons' still pictures at the figures' scale (2026-12-17), shared by tools/cut_weapon_sheet.gd (the Gemini sheets),
## tools/shrink_weapons.gd and tools/import_paperdoll.gd (the PixelLab pictures). Preloaded, not a class_name: the game
## does not need it.
##
## The scale: the human man is 45 px tall (about 1.8 m), so a pixel is about 4 cm, and a weapon is drawn about a sixth
## longer than true, to read at the board's size. The owner found the first Gemini weapons (cut at the PixelLab pictures'
## lengths) "a wee bit too huge for the characters"; the painted attack clips draw weapons at this scale already (a
## short sword swings at 23 to 29 px, a dagger at 11 to 18), so a weapon no longer changes size when it strikes.

## The game's height of each PixelLab weapon picture (assets/units/weapons/<name>.png), in pixels, outline included.
## The Gemini weapons' heights are on their cut commands (art_source/gemini/weapons_prompts.md).
const LENGTHS := {
	# Common (one-handed: a sword 27, a dagger 15, an axe or mace 21 to 24).
	"short_sword": 27, "dagger": 15, "hand_axe": 21, "cleaver": 21, "flail": 24, "club": 24, "hammer": 23,
	"spear": 46, "shortbow": 36, "crossbow": 24,
	# Two-handed.
	"greatsword": 44, "war_axe": 40, "woodcutter_axe": 38,
	# Orcs: their weapons are bigger, as they are.
	"orc_cleaver": 21, "orc_axe": 22, "orc_spiked_club": 28, "orc_horn_bow": 36, "orc_great_cleaver": 42,
	# Goblins: small.
	"goblin_shiv": 13, "goblin_spear": 40, "goblin_sickle": 15, "goblin_bow": 30,
	# The undead.
	"undead_rusted_sword": 30, "undead_bearded_axe": 26, "undead_old_spear": 48, "undead_flanged_mace": 24,
	"legion_bow": 38,
}
## The outline colour, the darkest of the world palette.
const OUTLINE_COLOUR := Color("1b1a1d")
## The opacity from which a shrunk pixel is kept whole: a little under half, so a bow's string or a thin haft keeps its
## pixels.
const HARDEN := 0.35


## The picture (cropped to its drawing) shrunk to `height` px tall, outline included, `widen` times wider than true
## (Gemini paints true, slender shapes; pixel art draws them thicker), with hard edges and a 1 px dark outline round it.
## A picture that already has an outline (PixelLab's) gets a new one: the old one is shrunk into its edge.
static func fit(img: Image, height: int, widen := 1.0, outline := true) -> Image:
	img = img.get_region(img.get_used_rect())
	var inner := height - 2 if outline else height
	var width := maxi(1, roundi(img.get_width() * inner / float(img.get_height()) * widen))
	var out := shrink(img, width, inner)
	harden(out)
	out = out.get_region(out.get_used_rect())
	return outlined(out) if outline else out


## Shrinks to w x h without the clear background darkening the edges: the colours are weighted by their opacity
## (premultiplied) while they are averaged (Lanczos, so it stays painted).
static func shrink(img: Image, w: int, h: int) -> Image:
	var pre := img.duplicate() as Image
	pre.convert(Image.FORMAT_RGBA8)
	for y in pre.get_height():
		for x in pre.get_width():
			var c := pre.get_pixel(x, y)
			pre.set_pixel(x, y, Color(c.r * c.a, c.g * c.a, c.b * c.a, c.a))
	pre.resize(w, h, Image.INTERPOLATE_LANCZOS)
	for y in h:
		for x in w:
			var c := pre.get_pixel(x, y)
			if c.a > 0.01:
				pre.set_pixel(x, y, Color(clampf(c.r / c.a, 0, 1), clampf(c.g / c.a, 0, 1), clampf(c.b / c.a, 0, 1), c.a))
	return pre


## Half-clear pixels become clear or whole, as pixel art has no soft edges.
static func harden(img: Image) -> void:
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0) if c.a >= HARDEN else Color(0, 0, 0, 0))


## The picture on a canvas 1 px bigger on every side, with a 1 px dark outline around it (every clear pixel touching an
## opaque one side by side), as the PixelLab weapons have.
static func outlined(img: Image) -> Image:
	var out := Image.create(img.get_width() + 2, img.get_height() + 2, false, Image.FORMAT_RGBA8)
	out.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ONE)
	var src := out.duplicate() as Image
	for y in out.get_height():
		for x in out.get_width():
			if src.get_pixel(x, y).a >= 0.5:
				continue
			if _opaque(src, x - 1, y) or _opaque(src, x + 1, y) or _opaque(src, x, y - 1) or _opaque(src, x, y + 1):
				out.set_pixel(x, y, OUTLINE_COLOUR)
	return out


static func _opaque(img: Image, x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height() and img.get_pixel(x, y).a >= 0.5
