class_name Flasks
extends RefCounted
## Step 42c (docs/facilities.md): what the alchemist's flasks do in battle. One is carried in the usable-item slot, gives its action (GameData.ACTIONS, "flask"),
## and is gone once used; another may come out of the bag. Whoever the AI plays leaves them alone: they are bought to be used on purpose.

const POTS := ["throw_smoke", "throw_fire"]


## The one "u" carried is used up.
static func spend(u: BattleUnit) -> void:
	u.data.set_gear("usable", "")
	if u.picked != "" and not u.data.action_ids().has(u.picked):
		u.picked = ""


## The tiles a pot can be thrown at: in sight, no farther than POT_RANGE, its own too.
static func pot_cells(b: Battle, u: BattleUnit) -> Array:
	var out: Array = []
	for y in range(-GameData.POT_RANGE, GameData.POT_RANGE + 1):
		var w := GameData.POT_RANGE - absi(y)
		for x in range(-w, w + 1):
			var c := u.cell + Vector2i(x, y)
			if b.grid.in_bounds(c) and b.grid.is_walkable(c) and (BattleGrid.manhattan(c, u.cell) <= 1 or b.grid.clear_line(u.cell, c)) and (not b.fog or b.sees(u, c)):
				out.append(c)
	return out


## Smoke over the tile and the four round it: nobody sees or shoots into it, out of it or through it but from the next tile, and whoever stands in it strikes nobody
## who walks away.
static func smoke(b: Battle, cell: Vector2i) -> void:
	for c in b.area_cells(cell):
		b.grid.smoke[c] = b.round_number + GameData.SMOKE_ROUNDS - 1
	changed(b)


## The smoke that has hung long enough is gone (each new round).
static func clear_smoke(b: Battle) -> void:
	var gone := b.grid.smoke.keys().filter(func(c): return int(b.grid.smoke[c]) < b.round_number)
	for c in gone:
		b.grid.smoke.erase(c)
	if not gone.is_empty():
		changed(b)


static func changed(b: Battle) -> void:
	b._views.clear()  # what each sees from where they stand is worked out anew
	b.grid.redraw_smoke()
	b.settle_fog()


## Fire where the pot breaks: whoever stands there is burnt, of either side, and the ground burns on.
static func fire(b: Battle, u: BattleUnit, cell: Vector2i) -> void:
	var cells := b.area_cells(cell)
	for o in b.units.duplicate():
		if cells.has(o.cell) and o.is_alive() and not o.buried and not o.data.is_object():
			burn(b, o, GameData.FIRE_DAMAGE, u)
	b.mech.lay_ground(cells, "fire", -1)
	if b.bridge != null:
		b.bridge.pot(cells, u)  # step 46b


## Burnt: Health whatever the armor, never the last; a beast tests its nerve.
static func burn(b: Battle, o: BattleUnit, span: Vector2i, by: BattleUnit = null) -> void:
	if GameData.item(o.data.gear("chest")).get("fire_slides", false):  # step 46d: the coat of twelve necks
		b.mech._float(o, Loc.t("The fire slides off!"), Color(0.75, 0.95, 0.6))
		return
	var lost := mini(b.rng.randi_range(span.x, span.y), o.data.hp - 1)
	if lost > 0:
		o.data.hp -= lost
		b.mech._float(o, "-%d" % lost, Color(1.0, 0.6, 0.25))
		b.mech._say(Loc.t("The fire burns %s: %d Health lost.") % [b.mech._name(o), lost])
		o.queue_redraw()
		if by != null and by.team != o.team:
			b._add_deed(by.data, "dealt", lost)
			if by.is_company():
				b._add_xp(by.data, lost * GameData.XP_PER_DAMAGE)
		b._add_deed(o.data, "taken", lost)
	if GameData.kit_race(o.data.kit_id) == "beast":
		b.morale_check(o, GameData.NERVE_BONUS)


