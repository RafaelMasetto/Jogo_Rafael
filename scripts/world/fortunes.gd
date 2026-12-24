class_name Fortunes
extends RefCounted
## Step 42e (docs/facilities.md, *Wealth, and room for houses*): a settlement's wealth moves, a step at a time, and its places with it. What happens to it is worth
## points (COUNTS), kept by reason in Town.fortune, and looked at every LOOK_DAYS: enough of them, and it is a step richer or poorer. A step up brings back the place that
## shut last, or builds a new one; a step down shuts the newest. Both are news, and travel as the rest does (Trade.news).
##
## The company's own hand is in it: contracts done for a place, its robbers driven off, its raids broken.

const LOOK_DAYS := 20
## The points a step takes, and what is left of them when there were not enough.
const STEP := 5.0
const KEEPS := 0.5
## Days to build a place, and to open one again that had shut.
const BUILD_DAYS := 20
const AGAIN_DAYS := 5
## What each thing is worth. "plenty" and "none": a day, for each ware there is plenty or none of; "nature": at each look, for each step it stands above (less) or below
## (more) the wealth its land gave it, so that no luck lasts for ever.
const COUNTS := {"contract": 3.0, "cart": 0.3, "robbed": -2.5, "burnt": -4.0, "held": -4.0, "saved": 3.0, "sack": -14.0, "plenty": 0.03, "none": -0.15, "nature": 2.0, "keep": -1.0}
## What a settlement costs its people at each look, by its kind: about what it earns by itself (tools/fortune_sim.tscn), so that left alone as many sink as rise.
const KEEP := {"village": 1.0, "town": 1.1, "city": 2.2, "castle": 0.4}
const REASONS := {"contract": "contracts done for it", "cart": "merchants' carts come in", "robbed": "carts robbed", "burnt": "fires around it", "held": "robbers in what feeds it",
	"saved": "robbers driven off", "sack": "the sack", "plenty": "wares in plenty", "none": "wares it has none of", "nature": "what its land is worth", "keep": "what it costs to live there"}
## The points from which its fortunes are said to rise or to sink.
const TREND := 3.0


# ------------------------------------------------------------------ the points

## Something happened to "t" ("why": COUNTS), "times" times.
static func note(t: Town, why: String, times := 1.0) -> void:
	t.fortune[why] = _tidy(float(t.fortune.get(why, 0.0)) + float(COUNTS[why]) * times)


static func _tidy(x: float) -> float:
	return roundf(x * 100.0) / 100.0


static func points(t: Town) -> float:
	return _tidy(t.fortune.values().reduce(func(sum, p): return sum + float(p), 0.0))


## -1 sinking, 0 steady, 1 rising.
static func trend(t: Town) -> int:
	var p := points(t)
	return 1 if p >= TREND and t.wealth < Facilities.Wealth.RICH else -1 if p <= -TREND and t.wealth > Facilities.Wealth.POOR else 0


## The wealth just drawn is what its land gives it (Facilities.draw): every settlement begins there, with nothing noted, and they are not all looked at on the same day.
static func begin(w: WorldState) -> void:
	for t in w.towns:
		t.roots = t.wealth
		t.fortune = {}
		t.fortune_day = (t.id * 7) % LOOK_DAYS + 1 - LOOK_DAYS
		t.works = []
		t.shut = []


## A day of every settlement.
static func daily(w: WorldState, day: int) -> void:
	for t in w.towns:
		for ware in Trade.WARES:
			match Trade.level(t, ware):
				Trade.Level.PLENTY:
					note(t, "plenty")
				Trade.Level.NONE:
					note(t, "none")
		_open_doors(w, t, day)
		if day - t.fortune_day >= LOOK_DAYS:
			look(w, t, day)


