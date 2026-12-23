# The world map, part 1: the temperate lands (step 41)

Why and how: `docs/world_map_overhaul.md`. These are **pieces, not tiles**: Claude cuts each off its magenta ground, shrinks it to its size on
the map, snaps it to the world's 32 colours, and the game sets them overlapping, back to front, over a ground of their own. So nothing has to
fit an edge; what matters is that the pieces of a sheet share **one light, one view and one scale**, and that no two are alike.

**Paint the first five, then stop**: Claude lays out a range and a wood with them, and only if they join are the others worth painting.

| | Picture | Pieces | Size on the map |
|---|---|---|---|
| 1 | `mountains_a` | 6 massifs (3x2) | 96 pixels wide, three tiles |
| 2 | `mountains_c` | 16 crags, rock falls and foothills (4x4) | 16 to 32 |
| 3 | `trees_a` | 16 firs and pines, single and in clumps (4x4) | 10 to 28 |
| 4 | `ground_rock` | the ground under the mountains | a patch of 128 |
| 5 | `ground_wood` | the ground under the woods | a patch of 128 |
| 6 | `mountains_b` | 12 ridges and peaks (4x3) | 40 to 64 |
| 7 | `trees_b` | 16 broadleaf, bare and dead trees, bushes (4x4) | 10 to 28 |
| 8 | `hills_a` | 12 hills (4x3) | 24 to 56 |
| 9 | `open_land_a` | 16 things on the open moor (4x4) | 10 to 28 |
| 10 | `ground_bog_b` | the ground of the swamps | a patch of 128 |
| 11 | `swamp_a` | 16 things in a swamp (4x4) | 10 to 32 |

If the ground of a sheet comes out shaded or with grass on it: *"The same sheet, the background one flat pure magenta (#FF00FF) everywhere, with no ground, no
shadow and no glow round the pieces."* If the pieces come out alike: name the two and ask for one of them again from its own words.

## The shared style

<!-- paint-style: land style -->
> Crisp pixel art for the world map of a grim, low-fantasy mercenary game, in the manner of a 16-bit strategy game: big square pixels
> all of one size, three or four flat tones to a colour, a dark outline only where a thing meets the background, no blur, no soft gradients, no painted
> brushwork, no anti-aliased edges. **One view for every piece**: from above at an angle, as a bird sees a land it is flying over; we see the front of
> each thing and a little of its top. **One light for every piece**: cold daylight from the upper left; left faces light, right faces dark. Muted, weathered
> colours only: soot, slate, wet grey stone, peat and mud brown, dull olive and moss green, dead straw, rust, old bone, dirty snow. Bleak, windswept,
> ancient; nothing bright, lush, cute, clean, rounded like a toy, or neatly symmetrical. No text, no letters, no numbers, no labels, no frames, no people, no
> buildings but those a cell names, no magic.

