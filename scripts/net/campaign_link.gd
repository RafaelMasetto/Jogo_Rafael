class_name CampaignLink
extends Node
## Step 40e (docs/coop.md): the captain's campaign, seen on a friend's map. The friend's PC gets it whole, as a save holds it, and from
## then on what changes: several times a second the hour and where everybody is (a "tick"); the company, the purse, a settlement, a band...
## when they are no longer what was last sent (a "part"); each line of the journal as it is written. The friend's copy is only
## looked at: it runs no time, rolls no dice, and is never saved (Game.borrowed).
## Net's child, on both sides.

## Real seconds between two ticks.
const TICK := 0.15
## What a friend's PC has no use for, or gets another way (the hour with the tick, the journal line by line).
const NOT_SENT := ["rng_seed", "rng_state", "event_rng_seed", "event_rng_state", "days_since_event", "encounter_grace", "last_ambush", "world", "time_days",
	"log_lines"]
## What changes at every step of a band or a cart, and comes with the tick or not at all.
const ON_THE_MOVE := ["pos", "path", "idle_left", "repath_left", "mode", "place_left", "attack_left"]
## What a friend may send about the campaign (step 40f): asking to see it, for something to be done (Requests), to stop or go on, what they would
## choose in an event, and which window they have open.
const FROM_FRIENDS := ["look", "ask", "pause", "would", "busy"]
## A move farther than this (map pixels) between two ticks is shown at once, not walked.
const LEAP := 90.0

var net: Net

# The captain's side.
## Who sees the campaign now, and who has asked to: peer -> true.
var viewers := {}
var asks := {}
## What was last sent, by part: a hash of it.
var _sent := {}
var _next_part := 0
var _since_tick := 0.0
var _last_tick := ""
var _way := []
var _world_sent: WorldState = null
## Step 40f. Who has a window open: peer -> which. Time stands still meanwhile, unless the captain goes on (let_go, until they are all closed).
var busy := {}
var let_go := false
var _event_sent := ""

# A friend's side.
## The campaign but its world, as last told (Game.apply_save_dict reads it whole).
var _told := {}
var _goals := {}
var _company_goal := Vector2.ZERO
## What the captain is doing (WorldMap.doing), and whether time stands still.
var doing := ""
## Step 40f: what each player would choose in the event on show: player -> which (on both sides).
var wishes := {}
var _event := {}
var _event_shut := false
var _busy_told := ""


func _init(owner_net: Net) -> void:
	net = owner_net


# ------------------------------------------------------------------ the captain's side

func _process(delta: float) -> void:
	if net.is_guest():
		_say_busy()
		return
	if not net.is_host():
		busy.clear()
		return
	for id in busy.keys():
		if not viewers.has(id):
			busy.erase(id)
	if busy.is_empty():
		let_go = false
	for id in viewers.keys() + asks.keys():
		if not net.inside().has(id):
			viewers.erase(id)
			asks.erase(id)
	if Game.world == null or net.link != null or not Game.pending_battle.is_empty():
		viewers.clear()  # a battle takes everybody off the map; they ask again when they are back
		_event_sent = ""
		return
	if _world_sent != Game.world:  # another campaign was loaded, or begun
		asks.merge(viewers)
	if not asks.is_empty():
		_show_whole()
		return
	if viewers.is_empty():
		return
	_look_at(_next_part)
	_next_part = (_next_part + 1) % (Game.world.towns.size() + 5)
	_since_tick += delta / maxf(Engine.time_scale, 0.01)
	if _since_tick >= TICK:
		_since_tick = 0.0
		_tick()
		_tell_event()


func _tell(message: Dictionary) -> void:
	for id in viewers:
		net.send(id, message)


