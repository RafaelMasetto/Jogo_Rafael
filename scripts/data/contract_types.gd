class_name ContractTypes
extends RefCounted
## The kinds of contract a settlement posts (see Game._make_offer), what each pays and the marker
## that shows its target on the map, on the board and in the journal.
##   warband: deal with a warband, any settlement;
##   hunt: a wolf pack, spider brood or sounder of boars (beasts), villages;
##   bounty: the named chief of a warband must fall, towns, cities and castles;
##   lair: destroy a lair, cities and castles;
##   stolen: a warband carries off a named treasure: beat it and carry the treasure back (or sell it
##     elsewhere for more, and that settlement never forgets), towns and villages;
##   rescue: a warband or a lair holds people taken from the settlement: free them and bring them home
##     (they slow the company a little on the way), villages;
##   caravan: guard a merchant's caravan to another settlement, towns and cities;
##   escort: bring an important person (a noble, a priest or a reeve) safely to another settlement,
##     towns, cities and castles;
##   cargo: carry a valuable cargo (a strongbox, silver, a relic) to another settlement, towns, cities and
##     castles; its wagon stands among the company in battle, and the cargo is lost if it is broken open
##     or the company retreats; thieves hear of it and give chase from farther away.
##   defense: a raid is coming: a warband marches on the settlement and arrives on a known day; beat it on
##     the road or at the walls (with the militia), villages and towns. If it finds the settlement
##     undefended, it sacks it: no recruits or market for SACK_DAYS days, and the contract fails.
##   clear: a band sits in one of the settlement's attachments ("place", Attachments; step 32c): drive it out;
##   bring: the settlement lacks a ware ("ware", Trade.WARES): bring "units" of supplies made of it (step 32c). No enemy; the
##     goods are handed over in its window (Game.hand_over).
## Escorts (caravan, escort, cargo) have no warband or lair as their target but a destination ("dest_id"):
## the client and their guards walk with the company and fight beside it (Allies); the client must
## live (a VIP in battle). The pay comes on arrival; a fallen client loses the contract at once.

## "name": shown on the board and in the journal. "pay": multiplies the usual pay. "bonus": gold on top.
## "extra_days": more time than the distance alone gives. "color": its marker's colour.
const TYPES := {
	"warband": {"desc": "Deal with a warband: beat it, wherever it goes.", "name": "Warband", "pay": 1.0, "bonus": 0, "extra_days": 0, "color": Color(0.95, 0.76, 0.3)},
	"hunt": {"desc": "Hunt a wolf pack, a spider brood or a sounder of boars down.", "name": "Beast hunt", "pay": 0.85, "bonus": 0, "extra_days": 0, "color": Color(0.78, 0.6, 0.36)},
	"bounty": {"desc": "The named chief of a warband must fall; the rest of the band is up to you.", "name": "Bounty", "pay": 1.3, "bonus": 60, "extra_days": 1, "color": Color(0.88, 0.36, 0.3)},
	"lair": {"desc": "Destroy a lair, its garrison and all.", "name": "Clear a lair", "pay": 1.35, "bonus": 80, "extra_days": 2, "color": Color(0.9, 0.55, 0.25)},
	"stolen": {"desc": "Beat the warband that carries off a treasure, and bring the treasure back (or sell it elsewhere, for more, and that settlement never forgets).", "name": "Stolen goods", "pay": 1.1, "bonus": 40, "extra_days": 0, "color": Color(0.62, 0.74, 0.88)},
	"rescue": {"desc": "Free the people a warband or a lair holds, and bring them home; they slow the company a little on the way.", "name": "Rescue", "pay": 1.15, "bonus": 40, "extra_days": 1, "color": Color(0.62, 0.84, 0.56)},
	"caravan": {"desc": "Guard a merchant's caravan to another settlement; its guards fight beside the company.", "name": "Caravan guard", "pay": 1.0, "bonus": 30, "extra_days": 1, "color": Color(0.86, 0.72, 0.42)},
	"escort": {"desc": "Bring an important person safely to another settlement; if they fall, the contract is lost.", "name": "Bodyguard", "pay": 1.15, "bonus": 50, "extra_days": 1, "color": Color(0.78, 0.62, 0.86)},
	"cargo": {"desc": "Carry a valuable cargo to another settlement; its wagon stands among the company in battle, and thieves give chase from farther away.", "name": "Valuable cargo", "pay": 1.25, "bonus": 60, "extra_days": 0, "color": Color(0.72, 0.76, 0.8)},
	"defense": {"desc": "A raid is coming on a known day: beat it on the road or at the walls, or the settlement is sacked.", "name": "Defense", "pay": 1.2, "bonus": 40, "extra_days": 0, "color": Color(0.84, 0.46, 0.36)},
	"clear": {"desc": "A band sits in what makes one of the settlement's wares, and nobody can work: drive it out.", "name": "Drive them out", "pay": 1.15, "bonus": 40, "extra_days": 2, "color": Color(0.93, 0.62, 0.3)},
	"bring": {"desc": "The settlement lacks something and pays well over the price: bring it from where there is plenty.", "name": "Bring goods", "pay": 1.0, "bonus": 0, "extra_days": 0, "color": Color(0.66, 0.78, 0.5)},
}
## Step 32c: a settlement's own trouble (Game._offer_help): posted on top of the work a board usually has.
const HELP := ["clear", "bring"]
## Step 32c: the days to bring what a settlement asks for.
const BRING_DAYS := 8
const ORDER := ["warband", "hunt", "bounty", "lair", "stolen", "rescue", "caravan", "escort", "cargo", "defense", "clear", "bring"]

