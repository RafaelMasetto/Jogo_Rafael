# The world map, part 4: bridges (step 41f, 2026-12-24)

One plank bridge crossed every river of the world, and it was **turned** to lie along its road, so its pixels stood askew on the map's. Here every land gets a bridge of its own, painted once for each of the
four ways a road can run: the game picks the nearest and never turns it. Two sheets, 24 pieces. Until they are in, the old bridge stays.

**When they are in** (Claude): `tools/cut_world_map.py` cuts them on their 256-pixel grid (4 columns of 64, 3 rows of 85), into `assets/world/map/bridge_<land>_<0 to 3>.png`; `WorldMap._draw_bridge` picks the picture by the land the river runs through and the way from bank to bank,
lays it untilted with its middle on the river's, and puts a second one end to end where the crossing is long.

<!-- paint-style: true pixels -->
> **True pixel art, perfectly crisp.** The whole picture is **one small pixel picture, exactly 256 pixels wide and 256 pixels high, enlarged without any smoothing**: every one of its pixels is a big flat square of one colour, all the
> same size, on one single grid. No soft edges, no blur, no glow, no gradients, no anti-aliasing, no shades between two neighbouring colours, no detail finer than one of those pixels, no JPEG smears. Shapes are placed by hand,
> pixel by pixel, as a master of 16-bit strategy games would: clear planes of light and shade in three to five flat tones, texture made of deliberate small strokes, a dark outline one pixel thick only where a thing meets the background.
> **Small things are made simpler, never finer**: a twig, a rope, a spoke, a rib, a rag is one whole such pixel wide; a wall is a few dark strokes, not every stone; leaves are clumps of pixels, never single leaves; what would need a smaller pixel is left out.

