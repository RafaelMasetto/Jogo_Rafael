class_name Taming
extends RefCounted
## Step 43d (docs/pets.md, *Taming*): a wild beast caught alive in battle (Mechanics.noose) and broken in on the road, in the company's one cage; and the
## young of a cleared den, raised by hand. Only those of a few backgrounds know how. Game.cage: {"beast": Combatant, already of its tamed kind, "done": days'
## work done, "need": days it takes, "next": the day something happens, "fed": whether it ate last night} ({}: empty); Game.young: [{"beast", "done", "fed"}].

## Who catches and breaks in, and how much surer their noose is, in %. The monsters (Pets.is_monster, step 43e) are a bear-leader's alone.
const TAMERS := {"hunter": 0, "trapper": 0, "houndsman": 0, "bear_leader": 10}
## The kit it takes: a piece of the company's (Gifts.KIT), sold by kennels.
const POLE := "catch_pole"
## A noose's chance, in %, on a beast of the tamer's level; for each level between them; the least and the most.
const NOOSE := {"tame_wolf": 25, "tame_boar": 20, "tame_spider": 5, "tame_ant": 10}
const MONSTER_TAMER := "bear_leader"
const NOOSE_LEVEL := 5
const NOOSE_LEAST := 5
const NOOSE_MOST := 75
## The share of its Health a beast must be under.
const NOOSE_BELOW := 1.0 / 3.0
## No beast comes out of the cage above this level, however old it was when caught.
const CAUGHT_MOST := 4
## Breaking in: how much faster a day in camp goes; how often something happens, and what it costs or gives, in days.
const CAMP_PACE := 1.5
const TROUBLE_EVERY := 4
const SULK_DAYS := 2.0
const KIND_DAYS := 1.0
## The last throw, in %: that it takes the leash, more or less for each level between them; the share of the rest that only needs more time, and how much.
const LEASH := 65
const LEASH_LEVEL := 5
const LEASH_LEAST := 40
const LEASH_MOST := 90
const AGAIN := 0.67
const AGAIN_DAYS := 4.0
## The young: which a cleared den may have, how likely, and the days it takes to raise one (Pets.KINDS "young" has a monster's). Step 43e: the second of each den,
## its great kind, comes only when one of those has died there, from Hard times on, half of the times.
const DENS := {"wolf_den": ["tame_wolf", "tame_warg"], "boar_wallow": ["tame_boar", "tame_great_boar"], "spider_nest": ["tame_spider", "tame_spitter"],
	"ant_hill": ["tame_ant", "tame_ant_soldier"]}
const LITTER := 0.35
const GREAT_SHARE := 0.5
const YOUNG_DAYS := 40.0
## Step 43e, how settlements take them (manner): what the watch asks a day for each that has to wait outside the gate, and what it costs the company's name when it
## is not paid; what a beast stared at costs it, once in so many days a settlement. Whose people take which kinds as they come.
const GATE_PAY := 5
const GATE_UNPAID := -4
const STARES := -2
const STARE_DAYS := 20
const UNMOVED := {"elf": ["tame_wolf", "tame_warg"], "dwarf": ["tame_ant", "tame_ant_soldier"], "centaur": ["tame_wolf", "tame_boar"], "winged": ["tame_spider"]}
enum Manner {FREE, STARED, OUTSIDE}
## What a kennel gives for a caged beast and for a young one, as shares of a tamed one's worth.
const CAGED_WORTH := 0.35
const YOUNG_WORTH := 0.25
## What a caged beast eats, times its kind's own.
const CAGED_EATS := 2


static func is_tamer(m: Combatant) -> bool:
	return m != null and TAMERS.has(m.background_id)


## Step 43e: whether "m" (null: anybody) could throw a noose over this wild beast.
static func can_tame(m: Combatant, wild: Combatant) -> bool:
	var kind := Pets.tame_of(wild.kit_id)
	return kind != "" and (m == null or handles(m, kind))


