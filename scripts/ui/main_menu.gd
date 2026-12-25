class_name MainMenu
extends Node2D
## Main menu: continue, new campaign, load, options and quit.
##
## The debug options --new-game, --load=SLOT, --auto-travel and --open-town
## skip the menu and go straight to the map.

const PANEL_TOP := 236.0
## The menu illustration (PixelLab, art_source/pixellab/menu/), drawn over the whole screen.
const BACKDROP := "res://assets/illustrations/menu_background.png"
## The art row the road runs along in that illustration.
const ROAD_ART_ROW := 163.0

var _root: Control
var _title_box: VBoxContainer
var _panel: PanelContainer
var _box: VBoxContainer
var _view := ""
# Kept here, not in a local of _draw(): a texture nobody holds is freed when _draw() returns, and
# the drawing it queued then shows plain white.
var _backdrop: Texture2D = null
## The figures on the road: [Sprite2D, distance from the left edge (or from the right edge when negative)].
var _figures: Array = []
## The central panel's asked-for size and top (-1 = centered), to place it again when the screen changes.
var _panel_size := Vector2.ZERO
var _panel_top := 0.0
# New-campaign setup screen.
var _setup: WorldSettings = null
var _setup_players: Array = []   # step 40a: who will play it (PlayersPicker; none: somebody alone)
var _setup_sliders := {}         # settings field -> [HSlider, value Label]
var _setup_preset_buttons := {}  # preset id -> Button
var _setup_preview: TextureRect
var _setup_summary: Label
var _setup_seed_edit: LineEdit
var _setup_refreshing := false
var _preview_serial := 0


func _ready() -> void:
	if Game.start_load_slot != "":
		var slot := Game.start_load_slot
		Game.start_load_slot = ""
		if Game.load_game(slot):
			return
		push_warning("Could not load save '%s'." % slot)
	elif Game.start_new_game or Game.auto_travel or Game.open_town:
		Game.start_new_game = false
		_start_new_campaign()
		return

	_build_lineup()
	var layer := CanvasLayer.new()
	add_child(layer)
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.theme = UIStyle.make_theme()
	UIStyle.smooth_text(_root)
	layer.add_child(_root)

	_title_box = VBoxContainer.new()
	# Across the top, as wide as the screen.
	_title_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_title_box.offset_top = 56
	_title_box.offset_bottom = 206
	_title_box.add_theme_constant_override("separation", 4)
	_root.add_child(_title_box)
	# Step 24c: the name in the titles' face, between the company's crest (crossed blades behind a buckler) on each side.
	var name_row := HBoxContainer.new()
	name_row.alignment = BoxContainer.ALIGNMENT_CENTER
	name_row.add_theme_constant_override("separation", 22)
	_title_box.add_child(name_row)
	var title := UIStyle.display(UIStyle.label("Lâminas de Aluguel", 76, UIStyle.GOLD))
	title.name = "GameName"
	title.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03))
	title.add_theme_constant_override("outline_size", 12)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for side in 3:
		if side == 1:
			name_row.add_child(title)
			continue
		var crest := TextureRect.new()
		crest.name = "CrestLeft" if side == 0 else "CrestRight"
		crest.texture = load(UIFrame.DIR + "crest.png")
		crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		crest.custom_minimum_size = Vector2(64, 64)
		crest.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		crest.flip_h = side == 2
		name_row.add_child(crest)
	var sub := UIStyle.label(tr("A mercenary company in search of gold and glory"), 18, UIStyle.TEXT)
	sub.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03))
	sub.add_theme_constant_override("outline_size", 6)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_box.add_child(sub)

	var footer := UIStyle.label(tr("prototype · Godot 4.7"), 12, UIStyle.MUTED)
	_root.add_child(footer)
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 10)
	footer.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	footer.grow_vertical = Control.GROW_DIRECTION_BEGIN

	_panel = PanelContainer.new()
	_root.add_child(_panel)
	_panel.resized.connect(_place_panel)  # fit to content, then centered again
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 10)
	_panel.add_child(_box)
	# The content changed size (wrapped text measured, a list rebuilt): fit the panel to it again.
	_box.minimum_size_changed.connect(func(): _panel.reset_size.call_deferred())
	# A window resized, or the interface size changed: redraw the scenery and place everything again.
	get_viewport().size_changed.connect(_on_screen_resized)
	if Game.open_menu == "load":
		Game.open_menu = ""
		_show_load()
	elif Game.open_menu == "join":  # step 40d
		Game.open_menu = ""
		_show_join()
	elif Game.open_menu == "setup":
		Game.open_menu = ""
		_show_setup()
	elif Game.open_menu == "options":
		Game.open_menu = ""
		_show_options()
	else:
		_show_main()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if _view != "main" and _view != "":
			_show_main()


