class_name Pit
extends RefCounted
## Step 42f (docs/facilities.md): the fighting pit: a bout for a wager, one fighter of the company against one of the pit's, or one of its animals against a beast. It is a
## battle like any other, in a small ring (Battle.bout, BattleGrid's "pit"), but the edges are blunted: nobody dies of it, nobody is injured or scarred. Whoever falls,
## loses their nerve or gives up has lost, and whoever fell gets up with 1 Health. Wounds and worn gear are real.
##
## The house's odds come from how the two would fare against each other (chance), and it keeps its share.

## Others step into the ring every so many days; a fighter goes in once a day.
const DAYS := 6
## The bouts laid out: how far the opponent's level is from the company's best; then those for the animals, against the best of theirs.
const PEOPLE := [-1, 0, 2]
const ANIMALS := [0, 1]
## The three wagers a pit takes, by the settlement's wealth.
const STAKES := [[10, 20, 30], [20, 40, 60], [30, 60, 120], [50, 100, 200]]
## What the house leaves of a fair wager, and the least and the most it pays for each gold.
const FAIR := 0.9
const PAYS := Vector2(0.1, 4.0)
## Below this share of their Health nobody is let in.
const FIT := 0.5
## The mood of whoever fought, and the Glory of a win: more for one the house did not believe in (paid UPSET for one or better).
const MOOD_WON := 5
const MOOD_LOST := -3
const GLORY := 1
const GLORY_UPSET := 3
const UPSET := 1.5
## Who fights there: people who fight hand to hand, from the level they are born at; the gear's grade goes up every GRADE_LEVELS levels.
const FIGHTERS := {"thug": 1, "militia": 1, "raider": 1, "caravan_guard": 1, "man_at_arms": 2, "bandit_brute": 3, "deserter": 4, "sworn_blade": 5}
const GRADE_LEVELS := 4
const BEASTS := ["war_dog", "bull_mastiff", "elkhound", "wolfhound", "steppe_sheepdog", "war_hog", "caracal", "mine_badger", "white_hound", "hunting_eagle", "coursers", "tame_wolf", "tame_boar"]
## The odds (chance): how much of the armor counts as Health, how sure the stronger is, and what the one who strikes first gains by it. Fitted with
## tools/pit_sim.tscn, thousands of bouts between AIs.
const ARMOR_WORTH := 0.9
const SURENESS := 2.4

enum Bet { LOW, MIDDLE, HIGH }

## The window's own: whom and how much the captain has picked, and what came of the last bout. Not saved.
static var picked: Combatant = null
static var bet := Bet.LOW
static var last_word := ""


# ------------------------------------------------------------------ who waits in the ring

static func refresh(t: Town, dice: RandomNumberGenerator, on_day: int) -> void:
	if on_day - t.pit_day < DAYS and not t.bouts.is_empty():
		return
	t.pit_day = on_day
	t.pit_fought = {}
	t.bouts = []
	var best: int = Game.company.reduce(func(most, m): return maxi(most, m.level), 1)
	for more in PEOPLE:
		t.bouts.append({"foe": fighter(maxi(1, best + more), dice), "animal": false, "done": ""})
	var tamest: int = Game.all_pets().reduce(func(most, p): return maxi(most, p.level), 1)
	for more in ANIMALS:
		t.bouts.append({"foe": beast(clampi(tamest + more, 1, Pets.MAX_LEVEL), dice), "animal": true, "done": ""})


## One of the pit's people, of any of the free peoples, at that level, armed as such a one would be.
static func fighter(level: int, dice: RandomNumberGenerator) -> Combatant:
	var kits: Array = FIGHTERS.keys().filter(func(k): return int(FIGHTERS[k]) <= level)
	kits = kits.slice(maxi(0, kits.size() - 5))
	var races := GameData.playable_races()
	var c := Combatant.create(str(kits[dice.randi() % kits.size()]), dice, false, str(races[dice.randi() % races.size()]))
	c.grow_to(level, GameData.kit_focus(c.kit_id, c.gear("right_hand")), dice)
	c.learn_as_kit(dice)
	c.gear_to_grade(mini(floori(level / float(GRADE_LEVELS)), GameData.GRADES.find("masterwork")), dice)
	if GameData.is_thrown(c.gear("left_hand")):
		c.set_gear("left_hand", "")  # nothing is thrown in the ring
	c.bag = []
	c.hp = c.max_hp
	return c


