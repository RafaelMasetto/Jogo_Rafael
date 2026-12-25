class_name Kalinov
extends RefCounted
## Step 46d (docs/chudo_yudo.md): the Chudo-Yudo in a campaign. In dark times, for a company strong enough, a rumour goes round of a bridge nobody crosses by night; the
## elder of the village beside it asks for help; then three nights at that bridge, six heads, nine and twelve (BattleBridge), a day between them. A night lost, or
## one on which nobody stands there, burns the village, and the same heads come again; three lost and there is nothing left to defend. The first one beaten is the
## tale, and leaves what there is one of; its kin come after some months, as hard, and leave what can be won again.
## The state is Game.kalinov, plain numbers and words, so it goes into a save as it is.

## Who is spoken to at all: so many fit to fight, of such a level on average.
const FIT := 12
const LEVEL := 8.0
## How long it waits for somebody to come; how many days until another turns up; how far a village may lie from its bridge (tiles).
const WAITS := 30
const KIN_COMES := Vector2i(60, 90)
const FAR := 14
## The night: from this hour to that; it is missed once the second has gone by. Whoever says yes after noon has until the next one.
const DUSK := 18
const DAWN := 5
const NOON := 12
## How near the bridge the company must be, in tiles.
const NEAR := 2.2
## What it earns: Glory for a night and for the whole; the village's standing and its house's; that of every settlement of the East. What not standing there costs.
const NIGHT_GLORY := 8
const GLORY := 60
const STANDING_NIGHT := 6
const STANDING := 40
const STANDING_HOUSE := 12
const STANDING_EAST := 8
const STANDING_REFUSED := -15
const STANDING_MISSED := -20
## What every one of them leaves, and what only the first does: the finger (Gifts.KIT) and one of these.
const LEAVES := {"chudo_hide": 2, "chudo_tooth": 4, "fire_gland": 2}
const FINGER := "fiery_finger"
const TREASURES := ["kladenets", "bogatyrs_mace", "coat_of_twelve_necks"]
const EAST := 3


## What has just befallen, for a hint on the map (WorldMap takes it).
static var said := ""


static func state() -> Dictionary:
	return Game.kalinov


static func stage() -> String:
	return str(state().get("stage", ""))


static func village() -> Town:
	return Events._town_by_id(int(state().get("town", -1))) if Game.world != null and stage() != "" else null


static func bridge_cell() -> Vector2i:
	return Vector2i(int(state().get("x", -1)), int(state().get("y", -1)))


static func bridge_pos() -> Vector2:
	return Game.world.cell_center(bridge_cell())


## Has one been beaten already?
static func kin() -> bool:
	return int(state().get("beaten", 0)) > 0


static func fit() -> Array:
	return Game.company.filter(func(m): return m.hp * 2 >= m.max_hp)


static func strong_enough() -> bool:
	var able := fit()
	if able.size() < FIT:
		return false
	var levels := 0
	for m in able:
		levels += m.level
	return float(levels) / able.size() >= LEVEL


# ------------------------------------------------------------------ time

static func is_night(hour: int) -> bool:
	return hour >= DUSK or hour < DAWN


## The night a moment belongs to, by the day it began on.
static func night_of(time_days: float) -> int:
	return floori(time_days - NOON / 24.0)


## Is it now the night they come?
static func tonight() -> bool:
	return stage() == "nights" and is_night(Game.hour()) and night_of(Game.time_days) == int(state().get("tonight", -1))


static func at_bridge() -> bool:
	return Game.world.player_pos.distance_to(bridge_pos()) <= NEAR * WorldState.TILE


