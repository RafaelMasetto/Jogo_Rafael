class_name Combatant
extends RefCounted
## Sheet of one combatant (a company mercenary or an enemy):
## stats, gear, experience and wage.
##
## It is kept apart from the battle scene on purpose: the same sheet is used on the
## world map, in recruiting, on the company screen and in battle.

var display_name := ""
## Who they were before (GameData.BACKGROUNDS): their title, and where their stats came from. Enemies and allies
## of a kit of people have one too (a raider kit is a raider); beasts and monsters have none.
var background_id := ""
## The ready-made fighter they were made from (GameData.KITS): enemies, allies and beasts. "" for the company
## (step 12a: there are no classes).
var kit_id := ""
## Race (id from GameData.RACES): no stats (step 12a); price, looks, names and race traits.
var race_id := "human"
## Traits (GameData.TRAITS, step 12b): born with them; the race's and COMMON_TRAITS common ones. Their "stats" are
## already in the sheet; their "mods" count through skill_mod().
var traits: Array = []
## Prowess (GameData.PROWESS_RISE, step 12c): stat -> stars (1 to 3), a natural gift that makes the stat rise more on
## a level up. Recruits roll it at birth; since step 13a kits' fighters too, and grow by it to their kit's level.
var prowess := {}
var max_hp := 1
var hp := 1
var melee_skill := 0
var ranged_skill := 0
var melee_defense := 0
var ranged_defense := 0
## "Bare" Initiative (see current_initiative(); since step 19b the gear takes nothing off it).
var initiative := 0
## Resolve: resistance to fear in battle morale checks.
var resolve := 0
## Endurance (step 19a): the fatigue they can take in a battle before their gear lowers it (fatigue itself comes in
## step 19c). See roll_endurance().
var endurance := 0
var max_ap := GameData.MAX_AP
var hair_color := Color("5a3a22")
## Beasts: which ready-made look they have (e.g. "wolf_black"); "" for everyone else.
var look_id := ""
## "male" or "female". Sets the body drawn (see PixelArt.unit_texture), the names and, in languages
## like Portuguese, the woman's form of titles ("Lanceira") and epithets. Saves from before
## version 9 load as men, as they were drawn.
var sex := "male"
## Which of the race's looks (hair, beard, feathers) they have: an index into the art's list of
## looks, wrapped to its size (see PixelArt). -1 = not chosen yet (from_dict picks a lasting one).
var hair_look := -1

## Gear: slot (GameData.GEAR_SLOTS) -> item id (GameData.WEAPONS / GameData.ARMORS). An empty slot has no key.
## Read and write it through gear() and set_gear(); equip() and unequip() also keep the rules (two hands, body).
## The right hand always holds a weapon (beasts: their natural one). A shield in the left hand needs a
## one-handed weapon (see can_equip()).
var equipment := {}
## Step 20a-1: the armor points each worn piece has lost (slot -> points), kept between battles until mended. A slot not
## in it is whole; a new piece put in a slot (set_gear) comes whole unless its wear is set after (set_wear).
var armor_wear := {}
## Step 23h-1, the bag: up to GameData.BAG_SIZE items of any kind carried besides what they wear, each with its own wear:
## [{"id": item id, "lost": points}]. Only bodies with a usable-item slot have one (people and centaurs; has_bag()).
var bag: Array = []
## Step 43a: the animal they lead (Pets), in place of a usable item; null: none. "at_heel": in the battle being fought it is on the leash (not saved).
var pet: Combatant = null
var at_heel := false
## Step 43d: with a Second leash, one more, in place of an accessory; and whether that one is on the leash. "raised": an animal's: brought up by the
## company from a den's young (Taming), never half wild.
var second_pet: Combatant = null
var second_at_heel := false
var raised := false
## Step 43b, an animal's: its collar and its coat (Pets.GEAR): slot -> id.
var trappings := {}

var level := 1
var xp := 0
## Levels gained that the player has not distributed yet (see apply_level_up()).
var level_ups := 0
## Learned skills (ids from GameData.SKILLS) and points still to spend (GameData.gives_skill_point).
var skills: Array = []
var skill_points := 0
## Their own skill pool (step 12d): the skills their tree holds, drawn at birth (roll_skill_pool): their background's
## and race's, and whole basic branches (step 18a). Only these can be learned. Empty for kits (enemies, allies), who
## learn from every open branch.
var skill_pool: Array = []
## Step 18a: what each stat rose by on the last veteran's level up (not saved; for the sheet's note).
var last_veteran_rise := {}
## Increase rolled for each stat on the next level up.
## It is saved: reloading the game does not change the roll.
var level_rolls := {}
## Growing by doing (step 22c). practice: stat -> points gathered in battle since it last rose by itself (Prowess
## counted in); practice_deeds: stat -> how many times they did what practises it, for the tooltip; level_lessons: the
## stats that rise by themselves on the level up being spent (GameData.LEVEL_UP_LESSONS of them).
var practice := {}
var practice_deeds := {}
var level_lessons: Array = []

## Hiring price and daily wage (only for those who can be recruited).
var hire_price := 0
var wage := 0
## Step 40a: whose fighter they are (Players, an index into Game.players; 0: the captain's, or the only player's). Only the
## company's; saved from version 66.
var player := 0
## How they feel about the company (step 15a, see Mood): 0 to 100, apart from battle morale. Only the company's.
var mood := Mood.START
## Step 30b: the days in a row they went to bed without eating (0: fed). Only the company's; saved from version 52.
var hungry_days := 0
## Step 36d: the last night they kept watch (NightWatch.night_of), and until when they are short of sleep for it (Game.time_days).
var last_watch := 0
var tired_until := 0.0
## Step 42c: the last day a church's blessing holds for them, or until their next battle (0: none).
var blessed := 0
## The day they joined the company (step 15c: "Harvest home" waits until they have been with it a while). Saves before
## version 27: 1, with the company from the start.
var joined_day := 1
## Step 22a, the traits' own memory: the faction that last wounded them (Grudge-keeper), the region they joined in and
## the days in a row spent out of it (Homesick; -1: none known, nothing counts). Saves before version 31: none.
var grudge := ""
var home_region := -1
var days_from_home := 0
## Step 22a: where the battle being fought is (GameData.TRAIT_PLACES), the enemy's faction and the region, set by the
## Battle while it lasts (empty outside one): the traits' "place" bonuses, grudges and home count only then.
static var battle_place: Array = []
static var battle_faction := ""
static var battle_region := -1
## Accumulates the "broken" healing between one health point and the next while traveling.
var heal_buffer := 0.0
## Injuries not healed yet: [{"id", "stat", "amount", "days_left"}].
## The "amount" is already taken off the stat; when it heals, it is given back.
var injuries: Array = []
## Step 20d: lasting injuries, for good (GameData.LASTING_INJURIES ids); their "stats" are already in the saved stats.
var scars: Array = []


## A new recruit (step 12a): a background and a race, no kit. Each stat is rolled in the background's range,
## plus its flat bonus; the race changes no stat. Gear and price come from the background (rare races cost more,
## better rolls charge more).
static func create_recruit(new_background_id: String, rng: RandomNumberGenerator, new_race_id := "human") -> Combatant:
	var b := GameData.background(new_background_id)
	var m := Combatant.new()
	m.background_id = new_background_id
	m.race_id = new_race_id if GameData.RACES.has(new_race_id) else "human"
	var r := GameData.race(m.race_id)
	_roll_traits_for(m, rng, new_background_id)
	_dress(m, b, rng, new_background_id)
	var ranges: Dictionary = b["stats"]
	var bonus: Dictionary = b.get("bonus", {})
	# How well they rolled: for each stat, -1 at the bottom of its range, +1 at the top; averaged.
	var luck := 0.0
	for stat in ranges:
		var span: Array = ranges[stat]
		var value := rng.randi_range(int(span[0]), int(span[1]))
		m.set(stat, value + int(bonus.get(stat, 0)))
		var half := (float(span[1]) - float(span[0])) / 2.0
		if half > 0.0:
			luck += (value - (float(span[0]) + half)) / half
	luck /= maxf(1.0, ranges.size())
	m._apply_trait_stats()
	m.hair_color = Color(_pick(r.get("hair", GameData.HAIR_COLORS), rng))
	_give_name(m, r, false, "", rng)
	var gifts := RandomNumberGenerator.new()  # own dice, like the traits'
	gifts.seed = hash([rng.state, new_background_id, "prowess"])
	m.prowess = GameData.roll_prowess(new_background_id, gifts)
	m.roll_skill_pool(gifts)  # the same own dice: the shared ones move on as before
	var stamina := RandomNumberGenerator.new()  # Endurance on dice of its own too (step 19a)
	stamina.seed = hash([rng.state, new_background_id, "endurance"])
	m.roll_endurance(stamina)
	var old_wounds := RandomNumberGenerator.new()  # step 20d: a scarred veteran now and then, on dice of its own
	old_wounds.seed = hash([rng.state, new_background_id, "scars"])
	if old_wounds.randf() < GameData.SCARRED_RECRUIT_CHANCE:
		m.add_scar(m.random_scar(old_wounds))
	m.hire_price = maxi(20, roundi(base_price(new_background_id, m.race_id) * (1.0 + PRICE_FOR_LUCK * luck)
		* pow(GameData.SCARRED_PRICE, m.scars.size())))
	if b.has("pet"):  # step 43d: a houndsman comes with a dog, in place of whatever the slot held
		var kennel := RandomNumberGenerator.new()
		kennel.seed = hash([rng.state, new_background_id, "pet"])
		m.set_gear("usable", "")
		m.pet = Pets.make(str(b["pet"]), kennel)
	# Greedy and Frugal change what they ask each day, not to join.
	m.wage = maxi(3, int(round(m.hire_price / 10.0 * (1.0 + m.trait_mod("wage") / 100.0))))
	return m


## A recruit who rolled the top of every range asks this much more than the list price (the bottom, this much less).
const PRICE_FOR_LUCK := 0.4


## A fighter from a kit (enemies, allies, beasts). Kits of people name their background ("background"), so a raider
## is a raider. Step 13a: each stat is rolled in the kit's range (GameData.kit_ranges) plus the background's flat
## bonus, like a recruit's; then the fighter rolls Prowess and grows to the kit's "level", spending each level up on
## its focus stats (grow_to). The shared dice roll only the seven stats, as many as the old ±10% did, so a seeded
## world or battle moves on as before; the level, Prowess and growth use their own dice.
static func create(new_kit_id: String, rng: RandomNumberGenerator, is_enemy: bool, new_race_id := "human", tier := 0) -> Combatant:
	var c: Dictionary = GameData.KITS[new_kit_id]
	var m := Combatant.new()
	m.kit_id = new_kit_id
	m.background_id = str(c.get("background", ""))
	# Orcs, goblins, the undead and beasts are always born as their kit's race.
	if c.has("race"):
		new_race_id = str(c["race"])
	m.race_id = new_race_id if GameData.RACES.has(new_race_id) else "human"
	var r := GameData.race(m.race_id)
	_roll_traits_for(m, rng, new_kit_id)
	_dress(m, c, rng, new_kit_id)
	for t in c.get("skills", []):
		if GameData.SKILLS.has(t):
			m.skills.append(t)
	for t in r.get("skills", []):  # step 23e-3: a race's own skills from birth (the orcs' Blood fury)
		if GameData.SKILLS.has(t) and not m.skills.has(t):
			m.skills.append(t)
	if m.race_id == "orc" and tier >= GameData.ORC_STUBBORN_TIER:
		m.skills.append("too_stubborn_to_fall")
	var ranges := GameData.kit_ranges(new_kit_id)
	var bonus: Dictionary = GameData.background(m.background_id).get("bonus", {})
	for entry in GameData.LEVEL_UP_STATS:
		if entry[0] == "endurance":
			continue  # on its own dice, below (step 19a)
		var span: Array = ranges.get(entry[0], [0, 0])
		# One draw each (randf, never randi_range, which may take more), as the old ±10% did.
		var value := mini(int(span[1]), int(span[0]) + int(rng.randf() * (int(span[1]) - int(span[0]) + 1)))
		m.set(entry[0], value + int(bonus.get(entry[0], 0)))
	m._apply_trait_stats()
	var stamina := RandomNumberGenerator.new()
	stamina.seed = hash([rng.state, new_kit_id, "endurance"])
	m.roll_endurance(stamina)
	var growth := RandomNumberGenerator.new()
	growth.seed = hash([rng.state, new_kit_id, "level"])
	m.prowess = GameData.roll_prowess(m.background_id, growth)
	var levels: Array = c.get("level", [1, 1])
	var born := growth.randi_range(int(levels[0]), int(levels[1]))
	if not m.is_beast() and not m.is_object():  # step 18h: a stronger warband's people are more seasoned
		born += int(GameData.TIER_LEVELS[clampi(tier, 0, GameData.TIER_LEVELS.size() - 1)])
	elif m.is_beast():  # step 23e: a late pack's beasts are older and bigger
		born += int(GameData.BEAST_TIER_LEVELS[clampi(tier, 0, GameData.BEAST_TIER_LEVELS.size() - 1)])
		if tier >= GameData.BEAST_ELDER_TIER and not m.skills.has("elder"):  # step 23e-2: harder bites, for the gaps
			m.skills.append("elder")
	m.grow_to(born, GameData.kit_focus(new_kit_id, m.gear("right_hand")), growth)
	if not m.is_beast() and not m.is_object():
		m.arm_second_hand(c, growth)  # step 18h
		m.learn_as_kit(growth)
	for t in c.get("traits", []):  # step 41j: a kit's own, besides its race's (the drowned are undead)
		if not m.traits.has(t):
			m.traits.append(t)
	m.hp = m.max_hp
	m.hair_color = Color(_pick(r.get("hair", GameData.HAIR_COLORS), rng))
	_give_name(m, r, is_enemy, str(c["title"]), rng)
	return m


