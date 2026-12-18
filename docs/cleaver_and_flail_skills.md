# Armor that holds, and the cleavers, flails and polearms (step 33b, a draft)

The owner, 2026-12-18: the cleaver and the flail are weapon types of their own, each with its own path through the five
grades (`docs/todo.md`, step 33) and **its own skill branch**. Today a cleaver is an axe (`"family": "axe"`, the Axes
branch) and a flail a blunt weapon (`"family": "mace"`, Maces and hammers). Going through the first draft, the owner
asked for two things more: **armor that really keeps blows off the flesh** until it is worn down (part 1, first, since
the cleaver's wounds hang on it), and a word on where glaives and bills belong (part 2: **polearms**, a type of their
own). This draft is for the owner: names, numbers and the open questions at the end. All numbers are first guesses, for
33h's balance runs.

Parts: **33b-1** armor that holds; **33b-2** the cleaver, the flail and the polearm as types with their branches.

## Part 1 (33b-1): armor that holds

### What is wrong today

While a piece has armor points, a fixed share of every blow goes straight to Health (`WEAPON_ARMOR`'s "through": the axe
and the bow 15%, the sword 20%, the spear 25%, the blunt weapons 30%, the crossbow 35%, the dagger 40%; each point of
pierce 5% more), from the first blow of the battle; only the rest wears the armor (`Battle.armor_split`). So a man in whole
plate bleeds from the first sword cut, and armor is a second health bar more than a wall.

### The owner's rule

Whole armor turns blows aside: a weapon finds flesh only once the armor is worn down, and the more worn, the more gets
through. In the owner's words: intact (100% to 75%) it ignores any weapon's penetration below about 60%; damaged (75% to
50%) it protects less and weapons find the gaps more easily; and so on.

### The draft

