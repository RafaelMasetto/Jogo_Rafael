# The bronze birds of the swamps (step 41i)

The Stymphalian birds of the old stories: a flock of man-eaters that shoot their own bronze feathers, and fear nothing but a din (`docs/monster_kits.md`). In the game since 2026-12-25 with **stand-ins drawn by code** (`tools/draw_bronze_birds.py`), borrowed icons and the sunken chapel for a lair. Eleven pictures, the last four at the end of this file (the third kind and the other looks, 2026-12-25):

| Picture | What it is | Then |
|---|---|---|
| `beasts/bronze_bird_design` | the flock's bird, one big still | `still_from_design.py` over `bird_1_bronze` (39 pixels high, wings and all); then Claude writes its animation sheets |
| `beasts/old_bronze_design` | the old one that no longer flies | the same, `bird_2_old`, 78 high |
| `bronze_birds/icons` (4 by 4) | `bronze_rain`, `take_wing`, `pick_the_wound`, `make_a_din` / `wing_of_knives`, `foul_the_ground`, `clatter`, `dive` / `bronze_wings`, `startled_by_din`, `feathers_of_bronze`, `first_of_the_flock` / `snatch_up`, `thorn_feather`, `deaf_as_bronze`, `arrows_bring_it_down` | `cut_icon_sheet.gd --grid=4x4 --size=48 --bg=1c1c1c` into `assets/ui/skill_icons/`; each action its own `"icon"` in `GameData.ACTIONS`; the six passives off the waiting list in `tests/progression_test.gd` |
| `bronze_birds/goods` (2 by 2) | `bronze_quills`, `bronze_beak_tip` / `singing_plume`, `bronze_egg` | `cut_icon_sheet.gd --grid=2x2 --trim --size=48` into `assets/ui/goods_icons/`; the exception in `tests/world_test.gd` goes |
| `places/encounter_birds`, `places/lair_bronze_roost` | the windows' pictures | `tools/cut_places.ps1`; the unpainted list in `tests/world_test.gd` |
| `world_map/lairs_c` (2 by 2) | the roost on the map: two in temperate swamp, one in snow, one in the desert | `cut_world_map.py` (`SHEETS`: 2, 2, 1), and `SettlementArt.LAIR_BORROWS` goes |

# The designs

