# A tavern and a market for every region (2026-12-24)

**Painted, cut and in the game (2026-12-24).**

The owner asked for more to paint, with several peoples in it. Until now every settlement of the world, from the fjords to the dunes, opened the same tavern (`places/tavern`) and the same market (`places/market`). **Twelve pictures**: `tavern_<region>` and `market_<region>`, for the six regions.
Who drinks and trades in each follows where the peoples live: dwarves in the North, elves and the winged in the West, centaurs in the East, everybody in the Heartlands; the South and the Desert are roads' ends, where some of each wash up.

**When they are in** (Claude): cut with `tools\cut_places.ps1` into `assets/illustrations/places/`; `PlacePictures` asks for the region's own and falls back on the old one, so they can come in one at a time; their names go into `tests/world_test.gd` (66 place pictures now). **The market's window shows a slimmer band than the others**, twice as slim: its people are
painted from close by, their heads near the middle.

<!-- paint-style: tavern style -->
> A wide 16:9 painted illustration for a grim, low-fantasy mercenary game, in exactly the same painting style, palette and handling of light as the first attached picture. **Take from that picture only the style**: this is another house in another country, with other people and another arrangement of the room. The second attached picture shows how people build in
> this region: take its materials and its carpentry from there, and nothing else. Painted style: detailed but restrained, clear shapes, a dark outline round people and things, visible brushwork, a clear light side and shadow side, deep shadows. Dark, muted, weathered colours: soot, mud, dark timber, wet grey stone, worn iron, dull brass; deep red only for blood. Grim,
> weathered, crooked, lived in; nothing lush, bright, cheerful or heroic. A plain, worn medieval world, no magic, nothing in it machine-made or modern. **Everything that matters lies in the middle band of the picture**, between a third and two thirds of its height: the game shows only a wide strip there, so the top is only rafters or roof and the bottom only floor.
> Everybody's head is whole and inside that band. People sit on benches and stand on the floor, never on tables; everybody uses every thing the right way round. Things have their true size against the hands and faces beside them. No text, no letters, no numbers, no signs with writing, no borders, no frames.

<!-- paint-style: market style -->
> A wide 16:9 painted illustration for a grim, low-fantasy mercenary game, in exactly the same painting style, palette and handling of light as the first attached picture. **Take from that picture only the style**, not the room nor its people. The second attached picture shows how people build in this region: the houses behind the market are of that make. Painted style:
> detailed but restrained, clear shapes, a dark outline round people and things, visible brushwork, a clear light side and shadow side, deep shadows. Dark, muted, weathered colours: soot, mud, dark timber, wet stone, worn iron, dull brass; deep red only for blood. Grim, weathered, crooked, lived in; nothing lush, bright, cheerful or heroic. A plain, worn medieval
> world, no magic, nothing in it machine-made or modern. **Seen from close by, over one long counter**: five or six people from the waist up, large, their heads side by side in **the very middle of the picture's height**, since the game shows only a narrow strip there; above them only awnings, roofs and sky, below them only the counter's front and the ground.
> Everybody's head is whole. Things have their true size against the hands beside them. No text, no letters, no numbers, no signs with writing, no borders, no frames.

<!-- paint-style: dwarf line -->
> **The dwarves**: they reach a human's shoulder and are as broad as one or broader, with a long deep body on short thick legs, no neck, big square hands, ruddy skin, a big broad nose and a heavy brow; the men have great beards, the women are **beardless**, with round strong faces and thick braids. They wear the same worn clothes as everybody, thick and well stitched.
> Never a gnome with a pointed hat, a child, or a horned helmet.

<!-- paint-style: elf line -->
> **The elves**: as tall as a human or a little taller, narrow and long-limbed, fair or very pale, with **long pointed ears that show through the hair**, a fine sharp face and no beard. They wear the same worn, muddy clothes as anybody. Never a glowing elf-lord, a fairy, silk robes, jewels or a crown of leaves.

<!-- paint-style: centaur line -->
> **The centaurs**, as in the attached picture of them (it is pixel art, there only to show what this people looks like; paint them as the rest of the picture is painted): a human from the waist up on **the body of a small sturdy horse with four legs**, the head a head and a half above a standing human's; dressed from the waist up in worn coats, blankets and straps on
> the horse's back, unshod hooves. They need a horse's room. Never a rider on a horse, never a riding saddle (nobody rides them), never two legs or five, never a Greek statue.

