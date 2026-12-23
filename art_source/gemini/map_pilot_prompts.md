# The map and the battlefield from Gemini: a pilot

The owner, 2026-12-22: "Think we can use Gemini for everything? PixelLab doesn't really feel like such a great thing". Figures, gear,
beasts, weapons and icons are Gemini's already. What PixelLab still makes is the pixel art of the map and the battlefield, in two
kinds, each tried here once before anything else of it is written:

| Picture | What it tries | What is in the game now |
|---|---|---|
| `map_pilot/attachments_a` | **small buildings and things on the map**, nine on a sheet | one drawing in code for each ware, and the merchants' cart |
| `map_pilot/lair_leavings_a` | **flat litter on the battlefield**, nine on a sheet | the ant hill shows the wolf den's bones; the boars' wallow four borrowed pieces |
| `map_pilot/ground_moor`, `map_pilot/ground_road` | **the ground itself** | PixelLab's 32-pixel tiles, one tile repeated |

**What Claude does with them.** The two sheets: each cell cut off its magenta ground, shrunk to its size on the map (24 to 32 pixels) or on
the field (24 to 36), snapped to the 32 colours of the world (`tools/snap_palette.gd`) and laid beside PixelLab's own pieces on the
game's ground, to be judged there. The grounds: Gemini cannot paint tiles that join by themselves, so it is not asked to. It paints **one big
even patch of each ground**; Claude shrinks it to 128 by 128 pixels, blends its opposite edges into each other so that it repeats without a
seam, and cuts the sixteen joining tiles in code, one ground laid over the other through a ragged edge.