<!-- paint-style: bird design -->
> One single picture of the creature described below, big, in the middle of a flat pure white background (#FFFFFF) and nothing else: no grid, no other frames, no ground, no shadow, no text. Crisp pixel art exactly like the attached
> picture (the same big square pixels, the same thick near-black outline unbroken all round, the same few flat shades with hard edges, the light from the upper left); **use the attached picture only for that**, not for the animal: the
> animal in it must not appear, nor lend this one its shape, its coat or its pose. What is painted fills two thirds of the picture's width, seen exactly from the side, facing right. Its outline alone, filled with black, must be enough to
> know it by.

## 1. The bronze bird (`bronze_bird`)

<!-- paint: art_source/gemini/beasts/bronze_bird_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the flock's bird: in the air, long neck, bronze only where it cuts. It must not look like the hunting eagle -->
> [the bird design above]
>
> The creature is **a man-eating marsh bird of the oldest stories, one of a flock that emptied a whole valley**: as tall as a man's chest when it stands, lean as a famine, **half heron and half armoury**. **It is in the air, hanging, at
> the moment before it shakes a wing**: no ground, no perch, no reeds. The body is narrow and tilted, breast up, no bigger than a goose's; the **neck is long, bare and folded into a tight S against the breast like a drawn bow**, its skin
> wrinkled, slate grey, with a few hair-thin black bristles; the head is small, flat and mean, with a ragged crest of four stiff quills laid back, and a **round lidless eye, red as a coal, looking straight ahead**.
>
> **The beak is a third of the whole bird: long, dead straight, pointed like an awl, and made of bronze**, yellow and bright along its cutting edge where it is used, brown and pitted at the root, a green stain of verdigris at the
> nostril. The two wings are thrown up and back, wide open, the near one whole and the far one behind it a shade darker: near the body they are covered in small dull feathers, **mud brown and ash grey**; but **every long feather at the
> edge ends in a blade of beaten bronze as long as a hand, polished, notched, each separate from the next**, so that the wing's rim looks like a row of knives in a rack. **Two of the near wing's blades are missing: there are gaps, and
> one new one, short and very bright, is growing in.** The tail is short, five bronze blades in a fan. Two very long thin legs trail behind and below, black and scaly, knees like knots, the long toes hanging open, dried mud on them to
> the knee.
>
> What it is all for must be seen: it does not hunt, it shoots. It must not look like: an eagle or any bird of prey with a hooked beak; a stork that brings children, a flamingo, a swan, a crane on a lacquer screen; a phoenix, a golden or
> a shining bird; a robot or a machine, with rivets, joints or gears; a dragon, a pterodactyl; a skeleton; no fire, no sparks, no feathers flying off yet.

## 2. The old bronze (`old_bronze`)

<!-- paint: art_source/gemini/beasts/old_bronze_design.png | attach: art_source/gemini/beasts/boar_brown.png; art_source/gemini/beasts/bronze_bird_design.jpeg | prefix: Create an image, 16:9. | note: the old one: paint after the bronze bird. Standing, huge, too heavy to fly; not simply the first one larger -->
> [the bird design above]
>
> The second attached picture is a young one of the same kind, there only to show the same metal and the same grey skin: **this one is not that bird drawn larger. Everything the young one is, light, sharp and in the air, this one has
> stopped being.**
>
> The creature is **the oldest bird of the flock, so heavy with metal that it has not left the ground for a hundred years**. It **stands**, higher at the shoulder than a man's head, **round and hunched as a boulder on two pillars**: the
> two legs are short for it, as thick as a man's thigh, scaled like bark, the near one set forward, the three toes of each splayed deep and wide, claws worn blunt and green. **The whole body is a mound of bronze scales the size of a
> hand**, layer over layer, grown one over the other and never shed: at the top of the back so old that they have fused into one lumpy brown shell, **streaked with long runs of verdigris green and hung with wet black weed**; lower down
> still separate, rimmed with dull gold. **The wings are folded and will not open far: each is one great slab, like a church door hung on its side**, its lower edge a row of long notched blades that drag in the mud and have worn a shine
> on their tips. Broken in between the scales, and grown over by them, stand **the stumps of two old arrows and a rusted spearhead**. The tail is a heavy sheaf of blunt bars that rests on the ground like a third leg.
>
> Out of the top of that mound comes the only quick thing about it: **the neck, as long as the body is high, bare, grey and thick as a python, bent back in one tall S with the head hanging over its own breast, ready to be let go**; folds
> of loose skin under the throat, bronze rings of scales every hand's breadth. The head is long and heavy, a **ruff of upright bronze quills like a ruined crown** behind it, half of them broken; the beak is as long as a man's arm,
> **broad at the root and ground to a spearhead**, its lower half chipped. One eye is red and awake; **across the near one runs a white scar, and it is open anyway, milk white**.
>
> It must not look like: the first bird enlarged; an ostrich, an emu, a turkey, a dodo, a vulture on a branch; a dinosaur, a dragon, a tortoise; a statue on a pedestal; a machine or armour made by a smith; anything about to fly, or
> graceful, or gold and shining all over.

# The icons

## 3. The birds' actions and nature (`bronze_birds/icons`)

<!-- paint: art_source/gemini/bronze_birds/icons.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/pets_icons/sheet_c.jpeg; art_source/gemini/beasts/bronze_bird_design.jpeg; art_source/gemini/beasts/old_bronze_design.jpeg; art_source/gemini/beasts/bronze_shrike_design.jpeg | prefix: Create an image, square 1:1, painted in exactly the same style as the first two attached sheets. | grid: 4x4 | note: sixteen icons; paint after all three designs (the shrike's is 8, further down) -->
> A sheet of 16 skill icons for a grim, low-fantasy mercenary game, arranged as an exact grid of 4 columns and 4 rows of equal square cells separated by thin near-black lines. Each cell is one small scene, centred, with a clear margin
> all round so nothing touches the cell's edge but what comes in from it, on a plain, flat, very dark charcoal background. **Painted** style, as in the first two attached sheets (never pixel art): bold, simple silhouettes that read at a
> very small size (48 pixels), a dark outline around each thing, detailed but restrained shading, a clear light side and shadow side, lit by warm firelight from the upper left. The base colours are weathered: mud brown, ash grey,
> tarnished bronze; on top of that **each icon has one strong, saturated accent colour of its own**, named in its cell. No text, no letters, no numbers, no frames inside the cells, no magical glow, no drawn lines for sound, speed or
> pain.
>
> **People:** an arm or a leg comes in from the cell's edge, where its body is; a body is either whole, head and all, or cut off by the cell's own edge. A face is dim under a nasal bar or a hood, or we see the person from behind.
> **Ground:** a small patch of earth or water in the middle of the dark background, never reaching the cell's edges. A bird has two legs and two wings. The first two attached sheets are the **style** alone: copy nothing from them. The
> other two are pixel-art figures, attached **only to show the three birds**: **the young one**, lean, long-necked, in the air, its wings edged with bronze blades; **the old one**, a hunched mound of bronze scales on two thick legs with a
> neck like a python. Paint them in the style of the first two, never as pixels.
>
> The 16 icons, left to right, top to bottom:
> 1. **Bronze rain** (accent: storm blue). Seen from the ground looking up: a round shield held overhead by a mailed arm that comes in from the lower edge; seven bronze feathers have gone through it, their bright points standing out of
> the inside, and more are slanting down past its rim out of a **storm-blue** gap in the dark.
> 2. **Take wing** (accent: water green). A puddle of **green** marsh water with two rings still spreading on it and three long-toed prints in the mud beside it; above, cut off by the upper edge, only two long black legs trailing upward,
> a drop falling from one toe. The bird is gone already.
> 3. **Pick the wound** (accent: blood red). Close, from the side: a man's bandaged forearm comes in from the left edge, the linen soaked **red** in one place; the bronze beak, coming in with the head and the bent neck from the right
> edge, has its very tip under the loose end of the bandage, as delicate as a surgeon.
> 4. **Make a din** (accent: hot copper). Two mailed forearms come in from the lower corners: the left holds an iron kettle by its rim, the right strikes it with the pommel of a sword; the kettle is dented and **bright copper** at the
> fresh dent, and round it small pebbles and drops of water jump off a plank, each a finger high.
> 5. **Wing of knives** (accent: brass yellow). From above: the old one's round scaled back in the middle and both slab wings swung out to one side like a scythe, a **brass-yellow** gleam along the row of blades; at the end of the sweep
> three spears, coming in from the edges, lie cut in halves.
> 6. **Foul the ground** (accent: sour yellow-green). A soldier's boot and shin, coming down from the upper edge, set in a pale splash on black mud; where the splash touches it the leather has gone soft and **yellow-green**, and three
> dead reeds lie bent flat away from it.
> 7. **Clatter** (accent: signal orange). The old one from the front, whole, chest out, its two wing slabs just struck together before its breast like a pair of cymbals; on a branch above it three young ones, small, all heads up and all
> beaks open at the same instant, **orange** light on their throats.
> 8. **Dive** (accent: pale gold). The shrike from in front and below, whole, coming straight down at us, both thick feet foremost with their hooks open, the two axe-like wings shut behind its great round head, a **pale gold** gleam
> along both edges; in the lower corners, cut off by the edges, two helmets, their wearers looking the wrong way.
> 9. **Bronze wings** (accent: sky blue). The young one from below and a little behind, whole, both wings spread to the cell's margins, tail fanned, long legs trailing, a sliver of cold **blue** between the blades of its wings, and in
> the lower corner, tiny, the top of a spear that is a hand too short.
> 10. **Startled by a din** (accent: violet). The young one crouched flat on the ground, neck drawn in between its shoulders, both wings clapped over its own head like a child under a blanket, one red eye looking out between two blades;
> at the left edge the rim of an iron pot comes in, still trembling, **violet** in the shadow.
> 11. **Feathers of bronze** (accent: verdigris). Close: a slope of overlapping bronze scales runs with **verdigris** green, and fills the cell; two arrows lie across it with their heads flattened like coins, a third has just snapped in
> the middle.
> 12. **First of the flock** (accent: royal crimson). The old one's head and long neck alone, from the side, rising out of the lower edge, its broken crown of quills up, the scarred white eye toward us; round the base of its neck, small,
> five young heads all bowed to it, a last **crimson** evening light along every beak.
> 13. **Snatch up** (accent: cobalt). Two thick scaly feet come in from the upper edge and have hold of a man by the back of his **cobalt** cloak; he hangs from them whole, folded in the middle, arms and legs dangling, one boot falling,
> a small patch of ground and four upturned spear points far below him.
> 14. **Thorn feather** (accent: acid green). A leather boot from the side, cut off at the shin by the upper edge, nailed to the ground through its toe by one long bronze quill; round the point, where it has gone in, three blades of
> **acid-green** grass stand quite undisturbed.
> 15. **Deaf as bronze** (accent: pearl). The shrike's round head from the side, large, eyes calmly shut; right beside it, coming in from the right edge, a mailed fist beats an iron pan with a ladle so hard that the pan has split, and a
> **pearl-white** scar lies where the bird's ear should be.
> 16. **Arrows bring it down** (accent: scarlet). The shrike tumbling, one wing up, one folded wrong under it, an arrow with **scarlet** feathers standing in its shoulder, just above a small patch of trampled ground on which its shadow
> is already waiting.

## 4. What the flock leaves (`bronze_birds/goods`)

<!-- paint: art_source/gemini/bronze_birds/goods.png | attach: art_source/gemini/goods_icons/sheet_c.jpeg | prefix: Create an image, square 1:1, in exactly the same painted style as the attached sheet. | grid: 2x2 | note: four icons, 2 by 2 -->
> A sheet of 4 icons for a grim, low-fantasy mercenary game, arranged as an exact 2x2 grid of equal square cells that fills the whole square picture, the cells separated by thin near-black lines. Each cell holds one thing, centred, with
> a margin all round, lying or standing on a small dark patch of ground in the middle of a plain, very dark charcoal background that is seen all round it. Painted style, as in the attached sheet, of which nothing else is copied: bold,
> simple silhouettes that read at 32 pixels, a dark outline round each object, detailed but restrained shading, lit by warm firelight from the upper left. Each icon has one strong colour of its own. Everything looks handled and carried:
> dents, stains, frayed cord. Nothing floats; no people, no hands, no text, no letters, no frames inside the cells, no glow.
>
> 1. **Bundle of bronze quills**: a dozen long feathers, grey and ragged at the root, bronze blades at the other end, tied round the middle with a strip of **sky-blue** rag; two have slipped halfway out, one has pricked straight through
> the rag. A bundle, broad and flat, lying slantwise.
> 2. **Bronze beak**: the two long halves of a beak, spread open like a pair of shears, joined at the root by a brown hinge of horn; bright **yellow** along both inner edges, verdigris at the nostril; a wine cork has been stuck on its
> point, and split. Standing on its hinge like an open book.
> 3. **Singing plume**: one single tail feather as long as an arm, curved like a drawn bow, thin as a leaf, its bronze worn to a **rose-red** sheen, wedged upright in the neck of a cracked clay jug; on the dark water in a saucer beside
> the jug three fine rings, as if something hummed.
> 4. **Bronze egg**: a great egg, as big as a man's head, dull brown metal covered all over with fine hammered-looking dimples, **verdigris green** in every one, nested in a torn sheepskin; one hair-thin crack runs down from its top, and
> along the crack the wool is singed. Low, round and very heavy: the sheepskin sags under it. No light comes out of it.

# The windows' pictures

<!-- paint-style: birds places -->
> A wide 16:9 painted illustration for a grim, low-fantasy mercenary game, in exactly the same painting style, palette and light as the attached picture. Painted style: detailed but restrained, clear shapes, visible brushwork, a clear
> light side and shadow side, deep shadows. Dark, muted, weathered colours: soot, mud, dead reed, wet grey stone, worn iron, tarnished bronze; deep red only for blood. Grim, bleak, weathered; nothing lush, bright, cheerful or heroic.
> **Everything that matters lies in the middle band of the picture**, between a third and two thirds of its height: the game shows only a wide strip there, so the top is only sky and the bottom only water and mud. Everybody's head is
> whole and inside that band. No text, no letters, no borders, no frames.
>
> **The birds, as in the second and third attached pictures, which are pixel art and only show what they are; paint them in the style of the first.** The young ones: lean marsh birds as tall as a man's chest, bare grey necks folded in an
> S, long straight bronze beaks, small red eyes, long black legs, brown and grey wings edged with a row of bronze blades. The old one: higher than a man, a hunched mound of green-streaked bronze scales on two thick legs, wings like
> slabs, a neck like a python, a broken crown of quills, one eye white.

## 5. The flock on the road (`encounter_birds`)

<!-- paint: art_source/gemini/places/encounter_birds.png | attach: art_source/gemini/places/encounter_spiders.jpeg; art_source/gemini/beasts/bronze_bird_design.jpeg; art_source/gemini/beasts/old_bronze_design.jpeg | prefix: Create an image, 16:9. | note: the window of a flock met on the road; paint after both designs -->
> [the birds places above]
>
> **A causeway of logs through a flooded fen, on a windless morning of white overcast, the light flat and grey as pewter.** We stand on the logs at the height of a man's chest, looking along them. **In the middle of the band, thirty
> paces off, the flock has the road**: five young birds stand on it and in the black water beside it, each on one leg or two, and every one of them has just turned its head and looks at us along its beak, **so that one sees five bright
> points and five red eyes**. A sixth hangs in the air to the right with both wings thrown up, and **the three bronze feathers it has just shaken loose are on their way**, slanting toward us; two more stand quivering in the nearest log,
> one through a dropped felt hat.
>
> Behind the young ones, half in the reeds on the left and at first sight a mound of old scrap and weed, **the old one rises, its neck going up and up out of the mist**, higher than the dead birches. On the road at its feet is what they
> had for breakfast, told with restraint: an overturned pedlar's handcart, its wheel in the air, **pots, ladles and pan lids spilled all over the logs**, one boot, a torn blue sleeve. In the foreground on the right, close and cut off at
> the waist by the lower edge, two of the company from behind: a broad dwarf with a braided red beard, who has not drawn his axe but **is picking up one of the pan lids**, thoughtfully, and an elf archer with a grey hood who has an arrow
> on the string and is looking not at the birds but at the lid.
>
> Dead reeds, a skin of green on the water, mist lying in strips, no wind in anything. It must not look like: a heron colony in a nature book; crows on a battlefield; dragons; a golden light; birds of prey diving; a fight already in full
> swing; gore.

## 6. The roost (`lair_bronze_roost`)

<!-- paint: art_source/gemini/places/lair_bronze_roost.png | attach: art_source/gemini/places/lair_spider_nest.jpeg; art_source/gemini/beasts/bronze_bird_design.jpeg; art_source/gemini/beasts/old_bronze_design.jpeg | prefix: Create an image, 16:9. | note: the window of the birds' lair; paint after both designs -->
> [the birds places above]
>
> **An island of dead alders in the middle of a black lake in the fen, at dusk, seen from the reeds at the water's edge**, the sky behind it a low band of dull copper under heavy violet-grey cloud, and the lake holding the same band
> upside down. There is not a leaf on the trees: **every branch is bent down like a drawn bow under nests**, wide platforms as large as cartwheels, and they are not built of twigs but of **what the birds bring home: spears, oars, scythe
> blades, a ladder, a gate, wagon spokes, a church's iron cross**, woven together with weed and rope and caked white with droppings, which run down the trunks like candle wax. The ground of the island is white with them too, and **out of
> the white stick a hundred bronze feathers and the round tops of helmets**.
>
> Some twenty young birds, near and far: asleep on one leg with the beak along the back, sharpening a beak on a scythe, one stretching a wing so that all its blades stand against the copper sky like the pipes of an organ. **On the
> island's one bare hump, in the middle of the band, sits the old one on her nest, which is a rowing boat**, whole, pushed full of sheepskins; between her feet the curve of **one large dimpled egg**, dull green bronze. Her neck is up,
> she alone is awake, and her white eye is turned toward the reeds where we stand. In front of us, small and well told, somebody was here before: a flat-bottomed punt drawn up in the reeds with its pole still in the mud, and in it a big
> copper kettle and a wooden ladle tied to it with string.
>
> It must not look like: a pretty heronry at sunset, a tropical lagoon, a dragon's hoard of gold, a haunted castle, a spider's lair, a nest with a mother bird feeding chicks; no bodies, no skeletons posed; the copper is only in one band
> of the sky and on the edges of things.

# The roost on the map

<!-- paint-style: true pixels -->
> **True pixel art, perfectly crisp.** The whole picture is **one small pixel picture, exactly 128 pixels wide and 128 pixels high, enlarged without any smoothing**: every one of its pixels is a big flat square of one colour, all the
> same size, on one single grid. No soft edges, no blur, no glow, no gradients, no anti-aliasing, no detail finer than one of those pixels. Shapes are placed by hand, pixel by pixel: clear planes of light and shade in three to five flat
> tones, a dark outline one pixel thick only where a thing meets the background. **Small things are made simpler, never finer**: a twig, a rope, a spear is one whole such pixel wide.

## 7. The bronze roost, four of it (`lairs_c`)

<!-- paint: art_source/gemini/world_map/lairs_c.png | attach: art_source/gemini/world_map/lairs_b.png | prefix: Create an image, square 1:1, in exactly the same crisp pixel art, size of pixel, view and light as the attached sheet. Copy none of its pieces. | grid: 2x2 | note: four small lairs, 2 by 2: two in temperate swamp, one in snow, one in the desert -->
> [the true pixels above]
>
> A sheet of separate small places for the world map of a grim, low-fantasy mercenary game. **One view for all**: from above at an angle, as a bird sees the land it flies over. **One light for all**: cold daylight from the upper left;
> left faces lit, right faces dark. Muted, weathered colours. The background, in every cell and between them, is **one flat, pure magenta (#FF00FF)** and nothing else: no ground plane, no cast shadow, no mist, no grid lines. Nothing on
> the pieces is pink, purple or magenta. Each piece is **whole**, in the middle of its own cell, touching no edge, on **its own small ragged patch of mud and dark water**, hardly wider than itself. A few big clear shapes. No people, no
> text.
>
> **2 columns by 2 rows, 4 pieces, each in the middle of its own cell of 64 by 64 pixels and about 48 pixels wide.** All four are the lair of a flock of man-eating birds with bronze feathers. **No bird is seen**: what tells of them is
> the nests, the droppings that run white down everything, and bright bronze feathers stuck in the ground.
> 1. **Three dead alders on a hump of mud in black water**, bare branches bent under two broad flat nests of spears and poles; white streaks down the trunks, five bronze points in the mud. Black, white and bronze.
> 2. **The stump of a drowned stone tower, leaning**, its top one single huge nest like a hat too large for it, a broken ladder hanging out; green water round its foot. Wet grey and straw.
> 3. **In the snow: a boat frozen into the ice, mast up, a nest where the sail should be**, long icicles from it; bronze feathers in a ring in the snow. Pale blue-white and dark timber.
> 4. **In the desert: a shrunken salt marsh, cracked pale mud with one green pool, and one dead palm bent to the ground** by a nest of bones and tent poles. Pale ochre and green.
>
> They must **not** look like: a tree house, a stork's nest on a chimney, a scarecrow, a shipwreck with sails, the attached sheet's lairs.

# The third kind, and the other looks (2026-12-25)

The owner: three kinds at least in every group, and looks as well. **The bronze shrike** is the third; and each kind has three looks or four, whose stand-ins are the same drawing in other metals: here they get bodies of their own. Each `_looks` picture is cut apart into its stills; the animation sheets come after, the first look's in full and the others' over it.

## 8. The bronze shrike (`bronze_shrike`)

<!-- paint: art_source/gemini/beasts/bronze_shrike_design.png | attach: art_source/gemini/beasts/boar_brown.png; art_source/gemini/beasts/bronze_bird_design.jpeg | prefix: Create an image, 16:9. | note: the flock's butcher, in a dive: broad and short where the first bird is long and thin -->
> [the bird design above]
>
> The second attached picture is another bird of the same flock, there only for the metal: **everything it is, long, thin and far off, this one is not**.
>
> The creature is **the flock's butcher: a shrike as heavy as a boar, that hangs what it catches on thorns for later**. **It is in a dive, a hand's breadth from somebody's shoulders**, coming down to the right. It is **built like a
> fist**: a broad deep breast, no neck at all, **a great round head set straight on the shoulders**, flat on top, and in it a small hot red eye under a heavy ledge of a brow. The **beak is short, thick and black-brown, hooked at its tip
> like a butcher's hook**, the hook alone of bright bronze, with a second tooth of bronze behind it, and it is open: a dark red gullet. The wings are half shut and thrown back on both sides **like two great axes**, short, broad, blunt at
> the end, their front edge one single curved blade of beaten bronze, notched and shining; the feathers behind it soot brown and ash, barred. **Both feet are thrown forward in front of the breast, as thick as a child's arms, wrapped in
> rusty scales, each with three hooks open and one behind**; in the near one is still stuck a torn strip of blue cloth with a button on it. The tail is a short stiff wedge, worn ragged by thorns.
>
> What belongs to it alone: **in the feathers of its back stand five or six long black thorns, driven in point outward like nails**, and on one of them, small, hangs a leather glove. There is a scar where its ear should be.
>
> It must not look like: the first bird, or a fat version of it; an eagle, a hawk, a falcon or an owl; a parrot, a raven, a turkey; a gryphon, a dragon; a robot; no body and no limb on the thorns, only the glove.

## 9. The bronze bird's other looks

<!-- paint: art_source/gemini/beasts/bronze_bird_looks.png | attach: art_source/gemini/beasts/bronze_bird_design.jpeg | prefix: Create an image, 16:9. | note: three more of the flock's birds in one row -->
> **Three creatures in one row**, each whole, with much white between them, on a flat pure white background (#FFFFFF) and nothing else: no ground, no shadow, no text, no lines between them. Crisp pixel art exactly as in the first
> attached picture: the same big square pixels, the same thick near-black outline unbroken all round, the same few flat shades with hard edges, the light from the upper left; all seen exactly from the side, facing right, all of one
> height.
>
> The first attached picture shows **the bronze bird: a lean marsh bird in the air, its long neck folded in an S, its wings thrown up**, finished. These are others of the same kind: **the same size and the same way of standing or moving,
> so that they fight alike, but nobody may take one for another**: each has its own silhouette, its own dress or feathers, its own face, and one thing that belongs to it alone. Do not paint the attached one again.
>
> From left to right:
>
> **First, the copper-winged bird** (`bronze_bird_soot`): soot black all over with a dull violet sheen, **its blades of red copper**, and **half of the near wing's are gone**, so that the wing's rim is a gap-toothed comb; the skin of its
> neck black, the beak shorter and thicker than the others', copper red with a black tip; one leg ends in a stump and it does not seem to mind. The oldest fighter among them, and the ugliest.
>
> **Second, the verdigris bird** (`bronze_bird_salt`): bleached by salt: bone-white and pale grey feathers, thin as straw, and **every blade of metal gone pale green**, crusted and streaming with it, the green run down over its breast
> like tears; **a tall fan of green quills stands up on its head like a cockatoo's**; the neck longest of all, bare and pinkish white, the eye yellow and not red.
>
> **Third, the iron-quilled bird** (`bronze_bird_steel`): a russet bird, fox red on the breast and dark brown above, **its blades not bronze but blue-grey iron, narrow and long as knitting needles**, set wide apart, so that the wing
> looks like a rake; a **thick white ruff round the base of its neck**, like a vulture's collar but clean as snow; a slim straight grey beak, and a tail of only two feathers, as long as the bird itself.
>
> It must not look like: three colourings of one drawing; eagles, parrots, peacocks, phoenixes; anything pretty; machines.

## 10. The old one's other looks

<!-- paint: art_source/gemini/beasts/old_bronze_looks.png | attach: art_source/gemini/beasts/old_bronze_design.jpeg | prefix: Create an image, 16:9. | note: three more old ones in one row, standing -->
> **Three creatures in one row**, each whole, with much white between them, on a flat pure white background (#FFFFFF) and nothing else: no ground, no shadow, no text, no lines between them. Crisp pixel art exactly as in the first
> attached picture: the same big square pixels, the same thick near-black outline unbroken all round, the same few flat shades with hard edges, the light from the upper left; all seen exactly from the side, facing right, all of one
> height.
>
> The first attached picture shows **the old bronze: a hunched mound of metal scales on two thick legs with a neck like a python**, finished. These are others of the same kind: **the same size and the same way of standing or moving, so
> that they fight alike, but nobody may take one for another**: each has its own silhouette, its own dress or feathers, its own face, and one thing that belongs to it alone. Do not paint the attached one again.
>
> From left to right:
>
> **First, old verdigris** (`old_bronze_green`): she has stood in the lake up to her breast for a lifetime: **green from the crown to the water line, and below it black**, the scales grown together under a crust like limescale, **long
> curtains of dripping weed hanging from both wings to the ground**, three freshwater mussels on her shoulder; her neck thin and white with loose folds, the beak worn down to half its length; one eye shut for good.
>
> **Second, old copper** (`old_bronze_black`): the one that was hunted: narrow and high-backed, standing half turned to spring, black scales with **red copper showing raw wherever something tore them**; **six broken spears and a whole
> boat-hook stand in its back like the spines of a hedgehog**, their shafts grey with age, a rag of a banner still on one; its crown is gone, the head bald and dented; the beak bent a little to one side.
>
> **Third, old brass** (`old_bronze_gold`): the one people brought gifts to: the broadest, sitting back on its tail like a merchant on a bench; its scales **rubbed smooth and bright yellow on the breast and the shoulders by a hundred
> years of hands**, brown everywhere else; round the foot of its neck **a tangle of old offerings: strings of beads, two cow bells, a horseshoe, a child's shoe**; a double crown of quills, all whole; both eyes clear and quite pleased.
>
> It must not look like: one bird painted three times; ostriches or turkeys; statues on a plinth; dragons; a treasure; anything about to fly.

### Old brass again, by herself

(Painted 2026-12-26 with the other two, who are right and in the game; she came out with four legs and a lizard's tail, so she could not fight as they do.)

<!-- paint: art_source/gemini/beasts/old_bronze_gold_design.png | attach: art_source/gemini/beasts/old_bronze_design.jpeg | prefix: Create an image, 16:9. | note: the golden old one again: a BIRD on two legs, with a fan of tail feathers. Count the legs: two -->
> One single picture of the creature described below, big, in the middle of a flat pure white background (#FFFFFF) and nothing else: no ground, no shadow, no text. Crisp pixel art exactly as in the attached picture: the same big square pixels, the same thick near-black outline unbroken all round, the same few flat shades with hard edges, the light from the upper left; seen exactly from the side, facing right.
>
> The attached picture shows **the old bronze: a huge bird, a hunched mound of metal scales on two thick legs, two wings like slabs folded at its sides, a neck like a python, and behind a short broad fan of stiff metal tail feathers**. Paint another of the same kind, **built exactly so: standing upright on its TWO bird's legs, both seen whole, the feet flat on the ground a stride apart, with three thick toes in front and one behind; two folded wings; the same fan of straight, blade-shaped tail feathers reaching down to the ground behind it**. The same size, the same stance, so that the two fight alike; but nobody may take one for the other.
>
> This is **old brass, the one people brought gifts to**, the broadest of them all and the best fed: the breast thrust out like a mayor's, the neck held high and straight. Its scales are **rubbed smooth and bright yellow on the breast and the shoulders by a hundred years of hands**, and everywhere else a warm dull brown, dark in the seams. On the head **a double crown of long quills, all of them whole, spread like the rays of a rising sun**; the beak long, heavy, unbroken, polished pale at the tip; both eyes clear, brown and quite pleased with what they see.
> **Round the foot of its neck hangs a tangle of old offerings: three strings of red, green and blue beads, two cow bells, a horseshoe and a child's shoe** on a lace. One tail feather has a ribbon tied to it, faded pink, in a bow.
>
> It must not look like: a dragon, a griffin, a lizard or anything on four legs; anything with a tail that bends, curls or tapers; an ostrich, a turkey or a peacock; a statue on a plinth; a heap of treasure; the attached bird painted yellow; anything sitting, or about to fly.

## 11. The shrike's other looks

<!-- paint: art_source/gemini/beasts/bronze_shrike_looks.png | attach: art_source/gemini/beasts/bronze_shrike_design.jpeg | prefix: Create an image, 16:9. | note: two more shrikes, side by side, in a dive -->
> **Two creatures in one row**, each whole, with much white between them, on a flat pure white background (#FFFFFF) and nothing else: no ground, no shadow, no text, no lines between them. Crisp pixel art exactly as in the first attached
> picture: the same big square pixels, the same thick near-black outline unbroken all round, the same few flat shades with hard edges, the light from the upper left; all seen exactly from the side, facing right, all of one height.
>
> The first attached picture shows **the bronze shrike: a bird built like a fist, in a dive, both feet thrown forward**, finished. These are others of the same kind: **the same size and the same way of standing or moving, so that they
> fight alike, but nobody may take one for another**: each has its own silhouette, its own dress or feathers, its own face, and one thing that belongs to it alone. Do not paint the attached one again.
>
> **On the left, the masked shrike** (`bronze_shrike_masked`): pearl grey above and white below, sleek, narrower than the first, every feather in its place, **a band as black as tar across both eyes, from the beak to the back of the
> head, like a robber's mask**, and out of the black the red eye; the wings' edges of cold blue iron, long and sickle-shaped; the feet clean and grey. It carries no thorns: **round its neck, on a thong, hangs one long polished thorn like
> a priest's cross**. It is quiet, and enjoys its work.
>
> **On the right, the rust shrike** (`bronze_shrike_rust`): big-headed and shaggy, dark red-brown like an old nail, its feathers stiff with it, standing off in clumps; the wings' blades **eaten through by rust, full of holes like lace**;
> the beak cracked down the middle and bound round, somehow, with wire; the breast stuck all over with burrs; **a whole branch of blackthorn has grown fast in its back and has two white flowers on it**.
>
> It must not look like: the first shrike in other colours; eagles, falcons, owls; pirates; anything cute.
