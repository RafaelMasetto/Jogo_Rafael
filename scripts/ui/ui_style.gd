class_name UIStyle
extends RefCounted
## Visual style shared by the interfaces (colors, panels, buttons, labels).

## The smallest canvas the interface is laid out for. The real canvas is at least this big, and wider
## or taller on other screens and interface sizes (see screen_size() and DisplaySettings).
const SCREEN := Vector2(1280, 720)
## The smallest gap kept between a window and the screen's edges.
const MODAL_MARGIN := 8.0
## The widest a tooltip grows before its text wraps.
const TOOLTIP_MAX_WIDTH := 460.0
## Scroll bars (see make_theme): their width, and the gap between a bar and the content it scrolls.
const SCROLL_BAR_WIDTH := 12.0
const SCROLL_BAR_GAP := 6
const TEXT := Color(0.92, 0.86, 0.74)
const MUTED := Color(0.72, 0.66, 0.53)
const GOLD := Color(0.88, 0.69, 0.38)
const BAD := Color(0.85, 0.3, 0.25)
const GOOD := Color(0.55, 0.66, 0.36)
## Step 20d: lasting injuries, scars for good (their own colour, apart from the passing ones' red).
const SCAR := Color(0.74, 0.56, 0.86)
## Step 24c: the titles' face, Grenze Gotisch (a readable blackletter, chosen by the owner; SIL Open Font License,
## assets/fonts/GrenzeGotisch_OFL.txt), a variable font drawn at this weight.
const TITLE_FONT := "res://assets/fonts/GrenzeGotisch.ttf"
const TITLE_WEIGHT := 600
## Grenze Gotisch draws smaller than the body font at the same size: titles and headers take these points more.
const TITLE_FONT_BUMP := 4
const HEADER_FONT_BUMP := 3

static var _title_font: FontVariation


## The canvas as it is now: SCREEN on a 16:9 screen at full interface size, wider on an ultrawide
## screen, taller on a 16:10 one, bigger when the interface is made smaller. Lay out against this.
static func screen_size() -> Vector2:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return SCREEN
	var visible := tree.root.get_visible_rect().size
	return visible if visible.x > 0.0 and visible.y > 0.0 else SCREEN


static func make_theme() -> Theme:
	Flames.install()
	var t := Theme.new()
	t.default_font_size = 16
	# Step 24b: the oak lid of the company's war chest, iron-strapped, brass corner guards (UIFrame, painted).
	t.set_stylebox("panel", "PanelContainer", UIFrame.make(UIFrame.Kind.WINDOW))
	var boxes := _button_boxes()
	for state in boxes:
		t.set_stylebox(state, "Button", boxes[state])
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", Color(0.95, 0.89, 0.75))
	t.set_color("font_hover_color", "Button", Color(1.0, 0.95, 0.82))
	t.set_color("font_pressed_color", "Button", GOLD)
	t.set_color("font_disabled_color", "Button", Color(0.43, 0.38, 0.31))
	t.set_color("font_color", "Label", TEXT)
	t.set_color("default_color", "RichTextLabel", Color(0.85, 0.8, 0.69))
	t.set_font_size("normal_font_size", "RichTextLabel", 14)
	t.set_stylebox("panel", "TooltipPanel", UIFrame.make(UIFrame.Kind.TOOLTIP, Color(0.08, 0.06, 0.05), GOLD))
	# Rules across a window: an iron strap with a brass coin in its middle. Upright ones stay a thin brass line.
	t.set_stylebox("separator", "HSeparator", UIFrame.make(UIFrame.Kind.DIVIDER))
	t.set_constant("separation", "HSeparator", 14)
	for sep in ["VSeparator"]:
		var line := StyleBoxLine.new()
		line.color = Color(UIFrame.BRASS, 0.7)
		line.thickness = 1
		line.vertical = true
		line.grow_begin = -2.0
		line.grow_end = -2.0
		t.set_stylebox("separator", sep, line)
		t.set_constant("separation", sep, 8)
	# Bars (Health, armor, fatigue, practice) sit in a brass-rimmed trough.
	t.set_stylebox("background", "ProgressBar", bar_frame(Color(0.1, 0.075, 0.055)))
	t.set_color("font_color", "TooltipLabel", TEXT)
	# Scroll bars in the windows' wood and brass, not Godot's grey; a window's content keeps clear of its bar.
	for bar in ["VScrollBar", "HScrollBar"]:
		var track := box(Color(0.08, 0.065, 0.05), Color(0.35, 0.27, 0.19), 1)
		track.set_content_margin_all(SCROLL_BAR_WIDTH / 2.0)
		t.set_stylebox("scroll", bar, track)
		t.set_stylebox("scroll_focus", bar, track)
		var grabbers := {"grabber": Color(0.63, 0.48, 0.27), "grabber_highlight": GOLD, "grabber_pressed": Color(1.0, 0.85, 0.55)}
		for state in grabbers:
			var g := box(grabbers[state], Color(0.2, 0.15, 0.1), 1)
			g.set_content_margin_all(SCROLL_BAR_WIDTH / 2.0 - 1.0)
			t.set_stylebox(state, bar, g)
	t.set_constant("scrollbar_v_separation", "ScrollContainer", SCROLL_BAR_GAP)
	t.set_constant("scrollbar_h_separation", "ScrollContainer", SCROLL_BAR_GAP)
	return t


