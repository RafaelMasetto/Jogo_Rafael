class_name Pets
extends RefCounted
## Step 43a (docs/pets.md): the animals the company leads: war dogs and, later, hogs, cats and tamed beasts. An animal is a Combatant of a kit of its own
## (GameData.KITS, race "beast"), with a name; whoever leads it has it in place of a usable item (Combatant.pet), and the rest go with the
## wagon (Game.pets). In battle it stands at its handler's heel, on the leash, until loosed (BattleMechanics.unleash).

## "price"; "eats" units of food a night; "regions": the only ones whose kennels sell it (WorldNames.REGION_KEYS; none: all); "stock": how often a
## kennel has one.
const KINDS := {
	"war_dog": {"price": 120, "eats": 1, "stock": 3},
	"bull_mastiff": {"price": 300, "eats": 1, "regions": ["heartlands"], "stock": 2},
	"elkhound": {"price": 260, "eats": 1, "regions": ["north"], "stock": 2},  # step 43b: one breed a region
	"wolfhound": {"price": 320, "eats": 1, "regions": ["west"], "stock": 2},
	"steppe_sheepdog": {"price": 300, "eats": 1, "regions": ["east"], "stock": 2},
	"war_hog": {"price": 380, "eats": 2, "regions": ["south"], "stock": 2},
	"caracal": {"price": 340, "eats": 1, "regions": ["desert"], "stock": 2},
	# Step 43f, the peoples' own ("people"): sold only by the kennels of settlements where that people lives; anybody may lead one, and one of its own people best (led_by_own).
	# "bare": it wears a collar, but no coat.
	"mine_badger": {"price": 330, "eats": 1, "people": "dwarf", "stock": 2},
	"white_hound": {"price": 380, "eats": 1, "people": "elf", "stock": 2},
	"hunting_eagle": {"price": 360, "eats": 1, "people": "winged", "stock": 2, "bare": true},
	"coursers": {"price": 400, "eats": 2, "people": "centaur", "stock": 2},
	# Step 43d, never for sale: caught by a noose or raised from a den's young (Taming). "wild": the kit it was; "days" to break it in.
	"tame_wolf": {"price": 260, "eats": 1, "wild": "wolf", "days": 12},
	"tame_boar": {"price": 280, "eats": 2, "wild": "boar", "days": 14},
	# Step 43e, "monster": a bear-leader's alone; "raised": never caught, only brought up from a den's young; "young": the days that takes (Taming.YOUNG_DAYS).
	"tame_spider": {"price": 420, "eats": 1, "wild": "giant_spider", "days": 25, "monster": true, "young": 45},
	"tame_ant": {"price": 320, "eats": 1, "wild": "gold_ant", "days": 20, "monster": true, "young": 45},
	"tame_warg": {"price": 700, "eats": 2, "wild": "warg", "monster": true, "raised": true, "young": 60},
	"tame_great_boar": {"price": 720, "eats": 3, "wild": "great_boar", "monster": true, "raised": true, "young": 60},
	"tame_spitter": {"price": 760, "eats": 1, "wild": "spitting_spider", "monster": true, "raised": true, "young": 60},
	"tame_ant_soldier": {"price": 640, "eats": 1, "wild": "ant_soldier", "monster": true, "raised": true, "young": 60},
}
const NAMES := ["Bruno", "Argus", "Greta", "Odo", "Mira", "Tusk", "Fenn", "Hilda", "Boris", "Nero", "Dagna", "Rollo", "Vesna", "Garm", "Brisa",
	"Toro", "Skadi", "Ugo", "Petra", "Ruff", "Ansa", "Balder", "Cora", "Drago", "Elka", "Grim", "Isolda", "Knut", "Lupa", "Mastro"]