## Whether "m" knows how to bring up or break in one of this kind.
static func handles(m: Combatant, kind: String) -> bool:
	return m.background_id == MONSTER_TAMER if Pets.is_monster(kind) else is_tamer(m)


## The company's best tamer of this kind here (null: none; "": of wolves and boars).
static func tamer(kind := "") -> Combatant:
	var best: Combatant = null
	for m in Game.company:
		if handles(m, kind) and m.hp > 0 and (best == null or m.level > best.level):
			best = m
	return best


## Whether a beast could be brought home: the kit is there and the cage is empty.
static func cage_ready() -> bool:
	return Game.has_kit(POLE) and Game.cage.is_empty()


## The chance of a noose, whatever the state of the beast.
static func noose_chance(m: Combatant, beast: Combatant) -> int:
	return clampi(int(NOOSE.get(Pets.tame_of(beast.kit_id), 0)) + int(TAMERS.get(m.background_id, 0)) + NOOSE_LEVEL * (m.level - beast.level), NOOSE_LEAST, NOOSE_MOST)


# ------------------------------------------------------------------ the cage

## Into the cage: the beast of a battle's noose, by its sheet there.
static func put_in(wild: Combatant) -> bool:
	if not Game.cage.is_empty() or Pets.tame_of(wild.kit_id) == "":
		return false
	var beast := Pets.from_wild(wild, Game.rng, _names())
	Game.cage = {"beast": beast, "done": 0.0, "need": float(Pets.KINDS[beast.kit_id]["days"]), "next": Game.day() + TROUBLE_EVERY, "fed": true}
	Game.add_log("[color=#e0b060]%s[/color]" % Loc.t("A %s rides in the cage. About %d days to break it in, if somebody who knows how stays with the company.") % [
		Pets.wild_name(beast.kit_id).to_lower(), roundi(float(Game.cage["need"]))])
	return true


static func _names() -> Array:
	return Game.all_pets().map(func(p): return p.display_name) + Game.young.map(func(y): return y["beast"].display_name) \
		+ ([] if Game.cage.is_empty() else [Game.cage["beast"].display_name])


## The mouths of the cage and of the young, a night.
static func mouths() -> int:
	var n := 0 if Game.cage.is_empty() else Pets.eats(Game.cage["beast"]) * CAGED_EATS
	return n + Game.young.size()


## What is left of the fodder ("portions") goes to the cage, then to the young.
static func feed(portions: int) -> void:
	if not Game.cage.is_empty():
		portions -= Pets.eats(Game.cage["beast"]) * CAGED_EATS
		Game.cage["fed"] = portions >= 0
	for y in Game.young:
		portions -= 1
		y["fed"] = portions >= 0


## Time goes by: with a tamer in the company and something to eat, the work goes on, faster in camp.
static func pass_time(dd: float, camping: bool) -> void:
	var work := dd * (CAMP_PACE if camping else 1.0)
	if not Game.cage.is_empty() and Game.cage["fed"] and tamer(_caged_kind()) != null:
		Game.cage["done"] = float(Game.cage["done"]) + work
	for y in Game.young:
		if y["fed"] and tamer(y["beast"].kit_id) != null:
			y["done"] = float(y["done"]) + work


static func _caged_kind() -> String:
	return "" if Game.cage.is_empty() else Game.cage["beast"].kit_id


## The days it takes to raise one of this kind.
static func young_days(kind: String) -> float:
	return float(Pets.KINDS[kind].get("young", YOUNG_DAYS))


## A new day: something may happen at the cage, and whoever is ready comes out of it, or out of the basket.
static func daily(on_day: int) -> void:
	for y in Game.young.duplicate():
		if float(y["done"]) >= young_days(y["beast"].kit_id):
			Game.young.erase(y)
			_join(y["beast"], Loc.t("%s is grown, and has known no other pack than the company: somebody may lead it now."))
	if Game.cage.is_empty() or tamer(_caged_kind()) == null:
		return
	if float(Game.cage["done"]) >= float(Game.cage["need"]):
		_last_throw()
	elif on_day >= int(Game.cage["next"]):
		Game.cage["next"] = on_day + TROUBLE_EVERY
		_trouble(["bites", "sulks", "calls", "eats"][Game.rng.randi() % 4])