<!-- paint-style: winged line -->
> **The winged**, as in the attached picture of them (it is pixel art, there only to show what this people looks like; paint them as the rest of the picture is painted): as tall as a human, stocky, with **the head of a hawk**: feathers, a short hooked beak, fierce round eyes; **two great feathered wings folded at the back**, and arms and hands besides; bird's feet
> with talons. They are dressed as everybody, the coat cut open behind for the wings. Never an angel, a human face, bat's wings or a gargoyle; always dressed.

## The taverns

<!-- paint: art_source/gemini/places/tavern_north.png | attach: art_source/gemini/places/place_merchants_hall.jpeg; art_source/gemini/places/place_church_north.jpeg | prefix: Create an image, 16:9. | note: the North's tavern: an upturned ship for a roof, and dwarves at home -->
> [the tavern style above]
>
> **A drinking hall of the North whose roof is an old longship turned keel upward**, its black tarred ribs and overlapping planks curving down over everybody's heads like the inside of a whale. A long fire burns in a stone trench down the middle of the earth floor, and lights every face from below, orange, while the corners stay blue with cold; frost glitters on the inside
> of the door. It is deep winter and nobody is going anywhere.
> Left of the fire, close to us, **three dwarves share one bench and one enormous drinking horn**, so long that it needs all of them: the oldest, with a forked grey beard tucked into his belt, tilts it; a red-bearded one holds its tip on his shoulder like a log; and between them a broad young dwarf woman with thick black braids, no beard, waits her turn with one hand under
> the rim to catch what he spills. They have done this before. Right of the fire the keeper, a very tall human woman of sixty with a frost-bitten nose and a wolfskin over her shoulders, turns a whole salmon nailed to a plank before the flames. Behind her two human whalers in stiff sealskin sleep upright against each other. In the middle, beyond the fire, one lean pale elf
> traveller with a cropped silver head and long ears, wrapped to the chin in a borrowed blanket that is much too short and wide for him, holds his bare feet out to the coals and looks at the horn with open horror. On the last rib by the door hangs a row of wet mittens, all of different sizes.
> The one strong colour is the salmon's **raw pink**.
>
> [the dwarf line above]
>
> [the elf line above]
>
> It must not look like: a feasting hall of kings, a Viking show with shields on every wall, horned helmets, a cosy ski lodge, a stone inn with a counter and a chimney.

<!-- paint: art_source/gemini/places/tavern_west.png | attach: art_source/gemini/places/place_merchants_hall.jpeg; art_source/gemini/places/place_church_west.jpeg; art_source/gemini/peoples/winged.png | prefix: Create an image, 16:9. | note: the West's tavern: a round house, elves and the winged at home, one of them up on the beam -->
> [the tavern style above]
>
> **The inside of a great round house of the West, on an evening of rain.** There are no corners: a ring of leaning oak posts, a wall of woven hazel and clay, a cone of black thatch going up into smoke, and in the middle, under the hole where the smoke leaves and a few drops come in and hiss, a peat fire with a cauldron on a chain. The light is low, amber and smoky, and
> the rain is a grey curtain in the low doorway at the right.
> At the left an old **elf woman**, thin as a heron, with a long white plait and long ears, plays a small bronze-strung harp with her eyes shut; she is plainly in the middle of a very sad and very long song. Everybody listens in his own way. Beside her a fat human drover weeps into his cap without any shame. On the other side of the fire two **elf** brothers with copper
> hair, muddy to the thighs, one with a hound's head in his lap, move their lips to words they have known since childhood. **On the lowest crossbeam, above their heads but still in the middle band of the picture, sits one of the winged**, a walnut-brown hawk-headed man in a patched grey coat, his talons round the beam and his wings half open to dry them at the smoke, a wooden
> cup forgotten in his hand, water dripping from one wing-tip into the cup of the man below. A second one of them, a slate-grey woman with a pale throat, stands by the door shaking the rain out of her feathers, and the human girl who carries the mugs turns her shoulder against the shower. The only strong colour is the harp's **green old bronze**.
>
> [the elf line above]
>
> [the winged line above]
>
> It must not look like: a fairy court, an Irish pub with a counter, a square room, a stage with a minstrel in a feathered hat, birds.

