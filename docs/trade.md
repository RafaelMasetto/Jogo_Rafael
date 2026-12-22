# Settlements' attachments, production and trade (step 32)

The owner's ask (2026-12-18): settlements will have "attachments" in many ways, which dictate what a settlement produces
on its own, and that in turn the cost of things in settlements, together with trade.

**Settled with the owner** (2026-12-22, the answers at the end). The numbers come from trying the draft on 48 worlds made by
the game's own generator (`tools/trade_sim.tscn`, *What the trial runs showed*).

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
- **Many varieties of each** (the owner: "try to diversify these, a lot"): *The catalogue*, below.

## The catalogue

The ware comes from the land; **the variety comes from who lives there and where**. Each ware has seven: an ordinary one,
two that belong to regions, and one for each people (`Town.favored_race`), **56 in all**. A settlement takes the variety
used least in the world so far, its people's own first, then its region's, then the ordinary: so a medium world, with about
thirty attachments, hardly ever shows the same one twice. Each people's own has **a gift**, no two alike (32d, as built 2026-12-22, `Gifts`; it holds
while the place is neither burnt nor held):

| Ware | Dwarves | Elves | Winged | Centaurs |
|---|---|---|---|---|
| Grain | **Cellar fields**: food of grain never dearer for the season | **Moon-sown meadow**: bread keeps twice as long | **Cliff granary**: never short of grain | **Trampled acres**: food of grain a quarter less |
| Meat | **Goat ledges**: goat's cheese | **Deer park**: fresh venison on sale | **Falcon mews**: dried hare, light, keeps for months | **Great herd**: the mule and the cart three tenths less |
| Fish | **Blind-fish pools**: dried fish that never spoils | **Heron stairs**: smoked trout, which lifts the mood | **Diving perches**: fish by the basket | **Ford nets**: no settlement within 14 tiles short of fish |
| Herbs | **Salve kitchen**: bear-grease salve, cheap, keeps | **Old grove**: herbs that never lose their strength | **Crag lichens**: *lichen flask*, poison half as long | **Healers' camp**: a surgeon's work at half price |
| Cloth | **Stone-wool pits**: *wraps*, food keeps half as long again | **Nettle looms**: cloth gear three tenths less | **High loom**: light armor a grade better | **Felt tents**: *felt tent*, no cold nights, faster healing |
| Hides | **Boiling vats**: a smith's work at half price | **Bark-tanners**: *soles*, 5% faster march | **Eyrie furriers**: *fur cloaks*, 15% faster on snow | **Harness camp**: *harness*, beasts carry half more |
| Timber | **Prop-yard**: shields always, three tenths less | **Singing wood**: a bow a grade better | **Crown-cutters**: arrows at half, great quivers | **Lance-makers**: three more spears or polearms |
| Iron | **Deep forge**: mail or plate a grade better | **Star-iron hollow**: a Masterwork blade a season, from Hard times on | **Sky-mine**: mail a quarter less | **Nail-makers**: tools by the barrel |