## Which kinds of contract each kind of settlement posts.
const BY_SETTLEMENT := {
	"village": ["hunt", "rescue", "stolen", "warband", "defense"],
	"town": ["bounty", "stolen", "warband", "hunt", "caravan", "escort", "cargo", "defense"],
	"city": ["lair", "bounty", "warband", "caravan", "escort", "cargo"],
	"castle": ["lair", "bounty", "warband", "escort", "cargo"],
}

## Factions whose bands are beasts (hunted, never paid off as warbands), that have a named chief
## (bounties), that steal and that take captives.
const BEASTS := ["wolves", "spiders", "boars", "ants", "birds"]  # step 26: the boars; step 29: the gold ants
const CHIEFS := ["bandits", "orcs", "goblins"]
const THIEVES := ["bandits", "orcs", "goblins"]
const SLAVERS := ["bandits", "orcs", "goblins"]

## The treasures a warband carries off ("the silver chalice"); the contract keeps the index.
const TREASURES := ["the silver chalice", "the reliquary of the shrine", "the tithe chest", "the council's seal",
	"the elder's ancestral sword", "the bridal crown", "the horn of the mead hall", "the book of names"]
## Selling a stolen treasure pays this much more than bringing it back.
const SALE_FACTOR := 1.75
## The company's pace while captives travel with it.
const CAPTIVE_PACE := 0.85

## The kinds of escort: the client (or the cargo's wagon) travels with the company to a destination.
const ESCORTS := ["caravan", "escort", "cargo"]
## The company's pace while it escorts a caravan or a client.
const ESCORT_PACE := 0.85
## How far a destination may be, in leagues.
const ESCORT_MIN_LEAGUES := 3
const ESCORT_MAX_LEAGUES := 9
## Who hires a bodyguard, by the kind of settlement giving the contract (class ids).
const ESCORT_CLIENTS := {"town": ["priest", "reeve"], "city": ["noble", "priest"], "castle": ["noble"]}
## Who guards the client: caravan guards for a caravan, men-at-arms for a bodyguard's client; how many.
const ESCORT_GUARDS := {"caravan": ["caravan_guard", Vector2i(2, 3)], "escort": ["man_at_arms", Vector2i(1, 2)],
	"cargo": ["", Vector2i(0, 0)]}
## What a valuable cargo is ("the tax chest"); the offer keeps the index.
const CARGOES := ["a sealed strongbox", "a load of silver", "a holy relic", "the tax chest", "the guild's gold",
	"a chest of spices", "the bishop's plate", "a casket of gems"]
