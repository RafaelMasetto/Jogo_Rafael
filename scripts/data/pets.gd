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
	return c


## The kinds a kennel of this region sells.
static func sold_in(region_key: String) -> Array:
	return KINDS.keys().filter(func(k): return not KINDS[k].has("regions") or KINDS[k]["regions"].has(region_key))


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
	return ""


## What it gives its handler while on the leash.
static func leash_text(kit_id: String) -> String:
	match kit_id:
		"war_dog":
			return Loc.t("On the leash: the night watch is %d%% likelier to see a band coming (for up to %d such dogs).") % [WATCH, WATCH_DOGS]
		"bull_mastiff":
			return Loc.t("On the leash: free attacks at its handler are %d%% less sure.") % GUARD
	return ""


## Its numbers in a line: "Health 28/30 · Attack 54 · Bite 8-12 · Defense 14 · Armor 15 · Initiative 121 · Resolve 52".
static func numbers(c: Combatant) -> String:
	var bite := c.weapon_damage()
	return Loc.t("Health %d/%d · Attack %d · Bite %d-%d · Defense %d · Armor %d · Initiative %d · Resolve %d") % [c.hp, c.max_hp, c.melee_skill, bite.x, bite.y,
		c.melee_defense, c.total_armor(), c.current_initiative(), c.current_resolve()]


## Its actions besides the plain bite, and its passives: [[name, what it does], ...].
static func knacks(c: Combatant) -> Array:
	var out: Array = []
	for id in GameData.item_actions(c.gear("right_hand")):
		if id != "bite":
			out.append([GameData.action_name(id), action_text(id)])
	for id in c.skills:
		out.append([GameData.skill_name(id), GameData.skill_desc(id)])
	return out


## What each of the animals' own actions does (Battle.action_desc and the Company screen).
static func action_text(id: String) -> String:
	match id:
		"unleash":
			return Loc.t("Looses the animal at their heel: it runs to a free tile within %d and acts from the next round on, under your orders.") % GameData.UNLEASH_TILES
		"call_to_heel":
			return Loc.t("Calls their animal, next to them, back to the leash: off the field and out of harm, to be loosed again later.")
		"worry_the_heels":
			return Loc.t("A bite at the heels, for %d%% of the damage: a hit makes the target's next step cost %d AP more.") % [roundi(float(GameData.ACTIONS[id]["damage"]) * 100.0), GameData.WORRY_AP]
		"fetch":
			return Loc.t("Runs to a fallen enemy within %d tiles and back, and brings their weapon to its handler's bag, if there is room: to be drawn in the fight, or kept.") % GameData.FETCH_TILES
		"take_the_arm":
			return Loc.t("Takes the weapon arm in its jaws, for %d%% of the damage: whoever it holds cannot move, and strikes %d%% less surely, until it lets go.") % [
				roundi(float(GameData.ACTIONS[id]["damage"]) * 100.0), GameData.ARM_LESS]
		"to_his_knees":
			return Loc.t("Only on somebody it holds: drags them down, off balance, and the next blow that hits them lands on the head.")
	return ""


## The whole of it, for a tooltip.
static func tip(c: Combatant) -> String:
	var lines: Array = ["%s, %s" % [c.display_name, kind_name(c.kit_id)], desc(c.kit_id), numbers(c), leash_text(c.kit_id)]
	for k in knacks(c):
		lines.append("%s: %s" % k)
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
		c.hp = clampi(c.hp, 1, c.max_hp)
		var looks: Array = GameData.KITS[c.kit_id]["art"]
		if not looks.has(c.look_id):
			c.look_id = str(looks[0])  # (the first dogs looked like wolves until theirs were painted)
	return c