# ------------------------------------------------------------------ screens

func _show_main() -> void:
	if _view == "join":  # step 40d: left while still asking
		Game.net.note = ""
		Game.net.close()
	_open_panel("main", Vector2(440, 0), PANEL_TOP)
	var latest := SaveSystem.latest_slot()

	var cont := UIStyle.button(tr("Continue"), 380)
	cont.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cont.disabled = latest == ""
	cont.pressed.connect(func(): _load(latest))
	cont.tooltip_text = tr("Loads the latest save and carries on.")  # step 21e
	_box.add_child(cont)
	var info_text := tr("No saved campaign yet.")
	if latest != "":
		info_text = "%s — %s" % [SaveSystem.slot_label(latest), SaveSystem.summary(SaveSystem.info(latest))]
	var info := UIStyle.label(info_text, 13, UIStyle.MUTED)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(info)

	var new_game := UIStyle.button(tr("New campaign"), 380)
	new_game.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	new_game.pressed.connect(_on_new_campaign_pressed)
	new_game.tooltip_text = tr("Makes a new world to your settings, with a new company. Your saves stay.")
	_box.add_child(new_game)

	var load_btn := UIStyle.button(tr("Load"), 380)
	load_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	load_btn.disabled = latest == ""
	load_btn.pressed.connect(_show_load)
	load_btn.tooltip_text = tr("Picks one of your saved campaigns.")
	_box.add_child(load_btn)

	var friend := UIStyle.button(tr("Join a friend"), 380)  # step 40d
	friend.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	friend.pressed.connect(_show_join)
	friend.tooltip_text = tr("Play your own fighters in the battles of a friend's campaign, from this PC.")
	_box.add_child(friend)

	var options := UIStyle.button(tr("Options"), 380)
	options.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	options.pressed.connect(_show_options)
	options.tooltip_text = tr("Language, display and battle.")
	_box.add_child(options)

	var quit := UIStyle.button(tr("Quit"), 380)
	quit.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	quit.pressed.connect(func(): get_tree().quit())
	quit.tooltip_text = tr("Closes the game.")
	_box.add_child(quit)


func _show_load(status := "") -> void:
	_open_panel("load", SaveSlotsList.panel_size("load"), -1.0)
	var list := SaveSlotsList.new("load", status)
	list.slot_chosen.connect(_load)
	list.closed.connect(_show_main)
	_box.add_child(list)


## Step 40d: joining a friend's campaign by its address; where that stands is told under the button.
func _show_join() -> void:
	_open_panel("join", Vector2(600, 0), -1.0)
	var title := UIStyle.title(tr("Join a friend"), 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(title)
	_box.add_child(UIStyle.wrapped_label(tr("Your friend is the captain: the campaign is theirs. You see their map on your screen, and play your own fighters in the battles. In their campaign they press Esc, Players, Let a friend join, and give you the address they see there."), 14))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 8)
	_box.add_child(grid)
	var fields: Array = []
	for f in [[tr("Your name"), Net.my_name, Players.default_name(1), Players.NAME_LENGTH, "JoinName", tr("Shown to your friend, and in your colour when the turn is yours.")],
			[tr("Address"), Net.last_address, "192.168.0.12", 80, "JoinAddress", tr("What the captain's Players window shows, or their internet address. Another port goes after a colon: 192.168.0.12:%d.") % Net.PORT]]:
		var name_label := UIStyle.label(f[0], 15)
		name_label.tooltip_text = f[5]
		name_label.mouse_filter = Control.MOUSE_FILTER_PASS
		grid.add_child(name_label)
		var edit := LineEdit.new()
		edit.name = f[4]
		edit.text = f[1]
		edit.placeholder_text = f[2]
		edit.max_length = f[3]
		edit.custom_minimum_size = Vector2(400, 0)
		edit.tooltip_text = f[5]
		grid.add_child(edit)
		fields.append(edit)
	_join_status = UIStyle.wrapped_label("", 15, UIStyle.GOLD)
	_join_status.name = "JoinStatus"
	_join_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(_join_status)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	_join_button = UIStyle.button(tr("Join"), 200)
	_join_button.name = "JoinButton"
	_join_button.pressed.connect(func():
		if Game.net.is_guest():
			Game.net.note = ""
			Game.net.close()
		else:
			Game.net.join(fields[1].text, fields[0].text))
	row.add_child(_join_button)
	fields[1].text_submitted.connect(func(_t): _join_button.pressed.emit())
	var back := UIStyle.button(tr("Back  [Esc]"), 180)
	back.pressed.connect(_show_main)
	row.add_child(back)
	_box.add_child(row)
	_box.add_child(Net.version_label())
	Game.net.note = ""
	if not Game.net.changed.is_connected(_on_net_changed):
		Game.net.changed.connect(_on_net_changed)
	_on_net_changed()


