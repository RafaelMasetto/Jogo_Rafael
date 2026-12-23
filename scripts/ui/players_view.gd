class_name PlayersView
extends VBoxContainer
## Step 40a: the Players window (from the pause menu): shares a campaign already begun between two people, or gives it back
## to one, and says whose fighter is whose. Lives inside the world map window (see WorldHUD.show_players).

signal closed

const PANEL_SIZE := Vector2(620, 0)

var _list: VBoxContainer


func _init() -> void:
	add_theme_constant_override("separation", 12)
	var title := UIStyle.title(tr("Players"), 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	add_child(UIStyle.wrapped_label(tr("One company, shared: each fighter has a player of their own, and the rest is everybody's. Going from one player to two shares the fighters out in turn; going back to one makes them all yours."), 14))
	var picker := PlayersPicker.new(Game.players)
	picker.changed.connect(func(names: Array):
		Game.set_players(names)
		_refresh_list())
	add_child(picker)
	_list = VBoxContainer.new()
	_list.name = "WhoseFighters"
	_list.add_theme_constant_override("separation", 6)
	add_child(_list)
	_refresh_list()
	var close := UIStyle.button(tr("Close  [Esc]"), 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func(): closed.emit())
	add_child(close)


## A line for each player, in their colour, with their fighters.
func _refresh_list() -> void:
	UIStyle.clear_children(_list)
	if not Players.shared():
		return
	for p in Game.players.size():
		var theirs: Array = Players.fighters_of(p).map(func(m): return m.display_name)
		var line := UIStyle.wrapped_label("● %s: %s" % [Players.name_of(p), ", ".join(theirs) if not theirs.is_empty() else tr("nobody")], 15, Players.color(p))
		line.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		line.tooltip_text = tr("This player's fighters. To hand one over, open the Company screen (I) and pick them.")
		line.mouse_filter = Control.MOUSE_FILTER_PASS
		_list.add_child(line)
