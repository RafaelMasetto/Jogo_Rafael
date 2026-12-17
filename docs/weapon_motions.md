# Weapon motions: the animation catalogue

The companion of `docs/arms_and_armor.md` (the owner's ask of 2026-12-15): every way a fighter moves a weapon, shield or
body in a real fight, written as **rows of six frames** for the Gemini actions sheets of step 25
(`art_source/gemini/figures_prompts.md`). The study says *what* a technique is; this file says *how it looks*, frame by
frame, and which actions and weapons use it. A **reference and a menu**: which sheets get painted, and when, is the
owner's call.

## How the sheets work today

- One **bare actions sheet** per paper-doll set (`art_source/gemini/figures/<set>/actions_bare.png`): 6 columns by 5 rows
  on white, the body seen three-quarter from above, turned to the lower right, feet on one ground line per row.
- Then **one edit per thing** (worn layer, weapon, shield): the same sheet with only that thing added. The difference is the
  thing's frames; `tools/import_figure_actions.gd` cuts them onto the set's canvas and bakes the clips
  `attack_slash`, `attack_thrust`, `attack_heavy`, `attack_shoot`, `death`.
- `Paperdoll.animations()` picks the attack clip **by the weapon's family** (`scripts/art/paperdoll.gd`), not by the action.

That first sheet is **sheet A** below. Its rows cover the plain blows of every family and death.

**What a new sheet costs.** Each new sheet needs, for each set, a new bare sheet **and an edit for every worn layer again**
(their poses change), plus an edit for each weapon or shield seen in its rows. The human man took about fifty sheets for
sheet A; a new sheet for him costs about as many, less the weapons that do not appear in it. So: **few sheets, each
used by many actions**, and the rows grouped so each weapon shows up on as few sheets as possible.

**What the code needs for a second sheet** (a later step, not designed here): the import tool reading more than one sheet
per set (for example `actions_b_bare.png` and `<layer>@b.png`, or a folder per sheet) and more clip names; and an
action-to-clip field (`ACTIONS[id]["motion"]`), so an action plays its own row and falls back to its family's clip.

## Rules for drawing a row

- **Six frames, four beats**: 1 the guard (where the motion starts), 2 the wind-up (anticipation: the weapon goes the other
  way first), 3 the strike in motion, 4 **the contact** (the frame the game should hit on, and the one held a beat
  longer), 5 the follow-through, 6 back to guard. A stance row is the reverse: 1 to 3 moving into the stance, 4 to 6 held
  with a small breath (a loop of frames 4 to 6).
- **Feet stay on the row's ground line**, the importer anchors by the legs. A step forward is shown by the front foot
  moving, never the whole figure sliding; a fall ends on the same line.
- **The free hand does something**: on a shield, on the haft, guarding the face, reaching to grab. A hand hanging limp
  reads as a dummy.
- **The weapon's weight shows**: a dagger moves from the wrist and is back at once; a mace's head lags then leads; a
  two-handed axe's swing pulls the shoulders round and the recovery is slow (frames 5 and 6 further from frame 1).
- **No smear or speed lines** (they would be cut as part of the weapon), no ground, no shadow, no effects: sparks, blood
  and dust are the battle's own effects, drawn on top.
- **One figure only.** A grapple or a throw is mimed (the hands close on a man who is not there); the victim's half is his
  own **thrown back and down** row (B5).

## The catalogue

Each row: the six frames, the families and actions that use it, and the edits it needs. ✓ marks the rows of sheet A.

### Sheet A: the plain blows (✓ painted for the human man and woman)

**A1 ✓ One-handed overhead cut.** 1 guard, weapon up at the shoulder, shield forward; 2 weapon raised high and wound back
behind the head; 3 swinging down and forward; 4 contact, arm extended at the lower right, body leaning in; 5 follow
through low across the body; 6 recover to guard. *Families:* sword, axe, mace, flail (until E5), cleaver. *Actions:*
Slash, Chop, Bash, Ring the helm, Hook shield (until C3), Make kindling (one-handed), Break their nerve, False blow (frames
1 to 3, then back).

**A2 ✓ One-handed thrust.** 1 guard, fist drawn back at the hip; 2 coiled further back, weight on the back foot; 3 driving
forward; 4 contact, arm straight out to the lower right, front knee bent; 5 the pull back; 6 guard. *Families:* spear (one
hand), dagger. *Actions:* Thrust, Stab, Find the gap, Stake down, Levelled spear's free blow.

**A3 ✓ Two-handed swing.** 1 both hands on one grip, weapon over the right shoulder; 2 raised higher, body twisted away; 3
the great downward swing; 4 contact, low in front; 5 follow through low past the left foot; 6 slow recovery. *Families:*
greatsword, two-handed axes, military flail, two-handed maces (the polearms' cut: C6, 2026-12-16). *Actions:* Downward strike, Headsman's cut,
Make kindling, Cleave the helm.

**A4 ✓ Bow shot.** 1 bow held low; 2 raised to the lower right, arrow nocked; 3 drawn to the cheek; 4 held (the aim); 5
loosed, string hand flying back; 6 lowered. *Families:* bow, crossbow (held at the shoulder). *Actions:* Shoot, Aimed shot
(hold frame 4 longer), Point blank, Bolt through, Whistling arrow, Fire arrow.

**A5 ✓ Death.** Struck, staggering back, falling, landing on the back, lying still.

### Sheet B: guard and shield (everyone; the first new sheet to paint)

Used by every fighter whatever he holds, so it pays first. Its plan, as a step of the todo, is step 27 (2026-12-15).
A weapon held in one hand and one held in two cannot share a guard (the importer takes everything an edit changes for the
weapon: a left arm moved onto a haft would come out as a second arm), so the sheet has a guard for each; the sidestep it
first had went to sheet F (F4).

**B1 One-handed guard (a stance).** 1 ready, the weapon at the shoulder, the shield arm forward; 2 the weapon swung up
across the body, the point up and to the left, hilt high (the sword's *hanging guard*); 3 the blade meeting an unseen
blow, the elbow braced; 4 to 6 held: the guard, a small breath in the shoulders. *Actions:* Parry, Answering steel (B1
frames 1 to 3, then A1), Levelled spear (one-handed spears), High guard / Low guard / Point on line (the stance's look),
Bind and wind; and the **parried** reaction (frames 2 and 3) when a blow misses a man in his guard.

**B2 Two-handed guard (a stance).** 1 ready, both fists together on one grip at the right hip; 2 raised before the right
shoulder, the weapon lying across the body, its tip up and to the left; 3 braced against an unseen blow; 4 to 6 held,
breathing. *Actions:* Parry (greatswords), Levelled spear (war spears, the partisan), Haft ward, the longsword's guards;
the parried reaction for two-handed fighters.

**B3 Shield up and braced (a stance).** 1 ready; 2 the shield raised square in front, the body sinking behind it; 3 the
front knee bent, shoulder into the shield, the weapon drawn back over its rim; 4 to 6 held, braced. *Actions:* Shield
Wall, Heels in the mud (without a shield, the forearm alone), Cover a friend, Raise the shield (the same pose with the
shield tilted up), Set the pavise, Stakes (the kneeling variant: see C5); the **blocked** reaction (frames 2 and 3) when a
blow misses a man with a shield.

**B4 Shield punch.** 1 ready; 2 the shield drawn back to the chest, the body turning; 3 driven forward from the shoulder,
the front foot stepping in; 4 contact: the boss (or rim) at the lower right, arm straight; 5 drawn back; 6 ready.
*Actions:* Shield shove, Shield bash, Push of shields, Pin the blade (the buckler held forward pressing, frame 4 held), and,
**without a shield**, the **pommel strike** and a punch (the fist leading).

**B5 Thrown back and down.** 1 struck in the chest, jerked back, arms flung wide; 2 staggering a step back; 3 down on the
right knee, the left hand on the ground; 4 pushing up on the knee; 5 rising; 6 ready. *For the game:* the whole row when a
fighter is shoved, swept, dazed or bowled over (Shield shove, Shield bash, Sweep, Ring the helm, the boars' Bowl over);
frames 1 to 3, held on 3, for the **knocked down** state when it comes (Pull down, the trips and throws), 4 to 6 when he
gets up. *Play dead* uses the death row instead (its last frame held, then the idle).

### Sheet C: long and heavy (when polearms and the longsword's grips come)

**Sheet C as it is painted** (the owner, 2026-12-16: "two-handed thrusts, two-handed slashes for polearms like voulges,
bardiches and glaives"): row 1 **C1** the two-handed thrust, row 2 **C6** the polearm's long cut (below), row 3 **C7** the
one-handed spear thrust, overhand over a shield (below; 2026-12-17, in place of C2, the horizontal sweep, which no weapon
played), row 4 C3 hook and pull, row 5 C5 bracing: every spear move on one sheet. C4, the hilt-first murder-stroke, moves
to a later sheet (only the longsword needs it). Written out for the dwarf woman: `art_source/gemini/figures_dwarf_prompts.md`, section 4.

**C6 The polearm's long cut** (2026-12-16). The hands stay apart on the haft the whole time, the back hand near the end,
the front hand a forearm up it: what sets it apart from A3, where the fists are together on a short grip. 1 guard, both
fists low at the right hip; 2 raised high over the right shoulder, the blade standing up and back behind the head, the
front hand higher; 3 the cut begins, the front hand pulling down and forward, the back hand pushing up and over, the body
turning to the lower right; 4 contact, both arms long, the blade at the lower right at waist height; 5 follow-through
low beside the front knee; 6 guard. The long haft gives the blade a wider arc and more weight than A3's. *Families:*
voulge, bardiche, glaive, Lochaber axe, the halberd's and the bill's blade, the war scythe, the poleaxe's axe. *Actions:*
the plain cut of those weapons, Cleave the helm (halberd, poleaxe), Reap (the scythe, low).

**C7 One-handed spear thrust, overhand** (2026-12-17). The free arm carries the shield: its fist raised in front of the
left shoulder, still, the shield covering the left side. The spear in the right fist overhand, knuckles up, the shaft along
the forearm, the fist above the right shoulder. 1 guard, the point forward and a little down at the enemy's face; 2 drawn
back beside the ear, the weight on the back foot; 3 driving forward and down over the shield rim, the front foot stepping;
4 contact, the arm straight out at shoulder height above the shield, almost the whole spear in front of the fist; 5 pulled
back over the shoulder; 6 guard. Overhand rather than underhand at the hip: the shaft never crosses the legs, where Gemini
kept drawing it behind the body. *Families:* the one-handed spears (spear, goblin spear, old spear, a held javelin).
*Actions:* Thrust, Levelled spear's free blow, Stake down (one-handed).

**C1 Two-handed thrust.** 1 the weapon held low and level at the hip, both hands apart on the haft (or one on the grip,
one on the blade: the half-sword); 2 drawn back, the back hand at the hip; 3 driven forward, the front foot stepping; 4
contact, both arms extended, the point at the lower right at face height; 5 pulled back along the same line; 6 guard.
*Families:* two-handed spears, pikes, polearms' thrust, the longsword's half-sword. *Actions:* Thrust (two-handed),
Shorten the sword, Top spike, Feint high strike low, Stake down; reversed (the butt end forward, frames 3 and 4 to the
**left**) for the **Butt-spike**.

**C2 Horizontal sweep.** 1 the weapon held at the left hip, pointing back; 2 the body coiled to the left; 3 swung round at
waist height, the hips leading; 4 the blade passing in front, arms long; 5 carried on round to the right, the body turned
almost away; 6 the slow return. *Actions:* Roundhouse, Whirl of steel, Sweep, Thwart stroke (at head height), the
Zweihänder's figure-eight, Sweep the legs (low, the blade at the ankles).

**C3 Hook and pull.** 1 the polearm (or bearded axe) raised, hook forward; 2 reached out high to the lower right; 3 the
hook coming down over something unseen; 4 caught: the arms locked, leaning back; 5 pulling back hard, the back foot braced,
the body low; 6 the weapon back to guard. *Actions:* Hook shield, Pull down, Lever him down, Rope him (with the lasso
already flown: the pull alone).

**C4 Hilt first (the murder-stroke).** 1 the sword held reversed, both hands gripping the blade, the hilt up over the right
shoulder like a hammer; 2 raised higher; 3 the hilt brought down; 4 contact, the crossguard at the lower right, head
height; 5 pulled clear; 6 the sword turned back to its grip. *Actions:* Hilt first. With a war hammer or a poleaxe's hammer
held normally, the same blow is A3; this row is the sword's alone, and worth it only with the longsword.

**C5 Brace for the charge (a stance).** 1 guard; 2 dropping to the right knee; 3 the spear's butt set in the ground
behind the back foot, the point angled up to the lower right at chest height; 4 to 6 held, the hands tight on the haft.
*Actions:* Brace for the charge, Levelled spear (when the spear is long), Stakes and Set the pavise (with nothing in hand:
kneeling to plant).

### Sheet D: throws and missiles (when thrown weapons and slings come)

**D1 Overhand throw.** 1 the javelin held at the shoulder, point forward, the left arm out to aim; 2 drawn far back, body
turned, weight on the back foot; 3 the arm coming over; 4 the release, the arm straight, the front foot planted; 5 the
follow through down across the body; 6 standing, empty-handed. *Actions:* Throw the spear, Foul the shield (pilum, angon),
javelins, plumbata (an underarm variant), the winged folk's drop.

**D2 Side throw.** 1 the axe, knife or net held low at the right side; 2 drawn back across the body; 3 the arm whipping
round flat; 4 the release at the lower right; 5 follow through; 6 standing. *Actions:* Throw the axe, Throw the knife,
kpinga, Cast the net (the net spreading is the battle's effect), Dirt in the eyes (underarm, from a crouch).

**D3 Whirl and release.** 1 the sling (or lasso) hanging from the right hand; 2 whirled up beside the head; 3 a second
whirl, the body turning; 4 the release, the arm extended to the lower right; 5 the arm dropping; 6 standing. *Actions:*
Sling stone, to the head; the staff sling (both hands, the pole swinging overhead); Rope him (the throw).

**D4 Span the crossbow.** 1 the crossbow held at the hip; 2 bent forward, the bow's stirrup to the ground, the right foot in
it; 3 the string hooked on the belt (or the lever fitted); 4 straightening up, the string drawn back to the nut; 5 a bolt
laid in the groove; 6 the crossbow up at the shoulder. *Actions:* Span. Worth painting only if the span becomes an action
of its own.

**D5 Volley at the sky.** 1 bow held low; 2 an arrow drawn from the quiver; 3 nocked, the bow raised high; 4 drawn to the
ear at 45 degrees up; 5 loosed, the bow hand still high; 6 lowered. *Actions:* Rain of arrows (today it plays A4), Fire
arrow over a wall.

### Sheet E: close and dirty (when wrestling, flails and the new dagger moves come)

**E1 Reverse-grip stab.** 1 the dagger held point down, fist at the chest; 2 raised above the head, the left hand reaching
forward to seize; 3 driven down; 4 contact low at the lower right, the body bent over it (a man held or on the ground); 5
wrenched out; 6 guard. *Actions:* Last kindness, Find the gap (in armour), the jambiya's and rondel's stab.

**E2 Rising cut.** 1 guard; 2 the weapon dropped low behind the right hip; 3 swept up from below; 4 contact at waist or hand
height in front; 5 carried up over the left shoulder; 6 guard. *Actions:* Crooked stroke, Strike the hand, Knee breaker
(the same, aimed lower), the spine-whip's lash (the whip a long arc).

**E3 Grapple and throw.** 1 guard, weapon hand drawn back; 2 the free hand reaching out to the lower right at collar
height; 3 seized: the arm pulled in, the front foot stepping behind an unseen leg; 4 the hip turning, the body twisting
hard; 5 the arms flung down and across (the throw); 6 standing over the spot. *Actions:* By the collar, Trip, Bear him
down, Disarm (frames 1 to 4, then a jerk back).

**E4 Kick.** 1 guard; 2 the right knee raised high; 3 the leg driven out; 4 contact, the sole at the lower right, knee
height, the arms out for balance; 5 the leg drawn back; 6 guard. *Actions:* Kick, the centaurs' kick (their own sheet).

**E5 Flail whirl and strike.** 1 the flail hanging; 2 swung round beside the body; 3 whirled overhead, the head trailing;
4 brought over and down, the chain long, the head at the lower right beyond the arm's reach; 5 the head bouncing back; 6
caught low. *Actions:* the flail's Bash (over the shield), Whirl (frames 2 and 3 looped), the kisten.

### Sheet F: rouse and tend (when the skills' own buttons need a body)

Several actions from skills play no motion today. One sheet gives them all a body.

**F1 War cry.** 1 standing; 2 the head thrown back, chest out; 3 the weapon raised high, mouth wide; 4 to 6 held, the arm
shaking. *Actions:* War Cry, Call them out.

**F2 Horn.** 1 standing; 2 the horn raised to the mouth; 3 the head back, cheeks full; 4 to 6 held. *Actions:* Sound the
horn; the carnyx; the Wild Hunt.

**F3 Kneel and tend.** 1 standing; 2 dropping to one knee; 3 hands busy low in front (binding, setting, mixing); 4 and 5 the
hands working; 6 standing. *Actions:* Bind the wound, Set a snare, Bitter draught (the hands to the mouth in frame 4),
Catch breath (hands on the knees, frames 3 to 5).

**F4 Sidestep** (sheet B's first row 4, moved here for the two-handed guard). 1 ready; 2 weight shifted to the left foot,
the body leaning away; 3 the right foot swung back and round, the body turned side-on, weapon kept between; 4 the new
stance, low; 5 settling; 6 ready again, facing the same way. *Actions:* Slip past, Step out of line, Duck (frames 2 and 3
lower, under a blow), Trade places' start; a **dodged** reaction when a blow misses a light fighter. (The aimed draw this
row first held is Sheet A's A4 with frame 4 held longer, in code.)

**F5 Arrows in hand.** 1 bow raised, three arrows held against the grip; 2 the first drawn and loosed; 3 the next nocked; 4
loosed; 5 the third; 6 lowered. *Actions:* Arrows in hand, the steppe's rapid shooting.

## Which weapon plays which row (2026-12-16)

The owner: one thrust and one swing for everything will not do; each kind of weapon its own motion. The rows each family
should play, today's weapons and the study's backlog (`docs/arms_and_armor.md`) together:

| Weapons | Held | Their blow | Their thrust |
|---|---|---|---|
| Sword, arming sword, messer, sabre, axe, mace, club, hammer, cleaver, flail | one hand | A1 | A2 (swords) |
| Dagger, knife, shiv, sickle | one hand | A1 (a sickle's hook) | A2 |
| Spear, javelin held, goblin spear, old spear | one hand | none | **C7, overhand over the shield** (A2 until sheet C is played) |
| **Rapier, foil (fleuret), small-sword** (one-handed, though long: the free hand back for balance, or with a dagger or cloak) | one hand | A1 (a light cut) | **G1, the fencing lunge** (new, below) |
| Greatsword, Zweihänder, war axe, two-handed mace, military flail | two hands, together | A3 | none (C1's half-sword for the longsword) |
| Longsword | two hands | A3 | C1 (half-sword) |
| **Estoc** (the two-handed thrusting sword against plate) | two hands, apart | A3 (rarely) | **C1** |
| War spear, pike, partisan, spetum, goblin hook spear and barbed pike, barrow pike, legion and deathless spear | two hands, apart | none | **C1** |
| **Voulge, bardiche, glaive, Lochaber axe, war scythe** | two hands, apart | **C6, the polearm's long cut** | C1 (the glaive's point) |
| Halberd, bill, poleaxe, guisarme, goblin pole-cleaver, crow's beak, gutting glaive, moonhook | two hands, apart | **C6** | C1 (the spike); C3 (the hook) |
| Bow, crossbow | two hands | A4 | none |

**G1 The fencing lunge** (one hand; for a later sheet with the duellist's moves: the rapier, the foil, the small-sword).
1 en garde: side-on, the sword arm forward and bent, the point toward the lower right at face height, the free arm raised
and curved behind the head for balance, knees bent; 2 the sword arm straightening first, the point leading; 3 the front
foot stepping far forward, the back leg pushing straight; 4 the full lunge: the body long and low, the front knee over the
foot, the sword arm and the back leg in one line, the free arm flung straight back; 5 the recovery, pushing back off the
front foot; 6 en garde. Not A2: A2 is a soldier's short stab from the hip, the free fist kept at the belly.

**For the next set: a better one-handed slash, and two one-handed thrusts** (the owner, 2026-12-17, after the dwarf
woman's weapons). Done in the elves' prompts (`art_source/gemini/figures_elves_prompts.md`, 2026-12-17): their row 1 is the
blow below, their row 2 the blade's stab, the spears on sheet C. What was to settle:
- **A1, the slash, needs a better bare row.** The painted rows drifted from A1 above: the guard is the fist low at the hip,
  not the weapon up at the shoulder, so every weapon edit has to hang the weapon down in frames 1, 5 and 6, and a sword
  hanging point-down is no ready stance ("really ugly"). Paint the next bare sheet's row 1 from a frame-by-frame
  description, as the dwarf woman's row 3 was: a real guard (the weapon arm up, the weapon ready), the wind-up, the cut,
  the follow-through, back to the guard.
- **The face and skin from the set's own reference, never from the pose guide** (2026-12-17): the dwarf woman's sheet A,
  painted with the dwarf man's sheet attached for the poses, took his grim face and paler skin, so her attacks look a
  little unlike her own standing sprite; her sheet C, painted with her sheet A only as a guide for the cells, kept her
  reference's face and tan. Every bare-sheet prompt says which picture gives what.
- **A thrust with a blade is not a thrust with a spear.** A2 serves both today, and both look wrong in places. A dagger, a
  short sword's point, a rapier (and the backlog's foils and small-swords) stab with the fist: the point leads from the fist,
  the arm is the whole reach (A2 as it is, or G1's lunge for the rapier family). A one-handed spear (spear, goblin spear,
  old spear, a held javelin) is a different body: the shaft lies along the forearm, the fist grips it behind its middle, the
  whole arm and shoulder drive the shaft forward past the fist, and the spear stays in front of the body in every frame
  (the dwarf woman's spear was drawn behind her legs). So **two thrust rows**: the blade's stab and the spear's thrust,
  underhand at the hip or overhand at the shoulder (the owner to choose).
- **Where the second thrust goes: decided** (the owner, 2026-12-17, on Claude's suggestion): sheet C's row 3, **C7**,
  overhand over a shield, in place of the horizontal sweep. Cheapest: every set paints sheet C anyway for the two-handed
  spears and polearms, a sixth row on sheet A would shrink the figures and mean repainting the four sets done, and a sheet
  of its own would mean painting every worn thing again. Sheet A's row 2 stays the blade's stab; the rapier family gets
  G1 later. Written out for the dwarf woman (`figures_dwarf_prompts.md`, section 4).
## Today's actions and the row each should play

| Action | Plays now | Should play | Sheet |
|---|---|---|---|
| Slash, Chop, Bash, Ring the helm, Break their nerve | A1 | A1 | A ✓ |
| Thrust, Stab, Stake down | A2 | A2 (blades) / C7 (one-handed spears) / C1 (two hands) | A ✓ / C |
| Downward strike, Headsman's cut, Make kindling | A3 | A3 | A ✓ |
| Shoot, Aimed shot, Point blank, Bolt through | A4 | A4 | A ✓ |
| Rain of arrows | A4 | D5 | D |
| Find the gap | A2 | A2 / E1 in armour | E |
| Last kindness | the family's | E1 | E |
| Hook shield | A1 | C3 (sheet C's row 4) | C |
| Sweep, Roundhouse, Whirl of steel | the family's | C2 | C |
| Parry, Answering steel, False blow | the family's / none | B1 or B2 (+ the blow) | B |
| Shield Wall, Heels in the mud | none | B3 | B |
| Shield shove, Shield bash | the family's | B4 (their target: B5) | B |
| Levelled spear | none | B1 or B2 / C5 | B / C |
| Slip past, Trade places | the walk | F4 | F |
| Sweep, Ring the helm (their target) | the hit | B5 | B |
| Play dead | none | A5 (the death, held) | A ✓ |
| By the collar | the family's | E3 | E |
| Cast the net, Dirt in the eyes | the family's | D2 | D |
| War Cry, Call them out | none | F1 | F |
| Sound the horn | none | F2 | F |
| Bind the wound, Set a snare, Bitter draught, Catch breath | none | F3 | F |

## Order, if the owner wants them

1. **Sheet B** first (step 27 of the todo): every fighter uses it (the guards, the shield, thrown back), it gives the
   stances a body, and B5's knocked down frames open the trips and throws of the study.
2. **Sheet C** with the polearm family (the study's biggest gap: halberd, bill, poleaxe) and the longsword: started with the
   dwarf woman (2026-12-16), its rows C1, C6, C2, C3, C5.
3. **Sheet D** with thrown weapons and the sling.
4. **Sheet F** for the skills' actions; **sheet E** with wrestling and the flail's own row.

Each sheet: the code first (the import tool and the action-to-clip field), then one set (the human man), checked in play,
then the other sets in the order of step 25.

## Bare-sheet prompts, ready to use

In the words of `art_source/gemini/figures_prompts.md`, *The bare actions sheet*: the same opening (the attached figure,
16:9, 6 columns and 5 rows on white, three-quarter view from above turned to the lower right, the same ground line in each
row, hands closing on nothing), then the five rows of the sheet. To be written out in full in `figures_prompts.md` when a
sheet is chosen (the owner's rule: every prompt fleshed out); these are the rows' bones.

- **Sheet B**: written out in full in `art_source/gemini/figures_prompts.md`, *Sheet B: guard and shield*.
- **Sheet C.** Row 1, a two-handed thrust: both fists apart on one level grip at the hip, drawn back, driven forward to the
  lower right at face height with a step, pulled back. Row 2, a horizontal sweep: both fists at the left hip, the body
  coiled, swung round at waist height, carried on round to the right, slowly back. Row 3, hook and pull: both fists raised
  high and forward, brought down, locked, then pulled back hard with the body low and the back foot braced. Row 4, a
  reversed overhead blow: both fists together high over the right shoulder, gripping as if holding a sword by its blade,
  brought down hard, then turned back. Row 5, bracing: dropping to the right knee, both fists low and apart as if setting a
  long spear's butt in the ground behind the back foot, angled up to the lower right; then held.
- **Sheet D.** Row 1, an overhand throw: right fist at the shoulder, the left arm out aiming, drawn far back, the arm
  coming over, the release with the arm straight, follow through, empty-handed. Row 2, a side throw: the right fist low at
  the side, drawn back across the body, whipped round flat, released to the lower right. Row 3, a whirl and release: the
  right fist up beside the head, circling twice, then flung out to the lower right. Row 4, spanning a crossbow: bent
  forward with the right foot forward as if in a stirrup, both fists pulling up from the ground to the belt, straightening,
  then the hands raised to the shoulder. Row 5, a high volley: the left fist raised high to the lower right at 45 degrees as
  if holding a bow, the right hand drawn back to the ear, held, loosed, lowered.
- **Sheet E.** Row 1, a downward stab: the right fist held point-down at the chest, raised above the head while the left
  hand reaches forward to seize, driven down low, wrenched back. Row 2, a rising cut: the right fist dropped low behind the
  hip, swept up and forward from below, carried up over the left shoulder. Row 3, a grapple and throw: the left hand reaching
  out at collar height, seizing, the front foot stepping behind an unseen leg, the hips turning, both arms flung down and
  across. Row 4, a kick: the right knee raised high, the leg driven out to the lower right at knee height, the arms out for
  balance, back. Row 5, a whirl and strike: the right fist swinging something round beside the body, overhead, then brought
  over and down far forward.
- **Sheet F.** Row 1, a war cry: head thrown back, chest out, the right fist raised high, mouth wide, held. Row 2, a horn:
  both hands raising a horn to the mouth, head back, cheeks full, held. Row 3, kneeling to tend: down on one knee, hands busy
  low in front, standing again. Row 4, a sidestep: the weight shifted, the right foot swung back and round, the body turned
  side-on and low, then back to the ready stance. Row 5,
  rapid shooting: the bow raised, three draws and releases in quick succession, lowered.

For the edits, the existing rule holds: worn layers in every frame; weapons and shields only in the rows that use them (the
lists above say which); never in the knocked down and death rows' fallen frames.