func _show_whole() -> void:
	for i in Game.world.towns.size() + 5:
		_look_at(i)  # whoever sees it already gets what changed; and what is sent now is what the next changes are measured from
	var whole := Game.to_save_dict()
	for key in NOT_SENT:
		if not ["world", "time_days", "log_lines"].has(key):
			whole.erase(key)
	for id in asks:
		net.send(id, {"m": "campaign", "d": whole})
		viewers[id] = true
	asks.clear()
	_event_sent = ""
	_world_sent = Game.world
	_way = []
	_last_tick = ""


## Sends one part of the campaign if it is not what was last sent. One a frame, so that no frame has to look at it all.
func _look_at(index: int) -> void:
	var w := Game.world
	match index:
		0:
			var now := Game.to_save_dict(false)
			var news := {}
			for key in now:
				if not NOT_SENT.has(key) and _changed(key, _quiet(now[key]) if key == "company" else now[key]):
					news[key] = now[key]
			if not news.is_empty():
				_tell({"m": "part", "what": "game", "d": news})
		1:
			var bands: Array = []
			for p in w.parties:
				var d: Dictionary = p.to_dict()
				if _changed("band %d" % p.id, _still(d)):
					bands.append(d)
			var ids: Array = w.parties.map(func(p): return p.id)
			if _changed("bands", ids) or not bands.is_empty():
				_tell({"m": "part", "what": "bands", "ids": ids, "d": bands})
		2:
			var carts: Array = w.carts.map(func(c): return c.to_dict())
			if _changed("carts", carts.map(_still)):
				_tell({"m": "part", "what": "carts", "d": carts})
		3:
			var lairs: Array = w.lairs.map(func(l): return l.to_dict())
			if _changed("lairs", lairs):
				_tell({"m": "part", "what": "lairs", "d": lairs})
		4:
			if _changed("news", w.news):
				_tell({"m": "part", "what": "news", "d": w.news})
		_:
			if index - 5 < w.towns.size():
				var town: Dictionary = w.towns[index - 5].to_dict()
				if _changed("town %d" % (index - 5), town):
					_tell({"m": "part", "what": "town", "i": index - 5, "d": town})


func _changed(part: String, value) -> bool:
	var now := hash(JSON.stringify(value))
	if _sent.get(part) == now:
		return false
	_sent[part] = now
	return true


## Without what moves all the time.
static func _still(d: Dictionary) -> Dictionary:
	var out := d.duplicate()
	for key in ON_THE_MOVE:
		out.erase(key)
	return out


## The company without what creeps on with every moment of the road (a wound healing by fractions): told when something is seen to change.
static func _quiet(members: Array) -> Array:
	return members.map(func(d):
		var out: Dictionary = d.duplicate()
		out.erase("heal_buffer")
		out["injuries"] = d["injuries"].map(func(inj): return [inj["id"], ceilf(float(inj.get("days_left", 0.0))), inj.get("treated", false)])
		return out)


func _tick() -> void:
	var w := Game.world
	var map := get_tree().current_scene as WorldMap
	var t := {"m": "tick", "t": Game.time_days, "p": _spot(w.player_pos),
		"on": [map.paused, map.camping, map.lying] if map != null else [true, false, false], "do": map.doing() if map != null else "",
		"b": w.parties.map(func(p): return [p.id] + _spot(p.pos)), "c": w.carts.map(func(c): return [c.id] + _spot(c.pos))}
	# The way ahead: whole when it is a new one, then only how much of it is left.
	var way: Array = w.player_path.map(_spot)
	if way.size() > _way.size() or way != _way.slice(_way.size() - way.size()):
		t["way"] = way
	else:
		t["left"] = way.size()
	_way = way
	var text := JSON.stringify(t)
	if text != _last_tick:
		_last_tick = text
		_tell(t)


static func _spot(v: Vector2) -> Array:
	return [snappedf(v.x, 0.1), snappedf(v.y, 0.1)]


## A line of the captain's journal (Game.log_added), in the captain's language.
func line_written(line: String) -> void:
	if net.is_host():
		_tell({"m": "log", "line": line})