## How many a kennel has for sale, by the settlement's wealth, and for how many days before others come.
const FOR_SALE := [1, 2, 3, 4]
const STOCK_DAYS := 10
const SELL_SHARE := 0.5
## What a kennel asks to mend an animal, for each Health missing.
const MEND_PRICE := 2.0
## The leash's gifts, while it stands at its handler's heel: a war dog's to the night watch, in % of seeing a band come (each, up to WATCH_DOGS of
## them); a mastiff's to its handler, in % less for free attacks at them.
const WATCH := 6
const WATCH_DOGS := 3
const GUARD := 10
## Step 43b: an elkhound's, tiles its handler sees farther; a wolfhound's, their Initiative; a sheepdog's, their Defense; a caracal's, tiles nearer from which
## they are seen lying low. A war hog's: nothing pushes them.
const KEEN := 1
const QUICK := 10
const SHIELDING := 5
const QUIET := 1
## Step 43d: a tamed wolf's, how far its handler finds the hidden; a tamed boar's, in % less for blows by hand at its handler.
const SCENT := 3
const BRISTLES := 5
## Step 43e: a warg's, in % less for beasts at its handler; a gold ant's, the gold it digs up on a night in camp, by up to DIGGERS of them.
const WARG_FEAR := 10
const DUG := Vector2i(1, 3)
const DIGGERS := 3
## Step 43b: collars and coats, bought at a kennel for one animal and worn by it from then on, one of each "slot". "armor" (on top of its hide), "defense",
## "initiative", "resolve": added; "beasts": how much less sure beasts are of hitting it; "only": the kinds strong enough to carry it.
const GEAR := {
	"spiked_collar": {"slot": "collar", "price": 90, "name": "Spiked collar", "defense": 5, "beasts": 10},
	"brass_collar": {"slot": "collar", "price": 80, "name": "Brass-bound collar", "resolve": 10},
	"quilted_coat": {"slot": "coat", "price": 110, "name": "Quilted coat", "armor": 10},
	"leather_coat": {"slot": "coat", "price": 230, "name": "Boiled leather coat", "armor": 22, "initiative": -6},
	"mail_coat": {"slot": "coat", "price": 480, "name": "Mail coat", "armor": 38, "initiative": -14, "only": ["bull_mastiff", "war_hog", "tame_boar", "tame_warg", "tame_great_boar"]},
}
const GEAR_SLOTS := ["collar", "coat"]
## Step 43c: an animal grows on the people's XP table, no higher than this. Each level its breed's four gifts rise (stat -> how strongly, as Prowess's
## flames: GameData.PROWESS_RISE); every BITE_EVERY levels its bite does 1 damage more, and each level its hide thickens. A skill point every second
## level, five in all.
const MAX_LEVEL := 11
const POINT_EVERY := 2
const BITE_EVERY := 3
const HIDE_RISE := 2
## What each level adds to the price a kennel gives for it.
const LEVEL_WORTH := 0.15
const GROWS := {
	"war_dog": {"max_hp": 2, "melee_skill": 2, "melee_defense": 2, "initiative": 1},
	"bull_mastiff": {"max_hp": 3, "melee_skill": 2, "resolve": 2, "melee_defense": 1},
	"elkhound": {"max_hp": 2, "melee_skill": 2, "melee_defense": 1, "resolve": 2},
	"wolfhound": {"max_hp": 2, "melee_skill": 3, "melee_defense": 1, "initiative": 2},
	"steppe_sheepdog": {"max_hp": 3, "melee_skill": 1, "melee_defense": 2, "resolve": 2},
	"war_hog": {"max_hp": 3, "melee_skill": 2, "melee_defense": 1, "resolve": 1},
	"caracal": {"max_hp": 1, "melee_skill": 2, "melee_defense": 3, "initiative": 2},
	"mine_badger": {"max_hp": 2, "melee_skill": 2, "melee_defense": 2, "resolve": 2},
	"white_hound": {"max_hp": 2, "melee_skill": 2, "ranged_defense": 1, "resolve": 2},
	"hunting_eagle": {"max_hp": 1, "melee_skill": 3, "melee_defense": 2, "initiative": 2},
	"coursers": {"max_hp": 3, "melee_skill": 2, "melee_defense": 1, "initiative": 2},
	"tame_wolf": {"max_hp": 2, "melee_skill": 2, "melee_defense": 1, "initiative": 2},
	"tame_boar": {"max_hp": 3, "melee_skill": 2, "melee_defense": 1, "resolve": 1},
	"tame_spider": {"max_hp": 2, "melee_skill": 2, "melee_defense": 1, "resolve": 1},
	"tame_ant": {"max_hp": 2, "melee_skill": 2, "melee_defense": 2, "initiative": 2},
	"tame_warg": {"max_hp": 2, "melee_skill": 2, "melee_defense": 1, "resolve": 1},
	"tame_great_boar": {"max_hp": 3, "melee_skill": 1, "melee_defense": 1, "resolve": 1},
	"tame_spitter": {"max_hp": 1, "ranged_skill": 2, "ranged_defense": 1, "initiative": 1},
	"tame_ant_soldier": {"max_hp": 2, "melee_skill": 2, "melee_defense": 1, "resolve": 2},
}
## Step 43f, on the leash: a white hound's, its handler's Resolve; a pair of coursers', the tiles its handler moves for no AP each turn. (A badger's: no blow from hiding
## surprises its handler. An eagle's is the road's: Ambush.EAGLE_EYE; and it alone does not keep one of the winged on the ground.)
const CALM := 10
const START := 1
## Step 43d: a tamed beast the company did not raise is half wild below this level (half_wild).
const TAME_AT := 6
const FELL_MOOD := -8
const LOST_MOOD := -5


static func is_kind(kit_id: String) -> bool:
	return KINDS.has(kit_id)


static func is_pet(c: Combatant) -> bool:
	return c != null and KINDS.has(c.kit_id)


## A new animal of this kind, by these dice, with a name nobody in "taken" has.
static func make(kind: String, dice: RandomNumberGenerator, taken: Array = []) -> Combatant:
	var c := Combatant.create(kind, dice, false)
	var free := NAMES.filter(func(n): return not taken.has(n))
	c.display_name = str((free if not free.is_empty() else NAMES)[dice.randi() % (free.size() if not free.is_empty() else NAMES.size())])
	if kind == "coursers":  # step 43f: two of them, and so two names
		var others := NAMES.filter(func(n): return n != c.display_name)
		c.display_name += " & " + str(others[dice.randi() % others.size()])
	if KINDS[kind].get("raised", false):
		set_raised(c)  # step 43e: there is no other way to have one
	return c


## The kinds a kennel of this region sells; "people": of a settlement where that people lives (step 43f).
static func sold_in(region_key: String, people := "") -> Array:
	return KINDS.keys().filter(func(k): return not KINDS[k].has("wild") and (not KINDS[k].has("regions") or KINDS[k]["regions"].has(region_key)) \
		and (not KINDS[k].has("people") or KINDS[k]["people"] == people))


