# Fatigue, armor that wears down, and injuries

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
- **Armor is a second layer of health**, worn down by the hits (the owner, later the same day): see *Armor that
  wears down*.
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

- **+10 at the start of each of your turns** (a skill can raise it). *Was +15 until step 19e's balance runs*: with
  it, a fighter who struck every turn got it all back and never tired; the blows got dearer the same day (dagger 7,
  bow and crossbow 8, sword and spear 10, axe and mace 13, two-handed 20).
- **Catch breath**: a new action open to everyone. It ends the turn and recovers 15 more (so 30 in all by the next
  turn). **Settled with the owner (2026-12-11): it can be used anywhere, next to an enemy too, but the enemies next
  to them each get a free attack**, as if they had stepped away.
- Fatigue resets to 0 when the battle ends.

### What it does

- **Initiative = Initiative − half the fatigue built up** (the owner's choice, 2026-12-11), in the turn order of the
  next round.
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

## Armor that wears down *(draft)*

The owner's rule (2026-12-10): **armor is a second layer of health, worn down by the hits.** Today every piece's
armor adds up into one number taken off every blow, forever; instead each layer has **armor points** that blows
eat away, and once a layer is gone, blows land on the flesh.

### Two layers: head and body

- **Head**: the helmet's armor points. **Body**: the body armor's, with the legs' and feet's added.
- Draft points (Health is about 30-45 today, a blow 8-16):

| Piece | Armor points |
|---|---|
| Hood / gambeson / basic trousers and boots | 5 / 15 / 0 |
| Leather cuirass / chainmail / plate | 35 / 70 / 120 |
| Iron helmet / closed helmet | 30 / 60 |
| Leather leggings / mail chausses / hobnailed boots | 10 / 25 / 10 |
| Shields | none: a shield still adds Defense, and step 17's actions may let it take blows |

- Beasts' natural armor (Iron hide, a spider's shell) becomes a body layer too; the cargo wagon's planks likewise.

### A blow on armor

- A hit picks its layer (head or body, see *Where a blow lands*).
- **While the layer has points**, the blow is split: a part goes **through** to Health (the weapon's
  `through`, draft 10-40%), the rest wears the layer down, multiplied by the weapon's **armor damage**
  (`vs_armor`, draft 0.5-1.5). If the layer breaks in the middle of the blow, what is left of the blow lands on
  Health whole.
- **With the layer gone**, the whole blow lands on Health.
- So weapons differ by how they meet armor, settled per weapon, not only by kind (draft):

| Weapon | Through | vs. armor | Their way |
|---|---|---|---|
| Dagger, knife | 40% | 0.5 | slips between the plates, barely scratches them |
| Sword | 15% | 0.8 | good on the unarmored, weak against the armored |
| Spear | 25% | 0.9 | finds the gaps |
| Axe, cleaver | 10% | 1.3 | cracks armor open |
| Mace, hammer, flail | 30% | 1.4 | crushes through and dents |
| Two-handed weapons | 15-30% | 1.2-1.5 | heavy on both |
| Bows / crossbows | 20% / 35% | 0.6 / 1.0 | |
| Fangs and claws | 10% | 0.7 | |

  Today's `pierce` (armor ignored) and the skills built on it (Impale, Find the gap, Armor breaker) turn into more
  `through` or more `vs_armor`; Shield bash's "whatever the armor" becomes all through.
- **On the screen**: the grey bar under the health bar already shows armor; it becomes two thin bars (head, body)
  that empty as they are worn down, and the hover's odds show "armor −X, health −Y". The sheet shows each layer
  as "Body armor 52 / 105".

### Keeping battles short

Armor that wears down makes battles longer. A rough count with the draft numbers: a sword blow of 12 on a man in
chainmail (70 points) puts about 2 on Health and wears 8 off the mail, so the mail breaks after about 8 blows and
the man falls after about 12; today (armor 3 off every blow) he falls after about 5. **The owner's choice
(2026-12-11): both, a little each**: the armor points come down from the draft table and weapon damage goes up,
neither alone, so the unarmored do not die much faster than today. The target, measured with
`tools/kit_stats.gd` and `tools/balance_runs.ps1` in 20a: blows to kill and rounds per battle at most about a
fifth above today's, and the wins by kit where they were. Health stays as it is.

### As built in 20a-1 (2026-12-13)

- **One layer for now**: every piece's points add up (helmet too) and the blows wear them in the order body, legs, feet,
  helmet. Step 20b splits the head off with the head hits.
