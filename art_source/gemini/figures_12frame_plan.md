# The 12-frame sets: the plan (first the elf woman)

The owner's call (2026-12-17), after the pilot (`figures_12frame_pilot.md`, painted and smooth): the people's actions
in **12 frames**, **two clips a sheet** (6 columns by 4 rows, each clip two rows read like a book), and **one clip for
each way of fighting**, not one blow for every one-handed weapon. Sheets are cheap now (the owner has many Gemini
accounts); the limit is checking them, and two clips a sheet keeps a bad sheet's cost small. The elf woman is the first
set painted this way; the older sets keep their 6-frame clips until they are painted again, and the game plays whichever
a set has.

## The clips and the sheets

Each sheet is a folder in `art_source/gemini/figures/elf_female/12/`, holding its bare sheet and its layers under the
usual names (`actions_bare.png`, `top-gambeson.png`, `weapon-hand_axe.png`...).

| Sheet (folder) | Rows 1-2 | Rows 3-4 | Weapons painted on it | Shields |
|---|---|---|---|---|
| 1. `blades/` | **sword cut**: a diagonal slash, the edge leading | **axe chop**: overhead, bites in, pulls free | short sword, rusted sword; hand axe, cleaver, orc cleaver, orc axe, bearded axe | yes (5) |
| 2. `maces/` | **mace smash**: shorter wind-up, the weight behind it | **flail swing**: the ball circles once before it lands | club, hammer, flanged mace, spiked club; flail | yes (5) |
| 3. `knives/` | **dagger stab**: quick, low, close in | **sickle hook**: a hooking slash that pulls in | dagger, shiv; sickle | yes (5) |
| 4. `great/` | **greatsword chop**: the pilot's chop | **great axe chop**: a bigger, slower arc | greatsword; war axe, bearded axe | no |
| 5. `maul/` | **maul smash**: two hands, straight down, all the weight | **punch**: bare fists | maul (new picture, see below) | no |
| 6. `bows/` | **bow shot**: draw, aim, loose, nock again | **crossbow shot**: level, shoot, lower to reload | short bow, horn bow, goblin bow; crossbow | no |
| 7. `throws/` | **overarm throw**: javelins, pilums, axes | **flick**: darts and knives | spear, goblin spear, old spear, hand axe, orc axe; dagger, shiv | yes (5) |
| 8. `spears/` (pose guide first) | **two-handed thrust**: the shaft at one angle, like a piston | **overhand thrust** over a shield | spear, goblin spear, old spear (each on both clips) | yes (5), rows 3-4 |
| 9. `polearms/` (pose guide first) | **pole cut**: a long diagonal cut | **pole hook**: catch and pull | goblin spear (the goblin glaives and hooks) | no |
| 10. `death/` | **death**: falls, lands, lies still | (free: a hit flinch, later) | none | no |

**About 150 pictures for her**: on every sheet the bare body and her 8 worn things and hair looks (90 in all), the two
pose guides, 34 weapon pictures and 25 shields. Weapons and shields are painted only on the sheets that use them.

**The maul has no picture of its own**: the four two-handed maces (orc maul, iron maul, ram's head maul, gatebreaker) use
the war axe's today. A maul picture goes into the next Gemini weapons sheet (`weapons_prompts.md`) before sheet 5's maul
layer is painted; the punch half of sheet 5 can be painted before.

## Which weapon plays which clip

By family, and a `"motion"` in `GameData.WEAPONS` where the family is wrong:

| Clip | Plays for |
|---|---|
| sword cut | family sword, one-handed |
| axe chop | family axe, one-handed (cleavers included) |
| mace smash | family mace, one-handed, but the flail |
| flail swing | the flail (`"motion": "flail"`) |
| dagger stab | family dagger, but the sickles |
| sickle hook | the sickle, hookblade, gutting hook, reaper's grin (`"motion": "hook"`) |
| greatsword chop | family sword, two-handed |
| great axe chop | family axe, two-handed |
| maul smash | family mace, two-handed |
| punch | no weapon (`no_weapon`) |
| bow shot / crossbow shot | families bow / crossbow |
| overarm throw | family thrown: javelins, pilums, throwing axes |
| flick | family thrown: darts and throwing knives (`"motion": "flick"`) |
| two-handed thrust | family spear, two-handed (war spear, partisan, the Long Answer) |
| overhand thrust | family spear, one-handed |
| pole cut | the pole cleaver and gutting glaive (`"motion": "pole_cut"`) |
| pole hook | the crow's beak and moonhook (`"motion": "pole_hook"`) |

A set without the new clip plays its old one (`Paperdoll.attack_clips` tries the 12-frame clip first, then the 6-frame
ones, then PixelLab's), so nothing breaks while sets are painted one by one.

**Not in this plan, later:** two weapons (the *Two weapons* skill; such a fighter has no Gemini clip today): a blow with
the off hand, and every one-handed weapon painted again in the left hand, about 20 sheets; and the actions that may
deserve their own move (shield bash and shove, parry, levelled spear, sweep and roundhouse, whirl of steel, cast the net,
dirt in the eyes, bind the wound, the horn and war cry, play dead). Each is a sheet of two clips when its time comes.

## The order of painting

1. **Sheet 1, `blades/`**, whole (bare, 8 worn things and hair, 7 weapons, 5 shields): the second pilot, with weapons
   and shields this time. Claude bakes it as soon as the code below is in, and it plays in the game.
2. Sheets 2, 3 and 4 (the melee weapons most fighters carry).
3. Sheet 6 (bows), sheet 7 (throws).
4. Sheets 8 and 9 (the spears and polearms, each with its pose guide).
5. Sheet 10 (death), sheet 5 (the punch now, the maul once its picture exists).

## What every prompt keeps (from what went wrong before)

- the grid: 6 by 4, pure white, the figure the same size in every cell, the feet on one ground line in each row
- her face and skin from her reference only; her chest toward the viewer in every frame (she leans and lunges, never turns
  her back)
- **frame 1's stance held through the clip** and frame 12 leading back into it (the pilot's feet came together in frames 1
  and 12, so the loop would hop)
- each frame only a little further than the one before; the key poses named frame by frame
- which hand is which, said in every prompt; the shield arm never the one that strikes
- a weapon held up and ready on guard, never hanging; above the fist until the blow comes down; the edge or head facing
  the way it moves
- a long weapon may run past its row's top into the row above, never cut off flat
- every frame of the clip shows the weapon (the bake names a frame left empty)
- for the two-handed spear and polearm clips, a pose guide with a plain staff first

## The code (Claude, before sheet 1 is baked)

- `tools/import_figure_actions.gd`: a sheet folder's layout and clips from a table (`12/<sheet>`: 6 by 4, two clips of
  12 frames), beside the 6-by-5 sheets A, B and C; frame times about half today's (a blow lasts the same); a clip may
  hold a frame longer (the top of a wind-up, the hit)
- the overhang across a row's top: inside a clip, row 2's frames reach into row 1's cells; the bake follows only pixels
  joined across the edge, so it holds
- `Paperdoll`: the clip for a weapon by family and `"motion"`, the 12-frame clip first; the thrown weapons drawn in their
  throw; the bare fists for no weapon
- `GameData.WEAPONS`: `"motion"` on the flail, the sickles and hooks, the darts and knives to throw, the goblin glaives
  and hooks
- tests: each weapon finds its clip, old sets keep theirs, a 12-frame set plays 12 frames

The prompts (one generator, like `figures_elves_prompts.ps1`) are written once this plan is agreed, sheet by sheet,
starting with sheet 1.