var _join_status: Label
var _join_button: Button


func _on_net_changed() -> void:
	if _view != "join":
		return
	var net: Net = Game.net
	if net.is_guest() and net.status == "in":
		get_tree().change_scene_to_file.call_deferred(Net.WAITING_SCENE)
		return
	_join_status.text = tr("Looking for the captain...") if net.status == "connecting" \
		else tr("Found. Waiting for the captain to let you in...") if net.status == "asking" else net.note
	_join_button.text = tr("Stop") if net.is_guest() else tr("Join")
	_join_button.tooltip_text = tr("Gives up joining.") if net.is_guest() else tr("Looks for the captain's game at that address and asks to be let in.")


## Options: the language and how the game fills the screen (see OptionsView).
func _show_options() -> void:
	_open_panel("options", Vector2(OptionsView.WIDTH, 0), -1.0)
	var view := OptionsView.new()
	view.language_chosen.connect(_on_language_chosen)
	view.closed.connect(_show_main)
	# Step 28d: Options grew past 720 pixels (the negotiator's AI): it scrolls inside a box that fits the screen.
	var scroll := ScrollContainer.new()
	scroll.name = "OptionsScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(OptionsView.WIDTH, maxf(300.0, UIStyle.screen_size().y - 140.0))
	view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(view)
	_box.add_child(scroll)


## A button for one language, written in that language (never translated) and lit when chosen.
## Also used by the pause menu on the world map.
static func language_button(code: String, width: int, on_chosen: Callable) -> Button:
	var b := UIStyle.button(Loc.LANGUAGE_NAMES[code], width)
	b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.toggle_mode = true
	b.set_pressed_no_signal(code == Loc.language())
	b.tooltip_text = Loc.t("The game's language; it changes at once.")  # step 21e
	b.pressed.connect(func():
		b.set_pressed_no_signal(true)
		if code != Loc.language():
			on_chosen.call(code))
	return b


## Switches the language and rebuilds the menu in it (back on this screen).
func _on_language_chosen(code: String) -> void:
	Loc.set_language(code)
	Game.open_menu = "options"
	get_tree().reload_current_scene.call_deferred()


func _show_confirm_new() -> void:
	_open_panel("confirm", Vector2(560, 0), PANEL_TOP)
	var title := UIStyle.title(tr("Start a new campaign?"), 24)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(title)
	var body := UIStyle.wrapped_label(tr("The autosave (%s) will be replaced by the new campaign.\nManual save slots are kept.") % [
		SaveSystem.summary(SaveSystem.info(SaveSystem.AUTOSAVE))], 15, UIStyle.TEXT)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.custom_minimum_size = Vector2(500, 0)
	_box.add_child(body)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	var go := UIStyle.button(tr("Continue"), 180)
	go.pressed.connect(_show_setup)
	row.add_child(go)
	var back := UIStyle.button(tr("Back  [Esc]"), 180)
	back.pressed.connect(_show_main)
	row.add_child(back)
	_box.add_child(row)


