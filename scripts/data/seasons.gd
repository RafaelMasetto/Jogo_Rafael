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
	return "\n".join(lines)


## Every text, for the translation test.
static func all_texts() -> Array:
	var out: Array = NAMES.duplicate()
	for p in PARTS:
		out.append_array(p)
	out.append_array(ARRIVALS)
	return out