## Sex, hair look and gear from a kit or a background (same keys: "right_hand", "weapons", "chest", "head",
## "left_hand", "accessory", "shield_chance"). Sex and hair look use their own dice, seeded from the shared ones
## without moving them on: a seeded world or battle makes the same people as before.
static func _dress(m: Combatant, src: Dictionary, rng: RandomNumberGenerator, seed_key: String) -> void:
	var r := GameData.race(m.race_id)
	m.set_gear("right_hand", str(src["right_hand"]))
	if src.has("weapons"):
		m.set_gear("right_hand", _pick(src["weapons"], rng))
	# Beasts: which of the kit's looks this one has (see PixelArt.BEAST_ART).
	if src.has("art"):
		m.look_id = _pick(src["art"], rng)
	var looks := RandomNumberGenerator.new()
	looks.seed = hash([rng.state, seed_key])
	if looks.randf() < float(r.get("female_share", 0.0)):
		m.sex = "female"
	m.hair_look = looks.randi() % 64
	for slot in ["chest", "head", "left_hand", "hands", "accessory"]:  # (step 33e: the hands)
		m.set_gear(slot, str(src.get(slot, "")))
	m.put_on_basic_pair()
	if src.has("shield_chance") and rng.randf() < float(src["shield_chance"]):
		m.set_gear("left_hand", str(src.get("own_shield", "wooden_shield")))  # step 23f: a faction's own ("own_shield")
	if m.is_two_handed():
		m.set_gear("left_hand", "")
	# The winged swap heavy armor for leather, so they can fly.
	if m.has_trait("flight") and int(GameData.item(m.gear("chest")).get("fatigue", 0)) > GameData.FLIGHT_MAX_ARMOR_FATIGUE:
		m.set_gear("chest", "leather_armor")
	m.supply_ammo()  # step 23h-2: every bow and crossbow comes with its quiver
	for id in src.get("bag", []):  # step 23h-3: spares (a kit's or a background's "bag")
		m.bag_put(str(id))


## Names are written in the language being played when they are made, and stay so. "nameless_title": what
## skeletons and beasts are called (they have no names: "Skeleton", "Grey wolf").
static func _give_name(m: Combatant, r: Dictionary, is_enemy: bool, nameless_title: String, rng: RandomNumberGenerator) -> void:
	if not bool(r.get("named", true)):
		m.display_name = Loc.t(str(GameData.BEAST_LOOK_NAMES.get(m.look_id, nameless_title)))
	elif is_enemy and m.race_id == "human":
		m.display_name = _pick(GameData.FEMALE_ENEMY_NAMES if m.is_female() else GameData.ENEMY_NAMES, rng)
	elif m.is_female():
		m.display_name = "%s %s" % [_pick(r.get("female_first_names", GameData.FEMALE_FIRST_NAMES), rng),
			Loc.tg(_pick(r.get("female_epithets", GameData.FEMALE_EPITHETS), rng), true)]
	else:
		m.display_name = "%s %s" % [_pick(r.get("first_names", GameData.FIRST_NAMES), rng),
			Loc.t(_pick(r.get("epithets", GameData.EPITHETS), rng))]


## List price of a recruit of this background and race (before the adjustment for the rolled stats).
static func base_price(for_background: String, for_race: String) -> int:
	var price := int(GameData.background(for_background).get("price", 0))
	return int(round(price * float(GameData.race(for_race).get("price_mult", 1.0))))



static func _pick(list: Array, rng: RandomNumberGenerator) -> String:
	return list[rng.randi() % list.size()]


func weapon() -> Dictionary:
	return GameData.WEAPONS[gear(hand if hand != "" else "right_hand")]


# --- ammunition (step 23h-2)

## The ammunition the weapon in the hand at work needs ("arrow", "bolt"), "" for one that needs none.
func ammo_needed() -> String:
	return GameData.ammo_needed(gear(hand if hand != "" else "right_hand"))


## The shots a battle their usable item gives for the weapon in the hand at work: 0 with no quiver, or the wrong one.
func ammo_shots() -> int:
	var need := ammo_needed()
	return GameData.item_shots(gear("usable")) if need != "" and GameData.item_ammo(gear("usable")) == need else 0


## Why the weapon in the hand at work cannot shoot at all, whatever is left: no quiver, or one of the wrong kind ("" =
## it can, or needs none).
func ammo_block_reason() -> String:
	var need := ammo_needed()
	if need == "" or ammo_shots() > 0:
		return ""
	var held := GameData.item_ammo(gear("usable"))
	if held != "":
		return Loc.t("Their %s are no use to a %s: it needs %s in the usable-item slot.") % [GameData.ammo_word(held), GameData.item_name(gear(hand if hand != "" else "right_hand")).to_lower(), GameData.ammo_word(need)]
	return Loc.t("No %s: a %s shoots nothing without them in the usable-item slot.") % [GameData.ammo_word(need), GameData.item_name(gear(hand if hand != "" else "right_hand")).to_lower()]


## Gives whoever holds a bow or a crossbow and has an empty usable-item slot the plain quiver for it (kits, recruits and
## the saves from before step 23h-2).
func supply_ammo() -> void:
	var need := GameData.ammo_needed(gear("right_hand"))
	if need != "" and has_slot("usable") and gear("usable") == "" and pet == null:
		set_gear("usable", str(GameData.BASIC_AMMO[need]))


# --- a weapon in each hand (step 18d)

## The hand at work while the rules work something out ("" outside: the right hand's weapon counts). The battle sets it
## through hold() and puts it back before anything is drawn or waited for; everything that reads weapon() then reads that
## hand's: its numbers, its type's skills, its reach. "forced_hand": the blow under way comes from that hand whatever the
## action says (the other hand's follow-up, an answer). Neither is saved.
var hand := ""
var forced_hand := ""
## Step 18g: how much less AP their weapon's next attack costs this turn (Clear the stand); only in battle, never saved.
var ap_less := 0


## Turns to the hand an action comes from, and returns what "hand" was, to be put back.
func hold(action: String) -> String:
	var was := hand
	hand = forced_hand if forced_hand != "" else hand_of(action)
	return was


## Do they hold a weapon in the left hand too?
## (Step 23h-3: a thrown weapon in the left hand is not a second weapon: see holds_thrown.)
func has_two_weapons() -> bool:
	return GameData.WEAPONS.has(gear("left_hand")) and not holds_thrown()


## Step 23h-3: do they hold a weapon to throw in the left hand?
func holds_thrown() -> bool:
	return GameData.is_thrown(gear("left_hand"))


## The hand an action comes from: the left only for what its weapon brings and the right's does not (a second weapon's,
## or since step 23h-3 a thrown one's).
func hand_of(action: String) -> String:
	if str(GameData.ACTIONS.get(action, {}).get("hand", "")) == "left_hand" and holds_thrown():
		return "left_hand"  # step 38f: a kit's own way with what it throws
	if action == "" or not GameData.WEAPONS.has(gear("left_hand")) or _hand_brings("right_hand", action) or not _hand_brings("left_hand", action):
		return "right_hand"
	return "left_hand"


func _hand_brings(which: String, action: String) -> bool:
	var id := gear(which)
	return GameData.item_actions(id).has(action) \
		or GameData.THIRD_ACTIONS.get(str(GameData.WEAPONS.get(id, {}).get("family", "")), "") == action


func _of_right(what: Callable):
	hand = "right_hand"
	var value = what.call()
	hand = ""
	return value


## Can they carry a weapon in the left hand? Any skill of the Two weapons branch teaches it.
func can_hold_second() -> bool:
	return skills.any(func(id): return GameData.skill_branch(id) == "two_weapons")


## What they are called by trade, a woman's form where there is one ("Fisherwoman", "Pescadora"): the kit's
## title for enemies and allies ("Raider Chief"), the background for the company ("Hunter").
func title() -> String:
	var c: Dictionary = GameData.KITS.get(kit_id, {})
	if c.is_empty():
		return GameData.background_name(background_id, is_female())
	if is_female():
		return Loc.tg(str(c.get("title_female", c["title"])), true)
	return Loc.t(c["title"])


## What the background says of them ("Worked the fields from dawn to dusk...") and what sets its people apart (its
## "perk", step 22b), or "" (beasts, monsters). A kit's own "desc" goes first: a bandit raider never rowed north.
func background_desc() -> String:
	var own := str(GameData.KITS.get(kit_id, {}).get("desc", ""))
	if own != "":
		return Loc.t(own)
	var b := GameData.background(background_id)
	var text := Loc.t(str(b["desc"])) if b.has("desc") else ""
	if b.has("perk"):
		text += " " + Loc.t(str(b["perk"]))
	var watch := Ambush.background_line(background_id)  # step 36c
	return text + " " + watch if watch != "" else text


## The background's name alone (the kit's for those without one), for the sheet.
func background_name() -> String:
	if background_id == "":
		return title()
	return GameData.background_name(background_id, is_female())


## Race and title: "Dwarf Hunter", "Elf Retired mercenary" (humans: just the title).
func full_title() -> String:
	var adjective: String = GameData.race(race_id).get("adjective", "")
	if adjective == "":
		return title()
	return Loc.t("{race} {class}").format({"race": Loc.tg(adjective, is_female()), "class": title()})


func race_name() -> String:
	return Loc.t(GameData.race(race_id)["name"])


func is_female() -> bool:
	return sex == "female"


## Has the race's trait (e.g. "flight", "gallop")?
func has_trait(id: String) -> bool:
	return traits.has(id)


## Their traits' names, "Tough, Craven, Versatile" (race traits last, as rolled).
func trait_names() -> String:
	return ", ".join(traits.map(func(id): return GameData.trait_name(id, is_female())))


## One line per trait, "Tough: +5 Health.", for a tooltip.
func traits_tooltip() -> String:
	return "\n".join(traits.map(func(id): return "%s: %s" % [GameData.trait_name(id, is_female()), GameData.trait_desc(id)]))


## What their traits add to one bonus ("mods" in GameData.TRAITS).
func trait_mod(key: String) -> int:
	var total := 0
	for id in traits:
		var t: Dictionary = GameData.TRAITS.get(id, {})
		total += int(t.get("mods", {}).get(key, 0))
		var place: Dictionary = t.get("place", {})
		for tag in battle_place:  # step 22a: bonuses that count only in a battle fought there
			total += int(place.get(tag, {}).get(key, 0))
	# Step 22b: what their background brings, always or only in a battle fought there.
	var b := GameData.background(background_id)
	total += int(b.get("mods", {}).get(key, 0))
	for tag in battle_place:
		total += int(b.get("place", {}).get(tag, {}).get(key, 0))
	if not battle_place.is_empty():
		if has_trait("grudge_keeper") and grudge != "" and battle_faction != "":
			if grudge == battle_faction:
				total += GameData.GRUDGE_HIT if key == "hit" else 0
			elif key == "resolve":
				total += GameData.GRUDGE_RESOLVE
		if key == "resolve" and has_trait("homesick") and home_region >= 0 and home_region == battle_region:
			total += GameData.HOME_RESOLVE
	return total


## Gives traits on top of those they have (none twice), adding their "stats" to the sheet once.
func give_traits(ids: Array) -> void:
	for id in ids:
		if not GameData.TRAITS.has(str(id)) or traits.has(str(id)):
			continue
		traits.append(str(id))
		var stats: Dictionary = GameData.TRAITS[str(id)].get("stats", {})
		for stat in stats:
			_change_stat(stat, int(stats[stat]))
			if stat == "max_hp":
				hp = max_hp


## Gains a trait (an event's doing, step 15c): the traits it clashes with go, their "stats" undone (a new Nervous
## drives out Steady), but a race trait never goes, so a trait that clashes with one is not gained. Returns the
## traits taken away.
func gain_trait(id: String) -> Array:
	if not GameData.TRAITS.has(id) or traits.has(id):
		return []
	var clashing: Array = traits.filter(func(t): return GameData.traits_clash(t, id))
	if clashing.any(func(t): return bool(GameData.TRAITS[t].get("race", false))):
		return []
	var was_full := hp >= max_hp
	for t in clashing:
		traits.erase(t)
		var stats: Dictionary = GameData.TRAITS[t].get("stats", {})
		for stat in stats:
			_change_stat(stat, -int(stats[stat]))
	give_traits([id])
	if was_full:
		hp = max_hp
	return clashing


## Loses a trait (an event's doing, step 15e: the Banshee's shame cures a Craven one), its "stats" undone; a race
## trait never goes. Returns true if it went.
func lose_trait(id: String) -> bool:
	if not traits.has(id) or bool(GameData.TRAITS.get(id, {}).get("race", false)):
		return false
	var was_full := hp >= max_hp
	traits.erase(id)
	var stats: Dictionary = GameData.TRAITS[id].get("stats", {})
	for stat in stats:
		_change_stat(stat, -int(stats[stat]))
	if was_full:
		hp = max_hp
	return true


## Takes away any trait that clashes with one they had first (GameData.traits_clash: people rolled before the
## clashes were widened, like a Keen-eyed and Shortsighted elf), and the "stats" it had added. The race's traits
## come first, so they stay. Returns the traits taken away.
func drop_clashing_traits() -> Array:
	var kept: Array = []
	var dropped: Array = []
	for id in traits:
		if kept.any(func(had): return GameData.traits_clash(had, id)):
			dropped.append(id)
		else:
			kept.append(id)
	if dropped.is_empty():
		return dropped
	traits = kept
	var was_full := hp >= max_hp
	for id in dropped:
		var stats: Dictionary = GameData.TRAITS.get(id, {}).get("stats", {})
		for stat in stats:
			_change_stat(stat, -int(stats[stat]))
	hp = max_hp if was_full else clampi(hp, 0, max_hp)
	return dropped


## Rolls the traits a new person is born with (GameData.roll_traits), on its own dice seeded from the shared ones
## without moving them on, so a seeded world or battle makes the same people as before. Common traits only for
## people: not for the undead, beasts or objects.
static func _roll_traits_for(m: Combatant, rng: RandomNumberGenerator, seed_key: String) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([rng.state, seed_key, "traits"])
	var r := GameData.race(m.race_id)
	var common: bool = bool(r.get("named", true)) and not r.get("fixed_traits", []).has("undead")
	m.traits = GameData.roll_traits(m.race_id, dice, common)


## Adds the "stats" of every trait they have to the sheet: once, when a new person's stats are rolled.
func _apply_trait_stats() -> void:
	for id in traits:
		var stats: Dictionary = GameData.TRAITS.get(id, {}).get("stats", {})
		for stat in stats:
			_change_stat(stat, int(stats[stat]))
	hp = max_hp


## The winged fly if their body armor is light (gambeson, leather or none).
func can_fly() -> bool:
	if has_skill("on_the_wing") or has_skill("bronze_wings") or has_skill("arrows_bring_it_down") or has_skill("on_a_neck"):
		return true  # step 43f: an eagle; 41i: a bronze bird
	if at_their_heel().any(func(p): return p.kit_id != "hunting_eagle"):
		return false  # step 43a: not with a dog on the leash (step 43f: an eagle flies along)
	return has_trait("flight") and int(GameData.item(gear("chest")).get("fatigue", 0)) <= GameData.FLIGHT_MAX_ARMOR_FATIGUE


func is_alive() -> bool:
	return hp > 0


## The undead feel no fear: no morale checks at all.
func is_fearless() -> bool:
	return has_trait("undead") or has_skill("on_a_neck")  # (step 46a: a head does not run without the rest)


## Beasts: they fight with fangs and wear nothing.
func is_beast() -> bool:
	return race_id == "beast"


## Of the free peoples (the playable races), bandits included: neither orcs and goblins nor the undead, beasts and things.
func is_of_the_peoples() -> bool:
	return bool(GameData.race(race_id).get("playable", true))


