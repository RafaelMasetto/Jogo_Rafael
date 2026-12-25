class_name BattleUnit
extends Node2D
## A combatant on the field: visuals, animations and position on the grid.
## The rules (hits, damage, turns) live in battle.gd; this is just the "body".

var data: Combatant
var team := 0
## On the company's side (team TEAM_PLAYER) but not of it: the AI drives them (see Allies).
var ally := false
## An ally who must survive (an escort's client): a gold ring; never flees; the enemies go for them.
var vip := false
var cell := Vector2i.ZERO
## Step 40c: its number in this battle, the same on every PC (Battle.number_of; 0: none yet), and what the battle does when it has changed tiles.
var number := 0
var on_moved := Callable()
var ap := 0
## Tiles it can still move for free this turn (the centaurs' Gallop).
var free_steps := 0
var has_waited := false
var active := false
var round_initiative := 0
## GameData.Morale: steady, shaken or fleeing (only during this battle).
var morale: int = GameData.Morale.STEADY
## Shield Wall raised (until this unit's next turn).
var shield_wall := false:  # step 27: a stance taken or dropped changes the pose
	set(value):
		shield_wall = value
		refresh_pose()
## Step 17b, until this unit's next turn: the other stances (Parry: +20 Defense against blows; Spearwall: a free
## attack on each enemy that steps into reach, those already struck listed), and what blows left on it (its shield
## hooked aside: it counts for nothing; AP it loses when its turn comes, from a Daze or a Sweep).
var parrying := false:  # step 27: a stance taken or dropped changes the pose
	set(value):
		parrying = value
		refresh_pose()
var spearwall := false:  # step 27: a stance taken or dropped changes the pose
	set(value):
		spearwall = value
		refresh_pose()
var spearwall_struck: Array = []
## Step 33b-2, until this unit's next turn: Whirl (a flail kept moving: every enemy who steps next to it draws a free blow,
## those already struck listed), the same without the stance after any flail attack (Never still), whether Hedge and hook
## has pulled someone down, and whether its weapon is wrapped (Wrap the weapon: it strikes less surely).
var whirling := false:  # a stance taken or dropped changes the pose
	set(value):
		whirling = value
		refresh_pose()
var whirl_free := false
var whirl_struck: Array = []
var hook_used := false
var wrapped := false
var shield_hooked := false
var ap_penalty := 0
## Step 18b, until this unit's next turn: the Answering steel stance, the Defense its hits have earned it (Sword song), and
## whether it slips away from everyone (Knife and smoke). Staked down: it cannot move on its next turn (let go at that
## turn's end, Battle._end_turn). For the rest of the battle: its shield split (defends half). This turn: whether it has moved (Dug in) and swung on (Carry through).
var answering := false:  # step 27: a stance taken or dropped changes the pose
	set(value):
		answering = value
		refresh_pose()
var song := 0
var slipping := false
var rooted := false
var shield_split := false
var moved := false
var carried := false
## Step 18c. Until its next turn: whether its shield opened the way (Board first), and whether its shield has followed a
## blow this turn (Rim to the teeth). Its guard opened by a False blow: no defense against the next attack, at the latest
## until its next turn. The wall kept up from the turn before (The wall stands): it drops if it moves. What it has read in
## the blows that missed it (Reads the arm), until the end of its turn.
var board_first := false
var rimmed := false
var opened := false
var wall_kept := false
var read_hit := 0
## Step 18e. Until its next turn: its heels dug in (nothing pushes, swings round, stakes down or slows it). On its next turn:
## whoever called it out, the only one it can strike (let go at that turn's end). Who blew the horn it heard (the Resolve
## lasts until their next turn). Whether its wound has been bound this battle.
var heels := false:  # step 27: a stance taken or dropped changes the pose
	set(value):
		heels = value
		refresh_pose()
var called_by: BattleUnit = null
var horn_by: BattleUnit = null
var bound := false
## Step 18f, the roles' skills. From the start of each of its turns to the next: whether it has moved RUN_TILES (Moving
## target), ridden a blow (Rides the blow), stopped someone with a miss (Nobody gets past), got its free tile (In and out),
## given the word (On my word) and struck at anyone (Walks it off). The tiles moved this turn (Running start). Whom the
## attack under way has hit last. For the battle: what it has learned of each enemy (Has their measure: BattleUnit -> % to
## hit) and its scars (Scar tissue: armor). Who has marked it for the others, until their next turn (That one first).
var ran := false
var rode := false
var held_fast := false
var darted := false
var spoke := false
var struck := false
var steps_taken := 0
var landed_on: BattleUnit = null
var measures := {}
## Step 35b, A step aside's openings: striker -> [to-hit bonus, round made] (Battle.opening_on).
var openings := {}
var scars := 0
## Step 20a-1: the armor points it lost in this battle (they go to the pieces at the end: Battle._keep_wear), and those
## Scar tissue gave back.
var armor_lost := 0
var armor_back := 0
## Step 20b: the points the head's layer (the helmet) lost in this battle; armor_lost is the body's.
var head_lost := 0
## Step 20a-3, the armor branches: used between their turns (A step aside, Thin air, The mail takes it; reset at the start
## of their turn); used this battle (Spread the blow). (Not yet touched's "touched" went with step 35b: Rhythm took its place.)
var stepped := false
var thin_used := false
var mail_took := false
var spread_used := 0  # step 35b: how many times Spread the blow was tried this battle (GameData.SPREAD_TIMES)
var marked_by: BattleUnit = null
## Step 18g, the backgrounds' and races' skills. This turn: the attacks made (Harvest swing, Thundering charge), whether it
## began it hot (Used to the heat), flew over something (Diving strike), and has used its push, its trample, its free tiles after
## a shot and its step no one hears. Between its turns: whether the feint, the first shot, the ward and the Halt! are spent.
var attacks_done := 0
var heated := false
var dived := false
var poled := false
var trampled := false
var loosed := false
var twig_used := false
var feinted := false
var shot_seen := false
var ward_spent := false
var halted := false
## Until the end of its next turn: cut (strikes less surely) and salted (no healing, no breath). Turns of poison left.
var pruned := false
var salted := false
## Step 18g-2: until the end of its next turn, caught in a net (with "rooted": it cannot move, and is easier to hit) and with dirt
## in its eyes (strikes less surely). Until its next turn: lying as if dead.
var netted := false
var blinded := false
var playing_dead := false
var poison := 0
## Step 23e-2: bleeding from Tearing jaws: Health lost at the start of each turn, and the turns left.
var bleed := 0
var bleed_turns := 0
## Step 23e-3, the orcs: wounds taken that feed Blood fury (up to GameData.FURY_MOST), and Too stubborn to fall spent.
var fury := 0
var stubborn_used := false
## For the battle: whom its last attack hit, whom it has wounded, what it knows of each enemy's blows (BattleUnit -> Defense),
## the stance it held the turn before, the tile it last ended a turn on and how many turns running, whether it has killed, and
## what is used up (Faith, Litany, Pit prop, Makes do).
var last_hit: BattleUnit = null
var rows := {}
var tricks := {}
var last_stance := ""
var stone_cell := Vector2i(-1000, -1000)
var stood := 0
var killed := false
var faith_used := false
var litany_used := false
var prop_used := false
## Step 26: Dies hard spent (a boar left 1 Health once a battle).
var hard_used := false
var made_do := false
## Step 38a (docs/monster_kits.md, Battle.mech). Until its next turn: whether it takes the first blow meant for one of its side
## next to it. Under the ground until its next turn, and where it dug in. In a cocoon until a friend cuts it free. On the run of
## a charge (its steps cost nothing). AP it loses at the start of its turns: [{"ap", "turns" (-1: the whole battle)}]. Put on
## the field during the battle; stood up again after falling.
var interposing := false
var buried := false
## Step 36a: lying low beside cover (Battle.hide_distance), at "low_cell": it ends when they leave that tile, strike, act or are hit.
## "low_seen": whether someone of the other side sees them there all the same, as far as the player knows (the open eye of the mark).
## "low_rounds": how many turns the AI has lain in wait in this battle. "low_from", "low_why": how far off they are seen, and why, for
## the panel.
var low := false:
	set(value):
		if low == value:
			return
		low = value
		low_cell = cell
		low_seen = false
		_tint()
		queue_redraw()
