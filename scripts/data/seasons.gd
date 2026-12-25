class_name Seasons
extends RefCounted
## Step 31 (docs/seasons.md): the year. Four seasons of LENGTH days each, spring first: day 1 of every campaign is the
## first day of spring (the owner, 2026-12-19). Each season has three thirds (early, middle, late). Everything comes
## from the day, so a save needs nothing of its own.
##
## 31a: the calendar, its words, and the look: winter's snow over the temperate land (snow_cover: it creeps south through
## winter's first third and melts back through spring's, WorldState.snowed), the spring and autumn tints. What the
## seasons do to the land, food, the march and the world comes in 31b to 31d.

enum Season { SPRING, SUMMER, AUTUMN, WINTER }
## Days in a season (the owner: 60), so a year is four times that.
const LENGTH := 60
const THIRD := LENGTH / 3
const NAMES := ["Spring", "Summer", "Autumn", "Winter"]
## "early spring", "midsummer"... by season and third.
const PARTS := [
	["early spring", "mid-spring", "late spring"],
	["early summer", "midsummer", "late summer"],
	["early autumn", "mid-autumn", "late autumn"],
	["early winter", "midwinter", "late winter"],
]
## What the journal says when a season comes.
const ARRIVALS := [
	"Spring has come: the snow is going, and the roads will be mud for a while.",
	"Summer has come: long days, short nights, and the Desert at its cruelest.",
	"Autumn has come: the harvest is in, and the woods are full of nuts and fat deer.",
	"Winter has come: the snow is creeping down from the North, and the nights in camp are cold.",
]
## Step 31b, the land and food by season (docs/seasons.md). Foraging at camp, the least and the most a night, by season
## (spring's shoots, summer's as before, autumn's nuts and berries, nothing in winter); hunting: Supplies.HUNT_UNITS a
## hunter, HUNT_AUTUMN more in autumn (the deer are fat), nothing in winter (the owner); none where snow lies.
const FORAGE := [[1, 1], [1, 2], [2, 2], [0, 0]]
const HUNT_AUTUMN := 1
## Fresh food (keeping FRESH_KEEPS days or fewer: bread, fresh meat, roots and berries) keeps SUMMER_LESS days less in
## summer (at least one) and WINTER_TIMES as long in winter.
const FRESH_KEEPS := 5
const SUMMER_LESS := 1
const WINTER_TIMES := 2
## What food does in the markets, by season: since step 32e it follows what is made (Trade.SEASON_MADE), with no price rule of
## its own; before, all food cost x1.25, x1, x0.8 and x1.3.
const FOOD_WORDS := ["food grows dear: the stores are low before the harvest", "", "food is cheap: the harvest is in", "food grows dear: hardly any is made"]

## Step 31c, the march by season: spring's MUD on temperate grass and forest off the roads, its fords running high
## (FORD_SPRING times as slow); the Desert's SUMMER_HEAT; in winter the snowed land travels as snow does
## (WorldState.CLIMATE_COST) and the North's own snow NORTH_WINTER times more, and the North's rivers freeze over
## (crossed anywhere, as snow).
const MUD := 1.25
const FORD_SPRING := 2.0
const SUMMER_HEAT := 1.2
const NORTH_WINTER := 1.2

## Step 31d, the world by season. How often a lair sends a band out, by faction and season (more than 1: sooner; the
## owner: fewer bandits and orcs in winter, they keep to their camps; more wolves and undead, hungry packs and long
## nights; more of everyone in summer). Factions not named go as ever.
const BANDS := {
	"bandits": [1.0, 1.25, 1.0, 0.6],
	"orcs": [1.0, 1.25, 1.0, 0.6],
	"goblins": [1.0, 1.2, 1.0, 0.8],
	"wolves": [1.0, 1.1, 1.0, 1.6],
	"undead": [1.0, 1.1, 1.1, 1.6],
	"spiders": [1.0, 1.3, 1.0, 0.5],
	"boars": [1.0, 1.1, 1.2, 0.9],
	"ants": [1.0, 1.3, 1.0, 0.4],
	"drowned": [1.2, 1.0, 1.2, 0.2],  # step 41j: under the ice
	"birds": [1.3, 1.2, 1.0, 0.3],  # step 41i
}
## The chance a free band (no lair) is a wolf pack, by season (the rest are bandits).
const FREE_WOLVES := [0.25, 0.2, 0.25, 0.5]
## Cold nights: each night in camp in winter, mood COLD_NIGHT for everyone but the Winter-born (the inn is warm).
const COLD_NIGHT := -1
## Events' seasons: the keys of an event's "season" condition and "season_weight".
const KEYS := ["spring", "summer", "autumn", "winter"]

## The map's colour by season (multiplied into the day's light): spring a little greener, autumn golden, winter cold.
const TINTS := [Color(0.94, 1.0, 0.92), Color(1, 1, 1), Color(1.0, 0.93, 0.8), Color(0.93, 0.96, 1.0)]


## The days since the campaign began (day 1 is 0).
static func _days(day: int) -> int:
	return maxi(0, day - 1)


static func season(day: int) -> int:
	return (_days(day) / LENGTH) % 4


## The year the day falls in (1 for the first).
static func year(day: int) -> int:
	return _days(day) / (LENGTH * 4) + 1


## 0 on the season's first day, LENGTH - 1 on its last.
static func day_in_season(day: int) -> int:
	return _days(day) % LENGTH


## 0 early, 1 middle, 2 late.
static func third(day: int) -> int:
	return mini(2, day_in_season(day) / THIRD)


## "Spring".
static func season_name(day: int) -> String:
	return Loc.t(NAMES[season(day)])