## Objects (a cargo wagon): they cannot move or fight, take no turn and feel nothing.
func is_object() -> bool:
	return bool(GameData.KITS.get(kit_id, {}).get("object", false))


# ------------------------------------------------------------------ gear

## Total armor points, whole (every slot's piece + a beast's hide + the dwarves' thick skin + skills): step 20a-1's second
## layer of health (armor_left: what is left of it now).
func total_armor() -> int:
	var natural := int(GameData.KITS.get(kit_id, {}).get("natural_armor", 0)) + Pets.hide_rise(self)  # beasts' hide and chitin (step 43c: thicker each level)
	var worn := 0
	for id in equipment.values():
		worn += int(GameData.item(id).get("armor", 0))
	if knows("iron_hide"):  # step 20a-3: the pieces' points 15% more (step 35a: less as the Load leaves heavy)
		worn = roundi(worn * iron_hide_share())
	return worn + natural + skill_mod("armor") + (0 if trappings.is_empty() else Pets.gear_sum(self, "armor"))


## Step 19b: the fatigue of everything worn and held, summed over every slot (weapons and shields too; accessories
## and natural weapons have none).
func gear_fatigue() -> int:
	var total := 0
	for id in equipment.values():
		total += int(GameData.item(id).get("fatigue", 0))
	return total


## What the gear actually takes off the fatigue pool: Broad back (heavy armor, so only in chainmail or plate) halves
## the body armor's share.
func fatigue_penalty() -> int:
	var total := gear_fatigue()
	# Broad back halves the body armor's share, Second skin (step 20a-3) takes a third off: the better one, each for its
	# strength at the Load (step 35a).
	var chest := int(GameData.item(gear("chest")).get("fatigue", 0))
	var helm := int(GameData.item(gear("head")).get("fatigue", 0))  # step 35b: Second skin takes the helmet's third too
	total -= int(maxf(chest / 2.0 * skill_strength("broad_back"), (chest + helm) / 3.0 * skill_strength("second_skin")))
	if has_skill("sack_hauler"):
		total -= GameData.SACK_FATIGUE  # step 18g
	return maxi(0, total)


## Step 19b: the fatigue they can build up in a battle: Endurance minus the gear's fatigue (fatigue_penalty), never
## below GameData.MIN_FATIGUE_POOL. (Fatigue itself, what fills it, comes in step 19c.)
func max_fatigue() -> int:
	return maxi(GameData.MIN_FATIGUE_POOL, endurance - fatigue_penalty())


## What everything worn adds to a stat (items' "bonus": a ring's Initiative, an amulet's Resolve).
func gear_bonus(stat: String) -> int:
	var total := 0
	for id in equipment.values():
		total += GameData.item_bonus(id, stat)
	return total


## Initiative used in battle: the base plus skills and accessories. (Since step 19b the gear no longer takes any off;
## the fatigue built up in a battle will, in 19c.)
func current_initiative() -> int:
	return initiative + skill_mod("initiative") + gear_bonus("initiative") + Pets.QUICK * heel_gift("wolfhound", "at_their_stride") + (0 if trappings.is_empty() else Pets.gear_sum(self, "initiative"))


## Resolve for morale checks: the stat plus skills that depend on the gear (Unyielding) and accessories.
func current_resolve() -> int:
	return resolve + skill_mod("resolve") + gear_bonus("resolve") + blessing() + Pets.CALM * heel_gift("white_hound", "calm_beside_it") + (0 if trappings.is_empty() else Pets.gear_sum(self, "resolve"))


## Step 42c: the Resolve a church's blessing gives them now, more against the undead.
func blessing() -> int:
	return 0 if blessed <= 0 else Comforts.BLESSING_UNDEAD if battle_faction == "undead" else Comforts.BLESSING


## Step 43d: every animal they lead.
func animals() -> Array:
	return [pet, second_pet].filter(func(p): return p != null)


## Step 43b: those at their heel in this battle (none once loosed).
func at_their_heel() -> Array:
	return ([pet] if at_heel and pet != null else []) + ([second_pet] if second_at_heel and second_pet != null else [])


## Step 43b: how many times over the gift of a kind at their heel counts (Pets.leash_text; 0: none there): twice for one that has learned "skill" (step 43c).
func heel_gift(kind: String, skill := "") -> int:
	return leash_worth(at_their_heel(), kind, skill)


## The same for the camp, where whatever they lead lies beside them.
static func leash_worth(led: Array, kind: String, skill := "") -> int:
	return led.reduce(func(n, p): return n + (0 if p.kit_id != kind else 2 if skill != "" and p.has_skill(skill) else 1), 0)


## Step 43c: whether an animal they lead has a skill to choose now.
func pet_pending() -> bool:
	return animals().any(func(p): return p.skill_points > 0 and not p.learnable_skills().is_empty())


## Step 21b: the stat as the Company screen shows it (Defense with the shield and skills, Initiative and Resolve with skills
## and accessories; the rest as stored).
func sheet_value(stat: String) -> int:
	match stat:
		"melee_defense":
			return defense(false)
		"ranged_defense":
			return defense(true)
		"initiative":
			return current_initiative()
		"resolve":
			return current_resolve()
	return int(get(stat))


## Step 21b: what makes up sheet_value(stat), as [[source, amount], ...] summing to it exactly: their own first (what they
## were born with and gained by levels), then what their traits and skills added once, the shield, what worn items add,
## the bonuses of traits, the background and skills, passing injuries and scars. Sources of 0 are left out.
func stat_breakdown(stat: String) -> Array:
	var parts: Array = []
	var stored := int(get(stat))
	var others := 0
	for id in traits:  # added once, when the trait came
		var n := int(GameData.TRAITS.get(id, {}).get("stats", {}).get(stat, 0))
		if n != 0:
			parts.append([GameData.trait_name(id, is_female()), n])
			others += n
	for id in skills:  # added once, when the skill was learned
		var n := int(GameData.SKILLS.get(id, {}).get("stats", {}).get(stat, 0))
		if id == "sturdy" and stat == "max_hp":
			n += 10
		if id == "fearless" and stat == "resolve":
			n += 10
		if n != 0:
			parts.append([GameData.skill_name(id), n])
			others += n
	for inj in injuries:
		if str(inj["stat"]) == stat and int(inj["amount"]) != 0:
			parts.append([injury_name(str(inj["id"])), int(inj["amount"])])
			others += int(inj["amount"])
	for id in scars:
		var n := int(GameData.LASTING_INJURIES.get(id, {}).get("stats", {}).get(stat, 0))
		if n != 0:
			parts.append([scar_name(id), n])
			others += n
	parts.push_front([Loc.t("own"), stored - others])
	var key: String = {"melee_defense": "defense", "ranged_defense": "ranged_defense", "initiative": "initiative", "resolve": "resolve"}.get(stat, "")
	if stat in ["melee_defense", "ranged_defense"] and shield_defense(stat == "ranged_defense") != 0:
		parts.append([GameData.item_name(gear("left_hand")), shield_defense(stat == "ranged_defense")])
	if stat in ["initiative", "resolve"]:
		for slot in equipment:
			var n := GameData.item_bonus(str(equipment[slot]), stat)
			if n != 0:
				parts.append([GameData.item_name(str(equipment[slot])), n])
	if stat == "resolve" and blessing() != 0:
		parts.append([Loc.t("blessing"), blessing()])  # step 42c
	if key != "":
		parts.append_array(mod_sources([key]))
		var counted := 0
		for p in parts:
			counted += int(p[1])
		var rest := sheet_value(stat) - counted  # a bonus of a battle's place or the like: never hidden
		if rest != 0:
			parts.append([Loc.t("other"), rest])
	return parts


## Step 21b: where a bonus comes from (the "mods" of traits, the background and the skills that work with this gear), as
## [[source, amount], ...], for the keys given (summed per source); outside a battle's own place and foe.
func mod_sources(keys: Array) -> Array:
	var parts: Array = []
	for id in traits:
		var n := 0
		for k in keys:
			n += int(GameData.TRAITS.get(id, {}).get("mods", {}).get(k, 0))
		if n != 0:
			parts.append([GameData.trait_name(id, is_female()), n])
	var n_bg := 0
	for k in keys:
		n_bg += int(GameData.background(background_id).get("mods", {}).get(k, 0))
	if n_bg != 0:
		parts.append([background_name(), n_bg])
	for id in skills:
		if not skill_active(id):
			continue
		var n := 0
		for k in keys:
			n += int(GameData.SKILLS.get(id, {}).get("mods", {}).get(k, 0))
		if n != 0:
			parts.append([GameData.skill_name(id), n])
	return parts


## Step 21b: "Defense 30: 20 own, +10 Wooden shield" (the first part plain, the others signed).
func breakdown_text(stat: String) -> String:
	var parts := stat_breakdown(stat)
	var words: Array = []
	for i in parts.size():
		words.append(("%d %s" if i == 0 else "%+d %s") % [int(parts[i][1]), str(parts[i][0])])
	return "%s %d: %s" % [GameData.stat_name(stat), sheet_value(stat), ", ".join(words)]


func has_shield() -> bool:
	return gear("left_hand") != "" and not GameData.WEAPONS.has(gear("left_hand"))


## How much the shield adds to defense (melee or ranged). Shieldbearer: +50%.
func shield_defense(ranged: bool) -> int:
	if not has_shield():
		return 0
	var value := int(GameData.item(gear("left_hand")).get("ranged_defense" if ranged else "defense", 0))
	if has_skill("shieldbearer"):
		value = int(round(value * 1.5))
	return value


## Total defense against an attack: the stat plus the shield and skills.
func defense(ranged: bool) -> int:
	return (ranged_defense if ranged else melee_defense) + shield_defense(ranged) \
		+ skill_mod("ranged_defense" if ranged else "defense") + Pets.SHIELDING * heel_gift("steppe_sheepdog", "closer_than_a_shadow") + (0 if trappings.is_empty() else Pets.gear_sum(self, "defense"))


func is_two_handed() -> bool:
	return GameData.is_two_handed(gear("right_hand"))


## AP of one attack with the current weapon (Flurry and Quick stab: 1 less with their weapons). Skills never take it below GameData.MIN_ATTACK_AP.
func attack_ap() -> int:
	if hand == "" and has_two_weapons():  # step 18d: outside any action, the right hand's blow, its own skills only
		return _of_right(attack_ap)
	var w := weapon()
	var base := int(w["ap"])
	var ap := base + skill_mod("attack_ap") - ap_less
	return maxi(mini(base, GameData.MIN_ATTACK_AP), ap)


## Damage of the current weapon before armor (x = minimum, y = maximum), with skill bonuses.
func weapon_damage() -> Vector2i:
	if hand == "" and has_two_weapons():
		return _of_right(weapon_damage)
	var w := weapon()
	var bonus := skill_mod("damage") + Pets.bite_rise(self)  # step 43c
	var least := int(w["min_dmg"])
	if has_skill("practised_arm"):  # step 18f: never below the middle
		least = ceili((least + int(w["max_dmg"])) / 2.0)
	var dmg := Vector2i(least + bonus, int(w["max_dmg"]) + bonus)
	if worn_out(hand if hand != "" else "right_hand"):  # step 20a-2: a worn-out weapon, until mended
		dmg = Vector2i(roundi(dmg.x * GameData.WORN_WEAPON_DAMAGE), roundi(dmg.y * GameData.WORN_WEAPON_DAMAGE))
	return dmg


## Points of the target's armor each blow ignores: the weapon's "pierce" plus skills.
func armor_pierce() -> int:
	if hand == "" and has_two_weapons():
		return _of_right(armor_pierce)
	return int(weapon().get("pierce", 0)) + skill_mod("pierce")


## Type of the current weapon ("sword", "axe", ... see GameData.WEAPON_FAMILIES).
func weapon_family() -> String:
	return str(weapon().get("family", ""))


## The chest piece's `type` ("light", "medium" or "heavy"; none counts as light): since step 35a only the name of its
## path (the market sorts by it). What the armor skills go by is the Load (armor_load, band_strength).
func armor_type() -> String:
	return str(GameData.item(gear("chest")).get("type", "light"))


# ------------------------------------------------------------------ the Load (step 35a)

## Step 35a, tests only: the Load as if worn (-1: worked out from what is worn). Never saved.
var test_load := -1


## Step 35a: the Load, the weight (`fatigue`) of the armor worn in GameData.LOAD_SLOTS (body, head, legs, feet, hands):
## the pieces' own weight, whatever eases the fatigue (Broad back, Second skin).
func armor_load() -> int:
	if test_load >= 0:
		return test_load
	var total := 0
	for slot in GameData.LOAD_SLOTS:
		total += int(GameData.item(gear(slot)).get("fatigue", 0))
	return total


## Step 35a: how much each band widens for them, on both sides: (Endurance - 100) / ROOM_STEP, within ±ROOM_MAX. It only
## grows as their Endurance grows, so nobody loses an armor tree by becoming stronger.
func load_room() -> int:
	return clampi(roundi((endurance - 100) / float(GameData.ROOM_STEP)), -GameData.ROOM_MAX, GameData.ROOM_MAX)


## Step 35a: the Loads at which a band's skills work at full strength for them: [lowest, highest].
func band_span(band: String) -> Vector2i:
	var r := load_room()
	match band:
		"light":
			return Vector2i(-1000, GameData.LOAD_LIGHT_MAX + r)
		"medium":
			return Vector2i(GameData.LOAD_LIGHT_MAX + 1 - r, GameData.LOAD_HEAVY_MIN - 1 + r)
		"heavy":
			return Vector2i(GameData.LOAD_HEAVY_MIN - r, 100000)
	return Vector2i(-1000, 100000)


## Step 35a: how much of a band's skills works at a Load: all inside the span, fading over LOAD_FADE outside it.
static func fade(load: int, span: Vector2i) -> float:
	if load < span.x:
		return clampf(1.0 - (span.x - load) / float(GameData.LOAD_FADE), 0.0, 1.0)
	if load > span.y:
		return clampf(1.0 - (load - span.y) / float(GameData.LOAD_FADE), 0.0, 1.0)
	return 1.0


## Step 35a: how much of the band's armor skills works for them now (0 to 1).
func band_strength(band: String) -> float:
	return fade(armor_load(), band_span(band))


## Step 35a: the band their Load falls in by the plain edges (light up to 25, medium to 42, heavy from 43), for the
## labels; what works is band_strength's.
func load_band() -> String:
	var load := armor_load()
	if load <= GameData.LOAD_LIGHT_MAX:
		return "light"
	return "medium" if load < GameData.LOAD_HEAVY_MIN else "heavy"


## Maximum range of the current weapon (Eagle eye: bows reach 1 tile farther).
func max_range() -> int:
	var w := weapon()
	var r := int(w["max_range"])
	if knows("eagle_eye"):
		r += 1
	if str(w.get("family", "")) == "thrown" and knows("strong_arm"):
		r += GameData.STRONG_ARM_RANGE  # step 38g
	return r


