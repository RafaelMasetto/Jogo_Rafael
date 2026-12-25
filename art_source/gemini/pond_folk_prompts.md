# The black mill-pond (step 41j)

The vodyanoy of the eastern tales, his rusalki and his drowned (`docs/monster_kits.md`). In the game since 2026-12-25 with **stand-ins drawn by code** (`tools/draw_pond_folk.py`), borrowed icons and the boars' wallow for a lair. Ten pictures:

| Picture | What it is | Then |
|---|---|---|
| `beasts/drowned_man_design`, `rusalka_design`, `pond_master_design` | the three kinds, one big still each | `still_from_design.py` (47, 57 and 71 pixels high); then Claude writes their animation sheets |
| `beasts/drowned_looks`, `rusalka_looks`, `pond_master_looks` | their other looks, in a row | cut apart, the same |
| `pond_folk/icons` (4 by 4) | the nine actions, the six passives, and the old mill for later | `cut_icon_sheet.gd --grid=4x4 --size=48 --bg=1c1c1c`; each action its own `"icon"`; the passives off the waiting list in `tests/progression_test.gd` |
| `pond_folk/goods` (2 by 2) | `wet_purse`, `drowned_bell` / `soul_cup`, `masters_pipe` | `cut_icon_sheet.gd --grid=2x2 --trim --size=48` into `assets/ui/goods_icons/` |
| `places/encounter_drowned`, `places/lair_mill_pond` | the windows' pictures | `tools/cut_places.ps1` |

The pond on the map goes on a later sheet of lairs, with the next kind that needs one.

# The three kinds