var low_cell := Vector2i(-1, -1)
var low_seen := false:
	set(value):
		if low_seen != value:
			low_seen = value
			queue_redraw()
var low_rounds := 0
## Step 36b: striking out of hiding, unseen until now: for the one blow it is making (Battle._break_cover, _resolve_attack).
var from_hiding := false
## Step 36c: caught off guard by an ambush: acts last in the first round (BattleAmbush.catch_off_guard).
var off_guard := false
## Step 36d: asleep by the fire of a camp caught at night (until the first blow), then getting up (until the second round, or shaken awake):
## BattleCamp. "unbuckled": the points of body armor that do not count this battle, for who slept in it.
var asleep := false
var groggy := false:
	set(value):
		if groggy != value:
			groggy = value
			queue_redraw()
var unbuckled := 0
## The tiles walked this turn since it came out of hiding unseen (-1: it did not), and whether the blow under way ends such a rush.
var rush := -1
var rushing := false
var low_from := 1
var low_why := ""
var burrowed_at := Vector2i.ZERO
var cocooned := false
var running := false
## A levelled spear struck it on this run (2026-12-24): it does not strike at the end, though it stands beside its prey (a one-handed spear reaches 1 tile).
var run_broken := false
var weakened: Array = []
var summoned := false
var risen := false
## Step 38b, the ants. Whose jaws hold it (with "rooted": it cannot move while they do, Mechanics.check_holds). The queen whose
## Rally scent it follows, until her next turn. The last round its Mark for the brood lasts. The round Alarm scent speeds it up.
var held_by: BattleUnit = null
## Step 43a (Pets), a handler's: the animal on their leash now (its sheet; null: none, or loosed), and its fighter once it has been loosed. An
## animal's: its handler, and whom it would have for their death.
var leashed: Combatant = null
var pet_unit: BattleUnit = null
var handler: BattleUnit = null
var avenges: BattleUnit = null
## Step 43d (Taming): the same two for the animal on a Second leash. A handler's: whether they have let the enemy look at a tamed beast this battle. An animal's:
## whom its handler has pointed at, until the end of its next turn; whether it acts for itself this turn.
var leashed2: Combatant = null
var pet_unit2: BattleUnit = null
var looked := false
var sicced: BattleUnit = null
var gone_wild := false
## Step 43e: standing crosswise for its friends (a tamed great boar's Broadside); the weapon a spitter has eaten at, for the battle ("": none); whether a spider has
## spun its silk over their wound this battle.
var broadside := false
var etched := ""
var silked := false
## Step 43f, the peoples' own. A badger gone to ground until its next turn; the last round its loose skin answered, and how often in it. Until the end of its next turn: an
## eagle's wings in the face (no free attack from it; "beaten": it strikes less surely too), and a pair of coursers one on each side ("between_more": those with Nowhere to
## look). Coursers running at its side: its next turn's first tiles are free.
var earthed := false
var skin_round := -1
var skin_count := 0
var winged := false
var beaten := false
var between := false
var between_more := false
var paced := false
## Step 41i, a bronze bird: cowering from a din, or taking heart from an old one's clatter, to the end of its next turn; the last round it fluttered back.
var startled := false
## Step 41j: dragged under by a pond master: the turn it loses (frozen) is spent coughing.
var half_drowned := false
var clattered := false
var flutter_round := -1
## A shrike an arrow has brought down, to the end of its next turn; a rusalka's: who has struck at her already.
var brought_down := false
## Step 46b: a brand in the off hand; a burning head's fire swallowed down, for its next breath; until which round the old head has set the others on them.
var brand := false
var gathered := false
var named_until := 0
var dared: Array = []
## Step 43a: a dog at the heels (the next step costs GameData.WORRY_AP more), and brought to the knees by a mastiff (the next blow lands on the head).
var worried := false
var kneeling := false
## Step 43b, the breeds. Bayed at by an elkhound, a paw's claws in the hand (no shot), growled off by a sheepdog (from whom it guards): until the end of
## its next turn. A sheepdog's: whom it watches over, until its next turn. The last round a thick ruff took the first wound.
var bayed := false
var hand_hurt := false
var stood_off: BattleUnit = null
var watching: BattleUnit = null
var ruff_round := -1
## Step 43c, what the animals learn. How many wounds the ruff has halved this round; how many more strikers a sheepdog on watch goes for; whether the bay at it
## makes shots surer still. The last round it acted in. Whom a wolfhound has run down or turned, and until which round. Held at bay by an elkhound until
## the end of its next turn. A caracal ready to swat a shot, until its next turn; its nine lives spent.
var ruff_count := 0
var watch_left := 0
var bayed_more := false
var acted_round := -1
var quarry: BattleUnit = null
var quarry_until := 0
var kept_by: BattleUnit = null
var swatting := false
var lives_used := false
## Step 42c: an alchemist's oil on its blade, for the rest of the battle.
var oiled := false
var rallied_by: BattleUnit = null
var brood_marked_until := 0
var alarmed_round := -1
## Step 38c, the wolves. Whom it has just circled (its next blow at them this turn is surer). A bone broken by a Bone-breaker.
var circled: BattleUnit = null
var bone_broken := false
## Step 38e, the boars. A stance until its next turn: whoever steps next to it is gored first (those already struck listed). Hurt
## since its last blow (Bristling). The AP it lost at the start of this turn to a daze or a sweep (Shake it off gives them back).
var at_bay := false:  # a stance taken or dropped changes the pose
	set(value):
		at_bay = value
		refresh_pose()
var bay_struck: Array = []
var bristled := false
var reeled := 0
## Step 38f, the undead. Until its next turn: a heap of bones; its shield locked with a neighbour's; the way barred. Whether it has
## followed someone since its turn (Dogged). AP it is given for its next turn (Command of the dead, Grave oath), and whom its oath
## is against. Its first wound felt already; Deathless spent.
var heaped := false
var locked := false
var barring := false
var dogged_used := false
var gift_ap := 0
var oath_foe: BattleUnit = null
var unfeeling_used := false
var unfelt_now := false
var deathless_used := false
## Step 38f, what they do to others. A pilum in the shield, until it is wrenched out. A cold grip: no breath back until the end of
## its next turn. Frozen with dread: it loses its next turn. Cold: the last round it lasts, what it takes off the Initiative and
## off its blows. Which archers have shot at it, and in which round.
var shield_fouled := false
var cold_grip := false
var frozen := false
var cold_until := 0
var cold_initiative := 0
var cold_hit := 0
var volley: Array = []
var volley_round := -1
## Step 38g, the orcs. Until its next turn: in a Blood frenzy; this turn: an Iron advance. The last round a Blood oath, an example
## made and a hunt last for it (a hunt is on whoever is hunted). The round an older orc last hit it (Prove yourself).
var frenzied := false
var advancing := false
var oath_until := -1
var heartened_until := -1
var hunted_until := -1
var orc_hit_round := -1
## Step 38h, the goblins. Until its next turn: hidden behind a goblin's shot, behind its lads, on its throne of shields. How many
## turns a cracked whip still drives it; its royal flight spent. Whoever is marked: the last round they are the shiny one, and the
## one whose head the king wants.
var ducked := false
var hiding := false
var throned := false
var whipped_turns := 0
var coward_used := false
var shiny_until := -1
var head_until := -1
## Step 18d: the share of its damage the blow under way does (the other hand's free blow).
var blow_share := 1.0
## Step 17a: the actions used up for this battle ("once": War Cry), the turns each action still waits ("cooldown";
## counted down at the start of each of its turns), and the attack the player picked for it, which stays picked
## from one turn to the next ("" = none yet).
var spent: Array = []
var cooldowns := {}
var picked := ""
## Step 19c: the fatigue built up this battle (0 at the start), the most it can take (the pool, Combatant.max_fatigue,
## fixed for the battle) and whether it caught its breath this turn (which ended the turn).
var fatigue := 0
## Step 23h-2: the arrows or bolts shot this battle (Battle.shots_left); the quiver is full again after it.
var shots := 0
## Step 23h-3: the throws made with the thrown weapon in the left hand, and the thrown weapons whose throws are all spent,
## gone from the hand until the battle is over: [[item id, points lost], ...] (Battle._give_back_thrown).
var throws := 0
var thrown_away: Array = []
var max_fatigue := 1
var resting := false
## Step 19d: whether Second wind (the skill) has given its breath back this battle.
var second_wind_used := false
## Lit up because the mouse is on its portrait in the turn order, or it strikes or is struck in an AI turn.
var highlighted := false
## How much faster than normal the battle runs (Battle.speed_factor): breathing and the active ring keep
## their own pace whatever the animation speed.
static var time_factor := 1.0