## Called as time passes on the map.
static func pass_time() -> void:
	if Game.world == null or Game.game_over or Game.company.is_empty():
		return
	match stage():
		"":
			if Game.day() >= int(state().get("next", 0)) and WorldState.stage(Game.time_days, Game.glory) >= 2 and strong_enough():
				begin()
		"rumour", "word":
			if village() == null:
				_end()
			elif Game.day() - int(state().get("since", 0)) >= WAITS:
				_gone(village(), Loc.t("Nobody stood on the bridge by %s. It came over on the third night, and the village is burned."))
		"nights":
			var night := int(state()["tonight"])
			if village() == null:
				_end()
			elif Game.time_days >= night + 1 + DAWN / 24.0:
				Game.change_reputation(village(), STANDING_MISSED, 0, "kalinov_missed")
				lose_night(Loc.t("Nobody stood on the bridge by %s last night, and it came over."))
			elif night_of(Game.time_days) == night and Game.hour() >= DUSK - 3 and int(state().get("warned", -1)) != night and not at_bridge():
				state()["warned"] = night
				said = Loc.t("The sun is going down. The bridge by %s: %s. It comes when it is dark.") % [village().display_name, Game.direction_text(Game.world.player_pos, bridge_pos())]
				Game.add_log("[color=#e0b060]%s[/color]" % said)


## One turns up: at the bridge nearest to a village of the East, not the last one's; in a land without, at any village's.
static func begin() -> bool:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([Game.rng.seed, "kalinov", int(state().get("beaten", 0)), int(state().get("came", 0))])
	var at := pick_place(Game.world, int(state().get("last", -1)), dice)
	if at.is_empty():
		return false
	state().merge({"stage": "rumour", "town": at[0].id, "x": at[1].x, "y": at[1].y, "since": Game.day(), "night": 1, "lost": 0,
		"came": int(state().get("came", 0)) + 1}, true)
	return true


## [the village, the bridge's tile], or [].
static func pick_place(w: WorldState, last: int, dice: RandomNumberGenerator) -> Array:
	var found: Array = []
	for t in w.towns:
		if t.kind != "village" or t.is_sacked(Game.day()):
			continue
		var best := Vector2i(-1, -1)
		var near := FAR + 1
		for c in w.bridges:
			var d := maxi(absi(c.x - t.cell.x), absi(c.y - t.cell.y))
			if d < near or d == near and c < best:
				near = d
				best = c
		if near <= FAR and near > 0:
			found.append([t, best, near])
	for keep in [func(f): return f[0].region == EAST and f[0].id != last, func(f): return f[0].id != last]:
		if found.any(keep):
			found = found.filter(keep)
			break
	found.sort_custom(func(a, b): return [a[2], a[0].id] < [b[2], b[0].id])
	return [] if found.is_empty() else found[dice.randi() % mini(3, found.size())].slice(0, 2)


# ------------------------------------------------------------------ the events (Events, "needs" "kalinov" and the "kalinov" effect)

static func holds(want: String, town: Town) -> bool:
	var here := town != null and town == village()
	match want:
		"rumour":
			return stage() == "rumour" and not kin() and not here
		"rumour_again":
			return stage() == "rumour" and kin() and not here
		"elder":
			return stage() in ["rumour", "word"] and here and strong_enough() and not kin()
		"elder_again":
			return stage() in ["rumour", "word"] and here and strong_enough() and kin()
		"elder_weak":
			return stage() in ["rumour", "word"] and here and not strong_enough()
		"night_1", "night_2", "night_3":
			return tonight() and int(state()["night"]) == int(want.get_slice("_", 1)) and at_bridge()
		"morning":
			return stage() == "won"
	return false


## The words its events may say: {village}, {way} to the bridge, {when} it comes, {heads} of the next night, and what the elder asks for.
static func words() -> Dictionary:
	if stage() == "" or village() == null:
		return {}
	return {"village": village().display_name, "way": Game.direction_text(Game.world.player_pos, bridge_pos()),
		"when": Loc.t("tonight") if first_night() == Game.day() else Loc.t("tomorrow night"), "least": FIT, "least_level": int(LEVEL)}


## The night they would come for, if the company said yes now.
static func first_night() -> int:
	return Game.day() if Game.hour() < NOON else Game.day() + 1


