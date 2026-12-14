class_name OptionsView
extends VBoxContainer
## The options, used in the main menu and in the pause menu: the language, and how the game fills the
## screen (window mode, window size, interface size; see DisplaySettings).

signal language_chosen(code: String)
signal closed

## Width of the window that holds it.
const WIDTH := 520.0

var _rebuild_queued := false


func _init() -> void:
	add_theme_constant_override("separation", 8)
	_build()


func _enter_tree() -> void:
	# A new window mode or size reaches the window a moment later: show the buttons as they end up.
	if not get_tree().root.size_changed.is_connected(_queue_build):
		get_tree().root.size_changed.connect(_queue_build)


func _exit_tree() -> void:
	if get_tree().root.size_changed.is_connected(_queue_build):
		get_tree().root.size_changed.disconnect(_queue_build)


func _queue_build() -> void:
	if not _rebuild_queued:
		_rebuild_queued = true
		_build.call_deferred()


func _build() -> void:
	_rebuild_queued = false
	UIStyle.clear_children(self)
	var title := UIStyle.label(tr("Options"), 28, UIStyle.GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	add_child(_heading(tr("Language")))
	for code in Loc.LANGUAGES:
		add_child(MainMenu.language_button(code, 360, func(c): language_chosen.emit(c)))

	add_child(HSeparator.new())
	add_child(_heading(tr("Display")))
	var windowed := DisplaySettings.mode == "windowed"
	add_child(_choice_row(tr("Window"), [
		[tr("Windowed"), windowed, true, func(): DisplaySettings.set_mode("windowed")],
		[tr("Fullscreen (%s)") % _size_text(DisplaySettings.screen_size()), not windowed, true, func(): DisplaySettings.set_mode("fullscreen")],
	], 2, tr("In a window of the size below, or over the whole screen at its own size.")))

	var sizes: Array = []
	for id in DisplaySettings.SIZES:
		var text: String = tr("Fit to screen") if id == "fit" else id.replace("x", "×")
		var fits: bool = id == "fit" or DisplaySettings.size_fits(DisplaySettings.parse_size(id))
		# A size too big for this screen shows greyed out, with why (a window that big cannot fit beside the title
		# bar and the taskbar; fullscreen plays at the screen's own resolution).
		sizes.append([text, windowed and DisplaySettings.size == id, windowed and fits, func(): DisplaySettings.set_size(id),
			"" if fits else tr("Too big for a window on this screen (%s): choose Fullscreen to play at the screen's own resolution.") % _size_text(DisplaySettings.screen_size())])
	add_child(_choice_row(tr("Window size"), sizes, 4, tr("The window's size, in windowed mode; sizes too big for this screen are greyed out. Fit to screen: as big as the screen allows.")))
	if not windowed:
		add_child(_note(tr("Fullscreen uses the screen's own size.")))

	var scales: Array = []
	for value in DisplaySettings.UI_SCALES:
		var allowed := DisplaySettings.ui_scale_allowed(value)
		scales.append(["%d%%" % roundi(value * 100.0), is_equal_approx(DisplaySettings.ui_scale, value), allowed,
			func(): DisplaySettings.set_ui_scale(value)])
	add_child(_choice_row(tr("Interface size"), scales, 4, tr("A smaller interface shows more of the map, and everything is drawn smaller. Sizes that would be too small to read in this window are greyed out.")))
	add_child(_note(tr("A smaller interface shows more of the map, and everything is drawn smaller. Sizes that would be too small to read in this window are greyed out.")))

	add_child(HSeparator.new())
	add_child(_heading(tr("Battle")))
	var auto_end := BattleSettings.auto_end_turn
	add_child(_choice_row(tr("End the turn by itself when nothing is left to do"), [
		[tr("Yes"), auto_end, true, func(): BattleSettings.set_auto_end_turn(true)],
		[tr("No, wait for Space"), not auto_end, true, func(): BattleSettings.set_auto_end_turn(false)],
	], 2, tr("Yes: once a fighter can do nothing more, their turn ends by itself. No: it waits for Space (or End turn), so you can look before going on.")))
	var speeds: Array = []
	for value in BattleSettings.SPEEDS:
		speeds.append(["%d×" % int(value), is_equal_approx(BattleSettings.anim_speed, value), true,
			func(): BattleSettings.set_anim_speed(value)])
	# The hint rides in the label: the main menu's window does not scroll, and a note line would not fit at 720.
	add_child(_choice_row(tr("Animation speed (hold Space to hurry the enemies)"), speeds, 3, tr("How fast the figures move and strike in battle. Holding Space hurries the enemies' turns too.")))

	var back := UIStyle.button(tr("Back  [Esc]"), 200)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func(): closed.emit())
	add_child(back)


func _heading(text: String) -> Label:
	var l := UIStyle.label(text, 15, UIStyle.MUTED)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _note(text: String) -> Label:
	var l := UIStyle.wrapped_label(text, 13, UIStyle.MUTED)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## "1920×1080".
static func _size_text(size: Vector2i) -> String:
	return "%d×%d" % [size.x, size.y]


## A label and a grid of toggle buttons; each choice is [text, chosen, enabled, action, its own tooltip if any].
func _choice_row(text: String, choices: Array, columns: int, tip := "") -> Control:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var name := UIStyle.label(text, 14, UIStyle.TEXT)
	name.tooltip_text = tip  # step 21e: what the option does, on its name and every button
	name.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(name)
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	box.add_child(grid)
	for choice in choices:
		var b := UIStyle.small_button(choice[0], 0, 14)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
		b.set_pressed_no_signal(choice[1])
		b.disabled = not choice[2]
		b.tooltip_text = str(choice[4]) if choice.size() > 4 and str(choice[4]) != "" else tip
		var action: Callable = choice[3]
		b.pressed.connect(func():
			b.set_pressed_no_signal(true)
			if not choice[1]:
				action.call()
				_queue_build())
		grid.add_child(b)
	return box
