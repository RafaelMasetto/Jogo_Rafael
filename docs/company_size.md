# A company without a limit (step 44)

The owner (2026-12-23): no limit at all to how many the company holds: "as big as he wants, with the only constraints being supplies and money", as in Wartales; and **hostile warbands with no fixed
number of fighters, but scaled to the company**.

**Settled with the owner** (2026-12-23, the answers at the end); the numbers are first guesses. **All of it is in the game** (44a to 44d, 2026-12-23, save version 67).

## How it is today

- `Game.MAX_COMPANY` is 10. Hiring, events, the tavern, the roster, the tests' options and the co-op messages all look at it.
- A warband is a **fixed list** for each strength (`GameData.FACTIONS`, "tiers"): 3 fighters when Weak, 10 to 13 when Legendary. A lair has about half as many again.
- **What those lists were tuned against** (the balance runs): a company of **5** up to Strong, of **8** from Very strong on.
- The battlefield is always 24 by 16 tiles, three columns a side. The tests put 34 on one side. **Whoever finds no tile is left out of the battle without a word** (`Battle._spawn_army`): harmless with ten, a fault with forty.

## Warbands that scale

"As a general rule, everything scales, but there will still be ones that scale more or less" (the owner): weaker bands and **way** stronger ones go on roaming. So a band's number comes from two things.

**1. The rule**: its list, multiplied by the company's size over the size the list was tuned for.

> even number = the list's number × company ÷ expected, where expected is 5 up to Strong and 8 above

**2. Its own size**, rolled when it appears and kept for life:

| The band | Of the even number | How often | Raiders (list 7) against 8 | against 20 |
|---|---|---|---|---|
| **Stragglers** | half | 15 in 100 | 6 | 14 |
| **Small** | three quarters | 20 | 8 | 21 |
| **Even** | as many | 30 | 11 | 28 |
| **Large** | half again | 15 | 17 | 42 |
| **Host** | twice to two and a half times | 5 | 22 to 28 | 56 to 70 |
| **Its own number** | does not scale at all: 3 to 40, by its strength | 15 | the same for everyone | the same for everyone |

The last kind is the measure of how far the company has come: the horde of forty that a company of six hides from is the one a company of thirty goes looking for.

This goes crosswise with strength: a Weak host is a mob of thugs, Legendary stragglers are a barrow king with his last few men.

**A strong band must be seen coming, and be escaped**, or it is only bad luck:

