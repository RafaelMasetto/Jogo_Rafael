# What a settlement has: its houses (step 42)

The owner's ask (2026-12-23): a settlement's facilities are drawn at random. Every one has the simple things, a main market with supplies and low-grade gear; the rest
(armor, weapons, a kennel, a church, training grounds, an alchemist...) differs from place to place. Bigger settlements have more, and wealth gives more room. A house that deals in
one thing pays or sells better than the common market: monster parts, for one.

**The main lines are settled with the owner** (2026-12-23, the answers at the end); the numbers are first guesses. **42a is in the game** (2026-12-23, save version 68): the draw, the front page, asking the way. Of the drawn places the surgeon, the kennel (43a), the four arms shops (**42b**, 2026-12-23, save version 70), the church, the bathhouse and the alchemist (**42c**, 2026-12-24, save version 73), the trophy house, the merchants' hall, the goldsmith, the stables and the training ground (**42d**, 2026-12-24, save version 74) have a window; since **42e** (2026-12-24, save version 77) wealth moves, and places open and shut with it; with **42f** (2026-12-24, save version 78) the fighting pit has its window, and all fifteen are in the game; the others are drawn, saved and not spoken of.

*In this file a "house" is a facility: a building with a trade of its own, and a window of its own. In the code and on the screen it is a **place** (`Facilities`): the game's houses are the noble families.*

## In short

1. **Every settlement keeps the basics**, by its kind. Nobody is ever stuck for food, a bed or work.
2. Above them it has **room for a few houses**, drawn at random when the world is made. How many depends on its kind and its **wealth**.
3. The draw leans on the land and the people: a mine makes an armourer likely, never certain. Two campaigns never have the same map of shops.
4. **The company learns what is where** by going there, or by asking in a tavern.

What it should feel like: "the only good armourer we know is in Hrafnheim, four days north, and there is a kennel on the way".

## How it is today

- The kind of settlement decides everything: a smith in every town and city, a surgeon everywhere but the villages, grades of gear by kind (`Town.MARKET_GRADES`), heavy body armor in cities
  and castles only (35c). Two towns differ only in stock, attachments and gifts.
- Settlements have no wealth. What comes nearest is the store of each ware (32a).
- Everything stands in one long window (`WorldHUD.show_town`). It has no room for ten more services: the window has to change first.

## The basics

| Kind | Always there |
|---|---|
| Village | tavern, inn, common market, contract board |
| Town | the same, and a **smith** who mends |
| City | the same, a smith and a **surgeon** |
| Castle | quartermaster, the house's surgeon, contract board |

- **The common market** sells supplies, trade goods, clothes, plain arrows and bolts, and **Common** gear, whatever the settlement. **Now and then something better** (the owner: extremely rare and often pricey): about one visit in twelve a
  single Quality piece, far more seldom a Professional one, at one and a half times its price elsewhere. It buys everything, as today.
- **The quartermaster** of a castle keeps today's stock: arms are what a castle is about.
- **The smith mends and sells nothing**: armor, weapons and shields alike, everything worn, in one button, as in the game today. The *weaponsmith* and the *armourer* below are shops, drawn by chance; they sell, and mend nothing. Sending the player to three shops to
  mend one fighter would be a chore, not a choice.
- The gifts that stand in for a smith or a surgeon (32d) work on.

## Wealth, and room for houses

Four words, as with the wares:

| | Poor | Getting by | Well off | Rich |
|---|---|---|---|---|
| Village | 0 | 0 | 1 | 2 |
| Town | 2 | 3 | 4 | 5 |
| City | 4 | 5 | 6 | 7 |
| Castle | 1 | 2 | 2 | 3 |

- **It begins** from the attachments, the ways that meet there and a throw of the dice.
- **It moves slowly**, looked at every 20 days (a third of a season). Up: merchants' carts that arrive, wares in plenty, contracts done for the place. Down: a sack, a burnt or held attachment, robbed
  carts, wares it lacks. One step at a time.
- **Up a step**: a new house is built, open 20 days later, and the taverns talk of it. **Down a step**: the newest house closes its shutters, and opens again if things mend. So the company's own contracts
  build a town up, and it shows.
- Wealth also raises the grades its houses sell (below).