## The chance that the last throw goes well.
static func leash_chance() -> int:
	var by := tamer(_caged_kind())
	return 0 if by == null or Game.cage.is_empty() else clampi(LEASH + LEASH_LEVEL * (by.level - Game.cage["beast"].level), LEASH_LEAST, LEASH_MOST)


static func _last_throw() -> void:
	var beast: Combatant = Game.cage["beast"]
	var by := tamer(_caged_kind())
	if Game.rng.randi_range(1, 100) <= leash_chance():
		Game.cage = {}
		_join(beast, Loc.t("The cage stands open and %s has not run: it takes the leash. Half wild still, but the company's."))
	elif Game.rng.randf() < AGAIN:
		Game.cage["need"] = float(Game.cage["done"]) + AGAIN_DAYS
		Game.add_log(Loc.t("%s opens the cage, looks the beast in the eye, and shuts it again. Not yet: some days more.") % by.display_name)
	else:
		Game.cage = {}
		Game.add_log("[color=#ff8a70]%s[/color]" % Loc.t("In the morning the cage is empty, and the tracks go one way only. The beast is gone."))


static func _join(beast: Combatant, words: String) -> void:
	beast.hp = beast.max_hp
	Game.pets.append(beast)
	Game.add_log("[color=#a0e090]%s[/color]" % words % beast.display_name)


## What may happen at the cage: it bites whoever breaks it in, will not eat, calls its kin, or takes the meat from the hand.
static func _trouble(what: String) -> void:
	var by := tamer(_caged_kind())
	var beast: Combatant = Game.cage["beast"]
	var name := Pets.wild_name(beast.kit_id).to_lower()
	match what:
		"bites":
			var hurt := by.add_random_injury(Game.rng)
			Game.add_log("[color=#ff8a70]%s[/color]" % Loc.t("%s put a hand too far into the cage. The %s was waiting for it: %s.") % [by.display_name, name, Combatant.injury_name(hurt).to_lower()])
		"sulks":
			Game.cage["need"] = float(Game.cage["need"]) + SULK_DAYS
			Game.add_log(Loc.t("The %s lies with its face to the bars and will not eat. That is two days lost.") % name)
		"calls":
			var kin := GameData.kin_of(beast.kit_id)
			var band: EnemyParty = null
			if Game.world != null:
				band = Game.world.spawn_party_near(Game.rng, WorldState.stage(Game.time_days, Game.glory), kin, _some_way_off())
			Game.add_log("[color=#ff8a70]%s[/color]" % (Loc.t("The %s calls all night. Toward morning something answers, not far off.") if band != null \
				else Loc.t("The %s calls all night. Nothing answers.")) % name)
		"eats":
			Game.cage["done"] = float(Game.cage["done"]) + KIND_DAYS
			Game.add_log("[color=#a0e090]%s[/color]" % Loc.t("The %s takes a strip of meat from %s's hand, and leaves the hand. That is a day won.") % [name, by.display_name])


## A walkable tile some way from the company, for whatever answers.
static func _some_way_off() -> Vector2i:
	var here: Vector2i = Game.world.world_to_cell(Game.world.player_pos)
	for i in 24:
		var at := here + Vector2i(Vector2.from_angle(Game.rng.randf() * TAU) * 8.0)
		if Game.world.is_walkable(at):
			return at
	return here + Vector2i(6, 0)


## The beast is let out where it was going to go anyway.
static func let_go() -> void:
	if Game.cage.is_empty():
		return
	Game.add_log(Loc.t("The cage is opened on the road, and everybody stands well back. The %s does not say goodbye.") % Pets.wild_name(Game.cage["beast"].kit_id).to_lower())
	Game.cage = {}