- The map says its size in a word and a colour, and hovering says how they stand to the company: "about twice the company". Never a number (the owner's older rule; the draft had "about 28 of them, 12 of you").
- **The larger, the slower**: a large band marches a tenth slower, a host a quarter. The company outruns any host.
- Hosts begin to roam on day 10, never near the settlement where the campaign starts, and never fall on a sleeping camp in the early days.
- **It pays**: loot comes from each of them, and a contract against a host says so and pays for its size.

And the rest:

- **Only numbers scale, never levels or gear.** Those still come from the band's strength, and that from the days and the Glory, as now. So growing stronger still feels like growing stronger.
- **The rank and file multiply, the leaders hardly**: one more leader for each doubling. Three barrow kings raising the dead at once would be another game. What a leader calls up stays as it is.
- **Counted when the fight begins**, not when the band appears: nobody gains by hiring after they have seen it. The map tells the band's name and strength; the number shown is the one the company would meet now.
- **Who counts**: everyone who goes into the battle. A pet counts as half. The militia that comes to help does not: it is a reward.
- **A small company meets fewer**: the even number goes down with it, to half the list at the least, and the band's own size counts on top. So a company of four of the best is a way to play too.
- A band has 80 at the most in one battle (`BandSize.MOST`): past that the turns take too long (below).
- Raids, ambushes, night attacks and events' fights by the same rule. A lair has a size of its own too, but never keeps to a number: it is what the company goes looking for.

## Money and food do the limiting

If enemies, loot and pay all grew with the company, a big one would be as easy to keep as a small one, and nothing would limit anything. So:

- **Grows with the company**: wages, food, the gear to buy and mend, medicine, the enemies, and what they leave behind.
- **Grows half as fast**: the pay of contracts. A village's purse does not swell because thirty men came instead of ten.
- **Does not grow**: hoards, rewards of events, Named gear, what the land gives to foragers.
- So each new member earns the company a little less than the last, and at some size the wages win. To aim at: **eight to twelve comfortable, twenty hard work, thirty only for a rich and famous company**. `tools/march_sim.gd` can tell,
  once it knows about pay.
- **As it is in the game (44c)**: those three were not enough. By the march simulator a company of 30 had more left each day (114 gold) than one of 10 (78): loot grows as fast as wages. So past **ten** members, **camp followers** (cooks, wagoners,
  grooms) ask for pay too: **2% of the members' wages for each member more** (`Game.followers_pay`). Nothing changes up to ten. What is left a day for gear, a battle won every four days, every other one on a contract (`march_sim.tscn -- --money=PHASE --company=N`):

  | Left a day, in gold | 5 | 10 | 20 | 30 |
  |---|---|---|---|---|
  | Early days (Medium bands) | 9 | 21 | -30 | -138 |
  | Hard times (Strong) | 49 | 78 | 49 | -48 |
  | Dark times (Very strong) | 84 | 116 | 63 | -83 |
  | A legend (Deadly) | 150 | 191 | 165 | 9 |

  How often it fights matters more than anything: one battle in six days loses money at ten too, in Hard times; one in three keeps thirty. The battles themselves are as hard at every size: against an even band of bandits at the company's strength, 36 won of 36 with 5, 10, 20 and 30.
- Carrying: 15 each as now, so many mouths need carts; the stables (`docs/facilities.md`) sell bigger ones, and the company may own more than one of each.

## The battle with many

- **The board is sized by the battle** (the owner), not by steps: about **12 tiles for each fighter** on the field at the start, both sides, allies and all, three wide to two high, and never smaller than today's 24 by 16, on which sight, hiding and ambushes were tuned.

  | Fighters in all | up to 32 | 40 | 60 | 80 | 120 | 160 |
  |---|---|---|---|---|---|---|
  | Board | 24 × 16 | 28 × 18 | 34 × 22 | 38 × 26 | 48 × 32 | 54 × 36 |

- **The lines still start as far apart as now** (`BattleGrid.DEPLOY_GAP`), so a big battle does not open with three rounds of walking. The room goes to the sides and behind, for flanking and falling back, and the lines stand deeper.
- **It can be done**: the land is already laid for any width and height (`BattleGrid.generate`), with trees and rocks by the tile. What is fixed is two numbers in `Battle` (`MAP_W`, `MAP_H`), used in about twenty places of the battle and thirty of the tests.
- **The view** shows the whole board at half size today. From about 34 by 22 that no longer fits a small screen, so it needs one step farther out, and a way to jump to whoever acts.
- **Nobody is left out in silence.** Lines deeper than three columns stand behind, and a board of 72 by 48 holds more than two bands of 80. So nobody waits for room, as first drafted.
- **Choosing who fights is the player's choice each time** (the owner): the window before a battle has *Fight*, with everyone, and *Choose who fights*. Those left out guard the camp and learn nothing; the enemies scale to those who go. In an ambush or at night there is no
  choosing. In co-op the captain chooses.
- **On their own**: a button that hands a fighter to the AI, for one turn or the whole battle (the same as the pets').
- **Measured** on the home PC, the AI on both sides (44b): a turn takes the machine under 0.1 s with 40 on the field, about 0.1 s with 80 and 0.3 s with 120, besides what is seen of it; opening a battle of 80 takes about 6 s (everybody's figure is made up from its layers, once).
  Half of each turn was the fog asking every fighter about whoever lies low; it asks only those near enough now. **The work PC is still to be tried.**

## The windows

The roster on the map, the Company screen, the watch, the players' list and the battle's turn order were drawn for ten. They need a list that scrolls, sorting (level, role, wounded, player) and smaller cards. The tavern shows "Company: 14, wages 96 a day, food for 9 days"
in place of "4/10": the true limits.

Co-op messages keep a bound (200), only so that nonsense from afar is refused.

## The parts

- ~~**44a. Warbands that scale**~~ (done 2026-12-23): the rule, each band's own size, lairs and events, the map's words and counts, the hosts' slower march; the limit still 10. Balance runs with 4, 8 and 10 against today's.
- ~~**44b. The limit goes**~~ (done 2026-12-23): every place that looks at it; the board sized by the battle and the farther view; nobody left out; the lists and windows.
- ~~**44c. Money**~~ (done 2026-12-23): pay, loot and wages at 5, 10, 20 and 30, by the march simulator and balance runs; the camp followers.
- ~~**44d. Choosing who fights**, and *On their own*~~ (done 2026-12-23). Fewer who go meet fewer, so a small picked group is no easier: what it gives up is loot and XP, what it saves is wounds. A contract still pays what it promised.

**Why first**: every number of the pets, the shops and the trophy prices is tuned against how many fight and what a fight pays. Doing this after them would mean tuning them twice.

## The owner's answers (2026-12-23)

1. **Harder than today?** Liked, with a middle ground: everything scales as a rule, but some bands less and some more, weak ones and way stronger ones roaming (*its own size*, above).
2. **A small company meets fewer?** Yes, through the same sizes.
3. **The battlefield** grows with the battle itself, not a fixed size.
4. **Choosing who fights**: the player may, or goes with everyone.
5. **Levels**: only numbers scale for now; otherwise bands of different strength would mean nothing.