## Step 43f: whether somebody of its own people leads it ("handler": null for nobody).
static func led_by_own(c: Combatant, handler: Combatant) -> bool:
	return handler != null and is_pet(c) and KINDS[c.kit_id].get("people", "") == handler.race_id


static func people_text(kit_id: String) -> String:
	var people := str(KINDS.get(kit_id, {}).get("people", ""))
	return "" if people == "" else Loc.t("The animal of a people (%s): sold only where they live. Led by one of them, it is %d%% surer to hit and has %d more Resolve.") % [
		Loc.t(str(GameData.RACES[people]["plural"])).to_lower(), GameData.OWN_PEOPLE_HIT, GameData.OWN_PEOPLE_RESOLVE]


# ------------------------------------------------------------------ the tamed ones (step 43d, Taming)

## The kind a wild beast's kit becomes once caught and tamed ("": nobody catches it).
static func tame_of(kit_id: String) -> String:
	for k in KINDS:
		if KINDS[k].get("wild", "") == kit_id and not KINDS[k].get("raised", false):
			return k
	return ""


## Step 43e: a bear-leader's alone.
static func is_monster(kind: String) -> bool:
	return bool(KINDS.get(kind, {}).get("monster", false))


## How much of a fighter it is to a band that sizes the company up: half of one, and the great ones, that are only raised, a whole one.
static func fighter_share(kind: String) -> float:
	return 1.0 if KINDS.get(kind, {}).get("raised", false) else 0.5


static func is_tamed(c: Combatant) -> bool:
	return is_pet(c) and KINDS[c.kit_id].has("wild")


## "Wolf": what it was, while it is still in the cage.
static func wild_name(kit_id: String) -> String:
	return kind_name(str(KINDS[kit_id]["wild"]))


## Badly hurt, it may act for itself for a turn (Mechanics.goes_wild).
static func half_wild(c: Combatant) -> bool:
	return is_tamed(c) and not c.raised and c.level < TAME_AT


## The tamed beast a wild one becomes: its look, and a new sheet at its level (Taming.CAUGHT_MOST at most), the skill points still to spend.
static func from_wild(wild: Combatant, dice: RandomNumberGenerator, taken: Array) -> Combatant:
	var c := make(tame_of(wild.kit_id), dice, taken)
	c.look_id = wild.look_id
	c.sex = wild.sex
	c.gain_xp(GameData.XP_FOR_LEVEL[clampi(wild.level, 1, Taming.CAUGHT_MOST)], dice)
	return c


## Brought up by the company: Faithful, and never half wild.
static func set_raised(c: Combatant) -> void:
	c.raised = true
	if not c.skills.has("faithful"):
		c.skills.append("faithful")


# ------------------------------------------------------------------ growing (step 43c)

## Whether reaching this level gives it a skill point: 3, 5, 7, 9 and 11.
static func gives_point(level: int) -> bool:
	return level >= 1 + POINT_EVERY and level <= MAX_LEVEL and (level - 1) % POINT_EVERY == 0


## A level up: its breed's gifts rise by themselves. What each rose by is kept in last_veteran_rise, for whoever tells it.
static func grow(c: Combatant, dice: RandomNumberGenerator) -> void:
	c.last_veteran_rise = {}
	for stat in GROWS[c.kit_id]:
		var span: Array = GameData.PROWESS_RISE[stat][int(GROWS[c.kit_id][stat])]
		var rise := dice.randi_range(int(span[0]), int(span[1]))
		c.set(stat, int(c.get(stat)) + rise)
		if stat == "max_hp":
			c.hp += rise
		c.last_veteran_rise[stat] = rise


## Grown to a level at once, its points spent on "first", then at random (--pets=KIND:LEVEL, the tests).
static func raise(c: Combatant, to: int, dice: RandomNumberGenerator, first: Array = []) -> void:
	c.gain_xp(maxi(0, GameData.XP_FOR_LEVEL[clampi(to, 1, MAX_LEVEL)] - c.xp), dice)
	for id in first:
		c.learn_skill(str(id))
	while c.skill_points > 0:
		var open := c.learnable_skills()
		if open.is_empty():
			return
		c.learn_skill(str(open[dice.randi() % open.size()]))


## What its level adds to its bite and to its hide (0 for whoever is no animal of the company's).
static func bite_rise(c: Combatant) -> int:
	return floori((c.level - 1) / float(BITE_EVERY)) if is_pet(c) else 0


static func hide_rise(c: Combatant) -> int:
	return (c.level - 1) * HIDE_RISE if is_pet(c) else 0


## "Level 3, 260 of 450 XP": its level and what is left to the next.
static func level_text(c: Combatant) -> String:
	return Loc.t("Level %d (the most an animal reaches)") % c.level if c.next_level_xp() < 0 else Loc.t("Level %d  ·  XP %d of %d") % [c.level, c.xp, c.next_level_xp()]