var sprite: Sprite2D
## Still image of the figure, for portraits (the sprite may be playing the breathing animation).
var portrait: Texture2D
var _time := 0.0

## The ring at each side's feet.
const RING_COMPANY := Color(0.4, 0.65, 1.0, 0.8)
const RING_ALLY := Color(0.45, 0.85, 0.4, 0.85)
const RING_VIP := Color(0.98, 0.8, 0.3, 0.95)
const RING_ENEMY := Color(1.0, 0.4, 0.32, 0.8)

## A heavy blow's flash: the figure lit brighter than white for a moment.
const FLASH_COLOR := Color(2.6, 2.6, 2.6)

## Step 19c: the fatigue bar's colours (amber; red at the limit).
## Step 20b: the head's armor bar (the helmet), a warmer grey than the body's.
const HEAD_ARMOR_COLOR := Color(0.82, 0.76, 0.62)
const FATIGUE_COLOR := Color(0.92, 0.7, 0.25)
const FATIGUE_EXHAUSTED := Color(0.9, 0.25, 0.2)
const HEALTH_BAR_WIDTH := 44.0
## How far above the top of the figure the health bar sits.
const BAR_GAP := 8.0

## Breathing: paper-doll figures have a frame strip (PixelArt.unit_idle_strip).
const IDLE_FRAME_TIME := 0.18
var _idle_frames := 1
var _idle_clock := 0.0
## Animated figures (PixelArt.unit_animations: "idle", "walk", "hit", and some "attack" and "death"), in place of the
## breathing strip and the hop, shake, lunge and topple tweens. "anim" is the one playing ("" for none): the idle loops,
## the walk loops while the unit moves, the hit and the attack play once and go back to the idle, the death plays once
## and its last frame stays (the body lying where it fell).
var _anims := {}
var anim := ""
var _anim_clock := 0.0
## Step 27: the stance's pose it holds ("guard" or "brace", sheet B; "" for none): it goes into it, loops its held frames
## ("hold") while the stance lasts, and comes back to it after a blow or a hit instead of the idle. A reaction (a parried
## or blocked blow) plays only the first _anim_end frames of a clip (-1: all of them).
var pose := ""
var _anim_end := -1
var _moving := false
## Seconds since the last step: the walk keeps going between the steps of one move.
var _still_for := 0.0
const WALK_LINGER := 0.1
## Step 27: how many frames of a guard or a brace a parried or blocked blow plays (into the guard and braced).
const REACTION_FRAMES := 3

## The blow (lunge(), recover()): how far the figure steps back to wind up and lunges in (px), and how far it
## leans (radians, about 7.5 degrees). The direction and lean of the blow under way.
const WIND_UP := 6.0
const LUNGE := 20.0
const LEAN := 0.13
var _strike_dir := Vector2.RIGHT
var _strike_lean := 0.0
## The fall (play_death()): how long the topple takes, the tint the body keeps, and how much of the blood pool
## has spread (0 to 1).
const FALL_TIME := 0.38
const CORPSE_TINT := Color(0.6, 0.55, 0.53)
const BLOOD := Color(0.33, 0.03, 0.03, 0.6)
var _blood := 0.0


func setup(combatant: Combatant, team_id: int, start_cell: Vector2i, world_pos: Vector2, is_ally := false) -> void:
	data = combatant
	team = team_id
	ally = is_ally and team_id == GameData.TEAM_PLAYER
	cell = start_cell
	position = world_pos
	ap = data.max_ap
	max_fatigue = data.max_fatigue()
	# Step 30b: two days or more without food, and they come to the battle already tired.
	fatigue = roundi(max_fatigue * Supplies.hunger_fatigue(data.hungry_days))
	if is_company() and data.pet != null and data.pet.hp > 0:  # step 43a: it starts at their heel
		leashed = data.pet
		data.at_heel = true
	if is_company() and data.second_pet != null and data.second_pet.hp > 0:  # step 43d
		leashed2 = data.second_pet
		data.second_at_heel = true
	portrait = PixelArt.unit_texture(data, team)
	sprite = Sprite2D.new()
	sprite.texture = portrait
	sprite.centered = false
	var tex_size := portrait.get_size()
	# The node's origin sits at the character's feet (good for depth sorting).
	sprite.offset = Vector2(-tex_size.x / 2.0, -tex_size.y)
	var strip := PixelArt.unit_idle_strip(data, team)
	_anims = PixelArt.unit_animations(data, team)
	if _anims.has("idle"):
		play_anim("idle")
		# Each one starts at a different point of the breath, so the warband doesn't breathe in unison.
		_anim_clock = posmod(start_cell.x * 3 + start_cell.y * 5, int(_anims["idle"]["frames"])) * float(_anims["idle"]["time"])
	elif strip != null:
		_idle_frames = int(strip.get_width() / tex_size.x)
		sprite.texture = strip
		sprite.hframes = _idle_frames
		# Each one starts at a different point of the breath, so the warband doesn't breathe in unison.
		_idle_clock = posmod(start_cell.x * 3 + start_cell.y * 5, _idle_frames) * IDLE_FRAME_TIME
	var s := PixelArt.pixel_scale(sprite.texture)
	sprite.scale = Vector2(s, s)
	add_child(sprite)
	face(1.0 if team == GameData.TEAM_PLAYER else -1.0)


func is_alive() -> bool:
	return data != null and data.hp > 0


## One of the company's own (the player gives them orders), not an ally or an enemy.
func is_company() -> bool:
	return team == GameData.TEAM_PLAYER and not ally


## Step 43a: one of the company's animals: it takes the player's orders, but a battle is not held by animals alone.
## Step 43d: the animals on their leash now (their sheets), and those they have loosed that still stand (their fighters; on the field or not).
func on_leash() -> Array:
	return [leashed, leashed2].filter(func(p): return p != null)


func pack() -> Array:
	return [pet_unit, pet_unit2].filter(func(a): return a != null and a.is_alive() and not on_leash().has(a.data))


func is_animal() -> bool:
	return handler != null


## Step 38a: on the field's list but out of the fight for now: under the ground, or in a cocoon.
func out_of_it() -> bool:
	return buried or cocooned


## Step 38a: the AP it loses at the start of its next turn to what weakens it.
func weakness() -> int:
	var total := 0
	for w in weakened:
		total += int(w["ap"])
	return total


func is_fleeing() -> bool:
	return morale == GameData.Morale.FLEEING


## Step 19c: the fatigue it can still build up before it is exhausted.
func fatigue_left() -> int:
	return maxi(0, max_fatigue - fatigue)


## Step 19c: at its limit: it can only catch its breath (or end its turn) until some comes back.
func is_exhausted() -> bool:
	return not data.never_tires() and fatigue >= max_fatigue


