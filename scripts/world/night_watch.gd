class_name NightWatch
extends RefCounted
## Step 36d (docs/hiding_and_surprise.md): the camp at night. One in four of the company keeps watch (Game.watchers): they heal
## nothing that night and begin the next day's battles tired. A band that reaches the camp between 21:00 and 5:00 is seen coming, or
## finds the company asleep round its fire (BattleCamp). A lair of people attacked at night sleeps by the same rule.

## The chance that the watch sees a band coming, and what changes it. Nobody on watch: nobody sees anything.
const SEES := 60
const EYE := 10
const OPEN_GROUND := 10
const BY_FACTION := {"goblins": -15, "spiders": -15, "orcs": 20}
const SHORT_HANDED := 20
const LEAST := 5
const MOST := 95
## One in so many keeps watch.
const SHARE := 4
## How long after a night's watch they are short of sleep (until 21:00 the next evening), and the share of their fatigue it costs at the
## start of a battle.
const TIRED := 0.1
## The night a time belongs to is named after its morning: from 21:00 on, the next day's.
const EVENING := 3.0 / 24.0
## The lairs that sleep at night, and how well their own watch sees (goblins sharp, orcs dull). After an attack they sleep with one eye
## open for ALERT_DAYS.
const SLEEPY_LAIRS := {"bandits": 0, "goblins": 15, "orcs": -20}
const ALERT_DAYS := 3.0


static func is_night(hour: int) -> bool:
	return GameData.light_kind(hour) == "night"


## The night "time" (Game.time_days) belongs to or comes before.
static func night_of(time: float) -> int:
	return floori(time + EVENING)


## The share of the time from "from" to "to" (Game.time_days) that is night, 21:00 to 5:00.
static func night_share(from: float, to: float) -> float:
	if to <= from:
		return 1.0 if is_night(floori(fposmod(to, 1.0) * 24.0)) else 0.0
	var dark := 0.0
	for day in range(floori(from) - 1, floori(to) + 1):
		dark += maxf(0.0, minf(to, day + 29.0 / 24.0) - maxf(from, day + 21.0 / 24.0))
	return dark / (to - from)


## How many keep watch in a company of so many.
static func quarter(size: int) -> int:
	return ceili(size / float(SHARE))


## Who watches when the captain leaves it to the company: the freshest (who watched longest ago, then the healthiest), never the
## injured while there is somebody else.
static func freshest(company: Array, count: int) -> Array:
	var up := company.filter(func(m): return m.hp > 0)
	var key := func(m) -> Array:
		return [1 if not m.injuries.is_empty() else 0, m.last_watch, -float(m.hp) / maxf(1.0, m.max_hp), company.find(m)]
	up.sort_custom(func(a, b): return key.call(a) < key.call(b))
	return up.slice(0, count)


## The chance that "watch" sees a band of "faction" coming: {"chance", "parts": [[why, %], ...]}. "where" as Ambush.odds'.
static func odds(where: Dictionary, faction: String, watch: Array, size: int) -> Dictionary:
	if watch.is_empty():
		return {"chance": 0, "parts": []}
	var ground := str(where.get("ground", "field"))
	var parts: Array = [[Loc.t("somebody on watch"), SEES]]
	for e in Ambush.eyes(watch, ground):
		parts.append(["%s (%s)" % [e[0], e[1]], EYE])
	var dogs := mini(Pets.WATCH_DOGS, Game.company.reduce(func(n, m): return n + Combatant.leash_worth(m.animals(), "war_dog", "one_ear_open"), 0))  # step 43a, 43c
	if dogs > 0:
		parts.append([Loc.t("war dogs in the camp"), Pets.WATCH * dogs])
	var short := quarter(size) - watch.size()
	if short > 0:
		parts.append([Loc.t("fewer than one in four on watch"), -SHORT_HANDED * short])
	if ground == "field":
		parts.append([Loc.t("open ground"), OPEN_GROUND])
	if BY_FACTION.has(faction):
		parts.append([GameData.faction_name(faction), int(BY_FACTION[faction])])
	var chance := 0
	for p in parts:
		chance += int(p[1])
	return {"chance": clampi(chance, LEAST, MOST), "parts": parts}


static func tip(o: Dictionary) -> String:
	if o.get("spared", false):
		return Loc.t("Nobody falls on a sleeping company in its first ten days, within five days of another surprise, or beside a settlement that sends its militia.")
	if o["parts"].is_empty():
		return Loc.t("Nobody on watch: a band that comes at night finds the company asleep.")
	var lines: Array = [Loc.t("The chance that the watch sees them coming:")]
	for p in o["parts"]:
		lines.append("   %s: %+d%%" % [p[0], p[1]])
	lines.append(Loc.t("In all: %d%%.") % int(o["chance"]))
	return "\n".join(lines)


## The encounter window's words: "asleep", or "up" (the watch saw them).
static func text(state: String, watch: Array, faction: String) -> String:
	if state == "asleep":
		if watch.is_empty():
			return Loc.t("Nobody was on watch. The company wakes to shouting, with the band already among the tents.")
		return Loc.t("%s kept watch, and saw them too late: the company wakes with the band already among the tents.") % names(watch)
	if watch.is_empty():
		return Loc.t("A dog barks somewhere, and the company is on its feet before they come.")
	var who: String = watch[0].display_name
	if faction == "undead" or faction == "drowned":
		return Loc.t("%s smells the cold earth before seeing them, and kicks everybody awake. The fire goes out under a boot, and the company stands ready in the dark.") % who
	return Loc.t("%s hears a twig where nobody should be walking, and kicks everybody awake. The fire goes out under a boot, and the company stands ready in the dark.") % who


static func names(watch: Array) -> String:
	var who := ", ".join(watch.slice(0, 2).map(func(m): return m.display_name))
	return Loc.t("%s and %d more") % [who, watch.size() - 2] if watch.size() > 2 else who


## The chance that a lair's own watch sees the company coming, in %: 100 by day, for beasts and the undead, and while it is on its guard.
static func lair_sees(faction: String, hour: int, on_guard: bool) -> int:
	if on_guard or not is_night(hour) or not SLEEPY_LAIRS.has(faction):
		return 100
	return SEES + int(SLEEPY_LAIRS[faction])