<!-- paint: art_source/gemini/places/tavern_east.png | attach: art_source/gemini/places/place_merchants_hall.jpeg; art_source/gemini/places/place_church_east.jpeg; art_source/gemini/peoples/centaurs.png | prefix: Create an image, 16:9. | note: the East's tavern: no benches on one side, for the centaurs. Count their legs: four each -->
> [the tavern style above]
>
> **A tavern of the East, a long log house with one whole side open to a covered yard, because half of its guests are centaurs and cannot sit on a bench.** Carved posts, a log wall stuffed with moss, and at the left a white clay stove as big as a cottage, soot-stained, with a sleeping place on top of it. The floor is straw. It is a frosty morning; the light comes in flat and
> pale from the yard at the right, and warm from the stove's mouth at the left.
> In the middle runs **a table built at two heights**: low on this side, with humans on stools, and on the far side as high as a man's chin, where the centaurs stand to it. Two of them face us across it, both whole behind the board from the chest up, with their horses' backs and dark tails seen beyond: a big man with a frozen black beard and a sheepskin coat, who holds a
> steaming bowl in both hands and has shut his eyes over it, and a grey-haired woman in a red-stitched felt jacket, who has just laid down the last bone tile of a game and leans on her fists to watch the loser's face. The loser, a skinny human tax-gatherer on the low side, looks up at her, far up, his own tiles spread before him and his purse already open. Beside him a
> broad dwarf pedlar with a blond beard in two rings has turned his face away so as not to laugh. A third centaur, young and lanky, comes in from the yard at the right, whole from his ears to his four hooves, ducking under the beam with snow on his back, a small human boy already running to him with a brush and a bucket of oats. On top of the stove lies an old
> cat. The one strong colour is the **beet red** of the soup.
>
> [the centaur line above]
>
> [the dwarf line above]
>
> It must not look like: a stable with horses, riders come inside, a circus, a palace with painted walls, a samovar, fur hats on everybody.

<!-- paint: art_source/gemini/places/tavern_south.png | attach: art_source/gemini/places/place_merchants_hall.jpeg; art_source/gemini/places/place_church_south.jpeg; art_source/gemini/peoples/winged.png | prefix: Create an image, 16:9. | note: the South's tavern: a cellar in an old bath of the fallen empire -->
> [the tavern style above]
>
> **A wine cellar of the South, made in the sunken bath of a palace of the fallen empire.** Low pale vaults, cracked and patched with brick; on the floor, half under the straw and the spilt wine, an old mosaic of an octopus with some of its arms gone; along the back wall a row of clay wine jars taller than a man, sunk to their waists in the ground. It is noon and
> burning hot outside: one hard white bar of sunlight falls down the steps at the left and stops in the middle of the room, and everybody has moved out of it into the brown shade.
> The keeper, a huge bald human man with arms like hams and a gladiator's old broken nose, stands in one of the empty jars up to his ribs, scrubbing it from the inside in a wine-stained shirt, only his shoulders, arms and head above its rim, and argues over it with two guests. The guests are a small, dry, elegant old human woman in a mended yellow veil, who prods the jar with her stick, and a **dwarf**
> with a short curled black beard, stripped to his shirt by the heat, wringing out his neckcloth. In front at the right two sunburnt mercenaries play at knucklebones on the octopus's head, one human, one a freckled elf with peeling ears and a wet cloth on his brown hair. At the back, where it is coolest, one of the **winged**, a pale brown hawk-headed sailor with a gold
> ring through the skin of his wing, has gone to sleep standing, his beak sunk in his own feathers, and somebody has hung a hat on him. The one strong colour is the wine, a **purple** nearly black, in a puddle that has found the lines of the mosaic.
>
> [the dwarf line above]
>
> [the elf line above]
>
> [the winged line above]
>
> It must not look like: a marble banquet with togas and grapes, a Greek holiday tavern with blue shutters, a dungeon, a bath in use, a pool of water.

