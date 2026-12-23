class_name BattleReplay
extends Node
## Step 40c: plays a recorded battle again (BattleRecord): gives its orders one by one as the battle asks for them, and holds each
## turn's fingerprint against the recorded one. It is the battle's child, and the battle takes no other orders while it is there.

var battle: Battle
var record := {}
## What went wrong first: the turn's place in the record, what differs, and how it is here ("" = nothing yet).
var fault := ""
var fault_at := -1
## Every order given and the battle over (or, for a record that stops halfway, nothing more to give).
var done := false
var _next := 0
var _checked := 0


func _init(owner_battle: Battle, what: Dictionary) -> void:
	battle = owner_battle
	record = what


func _process(_delta: float) -> void:
	if done:
		return
	check()
	if battle.state == Battle.State.ENDED:
		done = true
		if fault == "" and (_next < record["orders"].size() or battle.record.prints.size() != record["prints"].size()):
			_fail("the battle ended early: %d of %d orders, %d of %d turns" % [_next, record["orders"].size(),
				battle.record.prints.size(), record["prints"].size()])
		_report()
	elif battle.state == Battle.State.PLAYER_INPUT or battle.state == Battle.State.PLACING:
		if _next >= record["orders"].size():
			done = true  # (a record cut short, or a battle left in the middle)
			_report()
			return
		var order: Dictionary = BattleOrder.clean(record["orders"][_next])
		var why := battle.order_refusal(order)
		if why != "":
			_fail("order %d (%s) was refused: %s" % [_next + 1, record["orders"][_next], why])
			done = true
			_report()
			return
		_next += 1
		battle.give_order(order)


## Holds the turns played since the last look against the record.
func check() -> void:
	while _checked < battle.record.prints.size() and fault == "":
		var here: Dictionary = battle.record.prints[_checked]
		var there: Dictionary = record["prints"][_checked] if _checked < record["prints"].size() else {}
		var apart := BattleRecord.differences(there, here)
		if not apart.is_empty():
			var said: Dictionary = battle.record.texts[_checked]
			_fail("round %d, after fighter %d: %s\n%s" % [int(here["round"]), int(here["unit"]), ", ".join(apart),
				"\n".join(apart.filter(func(k): return said.has(k)).map(func(k): return "  here, %s: %s" % [k, said[k]]))])
		_checked += 1


func _fail(text: String) -> void:
	if fault == "":
		fault = text
		fault_at = _checked


func _report() -> void:
	print("REPLAY: %s | orders=%d | turns=%d" % ["the same" if fault == "" else "CAME APART at turn %d: %s" % [fault_at, fault], _next, _checked])
