class_name SkillIcons
extends RefCounted
## Painted skill icons (step 14a): one per skill branch and one per battle ability, 48x48, in
## assets/ui/skill_icons/ (painted in Gemini by the owner, cut from the sheets in art_source/gemini/skill_icons/
## by tools/cut_icon_sheet.gd). A skill without a picture of its own shows its branch's, with its tier marked
## (I, II, III) at the lower right.
##
## The icons are painted, not pixel art: shown smaller than 48 px they are drawn with linear filtering.

const DIR := "res://assets/ui/skill_icons/"
const SIZE := 48
const TIER_MARKS := ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII"]  # eight tiers since step 18a
const TOOLTIP_BUTTON := preload("res://scripts/ui/icon_tooltip_button.gd")

static var _cache := {}


## The picture called `pic_name` (a branch id, or an ability id), or null if there is none.
static func picture(pic_name: String) -> Texture2D:
	if pic_name == "":
		return null
	if not _cache.has(pic_name):
		var path := DIR + pic_name + ".png"
		_cache[pic_name] = load(path) if ResourceLoader.exists(path) else _closed_eye() if pic_name == "lie_low" else null
	return _cache[pic_name]


## Step 36a: Lie low's icon should its painted one (2026-12-22, art_source/gemini/lie_low_icon_prompts.md) be missing: a closed eye over dark leaves.
static func _closed_eye() -> Texture2D:
	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.1, 0.14, 0.12))
	var light := Color(0.72, 0.86, 0.78)
	for y in SIZE:
		for x in SIZE:
			var p := Vector2(x - 23.5, y - 6.0)
			if absf(p.length() - 22.0) < 1.8 and absf(p.x) < 17.0 and p.y > 0.0:
				img.set_pixel(x, y, light)  # the lid
			for lash in [-0.62, -0.2, 0.2, 0.62]:
				var along := p.dot(Vector2(sin(lash), cos(lash)))
				if along > 22.0 and along < 31.0 and absf(p.dot(Vector2(cos(lash), -sin(lash)))) < 1.4:
					img.set_pixel(x, y, light)
			if (x * 7 + y * 5) % 23 < 5 and y > 38:
				img.set_pixel(x, y, Color(0.2, 0.32, 0.2))
	return ImageTexture.create_from_image(img)


## A branch's picture: its own, or the one it names in GameData.SKILL_BRANCHES ("icon"; step 18b: bows and crossbows, whose
## old picture showed both, borrow the Aimed shot's and Point blank's until they have their own).
static func branch_picture(branch: String) -> Texture2D:
	return picture(str(GameData.SKILL_BRANCHES.get(branch, {}).get("icon", branch)))


## A skill's own picture (the abilities have one), else its branch's.
static func skill_icon(id: String) -> Texture2D:
	var own := picture(id)
	return own if own != null else branch_picture(GameData.skill_branch(id))


## The tier to mark on a skill's icon: its tier when it borrows its branch's picture, else 0 (no mark).
static func skill_mark(id: String) -> int:
	if picture(id) != null:
		return 0
	return GameData.skill_tier(id)


## A battle action's painted picture (its "icon" in GameData.ACTIONS: the Roundhouse borrows the Wide swing's), or
## null: a plain blow has none yet (the battle shows its weapon; painted ones come with step 17f).
static func ability_icon(id: String) -> Texture2D:
	return picture(str(GameData.ACTIONS.get(id, {}).get("icon", "")))


## The icon drawn at `px` pixels, with the tier mark (0 = none). An empty box of that size when there is no
## picture, so rows stay aligned.
static func icon_rect(tex: Texture2D, px: int, tier := 0) -> Control:
	var box := Control.new()
	box.custom_minimum_size = Vector2(px, px)
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if tex == null:
		return box
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Shown at its own size: sharp; scaled: smooth (the interface itself smooths only its text).
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if px != SIZE else CanvasItem.TEXTURE_FILTER_NEAREST
	box.add_child(r)
	if tier > 0 and tier < TIER_MARKS.size():
		var mark := UIStyle.label(TIER_MARKS[tier], maxi(9, px / 4), UIStyle.GOLD)
		mark.add_theme_constant_override("outline_size", 4)
		mark.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.03))
		mark.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		mark.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		mark.grow_vertical = Control.GROW_DIRECTION_BEGIN
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(mark)
	return box


## Makes a button's tooltip show the icon beside its text (the button becomes an IconTooltipButton).
## Call it before connecting the button's signals.
static func give_tooltip_icon(b: Button, tex: Texture2D, tier := 0) -> void:
	if tex == null:
		return
	b.set_script(TOOLTIP_BUTTON)
	b.set("tip_icon", tex)
	b.set("tip_tier", tier)