static func effect(what: String, result: Dictionary) -> void:
	var lines: Array = result["lines"]
	match what:
		"heard":
			state()["stage"] = "word"
			lines.append(Loc.t("Marked on the map: %s") % Loc.t("the bridge by %s") % village().display_name)
			Game.add_log("[color=#e0b060]%s[/color]" % (Loc.t("The burning bridge by %s: %s. They will wait for help until day %d.") % [
				village().display_name, Game.direction_text(Game.world.player_pos, bridge_pos()), int(state()["since"]) + WAITS]))
			result["reveal"] = {"pos": bridge_pos(), "what": Loc.t("the bridge by %s") % village().display_name}
		"accept":
			state()["stage"] = "nights"
			state()["tonight"] = first_night()
			lines.append(Loc.t("Three nights at the bridge, %s: be there from %d:00.") % [Game.direction_text(Game.world.player_pos, bridge_pos()), DUSK])
			Game.add_log("[color=#e0b060]%s[/color]" % journal())
		"refuse":
			Game.change_reputation(village(), STANDING_REFUSED, 0, "kalinov_missed")
			lines.append(Loc.t("Reputation with %s: %+d") % [village().display_name, STANDING_REFUSED])
			_gone(village(), Loc.t("Nobody stood on the bridge by %s. It came over on the third night, and the village is burned."))
		"fight":
			result["fight"] = {"chudo": true}
			lines.append(Loc.t("A fight!"))
		"leave":
			Game.change_reputation(village(), STANDING_MISSED, 0, "kalinov_missed")
			lines.append(Loc.t("Reputation with %s: %+d") % [village().display_name, STANDING_MISSED])
			lose_night(Loc.t("The company left the bridge by %s, and it came over."))
		_:
			if TREASURES.has(what) and stage() == "won":
				Game.stash.append(what)
				Game.mark_unique_found(what)
				lines.append(Loc.t("To the stash: %s") % GameData.item_name(what))
				_end()


# ------------------------------------------------------------------ the nights

static func start_battle() -> void:
	var kits: Array = []
	for kit in BattleBridge.NIGHTS[int(state()["night"])]:
		for i in int(BattleBridge.NIGHTS[int(state()["night"])][kit]):
			kits.append(kit)
	Game.pending_battle = {
		"party_id": -1, "lair_id": -1, "event": true, "faction": "", "party_name": Loc.t("the Chudo-Yudo"), "enemies": kits, "tier": GameData.MAX_TIER,
		"terrain": "kalinov", "climate": Game.world.battle_climate(bridge_pos()), "loot": 0, "battle_seed": Game.rng.randi(),
		"chudo": int(state()["night"]), "finger": Game.has_kit(FINGER),
	}


## Game.finish_battle, once the dead are counted. The night lasts until six in the morning, held or lost: whoever came through it rests by the hut until then.
static func after_battle(won: bool) -> void:
	if stage() != "nights":
		return
	var dawn := int(state()["tonight"]) + 1 + (DAWN + 1) / 24.0
	_settle(won)
	if dawn > Game.time_days:
		Game.advance_time(dawn - Game.time_days, true)


static func _settle(won: bool) -> void:
	if not won:
		lose_night(Loc.t("It crossed the bridge by %s."))
		return
	var which := int(state()["night"])
	var then := BattleBridge.after_night(which, int(state()["lost"]), true)
	Game.add_glory(NIGHT_GLORY)
	if str(then["over"]) != "won":
		Game.change_reputation(village(), STANDING_NIGHT, 0, "kalinov_night")
		state()["night"] = then["night"]
		state()["tonight"] = int(state()["tonight"]) + 1
		Game.add_log("[color=#e0b060]%s[/color]" % (Loc.t("A night held at the bridge by %s. Tomorrow night it comes with %d heads.") % [village().display_name, heads(int(then["night"]))]))
		return
	Game.add_glory(GLORY)
	Game.change_reputation(village(), STANDING, STANDING_HOUSE, "kalinov_won")
	for t in Game.world.towns:
		if t.region == EAST and t != village():
			Game.change_reputation(t, STANDING_EAST, 0, "kalinov_told")
	Game.gain_goods(LEAVES)
	Game.add_log("[color=#e0b060]%s[/color]" % (Loc.t("The Chudo-Yudo is dead under the bridge by %s. They will talk of it in the East as long as anybody talks. Cut from it: %s.") % [
		village().display_name, Goods.haul_text(LEAVES)]))
	var first := not kin()
	state()["beaten"] = int(state().get("beaten", 0)) + 1
	if first:
		if not Game.has_kit(FINGER):
			Game.kit.append(FINGER)
		Game.add_log("[color=#e0b060]%s[/color]" % (Loc.t("In a pail, still burning: %s.") % Gifts.kit_name(FINGER)))
		state()["stage"] = "won"  # the morning after: one thing out of it (kalinov_morning)
	else:
		_end()


