# The world map, part 3: what stands on the land (2026-12-24)

The owner: "let's increase variety even more then. That includes settlements, attachments, Lairs, anything." The land itself is painted (parts 1 and 2, 60 sheets). On it stood **one** village, town, city and castle a region, **one** picture for each kind of lair in the whole world, and 8 of the 56 kinds of attachment; the settlements are PixelLab's, coarser than the land.

**Twenty-one sheets, 312 pieces:**

| Sheets | What | Pieces |
|---|---|---|
| `settle_<region>` (6), 3x3 | row 1 three villages, row 2 three towns, row 3 three castles | 54 |
| `cities_a`, `_b`, `_c`, 2x2 | two cities a region: Heartlands and North, West and East, South and Desert | 12 |
| `settle_peoples`, 4x4 | a row for each people: two villages, two towns | 16 |
| `parts_<region>` (6), 5x5 | what stands round a settlement and makes each its own: houses, gates, work, faith, fortune | 150 |
| `lairs_a`, `_b`, 4x4 | a row for each kind of lair: two for the temperate lands, one in snow, one in the Desert | 32 |
| `attach_regions`, `attach_dwarf_elf`, `attach_winged_centaur`, 4x4 | the 48 attachments that borrow another's picture | 48 |

**When they are in** (Claude, with 41g): cut on their own 256-pixel grid like the land's sheets (`tools/world_map_layout.py`, `pieces`), magenta out; a settlement's look picked by its place and the map's seed, never saved; a people's own look where `Town.favored_race` says so; the castles' flag turned into the house's by the marker colours (`BANNER_MARKERS`: snap the red to ff0000, the yellow to ffff00);
an attachment by its id (`Attachments.PLACES`). They can go into the game before the new land does.

**Five of the first ten came with pixels far finer than the map's grid** (2026-12-24: West, East, Desert, the regions' attachments, the first lairs; the firsts in `world_map/first/`), splendid but unusable beside the land: they are drawn again over themselves shrunk to the grid (`world_map/refs/<name>_256.png`). The paint queue measures it now and says so while the chat is open.

<!-- paint-style: true pixels -->
> **True pixel art, perfectly crisp.** The whole picture is **one small pixel picture, exactly 256 pixels wide and 256 pixels high, enlarged without any smoothing**: every one of its pixels is a big flat square of one colour, all the
> same size, on one single grid. No soft edges, no blur, no glow, no gradients, no anti-aliasing, no shades between two neighbouring colours, no detail finer than one of those pixels, no JPEG smears. Shapes are placed by hand,
> pixel by pixel, as a master of 16-bit strategy games would: clear planes of light and shade in three to five flat tones, texture made of deliberate small strokes, a dark outline one pixel thick only where a thing meets the background.
> **Small things are made simpler, never finer**: a twig, a rope, a spoke, a rib, a rag is one whole such pixel wide; a wall is a few dark strokes, not every stone; leaves are clumps of pixels, never single leaves; what would need a smaller pixel is left out.