## New campaign: choose the world (a preset, then the sliders), see a preview, start.
## The preview's seed is the campaign's seed, so the world you see is the world you get.
func _show_setup() -> void:
	_open_panel("setup", Vector2(1180, 660), -1.0)
	if _setup == null:
		# Medium by default; the --world, --world-seed and --houses flags pick others (for screenshots).
		_setup = Game.debug_world_settings()
		if _setup.world_seed == 0:
			_setup.world_seed = _random_seed()
		_setup_players = Game.debug_players.duplicate()
	_setup_sliders.clear()
	var title := UIStyle.title(tr("A new world"), 26)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(title)

	var presets := HBoxContainer.new()
	presets.alignment = BoxContainer.ALIGNMENT_CENTER
	presets.add_theme_constant_override("separation", 8)
	for id in WorldSettings.PRESET_ORDER:
		var b := UIStyle.small_button(tr(WorldSettings.PRESETS[id]["name"]), 150)
		b.toggle_mode = true
		b.tooltip_text = tr(WorldSettings.PRESET_DESCS[id])  # step 21e
		b.pressed.connect(_on_preset.bind(id))
		presets.add_child(b)
		_setup_preset_buttons[id] = b
	_box.add_child(presets)

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 22)
	_box.add_child(body)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 26)
	body.add_child(left)
	var grid := GridContainer.new()
	grid.columns = 6
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 6)
	left.add_child(grid)
	var picker := PlayersPicker.new(_setup_players)  # step 40a
	picker.changed.connect(func(names: Array): _setup_players = names)
	left.add_child(picker)
	_add_setup_slider(grid, "size", tr("Map size"), 0, 2)
	_add_setup_slider(grid, "enemy_density", tr("Enemies"), 1, 3)
	var percent_labels := {"water": tr("Water %"), "snow": tr("Snow %"), "desert": tr("Desert %"),
		"forest": tr("Forest %"), "mountains": tr("Mountains %"), "swamps": tr("Swamps %")}
	for key in ["water", "snow", "desert", "forest", "mountains", "swamps"]:
		var lim: Vector2i = WorldSettings.PERCENT_LIMITS[key]
		_add_setup_slider(grid, key, percent_labels[key], lim.x, lim.y)
	_add_setup_slider(grid, "rivers", tr("Rivers"), 0, 11)
	_add_setup_slider(grid, "cities", tr("Cities"), 0, 6)
	_add_setup_slider(grid, "towns", tr("Towns"), 0, 12)
	_add_setup_slider(grid, "villages", tr("Villages"), 0, 26)
	_add_setup_slider(grid, "castles", tr("Castles"), 0, 11)
	_add_setup_slider(grid, "houses", tr("Noble houses"), 0, 7)

	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	body.add_child(right)
	_setup_preview = TextureRect.new()
	_setup_preview.custom_minimum_size = Vector2(440, 280)
	_setup_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_setup_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_setup_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	right.add_child(_setup_preview)
	_setup_summary = UIStyle.wrapped_label("", 13, UIStyle.MUTED)
	_setup_preview.tooltip_text = tr("The world these settings make, seen from above (it changes as you move the sliders).")
	_setup_summary.custom_minimum_size = Vector2(440, 0)
	right.add_child(_setup_summary)
	var seed_row := HBoxContainer.new()
	seed_row.add_theme_constant_override("separation", 8)
	var seed_label := UIStyle.label(tr("Seed"), 15)
	seed_label.tooltip_text = tr("The number the world is made from: the same seed and settings make the same world. Type one to share a world, or roll a new one.")  # step 21e
	seed_label.mouse_filter = Control.MOUSE_FILTER_PASS
	seed_row.add_child(seed_label)
	_setup_seed_edit = LineEdit.new()
	_setup_seed_edit.custom_minimum_size = Vector2(150, 0)
	_setup_seed_edit.text = str(_setup.world_seed)
	_setup_seed_edit.text_submitted.connect(func(_t): _on_seed_typed())
	_setup_seed_edit.focus_exited.connect(_on_seed_typed)
	seed_row.add_child(_setup_seed_edit)
	var reroll := UIStyle.small_button(tr("New seed"), 120)
	reroll.tooltip_text = tr("A new world from the same settings.")
	reroll.pressed.connect(func():
		_setup.world_seed = _random_seed()
		_setup_seed_edit.text = str(_setup.world_seed)
		_queue_preview())
	seed_row.add_child(reroll)
	right.add_child(seed_row)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	var go := UIStyle.button(tr("Start the campaign"), 240)
	go.tooltip_text = tr("Makes this world and starts the campaign in it, with a company of four.")
	go.pressed.connect(func():
		_on_seed_typed()
		Game.new_campaign(_setup, _setup_players)
		get_tree().change_scene_to_file.call_deferred(Game.WORLD_SCENE))
	row.add_child(go)
	var back := UIStyle.button(tr("Back  [Esc]"), 180)
	back.pressed.connect(_show_main)
	row.add_child(back)
	_box.add_child(row)
	_refresh_setup_controls()
	_queue_preview(0.05)


