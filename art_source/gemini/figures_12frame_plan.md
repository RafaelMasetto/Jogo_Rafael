# The 12-frame sets: the plan (first the elf woman)

The owner's call (2026-12-17), after the pilot (`figures_12frame_pilot.md`, painted and smooth): the people's actions
in **12 frames**, **two clips a sheet** (6 columns by 4 rows, each clip two rows read like a book), and **a clip for each
way of fighting and for each attack a weapon can make**: not one blow for every one-handed weapon, and not one blow for
all of a weapon's actions (the owner: the weapon actions will have their own moves). Sheets are cheap now (the owner has
many Gemini accounts); the limit is checking them, and two clips a sheet keeps a bad sheet's cost small. The elf woman is
the first set painted this way; the older sets keep their 6-frame clips until they are painted again, and the game plays
whichever a set has.

## The attacks in the game

Every weapon has its family's actions (`GameData.FAMILY_ACTIONS`), or its own list, and a third one for whoever knows
the family's skill (`THIRD_ACTIONS`); shields and skills bring more. Checked against all 140 weapons and 55 actions
(2026-12-17):

| Weapons | Plain blow | Second action | Third (skill) |
|---|---|---|---|
| swords, one-handed (12) | Slash | Parry (stance) | Answering steel (a riposte) |
| greatsword | Slash | Headsman's cut (huge overhead) | Answering steel |
| undead greatswords (4) | Slash | Parry | Answering steel |
| axes and cleavers, one-handed (15) | Chop | Hook shield (hook the rim, yank) | Make kindling (smash the shield) |
| great axes (12) | Downward strike | Roundhouse (a full turn) | Make kindling |
| orc great cleavers (4) | Chop | Hook shield | Make kindling |
| maces, one-handed, flail included (17) | Bash | Ring the helm (a blow to the head) | Break their nerve |
| mauls, two-handed (4) | Bash | Ring the helm | Break their nerve |
| daggers, sickles, hook-knives (11) | Stab | Find the gap (into an armour seam) | Last kindness (finish the fallen) |
| spears, one-handed (9) | Thrust | Levelled spear (stance) | Stake down (pin to the ground) |
| spears and polearms, two-handed (7) | Thrust | Levelled spear, Sweep (the legs) | Stake down |
| bows (16) | Shoot | Aimed shot | Rain of arrows (shot high) |
| crossbows (7) | Shoot | Point blank | Bolt through |
| thrown (22) | Throw | | |
| no weapon | (fists) | | |
| shields | Shield wall (stance), Shield shove, Shield bash | | |
| skills | By the collar, Dirt in the eyes, Cast the net, Set a snare, False blow, Whirl of steel (two weapons), War cry, Sound the horn, Call them out, Bind the wound, Play dead, Slip past, Heels in the mud | | |

**Clips shared rather than painted twice**: the aimed shot, point blank and bolt through are the shot (the aimed shot
holds its aim a beat longer, in code); play dead is the death; the levelled spear is the spear brace; the four orc great
cleavers could take the great axes' list (a game change, the owner's call), and otherwise play the great axe clips as
their chop and hook.

## Every move a weapon kind can make (now and later)

The owner (2026-12-17): the weapon actions will grow, and each will want its own move: a greatsword chops overhead, but
also thrusts and sweeps wide across several foes. So each kind's sheets are numbered and grow as moves are added
(`greatswords/`, `greatswords2/`, `greatswords3/`...), two moves a sheet. *In game* marks a move an action plays today;
the rest are moves for actions to come (each one a game design choice first: what it does, its cost).

