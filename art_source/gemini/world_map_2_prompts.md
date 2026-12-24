# The world map, part 2: the big set, every region its own land (step 41)

The owner, 2026-12-23: "I like how it's coming in shape, but I think we can do better, much better... I also mean in variety... With my gemini usage at almost no limit at all, we can go to
perfection in quality and variety".

The look to paint towards is `world_map/layout.png`: part 1's eleven pictures, cut on their own pixels and laid out with shadows and soft borders (`tools/world_map_layout.py`). What it still lacks is **summits great
enough to rule a range**, water that is painted, tilled land, and **a different country in every region**: today the North is the Heartlands with snow on it.

**What part 1 taught, and is in the shared text below:**
- Gemini's sheets are true pixel pictures, **exactly 256 pixels across** (the trees 128), enlarged. So each sheet is asked for as that, and each piece by its real width in those pixels. Cut on that grid nothing is lost; shrunk to any other size it turns to noise.
- **So a piece's size is its cell's.** Great mountains need a sheet of four; single trees sit small in cells of twenty-five.
- Rock is never mirrored in the game (the light would come from the wrong side): variety has to be painted.
- Pale rubble skirts under the mountains read as a line between two peaks: the foot is **the same dark rock breaking up**, not sand.
- A ground's prompt never attaches a repeated tile.
- **Continuity** (the owner, 2026-12-23: "certainly not giving continuity feel"): single splendid mountains side by side stay single. A range became one only when its peaks were **one family of rock, set shoulder to shoulder, their feet hidden**. So
  every mountain sheet now carries that (*one range*), and there are two new kinds: **whole stretches of range** whose ends lie over each other, and **slopes** that are half mountain and half plain.

**In what order**: the Heartlands first (sheets 1 to 12), all of it; Claude cuts it and lays it out before the other regions are painted, so what it teaches goes into them. After that the regions in any order.

| Region | Its land | Sheets |
|---|---|---|
| The Heartlands, and everywhere temperate | dark forests, walled towns, tilled strips, grey ranges | 1 to 12 |
| The West | misty moors, tors, mossy oakwoods, standing stones | 13 to 16 |
| The East | long wooded ridges, birch and larch, steppe, burial mounds | 17 to 21 |
| The South | pale limestone, cypress and olive, a fallen empire | 22 to 27 |
| The North | ice peaks, snow-laden firs, frozen bog, barrows | 28 to 38 |
| The Desert | red rock, dunes, palms, buried tombs | 39 to 48 |
| Swamps again | the drowned wood, at the trees' own size | 49 |

If a sheet comes out soft: *"The same picture as true pixel art: exactly 256 big square pixels across, each one flat colour, no shades between them."* If two pieces are alike, name them and ask for one again from its own words.

## The shared text

<!-- paint-style: true pixels -->
> **True pixel art, perfectly crisp.** The whole picture is **one small pixel picture, exactly 256 pixels wide and 256 pixels high, enlarged without any smoothing**: every one of its pixels is a big flat square of one colour, all the
> same size, on one single grid. No soft edges, no blur, no glow, no gradients, no anti-aliasing, no shades between two neighbouring colours, no detail finer than one of those pixels, no JPEG smears. Shapes are placed by hand,
> pixel by pixel, as a master of 16-bit strategy games would: clear planes of light and shade in three to five flat tones, texture made of deliberate small strokes, a dark outline one pixel thick only where a thing meets the background.
> **Small things are made simpler, never finer**: a twig, a rope, a spoke, a rib, a rag is one whole such pixel wide; a wall is a few dark strokes, not every stone; leaves are clumps of pixels, never single leaves; what would need a smaller pixel is left out.