# ------------------------------------------------------------------ the young

## A den the company has cleared may have one that is too young to run.
static func litter(lair: Lair) -> bool:
	if not DENS.has(lair.kind) or Game.rng.randf() >= LITTER:
		return false
	var kind := str(DENS[lair.kind][0])
	var great := str(DENS[lair.kind][1])
	if lair.garrison.has(Pets.KINDS[great]["wild"]) and WorldState.stage(Game.time_days, Game.glory) >= 1 and Game.rng.randf() < GREAT_SHARE:
		kind = great  # step 43e
	take_young(kind)
	var words := ""
	match lair.kind:
		"wolf_den":
			words = Loc.t("Under the roots at the back of the den, a whelp with its eyes hardly open. %s puts it inside a coat and says nothing.")
		"boar_wallow":
			words = Loc.t("In the mud of the wallow, a striped piglet that will not leave its mother. %s carries it off under one arm, screaming.")
		"spider_nest":
			words = Loc.t("Behind the last web hangs one egg nobody has trodden on, warm as bread. %s wraps it in a scarf, and by evening the scarf is moving.")
		"ant_hill":
			words = Loc.t("In the deepest chamber lies a fat white grub, as long as an arm, waiting to be fed. %s feeds it. That settles the matter.")
	Game.add_log("[color=#e0b060]%s[/color]" % (words % (tamer(kind) if tamer(kind) != null else Game.company[0]).display_name))
	if kind == great:
		Game.add_log(Loc.t("It is far too big for its age. This is one of the great kind: %s.") % Pets.wild_name(kind).to_lower())
	if tamer(kind) == null:
		Game.add_log(Loc.t("Nobody in the company knows how to raise it: a kennel would pay for it."))
	return true


static func take_young(kind: String) -> void:
	var beast := Pets.make(kind, Game.rng, _names())
	Pets.set_raised(beast)
	Game.young.append({"beast": beast, "done": 0.0, "fed": true})


# ------------------------------------------------------------------ selling, and words

static func caged_price(t: Town) -> int:
	var beast: Combatant = Game.cage["beast"]
	return maxi(1, roundi(int(Pets.KINDS[beast.kit_id]["price"]) * CAGED_WORTH * (1.0 + Pets.LEVEL_WORTH * (beast.level - 1)) * Game.price_factor(t)))


static func young_price(t: Town, index: int) -> int:
	return maxi(1, roundi(int(Pets.KINDS[Game.young[index]["beast"].kit_id]["price"]) * YOUNG_WORTH * (1.0 + float(Game.young[index]["done"]) / young_days(Game.young[index]["beast"].kit_id)) * Game.price_factor(t)))


## Sells the beast of this name to a kennel, the caged one or a young one.
static func sell(t: Town, name: String) -> bool:
	if not Facilities.has(t, "kennel") or t.is_sacked(Game.day()):
		return false
	var price := 0
	if not Game.cage.is_empty() and Game.cage["beast"].display_name == name:
		price = caged_price(t)
		Game.add_log(Loc.t("Sold the caged %s for %d gold.") % [Pets.wild_name(Game.cage["beast"].kit_id).to_lower(), price])
		Game.cage = {}
	else:
		for i in Game.young.size():
			if Game.young[i]["beast"].display_name == name:
				price = young_price(t, i)
				Game.add_log(Loc.t("Sold %s for %d gold.") % [name, price])
				Game.young.remove_at(i)
				break
	Game.gold += price
	return price > 0


static func days_left(done: float, need: float) -> int:
	return maxi(0, ceili(need - done))


static func caged_text() -> String:
	var beast: Combatant = Game.cage["beast"]
	if tamer(_caged_kind()) == null:
		return Loc.t("In the cage. Nobody here knows how to break it in.")
	if not Game.cage["fed"]:
		return Loc.t("In the cage, and hungry: the work stands still until it is fed.")
	return Loc.t("In the cage. %d day(s) more, then %d%% that it takes the leash.") % [days_left(float(Game.cage["done"]), float(Game.cage["need"])), leash_chance()] \
		if beast != null else ""


