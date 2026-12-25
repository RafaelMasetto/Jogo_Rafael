# The world map, made rich (step 41)

The owner, 2026-12-22: "We need to actually improve our map A LOT. It's still way too bare bones. We need loads of new tiles for everything. Mountains must be
improved A LOT, with LOADS of new tiles. We need swamps, we need forest tiles to work well and seamless. Everything." And, the same day: Gemini
for the map too, in place of PixelLab, if it works as well.

**The first try holds** (2026-12-23: `art_source/gemini/world_map/layout.png`, made by `tools/world_map_layout.py`). **It is in the game since 2026-12-24** (41b, 41c and 41e; `LandPainter`, the README's *World map art*).

## Why it looks bare today

| | Pictures now | What the eye sees |
|---|---|---|
| Mountains | 2 temperate, 2 desert, 1 snow, each one tile wide | the same cone again and again, in rows, with grass between: no range, no size |
| Forests | 3, 3 and 2, one a tile | an orchard: a clump, a bare tree, a clump, the grass showing round each |
| Hills | 1, 2 and 2 | the same loaf on every tile |
| Open ground | one 32-pixel tile a climate, repeated | a wallpaper; nothing ever stands on it |
| Swamps | none | |
| Shores, rivers, roads | one tileset; lines drawn in code | smooth, empty |

**More tiles alone would not mend it.** The fault is one picture to one tile. So the way of drawing changes first.

## How it will be drawn: pieces of many sizes over a ground of their own

1. **A ground under each terrain**: bare rock under the mountains, dark needle-strewn floor under the woods, black bog under the swamps. Each is one big even
   painted patch that repeats without a seam, laid over the moor through a ragged edge. **Grass never shows between two peaks or two trees again.**
2. **Pieces are not tiles.** They stand anywhere, overlap across the tiles' edges, and are drawn from the back to the front. Nothing has to match an
   edge, so nothing can fail to: that is what makes it seamless.
   - **Mountains by size**: massifs three tiles wide in the heart of a range, ridges and peaks round them, crags and scree at its rim, so a range rises
     from its edge to its middle. The largest are placed first where they fit; the rest fills in. A lone mountain tile gets a peak, never a massif.
   - **Forests tree by tree**: four to six single trees and small clumps to a tile, close enough to close the canopy inside, thinning to bushes and
     single trees at the rim. A wood has its own mix (firs, broadleaf, half dead), which changes slowly across the map.
   - **Hills** in several sizes, low ones at the rim, running together.
   - **Continuity** (the owner, 2026-12-23): a range is one family of rock, so near each other that each peak stands on the last one's shoulder and hides its foot; side valleys run up into it; **between any two lands there is a third** (stones and firs between hill
     and rock, scrub between wood and grass, reeds and alders round a bog); and **one height lies under everything**, which lights whole flanks together, tints the turf as it climbs and whitens the crest.
3. **The open land gets things on it**, a few to a screen: boulders, gorse, a lone tree, a standing stone, a ruined wall, a wayside shrine.
4. **The map stays the same from one look to the next**: every choice comes from the tile and the map's seed, as today, and nothing is saved.
5. **What must be read stays readable**: roads, settlements, lairs, tokens and rings above it all; a road through the woods vanishes under the trees
   as now, and a river tile stays clear.

It is drawn once into a picture when the map opens (and when the snow line moves), so many more pieces should cost no frames; to be measured on the work PC's weak
card.

## Swamps, a new terrain

**In the game since 2026-12-24** (41d; the README's *Swamps*). Two things differ from the suggestion below: mud costs a second tile's AP (two, not one: the same rule as a web, which the routes and the AI already know), and spiders and the undead have no footing of their own in it.

Suggested, for the owner to change:

- **Where**: low wet land by lakes and slow rivers, and never by a road's city. In the temperate lands and the North (there a frozen bog); none in the
  desert. New maps only: an old save keeps its land.
- **Travel**: slower than a hill (2.4 times open ground); a road or a track over it is a causeway, at a road's speed.
- **Fighting there**: a battlefield of its own, pools nobody stands in and mud that costs one AP more to leave.
- **Who and what lives there**: spiders and the undead like it; the bog-cutters, the bog-iron diggers and the eel weirs stand by it (`Attachments`); later the creatures
  of `docs/creature_research.md` that belong to it.
- **Settings**: a share of its own beside forests, mountains and water.
- It bumps the save version, as a new terrain value.

## The parts

- ~~**41a. The first try**~~ Done 2026-12-23: the pieces join, and the owner has painted all eleven pictures. (the owner paints, `art_source/gemini/world_map_1_prompts.md`): five pictures, the mountains' largest and smallest, the firs, and the two grounds under them.
  Claude cuts them and lays out a range and a wood, to look at beside today's. **Nothing more is painted until these join.**
- ~~**41b. The new drawing**~~ Done 2026-12-24. In the game: the grounds under the terrains, the pieces of many sizes, the order from back to front. It can be built with today's pictures while the first
  ones are painted.
- ~~**41c. The big set**~~ Done 2026-12-24, all six regions at once (the owner, 2026-12-23: perfection in quality and variety): `art_source/gemini/world_map_2_prompts.md`, 49 pictures, a land of its own for each of the six regions: great mountains, peaks and crags, woods,
  hills, landmarks, grounds; the Heartlands first. With it the map picks its pieces by **region**, not only by climate.
- ~~**41d. Swamps**~~ Done 2026-12-24: the terrain, its travel, its battlefield, its pictures.
- ~~**41e. The snow and the desert** in the game~~ Done 2026-12-24, with 41b. Winter's snow lies on the temperate lands' own pieces (a shader), not on pieces of the North.
- ~~**41f. Water and ways**~~ Done 2026-12-24, but for the bridges, which wait for their two sheets (`world_map_4_prompts.md`): shores with reeds, rocks and beaches, rivers with banks, roads with ruts, milestones and verges, bridges by region.
- ~~**41g. Every settlement its own**~~ Done 2026-12-25, as far as painted (the owner, 2026-12-24: "each settlement might even feel rather unique"): a base picture of its region or people and round it a handful of parts, picked by its place, the seed, the water, its people, its places and its wealth; four looks of each lair, by its land; a picture for each of the 56 attachments. To paint: `art_source/gemini/world_map_3_prompts.md`, 21 sheets, whose head says how they are composed.
- **41g. Settlements, lairs, attachments and tokens** in the new hand, each with more than one look; with the attachments' pilot (`map_pilot_prompts.md`).