static func level_tip(c: Combatant) -> String:
	return Loc.t("It gains XP like the people, for damage, kills and won battles, when it has been loosed; its handler gets none of it. Each level raises, by themselves: %s, and its hide by %d; every %d levels its bite does 1 damage more. A skill point at levels 3, 5, 7, 9 and 11, and no higher than %d.") % [
		", ".join(GROWS[c.kit_id].keys().map(func(s): return GameData.stat_name(s))), HIDE_RISE, BITE_EVERY, MAX_LEVEL]


# ------------------------------------------------------------------ collars and coats (step 43b)

static func gear_fits(id: String, c: Combatant) -> bool:
	return GEAR.has(id) and is_pet(c) and not (KINDS[c.kit_id].get("bare", false) and GEAR[id]["slot"] == "coat") and (not GEAR[id].has("only") or GEAR[id]["only"].has(c.kit_id))


## What its collar and coat add to a number ("armor", "defense", "initiative", "resolve", "beasts").
static func gear_sum(c: Combatant, key: String) -> int:
	var n := 0
	for slot in c.trappings:
		n += int(GEAR[c.trappings[slot]].get(key, 0))
	if c.has_skill("used_to_steel"):  # step 43c
		if key == "initiative":
			return maxi(0, n)
		if key == "armor":
			return roundi(n * GameData.STEEL_ARMOR)
	return n


static func gear_worth(c: Combatant) -> int:
	return c.trappings.values().reduce(func(sum, id): return sum + int(GEAR[id]["price"]), 0)


static func gear_name(id: String) -> String:
	return Loc.t(str(GEAR[id]["name"]))


## What a collar or a coat does: "Quilted coat: armor +10."
static func gear_text(id: String) -> String:
	var g: Dictionary = GEAR[id]
	var parts: Array = []
	for pair in [["armor", Loc.t("armor %+d")], ["defense", Loc.t("Defense %+d")], ["resolve", Loc.t("Resolve %+d")], ["initiative", Loc.t("Initiative %+d")]]:
		if g.has(pair[0]):
			parts.append(pair[1] % int(g[pair[0]]))
	if g.has("beasts"):
		parts.append(Loc.t("beasts are %d%% less sure of hitting it") % int(g["beasts"]))
	return "%s: %s." % [gear_name(id), ", ".join(parts)] + (" " + Loc.t("Only for: %s.") % ", ".join(g["only"].map(func(k): return kind_name(k).to_lower())) if g.has("only") else "")


## What a save says it wears: only what exists, in its own slot, and fits it.
static func clean_gear(d, c: Combatant) -> Dictionary:
	var out := {}
	if d is Dictionary:
		for slot in d:
			var id := str(d[slot])
			if GEAR_SLOTS.has(str(slot)) and gear_fits(id, c) and str(GEAR[id]["slot"]) == str(slot):
				out[str(slot)] = id
	return out


static func eats(c: Combatant) -> int:
	return int(KINDS.get(c.kit_id, {}).get("eats", 1))


static func kind_name(kit_id: String) -> String:
	return Loc.t(str(GameData.KITS[kit_id]["title"])) if GameData.KITS.has(kit_id) else kit_id


static func desc(kit_id: String) -> String:
	match kit_id:
		"war_dog":
			return Loc.t("Whatever its mother met on the road: rough-coated, quick and willing. Cheap, useful, and it asks no questions.")
		"bull_mastiff":
			return Loc.t("Bred in the Heartlands to pin a bull by the nose until the butcher came. It takes hold, and does not let go.")
		"elkhound":
			return Loc.t("A grey spitz of the North, tail curled tight, that will stand a bull elk off until the hunters come, and tell the whole valley where.")
		"wolfhound":
			return Loc.t("Tall, rough and silent, out of the West: kings gave them to kings. Nothing on four legs or two outruns it for long.")
		"steppe_sheepdog":
			return Loc.t("White as its flock, so the wolf finds it too late. In the East it is raised among the lambs, and thinks whoever leads it is one.")
		"war_hog":
			return Loc.t("The South's answer to every wall of shields: three hundredweight of bad temper with iron on its tusks. Elephants have run from one.")
		"caracal":
			return Loc.t("The Desert's tufted cat, flown at birds from the wrist of princes. It obeys because it has thought it over.")
		"mine_badger":
			return Loc.t("The dwarves send it ahead into a new gallery, and go where it goes. It has never been in a hurry, and never once turned back.")
		"white_hound":
			return Loc.t("White, with ears red as a wound. The elves say its cry is loud when it is far away, and soft when it stands beside you, and they do not say whose it is.")
		"hunting_eagle":
			return Loc.t("The winged take it from the nest and teach it nothing: they fly beside it until it has seen how they hunt. It weighs less than a cat, and wolves are afraid of it.")
		"coursers":
			return Loc.t("A sister and a brother of one litter, one fawn and one brindle, bred to run all day beside a centaur. Nobody has ever managed to buy only one.")
		"tame_wolf":
			return Loc.t("It walks a little to one side of the company, and the dogs of every village go quiet. It has not forgotten anything.")
		"tame_boar":
			return Loc.t("It follows whoever feeds it, at a trot, through whatever is in between. Nobody has found out what it thinks of them.")
		"tame_spider":
			return Loc.t("It sleeps under the wagon, folded up small, and wakes when anybody thinks of it. It has never once been late to supper.")
		"tame_ant":
			return Loc.t("It has mistaken the company for its hill, and keeps it very tidy. Things that were lost turn up in a row by the fire.")
		"tame_warg":
			return Loc.t("Raised in a coat, then in a tent, and now in the open, because there is no longer any choice. It lets one person cut its claws.")
		"tame_great_boar":
			return Loc.t("The piglet that screamed all the way from the wallow weighs what a horse weighs now. It still likes to be carried, and does not see the difficulty.")
		"tame_spitter":
			return Loc.t("It spits only when told, at what it is told, and on Sundays at the cook. The bear-leader says that is a sign of affection.")
		"tame_ant_soldier":
			return Loc.t("A head like a helmet and no thoughts in it but one: that this is the hill, and these are the eggs.")
	return ""


