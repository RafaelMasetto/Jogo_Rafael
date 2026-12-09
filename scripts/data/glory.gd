class_name Glory
extends RefCounted
## The company's fame (Game.glory): points that only grow, from victories, destroyed lairs and paid
## contracts (more for dangerous ones and for bounties). A failed contract costs reputation, never Glory.
## Each tier pays more and opens better work: stronger targets, castles, better recruits.

## Each tier: the Glory it starts at and its name.
const TIERS := [[0, "Nobodies"], [25, "Sellswords"], [75, "Known Blades"], [175, "Proven"], [350, "Renowned"],
	[650, "Famous"], [1100, "Legendary"]]
const KNOWN_BLADES := 2
const PROVEN := 3
const RENOWNED := 4
const FAMOUS := 5

## Contract pay grows this much with each tier (Sellswords +8%, Legendary +48%).
const PAY_PER_TIER := 0.08

## Glory won: a victory (and per strength of the enemy), a lair destroyed (and per strength), a
## contract paid (and per strength), and on top for a bounty.
const VICTORY := 2
const VICTORY_PER_TIER := 1
const LAIR := 10
const LAIR_PER_TIER := 3
const CONTRACT := 6
const CONTRACT_PER_TIER := 3
const BOUNTY := 6


static func tier(points: int) -> int:
	var found := 0
	for i in TIERS.size():
		if points >= int(TIERS[i][0]):
			found = i
	return found


static func tier_name(points: int) -> String:
	return Loc.t(TIERS[tier(points)][1])


## The Glory the next tier starts at, or -1 at the top.
static func next_threshold(points: int) -> int:
	var t := tier(points)
	return int(TIERS[t + 1][0]) if t + 1 < TIERS.size() else -1


static func pay_factor(points: int) -> float:
	return 1.0 + PAY_PER_TIER * tier(points)


## The strongest target (EnemyParty.TIER_NAMES index) a settlement offers a company this famous:
## Very strong ones from Known Blades on (castles: from Famous on); -1 for no work at all (castles deal
## only with Renowned companies and up).
static func max_target_tier(points: int, settlement_kind: String) -> int:
	var t := tier(points)
	if settlement_kind == "castle":
		if t < RENOWNED:
			return -1
		return 3 if t >= FAMOUS else 2
	return 3 if t >= KNOWN_BLADES else 2


## How many more recruits a tavern has for a company this famous (Proven: 1, Famous: 2).
static func extra_recruits(points: int) -> int:
	var t := tier(points)
	return 2 if t >= FAMOUS else (1 if t >= PROVEN else 0)


## Experience the recruits come with (Proven 150, Renowned 300, Famous 450, Legendary 600).
static func recruit_xp(points: int) -> int:
	return maxi(0, tier(points) - PROVEN + 1) * 150


## What a tier brings, for the Relations window.
static func tier_text(t: int) -> String:
	var parts: Array = []
	if t > 0:
		parts.append(Loc.t("contracts pay +%d%%") % roundi(PAY_PER_TIER * t * 100))
	parts.append(Loc.t("very strong targets") if t >= KNOWN_BLADES else Loc.t("targets up to strong"))
	if t >= FAMOUS:
		parts.append(Loc.t("castles offer all their work"))
	elif t >= RENOWNED:
		parts.append(Loc.t("castles offer work"))
	else:
		parts.append(Loc.t("castles ignore the company"))
	if t >= PROVEN:
		parts.append(Loc.t("more and better recruits"))
	return ", ".join(parts)