## Step 34a: how many tiles away they see in battle (GameData.SIGHT_*), before what the battle adds (the night, 34d).
func sight() -> int:
	var s := GameData.SIGHT_BASE
	for p in sight_parts():
		s += int(p[1])
	return maxi(GameData.SIGHT_MIN, s)


## Step 34a: what changes their sight, as [[source, amount], ...] (the helmet, the eyes' traits, the cliff lookout's eye,
## Eagle eye), for the tooltips.
func sight_parts() -> Array:
	var parts: Array = []
	var helm := GameData.helm_sight(gear("head"))
	if helm != 0:
		parts.append([GameData.item_name(gear("head")), helm])
	for t in GameData.SIGHT_KEEN_TRAITS:
		if has_trait(t):
			parts.append([GameData.trait_name(t, is_female()), GameData.SIGHT_KEEN])
	if has_trait("shortsighted"):
		parts.append([GameData.trait_name("shortsighted", is_female()), GameData.SIGHT_SHORT])
	if background_id == "cliff_lookout":
		parts.append([GameData.background_name(background_id, is_female()), GameData.SIGHT_LOOKOUT])
	if knows("eagle_eye"):
		parts.append([GameData.skill_name("eagle_eye"), GameData.SIGHT_EAGLE_EYE])
	if heel_gift("elkhound") > 0:
		parts.append([Pets.kind_name("elkhound"), Pets.KEEN * heel_gift("elkhound", "nose_to_the_wind")])  # step 43b
	return parts


## Minimum range of the current weapon (step 18g, Parting shot: bows and crossbows shoot right beside them too).
func min_range() -> int:
	var w := weapon()
	return 1 if bool(w.get("ranged", false)) and has_skill("parting_shot") else int(w["min_range"])


## The item in a slot (GameData.GEAR_SLOTS), "" if it is empty.
func gear(slot: String) -> String:
	return str(equipment.get(slot, ""))


## Puts an item straight in a slot ("" empties it), without the rules of equip(): for building units and saves.
func set_gear(slot: String, item_id: String) -> void:
	if item_id != gear(slot):
		armor_wear.erase(slot)  # step 20a-1: another piece, whole (set_wear after, for a worn one)
	if item_id == "":
		equipment.erase(slot)
	else:
		equipment[slot] = item_id


# ------------------------------------------------------------------ armor that wears down (step 20a-1)

## The armor points the piece in a slot has when whole (0 for none, or a piece with no armor).
func piece_armor(slot: String) -> int:
	return int(GameData.item(gear(slot)).get("armor", 0))


## The points the piece in a slot has left.
func piece_left(slot: String) -> int:
	return maxi(0, piece_armor(slot) - int(armor_wear.get(slot, 0)))


## Sets how worn the piece in a slot is (points lost), within its points (armor, or a weapon's or shield's durability,
## step 20a-2); 0 makes it whole.
func set_wear(slot: String, lost: int) -> void:
	lost = clampi(lost, 0, GameData.item_points(gear(slot)))
	if lost <= 0:
		armor_wear.erase(slot)
	else:
		armor_wear[slot] = lost


## Step 20a-2: the durability left of the weapon or shield in a slot (its points less what it lost).
func durability_left(slot: String) -> int:
	return maxi(0, GameData.item_points(gear(slot)) - int(armor_wear.get(slot, 0)))


## Step 20a-2: is the weapon or shield in a slot worn out (it had durability, and has none left)?
func worn_out(slot: String) -> bool:
	return GameData.item_points(gear(slot)) > 0 and durability_left(slot) <= 0 and int(GameData.item(gear(slot)).get("armor", 0)) <= 0


## Step 20a-2: wears the weapon or shield in a slot by "points"; returns true if that wore it out.
func wear_gear(slot: String, points: int) -> bool:
	if points <= 0 or GameData.item_points(gear(slot)) <= 0 or worn_out(slot):
		return false
	set_wear(slot, int(armor_wear.get(slot, 0)) + points)
	return worn_out(slot)


## The armor points they have now: every piece's left, and the points of their own (hide, skills), which never wear
## between battles. total_armor() is the same, whole.
func armor_left() -> int:
	return total_armor() - worn_points()


## Where their armor points come from, in words: "Chainmail 20 of 28, Iron helmet 8, hide 16, skills and traits 8".
func armor_breakdown() -> String:
	var parts: Array = []
	for slot in GameData.GEAR_SLOTS:
		if piece_armor(slot) <= 0:
			continue
		var name := GameData.item_name(gear(slot))
		parts.append("%s %d" % [name, piece_armor(slot)] if piece_left(slot) == piece_armor(slot) \
			else Loc.t("%s %d of %d") % [name, piece_left(slot), piece_armor(slot)])
	var natural := int(GameData.KITS.get(kit_id, {}).get("natural_armor", 0)) + Pets.hide_rise(self)
	if natural > 0:
		parts.append(Loc.t("hide %d") % natural)
	if skill_mod("armor") > 0:
		parts.append(Loc.t("skills and traits %d") % skill_mod("armor"))
	return ", ".join(parts) if not parts.is_empty() else Loc.t("nothing")


## The points lost by every piece worn.
func worn_points() -> int:
	var lost := 0
	for slot in equipment:
		lost += piece_armor(slot) - piece_left(slot)
	return lost


## The order a battle's lost body points come off the pieces: the body armor first, then the legs, the feet and the hands
## (step 33e). The head's layer is the helmet alone (step 20b).
const WEAR_ORDER := ["chest", "legs", "feet", "barding", "hooves", "hands"]


# ---- step 20b: two layers, head and body

## Does a blow ever land on their head? Only on a body with a head slot (people and centaurs; not beasts nor objects).
func has_head() -> bool:
	return has_slot("head")


## The head's layer whole: the helmet's points (Iron hide's share too).
func head_armor() -> int:
	var p := piece_armor("head")
	return roundi(p * iron_hide_share()) if knows("iron_hide") else p


## Step 35a: what Iron hide multiplies the armor's points by, at its strength (1.15 at full).
func iron_hide_share() -> float:
	return 1.0 + (GameData.IRON_HIDE_SHARE - 1.0) * skill_strength("iron_hide")


## The body's layer whole: every other point (body armor, legs, feet, hide, skills and traits).
func body_armor() -> int:
	return total_armor() - head_armor()


## The head's layer now: its whole less what the helmet has lost.
func head_left() -> int:
	return maxi(0, head_armor() - (piece_armor("head") - piece_left("head")))


## The body's layer now.
func body_left() -> int:
	return maxi(0, armor_left() - head_left())


## The kind of damage the weapon in the hand at work does (GameData.WEAPON_KINDS): "cut", "pierce" or "blunt".
func damage_kind() -> String:
	if hand == "" and has_two_weapons():
		return _of_right(damage_kind)
	var w := weapon()
	return str(w.get("kind", GameData.WEAPON_KINDS.get(str(w.get("family", "")), "blunt")))


## After a battle: "lost" body points come off the pieces in WEAR_ORDER, each down to nothing before the next, what is left
## over off their own points (hide, skills), which come back; "head_lost" off the helmet. Returns the points the pieces
## lost.
func wear_armor(lost: int, head_lost := 0) -> int:
	var taken := 0
	var off_head := mini(piece_left("head"), head_lost)
	if off_head > 0:
		set_wear("head", int(armor_wear.get("head", 0)) + off_head)
		taken += off_head
	for slot in WEAR_ORDER:
		if lost <= 0:
			break
		var can := piece_left(slot)
		var off := mini(can, lost)
		if off > 0:
			set_wear(slot, int(armor_wear.get(slot, 0)) + off)
			lost -= off
			taken += off
	return taken


## Mends "points" of armor over the worn pieces, the most worn first (step 20a-1: on the road, in camp, at a smith).
## Returns the points mended.
## Step 33b-1: "points" are points of mending: one mends a point of a weapon's or shield's durability, or
## GameData.ARMOR_SCALE points of armor (GameData.mend_scale). Returns the points of mending spent.
func mend_armor(points: int) -> int:
	var mended := 0
	while points > 0 and not armor_wear.is_empty():
		var worst: String = armor_wear.keys()[0]
		for slot in armor_wear:
			if _wear_units(slot) > _wear_units(worst):
				worst = slot
		var scale := GameData.mend_scale(gear(worst))
		var fix := mini(points, _wear_units(worst))
		set_wear(worst, maxi(0, int(armor_wear[worst]) - fix * scale))
		points -= fix
		mended += fix
	return mended


## Step 33b-1: an older save's armor wear, in the old points, times "factor" (worn pieces and bag items of armor only;
## weapons' and shields' durability is as it was).
func scale_armor_wear(factor: int) -> void:
	for slot in armor_wear.keys():
		if GameData.mend_scale(gear(slot)) > 1:
			set_wear(slot, mini(int(armor_wear[slot]) * factor, GameData.item_points(gear(slot))))
	for e in bag:
		if GameData.mend_scale(str(e["id"])) > 1:
			e["lost"] = mini(int(e.get("lost", 0)) * factor, GameData.item_points(str(e["id"])))


## Step 33b-1: a slot's wear in points of mending (its armor points lost a third as many).
func _wear_units(slot: String) -> int:
	return ceili(float(armor_wear.get(slot, 0)) / GameData.mend_scale(gear(slot)))


## Step 33b-1: every worn piece's wear in points of mending.
func wear_units() -> int:
	var n := 0
	for slot in armor_wear:
		n += _wear_units(slot)
	return n


## [through, vs_armor] of the weapon in the hand at work (GameData.WEAPON_ARMOR; the weapon's own win), the through
## share raised by every point of pierce (the weapon's and their skills'), at most all of the blow.
func armor_through() -> Vector2:
	if hand == "" and has_two_weapons():
		return _of_right(armor_through)
	var w := weapon()
	var base: Array = GameData.WEAPON_ARMOR.get(str(w.get("family", "")), [0.2, 1.0])
	var through := float(w.get("through", base[0])) + armor_pierce() * GameData.PIERCE_THROUGH
	return Vector2(clampf(through, 0.0, 1.0), float(w.get("vs_armor", base[1])))


## Dresses empty legs and feet (on a body that has them) in the race's basic pair (GameData.basic_pair).
func put_on_basic_pair() -> void:
	var pair := GameData.basic_pair(race_id)
	for slot in pair:
		if has_slot(slot) and gear(slot) == "":
			set_gear(slot, pair[slot])


## The body type (GameData.BODY_TYPES), from the race: humanoid, centaur, beast or object.
func body_type() -> String:
	return str(GameData.race(race_id).get("body", "humanoid"))


## Does their body have this slot? (Centaurs have no legs or feet to dress; beasts change nothing.)
func has_slot(slot: String) -> bool:
	return GameData.BODY_TYPES.get(body_type(), []).has(slot)


## Everything worn, slot by slot in one text ("sword|wooden_shield|helmet|..."): a key for caches of pictures.
func gear_key() -> String:
	return "|".join(GameData.GEAR_SLOTS.map(func(slot): return gear(slot)))


## The slots their body has, in GameData.GEAR_SLOTS order.
func gear_slots() -> Array:
	return GameData.GEAR_SLOTS.filter(func(slot): return has_slot(slot))


## Can they use the item now? It needs a slot their body has and fits, and a shield a one-handed weapon.
## (A two-handed weapon can be wielded: the shield goes off with it, see equip().)
## "in_slot": "left_hand" for a weapon in the left hand (step 18d: one-handed, not a bow, for who has learned it).
func can_equip(item_id: String, in_slot := "") -> bool:
	var slot := GameData.item_slot(item_id) if in_slot == "" else in_slot
	if slot == "right_hand" and GameData.is_thrown(item_id):
		return false  # step 23h-3: thrown only from the left hand
	if slot == "left_hand" and GameData.is_thrown(item_id):  # step 23h-3: anyone may hold one to throw, no skill needed
		return has_slot(slot) and not is_two_handed() and not GameData.is_natural(gear("right_hand"))
	if slot == "left_hand" and GameData.WEAPONS.has(item_id):
		return GameData.fits_left_hand(item_id) and can_hold_second() and has_slot(slot) and not is_two_handed() and not GameData.is_natural(gear("right_hand"))
	if slot == "" or GameData.is_natural(item_id):
		return false
	if slot == "usable" and pet != null:
		return false  # step 43a: a quiver or an animal
	if slot == "accessory" and second_pet != null:
		return false  # step 43d
	if not GameData.item_fits(item_id, body_type()) or not GameData.fits_race(item_id, race_id):
		return false
	if slot == "left_hand" and is_two_handed():
		return false
	return true


## Why a piece whose slot they have is not cut for them ("" if it is): an orc's or a goblin's armor, grave clothes.
func misfit_reason(item_id: String) -> String:
	if GameData.fits_race(item_id, race_id):
		return ""
	if GameData.GRAVE_CLOTHES.has(item_id):
		return Loc.t("Grave clothes: only the dead wear them.")
	match str(GameData.item(item_id).get("faction", "")):
		"orc":
			return Loc.t("Cut for an orc: far too big for %s.") % display_name
		"goblin":
			return Loc.t("Cut for a goblin: far too small for %s.") % display_name
	return Loc.t("That does not fit %s.") % display_name


## Why the item cannot be used ("" if it can).
func equip_block_reason(item_id: String) -> String:
	var slot := GameData.item_slot(item_id)
	if GameData.is_centaur_gear(item_id) and not has_slot(slot):
		return Loc.t("Made for a horse's half: only a centaur can wear it.")  # step 45a
	if slot != "" and not has_slot(slot):
		return Loc.t("%s has nowhere to wear that.") % display_name
	if slot != "" and not GameData.item_fits(item_id, body_type()):
		return Loc.t("That does not fit %s.") % display_name
	if misfit_reason(item_id) != "":
		return misfit_reason(item_id)
	if slot == "usable" and pet != null:
		return Loc.t("%s leads %s: a quiver or an animal, never both.") % [display_name, pet.display_name]  # step 43a
	if slot == "accessory" and second_pet != null:
		return Loc.t("%s holds a second leash there: an accessory or %s, never both.") % [display_name, second_pet.display_name]  # step 43d
	if slot == "left_hand" and is_two_handed():
		if GameData.is_thrown(item_id):  # step 23h-3
			return Loc.t("%s wields a two-handed weapon: no hand left to throw with.") % display_name
		return Loc.t("%s wields a two-handed weapon: no hand left for a shield.") % display_name
	return ""