<!-- paint-style: piece sheet -->
> A sheet of separate pieces for the world map of a grim, low-fantasy mercenary game. **One view for all**: from above at an angle, as a bird sees the land it flies over; we see the front of each thing and a little of its top. **One light for all**:
> cold daylight from the upper left; left faces lit, right faces dark. Muted, weathered colours. Bleak, windswept, ancient; nothing bright, lush, cute, clean, toy-like or neatly symmetrical.
>
> The background, in every cell and between them, is **one flat, pure magenta (#FF00FF)** and nothing else: no ground plane, no lawn, no cast shadow, no mist, no grid lines. Nothing on the pieces is pink, purple or magenta. Each piece is **whole**, touches no edge
> and no neighbour. **Its foot is ragged**, breaking up into a few loose dark bits of the same stuff it is made of, never a straight line, a disc, a pale skirt of sand or a tile of earth: in the game the pieces stand close and overlap, and the foot of one must vanish behind the next.
> **No two share a silhouette, a height, a lean or a shade**: if two could be taken for the same one, one of them is wrong. No people, no animals, no text, no letters, no numbers, no frames.

<!-- paint-style: one range -->
> **These are parts of one range, not single mountains to look at.** In the game they are set shoulder to shoulder and one behind another until nobody
> can tell where one ends, so they are **one family**: the same rock, the same direction of its strata (falling from the upper right to the lower left),
> the same way of breaking, the same steepness, the same few tones. **Each runs out low at both its sides** in ridges and broken shoulders that a
> neighbour can stand on: never an upright wall at the side, never a round or square outline, never a thing alone on a base. **Their lower third is
> plainer and darker than their top**, only slopes and gullies, for the next one in front will hide it. They differ in their summits, their gullies,
> their snow and the run of their ridges.

<!-- paint-style: even ground -->
> **One even patch of ground seen from straight above**, filling the whole square from edge to edge, as if cut out of a land that goes on in every direction. Things stand on it and it repeats across a map, so it is **calm and the same everywhere**: every part as light, as dark and as
> busy as every other, no lighter middle, no darker corners, no light falling from one side, no big shape the eye goes to. **Nothing in it is ever drawn twice**: no tuft, stone or clump is a copy of another, and nothing comes back at even distances, in rows or in columns.

## The Heartlands, and everywhere temperate

### 1. The great mountains, first four

`world_map/giants_a`, 2x2, 4 pieces: `giants_a_1` to `giants_a_4`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/giants_a.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 2x2 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **2 columns by 2 rows, 4 pieces, each in the middle of its own cell of 128 by 128 pixels and about 113 pixels wide** (unless its line says it is
> smaller). These are **the kings of a range**, two or three to a whole map: vast, many-summited masses, much wider than high, built of dozens of
> separate ribs, gullies, ledges and hanging snowfields, so that the eye can wander in them. The rock is slate grey and brown grey, pale and cold where
> lit, blue-black in the shade.
>
> Each is a place with a name, and is known from the others at a glance:
>
> 1. **The Old King.** One huge blunt summit with a broken crown of rock teeth, its shoulders falling in five long ridges like the folds of a cloak; two
>    glaciers, dirty grey, hang in the folds and end in black rubble.
> 2. **The Gate.** Two leaning summits of unequal height over a deep black gorge that runs down between them, a thread of white water at its bottom;
>    long broken ridges fall away from both, out to the sheet's left and right.
> 3. **The Anvil.** A massive summit cut off slantwise, its broken top a long tilted snowfield; under it a cliff of vertical flutes that sinks into ribs
>    and dark scree on both sides.
> 4. **The Hounds.** A long row of seven leaning, fang-like peaks, all bent the same way as if by one wind, climbing in height toward the right; snow
>    only in the notches between them.
>
> They must **not** look like: neat triangles or cones, white-capped postcard Alps, a volcano, a castle, crystals, a green hill, four versions of one
> mountain.

### 2. The great mountains, four more

`world_map/giants_b`, 2x2, 4 pieces: `giants_b_1` to `giants_b_4`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/giants_b.png | attach: art_source/gemini/world_map/mountains_b.png; art_source/gemini/world_map/giants_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 2x2 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **2 columns by 2 rows, 4 pieces, each in the middle of its own cell of 128 by 128 pixels and about 113 pixels wide** (unless its line says it is
> smaller). These are **the kings of a range**, two or three to a whole map: vast, many-summited masses, much wider than high, built of dozens of
> separate ribs, gullies, ledges and hanging snowfields, so that the eye can wander in them. The rock is slate grey and brown grey, pale and cold where
> lit, blue-black in the shade.
>
> Different again from the four of the second attached sheet:
>
> 1. **The Mother.** A wide mountain with a deep round bowl in its lap, open to us, a small black lake lying in the bowl and steep ribbed walls curving
>    round it like arms.
> 2. **The Stair.** A mountain broken into six giant steps going up from the lower left to a sharp summit at the upper right; every step a ledge of dull
>    brown turf over a dark cliff.
> 3. **The Drowned Ship.** One long narrow ridge like an upturned keel, many-toothed, sinking at both its ends into its own ribs; a raw brown landslide
>    in its middle.
> 4. **The Three Judges.** Three heavy, hunched summits close together, ice-scraped but still sharp along their crests, the middle one lowest, deep
>    shadow between them, a high waterfall coming down the left gap.
>
> They must **not** look like: any mountain of the attached sheets, neat triangles, postcard Alps, a volcano, eggs or boulders, a castle, crystals.

### 3. Wooded mountains

`world_map/peaks_c`, 3x3, 9 pieces: `peaks_c_1` to `peaks_c_9`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/peaks_c.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 3x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels and about 75 pixels wide** (unless its line says it is
> smaller). Middle mountains, lower and older than the grey ones, **with black fir forest climbing their sides** and bare rock only at the top.
>
> The trees on them are tiny, a pixel or three each, thick as fur below and thinning out upward. The nine:
>
> 1. A round-backed mountain furred to the top, one bald grey brow.
> 2. A steep peak, forest to its waist, a long pale rock-slide cut down through the trees.
> 3. Two wooded shoulders with a dark ravine between, mist-grey rock at its head.
> 4. A long crest with a mane of single firs standing against nothing along its top.
> 5. A mountain burned on one side: grey dead poles on black earth, living fir on the other.
> 6. A cliff-faced mountain, forest above and forest below, the bare band between them streaked with rust.
> 7. A low wide mountain with three clearings in its woods, pale as scars.
> 8. A sharp hooked rock rising alone out of a skirt of forest twice its width.
> 9. A wooded ridge falling in waves from high at the left to nothing at the right.
>
> They must **not** look like: green hills, broccoli, Christmas trees, snow-capped peaks, bare grey mountains.

### 4. Whole stretches of the grey range

`world_map/ranges_a`, 1x3, 3 pieces: `ranges_a_1` to `ranges_a_3`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/ranges_a.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. Copy none of its pieces. | grid: 1x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **1 column by 3 rows: three long pieces, one under another, each about 236 pixels wide and 60 to 78 high**, filling the picture's width but touching
> no edge. Each is **a whole stretch of mountain range**, a dozen summits and more on one unbroken crest that wanders up and down across the picture,
> spurs running down from it toward us with dark valleys between. **At its left and at its right end it sinks and breaks up into low ridges and loose
> rock**, so that two stretches can be laid over each other's ends and go on as one.
>
> Slate grey and brown grey, old snow in the high gullies. The three:
>
> 1. A crest highest at its left third, falling in five uneven steps toward the right; two broad spurs come down toward us.
> 2. A sagging crest: two high groups of summits and between them a long low saddle, a pass, with a dark valley winding down from it.
> 3. A ragged, nearly level crest of many small teeth, one great summit standing over them right of the middle, a hanging glacier under it.
>
> They must **not** look like: three separate mountains in a row, a zigzag line, a wall, one mountain copied along, neat triangles, a skyline cut off
> flat below.

### 5. Where the range comes down into the plain

`world_map/slopes_a`, 3x3, 9 pieces: `slopes_a_1` to `slopes_a_9`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/slopes_a.png | attach: art_source/gemini/world_map/mountains_b.png; art_source/gemini/world_map/hills_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. Copy none of its pieces. | grid: 3x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **3 columns by 3 rows, 9 pieces, each about 76 pixels wide and low.** Each is **half mountain and half hill**: its upper, back part is the grey rock
> of the first attached sheet, its lower, front part the dull olive turf of the second, and **the one turns into the other raggedly, without a line**:
> turf climbing the ledges, rock breaking out of the turf. Their foot fades out into single tufts.
>
> These are what joins a range to the land. The nine:
>
> 1. A long spur, rock at its back, a tame green nose in front.
> 2. A scree slope running out into grass, boulders thinning down it.
> 3. A shelf of turf under a low cliff, three firs on it.
> 4. A dry stream bed coming down between two rocky knees.
> 5. A hillside broken by five ribs of stone, all slanting the same way.
> 6. A green shoulder with a raw landslip on it.
> 7. Firs climbing in a broken line up between rocks.
> 8. A hollow with a small bog under a crag.
> 9. A grassy ridge with a stone spine that sinks out of sight toward us.
>
> They must **not** look like: a mountain, a plain hill, a rock lying on a lawn, a sharp border between green and grey, bright green.

### 6. The broadleaf wood in its dull summer green

`world_map/broad_a`, 5x5, 25 pieces: `broad_a_1` to `broad_a_25`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/broad_a.png | attach: art_source/gemini/world_map/trees_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, view and light as the attached sheet. These are other plants: copy none of its pieces. | grid: 5x5 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels.** The game sets them by the hundred, close together, until
> their crowns close over the ground, so a tree in leaf is **solid and dark at its foot**, with no lawn under it. **Each row is one kind, and the five
> of a row are five different individuals of it**, never one tree copied: another height, another lean, another gap in the crown, another shade. A
> single tree is **14 to 24 pixels wide**, small in its cell; a clump 28 to 40.
>
> An old Heartlands wood: heavy, dark, damp. Olive, bottle green, brown green; a branch or two showing dead in nearly every crown.
>
> 1. **Row 1:** **oaks**, broad and heavy, each crown in five to eight uneven lumps.
> 2. **Row 2:** **beeches and limes**, taller than wide, smoother crowns, a slip of grey trunk.
> 3. **Row 3:** **small and young trees**: hazel, rowan with a few dull red berries, crab apple, a sapling, a holly.
> 4. **Row 4:** **clumps of three to six trees grown together**, wide, ragged-topped, black at the foot.
> 5. **Row 5:** **the wood's edge and its dead**: a hollow oak, a fallen trunk with its roots up, a stump with shoots, a lightning-split tree, a tangle
>    of bramble.
>
> They must **not** look like: green balls on sticks, broccoli, an orchard, a park, palm trees, autumn reds, 25 copies of five trees.

### 7. Small things that grow and lie on open land

`world_map/small_a`, 5x5, 25 pieces: `small_a_1` to `small_a_25`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/small_a.png | attach: art_source/gemini/world_map/open_land_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, view and light as the attached sheet. These are other plants: copy none of its pieces. | grid: 5x5 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels, and each only 8 to 22 pixels wide**, small in its cell. **Each row is one kind, and the five of a row are five different ones of
> it**, never one thing copied: another outline, another size, another shade.
>
> These are strewn thinly over open country and thickly along roads, woods and water. All are low, close to the
> ground's own colours.
>
> 1. **Row 1:** **grass**: a tall dry tuft, a flattened swirl, a patch of sedge, a ragged ring of darker green, a strip of long pale hay-grass.
> 2. **Row 2:** **flowers and herbs, dull ones**: yarrow, a smear of poppies, thistles, mugwort, a patch of small dirty-yellow flowers.
> 3. **Row 3:** **bushes**: gorse, broom, dog rose with hips, juniper, elder.
> 4. **Row 4:** **stones**: one mossy boulder, two leaning together, a scatter of seven pale ones, a flat slab with straw round it, a split rock.
> 5. **Row 5:** **leavings**: a molehill row, a badger's earth, a fallen branch, a puddle with a rim of mud, a patch of bare trampled earth.
>
> They must **not** look like: trees, a garden, bright flowers, mushrooms from a fairy tale, treasure, things to click on.

### 8. Tilled land

`world_map/fields_a`, 3x3, 9 pieces: `fields_a_1` to `fields_a_9`, left to right, top to bottom.

The first try (`world_map/first/fields_a.jpeg`, 2026-12-24) has the right fields but pixels far finer than every other sheet's; cut on the map's grid its sheaves, trees and cabbages turn to mush.

<!-- paint: art_source/gemini/world_map/fields_a.png | attach: art_source/gemini/world_map/refs/fields_a_256.png; art_source/gemini/world_map/open_land_a.png | prefix: Create a large, high-resolution image, square 1:1: the first attached picture drawn again as crisp, true pixel art. | grid: 3x3 | note: the fields AGAIN: the same nine, on big pixels like the other sheets -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things lost. **Keep every piece, its
> place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 85 to a cell, not one detail finer than such a pixel. What the smear has lost is drawn anew with a few
> deliberate pixels, as its line below says. The second attached picture shows how crisp a finished sheet is: take only that from it, none of its pieces.
>
> [the true pixels above]
>
> [the piece sheet above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels and about 75 pixels wide** (unless its line says it is
> smaller). **Flat patches of worked land, seen from above at an angle**, to lie round villages. Their edges are uneven: a hedge here, a ditch there,
> furrows running out into rough grass.
>
> Nothing in them is higher than a hedge but where said. The nine:
>
> 1. Five long strips side by side, straw stubble and dark plough by turns, bending a little like a river.
> 2. A field of ripe barley, dull gold, one corner cut and stooked in sheaves.
> 3. Ploughed earth, near black, furrows curving round a boulder nobody could move, crows as three black specks.
> 4. A walled orchard: twelve small crooked trees in uneven rows inside a tumbled stone wall.
> 5. A fallow field gone to thistles, a broken harrow left in it.
> 6. A hay meadow half mown, five round haycocks.
> 7. Cabbage and bean plots in small squares, a wattle fence, a scarecrow no taller than the fence twice over.
> 8. A flooded field, furrows showing through still grey water.
> 9. A burnt field: black stubble, grey ash in the furrows, one green edge left.
>
> They must **not** look like: a chessboard, bright green lawns, a modern farm, tractor lines, a garden with paths, a house.

### 9. Great hills

`world_map/hills_b`, 3x3, 9 pieces: `hills_b_1` to `hills_b_9`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/hills_b.png | attach: art_source/gemini/world_map/hills_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 3x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels and about 75 pixels wide** (unless its line says it is
> smaller). Bigger, slower hills than the attached sheet's, **70 to 78 pixels wide and low**, of the same dull olive turf, dry on the crown and dark in
> the folds. **Their foot fades out into single tufts** with no outline along the bottom.
>
> The nine:
>
> 1. A whale-backed down with a chalk scar on its flank.
> 2. A hill with three long spurs like a lion's paw.
> 3. A deep dry valley between two hills, sheep-tracks along both sides as fine lines.
> 4. A hill crowned by a ragged clump of eleven pines.
> 5. A hill terraced by old ploughing, long shallow steps catching the light.
> 6. A hill with a quarry bitten out of it, pale stone, a black hole at the back.
> 7. Rolling ground: five low swells one behind another, each a little greyer.
> 8. A steep scarp, gentle on the left, dropping off sharply at the right in brown earth.
> 9. A hill with a sunken lane winding up it between two dark hedges.
>
> They must **not** look like: mountains, loaves lying on grass, golf-course green, burial mounds with doors, anything of the attached sheet.

### 10. Lake water

<!-- paint: art_source/gemini/world_map/ground_water.png | attach: art_source/gemini/map_pilot/ground_moor.png | prefix: Create a large, high-resolution image, square 1:1, in the pixel art of the attached picture: take from it ONLY how crisp it is and the size of its pixels; draw nothing that is in it, and no magenta. -->
> [the true pixels above]
>
> [the even ground above]
>
> **Deep, cold, still lake water under an overcast sky.** Slate blue and blue-black, broken by **short level strokes of light one pixel high and three
> to nine pixels long**, thinly and unevenly strewn; between them faint darker drifts where the wind has not touched it; now and then a pinprick of foam
> or a drowned leaf.
>
> The colours, and nothing between them: #1f2a33 and #2b3a45 over most of it, #3a4d59 in the drifts, #4f6470 in the strokes, a very few #6a7f88.
>
> It must **not** have: waves in rows, a shore, fish, lily pads, a reflection of the sun, bright blue, wavy lines running across the whole picture.

### 11. What lies along water

`world_map/shore_a`, 4x4, 16 pieces: `shore_a_1` to `shore_a_16`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/shore_a.png | attach: art_source/gemini/world_map/swamp_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 4x4 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 56 pixels wide** (unless its line says it is
> smaller). Pieces for the banks of lakes and rivers and for the water near them. What stands in water **ends below in a few broken dark strokes of
> water**.
>
> The sixteen:
>
> 1. A tall stand of reeds.
> 2. A low bed of rushes, half in water.
> 3. Five boulders, wet and black below, dry and grey above.
> 4. A tongue of pebble beach, long and thin.
> 5. A leaning alder, its roots washed bare.
> 6. A mud bank with bird tracks.
> 7. A fallen tree with its crown in the water.
> 8. Three rocks breaking the surface, a ring of foam round each.
> 9. A small grassy islet with one bent birch.
> 10. A jetty of six planks, one missing.
> 11. A drift of dead branches caught together.
> 12. A patch of flat lily leaves, no flowers.
> 13. A sandbank, just showing, pale brown.
> 14. A rowing boat drawn up and turned over.
> 15. Fishing stakes with a torn net.
> 16. A gravel ford: a pale broken line of stones.
>
> They must **not** look like: a tropical beach, blue sea, a harbour, a pretty pond, a sailing ship.

### 12. The floor of a broadleaf wood

<!-- paint: art_source/gemini/world_map/ground_leaf.png | attach: art_source/gemini/map_pilot/ground_moor.png | prefix: Create a large, high-resolution image, square 1:1, in the pixel art of the attached picture: take from it ONLY how crisp it is and the size of its pixels; draw nothing that is in it, and no magenta. -->
> [the true pixels above]
>
> [the even ground above]
>
> **The floor of an old oak and beech wood**: last year's leaves lying in layers, dead brown, rust and grey, curled and rotting, with black earth
> between them, cushions of dull moss, a twig, the back of a root, a beech husk. It shows only in chinks between trees, so it is **dark and quiet**.
>
> The colours, and nothing between them: #2f261f and #45372b over most of it, #5c4a37 and #6b2f27 in the leaves, #765f45 on a few edges, moss #2c3326
> and #3a4430.
>
> It must **not** have: a tree, a trunk, a path, a pool of sunlight, bright orange, green grass, mushrooms bigger than two pixels.

## The West: misty moors, tors, mossy oaks, standing stones

### 13. Moors and tors

`world_map/west_hills`, 3x3, 9 pieces: `west_hills_1` to `west_hills_9`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/west_hills.png | attach: art_source/gemini/world_map/hills_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 3x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels and about 75 pixels wide** (unless its line says it is
> smaller). **High wet moorland**: grey-green and heather-brown, **70 to 78 pixels wide and low**, granite breaking through. Their foot fades out into
> single tufts.
>
> The nine:
>
> 1. A hill with a tor on it: a pile of flat grey slabs like stacked loaves.
> 2. A brown heather hill with a grey burn running down it in a crooked line.
> 3. A long moor with peat hags: black cut banks, wet and glistening.
> 4. A round green hill with a ring ditch and bank on top, broken by one gate.
> 5. A sea-cliff headland: turf above, a black layered cliff at its right.
> 6. Two hills with a boulder field poured between them.
> 7. A hill with one giant slab standing on edge on its shoulder.
> 8. A low bald hill of bare rock pavement, grass in its cracks.
> 9. A steep hill striped by stone-runs, a lone thorn tree at the top.
>
> They must **not** look like: Heartlands hills, purple heather, mountains, golf courses, anything of the attached sheet.

### 14. Mossy oakwood and thorn

`world_map/west_trees`, 5x5, 25 pieces: `west_trees_1` to `west_trees_25`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/west_trees.png | attach: art_source/gemini/world_map/trees_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, view and light as the attached sheet. These are other plants: copy none of its pieces. | grid: 5x5 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels.** The game sets them by the hundred, close together, until
> their crowns close over the ground, so a tree in leaf is **solid and dark at its foot**, with no lawn under it. **Each row is one kind, and the five
> of a row are five different individuals of it**, never one tree copied: another height, another lean, another gap in the crown, another shade. A
> single tree is **14 to 24 pixels wide**, small in its cell; a clump 28 to 40.
>
> A rain forest of the cold West: **everything is bearded with moss and lichen, grey-green, wet and twisted**. Trunks show, crooked as old hands.
>
> 1. **Row 1:** **ancient dwarf oaks**, wider than high, limbs snaking level, moss hanging.
> 2. **Row 2:** **yews**, squat, near black, red-brown trunks fluted like bundles of ropes.
> 3. **Row 3:** **hawthorns and blackthorns** bent hard to the right by the sea wind, five different bends.
> 4. **Row 4:** **clumps of mossy oak** grown into one another, dark tunnels under them.
> 5. **Row 5:** **holly, ivy-eaten dead trees, ferns**: a holly, an ivy tower with no tree left in it, two fern banks of rust brown, a thorn tree hung
>    with small faded rags.
>
> They must **not** look like: an ordinary green wood, jungle, palm trees, a tree with a face, Heartlands oaks.

### 15. What the old people left

`world_map/west_marks`, 4x4, 16 pieces: `west_marks_1` to `west_marks_16`, left to right, top to bottom.

The first try (`world_map/first/west_marks.jpeg`, 2026-12-24) has the right stones but pixels far finer than every other sheet's. Shrunk to the grid (`world_map/refs/west_marks_256.png`) it already holds nearly as well as a sheet painted on it: if this one comes out no better, that one is used.

<!-- paint: art_source/gemini/world_map/west_marks.png | attach: art_source/gemini/world_map/refs/west_marks_256.png; art_source/gemini/world_map/open_land_a.png | prefix: Create a large, high-resolution image, square 1:1: the first attached picture drawn again as crisp, true pixel art. | grid: 4x4 | note: the West's stones AGAIN, on big pixels. The least urgent: the shrunk first try nearly holds -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things lost. **Keep every piece, its
> place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 64 to a cell, not one detail finer than such a pixel. What the smear has lost is drawn anew with a few
> deliberate pixels, as its line below says. The second attached picture shows how crisp a finished sheet is: take only that from it, none of its pieces.
>
> [the true pixels above]
>
> [the piece sheet above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 56 pixels wide** (unless its line says it is
> smaller). **Small, half sunk in the turf, 24 to 50 pixels wide**; grey stone, lichen, silence.
>
> The sixteen:
>
> 1. A dolmen: three uprights and a huge capstone.
> 2. A pair of tall thin stones leaning toward each other.
> 3. A ring of nine stones, no two alike.
> 4. A stone with a round hole through it.
> 5. A fallen giant of a stone, broken in three.
> 6. A long barrow, grassed over, its stone mouth blocked.
> 7. A weathered high cross with a ring, half its arm gone.
> 8. A round tower, roofless, very thin.
> 9. A clapper bridge of flat slabs over a trickle.
> 10. A drystone beehive hut, its roof fallen in.
> 11. A holy well: a ring of stones, a bush with rags beside it.
> 12. A turf cutter's stacks along a black trench.
> 13. A row of five stones going down in height.
> 14. A cairn with white quartz pebbles on it.
> 15. The ribs of an old boat, far from any water.
> 16. A stone chair on a knoll.
>
> They must **not** look like: a graveyard with crosses in rows, Stonehenge complete, glowing runes, a village, anything new.

### 16. Wet heath

<!-- paint: art_source/gemini/world_map/ground_heath.png | attach: art_source/gemini/map_pilot/ground_moor.png | prefix: Create a large, high-resolution image, square 1:1, in the pixel art of the attached picture: take from it ONLY how crisp it is and the size of its pixels; draw nothing that is in it, and no magenta. -->
> [the true pixels above]
>
> [the even ground above]
>
> **Wet western moorland**: heather gone brown, bleached deer-grass, sphagnum in dull red and sour green, small black pools no bigger than a bucket, a
> crumb of white quartz. More brown than green.
>
> The colours, and nothing between them: #5c4a37 and #45372b in the heather, #4b5638 and #5e6a44 in the grass, #6b2f27 in the moss, #917a58 in the dead
> grass, #1b1a1d in the pools, a speck of #aba79c.
>
> It must **not** have: purple, flowers, a path, a stone larger than a pebble, a stream, bright green.

## The East: wooded ridges, birch and larch, the steppe

### 17. Long ridges of the East

`world_map/east_mountains`, 3x3, 9 pieces: `east_mountains_1` to `east_mountains_9`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/east_mountains.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 3x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels and about 75 pixels wide** (unless its line says it is
> smaller). **Old, rounded, endless mountains**: long dark backs one behind another, forest on their flanks and bald yellow-brown pastures on their
> tops; rock only here and there.
>
> The nine:
>
> 1. A very long level ridge, bald on top, forest hanging below like a fringe.
> 2. Three ridges one behind another, each a shade bluer.
> 3. A humped mountain with a high meadow and one tiny black hut in it.
> 4. A ridge with a row of rock towers along it like broken teeth.
> 5. A forested pyramid, blunt, its top cut off by a pale landslip.
> 6. Two backs with a pass between them, a thin track going over.
> 7. A mountain split by a river gorge, black walls, a grey thread below.
> 8. A ridge bristling with dead trees after a storm, all fallen one way.
> 9. A lone wide mountain with cloud-grey scree in long tongues.
>
> They must **not** look like: sharp grey peaks, snow, green lawns, neat triangles, the wooded mountains of the Heartlands.

### 18. Whole stretches of the eastern ridges

`world_map/east_ranges`, 1x3, 3 pieces: `east_ranges_1` to `east_ranges_3`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/east_ranges.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. Copy none of its pieces. | grid: 1x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **1 column by 3 rows: three long pieces, one under another, each about 236 pixels wide and 60 to 78 high**, filling the picture's width but touching
> no edge. Each is **a whole stretch of mountain range**, a dozen summits and more on one unbroken crest that wanders up and down across the picture,
> spurs running down from it toward us with dark valleys between. **At its left and at its right end it sinks and breaks up into low ridges and loose
> rock**, so that two stretches can be laid over each other's ends and go on as one.
>
> Not sharp: **long rounded backs, forest on their flanks like fur, bald yellow-brown pasture along the crest**, rock only in the steepest places. The
> three:
>
> 1. One very long back, its line hardly rising, seven dark spurs like the legs of a sleeping beast.
> 2. Three ridges overlapping like waves, each further one greyer and bluer.
> 3. A crest broken by a river gorge, black walls, forest hanging over them.
>
> They must **not** look like: grey sharp peaks, snow, separate hills in a row, a wall, green lawns.

### 19. Birch, larch and lime

`world_map/east_trees`, 5x5, 25 pieces: `east_trees_1` to `east_trees_25`, left to right, top to bottom.

The first try (`world_map/first/east_trees.jpeg`, 2026-12-24) has the right pieces on pixels far finer than the other sheets'. It is asked for again as the fields were, which came back right.

<!-- paint: art_source/gemini/world_map/east_trees.png | attach: art_source/gemini/world_map/refs/east_trees_256.png; art_source/gemini/world_map/west_trees.jpeg | prefix: Create a large, high-resolution image, square 1:1: the first attached picture drawn again as crisp, true pixel art. | grid: 5x5 | note: the East's trees AGAIN, on big pixels, as the fields were -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things lost. **Keep every piece, its
> place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 51 to a cell, not one detail finer than such a pixel. What the smear has lost is drawn anew with a few
> deliberate pixels, as its line below says. The second attached picture shows how crisp a finished sheet is: take only that from it, none of its pieces.
>
> [the true pixels above]
>
> [the piece sheet above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels.** The game sets them by the hundred, close together, until
> their crowns close over the ground, so a tree in leaf is **solid and dark at its foot**, with no lawn under it. **Each row is one kind, and the five
> of a row are five different individuals of it**, never one tree copied: another height, another lean, another gap in the crown, another shade. A
> single tree is **14 to 24 pixels wide**, small in its cell; a clump 28 to 40.
>
> Light, tall, melancholy woods at the edge of the grass. **Pale trunks matter here**: they show between the crowns.
>
> 1. **Row 1:** **birches**, thin chalk-white stems nicked with black, thin drooping crowns of dull yellow-green.
> 2. **Row 2:** **larches**, feathery, tawny gold going brown, straight as masts.
> 3. **Row 3:** **limes and elms**, big, tired, grey-green, a crow's nest in one.
> 4. **Row 4:** **clumps of birch and spruce mixed**, white stems against black.
> 5. **Row 5:** **steppe scrub**: a wild pear, a tangle of blackthorn, a saxaul-like grey bush, a tumbleweed, a dead willow by itself.
>
> They must **not** look like: autumn postcard colours, palm trees, firs only, Christmas trees, cherry blossom.

### 20. What stands on the steppe

`world_map/east_marks`, 4x4, 16 pieces: `east_marks_1` to `east_marks_16`, left to right, top to bottom.

The first try (`world_map/first/east_marks.jpeg`, 2026-12-24) has the right pieces on pixels far finer than the other sheets'. It is asked for again as the fields were, which came back right.

<!-- paint: art_source/gemini/world_map/east_marks.png | attach: art_source/gemini/world_map/refs/east_marks_256.png; art_source/gemini/world_map/west_marks.jpeg | prefix: Create a large, high-resolution image, square 1:1: the first attached picture drawn again as crisp, true pixel art. | grid: 4x4 | note: the East's things AGAIN, on big pixels, and no pink shadows -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things lost. **Keep every piece, its
> place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 64 to a cell, not one detail finer than such a pixel. What the smear has lost is drawn anew with a few
> deliberate pixels, as its line below says. The second attached picture shows how crisp a finished sheet is: take only that from it, none of its pieces.
>
> **No shadow falls on the magenta**: under the watch-tower, the wagon and the bones the background is the same flat #FF00FF as everywhere, with no pink or purple patch.
>
> [the true pixels above]
>
> [the piece sheet above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 56 pixels wide** (unless its line says it is
> smaller). **Small and lonely, 22 to 50 pixels wide**; bleached wood, felt, old bone, dry grass.
>
> The sixteen:
>
> 1. A burial mound with a flat stone on top.
> 2. A stone woman: a squat carved figure holding a bowl, worn faceless.
> 3. A row of three small mounds, one robbed and hollow.
> 4. A wooden idol post, three faces, cracked.
> 5. A cart wheel on a pole.
> 6. A felt tent's frame, stripped bare.
> 7. A well with a long sweep pole.
> 8. A horse skull on a stake with a strip of hide.
> 9. A rick of steppe hay, leaning, propped with a pole.
> 10. A sod hut sunk to its roof.
> 11. A watch-tower of three crossed logs.
> 12. A burnt wagon, only its irons and ribs.
> 13. A ford marked by two stakes with rags.
> 14. A log chapel no bigger than a shed, its small onion dome askew.
> 15. A beekeeper's log hives, five, lying in a row.
> 16. A field of old bones, sun-white, grass through them.
>
> They must **not** look like: a village, a camp with people, a circus, totem poles, anything new or bright.

### 21. The steppe

<!-- paint: art_source/gemini/world_map/ground_steppe.png | attach: art_source/gemini/map_pilot/ground_moor.png | prefix: Create a large, high-resolution image, square 1:1, in the pixel art of the attached picture: take from it ONLY how crisp it is and the size of its pixels; draw nothing that is in it, and no magenta. -->
> [the true pixels above]
>
> [the even ground above]
>
> **Endless dry grassland**: feather-grass combed by the wind in long, uneven, overlapping strokes all leaning a little to the right, straw, dun and
> grey-green, bare baked earth between the roots, a sprig of silver wormwood, a gopher's crumbs.
>
> The colours, and nothing between them: #917a58 and #a8946c over most of it, #765f45 in the shade, #737d52 and #8a9162 in the greener blades, #5c4a37
> where earth shows, a little #aba79c.
>
> It must **not** have: a wheat field, furrows, rows, a path, bright yellow, flowers, stones bigger than a pebble.

## The South: pale limestone, cypress and olive, a fallen empire

### 22. The great mountains of the South

`world_map/south_giants`, 2x2, 4 pieces: `south_giants_1` to `south_giants_4`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/south_giants.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 2x2 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **2 columns by 2 rows, 4 pieces, each in the middle of its own cell of 128 by 128 pixels and about 113 pixels wide** (unless its line says it is
> smaller). **Sun-bleached limestone**: bone white and warm grey where lit, ochre and dull warm brown in the shade, dotted with dark
> round scrub like pepper. These are its kings: vast, dry, carved by water that is gone.
>
> The four:
>
> 1. **The Throne.** A cliff like a high chair-back, two buttresses for its arms, a sloping seat of olive scrub in the middle.
> 2. **The Hundred Caves.** A long pale wall riddled with black cave mouths of every size, a ruined stair climbing to one of them.
> 3. **The Broken Bowl.** A mountain with its whole near side fallen out, showing rings of strata inside, white and ochre.
> 4. **The Oracle.** Three slender pale summits joined below, a deep dark cleft at their middle, a tiny broken row of columns on a ledge.
>
> They must **not** look like: snowy peaks, the grey mountains of the attached sheet, a desert butte, a marble palace.

### 23. Mountains and crags of the South

`world_map/south_mountains`, 3x3, 9 pieces: `south_mountains_1` to `south_mountains_9`, left to right, top to bottom.

The first try (`world_map/first/south_mountains.jpeg`, 2026-12-24) has the right pieces on pixels far finer than the other sheets'. Rock shrinks well: `world_map/refs/south_mountains_256.png` already holds, and is used if this one comes out no better.

<!-- paint: art_source/gemini/world_map/south_mountains.png | attach: art_source/gemini/world_map/refs/south_mountains_256.png; art_source/gemini/world_map/mountains_b.jpeg | prefix: Create a large, high-resolution image, square 1:1: the first attached picture drawn again as crisp, true pixel art. | grid: 3x3 | note: the South's mountains AGAIN, on big pixels. Not urgent: the shrunk first try nearly holds -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things lost. **Keep every piece, its
> place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 85 to a cell, not one detail finer than such a pixel. What the smear has lost is drawn anew with a few
> deliberate pixels, as its line below says. The second attached picture shows how crisp a finished sheet is: take only that from it, none of its pieces.
>
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels and about 75 pixels wide** (unless its line says it is
> smaller). **Sun-bleached limestone**: bone white and warm grey where lit, ochre and dull warm brown in the shade, dotted with dark
> round scrub like pepper.
>
> The nine:
>
> 1. A crooked white peak with scrub to its shoulders.
> 2. A flat-topped limestone block with a fig tree in a crack.
> 3. A ridge of leaning white slabs like toppled books.
> 4. A dry gorge between two walls, a bed of white stones.
> 5. A round hill of bare karst, all holes and edges.
> 6. A cliff with swallow holes and a rust-red stain down it.
> 7. An abandoned marble quarry cut in square steps, one great block left on rollers.
> 8. A twin peak joined by a natural arch.
> 9. A low scatter of white crags sinking into red-brown earth.
>
> They must **not** look like: grey northern rock, snow, desert red rock, clouds, teeth or bones.

### 24. Whole stretches of the southern range

`world_map/south_ranges`, 1x3, 3 pieces: `south_ranges_1` to `south_ranges_3`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/south_ranges.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. Copy none of its pieces. | grid: 1x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **1 column by 3 rows: three long pieces, one under another, each about 236 pixels wide and 60 to 78 high**, filling the picture's width but touching
> no edge. Each is **a whole stretch of mountain range**, a dozen summits and more on one unbroken crest that wanders up and down across the picture,
> spurs running down from it toward us with dark valleys between. **At its left and at its right end it sinks and breaks up into low ridges and loose
> rock**, so that two stretches can be laid over each other's ends and go on as one.
>
> **Sun-bleached limestone**, bone white and warm grey, ochre in the shade, dark round scrub like pepper up to its waist. The three:
>
> 1. A crest of pale broken towers with dry gullies between, scrub climbing in them.
> 2. A long tilted scarp: cliff toward us, its strata one long slanting band from end to end.
> 3. A low tired range with one high white summit left of the middle, a dry white river bed coming out of it.
>
> They must **not** look like: snow, grey northern rock, desert red, separate rocks in a row, a wall.

### 25. Cypress, olive and pine

`world_map/south_trees`, 5x5, 25 pieces: `south_trees_1` to `south_trees_25`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/south_trees.png | attach: art_source/gemini/world_map/trees_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, view and light as the attached sheet. These are other plants: copy none of its pieces. | grid: 5x5 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels.** The game sets them by the hundred, close together, until
> their crowns close over the ground, so a tree in leaf is **solid and dark at its foot**, with no lawn under it. **Each row is one kind, and the five
> of a row are five different individuals of it**, never one tree copied: another height, another lean, another gap in the crown, another shade. A
> single tree is **14 to 24 pixels wide**, small in its cell; a clump 28 to 40.
>
> Dry, resinous, silver and black-green. Dust on every leaf.
>
> 1. **Row 1:** **cypresses**, thin black flames, five heights, one broken.
> 2. **Row 2:** **olives**, grey-silver heads on knotted, split, twisted trunks.
> 3. **Row 3:** **umbrella pines**, flat dark crowns high on bare leaning trunks.
> 4. **Row 4:** **clumps**: three cypresses; an olive grove of five; pines grown together; holm oaks, dark and round; a mixed thicket.
> 5. **Row 5:** **low scrub (maquis)**: a grey-green cushion, a rock rose, a wild fig over a stone, a dead vine on a stump, an aloe-like spiky plant.
>
> They must **not** look like: Christmas trees, palms, a tidy garden, lavender fields, bright green.

### 26. What the empire left

`world_map/south_marks`, 4x4, 16 pieces: `south_marks_1` to `south_marks_16`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/south_marks.png | attach: art_source/gemini/world_map/open_land_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 4x4 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 56 pixels wide** (unless its line says it is
> smaller). **Small ruins sunk in dry grass, 24 to 54 pixels wide**; pale worn marble gone grey, brick, dust.
>
> The sixteen:
>
> 1. Three columns still standing under a piece of beam.
> 2. A single fallen column in five drums.
> 3. A broken arch.
> 4. An aqueduct's last two piers.
> 5. A headless statue, one arm raised.
> 6. A giant stone foot, broken at the ankle.
> 7. A round temple floor with a ring of stumps.
> 8. A milestone, leaning.
> 9. A villa's floor, a grey mosaic under dust.
> 10. An amphitheatre, small, half buried.
> 11. A tomb with a stone door ajar.
> 12. A vineyard gone wild on its terraces.
> 13. A dry fountain with a cracked basin.
> 14. A legion's camp: only its square bank and ditch.
> 15. A beehive kiln, fallen in.
> 16. A shepherd's fold built from carved blocks.
>
> They must **not** look like: a whole white temple, a palace, bright marble, people, statues with faces in detail.

### 27. Dry southern ground

<!-- paint: art_source/gemini/world_map/ground_dry.png | attach: art_source/gemini/map_pilot/ground_moor.png | prefix: Create a large, high-resolution image, square 1:1, in the pixel art of the attached picture: take from it ONLY how crisp it is and the size of its pixels; draw nothing that is in it, and no magenta. -->
> [the true pixels above]
>
> [the even ground above]
>
> **Sun-dried southern earth**: red-brown and ochre, thin yellow grass in broken wisps, crumbs of white limestone, small grey-green cushions of thyme no
> bigger than a fist, cracks fine as hairs.
>
> The colours, and nothing between them: #765f45 and #917a58 over most of it, #8a4232 and #6b2f27 in the redder earth, #a8946c in the grass, #737d52 in
> the thyme, #aba79c and #c9c4b6 in the stones.
>
> It must **not** have: sand dunes, a path, tiles, bushes, green lawn, orange, a crack that runs across the picture.

## The North: ice peaks, laden firs, barrows

### 28. The great mountains of the North

`world_map/north_giants`, 2x2, 4 pieces: `north_giants_1` to `north_giants_4`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/north_giants.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 2x2 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **2 columns by 2 rows, 4 pieces, each in the middle of its own cell of 128 by 128 pixels and about 113 pixels wide** (unless its line says it is
> smaller). **Black rock under deep dirty snow**: the snow is grey-white, blue-grey in the shade, never pure white over large areas; it lies on ledges
> and in gullies and is blown off the edges, where the rock shows near black. These are its kings.
>
> The four:
>
> 1. **The Frost Giant.** A hunched colossus of a mountain, head sunk between two shoulders, a glacier flowing from its lap down to its foot in dirty
>    blue-grey steps.
> 2. **The Axe.** One monstrous blade of black rock, edge upward, too steep for snow but in three long streaks.
> 3. **The Hall.** A long mountain like a turf-roofed hall, its near side a black cliff hung with frozen waterfalls like pillars.
> 4. **The Wolf's Jaw.** A half ring of black fangs round a snowfield, one fang snapped short.
>
> They must **not** look like: neat white triangles, postcard Alps, crystals, ice palaces, clouds, the grey mountains of the attached sheet with white
> paint on them.

### 29. Peaks of the North

`world_map/north_peaks`, 3x3, 9 pieces: `north_peaks_1` to `north_peaks_9`, left to right, top to bottom.

The first try (`world_map/first/north_peaks.jpeg`, 2026-12-24) has the right pieces on pixels far finer than the other sheets'. Rock shrinks well: `world_map/refs/north_peaks_256.png` already holds, and is used if this one comes out no better.

<!-- paint: art_source/gemini/world_map/north_peaks.png | attach: art_source/gemini/world_map/refs/north_peaks_256.png; art_source/gemini/world_map/mountains_b.jpeg | prefix: Create a large, high-resolution image, square 1:1: the first attached picture drawn again as crisp, true pixel art. | grid: 3x3 | note: the North's peaks AGAIN, on big pixels. Not urgent: the shrunk first try nearly holds -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things lost. **Keep every piece, its
> place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 85 to a cell, not one detail finer than such a pixel. What the smear has lost is drawn anew with a few
> deliberate pixels, as its line below says. The second attached picture shows how crisp a finished sheet is: take only that from it, none of its pieces.
>
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels and about 75 pixels wide** (unless its line says it is
> smaller). **Black rock under deep dirty snow**: the snow is grey-white, blue-grey in the shade, never pure white over large areas; it lies on ledges
> and in gullies and is blown off the edges, where the rock shows near black.
>
> The nine:
>
> 1. A steep black pyramid, snow on its left face only, wind-cut.
> 2. A double summit with an ice saddle.
> 3. A ridge with a snow cornice curling over its lee side.
> 4. A stump of a mountain, flat, buried to its shoulders.
> 5. A peak with a frozen waterfall down its middle.
> 6. A ragged crest of six points, each with its own small drift.
> 7. A mountain with a glacier tongue, crevasses as dark hairlines.
> 8. A round fell, white, black boulders pushing through.
> 9. An avalanche scar: a clean bare chute and the heap below, broken trees in it.
>
> They must **not** look like: neat white triangles, postcard Alps, a volcano, ice crystals, green slopes.

### 30. Whole stretches of the northern range

`world_map/north_ranges`, 1x3, 3 pieces: `north_ranges_1` to `north_ranges_3`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/north_ranges.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. Copy none of its pieces. | grid: 1x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **1 column by 3 rows: three long pieces, one under another, each about 236 pixels wide and 60 to 78 high**, filling the picture's width but touching
> no edge. Each is **a whole stretch of mountain range**, a dozen summits and more on one unbroken crest that wanders up and down across the picture,
> spurs running down from it toward us with dark valleys between. **At its left and at its right end it sinks and breaks up into low ridges and loose
> rock**, so that two stretches can be laid over each other's ends and go on as one.
>
> **Black rock under deep dirty snow**, grey-white and blue-grey. The three:
>
> 1. A crest of black fangs, snow packed between them, two glaciers coming down toward us and ending in dark rubble.
> 2. A heavy, rounded, snow-loaded crest with black cliffs only where it is steepest.
> 3. A torn crest with a great snow bowl in its middle, avalanche tracks down every spur.
>
> They must **not** look like: neat white triangles, postcard Alps, clouds, separate mountains in a row, a white wall.

### 31. Where the snow mountains come down

`world_map/north_slopes`, 3x3, 9 pieces: `north_slopes_1` to `north_slopes_9`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/north_slopes.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. Copy none of its pieces. | grid: 3x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **3 columns by 3 rows, 9 pieces, each about 76 pixels wide and low.** Each is **half black mountain and half snowfield**: rock at its back, breaking
> up forward into boulders and then into plain wind-packed grey-white snow, with no line between. Their foot fades into broken drifts.
>
> These join the northern range to the snow plain. The nine:
>
> 1. A spur running out under the snow, its spine showing in four places.
> 2. A fan of avalanche snow with rocks in it.
> 3. A frozen stream between two black knees.
> 4. Laden firs climbing a gully.
> 5. A shelf with a drift curling over it.
> 6. Boulders thinning out down a white slope.
> 7. A brown patch of blown-clear turf under a crag.
> 8. A glacier's dirty snout and its rubble.
> 9. A long low ridge sinking away to nothing.
>
> They must **not** look like: a snowy mountain, a plain snow hill, a rock on a white disc, clouds.

### 32. Crags, drifts and ice

`world_map/north_crags`, 4x4, 16 pieces: `north_crags_1` to `north_crags_16`, left to right, top to bottom.

The first try (`world_map/first/north_crags.jpeg`, 2026-12-24) has the right pieces on pixels far finer than the other sheets'. Rock shrinks well: `world_map/refs/north_crags_256.png` already holds, and is used if this one comes out no better.

<!-- paint: art_source/gemini/world_map/north_crags.png | attach: art_source/gemini/world_map/refs/north_crags_256.png; art_source/gemini/world_map/west_marks.jpeg | prefix: Create a large, high-resolution image, square 1:1: the first attached picture drawn again as crisp, true pixel art. | grid: 4x4 | note: the North's small rocks AGAIN, on big pixels. Not urgent: the shrunk first try nearly holds -->
> **This sheet once more, on the right pixels.** The first attached picture shows the very pieces to paint, each in its cell, already at the right size of pixel but only shrunk by a machine: smeared, its small things lost. **Keep every piece, its
> place, its outline, its size and its colours, and draw it again by hand on that same coarse grid**: 256 big square pixels across the whole picture, 64 to a cell, not one detail finer than such a pixel. What the smear has lost is drawn anew with a few
> deliberate pixels, as its line below says. The second attached picture shows how crisp a finished sheet is: take only that from it, none of its pieces.
>
> [the true pixels above]
>
> [the piece sheet above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 56 pixels wide** (unless its line says it is
> smaller). **Black rock under deep dirty snow**: the snow is grey-white, blue-grey in the shade, never pure white over large areas; it lies on ledges
> and in gullies and is blown off the edges, where the rock shows near black. Small pieces for the feet of the mountains and the open snow, **24 to 56
> pixels wide**.
>
> The sixteen:
>
> 1. Two black boulders with caps of snow.
> 2. A leaning slab hung with icicles.
> 3. A long drift with a knife edge.
> 4. A row of black teeth in snow.
> 5. A frozen spring, a bulge of blue-grey ice.
> 6. A snow-filled hollow ringed by rocks.
> 7. A cracked block of ice as big as a hut.
> 8. A crag with a dwarf birch.
> 9. Scree half buried.
> 10. A cliff no higher than three men, a drift against it.
> 11. A wind-carved snow arch.
> 12. A cairn-like natural stack.
> 13. A black tarn, half frozen.
> 14. A fallen serac in five pieces.
> 15. A hump of bare turf, brown, blown clear.
> 16. A crevasse: a blue-black crooked slit.
>
> They must **not** look like: snowmen, igloos, crystals, pure white blobs, gravel, coal.

### 33. Firs under snow

`world_map/north_trees`, 5x5, 25 pieces: `north_trees_1` to `north_trees_25`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/north_trees.png | attach: art_source/gemini/world_map/trees_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, view and light as the attached sheet. These are other plants: copy none of its pieces. | grid: 5x5 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels.** The game sets them by the hundred, close together, until
> their crowns close over the ground, so a tree in leaf is **solid and dark at its foot**, with no lawn under it. **Each row is one kind, and the five
> of a row are five different individuals of it**, never one tree copied: another height, another lean, another gap in the crown, another shade. A
> single tree is **14 to 24 pixels wide**, small in its cell; a clump 28 to 40.
>
> **Black-green under a heavy load**: the snow lies on the upper left of every bough and bends it; the undersides are nearly black.
>
> 1. **Row 1:** **tall spruces**, laden, each bent another way.
> 2. **Row 2:** **small and half-buried firs**, one only a tip.
> 3. **Row 3:** **dead and broken trees**: grey poles, a snapped trunk, one split by frost, a leaning one caught, a stump with a cap.
> 4. **Row 4:** **clumps** of three to six, their snow run together on top, black below.
> 5. **Row 5:** **northern birch and willow scrub**, leafless, dark red-brown twigs with rime, wind-crippled, five shapes.
>
> They must **not** look like: Christmas trees with decorations, pure white trees, green trees with white dots, blue trees.

### 34. Fells

`world_map/north_hills`, 3x3, 9 pieces: `north_hills_1` to `north_hills_9`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/north_hills.png | attach: art_source/gemini/world_map/hills_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 3x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels and about 75 pixels wide** (unless its line says it is
> smaller). **Low snow-covered hills, 70 to 78 pixels wide**, grey-white, blue-grey in their folds, brown turf and black stone where the wind has
> stripped them. Their foot fades into broken drifts, no outline along the bottom.
>
> The nine:
>
> 1. A long smooth back with one bare brown shoulder.
> 2. Three hills behind one another, bluer and bluer.
> 3. A hill with reindeer paths as fine grey lines.
> 4. A fell with a stone brow, icicles under it.
> 5. A hill with a black gully zigzagging down.
> 6. A hill thinly wooded with stunted birch.
> 7. A hill with a frozen stream like a grey ribbon.
> 8. A steep drift-sided hill, a cornice on top.
> 9. Low rolling snow, five faint swells.
>
> They must **not** look like: pure white blobs, clouds, dunes, igloos, green hills with white paint.

### 35. What the North left standing

`world_map/north_marks`, 4x4, 16 pieces: `north_marks_1` to `north_marks_16`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/north_marks.png | attach: art_source/gemini/world_map/open_land_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 4x4 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 56 pixels wide** (unless its line says it is
> smaller). **Small, dark and half snowed under, 24 to 52 pixels wide**.
>
> The sixteen:
>
> 1. A barrow with a stone door, snow on its back.
> 2. A runestone, its carving worn to scratches.
> 3. A ship outlined in standing stones.
> 4. A longhouse, roof fallen, its posts like ribs.
> 5. A carved dragon-headed post, split.
> 6. A row of shields rotted on a rail.
> 7. A frozen boat, tipped.
> 8. A burnt pyre, black logs, grey ash on the snow.
> 9. A troll-shaped heap of rocks, nothing more than rocks.
> 10. A trapper's lean-to with a frozen hide.
> 11. Fish racks, bare.
> 12. A signal beacon, unlit.
> 13. A well under a little roof, a rope of ice.
> 14. A sledge with one runner gone.
> 15. Three spears stuck upright, rags frozen stiff.
> 16. A lone gate, no fence left.
>
> They must **not** look like: a village, glowing runes, readable letters, Santa's things, people.

### 36. Snow

<!-- paint: art_source/gemini/world_map/ground_snow.png | attach: art_source/gemini/map_pilot/ground_moor.png | prefix: Create a large, high-resolution image, square 1:1, in the pixel art of the attached picture: take from it ONLY how crisp it is and the size of its pixels; draw nothing that is in it, and no magenta. -->
> [the true pixels above]
>
> [the even ground above]
>
> **Old, wind-packed snow**: dirty grey-white with long shallow ripples broken into short uneven pieces, blue-grey in their hollows; here a black tip of
> heather, a blade of dead grass, a pebble, the crust broken and grey beneath.
>
> The colours, and nothing between them: #b9c0c4 and #c9c4b6 over most of it, #d6dadb on the crests, #8f8d86 and #6a7f88 in the hollows, specks of
> #45372b and #2a2a2e.
>
> It must **not** have: footprints, ski tracks, pure white, a path, sparkles, snowflakes, ripples in even rows.

### 37. Ice

<!-- paint: art_source/gemini/world_map/ground_ice.png | attach: art_source/gemini/map_pilot/ground_moor.png | prefix: Create a large, high-resolution image, square 1:1, in the pixel art of the attached picture: take from it ONLY how crisp it is and the size of its pixels; draw nothing that is in it, and no magenta. -->
> [the true pixels above]
>
> [the even ground above]
>
> **Thick dark lake ice**: blue-black and slate, thin white crack lines a few pixels to thirty long going every way and seldom meeting, clouds of
> trapped bubbles, dustings of blown snow in streaks.
>
> The colours, and nothing between them: #2b3a45 and #3a4d59 over most of it, #1f2a33 in the darkest, #4f6470 and #6a7f88 in the bubbles, #b9c0c4 in
> cracks and blown snow.
>
> It must **not** have: a crack across the whole picture, spider-web stars, open water, bright cyan, a skating rink.

### 38. The frozen bog

`world_map/north_swamp`, 4x4, 16 pieces: `north_swamp_1` to `north_swamp_16`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/north_swamp.png | attach: art_source/gemini/world_map/swamp_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 4x4 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 56 pixels wide** (unless its line says it is
> smaller). What stands in a bog under ice, **24 to 56 pixels wide**; each ends below in **a few broken pale strokes of ice**.
>
> The sixteen:
>
> 1. Reeds, frozen, all snapped at one height.
> 2. Tussocks with white caps, five.
> 3. A black birch, rimed.
> 4. A drowned spruce, bare.
> 5. A pool, thin new ice, one hole.
> 6. A slab of upended ice.
> 7. A dead alder clump, roots cased in ice.
> 8. A sunk plank way, two boards showing.
> 9. A hump of peat, black, steaming a little: three grey pixels.
> 10. A frozen bubble field.
> 11. Willow scrub, red-brown twigs.
> 12. A boat's bow sticking out.
> 13. An elk's antlers and skull.
> 14. A low mound of moss, rust red under rime.
> 15. A stump with ice fungus.
> 16. A lump of blue ice with something dark inside.
>
> They must **not** look like: a pretty winter pond, a jungle, crystals, a visible corpse, glowing things.

## The Desert: red rock, dunes, buried tombs

### 39. The great rocks of the Desert

`world_map/desert_giants`, 2x2, 4 pieces: `desert_giants_1` to `desert_giants_4`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/desert_giants.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 2x2 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **2 columns by 2 rows, 4 pieces, each in the middle of its own cell of 128 by 128 pixels and about 113 pixels wide** (unless its line says it is
> smaller). **Red-brown and dull ochre rock in level bands**, rust, brick, tan and dark brown, sand-blasted smooth and undercut at the foot; the shade
> is dark brown, never black. Dusty, not orange. These are its kings.
>
> The four:
>
> 1. **The City of the Dead.** A colossal banded mesa, its cliff cut by time into what might be a hundred doors, none of them made by hands.
> 2. **The Needles.** A forest of nineteen thin spires of every height rising from one long broken base.
> 3. **The Sleeping Lion.** A long low rock mountain, massive head at the left, haunches at the right, only by chance a beast.
> 4. **The Eye.** A high fin of rock pierced by one great round window through which nothing but background shows, rubble below.
>
> They must **not** look like: orange cartoon canyons, cactus country, snow, grey rock, a real sphinx, a castle.

### 40. Buttes and ridges

`world_map/desert_peaks`, 3x3, 9 pieces: `desert_peaks_1` to `desert_peaks_9`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/desert_peaks.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 3x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels and about 75 pixels wide** (unless its line says it is
> smaller). **Red-brown and dull ochre rock in level bands**, rust, brick, tan and dark brown, sand-blasted smooth and undercut at the foot; the shade
> is dark brown, never black. Dusty, not orange.
>
> The nine:
>
> 1. A tall butte on a skirt of scree.
> 2. Two buttes, one leaning on the other.
> 3. A long comb of a ridge, knife-edged.
> 4. A mushroom rock mountain, wide cap, thin foot.
> 5. A stepped mesa of five bands.
> 6. A black basalt cone, broken, alone among the red.
> 7. A slot canyon between two swelling walls.
> 8. A half-buried ridge, sand climbing its left side.
> 9. A fallen butte: one stump and its great blocks.
>
> They must **not** look like: orange cartoon canyons, grey mountains, neat triangles, pyramids.

### 41. Whole stretches of the red range

`world_map/desert_ranges`, 1x3, 3 pieces: `desert_ranges_1` to `desert_ranges_3`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/desert_ranges.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. Copy none of its pieces. | grid: 1x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> [the one range above]
>
> **1 column by 3 rows: three long pieces, one under another, each about 236 pixels wide and 60 to 78 high**, filling the picture's width but touching
> no edge. Each is **a whole stretch of mountain range**, a dozen summits and more on one unbroken crest that wanders up and down across the picture,
> spurs running down from it toward us with dark valleys between. **At its left and at its right end it sinks and breaks up into low ridges and loose
> rock**, so that two stretches can be laid over each other's ends and go on as one.
>
> **Red-brown and dull ochre rock in level bands**, dark brown shade, sand lying up against its feet. The three:
>
> 1. A long banded cliff front, notched by nine dry ravines, towers standing out before it.
> 2. A crest of leaning red fins, all tilted one way.
> 3. A worn-out range, half drowned in sand: humps, ribs and single towers on one line.
>
> They must **not** look like: orange cartoon canyons, one flat-topped block, pyramids, separate buttes in a row.

### 42. Where the red rock goes under the sand

`world_map/desert_slopes`, 3x3, 9 pieces: `desert_slopes_1` to `desert_slopes_9`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/desert_slopes.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. Copy none of its pieces. | grid: 3x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **3 columns by 3 rows, 9 pieces, each about 76 pixels wide and low.** Each is **half red rock and half sand**: banded rock at its back, breaking
> forward into ledges and blocks and then drowned in pale dull sand, with no line between. Their foot fades out in fine ripples.
>
> These join the rock to the dunes. The nine:
>
> 1. A ledge with sand poured over it like a tongue.
> 2. Blocks thinning out down a sand slope.
> 3. A dry wash coming out between two knees, pebbles in it.
> 4. A low red spine diving under.
> 5. A drift climbing a cliff's corner.
> 6. Thorn scrub along the foot of a ledge.
> 7. A buried terrace: three edges showing.
> 8. A gravel fan, dark on pale.
> 9. A cracked clay hollow under an overhang.
>
> They must **not** look like: a butte, a plain dune, a rock on a disc of sand, orange.

### 43. Small rocks of the Desert

`world_map/desert_crags`, 4x4, 16 pieces: `desert_crags_1` to `desert_crags_16`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/desert_crags.png | attach: art_source/gemini/world_map/mountains_b.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 4x4 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 56 pixels wide** (unless its line says it is
> smaller). **Red-brown and dull ochre rock in level bands**, rust, brick, tan and dark brown, sand-blasted smooth and undercut at the foot; the shade
> is dark brown, never black. Dusty, not orange. Small pieces, **22 to 56 pixels wide**, their feet drifted with a little sand.
>
> The sixteen:
>
> 1. A balanced rock.
> 2. Three wind-worn eggs of stone.
> 3. A low arch.
> 4. A field of flat red plates.
> 5. A crooked spire.
> 6. A boulder split clean in two.
> 7. A ledge with a black shadow under it.
> 8. A dry waterfall, polished.
> 9. A heap of dark basalt lumps.
> 10. A row of knobs like a spine.
> 11. A salt crust, cracked, grey-white.
> 12. A dry well-hole in rock.
> 13. A slab with old scratches of beasts.
> 14. A thorn bush in a rock's lee.
> 15. A slope of broken shale.
> 16. A single tall fin.
>
> They must **not** look like: cactus, bones, coins, orange blobs, grey northern stones.

### 44. Dunes

`world_map/dunes_a`, 3x3, 9 pieces: `dunes_a_1` to `dunes_a_9`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/dunes_a.png | attach: art_source/gemini/world_map/hills_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 3x3 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **3 columns by 3 rows, 9 pieces, each in the middle of its own cell of 85 by 85 pixels and about 75 pixels wide** (unless its line says it is
> smaller). **Dunes, 70 to 80 pixels wide and low**: pale dull sand on the lit left, brown in the slip face at the right, **each with one clean curving
> crest line**. Their foot fades out to nothing in fine ripples.
>
> The nine:
>
> 1. A great crescent, horns to the right.
> 2. Three crescents nested.
> 3. A long snaking ridge.
> 4. A star dune, five arms.
> 5. A low whaleback.
> 6. A dune with a dead tree half swallowed.
> 7. A dune broken by black rock tips.
> 8. Small ripples running into one steep slope.
> 9. A dune with the top of a ruined wall showing.
>
> They must **not** look like: bright yellow or orange sand, a beach, clouds, mountains, soft smooth blobs with no crest.

### 45. Palms, acacia and thorn

`world_map/desert_trees`, 5x5, 25 pieces: `desert_trees_1` to `desert_trees_25`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/desert_trees.png | attach: art_source/gemini/world_map/trees_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, view and light as the attached sheet. These are other plants: copy none of its pieces. | grid: 5x5 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels.** The game sets them by the hundred, close together, until
> their crowns close over the ground, so a tree in leaf is **solid and dark at its foot**, with no lawn under it. **Each row is one kind, and the five
> of a row are five different individuals of it**, never one tree copied: another height, another lean, another gap in the crown, another shade. A
> single tree is **14 to 24 pixels wide**, small in its cell; a clump 28 to 40.
>
> Grey-green, dusty, sparse. **Thin things: the background shows through them.** Only the oasis clumps are dense.
>
> 1. **Row 1:** **date palms**, ragged, skirts of dead fronds, five heights, one headless.
> 2. **Row 2:** **acacias**, flat-topped, thorny, crooked.
> 3. **Row 3:** **dead trees**, silver, sand-polished, clawing.
> 4. **Row 4:** **oasis clumps**: palms with dark undergrowth, tamarisk thicket, reeds and palms, fig and palm, a ring of young palms.
> 5. **Row 5:** **scrub**: camel thorn, a grey ball bush, a tall dry stalk, a spiky aloe, a mat of creeping grey.
>
> They must **not** look like: a tropical beach, coconuts, saguaro cactus, bright green, a jungle.

### 46. What the sand gives back

`world_map/desert_marks`, 4x4, 16 pieces: `desert_marks_1` to `desert_marks_16`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/desert_marks.png | attach: art_source/gemini/world_map/open_land_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. It is another land: copy none of its pieces. | grid: 4x4 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **4 columns by 4 rows, 16 pieces, each in the middle of its own cell of 64 by 64 pixels and about 56 pixels wide** (unless its line says it is
> smaller). **Small, sun-bleached, half buried, 22 to 54 pixels wide**.
>
> The sixteen:
>
> 1. A stone head up to its nose in sand.
> 2. The top of a buried gate.
> 3. A row of worn guardian beasts, three, faceless.
> 4. A mud-brick tower, melted by rain.
> 5. A camel's ribs.
> 6. A caravan's lost bales, burst.
> 7. A dry cistern with steps.
> 8. A tomb door in a rock.
> 9. A broken obelisk, its signs worn away.
> 10. A nomad's grave: an oval of stones.
> 11. A wind tower, leaning.
> 12. A wrecked cart, wheels up.
> 13. A tent, torn, flapping.
> 14. Jars half buried, five.
> 15. A dead garden's walls, square, sand inside.
> 16. A signal pillar of piled stones.
>
> They must **not** look like: whole pyramids, a real sphinx, gold, a palace, readable hieroglyphs, people.

### 47. Sand

<!-- paint: art_source/gemini/world_map/ground_sand.png | attach: art_source/gemini/map_pilot/ground_moor.png | prefix: Create a large, high-resolution image, square 1:1, in the pixel art of the attached picture: take from it ONLY how crisp it is and the size of its pixels; draw nothing that is in it, and no magenta. -->
> [the true pixels above]
>
> [the even ground above]
>
> **Hard desert sand**: dull pale tan with fine short wind ripples that bend, break and fade, never in even rows; a pinch of darker grit in their lee,
> small pebbles, a splinter of flint, one dry stalk.
>
> The colours, and nothing between them: #a8946c and #917a58 over most of it, #c9c4b6 on a few crests, #765f45 in the ripples' shade, specks of #5c4a37
> and #8a4232.
>
> It must **not** have: dunes, footprints, a beach, shells, bright yellow or orange, ripples across the whole picture.

### 48. Cracked clay

<!-- paint: art_source/gemini/world_map/ground_cracked.png | attach: art_source/gemini/map_pilot/ground_moor.png | prefix: Create a large, high-resolution image, square 1:1, in the pixel art of the attached picture: take from it ONLY how crisp it is and the size of its pixels; draw nothing that is in it, and no magenta. -->
> [the true pixels above]
>
> [the even ground above]
>
> **A dried lake bed**: pale grey-tan clay broken into plates of every size and shape, five to eighteen pixels across, their edges curled and lighter,
> the cracks between them dark and of uneven width; sand has filled some.
>
> The colours, and nothing between them: #a8946c and #aba79c on the plates, #917a58 in their shade, #c9c4b6 on the curled edges, #45372b and #5c4a37 in
> the cracks.
>
> It must **not** have: hexagons, bricks, paving, plates all one size, water, green.

## Swamps again

### 49. The drowned wood

`world_map/swamp_trees`, 5x5, 25 pieces: `swamp_trees_1` to `swamp_trees_25`, left to right, top to bottom.

<!-- paint: art_source/gemini/world_map/swamp_trees.png | attach: art_source/gemini/world_map/swamp_a.png | prefix: Create a large, high-resolution image, square 1:1, in exactly the same crisp pixel art, view and light as the attached sheet. These are other plants: copy none of its pieces. | grid: 5x5 -->
> [the true pixels above]
>
> [the piece sheet above]
>
> **5 columns by 5 rows, 25 pieces, each in the middle of its own cell of 51 by 51 pixels.** The game sets them by the hundred, close together, until
> their crowns close over the ground, so a tree in leaf is **solid and dark at its foot**, with no lawn under it. **Each row is one kind, and the five
> of a row are five different individuals of it**, never one tree copied: another height, another lean, another gap in the crown, another shade. A
> single tree is **14 to 24 pixels wide**, small in its cell; a clump 28 to 40.
>
> Part 1's swamp trees were painted large and lose half their pixels when they are brought to the size of the other trees; these are painted **at the
> trees' own size**. Each **stands in black water: its foot ends in two or three broken dark strokes**. Black, rust, sour green, grey moss.
>
> 1. **Row 1:** **drowned oaks**, huge-limbed, black, grey moss hanging in rags.
> 2. **Row 2:** **alders on stilted roots**, water showing between the roots, sparse sour-green heads.
> 3. **Row 3:** **dead birches**, white, barkless, broken at five heights.
> 4. **Row 4:** **thickets**: reeds and alder, willow and bramble, a fallen tree with its shoots, three dead trunks together, red-stemmed fen scrub.
> 5. **Row 5:** **small stuff**: a cypress-like knee, a stump with pale fungus, a reed tuft, a tussock pair, a rotten log.
>
> They must **not** look like: a jungle, mangroves in the sun, palm trees, a pretty pond, a tree with a face, glowing lights.