<!-- paint: art_source/gemini/places/tavern_desert.png | attach: art_source/gemini/places/place_merchants_hall.jpeg; art_source/gemini/places/place_church_desert.jpeg; art_source/gemini/peoples/centaurs.png | prefix: Create an image, 16:9. | note: the Desert's tavern: a well under a tent roof, and nobody drinks before the oldest has -->
> [the tavern style above]
>
> **The courtyard of a caravan house in the Desert at nightfall, with an old patched awning of goat hair stretched over it, and in the middle, instead of a hearth, a well.** Round its worn stone lip, on carpets rubbed down to their strings, sit the people of three caravans who do not trust each other, in one ring, since there is one well. A dozen small oil lamps stand on the
> lip; their light comes from the middle and leaves every back in darkness; behind are mud-brick arches, a sleeping camel's long neck, and one strip of deep blue sky.
> A very old, blind, dark-skinned human woman, wrapped in indigo so faded that it is nearly grey, holds the first bowl that has come up, brimming, and is taking her time; it is the custom that nobody drinks before the oldest, and everybody's eyes hang on the bowl. At her right a young caravan guard in a scale collar has half stretched out his hand and been slapped on the wrist by
> his own captain, a scarred woman with a grey braid. At her left sits a **dwarf** salt merchant with a splendid copper beard full of dust, sunburnt to the colour of brick, his tongue in the corner of his mouth, holding out a silver cup much too big for one share. Behind the ring, too large to sit in it, a dun **centaur** woman has folded her four legs and lies along the
> carpet like a dog before a fire, her chin on her crossed arms on a saddlebag, patient, a small human child asleep against her flank. Across from her a thin **elf** with a cracked, peeling nose and white hair counts the people before him in the ring with one finger. The one strong colour is the **indigo**.
>
> [the dwarf line above]
>
> [the centaur line above]
>
> [the elf line above]
>
> It must not look like: a sultan's palace, dancers, water pipes, treasure and cushions, a magic lamp, an oasis postcard.

<!-- paint: art_source/gemini/places/tavern_heartlands.png | attach: art_source/gemini/places/place_merchants_hall.jpeg; art_source/gemini/places/town_heartlands.jpeg; art_source/gemini/peoples/winged.png | prefix: Create an image, 16:9. | note: the Heartlands' tavern: all roads meet here, and it leans -->
> [the tavern style above]
>
> **A crossroads tavern of the Heartlands, so old that the whole room has sunk toward its left side.** Beams, floor and shelves all slope the same way; the tables have been sawn to stand level, each with two long legs and two short, and whatever is dropped rolls to the left, where a small fat dog lives on it. Half-timbered walls gone brown, a brick hearth at the right, one
> greenish window full of rain. Every road of the world goes past the door, and everybody who walks them has stopped.
> In the middle, around the biggest table, **a hiring is going on**: a tired mercenary captain, a human woman with a broken-toothed smile and rain still in her short brown hair, has laid three coins in a row on the level board. Three people are weighing them up: an old **dwarf** with a black beard and one ear, his axe wrapped in sacking between his knees, who does not look
> at the money but at her boots; a very young, very thin human farm boy who looks at nothing else; and an **elf** woman with a scar across her chin and dark hair tied with string, who has already put her finger on the coin she wants. By the window one of the **winged**, a slate-grey, hawk-headed woman in a carter's coat, eats boiled eggs with great care, one after another,
> while the farmer beside her, who has seen her crack them, has moved his plate a little further off. At the left, at the low end, the landlord, lean and stooped to fit his own ceiling, one shoulder grown higher than the other, catches a rolling apple without looking. The one strong colour is that **red apple**.
>
> [the dwarf line above]
>
> [the elf line above]
>
> [the winged line above]
>
> It must not look like: the picture attached for the style, a merry inn with garlands, a hall with a long bar, a stage set of heroes round a map.

## The markets

<!-- paint: art_source/gemini/places/market_north.png | attach: art_source/gemini/places/tavern.jpeg; art_source/gemini/places/town_north.jpeg | prefix: Create an image, 16:9. | note: the North's market: on the ice, a dwarf's scales -->
> [the market style above]
>
> **A winter market of the North held on the frozen fjord itself**, because it is the only flat ground there is. The counter is a sledge turned on its side; behind it the ice runs away grey and scratched to a palisade and turf roofs under a low white sky; breath smokes from every mouth. The light is cold, even and blue, with one iron pan of coals glowing on the counter.
> In the middle a **dwarf** ironmonger, a square, beardless woman of fifty with two thick auburn braids stiff with frost and a leather apron over her furs, holds up a small hand-scale level with her eyes: in one pan nails, in the other a customer's silver bracelet, cut to pieces. She does not breathe, so as not to move it. Across from her the customer, a big blond human
> fisherman with ice in his moustache, leans in and does not breathe either. At her right her son, a dwarf of twenty with his first short red beard, sits on the stock, axe-heads threaded on a rope like fish, and blows on his fingers. At the left end a human widow in a grey shawl sells stockfish, stiff as boards, and is slapping two of them together so that they ring;
> and next to her a tall **elf** trapper with white-blond hair and a wind-burnt nose lets a boy put his whole face into a white fox fur. Between the wares, in the snow on the counter, a gull stands with a fish-head and an air of having paid for it. The one strong colour is the **orange** of the coals.
>
> [the dwarf line above]
>
> [the elf line above]
>
> It must not look like: a Christmas market, snowflakes and lanterns, a Viking fair, ice skaters.