## Thieves (THIEVES) notice a company carrying a valuable cargo from this much farther away.
const CARGO_DETECT := 1.6
## A raid (defense): it arrives this many days after the contract is taken; it sets out this many leagues
## away; a settlement it sacks has no recruits or market for SACK_DAYS days.
const RAID_DAYS := Vector2i(3, 5)
const RAID_LEAGUES := Vector2i(4, 6)
const SACK_DAYS := 5
## Who raids a settlement.
const RAIDERS := ["bandits", "bandits", "orcs", "goblins"]
## How often a village or town that posts new offers has news of a raid coming (a defense offer).
const RAID_CHANCE := 0.35
## Who watches the road for an escort (one warband is sent to waylay it).
const ROAD_WATCHERS := ["bandits", "bandits", "orcs", "goblins"]


static func type_of(d: Dictionary) -> String:
	var t := str(d.get("type", "warband"))
	return t if TYPES.has(t) else "warband"


static func type_name(type: String) -> String:
	return Loc.t(TYPES.get(type, TYPES["warband"])["name"])


## Step 21c: what a kind of contract asks, in a sentence.
static func type_desc(type: String) -> String:
	return Loc.t(str(TYPES.get(type, {}).get("desc", "")))


static func color(type: String) -> Color:
	return TYPES.get(type, TYPES["warband"])["color"]


static func treasure_name(index: int) -> String:
	return Loc.t(TREASURES[posmod(index, TREASURES.size())])


## Does a contract of this kind target a lair (and not a warband on the move)?
static func targets_lair(d: Dictionary) -> bool:
	return int(d.get("lair_id", -1)) >= 0


## Goods to bring to the settlement that asks for them (step 32c)?
static func is_bring(d: Dictionary) -> bool:
	return type_of(d) == "bring"


## Is it an escort (a caravan or a bodyguard), whose target is a destination?
static func is_escort(d: Dictionary) -> bool:
	return ESCORTS.has(type_of(d))


## A raid on the settlement that gives the contract (defense)?
static func is_defense(d: Dictionary) -> bool:
	return type_of(d) == "defense"


static func cargo_name(index: int) -> String:
	return Loc.t(CARGOES[posmod(index, CARGOES.size())])


## The kinds of contract a warband of this faction can be the target of.
static func party_types(faction: String, has_chief: bool) -> Array:
	if BEASTS.has(faction):
		return ["hunt"]
	var out: Array = ["warband"]
	if has_chief and CHIEFS.has(faction):
		out.append("bounty")
	if THIEVES.has(faction):
		out.append("stolen")
	if SLAVERS.has(faction):
		out.append("rescue")
	return out


## The kinds of contract a lair of this faction can be the target of.
static func lair_types(faction: String) -> Array:
	var out: Array = ["lair"]
	if SLAVERS.has(faction):
		out.append("rescue")
	return out


