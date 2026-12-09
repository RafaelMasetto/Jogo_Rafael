class_name Allies
extends RefCounted
## Fighters who stand with the company in battle. The AI drives them (see Battle: BattleUnit.ally):
## they take no orders, earn no XP and never join the company, but they surround, guard, pin and
## steady or shake morale like anyone on the company's side.
##
## The militia: a settlement where the company is Liked or better (Reputation) sends its people to a
## fight within MILITIA_RANGE leagues of its walls (see Game.militia_town): villages and towns their
## militia, cities a man-at-arms with them, castles their men-at-arms.
## A battle gets its allies from Game.pending_battle: "allies" (a list of {"class", "race"}, or
## Combatants that live on after the fight), "allies_kind" (one of KINDS) and "allies_from" (where
## they come from, a settlement's name).

## Leagues from a settlement's walls within which its militia join the company's fights.
const MILITIA_RANGE := 1.0
## Who each kind of settlement sends.
const MILITIA := {
	"village": ["militia", "militia"],
	"town": ["militia", "militia", "militia_archer"],
	"city": ["man_at_arms", "militia", "militia", "militia_archer"],
	"castle": ["man_at_arms", "man_at_arms", "militia_archer"],
}
## The kinds of allies, by who they are (their texts: joins_text, will_join_text and losses_text).
const KINDS := ["militia", "men_at_arms"]


## Who a settlement of this kind sends to fight beside the company (class ids).
static func militia_classes(town_kind: String) -> Array:
	return MILITIA.get(town_kind, MILITIA["village"]).duplicate()


## "militia", or "men_at_arms" for a castle.
static func militia_kind(town_kind: String) -> String:
	return "men_at_arms" if town_kind == "castle" else "militia"


## The settlement's militia as a battle's allies ({"class", "race"} each): its people's races,
## rolled with "rng".
static func militia_for(town: Town, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	for class_id in militia_classes(town.kind):
		out.append({"class": class_id, "race": town.roll_race(rng)})
	return out


## "The militia of Ashford fight beside the company!" (said when the battle starts); without a place,
## a plain line.
static func joins_text(kind: String, from: String) -> String:
	if from == "":
		return Loc.t("Allies fight beside the company!")
	if kind == "men_at_arms":
		return Loc.t("The men-at-arms of %s fight beside the company!") % from
	return Loc.t("The militia of %s fight beside the company!") % from


## "The militia of Ashford will fight beside the company." (the encounter windows, before the fight).
static func will_join_text(kind: String, from: String) -> String:
	if kind == "men_at_arms":
		return Loc.t("The men-at-arms of %s will fight beside the company.") % from
	return Loc.t("The militia of %s will fight beside the company.") % from


## "The militia of Ashford lost 2 of their own." (the journal, after the fight).
static func losses_text(kind: String, from: String, fallen: int) -> String:
	if kind == "men_at_arms":
		return Loc.t("The men-at-arms of %s lost %d of their own.") % [from, fallen]
	return Loc.t("The militia of %s lost %d of their own.") % [from, fallen]
