class_name Net
extends Node
## Step 40d (docs/coop.md): playing one company from two homes. The captain's PC has the campaign and opens a port; a friend's joins by its
## address, is let in, and plays their own fighters in its battles (BattleLink), with a waiting screen in between.
## Lives in Game (Game.net), so it goes on from one scene to the next.
##
## The messages are JSON, one a packet, each with its kind in "m": plain data only, never objects. What comes from another
## PC is never trusted: only the kinds known at that moment, each field looked at, and a battle's orders checked again by the battle.
## ENet carries them; nothing outside this file knows, so Steam can take its place (40g).

enum Role { OFF, HOST, GUEST }

## The messages' own version, named with the rules' (BattleRecord.rules_version) when two games are not the same.
const VERSION := 1
const PORT := 24515
const SECTION := "net"
const MOST_BYTES := 1 << 21
## Seconds: for a connection to be made; for whoever connects to say who they are; between two looks at the company to show.
const CONNECT_TIME := 10.0
const HELLO_TIME := 8.0
const COMPANY_TIME := 1.5
## How long the end of a battle stays before the next one opens, on a friend's PC that is behind.
const NEXT_BATTLE_TIME := 5.0
const WAITING_SCENE := "res://scenes/waiting.tscn"

## Something shown changed: who is there, what the captain's company is, where joining stands.
signal changed
## Something worth a line on the map or in the battle's log.
signal said(text: String)

## This player's name and the last address joined, kept in the settings.
static var my_name := ""
static var last_address := ""

var role := Role.OFF
## The battle being shared (null: none).
var link: BattleLink = null
## The captain's campaign on a friend's map (step 40e).
var campaign: CampaignLink = null
var _peer: ENetMultiplayerPeer = null
var _battles := 0
var _clock := 0.0
## How much has been sent, for the tests.
var sent_bytes := 0

# The captain's side.
## Whoever is connected: peer -> {"stage": "new" (has not said who), "asking", "in" or "out" (turned away), "name", "seat", "since"}.
var guests := {}
## Those let in before, so that they come straight back after losing the connection: their pass -> their seat.
var _passes := {}
var _told := ""
var port := PORT

# A friend's side.
## Where joining stands: "connecting", "asking" (the captain has not let them in yet), "in", or "" with "note" saying why not.
var status := ""
var note := ""
var seat := -1
var captain := ""
## The captain's company as last told, for the waiting screen.
var sheets: Array = []
var day := 0
var gold := 0
var fighting := false
var _pass := ""
var _pass_for := ""
var _address := ""
var _next := {}
var _next_for := 0.0
## This game's own tester options, while the captain's are in use (BattleRecord.OPTIONS come with a battle's start).
var _own_options := {}


static func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(Loc.SETTINGS_PATH) == OK:
		my_name = clean_text(cfg.get_value(SECTION, "name", ""), Players.NAME_LENGTH)
		last_address = str(cfg.get_value(SECTION, "address", ""))


static func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.load(Loc.SETTINGS_PATH)
	cfg.set_value(SECTION, "name", my_name)
	cfg.set_value(SECTION, "address", last_address)
	cfg.save(Loc.SETTINGS_PATH)


## A text from another PC: one line, no markup, no longer than this.
static func clean_text(value, most: int) -> String:
	if not value is String:
		return ""
	var out := ""
	for c in value.left(most * 2):
		if c.unicode_at(0) >= 32 and c != "[" and c != "]":
			out += c
	return out.strip_edges().left(most)


## "1.2.3.4", "1.2.3.4:5000" or a name -> [address, port]; [] if it is none.
static func parse_address(text: String) -> Array:
	text = text.strip_edges()
	var at := PORT
	if text.count(":") == 1:
		var tail := text.get_slice(":", 1)
		if not tail.is_valid_int() or int(tail) < 1 or int(tail) > 65535:
			return []
		at = int(tail)
		text = text.get_slice(":", 0)
	if text == "" or text.contains(" "):
		return []
	return [text, at]