<!-- paint: art_source/gemini/places/market_west.png | attach: art_source/gemini/places/tavern.jpeg; art_source/gemini/places/town_west.jpeg; art_source/gemini/peoples/winged.png | prefix: Create an image, 16:9. | note: the West's market: in the mist, among standing stones -->
> [the market style above]
>
> **A market of the West on a moor, in mist, held inside a ring of standing stones** since before anybody can say why. The nearest fallen stone, long, flat and furred with moss, is the counter. Beyond it the other stones stand about like more customers, each paler than the last, with a thatched cone of a roof or two, and then nothing but white. The light is soft, wet and
> without shadows; everything drips.
> In the middle an **elf** herb-seller, a tall gaunt man of no age with a grey braid and long ears hung with drops, holds a sprig of something under the nose of a stout human midwife with rolled sleeves, who has shut her eyes to smell it and is not going to be cheated. His wares lie on the moss in small dark heaps, each tied with a different knot. At the right one of the
> **winged**, a cream-breasted, brown, hawk-headed man in a sleeveless leather coat, sells **eggs of wild cliff birds**, blue, speckled and pear-shaped, from a basket lined with his own down; he turns one against the light between two yellow fingers for a human child on her father's shoulders, and beak and small nose nearly touch over it. At the left a human woman with
> a weaver's bent back shakes out a plaid the colour of heather and rain, and a young elf with a black fringe has already wrapped herself in the other end of it. Behind them a shaggy small bull looks over the stone. The one strong colour is the **sky blue** of the eggs.
>
> [the elf line above]
>
> [the winged line above]
>
> It must not look like: a druids' rite, glowing runes, Stonehenge at sunrise, a fairy market, a witch.

<!-- paint: art_source/gemini/places/market_east.png | attach: art_source/gemini/places/tavern.jpeg; art_source/gemini/places/town_east.jpeg; art_source/gemini/peoples/centaurs.png | prefix: Create an image, 16:9. | note: the East's market: beside the river, centaurs behind the counter. No loose horses near them -->
> [the market style above]
>
> **A market of the East on a muddy river bank in the first thaw**, log houses with carved gables behind it, broken ice going by on brown water, crows. The counter is a raft pulled ashore. The sun is low and watery and comes from the left, and every wet thing has one bright edge.
> **Behind the counter stands a family of centaurs**, who sell what the steppe gives, and since they stand so high their wares hang at the height of their hands, from a pole across the picture: bridles, felt boots, strings of dried cheese, a row of brass bells. In the middle the grandmother, white-haired, brown and creased as a walnut, in a quilted coat with one bright patch, holds
> a horseman's bow by its tip and will not let go of it, though the buyer has the other end: a burly human warrior with a shaved head and one long lock, who laughs and has just understood that she is not joking. Beside her a chestnut-bearded centaur, her son, tests a bell at his own ear. A little centaur girl, only her head, two plaits and two hands above the board, is stealing
> the cheese for a **dwarf** traveller's laughing red-bearded face at the right; he is no taller than she is, and gives her a button for it. At the left end a human honey-seller in a hood, all patience, holds up a dripping comb, and a tall **elf** in a coat of marten skins licks his thumb. The one strong colour is the honey, **deep gold**, with the light through it.
>
> [the centaur line above]
>
> [the dwarf line above]
>
> [the elf line above]
>
> It must not look like: a horse fair, riders, painted eggs and nesting dolls, onion domes in gold.

