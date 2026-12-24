class_name Comforts
extends RefCounted
## Step 42c (docs/facilities.md, *Body and soul*): what the church and the bathhouse of a settlement do for the company. (The alchemist is a shop, Facilities.TRADES;
## what its flasks do is BattleMechanics', *the flasks*.) All of it is the captain's to buy.

## The blessing: gold a head, for whoever is in the company now; the Resolve it gives in their next battle, more against the undead; the days it keeps.
const BLESSING_PRICE := 8
const BLESSING := 8
const BLESSING_UNDEAD := 15
const BLESSING_DAYS := 10
## The mass for the fallen: gold for the mass and for each name read; the mood it gives back for each, and the most it does; how long the names are remembered.
const MASS_PRICE := 30
const NAME_PRICE := 10
const MASS_MOOD := 4
const MASS_MOST := 12
const REMEMBER_DAYS := 30
## Alms: the gold, the standing they bring by the settlement's wealth (the poorer, the more it is remembered), and the days until they count again.
const ALMS := 50
const ALMS_STANDING := [6, 5, 4, 3]
const ALMS_DAYS := 10
## An evening at the bathhouse: gold a head, hours, the mood it gives, the days before the company needs another.
const BATH_PRICE := 5
const BATH_HOURS := 4.0
const BATH_MOOD := 8
const BATH_DAYS := 4
## What each region calls its church, in the order of WorldNames.REGION_KEYS.
const CHURCHES := {"heartlands": "Church", "north": "Stave hall", "west": "Stone circle", "east": "Sky shrine", "south": "Temple", "desert": "House of lamps"}


static func church_name(t: Town) -> String:
	return Loc.t(str(CHURCHES.get(WorldNames.region_key(t.region), "Church")))


static func _price(t: Town, gold: float) -> int:
	return maxi(1, roundi(gold / Game.price_factor(t)))


# ------------------------------------------------------------------ the church

static func blessing_price(t: Town) -> int:
	return _price(t, BLESSING_PRICE * Game.company.filter(func(m): return m.blessed <= 0).size())


## Whether everybody in the company is blessed already.
static func all_blessed() -> bool:
	return Game.company.all(func(m): return m.blessed > 0)


## The last day the blessing holds for whoever has it (0: nobody).
static func blessed_until() -> int:
	return Game.company.reduce(func(most, m): return maxi(most, m.blessed), 0)


static func bless(t: Town) -> bool:
	var cost := blessing_price(t)
	if not _open(t, "church") or all_blessed() or Game.gold < cost:
		return false
	Game.gold -= cost
	for m in Game.company:
		m.blessed = Game.day() + BLESSING_DAYS
	Game.add_log(Loc.t("The company was blessed in %s (%d gold): +%d Resolve in its next battle, +%d against the undead, until day %d.") % [
		t.display_name, cost, BLESSING, BLESSING_UNDEAD, Game.day() + BLESSING_DAYS])
	return true


## Somebody of the company died in battle: their name is kept until a mass is said.
static func remember(name: String) -> void:
	Game.unmourned.append({"name": name, "day": Game.day()})


static func names() -> Array:
	return Game.unmourned.map(func(e): return str(e["name"]))


static func mass_price(t: Town) -> int:
	return _price(t, MASS_PRICE + NAME_PRICE * Game.unmourned.size())


static func mass_mood() -> int:
	return mini(MASS_MOST, MASS_MOOD * Game.unmourned.size())


static func say_mass(t: Town) -> bool:
	var cost := mass_price(t)
	if not _open(t, "church") or Game.unmourned.is_empty() or Game.gold < cost:
		return false
	Game.gold -= cost
	Game.add_log(Loc.t("A mass was said in %s for %s (%d gold).") % [t.display_name, ", ".join(names()), cost])
	var lifted := mass_mood()
	Game.unmourned.clear()
	Game._mood_all(lifted, "comrade")
	return true


## The day alms count here again (0: now).
static func alms_wait(t: Town) -> int:
	return maxi(0, t.alms_day + ALMS_DAYS - Game.day()) if t.alms_day > 0 else 0


static func alms_standing(t: Town) -> int:
	return int(ALMS_STANDING[clampi(t.wealth, 0, ALMS_STANDING.size() - 1)])


static func give_alms(t: Town) -> bool:
	if not _open(t, "church") or alms_wait(t) > 0 or Game.gold < ALMS:
		return false
	Game.gold -= ALMS
	t.alms_day = Game.day()
	Game.add_log(Loc.t("The company gave %d gold to the poor of %s.") % [ALMS, t.display_name])
	Game.change_reputation(t, alms_standing(t), 0, "alms")
	return true


# ------------------------------------------------------------------ the bathhouse

static func bath_price(t: Town) -> int:
	return _price(t, BATH_PRICE * Game.company.size())


## The days until the company would feel another bath (0: now).
static func bath_wait() -> int:
	return maxi(0, Game.bathed_day + BATH_DAYS - Game.day()) if Game.bathed_day > 0 else 0


## An evening: the mood of all, and nobody is short of sleep any more. The hours pass as a night at the inn's do.
static func bathe(t: Town) -> bool:
	var cost := bath_price(t)
	if not _open(t, "bathhouse") or bath_wait() > 0 or Game.gold < cost:
		return false
	Game.gold -= cost
	Game.bathed_day = Game.day()
	for m in Game.company:
		m.tired_until = 0.0
	Game.add_log(Loc.t("The company spent an evening in the bathhouse of %s (%d gold).") % [t.display_name, cost])
	Game._mood_all(BATH_MOOD)
	Game.advance_time(BATH_HOURS / 24.0, true, true)
	return true


static func _open(t: Town, id: String) -> bool:
	return Facilities.has(t, id) and not t.is_sacked(Game.day())


## Every day: what nobody remembers any more, and the blessings that have worn off.
static func daily(on_day: int) -> void:
	Game.unmourned = Game.unmourned.filter(func(e): return on_day - int(e["day"]) <= REMEMBER_DAYS)
	var worn := false
	for m in Game.company:
		if m.blessed > 0 and on_day > m.blessed:
			m.blessed = 0
			worn = true
	if worn:
		Game.add_log(Loc.t("The blessing has worn off."))


## The names of a save: whatever is none is left out.
static func names_from(list) -> Array:
	var out: Array = []
	if list is Array:
		for e in list:
			if e is Dictionary and str(e.get("name", "")) != "":
				out.append({"name": str(e["name"]), "day": int(e.get("day", 0))})
	return out


## Every text of the tables, for the translation test.
static func all_texts() -> Array:
	return CHURCHES.values()