## Step 19c: adds fatigue (never past the pool), or takes it off (a negative amount; never below 0).
func add_fatigue(amount: int) -> void:
	if data.never_tires():
		return
	fatigue = clampi(fatigue + amount, 0, max_fatigue)
	queue_redraw()


func set_morale(value: int) -> void:
	morale = clampi(value, GameData.Morale.STEADY, GameData.Morale.FLEEING)
	if is_fleeing():
		clear_stances()  # whoever flees breaks formation
	queue_redraw()


func set_shield_wall(value: bool) -> void:
	shield_wall = value
	wall_kept = false
	queue_redraw()


## Drops every stance (Shield Wall, Parry, Spearwall): at the start of its turn, when it flees, or for another.
func clear_stances() -> void:
	shield_wall = false
	wall_kept = false
	parrying = false
	spearwall = false
	answering = false
	spearwall_struck = []
	locked = false  # step 38f
	barring = false
	throned = false  # step 38h
	at_bay = false  # step 38e
	swatting = false  # step 43c
	broadside = false  # step 43e
	earthed = false  # step 43f
	bay_struck = []
	whirling = false  # step 33b-2
	whirl_free = false
	whirl_struck = []
	hook_used = false
	refresh_pose()
	queue_redraw()


## Step 27: the pose its stances call for: a guard for Parry, Levelled spear and Answering steel, braced for Shield Wall and
## Heels in the mud, none otherwise.
func wanted_pose() -> String:
	if parrying or spearwall or answering or whirling or at_bay or barring:
		return "guard"
	if shield_wall or heels or locked or throned:
		return "brace"
	if earthed:
		return "go_to_ground"  # step 43f: the badger stays in its hollow
	return ""


## Step 27: takes up the pose its stances call for (when its figure has that clip), or leaves the one it held. Called
## whenever a stance starts or ends.
func refresh_pose() -> void:
	var want := wanted_pose()
	if not _anims.has(want):
		want = ""
	if want == pose:
		return
	var was := pose
	pose = want
	if pose != "":
		play_anim(pose)  # into the guard, then held
	elif anim == was:
		play_anim("idle")


## The stance it holds ("" if none), for the sheet.
func stance() -> String:
	if shield_wall:
		return "shield_wall"
	if parrying:
		return "parry"
	if answering:
		return "answering_steel"
	if at_bay:
		return "stand_at_bay"  # step 38e
	if locked:
		return "lock_shields"  # step 38f
	if barring:
		return "none_shall_pass"
	if throned:
		return "throne_of_shields"  # step 38h
	if broadside:
		return "broadside"  # step 43e
	if earthed:
		return "go_to_ground"  # step 43f
	return "spearwall" if spearwall else ""


## Step 20a-1: its armor points now (worn down by the hits; Scar tissue gives some back). Step 20b: both layers.
func armor_now() -> int:
	return body_now() + head_now()


## Step 20b: the body's layer now (armor_lost is the body's; Scar tissue gives back to it).
func body_now() -> int:
	return maxi(0, data.body_left() - unbuckled - armor_worn())


## Step 20b: the head's layer now (the helmet's points less head_lost).
func head_now() -> int:
	return maxi(0, data.head_left() - head_lost)


## Step 20b: the layer a hit meets now: the head's or the body's.
func layer_now(head: bool) -> int:
	return head_now() if head else body_now()


## Step 33b-1: a layer's points whole (the body's or the head's), what its condition is measured against: so armor left
## unmended from an earlier fight starts worn.
func layer_whole(head: bool) -> int:
	return data.head_armor() if head else data.body_armor()


## Step 33b-1: the condition of the layer a hit meets (GameData.ARMOR_CONDITIONS index; -1 when none is left).
func layer_condition(head: bool) -> int:
	return GameData.armor_condition(layer_now(head), layer_whole(head))


## Step 20a-1: the points it lost in this battle, less those Scar tissue gave back.
func armor_worn() -> int:
	return maxi(0, armor_lost - armor_back)


## Step 20a-1: its armor points whole (the bar's full width).
func armor_max() -> int:
	return data.total_armor()


## Step 35b: the beats of Rhythm it has (attacks that missed it in a row, with the skill), up to GameData.RHYTHM_MOST.
var rhythm := 0


## Step 35b: what its Rhythm adds to both Defenses now: RHYTHM_DEFENSE a beat, times the skill's strength at its Load.
func rhythm_defense() -> int:
	if rhythm <= 0 or data == null:
		return 0
	return roundi(GameData.RHYTHM_DEFENSE * rhythm * data.skill_strength("rhythm"))


## Step 18f: the defense its roles' skills give it whatever stands around it: [[skill, amount], ...] (Battle.role_defenses
## adds what depends on the enemies beside it).
func role_defenses(ranged: bool) -> Array:
	var list: Array = []
	var beat := rhythm_defense()  # step 35b: Rhythm, in Not yet touched's place
	if beat > 0:
		list.append(["rhythm", beat])
	if data.hp * 2 < data.max_hp and data.knows("stubborn"):
		list.append(["stubborn", GameData.CORNERED_DEFENSE])
	if ran and data.knows("moving_target"):
		list.append(["moving_target", GameData.MOVING_RANGED_DEFENSE if ranged else GameData.MOVING_DEFENSE])
	if stood > 0 and cell == stone_cell and data.knows("standing_stone"):  # step 18g
		list.append(["standing_stone", stood * GameData.STONE_DEFENSE])
	return list


## Step 18b: what its shield adds to its defense in this battle: half once split (Make kindling).
func shield_now(ranged: bool) -> int:
	var value := data.shield_defense(ranged)
	return int(value / 2.0) if shield_split else value


func set_highlighted(value: bool) -> void:
	if highlighted == value:
		return
	highlighted = value
	queue_redraw()


## Height of the health bar over the feet (negative: up), 14 px above the top of the figure.
func bar_top() -> float:
	if sprite == null or sprite.texture == null:
		return -94.0
	# Step 37: a beast's own action (a spider rearing up) may be taller than its idle: the bar stays where it was.
	var tex: Texture2D = _anims["idle"]["texture"] if _anims.has("idle") else sprite.texture
	return -tex.get_height() * absf(sprite.scale.y) - BAR_GAP + rest_y


## Turns the sprite to the right (dir_x > 0) or left (dir_x < 0).
func face(dir_x: float) -> void:
	if absf(dir_x) < 0.01:
		return
	sprite.scale.x = PixelArt.pixel_scale(sprite.texture) * (1.0 if dir_x > 0.0 else -1.0)


func face_towards(world_pos: Vector2) -> void:
	face(world_pos.x - position.x)


func set_active(value: bool) -> void:
	active = value
	_time = 0.0
	queue_redraw()


## Shows an animation from its first frame ("idle", "walk", "hit"); false if the figure has none by that name.
func play_anim(anim_name: String) -> bool:
	if not _anims.has(anim_name):
		return false
	var a: Dictionary = _anims[anim_name]
	anim = anim_name
	_anim_clock = 0.0
	_anim_end = -1
	var tex: Texture2D = a["texture"]
	sprite.texture = tex
	sprite.hframes = int(a["frames"])
	sprite.frame = 0
	# The animations' frames may be cropped wider or taller than the portrait: the bottom centre stays on the feet.
	sprite.offset = Vector2(-tex.get_width() / float(sprite.hframes) / 2.0, -tex.get_height())
	_set_down(_down)
	return true


## A centaur asleep does not lie as a man does: he is on his belly where he stood. How far down he is, 0 to 1: the legs fold away
## from the foot of the picture. (His death is painted, 2026-12-25: play_death().)
const FOLDED_LEGS := 20
var _down := 0.0


func horse_bodied() -> bool:
	return data != null and data.body_type() == "centaur" and _anims.has("hit")


func _set_down(value: float) -> void:
	_down = value
	var tex := sprite.texture
	var folded := roundi(value * FOLDED_LEGS)
	sprite.region_enabled = folded > 0
	if folded > 0:
		sprite.region_rect = Rect2(0, 0, tex.get_width(), tex.get_height() - folded)
	if horse_bodied():
		sprite.offset.y = -(tex.get_height() - folded)