- **The numbers** (below the draft, with every weapon's damage a tenth up, the owner's "both, a little each"): gambeson 6,
  leather 12, chainmail 28, plate 55; hood 2, iron helmet 8, closed helmet 15; leather leggings 5, mail chausses 10,
  hobnailed boots 4; wolves' hide 8, warg and spiders 16, broodmother 25, the wagon 30; Thick skin and Hardy 8, Iron hide 15.
- **Through / vs. armor** by weapon type: sword 20% / 1.0, spear 25% / 1.0, axe 15% / 1.3, blunt 30% / 1.3, dagger 40% /
  0.6, bow 15% / 0.8, crossbow 35% / 1.0, fangs 15% / 0.8; a point of the old *pierce* is 5% more through.
- **Mending**: 3 points a day for each worn piece on the road, 8 in camp, the stash's too; a smith in towns and cities
  mends all for half of each piece's price for all of its points. A worn piece sells for a fifth of its price at least,
  the rest by what is left; loot comes 20-70% worn. The armor's own points (hide, skills) come back every battle.
- **Measured**: 72 autoplay battles, the same as step 18h's: 9.0 rounds against 9.3, the same wins.

### Light, medium and heavy: the armor's skill branches *(draft)*

**Decided with the owner (2026-12-13)**: the armor branches get their **eight tiers** here, with the new armor, and there are **three** of
them: a **Medium armor** branch joins Light and Heavy. (Step 18 reworked every other branch; today Light and Heavy have three skills
each, at tiers 1, 3 and 5.) What follows is Claude's draft, to go through with the owner when 20a starts.

**What counts as what** (today there are only four body armors): **light**, nothing, the gambeson and the leather cuirass;
**medium**, the chainmail (heavy until now); **heavy**, the plate. One more piece each for medium and heavy (a scale coat between
leather and mail, a coat of plates between mail and plate) would make both a choice; they can borrow a picture, recoloured, until
there is art. The winged still fly by the armor's fatigue, not by its kind.

| Level | Light: not being there | Medium: a bit of both | Heavy: let them come |
|---|---|---|---|
| 2 | Slip aside: +5 to both Defenses | Second skin: the armor takes a third less off the fatigue pool | Broad back: the armor takes half as much off the fatigue pool |
| 3 | Not yet touched: +5 more to both Defenses until the first hit of the battle | Well oiled: blows wear the armor a quarter less | Iron hide: the armor has 15% more points |
| 4 | Light step: tiles cost no fatigue | Swings freely: attacks cost 2 less fatigue | Unyielding: +10 Resolve |
| 5 | Quick reflexes: +15 Initiative | Rings that turn: cuts let less through (with 20b's kinds) | Like hitting an anvil: a melee blow the armor stops costs its striker 4 fatigue |
| 6 | Only a scratch: a hit that barely landed (by 10 or less) does half the damage | Neither slow nor bare: +5 Defense and +5 Initiative | Arrows glance off: shots do a third less |
| 7 | A step aside: once a round, after a blow misses them, they may step one tile with no free attack | The mail takes it: once a round, a hit wears the mail and nothing goes through | Rooted: nothing pushes them or swings them round |
| 9 | Hard to pin: enemies beside them give half the surrounding bonus | Spread the blow: what would break the armor wears the legs and the helmet first | No gap to find: the actions that ignore armor ignore only half of it |
| 11 | Thin air: once a round, the first blow that hits them is rolled again | At home in anything: in medium armor, the Light and Heavy skills they know work too | The last plate: while half the armor's points are left, no single hit takes more than a quarter of their Health |

**Settled with the owner (2026-12-13, when 20a started):**
- **The table above is taken as it is** (numbers are first guesses, for the balance runs).
- **New pieces**: the scale coat (medium) and the coat of plates (heavy), and **simple clothing** besides: a very light
  "armor" with a few points and next to no fatigue (a padded jerkin, a thick tunic), for whoever wears nothing today.
- **Every weapon has its armor penetration**: the share of its damage that goes through armor to Health (`through` above);
  bows low, crossbows high. *Soft marks* and *Heavy bolts* change with it: the crossbow skill raises the crossbow's
  penetration; the bow skill raises the bow's base damage, best against targets with little or no armor left. (No
  separate rule for medium armor.)
- **Rooted and 18g's *Deck legs* both stay**: whoever has Deck legs spends the point elsewhere, or keeps their feet in
  light or medium armor.
- **Weapons and shields wear down too** (the owner, 2026-12-13): see *Weapons and shields wear*, below.

### Weapons and shields wear *(Claude's draft, 2026-12-13)*

The owner's ask: with armor as a second health, weapons and shields get durability too, worn slowly by use.
- **Durability points** on every weapon and shield (a sword 60, an axe 50, a dagger 40, a spear 50, two-handed 70, a bow 50,
  a wooden shield 40, a reinforced one 70: drafts). Beasts' natural weapons never wear.