<!-- paint-style: standing things -->
> A sheet of separate small places for the world map of a grim, low-fantasy mercenary game. **One view for all**: from above at an angle, as a bird sees the land it flies over, each turned a little to the lower left, so that we see its roofs and its front. **One light for all**: cold daylight from the upper left; left faces lit, right faces dark. Muted, weathered colours.
> Worn, crooked, patched, lived in; nothing bright, lush, cute, clean, toy-like or neatly symmetrical.
>
> The background, in every cell and between them, is **one flat, pure magenta (#FF00FF)** and nothing else: no ground plane, no lawn, no cast shadow, no mist, no grid lines. Nothing on the pieces is pink, purple or magenta. Each piece is **whole**, in the middle of its own cell, touching no edge and no neighbour, on **its own small ragged patch of trodden ground**, hardly wider than itself, whose
> edge breaks up into a few loose bits: never a square tile, a disc or a pedestal. **Drawn small and simple**: a few big clear shapes, a house is a roof and a dark door, not every shingle. **Coarse**: a whole house is only 16 to 24 of the big pixels wide, a door two or three, a plank or a pole one; whatever would need a finer line is left out. **No two share an outline, a height or a plan**: each must be known from the others by its silhouette alone, filled with black. No people, no text, no letters, no numbers, no frames.

## The settlements of the six regions

<!-- paint: art_source/gemini/world_map/settle_heartlands.png | attach: art_source/gemini/map_pilot/attachments_a.png; art_source/gemini/world_map/small_a.png | prefix: Create an image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the first attached sheet. Copy none of its pieces. | grid: 3x3 | note: heartlands: villages, towns, castles, a row each. The castles' flags are pure red with a yellow blot -->
> [the true pixels above]
>
> [the standing things above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels.** The Heartlands: half-timbered walls gone brown, slate and patched red tile, grey fieldstone, mud. The first row is three **villages**, small, about 44 pixels wide, open, without a wall; the second row three **towns**, about 60 pixels wide, close-built and fenced or walled; the third row three **castles**, tall, about 58 pixels wide, a lord's house and not a town. **Each castle flies one flag, large and plain, of pure bright red (#FF0000) with one small blot of pure yellow (#FFFF00) in it**, straight and flat to be read; nothing else on the sheet is bright red or yellow.
>
> 1. **A village along a ditch**: five thatched cottages in one crooked line like beads, a plank over the water before each door.
> 2. **A village round a dead oak**: four low houses in a ring, their backs to us, the huge bare tree in the middle higher than all of them.
> 3. **A mill village**: one tall narrow post mill with three sails and a stump, two cottages pressed against its mound.
> 4. **A bridge town**: a steep stone bridge with houses built upon it on both sides, brown water under its two arches, a gate at one end.
> 5. **A hill town**: roofs stepping up in three rings to one square church tower, a broken wall about its foot.
> 6. **A market town with a leaning wall**: a long rectangle of tight red roofs, an empty square in the middle, the near wall sagging outward and propped with beams.
> 7. **A moated tower house**: one square grey keep straight out of dark water, a drawbridge down.
> 8. **A castle on a crag**: three thin towers of different heights growing out of one rock, joined by covered bridges.
> 9. **A burnt castle, half rebuilt**: a great broken shell of blackened wall, and inside it a new timber hall with a pale roof.
>
> They must **not** look like: the plain old castle of a chessboard, a fairy-tale castle, a modern farm, suburbs in rows.

<!-- paint: art_source/gemini/world_map/settle_north.png | attach: art_source/gemini/map_pilot/attachments_a.png; art_source/gemini/world_map/north_marks.png | prefix: Create an image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the first attached sheet. Copy none of its pieces. | grid: 3x3 | note: north: villages, towns, castles, a row each. The castles' flags are pure red with a yellow blot -->
> [the true pixels above]
>
> [the standing things above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels.** The North: tarred black logs, turf roofs, carved gable beasts, everything half under snow, blue-white and black. The first row is three **villages**, small, about 44 pixels wide, open, without a wall; the second row three **towns**, about 60 pixels wide, close-built and fenced or walled; the third row three **castles**, tall, about 58 pixels wide, a lord's house and not a town. **Each castle flies one flag, large and plain, of pure bright red (#FF0000) with one small blot of pure yellow (#FFFF00) in it**, straight and flat to be read; nothing else on the sheet is bright red or yellow.
>
> 1. **A fishing village on stilts**: three black boathouses over pale ice, a drying rack as long as all of them.
> 2. **A turf village**: four houses that are only humps of snow, each with a dark door and a thread of smoke.
> 3. **One longhouse with its brood**: a very long bent roof like an upturned boat, two small huts leaning on its end.
> 4. **A town inside a ship-shaped palisade**, pointed at both ends, a stem-post with a beast's head at the front, longhouses side by side.
> 5. **A mine town on a slope**: terraces of black timber held up by posts, a hoist wheel at the top, icicles from every edge.
> 6. **A harbour town**: a half-ring of tall narrow gables round a frozen basin with two ships locked in it.
> 7. **A stave castle**: five roofs one above another, each smaller, dragon heads at every corner, on a log base.
> 8. **A ring fort**: a perfect circle of earth and logs with four gates and one great hall across the middle.
> 9. **A tower of blue ice-worn stone on a sea stack**, a long rope bridge to a gatehouse on the next rock.
>
> They must **not** look like: igloos, a ski village, a Christmas village, a Viking ship at sea.

<!-- paint: art_source/gemini/world_map/settle_west.png | attach: art_source/gemini/world_map/refs/settle_west_256.png; art_source/gemini/world_map/settle_heartlands.png | prefix: Create an image, square 1:1: the first attached picture drawn again as crisp, true pixel art, its pixels exactly as big as in the second attached sheet. | grid: 3x3 | note: again, only for the size of its pixels: the first came out too fine -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very nine pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things broken. **Keep every piece, its place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 85 to a cell, not one detail finer than such a pixel. What the smearing broke is made whole and simpler: a pole, a rung, a flag's edge is one whole pixel wide. The second attached sheet shows how big the pixels are and how clean: copy none of its pieces.
>
> [the true pixels above]
>
> [the standing things above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels.** The West: dry grey stone, conical thatch the colour of wet straw, woven hazel, moss, peat smoke. The first row is three **villages**, small, about 44 pixels wide, open, without a wall; the second row three **towns**, about 60 pixels wide, close-built and fenced or walled; the third row three **castles**, tall, about 58 pixels wide, a lord's house and not a town. **Each castle flies one flag, large and plain, of pure bright red (#FF0000) with one small blot of pure yellow (#FFFF00) in it**, straight and flat to be read; nothing else on the sheet is bright red or yellow.
>
> 1. **A lake village**: three round huts on a round platform of logs over black water, one narrow causeway.
> 2. **A village in a ring of standing stones**: two thatched cones between six leaning stones taller than they are.
> 3. **A hollow way village**: low huts dug into both sides of a sunken lane, only their mossy roofs above the ground.
> 4. **A town of rings**: three round walls of dry stone one inside another, thatched cones between them, off-centre like ripples.
> 5. **A town in a dead giant tree**: the split hollow trunk of an oak as big as a tower, round houses about its roots and on its broken boughs, a hazel fence.
> 6. **A cliff-edge town**: cones and stone huts crowded to the brink of a grey rock, a zigzag of steps down its face.
> 7. **A broch**: one fat round tower narrowing upward like a bottle, its top broken on one side, a low wall like a collar.
> 8. **A hill fort**: a long green-grey ridge cut by three ditches, a timber hall on the very top.
> 9. **A castle in the reeds**: a square of low grey walls with one corner sunk in the bog, one tall thin watchtower dead straight beside it.
>
> They must **not** look like: hobbit holes with round doors, elf palaces, windmills, a cosy cottage with flowers.

<!-- paint: art_source/gemini/world_map/settle_east.png | attach: art_source/gemini/world_map/refs/settle_east_256.png; art_source/gemini/world_map/settle_west.png | prefix: Create an image, square 1:1: the first attached picture drawn again as crisp, true pixel art, its pixels exactly as big as in the second attached sheet. | grid: 3x3 | note: again, only for the size of its pixels: the first came out too fine -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very nine pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things broken. **Keep every piece, its place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 85 to a cell, not one detail finer than such a pixel. What the smearing broke is made whole and simpler: a pole, a rung, a flag's edge is one whole pixel wide. The second attached sheet shows how big the pixels are and how clean: copy none of its pieces.
>
> [the true pixels above]
>
> [the standing things above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels.** The East: dark round logs, steep shingled roofs, carved white window frames, one or two small onion domes of grey wood. The first row is three **villages**, small, about 44 pixels wide, open, without a wall; the second row three **towns**, about 60 pixels wide, close-built and fenced or walled; the third row three **castles**, tall, about 58 pixels wide, a lord's house and not a town. **Each castle flies one flag, large and plain, of pure bright red (#FF0000) with one small blot of pure yellow (#FFFF00) in it**, straight and flat to be read; nothing else on the sheet is bright red or yellow.
>
> 1. **A street village**: six log houses gable to gable on both sides of a straight mud road, like teeth.
> 2. **A river village**: three houses on a raft of logs moored to a bank, a fish trap beside them.
> 3. **A village round its well**: a tall slanting well-sweep, far higher than the four low huts about it.
> 4. **A fortress town of logs**: six-cornered, a pointed tower on each corner, the roofs inside packed like shingles.
> 5. **A ferry town**: two halves of a town, each with a gate tower, on two banks, a strip of brown water and one raft on a rope between.
> 6. **A cloister town**: a white wall gone grey, inside it five small wooden domes of different heights like mushrooms, huts leaning on the outside.
> 7. **A tent castle**: a ring of heavy wagons chained together round one enormous grey felt pavilion on a mound.
> 8. **A tower on a burial mound**: a high smooth grass cone, a spiral path, one brick tower on top.
> 9. **A river castle**: a long narrow brick wall like a ship on an island, a round tower at each end, one much fatter.
>
> They must **not** look like: golden domes, a painted palace, a circus tent, nesting dolls.

<!-- paint: art_source/gemini/world_map/settle_south.png | attach: art_source/gemini/map_pilot/attachments_a.png; art_source/gemini/world_map/south_marks.png | prefix: Create an image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the first attached sheet. Copy none of its pieces. | grid: 3x3 | note: south: villages, towns, castles, a row each. The castles' flags are pure red with a yellow blot -->
> [the true pixels above]
>
> [the standing things above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels.** The South: whitewash flaking off brown stone, faded terracotta, pale marble of a fallen empire used again. The first row is three **villages**, small, about 44 pixels wide, open, without a wall; the second row three **towns**, about 60 pixels wide, close-built and fenced or walled; the third row three **castles**, tall, about 58 pixels wide, a lord's house and not a town. **Each castle flies one flag, large and plain, of pure bright red (#FF0000) with one small blot of pure yellow (#FFFF00) in it**, straight and flat to be read; nothing else on the sheet is bright red or yellow.
>
> 1. **A village in an arena**: the broken oval of a small old amphitheatre with cottages built inside its arches.
> 2. **A terrace village**: white cubes stepping down a slope, a dark cypress at each end.
> 3. **A village under an aqueduct**: three tall broken arches, four tiled huts sheltering between their feet.
> 4. **A town on a temple**: a wide flight of steps and a row of columns, and on top of and between them a heap of tiled houses.
> 5. **A harbour town**: a half-moon of white houses round a mole with a stubby lighthouse, a chain across the mouth.
> 6. **A walled hill town with towers**: seven thin square family towers of all heights crowded like reeds in one low wall.
> 7. **A villa made a fortress**: a wide low square of tiled roofs round a court, one heavy gate tower added in rough stone.
> 8. **A mausoleum castle**: a great round drum of pale stone, a brick crown of battlements on it, a long bridge with stumps of statues.
> 9. **A castle on a sea arch**: a square white keep on a natural arch of rock, nothing under it but air.
>
> They must **not** look like: a clean new temple, a holiday village with blue domes, a Roman camp in a drawing.

<!-- paint: art_source/gemini/world_map/settle_desert.png | attach: art_source/gemini/world_map/refs/settle_desert_256.png; art_source/gemini/world_map/settle_heartlands.png | prefix: Create an image, square 1:1: the first attached picture drawn again as crisp, true pixel art, its pixels exactly as big as in the second attached sheet. | grid: 3x3 | note: again, only for the size of its pixels: the first came out too fine -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very nine pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things broken. **Keep every piece, its place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 85 to a cell, not one detail finer than such a pixel. What the smearing broke is made whole and simpler: a pole, a rung, a flag's edge is one whole pixel wide. The second attached sheet shows how big the pixels are and how clean: copy none of its pieces.
>
> [the true pixels above]
>
> [the standing things above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels.** The Desert: mud brick the colour of the ground, poles sticking out of the walls, black goat-hair awnings, one green palm at most. The first row is three **villages**, small, about 44 pixels wide, open, without a wall; the second row three **towns**, about 60 pixels wide, close-built and fenced or walled; the third row three **castles**, tall, about 58 pixels wide, a lord's house and not a town. **Each castle flies one flag, large and plain, of pure bright red (#FF0000) with one small blot of pure yellow (#FFFF00) in it**, straight and flat to be read; nothing else on the sheet is bright red or yellow.
>
> 1. **A well village**: three mud cubes and a big awning in a ring round a stone well with a wheel.
> 2. **A village in a rock face**: a leaning red slab with six dark doors at different heights and ladders between them.
> 3. **A beehive village**: seven tall smooth mud cones of different sizes, like a family.
> 4. **A town like one house**: a huge stepped heap of mud cubes grown together, ladders, no street, one gate.
> 5. **A caravan town**: a square of arcades round a wide empty court, tents spilling from its open side.
> 6. **A salt town**: low blocks of grey-white salt, sharp-edged, on a cracked pan, a black gate of old ship's timber.
> 7. **A desert castle with four tapering towers**, like upturned buckets, the walls between them half drowned in a dune on one side.
> 8. **A wind-tower castle**: one square palace with a crown of tall slotted wind-catchers.
> 9. **A castle cut from the cliff**: a red rock front with columns and a stair, a battlemented wall closing the gorge before it.
>
> They must **not** look like: a sultan's palace with golden onion domes, pyramids, an oasis with a blue pool.

## The cities

<!-- paint: art_source/gemini/world_map/cities_a.png | attach: art_source/gemini/world_map/refs/cities_a_256.png; art_source/gemini/world_map/parts_heartlands.png | prefix: Create an image, square 1:1: the first attached picture drawn again as crisp, true pixel art, its pixels exactly as big as in the second attached sheet. | grid: 2x2 | note: a third time, only for the size of its pixels: the second came out too fine as well -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very four pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things broken. **Keep every piece, its place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 128 to a cell, not one detail finer than such a pixel. What the smearing broke is made whole and simpler: a pole, a rung, a beam is one whole pixel wide. A city house is a roof of three or four pixels and one dark pixel for a door: fewer, bigger houses than in the first. The second attached sheet shows how big the pixels are and how clean: copy none of its pieces.
>
> [the true pixels above]
>
> [the standing things above]
>
> **2 columns by 2 rows, 4 pieces, each in the middle of its own cell of 128 by 128 pixels and about 92 pixels wide.** Four **cities**, the largest things on the whole map: walls, gates and many dozens of small roofs, so that the eye can wander in them, and over the roofs one great thing each is known by. No flags. The upper two are of the Heartlands (grey stone, slate and red tile, half-timber); the lower two of the North (black tarred logs, carved gables, snow). The second and third attached sheets show how those regions build.
>
> 1. **The city on the river**: a brown river runs in under one wall and out under the other, three bridges, a cathedral without a spire, its unfinished tower wrapped in scaffolding.
> 2. **The city of three walls**: an old small round one, a larger, and a newest that is not closed; between them wards of different roofs; a black slender belfry.
> 3. **The city of halls**: a great log ring on a headland, twelve long roofs side by side like ships drawn up, one far larger, a bonfire tower.
> 4. **The city under the mountain**: half of it stands out of a dark cave mouth under a snow-loaded brow of rock, tall gables, smoke pouring up over the edge.
>
> They must **not** look like: the castles or towns of the map, a modern city, four versions of one plan.

<!-- paint: art_source/gemini/world_map/cities_b.png | attach: art_source/gemini/map_pilot/attachments_a.png; art_source/gemini/world_map/settle_west.png; art_source/gemini/world_map/settle_east.png | prefix: Create an image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the first attached sheet. Copy none of its pieces. | grid: 2x2 | note: four cities, two a region. It waits for the two regions' sheets, which show how they build -->
> [the true pixels above]
>
> [the standing things above]
>
> **2 columns by 2 rows, 4 pieces, each in the middle of its own cell of 128 by 128 pixels and about 92 pixels wide.** Four **cities**, the largest things on the whole map: walls, gates and many dozens of small roofs, so that the eye can wander in them, and over the roofs one great thing each is known by. No flags. The upper two are of the West (dry stone, thatched cones, moss); the lower two of the East (dark logs, shingles, brick, small wooden domes). The second and third attached sheets show how those regions build.
>
> 1. **The city of the crannog**: a whole city on a lake of black water, round quarters on their own islands, causeways between them like the spokes of a wheel, a high round hall in the middle.
> 2. **The city on the seven terraces**: a steep green-grey hill ringed with walls like a screw, thatched cones all the way up, a crown of standing stones on the top.
> 3. **The log city at the fork of two rivers**: a wedge shape with a ship's bow of a wall, two rows of pointed towers, a cluster of wooden domes, rafts moored all round.
> 4. **The city of the fair**: a brick citadel with a round tower at its heart and round it, wider than itself, a ring of wagons, booths and pale tents inside an earth bank.
>
> They must **not** look like: an elf city of crystal, golden domes, a castle.

<!-- paint: art_source/gemini/world_map/cities_c.png | attach: art_source/gemini/map_pilot/attachments_a.png; art_source/gemini/world_map/settle_south.png; art_source/gemini/world_map/settle_desert.png | prefix: Create an image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the first attached sheet. Copy none of its pieces. | grid: 2x2 | note: four cities, two a region. It waits for the two regions' sheets, which show how they build -->
> [the true pixels above]
>
> [the standing things above]
>
> **2 columns by 2 rows, 4 pieces, each in the middle of its own cell of 128 by 128 pixels and about 92 pixels wide.** Four **cities**, the largest things on the whole map: walls, gates and many dozens of small roofs, so that the eye can wander in them, and over the roofs one great thing each is known by. No flags. The upper two are of the South (flaking white, terracotta, old marble); the lower two of the Desert (mud brick, wind towers, awnings). The second and third attached sheets show how those regions build.
>
> 1. **The city in the old capital**: a wall of the fallen empire far too large for it, only a third of the space filled with tiled roofs, a broken dome with a hole in its top, a triumphal gate.
> 2. **The harbour city**: a steep half-bowl of white houses round a deep basin, two moles like arms, a tall stepped lighthouse with a dull orange fire.
> 3. **The city of wind towers**: a dense square maze of flat roofs and slits of shadow, thirty slotted towers of all heights, one enormous ribbed brick dome.
> 4. **The city in the gorge**: two red cliffs facing each other, both carved into hundreds of doors and columns, bridges of rope and stone between, awnings in the shade below.
>
> They must **not** look like: a sultan's palace, a clean marble capital, a film set.

## Where the other peoples live

<!-- paint: art_source/gemini/world_map/settle_peoples.png | attach: art_source/gemini/map_pilot/attachments_a.png; art_source/gemini/world_map/small_a.png | prefix: Create an image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the first attached sheet. Copy none of its pieces. | grid: 4x4 | note: a row for each people: dwarves, elves, winged, centaurs -->
> [the true pixels above]
>
> [the standing things above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels.** A row for each people that is not human; in every row first two **villages**, about 42 pixels wide, then two **towns**, about 56. No flags.
>
> 1. Dwarves, village: **three round iron-bound doors in one grassy bank**, a stone chimney over each, a cart on rails.
> 2. Dwarves, village: **a squat eight-sided stone hall** under a heavy slate hat, a ring of low sheds pressed to it.
> 3. Dwarves, town: **a square mouth cut in a cliff between two stone pillars**, terraces of workshops on both sides, a red glow far inside.
> 4. Dwarves, town: **a stepped fortress of huge fitted blocks, wider at the bottom**, a waterwheel in its side, five fat chimneys.
> 5. Elves, village: **three high steep huts of bark leaning together** like hands, on roots.
> 6. Elves, village: **a long low house whose roof is living turf and saplings**, bent round a pool.
> 7. Elves, town: **platforms and narrow houses round the trunks of five enormous pale trees**, hanging walks between, the crowns grey and half bare.
> 8. Elves, town: **a spiral of slender timber houses climbing a hollow**, narrow as a snail's shell, a dark still lake at its centre.
> 9. Winged, village: **four wicker houses like nests hung from a leaning finger of rock**.
> 10. Winged, village: **round open lofts on five tall poles** of different heights, no ladder anywhere.
> 11. Winged, town: **a rock needle ringed with balconies from foot to tip**, thatched like swallows' nests.
> 12. Winged, town: **a broken natural arch, its underside and top crusted with hanging houses**, a long perch-beam out over the drop.
> 13. Centaurs, village: **three wide low felt tents, open on one side**, a hitching line without horses, a dung-smoke fire.
> 14. Centaurs, village: **one long high barn with no steps and a door as wide as its wall**, a trodden ring beside it.
> 15. Centaurs, town: **a great oval racecourse of beaten earth with halls all round its edge**, high-gabled, broad-doored, ramps in place of stairs.
> 16. Centaurs, town: **a camp become a town**: forty pale tents in wide straight lanes, in the middle one huge timber hall on a low mound.
>
> They must **not** look like: fairy mushrooms, crystal palaces, bird boxes, stables with horses, sixteen versions of one house.

## The parts that make each settlement its own

The owner: "variety enough that each settlement might even feel rather unique at some point. Even with random map generation." So a settlement is **not one picture but a small composition**: one of its region's bases (or of its people's), and round it, on and beside its tile, a handful of these parts: a village two or three, a town four to six, a city eight and more. Twenty-five a region: any four of them round one of three towns make some
38,000 different towns, before counting where they stand. **What picks them** (41g): the settlement's place and the map's seed, so it is always the same one, nothing saved, no two neighbours alike; and **what is true of it**: water beside it (the bridges, the ferry), its people (a dwarf house among the human ones), its places (a smithy, a chapel, a mill only where it has one), its **wealth**, which moves (42e): the rich row when it rises, the ruin
and the camp when it sinks or has been sacked.

<!-- paint: art_source/gemini/world_map/parts_heartlands.png | attach: art_source/gemini/world_map/refs/parts_heartlands_256.png; art_source/gemini/world_map/parts_south.png | prefix: Create an image, square 1:1: the first attached picture drawn again as crisp, true pixel art, its pixels exactly as big as in the second attached sheet. | grid: 5x5 | note: again, only for the size of its pixels: the first came out too fine -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very twenty-five pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things broken. **Keep every piece, its place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 51 to a cell, not one detail finer than such a pixel. What the smearing broke is made whole and simpler: a pole, a rung, a beam is one whole pixel wide. The second attached sheet shows how big the pixels are and how clean: copy none of its pieces.
>
> [the true pixels above]
>
> [the standing things above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels**, with magenta all round it. The Heartlands: brown half-timber, slate and patched red tile, grey fieldstone. These are **single small things that stand at the edge of a village or a town**, drawn at the very size a house has in the second attached sheet: a house about 16 to 20 pixels wide, a tower up to 34 high, the widest about 38. Each has only a crumb of ground under it, so that it can stand beside anything. No flags.
>
> **Row 1, outlying houses:** 1. a thatched cottage with a lean-to; 2. a tall narrow house, its top storey jutting out; 3. two cottages sharing one chimney; 4. a long barn with a hole in its roof; 5. a hut under a haystack as big as itself.
> **Row 2, gates, towers, crossings:** 6. a square gatehouse with a red roof; 7. a round wall tower, half fallen; 8. a wooden watch-post on four legs; 9. a stretch of wall with a door in it; 10. a plank footbridge with a toll hut.
> **Row 3, work:** 11. a post mill; 12. a watermill with a dripping wheel; 13. a charcoal burner's smoking mound; 14. a smithy open in front; 15. a beehive kiln and stacked bricks.
> **Row 4, faith and memory:** 16. a small grey chapel with a bell-gable; 17. a stone cross on three steps; 18. a walled graveyard with a yew; 19. a holy well under a little roof; 20. an empty gallows on a knoll.
> **Row 5, fortune: three of the rich, a ruin, a poor camp:** 21. a merchant's stone house with two gables; 22. an orchard in rows behind a wall; 23. a warehouse with a hoist; 24. a burnt house, four black posts; 25. a row of ragged tents.
>
> They must **not** look like: whole villages, one house painted five times, the pieces of the attached sheets, toys.

<!-- paint: art_source/gemini/world_map/parts_north.png | attach: art_source/gemini/world_map/refs/parts_north_256.png; art_source/gemini/world_map/parts_south.png | prefix: Create an image, square 1:1: the first attached picture drawn again as crisp, true pixel art, its pixels exactly as big as in the second attached sheet. | grid: 5x5 | note: again, only for the size of its pixels: the first came out too fine -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very twenty-five pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things broken. **Keep every piece, its place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 51 to a cell, not one detail finer than such a pixel. What the smearing broke is made whole and simpler: a pole, a rung, a beam is one whole pixel wide. The second attached sheet shows how big the pixels are and how clean: copy none of its pieces.
>
> [the true pixels above]
>
> [the standing things above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels**, with magenta all round it. The North: tarred logs, turf roofs, carved beasts, snow on everything. These are **single small things that stand at the edge of a village or a town**, drawn at the very size a house has in the second attached sheet: a house about 16 to 20 pixels wide, a tower up to 34 high, the widest about 38. Each has only a crumb of ground under it, so that it can stand beside anything. No flags.
>
> **Row 1, outlying houses:** 1. a turf hut, only a door in a hump; 2. a small longhouse; 3. a storehouse on four mushroom-shaped legs; 4. a boathouse, bow showing; 5. a cabin with a sledge against it.
> **Row 2, gates, towers, crossings:** 6. a log gate with two carved posts; 7. a tall beacon stacked with wood; 8. a square log tower; 9. a run of palisade with icicles; 10. a rope ferry post and raft on ice.
> **Row 3, work:** 11. a fish-drying rack, long and full; 12. a whale-oil boiling hut, black smoke; 13. a sawpit with stacked trunks; 14. a dwarf-built stone smithy, red mouth; 15. a smokehouse.
> **Row 4, faith and memory:** 16. a tiny stave chapel, three roofs; 17. a rune stone taller than a door; 18. a ring of eight low stones; 19. a ship's prow set upright as a grave; 20. a pole hung with bells and furs.
> **Row 5, fortune: three of the rich, a ruin, a poor camp:** 21. a carved great hall; 22. a stack of tarred barrels under a roof; 23. a moored round-bellied ship; 24. a house crushed by snow; 25. a dog-sled camp of hide tents.
>
> They must **not** look like: whole villages, one house painted five times, the pieces of the attached sheets, toys.

<!-- paint: art_source/gemini/world_map/parts_west.png | attach: art_source/gemini/world_map/refs/parts_west_256.png; art_source/gemini/world_map/parts_heartlands.png | prefix: Create an image, square 1:1: the first attached picture drawn again as crisp, true pixel art, its pixels exactly as big as in the second attached sheet. | grid: 5x5 | note: again, only for the size of its pixels: the first came out too fine -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very twenty-five pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things broken. **Keep every piece, its place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 51 to a cell, not one detail finer than such a pixel. What the smearing broke is made whole and simpler: a pole, a rung, a beam is one whole pixel wide. The second attached sheet shows how big the pixels are and how clean: copy none of its pieces.
>
> [the true pixels above]
>
> [the standing things above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels**, with magenta all round it. The West: dry stone, conical straw thatch, woven hazel, moss. These are **single small things that stand at the edge of a village or a town**, drawn at the very size a house has in the second attached sheet: a house about 16 to 20 pixels wide, a tower up to 34 high, the widest about 38. Each has only a crumb of ground under it, so that it can stand beside anything. No flags.
>
> **Row 1, outlying houses:** 1. a round hut; 2. two round huts grown together; 3. a stone cell like a beehive; 4. a hut on a platform in reeds; 5. a long byre with a living turf roof.
> **Row 2, gates, towers, crossings:** 6. a gate of two leaning stones and a hurdle; 7. a ruined broch, a third of it left; 8. a hazel watch-nest in a dead tree; 9. a curl of dry-stone wall; 10. stepping stones and a log bridge.
> **Row 3, work:** 11. a peat stack higher than a hut; 12. a horizontal mill over a rushing ditch; 13. a weaver's frame with one long cloth; 14. a coracle rack like turtles; 15. a clay bread oven, smoking.
> **Row 4, faith and memory:** 16. a dolmen, three stones and a lid; 17. a thorn tree tied with rags; 18. a carved tall cross in a ring; 19. a spring in a stone bowl; 20. a turf maze on a mound.
> **Row 5, fortune: three of the rich, a ruin, a poor camp:** 21. a great round hall with a porch; 22. a fenced herb garden; 23. a pen of small shaggy cattle; 24. a fallen hut, its roof a cone on the ground; 25. a wicker cage-cart and tents.
>
> They must **not** look like: whole villages, one house painted five times, the pieces of the attached sheets, toys.

<!-- paint: art_source/gemini/world_map/parts_east.png | attach: art_source/gemini/map_pilot/attachments_a.png; art_source/gemini/world_map/settle_east.png | prefix: Create an image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the two attached sheets. Copy none of their pieces. | grid: 5x5 | note: east: 25 small parts to stand round its settlements. It waits for settle_east -->
> [the true pixels above]
>
> [the standing things above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels**, with magenta all round it. The East: dark round logs, steep shingles, carved pale window frames, felt. These are **single small things that stand at the edge of a village or a town**, drawn at the very size a house has in the second attached sheet: a house about 16 to 20 pixels wide, a tower up to 34 high, the widest about 38. Each has only a crumb of ground under it, so that it can stand beside anything. No flags.
>
> **Row 1, outlying houses:** 1. a small log house; 2. a log house on a high stone cellar; 3. a house with an outside stair and porch; 4. a half-sunk hut, roof to the ground; 5. a round felt tent.
> **Row 2, gates, towers, crossings:** 6. a pointed gate tower; 7. a lone log tower with a gallery; 8. a wagon turned over as a barrier; 9. a stretch of log wall with a wicket; 10. a ferry raft on a rope.
> **Row 3, work:** 11. a row of straw beehives; 12. a tall slanting well-sweep; 13. a bathhouse steaming by water; 14. a potter's kiln with pots; 15. a horse-powered mill, a ring track.
> **Row 4, faith and memory:** 16. a tiny chapel with one wooden dome; 17. a carved wooden idol, four faces; 18. a burial mound with a stone figure; 19. a roadside cross under a pitched roof; 20. a bell hung in a frame.
> **Row 5, fortune: three of the rich, a ruin, a poor camp:** 21. a two-storey carved mansion; 22. a granary with five gables; 23. a paddock with a white rail; 24. a house gutted, only the clay stove standing; 25. a camp of grey tents and carts.
>
> They must **not** look like: whole villages, one house painted five times, the pieces of the attached sheets, toys.

<!-- paint: art_source/gemini/world_map/parts_south.png | attach: art_source/gemini/map_pilot/attachments_a.png; art_source/gemini/world_map/settle_south.png | prefix: Create an image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the two attached sheets. Copy none of their pieces. | grid: 5x5 | note: south: 25 small parts to stand round its settlements. It waits for settle_south -->
> [the true pixels above]
>
> [the standing things above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels**, with magenta all round it. The South: flaking whitewash, terracotta, old marble used again. These are **single small things that stand at the edge of a village or a town**, drawn at the very size a house has in the second attached sheet: a house about 16 to 20 pixels wide, a tower up to 34 high, the widest about 38. Each has only a crumb of ground under it, so that it can stand beside anything. No flags.
>
> **Row 1, outlying houses:** 1. a white cube with an outside stair; 2. a long tiled farmhouse; 3. a hut built against a broken column; 4. a round stone herdsman's hut; 5. two tiled houses joined by an arch.
> **Row 2, gates, towers, crossings:** 6. an old triumphal arch as a gate; 7. a slim square tower; 8. a round watchtower on a rock; 9. a stretch of old wall with a fig growing from it; 10. a one-arched stone bridge.
> **Row 3, work:** 11. an olive press under a roof; 12. a potter's yard of tall jars; 13. a tower mill with cloth sails; 14. a lime kiln, white dust; 15. terraces of vines.
> **Row 4, faith and memory:** 16. a little round temple, half its columns; 17. a white chapel with a bell-gable; 18. a headless statue on a block; 19. a row of cypresses to a tomb; 20. a fountain with a stone face.
> **Row 5, fortune: three of the rich, a ruin, a poor camp:** 21. a villa with a court and one palm; 22. a long porticoed market hall; 23. a cistern with a vaulted roof; 24. a roofless house, a tree inside; 25. awnings and carts round a well.
>
> They must **not** look like: whole villages, one house painted five times, the pieces of the attached sheets, toys.

<!-- paint: art_source/gemini/world_map/parts_desert.png | attach: art_source/gemini/world_map/refs/parts_desert_256.png; art_source/gemini/world_map/parts_heartlands.png | prefix: Create an image, square 1:1: the first attached picture drawn again as crisp, true pixel art, its pixels exactly as big as in the second attached sheet. | grid: 5x5 | note: again, only for the size of its pixels: the first came out too fine -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very twenty-five pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things broken. **Keep every piece, its place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 51 to a cell, not one detail finer than such a pixel. What the smearing broke is made whole and simpler: a pole, a rung, a beam is one whole pixel wide. The second attached sheet shows how big the pixels are and how clean: copy none of its pieces.
>
> [the true pixels above]
>
> [the standing things above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels**, with magenta all round it. The Desert: mud brick, protruding poles, goat-hair awnings, red rock. These are **single small things that stand at the edge of a village or a town**, drawn at the very size a house has in the second attached sheet: a house about 16 to 20 pixels wide, a tower up to 34 high, the widest about 38. Each has only a crumb of ground under it, so that it can stand beside anything. No flags.
>
> **Row 1, outlying houses:** 1. a mud cube with a ladder; 2. three cubes stepped on each other; 3. a beehive-shaped hut; 4. a door carved in a red boulder; 5. a low black goat-hair tent.
> **Row 2, gates, towers, crossings:** 6. a horseshoe-arched mud gate; 7. a tapering watchtower; 8. a pigeon tower full of holes; 9. a stretch of mud wall, melted by rain; 10. a cairn with a lamp on top.
> **Row 3, work:** 11. a well with a wooden wheel; 12. a row of dye vats; 13. a salt-pan with white heaps; 14. a pottery kiln like an egg; 15. a covered channel with four shafts.
> **Row 4, faith and memory:** 16. a small white-domed tomb; 17. a slim leaning prayer tower; 18. a carved rock lion, worn faceless; 19. a tree of rags in a stone ring; 20. a stepped shrine with a smoke-stain.
> **Row 5, fortune: three of the rich, a ruin, a poor camp:** 21. a wind-tower house; 22. a walled garden with three date palms; 23. a caravan yard with arcades; 24. a house half buried by a dune; 25. camels' pack saddles and tents.
>
> They must **not** look like: whole villages, one house painted five times, the pieces of the attached sheets, toys.

## The lairs

<!-- paint: art_source/gemini/world_map/lairs_a.png | attach: art_source/gemini/world_map/refs/lairs_a_256.png; art_source/gemini/world_map/lairs_b.png | prefix: Create an image, square 1:1: the first attached picture drawn again as crisp, true pixel art, its pixels exactly as big as in the second attached sheet. | grid: 4x4 | note: again, only for the size of its pixels: the first came out too fine -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very sixteen pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things broken. **Keep every piece, its place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 64 to a cell, not one detail finer than such a pixel. What the smearing broke is made whole and simpler: a pole, a rung, a bone is one whole pixel wide. The second attached sheet shows how big the pixels are and how clean: copy none of its pieces.
>
> [the true pixels above]
>
> [the standing things above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 48 pixels wide.** The lairs of the enemies; a row for each kind. In every row the first two stand in temperate moorland (mud, grey stone, dead grass), **the third lies in snow, the fourth in red-brown desert rock and sand**. Each is dark, with one small thing that warns. No creature is seen. No flags of cloth but where one is named.
>
> 1. Bandits: **a robbed coach turned over**, its canvas made a roof, a fire in a cooking pot, a rope from a dead tree.
> 2. Bandits: **a ruined watchtower**, one jagged wall left, tents inside, a ladder.
> 3. Bandits, snow: **a toll-house on a pass**, half buried, its barrier down, one yellow window.
> 4. Bandits, desert: **a cave under an overhang, screened with stolen carpets**, two tall water jars.
> 5. Orcs: **a ring of outward-pointing stakes round three hide tents**, a great cauldron on chains.
> 6. Orcs: **a hall of crude black logs with a gate of two huge crossed tusks**.
> 7. Orcs, snow: **a long mound of hides over whale ribs**, a trampled black path in.
> 8. Orcs, desert: **an iron-roofed fort between two rocks**, a pit of red coals before it.
> 9. Goblins: **a burrow under the roots of a fallen tree**, junk, a rag line, three little dark holes.
> 10. Goblins: **a rubbish heap higher than a house**, all broken wheels and pots, with a crooked chimney and a door made of a shield.
> 11. Goblins, snow: **a warren in a snowed-up quarry**, ladders, ropes, tiny yellow lights.
> 12. Goblins, desert: **a hollow termite-like tower of mud, riddled with holes**, bones on strings.
> 13. The undead: **a long barrow with a stone doorway standing open**, the grass before it dead and black.
> 14. The undead: **a sunken chapel**, only its roof and a leaning bell-gable above black water.
> 15. The undead, snow: **a stone ship of raised slabs round a dark pit**, blue ice at its lip.
> 16. The undead, desert: **a stepped tomb half dug out of a dune**, its seal broken in two before it.
>
> They must **not** look like: the settlements of the map, a theme park, skulls as big as houses, sixteen caves.

<!-- paint: art_source/gemini/world_map/lairs_b.png | attach: art_source/gemini/map_pilot/attachments_a.png; art_source/gemini/world_map/east_marks.png | prefix: Create an image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the first attached sheet. Copy none of its pieces. | grid: 4x4 | note: a row each: wolves, spiders, boars, gold ants; the third of a row in snow, the fourth in the desert -->
> [the true pixels above]
>
> [the standing things above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 48 pixels wide.** The lairs of the enemies; a row for each kind. In every row the first two stand in temperate moorland (mud, grey stone, dead grass), **the third lies in snow, the fourth in red-brown desert rock and sand**. Each is dark, with one small thing that warns. No creature is seen. No flags of cloth but where one is named.
>
> 1. Wolves: **a cleft between three leaning boulders**, gnawed bones, a flattened bed of grass.
> 2. Wolves: **a den under the bank of a dry stream**, roots hanging before it like a curtain.
> 3. Wolves, snow: **a hollow beneath a snow-bent fir**, a trodden path, one dark red stain.
> 4. Wolves, desert: **a red ledge with a low black slot**, a goat's horned skull on it.
> 5. Spiders: **a dead tree wrapped to the top in grey web**, long bundles hanging.
> 6. Spiders: **an abandoned mill smothered in silk**, its sails tied down.
> 7. Spiders, snow: **a crevice in blue ice, hung with frozen threads** like a harp.
> 8. Spiders, desert: **a dry well with a funnel of web standing out of its mouth**, tracks in the sand.
> 9. Boars: **a wide black wallow, rubbed trunks about it**, their bark gone to a man's height.
> 10. Boars: **a thicket of thorns with a tunnel broken through**, dug-up earth all round.
> 11. Boars, snow: **a steaming mud pool in the snow**, brown on white, one great rubbed stone.
> 12. Boars, desert: **a dry river pool under a bank of scrub**, cracked, its middle still wet.
> 13. Gold ants: **a high smooth cone of brown earth with a hole in the top**, gold grains running down one side.
> 14. Gold ants: **three joined hills like loaves**, dark arches between them.
> 15. Gold ants, snow: **a hill that has melted the snow in a perfect ring about it**, steaming faintly.
> 16. Gold ants, desert: **a tall ribbed chimney of red earth with buttresses**, a glittering heap at its foot.
>
> They must **not** look like: the settlements of the map, living animals, sixteen caves, a pile of coins.

## The attachments

<!-- paint: art_source/gemini/world_map/attach_regions.png | attach: art_source/gemini/world_map/refs/attach_regions_256.png; art_source/gemini/world_map/lairs_b.png | prefix: Create an image, square 1:1: the first attached picture drawn again as crisp, true pixel art, its pixels exactly as big as in the second attached sheet. | grid: 4x4 | note: again, only for the size of its pixels: the first came out too fine -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very sixteen pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things broken. **Keep every piece, its place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 64 to a cell, not one detail finer than such a pixel. What the smearing broke is made whole and simpler: a pole, a rung, a bone is one whole pixel wide. The second attached sheet shows how big the pixels are and how clean: copy none of its pieces.
>
> [the true pixels above]
>
> [the standing things above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 46 pixels wide.** The small places of work that stand round a settlement, half a village's size, beside those of the first attached sheet. Each is known by **one big thing and one colour**. No workers are seen.
>
> 1. **Tithe barn**: a stone barn as long as a ship under one huge sagging roof, a cart of sheaves at its high door. Grey and straw gold.
> 2. **Terraced fields**: five curved steps of pale stone filled with wheat, a thin bright channel running down them. Gold on white.
> 3. **Acorn woods**: three stout old oaks with rust-brown crowns, the ground under them rooted up, a low sty. Rust brown.
> 4. **Smokehouse**: a long low black house breathing blue smoke out of its whole roof, hams hung under the eave. Black and ham red.
> 5. **Herring sheds**: two tarred sheds on tall stilts over dark water, a pyramid of barrels. Tar black and silver.
> 6. **Eel weirs**: a V of woven wicker fences across brown water, three long basket traps. Withy yellow on brown.
> 7. **Cloister garden**: a small square of four arcades round tidy beds, a well in the middle. Pale stone and grey-green.
> 8. **Bog-cutters**: planks laid over a black bog, neat stacks of cut peat like bricks, one sledge. Black and moss green.
> 9. **Fulling sheds**: an open shed with four great steaming tubs, a waterwheel with hammers, one long grey cloth on a frame. Wet grey and white.
> 10. **Dye yards**: a honeycomb of round stone vats, each full of another colour: madder, saffron, indigo, dull green.
> 11. **Trappers' lodge**: a low log cabin whose walls are all stretched pelts, snowshoes, crossed poles. Fur brown.
> 12. **Saddlers' row**: three little arched workshops side by side under one striped awning, red saddles on trestles. Oxblood red.
> 13. **Bowyers' yews**: a ring of five black twisted yews inside a stone fence, split staves drying in a rack. Black-green and pale wood.
> 14. **Log drive**: a jam of long trunks on white-brown rushing water between two rocks, all pointing one way. Raw pale wood.
> 15. **Bog-iron diggers**: three clay chimneys like bottles, their mouths orange, a heap of rust-coloured lumps by black water. Rust orange.
> 16. **Old empire's pits**: a row of three square shafts with worn marble frames in a pale hillside, a treadwheel crane over one. Marble white and red ore.
>
> They must **not** look like: the eight of the first attached sheet, villages, sixteen huts.

<!-- paint: art_source/gemini/world_map/attach_dwarf_elf.png | attach: art_source/gemini/world_map/refs/attach_dwarf_elf_256.png; art_source/gemini/world_map/attach_regions.png | prefix: Create an image, square 1:1: the first attached picture drawn again as crisp, true pixel art, its pixels exactly as big as in the second attached sheet. | grid: 4x4 | note: again, only for the size of its pixels: the first came out too fine -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very sixteen pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things broken. **Keep every piece, its place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 64 to a cell, not one detail finer than such a pixel. What the smearing broke is made whole and simpler: a pole, a rung, a beam is one whole pixel wide. The second attached sheet shows how big the pixels are and how clean: copy none of its pieces.
>
> [the true pixels above]
>
> [the standing things above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 46 pixels wide.** The small places of work that stand round a settlement, half a village's size, beside those of the first attached sheet. Each is known by **one big thing and one colour**. **Rows 1 and 2 are the dwarves'**: thick, square, fitted stone and iron, always half inside a hill. **Rows 3 and 4 are the elves'**: thin, bent, grown or woven things, pale wood, nothing square. No workers are seen.
>
> 1. **Cellar fields**: a cut-open bank with two galleries of pale barley, and above it a big tilted copper mirror on a frame. Copper.
> 2. **Goat ledges**: a grey rock face with three narrow ledges, white goats on them, ropes and a pail. White on grey.
> 3. **Blind-fish pools**: a low cave arch with three round black pools, a net on a hook, a white fish on a slab. Black and bone white.
> 4. **Salve kitchen**: a stone hut that is nearly all chimney, three kettles before it, thick yellow-brown smoke. Pitch and ochre.
> 5. **Stone-wool pits**: a square quarry step where grey fluff hangs from the rock in long tufts, a great spindle. Ash grey.
> 6. **Boiling vats**: two iron-banded vats over a trench of coals, stiff breastplates of hide in a row. Dark amber.
> 7. **Prop-yard**: exact stacks of squared timber, big as houses, a frame of props standing alone like a doorway. Clean yellow wood.
> 8. **Deep forge**: a round shaft in a paved yard with a chain hoist over it, orange light coming up, a pile of steel bars. Orange and steel blue.
> 9. **Moon-sown meadow**: a round clearing of tall silver rye with no furrow, a ring of thin white posts. Silver.
> 10. **Deer park**: four tall slim trunks, a leaping fence of woven boughs, two grey deer. Dove grey.
> 11. **Heron stairs**: a stream falling down seven little steps between ferns, one grey heron at the top. White water, fern green.
> 12. **Old grove**: one immense hollow oak with a small door of light in it, pale herbs about its roots. Deep green and white.
> 13. **Nettle looms**: an upright loom of living saplings, a sheet of fine green cloth on it, blowing. Nettle green.
> 14. **Bark-tanners**: long troughs hollowed from trunks, brown water, rolls of bark, one pale hide on a hoop. Cinnamon.
> 15. **Singing wood**: five trees grown into one arch of twisted boughs, small wooden chimes in it. Honey wood.
> 16. **Star-iron hollow**: a round scorched crater with a cracked black lump in the middle and a narrow silver ladder. Black and cold blue.
>
> They must **not** look like: human farms, fairy houses, dungeons, the pieces of the attached sheets.

<!-- paint: art_source/gemini/world_map/attach_winged_centaur.png | attach: art_source/gemini/world_map/refs/attach_winged_centaur_256.png; art_source/gemini/world_map/attach_regions.png | prefix: Create an image, square 1:1: the first attached picture drawn again as crisp, true pixel art, its pixels exactly as big as in the second attached sheet. | grid: 4x4 | note: again, only for the size of its pixels: the first came out too fine -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very sixteen pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things broken. **Keep every piece, its place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 64 to a cell, not one detail finer than such a pixel. What the smearing broke is made whole and simpler: a pole, a rung, a beam is one whole pixel wide. The second attached sheet shows how big the pixels are and how clean: copy none of its pieces.
>
> [the true pixels above]
>
> [the standing things above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 46 pixels wide.** The small places of work that stand round a settlement, half a village's size, beside those of the first attached sheet. Each is known by **one big thing and one colour**. **Rows 1 and 2 are the winged people's**: high, narrow, hung on rock or poles, with no stair and no ladder. **Rows 3 and 4 are the centaurs'**: wide, low, open, no steps, trodden earth. No workers are seen.
>
> 1. **Cliff granary**: a tall grey crag with seven fat wicker baskets hung from its brow, a pulley. Straw gold on grey.
> 2. **Falcon mews**: a high slatted loft on one thick post, perches all round, tubs of salt below. White-streaked brown.
> 3. **Diving perches**: five thin poles of different heights in deep green-blue water, a basket of fish on one. Deep green.
> 4. **Crag lichens**: a leaning rock blotched orange and pale grey, scraping frames hung from ropes. Lichen orange.
> 5. **High loom**: a loom on the tip of a rock spur, a long white cloth streaming from it like a banner. White.
> 6. **Eyrie furriers**: a nest-like house of sticks on a pinnacle, lined and hung with thick grey and rust furs. Fox rust.
> 7. **Crown-cutters**: a giant tree without its top, the trunk cut to a tall pole, boughs lying in a ring at its foot, a sling chair. Fresh wood on dark.
> 8. **Sky-mine**: a bare peak with a black hole just under its tip, two long ropes down to a heap of ore, a basket halfway. Red ore, blue-grey rock.
> 9. **Trampled acres**: a wide round field churned dark by hooves, green shoots in curving lines. Dark earth and young green.
> 10. **Great herd**: a broad patch of grass crowded with nine long-horned cattle, red, dun and black. Red dun.
> 11. **Ford nets**: a shallow pale-brown river bend with one long net across it on floats, a rack on the bank. Brown and silver.
> 12. **Healers' camp**: three small pointed tents painted with rings of flowers, herbs on a line between them. Poppy, blue and yellow, faded.
> 13. **Felt tents**: a great roll of white felt as thick as a barrel on a rope track, a low round tent behind. Cream white.
> 14. **Harness camp**: a long rail under a hide roof hung with girths, straps and one whole horse-armour. Red-brown leather, brass.
> 15. **Lance-makers**: a tall rack of very long straight ash lances, a target post, a heap of broken ones. Pale ash.
> 16. **Nail-makers**: a broad open smithy, hearth in the middle, barrels heaped with horseshoes. Iron grey and one orange glow.
>
> They must **not** look like: riders, stables, bird boxes, castles, human huts, the pieces of the attached sheets.

