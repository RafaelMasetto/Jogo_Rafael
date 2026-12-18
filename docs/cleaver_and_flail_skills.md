# Cleavers and flails: types and skill branches of their own (step 33b, a draft)

The owner, 2026-12-18: the cleaver and the flail are weapon types of their own, each with its own path through the five
grades (`docs/todo.md`, step 33) and **its own skill branch**. Today a cleaver is an axe (`"family": "axe"`, the Axes
branch) and a flail a blunt weapon (`"family": "mace"`, Maces and hammers). This draft is for the owner to go through:
names, numbers and the open questions at the end. All numbers are first guesses, for 33h's balance runs.

## What each type is

| | Cleaver | Flail |
|---|---|---|
| The idea | the butcher's and the peasant's blade: a broad, heavy, single edge that **opens big wounds** in cloth and flesh and does little against mail | a head on a chain or a strap that **swings around shields** and parries; hard to control, slow to recover from a miss |
| History | the falchion's peasant cousin; the falchion and the messer the soldier's and the burgher's; the billhook, bill, voulge and glaive a cleaver's blade on a pole (`docs/arms_and_armor.md`, 4.3 and the polearms) | the kisten of the steppe (a weight on a strap) and the ball-and-chain; the two-handed military flail of peasants and Hussite wagoners (4.10) |
| Damage kind | cuts (bleeding injuries) | crushes |
| Through armor (`WEAPON_ARMOR`) | 0.15 through, 1.1 against armor (the axe 1.3: a cleaver bites worse into mail) | 0.30 through, 1.3 (as the blunt weapons) |
| Durability (`WEAPON_DURABILITY`) | 45 | 55 (the chain) |
| A plain blow's fatigue (`FAMILY_BLOW_FATIGUE`) | 11 (the axe 13: lighter) | 14 (heaviest of all: the swing never stops) |
| Every weapon of the type | | **ignores shields** (as the flail does now) |
| Two-handed ones | the pole cleavers (billhook to glaive) **reach 2 tiles**, as spears do; the orcs' great cleavers reach 1 | the threshing flail to the knight's flail: big damage, worse to hit |

**Who moves:** the cleaver, the orcs' four cleavers and four great cleavers, and the goblins' four pole-cleavers (spears
today) become cleavers; the flail becomes a flail. The goblin sickle stays a dagger.

## Their actions

The plain blow first, then the type's own action, as for every type (`FAMILY_ACTIONS`). The third action comes with the
branch's tier 6 skill (`THIRD_ACTIONS`).

| | Plain blow | Own action | Third action (tier 6) |
|---|---|---|---|
| Cleaver | **Chop** (as the axe's; it plays the chop clip already painted) | **Open the wound** (new): the weapon's blow, 1 AP more; on a hit against light or no body armor the wound **bleeds** (the wolves' Tearing jaws rule: 3 Health at the start of each of the target's next two turns, more for each new wound, never the last one; Bind the wound stops it, the undead do not bleed); against medium or heavy armor it is a plain chop. Waits 1 turn. Plays the chop clip. | **Hack away** (new): two chops in one action for the blow's AP and 2 more, each at -10 to hit, the second at the same target or another next to them if the first one fell. Waits 2 turns. Plays the chop clip twice. |
| Flail | **Bash** (its painted clip: the ball whipped down over the shield's rim) | **Ring the helm** (as now: on a hit the target loses AP on its next turn; its painted clip) | **Whirl** (new, a stance, from `docs/arms_and_armor.md` 5.3): until their next turn, the first enemy to step next to them draws a free Bash; costs 4 AP, waits 2 turns. Plays the flail's idle while it holds. |

The cleaver loses Hook shield (a cleaver has no beard to hook with) and Make kindling goes with the Axes branch; the
flail keeps both its actions and loses Break their nerve with the Maces branch.

## The Cleavers branch

Eight tiers in the rhythm every weapon branch keeps: the plain blow surer, less fatigue, the own action better, every
blow surer, the own action better again, the third action, the plain blow stronger, a mastery.

| Tier (level) | Name | What it does |
|---|---|---|
| 1 (2) | **Butcher's hand** | +5 to hit with the Chop. |
| 2 (3) | **Swing from the shoulder** | Every attack with a cleaver costs 2 fatigue less. |
| 3 (4) | **Find the meat** | Open the wound costs 1 AP less and hits 5% more often. |
| 4 (5) | **Steady chopping** | +5 to hit with every cleaver attack. |
| 5 (6) | **Let it run** | Open the wound bleeds through medium armor too, and can be used every turn. |
| 6 (7) | **Hack away** | Opens the Hack away action with any cleaver (above). |
| 7 (9) | **Heavy spine** | +3 damage with the Chop, +3 more against light or no body armor. |
| 8 (11) | **The butcher's block** | Their cleaver does a quarter more damage to anyone who is bleeding. Hack away waits 1 turn less. |

## The Flails branch

| Tier (level) | Name | What it does |
|---|---|---|
| 1 (2) | **Flail drills** | +5 to hit with the Bash. |
| 2 (3) | **Keep it moving** | Every attack with a flail costs 3 fatigue less. |
| 3 (4) | **Short chain** | Ring the helm costs 1 AP less. |
| 4 (5) | **Feel the swing** | +5 to hit with every flail attack. |
| 5 (6) | **Wrap the weapon** | A hit with Ring the helm also wraps the target's weapon: its next attack is 15% less likely to hit. Ring the helm waits 1 turn less. |
| 6 (7) | **Whirl** | Opens the Whirl action with any flail (above). |
| 7 (9) | **Iron head** | +3 damage with the Bash. |
| 8 (11) | **Never still** | After any attack with a flail they keep whirling: the first enemy to step next to them before their next turn draws a free Bash, as in Whirl, without taking the stance. A miss with a flail costs no extra fatigue. |

## What else changes

- **The other branches:** the Axes branch's hint drops "or a cleaver", Maces and hammers' drops "or flail".
- **Saves:** the tree is reworked, so `SKILL_TREE_VERSION` goes up: every company member gets every skill point back and
  draws a new pool (`Combatant.reset_skills`, as at every rework so far), so someone who had put points in Axes for their
  cleaver can put them in Cleavers. The two new branches join the basic branches a recruit's pool draws from; the
  backgrounds that start with a cleaver (the farmer sometimes, the vineyard hand) suggest Cleavers, and none starts with
  a flail yet (the threshing flail comes with 33c; the farmer could carry it then).
- **Enemies:** the kits learn by their weapon's type as now, so an orc with a cleaver learns Cleavers.
- **Animations:** nothing new to paint for the actions themselves (the chop, the flail's bash and Ring the helm are
  painted; Hack away plays the chop twice, Whirl the idle); a Whirl clip could come later.
- **Art:** 16 skill icons and 3 action icons (Open the wound, Hack away, Whirl), Gemini prompts in
  `art_source/gemini/` for the owner to paint, drawn in code until then.
- **Tooltips and words:** every skill, action and the two types in Portuguese; the battle's tooltips say what bleeding is
  (the glossary has it from the wolves).

## Open questions for the owner

1. **Open the wound against armor:** bleeding only through light or no armor (the draft), or against everyone at a
   smaller amount?
2. **Pole cleavers' reach:** the billhook to the glaive reach 2 tiles like spears (the draft), or 1 like the other
   cleavers?
3. **The goblin pole-cleaver:** move it to the cleavers (the draft) or leave it a spear?
4. **Whirl's free blows:** the first enemy who steps in (the draft), or every one?
5. Any names to change.
