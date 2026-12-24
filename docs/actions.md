# Actions: what weapons and shields let a fighter do

The owner's idea of 2026-12-10, written down as a **draft**; the owner settled its main questions on 2026-12-10 (see *Decided*). It changes where battle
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

With actions, the plain attack becomes the weapon's first action, picked on the bar like the others, and every button comes from the gear in hand.

## The rules *(draft)*

- **An action** is defined once (`GameData.ACTIONS`): name, AP, what it is (an attack, a stance or a move), its
  changes to the plain attack (to hit, damage, armor ignored, range) and its own effect (a push, hitting every
  enemy around, a stance until the next turn). Icons come with the painted art.
- **Each weapon family has its usual actions** (`FAMILY_ACTIONS`), and an item may replace or add to them
  (`"actions"` on the item). The player picks an action, then its target (see *Decided*).
- **The bottom bar** shows the actions of the right hand, then the left hand, then (later) the accessory, then
  the few that still come from skills (War Cry). Keys 1, 2... in that order. A weapon swap changes them.
- **Stances** (Parry, Shield Wall, Spearwall) last until the fighter's next turn; only one at a time.
- **Cooldowns**: some actions wait a number of turns before they can be used again; the strongest, once per battle.
- **Everyone can use what they hold.** An action needs no skill: a farmer with a bow can take an aimed shot. Skills
  make actions better (cheaper, surer, stronger) and a few rare skills open an action a weapon does not have.
- **Beasts** get actions too, from their natural weapon (a wolf's *Bite* and *Hamstring*, a spider's *Web*...),
  later.

## A first list *(draft; numbers to tune)*

| Group | Weapons | Actions (the first is the plain attack) |
|---|---|---|
| Swords | sword, broadsword, rusted sword | **Slash**; **Parry** (stance: +20 Defense against blows until the next turn) |
| Greatswords | greatsword | **Slash**; **Overhead cut** (+50% damage, −15% to hit, +1 AP) |
| Spears | spear, goblin spear, barrow spear | **Thrust** (reach 1, two-handed 2: the owner, 2026-12-24); **Spearwall** (stance: a free attack on anyone who steps into reach) |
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

## Decided with the owner (2026-12-10)

- **The player picks the action first, then the target.** A click on an enemy does nothing until an action is
  picked on the bar (or with its key). So the first action is no longer a "main attack" on a click: it is only
  first on the bar. What step 7b built around the click (a click on a far enemy moves next to it and strikes;
  `Tab` and `Enter`; the hover's hit chance and path) works once an action is picked: a picked attack stays
  picked, so attacking again is one click, and the hover shows that action's chance. To be shaped in 17a.
- **Everything on a weapon is open to whoever holds it.** No skill gates an action; skills make actions better,
  and a few rare skills open an action a weapon lacks.
- **Cooldowns:** actions cost AP; some have a cooldown in turns (most of the special ones), and the strongest can
  be used once per battle.
- **Order:** step 15a (the mood) comes first; step 17 after it.

- **A weapon in the left hand**: not as a rule; only a character skill can allow it (a dual-wielding skill, for
  step 18). The left hand stays for shields until then.
- **The cooldowns' lengths** are set by balancing (17e), not in advance; 17b gives each a first guess.

## Built in 17a (2026-12-10)

- `GameData.ACTIONS` (name, label, kind, AP, hit, reach, cooldown, once), `FAMILY_ACTIONS`, `SHIELD_ACTIONS`, an
  item's own `"actions"`, `Combatant.action_ids()` (the right hand's, the shield's, then the skills': War Cry).