(In *italics*, the company's **kit**: bought once, for good, for everybody.)

The regions' own: the *Tithe barn*, the *Terraced fields*; the *Acorn woods*, the *Smokehouse*; the *Herring sheds*, the *Eel weirs*;
the *Cloister garden*, the *Bog-cutters*; the *Fulling sheds*, the *Dye yards*; the *Trappers' lodge*, the *Saddlers' row*; the
*Bowyers' yews*, the *Log drive*; the *Bog-iron diggers*, the *Old empire's pits*. They may get gifts later too.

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
- **Gear follows gently** (the owner: yes): from x0.9 at Plenty to x1.15 at Short (x1.25 at None), and more or fewer pieces of that kind in
  the stock. The owner's rule stands: arming from the market is dear, loot is the way.

## The carts

- **A town sends one cart, a city two.** Villages and castles send none: the towns' merchants come to them.
- A cart goes to the place, up to three days away, where a round trip does the most good. It carries up to three wares
  out and three back, and the levels move **when it arrives**, not before.
- **They are on the map** (the owner: "yes, for sure"): a cart with its merchant and guards, at 10 tiles a day on open ground (the company
  makes 18, a warband 9 when it wanders and 16 when it chases). Hovering says whose it is, where it goes and what it carries.
- **Warbands rob them**: one that meets a cart takes the load, and the place it was meant for goes without. The player
  may see it happen, and may step in: beating the band saves the cart (standing with both settlements, a small reward).
- **The caravan contract becomes true**: the caravan the company guards is a cart that was leaving anyway, and what it
  carries reaches the market at the other end.
- **Fewer in winter**, more in summer and autumn (left for this step in `docs/seasons.md`).

## What can go wrong, and the work it makes

- **An attachment burnt** (the owner: yes, for the contracts it opens too): a warband now and then falls on an attachment and not on the walls. It makes nothing
  for 10 days, smokes on the map, and the settlement's board asks for help.
- **An attachment held**: a stronger band sits in the mine. It makes nothing until someone clears it.
- **Contracts**, on top of today's:
  - *Clear the mine* (or the woods, the fields): the band that holds an attachment;
  - *Bring us grain*: a place with None or Short of a ware pays well over the price for a load of it by a day;
  - *Guard the caravan*, as above.
- **The journal tells it**: "The herb garden of Dunmore is burnt: herbs will be dear in the West." The news reaches the company
  in a settlement, by the talk of the tavern, and not from the other end of the map at once.

- **Events in settlements** (the owner: trade "adds a lot of possibilities for events in settlements"), with 32f: a
  merchant who must be rid of a load before nightfall; a short village hiding its grain from its lord; two weavers' guilds
  and one contract; false amber; a cart come home with nobody on it.

## Trading for the company's own purse

Supplies alone cannot make a living, and should not: the market pays half. Within a cart's reach, the widest gap
between two places is Plenty against Short, 1.93 times. So a neutral company sells for 96% of what it paid (a small
loss), and one **Honored** in both places for 151%. Trade pays among friends, on small sums.

**Trade goods** (32f; the owner: yes) are made for nothing else: salt, wine, amber, furs, spices, silverwork and more, each
from one or two regions, sold for 80% of the price and not half. A first guess: a load worth 60 gold weighs 10, costs 42 where
it is made and brings 65 where it is short. A company with a cart and room for eight loads would earn about **180 gold on a trip**,
against 360 for a contract on a middling band of six: a reason to fill an empty cart on the way, never a way to live without
fighting. It gives the mule and the cart a second use.

## Loot: trade goods and valuables

The owner (2026-12-22): "loot from monsters and other enemy factions in the form of trade goods, or simply valuables". Today
a won battle leaves gold, gear and a few supplies; a pack of wolves leaves next to nothing worth carrying. Two kinds of thing, both in
the stash with a weight and an icon:

- **Trade goods**, what a band had robbed: the same goods the markets sell, so where they are sold matters.
- **Valuables**, worth the same everywhere and good only for selling (or for an event, or somebody who wants just that one).

| Whom | What they leave (a draft) |
|---|---|
| Bandits | trade goods off a robbed cart; rings, a silver spoon, somebody's wedding chain |
| Orcs | hacked silver, tusk trophies, a lord's stolen banner (its house pays to have it back) |
| Goblins | a sack of shiny rubbish with one true gem in it, church candlesticks |
| Undead | grave goods: old coins, an arm ring, a king's comb (an elf or a dwarf town may dislike who sells them) |
| Wolves | pelts, the finer the stronger the wolf; a warg's teeth |
| Boars | tusks, bristle hides |
| Spiders | silk by the skein (the weavers pay most), venom glands (the herb gardens do) |
| Gold ants | gold dust from the nest, amber-coloured wax |

- **The stronger the band, the finer the thing**, not more of them: a legendary one leaves one piece worth a story.
- **What a robbed cart carried is on the band that robbed it**: beat them, and it is yours to keep, or to take home for standing.
- The gold and gear of today's loot come down a little to make room; `tools/loot_stats.gd` measures it before and after.

## What the trial runs showed

`tools/trade_sim.tscn` with 32a's code, 6 worlds of each of the six presets, 120 days each, the first 30 left out. 15% of the
carts robbed:

| World | Settlements | Carts on the road at a time | Short | Enough | Plenty | Varieties repeated |
|---|---|---|---|---|---|---|
| Small | 11 | 3.7 | 31% | 26% | 44% | 1% |
| Medium | 19 | 5.9 | 35% | 24% | 41% | 3% |
| Large | 33 | 9.9 | 42% | 21% | 37% | 17% |
| Frozen North | 17 | 4.6 | 43% | 22% | 35% | 3% |
| Civilized | 31 | 11.0 | 24% | 30% | 45% | 18% |
| Wild Lands | 12 | 3.6 | 36% | 24% | 40% | 0% |

- **Every ware was made somewhere in all 36 worlds** (and in the first draft's 48), each by one place in twenty or more: the
  draft's fish, farms and mines were too common, and were evened out.
- **The carts matter**: with none, 82% of all wares are Short in a medium world, and nothing is ever at Enough.
- **Robbers matter**: in the first draft's medium world, Short went from 35% with no cart robbed to 44% with four in ten robbed.
- **The world presets come out different by themselves**: the Civilized is the best supplied, the Frozen North the worst.
- A settlement's levels change about once every two days (eight wares together): prices move between visits, not at every look.
- **Thrown out on the way**: people using a short ware at the full pace (half of everything ran out for good), and carts
  from the villages too (12 on the road in a medium world, too crowded beside its warbands).
- **With real warbands** (32b, 3 worlds a preset, nobody fighting them): of a hundred trips 10 to 24 are attacked and 6 to 13 robbed
  (medium 16 and 8), so the 15% above was a little dark. In a medium world 33% of the wares are Short, 24% Enough, 43% Plenty.
- **With burnt and held attachments** (32c, a band falling every third day): in a medium world a fire every 15 days and a place taken
  every 21, 1.4 in trouble at a time; None stays about 1% of all wares, and 11% of the settlements ask for goods at a time.
- **Through the seasons** (32e): in a medium world food costs x1.19 its usual in spring, x1.00 in summer, x0.74 in autumn and x1.16 in
  winter (step 31's rule: x1.25, x1, x0.8, x1.3), and a year's march costs a company of six what it did, within about half a gold a day in any season.

## The parts (a draft)

- **32a. The attachments and the levels** (done 2026-12-22, save version 58): chosen from the map, drawn in code beside their settlements, their tooltips;
  the stores and the four levels; `Supplies.price` and what is on sale from them; the market says each ware's level and
  why. The carts still work out of sight. A new save version.
- **32b. The carts on the map** (done 2026-12-22, save version 59; what was built is in the README, *The merchants' carts*): they travel, trade and are robbed; the caravan contract's caravan is one of them.
- **32c. Trouble** (done 2026-12-22, save version 60; what was built is in the README, *Trouble at the attachments*): attachments burnt and held, the news, the two new contracts.
- **32d. Gear by the wares** (done 2026-12-22, save version 61; its twelve icons to paint), and the 32 gifts of the peoples' own attachments.
- **32e. Seasons and balance** (done 2026-12-22): what is made by season, carts by season, `tools/march_sim.tscn` through a year against today's
  costs of supplies.
- **32f. Trade goods and valuables** (32f-1, all but the events, done 2026-12-22, save version 62; as built in the README and `Goods`): the goods and their markets, the loot of every enemy, their icons (a Gemini sheet for the
  owner, borrowed icons until then), the events about trade.

Later, not in this step: pictures by a settlement's wealth (15g) could read how well supplied it is.

## The owner's answers (2026-12-22)

1. **The carts are real, on the map**: "Yes, for sure."
2. **Warbands burn and hold attachments**: yes, "that would even open up a lot of options as well. Including contracts".
3. **The wares change gear too**, gently, as drafted.
4. **Trade goods**: yes; they open events in settlements, and **trade goods and valuables come as loot** from monsters and every
   enemy people (*Loot*, above).
5. **The company does not rob carts** in this step: it wants its own design.
6. **The peoples' own attachments**: yes, "try to diversify these, a lot. Not just a few" (*The catalogue*, above).