- **What wears them**: each attack made wears the weapon 1, and 1 more when it lands on armor that still has points (the
  harder the armor, the more: plate 2); a shield loses 1 each time a blow at its bearer misses, and 2 for a Shield Wall
  held through an enemy turn in which it was struck at.
- **Worn out** (0 points) a weapon does not break: it does 25% less damage until mended. **A shield breaks** (the owner,
  2026-12-13: "Shields should actually break"): at 0 it is gone, in the middle of the battle too, with its defense and
  its actions. The sheet and the item's row show "durability 23 of 60".
- **As built in 20a-2** (2026-12-13): weapons as drafted, blunt 70, crossbow 60, two-handed 20 more; the shields lower than
  the draft so that one can break (buckler 20, wooden 30, reinforced 50); heavy armor wears a weapon 2 more, lighter 1.
  Nothing wore out or broke within one battle in 18 autoplay battles: the wear tells across battles left unmended.
- **Mended** like armor: a little each day on the road, faster in camp, at once and for gold at a smith. Loot comes worn.

**As built in 20a-3** (2026-12-13): the table as drafted, with these readings: *Spread the blow* is "once a battle, a blow that
would break the armor leaves it 1 point" until 20b gives the head its own layer; *Rings that turn* takes swords and axes for
cuts until 20b's damage kinds; *Iron hide* is 15% more of the pieces' points; *Only a scratch* halves the wear too. New pieces:
thick tunic (light, 3 points, fatigue 0, price 15), scale coat (medium, 20, 9, 160), coat of plates (heavy, 40, 16, 340).

The old question was whether *Soft marks* (bows, against light) and *Heavy bolts* (crossbows, against heavy) count medium, half each in this
draft (answered above); which backgrounds lean to Medium (the free lance wears mail; the woodcutter, the miller, the blacksmith and the
tunnel-digger lean to Heavy today, in clothes that are light); a new branch makes 21, and old saves get the points back and a new pool, as in
step 18. *Rooted* and 18g's *Deck legs* do the same: one of them changes, whichever is built last.

### After the battle