static func beast(level: int, dice: RandomNumberGenerator) -> Combatant:
	var c := Pets.make(BEASTS[dice.randi() % BEASTS.size()], dice)
	Pets.raise(c, level, dice)
	c.hp = c.max_hp
	return c


# ------------------------------------------------------------------ the odds

## How well "a" would do against "b" by itself: the blows it takes to bring them down, turned round (more is better).
static func force(a: Combatant, b: Combatant) -> float:
	var p := parts(a, b)
	return p[0] * p[1] * sqrt(p[2]) / maxf(1.0, b.hp + b.armor_left() * ARMOR_WORTH * p[3])


## [the chance of a blow, its damage, blows a turn, how much of the armor stands in its way].
static func parts(a: Combatant, b: Combatant) -> Array:
	var w := a.weapon()
	var ranged: bool = w["ranged"]
	var hit := clampf((int(w["hit_bonus"]) + a.skill_mod("hit") + a.skill_mod("ranged_hit" if ranged else "melee_hit") + (a.ranged_skill if ranged else a.melee_skill)
		- b.defense(ranged)) / 100.0, 0.05, 0.95)
	var dmg := a.weapon_damage()
	var blows := floorf(a.max_ap / float(maxi(1, a.attack_ap())))
	var through := a.armor_through()
	return [snappedf(hit, 0.001), (dmg.x + dmg.y) / 2.0, blows, snappedf((1.0 - through.x) / maxf(0.2, through.y), 0.001)]


## The house's guess, 0 to 1, that "ours" beats "foe".
static func chance(ours: Combatant, foe: Combatant) -> float:
	var x := log(maxf(0.0001, force(ours, foe)) / maxf(0.0001, force(foe, ours)))
	return clampf(1.0 / (1.0 + exp(-SURENESS * x)), 0.03, 0.97)


## What a win brings for "stake" gold, on top of the stake itself.
static func prize(ours: Combatant, foe: Combatant, stake: int) -> int:
	return maxi(1, roundi(stake * pays(ours, foe)))


static func pays(ours: Combatant, foe: Combatant) -> float:
	var p := chance(ours, foe)
	return clampf((1.0 - p) / p * FAIR, PAYS.x, PAYS.y)


## The house's opinion in words.
static func opinion(ours: Combatant, foe: Combatant) -> String:
	var p := chance(ours, foe)
	return Loc.t("a safe wager") if p >= 0.8 else Loc.t("the favourite") if p >= 0.6 else Loc.t("an even match") if p > 0.4 \
		else Loc.t("the underdog") if p > 0.2 else Loc.t("given no hope")


static func stake(t: Town, how: int) -> int:
	return int(STAKES[clampi(t.wealth, 0, STAKES.size() - 1)][clampi(how, 0, 2)])


# ------------------------------------------------------------------ going in

## Who leads this animal (null: it rests, or is none).
static func handler_of(animal: Combatant) -> Combatant:
	for m in Game.company:
		if m.pet == animal or m.second_pet == animal:
			return m
	return null


## Everybody who may be picked: the company's people, then the animals they lead.
static func ours() -> Array:
	return Game.company + Game.company.reduce(func(list, m): return list + m.animals(), [])


static func bouts_open(t: Town) -> Array:
	return t.bouts.filter(func(b): return b["done"] == "")


## Why "who" cannot go in for this bout ("" if they can; the gold aside).
static func block_reason(t: Town, b: Dictionary, who: Combatant) -> String:
	if b["done"] != "":
		return Loc.t("This bout has been fought.")
	if who == null:
		return Loc.t("Pick who goes in first.")
	if Pets.is_pet(who) != bool(b["animal"]):
		return Loc.t("A beast goes in against a beast only.") if b["animal"] else Loc.t("People go in against people only.")
	if Pets.is_monster(who.kit_id):
		return Loc.t("Nobody would stand round a ring with that in it.")
	var leads := handler_of(who)
	if b["animal"] and (leads == null or leads.hp <= 0):
		return Loc.t("Somebody has to lead it in.")
	if int(t.pit_fought.get(who.display_name, 0)) == Game.day():
		return Loc.t("%s has fought today: again tomorrow.") % who.display_name
	if who.hp < who.max_hp * FIT:
		return Loc.t("%s is too badly hurt: nobody is let in with less than half of their Health.") % who.display_name
	return ""


