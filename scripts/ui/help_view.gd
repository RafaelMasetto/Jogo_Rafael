class_name HelpView
extends VBoxContainer
## Step 39c: the Help window: every tip (Tips), by group, to read again, those not met yet too. Used on the world map (F1,
## or the pause menu) and in battle (from the key list), at the width it is given.

signal closed

const PANEL_SIZE := Vector2(760, 620)

var _wide: float
## The width the texts' heights are right for.
var _fitted := 0.0


## "with_close": its own Close button (in battle the sheet it lies on closes at a click).
func _init(wide := 700.0, with_close := true) -> void:
	_wide = wide
	add_theme_constant_override("separation", 6)
	var title := UIStyle.title(tr("Help"), 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	var intro := UIStyle.wrapped_label(tr("The tips, all of them, those you have not met yet too."), 13, UIStyle.MUTED)
	intro.custom_minimum_size.x = wide
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(intro)
	for group in Tips.GROUPS:
		add_child(UIStyle.header(Tips.group_name(group), 18))
		for id in Tips.in_group(group):
			var head := UIStyle.label(Tips.title(id), 16, UIStyle.GOLD)
			head.name = "HelpTitle_" + id
			if Glossary.TERMS.has(id):  # food, gold, goods
				head.tooltip_text = Glossary.tip(id)
				head.mouse_filter = Control.MOUSE_FILTER_PASS
			add_child(head)
			var text := UIStyle.term_text(Tips.text(id), 14)
			text.name = "HelpText_" + id
			add_child(text)
	if with_close:
		var close := UIStyle.button(tr("Close  [Esc]"), 200)
		close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		close.pressed.connect(func(): closed.emit())
		add_child(close)


func _ready() -> void:
	# Each text's height now, not a frame later: whoever holds this measures it as soon as it is in.
	_fit(_wide)
	resized.connect(func():  # given more room than it asked for: the texts may need a line less
		if size.x > _wide and not is_equal_approx(size.x, _fitted):
			_fit(size.x))


func _fit(wide: float) -> void:
	_fitted = wide
	for id in Tips.TIPS:
		var text: RichTextLabel = find_child("HelpText_" + id, false, false)
		if text != null:
			TipView.fit_text(text, wide)
			text.custom_minimum_size.x = _wide