<!-- paint-style: land sheet -->
> The background of the whole picture, in every cell and between the cells, is **one flat, pure magenta (#FF00FF)** and nothing else: no ground plane,
> no grass round a piece's foot, no shadow cast on the background, no mist, no grid lines. Nothing on the pieces is pink, purple or magenta. Each piece is
> **whole**, stands in the middle of its cell, touches no edge and no neighbour. **Its foot is ragged and uneven**, thinning out into loose bits, never cut off in a straight
> line and never standing on a disc or a tile of earth: in the game these pieces overlap each other closely, and the foot of one must vanish behind the
> next. The outlines of the pieces are as unlike each other as they can be: no two share a silhouette, a height or a lean.

## 1. Massifs: the heart of a range (3x2, 6 pieces)

Left to right, top to bottom: `massif_1` to `massif_6`.

<!-- paint: art_source/gemini/world_map/mountains_a.png | attach: art_source/gemini/map_pilot/refs/ground_moor.png | prefix: Create an image, 3:2, in the pixel size and the colours of the attached picture (a patch of the land these mountains stand in; do not draw that ground). | grid: 3x2 -->
> [the land style above]
>
> [the land sheet above]
>
> A sheet of **six great mountain massifs**, 3 columns by 2 rows of equal cells. Each is a **whole knot of mountains, broad and heavy, much wider than high**,
> many summits grown together on one root of rock, filling most of its cell's width; drawn as if **96 pixels wide and about 72 high**. They are old, cold and
> cruel: **slate-grey and brown-grey rock in slabs, ribs and gullies**, the light faces a pale cold grey, the dark faces near black-blue; the ribs run down from
> each summit and branch like roots, so that the eye reads slopes and not a flat triangle. Snow is dirty grey-white and lies only where it would: in
> the high gullies and on ledges, in streaks, never as a neat white cap. The lowest slopes break up into scree and a few black specks of dwarf pine. The six:
>
> 1. **The Broken Crown.** Five summits in a ragged half ring round a **deep shadowed bowl**, the tallest at the left leaning in over it; a tongue of old grey ice hangs
>    out of the bowl's lip.
> 2. **The Long Wall.** One **unbroken cliff from side to side**, its top a saw of small teeth, its face cut by eight or nine black vertical clefts of different depth; a long apron of
>    pale scree all along its foot. The flattest and widest of the six.
> 3. **The Horn.** One **immense crooked peak, hooked over to the right at its tip like a claw**, twice as high as the four humbled shoulders crowded round its knees; one single
>    snow gully runs down its whole height like a scar.
> 4. **The Sisters.** **Three steep peaks side by side, each a head lower than the last from left to right**, joined at the waist by knife-thin saddles of snow; a black notch, a pass, between the second
>    and the third.
> 5. **The Table.** A **high, flat-topped block of layered rock**, its bands of grey, brown and dark grey showing all round like a cut loaf, tilted down to the left; one corner has fallen away and
>    lies below as a spill of house-sized blocks.
> 6. **The Drowned Bones.** Low for a massif and very wide: **a dozen worn grey ribs and humps rising out of their own rubble**, the oldest mountains of all, smooth on the left and torn open on the right, a small
>    black tarn lying among them.
>
> They must **not** look like: neat triangles or cones, one peak repeated, snow-capped picture-postcard Alps, a volcano, a castle, crystals or spikes, a pile of round
> boulders, a green hill.

## 2. Crags, rock falls and foothills: the rim of a range (4x4, 16 pieces)

Left to right, top to bottom: `crag_1` to `crag_16`.

<!-- paint: art_source/gemini/world_map/mountains_c.png | attach: art_source/gemini/world_map/mountains_a.png | prefix: Create an image, square 1:1, in exactly the same pixel art, rock, view and light as the attached sheet (the great mountains these small rocks lie at the foot of; draw none of them again). | grid: 4x4 -->
> [the land style above]
>
> [the land sheet above]
>
> A sheet of **sixteen small pieces of broken mountain**, an exact 4x4 grid of equal square cells. They lie round the feet of the great mountains of the attached
> sheet and lead the eye down from them to the moor, so they are **low, rough and small**: each drawn as if **16 to 32 pixels wide**, much smaller than its cell. Same slate-grey and brown-grey rock, a
> little dull moss on the flat tops, dead straw grass in the cracks. The sixteen:
>
> 1. A **leaning slab** as big as a house, propped on a smaller one, a black gap under it.
> 2. A **fan of scree**, narrow at the top, spreading downward, pale grey, no big stones in it.
> 3. Three **sharp teeth of rock in a row**, the middle one snapped off flat.
> 4. A **low foothill with a stony spine** breaking through its worn olive turf from end to end.
> 5. A **tumble of nine or ten square blocks**, two as large as huts, the rest small.
> 6. A **single tall needle**, crooked, a dwarf pine growing out of its side.
> 7. A **cliff no higher than three men**, long and curved like a bow, a dark overhang under its lip.
> 8. A **steep gravel hump** split by a dry gully that forks at its foot.
> 9. **Two rounded shoulders of bare rock** close together, scratched with long parallel grooves by old ice.
> 10. A **patch of loose shale**, flat, dark blue-grey plates lying like dropped tiles.
> 11. A **rock arch**, thick and low, one leg twice as wide as the other.
> 12. A **foothill in three steps**, each step a ledge of grey rock with straw grass on top.
> 13. A **lone boulder, egg-shaped and enormous**, balanced on a pebble-strewn hump, lichen in rust-coloured spots on it.
> 14. A **knot of dwarf pines, black-green and bent flat by the wind**, round a jutting fin of stone.
> 15. A **small tarn, black water in a cup of rock**, a rag of dirty snow on its shaded side.
> 16. A **landslip**: a raw brown scar on a stony slope, the earth and two broken pines heaped below it.
>
> They must **not** look like: full mountains with snowy tops, neat triangles, round river pebbles, gravestones, ruins or walls built by anyone, coal, meteors.

## 3. Firs and pines (4x4, 16 pieces)

Left to right, top to bottom: `fir_1` to `fir_16`.

<!-- paint: art_source/gemini/world_map/trees_a.png | attach: art_source/gemini/map_pilot/refs/ground_moor.png | prefix: Create an image, square 1:1, in the pixel size and the colours of the attached picture (a patch of the land these trees stand in; do not draw that ground). | grid: 4x4 -->
> [the land style above]
>
> [the land sheet above]
>
> A sheet of **sixteen pieces of a dark northern forest**, an exact 4x4 grid of equal square cells: single trees and small clumps, which the game sets close together, hundreds of them, until their
> crowns close over the ground. So each is **solid and dark at the foot, no trunk standing on a bit of lawn**, the lowest boughs hiding the ground, and the crowns catch the light only at their upper left. Each
> is drawn as if **10 to 28 pixels wide**; the single trees much smaller in their cells than the clumps. The greens are deep and cold, black-green to dull blue-green to old moss, **each tree a shade different from
> the next**, brown where needles have died. The sixteen:
>
> 1. A **tall narrow spruce**, its boughs drooping, a gap in them on one side.
> 2. A **short, broad young fir**, bushy to the ground.
> 3. An **old giant with a broken top**, flat where the crown snapped, the thickest of them all.
> 4. A **pine with a bare red-brown trunk** and one lopsided cloud of needles at the top.
> 5. A **clump of three spruces**, one in front, two behind, their tips at three heights.
> 6. A **clump of five small firs** pressed together like people in the cold.
> 7. A **dead spruce**, grey, needleless, its short stubs of branches like a fish bone.
> 8. A **spruce leaning hard to the right**, caught in the arms of an upright one.
> 9. A **wide clump of six**, dark in the middle, one pale dead top among them.
> 10. A **pair**: a very tall thin one, a very short wide one.
> 11. A **half-dead fir**, green on the left, rust-brown on the right.
> 12. A **long low row of four pines**, their crowns run together into one ragged roof.
> 13. A **very small single fir**, no more than a few pixels, plain.
> 14. Another **very small one**, crooked, two-tipped.
> 15. A **dense thicket of saplings and juniper**, low, no tree in it higher than a man.
> 16. A **great old pine spreading like a table**, three storeys of flat dark boughs.
>
> They must **not** look like: Christmas trees, neat green triangles or cones, broccoli, a tree on a round patch of grass, a bright summer wood, trees with snow on them, sixteen copies of one tree at different sizes.

## 4. The ground under the mountains (one even patch)

<!-- paint: art_source/gemini/world_map/ground_rock.png | attach: art_source/gemini/world_map/mountains_a.png | prefix: Create an image, square 1:1, in the rock, the colours and the pixel size of the attached sheet (the mountains that stand on this ground; draw none of them, and no magenta). -->
> [the land style above]
>
> **Every pixel is one flat square of one colour**, all the same size on one grid: no soft edges, no blur, no shades between two colours, no glow. **Nothing in the picture is ever
> drawn twice**: no tuft, clump, stone or pool is a copy of another, and nothing comes back at even distances, in rows or in columns; if the picture were cut in sixteen squares, no two would be alike.
>
> **One even patch of high, bare, stony ground seen from straight above**, filling the whole square from edge to edge, as if it were cut out of a wilderness of rock that goes on in every direction.
> It only shows in the gaps between mountains, so it is **darker and quieter than they are**. Drawn as if the whole picture were only **128 pixels wide**, each pixel a big clear square.
>
> The base is **dark slate-grey and brown-grey rubble**, flat plates and gravel of three close tones wedged together, cracks of near black between them running every way. Scattered
> evenly, never in rows and never twice the same: a flat pale plate now and then, a pinch of dead straw grass in a crack, a thumb of dull moss, a smear of old dirty snow no bigger than a boot.
>
> **Every part of the picture is as light, as dark and as busy as every other part**: no lighter middle, no darker corners, no light falling from one side, no big shape the eye goes to. It must **not** have: a
> peak, a cliff, a boulder standing up, a path, a crack that runs across the whole picture, paving or bricks, a repeated pattern, an edge or a border, any long shadow, any green field.

## 5. The ground under the woods (one even patch)

<!-- paint: art_source/gemini/world_map/ground_wood.png | attach: art_source/gemini/world_map/trees_a.png | prefix: Create an image, square 1:1, in the colours and the pixel size of the attached sheet (the trees that stand on this ground; draw none of them, and no magenta). -->
> [the land style above]
>
> **Every pixel is one flat square of one colour**, all the same size on one grid: no soft edges, no blur, no shades between two colours, no glow. **Nothing in the picture is ever
> drawn twice**: no tuft, clump, stone or pool is a copy of another, and nothing comes back at even distances, in rows or in columns; if the picture were cut in sixteen squares, no two would be alike.
>
> **One even patch of the floor of a dense, dark forest seen from straight above**, filling the whole square from edge to edge, as if it were cut out of a wood that goes on in every direction. It only shows
> in chinks between the trees, so it is **the darkest and quietest ground of all**. Drawn as if the whole picture were only **128 pixels wide**, each pixel a big clear square.
>
> The base is **black-brown earth under a felt of dead needles**, rust-brown and peat-brown flecks lying every way, with soft cushions of deep, dull moss green spread through it like stains, none larger than a cloak. Scattered evenly, never
> in rows and never twice the same: a fallen twig, a pale toadstool of two pixels, a curled brown fern, a root's back just breaking the earth for a hand's length.
>
> **Every part of the picture is as light, as dark and as busy as every other part**: no pool of sunlight, no lighter middle, no big shape the eye goes to. It must **not** have: a tree, a trunk or a stump, a log, a path, a clearing,
> flowers, bright green, a repeated pattern, an edge or a border, any long shadow.

## 6. Ridges and peaks (4x3, 12 pieces)

Left to right, top to bottom: `peak_1` to `peak_12`.

<!-- paint: art_source/gemini/world_map/mountains_b.png | attach: art_source/gemini/world_map/mountains_a.png; art_source/gemini/world_map/mountains_c.png | prefix: Create an image, 4:3, in exactly the same pixel art, rock, view and light as the attached sheets (greater and smaller pieces of the same range; draw none of them again). | grid: 4x3 -->
> [the land style above]
>
> [the land sheet above]
>
> A sheet of **twelve single mountains and short ridges**, 4 columns by 3 rows of equal cells. They stand between the great massifs and the crags of the attached sheets, in size too: each drawn as if **40 to 64 pixels wide**. Same rock, ribs and gullies, the
> same dirty streaks of snow. The twelve:
>
> 1. A **steep peak with two faces**, one pale, one black, the edge between them zigzagging down to the left.
> 2. A **short ridge of four summits**, like the back of a starved animal, highest at the second.
> 3. A **squat, wide mountain with a flat, snow-filled notch** in its top.
> 4. A **double peak split to the waist** by one black cleft.
> 5. A **ridge falling from high at the right to nothing at the left**, five steps down.
> 6. A **hunched peak with a sheer cliff on its right side**, its left side a long easy slope of scree.
> 7. A **thin blade of rock, seen almost edge on**, taller than it is wide.
> 8. A **mountain with a hanging valley**: a green-brown shelf half way up, a thread of white water falling from it.
> 9. A **low dark dome, bare and smooth**, ringed by its own broken shell.
> 10. A **ridge curved like a sickle**, open toward us, deep shadow in its bend.
> 11. **Two unlike peaks leaning apart**, a pale fan of rubble poured out between them.
> 12. A **peak whose top has collapsed**, a raw brown wound on it and a tongue of fallen rock down its front.
>
> They must **not** look like: neat triangles or cones, white-capped postcard mountains, the same peak turned round, a volcano, crystals, anything of the attached sheets redrawn.

## 7. Broadleaf, bare and dead trees (4x4, 16 pieces)

Left to right, top to bottom: `leaf_1` to `leaf_16`.

<!-- paint: art_source/gemini/world_map/trees_b.png | attach: art_source/gemini/world_map/trees_a.png | prefix: Create an image, square 1:1, in exactly the same pixel art, view, light and scale as the attached sheet (the firs of the same land; draw none of them again). | grid: 4x4 -->
> [the land style above]
>
> [the land sheet above]
>
> A sheet of **sixteen trees and bushes of an old, sick broadleaf wood**, an exact 4x4 grid of equal square cells: single trees, small clumps, and what grows at a wood's edge. The game sets them close together until their crowns
> close, so a leafy one is **solid and dark at its foot**. Each drawn as if **10 to 28 pixels wide**. The leaves are dull olive, brown-green and tarnished yellow, thin in places so that the dark branches show; **each tree a shade different from the next**. The sixteen:
>
> 1. A **great spreading oak**, wider than high, its crown in five or six heavy lumps, a hole in it.
> 2. A **bare, black, clawing oak**, every branch crooked.
> 3. A **tall narrow poplar**, bent a little by the wind.
> 4. A **clump of three round-headed beeches**, copper-brown, olive and olive.
> 5. A **birch pair**, thin chalk-white stems with black nicks, a wisp of yellowed leaf.
> 6. A **pollard willow**, a thick fist of a trunk with a shock of thin shoots.
> 7. A **clump of five small trees** with one crown.
> 8. A **hollow dead trunk**, broken off at a man's height, a black hole in it.
> 9. An **ash with a crow's nest**, half its leaves gone.
> 10. A **bramble thicket**, low and wide, rust-red canes arching through dark leaf.
> 11. A **gorse bush**, black-green with a few specks of dull yellow.
> 12. A **fallen tree**, its root plate standing up like a torn hand, its crown brown.
> 13. A **very small round bush**, plain.
> 14. A **very small bare sapling**.
> 15. A **wide clump of six old trees**, dark in the middle, one of them dead and grey.
> 16. A **yew**, squat, nearly black, broad as a barn, a dull red berry or two.
>
> They must **not** look like: green balls on sticks, broccoli, an orchard, a park, cherry blossom, bright autumn reds, a tree on a round patch of grass, a tree with a face.

## 8. Hills (4x3, 12 pieces)

Left to right, top to bottom: `hill_1` to `hill_12`.

<!-- paint: art_source/gemini/world_map/hills_a.png | attach: art_source/gemini/map_pilot/refs/ground_moor.png; art_source/gemini/world_map/mountains_c.png | prefix: Create an image, 4:3. The first attached picture is the ground these hills rise from: take exactly its greens and its pixel size. The second shows the rock, the view and the light of the same land; draw none of it again. | grid: 4x3 -->
> [the land style above]
>
> [the land sheet above]
>
> A sheet of **twelve moorland hills**, 4 columns by 3 rows of equal cells. They run together into rolling high ground, so each **rises softly out of the same dull olive turf as the first attached picture**: its lit side
> that green or a little paler, its shaded side darker and browner, its foot thinning out into separate tufts with no outline at all along the bottom. Each drawn as if **24 to 56 pixels wide**, and **low**: never more than half as high as it is wide. The twelve:
>
> 1. A **long whaleback**, bare, highest near its left end.
> 2. **Three rounded hills behind one another**, each a shade darker.
> 3. A **small plain knoll**.
> 4. A **hill with a grey rock brow**, like an eyebrow, near its top.
> 5. A **hill cut by a sunken track** worn slantwise across it, brown.
> 6. A **steep-sided hill with a flat top**, the faint rings of an earthwork older than anyone's memory round it.
> 7. A **long low swell**, hardly a hill, brown with dead bracken.
> 8. A **hill with a dry stone wall running over it**, broken in two places.
> 9. A **pair of unequal humps** with a wet green hollow between them.
> 10. A **hill eaten away at one side**, a raw bank of brown earth and white roots.
> 11. A **steep heather hill**, faded rust and brown on green.
> 12. A **knoll with three wind-bent thorn trees** on its crown.
>
> They must **not** look like: loaves or stones lying on the grass, mountains, bright green golf-course hills, burial mounds with doors, islands, mushrooms.

## 9. What stands on the open moor (4x4, 16 pieces)

Left to right, top to bottom: `boulders`, `standing_stone`, `stone_ring`, `gorse_patch` / `lone_thorn`, `ruined_wall`, `cairn`, `wayside_shrine` / `heather_patch`, `dead_grass`, `cart_wreck`, `puddles` / `gibbet`,
`fallen_tower`, `sheepfold`, `old_bones`.

<!-- paint: art_source/gemini/world_map/open_land_a.png | attach: art_source/gemini/map_pilot/refs/ground_moor.png; art_source/gemini/world_map/mountains_c.png | prefix: Create an image, square 1:1. The first attached picture is the ground these things stand on: take its colours and its pixel size, do not draw it. The second shows the rock, the view and the light of the same land; draw none of it again. | grid: 4x4 -->
> [the land style above]
>
> [the land sheet above]
>
> A sheet of **sixteen small things found on an empty moor**, an exact 4x4 grid of equal square cells. They are scattered thinly over the open country so that it has a past; they are **no places to visit**, so each is small, quiet and half sunk in the
> land, in colours close to the ground's. Each drawn as if only **10 to 28 pixels wide**. The sixteen:
>
> 1. **Boulders**: four grey ones, of four sizes, lichen on them.
> 2. **One standing stone**, leaning, twice a man's height, worn smooth where cattle rub.
> 3. **A ring of seven low stones**, two fallen, one missing.
> 4. **A patch of gorse**, black-green, long and ragged, a few specks of dull yellow.
> 5. **A lone thorn tree**, bent flat to the right by a lifetime of wind.
> 6. **A corner of a ruined wall**, two sides, knee-high at the ends.
> 7. **A cairn**, a rough heap with a stick in its top and a rag on the stick.
> 8. **A wayside shrine**: a weathered post with a little crooked roof, a stub of candle giving one dot of firelight yellow.
> 9. **A patch of heather**, flat, faded rust-brown and dull mauve-brown (never purple).
> 10. **A patch of long dead grass**, straw-coloured, combed to the right.
> 11. **A wrecked cart**, one wheel up, its boards grey with years.
> 12. **Three shallow puddles** holding a cold grey sky.
> 13. **A gibbet**: post and arm, an iron cage hanging empty and crooked.
> 14. **The stump of a round tower**, two storeys, split open, ivy in the crack.
> 15. **A sheepfold**, a small ring of dry stone with a gap in it, empty.
> 16. **An ox's bones**, ribs and long skull, sunk in turf.
>
> They must **not** look like: a village, a treasure or a thing to click on, a graveyard, a camp with people, anything new, glowing or brightly coloured.

## 10. The ground of the swamps (one even patch)

**First try** (`world_map/first/ground_bog.jpeg`, 2026-12-23): the right mood and colours, but **soft between its pixels**, and its tufts come back every 32 pixels like wallpaper: the picture attached was the
game's moor, one small tile repeated, and Gemini copied the repeating. **Never attach a repeated tile to a ground's prompt.** This is the second try.

<!-- paint: art_source/gemini/world_map/ground_bog_b.png | attach: art_source/gemini/world_map/mountains_a.png | prefix: Create a large, high-resolution image, square 1:1, in the pixel art of the attached sheet: take from it ONLY how crisp it is and the size of its pixels; draw no mountain, no rock of it and no magenta. -->
> [the land style above]
>
> **Every pixel is one flat square of one colour**, all the same size on one grid: no soft edges, no blur, no shades between two colours, no glow. **Nothing in the picture is ever
> drawn twice**: no tuft, clump, stone or pool is a copy of another, and nothing comes back at even distances, in rows or in columns; if the picture were cut in sixteen squares, no two would be alike.
>
> The colours, and nothing between them: water #1b1a1d and #1f2a33, wet peat #2f261f and #45372b, moss #3a4430, #4b5638 and #5e6a44, sour yellow-green #737d52, rust #6b2f27, straw #a8946c, a sliver of sky #4f6470.
>
> **One even patch of deep bog seen from straight above**, filling the whole square from edge to edge, as if it were cut out of a swamp that goes on in every direction. Drawn as if the whole picture were only **128 pixels wide**, each pixel a big clear square.
>
> It is half water, half something that only looks like land: **still, black-brown water** in crooked channels and small pools that run into each other every way, and between them **quaking mats of moss**, sour yellow-green, rust-brown and dull olive, with ragged soft edges, none of
> them longer than two men lying down. Scattered evenly, never in rows and never twice the same: a skin of grey-green scum on a corner of a pool, a tussock's tuft of straw, a few bubbles, a sliver of cold grey sky on the water, a drowned black twig.
>
> **Every part of the picture is as light, as dark, as wet and as busy as every other part**: no large lake, no big island, no lighter middle, no big shape the eye goes to. It must **not** have: a river or a channel that runs across the whole picture, a path,
> lily pads with flowers, trees, reeds standing up, blue water, bright green slime, lava, a repeated pattern, an edge or a border.

## 11. What stands in a swamp (4x4, 16 pieces)

Left to right, top to bottom: `reeds_1`, `reeds_2`, `drowned_tree_1`, `drowned_tree_2` / `alder_clump`, `tussocks`, `bog_willow`, `black_pool` / `rotten_stump`, `plank_way`, `sunk_boat`, `peat_stacks` / `skull_post`, `fen_bush`, `fallen_trunk`, `mist_hummock`.

<!-- paint: art_source/gemini/world_map/swamp_a.png | attach: art_source/gemini/world_map/ground_bog_b.png; art_source/gemini/world_map/trees_b.png | prefix: Create an image, square 1:1. The first attached picture is the bog these things stand in: take its colours and its pixel size, do not draw it. The second shows the view, the light and the scale of the same land's trees; draw none of them again. | grid: 4x4 -->
> [the land style above]
>
> [the land sheet above]
>
> A sheet of **sixteen things that stand in a swamp**, an exact 4x4 grid of equal square cells. The game sets them close together over the bog, so each **has its foot in the wet**: it ends below in a few broken dark strokes of water, never in dry ground. Each drawn as if **10 to 32
> pixels wide**. Sour yellow-green, rust, black-brown and grey; it smells. The sixteen:
>
> 1. **A tall stand of reeds**, straw-brown, their dark seed-heads all bowed one way.
> 2. **A low, broken bed of rushes**, half of it flattened.
> 3. **A drowned birch**, white, barkless, no branch longer than an arm.
> 4. **A drowned oak**, black, its few huge limbs hung with grey moss like wet hair.
> 5. **A clump of three alders** on a tangle of stilted roots, dark water showing through the roots.
> 6. **Five tussocks of sedge**, like the heads of people standing in the bog up to their brows.
> 7. **A willow that has fallen over and gone on growing**, a row of shoots straight up from its lying trunk.
> 8. **A round black pool**, dead still, one bubble rising.
> 9. **A rotten stump** with a shelf of pale fungus.
> 10. **A plank way**: seven crooked boards on short posts that lead nowhere, the last one sunk.
> 11. **A flat-bottomed boat**, full of water to the gunwales, its pole still standing in the mud beside it.
> 12. **Stacks of cut peat**, three small dark walls of bricks drying, the black square hole they came from.
> 13. **A post with a ram's skull on it**, a rag of red cloth round it, a warning.
> 14. **A sprawling fen bush**, dull red stems, few leaves.
> 15. **A great fallen trunk, moss-green on top**, half under water.
> 16. **A low hummock with a lick of grey mist lying behind it**, the mist a few flat pale pixels, no wider than the hummock.
>
> They must **not** look like: a jungle, palms or mangroves in the sun, a pretty pond with lilies, a witch's hut, a crocodile or any living creature, glowing lights, bright green slime.