## Puts on / wields an item and returns what was in that place ("" if nothing).
## Wielding a two-handed weapon takes the shield off: read gear("left_hand") before, to store it.
func equip(item_id: String, in_slot := "") -> String:
	if not can_equip(item_id, in_slot):
		return ""
	var slot := GameData.item_slot(item_id) if in_slot == "" else in_slot
	var old := gear(slot)
	set_gear(slot, item_id)
	if slot == "right_hand" and is_two_handed():
		set_gear("left_hand", "")
	return old


## Takes off what is in a slot and returns the item. The right hand cannot be left empty.
func unequip(slot: String) -> String:
	if slot == "right_hand" or not has_slot(slot):
		return ""
	var old := gear(slot)
	set_gear(slot, "")
	return old


# ------------------------------------------------------------------ the bag (step 23h-1)

## Step 43a: can they lead an animal? Whoever has a usable-item slot.
func can_lead() -> bool:
	return has_slot("usable")


## Step 43d: and a second one, in the accessory slot?
func can_lead_second() -> bool:
	return can_lead() and has_slot("accessory") and has_skill("second_leash")


## Do they carry a bag? Everyone with a usable-item slot: people and centaurs, not beasts nor objects.
func has_bag() -> bool:
	return has_slot("usable")


## Step 45a: how many things it holds: saddlebags add to it.
func bag_size() -> int:
	return GameData.BAG_SIZE + int(GameData.item(gear("barding")).get("bag", 0))


func bag_full() -> bool:
	return bag.size() >= bag_size()


## Step 45a: what no longer fits in the bag, the last things first, taken out of it: [{"id", "lost"}, ...].
func bag_spill() -> Array:
	var out: Array = []
	while bag.size() > bag_size():
		out.append(bag.pop_back())
	return out


## The item ids in the bag, in order.
func bag_ids() -> Array:
	return bag.map(func(e): return str(e["id"]))


## The points the bag's item at "index" has lost (armor, or a weapon's or shield's durability).
func bag_wear(index: int) -> int:
	return int(bag[index].get("lost", 0)) if index >= 0 and index < bag.size() else 0


## Puts an item in the bag, "lost" points worn. False if there is no room (or no bag).
func bag_put(item_id: String, lost := 0) -> bool:
	if item_id == "" or not has_bag() or bag_full():
		return false
	bag.append({"id": item_id, "lost": clampi(lost, 0, GameData.item_points(item_id))})
	return true


## Takes the bag's item at "index" out: {"id", "lost"}, or {} if there is none.
func bag_take(index: int) -> Dictionary:
	if index < 0 or index >= bag.size():
		return {}
	var entry: Dictionary = bag[index]
	bag.remove_at(index)
	return entry


## The slot the bag's item at "index" would go in.
func bag_slot(index: int) -> String:
	return GameData.item_slot(str(bag[index]["id"])) if index >= 0 and index < bag.size() else ""


## Why the bag's item at "index" cannot be swapped with what they wear now ("" = it can). "in_battle": only the hands and
## the usable item change in a fight (GameData.BAG_BATTLE_SLOTS).
func bag_swap_block_reason(index: int, in_battle := false) -> String:
	if index < 0 or index >= bag.size():
		return Loc.t("Nothing there.")
	var id := str(bag[index]["id"])
	var slot := GameData.item_slot(id)
	if in_battle and not GameData.BAG_BATTLE_SLOTS.has(slot):
		return Loc.t("No time to change armor in a fight: only weapons, shields and the usable item.")
	if not can_equip(id):
		var why := equip_block_reason(id)
		return why if why != "" else Loc.t("%s cannot use that now.") % display_name
	# A two-handed weapon frees the left hand: what it holds needs the bag's room (the place the weapon leaves is
	# taken by the one in the right hand).
	if slot == "right_hand" and GameData.is_two_handed(id) and gear("left_hand") != "" and bag_full():
		return Loc.t("Needs both hands, and the bag has no room for %s.") % GameData.item_name(gear("left_hand"))
	return ""


## Swaps the bag's item at "index" with what is worn in its slot: the item comes out, as worn as it was, and what was
## there goes into its place in the bag (nothing there: the place is freed). A two-handed weapon also puts what the left
## hand held in the bag. Returns true if it was swapped.
func swap_from_bag(index: int, in_battle := false) -> bool:
	if bag_swap_block_reason(index, in_battle) != "":
		return false
	var id := str(bag[index]["id"])
	var lost := bag_wear(index)
	var slot := GameData.item_slot(id)
	var old_lost := int(armor_wear.get(slot, 0))
	var left := gear("left_hand")
	var left_lost := int(armor_wear.get("left_hand", 0))
	bag.remove_at(index)
	var old := equip(id)
	set_wear(slot, lost)
	if old != "":
		bag.insert(index, {"id": old, "lost": old_lost})
	if left != "" and gear("left_hand") == "" and slot == "right_hand":
		bag.append({"id": left, "lost": left_lost})
	return true


## Puts what is worn in a slot (any but the right hand) in the bag, as worn as it was. False if there is no room.
func wear_to_bag(slot: String) -> bool:
	if slot == "right_hand" or gear(slot) == "" or not has_bag() or bag_full():
		return false
	var lost := int(armor_wear.get(slot, 0))
	bag.append({"id": unequip(slot), "lost": lost})  # (step 45a: saddlebags make their own bag too small: Game._spill_bag)
	return true


## Strong warbands sometimes show up with better gear (and leave it as loot).
## The slots roll in this order, the one from before the seven slots, so a seeded warband stays the same.
const UPGRADE_ORDER := ["right_hand", "chest", "head", "left_hand", "legs", "feet", "hands", "accessory", "barding", "hooves"]  # (step 45a: the centaurs' last)


func upgrade_gear(rng: RandomNumberGenerator, chance: float) -> void:
	var maker := GameData.race_maker(race_id)
	for slot in UPGRADE_ORDER:
		var current := gear(slot)
		if GameData.UPGRADES.has(current) and rng.randf() < chance:
			if GameData.is_late(GameData.UPGRADES[current]) and chance < LATE_UPGRADE_MIN:
				continue  # step 23b: masterwork only for the deadly and legendary warbands
			if str(GameData.item(GameData.UPGRADES[current]).get("faction", "")) != maker:
				continue  # step 23f: only their own people's make (an orc never steps up into a man's gear, nor a man into an orc's)
			set_gear(slot, GameData.UPGRADES[current])
	if is_two_handed():
		set_gear("left_hand", "")
	supply_ammo()  # step 23h-2
	# The strongest warbands: now and then one carries a bronze medallion.
	if chance >= MEDALLION_MIN_CHANCE and maker == "" and has_slot("accessory") and gear("accessory") == "" \
			and rng.randf() < chance * MEDALLION_SHARE:
		set_gear("accessory", "bronze_medallion")


## Step 33g: an enemy's gear at its warband's grade (GameData.warband_grade, a GRADES index), no dice but "lift" (the
## chance a piece comes a grade up): each piece becomes the one of that grade on its own line (GameData.grade_line, its
## path or its people's ladder), so a Strong band always carries Quality. Clothes (a tunic, a hood, the basic pair) put on
## their line's first piece from Quality up. An orc, goblin or undead stays in its own people's make.
func gear_to_grade(grade: int, rng: RandomNumberGenerator, lift := 0.0) -> void:
	var maker := GameData.race_maker(race_id)
	for slot in UPGRADE_ORDER:
		var id := gear(slot)
		if id == "" and slot == "barding" and grade >= 1 and has_slot(slot):
			id = str(GameData.ARMOR_PATHS["barding"][0])  # step 45a: as everybody's trousers give way to leg armor from Quality up
		if id == "" or GameData.is_unique(id):
			continue
		var g := grade + (1 if lift > 0.0 and rng.randf() < lift else 0)
		if GameData.item_grade(id) == "":
			if g < 1 or not GameData.UPGRADES.has(id):
				continue  # clothes stay clothes in the poorest bands
			id = str(GameData.UPGRADES[id])
		var line := GameData.grade_line(id)
		if line.is_empty():
			continue
		var pick := str(line[clampi(g, 0, line.size() - 1)])
		if str(GameData.item(pick).get("faction", "")) != maker:
			continue
		set_gear(slot, pick)
	if is_two_handed():
		set_gear("left_hand", "")
	supply_ammo()


## Medallions come only with an upgrade chance this high (the strongest warbands), to this share of it.
const MEDALLION_MIN_CHANCE := 0.6
const MEDALLION_SHARE := 0.25
## Step 23b: the upgrade chance (Battle.GEAR_UPGRADE_CHANCE) from which a step may reach the late game's gear: the
## deadly and legendary warbands only.
const LATE_UPGRADE_MIN := 0.75

# ------------------------------------------------------------------ experience and levels

func max_level() -> int:
	return Pets.MAX_LEVEL if Pets.is_kind(kit_id) else GameData.MAX_LEVEL  # step 43c


## Total XP needed for the next level (or -1 at the maximum level).
func next_level_xp() -> int:
	if level >= max_level():
		return -1
	return GameData.XP_FOR_LEVEL[level + 1]


## XP that actually counts for a gain (Quick learner gets 20% more; humans, Versatile, 10% more).
func xp_with_bonus(amount: int) -> int:
	amount = maxi(0, amount)
	var bonus := 0.0
	if has_skill("quick_learner"):
		bonus += GameData.APPRENTICE_BONUS
	bonus += skill_mod("xp") / 100.0  # traits (Versatile, Bright, Dimwitted) and skills (Calm mind, Adaptable)
	if bonus != 0.0:
		return int(round(amount * (1.0 + bonus)))
	return amount


## Adds XP and levels up as many times as it can. Returns how many levels were gained.
## Up to level 10 each level raises the two stats most practised and one picked (step 22c); a veteran's level (step 18a) raises every stat at once
## (_veteran_rise). Skill points come as GameData.gives_skill_point says.
func gain_xp(amount: int, rng: RandomNumberGenerator) -> int:
	xp += xp_with_bonus(amount)
	var gained := 0
	while level < max_level() and xp >= next_level_xp():
		level += 1
		if Pets.is_kind(kit_id):  # step 43c: an animal rises by itself, and asks no wage
			Pets.grow(self, rng)
			skill_points += 1 if Pets.gives_point(level) else 0
			gained += 1
			continue
		if GameData.is_veteran_level(level):
			_veteran_rise(rng)
		else:
			level_ups += 1
		if GameData.gives_skill_point(level):
			skill_points += 1
		wage += GameData.WAGE_PER_LEVEL
		gained += 1
	if level_ups > 0 and level_rolls.is_empty():
		_roll_level_up(rng)
	return gained


## Step 18a: a veteran's level up: every stat rises by its VETERAN_RISE (+1, or more with Prowess), nothing to pick.
## The last one is kept in last_veteran_rise (stat -> rise) for the sheet; it is not saved.
func _veteran_rise(rng: RandomNumberGenerator) -> void:
	last_veteran_rise = {}
	for entry in GameData.LEVEL_UP_STATS:
		var span := veteran_rise_range(entry[0])
		var rise := rng.randi_range(span.x, span.y)
		_change_stat(entry[0], rise)
		if entry[0] == "max_hp":
			hp += rise
		last_veteran_rise[entry[0]] = rise


## How much a stat rises on a veteran's level up, from its Prowess (step 18a): x = least, y = most.
func veteran_rise_range(stat: String) -> Vector2i:
	var span: Array = GameData.VETERAN_RISE[mini(prowess_flames(stat), GameData.VETERAN_RISE.size() - 1)]
	return Vector2i(int(span[0]), int(span[1]))


func _roll_level_up(rng: RandomNumberGenerator) -> void:
	level_rolls = {}
	for stat in GameData.LEVEL_UP_STATS:
		var span := rise_range(stat[0])
		level_rolls[stat[0]] = rng.randi_range(span.x, span.y)
	_take_lessons(rng)


# ------------------------------------------------------------------ practice (step 22c)

## Adds what they did in a battle: "done" is stat -> how many times (see GameData.PRACTICE_WORTH). Each stat's practice
## is capped for the battle, then multiplied by its Prowess.
func add_practice(done: Dictionary) -> void:
	for entry in GameData.LEVEL_UP_STATS:
		var stat: String = entry[0]
		var times := int(done.get(stat, 0))
		if times <= 0:
			continue
		var points := minf(GameData.PRACTICE_BATTLE_CAP, times * float(GameData.PRACTICE_WORTH[stat]))
		practice[stat] = snappedf(float(practice.get(stat, 0.0)) + points * practice_mult(stat), 0.1)
		practice_deeds[stat] = int(practice_deeds.get(stat, 0)) + times


## How much faster a stat gathers practice for its Prowess (1 without any).
func practice_mult(stat: String) -> float:
	return float(GameData.PROWESS_PRACTICE[prowess_flames(stat)]) * (GameData.ADAPTABLE_PRACTICE if has_skill("adaptable") else 1.0)


## The stats practised most, best first (only those practised at all): the first LEVEL_UP_LESSONS rise by themselves.
func most_practised() -> Array:
	var order: Array = GameData.LEVEL_UP_STATS.map(func(e): return e[0]).filter(func(s): return float(practice.get(s, 0.0)) > 0.0)
	# A tie goes to the bigger gift, then to the sheet's order (the sort alone would not keep it).
	var place := order.duplicate()
	order.sort_custom(func(a, b):
		var pa := float(practice[a])
		var pb := float(practice[b])
		if pa != pb:
			return pa > pb
		if prowess_flames(a) != prowess_flames(b):
			return prowess_flames(a) > prowess_flames(b)
		return place.find(a) < place.find(b))
	return order


## Settles the lessons of the level up being spent: the stats practised most, whose practice is used up; the others
## keep theirs for the next one. Someone who has not fought enough (a recruit who comes with levels, XP from an event)
## learned them in the life they led before (_past_lesson).
func _take_lessons(rng: RandomNumberGenerator) -> void:
	level_lessons = most_practised().slice(0, GameData.LEVEL_UP_LESSONS)
	for stat in level_lessons:
		practice.erase(stat)
		practice_deeds.erase(stat)
	while level_lessons.size() < GameData.LEVEL_UP_LESSONS:
		level_lessons.append(_past_lesson(rng, level_lessons))


## A stat their old life practised, not one of "taken": by the background's bent and Prowess, at random. Nobody learns
## to shoot by swinging a club, nor the other way round: the attack stat their weapon does not use is left out.
func _past_lesson(rng: RandomNumberGenerator, taken: Array) -> String:
	var bent: Dictionary = GameData.background(background_id).get("prowess", {})
	var unused := "melee_skill" if bool(weapon().get("ranged", false)) else "ranged_skill"
	var weights := {}
	var total := 0.0
	for entry in GameData.LEVEL_UP_STATS:
		var stat: String = entry[0]
		if taken.has(stat) or stat == unused:
			continue
		weights[stat] = (1.0 + float(bent.get(stat, 0))) * practice_mult(stat)
		total += float(weights[stat])
	var roll := rng.randf() * total
	for stat in weights:
		roll -= float(weights[stat])
		if roll < 0.0:
			return stat
	return weights.keys()[-1]