func _add_setup_slider(grid: GridContainer, key: String, text: String, lo: int, hi: int) -> void:
	var tip := tr(WorldSettings.FIELD_DESCS.get(key, ""))  # step 21e: what it changes, on the name, the slider and the value
	var name := UIStyle.label(text, 14)
	name.tooltip_text = tip
	name.mouse_filter = Control.MOUSE_FILTER_PASS
	grid.add_child(name)
	var slider := HSlider.new()
	slider.tooltip_text = tip
	slider.min_value = lo
	slider.max_value = hi
	slider.step = 1
	slider.custom_minimum_size = Vector2(150, 22)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(_on_slider.bind(key))
	grid.add_child(slider)
	var value := UIStyle.label("", 14, UIStyle.GOLD)
	value.custom_minimum_size = Vector2(64, 0)
	value.tooltip_text = tip
	value.mouse_filter = Control.MOUSE_FILTER_PASS
	grid.add_child(value)
	_setup_sliders[key] = [slider, value]


func _on_preset(id: String) -> void:
	var keep_seed := _setup.world_seed
	_setup.apply_preset(id)
	_setup.world_seed = keep_seed
	_refresh_setup_controls()
	_queue_preview()


func _on_slider(value: float, key: String) -> void:
	if _setup_refreshing:
		return
	if key == "size":
		_setup.size = WorldSettings.SIZE_ORDER[int(value)]
	else:
		_setup.set(key, int(value))
	_setup.clamp_values()
	_refresh_setup_controls()
	_queue_preview()


func _on_seed_typed() -> void:
	if _setup_seed_edit == null:
		return
	var typed := _setup_seed_edit.text.strip_edges()
	if typed.is_valid_int() and int(typed) > 0:
		if int(typed) != _setup.world_seed:
			_setup.world_seed = int(typed)
			_queue_preview()
	else:
		_setup_seed_edit.text = str(_setup.world_seed)


## Puts the settings' values on the sliders (after a preset or a clamp moved them).
func _refresh_setup_controls() -> void:
	_setup_refreshing = true
	for key in _setup_sliders:
		var slider: HSlider = _setup_sliders[key][0]
		var value: Label = _setup_sliders[key][1]
		if key == "size":
			slider.value = WorldSettings.SIZE_ORDER.find(_setup.size)
			value.text = tr(WorldSettings.SIZE_NAMES[_setup.size])
		elif key == "enemy_density":
			slider.value = _setup.enemy_density
			value.text = tr(WorldSettings.DENSITY_NAMES[_setup.enemy_density])
		else:
			if key in ["rivers", "cities", "towns", "villages", "castles", "houses"]:
				slider.max_value = _setup.max_count(key)
			slider.value = int(_setup.get(key))
			value.text = str(_setup.get(key)) + ("%" if WorldSettings.PERCENT_LIMITS.has(key) else "")
	var preset := _setup.matching_preset()
	for id in _setup_preset_buttons:
		_setup_preset_buttons[id].set_pressed_no_signal(id == preset)
	_setup_refreshing = false


func _queue_preview(delay := 0.35) -> void:
	_preview_serial += 1
	var serial := _preview_serial
	await get_tree().create_timer(delay).timeout
	if serial == _preview_serial and _view == "setup":
		_make_preview()


## Generates the world with the chosen settings and seed and draws it one pixel per tile.
func _make_preview() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _setup.world_seed
	var w := WorldState.new()
	var started := Time.get_ticks_msec()
	w.generate(rng, _setup)
	_setup_preview.texture = ImageTexture.create_from_image(MainMenu.world_preview(w, 3))
	var counts := {}
	for t in w.towns:
		counts[t.kind] = int(counts.get(t.kind, 0)) + 1
	var parts: Array = []
	var names := {"city": [tr("%d city"), tr("%d cities")], "town": [tr("%d town"), tr("%d towns")],
		"village": [tr("%d village"), tr("%d villages")], "castle": [tr("%d castle"), tr("%d castles")]}
	for kind in ["city", "town", "village", "castle"]:
		var n: int = counts.get(kind, 0)
		parts.append((names[kind][0] if n == 1 else names[kind][1]) % n)
	var houses: Array = w.houses.map(func(h): return h.display_name)
	_setup_summary.text = tr("%dx%d tiles · %s\n%s\n(generated in %d ms)") % [
		w.width, w.height, ", ".join(parts),
		tr("Noble houses: %s") % ", ".join(houses) if not houses.is_empty() else tr("No noble houses: every settlement is free."),
		Time.get_ticks_msec() - started]