## Step 40f: whoever the captain waits for ("" = nobody): a friend with a window open.
func held() -> String:
	if busy.is_empty() or let_go or not net.is_host():
		return ""
	var id = busy.keys()[0]
	return net._name_of(id) if net.guests.has(id) else ""


func hear_guest(from: int, message: Dictionary) -> void:
	if message["m"] == "look":
		asks[from] = true
		return
	if not viewers.has(from) or Game.world == null or not Game.pending_battle.is_empty():
		return
	var player := int(net.guests[from]["seat"])
	var map := get_tree().current_scene as WorldMap
	match str(message["m"]):
		"ask":
			var values = message.get("v")
			Game.log_by = net._name_of(from)
			var done: bool = message.get("k") is String and values is Dictionary and Requests.carry_out_for(player, message["k"], values)
			Game.log_by = ""
			if not done:
				net.send(from, {"m": "cannot"})
				return
			_look_at(0)
			for i in Game.world.towns.size():
				if values is Dictionary and int(Net._number(values.get("town", -1))) == i:
					_look_at(5 + i)
			if map != null:
				map.look_again()
		"pause":
			if map != null and map.friend_pauses():
				map.hud.net_said((tr("%s stops the company.") if map.paused else tr("%s lets the company go on.")) % net._name_of(from))
		"would":
			var choice := int(Net._number(message.get("i")))
			if _event_sent != "" and not Game.event_now.is_empty() and choice >= 0 and choice < Game.event_now["choices"].size():
				wishes[player] = choice
				_tell({"m": "wishes", "w": wishes})
				if map != null:
					map.hud.show_wishes()
		"busy":
			var window := str(message.get("w")).left(20)
			if window == "":
				busy.erase(from)
			else:
				if not busy.has(from):
					let_go = false
				busy[from] = window


## Step 40f: the event the captain has open, each page of it, and when it is over.
func _tell_event() -> void:
	var map := get_tree().current_scene as WorldMap
	var page := {}
	if map != null and map.hud != null and map.hud.modal_kind == "event" and map.hud._event_on_choices:
		page = _plain_event(Game.event_now)
	var text := JSON.stringify(page) if not page.is_empty() else ""
	if text == _event_sent:
		return
	_event_sent = text
	wishes.clear()
	_tell({"m": "event", "e": page})


## An event as another PC needs it to show the same page in its own language.
static func _plain_event(ev: Dictionary) -> Dictionary:
	var out := {}
	for key in ["id", "name", "name2", "name3", "name4", "town_id", "state", "text", "picture", "fallen", "rival_id", "_extra", "crime", "days", "amounts"]:
		if ev.has(key):
			out[key] = ev[key]
	if str(ev.get("id", "")).begins_with("kalinov"):
		out["kalinov"] = Game.kalinov.duplicate()  # step 46d: where, and which night
	if ev.get("recruit") is Combatant:
		out["recruit"] = ev["recruit"].to_dict()
	out["choices"] = ev.get("choices", []).map(func(c):
		var plain := {"text": c.get("text", "")}
		for key in ["_label", "_who", "who", "shows"]:
			if c.has(key):
				plain[key] = c[key]
		return plain)
	return out


# ------------------------------------------------------------------ a friend's side

## Asks for something to be done (Requests).
func request(kind: String, values: Dictionary) -> void:
	net.send(1, {"m": "ask", "k": kind, "v": values})


func ask_pause() -> void:
	net.send(1, {"m": "pause"})


## What this player would choose in the event on show.
func wish(choice: int) -> void:
	net.send(1, {"m": "would", "i": choice})


func shut_event() -> void:
	_event_shut = true


