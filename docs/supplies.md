# Supplies: food, tools and medicine (step 30)

The owner's ask (2026-12-17): "we don't have simple things like tools, food, medical supplies. Those are core systems for
these kinds of games... we need to build on it at some point". Today the company has only gold and the stash of gear:
wounds heal by themselves (faster at camp, with a Herbalist), injuries heal with time, worn armour is mended a little each
day for free, and nobody eats. This step makes the road cost something besides wages.

**The design** (2026-12-18), from the owner's four choices of that day and their answers to its questions (at the end):

1. **Both counters and stash items.** Supplies are real things in the stash (a sack of grain, a side of salt pork, a
   tool roll, a bundle of bandages), bought, sold, looted and carried like gear, and the company always sees **three
   counters** that add them up: food, tools, medicine.
2. **Hunger is harsh**: mood, then health, then desertion and death.
3. **Tools and medicine replace what is free today**: no tools, no mending on the road; no medicine, wounds heal at half
   speed and injuries do not heal outside a settlement.
4. **What the company can carry grows with its size**, and a pack mule or a cart raises it (and slows the march).

The numbers below are a first guess, to be tuned in the balance part. The owner's answers to the design's questions are at the end.

## The three supplies

Each supply is counted in **units**. A stash item holds a number of units and shows how many are left on it ("Salt pork,
14 of 20"). The counters are the sums: **Food 86** (with "9 days" beside it: the units divided by what the company eats
a day), **Tools 24**, **Medicine 11**. Hovering a counter says what it is, how many days or uses it is worth, where it
comes from, what spends it, and what happens at zero (step 21's rule).

### Food

- **Eaten each day**: 1 unit per member of the company at midnight, also for the people of an escort walking with it (a
  merchant eats too). A prisoner of a rescue on the way home: 1 too. Members away (step 15c) do not eat.
- **The kinds**, each its own stash item, its own price and how long it keeps:

  | Item | Units | Keeps | Where | Note |
  |---|---|---|---|---|
  | Bread and cheese | 10 | 5 days | villages, towns | cheapest, spoils fast |
  | Sack of grain (porridge) | 30 | 40 days | villages, castles | cheap and heavy |
  | Salt pork | 20 | 60 days | towns, cities | dearer, keeps |
  | Dried fish | 20 | 60 days | coastal and river settlements | |
  | Hardtack | 25 | 120 days | cities, castles | dear, light, keeps forever |
  | Game (fresh meat) | 10-20 | 3 days | hunting, foraging, events | free, spoils fastest |

- **Which is eaten first**: what spoils soonest, shared across the kinds for variety (above). Food past its days **spoils**: the item turns to "spoiled" and is thrown
  out at the next midnight (a log line).
- **Variety** (the owner, 2026-12-18: "the more, the better the mood lifting; low variety should also drop mood"): each
  midnight the company counts the kinds of food it ate over the **last three days**, and everyone's mood moves by it:

  | Kinds in three days | Mood each midnight |
  |---|---|
  | 1 | falls (more than a little: porridge, porridge, porridge) |
  | 2 | nothing |
  | 3 | rises a little |
  | 4 | rises more |
  | 5 or more | rises the most (a feast on the march) |

  Each midnight the company eats **one unit of a different kind per member where it can** (spoiling first, then the
  kinds it has eaten least lately), so a stash with several kinds gives variety by itself. The food counter's tooltip
  says how many kinds the last three days had and what it does to mood. It makes buying more than the cheapest worth
  something, and gives the loot's and hunting's food a value of its own.

### Hunger (harsh, the owner's choice)

A day ends **hungry** when there is not enough food for everyone. Then, for everyone who did not eat (the food that is
left is shared out in the company's order, as wages are paid):

| Hungry days in a row | What happens |
|---|---|
| 1 | mood falls sharply (as an unpaid day, Mood.UNPAID); no healing of wounds that day |
| 2-3 | the same, and each starts a battle already tired (step 19's fatigue, a share of it built up before the first turn, so less Initiative) |
| 4-6 | the same, and loses 10% of max HP each midnight (down to 1 HP, never below) |
| 7+ | the same; at 1 HP, a chance each midnight to **die of hunger** (a log line, a grave like a fallen one); anyone Ready to quit **deserts by themselves** in the night, with no event to keep them (step 15c's event is skipped) |

Eating again stops it at once; the count starts over after a full day fed. The top bar's food counter turns red at fewer
than 2 days left, and a log line warns once at 2 days and once at 0.

### Tools

- **What spends them**: mending worn armour, weapons and shields on the road (step 20a's wear). Today the company mends
  MEND_PER_DAY points a day for free (more at camp); from now on **each point mended on the road costs tools** (1 unit
  for every 10 points: the design's first guess was 5, raised in 30c because a camp mends 8 points a piece a day), and with no tools **nothing is mended** outside a smith. The smith in town still
  mends everything for gold, with no tools.
- **A Blacksmith** in the company (the background, step 22) mends twice as much for the same tools.
- **The kinds**: Tool roll (10 units: hammers, rivets, awls, thread), Smith's kit (25 units, dearer, towns and cities),
  Scrap iron (5 units, from loot: broken gear).
- **Later uses** (not in this step unless the owner wants them): building a fortified camp before a night ambush,
  repairing a caravan's wagon in an escort event, a ladder for a lair's wall.

### Medicine

- **What spends it**:
  - **Wounds** (lost HP): healing on the road and at camp spends medicine, 1 unit for every 10 HP healed (a first guess).
    With no medicine, wounds heal at **half speed**. The inn still heals everyone at once for gold, with no medicine.
  - **Injuries** (step 20's lasting injuries): each day an injury heals on the road costs 1 unit; with no medicine,
    **injuries do not heal outside a settlement** (in a settlement, a night at the inn or the surgeon treats them as
    today).
- **A Herbalist** (step 22b) makes medicine go twice as far (today they make healing faster: that stays, so the Herbalist
  is worth more, not less). **A Monk** (the background): the same for injuries? (Left out in 30d: the owner can ask for it.)
- **The kinds**: Bandages (10 units, cheap, villages and towns), Herbs and salves (15 units, villages, forest regions),
  Surgeon's chest (30 units, dear, cities and castles).

## Carrying (by company size, the owner's choice)

- Every stash item of supplies has a **weight**; gear does not count (the members wear and carry their own).
- **The company can carry** 15 weight for each member (a first guess), plus **a pack mule** (+40) or **a cart** (+120),
  bought in villages (the mule) and towns (the cart); one of each at most. They are shown on the Company screen.
- **Over the limit**, the march is slower (step 13's travel pace: -10% for every 10% over, at most half pace), and the
  top bar says so. Nothing is thrown away by itself.
- **The mule and the cart are in this step** (30e, the owner, 2026-12-18). They can be lost: a fled battle may lose the cart (an event), a sacked or ambushed night may take
  the mule. Their upkeep: a little food a day (the mule 1, the cart's horse 2).

## Where supplies come from

- **The market** (**since step 32a the prices follow the settlement's wares**, `docs/trade.md`; what follows is step 30's rule):
  every settlement sells the kinds its kind and region make (the tables above). **The prices are a stand-in for now**: the owner (2026-12-18) plans for settlements to have **attachments** later (step 32: farms, mines, mills,
  fisheries, herb gardens...) that decide what each produces, and that, with **trade** between them, will decide what
  things cost. So 30a puts every supply's price behind one function of the settlement and the kind
  (`Game.supply_price(town, kind)`), with a first rule by settlement kind and region that step 32 replaces: food cheaper in villages and farm regions, tools in towns and mining regions, medicine in cities; a
  **sacked** settlement sells no food and asks double for what is left; a town under a long siege (a defense contract) the
  same. Selling supplies back: half price, as gear.
- **Loot**: a won battle leaves some of what the enemy carried: bandits and deserters food, orcs meat (fresh), goblins
  scrap iron, the undead nothing. In the loot window as items.
- **Hunting and foraging** (30f-1: foraging is automatic in camp, the night is the work): a night at camp in a forest or hills region with a **Hunter** in the company (or a **Poacher**)
  brings game; foraging (a camp choice, an hour's work) brings a little food in farm and forest regions, nothing in
  desert or swamp. The game has no seasons yet: foraging goes by region only until **step 31, seasons** (the owner,
  2026-12-18), which will change it (and the spoiling, the prices, the march).
- **Events** (30f-2): some of the fifty-two events pay in supplies; new events about them: a farmer's cart to buy cheap, a
  smuggler's medicine, a spoiled sack, rats in the grain, a starving village begging for food.
- **The negotiation table** (30f-3: salt pork for every mouth and day, at most 120, and bandages; kindly and proud
  givers grant it to a plain ask, a sacked settlement never; step 28c already read "supplies"): the giver adds a supply grant to the contract (food for
  the march, or medicine), given at signing.
- **Contracts that pay in supplies** (30f-3): half a village's offers, escorts aside, pay a third in grain and herbs
  worth as much at market price.

## The windows

- **Top bar**: the three counters (food with its days, tools, medicine), each with its tooltip, red when low.
- **Company screen and stash**: supply items in the stash with their units left, their days to spoil, their weight; the
  carried weight against the limit; the mule and the cart.
- **Market**: a *Supplies* section beside the gear, by kind, with buy 1 / buy many.
- **Camp**: a line for what the night will eat, mend and heal, and what it will cost in supplies; Forage and Hunt.
- **Art**: one icon per supply item, the three counters' icons, the mule and the cart: a Gemini sheet (prompts by Claude,
  painted by the owner).

## The parts (a draft)

- **30a. The supply items and the counters**: the kinds in GameData, the stash entries with units and spoiling, the three
  counters and their tooltips, the market's Supplies section, prices by settlement and region; the save (a new version,
  older saves start with a few days of food and some tools and medicine).
- **30b. Food and hunger**: eating at midnight (escorts too), spoiling, hunger's stages, death and desertion by hunger,
  the warnings.
- **30c. Tools**: mending on the road spends tools; none, no mending; the Blacksmith.
- **30d. Medicine**: healing spends medicine; none, half speed and injuries stay; the Herbalist.
- **30e. Carrying**: weights, the limit by company size, the mule and the cart, the slower march.
- **30f. Where they come from**: loot, hunting and foraging, events, the negotiation term, contracts paid in supplies.
- **30g. Art and balance** (done 2026-12-18: the icon prompts; foraging 1 or 2, hunting 4, after `tools/march_sim.tscn`): the icons (Gemini), balance runs of a month's march (how much a company spends on food
  against its wages), the tuning of every first guess above.

## The owner's answers (2026-12-18)

1. **Variety**: yes, and the more kinds the better the mood; low variety drops it (the table under *Food*).
2. **Death by hunger**: after a week, as written; sooner would be far too harsh.
3. **Desertion by hunger**: the event that keeps them is skipped, as written.
4. **Tools and medicine at zero**: exactly as written, no first-month grace. **Difficulty settings** will come later and
   decide, among other things, how many supplies a new company starts with (30a gives a fixed start for now, behind one
   constant that the settings can take over).
5. **The mule and the cart**: in this step (30e).
6. **Seasons**: wanted, as a step of their own (**step 31**), after this one.
7. **Prices**: they will depend on much more later: settlements will have **attachments** that decide what each produces,
   and that, with **trade**, the cost of things (**step 32**). For now a stand-in rule by settlement kind and region,
   behind one price function (*Where supplies come from*).

The design is settled for 30a to start.