| Kind | Moves |
|---|---|
| sword, one hand | diagonal slash *(in game)*, parry *(in game)*, riposte *(in game: answering steel)*, feint *(in game: false blow)*, point thrust, overhead cut, pommel strike, bind the blade (pin the foe's weapon) |
| greatsword | overhead chop *(in game: headsman's cut)*, diagonal slash *(in game)*, parry, riposte *(in game)*, point thrust, **wide horizontal sweep through several foes**, half-sword thrust (a gloved hand on the blade, into the armour's gaps), murder-stroke (the pommel used as a hammer) |
| axe, one hand | chop *(in game)*, hook the shield *(in game)*, smash the shield *(in game: make kindling)*, hook the leg (trip), backhand hack, beard-hook the neck and pull |
| great axe | downward strike *(in game)*, roundhouse *(in game)*, smash the shield *(in game)*, hook and pull, haft jab, rising cut from below |
| mace and hammer, one hand | bash *(in game)*, ring the helm *(in game)*, break their nerve *(in game)*, spike jab (the morning star, the hammer's pick), backhand to the knee |
| flail | overhead swing *(in game)*, ring the helm *(in game)*, swing over the shield's rim, wrap the weapon (disarm) |
| maul | overhead smash *(in game)*, ring the helm *(in game)*, horizontal sweep through several foes, haft shove, ground slam (staggers those around) |
| dagger | stab *(in game)*, find the gap *(in game)*, last kindness *(in game)*, overhand (ice-pick) stab, slash across, hold and stab (grapple close) |
| sickle, hook-knife | hooking slash *(in game as the stab)*, hook a limb and pull, catch the shield's rim |
| spear, one hand | overhand thrust *(in game)*, levelled spear *(in game)*, stake down *(in game)*, underhand thrust, thrust over a shield wall, throw it (javelin style) |
| spear and polearm, two hands | piston thrust *(in game)*, levelled spear *(in game)*, sweep the legs *(in game)*, stake down *(in game)*, high thrust at the face, butt strike behind, glaive cut, pole hook (pull a rider or shield) |
| bow | shot *(in game)*, aimed shot *(in game, a longer aim)*, rain of arrows *(in game)*, two quick shots, point-blank shot, strike with the bow (close in) |
| crossbow | shot *(in game)*, point blank *(in game)*, bolt through *(in game)*, reload, stock bash |
| thrown | overarm throw *(in game)*, flick *(in game)*, underarm lob, two at once (knives) |
| shield | shield wall *(in game)*, shove *(in game)*, bash *(in game)*, rim strike, cover an ally |
| no weapon | punch *(in game)*, kick, grapple and throw, headbutt |

## The sheets, by weapon kind

A weapon is painted on every sheet of its kind, so its pictures cover its whole kit; worn things and hair on every
sheet. Each sheet is a folder in `art_source/gemini/figures/elf_female/12/` (a tall sheet's folder is named for its one clip), holding its bare sheet and its layers
under the usual names (`actions_bare.png`, `top-gambeson.png`, `weapon-hand_axe.png`...). **Phase 1** is each kind's
plain blow, so every fighter has her 12 frames; **phase 2** the actions.

| # | Folder | Rows 1-2 | Rows 3-4 | Weapons on it | Shields | Phase |
|---|---|---|---|---|---|---|
| 1 | `swords/` | sword **slash** | **parry** (held) | short sword, rusted sword | yes | 1 |
| 2 | `swords2/` | **answering steel** (parry, then the riposte) | **false blow** (a feint, pulled back) | same | yes | 2 |
| 3 | `greatsword_slash/`, `greatsword_headsman/` (tall) | greatsword **slash** (a level sweep at chest height) | **headsman's cut** | greatsword | no | 1 |
| 4 | `greatsword_parry/`, `greatsword_riposte/` (tall) | **parry**, two hands | **answering steel**, two hands | greatsword | no | 2 |
| 5 | `axes/` | axe **chop** | **hook shield** | hand axe, cleaver, orc cleaver, orc axe, bearded axe | yes | 1 |
| 6 | `axes2/` | **make kindling** | (free) | same | yes | 2 |
| 7 | `greataxe_strike/`, `greataxe_roundhouse/` (tall) | **downward strike** | **roundhouse** | war axe, bearded axe | no | 1 |
| 8 | `greataxe_kindling/` (tall) | **make kindling**, two hands | (none: one move) | same | no | 2 |
| 9 | `maces/` | mace **bash** | **ring the helm** | club, hammer, flanged mace, spiked club | yes | 1 |
| 10 | `maces2/` | **break their nerve** | (free) | same | yes | 2 |
| 11 | `flail/` | flail **bash** (the ball circles once) | flail **ring the helm** | flail | yes | 1 (2 for the second clip) |
| 12 | `maul_bash/`, `maul_daze/` (tall) | maul **bash** (straight down, all the weight) | maul **ring the helm** | every maul (2026-12-19: each of the nine two-handed maces its own layer) | no | 1 |
| 12c | `maul_nerve/` (tall) | maul **break their nerve** (a rising blow from below, then held looming over him) | (none: one move) | every maul | no | 2 |
| 13 | `daggers/` | dagger **stab** | **find the gap** | dagger, shiv | yes | 1 |
| 14 | `daggers2/` | **last kindness** (kneeling, down onto the fallen) | sickle **stab** (a hooking slash) | dagger, shiv; sickle | yes | 1 (the sickle), 2 |
| 15 | `spear_thrust/`, `spear_thrust_two/` (tall, guide) | **thrust**, one hand, overhand over a shield | **thrust**, two hands, like a piston | spear, goblin spear, old spear | yes, rows 1-2 | 1 |
| 16 | `spear_brace/`, `spear_sweep/` (tall, guide) | **levelled spear** (kneeling brace) | **sweep** (the shaft low across the legs) | same | no | 2 |
| 17 | `spear_stake/`, `spear_stake_two/` (tall, guide) | **stake down**, one hand | **stake down**, two hands | same | yes, rows 1-2 | 2 |
| 18 | `pole_cut/`, `pole_hook/` (tall, guide) | **pole cut** (the glaives' thrust) | **pole hook** (the hooks' thrust) | goblin spear | no | 1 |
| 19 | `bows/` | bow **shoot** | **rain of arrows** (aimed high) | short bow, horn bow, goblin bow | no | 1 |
| 20 | `crossbows/` | crossbow **shoot** | (free: a reload) | crossbow | no | 1 |
| 21 | `throws/` | **throw**, overarm (javelins, pilums, axes) | **throw**, a flick (darts, knives) | spear, goblin spear, old spear, hand axe, orc axe; dagger, shiv | yes | 1 |
| 22 | `shield/` | **shield wall** (held) | **shield shove** and **bash** (one punch) | none painted: the right fist stays by the hip for the game to put the weapon in | yes | 1 |
| 23 | `body/` | **death** (also play dead) | **punch** (no weapon) | none | no | 1 |
| 24 | `freehand/` | **by the collar** | **dirt in the eyes** | none | yes | 2 |
| 25 | `tricks/` | **cast the net** | **set a snare** | net, snare (new pictures) | no | 2 |
| 26 | `voice/` | **war cry** | **sound the horn** | horn (new picture) | no | 2 |
| 27 | `care/` | **bind the wound** | **call them out** | none | no | 2 |

**Phase 1**: 17 sheets (1, 3, 5, 7, 9, 11, 12, 13, 14, 15, 18, 19, 20, 21, 22, 23; 14 for its sickle half), about 260
pictures for her: on each sheet the bare body and her 8 worn things and hair looks, the weapons of its kind, and the 5
shields where a shield can be carried; two pose guides (15, 18). **Phase 2**: 10 more sheets, about 150 pictures.
**Later still**: Whirl of steel and every blow with a weapon in each hand (the *Two weapons* skill: the one-handed
weapons painted again in the left hand); slip past, heels in the mud.

**New pictures needed first**: the maul (the four two-handed maces use the war axe's today), and for phase 2 the net,
the snare and the horn: into the next Gemini weapons sheet (`weapons_prompts.md`).

## Tall sheets for the big weapons (the owner, 2026-12-18)

The greatsword's first sheet (`greatswords_first/`, kept out of the bake) showed it: in a cell that is four fifths figure,
a blade held up over her head has nowhere to go, so Gemini cut it at the cell's top or laid it flat across her head. So
**the big weapons paint one move a sheet**: 6 columns by 2 rows, frames 1 to 6 on top and 7 to 12 below, **the figure
small, in the lower half of each tall cell**, the upper half left empty for the weapon (in pixels she is even a little
bigger than on the 6-by-4 sheets). The folder is named for its clip. The greatsword, the great axes, the mauls, the spears
and the polearms (the rows marked *tall* above); the one-handed weapons keep two moves a sheet. Their clips are baked 32
pixels taller, all of it above the set's canvas (`ABOVE_12`, anims.json `"above"`), and 32 wider on each side (`SIDE_12`,
`"side"`), and the battle draws them out into the frame's margin, so a blade held high or level at full reach is not cut
either. Twice the pictures for those kinds (the worn things and hair on
each move's sheet): the owner's call, sheets being cheap.

Gemini does not draw her small when asked: the greatsword's two bare sheets came back with her two thirds of the cell tall
(2026-12-18). So **Claude makes the room**: `tools/make_tall_sheet.gd` lays each frame of the painted sheet (saved as
`actions_painted.*`), at the size it was painted, into a cell twice as wide and as tall, at the bottom and to the Left,
Centre or Right, away from where its blade points, and writes `actions_bare.png` (2688 by 1512); the mannequin is made from
that, and every layer is painted over the mannequin, with all that white round her. The bake cuts a one-clip sheet at twice
the usual width, so the figure is still the size its cutting was tuned on.

## Which weapon plays which clip

The clip is chosen from the action and the weapon: `<action>` for the weapon's kind (the family, two-handed or not, and
a `"motion"` in `GameData.WEAPONS` where the family is wrong: the flail, the sickles and hook-knives, the darts and knives
to throw, the goblin glaives and hooks, the mauls). An action without its own clip yet plays the kind's plain blow; a
set without the 12-frame clips plays its old 6-frame ones (`Paperdoll.attack_clips` tries them in that order, then
PixelLab's), so nothing breaks while the sheets are painted one by one. Today the battle plays the same attack clip for
every action; it will pass the action along.

## The order of painting

1. Sheet 1, `swords/` (bare, 8 worn things and hair, 2 swords, 5 shields): the second pilot, with weapons and shields.
   Claude bakes it as soon as the code below is in, and it plays in the game.
   **From sheet 4 (`daggers/`) on, every layer is painted over the mannequin** (the owner, 2026-12-18, after the pilot on
   sheet 3): Claude makes `actions_mannequin.png` from the bare sheet, the layers attach it, the bake cuts them by colour.
2. The rest of phase 1: axes, maces, daggers (13, 14), greatswords, great axes, bows, crossbows, throws, shield, body,
   then the spears and polearms with their guides, the flail, the maul once its picture exists.
3. Phase 2, kind by kind.

## What every prompt keeps (from what went wrong before)

- the grid: 6 by 4, pure white, the figure the same size in every cell, the feet on one ground line in each row
- her face and skin from her reference only; her chest toward the viewer in every frame (she leans and lunges, never turns
  her back)
- frame 1's stance held through the clip, and frame 12 leading back into it (the pilot's feet came together in frames 1
  and 12, so the loop would hop)
- each frame only a little further than the one before; the key poses named frame by frame
- which hand is which, said in every prompt; the shield arm never the one that strikes
- a weapon held up and ready on guard, never hanging; above the fist until the blow comes down; the edge or head facing
  the way it moves
- a long weapon may run past its row's top into the row above, never cut off flat
- every frame of the clip shows the weapon (the bake names a frame left empty)
- a weapon or shield one size in every frame (the elf woman's orc cleaver, 2026-12-17: twice as long, on a haft held by
  its middle, where she pulled it to her hip): the prompts give its size against
  her body, say it never grows or shrinks, and that she holds it at the handle's end (`$SIZE` in `figures_12_prompts.ps1`)
- a held stance (parry, shield wall, levelled spear) ends in frames that loop while it lasts
- for the spear and polearm sheets, a pose guide with a plain staff first

## The code (Claude, before sheet 1 is baked)

- `tools/import_figure_actions.gd`: a sheet folder's layout and clips from a table (`12/<folder>`: 6 by 4, two clips of
  12 frames), beside the 6-by-5 sheets A, B and C; frame times about half today's (a blow lasts the same); a clip may
  hold a frame longer (the top of a wind-up, the hit) or loop its last frames (a stance)
- the overhang across a row's top: inside a clip, row 2's frames reach into row 1's cells; the bake follows only pixels
  joined across the edge, so it holds
- `Paperdoll`: the clip for an action and a weapon, the 12-frame clip first; the thrown weapons drawn in their throw; the
  bare fists for no weapon
- the battle: the action used passed to the figure's animation (today every attack plays one clip)
- the few weapons whose move is not their family's: `Paperdoll.POLE_MOTION` (the goblin glaives and hooks), `ART_MOTION`
  (the flail, the sickles and hooks), `FLICKED_ART` (darts and knives to throw); the mauls are the two-handed maces
- **Done (2026-12-17)**: the bake's 12-frame sheets (`SHEETS_12`, 27 folders), `Paperdoll.twelve_clip()` tried first
  for the blow, the 12-frame death (`die`) first for the fall; tested on the pilot. Still to do: the action passed from
  the battle (each action its own clip), the thrown weapons drawn in their throw.
- tests: each weapon and action finds its clip, old sets keep theirs, a 12-frame set plays 12 frames

The prompts (one generator, like `figures_elves_prompts.ps1`) are written once this plan is agreed, sheet by sheet,
starting with sheet 1.
