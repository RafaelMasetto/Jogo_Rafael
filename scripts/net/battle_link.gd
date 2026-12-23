class_name BattleLink
extends Node
## Step 40d (docs/coop.md): one battle played on two PCs. Each plays it by itself; only orders travel. A friend's order goes to
## the captain's PC, which checks it as any other, plays it and sends it to everybody with its number; every PC, the friend's own too, plays
## the orders in that order, at its own speed. After each turn the friend's PC sends its fingerprint (BattleRecord): if it is
## not the captain's, the two games have come apart, and the captain's goes on alone.
##
## Made by Net when the battle is sent or arrives; the battle's child once it is open (Battle.link).

## A friend's orders waiting for the captain's PC to be ready for them: no more than this.
const MOST_ASKED := 30
## Where a battle that came apart is kept, on both PCs, to find the fault.
const APART_PATH := "user://came_apart.json"

var net: Net
var battle: Battle = null
var hosting := false
var number := 0
## The orders played here so far.
var played := 0

# The captain's side.
## Who is in this battle: peer -> their player's number.
var peers := {}
var _asked: Array = []
## Their fingerprints not yet looked at: peer -> [print, ...], and how many have been.
var _prints := {}
var _looked := {}

# A friend's side.
var seat := -1
## An order given here has not come back yet: no other is taken meanwhile.
var waiting := false
var _to_play: Array = []
var _heard := 0
var _told := 0
var _put_out := ""


func _init(owner_net: Net, is_captain: bool, battle_number: int) -> void:
	net = owner_net
	hosting = is_captain
	number = battle_number


## Is this player's to be played at this PC? The captain also plays for whoever is not in the battle.
func plays_here(player: int) -> bool:
	return not peers.values().has(player) if hosting else player == seat


## An order given at this PC: played at once at the captain's; from a friend's it is asked of the captain's.
func order(o: Dictionary) -> void:
	if hosting:
		battle.give_order(o)
	elif not waiting:
		waiting = true
		net.send(1, {"m": "order", "b": number, "after": played, "o": o})
		battle.hands_changed()


## The battle has just taken an order (Battle.give_order), before it is played.
func took(o: Dictionary) -> void:
	if hosting:
		for id in peers:
			net.send(id, {"m": "play", "b": number, "n": played, "o": o})
	played += 1


func _process(_delta: float) -> void:
	if battle == null or not battle.is_node_ready():
		return
	if hosting:
		_answer()
		for id in peers.keys():
			_compare(id)
	elif _put_out != "":
		_out(_put_out)
	else:
		_play()
		while battle != null and _told < battle.record.prints.size():
			net.send(1, {"m": "print", "b": number, "n": _told, "p": battle.record.prints[_told]})
			_told += 1


func _ready_for(o: Dictionary) -> bool:
	return battle.state == (Battle.State.PLACING if o.get("do") == "place" or o.get("do") == "begin" else Battle.State.PLAYER_INPUT)


# ------------------------------------------------------------------ the captain's side

func hear_guest(from: int, message: Dictionary) -> void:
	if not peers.has(from):
		return
	match str(message["m"]):
		"order":
			if _asked.size() < MOST_ASKED:
				_asked.append([from, int(Net._number(message.get("after"))), BattleOrder.clean(message.get("o"))])
			else:
				net.send(from, {"m": "no", "b": number})
		"print":
			if message.get("p") is Dictionary and message["p"].get("parts") is Dictionary:
				_prints.get_or_add(from, []).append(message["p"])
		"apart":
			come_apart(from, "an order was refused there")


## A friend's orders, once this PC is where theirs was when they gave them: they wait only while the battle here is still moving. Whatever
## cannot be played then is refused, so that nothing sent can hold up the orders behind it. One given before the captain's own came (a
## retreat) is too late.
func _answer() -> void:
	while not _asked.is_empty():
		var ask: Array = _asked[0]
		var o: Dictionary = ask[2]
		if battle.state == Battle.State.BUSY and peers.has(ask[0]):
			return  # still on the way there
		_asked.pop_front()
		if not peers.has(ask[0]):
			continue
		var late: bool = int(ask[1]) != played and o.get("do") != "place"
		if late or not battle.give_order(o, peers[ask[0]]):
			net.send(ask[0], {"m": "no", "b": number})


func _compare(id: int) -> void:
	var theirs: Array = _prints.get(id, [])
	while not theirs.is_empty() and int(_looked.get(id, 0)) < battle.record.prints.size():
		var at := int(_looked.get(id, 0))
		_looked[id] = at + 1
		var apart := BattleRecord.differences(battle.record.prints[at], theirs.pop_front())
		if not apart.is_empty():
			come_apart(id, "turn %d: %s" % [at, ", ".join(apart)])
			return


## The two games are no longer the same battle: this one goes on, all the company in the captain's hands.
func come_apart(id: int, why: String) -> void:
	if not peers.has(id):
		return
	print("CAME APART: ", why)
	battle.record.write(APART_PATH)
	net.send(id, {"m": "apart", "b": number})
	peers.erase(id)
	net.said.emit(tr("The two games no longer agree about this battle. It goes on here, with the whole company in the captain's hands; the campaign is not touched."))
	battle.hands_changed()


## The captain does not wait for a friend who gives no orders (gone from their PC, say): this battle is the captain's to finish, and the friend
## joins the next.
func play_on_alone() -> void:
	for id in peers.keys():
		net.send(id, {"m": "taken", "b": number})
	peers.clear()
	battle.hands_changed()


func guest_gone(id: int) -> void:
	if peers.erase(id) and battle != null:
		battle.hands_changed()


# ------------------------------------------------------------------ a friend's side

func hear_captain(message: Dictionary) -> void:
	match str(message["m"]):
		"play":
			if int(Net._number(message.get("n"))) == _heard:
				_heard += 1
				_to_play.append(BattleOrder.clean(message.get("o")))
		"no":
			waiting = false
			if battle != null:
				battle.hands_changed()
		"apart":
			_apart()
		"taken":
			_out(tr("The captain finishes that battle without you. You join the next one."))


func _play() -> void:
	while not _to_play.is_empty() and (_to_play[0].is_empty() or _ready_for(_to_play[0])):
		var o: Dictionary = _to_play.pop_front()
		waiting = false
		if not battle.give_order(o):
			print("CAME APART: the captain's order %s was refused here: %s" % [o, battle.order_refusal(o)])
			net.send(1, {"m": "apart", "b": number})
			_apart()
			return


func _apart() -> void:
	if battle != null and battle.state == Battle.State.ENDED:
		return
	if battle != null and battle.record != null:
		battle.record.write(APART_PATH)
	_out(tr("The two games no longer agreed about that battle: the captain finishes it alone. You join the next one."))


## Out of this battle before its end, to wait for the next. The word may come before the battle has opened here (a slow PC): it is kept until then.
func _out(why: String) -> void:
	if battle == null or not battle.is_node_ready():
		_put_out = why
		return
	if battle.state == Battle.State.ENDED:
		return
	battle = null
	net.back_to_waiting(why)


## The connection is closed: at the captain's the battle goes on, with everybody in the captain's hands.
func cut_off() -> void:
	peers.clear()
	if hosting and battle != null and battle.is_inside_tree():
		battle.hands_changed()


func _exit_tree() -> void:
	if net != null and net.link == self:
		net.link = null
