class_name NobleHouse
extends RefCounted
## A noble house: holds castles and the settlements around them (its domain),
## with friends and rivals among the other houses.
## Domains are fixed for now (see WorldState._assign_domains()); wars may move them later.

## Relation with another house.
const RIVAL := -1
const NEUTRAL := 0
const ALLY := 1
const RELATION_NAMES := {RIVAL: "Rival", NEUTRAL: "Neutral", ALLY: "Ally"}

## Heraldic charges (drawn by PixelArt.sigil_texture).
const SIGILS := ["lion", "eagle", "tower", "boar", "stag", "wolf", "ship", "crown"]
## Pairs of heraldic colours: [field, charge].
const COLORS := [
	["9e2a2a", "e8c95a"], ["2a4a8a", "e6e6e6"], ["2f6b35", "e8c95a"], ["26252c", "e6e6e6"],
	["6a2a7a", "e8c95a"], ["c06a20", "26252c"], ["e6e6e6", "9e2a2a"], ["2a7a86", "e6e6e6"],
]

var id := 0
var display_name := ""
var sigil := "lion"
var color := Color("9e2a2a")
var charge_color := Color("e8c95a")
## Index of the seat (a castle) in WorldState.towns.
var seat := -1
## Other house id -> RIVAL, NEUTRAL or ALLY.
var relations := {}


func relation_with(other_id: int) -> int:
	return int(relations.get(other_id, NEUTRAL))


func rivals() -> Array:
	var out: Array = []
	for other in relations:
		if int(relations[other]) == RIVAL:
			out.append(int(other))
	return out


func to_dict() -> Dictionary:
	var rel := {}
	for other in relations:
		rel[str(other)] = int(relations[other])
	return {
		"id": id,
		"name": display_name,
		"sigil": sigil,
		"color": color.to_html(false),
		"charge_color": charge_color.to_html(false),
		"seat": seat,
		"relations": rel,
	}


static func from_dict(d: Dictionary) -> NobleHouse:
	var h := NobleHouse.new()
	h.id = int(d.get("id", 0))
	h.display_name = str(d.get("name", "House"))
	h.sigil = str(d.get("sigil", "lion"))
	if not h.sigil in SIGILS:
		h.sigil = "lion"
	h.color = Color.from_string(str(d.get("color", "9e2a2a")), Color("9e2a2a"))
	h.charge_color = Color.from_string(str(d.get("charge_color", "e8c95a")), Color("e8c95a"))
	h.seat = int(d.get("seat", -1))
	var rel = d.get("relations", {})
	if rel is Dictionary:
		for key in rel:
			h.relations[int(key)] = clampi(int(rel[key]), RIVAL, ALLY)
	return h