## Back to where it rests: the stance's held frames when it holds one (step 27), the idle otherwise.
func play_rest() -> void:
	if pose != "" and play_anim(pose):
		var a: Dictionary = _anims[pose]
		_anim_clock = float(a["time"]) * (int(a["frames"]) - int(a.get("hold", 0)))
		sprite.frame = int(a["frames"]) - int(a.get("hold", 0))  # straight back into the held guard
		return
	play_anim("idle")


## Moves the animation on: the walk and the hit at the battle's speed ("delta"), the idle at its own pace.
func _step_anim(delta: float, calm_delta: float) -> void:
	var a: Dictionary = _anims[anim]
	var frames := int(a["frames"])
	var time := float(a["time"])
	match anim:
		"idle":
			_anim_clock = fmod(_anim_clock + calm_delta, time * frames)
		"walk":
			_still_for = 0.0 if _moving else _still_for + delta
			if _still_for > WALK_LINGER:
				play_rest()
				return
			_anim_clock = fmod(_anim_clock + delta, time * frames)
		"death":
			_anim_clock = minf(_anim_clock + delta, time * frames)  # the last frame stays: the body lies there
		_:
			_anim_clock += delta
			var hold := int(a.get("hold", 0))
			if anim == pose and hold > 0 and _anim_end < 0:
				# Step 27: a stance's held frames loop for as long as it lasts.
				if _anim_clock >= time * frames:
					_anim_clock = time * (frames - hold) + fmod(_anim_clock - time * frames, time * hold)
			elif _anim_clock >= time * (frames if _anim_end < 0 else mini(_anim_end, frames)):
				if not (_moving and play_anim("walk")):
					play_rest()
				return
	sprite.frame = mini(int(_anim_clock / time), frames - 1)


func _process(delta: float) -> void:
	var battle_delta := delta
	delta /= maxf(time_factor, 0.01)
	if anim != "" and (is_alive() or anim == "death"):
		_step_anim(battle_delta, delta)
	elif _idle_frames > 1 and is_alive():
		_idle_clock = fmod(_idle_clock + delta, IDLE_FRAME_TIME * _idle_frames)
		sprite.frame = int(_idle_clock / IDLE_FRAME_TIME)
	if active:
		_time += delta
		queue_redraw()


## The company's ring: blue, or the colour of whoever plays this fighter (step 40a).
func company_ring() -> Color:
	return Color(Players.color(data.player), RING_COMPANY.a) if data != null and Players.shared() else RING_COMPANY