- **How picking works:** a key or button picks an attack; it stays picked for that fighter, from one turn to the
  next, until another is picked or it is taken back (its key again, `Esc`, a right click). A click on an enemy, or
  `Enter` on the one `Tab` chose, then uses it; with nothing picked a click only says to pick one. The weapon's own
  blow walks to an enemy out of reach first (step 7b's move and strike); the other attacks strike from where the
  fighter stands. Stances, shouts and the Roundhouse need no target: they happen at once. Red tiles show who the
  picked attack strikes from here (nothing picked: the blow's).
- The plain blows are named by family (Slash, Thrust, Chop, Bash, Stab, Shoot; beasts Bite), their buttons
  showing the weapon until the painted icons (17f).
- For now the common shields keep the Shield bash (the buckler, which takes it, comes in 17c; the Shove in 17b),
  the crossbow has only its shot (Point blank in 17b), and the Roundhouse is on the war axe (the woodcutter's
  axe joins it in 17c). One-handed axes lost the Wide swing they had with the skill.
- Cooldowns and once-a-battle are in the model (War Cry is once a battle through it); no action has a cooldown
  yet: 17b gives the first guesses.
- The Techniques branch is gone; a save that had one of its skills gives the point back on loading (no new save
  version: the retired ids themselves say it, `GameData.RETIRED_SKILLS`).

## Built in 17b (2026-12-10)

- The first list, as the table above, with these choices: the plain blows keep their family's name, the war
  axe's is the Downward strike; **Hook shield** is a blow (at −10%) that ignores the shield and, on a hit, leaves
  it hooked aside for everyone until the target's next turn; **Sweep** and **Shield shove** do no damage; Daze
  costs 2 AP, Sweep 3, taken off the start of the next turn; **Point blank** only at exactly 2 tiles (+20%);
  **Find the gap** is half damage with no armor; **Overhead cut** ×1.5 damage, −15%, +1 AP.
- **The flail keeps its shield-splitting chain** and gets the maces' Daze rather than *Over the top* (which would
  only repeat what its blow already does); **Brace** and the tower shield wait for later.
- **Shield bash leaves the common shields** (they have Shield Wall and the Shove); it comes back with the buckler
  in 17c.
- **Cooldowns, first guesses** (17e balances them): 2 turns for Overhead cut, Hook shield, Find the gap, Point
  blank, Shield shove and the Roundhouse; 3 for Daze and Sweep; none for the stances and the Aimed shot.
- Stances: one at a time; a Spearwall strikes each enemy once, when it steps into reach (the path's preview counts
  it, like a zone of control).
- Every weapon's and shield's summary lists its actions (market, Company screen, sheet). With five buttons (a
  sword, a shield and the War Cry) the bar drops the keys from its labels and shows only the pictures it has.

## Built in 17c (2026-12-10)

- The **buckler** (+5/+5, weight 2, 50 gold): the Shield bash, no wall; drawn in code. Raider chiefs carry one.
- The **woodcutter's axe** (two-handed, 13-20, 5 AP, −5, 60 gold): Downward strike and Roundhouse. Woodcutters
  start with it; raiders may carry it. Its picture borrows the bearded axe's in iron until it has its own.

## Balanced in 17e (2026-12-11)

- `tools/balance_runs.ps1` plays the standalone battle with the AI on both sides, every faction and strength, with
  the actions and with `--plain-ai`. The actions, used by both sides, change how a battle plays, not who wins it
  (65-66 of 108 either way).
- **The Aimed shot waits 2 turns**: without it every archer aimed every shot (with 9-10 AP the 2 extra AP were
  free). The AI no longer spends its last AP on a Shield shove when it can take a stance instead.
- The other waits stay as 17b guessed; the rare weapons' actions were too rare in these battles to judge.

## The third actions, built in 18b (2026-12-12)

- One per weapon type (`GameData.THIRD_ACTIONS`), for every weapon of it, also those with their own list, **opened only by
  the skill at tier 6 of its branch** (the same id). So the rule of 2026-12-10, *everything on a weapon is open to whoever
  holds it*, stands for the first two actions; the third is the few rare skills it left room for.
- Names of our own (`docs/identity.md`, 22d): the drafts' Riposte is **Answering steel**, Pinning thrust **Stake down**,
  Shield splitter **Make kindling**, Skull-cracker **Break their nerve**, Coup de grâce **Last kindness** (there is already
  a Mercy stroke); Rain of arrows and Bolt through stay.
- What they do, their costs and waits are in the README's table of actions; all first guesses for 18h.
- New in the model: the kind `"area"` (a tile is picked), `"over_heads"`, `"through"`, `"mercy"`, and the hits `"root"`,
  `"splinter"` and `"nerve"`; a skill betters one action through its `"acts"` (`Combatant.act_mod`).

## Open questions

1. Which accessories get actions, and when?