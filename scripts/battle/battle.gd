class_name Battle
extends Node2D
## Runs a turn-based tactical battle: rounds, turns, actions and the end of combat.
##
## How it works:
## - Each round, everyone acts once, in Initiative order (highest first).
## - On their turn, a combatant gets 9 AP (action points).
##   Moving costs 2 AP per tile; attacking costs the weapon's value.
## - Hit chance = attacker's attack - target's defense + weapon bonus
##   (+10% for each ally surrounding the target in melee).
## - Damage = weapon damage - target's armor (minimum 1).
## - Zone of control: leaving a tile next to a melee enemy gives that enemy
##   a free attack; if it hits, the move stops there.
## - Line of sight: trees and rocks block arrows (and what reaches 2 tiles);
##   each combatant in the arrow's path takes 10% off the hit chance.
## - Morale: heavy blows and falling allies trigger Resolve checks. Whoever fails
##   becomes shaken and, failing again, flees to their own map edge.
## - Retreat: the company leaves the fight (adjacent enemies get a free attack).
## - Whoever falls may survive wounded (see GameData.SURVIVE_CHANCE and INJURIES).
## - A shield adds to defense; Shield Wall (ability) adds more until the next turn.
##   The war axe splits shields: the shield's defense does not count against it.
## - Skills change several rules (search for has_skill).
## - Allies (see Allies) fight on the company's side, driven by the AI: they count as the company's
##   side for every rule, but take no orders and earn no XP. The battle is lost when the company has
##   no one left fighting, whatever its allies do; allies still fighting then carry its fallen off.
##
## Two modes:
## - Campaign: comes from the world map (Game.pending_battle) with your real company;
##   the result (dead, wounded, loot, XP) goes back to the map.
## - Standalone: running this scene directly (F6 in the editor), with test armies.
## Debug options: see scripts/autoload/game.gd.

enum State { BUSY, PLAYER_INPUT, ENDED, PLACING }  # (PLACING: step 36e, before the first round of the company's own ambush)

## Where the board's view's top-left corner sits on the canvas; at least this, and centered in the room left of
## the side panel on a wider or taller canvas (see _layout()).
const BOARD_MIN_ORIGIN := Vector2(32, 84)
## Step 34-0 (the owner, 2026-12-19): the board is twice as wide and twice as tall as the old 12 by 8, for the late fights'
## many fighters. A camera shows it (see *The camera*): the whole board at half size, or close up at full size.
## Step 44b: this is the smallest board now; a battle of more than 32 has a larger one (BattleGrid.size_for): this battle's is map_size.
const MAP_W := 24
const MAP_H := 16
var map_size := Vector2i(MAP_W, MAP_H)
const NO_CELL := Vector2i(-1000, -1000)

## The standalone battle's company: backgrounds, as a new campaign would hire them.
const PLAYER_ARMY := ["free_lance", "border_veteran", "watchman", "castle_guard", "hunter"]
## Race of each member of PLAYER_ARMY (in the standalone battle, to see all of them in action).
const PLAYER_RACES := ["dwarf", "human", "centaur", "winged", "elf"]
const ENEMY_ARMY := ["raider", "raider", "raider", "raider_archer", "raider_archer", "raider_chief"]

var rng := RandomNumberGenerator.new()
var state := State.BUSY
var round_number := 0
var units: Array = []
var turn_queue: Array = []
var current: BattleUnit = null
var reachable: Dictionary = {}

var grid: BattleGrid
var board: Node2D
var entities: Node2D
## The fallen, lying where they fell: under the living (who walk over them), over the ground.
var corpses: Node2D
var effects: Node2D
## Drawn over the units: the odds over each enemy while Alt is held (see _draw_overlay).
var overlay: Node2D
var hud: BattleHUD
## The part of the canvas the board is seen through (see _layout()); the board is clipped to it.
var view_rect := Rect2(BOARD_MIN_ORIGIN, Vector2(768, 512))
## Holds the board and clips it to view_rect.
var board_clip: Control
## The camera (step 34-0): the board's scale (fit_zoom shows all of it, 1.0 is close up), the board point at the view's
## centre, and a heavy blow's shake on top.
var zoom := 1.0
var fit_zoom := 1.0
var cam_center := Vector2.ZERO
var shake_offset := Vector2.ZERO
var _cam_tween: Tween
## A right or middle drag moving the view: where it began, and whether it moved far enough to be a drag (a right click
## that did not move opens the sheet when let go).
var _drag_button := 0
var _drag_from := Vector2.ZERO
var _dragged := false
var _mouse_in_window := true
var _camera_set := false
var ai: BattleAI
## Step 38a: the shared mechanics of the monsters' kits (docs/monster_kits.md).
const Mechanics := preload("res://scripts/battle/battle_mechanics.gd")
var mech := Mechanics.new(self)
## The strength (tier) of the warband fought, for whoever its leaders summon.
var enemy_tier := 0

var autoplay := false
var campaign := false
var _outcome: int = GameData.Outcome.DEFEAT
## The player ordered a retreat (unlike a rout: that one is driven by morale).
var _retreating := false
var _player_start := 0
## Every combatant on each side that joined the fight: the company's own, its allies and the enemies.
var _player_roster: Array = []
var _ally_roster: Array = []
var _enemy_roster: Array = []
## Allies still fighting when the company had no one left: they carried its fallen off.
var _covered_by_allies := false
## The VIP (see vip_unit) fell.
var _vip_fallen := false
## Units that fled off the map edge (BattleUnit): they leave the fight alive.
var _escaped: Array = []
## Step 19e: how the fighters tired, by team (GameData.TEAM_*), for the balance runs' FATIGUE line: the turns taken
## by those who tire, how many began too tired for their plain blow, or exhausted, the summed share of the pool spent
## at the start of their turns (after the breath that comes back), the most spent, and the breaths caught.
var _fatigue_stats := {}
## XP earned in this battle by each company member (Combatant -> int).
var _xp := {}
## Each Combatant's deeds this battle, for the end window: {"dealt": damage dealt, "kills": n, "taken": damage taken}.
var _deeds := {}
## Step 22c: what each of the company did that practises a stat: Combatant -> {stat: times} (GameData.PRACTICE_WORTH).
var _practice := {}
## Step 18g: the gold of the company's Paid by the head, and the fallen whose gear is left twice as often (Light fingers):
## Combatant -> true.
var _bounty := 0
## Step 43d (Taming): whether the company has the catch-pole and its cage empty; the beast somebody noosed (its sheet, null: none), and who.
var cage_open := false
var caught: Combatant = null
var caught_by: Combatant = null
var _picked_over := {}

## A blow that takes at least this share of the target's full health is heavy: the target flashes and the board
## shakes a little.
const HEAVY_BLOW_SHARE := 0.3
## Names of who leveled up, of who survived wounded, and items left by the enemies.
var _promoted: Array = []
var _injured: Array = []
var _loot_items: Array = []

## Chance that each piece of a defeated enemy's gear goes to the company.
const ITEM_DROP_CHANCE := {"right_hand": 0.2, "chest": 0.1, "head": 0.1, "left_hand": 0.15, "legs": 0.1, "feet": 0.1, "hands": 0.1, "accessory": 0.25,
	"barding": 0.1, "hooves": 0.1}
## Alt held (or --hold-alt): each enemy's hit chance and damage over their head, and a red tint on the
## tiles the enemies can strike next turn.
var _alt_shown := false
## The unit whose portrait in the turn order is under the mouse (lit up on the board), or null.
var _queue_hover: BattleUnit = null
## The enemy Tab picked: shown as if hovered until the mouse moves; Enter attacks it.
var _key_target: BattleUnit = null
## Engine.time_scale when the battle began (--speed, or a test's): the animation speed multiplies it, and it
## comes back when the battle ends.
var _base_time_scale := 1.0
## The AI is playing the current turn (an enemy, an ally, a panicking man, or the company in --autoplay).
var _ai_turn := false
## Space is held during an AI turn: everything moves BattleSettings.HURRY times faster.
var hurrying := false

## How long an enemy or ally stops before each blow, both lit up, so you can follow who strikes whom.
const AI_ATTACK_BEAT := 0.3

## Allies' names in the combat log (the company's are blue, the enemies' red).
const ALLY_COLOR := "#9ed68a"
## The VIP's name in the log (an ally who must survive).
const VIP_COLOR := "#f0d070"


func _ready() -> void:
	_base_time_scale = Engine.time_scale / maxf(BattleUnit.time_factor, 0.01)  # another battle may still be on (tests)
	_apply_speed()
	if Game.debug_replay != "" and replay == null:  # step 40c: --replay=FILE
		var what := BattleRecord.read(Game.debug_replay)
		if what.is_empty():
			push_error("No recorded battle in %s" % Game.debug_replay)
		else:
			play_again(what)
	campaign = not Game.pending_battle.is_empty()
	autoplay = Game.autoplay
	if campaign:
		rng.seed = int(Game.pending_battle["battle_seed"])
	elif Game.debug_seed >= 0:
		rng.seed = Game.debug_seed
	else:
		rng.seed = randi()  # step 40c: a seed that can be written down
	if campaign and not Game.pending_battle.has("cage"):  # (a friend's PC, or a record, brings it)
		Game.pending_battle["cage"] = Taming.cage_ready()  # step 43d
	cage_open = (campaign and Game.pending_battle["cage"] == true) or (not campaign and Game.debug_cage)
	if keep_record or not Game.debug_fast or Game.net.role != Net.Role.OFF:
		record = BattleRecord.new()
		record.start = BattleRecord.take(rng.seed, campaign)

	if campaign and Game.pending_battle.has("bout"):
		_open_bout(Game.pending_battle["bout"])  # step 42f
	elif campaign:
		var ours: Array = Game.going()  # step 44d: without those who guard the camp
		var there: int = ours.size() + ours.reduce(func(n, m): return n + m.animals().size(), 0) + (Game.pending_battle.get("allies", []) as Array).size() \
			+ (Game.pending_battle["enemies"] as Array).size()
		_build_scene(Game.pending_battle.get("terrain", "field"), there)
		if Game.pending_battle.get("ambush", false):
			ambush = BattleAmbush.new(self)  # step 36c
		elif Game.pending_battle.get("laid", false):
			ambush = BattleAmbush.new(self, GameData.TEAM_PLAYER)  # step 36e
		var night := str(Game.pending_battle.get("camp", ""))  # step 36d
		if bridge != null:
			bridge.take_the_bank(ours)  # step 46c
		elif ambush == null and night == "":
			_spawn_army(ours, GameData.TEAM_PLAYER)
		_ally_roster = _create_allies(Game.pending_battle.get("allies", []))
		if ambush != null and ambush.hiders == GameData.TEAM_ENEMY:
			ambush.march([[ours, false], [_ally_roster, true]])
		elif ambush != null:
			pass  # step 36e: once the band is on the field
		elif night == "":
			_spawn_army(_ally_roster, GameData.TEAM_PLAYER, true)
		_mark_vip(Game.pending_battle.get("vip"))
		enemy_tier = int(Game.pending_battle.get("tier", 0))
		_enemy_roster = _create_army(Game.pending_battle["enemies"], true, enemy_tier) if bridge == null else bridge.bring_in()
		if bridge != null:
			pass  # step 46a: its heads are on the bridge
		elif ambush != null:
			_spawn_ambush(ours, _ally_roster)
		elif night != "":
			_spawn_camp(night, ours, _ally_roster, Game.watchers())
		else:
			_spawn_army(_enemy_roster, GameData.TEAM_ENEMY)
		hud.log_message("[color=#e0b060]%s[/color]" % tr("Battle against %s!") % Game.pending_battle["party_name"])
		if bridge != null:  # step 46d
			hud.log_message("[color=#e0b060]%s[/color]" % tr("Something with %d heads is coming over the Kalinov bridge. If it reaches this bank, the night is lost.") % bridge.head_count())
		if Game.pending_battle.has("allies_from"):  # the militia (an escort says so in _log_vip)
			hud.log_message("[color=%s]%s[/color]" % [ALLY_COLOR, Allies.joins_text(str(Game.pending_battle.get("allies_kind", "")),
				str(Game.pending_battle.get("allies_from", "")))])
		_log_vip()
	else:
		_build_scene("kalinov" if Game.debug_chudo > 0 else Game.debug_battle_terrain, _debug_fighters())  # --battle-terrain=K; --chudo=NIGHT
		var backgrounds: Array = PLAYER_ARMY
		var races: Array = PLAYER_RACES
		if Game.debug_company_size > 0:  # --company-size=N (step 23e): the five over again
			backgrounds = []
			races = []
			for i in Game.debug_company_size:
				backgrounds.append(PLAYER_ARMY[i % PLAYER_ARMY.size()])
				races.append(PLAYER_RACES[i % PLAYER_RACES.size()])
		if GameData.playable_races().has(Game.debug_company_race):  # --company-race=R: all of one people, to look at them
			races = races.map(func(_r): return Game.debug_company_race)
		var company := _create_recruits(backgrounds, races)
		Game.players = Game.debug_players.duplicate()  # --players=NAME,NAME (step 40a)
		Players.share_out(company)
		for c in company:  # --company-gear=N (step 23e): every piece at grade N, as a late company wears it (33h: on its own
			if Game.debug_company_gear <= 0:  # path since 33e, so a gambeson no longer climbs into plate: the body in mail)
				continue
			if c.gear("chest") == "" or GameData.armor_path(c.gear("chest")) == "light_armor" or GameData.item_grade(c.gear("chest")) == "":
				c.set_gear("chest", str(GameData.ARMOR_PATHS["medium_armor"][0]))
			if c.gear("head") == "":
				c.set_gear("head", "hood")
			c.gear_to_grade(mini(Game.debug_company_gear, GameData.GRADES.find("masterwork")), rng)
			if Game.debug_company_armor != "":  # --company-armor=B (step 35b)
				_dress_build(c, Game.debug_company_armor, mini(Game.debug_company_gear, GameData.GRADES.find("masterwork")))
		if Game.debug_company_level > 1:  # --company-level=N (step 18h): grown and their points spent from their pool
			for c in company:
				var growth := RandomNumberGenerator.new()
				growth.seed = hash([rng.seed, company.find(c), "company_level"])  # (step 40c: not by name, which is in each PC's language)
				c.grow_to(Game.debug_company_level, GameData.kit_focus("", c.gear("right_hand")), growth)
				c.learn_as_kit(growth)
				if Game.debug_company_armor != "":
					_train_build(c, Game.debug_company_armor)  # step 35b
				c.hp = c.max_hp
		Game.give_debug_pets(company, rng.seed)  # --pets=KIND,... (step 43a)
		Game.give_debug_flasks(company)  # --flasks (step 42c)
		for c in company:  # --skills=ID,...
			for id in Game.debug_skills:
				if GameData.SKILLS.has(str(id)) and not c.skills.has(str(id)):
					c.skills.append(str(id))
		if Game.debug_laid:
			ambush = BattleAmbush.new(self, GameData.TEAM_PLAYER)  # step 36e: --ambush=ours
		elif Game.debug_ambush:
			ambush = BattleAmbush.new(self)  # step 36c: --ambush
			ambush.march([[company, false]])
		elif bridge != null:
			bridge.take_the_bank(company)  # step 46c
		elif Game.debug_camp == "":  # (step 36d: --camp)
			_spawn_army(company, GameData.TEAM_PLAYER)
		if Game.print_battle_log:  # step 35b: each fighter's Load, for the balance runs
			for c in company:
				print("LOAD: %s load=%d endurance=%d room=%d light=%.2f medium=%.2f heavy=%.2f armor_skills=%s" % [c.display_name, c.armor_load(),
					c.endurance, c.load_room(), c.band_strength("light"), c.band_strength("medium"), c.band_strength("heavy"),
					",".join(c.skills.filter(func(id): return GameData.skill_branch(id).ends_with("_armor")))])
		_ally_roster = _create_allies(Game.debug_allies)  # --allies=CLASS,CLASS...
		if Game.debug_camp == "" and not Game.debug_laid:
			_spawn_army(_ally_roster, GameData.TEAM_PLAYER, true)
		if Game.debug_vip and not _ally_roster.is_empty():  # --vip: the first ally must survive
			_mark_vip(_ally_roster[0])
		var enemies: Array = ENEMY_ARMY
		var tier := 0
		var foes := tr("Raiders")
		if GameData.FACTIONS.has(Game.debug_enemy_faction):  # --enemies=FACTION[:TIER]
			tier = Game.debug_enemy_tier
			enemies = GameData.roll_army(Game.debug_enemy_faction, tier, rng)
			if BandSize.KINDS.has(Game.debug_band_size):  # --band-size=KIND (step 44a)
				enemies = BandSize.field(enemies, BandSize.count(enemies.size(), tier, company.size() + _debug_pack(), float(BandSize.KINDS[Game.debug_band_size]["share"][0])))
			foes = GameData.faction_name(Game.debug_enemy_faction)
		enemy_tier = tier
		_enemy_roster = _create_army(enemies, true, tier) if bridge == null else bridge.bring_in()  # step 46a
		if bridge != null:
			enemy_tier = GameData.MAX_TIER
			foes = tr("The Chudo-Yudo")
		elif ambush != null:
			_spawn_ambush(company, _ally_roster)
		elif Game.debug_camp != "":
			_spawn_camp(Game.debug_camp, company, _ally_roster, company.slice(0, NightWatch.quarter(company.size())))
		else:
			_spawn_army(_enemy_roster, GameData.TEAM_ENEMY)
		if bridge != null:
			hud.log_message("[color=#e0b060]%s[/color]" % tr("Something with %d heads is coming over the Kalinov bridge. If it reaches this bank, the night is lost.") % bridge.head_count())
		elif ambush == null and camp == null:
			hud.log_message("[color=#e0b060]%s[/color]" % tr("Ambush on the road! %s block the company's path.") % foes)
		if not _ally_roster.is_empty():
			hud.log_message("[color=%s]%s[/color]" % [ALLY_COLOR, Allies.joins_text("", "")])
		_log_vip()
	Game.net.battle_opens(self)  # step 40d: whoever plays along gets it too
	for u in units:
		if u.is_company():
			_player_roster.append(u.data)
	_player_start = _player_roster.size()
	if bout != null:
		bout.let_in()  # step 42f
	if camp is BattleHut:
		hud.hut_night = true
		hud.log_message("[color=#e0b060]%s[/color]" % tr("The others are asleep before the hut, two nights' worth. Calling them does nothing. Throw something."))
	elif camp != null:  # step 36d
		hud.log_message("[color=#e0b060]%s[/color]" % (tr("The company is caught asleep round its fire.") if camp.down().any(func(u): return u.team == GameData.TEAM_PLAYER) \
			else tr("The garrison is asleep round its fire.") if not camp.down().is_empty() else tr("The watch saw them coming: the fire is kicked out, and the company stands ready in the dark.")))
	elif campaign:
		_short_of_sleep()
	if ambush != null and ambush.hiders == GameData.TEAM_PLAYER and not autoplay and Game.autoplay_rounds <= 0:
		_begin_placing()
		return
	_begin_fight()


## Step 42f: a bout in the fighting pit (null: any other battle).
var bout: BattlePit = null


func _open_bout(what: Dictionary) -> void:
	bout = BattlePit.new(self, what)
	_build_scene("pit")
	bout.bring_in(Game.going()[0])
	_enemy_roster = [Pit.foe_from(what["foe"])]
	bout.bring_foe(_enemy_roster[0])
	bout.draw_crowd(rng.seed)
	hud.begin_bout()
	hud.log_message("[color=#e0b060]%s[/color]" % tr("A bout against %s. The edges are blunted: whoever falls, loses their nerve or gives up has lost, and nobody dies of it.") % _enemy_roster[0].display_name)


## The first round, after whatever comes before it.
func _begin_fight() -> void:
	_note_print()  # step 40c: as it stands before the first round
	if ambush != null:
		var caught := ambush.catch_off_guard()
		var ours := ambush.hiders == GameData.TEAM_PLAYER
		hud.log_message("[color=%s]%s[/color]" % ["#e0b060" if ours else "#ff8a70", tr("The ambush is sprung!") if ours else tr("Ambush! They were lying in wait on both sides.")])
		if not caught.is_empty():
			hud.log_message(tr("Caught off guard, last to act this round: %s.") % ", ".join(caught.map(func(u): return _name_bb(u))))
	_start_round()


## Step 36c, step 36e: the hidden side, once the column stands: the enemy round the company, or the company (and its allies) round the band.
func _spawn_ambush(ours: Array, allies: Array) -> void:
	if ambush.hiders == GameData.TEAM_ENEMY:
		ambush.hide(_enemy_roster)
		return
	ambush.march([[_enemy_roster, false]])
	ambush.hide(ours)
	if not allies.is_empty():
		ambush.hide(allies, true)


# ------------------------------------------------------------------ placing the company (step 36e)

## The player places the company's fighters before the first round of their own ambush: a click picks one, another puts them on a marked
## tile; Space begins. Whoever is picked is "current", so the panel shows them.
func _begin_placing() -> void:
	state = State.PLACING
	refresh_fog()
	hands_changed()


func _pick_to_place(u: BattleUnit) -> void:
	if current != null:
		current.set_active(false)
	current = u
	u.set_active(true)
	follow(u)
	hud.show_unit(u)
	grid.set_highlights(ambush.places_for(u), [], {})
	grid.set_active_cell(u.cell)
	_update_hover()


func _place_click(cell: Vector2i) -> void:
	var there := unit_at(cell)
	if there != null and there.is_company():
		if plays_here(there):
			_pick_to_place(there)
		return
	var why := ambush.place_block_reason(current, cell)
	if why != "":
		hud.set_hint(why)
		return
	_order({"do": "place", "cell": [cell.x, cell.y]})


## Tab: the next of the company.
func _next_to_place(step: int) -> void:
	var ours := units.filter(func(u): return u.is_company() and plays_here(u))
	if ours.is_empty():
		return
	_pick_to_place(ours[posmod(ours.find(current) + step, ours.size())])


func _end_placing() -> void:
	if link != null and not link.hosting:
		return  # step 40d: the captain says when
	_order({"do": "begin"})


func _placed() -> void:
	state = State.BUSY
	current.set_active(false)
	current = null
	grid.clear_highlights()
	grid.set_active_cell(NO_CELL)
	hud.set_placing(false)
	_begin_fight()


## What the tile under the mouse says while placing.
func _place_tip(cell: Vector2i, hovered: BattleUnit) -> String:
	if hovered != null and hovered.is_company():
		return tr("%s: %d tiles from the band, seen from %d (%s).") % [hovered.data.display_name, ambush.distance(cell), hide_distance(hovered), hide_text(hovered)] \
			+ ("" if hovered == current else "\n" + tr("Click to place them."))
	if hovered != null:
		return hud.marks_tip(hovered)
	var why := ambush.place_block_reason(current, cell)
	return why if why != "" else tr("%s here: %d tiles from the band, seen from %d. Click to place them.") % [current.data.display_name, ambush.distance(cell), hide_distance(current, cell)]


## Step 36d: whoever kept watch last night begins with a share of their fatigue spent (NightWatch.TIRED).
func _short_of_sleep() -> void:
	var tired: Array = []
	for u in units:
		if u.is_company() and u.data.tired_until > Game.time_days and not u.data.never_tires():
			u.add_fatigue(ceili(u.max_fatigue * NightWatch.TIRED))
			tired.append(_name_bb(u))
	if not tired.is_empty():
		hud.log_message(tr("Short of sleep after the night's watch, and already tired: %s.") % ", ".join(tired))


## Step 35b, --company-armor: dresses a company fighter in one armor build at a grade: the body on that build's path, the
## head on the open helmets (the closed ones for heavy), the legs, feet and hands at the grade (Common for light, so a
## light kit stays light).
func _dress_build(c: Combatant, build: String, grade: int) -> void:
	if not GameData.LOAD_BANDS.has(build):
		return
	var g := maxi(0, grade)
	c.set_gear("chest", str(GameData.ARMOR_PATHS[build + "_armor"][g]))
	c.set_gear("head", str(GameData.ARMOR_PATHS["closed_helmet" if build == "heavy" else "open_helmet"][g]))
	for slot in ["legs", "feet", "hands"] if not c.has_slot("barding") else ["barding", "hands"]:  # (step 45a)
		c.set_gear(slot, str(GameData.ARMOR_PATHS[slot][0 if build == "light" else g]))


## Step 35b, --company-armor: the armor skills a fighter learned turned to the same tiers of the build's own branch.
func _train_build(c: Combatant, build: String) -> void:
	var target := build + "_armor"
	var kept: Array = []
	for id in c.skills:
		var branch := GameData.skill_branch(id)
		if branch.ends_with("_armor") and branch != target:
			var tier := int(GameData.SKILLS[id].get("tier", 0))
			for other in GameData.SKILLS:
				if GameData.skill_branch(other) == target and int(GameData.SKILLS[other].get("tier", 0)) == tier and not kept.has(other) and not c.skills.has(other):
					kept.append(other)
					break
		else:
			kept.append(id)
	c.skills = kept


## The standalone battle's company: a recruit of each background, of the race in the same place of "races".
func _create_recruits(background_ids: Array, races: Array) -> Array:
	var out: Array = []
	for i in background_ids.size():
		out.append(Combatant.create_recruit(background_ids[i], rng, races[i] if i < races.size() else "human"))
	return out


## "races": the race of each one (in the same order); if missing, the class's race (human for most).
func _create_army(kit_ids: Array, is_enemy: bool, tier := 0, races: Array = [], named_gear := true) -> Array:
	var army: Array = []
	for i in kit_ids.size():
		var race_id: String = races[i] if i < races.size() else GameData.kit_race(kit_ids[i])
		var c := Combatant.create(kit_ids[i], rng, is_enemy, race_id, tier if is_enemy else 0)
		if is_enemy:  # step 33g: the warband's grade, its leader one up (no more dice: GameData.TIER_GRADE)
			var leader := bool(GameData.KITS.get(str(kit_ids[i]), {}).get("leader", false))
			c.gear_to_grade(GameData.warband_grade(tier, leader), rng, GameData.warband_lift(tier))
		army.append(c)
	if named_gear and is_enemy and tier >= Game.UNIQUE_MIN_TIER:  # (not for whoever is summoned: step 38a)
		_arm_chief_with_unique(army)
	return army


## Step 23c: the chief of a deadly or legendary warband may carry a named piece not found yet (one a battle), in a
## slot that suits it (a bow only for a bowman, a shield only beside a one-handed weapon); it always drops it.
func _arm_chief_with_unique(army: Array) -> void:
	for c in army:
		var chief: Combatant = c
		if not GameData.KITS[chief.kit_id].get("leader", false) or chief.is_beast() or rng.randf() >= Game.CHIEF_UNIQUE_CHANCE:
			continue
		var ranged := 1 if bool(chief.weapon().get("ranged", false)) else 0
		var slots: Array = ["right_hand", "chest", "head", "hands", "accessory"].filter(func(s): return chief.has_slot(s))
		if not chief.is_two_handed() and chief.has_slot("left_hand"):
			slots.append("left_hand")
		var maker := GameData.race_maker(chief.race_id)  # step 23f: an orc, goblin or undead chief carries only its own make
		var id := Game.pick_unique(rng, slots, ranged, "*" if maker == "" else maker)
		if id == "":
			return
		var slot := GameData.item_slot(id)
		chief.set_gear(slot, id)
		if chief.is_two_handed():
			chief.set_gear("left_hand", "")
		return


## The allies of the fight (see Allies): each entry is a Combatant (it lives on after the battle,
## wounded or dead) or {"class", "race"} (made here, gone after the battle). A class id alone
## (--allies) is a human of that class.
func _create_allies(entries: Array) -> Array:
	var out: Array = []
	for e in entries:
		if e is Combatant:
			if e.hp > 0:
				out.append(e)
			continue
		var spec: Dictionary = e if e is Dictionary else {"class": str(e)}
		var kit_id := str(spec.get("class", ""))
		if not GameData.KITS.has(kit_id):
			continue
		out.append(Combatant.create(kit_id, rng, false, str(spec.get("race", GameData.kit_race(kit_id)))))
	return out


## The ally who must survive (an escort's client, see Game._add_escort): their unit gets the VIP flag.
func _mark_vip(who) -> void:
	if not who is Combatant:
		return
	for u in units:
		if u.ally and u.data == who:
			u.vip = true
			u.queue_redraw()


func vip_unit() -> BattleUnit:
	for u in units:
		if u.vip:
			return u
	return null


## The VIP, still on the field or not (units drops the fallen; their nodes lie in "corpses"; see _kill_unit).
func vip_unit_any() -> BattleUnit:
	var nodes: Array = []
	for layer in [entities, corpses]:
		if layer != null:
			nodes.append_array(layer.get_children())
	if entities == null:
		nodes = units
	for u in nodes:
		if u is BattleUnit and u.vip:
			return u
	return null


## "Keep Aldric alive!" in the log, at the start.
func _log_vip() -> void:
	var u := vip_unit()
	if u != null and u.data.is_object():
		hud.log_message("[color=%s]%s[/color]" % [VIP_COLOR, tr("Guard the wagon: if it is broken open, or the company retreats, the cargo is lost.")])
	elif u != null:
		hud.log_message("[color=%s]%s[/color]" % [VIP_COLOR, tr("Keep %s alive: if they fall, the contract is lost.") % u.data.display_name])


# ------------------------------------------------------------------ setup

## --pets as a band counts them (Pets.fighter_share).
static func _debug_pack() -> int:
	return roundi(Game.debug_pets.reduce(func(s, k): return s + Pets.fighter_share(str(k).get_slice(":", 0)), 0.0))


## How many the standalone battle will put on the board, told before any dice are rolled (step 44b).
func _debug_fighters() -> int:
	var company := Game.debug_company_size if Game.debug_company_size > 0 else PLAYER_ARMY.size()
	var enemies := ENEMY_ARMY.size()
	if GameData.FACTIONS.has(Game.debug_enemy_faction):
		var tier := Game.debug_enemy_tier
		enemies = (GameData.FACTIONS[Game.debug_enemy_faction]["tiers"][clampi(tier, 0, GameData.MAX_TIER)] as Array).size()
		if BandSize.KINDS.has(Game.debug_band_size):
			enemies = BandSize.count(enemies, tier, company + _debug_pack(), float(BandSize.KINDS[Game.debug_band_size]["share"][0]))
	return company + Game.debug_allies.size() + Game.debug_pets.size() + enemies


## "fighters": how many will stand on the board, for its size (step 44b).
func _build_scene(terrain_kind: String, fighters := 0) -> void:
	map_size = BattleGrid.size_for(fighters, Vector2i(MAP_W, MAP_H)) if bout == null else BattlePit.BOARD
	if terrain_kind == "kalinov":  # step 46a
		bridge = BattleBridge.new(self, int(Game.pending_battle.get("chudo", Game.debug_chudo)))
		map_size = BattleBridge.BOARD
	_set_trait_place(terrain_kind)
	fog = not Game.debug_no_fog and bout == null and bridge == null  # step 34a (step 42f: everybody sees everything in a ring, torches at night)
	battle_hour = 12 if bout != null else Game.hour() if campaign else Game.debug_battle_hour  # step 34d
	garrison = terrain_kind == "lair"  # step 34c: a lair's garrison holds its ground at first
	board_clip = Control.new()
	board_clip.clip_contents = true
	board_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE  # the clicks go on to _unhandled_input
	add_child(board_clip)
	board = Node2D.new()
	board_clip.add_child(board)

	grid = BattleGrid.new()
	board.add_child(grid)
	grid.generate(rng, map_size.x, map_size.y, terrain_kind, Game.pending_battle.get("climate", Game.debug_battle_climate),
		str(Game.pending_battle.get("faction", Game.debug_enemy_faction)))

	# The fallen lie on the ground, under everyone still standing (see _kill_unit).
	corpses = Node2D.new()
	board.add_child(corpses)

	# Units and obstacles share the same node with y_sort: whoever is lower
	# on the screen is drawn in front.
	entities = Node2D.new()
	entities.y_sort_enabled = true
	board.add_child(entities)

	effects = Node2D.new()
	board.add_child(effects)

	overlay = Node2D.new()
	board.add_child(overlay)
	overlay.draw.connect(_draw_overlay)

	for c in grid.obstacles:
		if ["pool", "flames", "body", "brazier"].has(grid.obstacles[c]) or bridge != null and grid.obstacles[c] == "hut":
			continue  # (step 41d: it is in the ground; 46a: the bridge's, drawn by it)
		var cell: Vector2i = c
		var s := Sprite2D.new()
		# Ready-made trees and rocks (WorldArt, 2 screen pixels per art pixel), else the code ones.
		var art := WorldArt.battle_obstacle("drowned" if terrain_kind == "bog" else str(grid.obstacles[c]), grid.climate, absi(hash(cell)))
		s.texture = art if art != null else PixelArt.obstacle_texture(grid.obstacles[c], grid.climate)
		s.centered = false
		var tex_size := s.texture.get_size()
		s.offset = Vector2(-tex_size.x / 2.0, -tex_size.y)
		var k := 2.0 if art != null else float(PixelArt.SCALE)
		s.scale = Vector2(k, k)
		s.position = grid.cell_to_world(cell)
		entities.add_child(s)
		_obstacle_sprites[cell] = s  # step 34a: darkened under the veil

	hud = BattleHUD.new()
	add_child(hud)
	if Game.debug_fast:  # step 36f: nobody is watching
		board_clip.visible = false
		hud.visible = false
	hud.is_shown = shown  # step 34a: hidden enemies are a `?` in the turn order
	hud.set_light(light(), GameData.light_kind(battle_hour) if fog else "day")  # step 34d
	if bridge != null:
		hud.set_river_light()  # step 46c
		hud.begin_night_at_the_bridge()
	if light() != 0:
		var dark := CanvasModulate.new()  # the board drawn darker (the interface, on its own layer, is not)
		dark.color = NIGHT_TINT if light() == GameData.SIGHT_NIGHT else TWILIGHT_TINT
		add_child(dark)
		hud.log_message("[color=#9fb0e0]%s[/color]" % (tr("Night: everyone sees %d tiles less, but the undead.") if light() == GameData.SIGHT_NIGHT
			else tr("Half-light: everyone sees %d tile less, but the undead.")) % absi(light()))
	hud.end_turn_requested.connect(_on_end_turn_requested)
	hud.wait_requested.connect(_on_wait_requested)
	hud.retreat_requested.connect(_on_retreat_requested)
	hud.ability_requested.connect(_on_ability_requested)
	hud.bag_swap_requested.connect(_on_bag_swap_requested)  # step 23h-1
	hud.restart_requested.connect(_on_restart_requested)
	hud.play_on_requested.connect(_on_play_on_requested)  # step 40d
	hud.own_requested.connect(_on_own_requested)  # step 44d
	hud.own_chosen.connect(_on_own_chosen)
	hud.is_on_own = on_their_own
	hud.battle_nerve = func(u: BattleUnit) -> int: return mech.wild_nerve(u)  # step 43d
	hud.in_smoke = func(u: BattleUnit) -> bool: return grid.smoke.has(u.cell)  # step 42c
	hud.queue_hovered.connect(_on_queue_hovered)
	hud.queue_clicked.connect(look_at_unit)  # step 44b
	hud.sheet_requested.connect(hud.open_sheet)
	_layout()
	get_viewport().size_changed.connect(_layout)

	ai = BattleAI.new(self)
	if bridge != null:
		bridge.draw_in()


## Deploys an army: melee in the front column,
## spears and bows in the back column (if a column fills up, uses the other, then the one ahead).
## "allies": they fight on "team"'s side, driven by the AI (BattleUnit.ally).
## Step 34-0: the columns are near the middle (BattleGrid.front_column), the front lines DEPLOY_GAP apart; the rows nearest
## the middle fill first, so a small band stands in the centre and a big one spreads up and down.
func _spawn_army(combatants: Array, team: int, allies := false) -> void:
	var left := team == GameData.TEAM_PLAYER
	var front_col := BattleGrid.front_column(map_size.x, left)
	var back_col := front_col - 1 if left else front_col + 1
	var reserve_col := front_col + 1 if left else front_col - 1

	var rows: Array = []
	var keys := {}
	for r in map_size.y:
		rows.append(r)
		keys[r] = absf(r - (map_size.y - 1) / 2.0) + rng.randf() * 1.5
	rows.sort_custom(func(a, b): return keys[a] < keys[b])
	var front_rows := rows.duplicate()
	var back_rows := rows.duplicate()
	var reserve_rows := rows.duplicate()

	for c in combatants:
		var combatant: Combatant = c
		# Bows and spears at the back, and a cargo's wagon, out of the way of the first blows.
		var in_back: bool = int(combatant.weapon()["max_range"]) > 1 or combatant.is_object()
		var options := [[back_col, back_rows], [front_col, front_rows]] if in_back else [[front_col, front_rows], [back_col, back_rows]]
		options.append([reserve_col, reserve_rows])
		var cell := Vector2i(-1, -1)
		for option in options:
			var col: int = option[0]
			var row_list: Array = option[1]
			while cell.x < 0 and not row_list.is_empty():
				var row: int = row_list.pop_front()
				var candidate := Vector2i(col, row)
				if grid.is_walkable(candidate) and unit_at(candidate) == null:
					cell = candidate
			if cell.x >= 0:
				break
		if cell.x < 0:
			cell = _room_behind(back_col, left)  # step 44b: a line deeper than three
		if cell.x < 0:
			push_warning("No room on the board for %s: left out of the battle." % combatant.display_name)
			continue
		put(combatant, team, cell, allies)


## Step 44b: a free tile behind a side's lines, the nearest column first and in it the row nearest the middle; with none left on its side of the
## board, ahead of them. NO_CELL when the whole board is full.
func _room_behind(back_col: int, left: bool) -> Vector2i:
	var middle := (map_size.y - 1) / 2.0
	var cols := range(map_size.x)
	cols.sort_custom(func(a, b):  # behind before ahead, then the nearest
		var behind_a: bool = a <= back_col if left else a >= back_col
		var behind_b: bool = b <= back_col if left else b >= back_col
		return absi(a - back_col) < absi(b - back_col) if behind_a == behind_b else behind_a)
	for col in cols:
		var rows := range(map_size.y)
		rows.sort_custom(func(a, b): return [absf(a - middle), a] < [absf(b - middle), b])
		for row in rows:
			var c := Vector2i(col, row)
			if grid.is_walkable(c) and unit_at(c) == null:
				return c
	return NO_CELL


## Step 46c: would a din made here wake somebody before the hut?
func _hut_in_earshot(u: BattleUnit) -> bool:
	return camp is BattleHut and u.is_company() and (camp as BattleHut).sleepers().any(func(o): return BattleGrid.manhattan(o.cell, u.cell) <= GameData.DIN_RANGE)


## Step 46a: the Kalinov bridge and the Chudo-Yudo on it (null in every other battle).
var bridge: BattleBridge = null
## Step 36c: how the battle began, when the company was ambushed (null otherwise).
var ambush: BattleAmbush = null
## Step 36d: the camp it is fought at by night (null otherwise).
var camp: BattleCamp = null


## Step 36d: lays out a battle at a camp by night. "state": "up" (the watch saw the band: the usual lines, the fire out), "asleep"
## (the company caught) or "lair" (the garrison caught by the company). "watch": who of the company is on it.
func _spawn_camp(state: String, ours: Array, allies: Array, watch: Array) -> void:
	camp = BattleCamp.new(self)
	match state:
		"asleep":
			camp.lay_down([[ours, false], [allies, true]], GameData.TEAM_PLAYER, watch)
			camp.come_upon([[_enemy_roster, false]], GameData.TEAM_ENEMY)
		"lair":
			garrison = false
			var up := _enemy_roster.filter(func(c): return not GameData.KITS.get(c.kit_id, {}).get("leader", false))
			camp.lay_down([[_enemy_roster, false]], GameData.TEAM_ENEMY, up.slice(0, NightWatch.quarter(_enemy_roster.size())))
			camp.come_upon([[ours, false], [allies, true]], GameData.TEAM_PLAYER)
		_:
			_spawn_army(ours, GameData.TEAM_PLAYER)
			_spawn_army(allies, GameData.TEAM_PLAYER, true)
			_spawn_army(_enemy_roster, GameData.TEAM_ENEMY)
			pass  # step 36f: the watch kicked the fire out (lit, it showed the company to a band in the dark, and cost it one fight in four)


## Puts a fighter on the board.
func put(combatant: Combatant, team: int, cell: Vector2i, allies := false) -> BattleUnit:
	var u := BattleUnit.new()
	entities.add_child(u)
	u.setup(combatant, team, cell, grid.cell_to_world(cell), allies)
	number_of(u)
	_fought_by[combatant] = u  # step 20a-1: whose armor wore how much (_keep_wear)
	units.append(u)
	return u


## Step 36c: takes back a fighter there was no tile for.
func drop_unit(u: BattleUnit) -> void:
	push_warning("No room on the board for %s: left out of the battle." % u.data.display_name)  # (as in _spawn_army)
	_fought_by.erase(u.data)
	u.queue_free()


## Fits the view of the board in the room left of the side panel, between the top bar and the bottom bar, centred,
## and puts the bottom bar under it. The whole board shows at fit_zoom: half size when the room holds it so (on the
## 1280x720 canvas exactly), so each art pixel is one screen pixel and the art stays sharp; full size on a canvas big
## enough; smaller still on a canvas too small for half.
func _layout() -> void:
	var screen := UIStyle.screen_size()
	var board_size := board_pixels()
	var room_w := screen.x - BattleHUD.SIDE_PANEL_WIDTH
	var room_h := screen.y - BattleHUD.BOTTOM_BAR_HEIGHT - 12.0 - BOARD_MIN_ORIGIN.y
	var room := Vector2(room_w - BOARD_MIN_ORIGIN.x - 24.0, room_h)
	var raw := minf(room.x / board_size.x, room.y / board_size.y)
	fit_zoom = 1.0 if raw >= 1.0 else (0.5 if raw >= 0.5 else raw)
	var view := (board_size * fit_zoom).floor()
	view_rect = Rect2(Vector2(
		maxf(BOARD_MIN_ORIGIN.x, floorf((room_w - view.x) / 2.0)),
		BOARD_MIN_ORIGIN.y + maxf(0.0, floorf((room_h - view.y) / 2.0))), view)
	board_clip.position = view_rect.position
	board_clip.size = view_rect.size
	if not _camera_set:
		_camera_set = true
		# The battle opens on the whole board (or close up with --battle-zoom, for the screenshots); step 44b: a board too large to be read so,
		# at half size, on its middle.
		zoom = HALF if zoom_steps().size() == 3 else fit_zoom
		cam_center = board_size / 2.0
		if Game.debug_battle_zoom > 0.0:
			zoom = 1.0 if Game.debug_battle_zoom >= 1.0 else HALF if Game.debug_battle_zoom >= HALF and fit_zoom < HALF else fit_zoom
	elif not zoom_steps().has(zoom):
		zoom = fit_zoom  # a new fit (the window changed) replaces the old one
	_apply_camera()
	queue_redraw()
	hud.layout(view_rect)


func _draw() -> void:
	# Frame around the battlefield.
	var r := Rect2(view_rect.position - Vector2(6, 6), view_rect.size + Vector2(12, 12))
	draw_rect(r, Color(0.07, 0.055, 0.04), true)
	draw_rect(r, Color(0.48, 0.36, 0.2), false, 3.0)


# ------------------------------------------------------------------ the camera (step 34-0)

## How fast the arrow keys and the screen's edge move the view: canvas pixels a second.
const PAN_SPEED := 700.0
## How near the window's edge the mouse moves the view (close up only).
const EDGE_PAN := 10.0
## A right or middle press that moves this far is a drag of the view, not a click.
const DRAG_START := 6.0
## Close up, whoever acts is brought into view when they stand outside the view's middle (this share of it on each side
## is the border).
const FOLLOW_BORDER := 0.22


## Step 44b: half size, where each art pixel is one of the screen's: the whole of a small board, the middle step of a large one.
const HALF := 0.5


## The board's scales, from all of it to close up: two on a small board, three on one that half size does not hold (step 44b).
func zoom_steps() -> Array:
	var steps: Array = [fit_zoom]
	for z in [HALF, 1.0]:
		if z > fit_zoom * 1.1 or (z == 1.0 and fit_zoom < 1.0):  # (no step for a hair's difference)
			steps.append(z)
	return steps


## A step closer (1) or farther (-1) from where the view is (step 44b). "focus": as set_zoom's.
func step_zoom(way: int, focus := Vector2(-1, -1)) -> void:
	var steps := zoom_steps()
	var at := 0
	for i in steps.size():
		if zoom >= float(steps[i]) - 0.001:
			at = i
	set_zoom(steps[clampi(at + way, 0, steps.size() - 1)], focus)


## Brings "u" to the middle of the view, wherever the view was (step 44b: a click on the turn order, or C for whoever acts).
func look_at_unit(u: BattleUnit) -> void:
	if u == null or not is_instance_valid(u) or board == null or not shown(u):
		return
	if not close_up():
		if zoom_steps().size() < 3:
			return  # a small board shows them already
		set_zoom(HALF)
	_glide_to(u.position)


## The board's size in its own pixels (full size).
func board_pixels() -> Vector2:
	return Vector2(map_size) * BattleGrid.TILE


## Is the view close up (part of the board), not the whole board?
func close_up() -> bool:
	return zoom > fit_zoom + 0.001


## The board point "c" kept so the view does not leave the board at zoom "z" (centred where the board is smaller).
func _clamp_center(c: Vector2, z: float) -> Vector2:
	var half := view_rect.size / (2.0 * z)
	var size := board_pixels()
	var out := c
	for axis in 2:
		if half[axis] * 2.0 >= size[axis]:
			out[axis] = size[axis] / 2.0
		else:
			out[axis] = clampf(c[axis], half[axis], size[axis] - half[axis])
	return out


## Places the board under the view: its scale and where cam_center falls (the view's centre), and the shake.
func _apply_camera() -> void:
	if board == null:
		return
	cam_center = _clamp_center(cam_center, zoom)
	board.scale = Vector2(zoom, zoom)
	board.position = (view_rect.size / 2.0 - cam_center * zoom + shake_offset).round()


## The canvas point "p" on the board (in its own pixels).
func screen_to_board(p: Vector2) -> Vector2:
	return (p - view_rect.position - board.position) / zoom


## The board point "p" on the canvas.
func board_to_screen(p: Vector2) -> Vector2:
	return view_rect.position + board.position + p * zoom


## To the zoom step nearest under "z" (zoom_steps): 1 is close up, 0 the whole board. "focus" (a canvas point) stays where it is on
## screen, as under the mouse wheel; without it, the view's centre.
func set_zoom(z: float, focus := Vector2(-1, -1)) -> void:
	var new_zoom := fit_zoom
	for s in zoom_steps():
		if z >= float(s) - 0.001:
			new_zoom = s
	if is_equal_approx(new_zoom, zoom):
		return
	var anchor := view_rect.size / 2.0 if focus.x < 0.0 else focus - view_rect.position
	var point := cam_center + (anchor - view_rect.size / 2.0) / zoom
	zoom = new_zoom
	cam_center = point - (anchor - view_rect.size / 2.0) / zoom
	if _cam_tween != null:
		_cam_tween.kill()
	_apply_camera()
	_refresh_overlay()
	_update_hover()


## Moves the view by "delta" canvas pixels.
func pan_by(delta: Vector2) -> void:
	if not close_up() or delta == Vector2.ZERO:
		return
	if _cam_tween != null:
		_cam_tween.kill()
	cam_center += delta / zoom
	_apply_camera()
	_update_hover()


## Close up, brings "u" into the view if they stand outside its middle (whoever's turn it is: the camera follows).
func follow(u: BattleUnit) -> void:
	if not close_up() or u == null or board == null:
		return
	var seen := view_rect.size / zoom
	var top_left := cam_center - seen / 2.0 + seen * FOLLOW_BORDER
	if Rect2(top_left, seen * (1.0 - 2.0 * FOLLOW_BORDER)).has_point(u.position):
		return
	_glide_to(u.position)


## Moves the view's centre to "to" (a board point), in a third of a second.
func _glide_to(to: Vector2) -> void:
	var target := _clamp_center(to, zoom)
	if _cam_tween != null:
		_cam_tween.kill()
	_cam_tween = create_tween()
	_cam_tween.tween_method(func(v: Vector2):
		cam_center = v
		_apply_camera(), cam_center, target, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


## Close up: the arrow keys and the mouse at the window's edge move the view (in real time, whatever the battle's speed).
func _pan_by_keys(delta: float) -> void:
	if not close_up() or hud == null or hud.is_dialog_open() or state == State.ENDED:
		return
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1
	if Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1
	if Input.is_key_pressed(KEY_UP):
		dir.y -= 1
	if Input.is_key_pressed(KEY_DOWN):
		dir.y += 1
	if dir == Vector2.ZERO and _mouse_in_window and get_window().has_focus() and Game.screenshot_mouse.x < 0.0 \
			and DisplayServer.get_name() != "headless":
		var m := get_viewport().get_mouse_position()
		var size := get_viewport().get_visible_rect().size
		if m.x <= EDGE_PAN:
			dir.x -= 1
		elif m.x >= size.x - EDGE_PAN:
			dir.x += 1
		if m.y <= EDGE_PAN:
			dir.y -= 1
		elif m.y >= size.y - EDGE_PAN:
			dir.y += 1
	if dir != Vector2.ZERO:
		pan_by(dir.normalized() * PAN_SPEED * delta / maxf(0.01, Engine.time_scale))


# ------------------------------------------------------------------ the fog of war (step 34a)

## Step 34a (docs/fog_of_war.md, settled with the owner 2026-12-19): each fighter sees GameData.SIGHT_BASE tiles, more or
## less (Combatant.sight), along the line a shot takes; the company's side sees what any of its fighters sees, the rest
## of the board under a veil and the enemies there hidden. A shot needs the shooter's own sight of the target. In 34a the
## AI still knows where everyone is (34c makes it play by the same rule). --no-fog turns it off (the older tests).
var fog := true
## Each fighter's view: unit -> {"cell", "sight", "cells": {Vector2i: true}}, made again when they move or see farther.
var _views := {}
## What the company's side (the company and its allies) sees: Vector2i -> true.
var seen_cells := {}
## Step 34b: what the enemy's side truly sees (its fighters' views), for the Spotted! stop; the AI still knows everyone
## until 34c.
var enemy_seen_cells := {}
## Enemies seen as they struck: unit -> "this" (struck in its own turn) or "next" (seen until the end of its next turn).
var revealed := {}
## The trees and rocks by tile, darkened under the veil.
var _obstacle_sprites := {}
## The round the log last said something moved beyond sight (once a round).
var _unseen_move_round := -1
## What the fog was last worked out from (the fighters' tiles and sights, who is revealed): unchanged, nothing to redo.
var _fog_key := []


## Step 34d: the board's tint at night and in the half-light of dawn and dusk.
const NIGHT_TINT := Color(0.55, 0.6, 0.82)
const TWILIGHT_TINT := Color(0.88, 0.8, 0.78)
## Step 34d: the battle's hour (the world's in a campaign; --battle-hour in the standalone one, noon by default).
var battle_hour := 12


## What the battle's light costs sight (GameData.light_sight): 0 by day.
func light() -> int:
	return GameData.light_sight(battle_hour) if fog else 0


## How many tiles away "u" sees in this battle: their sight, less what the night takes (step 34d; not from the undead).
func sight_of(u: BattleUnit) -> int:
	return GameData.battle_sight(u.data, light())


## Step 36d: how many tiles away "u" sees "cell": by day's sight what the camp's fire lights.
func sight_to(u: BattleUnit, cell: Vector2i) -> int:
	return GameData.battle_sight(u.data, 0) if light() < 0 and grid.lit(cell) else sight_of(u)


## Do they see through trees? The Forest-born (they shoot through them too) and whoever flies (from above).
func sees_through_trees(u: BattleUnit) -> bool:
	return u.data.has_trait("forest_born") or u.data.can_fly()


## Does "u", standing at "from", see "cell"? The tiles next to them always; farther, within their sight and along a line
## trees and rocks do not block.
func sees(u: BattleUnit, cell: Vector2i, from := NO_CELL) -> bool:
	var at := u.cell if from == NO_CELL else from
	var d := BattleGrid.manhattan(at, cell)
	if d <= 1:
		return true
	return d <= sight_to(u, cell) and grid.clear_line(at, cell, sees_through_trees(u))


# ------------------------------------------------------------------ lying low (step 36a, docs/hiding_and_surprise.md)

## Step 36a: what makes up the distance "u" would be seen from lying low where they stand (or at "at"): [[why, tiles], ...], their
## Load's first. For the tooltips and hide_distance.
func hide_parts(u: BattleUnit, at := NO_CELL) -> Array:
	var cell := u.cell if at == NO_CELL else at
	var band := u.data.load_band()
	var parts: Array = [[{"light": tr("light Load"), "medium": tr("medium Load"), "heavy": tr("heavy Load")}[band], int(GameData.HIDE_DISTANCE[band])]]
	if str(grid.terrain.get(cell, "")) == "road":
		parts.append([tr("on a road"), 1])
	var knack := ""
	for t in GameData.HIDE_TRAITS:
		if knack == "" and u.data.has_trait(t) and Combatant.battle_place.has(GameData.HIDE_TRAITS[t]):
			knack = GameData.trait_name(t, u.data.is_female())
	if knack == "" and GameData.HIDE_BACKGROUNDS.has(u.data.background_id):
		knack = u.data.background_name()
	if knack == "" and GameData.HIDE_KITS.has(u.data.kit_id):
		knack = u.data.title()
	if knack != "":
		parts.append([knack, -1])
	if u.data.heel_gift("caracal") > 0:
		parts.append([Pets.kind_name("caracal"), -Pets.QUIET])  # step 43b
	if grid.fire.x >= 0 and BattleGrid.manhattan(cell, grid.fire) <= 1:
		parts.append([tr("beside a fire"), 1])  # step 36d
	# The undead see in the dark (step 34d).
	if GameData.light_kind(battle_hour) == "night" and not grid.lit(cell) and not (u.team == GameData.TEAM_PLAYER and ["undead", "drowned"].has(Combatant.battle_faction)):
		parts.append([tr("the dark"), -1])
	return parts


## Step 36a: from how many tiles away "u" is seen while lying low: never under 1.
func hide_distance(u: BattleUnit, at := NO_CELL) -> int:
	var n := 0
	for p in hide_parts(u, at):
		n += int(p[1])
	return maxi(1, n)


## The same in words: "light Load 2, the dark -1".
func hide_text(u: BattleUnit) -> String:
	var words: Array = []
	for p in hide_parts(u):
		words.append(("%s %d" if words.is_empty() else "%s %+d") % [p[0], p[1]])
	return ", ".join(words)


## Step 36a: does "u" see "e" themselves (from "from")? As the tile; somebody lying low only from their distance.
func sees_unit(u: BattleUnit, e: BattleUnit, from := NO_CELL) -> bool:
	if not sees(u, e.cell, from):
		return false
	return not e.low or BattleGrid.manhattan(u.cell if from == NO_CELL else from, e.cell) <= maxi(hide_distance(e), _scent_of(u))


## Step 43d: from how far somebody with a tamed wolf at their heel finds whoever lies low (0: no such wolf).
func _scent_of(u: BattleUnit) -> int:
	return Pets.SCENT if (u.data.at_heel or u.data.second_at_heel) and u.data.heel_gift("tame_wolf") > 0 else 0


## Step 36a: does anyone of the side "team" see "u" by themselves? For whoever lies low (for the rest, the side's tiles are enough).
func _found_by(team: int, u: BattleUnit) -> bool:
	if not u.low:
		return units.any(func(o): return o.team == team and o.is_alive() and not o.data.is_object() and not o.buried and not o.asleep and sees(o, u.cell))
	var near := hide_distance(u)  # step 44b: sees_unit's answer, the cheap half of it first: with eighty on the field this was half of every turn
	return units.any(func(o): return o.team == team and BattleGrid.manhattan(o.cell, u.cell) <= maxi(near, _scent_of(o)) and o.is_alive() and not o.data.is_object() \
		and not o.buried and not o.asleep and sees(o, u.cell))


## Step 36b: is a blow of "u" at "target" (from "from") a surprise: struck lying low, unseen by the target's side, nor smelled or felt by
## the target? A blow by hand keeps it over a rush of RUSH_FROM_HIDING tiles out of hiding; a longer walk, or any before a shot, does not
## ("walk_steps": the tiles of the walk whose odds are worked out). While the blow is under way "u.from_hiding" says it.
func from_hiding(u: BattleUnit, target: BattleUnit, from := NO_CELL) -> bool:
	if target.data.heel_gift("mine_badger") > 0:
		return false  # step 43f
	if walking_there or not (u.from_hiding or u.low or u.rush >= 0) or target.team == u.team or target.data.is_object() or senses(target, u):
		return false
	var by_hand: bool = not u.data.weapon()["ranged"]
	if u.from_hiding:
		return by_hand or not u.rushing
	if u.low and side_sees(target.team, u):
		return false
	var steps := maxi(0, u.rush)
	if walk_steps >= 0:
		steps += walk_steps
	elif from != NO_CELL and from != u.cell:
		return false
	return steps == 0 or (by_hand and steps <= GameData.RUSH_FROM_HIDING)


## Step 36b: set while the odds of a blow that follows the first are worked out: no surprise in it.
var walking_there := false
## Step 36b: the tiles walked before the blow whose odds are worked out (-1: none), for a rush out of hiding.
var walk_steps := -1


## Step 36b: "u" comes out of hiding to act: whether it was unseen until now goes with the blow it strikes.
func _break_cover(u: BattleUnit) -> void:
	u.rushing = u.rush > 0
	u.from_hiding = u.rush <= GameData.RUSH_FROM_HIDING if u.rushing \
		else (u.low and not side_sees(GameData.TEAM_ENEMY if u.team == GameData.TEAM_PLAYER else GameData.TEAM_PLAYER, u))
	u.rush = -1
	u.low = false


## Step 36b: the odds tooltips' line of a surprise ("" if it is none).
func surprise_line(u: BattleUnit, target: BattleUnit) -> String:
	if not from_hiding(u, target):
		return ""
	var line := tr("From hiding: +%d%% to hit, %d%% more damage, no parry.") % [GameData.SURPRISE_HIT, roundi(100.0 * GameData.SURPRISE_DAMAGE)]
	if feels_no_fear(target):
		return line
	return line + " " + tr("After a hit, %d%% to keep their nerve.") % morale_chance(target, GameData.MORALE_BONUS_WOUNDED)


## Step 36a: the tiles "u" would be seen from lying low at their tile (hovering them shows them).
func watch_cells(u: BattleUnit) -> Array:
	var cells: Array = []
	var s := hide_distance(u)
	for dy in range(-s, s + 1):
		var w := s - absi(dy)
		for dx in range(-w, w + 1):
			var c := u.cell + Vector2i(dx, dy)
			if c != u.cell and grid.is_walkable(c) and (BattleGrid.manhattan(c, u.cell) <= 1 or grid.clear_line(c, u.cell)):
				cells.append(c)
	return cells


## Step 36a: is lying low open to "u" here: the fog on, cover beside them, and no beast (nor a wagon)?
func can_hide_here(u: BattleUnit) -> bool:
	return fog and not u.data.is_object() and GameData.kit_race(u.data.kit_id) != "beast" and grid.cover_beside(u.cell)


## For the screenshots (--open-menu=lie_low): whoever acts goes to the nearest free tile beside cover and lies low there. Step 36b
## (--open-menu=first_blow): an enemy comes within their reach, the mouse over it.
func _show_lying_low(aim := false) -> void:
	var spots: Array = []
	for x in grid.width:
		for y in grid.height:
			var c := Vector2i(x, y)
			if grid.is_walkable(c) and unit_at(c) == null and grid.cover_beside(c):
				spots.append(c)
	if spots.is_empty():
		return
	spots.sort_custom(func(a, b): return BattleGrid.manhattan(a, current.cell) < BattleGrid.manhattan(b, current.cell))
	current.cell = spots[0]
	current.position = grid.cell_to_world(spots[0])
	refresh_fog()
	await use_ability(current, "lie_low")
	Game.screenshot_mouse = board_to_screen(current.position)
	if aim:
		var foe: BattleUnit = enemies_of(current)[0]
		for x in range(grid.width - 1, -1, -1):
			for y in grid.height:
				var c := Vector2i(x, y)
				if grid.is_walkable(c) and unit_at(c) == null and reaches(current, c, current.cell) and BattleGrid.manhattan(c, current.cell) > hide_distance(current):
					foe.cell = c
		foe.position = grid.cell_to_world(foe.cell)
		refresh_fog()
		Game.screenshot_mouse = board_to_screen(foe.position)
	_refresh_player_view()


## Step 36a: why "u" cannot lie low now ("" = they can). Only what their side knows: an enemy they do not see may be watching.
func hide_block_reason(u: BattleUnit) -> String:
	if u.low:
		return tr("Already lying low.")
	if str(revealed.get(u, "")) == "this":
		return tr("They struck this turn: every eye is on them.")
	for e in enemies_of(u):
		if e.is_alive() and not e.data.is_object() and side_sees(u.team, e) and sees(e, u.cell) and BattleGrid.manhattan(e.cell, u.cell) <= hide_distance(u):
			return tr("%s is too near: they would still be seen.") % e.data.display_name
	return ""


## Step 36a: whether anybody lies low now (refresh_fog keeps it), so the reach need not ask of everyone every time.
var anyone_low := false
## Step 36a: where each side's fighters have been or stood beside, and the round: whoever lies low there would have been found. For the
## AI's search (search_cells).
var _combed := {GameData.TEAM_PLAYER: {}, GameData.TEAM_ENEMY: {}}
const COMB_ROUNDS := 6


## Every tile "u" sees from where they stand (kept until they move or their sight changes).
func view_of(u: BattleUnit) -> Dictionary:
	var s := sight_of(u)
	var v: Dictionary = _views.get(u, {})
	if not v.is_empty() and v["cell"] == u.cell and int(v["sight"]) == s:
		return v["cells"]
	var cells := {}
	var far := maxi(s, GameData.battle_sight(u.data, 0)) if grid.fire.x >= 0 else s  # step 36d: the fire's light, from farther
	for dy in range(-far, far + 1):
		var w := far - absi(dy)
		for dx in range(-w, w + 1):
			var c := u.cell + Vector2i(dx, dy)
			if grid.in_bounds(c) and sees(u, c):
				cells[c] = true
	_views[u] = {"cell": u.cell, "sight": s, "cells": cells}
	return cells


## Does the side "team" see "u"? Its own always; the other side's fighters when one of its own sees them, or when they were
## seen striking (step 34c: the enemy too, no longer everyone). Without the fog, everyone everyone.
func side_sees(team: int, u: BattleUnit) -> bool:
	if u.buried and u.team != team:
		return false  # step 38a: under the ground
	if not fog or u.team == team:
		return true
	var cells := seen_cells if team == GameData.TEAM_PLAYER else enemy_seen_cells
	return revealed.has(u) or (cells.has(u.cell) and (not u.low or _found_by(team, u)))  # (step 36a: lying low)


## Step 34c: where each fighter was last seen by the other side (unit -> tile), for the AI to go and look; forgotten once
## the other side sees that tile and nobody is there.
var last_seen := {}
## Step 34c: the round each fighter last moved (the spiders feel it).
var _moved_at := {}
## Step 34c: the beasts' senses (docs/fog_of_war.md): wolves and boars smell the company within SMELL_RANGE, through trees
## and in the dark; spiders feel within TREMOR_RANGE anyone who moved since their last turn. A sense finds where someone is,
## for the beast's own choices; it does not let it shoot.
const SMELL_RANGE := 3
const TREMOR_RANGE := 4
const SENSES := {"wolves": "smell", "boars": "smell", "spiders": "tremor"}
## Step 34c: a lair's garrison holds its ground until it sees someone, is struck, or this many rounds pass.
const GARRISON_HOLD_ROUNDS := 3
var garrison := false
var _garrison_roused := false


## Step 34c: the sense a fighter has ("smell", "tremor" or ""), by the beasts' people their kind belongs to.
func sense_of(u: BattleUnit) -> String:
	return str(SENSES.get(GameData.kin_of(u.data.kit_id), ""))  # (step 38d: a spiderling too, in no brood's list)


## Step 34c: does "u" sense "e" (smell, or the tremor of their steps)?
func senses(u: BattleUnit, e: BattleUnit) -> bool:
	match sense_of(u):
		"smell":
			return BattleGrid.manhattan(u.cell, e.cell) <= SMELL_RANGE
		"tremor":
			return BattleGrid.manhattan(u.cell, e.cell) <= TREMOR_RANGE and int(_moved_at.get(e, -99)) >= round_number - 1
	return false


## Step 34c: the enemies "u" knows of now: those its side sees (or saw striking), and those it senses. What the AI chooses
## among.
func known_enemies(u: BattleUnit) -> Array:
	return enemies_of(u).filter(func(e): return not e.cocooned and (side_sees(u.team, e) or senses(u, e)))  # (step 38a: nobody in a cocoon)


## Step 34c: where "u" goes when it knows of no enemy: where they were last seen; else toward their side of the field (the
## enemy knows where the company came from: its front column).
func search_cells(u: BattleUnit) -> Array:
	var cells: Array = []
	for e in enemies_of(u):
		if last_seen.has(e) and not cells.has(last_seen[e]):
			cells.append(last_seen[e])
	if not cells.is_empty():
		return cells
	var col := BattleGrid.front_column(map_size.x, u.team != GameData.TEAM_PLAYER)
	if absi(u.cell.x - col) <= 1 or (u.cell.x < col) == (u.team != GameData.TEAM_PLAYER):
		# Step 38f: there already, and still nobody: whatever part of that side of the field none of its own sees (a last man
		# hiding at the edge had a host stand still for a hundred rounds).
		var seen := enemy_seen_cells if u.team == GameData.TEAM_ENEMY else seen_cells
		for x in grid.width:
			for y in grid.height:
				var c := Vector2i(x, y)
				if grid.is_walkable(c) and not seen.has(c) and ((x <= col) == (u.team != GameData.TEAM_PLAYER) or x == col):
					cells.append(c)
		if not cells.is_empty():
			return cells
		# Step 36a: all of it in sight and nobody there: somebody lies low. The cover nobody of theirs has stood beside lately, on
		# that side first, then anywhere.
		var combed: Dictionary = _combed[u.team]
		var covers: Array = []
		for x in grid.width:
			for y in grid.height:
				var c := Vector2i(x, y)
				if grid.is_walkable(c) and grid.cover_beside(c) and round_number - int(combed.get(c, -99)) > COMB_ROUNDS:
					covers.append(c)
		var theirs := covers.filter(func(c): return (c.x <= col) == (u.team != GameData.TEAM_PLAYER))
		if not covers.is_empty():
			return covers if theirs.is_empty() else theirs
	for y in grid.height:
		if grid.is_walkable(Vector2i(col, y)):
			cells.append(Vector2i(col, y))
	return cells


## Step 34c: whether a lair's garrison still holds its ground ("u" one of it): nobody seen, nobody struck, the first rounds.
func garrison_holding(u: BattleUnit) -> bool:
	if not fog or not garrison or _garrison_roused or u.team != GameData.TEAM_ENEMY:
		return false
	if round_number > GARRISON_HOLD_ROUNDS or not sighted_by(GameData.TEAM_ENEMY).is_empty():
		_rouse()
		return false
	return true


## Step 34c: the garrison leaves its ground (it saw someone, someone struck, or its time ran out): said once in the log.
func _rouse() -> void:
	if _garrison_roused or not garrison:
		return
	_garrison_roused = true
	if hud != null and fog:
		hud.log_message("[color=#e0b060]%s[/color]" % tr("The garrison leaves its ground."))


## Is "u" shown to the player (on the board, in the turn order, in the log by name)?
func shown(u: BattleUnit) -> bool:
	return side_sees(GameData.TEAM_PLAYER, u)


## The unit at "cell" as the player sees it: none there if it is hidden in the fog.
func shown_unit_at(cell: Vector2i) -> BattleUnit:
	var u := unit_at(cell)
	return u if u != null and shown(u) else null


## "u" struck: seen by everyone until the end of its next turn (a shot gives away where it came from).
func reveal(u: BattleUnit) -> void:
	if not fog or u == null:
		return
	var was := shown(u)
	if u.low or u.rush >= 0:
		_break_cover(u)  # step 36a: a blow gives them away
	revealed[u] = "this" if u == current else "next"
	_rouse()  # step 34c: a blow struck either way rouses a lair's garrison
	settle_fog()
	if not was:
		if hud != null:
			hud.log_message("[color=#e0b060]%s[/color]" % tr("%s is seen as they strike.") % _name_bb(u))


## At the end of "u"'s turn: seen for striking in this turn, they stay seen through the next; from the next, no longer.
func _end_reveal(u: BattleUnit) -> void:
	if not revealed.has(u):
		return
	if revealed[u] == "this":
		revealed[u] = "next"
	else:
		revealed.erase(u)
	settle_fog()


## Works the fog out again: what the company's side sees, the veil, the enemies shown or hidden (the fallen too: once
## seen, a body stays), the trees and rocks under the veil darkened, the turn order's "?".
func refresh_fog() -> void:
	if grid == null:
		return
	if not fog:
		if grid.veil_on:
			grid.set_veil({}, false)
		return
	seen_cells = {}
	enemy_seen_cells = {}
	for u in units:
		if u.low and u.cell != u.low_cell:
			u.low = false  # step 36a: on their feet, or pushed out of their cover
		if u.is_alive() and not u.data.is_object() and not u.asleep:
			(seen_cells if u.team == GameData.TEAM_PLAYER else enemy_seen_cells).merge(view_of(u))
			for d in [Vector2i.ZERO] + BattleGrid.DIRS:
				_combed[u.team][u.cell + d] = round_number  # step 36a
	# Step 34c: each side remembers where it last saw the other's fighters, and forgets a tile it sees empty of them.
	for u in units:
		var other := GameData.TEAM_ENEMY if u.team == GameData.TEAM_PLAYER else GameData.TEAM_PLAYER
		var looking := seen_cells if other == GameData.TEAM_PLAYER else enemy_seen_cells
		if side_sees(other, u):
			last_seen[u] = u.cell
		elif last_seen.has(u) and looking.has(last_seen[u]) and not (u.low and u.cell == last_seen[u]):
			last_seen.erase(u)  # (step 36a: whoever dropped out of sight there is still looked for there)
	anyone_low = units.any(func(u): return u.low)
	var changed := false
	for u in units:
		var show := shown(u)
		if u.visible != show:
			u.visible = show
			changed = true
	for u in units:
		if u.low:  # step 36a: the mark's open eye, and what the panel says of it
			u.low_from = hide_distance(u)
			u.low_why = hide_text(u)
			u.low_seen = u.team != GameData.TEAM_PLAYER or revealed.has(u) \
				or enemies_of(u).any(func(e): return BattleGrid.manhattan(e.cell, u.cell) <= u.low_from and e.is_alive() and not e.data.is_object() \
					and shown(e) and sees(e, u.cell))
	if corpses != null:
		for c in corpses.get_children():
			if c is BattleUnit and not c.visible and seen_cells.has(c.cell):
				c.visible = true
	for c in _obstacle_sprites:
		(_obstacle_sprites[c] as Sprite2D).modulate = Color(0.55, 0.55, 0.62) if not seen_cells.has(c) else Color.WHITE
	grid.set_veil(seen_cells, true)
	_fog_key = _fog_signature()
	if changed and hud != null:
		hud.update_queue(current, turn_queue)


## What the fog depends on: everyone's tile and sight, and who is revealed (a change means the fog must be worked out
## again: a push, a pull, a fall, a helmet knocked off...).
func _fog_signature() -> Array:
	var key: Array = [revealed.size()]
	for u in units:
		key.append(u.cell)
		key.append(u.team)
		key.append(u.low)
		key.append(u.asleep)
		key.append(sight_of(u) if u.team == GameData.TEAM_PLAYER else 0)
	return key


## Step 34b: the enemies of "team" its side's fighters see now (by their views, not by who struck).
func sighted_by(team: int) -> Array:
	var cells := seen_cells if team == GameData.TEAM_PLAYER else enemy_seen_cells
	return units.filter(func(o): return o.team != team and o.is_alive() and not o.data.is_object() and cells.has(o.cell) \
		and (not o.low or _found_by(team, o)))


## Step 34b: Spotted! A step that brings enemies into its side's sight who were not in it: the log names them (for the
## company's side), "Spotted!" floats over the one who saw them; true if any.
func _spot(unit: BattleUnit, before: Array) -> bool:
	var fresh := sighted_by(unit.team).filter(func(o): return not before.has(o))
	if fresh.is_empty():
		return false
	_float_text(unit, tr("Spotted!"), Color(1.0, 0.86, 0.45), 26.0)
	if unit.team == GameData.TEAM_PLAYER and hud != null:
		hud.log_message("[color=#e0b060]%s[/color]" % tr("Spotted: %s!") % ", ".join(fresh.map(func(o): return _name_bb(o))))
	return true


## Brings the fog up to date if anything it depends on has changed. Step 40c: called where the change is made (a step taken, a push, a
## fall, a fighter found or seen striking, gear from the bag), never on the frame: the fog changes rules, and two PCs do not draw the same frames.
func settle_fog() -> void:
	if fog and grid != null and _fog_signature() != _fog_key:
		refresh_fog()


## Step 40c, for the tests: the frames that found the fog out of date (a change nobody settled). Looked for only when asked.
var watch_fog := false
var stale_fog := 0


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_MOUSE_EXIT:
		_mouse_in_window = false
	elif what == NOTIFICATION_WM_MOUSE_ENTER:
		_mouse_in_window = true


# ------------------------------------------------------------------ turns

## Step 33h: an autoplay battle (the balance runs) that drags on this long is stuck (two who cannot reach each other): it
## prints who is still standing, and the company withdraws, so a run never hangs.
const AUTOPLAY_MAX_ROUNDS := 150


func _start_round() -> void:
	round_number += 1
	if autoplay and round_number > AUTOPLAY_MAX_ROUNDS and not is_over():
		for u in units:
			if u.is_alive():
				print("STALEMATE: %s team=%d cell=%s hp=%d fleeing=%s dead=%s rooted=%s ap=%d kit=%s" % [u.data.display_name, u.team,
					u.cell, u.data.hp, u.is_fleeing(), u.playing_dead, u.rooted, u.ap, u.data.kit_id])
		_retreat()
		return
	grid.clear_old_ground(round_number)  # step 38a: the acid of the round before is gone
	Flasks.clear_smoke(self)  # step 42c
	if bridge != null:  # step 46a
		state = State.BUSY
		await bridge.heave()
		if bridge.crossed:
			_retreating = true
			_check_battle_end()
			return
		bridge.grow_back()  # step 46b
	if not mech.ready_bones().is_empty():
		state = State.BUSY
		mech.raise_bones()
		if hud != null:
			await get_tree().create_timer(0.4).timeout
	turn_queue.clear()
	if camp != null and round_number > 1:
		camp.all_up()  # step 36d
	for u in units:
		if u.data.is_object():
			continue  # a cargo wagon takes no turn
		if u.asleep or u.groggy:
			continue  # step 36d: until the second round, or shaken awake
		u.has_waited = false
		# Step 19c: the fatigue built up slows them (a share of it off their Initiative, see round_initiative_of).
		u.round_initiative = round_initiative_of(u) + rng.randi_range(0, 10) - (1000 if u.off_guard else 0)  # (step 36c)
		turn_queue.append(u)
	turn_queue.sort_custom(func(a, b): return a.round_initiative > b.round_initiative)
	hud.set_round(round_number)
	hud.log_message("[color=#9a8a70]— %s —[/color]" % tr("Round %d") % round_number)
	_next_turn()


func _next_turn() -> void:
	if _check_battle_end():
		return
	if turn_queue.is_empty():
		_start_round()
		return

	current = turn_queue.pop_front()
	if current.buried:  # step 38a: a burrower comes up, then takes its turn
		state = State.BUSY
		mech.surface(current, ai.burrow_exit(current))
	if current.cocooned:
		current.poison = maxi(current.poison, 1)  # step 38a: the cocoon poisons as long as it holds
	current.interposing = false
	current.watching = null  # step 43b
	current.from_hiding = false  # step 36b
	current.off_guard = false  # step 36c
	current.rush = -1
	current.ap = current.data.max_ap + current.gift_ap  # step 38f: given to it by a lord's command or a warden's oath
	current.gift_ap = 0
	current.acted_round = round_number  # step 43c
	current.set_heaped(false)
	current.dogged_used = false
	current.frenzied = false  # step 38g
	current.ducked = false  # step 38h
	current.hiding = false
	if current.whipped_turns > 0:
		current.whipped_turns -= 1
		current.ap += GameData.CRACK_AP
	current.advancing = false
	if current.data.knows("feeds_on_pain") and current.data.hp * 2 < current.data.max_hp:
		current.ap += GameData.PAIN_AP
	if round_number == 1 and GameData.kin_of(current.data.kit_id) == "undead" and units.any(func(o): return o.team == current.team and o.data.knows("dead_march")):
		current.ap += GameData.MARCH_AP
	current.free_steps = turn_free_steps(current)
	mech.drink_in(current)  # step 41j
	current.resting = false
	if not current.has_waited:  # whoever waited has begun this turn already
		if current.fatigue > 0:  # step 19c: some breath comes back at the start of each turn (step 19d: Hardy, more)
			current.add_fatigue(-breath_back(current))
		_begin_role_turn(current)  # step 18f
		_begin_origin_turn(current)  # step 18g
	_second_wind(current)  # step 19d
	_note_fatigue_turn(current)  # step 19e: for the FATIGUE line at the end
	if not current.has_waited and not current.is_fleeing() and ahead_of_most(current):
		note_practice(current, "initiative")  # step 22c
	_drop_stances(current)  # a stance only lasts until its user's next turn
	current.shield_hooked = false  # a hooked shield comes back
	current.song = 0  # step 18b: what the weapon masteries gave lasts until here
	current.slipping = false
	current.carried = false
	current.board_first = false  # step 18c
	current.rimmed = false
	current.opened = false
	current.kneeling = false  # step 43a
	mech.shake_held(current)  # step 43c
	current.heels = false  # step 18e
	mech.check_holds()  # step 38b
	for u in units:
		if u.horn_by == current:
			u.horn_by = null
		if u.rallied_by == current:
			u.rallied_by = null  # step 38b
		if u.marked_by == current:
			u.marked_by = null  # step 18f
	if not current.has_waited:
		current.moved = false  # (who waited has not moved: waiting comes before anything else)
	if current.rooted:
		hud.log_message((tr("%s is held fast in the hands of %s and cannot move.") if current.held_by != null and current.held_by.data.knows("does_not_let_go") \
			else tr("%s is held fast in the jaws of %s and cannot move.")) % [_name_bb(current), _name_bb(current.held_by)] if current.held_by != null else (tr("%s struggles in the net and cannot move this turn.") if current.netted \
			else tr("%s is staked to the ground and cannot move this turn.")) % _name_bb(current))
	current.reeled = mini(current.ap, current.ap_penalty)  # step 38e
	if current.ap_penalty > 0:  # dazed or knocked off balance (17b)
		current.ap = maxi(0, current.ap - current.ap_penalty)
		hud.log_message(tr("%s is still reeling: %d AP lost.") % [_name_bb(current), current.ap_penalty])
		current.ap_penalty = 0
	if current.enraged():  # step 38e
		current.ap += GameData.RAGE_AP
	var weak := mech.pay_weakness(current)  # step 38a
	if weak > 0:
		current.ap = maxi(0, current.ap - weak)
		hud.log_message(tr("%s is weakened: %d AP less this turn.") % [_name_bb(current), weak])
	if not current.has_waited:
		count_down_cooldowns(current)
	current.set_active(true)
	refresh_fog()  # step 34a
	if shown(current):
		follow(current)  # step 34-0: close up, the camera brings whoever acts into view
	grid.set_active_cell(current.cell)
	hud.update_queue(current, turn_queue)
	hud.show_unit(current)
	_try_rally(current)
	_refresh_overlay()

	if current.cocooned or current.frozen:  # step 38a: the turn passes (step 38f: so does that of whoever froze with dread)
		state = State.BUSY
		hud.set_player_controls(false, false)
		hud.log_message((tr("%s hangs in the cocoon and cannot act.") if current.cocooned else tr("%s coughs up black water and does nothing else.") if current.half_drowned \
			else tr("%s stands frozen with dread and does nothing.")) % _name_bb(current))
		current.frozen = false
		current.half_drowned = false
		await get_tree().create_timer(0.4).timeout
		_end_turn()
		return
	if mech.goes_wild(current):  # step 43d
		state = State.BUSY
		hud.set_player_controls(false, false)
		await mech.run_wild(current)
		if state != State.ENDED:
			await get_tree().create_timer(0.4).timeout
		_end_turn()
		return
	var ai_plays_company := autoplay or round_number <= Game.autoplay_rounds
	if current.is_company() and not ai_plays_company and not current.is_fleeing():
		_ai_turn = false
		_await_order()
		_call_player(current)  # step 40a
		if Game.open_menu == "retreat":  # for screenshots
			Game.open_menu = ""
			hud.open_retreat_dialog()
		elif Game.open_menu == "sheet" and not enemies_of(current).is_empty():  # for screenshots
			Game.open_menu = ""
			hud.open_sheet(enemies_of(current)[0])
		elif Game.open_menu == "lie_low" or Game.open_menu == "first_blow":  # for screenshots (step 36a): beside the nearest cover, down, the
			var aim := Game.open_menu == "first_blow"  # mouse over them; step 36b: over an enemy come within their reach
			Game.open_menu = ""
			_show_lying_low(aim)
		elif Game.open_menu == "help":  # step 39c, for screenshots
			Game.open_menu = ""
			hud.open_help()
		elif Game.open_menu == "own":  # step 44d, for screenshots: everybody but whoever acts on their own, and the window that asks
			Game.open_menu = ""
			for u in _my_fighters():
				on_own[u] = true
			on_own.erase(current)
			hud.own_changed(true)
			hud.update_queue(current, turn_queue)
			_on_own_requested()
		elif Game.open_menu == "pots" and not enemies_of(current).is_empty():  # for screenshots (step 42c): smoke beside whoever acts, fire on the nearest enemy
			Game.open_menu = ""
			var foe: BattleUnit = enemies_of(current).filter(func(e): return e.is_alive()).reduce(func(a, e): return a if BattleGrid.manhattan(a.cell, current.cell) <= BattleGrid.manhattan(e.cell, current.cell) else e)
			Flasks.smoke(self, current.cell + Vector2i(0, 1))
			Flasks.fire(self, current, current.cell + Vector2i(4, 0) if fog else foe.cell)
			refresh_fog()
		elif Game.open_menu == "keys":  # for screenshots
			Game.open_menu = ""
			hud.open_keys()
	else:
		state = State.BUSY
		_ai_turn = true
		hud.set_player_controls(false, false)
		if current.is_company() and current.is_fleeing() and not ai_plays_company:
			hud.set_hint(tr("%s is panicking and won't obey: running for the map edge.") % current.data.display_name)
		elif current.ally:
			hud.set_hint(tr("%s fights beside the company, on their own.") % current.data.display_name)
		if shown(current):  # step 34a: an enemy out of sight takes its turn at once
			await get_tree().create_timer(0.4).timeout
		if state == State.ENDED:
			return
		if current.is_company() and Game.debug_retreat_round > 0 and round_number >= Game.debug_retreat_round:
			await _retreat()  # --retreat-round=N: tests the retreat in automatic mode
			return
		await ai.take_turn(current)
		_ai_turn = false
		_end_turn()


## Step 40d: the battle played on another PC too (null: here only).
var link: BattleLink = null


## Step 40d: whether this fighter's orders are given at this PC.
func plays_here(u: BattleUnit) -> bool:
	return link == null or link.plays_here(u.data.player)


## The board waits for an order, and it is to come from the mouse and the keys of this PC.
func my_turn() -> bool:
	return state == State.PLAYER_INPUT and current != null and plays_here(current) and (link == null or not link.waiting)


## The battle waits for the next order of whoever acts: here, or from the PC of whoever plays them.
func _await_order() -> void:
	state = State.PLAYER_INPUT
	if my_turn() and replay == null and on_their_own(current):  # step 44d
		hud.set_player_controls(false, false)
		grid.clear_highlights()
		hud.set_hint(tr("%s fights on their own. O: give the orders again.") % current.data.display_name)
		_play_on_their_own.call_deferred()
		return
	if my_turn():
		hud.set_player_controls(true, _can_wait(current))
		if link != null and not link.hosting:
			hud.leave_retreat_to_captain()
		_refresh_player_view()
		return
	hud.set_player_controls(false, false)
	grid.clear_highlights()
	grid.set_active_cell(current.cell)
	hud.wait_for_player(tr("Sent to the captain's PC...") if plays_here(current) \
		else tr("%s gives the orders for %s now.") % [Players.name_of(current.data.player), current.data.display_name], link.hosting)
	_refresh_overlay()


## Step 44d: whom the player at this PC has handed to the AI until they take them back (BattleUnit -> true). Only this PC knows: what reaches the
## battle is an order like any other, one a turn ("auto"), so another PC and a record need nothing more.
var on_own := {}


## An animal does as its handler: whoever leaves the handler to the AI does not mean to play the dog.
func on_their_own(u: BattleUnit) -> bool:
	return u != null and (on_own.has(u) or (u.handler != null and on_own.has(u.handler)))


func _play_on_their_own() -> void:
	if my_turn() and on_their_own(current):
		_order({"do": "auto"})


## Those of the company this PC gives orders for, still in the fight.
func _my_fighters() -> Array:
	return units.filter(func(u): return u.is_company() and u.is_alive() and plays_here(u))


## O, or its button: on a turn of one's own, who fights on their own; while others act, everybody is taken back.
func _on_own_requested() -> void:
	if state == State.ENDED or state == State.PLACING or autoplay or hud.is_dialog_open():
		return
	if my_turn() and not on_their_own(current):
		hud.open_own(current, _my_fighters().size(), on_own.size())
	elif not on_own.is_empty():
		_on_own_chosen("back")


## "turn": whoever acts, this turn only; "one": until taken back; "all": everybody; "back": the player gives all the orders again.
func _on_own_chosen(what: String) -> void:
	match what:
		"turn":
			if my_turn():
				_order({"do": "auto"})
			return
		"one":
			on_own[current] = true
		"all":
			for u in _my_fighters():
				on_own[u] = true
		"back":
			on_own.clear()
			hud.log_message(tr("You give the orders again, from each one's next turn on."))
	hud.own_changed(not on_own.is_empty())
	hud.update_queue(current, turn_queue)
	if what != "back" and my_turn():
		_await_order()


## Step 40d: the captain finishes the battle without the friend whose orders are awaited.
func _on_play_on_requested() -> void:
	if link == null or not link.hosting or state != State.PLAYER_INPUT or plays_here(current):
		return
	hud.ask(tr("Play on without them?"), tr("You play %s's fighters to the end of this battle. They wait, and join the next one.") % Players.name_of(current.data.player),
		tr("Play on"), tr("Wait"), link.play_on_alone)


## Step 40d: whose orders are given here has changed (a friend left, an order was sent or refused): what is shown follows.
func hands_changed() -> void:
	if state == State.PLAYER_INPUT and current != null:
		_await_order()
	elif state == State.PLACING:
		hud.set_placing(true)
		if link != null and not link.hosting:
			hud.leave_beginning_to_captain()
		var ours := units.filter(func(u): return u.is_company())
		var mine := ours.filter(plays_here)
		if current == null or (not mine.is_empty() and not mine.has(current)):
			_pick_to_place(mine[0] if not mine.is_empty() else ours[0])


## Step 40a: the player who gave the last order (-1: nobody yet).
var _last_player := -1


## Step 40a: the mouse changes hands: the next player's name comes up for a moment. Nothing waits for it.
func _call_player(u: BattleUnit) -> void:
	if not Players.shared() or u.data.player == _last_player:
		return
	_last_player = u.data.player
	hud.call_player(u)


## Step 18c: drops the stances at the start of the turn; The wall stands keeps a Shield Wall up for its fatigue, until they
## move (_pay_step) or take another stance. Who waited and acts now has paid already.
func _drop_stances(u: BattleUnit) -> void:
	u.whirl_free = false  # step 33b-2: Never still and Hedge and hook last until their next turn
	u.whirl_struck = []
	u.hook_used = false
	var keep := u.shield_wall and u.data.knows("the_wall_stands") and not u.is_fleeing()
	var cost := 0 if u.has_waited else action_fatigue(u, "shield_wall")
	if not keep or not can_afford(u, cost):
		u.clear_stances()
		return
	if cost > 0:
		_spend_fatigue(u, cost)
	u.wall_kept = true
	if not u.has_waited:
		hud.log_message(tr("%s keeps the wall up.") % _name_bb(u))


func _end_turn() -> void:
	if state == State.ENDED:
		return
	if current != null:
		current.set_active(false)
		_end_reveal(current)  # step 34a
		current.steps_taken = 0  # step 18f
		current.circled = null  # step 38c
		current.advancing = false  # step 38g
		if not turn_queue.has(current):
			current.read_hit = 0  # step 18c
			current.called_by = null  # step 18e
			_end_origin_turn(current)  # step 18g
		var held := current.rooted
		if current.rooted and not turn_queue.has(current):  # step 18b: that was the turn it could not move
			current.rooted = current.held_by != null  # step 38b: jaws hold on until something makes them let go
			current.queue_redraw()
		if not turn_queue.has(current):
			current.worried = false  # step 43a: that was the turn it cost them
			current.bayed = false  # step 43b
			current.hand_hurt = false
			current.stood_off = null
			current.bayed_more = false
			current.kept_by = null  # step 43c
			current.winged = false  # step 43f
			current.beaten = false
			current.between = false
			current.between_more = false
			current.paced = false
			current.startled = false  # step 41i
			current.clattered = false
			current.brought_down = false
			current.sicced = null  # step 43d
			current.gone_wild = false
		if units.has(current) and not turn_queue.has(current) and not grid.ground.is_empty():
			mech.end_on_ground(current, held)  # step 38a: on a web or in acid
			mech.gone_again(current)  # step 43c
	_note_print()  # step 40c
	reachable = {}
	_key_target = null
	grid.clear_highlights()
	hud.set_tooltip("")
	_next_turn()


func _can_wait(u: BattleUnit) -> bool:
	# Only a unit that hasn't acted this round (not even a free move) can wait, and only if someone comes after.
	return not u.has_waited and not turn_queue.is_empty() and u.ap == u.data.max_ap \
		and u.free_steps == turn_free_steps(u)


func _can_still_act(u: BattleUnit) -> bool:
	if not u.is_alive() or u.is_fleeing() or not units.has(u) or u.resting:
		return false
	if can_pay_step(u) and move_flood(u, move_steps(u, u.ap)).size() > 1:
		return true
	for e in enemies_of(u):
		if can_attack(u, e, u.cell):
			return true
	for a in abilities_for(u):
		if a["id"] != GameData.REST_ACTION and can_use_ability(u, a["id"]):  # catching breath only ends the turn
			return true
	return false


# ------------------------------------------------------------------ player input

func _process(delta: float) -> void:
	_pan_by_keys(delta)
	if watch_fog and fog and state != State.ENDED and _fog_signature() != _fog_key:
		stale_fog += 1
	_tip_tick(delta / maxf(Engine.time_scale, 0.01))  # step 39b
	_marks_tick(delta / maxf(Engine.time_scale, 0.01))
	# Alt is polled, not caught as an event: letting go of it over another window still hides the overlay.
	var alt := Game.debug_hold_alt or (Input.is_key_pressed(KEY_ALT) and state != State.ENDED)
	if alt != _alt_shown:
		_alt_shown = alt
		_refresh_overlay()
	# Space held while the AI acts hurries it; polled, like Alt, so letting go anywhere ends it.
	var hurry := _ai_turn and state == State.BUSY and Input.is_key_pressed(KEY_SPACE)
	if hurry != hurrying:
		hurrying = hurry
		_apply_speed()


# ---- step 39b: the tips (Tips, docs/tutorial.md)

## The tips read in this battle, and the turn the last one was read in: one a turn, Tips.BATTLE_MOST a battle.
var _tips_read := 0
var _tip_turn := ""
## A blow has worn somebody's armor in this battle, in the player's sight.
var _armor_struck := false


## A tip is up only on a turn of the player's with no window open; whatever they do next takes it away.
func _tip_tick(real_delta: float) -> void:
	if hud == null or hud.tip == null:
		return
	if not hud.tip.closed.is_connected(_on_tip_read):
		hud.tip.closed.connect(_on_tip_read)
	if not my_turn() or hud.is_dialog_open():
		hud.tip.moved_on()
		return
	if hud.tip.id == "":
		var due := due_tip()
		if due == "":
			return
		hud.tip.open(due)
	hud.tip.up_for += real_delta
	hud.place_tip()


func _on_tip_read() -> void:
	_tips_read += 1
	_tip_turn = _turn_key()


func _turn_key() -> String:
	return "%d:%d" % [round_number, current.get_instance_id() if current != null else 0]


## The tip whose moment it is, on the turn of "current" ("" = none).
func due_tip() -> String:
	if Tips.only != "":  # --tips=ID: whether or not its moment is here
		return Tips.only if Tips.where(Tips.only) == "battle" and Tips.wants(Tips.only) else ""
	if current == null or _tips_read >= Tips.BATTLE_MOST or _tip_turn == _turn_key():
		return ""
	for id in Tips.at("battle"):
		if Tips.wants(id) and _tip_due(id):
			return id
	return ""


func _tip_due(id: String) -> bool:
	var foes := enemies_of(current).filter(func(e): return shown(e))
	match id:
		"sight":
			return foes.is_empty()
		"strike":
			return not foes.is_empty()
		"edge":
			return not zoc_threats(current, current.cell).is_empty()
		"armor":
			return _armor_struck
		"gear":
			return round_number >= 2 and can_use_ability(current, "shield_wall")
		"shoot":
			return bool(current.data.weapon().get("ranged", false)) and foes.any(func(e): return can_attack(current, e, current.cell))
		"morale":
			return units.any(func(u): return u.is_alive() and u.morale > GameData.Morale.STEADY and not u.data.is_object() and shown(u))
	return false


## Engine.time_scale for this battle: the base times the option's speed, times HURRY while Space is held.
func _apply_speed() -> void:
	BattleUnit.time_factor = speed_factor()
	Engine.time_scale = _base_time_scale * speed_factor()


## How much faster than normal the battle runs now (BattleUnit keeps its breathing at the same pace).
func speed_factor() -> float:
	return BattleSettings.anim_speed * (BattleSettings.HURRY if hurrying else 1.0)


func _exit_tree() -> void:
	Engine.time_scale = _base_time_scale
	BattleUnit.time_factor = 1.0
	Combatant.battle_place = []  # step 22a: the traits' place bonuses end with the battle
	Combatant.battle_faction = ""
	Combatant.battle_region = -1


## Step 22a: tells the traits where this battle is (GameData.TRAIT_PLACES): its climate, its ground, the undead or
## people as the enemy, and the region (Homesick; -1 in a standalone battle).
func _set_trait_place(terrain_kind: String) -> void:
	var climate := str(Game.pending_battle.get("climate", Game.debug_battle_climate))
	var faction := str(Game.pending_battle.get("faction", Game.debug_enemy_faction))
	var place: Array = [climate, terrain_kind]
	if faction == "undead" or faction == "drowned":  # (step 41j: they are dead too)
		place.append("undead")
	elif faction == "goblins":
		place.append("goblins")  # step 22b: the Rat-catcher's
	elif GameData.BEAST_FACTIONS.has(faction):
		place.append("beasts")
	elif GameData.PEOPLE_FACTIONS.has(faction):
		place.append("people")
	Combatant.battle_place = place
	Combatant.battle_faction = faction
	Combatant.battle_region = int(Game.pending_battle.get("region", Game.region_here())) if campaign else -1


## Step 22a: allies next to "u" at "cell" (people only, not fleeing), for Lone wolf and Shoulder to shoulder.
func allies_next_to(u: BattleUnit, cell := NO_CELL) -> int:
	var at := u.cell if cell == NO_CELL else cell
	var n := 0
	for dir in BattleGrid.DIRS:
		var other := unit_at(at + dir)
		if other != null and other != u and other.team == u.team and other.is_alive() and not other.is_fleeing() \
				and not other.data.is_object():
			n += 1
	return n


## Step 22a: the Defense Lone wolf and Shoulder to shoulder give "u" standing at "cell".
func trait_position_defense(u: BattleUnit, cell := NO_CELL) -> int:
	if u.data.has_trait("lone_wolf"):
		var n := allies_next_to(u, cell)
		if n == 0:
			return GameData.LONE_WOLF_DEFENSE
		if n >= GameData.LONE_WOLF_CROWD:
			return -GameData.LONE_WOLF_DEFENSE
	elif u.data.has_trait("shoulder_to_shoulder"):
		return mini(GameData.SHOULDER_DEFENSE_MAX, GameData.SHOULDER_DEFENSE * allies_next_to(u, cell))
	return 0


## Tab and Enter are caught before the interface: otherwise a button that has focus (the last one clicked)
## would take them, Tab to move the focus and Enter to press it.
func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or hud == null:
		return
	if state == State.PLACING and (event as InputEventKey).keycode == KEY_TAB and not hud.is_dialog_open():
		_next_to_place(-1 if event.shift_pressed else 1)  # step 36e
		get_viewport().set_input_as_handled()
		return
	if not my_turn() or hud.is_dialog_open():
		return
	var key := (event as InputEventKey).keycode
	if key == KEY_TAB:
		_cycle_target(-1 if event.shift_pressed else 1)  # held down, it keeps cycling
		get_viewport().set_input_as_handled()
	elif (key == KEY_ENTER or key == KEY_KP_ENTER) and not event.echo:
		get_viewport().set_input_as_handled()
		_on_enter()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and _drag_button != 0:
		# Step 34-0: a right or middle drag moves the view (close up).
		if not _dragged and (event as InputEventMouseMotion).position.distance_to(_drag_from) >= DRAG_START:
			_dragged = true
		if _dragged:
			pan_by(-(event as InputEventMouseMotion).relative)
	if event is InputEventMouseMotion:
		if _key_target != null and (event as InputEventMouseMotion).relative.length() > 0.5:
			_key_target = null  # the mouse takes over again
		_update_hover()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
		step_zoom(1, (event as InputEventMouseButton).position)  # step 34-0: closer, where the mouse is
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		step_zoom(-1, (event as InputEventMouseButton).position)  # farther, to the whole board
	elif event is InputEventMouseButton and (event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_MIDDLE):
		if event.pressed:
			_drag_button = event.button_index
			_drag_from = (event as InputEventMouseButton).position
			_dragged = false
		elif event.button_index == _drag_button:
			var was_drag := _dragged
			_drag_button = 0
			_dragged = false
			if not was_drag and event.button_index == MOUSE_BUTTON_RIGHT:
				_on_right_click()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_board_click(_mouse_cell())
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and picked_action() != "" \
			and my_turn() and not hud.is_dialog_open():
		_cancel_aiming()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F1:
			if state != State.ENDED:
				hud.toggle_keys()
		elif event.keycode == KEY_SPACE:
			if not hud.got_tip():  # step 39b: Space closes a tip first
				_on_end_turn_requested()
		elif event.keycode == KEY_W:
			_on_wait_requested()
		elif event.keycode == KEY_O:
			_on_own_requested()  # step 44d
		elif event.keycode == KEY_M and grid.in_bounds(_mouse_cell()):
			Game.net.point_at(Vector2(_mouse_cell()))  # step 40f
		elif event.keycode == KEY_Z:
			set_zoom(0.0 if close_up() else float(zoom_steps()[1]) if zoom_steps().size() > 1 else 1.0)  # step 34-0: the whole board, or a step closer
		elif event.keycode == KEY_C:
			look_at_unit(current)  # step 44b
		elif event.keycode >= KEY_0 and event.keycode <= KEY_9 and my_turn():
			var list := abilities_for(current)
			var index: int = event.keycode - KEY_1 if event.keycode != KEY_0 else 9  # 0: the tenth (step 18e)
			if index < list.size():
				_on_ability_requested(list[index]["id"])


## A right click that did not drag the view: takes the picked action back, or else opens the sheet of whoever is there.
func _on_right_click() -> void:
	if picked_action() != "":
		_cancel_aiming()  # a right click takes the picked action back, before it opens any sheet
		return
	# Anyone's full sheet, at any moment: it changes nothing in the fight.
	var who := shown_unit_at(_mouse_cell())
	if who != null and state != State.ENDED:
		hud.open_sheet(who)


## The tile under the mouse; none (-1, -1) outside the view of the board (step 34-0: the board runs on under the panels).
func _mouse_cell() -> Vector2i:
	var p := Game.screenshot_mouse if Game.screenshot_mouse.x >= 0.0 else get_global_mouse_position()  # --mouse=X,Y (screenshots)
	if not view_rect.has_point(p):
		return Vector2i(-1, -1)
	return grid.world_to_cell(screen_to_board(p))


func _on_board_click(cell: Vector2i) -> void:
	if state == State.PLACING and grid.in_bounds(cell) and not hud.is_dialog_open():
		_place_click(cell)  # step 36e
		return
	if not my_turn() or not grid.in_bounds(cell) or hud.is_dialog_open():
		return
	if is_area(picked_action()) and can_use_ability(current, picked_action()):
		_aim_area(cell)  # step 18b: a tile, not an enemy, is picked
		return
	var target := shown_unit_at(cell)  # step 34a: a hidden enemy's tile is an empty tile, as far as the player knows
	if kind_of(picked_action()) == "step" and can_use_ability(current, picked_action()):  # step 18e
		if pick_cells(current, picked_action()).has(cell):
			_use_at(picked_action(), null, cell)
		else:
			hud.set_hint(tr("Only a free tile next to them.") if not Flasks.POTS.has(picked_action()) else Flasks.tooltip(self, current, picked_action(), cell))
		return
	if target != null and kind_of(picked_action()) == "ally" and target.team == current.team:
		_strike(target)
		return
	if target != null and target.team != current.team:
		_strike(target)  # with the picked action; none picked, it only says so
		return
	if target == null and reachable.has(cell) and cell != current.cell:
		_order({"do": "move", "cell": [cell.x, cell.y]})


## The attack the player picked for the acting unit (step 17a), if it still has it; "" if none.
func picked_action() -> String:
	if current == null or current.picked == "" or not actions_of(current).has(current.picked):
		return ""
	return current.picked


## Attacks "target" with the picked action, on the player's order: at once if it is in reach, otherwise (a plain
## blow only) after walking to the best tile to strike from (strike_plan). A way that gives an enemy a free attack
## asks first. With no action picked, it only says to pick one (the owner's rule: the action first, then the target).
func _strike(target: BattleUnit) -> void:
	if not my_turn() or hud.is_dialog_open() or target == null or not units.has(target):
		return
	var id := picked_action()
	if id == "":
		hud.set_hint(tr("Pick an action first: its button below, or its key (1, 2...). Then click the enemy."))
		return
	if is_area(id) and can_use_ability(current, id):
		_aim_area(target.cell)
		return
	if ability_targets(current, id).has(target):
		var reason := ability_block_reason(current, id)
		if reason != "":
			hud.set_hint(reason)
			return
		if kind_of(id) == "ally":
			_use_at(id, target)
			return
		_use_at(id, target)
		return
	if not is_main_blow(current, id):
		hud.set_hint(tr("%s: pick one of their own side next to them.") % GameData.action_name(id) if kind_of(id) == "ally" \
			else tr("%s cannot reach them from here.") % GameData.action_name(id))
		return
	var plan := strike_plan(current, target)
	if plan.is_empty():
		return
	var threats: Array = plan["risk"]["threats"]
	if threats.is_empty():
		_order_strike(target)
		return
	var parts: Array = []
	for t in threats:
		parts.append("%s (%d%%)" % [t[0].data.display_name, t[1]])
	hud.ask(tr("Walk into a free attack?"),
		tr("On the way to %s, a free attack comes from %s. If it hits, the move stops there and the blow may not happen.") \
			% [target.data.display_name, ", ".join(parts)] + "".join(_hold_lines(threats).map(func(line): return "\n" + line)),
		tr("Go anyway"), tr("Stay"), _order_strike.bind(target))


## Step 18b: shoots the picked area action at this tile, asking first if it would fall on the company's own side. The pick
## is taken back after it, so that the next click on an empty tile walks again.
func _aim_area(cell: Vector2i) -> void:
	var id := picked_action()
	if not in_range(current, cell, current.cell):
		hud.set_hint(tr("%s cannot reach that tile from here.") % GameData.action_name(id))
		return
	if fog and not sees(current, cell):  # step 34c: the volley falls where the shooter sees
		hud.set_hint(tr("They cannot see that tile."))
		return
	var struck := area_targets(current, cell)
	if struck.filter(func(o): return shown(o)).is_empty():
		hud.set_hint(tr("Nobody there to shoot at."))
		return
	var friends := struck.filter(func(u): return u.team == current.team)
	if friends.is_empty():
		_use_at(id, null, cell)
		return
	var names: Array = friends.map(func(u): return "%s (%d%%)" % [u.data.display_name, ability_chance(current, id, u)])
	hud.ask(tr("Shoot at your own?"), tr("The arrows would fall on %s too.") % ", ".join(names),
		tr("Shoot anyway"), tr("Hold"), _use_at.bind(id, null, cell))


## Orders the action at a fighter or at a tile.
func _use_at(id: String, target: BattleUnit, cell := NO_CELL) -> void:
	var o := {"do": "use", "id": id}
	if target != null:
		o["target"] = number_of(target)
	if cell != NO_CELL:
		o["cell"] = [cell.x, cell.y]
	_order(o)


func _order_strike(target: BattleUnit) -> void:
	_order({"do": "strike", "target": number_of(target)})


# ------------------------------------------------------------------ orders (step 40c, BattleOrder)

## The battle written down as it goes (BattleRecord; null: --fast, and the tests' bare battles), and the record it is
## playing again (null: played by hand).
var record: BattleRecord = null
var keep_record := false  # (the tests: with --fast too)
var replay: BattleReplay = null
## Every fighter who has stood on this field, in the order they came: number 1 is the first.
var numbered: Array = []


## A fighter's number: given as they come (put, Mechanics.summon), so it is the same on every PC.
func number_of(u: BattleUnit) -> int:
	if u.number == 0:
		numbered.append(u)
		u.number = numbered.size()
		u.on_moved = settle_fog
	return u.number


func unit_numbered(n: int) -> BattleUnit:
	return numbered[n - 1] if n >= 1 and n <= numbered.size() and is_instance_valid(numbered[n - 1]) else null


## Before the battle begins: it will be this record played again.
func play_again(what: Dictionary) -> void:
	BattleRecord.restore(what["start"])
	replay = BattleReplay.new(self, what)
	add_child(replay)


## An order from the mouse or the keyboard, for whoever acts. None while a record is playing.
func _order(o: Dictionary) -> void:
	if replay != null:
		return
	if current != null and not o.has("unit"):
		o["unit"] = number_of(current)
	if link != null:
		link.order(o)  # step 40d
	else:
		give_order(o)


## The one way in for every order of a player's, wherever it comes from: checked, written down, played. "by": who gives it
## (Players.HERE: whoever sits at this PC). False: refused, and nothing has changed.
func give_order(raw: Dictionary, by := Players.HERE) -> bool:
	var o := BattleOrder.clean(raw)
	if order_refusal(o, by) != "":
		return false
	if record != null:
		record.orders.append(o)
	if link != null:
		link.took(o)
	_play_order(o)
	return true


## Why an order cannot be played now ("" = it can). Not shown to the player: the board and the buttons say so in their own words, before.
func order_refusal(o: Dictionary, by := Players.HERE) -> String:
	if o.is_empty():
		return "not an order"
	var kind := str(o["do"])
	var placing := kind == "place" or kind == "begin"
	if state != (State.PLACING if placing else State.PLAYER_INPUT):
		return "not now"
	var u := unit_numbered(int(o.get("unit", 0)))
	if kind != "begin" and (u == null or not units.has(u) or not u.is_company()):
		return "no such fighter"
	if not placing and u != current:
		return "not their turn"
	if not Players.may_order(by, kind, u.data if u != null else null):
		return "not this player's"
	var cell := BattleOrder.cell_of(o)
	var target := unit_numbered(int(o.get("target", 0)))
	match kind:
		"place":
			return ambush.place_block_reason(u, cell)
		"move":
			return "" if cell != u.cell and _walkable_now(u).has(cell) else "cannot walk there"
		"strike":
			return "" if target != null and units.has(target) and side_sees(u.team, target) and not strike_plan(u, target).is_empty() else "cannot reach them"
		"bag":
			var index := int(o["index"])
			return "" if index >= 0 and index < u.data.bag.size() and can_use_ability(u, GameData.BAG_ACTION) \
				and u.data.bag_swap_block_reason(index, true) == "" else "cannot take that out"
		"wait":
			return "" if _can_wait(u) else "cannot wait"
		"use":
			return _use_refusal(u, str(o["id"]), target, cell)
	return ""


func _use_refusal(u: BattleUnit, id: String, target: BattleUnit, cell: Vector2i) -> String:
	if kind_of(id) == "bag" or not can_use_ability(u, id):
		return "cannot use that"
	if is_area(id):
		return "" if in_range(u, cell, u.cell) and (not fog or sees(u, cell)) and not area_targets(u, cell).is_empty() else "cannot aim there"
	if kind_of(id) == "step":
		return "" if pick_cells(u, id).has(cell) else "not that tile"
	if ability_needs_target(id):
		return "" if target != null and units.has(target) and ability_targets(u, id).has(target) else "not at them"
	return ""


func _walkable_now(u: BattleUnit) -> Dictionary:
	return move_flood(u, move_steps(u, u.ap))


## Plays an order that has been checked: the same on every PC, from what the rules know and nothing of the screen's.
func _play_order(o: Dictionary) -> void:
	var u := unit_numbered(int(o.get("unit", 0)))
	var cell := BattleOrder.cell_of(o)
	var target := unit_numbered(int(o.get("target", 0)))
	match str(o["do"]):
		"place":
			ambush.place(u, cell)
			if current == u:
				_pick_to_place(u)
			else:
				grid.set_highlights(ambush.places_for(current), [], {})  # (step 40d: a friend placed theirs)
			return
		"begin":
			_placed()
			return
		"retreat":
			_retreat()
			return
	state = State.BUSY
	match str(o["do"]):
		"auto":  # step 44d
			_ai_turn = true
			u.picked = ""
			hud.set_player_controls(false, false)
			grid.clear_highlights()
			await ai.take_turn(u)
			_ai_turn = false
			_end_turn()
			return
		"wait":
			u.has_waited = true
			turn_queue.append(u)
			hud.log_message(tr("%s waits for the right moment.") % _name_bb(u))
			_end_turn()
			return
		"end":
			_end_turn()
			return
		"move":
			await perform_move(u, BattleGrid.path_to(_walkable_now(u), cell))
		"strike":  # walks the plan's path, then strikes if the target is still in reach (a free attack may have stopped it)
			await perform_move(u, strike_plan(u, target)["path"])
			if u.is_alive() and units.has(u) and units.has(target) and can_attack(u, target, u.cell):
				await perform_attack(u, target)
		"bag":
			swap_from_bag(u, int(o["index"]))
		"use":
			var id := str(o["id"])
			await use_ability(u, id, target, cell)
			if is_area(id) or ["step", "ally"].has(kind_of(id)):
				u.picked = ""  # picked for once: the next click on an empty tile walks again
	_after_player_action()


func _note_print() -> void:
	if record != null:
		record.note_print(self)


## The enemies "u" can strike this turn, the best first: those in reach now (by hit chance), then those it
## can walk to first (by the chance from there). What Tab cycles through. With an action other than the plain blow
## picked (step 17a): the enemies that action reaches from here, by its chance.
func strike_targets(u: BattleUnit) -> Array:
	var now: Array = []
	var later: Array = []
	var id := u.picked if u != null and actions_of(u).has(u.picked) else ""
	if id != "" and not is_main_blow(u, id):
		for e in ability_targets(u, id):
			if side_sees(u.team, e):  # step 34a: only those in sight
				now.append([e, ability_chance(u, id, e)])
		now.sort_custom(func(a, b): return a[1] > b[1])
		return now.map(func(pair): return pair[0])
	for e in enemies_of(u):
		var enemy: BattleUnit = e
		if not side_sees(u.team, enemy):
			continue  # step 34a: Tab picks only enemies in sight
		if can_attack(u, enemy, u.cell):
			now.append([enemy, hit_chance(u, enemy, u.cell)])
			continue
		var plan := strike_plan(u, enemy)
		if not plan.is_empty():
			later.append([enemy, int(plan["chance"])])
	var by_chance := func(a, b): return a[1] > b[1]
	now.sort_custom(by_chance)
	later.sort_custom(by_chance)
	return (now + later).map(func(pair): return pair[0])


## Tab (step 1) or Shift+Tab (step -1): the next enemy to strike, shown as if hovered.
func _cycle_target(step: int) -> void:
	if not my_turn() or hud.is_dialog_open():
		return
	var list := strike_targets(current)
	if list.is_empty():
		_key_target = null
		hud.set_hint(tr("No enemy can be struck this turn."))
		return
	var index := list.find(_key_target)
	if index < 0:
		index = 0 if step > 0 else list.size() - 1
	else:
		index = posmod(index + step, list.size())
	_key_target = list[index]
	_update_hover()


## Enter: attacks the enemy Tab picked, or else the one under the mouse, with the picked action (_strike).
func _on_enter() -> void:
	if not my_turn() or hud.is_dialog_open():
		return
	var target := _key_target if _key_target != null and units.has(_key_target) else shown_unit_at(_mouse_cell())
	if target != null and (target.team != current.team or kind_of(picked_action()) == "ally"):
		_strike(target)


func _after_player_action() -> void:
	if _check_battle_end():
		return
	if _key_target != null and not units.has(_key_target):
		_key_target = null
	if current.resting:  # step 19c: catching their breath ended the turn
		await get_tree().create_timer(0.25).timeout
		_end_turn()
		return
	if not _can_still_act(current):
		# Fallen, fled or panicking: the turn always ends. Otherwise, only if the option says so.
		var must := not current.is_alive() or not units.has(current) or current.is_fleeing()
		if must or (BattleSettings.auto_end_turn and replay == null and plays_here(current)):
			await get_tree().create_timer(0.25).timeout
			if must:
				_end_turn()
				return
			# Step 40c: the option is this player's own, so what it does is an order like any other.
			state = State.PLAYER_INPUT
			_order({"do": "end"})
			return
		_await_order()
		if my_turn():
			hud.set_hint(tr("%s has nothing left to do: Space ends the turn.") % current.data.display_name)
		return
	_await_order()


func _on_end_turn_requested() -> void:
	if state == State.PLACING and not hud.is_dialog_open():
		_end_placing()  # step 36e
		return
	if not my_turn() or hud.is_dialog_open():
		return
	_order({"do": "end"})


func _on_wait_requested() -> void:
	if not my_turn() or not _can_wait(current) or hud.is_dialog_open():
		return
	_order({"do": "wait"})


## The player confirmed the retreat in the UI dialog.
func _on_retreat_requested() -> void:
	if state != State.PLAYER_INPUT or (link != null and not link.hosting):  # (step 40d: the captain's, in anybody's turn)
		return
	_order({"do": "retreat"})


## Action button (or key 1, 2...) on the player's turn. An attack is picked (step 17a): it stays picked, also on
## that fighter's next turns, until another is picked or it is taken back (its key again, Esc, a right click); a
## click on an enemy then uses it. The rest (a stance, a shout, a Roundhouse) happen at once.
func _on_ability_requested(id: String) -> void:
	if not my_turn() or hud.is_dialog_open() or not actions_of(current).has(id):
		return
	if ability_needs_target(id):
		if picked_action() == id:
			_cancel_aiming()
			return
		current.picked = id  # the enemy Tab chose stays chosen: Enter then strikes it with this
		_refresh_player_view()
		hud.set_hint((tr("%s picked: click the tile it should fall on. Esc or a right click takes it back.") if is_area(id) \
			else tr("%s picked: click a free tile next to them. Esc or a right click takes it back.") if kind_of(id) == "step" \
			else tr("%s picked: click one of their own side next to them. Esc or a right click takes it back.") if kind_of(id) == "ally" \
			else tr("%s picked: click an enemy (or Tab, then Enter). Esc or a right click takes it back.")) % GameData.action_name(id))
		return
	if not can_use_ability(current, id):
		return
	if kind_of(id) == "bag":  # step 23h-1: a window asks which item
		hud.open_bag(current.data.display_name, bag_entries(current), ability_ap(current, id))
		return
	_order({"do": "use", "id": id})


## Step 23h-1: an item picked in the Bag window.
func _on_bag_swap_requested(index: int) -> void:
	if not my_turn():
		return
	_order({"do": "bag", "index": index})


func _on_restart_requested() -> void:
	if link != null and not link.hosting:  # step 40d: the campaign is the captain's
		Game.net.back_to_waiting()
		return
	if replay != null:  # step 40c: a recorded battle belongs to no campaign
		Game.debug_replay = ""
		Game.pending_battle = {}
		get_tree().change_scene_to_file.call_deferred(Game.MENU_SCENE)
		return
	if campaign:
		Game.finish_battle(_outcome, {
			"items": _loot_items,
			"promoted": _promoted,
			"injured": _injured,
			"enemies_left": _enemies_left(),
			"allies_fallen": allies_count() - allies_standing(),
			"vip_fallen": _vip_fallen,
			"bounty": _bounty,  # step 18g
			"animals": _animals,  # step 43a
			"caught": caught if _keeps_caught() else null,  # step 43d
			"kills": _company_deeds("kills"),  # step 22a: Blood-hungry
			"hurt": _company_deeds("taken").keys(),  # step 22a: Grudge-keeper
		})
	else:
		get_tree().reload_current_scene()


## Recomputes the blue (movement) and red (attack) tiles of the current turn.
func _refresh_player_view() -> void:
	var danger := zoc_cells(current)
	reachable = move_flood(current, move_steps(current, current.ap))
	var move_cells: Array = reachable.keys()
	move_cells.erase(current.cell)
	# In red: the enemies the picked attack strikes from here (none picked: the plain blow's).
	var attack_cells: Array = []
	var id := picked_action()
	if is_area(id) and can_use_ability(current, id):
		move_cells = []  # step 18b: with a tile to aim at, a click shoots, it does not walk
	if kind_of(id) == "step" and can_use_ability(current, id):  # step 18e: the tiles to slip to; whom it may help
		move_cells = pick_cells(current, id)
	elif kind_of(id) == "ally":
		if can_use_ability(current, id):
			move_cells = ability_targets(current, id).map(func(e): return e.cell)
	elif id != "" and not is_main_blow(current, id):
		if ability_ap(current, id) <= current.ap:
			attack_cells = ability_targets(current, id).map(func(e): return e.cell)
	else:
		for e in enemies_of(current):
			if can_attack(current, e, current.cell):
				attack_cells.append(e.cell)
	grid.set_highlights(move_cells, attack_cells, danger)
	grid.set_active_cell(current.cell)
	var abilities := abilities_for(current)
	for a in abilities:
		a["reason"] = ability_block_reason(current, a["id"])
		a["picked"] = a["id"] == id
		# An attack can be picked even when it cannot strike from here yet (it waits for a target, or a plain blow
		# walks first): why it cannot strike now is only a note on its button.
		if a["target"] and not current.is_fleeing() and action_ammo_reason(current, a["id"]) == "":  # step 23h-2: no arrows, no pick
			a["note"] = a["reason"]
			a["reason"] = ""
	hud.set_abilities(abilities)
	hud.refresh()
	_refresh_overlay()
	_update_hover()


## The Alt overlay: the red tint on the tiles the enemies can strike next turn, and the odds over them
## (drawn by _draw_overlay). Recomputed whenever Alt goes down and at each turn and action while held.
func _refresh_overlay() -> void:
	if overlay == null:
		return
	grid.set_threat_cells(enemy_reach_cells(GameData.TEAM_PLAYER) if _alt_shown and state != State.ENDED else {})
	overlay.queue_redraw()


## Over each enemy, on the player's turn with Alt held: the chance to hit them from where the acting
## man stands and the damage of a blow; bright with a gold frame if he can strike them now.
## Step 40f: the tiles the players point at: [tile, whose, seconds left]. Only drawn: no rule knows of them.
var _marks: Array = []
const MARK_SECONDS := 4.0


func show_mark(cell: Vector2i, player: int) -> void:
	if not grid.in_bounds(cell):
		return
	_marks.append([cell, player, MARK_SECONDS])
	var there := shown_unit_at(cell)
	hud.log_message("[color=#%s]%s[/color]" % [Players.color(player).to_html(false), tr("%s points at %s.") % [Players.name_of(player), there.data.display_name] if there != null \
		else tr("%s points at a tile.") % Players.name_of(player)])


func _marks_tick(real_delta: float) -> void:
	if _marks.is_empty():
		return
	for mark in _marks:
		mark[2] -= real_delta
	_marks = _marks.filter(func(mark): return mark[2] > 0.0)
	overlay.queue_redraw()


func _draw_marks() -> void:
	for mark in _marks:
		for k in 2:
			var phase := fposmod((MARK_SECONDS - mark[2]) * 1.1 + k * 0.5, 1.0)
			overlay.draw_arc(grid.cell_rect(mark[0]).get_center(), 14.0 + 40.0 * phase, 0.0, TAU, 48,
				Color(Players.color(mark[1]), (1.0 - phase) * minf(1.0, mark[2])), 4.0, true)


func _draw_overlay() -> void:
	_draw_marks()
	if not _alt_shown or state != State.PLAYER_INPUT or current == null:
		return
	# Two short lines (the chance, the damage) so the labels of enemies side by side don't overlap.
	var font := ThemeDB.fallback_font
	var inv := 1.0 / zoom  # step 34-0: the labels keep their size when the whole board shows at half size
	for e in enemies_of(current):
		var u: BattleUnit = e
		if not shown(u):
			continue  # step 34a
		var dmg := damage_range(current, u)
		var chance := "%d%%" % hit_chance(current, u, current.cell)
		var damage := "%d-%d" % [dmg.x, dmg.y]
		var ready := can_attack(current, u, current.cell)
		var w := maxf(font.get_string_size(chance, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x,
			font.get_string_size(damage, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x)
		var bottom := u.position + Vector2(0, u.bar_top() - 4.0)
		overlay.draw_set_transform(bottom, 0.0, Vector2(inv, inv))
		var box := Rect2(Vector2(-w / 2.0 - 4.0, -34.0), Vector2(w + 8.0, 32.0))
		overlay.draw_rect(box, Color(0.05, 0.03, 0.03, 0.85))
		overlay.draw_rect(box, Color(0.95, 0.76, 0.3) if ready else Color(0.42, 0.35, 0.28), false, 1.5)
		overlay.draw_string(font, Vector2(box.position.x, -19.0), chance, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 16,
			Color(1.0, 0.92, 0.7) if ready else Color(0.7, 0.66, 0.6))
		overlay.draw_string(font, Vector2(box.position.x, -5.0), damage, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 13,
			Color(1.0, 0.55, 0.45) if ready else Color(0.62, 0.5, 0.46))
	overlay.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The mouse went over a portrait in the turn order (or left it: null): light that unit up on the board.
## A portrait in the turn order, or a name in the log, is hovered (null: no longer). The fallen and the fled
## are not lit up.
func _on_queue_hovered(u: BattleUnit) -> void:
	_queue_hover = u if u != null and is_instance_valid(u) and units.has(u) else null
	for other in units:
		other.set_highlighted(other == _queue_hover)
	if _queue_hover != null:
		hud.show_unit(_queue_hover)
	elif current != null and is_instance_valid(current):
		hud.show_unit(current)


func _update_hover() -> void:
	if grid == null:
		return
	if _key_target != null and (not units.has(_key_target) or state != State.PLAYER_INPUT):
		_key_target = null
	# The enemy Tab picked stands in for the mouse; its tooltip sits by it.
	var cell := _key_target.cell if _key_target != null else _mouse_cell()
	var anchor := board_to_screen(_key_target.position) + Vector2(24, -70) if _key_target != null else Vector2(-1, -1)
	if not grid.in_bounds(cell):
		grid.set_hover(Vector2i(-1, -1), [])
		hud.set_tooltip("")
		hud.highlight_in_queue(null)
		if _queue_hover == null:
			hud.show_unit(current)
		return

	var hovered := shown_unit_at(cell)  # step 34a: nobody there, as far as the player knows, if hidden
	hud.show_unit(hovered if hovered != null else current)
	hud.highlight_in_queue(hovered)

	var tip := ""
	var path: Array = []
	var risky: Array = []
	var area: Array = []  # step 18b: the tiles a picked Rain of arrows would fall on
	if state == State.PLACING and current != null:
		tip = _place_tip(cell, hovered)  # step 36e
	if my_turn():
		var id := picked_action()
		if is_area(id) and can_use_ability(current, id):
			tip = _area_tooltip(current, id, cell)
			if in_range(current, cell, current.cell):
				area = area_cells(cell)
		elif Flasks.POTS.has(id) and can_use_ability(current, id):  # step 42c
			tip = Flasks.tooltip(self, current, id, cell)
			if pick_cells(current, id).has(cell):
				area = area_cells(cell)
		elif kind_of(id) == "step" and can_use_ability(current, id) and hovered == null:
			tip = _animal_tooltip(id, cell) if id in ["unleash", "unleash_second", "fetch"] else tr("Only a free tile next to them.") if not pick_cells(current, id).has(cell) \
				else tr("%s: here, for the first enemy to step on it.") % GameData.action_name(id) if id == "set_a_snare" \
				else tr("%s: here, and nobody gets a free attack.") % GameData.action_name(id)
		elif kind_of(id) == "ally" and hovered != null and hovered.team == current.team:
			tip = _friend_tooltip(current, id, hovered)  # step 18e
		elif hovered != null and hovered.team != current.team and id != "" and not is_main_blow(current, id):
			tip = _action_tooltip(current, id, hovered)  # step 17a: the picked action's odds
		elif hovered != null and hovered.team != current.team:
			var plan := {} if can_attack(current, hovered, current.cell) else strike_plan(current, hovered)
			if not plan.is_empty():
				path = plan["path"]
				risky = plan["risk"]["risky"]
				tip = _approach_tooltip(current, hovered, plan)
			else:
				tip = _attack_tooltip(current, hovered)
				if not in_range(current, hovered.cell, current.cell) and current.ap >= current.data.attack_ap() \
						and not current.is_fleeing():
					tip += "\n" + tr("Out of reach this turn.")
			if id == "" and not current.is_fleeing():
				tip += "\n" + tr("Pick an action first (1, 2...), then click.")
		elif hovered == null and reachable.has(cell) and cell != current.cell:
			path = BattleGrid.path_to(reachable, cell)
			var cost := move_cost(current, path_steps(current, path))
			var verb := tr("Fly") if current.data.can_fly() else tr("Move")
			tip = tr("%s %d tile(s)\nCost: %d AP (%d left)") % [verb, path.size(), cost, current.ap - cost]
			var free := mini(current.free_steps, path.size())
			if free > 0:
				tip += "\n" + tr("Gallop: %d free tile(s)") % free
			var tiring := fatigue_line(current, walk_fatigue(current, path.size()))  # step 19c
			if tiring != "":
				tip += "\n" + tiring
			var risk := path_risk(current, path)
			risky = risk["risky"]
			if not risk["threats"].is_empty():
				var parts: Array = []
				for t in risk["threats"]:
					parts.append("%s (%d%%)" % [t[0].data.display_name, t[1]])
				tip += "\n" + tr("Free attack from: %s\nIf it hits, the move is interrupted.") % ", ".join(parts)
				for line in _hold_lines(risk["threats"]):
					tip += "\n" + line
			if risk["halted_by"] != null:  # step 18g
				tip += "\n" + _halt_line(risk["halted_by"])
			if path_steps(current, path) > path.size():  # step 38a
				var webbed := path.any(func(c): return mech.ground_for(current, c) == "web")
				tip += "\n" + (tr("Web on the way: %d more AP.") if webbed else tr("Mud on the way: %d more AP.")) % (cost - move_cost(current, path.size()))
			if _snare_line(current, path) != "":  # step 18g-2
				tip += "\n" + _snare_line(current, path)
	# Step 21d: with nothing else to say, a unit's marks, or what the tile is.
	if tip == "" and hovered != null:
		tip = hud.marks_tip(hovered)
	if hovered != null and pack_line(hovered) != "":
		tip += ("\n" if tip != "" else "") + pack_line(hovered)  # step 43d
	if hovered != null and hovered.low and area.is_empty():
		area = watch_cells(hovered)  # step 36a: where they are seen from
	if hovered == null:
		var ground := tile_tip(cell, current.team if current != null else GameData.TEAM_PLAYER)
		if ground != "":
			tip = ground if tip == "" else tip + "\n" + ground
	grid.set_hover(cell, path, risky)
	if not area.is_empty():
		grid.set_area(area)
	hud.set_tooltip(tip, anchor)


## Step 43d, Reads the pack: whom an enemy beast means to go for next, in words, for a company with such a houndsman on the field ("" otherwise). Worked out
## once for each order given: the mouse asks every frame.
var _pack_lines := {}
var _pack_key := []


func pack_line(u: BattleUnit) -> String:
	if u.team == GameData.TEAM_PLAYER or GameData.kit_race(u.data.kit_id) != "beast" or not u.is_alive() or u.is_fleeing() or state == State.BUSY or state == State.PLACING \
			or not units.any(func(o): return o.is_company() and o.is_alive() and not o.is_fleeing() and o.data.knows("reads_the_pack")):
		return ""
	var key := [round_number, current, current.cell if current != null else NO_CELL, current.ap if current != null else 0, units.size()]
	if key != _pack_key:
		_pack_key = key
		_pack_lines = {}
	if not _pack_lines.has(u):
		var prey := ai.prey_of(u)
		_pack_lines[u] = tr("Reads the pack: it does not know where anybody is.") if prey == null else tr("Reads the pack: it means to go for %s.") % prey.data.display_name
	return _pack_lines[u]


## Step 21d: what a tile under the mouse is and does: a tree or a rock (in the way, and between a shot and its target),
## a perch for flyers, the team's own snare ("" for open ground).
func tile_tip(cell: Vector2i, team: int) -> String:
	var lines: Array = []
	var what := str(grid.obstacles.get(cell, ""))
	if what == "hut" and bridge != null:  # step 46c
		lines.append(tr("The hut by the bridge. Nobody can stand here."))
		if camp is BattleHut and not (camp as BattleHut).sleepers().is_empty():
			lines.append(tr("Asleep before it: %d. The fight does not wake them. Something thrown at the hut does, or a hand on the shoulder, smelling salts, a din within %d tiles, a war horn.") % [(camp as BattleHut).sleepers().size(), GameData.DIN_RANGE])
		return "\n".join(lines)
	if what == "brazier":
		return tr("A brazier. Whoever stands beside it can take a brand, and whoever stands beside a friend with one can light theirs at it.")
	if what == "flames":  # step 46a
		return tr("The burning river. Nobody walks into it; whoever is pushed in loses %d to %d Health, whatever the armor, and their armor drops a condition. The heads hang over it.") % [BattleBridge.SCORCH.x, BattleBridge.SCORCH.y]
	if what == "body":
		lines.append(tr("The Chudo-Yudo's body: no blade does it any harm that matters. Its heads reach %d tiles from it. Every other round it heaves itself a tile nearer and shoves back whoever stands before it, and all those behind them. Somebody who cannot be moved, with their heels in the mud or on spiked shoes, holds it for %d fatigue. %d tiles more, and it is over the bridge.") % [BattleBridge.NECK, BattleBridge.HOLD_BREATH, bridge.front - BattleBridge.RIVER.x + 1])
		var open := bridge.open_stumps().size()
		if open > 0 and bridge.regrows():  # step 46b
			lines.append(tr("Open stumps: %d. Each grows a head again when its number runs out. Somebody with a brand, before the breast in the stump's row or the next, burns it for 4 AP and it stays a stump; a fire pot broken on it does the same.") % open)
		elif open > 0:
			lines.append(tr("Open stumps: %d. With the fiery finger gone, no head comes out of them again.") % open)
		return "\n".join(lines)
	if what == "pool":  # step 41d
		lines.append(tr("Deep water: nobody can stand here, but everybody sees, shoots and reaches over it, and flyers cross it."))
	elif what != "":
		var name: String = {"tree": tr("A tree"), "rock": tr("A rock"), "fence": tr("A fence"), "hut": tr("A hut"), "crates": tr("Stacked crates")}.get(what, what)
		lines.append(tr("%s: nobody can stand here, and no shot or reach longer than one tile passes it.") % name)
		if what == "tree":
			lines.append(tr("The Forest-born shoot through trees."))
		if grid.is_perch(cell):
			lines.append(tr("A flyer can land on it and fight from up there."))
	if grid.snares.has(cell) and int(grid.snares[cell]) == team:
		lines.append(tr("Your snare: the first enemy to step here is caught."))
	lines.append_array(mech.tile_lines(cell, team))  # step 38a
	if cell == grid.fire:  # step 36d
		lines.append(tr("The camp's fire: nobody stands on it, and shots pass over it. It lights %d tiles round it: whoever stands there is seen as by day, by both sides.") % BattleCamp.LIGHT)
	elif light() < 0 and grid.lit(cell):
		lines.append(tr("In the light of the fire: whoever stands here is seen as by day."))
	if team == GameData.TEAM_PLAYER and grid.veiled(cell):  # step 34a
		lines.append(tr("Out of sight: no one of the company sees this tile (too far, or trees and rocks in the way). An enemy may stand here unseen."))
	return "\n".join(lines)


## Step 43a: loosing an animal, or a dog sent to fetch, over a tile.
func _animal_tooltip(id: String, cell: Vector2i) -> String:
	var fits := pick_cells(current, id).has(cell)
	if id == "unleash" or id == "unleash_second":
		return tr("%s runs here, and acts from the next round on.") % (current.leashed if id == "unleash" else current.leashed2).display_name if fits else tr("Only a free tile it can run to within %d.") % GameData.UNLEASH_TILES
	return tr("%s runs here and back with the fallen's weapon.") % current.data.display_name if fits else tr("Only where a fallen enemy lies, within %d tiles.") % GameData.FETCH_TILES


## Step 18e: an action for one of their own side, over them: what it would do and cost, or why it cannot.
func _friend_tooltip(u: BattleUnit, id: String, target: BattleUnit) -> String:
	var lines: Array = ["%s: %s" % [GameData.action_name(id), target.data.display_name]]
	if not ability_targets(u, id).has(target):
		if id == "bind_the_wound":
			lines.append(tr("Their wound has been bound already this battle.") if target.bound else tr("Not next to them, or with no wound to bind."))
		elif id == "bitter_draught":  # step 18g-2
			lines.append(tr("Not next to them, or not tired."))
		elif id == "break_the_salts":  # step 42c
			lines.append(tr("Not next to them, or neither asleep, reeling, blinded nor tired."))
		elif id == "cut_free":  # step 38a
			lines.append(tr("Not next to them, or not in a cocoon."))
		elif id == "call_to_heel":  # step 43a
			lines.append(tr("Only their own animal, next to them."))
		elif id == "silk_bandage":  # step 43e
			lines.append(tr("Not next to it, with no wound to wrap, or wrapped already this battle."))
		elif id == "carry_them_out":
			lines.append(tr("Not next to it, or nowhere it could run is farther from the enemy."))
		elif id == "mends_the_paw":  # step 43d
			lines.append(tr("Only one of the company's animals, hurt, next to them."))
		else:
			lines.append(tr("They cannot trade places with them from here."))
		return "\n".join(lines)
	if id == "bind_the_wound":
		lines.append(tr("%d to %d Health back (%d of %d now)") % [GameData.BIND_HEALTH.x, GameData.BIND_HEALTH.y, target.data.hp, target.data.max_hp])
		if target.bleed_turns > 0:  # step 23e-2
			lines.append(tr("Stops the bleeding (%d Health a turn)") % target.bleed)
	elif id == "bitter_draught":  # step 18g-2
		lines.append(tr("%d fatigue back (%d of %d now)") % [mini(GameData.DRAUGHT_FATIGUE, target.fatigue), target.fatigue, target.max_fatigue])
	elif id == "break_the_salts":  # step 42c
		lines.append(Flasks.text(id))
	elif id == "shake_awake":  # step 36d
		lines.append(tr("On their feet at once: they act next."))
	elif id == "cut_free":  # step 38a
		lines.append(tr("Out of the cocoon: they can act again on their next turn."))
	elif id == "silk_bandage":  # step 43e
		lines.append(tr("%d Health back (%d of %d now)") % [mini(GameData.SILK_HEALTH, target.data.max_hp - target.data.hp), target.data.hp, target.data.max_hp])
	elif id == "carry_them_out":
		lines.append(Pets.action_text(id, u.data))
	elif id == "mends_the_paw":  # step 43d
		lines.append(tr("%d Health back (%d of %d now)") % [mini(GameData.PAW_HEALTH, target.data.max_hp - target.data.hp), target.data.hp, target.data.max_hp])
	elif id == "call_to_heel":  # step 43a
		lines.append(tr("Back on the leash (Health %d of %d): off the field, to be loosed again later.") % [target.data.hp, target.data.max_hp])
	else:
		lines.append(tr("They change tiles; nobody gets a free attack on either."))
	var reason := ability_block_reason(u, id)
	lines.append(tr("Cost: %d AP") % ability_ap(u, id) if reason == "" else reason)
	return "\n".join(lines)


## Step 18b: the picked area action over a tile: everyone it would shoot at, with the odds, the company's own side marked.
func _area_tooltip(u: BattleUnit, id: String, cell: Vector2i) -> String:
	var name := GameData.action_name(id)
	if not in_range(u, cell, u.cell):
		return tr("%s cannot reach that tile from here.") % name
	if fog and not sees(u, cell):
		return tr("They cannot see that tile.")  # step 34c
	var lines: Array = [name]
	for e in area_targets(u, cell).filter(func(o): return shown(o)):
		var dmg := damage_range(u, e, id)
		var line := tr("%s: %d%% to hit, %d-%d damage") % [e.data.display_name, ability_chance(u, id, e), dmg.x, dmg.y]
		lines.append(line + ("  " + tr("(your own side!)") if e.team == u.team else ""))
		if surprise_line(u, e) != "":
			lines.append(surprise_line(u, e))
			walking_there = true  # step 36b: the first of them only
	walking_there = false
	if lines.size() == 1:
		lines.append(tr("Nobody there to shoot at."))
		return "\n".join(lines)
	lines.append(tr("Cost: %d AP") % ability_ap(u, id))
	var tiring := fatigue_line(u, action_fatigue(u, id))
	if tiring != "":
		lines.append(tiring)
	lines.append(tr("Click (or Enter) to use it."))
	return "\n".join(lines)


## The picked action (other than the plain blow) over an enemy: its chance, and whether it reaches them from here.
func _action_tooltip(u: BattleUnit, id: String, target: BattleUnit) -> String:
	var name := GameData.action_name(id)
	if not ability_targets(u, id).has(target):
		if id == "noose":  # step 43d
			return "%s\n%s" % [target.data.display_name, noose_reason(u, target)]
		return "%s\n%s" % [target.data.display_name, tr("%s cannot reach them from here.") % name]
	var lines: Array = ["%s: %s" % [name, target.data.display_name]]
	var a: Dictionary = GameData.ACTIONS.get(id, {})
	lines.append_array(_guard_lines(u, id, target))  # step 38a
	if id == "noose":  # step 43d
		lines.append(tr("%d%% to catch it alive: %d%% for its kind, and %d%% for each level between them (%d and %d). A miss, and it strikes at once.") % [Taming.noose_chance(u.data, target.data),
			int(Taming.NOOSE[Pets.tame_of(target.data.kit_id)]) + int(Taming.TAMERS[u.data.background_id]), Taming.NOOSE_LEVEL, u.data.level, target.data.level])
	elif a.get("sure", false) and not ["call_them_out", "champions_challenge"].has(id):
		lines.append(action_desc(u, id).get_slice("\n", 0))  # (step 43d: the others are sure too, and do something else)
	elif a.get("sure", false):
		lines.append(tr("No roll: on their next turn they can strike nobody else."))  # step 18e
	else:
		lines.append(tr("Hit chance: %d%%") % ability_chance(u, id, target))
	if id == "shield_bash" or a.get("on_hit", "") == "push":
		if push_cell(u, target) != NO_CELL and not immovable(target):
			lines.append(tr("A hit pushes them one tile back."))
		else:
			lines.append(tr("Nowhere to push them: a hit only hurts.") if id == "shield_bash" or not a.get("no_damage", false) else tr("Nowhere to push them: the shove would do nothing."))  # step 26: Bowl over hurts too
	if not a.get("no_damage", false) and id != "shield_bash":
		var dmg := damage_range(u, target, id)
		lines.append(tr("Damage: %d-%d  (target health: %d)") % [dmg.x, dmg.y, target.data.hp])
		if armor_line(u, target, id) != "":
			lines.append(armor_line(u, target, id))  # step 20a-1
	if not a.get("sure", false) and surprise_line(u, target) != "":
		lines.append(surprise_line(u, target))  # step 36b
	# Step 18b: what the third actions turn on.
	if a.get("mercy", false):
		lines.append(tr("Helpless: double damage.") if is_helpless(u, target) else tr("Not helpless: half the damage."))
	match str(a.get("on_hit", "")):
		"splinter":
			if not target.data.has_shield() or target.shield_split:
				lines.append(tr("No whole shield to split: a hit only hurts."))
		"swing_round":
			lines.append(tr("A hit trades their places.") if can_swing_round(u, target) else tr("They cannot trade places here: a hit only costs AP."))
		"nerve":
			if feels_no_fear(target):
				lines.append(tr("They feel no fear: a hit only hurts."))
			else:
				lines.append(tr("After a hit, %d%% to keep their nerve.") % morale_chance(target, GameData.NERVE_BONUS))
	walking_there = true  # step 36b: what follows the first blow is no surprise
	var after := following_odds(u, target, id)  # step 18d
	if not after.is_empty():
		lines.append((tr("Then the other one bites: %d%% to hit, %d-%d damage") if mech.both_bite(u) else tr("The other hand follows: %d%% to hit, %d-%d damage")) % [after[0], after[1].x, after[1].y])
	for e in behind(u, target, id):
		lines.append(tr("Behind them: %s, %d%% to hit if the bolt goes through") % [e.data.display_name, through_chance(u, id, target, e)])
	walking_there = false
	var reason := ability_block_reason(u, id)
	lines.append(tr("Cost: %d AP") % ability_ap(u, id) if reason == "" else reason)
	if reason == "":
		var tiring := fatigue_line(u, action_fatigue(u, id))  # step 19c
		if tiring != "":
			lines.append(tiring)
		lines.append(tr("Click (or Enter) to use it."))
	return "\n".join(lines)


## An enemy out of reach, but not for long: the way there (drawn as the path), the odds from the tile
## the attacker would strike from, and the AP left after the blow. See strike_plan().
func _approach_tooltip(attacker: BattleUnit, target: BattleUnit, plan: Dictionary) -> String:
	var path: Array = plan["path"]
	var lines: Array = [tr("Attack %s") % target.data.display_name]
	lines.append(tr("Reach them in %d tile(s), then strike: %d%% to hit") % [path.size(), int(plan["chance"])])
	walk_steps = path.size()  # step 36b: a rush out of hiding
	var dmg := damage_range(attacker, target)
	lines.append(tr("Damage: %d-%d  (target health: %d)") % [dmg.x, dmg.y, target.data.hp])
	if armor_line(attacker, target) != "":
		lines.append(armor_line(attacker, target))  # step 20a-1
	if surprise_line(attacker, target) != "":
		lines.append(surprise_line(attacker, target))
	elif attacker.low or attacker.rush >= 0:
		lines.append(tr("No surprise: only a blow by hand after a rush of %d tiles or less.") % GameData.RUSH_FROM_HIDING)
	walk_steps = -1
	var cost := attacker.ap - int(plan["ap_left"])
	lines.append(tr("Cost: %d AP (%d left after the blow)") % [cost, int(plan["ap_left"])])
	var tiring := fatigue_line(attacker, walk_fatigue(attacker, path.size()) + blow_fatigue(attacker))  # step 19c
	if tiring != "":
		lines.append(tiring)
	var threats: Array = plan["risk"]["threats"]
	if not threats.is_empty():
		var parts: Array = []
		for t in threats:
			parts.append("%s (%d%%)" % [t[0].data.display_name, t[1]])
		lines.append(tr("Free attack from: %s\nIf it hits, the move is interrupted.") % ", ".join(parts))
		lines.append_array(_hold_lines(threats))
	if plan["risk"].get("halted_by") != null:
		lines.append(_halt_line(plan["risk"]["halted_by"]))
	if _snare_line(attacker, path) != "":  # step 18g-2
		lines.append(_snare_line(attacker, path))
	lines.append(tr("Click (or Enter): walk there and strike."))
	return "\n".join(lines)


## Step 18f: a line for each of those who would stop the move even with a miss (Nobody gets past).
func _hold_lines(threats: Array) -> Array:
	return threats.filter(func(t): return holds_fast(t[0])).map(func(t): \
		return tr("%s lets nobody past: the move stops there even if it misses.") % t[0].data.display_name)


## Step 18g-2: a line when the way crosses an enemy's snare ("" if none): only its last tile counts for a flyer.
func _snare_line(u: BattleUnit, path: Array) -> String:
	var tiles: Array = [path[-1]] if u.data.can_fly() and not path.is_empty() else path
	if tiles.any(func(c): return grid.snares.has(c) and grid.snares[c] != u.team):
		return tr("There is a snare on the way: it stops them and costs %d AP.") % GameData.SNARE_AP
	return ""


## Step 18g-2: an enemy's snare under their feet: they lose AP (now, in their own turn; else on their next) and stop. Returns whether
## there was one.
func _spring_snare(u: BattleUnit) -> bool:
	if not grid.snares.has(u.cell) or grid.snares[u.cell] == u.team:
		return false
	grid.clear_snare(u.cell)
	if mech.deep_snares.has(u.cell):  # step 38h
		mech.deep_snares.erase(u.cell)
		if not u.heels:
			u.rooted = true
	_float_text(u, tr("Snared!"), Color(0.95, 0.85, 0.5), 26.0)
	hud.log_message(tr("%s steps into a snare.") % _name_bb(u))
	if u == current and not u.heels:
		u.ap = maxi(0, u.ap - (mini(GameData.SNARE_AP, GameData.CHIN_AP) if u.data.knows("iron_chin") else GameData.SNARE_AP))
	else:
		_lose_ap(u, GameData.SNARE_AP)
	return true


## Step 18g: who would stop the move where it comes next to them (Halt!).
func _halt_line(u: BattleUnit) -> String:
	return tr("%s will cry halt: the move stops next to them.") % u.data.display_name


## Step 38a: who will take the blow in the target's place (Mechanics.interposer), if anyone the player sees.
func _guard_lines(u: BattleUnit, id: String, target: BattleUnit) -> Array:
	var was := u.data.hold(id)
	var ranged := bool(u.data.weapon()["ranged"])
	u.data.hand = was
	var goat := mech.scapegoat(u, target)  # step 38h
	if goat != null and shown(goat):
		return [tr("%s hides behind the others: the first attack lands on %s instead.") % [target.data.display_name, goat.data.display_name]]
	var guard := mech.interposer(u, target, ranged)
	if guard == null or not shown(guard):
		return []
	return [tr("%s stands guard: this blow lands on them instead, and they strike back. A shot gets past.") % guard.data.display_name]


func _attack_tooltip(attacker: BattleUnit, target: BattleUnit) -> String:
	var w := attacker.data.weapon()
	var target_name := target.data.display_name
	var d := BattleGrid.manhattan(attacker.cell, target.cell)
	var ap_cost := attacker.data.attack_ap()
	if target.playing_dead and not may_strike(attacker, target):  # step 18g-2
		return "%s\n%s" % [target_name, tr("Lies as if dead: nobody strikes at them while someone else is near enough.")]
	if not in_range(attacker, target.cell, attacker.cell):
		return "%s\n%s" % [target_name, tr("Out of range (range %d-%d)") % [attacker.data.min_range(), attacker.data.max_range()]]
	if target.low and not sees_unit(attacker, target):  # step 36a
		return "%s\n%s" % [target_name, tr("Lying low: seen only from %d tile(s) away. Get nearer.") % hide_distance(target)]
	if not reaches(attacker, target.cell, attacker.cell):
		return "%s\n%s" % [target_name, tr("No line of sight (tree or rock in the way)")]
	if attacker.ap < ap_cost:
		return "%s\n%s" % [target_name, tr("Not enough AP (needs %d)") % ap_cost]
	if not can_afford(attacker, blow_fatigue(attacker)):  # step 19c
		return "%s\n%s" % [target_name, tr("Too tired: %d fatigue needed, %d left.") % [blow_fatigue(attacker), attacker.fatigue_left()]]
	var ranged: bool = w["ranged"]
	var lines: Array = [tr("Attack %s") % target_name]
	lines.append(tr("Hit chance: %d%%") % hit_chance(attacker, target, attacker.cell))
	if ranged:
		var dist_penalty := distance_penalty(attacker, d)
		if dist_penalty > 0:
			lines.append("   " + tr("(distance: −%d%%)") % dist_penalty)
		var cover := cover_count(attacker, target, attacker.cell, target.cell)
		if cover > 0:
			if attacker.data.knows("arcing_shot"):
				lines.append("   " + tr("(arcing shot: people in the way don't hinder)"))
			else:
				lines.append("   " + tr("(people in the way: −%d%%)") % (cover * GameData.COVER_PENALTY))
	else:
		var bonus := surround_bonus(attacker, target)
		if bonus > 0:
			lines.append("   " + tr("(surrounded: +%d%%)") % bonus)
			var flank := attacker.data.skill_mod("flank_hit")
			if flank > 0:
				lines.append("   " + tr("(flanker: +%d%%)") % flank)
		var guard := guard_bonus(target)
		if guard > 0:
			lines.append("   " + tr("(shieldmate next to the target: −%d%%)") % guard)
	if target.off_guard:
		lines.append("   " + tr("(caught off guard: their defense counts for nothing)"))  # step 36f
	elif target.asleep or target.groggy:
		lines.append("   " + tr("(asleep or getting up: their defense counts for nothing)"))  # step 36d
	elif target.opened:
		lines.append("   " + tr("(guard open: their defense counts for nothing)"))
	elif wall_cover(target) > 0:
		lines.append("   " + tr("(behind an ally's shield wall: −%d%%)") % wall_cover(target))
	if ranged and GameData.helm_ranged_hit(attacker.data.gear("head")) != 0:  # step 33e
		lines.append("   " + tr("(closed helmet: −%d%%)") % absi(GameData.helm_ranged_hit(attacker.data.gear("head"))))
	var skill_hit := style_hit(attacker, attacker.cell) + attacker.data.skill_mod("hit") + attacker.data.skill_mod("ranged_hit" if ranged else "melee_hit") \
		+ int(attacker.data.act_mod("", "hit")) + dug_in_bonus(attacker, attacker.cell)
	if skill_hit != 0:
		lines.append("   " + tr("(skills and traits: %s%%)") % (("+" if skill_hit > 0 else "") + str(skill_hit)))
	for bonus in role_hits(attacker, target, attacker.cell, ranged):  # step 18f
		lines.append("   " + (tr("(%s: +%d%%)") if bonus[1] >= 0 else tr("(%s: −%d%%)")) % [GameData.skill_name(bonus[0]), absi(bonus[1])])
	if ranged and mech.swatter(target) != null:
		lines.append("   " + tr("(%s strikes the first shot out of the air)") % mech.swatter(target).data.display_name)  # step 43c
	if first_shot_misses(target, ranged):  # step 18g
		lines.append("   " + tr("(%s: the first shot always misses)") % GameData.skill_name("sees_it_coming"))
	if not target.opened:
		for bonus in role_defenses(target, ranged, NO_CELL, attacker):
			lines.append("   " + (tr("(%s: −%d%%)") if bonus[1] >= 0 else tr("(%s: +%d%%)")) % [GameData.skill_name(bonus[0]), absi(bonus[1])])
	if target.data.has_shield():
		if breaks_shield(attacker):
			lines.append("   " + tr("(%s splits the shield: its defense doesn't count)") % GameData.item_name(attacker.data.gear("right_hand")).to_lower())
		else:
			var cut := shield_cut(attacker, target, ranged)
			lines.append("   " + tr("(target's shield: −%d%%)") % (target.shield_now(ranged) - cut))
			if cut > 0:
				lines.append("   " + tr("(hew: the shield counts only half)"))
			if target.shield_split:
				lines.append("   " + tr("(their shield is split: it defends half)"))
			if target.shield_wall:
				lines.append("   " + tr("(shield wall: −%d%%)") % shield_wall_bonus(target))
	if attacker.morale == GameData.Morale.SHAKEN:
		lines.append("   " + tr("(you are shaken: −%d%%)") % GameData.MORALE_HIT_PENALTY[attacker.morale])
	if target.song > 0 and not ranged:
		lines.append("   " + tr("(sword song: −%d%%)") % target.song)
	if target.morale != GameData.Morale.STEADY:
		lines.append("   " + tr("(target %s: +%d%%)") % [GameData.morale_name(target.morale, target.data.is_female()).to_lower(), GameData.MORALE_DEFENSE_PENALTY[target.morale]])
	var dmg := damage_range(attacker, target)
	var dmg_line := tr("Damage: %d-%d  (target health: %d)") % [dmg.x, dmg.y, target.data.hp]
	if attacker.data.has_skill("executioner") and target.data.hp * 2 < target.data.max_hp:
		dmg_line += "  " + tr("Mercy stroke!")
	var first := roundi(100.0 * GameData.FIRST_STRIKE * attacker.data.skill_strength("quick_reflexes") * (0.5 if from_hiding(attacker, target) else 1.0))
	if first > 0 and yet_to_act(target):  # step 35b
		dmg_line += "  " + tr("First strike: +%d%% (Quick reflexes; they have not acted yet this round)") % first
	lines.append(dmg_line)
	if armor_line(attacker, target) != "":
		lines.append(armor_line(attacker, target))  # step 20a-1
	if surprise_line(attacker, target) != "":
		lines.append(surprise_line(attacker, target))  # step 36b
	walking_there = true  # (what follows the first blow is no surprise)
	var after := following_odds(attacker, target, "")  # step 18d
	if not after.is_empty():
		lines.append((tr("Then the other one bites: %d%% to hit, %d-%d damage") if mech.both_bite(attacker) else tr("The other hand follows: %d%% to hit, %d-%d damage")) % [after[0], after[1].x, after[1].y])
	var second := second_target(attacker, target)  # step 18c: Two at a swing
	if second != null:
		lines.append(tr("And on into %s: %d%% to hit") % [second.data.display_name, clampi(hit_chance(attacker, second, attacker.cell) + GameData.SECOND_FOE_HIT, 5, 95)])
	walking_there = false
	lines.append(tr("Cost: %d AP") % ap_cost)
	var tiring := fatigue_line(attacker, blow_fatigue(attacker))  # step 19c
	if tiring != "":
		lines.append(tiring)
	return "\n".join(lines)


# ------------------------------------------------------------------ rules

func unit_at(cell: Vector2i) -> BattleUnit:
	for u in units:
		if u.cell == cell:
			return u
	return null


func enemies_of(unit: BattleUnit) -> Array:
	return units.filter(func(u): return u.team != unit.team and not u.buried)  # (step 38a: nor under the ground)


func occupied_cells(except: BattleUnit = null) -> Dictionary:
	var occ := {}
	for u in units:
		if u != except:
			occ[u.cell] = true
	return occ


## Can "u" pass through "other"'s tile? Its own side's people step aside (the company and its allies alike);
## enemies and cargo wagons do not (step 18f: an enemy does not stop who knows Through the gap).
func can_pass_through(u: BattleUnit, other: BattleUnit) -> bool:
	return other != u and not other.data.is_object() and (other.team == u.team or u.data.knows("through_the_gap"))


## Tiles "u" cannot pass through: the enemies' and the wagons' (see can_pass_through).
func blocking_cells(u: BattleUnit) -> Dictionary:
	var occ := {}
	for other in units:
		if other != u and not can_pass_through(u, other):
			occ[other.cell] = true
	return occ


## Tiles "u" can pass through but not stop on: its own side's people (and, through the gap, the enemies).
func ally_cells(u: BattleUnit) -> Dictionary:
	var occ := {}
	for other in units:
		if can_pass_through(u, other):
			occ[other.cell] = true
	return occ


# --- movement (gallop and flight)

## Free tiles at the start of each turn (the centaurs' Gallop).
func gallop_steps(u: BattleUnit) -> int:
	return maxi(0, GameData.GALLOP_FREE_STEPS - int(GameData.item(u.data.gear("barding")).get("slows", 0))) if u.data.has_trait("gallop") else 0  # (step 45a: plate barding)


## Free tiles at the start of each of its turns: the gallop plus skills (Light step).
func turn_free_steps(u: BattleUnit) -> int:
	var led := 1 if mates_beside(u).any(func(o): return o.data.knows("keeps_them_moving")) else 0  # step 18g
	return gallop_steps(u) + u.data.skill_mod("free_steps") + led + Pets.START * u.data.heel_gift("coursers", "a_good_start") + (GameData.PACE_TILES if u.paced else 0)  # (step 43f)


## How many tiles can be moved with "ap_budget" AP (plus the free tiles left from the gallop). Step 19c: and with the
## fatigue left, keeping "fatigue_reserve" for what comes after (a blow); whoever flees runs whatever their fatigue.
func move_steps(u: BattleUnit, ap_budget: int, fatigue_reserve := 0) -> int:
	if u.rooted or u.cocooned:
		return 0  # step 18b: staked to the ground
	if u.running:
		return grid.width + grid.height  # step 38a: the action has paid for the run
	if u.worried:  # step 43a: a dog at the heels makes the first step dearer, a free one too
		ap_budget -= GameData.WORRY_AP
		if ap_budget < 0:
			return 0
	var steps := u.free_steps + floori(maxi(0, ap_budget) / float(step_ap(u)))
	var per := step_fatigue(u)
	if u.data.knows("heavy_with_eggs"):
		steps = mini(steps, maxi(0, GameData.HEAVY_TILES - u.steps_taken))  # step 38b
	if per > 0 and not u.is_fleeing():
		var easy := u.free_steps if u.data.knows("endless_stride") else 0  # step 18g
		steps = mini(steps, easy + floori(maxi(0, u.fatigue_left() - fatigue_reserve) / float(per)))
	return steps


## AP to move "steps" tiles (the first ones are free with the gallop).
func move_cost(u: BattleUnit, steps: int) -> int:
	return maxi(0, steps - u.free_steps) * step_ap(u) + (GameData.WORRY_AP if u.worried and steps > 0 else 0)


## What a tile costs "u" in AP (step 18f: less with the Seven-league stride).
func step_ap(u: BattleUnit) -> int:
	return GameData.LEAGUE_MOVE_COST if u.data.knows("seven_league_stride") else GameData.MOVE_COST


## "cell": the tile stepped on, which may cost a second tile's AP (step 38a: a web on the ground, Mechanics.slow_cells).
func can_pay_step(u: BattleUnit, cell := NO_CELL) -> bool:
	if u.rooted or u.cocooned:
		return false
	if u.running:
		return true  # step 38a
	if u.steps_taken >= GameData.HEAVY_TILES and u.data.knows("heavy_with_eggs"):
		return false  # step 38b
	if u.worried and u.ap < GameData.WORRY_AP:
		return false  # step 43a
	return u.free_steps * step_ap(u) + u.ap - (GameData.WORRY_AP if u.worried else 0) >= step_ap(u) * (1 + mech.extra_steps(u, [cell])) \
		and (u.is_fleeing() or can_afford(u, walk_fatigue(u, 1)))


## Step 38a: how many tiles' worth of AP a path costs: its tiles, and one more for each web on the way.
func path_steps(u: BattleUnit, path: Array) -> int:
	return path.size() + mech.extra_steps(u, path)


func _pay_step(u: BattleUnit, cell := NO_CELL) -> void:
	u.moved = true  # step 18b: Dug in counts only for who has not
	if u.rush >= 0:
		u.rush += 1  # step 36b
	_count_step(u)
	if u.wall_kept:
		u.set_shield_wall(false)  # step 18c: The wall stands only where it is
	if u.running:
		return  # step 38a: a charge's run is in its action's cost
	var effort := walk_fatigue(u, 1)
	if u.worried:  # step 43a: paid once
		u.worried = false
		u.ap -= GameData.WORRY_AP
	for _i in 1 + mech.extra_steps(u, [cell]):  # step 38a: a web costs a second tile
		if u.free_steps > 0:
			u.free_steps -= 1
		else:
			u.ap -= step_ap(u)
	_spend_fatigue(u, effort)  # step 19c: free tiles are free of AP, not of effort (step 18g: but with Endless stride)


## Step 18f: a tile moved on their own turn, for a Running start and a Moving target.
func _count_step(u: BattleUnit) -> void:
	u.steps_taken += 1
	if u.steps_taken >= GameData.RUN_TILES:
		u.ran = true


# --- fatigue (step 19c, docs/fatigue_and_injuries.md)

## Builds up the fatigue of something done; the effort practises Endurance (step 22c).
func _spend_fatigue(u: BattleUnit, cost: int) -> void:
	u.add_fatigue(cost)
	note_practice(u, "endurance", cost)


## What a tile costs "u" in fatigue (the undead never tire).
func step_fatigue(u: BattleUnit) -> int:
	return 0 if u.data.never_tires() else u.data.step_fatigue()  # step 19d: Quick feet's skill


## Step 19d: Second wind (survivor's skill): once a battle, starting a turn with SECOND_WIND_AT of the pool spent, half
## of the pool comes back.
func _second_wind(u: BattleUnit) -> void:
	if u.second_wind_used or u.salted or not u.data.has_skill("second_wind") or u.data.never_tires():
		return
	if u.fatigue < ceili(u.max_fatigue * GameData.SECOND_WIND_AT):
		return
	u.second_wind_used = true
	var back := int(u.max_fatigue * GameData.SECOND_WIND_SHARE)
	u.add_fatigue(-back)
	if hud != null:  # the rules' tests run without one
		hud.log_message(tr("%s finds a second wind: %d fatigue back.") % [_name_bb(u), back])


## What an action costs "u" in fatigue: its own "fatigue", or the weapon's blow and its "fatigue_extra" (a plain blow:
## the blow's).
func action_fatigue(u: BattleUnit, id: String) -> int:
	if u.data.never_tires():
		return 0
	var a: Dictionary = GameData.ACTIONS.get(id, {})
	var ease := attack_ease(u) if ["attack", "around", "area"].has(str(a.get("kind", ""))) and not a.get("sure", false) else 0  # step 18g
	if a.has("fatigue"):
		return maxi(0, int(a["fatigue"]) + int(u.data.act_mod(id, "fatigue")) - ease)  # step 18c: Strapped tight
	var was := u.data.hold(id)
	var cost := u.data.blow_fatigue() + int(a.get("fatigue_extra", 0))
	u.data.hand = was
	return maxi(1, cost - ease)


## What the weapon's plain blow costs "u" in fatigue.
func blow_fatigue(u: BattleUnit) -> int:
	return 0 if u.data.never_tires() else maxi(1, u.data.blow_fatigue() - attack_ease(u))  # step 18g


## Whether "u" has the fatigue left for something that costs "cost".
func can_afford(u: BattleUnit, cost: int) -> bool:
	return cost <= 0 or cost <= u.fatigue_left()


## The Initiative "u" takes into the next round's order: its own, less a share of the fatigue built up (step 18f: more in
## the first round, Up before dawn).
func round_initiative_of(u: BattleUnit) -> int:
	var early := GameData.DAWN_INITIATIVE if round_number <= 1 and u.data.knows("up_before_dawn") else 0
	if round_number <= 1 and units.any(func(o): return o != u and o.team == u.team and o.data.knows("raises_the_alarm")):
		early += GameData.ALARM_INITIATIVE  # step 18g
	if u.cold_until >= round_number:
		early -= u.cold_initiative  # step 38f
	if u.data.knows("eager"):
		early += GameData.EAGER_INITIATIVE  # step 38g
	if u.alarmed_round == round_number:
		early += GameData.ALARM_SCENT  # step 38b
	var slowed := 0 if u.data.knows("between_fire_and_sun") else int(u.fatigue * GameData.FATIGUE_INITIATIVE_SHARE)
	return u.data.current_initiative() + early - slowed


## Step 19e: the tally of a team's tiredness (_fatigue_stats), made on first use.
func _fatigue_tally(team: int) -> Dictionary:
	if not _fatigue_stats.has(team):
		_fatigue_stats[team] = {"turns": 0, "tired": 0, "exhausted": 0, "share": 0.0, "peak": 0.0, "breaths": 0}
	return _fatigue_stats[team]


## Step 19e: notes how tired "u" begins its turn (after the breath that comes back), unless it never tires.
func _note_fatigue_turn(u: BattleUnit) -> void:
	if u.data.never_tires() or u.data.is_object():
		return
	var t := _fatigue_tally(u.team)
	var share := float(u.fatigue) / maxf(1.0, u.max_fatigue)
	t["turns"] += 1
	t["share"] += share
	t["peak"] = maxf(t["peak"], share)
	if u.is_exhausted():
		t["exhausted"] += 1
	elif not can_afford(u, blow_fatigue(u)):
		t["tired"] += 1


## Step 19e: one line per team for the balance runs: "company turns=40 tired=3 exhausted=0 avg=0.21 peak=0.80
## breaths=2 | enemies ...". Tired: turns begun too tired for the plain blow; avg: the share of the pool spent at the
## start of a turn, on average.
func fatigue_summary() -> String:
	var parts: Array = []
	for team in [GameData.TEAM_PLAYER, GameData.TEAM_ENEMY]:
		var t := _fatigue_tally(team)
		parts.append("%s turns=%d tired=%d exhausted=%d avg=%.2f peak=%.2f breaths=%d" % [
			"company" if team == GameData.TEAM_PLAYER else "enemies", t["turns"], t["tired"], t["exhausted"],
			float(t["share"]) / maxf(1.0, t["turns"]), t["peak"], t["breaths"]])
	return " | ".join(parts)


## "Fatigue: +12 (30 left)": what something costs and what would be left, for the tooltips ("" if it costs none).
func fatigue_line(u: BattleUnit, cost: int) -> String:
	if cost <= 0:
		return ""
	return tr("Fatigue: +%d (%d left)") % [cost, maxi(0, u.fatigue_left() - cost)]


## Tiles "u" reaches with up to "max_steps" steps (flying, if able), avoiding
## the enemy zone of control whenever possible, passing through its own side's people. See BattleGrid.flood().
func move_flood(u: BattleUnit, max_steps: int) -> Dictionary:
	if bridge != null and BattleBridge.is_head(u):
		return bridge.ways(u, 0 if u.rooted else max_steps, zoc_cells(u))  # step 46a: as far as its neck
	var shut := blocking_cells(u)
	if u.stood_off != null:
		shut = mech.shut_off(u, shut)  # step 43b
	return grid.flood(u.cell, max_steps, shut, zoc_cells(u), u.data.can_fly(), ally_cells(u), mech.slow_cells(u))


## Can it stop on this tile? (Open ground, or a low obstacle for a flyer, and nobody else.)
func can_land(u: BattleUnit, cell: Vector2i) -> bool:
	if bridge != null and BattleBridge.is_head(u):
		if not bridge.within_neck(cell):
			return false
	elif not grid.can_stand(cell, u.data.can_fly()):
		return false
	for other in units:
		if other != u and other.cell == cell:
			return false
	return true


## How high a figure stands on this tile: up on a perch (a flyer on a rock, fence or crates), else on the ground.
func perch_height(cell: Vector2i) -> float:
	return BattleUnit.PERCH_HEIGHT if grid.blocked.has(cell) and grid.obstacles.get(cell, "") != "flames" else 0.0


## A path cut short to end on a tile it can stop on and afford (not on top of an ally it passes through, nor,
## for a flyer, over a tree).
func _landing_path(u: BattleUnit, path: Array) -> Array:
	var cut := path.duplicate()
	var most := move_steps(u, u.ap)
	while path_steps(u, cut) > most:
		cut.pop_back()
	while not cut.is_empty() and not can_land(u, cut[-1]):
		cut.pop_back()
	return cut


## Distance only (ignoring obstacles).
func in_range(attacker: BattleUnit, target_cell: Vector2i, from_cell: Vector2i) -> bool:
	var d := BattleGrid.manhattan(from_cell, target_cell)
	return d >= attacker.data.min_range() and d <= attacker.data.max_range()


## Can it reach the target from here? Right distance and, beyond 1 tile, no tree or rock
## in between (Forest-born: trees do not get in the way).
func reaches(attacker: BattleUnit, target_cell: Vector2i, from_cell: Vector2i) -> bool:
	if not in_range(attacker, target_cell, from_cell):
		return false
	var d := BattleGrid.manhattan(from_cell, target_cell)
	if d <= 1:
		return true
	if fog and d > sight_to(attacker, target_cell):
		return false  # step 34a: a shot needs the shooter's own sight of the target
	if fog and anyone_low and units.any(func(o): return o.low and o.cell == target_cell and o.team != attacker.team and d > hide_distance(o)):
		return false  # step 36a: somebody lying low, seen only from nearer
	return grid.clear_line(from_cell, target_cell, attacker.data.has_trait("forest_born"))


## Step 18e: whoever was called out can strike nobody but who called, while they stand on the field.
func may_strike(u: BattleUnit, target: BattleUnit) -> bool:
	if target.out_of_it():
		return false  # step 38a: in a cocoon, or under the ground
	if caller_of(u) != null:
		return caller_of(u) == target
	return not target.playing_dead or not has_other_prey(u, target)


## Step 18g-2: whether someone else of the target's side is near enough for "u" to walk to and strike in a turn (by distance, as
## the crow flies), so that whoever plays dead is left alone.
func has_other_prey(u: BattleUnit, target: BattleUnit) -> bool:
	var tiles := 0 if u.rooted else turn_free_steps(u) + floori(maxi(0, u.data.max_ap - u.data.attack_ap()) / float(step_ap(u)))
	return enemies_of(u).any(func(o): return o != target and o.is_alive() and not o.playing_dead and not o.data.is_object() \
		and BattleGrid.manhattan(o.cell, u.cell) <= tiles + u.data.max_range())


func caller_of(u: BattleUnit) -> BattleUnit:
	if u.called_by == null or not is_instance_valid(u.called_by) or not units.has(u.called_by) or not u.called_by.is_alive():
		return null
	return u.called_by


func can_attack(attacker: BattleUnit, target: BattleUnit, from_cell: Vector2i) -> bool:
	if target == null or attacker.team == target.team or not target.is_alive() or not may_strike(attacker, target):
		return false
	if attacker.is_fleeing() or attacker.ap < attacker.data.attack_ap() or not can_afford(attacker, blow_fatigue(attacker)):
		return false
	if ammo_reason(attacker) != "":  # step 23h-2: no arrows, no shot
		return false
	return reaches(attacker, target.cell, from_cell)


# ------------------------------------------------------------------ ammunition (step 23h-2)

## The shots left this battle to the weapon in the hand at work (0 for one that needs none: see ammo_reason).
func shots_left(u: BattleUnit) -> int:
	return maxi(0, u.data.ammo_shots() - u.shots)


## Is the action a blow or a shot of the weapon in hand (an attack or an area of the weapon's reach)? Those of a bow or a
## crossbow need its ammunition.
static func _shoots(id: String) -> bool:
	var a: Dictionary = GameData.ACTIONS.get(id, {})
	return ["attack", "area"].has(str(a.get("kind", ""))) and str(a.get("reach", "weapon")) == "weapon"


## How many shots an action looses: a Rain of arrows GameData.RAIN_ARROWS, every other shot one.
static func ammo_cost(id: String) -> int:
	return GameData.RAIN_ARROWS if id == "rain_of_arrows" else 1


## Why the weapon in the hand at work cannot shoot now ("" = it can, or needs no ammunition): no quiver, the wrong one,
## or every shot of the battle gone ("cost": how many the shot needs).
func ammo_reason(u: BattleUnit, cost := 1) -> String:
	if u.hand_hurt and bool(u.data.weapon()["ranged"]):
		return tr("Claws in the hand: no shot until the end of this turn.")  # step 43b
	if str(u.data.weapon().get("family", "")) == "thrown" and throws_left(u) <= 0:  # step 23h-3
		return tr("Nothing left to throw this battle.")
	if u.data.ammo_needed() == "":
		return ""
	var why := u.data.ammo_block_reason()
	if why != "":
		return why
	var left := shots_left(u)
	if left <= 0:
		return tr("Out of %s: all %d shot this battle. The quiver is full again after it.") % [GameData.ammo_word(u.data.ammo_needed()), u.data.ammo_shots()]
	if left < cost:
		return tr("Needs %d %s, %d left.") % [cost, GameData.ammo_word(u.data.ammo_needed()), left]
	return ""


## Why the action cannot shoot for want of ammunition, from whichever hand it comes ("" = it can, or needs none).
func action_ammo_reason(u: BattleUnit, id: String) -> String:
	if not _shoots(id):
		return ""
	var was_hand := u.data.hold(id)
	var why := ammo_reason(u, ammo_cost(id))
	u.data.hand = was_hand
	return why


## Spends the shots of an action ("id": "" for the plain blow) of the hand at work, if its weapon needs any.
func _spend_ammo(u: BattleUnit, id := "") -> void:
	if u.data.ammo_needed() != "":
		u.shots += ammo_cost(id)
	if str(u.data.weapon().get("family", "")) == "thrown":  # step 23h-3
		u.throws += 1


## Step 23h-3: the throws left this battle to the thrown weapon in the left hand (0 for none).
func throws_left(u: BattleUnit) -> int:
	return maxi(0, GameData.weapon_throws(u.data.gear("left_hand")) - u.throws)


## Step 23h-3: after a throw, a thrown weapon whose throws are all spent leaves the hand (it lies on the field), until the
## battle is over; the hand is free for a spare from the bag.
func _after_throw(u: BattleUnit) -> void:
	var id := u.data.gear("left_hand")
	if not GameData.is_thrown(id) or throws_left(u) > 0:
		return
	u.thrown_away.append([id, int(u.data.armor_wear.get("left_hand", 0))])
	u.data.set_gear("left_hand", "")
	u.throws = 0
	if u.picked != "" and not u.data.action_ids().has(u.picked):
		u.picked = ""
	u.refresh_look()
	hud.log_message(tr("%s has thrown the last of the %s.") % [_name_bb(u), GameData.item_name(id).to_lower()])


## Step 23h-3: at the battle's end the thrown weapons are picked up: back in the left hand if it is free, else in the bag,
## else (the company's) in the stash.
func _give_back_thrown() -> void:
	for c in _fought_by:
		var u: BattleUnit = _fought_by[c]
		for entry in u.thrown_away:
			var id := str(entry[0])
			if c.gear("left_hand") == "" and c.can_equip(id):
				c.set_gear("left_hand", id)
				c.set_wear("left_hand", int(entry[1]))
			elif not c.bag_put(id, int(entry[1])) and campaign and u.team == GameData.TEAM_PLAYER:
				Game.stash_add(id, int(entry[1]))
		u.thrown_away = []


## +10% melee hit chance for each other ally next to the target (+20% for one with Battle sense).
## "at_cell": where the target is (or would be); by default, its own tile.
func surround_bonus(attacker: BattleUnit, target: BattleUnit, at_cell := NO_CELL) -> int:
	if target.data.knows("eight_eyes") or target.data.heel_gift("tame_great_boar") > 0:
		return 0  # step 38d (step 43e: a great boar at their heel)
	var tcell := target.cell if at_cell == NO_CELL else at_cell
	var allies := 0
	var most := 0  # how much the one who counts most counts (Battle sense, step 18f: as two)
	for dir in BattleGrid.DIRS:
		var other := unit_at(tcell + dir)
		if other != null and other != attacker and other.team == attacker.team and not other.is_fleeing() and not other.data.is_object() and not other.cocooned:
			var counts := 2 if other.data.knows("battle_sense") else 1
			allies += counts
			most = maxi(most, counts)
	if target.data.knows("eyes_on_both_sides"):
		allies -= most  # step 18d: the second enemy is watched too
	if target.data.knows("hard_to_pin"):  # step 20a-3: half; step 35a: less of it as the Load leaves light; step 35b: none
		return roundi(allies * 10.0 * (1.0 - target.data.skill_strength("hard_to_pin")))
	return allies * 10


## How many combatants are in the arrow's path (not counting the shooter and the target).
func cover_count(attacker: BattleUnit, target: BattleUnit, from_cell: Vector2i, target_cell: Vector2i) -> int:
	var n := 0
	for c in grid.line_cells(from_cell, target_cell):
		var u := unit_at(c)
		if u != null and u != attacker and u != target and not (u.team == attacker.team and attacker.data.knows("over_the_ranks")):  # (step 38f)
			n += 1
	return n


## Hit chance (5 to 95%). "at_cell": where the target would be (for the AI and previews).
## "free": it is a free attack (zone of control or retreat), which has its own skills.
## "action": the action it is (step 17b): its "hit", and whether it ignores the shield.
func hit_chance(attacker: BattleUnit, target: BattleUnit, from_cell: Vector2i, at_cell := NO_CELL, free := false, action := "") -> int:
	if GameData.ACTIONS.get(action, {}).get("certain", false):
		return 100  # step 38b: a Crushing hold on whoever is in its jaws
	var was := attacker.data.hold(action)  # step 18d: the hand it comes from
	var chance := _chance(attacker, target, from_cell, at_cell, free, action)
	attacker.data.hand = was
	return chance


func _chance(attacker: BattleUnit, target: BattleUnit, from_cell: Vector2i, at_cell: Vector2i, free: bool, action: String) -> int:
	var tcell := target.cell if at_cell == NO_CELL else at_cell
	var w := attacker.data.weapon()
	var ranged: bool = w["ranged"]
	var chance := int(w["hit_bonus"]) + attacker.data.skill_mod("hit") - target_defense(attacker, target, ranged, tcell, action)
	chance += int(GameData.ACTIONS.get(action, {}).get("hit", 0)) + int(attacker.data.act_mod(action, "hit"))
	chance += dug_in_bonus(attacker, from_cell)  # step 18b
	chance += style_hit(attacker, from_cell)  # step 18c
	for bonus in role_hits(attacker, target, from_cell, ranged, free):  # step 18f
		chance += bonus[1]
	chance += attacker.data.skill_mod("ranged_hit" if ranged else "melee_hit")  # Farsighted, Reckless...
	if ranged:
		chance += attacker.data.ranged_skill
		chance += GameData.helm_ranged_hit(attacker.data.gear("head"))  # step 33e: a closed helmet's narrow sight
		chance -= distance_penalty(attacker, BattleGrid.manhattan(from_cell, tcell))
		if not attacker.data.knows("arcing_shot") and not GameData.ACTIONS.get(action, {}).get("over_heads", false):
			chance -= cover_count(attacker, target, from_cell, tcell) * GameData.COVER_PENALTY
	else:
		chance += attacker.data.melee_skill
		var surround := surround_bonus(attacker, target, tcell)
		chance += surround
		if surround > 0:
			chance += attacker.data.skill_mod("flank_hit")  # Flanker
	if free:
		if target.data.has_skill("fleet_footed"):
			chance -= GameData.FREE_ATTACK_DODGE
		if target.data.has_trait("nimble"):
			chance -= GameData.NIMBLE_DODGE
		if target.data.knows("greased"):
			chance -= GameData.GREASED_DODGE  # step 38h
		if target.data.has_trait("skittish"):
			chance -= GameData.SKITTISH_DODGE  # step 22a
		if target.data.heel_gift("bull_mastiff") > 0:
			chance -= Pets.GUARD * target.data.heel_gift("bull_mastiff", "wide_as_a_door")  # step 43a: the mastiff at their heel
		chance += attacker.data.skill_mod("free_hit")  # Keep at bay
	chance -= GameData.MORALE_HIT_PENALTY[attacker.morale]
	chance += GameData.MORALE_DEFENSE_PENALTY[target.morale]
	if not target.opened and target.parrying and (not ranged or target.data.act_mod("parry", "arrows") > 0) and not free and from_hiding(attacker, target, from_cell):
		chance += parry_bonus(target)  # step 36b: nobody parries what they do not see coming
	if ranged and mech.swatter(target) != null:
		return 0  # step 43c: a caracal beside them
	if ranged and target.earthed:
		return 0  # step 43f: a badger gone to ground
	if ranged and mech.shot_stopped(target, from_cell):
		return 0  # step 38f: a locked rank
	if first_shot_misses(target, ranged):
		return 0  # step 18g
	return clampi(chance, 5, 95)


## Step 18g: Sees it coming: the first shot at them between their turns cannot hit.
func first_shot_misses(target: BattleUnit, ranged: bool) -> bool:
	return ranged and not target.shot_seen and target.data.knows("sees_it_coming")


## Does the attacker's weapon (or the action: a Hook shield) split shields (the target's shield and wall do not count)?
func breaks_shield(attacker: BattleUnit, action := "") -> bool:
	return bool(attacker.data.weapon().get("ignores_shield", false)) or attacker.data.weapon_family() == "flail" \
		or bool(GameData.ACTIONS.get(action, {}).get("ignores_shield", false))  # (step 33b-2: every flail)


## The target's defense against this attacker: stat + shield (+ Shield Wall) + a Shield brother
## next to it, + a Parry against blows. "at_cell": where the target is (or would be); by default, its own tile.
## A shield hooked aside (17b) counts for nothing.
func target_defense(attacker: BattleUnit, target: BattleUnit, ranged: bool, at_cell := NO_CELL, action := "") -> int:
	if target.asleep or target.groggy or target.off_guard:
		return 0  # step 36d; step 36f: nor until they are up, nor caught off guard until they have acted
	if target.opened:
		return 0  # step 18c: a False blow opened its guard
	var value := target.data.defense(ranged) + trait_position_defense(target, at_cell)  # step 22a
	value += wall_cover(target, at_cell)  # step 18c
	for bonus in role_defenses(target, ranged, at_cell, attacker):  # step 18f
		value += bonus[1]
	if not ranged:
		value += guard_bonus(target, at_cell)
		if target.parrying:
			value += parry_bonus(target)
		value += target.song  # step 18b: Sword song, against blows
		if target.data.knows("one_at_a_time") and foes_beside(target, at_cell) == 1:
			value += GameData.LONE_FOE_DEFENSE  # step 18c
	elif target.parrying and target.data.act_mod("parry", "arrows") > 0:
		value += parry_bonus(target)  # step 18b: The whole blade
	if not target.data.has_shield():
		return value
	if breaks_shield(attacker, action) or target.shield_hooked or target.shield_fouled:  # (step 38f)
		return value - target.data.shield_defense(ranged)
	value -= target.data.shield_defense(ranged) - target.shield_now(ranged)  # step 18b: split, it defends half
	value -= shield_cut(attacker, target, ranged)
	if target.shield_wall:
		value += shield_wall_bonus(target)
	return value


# --- the roles (step 18f)

## What the roles add to this attack's chance: [[skill, %], ...]: the attacker's own Running start (not a free attack's) and
## measure of the target, an ally's Watchful eye beside them, and an ally who has marked the target (That one first).
func role_hits(u: BattleUnit, target: BattleUnit, from_cell: Vector2i, ranged: bool, free := false) -> Array:
	var list: Array = []
	if not free and from_hiding(u, target, from_cell):
		list.append(["from_hiding", GameData.SURPRISE_HIT])  # step 36b
	if not ranged and not free and u.data.knows("running_start") \
			and u.steps_taken + BattleGrid.manhattan(u.cell, from_cell) >= GameData.RUN_TILES:
		list.append(["running_start", GameData.RUNNING_START_HIT])
	if int(u.measures.get(target, 0)) > 0 and u.data.knows("their_measure"):
		list.append(["their_measure", int(u.measures[target])])
	var guide := 0
	for mate in mates_beside(u, from_cell):
		guide = maxi(guide, mate.data.skill_mod("guide"))
	if guide > 0:
		list.append(["watchful_eye", guide])
	var marker := marker_of(target)
	if marker != null and marker != u and marker.team == u.team:
		list.append(["that_one_first", GameData.MARKED_HIT])
	var opening := opening_on(u, target)  # step 35b: A step aside
	if opening > 0 and not free:
		list.append(["step_aside", opening])
	list.append_array(mech.animal_hits(u, target, from_cell, ranged))  # step 43a
	list.append_array(origin_hits(u, target, from_cell, ranged, free))  # step 18g
	list.append_array(mech.aura_lines(u, "hit"))  # step 38a
	list.append_array(mech.scent_hits(u, target, ranged))  # step 38b
	return list


## What the roles add to their defense against a blow or an arrow: [[skill, amount], ...].
func role_defenses(u: BattleUnit, ranged: bool, at_cell := NO_CELL, attacker: BattleUnit = null) -> Array:
	var list := u.role_defenses(ranged)
	if not ranged and u.data.knows("wall_of_one"):
		var more := mini(GameData.WALL_OF_ONE_MAX, (foes_beside(u, at_cell) - 1) * GameData.WALL_OF_ONE)
		if more > 0:
			list.append(["wall_of_one", more])
	list.append_array(origin_defenses(u, attacker, ranged, at_cell))  # step 18g
	list.append_array(mech.aura_lines(u, "defense"))  # step 38a
	if mech.locked_up(u):  # step 38f
		list.append(["lock_shields", GameData.LOCK_DEFENSE])
	if u.data.knows("legion_drill"):
		var rank: int = mates_beside(u, at_cell).filter(func(o): return o.data.kit_id == u.data.kit_id).size()
		if rank > 0:
			list.append(["legion_drill", mini(GameData.DRILL_MOST, rank * GameData.DRILL_DEFENSE)])
	if u.data.knows("lords_shield") and mech.near_lord(u):
		list.append(["lords_shield", GameData.LORD_DEFENSE])
	if u.enraged():
		list.append(["blind_rage", -GameData.RAGE_DEFENSE])  # step 38e
	list.append_array(mech.goblin_defenses(u, ranged, at_cell, attacker))  # step 38h
	if u.frenzied:
		list.append(["blood_frenzy", -GameData.FRENZY_DEFENSE])  # step 38g
	if u.data.knows("wall_of_tusks") and u.data.has_shield() and mates_beside(u, at_cell).any(func(o): return o.data.kit_id == u.data.kit_id and o.data.has_shield()):
		list.append(["wall_of_tusks", GameData.TUSK_WALL_DEFENSE])
	return list


## What the roles add to a blow's damage, before armor: Brute force, the straggler, First blood. (The hand that strikes is
## already held, see _damage_after_armor.)
func role_damage(u: BattleUnit, target: BattleUnit) -> int:
	var more := 0
	if u.data.knows("brute_force") and not u.data.weapon()["ranged"]:
		more += mini(GameData.BRUTE_FORCE_MAX, foes_beside(u))
	if u.data.knows("straggler") and mates_beside(target).is_empty():
		more += GameData.STRAGGLER_DAMAGE
	if u.data.knows("first_blood") and target.data.hp >= target.data.max_hp:
		more += GameData.FIRST_BLOOD_DAMAGE
	if u.data.knows("smells_the_grave") and target.data.has_trait("undead"):
		more += GameData.GRAVE_DAMAGE  # step 43b
	return more


## The people of their own side next to this unit (or to the tile it would be on), still fighting.
func mates_beside(u: BattleUnit, at_cell := NO_CELL) -> Array:
	var cell := u.cell if at_cell == NO_CELL else at_cell
	return units.filter(func(o): return o != u and o.team == u.team and BattleGrid.manhattan(o.cell, cell) == 1 \
		and o.is_alive() and not o.is_fleeing() and not o.data.is_object() and not o.cocooned)


## Who has marked this unit (That one first) and still stands, or null.
func marker_of(u: BattleUnit) -> BattleUnit:
	if u.marked_by == null or not is_instance_valid(u.marked_by) or not units.has(u.marked_by) or not u.marked_by.is_alive():
		return null
	return u.marked_by


## Whether this unit can still stop, even with a miss, someone who steps away from it (Nobody gets past).
func holds_fast(u: BattleUnit) -> bool:
	return u.is_alive() and not u.held_fast and u.data.knows("nobody_gets_past")


## The Resolve a Steady voice nearby lends them (several do not add up).
func voice_bonus(u: BattleUnit) -> int:
	var heard := units.any(func(o): return o != u and o.team == u.team and o.is_alive() and not o.is_fleeing() \
		and o.data.knows("steady_voice") and BattleGrid.manhattan(o.cell, u.cell) <= GameData.VOICE_RANGE)
	return GameData.VOICE_RESOLVE if heard else 0


## Whether someone next to them keeps them from running (Nobody runs).
func kept_from_running(u: BattleUnit) -> bool:
	return mates_beside(u).any(func(o): return o.data.knows("nobody_runs")) or mech.near_banner(u) or mech.counting(u) or mech.kept_by_leader(u)  # (step 38a: a leader's aura)


## The fatigue that comes back at the start of their turn: their own, and the roles' (In step, Walks it off).
func breath_back(u: BattleUnit) -> int:
	if u.salted or u.cold_grip:
		return 0  # step 18g: Salt in the wound
	var back := u.data.turn_fatigue_recovery()
	if enemies_of(u).any(func(e): return e.is_alive() and not e.is_fleeing() and BattleGrid.manhattan(e.cell, u.cell) == 1 and e.data.knows("grindstone")):
		back = maxi(0, back - GameData.GRIND_FATIGUE)  # step 18g
	if mates_beside(u).any(func(o): return o.data.knows("in_step")):
		back += GameData.IN_STEP_FATIGUE
	if not u.struck and u.data.knows("walks_it_off"):
		back += GameData.WALK_OFF_FATIGUE
	return back


## What the roles' skills begin anew with each of their turns, and the wound that clots (Clots fast).
func _begin_role_turn(u: BattleUnit) -> void:
	u.struck = false
	u.ran = false
	u.steps_taken = 0
	u.rode = false
	u.held_fast = false
	u.darted = false
	u.spoke = false
	if not u.salted and u.data.knows("clots_fast") and u.data.hp * 2 < u.data.max_hp:
		u.data.hp += GameData.CLOTS_HEALTH
		u.queue_redraw()
		if hud != null:  # the rules' tests run without one
			_float_text(u, "+%d" % GameData.CLOTS_HEALTH, Color(0.6, 0.9, 0.55))
			hud.log_message(tr("%s's wounds close: %d Health back.") % [_name_bb(u), GameData.CLOTS_HEALTH])


## An attack begins: it has landed on nobody yet (see _after_attack).
func _begin_attack(u: BattleUnit) -> void:
	u.struck = true
	u.landed_on = null
	u.data.ap_less = 0  # step 18g: Clear the stand, spent


## An attack is over: one that hit nobody gives back half of its fatigue (Nothing wasted); one that hit may bring an ally's
## blow after it (On my word), once a turn.
func _after_attack(u: BattleUnit, cost: int) -> void:
	var target := u.landed_on
	u.landed_on = null
	u.attacks_done += 1  # step 18g
	u.last_hit = target
	if not u.is_alive() or not units.has(u):
		return
	if u.data.knows("never_still") and u.data.weapon_family() == "flail":
		u.whirl_free = true  # step 33b-2
	if not u.loosed and u.data.weapon()["ranged"] and u.data.knows("loose_and_run"):
		u.loosed = true
		u.free_steps += GameData.LOOSE_TILES
	if target == null:
		var back := int(cost * GameData.WASTED_SHARE)
		if back > 0 and u.data.knows("nothing_wasted"):
			u.add_fatigue(-back)
			hud.log_message(tr("%s wastes nothing: %d fatigue back.") % [_name_bb(u), back])
		return
	var mate := word_mate(u, target)
	if mate == null:
		return
	u.spoke = true
	_float_text(u, tr("On my word!"), Color(1.0, 0.85, 0.4), 26.0)
	hud.log_message(tr("%s gives the word, and %s strikes too.") % [_name_bb(u), _name_bb(mate)])
	await _blow_with(mate, target, "right_hand", true)


## Who strikes at the word (On my word): the ally with a melee weapon next to that enemy who would do most; null for nobody.
func word_mate(u: BattleUnit, target: BattleUnit) -> BattleUnit:
	if u.spoke or not u.data.knows("on_my_word") or not units.has(target) or not target.is_alive() or target.team == u.team:
		return null
	var best: BattleUnit = null
	var most := 0.0
	for o in units:
		if o == u or o.team != u.team or not exerts_zoc(o) or BattleGrid.manhattan(o.cell, target.cell) != 1:
			continue
		var worth := hit_chance(o, target, o.cell, NO_CELL, true) * expected_damage(o, target)
		if worth > most:
			most = worth
			best = o
	return best


## What a role's skill gets from an attack of theirs that hit: the next tile free after a blow (In and out) and the target
## marked for the others (That one first). From a free attack, the AP a Sentinel takes.
func _role_on_hit(u: BattleUnit, target: BattleUnit, ranged: bool, free: bool) -> void:
	if u.team == target.team:
		return
	if free:
		if target.is_alive() and units.has(target) and u.data.knows("sentinel"):
			_lose_ap(target, GameData.SENTINEL_AP)
		return
	if not ranged and not u.darted and u.is_alive() and u.data.knows("in_and_out"):
		u.darted = true
		u.free_steps += 1
	if target.is_alive() and u.data.knows("that_one_first"):
		target.marked_by = u


## What a weapon's hit leaves on whoever took it: the blow ridden (Rides the blow), and a scar (Scar tissue).
func _role_on_wound(u: BattleUnit) -> void:
	u.rode = true
	if u.is_alive() and u.scars < GameData.SCARS_MAX and u.data.knows("scar_tissue"):
		u.scars += 1
		u.armor_back += GameData.SCAR_POINTS  # step 20a-1: points back
		u.queue_redraw()


## Bringing an enemy down: every wait over, and a clear way out (Nobody saw a thing).
func _role_on_kill(u: BattleUnit, target: BattleUnit) -> void:
	if u.team == target.team or not u.is_alive():
		return
	_origin_on_kill(u, target)  # step 18g
	if u.data.knows("nobody_saw"):
		u.cooldowns.clear()
		u.slipping = true
		hud.log_message(tr("Nobody saw %s do it: every action is ready again.") % _name_bb(u))


## Has their measure: the next attack on the same enemy hits more often.
func _take_measure(u: BattleUnit, target: BattleUnit) -> void:
	if u.data.knows("their_measure"):
		u.measures[target] = mini(GameData.MEASURE_MAX, int(u.measures.get(target, 0)) + GameData.MEASURE_HIT)


## Runs them ragged: a blow that missed them costs whoever swung it.
func _run_ragged(u: BattleUnit, foe: BattleUnit) -> void:
	if u.is_alive() and foe.is_alive() and units.has(foe) and u.data.knows("runs_them_ragged"):
		tally(u, "runs_them_ragged")
		_lose_ap(foe, GameData.RAGGED_AP)


# --- the backgrounds and the races (step 18g)

## What the backgrounds' and races' skills add to this attack's chance: [[skill, %], ...] (below 0 for what hinders it).
func origin_hits(u: BattleUnit, target: BattleUnit, from_cell: Vector2i, ranged: bool, free := false) -> Array:
	var list: Array = []
	var d := u.data
	if not free and u.has_waited and not turn_queue.has(u) and d.knows("patient_line"):
		list.append(["patient_line", GameData.PATIENT_HIT])
	if ranged and d.knows("downwind") and not enemies_of(u).any(func(e): return not e.is_fleeing() and not e.data.is_object() \
			and BattleGrid.manhattan(e.cell, from_cell) <= GameData.DOWNWIND_RANGE):
		list.append(["downwind", GameData.DOWNWIND_HIT])
	if target.data.hp * 2 < target.data.max_hp and d.knows("blood_trail"):
		list.append(["blood_trail", GameData.BLOOD_TRAIL_HIT])
	if turn_queue.has(target) and d.knows("out_of_the_shadows"):
		list.append(["out_of_the_shadows", GameData.SHADOWS_HIT])
	if d.knows("knows_both_banners"):
		list.append(["knows_both_banners", GameData.BANNERS_HIT if target.data.is_of_the_peoples() else GameData.KNOWN_FOE_LITTLE])
	if ranged and d.knows("sees_the_opening") and mates_beside(u, target.cell).size() > 0:
		list.append(["sees_the_opening", GameData.OPENING_HIT])
	if round_number >= GameData.LONG_WAR_ROUND and d.knows("the_long_war"):
		list.append(["the_long_war", GameData.LONG_WAR_BONUS])
	if perched(u, from_cell) and d.knows("hawks_patience"):
		list.append(["hawks_patience", GameData.PERCH_HIT])
	if ranged and units.any(func(o): return o != u and o.team == u.team and o.is_alive() and not o.is_fleeing() \
			and o.data.knows("calls_the_wind") and BattleGrid.manhattan(o.cell, from_cell) <= GameData.WIND_RANGE):
		list.append(["calls_the_wind", GameData.WIND_HIT])
	if d.knows("patient_aim") and not free and not u.moved and from_cell == u.cell:
		list.append(["patient_aim", GameData.PATIENT_AIM_HIT])  # step 38h
	if d.knows("biggest_first") and mech.is_big(target):
		list.append(["biggest_first", GameData.BIGGEST_HIT])
	if ranged and d.knows("close_throw") and d.weapon_family() == "thrown" and BattleGrid.manhattan(from_cell, target.cell) <= GameData.CLOSE_THROW_RANGE:
		list.append(["close_throw", GameData.CLOSE_THROW_HIT])  # step 38g
	if ranged and d.knows("parting_shot") and BattleGrid.manhattan(from_cell, target.cell) == 1:
		list.append(["parting_shot", -GameData.PARTING_SHOT_LESS])
	if u.pruned:
		list.append(["pruning_cut", -GameData.PRUNED_LESS])
	if u.blinded:
		list.append(["dirt_in_the_eyes", -GameData.DIRT_LESS])
	if u.wrapped:  # step 33b-2
		list.append(["wrap_the_weapon", -GameData.WRAP_LESS])
	if target.netted:
		list.append(["cast_the_net", GameData.NETTED_HIT])
	if enemies_of(u).any(func(e): return e.is_alive() and BattleGrid.manhattan(e.cell, from_cell) == 1 and e.data.knows("smoke_and_soot")):
		list.append(["smoke_and_soot", -GameData.SOOT_LESS])
	return list


## What they add to a unit's defense against "attacker"'s blow or arrow: [[skill, amount], ...] (BattleUnit.role_defenses has what
## depends on the unit alone).
func origin_defenses(u: BattleUnit, attacker: BattleUnit, ranged: bool, at_cell := NO_CELL) -> Array:
	var list: Array = []
	var cell := u.cell if at_cell == NO_CELL else at_cell
	var d := u.data
	if round_number >= GameData.LONG_WAR_ROUND and d.knows("the_long_war"):
		list.append(["the_long_war", GameData.LONG_WAR_BONUS])
	if attacker != null and int(u.tricks.get(attacker, 0)) > 0 and d.knows("not_the_same_trick"):
		list.append(["not_the_same_trick", int(u.tricks[attacker])])
	if ranged:
		if attacker != null and d.knows("hard_to_see") and BattleGrid.manhattan(attacker.cell, cell) > GameData.HARD_TO_SEE_RANGE:
			list.append(["hard_to_see", GameData.HARD_TO_SEE])
		if perched(u, cell) and d.knows("hawks_patience"):
			list.append(["hawks_patience", GameData.PERCH_RANGED_DEFENSE])
		if round_number <= GameData.WAGONS_ROUNDS and mates_beside(u, cell).any(func(o): return o.data.knows("circle_the_wagons")):
			list.append(["circle_the_wagons", GameData.WAGONS_DEFENSE])
		return list
	if attacker != null and d.knows("wolf_chaser"):
		list.append(["wolf_chaser", GameData.KNOWN_FOE_DEFENSE if attacker.data.is_beast() else GameData.KNOWN_FOE_LITTLE])
	if attacker != null and d.knows("held_the_marches"):
		list.append(["held_the_marches", GameData.KNOWN_FOE_DEFENSE if attacker.data.race_id == "orc" else GameData.KNOWN_FOE_LITTLE])
	if not u.feinted and d.knows("stage_feint"):
		list.append(["stage_feint", GameData.FEINT_DEFENSE])
	if d.knows("cellar_wise"):
		var walls := BattleGrid.DIRS.filter(func(dir): return not grid.in_bounds(cell + dir) or grid.solid(cell + dir)).size()
		if walls > 0:
			list.append(["cellar_wise", mini(GameData.CELLAR_MAX, walls * GameData.CELLAR_DEFENSE)])
	if d.knows("hold_the_gate") and (_gate_post(u, cell + Vector2i.UP) and _gate_post(u, cell + Vector2i.DOWN) \
			or _gate_post(u, cell + Vector2i.LEFT) and _gate_post(u, cell + Vector2i.RIGHT)):
		list.append(["hold_the_gate", GameData.GATE_DEFENSE])
	if d.hp * 2 < d.max_hp and mates_beside(u, cell).any(func(o): return o.data.knows("keeps_the_flock")):
		list.append(["keeps_the_flock", GameData.FLOCK_DEFENSE])
	return list


## Hold the gate: whether an ally, a tree, a rock or a fence stands on this tile.
func _gate_post(u: BattleUnit, cell: Vector2i) -> bool:
	var other := unit_at(cell)
	return grid.solid(cell) or (other != null and other != u and other.team == u.team and not other.is_fleeing())


## Whether this unit stands up on a rock, a fence or crates (or would, on that tile).
func perched(u: BattleUnit, cell: Vector2i) -> bool:
	return u.data.can_fly() and grid.blocked.has(cell)


## What they add to a blow's damage, before armor. (The hand that strikes is already held, see _damage_after_armor.)
func origin_damage(u: BattleUnit, target: BattleUnit) -> int:
	var more := 0
	var d := u.data
	if u.attacks_done > 0 and d.knows("harvest_swing"):
		more += GameData.HARVEST_DAMAGE
	if u.last_hit == target and target != null and d.knows("notch_and_fell"):
		more += GameData.NOTCH_DAMAGE
	if u.heated and d.knows("used_to_the_heat"):
		more += GameData.HEAT_DAMAGE
	if turn_queue.has(target) and d.knows("out_of_the_shadows"):
		more += GameData.SHADOWS_DAMAGE
	if d.knows("lays_them_to_rest") and not target.data.has_trait("undead"):
		more += 1
	if d.knows("against_the_wall") and against_wall(u, target):
		more += GameData.WALL_DAMAGE
	if d.knows("row_by_row"):
		more += mini(GameData.ROWS_MAX, u.rows.size())
	if u.attacks_done == 0 and (d.knows("thundering_charge") or d.knows("headlong_charge")):  # step 26: the boars charge as the centaurs do
		more += mini(GameData.CHARGE_MAX, u.steps_taken)
	if u.attacks_done == 0 and u.dived and d.knows("diving_strike"):
		more += GameData.DIVE_DAMAGE
	if u.bristled:
		more += GameData.WORSE_DAMAGE if d.knows("worse_when_hurt") else GameData.BRISTLING_DAMAGE  # step 38e (step 43d: a tamed one's)
	if u.fury > 0 and d.knows("blood_fury"):  # step 23e-3
		more += u.fury * GameData.FURY_DAMAGE
	if u.frenzied:
		more += GameData.FRENZY_DAMAGE  # step 38g
	if u.oath_until >= round_number:
		more += GameData.OATH_DAMAGE
	if round_number <= GameData.SHARPENED_ROUNDS and units.any(func(o): return o.team == u.team and o.is_alive() and o.data.knows("sharpened_last_night")):
		more += 1
	return more


## Against the wall: whether a rock, a tree, a fence or the board's edge is right behind the target, seen from "u" in a straight
## line.
func against_wall(u: BattleUnit, target: BattleUnit) -> bool:
	var way := target.cell - u.cell
	if way.x != 0 and way.y != 0:
		return false
	var behind_it := target.cell + way.sign()
	return not grid.in_bounds(behind_it) or grid.solid(behind_it)


## The fatigue their skills take off an attack's: Dawn to dusk, late in the battle, and Stonefoot, for who has hardly moved.
func attack_ease(u: BattleUnit) -> int:
	var less := 0
	if round_number >= GameData.DUSK_ROUND and u.data.knows("dawn_to_dusk"):
		less += GameData.DUSK_FATIGUE
	if u.steps_taken <= 1 and u.data.knows("stonefoot"):
		less += GameData.STONEFOOT_FATIGUE
	return less


## The fatigue of walking so many tiles (Endless stride: the free ones cost none).
func walk_fatigue(u: BattleUnit, steps: int) -> int:
	var paid := maxi(0, steps - u.free_steps) if u.data.knows("endless_stride") else steps
	return paid * step_fatigue(u)


## Whether nothing pushes this unit or swings it round: its heels in the mud (step 18e) or its Deck legs.
## Step 35a: Rooted below full strength (the Load off heavy) holds as a chance, rolled only when a push or a pull
## happens ("roll"); a preview counts it only at full strength.
func immovable(u: BattleUnit, roll := false) -> bool:
	if u.data.heel_gift("war_hog") > 0:
		return true  # step 43b
	if GameData.item(u.data.gear("hooves")).get("holds", false):
		return true  # step 45a: spiked shoes
	if BattleBridge.is_head(u):
		return true  # step 46a: it is not going anywhere without the rest
	if u.heels or u.data.knows("deck_legs") or u.data.knows("heavy_with_eggs") or u.data.knows("ironback"):
		return true
	var s := u.data.skill_strength("rooted")  # step 20a-3: Rooted
	return s >= 1.0 or (roll and s > 0.0 and rng.randf() < s)


## Step 35b, Rhythm (the Light tree's tier 2): a miss on a fighter who knows it adds a beat (up to RHYTHM_MOST), an attack
## that lands ends it; the beats count for the skill's strength at their Load.
func _keep_rhythm(u: BattleUnit, hit: bool) -> void:
	if hit:
		if u.rhythm > 0:
			u.rhythm = 0
			u.queue_redraw()
		return
	if u.data.is_object() or u.data.skill_strength("rhythm") <= 0.0 or u.rhythm >= GameData.RHYTHM_MOST:
		return
	u.rhythm += 1
	if u.rhythm_defense() > 0:
		_float_text(u, tr("Rhythm +%d") % u.rhythm_defense(), Color(0.7, 0.95, 0.85), 26.0)


## Step 35a: sets the once-flag "flag" of "u" and says whether the armor skill "id" works this time (armor_skill_fires).
func _spend_once(u: BattleUnit, flag: String, id: String) -> bool:
	u.set(flag, true)
	return armor_skill_fires(u, id)


## Step 35b: Spread the blow works SPREAD_TIMES a battle; each try is spent whether its chance fires or not.
func _spend_spread(u: BattleUnit) -> bool:
	u.spread_used += 1
	return armor_skill_fires(u, "spread_the_blow")


## Step 35b, A step aside's opening: a melee blow (not a free one) that misses a fighter who knows it leaves the striker
## open: their next attack on that striker, until the end of the next round, gets STEP_ASIDE_OPENING to hit (for the skill's
## strength at their Load). Kept in "openings": striker -> [bonus, round it was made].
func _leave_opening(u: BattleUnit, foe: BattleUnit) -> void:
	var bonus := roundi(GameData.STEP_ASIDE_OPENING * u.data.skill_strength("step_aside"))
	if bonus > 0 and u.is_alive() and not u.data.is_object():
		u.openings[foe] = [bonus, round_number]


## Step 35b: the opening "u" has on "target" now (0: none, or it was made more than a round ago).
func opening_on(u: BattleUnit, target: BattleUnit) -> int:
	var o = u.openings.get(target, null)
	if o == null or round_number > int(o[1]) + 1:
		return 0
	return int(o[0])


## Step 35b, Quick reflexes: whether "u" has yet to act this round (still waiting in the queue, not begun).
func yet_to_act(u: BattleUnit) -> bool:
	return u != current and turn_queue.has(u) and not u.has_waited


## Step 35a: set by a push or a pull that the target's Rooted stopped (the log then says they stood firm, not that they
## had nowhere to go).
var _firm := false


## Step 35a: whether an armor skill that cannot be partly on works this time: always at full strength, else as a chance
## equal to its strength (the owner, 2026-12-21). Rolled only below full strength.
func armor_skill_fires(u: BattleUnit, id: String) -> bool:
	var s := u.data.skill_strength(id)
	return s >= 1.0 or (s > 0.0 and rng.randf() < s)


## Whether they walk away from everyone with no free attack: slipping (Knife and smoke, Nobody saw a thing), or fleeing with
## Run for it.
func slips_away(u: BattleUnit) -> bool:
	return u.slipping or u.data.knows("treads_on_nothing") or (u.is_fleeing() and u.data.knows("run_for_it"))


## Who makes "unit" stop on the tile it steps to (Halt!): the first enemy with the skill it comes next to; null for nobody.
func halter_at(unit: BattleUnit, from: Vector2i, to: Vector2i) -> BattleUnit:
	for e in enemies_of(unit):
		if e.is_alive() and not e.halted and not e.is_fleeing() and BattleGrid.manhattan(e.cell, to) == 1 \
				and BattleGrid.manhattan(e.cell, from) != 1 and e.data.knows("halt"):
			return e
	return null


## A blow that would bring them down, when an ally beside them holds the roof up (Pit prop, once a battle): what it does instead.
func _propped(target: BattleUnit, dmg: int) -> int:
	if dmg > 0 and not target.unfeeling_used and target.data.knows("unfeeling"):  # step 38f
		target.unfeeling_used = true
		target.unfelt_now = true
		_float_text(target, tr("Feels nothing!"), Color(0.75, 0.9, 1.0), 26.0)
		hud.log_message(tr("The blow goes in, and %s feels nothing.") % _name_bb(target))
		return 0
	if dmg >= target.data.hp and not target.deathless_used and target.data.knows("deathless"):
		target.deathless_used = true
		_float_text(target, tr("Deathless!"), Color(0.75, 0.9, 1.0), 26.0)
		hud.log_message(tr("%s should fall, and does not: it stands with 1 Health, and those who see it lose heart.") % _name_bb(target))
		for o in mech.foes_within(target, GameData.DEATHLESS_RANGE):
			if not feels_no_fear(o):
				morale_check(o, GameData.NERVE_BONUS)
		return target.data.hp - 1
	if dmg < target.data.hp:
		return dmg
	if not target.hard_used and target.data.knows("dies_hard"):  # step 26: a boar fights on with a mortal wound
		target.hard_used = true
		_float_text(target, tr("Dies hard!"), Color(0.95, 0.6, 0.45), 26.0)
		hud.log_message(tr("%s takes a mortal wound and fights on with 1 Health.") % _name_bb(target))
		return target.data.hp - 1
	if not target.lives_used and target.data.knows("nine_lives"):  # step 43c
		target.lives_used = true
		if hud != null:  # the rules' tests run without one
			_float_text(target, tr("Nine lives!"), Color(0.95, 0.85, 0.5), 26.0)
			hud.log_message(tr("%s should be dead, twists out of it somehow and lands on its feet with 1 Health.") % _name_bb(target))
		return target.data.hp - 1
	for mate in mates_beside(target):
		if not mate.prop_used and mate.data.knows("pit_prop"):
			mate.prop_used = true
			_float_text(target, tr("Pit prop!"), Color(0.7, 0.95, 0.7), 26.0)
			hud.log_message(tr("%s takes the weight: %s stays on their feet with 1 Health.") % [_name_bb(mate), _name_bb(target)])
			return target.data.hp - 1
	if not target.stubborn_used and target.data.knows("too_stubborn_to_fall"):  # step 23e-3: the late orcs
		target.stubborn_used = true
		tally(target, "too_stubborn_to_fall")
		if hud != null:
			_float_text(target, tr("Too stubborn to fall!"), Color(0.95, 0.5, 0.35), 26.0)
			hud.log_message(tr("%s should be dead, and stays on their feet with 1 Health.") % _name_bb(target))
		return target.data.hp - 1
	return dmg


## The start of their turn, for these skills: what the last one left is over, the poison does its work.
func _begin_origin_turn(u: BattleUnit) -> void:
	u.last_stance = u.stance()
	u.attacks_done = 0
	u.data.ap_less = 0
	u.feinted = false
	u.shot_seen = false
	u.ward_spent = false
	u.halted = false
	u.stepped = false  # step 20a-3
	u.thin_used = false
	u.mail_took = false
	u.twig_used = false
	u.dived = false
	u.poled = false
	u.trampled = false
	u.loosed = false
	u.heated = u.fatigue * 2 > u.max_fatigue
	if u.playing_dead:
		u.playing_dead = false
		if hud != null:
			hud.log_message(tr("%s was not dead at all.") % _name_bb(u))
	if u.poison > 0:
		u.poison -= 1
		var lost := mini(GameData.POISON_DAMAGE, u.data.hp - 1)  # it weakens, it does not kill
		if lost > 0:
			u.data.hp -= lost
			if hud != null:  # the rules' tests run without one
				_float_text(u, "-%d" % lost, Color(0.6, 0.85, 0.4))
				hud.log_message(tr("The poison burns in %s: %d Health lost.") % [_name_bb(u), lost])
		u.queue_redraw()
	if u.bleed_turns > 0:  # step 23e-2: Tearing jaws
		u.bleed_turns -= 1
		var lost := mini(u.bleed, u.data.hp - 1)  # as the poison: it weakens, a blow has to finish
		if lost > 0:
			u.data.hp -= lost
			if hud != null:
				_float_text(u, "-%d" % lost, Color(0.85, 0.2, 0.2))
				hud.log_message(tr("%s bleeds: %d Health lost.") % [_name_bb(u), lost])
		if u.bleed_turns == 0:
			u.bleed = 0
		u.queue_redraw()


## The end of their turn (not a wait): what lasted until here, and the stone that stands.
func _end_origin_turn(u: BattleUnit) -> void:
	u.attacks_done = 0
	u.data.ap_less = 0
	u.dived = false
	u.heated = false
	u.pruned = false
	u.salted = false
	u.cold_grip = false  # step 38f
	if u.cell == u.stone_cell and u.data.knows("throne_sitter") and u.armor_worn() > 0:
		var mended := mini(GameData.THRONE_ARMOR, u.armor_worn())
		u.armor_back += mended
		if hud != null:
			hud.log_message(tr("%s sits unmoved, and the armor closes: %d points back.") % [_name_bb(u), mended])
	u.netted = false
	u.blinded = false
	u.wrapped = false  # step 33b-2
	u.stood = mini(GameData.STONE_TURNS, u.stood + 1) if u.cell == u.stone_cell else 0
	u.stone_cell = u.cell


## What a hit of theirs leaves on an enemy, beyond its damage; not from a free attack: the shots' free tiles, the pole's push,
## the trample.
func _origin_on_hit(u: BattleUnit, target: BattleUnit, ranged: bool, free: bool, blow := true) -> void:
	if u.team == target.team or not target.is_alive() or not units.has(target) or not u.is_alive():
		return
	if u.data.knows("pruning_cut"):
		target.pruned = true
	if u.data.knows("salt_in_the_wound"):
		target.salted = true
	if ranged and blow and u.data.knows("corrosive"):
		mech.knock_armor(target)  # step 38d
	if free or ranged or not blow:
		return
	if not u.poled and u.data.max_range() >= 2 and u.data.knows("long_pole"):
		u.poled = true
		await _push(u, target)
	if not u.trampled and u.steps_taken >= GameData.TRAMPLE_TILES and BattleGrid.manhattan(u.cell, target.cell) == 1 and u.data.knows("trample"):
		var there := target.cell
		if await _push(u, target):
			u.trampled = true
			hud.log_message(tr("%s tramples forward.") % _name_bb(u))
			if GameData.item(u.data.gear("hooves")).get("stumbles", false) and target.is_alive() and _lose_ap(target, GameData.SWEEP_AP):  # step 45a: war shoes
				_float_text(target, tr("Off balance!"), Color(0.95, 0.85, 0.5), 26.0)
			await u.move_along([there], grid)
			if u == current:
				grid.set_active_cell(u.cell)


## What a weapon's wound leaves: the attacker's tally of rows and its poison, the trick learned, the ward spent.
func _origin_on_wound(u: BattleUnit, target: BattleUnit) -> void:
	target.ward_spent = true
	if u.team == target.team:
		return
	if target.is_alive() and target.data.knows("bristling"):
		target.bristled = true  # step 38e
	if target.is_alive() and target.data.knows("alarm_scent"):
		mech.alarm(target)  # step 38b
	if target.is_alive() and target.data.knows("blood_fury") and target.fury < GameData.FURY_MOST:  # step 23e-3: angrier
		target.fury += 1
		tally(target, "blood_fury")
	u.rows[target] = true
	if target.data.knows("not_the_same_trick"):
		target.tricks[u] = mini(GameData.TRICK_MAX, int(target.tricks.get(u, 0)) + GameData.TRICK_DEFENSE)
	if target.is_alive() and (u.data.knows("nightshade") or u.data.knows("venom") or (u.data.heel_gift("tame_spitter") > 0 and not bool(u.data.weapon()["ranged"])) or (u.oiled and Flasks.takes_oil(u) and not bool(u.data.weapon()["ranged"]))) and not target.data.has_trait("undead") and not target.data.is_object():  # step 23e: a spider's Venom too
		tally(u, "poison")
		var turns: int = mech.poison_turns(u)  # step 38d: a broodmother's a turn longer
		if u.oiled:
			turns = maxi(turns, GameData.OIL_TURNS)  # step 42c
		if campaign and target.team == GameData.TEAM_PLAYER and not target.ally:  # step 32d: the lichen flask
			turns = Gifts.poison_turns(turns)
		target.poison = maxi(target.poison, turns)
		target.queue_redraw()
	if target.is_alive() and (u.data.knows("tearing_jaws") or u.data.knows("ripping_tusks")) and target.bleeds_on():  # step 23e-2: the undead do not bleed; step 26: a razorback's tusks too
		tally(u, "bleed")
		target.bleed = mini(GameData.BLEED_MOST, target.bleed + GameData.BLEED_DAMAGE)
		target.bleed_turns = GameData.BLEED_TURNS
		target.queue_redraw()


## Bringing an enemy down.
func _origin_on_kill(u: BattleUnit, target: BattleUnit) -> void:
	if u.data.knows("clear_the_stand"):
		u.data.ap_less = GameData.CLEAR_STAND_AP
	if u.data.knows("light_fingers"):
		_picked_over[target.data] = true
	if u.is_company() and u.data.knows("paid_by_the_head"):
		_bounty += GameData.HEAD_GOLD
	var wavering := units.filter(func(o): return o != u and o.team == u.team and o.morale == GameData.Morale.SHAKEN)
	if not u.killed and not wavering.is_empty() and u.data.knows("first_over_the_side"):
		for o in wavering:
			o.set_morale(GameData.Morale.STEADY)
			_float_text(o, tr("Regained courage!"), Color(0.6, 0.9, 0.55), 26.0)
		hud.log_message(tr("%s is first over the side: the shaken take heart.") % _name_bb(u))
	u.killed = true
	if u == current and u.data.knows("bloodlust"):  # step 38c
		u.ap += GameData.BLOODLUST_AP
		tally(u, "bloodlust")
		_float_text(u, tr("Bloodlust!"), Color(1.0, 0.4, 0.3), 26.0)
		hud.log_message(tr("The kill drives %s on: %d AP more.") % [_name_bb(u), GameData.BLOODLUST_AP])
	if u.data.knows("plays_to_the_crowd"):
		for o in units:
			if o != u and o.team == u.team and o.is_alive() and BattleGrid.manhattan(o.cell, u.cell) <= GameData.CROWD_RANGE:
				o.add_fatigue(-GameData.CROWD_FATIGUE)


## The step of morale someone recovers: one, or straight to steady from a flight (Run for it).
func _recover_step(u: BattleUnit) -> void:
	u.set_morale(GameData.Morale.STEADY if u.is_fleeing() and u.data.knows("run_for_it") else u.morale - 1)


## Litany: the first ally shaken near them in the battle is steadied at once.
func _litany(u: BattleUnit) -> void:
	if u.morale != GameData.Morale.SHAKEN:
		return
	for o in units:
		if o != u and o.team == u.team and o.is_alive() and not o.is_fleeing() and not o.litany_used \
				and BattleGrid.manhattan(o.cell, u.cell) <= GameData.LITANY_RANGE and o.data.knows("litany"):
			o.litany_used = true
			u.set_morale(GameData.Morale.STEADY)
			if hud != null:
				_float_text(u, tr("Regained courage!"), Color(0.6, 0.9, 0.55), 26.0)
				hud.log_message(tr("%s's litany reaches %s, who holds.") % [_name_bb(o), _name_bb(u)])
			return


## Step 18b: what a Parry gives this unit (more with The whole blade).
func parry_bonus(u: BattleUnit) -> int:
	return GameData.PARRY_BONUS + int(u.data.act_mod("parry", "bonus"))


## Step 18b: Dug in (crossbows): to hit, from where they stand, if they have not moved this turn.
func dug_in_bonus(u: BattleUnit, from_cell: Vector2i) -> int:
	return GameData.DUG_IN_HIT if not u.moved and from_cell == u.cell and u.data.knows("dug_in") else 0


## Step 18c: what the fighting styles add to every attack's chance: the shield that opened the way (Board first), one foe
## alone (One at a time) and the blows read (Reads the arm).
func style_hit(u: BattleUnit, from_cell: Vector2i) -> int:
	var bonus := u.read_hit
	if u.board_first:
		bonus += GameData.BOARD_FIRST_HIT
	if u.data.knows("one_at_a_time") and foes_beside(u, from_cell) == 1:
		bonus += GameData.LONE_FOE_HIT
	return bonus


## Step 18c: how many enemies still fighting stand next to this unit (or to the tile it would be on).
func foes_beside(u: BattleUnit, at_cell := NO_CELL) -> int:
	var cell := u.cell if at_cell == NO_CELL else at_cell
	return enemies_of(u).filter(func(e): return BattleGrid.manhattan(e.cell, cell) == 1 and not e.is_fleeing() and not e.data.is_object()).size()


## Step 18c: the defense, against arrows too, an ally's Shield Wall next to this unit lends it (Room behind it).
func wall_cover(u: BattleUnit, at_cell := NO_CELL) -> int:
	var cell := u.cell if at_cell == NO_CELL else at_cell
	for dir in BattleGrid.DIRS:
		var other := unit_at(cell + dir)
		if other != null and other != u and other.team == u.team and other.shield_wall and other.data.knows("room_behind_it"):
			return GameData.WALL_COVER
	return 0


## Step 20a-1: each fighter of the battle -> its unit (the fallen's too, gone from `units`).
var _fought_by := {}


## Step 20a-1: the armor points the company and its allies lost in this battle stay off their pieces (Combatant.wear_armor),
## until mended; the enemies' armor goes nowhere.
func _keep_wear() -> void:
	for c in _fought_by:
		var u: BattleUnit = _fought_by[c]
		if u.team == GameData.TEAM_PLAYER:
			c.wear_armor(u.armor_worn(), u.head_lost)  # step 20b: the helmet keeps its own


## Shield Wall's bonus for this unit (Steady wall adds to it).
func shield_wall_bonus(u: BattleUnit) -> int:
	return GameData.SHIELD_WALL_BONUS + u.data.skill_mod("shield_wall")


## Part of the target's shield defense the attacker's skills ignore (Hew: half).
func shield_cut(attacker: BattleUnit, target: BattleUnit, ranged: bool) -> int:
	var percent := attacker.data.skill_mod("shield_cut")
	if percent <= 0 or not target.data.has_shield():
		return 0
	return int(round(target.shield_now(ranged) * mini(percent, 100) / 100.0))


## Defense a Shield brother standing next to the unit gives it (the best one; they do not add up).
func guard_bonus(u: BattleUnit, at_cell := NO_CELL) -> int:
	var cell := u.cell if at_cell == NO_CELL else at_cell
	var best := 0
	for dir in BattleGrid.DIRS:
		var other := unit_at(cell + dir)
		if other != null and other != u and other.team == u.team and other.is_alive() and not other.is_fleeing():
			best = maxi(best, other.data.skill_mod("guard"))
	return best


## Arrows lose 5% per tile beyond the 3rd (Eagle eye: half of that).
func distance_penalty(attacker: BattleUnit, distance: int) -> int:
	var penalty := maxi(0, distance - 3) * 5
	if attacker.data.knows("eagle_eye"):
		penalty = int(penalty / 2.0)
	return penalty


## Multiplier for the weapon's raw damage (Executioner: +30% against anyone below half health).
func damage_mult(attacker: BattleUnit, target: BattleUnit) -> float:
	var mult := 1.0
	if attacker.data.has_skill("executioner") and target.data.hp * 2 < target.data.max_hp:
		mult += GameData.EXECUTIONER_BONUS
	# Step 35b, Quick reflexes: a foe who has not acted yet this round, for its strength at the Load. Step 36b: a blow from hiding; of the
	# two the bigger counts whole and the other for half.
	var first := GameData.FIRST_STRIKE * attacker.data.skill_strength("quick_reflexes") if yet_to_act(target) else 0.0
	var hidden := GameData.SURPRISE_DAMAGE if from_hiding(attacker, target) else 0.0
	return mult + maxf(first, hidden) + minf(first, hidden) / 2.0


## Damage of a blow (x = minimum, y = maximum), with armor already subtracted; of that action, if one is given.
func damage_range(attacker: BattleUnit, target: BattleUnit, action := "") -> Vector2i:
	var was := attacker.data.hold(action)
	var raw := attacker.data.weapon_damage()
	attacker.data.hand = was
	return Vector2i(_damage_after_armor(attacker, target, raw.x, action), _damage_after_armor(attacker, target, raw.y, action))


## The Health a blow of "raw" takes (see _blow_outcome).
func _damage_after_armor(attacker: BattleUnit, target: BattleUnit, raw: int, action := "") -> int:
	return _blow_outcome(attacker, target, raw, action).x


## Step 20a-1: [Health taken, armor points worn] by a blow of "raw" (the weapon's roll) on the target as it is now. The
## blow is the roll with what the skills and the action add and multiply (an Overhead cut's 1.5);
## then the armor's layer takes its share (armor_split), and last what softens a wound (Rides the blow, Ward marks...).
## Step 20b: on the head ("head"), the blow does HEAD_DAMAGE times as much and meets the head's layer alone.
func _blow_outcome(attacker: BattleUnit, target: BattleUnit, raw: int, action := "", head := false) -> Vector2i:
	var a: Dictionary = GameData.ACTIONS.get(action, {})
	# Step 18b: what their skills add to this action, and to blows against light or heavy armor.
	var d := attacker.data
	var was := d.hold(action)
	raw += int(a.get("add", 0)) + int(d.act_mod(action, "add")) + d.skill_mod("heavy_damage" if target.data.band_strength("heavy") >= 0.5 else "light_damage")  # step 35a: by the Load
	raw += role_damage(attacker, target) + origin_damage(attacker, target)  # steps 18f, 18g
	if action == "run_down":
		raw += attacker.steps_taken * GameData.RUN_DAMAGE * (2 if target.is_fleeing() else 1)  # step 43b
	var mult := damage_mult(attacker, target) * (float(a.get("damage", 1.0)) + d.act_mod(action, "damage"))
	if target.data.has_trait("undead") and d.knows("lays_them_to_rest"):
		mult *= GameData.REST_DAMAGE  # step 18g
	if a.get("mercy", false):
		mult *= GameData.MERCY_DAMAGE if is_helpless(attacker, target) else GameData.MERCY_WEAK
	if d.weapon()["ranged"] and target.data.knows("arrows_glance_off"):
		mult *= lerpf(1.0, GameData.GLANCE_SHARE, target.data.skill_strength("arrows_glance_off"))  # step 20a-3; 35a: by its strength
	if attacker.etched != "" and d.gear(d.hand if d.hand != "" else "right_hand") == attacker.etched:
		mult *= GameData.ETCHED_DAMAGE  # step 43e
	if head:
		mult *= GameData.HEAD_DAMAGE  # step 20b
		if target.data.knows("thick_skull"):
			mult *= GameData.THICK_SKULL_SHARE  # step 38g
	if target.advancing:
		mult *= GameData.ADVANCE_SHARE  # step 38g: on its own turn, so a free blow
	if d.knows("knife_in_the_back") and mech.in_the_back(attacker, target, attacker.cell):
		mult *= GameData.BACK_SHARE  # step 38h
	if target.heaped:  # step 38f
		mult *= GameData.HEAP_BLUNT if attack_kind(attacker, action) == "blunt" else GameData.HEAP_LESS
	if target.data.knows("wet_hair") and not mech.by_water(target.cell):
		mult *= GameData.DRY_SHARE  # step 41j
	if target.data.knows("waterlogged") and attack_kind(attacker, action) != "cut":
		mult *= GameData.WATERLOGGED_SHARE  # step 41j
	if d.weapon()["ranged"] and target.data.knows("feathers_of_bronze"):
		mult *= GameData.BRONZE_SHARE  # step 41i
	if not d.weapon()["ranged"] and target.data.knows("helmet_head") and foes_beside(target) <= 1:
		mult *= GameData.HELMET_HEAD_SHARE  # step 38b
	if d.knows("the_butchers_block") and d.weapon_family() == "cleaver" and target.bleed_turns > 0:
		mult *= GameData.BUTCHER_SHARE  # step 33b-2
	var blow := maxi(0, int(round(raw * mult)))
	if attacker.blow_share != 1.0:
		blow = int(round(blow * attacker.blow_share))  # step 18d: the other hand's free blow
	var split := armor_split(attacker, target, blow, action, head)
	d.hand = was
	var dealt := split.x
	if not target.rode and target.data.knows("rides_the_blow"):
		dealt = int(round(dealt * GameData.RIDES_SHARE))  # step 18f
	if not target.ward_spent and mates_beside(target).any(func(o): return o.data.knows("ward_marks")):
		dealt -= GameData.WARD_LESS  # step 18g
	if mech.ruff_ready(target):
		dealt = ceili(dealt / 2.0)  # step 43b
	if attacker.blow_share == 1.0 and attacker.data.knows("ancestral_steel"):
		dealt = maxi(GameData.ANCESTRAL_LEAST, dealt)
	if target.data.knows("the_last_plate") and target.armor_max() > 0 and target.armor_now() * 2 >= target.armor_max():
		# Step 20a-3; step 35a: below full strength the most a hit takes grows toward all of their Health.
		var most := lerpf(1.0, GameData.LAST_PLATE_MOST, target.data.skill_strength("the_last_plate"))
		dealt = mini(dealt, maxi(1, int(target.data.max_hp * most)))
	# Step 33b-1: a blow the armor took whole (nothing past its seal, nothing left over when it broke) takes no Health;
	# any other hit takes at least 1.
	if split.x <= 0 and split.y > 0 and dealt <= 0:
		return Vector2i(0, split.y)
	return Vector2i(maxi(1, dealt), split.y)


## Step 20a-1: how a blow of "blow" points meets the target's armor: [Health, armor points worn]. While the armor has
## points, the weapon's through share goes to Health and the rest wears the armor, times its vs_armor; if that breaks
## the armor, what the armor could not hold lands on Health whole. With no armor left, all of it lands. An action that
## ignores armor (Find the gap) goes all through and wears nothing. (Called with the attacker's hand already held.)
## Step 20b: the layer it meets is the head's ("head") or the body's.
func armor_split(attacker: BattleUnit, target: BattleUnit, blow: int, action := "", head := false) -> Vector2i:
	var left := target.layer_now(head)
	if left <= 0 or blow <= 0:
		return Vector2i(blow, 0)
	if GameData.ACTIONS.get(action, {}).get("ignores_armor", false):
		if not target.data.knows("no_gap_to_find"):
			return Vector2i(blow, 0)
		# Step 20a-3, No gap to find: half goes through, the rest meets the armor (step 35a: less of it meets the armor as
		# the Load leaves heavy).
		var half := int(blow * (1.0 - 0.5 * target.data.skill_strength("no_gap_to_find")))
		var met := armor_split(attacker, target, blow - half, "", head)
		return Vector2i(half + met.x, met.y)
	var ways := attacker.data.armor_through()
	var through := clampf(ways.x + attacker.data.act_mod(action, "pierce") * GameData.PIERCE_THROUGH, 0.0, 1.0)
	var vs := maxf(0.05, ways.y)
	if target.data.knows("rings_that_turn"):  # step 20a-3; step 20b: every cut, by its kind; step 35b: thrusts too, less
		var kind := attack_kind(attacker, action)
		var less := GameData.RINGS_LESS if kind == "cut" else (GameData.RINGS_LESS_THRUST if kind == "pierce" else 0.0)
		through = maxf(0.0, through - less * target.data.skill_strength("rings_that_turn"))
	if target.data.knows("well_oiled"):
		vs *= lerpf(1.0, GameData.OILED_WEAR, target.data.skill_strength("well_oiled"))  # step 20a-3; 35a: by its strength
	# Step 33b-1, armor that holds: the layer's condition seals off part of the through share; only the rest reaches Health.
	var condition := target.layer_condition(head)
	var gap := int(GameData.ACTIONS.get(action, {}).get("gap_step", 0))  # step 33b-2: Open the wound meets it as more worn
	if condition >= 0 and gap > 0:
		condition = mini(condition + gap, GameData.ARMOR_CONDITIONS.size() - 1)
	through = maxf(0.0, through - GameData.condition_seal(condition))
	through = maxf(through, float(GameData.ACTIONS.get(action, {}).get("past_armor", 0.0)))  # step 38b
	var past := int(round(blow * through))
	var rest := blow - past
	var wear := int(round(rest * vs))
	if wear <= left:
		return Vector2i(past, wear)
	var held := int(floor(left / vs))  # what of the rest the armor still took before it gave
	return Vector2i(past + rest - held, left)


## Step 18b: is the target helpless for a Last kindness: reeling, staked to the ground, or below MERCY_BELOW of its Health
## (MERCY_BELOW_MASTER for who knows Knife and smoke)?
func is_helpless(attacker: BattleUnit, target: BattleUnit) -> bool:
	var below := GameData.MERCY_BELOW_MASTER if attacker.data.knows("knife_and_smoke") else GameData.MERCY_BELOW
	return target.ap_penalty > 0 or target.rooted or target.data.hp < target.data.max_hp * below


## Step 20b: the kind of damage a blow does (cut, pierce or blunt): the action's own "damage_kind" (Shield bash: blunt),
## or the weapon's in the hand at work.
func attack_kind(attacker: BattleUnit, action := "") -> String:
	var own := str(GameData.ACTIONS.get(action, {}).get("damage_kind", ""))
	if own != "":
		return own
	var was := attacker.data.hold(action)
	var kind := attacker.data.damage_kind()
	attacker.data.hand = was
	return kind


## Step 20b: the chance (in %) that a hit lands on the target's head: HEAD_HIT_MELEE in melee, HEAD_HIT_RANGED for a shot,
## plus the action's "head_hit"; 0 for a body with no head (beasts, the wagon).
func head_chance(attacker: BattleUnit, target: BattleUnit, action := "") -> int:
	if not target.data.has_head():
		return 0
	if target.kneeling:
		return 100  # step 43a
	var was := attacker.data.hold(action)
	var ranged := bool(attacker.data.weapon()["ranged"])
	attacker.data.hand = was
	var chance := (GameData.HEAD_HIT_RANGED if ranged else GameData.HEAD_HIT_MELEE) + int(GameData.ACTIONS.get(action, {}).get("head_hit", 0))
	return clampi(chance, 0, 100)


## Step 20b: tests set this to "head" or "body" to pick where every hit lands ("" rolls it).
var force_part := ""


## Step 20b: rolls where a hit lands: true for the head.
func _roll_head(attacker: BattleUnit, target: BattleUnit, action := "") -> bool:
	if target.kneeling and target.data.has_head():
		target.kneeling = false  # step 43a: that blow
		return true
	if force_part != "":
		return force_part == "head" and target.data.has_head()
	var chance := head_chance(attacker, target, action)
	return chance > 0 and rng.randi_range(1, 100) <= chance


## Step 20c: the chance (0 to 1) that a blow taking "dmg" Health injures the target: none below INJURY_AT of their full Health,
## INJURY_CHANCE_LOW there, rising to INJURY_CHANCE_HIGH at INJURY_SURE_AT; a beast only from BEAST_INJURY_AT; never the undead
## nor an object.
func injury_chance(target: BattleUnit, dmg: int) -> float:
	var d := target.data
	if bout != null or d.is_object() or d.has_trait("undead") or d.max_hp <= 0:  # (step 42f: blunted edges)
		return 0.0
	var share := float(dmg) / float(d.max_hp)
	if d.body_type() == "beast":
		return GameData.INJURY_CHANCE_HIGH if share >= GameData.BEAST_INJURY_AT else 0.0
	if share < GameData.INJURY_AT:
		return 0.0
	var t := clampf((share - GameData.INJURY_AT) / (GameData.INJURY_SURE_AT - GameData.INJURY_AT), 0.0, 1.0)
	return lerpf(GameData.INJURY_CHANCE_LOW, GameData.INJURY_CHANCE_HIGH, t)


## Step 20c: the injuries a blow of this kind can cause on that part (GameData.BATTLE_INJURIES).
static func injuries_for(kind: String, head: bool) -> Array:
	return GameData.BATTLE_INJURIES["head" if head else "body"].get(kind, GameData.BATTLE_INJURIES["head" if head else "body"]["blunt"])


## Step 20c: tests set this to "yes" or "no" to decide every injury roll ("" rolls it).
var force_injury := ""
## Step 20c: the company's people injured during this battle -> the injury ids, for the end window.
var _hurt_in_battle := {}
## Step 20d: the company's people scarred for good by a blow in this battle -> the lasting injury's id.
var _scarred_in_battle := {}
## Step 20d: tests set this to "yes" or "no" to decide the roll for a lasting injury from a blow ("" rolls it).
var force_scar := ""


## Step 20d: the lasting injury a blow of this kind on that part leaves (GameData.LASTING_BY_BLOW).
static func scar_for(kind: String, head: bool) -> String:
	var part: Dictionary = GameData.LASTING_BY_BLOW["head" if head else "body"]
	return str(part.get(kind, part["blunt"]))


## Step 20d: very rarely (LASTING_FROM_BLOW) a blow of INJURY_SURE_AT of full Health or more scars for good, by its kind and the
## part hit: not a beast, the undead nor an object, nor one already carrying that scar. Returns true if it did.
func _scar(attacker: BattleUnit, target: BattleUnit, dmg: int, head: bool, action := "") -> bool:
	var d := target.data
	if bout != null or d.is_object() or d.has_trait("undead") or d.body_type() == "beast" or d.max_hp <= 0:
		return false
	if float(dmg) / float(d.max_hp) < GameData.INJURY_SURE_AT or force_scar == "no":
		return false
	if force_scar != "yes" and rng.randf() >= GameData.LASTING_FROM_BLOW * float(GameData.ACTIONS.get(action, {}).get("maims", 1.0)):  # (step 38c)
		return false
	var id := scar_for(attack_kind(attacker, action), head)
	if not d.add_scar(id):
		return false
	if GameData.LASTING_INJURIES[id]["stats"].has("endurance"):  # the pool shrinks at once
		target.max_fatigue = d.max_fatigue()
		target.fatigue = mini(target.fatigue, target.max_fatigue)
	tally(target, "scarred")
	if target.is_company():
		d.change_mood(GameData.LASTING_MOOD)
		_scarred_in_battle[d] = id
	_float_text(target, tr("Scarred for good!"), Color(0.74, 0.56, 0.86), 24.0)
	if hud != null:
		hud.log_message(tr("%s is scarred for good: %s.") % [_name_bb(target), Combatant.scar_text(id)])
	morale_check(target, GameData.MORALE_BONUS_INJURED)
	return true


## Step 20c: a blow that took "dmg" Health of a target still standing may injure it on the spot (injury_chance): an injury
## picked by the blow's kind and the part hit (one they do not carry first), weighing at once, a floating word, a log line, and
## a Resolve test. Returns true if it injured.
func _injure(attacker: BattleUnit, target: BattleUnit, dmg: int, head: bool, action := "") -> bool:
	if not target.is_alive() or target.data.hp <= 0:
		return false
	if _scar(attacker, target, dmg, head, action):  # step 20d: very rarely, for good, in place of a passing injury
		return true
	var chance := injury_chance(target, dmg)
	if force_injury == "no" or chance <= 0.0 or (force_injury != "yes" and rng.randf() >= chance):
		return false
	var options := injuries_for(attack_kind(attacker, action), head)
	var fresh := options.filter(func(id): return not target.data.has_injury(id))
	var pool := fresh if not fresh.is_empty() else options
	var id: String = pool[rng.randi() % pool.size()]
	var info: Dictionary = GameData.INJURIES[id]
	target.data.add_injury(id, str(info["stat"]), int(info["amount"]), float(rng.randi_range(info["days"][0], info["days"][1])))
	if str(info["stat"]) == "endurance":  # the pool shrinks at once
		target.max_fatigue = target.data.max_fatigue()
		target.fatigue = mini(target.fatigue, target.max_fatigue)
	target.queue_redraw()
	tally(target, "injured")
	if target.is_company():
		var list: Array = _hurt_in_battle.get(target.data, [])
		if not list.has(id):
			list.append(id)
		_hurt_in_battle[target.data] = list
	_float_text(target, tr("Injured!"), Color(1.0, 0.55, 0.3), 24.0)
	if hud != null:
		hud.log_message(tr("%s is injured: %s.") % [_name_bb(target), target.data.injury_text(target.data.injury(id))])
	morale_check(target, GameData.MORALE_BONUS_INJURED)
	return true


## Step 20a-1: the armor points a hit would wear (x = the weakest roll, y = the strongest), on the target as it is now.
## Step 20b: on its head's layer ("head") or its body's.
func wear_range(attacker: BattleUnit, target: BattleUnit, action := "", head := false) -> Vector2i:
	var was := attacker.data.hold(action)
	var raw := attacker.data.weapon_damage()
	attacker.data.hand = was
	return Vector2i(_blow_outcome(attacker, target, raw.x, action, head).y, _blow_outcome(attacker, target, raw.y, action, head).y)


## Step 20b: the Health a hit on the head would take (x = the weakest roll, y = the strongest).
func head_damage_range(attacker: BattleUnit, target: BattleUnit, action := "") -> Vector2i:
	var was := attacker.data.hold(action)
	var raw := attacker.data.weapon_damage()
	attacker.data.hand = was
	return Vector2i(_blow_outcome(attacker, target, raw.x, action, true).x, _blow_outcome(attacker, target, raw.y, action, true).x)


## Step 20a-1: the odds' line on the armor: "Armor: -4-7  (target armor: 20 of 36)", or "" if it has none left or the blow ignores it.
## Step 20b: the body's layer, and a second line for a hit on the head: "Head (20%): 9-13 damage, helmet -2-3 (8 of 8)".
func armor_line(attacker: BattleUnit, target: BattleUnit, action := "") -> String:
	var lines: Array = []
	var ignores: bool = GameData.ACTIONS.get(action, {}).get("ignores_armor", false)
	if target.body_now() > 0 and not ignores:
		var wear := wear_range(attacker, target, action)
		lines.append(tr("Armor: -%d-%d  (target armor: %d of %d)") % [wear.x, wear.y, target.body_now(), target.data.body_armor()]
			+ ", " + GameData.condition_name(target.layer_condition(false)).to_lower())  # step 33b-1
	var head := head_chance(attacker, target, action)
	if head > 0 and not GameData.ACTIONS.get(action, {}).get("no_damage", false):
		var hurt := head_damage_range(attacker, target, action)
		if target.head_now() > 0 and not ignores:
			var hw := wear_range(attacker, target, action, true)
			lines.append(tr("Head (%d%%): %d-%d damage, helmet -%d-%d (%d of %d)") % [head, hurt.x, hurt.y, hw.x, hw.y, target.head_now(), target.data.head_armor()])
		else:
			lines.append(tr("Head (%d%%): %d-%d damage, no helmet") % [head, hurt.x, hurt.y])
	return "\n".join(lines)


## Average damage of a blow that hits (with armor already subtracted).
func expected_damage(attacker: BattleUnit, target: BattleUnit) -> float:
	var r := damage_range(attacker, target)
	return (r.x + r.y) / 2.0


# --- zone of control

## Exerts a zone of control: alive, with a melee weapon and not fleeing.
func exerts_zoc(u: BattleUnit) -> bool:
	return u.is_alive() and not u.winged and not grid.smoke.has(u.cell) and not u.is_fleeing() and not u.playing_dead and not u.asleep and not u.groggy and not u.data.weapon()["ranged"] and not u.data.is_object() and not u.out_of_it() and not u.heaped and not u.frozen


## Enemies that get a free attack if "unit" leaves "cell".
func zoc_threats(unit: BattleUnit, cell: Vector2i) -> Array:
	var list: Array = []
	if slips_away(unit):
		return list  # step 18b: Knife and smoke; step 18g: Run for it
	for e in enemies_of(unit):
		if exerts_zoc(e) and BattleGrid.manhattan(e.cell, cell) == 1:
			list.append(e)
	return list


## Tiles that provoke a free attack against "unit" when left.
func zoc_cells(unit: BattleUnit) -> Dictionary:
	var cells := {}
	if slips_away(unit):
		return cells
	for e in enemies_of(unit):
		if exerts_zoc(e):
			for dir in BattleGrid.DIRS:
				cells[e.cell + dir] = true
	return cells


## Predicts the free attacks along a path: chance of reaching the end without being stopped ("p_pass"),
## expected damage ("damage"), tiles reached by leaving a zone of control ("risky")
## and who attacks, with the chance ("threats": [[unit, %], ...]).
func path_risk(unit: BattleUnit, path: Array) -> Dictionary:
	var from := unit.cell
	var p_pass := 1.0
	var damage := 0.0
	var risky: Array = []
	var threats: Array = []
	var halted_by: BattleUnit = null  # step 18g: Halt!
	var quiet := unit.data.knows("no_twig_snaps") and not unit.twig_used
	for step in path:
		if halted_by != null:
			p_pass = 0.0  # they were stopped a tile ago
		var here := zoc_threats(unit, from).filter(func(e): return side_sees(unit.team, e))  # step 34a: who is known
		if quiet and not here.is_empty():
			quiet = false
			here = []
		if not here.is_empty():
			risky.append(step)
		for e in here:
			var chance := hit_chance(e, unit, e.cell, from, true)
			threats.append([e, chance])
			damage += p_pass * chance / 100.0 * expected_damage(e, unit)
			p_pass *= 0.0 if holds_fast(e) else 1.0 if unit.advancing else 1.0 - chance / 100.0  # step 18f: Nobody gets past (step 38g: an Iron advance)
		# A Spearwall (17b) strikes whoever steps into its reach, once each.
		for e in spearwall_threats(unit, from, step).filter(func(o): return side_sees(unit.team, o)):
			if threats.any(func(t): return t[0] == e):
				continue
			if not risky.has(step):
				risky.append(step)
			var chance := hit_chance(e, unit, e.cell, step, true, "thrust" if e.data.hand_of("thrust") == "left_hand" else "")
			threats.append([e, chance])
			damage += p_pass * chance / 100.0 * expected_damage(e, unit)
			p_pass *= 1.0 - chance / 100.0
		for e in whirl_threats(unit, from, step).filter(func(o): return side_sees(unit.team, o)):  # step 33b-2
			if threats.any(func(t): return t[0] == e):
				continue
			if not risky.has(step):
				risky.append(step)
			var chance := hit_chance(e, unit, e.cell, step, true, "" if e.at_bay or e.barring else "whirl_blow")  # (step 38e)
			threats.append([e, chance])
			damage += p_pass * chance / 100.0 * expected_damage(e, unit)
			p_pass *= 1.0 - chance / 100.0
		if halted_by == null:
			halted_by = halter_at(unit, from, step)
			if halted_by != null and not risky.has(step):
				risky.append(step)
		from = step
	return {"p_pass": p_pass, "damage": damage, "risky": risky, "threats": threats, "halted_by": halted_by}


## The enemies holding a Spearwall (step 17b) that "unit" walks into the reach of, stepping from "from" to "to":
## in reach at "to", not at "from", and not yet struck by that wall. Step 18b: a spear master (Hedge of points) holds one
## without the stance, for the first who steps in between their turns.
func spearwall_threats(unit: BattleUnit, from: Vector2i, to: Vector2i) -> Array:
	return enemies_of(unit).filter(func(e): return (e.spearwall or (e.spearwall_struck.is_empty() and e.data.knows("hedge_of_points"))) \
		and exerts_zoc(e) and not e.spearwall_struck.has(unit) \
		and _spear_reaches(e, to) and not _spear_reaches(e, from))


## Step 33b-2: the enemies whose flail is whirling (Whirl, or Never still after an attack) that "unit" steps next to, stepping
## from "from" to "to": next to it at "to", not at "from", not yet struck by it since its turn.
func whirl_threats(unit: BattleUnit, from: Vector2i, to: Vector2i) -> Array:
	return enemies_of(unit).filter(func(e): return (((e.whirling or e.whirl_free) and e.data.weapon_family() == "flail" \
		and not e.whirl_struck.has(unit)) or ((e.at_bay or e.barring) and not e.bay_struck.has(unit))) and exerts_zoc(e) \
		and BattleGrid.manhattan(e.cell, to) == 1 and BattleGrid.manhattan(e.cell, from) != 1)


## Step 33b-2: the enemies with Hedge and hook who have not pulled anyone down since their turn and whose polearm "unit"
## steps into the reach of (in reach at "to", not at "from").
func hook_threats(unit: BattleUnit, from: Vector2i, to: Vector2i) -> Array:
	return enemies_of(unit).filter(func(e): return e.data.knows("hedge_and_hook") and e.data.weapon_family() == "polearm" \
		and not e.hook_used and exerts_zoc(e) and reaches(e, to, e.cell) and not reaches(e, from, e.cell))


## Step 33b-2: the smallest Health into flesh that opens a cleaver's grievous wound with this action (0: it does not).
func grievous_min(attacker: BattleUnit, action := "") -> int:
	if attacker.data.weapon_family() != "cleaver":
		return 0
	if GameData.ACTIONS.get(action, {}).get("wound", false):
		return 1
	return GameData.GRIEVOUS_MIN_SKILLED if attacker.data.knows("let_it_run") else GameData.GRIEVOUS_MIN


## Step 33b-2: a cleaver's blow that put enough Health into flesh opens a grievous wound: it bleeds (the Tearing jaws rule),
## a turn longer with Let it run. The undead and objects do not bleed.
func _grievous_wound(attacker: BattleUnit, target: BattleUnit, dmg: int, action := "") -> void:
	if not open_grievous(attacker, target, dmg, action):
		return
	tally(attacker, "grievous_wound")
	_float_text(target, tr("Grievous wound!"), Color(0.9, 0.3, 0.3), 26.0)
	hud.log_message(tr("A grievous wound: %s bleeds %d Health a turn.") % [_name_bb(target), target.bleed])


## Step 33b-2: the wound's bleeding itself (no words): true if the blow opened one.
func open_grievous(attacker: BattleUnit, target: BattleUnit, dmg: int, action := "") -> bool:
	var least := grievous_min(attacker, action)
	if least <= 0 or dmg < least or not target.is_alive() or not target.bleeds_on():
		return false
	target.bleed = mini(GameData.BLEED_MOST, target.bleed + GameData.BLEED_DAMAGE)
	target.bleed_turns = GameData.BLEED_TURNS + (1 if attacker.data.knows("let_it_run") else 0)
	target.queue_redraw()
	return true


## Step 33b-2: where a polearm's hook drags "target", one tile toward "u" along the longer way between them (NO_CELL if it is
## already next to them, or the tile is taken).
func pull_cell(u: BattleUnit, target: BattleUnit) -> Vector2i:
	var diff := u.cell - target.cell
	if BattleGrid.manhattan(u.cell, target.cell) <= 1:
		return NO_CELL
	var step := Vector2i(signi(diff.x), 0) if absi(diff.x) >= absi(diff.y) else Vector2i(0, signi(diff.y))
	var dest := target.cell + step
	if dest == u.cell or not grid.is_walkable(dest) or unit_at(dest) != null:
		return NO_CELL
	return dest


## Step 33b-2: Pull down: the hook drags the target a tile toward them, if it can go, and throws it off balance.
func _pull(u: BattleUnit, target: BattleUnit) -> void:
	if not target.is_alive() or not units.has(target):
		return
	if immovable(target, true):  # step 35a: Rooted below full strength, a chance
		_stands_firm(target)
		_firm = true
		return
	var dest := pull_cell(u, target)
	if dest != NO_CELL and not target.data.is_object():
		target.rooted = false
		if target.wall_kept:
			target.set_shield_wall(false)
		await target.move_along([dest], grid)
		target.settle(perch_height(dest))
		_spring_snare(target)
	if _lose_ap(target, ap_lost(u, "pull_down")):
		_float_text(target, tr("Pulled down!"), Color(0.95, 0.85, 0.5), 26.0)
		hud.log_message(tr("%s is hooked and pulled off balance.") % _name_bb(target))


## Step 18d: whether the hand that holds the spear reaches the tile.
func _spear_reaches(u: BattleUnit, cell: Vector2i) -> bool:
	var was := u.data.hold("thrust")
	var yes := reaches(u, cell, u.cell)
	u.data.hand = was
	return yes


# --- previews (what the player sees before acting)

## The best way for "attacker" to strike "target" this turn: a tile it can attack from, reached with
## AP left for the blow. Fewest free attacks on the way first, then fewest steps, then the best chance.
## {} if it cannot this turn; otherwise {"path" (empty: it strikes from where it stands), "cell",
## "ap_left" (after the blow), "chance", "risk" (see path_risk)}.
func strike_plan(attacker: BattleUnit, target: BattleUnit) -> Dictionary:
	if target == null or not target.is_alive() or attacker.team == target.team or attacker.is_fleeing() or not may_strike(attacker, target):
		return {}
	var ap_cost := attacker.data.attack_ap()
	if attacker.ap < ap_cost or not can_afford(attacker, blow_fatigue(attacker)) or ammo_reason(attacker) != "":  # step 23h-2
		return {}
	if reaches(attacker, target.cell, attacker.cell):
		return {"path": [], "cell": attacker.cell, "ap_left": attacker.ap - ap_cost,
			"chance": hit_chance(attacker, target, attacker.cell), "risk": path_risk(attacker, [])}
	var flood := move_flood(attacker, move_steps(attacker, attacker.ap - ap_cost, blow_fatigue(attacker)))
	var best := Vector2i(-1, -1)
	var best_key := []
	for c in flood:
		var cell: Vector2i = c
		if cell == attacker.cell or not reaches(attacker, target.cell, cell):
			continue
		walk_steps = int(flood[c]["dist"])  # step 36b
		var key := [int(flood[c].get("risk", 0)), int(flood[c]["dist"]), -hit_chance(attacker, target, cell)]
		walk_steps = -1
		if best_key.is_empty() or key < best_key:
			best_key = key
			best = cell
	if best_key.is_empty():
		return {}
	var path := BattleGrid.path_to(flood, best)
	return {"path": path, "cell": best, "ap_left": attacker.ap - move_cost(attacker, path_steps(attacker, path)) - ap_cost,
		"chance": -int(best_key[2]), "risk": path_risk(attacker, path)}


## Tiles the enemies of "team" could strike on their next turn: each walks (or flies) as far as its
## full AP allows while keeping enough for a blow, then reaches out with its weapon from there.
## Fleeing enemies and cargo wagons strike nobody. Their foes in the way block the walk, as they would (their
## own side's people are passed through).
func enemy_reach_cells(team: int) -> Dictionary:
	var cells := {}
	for u in units:
		var e: BattleUnit = u
		if e.team == team or not e.is_alive() or e.is_fleeing() or e.data.is_object() or not side_sees(team, e):  # step 34a: the known only
			continue
		var budget := maxi(0, e.data.max_ap - e.data.attack_ap())
		var steps := 0 if e.rooted else turn_free_steps(e) + floori(budget / float(step_ap(e)))
		var standing := grid.flood(e.cell, steps, blocking_cells(e), {}, e.data.can_fly(), ally_cells(e))
		for y in grid.height:
			for x in grid.width:
				var t := Vector2i(x, y)
				if cells.has(t):
					continue
				for c in standing:
					if reaches(e, t, c):
						cells[t] = true
						break
	return cells


# --- morale

## How many on a side are still fighting (alive, on the field and not fleeing).
func fighting_count(team: int) -> int:
	var n := 0
	for u in units:
		if u.team == team and u.is_alive() and not u.is_fleeing() and not u.data.is_object() and not u.cocooned:  # (step 38a)
			n += 1
	return n


## The side that is winning on numbers gets braver (and vice versa).
func morale_advantage(team: int) -> int:
	var other := GameData.TEAM_ENEMY if team == GameData.TEAM_PLAYER else GameData.TEAM_PLAYER
	var diff := fighting_count(team) - fighting_count(other)
	return clampi(diff * GameData.MORALE_PER_ADVANTAGE, -GameData.MORALE_ADVANTAGE_CAP, GameData.MORALE_ADVANTAGE_CAP)


## Chance of passing a morale check (5 to 95%).
func morale_chance(u: BattleUnit, bonus: int) -> int:
	var chance := mech.nerve_of(u) + bonus + morale_advantage(u.team) + voice_bonus(u) \
		+ mech.aura(u, "resolve") + (GameData.RALLY_SCENT if mech.rallied(u) else 0) + mech.courage(u)  # step 18f: Steady voice; step 38a: a leader's aura; 38b
	if hears_horn(u):
		chance += GameData.HORN_RESOLVE  # step 18e
	if u.data.has_trait("shoulder_to_shoulder") and allies_next_to(u) == 0:
		chance += GameData.SHOULDER_ALONE_RESOLVE  # step 22a
	for dir in BattleGrid.DIRS:
		var other := unit_at(u.cell + dir)
		if other == null or other.data.is_object():
			continue
		if other.team != u.team:
			chance -= GameData.MORALE_PER_ADJACENT
		elif not other.is_fleeing():
			chance += GameData.MORALE_PER_ADJACENT
	return clampi(chance, 5, 95)


## Morale check: on a failure, drops one step (steady → shaken → fleeing).
## Fearless never goes past shaken.
func morale_check(u: BattleUnit, bonus: int) -> void:
	if not u.is_alive() or u.is_fleeing() or not units.has(u) or state == State.ENDED:
		return
	if u.data.is_object():
		return  # a wagon feels nothing
	if u.data.is_fearless():
		return  # the undead feel no fear
	if u.data.knows("smells_the_grave") and ["undead", "drowned"].has(Combatant.battle_faction):
		return  # step 43b
	if u.out_of_it() or mech.steadfast(u):
		return  # step 38a: in a cocoon, under the ground, or beside a queen
	if u.enraged():
		return  # step 38e
	if u.data.knows("its_own_queen") and u.handler != null and u.handler.is_alive() and units.has(u.handler):
		return  # step 43e
	if u.data.knows("soldier_caste") and units.any(func(o): return o.team == u.team and o.is_alive() and o.data.knows("heart_of_the_hill")):
		return  # step 38b
	if u.vip and u.morale == GameData.Morale.SHAKEN:
		return  # a VIP may be shaken, but has nowhere to run
	if u.morale == GameData.Morale.SHAKEN and (u.data.has_skill("fearless") or kept_from_running(u)):
		return
	var held := rng.randi_range(1, 100) <= morale_chance(u, bonus)
	if not held and not u.faith_used and u.data.knows("faith"):  # step 18g: once a battle, rolled again
		u.faith_used = true
		held = rng.randi_range(1, 100) <= morale_chance(u, bonus)
	if held:
		note_practice(u, "resolve")  # step 22c
		return
	u.set_morale(u.morale + 1)
	if u.is_fleeing():
		_float_text(u, tr("Fleeing!"), Color(0.96, 0.95, 0.88), 26.0)
		if hud != null:
			hud.log_message("%s [color=#f0e0a0]%s[/color]" % [_name_bb(u), tr("loses heart and flees!")])
	else:
		_float_text(u, Loc.tg("Shaken!", u.data.is_female()), Color(0.96, 0.72, 0.22), 26.0)
		if hud != null:
			hud.log_message("%s [color=#f0c060]%s[/color]" % [_name_bb(u), tr("is shaken.")])
		_litany(u)  # step 18g
	if hud != null:
		hud.refresh()


## At the start of the turn, a shaken or fleeing unit (with no adjacent enemy) tries to pull itself together.
func _try_rally(u: BattleUnit) -> void:
	if u.morale == GameData.Morale.STEADY or (not _adjacent_enemies(u, u.cell).is_empty() and not u.data.knows("gets_back_up")):
		return
	var chance := clampi(u.data.current_resolve() / 2 + morale_advantage(u.team) + voice_bonus(u), 5, 95)
	if rng.randi_range(1, 100) > chance:
		return
	note_practice(u, "resolve")  # step 22c
	_recover_step(u)
	var text := tr("Regained courage!") if u.morale == GameData.Morale.STEADY else tr("Stopped fleeing!")
	_float_text(u, text, Color(0.6, 0.9, 0.55), 26.0)
	hud.log_message("%s [color=#a0e090]%s[/color]" % [_name_bb(u), (tr("regained courage!") if u.morale == GameData.Morale.STEADY else tr("stopped fleeing!"))])
	hud.refresh()


func _adjacent_enemies(u: BattleUnit, cell: Vector2i) -> Array:
	return enemies_of(u).filter(func(e): return BattleGrid.manhattan(e.cell, cell) == 1)


## After a death: the fallen unit's nearby allies check morale (if it was the chief,
## the whole warband checks); shaken enemies nearby may regain courage. "killer": who brought it down, whose name may
## frighten those near (They know the name, step 18f).
func _morale_after_death(dead: BattleUnit, killer: BattleUnit = null) -> void:
	if dead.data.is_object():
		return  # a wagon broken open shakes nobody
	var leader: bool = GameData.KITS.get(dead.data.kit_id, {}).get("leader", false)
	if leader:
		hud.log_message("[color=#f0c060]%s[/color]" % tr("The chief has fallen! The warband wavers."))
	var fear := GameData.NAME_FEAR if killer != null and killer.team != dead.team and killer.data.knows("know_the_name") else 0
	for u in units.duplicate():
		if not u.is_alive():
			continue
		var near := BattleGrid.manhattan(u.cell, dead.cell) <= GameData.MORALE_RANGE
		if u.team == dead.team:
			if u.data.knows("seen_worse"):
				continue  # step 18g
			var bond := mech.bond_of(dead, u)
			if bond.has("test"):  # step 38a: their own leader fell
				morale_check(u, int(bond["test"]) + (fear if near else 0))
			elif leader and u.ally == dead.ally:  # a chief's fall shakes their own warband
				morale_check(u, GameData.MORALE_BONUS_LEADER_DIED + (fear if near else 0))
			elif near:
				morale_check(u, GameData.MORALE_BONUS_ALLY_DIED + fear)
		elif near and u.morale == GameData.Morale.SHAKEN:
			if rng.randi_range(1, 100) <= clampi(u.data.current_resolve() + morale_advantage(u.team) + voice_bonus(u), 5, 95):
				u.set_morale(GameData.Morale.STEADY)
				_float_text(u, tr("Regained courage!"), Color(0.6, 0.9, 0.55), 26.0)
	mech.break_bonds(dead)  # step 38a


## Map edge each side flees through.
func flee_edge_x(team: int) -> int:
	return 0 if team == GameData.TEAM_PLAYER else map_size.x - 1


# ------------------------------------------------------------------ actions

## Moves tile by tile. Leaving the side of a melee enemy gives that enemy a
## free attack; if it hits, the move stops there (only the steps taken are paid for).
## Gallop: the first tiles of the turn are free.
## Flight: passes over obstacles and people, and can land on a low one (BattleGrid.PERCHES); if a free attack
## hits up in the air, it only goes on to the next tile where it can land.
## Everyone passes through their own side's people; a free attack that hits on an ally's tile also lets it go on
## to the next tile where it can stop.
func perform_move(unit: BattleUnit, path: Array) -> void:
	if path.is_empty():
		return
	grid.clear_highlights()
	grid.set_hover(Vector2i(-1, -1), [])
	hud.set_tooltip("")
	var flying := unit.data.can_fly()
	path = _landing_path(unit, path)
	if path.is_empty():
		return
	if flying:
		await unit.take_off()
	var unseen := not shown(unit)  # step 34a
	var stopped := false
	var spotted := false  # step 34b: a new enemy came into sight: the move stops at the first tile they can stand on
	refresh_fog()
	if unit.low and unit == current and not side_sees(GameData.TEAM_ENEMY if unit.team == GameData.TEAM_PLAYER else GameData.TEAM_PLAYER, unit):
		unit.rush = 0  # step 36b: out of hiding, unseen until now
	var sighted := sighted_by(unit.team) if fog else []
	for step in path:
		if spotted and not unit.running and can_land(unit, unit.cell):  # (step 38a: nothing seen stops a charge)
			break
		var next_cell: Vector2i = step
		var there := unit_at(next_cell)
		if not can_pay_step(unit, next_cell) or (not flying and there != null and not can_pass_through(unit, there)):
			break
		if not stopped:
			var openings := zoc_threats(unit, unit.cell)
			if not openings.is_empty() and not unit.twig_used and unit.data.knows("no_twig_snaps"):  # step 18g
				unit.twig_used = true
				openings = []
			for e in openings:
				if not unit.is_alive():
					break
				if await free_attack(e, unit) and not unit.advancing:  # (step 38g: an Iron advance walks through it)
					stopped = true
					break
				if holds_fast(e) and unit.is_alive():  # step 18f: a miss stops them too, once between its turns
					tally(e, "nobody_gets_past")
					e.held_fast = true
					stopped = true
					_float_text(e, tr("Nobody gets past!"), Color(0.85, 0.9, 1.0), 26.0)
					hud.log_message(tr("%s bars the way: %s goes no farther.") % [_name_bb(e), _name_bb(unit)])
					break
		if not unit.is_alive() or (stopped and can_land(unit, unit.cell)):
			break
		var from_cell := unit.cell
		_pay_step(unit, next_cell)
		_moved_at[unit] = round_number  # step 34c: the spiders feel it
		await unit.move_along([next_cell], grid, flying)
		refresh_fog()  # step 34a: the step may bring someone into sight, or out of it
		if fog and _spot(unit, sighted):
			spotted = true  # step 34b: Spotted! (the steps not taken keep their AP)
			sighted = sighted_by(unit.team)
		if not stopped:
			for e in spearwall_threats(unit, from_cell, unit.cell):
				if not unit.is_alive() or not units.has(e):
					break
				e.spearwall_struck.append(unit)
				_float_text(e, tr("Levelled spear!") if e.spearwall else tr("Hedge of points!"), Color(0.85, 0.9, 1.0), 26.0)
				if await free_attack(e, unit, e.data.hand_of("thrust")):
					stopped = true
					unit.run_broken = true
					break
		if not stopped:  # step 33b-2: a whirling flail strikes whoever steps next to it
			for e in whirl_threats(unit, from_cell, unit.cell):
				if not unit.is_alive() or not units.has(e):
					break
				if e.barring:  # step 38f: a free blow, and hit or miss they go no farther
					e.bay_struck.append(unit)
					_float_text(e, tr("None shall pass!"), Color(0.85, 0.9, 1.0), 26.0)
					await free_attack(e, unit)
					stopped = true
					break
				if e.at_bay:  # step 38e
					e.bay_struck.append(unit)
					_float_text(e, tr("At bay!"), Color(0.85, 0.9, 1.0), 26.0)
					if await free_attack(e, unit):
						stopped = true
						break
					continue
				e.whirl_struck.append(unit)
				_float_text(e, tr("Whirl!"), Color(0.85, 0.9, 1.0), 26.0)
				if await _blow_with(e, unit, "right_hand", true, "whirl_blow"):
					stopped = true
					break
		if unit.is_alive() and not flying:
			await mech.follow(unit, from_cell)  # step 38f
		if not stopped and unit.is_alive():  # step 33b-2: Hedge and hook
			for e in hook_threats(unit, from_cell, unit.cell):
				if not units.has(e):
					break
				e.hook_used = true
				tally(e, "hedge_and_hook")
				_float_text(e, tr("Hedge and hook!"), Color(0.85, 0.9, 1.0), 26.0)
				await _pull(e, unit)
				stopped = true
				break
		if flying and step != path[-1] and (grid.blocked.has(unit.cell) or there != null):
			unit.dived = true  # step 18g: Diving strike
		if unit.is_alive() and (not flying or step == path[-1]) and _spring_snare(unit):  # step 18g-2
			stopped = true
		var halter := halter_at(unit, from_cell, unit.cell) if not stopped and unit.is_alive() else null
		if halter != null:  # step 18g
			tally(halter, "halt")
			halter.halted = true
			stopped = true
			_float_text(halter, tr("Halt!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s cries halt, and %s stops.") % [_name_bb(halter), _name_bb(unit)])
	if flying and unit.is_alive():
		await unit.land(perch_height(unit.cell))
	mech.check_holds()  # step 38b
	if unit == current and unit.is_alive():
		grid.set_active_cell(unit.cell)
	if unseen and not shown(unit) and unit.is_alive() and _unseen_move_round != round_number:
		_unseen_move_round = round_number  # once a round is enough
		hud.log_message("[color=#9a8a70]%s[/color]" % tr("Something moves beyond sight."))  # step 34a
	hud.refresh()
	if _alt_shown:
		_refresh_overlay()  # whoever moved changes what the enemies can reach


func perform_attack(attacker: BattleUnit, target: BattleUnit) -> void:
	reveal(attacker)  # step 34a
	attacker.ap -= attacker.data.attack_ap()
	_spend_ammo(attacker)  # step 23h-2
	var cost := blow_fatigue(attacker)
	_spend_fatigue(attacker, cost)  # step 19c
	_begin_attack(attacker)  # step 18f
	grid.clear_highlights()
	grid.set_hover(Vector2i(-1, -1), [])
	grid.set_active_cell(attacker.cell)
	hud.set_tooltip("")
	if _ai_turn and attacker == current:
		await _attack_beat(attacker, target)
	var second := second_target(attacker, target)  # step 18c: known before anyone falls or is pushed
	await _resolve_attack(attacker, target)
	if second != null and units.has(second) and second.is_alive() and attacker.is_alive() and reaches(attacker, second.cell, attacker.cell):
		hud.log_message(tr("The swing goes on into %s.") % _name_bb(second))
		await _resolve_attack(attacker, second, false, GameData.SECOND_FOE_HIT)
	await _other_hand(attacker, target, "")  # step 18d
	await _after_attack(attacker, cost)  # step 18f
	if _ai_turn and attacker == current:
		for u in units:
			u.set_highlighted(u == _queue_hover)


## Step 18c: whom a plain blow at "target" goes on into (Two at a swing): the weakest other enemy in reach that touches it,
## on a slant too; null if none.
func second_target(u: BattleUnit, target: BattleUnit) -> BattleUnit:
	if not u.data.knows("two_at_a_swing"):
		return null
	var best: BattleUnit = null
	for e in enemies_of(u):
		var gap: Vector2i = (e.cell - target.cell).abs()
		if e != target and e.is_alive() and maxi(gap.x, gap.y) == 1 and reaches(u, e.cell, u.cell) and (best == null or e.data.hp < best.data.hp):
			best = e
	return best


## Before an enemy's or ally's blow: both light up and the board stops a moment (shorter at a higher speed,
## like every animation), so the eye can find who strikes whom.
func _attack_beat(attacker: BattleUnit, target: BattleUnit) -> void:
	attacker.face_towards(target.position)
	attacker.set_highlighted(true)
	target.set_highlighted(true)
	await get_tree().create_timer(AI_ATTACK_BEAT).timeout


## Free attack (zone of control or retreat): costs the attacker no AP.
## Returns true if it hit.
func free_attack(attacker: BattleUnit, target: BattleUnit, hand := "right_hand") -> bool:
	reveal(attacker)  # step 34a
	_float_text(attacker, tr("Free attack!"), Color(1.0, 0.78, 0.35), 26.0)
	hud.log_message(tr("%s strikes at %s's open guard.") % [_name_bb(attacker), _name_bb(target)])
	return await _blow_with(attacker, target, hand, true)


## Step 18d: a blow of that hand's weapon, whatever the other holds. "share": how much of its damage.
func _blow_with(u: BattleUnit, target: BattleUnit, hand: String, free := false, action := "", share := 1.0) -> bool:
	var was := u.data.forced_hand
	var was_share := u.blow_share
	u.data.forced_hand = hand
	u.blow_share = share
	var hit := await _resolve_attack(u, target, free, 0, action)
	u.data.forced_hand = was
	u.blow_share = was_share
	return hit


## Step 18d: how much of its damage the hand that did not strike does after an attack: 0 without the skills or a second weapon.
func other_hand_share(u: BattleUnit) -> float:
	if u.data.knows("no_lesser_hand"):
		return GameData.OTHER_HAND_SHARE_MORE
	return GameData.OTHER_HAND_SHARE if u.data.knows("other_hand_follows") else 0.0


## Step 18d: the hand that would follow an attack of this action at that target, or "": the other weapon's, if it reaches.
func following_hand(u: BattleUnit, target: BattleUnit, action: String) -> String:
	if other_hand_share(u) <= 0.0 or str(GameData.ACTIONS.get(action, {}).get("kind", "attack")) != "attack":
		return ""
	if u.data.holds_thrown():
		return ""  # step 23h-3: a weapon to throw follows nothing, and nothing follows a throw
	var other := "left_hand" if u.data.hand_of(action) == "right_hand" else "right_hand"
	var was := u.data.hand
	u.data.hand = other
	var yes := reaches(u, target.cell, u.cell)
	u.data.hand = was
	return other if yes else ""


## Step 18d: the chance and the damage of the blow that would follow: [chance, Vector2i], or [] if none does.
func following_odds(u: BattleUnit, target: BattleUnit, action: String) -> Array:
	if mech.both_bite(u) and (action == "" or is_plain(action)):
		return [hit_chance(u, target, u.cell), damage_range(u, target)]  # step 43f
	var hand := following_hand(u, target, action)
	if hand == "":
		return []
	u.data.forced_hand = hand
	u.blow_share = other_hand_share(u)
	var odds := [hit_chance(u, target, u.cell), damage_range(u, target)]
	u.data.forced_hand = ""
	u.blow_share = 1.0
	return odds


## Step 18d: the other hand's free blow after an attack, hit or miss, at the same enemy if it still stands in reach.
func _other_hand(u: BattleUnit, target: BattleUnit, action: String) -> void:
	if not u.is_alive() or not units.has(u) or not units.has(target) or not target.is_alive():
		return
	if mech.both_bite(u) and (action == "" or is_plain(action)) and BattleGrid.manhattan(u.cell, target.cell) == 1:  # step 43f
		hud.log_message(tr("And the other one of %s.") % _name_bb(u))
		await _resolve_attack(u, target)
		return
	var hand := following_hand(u, target, action)
	if hand == "":
		return
	hud.log_message(tr("%s's other hand follows.") % _name_bb(u))
	tally(u, "other_hand")  # step 18h
	await _blow_with(u, target, hand, false, "", other_hand_share(u))


## Rolls the hit, animates, applies damage, XP and morale. Returns true if it hit.
## "bonus": added to the chance, still within 5 to 95%. "action": the action it is (step 17b): its chance and
## damage, and what a hit does besides (on_hit); one with "no_damage" (a Sweep, a Shove) only does that.
func _resolve_attack(attacker: BattleUnit, target: BattleUnit, free := false, bonus := 0, action := "") -> bool:
	reveal(attacker)  # step 34a: whoever strikes is seen
	var was := attacker.data.hold(action)  # step 18d: the hand that strikes, and what it strikes with
	var hand := attacker.data.hand
	var w := attacker.data.weapon()
	var raw := attacker.data.weapon_damage()
	attacker.data.hand = was
	var goat := mech.scapegoat(attacker, target)
	if goat != null:  # step 38h: the boss's lads take the first one for him
		target.hiding = false
		_float_text(target, tr("Not me!"), Color(0.85, 0.9, 1.0), 26.0)
		hud.log_message(tr("%s ducks behind %s, who takes the blow.") % [_name_bb(target), _name_bb(goat)])
		return await _resolve_attack(attacker, goat, free, bonus, action)
	var guard := mech.interposer(attacker, target, w["ranged"])
	if guard != null:  # step 38a: someone steps in, takes the blow, and strikes back at once
		guard.interposing = false
		guard.queue_redraw()
		_float_text(guard, tr("Steps in!"), Color(0.85, 0.9, 1.0), 26.0)
		hud.log_message(tr("%s steps in front of the blow meant for %s.") % [_name_bb(guard), _name_bb(target)])
		var landed := await _resolve_attack(attacker, guard, free, bonus, action)
		if guard.is_alive() and units.has(guard) and not guard.is_fleeing() and attacker.is_alive() and units.has(attacker) \
				and reaches(guard, attacker.cell, guard.cell):
			await free_attack(guard, attacker)
		return landed
	var a: Dictionary = GameData.ACTIONS.get(action, {})
	var surprised := not free and from_hiding(attacker, target)  # step 36b
	var chance := hit_chance(attacker, target, attacker.cell, NO_CELL, free, action)
	attacker.from_hiding = false  # one blow: whatever follows it is seen coming
	if camp != null:
		camp.noise()  # step 36d: the first blow wakes the camp (its odds were a sleeper's)
	if surprised:
		tally(attacker, "from_hiding")
		_float_text(attacker, tr("From hiding!"), Color(0.72, 0.86, 0.78), 26.0)
		hud.log_message(tr("%s strikes from hiding: %s never saw it coming.") % [_name_bb(attacker), _name_bb(target)])
	if bonus != 0 and chance > 0:  # (0: a first shot seen coming)
		chance = clampi(chance + bonus, 5, 95)
	if target.opened and not str(a.get("on_hit", "")) == "opened":
		target.opened = false  # step 18c: the open guard is for one attack
	var health_before := target.data.hp  # step 43f
	var roll := rng.randi_range(1, 100)
	var hit := roll <= chance
	if hit and not target.thin_used and target.data.knows("thin_air") and armor_skill_fires(target, "thin_air"):  # step 20a-3: rolled again
		target.thin_used = true
		tally(target, "thin_air")
		hud.log_message(tr("%s is not where the blow lands: it is rolled again.") % _name_bb(target))
		roll = rng.randi_range(1, 100)
		hit = roll <= chance
	if not a.get("no_damage", false):  # step 20a-2: the weapon wears, more on armor still there
		# Step 35a: an edge wears twice on heavy armor, by how heavy the target's Load is.
		var edge := roundi(GameData.ARMOR_EDGE_WEAR * (1.0 + target.data.band_strength("heavy"))) if hit and target.body_now() > 0 else 0
		_wear_weapon(attacker, hand, GameData.WEAPON_USE_WEAR + edge)
	_take_measure(attacker, target)  # step 18f
	if hit:
		target.low = false  # step 36a: found by a blow
		settle_fog()
	if attacker.oath_foe == target:
		attacker.oath_foe = null  # step 38f: one blow for the fallen
	if w["ranged"] and attacker.data.knows("ranked_volley"):
		if target.volley_round != round_number:
			target.volley = []
			target.volley_round = round_number
		if not target.volley.has(attacker):
			target.volley.append(attacker)
	if w["ranged"]:  # step 18g: Sees it coming, Stage feint: the first one is past
		target.shot_seen = true
		mech.swat(target, attacker)  # step 43c
	else:
		target.feinted = true
	if hit and not free:
		attacker.landed_on = target
	if hit and GameData.kin_of(attacker.data.kit_id) == "orcs" and attacker.data.kit_id != "orc_whelp":
		target.orc_hit_round = round_number  # step 38g: a whelp may prove itself on them now
	note_practice(attacker, "ranged_skill" if w["ranged"] else "melee_skill")  # step 22c: a blow swung, hit or miss
	if not hit:
		note_practice(target, "ranged_defense" if w["ranged"] else "melee_defense")
	_keep_rhythm(target, hit)  # step 35b
	attacker.openings.erase(target)  # step 35b: A step aside's opening is spent on the next attack at the striker
	if not hit and not w["ranged"] and not free:
		_leave_opening(target, attacker)

	if w["ranged"] and not a.get("no_damage", false):  # (a bowman throws a net or dirt with the hand)
		attacker.face_towards(target.position)
		await attacker.play_shot(str(a.get("motion", attacker.move_of(action))))  # step 23d: a figure with its own clip (the spitting spider) rears up first
		await _shoot_arrow(attacker, target)
	else:
		await attacker.lunge(target.position, str(a.get("motion", attacker.move_of(action))))  # step 25e: a special move's own clip
		attacker.recover()

	var who := _name_bb(attacker)
	var whom := _name_bb(target)
	if hit and a.get("no_damage", false):
		hud.log_message(tr("%s's %s lands on %s (%d%%, rolled %d).") % [who, GameData.action_name(action).to_lower(), whom, chance, roll])
		if a.get("throws_back", false):
			target.play_thrown_back()  # step 27
		await _on_hit_effect(attacker, target, str(a.get("on_hit", "")))
		await _style_on_hit(attacker, target, action, free)
		_role_on_hit(attacker, target, w["ranged"], free)
		await _origin_on_hit(attacker, target, w["ranged"], free, false)  # step 18g
	elif hit:
		var head := _roll_head(attacker, target, action)  # step 20b: where it lands
		attacker.from_hiding = surprised  # step 36b: its damage too
		var outcome := _armor_skills_on_hit(attacker, target, _blow_outcome(attacker, target, rng.randi_range(raw.x, raw.y), action, head), roll, chance, head)
		attacker.from_hiding = false
		var dmg := outcome.x
		if head:
			_float_text(target, tr("Head!"), Color(1.0, 0.8, 0.45), 24.0)
		_wear_armor(attacker, target, outcome.y, hand, head)  # step 20a-1
		var anvil := roundi(GameData.ANVIL_FATIGUE * target.data.skill_strength("like_an_anvil"))  # step 35a: by its strength
		if outcome.y > 0 and not w["ranged"] and anvil > 0 and not attacker.data.never_tires():
			_spend_fatigue(attacker, anvil)  # step 20a-3
			tally(target, "like_an_anvil")
		if attacker.data.knows("killing_stroke") and dmg < target.data.hp and target.data.hp - dmg <= GameData.KILLING_STROKE:
			dmg = target.data.hp  # step 18g
		dmg = _propped(target, dmg)
		var unfelt := target.unfelt_now  # step 38f
		target.unfelt_now = false
		var dealt := mini(dmg, target.data.hp)
		var heavy := is_heavy_blow(target, dmg)
		if dmg > 0:
			mech.blood_drunk(attacker)  # step 38g
		target.data.hp = maxi(0, target.data.hp - dmg)
		if dmg > 0:
			target.ruff_count = target.ruff_count + 1 if target.ruff_round == round_number else 1
			target.ruff_round = round_number  # step 43b
		if dmg > 0 and target.data.knows("dead_weight"):
			mech.let_go(target)  # step 43a: a wound, and nothing else, opens a mastiff's jaws
		_role_on_wound(target)  # step 18f
		_origin_on_wound(attacker, target)  # step 18g
		_grievous_wound(attacker, target, dmg, action)  # step 33b-2
		if dmg > 0 and target.bleeds():
			grid.add_blood(target.cell, heavy)
		var foe := attacker.team != target.team  # step 18b: an arrow of their own rain earns them nothing
		if foe:
			_add_deed(attacker.data, "dealt", dealt)
		_add_deed(target.data, "taken", dealt)
		note_practice(target, "max_hp", dealt)
		if target.data.hp <= 0 and foe:
			_add_deed(attacker.data, "kills", 1)
		if attacker.is_company() and foe:  # allies earn no XP
			_add_xp(attacker.data, dealt * GameData.XP_PER_DAMAGE)
			if target.data.hp <= 0:
				_add_xp(attacker.data, GameData.XP_PER_KILL)
		if unfelt:
			pass  # step 38f: told already
		elif dmg <= 0 and outcome.y > 0:  # step 33b-1: the armor took it all
			_float_text(target, tr("Armor!"), Color(0.78, 0.8, 0.84))
			if head:
				hud.log_message(tr("%s hits %s on the head (%d%%, rolled %d): the helmet takes all of it.") % [who, whom, chance, roll])
			else:
				hud.log_message(tr("%s hits %s (%d%%, rolled %d): the armor takes all of it.") % [who, whom, chance, roll])
		else:
			_float_text(target, "-%d" % dmg, Color(1.0, 0.42, 0.35))
			if head:  # step 20b
				hud.log_message(tr("%s hits %s on the head (%d%%, rolled %d): [color=#ff8a70]%d damage[/color].") % [who, whom, chance, roll, dmg])
			else:
				hud.log_message(tr("%s hits %s (%d%%, rolled %d): [color=#ff8a70]%d damage[/color].") % [who, whom, chance, roll, dmg])
		if heavy:
			_shake_board()
			if target.data.hp <= 0:
				target.flash()  # otherwise play_hurt(true) flashes it
		if target.data.hp <= 0:
			_float_text(target, _killed_word(target), Color(1.0, 0.3, 0.25), 26.0)
			hud.log_message("%s [color=#ff8a70]%s[/color]" % [whom, tr("is down!")])
			await _kill_unit(target, attacker, attack_kind(attacker, action))
			if action == "make_an_example":
				mech.make_an_example(attacker)  # step 38g
			_mastery_on_hit(attacker, target, hand)
			_role_on_hit(attacker, target, w["ranged"], free)
			await _carry_through(attacker, hand)
		else:
			if attacker.sweeping:  # step 25e: the swing goes on round while the struck recoil
				target.play_hurt(heavy, bool(a.get("throws_back", false)))
			else:
				await target.play_hurt(heavy, bool(a.get("throws_back", false)))
			await mech.royal_flight(target)  # step 38h
			_mastery_on_hit(attacker, target, hand)
			var effect := str(a.get("on_hit", ""))
			var injured := _injure(attacker, target, dmg, head, action)  # step 20c: it tests Resolve itself
			# Break their nerve rolls once, the action's own roll, not the wound's besides.
			# Step 36b: a blow from hiding tests it whatever the wound, once.
			if not injured and (surprised or (target.data.hp * 2 < target.data.max_hp and not target.data.has_trait("stubborn"))) and effect != "nerve":
				morale_check(target, GameData.MORALE_BONUS_WOUNDED)
			await _on_hit_effect(attacker, target, effect)
			await _style_on_hit(attacker, target, action, free)
			_role_on_hit(attacker, target, w["ranged"], free)
			await _origin_on_hit(attacker, target, w["ranged"], free)  # step 18g
	else:
		_float_text(target, tr("Miss!"), Color(0.85, 0.85, 0.85))
		_wear_shield(target)  # step 20a-2
		hud.log_message(tr("%s misses %s (%d%%, rolled %d).") % [who, whom, chance, roll])
		if attacker.sweeping:
			target.play_miss()
		else:
			await target.play_miss()
		if not w["ranged"]:
			_read(target)  # step 18c
			_run_ragged(target, attacker)  # step 18f
			if not free:
				await _answer(target, attacker)  # step 18b
				await _push_back(target, attacker)
			await _step_aside(target, attacker)  # step 20a-3
	attacker.bristled = false  # step 38e: that was its next blow
	if target.data.knows("nobody_strikes_her_first") and not target.dared.has(attacker):  # step 41j
		target.dared.append(attacker)
	if hit and target.data.hp < health_before and target.is_alive():  # step 46b
		if target.gathered and bridge != null:
			bridge.choke(target)
		if not w["ranged"] and target.data.knows("full_jaws"):
			for o in units.filter(func(v): return v.held_by == target):
				o.held_by = null
				o.rooted = o.netted
				o.queue_redraw()
				_float_text(o, tr("Let go!"), Color(0.6, 0.9, 0.55), 26.0)
	if hit and w["ranged"] and target.data.knows("arrows_bring_it_down") and target.data.hp < health_before and target.is_alive() and not target.brought_down:
		target.brought_down = true
		_float_text(target, tr("Brought down!"), Color(0.75, 0.88, 1.0), 26.0)
	if not free and not w["ranged"]:
		await mech.watch_bites(target, attacker)  # step 43b
		if hit and target.data.hp < health_before:
			await mech.turn_in_skin(target, attacker)  # step 43f
			await mech.flutter(target, attacker)  # step 41i
	hud.refresh()
	return hit


## Step 18c: what the fighting styles do after a hit on a target still standing: a two-handed weapon's lost AP (Crushing force)
## and push (Room to swing), the shield's lead (Board first) and weight (Shoulder behind it) after a shove, and the rim that
## follows a plain blow (Rim to the teeth).
func _style_on_hit(attacker: BattleUnit, target: BattleUnit, action: String, free: bool) -> void:
	if not target.is_alive() or not units.has(target) or not attacker.is_alive():
		return
	if attacker.data.knows("crushing_force"):
		_lose_ap(target, GameData.CRUSHING_AP, false)
	if GameData.HEAVY_ACTIONS.has(action) and attacker.data.knows("room_to_swing"):
		await _push(attacker, target)
	if GameData.SHIELD_BLOWS.has(action):
		if attacker.data.knows("board_first"):
			attacker.board_first = true
		if attacker.data.knows("shoulder_behind_it"):
			_lose_ap(target, GameData.DAZE_AP)
	if not free and not attacker.rimmed and (action == "" or is_plain(action)) and attacker.data.knows("rim_to_the_teeth") \
			and BattleGrid.manhattan(attacker.cell, target.cell) == 1:
		attacker.rimmed = true
		var dmg := rng.randi_range(GameData.SHIELD_BASH_DAMAGE.x, GameData.SHIELD_BASH_DAMAGE.y)
		hud.log_message(tr("%s's shield follows into %s: [color=#ff8a70]%d damage[/color].") % [_name_bb(attacker), _name_bb(target), dmg])
		await _shield_wound(attacker, target, dmg)


## Step 18c: Reads the arm: a blow has missed them.
func _read(u: BattleUnit) -> void:
	if u.is_alive() and u.data.knows("reads_the_arm"):
		u.read_hit = mini(GameData.READ_MAX, u.read_hit + GameData.READ_HIT)


## Step 18c: The wall pushes back: an enemy next to the wall whose blow has missed goes one tile back, if it is free.
func _push_back(u: BattleUnit, foe: BattleUnit) -> void:
	if not u.shield_wall or not u.is_alive() or not units.has(u) or not units.has(foe) or not foe.is_alive() \
			or not u.data.knows("wall_pushes_back") or BattleGrid.manhattan(u.cell, foe.cell) != 1 or push_cell(u, foe) == NO_CELL:
		return
	_float_text(u, tr("Back!"), Color(0.7, 0.85, 1.0), 26.0)
	await _push(u, foe)
	if foe == current:
		grid.set_active_cell(foe.cell)


## Step 18c: pushes "target" one tile straight away from "u", if it can go there. Torn off a stake (18b). A cargo stays put.
func _push(u: BattleUnit, target: BattleUnit) -> bool:
	var dest := push_cell(u, target)
	_firm = false
	if immovable(target, true):  # steps 18e, 18g; 35a: Rooted below full strength, a chance
		_stands_firm(target)
		_firm = true
		return false
	if dest == NO_CELL and bridge != null and grid.obstacles.get(target.cell + (target.cell - u.cell).sign(), "") == "flames":
		await bridge.scorch(target, u)  # step 46a
		return false
	if dest == NO_CELL or target.data.is_object():
		return false
	target.rooted = false
	if target.wall_kept:
		target.set_shield_wall(false)
	hud.log_message(Loc.tg("%s is pushed back.", target.data.is_female()) % _name_bb(target))
	await target.move_along([dest], grid)
	target.settle(perch_height(dest))
	_spring_snare(target)  # step 18g-2
	mech.check_holds()  # step 38b
	return true


## A blow costs the target AP on its next turn, unless its heels are in the mud (step 18e). Returns whether it does.
func _lose_ap(target: BattleUnit, ap: int, told := true) -> bool:
	if target.heels or target.data.knows("lard"):  # (step 43b: a war hog)
		if told:
			_stands_firm(target)
		return false
	if target.data.knows("iron_chin") or target.data.heel_gift("tame_ant_soldier") > 0:
		ap = mini(ap, GameData.CHIN_AP)  # step 18g
	target.ap_penalty += ap
	mech.check_holds()  # step 38b: off balance or dazed, its jaws let go
	if told and hud != null:
		hud.log_message(tr("%s will lose %d AP on their next turn.") % [_name_bb(target), ap])
	return true


## Step 43c: whether "foe" stands next to another of "u"'s side.
func mates_near_foe(u: BattleUnit, foe: BattleUnit) -> bool:
	return units.any(func(o): return o != u and o.team == u.team and o.is_alive() and not o.is_fleeing() and BattleGrid.manhattan(o.cell, foe.cell) == 1)


func _stands_firm(u: BattleUnit) -> void:
	_float_text(u, tr("Stands firm!"), Color(0.85, 0.9, 1.0), 26.0)
	if hud == null:
		return
	hud.log_message((tr("%s has their heels in the mud and does not budge.") if u.heels else tr("%s keeps their feet and does not budge.")) % _name_bb(u))


## Step 18c: whether By the collar can trade their places: each can stand on the other's tile, and nobody is staked down.
func can_swing_round(u: BattleUnit, target: BattleUnit) -> bool:
	return not u.rooted and not target.rooted and not immovable(target) and not target.data.is_object() and BattleGrid.manhattan(u.cell, target.cell) == 1 \
		and grid.can_stand(target.cell, u.data.can_fly()) and grid.can_stand(u.cell, target.data.can_fly())


## Step 18b: what the weapon masteries get from a hit: Sword song's Defense, Knife and smoke's open way out, a dent in the
## armor of a target still standing (Dent the plate).
func _mastery_on_hit(attacker: BattleUnit, target: BattleUnit, hand: String) -> void:
	var was := attacker.data.hand
	attacker.data.hand = hand  # step 18d: the masteries of the weapon that struck
	if attacker.data.knows("sword_song"):
		attacker.song = mini(GameData.SONG_MAX, attacker.song + GameData.SONG_DEFENSE)
	if attacker.data.knows("knife_and_smoke"):
		attacker.slipping = true
	attacker.data.hand = was


## Step 20a-3: what the armor branches do to a hit's [Health, wear]: Only a scratch (a hit that barely landed does half),
## The mail takes it (once between their turns, nothing through while the armor holds), Spread the blow (once a battle, the
## armor keeps 1 point).
## Step 20b: on the layer the hit met ("head" or the body); Spread the blow puts the wear past it on the other layer.
func _armor_skills_on_hit(attacker: BattleUnit, target: BattleUnit, outcome: Vector2i, roll: int, chance: int, head := false) -> Vector2i:
	var d := target.data
	if d.knows("only_a_scratch") and roll > chance - GameData.SCRATCH_MARGIN and armor_skill_fires(target, "only_a_scratch"):
		outcome = Vector2i(maxi(1, int(ceil(outcome.x * GameData.SCRATCH_SHARE))), int(outcome.y * GameData.SCRATCH_SHARE))
		tally(target, "only_a_scratch")
		hud.log_message(tr("%s takes only a scratch.") % _name_bb(target))
	var layer := target.layer_now(head)
	# Step 35a: below full strength (the Load off medium) these two are a chance; the once is spent either way.
	if d.knows("mail_takes_it") and not target.mail_took and layer > 0 and _spend_once(target, "mail_took", "mail_takes_it"):
		tally(target, "mail_takes_it")
		hud.log_message(tr("%s's armor takes the whole blow.") % _name_bb(target))
		outcome = Vector2i(0, mini(layer, outcome.y + outcome.x))
	if d.knows("spread_the_blow") and target.spread_used < GameData.SPREAD_TIMES and layer > 1 and outcome.y >= layer \
			and _spend_spread(target):
		tally(target, "spread_the_blow")
		var past := outcome.y - (layer - 1)
		outcome.y = layer - 1
		var other := mini(past, target.layer_now(not head))  # step 20b: the other layer takes the rest of the wear
		if other > 0:
			if head:
				target.armor_lost += other
			else:
				target.head_lost += other
	return outcome


## Step 20a-3, A step aside: once between their turns, after a melee blow misses them, one tile straight back from the striker,
## if it is free, with no free attack.
func _step_aside(u: BattleUnit, foe: BattleUnit) -> void:
	if u.stepped or not u.is_alive() or not units.has(u) or not foe.is_alive() or u.rooted or immovable(u) or u.data.is_object() \
			or not u.data.knows("step_aside") or BattleGrid.manhattan(u.cell, foe.cell) != 1:
		return
	if not armor_skill_fires(u, "step_aside"):
		u.stepped = true  # step 35a: below full strength, a chance; the once between turns is spent either way
		return
	var dest := push_cell(foe, u)
	if dest == NO_CELL:
		return
	u.stepped = true
	tally(u, "step_aside")
	_float_text(u, tr("A step aside!"), Color(0.85, 0.9, 1.0), 24.0)
	hud.log_message(tr("%s steps aside.") % _name_bb(u))
	await u.move_along([dest], grid)
	u.settle(perch_height(dest))
	_spring_snare(u)


## Step 20a-2: an attack wears the weapon of the hand that struck; worn out, it does less until mended (told once).
func _wear_weapon(u: BattleUnit, hand: String, points: int) -> void:
	var slot := hand if hand != "" else "right_hand"
	if u.data.wear_gear(slot, points):
		tally(u, "weapon_worn_out")
		_float_text(u, tr("Worn out!"), Color(0.8, 0.75, 0.65), 24.0)
		hud.log_message(tr("%s's %s is worn out: %d%% less damage until it is mended.") % [_name_bb(u), GameData.item_name(u.data.gear(slot)).to_lower(), roundi(100 * (1.0 - GameData.WORN_WEAPON_DAMAGE))])


## Step 20a-2: a blow that missed a shield's bearer wears the shield (more behind a Shield Wall); worn out, the shield breaks
## and is gone, with the wall.
func _wear_shield(u: BattleUnit) -> void:
	if not u.data.has_shield() or not u.is_alive():
		return
	var shield := u.data.gear("left_hand")
	if not u.data.wear_gear("left_hand", GameData.WALL_MISS_WEAR if u.shield_wall else GameData.SHIELD_MISS_WEAR):
		return
	tally(u, "shield_broken")
	u.data.set_gear("left_hand", "")
	if u.shield_wall:
		u.set_shield_wall(false)
	u.refresh_look()
	_float_text(u, tr("Shield broken!"), Color(0.85, 0.7, 0.5), 26.0)
	hud.log_message(tr("%s's %s breaks apart!") % [_name_bb(u), GameData.item_name(shield).to_lower()])


## Step 20a-1: a hit wears the target's armor by "wear" points (and Dent the plate's DENT_WEAR more, for a blunt weapon
## that struck armor still there); told in the log, and when it gives out.
## Step 20b: on the head's layer ("head", the helmet) or the body's.
func _wear_armor(attacker: BattleUnit, target: BattleUnit, wear: int, hand: String, head := false) -> void:
	if target.layer_now(head) <= 0:
		return
	var was := attacker.data.hand
	attacker.data.hand = hand
	if attacker.data.knows("dent_the_plate"):
		wear += GameData.DENT_WEAR
	attacker.data.hand = was
	wear = mini(wear, target.layer_now(head))
	if wear <= 0:
		return
	if head:
		target.head_lost += wear
	else:
		target.armor_lost += wear
	target.queue_redraw()
	if shown(target):
		_armor_struck = true  # step 39b
	if target.layer_now(head) <= 0:
		tally(attacker, "armor_broken")  # (the balance runs' count)
		_float_text(target, tr("Helmet broken!") if head else tr("Armor broken!"), Color(0.75, 0.78, 0.82), 24.0)
		hud.log_message((tr("%s's helmet gives out.") if head else tr("%s's armor gives out.")) % _name_bb(target))
	elif head:
		hud.log_message(tr("%s's helmet takes %d (%d left).") % [_name_bb(target), wear, target.head_now()])
	else:
		hud.log_message(tr("%s's armor takes %d (%d left).") % [_name_bb(target), wear, target.body_now()])


## Step 18b: Carry through (axes): once a turn, after bringing someone down, a free attack on the weakest enemy next to them.
func _carry_through(u: BattleUnit, hand: String) -> void:
	var was := u.data.hand
	u.data.hand = hand
	var can := u.data.knows("carry_through")
	u.data.hand = was
	if u.carried or not u.is_alive() or not units.has(u) or u.is_fleeing() or not can:
		return
	var near := _adjacent_enemies(u, u.cell)
	if near.is_empty():
		return
	near.sort_custom(func(a, b): return a.data.hp < b.data.hp)
	u.carried = true
	_float_text(u, tr("Carry through!"), Color(1.0, 0.82, 0.45), 26.0)
	hud.log_message(tr("%s's axe swings on into %s.") % [_name_bb(u), _name_bb(near[0])])
	await _blow_with(u, near[0], hand, true)


## Step 18b: a blow has missed "u", who holds Answering steel: a free attack back, if the sword reaches. The stance is then
## spent, unless they know the Sword song. (A free attack is never answered, so two of them cannot go on for ever.)
func _answer(u: BattleUnit, foe: BattleUnit) -> void:
	if not u.answering or not u.is_alive() or u.is_fleeing() or not units.has(u) or not units.has(foe) or not foe.is_alive() \
			or not reaches(u, foe.cell, u.cell):
		return
	if not u.data.knows("sword_song"):
		u.answering = false
		u.queue_redraw()
	_float_text(u, tr("Answering steel!"), Color(0.85, 0.9, 1.0), 26.0)
	hud.log_message(tr("%s answers the miss with steel.") % _name_bb(u))
	tally(u, "answered")
	await _blow_with(u, foe, u.data.hand_of("answering_steel"), true)


## What an action's hit does besides its damage (step 17b, GameData.ACTIONS "on_hit"), on a target still standing.
func _on_hit_effect(attacker: BattleUnit, target: BattleUnit, effect: String) -> void:
	if effect == "" or not target.is_alive() or not units.has(target):
		return
	var whom := _name_bb(target)
	match effect:
		"off_balance" when target.data.knows("heavy_with_eggs"):
			_stands_firm(target)  # step 38b
		"chill":  # step 38f
			mech.chill(target, GameData.COLD_INITIATIVE, 0, 1)
			if _lose_ap(target, GameData.COLD_AP):
				_float_text(target, tr("Chilled!"), Color(0.7, 0.88, 1.0), 26.0)
		"foul":
			if target.data.has_shield():
				target.shield_fouled = true
				target.set_shield_wall(false)
				_float_text(target, tr("Pilum in the shield!"), Color(0.95, 0.85, 0.5), 26.0)
				hud.log_message(tr("The pilum hangs in %s's shield: it counts for nothing until they wrench it free.") % whom)
		"grave_grip":
			if not target.data.never_tires():
				target.add_fatigue(GameData.GRIP_FATIGUE)
				target.cold_grip = true
				_float_text(target, tr("A cold hand!"), Color(0.7, 0.88, 1.0), 26.0)
				hud.log_message(tr("The cold goes up %s's arm: %d fatigue, and no breath back until the end of their next turn.") % [whom, GameData.GRIP_FATIGUE])
		"drain":
			var taken := mini(rng.randi_range(GameData.CROWN_DRAIN.x, GameData.CROWN_DRAIN.y), target.data.hp)
			hud.log_message(tr("%s takes the crown's due from %s: [color=#ff8a70]%d damage[/color].") % [_name_bb(attacker), whom, taken])
			await _shield_wound(attacker, target, taken)
			var back := mini(taken, attacker.data.max_hp - attacker.data.hp)
			if back > 0:
				attacker.data.hp += back
				attacker.queue_redraw()
				_float_text(attacker, "+%d" % back, Color(0.6, 0.9, 0.55))
		"ram":  # step 38g: the spikes open a wound whether it goes back or not
			if target.bleeds_on():
				target.bleed = mini(GameData.BLEED_MOST, target.bleed + GameData.BLEED_DAMAGE)
				target.bleed_turns = GameData.BLEED_TURNS
				target.queue_redraw()
				hud.log_message(tr("The spikes tear %s open: %d Health a turn.") % [whom, target.bleed])
			await _push(attacker, target)
		"throw_down":
			if immovable(target, true) or target.data.is_object():
				_stands_firm(target)
			elif _lose_ap(target, GameData.DAZE_AP + ap_lost(attacker, "sweep")):
				_float_text(target, tr("Thrown down!"), Color(0.95, 0.85, 0.5), 26.0)
				hud.log_message(tr("%s slams %s into the ground: %d AP lost next turn.") % [_name_bb(attacker), whom, GameData.DAZE_AP + ap_lost(attacker, "sweep")])
		"toss":  # step 38e
			await mech.toss(attacker, target)
		"barge":
			await mech.barge(attacker, target)
		"cocoon":  # step 38d
			mech.wrap(target)
		"bone":  # step 38c
			mech.break_bone(target)
		"fling":
			await mech.fling(attacker, target)
		"haul":
			await mech.haul(attacker, target)
		"snatch":  # step 41i
			await mech.snatch(attacker, target)
		"tickle":  # step 41j
			mech.tickle(target)
		"drown":  # step 41j
			await mech.drown(attacker, target)
		"crush":
			mech.knock_armor(target)
		"daze", "off_balance":
			var lost := ap_lost(attacker, "daze" if effect == "daze" else "sweep")
			if _lose_ap(target, lost):
				_float_text(target, tr("Dazed!") if effect == "daze" else tr("Off balance!"), Color(0.95, 0.85, 0.5), 26.0)
			if effect == "daze" and attacker.data.knows("wrap_the_weapon") and attacker.data.weapon_family() == "flail" and not target.data.is_object():
				target.wrapped = true  # step 33b-2
				hud.log_message(tr("The chain wraps %s's weapon: they strike %d%% less surely until the end of their next turn.") % [whom, GameData.WRAP_LESS])
		"hook":
			if target.data.has_shield():
				target.shield_hooked = true
				target.set_shield_wall(false)
				_float_text(target, tr("Shield hooked!"), Color(0.95, 0.85, 0.5), 26.0)
				hud.log_message(tr("%s's shield is hooked aside: it counts for nothing until their next turn.") % whom)
		"root":  # step 18b
			if target.heels:
				_stands_firm(target)
			elif not target.data.is_object():
				target.rooted = true
				target.queue_redraw()
				_float_text(target, tr("Staked!"), Color(0.95, 0.85, 0.5), 26.0)
				hud.log_message(tr("%s is staked to the ground: no moving on their next turn.") % whom)
		"hamstring":  # step 23e: a wolf's, as a stake
			if target.heels:
				_stands_firm(target)
			elif not target.data.is_object():
				target.rooted = true
				target.queue_redraw()
				_float_text(target, tr("Hamstrung!"), Color(0.95, 0.85, 0.5), 26.0)
				hud.log_message(tr("%s is hamstrung: no moving on their next turn.") % whom)
		"grip":  # step 29: a gold ant's jaws, as a stake
			if target.heels:
				_stands_firm(target)
			elif not target.data.is_object():
				mech.grip(attacker, target)
				_float_text(target, tr("Gripped!"), Color(0.95, 0.85, 0.5), 26.0)
				hud.log_message((tr("%s is held fast by two cold hands: no moving until they are gone.") if attacker.data.knows("does_not_let_go") \
					else tr("%s is held fast in the jaws: no moving until they let go.")) % whom)
		"turn":  # step 43b: a wolfhound's
			for _i in 2 if attacker.data.knows("turns_him_twice") else 1:  # step 43c
				await mech.turn_quarry(attacker, target)
			mech.set_quarry(attacker, target)
		"drag":
			await mech.drag_out(attacker, target)
		"gap":
			await mech.open_gap(attacker, target)
		"hand":
			target.hand_hurt = true
			_float_text(target, tr("The hand!"), Color(0.95, 0.85, 0.5), 26.0)
			hud.log_message(tr("%s has claws in the hand: no shot and no throw until the end of their next turn.") % whom)
		"straps":  # step 43f: a badger's
			mech.rip_straps(attacker, target)
		"wings":  # an eagle's
			target.winged = true
			target.beaten = target.beaten or attacker.data.knows("beats_about")
			_float_text(target, tr("Wings!"), Color(0.95, 0.85, 0.5), 26.0)
			hud.log_message(tr("%s has wings in the face: nobody who walks away is struck at until the end of their next turn.") % whom)
		"worry":  # step 43a: a war dog's
			if target.heels:
				_stands_firm(target)
			elif not target.data.is_object():
				target.worried = true
				_float_text(target, tr("Worried!"), Color(0.95, 0.85, 0.5), 26.0)
				hud.log_message(tr("%s has a dog at the heels: the next step costs %d AP more.") % [whom, GameData.WORRY_AP])
		"knees":  # step 43a: a mastiff's
			if not target.data.is_object():
				target.kneeling = true
				_lose_ap(target, ap_lost(attacker, "sweep"))
				_float_text(target, tr("To the knees!"), Color(0.95, 0.85, 0.5), 26.0)
				hud.log_message(tr("%s is dragged to the knees: off balance, and the next blow lands on the head.") % whom)
		"net":  # step 18g-2
			if target.heels or target.data.heel_gift("tame_spider") > 0:  # (step 43e: a spider at their heel)
				_stands_firm(target)
			elif not target.data.is_object():
				target.rooted = true
				target.netted = true
				target.queue_redraw()
				_float_text(target, tr("Netted!"), Color(0.95, 0.85, 0.5), 26.0)
				hud.log_message(tr("%s is tangled in the net: no moving on their next turn, and an easy mark.") % whom)
		"etch":  # step 43e
			mech.etch(target)
		"dirt":
			if not target.data.is_object():
				target.blinded = true
				_float_text(target, tr("Blinded!"), Color(0.95, 0.85, 0.5), 26.0)
				hud.log_message(tr("%s has dirt in the eyes and strikes %d%% less surely until the end of their next turn.") % [whom, GameData.DIRT_LESS])
		"eye":  # step 38h
			if not target.data.is_object():
				target.blinded = true
				_float_text(target, tr("Blinded!"), Color(0.95, 0.85, 0.5), 26.0)
				hud.log_message(tr("The shot grazes %s's eyes: they strike %d%% less surely until the end of their next turn.") % [whom, GameData.DIRT_LESS])
		"splinter":
			if target.data.has_shield() and not target.shield_split:
				target.shield_split = true
				_float_text(target, tr("Shield split!"), Color(0.95, 0.85, 0.5), 26.0)
				hud.log_message(tr("%s's shield splits: it defends only half for the rest of the battle.") % whom)
		"nerve":
			var before := target.morale
			var can_lose := not feels_no_fear(target)
			if can_lose:
				morale_check(target, GameData.NERVE_BONUS)
			if can_lose and target.morale == before:
				hud.log_message(tr("%s keeps their nerve.") % whom)
		"pull":  # step 33b-2
			await _pull(attacker, target)
		"push":
			if not await _push(attacker, target) and not _firm:
				hud.log_message(tr("%s has nowhere to go: the shove only staggers them.") % whom)
		"swing_round":  # step 18c
			if can_swing_round(attacker, target) and not immovable(target, true):  # step 35a: Rooted, a chance
				hud.log_message(tr("%s swings %s round by the collar: they trade places.") % [_name_bb(attacker), whom])
				await _swap(attacker, target)
			_lose_ap(target, GameData.DAZE_AP)
		"opened":
			target.opened = true
			_float_text(target, tr("Guard open!"), Color(0.95, 0.85, 0.5), 26.0)
			hud.log_message(tr("%s's guard is open: their defense counts for nothing against the next attack.") % whom)


## Step 18b: the AP a hit of this action (Ring the helm, Sweep) takes off the target's next turn.
func ap_lost(u: BattleUnit, id: String) -> int:
	return (GameData.DAZE_AP if id == "daze" else GameData.SWEEP_AP) + int(u.data.act_mod(id, "ap_lost"))


## Step 18b: whoever a Break their nerve does nothing to: the undead, objects, whoever already flees, and those a morale
## check cannot bring lower (see morale_check).
func feels_no_fear(u: BattleUnit) -> bool:
	return u.data.is_fearless() or u.data.is_object() or u.is_fleeing() or u.data.knows("grave_calm") \
		or (u.morale == GameData.Morale.SHAKEN and (u.vip or u.data.has_skill("fearless") or kept_from_running(u)))


## The fallen unit leaves the field (the units and the turn order); its body stays where it fell until the end
## of the battle, moved to the corpses layer so the living are drawn over it (and nobody trips over a freed
## reference).
func lay_down(u: BattleUnit) -> void:
	units.erase(u)
	turn_queue.erase(u)
	settle_fog()
	if corpses != null and u.get_parent() != corpses:
		u.reparent(corpses)


## Removes the fallen unit from the field (lay_down()) and plays its fall. "killer": who brought it down.
## "kind": the blow's ("cut", "pierce", "blunt"), for whoever may stand up again (step 38a, Mechanics.note_fall).
func _kill_unit(u: BattleUnit, killer: BattleUnit = null, kind := "") -> void:
	if killer != null:
		_role_on_kill(killer, u)  # step 18f
	u.low = false  # step 36a
	lay_down(u)
	mech.check_holds()  # step 38b
	hud.update_queue(current, turn_queue)
	# The weapon falls from the hand and lies beside the body (16d).
	grid.add_dropped(u.cell, u.drop_weapon(), absf(u.sprite.scale.y), signf(u.sprite.scale.x))
	await u.play_death()
	mech.note_fall(u, kind)  # step 38a
	mech.oath(u, killer)  # step 38f
	mech.orc_kill(u, killer)  # step 38g
	mech.goblin_kill(u, killer)  # step 38h
	if bridge != null and BattleBridge.is_head(u):
		bridge.fell(u)  # step 46b
	if u.vip:
		_vip_fallen = true
		if u.data.is_object():
			hud.log_message("[color=#ff6a50]%s[/color]" % tr("The wagon is broken open! The cargo is lost."))
		else:
			hud.log_message("[color=#ff6a50]%s[/color]" % tr("%s has fallen! The contract is lost.") % u.data.display_name)
	if u.is_animal():
		mech.animal_fell(u)  # step 43a: only its handler mourns it
		return
	_morale_after_death(u, killer)
	mech.handler_fell(u, killer)  # step 43a


func _killed_word(u: BattleUnit) -> String:
	return Loc.tg("Killed!", u.data.is_female()) if bout == null else tr("Down!")  # step 42f


## A fleeing unit that reached its own edge leaves the battle (alive).
func escape(u: BattleUnit) -> void:
	units.erase(u)
	turn_queue.erase(u)
	_escaped.append(u)
	settle_fog()
	hud.update_queue(current, turn_queue)
	hud.log_message("%s [color=#f0e0a0]%s[/color]" % [_name_bb(u), tr("escaped the battlefield.")])
	await u.play_escape(-1.0 if u.team == GameData.TEAM_PLAYER else 1.0)


## Retreat: enemies adjacent to the company get one free attack each; then everyone leaves.
func _retreat() -> void:
	state = State.BUSY
	_retreating = true
	hud.set_player_controls(false, false)
	grid.clear_highlights()
	grid.set_hover(Vector2i(-1, -1), [])
	hud.set_tooltip("")
	if bout != null:  # step 42f: the bell, and no blow after it
		_check_battle_end()
		return
	hud.log_message("[color=#e0b060]%s[/color]" % tr("The company beats a retreat!"))
	var used: Array = []
	for u in units.duplicate():
		if u.team != GameData.TEAM_PLAYER or not u.is_alive():
			continue
		for e in zoc_threats(u, u.cell):
			if used.has(e) or not u.is_alive() or not e.is_alive():
				continue
			used.append(e)
			await free_attack(e, u)
	_check_battle_end()


# --- actions (step 17a; the gear brings them: GameData.ACTIONS, docs/actions.md)

## The actions the unit has (usable now or not), in the order of the buttons and keys 1, 2...: the weapon's (its
## plain blow first), the shield's, then the skills' (Unit.data.action_ids). Each one: {"id", "name", "short",
## "ap", "desc", "target" (true: picked first, then an enemy on the board), "item" (a plain blow: the weapon, whose
## picture its button shows)}.
func abilities_for(u: BattleUnit) -> Array:
	var list: Array = []
	if u == null or u.data == null:
		return list
	for id in actions_of(u):
		if not GameData.ACTIONS.has(id):
			continue
		var a: Dictionary = GameData.ACTIONS[id]
		list.append({"id": id, "name": tr(str(a["name"])), "short": tr(str(a["short"])), "ap": ability_ap(u, id),
			"target": ability_needs_target(id), "desc": action_desc(u, id),
			"item": u.data.gear(u.data.hand_of(id)) if a.get("plain", false) else ""})
	return list


## Step 38a: the actions "u" has now: those of its gear and its skills, and those the moment opens (last, so the others keep
## their keys): Cut them free beside a friend in a cocoon, Scatter the bones standing on an enemy's.
func actions_of(u: BattleUnit) -> Array:
	var ids := u.data.action_ids()
	if u.cocooned or u.data.is_object():
		return ids
	if units.any(func(o): return o.cocooned and o.team == u.team and BattleGrid.manhattan(o.cell, u.cell) == 1):
		ids.append("cut_free")
	if not mech.bones_under(u).is_empty():
		ids.append("scatter_bones")
	if u.shield_fouled:
		ids.append("wrench_free")  # step 38f
	if mech.enemy_banner(u) != NO_CELL:
		ids.append("tear_it_down")  # step 38g
	if camp != null and camp.down().any(func(o): return o.team == u.team and BattleGrid.manhattan(o.cell, u.cell) == 1):
		ids.append("shake_awake")  # step 36d
	if can_hide_here(u):
		ids.append("lie_low")  # step 36a
	if bridge != null and not BattleBridge.is_head(u) and GameData.kit_race(u.data.kit_id) != "beast":  # step 46b
		if bridge.brand_here(u):
			ids.append("take_a_brand")
		if u.brand and not bridge.stumps_beside(u.cell).is_empty():
			ids.append("burn_the_stump")
		if camp is BattleHut and (camp as BattleHut).can_throw(u):
			ids.append("throw_at_the_hut")  # step 46c
	if GameData.kit_race(u.data.kit_id) != "beast" and (not mech.din_hears(u).is_empty() or _hut_in_earshot(u)):
		ids.append("make_a_din")  # step 41i
	if u.leashed != null:
		ids.append("unleash")  # step 43a
	if u.leashed2 != null:
		ids.append("unleash_second")  # step 43d
	if u.pack().any(func(a): return units.has(a)):
		ids.append("call_to_heel")
	if cage_open and u.is_company() and units.any(func(o): return o.team != u.team and Taming.can_tame(u.data, o.data)):
		ids.append("noose")
	return ids


## Step 43d: why a noose cannot be thrown over this one from here ("" if it can).
func noose_reason(u: BattleUnit, e: BattleUnit) -> String:
	if Pets.tame_of(e.data.kit_id) == "":
		return tr("Too much for a noose: only wolves and wild boars, and for a bear-leader giant spiders and gold ants.")
	if not Taming.can_tame(u.data, e.data):  # step 43e
		return tr("Only a bear-leader knows how to catch one of those.")
	if e.data.hp >= e.data.max_hp * Taming.NOOSE_BELOW:
		return tr("Too strong yet: it has to be under a third of its Health (%d of %d now).") % [e.data.hp, e.data.max_hp]
	if not mech.seized(e):
		return tr("Too quick: it has to be held, netted or off balance.")
	return tr("Not next to them.") if BattleGrid.manhattan(e.cell, u.cell) != 1 else ""


## Step 38a: whether either hand holds a blade (a cutting weapon), which opens a cocoon faster.
func _has_blade(u: BattleUnit) -> bool:
	return ["right_hand", "left_hand"].any(func(slot): return GameData.WEAPONS.has(u.data.gear(slot)) \
		and GameData.weapon_kind(u.data.gear(slot)) == "cut")


## What the action does, for its button's tooltip.
func action_desc(u: BattleUnit, id: String) -> String:
	var a: Dictionary = GameData.ACTIONS.get(id, {})
	var text := ""
	match id:
		"oil_the_blade", "throw_smoke", "throw_fire", "break_the_salts":
			text = Flasks.text(id) + "\n" + tr("It is gone once used.")  # step 42c
		"unleash", "call_to_heel", "worry_the_heels", "fetch", "take_the_arm", "to_his_knees", "bay", "nose_down", "run_down", "turn_the_quarry", "watch_over", \
				"stand_him_off", "shoulder_a_gap", "squeal", "over_their_heads", "go_for_the_hand", \
				"cold_nose", "drag_him_out", "hold_at_bay", "end_of_the_course", "drive_them_off", "rake_the_line", "out_of_the_air", \
				"unleash_second", "noose", "sic", "mends_the_paw", "two_hunters", "under_the_rim", \
				"silk_bandage", "undermine", "cull_the_stray", "broadside", "eat_the_blade", "carry_them_out", \
				"come_up_under", "go_to_ground", "rip_the_straps", "far_cry", "lead_astray", "the_third_cry", "stoop", "wings_in_the_face", "drop_a_stone", \
				"one_each", "between_them", "set_the_pace":  # step 43c, 43d, 43e, 43f
			text = Pets.action_text(id, u.data)  # step 43a
		"shield_wall":
			text = tr("+%d%% defense (melee and ranged) until their next turn.") % shield_wall_bonus(u)
		"war_cry":
			text = tr("Every enemy within %d tiles holds its nerve on a Resolve roll (+%d) or loses a step of morale. Once per battle.") % [GameData.WAR_CRY_RANGE, GameData.WAR_CRY_BONUS]
		"sound_the_horn":
			text = tr("Every ally on the field gets +%d Resolve until their next turn, and the shaken and the fleeing roll their Resolve to recover a step of morale. Once per battle.") % GameData.HORN_RESOLVE
		"slip_past":
			text = tr("One tile to a free one next to them, and nobody gets a free attack on them for it.")
		"trade_places":
			text = tr("They and one of their own side next to them change tiles; nobody gets a free attack on either.")
		"call_them_out":
			text = tr("An insult to an enemy next to them, with no roll: on its next turn it can strike nobody else.")
		"heels_in_the_mud":
			text = tr("Until their next turn nothing pushes them, swings them round, stakes them down or costs them AP. It goes with any stance.")
		"bind_the_wound":
			text = tr("Gives %d to %d Health back to one of their own side next to them, or to themselves, and stops any bleeding. Each person once a battle.") % [GameData.BIND_HEALTH.x, GameData.BIND_HEALTH.y]
		"throw":  # step 23h-3
			var was_hand := u.data.hold(id)
			var raw := u.data.weapon_damage()
			u.data.hand = was_hand
			text = tr("Throws the %s from the left hand, from where they stand: %d-%d damage, by their Aim. %d of %d throws left this battle; after the last the hand is empty until the battle is over (a spare can come out of the bag), and they are picked up after it.") \
				% [GameData.item_name(u.data.gear("left_hand")).to_lower(), raw.x, raw.y, throws_left(u), GameData.weapon_throws(u.data.gear("left_hand"))]
		"use_bag":  # step 23h-1
			text = tr("Takes an item out of the bag and puts what it replaces in its place: a weapon, a shield or the usable item (armor only outside a fight). In the bag: %s.") \
				% ", ".join(u.data.bag_ids().map(func(i): return GameData.item_name(i)))
		"cast_the_net":  # step 18g-2
			text = tr("Thrown at an enemy up to %d tiles away, in plain sight: no damage, but a hit keeps it from moving on its next turn, and until then everyone hits it %d%% more often. Once per battle.") % [GameData.NET_RANGE, GameData.NETTED_HIT]
		"hamstring":  # step 23e: the beasts'
			text = tr("A bite at the legs, for %d%% of the damage at %d%% less to hit: a hit keeps the target from moving on its next turn.") % [roundi(action_damage_share(u, id) * 100.0), -action_hit(u, id)]
		"lock_jaws":  # step 29: the gold ants'
			text = tr("Jaws that close on a leg and hold it, for %d%% of the damage at %d%% less to hit: whoever they hold cannot move while it stays beside them. It lets go if it is killed, pushed off, dazed or knocked off balance.") % [roundi(action_damage_share(u, id) * 100.0), -action_hit(u, id)]
		"stab_and_scurry":  # step 38h: the goblins'
			text = tr("A blow, then a tile back out of reach, with no free attack on it for that. Corner it, or hold it with a spear's reach.")
		"shoot_from_behind":
			text = tr("With a goblin next to it to hide behind: a shot over the heads in its way, and +%d Defense against arrows and throws until its next turn. Bring down the one in front.") % GameData.HIDDEN_SHOT_DEFENSE
		"eye_shot":
			text = tr("A shot at the eyes, at %d%% less to hit: a hit makes the target strike %d%% less surely until the end of their next turn.") % [-action_hit(u, id), GameData.DIRT_LESS]
		"leg_cut":
			text = tr("A cut at the legs from exactly 2 tiles away, for %d%% of the damage: a hit costs the target %d AP on their next turn. Go right up to it.") % [roundi(action_damage_share(u, id) * 100.0), ap_lost(u, "sweep")]
		"whip_them_on":
			text = tr("Whips one of the goblins within %d tiles: %d Health lost (never the last), %d more AP on its next turn, and if it has not acted yet this round that turn comes at once.") % [mech.act_range(u, id), GameData.WHIP_HEALTH, GameData.WHIP_AP]
		"behind_you_lads":
			text = tr("Until its next turn, the first attack on it lands on a goblin next to it instead. Clear the others away first, or spend a weak blow on it.")
		"shiny_ones_first":
			text = tr("Sets every goblin on the best-armored of the enemy: +%d%% to hit them, this round and the next. Put someone beside that fighter.") % GameData.SHINY_HIT
		"crack_the_whip":
			text = tr("Every goblin within %d tiles loses %d Health (never the last) and has %d more AP on each of its next %d turns. Once per battle.") % [GameData.CRACK_RANGE, GameData.CRACK_HEALTH, GameData.CRACK_AP, GameData.CRACK_TURNS]
		"loose":
			text = tr("Marks an enemy in sight: every goblin archer and sharpshooter who can reach them shoots at once, for nothing. Once per battle. Get behind something.")
		"net_them":
			text = tr("Every netter who has thrown its net has another one to throw. Once per battle.")
		"throne_of_shields":
			text = tr("Until its next turn: +%d Defense, and +%d for every goblin next to it. Pull them apart, or wait it out.") % [GameData.THRONE_DEFENSE, GameData.THRONE_MATES]
		"bring_me_its_head":
			text = tr("Marks an enemy in sight: every goblin has +%d%% to hit them, this round and the next, and whoever brings them down has %d more AP. Pull that fighter back.") % [GameData.HEAD_HIT_BONUS, GameData.HEAD_AP]
		"the_kings_teeth":
			text = tr("%d cutthroats come up out of the tunnels at the edge of the field nearest to it; they act from the next round. Once per battle.") % GameData.TEETH_COUNT
		"prove_yourself":  # step 38g: the orcs'
			text = tr("A blow at an enemy an older orc has hit this round or the last: +%d%% to hit and %d more damage.") % [action_hit(u, id), int(a["add"])]
		"tusk_butt":
			text = tr("A headbutt at an enemy next to it, for %d%% of the damage: a hit dazes the target, who loses %d AP on their next turn.") % [roundi(action_damage_share(u, id) * 100.0), ap_lost(u, "daze")]
		"blood_frenzy":
			text = tr("Until its next turn: %d more damage, %d less Defense, and %d Health back for each blow that wounds. Strike it now, while its guard is down.") % [GameData.FRENZY_DAMAGE, GameData.FRENZY_DEFENSE, GameData.FRENZY_HEALTH]
		"iron_advance":
			text = tr("For the rest of this turn free attacks on it do half, and do not stop it. A levelled spear, a snare or a Halt! still does.")
		"spiked_ram":
			text = tr("The spiked shield into an enemy next to it: no damage at once, but a hit pushes the target one tile back and opens a wound (%d Health a turn for %d turns).") % [GameData.BLEED_DAMAGE, GameData.BLEED_TURNS]
		"pinning_throw":
			text = tr("A javelin at the legs, for %d%% of the damage: a hit keeps the target from moving on their next turn.") % roundi(action_damage_share(u, id) * 100.0)
		"two_at_once":
			text = tr("Two axes in one throw, each at %d%% less to hit: at one enemy, or at two who stand next to each other. Do not bunch up.") % -action_hit(u, id)
		"skull_splitter":
			text = tr("A blow that comes down on the head %d%% more often. A good helmet is the answer.") % int(a["head_hit"])
		"bellowed_order":
			text = tr("One of the orcs within %d tiles strikes at once, a free blow at the weakest enemy in its reach. Keep out of reach of more than one, or bring the chief down.") % mech.act_range(u, id)
		"blood_oath":
			text = tr("Every orc within %d tiles does %d more damage, this round and the next. Once per battle. Fall back, or raise your shields, until it is over.") % [GameData.OATH_RANGE, GameData.OATH_DAMAGE]
		"make_an_example":
			text = tr("A slow, showy blow at %d%% less to hit. If it kills, every enemy within %d tiles tests their nerve, and every orc within %d has +%d Resolve this round and the next.") % [-action_hit(u, id), GameData.EXAMPLE_RANGE, GameData.EXAMPLE_RANGE, GameData.EXAMPLE_RESOLVE]
		"drive_them_forward":
			text = tr("Every other orc with no enemy at its side runs up to %d tiles toward the nearest enemy, at once. Once per battle.") % GameData.DRIVE_TILES
		"throw_down":
			text = tr("Grabs an enemy next to it and slams them into the ground: no damage, but a hit costs them %d AP on their next turn. Whoever keeps their feet cannot be thrown.") % (GameData.DAZE_AP + ap_lost(u, "sweep"))
		"hunt_the_chief":
			text = tr("Sets every orc on the most seasoned of the enemy: +%d%% to hit them, this round and the next. Pull that fighter back.") % GameData.HUNTED_HIT
		"gather_the_clans":
			text = tr("%d orc tuskers come in at the edge of the field nearest to it; they act from the next round. Once per battle.") % GameData.CLANS_COUNT
		"bone_banner":
			text = tr("Plants a banner of bones on a free tile next to it: the orcs within %d tiles have +%d Resolve and never run while it stands. An enemy next to it can tear it down (%d AP). Once per battle.") % [GameData.BANNER_RANGE, GameData.BANNER_RESOLVE, int(GameData.ACTIONS["tear_it_down"]["ap"])]
		"earth_shaker":
			text = tr("The great cleaver into the ground: everyone next to it, friend or foe, takes %d to %d damage, whatever the armor, and loses %d AP on their next turn. Do not crowd round it.") % [GameData.SHAKER_DAMAGE.x, GameData.SHAKER_DAMAGE.y, ap_lost(u, "sweep")]
		"tear_it_down":
			text = tr("Tears down the enemy's bone banner next to them: the orcs near it lose the courage it gave them.")
		"heap_of_bones":  # step 38f: the undead's
			text = tr("Falls into a heap until its next turn, which ends this one: cuts, thrusts and arrows do half, blunt blows double. It holds nobody meanwhile. Once per battle.")
		"grave_cold_arrow":
			text = tr("An arrow cold as the grave: a hit costs the target %d AP on their next turn and %d Initiative in the next round.") % [GameData.COLD_AP, GameData.COLD_INITIATIVE]
		"lock_shields":
			text = tr("Locks shields with a legionary next to it, until each one's next turn: +%d Defense for both, and shots from the side they face do nothing. Shoot from beside or behind, or push one out of the rank.") % GameData.LOCK_DEFENSE
		"pilum_in_the_shield":
			text = tr("A throw at a shield, for %d%% of the damage: a hit leaves the pilum hanging in it, and the shield counts for nothing until its bearer wrenches it free (%d AP).") % [roundi(action_damage_share(u, id) * 100.0), int(GameData.ACTIONS["wrench_free"]["ap"])]
		"shake_awake":  # step 36d
			text = tr("Wakes one of their own beside them, who gets up and acts next.") if camp is BattleHut \
				else tr("Wakes one of their own beside them, who gets up and acts next. The others are up by the second round.")
		"lie_low":  # step 36a
			text = tr("Beside a tree, a rock, a hut or crates: seen only from %d tile(s) away here (%s), until they move, strike, are hit or do anything but catch their breath, use the bag or bind a wound. Wolves and boars still smell them, spiders feel those who move.") % [hide_distance(u), hide_text(u)]
			text += "\n" + tr("Their first blow or shot from there, at someone whose side does not see them, is a surprise: +%d%% to hit, %d%% more damage, no parry, and a hit tests the target's Resolve. A blow by hand may end a rush of up to %d tiles; a longer walk, or walking before a shot, spoils it.") \
				% [GameData.SURPRISE_HIT, roundi(100.0 * GameData.SURPRISE_DAMAGE), GameData.RUSH_FROM_HIDING]  # step 36b
		"wrench_free":
			text = tr("Wrenches the pilum out of the shield, which counts again.")
		"none_shall_pass":
			text = tr("Until its next turn, whoever steps next to it takes a free blow and, hit or miss, goes no farther.")
		"grave_grip":
			text = tr("A cold hand on the arm: no damage, but a hit gives the target %d fatigue, and they get no breath back until the end of their next turn.") % GameData.GRIP_FATIGUE
		"sworn_swap":
			text = tr("Changes places with one of the undead next to it and raises its shield at once (a Shield Wall).")
		"raiders_rush":
			text = tr("Runs up to %d tiles in a straight line and strikes at %d%% more to hit, from 2 tiles away with a Long reach. Free attacks, a levelled spear or anything in the way stop it.") % [mech.act_range(u, id), action_hit(u, id)]
		"champions_challenge":
			text = tr("Challenges an enemy in sight, up to %d tiles away, with no roll: on their next turn they can strike nobody else.") % mech.act_range(u, id)
		"raise_the_fallen":
			text = tr("The nearest body within %d tiles, of either side, stands up as a skeleton in its own gear and fights for him. Beasts stay down. Twice per battle (%d left). Stand on your dead, or keep him from them.") % [GameData.RAISE_RANGE, uses_left(u, id)]
		"command_of_the_dead":
			text = tr("One of the undead within %d tiles has %d more AP on its next turn.") % [mech.act_range(u, id), GameData.COMMAND_AP]
		"grave_chill":
			text = tr("Every enemy within %d tiles: %d%% less to hit and -%d Initiative, this round and the next two. Once per battle.") % [GameData.CHILL_RANGE, GameData.CHILL_HIT, GameData.CHILL_INITIATIVE]
		"wake_the_host":
			text = tr("%d skeletons claw their way out of the ground round him; they act from the next round. Once per battle.") % GameData.HOST_COUNT
		"word_of_the_king":
			text = tr("Every enemy within %d tiles keeps their nerve on a Resolve roll or stands frozen with dread and loses their next turn. Once per battle. Come at him one or two at a time.") % GameData.WORD_RANGE
		"crowns_due":
			text = tr("Takes %d to %d Health from an enemy next to him, whatever the armor, and heals as much.") % [GameData.CROWN_DRAIN.x, GameData.CROWN_DRAIN.y]
		"charge":  # step 38e: the boars'
			text = tr("Runs up to %d tiles in a straight line at an enemy and gores them at the end; every tile it runs adds 1 damage. Free attacks, a levelled spear, a snare or anything in the way stop it.") % mech.act_range(u, id)
		"toss":
			text = tr("Gets its tusks under the target and throws them over its back, at %d%% less to hit: a hit leaves them on the other side of it and costs them %d AP on their next turn. Whoever keeps their feet stays put.") % [-action_hit(u, id), ap_lost(u, "sweep")]
		"trample":
			text = tr("Runs up to %d tiles in a straight line through whoever stands there: each is struck for %d%% of the damage and loses %d AP on their next turn, and it stops on the first free tile behind them. Leave no free tile behind you.") % [mech.act_range(u, id), roundi(action_damage_share(u, id) * 100.0), ap_lost(u, "sweep")]
		"stand_at_bay":
			text = tr("Until its next turn, every enemy who steps next to it is gored first, once each. Shoot it, or let it come to you.")
		"shoulder_barge":
			text = tr("A shove of its whole weight, for %d%% of the damage: a hit pushes the target back up to %d tiles; into someone, and both lose %d AP on their next turn.") % [roundi(action_damage_share(u, id) * 100.0), GameData.BARGE_TILES, ap_lost(u, "sweep")]
		"razor_sweep":
			text = tr("Slashes from side to side at every enemy next to it, each at %d%% less to hit; every wound bleeds.") % -action_hit(u, id)
		"gouging_run":
			text = tr("Runs up to %d tiles in a straight line, gores the one enemy in its way and ends on the free tile behind them.") % mech.act_range(u, id)
		"shake_it_off":
			text = tr("Breaks free of every net, grip, stake and handful of dirt, takes back the AP a blow cost it this turn, and gets %d fatigue back. Once per battle.") % GameData.SHAKE_FATIGUE
		"pounce":  # step 38d: the spiders'
			text = tr("Leaps up to %d tiles, over whoever is in the way, onto an enemy and bites, at %d%% more to hit, with no free attack. It needs a free tile beside its prey. Once per battle.") % [mech.act_range(u, id), action_hit(u, id)]
		"reel_in":
			text = tr("Drags someone in a web or a net, up to %d tiles away, a tile nearer, with no roll: no damage, and they are still caught.") % mech.act_range(u, id)
		"acid_spatter":
			text = tr("Spatters a tile and those next to it with acid, with no roll: every enemy there loses %d to %d Health and a condition of their body armor. The acid stays to the end of the next round, for whoever ends a turn in it.") % [GameData.ACID_DAMAGE.x, GameData.ACID_DAMAGE.y]
		"snap_up":  # step 46b
			text = tr("Closes on somebody and holds them in its jaws, for %d%% of the damage: they cannot move until a wound by hand makes it let go.") % roundi(action_damage_share(u, id) * 100.0)
		"shake_him":
			text = tr("Whoever is in its jaws, shaken and thrown a tile away, for %d%% of the damage: off balance, and whoever they are thrown into too.") % roundi(action_damage_share(u, id) * 100.0)
		"from_above":
			text = tr("Down over the shield's rim: the shield counts for nothing, and it goes for the head.")
		"breathe_fire":
			text = tr("Fire along a straight line of %d tiles: everybody in it is struck at %d%% of the damage, and the planks burn for a round. Twice as far once it has swallowed its fire down. Do not stand in a file.") % [mech.act_range(u, id), roundi(action_damage_share(u, id) * 100.0)]
		"hot_breath":
			text = tr("A breath from close by, for %d%% of the damage: the armor drops a condition.") % roundi(action_damage_share(u, id) * 100.0)
		"swallow_it_down":
			text = tr("Its next breath goes twice as far. Any wound before that sends the fire the wrong way: %d to %d Health to it and to the head nearest to it.") % [BattleBridge.CHOKE.x, BattleBridge.CHOKE.y]
		"call_by_name":
			text = tr("It knows somebody within %d tiles: a Resolve roll, or a step of morale.") % mech.act_range(u, id)
		"all_at_one":
			text = tr("Every head is %d%% surer to hit this one until the end of the next round. Get them behind a shield, or behind you.") % BattleBridge.NAMED_HIT
		"laugh":
			text = tr("Every head shakes off what it has been dealt: daze, dirt, nets, and the AP lost for its next turn.")
		"stroke_it_on":
			text = tr("A stump that is not burned has its head again at once, with half its Health.")
		"point_at":
			text = tr("The burning finger, at somebody within %d tiles: %d%% of the damage, all of it past the armor, which drops a condition.") % [mech.act_range(u, id), roundi(action_damage_share(u, id) * 100.0)]
		"sweep_them_back":
			text = tr("Everybody beside it is struck for %d%% of the damage and thrown a tile back.") % roundi(action_damage_share(u, id) * 100.0)
		"take_a_brand":
			text = tr("A burning brand, from a brazier or lit at a friend's: with it a stump can be burned. It takes the off hand's attention: %d%% less sure to hit for the rest of the battle.") % BattleBridge.BRAND_LESS
		"throw_at_the_hut":  # step 46c
			text = tr("From anywhere, one thing a round, whoever throws it. The first thing thrown at the hut wakes one of the sleepers, the second two more, the third brings it down and wakes everybody. Whoever wakes gets up and is in the fight from the next round.")
			if camp is BattleHut:
				text += "\n" + tr("Thrown so far: %d. The next wakes: %s.") % [(camp as BattleHut).thrown, ", ".join((camp as BattleHut).next_awake().map(func(o): return o.data.display_name))]
		"burn_the_stump":
			text = tr("Holds the brand to a stump before the breast, in this row or the next: no head comes out of it again.")
		"dive":  # step 41i
			text = tr("Falls on somebody up to %d tiles away, over whoever is between, at %d%% more to hit, with no free attack: a hit leaves them with no defense against the next blow. Brought down by an arrow, it cannot.") % [mech.act_range(u, id), action_hit(u, id)]
		"snatch_up":
			text = tr("Seizes someone next to it and flies up to %d tiles off with them, away from their friends, and lets go: %d to %d Health, whatever the armor, and off balance. Not those in heavy armor, not a centaur, not whoever keeps their feet. Brought down by an arrow, it cannot.") % [GameData.SNATCH_TILES, GameData.SNATCH_DAMAGE.x, GameData.SNATCH_DAMAGE.y]
		"thorn_feather":
			text = tr("One long feather through a boot, up to %d tiles away, for %d%% of the damage: a hit nails the target to the ground on their next turn.") % [mech.act_range(u, id), roundi(action_damage_share(u, id) * 100.0)]
		"song_over_the_water":  # step 41j
			text = tr("Someone within %d tiles keeps their nerve on a Resolve roll, at %d, or walks up to %d tiles toward the nearest water. The fearless do not hear it.") % [mech.act_range(u, id), GameData.SONG_NERVE, GameData.SONG_TILES]
		"comb_the_water":
			text = tr("Water to the feet of somebody on dry ground within %d tiles, on their tile and those next to it, for three rounds: slow to walk through, and enough to be dragged under in. Spread out, and step out of it.") % mech.act_range(u, id)
		"tickle":
			text = tr("No damage: a hit makes the target laugh until it hurts: %d AP off their next turn, and %d more fatigue.") % [GameData.TICKLE_AP, GameData.TICKLE_FATIGUE]
		"drag_under":  # step 41j
			text = tr("Only at someone with water beside them, a pool or flooded ground, at %d%% less to hit: a hit takes them under for %d to %d Health, whatever the armor, and they lose their next turn coughing. Whoever keeps their feet stays dry. Keep away from the water's edge; the undead do not drown.") % [-action_hit(u, id), GameData.DROWN_DAMAGE.x, GameData.DROWN_DAMAGE.y]
		"through_the_water":
			text = tr("From beside one water to beside any other within %d tiles, with no free attack on it. On dry ground it cannot.") % GameData.SWIM_TILES
		"open_the_sluice":
			text = tr("Floods every tile within %d of it for three rounds: a step there costs a second tile's AP, and it counts as water, to drag people under and to heal by. Step back out of it, or strike while he stands there.") % GameData.SLUICE_REACH
		"clutch":
			text = tr("Two hands that close, for %d%% of the damage: a hit holds the target where they stand until the drowned one is cut down or pushed away. Dazing it does not help.") % roundi(action_damage_share(u, id) * 100.0)
		"pull_to_the_water":
			text = tr("Walks whoever it holds a tile nearer to the water, with no roll. Whoever keeps their feet cannot be walked.")
		"lungful":
			text = tr("Coughs what is in its lungs over someone next to it: no damage, but a hit chills them: %d less Initiative and %d AP on their next turn.") % [GameData.COLD_INITIATIVE, GameData.COLD_AP]
		"bronze_rain":  # step 41i
			text = tr("A tile within reach and those next to it, with no roll: every enemy there loses %d to %d Health, whatever the armor, and feathers stand in the ground to the end of the round after next: a step onto them costs a second tile's AP, and a turn ended there costs as much Health again. Spread out; startled by a din, it cannot.") % [GameData.BARB_DAMAGE.x, GameData.BARB_DAMAGE.y]
		"take_wing":
			text = tr("Flies up to %d tiles, over whoever is in the way, with no free attack on it. Startled by a din, it cannot.") % GameData.WING_TILES
		"pick_the_wound":
			text = tr("Its beak goes for a wound: only at someone next to it who bleeds or is below half their Health, %d%% surer to hit, %d%% of the damage, all of it past the armor. Bind your wounded, or get them behind you.") % [action_hit(u, id), roundi(action_damage_share(u, id) * 100.0)]
		"wing_of_knives":
			text = tr("Both wings swung round it, edge first: every enemy next to it is struck for %d%% of the damage and thrown a tile back.") % roundi(action_damage_share(u, id) * 100.0)
		"foul_the_ground":
			text = tr("Fouls every tile within %d of it: whoever ends a turn there is poisoned for %d turns. Gone after the round after next. Strike and step out of it, or shoot the others meanwhile.") % [GameData.FILTH_REACH, GameData.FILTH_TURNS]
		"clatter":
			text = tr("Beats its wings together: the bronze birds within %d tiles shake off any fright and are %d%% surer to hit until the end of their next turn.") % [GameData.CLATTER_RANGE, GameData.CLATTER_HIT]
		"make_a_din":
			text = tr("Beats metal on metal, or claps and roars. Every bronze bird within %d tiles is startled to the end of its next turn: %d%% less sure to hit, no Bronze rain, no Take wing, and it does not flutter out of reach. A war cry or a shield's blow does the same.") % [GameData.DIN_RANGE, GameData.DIN_LESS]
		"scuttle_back":
			text = tr("Runs up to %d tiles from its enemies, with no free attack on it. Corner it, or shoot back.") % (GameData.SCUTTLE_TILES + (GameData.WALL_TILES if u.data.knows("up_the_wall") else 0))
		"spawn":
			text = tr("%d spiderlings come out of her: quick, 10 Health, a small bite; they act from the next round, and run once she is dead. Twice per battle (%d left).") % [GameData.SPAWN_COUNT, uses_left(u, id)]
		"cocoon":
			text = tr("Wraps an enemy next to her who is netted, held or off balance: out of the fight and poisoned each turn, until a friend beside them cuts them free (%d AP, %d with a blade).") % [int(GameData.ACTIONS["cut_free"]["ap"]), GameData.CUT_FREE_BLADE_AP]
		"silk_the_ground":
			text = tr("Covers three tiles across her front with web, for the whole battle: a step onto one costs a second tile's AP, and whoever ends a turn on one is netted. It does not hold spiders.")
		"harry":  # step 38c: the wolves'
			text = tr("A quick bite, then a tile back out of reach, with no free attack on it for that.")
		"circle_the_prey":
			text = tr("Goes round to another side of the enemy next to it, up to %d tiles, with no free attack: its next bite at them this turn has +%d%% to hit.") % [GameData.CIRCLE_TILES, GameData.CIRCLE_HIT]
		"lunge":
			text = tr("Leaps up to %d tiles in a straight line at an enemy and bites, at %d%% more to hit, with no free attack on the way. Trees and rocks stop it, and so does having no free tile beside its prey.") % [mech.act_range(u, id), action_hit(u, id)]
		"call_the_hunt":
			text = tr("A howl: every other wolf with no enemy at its side runs up to %d tiles toward the nearest enemy, at once. Once per battle.") % GameData.HUNT_TILES
		"bone_breaker":
			text = tr("A slow bite that breaks bones, at %d%% less to hit: whoever it hits loses %d AP every turn for the rest of the battle (once each), and is twice as likely to be scarred for good.") % [-action_hit(u, id), GameData.BROKEN_BONE_AP]
		"dread_howl":
			text = tr("Every enemy within %d tiles keeps its nerve on a Resolve roll or loses a step of morale. Once per battle.") % GameData.DREAD_HOWL_RANGE
		"shake_and_fling":
			text = tr("Bites, shakes and flings the target a tile away: a hit costs it %d AP on its next turn, and as much to whoever it is flung into. Whoever keeps their feet stays put.") % ap_lost(u, "sweep")
		"formic_spray":  # step 38b: the ants'
			text = tr("A squirt of acid at someone up to %d tiles away: %d%% of the damage, all of it straight to Health, whatever the armor.") % [mech.act_range(u, id), roundi(action_damage_share(u, id) * 100.0)]
		"haul_away":
			text = tr("Seizes someone already gripped, netted or off balance and drags them a tile its way, out of their line: no damage. Whoever keeps their feet cannot be dragged.")
		"burrow":
			text = tr("Digs into the ground: out of reach until its next turn, when it comes up on a free tile within %d. Ends its turn. Once per battle.") % (GameData.BURROW_TILES + (GameData.DEEPER_TILES if u.data.knows("digs_deeper") else 0))
		"crushing_hold":
			text = tr("A slow squeeze of whoever is in its jaws: it cannot miss, for %d%% of the damage, a third of it past the armor, and the armor drops a condition. Make it let go first: kill it, push it, daze it or knock it off balance.") % roundi(action_damage_share(u, id) * 100.0)
		"shield_the_brood":
			text = tr("Until its next turn, the first blow meant for an ant next to it lands on the soldier instead, and it bites back at once. A shot gets past it.")
		"rally_scent":
			text = tr("Every ant within %d tiles: +%d to hit, +%d Resolve and %d fatigue back, until her next turn. It ends if she falls.") % [GameData.RALLY_SCENT_RANGE, GameData.RALLY_SCENT, GameData.RALLY_SCENT, GameData.RALLY_SCENT_FATIGUE]
		"call_the_brood":
			text = tr("%d more workers come up out of the ground at the edge of the field nearest to her; they act from the next round. Twice per battle (%d left).") % [GameData.BROOD_CALL if enemy_tier >= GameData.CALL_FULL_TIER else 1, uses_left(u, id)]
		"mark_for_the_brood":
			text = tr("Marks an enemy in sight, with no roll: this round and the next every ant hits them %d%% more often, and the soldiers go for them.") % GameData.BROOD_MARK
		"drag_down":
			text = tr("Jaws that drag the target down, at %d%% less to hit: a hit costs it %d AP on its next turn.") % [-action_hit(u, id), ap_lost(u, "sweep")]
		"web":
			text = tr("Silk thrown over an enemy next to it: no damage, but a hit keeps it from moving on its next turn, and until then everyone hits it %d%% more often.") % GameData.NETTED_HIT
		"blinding_spit":
			text = tr("Venom at the eyes, for %d%% of the damage at %d%% less to hit: a hit makes the target strike %d%% less surely until the end of its next turn.") % [roundi(action_damage_share(u, id) * 100.0), -action_hit(u, id), GameData.DIRT_LESS]
		"dirt_in_the_eyes":
			text = tr("A handful of dirt at an enemy next to them: no damage, but a hit makes it strike %d%% less surely until the end of its next turn.") % GameData.DIRT_LESS
		"set_a_snare":
			text = tr("A loop of cord on a free tile next to them: the first enemy to step there stops and loses %d AP. Twice per battle (%d left).") % [GameData.SNARE_AP, uses_left(u, id)]
		"bitter_draught":
			text = tr("An ally next to them gets %d fatigue back. Once per battle.") % GameData.DRAUGHT_FATIGUE
		"play_dead":
			text = tr("They drop and lie still: until their next turn no enemy strikes at them while it could reach someone else, and they get no free attacks themselves. Once per battle.")
		"wind_rider":
			text = tr("The wind under their wings: %d more tiles this turn at no AP. Once per battle.") % GameData.WIND_TILES
		"aimed_shot":
			text = tr("A careful shot at an enemy in reach: +%d%% to hit.") % action_hit(u, id)
		"shield_bash":
			text = tr("Strikes an enemy next to them with the shield: %d-%d damage whatever the armor, and a push one tile back if it is free.") % [GameData.SHIELD_BASH_DAMAGE.x, GameData.SHIELD_BASH_DAMAGE.y]
		"roundhouse":
			text = tr("Strikes every enemy next to them, each at %d%% less to hit.") % -action_hit(u, id)
		"parry":
			text = (tr("+%d%% defense against blows and arrows until their next turn.") if u.data.act_mod("parry", "arrows") > 0 \
				else tr("+%d%% defense against blows (not arrows) until their next turn.")) % parry_bonus(u)
		"spearwall":
			text = tr("Until their next turn, a free attack on each enemy that steps into the spear's reach.")
		"overhead_cut":
			text = tr("A great blow from above: half again the damage, at %d%% less to hit.") % -action_hit(u, id)
		"hook_shield":
			text = tr("A blow that hooks the shield aside: the target's shield does not count, nor until their next turn, for anyone; %d%% less to hit.") % -action_hit(u, id)
		"daze":
			text = tr("A blow to the head: a hit also costs the target %d AP on their next turn.") % ap_lost(u, id)
		"find_the_gap":
			text = tr("A stab between the plates: all of it goes straight to Health, whatever the armor, but %d%% less to hit.") \
				% -action_hit(u, id) if action_hit(u, id) < 0 \
				else tr("A stab between the plates: all of it goes straight to Health, whatever the armor.")  # step 33b-1
		"point_blank":
			text = (tr("A shot at an enemy 2 or 3 tiles away: +%d%% to hit.") if u.data.act_mod(id, "range") > 0 \
				else tr("A shot at an enemy exactly 2 tiles away: +%d%% to hit.")) % action_hit(u, id)
			if u.data.act_mod(id, "damage") > 0.0:
				text += " " + tr("%d%% more damage, %d more armor ignored.") \
					% [roundi(100.0 * u.data.act_mod(id, "damage")), int(u.data.act_mod(id, "pierce"))]
		"sweep":
			text = tr("Sweeps the legs of an enemy next to them: no damage, but a hit costs them %d AP on their next turn.") % ap_lost(u, id)
		"whirl_of_steel":
			text = tr("Both weapons strike every enemy next to them, one after the other, each at %d%% less to hit.") % -action_hit(u, id)
		"by_the_collar":
			text = tr("Grabs an enemy next to them with the free hand and swings them round: no damage, but a hit trades their places and costs the target %d AP on their next turn.") % GameData.DAZE_AP
		"false_blow":
			text = tr("A feint, at %d%% more to hit: no damage, but a hit opens the target's guard. Their defense counts for nothing against the next attack, whoever makes it.") % action_hit(u, id)
		"answering_steel":
			text = tr("Until their next turn, every blow that misses them is answered with a free attack, if their sword reaches.") \
				if u.data.knows("sword_song") \
				else tr("Until their next turn, the first blow that misses them is answered with a free attack, if their sword reaches.")
		"stake_down":
			text = tr("A thrust through boot and earth: a hit also pins the target, who cannot move on their next turn.")
		"make_kindling":
			text = tr("A blow at the boards: a hit also splits the target's shield, which defends only half for the rest of the battle.")
		"open_the_wound":  # step 33b-2
			text = tr("A chop aimed at the gaps, at %d%% less to hit: it meets the armor as if one condition more worn, and any Health it puts into flesh opens a bleeding wound.") % -action_hit(u, id) \
				if action_hit(u, id) < 0 else tr("A chop aimed at the gaps: it meets the armor as if one condition more worn, and any Health it puts into flesh opens a bleeding wound.")
		"hack_away":
			text = tr("Two chops in one action, each at %d%% less to hit; if the first one brings the target down, the second goes to another enemy in reach.") % -action_hit(u, id)
		"whirl":
			text = tr("Until their next turn, every enemy who steps next to them draws a free blow of the flail, at %d%% less to hit.") % -action_hit(u, "whirl_blow")
		"pull_down":
			text = tr("The hook drags the target a tile toward them, if the tile is free, and a hit costs it %d AP on its next turn.") % ap_lost(u, id)
		"cleave_the_helm":
			text = tr("A heavy blow from above at the head: it lands on the head %d%% of the time.") % head_chance(u, u, id)
		"break_their_nerve":
			text = tr("A blow to rattle the bravest, at %d%% less to hit: after a hit, the target keeps its nerve on a Resolve roll or loses a step of morale.") \
				% -action_hit(u, id)
		"last_kindness":
			text = tr("Double damage to the helpless: whoever is reeling, staked to the ground or below %d%% of their Health. Half the damage to anyone else.") \
				% roundi(100.0 * (GameData.MERCY_BELOW_MASTER if u.data.knows("knife_and_smoke") else GameData.MERCY_BELOW))
		"rain_of_arrows":
			text = tr("Pick a tile: shoots at everyone on it and next to it, at %d%% less to hit, over whatever is in the way.") % -action_hit(u, id)
			text += " " + (tr("Spares their own side.") if u.data.knows("eagle_eye") else tr("Their own side too."))
		"bolt_through":
			text = tr("A bolt that hits goes on to whoever stands behind the target, up to 2 more enemies.") if u.data.knows("dug_in") \
				else tr("A bolt that hits goes on to the enemy behind the target.")
		"shield_shove":
			text = tr("Shoves an enemy next to them one tile straight back, if the tile is free: no damage.")
		"cut_free":  # step 38a
			text = tr("Cuts a friend next to them out of a cocoon: they can act and be struck again. %d AP, or %d with a blade in hand.") % [int(a["ap"]), GameData.CUT_FREE_BLADE_AP]
		"scatter_bones":
			text = tr("Kicks apart the bones they stand on, which will not stand up again.")
		"catch_breath":
			text = tr("Ends the turn and gets back %d fatigue at once, besides the %d that comes back at the start of each turn. Each enemy next to them gets a free attack first.") % [u.data.catch_breath_recovery(), u.data.turn_fatigue_recovery()]
		_:
			if a.get("plain", false):
				var was := u.data.hold(id)
				var raw := u.data.weapon_damage() + Vector2i.ONE * int(u.data.act_mod(id, "add"))
				u.data.hand = was
				text = tr("Their weapon's own blow: %d-%d damage.") % [raw.x, raw.y]
				if not is_main_blow(u, id):
					text += " " + tr("With the left hand, from where they stand.")
	var share := other_hand_share(u)
	if share > 0.0 and str(a.get("kind", "")) == "attack":  # step 18d
		text += " " + tr("The other hand follows with %d%% of its damage, if it reaches.") % roundi(share * 100.0)
	if action_cooldown(u, id) > 1:  # 1: ready again on the next turn
		text += " " + tr("Then waits %d turns.") % action_cooldown(u, id)
	elif action_cooldown(u, id) == 1:
		text += " " + tr("Once a turn.")
	var tiring := action_fatigue(u, id)
	if tiring > 0:  # step 19c
		text += " " + tr("Costs %d fatigue (%d left).") % [tiring, u.fatigue_left()]
	return text


## Step 23e: the share of the weapon's damage an action deals (its "damage", with what their skills add to it).
func action_damage_share(u: BattleUnit, id: String) -> float:
	return float(GameData.ACTIONS.get(id, {}).get("damage", 1.0)) + u.data.act_mod(id, "damage")


## Step 18b: an action's own change to the hit chance, with what their skills add to it.
func action_hit(u: BattleUnit, id: String) -> int:
	return int(GameData.ACTIONS.get(id, {}).get("hit", 0)) + int(u.data.act_mod(id, "hit"))


## Step 18b: the turns an action waits after it is used, with their skills (0 for one that never waits).
func action_cooldown(u: BattleUnit, id: String) -> int:
	var turns := int(GameData.ACTIONS.get(id, {}).get("cooldown", 0))
	if turns > 1 and u.data.has_skill("knows_the_word"):  # step 43c
		turns -= 1
	return maxi(1, turns + int(u.data.act_mod(id, "cooldown"))) if turns > 0 else 0


func shield_wall_ap(u: BattleUnit) -> int:
	return maxi(1, GameData.SHIELD_WALL_AP + int(u.data.act_mod("shield_wall", "ap")))


## What an action costs: its own AP, or the weapon's blow and a little more ("ap_extra"; a plain blow is the
## weapon's blow).
func ability_ap(u: BattleUnit, id: String) -> int:
	var a: Dictionary = GameData.ACTIONS.get(id, {})
	if a.get("kind", "") == "stance" and u.last_stance == id and u.data.knows("gatehouse_drill"):  # step 18g
		return ceili((shield_wall_ap(u) if id == "shield_wall" else maxi(0, int(a["ap"]) + int(u.data.act_mod(id, "ap")))) / 2.0)
	if id == "shield_wall":
		return shield_wall_ap(u)
	if id == "cut_free" and _has_blade(u):
		return GameData.CUT_FREE_BLADE_AP  # step 38a
	if (id == "call_to_heel" or id.begins_with("unleash")) and u.data.knows("a_voice_they_know"):  # step 43d
		return 0 if id == "call_to_heel" else GameData.VOICE_AP
	if id == "call_to_heel" and mech.heel_tiles(u) > 1:
		return GameData.CALL_AP  # step 43c
	var less := int(u.data.act_mod(id, "ap"))  # step 18b: a skill that makes this action cheaper
	if a.has("ap"):
		return maxi(0, int(a["ap"]) + less)
	var was := u.data.hold(id)
	var ap := maxi(1, u.data.attack_ap() + int(a.get("ap_extra", 0)) + less)
	u.data.hand = was
	return ap


## Actions that need a target picked on the board: the attacks, since step 18b a tile (is_area), and since step 18e a tile next
## to them or one of their own side.
func ability_needs_target(id: String) -> bool:
	return ["attack", "area", "step", "ally"].has(kind_of(id))


## Step 18e: an action's kind ("" for none).
static func kind_of(id: String) -> String:
	return str(GameData.ACTIONS.get(id, {}).get("kind", ""))


## Step 18e: the tiles Slip past can go to: free ones next to them, where they can stand.
func step_cells(u: BattleUnit) -> Array:
	if u.rooted:
		return []
	return BattleGrid.DIRS.map(func(dir): return u.cell + dir).filter(func(c): return grid.in_bounds(c) and can_land(u, c))


## Step 18g-2: the tiles a "step" action can be used on: where Slip past can go, or the free tiles with no snare yet.
func pick_cells(u: BattleUnit, id: String) -> Array:
	if id == "trample" or id == "gouging_run":  # step 38e
		return mech.run_plans(u, id).keys()
	if Flasks.POTS.has(id):  # step 42c
		return Flasks.pot_cells(self, u)
	if id == "unleash" or id == "unleash_second":  # step 43a
		return mech.loose_cells(u)
	if id == "fetch":
		return mech.fetch_ways(u).keys()
	if id == "scuttle_back":  # step 38d
		return mech.scuttle_cells(u).keys()
	if id == "take_wing":  # step 41i
		return mech.wing_cells(u)
	if id == "through_the_water":  # step 41j
		return mech.swim_cells(u)
	if id == "silk_the_ground":
		return BattleGrid.DIRS.map(func(dir): return u.cell + dir).filter(func(c): return grid.is_walkable(c))
	if id == "circle_the_prey":
		return mech.circle_cells(u).keys()  # step 38c
	if id != "set_a_snare":
		return step_cells(u)
	return BattleGrid.DIRS.map(func(dir): return u.cell + dir).filter(func(c): return grid.is_walkable(c) and unit_at(c) == null and not grid.snares.has(c))


## Step 18g-2: how many times more this battle they can use an action with a number of "uses".
func uses_left(u: BattleUnit, id: String) -> int:
	return maxi(0, int(GameData.ACTIONS.get(id, {}).get("uses", 0)) - u.spent.count(id))


## Step 18g-2: whether a Bitter draught does them good: tired, and neither undead nor salted.
func can_drink(u: BattleUnit) -> bool:
	return u.fatigue > 0 and not u.salted and not u.data.never_tires()


## Step 18e: whether two of a side can change tiles: neither staked down, each able to stand on the other's, the other not
## fleeing.
func can_trade(u: BattleUnit, mate: BattleUnit) -> bool:
	return not u.rooted and not mate.rooted and not mate.cocooned and not mate.is_fleeing() and grid.can_stand(mate.cell, u.data.can_fly()) \
		and grid.can_stand(u.cell, mate.data.can_fly())


## Step 18e: whether there is a wound to bind: hurt, not bound yet this battle, and not one of the undead.
func can_bind(u: BattleUnit) -> bool:
	return u.data.hp < u.data.max_hp and not u.bound and not u.cocooned and not u.salted and not u.data.has_trait("undead")


## Step 18b: whether it is aimed at a tile and strikes everyone round it (Rain of arrows).
static func is_area(id: String) -> bool:
	return str(GameData.ACTIONS.get(id, {}).get("kind", "")) == "area"


## Step 18b: the tiles an area action aimed at "center" falls on: that one and those next to it, on the board.
func area_cells(center: Vector2i) -> Array:
	var cells: Array = []
	for y in range(center.y - GameData.RAIN_RADIUS, center.y + GameData.RAIN_RADIUS + 1):
		for x in range(center.x - GameData.RAIN_RADIUS, center.x + GameData.RAIN_RADIUS + 1):
			var c := Vector2i(x, y)
			if grid.in_bounds(c) and BattleGrid.manhattan(c, center) <= GameData.RAIN_RADIUS:
				cells.append(c)
	return cells


## Step 18b: everyone an area action aimed at "center" shoots at: both sides, never the shooter; only enemies for an
## Eagle eye.
func area_targets(u: BattleUnit, center: Vector2i) -> Array:
	var cells := area_cells(center)
	var spares := u.data.knows("eagle_eye")
	return units.filter(func(o): return o != u and o.is_alive() and not o.cocooned and cells.has(o.cell) and (o.team != u.team or not spares))


## Step 18b: the enemies a "through" action (Bolt through) goes on to after "target", nearest first: those in line behind
## it, each within 2 tiles of the one before; a tree, a rock or one of their own side stops the bolt.
func behind(u: BattleUnit, target: BattleUnit, id: String) -> Array:
	var count := int(GameData.ACTIONS.get(id, {}).get("through", 0))
	if count <= 0:
		return []
	if u.data.knows("dug_in"):
		count += 1
	var way := target.cell - u.cell
	var line := grid.line_cells(target.cell, target.cell + way * 3)
	line.sort_custom(func(a, b): return Vector2(a - target.cell).length_squared() < Vector2(b - target.cell).length_squared())
	var found: Array = []
	var from := target.cell
	for c in line:
		if found.size() >= count or BattleGrid.manhattan(c, from) > 2 or not grid.in_bounds(c) or grid.solid(c):
			break
		var other := unit_at(c)
		if other == null:
			continue
		if other.team == u.team:
			break
		found.append(other)
		from = c
	return found


## Step 18b: the chance a bolt that went through "first" has on the one behind: those it has already gone through are not
## in its way.
func through_chance(u: BattleUnit, id: String, first: BattleUnit, next: BattleUnit) -> int:
	var line := grid.line_cells(u.cell, next.cell)
	var passed := ([first] + behind(u, first, id)).filter(func(o): return o != next and units.has(o) and line.has(o.cell))
	var chance := hit_chance(u, next, u.cell, NO_CELL, false, id)
	return clampi(chance + passed.size() * GameData.COVER_PENALTY, 5, 95) if chance > 0 else 0


## Whether it is the weapon's own blow, which may walk to its target first (strike_plan).
static func is_plain(id: String) -> bool:
	return bool(GameData.ACTIONS.get(id, {}).get("plain", false))


## Step 18d: whether it is the right hand's plain blow, the only one that walks to its target (a left hand's strikes from
## where they stand, like the special attacks).
func is_main_blow(u: BattleUnit, id: String) -> bool:
	return is_plain(id) and (u == null or u.data.hand_of(id) == "right_hand")


## Who an action can be used on now, from where they stand: an attack of the weapon's reach any enemy it reaches;
## one "adjacent" (Shield bash) or one "around" (Roundhouse) the enemies next to them.
func ability_targets(u: BattleUnit, id: String) -> Array:
	var was := u.data.hold(id)
	var found := _targets_of(u, id)
	match str(GameData.ACTIONS.get(id, {}).get("needs", "")):  # step 38b
		"held":
			found = found.filter(func(e): return mech.seized(e) and not e.data.is_object() and mech.haul_cell(u, e) != NO_CELL)
		"netted":  # step 38d
			found = found.filter(func(e): return e.netted and pull_cell(u, e) != NO_CELL)
		"seized":
			found = found.filter(func(e): return mech.seized(e) and not e.data.is_object())
		"noose":  # step 43d
			found = found.filter(func(e): return Taming.can_tame(u.data, e.data) and mech.noosable(e))
		"alone":  # step 43e
			found = found.filter(func(e): return mates_beside(e).is_empty() and not e.data.is_object())
		"on_ground":
			found = found.filter(func(e): return not e.data.can_fly() and not e.rooted)
		"armed":
			found = found.filter(func(e): return mech.armed(e))
		"in_line":  # step 46b
			found = found.filter(func(e): return e.cell.x == u.cell.x or e.cell.y == u.cell.y)
		"frightenable":
			found = found.filter(func(e): return not feels_no_fear(e))
		"by_water":  # step 41j
			found = found.filter(func(e): return mech.can_drown(e))
		"dry":
			found = found.filter(func(e): return not mech.by_water(e.cell) and not e.data.is_object())
		"singable":
			found = found.filter(func(e): return not feels_no_fear(e) and not e.rooted and not e.is_fleeing() and not e.data.is_object() and not mech.song_way(e).is_empty())
		"liftable":  # step 41i
			found = found.filter(func(e): return not mech.snatch_plan(u, e).is_empty())
		"my_walk":
			found = found.filter(func(e): return e.held_by == u and mech.walk_cell(u, e) != NO_CELL)
		"wounded":  # step 41i
			found = found.filter(func(e): return not e.data.is_object() and (e.bleed_turns > 0 or e.data.hp * 2 < e.data.max_hp))
		"far":  # step 43f
			found = found.filter(func(e): return BattleGrid.manhattan(e.cell, u.cell) >= GameData.FAR_CRY_FROM and not feels_no_fear(e))
		"leadable":
			found = found.filter(func(e): return not feels_no_fear(e) and not e.rooted and not e.is_fleeing() and not mech.astray_way(u, e).is_empty())
		"shaken":
			found = found.filter(func(e): return e.morale == GameData.Morale.SHAKEN and not e.frozen and not e.data.is_fearless())
		"below":
			found = found.filter(func(e): return BattleGrid.manhattan(e.cell, u.cell) >= 3)
		"armored":
			found = found.filter(func(e): return e.body_now() > 0)
		"two_marks":
			found = found.filter(func(e): return mech.both_bite(u) and mech.other_mark(u, e) != null)
		"blooded":  # step 38g
			found = found.filter(func(e): return e.orc_hit_round >= maxi(0, round_number - 1))
		"shielded":  # step 38f
			found = found.filter(func(e): return e.data.has_shield() and not e.shield_fouled)
		"my_hold":
			found = found.filter(func(e): return e.held_by == u)
		"my_drag":  # step 43c
			found = found.filter(func(e): return e.held_by == u and mech.drag_cell(u, e) != NO_CELL)
		"my_quarry":
			found = found.filter(func(e): return e == u.quarry and round_number <= u.quarry_until)
		"gap":  # step 43b
			found = found.filter(func(e): return not mech.gap_plan(u, e).is_empty())
		"shooter":
			found = found.filter(func(e): return bool(e.data.weapon()["ranged"]) or GameData.is_thrown(e.data.gear("left_hand")))
	if kind_of(id) != "ally":
		found = found.filter(func(e): return may_strike(u, e))  # step 18e
	u.data.hand = was
	return found


func _targets_of(u: BattleUnit, id: String) -> Array:
	var a: Dictionary = GameData.ACTIONS.get(id, {})
	match str(a.get("kind", "")):
		"ally":  # step 18e
			return units.filter(func(o): return o.team == u.team and o.is_alive() and not o.data.is_object() \
				and ((o != u and BattleGrid.manhattan(o.cell, u.cell) <= (mech.heel_tiles(u, o) if id == "call_to_heel" else int(a.get("range", 1)))) or (o == u and a.get("self", false))) \
				and (Flasks.wants_salts(self, o) if id == "break_the_salts" else u.pack().has(o) if id == "call_to_heel" else mech.hurt_animal(o) if id == "mends_the_paw" else mech.wants_silk(o) if id == "silk_bandage" else not mech.carry_plan(u, o).is_empty() if id == "carry_them_out" else mech.wants_nose(o) if id == "cold_nose" else not o.is_fleeing() if id == "watch_over" else not o.paced and not o.is_fleeing() if id == "set_the_pace" else mech.can_whip(o) if id == "whip_them_on" else mech.order_prey(o) != null if id == "bellowed_order" else GameData.kin_of(o.data.kit_id) == "undead" and o.gift_ap == 0 if id == "command_of_the_dead" else \
				GameData.kin_of(o.data.kit_id) == "undead" and can_trade(u, o) if id == "sworn_swap" else o.asleep or o.groggy if id == "shake_awake" else o.cocooned if id == "cut_free" else can_trade(u, o) if id == "trade_places" else can_drink(o) if id == "bitter_draught" else can_bind(o)))
		"attack":
			if str(a.get("reach", "weapon")) == "adjacent":
				return enemies_of(u).filter(func(e): return BattleGrid.manhattan(e.cell, u.cell) == 1)
			if str(a.get("reach", "weapon")) == "thrown":  # step 18g-2
				return enemies_of(u).filter(func(e): return e.is_alive() and BattleGrid.manhattan(e.cell, u.cell) <= GameData.NET_RANGE \
					and (BattleGrid.manhattan(e.cell, u.cell) <= 1 or grid.clear_line(u.cell, e.cell)) and (not fog or sees_unit(u, e)))
			if str(a.get("reach", "weapon")) == "charge":  # step 38e
				return enemies_of(u).filter(func(e): return e.is_alive() and (not fog or side_sees(u.team, e)) and not mech.run_path(u, e, mech.act_range(u, id), mech.rush_end(u)).is_empty())
			if str(a.get("reach", "weapon")) == "leap":  # step 38c: too far to bite, near enough to leap at
				return enemies_of(u).filter(func(e): return e.is_alive() and BattleGrid.manhattan(e.cell, u.cell) > 1 and (not fog or sees_unit(u, e)) \
					and not mech.leap_cells(u, e, mech.act_range(u, id), bool(a.get("in_line", false))).is_empty())
			if str(a.get("reach", "weapon")) == "sight":  # step 38a: whoever they see, whatever the weapon ("range": no farther)
				return enemies_of(u).filter(func(e): return e.is_alive() and not e.data.is_object() and e.called_by != u and sees_unit(u, e) \
					and BattleGrid.manhattan(e.cell, u.cell) <= (mech.act_range(u, id) if a.has("range") else 99))
			var only := int(a.get("range", 0))  # Point blank: at that distance only (step 18b: or a little farther)
			var most := only + int(u.data.act_mod(id, "range"))
			return enemies_of(u).filter(func(e): return e.is_alive() and reaches(u, e.cell, u.cell) \
				and (only == 0 or (BattleGrid.manhattan(e.cell, u.cell) >= only and BattleGrid.manhattan(e.cell, u.cell) <= most)))
		"area":  # step 18b: whoever can be the middle of it
			return enemies_of(u).filter(func(e): return e.is_alive() and in_range(u, e.cell, u.cell))
		"around":
			return enemies_of(u).filter(func(e): return BattleGrid.manhattan(e.cell, u.cell) == 1)
	return []


## Where a Shield bash pushes the target: one tile straight away from the basher, if that tile is on the board,
## open and empty; NO_CELL if it cannot go.
func push_cell(u: BattleUnit, target: BattleUnit) -> Vector2i:
	var dest := target.cell + (target.cell - u.cell).sign()  # (one tile, also from two tiles away)
	if not grid.is_walkable(dest) or unit_at(dest) != null:
		return NO_CELL
	return dest


## Why the action cannot be used now ("" = it can). An attack with no target in reach can still be picked (it
## waits for one, see _on_ability_requested); this says why it cannot strike from here.
func ability_block_reason(u: BattleUnit, id: String) -> String:
	if u == null or u.is_fleeing():
		return tr("Fleeing units don't obey.")
	if not GameData.ACTIONS.has(id) or not actions_of(u).has(id):
		if id == "war_cry":
			return tr("Needs the War Cry skill.")
		if GameData.SKILL_ACTIONS.has(id) and not u.data.has_skill(id):
			return tr("Needs the skill %s.") % GameData.skill_name(id)
		if GameData.SHIELD_ACTIONS.has(id):
			return tr("Needs a shield.")
		if u.data._hand_brings("right_hand", id) or u.data._hand_brings("left_hand", id):
			return tr("Needs the skill %s.") % GameData.skill_name(id)
		return tr("Not with what they hold.")
	var a: Dictionary = GameData.ACTIONS[id]
	# Step 19c: catching their breath is always open (it ends the turn), but once; the rest needs breath to spare.
	if u.resting:
		return tr("They caught their breath: the turn is over.")
	if id == GameData.REST_ACTION:
		return ""
	if u.is_exhausted():
		return tr("Exhausted: only Catch breath until some breath comes back.")
	if a.get("once", false) and u.spent.has(id):
		return tr("Already shouted this battle.") if id == "war_cry" else tr("Already used this battle.")
	if a.has("uses") and uses_left(u, id) == 0:  # step 18g-2
		return tr("No more of them this battle.")
	if id == "wind_rider" and not u.data.can_fly():
		return tr("Too heavy to fly.")
	if int(u.cooldowns.get(id, 0)) > 0:
		return tr("Ready again in %d turn(s).") % int(u.cooldowns[id])
	if id == "shield_wall" and u.shield_wall:
		return tr("The wall is already up.")
	if id == "lock_shields" and (not u.data.has_shield() or mech.lock_mates(u).is_empty()):
		return tr("No shield of the rank next to it to lock with.")  # step 38f
	if a["kind"] == "stance" and u.stance() == id:
		return tr("Already holding that stance.")
	if id == "heels_in_the_mud" and u.heels:  # step 18e
		return tr("Their heels are in the mud already.")
	if id == "lie_low" and hide_block_reason(u) != "":  # step 36a
		return hide_block_reason(u)
	if id == "shoot_from_behind" and mech.lads(u).is_empty():
		return tr("No goblin next to it to hide behind.")  # step 38h
	if u.brought_down and ["dive", "snatch_up"].has(id):
		return tr("Brought down by an arrow.")
	if u.startled and ["bronze_rain", "take_wing"].has(id):
		return tr("Cowering from a din.")  # step 41i
	if id == "sic" and not u.pack().any(func(o): return units.has(o)):  # step 43d
		return tr("None of their animals is loosed.")
	if id == "loose" and u.ap >= ability_ap(u, id) and ability_targets(u, id).all(func(e): return mech.shooters_at(u, e).is_empty()):
		return tr("No archer who could shoot.")
	if id == "two_at_once" and throws_left(u) < 2:
		return tr("Needs two axes to throw.")  # step 38g
	if a["kind"] == "area" and caller_of(u) != null:
		return tr("%s called them out: they can strike nobody else this turn.") % caller_of(u).data.display_name
	if u.ap < ability_ap(u, id):
		return tr("Not enough AP (needs %d).") % ability_ap(u, id)
	var no_ammo := action_ammo_reason(u, id)  # step 23h-2: a shot with the weapon needs its ammunition
	if no_ammo != "":
		return no_ammo
	var tiring := action_fatigue(u, id)
	if not can_afford(u, tiring):
		return tr("Too tired: %d fatigue needed, %d left.") % [tiring, u.fatigue_left()]
	if a.get("flask", false) and Flasks.block_reason(self, u, id) != "":
		return Flasks.block_reason(self, u, id)  # step 42c
	match str(a["kind"]):
		"attack", "around", "area":
			if ability_targets(u, id).is_empty():
				if id == "shoulder_a_gap" and not enemies_of(u).filter(func(e): return BattleGrid.manhattan(e.cell, u.cell) == 1).is_empty():
					return tr("No room at either end of their line.")  # step 43b
				if id == "drag_him_out":  # step 43c
					return tr("It holds nobody, or has no free ground behind it.")
				if id == "end_of_the_course":
					return tr("Only at somebody it has just run down or turned, in reach.")
				if id == "go_for_the_hand":
					return tr("No archer or thrower in reach.")
				if id == "cull_the_stray":  # step 43e
					return tr("Nobody in reach stands alone.")
				if id == "undermine":
					return tr("No enemy on foot near enough.")
				var why := {"far_cry": tr("Nobody far enough away to be frightened by it."), "lead_astray": tr("Nobody near enough who would follow it."),  # step 43f
					"the_third_cry": tr("Nobody near enough is shaken."), "stoop": tr("Nobody far enough below, with a free tile beside them."),
					"rip_the_straps": tr("Nobody in reach has any armor left."), "one_each": tr("It takes two enemies near enough, one for each, and both of them fit to bite."),
					"come_up_under": tr("Nobody near enough, with a free tile beside them.")}
				if why.has(id):
					return why[id]
				if id == "eat_the_blade":
					return tr("Nobody in reach holds a weapon that is not eaten already.")
				if id == "noose":  # step 43d
					var beasts := enemies_of(u).filter(func(e): return BattleGrid.manhattan(e.cell, u.cell) == 1 and Pets.tame_of(e.data.kit_id) != "")
					return tr("No beast that can be caught next to them.") if beasts.is_empty() else noose_reason(u, beasts[0])
				var near: bool = a["kind"] == "around" or str(a.get("reach", "weapon")) == "adjacent"
				return tr("No enemy next to them.") if near else tr("No enemy in reach.")
		"step":  # step 18e
			if pick_cells(u, id).is_empty():
				return tr("No free tile near enough for it.") if id == "unleash" or id == "unleash_second" else tr("Nothing to bring: a fallen enemy's weapon within %d tiles, and a handler with room for it.") % GameData.FETCH_TILES if id == "fetch" else tr("Nobody to run through that way.") if id == "trample" or id == "gouging_run" else tr("Staked to the ground.") if u.rooted and id == "slip_past" else tr("No free tile next to them.")
		"ally":
			if ability_targets(u, id).is_empty():
				return (tr("The animal is not next to them.") if mech.heel_tiles(u) == 1 else tr("The animal is more than %d tiles away.") % mech.heel_tiles(u)) if id == "call_to_heel" else tr("No animal of the company's next to them is hurt.") if id == "mends_the_paw" else tr("No friend next to it has a wound to wrap.") if id == "silk_bandage" else tr("Nobody next to it whom it could carry farther from the enemy.") if id == "carry_them_out" else tr("No friend next to it is tired or shaken.") if id == "cold_nose" else tr("No friend near enough to watch over.") if id == "watch_over" else tr("No goblin near enough.") if id == "whip_them_on" else tr("No orc near enough with somebody to strike.") if id == "bellowed_order" else tr("Nobody asleep next to them.") if id == "shake_awake" else tr("No friend in a cocoon next to them.") if id == "cut_free" \
					else tr("Nobody next to them has a wound to bind.") if id == "bind_the_wound" \
					else tr("No friend near enough to run beside.") if id == "set_the_pace" else tr("Nobody next to them is tired.") if id == "bitter_draught" else tr("Nobody next to them can trade places.")
		"shout":
			if id == "war_cry" and war_cry_targets(u).is_empty():
				return tr("No enemy near enough to frighten.")
			if id == "squeal" and mech.beasts_near(u).is_empty():  # step 43b
				return tr("No other beast near enough.")
			if id == "crack_the_whip" and mech.goblins_within(u, GameData.CRACK_RANGE).size() < 2:  # step 38h
				return tr("No goblin near enough.")
			if id == "net_them" and mech.spent_netters(u).is_empty():
				return tr("No netter without a net.")
			if id == "shiny_ones_first" and mech.shiniest(u) == null:
				return tr("No prey in sight.")
			if id == "earth_shaker" and mech.foes_within(u, 1).is_empty():  # step 38g
				return tr("No enemy next to them.")
			if id == "hunt_the_chief" and mech.chief_of(u) == null:
				return tr("No prey in sight.")
			if id == "raise_the_fallen" and mech.raisable(u).is_empty():
				return tr("No body near enough to raise.")  # step 38f
			if id == "wake_the_host" and mech.cells_round(u.cell, 1, 3).is_empty():
				return tr("No free tile next to them.")
			if (id == "grave_chill" and mech.foes_within(u, GameData.CHILL_RANGE).is_empty()) \
					or (id == "word_of_the_king" and not mech.foes_within(u, GameData.WORD_RANGE).any(func(o): return not feels_no_fear(o))):
				return tr("No enemy near enough to frighten.")
			if id == "spawn" and mech.cells_round(u.cell, 1, 2).is_empty():
				return tr("No free tile next to them.")  # step 38d
			if id == "call_the_hunt" and mech.hunt_prey(u) == null:
				return tr("No prey in sight.")  # step 38c
			if id == "dread_howl" and howl_targets(u).is_empty():
				return tr("No enemy near enough to frighten.")
			if id == "rally_scent" and mech.rally(u).is_empty():
				return tr("No ant near enough.")
			if id == "stroke_it_on" and (bridge == null or bridge.open_stumps().is_empty()):
				return tr("No stump to stroke.")  # step 46b
			if id == "clatter" and mech.flock_of(u).is_empty():
				return tr("No bronze bird near enough.")  # step 41i
		"guard":  # step 38b
			if id == "behind_you_lads" and mech.lads(u).is_empty():
				return tr("No goblin next to it to hide behind.")  # step 38h
			if id == "bone_banner" and mech.cells_round(u.cell, 1, 1).is_empty():
				return tr("No free tile next to them.")  # step 38g
			if id == "shield_the_brood" and (u.interposing or not mates_beside(u).any(func(o): return GameData.kin_of(o.data.kit_id) == "ants" or u.data.knows("any_friend_is_brood"))):
				return tr("On guard already.") if u.interposing else tr("No ant near enough.")
		"bag":  # step 23h-1
			if range(u.data.bag.size()).all(func(i): return u.data.bag_swap_block_reason(i, true) != ""):
				return tr("Nothing in the bag they can take out now: in a fight only weapons, shields and the usable item.")
	return ""


func can_use_ability(u: BattleUnit, id: String) -> bool:
	return ability_block_reason(u, id) == ""


## Step 23h-1: what the Bag window lists for "u": one entry per item of the bag, {"id", "lost", "slot", "worn" (what it
## would swap with), "reason" ("" = it can be taken out now)}.
func bag_entries(u: BattleUnit) -> Array:
	var list: Array = []
	for i in u.data.bag.size():
		var id := str(u.data.bag[i]["id"])
		var slot := GameData.item_slot(id)
		list.append({"id": id, "lost": u.data.bag_wear(i), "slot": slot, "worn": u.data.gear(slot),
			"reason": u.data.bag_swap_block_reason(i, true)})
	return list


## Step 23h-1: swaps the bag's item at "index" with what "u" holds (GameData.BAG_SWAP_AP and the action's fatigue). The
## stances that hang on what was in hand drop; the picked attack goes back to the plain blow if it left with the item.
func swap_from_bag(u: BattleUnit, index: int) -> bool:
	if not can_use_ability(u, GameData.BAG_ACTION) or u.data.bag_swap_block_reason(index, true) != "":
		return false
	tally(u, GameData.BAG_ACTION)
	var id := str(u.data.bag[index]["id"])
	var slot := GameData.item_slot(id)
	var old := u.data.gear(slot)
	u.ap -= ability_ap(u, GameData.BAG_ACTION)
	_spend_fatigue(u, action_fatigue(u, GameData.BAG_ACTION))
	u.data.swap_from_bag(index, true)
	if slot != "usable":
		u.clear_stances()
	if u.picked != "" and not u.data.action_ids().has(u.picked):
		u.picked = ""
	u.refresh_look()
	settle_fog()  # a closed helmet put on, or taken off
	hud.log_message((tr("%s takes %s out of the bag and puts %s away.") % [_name_bb(u), GameData.item_name(id), GameData.item_name(old)]) if old != "" \
		else tr("%s takes %s out of the bag.") % [_name_bb(u), GameData.item_name(id)])
	return true


## At the start of the unit's turn: each action waiting out its cooldown waits a turn less.
func count_down_cooldowns(u: BattleUnit) -> void:
	for id in u.cooldowns.keys():
		u.cooldowns[id] = int(u.cooldowns[id]) - 1
		if int(u.cooldowns[id]) <= 0:
			u.cooldowns.erase(id)


## Whom the War Cry frightens (step 18e: it turned on the enemy): those within WAR_CRY_RANGE tiles with a nerve to lose.
func war_cry_targets(u: BattleUnit) -> Array:
	return enemies_of(u).filter(func(o): return o.is_alive() and not feels_no_fear(o) \
		and BattleGrid.manhattan(o.cell, u.cell) <= GameData.WAR_CRY_RANGE)


## Step 38c: whom a Dread howl frightens: every enemy near with a nerve to lose.
func howl_targets(u: BattleUnit) -> Array:
	return enemies_of(u).filter(func(o): return o.is_alive() and not o.out_of_it() and not feels_no_fear(o) \
		and BattleGrid.manhattan(o.cell, u.cell) <= GameData.DREAD_HOWL_RANGE)


## Uses the action. "target": the enemy picked for an attack (it must be one of ability_targets). A plain blow is
## perform_attack; the rest pay their AP here and start their cooldown, or are spent for the battle. "cell": the tile an
## area action is aimed at (step 18b), in the weapon's range.
## Step 18h: how often each side used each action, or set off each passive skill, for the balance runs (the end's
## "ACTIONS:" line): "company" or "enemies" -> id -> count. Allies count with the company.
var _tally := {"company": {}, "enemies": {}}


## Counts one use of "id" (an action, or a passive skill's id when it acts) for u's side.
func tally(u: BattleUnit, id: String) -> void:
	var side: Dictionary = _tally["enemies" if u.team == GameData.TEAM_ENEMY else "company"]
	side[id] = int(side.get(id, 0)) + 1


## "company a=1,b=2 | enemies c=3": the tally, each side's ids sorted.
func tally_summary() -> String:
	var parts: Array = []
	for side in ["company", "enemies"]:
		var d: Dictionary = _tally[side]
		var keys := d.keys()
		keys.sort()
		parts.append("%s %s" % [side, ",".join(keys.map(func(k): return "%s=%d" % [k, d[k]]))])
	return " | ".join(parts)


func use_ability(u: BattleUnit, id: String, target: BattleUnit = null, cell := NO_CELL) -> void:
	if not can_use_ability(u, id):
		return
	if is_area(id):
		if cell == NO_CELL or not in_range(u, cell, u.cell):
			return
	elif kind_of(id) == "step":
		if not pick_cells(u, id).has(cell):
			return
	elif ability_needs_target(id) and not ability_targets(u, id).has(target):
		return
	tally(u, id)
	if is_main_blow(u, id):
		await perform_attack(u, target)
		return
	var a: Dictionary = GameData.ACTIONS[id]
	grid.clear_highlights()
	grid.set_hover(Vector2i(-1, -1), [])
	hud.set_tooltip("")
	var beat := _ai_turn and u == current and target != null  # an AI's action: the eye finds who strikes whom (17d)
	if beat:
		await _attack_beat(u, target)
	u.ap -= ability_ap(u, id)
	if a.get("flask", false):
		Flasks.spend(u)  # step 42c
	var cost := action_fatigue(u, id)
	_spend_fatigue(u, cost)  # step 19c
	var strikes: bool = ["attack", "around", "area"].has(str(a["kind"])) and not a.get("sure", false)
	if strikes:
		_begin_attack(u)  # step 18f
	if _shoots(id):  # step 23h-2
		var was_hand := u.data.hold(id)
		_spend_ammo(u, id)
		u.data.hand = was_hand
	if a.get("once", false) or a.has("uses"):
		u.spent.append(id)
	if a.has("cooldown"):
		if not u.made_do and u.data.knows("makes_do"):  # step 18g
			u.made_do = true
			hud.log_message(tr("%s makes do: %s is ready again at once.") % [_name_bb(u), GameData.action_name(id)])
		else:
			u.cooldowns[id] = action_cooldown(u, id)
	if a["kind"] == "stance":
		u.clear_stances()  # one stance at a time
	if not GameData.QUIET_ACTIONS.has(id):
		_break_cover(u)  # step 36a: anything else gives them away
		settle_fog()
		u.from_hiding = u.from_hiding and strikes  # step 36b: after a shout nobody is surprised
	if GameData.DIN_MAKERS.has(id):
		mech.din(u)  # step 41i
		if camp is BattleHut and u.is_company():
			(camp as BattleHut).heard(u)  # step 46c
	if a.has("motion") and not strikes and not ["trample", "gouging_run"].has(id):  # (those play it at each blow)
		u.play_anim(str(a["motion"]))  # step 38c: a howl, a scent (when the figure has the clip)
	match id:
		"shield_wall":
			u.set_shield_wall(true)
			_float_text(u, tr("Shield Wall!"), Color(0.7, 0.85, 1.0), 26.0)
			hud.log_message(tr("%s raises the shield and stands firm (+%d%% defense).") % [_name_bb(u), shield_wall_bonus(u)])
		"parry":
			u.parrying = true
			u.queue_redraw()
			_float_text(u, tr("Parry!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s raises the blade to parry (+%d%% defense against blows).") % [_name_bb(u), parry_bonus(u)])
		"spearwall":
			u.spearwall = true
			u.queue_redraw()
			_float_text(u, tr("Levelled spear!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s levels the spear: whoever steps into reach is struck first.") % _name_bb(u))
		"whirl":  # step 33b-2
			u.whirling = true
			u.whirl_struck = []
			u.queue_redraw()
			_float_text(u, tr("Whirl!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s sets the flail whirling: whoever steps next to them is struck.") % _name_bb(u))
		"hack_away":  # step 33b-2: two chops; the second at another enemy in reach if the first falls
			_float_text(u, tr("Hack away!"), Color(1.0, 0.82, 0.45), 26.0)
			hud.log_message(tr("%s uses %s.") % [_name_bb(u), "[color=#f0d070]%s[/color]" % GameData.action_name(id)])
			await _resolve_attack(u, target, false, 0, id)
			var next: BattleUnit = target if units.has(target) and target.is_alive() else null
			if next == null and u.is_alive():
				for e in enemies_of(u):
					if e.is_alive() and reaches(u, e.cell, u.cell):
						next = e
						break
			if next != null and u.is_alive():
				await _resolve_attack(u, next, false, 0, id)
		"stab_and_scurry":  # step 38h
			hud.log_message(tr("%s uses %s.") % [_name_bb(u), "[color=#f0d070]%s[/color]" % GameData.action_name(id)])
			await _resolve_attack(u, target, false, 0, id)
			if u.is_alive() and units.has(u):
				await mech.back_off(u, target)
		"shoot_from_behind":
			_float_text(u, tr("Shoots from behind!"), Color(1.0, 0.82, 0.45), 26.0)
			u.ducked = true
			await _resolve_attack(u, target, false, 0, id)
		"whip_them_on":
			mech.whip(u, target)
			hud.update_queue(current, turn_queue)
		"behind_you_lads":
			u.hiding = true
			_float_text(u, tr("Behind you, lads!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s gets behind the others: the first attack on it will land on one of them.") % _name_bb(u))
		"shiny_ones_first":
			_float_text(u, tr("Shiny ones first!"), Color(1.0, 0.85, 0.4), 26.0)
			mech.shiny_ones_first(u)
		"crack_the_whip":
			_float_text(u, tr("Crack!"), Color(1.0, 0.85, 0.4), 26.0)
			mech.crack_the_whip(u)
		"loose":
			_float_text(u, tr("Loose!"), Color(1.0, 0.85, 0.4), 26.0)
			await mech.loose(u, target)
		"net_them":
			_float_text(u, tr("Net them!"), Color(1.0, 0.85, 0.4), 26.0)
			mech.net_them(u)
		"throne_of_shields":
			u.throned = true
			u.refresh_pose()
			u.queue_redraw()
			_float_text(u, tr("Throne of shields!"), Color(0.7, 0.85, 1.0), 26.0)
			hud.log_message(tr("%s has the shields raised round it: +%d Defense, and +%d for the goblins beside it.") % [_name_bb(u), GameData.THRONE_DEFENSE, GameData.THRONE_MATES])
		"bring_me_its_head":
			_float_text(u, tr("Bring me its head!"), Color(1.0, 0.4, 0.3), 26.0)
			mech.bring_me_its_head(u, target)
		"the_kings_teeth":
			_float_text(u, tr("The King's Teeth!"), Color(1.0, 0.85, 0.4), 26.0)
			mech.the_kings_teeth(u)
		"two_at_once":  # step 38g
			_float_text(u, tr("Two at once!"), Color(1.0, 0.82, 0.45), 26.0)
			hud.log_message(tr("%s uses %s.") % [_name_bb(u), "[color=#f0d070]%s[/color]" % GameData.action_name(id)])
			var other := mech.second_mark(u, target)
			await _resolve_attack(u, target, false, 0, id)
			if other == null or not units.has(other) or not other.is_alive():
				other = target
			u.throws += 1
			if units.has(other) and other.is_alive() and u.is_alive():
				await _resolve_attack(u, other, false, 0, id)
		"blood_frenzy":
			u.frenzied = true
			u.queue_redraw()
			_float_text(u, tr("Blood frenzy!"), Color(1.0, 0.4, 0.3), 26.0)
			hud.log_message(tr("%s throws its guard away and howls for blood.") % _name_bb(u))
		"iron_advance":
			u.advancing = true
			_float_text(u, tr("Iron advance!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s puts its head down and walks through the blows.") % _name_bb(u))
		"bellowed_order":
			var prey := mech.order_prey(target)
			_float_text(u, tr("Strike!"), Color(1.0, 0.85, 0.4), 26.0)
			hud.log_message(tr("%s bellows, and %s strikes at once.") % [_name_bb(u), _name_bb(target)])
			await _blow_with(target, prey, "right_hand", true)
		"blood_oath":
			_float_text(u, tr("Blood oath!"), Color(1.0, 0.4, 0.3), 26.0)
			mech.blood_oath(u)
		"drive_them_forward":
			_float_text(u, tr("Forward!"), Color(1.0, 0.85, 0.4), 26.0)
			await mech.drive_them_forward(u)
		"hunt_the_chief":
			_float_text(u, tr("Hunt the chief!"), Color(1.0, 0.85, 0.4), 26.0)
			mech.hunt_the_chief(u)
		"gather_the_clans":
			_float_text(u, tr("Gather the clans!"), Color(1.0, 0.85, 0.4), 26.0)
			mech.gather_the_clans(u)
		"bone_banner":
			_float_text(u, tr("Bone banner!"), Color(1.0, 0.85, 0.4), 26.0)
			mech.plant_banner(u)
		"tear_it_down":
			mech.tear_down(u)
		"lie_low":  # step 36a
			var before := shown(u)
			var name := _name_bb(u)
			u.clear_stances()
			u.low = true
			refresh_fog()
			if u.team == GameData.TEAM_PLAYER:
				_float_text(u, tr("Lies low!"), Color(0.72, 0.86, 0.78), 26.0)
				hud.log_message(tr("%s lies low: seen only from %d tile(s) away.") % [name, hide_distance(u)])
			elif before:
				hud.log_message(tr("%s drops out of sight.") % name if not shown(u) else tr("%s lies low, but not out of sight.") % name)
		"earth_shaker":
			_float_text(u, tr("Earth-shaker!"), Color(1.0, 0.82, 0.45), 26.0)
			hud.log_message(tr("%s drives the blade into the ground, and the ground heaves.") % _name_bb(u))
			_shake_board()
			await mech.earth_shaker(u)
		"answering_steel":
			u.answering = true
			u.queue_redraw()
			_float_text(u, tr("Answering steel!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s waits behind the blade: a blow that misses will be answered.") % _name_bb(u))
		"war_cry":
			_float_text(u, tr("War Cry!"), Color(1.0, 0.85, 0.4), 26.0)
			hud.log_message(tr("%s lets out a [color=#f0d070]war cry[/color]!") % _name_bb(u))
			for o in war_cry_targets(u):  # step 18e: each enemy near holds its nerve, or loses a step
				var before: int = o.morale
				morale_check(o, GameData.WAR_CRY_BONUS)
				if o.morale == before:
					hud.log_message(tr("%s keeps their nerve.") % _name_bb(o))
		"sound_the_horn":
			_sound_the_horn(u)
			if camp is BattleHut and u.is_company():
				(camp as BattleHut).heard(u, true)  # step 46c
		"slip_past":
			u.moved = true
			_count_step(u)  # step 18f
			if u.wall_kept:
				u.set_shield_wall(false)
			hud.log_message(tr("%s slips past: nobody finds an opening.") % _name_bb(u))
			await u.move_along([cell], grid)
			u.settle(perch_height(cell))
			_spring_snare(u)  # step 18g-2
			if u == current:
				grid.set_active_cell(u.cell)
		"set_a_snare":  # step 18g-2
			grid.set_snare(cell, u.team)
			if u.data.knows("knows_the_ground"):
				mech.deep_snares[cell] = true  # step 38h
			_float_text(u, tr("Set a snare!"), Color(0.86, 0.78, 0.55), 26.0)
			hud.log_message(tr("%s sets a snare.") % _name_bb(u))
		"bitter_draught":
			var rest := mini(GameData.DRAUGHT_FATIGUE, target.fatigue)
			target.add_fatigue(-rest)
			_float_text(target, tr("Bitter draught!"), Color(0.7, 0.9, 0.55), 26.0)
			hud.log_message(tr("%s gives %s a bitter draught: %d fatigue back.") % [_name_bb(u), _name_bb(target), rest])
		"play_dead":
			u.playing_dead = true
			_float_text(u, tr("Plays dead!"), Color(0.85, 0.85, 0.85), 26.0)
			hud.log_message(tr("%s drops and lies still.") % _name_bb(u))
		"wind_rider":
			u.free_steps += GameData.WIND_TILES
			_float_text(u, tr("Wind rider!"), Color(0.75, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s catches the wind: %d more tiles this turn.") % [_name_bb(u), GameData.WIND_TILES])
		"trade_places":
			hud.log_message(tr("%s and %s trade places.") % [_name_bb(u), _name_bb(target)])
			await _swap(u, target)
		"call_them_out":
			mech.taunt(u, target)
			_float_text(u, tr("Come here!"), Color(1.0, 0.85, 0.4), 26.0)
			hud.log_message(tr("%s calls %s out: on their next turn they can strike nobody else.") % [_name_bb(u), _name_bb(target)])
		"heels_in_the_mud":
			u.heels = true
			_float_text(u, tr("Heels in the mud!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s digs in: nothing will move or slow them until their next turn.") % _name_bb(u))
		"bind_the_wound":
			var back := mini(rng.randi_range(GameData.BIND_HEALTH.x, GameData.BIND_HEALTH.y), target.data.max_hp - target.data.hp)
			target.data.hp += back
			target.bound = true
			var stanched := target.bleed_turns > 0  # step 23e-2: the bleeding stops
			target.bleed = 0
			target.bleed_turns = 0
			target.queue_redraw()
			_float_text(target, "+%d" % back, Color(0.6, 0.9, 0.55))
			hud.log_message(tr("%s binds %s's wound: %d Health back.") % [_name_bb(u), _name_bb(target), back] if target != u \
				else tr("%s binds their own wound: %d Health back.") % [_name_bb(u), back])
			if stanched:
				hud.log_message(tr("The bleeding stops."))
		"heap_of_bones":  # step 38f
			u.set_heaped(true)
			_float_text(u, tr("Heap of bones!"), Color(0.85, 0.85, 0.75), 26.0)
			hud.log_message(tr("%s falls into a heap of bones.") % _name_bb(u))
			u.resting = true  # the turn is over
			u.ap = 0
			u.free_steps = 0
		"lock_shields":
			for o in [u] + mech.lock_mates(u):
				o.locked = true
				o.refresh_pose()
				o.queue_redraw()
			_float_text(u, tr("Lock shields!"), Color(0.7, 0.85, 1.0), 26.0)
			hud.log_message(tr("%s and the rank lock shields.") % _name_bb(u))
		"none_shall_pass":
			u.barring = true
			u.bay_struck = []
			u.refresh_pose()
			u.queue_redraw()
			_float_text(u, tr("None shall pass!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s bars the way: whoever steps up to it goes no farther.") % _name_bb(u))
		"wrench_free":
			u.shield_fouled = false
			_float_text(u, tr("Wrenched free!"), Color(0.6, 0.9, 0.55), 26.0)
			hud.log_message(tr("%s wrenches the pilum out of the shield.") % _name_bb(u))
		"sworn_swap":
			hud.log_message(tr("%s and %s trade places.") % [_name_bb(u), _name_bb(target)])
			await _swap(u, target)
			u.set_shield_wall(true)
			_float_text(u, tr("Shield Wall!"), Color(0.7, 0.85, 1.0), 26.0)
		"champions_challenge":
			mech.taunt(u, target)
			_float_text(u, tr("Challenge!"), Color(1.0, 0.85, 0.4), 26.0)
			hud.log_message(tr("%s calls %s out: on their next turn they can strike nobody else.") % [_name_bb(u), _name_bb(target)])
		"raise_the_fallen":
			mech.raise_the_fallen(u)
		"command_of_the_dead":
			target.gift_ap += GameData.COMMAND_AP
			_float_text(target, tr("Commanded!"), Color(0.75, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s commands %s: %d more AP on its next turn.") % [_name_bb(u), _name_bb(target), GameData.COMMAND_AP])
		"grave_chill":
			_float_text(u, tr("Grave chill!"), Color(0.7, 0.88, 1.0), 26.0)
			hud.log_message(tr("A cold comes off %s that stiffens every hand near it.") % _name_bb(u))
			for o in mech.foes_within(u, GameData.CHILL_RANGE):
				mech.chill(o, GameData.CHILL_INITIATIVE, GameData.CHILL_HIT, 2)
		"wake_the_host":
			_float_text(u, tr("Wake the host!"), Color(0.75, 0.9, 1.0), 26.0)
			mech.wake_the_host(u)
		"word_of_the_king":
			_float_text(u, tr("Kneel!"), Color(0.75, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s speaks one word.") % _name_bb(u))
			for o in mech.foes_within(u, GameData.WORD_RANGE):
				if feels_no_fear(o) or rng.randi_range(1, 100) <= morale_chance(o, GameData.NERVE_BONUS):
					hud.log_message(tr("%s keeps their nerve.") % _name_bb(o))
					continue
				o.frozen = true
				_float_text(o, tr("Frozen!"), Color(0.7, 0.88, 1.0), 26.0)
				hud.log_message(tr("%s freezes with dread: they lose their next turn.") % _name_bb(o))
		"bay":  # step 43b
			mech.bay(u, target)
		"nose_down":
			mech.nose_down(u)
		"watch_over":
			u.watching = target
			u.watch_left = 2 if u.data.knows("the_whole_flock") else 1  # step 43c
			_float_text(u, tr("On watch!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s watches over %s: the first to strike them is bitten.") % [_name_bb(u), _name_bb(target)])
		"stand_him_off":
			mech.stand_off(u, target)
		"oil_the_blade":  # step 42c
			u.oiled = true
			_float_text(u, tr("Oiled!"), Color(0.6, 0.85, 0.4), 26.0)
			hud.log_message(tr("%s wipes the blade with adder oil: whoever it wounds now is poisoned.") % _name_bb(u))
		"throw_smoke":
			u.face_towards(grid.cell_to_world(cell))
			hud.log_message(tr("%s throws a smoke pot: a grey cloud rolls out of it.") % _name_bb(u))
			Flasks.smoke(self, cell)
		"throw_fire":
			u.face_towards(grid.cell_to_world(cell))
			hud.log_message(tr("%s throws a fire pot, and the ground goes up in flames.") % _name_bb(u))
			_shake_board()
			Flasks.fire(self, u, cell)
		"break_the_salts":
			Flasks.salts(self, target)
			_float_text(target, tr("Awake!"), Color(0.6, 0.9, 0.55), 26.0)
			hud.log_message(tr("%s breaks the salts under %s's nose: eyes wide open.") % [_name_bb(u), _name_bb(target)])
		"squeal":
			mech.squeal(u)
		"cold_nose":  # step 43c
			mech.cold_nose(u, target)
		"hold_at_bay":
			mech.hold_at_bay(u, target)
		"rake_the_line":
			_float_text(u, tr("Rakes the line!"), Color(1.0, 0.82, 0.45), 26.0)
			hud.log_message(tr("%s swings its tusks from side to side.") % _name_bb(u))
			for e in mech.line_of(u, target):
				if units.has(e) and e.is_alive() and u.is_alive():
					await _resolve_attack(u, e, false, 0, id)
		"out_of_the_air":
			u.swatting = true
			u.queue_redraw()
			_float_text(u, tr("Eyes up!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s crouches with its eyes on the sky: the first shot at it, or at a friend beside it, will not arrive.") % _name_bb(u))
		"charge", "run_down":  # step 38e
			_float_text(u, tr("Charge!"), Color(1.0, 0.82, 0.45), 26.0)
			hud.log_message(tr("%s charges at %s.") % [_name_bb(u), _name_bb(target)])
			await mech.charge_into(u, target, mech.act_range(u, id), id)
			if id == "run_down":
				mech.set_quarry(u, target)  # step 43c
		"trample", "gouging_run":
			_float_text(u, tr(str(a["name"])) + "!", Color(1.0, 0.82, 0.45), 26.0)
			hud.log_message(tr("%s uses %s.") % [_name_bb(u), "[color=#f0d070]%s[/color]" % GameData.action_name(id)])
			await mech.charge_through(u, mech.run_plans(u, id)[cell], id)
		"stand_at_bay":
			u.at_bay = true
			u.bay_struck = []
			u.queue_redraw()
			_float_text(u, tr("At bay!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s stands at bay: whoever steps next to it is gored first.") % _name_bb(u))
		"shake_it_off":
			_float_text(u, tr("Shakes it off!"), Color(0.85, 0.9, 1.0), 26.0)
			mech.shake_off(u)
		"come_up_under":  # step 43f
			await mech.come_up(u, target, mech.leap_cells(u, target, mech.act_range(u, id))[0])
			await _resolve_attack(u, target, false, 0, id)
		"go_to_ground":
			u.earthed = true
			u.refresh_pose()
			u.queue_redraw()
			_float_text(u, tr("Gone to ground!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s digs itself in to the ears: no shot will find it, and few blows.") % _name_bb(u))
		"far_cry":
			mech.far_cry(u, target)
		"lead_astray":
			await mech.lead_astray(u, target)
		"the_third_cry":
			mech.third_cry(u, target)
		"stoop":
			_float_text(u, tr("Stoop!"), Color(1.0, 0.82, 0.45), 26.0)
			hud.log_message(tr("%s falls out of the sky on %s.") % [_name_bb(u), _name_bb(target)])
			await mech.leap(u, mech.leap_cells(u, target, mech.act_range(u, id))[0])
			await _resolve_attack(u, target, false, 0, id)
			if u.is_alive() and units.has(u) and not u.is_fleeing():
				await mech.back_off(u, target)
		"drop_a_stone":
			await mech.drop_stone(u, target)
		"one_each":
			var other := mech.other_mark(u, target)
			_float_text(u, tr("One each!"), Color(1.0, 0.82, 0.45), 26.0)
			hud.log_message(tr("%s part: one for %s, one for %s.") % [_name_bb(u), _name_bb(target), _name_bb(other)])
			for e in [target, other]:
				if units.has(e) and e.is_alive() and u.is_alive() and units.has(u):
					await _resolve_attack(u, e, false, 0, id)
		"between_them":
			target.between = true
			target.between_more = target.between_more or u.data.knows("nowhere_to_look")
			_float_text(target, tr("Between them!"), Color(1.0, 0.85, 0.4), 26.0)
			hud.log_message(tr("%s has one of them on each side, and does not know where to look.") % _name_bb(target))
		"set_the_pace":
			target.paced = true
			_float_text(target, tr("Run!"), Color(0.6, 0.9, 0.55), 26.0)
			hud.log_message(tr("%s run at %s's side: their next steps will be light ones.") % [_name_bb(u), _name_bb(target)])
		"pounce", "over_their_heads":  # step 38d
			_float_text(u, tr("Pounce!"), Color(1.0, 0.82, 0.45), 26.0)
			hud.log_message(tr("%s leaps at %s.") % [_name_bb(u), _name_bb(target)])
			await mech.leap(u, mech.leap_cells(u, target, mech.act_range(u, id))[0])
			await _resolve_attack(u, target, false, 0, id)
		"reel_in":
			await mech.reel_in(u, target)
		"acid_spatter":
			_float_text(u, tr("Acid spatter!"), Color(0.75, 0.95, 0.4), 26.0)
			mech.acid_spatter(u, cell)
		"scuttle_back":
			await mech.scuttle(u, cell)
		"breathe_fire":  # step 46b
			_float_text(u, tr("Fire!"), Color(1.0, 0.62, 0.25), 26.0)
			hud.log_message(tr("%s breathes fire down the bridge.") % _name_bb(u))
			var tiles := bridge.breath_tiles(u, target) if bridge != null else [target.cell]
			for e in (bridge.in_breath(u, target) if bridge != null else [target]):
				if units.has(e) and e.is_alive() and u.is_alive():
					await _resolve_attack(u, e, false, 0, id)
			u.gathered = false
			mech.lay_ground(tiles, "fire", GameData.TEAM_ENEMY)
		"swallow_it_down":
			u.gathered = true
			u.queue_redraw()
			_float_text(u, tr("Swallows its fire!"), Color(1.0, 0.62, 0.25), 26.0)
			hud.log_message(tr("%s swallows its fire down: the next breath will be twice as long. Wound it before that!") % _name_bb(u))
		"call_by_name":
			_float_text(u, tr("I know you..."), Color(0.8, 0.85, 1.0), 26.0)
			hud.log_message(tr("%s says %s's name, and what they did, and where.") % [_name_bb(u), _name_bb(target)])
			morale_check(target, GameData.NERVE_BONUS)
		"all_at_one":
			target.named_until = round_number + 1
			_float_text(target, tr("All at one!"), Color(1.0, 0.5, 0.35), 26.0)
			hud.log_message(tr("%s looks at %s, and all the others look too.") % [_name_bb(u), _name_bb(target)])
		"laugh":
			_float_text(u, tr("Laughs!"), Color(1.0, 0.85, 0.4), 26.0)
			hud.log_message(tr("%s laughs, and the others shake off whatever ailed them.") % _name_bb(u))
			for o in units.filter(func(v): return BattleBridge.is_head(v)):
				o.ap_penalty = 0
				o.blinded = false
				o.opened = false
				o.netted = false
				o.rooted = false
				o.queue_redraw()
		"stroke_it_on":
			var open := bridge.open_stumps()
			open.sort_custom(func(x, y): return int(bridge.stumps[x]["grows"]) > int(bridge.stumps[y]["grows"]) or (int(bridge.stumps[x]["grows"]) == int(bridge.stumps[y]["grows"]) and x < y))
			hud.log_message(tr("%s strokes the stump with its burning finger.") % _name_bb(u))
			bridge.grow(open[0])
		"take_a_brand":
			u.brand = true
			u.queue_redraw()
			_float_text(u, tr("A brand!"), Color(1.0, 0.72, 0.35), 26.0)
			hud.log_message(tr("%s takes a burning brand in the off hand.") % _name_bb(u))
		"throw_at_the_hut":  # step 46c
			(camp as BattleHut).throw_at(u)
			if hud != null and not Game.debug_fast:
				await get_tree().create_timer(0.7).timeout
		"burn_the_stump":
			bridge.burn(bridge.stumps_beside(u.cell)[0], u)
		"through_the_water":  # step 41j
			await mech.swim(u, cell)
		"pull_to_the_water":
			await mech.walk_to_water(u, target)
		"song_over_the_water":
			await mech.song(u, target)
		"comb_the_water":
			mech.comb_water(u, target)
		"open_the_sluice":
			_float_text(u, tr("Opens the sluice!"), Color(0.6, 0.82, 0.95), 26.0)
			hud.log_message(tr("%s claps his hands, and the water comes up through the grass.") % _name_bb(u))
			mech.lay_ground(mech.sluice_cells(u), "flood", u.team)
		"bronze_rain":  # step 41i
			_float_text(u, tr("Bronze rain!"), Color(0.95, 0.75, 0.4), 26.0)
			mech.bronze_rain(u, cell)
		"take_wing":
			await mech.take_wing(u, cell)
		"foul_the_ground":
			_float_text(u, tr("Fouls the ground!"), Color(0.7, 0.8, 0.35), 26.0)
			hud.log_message(tr("%s fouls the ground all round it.") % _name_bb(u))
			mech.lay_ground(mech.foul_cells(u), "filth", u.team)
		"clatter":
			mech.clatter(u)
		"make_a_din":
			_float_text(u, tr("Clang! Clang!"), Color(0.75, 0.88, 1.0), 26.0)
			hud.log_message(tr("%s beats metal on metal with all their strength.") % _name_bb(u))
		"spawn":
			_float_text(u, tr("Spawn!"), Color(1.0, 0.85, 0.4), 26.0)
			mech.spawn(u)
		"silk_the_ground":
			mech.lay_ground(mech.silk_cells(u, cell), "web", u.team)
			_float_text(u, tr("Silk!"), Color(0.92, 0.93, 0.97), 26.0)
			hud.log_message(tr("%s covers the ground before her with web.") % _name_bb(u))
		"harry":  # step 38c
			_float_text(u, tr("Harry!"), Color(1.0, 0.82, 0.45), 26.0)
			await _resolve_attack(u, target, false, 0, id)
			if u.is_alive() and units.has(u) and not u.is_fleeing():
				await mech.back_off(u, target)
		"circle_the_prey":
			await mech.circle(u, cell)
		"lunge":
			_float_text(u, tr("Lunge!"), Color(1.0, 0.82, 0.45), 26.0)
			hud.log_message(tr("%s leaps at %s.") % [_name_bb(u), _name_bb(target)])
			await mech.leap(u, mech.leap_cells(u, target, mech.act_range(u, id), bool(a.get("in_line", false)))[0])
			await _resolve_attack(u, target, false, 0, id)
		"call_the_hunt":
			_float_text(u, tr("Call the hunt!"), Color(1.0, 0.85, 0.4), 26.0)
			await mech.call_the_hunt(u, mech.hunt_prey(u))
		"dread_howl":
			_float_text(u, tr("Dread howl!"), Color(1.0, 0.85, 0.4), 26.0)
			hud.log_message(tr("%s howls, and the blood runs cold.") % _name_bb(u))
			for o in howl_targets(u):
				var was: int = o.morale
				morale_check(o, GameData.NERVE_BONUS)
				if o.morale == was:
					hud.log_message(tr("%s keeps their nerve.") % _name_bb(o))
		"burrow":  # step 38b
			hud.log_message(tr("%s digs itself into the ground.") % _name_bb(u))
			await u.dig_in()
			mech.burrow(u)
			mech.check_holds()
			u.resting = true  # the turn is over
			u.ap = 0
			u.free_steps = 0
		"shield_the_brood":
			mech.stand_guard(u)
			_float_text(u, tr("Shields the brood!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s sets itself in front of the brood: the next blow at an ant beside it is its own.") % _name_bb(u))
		"rally_scent":
			_float_text(u, tr("Rally scent!"), Color(1.0, 0.85, 0.4), 26.0)
			mech.rally_scent(u)
		"call_the_brood":
			_float_text(u, tr("Call the brood!"), Color(1.0, 0.85, 0.4), 26.0)
			mech.call_the_brood(u)
		"mark_for_the_brood":
			target.brood_marked_until = round_number + 1
			_float_text(target, tr("Marked!"), Color(1.0, 0.75, 0.3), 26.0)
			hud.log_message(tr("%s marks %s for the brood: every ant goes for them.") % [_name_bb(u), _name_bb(target)])
		"unleash":  # step 43a
			await mech.unleash(u, cell)
		"unleash_second":  # step 43d
			await mech.unleash(u, cell, true)
		"noose":
			await mech.noose(u, target)
		"sic":
			mech.sic(u, target)
		"mends_the_paw":
			mech.mend_paw(u, target)
		"silk_bandage":  # step 43e
			mech.silk_bandage(u, target)
		"undermine":
			mech.undermine(u, target)
		"broadside":
			u.broadside = true
			_float_text(u, tr("Broadside!"), Color(0.85, 0.9, 1.0), 26.0)
			hud.log_message(tr("%s stands crosswise: shots at whoever is next to it are %d%% less sure.") % [_name_bb(u), GameData.BROADSIDE_LESS])
		"carry_them_out":
			await mech.carry_out(u, target)
		"two_hunters":
			_float_text(u, tr("Two hunters!"), Color(1.0, 0.82, 0.45), 26.0)
			await mech.two_hunters(u, target)
		"call_to_heel":
			mech.call_to_heel(u, target)
		"fetch":
			await mech.fetch(u, cell)
		"shake_awake":  # step 36d
			camp.shake(target)
			_float_text(target, tr("Up!"), Color(0.95, 0.76, 0.3), 26.0)
			hud.log_message(tr("%s shakes %s awake.") % [_name_bb(u), _name_bb(target)])
			hud.update_queue(current, turn_queue)
		"cut_free":  # step 38a
			mech.unwrap(target)
			_float_text(target, tr("Cut free!"), Color(0.6, 0.9, 0.55), 26.0)
			hud.log_message(tr("%s cuts %s out of the cocoon.") % [_name_bb(u), _name_bb(target)])
		"scatter_bones":
			mech.scatter_bones(u)
		"shield_bash":
			await _shield_bash(u, target)
		"catch_breath":
			await _catch_breath(u)
		_:
			_float_text(u, tr(str(a["name"])) + "!", Color(1.0, 0.82, 0.45), 26.0)
			hud.log_message(tr("%s uses %s.") % [_name_bb(u), "[color=#f0d070]%s[/color]" % GameData.action_name(id)])
			if a["kind"] == "around":
				u.begin_sweep(id)  # step 25e
				for e in ability_targets(u, id):
					if units.has(e) and e.is_alive() and u.is_alive() and BattleGrid.manhattan(e.cell, u.cell) == 1:
						if id == "whirl_of_steel":  # step 18d: one weapon, then the other
							await _blow_with(u, e, "right_hand", false, id)
							if units.has(e) and e.is_alive() and u.is_alive() and BattleGrid.manhattan(e.cell, u.cell) == 1:
								await _blow_with(u, e, "left_hand", false, id)
						else:
							await _resolve_attack(u, e, false, 0, id)
				u.end_sweep()
			elif a["kind"] == "area":
				for e in area_targets(u, cell):
					if units.has(e) and e.is_alive() and u.is_alive():
						await _resolve_attack(u, e, false, 0, id)
			else:
				var line := behind(u, target, id)  # step 18b: whom a bolt goes on to (known before anyone falls)
				var through := await _resolve_attack(u, target, false, 0, id)
				for e in line:
					if not through or not units.has(e) or not e.is_alive() or not u.is_alive():
						break
					hud.log_message(tr("The bolt goes on to %s.") % _name_bb(e))
					var gone := through_chance(u, id, target, e) - hit_chance(u, e, u.cell, NO_CELL, false, id)
					through = await _resolve_attack(u, e, false, gone, id)
				await _other_hand(u, target, id)  # step 18d
	if strikes:
		await _after_attack(u, cost)  # step 18f
	if _shoots(id) and u.data.hand_of(id) == "left_hand":
		_after_throw(u)  # step 23h-3
	if beat:
		for o in units:
			o.set_highlighted(o == _queue_hover)
	hud.refresh()
	await get_tree().create_timer(0.35).timeout


## The chance that one of the fallen is found alive (step 18f: better for who is Hard to bury).
func survive_chance(c: Combatant, outcome: int) -> float:
	return minf(1.0, float((GameData.BURY_CHANCE if c.has_skill("hard_to_bury") else GameData.SURVIVE_CHANCE)[outcome]) \
		+ (GameData.LEAVE_CHANCE if mech.not_left.has(c) else 0.0))  # step 43c: its animal would not leave them


## Step 18e: the war horn: every ally hears it (more Resolve until the blower's next turn), and who is shaken or fleeing rolls to
## come back a step.
func _sound_the_horn(u: BattleUnit) -> void:
	_float_text(u, tr("The horn!"), Color(1.0, 0.85, 0.4), 26.0)
	hud.log_message(tr("%s sounds the [color=#f0d070]war horn[/color]!") % _name_bb(u))
	for o in units:
		if o.team != u.team or not o.is_alive() or o.data.is_object():
			continue
		o.horn_by = u
		if o.morale == GameData.Morale.STEADY:
			continue
		if rng.randi_range(1, 100) <= horn_chance(o):
			note_practice(o, "resolve")
			_recover_step(o)
			_float_text(o, tr("Courage!"), Color(0.6, 0.9, 0.55), 26.0)
			hud.log_message("%s [color=#a0e090]%s[/color]" % [_name_bb(o), tr("is now %s.") % GameData.morale_name(o.morale, o.data.is_female()).to_lower()])


## Step 18e: the chance that the horn brings one of the shaken or fleeing back a step.
func horn_chance(o: BattleUnit) -> int:
	return clampi(o.data.current_resolve() + GameData.HORN_RESOLVE + morale_advantage(o.team) + voice_bonus(o), 5, 95)


## Step 18e: whether this unit still hears a horn (its blower on the field, and not yet at their next turn).
func hears_horn(o: BattleUnit) -> bool:
	return o.horn_by != null and is_instance_valid(o.horn_by) and units.has(o.horn_by) and o.horn_by.is_alive()


## Step 18c, 18e: two units change tiles, with no free attack on either.
func _swap(u: BattleUnit, other: BattleUnit) -> void:
	var there := other.cell
	var here := u.cell
	for o in [u, other]:
		o.moved = true
		if o.wall_kept:
			o.set_shield_wall(false)
	await other.move_along([here], grid)
	other.settle(perch_height(here))
	await u.move_along([there], grid)
	u.settle(perch_height(there))
	if u == current:
		grid.set_active_cell(u.cell)


## Catch breath (step 19c): each enemy next to them strikes first, a free attack, as if they had stepped away (the
## owner, 2026-12-11); then, standing, they get CATCH_BREATH_RECOVERY fatigue back and their turn ends.
func _catch_breath(u: BattleUnit) -> void:
	_float_text(u, tr("Catch breath!"), Color(0.95, 0.85, 0.55), 26.0)
	hud.log_message(tr("%s stops to catch their breath.") % _name_bb(u))
	_fatigue_tally(u.team)["breaths"] += 1
	for e in zoc_threats(u, u.cell):
		if not u.is_alive() or not units.has(u):
			break
		await free_attack(e, u)
	if u.is_alive() and units.has(u):
		if not u.salted and not u.cold_grip:  # step 18g; step 38f
			u.add_fatigue(-u.data.catch_breath_recovery())
	u.resting = true
	u.ap = 0
	u.free_steps = 0


## A Shield bash (step 12f): rolled like a melee blow; on a hit, SHIELD_BASH_DAMAGE whatever the armor, and the target
## is pushed one tile straight back if that tile is free (push_cell), out of the line it held.
func _shield_bash(u: BattleUnit, target: BattleUnit) -> void:
	var chance := hit_chance(u, target, u.cell, NO_CELL, false, "shield_bash")
	target.opened = false  # step 18c
	var roll := rng.randi_range(1, 100)
	note_practice(u, "melee_skill")  # step 22c
	_take_measure(u, target)  # step 18f
	target.feinted = true  # step 18g
	if roll > chance:
		note_practice(target, "melee_defense")
	else:
		u.landed_on = target
	_float_text(u, tr("Shield bash!"), Color(0.7, 0.85, 1.0), 26.0)
	await u.lunge(target.position, str(GameData.ACTIONS["shield_bash"].get("motion", "attack")))
	u.recover()
	if roll > chance:
		_float_text(target, tr("Miss!"), Color(0.85, 0.85, 0.85))
		hud.log_message(tr("%s swings the shield at %s and misses (%d%%, rolled %d).") % [_name_bb(u), _name_bb(target), chance, roll])
		await target.play_miss()
		_read(target)  # step 18c
		_run_ragged(target, u)  # step 18f
		await _answer(target, u)  # step 18b
		await _push_back(target, u)
		return
	var dmg := rng.randi_range(GameData.SHIELD_BASH_DAMAGE.x, GameData.SHIELD_BASH_DAMAGE.y)
	hud.log_message(tr("%s bashes %s with the shield (%d%%, rolled %d): [color=#ff8a70]%d damage[/color].") % [_name_bb(u), _name_bb(target), chance, roll, dmg])
	await _shield_wound(u, target, dmg)
	_role_on_hit(u, target, false, false)  # step 18f
	if not target.is_alive():
		return
	await _push(u, target)
	await _style_on_hit(u, target, "shield_bash", false)


## The wound of a shield's blow (a Shield bash; step 18c, the rim that follows a blow), whatever the armor: the deeds, the XP
## and the fall.
func _shield_wound(u: BattleUnit, target: BattleUnit, dmg: int) -> void:
	dmg = _propped(target, dmg)  # step 18g
	target.low = false  # step 36a
	settle_fog()
	var dealt := mini(dmg, target.data.hp)
	target.data.hp = maxi(0, target.data.hp - dmg)
	if dmg > 0 and target.bleeds():
		grid.add_blood(target.cell)
	_add_deed(u.data, "dealt", dealt)
	_add_deed(target.data, "taken", dealt)
	note_practice(target, "max_hp", dealt)
	if u.is_company():
		_add_xp(u.data, dealt * GameData.XP_PER_DAMAGE)
	_float_text(target, "-%d" % dmg, Color(1.0, 0.42, 0.35))
	if target.data.hp <= 0:
		_add_deed(u.data, "kills", 1)
		if u.is_company():
			_add_xp(u.data, GameData.XP_PER_KILL)
		_float_text(target, _killed_word(target), Color(1.0, 0.3, 0.25), 26.0)
		hud.log_message("%s [color=#ff8a70]%s[/color]" % [_name_bb(target), tr("is down!")])
		await _kill_unit(target, u, "blunt")
		return
	await target.play_hurt(false, true)  # step 27: a shield's blow throws back


func _shoot_arrow(from: BattleUnit, to: BattleUnit) -> void:
	var arrow := Sprite2D.new()
	# Step 23d: a weapon may fly something else (the spitting spider's venom).
	var missile := str(from.data.weapon().get("missile", ""))
	arrow.texture = PixelArt.spit_texture() if missile == "spit" else PixelArt.feather_texture() if missile == "feather" else PixelArt.arrow_texture()
	arrow.scale = Vector2(3, 3)
	var start := from.position + Vector2(0, -44)
	var finish := to.position + Vector2(0, -40)
	arrow.position = start
	arrow.rotation = (finish - start).angle()
	effects.add_child(arrow)
	var duration := clampf(start.distance_to(finish) / 900.0, 0.12, 0.45)
	var t := create_tween()
	t.tween_property(arrow, "position", finish, duration)
	await t.finished
	arrow.queue_free()


## Text that rises and fades over the unit. "drop" lowers the starting point
## (so it doesn't overlap the damage number).
func _float_text(target: BattleUnit, text: String, color: Color, drop := 0.0) -> void:
	if not shown(target) or effects == null:
		return  # step 34a: nothing floats over someone out of sight
	var l := Label.new()
	l.text = text
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR  # text smoothed, as in the interface (UIStyle.smooth_text)
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.05, 0.03, 0.03))
	l.add_theme_constant_override("outline_size", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(240, 30)
	l.position = target.position + Vector2(-120, -128 + drop)
	# Step 34-0: as big on screen when the whole board shows at half size (grown from its foot, over the head).
	l.pivot_offset = Vector2(120, 128 - drop)
	l.scale = Vector2.ONE / zoom
	effects.add_child(l)
	var t := l.create_tween().set_parallel(true)
	t.tween_property(l, "position:y", l.position.y - 30.0, 0.9)
	t.tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.4)
	t.chain().tween_callback(l.queue_free)


## Rolls what is left of the enemies' gear (weapons, armor, helmets, shields, leggings, boots and accessories).
func _roll_item_loot() -> Array:
	var items: Array = []
	for e in _enemy_roster:
		var enemy: Combatant = e
		for slot in ITEM_DROP_CHANCE:
			var id := enemy.gear(slot)
			if slot == "right_hand" and mech.fetched.has(enemy):
				continue  # step 43a: a dog brought it already
			if GameData.is_natural(id) or GameData.is_basic(id):
				continue  # beasts' fangs and the trousers and boots everyone is born in are not loot
			if GameData.is_unique(id):  # step 23c: a named piece is always left behind
				items.append(id)
				continue
			if id != "" and rng.randf() < float(ITEM_DROP_CHANCE[slot]) * (2.0 if _picked_over.has(enemy) else 1.0):  # step 18g
				items.append(id)
	return items


func _add_xp(c: Combatant, amount: int) -> void:
	_xp[c] = int(_xp.get(c, 0)) + amount


## Step 22a: one deed of each company member who has done it this battle, by name ({"Ada": 2}).
func _company_deeds(key: String) -> Dictionary:
	var out := {}
	for c in _deeds:
		if c is Combatant and Game.company.has(c) and int(_deeds[c].get(key, 0)) > 0:
			out[c.display_name] = int(_deeds[c][key])
	return out


func _add_deed(c: Combatant, key: String, amount: int) -> void:
	if not _deeds.has(c):
		_deeds[c] = {"dealt": 0, "kills": 0, "taken": 0}
	_deeds[c][key] += amount


## Step 22c: one of the company did something that practises a stat (GameData.PRACTICE_WORTH), "times" times. Added to
## their sheet when the battle ends, if they live (_check_battle_end).
func note_practice(u: BattleUnit, stat: String, times := 1) -> void:
	if not u.is_company() or times <= 0:
		return
	if not _practice.has(u.data):
		_practice[u.data] = {}
	_practice[u.data][stat] = int(_practice[u.data].get(stat, 0)) + times


## Step 22c: does "u", whose turn it is, act before at least half of the enemies still fighting?
func ahead_of_most(u: BattleUnit) -> bool:
	var foes := enemies_of(u).filter(func(e): return not e.data.is_object() and not e.is_fleeing())
	var waiting := foes.filter(func(e): return turn_queue.has(e) and not e.has_waited)
	return not foes.is_empty() and waiting.size() * 2 >= foes.size()


## Step 22c, for the balance runs: the practice the company gathered, an average fighter's points in each stat.
func practice_summary() -> String:
	var parts: Array = []
	for entry in GameData.LEVEL_UP_STATS:
		var total := 0.0
		for c in _practice:
			total += minf(GameData.PRACTICE_BATTLE_CAP, int(_practice[c].get(entry[0], 0)) * float(GameData.PRACTICE_WORTH[entry[0]]))
		parts.append("%s=%.1f" % [entry[0], total / maxf(1.0, _practice.size())])
	return " ".join(parts)


## What "c" did this battle: {"dealt", "kills", "taken"} (zeros if nothing).
func deeds_of(c: Combatant) -> Dictionary:
	return _deeds.get(c, {"dealt": 0, "kills": 0, "taken": 0})


## A blow of "dmg" is heavy for "target": it takes HEAVY_BLOW_SHARE or more of its full health.
func is_heavy_blow(target: BattleUnit, dmg: int) -> bool:
	return float(dmg) >= HEAVY_BLOW_SHARE * float(target.data.max_hp)


## A short shake of the whole board (a heavy blow); it always comes back to where the camera holds it.
func _shake_board() -> void:
	var t := create_tween()
	var set_shake := func(v: Vector2) -> void:
		shake_offset = v
		_apply_camera()
	var from := Vector2.ZERO
	for offset in [Vector2(6, -3), Vector2(-5, 3), Vector2(3, -2), Vector2(-2, 1), Vector2.ZERO]:
		t.tween_method(set_shake, from, offset, 0.035 if offset != Vector2.ZERO else 0.04)
		from = offset


## A name in the log: in its side's colour, and a link ("unit:<id>") that lights the unit up when hovered.
func _name_bb(u: BattleUnit) -> String:
	var color := "#ff9a7a"
	if u.team == GameData.TEAM_PLAYER:
		color = ALLY_COLOR if u.ally else "#8fc0ff"
	if u.vip:
		color = VIP_COLOR
	if not shown(u):  # step 34a: out of sight, no name
		return BattleHUD.UNSEEN_MARK + "[color=%s]%s[/color]" % [color, tr("someone unseen")]
	return "[url=unit:%d][color=%s]%s[/color][/url]" % [u.get_instance_id(), color, u.data.display_name]


# ------------------------------------------------------------------ end of battle

func _count_team(team: int) -> int:
	var n := 0
	for u in units:
		if u.team == team:
			n += 1
	return n


## How many of the company's own are still fighting (alive, on the field and not fleeing); its allies
## do not count: without the company, the battle is over.
func company_fighting() -> int:
	var n := 0
	for u in units:
		if u.is_company() and (bout != null or not u.is_animal()) and u.is_alive() and not u.is_fleeing() and not u.cocooned:  # step 38a: all in cocoons, the fight is lost (step 43a: nor do animals hold a field)
			n += 1
	return n


## How many allies are still fighting.
func allies_fighting() -> int:
	return fighting_count(GameData.TEAM_PLAYER) - company_fighting() - units.filter(func(u): return u.is_animal() and u.is_alive() and not u.is_fleeing()).size()  # (step 43a)


func is_over() -> bool:
	return state == State.ENDED or _retreating \
		or company_fighting() == 0 or (fighting_count(GameData.TEAM_ENEMY) == 0 and (bridge == null or not bridge.lives()))


## How the battle ends, once it is over (is_over): a victory when the company still has someone
## fighting; else a retreat while any of its own is alive (fled or still on the field), or while allies
## still fight (they carry the fallen off the field); else a defeat.
func end_outcome() -> int:
	if not _retreating and company_fighting() > 0:
		return GameData.Outcome.VICTORY
	if _player_roster.any(func(c): return c.hp > 0) or (not _retreating and allies_fighting() > 0):
		return GameData.Outcome.RETREAT
	return GameData.Outcome.DEFEAT


## Classes of the enemies that get out alive (still on the field or fled): the warband carries on with them.
func _enemies_left() -> Array:
	var left: Array = []
	for u in units + _escaped:
		if u.team == GameData.TEAM_ENEMY and u.is_alive() and not u.summoned:  # (step 38a: the summoned stay behind)
			left.append(u.data.kit_id)
	return left


## Step 43a: what becomes of the company's animals once the battle is over: [{"owner", "pet", "fate"}], the fate "fell", "lost" (left on a field the
## company fled), "orphan" (its handler is dead) or "" (at its handler's side again).
var _animals: Array = []


func animals_after() -> Array:
	var out: Array = []
	for c in _player_roster:
		for pet in c.animals():
			var fate := ""
			var owner: BattleUnit = null
			for u in numbered:
				if is_instance_valid(u) and u.data == c:
					owner = u
			var beast: BattleUnit = null if owner == null else owner.pet_unit if pet == c.pet else owner.pet_unit2
			var on_leash: bool = owner == null or owner.on_leash().has(pet) or beast == null
			if pet.hp <= 0:
				fate = "fell"
			elif _outcome == GameData.Outcome.DEFEAT:
				fate = "lost"
			elif _outcome == GameData.Outcome.RETREAT and not on_leash and not _escaped.has(beast) and (c.hp <= 0 or BattleGrid.manhattan(beast.cell, owner.cell) > 1):
				fate = "lost"
			elif c.hp <= 0:
				fate = "orphan"
			out.append({"owner": c, "pet": pet, "fate": fate})
	return out


## Step 43d: whether the noosed beast comes home: always from a won field, from a lost one only with whoever caught it.
func _keeps_caught() -> bool:
	return caught != null and (_outcome == GameData.Outcome.VICTORY or (_outcome == GameData.Outcome.RETREAT and caught_by.hp > 0))


func _check_battle_end() -> bool:
	if state == State.ENDED:
		return true
	var players := company_fighting()
	var enemies := fighting_count(GameData.TEAM_ENEMY)
	if enemies == 0 and bridge != null and bridge.lives():
		enemies = 1  # step 46b: a stump that will be a head again
	if not _retreating and players > 0 and enemies > 0:
		return false

	state = State.ENDED
	if current != null:
		current.set_active(false)
	grid.clear_highlights()
	_refresh_overlay()
	grid.set_hover(Vector2i(-1, -1), [])
	var survivors := _player_roster.filter(func(c): return c.hp > 0).size()
	_outcome = end_outcome()
	_keep_wear()  # step 20a-1
	_give_back_thrown()  # step 23h-3
	_covered_by_allies = _outcome == GameData.Outcome.RETREAT and survivors == 0
	if bout != null:
		_end_bout()  # step 42f
		return true

	# The fallen may have survived, wounded (the chance depends on who held the field).
	var fates: Array = []
	var dead := 0
	for c in _player_roster:
		var merc: Combatant = c
		if merc.hp > 0:
			continue
		if rng.randf() < survive_chance(merc, _outcome):
			merc.hp = 1
			_injured.append(merc.display_name)
			var scar := merc.random_scar(rng) if rng.randf() < GameData.LASTING_FOR_RESCUED else ""
			if scar != "" and merc.add_scar(scar):  # step 20d: scarred for good, in place of a passing injury
				merc.change_mood(GameData.LASTING_MOOD)
				fates.append(tr("%s survived, scarred for good: %s") % [merc.display_name, Combatant.scar_text(scar)])
			else:
				var injury := merc.add_random_injury(rng)
				fates.append(tr("%s survived: %s") % [merc.display_name, Combatant.injury_name(injury)])
		else:
			dead += 1
			fates.append(tr("%s died") % merc.display_name)
	for c in _hurt_in_battle:  # step 20c: injured in the fight, still standing (or rescued)
		var merc: Combatant = c
		if merc.hp > 0:
			fates.append(tr("%s was injured: %s") % [merc.display_name, ", ".join(_hurt_in_battle[c].map(func(id): return Combatant.injury_name(id)))])
	for c in _scarred_in_battle:  # step 20d
		var merc: Combatant = c
		if merc.hp > 0:
			fates.append(tr("%s was scarred for good: %s") % [merc.display_name, Combatant.scar_text(_scarred_in_battle[c])])

	_animals = animals_after()  # step 43a
	for a in _animals:
		if a["fate"] == "fell":
			fates.append(tr("%s died") % a["pet"].display_name)
		elif a["fate"] == "lost":
			fates.append(tr("%s was left behind") % a["pet"].display_name)
	for c in _player_roster:
		c.at_heel = false
		c.second_at_heel = false

	var body := ""
	var title := ""
	match _outcome:
		GameData.Outcome.VICTORY:
			title = tr("Victory!")
			body = tr("The company won in %d rounds (%d of %d standing).") % [round_number, players, _player_start]
			if _escaped.any(func(u): return u.team == GameData.TEAM_ENEMY) or enemies < _count_team(GameData.TEAM_ENEMY):
				body += "\n" + tr("The remaining enemies fled.")
		GameData.Outcome.RETREAT:
			title = tr("In retreat")
			if _retreating:
				body = tr("The company retreated in round %d.") % round_number
			elif _covered_by_allies:
				body = tr("The company fell in round %d, but its allies held long enough to carry the fallen off the field.") % round_number
			else:
				body = tr("The company broke and fled in round %d.") % round_number
		_:
			title = tr("Defeat")
			body = tr("The company was defeated in round %d.\nThe raiders keep your gold...") % round_number if int(Game.pending_battle.get("stayed", 0)) <= 0 \
				else tr("Everybody who went out fell, in round %d.\nThose who guarded the camp carry on without them.") % round_number  # step 44d

	if bridge != null:  # step 46c: the night has its own words
		var words := bridge.farewell(_outcome == GameData.Outcome.VICTORY)
		title = words["title"]
		body += "\n" + words["body"]
	# Each man's deeds, and his XP: damage and kills always count; those on the field in a victory get the
	# bonus; nobody gains anything in a defeat, and the dead gain nothing.
	var rows: Array = []
	var after := ""
	var promoted: Array = []
	for c in _player_roster:
		var data: Combatant = c
		var deeds := deeds_of(data)
		var xp_text := "—"
		if _outcome != GameData.Outcome.DEFEAT and data.hp > 0:
			if _outcome == GameData.Outcome.VICTORY and units.any(func(u): return u.data == data):
				_add_xp(data, GameData.XP_VICTORY)
			data.add_practice(_practice.get(data, {}))  # step 22c: before the XP, so a level up counts this battle
			var gained: int = _xp.get(data, 0)
			var levels := data.gain_xp(gained, rng)
			xp_text = "+%d" % data.xp_with_bonus(gained)
			if levels > 0:
				xp_text += " ▲"
				_promoted.append(data.display_name)
				promoted.append([data, tr("%s (level %d)") % [data.display_name, data.level]])
		rows.append([data.display_name, deeds["dealt"], deeds["kills"], deeds["taken"], xp_text, data.hp > 0])
	for u in numbered:  # step 43a: the animals that were loosed
		if is_instance_valid(u) and u.is_animal():
			var deeds := deeds_of(u.data)
			var pet_xp := "—"
			if _outcome != GameData.Outcome.DEFEAT and u.data.hp > 0:  # step 43c: it grows as the people do
				if _outcome == GameData.Outcome.VICTORY and not u.is_fleeing():
					_add_xp(u.data, GameData.XP_VICTORY)
				var its: int = roundi(int(_xp.get(u.data, 0)) * (GameData.HAND_RAISED_XP if u.handler.data.has_skill("raised_by_hand") else 1.0))  # step 43d
				pet_xp = "+%d" % its
				if u.data.gain_xp(its, rng) > 0:
					pet_xp += " ▲"
					promoted.append([u.data, tr("%s (level %d)") % [u.data.display_name, u.data.level]])
			rows.append([u.data.display_name, deeds["dealt"], deeds["kills"], deeds["taken"], pet_xp, u.data.hp > 0])
	if not promoted.is_empty():
		after += Players.level_ups_text(promoted)  # step 40a: by player
	if not fates.is_empty():
		after += ("\n\n" if after != "" else "") + tr("Fallen: %s") % ", ".join(fates)
	# The rest goes under the table.
	var intro := body
	body = ""
	if allies_count() > 0:
		body += "\n\n" + tr("Allies: %d of %d came through.") % [allies_standing(), allies_count()]
	var vip := vip_unit_any()
	if _vip_fallen and vip != null and vip.data.is_object():
		body += "\n\n" + tr("The wagon was broken open: the cargo is lost, and the contract with it.")
	elif _vip_fallen:
		body += "\n" + tr("The one you were hired to protect fell: the contract is lost.")
	elif vip != null and vip.data.is_object() and _outcome != GameData.Outcome.VICTORY:
		body += "\n\n" + tr("The wagon is left behind: the cargo is lost, and the contract with it.")
	if campaign and bridge != null:
		pass  # step 46d: what it leaves is told on the map
	elif campaign and _outcome == GameData.Outcome.VICTORY:
		_loot_items = _roll_item_loot()
		body += "\n\n" + tr("Loot: %d gold") % int(Game.pending_battle.get("loot", 0))
		if not (Game.pending_battle.get("valuables", {}) as Dictionary).is_empty():  # step 32f
			body += "\n" + tr("Valuables: %s") % Goods.haul_text(Game.pending_battle["valuables"])
		if not _loot_items.is_empty():
			var names: Array = _loot_items.map(func(id): return GameData.item_name(id))
			body += "\n" + tr("Items: %s") % ", ".join(names)
	elif _outcome == GameData.Outcome.RETREAT:
		body += "\n\n" + tr("No loot this time.")
	if caught != null:  # step 43d
		body += "\n" + (tr("Caught alive: %s, for the cage.") if _keeps_caught() else tr("%s broke loose again: nobody was left to hold it.")) % caught.display_name
	if campaign and _bounty > 0 and _outcome != GameData.Outcome.DEFEAT:
		body += "\n" + tr("Paid by the head: %d gold") % _bounty  # step 18g

	_note_print()  # step 40c: with the dead, the hurt and the XP
	if record != null and replay == null and not autoplay and DisplayServer.get_name() != "headless" and Game.screenshot_path == "":
		record.write(BattleRecord.LAST_PATH)
	hud.refresh()  # the sheet on the side shows the new level
	after = (after + body).strip_edges()
	hud.show_end(title, _outcome == GameData.Outcome.VICTORY, intro, tr("Back to the waiting screen") if link != null and not link.hosting else tr("Back to map") if campaign else tr("New battle"),
		rows, after)
	var fled_enemies := _escaped.filter(func(u): return u.team == GameData.TEAM_ENEMY).size()
	print("RESULT: %s | rounds=%d | players_alive=%d | enemies_alive=%d | enemies_fled=%d | injured=%d | dead=%d | allies=%d/%d" % [
		["VICTORY", "RETREAT", "DEFEAT"][_outcome], round_number, survivors, _enemies_left().size(),
		fled_enemies + enemies_fleeing_on_field(), _injured.size(), dead, allies_standing(), allies_count()])
	print("FATIGUE: %s" % fatigue_summary())
	print("PRACTICE: %s" % practice_summary())
	print("ACTIONS: %s" % tally_summary())
	if campaign and autoplay and replay == null:
		get_tree().create_timer(1.0).timeout.connect(_on_restart_requested)
	elif Game.quit_on_end and not Game.debug_seeds.is_empty():
		Game.debug_seed = Game.debug_seeds.pop_front()  # step 36f: the next one
		print("SEED: %d" % Game.debug_seed)
		get_tree().reload_current_scene.call_deferred()
	elif Game.quit_on_end:
		get_tree().create_timer(0.5, true, false, true).timeout.connect(get_tree().quit)
	return true


## Step 42f: the end of a bout: whoever fell gets up with 1 Health; the deeds' XP, and the victory's for a win; the wager is the campaign's (Pit.finish).
func _end_bout() -> void:
	var won := _outcome == GameData.Outcome.VICTORY
	var ours: BattleUnit = null
	var foe: BattleUnit = null
	for u in numbered:
		if is_instance_valid(u) and u.team == GameData.TEAM_ENEMY and foe == null:
			foe = u
		elif is_instance_valid(u) and u.is_company() and u.is_animal() == (bout.animal > 0):
			ours = u
	var fell := foe if won else ours
	var how := tr("%s gives up the bout in round %d.") if _retreating else tr("%s is down in round %d, and gets up again with a sore head.") if fell.data.hp <= 0 \
		else tr("%s has had enough in round %d, and climbs out of the ring.")
	for u in [ours, foe]:
		u.data.hp = maxi(1, u.data.hp)
	for c in _player_roster:
		c.at_heel = false
		c.second_at_heel = false
	if won:
		_add_xp(ours.data, GameData.XP_VICTORY)
	ours.data.add_practice(_practice.get(ours.data, {}))
	var rows: Array = []
	var after := ""
	for u in [ours, foe]:
		var deeds := deeds_of(u.data)
		var xp_text := "—"
		if u == ours:
			var gained := int(_xp.get(u.data, 0))
			if u.is_animal() and u.handler.data.has_skill("raised_by_hand"):
				gained = roundi(gained * GameData.HAND_RAISED_XP)
			xp_text = "+%d" % (gained if u.is_animal() else u.data.xp_with_bonus(gained))
			if u.data.gain_xp(gained, rng) > 0:
				xp_text += " ▲"
				_promoted.append(u.data.display_name)
				after = Players.level_ups_text([[u.data, tr("%s (level %d)") % [u.data.display_name, u.data.level]]])
		rows.append([u.data.display_name, deeds["dealt"], 0, deeds["taken"], xp_text, u != fell])  # (nobody is killed)
	var what: Dictionary = Game.pending_battle["bout"]
	after = ((tr("The wager: %d gold won, and the %d staked come back.") % [int(what.get("prize", 0)), int(what.get("stake", 0))] if won \
		else tr("The wager of %d gold is lost.") % int(what.get("stake", 0))) + "\n\n" + after).strip_edges()
	_note_print()
	if record != null and replay == null and not autoplay and DisplayServer.get_name() != "headless" and Game.screenshot_path == "":
		record.write(BattleRecord.LAST_PATH)
	hud.refresh()
	hud.show_end(tr("The bout is won!") if won else tr("The bout is lost"), won, how % [fell.data.display_name, round_number],
		tr("Back to the waiting screen") if link != null and not link.hosting else tr("Back to the pit"), rows, after)
	print("RESULT: %s | bout | rounds=%d" % ["VICTORY" if won else "DEFEAT", round_number])
	if autoplay and replay == null and not debug_stay:
		get_tree().create_timer(1.0).timeout.connect(_on_restart_requested)


## Tests and tools/pit_sim.tscn: a bout played by itself stays open at its end.
var debug_stay := false


## Allies who came through the fight alive (still on the field or fled).
func allies_standing() -> int:
	return _ally_roster.filter(func(c): return c.hp > 0 and not c.is_object()).size()


## Allies who fight (a cargo's wagon is not one).
func allies_count() -> int:
	return _ally_roster.filter(func(c): return not c.is_object()).size()


func enemies_fleeing_on_field() -> int:
	return units.filter(func(u): return u.team == GameData.TEAM_ENEMY and u.is_fleeing()).size()


## Takes back the picked action (step 17a): the turn goes on as before, with no action picked.
func _cancel_aiming() -> void:
	if current != null:
		current.picked = ""
	if not my_turn():
		return
	hud.set_player_controls(true, _can_wait(current))
	_refresh_player_view()


## The chance an action gives against a target, from where they stand: the blow's, with the action's "hit" (and its
## way past a shield).
func ability_chance(u: BattleUnit, id: String, target: BattleUnit) -> int:
	return hit_chance(u, target, u.cell, NO_CELL, false, id)