## Draws a contract's marker centred on "c": a diamond (warband), a claw-like triangle pointing down
## (hunt), a ringed cross (bounty), a square (lair), a coin (stolen goods), a ring (rescue), a cart wheel
## (caravan), a crown (escort), a strongbox (cargo), a shield (defense), a flame (clear) or a sack (bring).
## "r" is about half its width.
static func draw_marker(ci: CanvasItem, type: String, c: Vector2, r := 7.0) -> void:
	var col := color(type)
	var dark := Color(0.06, 0.04, 0.03)
	match type:
		"hunt":
			var tri := PackedVector2Array([c + Vector2(-r, -r * 0.75), c + Vector2(r, -r * 0.75), c + Vector2(0, r)])
			ci.draw_colored_polygon(tri, col)
			tri.append(tri[0])
			ci.draw_polyline(tri, dark, 1.0, true)
		"bounty":
			ci.draw_arc(c, r * 0.8, 0.0, TAU, 20, col, 2.5, true)
			ci.draw_line(c + Vector2(-r, 0), c + Vector2(r, 0), col, 2.0, true)
			ci.draw_line(c + Vector2(0, -r), c + Vector2(0, r), col, 2.0, true)
		"lair":
			var s := r * 0.8
			ci.draw_rect(Rect2(c - Vector2(s, s), Vector2(s, s) * 2.0), col)
			ci.draw_rect(Rect2(c - Vector2(s, s), Vector2(s, s) * 2.0), dark, false, 1.0)
		"stolen":
			ci.draw_circle(c, r * 0.85, col)
			ci.draw_arc(c, r * 0.85, 0.0, TAU, 20, dark, 1.0, true)
			ci.draw_arc(c, r * 0.45, 0.0, TAU, 14, dark, 1.0, true)
		"rescue":
			ci.draw_arc(c, r * 0.75, 0.0, TAU, 20, col, 3.0, true)
		"caravan":
			# A cart wheel.
			ci.draw_arc(c, r * 0.8, 0.0, TAU, 20, col, 2.5, true)
			for k in 3:
				var a := k * PI / 3.0
				ci.draw_line(c - Vector2(cos(a), sin(a)) * r * 0.8, c + Vector2(cos(a), sin(a)) * r * 0.8, col, 1.5, true)
		"cargo":
			# A strongbox: a box with its lid and a lock.
			var box := Rect2(c + Vector2(-r, -r * 0.6), Vector2(r * 2.0, r * 1.4))
			ci.draw_rect(box, col)
			ci.draw_rect(box, dark, false, 1.0)
			ci.draw_line(c + Vector2(-r, -r * 0.1), c + Vector2(r, -r * 0.1), dark, 1.0)
			ci.draw_rect(Rect2(c + Vector2(-1.5, -r * 0.25), Vector2(3, 4)), dark)
		"clear":
			# A flame.
			var flame := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.45, -r * 0.2), c + Vector2(r * 0.8, r * 0.3), c + Vector2(r * 0.4, r),
				c + Vector2(-r * 0.4, r), c + Vector2(-r * 0.8, r * 0.3), c + Vector2(-r * 0.35, 0)])
			ci.draw_colored_polygon(flame, col)
			flame.append(flame[0])
			ci.draw_polyline(flame, dark, 1.0, true)
		"bring":
			# A sack, tied at the neck.
			ci.draw_circle(c + Vector2(0, r * 0.25), r * 0.75, col)
			ci.draw_arc(c + Vector2(0, r * 0.25), r * 0.75, 0.0, TAU, 18, dark, 1.0, true)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.35, -r), Vector2(r * 0.7, r * 0.5)), col)
			ci.draw_line(c + Vector2(-r * 0.45, -r * 0.45), c + Vector2(r * 0.45, -r * 0.45), dark, 1.5)
		"defense":
			# A shield.
			var shield := PackedVector2Array([c + Vector2(-r * 0.85, -r * 0.8), c + Vector2(r * 0.85, -r * 0.8),
				c + Vector2(r * 0.85, r * 0.1), c + Vector2(0, r), c + Vector2(-r * 0.85, r * 0.1)])
			ci.draw_colored_polygon(shield, col)
			shield.append(shield[0])
			ci.draw_polyline(shield, dark, 1.0, true)
		"escort":
			# A crown.
			var crown := PackedVector2Array([c + Vector2(-r, r * 0.6), c + Vector2(-r, -r * 0.5), c + Vector2(-r * 0.45, 0),
				c + Vector2(0, -r * 0.8), c + Vector2(r * 0.45, 0), c + Vector2(r, -r * 0.5), c + Vector2(r, r * 0.6)])
			ci.draw_colored_polygon(crown, col)
			crown.append(crown[0])
			ci.draw_polyline(crown, dark, 1.0, true)
		_:
			var pts := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.86, 0), c + Vector2(0, r), c + Vector2(-r * 0.86, 0)])
			ci.draw_colored_polygon(pts, col)


## A small control showing a contract's marker (for labels on the board and in the journal).
static func marker_icon(type: String, size := 18.0, faded := false) -> Control:
	var icon := Control.new()
	icon.custom_minimum_size = Vector2(size, size)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if faded:
		icon.modulate = Color(1, 1, 1, 0.55)
	icon.tooltip_text = type_name(type)
	icon.draw.connect(func(): draw_marker(icon, type, icon.size / 2.0, size * 0.38))
	return icon