<!-- paint-style: pond design -->
> One single picture of the creature described below, big, in the middle of a flat pure white background (#FFFFFF) and nothing else: no grid, no other frames, no ground, no shadow, no text. Crisp pixel art exactly like the attached
> picture (the same big square pixels, the same thick near-black outline unbroken all round, the same few flat shades with hard edges, the light from the upper left); **use the attached picture only for that**, not for the animal: the
> animal in it must not appear, nor lend this one its shape, its coat or its pose. What is painted fills two thirds of the picture's width, seen exactly from the side, facing right. Its outline alone, filled with black, must be enough to
> know it by.

## 1. The drowned man (`drowned_man`)

<!-- paint: art_source/gemini/beasts/drowned_man_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: a drowned miller's lad: heavy, white, soaked; not a skeleton, not a green zombie -->
> [the pond design above]
>
> The creature is **a miller's lad who went out one evening to free the wheel, and has been under it since spring**. As tall as a man, and heavier than he was: **everything on him is swollen with water**, the face round and smooth as a
> peeled egg, the hands as big as loaves, the fingers thick, white and wrinkled like a washerwoman's; the skin **the colour of candle wax, bluish in the hollows**, not a wound on it. The eyes are open, pale and round as a fish's, and
> look at nobody. The mouth is a little open, and **out of it, all the time, runs a thread of water**. His hair is pasted to his head, dark, with a small snail in it.
>
> He walks as one walks on the bottom: **leaning far forward, one foot dragging, both arms held straight out before him, palms down, to feel the way**, the fingers half closed on somebody who is not there yet. He wears what he had on: a
> miller's smock, once white with flour, now **grey-brown, stuck to him, the flour turned to paste in every fold**, one sleeve torn off at the elbow; knee breeches; one wooden clog, the other foot bare. **A loop of the mill's own chain
> is wound twice round his waist, and hangs down behind him with a cogwheel of oak on its end, as large as a plate**, which leaves a furrow. Water stands in drops on all of him and falls from his elbows.
>
> He is dead, and he is not angry: he only wants company. It must not look like: a skeleton or a rotting zombie with bones and wounds; a green monster; a ghost one can see through; a sailor or a pirate; somebody shambling with his tongue
> out; blood.

## 2. The rusalka (`rusalka`)

<!-- paint: art_source/gemini/beasts/rusalka_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: grown, fully dressed, and frightening because she is so calm; not a mermaid -->
> [the pond design above]
>
> The creature is **a grown woman who drowned on the eve of her wedding, many summers ago, and has been combing her hair since**. She **stands upright on the water's edge, slender and very still, taller than a man by the wreath on her
> head**, and turns to the right; her weight is on one bare foot, as if she had just stopped dancing. **The hair is the greater part of her: dark green like deep water, straight, wet and heavy, down over her back to the ground and a yard
> along it**, and water runs down through it in clear threads and drips from its ends without ever stopping. Her near hand is raised behind her head and **draws a wide comb of white fishbone** through it; the far one is held out in front
> of her, palm up, quite friendly, **as one invites somebody to a dance**.
>
> She wears a long shift of heavy undyed linen, high at the neck, to the ankles and to the wrists, soaked and hanging in straight folds, **its hem and cuffs embroidered with small red birds**, faded to rose; over it a sleeveless overgown
> of grey-green wool. Her face is oval, white as milk with a cold blue shadow, the brows dark and level, the **eyes large, sea-green and without any white in them**, and she smiles with her lips closed. **On her head a wreath of living
> water lilies, two white and one yellow, with a small frog sitting among them.** Nothing on her is dead: that is what is wrong with her.
>
> It must not look like: a mermaid (no tail, no scales, no shells); a bare or a seductive figure, a bather, a nymph out of a painting; a zombie or a corpse; a witch, a ghost in a sheet, an elf with pointed ears; a princess; a child.

## 3. The pond master (`pond_master`)

<!-- paint: art_source/gemini/beasts/pond_master_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: the frog-faced old man: enormous, wet, polite. The third of the pond; it must not look like the Bolotnik's picture -->
> [the pond design above]
>
> The creature is **the vodyanoy, the master of a mill-pond, who has drowned four millers and been to the funeral of every one**. He **stands, as wide as he is high, a head taller than a man, on two short bowed legs that end in webbed
> feet as big as shovels**, and leans back a little to carry his belly, which hangs out in front of him bare, pale yellow and spotted like a toad's, **a wet waistcoat of plum-coloured cloth strained across it on one silver button**. Over
> that an old-fashioned long coat, dark wine red, too good for a peasant, black with water to the waist; **from its left tail, and only from that one, water runs, all the time, into a puddle he always seems to have brought with him**.
> His skin is a frog's, smooth, dark moss green above and yellow below.
>
> The head has no neck: **a frog's broad flat head as wide as his shoulders**, a mouth from ear to ear, closed, its corners turned up in good manners; **two round golden eyes that stand up on top like lamps, and do not blink at the same
> time**: the near one is half shut. From the lip down hangs **a beard of living pondweed, green and brown, to the button**, with a dragonfly on it. One great webbed hand lies flat on his belly. **In the other, held out to the right like
> a landlord showing the way in, he has a long black pipe of bog oak with a silver lid**, and what comes out of it is not smoke but a slow drop.
>
> He is an old gentleman, and has all the time in the world. It must not look like: a frog in a fairy-tale book, a cartoon toad, a prince; an orc, a troll, a goblin; an ogre with a club; a fisherman; a merman with a tail; the thin old
> man of any other picture.

# Their other looks

## 4. The other drowned

<!-- paint: art_source/gemini/beasts/drowned_looks.png | attach: art_source/gemini/beasts/drowned_man_design.jpeg | prefix: Create an image, 16:9. | note: four in a row: a woman, a soldier, a carter, a monk. All fully dressed -->
> **Four figures in one row**, each whole, with much white between them, on a flat pure white background (#FFFFFF) and nothing else: no ground, no shadow, no text, no lines between them. Crisp pixel art exactly as in the first attached
> picture: the same big square pixels, the same thick near-black outline unbroken all round, the same few flat shades with hard edges, the light from the upper left; all seen exactly from the side, facing right, all of one height.
>
> The first attached picture shows **the drowned miller's lad**, finished. These are others of the same kind: **the same size and the same way of standing or moving, so that they fight alike, but nobody may take one for another**: each
> has its own silhouette, its own dress or feathers, its own face, and one thing that belongs to it alone. Do not paint the attached one again.
>
> All four are drowned, swollen, wax-white and dripping, and walk bent forward with both arms held out before them. From left to right:
>
> **First, the drowned woman** (`drowned_woman`): a farmer's wife of forty, broad and strong; a **long heavy skirt of faded blue, black with water, that drags after her**, an apron, a kerchief slipped back from loosened red-brown hair
> that hangs to her waist; on her arm, still, **a round willow basket with a lid, tied shut**, and weed coming out from under the lid.
>
> **Second, the drowned soldier** (`drowned_soldier`): he went through the ice in his armour: a **rusted kettle hat hanging by its strap on one side of his head**, a brick-red gambeson burst at the seams, one iron elbow; he is the
> tallest, and the arrow in his shoulder is so old that a mussel has grown on it.
>
> **Third, the drowned carter** (`drowned_carter`): the fattest, short, with a great soft belly and a drooping grey moustache with bubbles in it; a moss-green jerkin, a flat cap; **over his shoulder the horse's collar, stuffed with
> straw, and a rein trailing from it into the water behind him**. The horse is not there.
>
> **Fourth, the drowned monk** (`drowned_monk`): lean, the only one who is; a black-brown habit whose **hood is pulled so far forward that one sees only a white chin and water running off it**; round his neck a wooden cross and round his
> wrist **a bell rope, with a hand's breadth of the beam it was fastened to**.
>
> It must not look like: one body in four costumes; skeletons; green zombies; pirates; ghosts; anybody bare, bleeding or wounded.

## 5. The other rusalki

<!-- paint: art_source/gemini/beasts/rusalka_looks.png | attach: art_source/gemini/beasts/rusalka_design.jpeg | prefix: Create an image, 16:9. | note: two in a row, grown women, fully dressed: the bride, and the one of the black water -->
> **Two figures in one row**, each whole, with much white between them, on a flat pure white background (#FFFFFF) and nothing else: no ground, no shadow, no text, no lines between them. Crisp pixel art exactly as in the first attached
> picture: the same big square pixels, the same thick near-black outline unbroken all round, the same few flat shades with hard edges, the light from the upper left; all seen exactly from the side, facing right, all of one height.
>
> The first attached picture shows **the rusalka: a slender woman with hair to the ground, combing it**, finished. These are others of the same kind: **the same size and the same way of standing or moving, so that they fight alike, but
> nobody may take one for another**: each has its own silhouette, its own dress or feathers, its own face, and one thing that belongs to it alone. Do not paint the attached one again.
>
> Both are grown women, fully dressed, standing upright, one hand in their hair with a comb and one held out. From left to right:
>
> **First, the bride** (`rusalka_bride`): she was already in her wedding clothes: **a long veil of white linen, torn and grown grey-green at its hem, falls from a tall stiff headdress sewn with river pearls, over her shoulder to the
> ground**, and only a braid as thick as an arm, wheat yellow, shows from under it; a white gown to the wrists and the ground under a coat of silver brocade gone dull; **her comb is of silver, and three of its teeth are missing**; her
> eyes are shut, and she is smiling all the same.
>
> **Second, the one of the black water** (`rusalka_black`): from a bog, not a river: taller, straight as a post, in a **narrow high-necked gown the colour of blackberries**; hair black as pitch and so long that she has wound it once
> round her waist like a belt; **round her brow stands a crown of seven dead bulrushes**; the hand held out to us wears a glove of wet black peat to the elbow; her face is narrow, her eyes amber, and she does not smile.
>
> It must not look like: the first one in another dress; mermaids; bare or seductive figures; ghosts in sheets; evil queens with staffs; children.

## 6. The other masters

<!-- paint: art_source/gemini/beasts/pond_master_looks.png | attach: art_source/gemini/beasts/pond_master_design.jpeg | prefix: Create an image, 16:9. | note: two in a row: the catfish, and the pike -->
> **Two figures in one row**, each whole, with much white between them, on a flat pure white background (#FFFFFF) and nothing else: no ground, no shadow, no text, no lines between them. Crisp pixel art exactly as in the first attached
> picture: the same big square pixels, the same thick near-black outline unbroken all round, the same few flat shades with hard edges, the light from the upper left; all seen exactly from the side, facing right, all of one height.
>
> The first attached picture shows **the pond master with the frog's face: very fat, in an old coat, on short bowed legs**, finished. These are others of the same kind: **the same size and the same way of standing or moving, so that they
> fight alike, but nobody may take one for another**: each has its own silhouette, its own dress or feathers, its own face, and one thing that belongs to it alone. Do not paint the attached one again.
>
> From left to right:
>
> **First, the catfish** (`pond_master_catfish`), who has a river: broad and sleepy, slate grey above and cream below, **a catfish's wide flat head with no eyes to speak of, two white beads, and six long whiskers, two of them down to his
> knees, plaited at their ends like a merchant's beard**; the skin bare and slippery, a dark fin from the crown down his back that has split the seam of his coat; the coat of bottle-green wool, **a miller's sack worn as a shawl round his
> shoulders, still with flour in it**; in his hand no pipe but **a key as long as a forearm**, the sluice's.
>
> **Second, the pike** (`pond_master_pike`), who has a lake, and is hungry: **the lean one**: the coat, midnight blue with tarnished braid, hangs on him as on a nail; olive skin with rows of pale yellow spots; **a pike's long flat jaw,
> longer than his arm, full of small teeth pointing backward, one of them gold**, and behind it a cold yellow eye that looks straight at us; a fringe of spines for hair; he stands bent forward, not back, with both long webbed hands
> rubbing one another; **a watch-chain of fish-hooks across his waistcoat**.
>
> It must not look like: the frog again; sharks or sea monsters; cartoon fish in clothes; crocodiles; mermen with tails; pirates.

# The icons

## 7. The pond's actions and nature (`pond_folk/icons`)

<!-- paint: art_source/gemini/pond_folk/icons.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/pets_icons/sheet_c.jpeg; art_source/gemini/beasts/drowned_man_design.jpeg; art_source/gemini/beasts/rusalka_design.jpeg; art_source/gemini/beasts/pond_master_design.jpeg | prefix: Create an image, square 1:1, painted in exactly the same style as the first two attached sheets. | grid: 4x4 | note: sixteen icons; paint after the three designs -->
> A sheet of 16 skill icons for a grim, low-fantasy mercenary game, arranged as an exact grid of 4 columns and 4 rows of equal square cells separated by thin near-black lines. Each cell is one small scene, centred, with a clear margin
> all round so nothing touches the cell's edge but what comes in from it, on a plain, flat, very dark charcoal background. **Painted** style, as in the first two attached sheets (never pixel art): bold, simple silhouettes that read at a
> very small size (48 pixels), a dark outline around each thing, detailed but restrained shading, a clear light side and shadow side, lit by warm firelight from the upper left. The base colours are weathered: wet black oak, bog brown,
> candle-wax white; on top of that **each icon has one strong, saturated accent colour of its own**, named in its cell. No text, no letters, no numbers, no frames inside the cells, no magical glow, no drawn lines for sound, speed or
> pain.
>
> **People:** an arm or a leg comes in from the cell's edge, where its body is; a body is either whole, head and all, or cut off by the cell's own edge. A face is dim under a nasal bar or a hood, or we see the person from behind.
> **Ground and water:** a small patch in the middle of the dark background, never reaching the cell's edges. The first two attached sheets are the **style** alone: copy nothing from them. The others are pixel-art figures, attached **only
> to show who they are**: **the drowned man**, swollen, wax-white, his arms held out; **the rusalka**, fully dressed, with green hair to the ground and a wreath of lilies; **the pond master**, enormously fat, frog-faced, in a wine-red
> coat. Paint them in the style of the first two, never as pixels.
>
> The 16 icons, left to right, top to bottom, in this order: `drag_under`, `through_the_water`, `open_the_sluice`, `clutch` / `pull_to_the_water`, `lungful`, `song_over_the_water`, `comb_the_water` / `tickle`, `waterlogged`,
> `does_not_let_go`, `never_dry` / `keeper_of_the_drowned`, `wet_hair`, `nobody_strikes_her_first`, a spare:
> 1. **Drag under** (accent: deep teal). Seen from under the water, looking up: a round pool of **teal** light above, and against it, black, a soldier's two boots and kicking legs, cut off by the upper edge; a webbed hand as big as a
> shovel, coming up from the lower edge, closed round one ankle.
> 2. **Through the water** (accent: moss green). Two small round pools in dark ground: into the left one the last of a wine-red coat-tail is just slipping; out of the right one two golden eyes and a flat **green** brow are already
> looking.
> 3. **Open the sluice** (accent: foaming white-blue). A sluice gate of black oak being lifted by a chain; from under it bursts a tongue of **pale blue** water that has just knocked a helmet over.
> 4. **Clutch** (accent: wax white). Two swollen **white** hands, coming in from the left edge, closed one over the other round a mailed forearm that comes from the right; the rings have bent under the fingers.
> 5. **Pull to the water** (accent: rust orange). Seen from behind: a drowned man walking away toward a black pool with his chain and cogwheel; he leads by the wrist, like a child, a soldier in an **orange-brown** cloak who leans back
> with both heels ploughing the mud.
> 6. **Lungful** (accent: ice blue). The drowned man's head from the side, bent forward, cheeks blown out, and from his mouth a gush of black water with small **ice-blue** splinters in it, over a gauntlet held up from the right edge.
> 7. **Song over the water** (accent: moon silver). The rusalka small and far off on a stone in a pool, her back to us, a **silver** line of light on her hair; in front, large, cut off by the lower edge, a man's helmeted head and
> shoulders from behind, and his spear is just falling out of his open hand.
> 8. **Comb the water** (accent: spring green). A white fishbone comb, held by a slim hand from the upper edge, drawn through a hank of **green** hair; where the hair leaves the comb it has turned to water and runs away over the ground.
> 9. **Tickle** (accent: warm yellow). A bearded man on his back on a small patch of grass, whole, helmet rolled away, eyes screwed shut and mouth wide open with laughter, his face **flushed and lit yellow**, and four small white hands
> at his ribs, coming in from the two sides.
> 10. **Waterlogged** (accent: blue-violet). A club's iron head sunk to its haft in a swollen body in a soaked smock, cut off at chest and hip by the cell's edges, water squeezed out all round it in **blue-violet** drops, as from a
> sponge.
> 11. **Does not let go** (accent: brass). One white hand alone lying on a plank, cut off by the left edge at the wrist's lace of weed, its five fingers still closed fast round a torn-off **brass** belt buckle with a hand's length of
> belt.
> 12. **Never dry** (accent: turquoise). A wine-red coat hung on a nail in a dry, dusty beam, and from its one tail water running, and under it, on the dry boards, a **turquoise** puddle with a small fish in it.
> 13. **Keeper of the drowned** (accent: amber). A dark shelf with a row of seven clay cups turned upside down, sealed round their rims with wax; a webbed hand from the right edge has just tipped one, and from under it falls a thin line
> of **amber** light.
> 14. **Wet hair** (accent: emerald). A long heavy plait of **emerald** hair hanging down over a dry stone wall in the light of a fire; its lower half is wet and shining, its upper half has gone grey, brittle and split like straw.
> 15. **Nobody strikes her first** (accent: rose). A mailed arm with a raised sword from the right edge, stopped in the air, the wrist gone soft; before the blade, close to it and quite unafraid, the rusalka's face in profile, one
> **rose**-white water lily behind her ear.
> 16. **The old mill** (accent: blood red). A black mill wheel standing still, seen from in front, and caught on one of its paddles, dripping, a single **red** cap.

## 8. What the pond leaves (`pond_folk/goods`)

<!-- paint: art_source/gemini/pond_folk/goods.png | attach: art_source/gemini/goods_icons/sheet_c.jpeg | prefix: Create an image, square 1:1, in exactly the same painted style as the attached sheet. | grid: 2x2 | note: four icons, 2 by 2 -->
> A sheet of 4 icons for a grim, low-fantasy mercenary game, arranged as an exact 2x2 grid of equal square cells that fills the whole square picture, the cells separated by thin near-black lines. Each cell holds one thing, centred, with
> a margin all round, lying or standing on a small dark patch of ground in the middle of a plain, very dark charcoal background that is seen all round it. Painted style, as in the attached sheet, of which nothing else is copied: bold,
> simple silhouettes that read at 32 pixels, a dark outline round each object, detailed but restrained shading, lit by warm firelight from the upper left. Each icon has one strong colour of its own. Everything looks handled and carried:
> dents, stains, frayed cord. Nothing floats; no people, no hands, no text, no letters, no frames inside the cells, no glow.
>
> 1. **Wet purse**: a fat drawstring purse of soaked brown leather, sagging in a small pool of its own, its mouth fallen open on coins gone **bright green**; out from among them looks the head of one very small silver fish.
> 2. **Drowned bell**: a bronze bell as large as two fists, lying on its side, **crusted with white barnacles and pale mussels** down one half and dull **ochre** on the other, half a rotten rope through its loop; the clapper is a round
> river stone.
> 3. **Upturned cup**: a plain **red clay** cup standing upside down on a chipped saucer, a thick ring of yellow wax poured all round its rim to seal it, a thumbprint in the wax; and the wax is bulging out a little on one side, as if
> something pushed.
> 4. **Pond master's pipe**: a pipe as long as an arm lying slantwise across the whole cell on two pebbles: a stem of bog oak black as coal, a bowl like a fist with a **silver** lid shaped as a frog's head, a blue tassel, and from the
> bowl's rim one large clear drop about to fall.

# The windows' pictures

<!-- paint-style: pond places -->
> A wide 16:9 painted illustration for a grim, low-fantasy mercenary game, in exactly the same painting style, palette and light as the attached picture. Painted style: detailed but restrained, clear shapes, visible brushwork, a clear
> light side and shadow side, deep shadows. Dark, muted, weathered colours: soot, mud, dead reed, wet grey stone, worn iron, wet black oak; deep red only for blood. Grim, bleak, weathered; nothing lush, bright, cheerful or heroic.
> **Everything that matters lies in the middle band of the picture**, between a third and two thirds of its height: the game shows only a wide strip there, so the top is only sky and the bottom only water and mud. Everybody's head is
> whole and inside that band. No text, no letters, no borders, no frames.
>
> **Those who live there, as in the other attached pictures, which are pixel art and only show who they are; paint them in the style of the first.** The drowned: swollen, wax-white, soaked, walking bent forward with their arms held out
> before them. The rusalki: grown women, fully dressed, very still, with wet hair to the ground. Their master: a frog-faced old man as wide as he is high, in a long wine-red coat.

## 9. The drowned on the road (`encounter_drowned`)

<!-- paint: art_source/gemini/places/encounter_drowned.png | attach: art_source/gemini/places/encounter_spiders.jpeg; art_source/gemini/beasts/drowned_man_design.jpeg; art_source/gemini/beasts/rusalka_design.jpeg; art_source/gemini/beasts/pond_master_design.jpeg | prefix: Create an image, 16:9. | note: the window of the drowned met on the road; paint after the three designs -->
> [the pond places above]
>
> **A sunken road between two hedges at first light, after a night of rain, and it is not mist that lies on it but water, a hand deep, where yesterday there was none.** We stand in it and look along it. **Seven of the drowned are coming
> toward us up the middle of the road, slowly, in no order, arms out**: in front the miller's lad with his chain, the oak cogwheel behind him cutting a furrow through the water; beside him a farmer's wife with a lidded basket on her arm;
> a soldier in a rusted kettle hat; a monk whose hood shows only a wet chin; and behind them others, grey on grey, whom one counts twice. They do not look at us. Each leaves rings on the water, and the rings run together.
>
> **On the milestone at the left of the band sits a rusalka, her feet in the water, combing her hair, and she alone looks up**, as one looks at guests who are a little early. Far back where the road goes down, small and black against the
> pale sky, one sees a very broad figure in a long coat, holding an umbrella of a burdock leaf. In the foreground on the right, cut off at the waist by the lower edge, one of the company from behind: a big centaur with a grey plait,
> **who has just noticed that the water has reached his fetlocks and lifts one hoof out of it**, a lantern on a pole in his hand, still lit, its small orange light the only warm thing here.
>
> It must not look like: a zombie horde running; skeletons; ghosts one can see through; a flood with waves; a battle; blood; anybody bare.

## 10. The black mill-pond (`lair_mill_pond`)

<!-- paint: art_source/gemini/places/lair_mill_pond.png | attach: art_source/gemini/places/lair_spider_nest.jpeg; art_source/gemini/beasts/drowned_man_design.jpeg; art_source/gemini/beasts/rusalka_design.jpeg; art_source/gemini/beasts/pond_master_design.jpeg | prefix: Create an image, 16:9. | note: the window of the pond master's lair; paint after the three designs -->
> [the pond places above]
>
> **A mill nobody has worked for thirty years, at dusk in autumn, seen from the far bank of its pond.** The water fills the lower half of the band, **black, perfectly flat, with one lane of cold yellow light across it from a single lit
> window**, for somebody is at home. The mill leans over it on the right, three storeys of tarred planks, its roof broken in like a hat somebody sat on; **the great wheel stands still, bearded with weed to the ground, and on its paddles,
> neatly, in a row, hang things to dry: a coat, a pair of small boots, a red cap, a fiddle**.
>
> **On the end of the landing stage, in the middle of the band, the master sits in an armchair** that the feet of the stage can hardly carry, his legs in the water to the knee, a long black pipe in his mouth, a table with a white cloth
> beside him: **on it stand eleven clay cups, all of them upside down**, and one the right way up, and he has his hand on that one. He has seen us and lifts two fingers from it, a host's gesture. Around the stage, **in the water up to
> their chins, faces turned to him, stand nine or ten of the drowned, as still as posts**; one has a heron on his head. On a willow stump at the left a rusalka in grey-green lets her hair hang into the pond, and the lane of light breaks
> on it.
>
> In front of us, in the reeds: a rowing boat with the bottom out, a miller's lantern, a sign on a leaning post with nothing on it any more. Yellow leaves lie on the water and none of them drifts.
>
> It must not look like: a charming watermill on a postcard, a witch's hut, a haunted castle, a harbour; bodies floating; anybody bare; moonlight; magic glow on the water.