## The project draws with the nearest pixel (pixel art), and the canvas is scaled to the window: by a fraction on
## a 1366x768 screen or in a window smaller than 1280x720, where text drawn so loses or doubles rows and columns of
## pixels (letters looked struck through or broken). The interface draws its text smoothed instead; its pixel-art
## pictures ask for the nearest pixel themselves (portrait, item icons, banners...), so they stay sharp.
static func smooth_text(root: Control) -> void:
	root.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


static func box(bg: Color, border: Color, border_w: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_content_margin_all(10)
	return s


static func flat(color: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	return s


static func label(text: String, font_size: int = 16, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


## Step 44b: names in a line, of a company of any size: the first "most", and how many more.
static func some_names(names: Array, most := 5) -> String:
	if names.size() <= most + 1:
		return ", ".join(names)
	return Loc.t("%s and %d more") % [", ".join(names.slice(0, most)), names.size() - most]


static func wrapped_label(text: String, font_size: int = 14, color: Color = MUTED) -> Label:
	var l := label(text, font_size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


## Step 40e: marks a button that changes the campaign. Where it is not this player's to press (Requests.not_here), it is greyed out and says
## why. "kind" and "m": the request it asks for (step 40f) and the fighter it is about; none: the captain's alone. Called last, once the
## button is as it would be for whoever may press it.
static func deed(b: Button, kind := "", m: Combatant = null) -> Button:
	var why := Requests.not_here(kind, m)
	if why != "":
		b.disabled = true
		b.tooltip_text = why + ("\n" + b.tooltip_text if b.tooltip_text != "" else "")
	return b


## Button background in each state (normal, hovered, pressed, disabled): step 24b, a slab of brass-bound leather
## (painted), lit under the mouse, shaded and sunk when pressed, dim and sunk when it cannot be used.
static func _button_boxes() -> Dictionary:
	var looks := {}
	for state in ["normal", "hover", "pressed", "disabled"]:
		looks[state] = button_box(state)
	return looks


static func button_box(state: String) -> UIFrame:
	var b: UIFrame
	match state:
		"hover":
			b = UIFrame.make(UIFrame.Kind.BUTTON)
			b.tint = Color(1.25, 1.15, 1.0)
		"pressed":
			b = UIFrame.make(UIFrame.Kind.BUTTON, UIFrame.WOOD, UIFrame.BRASS, true)
			b.tint = Color(0.78, 0.72, 0.66)
		"disabled":
			b = UIFrame.make(UIFrame.Kind.BUTTON, UIFrame.WOOD, UIFrame.BRASS, true)
			b.tint = Color(0.42, 0.4, 0.38)
		_:
			b = UIFrame.make(UIFrame.Kind.BUTTON)
	return b


static func button(text: String, width: float) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 44)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return b


## Short button, for tight panels (skills, gear, stash).
static func small_button(text: String, width: float, font_size := 14) -> Button:
	var b := button(text, width)
	b.custom_minimum_size.y = 28
	b.add_theme_font_size_override("font_size", font_size)
	var boxes := _button_boxes()
	for state in boxes:
		var sb: UIFrame = boxes[state]
		# The lip's room stays: the text still sinks with the face.
		var sunk := sb.pressed
		sb.content_margin_top = 3 + (UIFrame.LIP if sunk else 0)
		sb.content_margin_bottom = 3 + (0 if sunk else UIFrame.LIP)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		b.add_theme_stylebox_override(state, sb)
	return b


## Step 24b: a window's title on its plaque (painted: an oak board with iron spear-point ends, hung by a rope).
static func title(text: String, font_size: int = 28, color: Color = GOLD) -> Label:
	# The titles' face runs small: a few points more to match the size asked for.
	return plate(label(text, font_size + TITLE_FONT_BUMP, color))


## Puts a label that is made already (a trimmed one, say) on a title plate, in the titles' face.
static func plate(l: Label) -> Label:
	l.add_theme_stylebox_override("normal", UIFrame.make(UIFrame.Kind.PLATE))
	return display(l)


## Step 24c: the titles' face (Grenze Gotisch), falling back on the game's own font for what it lacks (the flame).
static func title_font() -> Font:
	if _title_font == null:
		_title_font = FontVariation.new()
		var face: FontFile = load(TITLE_FONT)
		_title_font.base_font = face
		_title_font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): TITLE_WEIGHT}
		if ThemeDB.fallback_font != null:
			_title_font.fallbacks = [ThemeDB.fallback_font]
	return _title_font


## Writes a label in the titles' face: a window's title, a section's heading, the company's name on a bar.
static func display(l: Label) -> Label:
	l.add_theme_font_override("font", title_font())
	return l


## Step 24b: a section's heading inside a window, with an iron strap under it (painted).
static func header(text: String, font_size: int = 16, color: Color = GOLD) -> Label:
	var l := label(text, font_size + HEADER_FONT_BUMP, color)
	l.add_theme_stylebox_override("normal", UIFrame.make(UIFrame.Kind.RULE))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return display(l)


## Step 24a: the inks for words on parchment (parchment()), in place of the light colours made for the dark wood.
const INK := Color(0.2, 0.13, 0.07)
const INK_MUTED := Color(0.36, 0.27, 0.17)
const INK_GOLD := Color(0.47, 0.25, 0.05)
const INK_BAD := Color(0.56, 0.12, 0.08)
const INK_GOOD := Color(0.2, 0.36, 0.12)
## The journal's colours (Game.add_log, the battle's lines) and their inks on the page.
const INK_BBCODE := {
	"#9a8a70": "#5c4930", "#ff8a70": "#93261a", "#e0b060": "#7a4510", "#a0e0a0": "#2c5a20", "#f0e0a0": "#6b4a12",
}


## Step 24a: a page of parchment for the windows of words (an event's story, the journal); what goes on it is written
## in ink (ink()). Step 24b: a page of the quartermaster's ledger, painted: singed edges, an ale cup's ring.
static func parchment() -> PanelContainer:
	var page := PanelContainer.new()
	page.add_theme_stylebox_override("panel", UIFrame.make(UIFrame.Kind.PARCHMENT, UIFrame.PAPER))
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return page


## The ink for a colour made for the dark wood (TEXT, MUTED, GOLD, BAD, GOOD): its darker twin on parchment.
static func ink_for(color: Color) -> Color:
	for pair in [[TEXT, INK], [MUTED, INK_MUTED], [GOLD, INK_GOLD], [BAD, INK_BAD], [GOOD, INK_GOOD]]:
		if color.is_equal_approx(pair[0]):
			return pair[1]
	return INK if color.get_luminance() > 0.45 else color


## Writes a node and everything in it in ink: labels and rich text take the dark twins of their colours (buttons
## keep theirs: they stand on the page in wood).
static func ink(node: Node) -> void:
	if node is Label:
		var l := node as Label
		l.add_theme_color_override("font_color", ink_for(l.get_theme_color("font_color")))
	elif node is RichTextLabel:
		var r := node as RichTextLabel
		r.add_theme_color_override("default_color", ink_for(r.get_theme_color("default_color")))
	if node is Button:
		return
	for child in node.get_children():
		ink(child)


## A journal line's colours made for the dark wood, turned to their inks.
static func ink_bbcode(line: String) -> String:
	for light in INK_BBCODE:
		line = line.replacen("[color=%s]" % light, "[color=%s]" % INK_BBCODE[light])
	return line


## Step 24b: a bar's trough: dark oak edged in blackened iron (painted).
static func bar_frame(trough: Color) -> UIFrame:
	return UIFrame.make(UIFrame.Kind.BAR, trough, Color(0.42, 0.31, 0.17))


## A bar's fill, kept inside the trough's rim (its own clear border, 3 pixels, lets the iron show).
static func bar_fill(color: Color) -> StyleBoxFlat:
	var s := flat(color)
	s.border_color = Color(0, 0, 0, 0)
	s.set_border_width_all(3)
	return s


## Frames a bar made elsewhere: its trough in the rim, its fill inside it.
static func frame_bar(bar: Range, trough: Color, fill: Color) -> void:
	bar.add_theme_stylebox_override("background", bar_frame(trough))
	bar.add_theme_stylebox_override("fill", bar_fill(fill))


## Framed portrait of a sprite.
static func portrait(texture: Texture2D, size: Vector2) -> PanelContainer:
	var frame := PanelContainer.new()
	var b := box(Color(0.08, 0.065, 0.05), Color(0.35, 0.27, 0.19), 2)
	b.set_content_margin_all(2)
	frame.add_theme_stylebox_override("panel", b)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.texture = PixelArt.bust(texture)  # (a centaur's rider and forehand, not the whole horse made small)
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST  # pixel art, sharp (the interface's text is smoothed)
	tr.custom_minimum_size = size
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(tr)
	return frame


static func hp_bar(hp: int, max_hp: int, min_size: Vector2) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size = min_size
	bar.max_value = max_hp
	bar.value = hp
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame_bar(bar, Color(0.23, 0.1, 0.09), GameData.hp_color(float(hp) / float(maxi(1, max_hp))))
	return bar


## Tooltip panel that follows the mouse (does not block clicks).
static func tooltip_panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel", UIFrame.make(UIFrame.Kind.TOOLTIP, Color(0.08, 0.06, 0.05, 0.96), GOLD))
	p.visible = false
	return p


## Sets a tooltip's text: on one line when it is short, wrapped at TOOLTIP_MAX_WIDTH when a line
## would be longer, so a tooltip never runs off the screen.
static func set_tooltip_text(l: Label, text: String) -> void:
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.custom_minimum_size.x = 0
	var font := l.get_theme_font("font")
	var font_size := l.get_theme_font_size("font_size")
	for line in text.split("\n"):
		if font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > TOOLTIP_MAX_WIDTH:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size.x = TOOLTIP_MAX_WIDTH
			# Break the lines at that width now, then take the height they need: otherwise the
			# height comes from the label's old width, and the tooltip runs off the screen.
			l.size.x = TOOLTIP_MAX_WIDTH
			l.update_minimum_size()  # drops the cached height, measured at the old width
			l.reset_size()
			return


## Step 21a: wrapped text whose terms (Glossary) explain themselves on hover, for a line made in code ("Glory: +2").
static func term_text(text: String, font_size: int = 14, color: Color = TEXT) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_PASS
	r.add_theme_font_size_override("normal_font_size", font_size)
	r.add_theme_color_override("default_color", color)
	r.text = Glossary.linked(text.replace("[", "[lb]"))
	return r


## A one-line label that never widens its container: a text too long for the room it gets ends
## in "...", and the whole text shows as its tooltip.
static func trimmed_label(text: String, font_size: int = 14, color: Color = TEXT) -> Label:
	var l := label(text, font_size, color)
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.custom_minimum_size.x = 10
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.tooltip_text = text
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	return l


## Removes and frees all children of a node (safe even inside a button signal).
static func clear_children(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()


## A person's traits as a row of words, each in its colour (green good, red bad, grey-blue neutral) with what it
## does on hover; it wraps when it runs out of room. "prefix": a first word in the muted colour ("Human —").
static func trait_row(c: Combatant, font_size := 13, prefix := "") -> HFlowContainer:
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 0)
	if prefix != "":
		row.add_child(label(prefix, font_size, MUTED))
	for id in c.traits:
		var word := label(GameData.trait_name(id, c.is_female()), font_size, GameData.trait_color(id))
		word.tooltip_text = GameData.trait_desc(id)
		word.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(word)
	if c.traits.is_empty():
		row.add_child(label(Loc.t("No traits."), font_size, MUTED))
	return row