<!-- paint-style: bridges -->
> A sheet of bridges for the world map of a grim, low-fantasy mercenary game. **One view for all**: from above at an angle, as a bird sees the land it flies over: we look down on the deck, and see the near side of the bridge below it. **One light for all**: cold daylight from the upper left; what faces up or left is lit, the near side under the deck is dark. Muted, weathered colours. Old, patched, rained on for a
> hundred years; nothing bright, lush, cute, clean, toy-like or neatly symmetrical.
>
> **4 columns by 3 rows, 12 cells. Each row is ONE bridge, drawn four times, turned to four roads.** It is the same bridge every time: the same length, the same width of deck, the same stones or planks, the same marks of age, only seen lying another way. The columns, from left to right, say how its deck runs:
>
> - **Column 1: level, from left to right.** We see the whole near side of it, and what holds it up.
> - **Column 2: rising, from the LOWER LEFT to the UPPER RIGHT**, at the slant of a stair: two along, one up.
> - **Column 3: straight up and down the picture**, from the bottom to the top. Its near side is hardly seen; it looks shorter, and we look along the deck, a rail or a parapet on the left and on the right.
> - **Column 4: falling, from the UPPER LEFT to the LOWER RIGHT**, at the same slant as column 2, the other way.
>
> Each bridge is **about 52 of the big pixels long and 18 wide**, a deck a cart can cross, in the middle of its cell, touching no edge and no neighbour. **Its two ends are open**, without gate, step or wall across them, and break up into a few loose stones or clods, for there the road comes in. **It has no water, no river and no banks**: under it and through its arches there is nothing but the background.
>
> The background, in every cell and between them, is **one flat, pure magenta (#FF00FF)** and nothing else: no ground plane, no cast shadow, no mist, no grid lines. Nothing on the bridges is pink, purple or magenta. **Drawn small and simple**: a few big clear shapes; a plank or a post is one or two of the big pixels wide, a stone three or four. No people, no carts, no animals, no text, no letters, no numbers, no frames.

### 1. The Heartlands, the West, the East

`world_map/bridges_a`, 4x3, 12 pieces: a row for each land, a column for each way the road runs.

<!-- paint: art_source/gemini/world_map/bridges_a.png | attach: art_source/gemini/world_map/shore_a.jpeg; art_source/gemini/world_map/west_marks.jpeg | prefix: Create an image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the first attached sheet. Copy none of its pieces. | grid: 4x3 | note: three bridges, each four times: the SAME bridge turned to four roads. Look at the directions column by column -->
> [the true pixels above]
>
> [the bridges above]
>
> The three rows, one bridge each, the same one in all four cells of its row:
>
> 1. **The Heartlands: a humpbacked stone bridge.** Two low round arches of rough grey-brown fieldstone, the middle pier thick and standing proud with a pointed foot against the current; a deck of worn cobbles, dished by wheels into two paler ruts; a knee-high parapet on both sides, its coping stones uneven, one length of it fallen away and mended with a grey plank; dark green moss in the joints and on the shaded side. **Its own mark: a small lantern niche of darker stone on the middle of the near parapet, a yellow candle stub in it.**
> 2. **The West: a clapper bridge.** No arch, no mortar, no rail: four enormous flat slabs of blue-grey stone laid end to end, each as long as a man and as thick as his arm, lying a little crooked to one another, on five squat piles of stacked boulders, wet and nearly black below. The slabs are worn smooth and pale along their middle, blotched with orange and white lichen at their edges; one is cracked across and sags a finger's breadth. **Its own mark: at one end a leaning standing stone as high as a man's chest with a hole through it, tied with one strip of faded blue rag.** Low, heavy, older than the road.
> 3. **The East: a log bridge.** Three huge whole tree trunks side by side with a deck of split half-logs laid across them, bark still on their undersides, honey-brown and silver, some new, some rotten and dark; it stands on two crossed trestles of thick poles lashed with rope. A single handrail of peeled pale poles on each side, crooked, one pole hanging loose. **Its own mark: the four corner posts are carved at the top into blunt horses' heads, their manes painted a red now almost gone, a little bunch of dry yellow grass tied to one.**
>
> The three must **not** be taken for each other: another material, another colour, another outline each. They must **not** look like: a garden bridge, a Japanese bridge, a modern bridge, a castle's drawbridge, a covered bridge, or a jetty that ends in the air.

### 2. The North, the South, the Desert

`world_map/bridges_b`, 4x3, 12 pieces: a row for each land, a column for each way the road runs.

<!-- paint: art_source/gemini/world_map/bridges_b.png | attach: art_source/gemini/world_map/shore_a.jpeg; art_source/gemini/world_map/west_marks.jpeg | prefix: Create an image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the first attached sheet. Copy none of its pieces. | grid: 4x3 | note: three bridges, each four times: the SAME bridge turned to four roads. Look at the directions column by column -->
> [the true pixels above]
>
> [the bridges above]
>
> The three rows, one bridge each, the same one in all four cells of its row:
>
> 1. **The North: a tarred timber bridge.** A narrow deck of thick black-brown tarred planks laid across, uneven at their ends, on three pairs of heavy square piles leaning a little inward, iron straps red with rust round them; plain waist-high rails of squared beams. **Snow lies on it as it would**: in a ragged white line along the top of each rail, in the corners by the posts and between some planks, trodden to grey slush down the middle; short icicles hang from the near edge of the deck. **Its own mark: one post at one end is taller than the rest and carved as a snarling dragon's head, looking along the road.** Black, white and rust, nothing warm in it.
> 2. **The South: a bridge of the fallen empire.** Three narrow, perfectly round arches of pale honey-white limestone, cut in big even blocks, built by people who measured; a flat deck of large square flagstones, some sunk, dry yellow weeds in the cracks; low solid parapets with a plain moulded edge. One end of the near parapet is broken off clean and lies as two blocks beside it. **Its own mark: a statue's pedestal at the middle of each parapet: on one only a pair of sandalled stone feet broken at the ankle, on the other nothing.** Pale, straight and proud, and half ruined.
> 3. **The Desert: a bridge of red sandstone and palm trunks.** Two thick stepped abutments and one squat round pier of banded brick-red sandstone, their edges worn soft by blown sand; from one to the next lie split grey palm trunks, fibrous and bent, and over them a deck of woven palm matting trodden into pale dust, a hole in it showing the trunks. No rails, only a thick rope of dark goat hair strung waist-high between short leaning poles. **Its own mark: from the rope hang five small strips of cloth, faded ochre, white and dull blue, and one dented copper bell.** Red, dust-pale and grey.
>
> The three must **not** be taken for each other: another material, another colour, another outline each. They must **not** look like: a Roman postcard, a pirate ship's plank, a jungle rope bridge high in the air, a temple gate, or a Christmas card.