## "early spring".
static func part_name(day: int) -> String:
	return Loc.t(PARTS[season(day)][third(day)])


## How many days until the next season (1 on a season's last day).
static func days_left(day: int) -> int:
	return LENGTH - day_in_season(day)


static func next_name(day: int) -> String:
	return Loc.t(NAMES[(season(day) + 1) % 4])


## How far the snow has come over the temperate land, 0 (none) to 1 (all of it): rising through winter's first third,
## full the rest of the winter, falling through spring's first third (the south melts first, see WorldState.snowed).
static func snow_cover(day: int) -> float:
	var d := day_in_season(day)
	match season(day):
		Season.WINTER:
			return minf(1.0, float(d + 1) / THIRD)
		Season.SPRING:
			if year(day) > 1 and d < THIRD:
				return 1.0 - float(d + 1) / THIRD
	return 0.0


static func tint(day: int) -> Color:
	return TINTS[season(day)]


## Step 31b: foraging a night at camp this season, [least, most].
static func forage(day: int) -> Array:
	return FORAGE[season(day)]


## Step 31b: the fresh meat a hunter brings a night this season (0 in winter).
static func hunt_units(day: int) -> int:
	match season(day):
		Season.WINTER:
			return 0
		Season.AUTUMN:
			return Supplies.HUNT_UNITS + HUNT_AUTUMN
	return Supplies.HUNT_UNITS


## Step 31b: how long a kind bought or found on "day" keeps (its "keeps"; 0 keeps for good): fresh food less in summer,
## longer in winter.
static func keeps(base: int, day: int) -> int:
	if base <= 0 or base > FRESH_KEEPS:
		return base
	match season(day):
		Season.SUMMER:
			return maxi(1, base - SUMMER_LESS)
		Season.WINTER:
			return base * WINTER_TIMES
	return base


## The journal's line when a season begins on "day" (empty when it does not).
static func arrival(day: int) -> String:
	if day <= 1 or day_in_season(day) != 0:
		return ""
	return Loc.t(ARRIVALS[season(day)])


## The tooltip's lines: where in the year, how long to the next season, and what this one does (31a: the snow).
static func tip(day: int) -> String:
	var lines: Array = [Loc.t("Season: %s (year %d). %s comes in %d days; a season lasts %d days.") % [part_name(day), year(day),
		next_name(day), days_left(day), LENGTH]]
	var cover := snow_cover(day)
	if season(day) == Season.WINTER:
		lines.append(Loc.t("Winter: snow lies over the land (%d%% of the way south), and battles there are fought on snow.") % roundi(cover * 100.0))
	elif cover > 0.0:
		lines.append(Loc.t("The snow is melting from the south (%d%% of the land still white).") % roundi(cover * 100.0))
	lines.append(land_line(day))
	if march_line(day) != "":
		lines.append(march_line(day))
	if world_line(day) != "":
		lines.append(world_line(day))
	return "\n".join(lines)


## Step 31b: what the season does to the land and food, in a line.
static func land_line(day: int) -> String:
	var f: Array = forage(day)
	var parts: Array = []
	if season(day) == Season.WINTER:
		parts.append(Loc.t("no foraging or hunting"))
	else:
		parts.append(Loc.t("foraging %d to %d a night") % [int(f[0]), int(f[1])] if f[0] != f[1] else Loc.t("foraging %d a night") % int(f[0]))
		parts.append(Loc.t("a hunter brings %d fresh meat") % hunt_units(day))
	if FOOD_WORDS[season(day)] != "":
		parts.append(Loc.t(FOOD_WORDS[season(day)]))
	match season(day):
		Season.SUMMER:
			parts.append(Loc.t("fresh food spoils a day sooner"))
		Season.WINTER:
			parts.append(Loc.t("fresh food keeps twice as long"))
	return Loc.t("%s: %s.") % [season_name(day), ", ".join(parts)]


## Step 31d: how much sooner a faction's lairs send bands out this season.
static func band_pace(faction: String, day: int) -> float:
	var row: Array = BANDS.get(faction, [1.0, 1.0, 1.0, 1.0])
	return float(row[season(day)])


static func key(day: int) -> String:
	return KEYS[season(day)]


## Step 31d: the world in the season, in a line ("" when it is as ever).
static func world_line(day: int) -> String:
	match season(day):
		Season.SUMMER:
			return Loc.t("The roads: more warbands of every kind are out.")
		Season.WINTER:
			return Loc.t("The roads: fewer bandits and orcs (they keep to their camps), more wolves and undead; each night in camp is cold (mood %d, not the Winter-born; the inn is warm).") % COLD_NIGHT
	return ""


## Step 31c: what the season does to the march, in a line ("" when nothing).
static func march_line(day: int) -> String:
	match season(day):
		Season.SPRING:
			return Loc.t("The march: mud off the roads on grass and in forests (x%.2f), the fords running high (x%.1f).") % [MUD, FORD_SPRING]
		Season.SUMMER:
			return Loc.t("The march: the Desert's heat (x%.1f).") % SUMMER_HEAT
		Season.WINTER:
			return Loc.t("The march: snow off the roads (x%.1f), the North's x%.1f more; the North's rivers are frozen and can be crossed anywhere.") % [
				WorldState.CLIMATE_COST[WorldState.Climate.SNOW], NORTH_WINTER]
	return ""


## Every text, for the translation test.
static func all_texts() -> Array:
	var out: Array = NAMES.duplicate()
	for p in PARTS:
		out.append_array(p)
	out.append_array(ARRIVALS)
	out.append_array(FOOD_WORDS.filter(func(t): return t != ""))
	return out