## A picture of the world: "scale" pixels per tile, settlements as dots (castles in their house's colour).
static func world_preview(w: WorldState, scale: int) -> Image:
	var colors := {
		WorldState.Terrain.GRASS: [Color("5f8f40"), Color("e4eaef"), Color("d6b878")],
		WorldState.Terrain.FOREST: [Color("2f6b35"), Color("3f6a52"), Color("8a9a4a")],
		WorldState.Terrain.HILLS: [Color("86a052"), Color("bcc8d2"), Color("c4a061")],
		WorldState.Terrain.MOUNTAIN: [Color("6e6a58"), Color("9aa0a8"), Color("8a7258")],
		WorldState.Terrain.SWAMP: [Color("4b5a3a"), Color("93a3a3"), Color("6b6a42")],  # step 41d
		WorldState.Terrain.WATER: [Color("3b6ea8"), Color("a9c9df"), Color("3a86a8")],
	}
	var img := Image.create_empty(w.width * scale, w.height * scale, false, Image.FORMAT_RGBA8)
	for y in w.height:
		for x in w.width:
			var c := Vector2i(x, y)
			var col: Color = colors[w.terrain_at(c)][w.climate_at(c)]
			if w.river.has(c):
				col = Color("4a80bf")
			if w.road.has(c) or w.track.has(c):
				col = Color("a2845c")
			var owner_id := w.domain_at(c)
			if owner_id >= 0 and w.house_by_id(owner_id) != null:
				col = col.lerp(w.house_by_id(owner_id).color, 0.18)
			img.fill_rect(Rect2i(x * scale, y * scale, scale, scale), col)
	for t in w.towns:
		var size: int = int({"city": 3, "town": 2, "castle": 3, "village": 1}.get(t.kind, 2)) * scale / 2 + 1
		var house := w.house_by_id(t.house_id)
		var dot := Color("f2ead8")
		if t.kind == "castle" and house != null:
			dot = house.color.lightened(0.2)
		var center: Vector2i = t.cell * scale + Vector2i(scale / 2, scale / 2)
		img.fill_rect(Rect2i(center - Vector2i(size, size), Vector2i(size * 2 + 1, size * 2 + 1)), Color("1b1420"))
		img.fill_rect(Rect2i(center - Vector2i(size - 1, size - 1), Vector2i(size * 2 - 1, size * 2 - 1)), dot)
	return img


static func _random_seed() -> int:
	return randi_range(1, 999999)


## Opens the central panel. Height 0 = fit to content; top -1 = center on screen.
func _open_panel(view: String, panel_size: Vector2, top: float) -> void:
	_view = view
	UIStyle.clear_children(_box)
	_setup_preset_buttons.clear()
	_title_box.visible = view == "main" or view == "confirm"
	_panel.custom_minimum_size = panel_size
	_panel.size = panel_size
	_panel_size = panel_size
	_panel_top = top
	_place_panel()
	# New content is only measured on the next frame: readjust height and position afterwards.
	_panel.reset_size.call_deferred()



func _place_panel() -> void:
	var screen := UIStyle.screen_size()
	var panel_size := _panel.size.max(_panel_size)
	var y := (screen.y - panel_size.y) / 2.0 if _panel_top < 0.0 else _panel_top
	_panel.position = Vector2((screen.x - panel_size.x) / 2.0, y).max(Vector2.ZERO)


func _on_screen_resized() -> void:
	_place_panel()
	_place_figures()
	queue_redraw()

# ------------------------------------------------------------------ actions

func _on_new_campaign_pressed() -> void:
	if SaveSystem.exists(SaveSystem.AUTOSAVE):
		_show_confirm_new()
	else:
		_show_setup()


func _start_new_campaign() -> void:
	Game.new_campaign()
	get_tree().change_scene_to_file.call_deferred(Game.WORLD_SCENE)


func _load(slot: String) -> void:
	if not Game.load_game(slot):
		_show_load(tr("Could not load %s (corrupted file?).") % SaveSystem.slot_label(slot).to_lower())


# ------------------------------------------------------------------ scenery

