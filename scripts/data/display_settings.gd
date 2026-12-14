class_name DisplaySettings
extends RefCounted
## Window mode, window size and interface size, kept in user://settings.cfg (section "display").
##
## The game lays its interface out on a canvas of at least 1280x720 (UIStyle.SCREEN) and scales it to the
## window (stretch mode canvas_items, aspect expand): a wider or taller screen gets a bigger canvas, so more
## map, instead of black bars. The interface size shrinks the drawing (Window.content_scale_factor) so the
## canvas grows and more of the map fits; it never goes below one canvas pixel per screen pixel, where the
## text would get too small to read.

const SECTION := "display"
const MODES := ["windowed", "fullscreen"]
## Window sizes offered (those that do not fit the screen greyed out); "fit" = the largest 16:9 size that fits.
const SIZES := ["fit", "1280x720", "1366x768", "1600x900", "1920x1080", "2560x1440", "3840x2160"]
## Interface sizes offered: 1.0 fills the screen with the 1280x720 layout; smaller shows more map.
const UI_SCALES := [1.0, 0.9, 0.8, 0.7]
## Room left around the window when fitting it to the screen: the title bar and frame.
const WINDOW_FRAME_ROOM := Vector2(16, 48)

static var mode := "windowed"
static var size := "fit"
static var ui_scale := 1.0
## Set by the --window-size / --ui-scale test options: used this time only, never saved.
static var forced_size := Vector2i.ZERO
static var forced_ui_scale := 0.0


## At startup: reads the saved choices and applies them.
static func load_and_apply() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(Loc.SETTINGS_PATH) == OK:
		mode = str(cfg.get_value(SECTION, "mode", mode))
		size = str(cfg.get_value(SECTION, "size", size))
		ui_scale = float(cfg.get_value(SECTION, "ui_scale", ui_scale))
	if not MODES.has(mode):
		mode = "windowed"
	if not SIZES.has(size):
		size = "fit"
	if not UI_SCALES.has(ui_scale):
		ui_scale = 1.0
	apply()


static func save() -> void:
	var cfg := ConfigFile.new()
	cfg.load(Loc.SETTINGS_PATH)  # keeps the language and any other setting
	cfg.set_value(SECTION, "mode", mode)
	cfg.set_value(SECTION, "size", size)
	cfg.set_value(SECTION, "ui_scale", ui_scale)
	cfg.save(Loc.SETTINGS_PATH)


static func set_mode(value: String) -> void:
	mode = value
	save()
	apply()


static func set_size(value: String) -> void:
	size = value
	save()
	apply()


static func set_ui_scale(value: float) -> void:
	ui_scale = value
	save()
	apply_ui_scale()


## Puts the window in the chosen mode and size, then sets the interface size.
static func apply() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if forced_size != Vector2i.ZERO:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_size(forced_size)
	elif mode == "fullscreen":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var wanted := fit_size() if size == "fit" else parse_size(size)
		if wanted == Vector2i.ZERO or not size_fits(wanted):
			wanted = fit_size()
		_place_window(wanted)
	apply_ui_scale()


## Sets the interface size for the window as it is now (call again when the window changes size).
static func apply_ui_scale() -> void:
	var root := _root()
	if root == null or DisplayServer.get_name() == "headless":
		return
	# A test size (--ui-scale) is used as it is, even in a small window: the screenshots then show the
	# layout of a big screen, only drawn smaller.
	var factor := forced_ui_scale if forced_ui_scale > 0.0 else maxf(ui_scale, smallest_ui_scale())
	if not is_equal_approx(root.content_scale_factor, factor):
		root.content_scale_factor = factor


## The smallest interface size this window allows: below it, one canvas pixel would be drawn smaller
## than a screen pixel.
static func smallest_ui_scale() -> float:
	var window := Vector2(DisplayServer.window_get_size())
	if window.x <= 0.0 or window.y <= 0.0:
		return 1.0
	var stretch := minf(window.x / UIStyle.SCREEN.x, window.y / UIStyle.SCREEN.y)
	return minf(1.0, 1.0 / maxf(stretch, 0.01))


static func ui_scale_allowed(value: float) -> bool:
	return value >= smallest_ui_scale() - 0.001


## The largest 16:9 window that fits the free area of the screen it is on (without the taskbar, leaving
## room for the title bar).
static func fit_size() -> Vector2i:
	var room := Vector2(_free_area().size) - WINDOW_FRAME_ROOM
	var base := UIStyle.SCREEN
	var scale := minf(room.x / base.x, room.y / base.y)
	return Vector2i((base * scale).floor())


## Whether a window of this size (plus its frame) fits the free area of the screen.
static func size_fits(window: Vector2i) -> bool:
	var room := Vector2(_free_area().size) - WINDOW_FRAME_ROOM
	return window.x <= int(room.x) and window.y <= int(room.y)


## The resolution of the screen the window is on (what fullscreen plays at).
static func screen_size() -> Vector2i:
	return DisplayServer.screen_get_size(DisplayServer.window_get_current_screen())


## "1600x900" -> Vector2i(1600, 900); Vector2i.ZERO if it isn't a size.
static func parse_size(text: String) -> Vector2i:
	var parts := text.split("x")
	if parts.size() != 2 or not parts[0].is_valid_int() or not parts[1].is_valid_int():
		return Vector2i.ZERO
	return Vector2i(int(parts[0]), int(parts[1]))


static func _place_window(window: Vector2i) -> void:
	var free := _free_area()
	DisplayServer.window_set_size(window)
	# The title bar sits above the window's client area, so center a little lower.
	var pos := free.position + (free.size - window) / 2 + Vector2i(0, int(WINDOW_FRAME_ROOM.y / 3.0))
	DisplayServer.window_set_position(pos)


static func _free_area() -> Rect2i:
	return DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())


static func _root() -> Window:
	var tree := Engine.get_main_loop() as SceneTree
	return tree.root if tree != null else null
