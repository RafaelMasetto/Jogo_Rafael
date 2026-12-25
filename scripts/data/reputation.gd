class_name Reputation
extends RefCounted
## The company's standing with a settlement or a noble house: -100 to +100, in seven levels from
## Hated to Honored. The values live in Game (town_rep, house_rep); this holds the rules.
## Standing changes pay, prices and the work offered (see Game.price_factor, Game._refresh_contract_offers).

const MIN := -100
const MAX := 100
## Each level: the lowest value in it, its name, the price factor and its colour. Contract pay is
## multiplied by the factor; what the company buys there (recruits, gear) is divided by it, and what it
## sells is multiplied by it.
const LEVELS := [
	[-100, "Hated", 0.9, Color(0.78, 0.26, 0.22)],
	[-59, "Hostile", 0.9, Color(0.86, 0.42, 0.32)],
	[-29, "Distrusted", 0.9, Color(0.86, 0.62, 0.42)],
	[-9, "Neutral", 1.0, Color(0.74, 0.7, 0.62)],
	[10, "Liked", 1.08, Color(0.72, 0.8, 0.56)],
	[30, "Trusted", 1.15, Color(0.56, 0.82, 0.5)],
	[60, "Honored", 1.25, Color(0.95, 0.8, 0.4)],
]
## At this level or below a settlement offers the company no work.
const HOSTILE := 1
## At this level or above a settlement sends its militia to the company's fights near its walls (Allies).
const LIKED := 4
## At this level or above a settlement posts one more offer.
const TRUSTED := 5

## How much each deed changes the standing.
const CONTRACT_DONE := 10        # the settlement that paid; +2 more per strength above Medium
const CONTRACT_DONE_HOUSE := 5   # its house
const RIVALS_COOL := -2          # each rival of that house
const CONTRACT_FAILED := -8      # time ran out
const CONTRACT_FAILED_HOUSE := -4
const LAIR_NEARBY := 3           # every settlement within LAIR_RANGE leagues of a destroyed lair
const LAIR_RANGE := 6
const SOLD_TREASURE := -40       # the settlement owed a stolen treasure the company sold
const SOLD_TREASURE_HOUSE := -20
## The deeds remembered for the Relations screen.
const KEEP_EVENTS := 40


static func level(value: int) -> int:
	var found := 0
	for i in LEVELS.size():
		if value >= int(LEVELS[i][0]):
			found = i
	return found


static func level_name(value: int) -> String:
	return Loc.t(LEVELS[level(value)][1])


static func factor(value: int) -> float:
	return float(LEVELS[level(value)][2])


static func color(value: int) -> Color:
	return LEVELS[level(value)][3]


## Does a settlement with this standing give the company work?
static func offers_work(value: int) -> bool:
	return level(value) > HOSTILE


## Step 21c: every level, from where it starts, and what it does: "Liked (from +10): contract pay ×1.08, prices ÷1.08;
## its militia fight beside the company."
static func levels_tip() -> String:
	var lines: Array = [Glossary.tip("standing")]
	for i in LEVELS.size():
		var f := float(LEVELS[i][2])
		var line := Loc.t("%s (from %+d): contract pay and sales ×%.2f, purchases ÷%.2f") % [Loc.t(LEVELS[i][1]), int(LEVELS[i][0]), f, f]
		if i <= HOSTILE:
			line += "; " + Loc.t("no work offered")
		if i >= LIKED:
			line += "; " + Loc.t("its militia fight beside the company")
		if i >= TRUSTED:
			line += "; " + Loc.t("one more contract offered")
		lines.append(line)
	lines.append(Loc.t("A contract done raises it by %d with the settlement and %d with its house (rivals of that house lose %d); a contract failed costs %d and %d; a lair destroyed nearby gives %d.") % [
		CONTRACT_DONE, CONTRACT_DONE_HOUSE, -RIVALS_COOL, -CONTRACT_FAILED, -CONTRACT_FAILED_HOUSE, LAIR_NEARBY])
	return "\n".join(lines)


## "Liked (+14)".
static func text(value: int) -> String:
	return "%s (%+d)" % [level_name(value), value]


## What a deed was, for the Relations screen ("why" in Game.reputation_events).
static func why_text(why: String) -> String:
	match why:
		"contract_done":
			return Loc.t("a contract fulfilled")
		"contract_failed":
			return Loc.t("a contract failed")
		"sold_treasure":
			return Loc.t("a stolen treasure sold")
		"lair_destroyed":
			return Loc.t("a lair destroyed nearby")
		"place_saved":
			return Loc.t("robbers driven from what feeds or arms them")
		"banner_returned":
			return Loc.t("a stolen banner back in noble hands")
		"grave_goods":
			return Loc.t("grave goods sold in the market")
		"kalinov_night":  # step 46d
			return Loc.t("a night held at the bridge")
		"kalinov_won":
			return Loc.t("the Chudo-Yudo killed")
		"kalinov_told":
			return Loc.t("the tale of the Chudo-Yudo")
		"kalinov_missed":
			return Loc.t("nobody on the bridge")
		"cart_saved":
			return Loc.t("a merchant's cart saved from robbers")
		"beasts":  # step 43e
			return Loc.t("the beasts the company leads")
		"alms":  # step 42c
			return Loc.t("alms for the poor")
		"rival_served":
			return Loc.t("serving a rival house")
	return why