<!-- paint: art_source/gemini/places/market_south.png | attach: art_source/gemini/places/tavern.jpeg; art_source/gemini/places/town_south.jpeg; art_source/gemini/peoples/winged.png | prefix: Create an image, 16:9. | note: the South's market: a fallen statue is the counter -->
> [the market style above]
>
> **A market of the South in the ruins of a forum, whose counter is the arm of a fallen giant statue**: pale marble, broken at the elbow, as thick as a cart, its great open hand lying palm up at the right end with lemons heaped in it. Behind are stumps of columns with washing strung between them, faded terracotta roofs, two cypresses, and a white hazy sky. The heat is heavy; an
> awning of old sailcloth throws brown shade over everybody's faces, with small spots of sun through its holes.
> In the middle a round, sweating, eloquent human oil-merchant with rings on every finger pours a thread of oil from high up on to a piece of bread, talking all the while to three people at once. One is a lean, unsmiling **dwarf** mason with a grey beard cropped short and stone dust in every crease, who pays him no heed at all and strokes the marble arm with his flat hand, as
> one strokes a good horse. One is a dark human fishwife with a basket of small silver fish on her hip, who has heard it before. And one is a straw-hatted **elf** with a sunburnt neck and a wine-jar on his shoulder, who has already opened his mouth for the bread. At the left end one of the **winged**, a tawny, hawk-headed boy, half grown, his wings still tufted with down, has
> a sardine by the tail behind the fishwife's back, and a small dog watches him with respect. The one strong colour is the **yellow** of the lemons in the marble hand.
>
> [the dwarf line above]
>
> [the elf line above]
>
> [the winged line above]
>
> It must not look like: senators in togas, a clean white temple, a holiday poster, a fruit still life.

<!-- paint: art_source/gemini/places/market_desert.png | attach: art_source/gemini/places/tavern.jpeg; art_source/gemini/places/town_desert.jpeg; art_source/gemini/peoples/centaurs.png | prefix: Create an image, 16:9. | note: the Desert's market: a lane roofed with rags, and salt -->
> [the market style above]
>
> **A covered lane of a Desert town at midday**: mud-brick walls close on both sides, the sky roofed over with rags, mats and old carpets, and through the gaps between them **blades of white sunlight standing in the dust like planks**. The counter is a row of salt slabs, grey-white and big as gravestones, laid across trestles, for salt is what the lane sells, and money here
> too.
> In the middle a human salt-seller, a slim, very dark-skinned man with a white cloth wound about his head and a calm, bored face, saws a slab in two with a wire, exactly along a line, without looking down. His buyers do that for him. One is a stout **dwarf** woman with a coiled black braid and a peeling red nose, who has laid her own knotted measuring string beside the cut.
> One is a tall human matron veiled in rust-brown up to her heavy painted eyes, who has wetted a finger, touched the slab and is tasting it. At the right a grey-dappled **centaur** caravan man, too broad for the lane, has got stuck in it between the wall and the counter with two baskets on his flanks, his arms raised out of everybody's way, his face a picture of apology, while
> a thin human boy squeezes past beneath him, a tray of flat bread on his head. At the left an old **elf** in a patched blue robe mends a sandal with tiny stitches, one long ear burnt dark by the sun, the other pale from the shade in which he always sits. The one strong colour is a heap of **saffron orange** spice at his knee, just where one blade of sun comes down.
>
> [the dwarf line above]
>
> [the centaur line above]
>
> [the elf line above]
>
> It must not look like: a bazaar of flying carpets, brass lamps and jewels, snake charmers, a sunset with domes.

<!-- paint: art_source/gemini/places/market_heartlands.png | attach: art_source/gemini/places/tavern.jpeg; art_source/gemini/places/town_heartlands.jpeg | prefix: Create an image, 16:9. | note: the Heartlands' market: autumn, a pig, and a quarrel over it -->
> [the market style above]
>
> **A market day in the Heartlands late in autumn, in the mud below a leaning town wall**, after rain and before more of it. Red and slate roofs behind, bare trees, one torn banner of plain cloth. The counter is a hay cart with its side let down. The light is grey and low, with one long yellow crack in the clouds behind the roofs.
> In the middle **two people have hold of the same live piglet**, one at each end: a big-boned human farm wife with red forearms and a cloth round her hair, and a small, furious, well-dressed human priest with mud up to his knees; both are shouting, and the piglet, between them, looks straight at us in perfect calm. The judge of it, since he was standing nearest, is a **dwarf**
> tinker with a brown beard down to his belt and a dozen pans on his back, who has raised one square finger for silence and is not getting any. Behind the cart a toothless old turnip-seller goes on arranging his turnips by size. At the right an **elf** bowyer, a woman with a long fair plait and a mended green hood, holds a bundle of unstrung staves out of the way of the
> fight, and with her other hand feeds the piglet a carrot top; at the left two young human mercenaries in patched mail have laid a bet, and one has his hand out already. The one strong colour is the **orange** of the carrots.
>
> [the dwarf line above]
>
> [the elf line above]
>
> It must not look like: a harvest festival, a clean half-timbered square full of small figures, a butcher's stall, anything cruel to the animal.