The armor's **condition** is the layer's points now against its points whole (the body's layer or the head's, whichever
the blow meets; whole means the pieces' full points, so armor left unmended from an earlier fight starts worn). Each
condition has a **seal**, taken off the weapon's penetration (its through share, pierce included):

| Condition | Points left | Seal | A sword (20%) | A mace (30%) | A dagger (40%) | A rondel dagger or arbalest (50%) |
|---|---|---|---|---|---|---|
| **Whole** | 75% to 100% | 60% | nothing to Health | nothing | nothing | nothing |
| **Worn** | 50% to 75% | 40% | nothing | nothing | nothing | 10% |
| **Battered** | 25% to 50% | 20% | nothing | 10% | 20% | 30% |
| **Broken** | under 25% | none | 20% | 30% | 40% | 50% |
| **Gone** | 0 | | all of it | all | all | all |

What gets through is the penetration **less the seal** (never below nothing), not all-or-nothing: a weapon just past the
seal leaks a little. Everything that does not get through wears the armor, as now (times the weapon's "vs_armor"), and a
blow that wears more than the armor has left breaks it and lands the rest on Health whole, as now. So:

- a fighter in whole plate takes **no Health** from ordinary blows until their armor is down to three quarters, and
  little until it is half gone: the heavy and medium armored can take punishment, as the owner asks;
- light armor still protects badly: a gambeson has 6 points, so a 15-point blow breaks it at once and most of the blow
  lands (the overflow rule, unchanged); with no armor, every blow lands whole;
- the weapons made against armor matter more: the blunt weapons wear it fastest (their vs_armor 1.3, Dent the plate), the
  dagger's Find the gap still ignores it (as now), and pierce counts once the armor is worn;
- armor left unmended between fights starts worn, so tools, the road's mending and the smith matter more.

Also: the seals are the same for every kind of armor (the points already make plate last longer than leather); the
helmet's layer works the same way for head hits. The battle's tooltips and the side panel name the armor's condition
(*Whole*, *Worn*, *Battered*, *Broken*) and say what it lets through; the strike plan's Health and armor numbers already
come from `armor_split`, so they follow by themselves. It changes every fight, so balance runs of every people (33h) and a
look in play; enemies in armor (orcs, the undead, deserters, robber barons) get tougher, beasts (no armor) do not change.

## Part 2 (33b-2): cleavers, flails and polearms

### Polearms, a type of their own

The owner's question: if glaives and billhooks are pole cleavers, are they a type of their own, or polearms, or are
polearms another kind of weapon? **The draft: polearms are a type of their own**: a blade on a long haft, two-handed,
reaching 2 tiles, that **cuts and hooks** (where a spear thrusts). History groups them so (`docs/arms_and_armor.md`, the
polearms: the bill, the glaive, the voulge, the guisarme, the halberd); the spear stays the thrusting weapon. So:

- **Cleavers** are close weapons only: one-handed (cleaver, chopper, falchion, grand messer) and **two-handed, at arm's
  reach, like a zweihander** (the owner): the great cleavers, the war knife (*Kriegsmesser*, the two-handed messer). The
  orcs' great cleavers are of this kind.
- **Polearms** take the old "two-handed cleaver" path: billhook, voulge, glaive, halberd, a named one. The goblins'
  pole-cleaver line (spears today) becomes polearms: it is one.
- **Spears** keep thrusting: the two-handed path loses the halberd to the polearms and gets a winged war spear (the
  *ranseur*) in its place.

The paths this changes (step 33's table, names a draft):

| Path | Common | Quality | Professional | Masterwork | Named |
|---|---|---|---|---|---|
| Cleaver, two hands | **Butcher's great cleaver** | **Great cleaver** | **War knife** | **Kriegsmesser** | **new** |
| Polearm (two hands) | **Billhook** | **Voulge** | **Glaive** | **Halberd** | **new** |
| Spear, two hands | **Pitchfork** | War spear | **Ranseur** | Partisan | The Long Answer |

### What each type is

| | Cleaver | Flail | Polearm |
|---|---|---|---|
| The idea | the butcher's and the peasant's blade: a broad, heavy single edge that **opens grievous wounds** in unprotected flesh, little against armor | a head on a chain that **swings around shields** and parries; hard to control | a blade on a pole that **cuts and hooks** from the second rank |
| Damage kind | cuts | crushes | cuts |
| Through, vs armor (`WEAPON_ARMOR`) | 0.15, 1.1 (the axe 1.3: bites worse into mail) | 0.30, 1.3 (as the blunt weapons) | 0.20, 1.2 |
| Durability | 45 | 55 | 50 (+20 two-handed, as every two-handed weapon) |
| A plain blow's fatigue | 11 (the axe 13) | 14 (the heaviest: the swing never stops) | 12 |
| Its mark | **grievous wounds** (below) | every flail **ignores shields** (as now) | **reach 2**, every one two-handed |

**Grievous wounds** (the owner): a cleaver's blow that puts **at least 6 Health into flesh** opens a bleeding wound (the
wolves' Tearing jaws rule: 3 Health at the start of each of the target's next two turns, more for each new wound, at most
9, never the last point; Bind the wound stops it; the undead do not bleed). With part 1, whole armor keeps a cleaver off the
flesh, so it bleeds the lightly armored and the unarmored first, and the armored once their armor gives: what the owner
asks. Every cleaver has it; the branch makes it more.

### Their actions

The plain blow first, then the type's own action (`FAMILY_ACTIONS`); the third comes with the branch's tier 6 skill
(`THIRD_ACTIONS`).

| | Plain blow | Own action | Third action (tier 6) |
|---|---|---|---|
| Cleaver | **Chop** (the chop clip, painted) | **Open the wound** (new): the blow aimed at the gaps, 1 AP more, -10 to hit: it meets the armor as if one condition more worn (Whole as Worn...), and its wound bleeds from **any** Health it puts into flesh. Waits 1 turn. The chop clip. | **Hack away** (new): two chops in one action for the blow's AP and 2 more, each at -10 to hit; the second at the same target, or another next to them if the first fell. Waits 2 turns. The chop clip twice. |
| Flail | **Bash** (its painted clip, over the shield's rim) | **Ring the helm** (as now; its painted clip) | **Whirl** (new, a stance): until their next turn, **every** enemy who steps next to them draws a free Bash, each at -15 to hit (the owner: everyone, at lower accuracy; to try in play). 4 AP, waits 2 turns. The idle while it holds. |
| Polearm | **Strike** (new name, the two-handed spear's thrust clip until its own is painted) | **Pull down** (new, `docs/arms_and_armor.md` 5.2): the hook drags the target one tile toward them (into the tile next to them, if free), off balance (it loses AP on its next turn); waits 2 turns | **Cleave the helm** (new): a heavy overhead blow at the head (a much higher chance of a head hit), 2 AP more; waits 2 turns |

The cleaver loses Hook shield (it has no beard to hook with) and Make kindling goes with the Axes branch; the flail keeps
its two actions and loses Break their nerve with the Maces branch.

### The Cleavers branch

Eight tiers in the rhythm every weapon branch keeps: the plain blow surer, less fatigue, the own action better, every
blow surer, the own action better again, the third action, the plain blow stronger, a mastery.

| Tier (level) | Name | What it does |
|---|---|---|
| 1 (2) | **Butcher's hand** | +5 to hit with the Chop. |
| 2 (3) | **Swing from the shoulder** | Every attack with a cleaver costs 2 fatigue less. |
| 3 (4) | **Find the meat** | Open the wound costs 1 AP less and loses only 5 to hit. |
| 4 (5) | **Steady chopping** | +5 to hit with every cleaver attack. |
| 5 (6) | **Let it run** | Their grievous wounds open from 4 Health into flesh, not 6, and bleed a turn longer. Open the wound can be used every turn. |
| 6 (7) | **Hack away** | Opens the Hack away action with any cleaver (above). |
| 7 (9) | **Heavy spine** | +3 damage with the Chop. |
| 8 (11) | **The butcher's block** | Their cleaver does a quarter more damage to anyone who is bleeding. Hack away waits 1 turn less. |

### The Flails branch

| Tier (level) | Name | What it does |
|---|---|---|
| 1 (2) | **Flail drills** | +5 to hit with the Bash. |
| 2 (3) | **Keep it moving** | Every attack with a flail costs 3 fatigue less. |
| 3 (4) | **Short chain** | Ring the helm costs 1 AP less. |
| 4 (5) | **Feel the swing** | +5 to hit with every flail attack. |
| 5 (6) | **Wrap the weapon** | A hit with Ring the helm also wraps the target's weapon: its next attack is 15% less likely to hit. Ring the helm waits 1 turn less. |
| 6 (7) | **Whirl** | Opens the Whirl action with any flail (above). |
| 7 (9) | **Iron head** | +3 damage with the Bash. |
| 8 (11) | **Never still** | After any attack with a flail they keep whirling until their next turn, as in Whirl, without taking the stance. Whirl's free blows lose only 5 to hit. |

### The Polearms branch

| Tier (level) | Name | What it does |
|---|---|---|
| 1 (2) | **Pole drills** | +5 to hit with the Strike. |
| 2 (3) | **Hands apart** | Every attack with a polearm costs 2 fatigue less. |
| 3 (4) | **Crook of the blade** | Pull down hits 10% more often. |
| 4 (5) | **Second rank** | +5 to hit with every polearm attack. |
| 5 (6) | **Off the horse** | Pull down costs its target 1 AP more and waits 1 turn less. |
| 6 (7) | **Cleave the helm** | Opens the Cleave the helm action with any polearm (above). |
| 7 (9) | **Weight of the head** | +3 damage with the Strike. |
| 8 (11) | **Hedge and hook** | Once a turn, an enemy who steps into the polearm's reach between their turns is pulled down (as Pull down) without an action. Cleave the helm waits 1 turn less. |

### What else changes

- **The other branches:** the Axes branch's hint drops "or a cleaver", Maces and hammers' drops "or flail"; the Spears
  branch keeps the spears and partisans; the two-handed spears' Sweep stays theirs.
- **Saves:** the tree is reworked, so `SKILL_TREE_VERSION` goes up: every company member gets every skill point back and
  draws a new pool (`Combatant.reset_skills`, as at every rework so far). The three new branches join the basic branches a
  recruit's pool draws from; the backgrounds that start with a cleaver (the farmer sometimes, the vineyard hand) suggest
  Cleavers; none starts with a flail or a polearm yet (the threshing flail and the billhook come with 33c: the farmer and
  the drover could carry them then).
- **Enemies:** the kits learn by their weapon's type as now: an orc with a cleaver learns Cleavers, a goblin pole-hand
  Polearms.
- **Animations:** the cleaver's and the flail's actions play clips already painted; the polearm borrows the two-handed
  spear's thrust (and the Sweep's swing for Cleave the helm) until its own sheet (the 12-frame plan has a pole cut and
  hook, `art_source/gemini/figures_12frame_plan.md`).
- **Art:** 24 skill icons and 5 action icons (Open the wound, Hack away, Whirl, Pull down, Cleave the helm), Gemini
  prompts in `art_source/gemini/` for the owner to paint, drawn in code until then.
- **Tooltips and words:** every skill, action, the three types and the armor's conditions in Portuguese; bleeding is in
  the glossary from the wolves; *grievous wound* and the conditions join it.

## The owner's answers (2026-12-18)

1. **Bleeding:** from damage that reaches flesh, at least some amount; and armor must hold first (part 1).
2. **Two-handed cleavers** are close weapons, like a zweihander; pole cleavers are a question of their own (the draft:
   polearms, above).
3. **The goblin pole-cleaver:** no preference (the draft: polearms).
4. **Whirl:** every enemy who steps in, at lower accuracy; to test in play.

## Open questions for the owner

1. **The seals:** 60% / 40% / 20% / none at 75%, 50% and 25%, taken off the penetration (a little leaks past the seal),
   or all-or-nothing (under the seal nothing, over it the whole penetration)?
2. **Polearms** a type of their own with their own branch (the draft), or not?
3. **Grievous wounds** from 6 Health into flesh: right, or more?
4. Any names to change (the new paths' weapons, the skills, the actions).