func _draw() -> void:
	# The fallen: no ring and no bars, only the blood spreading under the body (it lies on the side it fell to).
	if data != null and not is_alive():
		if _blood > 0.0:
			var side := signf(fall_angle())
			draw_set_transform(Vector2(side * 20.0, -2.0), 0.0, Vector2(1.0, 0.32))
			draw_circle(Vector2.ZERO, 26.0 * _blood, BLOOD)
			draw_circle(Vector2(side * -10.0, 4.0), 14.0 * _blood, BLOOD)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	# Shadow and a ring at the feet in the side's colour: blue the company, green its allies, red the enemy.
	var ring := RING_ENEMY
	if team == GameData.TEAM_PLAYER:
		ring = (RING_VIP if vip else RING_ALLY) if ally else company_ring()
	draw_set_transform(Vector2(0, -3), 0.0, Vector2(1.0, 0.38))
	draw_circle(Vector2.ZERO, 27.0, Color(0, 0, 0, 0.3))
	draw_arc(Vector2.ZERO, 27.0, 0.0, TAU, 32, ring, 4.0)
	if vip:
		draw_arc(Vector2.ZERO, 33.0, 0.0, TAU, 32, ring, 2.0)
	if highlighted:  # its portrait in the turn order is under the mouse, or an AI blow
		draw_circle(Vector2.ZERO, 31.0, Color(1.0, 0.95, 0.75, 0.25))
		draw_arc(Vector2.ZERO, 31.0, 0.0, TAU, 32, Color(1.0, 0.95, 0.8), 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if data == null:
		return

	# Health bar just above the head (BAR_GAP px above the top of the sprite), slim so it hides little of the
	# figure standing behind (step 10f: the figures are bigger), and under it
	# a thin grey bar for the armor, when there is any.
	var bar_w := HEALTH_BAR_WIDTH
	var top := bar_top()
	var armor := armor_max()  # step 20a-1: the bar's room while it has any armor whole, emptied as it wears
	draw_rect(Rect2(-bar_w / 2.0 - 2.0, top - 2.0, bar_w + 4.0, 10.0 if armor > 0 else 8.0), Color(0.07, 0.05, 0.05))
	var frac := clampf(float(data.hp) / float(data.max_hp), 0.0, 1.0)
	draw_rect(Rect2(-bar_w / 2.0, top, bar_w * frac, 4.0), GameData.hp_color(frac))
	if armor > 0:
		# Step 20b: two thin bars side by side, the head's (the helmet, on the left, its share of the width) and the body's.
		var head_w := 0.0
		var whole_head := data.head_armor()
		if whole_head > 0:
			head_w = clampf(roundf(bar_w * float(whole_head) / float(armor)), 6.0, bar_w - 6.0) if whole_head < armor else bar_w
		var body_w := bar_w - head_w - (1.0 if head_w > 0.0 and head_w < bar_w else 0.0)
		var x0 := -bar_w / 2.0
		if head_w > 0.0:
			draw_rect(Rect2(x0, top + 5.0, head_w, 2.0), Color(0.22, 0.22, 0.24))
			draw_rect(Rect2(x0, top + 5.0, head_w * clampf(float(head_now()) / float(whole_head), 0.0, 1.0), 2.0), HEAD_ARMOR_COLOR)
		if body_w > 0.0:
			var bx := bar_w / 2.0 - body_w
			var whole_body := maxi(1, data.body_armor())
			draw_rect(Rect2(bx, top + 5.0, body_w, 2.0), Color(0.22, 0.22, 0.24))
			draw_rect(Rect2(bx, top + 5.0, body_w * clampf(float(body_now()) / float(whole_body), 0.0, 1.0), 2.0), Color(0.68, 0.7, 0.72))
	# Step 19c: a thin fatigue bar under them, filling as fatigue builds up (red when exhausted); none for those who
	# never tire, nor while there is none.
	if fatigue > 0 and not data.never_tires():
		var fy := top + (8.0 if armor > 0 else 6.0)
		draw_rect(Rect2(-bar_w / 2.0 - 1.0, fy - 1.0, bar_w + 2.0, 4.0), Color(0.07, 0.05, 0.05))
		var full := clampf(float(fatigue) / float(maxi(1, max_fatigue)), 0.0, 1.0)
		draw_rect(Rect2(-bar_w / 2.0, fy, bar_w * full, 2.0), FATIGUE_EXHAUSTED if is_exhausted() else FATIGUE_COLOR)

	if brand or gathered:  # step 46b: a burning brand held up beside them; a swallowed fire, over the head
		var at := Vector2(-22.0, top * 0.62) if brand else Vector2(0.0, top - 12.0)
		if brand:
			draw_line(at + Vector2(3, 20), at, Color(0.32, 0.2, 0.12), 4.0)
		draw_colored_polygon(PackedVector2Array([at + Vector2(-7, 2), at + Vector2(-4, -8), at + Vector2(0, -16), at + Vector2(4, -7), at + Vector2(7, 2)]), Color(0.93, 0.45, 0.14))
		draw_colored_polygon(PackedVector2Array([at + Vector2(-3, 2), at + Vector2(0, -8), at + Vector2(3, 2)]), Color(1.0, 0.88, 0.5))
	# Morale: yellow "!" = shaken; white flag = fleeing.
	if morale != GameData.Morale.STEADY:
		var badge := Vector2(-bar_w / 2.0 - 11.0, top + 2.0)
		var fleeing := morale == GameData.Morale.FLEEING
		draw_circle(badge, 8.0, Color(0.07, 0.05, 0.05))
		draw_circle(badge, 6.5, Color(0.92, 0.92, 0.88) if fleeing else Color(0.95, 0.72, 0.2))
		if fleeing:
			draw_line(badge + Vector2(-2.5, 4.5), badge + Vector2(-2.5, -4.5), Color(0.25, 0.18, 0.12), 1.5)
			draw_rect(Rect2(badge + Vector2(-2.0, -4.5), Vector2(5.0, 3.5)), Color(0.25, 0.18, 0.12))
		else:
			draw_rect(Rect2(badge + Vector2(-1.0, -4.5), Vector2(2.0, 5.5)), Color(0.15, 0.08, 0.04))
			draw_rect(Rect2(badge + Vector2(-1.0, 2.5), Vector2(2.0, 2.0)), Color(0.15, 0.08, 0.04))

	# In a net (step 18g-2): its meshes over the legs.
	if netted:
		for i in 5:
			draw_line(Vector2(-24 + i * 10, -30), Vector2(-14 + i * 10, 0), Color(0.82, 0.76, 0.58, 0.9), 1.5)
			draw_line(Vector2(-14 + i * 10, -30), Vector2(-24 + i * 10, 0), Color(0.82, 0.76, 0.58, 0.9), 1.5)
	# Staked to the ground (step 18b): a spear point down into it, at the feet.
	elif rooted:
		draw_line(Vector2(29, -22), Vector2(29, 0), Color(0.07, 0.05, 0.05), 5.0)
		draw_line(Vector2(29, -22), Vector2(29, -2), Color(0.8, 0.64, 0.42), 2.5)
		draw_arc(Vector2(29, 0), 6.0, 0.0, PI, 10, Color(0.95, 0.45, 0.3), 2.0)

	# Shield Wall: small blue shield to the right of the bar.
	if shield_wall:
		var c := Vector2(bar_w / 2.0 + 11.0, top + 2.0)
		var outer := PackedVector2Array([c + Vector2(-7, -7), c + Vector2(7, -7), c + Vector2(7, 1), c + Vector2(0, 8), c + Vector2(-7, 1)])
		var inner := PackedVector2Array([c + Vector2(-5, -5), c + Vector2(5, -5), c + Vector2(5, 0), c + Vector2(0, 5.5), c + Vector2(-5, 0)])
		draw_colored_polygon(outer, Color(0.07, 0.05, 0.05))
		draw_colored_polygon(inner, Color(0.55, 0.75, 1.0))
	# Parry: a pale blade across a dark disc; Spearwall: a spear point. In the same place (one stance at a time).
	elif parrying or spearwall or answering:
		var c := Vector2(bar_w / 2.0 + 11.0, top + 2.0)
		draw_circle(c, 8.0, Color(0.07, 0.05, 0.05))
		if parrying:
			draw_line(c + Vector2(-5, 5), c + Vector2(5, -5), Color(0.85, 0.88, 0.92), 2.0)
			draw_line(c + Vector2(-5, -1), c + Vector2(-1, 3), Color(0.85, 0.7, 0.35), 2.0)
		elif answering:  # step 18b: two blades crossed
			draw_line(c + Vector2(-5, 5), c + Vector2(5, -5), Color(0.85, 0.88, 0.92), 2.0)
			draw_line(c + Vector2(-5, -5), c + Vector2(5, 5), Color(0.95, 0.76, 0.3), 2.0)
		else:
			draw_line(c + Vector2(0, 6), c + Vector2(0, -2), Color(0.75, 0.6, 0.4), 2.0)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-3.5, -1), c + Vector2(3.5, -1), c + Vector2(0, -7)]), Color(0.85, 0.88, 0.92))

	# Step 36a, lying low: a closed eye there too (it ends any stance), open and red once the other side sees them.
	elif low:
		var c := Vector2(bar_w / 2.0 + 11.0, top + 2.0)
		draw_circle(c, 8.0, Color(0.07, 0.05, 0.05))
		if low_seen:
			draw_arc(c + Vector2(0, 4.0), 6.8, PI * 1.2, PI * 1.8, 10, Color(1.0, 0.5, 0.35), 1.6)
			draw_arc(c + Vector2(0, -4.0), 6.8, PI * 0.2, PI * 0.8, 10, Color(1.0, 0.5, 0.35), 1.6)
			draw_circle(c, 2.0, Color(1.0, 0.5, 0.35))
		else:
			draw_arc(c + Vector2(0, -4.5), 6.8, PI * 0.2, PI * 0.8, 10, Color(0.72, 0.86, 0.78), 1.8)
			for x in [-3.4, 0.0, 3.4]:
				var lid: float = 2.3 - absf(x) * 0.27
				draw_line(c + Vector2(x, lid), c + Vector2(x * 1.35, lid + 3.0), Color(0.72, 0.86, 0.78), 1.4)

	# Step 36d: asleep, or getting up.
	if asleep or groggy:
		var c := Vector2(bar_w / 2.0 + 11.0, top + 2.0)
		draw_circle(c, 8.0, Color(0.07, 0.05, 0.05))
		var ink := Color(0.62, 0.72, 0.95) if asleep else Color(0.95, 0.76, 0.3)
		draw_polyline(PackedVector2Array([c + Vector2(-3.5, -4), c + Vector2(3.5, -4), c + Vector2(-3.5, 4), c + Vector2(3.5, 4)]), ink, 1.8)

	# Little golden arrow bobbing over whoever is acting.
	if active:
		var bob := sin(_time * 6.0) * 3.0
		var tip := Vector2(0, top - 6.0 + bob)
		draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-8, -10), tip + Vector2(8, -10)]), Color(0.95, 0.76, 0.3))


# ------------------------------------------------------------------ animations

## Flight height, in screen pixels (the sprite rises; the shadow stays on the ground).
const FLIGHT_HEIGHT := -26.0
## How high a flyer stands on a perch (a rock, a fence, crates: BattleGrid.PERCHES), in screen pixels.
const PERCH_HEIGHT := -18.0
## Where the figure rests: 0 on the ground, PERCH_HEIGHT up on a perch (see land() and settle()).
var rest_y := 0.0


## Walks through the tiles of the path, with a little hop at each step (an animated figure plays its walk
## instead). "flying": already in the air (see take_off()), so it glides without hopping.
func move_along(path: Array, grid: BattleGrid, flying := false) -> void:
	var walking := not flying and _anims.has("walk")
	if walking:
		_moving = true
		_still_for = 0.0
		if anim != "walk" and anim != "hit":
			play_anim("walk")
	for step in path:
		var next_cell: Vector2i = step
		var target := grid.cell_to_world(next_cell)
		face(target.x - position.x)
		var t := create_tween()
		t.tween_property(self, "position", target, 0.16 if visible else 0.01)  # step 34a: out of sight, no walk to watch
		if not flying and not walking:
			var hop := create_tween()
			hop.tween_property(sprite, "position:y", rest_y - 6.0, 0.08)
			hop.tween_property(sprite, "position:y", rest_y, 0.08)
		await t.finished
		cell = next_cell
		if on_moved.is_valid():
			on_moved.call()  # step 40c: the fog, at once and not on the next frame
	_moving = false


## Takes off (before a flying move).
func take_off() -> void:
	var t := create_tween()
	t.tween_property(sprite, "position:y", FLIGHT_HEIGHT, 0.12).set_ease(Tween.EASE_OUT)
	await t.finished


## Lands (after a flying move): on the ground, or "height" up on a perch (Battle.perch_height).
func land(height := 0.0) -> void:
	rest_y = height
	var t := create_tween()
	t.tween_property(sprite, "position:y", rest_y, 0.12).set_ease(Tween.EASE_IN)
	await t.finished


## Stands at "height" at once (pushed off a perch: back on the ground).
func settle(height := 0.0) -> void:
	rest_y = height
	sprite.position.y = rest_y
	queue_redraw()


