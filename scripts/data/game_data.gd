class_name GameData
extends RefCounted
## Fixed game data: rules, weapons, classes and names.
## To create a new weapon or class, just add an entry here.

const TEAM_PLAYER := 0
const TEAM_ENEMY := 1

## Action points (AP) each combatant gets at the start of their turn.
const MAX_AP := 9
## AP cost to move one tile.
const MOVE_COST := 2

## How a battle ended.
enum Outcome { VICTORY, RETREAT, DEFEAT }

# ---------------------------------------------------------------- combat: morale

## Morale of whoever is on the field (only exists during battle).
## Shaken: -10 to hit and weaker defense. Fleeing: does not attack, runs to its
## own map edge and escapes the fight if it gets there.
enum Morale { STEADY, SHAKEN, FLEEING }
const MORALE_NAMES := ["Steady", "Shaken", "Fleeing"]
## Morale check: passes if 1d100 <= Resolve + reason bonus + adjustments.
const MORALE_BONUS_WOUNDED := 30      # took a hit and dropped below half health
const MORALE_BONUS_ALLY_DIED := 30    # an ally fell within MORALE_RANGE tiles
const MORALE_BONUS_LEADER_DIED := 10  # the chief fell (the whole warband checks)
const MORALE_RANGE := 3
## +5 per adjacent ally, -5 per adjacent enemy.
const MORALE_PER_ADJACENT := 5
## +5 per combatant more than the other side (up to ±20): whoever is losing breaks.
const MORALE_PER_ADVANTAGE := 5
const MORALE_ADVANTAGE_CAP := 20
## Effects: [penalty to hit, bonus for whoever attacks this unit].
const MORALE_HIT_PENALTY := [0, 10, 0]
const MORALE_DEFENSE_PENALTY := [0, 5, 20]

# ---------------------------------------------------------------- combat: injuries

## Chance that someone who fell survives (wounded), by battle outcome.
const SURVIVE_CHANCE := {Outcome.VICTORY: 0.5, Outcome.RETREAT: 0.25, Outcome.DEFEAT: 0.0}
## Injuries: affected stat, how much and for how many days (min, max).
## Camping counts double for healing. Only these stats can be affected.
const INJURIES := {
	"broken_ribs": {"name": "Broken ribs", "stat": "max_hp", "amount": -8, "days": [5, 8]},
	"wounded_arm": {"name": "Wounded arm", "stat": "melee_skill", "amount": -10, "days": [4, 7]},
	"wounded_leg": {"name": "Wounded leg", "stat": "initiative", "amount": -15, "days": [4, 7]},
	"concussion": {"name": "Concussion", "stat": "melee_defense", "amount": -8, "days": [3, 6]},
	"swollen_eye": {"name": "Swollen eye", "stat": "ranged_skill", "amount": -10, "days": [3, 6]},
	# Step 20c: the injuries a blow causes during a battle (BATTLE_INJURIES picks them by damage kind and the part hit).
	"cut_brow": {"name": "Cut brow", "stat": "ranged_skill", "amount": -10, "days": [2, 4]},
	"cut_scalp": {"name": "Cut scalp", "stat": "resolve", "amount": -10, "days": [2, 4]},
	"pierced_cheek": {"name": "Pierced cheek", "stat": "melee_defense", "amount": -5, "days": [3, 5]},
	"slashed_arm": {"name": "Slashed arm", "stat": "melee_skill", "amount": -10, "days": [3, 5]},
	"cut_leg": {"name": "Cut leg", "stat": "initiative", "amount": -15, "days": [3, 5]},
	"pierced_side": {"name": "Pierced side", "stat": "endurance", "amount": -15, "days": [4, 6]},
	"pierced_shoulder": {"name": "Pierced shoulder", "stat": "ranged_skill", "amount": -10, "days": [3, 5]},
	"cracked_ribs": {"name": "Cracked ribs", "stat": "endurance", "amount": -15, "days": [4, 7]},
	"bruised_arm": {"name": "Bruised arm", "stat": "melee_skill", "amount": -8, "days": [2, 4]},
}
const INJURY_STATS := ["max_hp", "melee_skill", "ranged_skill", "melee_defense", "ranged_defense", "initiative", "resolve", "endurance"]
## Step 20c, injuries during battle (docs/fatigue_and_injuries.md): a blow that takes INJURY_AT of the target's full Health or
## more (after the armor) can injure on the spot: INJURY_CHANCE_LOW at INJURY_AT, rising to INJURY_CHANCE_HIGH at
## INJURY_SURE_AT or more; a beast only from BEAST_INJURY_AT, at the high chance; never the undead nor an object. The injury is
## picked by the blow's damage kind and the part it hit; a new one tests Resolve (MORALE_BONUS_INJURED).
const BATTLE_INJURIES := {
	"head": {"cut": ["cut_brow", "cut_scalp"], "pierce": ["pierced_cheek"], "blunt": ["concussion", "swollen_eye"]},
	"body": {"cut": ["slashed_arm", "cut_leg"], "pierce": ["pierced_side", "pierced_shoulder"], "blunt": ["cracked_ribs", "bruised_arm"]},
}
const INJURY_AT := 0.25
const INJURY_SURE_AT := 0.5
const INJURY_CHANCE_LOW := 0.25
const INJURY_CHANCE_HIGH := 0.75
const BEAST_INJURY_AT := 0.5
const MORALE_BONUS_INJURED := 30
## Step 20d, lasting injuries (docs/fatigue_and_injuries.md): scars for good, never healed, each with its "stats" taken
## once (like a trait's). They come to LASTING_FOR_RESCUED of the fallen who are rescued alive (in place of a passing
## injury), and to LASTING_FROM_BLOW of the blows that take INJURY_SURE_AT of full Health or more (LASTING_BY_BLOW: by the
## part hit and the damage kind; not to beasts). A recruit comes scarred SCARRED_RECRUIT_CHANCE of the time and asks
## SCARRED_PRICE of the price for each; a company member who gets one loses LASTING_MOOD of mood.
const LASTING_INJURIES := {
	"lost_eye": {"name": "Lost eye", "stats": {"ranged_skill": -10, "ranged_defense": -5}},
	"broken_nose": {"name": "Broken nose", "stats": {"resolve": -3}},
	"maimed_hand": {"name": "Maimed hand", "stats": {"melee_skill": -8}},
	"bad_knee": {"name": "Bad knee", "stats": {"initiative": -10, "endurance": -5}},
	"ruined_lung": {"name": "Ruined lung", "stats": {"endurance": -12}},
}
const LASTING_BY_BLOW := {
	"head": {"cut": "lost_eye", "pierce": "lost_eye", "blunt": "broken_nose"},
	"body": {"cut": "maimed_hand", "pierce": "ruined_lung", "blunt": "bad_knee"},
}
const LASTING_FOR_RESCUED := 0.25
const LASTING_FROM_BLOW := 0.05
const SCARRED_RECRUIT_CHANCE := 0.08
const SCARRED_PRICE := 0.75
const LASTING_MOOD := -10
const STAT_NAMES := {
	"max_hp": "Health", "melee_skill": "Attack", "ranged_skill": "Aim", "melee_defense": "Defense",
	"ranged_defense": "Ranged Def.", "initiative": "Initiative", "resolve": "Resolve", "endurance": "Endurance",
}
## Each unit (on either side) in the line of fire takes this off a bow's chance to hit.
const COVER_PENALTY := 10

## Weapons. "price" is the market price; "sprite" is the 16x20 drawing used (see PixelArt);
## "art" is the PixelLab picture in assets/units/weapons/ held by paper-doll figures, and "art_tint"
## recolours it (see Paperdoll._tint: "steel" turns a rusted picture into clean metal, a stand-in).
## "family" is the weapon type the skill tree works with (see WEAPON_FAMILIES and SKILL_BRANCHES).
const WEAPONS := {
	"sword": {
		"name": "Sword",
		"family": "sword",
		"min_dmg": 11, "max_dmg": 18,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"fatigue": 4, "price": 80, "sprite": "sword", "art": "short_sword",
		"desc": "Balanced and accurate. Standing still, you can strike twice in a turn.",
	},
	"broadsword": {
		"name": "Broadsword",
		"family": "sword",
		"min_dmg": 17, "max_dmg": 28,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"fatigue": 5, "price": 300, "sprite": "broadsword", "art": "short_sword", "picture": "broadsword",
		"desc": "Quality steel: more damage, as quick as a common sword.",
	},
	"spear": {
		"name": "Spear",
		"family": "spear",
		"min_dmg": 9, "max_dmg": 14,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 10,
		"ranged": false,
		"fatigue": 4, "price": 60, "sprite": "spear", "art": "spear",
		"desc": "A plain ash shaft and an iron point. It finds its mark more surely than most, and can be used with a shield.",
	},
	"war_spear": {
		"name": "War spear",
		"family": "spear",
		"min_dmg": 15, "max_dmg": 22,
		"ap": 5,
		"min_range": 1, "max_range": 2,
		"hit_bonus": 10,
		"ranged": false,
		"two_handed": true,
		"actions": ["thrust", "spearwall", "sweep"],
		"fatigue": 10, "price": 190, "sprite": "war_spear", "art": "spear", "picture": "war_spear",
		"desc": "Broad steel head, two-handed. Reaches 2 tiles.",
	},
	"axe": {
		"name": "Axe",
		"family": "axe",
		"min_dmg": 13, "max_dmg": 20,
		"ap": 5,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"fatigue": 5, "price": 70, "sprite": "axe", "art": "hand_axe",
		"desc": "Heavy blows, but less accurate.",
	},
	"war_axe": {
		"name": "War axe",
		"family": "axe",
		"min_dmg": 18, "max_dmg": 28,
		"ap": 6,
		"min_range": 1, "max_range": 1,
		"hit_bonus": -5,
		"ranged": false,
		"two_handed": true, "ignores_shield": true,
		"actions": ["downward_strike", "roundhouse"],
		"fatigue": 14, "price": 200, "sprite": "war_axe", "art": "war_axe",
		"desc": "Two-handed. Splits shields: the target's shield defense does not count. Slow and hard to land.",
	},
	"woodcutter_axe": {
		"name": "Woodcutter's axe",
		"family": "axe",
		"min_dmg": 14, "max_dmg": 22,
		"ap": 5,
		"min_range": 1, "max_range": 1,
		"hit_bonus": -5,
		"ranged": false,
		"two_handed": true,
		"actions": ["downward_strike", "roundhouse"],
		"fatigue": 12, "price": 60, "sprite": "war_axe", "art": "undead_bearded_axe", "art_tint": "iron", "picture": "woodcutter_axe",
		"desc": "A felling axe from the woodpile: two-handed, cheap and heavy, and it swings wide.",
	},
	"bow": {
		"name": "Bow",
		"family": "bow",
		"min_dmg": 9, "max_dmg": 14,
		"ap": 5,
		"min_range": 2, "max_range": 6,
		"hit_bonus": 0,
		"ranged": true,
		"two_handed": true,
		"fatigue": 4, "price": 70, "sprite": "bow", "art": "shortbow",
		"desc": "Shoots from 2 to 6 tiles. Loses accuracy from 4 tiles on.",
	},
	"longbow": {
		"name": "Longbow",
		"family": "bow",
		"min_dmg": 14, "max_dmg": 22,
		"ap": 5,
		"min_range": 2, "max_range": 7,
		"hit_bonus": 5,
		"ranged": true,
		"two_handed": true,
		"fatigue": 5, "price": 280, "sprite": "longbow", "art": "shortbow", "picture": "longbow",
		"desc": "Shoots from 2 to 7 tiles, with more force. Loses accuracy from 4 tiles on.",
	},
	"greatsword": {
		"name": "Greatsword",
		"family": "sword",
		"min_dmg": 22, "max_dmg": 34,
		"ap": 6,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"two_handed": true,
		"actions": ["slash", "overhead_cut"],
		"fatigue": 14, "price": 360, "sprite": "greatsword", "art": "greatsword",
		"desc": "Two-handed sword: huge, accurate blows, but slow.",
	},
	"dagger": {
		"name": "Dagger",
		"family": "dagger",
		"min_dmg": 7, "max_dmg": 12,
		"ap": 3,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 10,
		"ranged": false,
		"fatigue": 2, "price": 40, "sprite": "dagger", "art": "dagger",
		"desc": "Quick and cheap: 3 AP a stab. Each blow is weak, so armor takes more off it.",
	},
	"club": {
		"name": "Club",
		"family": "mace",
		"min_dmg": 9, "max_dmg": 14,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"fatigue": 4, "price": 30, "sprite": "club", "art": "club",
		"desc": "A cudgel of hard wood. Cheap, and it does the job.",
	},
	"cleaver": {
		"name": "Cleaver",
		"family": "cleaver",
		"min_dmg": 11, "max_dmg": 17,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"fatigue": 4, "price": 50, "sprite": "cleaver", "art": "cleaver",
		"desc": "A butcher's cleaver taken to war. Cheap and brutal.",
	},
	"hammer": {
		"name": "War hammer",
		"family": "mace",
		"min_dmg": 11, "max_dmg": 18,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"pierce": 1,
		"fatigue": 6, "price": 120, "sprite": "club", "art": "hammer",
		"desc": "Its head punches through mail. Ignores 1 point of armor.",
	},
	"flail": {
		"name": "Flail",
		"family": "flail",
		"min_dmg": 11, "max_dmg": 18,
		"ap": 5,
		"min_range": 1, "max_range": 1,
		"hit_bonus": -5,
		"ranged": false,
		"ignores_shield": true,
		"fatigue": 7, "price": 130, "sprite": "club", "art": "flail",
		"desc": "The chain swings around shields: the target's shield defense does not count. Clumsy.",
	},
	# The owner, 2026-12-18: man-made mauls, three tiers (the mallet, the war maul, the knight's maul below). Until their
	# own pictures are cut (weapons_prompts.md, sheet C) they borrow the war axe's frames and the war hammer's picture, as
	# the orc mauls do.
	"mallet": {
		"name": "Mallet",
		"family": "mace",
		"min_dmg": 13, "max_dmg": 20,
		"ap": 5,
		"min_range": 1, "max_range": 1,
		"hit_bonus": -5,
		"ranged": false,
		"two_handed": true,
		"pierce": 1,
		"fatigue": 11, "price": 65, "sprite": "club", "art": "war_axe", "art_tint": "iron", "picture": "mallet",
		"desc": "The great wooden mallet that drives fence posts and palisade stakes: two-handed, cheap and heavy. Ignores 1 point of armor.",
	},
	"war_maul": {
		"name": "War maul",
		"family": "mace",
		"min_dmg": 16, "max_dmg": 25,
		"ap": 6,
		"min_range": 1, "max_range": 1,
		"hit_bonus": -5,
		"ranged": false,
		"two_handed": true,
		"pierce": 2,
		"fatigue": 13, "price": 200, "sprite": "club", "art": "war_axe", "picture": "war_maul",
		"desc": "A block of iron on a long ash haft, two-handed. Crushes through mail: ignores 2 points of armor.",
	},
	"crossbow": {
		"name": "Crossbow",
		"family": "crossbow",
		"min_dmg": 14, "max_dmg": 21,
		"ap": 6,
		"min_range": 2, "max_range": 6,
		"hit_bonus": 5,
		"ranged": true,
		"two_handed": true,
		"pierce": 2,
		"fatigue": 8, "price": 180, "sprite": "bow", "art": "crossbow",
		"desc": "Shoots from 2 to 6 tiles. Slow to reload, but the bolt hits hard and ignores 2 points of armor.",
	},
	# ---- Step 23b: masterwork weapons, the late game's. "late": sold only in cities and castles from Hard times on
	# (WorldState.stage), worn only by the deadly and legendary warbands (Combatant.upgrade_gear). Their pictures are
	# the common ones in bright steel ("art_tint": "fine") until they have their own.
	"knights_sword": {
		"name": "Knight's sword",
		"family": "sword",
		"min_dmg": 21, "max_dmg": 35,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 10,
		"ranged": false,
		"fatigue": 5, "price": 620, "sprite": "broadsword", "art": "short_sword", "art_tint": "fine", "picture": "knights_sword", "late": true,
		"desc": "A smith's masterpiece, light and long, balanced a finger from the guard. Hits often and hard.",
	},
	"partisan": {
		"name": "Partisan",
		"family": "spear",
		"min_dmg": 23, "max_dmg": 35,
		"ap": 5,
		"min_range": 1, "max_range": 2,
		"hit_bonus": 10,
		"ranged": false,
		"two_handed": true,
		"actions": ["thrust", "spearwall", "sweep"],
		"fatigue": 11, "price": 640, "sprite": "war_spear", "art": "spear", "art_tint": "fine", "picture": "partisan", "late": true,
		"desc": "A broad, winged blade on an ash pole, two-handed. Reaches 2 tiles, and the wings catch what it misses.",
	},
	"dane_axe": {
		"name": "Dane axe",
		"family": "axe",
		"min_dmg": 27, "max_dmg": 43,
		"ap": 6,
		"min_range": 1, "max_range": 1,
		"hit_bonus": -5,
		"ranged": false,
		"two_handed": true, "ignores_shield": true,
		"actions": ["downward_strike", "roundhouse"],
		"fatigue": 15, "price": 680, "sprite": "war_axe", "art": "war_axe", "art_tint": "fine", "picture": "dane_axe", "late": true,
		"desc": "A long-hafted axe with a thin, wide bit, two-handed. Splits shields and helmets alike: the target's shield defense does not count.",
	},
	# (Step 33a: the battle axe is Professional now, sold from the start, no longer late; it stays here with its kin.)
	"battle_axe": {
		"name": "Battle axe",
		"family": "axe",
		"min_dmg": 20, "max_dmg": 31,
		"ap": 5,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"fatigue": 6, "price": 380, "sprite": "axe", "art": "hand_axe", "art_tint": "fine", "picture": "battle_axe",
		"desc": "A one-handed axe of good steel with a bearded bit. As heavy-hitting as an axe gets with a shield.",
	},
	"war_bow": {
		"name": "War bow",
		"family": "bow",
		"min_dmg": 18, "max_dmg": 27,
		"ap": 5,
		"min_range": 2, "max_range": 7,
		"hit_bonus": 5,
		"ranged": true,
		"two_handed": true,
		"pierce": 1,
		"fatigue": 6, "price": 600, "sprite": "longbow", "art": "shortbow", "art_tint": "fine", "picture": "war_bow", "late": true,
		"desc": "A yew bow as tall as its archer and a hard pull. Shoots from 2 to 7 tiles; its bodkins ignore 1 point of armor.",
	},
	"arbalest": {
		"name": "Arbalest",
		"family": "crossbow",
		"min_dmg": 21, "max_dmg": 33,
		"ap": 6,
		"min_range": 2, "max_range": 7,
		"hit_bonus": 5,
		"ranged": true,
		"two_handed": true,
		"pierce": 3,
		"fatigue": 10, "price": 640, "sprite": "bow", "art": "crossbow", "art_tint": "fine", "picture": "arbalest", "late": true,
		"desc": "A steel-bowed crossbow wound with a windlass. Shoots from 2 to 7 tiles, and the bolt ignores 3 points of armor.",
	},
	"morning_star": {
		"name": "Morning star",
		"family": "mace",
		"min_dmg": 18, "max_dmg": 27,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"pierce": 2,
		"fatigue": 7, "price": 520, "sprite": "club", "art": "undead_flanged_mace", "art_tint": "fine", "picture": "morning_star", "late": true,
		"desc": "A spiked iron ball on a steel haft. Crushes and punches through mail: ignores 2 points of armor.",
	},
	"knights_maul": {
		"name": "Knight's maul",
		"family": "mace",
		"min_dmg": 25, "max_dmg": 39,
		"ap": 6,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"two_handed": true,
		"pierce": 4,
		"fatigue": 14, "price": 700, "sprite": "club", "art": "war_axe", "art_tint": "fine", "picture": "knights_maul", "late": true,
		"desc": "A smith's masterpiece: a steel head with a crushing face and a back spike, on a haft banded with steel, two-handed. Balanced for its weight, and it ignores 4 points of armor.",
	},
	"rondel_dagger": {
		"name": "Rondel dagger",
		"family": "dagger",
		"min_dmg": 14, "max_dmg": 23,
		"ap": 3,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 15,
		"ranged": false,
		"pierce": 2,
		"fatigue": 2, "price": 460, "sprite": "dagger", "art": "dagger", "art_tint": "fine", "picture": "rondel_dagger", "late": true,
		"desc": "A stiff, square blade made for the gaps in plate. Quick and sure, and ignores 2 points of armor.",
	},
	# ---- Step 23c: named pieces, one of each in a whole campaign ("unique"; Game.found_uniques). Never sold: found in the
	# hoard of a deadly or legendary lair, or carried by the chief of a deadly or legendary warband (who always drops
	# it). "story": a line of who made or carried it, shown in its tooltip. Pictures: the masterwork's, gilded.
	"mercy_of_saint_ilse": {
		"name": "Mercy of Saint Ilse",
		"family": "sword",
		"min_dmg": 25, "max_dmg": 41,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 12,
		"ranged": false,
		"fatigue": 5, "price": 1200, "sprite": "broadsword", "art": "short_sword", "art_tint": "gilded", "picture": "mercy_of_saint_ilse",
		"unique": true, "loot_only": true,
		"desc": "A knight's sword, light for its length and never out of true.",
		"story": "A temple sword, its blade etched with the hundred names of those it spared. Pilgrims still kneel when it passes.",
	},
	"the_toll_taker": {
		"name": "The Toll-taker", "faction": "orc",
		"family": "axe",
		"min_dmg": 25, "max_dmg": 35,
		"ap": 6,
		"min_range": 1, "max_range": 1,
		"hit_bonus": -5,
		"ranged": false,
		"two_handed": true, "ignores_shield": true,
		"actions": ["downward_strike", "roundhouse"],
		"fatigue": 15, "price": 1300, "sprite": "war_axe", "art": "war_axe", "art_tint": "gilded", "picture": "the_toll_taker",
		"unique": true, "loot_only": true,
		"desc": "A two-handed axe with a bit as wide as a man's chest. Splits shields: the target's shield defense does not count.",
		"story": "An orc warchief took one coin from every village it passed and nailed it to the haft. There are four hundred and twelve.",
	},
	"the_long_answer": {
		"name": "The Long Answer",
		"family": "spear",
		"min_dmg": 28, "max_dmg": 41,
		"ap": 5,
		"min_range": 1, "max_range": 2,
		"hit_bonus": 12,
		"ranged": false,
		"two_handed": true,
		"actions": ["thrust", "spearwall", "sweep"],
		"fatigue": 10, "price": 1200, "sprite": "war_spear", "art": "spear", "art_tint": "gilded", "picture": "the_long_answer",
		"unique": true, "loot_only": true,
		"desc": "A winged spear on a black ash pole, two-handed. Reaches 2 tiles.",
		"story": "A border lord's reply to every herald who came to ask for his land. He never had to send another.",
	},
	"herons_neck": {
		"name": "Heron's Neck",
		"family": "bow",
		"min_dmg": 21, "max_dmg": 32,
		"ap": 5,
		"min_range": 2, "max_range": 8,
		"hit_bonus": 8,
		"ranged": true,
		"two_handed": true,
		"pierce": 1,
		"fatigue": 6, "price": 1200, "sprite": "longbow", "art": "shortbow", "art_tint": "gilded", "picture": "herons_neck",
		"unique": true, "loot_only": true,
		"desc": "A pale, thin bow that shoots from 2 to 8 tiles; its arrows ignore 1 point of armor.",
		"story": "A marsh hermit strung it with a grey heron's sinew. No bow made since has shot as far.",
	},
	"bell_of_the_barrow": {
		"name": "Bell of the Barrow", "faction": "undead",
		"family": "mace",
		"min_dmg": 15, "max_dmg": 22,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"pierce": 3,
		"fatigue": 7, "price": 1200, "sprite": "club", "art": "undead_flanged_mace", "art_tint": "gilded", "picture": "bell_of_the_barrow",
		"unique": true, "loot_only": true,
		"desc": "A bronze head on an iron haft, ringing faintly at every blow. Ignores 3 points of armor.",
		"story": "Cast from the bell of a temple under the hills. They say the dead wake at its ring, and fall at its stroke.",
	},
	"the_last_word": {
		"name": "The Last Word",
		"family": "dagger",
		"min_dmg": 16, "max_dmg": 28,
		"ap": 3,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 20,
		"ranged": false,
		"pierce": 3,
		"fatigue": 2, "price": 1100, "sprite": "dagger", "art": "dagger", "art_tint": "gilded", "picture": "the_last_word",
		"unique": true, "loot_only": true,
		"desc": "A slim rondel with a gilded guard. Very sure, and ignores 3 points of armor.",
		"story": "Three kings were stabbed with it, each by the man who would be the next. The fourth had it melted down; this is the copy.",
	},
	"the_magistrate": {
		"name": "The Magistrate",
		"family": "crossbow",
		"min_dmg": 25, "max_dmg": 39,
		"ap": 6,
		"min_range": 2, "max_range": 7,
		"hit_bonus": 8,
		"ranged": true,
		"two_handed": true,
		"pierce": 3,
		"fatigue": 10, "price": 1300, "sprite": "bow", "art": "crossbow", "art_tint": "gilded", "picture": "the_magistrate",
		"unique": true, "loot_only": true,
		"desc": "A steel crossbow with a judge's seal on the stock. Shoots from 2 to 7 tiles; the bolt ignores 3 points of armor.",
		"story": "A city's judge kept it by his bench and handed down sentences from the window. Nobody ever appealed.",
	},
	# ---- Faction weapons: carried by orcs, goblins and the undead. "loot_only": markets never sell them,
	# but the company can take them from the field, use them and sell them.
	"orc_cleaver": {
		"name": "Orc cleaver",
		"family": "cleaver",
		"min_dmg": 14, "max_dmg": 21,
		"ap": 5,
		"min_range": 1, "max_range": 1,
		"hit_bonus": -5,
		"ranged": false,
		"fatigue": 6, "price": 90, "sprite": "cleaver", "picture": "orc_cleaver", "art": "orc_cleaver", "loot_only": true, "faction": "orc",
		"desc": "A slab of black iron with an edge. Hits hard, misses often.",
	},
	"orc_axe": {
		"name": "Orc axe",
		"family": "axe",
		"min_dmg": 15, "max_dmg": 23,
		"ap": 5,
		"min_range": 1, "max_range": 1,
		"hit_bonus": -5,
		"ranged": false,
		"fatigue": 7, "price": 120, "sprite": "axe", "picture": "orc_axe", "art": "orc_axe", "loot_only": true, "faction": "orc",
		"desc": "A crescent of crude iron on a thick haft. Heavier than a common axe.",
	},
	"spiked_club": {
		"name": "Spiked club",
		"family": "mace",
		"min_dmg": 11, "max_dmg": 18,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"pierce": 1,
		"fatigue": 5, "price": 45, "sprite": "club", "picture": "spiked_club", "art": "orc_spiked_club", "loot_only": true, "faction": "orc",
		"desc": "Iron spikes driven through a knotted club. Ignores 1 point of armor.",
	},

	"goblin_shiv": {
		"name": "Goblin shiv",
		"family": "dagger",
		"min_dmg": 7, "max_dmg": 11,
		"ap": 3,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 10,
		"ranged": false,
		"fatigue": 2, "price": 25, "sprite": "dagger", "picture": "goblin_shiv", "art": "goblin_shiv", "loot_only": true, "faction": "goblin",
		"desc": "A jagged little blade. Quick: three stabs a turn standing still.",
	},
	"goblin_spear": {
		"name": "Goblin spear",
		"family": "spear",
		"min_dmg": 8, "max_dmg": 12,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 10,
		"ranged": false,
		"fatigue": 3, "price": 35, "sprite": "spear", "picture": "goblin_spear", "art": "goblin_spear", "loot_only": true, "faction": "goblin",
		"desc": "A crooked pole with a scrap-iron point.",
	},
	"goblin_sickle": {
		"name": "Goblin sickle",
		"family": "dagger",
		"min_dmg": 8, "max_dmg": 13,
		"ap": 3,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"fatigue": 2, "price": 30, "sprite": "dagger", "picture": "goblin_sickle", "art": "goblin_sickle", "loot_only": true, "faction": "goblin",
		"desc": "A rusty reaping hook, sharpened for throats. 3 AP a cut.",
	},
	"goblin_bow": {
		"name": "Goblin bow",
		"family": "bow",
		"min_dmg": 7, "max_dmg": 11,
		"ap": 4,
		"min_range": 2, "max_range": 5,
		"hit_bonus": 0,
		"ranged": true,
		"two_handed": true,
		"fatigue": 3, "price": 35, "sprite": "bow", "picture": "goblin_bow", "art": "goblin_bow", "loot_only": true, "faction": "goblin",
		"desc": "A small bow strung with gut. Weak, but quick to draw. Shoots from 2 to 5 tiles.",
	},
	"rusted_sword": {
		"name": "Rusted sword",
		"family": "sword",
		"min_dmg": 9, "max_dmg": 14,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"fatigue": 4, "price": 30, "sprite": "sword", "picture": "rusted_sword", "art": "undead_rusted_sword", "loot_only": true, "faction": "undead",
		"desc": "An old grave-sword, pitted with rust. Still cuts.",
	},
	"old_spear": {
		"name": "Barrow spear",
		"family": "spear",
		"min_dmg": 8, "max_dmg": 13,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 10,
		"ranged": false,
		"fatigue": 4, "price": 30, "sprite": "spear", "picture": "old_spear", "art": "undead_old_spear", "loot_only": true, "faction": "undead",
		"desc": "A spear from a barrow, its shaft black with age.",
	},
	"bearded_axe": {
		"name": "Bearded axe",
		"family": "axe",
		"min_dmg": 12, "max_dmg": 19,
		"ap": 5,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"ignores_shield": true,
		"fatigue": 6, "price": 170, "sprite": "axe", "picture": "bearded_axe", "art": "undead_bearded_axe", "loot_only": true, "faction": "undead",
		"desc": "An old northern axe whose long beard hooks shields aside: the target's shield defense does not count.",
	},
	"flanged_mace": {
		"name": "Flanged mace",
		"family": "mace",
		"min_dmg": 12, "max_dmg": 18,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"pierce": 2,
		"fatigue": 7, "price": 180, "sprite": "club", "picture": "flanged_mace", "art": "undead_flanged_mace", "loot_only": true, "faction": "undead",
		"desc": "Iron flanges that crush through mail. Ignores 2 points of armor.",
	},
	# ---- Step 23f: each faction's own gear (the owner, 2026-12-15: "We should never give them man made stuff"). Four grades,
	# each faction's ladder in UPGRADES: low (the kits' own), middle, high and legendary ("late": deadly and legendary
	# warbands only). "faction": who made it; an orc, goblin or undead only ever wears its own (Combatant.upgrade_gear).
	# The pictures are borrowed from the nearest piece ("art", "art_tint") until each is painted.
	# Orcs: heavy, crude, hard-hitting.
	"orc_hewer": {"name": "Black-iron hewer", "family": "axe", "min_dmg": 17, "max_dmg": 26, "ap": 5, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "fatigue": 7, "price": 320, "sprite": "axe", "picture": "orc_hewer", "art": "orc_axe", "art_tint": "iron",
		"loot_only": true, "faction": "orc", "desc": "A war-chief's axe forged from a whole cart of black iron. Hits very hard, misses often."},
	"orc_skullreaver": {"name": "Skullreaver", "family": "axe", "min_dmg": 20, "max_dmg": 29, "ap": 5, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "fatigue": 8, "price": 640, "sprite": "axe", "picture": "orc_skullreaver", "art": "orc_axe", "art_tint": "gilded",
		"loot_only": true, "faction": "orc", "late": true, "desc": "A crescent of blackened steel with a skull hammered flat on each side. An orc smith's life work."},
	"orc_ironclub": {"name": "Iron-banded club", "family": "mace", "min_dmg": 13, "max_dmg": 20, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "pierce": 1, "fatigue": 6, "price": 130, "sprite": "club", "picture": "orc_ironclub", "art": "orc_spiked_club", "art_tint": "iron",
		"loot_only": true, "faction": "orc", "desc": "A knotted club bound in iron bands, spikes and all. Ignores 1 point of armor."},
	"orc_skullcrusher": {"name": "Skull-crusher", "family": "mace", "min_dmg": 15, "max_dmg": 22, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "pierce": 2, "fatigue": 7, "price": 330, "sprite": "club", "picture": "orc_skullcrusher", "art": "orc_spiked_club", "art_tint": "fine",
		"loot_only": true, "faction": "orc", "desc": "An iron ball on a thick haft, studded with nails. Ignores 2 points of armor."},
	"orc_bonebreaker": {"name": "Bonebreaker", "family": "mace", "min_dmg": 17, "max_dmg": 25, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "pierce": 3, "fatigue": 8, "price": 620, "sprite": "club", "picture": "orc_bonebreaker", "art": "orc_spiked_club", "art_tint": "gilded",
		"loot_only": true, "faction": "orc", "late": true, "desc": "A maul of black iron with a jaw-bone for a guard. Ignores 3 points of armor."},
	"orc_great_cleaver": {"name": "Orc great cleaver", "family": "cleaver", "min_dmg": 18, "max_dmg": 27, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "fatigue": 9, "price": 260, "sprite": "axe", "art": "war_axe", "art_tint": "iron",
		"picture": "orc_great_cleaver", "loot_only": true, "faction": "orc", "desc": "A cleaver as long as a man, swung with both hands. Two-handed."},
	"orc_headtaker": {"name": "Headtaker", "family": "cleaver", "min_dmg": 21, "max_dmg": 31, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "fatigue": 10, "price": 440, "sprite": "axe", "art": "war_axe", "art_tint": "fine",
		"picture": "orc_headtaker",
		"loot_only": true, "faction": "orc", "desc": "A two-handed blade of black iron, notched for every chief it has beheaded. Two-handed."},
	"orc_gutripper": {"name": "Gutripper", "family": "cleaver", "min_dmg": 24, "max_dmg": 35, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "fatigue": 11, "price": 720, "sprite": "axe", "art": "war_axe", "art_tint": "gilded",
		"picture": "orc_gutripper",
		"loot_only": true, "faction": "orc", "late": true, "desc": "A warchief's great blade, hooked at the end to pull out what it opens. Two-handed."},
	# Step 23h-4: the orcs' weapons of many kinds (the owner, 2026-12-15: "Factions should never have only one type of weapon").
	# Each line on its own four grades (UPGRADES): cleavers (wide blows, the deepest cuts), axes (steadier), hammers (less
	# damage, through armor), and two-handed cleavers, axes (they split shields, as the war axe) and mauls. Pictures borrowed.
	"orc_butcher_slab": {"name": "Butcher's slab", "family": "cleaver", "min_dmg": 15, "max_dmg": 24, "ap": 5, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "fatigue": 7, "price": 220, "sprite": "cleaver", "picture": "orc_butcher_slab", "art": "orc_cleaver", "art_tint": "iron",
		"loot_only": true, "faction": "orc", "desc": "A cleaver as broad as a spade, for carving cattle or men. Hits hard, misses often."},
	"orc_flaying_cleaver": {"name": "Flaying cleaver", "family": "cleaver", "min_dmg": 16, "max_dmg": 27, "ap": 5, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "fatigue": 7, "price": 400, "sprite": "cleaver", "picture": "orc_flaying_cleaver", "art": "orc_cleaver", "art_tint": "fine",
		"loot_only": true, "faction": "orc", "desc": "A long cleaver with a hooked tip for peeling hide. Its blows go deep, when they land."},
	"orc_maw_cleaver": {"name": "Maw of the Clan", "family": "cleaver", "min_dmg": 18, "max_dmg": 31, "ap": 5, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "fatigue": 8, "price": 660, "sprite": "cleaver", "picture": "orc_maw_cleaver", "art": "orc_cleaver", "art_tint": "gilded",
		"loot_only": true, "faction": "orc", "late": true, "desc": "A clan's war-cleaver, its back toothed like a jaw. Every chief who carried it died with it in hand."},
	"orc_crescent_axe": {"name": "Black crescent", "family": "axe", "min_dmg": 18, "max_dmg": 28, "ap": 5, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "fatigue": 8, "price": 460, "sprite": "axe", "picture": "orc_crescent_axe", "art": "orc_axe", "art_tint": "fine",
		"loot_only": true, "faction": "orc", "desc": "A moon-shaped axe of black iron, ground sharp on both horns. Hits very hard."},
	"orc_stone_hammer": {"name": "Stone hammer", "family": "mace", "min_dmg": 10, "max_dmg": 16, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "pierce": 2, "fatigue": 6, "price": 70, "sprite": "club", "picture": "orc_stone_hammer", "art": "hammer", "art_tint": "iron",
		"loot_only": true, "faction": "orc", "desc": "A river stone lashed to a haft with wet hide that dried hard. Ignores 2 points of armor."},
	"orc_pick_hammer": {"name": "Iron pick-hammer", "family": "mace", "min_dmg": 12, "max_dmg": 18, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "pierce": 3, "fatigue": 7, "price": 240, "sprite": "club", "picture": "orc_pick_hammer", "art": "hammer", "art_tint": "iron",
		"loot_only": true, "faction": "orc", "desc": "A miner's pick beaten into a war hammer, a spike behind the head. Ignores 3 points of armor."},
	"orc_rivet_driver": {"name": "Rivet-driver", "family": "mace", "min_dmg": 14, "max_dmg": 20, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "pierce": 4, "fatigue": 7, "price": 420, "sprite": "club", "picture": "orc_rivet_driver", "art": "hammer", "art_tint": "fine",
		"loot_only": true, "faction": "orc", "desc": "A smith's hammer with a square face that drives mail rings into flesh. Ignores 4 points of armor."},
	"orc_anvilfist": {"name": "Anvilfist", "family": "mace", "min_dmg": 16, "max_dmg": 23, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "pierce": 5, "fatigue": 8, "price": 680, "sprite": "club", "picture": "orc_anvilfist", "art": "hammer", "art_tint": "gilded",
		"loot_only": true, "faction": "orc", "late": true, "desc": "The horn of a stolen anvil on an iron haft. Plate folds under it: ignores 5 points of armor."},
	"orc_bonesplitter": {"name": "Bonesplitter", "family": "cleaver", "min_dmg": 22, "max_dmg": 33, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "fatigue": 10, "price": 560, "sprite": "axe", "art": "war_axe", "art_tint": "fine",
		"picture": "orc_bonesplitter",
		"loot_only": true, "faction": "orc", "desc": "A great cleaver with a spine of iron as thick as a finger, for cutting through the bone. Two-handed."},
	"orc_great_axe": {"name": "Orc great axe", "family": "axe", "min_dmg": 17, "max_dmg": 26, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "ignores_shield": true, "actions": ["downward_strike", "roundhouse"],
		"fatigue": 12, "price": 240, "sprite": "war_axe", "picture": "orc_great_axe", "art": "war_axe", "art_tint": "iron",
		"loot_only": true, "faction": "orc", "desc": "A crude, heavy war axe on a haft of oak. Two-handed. Splits shields: the target's shield defense does not count."},
	"orc_twin_moon_axe": {"name": "Twin-moon axe", "family": "axe", "min_dmg": 20, "max_dmg": 29, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "ignores_shield": true, "actions": ["downward_strike", "roundhouse"],
		"fatigue": 13, "price": 420, "sprite": "war_axe", "picture": "orc_twin_moon_axe", "art": "war_axe", "art_tint": "iron",
		"loot_only": true, "faction": "orc", "desc": "Two crescent bits back to back, so no swing is wasted. Two-handed. Splits shields."},
	"orc_chieftains_axe": {"name": "Chieftain's axe", "family": "axe", "min_dmg": 22, "max_dmg": 32, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "ignores_shield": true, "actions": ["downward_strike", "roundhouse"],
		"fatigue": 14, "price": 580, "sprite": "war_axe", "picture": "orc_chieftains_axe", "art": "war_axe", "art_tint": "fine",
		"loot_only": true, "faction": "orc", "desc": "A great axe hung with the beads of every clan it brought to heel. Two-handed. Splits shields."},
	"orc_worldsplitter": {"name": "Worldsplitter", "family": "axe", "min_dmg": 25, "max_dmg": 36, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "ignores_shield": true, "actions": ["downward_strike", "roundhouse"],
		"fatigue": 15, "price": 780, "sprite": "war_axe", "picture": "orc_worldsplitter", "art": "war_axe", "art_tint": "gilded",
		"loot_only": true, "faction": "orc", "late": true, "desc": "The orcs say it split the mountain their first clan was born in. Two-handed. Splits shields."},
	"orc_maul": {"name": "Orc maul", "family": "mace", "min_dmg": 16, "max_dmg": 24, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "pierce": 2, "fatigue": 12, "price": 220, "sprite": "club", "art": "war_axe", "art_tint": "iron", "picture": "orc_maul",
		"loot_only": true, "faction": "orc", "desc": "A stump of hardwood bound in iron on a long haft. Two-handed. Ignores 2 points of armor."},
	"orc_iron_maul": {"name": "Iron-shod maul", "family": "mace", "min_dmg": 19, "max_dmg": 28, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "pierce": 3, "fatigue": 13, "price": 400, "sprite": "club", "art": "war_axe", "art_tint": "fine", "picture": "orc_iron_maul",
		"loot_only": true, "faction": "orc", "desc": "A block of black iron the size of a head, on a haft of ash. Two-handed. Ignores 3 points of armor."},
	"orc_rams_head_maul": {"name": "Ram's-head maul", "family": "mace", "min_dmg": 21, "max_dmg": 31, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "pierce": 4, "fatigue": 14, "price": 560, "sprite": "club", "art": "war_axe", "art_tint": "fine", "picture": "orc_rams_head_maul",
		"loot_only": true, "faction": "orc", "desc": "A maul cast in the shape of a ram's skull, horns and all. Two-handed. Ignores 4 points of armor."},
	"orc_gatebreaker": {"name": "Gatebreaker", "family": "mace", "min_dmg": 24, "max_dmg": 35, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "pierce": 5, "fatigue": 15, "price": 780, "sprite": "club", "art": "war_axe", "art_tint": "gilded", "picture": "orc_gatebreaker",
		"loot_only": true, "faction": "orc", "late": true, "desc": "A warchief's maul that once broke a castle's gate in three blows. Two-handed. Ignores 5 points of armor."},
	# Goblins: light, quick, scavenged and cruel.
	"goblin_notched_knife": {"name": "Notched knife", "family": "dagger", "min_dmg": 8, "max_dmg": 13, "ap": 3, "min_range": 1, "max_range": 1,
		"hit_bonus": 10, "ranged": false, "fatigue": 2, "price": 90, "sprite": "dagger", "picture": "goblin_notched_knife", "art": "goblin_shiv", "art_tint": "iron",
		"loot_only": true, "faction": "goblin", "desc": "A long knife with a saw-toothed back. Quick: three stabs a turn standing still."},
	"goblin_hookblade": {"name": "Hookblade", "family": "dagger", "min_dmg": 9, "max_dmg": 14, "ap": 3, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "fatigue": 2, "price": 100, "sprite": "dagger", "picture": "goblin_hookblade", "art": "goblin_sickle", "art_tint": "iron",
		"loot_only": true, "faction": "goblin", "desc": "A sickle beaten into a hook with an inner edge. 3 AP a cut."},
	"goblin_wyrmtooth": {"name": "Wyrmtooth knife", "family": "dagger", "min_dmg": 10, "max_dmg": 15, "ap": 3, "min_range": 1, "max_range": 1,
		"hit_bonus": 10, "ranged": false, "pierce": 1, "fatigue": 2, "price": 280, "sprite": "dagger", "picture": "goblin_wyrmtooth", "art": "goblin_shiv", "art_tint": "fine",
		"loot_only": true, "faction": "goblin", "desc": "A blade of a cave-lizard's tooth on a bone grip. Ignores 1 point of armor."},
	"goblin_nightblade": {"name": "Night-blade", "family": "dagger", "min_dmg": 11, "max_dmg": 17, "ap": 3, "min_range": 1, "max_range": 1,
		"hit_bonus": 10, "ranged": false, "pierce": 2, "fatigue": 2, "price": 560, "sprite": "dagger", "picture": "goblin_nightblade", "art": "goblin_shiv", "art_tint": "gilded",
		"loot_only": true, "faction": "goblin", "late": true, "desc": "A black blade that drinks the light, made for the boss's own hand. Ignores 2 points of armor."},
	"goblin_hook_spear": {"name": "Hook spear", "family": "spear", "min_dmg": 10, "max_dmg": 15, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 10, "ranged": false, "fatigue": 3, "price": 110, "sprite": "spear", "picture": "goblin_hook_spear", "art": "goblin_spear", "art_tint": "iron",
		"loot_only": true, "faction": "goblin", "desc": "A pole with a barbed iron hook, for pulling riders down."},
	"goblin_barbed_pike": {"name": "Barbed pike", "family": "spear", "min_dmg": 12, "max_dmg": 18, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 10, "ranged": false, "fatigue": 4, "price": 300, "sprite": "spear", "picture": "goblin_barbed_pike", "art": "goblin_spear", "art_tint": "fine",
		"loot_only": true, "faction": "goblin", "desc": "A short pike with barbs that tear on the way out."},
	"goblin_kings_sting": {"name": "King's sting", "family": "spear", "min_dmg": 14, "max_dmg": 21, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 10, "ranged": false, "pierce": 1, "fatigue": 4, "price": 600, "sprite": "spear", "picture": "goblin_kings_sting", "art": "goblin_spear", "art_tint": "gilded",
		"loot_only": true, "faction": "goblin", "late": true, "desc": "The goblin king's own spear, its point a stolen dagger blade. Ignores 1 point of armor."},
	"goblin_recurve_bow": {"name": "Recurve bow", "family": "bow", "min_dmg": 9, "max_dmg": 14, "ap": 4, "min_range": 2, "max_range": 5,
		"hit_bonus": 0, "ranged": true, "two_handed": true, "fatigue": 3, "price": 110, "sprite": "bow", "picture": "goblin_recurve_bow", "art": "goblin_bow", "art_tint": "iron",
		"loot_only": true, "faction": "goblin", "desc": "A small bow bent back on itself, quick and sharper than it looks. Shoots from 2 to 5 tiles."},
	"goblin_barbed_bow": {"name": "Barb-arrow bow", "family": "bow", "min_dmg": 11, "max_dmg": 17, "ap": 4, "min_range": 2, "max_range": 6,
		"hit_bonus": 0, "ranged": true, "two_handed": true, "fatigue": 3, "price": 300, "sprite": "bow", "picture": "goblin_barbed_bow", "art": "goblin_bow", "art_tint": "fine",
		"loot_only": true, "faction": "goblin", "desc": "Shoots barbed arrows that stay in the wound. Shoots from 2 to 6 tiles."},
	"goblin_widowmaker": {"name": "Widowmaker", "family": "bow", "min_dmg": 13, "max_dmg": 20, "ap": 4, "min_range": 2, "max_range": 6,
		"hit_bonus": 5, "ranged": true, "two_handed": true, "fatigue": 4, "price": 600, "sprite": "bow", "picture": "goblin_widowmaker", "art": "goblin_bow", "art_tint": "gilded",
		"loot_only": true, "faction": "goblin", "late": true, "desc": "A black bow strung with a wyvern's sinew, quick and deadly sure. Shoots from 2 to 6 tiles."},
	"goblin_crank_bow": {"name": "Crank crossbow", "family": "crossbow", "min_dmg": 12, "max_dmg": 19, "ap": 6, "min_range": 2, "max_range": 6,
		"hit_bonus": 0, "ranged": true, "two_handed": true, "fatigue": 5, "price": 160, "sprite": "crossbow", "picture": "goblin_crank_bow", "art": "crossbow", "art_tint": "iron",
		"loot_only": true, "faction": "goblin", "desc": "A goblin crossbow wound by a crank, for arms too weak to span it. Shoots from 2 to 6 tiles."},
	"goblin_spitfire": {"name": "Spitfire crossbow", "family": "crossbow", "min_dmg": 14, "max_dmg": 22, "ap": 6, "min_range": 2, "max_range": 6,
		"hit_bonus": 0, "ranged": true, "two_handed": true, "pierce": 1, "fatigue": 6, "price": 360, "sprite": "crossbow", "picture": "goblin_spitfire", "art": "crossbow", "art_tint": "fine",
		"loot_only": true, "faction": "goblin", "desc": "A crossbow with a steel lath stolen from a wagon spring. Shoots from 2 to 6 tiles; ignores 1 point of armor."},
	"goblin_deathwhistle": {"name": "Deathwhistle", "family": "crossbow", "min_dmg": 17, "max_dmg": 26, "ap": 6, "min_range": 2, "max_range": 7,
		"hit_bonus": 0, "ranged": true, "two_handed": true, "pierce": 2, "fatigue": 6, "price": 620, "sprite": "crossbow", "picture": "goblin_deathwhistle", "art": "crossbow", "art_tint": "gilded",
		"loot_only": true, "faction": "goblin", "late": true, "desc": "Its bolts are bored to whistle in flight. Shoots from 2 to 7 tiles; ignores 2 points of armor."},
	# Step 23h-5: the goblins' weapons of many kinds, each line on its own four grades (UPGRADES): the sickle and the crank
	# crossbow lines made whole, small swords, and two-handed polearms (they reach 2 tiles and sweep). Pictures borrowed.
	"goblin_gutting_hook": {"name": "Gutting hook", "family": "dagger", "min_dmg": 10, "max_dmg": 16, "ap": 3, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "pierce": 1, "fatigue": 2, "price": 300, "sprite": "dagger", "picture": "goblin_gutting_hook", "art": "goblin_sickle", "art_tint": "fine",
		"loot_only": true, "faction": "goblin", "desc": "A hooked blade with a second edge inside the curve, for opening bellies. 3 AP a cut; ignores 1 point of armor."},
	"goblin_reapers_grin": {"name": "Reaper's Grin", "family": "dagger", "min_dmg": 12, "max_dmg": 18, "ap": 3, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "pierce": 2, "fatigue": 2, "price": 560, "sprite": "dagger", "picture": "goblin_reapers_grin", "art": "goblin_sickle", "art_tint": "gilded",
		"loot_only": true, "faction": "goblin", "late": true, "desc": "A black sickle shaped like a smile, said to have reaped a whole village in a night. Ignores 2 points of armor."},
	"goblin_ratcatcher": {"name": "Rat-catcher crossbow", "family": "crossbow", "min_dmg": 15, "max_dmg": 24, "ap": 6, "min_range": 2, "max_range": 6,
		"hit_bonus": 0, "ranged": true, "two_handed": true, "pierce": 2, "fatigue": 6, "price": 480, "sprite": "crossbow", "picture": "goblin_ratcatcher", "art": "crossbow", "art_tint": "fine",
		"loot_only": true, "faction": "goblin", "desc": "A goblin crossbow with a double crank and an iron stirrup. Shoots from 2 to 6 tiles; ignores 2 points of armor."},
	"goblin_scrap_sword": {"name": "Scrap sword", "family": "sword", "min_dmg": 9, "max_dmg": 14, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 5, "ranged": false, "fatigue": 3, "price": 40, "sprite": "sword", "picture": "goblin_scrap_sword", "art": "short_sword", "art_tint": "iron",
		"loot_only": true, "faction": "goblin", "desc": "A broken sword ground down to a goblin's size, the grip wrapped in rag."},
	"goblin_sawback": {"name": "Sawback sword", "family": "sword", "min_dmg": 10, "max_dmg": 16, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 5, "ranged": false, "fatigue": 3, "price": 170, "sprite": "sword", "picture": "goblin_sawback", "art": "short_sword", "art_tint": "iron",
		"loot_only": true, "faction": "goblin", "desc": "A short sword with teeth filed along its back, to saw what the edge only cut."},
	"goblin_fang_sword": {"name": "Fang sword", "family": "sword", "min_dmg": 12, "max_dmg": 18, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 5, "ranged": false, "pierce": 1, "fatigue": 3, "price": 340, "sprite": "sword", "picture": "goblin_fang_sword", "art": "short_sword", "art_tint": "fine",
		"loot_only": true, "faction": "goblin", "desc": "A curved blade cut from a cave-wyrm's fang, harder than iron. Ignores 1 point of armor."},
	"goblin_grinning_edge": {"name": "Grinning Edge", "family": "sword", "min_dmg": 14, "max_dmg": 21, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 10, "ranged": false, "pierce": 1, "fatigue": 3, "price": 600, "sprite": "sword", "picture": "goblin_grinning_edge", "art": "short_sword", "art_tint": "gilded",
		"loot_only": true, "faction": "goblin", "late": true, "desc": "A knight's sword cut down to goblin length, its guard bent into a grin. Very sure; ignores 1 point of armor."},
	"goblin_pole_cleaver": {"name": "Pole-cleaver", "family": "polearm", "min_dmg": 10, "max_dmg": 16, "ap": 5, "min_range": 1, "max_range": 2,
		"hit_bonus": 5, "ranged": false, "two_handed": true, "actions": ["strike", "pull_down", "sweep"], "fatigue": 5, "price": 60,
		"sprite": "spear", "picture": "goblin_pole_cleaver", "art": "goblin_spear", "art_tint": "iron",
		"loot_only": true, "faction": "goblin", "desc": "A butcher's cleaver nailed to a long pole. Two-handed; reaches 2 tiles and sweeps legs."},
	"goblin_crows_beak": {"name": "Crow's beak", "family": "polearm", "min_dmg": 12, "max_dmg": 19, "ap": 5, "min_range": 1, "max_range": 2,
		"hit_bonus": 5, "ranged": false, "two_handed": true, "actions": ["strike", "pull_down", "sweep"], "fatigue": 6, "price": 220,
		"sprite": "spear", "picture": "goblin_crows_beak", "art": "goblin_spear", "art_tint": "iron",
		"loot_only": true, "faction": "goblin", "desc": "A long pole with a hooked iron beak for dragging riders down. Two-handed; reaches 2 tiles."},
	"goblin_gutting_glaive": {"name": "Gutting glaive", "family": "polearm", "min_dmg": 14, "max_dmg": 22, "ap": 5, "min_range": 1, "max_range": 2,
		"hit_bonus": 5, "ranged": false, "two_handed": true, "actions": ["strike", "pull_down", "sweep"], "fatigue": 7, "price": 400,
		"sprite": "spear", "picture": "goblin_gutting_glaive", "art": "goblin_spear", "art_tint": "fine",
		"loot_only": true, "faction": "goblin", "desc": "A curved blade on a pole twice a goblin's height, hooked at the back. Two-handed; reaches 2 tiles."},
	"goblin_moonhook": {"name": "Moonhook", "family": "polearm", "min_dmg": 17, "max_dmg": 26, "ap": 5, "min_range": 1, "max_range": 2,
		"hit_bonus": 5, "ranged": false, "two_handed": true, "pierce": 1, "actions": ["strike", "pull_down", "sweep"], "fatigue": 7, "price": 660,
		"sprite": "spear", "picture": "goblin_moonhook", "art": "goblin_spear", "art_tint": "gilded",
		"loot_only": true, "faction": "goblin", "late": true, "desc": "A crescent of pale steel on a black pole, the goblin king's own. Two-handed; reaches 2 tiles; ignores 1 point of armor."},
	# The undead: the grave-gear of a forgotten legion and the barrow kings.
	"barrow_blade": {"name": "Barrow blade", "family": "sword", "min_dmg": 12, "max_dmg": 18, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 5, "ranged": false, "fatigue": 4, "price": 120, "sprite": "sword", "picture": "barrow_blade", "art": "undead_rusted_sword", "art_tint": "iron",
		"loot_only": true, "faction": "undead", "desc": "A sword laid in a barrow with its lord, dark but still keen."},
	"legion_sword": {"name": "Legion sword", "family": "sword", "min_dmg": 14, "max_dmg": 21, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 5, "ranged": false, "fatigue": 4, "price": 300, "sprite": "sword", "picture": "legion_sword", "art": "undead_rusted_sword", "art_tint": "fine",
		"loot_only": true, "faction": "undead", "desc": "The short, broad sword of a legion nobody remembers, of a steel nobody makes."},
	"grave_kings_blade": {"name": "Grave-king's blade", "family": "sword", "min_dmg": 17, "max_dmg": 26, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 5, "ranged": false, "fatigue": 5, "price": 620, "sprite": "sword", "picture": "grave_kings_blade", "art": "undead_rusted_sword", "art_tint": "gilded",
		"loot_only": true, "faction": "undead", "late": true, "desc": "A king's sword from under the hill, cold to the touch even in summer."},
	"legion_spear": {"name": "Legion spear", "family": "spear", "min_dmg": 10, "max_dmg": 16, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 10, "ranged": false, "fatigue": 4, "price": 110, "sprite": "spear", "picture": "legion_spear", "art": "undead_old_spear", "art_tint": "iron",
		"loot_only": true, "faction": "undead", "desc": "A legionary's spear, its shaft replaced by something that is not quite wood."},
	"barrow_pike": {"name": "Barrow pike", "family": "spear", "min_dmg": 13, "max_dmg": 20, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 10, "ranged": false, "fatigue": 5, "price": 300, "sprite": "spear", "picture": "barrow_pike", "art": "undead_old_spear", "art_tint": "fine",
		"loot_only": true, "faction": "undead", "desc": "A short pike of the barrow guard, its blade leaf-shaped and black."},
	"deathless_spear": {"name": "Deathless spear", "family": "spear", "min_dmg": 15, "max_dmg": 23, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 10, "ranged": false, "pierce": 1, "fatigue": 5, "price": 620, "sprite": "spear", "picture": "deathless_spear", "art": "undead_old_spear", "art_tint": "gilded",
		"loot_only": true, "faction": "undead", "late": true, "desc": "A spear that has outlived a hundred bearers. Ignores 1 point of armor."},
	"draugr_war_axe": {"name": "Draugr war axe", "family": "axe", "min_dmg": 15, "max_dmg": 23, "ap": 5, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "ignores_shield": true, "fatigue": 7, "price": 320, "sprite": "axe", "picture": "draugr_war_axe", "art": "undead_bearded_axe", "art_tint": "fine",
		"loot_only": true, "faction": "undead", "desc": "A long-bearded axe of a draugr's grave, inlaid with dead silver: the target's shield defense does not count."},
	"draugr_doom_axe": {"name": "Doom axe", "family": "axe", "min_dmg": 18, "max_dmg": 27, "ap": 5, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "ignores_shield": true, "fatigue": 8, "price": 640, "sprite": "axe", "picture": "draugr_doom_axe", "art": "undead_bearded_axe", "art_tint": "gilded",
		"loot_only": true, "faction": "undead", "late": true, "desc": "A barrow king's axe, said to have split the last shield of a kingdom: the target's shield defense does not count."},
	"barrow_maul": {"name": "Barrow maul", "family": "mace", "min_dmg": 14, "max_dmg": 21, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "pierce": 3, "fatigue": 8, "price": 330, "sprite": "club", "picture": "barrow_maul", "art": "undead_flanged_mace", "art_tint": "fine",
		"loot_only": true, "faction": "undead", "desc": "A heavy flanged maul of the barrow guard. Ignores 3 points of armor."},
	"deathknell": {"name": "Deathknell", "family": "mace", "min_dmg": 16, "max_dmg": 24, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "pierce": 4, "fatigue": 8, "price": 640, "sprite": "club", "picture": "deathknell", "art": "undead_flanged_mace", "art_tint": "gilded",
		"loot_only": true, "faction": "undead", "late": true, "desc": "A mace whose every blow rings like a funeral bell. Ignores 4 points of armor."},
	"barrow_greatsword": {"name": "Barrow greatsword", "family": "sword", "min_dmg": 19, "max_dmg": 28, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "two_handed": true, "fatigue": 9, "price": 380, "sprite": "sword", "picture": "barrow_greatsword", "art": "greatsword", "art_tint": "iron",
		"loot_only": true, "faction": "undead", "desc": "A champion's two-handed sword, buried with him and drawn again. Two-handed."},
	"draugr_kingsword": {"name": "Draugr kingsword", "family": "sword", "min_dmg": 22, "max_dmg": 33, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "two_handed": true, "fatigue": 10, "price": 700, "sprite": "sword", "picture": "draugr_kingsword", "art": "greatsword", "art_tint": "gilded",
		"loot_only": true, "faction": "undead", "late": true, "desc": "A great sword of the first draugr kings, as long as a grave is deep. Two-handed."},
	# Step 23h-6: the undead's weapons of many kinds, each line on its own four grades (UPGRADES): the axe, mace and
	# greatsword lines made whole, and the draugr's two-handed long axes. (Their thrown pila are with the thrown weapons.)
	"draugr_rime_axe": {"name": "Rime axe", "family": "axe", "min_dmg": 16, "max_dmg": 25, "ap": 5, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "ignores_shield": true, "fatigue": 7, "price": 460, "sprite": "axe", "picture": "draugr_rime_axe", "art": "undead_bearded_axe", "art_tint": "fine",
		"loot_only": true, "faction": "undead", "desc": "A bearded axe furred with a frost that never melts: the target's shield defense does not count."},
	"mourning_mace": {"name": "Mourning mace", "family": "mace", "min_dmg": 15, "max_dmg": 23, "ap": 4, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "pierce": 3, "fatigue": 8, "price": 460, "sprite": "club", "picture": "mourning_mace", "art": "undead_flanged_mace", "art_tint": "fine",
		"loot_only": true, "faction": "undead", "desc": "A flanged mace wound in black funeral cloth. Ignores 3 points of armor."},
	"rusted_greatsword": {"name": "Rusted greatsword", "family": "sword", "min_dmg": 16, "max_dmg": 24, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "two_handed": true, "fatigue": 8, "price": 120, "sprite": "sword", "picture": "rusted_greatsword", "art": "greatsword", "art_tint": "iron",
		"loot_only": true, "faction": "undead", "desc": "A long grave-sword eaten by rust, still heavy enough to split a man. Two-handed."},
	"gravewarden_sword": {"name": "Gravewarden's sword", "family": "sword", "min_dmg": 20, "max_dmg": 30, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": 0, "ranged": false, "two_handed": true, "fatigue": 10, "price": 520, "sprite": "sword", "picture": "gravewarden_sword", "art": "greatsword", "art_tint": "fine",
		"loot_only": true, "faction": "undead", "desc": "The blade of those who guard the barrow doors, its edge kept keen by the dead. Two-handed."},
	"barrow_long_axe": {"name": "Barrow long-axe", "family": "axe", "min_dmg": 17, "max_dmg": 26, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "ignores_shield": true, "actions": ["downward_strike", "roundhouse"],
		"fatigue": 12, "price": 240, "sprite": "war_axe", "picture": "barrow_long_axe", "art": "undead_bearded_axe", "art_tint": "iron",
		"loot_only": true, "faction": "undead", "desc": "A northern axe on a haft as tall as a man, black with grave earth. Two-handed. Splits shields: the target's shield defense does not count."},
	"draugr_broad_axe": {"name": "Draugr broad-axe", "family": "axe", "min_dmg": 20, "max_dmg": 29, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "ignores_shield": true, "actions": ["downward_strike", "roundhouse"],
		"fatigue": 13, "price": 420, "sprite": "war_axe", "picture": "draugr_broad_axe", "art": "undead_bearded_axe", "art_tint": "iron",
		"loot_only": true, "faction": "undead", "desc": "A wide axe-blade inlaid with dead silver, buried with a jarl. Two-handed. Splits shields."},
	"wights_axe": {"name": "Wight's axe", "family": "axe", "min_dmg": 22, "max_dmg": 32, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "ignores_shield": true, "actions": ["downward_strike", "roundhouse"],
		"fatigue": 14, "price": 580, "sprite": "war_axe", "picture": "wights_axe", "art": "undead_bearded_axe", "art_tint": "fine",
		"loot_only": true, "faction": "undead", "desc": "Its haft is cold to the touch even in summer, and it hums near the living. Two-handed. Splits shields."},
	"hels_harvest": {"name": "Hel's Harvest", "family": "axe", "min_dmg": 25, "max_dmg": 36, "ap": 6, "min_range": 1, "max_range": 1,
		"hit_bonus": -5, "ranged": false, "two_handed": true, "ignores_shield": true, "actions": ["downward_strike", "roundhouse"],
		"fatigue": 15, "price": 780, "sprite": "war_axe", "picture": "hels_harvest", "art": "undead_bearded_axe", "art_tint": "gilded",
		"loot_only": true, "faction": "undead", "late": true, "desc": "A great axe said to have reaped the first draugr for the grave. Two-handed. Splits shields."},
	"bone_bow": {"name": "Bone bow", "family": "bow", "min_dmg": 8, "max_dmg": 13, "ap": 5, "min_range": 2, "max_range": 6,
		"hit_bonus": 0, "ranged": true, "two_handed": true, "fatigue": 4, "price": 40, "sprite": "bow", "picture": "bone_bow", "art": "goblin_bow", "art_tint": "iron",
		"loot_only": true, "faction": "undead", "desc": "A bow of yellowed bone strung with grave-cord. Shoots from 2 to 6 tiles."},
	"barrow_bow": {"name": "Barrow bow", "family": "bow", "min_dmg": 10, "max_dmg": 15, "ap": 5, "min_range": 2, "max_range": 6,
		"hit_bonus": 0, "ranged": true, "two_handed": true, "fatigue": 4, "price": 120, "sprite": "bow", "picture": "barrow_bow", "art": "goblin_bow", "art_tint": "fine",
		"loot_only": true, "faction": "undead", "desc": "A black yew bow from a barrow, as strong as the day it was buried. Shoots from 2 to 6 tiles."},
	"legion_bow": {"name": "Legion bow", "family": "bow", "min_dmg": 12, "max_dmg": 18, "ap": 5, "min_range": 2, "max_range": 7,
		"hit_bonus": 0, "ranged": true, "two_handed": true, "fatigue": 5, "price": 300, "sprite": "bow", "art": "orc_horn_bow", "art_tint": "iron", "picture": "legion_bow",
		"loot_only": true, "faction": "undead", "desc": "The composite bow of the forgotten legion's archers. Shoots from 2 to 7 tiles."},
	"wraith_bow": {"name": "Wraith bow", "family": "bow", "min_dmg": 14, "max_dmg": 21, "ap": 5, "min_range": 2, "max_range": 7,
		"hit_bonus": 5, "ranged": true, "two_handed": true, "pierce": 1, "fatigue": 5, "price": 620, "sprite": "bow", "art": "orc_horn_bow", "art_tint": "gilded",
		"picture": "wraith_bow",
		"loot_only": true, "faction": "undead", "late": true, "desc": "A pale bow whose arrows make no sound. Shoots from 2 to 7 tiles; ignores 1 point of armor."},
	# ---- Step 33c: the new weapons on every path (WEAPON_PATHS), each grade a clear step (docs/todo.md, step 33): the
	# Common's damage times 1.25, 1.55, 1.95 and 2.3 up the grades (thrown: three). Pictures borrowed, tinted by grade,
	# until painted (iron, plain, steel, fine, gilded); the figures swing their type's borrowed clip (the two-handed
	# flails the war axe's frames, as the mauls).
	"arming_sword": {"name": "Arming sword", "family": "sword", "min_dmg": 14, "max_dmg": 22, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false, "fatigue": 4, "price": 170, "sprite": "sword", "art": "short_sword", "picture": "arming_sword", "desc": "A knight's sidearm made for any soldier: a straight blade, a cross guard, a wheel pommel. Quick and sure."},
	"longsword": {"name": "Longsword", "family": "sword", "min_dmg": 14, "max_dmg": 22, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false, "two_handed": true, "actions": ["slash", "overhead_cut"], "fatigue": 12, "price": 88, "sprite": "greatsword", "art": "greatsword", "art_tint": "iron", "picture": "longsword", "desc": "A hand-and-a-half blade, gripped in both hands. Long reach of arm, plain steel, no frills. Two-handed."},
	"bastard_sword": {"name": "Bastard sword", "family": "sword", "min_dmg": 18, "max_dmg": 28, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false, "two_handed": true, "actions": ["slash", "overhead_cut"], "fatigue": 13, "price": 170, "sprite": "greatsword", "art": "greatsword", "picture": "bastard_sword", "desc": "A long blade with a grip long enough for two hands and a waisted ricasso. Two-handed, and it cuts deep."},
	"zweihander": {"name": "Zweihander", "family": "sword", "min_dmg": 27, "max_dmg": 43, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": 10, "ranged": false, "two_handed": true, "actions": ["slash", "overhead_cut"], "fatigue": 15, "price": 620, "sprite": "greatsword", "art": "greatsword", "art_tint": "fine", "picture": "zweihander", "late": true, "desc": "A sword as tall as its bearer, with parrying hooks below the guard. A master's weapon for breaking pike lines. Two-handed."},
	"the_bridge_warden": {"name": "The Bridge-Warden", "family": "sword", "min_dmg": 32, "max_dmg": 51, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": 15, "ranged": false, "two_handed": true, "actions": ["slash", "overhead_cut"], "fatigue": 15, "price": 1200, "sprite": "greatsword", "art": "greatsword", "art_tint": "gilded", "picture": "the_bridge_warden", "unique": true, "loot_only": true, "desc": "A great two-handed sword, its blade nicked along both edges. Two-handed.", "story": "A sergeant held the old toll bridge with it from dusk to dawn against a whole warband. In the morning the river ran red and he was still standing."},
	"boar_spear": {"name": "Boar spear", "family": "spear", "min_dmg": 11, "max_dmg": 18, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 10, "ranged": false, "fatigue": 4, "price": 170, "sprite": "spear", "art": "spear", "picture": "boar_spear", "desc": "A broad leaf head with a crossbar behind it, so a charging beast cannot run up the shaft."},
	"winged_spear": {"name": "Winged spear", "family": "spear", "min_dmg": 14, "max_dmg": 22, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 10, "ranged": false, "fatigue": 5, "price": 340, "sprite": "spear", "art": "spear", "art_tint": "steel", "picture": "winged_spear", "desc": "A soldier's spear with two lugs below the head that catch a parry and hold a foe off."},
	"ox_tongue_spear": {"name": "Ox-tongue spear", "family": "spear", "min_dmg": 18, "max_dmg": 27, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 15, "ranged": false, "fatigue": 5, "price": 620, "sprite": "spear", "art": "spear", "art_tint": "fine", "picture": "ox_tongue_spear", "late": true, "desc": "A long, broad, tapering head like an ox's tongue, of fine steel on a light shaft."},
	"the_last_boar": {"name": "The Last Boar", "family": "spear", "min_dmg": 21, "max_dmg": 32, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 20, "ranged": false, "fatigue": 5, "price": 1200, "sprite": "spear", "art": "spear", "art_tint": "gilded", "picture": "the_last_boar", "unique": true, "loot_only": true, "desc": "A winged spear blackened by smoke, its crossbar carved with tusks.", "story": "A swineherd's daughter killed the great boar of the Hollow Wood with it, the beast that had eaten three hunters. She kept the spear and never herded pigs again."},
	"pitchfork": {"name": "Pitchfork", "family": "spear", "min_dmg": 12, "max_dmg": 18, "ap": 5, "min_range": 1, "max_range": 2, "hit_bonus": 10, "ranged": false, "two_handed": true, "actions": ["thrust", "spearwall", "sweep"], "fatigue": 9, "price": 72, "sprite": "war_spear", "art": "spear", "art_tint": "iron", "picture": "pitchfork", "desc": "A hay fork with its tines straightened and sharpened. Cheap, and it keeps a raider at two tines' length. Two-handed; reaches 2 tiles."},
	"ranseur": {"name": "Ranseur", "family": "spear", "min_dmg": 19, "max_dmg": 28, "ap": 5, "min_range": 1, "max_range": 2, "hit_bonus": 10, "ranged": false, "two_handed": true, "actions": ["thrust", "spearwall", "sweep"], "fatigue": 11, "price": 340, "sprite": "war_spear", "art": "spear", "art_tint": "steel", "picture": "ranseur", "desc": "A long spear head with two hooked wings that trap a blade and turn a thrust aside. Two-handed; reaches 2 tiles."},
	"horsemans_axe": {"name": "Horseman's axe", "family": "axe", "min_dmg": 16, "max_dmg": 25, "ap": 5, "min_range": 1, "max_range": 1, "hit_bonus": 0, "ranged": false, "fatigue": 5, "price": 170, "sprite": "axe", "art": "hand_axe", "picture": "horsemans_axe", "desc": "A light axe with a narrow bit and a spike behind, made to be swung from the saddle. Steadier than a woodsman's."},
	"captains_axe": {"name": "Captain's axe", "family": "axe", "min_dmg": 25, "max_dmg": 39, "ap": 5, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false, "fatigue": 6, "price": 620, "sprite": "axe", "art": "hand_axe", "art_tint": "fine", "picture": "captains_axe", "late": true, "desc": "A bearded axe of patterned steel with a brass-bound haft, carried by those who lead from the front."},
	"grandmothers_axe": {"name": "Grandmother's Axe", "family": "axe", "min_dmg": 30, "max_dmg": 46, "ap": 5, "min_range": 1, "max_range": 1, "hit_bonus": 10, "ranged": false, "fatigue": 6, "price": 1200, "sprite": "axe", "art": "hand_axe", "art_tint": "gilded", "picture": "grandmothers_axe", "unique": true, "loot_only": true, "desc": "A plain hand axe, its haft worn smooth and dark by one pair of hands for fifty years.", "story": "When raiders came to Millbrook, an old widow stood in her doorway with the axe she split kindling with. Eleven came; none went home. Her grandchildren still argue over who may carry it."},
	"broad_axe": {"name": "Broad axe", "family": "axe", "min_dmg": 22, "max_dmg": 34, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": -5, "ranged": false, "two_handed": true, "ignores_shield": true, "actions": ["downward_strike", "roundhouse"], "fatigue": 14, "price": 340, "sprite": "war_axe", "art": "war_axe", "art_tint": "steel", "picture": "broad_axe", "desc": "A two-handed axe with a wide, flat bit, made for hewing beams and kept for hewing men. Splits shields: the target's shield defense does not count."},
	"treefall": {"name": "Treefall", "family": "axe", "min_dmg": 32, "max_dmg": 51, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false, "two_handed": true, "ignores_shield": true, "actions": ["downward_strike", "roundhouse"], "fatigue": 15, "price": 1200, "sprite": "war_axe", "art": "war_axe", "art_tint": "gilded", "picture": "treefall", "unique": true, "loot_only": true, "desc": "A forester's great axe with a bit as long as a forearm. Splits shields: the target's shield defense does not count. Two-handed.", "story": "The forester of Greywood cut down the oak gates of a robber lord's keep with it in three strokes. They say the lord surrendered at the second."},
	"chopper": {"name": "Chopper", "family": "cleaver", "min_dmg": 14, "max_dmg": 21, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 0, "ranged": false, "fatigue": 4, "price": 170, "sprite": "cleaver", "art": "cleaver", "picture": "chopper", "desc": "A heavy butcher's chopper with a spine as thick as a thumb. Made for bone, and it finds it."},
	"falchion": {"name": "Falchion", "family": "cleaver", "min_dmg": 17, "max_dmg": 26, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 0, "ranged": false, "fatigue": 5, "price": 340, "sprite": "cleaver", "art": "cleaver", "art_tint": "steel", "picture": "falchion", "desc": "A broad, single-edged blade that widens toward the point: a cleaver made into a soldier's sword."},
	"grand_messer": {"name": "Grand messer", "family": "cleaver", "min_dmg": 21, "max_dmg": 33, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false, "fatigue": 5, "price": 620, "sprite": "cleaver", "art": "cleaver", "art_tint": "fine", "picture": "grand_messer", "late": true, "desc": "A long war knife of fine steel with a nail guard, the burghers' sword. Its cuts open a man like a sack."},
	"the_butcher_of_veyle": {"name": "The Butcher of Veyle", "family": "cleaver", "min_dmg": 25, "max_dmg": 39, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 10, "ranged": false, "fatigue": 5, "price": 1200, "sprite": "cleaver", "art": "cleaver", "art_tint": "gilded", "picture": "the_butcher_of_veyle", "unique": true, "loot_only": true, "desc": "A broad cleaver with a hole in the blade for hanging it on its hook.", "story": "When the town of Veyle was sacked, its butcher held the door of his shop for a day and a night. The mercenaries who took the town paid his widow for the cleaver."},
	"butchers_great_cleaver": {"name": "Butcher's great cleaver", "family": "cleaver", "min_dmg": 15, "max_dmg": 23, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": -5, "ranged": false, "two_handed": true, "fatigue": 9, "price": 90, "sprite": "axe", "art": "war_axe", "art_tint": "iron", "picture": "butchers_great_cleaver", "desc": "The great cleaver that splits whole carcasses in the slaughterhouse, swung with both hands. Two-handed."},
	"great_cleaver": {"name": "Great cleaver", "family": "cleaver", "min_dmg": 19, "max_dmg": 29, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": -5, "ranged": false, "two_handed": true, "fatigue": 10, "price": 170, "sprite": "axe", "art": "war_axe", "picture": "great_cleaver", "desc": "A cleaver's blade as long as a leg on a two-handed grip, forged for war. Two-handed."},
	"war_knife": {"name": "War knife", "family": "cleaver", "min_dmg": 23, "max_dmg": 36, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": -5, "ranged": false, "two_handed": true, "fatigue": 11, "price": 340, "sprite": "axe", "art": "war_axe", "art_tint": "steel", "picture": "war_knife", "desc": "A two-handed single-edged blade with a knife's grip lengthened for both hands. Two-handed."},
	"kriegsmesser": {"name": "Kriegsmesser", "family": "cleaver", "min_dmg": 29, "max_dmg": 45, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": 0, "ranged": false, "two_handed": true, "fatigue": 11, "price": 620, "sprite": "axe", "art": "war_axe", "art_tint": "fine", "picture": "kriegsmesser", "late": true, "desc": "The two-handed messer of the mercenary companies: a broad curved blade of fine steel that leaves wounds no surgeon closes. Two-handed."},
	"red_harvest": {"name": "Red Harvest", "family": "cleaver", "min_dmg": 34, "max_dmg": 53, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false, "two_handed": true, "fatigue": 12, "price": 1200, "sprite": "axe", "art": "war_axe", "art_tint": "gilded", "picture": "red_harvest", "unique": true, "loot_only": true, "desc": "A two-handed war knife with a blade like a scythe's, and a captain's seal on the pommel. Two-handed.", "story": "A free company's captain named it for the summer she spent hired by both sides of one war. She was paid twice, and neither side was left to complain."},
	"billhook": {"name": "Billhook", "family": "polearm", "min_dmg": 11, "max_dmg": 17, "ap": 5, "min_range": 1, "max_range": 2, "hit_bonus": 5, "ranged": false, "two_handed": true, "fatigue": 9, "price": 68, "sprite": "war_spear", "art": "spear", "art_tint": "iron", "picture": "billhook", "desc": "The hedger's hooked blade on a long pole: it cuts, and its hook drags a man off his feet. Two-handed; reaches 2 tiles."},
	"voulge": {"name": "Voulge", "family": "polearm", "min_dmg": 14, "max_dmg": 21, "ap": 5, "min_range": 1, "max_range": 2, "hit_bonus": 5, "ranged": false, "two_handed": true, "fatigue": 10, "price": 170, "sprite": "war_spear", "art": "spear", "picture": "voulge", "desc": "A long cleaver blade bound to a pole, its top sharpened to a point. Two-handed; reaches 2 tiles."},
	"glaive": {"name": "Glaive", "family": "polearm", "min_dmg": 17, "max_dmg": 26, "ap": 5, "min_range": 1, "max_range": 2, "hit_bonus": 5, "ranged": false, "two_handed": true, "fatigue": 11, "price": 340, "sprite": "war_spear", "art": "spear", "art_tint": "steel", "picture": "glaive", "desc": "A great knife blade on a pole, with a hook on its back to catch reins and shields. Two-handed; reaches 2 tiles."},
	"halberd": {"name": "Halberd", "family": "polearm", "min_dmg": 21, "max_dmg": 33, "ap": 5, "min_range": 1, "max_range": 2, "hit_bonus": 10, "ranged": false, "two_handed": true, "fatigue": 11, "price": 620, "sprite": "war_spear", "art": "spear", "art_tint": "fine", "picture": "halberd", "late": true, "desc": "An axe blade, a spike and a hook on one steel-strapped haft: the foot soldier's answer to the knight. Two-handed; reaches 2 tiles."},
	"the_ferry_hook": {"name": "The Ferry Hook", "family": "polearm", "min_dmg": 25, "max_dmg": 39, "ap": 5, "min_range": 1, "max_range": 2, "hit_bonus": 15, "ranged": false, "two_handed": true, "fatigue": 12, "price": 1200, "sprite": "war_spear", "art": "spear", "art_tint": "gilded", "picture": "the_ferry_hook", "unique": true, "loot_only": true, "desc": "A bill with a hook worn bright, on a haft of black bog oak. Two-handed; reaches 2 tiles.", "story": "At the ford of Hesk a ferryman pulled a usurper from his horse with it and held him under until the river had its toll. The ford has had no king since."},
	"war_mace": {"name": "War mace", "family": "mace", "min_dmg": 14, "max_dmg": 22, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 0, "ranged": false, "pierce": 1, "fatigue": 6, "price": 340, "sprite": "club", "art": "undead_flanged_mace", "art_tint": "steel", "picture": "war_mace", "desc": "A flanged iron head on an iron haft, made to bend plate rather than cut it. Ignores 1 point of armor."},
	"the_bishops_rod": {"name": "The Bishop's Rod", "family": "mace", "min_dmg": 21, "max_dmg": 32, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 10, "ranged": false, "pierce": 3, "fatigue": 7, "price": 1200, "sprite": "club", "art": "undead_flanged_mace", "art_tint": "gilded", "picture": "the_bishops_rod", "unique": true, "loot_only": true, "desc": "A gilded mace with a cross for its head. Ignores 3 points of armor.", "story": "A fighting bishop swore never to shed a drop of blood, so he carried this. He kept his oath through four wars and broke a great many bones."},
	"great_hammer": {"name": "Great hammer", "family": "mace", "min_dmg": 20, "max_dmg": 31, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": -5, "ranged": false, "two_handed": true, "pierce": 3, "fatigue": 13, "price": 340, "sprite": "club", "art": "war_axe", "art_tint": "steel", "picture": "great_hammer", "desc": "A two-handed war hammer with a square face and a beak behind. Ignores 3 points of armor."},
	"anvil_song": {"name": "Anvil-Song", "family": "mace", "min_dmg": 30, "max_dmg": 46, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false, "two_handed": true, "pierce": 5, "fatigue": 14, "price": 1200, "sprite": "club", "art": "war_axe", "art_tint": "gilded", "picture": "anvil_song", "unique": true, "loot_only": true, "desc": "A smith's sledge with a head worn into a cup. Two-handed; ignores 5 points of armor.", "story": "A village smith forged swords for the lord who burned his forge. He came to collect the price with this, and every helm it met rang like his anvil."},
	# Step 46d: the first Chudo-Yudo's, one of three ("tale": never found anywhere else; "path": the line it belongs to, at whose end the named piece already stands).
	"kladenets": {"name": "The Kladenets", "family": "sword", "min_dmg": 28, "max_dmg": 45, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 15, "ranged": false, "fatigue": 4, "price": 1700, "sprite": "broadsword", "art": "short_sword", "art_tint": "gilded", "picture": "kladenets", "unique": true, "loot_only": true, "tale": true, "path": "sword", "desc": "A broad straight sword that is always a little warm, and a little ahead of the hand that holds it.", "story": "The grandmothers of the East know of a sword that lies under something large and waits for whoever moves it. They all agree it cuts by itself. It does not. It only makes it feel as if you had meant to."},
	"bogatyrs_mace": {"name": "The Bogatyr's Mace", "family": "mace", "min_dmg": 33, "max_dmg": 51, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false, "two_handed": true, "pierce": 6, "fatigue": 14, "price": 1700, "sprite": "club", "art": "war_axe", "art_tint": "gilded", "picture": "bogatyrs_mace", "unique": true, "loot_only": true, "tale": true, "path": "two_handed_blunt", "desc": "An iron pear on a haft of black oak, as long as a tall man's leg. Two-handed; ignores 6 points of armor.", "story": "Three brothers had it forged three times. Twice the eldest threw it up at the clouds, held out his knee for it to fall on, and it broke. The third time his knee did."},	"ball_and_chain": {"name": "Ball and chain", "family": "flail", "min_dmg": 9, "max_dmg": 14, "ap": 5, "min_range": 1, "max_range": 1, "hit_bonus": -5, "ranged": false, "ignores_shield": true, "fatigue": 6, "price": 56, "sprite": "club", "art": "flail", "art_tint": "iron", "picture": "ball_and_chain", "desc": "An iron ball on a short chain and a wooden handle. Clumsy, cheap, and it swings around shields."},
	"spiked_flail": {"name": "Spiked flail", "family": "flail", "min_dmg": 14, "max_dmg": 22, "ap": 5, "min_range": 1, "max_range": 1, "hit_bonus": -5, "ranged": false, "ignores_shield": true, "fatigue": 7, "price": 340, "sprite": "club", "art": "flail", "art_tint": "steel", "picture": "spiked_flail", "desc": "A spiked iron ball on a forged chain, the handle bound in steel. It swings around shields."},
	"twin_flail": {"name": "Twin flail", "family": "flail", "min_dmg": 18, "max_dmg": 27, "ap": 5, "min_range": 1, "max_range": 1, "hit_bonus": 0, "ranged": false, "ignores_shield": true, "fatigue": 8, "price": 620, "sprite": "club", "art": "flail", "art_tint": "fine", "picture": "twin_flail", "late": true, "desc": "Two spiked heads on two chains from one steel handle: where one is parried, the other lands."},
	"the_penitent": {"name": "The Penitent", "family": "flail", "min_dmg": 21, "max_dmg": 32, "ap": 5, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false, "ignores_shield": true, "fatigue": 8, "price": 1200, "sprite": "club", "art": "flail", "art_tint": "gilded", "picture": "the_penitent", "unique": true, "loot_only": true, "desc": "A flail of three knotted chains ending in iron weights. It swings around shields.", "story": "The brothers of a scourging order carried it in their processions for a hundred years. The last of them took it to war and did his penance on others."},
	"threshing_flail": {"name": "Threshing flail", "family": "flail", "min_dmg": 14, "max_dmg": 22, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": -10, "ranged": false, "two_handed": true, "ignores_shield": true, "fatigue": 11, "price": 88, "sprite": "club", "art": "war_axe", "art_tint": "iron", "picture": "threshing_flail", "desc": "The farmer's flail: a long handle and a swinging wooden club bound with leather. It swings around shields. Two-handed."},
	"war_flail": {"name": "War flail", "family": "flail", "min_dmg": 18, "max_dmg": 28, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": -10, "ranged": false, "two_handed": true, "ignores_shield": true, "fatigue": 12, "price": 170, "sprite": "club", "art": "war_axe", "picture": "war_flail", "desc": "A threshing flail made for war: its swingle shod with iron bands and studs. It swings around shields. Two-handed."},
	"great_flail": {"name": "Great flail", "family": "flail", "min_dmg": 22, "max_dmg": 34, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": -10, "ranged": false, "two_handed": true, "ignores_shield": true, "fatigue": 13, "price": 340, "sprite": "club", "art": "war_axe", "art_tint": "steel", "picture": "great_flail", "desc": "A long two-handed haft with a heavy spiked bar on a chain. It swings around shields. Two-handed."},
	"knights_flail": {"name": "Knight's flail", "family": "flail", "min_dmg": 27, "max_dmg": 43, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": -5, "ranged": false, "two_handed": true, "ignores_shield": true, "fatigue": 13, "price": 620, "sprite": "club", "art": "war_axe", "art_tint": "fine", "picture": "knights_flail", "late": true, "desc": "A steel two-handed flail with a flanged weight, made by an armourer who knew where plate gives. It swings around shields. Two-handed."},
	"threshing_day": {"name": "Threshing Day", "family": "flail", "min_dmg": 32, "max_dmg": 51, "ap": 6, "min_range": 1, "max_range": 1, "hit_bonus": 0, "ranged": false, "two_handed": true, "ignores_shield": true, "fatigue": 14, "price": 1200, "sprite": "club", "art": "war_axe", "art_tint": "gilded", "picture": "threshing_day", "unique": true, "loot_only": true, "desc": "A war flail with a swingle of black iron, its handle notched once for each manor burned. It swings around shields. Two-handed.", "story": "The leader of the great peasant rising carried it from village to village. When the knights came, they found the peasants had learned to thresh more than wheat."},
	"seax": {"name": "Seax", "family": "dagger", "min_dmg": 9, "max_dmg": 15, "ap": 3, "min_range": 1, "max_range": 1, "hit_bonus": 10, "ranged": false, "fatigue": 2, "price": 170, "sprite": "dagger", "art": "dagger", "picture": "seax", "desc": "A long single-edged knife with a broken back, worn across the belly. Quick, and longer than it looks."},
	"stiletto": {"name": "Stiletto", "family": "dagger", "min_dmg": 11, "max_dmg": 19, "ap": 3, "min_range": 1, "max_range": 1, "hit_bonus": 10, "ranged": false, "pierce": 1, "fatigue": 2, "price": 340, "sprite": "dagger", "art": "dagger", "art_tint": "steel", "picture": "stiletto", "desc": "A thin three-sided spike of a blade with no edge at all, made to slide into mail. Ignores 1 point of armor."},
	"hunting_bow": {"name": "Hunting bow", "family": "bow", "min_dmg": 11, "max_dmg": 18, "ap": 5, "min_range": 2, "max_range": 6, "hit_bonus": 0, "ranged": true, "two_handed": true, "fatigue": 5, "price": 170, "sprite": "bow", "art": "shortbow", "picture": "hunting_bow", "desc": "A yew-backed hunting bow with a heavier draw than a peasant's. Shoots from 2 to 6 tiles."},
	"light_crossbow": {"name": "Light crossbow", "family": "crossbow", "min_dmg": 11, "max_dmg": 17, "ap": 6, "min_range": 2, "max_range": 5, "hit_bonus": 5, "ranged": true, "two_handed": true, "pierce": 1, "fatigue": 6, "price": 68, "sprite": "bow", "art": "crossbow", "art_tint": "iron", "picture": "light_crossbow", "desc": "A hunter's crossbow spanned by hand with a belt hook. Shoots from 2 to 5 tiles; the bolt ignores 1 point of armor."},
	"heavy_crossbow": {"name": "Heavy crossbow", "family": "crossbow", "min_dmg": 17, "max_dmg": 26, "ap": 6, "min_range": 2, "max_range": 6, "hit_bonus": 5, "ranged": true, "two_handed": true, "pierce": 2, "fatigue": 9, "price": 340, "sprite": "bow", "art": "crossbow", "art_tint": "steel", "picture": "heavy_crossbow", "desc": "A crossbow with a steel prod spanned by a goat's-foot lever. Shoots from 2 to 6 tiles; the bolt ignores 2 points of armor."},
	"barbed_javelin": {"name": "Barbed javelin", "family": "thrown", "kind": "pierce", "min_dmg": 10, "max_dmg": 18, "ap": 4, "min_range": 1, "max_range": 4, "hit_bonus": 0, "ranged": true, "throws": 2, "fatigue": 2, "price": 110, "sprite": "spear", "art": "spear", "picture": "barbed_javelin", "desc": "A javelin with a barbed iron head that will not easily come out. From the left hand; two throws a battle."},
	"angon": {"name": "Angon", "family": "thrown", "kind": "pierce", "min_dmg": 12, "max_dmg": 22, "ap": 4, "min_range": 1, "max_range": 4, "hit_bonus": 0, "ranged": true, "throws": 2, "pierce": 1, "fatigue": 3, "price": 260, "sprite": "spear", "art": "spear", "art_tint": "steel", "picture": "angon", "desc": "A long iron-shanked throwing spear: it pierces a shield and drags it down. From the left hand; two throws a battle; ignores 1 point of armor."},
	"francisca": {"name": "Francisca", "family": "thrown", "kind": "cut", "min_dmg": 11, "max_dmg": 16, "ap": 4, "min_range": 1, "max_range": 3, "hit_bonus": 5, "ranged": true, "throws": 2, "fatigue": 2, "price": 110, "sprite": "axe", "art": "hand_axe", "picture": "francisca", "desc": "An arched throwing axe that bounces unpredictably when it lands. From the left hand; two throws a battle."},
	"hurlbat": {"name": "Hurlbat", "family": "thrown", "kind": "cut", "min_dmg": 14, "max_dmg": 20, "ap": 4, "min_range": 1, "max_range": 3, "hit_bonus": 5, "ranged": true, "throws": 2, "fatigue": 3, "price": 260, "sprite": "axe", "art": "hand_axe", "art_tint": "steel", "picture": "hurlbat", "desc": "A throwing axe with points on every side, so whichever way it turns, it bites. From the left hand; two throws a battle."},
	# ---- Natural weapons (beasts): never dropped, sold or worn by the company.
	# Objects (a cargo wagon) have nothing to strike with: they never take a turn.
	"no_weapon": {
		"name": "Nothing",
		"family": "natural",
		"min_dmg": 0, "max_dmg": 0,
		"ap": 99,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 0,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "",
		"desc": "It cannot fight.",
	},
	"bite": {
		"name": "Bite",
		"family": "natural",
		"min_dmg": 10, "max_dmg": 15,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "",
		"actions": ["bite", "hamstring", "harry", "circle_the_prey"],  # step 38c
		"desc": "Fangs.",
	},
	"dog_bite": {  # step 43a: the company's own animals (Pets)
		"name": "Bite",
		"family": "natural",
		"min_dmg": 8, "max_dmg": 12,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "",
		"actions": ["bite", "worry_the_heels", "fetch"],
		"desc": "A dog's teeth.",
	},
	"mastiff_bite": {
		"name": "Crushing bite",
		"family": "natural",
		"kind": "blunt",
		"min_dmg": 11, "max_dmg": 16,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "",
		"actions": ["bite", "take_the_arm", "to_his_knees"],
		"desc": "Jaws made to pin a bull.",
	},
	"hound_bite": {
		"name": "Bite",
		"family": "natural",
		"min_dmg": 9, "max_dmg": 13,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "", "actions": ["bite", "bay", "nose_down"],
		"desc": "Teeth that have held an elk.",
	},
	"long_bite": {
		"name": "Slashing bite",
		"family": "natural",
		"min_dmg": 9, "max_dmg": 14,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "", "actions": ["bite", "run_down", "turn_the_quarry"],
		"desc": "Long jaws made to catch what runs.",
	},
	"fold_bite": {
		"name": "Deep bite",
		"family": "natural",
		"min_dmg": 9, "max_dmg": 13,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "", "actions": ["bite", "watch_over", "stand_him_off"],
		"desc": "It bites once, and means it.",
	},
	"hog_tusks": {
		"name": "Tusks",
		"family": "natural",
		"min_dmg": 12, "max_dmg": 17,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "", "actions": ["bite", "shoulder_a_gap", "squeal"],
		"desc": "Sharpened, and tipped with iron.",
	},
	"cat_claws": {
		"name": "Claws",
		"family": "natural",
		"kind": "cut",
		"min_dmg": 8, "max_dmg": 13,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "", "actions": ["bite", "over_their_heads", "go_for_the_hand"],
		"desc": "Four hooks on each paw, never blunted by walking.",
	},
	"badger_claws": {
		"name": "Digging claws",
		"family": "natural",
		"kind": "cut",
		"min_dmg": 8, "max_dmg": 12,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "", "actions": ["bite", "come_up_under", "go_to_ground"],
		"desc": "Made for rock. Everything else is easier.",
	},
	"pale_bite": {
		"name": "Cold bite",
		"family": "natural",
		"min_dmg": 9, "max_dmg": 13,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "", "actions": ["bite", "far_cry", "lead_astray"],
		"desc": "It does not hurt at first.",
	},
	"talons": {
		"name": "Talons",
		"family": "natural",
		"kind": "pierce",
		"min_dmg": 8, "max_dmg": 13,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "", "actions": ["bite", "stoop", "wings_in_the_face"],
		"desc": "Eight hooks that close by themselves.",
	},
	"brace_bite": {
		"name": "Quick bite",
		"family": "natural",
		"min_dmg": 7, "max_dmg": 10,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "", "actions": ["bite", "one_each", "between_them"],
		"desc": "One bites, and then there is the other one.",
	},
	"warg_bite": {
		"name": "Crushing bite",
		"family": "natural",
		"kind": "blunt",  # step 20b: jaws that break bones
		"min_dmg": 13, "max_dmg": 20,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "",
		"actions": ["bite", "drag_down", "lunge", "call_the_hunt"],  # step 38c
		"desc": "Jaws that break bones.",
	},
	"fangs": {
		"name": "Venom fangs",
		"family": "natural",
		"min_dmg": 10, "max_dmg": 15,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"pierce": 1,
		"natural": true,
		"price": 0, "sprite": "",
		"actions": ["bite", "web", "pounce", "reel_in"],  # step 38d
		"desc": "Fangs that slip between the plates. Ignores 1 point of armor.",
	},
	"brood_fangs": {
		"name": "Brood-mother's fangs",
		"family": "natural",
		"min_dmg": 12, "max_dmg": 18,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"pierce": 2,
		"natural": true,
		"price": 0, "sprite": "",
		"actions": ["bite", "spawn", "cocoon", "silk_the_ground"],  # step 38d
		"desc": "Fangs as long as daggers. Ignores 2 points of armor.",
	},
	# Step 38d: the spiderling's, a pinprick; there are always more of them.
	"spiderling_fangs": {
		"name": "Spiderling's fangs", "family": "natural",
		"min_dmg": 4, "max_dmg": 6, "ap": 3, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false,
		"natural": true, "price": 0, "sprite": "",
		"actions": ["bite"],
		"desc": "Fangs like needles, that a good boot leather nearly stops.",
	},
	# Step 23d: the late beasts' weapons.
	"dire_bite": {
		"name": "Dire bite",
		"family": "natural",
		"kind": "blunt",  # jaws that crush through mail
		"min_dmg": 20, "max_dmg": 30,  # step 23e-2: was 18-27
		"through": 0.20,  # step 23e-2: a fifth of the bite past the armor (a beast's is 15%)
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "",
		"actions": ["bite", "bone_breaker", "dread_howl", "shake_and_fling"],  # step 38c
		"desc": "Jaws as wide as a man's chest, that crush what they close on and find the joints of plate: a fifth of the bite goes past the armor, where another beast's gets 15%.",
	},
	"acid_spit": {
		"name": "Acid spit",
		"family": "natural",
		"actions": ["spit", "blinding_spit", "acid_spatter", "scuttle_back"],  # step 38d

		"missile": "spit",  # a green glob flies, not an arrow (Battle._shoot_arrow)
		"min_dmg": 11, "max_dmg": 17,
		"ap": 5,
		"min_range": 1, "max_range": 4,
		"hit_bonus": 0,
		"ranged": true,
		"pierce": 2,  # step 23e-2: was 3 (every spitter is born Elder now, with 2 more)
		"natural": true,
		"price": 0, "sprite": "",
		"desc": "Venom spat from up to 4 tiles, that eats through armor. Ignores 2 points of armor.",
	},
	# Step 41i: the bronze birds' feathers, shed like arrows, and the old one's beak at the end of its long neck.
	"bronze_feathers": {
		"name": "Bronze feathers", "family": "natural", "kind": "pierce", "missile": "feather",
		"min_dmg": 9, "max_dmg": 14, "ap": 4, "min_range": 1, "max_range": 4, "hit_bonus": 0, "ranged": true, "pierce": 1,
		"natural": true, "price": 0, "sprite": "",
		"actions": ["loose_a_feather", "bronze_rain", "take_wing", "pick_the_wound"],
		"desc": "It shakes a wing, and they fly like arrows, up to 4 tiles. Ignores 1 point of armor.",
	},
	"bronze_beak": {
		"name": "Bronze beak", "family": "natural", "kind": "pierce",
		"min_dmg": 18, "max_dmg": 27, "ap": 4, "min_range": 1, "max_range": 2, "hit_bonus": 5, "ranged": false,
		"natural": true, "price": 0, "sprite": "",
		"actions": ["bite", "wing_of_knives", "foul_the_ground", "clatter"],
		"desc": "A spearhead on a neck as long as a man: it reaches 2 tiles.",
	},
	"shrike_beak": {
		"name": "Hooked beak", "family": "natural", "kind": "cut",
		"min_dmg": 16, "max_dmg": 24, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false,
		"natural": true, "price": 0, "sprite": "",
		"actions": ["bite", "dive", "snatch_up", "thorn_feather"],
		"desc": "Bent at the tip like a butcher's hook, and used as one.",
	},
	"white_hands": {
		"name": "White hands", "family": "natural", "kind": "blunt",
		"min_dmg": 9, "max_dmg": 14, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false,
		"natural": true, "price": 0, "sprite": "",
		"actions": ["clout", "song_over_the_water", "comb_the_water", "tickle"],
		"desc": "Small, cold, and much stronger than they have any right to be.",
	},
	# Step 46a: the Chudo-Yudo's heads' teeth.
	"chudo_jaws": {
		"name": "Anvil jaws", "family": "natural", "kind": "blunt",
		"min_dmg": 22, "max_dmg": 32, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false, "through": 0.2,
		"natural": true, "price": 0, "sprite": "", "actions": ["bite", "snap_up", "shake_him", "from_above"],
		"desc": "Made for nothing but closing. A fifth of the bite goes past the armor.",
	},
	"chudo_fire_teeth": {
		"name": "Hot teeth", "family": "natural", "kind": "cut",
		"min_dmg": 16, "max_dmg": 24, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false,
		"natural": true, "price": 0, "sprite": "", "actions": ["bite", "breathe_fire", "hot_breath", "swallow_it_down"],
		"desc": "Black with soot, and warm to stand beside.",
	},
	"chudo_old_teeth": {
		"name": "Three long teeth", "family": "natural", "kind": "pierce",
		"min_dmg": 18, "max_dmg": 26, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 0, "ranged": false,
		"natural": true, "price": 0, "sprite": "", "actions": ["bite", "call_by_name", "all_at_one", "laugh"],
		"desc": "All it has left. It mostly talks.",
	},
	"chudo_fingers": {
		"name": "Fiery finger", "family": "natural", "kind": "blunt",
		"min_dmg": 14, "max_dmg": 20, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false,
		"natural": true, "price": 0, "sprite": "", "actions": ["clout", "stroke_it_on", "point_at", "sweep_them_back"],
		"desc": "Four fingers like tree roots, and a fifth that burns without burning down.",
	},
	# Step 41j: the pond master's hands, and those of the drowned who serve him.
	"pond_fists": {
		"name": "Webbed fists", "family": "natural", "kind": "blunt",
		"min_dmg": 20, "max_dmg": 30, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false,
		"natural": true, "price": 0, "sprite": "",
		"actions": ["clout", "drag_under", "through_the_water", "open_the_sluice"],
		"desc": "Each as big as a shovel, and as wet.",
	},
	"drowned_hands": {
		"name": "Cold hands", "family": "natural", "kind": "blunt",
		"min_dmg": 11, "max_dmg": 16, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false,
		"natural": true, "price": 0, "sprite": "",
		"actions": ["clout", "clutch", "pull_to_the_water", "lungful"],
		"desc": "White, swollen and very strong. They only want company.",
	},
	# Step 29: the gold ants' jaws, that cut, and the soldiers' and the queen's, that lock on and hold.
	"ant_mandibles": {
		"name": "Mandibles", "family": "natural", "kind": "cut",
		"min_dmg": 7, "max_dmg": 11, "ap": 3, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false,
		"natural": true, "price": 0, "sprite": "",
		"actions": ["bite", "formic_spray", "haul_away", "burrow"],  # step 38b
		"desc": "Small, quick jaws like shears: three bites a turn standing still.",
	},
	"soldier_mandibles": {
		"name": "Soldier's mandibles", "family": "natural", "kind": "cut",
		"min_dmg": 10, "max_dmg": 15, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": 5, "ranged": false,
		"natural": true, "price": 0, "sprite": "",
		"actions": ["bite", "lock_jaws", "crushing_hold", "shield_the_brood"],  # step 38b
		"desc": "Jaws as long as a forearm, hooked at the tips, that close and do not let go.",
	},
	"queen_mandibles": {
		"name": "Queen's mandibles", "family": "natural", "kind": "cut",
		"min_dmg": 8, "max_dmg": 12, "ap": 4, "min_range": 1, "max_range": 1, "hit_bonus": -10, "ranged": false,
		"natural": true, "price": 0, "sprite": "",
		"actions": ["bite", "rally_scent", "call_the_brood", "mark_for_the_brood"],  # step 38b: she is no fighter
		"desc": "Small jaws for so great a body, crusted with gold dust: she feeds, she does not fight.",
	},
	# Step 26: the boars' tusks, that gash (cut) and bowl a man over.
	"tusks": {
		"name": "Tusks",
		"family": "natural",
		"kind": "cut",
		"min_dmg": 11, "max_dmg": 17,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "",
		"actions": ["gore", "bowl_over", "charge", "toss"],  # step 38e
		"desc": "Short tusks that rip upward from the lower jaw.",
	},
	"great_tusks": {
		"name": "Great tusks",
		"family": "natural",
		"kind": "cut",
		"min_dmg": 15, "max_dmg": 23,
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "",
		"actions": ["gore", "trample", "stand_at_bay", "shoulder_barge"],  # step 38e
		"desc": "Tusks as long as daggers, behind a ton of muscle.",
	},
	"razor_tusks": {
		"name": "Razor tusks",
		"family": "natural",
		"kind": "cut",
		"min_dmg": 20, "max_dmg": 30,
		"through": 0.20,  # as the dire bite: a fifth of the blow past the armor
		"ap": 4,
		"min_range": 1, "max_range": 1,
		"hit_bonus": 5,
		"ranged": false,
		"natural": true,
		"price": 0, "sprite": "",
		"actions": ["gore", "razor_sweep", "gouging_run", "shake_it_off"],  # step 38e
		"desc": "Two pairs of old tusks, the lower ones curled into rings, that find the joints of plate: a fifth of the blow goes past the armor, where another beast's gets 15%.",
	},
	# Step 23h-3: thrown weapons ("family": "thrown"). They go in the left hand (item_slot), beside the weapon in the right,
	# for anyone (no skill needed; no shield then); the Throw action looses one, "throws" times a battle, then the hand is
	# empty until the battle is over (a spare can come out of the bag). Not a second weapon: no follow-up, no two-weapons
	# skills. Men's in the markets; the orcs' heavier and the goblins' lighter only from them. Pictures borrowed.
	"javelin": {
		"name": "Javelin", "family": "thrown", "kind": "pierce",
		"min_dmg": 8, "max_dmg": 14, "ap": 4, "min_range": 1, "max_range": 4, "hit_bonus": 0, "ranged": true,
		"throws": 2, "fatigue": 2, "price": 35, "sprite": "spear", "art": "spear", "picture": "javelin",
		"desc": "A light spear made to be thrown, from the left hand. Two throws a battle.",
	},
	"throwing_axe": {
		"name": "Throwing axe", "family": "thrown", "kind": "cut",
		"min_dmg": 9, "max_dmg": 13, "ap": 4, "min_range": 1, "max_range": 3, "hit_bonus": 5, "ranged": true,
		"throws": 2, "fatigue": 2, "price": 45, "sprite": "axe", "art": "hand_axe", "picture": "throwing_axe",
		"desc": "A small axe balanced to turn once in the air, from the left hand. Two throws a battle.",
	},
	"orc_heavy_javelin": {
		"name": "Orc heavy javelin", "family": "thrown", "kind": "pierce",
		"min_dmg": 11, "max_dmg": 17, "ap": 5, "min_range": 1, "max_range": 3, "hit_bonus": -5, "ranged": true,
		"throws": 2, "fatigue": 4, "price": 50, "sprite": "spear", "picture": "orc_heavy_javelin", "art": "goblin_spear", "loot_only": true, "faction": "orc",
		"desc": "An iron-shod shaft as thick as a wrist. It flies short and lands like a ram. Two throws a battle.",
	},
	"orc_throwing_axe": {
		"name": "Orc throwing axe", "family": "thrown", "kind": "cut",
		"min_dmg": 12, "max_dmg": 16, "ap": 5, "min_range": 1, "max_range": 3, "hit_bonus": 0, "ranged": true,
		"throws": 2, "fatigue": 4, "price": 60, "sprite": "axe", "picture": "orc_throwing_axe", "art": "orc_axe", "loot_only": true, "faction": "orc",
		"desc": "A slab of black iron on a short haft, thrown overhand. Two throws a battle.",
	},
	# Step 23h-4: the orcs' thrown weapons on four grades each, for their hurlers (the orcs almost never shoot bows).
	"orc_barbed_javelin": {"name": "Barbed orc javelin", "family": "thrown", "kind": "pierce", "min_dmg": 13, "max_dmg": 19, "ap": 5, "min_range": 1, "max_range": 3,
		"hit_bonus": -5, "ranged": true, "throws": 2, "fatigue": 4, "price": 120, "sprite": "spear", "picture": "orc_barbed_javelin", "art": "goblin_spear", "art_tint": "iron", "loot_only": true, "faction": "orc",
		"desc": "A heavy javelin with barbs that will not come out. Two throws a battle."},
	"orc_iron_spit": {"name": "Iron spit", "family": "thrown", "kind": "pierce", "min_dmg": 15, "max_dmg": 22, "ap": 5, "min_range": 1, "max_range": 3,
		"hit_bonus": -5, "ranged": true, "throws": 2, "fatigue": 5, "price": 220, "sprite": "spear", "picture": "orc_iron_spit", "art": "goblin_spear", "art_tint": "fine", "loot_only": true, "faction": "orc",
		"desc": "A roasting spit as long as a man, all iron, pointed for war. Two throws a battle."},
	"orc_chiefs_skewer": {"name": "Chief's skewer", "family": "thrown", "kind": "pierce", "min_dmg": 17, "max_dmg": 25, "ap": 5, "min_range": 1, "max_range": 3,
		"hit_bonus": -5, "ranged": true, "throws": 2, "pierce": 2, "fatigue": 5, "price": 400, "sprite": "spear", "picture": "orc_chiefs_skewer", "art": "goblin_spear", "art_tint": "gilded", "loot_only": true,
		"faction": "orc", "late": true, "desc": "A black steel javelin that pins a man to the shield behind him. Ignores 2 points of armor. Two throws a battle."},
	"orc_hurling_axe": {"name": "Orc hurling axe", "family": "thrown", "kind": "cut", "min_dmg": 14, "max_dmg": 19, "ap": 5, "min_range": 1, "max_range": 3,
		"hit_bonus": 0, "ranged": true, "throws": 2, "fatigue": 4, "price": 130, "sprite": "axe", "picture": "orc_hurling_axe", "art": "orc_axe", "art_tint": "iron", "loot_only": true, "faction": "orc",
		"desc": "A throwing axe with a second bit, so whichever way it lands it bites. Two throws a battle."},
	"orc_skull_hatchet": {"name": "Skull-splitter hatchet", "family": "thrown", "kind": "cut", "min_dmg": 16, "max_dmg": 22, "ap": 5, "min_range": 1, "max_range": 3,
		"hit_bonus": 0, "ranged": true, "throws": 2, "fatigue": 5, "price": 240, "sprite": "axe", "picture": "orc_skull_hatchet", "art": "orc_axe", "art_tint": "fine", "loot_only": true, "faction": "orc",
		"desc": "A heavy hatchet thrown at the head, end over end. Two throws a battle."},
	"orc_bloodmoon_axe": {"name": "Bloodmoon", "family": "thrown", "kind": "cut", "min_dmg": 18, "max_dmg": 25, "ap": 5, "min_range": 1, "max_range": 3,
		"hit_bonus": 0, "ranged": true, "throws": 2, "fatigue": 5, "price": 420, "sprite": "axe", "picture": "orc_bloodmoon_axe", "art": "orc_axe", "art_tint": "gilded", "loot_only": true,
		"faction": "orc", "late": true, "desc": "A red-lacquered throwing axe, said to come back to the hand that threw it true. Two throws a battle."},
	"goblin_darts": {
		"name": "Goblin darts", "family": "thrown", "kind": "pierce",
		"min_dmg": 4, "max_dmg": 8, "ap": 3, "min_range": 1, "max_range": 4, "hit_bonus": 10, "ranged": true,
		"throws": 4, "fatigue": 1, "price": 20, "sprite": "dagger", "picture": "goblin_darts", "art": "goblin_shiv", "loot_only": true, "faction": "goblin",
		"desc": "A fistful of barbed darts, thrown three at a time from the left hand. Four throws a battle.",
	},
	"goblin_throwing_knives": {
		"name": "Goblin throwing knives", "family": "thrown", "kind": "pierce",
		"min_dmg": 5, "max_dmg": 9, "ap": 3, "min_range": 1, "max_range": 3, "hit_bonus": 10, "ranged": true,
		"throws": 3, "fatigue": 1, "price": 25, "sprite": "dagger", "picture": "goblin_throwing_knives", "art": "dagger", "loot_only": true, "faction": "goblin",
		"desc": "Thin knives with no grips, kept in a bandolier. Three throws a battle.",
	},
	# Step 23h-6: the grave legion's pila, on four grades.
	"grave_pilum": {"name": "Grave pilum", "family": "thrown", "kind": "pierce", "min_dmg": 9, "max_dmg": 15, "ap": 4, "min_range": 1, "max_range": 3,
		"hit_bonus": 0, "ranged": true, "throws": 2, "fatigue": 3, "price": 30, "sprite": "spear", "picture": "grave_pilum", "art": "undead_old_spear", "art_tint": "iron", "loot_only": true,
		"faction": "undead", "desc": "A heavy javelin with a long iron shank, from a forgotten legion's grave. Two throws a battle."},
	"legion_pilum": {"name": "Legion pilum", "family": "thrown", "kind": "pierce", "min_dmg": 11, "max_dmg": 17, "ap": 4, "min_range": 1, "max_range": 3,
		"hit_bonus": 0, "ranged": true, "throws": 2, "fatigue": 3, "price": 110, "sprite": "spear", "picture": "legion_pilum", "art": "undead_old_spear", "art_tint": "iron", "loot_only": true,
		"faction": "undead", "desc": "Its soft shank bends on striking, so it cannot be thrown back. Two throws a battle."},
	"barrow_pilum": {"name": "Barrow pilum", "family": "thrown", "kind": "pierce", "min_dmg": 13, "max_dmg": 19, "ap": 4, "min_range": 1, "max_range": 3,
		"hit_bonus": 0, "ranged": true, "throws": 2, "pierce": 1, "fatigue": 3, "price": 220, "sprite": "spear", "picture": "barrow_pilum", "art": "undead_old_spear", "art_tint": "fine", "loot_only": true,
		"faction": "undead", "desc": "A pilum with a barbed pyramid point that goes through mail. Ignores 1 point of armor. Two throws a battle."},
	"deathless_pilum": {"name": "Deathless pilum", "family": "thrown", "kind": "pierce", "min_dmg": 15, "max_dmg": 22, "ap": 4, "min_range": 1, "max_range": 3,
		"hit_bonus": 5, "ranged": true, "throws": 3, "pierce": 2, "fatigue": 3, "price": 400, "sprite": "spear", "picture": "deathless_pilum", "art": "undead_old_spear", "art_tint": "gilded", "loot_only": true,
		"faction": "undead", "late": true, "desc": "The legion's eagle-bearer's pila, that never rust. Ignores 2 points of armor. Three throws a battle."},
	# Step 23h-5: the goblins' thrown weapons on four grades each.
	"goblin_barbed_darts": {"name": "Barbed darts", "family": "thrown", "kind": "pierce", "min_dmg": 5, "max_dmg": 9, "ap": 3, "min_range": 1, "max_range": 4,
		"hit_bonus": 10, "ranged": true, "throws": 4, "fatigue": 1, "price": 70, "sprite": "dagger", "picture": "goblin_barbed_darts", "art": "goblin_shiv", "art_tint": "iron", "loot_only": true,
		"faction": "goblin", "desc": "Darts with fish-hook barbs, thrown three at a time. Four throws a battle."},
	"goblin_wasp_darts": {"name": "Wasp darts", "family": "thrown", "kind": "pierce", "min_dmg": 6, "max_dmg": 10, "ap": 3, "min_range": 1, "max_range": 4,
		"hit_bonus": 10, "ranged": true, "throws": 4, "fatigue": 1, "price": 160, "sprite": "dagger", "picture": "goblin_wasp_darts", "art": "goblin_shiv", "art_tint": "fine", "loot_only": true,
		"faction": "goblin", "desc": "Iron darts fletched with wasp wings, that buzz as they fly. Four throws a battle."},
	"goblin_widows_kiss": {"name": "Widow's kiss", "family": "thrown", "kind": "pierce", "min_dmg": 7, "max_dmg": 12, "ap": 3, "min_range": 1, "max_range": 4,
		"hit_bonus": 10, "ranged": true, "throws": 5, "pierce": 1, "fatigue": 1, "price": 360, "sprite": "dagger", "picture": "goblin_widows_kiss", "art": "goblin_shiv", "art_tint": "gilded", "loot_only": true,
		"faction": "goblin", "late": true, "desc": "Black needles in a silver case, the overseers' own. Ignores 1 point of armor. Five throws a battle."},
	"goblin_balanced_knives": {"name": "Balanced knives", "family": "thrown", "kind": "pierce", "min_dmg": 6, "max_dmg": 10, "ap": 3, "min_range": 1, "max_range": 3,
		"hit_bonus": 10, "ranged": true, "throws": 3, "fatigue": 1, "price": 80, "sprite": "dagger", "picture": "goblin_balanced_knives", "art": "dagger", "art_tint": "iron", "loot_only": true,
		"faction": "goblin", "desc": "Knives weighted with lead at the tip, so they always land point first. Three throws a battle."},
	"goblin_whisper_knives": {"name": "Whisper knives", "family": "thrown", "kind": "pierce", "min_dmg": 7, "max_dmg": 11, "ap": 3, "min_range": 1, "max_range": 3,
		"hit_bonus": 10, "ranged": true, "throws": 3, "fatigue": 1, "price": 170, "sprite": "dagger", "picture": "goblin_whisper_knives", "art": "dagger", "art_tint": "fine", "loot_only": true,
		"faction": "goblin", "desc": "Thin blades blackened with soot, that nobody sees coming. Three throws a battle."},
	"goblin_nightfall_knives": {"name": "Nightfall knives", "family": "thrown", "kind": "pierce", "min_dmg": 8, "max_dmg": 13, "ap": 3, "min_range": 1, "max_range": 3,
		"hit_bonus": 10, "ranged": true, "throws": 4, "pierce": 1, "fatigue": 1, "price": 380, "sprite": "dagger", "picture": "goblin_nightfall_knives", "art": "dagger", "art_tint": "gilded", "loot_only": true,
		"faction": "goblin", "late": true, "desc": "A bandolier of black steel knives, each with a name scratched on it. Ignores 1 point of armor. Four throws a battle."},
}

## Body armor ("chest"), helmets ("head") and shields ("left_hand"). The armor of each piece is added up and
## taken off the damage received. "fatigue" (step 19b, was "weight") lowers the wearer's fatigue pool (see
## Combatant.max_fatigue); weapons have one too; accessories never do. It no longer lowers Initiative.
## "look" is the helmet's appearance (see PixelArt.unit_texture).
## Body armor "type": "light", "medium" (step 20a-3) or "heavy", for the skill tree (no body armor counts as light).
## "price" of what is worn for its armor (step 35c, the owner, 2026-12-21: "price by what it gives"): by the points it holds
## and how light it is for them, each point dearer on a heavier piece, whatever the slot; the grade is no price band here (it
## still is for weapons, shields and accessories). So at each grade light costs less than medium, and medium than heavy.
const ARMORS := {
	"tunic": {"slot": "chest", "name": "Thick tunic", "type": "light", "armor": 9, "fatigue": 0, "price": 15},  # step 20a-3: simple clothing
	"gambeson": {"slot": "chest", "name": "Padded gambeson", "type": "light", "armor": 18, "fatigue": 2, "price": 40},
	"leather_armor": {"slot": "chest", "name": "Leather cuirass", "type": "light", "armor": 36, "fatigue": 6, "price": 90},
	"scale_coat": {"slot": "chest", "name": "Scale coat", "type": "medium", "armor": 60, "fatigue": 9, "price": 190},  # step 20a-3
	"chainmail": {"slot": "chest", "name": "Chainmail", "type": "medium", "armor": 84, "fatigue": 12, "price": 330},
	"coat_of_plates": {"slot": "chest", "name": "Coat of plates", "type": "heavy", "armor": 120, "fatigue": 20, "price": 420},  # step 20a-3 (33e: fatigue 16 -> 20)
	"plate_armor": {"slot": "chest", "name": "Plate cuirass", "type": "heavy", "armor": 165, "fatigue": 24, "price": 720},
	# Step 23b: the late game's body armor ("late": see the masterwork weapons). Step 33e: the boiled jack is Professional,
	# no longer late; the heavy path costs more fatigue (the owner).
	"boiled_jack": {"slot": "chest", "name": "Boiled leather jack", "type": "light", "armor": 54, "fatigue": 7, "price": 190},
	"riveted_mail": {"slot": "chest", "name": "Riveted mail", "type": "medium", "armor": 108, "fatigue": 13, "price": 540, "late": true},
	"full_plate": {"slot": "chest", "name": "Knight's plate", "type": "heavy", "armor": 210, "fatigue": 28, "price": 1150, "late": true},
	"hood": {"slot": "head", "name": "Hood", "armor": 6, "fatigue": 0, "price": 10, "look": "hood"},
	"kettle_hat": {"slot": "head", "name": "Kettle hat", "armor": 33, "fatigue": 4, "price": 130, "look": "helmet"},  # step 23b
	"great_helm": {"slot": "head", "name": "Great helm", "armor": 66, "fatigue": 9, "price": 560, "look": "great_helm", "closed": true, "late": true},  # step 23b
	"helmet": {"slot": "head", "name": "Iron helmet", "armor": 24, "fatigue": 3, "price": 70, "look": "helmet"},
	"closed_helmet": {"slot": "head", "name": "Closed helmet", "armor": 45, "fatigue": 6, "price": 190, "look": "closed_helmet", "closed": true},
	# Shields: add "defense" to Defense and "ranged_defense" to Ranged Def.
	# Only with a one-handed weapon (see "two_handed" on the weapons).
	# The buckler (step 17c): small, iron, held in the fist; it brings the Shield bash but no wall.
	# Step 33f-2: "picture" is the shield's own Gemini picture (assets/units/weapons/<id>.png, art_source/gemini/armor_prompts.md),
	# held and shown instead of its look's (Paperdoll.shield_picture); "look" still picks its painted attack layer.
	"buckler": {"slot": "left_hand", "picture": "buckler", "name": "Buckler", "armor": 0, "durability": 20, "defense": 5, "ranged_defense": 5, "fatigue": 3, "price": 50, "look": "buckler", "actions": ["shield_bash"]},
	"wooden_shield": {"slot": "left_hand", "picture": "wooden_shield", "name": "Wooden shield", "armor": 0, "durability": 30, "defense": 10, "ranged_defense": 10, "fatigue": 6, "price": 60, "look": "wooden"},
	"reinforced_shield": {"slot": "left_hand", "picture": "reinforced_shield", "name": "Reinforced shield", "armor": 0, "durability": 50, "defense": 15, "ranged_defense": 20, "fatigue": 12, "price": 250, "look": "reinforced"},
	# Step 23b: a heater (a knight's: lighter and as good) and a tower shield (a wall to hide behind, heavy).
	"heater_shield": {"slot": "left_hand", "picture": "heater_shield", "name": "Heater shield", "armor": 0, "durability": 60, "defense": 17, "ranged_defense": 18, "fatigue": 9, "price": 400, "look": "heater"},  # step 33e: Professional, no longer late
	# Step 23f: each faction's own armor, helmets and shields, four grades (see the faction weapons). Loot only.
	"orc_hide_jerkin": {"slot": "chest", "art_as": "leather_armor", "name": "Hide jerkin", "type": "light", "armor": 30, "fatigue": 4, "price": 75, "loot_only": true, "faction": "orc",
		"desc": "Thick boar hide sewn with bone plates."},
	"orc_scrap_mail": {"slot": "chest", "art_as": "chainmail", "name": "Scrap mail", "type": "medium", "armor": 72, "fatigue": 11, "price": 240, "loot_only": true, "faction": "orc",
		"desc": "Rings, links and nails of every size, hammered into a shirt."},
	"orc_pot_plates": {"slot": "chest", "art_as": "coat_of_plates", "name": "Pot-iron plates", "type": "heavy", "armor": 144, "fatigue": 20, "price": 550, "loot_only": true, "faction": "orc",
		"desc": "Iron plates hammered from a whole village's pots, riveted to hide."},
	"orc_black_warplate": {"slot": "chest", "art_as": "full_plate", "name": "Black warplate", "type": "heavy", "armor": 192, "fatigue": 25, "price": 1000, "loot_only": true, "faction": "orc", "late": true,
		"desc": "Plates of blackened orc steel as thick as a thumb, spiked at the shoulders."},
	"orc_bone_cap": {"slot": "head", "name": "Bone cap", "armor": 12, "fatigue": 1, "price": 25, "look": "helmet", "loot_only": true, "faction": "orc",
		"desc": "The top of a big skull, lined with fur."},
	"orc_horned_helm": {"slot": "head", "name": "Horned helm", "armor": 27, "fatigue": 3, "price": 80, "look": "helmet", "loot_only": true, "faction": "orc",
		"desc": "A crude iron pot with a bull's horns."},
	"orc_iron_mask": {"slot": "head", "name": "Iron war-mask", "armor": 48, "fatigue": 6, "price": 210, "look": "closed_helmet", "closed": true, "loot_only": true, "faction": "orc",
		"desc": "A closed helm with a snarling face of riveted iron."},
	"orc_dread_helm": {"slot": "head", "name": "Dread helm", "armor": 66, "fatigue": 9, "price": 560, "look": "great_helm", "closed": true, "loot_only": true, "faction": "orc", "late": true,
		"desc": "A warchief's helm of black steel, crowned with the tusks of rivals."},
	"orc_hide_shield": {"slot": "left_hand", "name": "Hide shield", "armor": 0, "durability": 30, "defense": 10, "ranged_defense": 10, "fatigue": 6, "price": 50, "look": "wooden",
		"loot_only": true, "faction": "orc", "desc": "Hide stretched over a frame of bones."},
	"orc_iron_bound_shield": {"slot": "left_hand", "name": "Iron-bound shield", "armor": 0, "durability": 45, "defense": 13, "ranged_defense": 16, "fatigue": 10, "price": 200, "look": "reinforced",
		"loot_only": true, "faction": "orc", "desc": "Planks bound with iron straps and studded with nails."},
	"orc_door_shield": {"slot": "left_hand", "name": "Door shield", "armor": 0, "durability": 65, "defense": 16, "ranged_defense": 24, "fatigue": 15, "price": 380, "look": "tower",
		"loot_only": true, "faction": "orc", "desc": "A door torn from a keep, with a grip nailed on. Almost nothing gets through."},
	"orc_skull_wall": {"slot": "left_hand", "name": "Skull wall", "armor": 0, "durability": 80, "defense": 19, "ranged_defense": 30, "fatigue": 17, "price": 560, "look": "tower",
		"loot_only": true, "faction": "orc", "late": true, "desc": "A great shield of black iron, hung with the skulls of champions."},
	"goblin_patched_jerkin": {"slot": "chest", "art_as": "gambeson", "name": "Patched jerkin", "type": "light", "armor": 15, "fatigue": 1, "price": 25, "loot_only": true, "faction": "goblin",
		"desc": "Rags and scraps of leather sewn together with sinew."},
	"goblin_scrap_shirt": {"slot": "chest", "art_as": "leather_armor", "name": "Scrap-ring shirt", "type": "light", "armor": 36, "fatigue": 4, "price": 100, "loot_only": true, "faction": "goblin",
		"desc": "Rings picked from the dead, threaded on a leather shirt."},
	"goblin_lizard_scale": {"slot": "chest", "art_as": "scale_coat", "name": "Lizard-scale coat", "type": "medium", "armor": 66, "fatigue": 8, "price": 240, "loot_only": true, "faction": "goblin",
		"desc": "The scales of a cave lizard, overlapping like a fish's. Light for what it stops."},
	"goblin_shadow_mail": {"slot": "chest", "art_as": "riveted_mail", "name": "Shadow mail", "type": "medium", "armor": 96, "fatigue": 9, "price": 520, "loot_only": true, "faction": "goblin", "late": true,
		"desc": "Fine blackened mail that makes no sound, for the boss's own guards."},
	"goblin_red_cap": {"slot": "head", "name": "Red cap", "armor": 6, "fatigue": 0, "price": 10, "look": "hood", "loot_only": true, "faction": "goblin",
		"desc": "A pointed felt cap, dyed red. Goblins say it is not dye."},
	"goblin_pot_helm": {"slot": "head", "name": "Pot helm", "armor": 18, "fatigue": 2, "price": 50, "look": "helmet", "loot_only": true, "faction": "goblin",
		"desc": "A cooking pot with a chin strap."},
	"goblin_spiked_helm": {"slot": "head", "name": "Spiked helm", "armor": 36, "fatigue": 4, "price": 150, "look": "closed_helmet", "closed": true, "loot_only": true, "faction": "goblin",
		"desc": "A tall helm with a spike, to look bigger than it is."},
	"goblin_crowned_helm": {"slot": "head", "name": "Crowned helm", "armor": 54, "fatigue": 6, "price": 420, "look": "great_helm", "closed": true, "loot_only": true, "faction": "goblin", "late": true,
		"desc": "A closed helm with a crown of iron teeth: a boss's, until someone takes it."},
	"goblin_pot_lid": {"slot": "left_hand", "name": "Pot-lid buckler", "armor": 0, "durability": 15, "defense": 5, "ranged_defense": 5, "fatigue": 2, "price": 20, "look": "buckler",
		"actions": ["shield_bash"], "loot_only": true, "faction": "goblin", "desc": "A pot lid with a handle. Good for a bash."},
	"goblin_board_shield": {"slot": "left_hand", "name": "Board shield", "armor": 0, "durability": 25, "defense": 10, "ranged_defense": 10, "fatigue": 5, "price": 50, "look": "wooden",
		"loot_only": true, "faction": "goblin", "desc": "Planks of a cart, nailed together."},
	"goblin_bone_shield": {"slot": "left_hand", "name": "Bone shield", "armor": 0, "durability": 40, "defense": 13, "ranged_defense": 16, "fatigue": 7, "price": 220, "look": "reinforced",
		"loot_only": true, "faction": "goblin", "desc": "The shoulder blade of something very large."},
	"goblin_troll_hide_shield": {"slot": "left_hand", "name": "Troll-hide shield", "armor": 0, "durability": 55, "defense": 16, "ranged_defense": 20, "fatigue": 8, "price": 440, "look": "heater",
		"loot_only": true, "faction": "goblin", "late": true, "desc": "Hide that heals its own cuts, stretched over iron."},
	"grave_wrappings": {"slot": "chest", "art_as": "tunic", "name": "Grave wrappings", "type": "light", "armor": 12, "fatigue": 1, "price": 15, "loot_only": true, "faction": "undead",
		"desc": "Burial cloth, stiff with age and worse."},
	"barrow_mail": {"slot": "chest", "art_as": "chainmail", "name": "Barrow mail", "type": "medium", "armor": 72, "fatigue": 11, "price": 240, "loot_only": true, "faction": "undead",
		"desc": "Mail from a barrow, rusted black but whole."},
	"barrow_plate": {"slot": "chest", "art_as": "plate_armor", "name": "Barrow plate", "type": "heavy", "armor": 138, "fatigue": 19, "price": 530, "loot_only": true, "faction": "undead",
		"desc": "A champion's burial plate, green with age, that no blade has dented in a thousand years."},
	"deathless_plate": {"slot": "chest", "art_as": "full_plate", "name": "Deathless plate", "type": "heavy", "armor": 186, "fatigue": 24, "price": 960, "loot_only": true, "faction": "undead", "late": true,
		"desc": "The plate of a barrow king, cold as the hill, of a steel nobody makes."},
	"grave_cap": {"slot": "head", "name": "Grave cap", "armor": 15, "fatigue": 2, "price": 30, "look": "helmet", "loot_only": true, "faction": "undead",
		"desc": "A rusted iron cap from a grave."},
	"legion_helm": {"slot": "head", "name": "Legion helm", "armor": 27, "fatigue": 3, "price": 80, "look": "helmet", "loot_only": true, "faction": "undead",
		"desc": "The crested helm of the forgotten legion."},
	"barrow_visor": {"slot": "head", "name": "Barrow visor", "armor": 45, "fatigue": 6, "price": 190, "look": "closed_helmet", "closed": true, "loot_only": true, "faction": "undead",
		"desc": "A closed helm with eye-rings, as the barrow guards wore."},
	"death_mask_helm": {"slot": "head", "name": "Death-mask helm", "armor": 66, "fatigue": 8, "price": 570, "look": "great_helm", "closed": true, "loot_only": true, "faction": "undead", "late": true,
		"desc": "A king's helm with a mask of beaten gold over a face that is no longer there."},
	"rotted_shield": {"slot": "left_hand", "name": "Rotted shield", "armor": 0, "durability": 20, "defense": 8, "ranged_defense": 8, "fatigue": 5, "price": 15, "look": "wooden",
		"loot_only": true, "faction": "undead", "desc": "A grave shield, its boards soft with rot."},
	"legion_shield": {"slot": "left_hand", "name": "Legion shield", "armor": 0, "durability": 40, "defense": 12, "ranged_defense": 16, "fatigue": 9, "price": 180, "look": "reinforced",
		"loot_only": true, "faction": "undead", "desc": "A curved shield of the legion, its emblem worn away."},
	"barrow_tower": {"slot": "left_hand", "name": "Barrow tower shield", "armor": 0, "durability": 60, "defense": 15, "ranged_defense": 24, "fatigue": 14, "price": 380, "look": "tower",
		"loot_only": true, "faction": "undead", "desc": "A tall shield of the barrow guard, bronze over black oak."},
	"kings_ward": {"slot": "left_hand", "name": "King's ward", "armor": 0, "durability": 80, "defense": 19, "ranged_defense": 30, "fatigue": 16, "price": 560, "look": "tower",
		"loot_only": true, "faction": "undead", "late": true, "desc": "The shield of a barrow king, that his guard locked into a wall around him."},
	"tower_shield": {"slot": "left_hand", "picture": "tower_shield", "name": "Tower shield", "armor": 0, "durability": 80, "defense": 20, "ranged_defense": 32, "fatigue": 18, "price": 520, "look": "tower", "late": true},
	# Legs and feet. "basic": the clothes everyone is born in (each race's pair, see RACES "legs" and "feet"):
	# weightless, no armor, never in a market or the loot, and no market buys them.
	"wool_trousers": {"slot": "legs", "name": "Wool trousers", "armor": 0, "fatigue": 0, "price": 0, "basic": true},
	"leather_boots": {"slot": "feet", "name": "Leather boots", "armor": 0, "fatigue": 0, "price": 0, "basic": true},
	"hide_leggings": {"slot": "legs", "name": "Hide leggings", "armor": 0, "fatigue": 0, "price": 0, "basic": true},
	"fur_boots": {"slot": "feet", "name": "Fur boots", "armor": 0, "fatigue": 0, "price": 0, "basic": true},
	"patched_trousers": {"slot": "legs", "name": "Patched trousers", "armor": 0, "fatigue": 0, "price": 0, "basic": true},
	"foot_wraps": {"slot": "feet", "name": "Foot wraps", "armor": 0, "fatigue": 0, "price": 0, "basic": true},
	"grave_rags": {"slot": "legs", "name": "Grave rags", "armor": 0, "fatigue": 0, "price": 0, "basic": true},
	"rotted_boots": {"slot": "feet", "name": "Rotted boots", "armor": 0, "fatigue": 0, "price": 0, "basic": true},
	# Better ones: in the markets, the loot and on strong warbands (UPGRADES).
	"leather_leggings": {"slot": "legs", "name": "Leather leggings", "armor": 15, "fatigue": 2, "price": 45},
	"mail_chausses": {"slot": "legs", "name": "Mail chausses", "armor": 30, "fatigue": 8, "price": 170},
	"hobnailed_boots": {"slot": "feet", "name": "Hobnailed boots", "armor": 12, "fatigue": 3, "price": 35},
	"plate_greaves": {"slot": "legs", "name": "Plate greaves", "armor": 48, "fatigue": 12, "price": 360, "late": true},  # step 23b
	"sabatons": {"slot": "feet", "name": "Sabatons", "armor": 26, "fatigue": 6, "price": 190, "late": true},  # step 23b
	# Step 45a, a centaur's own (docs/centaur_gear.md): the barding on the horse's half, each piece worth a person's legs and feet of its grade together, and the shoes.
	# "slows": the free tiles of the Gallop it takes; "bag": the places it adds to the bag; "step": the fatigue each tile costs less; "holds": nothing pushes them;
	# "stumbles": whom their Trample pushes is off balance.
	"padded_trapper": {"slot": "barding", "name": "Padded trapper", "armor": 27, "fatigue": 5, "price": 80,
		"desc": "Quilted linen over the back and the flanks, tied under the belly, with somebody's old blue shirt for a patch."},
	"leather_barding": {"slot": "barding", "name": "Boiled leather barding", "armor": 38, "fatigue": 9, "price": 155,
		"desc": "Oxblood plates of boiled leather, laced so that they slide over one another at a gallop."},
	"mail_trapper": {"slot": "barding", "name": "Mail trapper", "armor": 50, "fatigue": 13, "price": 280,
		"desc": "A coat of mail for the half that has no arms to lift a shield."},
	"plate_barding": {"slot": "barding", "name": "Plate barding", "armor": 74, "fatigue": 18, "price": 550, "late": true, "slows": 1,
		"desc": "Fluted steel over shoulder, flank and rump, edged in brass. The ground hears it coming."},
	"the_fordkeeper": {"slot": "barding", "name": "The Fordkeeper", "armor": 90, "fatigue": 16, "price": 1500, "slows": 1,
		"unique": true, "loot_only": true,
		"story": "Made for a mare of the eastern steppe who stood in a ford for a day and a night, alone, while her herd crossed behind her. The river left its line on the steel, and no smith has been able to polish it out."},
	"saddlebags": {"slot": "barding", "name": "Saddlebags", "armor": 3, "fatigue": 2, "price": 60, "bag": 2,
		"desc": "Two bags of brown leather, a rolled blanket and a copper pan. Nobody has ever asked a centaur to carry them twice."},
	"plain_shoes": {"slot": "hooves", "name": "Plain shoes", "armor": 0, "fatigue": 0, "price": 0, "basic": true},
	"light_shoes": {"slot": "hooves", "name": "Light shoes", "armor": 0, "fatigue": 0, "price": 90, "step": 1,
		"desc": "Thin, bright and filed to nothing, for those who mean to be elsewhere by evening."},
	"spiked_shoes": {"slot": "hooves", "name": "Spiked shoes", "armor": 3, "fatigue": 1, "price": 110, "holds": true,
		"desc": "Four square spikes to a shoe. Ice, mud and other people's shoulders are all the same to them."},
	"war_shoes": {"slot": "hooves", "name": "War shoes", "armor": 6, "fatigue": 2, "price": 160, "stumbles": true,
		"desc": "Heavy as a mace head, with a bar across the heel. They are not made for the road."},
	# Step 33e: the hands (gloves and gauntlets, a slot of their own, the owner 2026-12-19), a path of five grades. Their
	# points count with the body's, as the legs' and feet's do. Drawn as an icon (PixelArt.glove_image) until 33f's art.
	"leather_gloves": {"slot": "hands", "name": "Leather gloves", "armor": 9, "fatigue": 1, "price": 30, "look": "leather",
		"desc": "Thick riding gloves of oiled leather: they keep a grip dry and a palm whole."},
	"riveted_gloves": {"slot": "hands", "name": "Riveted gloves", "armor": 13, "fatigue": 2, "price": 65, "look": "riveted",
		"desc": "Leather gloves with iron studs riveted over the backs and the knuckles."},
	"mail_mittens": {"slot": "hands", "name": "Mail mittens", "armor": 17, "fatigue": 3, "price": 120, "look": "mail",
		"desc": "Mail sewn over padded mittens, the palms left in leather for the grip."},
	"plate_gauntlets": {"slot": "hands", "name": "Plate gauntlets", "armor": 22, "fatigue": 4, "price": 210, "look": "plate", "late": true,
		"desc": "Hourglass gauntlets of articulated steel plates, a knight's."},
	# Accessories: "bonus" adds to stats (read by Combatant.current_resolve() and current_initiative()).
	# "rare": seldom in a market, and never in a village's. "look": the icon drawn (PixelArt.item_texture).
	"bone_amulet": {"slot": "accessory", "name": "Bone amulet", "armor": 0, "price": 90, "rare": true,
		"bonus": {"resolve": 10}, "look": "amulet"},
	"silver_ring": {"slot": "accessory", "name": "Silver ring", "armor": 0, "price": 160, "rare": true,
		"bonus": {"initiative": 10}, "look": "ring"},
	"bronze_medallion": {"slot": "accessory", "name": "Bronze medallion", "armor": 0, "price": 280, "rare": true,
		"bonus": {"resolve": 15, "initiative": 5}, "look": "medallion"},
	# Step 23c: the named pieces that are worn (see the named weapons).
	"gilded_hauberk": {"slot": "chest", "name": "The Gilded Hauberk", "type": "medium", "armor": 132, "fatigue": 11, "price": 1400,
		"unique": true, "loot_only": true,
		"story": "Each ring was dipped in gold for a prince's wedding. He wore it to his first battle instead, and came home."},
	"coat_of_twelve_necks": {"slot": "chest", "name": "Coat of Twelve Necks", "type": "medium", "armor": 150, "fatigue": 11, "price": 1900,
		"unique": true, "loot_only": true, "tale": true, "path": "medium_armor", "fire_slides": true,
		"story": "Sewn by a whole village in one winter, a strip from under every jaw. Rain runs off it, and so does fire. Dogs will not lie near it."},
	"the_iron_saint": {"slot": "chest", "name": "The Iron Saint", "type": "heavy", "armor": 246, "fatigue": 26, "price": 2400,
		"unique": true, "loot_only": true,
		"story": "Plate made for a statue of a warrior saint, and worn by a smith's son when raiders came for the shrine."},
	"the_saints_hands": {"slot": "hands", "name": "The Saint's Hands", "armor": 28, "fatigue": 3, "price": 1100, "look": "gilded",
		"unique": true, "loot_only": true,
		"story": "Gauntlets made to cover the relic hands of Saint Corvin, who caught a falling blade meant for a child. No blade has cut the hands inside them since."},
	"crown_helm_of_hrafn": {"slot": "head", "name": "Crown-helm of Hrafn", "faction": "undead", "armor": 78, "fatigue": 8, "price": 1300, "look": "great_helm", "closed": true,
		"unique": true, "loot_only": true,
		"story": "A northern king's helm, with a thin crown hammered into the brow. Draugr bow to it, it is said, before they swing."},
	"the_doorward": {"slot": "left_hand", "picture": "the_doorward", "name": "The Doorward", "armor": 0, "durability": 100, "defense": 22, "ranged_defense": 34,
		"fatigue": 15, "price": 1300, "look": "tower", "unique": true, "loot_only": true,
		"story": "The door of a besieged keep, cut down and given straps. The keep never fell while it stood in the gate."},
	"tusk_of_the_first_chief": {"slot": "accessory", "name": "Tusk of the First Chief", "faction": "orc", "armor": 0, "price": 1100, "look": "amulet",
		"bonus": {"resolve": 25, "initiative": 5}, "unique": true, "loot_only": true,
		"story": "The tusk of the orc who first united the tribes, on a chain of human teeth. Orcs who see it hesitate."},
	"ring_of_the_drowned_queen": {"slot": "accessory", "name": "Ring of the Drowned Queen", "armor": 0, "price": 1100, "look": "ring",
		"bonus": {"initiative": 20, "resolve": 5}, "unique": true, "loot_only": true,
		"story": "Pulled from the lake where a queen fled her own court. Whoever wears it always seems to move first."},
	# Step 23b: two of the late game, rare and dear.
	"iron_torc": {"slot": "accessory", "name": "Iron torc", "armor": 0, "price": 460, "rare": true, "late": true,
		"bonus": {"resolve": 22}, "look": "amulet"},
	"gilded_ring": {"slot": "accessory", "name": "Gilded ring", "armor": 0, "price": 460, "rare": true, "late": true,
		"bonus": {"initiative": 15, "resolve": 5}, "look": "ring"},
	# ---- Step 33f: the new pieces that fill every armor, shield and accessory path (docs/armor_paths.md), each grade a
	# clear step. Art borrowed until painted: body, legs and feet wear the nearest piece's layers ("art_as"), helmets,
	# shields and accessories their kind's "look".
	# Body armor.
	"ring_jerkin": {"slot": "chest", "art_as": "scale_coat", "name": "Ring jerkin", "type": "medium", "armor": 42, "fatigue": 8, "price": 100,
		"desc": "A leather jerkin sewn all over with iron rings: a poor man's mail."},
	"old_breastplate": {"slot": "chest", "art_as": "coat_of_plates", "name": "Old breastplate", "type": "heavy", "armor": 90, "fatigue": 18, "price": 240,
		"desc": "A dented soldier's breastplate on leather straps, a generation old and heavy for what it covers."},
	"duellists_brigandine": {"slot": "chest", "art_as": "boiled_jack", "name": "Duellist's brigandine", "type": "light", "armor": 72, "fatigue": 8, "price": 330, "late": true,
		"desc": "Small steel plates riveted inside a coat of velvet: as light as a jack, nearly as hard as mail."},
	"the_red_jack": {"slot": "chest", "art_as": "boiled_jack", "name": "The Red Jack", "type": "light", "armor": 90, "fatigue": 7, "price": 1100,
		"unique": true, "loot_only": true,
		"story": "A jack of boiled leather dyed red with madder, worn by the captain of the Red Company through forty fights. It was never cut through, they say, because nobody dared to strike first."},
	# Helmets: open (helmet look) and closed (closed_helmet or great_helm look, "closed").
	"spangenhelm": {"slot": "head", "name": "Spangenhelm", "armor": 33, "fatigue": 5, "price": 90, "look": "closed_helmet", "closed": true,
		"desc": "An old helm of riveted iron bands, a mail curtain hanging over the face and neck."},
	"sallet": {"slot": "head", "name": "Sallet", "armor": 42, "fatigue": 5, "price": 230, "look": "helmet",
		"desc": "A smooth steel helm with a long tail over the neck, open at the face."},
	"bascinet": {"slot": "head", "name": "Bascinet", "armor": 56, "fatigue": 7, "price": 330, "look": "closed_helmet", "closed": true,
		"desc": "A pointed steel helm with a hinged visor and a mail collar."},
	"barbute": {"slot": "head", "name": "Barbute", "armor": 52, "fatigue": 6, "price": 380, "look": "helmet", "late": true,
		"desc": "A master's helm drawn from one sheet of steel, cut away at the face in a narrow T."},
	"the_bellmans_kettle": {"slot": "head", "name": "The Bellman's Kettle", "armor": 62, "fatigue": 5, "price": 1100, "look": "helmet",
		"unique": true, "loot_only": true,
		"story": "The kettle hat of a town's bellman, who rang the alarm from the tower and held its stair alone. Seven arrows struck it; the bell never stopped."},
	"the_houndskull": {"slot": "head", "name": "The Houndskull", "armor": 78, "fatigue": 8, "price": 1300, "look": "great_helm", "closed": true,
		"unique": true, "loot_only": true,
		"story": "A bascinet with a long snouted visor, made for a knight who swore to hunt down his brother's killer. He wore it eleven years, and took it off only once, at the end."},
	# Legs and feet.
	"splinted_leggings": {"slot": "legs", "art_as": "leather_leggings", "name": "Splinted leggings", "armor": 22, "fatigue": 5, "price": 90,
		"desc": "Leather leggings with strips of iron riveted down the shins and thighs."},
	"the_marchers_greaves": {"slot": "legs", "art_as": "plate_greaves", "name": "The Marcher's Greaves", "armor": 58, "fatigue": 11, "price": 1100,
		"unique": true, "loot_only": true,
		"story": "The greaves of a march-warden who walked the border wall every night for thirty years. The steel is worn thin at the knee, from kneeling at the graves of his men."},
	"iron_toed_boots": {"slot": "feet", "art_as": "hobnailed_boots", "name": "Iron-toed boots", "armor": 16, "fatigue": 4, "price": 65,
		"desc": "Hobnailed boots with an iron cap over the toes and a plate at the heel."},
	"splinted_boots": {"slot": "feet", "art_as": "hobnailed_boots", "name": "Splinted boots", "armor": 20, "fatigue": 5, "price": 110,
		"desc": "Tall boots with iron splints down the shin and a riveted steel toe."},
	"the_long_road": {"slot": "feet", "art_as": "sabatons", "name": "The Long Road", "armor": 32, "fatigue": 5, "price": 1100,
		"unique": true, "loot_only": true,
		"story": "Sabatons of a knight who walked barefoot to the holy city in penance and came home in these, given by a smith on the way who would take no pay."},
	# Shields: the buckler's path (a Shield bash, no wall), the round shield's, the heater's and the tower shield's.
	"steel_buckler": {"slot": "left_hand", "picture": "steel_buckler", "name": "Steel buckler", "armor": 0, "durability": 30, "defense": 7, "ranged_defense": 6, "fatigue": 3, "price": 140, "look": "buckler",
		"actions": ["shield_bash"], "desc": "A small round fist-shield of hammered steel, a boss in the middle."},
	"spiked_buckler": {"slot": "left_hand", "picture": "spiked_buckler", "name": "Spiked buckler", "armor": 0, "durability": 40, "defense": 9, "ranged_defense": 7, "fatigue": 4, "price": 290, "look": "buckler",
		"actions": ["shield_bash"], "desc": "A steel buckler with a long spike on its boss, as much a weapon as a guard."},
	"duellists_buckler": {"slot": "left_hand", "picture": "duellists_buckler", "name": "Duellist's buckler", "armor": 0, "durability": 50, "defense": 11, "ranged_defense": 9, "fatigue": 4, "price": 520, "look": "buckler", "late": true,
		"actions": ["shield_bash"], "desc": "A master's buckler with a hooked rim that catches a blade and turns it."},
	"the_masters_buckler": {"slot": "left_hand", "picture": "the_masters_buckler", "name": "The Master's Buckler", "armor": 0, "durability": 60, "defense": 13, "ranged_defense": 11, "fatigue": 3, "price": 1100, "look": "buckler",
		"actions": ["shield_bash"], "unique": true, "loot_only": true,
		"story": "The buckler of a fencing master who taught three kings. Its face is scored with ten thousand turned blows, and not one went through."},
	"iron_rimmed_shield": {"slot": "left_hand", "picture": "iron_rimmed_shield", "name": "Iron-rimmed shield", "armor": 0, "durability": 40, "defense": 12, "ranged_defense": 13, "fatigue": 8, "price": 140, "look": "wooden",
		"desc": "A round shield of linden boards, its rim bound with iron."},
	"bossed_war_shield": {"slot": "left_hand", "picture": "bossed_war_shield", "name": "Bossed war shield", "armor": 0, "durability": 60, "defense": 18, "ranged_defense": 23, "fatigue": 12, "price": 520, "look": "reinforced", "late": true,
		"desc": "A master's round shield faced with leather over steel bands, a great steel boss in the middle."},
	"the_sea_kings_board": {"slot": "left_hand", "picture": "the_sea_kings_board", "name": "The Sea-King's Board", "armor": 0, "durability": 75, "defense": 20, "ranged_defense": 26, "fatigue": 11, "price": 1150, "look": "reinforced",
		"unique": true, "loot_only": true,
		"story": "The round shield of a sea-king, painted with a longship. When his own ship went down, it floated him home."},
	"board_heater": {"slot": "left_hand", "picture": "board_heater", "name": "Board heater", "armor": 0, "durability": 35, "defense": 11, "ranged_defense": 11, "fatigue": 6, "price": 70, "look": "heater",
		"desc": "A plain heater shield of boards under rawhide, a militia's."},
	"painted_heater": {"slot": "left_hand", "picture": "painted_heater", "name": "Painted heater", "armor": 0, "durability": 45, "defense": 14, "ranged_defense": 14, "fatigue": 7, "price": 170, "look": "heater",
		"desc": "A heater faced with linen and painted with its bearer's colours, rimmed in iron."},
	"knights_heater": {"slot": "left_hand", "picture": "knights_heater", "name": "Knight's heater", "armor": 0, "durability": 70, "defense": 20, "ranged_defense": 21, "fatigue": 9, "price": 560, "look": "heater", "late": true,
		"desc": "A knight's shield of laminated wood and steel, light for its strength, blazoned in gold."},
	"the_last_blazon": {"slot": "left_hand", "picture": "the_last_blazon", "name": "The Last Blazon", "armor": 0, "durability": 85, "defense": 23, "ranged_defense": 24, "fatigue": 8, "price": 1200, "look": "heater",
		"unique": true, "loot_only": true,
		"story": "A heater whose arms nobody can name any more: the house that bore them died to the last man holding a river ford, and the shield was all that came back."},
	"wicker_pavise": {"slot": "left_hand", "picture": "wicker_pavise", "name": "Wicker pavise", "armor": 0, "durability": 35, "defense": 12, "ranged_defense": 17, "fatigue": 13, "price": 80, "look": "tower",
		"desc": "A tall shield of woven willow over a frame, cheap and light for its size, that stops an arrow more often than not."},
	"boarded_pavise": {"slot": "left_hand", "picture": "boarded_pavise", "name": "Boarded pavise", "armor": 0, "durability": 50, "defense": 15, "ranged_defense": 23, "fatigue": 14, "price": 180, "look": "tower",
		"desc": "A tall shield of planks under canvas, a ridge down its middle."},
	"iron_faced_pavise": {"slot": "left_hand", "picture": "iron_faced_pavise", "name": "Iron-faced pavise", "armor": 0, "durability": 65, "defense": 18, "ranged_defense": 27, "fatigue": 16, "price": 360, "look": "tower",
		"desc": "A pavise faced with iron sheets, heavy enough to stand on its own."},
	# Accessories: the amulet's path (Resolve), the ring's (Initiative), the medallion's (both).
	"saints_pendant": {"slot": "accessory", "name": "Saint's pendant", "armor": 0, "price": 160, "rare": true, "look": "amulet",
		"bonus": {"resolve": 14}, "desc": "A pewter saint on a leather cord, blessed at a roadside shrine."},
	"oathstone": {"slot": "accessory", "name": "Oathstone", "armor": 0, "price": 300, "rare": true, "look": "amulet",
		"bonus": {"resolve": 18}, "desc": "A black stone carved with an old oath, worn by those who swore it."},
	"the_widows_locket": {"slot": "accessory", "name": "The Widow's Locket", "armor": 0, "price": 1100, "look": "amulet",
		"bonus": {"resolve": 28}, "unique": true, "loot_only": true,
		"story": "A locket with a lock of a woman's hair, worn by a soldier who promised to come home. He did, eleven times."},
	"copper_ring": {"slot": "accessory", "name": "Copper ring", "armor": 0, "price": 60, "rare": true, "look": "ring",
		"bonus": {"initiative": 6}, "desc": "A plain copper band, worn for luck by men who need it."},
	"falconers_ring": {"slot": "accessory", "name": "Falconer's ring", "armor": 0, "price": 300, "rare": true, "look": "ring",
		"bonus": {"initiative": 13}, "desc": "A silver ring with a falcon's eye of amber, said to quicken the hand."},
	"tin_medal": {"slot": "accessory", "name": "Tin medal", "armor": 0, "price": 70, "rare": true, "look": "medallion",
		"bonus": {"resolve": 5, "initiative": 3}, "desc": "A tin medal given out after a war nobody remembers."},
	"silver_medal": {"slot": "accessory", "name": "Silver medal", "armor": 0, "price": 170, "rare": true, "look": "medallion",
		"bonus": {"resolve": 8, "initiative": 4}, "desc": "A silver medal of a city's militia, given for a siege held."},
	"gilded_medallion": {"slot": "accessory", "name": "Gilded medallion", "armor": 0, "price": 500, "rare": true, "late": true, "look": "medallion",
		"bonus": {"resolve": 18, "initiative": 8}, "desc": "A gilded medallion of a lord's household guard, with his arms in enamel."},
	"the_captains_star": {"slot": "accessory", "name": "The Captain's Star", "armor": 0, "price": 1150, "look": "medallion",
		"bonus": {"resolve": 22, "initiative": 10}, "unique": true, "loot_only": true,
		"story": "A star of gold a dying captain gave the youngest of his company, and the company with it. It has passed hand to hand since, and every bearer has led."},
	# Step 23h-2: the quivers, in the usable-item slot. "ammo": what they hold (a bow needs arrows, a crossbow bolts:
	# AMMO_FOR_FAMILY); "shots": how many a battle, all back after it (picked up, fletched anew). Every market has the plain
	# ones (Town.refresh_market); the great ones come by the dice like any piece.
	"arrow_quiver": {"slot": "usable", "name": "Quiver of arrows", "armor": 0, "fatigue": 1, "price": 30, "ammo": "arrow", "shots": 12, "look": "quiver",
		"desc": "Goose-fletched arrows in a leather quiver at the hip. A bow shoots none without it."},
	"great_quiver": {"slot": "usable", "name": "Great quiver", "armor": 0, "fatigue": 2, "price": 110, "ammo": "arrow", "shots": 20, "look": "quiver",
		"desc": "A deep quiver of war arrows, enough for a long fight."},
	"bolt_case": {"slot": "usable", "name": "Case of bolts", "armor": 0, "fatigue": 1, "price": 40, "ammo": "bolt", "shots": 10, "look": "bolt_case",
		"desc": "Square-headed bolts in a hard case. A crossbow shoots none without it."},
	"great_bolt_case": {"slot": "usable", "name": "Great bolt case", "armor": 0, "fatigue": 2, "price": 130, "ammo": "bolt", "shots": 16, "look": "bolt_case",
		"desc": "A deep case of bolts, enough for a long fight."},
	# Step 42c, the alchemist's flasks: "flask": the action whoever carries one has, once: it is gone when used. Only alchemists sell them (Town.refresh_shop).
	"adder_oil": {"slot": "usable", "name": "Adder oil", "armor": 0, "fatigue": 0, "price": 70, "flask": "oil_the_blade", "look": "oil",
		"desc": "Green, thin, in a flat bottle with a rag round its neck. Wipe the blade once, and do not lick anything."},
	"smoke_pot": {"slot": "usable", "name": "Smoke pot", "armor": 0, "fatigue": 0, "price": 55, "flask": "throw_smoke", "look": "smoke",
		"desc": "A clay pot of pitch, wool grease and something the alchemist will not name. It breaks with a cough."},
	"fire_pot": {"slot": "usable", "name": "Fire pot", "armor": 0, "fatigue": 0, "price": 90, "flask": "throw_fire", "look": "fire",
		"desc": "Naphtha in thin clay, with a wick. Carried by the careful, and by those who used to be careless."},
	"waking_salts": {"slot": "usable", "name": "Waking salts", "armor": 0, "fatigue": 0, "price": 45, "flask": "break_the_salts", "look": "salts",
		"desc": "White crystals in a horn with a waxed lid. A horse once stood up again from one breath, and it had not even been asleep."},
}
## Step 23h-2: the ammunition each kind of shooting weapon needs in the usable-item slot, and the plain quiver each is given.
const AMMO_FOR_FAMILY := {"bow": "arrow", "crossbow": "bolt"}
const BASIC_AMMO := {"arrow": "arrow_quiver", "bolt": "bolt_case"}
## Step 23h-2: what a Rain of arrows looses (the other shots one each: Battle.ammo_cost).
const RAIN_ARROWS := 3
## The stats an item "bonus" may raise.
const BONUS_STATS := ["resolve", "initiative"]

## The eight places a unit wears gear, in the order the sheets show them. Weapons go in the right hand,
## shields in the left, body armor on the chest ("slot" on each item of ARMORS). Step 23h-1: the usable item ("usable"),
## the quivers' place from 23h-2 on.
## Step 33e: the hands (gloves and gauntlets), after the feet. Step 45a: a centaur has a barding and hooves in place of legs and feet (BODY_TYPES).
const GEAR_SLOTS := ["right_hand", "left_hand", "head", "chest", "legs", "feet", "barding", "hooves", "hands", "accessory", "usable"]
const SLOT_NAMES := {
	"right_hand": "Right hand", "left_hand": "Left hand", "head": "Head", "chest": "Chest",
	"legs": "Legs", "feet": "Feet", "barding": "Barding", "hooves": "Hooves", "hands": "Hands", "accessory": "Accessory", "usable": "Usable item",
}
## Step 23h-1, the bag: how many items of any kind each person carries besides what they wear (Combatant.bag), the AP a
## swap of one with what they hold costs in battle (Battle.swap_from_bag), and the slots a swap may change in battle
## (armor takes too long to put on in a fight: only outside one).
const BAG_SIZE := 3
const BAG_SWAP_AP := 3
const BAG_BATTLE_SLOTS := ["right_hand", "left_hand", "usable"]
## Which slots each body has (a race's "body", humanoid by default). Beasts change none: their natural
## weapon stays in the right hand, but nothing can be put on or taken off.
## An item may list the bodies it "fit"s ("fit": ["humanoid"]); without it, it fits any body with its slot.
const BODY_TYPES := {
	"humanoid": ["right_hand", "left_hand", "head", "chest", "legs", "feet", "hands", "accessory", "usable"],
	"centaur": ["right_hand", "left_hand", "head", "chest", "barding", "hooves", "hands", "accessory", "usable"],
	"beast": [],
	"object": [],  # a cargo wagon wears nothing
}

## Better version of each item: strong warbands sometimes show up with it.
const UPGRADES := {
	# Step 33c: the weapons people make climb their paths (WEAPON_PATHS), a grade at a time, Common to Masterwork.
	"sword": "arming_sword", "arming_sword": "broadsword", "broadsword": "knights_sword", "longsword": "bastard_sword", "bastard_sword": "greatsword", "greatsword": "zweihander",
	"spear": "boar_spear", "boar_spear": "winged_spear", "winged_spear": "ox_tongue_spear", "pitchfork": "war_spear", "war_spear": "ranseur", "ranseur": "partisan",
	"axe": "horsemans_axe", "horsemans_axe": "battle_axe", "battle_axe": "captains_axe", "woodcutter_axe": "war_axe", "war_axe": "broad_axe", "broad_axe": "dane_axe",
	"cleaver": "chopper", "chopper": "falchion", "falchion": "grand_messer", "butchers_great_cleaver": "great_cleaver", "great_cleaver": "war_knife", "war_knife": "kriegsmesser",
	"billhook": "voulge", "voulge": "glaive", "glaive": "halberd", "club": "hammer", "hammer": "war_mace", "war_mace": "morning_star",
	"mallet": "war_maul", "war_maul": "great_hammer", "great_hammer": "knights_maul", "ball_and_chain": "flail", "flail": "spiked_flail", "spiked_flail": "twin_flail",
	"threshing_flail": "war_flail", "war_flail": "great_flail", "great_flail": "knights_flail", "dagger": "seax", "seax": "stiletto", "stiletto": "rondel_dagger",
	"bow": "hunting_bow", "hunting_bow": "longbow", "longbow": "war_bow", "light_crossbow": "crossbow", "crossbow": "heavy_crossbow", "heavy_crossbow": "arbalest",
	"javelin": "barbed_javelin", "barbed_javelin": "angon", "throwing_axe": "francisca", "francisca": "hurlbat",
	
	# Step 33e: armor climbs its own path (ARMOR_PATHS), a grade at a time, Common to Masterwork (33f: every path full);
	# clothes into the first piece of theirs.
	"tunic": "gambeson", "hood": "helmet",
	"gambeson": "leather_armor", "leather_armor": "boiled_jack", "boiled_jack": "duellists_brigandine",
	"ring_jerkin": "scale_coat", "scale_coat": "chainmail", "chainmail": "riveted_mail",
	"old_breastplate": "coat_of_plates", "coat_of_plates": "plate_armor", "plate_armor": "full_plate",
	"helmet": "kettle_hat", "kettle_hat": "sallet", "sallet": "barbute",
	"spangenhelm": "closed_helmet", "closed_helmet": "bascinet", "bascinet": "great_helm",
	"leather_gloves": "riveted_gloves", "riveted_gloves": "mail_mittens", "mail_mittens": "plate_gauntlets",
	"padded_trapper": "leather_barding", "leather_barding": "mail_trapper", "mail_trapper": "plate_barding",  # step 45a
	"splinted_leggings": "mail_chausses", "mail_chausses": "plate_greaves",
	"iron_toed_boots": "splinted_boots", "splinted_boots": "sabatons",
	"buckler": "steel_buckler", "steel_buckler": "spiked_buckler", "spiked_buckler": "duellists_buckler",
	"wooden_shield": "iron_rimmed_shield", "iron_rimmed_shield": "reinforced_shield", "reinforced_shield": "bossed_war_shield",
	"board_heater": "painted_heater", "painted_heater": "heater_shield", "heater_shield": "knights_heater",
	"wicker_pavise": "boarded_pavise", "boarded_pavise": "iron_faced_pavise", "iron_faced_pavise": "tower_shield",
	"bone_amulet": "saints_pendant", "saints_pendant": "oathstone", "oathstone": "iron_torc",
	"copper_ring": "silver_ring", "silver_ring": "falconers_ring", "falconers_ring": "gilded_ring",
	"tin_medal": "silver_medal", "silver_medal": "bronze_medallion", "bronze_medallion": "gilded_medallion",
	"wool_trousers": "leather_leggings", "hide_leggings": "leather_leggings", "patched_trousers": "leather_leggings",
	"grave_rags": "leather_leggings", "leather_leggings": "splinted_leggings",
	"leather_boots": "hobnailed_boots", "fur_boots": "hobnailed_boots", "foot_wraps": "hobnailed_boots",
	"rotted_boots": "hobnailed_boots", "hobnailed_boots": "iron_toed_boots",
	# Step 23b: the masterwork step, only for the deadly and legendary warbands (Combatant.LATE_UPGRADE_MIN).
	
	
	# The man-made mauls (2026-12-18): the mallet to the war maul, the war maul to the knight's maul (the late step).
	
	# Step 23f: each faction's own ladder, low to legendary (the last step "late"); an orc, goblin or undead never steps onto
	# another maker's piece (Combatant.upgrade_gear checks "faction"), so their basic legs and feet stay as they are.
	# (Step 23h-4: each orc weapon line on its own four grades; the cleaver no longer climbs into the axe.)
	"orc_cleaver": "orc_butcher_slab", "orc_butcher_slab": "orc_flaying_cleaver", "orc_flaying_cleaver": "orc_maw_cleaver",
	"orc_axe": "orc_hewer", "orc_hewer": "orc_crescent_axe", "orc_crescent_axe": "orc_skullreaver",
	"spiked_club": "orc_ironclub", "orc_ironclub": "orc_skullcrusher", "orc_skullcrusher": "orc_bonebreaker",
	"orc_stone_hammer": "orc_pick_hammer", "orc_pick_hammer": "orc_rivet_driver", "orc_rivet_driver": "orc_anvilfist",
	"orc_great_cleaver": "orc_headtaker", "orc_headtaker": "orc_bonesplitter", "orc_bonesplitter": "orc_gutripper",
	"orc_great_axe": "orc_twin_moon_axe", "orc_twin_moon_axe": "orc_chieftains_axe", "orc_chieftains_axe": "orc_worldsplitter",
	"orc_maul": "orc_iron_maul", "orc_iron_maul": "orc_rams_head_maul", "orc_rams_head_maul": "orc_gatebreaker",
	"orc_heavy_javelin": "orc_barbed_javelin", "orc_barbed_javelin": "orc_iron_spit", "orc_iron_spit": "orc_chiefs_skewer",
	"orc_throwing_axe": "orc_hurling_axe", "orc_hurling_axe": "orc_skull_hatchet", "orc_skull_hatchet": "orc_bloodmoon_axe",
	"orc_hide_jerkin": "orc_scrap_mail", "orc_scrap_mail": "orc_pot_plates", "orc_pot_plates": "orc_black_warplate",
	"orc_bone_cap": "orc_horned_helm", "orc_horned_helm": "orc_iron_mask", "orc_iron_mask": "orc_dread_helm",
	"orc_hide_shield": "orc_iron_bound_shield", "orc_iron_bound_shield": "orc_door_shield", "orc_door_shield": "orc_skull_wall",
	"goblin_shiv": "goblin_notched_knife", "goblin_notched_knife": "goblin_wyrmtooth", "goblin_wyrmtooth": "goblin_nightblade",
	# (Step 23h-5: each goblin weapon line on its own four grades; the sickle no longer climbs into the knives.)
	"goblin_sickle": "goblin_hookblade", "goblin_hookblade": "goblin_gutting_hook", "goblin_gutting_hook": "goblin_reapers_grin",
	"goblin_scrap_sword": "goblin_sawback", "goblin_sawback": "goblin_fang_sword", "goblin_fang_sword": "goblin_grinning_edge",
	"goblin_spear": "goblin_hook_spear", "goblin_hook_spear": "goblin_barbed_pike", "goblin_barbed_pike": "goblin_kings_sting",
	"goblin_pole_cleaver": "goblin_crows_beak", "goblin_crows_beak": "goblin_gutting_glaive", "goblin_gutting_glaive": "goblin_moonhook",
	"goblin_bow": "goblin_recurve_bow", "goblin_recurve_bow": "goblin_barbed_bow", "goblin_barbed_bow": "goblin_widowmaker",
	"goblin_crank_bow": "goblin_spitfire", "goblin_spitfire": "goblin_ratcatcher", "goblin_ratcatcher": "goblin_deathwhistle",
	"goblin_darts": "goblin_barbed_darts", "goblin_barbed_darts": "goblin_wasp_darts", "goblin_wasp_darts": "goblin_widows_kiss",
	"goblin_throwing_knives": "goblin_balanced_knives", "goblin_balanced_knives": "goblin_whisper_knives", "goblin_whisper_knives": "goblin_nightfall_knives",
	"goblin_patched_jerkin": "goblin_scrap_shirt", "goblin_scrap_shirt": "goblin_lizard_scale", "goblin_lizard_scale": "goblin_shadow_mail",
	"goblin_red_cap": "goblin_pot_helm", "goblin_pot_helm": "goblin_spiked_helm", "goblin_spiked_helm": "goblin_crowned_helm",
	"goblin_pot_lid": "goblin_board_shield", "goblin_board_shield": "goblin_bone_shield", "goblin_bone_shield": "goblin_troll_hide_shield",
	"rusted_sword": "barrow_blade", "barrow_blade": "legion_sword", "legion_sword": "grave_kings_blade",
	"old_spear": "legion_spear", "legion_spear": "barrow_pike", "barrow_pike": "deathless_spear",
	# (Step 23h-6: each undead weapon line on its own four grades.)
	"bearded_axe": "draugr_war_axe", "draugr_war_axe": "draugr_rime_axe", "draugr_rime_axe": "draugr_doom_axe",
	"flanged_mace": "barrow_maul", "barrow_maul": "mourning_mace", "mourning_mace": "deathknell",
	"rusted_greatsword": "barrow_greatsword", "barrow_greatsword": "gravewarden_sword", "gravewarden_sword": "draugr_kingsword",
	"barrow_long_axe": "draugr_broad_axe", "draugr_broad_axe": "wights_axe", "wights_axe": "hels_harvest",
	"grave_pilum": "legion_pilum", "legion_pilum": "barrow_pilum", "barrow_pilum": "deathless_pilum",
	"bone_bow": "barrow_bow", "barrow_bow": "legion_bow", "legion_bow": "wraith_bow",
	"grave_wrappings": "barrow_mail", "barrow_mail": "barrow_plate", "barrow_plate": "deathless_plate",
	"grave_cap": "legion_helm", "legion_helm": "barrow_visor", "barrow_visor": "death_mask_helm",
	"rotted_shield": "legion_shield", "legion_shield": "barrow_tower", "barrow_tower": "kings_ward",
}

## Step 33a: the grades of the weapons, low to high (docs/todo.md, step 33). A weapon people make sits on a path
## (WEAPON_PATHS) at its grade; the peoples' own lines take theirs from their place on their ladder in UPGRADES (four
## grades, Common to Masterwork); a named piece ("unique") is Named. Armor, shields and accessories get theirs in 33e.
const GRADES := ["common", "quality", "professional", "masterwork", "named"]
const GRADE_NAMES := {"common": "Common", "quality": "Quality", "professional": "Professional", "masterwork": "Masterwork",
	"named": "Named"}
## Step 33a: the paths of the weapons people make, a weapon at each grade (GRADES order; thrown weapons have three).
## "" is a grade whose weapon is still to make (33c). Every weapon people make is on exactly one path.
const WEAPON_PATHS := {
	"sword": ["sword", "arming_sword", "broadsword", "knights_sword", "mercy_of_saint_ilse"],
	"two_handed_sword": ["longsword", "bastard_sword", "greatsword", "zweihander", "the_bridge_warden"],
	"spear": ["spear", "boar_spear", "winged_spear", "ox_tongue_spear", "the_last_boar"],
	"two_handed_spear": ["pitchfork", "war_spear", "ranseur", "partisan", "the_long_answer"],
	"axe": ["axe", "horsemans_axe", "battle_axe", "captains_axe", "grandmothers_axe"],
	"two_handed_axe": ["woodcutter_axe", "war_axe", "broad_axe", "dane_axe", "treefall"],
	"cleaver": ["cleaver", "chopper", "falchion", "grand_messer", "the_butcher_of_veyle"],
	"two_handed_cleaver": ["butchers_great_cleaver", "great_cleaver", "war_knife", "kriegsmesser", "red_harvest"],
	"polearm": ["billhook", "voulge", "glaive", "halberd", "the_ferry_hook"],
	"blunt": ["club", "hammer", "war_mace", "morning_star", "the_bishops_rod"],
	"two_handed_blunt": ["mallet", "war_maul", "great_hammer", "knights_maul", "anvil_song"],
	"flail": ["ball_and_chain", "flail", "spiked_flail", "twin_flail", "the_penitent"],
	"two_handed_flail": ["threshing_flail", "war_flail", "great_flail", "knights_flail", "threshing_day"],
	"dagger": ["dagger", "seax", "stiletto", "rondel_dagger", "the_last_word"],
	"bow": ["bow", "hunting_bow", "longbow", "war_bow", "herons_neck"],
	"crossbow": ["light_crossbow", "crossbow", "heavy_crossbow", "arbalest", "the_magistrate"],
	"javelin": ["javelin", "barbed_javelin", "angon"],
	"throwing_axe": ["throwing_axe", "francisca", "hurlbat"],
}

## Step 33e: the paths of the armor, shields and accessories people make (the owner, 2026-12-19, docs/armor_paths.md), one
## piece a grade (GRADES), every path full since 33f. Body armor by weight (heavier: more armor, more fatigue; the
## next grade of a weight always beats the one below), helmets open or closed (closed: more armor, worse at shooting),
## gloves, legs and feet, four kinds of shield, three of accessory. The tunic and the hood stay below Common, as clothes.
const ARMOR_PATHS := {
	"light_armor": ["gambeson", "leather_armor", "boiled_jack", "duellists_brigandine", "the_red_jack"],
	"medium_armor": ["ring_jerkin", "scale_coat", "chainmail", "riveted_mail", "gilded_hauberk"],
	"heavy_armor": ["old_breastplate", "coat_of_plates", "plate_armor", "full_plate", "the_iron_saint"],
	"open_helmet": ["helmet", "kettle_hat", "sallet", "barbute", "the_bellmans_kettle"],
	"closed_helmet": ["spangenhelm", "closed_helmet", "bascinet", "great_helm", "the_houndskull"],
	"hands": ["leather_gloves", "riveted_gloves", "mail_mittens", "plate_gauntlets", "the_saints_hands"],
	"legs": ["leather_leggings", "splinted_leggings", "mail_chausses", "plate_greaves", "the_marchers_greaves"],
	"feet": ["hobnailed_boots", "iron_toed_boots", "splinted_boots", "sabatons", "the_long_road"],
	"barding": ["padded_trapper", "leather_barding", "mail_trapper", "plate_barding", "the_fordkeeper"],  # step 45a
	"buckler": ["buckler", "steel_buckler", "spiked_buckler", "duellists_buckler", "the_masters_buckler"],
	"round_shield": ["wooden_shield", "iron_rimmed_shield", "reinforced_shield", "bossed_war_shield", "the_sea_kings_board"],
	"heater": ["board_heater", "painted_heater", "heater_shield", "knights_heater", "the_last_blazon"],
	"tower_shield": ["wicker_pavise", "boarded_pavise", "iron_faced_pavise", "tower_shield", "the_doorward"],
	"amulet": ["bone_amulet", "saints_pendant", "oathstone", "iron_torc", "the_widows_locket"],
	"ring": ["copper_ring", "silver_ring", "falconers_ring", "gilded_ring", "ring_of_the_drowned_queen"],
	"medallion": ["tin_medal", "silver_medal", "bronze_medallion", "gilded_medallion", "the_captains_star"],
}
## Step 33e: what each armor path's pieces are called in an item's summary ("closed helmet (Quality), ...").
const ARMOR_KIND_NAMES := {
	"light_armor": "light armor", "medium_armor": "medium armor", "heavy_armor": "heavy armor",
	"open_helmet": "open helmet", "closed_helmet": "closed helmet", "hands": "gloves", "legs": "leg armor", "feet": "boots", "barding": "barding", "hooves": "horseshoes",
	"buckler": "buckler", "round_shield": "round shield", "heater": "heater shield", "tower_shield": "tower shield",
	"amulet": "amulet", "ring": "ring", "medallion": "medallion",
}
## Step 33e: what a closed helmet costs its wearer's shots and throws (the owner: ranged accuracy; vision range comes with
## step 34's fog of war); a Masterwork or Named one, with a better visor, half.
const CLOSED_HELM_RANGED_HIT := -10
const CLOSED_HELM_RANGED_HIT_FINE := -5
## Step 34a (the fog of war, docs/fog_of_war.md): how many tiles away a fighter sees, counted as distance is, along a line
## trees and rocks do not block (the line a shot takes). A closed helmet takes some away (less with a better visor), the eyes'
## traits and skills add or take, never below SIGHT_MIN; the tiles next to them are always seen.
const SIGHT_BASE := 7
const SIGHT_CLOSED_HELM := -2
const SIGHT_CLOSED_HELM_FINE := -1
const SIGHT_KEEN := 1  # Farsighted, Keen-eyed, Sharp-eyed
const SIGHT_SHORT := -2  # Shortsighted
const SIGHT_LOOKOUT := 2  # the cliff lookout's background
const SIGHT_EAGLE_EYE := 1  # the bows' Eagle eye
const SIGHT_MIN := 2
## Step 34d: the battle's hour (the world's) costs sight: at night (21:00 to 5:00) 3 tiles, at dawn (5:00 to 7:00) and dusk
## (18:00 to 21:00) 1. The undead see in the dark (the owner, 2026-12-20: they alone).
const SIGHT_NIGHT := -3
const SIGHT_TWILIGHT := -1
const SIGHT_KEEN_TRAITS := ["farsighted", "keen_eyed", "sharp_eyed"]

## Kits: the ready-made fighters of the enemies, the allies and the beasts (what used to be classes). Since step 12a
## nobody in the company has a kit: a recruit is a background and a race (see BACKGROUNDS).
## Stats (step 13a): a kit's fighter is rolled like a recruit, then levelled up (Combatant.create):
##   "background": who the fighter is, for kits of people (a raider kit is a raider): its stat ranges, flat bonus
##   and Prowess weights;
##   "stats": ranges [min, max] of the kit's own, over the background's: what its role changes (a raider archer
##   trained the bow); kits without a background (monsters, beasts, the escorts' clients) give all seven;
##   "level": [min, max], the level it is born at (missing: 1). Each level above the first is a level up, spent
##   on the "focus" stats (missing: Aim, Initiative and Ranged Def. for bowmen, Attack, Health and Defense for
##   the rest; see kit_focus), as much as its Prowess lets each rise. Ranges of leaders are lower, so the
##   level ups bring them to the old numbers on average (tools/kit_stats.gd prints the averages).
## "right_hand", "chest", "head" and "left_hand": starting gear, by slot (see GEAR_SLOTS; "weapons": one of these
## in the right hand, at random; "shield_chance": chance to come with a wooden shield).
## "title_female": the title of a woman of the kit, where English has one ("Swordswoman");
## other languages give every title a woman's form (see Loc.tg).
## "skills": skills that come with the kit (e.g. the chief knows War Cry).
## "look": appearance details that do not come from items (mask, plume).
## "loot": average gold the enemy leaves when defeated.
const KITS := {
	# ---- Sellswords: soldiers for hire, the way the company used to start. Nobody recruits them now; old saves map
	# them to backgrounds (OLD_CLASS_BACKGROUNDS) and the tests use them as plain fighters: always level 1 (step 13a).
	"swordsman": {
		"title": "Swordsman", "title_female": "Swordswoman", "plural": "Swordsmen", "background": "border_veteran",
		"right_hand": "sword", "chest": "chainmail", "head": "helmet", "left_hand": "wooden_shield",
		"look": {},
	},
	"spearman": {
		"title": "Spearman", "title_female": "Spearwoman", "plural": "Spearmen", "background": "border_veteran",
		"right_hand": "spear", "chest": "leather_armor", "head": "helmet",
		"stats": {"melee_skill": [55, 63], "melee_defense": [6, 12], "max_hp": [34, 42], "resolve": [36, 44]},
		"look": {},
	},
	"archer": {
		"title": "Archer", "plural": "Archers", "background": "hunter",
		"right_hand": "bow", "chest": "gambeson", "head": "hood",
		"look": {},
	},
	"raider": {
		"title": "Raider", "plural": "Raiders", "background": "reaver",
		"desc": "Robbed travellers on the roads. Knows how to fight dirty.",
		"right_hand": "axe", "weapons": ["axe", "axe", "club", "cleaver", "hammer", "flail", "woodcutter_axe"],
		"chest": "leather_armor", "head": "hood", "shield_chance": 0.4,
		"left_hand": "javelin", "bag": ["javelin"],  # step 23h-3: javelins when no shield, a spare in the bag
		"level": [1, 2],
		"stats": {"max_hp": [30, 40], "melee_skill": [51, 59]},
		"loot": 20,
		"look": {"mask": true},
	},
	"raider_archer": {
		"title": "Raider Archer", "plural": "Raider Archers", "background": "reaver",
		"desc": "Robbed travellers on the roads. Knows how to fight dirty.",
		"right_hand": "bow", "weapons": ["bow", "bow", "crossbow"], "chest": "", "head": "hood",
		"level": [1, 2],
		"stats": {"max_hp": [24, 32], "melee_skill": [30, 40], "ranged_skill": [50, 60], "melee_defense": [2, 8],
			"ranged_defense": [7, 13], "initiative": [98, 112], "resolve": [26, 34]},
		"loot": 18,
		"look": {"mask": true},
	},
	"raider_chief": {
		"title": "Raider Chief", "plural": "Raider Chiefs", "background": "reaver",
		"desc": "Robbed travellers on the roads. Knows how to fight dirty.",
		"right_hand": "axe", "chest": "chainmail", "head": "closed_helmet", "left_hand": "buckler",  # a bash (17c)
		"accessory": "bone_amulet",  # +10 Resolve: 50 + 10, as brave as before the amulet
		"level": [4, 6],
		"stats": {"max_hp": [40, 50], "melee_skill": [54, 60], "melee_defense": [6, 10], "ranged_defense": [12, 18],
			"resolve": [45, 55]},
		"loot": 80, "leader": true, "skills": ["war_cry"],
		"look": {"mask": true, "plume": true},
	},
	# Step 23a: the bandits of the middle and late campaign (strong warbands and up).
	"bandit_brute": {
		"title": "Brute", "plural": "Brutes", "background": "reaver",
		"desc": "The biggest of the gang, with the biggest axe. Hits like a falling tree and guards like one.",
		"right_hand": "woodcutter_axe", "weapons": ["woodcutter_axe", "woodcutter_axe", "war_axe", "greatsword", "mallet"],
		"chest": "leather_armor", "head": "helmet",
		"level": [2, 3],
		"stats": {"max_hp": [44, 54], "melee_skill": [52, 60], "melee_defense": [0, 4], "ranged_defense": [2, 6],
			"initiative": [84, 96], "resolve": [40, 50]},
		"loot": 30,
		"look": {"mask": true},
	},
	"deserter": {
		"title": "Deserter", "plural": "Deserters", "background": "border_veteran",
		"desc": "Ran from a lord's army with its spear and its drill. Holds a line better than any bandit.",
		"right_hand": "spear", "weapons": ["spear", "spear", "war_spear", "sword"],
		"chest": "scale_coat", "head": "helmet", "shield_chance": 0.6,
		"left_hand": "throwing_axe", "bag": ["throwing_axe"],  # step 23h-3
		"level": [2, 4],
		"stats": {"max_hp": [36, 44], "melee_skill": [56, 64], "melee_defense": [10, 16], "ranged_defense": [8, 14],
			"initiative": [96, 108], "resolve": [38, 48]},
		"loot": 35,
		"look": {},
	},
	"bandit_crossbowman": {
		"title": "Crossbowman", "title_female": "Crossbowwoman", "plural": "Crossbowmen", "background": "reaver",
		"desc": "A stolen crossbow and the patience to use it. Slow to load, and a bolt goes through mail.",
		"right_hand": "crossbow", "chest": "gambeson", "head": "helmet",
		"level": [2, 3],
		"stats": {"max_hp": [28, 36], "melee_skill": [34, 42], "ranged_skill": [56, 64], "melee_defense": [2, 8],
			"ranged_defense": [8, 14], "initiative": [92, 104], "resolve": [32, 40]},
		"loot": 30,
		"look": {"mask": true},
	},
	"robber_baron": {
		"title": "Robber Baron", "title_female": "Robber Baroness", "plural": "Robber Barons", "background": "reaver",
		"desc": "A fallen knight who rules the roads of a whole region. Fine steel, a heavy coat and a hundred debts.",
		"right_hand": "broadsword", "chest": "coat_of_plates", "head": "closed_helmet", "left_hand": "reinforced_shield",
		"accessory": "bronze_medallion",
		"level": [7, 9],
		"stats": {"max_hp": [46, 56], "melee_skill": [58, 64], "melee_defense": [10, 14], "ranged_defense": [14, 20],
			"resolve": [50, 60]},
		"loot": 200, "leader": true, "skills": ["war_cry"],
		"look": {"plume": true},
	},	# Step 33g: the bandits' warbands by step (docs/warbands_by_step.md): thugs and poachers at the bottom, an outlaw
	# captain over the professionals, sworn blades with the robber knights, a renegade captain over a whole company.
	"thug": {
		"title": "Thug", "plural": "Thugs", "background": "reaver",
		"desc": "A village tough out for a purse, with whatever was at hand when he left home.",
		"right_hand": "club", "weapons": ["club", "club", "dagger", "axe", "woodcutter_axe", "pitchfork"],
		"chest": "tunic", "head": "",
		"level": [1, 1],
		"stats": {"max_hp": [30, 38], "melee_skill": [44, 52], "melee_defense": [0, 4], "ranged_defense": [0, 4],
			"initiative": [94, 106], "resolve": [26, 34]},
		"loot": 8,
		"look": {"mask": true},
	},
	"poacher": {
		"title": "Poacher", "plural": "Poachers", "background": "reaver",
		"desc": "Took a lord's deer for years before taking travellers' purses. A sure shot from behind a tree.",
		"right_hand": "bow", "chest": "tunic", "head": "hood",
		"level": [1, 2],
		"stats": {"max_hp": [26, 34], "melee_skill": [32, 40], "ranged_skill": [52, 60], "melee_defense": [0, 6],
			"ranged_defense": [6, 12], "initiative": [100, 112], "resolve": [26, 34]},
		"loot": 12,
		"look": {"mask": true},
	},
	"outlaw_captain": {
		"title": "Outlaw Captain", "plural": "Outlaw Captains", "background": "border_veteran",
		"desc": "Sold a lord's war for a better price, and kept the men who followed. Leads outlaws who were soldiers once.",
		"right_hand": "sword", "weapons": ["sword", "spear", "axe"], "chest": "chainmail", "head": "closed_helmet", "left_hand": "wooden_shield",
		"accessory": "bone_amulet",
		"level": [4, 6],
		"stats": {"max_hp": [42, 52], "melee_skill": [56, 62], "melee_defense": [8, 12], "ranged_defense": [12, 18],
			"resolve": [48, 58]},
		"loot": 100, "leader": true, "skills": ["war_cry"],
		"look": {"plume": true},
	},
	"sworn_blade": {
		"title": "Sworn Blade", "plural": "Sworn Blades", "background": "border_veteran",
		"desc": "A lord's armored soldier, gone over to his robber knight. Steel from head to foot and the drill to use it.",
		"right_hand": "sword", "weapons": ["sword", "axe", "club", "spear", "billhook"], "chest": "coat_of_plates", "head": "helmet",
		"left_hand": "wooden_shield", "shield_chance": 0.7,
		"level": [2, 4],
		"stats": {"max_hp": [42, 50], "melee_skill": [58, 64], "melee_defense": [10, 16], "ranged_defense": [10, 16],
			"initiative": [90, 102], "resolve": [44, 54]},
		"loot": 60,
		"look": {},
	},
	"renegade_captain": {
		"title": "Renegade Captain", "plural": "Renegade Captains", "background": "reaver",
		"desc": "Led a free company that a lord would not pay, and took the pay from the land instead. Whole provinces fear the name.",
		"right_hand": "longsword", "chest": "plate_armor", "head": "closed_helmet", "accessory": "bronze_medallion",
		"level": [8, 9],
		"stats": {"max_hp": [50, 60], "melee_skill": [62, 68], "melee_defense": [12, 16], "ranged_defense": [16, 22],
			"resolve": [60, 70]},
		"loot": 300, "leader": true, "skills": ["war_cry"],
		"look": {"plume": true},
	},

	# ---- Allies: they fight beside the company, driven by the AI, and are never hired (see Allies).
	# Settlements' militia are townsfolk with a spear or a bow; castles send their men-at-arms.
	"militia": {
		"title": "Militiaman", "title_female": "Militiawoman", "plural": "Militia", "background": "watchman",
		"desc": "Stood guard on their town's walls. Holds a line and keeps a cool head.",
		"right_hand": "spear", "weapons": ["spear", "spear", "club"],
		"chest": "gambeson", "head": "hood", "shield_chance": 0.35,
		"level": [1, 2],
		"stats": {"max_hp": [28, 36], "melee_skill": [46, 54], "ranged_skill": [15, 25], "melee_defense": [1, 6],
			"ranged_defense": [2, 8], "initiative": [90, 102], "resolve": [30, 40]},
		"look": {},
	},
	"militia_archer": {
		"title": "Militia Archer", "plural": "Militia Archers", "background": "watchman",
		"desc": "Stood guard on their town's walls. Holds a line and keeps a cool head.",
		"right_hand": "bow", "weapons": ["bow", "bow", "crossbow"], "chest": "gambeson", "head": "hood",
		"level": [1, 2],
		"stats": {"max_hp": [24, 32], "melee_skill": [25, 35], "ranged_skill": [45, 55], "melee_defense": [1, 6],
			"ranged_defense": [7, 13], "initiative": [94, 106], "resolve": [25, 35]},
		"look": {},
	},
	"man_at_arms": {
		"title": "Man-at-arms", "title_female": "Woman-at-arms", "plural": "Men-at-arms",
		"right_hand": "sword", "chest": "chainmail", "head": "helmet", "left_hand": "wooden_shield",
		"level": [1, 2],
		"stats": {"max_hp": [40, 48], "melee_skill": [58, 66], "ranged_skill": [20, 30], "melee_defense": [12, 18],
			"ranged_defense": [7, 13], "initiative": [106, 120], "resolve": [45, 55]},
		"look": {},
	},
	# Escorts (ContractTypes: caravan and escort): the client the company must keep alive and those
	# who guard them. Clients are poor fighters; the AI keeps them out of harm's way.
	"caravan_guard": {
		"title": "Caravan Guard", "plural": "Caravan Guards", "background": "border_veteran",
		"desc": "Fought for coin in a dozen wars, and walks beside wagons now.",
		"right_hand": "sword", "weapons": ["sword", "spear", "axe"],
		"chest": "leather_armor", "head": "helmet", "shield_chance": 0.5,
		"level": [1, 2],
		"stats": {"max_hp": [34, 42], "melee_skill": [54, 62], "melee_defense": [7, 13]},
		"look": {},
	},
	"merchant": {
		"title": "Merchant", "plural": "Merchants",
		"right_hand": "dagger", "chest": "gambeson", "head": "",
		"stats": {"max_hp": [25, 31], "melee_skill": [26, 34], "ranged_skill": [16, 24], "melee_defense": [3, 7],
			"ranged_defense": [3, 7], "initiative": [88, 102], "resolve": [26, 34]},
		"look": {},
	},
	"noble": {
		"title": "Noble", "title_female": "Noblewoman", "plural": "Nobles",
		"right_hand": "sword", "chest": "leather_armor", "head": "",
		"stats": {"max_hp": [30, 38], "melee_skill": [47, 57], "ranged_skill": [20, 30], "melee_defense": [8, 12],
			"ranged_defense": [3, 7], "initiative": [100, 116], "resolve": [45, 55]},
		"look": {},
	},
	"priest": {
		"title": "Priest", "title_female": "Priestess", "plural": "Priests",
		"right_hand": "club", "chest": "gambeson", "head": "hood",
		"stats": {"max_hp": [27, 33], "melee_skill": [30, 40], "ranged_skill": [12, 18], "melee_defense": [3, 7],
			"ranged_defense": [3, 7], "initiative": [88, 102], "resolve": [58, 72]},
		"look": {},
	},
	"reeve": {
		"title": "Reeve", "plural": "Reeves",
		"right_hand": "club", "chest": "gambeson", "head": "",
		"stats": {"max_hp": [29, 35], "melee_skill": [38, 46], "ranged_skill": [16, 24], "melee_defense": [3, 7],
			"ranged_defense": [3, 7], "initiative": [88, 104], "resolve": [40, 50]},
		"look": {},
	},
	# A valuable cargo's wagon: it cannot move or fight and takes no turn ("object"); the enemies try to
	# break into it. Its look is a picture, like the beasts' ("art").
	"cargo_wagon": {
		"title": "Cargo wagon", "plural": "Cargo wagons", "race": "object",
		"right_hand": "no_weapon", "chest": "", "head": "",
		"endurance": [0, 0], "stats": {"max_hp": [72, 88], "melee_skill": [0, 0], "ranged_skill": [0, 0], "melee_defense": [0, 0],
			"ranged_defense": [9, 11], "initiative": [0, 0], "resolve": [100, 100]},
		"natural_armor": 90, "object": true,
		"art": ["cargo_wagon"],
		"look": {},
	},
	# ---- Orcs: tough and hard-hitting, poor defense.
	# "race": the race they are born as. "weapons": one of these, at random (instead of "weapon").
	"orc_warrior": {
		"title": "Orc Tusker", "plural": "Orc Tuskers", "race": "orc",
		"right_hand": "orc_cleaver", "weapons": ["orc_cleaver", "orc_cleaver", "orc_axe", "spiked_club", "orc_stone_hammer"],  # (23h-4: the hammer)
		"chest": "orc_hide_jerkin", "head": "", "shield_chance": 0.25, "own_shield": "orc_hide_shield",
		"left_hand": "orc_throwing_axe", "bag": ["orc_heavy_javelin"],  # step 23h-3
		"level": [1, 2],
		"stats": {"max_hp": [38, 46], "melee_skill": [53, 62], "ranged_skill": [12, 18], "melee_defense": [3, 7],
			"ranged_defense": [3, 7], "initiative": [88, 102], "resolve": [45, 55]},
		"loot": 24,
		"actions": ["tusk_butt"], "skills": ["thick_skull"],  # step 38g
		"look": {},
	},

	"orc_warlord": {
		"title": "Orc Tusk-lord", "plural": "Orc Tusk-lords", "race": "orc",
		"right_hand": "orc_axe", "chest": "orc_scrap_mail", "head": "orc_horned_helm", "left_hand": "orc_iron_bound_shield",
		"level": [4, 6],
		"stats": {"max_hp": [46, 56], "melee_skill": [57, 63], "ranged_skill": [12, 18], "melee_defense": [2, 6],
			"ranged_defense": [8, 12], "initiative": [96, 112], "resolve": [60, 70]},
		"loot": 90, "leader": true,
		"actions": ["bellowed_order", "blood_oath", "make_an_example"], "skills": ["fear_of_the_chief"],  # step 38g
		"look": {"plume": true},
	},
	# ---- Goblins: fast and weak, but many.
	# Step 23a: the orcs of the early and late campaign.
	"orc_whelp": {
		"title": "Orc Whelp", "plural": "Orc Whelps", "race": "orc",
		"desc": "Too young for a tusk-name and eager to earn one. Strong already, but wild and easy to read.",
		"right_hand": "spiked_club", "weapons": ["spiked_club", "spiked_club", "orc_cleaver"],
		"chest": "", "head": "", "left_hand": "orc_heavy_javelin",  # step 23h-3
		"stats": {"max_hp": [32, 40], "melee_skill": [44, 52], "ranged_skill": [10, 20], "melee_defense": [0, 4],
			"ranged_defense": [0, 4], "initiative": [92, 104], "resolve": [30, 40]},
		"loot": 8,
		"actions": ["prove_yourself"], "skills": ["eager"],  # step 38g
		"look": {},
	},
	"orc_bloodrager": {
		"title": "Orc Bloodrager", "plural": "Orc Bloodragers", "race": "orc",
		"desc": "Fights with a two-handed axe and no thought of guarding. Every wound only makes it angrier.",
		"right_hand": "orc_great_cleaver", "weapons": ["orc_great_cleaver", "orc_great_cleaver", "orc_great_axe"],  # (23h-4)
		"chest": "orc_hide_jerkin", "head": "",
		"level": [3, 4],
		"stats": {"max_hp": [52, 62], "melee_skill": [54, 61], "ranged_skill": [10, 20], "melee_defense": [0, 4],
			"ranged_defense": [0, 4], "initiative": [96, 110], "resolve": [60, 70]},
		"loot": 40,
		"actions": ["blood_frenzy"], "skills": ["feeds_on_pain"],  # step 38g
		"look": {},
	},
	"orc_ironback": {
		"title": "Orc Ironback", "plural": "Orc Ironbacks", "race": "orc",
		"desc": "Wears iron plates hammered from a whole village's pots, and a door of a shield. Almost nothing gets through.",
		"right_hand": "orc_cleaver", "weapons": ["orc_cleaver", "spiked_club", "orc_axe", "orc_stone_hammer"],  # (23h-4)
		"chest": "orc_pot_plates", "head": "orc_iron_mask", "left_hand": "orc_door_shield",
		"level": [4, 5],
		"stats": {"max_hp": [48, 57], "melee_skill": [51, 58], "ranged_skill": [10, 20], "melee_defense": [10, 16],
			"ranged_defense": [10, 16], "initiative": [80, 92], "resolve": [60, 70]},
		"loot": 60,
		"actions": ["iron_advance"], "skills": ["ironback"],  # step 38g
		"look": {},
	},
	"orc_warchief": {
		"title": "Orc Warchief", "plural": "Orc Warchiefs", "race": "orc",
		"desc": "Leads many warbands, not one. Its plate was a knight's, and so was the knight's horse, once.",
		"right_hand": "orc_headtaker", "chest": "orc_pot_plates", "head": "orc_iron_mask", "accessory": "bone_amulet",
		"level": [8, 10],
		"stats": {"max_hp": [60, 70], "melee_skill": [56, 62], "ranged_skill": [10, 20], "melee_defense": [8, 12],
			"ranged_defense": [10, 14], "initiative": [94, 106], "resolve": [70, 80]},
		"loot": 240, "leader": true,
		"actions": ["drive_them_forward", "throw_down", "hunt_the_chief"], "skills": ["warchiefs_due", "fear_of_the_chief"],  # step 38g
		"look": {},
	},
	"orc_great_warchief": {
		"title": "Great Warchief", "plural": "Great Warchiefs", "race": "orc",
		"desc": "Has gathered the clans under one banner of bones. The other warchiefs follow it into battle, and fear it more than the enemy.",
		"right_hand": "orc_great_cleaver", "chest": "orc_pot_plates", "head": "orc_iron_mask", "accessory": "bone_amulet",
		"level": [8, 10],
		"stats": {"max_hp": [66, 76], "melee_skill": [57, 63], "ranged_skill": [10, 20], "melee_defense": [10, 14],
			"ranged_defense": [12, 16], "initiative": [94, 106], "resolve": [76, 86]},
		"loot": 320, "leader": true,
		"actions": ["gather_the_clans", "bone_banner", "earth_shaker"], "skills": ["feared_above_all"],  # step 38g
		"look": {},
	},

	# Step 23h-4: orcs of many kinds. A shield line, throwers instead of archers (the orcs almost never shoot bows), and the
	# mauls. Their weapons climb their own lines with the warband (UPGRADES).
	"orc_shield_tusk": {
		"title": "Orc Shield-tusk", "plural": "Orc Shield-tusks", "race": "orc",
		"desc": "Holds the line behind a shield of hide and bones, and hacks at whatever comes close.",
		"right_hand": "orc_axe", "weapons": ["orc_cleaver", "orc_axe", "orc_axe", "spiked_club", "orc_stone_hammer"],
		"chest": "orc_hide_jerkin", "head": "orc_bone_cap", "left_hand": "orc_hide_shield",
		"level": [2, 3],
		"stats": {"max_hp": [39, 48], "melee_skill": [49, 56], "ranged_skill": [10, 18], "melee_defense": [6, 10],
			"ranged_defense": [6, 10], "initiative": [86, 98], "resolve": [50, 60]},
		"loot": 30,
		"actions": ["spiked_ram"], "skills": ["wall_of_tusks"],  # step 38g
		"look": {},
	},
	"orc_spear_hurler": {
		"title": "Orc Spear-hurler", "plural": "Orc Spear-hurlers", "race": "orc",
		"desc": "Hurls heavy javelins as the line closes, then wades in with a cleaver.",
		"right_hand": "orc_cleaver", "weapons": ["orc_cleaver", "orc_axe", "spiked_club"],
		"chest": "orc_hide_jerkin", "head": "", "left_hand": "orc_heavy_javelin", "bag": ["orc_heavy_javelin", "orc_heavy_javelin"],
		"level": [1, 2],
		"stats": {"max_hp": [40, 48], "melee_skill": [48, 56], "ranged_skill": [44, 54], "melee_defense": [3, 7],
			"ranged_defense": [3, 7], "initiative": [90, 104], "resolve": [40, 50]},
		"loot": 24,
		"actions": ["pinning_throw"], "skills": ["strong_arm"],  # step 38g
		"look": {},
	},
	"orc_axe_hurler": {
		"title": "Orc Axe-hurler", "plural": "Orc Axe-hurlers", "race": "orc",
		"desc": "Carries a belt of throwing axes and throws them at the head, end over end.",
		"right_hand": "orc_axe", "weapons": ["orc_axe", "orc_cleaver", "orc_stone_hammer"],
		"chest": "orc_hide_jerkin", "head": "orc_bone_cap", "left_hand": "orc_throwing_axe", "bag": ["orc_throwing_axe", "orc_throwing_axe"],
		"level": [2, 3],
		"stats": {"max_hp": [42, 50], "melee_skill": [50, 58], "ranged_skill": [46, 56], "melee_defense": [3, 7],
			"ranged_defense": [3, 7], "initiative": [92, 106], "resolve": [44, 54]},
		"loot": 28,
		"actions": ["two_at_once"], "skills": ["close_throw"],  # step 38g
		"look": {},
	},
	"orc_skullbreaker": {
		"title": "Orc Skullbreaker", "plural": "Orc Skullbreakers", "race": "orc",
		"desc": "Swings a two-handed maul that goes through helmets as if they were bread crust.",
		"right_hand": "orc_maul", "weapons": ["orc_maul", "orc_maul", "orc_great_axe"],
		"chest": "orc_scrap_mail", "head": "orc_horned_helm",
		"level": [3, 5],
		"stats": {"max_hp": [50, 60], "melee_skill": [51, 58], "ranged_skill": [10, 18], "melee_defense": [2, 6],
			"ranged_defense": [2, 6], "initiative": [84, 96], "resolve": [58, 68]},
		"loot": 45,
		"actions": ["skull_splitter"], "skills": ["trophy_taker"],  # step 38g
		"look": {},
	},
	"goblin_skirmisher": {
		"title": "Goblin Sneak", "plural": "Goblin Sneaks", "race": "goblin",
		"right_hand": "goblin_shiv", "weapons": ["goblin_shiv", "goblin_shiv", "goblin_spear", "goblin_sickle", "goblin_scrap_sword"],  # (23h-5: the sword)
		"chest": "", "head": "goblin_red_cap", "shield_chance": 0.3, "own_shield": "goblin_pot_lid",
		"left_hand": "goblin_darts", "bag": ["goblin_throwing_knives"],  # step 23h-3
		"level": [1, 2],
		"stats": {"max_hp": [21, 27], "melee_skill": [45, 55], "ranged_skill": [26, 34], "melee_defense": [13, 17],
			"ranged_defense": [13, 17], "initiative": [110, 126], "resolve": [22, 28]},
		"loot": 9,
		"actions": ["stab_and_scurry"], "skills": ["greased"],  # step 38h
		"look": {},
	},
	"goblin_archer": {
		"title": "Goblin Archer", "plural": "Goblin Archers", "race": "goblin",
		"right_hand": "goblin_bow", "chest": "", "head": "goblin_red_cap",
		"level": [1, 2],
		"stats": {"max_hp": [18, 22], "melee_skill": [26, 34], "ranged_skill": [50, 60], "melee_defense": [8, 12],
			"ranged_defense": [13, 17], "initiative": [112, 128], "resolve": [18, 22]},
		"loot": 9,
		"actions": ["shoot_from_behind"], "skills": ["small_target"],  # step 38h
		"look": {},
	},
	"goblin_boss": {
		"title": "Goblin Boss", "plural": "Goblin Bosses", "race": "goblin",
		"right_hand": "goblin_hook_spear", "chest": "goblin_scrap_shirt", "head": "goblin_pot_helm", "left_hand": "goblin_board_shield",
		"level": [4, 6],
		"stats": {"max_hp": [24, 32], "melee_skill": [50, 56], "ranged_skill": [26, 34], "melee_defense": [6, 10],
			"ranged_defense": [13, 17], "initiative": [108, 122], "resolve": [40, 50]},
		"loot": 50, "leader": true,
		"actions": ["whip_them_on", "behind_you_lads", "shiny_ones_first"], "skills": ["cowards_master"],  # step 38h
		"look": {},
	},
	# Step 23a: the goblins of the middle and late campaign.
	"goblin_cutthroat": {
		"title": "Goblin Cutthroat", "plural": "Goblin Cutthroats", "race": "goblin",
		"desc": "Quick even for a goblin, and always behind someone. Goes for the back and the throat.",
		"right_hand": "goblin_notched_knife", "weapons": ["goblin_notched_knife", "goblin_hookblade", "goblin_shiv", "goblin_sawback"],
		"chest": "goblin_scrap_shirt", "head": "goblin_red_cap",  # (23h-5: their wits)
		"level": [2, 4],
		"stats": {"max_hp": [22, 28], "melee_skill": [52, 60], "ranged_skill": [26, 34], "melee_defense": [16, 22],
			"ranged_defense": [14, 20], "initiative": [124, 140], "resolve": [28, 36]},
		"loot": 20,
		"skills": ["dirt_in_the_eyes", "knife_in_the_back"],  # step 38h
		"look": {},
	},
	"goblin_sharpshooter": {
		"title": "Goblin Sharpshooter", "plural": "Goblin Sharpshooters", "race": "goblin",
		"desc": "A crossbow nearly as big as itself, braced on a rock. Rarely misses, and laughs when it hits.",
		"right_hand": "goblin_crank_bow", "chest": "goblin_scrap_shirt", "head": "goblin_pot_helm",
		"level": [3, 4],
		"stats": {"max_hp": [20, 26], "melee_skill": [26, 34], "ranged_skill": [60, 68], "melee_defense": [8, 12],
			"ranged_defense": [16, 22], "initiative": [110, 124], "resolve": [26, 34]},
		"loot": 30,
		"actions": ["eye_shot"], "skills": ["patient_aim"],  # step 38h
		"look": {},
	},
	"goblin_overseer": {
		"title": "Goblin Overseer", "plural": "Goblin Overseers", "race": "goblin",
		"desc": "Rules a warren of hundreds from a heap of stolen gear. Cunning, cruel and well armored.",
		"right_hand": "goblin_barbed_pike", "chest": "goblin_lizard_scale", "head": "goblin_spiked_helm", "accessory": "silver_ring",
		"level": [7, 9],
		"stats": {"max_hp": [30, 38], "melee_skill": [54, 60], "ranged_skill": [30, 40], "melee_defense": [12, 16],
			"ranged_defense": [16, 22], "initiative": [114, 128], "resolve": [50, 60]},
		"loot": 160, "leader": true,
		"actions": ["crack_the_whip", "loose", "net_them"], "skills": ["counts_the_dead"],  # step 38h
		"look": {},
	},
	"goblin_king": {
		"title": "Goblin King", "title_female": "Goblin Queen", "plural": "Goblin Kings", "race": "goblin",
		"desc": "Sits on a throne of stolen shields under the mountain and sends overseers where it will not go itself. When it comes out, it comes with its teeth.",
		"right_hand": "goblin_barbed_pike", "chest": "goblin_lizard_scale", "head": "goblin_spiked_helm", "accessory": "silver_ring",
		"level": [8, 9],
		"stats": {"max_hp": [34, 42], "melee_skill": [56, 62], "ranged_skill": [34, 44], "melee_defense": [14, 18],
			"ranged_defense": [18, 24], "initiative": [118, 132], "resolve": [56, 66]},
		"loot": 280, "leader": true,
		"actions": ["throne_of_shields", "bring_me_its_head", "the_kings_teeth"], "skills": ["royal_coward"],  # step 38h
		"look": {},
	},

	# Step 23h-5: goblins of many kinds, and their wits (the owner: "known to fight with wits, so using poison, nets, etc."):
	# the backgrounds' net, snare, poison and dirt, given by the kits ("skills"; the AI already uses them).
	"goblin_netter": {
		"title": "Goblin Netter", "plural": "Goblin Netters", "race": "goblin",
		"desc": "Throws a weighted net over the biggest enemy it can find, then pokes at it with a spear while the others swarm in.",
		"right_hand": "goblin_spear", "weapons": ["goblin_spear", "goblin_spear", "goblin_shiv"],
		"chest": "goblin_patched_jerkin", "head": "goblin_red_cap",
		"level": [2, 3],
		"stats": {"max_hp": [22, 28], "melee_skill": [46, 54], "ranged_skill": [40, 50], "melee_defense": [12, 16],
			"ranged_defense": [12, 16], "initiative": [108, 122], "resolve": [24, 30]},
		"loot": 14,
		"skills": ["cast_the_net", "biggest_first"],  # step 38h
		"look": {},
	},
	"goblin_snarer": {
		"title": "Goblin Snarer", "plural": "Goblin Snarers", "race": "goblin",
		"desc": "Lays snares of wire and bent sticks in the enemy's path, and throws darts at whoever gets caught.",
		"right_hand": "goblin_sickle", "weapons": ["goblin_sickle", "goblin_shiv"],
		"chest": "", "head": "goblin_red_cap", "left_hand": "goblin_darts", "bag": ["goblin_darts"],
		"level": [1, 2],
		"stats": {"max_hp": [20, 26], "melee_skill": [42, 50], "ranged_skill": [38, 46], "melee_defense": [12, 16],
			"ranged_defense": [13, 17], "initiative": [110, 126], "resolve": [20, 26]},
		"loot": 10,
		"skills": ["set_a_snare", "knows_the_ground"],  # step 38h
		"look": {},
	},
	"goblin_poisoner": {
		"title": "Goblin Poisoner", "plural": "Goblin Poisoners", "race": "goblin",
		"desc": "Dips every blade and dart in a pot of something green. Its cuts are small, and they do not stop hurting.",
		"right_hand": "goblin_shiv", "weapons": ["goblin_shiv", "goblin_scrap_sword"],
		"chest": "goblin_patched_jerkin", "head": "goblin_red_cap", "left_hand": "goblin_throwing_knives", "bag": ["goblin_throwing_knives"],
		"level": [2, 4],
		"stats": {"max_hp": [20, 26], "melee_skill": [46, 54], "ranged_skill": [40, 50], "melee_defense": [13, 17],
			"ranged_defense": [13, 17], "initiative": [112, 126], "resolve": [24, 30]},
		"loot": 18,
		"skills": ["nightshade", "lingering"],  # step 38h
		"look": {},
	},
	"goblin_pole_hand": {
		"title": "Goblin Pole-hand", "plural": "Goblin Pole-hands", "race": "goblin",
		"desc": "Stands behind the others with a blade on a long pole, and cuts at legs from two tiles away.",
		"right_hand": "goblin_pole_cleaver", "chest": "goblin_scrap_shirt", "head": "goblin_pot_helm",
		"level": [2, 4],
		"stats": {"max_hp": [24, 30], "melee_skill": [50, 58], "ranged_skill": [20, 30], "melee_defense": [10, 14],
			"ranged_defense": [12, 16], "initiative": [106, 120], "resolve": [26, 34]},
		"loot": 20,
		"actions": ["leg_cut"], "skills": ["behind_the_others"],  # step 38h
		"look": {},
	},
	# ---- Undead: fearless (they never waver or flee). Arrows pass through bones.
	"skeleton": {
		"title": "Skeleton", "plural": "Skeletons", "race": "skeleton",
		"right_hand": "rusted_sword", "weapons": ["rusted_sword", "rusted_sword", "old_spear"],
		"chest": "", "head": "", "shield_chance": 0.4, "own_shield": "rotted_shield",
		"level": [1, 2],
		"endurance": [100, 100], "stats": {"max_hp": [20, 25], "melee_skill": [45, 55], "ranged_skill": [8, 12], "melee_defense": [8, 12],
			"ranged_defense": [22, 28], "initiative": [80, 96], "resolve": [100, 100]},
		"loot": 7,
		"actions": ["heap_of_bones"], "skills": ["reassemble", "dogged"],  # step 38f
		"look": {},
	},
	"draugr": {
		"title": "Draugr", "plural": "Draugar", "race": "draugr",
		"right_hand": "bearded_axe", "chest": "barrow_mail", "head": "legion_helm",
		"level": [1, 2],
		"endurance": [100, 100], "stats": {"max_hp": [36, 44], "melee_skill": [48, 58], "ranged_skill": [12, 18], "melee_defense": [8, 12],
			"ranged_defense": [8, 12], "initiative": [84, 100], "resolve": [100, 100]},
		"loot": 30,
		"actions": ["grave_grip"], "skills": ["unfeeling"],  # step 38f
		"look": {},
	},
	"draugr_lord": {
		"title": "Draugr Lord", "plural": "Draugr Lords", "race": "draugr",
		"right_hand": "flanged_mace", "weapons": ["flanged_mace", "bearded_axe"],
		"chest": "barrow_mail", "head": "barrow_visor", "left_hand": "legion_shield",
		"level": [4, 6],
		"endurance": [100, 100], "stats": {"max_hp": [44, 52], "melee_skill": [50, 56], "ranged_skill": [12, 18], "melee_defense": [2, 6],
			"ranged_defense": [13, 17], "initiative": [90, 106], "resolve": [100, 100]},
		"loot": 120, "leader": true,
		"actions": ["raise_the_fallen", "command_of_the_dead", "grave_chill"], "skills": ["lord_of_the_barrow", "bound_to_him"],  # step 38f
		"look": {},
	},
	# Step 23a: the undead of the middle and late campaign.
	"skeleton_archer": {
		"title": "Skeleton Archer", "plural": "Skeleton Archers", "race": "skeleton",
		"desc": "Still draws the bow it was buried with. Its arrows fly true; its own ribs let arrows through.",
		"right_hand": "bone_bow", "chest": "", "head": "",
		"level": [1, 2],
		"endurance": [100, 100], "stats": {"max_hp": [18, 23], "melee_skill": [30, 38], "ranged_skill": [48, 56], "melee_defense": [4, 8],
			"ranged_defense": [22, 28], "initiative": [84, 98], "resolve": [100, 100]},
		"loot": 8,
		"actions": ["grave_cold_arrow"], "skills": ["reassemble", "ranked_volley"],  # step 38f
		"look": {},
	},
	"grave_legionary": {
		"title": "Grave Legionary", "plural": "Grave Legionaries", "race": "skeleton",
		"desc": "A soldier of an empire nobody remembers, still in rank, still with its scale and its shield.",
		"right_hand": "old_spear", "weapons": ["old_spear", "old_spear", "rusted_sword"],
		"chest": "barrow_mail", "head": "legion_helm", "left_hand": "legion_shield",
		"level": [2, 3],
		"endurance": [100, 100], "stats": {"max_hp": [20, 25], "melee_skill": [45, 52], "ranged_skill": [8, 12], "melee_defense": [8, 12],
			"ranged_defense": [24, 30], "initiative": [82, 96], "resolve": [100, 100]},
		"loot": 20,
		"actions": ["lock_shields"], "skills": ["reassemble", "legion_drill"],  # step 38f
		"look": {},
	},
	"draugr_champion": {
		"title": "Draugr Champion", "plural": "Draugr Champions", "race": "draugr",
		"desc": "Was a king's champion in life, and was buried with the sword. Huge, cold and tireless.",
		"right_hand": "barrow_greatsword", "chest": "barrow_plate", "head": "barrow_visor",
		"level": [4, 6],
		"endurance": [100, 100], "stats": {"max_hp": [44, 52], "melee_skill": [54, 62], "ranged_skill": [12, 18], "melee_defense": [8, 12],
			"ranged_defense": [10, 14], "initiative": [86, 100], "resolve": [100, 100]},
		"loot": 90,
		"actions": ["champions_challenge"], "skills": ["deathless"],  # step 38f
		"look": {},
	},
	"barrow_king": {
		"title": "Barrow King", "title_female": "Barrow Queen", "plural": "Barrow Kings", "race": "draugr",
		"desc": "Sat a throne under the hill for a thousand years, and has woken. The dead march at its word.",
		"right_hand": "flanged_mace", "weapons": ["flanged_mace", "barrow_greatsword"],
		"chest": "barrow_plate", "head": "barrow_visor", "left_hand": "barrow_tower", "accessory": "bronze_medallion",
		"level": [8, 10],
		"endurance": [100, 100], "stats": {"max_hp": [56, 66], "melee_skill": [50, 56], "ranged_skill": [12, 18], "melee_defense": [4, 8],
			"ranged_defense": [16, 20], "initiative": [92, 108], "resolve": [100, 100]},
		"loot": 260, "leader": true,
		"actions": ["wake_the_host", "word_of_the_king", "crowns_due"], "skills": ["dead_march", "throne_sitter"],  # step 38f
		"look": {},
	},
	# Step 23h-6: the undead of many kinds (the owner: "many kinds of units as well, that use different kinds of armor and
	# weapons"): the legion's javelin-men, the barrow's wardens with long swords, the draugr's shield-men and axe-reavers.
	"grave_javelineer": {
		"title": "Grave Javelineer", "plural": "Grave Javelineers", "race": "skeleton",
		"desc": "A legion's skirmisher, still carrying the pila it died with. Throws them first, then draws its sword.",
		"right_hand": "rusted_sword", "chest": "grave_wrappings", "head": "grave_cap",
		"left_hand": "grave_pilum", "bag": ["grave_pilum"],
		"level": [1, 2],
		"endurance": [100, 100], "stats": {"max_hp": [20, 25], "melee_skill": [40, 48], "ranged_skill": [40, 48], "melee_defense": [6, 10],
			"ranged_defense": [22, 28], "initiative": [82, 96], "resolve": [100, 100]},
		"loot": 9,
		"actions": ["pilum_in_the_shield"], "skills": ["reassemble", "over_the_ranks"],  # step 38f
		"look": {},
	},
	"barrow_warden": {
		"title": "Barrow Warden", "plural": "Barrow Wardens", "race": "skeleton",
		"desc": "Stood guard at a barrow's door for centuries with a sword as long as itself. It still does.",
		"right_hand": "rusted_greatsword", "chest": "grave_wrappings", "head": "legion_helm",
		"level": [2, 3],
		"endurance": [100, 100], "stats": {"max_hp": [22, 27], "melee_skill": [45, 52], "ranged_skill": [8, 12], "melee_defense": [6, 10],
			"ranged_defense": [22, 28], "initiative": [80, 94], "resolve": [100, 100]},
		"loot": 16,
		"actions": ["none_shall_pass"], "skills": ["reassemble", "grave_oath"],  # step 38f
		"look": {},
	},
	"draugr_huscarl": {
		"title": "Draugr Huscarl", "plural": "Draugr Huscarls", "race": "draugr",
		"desc": "A dead lord's sworn shield-man, still standing between its master and the living.",
		"right_hand": "flanged_mace", "weapons": ["flanged_mace", "bearded_axe", "rusted_sword"],
		"chest": "barrow_mail", "head": "legion_helm", "left_hand": "legion_shield",
		"level": [2, 3],
		"endurance": [100, 100], "stats": {"max_hp": [34, 42], "melee_skill": [45, 52], "ranged_skill": [12, 18], "melee_defense": [4, 8],
			"ranged_defense": [12, 16], "initiative": [82, 96], "resolve": [100, 100]},
		"loot": 36,
		"actions": ["sworn_swap"], "skills": ["lords_shield"],  # step 38f
		"look": {},
	},
	"draugr_reaver": {
		"title": "Draugr Reaver", "plural": "Draugr Reavers", "race": "draugr",
		"desc": "Went raiding in life with a long axe, and was buried with it. Splits shields and the men behind them.",
		"right_hand": "barrow_long_axe", "chest": "barrow_mail", "head": "grave_cap",
		"level": [3, 4],
		"endurance": [100, 100], "stats": {"max_hp": [38, 46], "melee_skill": [48, 56], "ranged_skill": [12, 18], "melee_defense": [4, 8],
			"ranged_defense": [8, 12], "initiative": [84, 98], "resolve": [100, 100]},
		"loot": 45,
		"actions": ["raiders_rush"], "skills": ["long_reach"],  # step 38f
		"look": {},
	},
	# ---- Beasts: natural weapons, no gear and no items to loot (only pelts and trophies: "loot").
	# "natural_armor": added to the armor. "art": the looks they come in (see PixelArt.BEAST_ART).
	# Step 43a (Pets): the animals the company leads. Their looks are wolves' until their own are painted (art_source/gemini/pets_prompts.md).
	"war_dog": {
		"title": "War dog", "plural": "War dogs", "race": "beast",
		"right_hand": "dog_bite", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [105, 120], "stats": {"max_hp": [28, 34], "melee_skill": [50, 58], "ranged_skill": [0, 0], "melee_defense": [12, 16],
			"ranged_defense": [12, 16], "initiative": [112, 130], "resolve": [48, 56]},
		"natural_armor": 15, "loot": 0, "skills": ["underfoot", "faithful"],
		"art": ["war_dog"],
		"look": {},
	},
	"bull_mastiff": {
		"title": "Bull mastiff", "plural": "Bull mastiffs", "race": "beast",
		"right_hand": "mastiff_bite", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [115, 130], "stats": {"max_hp": [44, 52], "melee_skill": [56, 64], "ranged_skill": [0, 0], "melee_defense": [6, 10],
			"ranged_defense": [8, 12], "initiative": [90, 104], "resolve": [62, 70]},
		"natural_armor": 30, "loot": 0, "skills": ["dead_weight", "faithful"],
		"art": ["bull_mastiff"],
		"look": {},
	},
	# Step 43b: one breed a region. Their looks are the first two dogs' recoloured until their own are painted (art_source/gemini/pets_prompts.md).
	"elkhound": {
		"title": "Elkhound", "plural": "Elkhounds", "race": "beast",
		"right_hand": "hound_bite", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [115, 130], "stats": {"max_hp": [32, 38], "melee_skill": [54, 60], "ranged_skill": [0, 0], "melee_defense": [12, 16],
			"ranged_defense": [12, 16], "initiative": [108, 122], "resolve": [60, 68]},
		"natural_armor": 20, "loot": 0, "skills": ["smells_the_grave", "faithful"],
		"art": ["elkhound"],
		"look": {},
	},
	"wolfhound": {
		"title": "Wolfhound", "plural": "Wolfhounds", "race": "beast",
		"right_hand": "long_bite", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [115, 130], "stats": {"max_hp": [34, 40], "melee_skill": [56, 62], "ranged_skill": [0, 0], "melee_defense": [14, 18],
			"ranged_defense": [14, 18], "initiative": [124, 140], "resolve": [52, 60]},
		"natural_armor": 12, "loot": 0, "skills": ["long_legs", "faithful"],
		"art": ["wolfhound"],
		"look": {},
	},
	"steppe_sheepdog": {
		"title": "Steppe sheepdog", "plural": "Steppe sheepdogs", "race": "beast",
		"right_hand": "fold_bite", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [115, 130], "stats": {"max_hp": [42, 50], "melee_skill": [52, 58], "ranged_skill": [0, 0], "melee_defense": [8, 12],
			"ranged_defense": [10, 14], "initiative": [88, 100], "resolve": [66, 74]},
		"natural_armor": 30, "loot": 0, "skills": ["thick_ruff", "faithful"],
		"art": ["steppe_sheepdog"],
		"look": {},
	},
	"war_hog": {
		"title": "War hog", "plural": "War hogs", "race": "beast",
		"right_hand": "hog_tusks", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [105, 120], "stats": {"max_hp": [52, 60], "melee_skill": [52, 58], "ranged_skill": [0, 0], "melee_defense": [2, 6],
			"ranged_defense": [4, 8], "initiative": [76, 90], "resolve": [58, 66]},
		"natural_armor": 35, "loot": 0, "skills": ["lard", "faithful"],
		"art": ["war_hog"],
		"look": {},
	},
	"caracal": {
		"title": "Caracal", "plural": "Caracals", "race": "beast",
		"right_hand": "cat_claws", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [100, 115], "stats": {"max_hp": [24, 30], "melee_skill": [58, 64], "ranged_skill": [0, 0], "melee_defense": [20, 24],
			"ranged_defense": [18, 22], "initiative": [126, 144], "resolve": [50, 58]},
		"natural_armor": 5, "loot": 0, "skills": ["lies_flat", "faithful"],
		"art": ["caracal"],
		"look": {},
	},
	# Step 43f, the peoples' own (Pets.KINDS "people"): sold where that people lives.
	"mine_badger": {
		"title": "Mine badger", "plural": "Mine badgers", "race": "beast",
		"right_hand": "badger_claws", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [125, 140], "stats": {"max_hp": [34, 40], "melee_skill": [54, 60], "ranged_skill": [0, 0], "melee_defense": [10, 14],
			"ranged_defense": [14, 18], "initiative": [78, 92], "resolve": [68, 76]},
		"natural_armor": 34, "loot": 0, "skills": ["loose_skin", "faithful"],
		"art": ["mine_badger"],
		"look": {},
	},
	"white_hound": {
		"title": "White hound", "plural": "White hounds", "race": "beast",
		"right_hand": "pale_bite", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [110, 125], "stats": {"max_hp": [32, 38], "melee_skill": [56, 62], "ranged_skill": [0, 0], "melee_defense": [16, 20],
			"ranged_defense": [18, 22], "initiative": [116, 132], "resolve": [60, 68]},
		"natural_armor": 10, "loot": 0, "skills": ["treads_on_nothing", "faithful"],
		"art": ["white_hound"],
		"look": {},
	},
	"hunting_eagle": {
		"title": "Hunting eagle", "plural": "Hunting eagles", "race": "beast",
		"right_hand": "talons", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [100, 115], "stats": {"max_hp": [28, 34], "melee_skill": [60, 66], "ranged_skill": [0, 0], "melee_defense": [20, 24],
			"ranged_defense": [14, 18], "initiative": [128, 146], "resolve": [52, 60]},
		"natural_armor": 8, "loot": 0, "skills": ["on_the_wing", "faithful"],
		"art": ["hunting_eagle"],
		"look": {},
	},
	"coursers": {
		"title": "Brace of coursers", "plural": "Braces of coursers", "race": "beast",
		"right_hand": "brace_bite", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [120, 135], "stats": {"max_hp": [38, 44], "melee_skill": [56, 62], "ranged_skill": [0, 0], "melee_defense": [12, 16],
			"ranged_defense": [12, 16], "initiative": [122, 138], "resolve": [50, 58]},
		"natural_armor": 10, "loot": 0, "skills": ["two_of_them", "faithful"],
		"art": ["coursers"],
		"look": {},
	},
	# Step 43d: the wild ones once broken in (Taming): their wild kind's kit, looks and numbers, at level 1.
	"tame_wolf": {
		"title": "Tamed wolf", "plural": "Tamed wolves", "race": "beast", "kin": "wolves",
		"right_hand": "bite", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [105, 120], "stats": {"max_hp": [27, 33], "melee_skill": [50, 60], "ranged_skill": [0, 0], "melee_defense": [13, 17],
			"ranged_defense": [13, 17], "initiative": [114, 136], "resolve": [36, 44]},
		"natural_armor": 24, "loot": 0, "skills": ["pack_hunter", "scent_of_blood"],
		"art": ["wolf_grey", "wolf_black", "wolf_red", "wolf_scarred", "wolf_mangy", "wolf_brindled"],
		"look": {},
	},
	"tame_boar": {
		"title": "Tamed boar", "plural": "Tamed boars", "race": "beast", "kin": "boars",
		"right_hand": "tusks", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [110, 125], "stats": {"max_hp": [30, 36], "melee_skill": [52, 60], "ranged_skill": [0, 0], "melee_defense": [8, 12],
			"ranged_defense": [10, 14], "initiative": [96, 112], "resolve": [50, 60]},
		"natural_armor": 30, "loot": 0, "skills": ["headlong_charge", "bristling"],
		"art": ["boar_brown", "boar_black", "boar_grizzled", "boar_red"],
		"look": {},
	},
	# Step 43e: the monsters a bear-leader tames: a spider and a gold ant caught or raised, the other four only raised from a den's young. A little less armor
	# than the wild ones (it grows with each level).
	"tame_spider": {
		"title": "Tamed spider", "plural": "Tamed spiders", "race": "beast", "kin": "spiders",
		"right_hand": "fangs", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [110, 125], "stats": {"max_hp": [36, 44], "melee_skill": [52, 64], "ranged_skill": [0, 0], "melee_defense": [8, 12],
			"ranged_defense": [8, 12], "initiative": [98, 118], "resolve": [45, 55]},
		"natural_armor": 30, "loot": 0, "skills": ["venom", "eight_eyes"],
		"art": ["spider_black", "spider_cave", "spider_venom"],
		"look": {},
	},
	"tame_ant": {
		"title": "Tamed gold ant", "plural": "Tamed gold ants", "race": "beast", "kin": "ants",
		"right_hand": "ant_mandibles", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [110, 125], "stats": {"max_hp": [24, 30], "melee_skill": [48, 56], "ranged_skill": [0, 0], "melee_defense": [10, 14],
			"ranged_defense": [12, 16], "initiative": [110, 124], "resolve": [55, 65]},
		"natural_armor": 32, "loot": 0, "skills": ["swarm", "alarm_scent"],
		"art": ["ant_gold", "ant_red"],
		"look": {},
	},
	"tame_warg": {
		"title": "Tamed warg", "plural": "Tamed wargs", "race": "beast", "kin": "wolves",
		"right_hand": "warg_bite", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [115, 130], "stats": {"max_hp": [44, 54], "melee_skill": [60, 66], "ranged_skill": [0, 0], "melee_defense": [6, 10],
			"ranged_defense": [8, 12], "initiative": [108, 124], "resolve": [55, 65]},
		"natural_armor": 42, "loot": 0, "skills": ["tearing_jaws", "pack_leader"],
		"art": ["warg"],
		"look": {},
	},
	"tame_great_boar": {
		"title": "Tamed great boar", "plural": "Tamed great boars", "race": "beast", "kin": "boars",
		"right_hand": "great_tusks", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [125, 140], "stats": {"max_hp": [54, 64], "melee_skill": [60, 66], "ranged_skill": [0, 0], "melee_defense": [4, 8],
			"ranged_defense": [8, 12], "initiative": [92, 106], "resolve": [68, 78]},
		"natural_armor": 42, "loot": 0, "skills": ["dies_hard", "sire_of_the_sounder"],
		"art": ["boar_great", "boar_great_black"],
		"look": {},
	},
	"tame_spitter": {
		"title": "Tamed spitting spider", "plural": "Tamed spitting spiders", "race": "beast", "kin": "spiders",
		"right_hand": "acid_spit", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [115, 130], "stats": {"max_hp": [42, 52], "melee_skill": [30, 40], "ranged_skill": [60, 66], "melee_defense": [8, 12],
			"ranged_defense": [14, 18], "initiative": [100, 116], "resolve": [55, 65]},
		"natural_armor": 34, "loot": 0, "skills": ["venom", "corrosive"],
		"art": ["spider_spitting"],
		"look": {},
	},
	"tame_ant_soldier": {
		"title": "Tamed ant soldier", "plural": "Tamed ant soldiers", "race": "beast", "kin": "ants",
		"right_hand": "soldier_mandibles", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [115, 130], "stats": {"max_hp": [34, 42], "melee_skill": [54, 60], "ranged_skill": [0, 0], "melee_defense": [8, 12],
			"ranged_defense": [12, 16], "initiative": [100, 114], "resolve": [65, 75]},
		"natural_armor": 52, "loot": 0, "skills": ["helmet_head", "soldier_caste"],
		"art": ["ant_soldier"],
		"look": {},
	},
	"wolf": {
		"title": "Wolf", "plural": "Wolves", "race": "beast",
		"right_hand": "bite", "chest": "", "head": "",
		"level": [1, 2],
		"endurance": [105, 120], "stats": {"max_hp": [27, 33], "melee_skill": [50, 60], "ranged_skill": [0, 0], "melee_defense": [13, 17],
			"ranged_defense": [13, 17], "initiative": [114, 136], "resolve": [36, 44]},
		"natural_armor": 24, "loot": 6, "skills": ["pack_hunter", "scent_of_blood"],  # step 38c
		"art": ["wolf_grey", "wolf_black", "wolf_red", "wolf_scarred", "wolf_mangy", "wolf_brindled"],
		"look": {},
	},
	"warg": {
		"title": "Warg", "plural": "Wargs", "race": "beast",
		"right_hand": "warg_bite", "chest": "", "head": "",
		"level": [4, 6],
		"endurance": [115, 130], "stats": {"max_hp": [44, 56], "melee_skill": [62, 68], "ranged_skill": [0, 0], "melee_defense": [6, 10],
			"ranged_defense": [8, 12], "initiative": [108, 124], "resolve": [55, 65]},
		"natural_armor": 66, "loot": 24, "leader": true, "skills": ["tearing_jaws", "pack_leader"],  # step 38c (Thick hide's 18 armor in the hide)
		"art": ["warg"],
		"look": {},
	},
	"giant_spider": {
		"title": "Giant Spider", "plural": "Giant Spiders", "race": "beast",
		"right_hand": "fangs", "chest": "", "head": "",
		"level": [1, 2],
		"endurance": [110, 125], "stats": {"max_hp": [36, 44], "melee_skill": [52, 64], "ranged_skill": [0, 0], "melee_defense": [8, 12],
			"ranged_defense": [8, 12], "initiative": [98, 118], "resolve": [45, 55]},
		"natural_armor": 48, "loot": 10, "skills": ["venom", "eight_eyes"],  # step 38d
		"art": ["spider_black", "spider_cave", "spider_venom"],
		"look": {},
	},
	"spider_broodmother": {
		"title": "Spider Broodmother", "plural": "Spider Broodmothers", "race": "beast",
		"right_hand": "brood_fangs", "chest": "", "head": "",
		"level": [4, 6],
		"endurance": [125, 140], "stats": {"max_hp": [64, 76], "melee_skill": [62, 68], "ranged_skill": [0, 0], "melee_defense": [2, 6],
			"ranged_defense": [4, 6], "initiative": [90, 110], "resolve": [75, 85]},
		"natural_armor": 93, "loot": 40, "leader": true, "skills": ["venom", "mother_of_the_brood"],  # step 38d (Thick hide's 18 armor in the hide)
		"art": ["spider_skullback"],
		"look": {},
	},
	# Step 38d: what a broodmother spawns in the fight (never in a brood that comes): "flees_without": runs once no one with this
	# passive is left on its side.
	"spiderling": {
		"title": "Spiderling", "plural": "Spiderlings", "race": "beast", "kin": "spiders", "flees_without": "mother_of_the_brood",
		"desc": "A giant spider's young, the size of a cat and all legs. One is nothing; they come two at a time.",
		"right_hand": "spiderling_fangs", "chest": "", "head": "",
		"level": [1, 1],
		"endurance": [80, 90], "stats": {"max_hp": [10, 10], "melee_skill": [48, 56], "ranged_skill": [0, 0], "melee_defense": [16, 20],
			"ranged_defense": [18, 22], "initiative": [130, 145], "resolve": [30, 40]},
		"natural_armor": 0, "loot": 0,
		"art": ["spiderling"],
		"look": {},
	},
	# Step 23d: the late packs' beasts, with looks of their own.
	"dire_wolf": {
		"title": "Dire wolf", "plural": "Dire wolves", "race": "beast",
		"right_hand": "dire_bite", "chest": "", "head": "",
		"level": [7, 9],
		"endurance": [125, 140], "stats": {"max_hp": [80, 94], "melee_skill": [70, 76], "ranged_skill": [0, 0], "melee_defense": [10, 14],
			"ranged_defense": [10, 14], "initiative": [104, 118], "resolve": [80, 90]},
		"natural_armor": 90, "loot": 60, "leader": true, "skills": ["bloodlust", "hide_like_iron"],  # step 38c
		"art": ["wolf_dire", "wolf_dire_tawny", "wolf_dire_pale"],
		"look": {},
	},
	"spitting_spider": {
		"title": "Spitting spider", "plural": "Spitting spiders", "race": "beast",
		"right_hand": "acid_spit", "chest": "", "head": "",
		"level": [5, 7],
		"endurance": [115, 130], "stats": {"max_hp": [50, 60], "melee_skill": [30, 40], "ranged_skill": [64, 72], "melee_defense": [8, 12],
			"ranged_defense": [14, 18], "initiative": [100, 116], "resolve": [55, 65]},
		"natural_armor": 60, "loot": 30, "skills": ["venom", "corrosive"],  # step 38d
		"art": ["spider_spitting"],
		"look": {},
	},
	# Step 26: the boars (a sounder): slower than wolves, harder to kill, and they charge.
	"boar": {
		"title": "Wild boar", "plural": "Wild boars", "race": "beast",
		"right_hand": "tusks", "chest": "", "head": "",
		"level": [1, 2],
		"endurance": [110, 125], "stats": {"max_hp": [30, 36], "melee_skill": [52, 60], "ranged_skill": [0, 0], "melee_defense": [8, 12],
			"ranged_defense": [10, 14], "initiative": [96, 112], "resolve": [50, 60]},
		"natural_armor": 30, "loot": 8, "skills": ["headlong_charge", "bristling"],  # step 38e
		"art": ["boar_brown", "boar_black", "boar_grizzled", "boar_red"],
		"look": {},
	},
	"great_boar": {
		"title": "Great boar", "plural": "Great boars", "race": "beast",
		"right_hand": "great_tusks", "chest": "", "head": "",
		"level": [4, 6],
		"endurance": [125, 140], "stats": {"max_hp": [56, 66], "melee_skill": [64, 70], "ranged_skill": [0, 0], "melee_defense": [4, 8],
			"ranged_defense": [8, 12], "initiative": [92, 106], "resolve": [70, 80]},
		"natural_armor": 60, "loot": 30, "leader": true, "skills": ["dies_hard", "sire_of_the_sounder"],  # step 38e (Thick hide's 18 armor in the hide)
		"art": ["boar_great", "boar_great_black"],
		"look": {},
	},
	"razorback": {
		"title": "Razorback", "plural": "Razorbacks", "race": "beast",
		"right_hand": "razor_tusks", "chest": "", "head": "",
		"level": [7, 9],
		"endurance": [135, 150], "stats": {"max_hp": [84, 98], "melee_skill": [72, 78], "ranged_skill": [0, 0], "melee_defense": [6, 10],
			"ranged_defense": [10, 14], "initiative": [98, 112], "resolve": [85, 95]},
		"natural_armor": 84, "loot": 70, "leader": true, "skills": ["ripping_tusks", "dies_hard", "blind_rage"],  # step 38e
		"art": ["boar_razorback", "boar_white"],
		"look": {},
	},
	# Step 29: the gold ants (the myrmekes of Herodotus), a brood of the South and the Desert: workers as big as foxes in
	# swarms, soldiers whose jaws lock on, a queen in the strong broods. Their shells are hard and their nest is rich: they
	# carry gold dust ("loot") and their hill holds a hoard (Lair.KINDS "hoard"). Drawn in code until painted (PixelArt.CODE_BEASTS).
	"gold_ant": {
		"title": "Gold ant", "plural": "Gold ants", "race": "beast",
		"desc": "An ant as big as a fox, its shell dusted with the gold it digs. Alone it is a nuisance; they are never alone.",
		"right_hand": "ant_mandibles", "chest": "", "head": "",
		"level": [1, 2],
		"endurance": [110, 125], "stats": {"max_hp": [20, 26], "melee_skill": [46, 54], "ranged_skill": [0, 0], "melee_defense": [10, 14],
			"ranged_defense": [12, 16], "initiative": [110, 124], "resolve": [55, 65]},
		"natural_armor": 42, "loot": 14, "skills": ["swarm", "alarm_scent"],  # step 38b
		"art": ["ant_gold", "ant_red"],
		"look": {},
	},
	"ant_soldier": {
		"title": "Gold-ant soldier", "plural": "Gold-ant soldiers", "race": "beast",
		"desc": "A dog-sized ant with a head like a helmet and jaws as long as a forearm. What it bites, it holds.",
		"right_hand": "soldier_mandibles", "chest": "", "head": "",
		"level": [3, 5],
		"endurance": [115, 130], "stats": {"max_hp": [34, 42], "melee_skill": [52, 60], "ranged_skill": [0, 0], "melee_defense": [8, 12],
			"ranged_defense": [12, 16], "initiative": [100, 114], "resolve": [65, 75]},
		"natural_armor": 78, "loot": 30, "skills": ["helmet_head", "soldier_caste"],  # step 38b (Thick hide's 18 armor in the shell)
		"art": ["ant_soldier"],
		"look": {},
	},
	"ant_queen": {
		"title": "Gold-ant queen", "plural": "Gold-ant queens", "race": "beast",
		"desc": "Bloated with eggs and gilded with a lifetime of gold dust, she leaves the hill only when it is threatened. Then the whole brood fights.",
		"right_hand": "queen_mandibles", "chest": "", "head": "",
		"level": [5, 7],
		"endurance": [120, 135], "stats": {"max_hp": [62, 74], "melee_skill": [54, 60], "ranged_skill": [0, 0], "melee_defense": [4, 8],
			"ranged_defense": [8, 12], "initiative": [86, 100], "resolve": [85, 95]},
		"natural_armor": 90, "loot": 90, "leader": true, "skills": ["heart_of_the_hill", "heavy_with_eggs"],  # step 38b
		"art": ["ant_queen"],
		"look": {},
	},
	# Step 41i: the Stymphalian birds, a flock of the swamps: the first beasts that fly, and shoot as archers do. What drives them off is a din.
	"bronze_bird": {
		"title": "Bronze bird", "plural": "Bronze birds", "race": "beast",
		"desc": "A marsh bird as tall as a man's chest, its beak and the edge of every feather bronze. It eats what it brings down, and it is not particular.",
		"right_hand": "bronze_feathers", "chest": "", "head": "",
		"level": [1, 2],
		"endurance": [140, 155], "stats": {"max_hp": [30, 36], "melee_skill": [40, 48], "ranged_skill": [62, 70], "melee_defense": [14, 18],
			"ranged_defense": [12, 16], "initiative": [112, 128], "resolve": [46, 56]},
		"natural_armor": 42, "loot": 10, "skills": ["bronze_wings", "startled_by_din"],
		"art": ["bronze_bird", "bronze_bird_soot", "bronze_bird_salt", "bronze_bird_steel"],
		"look": {},
	},
	"bronze_shrike": {
		"title": "Bronze shrike", "plural": "Bronze shrikes", "race": "beast",
		"desc": "The flock's butcher: broad, short-necked, hook-beaked, and stone deaf from its own wings. It hangs what it catches on thorns, for later.",
		"right_hand": "shrike_beak", "chest": "", "head": "",
		"level": [3, 5],
		"endurance": [135, 150], "stats": {"max_hp": [56, 66], "melee_skill": [70, 76], "ranged_skill": [0, 0], "melee_defense": [16, 20],
			"ranged_defense": [4, 8], "initiative": [118, 134], "resolve": [60, 70]},
		"natural_armor": 57, "loot": 24, "skills": ["deaf_as_bronze", "arrows_bring_it_down"],
		"art": ["bronze_shrike", "bronze_shrike_masked", "bronze_shrike_rust"],
		"look": {},
	},
	"old_bronze": {
		"title": "Old bronze", "plural": "Old bronzes", "race": "beast",
		"desc": "The oldest bird of the flock, so heavy with metal that it has not flown for years. It no longer needs to.",
		"right_hand": "bronze_beak", "chest": "", "head": "",
		"level": [4, 6],
		"endurance": [140, 155], "stats": {"max_hp": [90, 104], "melee_skill": [74, 80], "ranged_skill": [0, 0], "melee_defense": [6, 10],
			"ranged_defense": [8, 12], "initiative": [82, 96], "resolve": [70, 80]},
		"natural_armor": 99, "loot": 45, "leader": true, "skills": ["feathers_of_bronze", "first_of_the_flock"],
		"art": ["old_bronze", "old_bronze_green", "old_bronze_black", "old_bronze_gold"],
		"look": {},
	},
	# Step 46a: the Chudo-Yudo's heads (BattleBridge). One of a kind: in no faction, in no warband; it is never made weaker for anybody.
	"chudo_biter": {
		"title": "Biting head", "plural": "Biting heads", "race": "beast", "kin": "chudo",
		"desc": "One of the Chudo-Yudo's heads, the kind that is made for nothing but closing.",
		"right_hand": "chudo_jaws", "chest": "", "head": "",
		"level": [8, 9],
		"endurance": [150, 160], "stats": {"max_hp": [84, 96], "melee_skill": [74, 80], "ranged_skill": [0, 0], "melee_defense": [8, 12],
			"ranged_defense": [12, 16], "initiative": [96, 112], "resolve": [100, 100]},
		"natural_armor": 84, "loot": 0, "skills": ["on_a_neck", "full_jaws"],
		"art": ["chudo_biter", "chudo_biter_horned", "chudo_biter_scarred"],
		"look": {},
	},
	"chudo_burner": {
		"title": "Burning head", "plural": "Burning heads", "race": "beast", "kin": "chudo",
		"desc": "One of the Chudo-Yudo's heads: soot round the nostrils, and light behind the teeth.",
		"right_hand": "chudo_fire_teeth", "chest": "", "head": "",
		"level": [8, 9],
		"endurance": [150, 160], "stats": {"max_hp": [76, 88], "melee_skill": [70, 76], "ranged_skill": [60, 66], "melee_defense": [10, 14],
			"ranged_defense": [12, 16], "initiative": [84, 100], "resolve": [100, 100]},
		"natural_armor": 72, "loot": 0, "skills": ["on_a_neck", "fire_in_the_throat"],
		"art": ["chudo_burner", "chudo_burner_crested", "chudo_burner_cracked"],
		"look": {},
	},
	"chudo_old_head": {
		"title": "Old head", "plural": "Old heads", "race": "beast", "kin": "chudo",
		"desc": "The one that thinks for the others. It is three hundred years old, and has heard your name.",
		"right_hand": "chudo_old_teeth", "chest": "", "head": "",
		"level": [9, 9],
		"endurance": [150, 160], "stats": {"max_hp": [96, 108], "melee_skill": [66, 72], "ranged_skill": [0, 0], "melee_defense": [12, 16],
			"ranged_defense": [14, 18], "initiative": [104, 120], "resolve": [100, 100]},
		"natural_armor": 72, "loot": 0, "skills": ["on_a_neck", "thinks_for_the_others"],
		"art": ["chudo_old_head"],
		"look": {},
	},
	"chudo_hand": {
		"title": "Hand with the fiery finger", "plural": "Hands with the fiery finger", "race": "beast", "kin": "chudo",
		"desc": "It lies beside the body and hardly moves. Where its finger strokes a stump, there is a head again.",
		"right_hand": "chudo_fingers", "chest": "", "head": "",
		"level": [9, 9],
		"endurance": [150, 160], "stats": {"max_hp": [42, 50], "melee_skill": [68, 74], "ranged_skill": [0, 0], "melee_defense": [0, 4],
			"ranged_defense": [14, 18], "initiative": [70, 80], "resolve": [100, 100]},
		"natural_armor": 30, "loot": 0, "skills": ["on_a_neck", "puts_heads_back"],
		"art": ["chudo_hand"],
		"look": {},
	},
	# Step 41j: the master of a mill-pond (the vodyanoy) and the drowned he keeps. "traits": besides the race's own: the drowned are dead.
	"drowned_man": {
		"title": "Drowned man", "plural": "Drowned", "race": "beast", "kin": "drowned", "traits": ["undead"],
		"desc": "Somebody who went to the mill one evening and did not come home. He knows the way to the water, and wants to show it to you.",
		"right_hand": "drowned_hands", "chest": "", "head": "",
		"level": [1, 2],
		"endurance": [100, 100], "stats": {"max_hp": [44, 52], "melee_skill": [60, 68], "ranged_skill": [0, 0], "melee_defense": [4, 8],
			"ranged_defense": [6, 10], "initiative": [66, 80], "resolve": [100, 100]},
		"natural_armor": 33, "loot": 9, "skills": ["waterlogged", "does_not_let_go"],
		"art": ["drowned_man", "drowned_woman", "drowned_soldier", "drowned_carter", "drowned_monk"],
		"look": {},
	},
	"rusalka": {
		"title": "Rusalka", "plural": "Rusalki", "race": "beast", "kin": "drowned",
		"desc": "A girl who drowned before her wedding and has been combing her hair ever since. She sings, she laughs, and she does not mean well.",
		"right_hand": "white_hands", "chest": "", "head": "",
		"level": [3, 5],
		"endurance": [125, 140], "stats": {"max_hp": [54, 64], "melee_skill": [70, 76], "ranged_skill": [0, 0], "melee_defense": [14, 18],
			"ranged_defense": [16, 20], "initiative": [104, 120], "resolve": [70, 80]},
		"natural_armor": 36, "loot": 22, "skills": ["wet_hair", "nobody_strikes_her_first"],
		"art": ["rusalka", "rusalka_bride", "rusalka_black"],
		"look": {},
	},
	"pond_master": {
		"title": "Pond master", "plural": "Pond masters", "race": "beast", "kin": "drowned",
		"desc": "The vodyanoy: a fat old man with a frog's face, weed in his beard and one coat-tail that never stops dripping. The pond is his, and everything that falls into it.",
		"right_hand": "pond_fists", "chest": "", "head": "",
		"level": [4, 6],
		"endurance": [140, 155], "stats": {"max_hp": [120, 136], "melee_skill": [80, 86], "ranged_skill": [0, 0], "melee_defense": [6, 10],
			"ranged_defense": [10, 14], "initiative": [84, 98], "resolve": [80, 90]},
		"natural_armor": 84, "loot": 60, "leader": true, "skills": ["never_dry", "keeper_of_the_drowned"],
		"art": ["pond_master", "pond_master_catfish", "pond_master_pike"],
		"look": {},
	},
}

# ---------------------------------------------------------------- enemy factions

## Enemy factions. Step 33g: a people's "bands" names the warband of each strength, each its own kind (the owner,
## docs/warbands_by_step.md), its fighters carrying the strength's grade (TIER_GRADE), a leader only from Very strong on.
## "tiers": the warband of each strength (0 weak … 3 very strong, 4 deadly, 5 legendary; the lairs'
## garrisons are one tier above the bands they send out). Each entry is a class id; a
## [class, chance] pair is there only with that chance. "leader": the class whose look is the token
## on the map. "band": the warband's name ("%s" = the leader's name, when it has one).
## "lair": the lair kind they live in (see Lair.KINDS).
const FACTIONS := {
	"bandits": {
		"name": "Bandits", "leader": "raider_chief", "lair": "bandit_camp", "band": "%s's warband",
		"bands": ["Thugs", "Brigands", "Raiders", "Outlaws", "Robber knights", "The renegade company"],
		"tiers": [
			["thug", "thug", "thug", ["thug", 0.5]],
			["bandit_brute", "thug", "thug", "thug", "poacher", ["poacher", 0.5]],
			["bandit_brute", "raider", "raider", "raider", "raider_archer", "raider_archer", ["raider", 0.5]],
			["outlaw_captain", "bandit_brute", "deserter", "deserter", "deserter", "bandit_crossbowman", "bandit_crossbowman", "raider"],
			["robber_baron", "sworn_blade", "sworn_blade", "deserter", "deserter", "bandit_crossbowman", "bandit_brute", "raider"],
			["renegade_captain", "robber_baron", "sworn_blade", "sworn_blade", "deserter", "deserter", "bandit_crossbowman", "bandit_crossbowman", "bandit_crossbowman", "bandit_brute", "bandit_brute"],
		],
	},
	"orcs": {
		"name": "Orcs", "leader": "orc_warlord", "lair": "orc_warcamp", "band": "%s's warband",
		"bands": ["Whelp pack", "Raiding pack", "War party", "Blood host", "Ironback horde", "The great horde"],
		"tiers": [
			["orc_whelp", "orc_whelp", "orc_whelp", ["orc_whelp", 0.5]],
			["orc_warrior", "orc_warrior", "orc_whelp", "orc_whelp", "orc_spear_hurler"],
			["orc_shield_tusk", "orc_warrior", "orc_warrior", "orc_warrior", "orc_shield_tusk", "orc_spear_hurler", "orc_axe_hurler"],
			["orc_warlord", "orc_bloodrager", "orc_bloodrager", "orc_skullbreaker", "orc_shield_tusk", "orc_warrior", "orc_spear_hurler", "orc_axe_hurler"],
			["orc_warchief", "orc_ironback", "orc_ironback", "orc_bloodrager", "orc_bloodrager", "orc_skullbreaker", "orc_shield_tusk", "orc_warrior", "orc_spear_hurler", "orc_axe_hurler"],
			["orc_great_warchief", "orc_warlord", "orc_ironback", "orc_ironback", "orc_bloodrager", "orc_bloodrager", "orc_skullbreaker", "orc_skullbreaker", "orc_shield_tusk", "orc_spear_hurler", "orc_axe_hurler"],  # step 38g: one fewer (the chief calls two more)
		],
	},
	"goblins": {
		"name": "Goblins", "leader": "goblin_boss", "lair": "goblin_den", "band": "%s's gang",
		"bands": ["Tunnel rats", "Snare gang", "Raiding gang", "Boss's crew", "Overseer's horde", "The King's Teeth"],
		"tiers": [
			["goblin_skirmisher", "goblin_skirmisher", "goblin_snarer", ["goblin_skirmisher", 0.6]],
			["goblin_netter", "goblin_skirmisher", "goblin_skirmisher", "goblin_snarer", "goblin_snarer", "goblin_archer"],
			["goblin_cutthroat", "goblin_cutthroat", "goblin_netter", "goblin_skirmisher", "goblin_skirmisher", "goblin_skirmisher", "goblin_archer", "goblin_archer"],
			["goblin_boss", "goblin_poisoner", "goblin_pole_hand", "goblin_pole_hand", "goblin_cutthroat", "goblin_netter", "goblin_skirmisher", "goblin_sharpshooter", "goblin_archer", "goblin_archer"],
			["goblin_overseer", "goblin_boss", "goblin_cutthroat", "goblin_cutthroat", "goblin_poisoner", "goblin_pole_hand", "goblin_pole_hand", "goblin_netter", "goblin_sharpshooter", "goblin_sharpshooter", "goblin_archer", "goblin_skirmisher"],
			["goblin_king", "goblin_overseer", "goblin_overseer", "goblin_cutthroat", "goblin_cutthroat", "goblin_cutthroat", "goblin_poisoner", "goblin_pole_hand", "goblin_pole_hand", "goblin_sharpshooter", "goblin_sharpshooter", "goblin_sharpshooter", "goblin_netter"],
		],
	},
	"undead": {
		"name": "Undead", "leader": "draugr_lord", "lair": "undead_barrow", "band": "The restless dead",
		"bands": ["Restless bones", "Hollow ranks", "Grave legion", "Barrow guard", "Court under the hill", "The host of the dead kings"],
		"tiers": [
			["skeleton", "skeleton", "skeleton", ["skeleton", 0.5]],
			["grave_javelineer", "skeleton", "skeleton", "skeleton", "grave_javelineer", "skeleton_archer"],
			["draugr", "grave_legionary", "grave_legionary", "grave_legionary", "grave_javelineer", "skeleton_archer", "skeleton_archer"],
			["draugr_lord", "draugr_huscarl", "draugr_reaver", "barrow_warden", "grave_legionary", "grave_javelineer"],  # step 38f: two fewer (he raises as many)
			["barrow_king", "draugr_champion", "draugr_reaver", "draugr_huscarl", "grave_legionary", "grave_legionary", "grave_javelineer", "skeleton_archer"],  # step 38f: two fewer (he wakes three)
			["barrow_king", "draugr_lord", "draugr_champion", "draugr_reaver", "draugr", "grave_legionary", "grave_legionary", "barrow_warden", "skeleton_archer", "skeleton_archer"],  # step 38f: two fewer
		],
	},
	"wolves": {
		"name": "Wolves", "leader": "warg", "lair": "wolf_den", "band": "A wolf pack",
		"tiers": [
			["wolf", "wolf", "wolf"],
			["wolf", "wolf", "wolf", "wolf", ["wolf", 0.5]],
			["warg", "wolf", "wolf", "wolf", "wolf"],
			["warg", "warg", "wolf", "wolf", "wolf", "wolf", "wolf"],
			["dire_wolf", "dire_wolf", "warg", "warg", "wolf", "wolf", "wolf", "wolf", "wolf"],  # step 23e-2: bigger
			["dire_wolf", "dire_wolf", "dire_wolf", "warg", "warg", "warg", "wolf", "wolf", "wolf", "wolf", "wolf"],
		],
	},
	"spiders": {
		"name": "Giant spiders", "leader": "spider_broodmother", "lair": "spider_nest", "band": "A spider brood",
		"tiers": [
			["giant_spider", "giant_spider"],
			["giant_spider", "giant_spider", "giant_spider"],
			["spider_broodmother", "giant_spider", "giant_spider", ["giant_spider", 0.5]],
			["spider_broodmother", "spitting_spider", "giant_spider", "giant_spider", "giant_spider", "giant_spider"],  # one spitter (the owner, 2026-12-21)
			["spider_broodmother", "spider_broodmother", "spitting_spider", "spitting_spider", "spitting_spider", "giant_spider", "giant_spider", "giant_spider", "giant_spider"],  # step 23e-2: bigger
			["spider_broodmother", "spider_broodmother", "spitting_spider", "spitting_spider", "spitting_spider", "spitting_spider", "giant_spider", "giant_spider", "giant_spider", "giant_spider", "giant_spider"],
		],
	},
	# Step 26: a sounder of wild boars, led by a great boar; razorbacks in the late ones.
	"boars": {
		"name": "Wild boars", "leader": "great_boar", "lair": "boar_wallow", "band": "A sounder of boars",
		"tiers": [
			["boar", "boar", "boar"],
			["boar", "boar", "boar", "boar", ["boar", 0.5]],
			["great_boar", "boar", "boar", "boar", "boar"],
			["great_boar", "great_boar", "boar", "boar", "boar", "boar", "boar"],
			["razorback", "razorback", "great_boar", "great_boar", "boar", "boar", "boar", "boar", "boar"],
			["razorback", "razorback", "razorback", "great_boar", "great_boar", "great_boar", "boar", "boar", "boar", "boar", "boar"],
		],
	},
	# Step 29: a brood of gold ants: many workers, soldiers from strong broods on, a queen leading the strongest.
	# "leader": the soldier, the figure on the map until its token is painted (every brood has one from strength 1 on).
	"ants": {
		"name": "Gold ants", "leader": "ant_soldier", "lair": "ant_hill", "band": "A brood of gold ants",
		"tiers": [
			["gold_ant", "gold_ant", "gold_ant", ["gold_ant", 0.5]],
			["ant_soldier", "gold_ant", "gold_ant", "gold_ant", "gold_ant"],
			["ant_soldier", "ant_soldier", "gold_ant", "gold_ant", "gold_ant", "gold_ant", ["gold_ant", 0.5]],
			["ant_queen", "ant_soldier", "ant_soldier", "gold_ant", "gold_ant", "gold_ant", "gold_ant", "gold_ant"],
			["ant_queen", "ant_soldier", "ant_soldier", "ant_soldier", "ant_soldier", "gold_ant", "gold_ant", "gold_ant", "gold_ant", "gold_ant", "gold_ant"],
			["ant_queen", "ant_queen", "ant_soldier", "ant_soldier", "ant_soldier", "ant_soldier", "ant_soldier", "gold_ant", "gold_ant", "gold_ant", "gold_ant", "gold_ant", "gold_ant"],
		],
	},
	# Step 41j: what comes up out of a mill-pond: the drowned, and from strength 2 on their master.
	"drowned": {
		"name": "The drowned", "leader": "pond_master", "lair": "mill_pond", "band": "The drowned",
		"tiers": [
			["drowned_man", "drowned_man", ["drowned_man", 0.5]],
			["drowned_man", "drowned_man", "drowned_man", ["drowned_man", 0.5]],
			["pond_master", "rusalka", "drowned_man", "drowned_man"],
			["pond_master", "rusalka", "rusalka", "drowned_man", "drowned_man", "drowned_man", "drowned_man"],
			["pond_master", "rusalka", "rusalka", "rusalka", "drowned_man", "drowned_man", "drowned_man", "drowned_man", "drowned_man", "drowned_man", "drowned_man"],
			["pond_master", "pond_master", "rusalka", "rusalka", "rusalka", "rusalka", "rusalka", "drowned_man", "drowned_man", "drowned_man", "drowned_man", "drowned_man", "drowned_man", "drowned_man", "drowned_man", "drowned_man"],
		],
	},
	# Step 41i: a flock of bronze birds, out of the swamps; an old one that no longer flies from strength 2 on.
	"birds": {
		"name": "Bronze birds", "leader": "old_bronze", "lair": "bronze_roost", "band": "A flock of bronze birds",
		"tiers": [
			["bronze_bird", "bronze_bird", ["bronze_bird", 0.5]],
			["bronze_bird", "bronze_bird", "bronze_bird", ["bronze_bird", 0.5]],
			["old_bronze", "bronze_shrike", "bronze_bird", "bronze_bird"],
			["old_bronze", "bronze_shrike", "bronze_shrike", "bronze_bird", "bronze_bird", "bronze_bird", "bronze_bird"],
			["old_bronze", "old_bronze", "bronze_shrike", "bronze_shrike", "bronze_shrike", "bronze_shrike", "bronze_bird", "bronze_bird", "bronze_bird", "bronze_bird", "bronze_bird"],
			["old_bronze", "old_bronze", "old_bronze", "bronze_shrike", "bronze_shrike", "bronze_shrike", "bronze_shrike", "bronze_shrike", "bronze_shrike", "bronze_bird", "bronze_bird", "bronze_bird", "bronze_bird", "bronze_bird", "bronze_bird"],
		],
	},
}
## Strongest warband tier (step 23a: 4 Deadly and 5 Legendary, the late campaign's; see WorldState.stage).
const MAX_TIER := 5
## Step 18h: levels an enemy of a warband of each tier is born above its kit's "level" (people only: beasts learn no
## skills), so the stronger warbands bring the skills and actions of the trees into their fights.
const TIER_LEVELS := [0, 0, 1, 2, 3, 3]
## Step 33g: the grade (a GRADES index) a warband of each strength carries and wears (the owner, docs/warbands_by_step.md):
## Weak and Normal Common, Strong Quality, Very strong Professional, Deadly and Legendary Masterwork; its leader one grade
## up (Masterwork at most: Named pieces come one of a kind, Battle._arm_chief_with_unique). Fixed, no dice: a Strong band
## always looks and fights like one.
## Step 33h (the balance runs): Deadly carries Professional with half its pieces Masterwork (all Masterwork, a level 8
## company in late gear won 2 of 12, against 6 of 9 before 33g); its leader Masterwork.
const TIER_GRADE := [0, 0, 1, 2, 2, 3]
## Step 33g: the chance each piece of a warband of each strength comes a grade up ("Normal: Common, a few Quality"; 33h:
## Deadly, half Masterwork).
const TIER_GRADE_LIFT := [0.0, 0.25, 0.0, 0.0, 0.5, 0.0]


## Step 33g: the grade a fighter of a warband of this strength carries (a GRADES index); a leader one up.
static func warband_grade(tier: int, leader := false) -> int:
	var grade := int(TIER_GRADE[clampi(tier, 0, TIER_GRADE.size() - 1)])
	return mini(GRADES.find("masterwork"), grade + (1 if leader else 0))


## Step 33g: the chance each piece of a warband of this strength comes a grade up.
static func warband_lift(tier: int) -> float:
	return float(TIER_GRADE_LIFT[clampi(tier, 0, TIER_GRADE_LIFT.size() - 1)])


## Step 33g: the kind of warband a people sends out at this strength, in the language played ("Raiders", "Blood host");
## a beast pack's or brood's name ("A wolf pack") for those with no "bands".
static func band_name(faction_id: String, tier: int) -> String:
	var f := faction(faction_id)
	if f.has("bands"):
		return Loc.t(str(f["bands"][clampi(tier, 0, f["bands"].size() - 1)]))
	return Loc.t(str(f["band"])).replace("%s's ", "")


## Step 33g: a lair's garrison: a people's lair holds the warband of its own step (the one it sends out, a strength
## below the lair's) with more fighters, now and then one or two of another strength (a veteran of the band above,
## hangers-on of the one below), never a second leader; a beast's lair as before, its own strength.
static func roll_garrison(faction_id: String, lair_tier: int, rng: RandomNumberGenerator) -> Array:
	if not faction(faction_id).has("bands"):
		return roll_army(faction_id, lair_tier, rng)
	var step := garrison_step(faction_id, lair_tier)
	var army := roll_army(faction_id, step, rng)
	var extra: Array = roll_army(faction_id, step, rng).filter(func(k): return not bool(KITS[k].get("leader", false)))
	for i in range(extra.size() - 1, 0, -1):  # shuffled by the lair's own dice, so a seed always makes the same world
		var k := rng.randi() % (i + 1)
		var held = extra[i]
		extra[i] = extra[k]
		extra[k] = held
	army.append_array(extra.slice(0, ceili(extra.size() / 2.0)))
	for other in [step + 1, step - 1]:
		if other < 0 or other > MAX_TIER or rng.randf() >= GARRISON_OTHER_CHANCE:
			continue
		var pool: Array = roll_army(faction_id, other, rng).filter(func(k): return not bool(KITS[k].get("leader", false)))
		if not pool.is_empty():
			army.append(pool[rng.randi() % pool.size()])
	return army


## Step 33g: the strength a people's lair's garrison fights at (its step: the bands it sends out, one below the lair's own
## number); a beast's lair its own.
static func garrison_step(faction_id: String, lair_tier: int) -> int:
	return maxi(0, lair_tier - 1) if faction(faction_id).has("bands") else lair_tier


## Step 33g: the chance a garrison takes in one fighter of the step above, and one of the step below.
const GARRISON_OTHER_CHANCE := 0.5
## Step 23e: levels a beast of a deadly or legendary pack or brood is born above its kit's "level" (older, bigger beasts:
## the stats only, as beasts learn no skills); before, the late packs fell to a late company without a scratch.
const BEAST_TIER_LEVELS := [0, 0, 0, 0, 3, 4]
## Step 23e-2: a beast of a pack or brood of this tier or above is born with Elder (harder bites that go for the gaps): a
## late company in plate had nothing to fear from them.
const BEAST_ELDER_TIER := 4
## Step 23f: who makes the gear a race wears ("" = the free peoples: men, dwarves, elves...). An item's "faction" is its maker;
## a race with a maker here wears only its own (the kits, the upgrades, the chiefs' named pieces).
const RACE_MAKERS := {"orc": "orc", "goblin": "goblin", "skeleton": "undead", "draugr": "undead"}


static func race_maker(race_id: String) -> String:
	return str(RACE_MAKERS.get(race_id, ""))


## Who can wear whose armor (the owner, 2026-12-22): armor is cut for a body, a weapon or a shield is not. An orc's is half
## again too broad for the free peoples and a goblin's far too small, so only they wear it (the company sells it); the
## undead were men once, so theirs fits the free peoples too, but for the rotted grave clothes. The makers' own peoples
## wear nothing but their own make. Weapons, shields, gloves and accessories are for anyone.
const CUT_TO_BODY_SLOTS := ["chest", "head", "legs", "feet"]
const GRAVE_CLOTHES := ["grave_wrappings", "grave_cap"]


## Is this piece cut for this race's body? (The slots are item_fits()'s: this is only about whose make it is.)
static func fits_race(id: String, race_id: String) -> bool:
	if not CUT_TO_BODY_SLOTS.has(item_slot(id)) or is_basic(id):
		return true
	var maker := str(item(id).get("faction", ""))
	var own := race_maker(race_id)
	if own != "":
		return maker == own
	return maker == "" or (maker == "undead" and not GRAVE_CLOTHES.has(id))


## The tooltip's line on who can wear a people's armor ("" for the free peoples' and for what is not cut to a body).
static func fit_tip(id: String) -> String:
	if not CUT_TO_BODY_SLOTS.has(item_slot(id)):
		return ""
	match str(item(id).get("faction", "")):
		"orc":
			return Loc.t("Cut for an orc, half again as broad as a man: only orcs can wear it. For the company it is only worth its price.")
		"goblin":
			return Loc.t("Cut for a goblin, far too small for the other peoples: only goblins can wear it. For the company it is only worth its price.")
		"undead":
			if GRAVE_CLOTHES.has(id):
				return Loc.t("Rotted grave clothes: only the dead can wear them. For the company they are only worth their price.")
			return Loc.t("The dead who wore it were people once: the company can wear it.")
	return ""


## Step 18h: the chance that an enemy (or ally) of a kit, with a one-handed weapon, no shield and a skill point, carries a
## second weapon in the left hand; its first point then goes to One in each hand, the skill that allows it.
const KIT_TWO_WEAPONS_CHANCE := 0.35

## The name of each beast look (see the classes' "art" and PixelArt.BEAST_ART).
const BEAST_LOOK_NAMES := {
	"wolf_grey": "Grey wolf", "wolf_black": "Black wolf", "wolf_snow": "Snow wolf", "wolf_red": "Red wolf",
	"wolf_scarred": "Scarred wolf", "wolf_mangy": "Mangy wolf", "wolf_brindled": "Brindled wolf", "warg": "Warg",
	"spider_black": "Black spider", "spider_cave": "Cave spider", "spider_venom": "Venom spider",
	"spider_skullback": "Skull-backed broodmother",
	"wolf_dire": "Dire wolf", "wolf_dire_tawny": "Old dire wolf", "wolf_dire_pale": "Pale dire wolf", "spider_spitting": "Spitting spider",
	"spiderling": "Spiderling",  # step 38d
	"war_dog": "War dog", "bull_mastiff": "Bull mastiff",  # step 43a
	"elkhound": "Elkhound", "wolfhound": "Wolfhound", "steppe_sheepdog": "Steppe sheepdog", "war_hog": "War hog", "caracal": "Caracal",  # step 43b
	"mine_badger": "Mine badger", "white_hound": "White hound", "hunting_eagle": "Hunting eagle", "coursers": "Brace of coursers",  # step 43f
	"boar_brown": "Wild boar", "boar_black": "Black boar", "boar_grizzled": "Grizzled boar", "boar_red": "Red boar",  # step 26
	"boar_great": "Great boar", "boar_great_black": "Black great boar", "boar_razorback": "Razorback", "boar_white": "White boar",
	"ant_gold": "Gold ant", "ant_red": "Red gold ant", "ant_soldier": "Gold-ant soldier", "ant_queen": "Gold-ant queen",  # step 29
	"bronze_bird": "Bronze bird", "old_bronze": "Old bronze",  # step 41i
	"bronze_bird_soot": "Copper-winged bird", "bronze_bird_salt": "Verdigris bird", "bronze_bird_steel": "Iron-quilled bird",
	"old_bronze_green": "Old verdigris", "old_bronze_black": "Old copper", "old_bronze_gold": "Old brass",
	"chudo_biter": "Biting head", "chudo_biter_horned": "Horned biting head", "chudo_biter_scarred": "Scarred biting head",  # step 46a
	"chudo_burner": "Burning head", "chudo_burner_crested": "Crested burning head", "chudo_burner_cracked": "Cracked burning head", "chudo_old_head": "The old head", "chudo_hand": "The hand with the fiery finger",
	"bronze_shrike": "Bronze shrike", "bronze_shrike_masked": "Masked shrike", "bronze_shrike_rust": "Rust shrike",
	"rusalka": "Rusalka", "rusalka_bride": "Rusalka, the bride", "rusalka_black": "Rusalka of the black water",
	"drowned_man": "Drowned man", "drowned_woman": "Drowned woman", "drowned_soldier": "Drowned soldier", "drowned_carter": "Drowned carter", "drowned_monk": "Drowned monk",  # step 41j
	"pond_master": "Pond master", "pond_master_catfish": "Pond master, the catfish", "pond_master_pike": "Pond master, the pike",
	"cargo_wagon": "Cargo wagon",
}

# ---------------------------------------------------------------- races

## Races. A race changes no stat (see docs/characters.md): the background decides them. The race gives traits,
## looks, names and price. "adjective": goes before the background ("Dwarf Hunter"); empty for humans.
## "frequency": relative chance to show up in the tavern (the race of the town's people counts FAVORED_RACE_MULT times more).
## "price_mult": multiplies the hiring price (the wage follows: 10% of the price).
## "fixed_traits": traits every one of them has; "chance_traits": trait -> chance each one has it (see TRAITS).
## "hair": hair colors (feathers for the winged; only the code-drawn figures use them).
## "first_names" and "epithets": the race's own names; "female_first_names" and "female_epithets" the women's.
## Without "hair" or without names, uses the human lists (HAIR_COLORS, FIRST_NAMES, EPITHETS, FEMALE_...).
## "female_share": chance that one of them is a woman (0 where there is no woman's art yet: the code figure
## would look like a man).
## "body": the body type, which decides the gear slots (see BODY_TYPES); humanoid without it.
## "legs" and "feet": the basic pair everyone of the race is born in (wool trousers and leather boots without them).
const RACES := {
	"human": {
		"name": "Human", "plural": "Humans", "adjective": "",
		"frequency": 70, "price_mult": 1.0, "chance_traits": {"versatile": 0.5, "resilient": 0.2, "ambitious": 0.25},
		"female_share": 0.5,
	},
	"dwarf": {
		"name": "Dwarf", "plural": "Dwarves", "adjective": "Dwarf",
		"frequency": 12, "price_mult": 1.3, "endurance": 10,
		"chance_traits": {"thick_skin": 0.6, "headstrong": 0.3, "stocky": 0.25},
		"hair": ["9c4a26", "b05a2a", "5a3a22", "7a7068", "c9a24a", "2b2228"],
		"first_names": ["Brunhald", "Dagobert", "Walter", "Hildebrand", "Ormund", "Rudolf",
			"Tiberius", "Ulric", "Balthazar", "Gondin"],
		"epithets": ["Ironbeard", "Stonefoot", "the Stout", "Hammer", "Anvil", "the Red",
			"Copperfist", "the Old"],
		"female_share": 0.5,
		"female_first_names": ["Brunna", "Dagny", "Hilde", "Gunnhild", "Ortrud", "Runa", "Thora", "Ulla", "Valda", "Gerdrun"],
		"female_epithets": ["Ironbraid", "Stonefoot", "the Stout", "Hammer", "Anvil", "the Red", "Copperfist", "the Old"],
	},
	"elf": {
		"name": "Elf", "plural": "Elves", "adjective": "Elf",
		"frequency": 6, "price_mult": 1.6, "endurance": -5,
		"chance_traits": {"forest_born": 0.6, "keen_eyed": 0.35, "graceful": 0.25},
		"hair": ["e8dcae", "d8d8e0", "c9a24a", "2b2228", "7a3a22"],
		"first_names": ["Aerion", "Caelith", "Elandor", "Fenrel", "Ilvaran", "Lethor", "Sylvar",
			"Thaeron", "Naerys", "Orlen"],
		"epithets": ["Silverleaf", "the Silent", "Mooneye", "Lightbow", "Windstep", "the Pale"],
		"female_share": 0.5,
		"female_first_names": ["Aelwen", "Caelynn", "Faelis", "Ilyra", "Lethra", "Sylwen", "Thaelia", "Naeris", "Orlaith", "Vaelith"],
		"female_epithets": ["Silverleaf", "the Silent", "Mooneye", "Lightbow", "Windstep", "the Pale"],
	},
	"centaur": {
		"name": "Centaur", "plural": "Centaurs", "adjective": "Centaur",
		"frequency": 6, "price_mult": 1.7, "endurance": 10, "body": "centaur",
		"fixed_traits": ["gallop"], "chance_traits": {"powerful_flanks": 0.3, "proud": 0.25},
		"first_names": ["Arcadius", "Boreas", "Chrysanthus", "Euric", "Galen", "Theodosius", "Sixtus",
			"Leontius", "Philotheus"],
		"epithets": ["Hardhoof", "Blackmane", "the Swift", "Fourwinds", "Longstride", "the Bold"],
		"female_share": 0.5,
		"female_first_names": ["Hippolyta", "Melanippe", "Chrysanthe", "Eudoxia", "Galene", "Thaleia", "Leontia", "Philothea", "Arcadia"],
		"female_epithets": ["Hardhoof", "Blackmane", "the Swift", "Fourwinds", "Longstride", "the Bold"],
	},
	"winged": {
		"name": "Winged", "plural": "Winged folk", "adjective": "Winged",
		"frequency": 6, "price_mult": 1.7, "endurance": -8,
		"fixed_traits": ["flight"], "chance_traits": {"sharp_eyed": 0.3, "hollow_boned": 0.3},
		"hair": ["6b4a2c", "e8e4d8", "4a4a52", "8a5a2a", "2a2630"],
		"first_names": ["Ascar", "Kerrik", "Plumio", "Rapino", "Skarn", "Tiriu", "Zephyr", "Corvin", "Griff"],
		"epithets": ["Crookbeak", "Tornwing", "Whitefeather", "the Hawk", "Sharpclaw", "Falconeye"],
		"female_share": 0.5,
		"female_first_names": ["Aquila", "Kestra", "Plumia", "Rapina", "Skarra", "Tiria", "Zephyra", "Corva", "Griffa"],
		"female_epithets": ["Crookbeak", "Tornwing", "Whitefeather", "the Hawk", "Sharpclaw", "Falconeye"],
	},
	# ---- Enemy-only races ("playable": false): never in taverns or as a settlement's people.
	# Their stats come from their classes; "named": false means they get the class's name ("Skeleton").
	"orc": {
		"name": "Orc", "plural": "Orcs", "adjective": "", "playable": false,
		"frequency": 0, "price_mult": 1.0, "endurance": 8, "fixed_traits": ["thick_skin"], "skills": ["blood_fury"],  # step 23e-3
		"legs": "hide_leggings", "feet": "fur_boots",
		"hair": ["1e1a18", "2b2228", "3a2e26"],
		"first_names": ["Gorbag", "Uzdar", "Krothak", "Morgash", "Grishnak", "Durzak", "Ulgar", "Brakka", "Snorgul", "Vorgrim"],
		"epithets": ["Skullsplitter", "the Black", "Ironjaw", "Gutripper", "One-Eye", "Bonecrusher", "the Red Tusk"],
		"female_share": 0.4,
		"female_first_names": ["Grisha", "Uzra", "Krotha", "Morga", "Shagra", "Durza", "Ulga", "Ragga", "Yazga", "Vorga"],
		"female_epithets": ["Skullsplitter", "the Black", "Ironjaw", "Gutripper", "One-Eye", "Bonecrusher", "the Red Tusk"],
	},
	"goblin": {
		"name": "Goblin", "plural": "Goblins", "adjective": "", "playable": false,
		"frequency": 0, "price_mult": 1.0, "endurance": -5, "fixed_traits": ["nimble"],
		"legs": "patched_trousers", "feet": "foot_wraps",
		"hair": ["1e1a18", "3a3020"],
		"first_names": ["Snik", "Grizzle", "Nob", "Skab", "Ratbag", "Zit", "Mogg", "Gnash", "Squee", "Krik"],
		"epithets": ["the Sneak", "Quickfingers", "Earbiter", "the Rat", "Stabber", "Muckfoot"],
		"female_share": 0.4,
		"female_first_names": ["Snikka", "Grizz", "Nibba", "Skabby", "Ratsy", "Zitta", "Mogga", "Gnasha", "Squeeka", "Kriki"],
		"female_epithets": ["the Sneak", "Quickfingers", "Earbiter", "the Rat", "Stabber", "Muckfoot"],
	},
	"skeleton": {
		"name": "Skeleton", "plural": "Skeletons", "adjective": "", "playable": false, "named": false,
		"frequency": 0, "price_mult": 1.0, "fixed_traits": ["undead"],
		"legs": "grave_rags", "feet": "rotted_boots",
		"hair": ["d8d0b8"],
	},
	"draugr": {
		"name": "Draugr", "plural": "Draugar", "adjective": "", "playable": false,
		"frequency": 0, "price_mult": 1.0, "fixed_traits": ["undead"],
		"legs": "grave_rags", "feet": "rotted_boots",
		"hair": ["e8e4d8", "c8c4b8", "9a9488"],
		"first_names": ["Hrafnkel", "Thorgrim", "Ulfgar", "Sigvald", "Bjorn", "Halfdan", "Eirik", "Grimr", "Ketil", "Ragnvald"],
		"epithets": ["the Barrow-King", "Graveborn", "Frostbeard", "the Hollow", "Coldhand", "the Unburied"],
	},
	"beast": {
		"name": "Beast", "plural": "Beasts", "adjective": "", "playable": false, "named": false, "body": "beast",
		"frequency": 0, "price_mult": 1.0,
	},
	# Things on the battlefield that do not fight: the wagon of a valuable cargo (ContractTypes "cargo").
	"object": {
		"name": "Object", "plural": "Objects", "adjective": "", "playable": false, "named": false, "body": "object",
		"frequency": 0, "price_mult": 1.0,
	},
}

## Traits (step 12b, docs/characters.md): lasting quirks everyone is born with. Every person rolls COMMON_TRAITS
## of the common ones (race false) and gets their race's "fixed_traits", plus each of its "chance_traits" that
## comes up. "kind": "good", "bad" or "neutral" (its colour on the sheet: which side weighs more). "excludes": traits
## it never comes with. "mods": bonuses that always count, through Combatant.skill_mod (the SKILL_MOD_KEYS, plus
## "melee_hit" and "ranged_hit": to hit with one kind of attack only; "xp" and "wage": percent). "place": bonuses that
## count only in a battle fought there (Combatant.battle_place: the climate, the ground and who the enemy is, see
## TRAIT_PLACES). "stats": added to the sheet once, when the trait is given (max_hp, max_ap). Anything else is its own
## rule (search for has_trait("...")).
## Step 22a (docs/identity.md): every common trait has two sides, a "gift" and a "cost" (what the tooltip says); race
## traits keep their "desc".
const TRAITS := {
	# ---- Common traits (step 22a: two sides each)
	"winter_born": {"name": "Winter-born", "kind": "neutral",
		"gift": "In snow: +5 Resolve, and blows and steps tire them less (-2 and -1 fatigue).",
		"cost": "In the desert: -10 Initiative.",
		"place": {"snow": {"resolve": 5, "blow_fatigue": -2, "step_fatigue": -1}, "desert": {"initiative": -10}},
		"excludes": ["sun_baked"]},
	"sun_baked": {"name": "Sun-baked", "kind": "neutral",
		"gift": "In the desert: +5 Resolve, and blows and steps tire them less (-2 and -1 fatigue).",
		"cost": "In snow: -10 Initiative.",
		"place": {"desert": {"resolve": 5, "blow_fatigue": -2, "step_fatigue": -1}, "snow": {"initiative": -10}},
		"excludes": ["winter_born"]},
	"woods_wise": {"name": "Woods-wise", "kind": "neutral",
		"gift": "In forest: +5 Defense; reads the woods (some events give them a choice).",
		"cost": "Sleeps badly under a roof: a night at an inn does nothing for their mood.",
		"place": {"forest": {"defense": 5}}},
	"hill_bred": {"name": "Hill-bred", "kind": "neutral",
		"gift": "On hills: the first tile moved each turn costs no AP.",
		"cost": "On open ground: -5 Initiative.",
		"place": {"hills": {"free_steps": 1}, "field": {"initiative": -5}}},
	"deep_breather": {"name": "Deep breather", "kind": "good",
		"gift": "+3 fatigue back each turn.", "cost": "-5 Initiative: slow to get going.",
		"mods": {"fatigue_recovery": 3, "initiative": -5}},
	"stubborn": {"name": "Stubborn", "kind": "good",
		"gift": "Takes a beating without wavering: no morale check for being badly wounded.",
		"cost": "Hard to teach: gains 10% less XP.", "mods": {"xp": -10},
		"excludes": ["skittish"]},
	"quick_study": {"name": "Quick study", "kind": "good",
		"gift": "Learns fast: gains 15% more XP.", "cost": "Thinks too much: -5 Resolve.",
		"mods": {"xp": 15, "resolve": -5}, "excludes": ["slow_but_sure"]},
	"slow_but_sure": {"name": "Slow but sure", "kind": "bad",
		"gift": "Nothing shakes them much: +5 Resolve.", "cost": "Slow to learn: gains 15% less XP.",
		"mods": {"xp": -15, "resolve": 5}, "excludes": ["quick_study", "ambitious"]},
	"light_footed": {"name": "Light-footed", "kind": "good",
		"gift": "The first tile moved each turn costs no AP.", "cost": "Slightly built: -5 Health.",
		"mods": {"free_steps": 1}, "stats": {"max_hp": -5}, "excludes": ["stocky"]},
	"charm_bearer": {"name": "Charm-bearer", "kind": "good",
		"gift": "Their lucky charm: +3 Defense and +3 Ranged Def.",
		"cost": "A comrade's death weighs three times as much on their mood.",
		"mods": {"defense": 3, "ranged_defense": 3}},
	"brave": {"name": "Brave", "kind": "good",
		"gift": "+10 Resolve; defeats and retreats weigh half as much on their mood.",
		"cost": "Stands where they should not: -5 Defense.", "mods": {"resolve": 10, "defense": -5},
		"excludes": ["skittish", "nervous"]},
	"skittish": {"name": "Skittish", "kind": "bad",
		"gift": "+5 Initiative; quick to get away: enemies get 10 less to hit them with free attacks.",
		"cost": "-10 Resolve.", "mods": {"resolve": -10, "initiative": 5},
		"excludes": ["brave", "headstrong", "proud", "stubborn"]},
	"brawny": {"name": "Strong as an ox", "kind": "good",
		"gift": "+1 damage with every blow.", "cost": "Heavy-handed: each blow costs 2 more fatigue.",
		"mods": {"damage": 1, "blow_fatigue": 2}, "excludes": ["wiry"]},
	"wiry": {"name": "Wiry", "kind": "neutral",
		"gift": "Tireless: blows and steps cost 1 less fatigue.", "cost": "-1 damage with every blow.",
		"mods": {"damage": -1, "blow_fatigue": -1, "step_fatigue": -1}, "excludes": ["brawny", "powerful_flanks"]},
	"grasping": {"name": "Grasping", "kind": "bad",
		"gift": "Contract pay shared out lifts their mood twice as much.",
		"cost": "Wants a quarter more pay; a missed payday hurts their mood half again as much.",
		"mods": {"wage": 25}, "excludes": ["thrifty"]},
	"thrifty": {"name": "Thrifty", "kind": "good",
		"gift": "Content with a quarter less pay; a missed payday hurts their mood half as much.",
		"cost": "A full chest worries them: their mood sinks each day the company holds over 2000 gold.",
		"mods": {"wage": -25}, "excludes": ["grasping"]},
	"pious": {"name": "Pious", "kind": "neutral",
		"gift": "+10 Resolve against the undead.", "cost": "Loath to kill people: -5 to hit against bandits.",
		"place": {"undead": {"resolve": 10}, "people": {"hit": -5}}, "excludes": ["blood_hungry", "superstitious"]},
	"superstitious": {"name": "Superstitious", "kind": "neutral",
		"gift": "Knows the old signs: +5 Defense against the undead; some events give them a choice.",
		"cost": "-10 Resolve against the undead.",
		"place": {"undead": {"defense": 5, "resolve": -10}}, "excludes": ["pious"]},
	"grudge_keeper": {"name": "Grudge-keeper", "kind": "neutral",
		"gift": "+10 to hit against the kind of enemy that last wounded them.",
		"cost": "Their mind is elsewhere against any other: -5 Resolve."},
	"homesick": {"name": "Homesick", "kind": "neutral",
		"gift": "+5 Resolve in their home region (where they joined).",
		"cost": "Their mood sinks each day after 20 days away from it."},
	"lone_wolf": {"name": "Walks alone", "kind": "neutral",
		"gift": "+5 Defense with no ally next to them.", "cost": "-5 Defense with two or more allies next to them.",
		"excludes": ["shoulder_to_shoulder"]},
	"shoulder_to_shoulder": {"name": "Shoulder to shoulder", "kind": "neutral",
		"gift": "+3 Defense for each ally next to them (up to +9).",
		"cost": "-10 Resolve with no ally next to them.", "excludes": ["lone_wolf"]},
	"blood_hungry": {"name": "Blood-hungry", "kind": "neutral",
		"gift": "Each kill lifts their mood (+3).", "cost": "A battle won without a kill sours their mood (-4).",
		"excludes": ["pious"]},
	"drinker": {"name": "Drinker", "kind": "neutral",
		"gift": "A night at an inn lifts their mood twice as much.",
		"cost": "A long march away from any settlement sinks their mood three times as fast."},
	"farsighted": {"name": "Farsighted", "kind": "good",
		"gift": "+5 to hit with bows and crossbows.", "cost": "Things up close blur: -3 to hit in melee.",
		"mods": {"ranged_hit": 5, "melee_hit": -3}, "excludes": ["shortsighted"]},
	"shortsighted": {"name": "Shortsighted", "kind": "bad",
		"gift": "Used to fighting close: +3 to hit in melee.", "cost": "-10 to hit with bows and crossbows.",
		"mods": {"ranged_hit": -10, "melee_hit": 3}, "excludes": ["farsighted", "keen_eyed", "sharp_eyed"]},
	"hot_headed": {"name": "Hot-headed", "kind": "neutral",
		"gift": "+5 to hit in melee.", "cost": "-5 Resolve; their mood swings half again as far.",
		"mods": {"melee_hit": 5, "resolve": -5}, "excludes": ["steady", "cautious"]},
	"steady": {"name": "Steady", "kind": "good",
		"gift": "+3 to hit with bows and crossbows, +5 Resolve; their mood swings half as far.",
		"cost": "Takes their time: -5 Initiative.",
		"mods": {"ranged_hit": 3, "resolve": 5, "initiative": -5}, "excludes": ["hot_headed", "nervous", "reckless"]},
	"nervous": {"name": "Nervous", "kind": "neutral",
		"gift": "+5 Initiative.", "cost": "-5 Resolve.",
		"mods": {"initiative": 5, "resolve": -5}, "excludes": ["steady", "brave"]},
	"reckless": {"name": "Reckless", "kind": "neutral",
		"gift": "+5 to hit in melee.", "cost": "-5 Defense.",
		"mods": {"melee_hit": 5, "defense": -5}, "excludes": ["cautious", "steady"]},
	"cautious": {"name": "Cautious", "kind": "neutral",
		"gift": "+5 Defense.", "cost": "-5 to hit in melee.",
		"mods": {"defense": 5, "melee_hit": -5}, "excludes": ["reckless", "hot_headed"]},
	# ---- Race traits: only from a race's "fixed_traits" or "chance_traits" (race true)
	"versatile": {"name": "Versatile", "desc": "Learns fast: gains 10% more XP.", "kind": "good", "race": true,
		"mods": {"xp": 10}},
	"thick_skin": {"name": "Thick skin", "desc": "+24 armor points of their own, added to the gear's.", "kind": "good",
		"race": true, "mods": {"armor": 24}},
	"forest_born": {"name": "Forest-born", "desc": "Trees do not block their ranged attacks (rocks still do).",
		"kind": "good", "race": true},
	"gallop": {"name": "Gallop", "desc": "The first 2 tiles moved each turn cost no AP.", "kind": "good", "race": true},
	"flight": {"name": "Flight", "desc": "Flies over rocks, trees and people. Can land on rocks, fences and crates, not on trees or huts. Leaving an enemy's side still gives a free attack. Only flies in light armor (gambeson, leather or none).",
		"kind": "good", "race": true},
	"undead": {"name": "Undead", "desc": "Feels no fear: never shaken, never flees.", "kind": "good", "race": true},
	"nimble": {"name": "Slippery", "desc": "Small and hard to grab: enemies get 15 less to hit it with free attacks.",
		"kind": "good", "race": true},
	# Chance race traits (step 12e): a few of each race's people have them.
	"resilient": {"name": "Resilient", "desc": "+5 Health.", "kind": "good", "race": true, "stats": {"max_hp": 5},
		"excludes": []},
	"ambitious": {"name": "Ambitious", "desc": "Gains 5% more XP, +5 Resolve.", "kind": "good", "race": true,
		"mods": {"xp": 5, "resolve": 5},
		"excludes": ["slow_but_sure"]},
	"headstrong": {"name": "Headstrong", "desc": "+10 Resolve.", "kind": "good", "race": true, "mods": {"resolve": 10},
		"excludes": ["skittish"]},
	"stocky": {"name": "Stocky", "desc": "+5 Health, -5 Initiative.", "kind": "neutral", "race": true,
		"stats": {"max_hp": 5}, "mods": {"initiative": -5},
		"excludes": ["light_footed"]},
	"keen_eyed": {"name": "Keen-eyed", "desc": "+5 to hit with bows and crossbows.", "kind": "good", "race": true,
		"mods": {"ranged_hit": 5},
		"excludes": ["shortsighted"]},
	"graceful": {"name": "Graceful", "desc": "+3 Defense and +5 Initiative.", "kind": "good", "race": true,
		"mods": {"defense": 3, "initiative": 5},
		"excludes": []},
	"powerful_flanks": {"name": "Powerful flanks", "desc": "+1 damage with every blow.", "kind": "good", "race": true,
		"mods": {"damage": 1},
		"excludes": ["wiry"]},
	"proud": {"name": "Proud", "desc": "+10 Resolve.", "kind": "good", "race": true, "mods": {"resolve": 10},
		"excludes": ["skittish"]},
	"sharp_eyed": {"name": "Sharp-eyed", "desc": "+5 to hit with bows and crossbows.", "kind": "good", "race": true,
		"mods": {"ranged_hit": 5},
		"excludes": ["shortsighted"]},
	"hollow_boned": {"name": "Hollow-boned", "desc": "-5 Health, +5 Initiative.", "kind": "neutral", "race": true,
		"stats": {"max_hp": -5}, "mods": {"initiative": 5},
		"excludes": []},
}
## How many common traits each person rolls (on top of their race's).
const COMMON_TRAITS := 2
## Step 22a: what a battle's "place" can be, for the traits' "place" bonuses (Combatant.battle_place): its climate, its
## ground, and "undead", "goblins", "beasts" or "people" by who the enemy is (BEAST_FACTIONS, PEOPLE_FACTIONS: the human
## ones). The backgrounds' "place" bonuses read it too (step 22b).
const TRAIT_PLACES := ["temperate", "snow", "desert", "field", "forest", "hills", "bog", "undead", "people", "goblins", "beasts"]
const PEOPLE_FACTIONS := ["bandits"]
## Step 22b: the factions that are beasts (the Rat-catcher's).
const BEAST_FACTIONS := ["wolves", "spiders", "boars", "ants", "birds"]  # step 26: the boars; step 29: the gold ants
## Step 22a: the traits that went, and what each became in a save of before (save version 31); "" when it went for
## good (a new common trait is rolled in its place). OLD_TRAIT_STATS: what the old ones had added to the sheet.
const OLD_TRAITS := {"iron_lungs": "deep_breather", "iron_jaw": "stubborn", "bright": "quick_study",
	"dimwitted": "slow_but_sure", "athletic": "light_footed", "lucky": "charm_bearer", "craven": "skittish",
	"strong": "brawny", "weak": "wiry", "greedy": "grasping", "frugal": "thrifty",
	"tough": "", "frail": "", "quick": "", "slow": "", "clumsy": ""}
const OLD_TRAIT_STATS := {"tough": {"max_hp": 5}, "frail": {"max_hp": -5}, "iron_lungs": {"max_ap": 1}}
## Step 22a: the traits' own rules (draft numbers, to tune in play).
const GRUDGE_HIT := 10            # Grudge-keeper: to hit against the faction that last wounded them
const GRUDGE_RESOLVE := -5        # ... and Resolve against any other
const HOME_RESOLVE := 5           # Homesick: Resolve in their home region
const HOMESICK_DAYS := 20         # ... days away before the mood sinks
const LONE_WOLF_DEFENSE := 5      # Lone wolf: + with no ally next to them, - with LONE_WOLF_CROWD or more
const LONE_WOLF_CROWD := 2
const SHOULDER_DEFENSE := 3       # Shoulder to shoulder: Defense per ally next to them, up to SHOULDER_DEFENSE_MAX
const SHOULDER_DEFENSE_MAX := 9
const SHOULDER_ALONE_RESOLVE := -10
const SKITTISH_DODGE := 10        # Skittish: less to hit them with free attacks
const THRIFTY_GOLD := 2000        # Thrifty: the company's gold that worries them

## In a town whose people are of this race, it shows up in the tavern this many times more.
const FAVORED_RACE_MULT := 4
## Gallop (centaurs): free tiles at the start of each turn.
const GALLOP_FREE_STEPS := 2
## Flight (winged): maximum body armor fatigue to be able to fly (leather = 6; was weight 3 before step 19b).
const FLIGHT_MAX_ARMOR_FATIGUE := 6
## Step 19b: the fatigue pool (Combatant.max_fatigue) is Endurance minus the gear's fatigue, never below this.
const MIN_FATIGUE_POOL := 30
## Step 19c, fatigue in battle (docs/fatigue_and_injuries.md): what a tile walked (or flown, or galloped) costs; what
## comes back at the start of each of the fighter's turns, and what Catch breath gives back besides; how much of the
## fatigue built up comes off Initiative in the next round's order (half: the owner's choice, 2026-12-11).
## Step 19e (balance): 15 back a turn and the first blows' costs left a fighter who strikes every turn as fresh at the
## end as at the start (2-3% of the pool spent at a turn's start, in 54 autoplay battles); with 10 back and dearer
## blows, one who keeps swinging tires within a long battle.
const STEP_FATIGUE := 4
const FATIGUE_RECOVERY := 10
const CATCH_BREATH_RECOVERY := 15
const FATIGUE_INITIATIVE_SHARE := 0.5
## A weapon's plain blow costs this much fatigue, by its type; a two-handed melee weapon's TWO_HANDED_BLOW_FATIGUE.
## An action costs its own "fatigue", or the blow's and its "fatigue_extra" (see GameData.ACTIONS).
const FAMILY_BLOW_FATIGUE := {"dagger": 7, "sword": 10, "spear": 10, "axe": 13, "mace": 13, "bow": 8, "crossbow": 8, "natural": 8, "thrown": 8,
	"cleaver": 11, "flail": 14, "polearm": 12}  # (step 33b-2: the cleaver, the flail and the polearm)
const TWO_HANDED_BLOW_FATIGUE := 20
## Step 19d: Second wind (survivor) gives back SECOND_WIND_SHARE of the pool, once a battle, at the start of a turn
## with at least SECOND_WIND_AT of it spent. No step or blow costs less than 1 fatigue, whatever the skills.
const SECOND_WIND_AT := 0.75
const SECOND_WIND_SHARE := 0.5
## Step 19b: the weight items had before it, for the oldest saves' Initiative (version 1 and 3, whose Initiative
## was stored with the weight already taken off; see Combatant.from_dict).
const OLD_GEAR_WEIGHT := {"gambeson": 0, "leather_armor": 3, "chainmail": 6, "plate_armor": 12, "hood": 0, "helmet": 1,
	"closed_helmet": 3, "wooden_shield": 4, "reinforced_shield": 7, "buckler": 2}
## Nimble (goblins): taken off the chance to hit them with a free attack.
const NIMBLE_DODGE := 15

# ---------------------------------------------------------------- progression

## Total XP to reach each level (index = level). Maximum level = size - 1 (MAX_LEVEL). Step 18a: levels go to 99 (the
## owner, 2026-12-11) and each level keeps costing more than the one before: up to level 11 as before step 18 (each
## step 50 XP more than the last, 600 to reach 11), then 50 more again each level (650 to 12, 700 to 13 ... 5000 to
## 99: about 252,000 XP in all).
const MAX_LEVEL := 99
const XP_FIRST_LEVELS := [0, 0, 100, 250, 450, 700, 1000, 1350, 1750, 2200, 2700, 3300]
const XP_STEP_RISE := 50
static var XP_FOR_LEVEL: Array = _xp_table()


static func _xp_table() -> Array:
	var table: Array = XP_FIRST_LEVELS.duplicate()
	var step: int = int(table[-1]) - int(table[-2])
	while table.size() <= MAX_LEVEL:
		step += XP_STEP_RISE
		table.append(int(table[-1]) + step)
	return table


## Step 18a: above VETERAN_AFTER a character is a veteran: a level up raises every stat (VETERAN_RISE) instead of
## the two practised and the one picked. A skill point comes with each level up to POINT_EVERY_LEVEL_TO, then one every
## VETERAN_POINT_EVERY levels (14, 17 ... 98): 10 by level 11, 39 by 99 (the owner, 2026-12-11).
const VETERAN_AFTER := 10
const POINT_EVERY_LEVEL_TO := 11
const VETERAN_POINT_EVERY := 3
## A veteran's rise in every stat, by its Prowess stars (none, ★, ★★, ★★★), whatever the stat's scale.
const VETERAN_RISE := [[1, 1], [1, 2], [1, 3], [1, 4]]


## Whether reaching "level" brings a skill point.
static func gives_skill_point(level: int) -> bool:
	if level < 2 or level > MAX_LEVEL:
		return false
	return level <= POINT_EVERY_LEVEL_TO or (level - POINT_EVERY_LEVEL_TO) % VETERAN_POINT_EVERY == 0


## The skill points earned by the time they reach "level" (0 at level 1).
static func skill_points_by(level: int) -> int:
	var total := 0
	for l in range(2, mini(level, MAX_LEVEL) + 1):
		if gives_skill_point(l):
			total += 1
	return total


## The next level above "level" that brings a skill point (-1 if none).
static func next_point_level(level: int) -> int:
	for l in range(level + 1, MAX_LEVEL + 1):
		if gives_skill_point(l):
			return l
	return -1


## Whether reaching "level" is a veteran's level up (every stat rises, nothing to pick).
static func is_veteran_level(level: int) -> bool:
	return level > VETERAN_AFTER
## XP earned in battle: per point of damage dealt, per enemy slain and for surviving a victory.
const XP_PER_DAMAGE := 1
const XP_PER_KILL := 20
const XP_VICTORY := 20
## Each level, the wage goes up this much (an experienced mercenary charges more).
const WAGE_PER_LEVEL := 1
## Step 22c, growing by doing (docs/identity.md): each level up raises LEVEL_UP_LESSONS stats by themselves, the ones
## practised most since they last rose that way, and LEVEL_UP_PICKS more of the player's choice. LEVEL_UP_RISES: both.
const LEVEL_UP_LESSONS := 2
const LEVEL_UP_PICKS := 1
const LEVEL_UP_RISES := 3
## What practises each stat in battle, and what each one is worth (draft): a blow swung (Attack) or a shot (Aim), a
## blow or a shot that missed them (Defense, Ranged Def.), a point of damage taken and lived through (Health), a round
## begun ahead of most enemies (Initiative), a morale roll passed (Resolve), a point of fatigue spent (Endurance).
const PRACTICE_WORTH := {"max_hp": 0.5, "melee_skill": 3.0, "ranged_skill": 3.0, "melee_defense": 4.0,
	"ranged_defense": 4.0, "initiative": 2.0, "resolve": 6.0, "endurance": 0.08}
## What each stat's tooltip says of its practice: where it comes from, and how many times they did it ("%d").
const PRACTICE_FROM := {
	"max_hp": ["It comes from wounds taken and lived through.", "%d damage taken and lived through since it last rose that way."],
	"melee_skill": ["It comes from blows swung, hit or miss.", "%d blows swung since it last rose that way."],
	"ranged_skill": ["It comes from shots, hit or miss.", "%d shots since it last rose that way."],
	"melee_defense": ["It comes from blows that miss them.", "%d blows missed them since it last rose that way."],
	"ranged_defense": ["It comes from shots that miss them.", "%d shots missed them since it last rose that way."],
	"initiative": ["It comes from rounds in which they act before most enemies.", "%d rounds begun ahead of most enemies since it last rose that way."],
	"resolve": ["It comes from holding their nerve when it is tested.", "Held their nerve %d times since it last rose that way."],
	"endurance": ["It comes from the fatigue they spend.", "%d fatigue spent since it last rose that way."],
}
## The most practice a battle gives in one stat, before Prowess: a long fight teaches, farming one does not.
const PRACTICE_BATTLE_CAP := 30.0
## Prowess multiplies the practice: none, one, two and three flames.
const PROWESS_PRACTICE := [1.0, 1.5, 2.0, 3.0]
## Stats that can level up: [sheet field, name]. How much each rises comes from its Prowess (PROWESS_RISE).
const LEVEL_UP_STATS := [
	["max_hp", "Health"],
	["melee_skill", "Attack"],
	["ranged_skill", "Aim"],
	["melee_defense", "Defense"],
	["ranged_defense", "Ranged Def."],
	["initiative", "Initiative"],
	["resolve", "Resolve"],
	["endurance", "Endurance"],
]

## Prowess (step 12c, docs/characters.md): a natural gift for a stat, 1 to 3 flames (stars before step 22c; the ★ of
## these comments), that makes it rise more on a level up and gathers practice faster (PROWESS_PRACTICE). Each stat's rise by its stars, [min, max] for none, ★, ★★ and ★★★: Attack, Aim and Defense as the owner
## set them (★ 1-2, ★★ 2-3, ★★★ 3-4); the stats on bigger scales one higher, and Initiative two.
const PROWESS_RISE := {
	"max_hp": [[1, 2], [2, 3], [3, 4], [4, 5]],
	"melee_skill": [[1, 1], [1, 2], [2, 3], [3, 4]],
	"ranged_skill": [[1, 1], [1, 2], [2, 3], [3, 4]],
	"melee_defense": [[1, 1], [1, 2], [2, 3], [3, 4]],
	"ranged_defense": [[1, 2], [2, 3], [3, 4], [4, 5]],
	"initiative": [[1, 3], [2, 4], [3, 5], [4, 6]],
	"resolve": [[1, 2], [2, 3], [3, 4], [4, 5]],
	"endurance": [[1, 3], [2, 4], [3, 5], [4, 6]],  # on Initiative's scale (step 19a)
}

## A level-up stat's name ("Attack" for "melee_skill"), in English.
static func level_stat_name(stat: String) -> String:
	for entry in LEVEL_UP_STATS:
		if entry[0] == stat:
			return entry[1]
	return stat


## Endurance (step 19a, docs/fatigue_and_injuries.md): the eighth stat, the fatigue a fighter can take in a battle
## before the gear lowers it (fatigue itself comes in 19c). Rolled at birth in the background's "endurance" range (or
## the kit's), or in this one for people with neither, plus the race's "endurance" bonus; raised on level ups like
## the others. It is rolled on its own dice, so a seeded world or battle makes the same people as before.
const ENDURANCE_RANGE := [85, 100]


## The range a person's Endurance is rolled in, before the race's bonus: the kit's own, else the background's, else
## ENDURANCE_RANGE.
static func endurance_range(background_id: String, kit_id := "") -> Array:
	var kit: Dictionary = KITS.get(kit_id, {})
	if kit.has("endurance"):
		return kit["endurance"]
	return background(background_id).get("endurance", ENDURANCE_RANGE)
## How many stats a person has Prowess in, and how often (relative weights): three for most, four for one in five, five
## for one in twenty (the owner, 2026-12-12: four and five a bit rare, but possible).
const PROWESS_COUNT_WEIGHTS := {3: 75, 4: 20, 5: 5}
## How often a gift has 1, 2 or 3 stars (relative weights).
const PROWESS_STAR_WEIGHTS := [55, 32, 13]


## Rolls a person's Prowess: stat -> stars. Each stat's chance to be picked is 1 plus the background's "prowess"
## weight for it (a hunter's Aim is far likelier), never the same stat twice.
static func roll_prowess(background_id: String, rng: RandomNumberGenerator) -> Dictionary:
	var weights: Dictionary = background(background_id).get("prowess", {})
	var left: Array = PROWESS_RISE.keys()
	var out := {}
	var count := _pick_prowess_count(rng)
	for i in count:
		var total := 0
		for stat in left:
			total += 1 + int(weights.get(stat, 0))
		var roll := rng.randi() % total
		for stat in left:
			roll -= 1 + int(weights.get(stat, 0))
			if roll < 0:
				out[stat] = _pick_stars(rng)
				left.erase(stat)
				break
	return out


static func _pick_prowess_count(rng: RandomNumberGenerator) -> int:
	var total := 0
	for count in PROWESS_COUNT_WEIGHTS:
		total += int(PROWESS_COUNT_WEIGHTS[count])
	var roll := rng.randi() % total
	for count in PROWESS_COUNT_WEIGHTS:
		roll -= int(PROWESS_COUNT_WEIGHTS[count])
		if roll < 0:
			return count
	return 3


static func _pick_stars(rng: RandomNumberGenerator) -> int:
	var total := 0
	for w in PROWESS_STAR_WEIGHTS:
		total += int(w)
	var roll := rng.randi() % total
	for i in PROWESS_STAR_WEIGHTS.size():
		roll -= int(PROWESS_STAR_WEIGHTS[i])
		if roll < 0:
			return i + 1
	return 1

## Weapon types ("family" on each weapon) as the skill tree and the item lists name them.
const WEAPON_FAMILIES := {
	"sword": "Sword", "spear": "Spear", "axe": "Axe", "mace": "Blunt weapon", "dagger": "Dagger",
	"bow": "Bow", "crossbow": "Crossbow", "natural": "Natural weapon", "thrown": "Thrown weapon",
	"cleaver": "Cleaver", "flail": "Flail", "polearm": "Polearm",  # step 33b-2
}

## Step 20a-1, armor that wears down (docs/fatigue_and_injuries.md): armor is a second layer of health, its points the
## sum of every piece's "armor" (and a beast's "natural_armor", and skills). While it has points a blow is split: its
## weapon type's "through" share goes to Health, the rest wears the armor, times its "vs_armor"; once the armor is
## gone, blows land on Health whole. [through, vs_armor] by weapon type; a weapon's own "through" / "vs_armor" win.
const WEAPON_ARMOR := {
	"sword": [0.20, 1.0], "spear": [0.25, 1.0], "axe": [0.15, 1.3], "mace": [0.30, 1.3], "dagger": [0.20, 0.6],  # 33b-1: the dagger 0.40 to 0.20
	"bow": [0.15, 0.8], "crossbow": [0.35, 1.0], "natural": [0.15, 0.8], "thrown": [0.25, 1.0],
	"cleaver": [0.15, 1.1], "flail": [0.30, 1.3], "polearm": [0.20, 1.2],  # step 33b-2
}
## Step 20b, head hits (docs/fatigue_and_injuries.md, *Where a blow lands*): a hit lands on the head HEAD_HIT_MELEE% of the
## time in melee, HEAD_HIT_RANGED% for a shot, plus an action's "head_hit" (the Headsman's cut aims high); only on a body
## with a head slot (people and centaurs; not beasts nor the wagon). A head hit does HEAD_DAMAGE times the blow and meets
## the head's layer alone (the helmet's points); a body hit the body's (everything else: body armor, legs, feet, hide,
## skills).
const HEAD_HIT_MELEE := 20
const HEAD_HIT_RANGED := 15
const HEAD_DAMAGE := 1.25
## Step 20b, damage kinds: every weapon cuts, pierces or crushes (a weapon's own "kind" wins over its type's). The kind
## picks the injuries a blow can cause (step 20c) and what some skills meet (Rings that turn: cuts); how a weapon meets
## armor is its own "through" and "vs_armor" (WEAPON_ARMOR), not its kind.
const WEAPON_KINDS := {
	"sword": "cut", "axe": "cut", "mace": "blunt", "dagger": "pierce", "spear": "pierce", "bow": "pierce",
	"crossbow": "pierce", "natural": "pierce", "thrown": "pierce", "cleaver": "cut", "flail": "blunt", "polearm": "cut",
}
## Each point of "pierce" (a weapon's, a skill's, an action's) lets this much more of the blow through.
const PIERCE_THROUGH := 0.05
## Step 33b-1: Find the gap, the dagger's way past armor: all of the blow to Health, at this to hit (it did half damage).
const FIND_GAP_HIT := -20
## Step 33b-1, armor that holds (docs/cleaver_and_flail_skills.md, part 1): a layer's condition is its points now against
## its points whole, in five steps, each with a seal taken off the weapon's through share (only the difference gets to
## Health): [the least share of its points for that step, id, name, seal]. At 0 points the armor is gone and every blow
## lands whole (as before).
const ARMOR_CONDITIONS := [
	[0.8, "whole", "Whole", 0.60],
	[0.6, "scuffed", "Scuffed", 0.45],
	[0.4, "worn", "Worn", 0.30],
	[0.2, "battered", "Battered", 0.15],
	[0.0, "broken", "Broken", 0.0],
]
## Step 33b-1: every armor point was tripled (the owner, 2026-12-18), so a piece stands blows for longer. A point of a
## weapon's or a shield's durability mends as ARMOR_SCALE points of armor (Game.mend_with_tools: the same days and tools
## a piece as before), and saves of an older version have their armor wear tripled (SaveSystem).
const ARMOR_SCALE := 3
## Dent the plate: the armor points each hit of a blunt weapon wears besides. Scar tissue: the points each hit gives
## back (up to SCARS_MAX hits).
const DENT_WEAR := 12  # step 33b-1: tripled with the armor (was 4)
const SCAR_POINTS := 9  # (was 3)

## Step 20a-2, weapons and shields wear (docs/fatigue_and_injuries.md): a weapon's durability by its type (a two-handed one
## TWO_HANDED_DURABILITY more; a weapon's own "durability" wins; natural weapons never wear), a shield's in its entry.
## Each attack wears the weapon WEAPON_USE_WEAR, and a hit on armor still there ARMOR_EDGE_WEAR more (heavy armor twice
## that); a blow that misses a shield's bearer wears the shield SHIELD_MISS_WEAR (WALL_MISS_WEAR behind a Shield Wall).
## A weapon worn out does WORN_WEAPON_DAMAGE of its damage until mended; a shield worn out breaks, and is gone.
const WEAPON_DURABILITY := {"sword": 60, "spear": 50, "axe": 50, "mace": 70, "dagger": 40, "bow": 50, "crossbow": 60, "thrown": 30,
	"cleaver": 45, "flail": 55, "polearm": 50}
const TWO_HANDED_DURABILITY := 20
const WEAPON_USE_WEAR := 1
const ARMOR_EDGE_WEAR := 1
const SHIELD_MISS_WEAR := 1
const WALL_MISS_WEAR := 2
const WORN_WEAPON_DAMAGE := 0.75

## Step 20a-3, the armor branches' numbers (first guesses): Only a scratch's margin and share, Well
## oiled's wear, Rings that turn's through less, Iron hide's points, Like hitting an anvil's fatigue, Arrows glance off's share,
## The last plate's most a hit takes (of the Health).
## Step 35a (docs/armor_by_weight.md): a fighter's **Load** is the weight (`fatigue`) of the armor in these slots. The armor
## branches work by it: Light at full up to LOAD_LIGHT_MAX, Medium from there to LOAD_HEAVY_MIN - 1, Heavy from
## LOAD_HEAVY_MIN; each band widened on both sides by the fighter's Room, (Endurance - 100) / ROOM_STEP within
## ±ROOM_MAX (strength gives room: it only widens as they grow); outside it a skill fades over LOAD_FADE, to nothing.
const LOAD_SLOTS := ["chest", "head", "legs", "feet", "barding", "hooves", "hands"]
const LOAD_LIGHT_MAX := 21  # step 35b: 25 and 43 at first; moved so the Quality kits fall where they look (the owner)
const LOAD_HEAVY_MIN := 36
const LOAD_FADE := 10
## Step 36a (docs/hiding_and_surprise.md): from how many tiles away somebody lying low is seen, by the band their Load falls in; a tile
## more on a road; a tile less for those who know how (HIDE_TRAITS: trait -> the ground it counts on; HIDE_BACKGROUNDS and HIDE_KITS
## anywhere) and another at night. Never under 1.
const HIDE_DISTANCE := {"light": 2, "medium": 3, "heavy": 5}
const HIDE_TRAITS := {"woods_wise": "forest", "hill_bred": "hills"}
const HIDE_BACKGROUNDS := ["thief"]
const HIDE_KITS := ["poacher"]
## The actions that do not give away whoever lies low (moving, striking and every other action do).
const QUIET_ACTIONS := ["lie_low", "catch_breath", "use_bag", "bind_the_wound"]
## Step 36b, the first blow from hiding, at someone whose side does not see it coming (Battle.from_hiding): more to hit, that share more
## damage, no parry, and a hit tests their Resolve as a wound below half their Health does.
const SURPRISE_HIT := 15
const SURPRISE_DAMAGE := 0.5  # (step 36f: 0.25 went mostly into armor, and an ambush paid nobody)
## A blow by hand still surprises at the end of a rush of so many tiles out of hiding (the owner, 2026-12-22); a shot only from hiding.
const RUSH_FROM_HIDING := 3
const ROOM_STEP := 5
const ROOM_MAX := 5
const LOAD_BANDS := ["light", "medium", "heavy"]
## Step 35b, Rhythm (the owner's pick for the light, 2026-12-21; a free gift of the light Load at first, then made the Light
## tree's tier-2 skill in Not yet touched's place, the owner: "a free buff for the sake of it"): every attack that misses them
## adds a beat, up to RHYTHM_MOST; each beat is +RHYTHM_DEFENSE to both Defenses, times the skill's strength, until an attack
## lands on them.
const RHYTHM_DEFENSE := 3
const RHYTHM_MOST := 5
## Step 35b (the owner, 2026-12-21: the trees buffed, not free gifts): A step aside's opening, Quick reflexes' first strike, Spread
## the blow's times a battle, Rings that turn's less for a thrust.
const STEP_ASIDE_OPENING := 10
const FIRST_STRIKE := 0.10
const SPREAD_TIMES := 2
const RINGS_LESS_THRUST := 0.10
const SCRATCH_MARGIN := 15
const SCRATCH_SHARE := 0.5
const OILED_WEAR := 2.0 / 3.0
const RINGS_LESS := 0.20
const IRON_HIDE_SHARE := 1.15
const ANVIL_FATIGUE := 4
const GLANCE_SHARE := 2.0 / 3.0
const LAST_PLATE_MOST := 0.25

## Skill tree: skill points come with the levels (gives_skill_point). Skills sit in branches of up to 8 tiers
## (step 18a); a tier opens at its level in SKILL_TIER_LEVELS, and nothing else gates it (step 12d). The weapon types'
## branches (step 18b), the fighting styles' (18c, 18d) and the roles' (18f) have all eight; the two armors', the
## backgrounds' and the races' (18g) have theirs of before: tiers 1, 3 and 5 (levels 2, 4, 6).
## A branch's "when" says what turns its skills' "mods" on:
##   a weapon family or a list of them (wielding that type of weapon), "light" / "heavy" (wearing that body armor;
##   none counts as light), "shield" (carrying one) or "" (always).
##   (step 18c) "two_handed" (a two-handed melee weapon), "free_hand" (a one-handed melee weapon, the other hand empty),
##   (step 18d) "two_weapons" (one in each hand).
## "group" places the branch on the tree screen; "hint" is its tooltip.
const SKILL_TIER_LEVELS := [2, 3, 4, 5, 6, 7, 9, 11]
## Step 18a: the tree's shape. A recruit draws POOL_BRANCHES_RANGE whole basic branches (their background's
## "pool_branches" when it has one), its suggested "branches" POOL_SUGGESTED_WEIGHT times as likely, besides their
## background's and race's skills. SKILL_TREE_VERSION goes up whenever the tree is reworked: a saved company member
## whose skills were learned on an older tree gets every point back and draws a new pool (Combatant.reset_skills).
const POOL_BRANCHES_RANGE := [3, 5]
const POOL_SUGGESTED_WEIGHT := 3
const SKILL_TREE_VERSION := 11  # step 33b-2: the Cleavers, Flails and Polearms branches
## What a skill did to the sheet once and no longer does, undone when a save of an older tree gives the points back:
## skill -> [the first tree without it, {stat: amount}] (Combatant.from_dict). Second wind's Health went with step 18f, the
## backgrounds' and the dwarves' with 18g.
const OLD_SKILL_STATS := {"second_wind": [7, {"max_hp": 10}], "field_hand": [8, {"max_hp": 5}], "broad_shoulders": [8, {"max_hp": 5}],
	"iron_chin": [8, {"max_hp": 5}], "soot_and_sweat": [8, {"max_hp": 5}], "iron_constitution": [8, {"max_hp": 10}]}
const SKILL_GROUPS := {"weapons": "Weapons", "styles": "Fighting styles", "armor": "Armor", "roles": "Roles", "calling": "Background", "heritage": "Race", "animals": "Animals"}
const SKILL_BRANCHES := {
	"swords": {"name": "Swords", "group": "weapons", "when": "sword", "hint": "Works while wielding a sword."},
	"spears": {"name": "Spears", "group": "weapons", "when": "spear", "hint": "Works while wielding a spear."},
	"axes": {"name": "Axes", "group": "weapons", "when": "axe", "hint": "Works while wielding an axe."},
	"maces": {"name": "Maces and hammers", "group": "weapons", "when": "mace", "hint": "Works while wielding a club, mace or hammer."},
	# Step 33b-2: the cleaver, the flail and the polearm, types of their own (docs/cleaver_and_flail_skills.md); their
	# pictures borrowed from the axes', maces' and spears' until painted.
	"cleavers": {"name": "Cleavers", "group": "weapons", "when": "cleaver", "hint": "Works while wielding a cleaver, a falchion or a great cleaver."},
	"flails": {"name": "Flails", "group": "weapons", "when": "flail", "hint": "Works while wielding a flail."},
	"polearms": {"name": "Polearms", "group": "weapons", "when": "polearm", "hint": "Works while wielding a polearm: a bill, a glaive, a halberd."},
	"daggers": {"name": "Daggers", "group": "weapons", "when": "dagger", "hint": "Works while wielding a dagger or a knife."},
	"bows": {"name": "Bows", "group": "weapons", "when": "bow", "hint": "Works while wielding a bow."},
	"crossbows": {"name": "Crossbows", "group": "weapons", "when": "crossbow", "hint": "Works while wielding a crossbow."},
	# The ways of fighting (step 18c), by what both hands hold.
	"shields": {"name": "Shields", "group": "styles", "when": "shield", "hint": "The shield as a wall, for defense. Works while carrying a shield."},
	"shield_and_steel": {"name": "Shield and steel", "group": "styles", "when": "shield", "hint": "Weapon and shield together, attack and defense both. Works while carrying a shield."},
	"two_handed": {"name": "Two-handed", "group": "styles", "when": "two_handed", "hint": "Works while wielding a two-handed melee weapon (not a bow or a crossbow)."},
	"duelist": {"name": "Free hand", "group": "styles", "when": "free_hand", "hint": "A one-handed weapon and nothing in the other hand: all for the attack. Works while wielding a one-handed melee weapon with no shield."},
	"two_weapons": {"name": "Two weapons", "group": "styles", "when": "two_weapons", "hint": "Any skill of this branch teaches them to carry a one-handed weapon in the left hand too: its actions join the battle bar. Works while holding two weapons."},
	"light_armor": {"name": "Light armor", "group": "armor", "when": "light", "hint": "Works at a light Load (the weight of all the armor worn): in full up to 21, fading to nothing by 31; a strong fighter has more room."},
	"medium_armor": {"name": "Medium armor", "group": "armor", "when": "medium", "hint": "Works at a medium Load (the weight of all the armor worn): in full from 22 to 35, fading 10 either side; a strong fighter has more room."},
	"heavy_armor": {"name": "Heavy armor", "group": "armor", "when": "heavy", "hint": "Works at a heavy Load (the weight of all the armor worn): in full from 36, fading to nothing 10 below; a strong fighter has more room."},
	"vanguard": {"name": "Vanguard", "group": "roles", "when": "", "hint": "The front line: takes the blows and holds the enemy. Always works."},
	"skirmisher": {"name": "Skirmisher", "group": "roles", "when": "", "hint": "Hits where it hurts and slips away. Always works."},
	"veteran": {"name": "Veteran", "group": "roles", "when": "", "hint": "Experience and nerve; leads the others. Always works."},
	"survivor": {"name": "Survivor", "group": "roles", "when": "", "hint": "Lives through what kills others. Always works."},
	"leadership": {"name": "Leadership", "group": "roles", "when": "", "hint": "Keeps the line together. Always works."},
	"footwork": {"name": "On the move", "group": "roles", "when": "", "hint": "Light on the feet. Always works."},
	# ---- Background skills (step 12e): only someone of that background sees and learns them ("background").
	"bg_farmer": {"name": "Farmer", "group": "calling", "when": "", "background": "farmer", "hint": "Only someone of this background learns these. Always works."},
	"bg_fisherman": {"name": "Fisherman", "group": "calling", "when": "", "background": "fisherman", "hint": "Only someone of this background learns these. Always works."},
	"bg_hunter": {"name": "Hunter", "group": "calling", "when": "", "background": "hunter", "hint": "Only someone of this background learns these. Always works."},
	"bg_woodcutter": {"name": "Woodcutter", "group": "calling", "when": "", "background": "woodcutter", "hint": "Only someone of this background learns these. Always works."},
	"bg_miller": {"name": "Miller", "group": "calling", "when": "", "background": "miller", "hint": "Only someone of this background learns these. Always works."},
	"bg_blacksmith": {"name": "Blacksmith", "group": "calling", "when": "", "background": "blacksmith", "hint": "Only someone of this background learns these. Always works."},
	"bg_shepherd": {"name": "Shepherd", "group": "calling", "when": "", "background": "shepherd", "hint": "Only someone of this background learns these. Always works."},
	"bg_rat_catcher": {"name": "Rat-catcher", "group": "calling", "when": "", "background": "rat_catcher", "hint": "Only someone of this background learns these. Always works."},
	"bg_thief": {"name": "Thief", "group": "calling", "when": "", "background": "thief", "hint": "Only someone of this background learns these. Always works."},
	"bg_reaver": {"name": "Reaver", "group": "calling", "when": "", "background": "reaver", "hint": "Only someone of this background learns these. Always works."},
	"bg_turncloak": {"name": "Turncloak", "group": "calling", "when": "", "background": "turncloak", "hint": "Only someone of this background learns these. Always works."},
	"bg_watchman": {"name": "Watchman", "group": "calling", "when": "", "background": "watchman", "hint": "Only someone of this background learns these. Always works."},
	"bg_monk": {"name": "Monk", "group": "calling", "when": "", "background": "monk", "hint": "Only someone of this background learns these. Always works."},
	"bg_border_veteran": {"name": "Border veteran", "group": "calling", "when": "", "background": "border_veteran", "hint": "Only someone of this background learns these. Always works."},
	"bg_castle_guard": {"name": "Castle guard", "group": "calling", "when": "", "background": "castle_guard", "hint": "Only someone of this background learns these. Always works."},
	"bg_free_lance": {"name": "Free lance", "group": "calling", "when": "", "background": "free_lance", "hint": "Only someone of this background learns these. Always works."},
	"bg_barrow_warden": {"name": "Barrow-warden", "group": "calling", "when": "", "background": "barrow_warden", "hint": "Only someone of this background learns these. Always works."},
	"bg_fair_champion": {"name": "Fair champion", "group": "calling", "when": "", "background": "fair_champion", "hint": "Only someone of this background learns these. Always works."},
	"bg_trapper": {"name": "Trapper", "group": "calling", "when": "", "background": "trapper", "hint": "Only someone of this background learns these. Always works."},
	"bg_drover": {"name": "Drover", "group": "calling", "when": "", "background": "drover", "hint": "Only someone of this background learns these. Always works."},
	"bg_charcoal_burner": {"name": "Charcoal burner", "group": "calling", "when": "", "background": "charcoal_burner", "hint": "Only someone of this background learns these. Always works."},
	"bg_tunnel_digger": {"name": "Tunnel-digger", "group": "calling", "when": "", "background": "tunnel_digger", "hint": "Only someone of this background learns these. Always works."},
	"bg_stone_keeper": {"name": "Stone-keeper", "group": "calling", "when": "", "background": "stone_keeper", "hint": "Only someone of this background learns these. Always works."},
	"bg_bargeman": {"name": "Bargeman", "group": "calling", "when": "", "background": "bargeman", "hint": "Only someone of this background learns these. Always works."},
	"bg_steppe_runner": {"name": "Steppe runner", "group": "calling", "when": "", "background": "steppe_runner", "hint": "Only someone of this background learns these. Always works."},
	"bg_cliff_lookout": {"name": "Cliff lookout", "group": "calling", "when": "", "background": "cliff_lookout", "hint": "Only someone of this background learns these. Always works."},
	"bg_vineyard_hand": {"name": "Vineyard hand", "group": "calling", "when": "", "background": "vineyard_hand", "hint": "Only someone of this background learns these. Always works."},
	"bg_salt_boiler": {"name": "Salt-boiler", "group": "calling", "when": "", "background": "salt_boiler", "hint": "Only someone of this background learns these. Always works."},
	"bg_mummer": {"name": "Mummer", "group": "calling", "when": "", "background": "mummer", "hint": "Only someone of this background learns these. Always works."},
	"bg_herbalist": {"name": "Herbalist", "group": "calling", "when": "", "background": "herbalist", "hint": "Only someone of this background learns these. Always works."},
	"bg_houndsman": {"name": "Houndsman", "group": "calling", "when": "", "background": "houndsman", "hint": "Only someone of this background learns these. Always works."},
	"bg_bear_leader": {"name": "Bear-leader", "group": "calling", "when": "", "background": "bear_leader", "hint": "Only someone of this background learns these. Always works."},
	# Step 43d: beside each one's own two, for those who know animals ("backgrounds": any of these).
	"handling": {"name": "Handling", "group": "calling", "when": "", "backgrounds": ["hunter", "trapper", "houndsman", "bear_leader"], "hint": "Only hunters, trappers, houndsmen and bear-leaders learn these: they make whatever animal they lead worth more. Always works."},
	# ---- Race skills (step 12e): only someone of that race sees and learns them ("race").
	"race_human": {"name": "Human", "group": "heritage", "when": "", "race": "human", "hint": "Only someone of this race learns these. Always works."},
	"race_dwarf": {"name": "Dwarf", "group": "heritage", "when": "", "race": "dwarf", "hint": "Only someone of this race learns these. Always works."},
	"race_elf": {"name": "Elf", "group": "heritage", "when": "", "race": "elf", "hint": "Only someone of this race learns these. Always works."},
	"race_centaur": {"name": "Centaur", "group": "heritage", "when": "", "race": "centaur", "hint": "Only someone of this race learns these. Always works."},
	"race_winged": {"name": "Winged", "group": "heritage", "when": "", "race": "winged", "hint": "Only someone of this race learns these. Always works."},
	# Step 23e: the beasts' own, given by their kits ("skills"); no company member is a beast, so nobody else learns them.
	"beast": {"name": "Beast", "group": "heritage", "when": "", "race": "beast", "hint": "Only beasts have these, from birth. Always works."},
	# Step 38f: the undead's, given by their kits only (Combatant._kit_can_pick).
	"undead": {"name": "Undead", "group": "heritage", "when": "", "race": "skeleton", "icon": "undead_branch", "hint": "Only the undead have these, from the grave. Always works."},
	"orc": {"name": "Orc", "group": "heritage", "when": "", "race": "orc", "hint": "Only orcs have these, from birth. Always works."},  # step 23e-3
	"goblin": {"name": "Goblin", "group": "heritage", "when": "", "race": "goblin", "icon": "goblin_branch", "hint": "Only goblins have these, from birth. Always works."},  # step 38h
	# Step 43c: what the company's animals learn (Pets): two branches for every kind, and one of each kind's own ("kits"). Nobody else has them.
	"pet_bond": {"name": "Bond", "group": "animals", "when": "", "kits": ["war_dog", "bull_mastiff", "elkhound", "wolfhound", "steppe_sheepdog", "war_hog", "caracal", "mine_badger", "white_hound", "hunting_eagle", "coursers", "tame_wolf", "tame_boar",
		"tame_spider", "tame_ant", "tame_warg", "tame_great_boar", "tame_spitter", "tame_ant_soldier"], "hint": "What grows between an animal and whoever leads it. Any animal learns these. Always works."},
	"pet_drill": {"name": "Drill", "group": "animals", "when": "", "kits": ["war_dog", "bull_mastiff", "elkhound", "wolfhound", "steppe_sheepdog", "war_hog", "caracal", "mine_badger", "white_hound", "hunting_eagle", "coursers"], "hint": "What the training yard teaches. Any animal learns these. Always works."},
	"pet_war_dog": {"name": "War dog", "group": "animals", "when": "", "kits": ["war_dog"], "hint": "Only this breed learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_bull_mastiff": {"name": "Bull mastiff", "group": "animals", "when": "", "kits": ["bull_mastiff"], "hint": "Only this breed learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_elkhound": {"name": "Elkhound", "group": "animals", "when": "", "kits": ["elkhound"], "hint": "Only this breed learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_wolfhound": {"name": "Wolfhound", "group": "animals", "when": "", "kits": ["wolfhound"], "hint": "Only this breed learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_steppe_sheepdog": {"name": "Steppe sheepdog", "group": "animals", "when": "", "kits": ["steppe_sheepdog"], "hint": "Only this breed learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_war_hog": {"name": "War hog", "group": "animals", "when": "", "kits": ["war_hog"], "hint": "Only this breed learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_caracal": {"name": "Caracal", "group": "animals", "when": "", "kits": ["caracal"], "hint": "Only this breed learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_mine_badger": {"name": "Mine badger", "group": "animals", "when": "", "kits": ["mine_badger"], "hint": "Only this breed learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_white_hound": {"name": "White hound", "group": "animals", "when": "", "kits": ["white_hound"], "hint": "Only this breed learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_hunting_eagle": {"name": "Hunting eagle", "group": "animals", "when": "", "kits": ["hunting_eagle"], "hint": "Only this breed learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_coursers": {"name": "Coursers", "group": "animals", "when": "", "kits": ["coursers"], "hint": "Only this breed learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	# Step 43d: the tamed ones have Bond and their own; nobody has drilled them.
	"pet_tame_wolf": {"name": "Wolf", "group": "animals", "when": "", "kits": ["tame_wolf"], "hint": "Only this kind learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_tame_boar": {"name": "Boar", "group": "animals", "when": "", "kits": ["tame_boar"], "hint": "Only this kind learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	# Step 43e: the monsters'.
	"pet_tame_spider": {"name": "Spider", "group": "animals", "when": "", "kits": ["tame_spider"], "hint": "Only this kind learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_tame_ant": {"name": "Gold ant", "group": "animals", "when": "", "kits": ["tame_ant"], "hint": "Only this kind learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_tame_warg": {"name": "Warg", "group": "animals", "when": "", "kits": ["tame_warg"], "hint": "Only this kind learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_tame_great_boar": {"name": "Great boar", "group": "animals", "when": "", "kits": ["tame_great_boar"], "hint": "Only this kind learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_tame_spitter": {"name": "Spitting spider", "group": "animals", "when": "", "kits": ["tame_spitter"], "hint": "Only this kind learns these: they better its own gifts and actions, and the last is an action more. Always works."},
	"pet_tame_ant_soldier": {"name": "Gold-ant soldier", "group": "animals", "when": "", "kits": ["tame_ant_soldier"], "hint": "Only this kind learns these: they better its own gifts and actions, and the last is an action more. Always works."},
}

## Skills: "branch", "tier" (1 to 8), name and description. "mods" are bonuses that count while the
## branch works (see Combatant.skill_mod): hit, free_hit, flank_hit (to hit; free attacks; against a
## target an ally already stands next to), damage, pierce (armor ignored), attack_ap, defense,
## ranged_defense, armor, initiative, resolve, free_steps (free tiles each turn), shield_wall (extra
## Shield Wall bonus), shield_cut (% of the target's shield ignored) and guard (Defense for adjacent allies).
## "acts" (step 18b) make single actions better while the branch works (Combatant.act_mod): by action id, or "plain" (the
## weapon's own blow, free attacks too), each with "ap", "hit", "cooldown", "damage" (added to the multiplier), "add"
## (points of damage), "pierce", "range", "ap_lost" (what a daze or a sweep takes), "fatigue", and Parry's "bonus" and "arrows".
## Skills with neither have their own rules (search for has_skill("...") and knows("...")).
const SKILLS := {
	# ---- The weapon branches (step 18b): eight tiers each, in one rhythm: the plain blow surer, less fatigue, the
	# weapon's own action better, every blow surer, that action better again, the third action (its skill and its
	# GameData.ACTIONS entry share the id), the plain blow stronger, and a mastery. First guesses, for 18h to balance.
	# Swords
	"sword_drills": {"branch": "swords", "tier": 1, "name": "Sword drills", "desc": "+5 to hit with the Slash.", "acts": {"plain": {"hit": 5}}},
	"loose_wrist": {"branch": "swords", "tier": 2, "name": "Loose wrist", "desc": "Every attack with a sword costs 2 fatigue less.", "mods": {"blow_fatigue": -2}},
	"quick_guard": {"branch": "swords", "tier": 3, "name": "Quick guard", "desc": "Parry and the Headsman's cut cost 1 AP less.", "acts": {"parry": {"ap": -1}, "overhead_cut": {"ap": -1}}},
	"true_edge": {"branch": "swords", "tier": 4, "name": "True edge", "desc": "+5 to hit with every sword attack.", "mods": {"hit": 5}},
	"whole_blade": {"branch": "swords", "tier": 5, "name": "The whole blade", "desc": "Parry gives 5% more and turns arrows aside too; the Headsman's cut hits 10% more often.", "acts": {"parry": {"bonus": 5, "arrows": 1}, "overhead_cut": {"hit": 10}}},
	"answering_steel": {"branch": "swords", "tier": 6, "name": "Answering steel", "desc": "Opens the Answering steel action with any sword: a stance in which the first blow that misses them is answered with a free attack."},
	"flurry": {"branch": "swords", "tier": 7, "name": "Quick blade", "desc": "Every attack with a sword costs 1 AP less.", "mods": {"attack_ap": -1}},
	"sword_song": {"branch": "swords", "tier": 8, "name": "Sword song", "desc": "Each hit with a sword gives +5 Defense until their next turn, up to +15. Answering steel answers every blow that misses, not only the first."},
	# Spears
	"spear_drills": {"branch": "spears", "tier": 1, "name": "Spear drills", "desc": "+5 to hit with the Thrust.", "acts": {"plain": {"hit": 5}}},
	"steady_shaft": {"branch": "spears", "tier": 2, "name": "Steady shaft", "desc": "Every attack with a spear costs 2 fatigue less.", "mods": {"blow_fatigue": -2}},
	"heel_on_the_shaft": {"branch": "spears", "tier": 3, "name": "Heel on the shaft", "desc": "The Levelled spear and the Sweep cost 1 AP less.", "acts": {"spearwall": {"ap": -1}, "sweep": {"ap": -1}}},
	"eye_for_distance": {"branch": "spears", "tier": 4, "name": "Eye for distance", "desc": "+5 to hit with every spear attack.", "mods": {"hit": 5}},
	"keep_at_bay": {"branch": "spears", "tier": 5, "name": "Keep at bay", "desc": "Free attacks with a spear, the Levelled spear's too, hit 15% more often; a Sweep costs its target 1 AP more.", "mods": {"free_hit": 15}, "acts": {"sweep": {"ap_lost": 1}}},
	"stake_down": {"branch": "spears", "tier": 6, "name": "Stake down", "desc": "Opens the Stake down action with any spear: a hit pins the target to the ground, unable to move on its next turn."},
	"driven_point": {"branch": "spears", "tier": 7, "name": "Driven point", "desc": "+3 damage with the Thrust.", "acts": {"plain": {"add": 3}}},
	"hedge_of_points": {"branch": "spears", "tier": 8, "name": "Hedge of points", "desc": "The first enemy to step into the spear's reach between their turns draws a free attack, with no stance taken. Stake down waits 1 turn less.", "acts": {"stake_down": {"cooldown": -1}}},
	# Axes
	"axe_drills": {"branch": "axes", "tier": 1, "name": "Axe drills", "desc": "+5 to hit with the Chop and the Downward strike.", "acts": {"plain": {"hit": 5}}},
	"let_the_weight_work": {"branch": "axes", "tier": 2, "name": "Let the weight work", "desc": "Every attack with an axe costs 3 fatigue less.", "mods": {"blow_fatigue": -3}},
	"crooked_bite": {"branch": "axes", "tier": 3, "name": "Crooked bite", "desc": "Hook shield and the Roundhouse hit 10% more often.", "acts": {"hook_shield": {"hit": 10}, "roundhouse": {"hit": 10}}},
	"fellers_eye": {"branch": "axes", "tier": 4, "name": "Feller's eye", "desc": "+5 to hit with every axe attack.", "mods": {"hit": 5}},
	"hew": {"branch": "axes", "tier": 5, "name": "Hew", "desc": "Hook shield and the Roundhouse can be used every turn. Against their axe, the target's shield defends only half.", "mods": {"shield_cut": 50}, "acts": {"hook_shield": {"cooldown": -1}, "roundhouse": {"cooldown": -1}}},
	"make_kindling": {"branch": "axes", "tier": 6, "name": "Make kindling", "desc": "Opens the Make kindling action with any axe: a hit splits the target's shield, which defends only half for the rest of the battle."},
	"cleave": {"branch": "axes", "tier": 7, "name": "Deep bite", "desc": "+3 damage with the Chop and the Downward strike.", "acts": {"plain": {"add": 3}}},
	"carry_through": {"branch": "axes", "tier": 8, "name": "Carry through", "desc": "Once a turn, an axe blow that brings someone down swings on into another enemy next to them, a free attack."},
	# Maces and hammers
	"mace_drills": {"branch": "maces", "tier": 1, "name": "Mace drills", "desc": "+5 to hit with the Bash.", "acts": {"plain": {"hit": 5}}},
	"falling_weight": {"branch": "maces", "tier": 2, "name": "Falling weight", "desc": "Every attack with a blunt weapon costs 3 fatigue less.", "mods": {"blow_fatigue": -3}},
	"bell_ringer": {"branch": "maces", "tier": 3, "name": "Bell-ringer", "desc": "Ring the helm costs 1 AP less.", "acts": {"daze": {"ap": -1}}},
	"heavy_hand": {"branch": "maces", "tier": 4, "name": "Heavy hand", "desc": "+5 to hit with every attack of a blunt weapon.", "mods": {"hit": 5}},
	"long_echo": {"branch": "maces", "tier": 5, "name": "Long echo", "desc": "Ring the helm costs its target 1 AP more and waits 1 turn less.", "acts": {"daze": {"ap_lost": 1, "cooldown": -1}}},
	"break_their_nerve": {"branch": "maces", "tier": 6, "name": "Break their nerve", "desc": "Opens the Break their nerve action with any blunt weapon: on a hit, the target holds on to its nerve or loses a step of morale."},
	"bruiser": {"branch": "maces", "tier": 7, "name": "Bruiser", "desc": "+3 damage with the Bash.", "acts": {"plain": {"add": 3}}},
	"dent_the_plate": {"branch": "maces", "tier": 8, "name": "Dent the plate", "desc": "Each hit with a blunt weapon wears the target's armor 12 points more."},
	# Daggers
	"knife_drills": {"branch": "daggers", "tier": 1, "name": "Knife drills", "desc": "+5 to hit with the Stab.", "acts": {"plain": {"hit": 5}}},
	"light_hand": {"branch": "daggers", "tier": 2, "name": "Light hand", "desc": "Every attack with a dagger costs 2 fatigue less.", "mods": {"blow_fatigue": -2}},
	"seam_finder": {"branch": "daggers", "tier": 3, "name": "Seam-finder", "desc": "Find the gap hits 10% more often.", "acts": {"find_the_gap": {"hit": 10}}},
	"close_work": {"branch": "daggers", "tier": 4, "name": "Close work", "desc": "+5 to hit with every dagger attack.", "mods": {"hit": 5}},
	"between_the_plates": {"branch": "daggers", "tier": 5, "name": "Between the plates", "desc": "Find the gap loses only 10 to hit instead of 20, and can be used every turn.", "acts": {"find_the_gap": {"hit": 10, "cooldown": -1}}},
	"last_kindness": {"branch": "daggers", "tier": 6, "name": "Last kindness", "desc": "Opens the Last kindness action with any dagger: double damage to whoever is reeling, staked down or below a quarter of their Health; half to anyone else."},
	"quick_stab": {"branch": "daggers", "tier": 7, "name": "Quick stab", "desc": "Every attack with a dagger costs 1 AP less.", "mods": {"attack_ap": -1}},
	"knife_and_smoke": {"branch": "daggers", "tier": 8, "name": "Knife and smoke", "desc": "After a hit with a dagger, enemies next to them get no free attack when they step away, until their next turn. Last kindness doubles against anyone below half Health."},
	# Bows
	"bow_drills": {"branch": "bows", "tier": 1, "name": "Bow drills", "desc": "+5 to hit with a bow's plain shot.", "acts": {"plain": {"hit": 5}}},
	"easy_draw": {"branch": "bows", "tier": 2, "name": "Easy draw", "desc": "Every shot with a bow costs 2 fatigue less.", "mods": {"blow_fatigue": -2}},
	"held_string": {"branch": "bows", "tier": 3, "name": "Held string", "desc": "The Aimed shot costs 1 AP less.", "acts": {"aimed_shot": {"ap": -1}}},
	"deadeye": {"branch": "bows", "tier": 4, "name": "Deadeye", "desc": "+5 to hit with every bow shot.", "mods": {"hit": 5}},
	"arcing_shot": {"branch": "bows", "tier": 5, "name": "Arcing shot", "desc": "People in the way do not hinder their arrows, and the Aimed shot hits 5% more often.", "acts": {"aimed_shot": {"hit": 5}}},
	"rain_of_arrows": {"branch": "bows", "tier": 6, "name": "Rain of arrows", "desc": "Opens the Rain of arrows action with any bow: shoots at everyone on a tile and next to it, friends too."},
	"soft_marks": {"branch": "bows", "tier": 7, "name": "Soft marks", "desc": "+3 damage with a bow: most of it lands on Health against little or no armor.", "mods": {"damage": 3}},
	"eagle_eye": {"branch": "bows", "tier": 8, "name": "Eagle eye", "desc": "Bows reach 1 tile farther and lose only half the accuracy with distance. Their Rain of arrows spares friends."},
	# Crossbows
	"crossbow_drills": {"branch": "crossbows", "tier": 1, "name": "Crossbow drills", "desc": "+5 to hit with a crossbow's plain shot.", "acts": {"plain": {"hit": 5}}},
	"steady_crank": {"branch": "crossbows", "tier": 2, "name": "Steady crank", "desc": "Every shot with a crossbow costs 2 fatigue less.", "mods": {"blow_fatigue": -2}},
	"near_enough": {"branch": "crossbows", "tier": 3, "name": "Near enough", "desc": "Point blank reaches enemies 3 tiles away too.", "acts": {"point_blank": {"range": 1}}},
	"rested_stock": {"branch": "crossbows", "tier": 4, "name": "Rested stock", "desc": "+5 to hit with every crossbow shot.", "mods": {"hit": 5}},
	"into_the_breastplate": {"branch": "crossbows", "tier": 5, "name": "Into the breastplate", "desc": "Point blank does a quarter more damage and 10% more of it goes through armor.", "acts": {"point_blank": {"damage": 0.25, "pierce": 2}}},
	"bolt_through": {"branch": "crossbows", "tier": 6, "name": "Bolt through", "desc": "Opens the Bolt through action with any crossbow: a bolt that hits goes on to the enemy behind."},
	"heavy_bolts": {"branch": "crossbows", "tier": 7, "name": "Heavy bolts", "desc": "A crossbow's bolts let 15% more of the blow through armor.", "mods": {"pierce": 3}},
	"dug_in": {"branch": "crossbows", "tier": 8, "name": "Dug in", "desc": "On a turn in which they have not moved, crossbow shots hit 15% more often. Bolt through goes on to a third enemy."},
	# Cleavers (step 33b-2, docs/cleaver_and_flail_skills.md)
	"butchers_hand": {"branch": "cleavers", "tier": 1, "name": "Butcher's hand", "desc": "+5 to hit with the Chop.", "acts": {"plain": {"hit": 5}}},
	"swing_from_the_shoulder": {"branch": "cleavers", "tier": 2, "name": "Swing from the shoulder", "desc": "Every attack with a cleaver costs 2 fatigue less.", "mods": {"blow_fatigue": -2}},
	"find_the_meat": {"branch": "cleavers", "tier": 3, "name": "Find the meat", "desc": "Open the wound costs 1 AP less and loses only 5 to hit.", "acts": {"open_the_wound": {"ap": -1, "hit": 5}}},
	"steady_chopping": {"branch": "cleavers", "tier": 4, "name": "Steady chopping", "desc": "+5 to hit with every cleaver attack.", "mods": {"hit": 5}},
	"let_it_run": {"branch": "cleavers", "tier": 5, "name": "Let it run", "desc": "Their grievous wounds open from 4 Health into flesh, not 6, and bleed a turn longer. Open the wound can be used every turn.", "acts": {"open_the_wound": {"cooldown": -1}}},
	"hack_away": {"branch": "cleavers", "tier": 6, "name": "Hack away", "desc": "Opens the Hack away action with any cleaver: two chops in one action, for the blow's AP and 2 more, each 10% less sure; the second at another enemy next to them if the first one falls."},
	"heavy_spine": {"branch": "cleavers", "tier": 7, "name": "Heavy spine", "desc": "+3 damage with the Chop.", "acts": {"plain": {"add": 3}}},
	"the_butchers_block": {"branch": "cleavers", "tier": 8, "name": "The butcher's block", "desc": "Their cleaver does a quarter more damage to anyone who is bleeding. Hack away waits 1 turn less.", "acts": {"hack_away": {"cooldown": -1}}},
	# Flails
	"flail_drills": {"branch": "flails", "tier": 1, "name": "Flail drills", "desc": "+5 to hit with the Bash.", "acts": {"plain": {"hit": 5}}},
	"keep_it_moving": {"branch": "flails", "tier": 2, "name": "Keep it moving", "desc": "Every attack with a flail costs 3 fatigue less.", "mods": {"blow_fatigue": -3}},
	"short_chain": {"branch": "flails", "tier": 3, "name": "Short chain", "desc": "Ring the helm costs 1 AP less.", "acts": {"daze": {"ap": -1}}},
	"feel_the_swing": {"branch": "flails", "tier": 4, "name": "Feel the swing", "desc": "+5 to hit with every flail attack.", "mods": {"hit": 5}},
	"wrap_the_weapon": {"branch": "flails", "tier": 5, "name": "Wrap the weapon", "desc": "A hit with Ring the helm also wraps the target's weapon: it strikes 15% less surely until the end of its next turn. Ring the helm waits 1 turn less.", "acts": {"daze": {"cooldown": -1}}},
	"whirl": {"branch": "flails", "tier": 6, "name": "Whirl", "desc": "Opens the Whirl action with any flail: a stance in which every enemy who steps next to them draws a free Bash, each 15% less sure."},
	"iron_head": {"branch": "flails", "tier": 7, "name": "Iron head", "desc": "+3 damage with the Bash.", "acts": {"plain": {"add": 3}}},
	"never_still": {"branch": "flails", "tier": 8, "name": "Never still", "desc": "After any attack with a flail they keep whirling until their next turn, as in Whirl, without taking the stance; Whirl's free blows lose only 5 to hit.", "acts": {"whirl_blow": {"hit": 10}}},
	# Polearms
	"pole_drills": {"branch": "polearms", "tier": 1, "name": "Pole drills", "desc": "+5 to hit with the Strike.", "acts": {"plain": {"hit": 5}}},
	"hands_apart": {"branch": "polearms", "tier": 2, "name": "Hands apart", "desc": "Every attack with a polearm costs 2 fatigue less.", "mods": {"blow_fatigue": -2}},
	"crook_of_the_blade": {"branch": "polearms", "tier": 3, "name": "Crook of the blade", "desc": "Pull down hits 10% more often.", "acts": {"pull_down": {"hit": 10}}},
	"second_rank": {"branch": "polearms", "tier": 4, "name": "Second rank", "desc": "+5 to hit with every polearm attack.", "mods": {"hit": 5}},
	"off_the_horse": {"branch": "polearms", "tier": 5, "name": "Off the horse", "desc": "Pull down costs its target 1 AP more and waits 1 turn less.", "acts": {"pull_down": {"ap_lost": 1, "cooldown": -1}}},
	"cleave_the_helm": {"branch": "polearms", "tier": 6, "name": "Cleave the helm", "desc": "Opens the Cleave the helm action with any polearm: a heavy blow from above, for 2 AP more, that lands on the head 60% of the time."},
	"weight_of_the_head": {"branch": "polearms", "tier": 7, "name": "Weight of the head", "desc": "+3 damage with the Strike.", "acts": {"plain": {"add": 3}}},
	"hedge_and_hook": {"branch": "polearms", "tier": 8, "name": "Hedge and hook", "desc": "Once between their turns, the first enemy to step into the polearm's reach is pulled down, as by Pull down, without an action. Cleave the helm waits 1 turn less.", "acts": {"cleave_the_helm": {"cooldown": -1}}},
	# ---- The fighting styles (step 18c): eight tiers each, all first guesses.
	# Shields: defence
	"shieldbearer": {"branch": "shields", "tier": 1, "name": "Shieldbearer", "desc": "The shield defends half again as much."},
	"strapped_tight": {"branch": "shields", "tier": 2, "name": "Strapped tight", "desc": "Shield Wall, Shield shove and Shield bash cost 3 fatigue less.", "acts": {"shield_wall": {"fatigue": -3}, "shield_shove": {"fatigue": -3}, "shield_bash": {"fatigue": -3}}},
	"quick_wall": {"branch": "shields", "tier": 3, "name": "Quick to the wall", "desc": "Shield Wall costs 2 AP less.", "acts": {"shield_wall": {"ap": -2}}},
	"steady_wall": {"branch": "shields", "tier": 4, "name": "Steady wall", "desc": "Their Shield Wall gives 10% more defense.", "mods": {"shield_wall": 10}},
	"shield_brother": {"branch": "shields", "tier": 5, "name": "Shieldmate", "desc": "With a shield, allies next to them get +5 Defense.", "mods": {"guard": 5}},
	"room_behind_it": {"branch": "shields", "tier": 6, "name": "Room behind it", "desc": "While their Shield Wall is up, allies next to them get +10 Defense and +10 Ranged Def. too."},
	"shoulder_behind_it": {"branch": "shields", "tier": 7, "name": "Shoulder behind it", "desc": "Shield shove and Shield bash hit 15% more often, and a hit also costs the target 2 AP on its next turn.", "acts": {"shield_shove": {"hit": 15}, "shield_bash": {"hit": 15}}},
	"wall_pushes_back": {"branch": "shields", "tier": 8, "name": "The wall pushes back", "desc": "While their Shield Wall is up, an enemy next to them whose blow misses is pushed one tile back, if the tile is free."},
	# Shield and steel: the mix
	"over_the_rim": {"branch": "shield_and_steel", "tier": 1, "name": "Over the rim", "desc": "With a shield, +5 to hit with the weapon's plain blow.", "acts": {"plain": {"hit": 5}}},
	"used_to_the_weight": {"branch": "shield_and_steel", "tier": 2, "name": "Used to the weight", "desc": "With a shield, every attack with the weapon costs 2 fatigue less.", "mods": {"blow_fatigue": -2}},
	"board_first": {"branch": "shield_and_steel", "tier": 3, "name": "Board first", "desc": "After a Shield shove or a Shield bash that hits, their attacks hit 10% more often until their next turn."},
	"rim_and_edge": {"branch": "shield_and_steel", "tier": 4, "name": "Rim and edge", "desc": "+5 to hit with every attack, the shield's too.", "mods": {"hit": 5}},
	"both_hands_busy": {"branch": "shield_and_steel", "tier": 5, "name": "Both hands busy", "desc": "Shield Wall, Shield shove and Shield bash cost 1 AP less.", "acts": {"shield_wall": {"ap": -1}, "shield_shove": {"ap": -1}, "shield_bash": {"ap": -1}}},
	"rim_to_the_teeth": {"branch": "shield_and_steel", "tier": 6, "name": "Rim to the teeth", "desc": "Once a turn, after a hit with the weapon's plain blow on an enemy next to them, the shield follows: 2 to 5 damage more, whatever the armor."},
	"full_arm": {"branch": "shield_and_steel", "tier": 7, "name": "Full arm", "desc": "With a shield, +3 damage with the weapon's plain blow.", "acts": {"plain": {"add": 3}}},
	"the_wall_stands": {"branch": "shield_and_steel", "tier": 8, "name": "The wall stands", "desc": "Their Shield Wall stays up turn after turn, for its fatigue each turn and no AP, until they move or take another stance."},
	# Two-handed weapons
	"firm_grip": {"branch": "two_handed", "tier": 1, "name": "Firm grip", "desc": "+5 to hit with a two-handed weapon's plain blow.", "acts": {"plain": {"hit": 5}}},
	"hips_not_arms": {"branch": "two_handed", "tier": 2, "name": "Hips, not arms", "desc": "Every attack with a two-handed weapon costs 4 fatigue less.", "mods": {"blow_fatigue": -4}},
	"long_swing": {"branch": "two_handed", "tier": 3, "name": "Long swing", "desc": "The Headsman's cut, the Roundhouse and the Sweep hit 10% more often.", "acts": {"overhead_cut": {"hit": 10}, "roundhouse": {"hit": 10}, "sweep": {"hit": 10}}},
	"sweeping_blows": {"branch": "two_handed", "tier": 4, "name": "Sweeping blows", "desc": "+2 damage with two-handed weapons.", "mods": {"damage": 2}},
	"no_second_thoughts": {"branch": "two_handed", "tier": 5, "name": "No second thoughts", "desc": "The Headsman's cut, the Roundhouse and the Sweep wait 1 turn less.", "acts": {"overhead_cut": {"cooldown": -1}, "roundhouse": {"cooldown": -1}, "sweep": {"cooldown": -1}}},
	"room_to_swing": {"branch": "two_handed", "tier": 6, "name": "Room to swing", "desc": "The Headsman's cut, the Roundhouse and the Sweep also push whoever they hit one tile back, if the tile is free."},
	"crushing_force": {"branch": "two_handed", "tier": 7, "name": "Crushing force", "desc": "Every hit with a two-handed weapon also costs the target 1 AP on its next turn."},
	"two_at_a_swing": {"branch": "two_handed", "tier": 8, "name": "Two at a swing", "desc": "The plain blow goes on into a second enemy in reach beside the first, at 10% less to hit."},
	# Free hand (the old Duelist role; its id stays)
	"clean_line": {"branch": "duelist", "tier": 1, "name": "Clean line", "desc": "With a hand free, +5 to hit with the weapon's plain blow.", "acts": {"plain": {"hit": 5}}},
	"nothing_to_carry": {"branch": "duelist", "tier": 2, "name": "Nothing to carry", "desc": "With a hand free, every attack costs 2 fatigue less.", "mods": {"blow_fatigue": -2}},
	"measured_stance": {"branch": "duelist", "tier": 3, "name": "Measured stance", "desc": "With a hand free, +5 Defense, +5 Ranged Def. and +10 Initiative.", "mods": {"defense": 5, "ranged_defense": 5, "initiative": 10}},
	"one_at_a_time": {"branch": "duelist", "tier": 4, "name": "One at a time", "desc": "With exactly one enemy next to them: +10 Defense against blows, and +5 to hit."},
	"precise_strikes": {"branch": "duelist", "tier": 5, "name": "Precise strikes", "desc": "With a hand free, +2 damage with every blow.", "mods": {"damage": 2}},
	"by_the_collar": {"branch": "duelist", "tier": 6, "name": "By the collar", "desc": "Opens the By the collar action: the free hand swings an enemy round, trading places with them, and costs them 2 AP on their next turn."},
	"false_blow": {"branch": "duelist", "tier": 7, "name": "False blow", "desc": "Opens the False blow action: a feint that, on a hit, leaves the target's guard open; its defense counts for nothing against the next attack."},
	"reads_the_arm": {"branch": "duelist", "tier": 8, "name": "Reads the arm", "desc": "Each blow that misses them gives +10 to hit until the end of their next turn, up to +30."},
	# Two weapons (step 18d)
	"one_in_each": {"branch": "two_weapons", "tier": 1, "name": "One in each hand", "desc": "With two weapons, +5 to hit with the plain blow of either.", "acts": {"plain": {"hit": 5}}},
	"other_hand_follows": {"branch": "two_weapons", "tier": 2, "name": "The other hand follows", "desc": "After an attack with one weapon, the other strikes the same enemy for free, if it reaches: 30% of its damage."},
	"crossed_steel": {"branch": "two_weapons", "tier": 3, "name": "Crossed steel", "desc": "With two weapons, +10 Defense.", "mods": {"defense": 10}},
	"even_load": {"branch": "two_weapons", "tier": 4, "name": "Even load", "desc": "With two weapons, every attack costs 3 fatigue less.", "mods": {"blow_fatigue": -3}},
	"no_lesser_hand": {"branch": "two_weapons", "tier": 5, "name": "No lesser hand", "desc": "The other hand's free blow does 50% of its damage instead of 30%, with or without The other hand follows."},
	"eyes_on_both_sides": {"branch": "two_weapons", "tier": 6, "name": "Eyes on both sides", "desc": "With two weapons, a second enemy beside them gives no bonus for surrounding them; only a third does."},
	"both_arms": {"branch": "two_weapons", "tier": 7, "name": "Both arms", "desc": "With two weapons, +2 damage with either.", "mods": {"damage": 2}},
	"whirl_of_steel": {"branch": "two_weapons", "tier": 8, "name": "Whirl of steel", "desc": "Opens the Whirl of steel action: both weapons strike every enemy next to them, each at 10% less to hit."},
	# ---- The armor branches (step 20a-3, the owner's go-ahead on Claude's draft, docs/fatigue_and_injuries.md): eight tiers each.
	# Light armor: not being there
	"dodge": {"branch": "light_armor", "tier": 1, "name": "Slip aside", "desc": "+8 Defense and +8 Ranged Def. at a light Load.", "mods": {"defense": 8, "ranged_defense": 8}},
	"rhythm": {"branch": "light_armor", "tier": 2, "name": "Rhythm", "desc": "Every attack that misses them adds a beat, up to 5: +3 to both Defenses each. An attack that lands on them ends it."},
	"light_step": {"branch": "light_armor", "tier": 3, "name": "Light step", "desc": "At a light Load, the tiles they move cost no fatigue, and they move one tile more each turn for free.", "mods": {"no_step_fatigue": 1, "free_steps": 1}},
	"quick_reflexes": {"branch": "light_armor", "tier": 4, "name": "Quick reflexes", "desc": "+20 Initiative at a light Load, and their blows do 10% more to a foe who has not acted yet this round.", "mods": {"initiative": 20}},
	"only_a_scratch": {"branch": "light_armor", "tier": 5, "name": "Only a scratch", "desc": "A hit that barely landed (rolled within 15 of its chance) does half the damage."},
	"step_aside": {"branch": "light_armor", "tier": 6, "name": "A step aside", "desc": "After a melee blow misses them, their next attack on that striker gets +10 to hit, until the end of the next round; and once between their turns they step one tile back from the striker, if it is free, with no free attack."},
	"hard_to_pin": {"branch": "light_armor", "tier": 7, "name": "Hard to pin", "desc": "Enemies beside them give no bonus for surrounding them."},
	"thin_air": {"branch": "light_armor", "tier": 8, "name": "Thin air", "desc": "Once between their turns, the first blow that hits them is rolled again."},
	# Medium armor: a bit of both
	"second_skin": {"branch": "medium_armor", "tier": 1, "name": "Second skin", "desc": "Body armor and helmet take a third less off their fatigue pool."},
	"well_oiled": {"branch": "medium_armor", "tier": 2, "name": "Well oiled", "desc": "Blows wear their armor a third less."},
	"swings_freely": {"branch": "medium_armor", "tier": 3, "name": "Swings freely", "desc": "At a medium Load, every attack costs 3 fatigue less and has +5 to hit.", "mods": {"blow_fatigue": -3, "hit": 5}},
	"rings_that_turn": {"branch": "medium_armor", "tier": 4, "name": "Rings that turn", "desc": "Cuts (swords, axes and every other cutting blow) let 20% less of a blow through their armor, thrusts 10% less."},
	"neither_slow_nor_bare": {"branch": "medium_armor", "tier": 5, "name": "Neither slow nor bare", "desc": "+8 Defense and +10 Initiative at a medium Load.", "mods": {"defense": 8, "initiative": 10}},
	"mail_takes_it": {"branch": "medium_armor", "tier": 6, "name": "The mail takes it", "desc": "Once between their turns, a hit only wears their armor, while it has points: nothing goes through to Health."},
	"spread_the_blow": {"branch": "medium_armor", "tier": 7, "name": "Spread the blow", "desc": "Twice a battle, a blow that would break the armor it strikes (head or body) leaves it 1 point, and the other layer takes the rest of the wear."},
	"at_home_in_anything": {"branch": "medium_armor", "tier": 8, "name": "At home in anything", "desc": "In medium armor, the Light and Heavy armor skills they know work too."},
	# Heavy armor: let them come
	"broad_back": {"branch": "heavy_armor", "tier": 1, "name": "Broad back", "desc": "Body armor takes only half as much off their fatigue pool."},
	"iron_hide": {"branch": "heavy_armor", "tier": 2, "name": "Iron hide", "desc": "Their armor has 15% more points, in heavy armor."},
	"unyielding": {"branch": "heavy_armor", "tier": 3, "name": "Unyielding", "desc": "+10 Resolve in heavy armor.", "mods": {"resolve": 10}},
	"like_an_anvil": {"branch": "heavy_armor", "tier": 4, "name": "Like hitting an anvil", "desc": "A melee blow their armor takes costs its striker 4 fatigue."},
	"arrows_glance_off": {"branch": "heavy_armor", "tier": 5, "name": "Arrows glance off", "desc": "Shots at them do a third less damage, in heavy armor."},
	"rooted": {"branch": "heavy_armor", "tier": 6, "name": "Rooted", "desc": "Nothing pushes them or swings them round, in heavy armor."},
	"no_gap_to_find": {"branch": "heavy_armor", "tier": 7, "name": "No gap to find", "desc": "The actions that go through armor (Find the gap) go through only half of theirs."},
	"the_last_plate": {"branch": "heavy_armor", "tier": 8, "name": "The last plate", "desc": "While half their armor's points are left, no single hit takes more than a quarter of their Health."},
	# ---- The roles (step 18f): eight tiers each, no two skills doing the same thing. First guesses.
	# Vanguard: holds the enemy in place
	"sturdy": {"branch": "vanguard", "tier": 1, "name": "Sturdy", "desc": "+10 max Health."},
	"wall_of_one": {"branch": "vanguard", "tier": 2, "name": "A wall of one", "desc": "+3 Defense against blows for each enemy next to them after the first, up to +9."},
	"sentinel": {"branch": "vanguard", "tier": 3, "name": "Sentinel", "desc": "Their free attacks, on a hit, also cost the target 2 AP on its next turn."},
	"trade_places": {"branch": "vanguard", "tier": 4, "name": "Trade places", "desc": "Opens the Trade places action: they and an ally next to them change tiles, and nobody gets a free attack on either."},
	"brute_force": {"branch": "vanguard", "tier": 5, "name": "Brute force", "desc": "+1 damage with melee blows for each enemy next to them, up to +3."},
	"call_them_out": {"branch": "vanguard", "tier": 6, "name": "Call them out", "desc": "Opens the Call them out action: an enemy next to them can strike nobody else on its next turn."},
	"rides_the_blow": {"branch": "vanguard", "tier": 7, "name": "Rides the blow", "desc": "From the start of each of their turns to the next, the first hit of a weapon on them does a third less damage."},
	"nobody_gets_past": {"branch": "vanguard", "tier": 8, "name": "Nobody gets past", "desc": "Once between their turns, an enemy that steps away from them is stopped even if their free attack misses."},
	# Skirmisher: hits where it hurts, and gone
	"fleet_footed": {"branch": "skirmisher", "tier": 1, "name": "Fleet-footed", "desc": "Free attacks against them hit 25% less often."},
	"running_start": {"branch": "skirmisher", "tier": 2, "name": "Running start", "desc": "+10 to hit with melee blows on a turn in which they have moved 2 tiles or more."},
	"flanker": {"branch": "skirmisher", "tier": 3, "name": "Flanker", "desc": "+10 to hit in melee when another ally is already next to the target.", "mods": {"flank_hit": 10}},
	"straggler": {"branch": "skirmisher", "tier": 4, "name": "Pick off the straggler", "desc": "+3 damage against an enemy with nobody of its own side next to it."},
	"executioner": {"branch": "skirmisher", "tier": 5, "name": "Mercy stroke", "desc": "+30% damage against anyone below half health."},
	"in_and_out": {"branch": "skirmisher", "tier": 6, "name": "In and out", "desc": "Once a turn, after a hit in melee, the next tile they move costs no AP."},
	"first_blood": {"branch": "skirmisher", "tier": 7, "name": "First blood", "desc": "+4 damage against anyone still at full Health."},
	"nobody_saw": {"branch": "skirmisher", "tier": 8, "name": "Nobody saw a thing", "desc": "When they bring an enemy down, all their actions are ready again and nobody gets a free attack on them until their next turn."},
	# Veteran: experience and nerve
	"quick_learner": {"branch": "veteran", "tier": 1, "name": "Quick learner", "desc": "Gains 20% more XP."},
	"up_before_dawn": {"branch": "veteran", "tier": 2, "name": "Up before dawn", "desc": "+30 Initiative in the first round of a battle."},
	"fearless": {"branch": "veteran", "tier": 3, "name": "Heart of oak", "desc": "+10 Resolve and never flees (at worst becomes shaken)."},
	"their_measure": {"branch": "veteran", "tier": 4, "name": "Has their measure", "desc": "Each attack on the same enemy hits 5% more often than the last, up to +15%, for the rest of the battle."},
	"war_cry": {"branch": "veteran", "tier": 5, "name": "War cry", "desc": "Opens the War Cry action (5 AP, once per battle): every enemy within 3 tiles holds its nerve on a Resolve roll or loses a step of morale."},
	"nothing_wasted": {"branch": "veteran", "tier": 6, "name": "Nothing wasted", "desc": "An attack that hits nobody gives half of its fatigue back."},
	"practised_arm": {"branch": "veteran", "tier": 7, "name": "Practised arm", "desc": "Their weapon never does less than the middle of its damage."},
	"know_the_name": {"branch": "veteran", "tier": 8, "name": "They know the name", "desc": "When they bring an enemy down, its comrades nearby roll to keep their nerve at 30 less."},
	# Survivor: lives through it
	"hardy": {"branch": "survivor", "tier": 1, "name": "Hardy", "desc": "+24 armor points, and 5 more fatigue comes back at the start of each turn.", "mods": {"armor": 24, "fatigue_recovery": 5}},
	"bind_the_wound": {"branch": "survivor", "tier": 2, "name": "Bind the wound", "desc": "Opens the Bind the wound action: gives 6 to 10 Health back to an ally next to them, or to themselves, and stops any bleeding; each person once a battle."},
	"stubborn": {"branch": "survivor", "tier": 3, "name": "Back to the wall", "desc": "Below half of their Health, +10 Defense and +10 Ranged Def."},
	"heels_in_the_mud": {"branch": "survivor", "tier": 4, "name": "Heels in the mud", "desc": "Opens the Heels in the mud action: until their next turn nothing pushes them, swings them round, stakes them down or costs them AP."},
	"second_wind": {"branch": "survivor", "tier": 5, "name": "Second wind", "desc": "Once a battle, starting a turn with three quarters of their fatigue spent, they get half of it back."},
	"clots_fast": {"branch": "survivor", "tier": 6, "name": "Clots fast", "desc": "Starting a turn below half of their Health, they get 3 Health back."},
	"scar_tissue": {"branch": "survivor", "tier": 7, "name": "Scar tissue", "desc": "Each hit of a weapon on them gives back 9 armor points, up to 27 a battle."},
	"hard_to_bury": {"branch": "survivor", "tier": 8, "name": "Hard to bury", "desc": "Struck down, they are always found alive if the company wins, and half of the time after a retreat."},
	# Leadership: what those beside them do
	"watchful_eye": {"branch": "leadership", "tier": 1, "name": "Watchful eye", "desc": "Allies next to them hit 5% more often.", "mods": {"guide": 5}},
	"in_step": {"branch": "leadership", "tier": 2, "name": "In step", "desc": "Allies who start their turn next to them get 3 more fatigue back."},
	"steady_voice": {"branch": "leadership", "tier": 3, "name": "Steady voice", "desc": "Allies within 3 tiles get +10 Resolve on every roll to keep their nerve or find it again."},
	"that_one_first": {"branch": "leadership", "tier": 4, "name": "That one first", "desc": "An enemy they hit is easier for their allies to hit: +10% until their next turn."},
	"battle_sense": {"branch": "leadership", "tier": 5, "name": "Battle sense", "desc": "Next to an enemy they count as two when their side surrounds it: +20% for each ally's blows instead of +10%."},
	"sound_the_horn": {"branch": "leadership", "tier": 6, "name": "Sound the horn", "desc": "Opens the Sound the horn action (5 AP, once per battle): every ally on the field gets +10 Resolve until their next turn, and the shaken and the fleeing roll to recover a step of morale."},
	"nobody_runs": {"branch": "leadership", "tier": 7, "name": "Nobody runs", "desc": "No ally next to them flees: at worst they are shaken."},
	"on_my_word": {"branch": "leadership", "tier": 8, "name": "On my word", "desc": "Once a turn, when an attack of theirs hits, an ally next to that enemy strikes it too, a free attack."},
	# On the move (footwork)
	"quick_feet": {"branch": "footwork", "tier": 1, "name": "Quick feet", "desc": "+5 Initiative, and each tile they move costs 1 fatigue less.", "mods": {"initiative": 5, "step_fatigue": -1}},
	"moving_target": {"branch": "footwork", "tier": 2, "name": "Moving target", "desc": "After moving 2 tiles or more in a turn, +5 Defense and +10 Ranged Def. until their next turn."},
	"slip_past": {"branch": "footwork", "tier": 3, "name": "Slip past", "desc": "Opens the Slip past action: one tile away, and nobody gets a free attack on them for it."},
	"walks_it_off": {"branch": "footwork", "tier": 4, "name": "Walks it off", "desc": "After a turn without an attack, 8 more fatigue comes back at the start of the next."},
	"sprinter": {"branch": "footwork", "tier": 5, "name": "Sprinter", "desc": "The first tile moved each turn costs no AP.", "mods": {"free_steps": 1}},
	"through_the_gap": {"branch": "footwork", "tier": 6, "name": "Through the gap", "desc": "They can pass through an enemy's tile, if they do not stop on it. Those they leave behind still get their free attacks."},
	"runs_them_ragged": {"branch": "footwork", "tier": 7, "name": "Runs them ragged", "desc": "A melee blow that misses them costs whoever swung it 1 AP on their next turn."},
	"seven_league_stride": {"branch": "footwork", "tier": 8, "name": "Seven-league stride", "desc": "Each tile costs them 1 AP instead of 2."},
	# ---- Background skills: two for each background, in its own branch (step 18g, docs/background_skills.md: settled with the owner
	# one by one; first guesses).
	"dawn_to_dusk": {"branch": "bg_farmer", "tier": 1, "name": "Dawn to dusk", "desc": "From the fifth round of a battle on, their attacks cost 4 less fatigue."},
	"harvest_swing": {"branch": "bg_farmer", "tier": 3, "name": "Harvest swing", "desc": "Every attack after the first in the same turn does 2 more damage."},
	"patient_line": {"branch": "bg_fisherman", "tier": 1, "name": "Patient line", "desc": "After waiting in a round, +10 to hit in that turn."},
	"cast_the_net": {"branch": "bg_fisherman", "tier": 3, "name": "Cast the net", "desc": "Opens the Cast the net action, once a battle: thrown at an enemy up to 3 tiles away; a hit keeps it from moving on its next turn and makes it 10% easier to hit until then."},
	"downwind": {"branch": "bg_hunter", "tier": 1, "name": "Downwind", "desc": "+10 to hit with shots while no enemy is within 3 tiles."},
	"blood_trail": {"branch": "bg_hunter", "tier": 3, "name": "Blood trail", "desc": "+10 to hit against anyone below half of their Health."},
	"notch_and_fell": {"branch": "bg_woodcutter", "tier": 1, "name": "Notch and fell", "desc": "+2 damage on an enemy they also hit with their last attack."},
	"clear_the_stand": {"branch": "bg_woodcutter", "tier": 3, "name": "Clear the stand", "desc": "After bringing an enemy down, their weapon's next attack that turn costs 2 less AP."},
	"sack_hauler": {"branch": "bg_miller", "tier": 1, "name": "Sack-hauler", "desc": "What they wear and hold takes 5 less off their fatigue pool."},
	"grindstone": {"branch": "bg_miller", "tier": 3, "name": "Grindstone", "desc": "Enemies who start their turn next to them get 3 less fatigue back."},
	"sharpened_last_night": {"branch": "bg_blacksmith", "tier": 1, "name": "Sharpened last night", "desc": "In the first two rounds of a battle, the whole company does 1 more damage (one blacksmith is enough)."},
	"used_to_the_heat": {"branch": "bg_blacksmith", "tier": 3, "name": "Used to the heat", "desc": "On a turn begun with more than half of their fatigue spent, +2 damage."},
	"wolf_chaser": {"branch": "bg_shepherd", "tier": 1, "name": "Wolf chaser", "desc": "+10 Defense against beasts, +3 against everyone else."},
	"keeps_the_flock": {"branch": "bg_shepherd", "tier": 3, "name": "Keeps the flock", "desc": "Allies next to them who are below half of their Health get +10 Defense."},
	"cellar_wise": {"branch": "bg_rat_catcher", "tier": 1, "name": "Cellar-wise", "desc": "+5 Defense for each tree, rock, fence or edge of the field beside them, up to +10."},
	"seen_worse": {"branch": "bg_rat_catcher", "tier": 3, "name": "Seen worse", "desc": "An ally's death never makes them roll to keep their nerve."},
	"light_fingers": {"branch": "bg_thief", "tier": 1, "name": "Light fingers", "desc": "Whoever they bring down leaves their gear as loot twice as often."},
	"out_of_the_shadows": {"branch": "bg_thief", "tier": 3, "name": "Out of the shadows", "desc": "+10 to hit and +2 damage against an enemy who has not acted yet this round."},
	"first_over_the_side": {"branch": "bg_reaver", "tier": 1, "name": "First over the side", "desc": "The first enemy they bring down in a battle steadies every shaken ally."},
	"dirt_in_the_eyes": {"branch": "bg_reaver", "tier": 3, "name": "Dirt in the eyes", "desc": "Opens the Dirt in the eyes action: an enemy next to them; a hit makes it strike 20% less surely until the end of its next turn."},
	"run_for_it": {"branch": "bg_turncloak", "tier": 1, "name": "Run for it", "desc": "While fleeing nobody gets a free attack on them, and when they stop they are steady at once, not shaken."},
	"knows_both_banners": {"branch": "bg_turncloak", "tier": 3, "name": "Knows both banners", "desc": "+8 to hit against bandits and others of the free peoples, +3 against everyone else."},
	"raises_the_alarm": {"branch": "bg_watchman", "tier": 1, "name": "Raises the alarm", "desc": "In the first round of a battle, every ally gets +10 Initiative."},
	"halt": {"branch": "bg_watchman", "tier": 3, "name": "Halt!", "desc": "Once between their turns, the first enemy to step next to them must stop there."},
	"faith": {"branch": "bg_monk", "tier": 1, "name": "Faith", "desc": "Once a battle, a failed roll to keep their nerve is rolled again."},
	"litany": {"branch": "bg_monk", "tier": 3, "name": "Litany", "desc": "The first ally to be shaken within 3 tiles of them in a battle is steady again at once."},
	"held_the_marches": {"branch": "bg_border_veteran", "tier": 1, "name": "Held the marches", "desc": "+10 Defense against orcs, +3 against everyone else."},
	"not_the_same_trick": {"branch": "bg_border_veteran", "tier": 3, "name": "Not the same trick twice", "desc": "Each hit an enemy lands on them gives them +5 Defense and Ranged Def. against that enemy, up to +15, for the rest of the battle."},
	"gatehouse_drill": {"branch": "bg_castle_guard", "tier": 1, "name": "Gatehouse drill", "desc": "A stance they also held the turn before costs half the AP."},
	"hold_the_gate": {"branch": "bg_castle_guard", "tier": 3, "name": "Hold the gate", "desc": "+10 Defense while an ally, a tree, a rock or a fence stands on two opposite sides of them."},
	"paid_by_the_head": {"branch": "bg_free_lance", "tier": 1, "name": "Paid by the head", "desc": "Brings the company 5 gold for every enemy they bring down, unless the company is defeated."},
	"killing_stroke": {"branch": "bg_free_lance", "tier": 3, "name": "Killing stroke", "desc": "An enemy their weapon's hit would leave with 3 Health or less falls."},
	"grave_calm": {"branch": "bg_barrow_warden", "tier": 1, "name": "Grave calm", "desc": "No War Cry and no blow at the nerve shakes them."},
	"lays_them_to_rest": {"branch": "bg_barrow_warden", "tier": 3, "name": "Lays them to rest", "desc": "A quarter more damage against the undead, 1 more against everyone else."},
	"plays_to_the_crowd": {"branch": "bg_fair_champion", "tier": 1, "name": "Plays to the crowd", "desc": "When they bring an enemy down, allies within 3 tiles get 5 fatigue back."},
	"iron_chin": {"branch": "bg_fair_champion", "tier": 3, "name": "Iron chin", "desc": "Whatever takes AP from them takes 1 at most."},
	"hard_to_see": {"branch": "bg_trapper", "tier": 1, "name": "Hard to see", "desc": "Shots from more than 3 tiles away hit them 10% less often."},
	"set_a_snare": {"branch": "bg_trapper", "tier": 3, "name": "Set a snare", "desc": "Opens the Set a snare action, twice a battle: on a free tile next to them; the first enemy to step there stops and loses 2 AP."},
	"keeps_them_moving": {"branch": "bg_drover", "tier": 1, "name": "Keeps them moving", "desc": "Allies who start their turn next to them move the first tile free."},
	"circle_the_wagons": {"branch": "bg_drover", "tier": 3, "name": "Circle the wagons", "desc": "In the first two rounds of a battle, allies next to them get +10 Ranged Def."},
	"slow_fire": {"branch": "bg_charcoal_burner", "tier": 1, "name": "Slow fire", "desc": "Catch breath gives them 10 more fatigue back."},
	"smoke_and_soot": {"branch": "bg_charcoal_burner", "tier": 3, "name": "Smoke and soot", "desc": "Enemies next to them hit 5% less often, whoever they strike at."},
	"pit_prop": {"branch": "bg_tunnel_digger", "tier": 1, "name": "Pit prop", "desc": "Once a battle, a blow that would bring down an ally next to them leaves that ally with 1 Health."},
	"against_the_wall": {"branch": "bg_tunnel_digger", "tier": 3, "name": "Against the wall", "desc": "+3 damage to an enemy with a rock, a tree, a fence or the edge of the field right behind it."},
	"standing_stone": {"branch": "bg_stone_keeper", "tier": 1, "name": "Standing stone", "desc": "Each turn they end on the same tile as the last gives +2 Defense and Ranged Def., up to +8, until they leave it."},
	"ward_marks": {"branch": "bg_stone_keeper", "tier": 3, "name": "Ward-marks", "desc": "The first hit of a weapon on each ally next to them does 2 less damage, once between that ally's turns."},
	"deck_legs": {"branch": "bg_bargeman", "tier": 1, "name": "Deck legs", "desc": "Nothing pushes them back or swings them round."},
	"long_pole": {"branch": "bg_bargeman", "tier": 3, "name": "Long pole", "desc": "Once a turn, a hit with a melee weapon that reaches 2 tiles pushes the target one tile back, if the tile is free."},
	"loose_and_run": {"branch": "bg_steppe_runner", "tier": 1, "name": "Loose and run", "desc": "Once a turn, after a shot, the next two tiles they move cost no AP."},
	"parting_shot": {"branch": "bg_steppe_runner", "tier": 3, "name": "Parting shot", "desc": "Can shoot at an enemy right next to them, at 10% less to hit."},
	"calls_the_wind": {"branch": "bg_cliff_lookout", "tier": 1, "name": "Calls the wind", "desc": "Allies' shots hit 5% more often while they are within 3 tiles of them."},
	"sees_it_coming": {"branch": "bg_cliff_lookout", "tier": 3, "name": "Sees it coming", "desc": "The first shot at them between their turns always misses."},
	"pruning_cut": {"branch": "bg_vineyard_hand", "tier": 1, "name": "Pruning cut", "desc": "An enemy they hit strikes 5% less surely until the end of its next turn."},
	"row_by_row": {"branch": "bg_vineyard_hand", "tier": 3, "name": "Row by row", "desc": "Each different enemy they have wounded in the battle gives 1 more damage, up to +4."},
	"between_fire_and_sun": {"branch": "bg_salt_boiler", "tier": 1, "name": "Between fire and sun", "desc": "Fatigue takes nothing off their Initiative."},
	"salt_in_the_wound": {"branch": "bg_salt_boiler", "tier": 3, "name": "Salt in the wound", "desc": "An enemy they hit cannot be healed or get any fatigue back until the end of its next turn."},
	"stage_feint": {"branch": "bg_mummer", "tier": 1, "name": "Stage feint", "desc": "The first blow at them between their turns hits 15% less often."},
	"play_dead": {"branch": "bg_mummer", "tier": 3, "name": "Play dead", "desc": "Opens the Play dead action, once a battle: until their next turn no enemy strikes at them while it could reach someone else."},
	"bitter_draught": {"branch": "bg_herbalist", "tier": 1, "name": "Bitter draught", "desc": "Opens the Bitter draught action, once a battle: an ally next to them gets 20 fatigue back."},
	"nightshade": {"branch": "bg_herbalist", "tier": 3, "name": "Nightshade on the blade", "desc": "Their weapon's hits poison: 2 Health lost at the start of each of the target's next two turns, never the last one. The undead feel nothing."},
	# ---- Race skills: three for each playable race, in its own branch
	"adaptable": {"branch": "race_human", "tier": 1, "name": "Adaptable", "desc": "What they do in battle teaches them half again as much (practice)."},
	"gets_back_up": {"branch": "race_human", "tier": 3, "name": "Gets back up", "desc": "Shaken or fleeing, they can pull themselves together at the start of their turn even with an enemy next to them."},
	"makes_do": {"branch": "race_human", "tier": 5, "name": "Makes do", "desc": "The first action with a wait that they use in a battle is ready again at once."},
	"stonefoot": {"branch": "race_dwarf", "tier": 1, "name": "Stonefoot", "desc": "On a turn in which they have moved one tile at most, their attacks cost 2 less fatigue."},
	"iron_constitution": {"branch": "race_dwarf", "tier": 3, "name": "Iron constitution", "desc": "New injuries weigh half as much on them."},
	"ancestral_steel": {"branch": "race_dwarf", "tier": 5, "name": "Ancestral steel", "desc": "A hit of their weapon never does less than 4 damage, whatever the armor."},
	"sees_the_opening": {"branch": "race_elf", "tier": 1, "name": "Sees the opening", "desc": "+5 to hit with shots at an enemy who has one of their allies next to it."},
	"no_twig_snaps": {"branch": "race_elf", "tier": 3, "name": "No twig snaps", "desc": "Once a turn, stepping away from enemies gives them no free attack."},
	"the_long_war": {"branch": "race_elf", "tier": 5, "name": "The long war", "desc": "From the third round of a battle on, +5 to hit, +5 Defense and +5 Ranged Def."},
	"endless_stride": {"branch": "race_centaur", "tier": 1, "name": "Endless stride", "desc": "The tiles they move free of AP cost no fatigue either."},
	"thundering_charge": {"branch": "race_centaur", "tier": 3, "name": "Thundering charge", "desc": "The first attack of a turn does 1 more damage for each tile moved before it, up to +4."},
	"trample": {"branch": "race_centaur", "tier": 5, "name": "Trample", "desc": "Once a turn, a melee hit after moving 3 tiles or more pushes the target one tile back, and they take its tile."},
	"hawks_patience": {"branch": "race_winged", "tier": 1, "name": "Hawk's patience", "desc": "Perched on a rock, a fence or crates, +10 Ranged Def. and +5 to hit."},
	"diving_strike": {"branch": "race_winged", "tier": 3, "name": "Diving strike", "desc": "+4 damage with the first attack after flying over a tree, a rock or a person in the same turn."},
	"wind_rider": {"branch": "race_winged", "tier": 5, "name": "Wind rider", "desc": "Opens the Wind rider action, once a battle: 4 more tiles that turn at no AP, if they can fly."},
	# Step 23e: the beasts' (their kits' "skills").
	"underfoot": {"branch": "beast", "tier": 1, "name": "Underfoot", "desc": "Always between somebody's legs: the enemies next to it are 10% less sure of hitting anybody else."},  # step 43a
	"dead_weight": {"branch": "beast", "tier": 1, "name": "Dead weight", "desc": "Whoever it holds strikes 15% less surely, and neither a daze nor a stumble makes it let go: only a wound, or being pushed off, does."},
	"smells_the_grave": {"branch": "beast", "tier": 1, "name": "Smells the grave", "desc": "The undead never shake it, and its bite does 2 more damage to them."},  # step 43b
	"long_legs": {"branch": "beast", "tier": 1, "name": "Long legs", "desc": "The first two tiles it moves each turn cost no AP.", "mods": {"free_steps": 2}},
	"thick_ruff": {"branch": "beast", "tier": 1, "name": "Thick ruff", "desc": "The first wound it takes in each round is half as deep."},
	"lard": {"branch": "beast", "tier": 1, "name": "Lard", "desc": "No blow ever costs it AP: it is neither dazed nor knocked off balance."},
	"lies_flat": {"branch": "beast", "tier": 1, "name": "Lies flat", "desc": "Loosed beside a tree or a rock, it begins hidden there, until it strikes, moves or is found."},
	"faithful": {"branch": "beast", "tier": 1, "name": "Faithful", "desc": "When its handler falls and it keeps its nerve, it is 10% surer of hitting whoever did it."},
	# Step 43c, the animals': a branch's five at levels 3 to 7, the kinds' own ending with an action more.
	# Step 43d: the houndsman's, the bear-leader's, and Handling.
	"reads_the_pack": {"branch": "bg_houndsman", "tier": 1, "name": "Reads the pack", "desc": "While they are on the field, the mouse over an enemy beast tells whom it means to go for next."},
	"mends_the_paw": {"branch": "bg_houndsman", "tier": 3, "name": "Mends the paw", "desc": "Opens the Mends the paw action, once a battle: one of the company's animals next to them gets 10 Health back."},
	"dancing_bear": {"branch": "bg_bear_leader", "tier": 1, "name": "Dancing bear", "desc": "While they lead a tamed beast, every settlement pays to see it dance: 8 to 24 gold by its size, once in 5 days."},
	"let_them_look": {"branch": "bg_bear_leader", "tier": 3, "name": "Let them look", "desc": "The first time in a battle that they loose a tamed beast, every enemy within 3 tiles of it tests their nerve."},
	"a_voice_they_know": {"branch": "handling", "tier": 1, "name": "A voice they know", "desc": "Loosing an animal costs them 1 AP, and calling it to heel nothing."},
	"whip_and_chain": {"branch": "handling", "tier": 2, "name": "Whip and chain", "desc": "While they stand, no half-wild animal they lead ever acts for itself."},
	"raised_by_hand": {"branch": "handling", "tier": 3, "name": "Raised by hand", "desc": "The animals they lead gain a quarter more XP."},
	"sic": {"branch": "handling", "tier": 4, "name": "Sic!", "desc": "Opens the Sic! action, once a turn: they point at an enemy they see, and their loosed animals are 15% surer of hitting him until the end of their next turn."},
	"second_leash": {"branch": "handling", "tier": 6, "name": "Second leash", "desc": "Leads one more animal, in the accessory slot."},
	"two_on_one": {"branch": "pet_bond", "tier": 2, "name": "Two on one", "desc": "Its handler is 8% surer of hitting an enemy who stands next to it."},
	"comes_when_called": {"branch": "pet_bond", "tier": 3, "name": "Comes when called", "desc": "Its handler calls it to heel from up to 3 tiles away, for 1 AP."},
	"one_temper": {"branch": "pet_bond", "tier": 4, "name": "One temper", "desc": "It tests its nerve with its handler's Resolve, if theirs is higher and they are on the field."},
	"eats_from_the_hand": {"branch": "pet_bond", "tier": 5, "name": "Eats from the hand", "desc": "Whatever lowers its handler's mood lowers it half as much while they lead it."},
	"will_not_leave_them": {"branch": "pet_bond", "tier": 6, "name": "Will not leave them", "desc": "If its handler falls with it on the leash or within 2 tiles, they are 25% likelier to be found alive after the battle."},
	"loosed_running": {"branch": "pet_drill", "tier": 2, "name": "Loosed running", "desc": "It acts in the very round it is loosed, right after its handler, unless it has acted in that round already."},
	"low_to_the_ground": {"branch": "pet_drill", "tier": 3, "name": "Low to the ground", "desc": "Shots and throws at it are 10% less sure."},
	"used_to_steel": {"branch": "pet_drill", "tier": 4, "name": "Used to steel", "desc": "A coat never slows it, and gives it a quarter more armor."},
	"knows_the_word": {"branch": "pet_drill", "tier": 5, "name": "Knows the word", "desc": "Its actions that wait two turns or more are ready a turn sooner."},
	"old_campaigner": {"branch": "pet_drill", "tier": 6, "name": "Old campaigner", "desc": "+15 Resolve, and its wounds heal twice as fast.", "mods": {"resolve": 15}},
	"nips_to_the_bone": {"branch": "pet_war_dog", "tier": 2, "name": "Nips to the bone", "desc": "Worry the heels does the full damage of a bite.", "acts": {"worry_the_heels": {"damage": 0.3}}},
	"soft_mouth": {"branch": "pet_war_dog", "tier": 3, "name": "Soft mouth", "desc": "Fetch reaches 3 tiles farther and costs 2 AP less.", "acts": {"fetch": {"ap": -2}}},
	"one_ear_open": {"branch": "pet_war_dog", "tier": 4, "name": "One ear open", "desc": "On the leash, it is worth two dogs to the night watch."},
	"in_everybodys_way": {"branch": "pet_war_dog", "tier": 5, "name": "In everybody's way", "desc": "Underfoot: the enemies next to it are 18% less sure of hitting anybody else, instead of 10%."},
	"cold_nose": {"branch": "pet_war_dog", "tier": 6, "name": "Cold nose", "desc": "A new action. A nose pushed into a friend's hand: they take heart by a step and shed 15 fatigue."},
	"shakes_the_arm": {"branch": "pet_bull_mastiff", "tier": 2, "name": "Shakes the arm", "desc": "Whoever it holds loses 4 Health at the start of each of their turns, whatever their armor, but never the last one."},
	"jaws_of_the_pit": {"branch": "pet_bull_mastiff", "tier": 3, "name": "Jaws of the pit", "desc": "Whoever it holds strikes 25% less surely, instead of 15%."},
	"wide_as_a_door": {"branch": "pet_bull_mastiff", "tier": 4, "name": "Wide as a door", "desc": "On the leash, free attacks at its handler are 20% less sure, instead of 10%."},
	"bull_baiter": {"branch": "pet_bull_mastiff", "tier": 5, "name": "Bull-baiter", "desc": "To the knees is 15% surer to hit and ready a turn sooner.", "acts": {"to_his_knees": {"hit": 15, "cooldown": -1}}},
	"drag_him_out": {"branch": "pet_bull_mastiff", "tier": 6, "name": "Drag him out", "desc": "A new action. Backs away up to 2 tiles with whoever it holds in its jaws, out of their line and into the company's."},
	"voice_of_the_valley": {"branch": "pet_elkhound", "tier": 2, "name": "Voice of the valley", "desc": "Bay reaches 3 tiles farther.", "acts": {"bay": {"range": 3}}},
	"follows_its_voice": {"branch": "pet_elkhound", "tier": 3, "name": "Follows its own voice", "desc": "It is 15% surer of hitting whoever it has bayed at."},
	"nose_to_the_wind": {"branch": "pet_elkhound", "tier": 4, "name": "Nose to the wind", "desc": "On the leash, its handler sees 2 tiles farther, instead of 1."},
	"tells_them_where": {"branch": "pet_elkhound", "tier": 5, "name": "Tells them where", "desc": "Shots at whoever it bays at are 18% surer, instead of 10%."},
	"hold_at_bay": {"branch": "pet_elkhound", "tier": 6, "name": "Hold at bay", "desc": "A new action. Dances before an enemy next to it: until the end of their next turn they cannot move, and strike at it 20% less surely."},
	"the_long_run": {"branch": "pet_wolfhound", "tier": 2, "name": "The long run", "desc": "Run down covers 2 tiles more.", "acts": {"run_down": {"range": 2}}},
	"at_their_stride": {"branch": "pet_wolfhound", "tier": 3, "name": "At their stride", "desc": "On the leash, its handler has 20 more Initiative, instead of 10."},
	"nothing_outruns_it": {"branch": "pet_wolfhound", "tier": 4, "name": "Nothing outruns it", "desc": "One more tile it moves each turn costs no AP: three with Long legs.", "mods": {"free_steps": 1}},
	"turns_him_twice": {"branch": "pet_wolfhound", "tier": 5, "name": "Turns him twice", "desc": "Turn the quarry drives the target two tiles."},
	"end_of_the_course": {"branch": "pet_wolfhound", "tier": 6, "name": "End of the course", "desc": "A new action. Only at somebody it has just run down or turned: it pulls them down by the neck, for half as much damage again, and likelier on the head."},
	"winter_coat": {"branch": "pet_steppe_sheepdog", "tier": 2, "name": "Winter coat", "desc": "Thick ruff halves the first two wounds of each round, instead of one."},
	"the_whole_flock": {"branch": "pet_steppe_sheepdog", "tier": 3, "name": "The whole flock", "desc": "Watch over bites the first two who strike its friend, instead of one."},
	"closer_than_a_shadow": {"branch": "pet_steppe_sheepdog", "tier": 4, "name": "Closer than a shadow", "desc": "On the leash, its handler has 10 more Defense, instead of 5."},
	"teaches_manners": {"branch": "pet_steppe_sheepdog", "tier": 5, "name": "Teaches manners", "desc": "Whoever it goes for because they struck its friend loses 2 AP on their next turn."},
	"drive_them_off": {"branch": "pet_steppe_sheepdog", "tier": 6, "name": "Drive them off", "desc": "A new action. Goes for every enemy next to it at once: little harm done, but each one hit is driven a tile back."},
	"both_shoulders": {"branch": "pet_war_hog", "tier": 2, "name": "Both shoulders", "desc": "Shoulder a gap does four fifths of a blow's damage, instead of two.", "acts": {"shoulder_a_gap": {"damage": 0.4}}},
	"ear_splitting": {"branch": "pet_war_hog", "tier": 3, "name": "Ear-splitting", "desc": "Squeal reaches 2 tiles farther, and the beasts that hear it hold their nerve 15% less often."},
	"cured_hide": {"branch": "pet_war_hog", "tier": 4, "name": "Cured hide", "desc": "+12 armor.", "mods": {"armor": 12}},
	"no_stopping_it": {"branch": "pet_war_hog", "tier": 5, "name": "No stopping it", "desc": "Shoulder a gap costs 1 AP less and is ready a turn sooner.", "acts": {"shoulder_a_gap": {"ap": -1, "cooldown": -1}}},
	"rake_the_line": {"branch": "pet_war_hog", "tier": 6, "name": "Rake the line", "desc": "A new action. Tusks swung from side to side: an enemy next to it and whoever stands at their two sides, each one hit knocked off balance."},
	"flown_at_birds": {"branch": "pet_caracal", "tier": 2, "name": "Flown at birds", "desc": "Over their heads leaps a tile farther.", "acts": {"over_their_heads": {"range": 1}}},
	"both_paws": {"branch": "pet_caracal", "tier": 3, "name": "Both paws", "desc": "Go for the hand does the full damage of its claws.", "acts": {"go_for_the_hand": {"damage": 0.4}}},
	"gone_again": {"branch": "pet_caracal", "tier": 4, "name": "Gone again", "desc": "When it ends its turn beside a tree or a rock with no enemy next to it, it is hidden there."},
	"nine_lives": {"branch": "pet_caracal", "tier": 5, "name": "Nine lives", "desc": "Once a battle, a blow that would kill it leaves it 1 Health."},
	"out_of_the_air": {"branch": "pet_caracal", "tier": 6, "name": "Out of the air", "desc": "A new action. Until its next turn, it strikes the first arrow, bolt or throw at it, or at a friend next to it, out of the air."},
	# Step 43f, the peoples' own.
	"loose_skin": {"branch": "beast", "tier": 1, "name": "Loose skin", "desc": "It turns round inside its own hide: whoever wounds it by hand from the next tile is clawed at once, once a round."},
	"treads_on_nothing": {"branch": "beast", "tier": 1, "name": "Treads on nothing", "desc": "Nobody hears it leave: it walks away from enemies, and past them, with no free attack on it."},
	"on_the_wing": {"branch": "beast", "tier": 1, "name": "On the wing", "desc": "It flies over everything and everybody, and blows by hand at it are 10% less sure."},
	"two_of_them": {"branch": "beast", "tier": 1, "name": "Two of them", "desc": "There are two, and each bites: a plain bite is followed by another. Below half of their Health one of them hangs back."},
	"longer_gallery": {"branch": "pet_mine_badger", "tier": 2, "name": "A longer gallery", "desc": "Up from below reaches 2 tiles farther.", "acts": {"come_up_under": {"range": 2}}},
	"mine_hide": {"branch": "pet_mine_badger", "tier": 3, "name": "Hide of the mines", "desc": "+12 armor.", "mods": {"armor": 12}},
	"straight_up": {"branch": "pet_mine_badger", "tier": 4, "name": "Straight up", "desc": "Up from below is 10% surer to hit and ready a turn sooner.", "acts": {"come_up_under": {"hit": 10, "cooldown": -1}}},
	"turns_and_turns": {"branch": "pet_mine_badger", "tier": 5, "name": "Turns and turns again", "desc": "Loose skin answers twice a round, instead of once."},
	"rip_the_straps": {"branch": "pet_mine_badger", "tier": 6, "name": "Rip the straps", "desc": "A new action. Its claws go for buckles and straps: no wound, but a hit tears off three times their damage in armor."},
	"over_two_valleys": {"branch": "pet_white_hound", "tier": 2, "name": "Over two valleys", "desc": "The far cry reaches 3 tiles farther.", "acts": {"far_cry": {"range": 3}}},
	"calm_beside_it": {"branch": "pet_white_hound", "tier": 3, "name": "Calm beside it", "desc": "On the leash, its handler has 20 more Resolve, instead of 10."},
	"a_colder_voice": {"branch": "pet_white_hound", "tier": 4, "name": "A colder voice", "desc": "Whoever hears The far cry, or is led astray, holds out 15% less often."},
	"deeper_into_the_trees": {"branch": "pet_white_hound", "tier": 5, "name": "Deeper into the trees", "desc": "Whoever it leads astray follows it for 3 tiles, instead of 2."},
	"the_third_cry": {"branch": "pet_white_hound", "tier": 6, "name": "The third cry", "desc": "A new action. Only at somebody whose nerve is shaken already: they hear it beside them, and lose their next turn."},
	"out_of_the_sun": {"branch": "pet_hunting_eagle", "tier": 2, "name": "Out of the sun", "desc": "Stoop does nearly a third more damage.", "acts": {"stoop": {"damage": 0.4}}},
	"sees_the_hare": {"branch": "pet_hunting_eagle", "tier": 3, "name": "Sees the hare breathe", "desc": "Led by somebody, it makes an ambush on the road 20% less likely, instead of 12%."},
	"up_again": {"branch": "pet_hunting_eagle", "tier": 4, "name": "Up again", "desc": "Stoop is ready again a turn sooner.", "acts": {"stoop": {"cooldown": -1}}},
	"beats_about": {"branch": "pet_hunting_eagle", "tier": 5, "name": "Beats about their ears", "desc": "Whoever has its wings in the face also strikes 15% less surely until the end of their next turn."},
	"drop_a_stone": {"branch": "pet_hunting_eagle", "tier": 6, "name": "Drop a stone", "desc": "A new action. From high above, a stone the size of a fist on an enemy within 8 tiles: a little harm whatever the armor, and 2 AP lost."},
	"wider_apart": {"branch": "pet_coursers", "tier": 2, "name": "Wider apart", "desc": "One each: the second may be up to 3 tiles away, instead of 2."},
	"a_good_start": {"branch": "pet_coursers", "tier": 3, "name": "A good start", "desc": "On the leash, the first two tiles their handler moves each turn cost no AP, instead of one."},
	"littermates": {"branch": "pet_coursers", "tier": 4, "name": "Littermates", "desc": "Neither hangs back until they are below a quarter of their Health."},
	"nowhere_to_look": {"branch": "pet_coursers", "tier": 5, "name": "Nowhere to look", "desc": "Blows by hand at whoever is Between them are 18% surer, instead of 10%."},
	"set_the_pace": {"branch": "pet_coursers", "tier": 6, "name": "Set the pace", "desc": "A new action. They run at a friend's side: the first 3 tiles that friend moves on their next turn cost no AP."},
	"bite_and_gone": {"branch": "pet_tame_wolf", "tier": 2, "name": "Bite and gone", "desc": "Harry is ready again a turn sooner.", "acts": {"harry": {"cooldown": -1}}},
	"cuts_the_string": {"branch": "pet_tame_wolf", "tier": 3, "name": "Cuts the string", "desc": "Hamstring is 10% surer to hit and does nearly the full damage of a bite.", "acts": {"hamstring": {"hit": 10, "damage": 0.3}}},
	"the_blind_side": {"branch": "pet_tame_wolf", "tier": 4, "name": "The blind side", "desc": "After Circle the prey its next bite at them is 20% surer, instead of 10%."},
	"one_of_the_pack": {"branch": "pet_tame_wolf", "tier": 5, "name": "One of the pack", "desc": "It is 10% surer of hitting an enemy its handler stands next to."},
	"two_hunters": {"branch": "pet_tame_wolf", "tier": 6, "name": "Two hunters", "desc": "A new action. It bites, and its handler, if the same enemy is in reach of their weapon, strikes too, at once and for nothing."},
	"a_longer_run": {"branch": "pet_tame_boar", "tier": 2, "name": "A longer run", "desc": "Charge covers 2 tiles more.", "acts": {"charge": {"range": 2}}},
	"caked_in_mud": {"branch": "pet_tame_boar", "tier": 3, "name": "Caked in mud", "desc": "12 more armor: it wallows before every battle, whatever anybody says.", "mods": {"armor": 12}},
	"neck_like_an_oak": {"branch": "pet_tame_boar", "tier": 4, "name": "Neck like an oak", "desc": "Toss is 10% surer to hit and ready a turn sooner.", "acts": {"toss": {"hit": 10, "cooldown": -1}}},
	"worse_when_hurt": {"branch": "pet_tame_boar", "tier": 5, "name": "Worse when hurt", "desc": "Bristling: once wounded, its next blow does 5 more damage, instead of 2."},
	"under_the_rim": {"branch": "pet_tame_boar", "tier": 6, "name": "Under the rim", "desc": "A new action. Its tusks go in under the shield: neither shield nor Shield Wall counts, and a hit leaves the shield useless until its bearer's next turn."},
	# Step 43e, the monsters.
	"thicker_thread": {"branch": "pet_tame_spider", "tier": 2, "name": "Thicker thread", "desc": "Web is ready again a turn sooner.", "acts": {"web": {"cooldown": -1}}},
	"a_longer_drop": {"branch": "pet_tame_spider", "tier": 3, "name": "A longer drop", "desc": "Pounce reaches 2 tiles farther.", "acts": {"pounce": {"range": 2}}},
	"slow_poison": {"branch": "pet_tame_spider", "tier": 4, "name": "Slow poison", "desc": "Its venom works a turn longer."},
	"feels_the_thread": {"branch": "pet_tame_spider", "tier": 5, "name": "Feels the thread", "desc": "It is 15% surer of hitting whoever is netted or held fast."},
	"silk_bandage": {"branch": "pet_tame_spider", "tier": 6, "name": "Silk bandage", "desc": "A new action. It spins its silk over a friend's wound: 8 Health back, and the bleeding stops. Each friend once a battle."},
	"carries_farther": {"branch": "pet_tame_ant", "tier": 2, "name": "Carries farther", "desc": "Formic spray reaches a tile farther.", "acts": {"formic_spray": {"range": 1}}},
	"a_new_hill": {"branch": "pet_tame_ant", "tier": 3, "name": "A new hill", "desc": "Swarm counts whoever of its own side stands beside the prey, not only ants."},
	"digs_deeper": {"branch": "pet_tame_ant", "tier": 4, "name": "Digs deeper", "desc": "After Burrow it comes up as far as 8 tiles away, instead of 5."},
	"ten_times_its_weight": {"branch": "pet_tame_ant", "tier": 5, "name": "Ten times its weight", "desc": "Haul away is 15% surer to hit and ready a turn sooner.", "acts": {"haul_away": {"hit": 15, "cooldown": -1}}},
	"undermine": {"branch": "pet_tame_ant", "tier": 6, "name": "Undermine", "desc": "A new action. It takes the ground from under an enemy within 3 tiles: stuck to the end of their next turn, and 2 AP lost."},
	"longer_bound": {"branch": "pet_tame_warg", "tier": 2, "name": "A longer bound", "desc": "Lunge reaches a tile farther.", "acts": {"lunge": {"range": 1}}},
	"by_the_scruff": {"branch": "pet_tame_warg", "tier": 3, "name": "By the scruff", "desc": "Drag down is 10% surer to hit.", "acts": {"drag_down": {"hit": 10}}},
	"one_pack": {"branch": "pet_tame_warg", "tier": 4, "name": "One pack", "desc": "Pack leader reaches its handler and every animal of the company within 5 tiles: +10 Resolve, and they do not run while it lives."},
	"they_all_come": {"branch": "pet_tame_warg", "tier": 5, "name": "They all come", "desc": "Call the hunt sends every animal of the company at the prey, not only wolves."},
	"cull_the_stray": {"branch": "pet_tame_warg", "tier": 6, "name": "Cull the stray", "desc": "A new action. Only at an enemy with none of their own beside them: half as much damage again, and 10% surer."},
	"a_wider_path": {"branch": "pet_tame_great_boar", "tier": 2, "name": "A wider path", "desc": "Trample goes a tile farther.", "acts": {"trample": {"range": 1}}},
	"resin_and_mud": {"branch": "pet_tame_great_boar", "tier": 3, "name": "Resin and mud", "desc": "15 more armor: it rubs on every pine it passes, and rolls in what is under it.", "mods": {"armor": 15}},
	"a_ton_behind_it": {"branch": "pet_tame_great_boar", "tier": 4, "name": "A ton behind it", "desc": "Shoulder barge is 10% surer to hit and ready a turn sooner.", "acts": {"shoulder_barge": {"hit": 10, "cooldown": -1}}},
	"sire_of_them_all": {"branch": "pet_tame_great_boar", "tier": 5, "name": "Sire of them all", "desc": "Sire of the sounder reaches its handler and every animal of the company within 4 tiles: 5% surer to hit while it stands."},
	"broadside": {"branch": "pet_tame_great_boar", "tier": 6, "name": "Broadside", "desc": "A new action. It stands crosswise, a wall of bristle: until its next turn shots at a friend next to it are 30% less sure."},
	"a_truer_eye": {"branch": "pet_tame_spitter", "tier": 2, "name": "A truer eye", "desc": "Blinding spit is 10% surer to hit.", "acts": {"blinding_spit": {"hit": 10}}},
	"more_where_that_came_from": {"branch": "pet_tame_spitter", "tier": 3, "name": "More where that came from", "desc": "Acid spatter is ready again a turn sooner.", "acts": {"acid_spatter": {"cooldown": -1}}},
	"down_to_the_bone": {"branch": "pet_tame_spitter", "tier": 4, "name": "Down to the bone", "desc": "Its Acid spatter burns 2 Health more."},
	"up_the_wall": {"branch": "pet_tame_spitter", "tier": 5, "name": "Up the wall", "desc": "Scuttle back goes 2 tiles farther."},
	"eat_the_blade": {"branch": "pet_tame_spitter", "tier": 6, "name": "Eat the blade", "desc": "A new action. It spits on a weapon: a hit, and that weapon does a quarter less damage for the rest of the battle."},
	"jaws_like_a_vice": {"branch": "pet_tame_ant_soldier", "tier": 2, "name": "Jaws like a vice", "desc": "Lock jaws is 10% surer to hit.", "acts": {"lock_jaws": {"hit": 10}}},
	"any_friend_is_brood": {"branch": "pet_tame_ant_soldier", "tier": 3, "name": "Any friend is brood", "desc": "Shield the brood works for whoever of its own side stands next to it."},
	"slow_and_sure": {"branch": "pet_tame_ant_soldier", "tier": 4, "name": "Slow and sure", "desc": "Crushing hold does a quarter more damage.", "acts": {"crushing_hold": {"damage": 0.25}}},
	"its_own_queen": {"branch": "pet_tame_ant_soldier", "tier": 5, "name": "Its own queen", "desc": "Soldier caste: it never wavers while its handler stands."},
	"carry_them_out": {"branch": "pet_tame_ant_soldier", "tier": 6, "name": "Carry them out", "desc": "A new action. It takes a friend next to it in its jaws, as gently as an egg, and runs up to 3 tiles with them away from the enemy. Nobody gets a free attack."},
	"pack_hunter": {"branch": "beast", "tier": 1, "name": "Pack hunter", "desc": "+10 to hit when another of its pack is already next to the prey.", "mods": {"flank_hit": 10}},
	"venom": {"branch": "beast", "tier": 1, "name": "Venom", "desc": "Its bites poison: 2 Health lost at the start of each of the target's next two turns, never the last one. The undead feel nothing."},
	# Step 23e-2: the late beasts against plate (the owner, 2026-12-15).
	"tearing_jaws": {"branch": "beast", "tier": 1, "name": "Tearing jaws", "desc": "Its bites tear: a wound bleeds 3 Health at the start of each of the target's next two turns, 3 more a turn for each new wound (at most 9), never the last one. Bind the wound stops it; the undead do not bleed."},
	# Step 23e-3: the orcs, a real threat at every strength (the owner, 2026-12-15).
	"blood_fury": {"branch": "orc", "tier": 1, "name": "Blood fury", "desc": "Every wound only makes it angrier: +2 damage for the rest of the battle each time it is wounded, up to +6."},
	# Step 38g: each rank's own, given by its kit and by nothing else ("kit_only").
	"eager": {"branch": "orc", "tier": 1, "kit_only": true, "name": "Eager", "desc": "+10 Initiative: it is at you before you are ready. Let it run into a levelled spear."},
	"thick_skull": {"branch": "orc", "tier": 1, "kit_only": true, "name": "Thick skull", "desc": "Blows to its head do a third less. Aim for the body."},
	"feeds_on_pain": {"branch": "orc", "tier": 1, "kit_only": true, "name": "Feeds on pain", "desc": "Below half its Health it has 1 more AP every turn. Do not leave it wounded: bring it down."},
	"ironback": {"branch": "orc", "tier": 1, "kit_only": true, "name": "Ironback", "desc": "Nothing pushes it, pulls it, throws it down or swings it round. Wear its plates down instead, with maces and axes."},
	"wall_of_tusks": {"branch": "orc", "tier": 1, "kit_only": true, "name": "Wall of tusks", "desc": "+10 Defense while another shield-tusk with a shield is next to it. Push the two apart, or hook a shield aside."},
	"strong_arm": {"branch": "orc", "tier": 1, "kit_only": true, "name": "Strong arm", "desc": "What it throws flies 1 tile farther. Close in: it has only so many javelins."},
	"close_throw": {"branch": "orc", "tier": 1, "kit_only": true, "name": "Close throw", "desc": "+10 to hit when it throws at someone within 2 tiles. Keep your distance, or your shield up."},
	"trophy_taker": {"branch": "orc", "tier": 1, "kit_only": true, "name": "Trophy-taker", "desc": "Each time it brings someone down, every enemy within 3 tiles tests their nerve. Keep the wounded out of its reach."},
	"fear_of_the_chief": {"branch": "orc", "tier": 1, "kit_only": true, "name": "Fear of the chief", "desc": "While the chief stands, the orcs within 5 tiles may be shaken but do not run. Bring the chief down, and they can."},
	"warchiefs_due": {"branch": "orc", "tier": 1, "kit_only": true, "name": "Warchief's due", "desc": "5 Health back each time an orc within 4 tiles brings someone down. Fight the chief away from the others."},
	"feared_above_all": {"branch": "orc", "tier": 1, "kit_only": true, "name": "Feared above all", "desc": "No orc on the field runs while it lives. When it falls, every orc tests its nerve at 20 less Resolve."},
	# Step 38h: the goblins', the same way.
	"greased": {"branch": "goblin", "tier": 1, "kit_only": true, "name": "Greased", "desc": "Free attacks hit it another 15% less often, on top of a goblin's own slipperiness. Do not count on a free blow: strike it on your own turn."},
	"small_target": {"branch": "goblin", "tier": 1, "kit_only": true, "name": "Small target", "desc": "+10 Defense against arrows, bolts and throws. Send somebody up to it instead."},
	"knife_in_the_back": {"branch": "goblin", "tier": 1, "kit_only": true, "name": "Knife in the back", "desc": "Its blows do double damage to someone with one of its own side straight behind them. Keep your back to a friend, a tree or a wall."},
	"patient_aim": {"branch": "goblin", "tier": 1, "kit_only": true, "name": "Patient aim", "desc": "+10 to hit in a turn it has not moved. Make it move: go up to it, or get out of its sight."},
	"biggest_first": {"branch": "goblin", "tier": 1, "kit_only": true, "name": "Biggest first", "desc": "+10 to hit the big ones: centaurs, orcs and anyone in heavy armor. Send someone light at it."},
	"knows_the_ground": {"branch": "goblin", "tier": 1, "kit_only": true, "name": "Knows the ground", "desc": "Whoever steps into a snare of its own goes no farther that turn, whatever AP they have left. Watch the tiles for the red cord."},
	"lingering": {"branch": "goblin", "tier": 1, "kit_only": true, "name": "Lingering", "desc": "Its poison works a turn longer. Bring it down first, and keep the wounded away from it."},
	"behind_the_others": {"branch": "goblin", "tier": 1, "kit_only": true, "name": "Behind the others", "desc": "+10 Defense while another of its side stands between it and whoever strikes at it. Go round, or bring down the one in front."},
	"cowards_master": {"branch": "goblin", "tier": 1, "kit_only": true, "name": "Cowards' master", "desc": "While the boss stands, the goblins within 5 tiles may be shaken but do not run. Bring the boss down, and they will."},
	"counts_the_dead": {"branch": "goblin", "tier": 1, "kit_only": true, "name": "Counts the dead", "desc": "While the overseer stands, no goblin runs until half of them have fallen. Then they all may."},
	"royal_coward": {"branch": "goblin", "tier": 1, "kit_only": true, "name": "Royal coward", "desc": "Once a battle, a wound that leaves it below half its Health makes it trade places with a goblin up to 3 tiles away. Clear the others from round it first."},
	"too_stubborn_to_fall": {"branch": "orc", "tier": 1, "name": "Too stubborn to fall", "desc": "Born to a deadly or legendary warband: once a battle, a blow that would bring it down leaves it with 1 Health instead."},
	"elder": {"branch": "beast", "tier": 1, "name": "Elder", "desc": "Born to a deadly or legendary pack: older, bigger, and it knows where plate has its gaps. +4 damage, and 2 points of armor ignored.", "mods": {"damage": 4, "pierce": 2}},
	# Step 26: the boars'.
	"headlong_charge": {"branch": "beast", "tier": 1, "name": "Headlong charge", "desc": "It charges with its head down: the first attack of a turn does 1 more damage for each tile it ran before it, up to +4."},
	"ripping_tusks": {"branch": "beast", "tier": 1, "name": "Ripping tusks", "desc": "Its tusks rip: a wound bleeds 3 Health at the start of each of the target's next two turns, 3 more a turn for each new wound (at most 9), never the last one. Bind the wound stops it; the undead do not bleed."},
	# Step 38f: the undead's.
	"reassemble": {"branch": "undead", "tier": 1, "name": "Reassemble", "desc": "Felled by a blade, a point or an arrow, its bones stand up again next round with a third of their Health, once. A blunt weapon's killing blow leaves none, and someone standing on the bones can scatter them."},
	"dogged": {"branch": "undead", "tier": 1, "name": "Dogged", "desc": "When someone beside it steps away, it follows a tile at once, for nothing, once between its turns. You do not walk away from it: kill it, or hold it."},
	"ranked_volley": {"branch": "undead", "tier": 1, "name": "Ranked volley", "desc": "+10 to hit for each other skeleton archer who has shot at the same target this round. Break up their line of sight, or get among them."},
	"legion_drill": {"branch": "undead", "tier": 1, "name": "Legion drill", "desc": "+5 Defense for each grave legionary next to it, up to +15. Alone it is one more skeleton with a shield: push and pull the rank apart."},
	"over_the_ranks": {"branch": "undead", "tier": 1, "name": "Over the ranks", "desc": "Its throws go over the heads of its own side: nobody of theirs is in the way. Hiding behind them does not help."},
	"grave_oath": {"branch": "undead", "tier": 1, "name": "Grave oath", "desc": "When one of the undead next to it falls, it has 3 more AP on its next turn and +10 to hit whoever did it. Leave its neighbours for last."},
	"unfeeling": {"branch": "undead", "tier": 1, "name": "Unfeeling", "desc": "The first wound of a battle does nothing to it. Spend a weak blow on it before the strong one."},
	"lords_shield": {"branch": "undead", "tier": 1, "name": "Lord's shield", "desc": "+10 Defense while its lord or king is within 3 tiles. Draw it away, or bring the lord down."},
	"long_reach": {"branch": "undead", "tier": 1, "name": "Long reach", "desc": "At the end of a Raider's rush its long axe strikes from 2 tiles away, out of most weapons' reach."},
	"deathless": {"branch": "undead", "tier": 1, "name": "Deathless", "desc": "Once a battle, a blow that would bring it down leaves it with 1 Health, and every enemy within 3 tiles tests their nerve at the sight. Keep a blow ready for after it."},
	"lord_of_the_barrow": {"branch": "undead", "tier": 1, "name": "Lord of the barrow", "desc": "The undead within 5 tiles have +5 to hit while he stands."},
	"bound_to_him": {"branch": "undead", "tier": 1, "name": "Bound to him", "desc": "It is his will that holds the bones together: when he falls, every skeleton on the field loses 2 AP on each of its next two turns."},
	"dead_march": {"branch": "undead", "tier": 1, "name": "The dead march at his word", "desc": "Every one of the undead has 2 more AP in the first round. Do not stand where they can reach you at once."},
	"throne_sitter": {"branch": "undead", "tier": 1, "name": "Throne-sitter", "desc": "Every turn he ends where he ended the last one, his body armor mends 10 points. Push him, or make him come to you."},
	# Step 38e: the boars'.
	"bristling": {"branch": "beast", "tier": 1, "name": "Bristling", "desc": "A wound only makes it angrier: its next blow does 2 more damage. Bring it down in one go, or be out of its reach once you have hurt it."},
	"sire_of_the_sounder": {"branch": "beast", "tier": 1, "name": "Sire of the sounder", "desc": "The boars within 4 tiles have +5 to hit while it stands. Draw them away from it, or bring it down first."},
	"blind_rage": {"branch": "beast", "tier": 1, "name": "Blind rage", "desc": "Below half its Health: 2 more AP a turn and it never wavers, but -10 Defense. Once it is hurt, everyone at it at once: do not leave it half dead."},
	# Step 38d: the spiders'.
	"eight_eyes": {"branch": "beast", "tier": 1, "name": "Eight eyes", "desc": "It sees all round itself: those beside it who strike together gain nothing from one another. Numbers do not help; a sure hand does."},
	"corrosive": {"branch": "beast", "tier": 1, "name": "Corrosive", "desc": "Each of its spits that hits takes a condition off the body armor it lands on. Send the lightly dressed at it, and get there fast."},
	"mother_of_the_brood": {"branch": "beast", "tier": 1, "name": "Mother of the brood", "desc": "The spiders within 5 tiles get +10 Resolve, and her venom works a turn longer. When she falls every spider tests its nerve, and her spiderlings run: go for her."},
	# Step 38c: the wolves'.
	"scent_of_blood": {"branch": "beast", "tier": 1, "name": "Scent of blood", "desc": "+10 to hit whoever is bleeding or below half their Health. Bind your wounded, and keep them out of its reach."},
	"pack_leader": {"branch": "beast", "tier": 1, "name": "Pack leader", "desc": "The wolves within 5 tiles get +10 Resolve and do not run while it lives. When it falls, every wolf tests its nerve: kill it first."},
	"bloodlust": {"branch": "beast", "tier": 1, "name": "Bloodlust", "desc": "Each kill on its own turn gives it 4 AP at once: it goes straight on to the next. Leave nobody near it who will fall to one more bite."},
	"hide_like_iron": {"branch": "beast", "tier": 1, "name": "Hide like iron", "desc": "Its wounds do not bleed: a cleaver opens nothing in it. Heavy blows and blunt weapons do as well as ever."},
	# Step 46a: the Chudo-Yudo's heads'.
	"full_jaws": {"branch": "beast", "tier": 1, "name": "Full jaws", "desc": "It cannot bite with its mouth full, nor hold on when it hurts: whoever wounds it by hand makes it let go of whom it has."},
	"fire_in_the_throat": {"branch": "beast", "tier": 1, "name": "Fire in the throat", "desc": "Any wound while it swallows its fire down sends it the wrong way: the head burns itself, and the head nearest to it, and the breath is lost."},
	"thinks_for_the_others": {"branch": "beast", "tier": 1, "name": "Thinks for the others", "desc": "When it falls, every other head loses 2 AP on its next turn: they have to work out for themselves what to do."},
	"puts_heads_back": {"branch": "beast", "tier": 1, "name": "Puts heads back", "desc": "While this hand lives, every stump that is not burned grows a head again two rounds later, or at once where it strokes it. Cut it off, and what falls stays down. It is only a hand: it has little Health, and it does not go anywhere."},
	"on_a_neck": {"branch": "beast", "tier": 1, "name": "On a neck", "desc": "One head of many: it goes over people and over the burning river, but never more than 3 tiles from the body. It cannot be pushed or dragged, and it does not run: where would it go?"},
	# Step 41j: the pond master's, his rusalki's and his drowned's.
	"wet_hair": {"branch": "beast", "tier": 1, "name": "Wet hair", "desc": "As long as her hair is wet: with no water beside her, no pool and no flooded ground, blows and shots do her half as much harm again. Drive her onto dry land, or wait for her there."},
	"nobody_strikes_her_first": {"branch": "beast", "tier": 1, "name": "Nobody strikes her first", "desc": "The first blow or shot of each of her enemies is 20% less sure: the arm does not quite want to. After that it knows better."},
	"waterlogged": {"branch": "beast", "tier": 1, "name": "Waterlogged", "desc": "Clubs, points and arrows sink into it and do a third less. Blades do not: cut it."},
	"does_not_let_go": {"branch": "beast", "tier": 1, "name": "Does not let go", "desc": "What it has clutched it keeps, dazed or off balance or not: only its end, or a tile between the two, sets anybody free. Cut it down, or push it off."},
	"never_dry": {"branch": "beast", "tier": 1, "name": "Never dry", "desc": "Every turn it begins with water beside it, a pool or flooded ground, gives it back 6 Health. Get it away from the water, or stand where it wants to be."},
	"keeper_of_the_drowned": {"branch": "beast", "tier": 1, "name": "Keeper of the drowned", "desc": "The drowned within 6 tiles have +5 to hit while it stands. When it falls they lose 2 AP on each of their next two turns: nobody is telling them what to do."},
	# Step 41i: the bronze birds'.
	"bronze_wings": {"branch": "beast", "tier": 1, "name": "Bronze wings", "desc": "It flies over everything and everybody. Whoever wounds it by hand sees it flutter a tile back, once a round, unless a din has it cowering: make one, or put it against a wall."},
	"startled_by_din": {"branch": "beast", "tier": 1, "name": "Startled by a din", "desc": "Metal beaten on metal, a war cry or a shield's blow within 3 tiles startles it to the end of its next turn: 15% less sure to hit, no Bronze rain, no Take wing. Anybody near enough can make a din."},
	"deaf_as_bronze": {"branch": "beast", "tier": 1, "name": "Deaf as bronze", "desc": "No din startles it, and no clatter gives it heart. It has been standing beside its own wings for too long."},
	"arrows_bring_it_down": {"branch": "beast", "tier": 1, "name": "Arrows bring it down", "desc": "It flies over everything and everybody. But whoever wounds it from afar brings it down: to the end of its next turn no Dive and no Snatch up. Keep an arrow for it."},
	"feathers_of_bronze": {"branch": "beast", "tier": 1, "name": "Feathers of bronze", "desc": "Arrows, bolts and whatever is thrown ring off it for half their damage. Go up to it, two or three together: it is slow, and it does not fly."},
	"first_of_the_flock": {"branch": "beast", "tier": 1, "name": "First of the flock", "desc": "The bronze birds within 6 tiles get +10 Resolve while it stands. When it falls every one of them tests its nerve at -20."},
	# Step 38b: the gold ants' (their numbers beside Battle.mech's, above).
	"swarm": {"branch": "beast", "tier": 1, "name": "Swarm", "desc": "+5 to hit for each other ant next to its prey, up to +15. Alone it is a poor fighter: break the swarm up, or put your back to a wall."},
	"alarm_scent": {"branch": "beast", "tier": 1, "name": "Alarm scent", "desc": "A wounded ant gives off an alarm: every ant within 3 tiles gets +10 Initiative in the next round. One that dies at the first blow warns nobody."},
	"helmet_head": {"branch": "beast", "tier": 1, "name": "Helmet head", "desc": "Its head is its shield: while no more than one enemy stands next to it, it keeps its head to them and blows do a third less. Get round it with two; a shot does not care."},
	"soldier_caste": {"branch": "beast", "tier": 1, "name": "Soldier caste", "desc": "Never wavers while a queen of its brood is on the field. Bring her down first, or beat the soldiers to the last."},
	"heart_of_the_hill": {"branch": "beast", "tier": 1, "name": "Heart of the hill", "desc": "While she lives, the ants within 6 tiles never waver. When she falls, every ant on the field tests its nerve at -30: kill her and the brood breaks."},
	"heavy_with_eggs": {"branch": "beast", "tier": 1, "name": "Heavy with eggs", "desc": "She drags herself 2 tiles a turn at most, and nothing pushes her, pulls her or knocks her off balance. She cannot get away from you either."},
	"dies_hard": {"branch": "beast", "tier": 1, "name": "Dies hard", "desc": "Once a battle, a blow that would kill it leaves it 1 Health: it fights on with a mortal wound."},
}
## The skill "mods" the rules know (a test checks every skill uses only these).
const SKILL_MOD_KEYS := ["hit", "melee_hit", "ranged_hit", "xp", "wage", "free_hit", "flank_hit", "damage", "pierce", "attack_ap", "defense",
	"ranged_defense", "armor", "initiative", "resolve", "free_steps", "shield_wall", "shield_cut", "guard",
	"fatigue_recovery", "step_fatigue", "blow_fatigue",  # these three: step 19d
	"light_damage", "heavy_damage",  # step 18b: damage against light (or no) and heavy body armor
	"guide", "no_step_fatigue"]  # step 18f: to hit for the allies next to them; tiles with no fatigue (Light step)
## What a skill's "acts" may change in an action (step 18b, Combatant.act_mod).
const SKILL_ACT_KEYS := ["ap", "hit", "cooldown", "damage", "add", "pierce", "range", "ap_lost", "bonus", "arrows", "fatigue"]
## No attack gets cheaper than this, whatever the skills.
const MIN_ATTACK_AP := 2

# ---------------------------------------------------------------- battle actions (step 17)

## Shield Wall: spends AP and, until the next turn of whoever used it, adds this bonus
## to Defense and Ranged Def. (besides the shield itself).
const SHIELD_WALL_AP := 4
const SHIELD_WALL_BONUS := 15
## War Cry (skill): AP and range in tiles.
const WAR_CRY_AP := 5
const WAR_CRY_RANGE := 3
## Step 18e (first guesses): what is added to the Resolve roll against a War Cry; the horn's Resolve, until its blower's next turn;
## the Health a bound wound gives back.
const WAR_CRY_BONUS := 10
const HORN_RESOLVE := 10
const BIND_HEALTH := Vector2i(6, 10)
## Aimed shot (bows): +20% to hit for 2 AP more than a shot. Shield bash (shields): 4 AP, 2-5 damage whatever the
## armor and a push one tile back. Roundhouse (two-handed axes): every enemy next to them at 10% less to hit, for
## 1 AP more than a blow. (Step 12f's techniques, which step 17a moved from the skills to the gear.)
const AIMED_SHOT_HIT := 20
const AIMED_SHOT_EXTRA_AP := 2
const SHIELD_BASH_AP := 4
const SHIELD_BASH_DAMAGE := Vector2i(2, 5)
const ROUNDHOUSE_HIT := -10
## Step 33b-2: Whirl's free blows (every enemy who steps next to a whirling flail), to hit; a cleaver's grievous wound opens
## from this much Health into flesh (GRIEVOUS_MIN_SKILLED with Let it run); The butcher's block's damage against the
## bleeding; Wrap the weapon's to hit off the target until the end of its next turn.
const WHIRL_HIT := -15
const GRIEVOUS_MIN := 6
const GRIEVOUS_MIN_SKILLED := 4
const BUTCHER_SHARE := 1.25
const WRAP_LESS := 15
const ROUNDHOUSE_EXTRA_AP := 1
## Step 17b. Parry: +20 Defense against blows (not arrows) until their next turn. Daze: a hit costs the target
## 2 AP on its next turn; a Sweep 3 (and no damage).
const PARRY_BONUS := 20
const DAZE_AP := 2
const SWEEP_AP := 3

## Step 18b, the third actions and the masteries (first guesses). Last kindness: its damage against whoever is helpless (reeling,
## staked down, or below MERCY_BELOW of their Health; MERCY_BELOW_MASTER with Knife and smoke) and against anyone else.
## Break their nerve: added to the target's Resolve roll. Rain of arrows: how far from its tile it falls. Sword song: Defense a hit, and the
## most. Dug in: to hit without having moved.
const MERCY_DAMAGE := 2.0
const MERCY_WEAK := 0.5
const MERCY_BELOW := 0.25
const MERCY_BELOW_MASTER := 0.5
const NERVE_BONUS := 0
const RAIN_RADIUS := 1
const SONG_DEFENSE := 5
const SONG_MAX := 15
const DUG_IN_HIT := 15
## Step 18c, the fighting styles (first guesses): Room behind it, Board first, One at a time, Two at a swing, Crushing force
## and Reads the arm; Shoulder behind it and By the collar take off DAZE_AP.
const WALL_COVER := 10
const BOARD_FIRST_HIT := 10
const LONE_FOE_DEFENSE := 10
const LONE_FOE_HIT := 5
const SECOND_FOE_HIT := -10
const CRUSHING_AP := 1
## Step 18d: what the other hand's free blow does, of its damage after armor (The other hand follows, No lesser hand).
const OTHER_HAND_SHARE := 0.3
const OTHER_HAND_SHARE_MORE := 0.5
const READ_HIT := 10
const READ_MAX := 30
## The heavy actions of two-handed weapons that Room to swing turns into a push.
const HEAVY_ACTIONS := ["overhead_cut", "roundhouse", "sweep"]
## The shield's own blows, for Board first and Shoulder behind it.
const SHIELD_BLOWS := ["shield_shove", "shield_bash"]

## What a fighter can do in battle (step 17a, docs/actions.md): the gear in their hands brings it, and a few skills
## (War cry). Each action: "name" and "short" (the button's label), "kind":
##   "attack": a blow at one enemy (a target is picked on the board), the weapon's reach ("reach": "weapon") or the
##             tiles next to them ("adjacent"); "plain": the weapon's own blow as it is, which may walk first;
##   "around": a blow at every enemy next to them, no target to pick;
##   "area": a shot at everyone on a picked tile and next to it (step 18b);
##   "stance": until their next turn; "shout": at once, on those around.
## "ap": its cost, or "ap_extra": the weapon's blow and this much more; "hit": added to the chance (still 5 to 95%);
## "cooldown": turns to wait before using it again (2: not on the next turn, again on the one after); "once": once
## a battle. "icon": the painted picture's name in assets/ui/skill_icons/ (a plain blow shows the weapon itself).
## What a blow does besides (step 17b): "damage" multiplies it, "ignores_armor", "ignores_shield" (the target's
## shield and wall do not count), "no_damage", "range" (only at that distance), and "on_hit": "daze" (DAZE_AP off
## the target's next turn), "off_balance" (SWEEP_AP off it), "hook" (its shield counts for nothing until its next
## turn), "push" (one tile straight back, if free), and since step 18b "root" (it cannot move on its next turn), "splinter" (its
## shield defends half for the battle), "swing_round" (trades places with it), "opened" (no defense against the next attack) and "nerve" (a Resolve roll or a step of morale). "mercy": Last kindness's damage;
## "over_heads": nobody and nothing in the way matters; "through": how many more enemies behind it a hit goes on to.
## The cooldowns are first guesses, for 17e to balance.
## Step 19c: "fatigue", what the action costs in fatigue, or "fatigue_extra", on top of the weapon's plain blow
## (FAMILY_BLOW_FATIGUE); a plain blow costs the blow's. "kind" "rest": Catch breath.
## Step 27: "motion", the clip the blow plays when the figure has it (BattleUnit.lunge; "attack", the weapon's own blow,
## otherwise); "throws_back", its target is thrown back and down on a hit (BattleUnit.play_hurt, play_thrown_back).
const ACTIONS := {
	# The weapons' own blows, one name per family.
	"slash": {"name": "Slash", "short": "Slash", "kind": "attack", "plain": true, "reach": "weapon", "icon": "slash"},
	"thrust": {"name": "Thrust", "short": "Thrust", "kind": "attack", "plain": true, "reach": "weapon", "icon": "thrust"},
	"chop": {"name": "Chop", "short": "Chop", "kind": "attack", "plain": true, "reach": "weapon", "icon": "chop"},
	"downward_strike": {"name": "Downward strike", "short": "Strike", "kind": "attack", "plain": true, "reach": "weapon", "icon": "downward_strike"},
	"bash": {"name": "Bash", "short": "Bash", "kind": "attack", "plain": true, "reach": "weapon", "icon": "bash"},
	"stab": {"name": "Stab", "short": "Stab", "kind": "attack", "plain": true, "reach": "weapon", "icon": "stab"},
	"shoot": {"name": "Shoot", "short": "Shoot", "kind": "attack", "plain": true, "reach": "weapon", "icon": "shoot"},
	# Step 23h-3: a thrown weapon's, from the left hand. Sheet E of the action icons (2026-12-16) painted it, and the beasts' below.
	"throw": {"name": "Throw", "short": "Throw", "kind": "attack", "plain": true, "reach": "weapon", "icon": "throw"},
	"bite": {"name": "Bite", "short": "Bite", "kind": "attack", "plain": true, "reach": "weapon", "icon": "bite"},
	"spit": {"name": "Spit", "short": "Spit", "kind": "attack", "plain": true, "reach": "weapon", "icon": "spit"},  # step 23d: the spitting spider (only beasts spit)
	# Step 23e: the beasts' own (their natural weapons' "actions").
	"hamstring": {"name": "Hamstring", "short": "Hamstring", "kind": "attack", "reach": "weapon", "hit": -5, "damage": 0.6, "on_hit": "hamstring", "cooldown": 2, "fatigue_extra": 4, "motion": "hamstring", "icon": "hamstring"},
	# Step 43a: the company's animals (Pets), and their handlers' two.
	"unleash": {"name": "Loose the animal", "short": "Unleash", "kind": "step", "ap": 3, "fatigue": 0, "icon": "unleash"},
	"call_to_heel": {"name": "Call to heel", "short": "Heel", "kind": "ally", "ap": 2, "fatigue": 0, "icon": "call_to_heel"},
	"worry_the_heels": {"name": "Worry the heels", "short": "Worry", "kind": "attack", "reach": "weapon", "damage": 0.7, "on_hit": "worry", "cooldown": 1, "fatigue_extra": 2, "motion": "worry_the_heels", "icon": "worry_the_heels"},
	"fetch": {"name": "Fetch", "short": "Fetch", "kind": "step", "ap": 4, "fatigue": 6, "cooldown": 2, "icon": "fetch"},
	"take_the_arm": {"name": "Take the arm", "short": "Arm", "kind": "attack", "reach": "weapon", "damage": 0.6, "on_hit": "grip", "cooldown": 2, "fatigue_extra": 4, "motion": "take_the_arm", "icon": "take_the_arm"},
	"bay": {"name": "Bay", "short": "Bay", "kind": "attack", "reach": "sight", "range": 6, "ap": 3, "no_damage": true, "sure": true, "cooldown": 2, "fatigue": 4, "motion": "bay", "icon": "bay"},  # step 43b
	"nose_down": {"name": "Nose down", "short": "Nose", "kind": "shout", "ap": 4, "fatigue": 4, "cooldown": 2, "motion": "nose_down", "icon": "nose_down"},
	"run_down": {"name": "Run down", "short": "Run", "kind": "attack", "reach": "charge", "range": 6, "ap": 5, "cooldown": 2, "fatigue_extra": 6, "icon": "run_down"},
	"turn_the_quarry": {"name": "Turn the quarry", "short": "Turn", "kind": "attack", "reach": "weapon", "damage": 0.5, "on_hit": "turn", "cooldown": 1, "fatigue_extra": 2, "motion": "turn_the_quarry", "icon": "turn_the_quarry"},
	"watch_over": {"name": "Watch over", "short": "Watch", "kind": "ally", "range": 2, "ap": 3, "fatigue": 0, "icon": "watch_over"},
	"stand_him_off": {"name": "Stand him off", "short": "Stand off", "kind": "attack", "reach": "adjacent", "ap": 3, "no_damage": true, "sure": true, "cooldown": 2, "fatigue": 2, "motion": "stand_him_off", "icon": "stand_him_off"},
	"shoulder_a_gap": {"name": "Shoulder a gap", "short": "Gap", "kind": "attack", "reach": "adjacent", "needs": "gap", "ap": 5, "damage": 0.4, "on_hit": "gap", "throws_back": true, "cooldown": 2, "fatigue_extra": 4, "motion": "shoulder_a_gap", "icon": "shoulder_a_gap"},
	"squeal": {"name": "Squeal", "short": "Squeal", "kind": "shout", "ap": 4, "fatigue": 6, "cooldown": 3, "motion": "squeal", "icon": "squeal"},
	"over_their_heads": {"name": "Over their heads", "short": "Leap", "kind": "attack", "reach": "leap", "range": 3, "ap": 5, "head_hit": 25, "cooldown": 2, "fatigue_extra": 4, "motion": "over_their_heads", "icon": "over_their_heads"},
	"go_for_the_hand": {"name": "Go for the hand", "short": "Hand", "kind": "attack", "reach": "weapon", "needs": "shooter", "damage": 0.6, "on_hit": "hand", "cooldown": 1, "fatigue_extra": 2, "motion": "go_for_the_hand", "icon": "go_for_the_hand"},
	# Step 43c: each kind's third, once it has learned it (SKILL_ACTIONS).
	"cold_nose": {"name": "Cold nose", "short": "Nose", "kind": "ally", "ap": 3, "fatigue": 0, "cooldown": 2, "icon": "cold_nose"},
	"drag_him_out": {"name": "Drag him out", "short": "Drag", "kind": "attack", "reach": "weapon", "needs": "my_drag", "ap": 4, "no_damage": true, "sure": true, "cooldown": 2, "fatigue": 8, "icon": "drag_him_out"},
	"hold_at_bay": {"name": "Hold at bay", "short": "At bay", "kind": "attack", "reach": "adjacent", "ap": 3, "no_damage": true, "sure": true, "cooldown": 2, "fatigue": 4, "motion": "hold_at_bay", "icon": "hold_at_bay"},
	"end_of_the_course": {"name": "End of the course", "short": "Pull down", "kind": "attack", "reach": "weapon", "needs": "my_quarry", "damage": 1.5, "head_hit": 25, "cooldown": 2, "fatigue_extra": 6, "motion": "end_of_the_course", "icon": "end_of_the_course"},
	"drive_them_off": {"name": "Drive them off", "short": "Drive off", "kind": "around", "ap": 5, "damage": 0.3, "on_hit": "push", "throws_back": true, "cooldown": 3, "fatigue_extra": 6, "motion": "drive_them_off", "icon": "drive_them_off"},
	"rake_the_line": {"name": "Rake the line", "short": "Rake", "kind": "attack", "reach": "adjacent", "ap": 6, "damage": 0.6, "on_hit": "off_balance", "cooldown": 3, "fatigue_extra": 8, "motion": "rake_the_line", "icon": "rake_the_line"},
	"out_of_the_air": {"name": "Out of the air", "short": "Swat", "kind": "stance", "ap": 3, "fatigue": 4, "cooldown": 2, "motion": "out_of_the_air", "icon": "out_of_the_air"},
	# Step 43f, the peoples' own. "needs" "below": far enough down to stoop on; "far": 4 tiles away or more; "leadable", "shaken": whom a white hound can work on; "armored"; "two_marks".
	"come_up_under": {"name": "Up from below", "short": "Dig", "kind": "attack", "reach": "leap", "range": 4, "ap": 5, "hit": 5, "ignores_shield": true, "cooldown": 2, "fatigue_extra": 6, "icon": "come_up_under"},
	"go_to_ground": {"name": "Go to ground", "short": "Earth", "kind": "stance", "ap": 3, "fatigue": 4, "motion": "go_to_ground", "icon": "go_to_ground"},
	"rip_the_straps": {"name": "Rip the straps", "short": "Straps", "kind": "attack", "reach": "weapon", "needs": "armored", "ap": 5, "no_damage": true, "on_hit": "straps", "cooldown": 1, "fatigue_extra": 4, "motion": "rip_the_straps", "icon": "rip_the_straps"},
	"far_cry": {"name": "The far cry", "short": "Cry", "kind": "attack", "reach": "sight", "range": 8, "needs": "far", "ap": 4, "no_damage": true, "sure": true, "cooldown": 2, "fatigue": 4, "motion": "far_cry", "icon": "far_cry"},
	"lead_astray": {"name": "Lead astray", "short": "Astray", "kind": "attack", "reach": "sight", "range": 5, "needs": "leadable", "ap": 4, "no_damage": true, "sure": true, "cooldown": 2, "fatigue": 4, "motion": "lead_astray", "icon": "lead_astray"},
	"the_third_cry": {"name": "The third cry", "short": "Third cry", "kind": "attack", "reach": "sight", "range": 6, "needs": "shaken", "ap": 5, "no_damage": true, "sure": true, "cooldown": 3, "fatigue": 8, "motion": "the_third_cry", "icon": "the_third_cry"},
	"stoop": {"name": "Stoop", "short": "Stoop", "kind": "attack", "reach": "leap", "range": 7, "needs": "below", "ap": 5, "damage": 1.3, "cooldown": 2, "fatigue_extra": 6, "motion": "stoop", "icon": "stoop"},
	"wings_in_the_face": {"name": "Wings in the face", "short": "Wings", "kind": "attack", "reach": "weapon", "damage": 0.6, "on_hit": "wings", "cooldown": 1, "fatigue_extra": 2, "motion": "wings_in_the_face", "icon": "wings_in_the_face"},
	"drop_a_stone": {"name": "Drop a stone", "short": "Stone", "kind": "attack", "reach": "sight", "range": 8, "ap": 5, "no_damage": true, "sure": true, "cooldown": 3, "fatigue": 8, "motion": "drop_a_stone", "icon": "drop_a_stone"},
	"one_each": {"name": "One each", "short": "One each", "kind": "attack", "reach": "weapon", "needs": "two_marks", "ap": 4, "damage": 1.25, "cooldown": 1, "fatigue_extra": 4, "motion": "one_each", "icon": "one_each"},
	"between_them": {"name": "Between them", "short": "Between", "kind": "attack", "reach": "adjacent", "ap": 3, "no_damage": true, "sure": true, "cooldown": 2, "fatigue": 4, "motion": "between_them", "icon": "between_them"},
	"set_the_pace": {"name": "Set the pace", "short": "Pace", "kind": "ally", "range": 3, "ap": 3, "cooldown": 2, "fatigue": 6, "motion": "set_the_pace", "icon": "set_the_pace"},
	# Step 42c: the flasks' ("flask": the one carried is gone once used).
	"oil_the_blade": {"name": "Oil the blade", "short": "Oil", "kind": "shout", "ap": 3, "fatigue": 0, "flask": true, "icon": "oil_the_blade"},
	"throw_smoke": {"name": "Throw the smoke pot", "short": "Smoke", "kind": "step", "ap": 4, "fatigue": 3, "flask": true, "icon": "throw_smoke"},
	"throw_fire": {"name": "Throw the fire pot", "short": "Fire", "kind": "step", "ap": 4, "fatigue": 3, "flask": true, "icon": "throw_fire"},
	"break_the_salts": {"name": "Break the salts", "short": "Salts", "kind": "ally", "self": true, "ap": 2, "fatigue": 0, "flask": true, "icon": "break_the_salts"},
	# Step 43d: the noose (whoever tames, with the kit and an empty cage), the handlers' two, the tamed wolf's and boar's thirds.
	"noose": {"name": "Noose", "short": "Noose", "kind": "attack", "reach": "adjacent", "needs": "noose", "ap": 5, "no_damage": true, "sure": true, "fatigue": 10, "icon": "noose"},
	"sic": {"name": "Sic!", "short": "Sic!", "kind": "attack", "reach": "sight", "ap": 2, "no_damage": true, "sure": true, "cooldown": 1, "fatigue": 0, "icon": "sic"},
	"mends_the_paw": {"name": "Mends the paw", "short": "Paw", "kind": "ally", "ap": 3, "fatigue": 0, "once": true, "icon": "mends_the_paw"},
	"unleash_second": {"name": "Loose the second", "short": "Second", "kind": "step", "ap": 3, "fatigue": 0, "icon": "unleash"},
	"two_hunters": {"name": "Two hunters", "short": "Together", "kind": "attack", "reach": "weapon", "ap": 5, "cooldown": 3, "fatigue_extra": 4, "motion": "hamstring", "icon": "two_hunters"},
	"under_the_rim": {"name": "Under the rim", "short": "Rim", "kind": "attack", "reach": "weapon", "ap": 5, "ignores_shield": true, "on_hit": "hook", "cooldown": 2, "fatigue_extra": 4, "motion": "toss", "icon": "under_the_rim"},
	# Step 43e, the tamed monsters' thirds. "needs" "alone": nobody of theirs beside them; "on_ground": no flyer; "armed": a weapon that is no part of a body.
	"silk_bandage": {"name": "Silk bandage", "short": "Silk", "kind": "ally", "ap": 4, "fatigue": 6, "motion": "web", "icon": "silk_bandage"},
	"undermine": {"name": "Undermine", "short": "Mine", "kind": "attack", "reach": "sight", "range": 3, "needs": "on_ground", "ap": 4, "no_damage": true, "sure": true, "cooldown": 3, "fatigue": 8, "motion": "burrow", "icon": "undermine"},
	"cull_the_stray": {"name": "Cull the stray", "short": "Cull", "kind": "attack", "reach": "weapon", "needs": "alone", "ap": 5, "hit": 10, "damage": 1.5, "cooldown": 2, "fatigue_extra": 6, "motion": "drag_down", "icon": "cull_the_stray"},
	"broadside": {"name": "Broadside", "short": "Broadside", "kind": "stance", "ap": 3, "fatigue": 4, "motion": "stand_at_bay", "icon": "broadside"},
	"eat_the_blade": {"name": "Eat the blade", "short": "Blade", "kind": "attack", "reach": "weapon", "needs": "armed", "ap": 5, "no_damage": true, "on_hit": "etch", "cooldown": 2, "fatigue_extra": 2, "motion": "blinding_spit", "icon": "eat_the_blade"},
	"carry_them_out": {"name": "Carry them out", "short": "Carry", "kind": "ally", "ap": 4, "cooldown": 3, "fatigue": 10, "icon": "carry_them_out"},
	"to_his_knees": {"name": "To the knees", "short": "Knees", "kind": "attack", "reach": "weapon", "needs": "my_hold", "damage": 0.5, "on_hit": "knees", "cooldown": 2, "fatigue_extra": 6, "motion": "to_his_knees", "icon": "to_his_knees"},
	"drag_down": {"name": "Drag down", "short": "Drag", "kind": "attack", "reach": "weapon", "ap_extra": 1, "hit": -10, "on_hit": "off_balance", "cooldown": 2, "fatigue_extra": 6, "motion": "drag_down", "icon": "drag_down"},
	"web": {"name": "Web", "short": "Web", "kind": "attack", "reach": "adjacent", "ap": 3, "no_damage": true, "on_hit": "net", "cooldown": 3, "fatigue": 6, "motion": "web", "icon": "web"},
	"blinding_spit": {"name": "Blinding spit", "short": "Blind", "kind": "attack", "reach": "weapon", "hit": -5, "damage": 0.5, "on_hit": "dirt", "cooldown": 2, "fatigue_extra": 4, "motion": "blinding_spit", "icon": "blinding_spit"},
	# Step 26: the boars' (their tusks' "actions").
	# Step 46b: the Chudo-Yudo's ("needs" "in_line": in a row or a column with it, within its breath), and what whoever fights it can do about the stumps.
	"snap_up": {"name": "Snap up", "short": "Snap", "kind": "attack", "reach": "weapon", "damage": 0.6, "on_hit": "grip", "cooldown": 2, "fatigue_extra": 2, "motion": "snap_up", "icon": "lock_jaws"},
	"shake_him": {"name": "Shake and throw", "short": "Shake", "kind": "attack", "reach": "adjacent", "needs": "my_hold", "ap": 5, "damage": 0.6, "on_hit": "fling", "throws_back": true, "cooldown": 1, "fatigue": 6, "motion": "shake_him", "icon": "shake_and_fling"},
	"from_above": {"name": "From above", "short": "Above", "kind": "attack", "reach": "weapon", "ap_extra": 1, "ignores_shield": true, "head_hit": 40, "cooldown": 2, "fatigue_extra": 3, "motion": "from_above", "icon": "skull_splitter"},
	"breathe_fire": {"name": "Breathe fire", "short": "Fire", "kind": "attack", "reach": "sight", "range": 4, "needs": "in_line", "ap": 5, "hit": 10, "damage": 0.9, "cooldown": 2, "fatigue": 8, "motion": "breathe_fire", "icon": "throw_fire"},
	"hot_breath": {"name": "Hot breath", "short": "Breath", "kind": "attack", "reach": "adjacent", "ap": 3, "damage": 0.3, "on_hit": "crush", "cooldown": 2, "fatigue": 4, "motion": "hot_breath", "icon": "formic_spray"},
	"swallow_it_down": {"name": "Swallow it down", "short": "Swallow", "kind": "guard", "ap": 4, "cooldown": 3, "fatigue": 4, "motion": "swallow_it_down", "icon": "catch_breath"},
	"call_by_name": {"name": "Call them by name", "short": "Name", "kind": "attack", "reach": "sight", "range": 8, "needs": "frightenable", "ap": 3, "no_damage": true, "sure": true, "cooldown": 1, "fatigue": 2, "motion": "call_by_name", "icon": "call_them_out"},
	"all_at_one": {"name": "All at one", "short": "All", "kind": "attack", "reach": "sight", "range": 8, "ap": 3, "no_damage": true, "sure": true, "cooldown": 2, "fatigue": 2, "motion": "all_at_one", "icon": "hunt_the_chief"},
	"laugh": {"name": "Laugh", "short": "Laugh", "kind": "shout", "ap": 4, "cooldown": 3, "fatigue": 4, "motion": "laugh", "icon": "dread_howl"},
	"stroke_it_on": {"name": "Stroke it on", "short": "Stroke", "kind": "shout", "ap": 5, "cooldown": 2, "fatigue": 4, "motion": "stroke_it_on", "icon": "raise_the_fallen"},
	"point_at": {"name": "Point", "short": "Point", "kind": "attack", "reach": "sight", "range": 5, "ap": 4, "damage": 0.7, "ignores_armor": true, "on_hit": "crush", "cooldown": 2, "fatigue": 4, "motion": "point_at", "icon": "champions_challenge"},
	"sweep_them_back": {"name": "Sweep them back", "short": "Brush", "kind": "around", "ap": 4, "damage": 0.5, "on_hit": "push", "throws_back": true, "cooldown": 2, "fatigue": 6, "motion": "sweep_them_back", "icon": "drive_them_off"},
	"take_a_brand": {"name": "Take a brand", "short": "Brand", "kind": "guard", "ap": 2, "fatigue": 0, "icon": "throw_fire"},
	"throw_at_the_hut": {"name": "Throw something at the hut", "short": "Hut", "kind": "guard", "ap": 4, "fatigue": 2, "icon": "shake_awake"},  # step 46c
	"burn_the_stump": {"name": "Burn the stump", "short": "Burn", "kind": "guard", "ap": 4, "fatigue": 4, "icon": "throw_fire"},
	# Step 41j: the pond's. "needs" "by_water": beside a pool or flooded ground, and one who can drown; "my_walk": held by it, with a way to the water.
	"clout": {"name": "Clout", "short": "Clout", "kind": "attack", "plain": true, "reach": "weapon", "icon": "bash"},
	"drag_under": {"name": "Drag under", "short": "Under", "kind": "attack", "reach": "adjacent", "needs": "by_water", "ap": 5, "hit": -5, "no_damage": true, "on_hit": "drown", "cooldown": 3, "fatigue": 8, "motion": "drag_under", "icon": "haul_away"},
	"through_the_water": {"name": "Through the water", "short": "Dive", "kind": "step", "ap": 3, "cooldown": 2, "fatigue": 5, "motion": "through_the_water", "icon": "burrow"},
	"open_the_sluice": {"name": "Open the sluice", "short": "Sluice", "kind": "shout", "ap": 4, "cooldown": 4, "fatigue": 6, "motion": "open_the_sluice", "icon": "silk_the_ground"},
	"song_over_the_water": {"name": "Song over the water", "short": "Song", "kind": "attack", "reach": "sight", "range": 6, "needs": "singable", "ap": 4, "no_damage": true, "sure": true, "cooldown": 2, "fatigue": 4, "motion": "song_over_the_water", "icon": "lead_astray"},
	"comb_the_water": {"name": "Comb the water", "short": "Comb", "kind": "attack", "reach": "sight", "range": 5, "needs": "dry", "ap": 4, "no_damage": true, "sure": true, "cooldown": 3, "fatigue": 6, "motion": "comb_the_water", "icon": "silk_the_ground"},
	"tickle": {"name": "Tickle", "short": "Tickle", "kind": "attack", "reach": "adjacent", "ap": 4, "no_damage": true, "on_hit": "tickle", "cooldown": 2, "fatigue": 4, "motion": "tickle", "icon": "go_for_the_hand"},
	"clutch": {"name": "Clutch", "short": "Clutch", "kind": "attack", "reach": "weapon", "damage": 0.5, "on_hit": "grip", "cooldown": 2, "fatigue_extra": 2, "motion": "clutch", "icon": "grave_grip"},
	"pull_to_the_water": {"name": "Pull to the water", "short": "Pull", "kind": "attack", "reach": "adjacent", "needs": "my_walk", "ap": 4, "no_damage": true, "sure": true, "cooldown": 1, "fatigue": 4, "motion": "pull_to_the_water", "icon": "drag_him_out"},
	"lungful": {"name": "Lungful", "short": "Lungful", "kind": "attack", "reach": "adjacent", "ap": 3, "no_damage": true, "on_hit": "chill", "cooldown": 3, "fatigue": 4, "motion": "lungful", "icon": "blinding_spit"},
	# Step 41i: the bronze birds' ("needs" "wounded": bleeding, or below half their Health; their icons borrowed until painted), and what
	# anybody can do with them near (Battle.actions_of).
	"loose_a_feather": {"name": "Loose a feather", "short": "Feather", "kind": "attack", "plain": true, "reach": "weapon", "icon": "shoot"},
	"bronze_rain": {"name": "Bronze rain", "short": "Rain", "kind": "area", "reach": "weapon", "ap": 6, "no_damage": true, "sure": true, "cooldown": 3, "fatigue": 8, "motion": "bronze_rain", "icon": "rain_of_arrows"},
	"take_wing": {"name": "Take wing", "short": "Wing", "kind": "step", "ap": 3, "cooldown": 2, "fatigue": 5, "motion": "take_wing", "icon": "scuttle_back"},
	"pick_the_wound": {"name": "Pick the wound", "short": "Pick", "kind": "attack", "reach": "adjacent", "needs": "wounded", "ap": 4, "hit": 10, "damage": 0.8, "ignores_armor": true, "cooldown": 2, "fatigue_extra": 2, "motion": "pick_the_wound", "icon": "find_the_gap"},
	"dive": {"name": "Dive", "short": "Dive", "kind": "attack", "reach": "leap", "range": 5, "ap": 5, "hit": 10, "on_hit": "opened", "cooldown": 2, "fatigue_extra": 5, "motion": "dive", "icon": "pounce"},
	"snatch_up": {"name": "Snatch up", "short": "Snatch", "kind": "attack", "reach": "adjacent", "needs": "liftable", "ap": 5, "no_damage": true, "on_hit": "snatch", "cooldown": 3, "fatigue": 10, "motion": "snatch_up", "icon": "carry_them_out"},
	"thorn_feather": {"name": "Thorn feather", "short": "Thorn", "kind": "attack", "reach": "sight", "range": 3, "ap": 4, "damage": 0.5, "on_hit": "root", "cooldown": 3, "fatigue": 6, "motion": "thorn_feather", "icon": "pinning_throw"},
	"wing_of_knives": {"name": "Wing of knives", "short": "Wing", "kind": "around", "ap": 5, "damage": 0.5, "on_hit": "push", "throws_back": true, "cooldown": 3, "fatigue_extra": 6, "motion": "wing_of_knives", "icon": "drive_them_off"},
	"foul_the_ground": {"name": "Foul the ground", "short": "Foul", "kind": "shout", "ap": 4, "cooldown": 4, "fatigue": 6, "motion": "foul_the_ground", "icon": "acid_spatter"},
	"clatter": {"name": "Clatter", "short": "Clatter", "kind": "shout", "ap": 4, "cooldown": 3, "fatigue": 6, "motion": "clatter", "icon": "call_the_hunt"},
	"make_a_din": {"name": "Make a din", "short": "Din", "kind": "shout", "ap": 3, "cooldown": 2, "fatigue": 4, "icon": "bash"},
	"gore": {"name": "Gore", "short": "Gore", "kind": "attack", "plain": true, "reach": "weapon", "icon": "gore"},
	# Step 29: the gold ants' soldiers and queen: jaws that close on a leg and hold it (the stake's rule; its icon borrowed).
	"lock_jaws": {"name": "Lock jaws", "short": "Lock", "kind": "attack", "reach": "weapon", "hit": -5, "damage": 0.7, "on_hit": "grip", "cooldown": 2, "fatigue_extra": 4, "motion": "lock_jaws", "icon": "lock_jaws"},
	# Step 38f, the undead's: a kit's own ("actions" in KITS), on top of what their gear brings. "hand": the hand it comes from,
	# whatever the weapon lists; "needs" "shielded": only at someone whose shield still counts; an "ally" of theirs within "range".
	"heap_of_bones": {"name": "Heap of bones", "short": "Heap", "kind": "guard", "ap": 3, "once": true, "fatigue": 0, "icon": "heap_of_bones"},
	"grave_cold_arrow": {"name": "Grave-cold arrow", "short": "Cold arrow", "kind": "attack", "reach": "weapon", "ap_extra": 1, "on_hit": "chill", "cooldown": 2, "fatigue_extra": 2, "icon": "grave_cold_arrow"},
	"lock_shields": {"name": "Lock shields", "short": "Lock", "kind": "stance", "ap": 4, "fatigue": 0, "icon": "lock_shields"},
	"pilum_in_the_shield": {"name": "Pilum in the shield", "short": "Pilum", "kind": "attack", "reach": "weapon", "hand": "left_hand", "needs": "shielded", "damage": 0.3, "on_hit": "foul", "cooldown": 2, "fatigue_extra": 0, "icon": "pilum_in_the_shield"},
	"none_shall_pass": {"name": "None shall pass", "short": "Bar", "kind": "stance", "ap": 4, "fatigue": 0, "icon": "none_shall_pass"},
	"grave_grip": {"name": "Grave grip", "short": "Grip", "kind": "attack", "reach": "adjacent", "ap": 3, "no_damage": true, "on_hit": "grave_grip", "cooldown": 2, "fatigue": 0, "icon": "grave_grip"},
	"sworn_swap": {"name": "Sworn swap", "short": "Swap", "kind": "ally", "ap": 3, "cooldown": 2, "fatigue": 0, "icon": "sworn_swap"},
	"raiders_rush": {"name": "Raider's rush", "short": "Rush", "kind": "attack", "reach": "charge", "range": 3, "ap_extra": 0, "hit": 5, "cooldown": 3, "fatigue_extra": 0, "icon": "raiders_rush"},
	"champions_challenge": {"name": "Champion's challenge", "short": "Challenge", "kind": "attack", "reach": "sight", "range": 6, "ap": 3, "no_damage": true, "sure": true, "cooldown": 4, "fatigue": 0, "icon": "champions_challenge"},
	"raise_the_fallen": {"name": "Raise the fallen", "short": "Raise", "kind": "shout", "ap": 5, "uses": 2, "fatigue": 0, "icon": "raise_the_fallen"},
	"command_of_the_dead": {"name": "Command of the dead", "short": "Command", "kind": "ally", "range": 4, "ap": 4, "cooldown": 4, "fatigue": 0, "icon": "command_of_the_dead"},
	"grave_chill": {"name": "Grave chill", "short": "Chill", "kind": "shout", "ap": 5, "once": true, "fatigue": 0, "icon": "grave_chill"},
	"wake_the_host": {"name": "Wake the host", "short": "Wake", "kind": "shout", "ap": 6, "once": true, "fatigue": 0, "icon": "wake_the_host"},
	"word_of_the_king": {"name": "Word of the king", "short": "Word", "kind": "shout", "ap": 5, "once": true, "fatigue": 0, "icon": "word_of_the_king"},
	"crowns_due": {"name": "Crown's due", "short": "Due", "kind": "attack", "reach": "adjacent", "ap": 4, "no_damage": true, "on_hit": "drain", "cooldown": 3, "fatigue": 0, "icon": "crowns_due"},
	# Step 38g, the orcs' ("shield": only with one on the arm; "add": damage added to the roll).
	"prove_yourself": {"name": "Prove yourself", "short": "Prove", "kind": "attack", "reach": "weapon", "needs": "blooded", "hit": 15, "add": 2, "cooldown": 2, "fatigue_extra": 2, "icon": "prove_yourself"},
	"tusk_butt": {"name": "Tusk butt", "short": "Butt", "kind": "attack", "reach": "adjacent", "ap": 3, "damage": 0.3, "damage_kind": "blunt", "on_hit": "daze", "cooldown": 3, "fatigue": 6, "throws_back": true, "icon": "tusk_butt"},
	"blood_frenzy": {"name": "Blood frenzy", "short": "Frenzy", "kind": "guard", "ap": 2, "cooldown": 3, "fatigue": 4, "icon": "blood_frenzy"},
	"iron_advance": {"name": "Iron advance", "short": "Advance", "kind": "guard", "ap": 2, "cooldown": 2, "fatigue": 4, "icon": "iron_advance"},
	"spiked_ram": {"name": "Spiked ram", "short": "Ram", "kind": "attack", "reach": "adjacent", "shield": true, "ap": 4, "no_damage": true, "on_hit": "ram", "cooldown": 2, "fatigue": 8, "motion": "shield_punch", "throws_back": true, "icon": "spiked_ram"},
	"pinning_throw": {"name": "Pinning throw", "short": "Pin", "kind": "attack", "reach": "weapon", "hand": "left_hand", "damage": 0.7, "on_hit": "root", "cooldown": 3, "fatigue_extra": 2, "icon": "pinning_throw"},
	"two_at_once": {"name": "Two at once", "short": "Two", "kind": "attack", "reach": "weapon", "hand": "left_hand", "hit": -10, "cooldown": 3, "fatigue_extra": 0, "icon": "two_at_once"},
	"skull_splitter": {"name": "Skull-splitter", "short": "Skull", "kind": "attack", "reach": "weapon", "ap_extra": 1, "head_hit": 40, "cooldown": 2, "fatigue_extra": 4, "icon": "skull_splitter"},
	"bellowed_order": {"name": "Bellowed order", "short": "Order", "kind": "ally", "range": 4, "ap": 4, "cooldown": 3, "fatigue": 4, "icon": "bellowed_order"},
	"blood_oath": {"name": "Blood oath", "short": "Oath", "kind": "shout", "ap": 5, "once": true, "fatigue": 6, "icon": "blood_oath"},
	"make_an_example": {"name": "Make an example", "short": "Example", "kind": "attack", "reach": "weapon", "ap_extra": 1, "hit": -5, "cooldown": 3, "fatigue_extra": 4, "icon": "make_an_example"},
	"drive_them_forward": {"name": "Drive them forward", "short": "Drive", "kind": "shout", "ap": 4, "once": true, "fatigue": 6, "icon": "drive_them_forward"},
	"throw_down": {"name": "Throw down", "short": "Throw down", "kind": "attack", "reach": "adjacent", "ap": 5, "no_damage": true, "on_hit": "throw_down", "cooldown": 3, "fatigue": 10, "throws_back": true, "icon": "throw_down"},
	"hunt_the_chief": {"name": "Hunt the chief", "short": "Hunt", "kind": "shout", "ap": 3, "cooldown": 4, "fatigue": 4, "icon": "hunt_the_chief"},
	"gather_the_clans": {"name": "Gather the clans", "short": "Gather", "kind": "shout", "ap": 6, "once": true, "fatigue": 6, "icon": "gather_the_clans"},
	"bone_banner": {"name": "Bone banner", "short": "Banner", "kind": "guard", "ap": 4, "once": true, "fatigue": 4, "icon": "bone_banner"},
	"earth_shaker": {"name": "Earth-shaker", "short": "Shaker", "kind": "shout", "ap": 6, "cooldown": 3, "fatigue": 12, "icon": "earth_shaker"},
	# Step 38h, the goblins'.
	"stab_and_scurry": {"name": "Stab and scurry", "short": "Scurry", "kind": "attack", "reach": "weapon", "cooldown": 2, "fatigue_extra": 2, "icon": "stab_and_scurry"},
	"shoot_from_behind": {"name": "Shoot from behind", "short": "Behind", "kind": "attack", "reach": "weapon", "ap_extra": 1, "over_heads": true, "cooldown": 2, "fatigue_extra": 2, "icon": "shoot_from_behind"},
	"eye_shot": {"name": "Eye shot", "short": "Eye", "kind": "attack", "reach": "weapon", "ap_extra": 1, "hit": -10, "on_hit": "eye", "cooldown": 3, "fatigue_extra": 2, "icon": "eye_shot"},
	"leg_cut": {"name": "Leg cut", "short": "Legs", "kind": "attack", "reach": "weapon", "range": 2, "damage": 0.6, "on_hit": "off_balance", "cooldown": 2, "fatigue_extra": 3, "icon": "leg_cut"},
	"whip_them_on": {"name": "Whip them on", "short": "Whip", "kind": "ally", "range": 3, "ap": 3, "cooldown": 2, "fatigue": 4, "icon": "whip_them_on"},
	"behind_you_lads": {"name": "Behind you, lads", "short": "Hide", "kind": "guard", "ap": 2, "cooldown": 2, "fatigue": 2, "icon": "behind_you_lads"},
	"shiny_ones_first": {"name": "Shiny ones first", "short": "Shiny", "kind": "shout", "ap": 3, "cooldown": 4, "fatigue": 4, "icon": "shiny_ones_first"},
	"crack_the_whip": {"name": "Crack the whip", "short": "Crack", "kind": "shout", "ap": 4, "once": true, "fatigue": 6, "icon": "crack_the_whip"},
	"loose": {"name": "Loose!", "short": "Loose!", "kind": "attack", "reach": "sight", "ap": 5, "no_damage": true, "sure": true, "once": true, "fatigue": 4, "icon": "loose"},
	"net_them": {"name": "Net them!", "short": "Net them", "kind": "shout", "ap": 3, "once": true, "fatigue": 4, "icon": "net_them"},
	"throne_of_shields": {"name": "Throne of shields", "short": "Throne", "kind": "stance", "ap": 4, "fatigue": 4, "icon": "throne_of_shields"},
	"bring_me_its_head": {"name": "Bring me its head!", "short": "Its head", "kind": "attack", "reach": "sight", "ap": 3, "no_damage": true, "sure": true, "cooldown": 4, "fatigue": 4, "icon": "bring_me_its_head"},
	"the_kings_teeth": {"name": "The King's Teeth", "short": "Teeth", "kind": "shout", "ap": 6, "once": true, "fatigue": 6, "icon": "the_kings_teeth"},
	# What the moment opens to whoever stands beside an enemy's bone banner (Battle.actions_of).
	"tear_it_down": {"name": "Tear it down", "short": "Tear down", "kind": "guard", "ap": 4, "fatigue": 6, "icon": "tear_it_down"},
	# What the moment opens to whoever has a pilum in the shield (Battle.actions_of).
	"wrench_free": {"name": "Wrench it free", "short": "Wrench", "kind": "guard", "ap": 3, "fatigue": 6, "icon": "wrench_free"},
	# Step 38e, the boars' kits. "reach" "charge": whoever a straight run of "range" tiles ends beside. A "step" of theirs picks the
	# tile beside it the way they run (Mechanics.run_through).
	"charge": {"name": "Charge", "short": "Charge", "kind": "attack", "reach": "charge", "range": 4, "ap": 5, "cooldown": 2, "fatigue_extra": 6, "throws_back": true, "motion": "charge", "icon": "charge"},
	"toss": {"name": "Toss", "short": "Toss", "kind": "attack", "reach": "adjacent", "ap": 5, "hit": -10, "on_hit": "toss", "throws_back": true, "cooldown": 3, "fatigue_extra": 6, "motion": "toss", "icon": "toss"},
	"trample": {"name": "Trample", "short": "Trample", "kind": "step", "range": 3, "ap": 6, "damage": 0.5, "on_hit": "off_balance", "throws_back": true, "cooldown": 3, "fatigue_extra": 8, "motion": "trample", "icon": "boar_trample"},
	"stand_at_bay": {"name": "Stand at bay", "short": "At bay", "kind": "stance", "ap": 4, "fatigue": 8, "motion": "stand_at_bay", "icon": "stand_at_bay"},
	"shoulder_barge": {"name": "Shoulder barge", "short": "Barge", "kind": "attack", "reach": "adjacent", "ap": 4, "damage": 0.5, "on_hit": "barge", "throws_back": true, "cooldown": 2, "fatigue_extra": 4, "motion": "shoulder_barge", "icon": "shoulder_barge"},
	"razor_sweep": {"name": "Razor sweep", "short": "Razor", "kind": "around", "ap": 5, "hit": -10, "cooldown": 3, "fatigue_extra": 6, "motion": "razor_sweep", "icon": "razor_sweep"},
	"gouging_run": {"name": "Gouging run", "short": "Gouge", "kind": "step", "range": 3, "most": 1, "ap": 5, "throws_back": true, "cooldown": 3, "fatigue_extra": 6, "motion": "gouging_run", "icon": "gouging_run"},
	"shake_it_off": {"name": "Shake it off", "short": "Shake", "kind": "guard", "ap": 3, "once": true, "fatigue": 0, "motion": "shake_it_off", "icon": "shake_it_off"},
	# Step 38d, the spiders' kits. "needs" "netted": in a net or a web, and there is room to drag them; "seized": held in any way.
	"pounce": {"name": "Pounce", "short": "Pounce", "kind": "attack", "reach": "leap", "range": 4, "ap": 5, "hit": 15, "once": true, "fatigue_extra": 6, "motion": "pounce", "icon": "pounce"},
	"reel_in": {"name": "Reel in", "short": "Reel", "kind": "attack", "reach": "sight", "range": 3, "needs": "netted", "ap": 3, "no_damage": true, "sure": true, "cooldown": 2, "fatigue": 6, "motion": "reel_in", "icon": "reel_in"},
	"acid_spatter": {"name": "Acid spatter", "short": "Spatter", "kind": "area", "reach": "weapon", "ap": 6, "no_damage": true, "sure": true, "cooldown": 3, "fatigue": 8, "motion": "acid_spatter", "icon": "acid_spatter"},
	"scuttle_back": {"name": "Scuttle back", "short": "Scuttle", "kind": "step", "ap": 3, "cooldown": 2, "fatigue": 6, "icon": "scuttle_back"},
	"spawn": {"name": "Spawn spiderlings", "short": "Spawn", "kind": "shout", "ap": 5, "uses": 2, "fatigue": 8, "motion": "spawn", "icon": "spawn"},
	"cocoon": {"name": "Cocoon", "short": "Cocoon", "kind": "attack", "reach": "adjacent", "needs": "seized", "ap": 6, "no_damage": true, "on_hit": "cocoon", "cooldown": 4, "fatigue": 10, "motion": "cocoon", "icon": "cocoon"},
	"silk_the_ground": {"name": "Silk the ground", "short": "Silk", "kind": "step", "ap": 4, "cooldown": 3, "fatigue": 8, "motion": "silk_the_ground", "icon": "silk_the_ground"},
	# Step 38c, the wolves' kits. "reach" "leap": whoever a leap of "range" tiles lands beside ("in_line": straight, nothing in the
	# way); "maims": the chance of a lasting injury times this.
	"harry": {"name": "Harry", "short": "Harry", "kind": "attack", "reach": "weapon", "ap": 4, "cooldown": 2, "fatigue_extra": 2, "motion": "harry", "icon": "harry"},
	"circle_the_prey": {"name": "Circle the prey", "short": "Circle", "kind": "step", "ap": 2, "cooldown": 1, "fatigue": 4, "icon": "circle_the_prey"},
	"lunge": {"name": "Lunge", "short": "Lunge", "kind": "attack", "reach": "leap", "range": 3, "in_line": true, "ap": 5, "hit": 10, "cooldown": 3, "fatigue_extra": 6, "motion": "lunge", "icon": "lunge"},
	"call_the_hunt": {"name": "Call the hunt", "short": "Hunt", "kind": "shout", "ap": 4, "once": true, "fatigue": 6, "motion": "call_the_hunt", "icon": "call_the_hunt"},
	"bone_breaker": {"name": "Bone-breaker", "short": "Break", "kind": "attack", "reach": "weapon", "ap": 5, "hit": -10, "on_hit": "bone", "maims": 2.0, "cooldown": 3, "fatigue_extra": 6, "motion": "bone_breaker", "icon": "bone_breaker"},
	"dread_howl": {"name": "Dread howl", "short": "Howl", "kind": "shout", "ap": 4, "once": true, "fatigue": 8, "motion": "dread_howl", "icon": "dread_howl"},
	"shake_and_fling": {"name": "Shake and fling", "short": "Fling", "kind": "attack", "reach": "adjacent", "ap": 5, "on_hit": "fling", "throws_back": true, "cooldown": 2, "fatigue_extra": 6, "motion": "shake_and_fling", "icon": "shake_and_fling"},
	# Step 38b, the ants' kits (docs/monster_kits.md). "reach" "sight": whoever it sees within "range"; "needs": only an enemy already
	# "held" (gripped, netted or off balance) or in its own jaws ("my_hold"); "certain": it cannot miss; "past_armor": at least this
	# share goes past the armor, whatever its condition. "motion", their clips' names.
	"formic_spray": {"name": "Formic spray", "short": "Spray", "kind": "attack", "reach": "sight", "range": 2, "ap": 3, "damage": 0.3, "ignores_armor": true, "cooldown": 2, "fatigue": 6, "motion": "formic_spray", "icon": "formic_spray"},
	"haul_away": {"name": "Haul away", "short": "Haul", "kind": "attack", "reach": "adjacent", "needs": "held", "ap": 4, "no_damage": true, "on_hit": "haul", "cooldown": 2, "fatigue": 8, "motion": "haul_away", "icon": "haul_away"},
	"burrow": {"name": "Burrow", "short": "Burrow", "kind": "guard", "ap": 3, "once": true, "fatigue": 6, "motion": "burrow", "icon": "burrow"},
	"crushing_hold": {"name": "Crushing hold", "short": "Crush", "kind": "attack", "reach": "adjacent", "needs": "my_hold", "ap": 4, "certain": true, "damage": 0.6, "past_armor": 0.34, "on_hit": "crush", "cooldown": 1, "fatigue_extra": 2, "motion": "crushing_hold", "icon": "crushing_hold"},
	"shield_the_brood": {"name": "Shield the brood", "short": "Guard", "kind": "guard", "ap": 3, "fatigue": 6, "motion": "shield_the_brood", "icon": "shield_the_brood"},
	"rally_scent": {"name": "Rally scent", "short": "Rally", "kind": "shout", "ap": 4, "cooldown": 3, "fatigue": 6, "motion": "rally_scent", "icon": "rally_scent"},
	"call_the_brood": {"name": "Call the brood", "short": "Call", "kind": "shout", "ap": 5, "uses": 2, "fatigue": 8, "motion": "call_the_brood", "icon": "call_the_brood"},
	"mark_for_the_brood": {"name": "Mark for the brood", "short": "Mark", "kind": "attack", "reach": "sight", "ap": 3, "no_damage": true, "sure": true, "cooldown": 3, "fatigue": 4, "motion": "mark_for_the_brood", "icon": "mark_for_the_brood"},
	"bowl_over": {"name": "Bowl over", "short": "Bowl", "kind": "attack", "reach": "weapon", "hit": -5, "damage": 0.7, "on_hit": "off_balance", "cooldown": 2, "fatigue_extra": 5, "throws_back": true, "motion": "bowl_over", "icon": "bowl_over"},
	# More than a blow.
	"aimed_shot": {"name": "Aimed shot", "short": "Aimed", "kind": "attack", "reach": "weapon", "ap_extra": AIMED_SHOT_EXTRA_AP, "hit": AIMED_SHOT_HIT, "cooldown": 2, "fatigue_extra": 4, "icon": "aimed_shot"},
	"point_blank": {"name": "Point blank", "short": "Point blank", "kind": "attack", "reach": "weapon", "range": 2, "hit": 20, "cooldown": 2, "fatigue_extra": 0, "icon": "point_blank"},
	"overhead_cut": {"name": "Headsman's cut", "short": "Headsman", "kind": "attack", "reach": "weapon", "ap_extra": 1, "hit": -15, "damage": 1.5, "head_hit": 20, "cooldown": 2, "fatigue_extra": 8, "icon": "overhead_cut"},
	"hook_shield": {"name": "Hook shield", "short": "Hook", "kind": "attack", "reach": "weapon", "hit": -10, "ignores_shield": true, "on_hit": "hook", "cooldown": 2, "fatigue_extra": 2, "icon": "hook_shield"},
	"daze": {"name": "Ring the helm", "short": "Ring", "kind": "attack", "reach": "weapon", "ap_extra": 1, "on_hit": "daze", "cooldown": 3, "fatigue_extra": 3, "throws_back": true, "icon": "daze"},
	"find_the_gap": {"name": "Find the gap", "short": "Gap", "kind": "attack", "reach": "weapon", "hit": FIND_GAP_HIT, "ignores_armor": true, "cooldown": 2, "fatigue_extra": 0, "icon": "find_the_gap"},
	"sweep": {"name": "Sweep", "short": "Sweep", "kind": "attack", "reach": "adjacent", "ap": 4, "no_damage": true, "on_hit": "off_balance", "cooldown": 3, "fatigue": 10, "throws_back": true, "icon": "sweep"},
	"shield_shove": {"name": "Shield shove", "short": "Shove", "kind": "attack", "reach": "adjacent", "ap": 3, "no_damage": true, "on_hit": "push", "cooldown": 2, "fatigue": 8, "motion": "shield_punch", "throws_back": true, "icon": "shield_shove"},
	"roundhouse": {"name": "Roundhouse", "short": "Roundhouse", "kind": "around", "ap_extra": ROUNDHOUSE_EXTRA_AP, "hit": ROUNDHOUSE_HIT, "cooldown": 2, "fatigue_extra": 8, "icon": "roundhouse"},
	"shield_bash": {"name": "Shield bash", "short": "Shield bash", "kind": "attack", "reach": "adjacent", "damage_kind": "blunt", "ap": SHIELD_BASH_AP, "fatigue": 10, "motion": "shield_punch", "throws_back": true, "icon": "shield_bash"},
	# The third actions (step 18b), one per weapon type, for every weapon of it: each is opened by the skill of the same
	# id, at tier 6 of the type's branch (THIRD_ACTIONS).
	"answering_steel": {"name": "Answering steel", "short": "Answer", "kind": "stance", "ap": 3, "fatigue": 10, "icon": "answering_steel"},
	"stake_down": {"name": "Stake down", "short": "Stake", "kind": "attack", "reach": "weapon", "on_hit": "root", "cooldown": 3, "fatigue_extra": 4, "icon": "stake_down"},
	"make_kindling": {"name": "Make kindling", "short": "Kindling", "kind": "attack", "reach": "weapon", "on_hit": "splinter", "cooldown": 2, "fatigue_extra": 4, "icon": "make_kindling"},
	"break_their_nerve": {"name": "Break their nerve", "short": "Nerve", "kind": "attack", "reach": "weapon", "ap_extra": 1, "hit": -10, "on_hit": "nerve", "cooldown": 3, "fatigue_extra": 5, "icon": "break_their_nerve"},
	"last_kindness": {"name": "Last kindness", "short": "Kindness", "kind": "attack", "reach": "weapon", "ap_extra": 1, "mercy": true, "cooldown": 2, "fatigue_extra": 4, "icon": "last_kindness"},
	# Step 33b-2 (docs/cleaver_and_flail_skills.md): the polearm's plain blow and the three new types' own and third actions.
	# "gap_step": it meets the armor as if that many conditions more worn; "wound": its wound bleeds from any Health that
	# reaches flesh (a cleaver's grievous wound, Battle.GRIEVOUS_MIN otherwise). Whirl's free blow ("whirl_blow") is no button.
	# Their icons are borrowed from the nearest painted action until their own are painted.
	"strike": {"name": "Strike", "short": "Strike", "kind": "attack", "plain": true, "reach": "weapon", "icon": "strike"},
	"open_the_wound": {"name": "Open the wound", "short": "Wound", "kind": "attack", "reach": "weapon", "ap_extra": 1, "hit": -10, "gap_step": 1, "wound": true, "cooldown": 2, "fatigue_extra": 3, "icon": "open_the_wound"},
	"pull_down": {"name": "Pull down", "short": "Pull", "kind": "attack", "reach": "weapon", "on_hit": "pull", "cooldown": 3, "fatigue_extra": 4, "throws_back": true, "icon": "pull_down"},
	"hack_away": {"name": "Hack away", "short": "Hack", "kind": "attack", "reach": "weapon", "ap_extra": 2, "hit": -10, "cooldown": 3, "fatigue_extra": 6, "icon": "hack_away"},
	"whirl": {"name": "Whirl", "short": "Whirl", "kind": "stance", "ap": 4, "fatigue": 10, "cooldown": 3, "icon": "whirl"},
	"whirl_blow": {"name": "Whirl", "short": "Whirl", "kind": "attack", "reach": "adjacent", "hit": WHIRL_HIT, "fatigue_extra": 0, "icon": "whirl_of_steel"},
	"cleave_the_helm": {"name": "Cleave the helm", "short": "Cleave", "kind": "attack", "reach": "weapon", "ap_extra": 2, "head_hit": 40, "cooldown": 3, "fatigue_extra": 8, "icon": "cleave_the_helm"},
	"rain_of_arrows": {"name": "Rain of arrows", "short": "Rain", "kind": "area", "reach": "weapon", "ap_extra": 2, "hit": -20, "over_heads": true, "cooldown": 3, "fatigue_extra": 8, "icon": "rain_of_arrows"},
	"bolt_through": {"name": "Bolt through", "short": "Through", "kind": "attack", "reach": "weapon", "ap_extra": 1, "through": 1, "cooldown": 2, "fatigue_extra": 4, "icon": "bolt_through"},
	# The free hand's (step 18c), each opened by the skill of the same id.
	"by_the_collar": {"name": "By the collar", "short": "Collar", "kind": "attack", "reach": "adjacent", "ap": 3, "no_damage": true, "on_hit": "swing_round", "cooldown": 2, "fatigue": 8, "icon": "by_the_collar"},
	"false_blow": {"name": "False blow", "short": "Feint", "kind": "attack", "reach": "weapon", "ap": 2, "hit": 20, "no_damage": true, "on_hit": "opened", "cooldown": 2, "fatigue": 5, "icon": "false_blow"},
	# Two weapons' mastery (step 18d): both weapons at everyone around.
	"whirl_of_steel": {"name": "Whirl of steel", "short": "Whirl", "kind": "around", "ap_extra": 2, "hit": -10, "cooldown": 3, "fatigue_extra": 12, "icon": "whirl_of_steel"},
	# Stances: until their next turn, one at a time.
	"shield_wall": {"name": "Shield Wall", "short": "Wall", "kind": "stance", "ap": SHIELD_WALL_AP, "fatigue": 10, "icon": "shield_wall"},
	"parry": {"name": "Parry", "short": "Parry", "kind": "stance", "ap": 3, "fatigue": 8, "icon": "parry"},
	"spearwall": {"name": "Levelled spear", "short": "Levelled", "kind": "stance", "ap": 4, "fatigue": 10, "icon": "spearwall"},
	# The skills' own (step 18e), each opened by the skill of the same id. Kinds: "step" (a tile next to them is picked), "ally"
	# (one of their side next to them; "self": or themselves), "guard" (at once, until their next turn, beside any stance), and
	# "sure": no roll.
	"slip_past": {"name": "Slip past", "short": "Slip", "kind": "step", "ap": 2, "cooldown": 1, "fatigue": 8, "icon": "slip_past"},
	"trade_places": {"name": "Trade places", "short": "Trade", "kind": "ally", "ap": 3, "cooldown": 2, "fatigue": 8, "icon": "trade_places"},
	"call_them_out": {"name": "Call them out", "short": "Call out", "kind": "attack", "reach": "adjacent", "ap": 2, "no_damage": true, "sure": true, "cooldown": 2, "fatigue": 5, "icon": "call_them_out"},
	"heels_in_the_mud": {"name": "Heels in the mud", "short": "Heels", "kind": "guard", "ap": 2, "fatigue": 5, "icon": "heels_in_the_mud"},
	"bind_the_wound": {"name": "Bind the wound", "short": "Bind", "kind": "ally", "self": true, "ap": 4, "fatigue": 8, "icon": "bind_the_wound"},
	"sound_the_horn": {"name": "Sound the horn", "short": "Horn", "kind": "shout", "ap": 5, "once": true, "fatigue": 10, "icon": "sound_the_horn"},
	"war_cry": {"name": "War Cry", "short": "Cry", "kind": "shout", "ap": WAR_CRY_AP, "once": true, "fatigue": 15, "icon": "war_cry"},
	# Step 19c: open to everyone, at any time of their turn, also when exhausted: it ends the turn and gives back
	# CATCH_BREATH_RECOVERY fatigue at once; each enemy next to them gets a free attack first (the owner, 2026-12-11).
	# Its picture is not painted yet (a Gemini prompt to write): until then its button shows its name.
	# The backgrounds' and the winged's (step 18g-2), each opened by the skill of the same id. "thrown": an enemy within NET_RANGE in
	# plain sight, whatever the weapon; "uses": how many times a battle. They borrow their branch's picture until theirs is painted.
	"cast_the_net": {"name": "Cast the net", "short": "Net", "kind": "attack", "reach": "thrown", "ap": 4, "no_damage": true, "on_hit": "net", "once": true, "fatigue": 8, "icon": "cast_the_net"},
	"dirt_in_the_eyes": {"name": "Dirt in the eyes", "short": "Dirt", "kind": "attack", "reach": "adjacent", "ap": 2, "no_damage": true, "on_hit": "dirt", "cooldown": 2, "fatigue": 5, "icon": "dirt_in_the_eyes"},
	"set_a_snare": {"name": "Set a snare", "short": "Snare", "kind": "step", "ap": 3, "uses": 2, "cooldown": 1, "fatigue": 6, "icon": "set_a_snare"},
	"bitter_draught": {"name": "Bitter draught", "short": "Draught", "kind": "ally", "ap": 3, "once": true, "fatigue": 5, "icon": "bitter_draught"},
	"play_dead": {"name": "Play dead", "short": "Play dead", "kind": "guard", "ap": 3, "once": true, "fatigue": 0, "icon": "play_dead"},
	"wind_rider": {"name": "Wind rider", "short": "Wind", "kind": "guard", "ap": 0, "once": true, "fatigue": 0, "icon": "wind_rider"},
	# Step 38a: what the moment opens to anyone (Battle.actions_of): a friend in a cocoon beside them, an enemy's bones underfoot.
	# Their icons are borrowed. ("reach" "sight", for the kits: an enemy in sight, no farther than "range".)
	"cut_free": {"name": "Cut them free", "short": "Free", "kind": "ally", "ap": 4, "fatigue": 6, "icon": "cut_free"},
	# Step 36d: a friend asleep beside them, or getting up, when a camp is caught at night (BattleCamp).
	"shake_awake": {"name": "Shake awake", "short": "Shake", "kind": "ally", "ap": 2, "fatigue": 0, "icon": "shake_awake"},
	"scatter_bones": {"name": "Scatter the bones", "short": "Scatter", "kind": "guard", "ap": 3, "fatigue": 6, "icon": "scatter_bones"},
	"catch_breath": {"name": "Catch breath", "short": "Breathe", "kind": "rest", "ap": 0, "fatigue": 0, "icon": "catch_breath"},
	# Step 36a: offered beside cover, while the fog of war counts (Battle.actions_of, Battle.hide_distance).
	"lie_low": {"name": "Lie low", "short": "Lie low", "kind": "guard", "ap": 3, "fatigue": 0, "icon": "lie_low"},
	# Step 23h-1: swaps an item of the bag with what is held (a window asks which: Battle.swap_from_bag). No picture yet.
	"use_bag": {"name": "Bag", "short": "Bag", "kind": "bag", "ap": BAG_SWAP_AP, "fatigue": 3, "icon": "use_bag"},
}
## Step 23h-1: the action that opens the bag in battle (Combatant.action_ids puts it before Catch breath).
const BAG_ACTION := "use_bag"
## Step 19c: the action everyone has (Combatant.action_ids puts it last).
const REST_ACTION := "catch_breath"
## Each weapon family's actions, the plain blow first; a weapon's own "actions" list takes their place (the
## greatsword, the war spear, the war axe).
const FAMILY_ACTIONS := {
	"sword": ["slash", "parry"], "spear": ["thrust", "spearwall"], "axe": ["chop", "hook_shield"],
	"mace": ["bash", "daze"], "dagger": ["stab", "find_the_gap"], "bow": ["shoot", "aimed_shot"],
	"crossbow": ["shoot", "point_blank"], "natural": ["bite"], "thrown": ["throw"],
	"cleaver": ["chop", "open_the_wound"], "flail": ["bash", "daze"], "polearm": ["strike", "pull_down"],  # step 33b-2
}
## Step 18b: each weapon type's third action, for every weapon of the type (those with their own list too); only whoever
## knows the skill of the same id has it (Combatant.action_ids).
const THIRD_ACTIONS := {
	"sword": "answering_steel", "spear": "stake_down", "axe": "make_kindling", "mace": "break_their_nerve",
	"dagger": "last_kindness", "bow": "rain_of_arrows", "crossbow": "bolt_through",
	"cleaver": "hack_away", "flail": "whirl", "polearm": "cleave_the_helm",  # step 33b-2
}
## A shield's actions, unless the shield lists its own. (The Shield bash is the buckler's, when it comes in 17c.)
const SHIELD_ACTIONS := ["shield_wall", "shield_shove"]
## Skills that give an action, whose id they share: the free hand's (step 18c), the Whirl of steel (18d), the roles'
## (18e) and War cry.
const SKILL_ACTIONS := ["by_the_collar", "false_blow", "whirl_of_steel", "slip_past", "trade_places", "call_them_out",
	"heels_in_the_mud", "bind_the_wound", "sound_the_horn", "war_cry",
	"cast_the_net", "dirt_in_the_eyes", "set_a_snare", "bitter_draught", "play_dead", "wind_rider",  # (these six: step 18g-2)
	"cold_nose", "drag_him_out", "hold_at_bay", "end_of_the_course", "drive_them_off", "rake_the_line", "out_of_the_air",  # step 43c, the animals'
	"sic", "mends_the_paw", "two_hunters", "under_the_rim",  # step 43d
	"silk_bandage", "undermine", "cull_the_stray", "broadside", "eat_the_blade", "carry_them_out",  # step 43e
	"rip_the_straps", "the_third_cry", "drop_a_stone", "set_the_pace"]  # step 43f
## Step 12f's technique skills, gone with step 17a (their actions came to the gear): whoever had learned one gets
## its skill point back when the save loads (Combatant.from_dict).
const RETIRED_SKILLS := ["aimed_shot", "shield_bash", "wide_swing"]
## Step 35b: skills renamed; a save holding the old id learns the new one (Combatant.from_dict).
const RENAMED_SKILLS := {"not_yet_touched": "rhythm"}
## Skills with numbers.
const FREE_ATTACK_DODGE := 25     # Fleet-footed
const EXECUTIONER_BONUS := 0.3    # Executioner
const APPRENTICE_BONUS := 0.2     # Quick learner
## Step 18f, the roles (first guesses). Vanguard: A wall of one, Sentinel's AP, Brute force, Rides the blow.
const WALL_OF_ONE := 3
const WALL_OF_ONE_MAX := 9
const SENTINEL_AP := 2
const BRUTE_FORCE_MAX := 3
const RIDES_SHARE := 2.0 / 3.0
## Skirmisher: the tiles of a Running start (and of a Moving target) and its bonus, the straggler, First blood.
const RUN_TILES := 2
const RUNNING_START_HIT := 10
const STRAGGLER_DAMAGE := 3
const FIRST_BLOOD_DAMAGE := 4
## Veteran: the first round's Initiative, Has their measure, what comes back of a miss, They know the name.
const DAWN_INITIATIVE := 30
const MEASURE_HIT := 5
const MEASURE_MAX := 15
const WASTED_SHARE := 0.5
const NAME_FEAR := -30
## Survivor: Back to the wall, Clots fast, Scar tissue, and the chance a fallen Hard to bury is found alive.
const CORNERED_DEFENSE := 10
const CLOTS_HEALTH := 3
const SCARS_MAX := 3
const BURY_CHANCE := {Outcome.VICTORY: 1.0, Outcome.RETREAT: 0.5, Outcome.DEFEAT: 0.0}
## Leadership: In step, Steady voice and its reach, That one first.
const IN_STEP_FATIGUE := 3
const VOICE_RESOLVE := 10
const VOICE_RANGE := 3
const MARKED_HIT := 10
## On the move: Moving target (against blows, against arrows), Walks it off, Runs them ragged, a tile's AP with the
## Seven-league stride.
const MOVING_DEFENSE := 5
const MOVING_RANGED_DEFENSE := 10
const WALK_OFF_FATIGUE := 8
const RAGGED_AP := 1
const LEAGUE_MOVE_COST := 1
## Step 18g, the backgrounds and races (first guesses): to hit.
const PATIENT_HIT := 10
const DOWNWIND_HIT := 10
const DOWNWIND_RANGE := 3
const BLOOD_TRAIL_HIT := 10
const SHADOWS_HIT := 10
const SHADOWS_DAMAGE := 2
const BANNERS_HIT := 8
const OPENING_HIT := 5
const LONG_WAR_ROUND := 3
const LONG_WAR_BONUS := 5
const PERCH_HIT := 5
const PERCH_RANGED_DEFENSE := 10
const WIND_HIT := 5
const WIND_RANGE := 3
const PARTING_SHOT_LESS := 10
const PRUNED_LESS := 5
const SOOT_LESS := 5
## Defense. KNOWN_FOE_LITTLE: what a skill against one kind of enemy gives against all the others.
const KNOWN_FOE_DEFENSE := 10
const KNOWN_FOE_LITTLE := 3
const TRICK_DEFENSE := 5
const TRICK_MAX := 15
const HARD_TO_SEE := 10
const HARD_TO_SEE_RANGE := 3
const WAGONS_DEFENSE := 10
const WAGONS_ROUNDS := 2
const FEINT_DEFENSE := 15
const CELLAR_DEFENSE := 5
const CELLAR_MAX := 10
const GATE_DEFENSE := 10
const FLOCK_DEFENSE := 10
const STONE_DEFENSE := 2
const STONE_TURNS := 4
## Damage.
const HARVEST_DAMAGE := 2
const NOTCH_DAMAGE := 2
const HEAT_DAMAGE := 2
const WALL_DAMAGE := 3
const ROWS_MAX := 4
const CHARGE_MAX := 4
const DIVE_DAMAGE := 4
const SHARPENED_ROUNDS := 2
const REST_DAMAGE := 1.25
const ANCESTRAL_LEAST := 4
const KILLING_STROKE := 3
const WARD_LESS := 2
const POISON_DAMAGE := 2
const POISON_TURNS := 2
## Step 23e-2, Tearing jaws: a wound bleeds BLEED_DAMAGE Health at the start of each of the target's next BLEED_TURNS turns;
## each new wound adds BLEED_DAMAGE more a turn (at most BLEED_MOST) and starts the turns again. Never the last Health.
const BLEED_DAMAGE := 3
const BLEED_TURNS := 2
const BLEED_MOST := 9
## Step 23e-3, the orcs: Blood fury's damage for each wound taken, and the most wounds it counts; the warband tier from which
## its orcs are born Too stubborn to fall.
const FURY_DAMAGE := 2
const FURY_MOST := 3
const ORC_STUBBORN_TIER := 4
## Fatigue, AP, tiles and the rest.
const DUSK_ROUND := 5
const DUSK_FATIGUE := 4
const STONEFOOT_FATIGUE := 2
const SACK_FATIGUE := 5
const GRIND_FATIGUE := 3
const SLOW_FIRE_FATIGUE := 10
const CROWD_FATIGUE := 5
const CROWD_RANGE := 3
const CLEAR_STAND_AP := 2
const CHIN_AP := 1
const ALARM_INITIATIVE := 10
const LOOSE_TILES := 2
const TRAMPLE_TILES := 3
const LITANY_RANGE := 3
const HEAD_GOLD := 5
const ADAPTABLE_PRACTICE := 1.5
## Step 18g-2, the new actions (first guesses).
const NET_RANGE := 3
## Step 43a, the company's animals: how far one runs when loosed; what a worried heel's next step costs more; how far a dog fetches;
## how much less surely whoever a mastiff holds strikes, and whoever stands beside a war dog at anybody else; how much surer
## a faithful one is of its handler's killer; the test of nerve when the handler falls.
const UNLEASH_TILES := 3
const WORRY_AP := 2
const FETCH_TILES := 5
const ARM_LESS := 15
const UNDERFOOT_LESS := 10
const FAITHFUL_HIT := 10
## Step 43b, the breeds. How much surer shots are at whom an elkhound bays at; how far it noses out the hidden; its bite's damage more to the undead. Damage a
## tile a wolfhound runs adds (twice that to whoever flees). How far a sheepdog runs to bite whoever strikes the one it watches over; how much less surely he
## strikes whom it stands off. How far a war hog's squeal reaches.
const BAY_HIT := 10
const NOSE_RANGE := 6
const GRAVE_DAMAGE := 2
const RUN_DAMAGE := 1
const WATCH_TILES := 3
const STAND_OFF_LESS := 10
const SQUEAL_RANGE := 3
const HANDLER_FELL := -10
## Step 43f, the peoples' own animals. What being led by one of its own people gives an animal (surer to hit, Resolve). A badger gone to ground: how much less surely it
## is struck by hand (shots miss it); how many times its claws' damage rips off in armor. How far a white hound has to be for its cry to frighten, and how much harder each tile
## beyond makes it; how far somebody follows it. Blows at an eagle; how much less surely whoever has its wings in the face may strike; its stone. Coursers: how far apart they
## bite, how much surer blows are at whoever they stand round, below which share of their Health one hangs back, and the free tiles at their side.
const OWN_PEOPLE_HIT := 5
const OWN_PEOPLE_RESOLVE := 10
const EARTH_LESS := 20
const STRAPS_TIMES := 3
const FAR_CRY_FROM := 4
const FAR_CRY_TILE := 5
const COLD_VOICE := -15
const ASTRAY_TILES := 2
const ASTRAY_MORE := 3
const WING_LESS := 10
const BEATEN_LESS := 15
const STONE_DAMAGE := Vector2i(5, 9)
const STONE_AP := 2
const APART_TILES := 2
const APART_MORE := 3
const BETWEEN_HIT := 10
const BETWEEN_MORE := 18
const TWO_ABOVE := 0.5
const TWO_ABOVE_MORE := 0.25
const PACE_TILES := 3
## Step 42c, the alchemist's flasks: how far a pot is thrown and how many rounds its smoke hangs; what the fire does to whoever stands where it breaks, and to
## whoever ends a turn in it; how many turns the oil's poison works; the fatigue the salts take away.
const POT_RANGE := 4
const SMOKE_ROUNDS := 2
const FIRE_DAMAGE := Vector2i(6, 11)
const FIRE_AFTER := Vector2i(4, 7)
const OIL_TURNS := 3
const SALTS_FATIGUE := 40
## Step 43c, what the animals learn: each number is its skill's (GameData.SKILLS says it in words).
const TWO_ON_ONE_HIT := 8
const CALL_TILES := 3
const CALL_AP := 1
const LEAVE_TILES := 2
const LEAVE_CHANCE := 0.25
const GROUND_LESS := 10
const STEEL_ARMOR := 1.25
const CAMPAIGNER_HEALING := 2.0
const SOFT_MOUTH_TILES := 3
const UNDERFOOT_MORE := 18
const NOSE_FATIGUE := 15
const SHAKE_HEALTH := 4
const ARM_LESS_MORE := 25
const DRAG_TILES := 2
const VOICE_HIT := 15
const BAY_HIT_MORE := 18
const HELD_OFF_LESS := 20
const MANNERS_AP := 2
const SQUEAL_MORE := 2
const SQUEAL_NERVE := -15
## Step 43d, taming. What a half-wild animal's nerve is tested below (a share of its Health) and with (added to its Resolve); the skills' numbers, each said in
## words by its own.
const WILD_BELOW := 1.0 / 3.0
const WILD_NERVE := 20
const VOICE_AP := 1
const HAND_RAISED_XP := 1.25
const SIC_HIT := 15
const PAW_HEALTH := 10
const LOOK_RANGE := 3
const BLIND_SIDE_HIT := 20
const OF_THE_PACK_HIT := 10
const WORSE_DAMAGE := 5
## Step 43e, the tamed monsters' skills, each said in words by its own.
const SLOW_POISON_TURNS := 1
const THREAD_HIT := 15
const SILK_HEALTH := 8
const DEEPER_TILES := 3
const UNDERMINE_AP := 2
const BROADSIDE_LESS := 30
const BONE_ACID := 2
const WALL_TILES := 2
const ETCHED_DAMAGE := 0.75
const CARRY_TILES := 3
## Step 38a, the shared mechanics of the monsters' kits (docs/monster_kits.md, Battle.mech). The leaders' auras, by the passive
## that gives each: whom it reaches ("kin", see kin_of; never the leader itself) within "range" tiles, and what it does: "hit",
## "defense" or "resolve" added, "steadfast" (they take no test of nerve at all), "no_flight" (shaken at the worst). The same
## passive on two leaders counts once. The passives come to their kits in 38b on.
const AURAS := {
	"heart_of_the_hill": {"kin": "ants", "range": 6, "steadfast": true},
	"pack_leader": {"kin": "wolves", "range": 5, "resolve": 10, "no_flight": true, "learned": "one_pack"},  # (step 43e, "learned": with this skill it reaches the company's animals and its handler)
	"mother_of_the_brood": {"kin": "spiders", "range": 5, "resolve": 10},
	"keeper_of_the_drowned": {"kin": "drowned", "range": 6, "hit": 5},  # step 41j
	"first_of_the_flock": {"kin": "birds", "range": 6, "resolve": 10},  # step 41i
	"sire_of_the_sounder": {"kin": "boars", "range": 4, "hit": 5, "learned": "sire_of_them_all"},
	"lord_of_the_barrow": {"kin": "undead", "range": 5, "hit": 5},
	"fear_of_the_chief": {"kin": "orcs", "range": 5, "no_flight": true},
	"feared_above_all": {"kin": "orcs", "range": 99, "no_flight": true},
	"cowards_master": {"kin": "goblins", "range": 5, "no_flight": true},
}
## What a leader's fall does to its kin anywhere on the field: "test" (a test of nerve with this on their Resolve, in place of
## the chief's fall's), "ap" and "turns" (AP they lose at the start of that many turns), only those of "race" when it names one.
const BONDS := {
	"heart_of_the_hill": {"kin": "ants", "test": -30},
	"pack_leader": {"kin": "wolves", "test": 0},
	"mother_of_the_brood": {"kin": "spiders", "test": 0},
	"thinks_for_the_others": {"kin": "chudo", "ap": 2, "turns": 1},  # step 46b
	"keeper_of_the_drowned": {"kin": "drowned", "ap": 2, "turns": 2},  # step 41j
	"first_of_the_flock": {"kin": "birds", "test": -20},  # step 41i
	"bound_to_him": {"kin": "undead", "race": "skeleton", "ap": 2, "turns": 2},
	"feared_above_all": {"kin": "orcs", "test": -20},
}
## What covers the ground: how many rounds after the one it was laid in it lasts (0: the whole battle).
const GROUND := {"web": {"rounds": 0}, "acid": {"rounds": 1}, "fire": {"rounds": 1}, "barbs": {"rounds": 2}, "filth": {"rounds": 2}, "flood": {"rounds": 3}}
## Step 41j, the pond: what a turn under the water costs in Health; how far it swims from one water to another, how far it floods; what water gives back; what a waterlogged
## body takes of a blunt blow, a thrust or an arrow.
const DROWN_DAMAGE := Vector2i(6, 10)
const SWIM_TILES := 8
const SLUICE_REACH := 2
const WATER_HEALTH := 6
const WATERLOGGED_SHARE := 0.67
## A rusalka: what her song takes off a Resolve roll, the tiles it walks somebody; the AP and the breath a tickling costs; how much worse she fares dry; how the first blow falters.
const SONG_NERVE := -10
const SONG_TILES := 3
const TICKLE_AP := 3
const TICKLE_FATIGUE := 15
const DRY_SHARE := 1.5
const FIRST_BLOW_LESS := 20
## A shrike: how far it carries whom it has snatched, and what the fall does.
const SNATCH_TILES := 3
const SNATCH_DAMAGE := Vector2i(4, 8)
## Step 41i, the bronze birds: what a feather on the ground (or out of the air, in a rain) does, how far one flies on Take wing; how far a din is heard, how much it
## takes off their aim, and what makes one besides a Make a din; how far a clatter reaches and what it gives; the turns of the filth's poison, its reach; an arrow's share.
const BARB_DAMAGE := Vector2i(2, 4)
const WING_TILES := 4
const DIN_RANGE := 3
const DIN_LESS := 15
const DIN_MAKERS := ["make_a_din", "war_cry", "shield_bash", "spiked_ram", "squeal", "bay"]
const CLATTER_RANGE := 6
const CLATTER_HIT := 15
const FILTH_TURNS := 2
const FILTH_REACH := 2
const BRONZE_SHARE := 0.5
const ACID_DAMAGE := Vector2i(2, 4)
## Step 38f, the undead: a Heap of bones' share of cuts, thrusts and arrows, and of blunt blows; Dogged and the rest by name.
const HEAP_LESS := 0.5
const HEAP_BLUNT := 2.0
const VOLLEY_HIT := 10
const COLD_AP := 1
const COLD_INITIATIVE := 10
const LOCK_DEFENSE := 15
const DRILL_DEFENSE := 5
const DRILL_MOST := 15
const OATH_AP := 3
const OATH_HIT := 10
const GRIP_FATIGUE := 15
const LORD_DEFENSE := 10
const LORD_RANGE := 3
const DEATHLESS_RANGE := 3
const RAISE_RANGE := 4
const COMMAND_AP := 4
const CHILL_RANGE := 3
const CHILL_HIT := 10
const CHILL_INITIATIVE := 15
const HOST_COUNT := 3
const WORD_RANGE := 4
const CROWN_DRAIN := Vector2i(8, 12)
const MARCH_AP := 2
const THRONE_ARMOR := 10
## Step 38g, the orcs.
const EAGER_INITIATIVE := 10
const THICK_SKULL_SHARE := 0.67
const FRENZY_DAMAGE := 4
const FRENZY_DEFENSE := 15
const FRENZY_HEALTH := 5
const PAIN_AP := 1
const ADVANCE_SHARE := 0.5
const TUSK_WALL_DEFENSE := 10
const STRONG_ARM_RANGE := 1
const CLOSE_THROW_HIT := 10
const CLOSE_THROW_RANGE := 2
const TROPHY_RANGE := 3
const TROPHY_BONUS := 15
const OATH_RANGE := 4
const OATH_DAMAGE := 4
const EXAMPLE_RANGE := 3
const EXAMPLE_RESOLVE := 10
const DRIVE_TILES := 2
const HUNTED_HIT := 15
const DUE_RANGE := 4
const DUE_HEALTH := 5
const CLANS_COUNT := 2
const BANNER_RANGE := 3
const BANNER_RESOLVE := 10
const SHAKER_DAMAGE := Vector2i(3, 6)
## Step 38h, the goblins.
const GREASED_DODGE := 15
const SMALL_TARGET_DEFENSE := 10
const BACK_SHARE := 2.0
const PATIENT_AIM_HIT := 10
const BIGGEST_HIT := 10
const LINGERING_TURNS := 1
const BEHIND_DEFENSE := 10
const HIDDEN_SHOT_DEFENSE := 15
const WHIP_AP := 3
const WHIP_HEALTH := 3
const SHINY_HIT := 10
const CRACK_RANGE := 3
const CRACK_AP := 2
const CRACK_TURNS := 2
const CRACK_HEALTH := 2
const THRONE_DEFENSE := 20
const THRONE_MATES := 10
const HEAD_HIT_BONUS := 15
const HEAD_AP := 4
const TEETH_COUNT := 3
const COWARD_RANGE := 3
## Step 38e, the boars: Bristling's damage, the tiles a Shoulder barge pushes, the fatigue Shake it off gives back, and a Blind
## rage's AP and what it costs in Defense.
const BRISTLING_DAMAGE := 2
const BARGE_TILES := 2
const SHAKE_FATIGUE := 15
const RAGE_AP := 2
const RAGE_DEFENSE := 10
## Step 38d, the spiders: how many a Spawn brings, how far one scuttles back, the turns a mother's venom works longer.
const SPAWN_COUNT := 2
const SCUTTLE_TILES := 3
const MOTHER_VENOM_TURNS := 1
## Step 38c, the wolves: Scent of blood and Circle the prey (to hit), the tiles a circling wolf goes and those Call the hunt
## gives each wolf, the AP a broken bone costs every turn, how far a Dread howl is heard, the AP a kill gives a Dire wolf.
const SCENT_OF_BLOOD := 10
const CIRCLE_HIT := 10
const CIRCLE_TILES := 2
const HUNT_TILES := 2
const BROKEN_BONE_AP := 2
const DREAD_HOWL_RANGE := 4
const BLOODLUST_AP := 4
## Step 38b, the ants: Swarm (to hit for each other ant beside the prey, and the most), Alarm scent (Initiative next round, to
## those within so many tiles), Helmet head (the share of a blow it takes facing one enemy), Heavy with eggs (tiles a turn), the
## queen's Rally scent (to hit, Resolve, fatigue back, how far), her Mark (to hit; for this round and the next), and the workers
## her Call brings (a brood weaker than CALL_FULL_TIER, one).
const SWARM_HIT := 5
const SWARM_MOST := 15
const ALARM_SCENT := 10
const ALARM_SCENT_RANGE := 3
const HELMET_HEAD_SHARE := 2.0 / 3.0
const HEAVY_TILES := 2
const RALLY_SCENT := 10
const RALLY_SCENT_FATIGUE := 10
const RALLY_SCENT_RANGE := 4
const BROOD_MARK := 15
const BROOD_CALL := 2
const CALL_FULL_TIER := 3
const BURROW_TILES := 5
const CUT_FREE_BLADE_AP := 3
## The skeletons' passive that stands them up again, once, with this share of their Health; a killing blow of this kind breaks
## them for good.
const REASSEMBLE := "reassemble"
const REASSEMBLE_HEALTH := 1.0 / 3.0
const REASSEMBLE_BROKEN_BY := "blunt"
const NETTED_HIT := 10
const DIRT_LESS := 20
const SNARE_AP := 2
const DRAUGHT_FATIGUE := 20
const WIND_TILES := 4

## Fraction of the price the market pays when buying one of your items.
const SELL_FACTOR := 0.5
## The owner, 2026-12-19: arming a company from the market is very costly; loot is the way to gear up (dangerous: stronger
## enemies for stronger gear), or selling loot and doing contracts until a piece can be bought. A market asks an item's
## worth times this, by its grade (the dearer grades dearer still); it still pays half the worth for what it buys. The
## quivers, the supplies and the beasts of burden keep their price.
const BUY_MARKUP := {"common": 3.0, "quality": 3.5, "professional": 4.0, "masterwork": 4.0, "named": 4.0}
## The markup of gear with no grade (the tunic, the hood).
const BUY_MARKUP_UNGRADED := 3.0


## What a market asks for an item, as a multiple of its worth (BUY_MARKUP): 1 for what is not gear.
static func buy_markup(id: String) -> float:
	if not (WEAPONS.has(id) or ARMORS.has(id)) or item_slot(id) == "usable" or is_basic(id) or is_natural(id):
		return 1.0
	return float(BUY_MARKUP.get(item_grade(id), BUY_MARKUP_UNGRADED))

# ---------------------------------------------------------------- old saves

## Portuguese ids from saves made before version 6 (when the game was translated to English).
## SaveSystem passes every saved id through legacy_id() when loading.
const LEGACY_IDS := {
	# classes
	"espadachim": "swordsman", "lanceiro": "spearman", "arqueiro": "archer",
	"saqueador": "raider", "atirador": "raider_archer", "chefe": "raider_chief",
	# races
	"humano": "human", "anao": "dwarf", "elfo": "elf", "centauro": "centaur", "alado": "winged",
	# weapons
	"espada": "sword", "espada_larga": "broadsword", "lanca": "spear", "lanca_guerra": "war_spear",
	"machado": "axe", "machado_guerra": "war_axe", "arco": "bow", "arco_longo": "longbow",
	"espadao": "greatsword",
	# armor
	"gibao": "gambeson", "couro": "leather_armor", "cota": "chainmail", "placas": "plate_armor",
	"capuz": "hood", "elmo": "helmet", "elmo_fechado": "closed_helmet",
	"escudo": "wooden_shield", "escudo_reforcado": "reinforced_shield",
	# injuries
	"costelas": "broken_ribs", "braco": "wounded_arm", "perna": "wounded_leg",
	"concussao": "concussion", "olho": "swollen_eye",
	# skills
	"robusto": "sturdy", "aprendiz": "quick_learner", "costas_largas": "broad_back",
	"pes_ligeiros": "fleet_footed", "escudeiro": "shieldbearer", "tiro_por_cima": "arcing_shot",
	"destemido": "fearless", "sentinela": "sentinel", "olho_de_aguia": "eagle_eye",
	"forca_bruta": "brute_force", "executor": "executioner", "grito_de_guerra": "war_cry",
	# battle map kinds
	"campo": "field", "floresta": "forest", "colinas": "hills",
}

## Step 33g: the orcs carry no bows any more (the owner): an old save's orc bow becomes the orc throwing weapon of its
## grade (an axe of its grade in someone's weapon hand), its orc archers spear hurlers (SaveSystem, saves before v57).
const ORC_BOW_IDS := {"horn_bow": "orc_heavy_javelin", "orc_great_bow": "orc_barbed_javelin",
	"orc_blackhorn_bow": "orc_iron_spit", "orc_thunder_bow": "orc_chiefs_skewer", "orc_archer": "orc_spear_hurler"}
const ORC_BOW_IN_HAND := {"horn_bow": "orc_axe", "orc_great_bow": "orc_hewer", "orc_blackhorn_bow": "orc_crescent_axe",
	"orc_thunder_bow": "orc_skullreaver"}

## Town names from saves made before version 6.
const LEGACY_TOWN_NAMES := {
	"Vila Pedrosa": "Stonebury", "Porto Cinzento": "Greyport", "Alto do Corvo": "Raven's Height",
	"Ribeira Velha": "Oldbrook", "Santa Brígida": "Saint Bridget", "Monte Ermo": "Lonesome Hill",
	"Vau do Lobo": "Wolf's Ford",
}


## The current id for an id read from a save (old Portuguese ids become English ones).
static func legacy_id(id: String) -> String:
	return LEGACY_IDS.get(id, id)


## Sheet of any item (weapon, armor, helmet or shield). Empty if it does not exist.
static func item(id: String) -> Dictionary:
	if WEAPONS.has(id):
		return WEAPONS[id]
	return ARMORS.get(id, {})


## The actions an item brings (step 17a): its own "actions", else its weapon family's (FAMILY_ACTIONS) or, for a
## shield, SHIELD_ACTIONS. Empty for the rest (armor, helmets, accessories for now).
static func item_actions(id: String) -> Array:
	var it := item(id)
	if it.has("actions"):
		return it["actions"]
	if WEAPONS.has(id):
		return FAMILY_ACTIONS.get(str(it.get("family", "")), [])
	if item_slot(id) == "left_hand":
		return SHIELD_ACTIONS
	return []


## An action's name, in the current language ("" for an unknown id).
static func action_name(id: String) -> String:
	return Loc.t(str(ACTIONS.get(id, {}).get("name", "")))


## The slot an item goes in (see GEAR_SLOTS): "right_hand" for every weapon. "" if it does not exist.
static func item_slot(id: String) -> String:
	if WEAPONS.has(id):
		return "left_hand" if is_thrown(id) else "right_hand"  # step 23h-3: thrown from the left hand
	return ARMORS.get(id, {}).get("slot", "")


## Can a body of this type wear the item? Needs the item's slot and, if it lists them, one of its "fit" bodies.
static func item_fits(id: String, body_type: String) -> bool:
	var slot := item_slot(id)
	if slot == "" or not BODY_TYPES.get(body_type, []).has(slot):
		return false
	var fit = item(id).get("fit", [])
	return not (fit is Array and not fit.is_empty() and not fit.has(body_type))


## The names and descriptions in these tables are in English; the functions below give them
## in the player's language (see Loc). Show them through these, not straight from the tables.
static func item_name(id: String) -> String:
	var name := str(item(id).get("name", ""))
	return Loc.t(name) if name != "" else Loc.t("nothing")


static func item_desc(id: String) -> String:
	return Loc.t(str(item(id).get("desc", "")))


static func stat_name(stat: String) -> String:
	return Loc.t(str(STAT_NAMES.get(stat, stat)))


## The morale state's name ("Shaken"); female: in a woman's form, where the language has one.
static func morale_name(morale: int, female := false) -> String:
	return Loc.tg(MORALE_NAMES[clampi(morale, 0, MORALE_NAMES.size() - 1)], female)


static func slot_name(slot: String) -> String:
	return Loc.t(str(SLOT_NAMES.get(slot, slot)))


static func kit_title(kit_id: String) -> String:
	return Loc.t(str(KITS.get(kit_id, {}).get("title", kit_id)))


static func kit_plural(kit_id: String) -> String:
	return Loc.t(str(KITS.get(kit_id, {}).get("plural", kit_id)))


static func faction_name(faction_id: String) -> String:
	return Loc.t(str(faction(faction_id)["name"]))


static func skill_desc(id: String) -> String:
	return Loc.t(str(SKILLS.get(id, {}).get("desc", "")))


static func sell_price(id: String) -> int:
	return maxi(1, int(round(int(item(id).get("price", 0)) * SELL_FACTOR)))


## Weapon that takes both hands (no shield allowed).
static func is_two_handed(id: String) -> bool:
	return bool(WEAPONS.get(id, {}).get("two_handed", false))


## Step 23h-3: a weapon made to be thrown, from the left hand.
static func is_thrown(id: String) -> bool:
	return str(WEAPONS.get(id, {}).get("family", "")) == "thrown"


## Step 23h-3: how many times a battle a thrown weapon is thrown (0 for any other).
static func weapon_throws(id: String) -> int:
	return int(WEAPONS.get(id, {}).get("throws", 0)) if is_thrown(id) else 0


## Step 18d: a weapon that can go in the left hand: one-handed, for melee, nobody's own fangs or fists.
static func fits_left_hand(id: String) -> bool:
	return WEAPONS.has(id) and not is_two_handed(id) and not bool(WEAPONS[id].get("ranged", false)) and not is_natural(id)


## "; actions: Slash, Parry" for an item that brings actions (step 17b), "" for one that brings none.
static func _actions_text(id: String) -> String:
	var names: Array = item_actions(id).map(func(a): return action_name(a))
	if names.is_empty():
		return ""
	var text := "; " + Loc.t("actions: %s") % ", ".join(names)
	var third := str(THIRD_ACTIONS.get(str(WEAPONS.get(id, {}).get("family", "")), ""))
	if third != "":  # step 18b
		text += "; " + Loc.t("with its skill: %s") % action_name(third)
	return text


## Steps 20a-1, 20a-2: the points a piece has whole, that wear and mend: armor for armor, durability for weapons and shields
## (0: it never wears: an accessory, the basic clothes, a natural weapon).
static func item_points(id: String) -> int:
	if WEAPONS.has(id):
		var w: Dictionary = WEAPONS[id]
		if bool(w.get("natural", false)):
			return 0
		var base := int(WEAPON_DURABILITY.get(str(w.get("family", "")), 0))
		return int(w.get("durability", base + (TWO_HANDED_DURABILITY if is_two_handed(id) else 0)))
	var it := item(id)
	return int(it.get("armor", 0)) if int(it.get("armor", 0)) > 0 else int(it.get("durability", 0))


## Step 20a-2: what a piece's points are and what wears them, for a tooltip ("" for one that never wears).
static func wear_tip(id: String) -> String:
	if item_points(id) <= 0:
		return ""
	if int(item(id).get("armor", 0)) > 0:
		return Loc.t("Armor points: blows wear them down in battle; they stay worn until mended (a little each day on the road and more in camp, spending tools; all at once at a smith).")
	if WEAPONS.has(id):
		return Loc.t("Durability: each attack wears the weapon, more against armor; worn out, it does %d%% less damage until mended (on the road and in camp with tools, or at a smith).") % roundi(100 * (1.0 - WORN_WEAPON_DAMAGE))
	return Loc.t("Durability: each blow that misses its bearer wears the shield, twice behind a Shield Wall; worn out, it breaks and is gone. It mends on the road and in camp with tools, or at a smith.")


## "worn: 16 of 28 armor left" for an armor piece that has lost "lost" of its points; "durability 23 of 60" for a weapon or
## a shield (step 20a-2).
static func worn_text(id: String, lost: int) -> String:
	var points := item_points(id)
	if int(item(id).get("armor", 0)) > 0:
		return Loc.t("worn: %d of %d armor left") % [maxi(0, points - lost), points]
	return Loc.t("durability %d of %d") % [maxi(0, points - lost), points]


## Short item summary: "damage 10-16, 4 AP", "armor 3, fatigue 12" or "defense +10, ..."; a weapon's and a shield's
## end with their actions.
static func item_summary(id: String) -> String:
	if WEAPONS.has(id):
		var w: Dictionary = WEAPONS[id]
		var family := weapon_family_name(str(w.get("family", ""))).to_lower()
		if item_grade(id) != "":  # step 33a: "sword (Quality)"
			family = "%s (%s)" % [family, grade_name(item_grade(id))]
		var parts: Array = [family, kind_word(weapon_kind(id)),
			Loc.t("damage %d-%d, %d AP") % [w["min_dmg"], w["max_dmg"], w["ap"]]]
		if int(w["max_range"]) > 1:
			parts.append(Loc.t("range %d-%d") % [w["min_range"], w["max_range"]])
		if w.get("two_handed", false):
			parts.append(Loc.t("two-handed"))
		if is_thrown(id):  # step 23h-3
			parts.append(Loc.t("left hand, %d throws a battle") % weapon_throws(id))
		if int(w.get("fatigue", 0)) > 0:
			parts.append(Loc.t("fatigue %d") % int(w["fatigue"]))
		return ", ".join(parts) + _actions_text(id)
	var a := item(id)
	if a.is_empty():
		return ""
	var kind := armor_kind(id)  # step 33e: "closed helmet (Quality), ..."
	if kind != "" and item_grade(id) != "":
		kind = "%s (%s)" % [kind, grade_name(item_grade(id))]
	if a["slot"] == "accessory":
		return (kind + ", " if kind != "" else "") + bonus_text(id)
	if a["slot"] == "usable" and a.has("ammo"):  # step 23h-2
		return Loc.t("%s, %d shots a battle, fatigue %d") % [ammo_word(str(a["ammo"])), int(a["shots"]), int(a.get("fatigue", 0))]
	if a["slot"] == "usable" and a.has("flask"):  # step 42c
		return Loc.t("one use in battle: %s, %d AP") % [action_name(str(a["flask"])), int(ACTIONS[a["flask"]]["ap"])]
	if a["slot"] == "left_hand":
		return (kind + ", " if kind != "" else "") \
			+ Loc.t("defense +%d, ranged +%d, fatigue %d") % [a["defense"], a["ranged_defense"], int(a.get("fatigue", 0))] + _actions_text(id)
	var text := Loc.t("armor %d, fatigue %d") % [a["armor"], int(a.get("fatigue", 0))]
	if a["slot"] == "head" and int(a["armor"]) > 0:  # step 20b: the head's own layer
		text = Loc.t("head armor %d, fatigue %d") % [a["armor"], int(a.get("fatigue", 0))]
	if helm_ranged_hit(id) != 0:  # step 33e
		text += ", " + Loc.t("%d to hit with shots and throws") % helm_ranged_hit(id)
		text += ", " + Loc.t("%d sight") % helm_sight(id)  # step 34a
	if horse_text(id) != "":
		text += ", " + horse_text(id)  # step 45a
	if kind != "":
		text = kind + ", " + text
	elif a.has("type"):
		text = {"light": Loc.t("light armor"), "medium": Loc.t("medium armor"), "heavy": Loc.t("heavy armor")}.get(a["type"], "") + ", " + text
	return text


## Step 23h-2: the ammunition a weapon needs ("arrow", "bolt"), "" for one that needs none.
static func ammo_needed(weapon_id: String) -> String:
	return str(AMMO_FOR_FAMILY.get(str(WEAPONS.get(weapon_id, {}).get("family", "")), ""))


## Step 23h-2: what a usable item holds ("arrow", "bolt"; "" for none) and how many shots a battle.
static func item_ammo(id: String) -> String:
	return str(item(id).get("ammo", ""))


## Step 42c: the action a flask gives whoever carries it ("" for what is none), and all of them.
static func item_flask(id: String) -> String:
	return str(item(id).get("flask", ""))


static func is_flask(id: String) -> bool:
	return ARMORS.has(id) and ARMORS[id].has("flask")


static func flasks() -> Array:
	return ARMORS.keys().filter(func(id): return is_flask(id))


static func item_shots(id: String) -> int:
	return int(item(id).get("shots", 0))


## "arrows" or "bolts", in the language played.
static func ammo_word(ammo: String) -> String:
	return {"arrow": Loc.t("arrows"), "bolt": Loc.t("bolts")}.get(ammo, "")


## Step 20b: the kind of damage a weapon does: its own "kind", or its type's (WEAPON_KINDS).
static func weapon_kind(id: String) -> String:
	var w: Dictionary = WEAPONS.get(id, {})
	return str(w.get("kind", WEAPON_KINDS.get(str(w.get("family", "")), "blunt")))


## Step 20b: a damage kind in a weapon's summary: "cuts", "pierces", "crushes".
static func kind_word(kind: String) -> String:
	return {"cut": Loc.t("cuts"), "pierce": Loc.t("pierces"), "blunt": Loc.t("crushes")}.get(kind, "")


static func skill_name(id: String) -> String:
	if id == "from_hiding":
		return Loc.t("from hiding")  # step 36b, among the parts of the odds
	if Pets.GEAR.has(id):
		return Pets.gear_name(id)  # step 43b: the same
	if Pets.is_kind(id):
		return Pets.kind_name(id)  # step 43d: an animal at somebody's heel
	if id == "own_people":
		return Loc.t("led by its own people")  # step 43f
	if not SKILLS.has(id) and ACTIONS.has(id):
		return action_name(id)  # step 38b: what an action left on someone, among the parts of the odds
	var name := str(SKILLS.get(id, {}).get("name", ""))
	return Loc.t(name) if name != "" else id


static func skill_branch(id: String) -> String:
	return str(SKILLS.get(id, {}).get("branch", ""))


static func skill_tier(id: String) -> int:
	return int(SKILLS.get(id, {}).get("tier", 0))


## Level a skill unlocks at (99 for an unknown one).
static func skill_tier_level(id: String) -> int:
	var tier := skill_tier(id)
	if tier < 1 or tier > SKILL_TIER_LEVELS.size():
		return 99
	return int(SKILL_TIER_LEVELS[tier - 1])


## The skill of a branch at a tier ("" if none).
static func branch_skill(branch: String, tier: int) -> String:
	for id in SKILLS:
		if SKILLS[id]["branch"] == branch and int(SKILLS[id]["tier"]) == tier:
			return id
	return ""


## Every skill of a branch, in SKILLS order (step 18a: a pool draws branches whole).
static func branch_skills(branch: String) -> Array:
	return SKILLS.keys().filter(func(id): return SKILLS[id]["branch"] == branch)


## The tiers (1 to 8) that hold a skill in any of these branches, in order (step 18a: the tree shows only these).
static func used_tiers(branches: Array) -> Array:
	var used: Array = []
	for id in SKILLS:
		var tier := int(SKILLS[id]["tier"])
		if branches.has(SKILLS[id]["branch"]) and not used.has(tier):
			used.append(tier)
	used.sort()
	return used


## Step 43d: whether a branch is only for some, by who they are (a background's, a race's, Handling): never drawn among the basic ones.
static func is_own_branch(branch: String) -> bool:
	var b: Dictionary = SKILL_BRANCHES.get(branch, {})
	return b.has("background") or b.has("race") or b.has("backgrounds")


static func branch_name(branch: String) -> String:
	return Loc.t(str(SKILL_BRANCHES.get(branch, {}).get("name", branch)))


static func branch_hint(branch: String) -> String:
	return Loc.t(str(SKILL_BRANCHES.get(branch, {}).get("hint", "")))


static func skill_group_name(group: String) -> String:
	return Loc.t(str(SKILL_GROUPS.get(group, group)))


## Branches of a group ("weapons", "armor", "roles"), in SKILL_BRANCHES order.
static func group_branches(group: String) -> Array:
	return SKILL_BRANCHES.keys().filter(func(b): return SKILL_BRANCHES[b]["group"] == group)


static func weapon_family_name(family: String) -> String:
	return Loc.t(str(WEAPON_FAMILIES.get(family, family)))


## The race's sheet (human, if the id does not exist).
static func race(id: String) -> Dictionary:
	return RACES.get(id, RACES["human"])


## "female": the woman's form, in languages that have one ("Robusta").
static func trait_name(id: String, female := false) -> String:
	return Loc.tg(str(TRAITS.get(id, {}).get("name", id)), female)


## A trait's tooltip: a common trait's two sides (step 22a), "Gift: ... Cost: ...", or a race trait's "desc".
static func trait_desc(id: String) -> String:
	var t: Dictionary = TRAITS.get(id, {})
	if t.has("gift"):
		return Loc.t("Gift: %s") % Loc.t(str(t["gift"])) + " " + Loc.t("Cost: %s") % Loc.t(str(t.get("cost", "")))
	return Loc.t(str(t.get("desc", "")))


## The colour a trait is shown in: green good, red bad, grey-blue neutral.
static func trait_color(id: String) -> Color:
	match str(TRAITS.get(id, {}).get("kind", "neutral")):
		"good":
			return Color(0.62, 0.86, 0.55)
		"bad":
			return Color(0.95, 0.5, 0.42)
	return Color(0.7, 0.82, 0.95)


## The traits a new person of this race is born with: the race's fixed ones, each chance one that comes up, and
## COMMON_TRAITS common ones ("common" false: none, for the undead and beasts), never two that exclude each other
## (a Keen-eyed elf is never Shortsighted).
static func roll_traits(race_id: String, rng: RandomNumberGenerator, common := true) -> Array:
	var r := race(race_id)
	var out: Array = []
	for id in r.get("fixed_traits", []):
		out.append(str(id))
	var chances: Dictionary = r.get("chance_traits", {})
	for id in chances:
		if rng.randf() < float(chances[id]) and not out.any(func(had): return traits_clash(had, str(id))):
			out.append(str(id))
	if not common:
		return out
	var pool: Array = TRAITS.keys().filter(func(id): return not bool(TRAITS[id].get("race", false)) \
		and not out.any(func(had): return traits_clash(had, id)))
	var picked := 0
	while picked < COMMON_TRAITS and not pool.is_empty():
		var id: String = pool[rng.randi() % pool.size()]
		out.append(id)
		picked += 1
		pool = pool.filter(func(other): return other != id and not traits_clash(id, other))
	return out


## Step 22a: "count" more common traits for someone who has "have" (none they have, none that clashes): for a save of
## before whose old trait went for good.
static func extra_common_traits(have: Array, count: int, rng: RandomNumberGenerator) -> Array:
	var out: Array = []
	var pool: Array = TRAITS.keys().filter(func(id): return not bool(TRAITS[id].get("race", false)) \
		and not have.has(id) and not have.any(func(had): return traits_clash(had, id)))
	while out.size() < count and not pool.is_empty():
		var id: String = pool[rng.randi() % pool.size()]
		out.append(id)
		pool = pool.filter(func(other): return other != id and not traits_clash(id, other))
	return out


## Can these two traits never come together ("excludes", either way round)?
static func traits_clash(a: String, b: String) -> bool:
	return TRAITS.get(a, {}).get("excludes", []).has(b) or TRAITS.get(b, {}).get("excludes", []).has(a)


## Races that are not human (the ones that can be a settlement's people). Enemy-only races are left out.
static func other_races() -> Array:
	return RACES.keys().filter(func(id): return id != "human" and RACES[id].get("playable", true))


## Races that can be hired (human included).
static func playable_races() -> Array:
	return RACES.keys().filter(func(id): return RACES[id].get("playable", true))


## Step 38a: the people a kit belongs to, for the leaders' auras and bonds: its FACTIONS id for a beast ("wolves", "ants"...),
## "undead", "orcs" or "goblins" by its race, a kit's own "kin" if it names one, "" for everyone else.
static func kin_of(kit_id: String) -> String:
	if _kins.has(kit_id):
		return _kins[kit_id]
	var kin := str(KITS.get(kit_id, {}).get("kin", ""))
	if kin == "":
		kin = str({"orc": "orcs", "goblin": "goblins", "skeleton": "undead", "draugr": "undead"}.get(kit_race(kit_id), ""))
	if kin == "" and kit_race(kit_id) == "beast":
		for f in BEAST_FACTIONS:
			if FACTIONS[f]["leader"] == kit_id or FACTIONS[f]["tiers"].any(func(tier): return tier.any(func(e): return (e[0] if e is Array else e) == kit_id)):
				kin = f
	_kins[kit_id] = kin
	return kin


static var _kins := {}


## The race a class is born as (orcs, goblins, the undead, beasts); human for the rest.
static func kit_race(kit_id: String) -> String:
	return str(KITS.get(kit_id, {}).get("race", "human"))


## The stat ranges a kit's fighter is rolled in (step 13a): its background's, with the kit's own "stats" over them.
static func kit_ranges(kit_id: String) -> Dictionary:
	var kit: Dictionary = KITS.get(kit_id, {})
	var out: Dictionary = background(str(kit.get("background", ""))).get("stats", {}).duplicate()
	out.merge(kit.get("stats", {}), true)
	return out


## The middle of a kit's range for a stat, before any level up (old saves without Resolve take it).
static func kit_stat_mid(kit_id: String, stat: String, default := 0) -> int:
	var span = kit_ranges(kit_id).get(stat)
	if not span is Array:
		return default
	return int(round((float(span[0]) + float(span[1])) / 2.0))


## The stats a kit's fighter raises on its level ups, first to last ("focus", or by its weapon).
static func kit_focus(kit_id: String, weapon_id: String) -> Array:
	var kit: Dictionary = KITS.get(kit_id, {})
	if kit.has("focus"):
		return kit["focus"]
	if bool(WEAPONS.get(weapon_id, {}).get("ranged", false)):
		return ["ranged_skill", "initiative", "ranged_defense"]
	return ["melee_skill", "max_hp", "melee_defense"]


## Beasts' natural weapons: never dropped, sold, stored or worn by the company.
static func is_natural(id: String) -> bool:
	return bool(WEAPONS.get(id, {}).get("natural", false))


## The clothes everyone is born in (wool trousers, foot wraps...): never sold, bought or looted.
static func is_basic(id: String) -> bool:
	return bool(item(id).get("basic", false))


## The basic legs and feet a race is born in: {"legs": id, "feet": id}.
## Step 45a: a centaur's are the shoes it stands in: {"hooves": id}.
static func basic_pair(race_id: String) -> Dictionary:
	var r := race(race_id)
	if str(r.get("body", "")) == "centaur":
		return {"hooves": "plain_shoes"}
	return {"legs": str(r.get("legs", "wool_trousers")), "feet": str(r.get("feet", "leather_boots"))}


## What an item adds to a stat (its "bonus"; see BONUS_STATS), 0 if nothing.
static func item_bonus(id: String, stat: String) -> int:
	return int(item(id).get("bonus", {}).get(stat, 0))


## "Resolve +15, Initiative +5": an item's bonuses in the player's language ("" if none).
static func bonus_text(id: String) -> String:
	var parts: Array = []
	for stat in BONUS_STATS:
		var value := item_bonus(id, stat)
		if value != 0:
			parts.append("%s %+d" % [stat_name(stat), value])
	return ", ".join(parts)


## Step 21b: an item's full numbers for a tooltip: its name and summary, what it is (its description), and what its points
## are (wear_tip).
static func item_details(id: String) -> String:
	if id == "":
		return ""
	var lines: Array = ["%s: %s" % [item_name(id), item_summary(id)]]
	if item_desc(id) != "":
		lines.append(item_desc(id))
	if is_flask(id):  # step 42c
		lines.append(Flasks.text(item_flask(id)))
		lines.append(Loc.t("It is gone once used. Another can be taken out of the bag in battle (%d AP).") % BAG_SWAP_AP)
	if wear_tip(id) != "":
		lines.append(wear_tip(id))
	if grade_tip(id) != "":  # step 33a
		lines.append(grade_tip(id))
	if helm_ranged_hit(id) != 0:  # step 33e
		lines.append(Loc.t("A closed helmet: more armor, but its narrow sight costs %d to hit with every shot and throw (%d for a Masterwork or Named one, with a better visor).") \
			% [absi(CLOSED_HELM_RANGED_HIT), absi(CLOSED_HELM_RANGED_HIT_FINE)])
		lines.append(Loc.t("In battle its wearer sees %d tiles less far (%d for a Masterwork or Named one).") % [absi(SIGHT_CLOSED_HELM), absi(SIGHT_CLOSED_HELM_FINE)])  # step 34a
	if item(id).get("fire_slides", false):
		lines.append(Loc.t("Burning ground and fire pots do its wearer no harm."))  # step 46d
	if horse_tip(id) != "":
		lines.append(horse_tip(id))  # step 45a
	if is_centaur_gear(id):
		if item_slot(id) == "barding":
			lines.append(Loc.t("Barding: its armor counts with the body's, after the chest's."))
		lines.append(Loc.t("Made for a horse's half: only a centaur can wear it.") + ("" if is_basic(id) or is_loot_only(id) else " " + Loc.t("Sold where centaurs live; elsewhere hardly ever, and only in cities and castles.")))
	if item_slot(id) == "hands":
		lines.append(Loc.t("Gloves and gauntlets: their armor counts with the body's, as the legs' and the feet's does."))
	if LOAD_SLOTS.has(item_slot(id)) and int(item(id).get("fatigue", 0)) > 0:  # step 35a
		lines.append(Loc.t("Adds %d to the Load, the weight of the armor worn, by which the Light, Medium and Heavy armor skills work.") % int(item(id).get("fatigue", 0)))
	match str(WEAPONS.get(id, {}).get("family", "")):  # step 33b-2: what the new types do
		"cleaver":
			lines.append(Loc.t("A cleaver: a blow that puts at least %d Health into flesh opens a grievous wound, which bleeds. Whole armor keeps it off the flesh.") % GRIEVOUS_MIN)
		"flail":
			lines.append(Loc.t("A flail: its chain swings around shields, so the target's shield defense does not count."))
		"polearm":
			lines.append(Loc.t("A polearm: a blade on a long haft, two-handed, that cuts and hooks from 2 tiles away."))
	if is_unique(id):  # step 23c
		lines.append(Loc.t(str(item(id).get("story", ""))))
		lines.append(Loc.t("One of a kind: there is no other in the world. Found in the hoards of deadly and legendary lairs, or on their warbands' chiefs."))
	var maker := str(item(id).get("faction", ""))  # step 23f: who made it
	if maker != "" and not bool(item(id).get("unique", false)):
		lines.append(Loc.t({"orc": "Orc make: only orcs carry it, and no market sells it; taken from them on the field.",
			"goblin": "Goblin make: only goblins carry it, and no market sells it; taken from them on the field.",
			"undead": "From the barrows: only the undead carry it, and no market sells it; taken from them on the field."}.get(maker, "")))
	if fit_tip(id) != "":
		lines.append(fit_tip(id))
	if is_late(id) and maker != "":
		lines.append(Loc.t("Their legendary grade: only their deadly and legendary warbands carry it."))
	elif is_late(id) and is_centaur_gear(id):
		lines.append(Loc.t("Masterwork: sold from Hard times on, by the armourers of rich settlements of centaurs and now and then by castles' quartermasters."))  # step 45a
	elif is_late(id):  # step 23b; step 42b
		var who := Facilities.trade_of(id)
		lines.append(Loc.t("Masterwork: sold from Hard times on, by castles' quartermasters and, in rich settlements, by the %s; worn by the deadly and legendary warbands.") % Facilities.name_of(who).to_lower() if who != "" \
			else Loc.t("Masterwork: sold only by castles' quartermasters, from Hard times on, and worn by the deadly and legendary warbands."))
	return "\n".join(lines)


## Step 21b: the numbers an item is compared by, as [[name, value], ...] (the same names for every item of a slot).
static func item_numbers(id: String, slot: String) -> Array:
	var it := item(id)
	if slot == "right_hand" or WEAPONS.has(id):
		return [[Loc.t("least damage"), int(it.get("min_dmg", 0))], [Loc.t("most damage"), int(it.get("max_dmg", 0))],
			[Loc.t("AP a blow"), int(it.get("ap", 0))], [Loc.t("range"), int(it.get("max_range", 0))],
			[Loc.t("to hit"), int(it.get("hit_bonus", 0))], [Loc.t("fatigue"), int(it.get("fatigue", 0))]]
	if slot == "accessory":
		var out: Array = []
		for stat in BONUS_STATS:
			out.append([stat_name(stat), item_bonus(id, stat)])
		return out
	if slot == "left_hand":
		return [[Loc.t("defense"), int(it.get("defense", 0))], [Loc.t("ranged defense"), int(it.get("ranged_defense", 0))],
			[Loc.t("fatigue"), int(it.get("fatigue", 0))]]
	if slot == "usable":  # step 23h-2
		return [[Loc.t("shots"), int(it.get("shots", 0))], [Loc.t("fatigue"), int(it.get("fatigue", 0))]]
	return [[Loc.t("armor"), int(it.get("armor", 0))], [Loc.t("fatigue"), int(it.get("fatigue", 0))]]


## Step 21b: "Against Wooden shield: defense +5, fatigue +2", what an item changes from what is worn in its slot
## ("worn_id", "" for nothing).
static func item_compare(id: String, worn_id: String) -> String:
	var slot := item_slot(id)
	var new_numbers := item_numbers(id, slot)
	# (Step 23h-3: a thrown weapon and a shield share the left hand, but not their numbers.)
	var old_numbers := item_numbers(worn_id, slot) if worn_id != "" and WEAPONS.has(worn_id) == WEAPONS.has(id) else []
	var parts: Array = []
	for i in new_numbers.size():
		var old_value := int(old_numbers[i][1]) if i < old_numbers.size() else 0
		var diff := int(new_numbers[i][1]) - old_value
		if diff != 0:
			parts.append("%s %+d" % [new_numbers[i][0], diff])
	var against := Loc.t("Against %s") % item_name(worn_id) if worn_id != "" else Loc.t("Against nothing worn there")
	if parts.is_empty():
		return Loc.t("%s: the same numbers.") % against
	return "%s: %s." % [against, ", ".join(parts)]


## Seldom in a market and never in a village's (the accessories).
static func is_rare(id: String) -> bool:
	return bool(item(id).get("rare", false))


static var _for_sale: Array = []


## Step 42b: every piece of gear somebody may sell: neither fangs, everyday clothes, what only the field gives, nor quivers (nor, step 45a, what only a centaur
## can wear, which is laid out apart: Town.lay_barding).
static func gear_for_sale() -> Array:
	if _for_sale.is_empty():
		_for_sale = (WEAPONS.keys() + ARMORS.keys()).filter(func(id): return not is_natural(id) and not is_loot_only(id) and not is_basic(id) and item_ammo(id) == "" and not is_flask(id) and not is_centaur_gear(id))
	return _for_sale


## Faction gear: comes only from the battlefield, never from a market.
## Step 23c: a named piece, one of a kind (see the "unique" items).
static func is_unique(id: String) -> bool:
	return bool(item(id).get("unique", false))


## Step 23c: every named piece, weapons first.
static func unique_ids() -> Array:
	return (WEAPONS.keys() + ARMORS.keys()).filter(func(id): return is_unique(id))


## Step 23b: the late game's gear: sold only in cities and castles from Hard times on, worn only by the strongest warbands.
static func is_late(id: String) -> bool:
	return bool(item(id).get("late", false))


## Step 33b-1: the condition (an ARMOR_CONDITIONS index) of a layer with "now" of its "whole" points; -1 when it has none
## left (or never had any).
static func armor_condition(now: int, whole: int) -> int:
	if now <= 0 or whole <= 0:
		return -1
	var share := float(now) / float(whole)
	for i in ARMOR_CONDITIONS.size():
		if share >= float(ARMOR_CONDITIONS[i][0]):
			return i
	return ARMOR_CONDITIONS.size() - 1


## Step 33b-1: the seal of a condition (taken off a blow's through share); none for a layer that is gone.
static func condition_seal(condition: int) -> float:
	return float(ARMOR_CONDITIONS[condition][3]) if condition >= 0 and condition < ARMOR_CONDITIONS.size() else 0.0


## Step 33b-1: a condition's name in the language played ("Gone" for -1).
static func condition_name(condition: int) -> String:
	if condition < 0 or condition >= ARMOR_CONDITIONS.size():
		return Loc.t("Gone")
	return Loc.t(str(ARMOR_CONDITIONS[condition][2]))


## Step 33b-1: what a condition lets through, for a tooltip.
static func condition_tip(condition: int) -> String:
	if condition < 0:
		return Loc.t("Gone: no armor left on this layer; every blow lands on Health whole.")
	var seal := roundi(100 * condition_seal(condition))
	if seal <= 0:
		return Loc.t("%s: each blow's whole penetration reaches Health (a sword 20%%, a mace 30%%), and the rest wears what is left.") % condition_name(condition)
	return Loc.t("%s: blows reach Health only with more than %d%% penetration, and only the part past it (a sword has 20%%, a mace 30%%; each point of pierce 5%% more). The rest wears the armor; once its points are gone, blows land whole.") % [condition_name(condition), seal]


## Step 33b-1: how many points of mending a piece's lost point is: an armor point a third of a weapon's or shield's
## durability point (ARMOR_SCALE).
static func mend_scale(id: String) -> int:
	return ARMOR_SCALE if int(item(id).get("armor", 0)) > 0 else 1


## Step 33a: the path of a weapon people make (a WEAPON_PATHS key), "" for one on none (the peoples' own, beasts').
static func weapon_path(id: String) -> String:
	if id == "":
		return ""
	for key in WEAPON_PATHS:
		if WEAPON_PATHS[key].has(id):
			return key
	return str(WEAPONS.get(id, {}).get("path", ""))  # step 46d


## Step 33e: the path of a piece of armor, a shield or an accessory people make (an ARMOR_PATHS key), "" for one on none
## (clothes, quivers, the peoples' own).
static func armor_path(id: String) -> String:
	if id == "":
		return ""
	for key in ARMOR_PATHS:
		if ARMOR_PATHS[key].has(id):
			return key
	return str(item(id).get("path", "")) if item_slot(id) != "right_hand" else ""  # step 46d: a named piece beside its line's own


## Step 33e: the line an item's path is (WEAPON_PATHS or ARMOR_PATHS), [] for one on none.
## Step 33g: the line an item climbs by grade, Common to Masterwork (no Named): its path, or a people's own ladder
## (UPGRADES among its maker's pieces); [] for clothes, natural weapons and quivers.
static func grade_line(id: String) -> Array:
	var line := path_line(id)
	if not line.is_empty():
		return line.filter(func(x): return str(x) != "" and not is_unique(str(x)))
	var maker := str(item(id).get("faction", ""))
	if maker == "" or is_unique(id):
		return []
	var root := id
	var guard := 0
	while guard < 8:
		guard += 1
		var below := ""
		for key in UPGRADES:
			if str(UPGRADES[key]) == root and str(item(str(key)).get("faction", "")) == maker:
				below = str(key)
				break
		if below == "":
			break
		root = below
	var out: Array = [root]
	while UPGRADES.has(out[-1]) and str(item(str(UPGRADES[out[-1]])).get("faction", "")) == maker and out.size() < 8:
		out.append(str(UPGRADES[out[-1]]))
	return out


static func path_line(id: String) -> Array:
	var path := weapon_path(id)
	if path != "":
		return WEAPON_PATHS[path]
	path = armor_path(id)
	return ARMOR_PATHS[path] if path != "" else []


## Step 33a: an item's grade (a GRADES id): its place on its path, a people's own by its place on their ladder
## (UPGRADES), "named" for a named piece; "" for a natural weapon, clothes (the tunic, the hood, the basic pair) and the
## quivers. Step 33e: armor, shields and accessories too.
static func item_grade(id: String) -> String:
	if is_natural(id) or is_basic(id) or item(id).is_empty() or item_slot(id) == "usable":
		return ""
	if is_unique(id):
		return "named"
	var line := path_line(id)
	if not line.is_empty():
		return str(GRADES[line.find(id)])
	if str(item(id).get("faction", "")) == "":
		return ""
	var steps := 0
	var current := id
	while steps < 3:
		var below := ""
		for key in UPGRADES:
			if str(UPGRADES[key]) == current:
				below = str(key)
				break
		if below == "":
			break
		current = below
		steps += 1
	return str(GRADES[steps])


## Step 33a: a grade's name in the language played ("" for none).
static func grade_name(grade: String) -> String:
	return Loc.t(str(GRADE_NAMES[grade])) if GRADE_NAMES.has(grade) else ""


## Step 33a: the next item up an item's path that is made ("" at the top, or off any path; 33e: armor's paths too).
static func next_on_path(id: String) -> String:
	var line := path_line(id)
	if line.is_empty() or is_unique(id):
		return ""
	for i in range(line.find(id) + 1, line.size()):
		if str(line[i]) != "":
			return str(line[i])
	return ""


## Step 33a: a weapon's grade for its tooltip: what it is, which of the five, where it is sold and what comes next on its
## path ("" for an item with no grade).
static func grade_tip(id: String) -> String:
	var grade := item_grade(id)
	if grade == "":
		return ""
	var names: Array = GRADES.map(func(g): return grade_name(g))
	var step := Loc.t("it hits harder, and costs more.")
	match item_slot(id):
		"left_hand":
			step = Loc.t("it defends better, and costs more.")
		"accessory":
			step = Loc.t("its bonus is greater, and it costs more.")
		"chest", "head", "legs", "feet", "hands", "barding":
			step = Loc.t("it holds more, and costs more.")
	var text := Loc.t("Grade: %s, %d of %d (%s). Each grade up is a clear step: %s") \
		% [grade_name(grade), GRADES.find(grade) + 1, GRADES.size(), ", ".join(names), step]
	if is_rare(id) and not is_loot_only(id) and not is_late(id):  # step 33e: the accessories
		text += " " + (Loc.t("Sold now and then in towns, cities and castles.") if grade == "common" else Loc.t("Sold now and then by castles' quartermasters."))
	elif is_centaur_gear(id):
		pass  # step 45a: where it is sold is said for all of it (item_details)
	elif is_heavy_body(id) and not is_loot_only(id) and not is_late(id):  # step 35c
		text += " " + Loc.t("Heavy body armor: sold only by the armourers of cities and castles, and by quartermasters.")
	elif not is_loot_only(id) and not is_late(id):
		match grade:
			"common":
				text += " " + Loc.t("Sold in every market.")
			"quality":
				text += " " + Loc.t("Sold by the %s and by castles' quartermasters; hardly ever in a market.") % Facilities.name_of(Facilities.trade_of(id)).to_lower()
			"professional":
				text += " " + Loc.t("Sold by the %s where the settlement is well off or rich, and by castles' quartermasters.") % Facilities.name_of(Facilities.trade_of(id)).to_lower()
	var next := next_on_path(id)
	if next != "":
		text += " " + Loc.t("Next up its path: %s (%s).") % [item_name(next), grade_name(item_grade(next))]
	return text


## Step 35c: heavy body armor is sold only where there are armorers for it, in cities and castles (Town.refresh_market).
static func is_heavy_body(id: String) -> bool:
	return armor_path(id) == "heavy_armor"


## Step 35c: whether a piece is worn for its armor points, and so priced by them.
static func priced_by_armor(id: String) -> bool:
	return int(item(id).get("armor", 0)) > 0 and (item_slot(id) in ["chest", "head", "legs", "feet", "hands"] or armor_path(id) == "barding")


## Step 45a: made for a centaur's horse half: nobody else can wear it, so it takes nobody else's place in a shop (Town.lay_barding).
static func is_centaur_gear(id: String) -> bool:
	return item_slot(id) in ["barding", "hooves"]


## Step 45a: what a barding or a shoe does besides its armor, in a few words ("" for nothing), and in full.
static func horse_text(id: String) -> String:
	var a := item(id)
	if a.has("slows"):
		return Loc.t("%d free tile less") % int(a["slows"])
	if a.has("bag"):
		return Loc.t("%d more places in the bag") % int(a["bag"])
	if a.has("step"):
		return Loc.t("%d fatigue less a tile") % int(a["step"])
	if a.has("holds"):
		return Loc.t("cannot be pushed")
	if a.has("stumbles"):
		return Loc.t("Trample knocks off balance")
	return ""


static func horse_tip(id: String) -> String:
	var a := item(id)
	if a.has("slows"):
		return Loc.t("Its weight takes %d of the %d tiles a centaur gallops for no AP each turn; the free tiles a skill gives them stay.") % [int(a["slows"]), GALLOP_FREE_STEPS]
	if a.has("bag"):
		return Loc.t("The bag holds %d things instead of %d. Taken off, whatever no longer fits goes to the stash.") % [BAG_SIZE + int(a["bag"]), BAG_SIZE]
	if a.has("step"):
		return Loc.t("Each tile they move costs %d fatigue less, down to 1.") % int(a["step"])
	if a.has("holds"):
		return Loc.t("Nothing pushes them back, drags them or swings them round.")
	if a.has("stumbles"):
		return Loc.t("Whoever their Trample pushes back is off balance too: %d AP lost on their next turn. Trample is a skill of the centaurs' own; for one who has not learned it, these shoes are only armor.") % SWEEP_AP
	return ""


## Step 33e: what kind of armor, shield or accessory a piece is, in words ("closed helmet", "round shield", "ring"), "" for
## none (a weapon, clothes, a quiver).
static func armor_kind(id: String) -> String:
	var path := armor_path(id)
	var key := path
	if key == "":
		var a := item(id)
		match str(a.get("slot", "")):
			"chest":
				key = "%s_armor" % str(a.get("type", ""))
			"head":
				key = "closed_helmet" if is_closed_helm(id) else "open_helmet"
			"hands", "legs", "feet", "hooves":
				key = str(a["slot"])
			"left_hand":
				key = {"buckler": "buckler", "wooden": "round_shield", "reinforced": "round_shield", "heater": "heater",
					"tower": "tower_shield"}.get(str(a.get("look", "")), "")
			"accessory":
				key = str(a.get("look", ""))
	return Loc.t(str(ARMOR_KIND_NAMES[key])) if ARMOR_KIND_NAMES.has(key) else ""


## Step 33e: a closed helmet (a visor or a face plate): more armor, but its wearer shoots and throws worse.
static func is_closed_helm(id: String) -> bool:
	return bool(item(id).get("closed", false))


## Step 33e: what a helmet costs its wearer's shots and throws (0 for an open one or none).
static func helm_ranged_hit(id: String) -> int:
	if not is_closed_helm(id):
		return 0
	return CLOSED_HELM_RANGED_HIT_FINE if item_grade(id) in ["masterwork", "named"] else CLOSED_HELM_RANGED_HIT


## Step 34d: what the light at "hour" costs sight (0 by day).
static func light_sight(hour: int) -> int:
	if hour >= 21 or hour < 5:
		return SIGHT_NIGHT
	if hour < 7 or hour >= 18:
		return SIGHT_TWILIGHT
	return 0


## Step 34d: the light at "hour": "night", "dawn", "dusk" or "day".
static func light_kind(hour: int) -> String:
	if hour >= 21 or hour < 5:
		return "night"
	if hour < 7:
		return "dawn"
	if hour >= 18:
		return "dusk"
	return "day"


## Step 34d: how far "d" sees in a battle at that light ("light": light_sight's), the undead unhindered by the dark.
static func battle_sight(d: Combatant, light: int) -> int:
	return maxi(SIGHT_MIN, d.sight() + (0 if d.has_trait("undead") else light))


## Step 34a: what a helmet costs its wearer's sight (0 for an open one or none).
static func helm_sight(id: String) -> int:
	if not is_closed_helm(id):
		return 0
	return SIGHT_CLOSED_HELM_FINE if item_grade(id) in ["masterwork", "named"] else SIGHT_CLOSED_HELM


static func is_loot_only(id: String) -> bool:
	return bool(item(id).get("loot_only", false))


static func faction(id: String) -> Dictionary:
	return FACTIONS.get(id, FACTIONS["bandits"])


## How many enemies there are, as the player is told before a fight: never a number, only a word
## (on the map tokens, the tooltips, the encounter windows and the contracts). Each entry is the
## most fighters the word covers, and the word: 1-3 Few, 4-8 Some, 9-14 Many, 15-20 Lots...
const SIZE_WORDS := [[3, "Few"], [8, "Some"], [14, "Many"], [20, "Lots"], [30, "Throngs"], [50, "Hordes"],
	[1000000, "Legions"]]


## Which of SIZE_WORDS covers this many fighters (0 = Few).
static func size_band(count: int) -> int:
	for i in SIZE_WORDS.size():
		if count <= int(SIZE_WORDS[i][0]):
			return i
	return SIZE_WORDS.size() - 1


## "Few", "Some", "Many"... for this many fighters, in the current language.
static func size_word(count: int) -> String:
	return size_band_word(size_band(count))


static func size_band_word(band: int) -> String:
	return Loc.t(str(SIZE_WORDS[clampi(band, 0, SIZE_WORDS.size() - 1)][1]))


## Rolls the classes of a warband of this faction and tier (see FACTIONS).
static func roll_army(faction_id: String, tier: int, rng: RandomNumberGenerator) -> Array:
	var tiers: Array = faction(faction_id)["tiers"]
	var army: Array = []
	for entry in tiers[clampi(tier, 0, tiers.size() - 1)]:
		if entry is Array:
			if rng.randf() < float(entry[1]):
				army.append(str(entry[0]))
		else:
			army.append(str(entry))
	return army

## Backgrounds: who a character was before the company (see docs/characters.md). There are no classes:
## a recruit is a background and a race. A background gives:
##   "stats": the range [min, max] each starting stat is rolled in (the sheet's field names);
##   "bonus": flat points added to a stat on top of the roll (only what the background clearly trains);
##   "prowess": stat -> weight: how much likelier its people are to have Prowess there (see roll_prowess);
##   "pool_branches": how many whole basic branches the character's own tree draws (step 18a), 3 to 5;
##   "price": the list price before the race and the rolled stats; the wage is a tenth of the hire price;
##   gear as a kit gives it ("right_hand", "weapons" to pick one from, "chest", "head", "left_hand",
##   "shield_chance"); "branches": the skill branches suggested on the tree screen;
##   "where": how often it shows up in each kind of settlement's tavern (0 or missing: never);
##   step 22b: "regions" (WorldNames.REGION_KEYS) and "races": where, and among whom, it turns up HOME_MULT times as often;
##   "only": true: nowhere else; "perk": what sets its people apart, in words, after the "desc" (background_perk), and
##   "mods" / "place": bonuses that always count, or only in a battle fought there (as the traits': Combatant.trait_mod).
## Names: "name", "name_female" where English has a woman's form, "plural".
const BACKGROUNDS := {
	"farmer": {
		"name": "Farmer", "plural": "Farmers",
		"desc": "Worked the fields from dawn to dusk. Strong back, no training.",
		"stats": {"max_hp": [38, 48], "melee_skill": [45, 55], "ranged_skill": [25, 35], "melee_defense": [0, 6],
			"ranged_defense": [0, 6], "initiative": [90, 105], "resolve": [30, 40]},
		"prowess": {"max_hp": 3, "melee_skill": 2, "endurance": 1},
		"endurance": [92, 105], "pool_branches": 3, "price": 55,
		"right_hand": "club", "weapons": ["club", "spear", "cleaver"],
		"branches": ["maces", "spears", "vanguard"],
		"where": {"village": 10, "town": 4, "city": 2},
	},
	"fisherman": {
		"name": "Fisherman", "name_female": "Fisherwoman", "plural": "Fishermen",
		"desc": "Nets, boats and cold mornings. Quick on their feet, steady in a storm.",
		"stats": {"max_hp": [34, 44], "melee_skill": [45, 55], "ranged_skill": [30, 40], "melee_defense": [0, 6],
			"ranged_defense": [3, 9], "initiative": [100, 115], "resolve": [32, 42]},
		"prowess": {"initiative": 3, "ranged_defense": 2},
		"endurance": [88, 103], "pool_branches": 3, "price": 55,
		"right_hand": "spear", "weapons": ["spear", "dagger"],
		"branches": ["spears", "light_armor", "skirmisher"],
		"where": {"village": 6, "town": 3, "city": 2},
	},
	"hunter": {
		"name": "Hunter", "name_female": "Huntress", "plural": "Hunters",
		"desc": "Lived off the forest with a bow. A keen eye and a patient hand.",
		"stats": {"max_hp": [32, 42], "melee_skill": [40, 50], "ranged_skill": [55, 68], "melee_defense": [0, 6],
			"ranged_defense": [8, 15], "initiative": [105, 118], "resolve": [32, 42]},
		"prowess": {"ranged_skill": 4, "initiative": 2},
		"endurance": [88, 103], "pool_branches": 4, "price": 100,
		"right_hand": "bow", "chest": "gambeson", "head": "hood",
		"branches": ["bows", "light_armor", "skirmisher"],
		"where": {"village": 5, "town": 3, "city": 2},
		"perk": "Hunts at camp: in a forest, the hills or a swamp, each night brings 4 fresh meat (two hunters at most). Can noose wolves and boars alive, break them in, and raise their young.",
	},
	"woodcutter": {
		"name": "Woodcutter", "plural": "Woodcutters",
		"desc": "Felled trees all their life. Swings an axe without thinking.",
		"stats": {"max_hp": [40, 50], "melee_skill": [50, 60], "ranged_skill": [20, 30], "melee_defense": [0, 6],
			"ranged_defense": [0, 6], "initiative": [92, 105], "resolve": [35, 45]},
		"prowess": {"max_hp": 2, "melee_skill": 3, "endurance": 2},
		"endurance": [95, 110], "pool_branches": 3, "price": 70,
		"right_hand": "woodcutter_axe",  # the felling axe (17c)
		"branches": ["axes", "heavy_armor", "vanguard"],
		"where": {"village": 5, "town": 2},
	},
	"miller": {
		"name": "Miller", "plural": "Millers",
		"desc": "Hauled sacks of grain up and down the mill. Broad and slow.",
		"stats": {"max_hp": [40, 50], "melee_skill": [42, 52], "ranged_skill": [20, 30], "melee_defense": [0, 6],
			"ranged_defense": [0, 6], "initiative": [88, 100], "resolve": [32, 42]},
		"prowess": {"max_hp": 3, "resolve": 2, "endurance": 1},
		"endurance": [92, 105], "pool_branches": 3, "price": 55,
		"right_hand": "club",
		"branches": ["maces", "heavy_armor", "vanguard"],
		"where": {"village": 3, "town": 2},
	},
	"blacksmith": {
		"name": "Blacksmith", "plural": "Blacksmiths",
		"desc": "Years at the forge: arms like iron and a hammer that falls true.",
		"stats": {"max_hp": [42, 52], "melee_skill": [52, 62], "ranged_skill": [18, 28], "melee_defense": [3, 9],
			"ranged_defense": [0, 6], "initiative": [90, 102], "resolve": [40, 50]},
		"bonus": {"max_hp": 3},
		"prowess": {"max_hp": 3, "melee_skill": 2, "resolve": 2, "endurance": 2},
		"endurance": [95, 110], "pool_branches": 4, "price": 100,
		"right_hand": "hammer", "chest": "gambeson",
		"branches": ["maces", "heavy_armor", "vanguard"],
		"where": {"village": 1, "town": 3, "city": 3},
	},
	"shepherd": {
		"name": "Shepherd", "name_female": "Shepherdess", "plural": "Shepherds",
		"desc": "Kept the flock from wolves on the hills. Light on their feet, used to long watches.",
		"stats": {"max_hp": [32, 42], "melee_skill": [40, 50], "ranged_skill": [35, 45], "melee_defense": [0, 6],
			"ranged_defense": [3, 9], "initiative": [105, 118], "resolve": [30, 40]},
		"prowess": {"initiative": 3, "ranged_skill": 2},
		"endurance": [90, 105], "pool_branches": 3, "price": 50,
		"right_hand": "club", "weapons": ["club", "dagger"],
		"branches": ["maces", "light_armor", "skirmisher"],
		"where": {"village": 5, "town": 1},
	},
	"rat_catcher": {
		"name": "Rat-catcher", "plural": "Rat-catchers",
		"desc": "Cleared cellars and granaries with a dog and a club. Cheap, quick, and used to filth and bites.",
		"perk": "+10 to hit goblins and beasts.", "place": {"goblins": {"hit": 10}, "beasts": {"hit": 10}},
		"stats": {"max_hp": [28, 38], "melee_skill": [38, 48], "ranged_skill": [20, 30], "melee_defense": [0, 6],
			"ranged_defense": [0, 5], "initiative": [100, 115], "resolve": [26, 36]},
		"prowess": {"initiative": 2},
		"endurance": [80, 94], "pool_branches": 3, "price": 35,
		"right_hand": "dagger", "weapons": ["dagger", "club"],
		"branches": ["daggers", "light_armor", "skirmisher"],
		"where": {"town": 2, "city": 4},
	},
	"thief": {
		"name": "Thief", "plural": "Thieves",
		"desc": "Picked locks and pockets in the alleys. Quick and hard to pin down.",
		"stats": {"max_hp": [30, 40], "melee_skill": [45, 55], "ranged_skill": [30, 40], "melee_defense": [5, 12],
			"ranged_defense": [5, 12], "initiative": [112, 125], "resolve": [28, 38]},
		"prowess": {"initiative": 3, "melee_defense": 2, "ranged_defense": 2},
		"endurance": [80, 94], "pool_branches": 4, "price": 85,
		"right_hand": "dagger", "chest": "gambeson", "head": "hood",
		"branches": ["daggers", "light_armor", "skirmisher"],
		"where": {"town": 3, "city": 4},
	},
	"reaver": {
		"name": "Reaver", "plural": "Reavers",
		"desc": "Rowed with the northern clans and took what they came for. Knows how to fight dirty.",
		"stats": {"max_hp": [36, 46], "melee_skill": [55, 63], "ranged_skill": [20, 30], "melee_defense": [5, 12],
			"ranged_defense": [3, 9], "initiative": [96, 108], "resolve": [30, 40]},
		"prowess": {"melee_skill": 3, "melee_defense": 2, "endurance": 2},
		"endurance": [95, 110], "pool_branches": 4, "price": 100,
		"right_hand": "axe", "chest": "leather_armor", "head": "hood",
		"branches": ["axes", "two_weapons", "skirmisher"],
		"where": {"village": 1, "town": 1, "city": 1}, "regions": ["north"],
	},
	"turncloak": {
		"name": "Turncloak", "plural": "Turncloaks",
		"desc": "Left a noble house's banner in the mud one night. Trained to fight, but quick to lose heart.",
		"stats": {"max_hp": [36, 46], "melee_skill": [55, 63], "ranged_skill": [25, 35], "melee_defense": [8, 14],
			"ranged_defense": [5, 11], "initiative": [98, 110], "resolve": [22, 32]},
		"prowess": {"melee_skill": 2, "melee_defense": 2},
		"endurance": [88, 102], "pool_branches": 4, "price": 95,
		"right_hand": "spear", "weapons": ["spear", "axe"], "chest": "gambeson", "head": "helmet",
		"branches": ["spears", "shields", "vanguard"],
		"where": {"village": 1, "town": 1, "city": 1},
	},
	"watchman": {
		"name": "Watchman", "name_female": "Watchwoman", "plural": "Watchmen",
		"desc": "Walked a town's walls at night with a lantern and a spear. Holds a line and keeps a cool head.",
		"stats": {"max_hp": [36, 46], "melee_skill": [50, 58], "ranged_skill": [25, 35], "melee_defense": [8, 14],
			"ranged_defense": [5, 11], "initiative": [95, 108], "resolve": [38, 48]},
		"bonus": {"melee_defense": 2},
		"prowess": {"melee_defense": 3, "resolve": 2},
		"endurance": [88, 102], "pool_branches": 4, "price": 80,
		"right_hand": "spear", "chest": "gambeson", "head": "hood", "shield_chance": 0.4,
		"branches": ["spears", "shields", "vanguard"],
		"where": {"village": 3, "town": 3, "city": 1},
	},
	"monk": {
		"name": "Monk", "name_female": "Nun", "plural": "Monks",
		"desc": "Left the cloister for the road. Unshakable faith, little else.",
		"stats": {"max_hp": [32, 42], "melee_skill": [40, 50], "ranged_skill": [20, 30], "melee_defense": [3, 9],
			"ranged_defense": [3, 9], "initiative": [92, 104], "resolve": [55, 65]},
		"bonus": {"resolve": 5},
		"prowess": {"resolve": 4},
		"endurance": [78, 92], "pool_branches": 4, "price": 70,
		"right_hand": "club", "chest": "gambeson", "head": "hood",
		"branches": ["maces", "light_armor", "veteran"],
		"where": {"village": 1, "town": 1, "city": 2},
	},
	"border_veteran": {
		"name": "Border veteran", "plural": "Border veterans",
		"desc": "Held the marches against the orcs, year after year, then tried to settle down. It did not take.",
		"stats": {"max_hp": [38, 48], "melee_skill": [60, 68], "ranged_skill": [25, 35], "melee_defense": [10, 16],
			"ranged_defense": [8, 14], "initiative": [100, 112], "resolve": [45, 55]},
		"prowess": {"melee_skill": 2, "melee_defense": 2, "resolve": 2},
		"endurance": [85, 100], "pool_branches": 5, "price": 150,
		"right_hand": "spear", "weapons": ["spear", "axe"], "chest": "leather_armor", "head": "helmet",
		"shield_chance": 0.6,
		"branches": ["spears", "shield_and_steel", "veteran"],
		"where": {"village": 1, "town": 2, "city": 3},
	},
	"castle_guard": {
		"name": "Castle guard", "plural": "Castle guards",
		"desc": "Stood at a lord's gate in all weathers, until they asked for more pay. Hard to move, hard to scare.",
		"stats": {"max_hp": [38, 48], "melee_skill": [55, 63], "ranged_skill": [25, 35], "melee_defense": [12, 18],
			"ranged_defense": [8, 14], "initiative": [98, 110], "resolve": [48, 58]},
		"prowess": {"melee_defense": 3, "resolve": 2, "melee_skill": 2},
		"endurance": [88, 103], "pool_branches": 5, "price": 160,
		"right_hand": "spear", "chest": "gambeson", "head": "helmet", "left_hand": "wooden_shield",
		"branches": ["spears", "shields", "vanguard"],
		"where": {"town": 1, "city": 2},
	},
	"free_lance": {
		"name": "Free lance", "plural": "Free lances",
		"desc": "Fights for whoever pays, and has for years. Expensive, and worth it.",
		"stats": {"max_hp": [42, 52], "melee_skill": [64, 72], "ranged_skill": [30, 40], "melee_defense": [13, 19],
			"ranged_defense": [10, 16], "initiative": [105, 115], "resolve": [50, 60]},
		"bonus": {"resolve": 5},
		"prowess": {"melee_skill": 3, "melee_defense": 3, "resolve": 2},
		"endurance": [90, 105], "pool_branches": 5, "price": 240,
		"right_hand": "sword", "weapons": ["sword", "axe", "spear"], "chest": "chainmail", "head": "helmet",
		"shield_chance": 0.7,
		"branches": ["swords", "medium_armor", "veteran"],
		"where": {"city": 2},
	},
	"barrow_warden": {
		"name": "Barrow-warden", "plural": "Barrow-wardens",
		"desc": "Kept the old mounds shut, and what sleeps in them asleep. Nothing on a battlefield frightens them any more.",
		"perk": "+10 Resolve against the undead.", "place": {"undead": {"resolve": 10}},
		"stats": {"max_hp": [36, 46], "melee_skill": [42, 52], "ranged_skill": [20, 30], "melee_defense": [0, 6],
			"ranged_defense": [0, 6], "initiative": [90, 102], "resolve": [50, 62]},
		"prowess": {"resolve": 3, "max_hp": 2},
		"endurance": [90, 105], "pool_branches": 3, "price": 60,
		"right_hand": "club", "head": "hood",
		"branches": ["maces", "survivor", "veteran"],
		"where": {"village": 1, "town": 1, "city": 1}, "regions": ["north"],
	},
	"fair_champion": {
		"name": "Fair champion", "plural": "Fair champions",
		"desc": "Won the wrestling at every fair for ten leagues around. Hard to put down, and it shows.",
		"stats": {"max_hp": [42, 52], "melee_skill": [58, 66], "ranged_skill": [20, 30], "melee_defense": [6, 12],
			"ranged_defense": [3, 9], "initiative": [100, 112], "resolve": [40, 50]},
		"prowess": {"melee_skill": 3, "max_hp": 2, "melee_defense": 2, "endurance": 2},
		"endurance": [95, 110], "pool_branches": 4, "price": 130,
		"right_hand": "club", "weapons": ["club", "axe"],
		"branches": ["maces", "duelist", "vanguard"],
		"where": {"town": 2, "city": 2},
	},
	"trapper": {
		"name": "Trapper", "plural": "Trappers",
		"desc": "Set snares in the snow and the deep woods, and never asked whose woods they were. A sure shot who does not tire.",
		"stats": {"max_hp": [32, 42], "melee_skill": [42, 52], "ranged_skill": [52, 64], "melee_defense": [0, 6],
			"ranged_defense": [6, 12], "initiative": [104, 116], "resolve": [32, 42]},
		"prowess": {"ranged_skill": 3, "endurance": 2, "initiative": 1},
		"endurance": [93, 108], "pool_branches": 4, "price": 85,
		"right_hand": "bow", "weapons": ["bow", "crossbow"], "head": "hood",
		"branches": ["bows", "crossbows", "footwork"],
		"where": {"village": 2, "town": 1}, "regions": ["north"],
		"perk": "Hunts at camp: in a forest, the hills or a swamp, each night brings 4 fresh meat (two hunters at most). Can noose wolves and boars alive, break them in, and raise their young.",
	},
	"drover": {
		"name": "Drover", "plural": "Drovers",
		"desc": "Walked herds and wagons from market to market and saw off more than one ambush.",
		"stats": {"max_hp": [36, 46], "melee_skill": [48, 56], "ranged_skill": [30, 40], "melee_defense": [3, 9],
			"ranged_defense": [3, 9], "initiative": [102, 114], "resolve": [36, 46]},
		"prowess": {"endurance": 3, "initiative": 2, "max_hp": 1},
		"endurance": [95, 110], "pool_branches": 4, "price": 70,
		"right_hand": "spear", "weapons": ["spear", "club"], "chest": "gambeson",
		"branches": ["spears", "light_armor", "leadership"],
		"where": {"village": 1, "town": 2, "city": 2}, "regions": ["south", "desert"],
	},
	# ---- Step 22b: the regions' and races' own ("only": found nowhere else).
	"charcoal_burner": {
		"name": "Charcoal burner", "plural": "Charcoal burners",
		"desc": "Lived by the smoking heaps in the Heartlands' forests, a week awake at a time. Black to the elbows, and never tired.",
		"stats": {"max_hp": [38, 48], "melee_skill": [48, 58], "ranged_skill": [20, 30], "melee_defense": [0, 6],
			"ranged_defense": [0, 6], "initiative": [90, 104], "resolve": [34, 44]},
		"prowess": {"endurance": 3, "max_hp": 3, "melee_skill": 1},
		"endurance": [97, 112], "pool_branches": 3, "price": 65,
		"right_hand": "woodcutter_axe",
		"branches": ["axes", "survivor", "vanguard"],
		"where": {"village": 2, "town": 1, "city": 1}, "regions": ["heartlands"], "only": true,
	},
	"tunnel_digger": {
		"name": "Tunnel-digger", "plural": "Tunnel-diggers",
		"desc": "Cut galleries under the mountains by lamplight. Built like a pit prop, at home on broken ground.",
		"perk": "On hills, walking costs them no fatigue.", "place": {"hills": {"no_step_fatigue": 1}},
		"stats": {"max_hp": [42, 52], "melee_skill": [50, 60], "ranged_skill": [18, 28], "melee_defense": [3, 9],
			"ranged_defense": [0, 6], "initiative": [86, 98], "resolve": [38, 48]},
		"prowess": {"max_hp": 3, "endurance": 3, "melee_skill": 1},
		"endurance": [97, 112], "pool_branches": 4, "price": 95,
		"right_hand": "hammer",
		"branches": ["maces", "heavy_armor", "survivor"],
		"where": {"village": 1, "town": 1, "city": 1}, "regions": ["north"], "races": ["dwarf"], "only": true,
	},
	"stone_keeper": {
		"name": "Stone-keeper", "plural": "Stone-keepers",
		"desc": "Tended the standing stones of the West, and left the Fair Folk their milk and their silence.",
		"perk": "Knows the old ways: opens choices in the events of folklore.",
		"stats": {"max_hp": [32, 42], "melee_skill": [42, 52], "ranged_skill": [25, 35], "melee_defense": [3, 9],
			"ranged_defense": [3, 9], "initiative": [95, 108], "resolve": [52, 62]},
		"prowess": {"resolve": 4, "melee_defense": 1},
		"endurance": [84, 98], "pool_branches": 4, "price": 75,
		"right_hand": "club", "head": "hood",
		"branches": ["maces", "light_armor", "leadership"],
		"where": {"village": 2, "town": 1, "city": 1}, "regions": ["west"], "races": ["elf"], "only": true,
	},
	"bargeman": {
		"name": "Bargeman", "name_female": "Bargewoman", "plural": "Bargemen",
		"desc": "Poled boats down the great rivers of the East. Stands where the deck moves and does not fall.",
		"stats": {"max_hp": [40, 50], "melee_skill": [48, 57], "ranged_skill": [25, 35], "melee_defense": [6, 12],
			"ranged_defense": [0, 6], "initiative": [94, 107], "resolve": [34, 44]},
		"prowess": {"max_hp": 3, "melee_defense": 3},
		"endurance": [90, 105], "pool_branches": 4, "price": 75,
		"right_hand": "pitchfork",  # (2026-12-24: two-handed, for his Long pole needs 2 tiles)
		"branches": ["spears", "vanguard", "survivor"],
		"where": {"village": 1, "town": 2, "city": 2}, "regions": ["east"], "only": true,
	},
	"steppe_runner": {
		"name": "Steppe runner", "plural": "Steppe runners",
		"desc": "Carried word and loosed arrows across the grass sea. Gone before the dust settles.",
		"stats": {"max_hp": [32, 42], "melee_skill": [42, 52], "ranged_skill": [52, 64], "melee_defense": [0, 6],
			"ranged_defense": [5, 11], "initiative": [112, 125], "resolve": [32, 42]},
		"prowess": {"initiative": 3, "ranged_skill": 3},
		"endurance": [90, 105], "pool_branches": 4, "price": 95,
		"right_hand": "bow",
		"branches": ["bows", "footwork", "skirmisher"],
		"where": {"village": 1, "town": 1, "city": 1}, "regions": ["east"], "races": ["centaur"], "only": true,
	},
	"cliff_lookout": {
		"name": "Cliff lookout", "plural": "Cliff lookouts",
		"desc": "Watched sea and valley from a ledge no one else could reach. Misses nothing, and is rarely hit.",
		"perk": "Sees ambushes coming (opens a choice in some events), and 2 tiles farther in battle.",
		"stats": {"max_hp": [30, 40], "melee_skill": [40, 50], "ranged_skill": [50, 61], "melee_defense": [0, 6],
			"ranged_defense": [12, 19], "initiative": [108, 121], "resolve": [32, 42]},
		"prowess": {"ranged_defense": 3, "initiative": 3, "ranged_skill": 1},
		"endurance": [84, 98], "pool_branches": 4, "price": 90,
		"right_hand": "bow", "head": "hood",
		"branches": ["bows", "light_armor", "footwork"],
		"where": {"village": 1, "town": 1, "city": 1}, "regions": ["west"], "races": ["winged"], "only": true,
	},
	"vineyard_hand": {
		"name": "Vineyard hand", "plural": "Vineyard hands",
		"desc": "Cut vines on the southern terraces from first light to last. Good with a blade, and in no hurry.",
		"stats": {"max_hp": [36, 46], "melee_skill": [48, 58], "ranged_skill": [25, 35], "melee_defense": [0, 6],
			"ranged_defense": [0, 6], "initiative": [94, 107], "resolve": [32, 42]},
		"prowess": {"endurance": 4, "melee_skill": 2},
		"endurance": [98, 113], "pool_branches": 3, "price": 60,
		"right_hand": "cleaver",
		"branches": ["cleavers", "light_armor", "survivor"],
		"where": {"village": 2, "town": 1, "city": 1}, "regions": ["south"], "only": true,
	},
	"salt_boiler": {
		"name": "Salt-boiler", "plural": "Salt-boilers",
		"desc": "Boiled brine on the Desert's coast, between the fire and the sun. Tough as old rope, and hates the cold.",
		"perk": "In snow: -5 Initiative and -5 Resolve.", "place": {"snow": {"initiative": -5, "resolve": -5}},
		"stats": {"max_hp": [41, 51], "melee_skill": [48, 58], "ranged_skill": [20, 30], "melee_defense": [0, 6],
			"ranged_defense": [0, 6], "initiative": [92, 105], "resolve": [36, 46]},
		"prowess": {"max_hp": 3, "endurance": 3},
		"endurance": [97, 112], "pool_branches": 3, "price": 65,
		"right_hand": "club",
		"branches": ["maces", "survivor", "vanguard"],
		"where": {"village": 2, "town": 1, "city": 1}, "regions": ["desert"], "only": true,
	},
	"mummer": {
		"name": "Mummer", "plural": "Mummers",
		"desc": "Juggled, tumbled and told lies in every market square. Fights as they dance: somewhere else.",
		"perk": "Each night at camp, +2 mood to everyone who is less than Content.",
		"stats": {"max_hp": [30, 40], "melee_skill": [42, 52], "ranged_skill": [32, 42], "melee_defense": [4, 10],
			"ranged_defense": [4, 10], "initiative": [112, 125], "resolve": [32, 42]},
		"prowess": {"initiative": 4, "melee_defense": 1},
		"endurance": [86, 100], "pool_branches": 4, "price": 80,
		"right_hand": "dagger",
		"branches": ["daggers", "footwork", "leadership"],
		"where": {"village": 1, "town": 2, "city": 2},
	},
	"herbalist": {
		"name": "Herbalist", "plural": "Herbalists",
		"desc": "Knew every root in the wood, and which of them to keep away from children. Calm hands.",
		"perk": "Tends the company: wounds and injuries heal a quarter faster, and medicine goes twice as far (one herbalist is enough).",
		"stats": {"max_hp": [30, 40], "melee_skill": [38, 48], "ranged_skill": [28, 38], "melee_defense": [0, 6],
			"ranged_defense": [0, 6], "initiative": [95, 108], "resolve": [46, 56]},
		"prowess": {"resolve": 3, "initiative": 1},
		"endurance": [82, 96], "pool_branches": 4, "price": 85,
		"right_hand": "dagger", "head": "hood",
		"branches": ["daggers", "light_armor", "survivor"],
		"where": {"village": 2, "town": 1},
	},
	# ---- Step 43d (Taming): those who live by animals. "pet": the one they join with.
	"houndsman": {
		"name": "Houndsman", "name_female": "Houndswoman", "plural": "Houndsmen",
		"desc": "Kept a lord's pack, and preferred it to the lord. Sleeps badly without something breathing at the foot of the bed.",
		"perk": "Joins with a war dog of their own. Can noose wolves and boars alive, break them in, and raise their young.",
		"stats": {"max_hp": [34, 44], "melee_skill": [46, 55], "ranged_skill": [32, 42], "melee_defense": [2, 8],
			"ranged_defense": [3, 9], "initiative": [102, 114], "resolve": [38, 48]},
		"prowess": {"melee_skill": 2, "initiative": 2, "resolve": 2},
		"endurance": [93, 108], "pool_branches": 4, "price": 180,
		"right_hand": "spear", "weapons": ["spear", "club"], "chest": "gambeson", "pet": "war_dog",
		"branches": ["spears", "light_armor", "leadership"],
		"where": {"town": 2, "city": 2},
	},
	"bear_leader": {
		"name": "Bear-leader", "plural": "Bear-leaders",
		"desc": "Walked a muzzled bear from fair to fair until the bear died of old age. Speaks low, stands still, and has most of the fingers.",
		"perk": "Can noose wolves and boars alive, 10% more surely than others, break them in, and raise their young; and alone knows how with giant spiders, gold ants, and the young of wargs and worse.",
		"stats": {"max_hp": [38, 48], "melee_skill": [48, 57], "ranged_skill": [25, 35], "melee_defense": [2, 8],
			"ranged_defense": [0, 6], "initiative": [96, 108], "resolve": [46, 56]},
		"prowess": {"resolve": 3, "max_hp": 2, "melee_skill": 1},
		"endurance": [95, 110], "pool_branches": 4, "price": 150,
		"right_hand": "club", "chest": "gambeson",
		"branches": ["maces", "medium_armor", "leadership"],
		"where": {"town": 1, "city": 1}, "regions": ["east", "south"], "only": true,
	},
}

## Old saves: the class a company member had becomes this background (step 12a), stats kept.
const OLD_CLASS_BACKGROUNDS := {"swordsman": "border_veteran", "spearman": "border_veteran", "archer": "hunter"}


## Step 22b: the backgrounds that went (too like another game's), and the one of our world each became in a save of
## before (save version 32): who they are changes name, their stats, traits, gear and skills stay.
const OLD_BACKGROUNDS := {"beggar": "rat_catcher", "gravedigger": "barrow_warden", "caravan_hand": "drover",
	"pit_fighter": "fair_champion", "retired_mercenary": "border_veteran", "squire": "castle_guard",
	"sellsword": "free_lance", "raider": "reaver", "deserter": "turncloak", "poacher": "trapper",
	"militiaman": "watchman"}
## Step 22b: a background turns up this many times as often in its own region, or among its own race.
const HOME_MULT := 4
## Step 22b, the starting company: two different people who have fought (START_FIGHTERS, and the region's own in
## START_REGION_FIGHTERS), a watchman, and one of the region's people (START_OWN).
const START_FIGHTERS := ["border_veteran", "fair_champion", "castle_guard"]
const START_REGION_FIGHTERS := {"north": ["reaver"]}
const START_OWN := {"heartlands": ["charcoal_burner", "hunter"], "north": ["trapper", "barrow_warden", "tunnel_digger"],
	"west": ["stone_keeper", "cliff_lookout"], "east": ["bargeman", "steppe_runner"], "south": ["vineyard_hand", "drover"],
	"desert": ["salt_boiler", "drover"]}


## The backgrounds of a company that starts in this region (WorldNames.REGION_KEYS): see START_FIGHTERS.
static func roll_start_company(region_key: String, rng: RandomNumberGenerator) -> Array:
	var fighters: Array = START_FIGHTERS + START_REGION_FIGHTERS.get(region_key, [])
	var out: Array = []
	for i in 2:
		out.append(fighters.pop_at(rng.randi() % fighters.size()))
	out.append("watchman")
	var own: Array = START_OWN.get(region_key, START_OWN["heartlands"])
	out.append(own[rng.randi() % own.size()])
	return out


static func background(id: String) -> Dictionary:
	return BACKGROUNDS.get(id, {})


## A background's name, a woman's where there is one (English "Fisherwoman", Portuguese "Pescadora").
static func background_name(id: String, female := false) -> String:
	var b := background(id)
	if b.is_empty():
		return id
	if female:
		return Loc.tg(str(b.get("name_female", b["name"])), true)
	return Loc.t(str(b["name"]))


## How likely a background is in the tavern of this kind of settlement ("where"), region (WorldNames.REGION_KEYS) and
## for a recruit of this race: HOME_MULT times as often at home, never elsewhere for an "only" one (step 22b).
static func background_weight(id: String, kind: String, region_key := "", race_id := "human") -> int:
	var b := background(id)
	var weight := int(b.get("where", {}).get(kind, 0))
	if b.get("regions", []).has(region_key) or b.get("races", []).has(race_id):
		return weight * HOME_MULT
	return 0 if bool(b.get("only", false)) else weight


## Picks the background of a new tavern recruit, by background_weight.
static func roll_background(kind: String, rng: RandomNumberGenerator, region_key := "", race_id := "human") -> String:
	var total := 0
	for id in BACKGROUNDS:
		total += background_weight(id, kind, region_key, race_id)
	if total <= 0:
		return "farmer"
	var roll := rng.randi() % total
	for id in BACKGROUNDS:
		roll -= background_weight(id, kind, region_key, race_id)
		if roll < 0:
			return id
	return "farmer"

## Settlement and noble house names are in WorldNames (by region of the world).

const FIRST_NAMES := [
	"Aurel", "Benedict", "Cassius", "Darius", "Eloy", "Faust", "Jasper", "Hector",
	"Ivo", "Jordan", "Laurence", "Matthias", "Nolan", "Octavian", "Roy", "Silvan",
	"Tobias", "Vance", "Blaise", "Custer", "Lorenzo", "Simon",
]
const EPITHETS := [
	"the Red", "Steadyhand", "the Old", "Crooktooth", "the Quiet", "Sharpeye",
	"the Lame", "Lightfoot", "the Young", "Greybeard", "the Stubborn", "Scarface",
]
const FEMALE_FIRST_NAMES := [
	"Adela", "Brunhild", "Clotilde", "Edda", "Gisela", "Helga", "Ida", "Ingrid",
	"Liesel", "Matilda", "Odile", "Rosamund", "Sigrun", "Thea", "Ursula", "Wilhelmina",
	"Aveline", "Beatrix", "Constance", "Isolde", "Margery", "Sabine",
]
## Women's epithets: translated with Loc.tg(), in the woman's form ("a Ruiva").
const FEMALE_EPITHETS := [
	"the Red", "Steadyhand", "the Old", "Crooktooth", "the Quiet", "Sharpeye",
	"the Lame", "Lightfoot", "the Young", "the Widow", "the Stubborn", "Scarface",
]
const ENEMY_NAMES := [
	"Garrick", "Raymond", "Bartholomew", "Crispin", "Anselm", "Theodore",
	"Zachary", "Leander", "Fabian", "Quentin", "Belmont", "Agenor",
]
const FEMALE_ENEMY_NAMES := [
	"Griselda", "Morwenna", "Hedda", "Agnes", "Berthe", "Kunigunde",
	"Rowena", "Elspeth", "Gudrun", "Mildred", "Ottilie", "Wynn",
]
const HAIR_COLORS := ["5a3a22", "2b2228", "c9a24a", "9c4a26", "7a7068"]


## Health bar color by the remaining fraction (0.0 to 1.0).
static func hp_color(fraction: float) -> Color:
	if fraction > 0.6:
		return Color("6cc04a")
	if fraction > 0.3:
		return Color("e0c040")
	return Color("d04a3a")
