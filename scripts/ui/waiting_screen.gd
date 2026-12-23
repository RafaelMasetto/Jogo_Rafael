class_name WaitingScreen
extends Node2D
## Step 40d: where a friend waits between the captain's battles: the company as it stands, whose fighter is whose, and what the captain is
## doing. The captain's map (step 40e, CampaignLink) and the next battle open by themselves. When the captain has left, it says so.

const WIDTH := 720.0

var _root: Control
var _panel: PanelContainer
var _box: VBoxContainer
var _backdrop: Texture2D = null


func _ready() -> void:
	if ResourceLoader.exists(MainMenu.BACKDROP):
		_backdrop = load(MainMenu.BACKDROP)
	var layer := CanvasLayer.new()
	add_child(layer)
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.theme = UIStyle.make_theme()
	UIStyle.smooth_text(_root)
	layer.add_child(_root)
	_panel = PanelContainer.new()
	_root.add_child(_panel)
	_panel.resized.connect(_place)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 10)
	_box.custom_minimum_size = Vector2(WIDTH, 0)
	_panel.add_child(_box)
	_box.minimum_size_changed.connect(func(): _panel.reset_size.call_deferred())
	get_viewport().size_changed.connect(_place)
	Game.net.changed.connect(_rebuild)
	Game.net.campaign.ask()  # step 40e: the captain's map, as soon as the captain is on it
	_rebuild()


func _draw() -> void:
	if _backdrop != null:
		draw_texture_rect(_backdrop, Rect2(Vector2.ZERO, UIStyle.screen_size()), false, Color(0.45, 0.42, 0.4))


func _place() -> void:
	_panel.position = ((UIStyle.screen_size() - _panel.size) / 2.0).max(Vector2.ZERO)
	queue_redraw()


func _rebuild() -> void:
	UIStyle.clear_children(_box)
	var net: Net = Game.net
	var here := net.is_guest() and net.status == "in"
	var title := UIStyle.title((tr("The company of %s") % net.captain) if here else tr("The campaign waits"), 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(title)
	if net.note != "":
		var why := UIStyle.wrapped_label(net.note, 15, UIStyle.GOLD)
		why.name = "WaitingNote"
		why.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_box.add_child(why)
	if here:
		var doing := UIStyle.wrapped_label(tr("The company is fighting without you. The captain's map opens here once the battle is over, and you join the next one.") if net.fighting \
			else tr("Opening the captain's map..."), 15, UIStyle.TEXT)
		doing.name = "WaitingFor"
		doing.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_box.add_child(doing)
		if not net.sheets.is_empty():
			var when := UIStyle.label(tr("Day %d · %d gold") % [net.day, net.gold], 14, UIStyle.MUTED)
			when.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			when.tooltip_text = Glossary.tip("gold")
			when.mouse_filter = Control.MOUSE_FILTER_PASS
			_box.add_child(when)
			var grid := GridContainer.new()
			grid.name = "WaitingCompany"
			grid.columns = 2
			grid.add_theme_constant_override("h_separation", 24)
			grid.add_theme_constant_override("v_separation", 8)
			_box.add_child(grid)
			for m in net.sheets:
				grid.add_child(_row(m, m.player == net.seat))
	var leave := UIStyle.button(tr("Leave") if here else tr("Back to the menu"), 240)
	leave.name = "WaitingLeave"
	leave.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	leave.tooltip_text = tr("Your fighters are the captain's to play until you come back.") if here else tr("To the main menu.")
	leave.pressed.connect(func():
		Game.net.note = ""
		Game.net.close()
		get_tree().change_scene_to_file.call_deferred(Game.MENU_SCENE))
	_box.add_child(leave)


## A fighter: figure, name, what they are, Health; and whose, in the player's colour.
func _row(m: Combatant, mine: bool) -> Control:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2((WIDTH - 24.0) / 2.0, 0)
	row.add_theme_constant_override("separation", 10)
	row.add_child(UIStyle.portrait(PixelArt.unit_texture(m, GameData.TEAM_PLAYER), Vector2(36, 44)))
	var lines := VBoxContainer.new()
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.add_theme_constant_override("separation", 0)
	lines.add_child(UIStyle.trimmed_label(m.display_name, 15, Players.color(m.player)))
	lines.add_child(UIStyle.trimmed_label(tr("%s · level %d · %d/%d") % [m.full_title(), m.level, m.hp, m.max_hp], 13, UIStyle.BAD if not m.injuries.is_empty() else UIStyle.MUTED))
	lines.add_child(UIStyle.label(tr("yours") if mine else tr("the captain's"), 13, UIStyle.TEXT if mine else UIStyle.MUTED))
	row.add_child(lines)
	row.tooltip_text = (tr("%s is yours: you give their orders in battle.") if mine else tr("%s is played by the captain.")) % m.display_name \
		+ "\n" + tr("Health: %d / %d") % [m.hp, m.max_hp]
	for l in lines.get_children():
		l.tooltip_text = row.tooltip_text
		l.mouse_filter = Control.MOUSE_FILTER_PASS
	return row
