class_name PlayersPicker
extends VBoxContainer
## Step 40a: *How many players?* and their names. Used by the new campaign's screen and by the Players window.

## The names changed, or how many there are ([] = somebody plays alone).
signal changed(names: Array)

var _names: Array = []
var _count := 1
var _buttons: Array = []
var _rows: Array = []


func _init(names: Array = []) -> void:
	add_theme_constant_override("separation", 8)
	_count = clampi(names.size(), 1, Players.MOST)
	for i in Players.MOST:
		_names.append(str(names[i]) if i < names.size() else "")

	var ask := HBoxContainer.new()
	ask.add_theme_constant_override("separation", 8)
	add_child(ask)
	var question := UIStyle.label(tr("How many players?"), 15)
	question.tooltip_text = tr("Two people can play one company on this PC, passing the mouse around. Each has fighters of their own, in their colour; the gold, the stash and the road are everybody's. The enemies are the same.")
	question.mouse_filter = Control.MOUSE_FILTER_PASS
	ask.add_child(question)
	for n in range(1, Players.MOST + 1):
		var b := UIStyle.small_button(str(n), 56)
		b.name = "Players_%d" % n
		b.toggle_mode = true
		b.tooltip_text = tr("One player: every fighter is yours.") if n == 1 \
			else tr("%d players: the fighters are shared out in turn, and whoever joins goes to the player with the fewest.") % n
		b.pressed.connect(_on_count.bind(n))
		ask.add_child(b)
		_buttons.append(b)

	for i in Players.MOST:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		add_child(row)
		_rows.append(row)
		row.add_child(UIStyle.label("●", 16, Players.color(i)))
		var edit := LineEdit.new()
		edit.name = "PlayerName_%d" % i
		edit.custom_minimum_size = Vector2(190, 0)
		edit.max_length = Players.NAME_LENGTH
		edit.placeholder_text = Players.default_name(i)
		edit.text = _names[i]
		edit.tooltip_text = tr("This player's name, shown in their colour when the turn is theirs.")
		edit.text_changed.connect(_on_name.bind(i))
		row.add_child(edit)
		if i == 0:
			var captain := UIStyle.label(tr("captain"), 14, UIStyle.MUTED)
			captain.tooltip_text = tr("The captain has the last word: the road, the contracts, the hiring and the retreat. The game does not enforce it: talk it over.")
			captain.mouse_filter = Control.MOUSE_FILTER_PASS
			row.add_child(captain)
	_refresh()


## Step 40d: a friend is playing along: the company stays shared.
func keep_shared(on: bool) -> void:
	_buttons[0].disabled = on
	if on and _count < 2:
		_count = 2
		_refresh()


func names() -> Array:
	return _names.slice(0, _count) if _count > 1 else []


func _on_count(n: int) -> void:
	var before := _count
	_count = n
	_refresh()
	if n != before:
		changed.emit(names())


func _on_name(text: String, player: int) -> void:
	_names[player] = text
	changed.emit(names())


func _refresh() -> void:
	for i in _buttons.size():
		_buttons[i].set_pressed_no_signal(i + 1 == _count)
	for i in _rows.size():
		_rows[i].visible = _count > 1 and i < _count