## Background: the menu illustration (a grim moor at dusk, a castle on a hill, a muddy road along
## the bottom for the figures), or without it a piece of code-drawn map with a road; darkened so
## the menu stands out.
func _draw() -> void:
	if _backdrop == null and ResourceLoader.exists(BACKDROP):
		_backdrop = load(BACKDROP)
	if _backdrop != null:
		# 320x180 art pixels, 4 screen pixels each (nearest filter: crisp pixels).
		var screen := UIStyle.screen_size()
		draw_texture_rect_region(_backdrop, Rect2(Vector2.ZERO, screen), _backdrop_source())
		draw_rect(Rect2(Vector2.ZERO, screen), Color(0.05, 0.035, 0.02, 0.25))
		return
	var noise := FastNoiseLite.new()
	noise.seed = 11
	noise.frequency = 0.08
	var t := WorldState.TILE
	var canvas := UIStyle.screen_size()
	for y in int(canvas.y / t) + 1:
		for x in int(canvas.x / t) + 1:
			var n := noise.get_noise_2d(x, y)
			var kind: int = WorldState.Terrain.GRASS
			if n > 0.2:
				kind = WorldState.Terrain.FOREST
			elif n < -0.42:
				kind = WorldState.Terrain.HILLS
			draw_texture_rect(PixelArt.world_tile(kind, (x * 7 + y * 13) % 4), Rect2(x * t, y * t, t, t), false)
	var road := PackedVector2Array()
	for i in int(canvas.x / 32.0) + 3:
		road.append(Vector2(i * 32.0 - 16.0, _road_y(i * 32.0 - 16.0)))
	draw_polyline(road, Color(0.36, 0.27, 0.17), 30.0)
	draw_polyline(road, Color(0.64, 0.52, 0.34), 22.0)
	draw_rect(Rect2(Vector2.ZERO, canvas), Color(0.05, 0.035, 0.02, 0.5))


## The part of the illustration shown: all of it on a 16:9 canvas; on a wider one the sky is cut off (the
## road along the bottom stays), on a taller one both sides are cut evenly.
func _backdrop_source() -> Rect2:
	var art := _backdrop.get_size()
	var screen := UIStyle.screen_size()
	var shown := screen / maxf(screen.x / art.x, screen.y / art.y)
	return Rect2(Vector2((art.x - shown.x) / 2.0, art.y - shown.y), shown)


## Height of the road at x (the figures stand on it): in the illustration it runs at art row 163.
func _road_y(x: float) -> float:
	var wave := sin(x / 150.0) * 14.0
	if _backdrop == null:
		return UIStyle.screen_size().y - 68.0 + wave
	var source := _backdrop_source()
	return (ROAD_ART_ROW - source.position.y) * UIStyle.screen_size().x / source.size.x + wave


## The company and a warband facing each other on the road.
func _build_lineup() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var heroes := ["swordsman", "spearman", "swordsman", "archer"]
	var hero_races := ["dwarf", "centaur", "human", "elf"]
	for i in heroes.size():
		_add_figure(Combatant.create(heroes[i], rng, false, hero_races[i]), GameData.TEAM_PLAYER, 90.0 + i * 74.0)
	var bandits := ["raider_chief", "raider", "raider_archer"]
	for i in bandits.size():
		_add_figure(Combatant.create(bandits[i], rng, true), GameData.TEAM_ENEMY, -(90.0 + i * 74.0))
	_place_figures()


## edge_x: distance from the left edge, or from the right edge when negative.
func _add_figure(c: Combatant, team: int, edge_x: float) -> void:
	var s := Sprite2D.new()
	s.texture = PixelArt.unit_texture(c, team)
	s.centered = false
	var tex_size := s.texture.get_size()
	s.offset = Vector2(-tex_size.x / 2.0, -tex_size.y)  # feet at the origin point
	var facing := 1.0 if team == GameData.TEAM_PLAYER else -1.0
	var px := PixelArt.pixel_scale(s.texture)
	s.scale = Vector2(px * facing, px)
	add_child(s)
	_figures.append([s, edge_x])


func _place_figures() -> void:
	if _backdrop == null and ResourceLoader.exists(BACKDROP):
		_backdrop = load(BACKDROP)
	var width := UIStyle.screen_size().x
	for f in _figures:
		var edge_x: float = f[1]
		var x := edge_x if edge_x >= 0.0 else width + edge_x
		(f[0] as Sprite2D).position = Vector2(x, _road_y(x) + 6.0)