## What it gives its handler while on the leash ("c": this very animal, with what it has learned).
static func leash_text(kit_id: String, c: Combatant = null) -> String:
	var knows := func(id: String) -> bool: return c != null and c.has_skill(id)  # step 43c
	match kit_id:
		"war_dog":
			return Loc.t("On the leash: the night watch is %d%% likelier to see a band coming (for up to %d such dogs).") % [WATCH * (2 if knows.call("one_ear_open") else 1), WATCH_DOGS]
		"bull_mastiff":
			return Loc.t("On the leash: free attacks at its handler are %d%% less sure.") % (GUARD * (2 if knows.call("wide_as_a_door") else 1))
		"elkhound":
			return Loc.t("On the leash: its handler sees %d tile(s) farther.") % (KEEN * (2 if knows.call("nose_to_the_wind") else 1))
		"wolfhound":
			return Loc.t("On the leash: its handler has %d more Initiative.") % (QUICK * (2 if knows.call("at_their_stride") else 1))
		"steppe_sheepdog":
			return Loc.t("On the leash: its handler has %d more Defense, against shots too.") % (SHIELDING * (2 if knows.call("closer_than_a_shadow") else 1))
		"war_hog":
			return Loc.t("On the leash: nothing pushes its handler off their tile.")
		"caracal":
			return Loc.t("On the leash: its handler, lying low, is seen only from %d tile nearer.") % QUIET
		"mine_badger":  # step 43f
			return Loc.t("On the leash: it hears what comes over the ground, and no blow from hiding takes its handler by surprise.")
		"white_hound":
			return Loc.t("On the leash: its handler has %d more Resolve.") % (CALM * (2 if knows.call("calm_beside_it") else 1))
		"hunting_eagle":
			return Loc.t("Led by somebody, it watches the road from above: an ambush is %d%% less likely (one eagle counts). On the fist, it keeps none of the winged on the ground.") % (Ambush.EAGLE_EYE_MORE if knows.call("sees_the_hare") else Ambush.EAGLE_EYE)
		"coursers":
			return Loc.t("On the leash: the first %d tile(s) its handler moves each turn cost no AP.") % (START * (2 if knows.call("a_good_start") else 1))
		"tame_wolf":
			return Loc.t("On the leash: its handler smells out whoever lies low within %d tiles, as wolves do.") % SCENT
		"tame_boar":
			return Loc.t("On the leash: enemies who step up beside its handler think again: they strike %d%% less surely at them.") % BRISTLES
		"tame_spider":  # step 43e
			return Loc.t("On the leash: no net and no web catches its handler.")
		"tame_ant":
			return Loc.t("On the leash: each night in camp it digs, and brings its handler %d to %d gold (for up to %d such ants).") % [DUG.x, DUG.y, DIGGERS]
		"tame_warg":
			return Loc.t("On the leash: beasts strike %d%% less surely at its handler.") % WARG_FEAR
		"tame_great_boar":
			return Loc.t("On the leash: enemies all round its handler gain nothing from one another.")
		"tame_spitter":
			return Loc.t("On the leash: its handler's blade is wet with its venom, and whoever it wounds is poisoned.")
		"tame_ant_soldier":
			return Loc.t("On the leash: whatever takes AP from its handler takes 1 at most.")
	return ""


## Its numbers in a line: "Health 28/30 · Attack 54 · Bite 8-12 · Defense 14 · Armor 15 · Initiative 121 · Resolve 52".
static func numbers(c: Combatant) -> String:
	var bite := c.weapon_damage()
	if bool(c.weapon().get("ranged", false)):  # step 43e: one that spits
		return Loc.t("Health %d/%d · Aim %d · Spit %d-%d · Defense %d · Armor %d · Initiative %d · Resolve %d") % [c.hp, c.max_hp, c.ranged_skill, bite.x, bite.y,
			c.melee_defense, c.total_armor(), c.current_initiative(), c.current_resolve()]
	return Loc.t("Health %d/%d · Attack %d · Bite %d-%d · Defense %d · Armor %d · Initiative %d · Resolve %d") % [c.hp, c.max_hp, c.melee_skill, bite.x, bite.y,
		c.melee_defense, c.total_armor(), c.current_initiative(), c.current_resolve()]


## Its actions besides the plain bite, and its passives: [[name, what it does], ...].
static func knacks(c: Combatant) -> Array:
	var out: Array = []
	for id in GameData.item_actions(c.gear("right_hand")):
		if not ["bite", "gore", "spit"].has(id):
			out.append([GameData.action_name(id), action_text(id, c) if not WILD_TEXTS.has(id) else Loc.t(str(WILD_TEXTS[id]))])
	for id in c.skills:
		out.append([GameData.skill_name(id), GameData.skill_desc(id)])
	return out


