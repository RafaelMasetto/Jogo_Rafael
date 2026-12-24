# The church, the bathhouse, the alchemist and the flasks (step 42c)

Eight pictures for windows and one sheet of icons. The church is each region's own (`Comforts.CHURCHES`), so it has six pictures, `place_church_<region>`, as unlike one another as the faiths are; no real faith and none of its signs. Until they are in, the church and the
bathhouse show the settlement's picture, the alchemist the market's, and the flasks a small drawn picture and borrowed action icons.

Cut the pictures with `tools\cut_places.ps1` into `assets/illustrations/places/` (the middle of each strip in `$Centers`, if it is not the picture's own). **The alchemist's is a shop's**: shown twice as slim as the others, so its style is the shops' of
`settlement_places_prompts.md`, written out below. The icons: `tools/cut_icon_sheet.gd`, `--grid=3x3 --size=48`; the four actions into `assets/ui/skill_icons/`, the four flasks into `assets/ui/item_icons/` (`adder_oil`, `smoke_pot`, `fire_pot`, `waking_salts`: the game shows them from there as soon as they are in); the ninth is for the church's page. Then take the pictures off the waiting list in `tests/world_test.gd`.

**Painted and in (2026-12-24)**: the six churches, the alchemist and the icons, all at the first try. The flasks are cut at 32 pixels with `--trim`, as the other items; the actions need `--bg=1c1c1c --tolerance=0.07`. *Blessed* is cut nowhere yet. The bathhouse, painted again, is in too (the same day).

<!-- paint-style: soul picture style -->
> A wide 16:9 painted illustration for a grim, low-fantasy mercenary game, in exactly the same painting style, palette and light as the attached picture of a tavern. Painted style: detailed but restrained, clear shapes, visible brushwork, a clear light side and shadow
> side, deep shadows. Dark, muted, weathered colours: soot, mud, dark timber, wet grey stone, worn iron, dull brass; deep red only for blood. Grim, bleak, weathered, crooked, lived in; nothing lush, bright, cheerful or heroic. A plain, worn medieval world, no magic, no
> glow without its flame. **Everything that matters lies in the middle band of the picture**, between a third and two thirds of its height: the game shows only a wide strip there, so the top is only rafters, vault or sky and the bottom only floor or ground. Everybody's
> head is whole and inside that band. Things have their true size against the hands and faces beside them. **It is an invented faith: no cross, no crescent, no star, no halo, no angel, no sign of any real religion anywhere.** No text, no letters, no signs with writing, no
> borders, no frames.

## The six churches

<!-- paint: art_source/gemini/places/place_church_heartlands.png | attach: art_source/gemini/places/tavern.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the Heartlands' church: a priest who writes names down. No crosses -->
> [the soul picture style above]
>
> **A small stone church of the Heartlands on a wet weekday morning, almost empty.** Squat round pillars worn shiny at the height of a shoulder, a floor of gravestones hollowed by feet, one narrow window at the left whose grey light falls across the middle. In the
> centre, behind a slanted reading desk, sits the priest: a heavy, tired man of fifty with a shaved head and a three days' beard, in a patched undyed wool robe, both thumbs and his lower lip black with ink; he looks up from an enormous open book of names, the quill still on
> the page, at a mercenary who stands before him, seen from the side: a scarred young woman in a dented breastplate, her helmet held against her stomach with both hands like a bowl, who has just said a name and cannot say the next. Behind her, on a bench, two more of
> her company wait with their eyes on the floor, one with an arm in a sling. Along the wall at the right, on an iron rail bent by its load, burn thirty candle ends of every height, and an old sexton, bent double, scrapes the fallen wax back into a pan to be used again. On
> the wall behind the priest, instead of any holy image, hang hundreds of small tin spoons, one for each of the dead of the parish, a few still bright. The only warm light is the candles'; the only pure colour a dark red ribbon marking the page.
> It must **not** look like: a cathedral, a Christian altar, a wedding, a throne room, a library; no cross, no saint, no stained glass, no choir, no praying hands.

<!-- paint: art_source/gemini/places/place_church_north.png | attach: art_source/gemini/places/tavern.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the North's stave hall: smoke and juniper -->
> [the soul picture style above]
>
> **Inside a stave hall of the North, in winter, at noon and nearly dark.** Tall black tarred posts stand close as a wood, each carved from knee to rafters with one endless interlaced beast biting its own tail; between them drifts blue smoke, cut by three thin blades of
> snow light from slits high at the right. In the centre, over a long stone hearth, the keeper throws a fistful of juniper on the fire: a huge old woman, broad as a door, grey plaits to her belt, a cloak of whole ravens' wings over a leather apron, one eye white; she does
> not look at the flames but up, at how the smoke leans, her mouth already making up its mind. Sparks lie on her sleeve and she lets them. At the left stand four mercenaries in snow-wet furs, their weapons stacked behind them against a post, holding out their open
> palms over the hearth to be smoked, faces lit from below: a bearded giant with his eyes squeezed shut like a child, a lean man who peeks, an elf woman unmoved, a boy whose teeth chatter. At the right, on a shelf cut in the timber, sit nine horse skulls with
> fresh rowan berries in their eye sockets, and a brown goat nobody has invited eats the straw from the floor. Everything is black, blue-grey and ember orange; the berries are the only red.
> It must **not** look like: a feasting hall, a throne, a longship, a witch's kitchen with a cauldron; no horned helmets, no runes, no hammer signs, no human sacrifice.

<!-- paint: art_source/gemini/places/place_church_west.png | attach: art_source/gemini/places/tavern.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the West's stone circle: open moor, thin rain -->
> [the soul picture style above]
>
> **A ring of standing stones on a western moor, in thin rain, just before evening.** Nine leaning stones of grey-green granite, none much taller than a tall man, furred with moss on their north sides, stand in tussocky grass bent flat by wind; the sky is one low lid
> of wet wool with a single yellow crack along the horizon at the left. In the middle, her ear pressed flat to the most crooked stone and one hand raised for silence, stands the one who keeps them: a tiny woman of ninety, barefoot in the wet, in a hooded cloak of plaited
> rushes that sheds the rain like a haystack, her cheek as creased as the lichen it leans on. Four mercenaries have stopped in a half ring round her at the right with their hats and helmets off and rain running down their necks: a big spearman holding his breath, a
> dwarf with his own ear hopefully against the next stone, a woman counting the company's coins behind her back, a youth looking uneasily at the ninth stone, on whose top sits a wet hooded crow looking at him. At the foot of each stone lies what people leave: a shoe, a
> bowl of oats, a child's wooden horse, an arrowhead, a lock of hair in wool. Colours of slate, moss, peat and rain, and one strip of yellow light on the old woman's lifted hand.
> It must **not** look like: Stonehenge with lintels, a ruin with arches, a graveyard, druids in white, a sunset postcard, glowing carvings.

<!-- paint: art_source/gemini/places/place_church_east.png | attach: art_source/gemini/places/tavern.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the East's sky shrine: ribbons in a great wind -->
> [the soul picture style above]
>
> **A sky shrine on a bald hilltop of the eastern steppe, in a tearing wind.** A cairn of white river pebbles as high as a man's chest, heaped round the foot of a leaning mast of silvered larch; from the mast fly hundreds of narrow cloth ribbons, all torn straight out to the
> right by the wind, faded blue, bone, ochre and one new one of strong **red**; behind them an enormous pale sky with racing torn clouds, and far below the brown grass running in waves to the edge of the world. At the left of the cairn sits its keeper on his heels: a thin,
> weather-black man of no age in a quilted coat stiff with grease, a fox-fur cap with the tail whipping behind him, eyes shut to slits, two fingers in his mouth, whistling to the wind. At the right five mercenaries climb the last steps in file, leaning so far
> into the gust that they look like falling men, each with one white pebble held in the fist against the chest; the first, a stout woman with a broken nose, has just reached out and is setting hers down with great care on the very top, her cloak standing out behind her
> like a flag. Beside the cairn a shaggy pony with a plaited mane has turned its back on all of it.
> It must **not** look like: a scarecrow, a gallows, a maypole feast, a mountain monastery, a circus; no prayer flags with writing, no pagoda, no bright rainbow colours.

<!-- paint: art_source/gemini/places/place_church_south.png | attach: art_source/gemini/places/tavern.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the South's temple: washing hands. Not marble-white and grand -->
> [the soul picture style above]
>
> **The porch of a small old temple in the South, in the hard slanting light of late afternoon.** Four stout columns, once painted, now bare and yellow as old teeth, one of them mended with iron hoops and another replaced by a ship's mast; between them deep shade, and
> beyond, through the open cella door, one bronze lamp burning before an empty chair with a folded cloak on its seat: nobody sits there, and nobody ever has. In the middle, on the top step, stands a wide shallow basin of green bronze on three goat's feet; over it the
> priestess holds a mercenary's great hairy hands in her own and scrubs them, hard, with a brush: a brown, square, bare-armed woman of forty with cropped grey hair and a priest's saffron band across her brow, sleeves of her unbleached dress knotted behind her neck, frowning at a stain
> that will not come out; he, a bull-necked veteran twice her size with an ear missing, looks over her head and lets her, like a boy. The water in the bowl is rust brown. Behind him at the left the rest wait on the steps: one already looking at his clean hands, front
> and back, as if they were somebody else's; one hiding hers. At the right a row of grey doves sits along a fallen capital, and a temple cat beneath them has given up hope.
> It must **not** look like: the Parthenon, a white marble palace, a bath, a surgeon's, a baptism; no gods' statues, no laurel wreaths, no togas, no columns in perfect repair.

<!-- paint: art_source/gemini/places/place_church_desert.png | attach: art_source/gemini/places/tavern.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the Desert's house of lamps: hundreds of small flames in the dark -->
> [the soul picture style above]
>
> **The house of lamps in a desert town, at midday outside, and always night within.** A low windowless vault of mud brick, black with two hundred years of lamp smoke; from floor to springing, in rows of little niches like the cells of a honeycomb, burn hundreds of clay
> lamps no bigger than a cupped hand, each with one small steady flame, receding into the dark on both sides: the whole band across the picture glimmers like a town seen from a hill. In the middle, on a short ladder, the lamp keeper leans out to fill one: a very tall
> black-skinned man in a robe the colour of dust, a strip of blue cloth round his head, a long-beaked brass oil can held at arm's length, pouring a thread of oil without looking, because he is listening to the mercenary below him. She stands at the ladder's foot seen from
> the side, a lean woman burnt red by the sun, sand still in the folds of her scale coat, shielding with her palm the lamp she has just lit, her face lit gold from beneath, telling him for whom. At the right, by the thick low door where one white blade of noon cuts
> in over the threshold, two of her fellows squat with their backs to the wall, grateful for the cool, one asleep. One niche in the front row, at the height of her eyes, holds a lamp that has gone out, with a fresh garlic flower laid beside it.
> It must **not** look like: a mosque, a treasure cave, a genie's lamp, a bazaar; no arabesques with writing, no domes with patterns, no floating lights, no incense clouds.

## The bathhouse

**The first try** (`places/first/place_bathhouse.jpeg`, 2026-12-24) is right in everything but one: the owner wants **men and women in different areas**. So it is attached, for its room and its people, and painted again with a wall between the two sides.

<!-- paint: art_source/gemini/places/place_bathhouse.png | attach: art_source/gemini/places/first/place_bathhouse.jpeg; art_source/gemini/places/tavern.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the bathhouse AGAIN: a wall down the middle, men on the left of it, women on the right. Covered to the collarbones -->
> [the soul picture style above]
>
> The first attached picture is this very bathhouse as it was painted before: **keep its sweating brick vault, its furnace, its oaken tubs, its light, its steam and its people's faces**. One thing about it was wrong: men and women sat in one room. **Now the house has two rooms, one for men and one for women, with a
> wall between them**, and we see both at once.
>
> **How the picture is built, first of all.** We look straight along **a thick brick wall that stands in the middle of the picture, from the floor up to the vault, and runs away from us to the back of the house**. Its near end faces us like a pillar, as wide as a man's shoulders, built round an oaken post, and stands a little right of the
> centre: it cuts the picture in two, **three fifths on the left, the men's room, and two fifths on the right, the women's room**. There is no door, window or gap in it, nobody on one side can see anybody on the other, and only we, who stand before its end, see both. A heavy curtain of undyed wool, drawn aside and tied back, hangs at the
> front of the women's room.
>
> **The men's room, on the left**, orange with firelight: at the far left the open mouth of the furnace, where the bald stoker with arms like roots feeds in a split log. Three oaken tubs hooped with iron, a linen cloth over the rim of each, and **only men in them, in milky water up to the collarbones**, heads, shoulders and forearms seen: the
> grizzled captain, eyes closed, a wet cloth on his skull and a pipe upside down in his mouth; the dwarf whose beard floats before him like a raft, his cup standing on it; the two brothers in one tub, back to back, quarrelling. Between them and the wall, a fourth, small tub with the very young recruit who has kept his helmet on. On pegs in
> the back hangs the company's armor, scrubbed and dripping, with a boy in shirt and breeches asleep under it on a bench, a brush in his hand.
>
> **The women's room, on the right**, dimmer and warmer, by a lantern on an iron hook: two oaken tubs, and **only women in them, in the same milky water up to the collarbones**: in the nearer one the elf, only her sharp face and wet black hair above the water, regarding with horror the brown tide that spreads from her own hair after a whole
> autumn's march; in the farther one a broad, scarred mercenary woman of fifty with cropped grey hair and a broken nose, her head laid back on the rim, asleep with her mouth open. Between the two tubs stumps the bath-wife, a wide, red-armed woman of sixty in a soaked apron and a kerchief, two steaming buckets on a yoke, laughing out loud at
> the elf. Women's mail and boots lie on a stool.
>
> All heads, on both sides of the wall, are in the middle band of the picture. Warm brick red, wet wood, furnace orange, grey steam that leaves every face clear.
> It must **not** look like: one shared room, a woman among the men or a man among the women, a low fence or a screen one can look over, a door standing open between the two rooms; a Roman palace, an orgy, a brothel, a torture chamber, a kitchen with people in pots; nobody naked below the collarbones, nobody standing in a tub, nobody peeping;
> no marble, no petals, no steam over the faces.

## The alchemist (a shop: a very slim strip)

<!-- paint: art_source/gemini/places/place_alchemist.png | attach: art_source/gemini/places/tavern.jpeg; art_source/gemini/places/place_weaponsmith.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the alchemist's shop; shown as a very slim strip across the middle -->
> [the soul picture style above]
>
> **We stand close, at the counter**: people are seen from the chest up and are large. **The game shows only a very slim strip across the middle**, about a quarter of the picture's height: every face, every hand and every thing that tells the trade lies side by side **between
> three eighths and five eighths of the height**; above that there is only dim wall and hanging shapes, below it only the counter's front and shadow. Everybody stands on the floor **behind** the counter or before it, never on it.
>
> **An alchemist's shop in a cellar, by the light of one spirit flame.** Told from left to right: a rack of small stoppered bottles on the wall, each wrapped in straw, one of them of strong **poison green**; then the alchemist himself, a long, narrow, dark-skinned man of
> fifty in a leather hood pushed back from a high forehead, no eyebrows, both cheeks freckled with tiny old burns, thick round lenses of ground crystal held before his eyes by a leather strap; at arm's length, between finger and thumb of a hand that has only three
> fingers, he lowers a single drop from a glass rod toward a shallow clay dish, his lips pushed out with care. In the middle, on the counter, side by side and in true size: a squat clay pot with a wick, a flat green bottle with a rag round its neck, a cow's horn with a red wax
> lid, a pair of brass scales with three yellow glands in one pan. At the right his customers: a broad mercenary woman with a shaved head who has leaned in to see better, and behind her, holding her back by the belt, a small worried man with bandaged hands who has seen this
> before. Behind them, at the end of the strip, a black goose asleep on a barrel. The spirit flame is small and blue at its root and lights the faces from below; everything else is soot brown and copper.
> It must **not** look like: a wizard's tower, a mad scientist's laboratory, a modern chemistry set, a potion shop with glowing coloured liquids; no skulls, no crystal ball, no pointed hat, no stuffed crocodile, no spectacles with wire arms.

## The flasks and what they do (3x3 icons)

<!-- paint-style: flask icon style -->
> A sheet of 9 icons for a grim, low-fantasy mercenary game, arranged as an exact grid of 3 columns and 3 rows of equal square cells separated by thin near-black lines. Each cell holds one thing or one small scene, centred, with a clear margin all round so nothing touches the
> cell's edge but an arm that comes in from it, on a plain, flat, very dark charcoal background. **Painted** style, as in the attached sheets (never pixel art): bold, simple silhouettes that read at a very small size (48 pixels), a dark outline around each thing,
> detailed but restrained shading, a clear light side and shadow side, lit by warm firelight from the upper left. The base colours are weathered: worn iron, dark leather, dull brass, aged wood, bone and soot; on top of that **each icon has one strong, saturated accent
> colour of its own**, named in its cell. Grim, weathered, true to life; every vessel is made by a medieval hand, of clay, horn, leather and thick uneven glass. No text, no letters, no labels, no numbers, no frames inside the cells, no magical glow, no drawn rays, rings or
> stars. Smoke and fire stay well inside their cell. An arm comes in from the cell's edge, where its body is.

<!-- paint: art_source/gemini/flask_icons/sheet_a.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/supply_icons/sheet_b.jpeg | prefix: Create a large, high-resolution image, square 1:1, in exactly the same painted style as the attached sheets. | grid: 3x3 | note: the four flasks, then what each does, then the blessing -->
> [the flask icon style above]
>
> The attached sheets are the **style** alone: copy nothing from them. The 9 icons, left to right, top to bottom:
>
> 1. **Adder oil** (accent: poison green). A flat, wide-shouldered flask of thick bubbled glass, no longer than a hand, half full of thin **green** oil, its neck wound round and round with a stained rag that hangs down on one side; a dead adder's shed skin is tied about it as a
>    string. It stands a little crooked. It must not look like: a round potion bottle, a perfume bottle, a wine bottle.
> 2. **Smoke pot** (accent: ash blue-grey). A fist-sized ball of rough grey-brown clay, tied crosswise with tarred cord, its mouth stopped with a plug of wool from which one thick lazy curl of **blue-grey** smoke already leans to the right. It must not look like: a teapot, a
>    lantern, a bomb with a burning fuse.
> 3. **Fire pot** (accent: flame orange). A slim, thin-walled red clay jar with two small ears, a leather sling tied to them to swing it by; out of its waxed neck a short twist of cloth burns with one clear **orange** flame, and a black drop has run down its side and is drying.
>    Taller than the smoke pot, and of quite another shape.
> 4. **Waking salts** (accent: ice white). The tip of a black cow's horn, no longer than a finger, its wide end closed by a lid of red wax that is broken in half; out of it have spilled a few sharp **white** crystals onto a scrap of dark leather. It must not look like: a drinking
>    horn, a war horn, a bag of sugar.
> 5. **Oil the blade** (accent: poison green). Close: a sword's blade lies slantwise across the whole cell from lower left to upper right; a gloved hand, come in from the lower right corner, draws a rag along it, and behind the rag the steel shines wet and **green**, one drop
>    hanging from the edge. The bare half before the rag is dull grey.
> 6. **Throw the smoke pot** (accent: pearl grey). From the side, low: a clay ball bursting on the ground into shards, and out of it a rolling bank of thick **pearl-grey** smoke in which stand, seen only to the knee, two pairs of boots that do not know which way to go.
> 7. **Throw the fire pot** (accent: furnace orange). An arm in a leather sleeve comes in from the left edge, just let go, fingers open; the red clay jar turns in the air in the middle, its burning rag streaming; at the right, below, a round shield on the ground with its rim already
>    alight in **orange**, its owner's hand gone from the strap.
> 8. **Break the salts** (accent: startled white). Very close, from the side: a man's battered face with a broken nose, thrown back, both eyes flung wide open so that the **whites** show all round, nostrils spread, his helmet pushed crooked; under his nose a thumb and two fingers,
>    come in from the right edge, pinch the small broken horn. Funny, and true.
> 9. **Blessed** (accent: candle gold). Two rough, scarred hands cupped together, come in from the bottom edge, and in them, as if it were water, a little pool of melted wax with one small steady **gold** flame standing in it; the light shows every crack in the palms. It must
>    not look like: praying hands, a halo, a magic spell, a candle on a table.
