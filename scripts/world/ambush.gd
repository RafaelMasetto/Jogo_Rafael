class_name Ambush
extends RefCounted
## Step 36c (docs/hiding_and_surprise.md): a band that catches the company may have laid an ambush. The chance comes from the
## ground, the hour and who they are; the company's eyes take some of it away. One roll decides (Game.roll_ambush): under what is
## left, the company is caught on the march (BattleAmbush); under what there was before, somebody saw them in time and the battle
## is the usual one; else there was no ambush.

## The chance by the ground (its terrain, even on a road through it), and what the night and a road add.
const GROUND := {"forest": 45, "bog": 40, "hills": 35, "field": 10}
## The grounds with something to lie in wait behind: trees, rocks, reeds (step 41d).
const HIDING := ["forest", "hills", "bog"]
const NIGHT := 15
const ROAD := 5
## Who is good at it, who is not; those who hunt rather than wait have half the chance; the undead never.
const BY_FACTION := {"goblins": 15, "spiders": 15, "orcs": -20}
const HUNTERS := ["wolves", "boars", "ants"]
const NEVER := ["undead"]
## Each pair of good eyes takes EYE off, MOST_EYES of them at most; one of those who know the roads (ROAD_WISE) takes ROAD_EYE by
## themselves. Never under LEAST where there was a chance at all.
const EYE := 10
const MOST_EYES := 4
const ROAD_EYE := 25
const LEAST := 5
const EYES_SIGHT := 8
## Step 43f: a hunting eagle somebody leads, above the road, on top of the company's own eyes; more once it Sees the hare breathe. One counts, the best.
const EAGLE_EYE := 12
const EAGLE_EYE_MORE := 20
const EYED := ["hunter", "trapper", "shepherd", "watchman"]
const ROAD_WISE := ["drover", "cliff_lookout"]
## Only bands of Medium strength (EnemyParty.TIER_NAMES) and more, none in the first days, none twice within GAP_DAYS.
const MIN_TIER := 1
const FIRST_DAYS := 10.0
const GAP_DAYS := 5.0


## Step 36e, the company's own ambush: lying in wait where there is cover, a band that comes within REACH tiles (or was chasing) walks in, by
## the same table and LAID more (the company picks its ground), the band's own eyes, and what the company is good at. Once it has seen
## through it, or was let go by, it is not asked again for WARY_DAYS.
const REACH := 6.0
const LAID := 20
const BAND_EYES := {"bandits": -10, "goblins": -15, "spiders": -15, "wolves": -20, "boars": -20, "ants": -10, "birds": 15, "drowned": -5, "orcs": 15, "undead": 15}
const HIDER := 5
const HEAVY := -5
const MOST_COUNTED := 4
const LAID_LEAST := 10
const LAID_MOST := 90
const WARY_DAYS := 1.0


## The chance that a band of "faction" walks into the company's ambush: {"chance", "parts": [[why, %], ...]} (0: no cover to lie in).
static func laid_odds(where: Dictionary, faction: String, company: Array) -> Dictionary:
	var ground := str(where.get("ground", "field"))
	if not HIDING.has(ground):
		return {"chance": 0, "parts": []}
	var parts: Array = [[ground_text(ground), int(GROUND[ground])], [Loc.t("ground of the company's choosing"), LAID]]
	if where.get("road", false):
		parts.append([Loc.t("a road"), ROAD])
	if where.get("night", false):
		parts.append([Loc.t("night"), NIGHT])
	if BAND_EYES.has(faction):
		parts.append([GameData.faction_name(faction), int(BAND_EYES[faction])])
	var hiders := company.filter(func(m): return hides_well(m, ground)).size()
	if hiders > 0:
		parts.append([Loc.t("%d who know how to hide") % hiders, HIDER * mini(MOST_COUNTED, hiders)])
	var heavy := company.filter(func(m): return m.load_band() == "heavy").size()
	if heavy > 0:
		parts.append([Loc.t("%d in heavy armor") % heavy, HEAVY * mini(MOST_COUNTED, heavy)])
	var chance := 0
	for p in parts:
		chance += int(p[1])
	return {"chance": clampi(chance, LAID_LEAST, LAID_MOST), "parts": parts}


static func hides_well(m: Combatant, ground: String) -> bool:
	return GameData.HIDE_BACKGROUNDS.has(m.background_id) or m.background_id == "trapper" \
		or GameData.HIDE_TRAITS.keys().any(func(t): return m.has_trait(t) and GameData.HIDE_TRAITS[t] == ground)


static func laid_tip(o: Dictionary) -> String:
	var lines: Array = [Loc.t("The chance that they walk into the ambush:")]
	for p in o["parts"]:
		lines.append("   %s: %+d%%" % [p[0], p[1]])
	lines.append(Loc.t("In all: %d%%.") % int(o["chance"]))
	return "\n".join(lines)


## {"base": the chance before the company's eyes, "chance": what is left, "parts": [[why, %], ...], "eyes": [[who, why, %], ...]}. "where":
## {"ground": "forest" | "hills" | "bog" | "field", "road": bool, "night": bool}.
static func odds(where: Dictionary, faction: String, tier: int, company: Array) -> Dictionary:
	var out := {"base": 0, "chance": 0, "parts": [], "eyes": [], "where": where}
	if tier < MIN_TIER or NEVER.has(faction):
		return out
	var ground := str(where.get("ground", "field"))
	var parts: Array = [[ground_text(ground), int(GROUND.get(ground, GROUND["field"]))]]
	if where.get("road", false):
		parts.append([Loc.t("a road"), ROAD])
	if where.get("night", false):
		parts.append([Loc.t("night"), NIGHT])
	if BY_FACTION.has(faction):
		parts.append([GameData.faction_name(faction), int(BY_FACTION[faction])])
	var base := 0
	for p in parts:
		base += int(p[1])
	if HUNTERS.has(faction):
		var less := base - roundi(base / 2.0)
		parts.append([Loc.t("they hunt, they do not wait"), -less])
		base -= less
	out["parts"] = parts
	if base <= 0:
		return out
	out["base"] = base
	out["eyes"] = eyes(company, ground)
	var chance := base
	for e in out["eyes"]:
		chance -= int(e[2])
	out["chance"] = maxi(mini(LEAST, base), chance)
	return out