## Every LOOK_DAYS: is it a step richer, or poorer?
static func look(w: WorldState, t: Town, day: int) -> void:
	t.fortune_day = day
	note(t, "keep", float(KEEP[t.kind]))
	if t.wealth != t.roots:
		note(t, "nature", t.roots - t.wealth)
	var p := points(t)
	if p >= STEP and t.wealth < Facilities.Wealth.RICH and not t.is_sacked(day):
		t.fortune = {}
		richer(w, t, day)
	elif p <= -STEP and t.wealth > Facilities.Wealth.POOR:
		t.fortune = {}
		poorer(w, t, day)
	else:
		for why in t.fortune.keys():
			t.fortune[why] = _tidy(float(t.fortune[why]) * KEEPS)
			if t.fortune[why] == 0.0:
				t.fortune.erase(why)


# ------------------------------------------------------------------ the places

static func room(t: Town) -> int:
	return int(Facilities.ROOM[t.kind][clampi(t.wealth, 0, Facilities.Wealth.RICH)])


static func richer(w: WorldState, t: Town, day: int) -> void:
	t.wealth += 1
	while t.facilities.size() + t.works.size() < room(t):
		if not t.shut.is_empty():
			t.works.append({"id": t.shut.pop_back(), "opens": day + AGAIN_DAYS, "again": true})
			continue
		var id := new_place(w, t, day)
		if id == "":
			return
		t.works.append({"id": id, "opens": day + BUILD_DAYS, "again": false})
		_tell(w, "building", t, id, day)


## What a settlement with room for one more builds: as the first draw (Facilities._pick), but only what the company could go into.
static func new_place(w: WorldState, t: Town, day: int) -> String:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([t.cell, day, "works"])
	var count := {}
	for id in Facilities.KINDS:
		count[id] = w.towns.filter(func(o): return o.facilities.has(id)).size()
	var ids: Array = Facilities.KINDS.keys().filter(func(id): return Facilities.is_open(id) and not _building(t, id))
	return Facilities._pick(w, t, ids, count, dice)


static func _building(t: Town, id: String) -> bool:
	return t.works.any(func(x): return x["id"] == id)


static func poorer(w: WorldState, t: Town, day: int) -> void:
	t.wealth -= 1
	while t.facilities.size() + t.works.size() > room(t):
		if not t.works.is_empty():  # what is not finished is not
			var left: Dictionary = t.works.pop_back()
			if left["again"]:
				t.shut.append(left["id"])
			_forget(w, t, left["id"])
			continue
		var id := last_place(w, t)
		if id == "":
			return
		t.facilities.erase(id)
		t.shut.append(id)
		_tell(w, "shut", t, id, day)


## The newest of its places that may shut: never the last of its kind in the land ("" for none).
static func last_place(w: WorldState, t: Town) -> String:
	for i in range(t.facilities.size() - 1, -1, -1):
		var id := str(t.facilities[i])
		if Facilities.is_open(id) and w.towns.any(func(o): return o != t and o.facilities.has(id)):
			return id
	return ""


## Whatever is ready opens: a new place with a first stock of its own.
static func _open_doors(w: WorldState, t: Town, day: int) -> void:
	for x in t.works.duplicate():
		if day < int(x["opens"]) or t.is_sacked(day):
			continue
		var id := str(x["id"])
		t.works.erase(x)
		t.facilities.append(id)
		t.shops.erase(id)
		match id:
			"kennel":
				t.kennel_day = -100
			"merchants_hall":
				t.hall_day = -100
			"trophy_house":
				t.orders_day = 0
		_tell(w, "opened", t, id, day)


# ------------------------------------------------------------------ the talk of it

## News of a place, instead of whatever was said of it before.
static func _tell(w: WorldState, what: String, t: Town, id: String, day: int) -> void:
	_forget(w, t, id)
	w.news.append({"what": what, "town": t.id, "place": id, "party": "", "day": day, "told": false})


static func _forget(w: WorldState, t: Town, id: String) -> void:
	w.news = w.news.filter(func(n): return int(n["town"]) != t.id or n["place"] != id)


const NEWS := ["building", "opened", "shut"]


## Whether what the news says is still so.
static func holds(t: Town, n: Dictionary) -> bool:
	match str(n["what"]):
		"building":
			return _building(t, str(n["place"]))
		"opened":
			return t.facilities.has(n["place"])
		"shut":
			return t.shut.has(n["place"])
	return false


