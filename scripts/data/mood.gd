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
const UNPAID := -20           # a payday missed (Greedy x1.5, Frugal x0.5)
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


static func level(value: int) -> int:
	for i in LEVELS.size():
		if value >= int(LEVELS[i][0]):
			return i
	return READY_TO_QUIT


static func level_name(value: int) -> String:
	return Loc.t(str(LEVELS[level(value)][1]))


static func color(value: int) -> Color:
	return LEVELS[level(value)][2]


## How much a change really moves this member, by their traits. "kind": "pay" for paydays (Greedy and Frugal
## care), "defeat" for retreats and defeats (the Brave shrug them off), "" for the rest.
static func scaled(m: Combatant, amount: int, kind := "") -> int:
	var f := 1.0
	if m.has_trait("hot_headed"):
		f *= HOT_HEADED_MULT
	if m.has_trait("steady"):
		f *= STEADY_MULT
	if kind == "pay" and amount < 0:
		if m.has_trait("greedy"):
			f *= 1.5
		if m.has_trait("frugal"):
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