## Which window is open here: the captain's time stands still while one is.
func _say_busy() -> void:
	var map := get_tree().current_scene as WorldMap
	if map == null or not map.is_node_ready() or not Game.borrowed:
		_busy_told = ""
		return
	var window := map.doing()
	if window != _busy_told:
		_busy_told = window
		net.send(1, {"m": "busy", "w": window})
	if window == "" and not _event.is_empty() and not _event_shut:
		map.modal_open = true  # the captain's event, once this player's own window is closed
		map.hud.show_event()


func _hear_event(e) -> void:
	if e is Dictionary and e.get("kalinov") is Dictionary:
		Game.kalinov = Kalinov.clean(e["kalinov"], Game.world)  # step 46d
	var map := get_tree().current_scene as WorldMap
	_event = {}
	_event_shut = false
	wishes = {}
	if e is Dictionary and Events.EVENTS.has(e.get("id")) and e.get("text") is String and e.get("name") is String and e.get("choices") is Array and e["choices"].size() <= 9 \
			and e["choices"].all(func(c): return c is Dictionary and c.get("text") is String and (not c.has("_label") or (c["_label"] is Array and c["_label"].size() == 2))):
		_event = _whole(e)
		if _event.has("recruit"):
			_event["recruit"] = BattleRecord.sheet_from_afar(_event["recruit"])
		if not _event.get("amounts", {}) is Dictionary:
			_event.erase("amounts")
	Game.event_now = _event
	if map == null or not map.is_node_ready():
		return
	if not _event.is_empty() and (map.hud.modal_kind == "event" or not map.modal_open):
		map.modal_open = true
		map.hud.show_event()
	elif _event.is_empty() and map.hud.modal_kind == "event":
		map.modal_open = false
		map.hud.close_modal()


## JSON gives every number back as a float: whole ones are whole again (a price is told as 50, not 50.0).
static func _whole(value):
	if value is float and value == floorf(value) and absf(value) < 1e9:
		return int(value)
	if value is Array:
		return value.map(_whole)
	if value is Dictionary:
		var out := {}
		for key in value:
			out[key] = _whole(value[key])
		return out
	return value


## Asks for the campaign: it comes as soon as the captain is on the map.
func ask() -> void:
	if net.is_guest():
		net.send(1, {"m": "look"})


func hear(message: Dictionary) -> void:
	if message["m"] == "campaign":
		_open(message.get("d"))
		return
	if not Game.borrowed or Game.world == null:
		return
	match str(message["m"]):
		"part":
			_hear_part(message)
		"tick":
			_hear_tick(message)
		"event":
			_hear_event(message.get("e"))
		"wishes":
			wishes = {}
			if message.get("w") is Dictionary:
				for player in message["w"]:
					wishes[int(str(player))] = int(Net._number(message["w"][player]))
			var shown := get_tree().current_scene as WorldMap
			if shown != null and shown.is_node_ready():
				shown.hud.show_wishes()
		"cannot":
			net.said.emit(tr("That cannot be done any more: somebody was quicker, or the company has moved on."))
			var here := get_tree().current_scene as WorldMap
			if here != null and here.is_node_ready():
				here.look_again()
		"log":
			if message.get("line") is String:
				Game.write_line(message["line"].left(2000).replace("[img", "("))


func _open(d) -> void:
	if get_tree().current_scene is Battle or not d is Dictionary or not d.get("world") is Dictionary or not _sheets_hold(d.get("company")):
		return
	d["meta"] = {"version": SaveSystem.SAVE_VERSION}
	if not Game.apply_save_dict(d):
		return  # (nothing has changed: the screen goes on as it was)
	net.freeze_scene()
	Game.borrowed = true
	_told = d.duplicate()
	_told.erase("world")
	_goals = {}
	_company_goal = Game.world.player_pos
	doing = ""
	_event = {}
	wishes = {}
	_busy_told = ""
	net.go_to(Game.WORLD_SCENE)


static func _sheets_hold(members) -> bool:
	return members is Array and members.size() <= Game.MOST_TOLD and members.all(func(m): return BattleRecord.sheet_from_afar(m) != null)