static func lose_night(why: String) -> void:
	var t := village()
	var then := BattleBridge.after_night(int(state()["night"]), int(state()["lost"]), false)
	if str(then["over"]) == "gone":
		_gone(t, why + " " + Loc.t("There is nothing left there to defend."))
		return
	Game.burn_town(t)
	said = why % t.display_name
	state()["lost"] = then["lost"]
	state()["tonight"] = maxi(int(state()["tonight"]) + 1, night_of(Game.time_days + 0.5))
	Game.add_log("[color=#ff8a70]%s[/color]" % ((why % t.display_name) + " " + Loc.t("The village burns. Tomorrow night it comes again, with %d heads. Nights lost: %d of %d.") % [
		heads(int(then["night"])), int(then["lost"]), BattleBridge.NIGHTS_TO_LOSE]))


## It has had what it came for, and is gone.
static func _gone(t: Town, why: String) -> void:
	Game.burn_town(t)
	said = why % t.display_name
	Game.add_log("[color=#ff8a70]%s[/color]" % said)
	_end()


## Quiet again, for some months.
static func _end() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = hash([Game.rng.seed, "kalinov_next", int(state().get("came", 0))])
	Game.kalinov = {"stage": "", "beaten": int(state().get("beaten", 0)), "came": int(state().get("came", 0)), "last": int(state().get("town", -1)),
		"next": Game.day() + dice.randi_range(KIN_COMES.x, KIN_COMES.y)}


static func heads(night: int) -> int:
	var n := 0
	for kit in BattleBridge.NIGHTS[clampi(night, 1, 3)]:
		if kit != "chudo_hand":
			n += int(BattleBridge.NIGHTS[clampi(night, 1, 3)][kit])
	return n


# ------------------------------------------------------------------ what the player is shown

## Is there something at the bridge to mark on the map?
static func marked() -> bool:
	return Game.world != null and stage() in ["word", "nights"] and village() != null


## One line for the journal and the map's tooltip ("" for nothing).
static func journal() -> String:
	if not marked():
		return ""
	if stage() == "word":
		return Loc.t("The burning bridge by %s. The elder there asks for at least %d fit to fight, of level %d on average (you have %d). They will wait until day %d.") % [
			village().display_name, FIT, int(LEVEL), fit().size(), int(state()["since"]) + WAITS]
	var night := int(state()["tonight"])
	return Loc.t("The bridge by %s, %s: night %d of 3, %d heads. Be there on day %d from %d:00. Nights lost: %d of %d.") % [village().display_name,
		Game.direction_text(Game.world.player_pos, bridge_pos()), int(state()["night"]), heads(int(state()["night"])), night, DUSK, int(state()["lost"]), BattleBridge.NIGHTS_TO_LOSE]


## --kalinov=STAGE: one is there already, as far as "word", "nights" (the evening before, at the bridge; "nights2" and "nights3" the later ones) or "won".
static func stage_it(what: String) -> void:
	if not begin():
		return
	state()["stage"] = what if what in ["word", "won"] else "nights"
	if what.begins_with("nights"):
		state()["night"] = clampi(int(what.trim_prefix("nights")), 1, 3)
		Game.time_days = Game.day() + 17.8 / 24.0
		state()["tonight"] = Game.day()
	Game.world.player_pos = bridge_pos()


# ------------------------------------------------------------------ saves

## The state of a save; whatever makes no sense is quiet again.
static func clean(d, w: WorldState) -> Dictionary:
	var out := {}
	if not d is Dictionary:
		return out
	for key in ["town", "x", "y", "since", "night", "lost", "tonight", "warned", "beaten", "came", "last", "next"]:
		if d.has(key):
			out[key] = int(d[key])
	var s := str(d.get("stage", ""))
	var whole: bool = ["town", "x", "y", "since", "night", "lost"].all(func(k): return out.has(k)) and (s != "nights" or out.has("tonight"))
	if s in ["rumour", "word", "nights", "won"] and whole and w != null and w.towns.any(func(t): return t.id == out["town"]) and int(out["night"]) in [1, 2, 3]:
		out["stage"] = s
	return out
