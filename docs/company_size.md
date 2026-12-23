# A company without a limit (step 44)

The owner (2026-12-23): no limit at all to how many the company holds: "as big as he wants, with the only constraints being supplies and money", as in Wartales; and **hostile warbands with no fixed
number of fighters, but scaled to the company**.

**The direction is the owner's; the numbers below are first guesses. Nothing of it is in the game yet.**

## How it is today

- `Game.MAX_COMPANY` is 10. Hiring, events, the tavern, the roster, the tests' options and the co-op messages all look at it.
- A warband is a **fixed list** for each strength (`GameData.FACTIONS`, "tiers"): 3 fighters when Weak, 10 to 13 when Legendary. A lair has about half as many again.
- **What those lists were tuned against** (the balance runs): a company of **5** up to Strong, of **8** from Very strong on.
- The battlefield is always 24 by 16 tiles, three columns a side. The tests put 34 on one side. **Whoever finds no tile is left out of the battle without a word** (`Battle._spawn_army`): harmless with ten, a fault with forty.

## Warbands that scale

**One rule**: a warband's list is multiplied by the company's size over the size it was tuned for.

> fighters = the list's number × company ÷ expected, where expected is 5 up to Strong and 8 above

| | List | Company of 4 | 8 | 12 | 20 | 30 |
|---|---|---|---|---|---|---|
| Raiders (Strong) | 7 | 6 | 11 | 17 | 28 | 42 |
| Robber knights (Deadly) | 8 | 4 | 8 | 12 | 20 | 30 |

- **Only numbers scale, never levels or gear.** Those still come from the band's strength, and that from the days and the Glory, as now. So growing stronger still feels like growing stronger.
- **The rank and file multiply, the leaders hardly**: one more leader for each doubling. Three barrow kings raising the dead at once would be another game. What a leader calls up stays as it is.
- **Counted when the fight begins**, not when the band appears: nobody gains by hiring after they have seen it. The map tells the band's name and strength; the number shown is the one the company would meet now.
- **Who counts**: everyone who goes into the battle. A pet counts as half. The militia that comes to help does not: it is a reward.
- **Smaller than expected, fewer enemies**, but never under half the list. So a company of four of the best is a way to play too.
- **This makes some of today's fights harder**: eight or ten people meet 11 to 14 Raiders, not 7. Outnumbering a weak band is what goes; outgrowing it by level and gear stays. The balance runs of 44a say whether it is too much.
- Lairs, raids, night attacks, ambushes and events' fights by the same rule.

## Money and food do the limiting

If enemies, loot and pay all grew with the company, a big one would be as easy to keep as a small one, and nothing would limit anything. So:

- **Grows with the company**: wages, food, the gear to buy and mend, medicine, the enemies, and what they leave behind.
- **Grows half as fast**: the pay of contracts. A village's purse does not swell because thirty men came instead of ten.
- **Does not grow**: hoards, rewards of events, Named gear, what the land gives to foragers.
- So each new member earns the company a little less than the last, and at some size the wages win. To aim at: **eight to twelve comfortable, twenty hard work, thirty only for a rich and famous company**. `tools/march_sim.gd` can tell,
  once it knows about pay.
- Carrying: 15 each as now, so many mouths need carts; the stables (`docs/facilities.md`) sell bigger ones, and the company may own more than one of each.

## The battle with many

- **A board by numbers**: up to 15 a side as today; up to 30, 32 by 20 tiles; above, 40 by 26, with deeper lines.
- **More than the board holds** (about 50 a side): the rest wait behind and come in at their edge as room is made. Nobody is left out in silence.
- **Choosing who fights.** Before a battle the player picks who goes; the rest guard the camp. The enemies scale to those who go, so a company of thirty can fight a short battle of eight when the player wants one, and nobody sits through
  sixty turns against rabble. Those left behind learn nothing, and in an ambush or at night there is no choosing.
- **On their own**: a button that hands a fighter to the AI, for one turn or the whole battle (the same as the pets').
- To measure: the time of a round with 40 and 80 on the field, on the work PC's weak card too.

## The windows

The roster on the map, the Company screen, the watch, the players' list and the battle's turn order were drawn for ten. They need a list that scrolls, sorting (level, role, wounded, player) and smaller cards. The tavern shows "Company: 14, wages 96 a day, food for 9 days"
in place of "4/10": the true limits.

Co-op messages keep a bound (200), only so that nonsense from afar is refused.

## The parts

- **44a. Warbands that scale**: the rule, lairs and events, the rough number on the map; the limit still 10. Balance runs with 4, 8 and 10 against today's.
- **44b. The limit goes**: every place that looks at it; the bigger boards and the reserve; nobody left out; the lists and windows.
- **44c. Money**: pay, loot and wages at 5, 10, 20 and 30, by the march simulator and balance runs.
- **44d. Choosing who fights**, and *On their own*.

**Why first**: every number of the pets, the shops and the trophy prices is tuned against how many fight and what a fight pays. Doing this after them would mean tuning them twice.

## Questions for the owner

1. **Do enemies also shrink for a small company?** *Suggested: yes*, down to half the list.
2. **May the player choose who goes into a battle, the enemies scaling to those?** *Suggested: yes.* Otherwise a company of thirty has a battle of seventy every time.
3. **Do enemies' levels follow the company's too?** *Suggested: no*, only their numbers.