## Flames of Prowess in a stat (0 to 3).
func prowess_flames(stat: String) -> int:
	return clampi(int(prowess.get(stat, 0)), 0, 3)


## Two flames for two, "" for none (Flames.MARK: a character of our own, drawn by the game).
func flames_text(stat: String) -> String:
	return Flames.MARK.repeat(prowess_flames(stat))


## Rolls Endurance at birth (step 19a): in the kit's or background's range (GameData.endurance_range), plus the
## race's bonus ("endurance" in GameData.RACES). Never below 0.
func roll_endurance(rng: RandomNumberGenerator) -> void:
	var span: Array = GameData.endurance_range(background_id, kit_id)
	endurance = maxi(0, rng.randi_range(int(span[0]), int(span[1])) + int(GameData.race(race_id).get("endurance", 0)))


## How much a stat rises on a level up, from its Prowess: x = least, y = most.
func rise_range(stat: String) -> Vector2i:
	var rises: Array = GameData.PROWESS_RISE.get(stat, [[1, 1]])
	var span: Array = rises[mini(prowess_flames(stat), rises.size() - 1)]
	return Vector2i(int(span[0]), int(span[1]))


## Spends a level up: applies the rolled increases to the level's lessons (level_lessons, step 22c) and to the chosen
## stats, exactly GameData.LEVEL_UP_PICKS of them, different from the lessons and from each other.
func apply_level_up(fields: Array, rng: RandomNumberGenerator) -> bool:
	if level_ups <= 0 or fields.size() != GameData.LEVEL_UP_PICKS:
		return false
	var unique := {}
	for f in fields:
		if not level_rolls.has(f) or level_lessons.has(f):
			return false
		unique[f] = true
	if unique.size() != fields.size():
		return false
	for f in level_lessons + fields:
		var bonus: int = level_rolls[f]
		set(f, int(get(f)) + bonus)
		if f == "max_hp":
			hp += bonus  # the new health comes already healed
	level_ups -= 1
	level_rolls = {}
	level_lessons = []
	if level_ups > 0:
		_roll_level_up(rng)
	return true


## A kit's fighter born above level 1 (step 13a): each level up is rolled by Prowess, like the company's, and
## spent on its "focus" stats in order, then on whatever rose most. Its XP is the level's; the skill points are
## kept (enemies learn skills in step 13b).
func grow_to(target_level: int, focus: Array, rng: RandomNumberGenerator) -> void:
	target_level = clampi(target_level, level, max_level())
	while level < target_level:
		if GameData.is_veteran_level(level + 1):  # step 18a: a veteran's level raises every stat
			level += 1
			_veteran_rise(rng)
			if GameData.gives_skill_point(level):
				skill_points += 1
			continue
		var rises := {}
		for entry in GameData.LEVEL_UP_STATS:
			var span := rise_range(entry[0])
			rises[entry[0]] = rng.randi_range(span.x, span.y)
		var order: Array = rises.keys()
		order.sort_custom(func(a, b):
			var fa := focus.find(a)
			var fb := focus.find(b)
			if (fa >= 0) != (fb >= 0):
				return fa >= 0
			if fa >= 0:
				return fa < fb
			return rises[a] > rises[b])
		for stat in order.slice(0, GameData.LEVEL_UP_RISES):
			set(stat, int(get(stat)) + int(rises[stat]))
		level += 1
		if GameData.gives_skill_point(level):
			skill_points += 1
	xp = int(GameData.XP_FOR_LEVEL[level])
	hp = max_hp


# ------------------------------------------------------------------ skills (the skill tree)

func has_skill(id: String) -> bool:
	return skills.has(id)


## Minimum level to learn the skill (from its tier; see GameData.SKILL_TIER_LEVELS).
static func skill_level(id: String) -> int:
	return GameData.skill_tier_level(id)


## Does the branch work with what they wield and wear now? (See GameData.SKILL_BRANCHES "when".)
func branch_active(branch: String) -> bool:
	var rule = GameData.SKILL_BRANCHES.get(branch, {}).get("when", "")
	if rule is Array:
		return rule.has(weapon_family())
	var when := str(rule)
	match when:
		"":
			return true
		"light", "medium", "heavy":
			return branch_strength(branch) > 0.0  # step 35a: by the Load, any part of it
		"shield":
			return has_shield()
		"two_handed":  # two-handed melee weapons only: bows and crossbows have their own branch
			return is_two_handed() and not bool(weapon().get("ranged", false))
		"free_hand":  # step 18c: a one-handed melee weapon and nothing in the left hand (no beasts, no empty hands)
			return not is_two_handed() and gear("left_hand") == "" and not bool(weapon().get("ranged", false)) and weapon_family() != "natural"
		"two_weapons":  # step 18d
			return has_two_weapons()
	# A weapon type: the hand at work's; outside any action either hand's.
	return weapon_family() == when or (hand == "" and has_two_weapons() and str(GameData.WEAPONS[gear("left_hand")].get("family", "")) == when)


## Is the branch theirs to learn from? A background's and a race's skills (step 12e) only for that background or
## race; every other branch for everyone.
func branch_open(branch: String) -> bool:
	var b: Dictionary = GameData.SKILL_BRANCHES.get(branch, {})
	if b.has("kits") or Pets.is_kind(kit_id):  # step 43c: the company's animals learn their own, and nothing else
		return Array(b.get("kits", [])).has(kit_id)
	if b.has("backgrounds"):  # step 43d: any of these, in the company or to be hired; a band's hunters know nothing of it
		return kit_id == "" and Array(b["backgrounds"]).has(background_id)
	if b.has("background") and str(b["background"]) != background_id:
		return false
	if b.has("race") and str(b["race"]) != race_id:
		return false
	return true


## Does the skill's bonus count right now? (A sword skill does nothing with a spear in hand.)
func skill_active(id: String) -> bool:
	return branch_active(GameData.skill_branch(id))


## Step 35a: how much of a branch works now (0 to 1): an armor branch by the band's strength at their Load (At home in
## anything: the Light and Heavy ones at least as much as the Medium one); any other all or nothing.
func branch_strength(branch: String) -> float:
	var when := str(GameData.SKILL_BRANCHES.get(branch, {}).get("when", ""))
	if GameData.LOAD_BANDS.has(when):
		var s := band_strength(when)
		if when != "medium" and has_skill("at_home_in_anything"):
			s = maxf(s, band_strength("medium"))
		return s
	return 1.0 if branch_active(branch) else 0.0


## Step 35a: how much of a skill they know works now (0: not known, or nothing of it).
func skill_strength(id: String) -> float:
	return branch_strength(GameData.skill_branch(id)) if has_skill(id) else 0.0


## Sum of one skill bonus ("hit", "defense", ... see GameData.SKILL_MOD_KEYS) from the skills
## they know whose branch works with the current gear.
func skill_mod(key: String) -> int:
	return roundi(skill_modf(key))


## The same, unrounded: an armor skill counts for its strength at their Load (step 35a: +5 Defense at 80% is 4).
func skill_modf(key: String) -> float:
	var total := float(trait_mod(key))  # traits always count (Lucky's Defense, Thick skin's armor...)
	for id in skills:
		var mods: Dictionary = GameData.SKILLS.get(id, {}).get("mods", {})
		if mods.has(key):
			var s := skill_strength(id)
			if s > 0.0:
				total += float(mods[key]) * s
	return total


## Step 18b: do they know the skill and does its branch work with what they hold and wear?
func knows(id: String) -> bool:
	return has_skill(id) and skill_active(id)


## Step 18b: what their skills add to one thing ("hit", "ap", "damage"...; GameData.SKILL_ACT_KEYS) of one action, from the
## skills whose branch works now (their "acts"). "" and any plain blow: the weapon's own blow ("plain").
func act_mod(action: String, key: String) -> float:
	var total := 0.0
	var was := hold(action)  # step 18d: the skills of the hand it comes from
	var plain := action == "" or bool(GameData.ACTIONS.get(action, {}).get("plain", false))
	for id in skills:
		var acts: Dictionary = GameData.SKILLS.get(id, {}).get("acts", {})
		var found: Dictionary = acts.get("plain" if plain else action, {})
		if found.has(key):
			total += float(found[key]) * skill_strength(id)  # step 35a: an armor skill for its strength
	hand = was
	return total


## Can they learn it now? Needs a point, the level, the tier before it in the same branch,
## and not having it yet.
func can_learn_skill(id: String) -> bool:
	return skill_block_reason(id) == ""


## Why the skill cannot be learned now ("" if it can).
func skill_block_reason(id: String) -> String:
	if not GameData.SKILLS.has(id):
		return Loc.t("No such skill.")
	if has_skill(id):
		return Loc.t("Already learned.")
	if not branch_open(GameData.skill_branch(id)):
		return Loc.t("Only someone of another background or race can learn this.")
	if not in_pool(id):
		return Loc.t("Not in their skill pool.")
	# Only the level gates a skill (step 12d): no skill needs the one before it any more.
	if level < skill_level(id):
		return Loc.t("Unlocks at level %d.") % skill_level(id)
	if skill_points <= 0:
		return Loc.t("No skill points left: they come with each new level.")
	return ""


## Is the skill in their pool? (Kits have none and may learn any open skill.)
func in_pool(id: String) -> bool:
	return skill_pool.has(id) if not skill_pool.is_empty() else branch_open(GameData.skill_branch(id))


## Skills not learned yet (in GameData.SKILLS order), learnable or not, of their pool.
func missing_skills() -> Array:
	return GameData.SKILLS.keys().filter(func(id): return not has_skill(id) and in_pool(id))


## Draws their skill pool: their background's and race's skills always (step 12d), and since step 18a whole basic
## branches, as many as their background's "pool_branches" (3 to 5; GameData.POOL_BRANCHES_RANGE at random for
## anyone without one), the branches it suggests ("branches") POOL_SUGGESTED_WEIGHT times as likely. Skills they
## already know stay in it.
func roll_skill_pool(rng: RandomNumberGenerator) -> void:
	var bg := GameData.background(background_id)
	var count := int(bg.get("pool_branches", 0))
	if count <= 0:
		count = rng.randi_range(int(GameData.POOL_BRANCHES_RANGE[0]), int(GameData.POOL_BRANCHES_RANGE[1]))
	var suggested: Array = bg.get("branches", [])
	var pool: Array = skills.duplicate()
	var basic: Array = []  # the basic branches open to them
	for branch in GameData.SKILL_BRANCHES:
		if not branch_open(branch):
			continue
		var b: Dictionary = GameData.SKILL_BRANCHES[branch]
		if GameData.is_own_branch(branch):
			for id in GameData.branch_skills(branch):  # their own background's and race's, always
				if not pool.has(id):
					pool.append(id)
		elif not GameData.branch_skills(branch).is_empty():
			basic.append(branch)
	for i in count:
		if basic.is_empty():
			break
		var weight := func(branch): return GameData.POOL_SUGGESTED_WEIGHT if suggested.has(branch) else 1
		var total := 0
		for branch in basic:
			total += weight.call(branch)
		var roll := rng.randi() % maxi(1, total)
		var picked: String = basic[0]
		for branch in basic:
			roll -= weight.call(branch)
			if roll < 0:
				picked = branch
				break
		basic.erase(picked)
		for id in GameData.branch_skills(picked):
			if not pool.has(id):
				pool.append(id)
	# Kept in SKILLS order, as the tree reads them.
	skill_pool = GameData.SKILLS.keys().filter(func(id): return pool.has(id))


## The basic branches their pool holds whole or in part (step 18a), in SKILL_BRANCHES order.
func pool_branches() -> Array:
	return GameData.SKILL_BRANCHES.keys().filter(func(branch):
		return not GameData.is_own_branch(branch) and skill_pool.any(func(id): return GameData.skill_branch(id) == branch))


## Step 18a: every skill they learned is unlearned and its point given back (what it did to the sheet undone), and a
## new pool is drawn: for a company member whose skills were learned on an older tree (GameData.SKILL_TREE_VERSION).
## Returns how many points came back.
func reset_skills(rng: RandomNumberGenerator) -> int:
	var back := skills.size()
	for id in skills.duplicate():
		_unapply_skill(id)
	skills.clear()
	skill_points += back
	skill_pool.clear()
	roll_skill_pool(rng)
	return back


## Step 42d, the training ground: every skill they learned is unlearned and its point given back; their pool stays. Returns how many points came back.
func unlearn_skills() -> int:
	var back := skills.size()
	for id in skills.duplicate():
		_unapply_skill(id)
	skills.clear()
	skill_points += back
	return back


## Skills they could learn right now.
func learnable_skills() -> Array:
	return GameData.SKILLS.keys().filter(func(id): return can_learn_skill(id))


func learn_skill(id: String) -> bool:
	if not can_learn_skill(id):
		return false
	skill_points -= 1
	skills.append(id)
	_apply_skill(id)
	return true


## Permanent effects on the sheet (the other skills act in the battle rules).
func _apply_skill(id: String) -> void:
	# Skills that raise a stat once ("stats": Second wind's Health).
	var stats: Dictionary = GameData.SKILLS.get(id, {}).get("stats", {})
	for stat in stats:
		_change_stat(stat, int(stats[stat]))
		if stat == "max_hp":
			hp += int(stats[stat])
	match id:
		"sturdy":
			max_hp += 10
			hp += 10
		"fearless":
			resolve += 10


## Undoes what _apply_skill did to the sheet (step 18a, for reset_skills).
func _unapply_skill(id: String) -> void:
	var stats: Dictionary = GameData.SKILLS.get(id, {}).get("stats", {})
	for stat in stats:
		_change_stat(stat, -int(stats[stat]))
	match id:
		"sturdy":
			_change_stat("max_hp", -10)
		"fearless":
			resolve -= 10


## Moves their mood (see Mood.scaled for "kind"), kept between 0 and Mood.MAX. Returns the change made.
func change_mood(amount: int, kind := "") -> int:
	var before := mood
	var change := Mood.scaled(self, amount, kind)
	if change < 0 and animals().any(func(p): return p.has_skill("eats_from_the_hand")):  # step 43c
		change = mini(-1, roundi(change / 2.0))
	mood = clampi(mood + change, 0, Mood.MAX)
	return mood - before


## Skills no kit's fighter picks: they only bring XP, which enemies and allies never earn, or save the company's fallen.
## Too stubborn to fall is the strong orc warbands' birthright (step 23e-3: by tier, in create), never learned on the way.
const KIT_SKIPS := ["quick_learner", "calm_mind", "adaptable", "hard_to_bury", "paid_by_the_head", "light_fingers",
	"iron_constitution", "too_stubborn_to_fall"]
