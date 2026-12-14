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
	t.set_stylebox("panel", "PanelContainer", box(Color(0.137, 0.106, 0.078), Color(0.48, 0.36, 0.2), 3))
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
	t.set_stylebox("panel", "TooltipPanel", box(Color(0.08, 0.06, 0.05), GOLD, 2))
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


static func wrapped_label(text: String, font_size: int = 14, color: Color = MUTED) -> Label:
	var l := label(text, font_size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


## Button background in each state (normal, hovered, pressed, disabled).
static func _button_boxes() -> Dictionary:
	return {
		"normal": box(Color(0.29, 0.22, 0.15), Color(0.63, 0.48, 0.27), 2),
		"hover": box(Color(0.37, 0.27, 0.19), GOLD, 2),
		"pressed": box(Color(0.2, 0.15, 0.1), GOLD, 2),
		"disabled": box(Color(0.17, 0.14, 0.11), Color(0.29, 0.24, 0.19), 2),
	}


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
		var sb: StyleBoxFlat = boxes[state]
		sb.content_margin_top = 3
		sb.content_margin_bottom = 3
		sb.content_margin_left = 8
		sb.content_margin_right = 8
		b.add_theme_stylebox_override(state, sb)
	return b


## Framed portrait of a sprite.
static func portrait(texture: Texture2D, size: Vector2) -> PanelContainer:
	var frame := PanelContainer.new()
	var b := box(Color(0.08, 0.065, 0.05), Color(0.35, 0.27, 0.19), 2)
	b.set_content_margin_all(2)
	frame.add_theme_stylebox_override("panel", b)
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tr := TextureRect.new()
	tr.texture = texture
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
	bar.add_theme_stylebox_override("background", flat(Color(0.23, 0.1, 0.09)))
	bar.add_theme_stylebox_override("fill", flat(GameData.hp_color(float(hp) / float(maxi(1, max_hp)))))
	return bar


## Tooltip panel that follows the mouse (does not block clicks).
static func tooltip_panel() -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var b := box(Color(0.08, 0.06, 0.05, 0.94), GOLD, 2)
	b.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", b)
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