## This PC's addresses in its own network (and in a private network of the players', like Hamachi or Tailscale).
static func own_addresses() -> Array:
	return Array(IP.get_local_addresses()).filter(func(a): return a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254."))


func _ready() -> void:
	campaign = CampaignLink.new(self)
	campaign.name = "CampaignLink"
	add_child(campaign)
	Game.log_added.connect(campaign.line_written)


# ------------------------------------------------------------------ opening and closing

## The captain opens the campaign to a friend. "only_here": this PC alone can reach it (the tests). Returns why not, or "".
func host(at := PORT, only_here := false) -> String:
	close()
	var p := ENetMultiplayerPeer.new()
	if only_here:
		p.set_bind_ip("127.0.0.1")
	if p.create_server(at, 8) != OK:
		return tr("Port %d cannot be opened: another program, or another copy of the game, is using it.") % at
	port = at
	_peer = p
	role = Role.HOST
	_peer.peer_connected.connect(func(id):
		guests[id] = {"stage": "new", "name": "", "seat": -1, "since": _clock}
		_be_patient(id))
	_peer.peer_disconnected.connect(_guest_gone)
	changed.emit()
	return ""


## A friend asks to join the captain at this address.
func join(address: String, name: String) -> void:
	close()
	var to := parse_address(address)
	my_name = clean_text(name, Players.NAME_LENGTH)
	if to.is_empty():
		_give_up(tr("That is not an address: it looks like 192.168.0.12, or 192.168.0.12:%d.") % PORT)
		return
	last_address = address.strip_edges()
	save_settings()
	_peer = ENetMultiplayerPeer.new()
	if _peer.create_client(to[0], to[1]) != OK:
		_give_up(tr("Nobody answers at %s.") % last_address)
		return
	role = Role.GUEST
	_address = last_address
	status = "connecting"
	note = ""
	_clock = 0.0
	# (Deferred: they may end the connection, which cannot be done from inside its own poll.)
	_peer.peer_connected.connect(func(_id):
		status = "asking"
		_be_patient(1)
		send(1, {"m": "hello", "net": VERSION, "rules": BattleRecord.rules_version(), "name": my_name, "pass": _pass if _pass_for == _address else ""})
		changed.emit(), CONNECT_DEFERRED)
	_peer.peer_disconnected.connect(func(_id): _lost(), CONNECT_DEFERRED)
	changed.emit()


## How long the other PC may say nothing before it counts as gone (milliseconds): a slow one may stand still while a battle or the map opens,
## and the network's own patience is five seconds.
const PATIENCE := Vector2i(20000, 40000)


func _be_patient(id: int) -> void:
	var other := _peer.get_peer(id) if _peer != null else null
	if other != null:
		other.set_timeout(0, PATIENCE.x, PATIENCE.y)


## Ends it, on either side. The others are told by the connection closing.
func close() -> void:
	var was := role
	role = Role.OFF
	guests.clear()
	if _peer != null:
		_peer.close()
		_peer = null
	for name in _own_options:
		Game.set(name, _own_options[name])
	_own_options = {}
	_passes.clear()
	_told = ""
	status = ""
	seat = -1
	sheets = []
	fighting = false
	_next = {}
	if link != null and was != Role.OFF:
		link.cut_off()
	if was != Role.OFF:
		changed.emit()


func _exit_tree() -> void:
	close()


## Joining failed, or it is over: the reason stays to be read.
func _give_up(why: String) -> void:
	close()
	note = why
	changed.emit()


func _lost() -> void:
	if role != Role.GUEST:
		return
	if status == "in":
		_leave_battle()
		_give_up(tr("The captain has left, or the connection is lost. The campaign waits in the captain's save."))
	else:
		_give_up(note if note != "" else tr("Nobody answers at %s.") % _address)


func is_host() -> bool:
	return role == Role.HOST


func is_guest() -> bool:
	return role == Role.GUEST


## The captain's: whoever is in, as peers.
func inside() -> Array:
	return guests.keys().filter(func(id): return guests[id]["stage"] == "in")


## Step 40f: the players' numbers of whoever is in.
func seats_taken() -> Array:
	return _seats()


# ------------------------------------------------------------------ pointing (step 40f)

## Points at a place of the map, or a tile of the battle being shared: rings in the player's colour, on everybody's screen.
func point_at(where) -> void:
	if role == Role.OFF or (role == Role.GUEST and status != "in"):
		return
	var message := {"m": "mark", "b": link.number if link != null else 0, "p": seat if role == Role.GUEST else 0, "at": [snappedf(where.x, 0.1), snappedf(where.y, 0.1)]}
	_show_mark(message)
	for id in ([1] if role == Role.GUEST else inside()):
		send(id, message)


func _hear_mark(from: int, message: Dictionary) -> void:
	if _clock - float(guests[from].get("pointed", -9.0)) < 0.3 and _clock >= float(guests[from].get("pointed", -9.0)):
		return  # (nobody points faster than that)
	guests[from]["pointed"] = _clock
	message["p"] = guests[from]["seat"]
	_show_mark(message)
	for id in inside():
		if id != from:
			send(id, message)


func _show_mark(message: Dictionary) -> void:
	var at: Vector2 = CampaignLink._point(message.get("at"), Vector2(-1, -1))
	var player := clampi(int(_number(message.get("p"))), 0, Players.COLORS.size() - 1)
	var here := get_tree().current_scene
	var number := int(_number(message.get("b")))
	if at.x < 0.0 or here == null or not here.is_node_ready():
		return
	if here is WorldMap and number == 0:
		here.show_mark(at, player)
	elif here is Battle and here.link != null and here.link.number == number:
		here.show_mark(Vector2i(at), player)


func asking() -> Array:
	return guests.keys().filter(func(id): return guests[id]["stage"] == "asking")


# ------------------------------------------------------------------ messages

func send(to: int, message: Dictionary) -> void:
	if _peer == null or _peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	if role == Role.HOST and not guests.has(to):
		return
	_peer.set_target_peer(to)
	_peer.transfer_mode = MultiplayerPeer.TRANSFER_MODE_RELIABLE
	var bytes := JSON.stringify(message, "", false, true).to_utf8_buffer()
	sent_bytes += bytes.size()
	_peer.put_packet(bytes)


func _process(delta: float) -> void:
	var real := delta / maxf(Engine.time_scale, 0.01)
	_clock += real
	if _peer == null:
		return
	var held := _peer  # (whatever a message brings about, it is not freed while it works)
	if held.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		_lost()
		return
	held.poll()
	var count := 0
	while _peer != null and _peer.get_available_packet_count() > 0 and count < 200:
		count += 1
		var from := _peer.get_packet_peer()
		var bytes := _peer.get_packet()
		if bytes.size() <= MOST_BYTES:
			var json := JSON.new()
			if json.parse(bytes.get_string_from_utf8()) == OK and json.data is Dictionary and json.data.get("m") is String:
				_receive(from, json.data)
	if role == Role.HOST:
		_look_after_guests()
	elif role == Role.GUEST:
		if status == "connecting" and _clock > CONNECT_TIME:
			_give_up(tr("Nobody answers at %s.") % _address)
		elif not _next.is_empty():
			_open_next(real)


func _receive(from: int, message: Dictionary) -> void:
	var kind: String = message["m"]
	if role == Role.HOST:
		if not guests.has(from):
			return
		var stage: String = guests[from]["stage"]
		if stage == "new" and kind == "hello":
			_hello(from, message)
		elif stage == "in" and kind == "mark":
			_hear_mark(from, message)
		elif stage == "in" and CampaignLink.FROM_FRIENDS.has(kind):
			campaign.hear_guest(from, message)
		elif stage == "in" and link != null and _of_this_battle(message):
			link.hear_guest(from, message)
	elif role == Role.GUEST and from == 1:
		match kind:
			"refused":
				if status == "asking":
					note = _why(message)
					_give_up(note)
			"in":
				if status == "asking":
					status = "in"
					seat = clampi(int(_number(message.get("seat"))), 1, Players.COLORS.size() - 1)
					captain = clean_text(message.get("captain"), Players.NAME_LENGTH)
					_pass = clean_text(message.get("pass"), 64)
					_pass_for = _address
					changed.emit()
			"company":
				if status == "in":
					_hear_company(message)
			"mark":
				if status == "in":
					_show_mark(message)
			"campaign", "part", "tick", "log", "event", "wishes", "cannot":
				if status == "in":
					campaign.hear(message)
			"battle":
				if status == "in" and BattleRecord.can_start(message.get("start")):
					_next = message
					_next_for = 0.0
					link = BattleLink.new(self, false, int(_number(message.get("b"))))
					link.seat = seat
			_:
				if status == "in" and link != null and _of_this_battle(message):
					link.hear_captain(message)


static func _number(value) -> float:
	return value if (value is float or value is int) and absf(value) < 1e9 else 0.0


func _of_this_battle(message: Dictionary) -> bool:
	return int(_number(message.get("b"))) == link.number


func _why(message: Dictionary) -> String:
	match str(message.get("why")):
		"version":
			return tr("The two games are not the same version, and their battles would come out differently. Yours: %s. The captain's: %s. Both need the same copy of the game.") \
				% [version(), clean_text(message.get("version"), 30)]
		"full":
			return tr("Somebody is already playing with the captain.")
	return tr("The captain did not let you in.")


static func version() -> String:
	return "%d-%s" % [VERSION, BattleRecord.rules_version()]


## The version as the windows about playing with a friend show it.
static func version_label() -> Label:
	var l := UIStyle.label(Loc.t("Version of this game: %s") % version(), 13, UIStyle.MUTED)
	l.name = "VersionLabel"
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.tooltip_text = Loc.t("Both games must show the same one. If they do not, send your friend the copy you play.")
	l.mouse_filter = Control.MOUSE_FILTER_PASS
	return l


# ------------------------------------------------------------------ the captain's side

func _hello(from: int, message: Dictionary) -> void:
	var g: Dictionary = guests[from]
	g["name"] = clean_text(message.get("name"), Players.NAME_LENGTH)
	if int(_number(message.get("net"))) != VERSION or message.get("rules") != BattleRecord.rules_version():
		_turn_out(from, {"why": "version", "version": version()})
		said.emit(tr("%s could not join: their game is another version.") % _name_of(from))
		return
	var back = message.get("pass")
	if back is String and _passes.has(back) and not _seats().has(_passes[back]):
		_let_in(from, _passes[back], back)
		return
	if _free_seat() < 0:
		_turn_out(from, {"why": "full"})
		return
	g["stage"] = "asking"
	said.emit(tr("%s wants to join: Esc, then Players, to let them in.") % _name_of(from))
	changed.emit()


func _name_of(id: int) -> String:
	var given := str(guests[id]["name"])
	return given if given != "" else tr("Somebody")


func _seats() -> Array:
	return inside().map(func(id): return guests[id]["seat"])


func _free_seat() -> int:
	for s in range(1, Players.MOST):
		if not _seats().has(s):
			return s
	return -1


## The captain lets in somebody who asked.
func let_in(id: int) -> void:
	if guests.has(id) and guests[id]["stage"] == "asking":
		if _free_seat() < 0:
			_turn_out(id, {"why": "full"})
		else:
			_let_in(id, _free_seat(), Crypto.new().generate_random_bytes(12).hex_encode())


func _let_in(id: int, to_seat: int, pass_word: String) -> void:
	var g: Dictionary = guests[id]
	g["stage"] = "in"
	g["seat"] = to_seat
	_passes[pass_word] = to_seat
	_take_seats()
	if g["name"] != "" and to_seat < Game.players.size():
		Game.players[to_seat] = g["name"]
	send(id, {"m": "in", "seat": to_seat, "pass": pass_word, "captain": Players.name_of(0)})
	_told = ""
	said.emit(tr("%s is here.") % _name_of(id))
	changed.emit()


func turn_away(id: int) -> void:
	if guests.has(id) and guests[id]["stage"] == "asking":
		_turn_out(id, {"why": "no"})


## Told why, and the connection closed a moment later (at once, the reason would be lost with it).
func _turn_out(id: int, why: Dictionary) -> void:
	send(id, {"m": "refused"}.merged(why))
	guests[id]["stage"] = "out"
	guests[id]["since"] = _clock
	changed.emit()


## Each guest has a player of the campaign to be, whatever campaign is open: one played alone is shared out.
func _take_seats() -> void:
	if Game.world == null or link != null:
		return
	for id in inside():
		if int(guests[id]["seat"]) >= Game.players.size():
			var names := Game.players.duplicate()
			while names.size() <= int(guests[id]["seat"]):
				names.append(my_name if names.is_empty() else str(guests[id]["name"]))
			Game.set_players(names)


func _guest_gone(id: int) -> void:
	if not guests.has(id):
		return
	var g: Dictionary = guests[id]
	var name := _name_of(id)
	guests.erase(id)
	if g["stage"] == "in":
		said.emit(tr("%s has left. Their fighters are the captain's to play until they are back.") % name)
		if link != null:
			link.guest_gone(id)
	changed.emit()


func _look_after_guests() -> void:
	for id in guests.keys():
		var g: Dictionary = guests[id]
		if (g["stage"] == "new" and _clock - g["since"] > HELLO_TIME) or (g["stage"] == "out" and _clock - g["since"] > 1.5):
			g["stage"] = "gone"
			_peer.disconnect_peer(id)
	if _clock < COMPANY_TIME:
		return
	_clock_back()
	_take_seats()
	var waiting := inside().filter(func(id): return not campaign.viewers.has(id))  # (whoever sees the map knows it all already)
	if not waiting.is_empty() and (Game.world != null or link != null):
		var now := {"m": "company", "fighting": not Game.pending_battle.is_empty()}
		if Game.pending_battle.is_empty():  # (in a battle their wounds change at every blow: only that it is on)
			now.merge({"day": Game.day(), "gold": Game.gold, "members": Game.company.map(func(m): return m.to_dict())})
		var text := JSON.stringify(now)
		if text != _told:
			_told = text
			for id in waiting:
				send(id, now)


## The clock starts again, and with it the times counted from it.
func _clock_back() -> void:
	for id in guests:
		guests[id]["since"] -= _clock
	_clock = 0.0


# ------------------------------------------------------------------ a friend's side

func _hear_company(message: Dictionary) -> void:
	fighting = message.get("fighting") == true
	if message.get("members") is Array:
		day = int(_number(message.get("day")))
		gold = int(_number(message.get("gold")))
		sheets = []
		for d in message["members"].slice(0, Game.MAX_COMPANY):
			var m: Combatant = BattleRecord.sheet_from_afar(d)
			if m != null:
				sheets.append(m)
	changed.emit()


## The captain's battle opens here as soon as the one before is over on this PC (whoever is behind sees its end first).
func _open_next(real: float) -> void:
	var here := get_tree().current_scene as Battle
	if here != null and here.link != null and here.link != link and here.link.battle != null:
		if here.state != Battle.State.ENDED:
			return
		_next_for += real
		if _next_for < NEXT_BATTLE_TIME:
			return
	freeze_scene()
	var start: Dictionary = _next["start"]
	_next = {}
	note = ""
	if _own_options.is_empty():
		for name in BattleRecord.OPTIONS:
			_own_options[name] = Game.get(name)
	BattleRecord.restore(start)
	go_to(Game.BATTLE_SCENE)


## A battle begins (Battle._ready): the captain's is sent to whoever is in; a friend's is the one that was just sent. The battle keeps the link.
func battle_opens(b: Battle) -> void:
	if role == Role.HOST and b.campaign and not inside().is_empty():
		_battles += 1
		link = BattleLink.new(self, true, _battles)
		for id in inside():
			link.peers[id] = int(guests[id]["seat"])
			send(id, {"m": "battle", "b": _battles, "start": b.record.start})
	elif role != Role.GUEST or link == null or link.battle != null:
		return
	link.battle = b
	b.link = link
	b.add_child(link)
	said.connect(b.hud.net_said)


## A friend's battle is over (or was cut short): to the waiting screen, or straight to the next.
func back_to_waiting(why := "") -> void:
	if why != "":
		note = why
	freeze_scene()
	Game.clear_campaign()
	if _next.is_empty():
		go_to(WAITING_SCENE)
	else:
		_next_for = NEXT_BATTLE_TIME


## Changes the scene at the end of this frame. Several asked for in one (the campaign and a battle arrive together, or the connection
## ends as the map opens): the last one it is.
func go_to(scene: String) -> void:
	if _going == "":
		_go.call_deferred()
	_going = scene


var _going := ""


func _go() -> void:
	var scene := _going
	_going = ""
	get_tree().change_scene_to_file(scene)


## The scene on show stops where it is: the campaign under it is about to change or go, and it stays one more frame.
func freeze_scene() -> void:
	if get_tree().current_scene != null:
		get_tree().current_scene.process_mode = Node.PROCESS_MODE_DISABLED


func _leave_battle() -> void:
	_next = {}
	if get_tree().current_scene is Battle or get_tree().current_scene is WorldMap or _going != "":
		freeze_scene()
		Game.clear_campaign()
		go_to(WAITING_SCENE)