static func news_text(t: Town, n: Dictionary) -> String:
	var place := Facilities.name_of(str(n["place"]), t).to_lower()
	match str(n["what"]):
		"building":
			return Loc.t("Money has come to %s, and they are building. New there before long: %s.") % [t.display_name, place]
		"opened":
			return Loc.t("There is a new door open in %s: %s.") % [t.display_name, place]
	return Loc.t("Times are hard in %s, and shutters are up: no more %s.") % [t.display_name, place]


## The company has heard it, wherever it was told: what it knows of that settlement follows (Facilities.known).
static func heard(t: Town, n: Dictionary) -> void:
	var id := str(n["place"])
	match str(n["what"]):
		"opened":
			var list: Array = t.seen_places if t.seen_wealth >= 0 else t.heard
			if not list.has(id):
				list.append(id)
		"shut":
			t.seen_places.erase(id)
			t.heard.erase(id)


## What stands shut or half built, for the front page's tiles: "Opens on day 43".
static func status(t: Town, id: String) -> String:
	for x in t.works:
		if x["id"] == id:
			return Loc.t("Opens on day %d") % int(x["opens"])
	return Loc.t("Shuttered")


static func door_tip(t: Town, id: String) -> String:
	for x in t.works:
		if x["id"] == id:
			return Facilities.tip(id) + "\n" + ((Loc.t("It had shut. Times are better here, and it opens again on day %d.") if x["again"] else Loc.t("Being built, because the settlement has grown richer. It opens on day %d.")) % int(x["opens"]))
	return Facilities.tip(id) + "\n" + Loc.t("It has put its shutters up: the settlement has grown poorer. It opens again if times mend.")


## The wealth's words, and where it is going: "Well off, and rising".
static func wealth_text(t: Town) -> String:
	match trend(t):
		1:
			return Loc.t("%s, and rising") % Facilities.wealth_name(t)
		-1:
			return Loc.t("%s, and sinking") % Facilities.wealth_name(t)
	return Facilities.wealth_name(t)


## Its tooltip: what has counted lately, the sum, and when it is looked at again.
static func wealth_tip(t: Town, day: int) -> String:
	var lines: Array = [Facilities.wealth_tip()]
	lines.append(Loc.t("Every %d days its luck is weighed: at +%d it grows a step richer, and builds or opens again a place where there is room for one; at -%d a step poorer, and the newest shuts. Next on day %d.") % [
		LOOK_DAYS, int(STEP), int(STEP), t.fortune_day + LOOK_DAYS])
	var why := t.fortune.keys().filter(func(k): return absf(float(t.fortune[k])) >= 0.5)
	why.sort_custom(func(a, b): return absf(float(t.fortune[a])) > absf(float(t.fortune[b])))
	for k in why:
		lines.append("   %s: %+d" % [Loc.t(str(REASONS[k])), roundi(float(t.fortune[k]))])
	lines.append(Loc.t("Now: %+d.") % roundi(points(t)))
	lines.append(Loc.t("A contract done for it counts %d, a cart come in safely a little; carts robbed, fires and robbers around it count against it, and a sack most of all.") % int(COUNTS["contract"]))
	return "\n".join(lines)


static func all_texts() -> Array:
	return REASONS.values()


# ------------------------------------------------------------------ saves (version 77)

static func clean_fortune(d) -> Dictionary:
	var out := {}
	if d is Dictionary:
		for why in d:
			if COUNTS.has(str(why)) and (d[why] is float or d[why] is int):
				out[str(why)] = _tidy(float(d[why]))
	return out


## What is being built, from a save: known kinds that do not stand there already, each once.
static func clean_works(list, stand: Array) -> Array:
	var out: Array = []
	for x in list if list is Array else []:
		if x is Dictionary and Facilities.KINDS.has(str(x.get("id", ""))) and not stand.has(str(x["id"])) and not out.any(func(o): return o["id"] == str(x["id"])):
			out.append({"id": str(x["id"]), "opens": int(x.get("opens", 0)), "again": x.get("again") == true})
	return out