(The grounds' prompts were rewritten on 2026-12-23, before they were painted, after the first bog came out soft and repeating: `world_map_1_prompts.md`, 10.)

**It holds if**, at the game's size: a building is known for what it is without its tooltip; the litter lies flat and is not taken for
an obstacle; the grounds repeat with no line and no pattern the eye catches, and the figures still stand out on them. What holds is
PixelLab's no more (`CLAUDE.md`), and the rest gets its prompts: the attachments' other 48 kinds (three sheets), the settlements, the lairs, the
tokens, the trees and rocks, the other grounds. What does not hold stays as it is.

## The shared style

<!-- paint-style: map style -->
> Crisp pixel art for a grim, low-fantasy mercenary game, in the manner of a 16-bit strategy game: big square pixels all of
> one size, a dark outline one pixel wide round each thing, three or four flat tones to a colour, no blur, no soft gradients, no
> painted brushwork, no anti-aliased edges. Lit by cold daylight from the upper left: the left and top faces light, the right and lower
> faces dark. Muted, weathered colours only: soot, mud brown, dark timber, straw, wet grey stone, slate blue-grey, dull moss green, rust,
> dried-blood red, old bone; one small touch of warm firelight yellow where a cell names it. Everything is worn, crooked, patched,
> sagging and used; nothing bright, cute, clean or toy-like. No text, no letters, no numbers, no labels, no frames, no user interface.

## 1. The attachments (3x3, 9 pieces)

Left to right, top to bottom: `farms`, `herds`, `fishery` / `herb_garden`, `weavers`, `tannery` / `woodcutters_camp`, `iron_mine`, `trade_cart`.
They stand beside villages and towns at about half a village's size. Until each people's own is painted, every attachment of a ware
shows its ware's.

<!-- paint: art_source/gemini/map_pilot/attachments_a.png | attach: art_source/gemini/map_pilot/refs/map_pieces.png | prefix: Create an image, square 1:1, in the same pixel art, view and colours as the attached picture (it shows pieces of the same map: copy none of them). | grid: 3x3 -->
> [the map style above]
>
> A sheet of **nine small places for a strategy map**, an exact 3x3 grid of equal square cells filling the whole picture. The background of
> every cell, and between the cells, is **one flat, pure magenta (#FF00FF)** with nothing on it: no ground plane, no shadow on it, no grid
> lines. Nothing on the pieces is pink, purple or magenta. Each piece stands alone in the middle of its cell with a wide margin of magenta all
> round it, seen **from above at an angle** (we look down on its roofs and see its front, turned a little to the lower left), on **its own small
> ragged patch of ground**, no wider than the thing itself. Each is drawn as if only **32 pixels wide**: a few big, clear shapes, one
> outline to be known by, no fine detail that would be lost. The nine are as unlike each other in outline and in colour as they can
> be. No people. The nine:
>
> 1. **Farms.** Four **narrow strips of field side by side like planks**, two of pale straw stubble and two of dark ploughed earth, running
>    toward us; at their far end a single **tall round hayrick with a pointed thatched cap**, higher than anything else, and beside it a low
>    threshing shed, its roof sagging in the middle. Colour: straw gold on dark brown. Must **not** look like: a house with a garden, a
>    green lawn, a windmill.
> 2. **Herds.** A **ring of crooked hurdle fence** round a trampled mud yard, and in it **three broad cattle**, two dun and one black, seen from above and
>    behind, their horns pale; at the ring's back a long low open-sided shed with a rack of hung meat, dark red. Colour: dun and
>    dried-blood red. Must **not** look like: sheep, horses, a wooden fort.
> 3. **Fishery.** A small **plank jetty on four crooked posts** over a patch of dark blue-grey water, a **flat-bottomed boat** drawn up beside it, and on
>    the shore an A-shaped **drying rack hung with a row of split silver fish**. Colour: slate blue and silver. Must **not** look
>    like: a sailing ship, a bridge, a house by a lake.
> 4. **Herb garden.** Six **small square beds in two rows inside a low woven wattle fence**, each bed another dull colour (moss green, grey-green, rust
>    red poppies, dull yellow yarrow), a path of pale stones between them, and at the back corner a **narrow drying loft on stilts** with bundles
>    hanging under its eaves. Colour: mixed greens with dots of rust red. Must **not** look like: a farm field, a cemetery, a palace garden.
> 5. **Weavers.** A **long cottage with a steep slate roof**, and in front of it three **ropes strung between poles with great lengths of cloth hung to
>    dry**, one undyed cream, one dull blue, one madder red, bellying a little in the wind, half as big as the house. Colour: the three cloths.
>    Must **not** look like: tents, flags, a ship's sails.
> 6. **Tannery.** **Four round pits sunk in the ground, seen as dark ovals of brown liquor**, planks laid between them; behind them a tall **frame with one
>    whole hide stretched in it**, pale tan, its legs tied out to the corners; a heap of oak bark at the side. No house at all. Colour: liver brown and tan.
>    Must **not** look like: wells, barrels, a tent, a camp.
> 7. **Woodcutters' camp.** A **stack of long peeled logs, their pale round ends toward us**, as high as a man; beside it a **saw-pit** with a half-sawn trunk
>    lying over it on trestles, and five **raw stumps** round about, an axe standing in the nearest one. A lean-to of bark, no house. Colour: pale cut wood on
>    dark brown. Must **not** look like: a palisade, a forest of standing trees, a bridge.
> 8. **Iron mine.** A **black square mouth in a hump of grey rock, framed by three thick timbers**, a small bell hung from the lintel; out of it runs a
>    **rust-red stream** between two heaps of broken red-brown ore, and a wooden barrow stands tipped by it. Colour: rust red on grey stone. Must
>    **not** look like: a burial mound, a goblins' den with junk and bones, a cave with eyes.
> 9. **The merchant's cart** (it moves on the map; it faces **right**, seen from the side and a little above, on no patch of ground at all).
>    A **heavy four-wheeled wagon** with a patched grey-brown canvas tilt over three hoops, sacks and one barrel showing at its open back, drawn by **one
>    thick-legged brown draught horse** with its head low, one hoof lifted; a small lantern on the tail, a dot of firelight yellow. Colour: pale canvas
>    and horse brown. Must **not** look like: a war chariot, a gypsy caravan with windows, a stagecoach.

## 2. What two lairs leave lying about (3x3, 9 pieces)

Left to right, top to bottom: for the gold-ant hill `gold_dust_spill`, `ant_shell`, `sack_digger`, `pick_broken`, `ant_tracks`; for the boars'
wallow `tusk_broken`, `acorn_husks`, `hide_scraps`, `rooted_stones`. They are drawn at twice their size, a little smaller than a tile, under the
fighters' feet. PixelLab's packs taught the rule (`docs/world_art_prompts.md`): anything tall, dark or hard-edged is taken for an obstacle, and
never ask for something that is the ground itself.

<!-- paint: art_source/gemini/map_pilot/lair_leavings_a.png | attach: art_source/gemini/map_pilot/refs/field_pieces.png | prefix: Create an image, square 1:1, in the same pixel art, view and colours as the attached picture (it shows litter from the same battlefields: copy none of it). | grid: 3x3 -->
> [the map style above]
>
> A sheet of **nine small pieces of litter lying flat on a battlefield's ground**, an exact 3x3 grid of equal square cells filling the whole
> picture. The background of every cell, and between the cells, is **one flat, pure magenta (#FF00FF)** with nothing on it: **no earth, no
> grass, no shadow under the pieces**, no grid lines. Nothing on the pieces is pink, purple or magenta. Each cell holds one thing, or one loose scatter
> of small things of one kind, in the middle with a wide margin all round, seen **from high above**, lying **flat**: nothing stands up, nothing
> is thicker than a hand. Fighters stand on top of them, so they are quiet: low contrast, no large black areas. Each is drawn as if only
> **32 pixels wide**. The nine:
>
> 1. **Spilled gold dust.** A torn little leather purse, flat and empty, and from its mouth a **thin fan of dull yellow grains** thinning out to single
>    specks. Dull ochre gold, no sparkle, no coins. Must **not** look like: a treasure, fire, a heap of sand.
> 2. **A shed ant shell.** The **cast-off husk of an ant as big as a fox, split along the back**, papery and see-through amber-brown, lying on its side
>    in three joined pieces, its six thin legs curled loose beside it. Empty and dry. Must **not** look like: a living insect, a spider, a crab.
> 3. **A gold-digger's sack.** A **flattened hemp sack slit open from end to end**, sun-bleached, its rope still tied at the neck, with one worn sandal
>    lying on it. Must **not** look like: a full sack, a body, a blanket roll.
> 4. **A broken pick.** A **short iron pick head, brown with rust, and its snapped haft a hand's breadth away**, the break pale and splintered. Must **not**
>    look like: a weapon, an anchor, a crossbow.
> 5. **Ant tracks.** Two **wavering lines of tiny paired dots**, close together, crossing once like threads, dull dark brown, broken here and there. Nothing
>    but the dots. Must **not** look like: a rope, writing, a chain.
> 6. **A broken tusk.** One **curved yellow-white boar's tusk, snapped at its thick end**, and beside it two splinters. Must **not** look like: a banana, a
>    horn to blow, a crescent moon.
> 7. **Acorn husks.** A loose scatter of a **dozen chewed acorn cups and split shells**, tan and brown, two whole acorns among them. Must **not** look like: stones,
>    eggs, coins.
> 8. **Scraps of hide.** Three **torn strips of grey-brown boar's hide with stiff bristles along one edge**, curled at the ends. Must **not** look like: leaves,
>    feathers, a whole pelt.
> 9. **Rooted-up stones.** Seven **small flat pale pebbles in a crooked row, with crumbs of dry earth between them**, turned up by a snout. Pale and small.
>    Must **not** look like: boulders, a wall, teeth, a path.

## 3. The moorland ground (one even patch)

<!-- paint: art_source/gemini/map_pilot/ground_moor.png | attach: art_source/gemini/world_map/mountains_a.png | prefix: Create a large, high-resolution image, square 1:1, in the pixel art of the attached sheet: take from it ONLY how crisp it is and the size of its pixels; draw no mountain, no rock of it and no magenta. -->
> [the map style above]
>
> **Every pixel is one flat square of one colour**, all the same size on one grid: no soft edges, no blur, no shades between two colours, no glow. **Nothing in the picture is ever
> drawn twice**: no tuft, clump, stone or pool is a copy of another, and nothing comes back at even distances, in rows or in columns; if the picture were cut in sixteen squares, no two would be alike.
>
> The colours, and nothing between them: grass #5e6a44 over most of it, #4b5638 in the clumps' shade, #737d52 where they catch the light, straw #a8946c and #917a58, peat #45372b, pebbles #8f8d86, heather #6b2f27.
>
> **One even patch of moorland ground seen from straight above**, filling the whole square from edge to edge, as if it were cut out of a moor that goes on
> in every direction: a ground for figures to stand on, so it is **calm and the same everywhere**. Drawn as if the whole picture were only
> **128 pixels wide**, each pixel a big clear square.
>
> The base is **dull olive-green, sparse, weathered grass**, broken into soft uneven clumps of two close greens. Scattered over it evenly, but never in
> rows and never twice the same: **small tufts of three to five dry straw-coloured blades**, all leaning a little to the right with the wind; a few specks of
> dark peat showing through; here and there three or four pebbles no bigger than two pixels; two or three tiny sprigs of faded rust-brown
> heather. The tufts are small beside a man's foot, and all of a size.
>
> **Every part of the picture is as light, as dark, as green and as busy as every other part**: no lighter middle, no darker corners, no light
> falling from one side, no big shape the eye goes to. It must **not** have: a path, a puddle, a stone bigger than a pebble, flowers, a bush, a tree, a
> hill, an edge or a border, a horizon, any shadow, any repeated pattern, any bright green.

## 4. The muddy road (one even patch)

<!-- paint: art_source/gemini/map_pilot/ground_road.png | attach: art_source/gemini/world_map/mountains_a.png | prefix: Create a large, high-resolution image, square 1:1, in the pixel art of the attached sheet: take from it ONLY how crisp it is and the size of its pixels; draw no mountain, no rock of it and no magenta. -->
> [the map style above]
>
> **Every pixel is one flat square of one colour**, all the same size on one grid: no soft edges, no blur, no shades between two colours, no glow. **Nothing in the picture is ever
> drawn twice**: no tuft, clump, stone or pool is a copy of another, and nothing comes back at even distances, in rows or in columns; if the picture were cut in sixteen squares, no two would be alike.
>
> The colours, and nothing between them: mud #5c4a37 over most of it, #45372b and #2f261f in the dents, #765f45 on their lips, pebbles #8f8d86 and #aba79c, wet #4f6470 and #3a4d59, straw #a8946c.
>
> **One even patch of trampled mud seen from straight above**, filling the whole square from edge to edge, as if it were cut out of a wide muddy yard that goes
> on in every direction. It is the ground of roads that may run **any way**, so nothing in it points one way: no ruts, no wheel tracks, no
> rows. Drawn as if the whole picture were only **128 pixels wide**, each pixel a big clear square.
>
> The base is **cold dark-brown mud in three close tones**, kneaded by a thousand feet: shallow overlapping dents of boots and hooves going every which way, each
> with a slightly lighter lip on its lower right. Scattered evenly, never in rows and never twice the same: small pale pebbles, most of them half sunk;
> **thin flat slivers of grey-blue wet** in a few of the dents, none wider than a boot; crumbs of dry lighter earth; now and then one trodden straw.
>
> **Every part of the picture is as light, as dark and as busy as every other part**: no lighter middle, no darker corners, no big shape the eye goes to. It
> must **not** have: ruts, tracks in a line, a large puddle, grass, leaves, planks, a stone bigger than a pebble, an edge or a border, any long
> shadow, any repeated pattern, any orange or red earth.