## How much likelier a kit's fighter picks a skill, by what it is (see _kit_skill_weight).
const KIT_WEIGHT_WEAPON := 3
const KIT_WEIGHT_GEAR := 2
const KIT_WEIGHT_OWN := 2


## A kit's fighter spends its skill points (step 13b), one level up at a time as if it had learned as it grew: at
## each level, one skill that level allows, which works with what it carries (skill_active), chosen
## at random with its weapon's skills likelier, then its armor's and
## shield's and its background's and race's, then the roles. Beasts and objects learn nothing (see create).
func learn_as_kit(rng: RandomNumberGenerator) -> void:
	# Step 18h: a second weapon in hand (arm_second_hand) needs the skill that allows it, first.
	if has_two_weapons() and not can_hold_second():
		if not learn_skill("one_in_each"):
			set_gear("left_hand", "")
	# The levels that brought their points (step 18a: one a level to 11, then one every three), the last ones first
	# spent in order.
	var point_levels: Array = range(2, level + 1).filter(func(l): return GameData.gives_skill_point(l))
	for at_level in point_levels.slice(maxi(0, point_levels.size() - skill_points)):
		var options: Array = GameData.SKILLS.keys().filter(func(id): return _kit_can_pick(id, at_level))
		var total := 0
		for id in options:
			total += _kit_skill_weight(id)
		if total <= 0:
			break
		var roll := rng.randi() % total
		for id in options:
			roll -= _kit_skill_weight(id)
			if roll < 0:
				learn_skill(id)
				break


func _kit_can_pick(id: String, at_level: int) -> bool:
	return not has_skill(id) and not KIT_SKIPS.has(id) and GameData.skill_branch(id) != "undead" and not GameData.SKILLS[id].get("kit_only", false) and skill_level(id) <= at_level \
		and in_pool(id) and skill_active(id)


## Step 18h: a kit's fighter with a one-handed melee weapon, nothing in the left hand and a skill point to spend takes a
## second weapon now and then (GameData.KIT_TWO_WEAPONS_CHANCE): one of its kit's weapons that fits the left hand, or
## another of its own. learn_as_kit then spends the first point on the skill that allows it.
func arm_second_hand(kit: Dictionary, rng: RandomNumberGenerator) -> void:
	# (Step 23h-3: a thrown weapon gives way to a second weapon, as it did to nothing before; its spare stays in the bag.)
	if skill_points <= 0 or (gear("left_hand") != "" and not holds_thrown()) or not has_slot("left_hand") or not GameData.fits_left_hand(gear("right_hand")):
		return
	if rng.randf() >= GameData.KIT_TWO_WEAPONS_CHANCE:
		return
	var options: Array = Array(kit.get("weapons", [])).filter(func(id): return GameData.fits_left_hand(str(id)))
	set_gear("left_hand", str(options[rng.randi() % options.size()]) if not options.is_empty() else gear("right_hand"))


func _kit_skill_weight(id: String) -> int:
	var branch := GameData.skill_branch(id)
	var b: Dictionary = GameData.SKILL_BRANCHES.get(branch, {})
	if b.has("background") or b.has("race"):
		return KIT_WEIGHT_OWN
	match str(b.get("group", "")):
		"weapons":
			return KIT_WEIGHT_WEAPON
		"armor", "styles":
			return KIT_WEIGHT_GEAR
	return 1


## What they can do in battle (step 17a), in the order of the buttons: the right hand's actions (the plain blow
## first, and since step 18b its type's third action last, if they know its skill), then the left hand's (a shield's, or
## since step 18d a second weapon's that the first does not have), then those their skills give (War cry). No repeats.
func action_ids() -> Array:
	var ids: Array = []
	for slot in ["right_hand", "left_hand"]:  # (step 18d: the left one may hold a weapon too)
		var held := gear(slot)
		var third := str(GameData.THIRD_ACTIONS.get(str(GameData.WEAPONS.get(held, {}).get("family", "")), ""))
		for id in (GameData.item_actions(held) if held != "" else []) + ([third] if knows(third) else []):
			if not ids.has(id):
				ids.append(id)
	for id in GameData.KITS.get(kit_id, {}).get("actions", []):  # step 38f: a kit's own
		if not ids.has(id) and not (GameData.ACTIONS[id].has("hand") and not holds_thrown()) and not (GameData.ACTIONS[id].has("shield") and not has_shield()):
			ids.append(id)
	for id in GameData.SKILL_ACTIONS:
		if knows(id) and not ids.has(id):
			ids.append(id)
	if GameData.item_flask(gear("usable")) != "":
		ids.append(GameData.item_flask(gear("usable")))  # step 42c
	if has_bag() and not bag.is_empty():
		ids.append(GameData.BAG_ACTION)  # step 23h-1
	if not is_object():
		ids.append(GameData.REST_ACTION)  # step 19c: everyone can catch their breath
	return ids


## Step 19c: what their weapon's plain blow costs in fatigue: by its type, more for a two-handed melee weapon.
## Step 19d: less with a skill (Firm grip), never below 1.
func blow_fatigue() -> int:
	if hand == "" and has_two_weapons():
		return _of_right(blow_fatigue)
	var w := weapon()
	var base := int(GameData.FAMILY_BLOW_FATIGUE.get(str(w.get("family", "")), 8))
	if bool(w.get("two_handed", false)) and not bool(w.get("ranged", false)):
		base = GameData.TWO_HANDED_BLOW_FATIGUE
	return maxi(1, base + skill_mod("blow_fatigue"))


## Step 19d: what a tile walked costs them in fatigue (less with Quick feet), never below 1.
func step_fatigue() -> int:
	var free := clampf(skill_modf("no_step_fatigue"), 0.0, 1.0)  # step 22b: a Tunnel-digger on hills; step 18f: Light step
	var cost := maxi(1, GameData.STEP_FATIGUE + skill_mod("step_fatigue") - int(GameData.item(gear("hooves")).get("step", 0)))  # (step 45a: light shoes)
	return roundi(cost * (1.0 - free))  # step 35a: Light step fading with the Load


## Step 19d: the fatigue that comes back at the start of each of their turns (more with Hardy).
func turn_fatigue_recovery() -> int:
	return GameData.FATIGUE_RECOVERY + skill_mod("fatigue_recovery")


## Step 18g: the fatigue Catch breath gives them back (more with Slow fire).
func catch_breath_recovery() -> int:
	return GameData.CATCH_BREATH_RECOVERY + (GameData.SLOW_FIRE_FATIGUE if has_skill("slow_fire") else 0)


## Step 19d: the skills they know that change their fatigue, by name ("" if none), for the tooltips.
func fatigue_skill_names() -> String:
	var names: Array = []
	for id in skills:
		var mods: Dictionary = GameData.SKILLS.get(id, {}).get("mods", {})
		if ["second_wind", "nothing_wasted", "walks_it_off", "dawn_to_dusk", "sack_hauler", "slow_fire", "between_fire_and_sun",
				"stonefoot", "endless_stride"].has(id) or ((mods.has("fatigue_recovery") or mods.has("step_fatigue") or mods.has("blow_fatigue") or mods.has("no_step_fatigue")) \
				and skill_active(id)):
			names.append(GameData.skill_name(id))
	return ", ".join(names)


## Step 19c: the undead never tire (nothing costs them fatigue).
func never_tires() -> bool:
	return has_trait("undead")


func skill_names() -> String:
	return ", ".join(skills.map(func(id): return GameData.skill_name(id)))


# ------------------------------------------------------------------ injuries

## Rolls an injury (preferably one they don't have yet) and applies the penalty.
## Returns the injury id.
func add_random_injury(rng: RandomNumberGenerator) -> String:
	var options: Array = GameData.INJURIES.keys().filter(func(id): return not has_injury(id))
	if options.is_empty():
		options = GameData.INJURIES.keys()
	var id: String = options[rng.randi() % options.size()]
	var info: Dictionary = GameData.INJURIES[id]
	add_injury(id, info["stat"], int(info["amount"]), float(rng.randi_range(info["days"][0], info["days"][1])))
	return id


## Step 20c (the owner, 2026-12-11): the same injury twice makes no second copy: the one carried keeps the worse penalty and
## the new days are added to its days left. Different injuries stack.
func add_injury(id: String, stat: String, amount: int, days: float) -> void:
	if not GameData.INJURY_STATS.has(stat):
		return
	if has_skill("iron_constitution"):  # step 18g: half as heavy, but never nothing
		amount = signi(amount) * maxi(1, roundi(absi(amount) / 2.0))
	for inj in injuries:
		if inj["id"] == id and inj["stat"] == stat:
			if amount < int(inj["amount"]):
				_change_stat(stat, amount - int(inj["amount"]))
				inj["amount"] = amount
			inj["days_left"] = float(inj["days_left"]) + days
			return
	_change_stat(stat, amount)
	injuries.append({"id": id, "stat": stat, "amount": amount, "days_left": days})


# ---- step 20d: lasting injuries

## Gains a lasting injury for good, its "stats" taken off once. Returns false if the id is unknown or already carried.
func add_scar(id: String) -> bool:
	if not GameData.LASTING_INJURIES.has(id) or scars.has(id):
		return false
	scars.append(id)
	var stats: Dictionary = GameData.LASTING_INJURIES[id]["stats"]
	for stat in stats:
		_change_stat(stat, int(stats[stat]))
	return true


## A lasting injury they do not carry yet, at random ("" when they carry every one).
func random_scar(rng: RandomNumberGenerator) -> String:
	var options: Array = GameData.LASTING_INJURIES.keys().filter(func(id): return not scars.has(id))
	return "" if options.is_empty() else str(options[rng.randi() % options.size()])


static func scar_name(id: String) -> String:
	return Loc.t(str(GameData.LASTING_INJURIES.get(id, {}).get("name", "Scar")))


## "Lost eye (-10 Aim, -5 Ranged Def.)".
static func scar_text(id: String) -> String:
	var stats: Dictionary = GameData.LASTING_INJURIES.get(id, {}).get("stats", {})
	var parts: Array = []
	for stat in stats:
		parts.append("%d %s" % [int(stats[stat]), GameData.stat_name(stat)])
	return "%s (%s)" % [scar_name(id), ", ".join(parts)]


## Step 20e: heals the injury at "index" at once (a surgeon's doing): its penalty given back, gone from the list.
func heal_injury(index: int) -> void:
	if index < 0 or index >= injuries.size():
		return
	var inj: Dictionary = injuries[index]
	_change_stat(str(inj["stat"]), -int(inj["amount"]))
	injuries.remove_at(index)


## Step 20c: the injury carried by this id ({} if none).
func injury(id: String) -> Dictionary:
	for inj in injuries:
		if inj["id"] == id:
			return inj
	return {}


func has_injury(id: String) -> bool:
	for inj in injuries:
		if inj["id"] == id:
			return true
	return false


## Time passes for the injuries. Returns the names of the ones that healed now.
func tick_injuries(days: float) -> Array:
	var healed: Array = []
	for inj in injuries.duplicate():
		inj["days_left"] = float(inj["days_left"]) - days
		if inj["days_left"] <= 0.0:
			_change_stat(inj["stat"], -int(inj["amount"]))
			injuries.erase(inj)
			healed.append(injury_name(inj["id"]))
	return healed


## E.g. "Wounded arm (-10 Attack, 4 days)"
func injury_text(inj: Dictionary) -> String:
	return "%s (%d %s, %d %s)" % [injury_name(inj["id"]), int(inj["amount"]),
		GameData.stat_name(inj["stat"]), ceili(float(inj["days_left"])),
		Loc.t("day") if ceili(float(inj["days_left"])) == 1 else Loc.t("days")]


func injury_names() -> String:
	return ", ".join(injuries.map(func(inj): return injury_name(inj["id"])))


static func injury_name(id: String) -> String:
	return Loc.t(str(GameData.INJURIES.get(id, {}).get("name", "Injury")))


func _change_stat(stat: String, amount: int) -> void:
	set(stat, int(get(stat)) + amount)
	if stat == "max_hp":
		max_hp = maxi(1, max_hp)
		hp = clampi(hp, 0, max_hp)


# ------------------------------------------------------------------ saving and loading

## Simple fields written to the save. To store a new stat, just include it here
## (old saves without the field keep loading, with the default value).
const SAVE_FIELDS := [
	"display_name", "background_id", "kit_id", "race_id", "max_hp", "hp",
	"melee_skill", "ranged_skill", "melee_defense", "ranged_defense", "initiative", "resolve", "endurance", "max_ap",
	"level", "xp", "level_ups", "skill_points", "hire_price", "wage", "heal_buffer", "look_id", "sex", "hair_look",
	"mood", "joined_day", "grudge", "home_region", "days_from_home", "hungry_days",
	"last_watch", "tired_until",  # step 36d (save version 64)
	"blessed",  # step 42c (save version 73)
	"player",  # step 40a (save version 66)
]


func to_dict() -> Dictionary:
	var d := {}
	for field in SAVE_FIELDS:
		d[field] = get(field)
	d["hair_color"] = hair_color.to_html(false)
	d["level_rolls"] = level_rolls.duplicate()
	d["practice"] = practice.duplicate()
	d["practice_deeds"] = practice_deeds.duplicate()
	d["level_lessons"] = level_lessons.duplicate()
	d["injuries"] = injuries.map(func(inj): return inj.merged({"treated": false}))  # (step 20e; said even when it is not: step 40c)
	d["scars"] = scars.duplicate()  # step 20d, save version 43
	d["skills"] = skills.duplicate()
	d["skill_pool"] = skill_pool.duplicate()
	d["skill_tree"] = GameData.SKILL_TREE_VERSION  # step 18a: the tree their skills were learned on
	d["traits"] = traits.duplicate()
	d["prowess"] = prowess.duplicate()
	# Every slot the body has, the empty ones as "": a save from before legs and feet were items (version 18 or
	# older) has no "legs" key, and so gets the basic pair when loaded (see from_dict).
	var worn := {}
	for slot in gear_slots():
		worn[slot] = gear(slot)
	for slot in equipment:
		worn[slot] = gear(slot)  # the right hand of a beast, which has no slots to change
	d["equipment"] = worn
	d["armor_wear"] = armor_wear.duplicate()  # step 20a-1 (save version 41)
	d["bag"] = bag.map(func(e): return {"id": str(e["id"]), "lost": int(e.get("lost", 0))})  # step 23h-1 (save version 46)
	if pet != null:
		d["pet"] = pet.to_dict()  # step 43a (save version 69)
	if second_pet != null:
		d["second_pet"] = second_pet.to_dict()  # step 43d (save version 75)
	if raised:
		d["raised"] = true
	if not trappings.is_empty():
		d["trappings"] = trappings.duplicate()  # step 43b (save version 71)
	return d


## The fields each slot was saved under before the seven slots (version 17 or older).
const OLD_GEAR_FIELDS := {"right_hand": "weapon_id", "chest": "body_id", "head": "head_id", "left_hand": "shield_id"}


