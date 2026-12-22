class_name Glory
extends RefCounted
## The company's fame (Game.glory): points that only grow, from victories, destroyed lairs and paid
## contracts (more for dangerous ones and for bounties). A failed contract costs reputation, never Glory.
## Each tier pays more and opens better work: stronger targets, castles, better recruits.

## Each tier: the Glory it starts at and its name: how far the company's song has travelled (step 22d).
const TIERS := [[0, "Nameless"], [25, "Talked of in taverns"], [75, "Known on the roads"], [175, "Named in the markets"],
	[350, "Sung in the halls"], [650, "Sung at court"], [1100, "A legend"]]
const ON_THE_ROADS := 2
const IN_THE_MARKETS := 3
const IN_THE_HALLS := 4
const AT_COURT := 5
const LEGEND := 6

## Contract pay grows this much with each tier (Talked of in taverns +8%, A legend +48%).
const PAY_PER_TIER := 0.08

## Glory won: a victory (and per strength of the enemy), a lair destroyed (and per strength), a
## contract paid (and per strength), and on top for a bounty.
const VICTORY := 2
const VICTORY_PER_TIER := 1
const AMBUSH_SHARE := 4.0 / 3.0  # step 36c: a band that ambushed the company and was beaten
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
## Very strong ones from Known on the roads on (castles: from Sung at court on); -1 for no work at all (castles deal
## only with those Sung in the halls and up).
static func max_target_tier(points: int, settlement_kind: String) -> int:
	var t := tier(points)
	if settlement_kind == "castle":
		if t < IN_THE_HALLS:
			return -1
		return 5 if t >= LEGEND else (4 if t >= AT_COURT else 2)
	# Step 23a: deadly targets from Sung in the halls, legendary ones for A legend.
	if t >= LEGEND:
		return 5
	if t >= IN_THE_HALLS:
		return 4
	return 3 if t >= ON_THE_ROADS else 2


## How many more recruits a tavern has for a company this famous (Named in the markets: 1, Sung at court: 2).
static func extra_recruits(points: int) -> int:
	var t := tier(points)
	return 2 if t >= AT_COURT else (1 if t >= IN_THE_MARKETS else 0)


## Experience the recruits come with (Named in the markets 150, then 300, 450 and 600).
static func recruit_xp(points: int) -> int:
	return maxi(0, tier(points) - IN_THE_MARKETS + 1) * 150


## Step 21c: every tier, from where it starts, and what it brings; then what wins Glory.
static func tiers_tip(points: int) -> String:
	var lines: Array = [Glossary.tip("glory")]
	for i in TIERS.size():
		var mark := "▸ " if i == tier(points) else "   "
		lines.append(Loc.t("%s%s (from %d): %s") % [mark, Loc.t(TIERS[i][1]), int(TIERS[i][0]), tier_text(i)])
	lines.append(Loc.t("A victory wins %d (+%d for each step of the enemy's strength), a lair %d (+%d), a contract paid %d (+%d), a bounty %d more.") % [
		VICTORY, VICTORY_PER_TIER, LAIR, LAIR_PER_TIER, CONTRACT, CONTRACT_PER_TIER, BOUNTY])
	return "\n".join(lines)


## What a tier brings, for the Relations window.
static func tier_text(t: int) -> String:
	var parts: Array = []
	if t > 0:
		parts.append(Loc.t("contracts pay +%d%%") % roundi(PAY_PER_TIER * t * 100))
	if t >= LEGEND:
		parts.append(Loc.t("legendary targets"))
	elif t >= IN_THE_HALLS:
		parts.append(Loc.t("deadly targets"))
	else:
		parts.append(Loc.t("very strong targets") if t >= ON_THE_ROADS else Loc.t("targets up to strong"))
	if t >= AT_COURT:
		parts.append(Loc.t("castles offer all their work"))
	elif t >= IN_THE_HALLS:
		parts.append(Loc.t("castles offer work"))
	else:
		parts.append(Loc.t("castles ignore the company"))
	if t >= IN_THE_MARKETS:
		parts.append(Loc.t("more and better recruits"))
	return ", ".join(parts)