static func caged_tip() -> String:
	return Loc.t("%s breaks it in: a day's work each day on the road, half as much again in camp, none while it goes hungry (it eats %d food a night). Every %d days or so something happens: it bites, sulks, calls its kin, or eats from the hand. At the end one throw: %d%% for a tamer of its level, %d%% more or less for each level between them, from %d%% to %d%%; if it fails, most often some days more, sometimes an empty cage. A kennel buys it as it is.") % [
		tamer(_caged_kind()).display_name if tamer(_caged_kind()) != null else Loc.t("A bear-leader, and nobody else,") if Pets.is_monster(_caged_kind()) \
			else Loc.t("Whoever knows how (a hunter, a trapper, a houndsman, a bear-leader)"), Pets.eats(Game.cage["beast"]) * CAGED_EATS, TROUBLE_EVERY,
		LEASH, LEASH_LEVEL, LEASH_LEAST, LEASH_MOST]


static func young_text(y: Dictionary) -> String:
	if tamer(y["beast"].kit_id) == null:
		return Loc.t("Too young to lead. Nobody here knows how to raise it.")
	if not y["fed"]:
		return Loc.t("Too young to lead, and hungry: it does not grow until it is fed.")
	return Loc.t("Too young to lead: %d day(s) more.") % days_left(float(y["done"]), young_days(y["beast"].kit_id))


static func young_tip(kind: String) -> String:
	if Pets.is_monster(kind):  # step 43e
		return Loc.t("Raised by hand over %d days, fewer with nights in camp, while a bear-leader is with the company: nobody else knows how. It eats 1 food a night. Once grown it is Faithful and never half wild. A kennel buys it, for more the older it is.") % roundi(young_days(kind))
	return Loc.t("Raised by hand over %d days, fewer with nights in camp, while a hunter, a trapper, a houndsman or a bear-leader is with the company. It eats 1 food a night. Once grown it is Faithful and never half wild. A kennel buys it, for more the older it is.") % roundi(YOUNG_DAYS)


# ------------------------------------------------------------------ how people take them (step 43e)

## How a settlement (null: any) takes one of this kind: dogs, hogs and cats go anywhere; a tamed wolf or boar is stared at; a monster waits outside the gate.
static func manner(kind: String, t: Town = null) -> int:
	if not Pets.KINDS.get(kind, {}).has("wild") or (t != null and UNMOVED.get(t.favored_race, []).has(kind)):
		return Manner.FREE
	return Manner.OUTSIDE if Pets.is_monster(kind) else Manner.STARED


static func _taken(t: Town, how: int) -> Array:
	return Game.all_pets().filter(func(p): return manner(p.kit_id, t) == how)


## What the watch asks today for those who wait outside the gate.
static func gate_pay(t: Town) -> int:
	return _taken(t, Manner.OUTSIDE).size() * GATE_PAY


## The company comes in: the watch is paid once a day, and whoever is stared at is talked about.
static func arrive(t: Town) -> void:
	if t.is_sacked(Game.day()):
		return
	var out := _taken(t, Manner.OUTSIDE)
	if not out.is_empty() and int(Game.gate_days.get(t.id, 0)) != Game.day():
		Game.gate_days[t.id] = Game.day()
		var names := ", ".join(out.slice(0, 3).map(func(p): return p.display_name))
		if Game.gold >= gate_pay(t):
			Game.gold -= gate_pay(t)
			Game.add_log(Loc.t("%s: %s cannot come in. The watch stands by outside the gate, for %d gold.") % [t.display_name, names, gate_pay(t)])
		else:
			Game.change_reputation(t, GATE_UNPAID, 0, "beasts")
			Game.add_log("[color=#ff8a70]%s[/color]" % Loc.t("%s: %s cannot come in, and there is no gold for the watch. The gate is shut behind the company, and people stand on the wall all day.") % [t.display_name, names])
	if not _taken(t, Manner.STARED).is_empty() and Game.day() - int(Game.stare_days.get(t.id, -STARE_DAYS)) >= STARE_DAYS:
		Game.stare_days[t.id] = Game.day()
		Game.change_reputation(t, STARES, 0, "beasts")
		Game.add_log(Loc.t("%s: mothers call their children in as %s goes by.") % [t.display_name, _taken(t, Manner.STARED)[0].display_name])


