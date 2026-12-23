class_name BattleOrder
extends RefCounted
## Step 40c (docs/coop.md): an order of the player's in a battle, as plain data that can be recorded and, later, sent to another
## PC: {"do": kind, "unit": whose turn it is...}. Fighters are named by their number (Battle.number_of), never by a place
## in a list; tiles are [x, y]. Battle.give_order is the one way in, whoever gives it: the mouse, a key, a record played again.
## The AI calls the battle directly, because it decides the same on every PC.

## Each kind and what it needs. "use" may also have a "target" (a fighter) or a "cell" (a tile), as its action asks.
const KINDS := {
	"move": ["unit", "cell"],
	"strike": ["unit", "target"],  # the weapon's own blow, walking there first (Battle.strike_plan)
	"use": ["unit", "id"],
	"bag": ["unit", "index"],
	"wait": ["unit"],
	"end": ["unit"],
	"auto": ["unit"],  # step 44d: the AI plays the rest of this turn
	"retreat": ["unit"],
	"place": ["unit", "cell"],  # step 36e: before the first round of the company's own ambush
	"begin": [],
}
const OPTIONAL := {"use": ["target", "cell"]}
const MOST := 1000000


## An order as it may be played, or {} if it is none: only the known kinds and fields, each of its type. What comes from
## a file or another PC is never trusted further than this (whether it is allowed now is Battle.order_refusal's).
static func clean(raw) -> Dictionary:
	if not raw is Dictionary or not raw.get("do") is String or not KINDS.has(raw["do"]):
		return {}
	var kind: String = raw["do"]
	var out := {"do": kind}
	for key in KINDS[kind]:
		var value = _field(key, raw.get(key))
		if value == null:
			return {}
		out[key] = value
	for key in OPTIONAL.get(kind, []):
		if raw.has(key):
			var value = _field(key, raw[key])
			if value == null:
				return {}
			out[key] = value
	return out


static func _field(key: String, value):
	match key:
		"id":
			return value if value is String and GameData.ACTIONS.has(value) else null
		"cell":
			if value is Array and value.size() == 2 and _whole(value[0]) and _whole(value[1]):
				return [int(value[0]), int(value[1])]
			return null
	return int(value) if _whole(value) else null


## A whole number of a sane size (JSON gives every number back as a float).
static func _whole(value) -> bool:
	return (value is int or value is float) and absf(value) <= MOST and float(value) == floorf(value)


static func cell_of(order: Dictionary) -> Vector2i:
	return Vector2i(order["cell"][0], order["cell"][1]) if order.has("cell") else Battle.NO_CELL