## The clip that carries the blow in hand ("" when the figure lunges instead): it brings the figure back by itself.
var _blow_clip := ""


## The blow, in two beats: a wind-up (a step back, leaning away) and the strike (a quick lunge, leaning in).
## The hit is decided when it returns; then recover() follows through and settles back into the stance.
func lunge(target_pos: Vector2, motion := "attack") -> void:
	if sweeping and _blow_clip != "":
		# Step 25e: one swing all the way round: it goes on to the next of them, not begun again for each.
		var on := create_tween()
		on.tween_interval(SWEEP_BEAT)
		await on.finished
		return
	face_towards(target_pos)
	# Step 23d: a figure with a blow of its own (the dire wolf's bite) plays it; the blow lands on its middle frame. Step 27:
	# an action with a motion of its own (the Shield shove's punch) plays that when the figure has it.
	if motion != "attack" and not _anims.has(motion):
		motion = "attack"
	_blow_clip = ""
	if play_anim(motion):
		_blow_clip = motion
		var a: Dictionary = _anims[motion]
		var wait := create_tween()
		wait.tween_interval(strike_time(a))
		await wait.finished
		return
	_strike_dir = (target_pos - position).normalized()
	_strike_lean = lean_towards(_strike_dir.x, signf(sprite.scale.x))
	var wind := create_tween().set_parallel(true)
	wind.tween_property(sprite, "position", _rest() - _strike_dir * WIND_UP, 0.13).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	wind.tween_property(sprite, "rotation", -_strike_lean * 0.6, 0.13).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	await wind.finished
	var blow := create_tween().set_parallel(true)
	blow.tween_property(sprite, "position", _rest() + _strike_dir * LUNGE, 0.07).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	blow.tween_property(sprite, "rotation", _strike_lean, 0.07).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	await blow.finished


## Step 23d: a shot (a bow, a spit): a figure with an attack clip of its own plays it, and the missile flies from its middle
## frame (the spitting spider's spit); the others shoot at once. Step 37: an action with a motion of its own (the blinding
## spit) plays that when the figure has it.
func play_shot(motion := "attack") -> void:
	if not _anims.has(motion):
		motion = "attack"
	if not play_anim(motion):
		return
	var a: Dictionary = _anims[motion]
	var wait := create_tween()
	wait.tween_interval(strike_time(a))
	await wait.finished


## Step 25e: how long a blow's clip runs before it lands: up to its "strike" frame (Paperdoll.STRIKE_FRAMES), halfway without.
static func strike_time(a: Dictionary) -> float:
	return float(a["time"]) * (int(a["strike"]) - 1 if a.has("strike") else int(a["frames"]) / 2.0)


## Step 25e: the clip an action's blow plays: its own when this figure is painted for it (Paperdoll.SPECIAL_MOVES), else "attack".
func move_of(action: String) -> String:
	return action if action != "" and _anims.has(action) else "attack"


## Step 25e: an action that strikes all those around it, in one swing of its own (the Roundhouse): begun before the first blow,
## over after the last. Whoever has no such clip strikes each of them as before.
const SWEEP_BEAT := 0.1
var sweeping := false


func begin_sweep(action: String) -> void:
	_blow_clip = ""
	sweeping = move_of(action) == action


func end_sweep() -> void:
	sweeping = false