A world with 2 cities, 4 towns, 9 villages and 4 castles gets about 35 houses, so each of the fifteen kinds stands two or three times on the map. (As built, over 18 worlds: 19 settlements in a hundred are poor, 47 getting by, 27 well off, 7 rich; every kind stands in every world; half the towns have a surgeon.)

**Fairness, over the dice**: every kind stands at least once in the world; no settlement has two alike; the settlement where a campaign starts has a weaponsmith or a leatherworker.

## The houses

### Arms

| House | What it does | Where | Likelier with |
|---|---|---|---|
| **Weaponsmith** | swords, axes, maces, daggers, spears, polearms, Quality and up | town, city, castle | a mine; dwarves |
| **Armourer** | mail, plate, metal helms and shields; the only house with heavy body armor, and that in cities and castles only, as now | town, city, castle | a mine; dwarves; the Heartlands |
| **Leatherworker** | leather, hide, gambesons, hoods, boots, gloves; light and medium armor, later coats for pets | any but castles | a tannery, weavers |
| **Bowyer** | bows, crossbows, great quivers, throwing weapons | any | woodcutters; elves, the winged |

Each lays out 4 to 7 pieces of its own trade. Grades: Quality always, Professional when Well off, the late game's gear when Rich (from Hard times on, as now). **Prices stay as they are**: gear is dear to buy, and
looting is still the way to arm (the owner's rule).

### Body and soul

| House | What it does | Where | Likelier with |
|---|---|---|---|
| **Surgeon** | as today; a basic of cities and castles, a house in towns and villages | village, town | a herb garden |
| **Church** | a **blessing** for the next battle (Resolve, more against the undead); a mass for the fallen, which mends the mood after a death; alms, which raise the standing. Its look and name are the region's own: a church, a stave hall, a stone circle, a temple | any | the Heartlands, the South |
| **Bathhouse** | mood and rest for the whole company, for a price a head: an evening, not a night | town, city | the South, the Desert |
| **Alchemist** | flasks for the *usable* slot, which holds only quivers today: an oil that makes a blade poison, a smoke pot, a fire pot, a waking salt. Buys venom glands and scent glands dear | town, city | a herb garden; the Desert |

### Men and beasts

| House | What it does | Where | Likelier with |
|---|---|---|---|
| **Training ground** | a member stays some days and pays: experience, up to the company's best level less two; or **learns anew**, every skill point back (the code can do it already, `Combatant.reset_skills`, and no button does) | town, city, castle | castles |
| **Kennel** | war dogs and the region's own beasts, their collars and coats, care for wounded ones; buys tamed beasts (`docs/pets.md`) | any | herds; the North, the East |
| **Stables** | the mule and the cart at any time, and bigger ones: an ox wagon, a pair of pack ponies | any | herds; centaurs |

### Money

| House | What it does | Where | Likelier with |
|---|---|---|---|
| **Trophy house** | deals in monster parts: **half again the common market's price** for whatever beasts leave (as the makers of a ware pay today for theirs; not both together); and **orders**, "three venom glands by day 40", for twice. Later makes things of them | town, city | wild land close by |
| **Merchants' hall** | more kinds of trade goods, bought and sold; tells the wares' levels and the prices of the settlements its carts go to | town, city | where ways meet |
| **Goldsmith** | the best price for valuables that people and the dead leave; sells accessories, Quality and up | town, city | wealth |
| **Fighting pit** | a bout for a wager, one fighter against one, nobody dies of it; dogs too | town, city | the South, the East |

That is fifteen. **Kept for later**: a mapmaker (marks lairs), a hiring hall (recruits with levels), a moneylender, a black market (for companies of low standing), an antiquary (grave goods without the
offence); and the company **paying for a house** of its choice in a settlement that honours it, a use for late gold.

## The window

The long page becomes a **front page**: the picture, the standing, the wealth, news and contracts, and under them a street of tiles, one a house, each with its icon, name and a line of what is worth knowing ("3 to
heal", "Mail hauberk, Professional"). A tile opens its house's own window. A shuttered house shows grey, with the day it opens.

On the map, a settlement's tooltip lists the houses the company has seen. For the others it says "not visited yet". In a tavern, **asking the way** names the nearest house of a kind you choose.

## Saves and co-op

Bumps the save version. An older save draws its houses from the world's seed and the settlement's place, so loading twice gives the same ones; nothing bought is lost. No dice of the battle's are touched. The visiting player's PC gets the
houses with the rest of the settlement (40e).

## To paint

One sheet of 15 icons (5 by 3), and a picture for each house's window, 16:9 (fifteen). Until then a house shows the settlement's picture. **Written and in the queue** (`art_source/gemini/settlement_places_prompts.md`): the icons on two sheets, and the pictures of the inn, the smith and the surgeon; the others' come with the step that builds each.

## The parts

- ~~**42a. The draw**~~ (done 2026-12-23): basics, wealth (standing still), houses drawn, the front page and its tiles; the smith and the surgeon moved into it; the map's tooltip.
- ~~**42b. The four arms houses**~~ (done 2026-12-23), and the common market down to Common. As built: a poor settlement's shops sell Quality like one getting by; the leatherworker and the bowyer sell Common too, their kinds being few. **What a company finds**, over 8 worlds with a
  visit every three days (`tools/shop_sim.tscn`), before and after:

  | Pieces offered by | day 20 | day 60 | day 90 |
  |---|---|---|---|
  | Quality | 8 → 17 | 18 → 40 | 24 → 55 |
  | Professional | 6 → 10 | 15 → 20 | 19 → 30 |
  | Masterwork | 0 → 0 | 3 → 5 | 9 → 8 |

  About twice the choice, in fewer doors, at the same prices: what a company can *buy* is still set by its gold (a Quality weapon is about 600, some 750 gold saved by day 20 with ten people by 44c's numbers). To weigh in play.
- ~~**42c. Body and soul**, with the first flasks~~ (done 2026-12-24). As built: the blessing is Resolve alone, +8 and +15 against the undead, 8 gold a head, for one battle; alms count for more in a poor place; the bath also takes away the night watch's tiredness; the four flasks are used up, unlike the quivers; the AI never spends the
  company's. Fire and smoke spare nobody. **To weigh in play**: whether anyone buys the oil at 70 gold for a small fight, whether smoke saves a company that must retreat.
- ~~**42d. Money, stables, training**: the trophy house and its orders, the merchants' hall, the goldsmith~~ (done 2026-12-24). As built: an order is twice a thing's worth, all of it or nothing, and binds nobody; the hall always has what is made hereabouts, or the plain market was the better place to buy (its first draw, from anywhere, earned 60
  gold a trip against the market's 78; now 107 on average against 95); the goldsmith sells Common jewels too, there being three a grade; a stay at the training ground is one level at a time. The trophy house does not make things of the parts yet. **To weigh in play**: whether a level for 86 gold and three days is too good a bargain early on.
- ~~**42e. Wealth that moves**: houses opening and closing, the talk of it~~ (done 2026-12-24). As built (`Fortunes`; the numbers in the README): points weighed every 20 days, 5 for a step; what it costs to live in each kind of settlement is set so that, left alone, about as many sink as rise, and its land pulls it back to what it was; the last of a
  kind in the land never shuts; a place that had shut opens again in 5 days, a new one in 20. A step somewhere every 14 days on a medium world; a company's contracts make the settlements it works for rise about three times as often. The map tells what the company saw or has heard, no longer what is there. **To weigh in play**: whether anybody notices
  that their contracts built the kennel, whether a favourite armourer's shutters are a story or a nuisance.
- ~~**42f. The fighting pit**~~ (done 2026-12-24). As built (`Pit`; the numbers in the README): a bout is a real battle in a ring, one against one, with blunted edges; the opponents go by the company's best (a level below, as good, two above) and the best of its animals; the house's odds come from the two fighters' numbers, fitted on bouts between AIs,
  and it keeps a tenth. An animal goes in alone, its handler at the rail; the monsters of 43e are not let in. **To weigh in play**: whether a player beats the AI so surely that the pit is a purse (the odds do not know who plays), whether three bouts in six days are few or many, whether a bout is short enough to be worth it.

The kennel came with the pets (43a, done 2026-12-23).

## The owner's answers (2026-12-23)

1. **The common market drops to Common gear**: yes, with something better extremely rarely, and dear.
2. **Smith and surgeon always there?** Yes: a smith in every town and city, a surgeon in every city and castle; elsewhere drawn.

Not answered in so many words, and going ahead as suggested unless the owner says otherwise: the company discovers what a settlement has, by a visit or by asking in a tavern; houses open and close slowly, by wealth; the fifteen kinds as listed.
