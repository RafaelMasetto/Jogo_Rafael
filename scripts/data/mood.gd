class_name Mood
extends RefCounted
## The company's mood (step 15a, docs/events.md): how each member feels about the company, apart from battle morale.
## A number from 0 to 100 on each member (Combatant.mood), shown as a word and a colour. Paydays, battles, inns,
## wounds, deaths and levels move it (Game calls change() and change_all()); each day it drifts back toward DRIFT_TO.
## Numbers are *draft*, to tune in play.

const START := 60
const MAX := 100
## The levels: the mood each starts at, its name and its colour. Below the last, the member is Ready to quit.
const LEVELS := [[60, "Content", Color(0.55, 0.85, 0.5)], [40, "Restless", Color(0.9, 0.82, 0.45)],
	[20, "Unhappy", Color(0.95, 0.6, 0.35)], [0, "Ready to quit", Color(1.0, 0.42, 0.38)]]
const CONTENT := 0
const RESTLESS := 1
const UNHAPPY := 2
const READY_TO_QUIT := 3

## What moves it (draft). Positive lifts it, negative lowers it.
const PAID := 1               # a payday met
const UNPAID := -20           # a payday missed (Grasping x1.5, Thrifty x0.5)
const VICTORY := 5            # a battle won
const HARD_VICTORY := 8       # won against a strong warband (tier 2 and up) or at a lair
const RETREAT := -6           # the company withdrew (Brave x0.5)
const DEFEAT := -10           # lost the battle (Brave x0.5)
const COMRADE_FELL := -4      # for each member killed in battle, everyone else
const WOUNDED := -5           # carried off the field with an injury
const INN := 6                # a night at an inn
const CONTRACT_PAID := 3      # a contract's pay shared out
const LEVEL_UP := 5           # reaching a new level
const LONG_MARCH := -1        # each day past LONG_MARCH_DAYS without a settlement
const LONG_MARCH_DAYS := 7
## Each day it moves this much toward DRIFT_TO.
const DRIFT := 1
const DRIFT_TO := 50
## Hot-headed swing faster, the Steady slower (every change but the drift).
const HOT_HEADED_MULT := 1.5
const STEADY_MULT := 0.5
## Step 22a, the traits' two sides (draft): how much more some changes move some people, and their own changes.
const GRASPING_CONTRACT_MULT := 2.0
const DRINKER_INN_MULT := 2.0
const DRINKER_MARCH_MULT := 3.0
const CHARM_COMRADE_MULT := 3.0
const BLOOD_KILL := 3          # Blood-hungry: each kill
const BLOOD_NO_KILL := -4      # ... a battle won without one
const HOMESICK := -1           # Homesick: each day after GameData.HOMESICK_DAYS away from home
const MUMMER_NIGHT := 2        # step 22b: a night at camp with a Mummer, for those less than Content
const THRIFTY_WORRY := -1      # Thrifty: each day the company holds over GameData.THRIFTY_GOLD


static func level(value: int) -> int:
	for i in LEVELS.size():
		if value >= int(LEVELS[i][0]):
			return i
	return READY_TO_QUIT


static func level_name(value: int) -> String:
	return Loc.t(str(LEVELS[level(value)][1]))


static func color(value: int) -> Color:
	return LEVELS[level(value)][2]


## How much a change really moves this member, by their traits. "kind": "pay" for paydays (Grasping and Thrifty
## care), "defeat" for retreats and defeats (the Brave shrug them off); step 22a: "contract" for contract pay shared
## out (Grasping twice), "inn" for a night at an inn (a Drinker twice, the Woods-wise not at all), "comrade" for a
## comrade's death (a Charm-bearer three times), "march" for a long march (a Drinker three times); "" for the rest.
static func scaled(m: Combatant, amount: int, kind := "") -> int:
	var f := 1.0
	if kind == "inn" and m.has_trait("woods_wise"):
		return 0  # sleeps badly under a roof
	match kind:
		"contract":
			if m.has_trait("grasping"):
				f *= GRASPING_CONTRACT_MULT
		"inn":
			if m.has_trait("drinker"):
				f *= DRINKER_INN_MULT
		"comrade":
			if m.has_trait("charm_bearer"):
				f *= CHARM_COMRADE_MULT
		"march":
			if m.has_trait("drinker"):
				f *= DRINKER_MARCH_MULT
	if m.has_trait("hot_headed"):
		f *= HOT_HEADED_MULT
	if m.has_trait("steady"):
		f *= STEADY_MULT
	if kind == "pay" and amount < 0:
		if m.has_trait("grasping"):
			f *= 1.5
		if m.has_trait("thrifty"):
			f *= 0.5
	if kind == "defeat" and m.has_trait("brave"):
		f *= 0.5
	var out := roundi(amount * f)
	if out == 0 and amount != 0:
		out = signi(amount)  # a change never vanishes altogether
	return out


## A tooltip for a member's mood: the word, the number and what moves it.
static func tooltip(value: int) -> String:
	return Loc.t("Mood: %s (%d of %d).") % [level_name(value), value, MAX] + "\n" + Loc.t("Lifted by battles won, contract pay, nights at an inn and new levels; lowered by missed paydays, defeats and retreats, wounds, comrades killed and long marches away from any settlement. It drifts back toward the middle with time. Someone Ready to quit leaves when a payday is missed.")