func _hear_part(message: Dictionary) -> void:
	var w := Game.world
	var d = message.get("d")
	match str(message.get("what")):
		"game":
			if not d is Dictionary or (d.has("company") and not _sheets_hold(d["company"])):
				return
			for key in d:
				if _told.has(key) and typeof(d[key]) == typeof(_told[key]):
					_told[key] = d[key]
			_told["time_days"] = Game.time_days
			_told["log_lines"] = Game.log_lines.duplicate()
			Game.apply_save_dict(_told, false)
			Game.event_now = _event
		"bands":
			if not d is Array or not message.get("ids") is Array:
				return
			var by_id := {}
			for p in w.parties:
				by_id[p.id] = p
			for pd in d:
				var band := EnemyParty.from_dict(pd) if pd is Dictionary and pd.get("leader") is Dictionary else null
				if band != null:
					if by_id.has(band.id):
						band.pos = by_id[band.id].pos
					by_id[band.id] = band
			w.parties = message["ids"].map(func(id): return by_id.get(int(Net._number(id)))).filter(func(p): return p != null)
		"carts":
			var were := w.carts
			w.carts = Trade.clean_carts(w, d)
			for c in w.carts:
				if c.id < were.size() and were[c.id].on_road() and c.on_road():
					c.pos = were[c.id].pos
		"lairs":
			if d is Array:
				w.lairs = d.map(func(ld): return Lair.from_dict(ld) if ld is Dictionary else null).filter(func(l): return l != null and w.in_bounds(l.cell))
		"news":
			w.news = Trade.clean_news(d, w.towns.size())
		"town":
			var i := int(Net._number(message.get("i")))
			if d is Dictionary and i >= 0 and i < w.towns.size():
				var town := Town.from_dict(d)
				town.id = i
				w.towns[i] = town
	var map := get_tree().current_scene as WorldMap
	if map != null and map.is_node_ready():
		map.look_again()


func _hear_tick(message: Dictionary) -> void:
	var w := Game.world
	Game.time_days = maxf(0.0, Net._number(message.get("t")))
	Game.update_season()
	doing = str(message.get("do")).left(20)
	_company_goal = _point(message.get("p"), w.player_pos)
	if message.get("way") is Array:
		w.player_path = message["way"].slice(0, 2000).map(func(q): return _point(q, w.player_pos))
	else:
		w.player_path = w.player_path.slice(maxi(0, w.player_path.size() - int(Net._number(message.get("left")))))
	_goals = {}
	for side in ["b", "c"]:
		if message.get(side) is Array:
			for q in message[side]:
				if q is Array and q.size() == 3:
					_goals["%s%d" % [side, int(Net._number(q[0]))]] = _point(q.slice(1), Vector2.ZERO)
	var map := get_tree().current_scene as WorldMap
	var on = message.get("on")
	if map != null and on is Array and on.size() == 3:
		map.paused = on[0] == true
		map.camping = on[1] == true
		map.lying = on[2] == true


static func _point(q, otherwise: Vector2) -> Vector2:
	return Vector2(Net._number(q[0]), Net._number(q[1])) if q is Array and q.size() == 2 else otherwise


## Each frame of the friend's map: everybody walks on to where the last tick had them.
func glide(delta: float) -> void:
	var w := Game.world
	var share := minf(1.0, delta / maxf(Engine.time_scale, 0.01) * 9.0)
	w.player_pos = _towards(w.player_pos, _company_goal, share)
	for p in w.parties:
		p.pos = _towards(p.pos, _goals.get("b%d" % p.id, p.pos), share)
	for c in w.carts:
		c.pos = _towards(c.pos, _goals.get("c%d" % c.id, c.pos), share)


static func _towards(from: Vector2, to: Vector2, share: float) -> Vector2:
	return to if from.distance_to(to) > LEAP or from.distance_to(to) < 0.3 else from.lerp(to, share)