## Step 43d: the wild kit's own actions, in words for the animal's page (in battle Battle.action_desc tells them with their numbers).
const WILD_TEXTS := {
	"hamstring": "A bite at the legs: a hit keeps the target from moving on its next turn.",
	"harry": "A quick bite, then a tile back out of reach, with no free attack on it for that.",
	"circle_the_prey": "Goes round to another side of the enemy next to it, with no free attack, and its next bite at them this turn is surer.",
	"bowl_over": "A shove of its whole weight: a hit knocks the target off balance, and costs them AP on their next turn.",
	"charge": "Runs in a straight line at an enemy and gores them at the end; every tile it runs adds 1 damage.",
	"web": "Throws its silk over an enemy next to it: a hit nets them, no moving on their next turn and an easy mark until then.",  # step 43e
	"pounce": "Leaps at an enemy over whoever is in the way, with no free attack, surer to hit. Once a battle.",
	"reel_in": "Drags somebody in a web or a net a tile nearer, with no roll.",
	"formic_spray": "A squirt of acid from a little way off: a little damage, all of it straight to Health, whatever the armor.",
	"haul_away": "Drags off a tile its way somebody who is held, netted or off balance.",
	"burrow": "Digs into the ground, out of reach, and comes up on its next turn some way off. Once a battle.",
	"drag_down": "A slow bite that pulls them over: a hit costs the target AP on their next turn.",
	"lunge": "Leaps in a straight line at an enemy and bites, surer to hit, with no free attack on the way.",
	"call_the_hunt": "A howl: every other wolf of its side runs at the nearest enemy, at once. Once a battle.",
	"trample": "Runs in a straight line through whoever stands there: each is struck, and loses AP on their next turn.",
	"stand_at_bay": "Until its next turn, every enemy who steps next to it is gored first.",
	"shoulder_barge": "A shove of its whole weight: a hit drives the target back up to 2 tiles, and into whoever is behind.",
	"blinding_spit": "Spits at the eyes: a hit makes the target strike less surely until the end of their next turn.",
	"acid_spatter": "Spatters a tile and those next to it: Health and armor burned, with no roll, and the acid stays on the ground.",
	"scuttle_back": "Runs back from its enemies, with no free attack on it.",
	"lock_jaws": "Jaws that close on a leg: whoever they hold cannot move until it lets go.",
	"crushing_hold": "Only on whoever is in its jaws: it cannot miss, and the armor drops a condition.",
	"shield_the_brood": "Until its next turn, the first blow at an ant next to it lands on it instead, and it strikes back.",
	"toss": "Gets its tusks under the target and throws them over its back: they land behind it, off balance.",
}


## Whether it can still turn on whoever is near, and until when.
static func wild_text(c: Combatant) -> String:
	if c.raised:
		return Loc.t("Raised by the company from the den's young: never half wild.")
	if not half_wild(c):
		return Loc.t("Tamed for good: it has not acted for itself since level %d.") % TAME_AT
	return Loc.t("Half wild until level %d: under a third of its Health it tests its nerve at the start of each turn, and if it fails it goes for whoever is nearest, friend or foe, until the turn ends. Whip and chain keeps it from that.") % TAME_AT


