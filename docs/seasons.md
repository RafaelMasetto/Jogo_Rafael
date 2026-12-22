# Seasons (step 31)

*Designed 2026-12-18, settled by the owner's answers of 2026-12-19 (below, *The owner's answers*). The numbers are first
guesses, to tune with `tools/march_sim.tscn` (step 30g) run across a whole year.*

The owner's ask (2026-12-18, from step 30's design): a year of seasons on the world map, changing foraging and hunting
(nothing in winter), how fast food spoils, the prices of food, the march (snow, mud) and the look of the map.

## What there is to build on

- **Time** runs only while the company travels or camps (`Game.time_days`, in days; the top bar says "Day 12, 14:00
  (afternoon)"). The campaign's **stages** turn at day 30 (Hard times) and day 70 (Dark times), or sooner with Glory.
- **Climate** is fixed per map cell (`WorldState.Climate`: temperate, snow, desert): the North is snow, the Desert sand,
  the rest temperate. **The map already has snow art for every terrain** (the North's: snowy ground, `forest_snow`,
  `hills_snow`, `mountain_snow`, frozen rivers drawn pale) and **battles already have a snow battlefield** (snowy trees
  and rocks, the Winter-born and Salt-boiler traits that feel it). Winter can reuse all of it: no new art is needed for
  snow.
- **Travel** costs by terrain (grass 1, forest 1.7, hills 2) and climate (snow 1.3, desert 1.2); roads 0.6. Rivers are
  impassable except at bridges and fords.
- **Supplies** (step 30): foraging and hunting at camp (`Game.land_yield`), spoiling days per kind (`Supplies.KINDS`
  "keeps"), stand-in food prices by settlement and region (`Supplies.price`).
- **Events** can already need things (`Events.holds`); a "season" condition is one more.

## The calendar

- **Four seasons of 60 days each** (the owner), one after another: spring, summer, autumn, winter; **a year of 240 days**.
  So a campaign's Early days and Hard times (day 30) both fall in its first spring, Dark times (day 70) come in summer,
  and **the first winter comes on day 180**: a test for a company that has grown, not for a new one.
- **The year starts in early spring** (the owner): the company sets out with the thaw.
- Each season has an **early, middle and late** third of 20 days, so the top bar can say "Day 12, early spring" and a
  change can come on gradually (the snow creeping south in winter's first third, the mud of early spring).
- The season comes from the day alone (the year always starts in early spring), so a save needs nothing new.
- **Shown**: the top bar's day reads "Day 12 · early spring" with the season's mark; its tooltip says what the season
  does now (the march, the land, food, what is coming); the journal notes each new season ("Winter has come: the
  roads are white, the rivers of the North are frozen").

## What each season changes

| | Spring | Summer | Autumn | Winter |
|---|---|---|---|---|
| **March** | **mud** off the roads: grass and forest cost +25%; fords run high (twice as slow) | normal; the **Desert** +20% (heat) | normal | **snow** over the temperate land: it travels as snow does (+30%); the North +20% more |
| **Rivers** | fords high | | | the North's rivers **freeze** and can be crossed anywhere (the owner); the others do not |
| **Foraging** | 1 a night (shoots, nettles) | 1 or 2 | 2 (nuts, berries, the harvest's leavings) | **nothing** |
| **Hunting** | as now | as now | +1 a hunter (the deer are fat) | **nothing** (the owner's words) |
| **Food spoils** | as now | **faster**: fresh meat, bread, roots and berries keep a day less | as now | **slower**: fresh things keep twice as long |
| **Food prices** (since step 32e by what is made in each season, `docs/trade.md`; the numbers are 31b's, which it was tuned to) | **dear** (x1.25: the stores are low before the harvest) | as now | **cheap** (x0.8: the harvest is in) | **dear** (x1.3) |
| **Camp** | | | | **cold nights**: mood -1 each night in camp unless Winter-born (the inn is warm) |
| **Battles** | | | | on temperate land, fought **on the snow battlefield** (Winter-born and Salt-boiler feel it) |
| **Map** | greener, wet | the base look | golden-brown tint | the **snow art** over the temperate land; rivers in the North pale and frozen |

Winter is **harsh** (the owner): all of the above. Snow comes **gradually** (the owner) in winter's first third: the North's snow line creeps south over the temperate land (cells
nearer the North first), and melts back the same way in early spring, so the map is not all white in one night.

The **Desert** has no snow: its winter is mild (no heat penalty, foraging still nothing), its summer harsh (the march
+20%). The **North** is snowy all year as now; its winter is harsher still.

## The world in the seasons

- **Warbands** (yes, as drafted: the owner): in winter fewer bandits and orcs roam (they sit in their camps) and **more wolves and undead** (hungry
  packs, the long nights); in summer more of everyone. A weight per faction and season in the spawns.
- **Events by season** (the owner: tag them now, new ones later): a "season" condition for events. Existing ones get
  one where they belong (the harvest home in autumn, the wolves at camp more in winter). New seasonal events in a batch
  of their own after step 31, from the creature research: **Perchta** and her
  procession in winter, the **Poludnitsa** (the noon wraith of the fields) in summer, a spring flood, a winter village
  begging for food.
- **Contracts**: caravans and escorts fewer in winter (the roads are bad), more in summer and autumn (the harvest goes
  to market) (done with step 32e).

## Parts (a draft)

- **31a. The calendar and the look** (done 2026-12-19): the season from the day, the top bar and its
  tooltip, the journal's new season, the map's snow over the temperate land in winter (reusing the snow art, coming and
  going gradually) and the tints of spring and autumn, winter battles on the snow battlefield.
- **31b. The land and food** (done 2026-12-19): foraging and hunting by season, spoiling by season, food prices by season.
- **31c. The march** (done 2026-12-19): mud, snow, high fords, the Desert's heat, the North's frozen rivers.
- **31d. The world** (done 2026-12-19): warbands by season, events tagged by season, cold camps.
- **31e. Balance** (done 2026-12-19: the numbers held, see the todo's *Done*): `tools/march_sim.tscn` through a whole year; the first guesses tuned.

## The owner's answers (2026-12-19)

1. **A season is 60 days** (a year of 240): not the draft's 30.
2. **The year starts in early spring.**
3. **Winter is harsh**: snow over the temperate land, the march slower off the roads, food dearer, battles on the snow
   battlefield, cold camp nights (mood -1, not the Winter-born, not at the inn); no foraging or hunting.
4. **The North's rivers freeze** in winter and can be crossed anywhere; the others do not.
5. **Warbands change with the season**, as drafted.
6. **Events**: a season condition and the existing ones tagged now; new seasonal events in a later batch.
7. **Snow comes gradually**, creeping south in winter's first third and melting back in early spring.
