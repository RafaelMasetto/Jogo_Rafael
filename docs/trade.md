# Settlements' attachments, production and trade (step 32)

The owner's ask (2026-12-18): settlements will have "attachments" in many ways, which dictate what a settlement produces
on its own, and that in turn the cost of things in settlements, together with trade.

**A draft** (2026-12-22), nothing in the game yet. **The questions for the owner are at the end.** The numbers come from
trying the draft on 48 worlds made by the game's own generator (`tools/trade_sim.tscn`, *What the trial runs showed*).

## In short

1. Every settlement gets **attachments** from the land around it: a village by the forest has woodcutters, a town under
   the mountains a mine. They stand on the map beside it.
2. Each makes one **ware**. What a place makes is cheap there; what it lacks is dear, or not for sale.
3. **Merchants' carts** go between towns, out loaded and back loaded, and even things out. They are on the map.
4. **Warbands** rob the carts and burn the attachments, and the prices show it. The company is hired to mend that.

What it should feel like: the player looks at the map, sees the mine by Hrafnheim, and knows where to buy tools; hears
that the herb garden was burnt, and buys bandages before everyone else does.

## How it is today

- `Supplies.price` is a stand-in: a supply's worth times a number for the kind of settlement and one for the region.
  Two villages of one region ask exactly the same.
- Gear costs the same everywhere (worth, markup and standing); only the grades on sale depend on the kind of settlement.
- **No caravan travels by itself.** One exists only as an escort contract's client, walking with the company (the todo said
  that they travel already: they do not). Trade on the map has to be built.
- The market never runs out of a supply.
- A raid only happens through a defense contract, and a sack lasts 5 days (no recruits, no gear and no food
  for sale, the other supplies at twice the price).

## The wares

Eight, each one behind something the player already buys. No ware exists only on paper.

| Ware | What it decides in the market |
|---|---|
| **Grain** | bread and cheese, sacks of grain, hardtack |
| **Meat** | salt pork, and the mule and the cart horse |
| **Fish** | dried fish (sold where fish reaches, not by region any more) |
| **Herbs** | herbs and salves, the surgeon's chest |
| **Cloth** | bandages; tunics, gambesons, hoods |
| **Hides** | leather and hide armor, boots, gloves |
| **Timber** | bows, crossbows, arrows and bolts, shields, spears and polearms, the cart |
| **Iron** | tool rolls and smith's kits; blades, axes, maces; mail and plate |

## The attachments

A village and a castle have **one**, a town **two**, a city **three**.

| Attachment | Makes | Where the land gives it |
|---|---|---|
| Farms | grain | open grass; poor in snow and desert |
| Herds | meat | grass and hills |
| Fishery | fish | a lake or a river close by |
| Herb garden | herbs | forest and meadow in mild lands |
| Weavers | cloth | grass and hills (sheep, flax) |
| Tannery | hides | forest and pasture |
| Woodcutters | timber | forest |
| Mine | iron | hills and mountains |

- **Chosen from the map, with no dice**, as the settlements' peoples are (`WorldState.assign_town_races`): the same map
  always gives the same attachments, so an older save gets them on loading. First each ware goes to the place that suits
  it best, so that none is missing; then every settlement fills its places with what suits it, a common ware weighing less.
- **On the map**: a small picture on a tile beside the settlement (a field, a pit head, drying racks), with a tooltip:
  what it makes, for whom, and how it fares. Drawn in code at first; its pixel art comes later from PixelLab, whose
  allowance is back on 2027-01-07. Nothing here waits for a painting.
- **A people's own** (question 6): where a people lives (`Town.favored_race`), its attachment has its own name and does
  a little more: the dwarves' *Deep forge* (iron, and a better grade of metal gear on sale now and then), the elves' *Old
  grove* (herbs, and bows), the winged's *High loom* (cloth, and light armor), the centaurs' *Great herd* (meat, and the
  mule and the cart for less).

## Four words instead of a number

Each settlement has each ware at one of four levels, shown as a word in the market and in the settlement's tooltip:

| Level | Price | On sale |
|---|---|---|
| **Plenty** | x0.7 | everything made of it, more pieces of gear |
| **Enough** | x1 | as today |
| **Short** | x1.35 | supplies still, less gear |
| **None** | x1.8 | nothing made of it; the market still buys it, at this price |

- Behind the word is a store, counted in days of the settlement's needs (Short from 1.5 days, Enough from 5, Plenty
  from 12, 20 at most). The player never sees it.
- **People make do with less when a ware is short.** So what nobody brings settles at Short by itself, and **None is
  always somebody's doing**: a sack, a burnt attachment, a long winter. It is news, and the tooltip says why.
- The levels replace the stand-in's factors for the kind of settlement and the region. The standing's factor stays.
- **Seasons** go through what is made instead of a price for all food alike: farms give most in autumn and nothing in
  winter, fisheries nothing where the water freezes, herbs little in winter. The prices should follow by themselves;
  32e checks that they stay near step 31's (dear in spring and winter, cheap in autumn).
- **Gear follows gently** (question 3): from x0.9 at Plenty to x1.15 at Short, and more or fewer pieces of that kind in
  the stock. The owner's rule stands: arming from the market is dear, loot is the way.

## The carts

- **A town sends one cart, a city two.** Villages and castles send none: the towns' merchants come to them.
- A cart goes to the place, up to three days away, where a round trip does the most good. It carries up to three wares
  out and three back, and the levels move **when it arrives**, not before.
