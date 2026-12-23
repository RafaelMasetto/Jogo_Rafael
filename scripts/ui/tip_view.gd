class_name TipView
extends PanelContainer
## Step 39a: the small window of a tip (Tips): a title, two or three lines, *Got it* and *No more tips*. It only shows
## one; whoever holds it (WorldHUD, BattleHUD) opens it, says where it stands (place()) and hears when it is done with.

## "Got it", or "No more tips" (Tips.on is off by then).
signal closed

const WIDTH := 330.0
## Beside a window, in what room is left, but never narrower than this.
const NARROW := 228.0

## Moving on (a journey, another window, a blow) counts as having read a tip once it has been up this long (real seconds).
const READ_AFTER := 1.0

## The tip shown ("" = none).
var id := ""
## How long it has been up, in real seconds.
var up_for := 0.0

var _box: VBoxContainer
var _text: RichTextLabel


func _init() -> void:
	name = "TipView"
	visible = false
	add_theme_stylebox_override("panel", UIFrame.make(UIFrame.Kind.TOOLTIP, Color(0.08, 0.06, 0.05), UIStyle.GOLD))
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 6)
	add_child(_box)


func open(tip_id: String) -> void:
	id = tip_id
	up_for = 0.0
	UIStyle.clear_children(_box)
	var head := UIStyle.header(Tips.title(id), 16)
	head.name = "TipTitle"
	Tips.explain_title(head, id)
	_box.add_child(head)
	_text = UIStyle.term_text(Tips.text(id), 15)
	_text.name = "TipText"
	_text.fit_content = false  # place() gives it its height
	_box.add_child(_text)
	# One under the other: side by side they would not fit beside a window.
	var ok := UIStyle.small_button(tr("Got it  [Space]"), 0)
	ok.name = "TipOk"
	ok.tooltip_text = tr("Closes this tip: it does not come again.")
	ok.pressed.connect(got_it)
	_box.add_child(ok)
	var none := UIStyle.small_button(tr("No more tips"), 0, 13)
	none.name = "TipNone"
	none.tooltip_text = tr("Turns the tips off. Options turns them on again, or shows them all from the start.")
	none.pressed.connect(func():
		Tips.set_on(false)
		got_it())
	_box.add_child(none)
	visible = true


func got_it() -> void:
	if id == "":
		return
	Tips.mark_read(id)
	hide_tip()
	closed.emit()


## The player went on to something else: read, unless it came just now (then it comes back).
func moved_on() -> void:
	if id == "":
		return
	if up_for >= READ_AFTER:
		got_it()
	else:
		hide_tip()


## Takes it away without counting it as read.
func hide_tip() -> void:
	id = ""
	visible = false


## Gives a rich text its height at this width at once: by itself (fit_content) it takes a frame, and opens as tall as at
## no width at all.
static func fit_text(text: RichTextLabel, wide: float) -> void:
	text.fit_content = false
	text.custom_minimum_size = Vector2(wide, 0)
	text.size.x = wide
	text.custom_minimum_size.y = text.get_content_height()


## Stands with its lower left corner here, this wide (kept between NARROW and "most"), as tall as its text needs.
func place(corner: Vector2, wide: float, most := WIDTH) -> void:
	var width := clampf(wide, NARROW, most)
	if not is_equal_approx(custom_minimum_size.x, width) or _text.custom_minimum_size.y <= 0.0:
		custom_minimum_size.x = width
		var inner := width - get_theme_stylebox("panel").get_minimum_size().x
		fit_text(_text, inner)
	size = Vector2(width, 0)  # grows back to what its content needs
	position = Vector2(corner.x, maxf(UIStyle.MODAL_MARGIN, corner.y - size.y))
