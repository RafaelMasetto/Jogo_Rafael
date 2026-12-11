# Fatigue and injuries

The owner's idea of 2026-12-10 (a fatigue system like the genre's, and an injury system), brainstormed and its main
questions settled the same day (see *Decided*). Steps 19 (fatigue) and 20 (injuries) of `docs/todo.md` build it.
Numbers marked *draft* are starting points to tune in play.

## Decided with the owner (2026-12-10)

- **Actions cost fatigue**, besides AP: every step, attack and ability.
- **Every piece of gear except the accessories has a fatigue penalty**: weapons and shields too, not only armor.
- **Endurance, a new (eighth) stat**, sets a fighter's fatigue pool before gear lowers it; rolled by background and
  raised on level-ups like the others.
- **Gear weight no longer lowers Initiative.** The gear's penalty lowers the fatigue pool only; Initiative drops with
  the fatigue built up this battle, so a fresh man in plate still acts on time and a winded one acts late.
- **Fatigue resets every battle.** Tiredness on the map (forced marches, the Alp of the Heartlands) can come later
  through events or the mood, not through this.
- **Injuries**: all four parts: **during battle** (a heavy blow can injure on the spot, its kind set by the weapon),
  **lasting injuries** (rare scars for good), a **surgeon** in towns and cities, and **head hits** (a share of
  blows land on the head, where only the helmet counts).

## How it works today (what changes)

- `weight` sits on armor, helmets, shields, legs and feet (0 to 12), and only lowers Initiative. Weapons have none.
  *Broad back* (heavy armor, tier 1) halves the Initiative lost to it.
- 9 AP a turn; a step costs 2 AP, an attack its weapon's AP. Step 17 (actions from the gear) gives every weapon
  and shield its own actions with AP costs and cooldowns (`docs/actions.md`).
- Every armor piece's armor adds up into one number taken off every blow.
- Injuries (`GameData.INJURIES`): five kinds, a flat stat penalty for 3-8 days, only for a fighter who falls and is
  rescued alive (50% in a victory, 25% in a retreat). Camping and the inn heal twice as fast.

## Fatigue *(draft)*

### The pool

- **Endurance**: a new stat, rolled like the others (about 85-110 for the free peoples), with background weights
  (woodcutter, blacksmith, raider, pit fighter high; beggar, monk, thief low) and race bonuses (dwarves high,
  elves a little low, the winged low, centaurs high). It is in the level-up's pick-3 roll like the others.
- **Max fatigue = Endurance − the gear's fatigue penalties** (never below a floor, say 30).
- Kits roll it in ranges like their other stats (13a). **The undead never tire** (no fatigue at all); beasts have
  high pools and cheap attacks.

### The gear's fatigue penalty

Today's `weight` becomes `fatigue` and every hand item gets one. *Draft* values:

| Gear | Penalty |
|---|---|
| Gambeson, hood, basic trousers and boots | 0-2 |
| Leather cuirass | 6 |
| Chainmail | 12 |
| Plate cuirass | 22 |
| Iron helmet / closed helmet | 3 / 6 |
| Leather leggings / mail chausses / hobnailed boots | 2 / 8 / 3 |
| Dagger, knife | 2 |
| Sword, hand axe, club, spear, shortbow | 4-5 |
| Mace, war hammer, flail, crossbow | 6-8 |
| Two-handed weapons | 10-14 |
| Wooden shield / reinforced shield | 6 / 12 |
| Accessories | none, ever |

### What it costs

- **A step**: 2 AP and **4 fatigue** a tile (centaurs' free tiles and flight cost fatigue too: they are not free of
  effort, only of AP).
- **An attack or action**: its own fatigue cost beside its AP, in the same table as step 17's actions
  (`GameData.ACTIONS`): a dagger stab 5, a sword cut 8, an axe or mace blow 10, a two-handed swing 15, a heavy
  special (Overhead cut, Wide swing) 20-25, a shot 6, Aimed shot 10; Shield Wall 10, War Cry 15.
- **Can't afford it, can't do it**: an action that would take fatigue past the maximum is greyed out, with the reason
  in its tooltip ("Too tired: 18 fatigue needed, 9 left").

### Getting it back

- **+15 at the start of each of your turns** (a skill can raise it).
- **Catch breath**: a new action open to everyone. It ends the turn and recovers 15 more (so 30 in all by the next
  turn). Not next to an enemy? Or it can be used anywhere at the risk of the free attacks around: to settle in 19c.
- Fatigue resets to 0 when the battle ends.

### What it does

- **Initiative = Initiative − the fatigue built up** (or half of it: to tune), in the turn order of the next round.
  Today's gear weight leaves Initiative.
- **Exhausted** (fatigue at its maximum): the fighter can only Catch breath or step back one tile; shown on the
  figure and the sheet.