- **Damaged armor stays damaged** (the owner, 2026-12-10): each piece keeps its points between battles.
- **Repair**: a little each day on the road for free (the company mends its own kit), faster when camping, and a
  **smith** in towns and cities mends it at once for gold (by the points mended and the piece's price).
- **Loot** comes off the fallen already damaged: a broken piece has to be mended before it is worth much, and sells
  for less.

## Injuries *(draft)*

### Where a blow lands (head hits)

- **A share of hits land on the head**: 20% of melee hits, 15% of shots (draft); some actions raise it (an Overhead
  cut aims high) and a skill can too.
- **A head hit** wears down the **helmet's** layer only and does **+25% damage**; a body hit the body's layer. The
  sheet shows **Head** and **Body** armor.
- The log and the floating words say "Head!" on a head hit.
- **As built in 20b** (2026-12-13): as drafted, the Headsman's cut 20 more; beasts and the wagon have no head; the body's layer is
  everything but the helmet (legs and feet too). *Spread the blow* keeps 1 point on the layer struck and the other takes the rest of
  the wear. Kinds: swords and axes cut; spears, daggers, bows, crossbows and fangs pierce; blunt weapons, the warg's bite and the
  Shield bash crush.

### Weapons' damage kinds

Each weapon gets a `kind`: **cut** (swords, axes, cleavers, sickles), **pierce** (spears, daggers, arrows and bolts)
or **blunt** (clubs, maces, hammers, flails, shield bashes). Fangs and claws are cut or pierce. The kind picks the
injuries a blow can cause; how a weapon meets armor is its own `through` and `vs_armor` (above), not its kind.

### Injuries during battle

- A blow whose damage to **Health** (what got through the armor) is **25% or more of the target's full Health**
  can injure on the spot, so good armor also keeps injuries away: a chance of about 25% at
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
  kinds. **The same injury twice** (the owner, 2026-12-11): no second copy; the one carried keeps the worse penalty
  and the new days are added to its days left. Different injuries stack, even of the same damage kind.
- **As built in 20c** (2026-12-13, Claude's draft of the table, for the owner to look over): one stat each, as every injury.
  Head: cut brow (−10 Aim), cut scalp (−10 Resolve), pierced cheek (−5 Defense), concussion (−8 Defense), swollen eye (−10 Aim).
  Body: slashed arm (−10 Attack), cut leg (−15 Initiative), pierced side and cracked ribs (−15 Endurance), pierced shoulder
  (−10 Aim), bruised arm (−8 Attack). 2 to 7 days. Beasts from half their Health, at 75%. A new injury's Resolve test replaces
  the half-Health one for that blow.

### Lasting injuries

- **Rare, and for good**: a lost eye (−Aim, −Ranged Defense), a maimed hand (−Attack), a bad knee (−Initiative,
  −Endurance), a ruined lung (−Endurance), a broken nose (only a look and a small −Resolve?). Draft numbers.
- **Where they come from**: mostly a fighter who **falls and is rescued alive**: about 1 in 4 of them carry a lasting
  injury instead of a passing one; and very rarely a blow that takes 50% or more of full Health.
- **As built in 20d** (2026-12-13, Claude's draft, for the owner to look over): one in four of the rescued; one in twenty
  of the blows of half full Health or more (by part and kind: lost eye for a cut or thrust to the head, broken nose for a crushing
  one, maimed hand, ruined lung, bad knee for the body's cut, thrust and crush); one recruit in twelve scarred, a quarter less a
  scar; 10 mood. Lost eye −10 Aim −5 Ranged Def., broken nose −3 Resolve, maimed hand −8 Attack, ruined lung −12 Endurance, bad
  knee −10 Initiative −5 Endurance.
- They show on the sheet in their own colour, never heal, lower a recruit's price in the tavern (one of the step
  15 ideas: scarred veterans for hire), and give a reason to retire someone. The mood (15a) can drop when one
  happens.

### The surgeon

- *(Since step 42a a town's surgeon is drawn by chance, and a village may have one: `docs/facilities.md`.)*
- **Towns, cities and castles** (not villages) have a **surgeon** in the settlement
  window, below the inn: pay gold to halve what is left of an injury's days, or to heal a fresh one at once (dear).
- Price by days left and the injury's weight (draft: 15 gold a day saved). A lasting injury can't be healed.
- **As built in 20e** (2026-12-13): halve once an injury for 15 gold a day saved; heal now for 30 gold a day left ("a fresh one at
  once, dear" read as any injury, at twice the price); both by the settlement's price factor; mood +3.
- **A castle's surgeon** (the owner, 2026-12-11) treats only a company at **Friendly** standing or better with the
  castle's noble house, at the town price; to anyone else the window says the house's surgeon is not for hire.

### Ties to the rest

- **Events** (step 15) already injure and heal: they use the same injuries, and a lasting one can come from an event
  gone wrong.
scar`, gives four rare outcomes a lasting injury (the cart, the bully, the old wound, the ford).
- **Mood**: a lasting injury lowers it; healing at the surgeon raises it a little.
- **Retreat and death** stay as today, with the lasting injuries added to the rescued.

## Save

One new save version when 19a lands (Endurance on every fighter: old saves roll it from their background), one
when armor wears down (each worn piece and each in the stash keeps its armor points: old saves start them whole),
and the lasting injuries in 20d (a list on each fighter: old saves have none). The fatigue in battle is never saved (battles
are not saved mid-fight).

## Order

- **Step 19 (fatigue)** after step 17: fatigue costs live in step 17's actions table, and the AI work overlaps.
  19a and 19b (Endurance, the gear's penalty) could come before 17 if wanted. **Before step 18's code** (the owner,
  2026-12-11): the reworked skills lower fatigue, and every action costs it.
- **Step 20 (armor and injuries)** comes after step 19 (the owner's order, 2026-12-10), though it waits on neither 17
  nor 19. Armor that wears down (20a) changes every blow, so
  it comes first, with head hits and damage kinds (20b) right after; the injuries build on both.

## Open questions

1. *(Settled 2026-12-11: Catch breath next to an enemy is allowed, and each enemy next to them gets a free attack.)*
2. *(Settled 2026-12-11: half of the fatigue built up comes off Initiative, the owner's choice;
   `GameData.FATIGUE_INITIATIVE_SHARE`.)*
3. *(Settled 2026-12-11, the owner: the same injury twice makes no second copy: the one carried keeps the worse penalty and the new days are added to it. Different injuries still stack.)*
4. *(Answered by armor that wears down: each weapon's `through` and `vs_armor`.)*
5. *(Settled 2026-12-11, the owner: castles have a surgeon too, for a company at Friendly standing or better with the house, at the town price; others are turned away.)*
6. *(Settled: damaged armor stays damaged between battles, mended on the road, at camp and by a smith.)*
7. *(Settled 2026-12-11, the owner: both, a little each: the armor points come down and weapon damage goes up, settled with the balance runs; see *A blow on armor*, *Keeping battles short*.)*