- **They are on the map** (question 1): a cart with its merchant and guards, at 10 tiles a day on open ground (the company
  makes 18, a warband 9 when it wanders and 16 when it chases). Hovering says whose it is, where it goes and what it carries.
- **Warbands rob them**: one that meets a cart takes the load, and the place it was meant for goes without. The player
  may see it happen, and may step in: beating the band saves the cart (standing with both settlements, a small reward).
- **The caravan contract becomes true**: the caravan the company guards is a cart that was leaving anyway, and what it
  carries reaches the market at the other end.
- **Fewer in winter**, more in summer and autumn (left for this step in `docs/seasons.md`).

## What can go wrong, and the work it makes

- **An attachment burnt** (question 2): a warband now and then falls on an attachment and not on the walls. It makes nothing
  for 10 days, smokes on the map, and the settlement's board asks for help.
- **An attachment held**: a stronger band sits in the mine. It makes nothing until someone clears it.
- **Contracts**, on top of today's:
  - *Clear the mine* (or the woods, the fields): the band that holds an attachment;
  - *Bring us grain*: a place with None or Short of a ware pays well over the price for a load of it by a day;
  - *Guard the caravan*, as above.
- **The journal tells it**: "The herb garden of Dunmore is burnt: herbs will be dear in the West." The news reaches the company
  in a settlement, by the talk of the tavern, and not from the other end of the map at once.

## Trading for the company's own purse

Question 4. Supplies alone cannot make a living, and should not: the market pays half. Within a cart's reach, the widest gap
between two places is Plenty against Short, 1.93 times. So a neutral company sells for 96% of what it paid (a small
loss), and one **Honored** in both places for 151%. Trade pays among friends, on small sums.

If the owner wants the company to trade in earnest, that is **trade goods**, made for nothing else: salt, wine, amber, furs,
spices, silverwork, each from one or two regions, sold for 80% of the price and not half. A first guess: a load worth 60
gold weighs 10, costs 42 where it is made and brings 65 where it is short. A company with a cart and room for eight loads would
earn about **180 gold on a trip**, against 360 for a contract on a middling band of six: a reason to fill an empty cart on the way,
never a way to live without fighting. It gives the mule and the cart a second use.

## What the trial runs showed

`tools/trade_sim.tscn`, 8 worlds of each of the six presets, 120 days each, the first 30 left out. 15% of the carts robbed:

| World | Settlements | Carts on the road at a time | Short | Enough | Plenty |
|---|---|---|---|---|---|
| Small | 11 | 3.8 | 36% | 28% | 36% |
| Medium | 19 | 6.1 | 39% | 27% | 34% |
| Large | 33 | 10.0 | 44% | 24% | 32% |
| Frozen North | 17 | 4.6 | 47% | 22% | 31% |
| Civilized | 31 | 11.1 | 30% | 32% | 38% |
| Wild Lands | 12 | 3.8 | 39% | 27% | 33% |

- **Every ware was made somewhere in all 48 worlds.** The rarest are herbs, timber and hides (one or two places in a small
  world), the commonest fish, farms and mines: the weights want evening out.
- **The carts matter**: with none, 82% of all wares are Short in a medium world, and nothing is ever at Enough.
- **Robbers matter**: in a medium world, Short goes from 35% with no cart robbed to 44% with four in ten robbed (4 worlds).
- **The world presets come out different by themselves**: the Civilized is the best supplied, the Frozen North the worst.
- A settlement's levels change about twice every three days (eight wares together): prices move between visits, not at every look.
- **Thrown out on the way**: people using a short ware at the full pace (half of everything ran out for good), and carts
  from the villages too (12 on the road in a medium world, too crowded beside its warbands).
- **Not tried yet**: seasons, burnt attachments, and real warbands catching carts (the 15% is a guess).

## The parts (a draft)

- **32a. The attachments and the levels**: chosen from the map, drawn in code beside their settlements, their tooltips;
  the stores and the four levels; `Supplies.price` and what is on sale from them; the market says each ware's level and
  why. The carts still work out of sight. A new save version.
- **32b. The carts on the map**: they travel, trade and are robbed; the caravan contract's caravan is one of them.
- **32c. Trouble**: attachments burnt and held, the news, the two new contracts.
- **32d. Gear by the wares**, and the peoples' own attachments.
- **32e. Seasons and balance**: what is made by season, carts by season, `tools/march_sim.tscn` through a year against today's
  costs of supplies.
- **32f. Trade goods**, if the owner wants them: the goods, their icons (a Gemini sheet for the owner, borrowed icons until then).

Later, not in this step: pictures by a settlement's wealth (15g) could read how well supplied it is.

## Questions for the owner

1. **Are the carts real, on the map?** *Suggested: yes.* They can be seen, robbed and saved, which is most of the fun. The other
   way is trade out of sight, a good deal less work, where only the prices tell.
2. **Can warbands burn or hold attachments?** *Suggested: yes*, 10 days burnt, and a contract to clear one that is held.
3. **Do the wares change gear too, or only supplies?** *Suggested: gear too, gently* (x0.9 to x1.15, and what is in stock).
4. **Trade goods for the company to buy and sell?** *Suggested: yes, last (32f)*, as a side earning at about half a contract.
5. **Can the company rob a cart itself?** *Suggested: not in this step.* It wants its own consequences (standing, a price on the
   company's head) and would be better designed alone.
6. **A people's own attachments** (Deep forge, Old grove, High loom, Great herd)? *Suggested: yes.*
