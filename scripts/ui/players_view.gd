class_name PlayersView
extends VBoxContainer
## Step 40a: the Players window (from the pause menu): shares a campaign already begun between two people, or gives it back
## to one, and says whose fighter is whose. Step 40d: opens it to a friend on another PC, and lets them in. Lives inside the world map window (see WorldHUD.show_players).

signal closed

const PANEL_SIZE := Vector2(620, 0)

var _list: VBoxContainer
var _picker: PlayersPicker
## Step 40d: the part about a friend from another PC.
var _online: VBoxContainer


func _init() -> void:
	add_theme_constant_override("separation", 12)
	var title := UIStyle.title(tr("Players"), 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)
	add_child(UIStyle.wrapped_label(tr("One company, shared: each fighter has a player of their own, and the rest is everybody's. Going from one player to two shares the fighters out in turn; going back to one makes them all yours."), 14))
	_picker = PlayersPicker.new(Game.players)
	_picker.changed.connect(func(names: Array):
		Game.set_players(names)
		_refresh_list())
	add_child(_picker)
	_list = VBoxContainer.new()
	_list.name = "WhoseFighters"
	_list.add_theme_constant_override("separation", 6)
	add_child(_list)
	_refresh_list()
	add_child(HSeparator.new())
	_online = VBoxContainer.new()
	_online.name = "Online"
	_online.add_theme_constant_override("separation", 8)
	add_child(_online)
	_refresh_online()
	Game.net.changed.connect(_on_net_changed)
	var close := UIStyle.button(tr("Close  [Esc]"), 200)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func(): closed.emit())
	add_child(close)


func _on_net_changed() -> void:
	# Somebody let in makes a company played alone a shared one: the picker follows.
	if Players.shared() != (_picker.names().size() > 1):
		var fresh := PlayersPicker.new(Game.players)
		fresh.changed.connect(func(names: Array):
			Game.set_players(names)
			_refresh_list())
		add_child(fresh)
		move_child(fresh, _picker.get_index())
		_picker.queue_free()
		_picker = fresh
	_refresh_list()
	_refresh_online()


## Step 40d: closed: the button that opens the campaign to a friend. Open: the addresses to give them, who asks to come in and who is there.
func _refresh_online() -> void:
	UIStyle.clear_children(_online)
	var net: Net = Game.net
	_online.add_child(UIStyle.header(tr("A friend from another PC")))
	_picker.keep_shared(net.is_host() and not net.inside().is_empty())
	if not net.is_host():
		_online.add_child(UIStyle.wrapped_label(tr("They join from their own copy of the game (Join a friend, in the main menu), see your map on their screen, and play their fighters in your battles. The campaign, the map and the save stay yours."), 14))
		if _problem != "":
			_online.add_child(UIStyle.wrapped_label(_problem, 14, UIStyle.BAD))
		var open := UIStyle.button(tr("Let a friend join"), 260)
		open.name = "OpenToFriend"
		open.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		open.tooltip_text = tr("Opens port %d of this PC (UDP) until you close it or leave the campaign. Windows may ask whether to allow it. Nobody comes in before you say so.") % Net.PORT
		open.pressed.connect(func():
			_problem = net.host()
			_refresh_online())
		_online.add_child(open)
		return
	var own := Net.own_addresses()
	var where := UIStyle.wrapped_label(tr("Open. In the same house, your friend types: %s") % (", ".join(own) if not own.is_empty() else "?"), 14, UIStyle.TEXT)
	where.name = "OwnAddresses"
	where.tooltip_text = tr("This PC's addresses in its own network; with several, try the one that begins with 192.168.")
	where.mouse_filter = Control.MOUSE_FILTER_PASS
	_online.add_child(where)
	_online.add_child(UIStyle.wrapped_label(tr("From another house: your internet address, with port %d (UDP) of your router sent on to this PC; or a private network such as Tailscale or Radmin VPN, and the address it gives this PC.") % net.port, 13))
	for id in net.asking():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var who := UIStyle.label(tr("%s wants to join.") % net._name_of(id), 16, UIStyle.GOLD)
		who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(who)
		var yes := UIStyle.small_button(tr("Let in"), 110)
		yes.name = "LetIn"
		yes.tooltip_text = tr("They play the second player's fighters from the next battle on.")
		yes.pressed.connect(net.let_in.bind(id))
		row.add_child(yes)
		var no := UIStyle.small_button(tr("Turn away"), 110)
		no.name = "TurnAway"
		no.tooltip_text = tr("They are told that you did not let them in.")
		no.pressed.connect(net.turn_away.bind(id))
		row.add_child(no)
		_online.add_child(row)
	for id in net.inside():
		var there := UIStyle.label(tr("● %s is here.") % net._name_of(id), 16, Players.color(int(net.guests[id]["seat"])))
		there.name = "FriendHere"
		there.tooltip_text = tr("Their fighters wait for their orders in battle. If they leave, those are yours to play until they are back.")
		there.mouse_filter = Control.MOUSE_FILTER_PASS
		_online.add_child(there)
	if net.asking().is_empty() and net.inside().is_empty():
		_online.add_child(UIStyle.label(tr("Waiting for somebody to come..."), 14, UIStyle.MUTED))
	var shut := UIStyle.small_button(tr("Close to friends"), 180)
	shut.name = "CloseToFriend"
	shut.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	shut.tooltip_text = tr("Nobody else can join, and whoever is here has to leave.")
	shut.pressed.connect(net.close)
	_online.add_child(shut)
	_online.add_child(Net.version_label())


## Why it could not be opened.
var _problem := ""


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