## After the blow: a follow-through a little past the lunge, then back into the stance with a small settle.
func recover() -> void:
	if _blow_clip != "" and (anim == _blow_clip or sweeping):
		return  # its own clip carries it back into the stance
	var t := create_tween().set_parallel(true)
	t.tween_property(sprite, "position", _rest() + _strike_dir * (LUNGE + 4.0), 0.05)
	t.tween_property(sprite, "rotation", _strike_lean * 1.3, 0.05)
	t.chain().tween_property(sprite, "position", _rest(), 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	t.tween_property(sprite, "rotation", 0.0, 0.22).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


## Where the sprite rests: on the ground, or up on a perch (rest_y).
func _rest() -> Vector2:
	return Vector2(0, rest_y)


## How far a blow leans the figure: towards the target's side of the screen (positive tips the top to the
## right), or the way it faces when the target is straight above or below.
static func lean_towards(dir_x: float, facing: float) -> float:
	var side := signf(dir_x) if absf(dir_x) > 0.2 else facing
	return (side if side != 0.0 else 1.0) * LEAN


## The angle the figure lies at once fallen: on its back, away from the way it faces.
func fall_angle() -> float:
	return (-1.0 if sprite.scale.x > 0.0 else 1.0) * PI / 2.0


## Whether the fallen leave blood: not the undead, nor the wagon.
func bleeds() -> bool:
	return data != null and not data.has_trait("undead") and not data.is_object()


## Step 38e: in a Blind rage: below half its Health.
func enraged() -> bool:
	return data.hp * 2 < data.max_hp and data.knows("blind_rage")


## Step 38c: whether a wound can be made to bleed on (a grievous wound, Tearing jaws): not through a Hide like iron.
func bleeds_on() -> bool:
	return bleeds() and not data.knows("hide_like_iron")


## The fallen let go of their weapon (step 16d): the figure's frames are rebuilt without it, and its picture is
## returned, for the ground beside them (BattleGrid.add_dropped). null if there is nothing to drop: beasts and their
## fangs, the empty-handed, figures with no frames. The combatant keeps the weapon (it is only let go of on the field).
## Step 20a-2: draws them again after their gear changed in the battle (a shield broken): the portrait, and the animations
## of figures that have them (a figure on an idle strip keeps its picture).
func refresh_look() -> void:
	if data == null:
		return
	portrait = PixelArt.unit_texture(data, team)
	var anims := PixelArt.unit_animations(data, team)
	if anims.has("idle") and not _anims.is_empty():
		_anims = anims
		if pose != "" and not _anims.has(pose):
			pose = ""
		play_rest()
	queue_redraw()


func drop_weapon() -> Texture2D:
	if data == null or _anims.is_empty():
		return null
	var id := data.gear("right_hand")
	if id == "" or Paperdoll.item_icon(id) == null:
		return null
	data.set_gear("right_hand", "")
	var bare := PixelArt.unit_animations(data, team)
	data.set_gear("right_hand", id)
	if not bare.has("idle"):
		return null
	_anims = bare
	return PixelArt.item_texture(id)


## "heavy": a heavy blow (Battle.is_heavy_blow): a white flash first, then the red, and a wider shake. "thrown": a blow
## that shoves, sweeps or dazes (step 27): a figure with sheet B is thrown back and down instead of recoiling.
func play_hurt(heavy := false, thrown := false) -> void:
	queue_redraw()
	var t := create_tween()
	if heavy:
		sprite.modulate = FLASH_COLOR
		t.tween_property(sprite, "modulate", Color(1.0, 0.3, 0.3), 0.08)
	else:
		sprite.modulate = Color(1.0, 0.3, 0.3)
	t.tween_property(sprite, "modulate", Color.WHITE, 0.3)
	# An animated figure recoils; the others shake.
	if not (thrown and play_anim("thrown_back")) and not play_anim("hit"):
		var swing := 9.0 if heavy else 5.0
		var shake := create_tween()
		shake.tween_property(sprite, "position:x", swing, 0.04)
		shake.tween_property(sprite, "position:x", -swing, 0.05)
		shake.tween_property(sprite, "position:x", 0.0, 0.04)
	await t.finished


## A white flash (a heavy blow that kills: the fall follows at once).
func flash() -> void:
	sprite.modulate = FLASH_COLOR
	var t := create_tween()
	t.tween_property(sprite, "modulate", Color.WHITE, 0.12)


## Step 27: a blow that shoves, sweeps or dazes it without a wound (the Shield shove, the Sweep): thrown back and down,
## when its figure has the clip. Does not wait for it: the push moves it while it staggers.
func play_thrown_back() -> void:
	play_anim("thrown_back")


## Step 27: what a missed blow looks like on it: a man in his guard parries (the guard's first frames), a man with a shield
## blocks (the brace's), when the figure has those clips; the others dodge.
func play_miss() -> void:
	var clip := miss_clip()
	if clip != "":
		play_anim(clip)
		var a: Dictionary = _anims[clip]
		# Step 25e: a painted guard of twelve frames parries from where the blade goes up, into the held roof.
		var from := maxi(0, int(a["frames"]) - int(a.get("hold", 0)) - REACTION_FRAMES) if int(a["frames"]) >= 12 else 0
		_anim_clock = float(a["time"]) * from
		_anim_end = from + REACTION_FRAMES
		var wait := create_tween()
		wait.tween_interval(float(_anims[clip]["time"]) * REACTION_FRAMES)
		await wait.finished
		return
	await play_dodge()


## The clip play_miss() plays: "guard" (parried), "brace" (blocked) or "" (a dodge).
func miss_clip() -> String:
	if (parrying or answering or spearwall) and _anims.has("guard"):
		return "guard"
	if data != null and data.has_shield() and not shield_hooked and _anims.has("brace"):
		return "brace"
	return ""


func play_dodge() -> void:
	var base_y := sprite.position.y  # a flying unit dodges up in the air
	var t := create_tween()
	t.tween_property(sprite, "position:y", base_y - 10.0, 0.08)
	t.tween_property(sprite, "position:y", base_y, 0.1)
	await t.finished


## Runs off the edge of the map and disappears.
func play_escape(dir_x: float) -> void:
	active = false
	queue_redraw()
	face(dir_x)
	var t := create_tween().set_parallel(true)
	t.tween_property(self, "position:x", position.x + dir_x * 48.0, 0.45)
	t.tween_property(self, "modulate:a", 0.0, 0.45)
	await t.finished


## The fall: a stagger, then the body topples ever faster onto its back, bounces once and lies there, darkened,
## for the rest of the battle (no ring, no bars; a pool of blood under those who bleed).
func play_death() -> void:
	active = false
	_blood = 0.0
	queue_redraw()
	pose = ""  # step 27: the dead hold no stance
	_down = 0.0  # a centaur killed in his sleep: the fall is painted whole
	# Step 23d: a figure with a death of its own (the dire wolf, the centaurs) plays it and lies on its last frame, not toppled.
	if play_anim("death"):
		sprite.position = _rest()
		sprite.rotation = 0.0
		var a: Dictionary = _anims["death"]
		var lie := create_tween()
		lie.tween_interval(float(a["time"]) * int(a["frames"]))
		lie.tween_property(sprite, "modulate", CORPSE_TINT, 0.5)
		if bleeds():
			lie.parallel().tween_method(_set_blood, 0.0, 1.0, 0.9)
		await lie.finished
		return
	if anim != "":
		play_anim("idle")  # falls from the standing pose, not from the middle of a recoil
	var fall := fall_angle()
	var t := create_tween()
	t.tween_property(sprite, "position", Vector2.ZERO, 0.06)
	t.parallel().tween_property(sprite, "rotation", -fall * 0.07, 0.1).set_ease(Tween.EASE_OUT)
	t.tween_property(sprite, "rotation", fall, FALL_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_property(sprite, "rotation", fall * 0.92, 0.06).set_ease(Tween.EASE_OUT)
	t.tween_property(sprite, "rotation", fall, 0.08).set_ease(Tween.EASE_IN)
	t.tween_property(sprite, "modulate", CORPSE_TINT, 0.5)
	if bleeds():
		t.parallel().tween_method(_set_blood, 0.0, 1.0, 0.9)
	await t.finished


## Step 36d: lies down to sleep, or gets up.
func set_asleep(value: bool) -> void:
	if asleep == value:
		return
	asleep = value
	if sprite != null and horse_bodied():
		_set_down(1.0 if value else 0.0)  # lies on his belly, breathing
	elif sprite != null:
		sprite.rotation = fall_angle() if value else 0.0
		sprite.position = Vector2(-signf(fall_angle()) * 20.0, 0.0) if value else _rest()
	queue_redraw()


## Step 36d: slept in a body armor of the medium or heavy kinds: half its points count, buckled on in the dark (light armor stays on).
func unbuckle() -> void:
	if ["medium_armor", "heavy_armor"].has(GameData.armor_path(data.gear("chest"))):
		unbuckled = ceili(data.body_left() / 2.0)


## Step 38f: a heap of bones on the ground, or on its feet again.
func set_heaped(value: bool) -> void:
	if heaped == value:
		return
	heaped = value
	sprite.scale.y *= 0.45 if value else 1.0 / 0.45
	queue_redraw()


## Step 38b: digs itself in: it sinks and is gone. come_up() puts it back. A look with the burrow clip (step 37) plays its first half
## here, down to the bare mound, and the second where it comes up.
func dig_in() -> void:
	if play_anim("burrow"):
		var dig := create_tween()
		dig.tween_interval(_burrow_half() if visible else 0.01)
		dig.tween_property(self, "modulate:a", 0.0, 0.05 if visible else 0.01)
		await dig.finished
		return
	var t := create_tween().set_parallel(true)
	t.tween_property(sprite, "position:y", rest_y + 16.0, 0.35 if visible else 0.01)
	t.tween_property(self, "modulate:a", 0.0, 0.35 if visible else 0.01)
	await t.finished


func come_up() -> void:
	sprite.position.y = rest_y
	if not is_inside_tree():
		modulate.a = 1.0
		return
	if play_anim("burrow"):
		_anim_clock = _burrow_half()
		sprite.frame = sprite.hframes / 2
		create_tween().tween_property(self, "modulate:a", 1.0, 0.05)
		return
	create_tween().tween_property(self, "modulate:a", 1.0, 0.25)


## How long the burrow clip's digging in lasts: its first half.
func _burrow_half() -> float:
	return float(_anims["burrow"]["time"]) * int(_anims["burrow"]["frames"]) / 2.0


## Step 38a: up again after a fall: the standing pose, no blood under it, no tint.
func stand_up() -> void:
	_blood = 0.0
	visible = true
	sprite.rotation = 0.0
	sprite.position = _rest()
	sprite.modulate = Color.WHITE
	refresh_look()  # the weapon it let go of is back in its hand
	if _anims.has("idle"):
		play_anim("idle")
	queue_redraw()


## Step 36a: how clear somebody lying low is drawn.
const LOW_ALPHA := 0.55
## Step 38a: the silk of a cocoon, drawn over the figure (a child after it), there while it is wrapped.
var _silk: Node2D


func refresh_silk() -> void:
	if cocooned and _silk == null:
		_silk = Node2D.new()
		_silk.draw.connect(_draw_silk)
		add_child(_silk)
	elif not cocooned and _silk != null:
		_silk.queue_free()
		_silk = null
	_tint()
	queue_redraw()


## The figure's tint: greyer in the silk, half clear lying low (step 36a).
func _tint() -> void:
	if sprite == null:
		return
	var tint := Color(0.75, 0.75, 0.8) if cocooned else Color.WHITE
	tint.a = LOW_ALPHA if low else 1.0
	sprite.self_modulate = tint


func _draw_silk() -> void:
	var high := maxf(40.0, -bar_top() - 6.0)
	var pale := Color(0.93, 0.94, 0.97)
	_silk.draw_set_transform(Vector2(0, -high / 2.0), 0.0, Vector2(0.42, 1.0))
	_silk.draw_circle(Vector2.ZERO, high / 2.0, Color(pale, 0.62))
	_silk.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for i in 7:  # the threads round it
		var y := -high * (0.1 + 0.13 * i)
		var w := 0.42 * high * sqrt(maxf(0.0, 0.25 - pow(y / high + 0.5, 2.0)))
		_silk.draw_line(Vector2(-w, y + 3.0), Vector2(w, y - 3.0), pale, 2.0)


func _set_blood(amount: float) -> void:
	_blood = amount
	queue_redraw()