## What each of the animals' own actions does (Battle.action_desc and the Company screen).
static func action_text(id: String, c: Combatant = null) -> String:
	var share := roundi((float(GameData.ACTIONS[id].get("damage", 1.0)) + (c.act_mod(id, "damage") if c != null else 0.0)) * 100.0)
	var reach := int(GameData.ACTIONS[id].get("range", 0)) + (int(c.act_mod(id, "range")) if c != null else 0)
	var knows := func(skill: String) -> bool: return c != null and c.has_skill(skill)  # step 43c
	match id:
		"unleash":
			return Loc.t("Looses the animal at their heel: it runs to a free tile within %d and acts from the next round on, under your orders.") % GameData.UNLEASH_TILES
		"call_to_heel":
			return Loc.t("Calls their animal, next to them, back to the leash: off the field and out of harm, to be loosed again later.")
		"worry_the_heels":
			return Loc.t("A bite at the heels, for %d%% of the damage: a hit makes the target's next step cost %d AP more.") % [share, GameData.WORRY_AP]
		"fetch":
			return Loc.t("Runs to a fallen enemy within %d tiles and back, and brings their weapon to its handler's bag, if there is room: to be drawn in the fight, or kept.") % (GameData.FETCH_TILES + (GameData.SOFT_MOUTH_TILES if knows.call("soft_mouth") else 0))
		"take_the_arm":
			return Loc.t("Takes the weapon arm in its jaws, for %d%% of the damage: whoever it holds cannot move, and strikes %d%% less surely, until it lets go.") % [
				share, GameData.ARM_LESS_MORE if knows.call("jaws_of_the_pit") else GameData.ARM_LESS]
		"to_his_knees":
			return Loc.t("Only on somebody it holds: drags them down, off balance, and the next blow that hits them lands on the head.")
		"bay":
			return Loc.t("Bays at an enemy it sees within %d tiles: until the end of their next turn the whole company sees them, fog or not, and shots at them are %d%% surer.") % [reach, GameData.BAY_HIT_MORE if knows.call("tells_them_where") else GameData.BAY_HIT]
		"nose_down":
			return Loc.t("Finds every enemy hidden within %d tiles, by the nose: they are seen until the end of their next turn, and lie low no longer.") % GameData.NOSE_RANGE
		"run_down":
			return Loc.t("Runs up to %d tiles in a straight line at an enemy and bites: each tile it ran adds %d damage, twice that to one who flees. Free attacks, a levelled spear or anything in the way stop it.") % [reach, GameData.RUN_DAMAGE]
		"turn_the_quarry":
			return Loc.t("Snaps at a flank, for %d%% of the damage: a hit drives the target one tile toward its handler, or straight back when they are not on the field.") % share
		"watch_over":
			return Loc.t("Watches over a friend within %d tiles: until its next turn, the first enemy who strikes them by hand is bitten at once, if it can get to him in %d tiles.") % [reach, GameData.WATCH_TILES]
		"stand_him_off":
			return Loc.t("Growls at an enemy next to it: until the end of his next turn he cannot step up to the one it guards (whom it watches over, or its handler), and strikes %d%% less surely.") % GameData.STAND_OFF_LESS
		"shoulder_a_gap":
			return Loc.t("Shoves an enemy aside, for %d%% of the damage, and takes their ground: a hit moves them a tile to one side, their neighbour with them if need be, and costs them AP. It needs room at one end of the line.") % share
		"squeal":
			return Loc.t("Every other beast within %d tiles tests its nerve, the company's own too.") % (GameData.SQUEAL_RANGE + (GameData.SQUEAL_MORE if knows.call("ear_splitting") else 0))
		"over_their_heads":
			return Loc.t("Leaps up to %d tiles, over whoever is in the way, onto an enemy, with no free attack, and claws at the face: %d%% likelier to land on the head. It needs a free tile beside its prey.") % [reach, int(GameData.ACTIONS[id]["head_hit"])]
		"go_for_the_hand":
			return Loc.t("Only at somebody with a bow, a crossbow or something to throw, for %d%% of the damage: a hit, and they cannot shoot or throw until the end of their next turn.") % share
		# Step 43f, the peoples' own.
		"come_up_under":
			return Loc.t("Goes into the ground and comes up beside an enemy within %d tiles, under whoever is in the way, with no free attack, and claws at the legs: no shield counts. It needs a free tile beside its prey.") % reach
		"go_to_ground":
			return Loc.t("Digs itself in to the ears until its next turn: no shot or throw hits it, and blows by hand are %d%% less sure.") % GameData.EARTH_LESS
		"rip_the_straps":
			return Loc.t("Only at somebody whose armor still holds: no wound, but a hit tears off %d times its claws' damage in armor.") % GameData.STRAPS_TIMES
		"far_cry":
			return Loc.t("Only at an enemy %d to %d tiles away: they test their nerve, and the farther they are the louder they hear it, %d%% harder for each tile.") % [GameData.FAR_CRY_FROM, reach, GameData.FAR_CRY_TILE]
		"lead_astray":
			return Loc.t("Lets an enemy within %d tiles see it, and turns away: if their nerve fails they follow it %d tiles out of their line, with no free attack on them for it.") % [reach, GameData.ASTRAY_MORE if knows.call("deeper_into_the_trees") else GameData.ASTRAY_TILES]
		"the_third_cry":
			return Loc.t("Only at an enemy within %d tiles who is shaken already: they lose their next turn, with no roll.") % reach
		"stoop":
			return Loc.t("Falls on an enemy %d to %d tiles away out of the sky, over whoever is in the way, for %d%% of its talons' damage, and rises again a tile out of reach. It needs a free tile beside its prey.") % [3, reach, share]
		"wings_in_the_face":
			return Loc.t("Wings beaten in the face, for %d%% of the damage: whoever is hit gives nobody a free attack until the end of their next turn, and friends walk away from them.") % share
		"drop_a_stone":
			return Loc.t("A stone from high above on an enemy within %d tiles, with no roll: %d to %d Health, whatever the armor, and %d AP lost on their next turn.") % [reach, GameData.STONE_DAMAGE.x, GameData.STONE_DAMAGE.y, GameData.STONE_AP]
		"one_each":
			return Loc.t("Each takes one, and has it all to itself: a bite at an enemy next to them and another at a second enemy within %d tiles, each for %d%% of the damage. Only while both bite.") % [GameData.APART_MORE if knows.call("wider_apart") else GameData.APART_TILES, share]
		"between_them":
			return Loc.t("One on each side of an enemy next to them: until the end of his next turn, every blow by hand at him is %d%% surer.") % (GameData.BETWEEN_MORE if knows.call("nowhere_to_look") else GameData.BETWEEN_HIT)
		"set_the_pace":
			return Loc.t("Runs at the side of a friend within %d tiles: the first %d tiles that friend moves on their next turn cost no AP.") % [reach, GameData.PACE_TILES]
		# Step 43d: the handlers' own, and the tamed ones' thirds.
		"unleash_second":
			return Loc.t("Looses the animal on the second leash: it runs to a free tile within %d and acts from the next round on, under your orders.") % GameData.UNLEASH_TILES
		"noose":
			return Loc.t("A noose on a pole, for a wolf or a wild boar next to them (a bear-leader's: a giant spider or a gold ant too) that is under a third of its Health and held, netted or off balance: caught, it is out of the fight and goes home in the cage. A miss, and it goes for them at once. The chance, by their level and the beast's, is shown over it. It takes the catch-pole and cage, empty.")
		"sic":
			return Loc.t("Points at an enemy they see: their loosed animals are %d%% surer of hitting him, until the end of each one's next turn.") % GameData.SIC_HIT
		"mends_the_paw":
			return Loc.t("One of the company's animals next to them gets %d Health back. Once per battle.") % GameData.PAW_HEALTH
		"two_hunters":
			return Loc.t("A bite, and its handler, if the same enemy is in reach of their weapon, strikes too, at once and for nothing.")
		"under_the_rim":
			return Loc.t("Its tusks go in under the shield: neither shield nor Shield Wall counts, and a hit leaves the shield useless until its bearer's next turn.")
		# Step 43e: the monsters' thirds.
		"silk_bandage":
			return Loc.t("Spins its silk over the wound of a friend next to it: %d Health back, and the bleeding stops. Each friend once a battle.") % GameData.SILK_HEALTH
		"undermine":
			return Loc.t("Takes the ground from under an enemy within %d tiles, with no roll: they are stuck to the end of their next turn, and lose %d AP on it. Not somebody who flies.") % [reach, GameData.UNDERMINE_AP]
		"cull_the_stray":
			return Loc.t("Only at an enemy with none of their own beside them: %d%% of a bite's damage, %d%% surer to hit.") % [share, int(GameData.ACTIONS[id]["hit"])]
		"broadside":
			return Loc.t("Stands crosswise until its next turn: shots and throws at a friend next to it are %d%% less sure.") % GameData.BROADSIDE_LESS
		"eat_the_blade":
			return Loc.t("Spits on the weapon an enemy holds: no damage, but a hit makes that weapon do %d%% less for the rest of the battle.") % roundi(100.0 * (1.0 - GameData.ETCHED_DAMAGE))
		"carry_them_out":
			return Loc.t("Takes a friend next to it in its jaws and runs up to %d tiles with them, to wherever the enemy is farthest. Nobody gets a free attack on either.") % GameData.CARRY_TILES
		# Step 43c: the thirds, learned.
		"cold_nose":
			return Loc.t("Pushes its nose into the hand of a friend next to it: shaken or fleeing, they take heart by a step, and they shed %d fatigue.") % GameData.NOSE_FATIGUE
		"drag_him_out":
			return Loc.t("Only with somebody in its jaws: backs straight away from them, up to %d tiles, and they come with it, still held. It needs free ground behind it.") % GameData.DRAG_TILES
		"hold_at_bay":
			return Loc.t("Dances before an enemy next to it, always out of reach and never out of the way: until the end of their next turn they cannot move, and strike at it %d%% less surely.") % GameData.HELD_OFF_LESS
		"end_of_the_course":
			return Loc.t("Only at somebody it has run down or turned, this turn or the one before: %d%% of a bite's damage, and %d%% likelier to land on the head.") % [share, int(GameData.ACTIONS[id]["head_hit"])]
		"drive_them_off":
			return Loc.t("At every enemy next to it, for %d%% of the damage: each one hit is driven a tile back, or staggered where there is no room.") % share
		"rake_the_line":
			return Loc.t("At an enemy next to it and at whoever stands at their two sides, for %d%% of the damage: each one hit is knocked off balance.") % share
		"out_of_the_air":
			return Loc.t("Until its next turn, the first arrow, bolt or throw at it, or at a friend next to it, is struck out of the air and hits nobody.")
	return ""