- On the screen: a thin **fatigue bar** under the health and armor bars (filled as fatigue builds up), the numbers
  on the unit sheet ("Fatigue 34 / 78"), the cost of each action on its button's tooltip, and the hover's path
  showing the fatigue a move costs.

### Skills that come with it

- **Broad back** (heavy armor) changes from "gear weight takes half the Initiative" to "body armor's fatigue penalty
  halved".
- Natural new skills: +X fatigue recovered a turn; steps cost less fatigue (footwork); a weapon family's attacks
  cost less fatigue; Second wind once per battle (recovers half the pool). Step 18 (the skill trees again) is where
  most of them land.

### The AI

The enemies plan with it too: a tired enemy prefers cheaper actions, catches its breath out of reach, and the
weapons' heavy specials are kept for a good target. Without this the AI stalls with nothing it can afford.

## Injuries *(draft)*

### Where a blow lands (head hits)

- **A share of hits land on the head**: 20% of melee hits, 15% of shots (draft); some actions raise it (an Overhead
  cut aims high) and a skill can too.
- **A head hit** is taken off by the **helmet's** armor only and does **+25% damage**; a body hit by the body armor
  with the legs and feet. So armor stops being one summed number: the sheet shows **Head** and **Body** armor.
- The log and the floating words say "Head!" on a head hit.

### Weapons' damage kinds

Each weapon gets a `kind`: **cut** (swords, axes, cleavers, sickles), **pierce** (spears, daggers, arrows and bolts)
or **blunt** (clubs, maces, hammers, flails, shield bashes). Fangs and claws are cut or pierce. The kind picks the
injuries a blow can cause, and later can meet armor differently (blunt against plate: a later balance question).

### Injuries during battle

- A blow that takes **25% or more of the target's full Health** can injure on the spot: a chance of about 25% at
  25%, rising to about 75% at 50% or more (draft). The undead and the cargo wagon are never injured this way;
  beasts only by the heaviest blows.
- **The injury depends on the kind and the part hit**, for example:

| | Head | Body |
|---|---|---|
| **Cut** | Cut brow (−Aim), cut scalp | Slashed arm (−Attack), cut leg (−Initiative, steps cost more fatigue) |
| **Pierce** | Pierced cheek | Pierced side (−Endurance), arrow in the shoulder (−Aim) |
| **Blunt** | Concussion (−Defense, −Initiative), swollen eye (−Aim) | Cracked ribs (−Endurance), bruised arm (−Attack) |

- It weighs at once, for the rest of the battle, with a floating word and a log line; a **new injury tests Resolve**
  like a heavy blow does.
- After the battle it heals like today's injuries (a few days each); a fighter can carry several, of different
  kinds (two of the same kind add up, or the worse wins: to settle in 20b).

### Lasting injuries

- **Rare, and for good**: a lost eye (−Aim, −Ranged Defense), a maimed hand (−Attack), a bad knee (−Initiative,
  −Endurance), a ruined lung (−Endurance), a broken nose (only a look and a small −Resolve?). Draft numbers.
- **Where they come from**: mostly a fighter who **falls and is rescued alive**: about 1 in 4 of them carry a lasting
  injury instead of a passing one; and very rarely a blow that takes 50% or more of full Health.
- They show on the sheet in their own colour, never heal, lower a recruit's price in the tavern (one of the step
  15 ideas: scarred veterans for hire), and give a reason to retire someone. The mood (15a) can drop when one
  happens.

### The surgeon

- **Towns and cities** (not villages; castles maybe, for their house's friends) have a **surgeon** in the settlement
  window, below the inn: pay gold to halve what is left of an injury's days, or to heal a fresh one at once (dear).
- Price by days left and the injury's weight (draft: 15 gold a day saved). A lasting injury can't be healed.

### Ties to the rest

- **Events** (step 15) already injure and heal: they use the same injuries, and a lasting one can come from an event
  gone wrong.
- **Mood**: a lasting injury lowers it; healing at the surgeon raises it a little.
- **Retreat and death** stay as today, with the lasting injuries added to the rescued.

## Save

One new save version when 19a lands (Endurance on every fighter: old saves roll it from their background), and the
lasting injuries in 20c (a list on each fighter: old saves have none). The fatigue in battle is never saved (battles
are not saved mid-fight).

## Order

- **Step 19 (fatigue)** after step 17: fatigue costs live in step 17's actions table, and the AI work overlaps.
  19a and 19b (Endurance, the gear's penalty) could come before 17 if wanted.
- **Step 20 (injuries)** does not wait for 17 or 19; head hits (20a) change how armor is shown, so they come first in
  it.

## Open questions

1. Catch breath next to an enemy: allowed (with the risk of free attacks), or only out of reach?
2. Initiative minus all of the fatigue built up, or half?
3. Two injuries of the same kind: add up, or the worse wins?
4. Does blunt damage do better against plate (and cut worse), now that weapons have kinds?
5. The surgeon in castles too, and for whom?
