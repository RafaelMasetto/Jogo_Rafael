# Actions: what weapons and shields let a fighter do

The owner's idea of 2026-12-10, written down as a **draft** to settle before any code. It changes where battle
abilities come from: from the gear in a fighter's hands, not from the skill tree. The step that builds it is
step 17 of `docs/todo.md`. Numbers marked *draft* are starting points to tune in play.

## The idea

Every weapon and shield (and later some accessories) comes with its own **actions**. A sword gives *Slash* and
*Parry*; a common shield gives *Shield Shove* and *Shield Wall*; a buckler gives *Shield Bash* but no wall; a
woodcutter's axe (two-handed) gives *Downward Strike* and *Roundhouse*. Weapons of one group usually share their
actions, but a weapon of that group may have a different one or one more, so picking a weapon is picking a way to
fight, and the market and the loot become a matter of play style, not only of bigger numbers.

## How it works today (what changes)

- A weapon has **one attack**: its AP, damage, range, pierce (`GameData.WEAPONS`). Clicking an enemy uses it.
- The ability buttons at the bottom (keys 1, 2...) come from two places: any shield gives **Shield Wall**; skills
  give **War Cry** and the three techniques of 12f (**Aimed shot**, **Shield bash**, **Wide swing**), each also
  needing its gear (`Battle.abilities_for`).
- Skills are mostly passive bonuses tied to a weapon family (`SKILL_BRANCHES` "when": +5 to hit with swords...).

With actions, the attack itself becomes the weapon's first action, and every button comes from the gear in hand.

## The rules *(draft)*

- **An action** is defined once (`GameData.ACTIONS`): name, AP, what it is (an attack, a stance or a move), its
  changes to the plain attack (to hit, damage, armor ignored, range) and its own effect (a push, hitting every
  enemy around, a stance until the next turn). Icons come with the painted art.
- **Each weapon family has its usual actions** (`FAMILY_ACTIONS`), and an item may replace or add to them
  (`"actions"` on the item). The first action is the **main attack**: what a click on an enemy does, as today, so
  the one-click attack of step 7b stays.
- **The bottom bar** shows the actions of the right hand, then the left hand, then (later) the accessory, then
  the few that still come from skills (War Cry). Keys 1, 2... in that order. A weapon swap changes them.
- **Stances** (Parry, Shield Wall, Spearwall) last until the fighter's next turn; only one at a time.
- **Everyone can use what they hold.** An action needs no skill: a farmer with a bow can take an aimed shot. Skills
  make actions better (cheaper, surer, stronger) and a few rare skills open an action a weapon does not have.
- **Beasts** get actions too, from their natural weapon (a wolf's *Bite* and *Hamstring*, a spider's *Web*...),
  later.

## A first list *(draft; numbers to tune)*

| Group | Weapons | Actions (the first is the main attack) |
|---|---|---|
| Swords | sword, broadsword, rusted sword | **Slash**; **Parry** (stance: +20 Defense against blows until the next turn) |
| Greatswords | greatsword | **Slash**; **Overhead cut** (+50% damage, −15% to hit, +1 AP) |
| Spears | spear, goblin spear, barrow spear | **Thrust** (reach 2); **Spearwall** (stance: a free attack on anyone who steps into reach) |
| War spears | war spear | **Thrust**; **Spearwall**; **Sweep** (knocks an enemy next to them off balance: −AP next turn) |
| Axes | axe, cleaver, orc axes, bearded axe | **Chop**; **Hook shield** (the target's shield counts for nothing until its next turn) |
| Two-handed axes | woodcutter's axe (new), war axe | **Downward Strike** (heavy, slow); **Roundhouse** (every enemy around, at −10% to hit: today's Wide swing) |
| Maces | club, hammer, spiked club, flanged mace | **Bash**; **Daze** (a hit costs the target 2 AP on its next turn) |
| Flails | flail | **Bash**; **Over the top** (ignores the shield) |
| Daggers | dagger, shiv, sickle | **Stab** (cheap); **Find the gap** (low damage, ignores all armor) |
| Bows | bow, longbow, horn bow, goblin bow | **Shoot**; **Aimed shot** (+20% to hit, +2 AP: today's technique) |
| Crossbows | crossbow | **Shoot** (pierces); **Point blank** (+hit at 2 tiles) |
| Common shields | wooden shield, reinforced shield | **Shield Wall** (today's); **Shield Shove** (pushes an enemy one tile, no damage) |
| Buckler (new) | buckler | **Shield Bash** (today's technique: 2-5 damage whatever the armor, and a push); no wall |
| Tower shield (new, later) | — | **Shield Wall** (stronger); **Brace** (cannot be pushed, +armor) |
| Accessories (later) | a war horn | **Rally** (like War Cry) |

New items for the list: the **buckler** and the **woodcutter's axe** (cheap, two-handed, in villages); the tower
shield later. Each needs art, made as the art rules say.

## What it does to the rest

- **The techniques of 12f move to the gear.** Aimed shot goes to bows, Shield bash to the buckler, Wide swing
  becomes the two-handed axe's Roundhouse. The *Techniques* skill branch goes. Old saves: whoever learned one
  gets the skill point back (a new save version).
- **The skill trees need a second look** (the owner's words): the weapon branches' passive bonuses (+5 to hit with
  swords) turn into skills that **improve actions** (Parry lasts against arrows too, Roundhouse costs 1 AP less,
  Aimed shot +10% more), plus a few rare skills that **open an action** on a weapon that lacks it. Done as its own
  step after the actions, with `docs/characters.md` brought up to date.
- **Step 13c (the AI uses the techniques) becomes the AI using actions**: every action scored like an attack, the
  stances when they pay off. It moves into this step, and 13d (balance) after it.
- **Enemies (13b)** stop learning techniques; their weapons give the actions. The kits' weapon lists then decide
  how a warband fights (axemen who hook shields, a chief with a buckler).
- **Skill icons (14a)**: the branch icons stay useful; the technique icons become action icons, and every action
  needs one (about 25 to start), painted the same way.
- **The tooltips, the F1 key list, the Company screen** (each item's actions in its tooltip and the market's), the
  README and the tests.

## Open questions

1. Is the first action always the main attack on a click, or does the player pick the action first, then the
   target? (Draft: the first action on a click; the others from the bar or keys.)
2. Do skills ever **gate** an action (a sword's Riposte only for those who trained it), or is everything on a weapon
   open to whoever holds it? (Draft: open to all; skills only improve, and a few open extra ones.)
3. Two weapons, or a weapon in the left hand (a dagger as an off-hand)? (Draft: not now.)
4. Do actions have a **cooldown** (once per battle, once every two turns), or only AP? (Draft: only AP, except a few
   strong ones, once per battle.)
5. Which accessories get actions, and when?
6. Before or after step 15a (the mood), which the owner set to start once step 13 is finished?