## The whole of it, for a tooltip.
static func tip(c: Combatant) -> String:
	var lines: Array = ["%s, %s" % [c.display_name, kind_name(c.kit_id)], desc(c.kit_id), numbers(c), leash_text(c.kit_id, c), level_text(c)]
	for k in knacks(c):
		lines.append("%s: %s" % k)
	for slot in c.trappings:
		lines.append(gear_text(c.trappings[slot]))
	if people_text(c.kit_id) != "":
		lines.append(people_text(c.kit_id))  # step 43f
	if is_tamed(c):  # step 43d
		lines.append(wild_text(c))
		lines.append(Taming.manner_text(c.kit_id))  # step 43e
	lines.append(Loc.t("Eats %d food a night. If it falls, it is dead.") % eats(c))
	return "\n".join(lines)


# ------------------------------------------------------------------ saves

static func to_list(animals: Array) -> Array:
	return animals.map(func(c): return c.to_dict())


## The animals of a save, or of another PC: whatever is none is left out.
static func from_list(list) -> Array:
	var out: Array = []
	if list is Array:
		for d in list:
			var c := from_dict(d)
			if c != null:
				out.append(c)
	return out


static func from_dict(d) -> Combatant:
	if not d is Dictionary or not KINDS.has(str(d.get("kit_id", ""))):
		return null
	var c := Combatant.from_dict(d)
	if c != null:
		c.pet = null
		c.trappings = clean_gear(d.get("trappings"), c)
		c.hp = clampi(c.hp, 1, c.max_hp)
		var looks: Array = GameData.KITS[c.kit_id]["art"]
		if not looks.has(c.look_id):
			c.look_id = str(looks[0])  # (the first dogs looked like wolves until theirs were painted)
	return c