## Into the ring: bout "index", whoever was picked, for this wager. The battle opens; what comes of it is settled by finish.
static func start(t: Town, index: int, who: Combatant, how: int) -> bool:
	if not Game.pending_battle.is_empty() or not Facilities.has(t, "fighting_pit") or t.is_sacked(Game.day()) or index < 0 or index >= t.bouts.size():
		return false
	var b: Dictionary = t.bouts[index]
	var gold := stake(t, how)
	if block_reason(t, b, who) != "" or Game.gold < gold:
		return false
	var foe: Combatant = b["foe"]
	var led := handler_of(who) if b["animal"] else null
	var goes: Combatant = led if led != null else who
	var wins := prize(who, foe, gold)
	Game.autosave()  # if the game closes in the middle of it, it goes back to just before
	Game.gold -= gold
	t.pit_fought[who.display_name] = Game.day()
	Game.staying = Game.company.filter(func(m): return m != goes)
	Game.pending_battle = {
		"party_id": -1, "lair_id": -1, "faction": "", "party_name": foe.display_name, "enemies": [foe.kit_id], "tier": 0, "terrain": "pit",
		"climate": Game.world.battle_climate(Game.world.player_pos), "loot": 0, "battle_seed": Game.rng.randi(),
		"bout": {"foe": foe.to_dict(), "animal": 0 if led == null else 1 if led.pet == who else 2, "town": t.id, "index": index, "stake": gold, "prize": wins},
	}
	return true


## The bout is over (Game.finish_battle): the wager, the crowd's word, and the company goes on in the settlement.
static func finish(won: bool, promoted: Array) -> void:
	var bout: Dictionary = Game.pending_battle["bout"]
	var t: Town = Game.world.towns[int(bout["town"])]
	var fighter_name := ""
	for m in Game.going():
		var who: Combatant = m if int(bout["animal"]) == 0 else m.pet if int(bout["animal"]) == 1 else m.second_pet
		fighter_name = who.display_name
		Game._mood(m, MOOD_WON if won else MOOD_LOST, "" if won else "defeat")
	t.bouts[int(bout["index"])]["done"] = "won" if won else "lost"
	Game.staying = []
	var foe := str(Game.pending_battle["party_name"])
	if won:
		Game.gold += int(bout["stake"]) + int(bout["prize"])
		last_word = Loc.t("%s beat %s in the pit of %s: %d gold won.") % [fighter_name, foe, t.display_name, int(bout["prize"])]
		Game.add_glory(GLORY_UPSET if int(bout["prize"]) >= int(bout["stake"]) * UPSET else GLORY)
	else:
		last_word = Loc.t("%s lost to %s in the pit of %s, and the wager of %d gold with it.") % [fighter_name, foe, t.display_name, int(bout["stake"])]
	Game.add_log(last_word)
	for name in promoted:
		Game.add_log("[color=#e0b060]%s[/color]" % Loc.t("%s has reached a new level: open the Company [I] to choose what to improve.") % name)
	Game.pending_battle = {}
	Game.back_in_town = t.id
	Game.autosave()


# ------------------------------------------------------------------ saves

static func to_list(bouts: Array) -> Array:
	return bouts.map(func(b): return {"foe": b["foe"].to_dict(), "animal": b["animal"], "done": b["done"]})


static func from_list(list) -> Array:
	var out: Array = []
	if list is Array:
		for b in list:
			if not b is Dictionary or not b.get("foe") is Dictionary:
				continue
			var foe := foe_from(b["foe"])
			if foe != null:
				out.append({"foe": foe, "animal": b.get("animal") == true, "done": str(b.get("done", ""))})
	return out


static func foe_from(d: Dictionary) -> Combatant:
	return Pets.from_dict(d) if Pets.is_kind(str(d.get("kit_id", ""))) else Combatant.from_dict(d)


## {name: day}, from a save.
static func clean_fought(d) -> Dictionary:
	var out := {}
	if d is Dictionary:
		for name in d:
			out[str(name)] = int(d[name])
	return out