static func ground_text(ground: String) -> String:
	return {"forest": Loc.t("a forest"), "hills": Loc.t("hills"), "bog": Loc.t("a swamp")}.get(ground, Loc.t("open ground"))


## Who in the company sees an ambush coming: [[name, why, %], ...], the one who knows the roads first, then the good eyes, MOST_EYES
## of them. The fallen and those out of the fight do not look.
static func eyes(company: Array, ground: String) -> Array:
	var wise: Array = []
	var good: Array = []
	for m in company:
		var c: Combatant = m
		if c.hp <= 0:
			continue
		if ROAD_WISE.has(c.background_id) and wise.is_empty():
			wise.append([c.display_name, c.background_name(), ROAD_EYE])
			continue
		var why := ""
		if EYED.has(c.background_id) or ROAD_WISE.has(c.background_id):
			why = c.background_name()
		elif ground == "forest" and c.has_trait("woods_wise"):
			why = GameData.trait_name("woods_wise", c.is_female())
		elif c.sight() >= EYES_SIGHT:
			why = Loc.t("sees %d tiles") % c.sight()
		if why != "" and good.size() < MOST_EYES:
			good.append([c.display_name, why, EYE])
	return wise + good + _from_above(company)


static func _from_above(company: Array) -> Array:
	var best: Array = []
	for m in company:
		if m.hp <= 0:
			continue
		for p in m.animals():
			var sees := EAGLE_EYE_MORE if p.has_skill("sees_the_hare") else EAGLE_EYE
			if p.kit_id == "hunting_eagle" and p.hp > 0 and (best.is_empty() or sees > int(best[0][2])):
				best = [[p.display_name, Pets.kind_name(p.kit_id), sees]]
	return best


## What the chance is made of, a line each: the ground and the band, then who watches, then what is left.
static func tip(o: Dictionary) -> String:
	var lines: Array = [Loc.t("The chance that a band that catches the company has laid an ambush:")]
	for p in o["parts"]:
		lines.append("   %s: %+d%%" % [p[0], p[1]])
	if o["eyes"].is_empty():
		lines.append(Loc.t("Nobody in the company has eyes for it. A Drover, a Hunter, a Trapper, a Shepherd or a Watchman would, or anybody who sees %d tiles.") % EYES_SIGHT)
	else:
		lines.append(Loc.t("The company's eyes:"))
		for e in o["eyes"]:
			lines.append("   %s (%s): -%d%%" % [e[0], e[1], e[2]])
	lines.append(Loc.t("In all: %d%%.") % int(o["chance"]))
	return "\n".join(lines)


## The map's line about a band: how likely it is to ambush the company where it stands ("" if it cannot).
static func line(o: Dictionary) -> String:
	if int(o["base"]) <= 0:
		return ""
	if o["eyes"].is_empty():
		return Loc.t("If it catches the company here: %d%% that it lies in ambush. Nobody in the company has eyes for it.") % int(o["chance"])
	return Loc.t("If it catches the company here: %d%% that it lies in ambush (%d%% but for the company's eyes).") % [int(o["chance"]), int(o["base"])]


## The encounter window's text: caught, or seen in time (by the first of the company's eyes); "" for neither.
static func text(state: String, o: Dictionary) -> String:
	if state == "caught":
		var help := Loc.t("Nobody in the company had eyes for it.")
		if not o["eyes"].is_empty():
			var who := ", ".join(o["eyes"].slice(0, 2).map(func(e): return str(e[0])))
			if o["eyes"].size() > 2:
				who = Loc.t("%s and %d more") % [who, o["eyes"].size() - 2]
			help = Loc.t("%s kept watch, and saw nothing.") % who
		return Loc.t("The company is caught on the march: they lay in wait on both sides of the way.") + " " + help
	if state != "seen":
		return ""
	var first := str(o["eyes"][0][0]) if not o["eyes"].is_empty() else Loc.t("Somebody")
	var where: Dictionary = o.get("where", {})
	var sign := Loc.t("%s holds up a hand. The grass ahead lies flat against the wind: somebody is in it.")
	if where.get("night", false):
		sign = Loc.t("%s holds up a hand. The frogs ahead have gone quiet, all at once.")
	elif where.get("ground") == "forest":
		sign = Loc.t("%s holds up a hand. There is no birdsong: somebody is lying among those trees.")
	elif where.get("ground") == "hills":
		sign = Loc.t("%s holds up a hand. A stone rolls down where nobody walks: somebody is up there.")
	elif where.get("ground") == "bog":
		sign = Loc.t("%s holds up a hand. The herons ahead have all gone up at once: somebody is lying in those reeds.")
	return sign % first + " " + Loc.t("The company forms its line in time, and they have to come out and fight.")


## A background's line about ambushes, for its description ("" for most).
static func background_line(id: String) -> String:
	if ROAD_WISE.has(id):
		return Loc.t("Takes %d%% off the chance of being ambushed.") % ROAD_EYE
	return Loc.t("Takes %d%% off the chance of being ambushed.") % EYE if EYED.has(id) else ""