## The front page's line about them ("" for none).
static func gate_text(t: Town) -> String:
	var parts: Array = []
	var out := _taken(t, Manner.OUTSIDE)
	if not out.is_empty():
		parts.append(Loc.t("Outside the gate, with the watch: %s.") % ", ".join(out.map(func(p): return p.display_name)))
	var stared := _taken(t, Manner.STARED)
	if not stared.is_empty():
		parts.append(Loc.t("Stared at: %s.") % ", ".join(stared.map(func(p): return p.display_name)))
	return " ".join(parts)


static func gate_tip() -> String:
	return Loc.t("Dogs, hogs and cats go anywhere. A tamed wolf or boar is stared at: %d standing, once in %d days a settlement. A tamed monster waits outside the gate, with a guard who is paid %d gold a day for each; without the gold, %d standing. Elves think nothing of wolves and wargs, dwarves of gold ants, centaurs of wolves and boars, the winged of spiders.") % [
		STARES, STARE_DAYS, GATE_PAY, GATE_UNPAID]


## How people take one of this kind, for its page and tooltip.
static func manner_text(kind: String) -> String:
	var fond: Array = UNMOVED.keys().filter(func(r): return UNMOVED[r].has(kind))
	var said := Loc.t("In settlements it waits outside the gate, with a guard at %d gold a day.") % GATE_PAY if Pets.is_monster(kind) \
		else Loc.t("In settlements people stare at it, and talk (%d standing, once in %d days in each).") % [STARES, STARE_DAYS]
	return said + ("" if fond.is_empty() else " " + Loc.t("Not among: %s.") % ", ".join(fond.map(func(r): return Loc.t(str(GameData.RACES[r]["plural"])).to_lower())))


# ------------------------------------------------------------------ words

## The tooltip of the kit, on the Company screen and at the kennel.
static func who_text() -> String:
	var who := Game.company.filter(is_tamer)
	return Loc.t("Nobody in the company knows how to use it yet: a hunter, a trapper, a houndsman or a bear-leader does.") if who.is_empty() \
		else Loc.t("Who knows how to use it: %s.") % ", ".join(who.map(func(m): return m.display_name))


# ------------------------------------------------------------------ saves (version 75)

static func cage_to_dict() -> Dictionary:
	return {} if Game.cage.is_empty() else Game.cage.merged({"beast": Game.cage["beast"].to_dict()}, true)


static func young_to_list() -> Array:
	return Game.young.map(func(y): return y.merged({"beast": y["beast"].to_dict()}, true))


static func cage_from(d) -> Dictionary:
	var beast := _beast_of(d)
	return {} if beast == null else {"beast": beast, "done": _number(d.get("done")), "need": maxf(1.0, _number(d.get("need"))), "next": int(_number(d.get("next"))), "fed": d.get("fed") != false}


static func young_from(list) -> Array:
	var out: Array = []
	if list is Array:
		for d in list:
			var beast := _beast_of(d)
			if beast != null:
				out.append({"beast": beast, "done": _number(d.get("done")), "fed": d.get("fed") != false})
	return out


static func _number(n) -> float:
	return float(n) if n is float or n is int else 0.0


static func _beast_of(d) -> Combatant:
	var beast := Pets.from_dict(d.get("beast")) if d is Dictionary else null
	return beast if beast != null and Pets.is_tamed(beast) else null