## Rebuilds a saved combatant. Returns null if the class or the weapon no longer exist.
## (Ids from saves older than version 6 were already translated by SaveSystem.read.)
static func from_dict(d: Dictionary) -> Combatant:
	var m := Combatant.new()
	for field in SAVE_FIELDS:
		if not d.has(field):
			continue
		# JSON returns every number as a float: convert to the field's type.
		match typeof(m.get(field)):
			TYPE_INT:
				m.set(field, int(d[field]))
			TYPE_FLOAT:
				m.set(field, float(d[field]))
			_:
				m.set(field, str(d[field]))
	m.hair_color = Color.from_string(str(d.get("hair_color", "")), m.hair_color)
	var rolls = d.get("level_rolls", {})
	if rolls is Dictionary:
		for key in rolls:
			m.level_rolls[str(key)] = int(rolls[key])
	# Gear: the "equipment" dictionary (version 18 on) or the four old fields, which go into their slots;
	# older saves leave the accessory empty (and get their basic legs and feet below).
	var saved_gear = d.get("equipment", null)
	if saved_gear is Dictionary:
		for slot in saved_gear:
			m.set_gear(str(slot), str(saved_gear[slot]))
	else:
		for slot in OLD_GEAR_FIELDS:
			m.set_gear(slot, str(d.get(OLD_GEAR_FIELDS[slot], "")))
	# Step 20a-1 (version 41): each piece's lost armor points; older saves' pieces are whole.
	var saved_wear = d.get("armor_wear", {})
	if saved_wear is Dictionary:
		for slot in saved_wear:
			m.set_wear(str(slot), int(saved_wear[slot]))
	# Step 23h-1 (version 46): the bag; older saves' is empty. Items that no longer exist are dropped.
	var saved_bag = d.get("bag", [])
	if saved_bag is Array:
		for e in saved_bag:
			if e is Dictionary and GameData.item_slot(str(e.get("id", ""))) != "":
				m.bag.append({"id": str(e["id"]), "lost": int(e.get("lost", 0))})
	# Before step 12a (save version 20 or older) everyone had a class ("class_id"): the company's three become a
	# background below; the others (escort allies) are kits of the same name.
	if not d.has("kit_id") and d.has("class_id"):
		m.kit_id = str(d["class_id"])
	var old_kit := m.kit_id  # the gear and Resolve fixes below read the class's defaults
	if m.kit_id != "" and not GameData.KITS.has(m.kit_id):
		return null
	m.background_id = str(GameData.OLD_BACKGROUNDS.get(m.background_id, m.background_id))  # step 22b (version 32)
	if m.background_id != "" and not GameData.BACKGROUNDS.has(m.background_id):
		return null
	if not d.has("background_id"):
		if GameData.OLD_CLASS_BACKGROUNDS.has(m.kit_id):
			m.background_id = str(GameData.OLD_CLASS_BACKGROUNDS[m.kit_id])
			m.kit_id = ""
		else:
			m.background_id = str(GameData.KITS.get(m.kit_id, {}).get("background", ""))
	if (m.kit_id == "" and m.background_id == "") or not GameData.WEAPONS.has(m.gear("right_hand")):
		return null
	if d.has("pet") and not Pets.is_kind(m.kit_id):
		m.pet = Pets.from_dict(d["pet"])  # step 43a (version 69)
	if d.has("second_pet") and not Pets.is_kind(m.kit_id):
		m.second_pet = Pets.from_dict(d["second_pet"])  # step 43d (version 75)
	m.raised = d.get("raised") == true and Pets.is_kind(m.kit_id)
	# Saves without a race (version 4 or older) or with a race that no longer exists: human.
	if not GameData.RACES.has(m.race_id):
		m.race_id = "human"
	# Saves without a sex (version 8 or older): men, as they were drawn; a look that stays the same
	# every time the save loads.
	if m.sex != "female":
		m.sex = "male"
	if m.hair_look < 0:
		m.hair_look = absi(hash(m.display_name)) % 64
	# Traits (version 22 on). Older saves roll them now, on dice seeded by the name, so they come out the same each
	# time the save loads: the race's and two common ones, their "stats" added to the sheet.
	var saved_traits = d.get("traits", null)
	if saved_traits is Array:
		var hp_before := m.hp
		var was_full := m.hp >= m.max_hp
		var gone := 0
		for id in saved_traits:
			var tid := str(id)
			if GameData.OLD_TRAITS.has(tid):  # step 22a (save version 31): the old traits become the new ones
				var undo: Dictionary = GameData.OLD_TRAIT_STATS.get(tid, {})
				for stat in undo:
					m._change_stat(stat, -int(undo[stat]))
				tid = str(GameData.OLD_TRAITS[tid])
				if tid == "":
					gone += 1
					continue
				if not m.traits.has(tid):
					m.give_traits([tid])
				continue
			if GameData.TRAITS.has(tid) and not m.traits.has(tid):
				m.traits.append(tid)
		m.drop_clashing_traits()  # rolled before some traits came to exclude each other
		if gone > 0:  # a trait that went for good: another common one, on dice seeded by the name
			var dice := RandomNumberGenerator.new()
			dice.seed = hash([m.display_name, "traits", "22a"])
			m.give_traits(GameData.extra_common_traits(m.traits, gone, dice))
		m.hp = m.max_hp if was_full else clampi(hp_before, 0, m.max_hp)
	else:
		var dice := RandomNumberGenerator.new()
		dice.seed = hash([m.display_name, "traits"])
		var r := GameData.race(m.race_id)
		var common: bool = bool(r.get("named", true)) and not r.get("fixed_traits", []).has("undead")
		var hp_before := m.hp
		var was_full := m.hp >= m.max_hp
		m.give_traits(GameData.roll_traits(m.race_id, dice, common))
		m.hp = m.max_hp if was_full else clampi(hp_before, 0, m.max_hp)  # a wound stays a wound
	# Prowess (version 23 on). Older saves of the company roll it now, seeded by the name like the traits; a level
	# up already rolled keeps its numbers.
	var saved_prowess = d.get("prowess", null)
	if saved_prowess is Dictionary:
		for stat in saved_prowess:
			if GameData.PROWESS_RISE.has(str(stat)):
				m.prowess[str(stat)] = clampi(int(saved_prowess[stat]), 1, 3)
	elif m.kit_id == "" and m.background_id != "":
		var gifts := RandomNumberGenerator.new()
		gifts.seed = hash([m.display_name, "prowess"])
		m.prowess = GameData.roll_prowess(m.background_id, gifts)
	var old_gear: bool = not saved_gear is Dictionary
	# Version 1 saves had no armor/helmet: put on the class's default gear
	# and give initiative back the weight it takes (the old initiative was already discounted).
	if old_gear and not d.has("body_id") and not d.has("head_id"):
		var c: Dictionary = GameData.KITS.get(old_kit, {})
		m.set_gear("chest", c.get("chest", ""))
		m.set_gear("head", c.get("head", ""))
		for slot in ["chest", "head"]:  # the weight items had then (step 19b keeps it in OLD_GEAR_WEIGHT)
			m.initiative += int(GameData.OLD_GEAR_WEIGHT.get(m.gear(slot), 0))
	# Only items that exist, in their own slot, on a body that has it (the weapon stays whatever the body).
	for slot in m.equipment.keys():
		var id := m.gear(slot)
		if slot == "left_hand" and GameData.fits_left_hand(id) and m.has_slot(slot):
			continue  # step 18d: a second weapon (Game.apply_save_dict puts it in the stash if they cannot use it any more)
		if GameData.item_slot(id) != slot or (slot != "right_hand" and not m.has_slot(slot)):
			m.set_gear(slot, "")
	if m.is_two_handed():
		m.set_gear("left_hand", "")
	# Saves from before legs and feet were items (version 18 or older): everyone was drawn in their race's
	# trousers and boots, so they put them on now (weightless, no armor: no stat moves).
	if not (saved_gear is Dictionary and (saved_gear.has("legs") or saved_gear.has("feet") or saved_gear.has("hooves"))):
		m.put_on_basic_pair()
	# Saves without shields (version 3 or older): those of a class with a shield get theirs,
	# and base initiative goes up by its weight (the battle one stays as before).
	if old_gear and not d.has("shield_id"):
		var class_shield: String = GameData.KITS.get(old_kit, {}).get("left_hand", "")
		if class_shield != "" and not m.is_two_handed():
			m.set_gear("left_hand", class_shield)
			m.initiative += int(GameData.OLD_GEAR_WEIGHT.get(class_shield, 0))
	# Skills: only known ids, no repeats. Saves before version 24 call them "talents" and "talent_points"; saves
	# without any (version 3 or older) get 1 point per level already gained, to choose now.
	var saved_skills = d.get("skills", d.get("talents", []))
	var refunded := 0
	if saved_skills is Array:
		for old_id in saved_skills:
			var id := str(GameData.RENAMED_SKILLS.get(str(old_id), str(old_id)))  # step 35b: Not yet touched is Rhythm now
			if GameData.SKILLS.has(str(id)) and not m.skills.has(str(id)):
				m.skills.append(str(id))
			elif GameData.RETIRED_SKILLS.has(str(id)) or (m.kit_id == "" and int(d.get("skill_tree", 1)) < GameData.SKILL_TREE_VERSION):
				# A technique of step 12f, whose action came to the gear (17a), or a skill of an older tree that is gone
				# (18b): its point comes back.
				refunded += 1
	if d.has("talent_points") and not d.has("skill_points"):
		m.skill_points = int(d["talent_points"])
	elif not d.has("skill_points"):
		m.skill_points = maxi(0, m.level - 1 - m.skills.size())
	m.skill_points = maxi(0, m.skill_points) + refunded
	m.mood = clampi(m.mood, 0, Mood.MAX)  # saves before version 25 have none: Mood.START
	# Skill pool (version 24 on). Older saves of the company draw one now, seeded by the name, holding every skill
	# they already learned (a skill of another background or race they could learn before stays theirs).
	var saved_pool = d.get("skill_pool", null)
	if saved_pool is Array:
		for old_id in saved_pool:
			var id := str(GameData.RENAMED_SKILLS.get(str(old_id), str(old_id)))
			if GameData.SKILLS.has(str(id)) and not m.skill_pool.has(str(id)):
				m.skill_pool.append(str(id))
	elif m.kit_id == "" and m.background_id != "":
		var pool_dice := RandomNumberGenerator.new()
		pool_dice.seed = hash([m.display_name, "skill_pool"])
		m.roll_skill_pool(pool_dice)
	for id in m.skills:
		if not m.skill_pool.is_empty() and not m.skill_pool.has(id):
			m.skill_pool.append(id)
	if m.kit_id == "" and not m.skill_pool.is_empty() and m.branch_open("handling"):  # step 43d: the hunters and trappers of older saves learn it too
		var handling := GameData.branch_skills("handling").filter(func(id): return not m.skill_pool.has(id))
		if not handling.is_empty():
			m.skill_pool = GameData.SKILLS.keys().filter(func(id): return m.skill_pool.has(id) or handling.has(id))
	# Saves without Resolve (version 2 or older): use the class value.
	if not d.has("resolve"):
		m.resolve = GameData.kit_stat_mid(old_kit, "resolve", 40)
	# Saves without Endurance (version 28 or older, step 19a): rolled now, on dice seeded by the name, so it comes out
	# the same each time the save loads; a level up already rolled gets its Endurance roll too.
	if not d.has("endurance"):
		var stamina := RandomNumberGenerator.new()
		stamina.seed = hash([m.display_name, "endurance"])
		m.roll_endurance(stamina)
		if not m.level_rolls.is_empty() and not m.level_rolls.has("endurance"):
			var span := m.rise_range("endurance")
			m.level_rolls["endurance"] = stamina.randi_range(span.x, span.y)
	# Practice (step 22c, save version 33). Older saves start with none; a level up already rolled gets its lessons from
	# the life before, on dice seeded by the name, the same each time the save loads.
	for field in ["practice", "practice_deeds"]:
		var saved = d.get(field, {})
		if saved is Dictionary:
			for stat in saved:
				if GameData.PRACTICE_WORTH.has(str(stat)):
					m.get(field)[str(stat)] = maxf(0.0, float(saved[stat])) if field == "practice" else maxi(0, int(saved[stat]))
	var saved_lessons = d.get("level_lessons", [])
	if saved_lessons is Array:
		for stat in saved_lessons:
			if GameData.PRACTICE_WORTH.has(str(stat)) and not m.level_lessons.has(str(stat)):
				m.level_lessons.append(str(stat))
	if m.level_ups > 0 and not m.level_rolls.is_empty() and m.level_lessons.size() != GameData.LEVEL_UP_LESSONS:
		var past := RandomNumberGenerator.new()
		past.seed = hash([m.display_name, "lessons", m.level])
		m.level_lessons = []
		while m.level_lessons.size() < GameData.LEVEL_UP_LESSONS:
			m.level_lessons.append(m._past_lesson(past, m.level_lessons))
	# Step 20d: lasting injuries, their penalty already in the saved stats (older saves have none).
	var saved_scars = d.get("scars", [])
	if saved_scars is Array:
		for id in saved_scars:
			if GameData.LASTING_INJURIES.has(str(id)) and not m.scars.has(str(id)):
				m.scars.append(str(id))
	# Injuries: the penalty is already in the saved stats; here only the list is kept.
	var saved_injuries = d.get("injuries", [])
	if saved_injuries is Array:
		for inj in saved_injuries:
			if inj is Dictionary and GameData.INJURY_STATS.has(str(inj.get("stat", ""))):
				m.injuries.append({
					"id": str(inj.get("id", "")),
					"stat": str(inj["stat"]),
					"amount": int(inj.get("amount", 0)),
					"days_left": float(inj.get("days_left", 1.0)),
					"treated": bool(inj.get("treated", false)),  # step 20e, save version 44
				})
	# Step 18a (save version 30): a company member whose skills were learned on an older tree (no "skill_tree", or a
	# lower one) gets every point back and draws a new pool of whole branches, on dice seeded by the name.
	if m.kit_id == "" and m.background_id != "" and int(d.get("skill_tree", 1)) < GameData.SKILL_TREE_VERSION:
		var tree_dice := RandomNumberGenerator.new()
		tree_dice.seed = hash([m.display_name, "skill_tree", GameData.SKILL_TREE_VERSION])
		for id in saved_skills if saved_skills is Array else []:  # step 18f: what a skill gave the sheet then and no longer gives
			var old: Array = GameData.OLD_SKILL_STATS.get(id, [])
			if not old.is_empty() and int(d.get("skill_tree", 1)) < int(old[0]):
				for stat in old[1]:
					m._change_stat(stat, -int(old[1][stat]))
		m.reset_skills(tree_dice)
	return m