## Whether the salts would do somebody good: asleep, reeling, blinded, frozen with dread, or tired.
static func wants_salts(b: Battle, o: BattleUnit) -> bool:
	return o.asleep or o.groggy or o.ap_penalty > 0 or o.blinded or o.frozen or (o.fatigue > 0 and not o.data.never_tires())


static func salts(b: Battle, o: BattleUnit) -> void:
	if b.camp != null and (o.asleep or o.groggy):
		b.camp.shake(o)
	o.ap_penalty = 0
	o.blinded = false
	o.frozen = false
	o.add_fatigue(-mini(GameData.SALTS_FATIGUE, o.fatigue))
	o.queue_redraw()


## Whether an oil would do anything on what "u" holds: a blade or a point, in the hand.
static func takes_oil(u: BattleUnit) -> bool:
	return ["right_hand", "left_hand"].any(func(slot): return GameData.WEAPONS.has(u.data.gear(slot)) and not bool(GameData.WEAPONS[u.data.gear(slot)].get("ranged", false)) \
		and not GameData.is_natural(u.data.gear(slot)) and ["cut", "pierce"].has(GameData.weapon_kind(u.data.gear(slot))))


## Why the flask cannot be used now ("" if it can).
static func block_reason(b: Battle, u: BattleUnit, id: String) -> String:
	match id:
		"oil_the_blade":
			return "" if takes_oil(u) else Loc.t("Only on a blade or a point held in the hand.")
		"throw_smoke", "throw_fire":
			return "" if not pot_cells(b, u).is_empty() else Loc.t("Nowhere in sight to throw it.")
		"break_the_salts":
			return "" if not b.ability_targets(u, id).is_empty() else Loc.t("Nobody here is asleep, reeling, blinded or tired.")
	return ""


## What a flask's action does.
static func text(id: String) -> String:
	match id:
		"oil_the_blade":
			return Loc.t("For the rest of the battle, whoever their blade or point wounds is poisoned: %d Health lost at the start of each of their next %d turns, never the last one. Nothing to the undead.") % [GameData.POISON_DAMAGE, GameData.OIL_TURNS]
		"throw_smoke":
			return Loc.t("Thrown up to %d tiles: smoke over a tile and the four round it, for %d rounds. Nobody sees or shoots into it, out of it or through it, but from the next tile; and whoever stands in it strikes nobody who walks away.") % [GameData.POT_RANGE, GameData.SMOKE_ROUNDS]
		"throw_fire":
			return Loc.t("Thrown up to %d tiles: everybody on a tile and the four round it, friend or enemy, loses %d to %d Health whatever their armor, never the last one, and beasts test their nerve. The ground burns until the end of the next round: %d to %d more for whoever ends a turn there.") % [
				GameData.POT_RANGE, GameData.FIRE_DAMAGE.x, GameData.FIRE_DAMAGE.y, GameData.FIRE_AFTER.x, GameData.FIRE_AFTER.y]
		"break_the_salts":
			return Loc.t("Under the nose of a friend next to them, or their own: awake at once, no longer reeling, blinded or frozen with dread, and %d fatigue less.") % GameData.SALTS_FATIGUE
	return ""


## A pot over a tile, before it is thrown.
static func tooltip(b: Battle, u: BattleUnit, id: String, cell: Vector2i) -> String:
	if not pot_cells(b, u).has(cell):
		return Loc.t("Out of reach: up to %d tiles, in sight.") % GameData.POT_RANGE
	var lines: Array = [GameData.action_name(id)]
	if id == "throw_fire":
		for o in b.units:
			if b.area_cells(cell).has(o.cell) and b.shown(o) and o.is_alive() and not o.data.is_object():
				lines.append((Loc.t("%s: %d-%d Health") if o.team != u.team else Loc.t("%s, of your own side: %d-%d Health")) % [o.data.display_name, GameData.FIRE_DAMAGE.x, GameData.FIRE_DAMAGE.y])
	else:
		lines.append(Loc.t("Smoke here, for %d rounds.") % GameData.SMOKE_ROUNDS)
	return "\n".join(lines)
