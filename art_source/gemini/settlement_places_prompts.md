# What a settlement has: Gemini prompts (step 42a)

The tiles of a settlement's front page (`docs/facilities.md`, `scripts/ui/town_pages.gd`): an icon for each place one can go to, seen at 40 pixels on a dark red button beside its name; and a
wide picture at the top of each place's own page. The owner paints them by hand from the paint queue; Claude cuts the icons into `assets/ui/facility_icons/<id>.png` and the pictures into
`assets/illustrations/places/place_<id>.jpg`. Until then the tiles borrow the supplies' icons and the pages show the settlement.

| What | Which |
|---|---|
| Icon sheet A (3x3) | tavern, inn, market / smith, surgeon, weaponsmith / armourer, leatherworker, bowyer |
| Icon sheet B (4x3) | church, bathhouse, alchemist, training_ground / kennel, stables, trophy_house, merchants_hall / goldsmith, fighting_pit, quartermaster, contract board (spare) |
| Pictures, now | the inn, the smith, the surgeon (**painted and in**, 2026-12-23, with icon sheet A); the four arms shops (42b, at the end of this file). The other places' come with the step that builds each |

If a grid comes out uneven: *"Redo it as an exact grid of equal square cells filling the whole picture, every icon centred in its own cell and not touching the edges."* One icon wrong: ask for that
cell again by its number.

## The icons' style

<!-- paint-style: places icon style -->
> A sheet of icons for a grim, low-fantasy mercenary game, arranged as an exact grid of equal square cells that fills the whole picture, the cells separated by thin near-black lines. Each cell holds one
> thing, or one small group of things that belong together, centred, with a margin all round, standing or lying on a small dark patch of ground in the middle of a plain, very dark charcoal background that is
> seen all round it. Each icon stands for a trade: it is the one thing a traveller would see at that door and know at once what is sold or done there. Painted style: bold, simple silhouettes that read at 40
> pixels, a dark outline round each object, detailed but restrained shading, a clear light side and shadow side, lit by warm firelight from the upper left. The base colours are weathered: worn iron, dark
> leather, dull brass, aged wood, coarse cloth, bone and soot; **on top of that each icon has one strong colour of its own**, named in its cell, bold and saturated, so that no two cells are alike in colour or
> in outline. Everything looks used for years by many hands: dents, stains, frayed cord, burnt edges. Nothing floats, nothing hangs in the air without what holds it, no pale ground, cloth, smoke or water
> reaches a cell's edge; light and heat are shown by what they do to things, never by drawn rays, stars, rings or halos. No people, no hands, no faces but those said in a cell, no text, no letters, no numbers, no
> signs with writing, no frames inside the cells, no magic glow.

## Icon sheet A: the usual places and the arms (3x3)

<!-- paint: art_source/gemini/settlement_places/icons_a.png | attach: art_source/gemini/supply_icons/sheet_b.jpeg; art_source/gemini/goods_icons/sheet_a.jpeg | prefix: Create an image, square 1:1, in exactly the same painted style as the attached sheets. | grid: 3x3 -->
> [the places icon style above]
>
> An exact 3x3 grid. The 9 icons, left to right, top to bottom:
>
> 1. **The tavern** (colour: deep amber ale). A squat wooden tankard, wide at the foot and narrow at the lip, its staves bound with two blackened iron hoops, one of them slipped a little; it brims with dark
>    amber ale whose dirty cream head has run over the lip and down one side, soaking the wood dark. It stands in its own spilled puddle, no wider than the tankard, with three bone dice beside its foot, their
>    pips plain dots. The amber is the brightest thing in the cell. It must **not** look like: a glass or metal beer stein with a lid, a barrel, a bucket, a tidy pub sign.
> 2. **The inn** (colour: faded indigo blue). A narrow straw pallet bed seen three-quarters from its foot, low on four rough pegs, a thick patched blanket of faded indigo wool turned back at one corner to show the
>    grey straw-stuffed sack beneath, the hollow of the last sleeper still pressed in it; on the floor by its foot a pair of muddy boots stand side by side with their tops folded over. It must **not** look like:
>    a coffin, a stretcher, a rich bed with posts or curtains, a sick-bed with bandages.
> 3. **The market** (colour: madder red stripes). A small market stall seen a little from the side: a trestle board under a sagging awning of coarse cloth striped madder red and dirty cream, held by two crooked
>    poles that stand on the ground; on the board a brass balance scale with one pan down, two cabbages and a coil of rope; a wicker basket leans on the trestle's leg. The striped awning is the biggest shape in the
>    cell. It must **not** look like: a tent, a cart, a fairground booth, a stage; nobody behind it.
> 4. **The smith** (colour: orange-hot iron). A heavy black anvil, horn to the left, spiked down on a section of split oak trunk bound with an iron strap; across its face lies a bent sword blade, dull grey at both
>    ends and glowing orange only in its middle third where it is being straightened, the orange catching the anvil's edge and nothing else; a short-handled hammer rests head down against the trunk. It must **not**
>    look like: the company's tools (a lone hammer), a gravestone, a weapon for sale; no sparks, no flames, no smoke.
> 5. **The surgeon** (colour: linen white marked with fresh red). A shallow pewter bowl holding a bone-handled saw with small teeth and a pair of long iron tongs, laid crosswise over its rim, a strip of white linen
>    wound loosely round the saw's handle and trailing into the bowl, its end soaked bright red; the bowl stands on a folded leather apron. It must **not** look like: the company's rolled bandages, a kitchen bowl with
>    cutlery, a torturer's bench; no skull, no cross, no severed part.
> 6. **The weaponsmith** (colour: cold blue-grey steel with one strip of scarlet). Three finished blades standing upright side by side in a low notched rack of dark oak: in the middle a broad straight sword, point
>    down, a ribbon of scarlet cloth tied round its grip; to its left a bearded axe; to its right a flanged mace; all three clean, oiled, sharply lit down one edge. The rack stands on the ground on two feet. It must
>    **not** look like: crossed swords, a coat of arms, a fan or star of weapons, a heap of loot.
> 7. **The armourer** (colour: burnished steel with a warm brass edge). A knight's breastplate on a stout wooden stand, the kind of stand that is a post with a crossbar and four feet, seen three-quarters from the front;
>    the plate is hammered bright, edged in dull brass, a row of rivets down each side and one shallow dent not yet beaten out; a closed helmet with a narrow eye-slit sits on top of the post, its slit showing the
>    dark wood of the post inside, not black. It must **not** look like: a man in armour, a ghost, a headless body, a trophy on a wall.
> 8. **The leatherworker** (colour: rich tan orange). A whole hide stretched flat and tight in a square frame of lashed poles that leans back on its own prop, laced all round with cord, the leather a deep tan orange,
>    darker at the edges, with a half-moon scraping knife stuck through the cord at one corner; a wooden pattern for a glove lies against the frame's foot. It must **not** look like: a pelt with fur, an animal with a
>    head and paws, a painting on an easel, a drum, a map.
> 9. **The bowyer** (colour: fresh yew yellow and moss green). An unstrung longbow stave, half finished, clamped by its middle in a low wooden shaving-horse, one half of it still rough with bark, the other shaved
>    smooth and pale yellow with yew's cream-and-orange stripe; curled shavings heaped beneath; three arrows with moss-green feathers stand in the heap, points down. It must **not** look like: a strung bow ready to
>    shoot, a quiver, a fishing rod, a loom.

## Icon sheet B: the rest (4x3)

<!-- paint: art_source/gemini/settlement_places/icons_b.png | attach: art_source/gemini/settlement_places/icons_a.png; art_source/gemini/supply_icons/sheet_b.jpeg | prefix: Create an image, landscape 4:3, in exactly the same painted style as the attached sheets. | grid: 4x3 -->
> [the places icon style above]
>
> An exact grid of 4 columns and 3 rows of equal square cells. The 12 icons, left to right, top to bottom:
>
> 1. **The church** (colour: candle-wax cream and soot-dark red). A cluster of seven votive candles of different heights, guttered and run together into one mass of cream wax on a flat stone slab, four of them burnt
>    down to stubs and three still lit with small steady flames; at their foot a clay dish of ashes and a folded square of dark red cloth. It must **not** look like: a birthday cake, a chandelier, a cross or any
>    other emblem of a real faith; no glow round the flames beyond the lit wax itself.
> 2. **The bathhouse** (colour: verdigris green copper). A deep round tub of dark staves lined with a rim of green-stained copper, full to a hand below the edge with cloudy water; a rough linen towel hangs over the
>    rim, one end in the water, and a long-handled wooden ladle stands in the tub; two or three small curls of steam lie close over the water only. It must **not** look like: a cauldron with a fire under it, a well, a
>    barrel of drink, a cooking pot.
> 3. **The alchemist** (colour: sulphur yellow). A long-necked glass retort of thick greenish glass with bubbles in it, its belly a third full of bright sulphur-yellow liquid, resting in an iron ring on three legs
>    over a small dish of dead coals; its beak drips into a squat clay jar sealed with wax. The yellow is only inside the glass. It must **not** look like: a round potion bottle with a cork, a wine flask, a lamp,
>    anything that shines by itself.
> 4. **The training ground** (colour: straw gold and chalk white). A quintain: a straw-stuffed sack of a man's height tied to a stout post set in the ground, no head and no face, only a sack, a battered round
>    shield nailed across its chest with a splash of chalk white in the middle and many cuts all round it; straw bursts from a slash in its side; a wooden practice sword lies broken at its foot. It must **not** look
>    like: a scarecrow with a hat, a hanged man, a real person, a crucifix.
> 5. **The kennel** (colour: strong rust red). The head and shoulders of a heavy war dog seen from the front and a little to one side, cut off below by the cell's dark patch of ground as it lies with its forelegs
>    before it: a broad blunt muzzle scarred white across the nose, small torn ears, short rust-red coat, amber eyes looking straight at us, round its neck a wide leather collar with short iron spikes and a ring from
>    which a length of chain runs to the ground. It must **not** look like: a wolf, a husky, a hunting hound with long ears, a snarling monster, a pet.
> 6. **The stables** (colour: warm chestnut). A horse's head and neck looking out over the lower half of a split stable door of grey planks, its body hidden in the dark behind it: a plain chestnut draught horse with a
>    white blaze, shaggy forelock, a rope halter; a full net of hay hangs from an iron hook on the door's own post. It must **not** look like: a knight's charger with armour, a statue, a chess piece, a severed head on a
>    board.
> 7. **The trophy house** (colour: bone white on bottle green). A monster's skull as wide as a man's two hands, long-jawed and heavy with four great fangs, fixed by its back to a shield-shaped board covered in bottle
>    green cloth that stands propped on the ground against a crate; before it a glass jar with one large yellow eye in cloudy spirit. It must **not** look like: a human skull, a dragon, a stag with antlers, a wolf's head
>    with its fur.
> 8. **The merchants' hall** (colour: royal purple). An open iron-bound strongbox, its lid back on its own hinges, holding a fat ledger with a purple leather cover shut with a strap and, beside it, a tidy stack of
>    square silver ingots; over the edge of the box hangs one end of a bolt of purple silk. It must **not** look like: a pirate's chest heaped with coins, a treasure, a bookshelf; no writing on the ledger.
> 9. **The goldsmith** (colour: bright clean gold). A jeweller's small three-legged workbench with a leather apron slung under it to catch the filings; clamped on it a wide gold ring set with one square garnet, much
>    larger than the tools beside it: a tiny hammer and a pair of round-nosed pliers. The ring's gold is the brightest thing in the cell. It must **not** look like: a crown, a heap of coins, the smith's anvil.
> 10. **The fighting pit** (colour: raw blood red on pale sand). A round pit seen from above at a slant: a ring of rough sharpened palings round a small floor of pale trampled sand, no wider than two thirds of the cell,
>    the dark ground seen all round it outside; on the sand two pairs of leather hand-wraps lie thrown down, and a dark red stain between them; one paling is broken inwards. It must **not** look like: a crown, a well, a
>    stone arena, a campfire ring.
> 11. **The castle's quartermaster** (colour: slate blue). A tall stack of folded slate-blue soldiers' cloaks on a plain bench, tied in tens with cord, a bundle of six spears leaning on the bench's end, heads up, and a
>    ring of big iron keys on the topmost cloak. It must **not** look like: the market's stall, a bed, a bookshelf, a coat of arms.
> 12. **The contract board** (colour: parchment buff with red wax). A weathered plank board on two posts driven into the ground, four sheets of parchment nailed to it at different slants, one half torn away, each with a
>    blob of red sealing wax at its foot and only a few faint grey strokes where writing would be, too coarse to be letters; a dagger pins the largest. It must **not** look like: a signpost with an arrow, a door, a
>    painting; no readable marks.

## The pictures' style

<!-- paint-style: places picture style -->
> A wide 16:9 painted illustration for a grim, low-fantasy mercenary game, in exactly the same painting style, palette and light as the attached picture of a tavern. Painted style: detailed but restrained, clear
> shapes, visible brushwork, a clear light side and shadow side, deep shadows. Dark, muted, weathered colours: soot, mud, dark timber, wet grey stone, worn iron, dull brass; deep red only for blood. Grim, bleak,
> weathered, crooked, sagging, lived in; nothing lush, bright, cheerful or heroic. A plain, worn medieval world, no magic. **Everything that matters lies in the middle band of the picture**, between a third and two
> thirds of its height: the game shows only a wide strip there, so the top is only rafters or ceiling and the bottom only floor. Everybody's head is whole and inside that band. Things have their true size against the
> hands and faces beside them. No text, no letters, no signs with writing, no borders, no frames.

## The inn

<!-- paint: art_source/gemini/places/place_inn.png | attach: art_source/gemini/places/tavern.jpeg | prefix: Create an image, 16:9. -->
> [the places picture style above]
>
> **The common sleeping room of a poor inn, late at night, under a low roof.** We stand just inside the door and look down the length of a long attic room whose beams come down so low at the sides that a man must stoop. Down
> each side runs a row of straw pallets on the boards, close as teeth. In the middle of the picture, on the nearest pallet to the right, a big broad-shouldered mercenary with a grey-shot red beard and a freshly bandaged forearm
> sits on the edge of his bed pulling off one boot with both hands, jaw set, his mail shirt already in a heap beside him; his other foot, bare and blistered, is flat on the cold floor. Across from him to the left, two others
> of the company are asleep already under one patched indigo blanket, back to back, one with her mouth open, her hand still closed round the hilt of the dagger under her cheek. Between the rows comes the innkeeper, the one we look at
> last and remember: a tiny, very old woman, bent almost double, in three shawls and a nightcap tied under her chin, carrying a steaming copper warming-pan by its long handle in one hand and shielding a tallow candle with the
> other, so that the light falls upward on her deep-lined, shrewd, not unkind face and on the undersides of the beams. Farther back, dim humps of other sleepers, a cloak hung to dry on a rope, a small shuttered window with
> snow-blue light in its cracks. The candle is the only warm light: orange on the woman, the red beard and the nearest straw, everything else sinking into brown and cold blue. The smell of wet wool and feet should be nearly visible.
> It must **not** look like: the tavern (no tables, no ale, no crowd, no fireplace), a hospital, a prison, a cosy bedroom with a made bed; nobody young and pretty, nobody smiling at us.

## The smith

<!-- paint: art_source/gemini/places/place_smith.png | attach: art_source/gemini/places/tavern.jpeg | prefix: Create an image, 16:9. -->
> [the places picture style above]
>
> **A town smith's open-fronted forge on a wet grey afternoon, seen from the muddy street.** The shop is a deep, low-roofed shed, black with a hundred years of soot, open along its whole front; rain drips from the thatch in a line
> across the top of the picture. In the middle stands the smith, seen from the front from the thighs up: a woman of fifty, short and as wide as a door, bare brown forearms ridged with old burn scars, iron-grey hair cropped close
> and singed at one temple, a split leather apron to the shins, one eye narrowed. She is not hammering. She holds a company shield up in front of her at arm's length to the daylight, a round one split from the rim almost to the boss,
> and squints at us through the crack, plainly working out what to charge. On the anvil beside her lies a helmet with a deep dent, waiting; along the trestle to the left, in a row, the rest of the job: a bent sword, a mail shirt
> spread flat with a hole torn in its belly, three broken spearheads. At the right, deep in the shed, a lanky boy of twelve with a rag round his head hangs his whole weight from the pole of a huge patched leather bellows, both feet off the
> floor; the forge's fire beyond him is a low bed of orange coals that lights his grin, the underside of the hood and one side of the smith's face, while cold daylight lights the other. Horseshoes, tongs and scythe blades hang
> thick from the beams. In front, on the wet ground, a mongrel lies asleep in the only dry patch, exactly the shape of the roof's edge.
> It must **not** look like: a heroic blacksmith striking sparks, a muscular man with a big hammer raised, an armourer's shop with finished suits, a dwarf's hall; no shower of sparks, no weapons for sale on display.

## The surgeon

<!-- paint: art_source/gemini/places/place_surgeon.png | attach: art_source/gemini/places/tavern.jpeg | prefix: Create an image, 16:9. -->
> [the places picture style above]
>
> **A barber-surgeon's back room above a street, by the hard white light of one north window.** A narrow whitewashed room gone yellow, its floorboards scrubbed pale and stained again in the middle. In the centre a wounded mercenary, a
> thick-necked man of thirty stripped to the waist, sits astride a turned-round chair with his arms folded on its back and his chin on his arms, teeth clenched on a folded leather strap, eyes wide open and fixed on nothing, sweat on
> his forehead. Behind him, seen whole to the hips and lit full from the left by the window, the surgeon leans in to sew a long cut across his shoulder blade: a tall, stooped, very thin man of sixty with a bald freckled head, brass-rimmed
> spectacles tied on with thread and long, clean, unhurried fingers; his sleeves are pinned above the elbow and his linen apron is brown with old washing and red in one new place; he holds a curved needle up, drawing the thread
> tight, with the mild interest of somebody mending a glove. At the right his daughter, a sturdy girl of fifteen with a wooden peg where her left foot was, steadies the lamp nobody needs and looks not at the wound but at the patient's
> face, as she was taught. On the table beside them, in true size, laid out on a cloth in exact order: a bone saw, three knives, tongs, a coil of gut in a dish, a jug, a bowl with a little red water. On the shelf behind, a row of clay
> jars with cloth lids, and at its end, dusted and quite forgotten, a stuffed heron. The light is cold and clean and shows everything; the only warm colour in the room is the blood and the man's flushed neck.
> It must **not** look like: a torture chamber, a butcher's shop, a madman's laboratory, a field tent; no severed limbs, no skeletons, no grinning, no plague mask, no gore beyond the one cut.

# The arms shops (step 42b): four pictures

The windows of the weaponsmith, the armourer, the leatherworker and the bowyer. **They show a slimmer strip than the other places** (six times as wide as it is high, against three and a half), so these four are painted **from close by**: the shopkeeper from the
chest up, large, and the goods at the height of their hands and face. Until they are in, the shops show the market's picture. Cut as the others, by `tools\cut_places.ps1`, into `assets/illustrations/places/place_<id>.jpg`.

<!-- paint-style: shop picture style -->
> A wide 16:9 painted illustration for a grim, low-fantasy mercenary game, in exactly the same painting style, palette and light as the first attached picture. Painted style: detailed but restrained, clear shapes, a dark outline round people and things,
> visible brushwork, a clear light side and shadow side, deep shadows. Dark, muted, weathered colours: soot, mud, dark timber, wet grey stone, worn iron, dull brass; deep red only for blood. Grim, bleak, weathered, crooked, lived in; nothing lush, bright,
> cheerful or heroic. A plain, worn medieval world, no magic. **We stand close, at the counter**: people are seen from the chest up and are large. **The game shows only a very slim strip across the middle**, about a quarter of the picture's height: every
> face, every hand and every thing that tells the trade lies side by side **between three eighths and five eighths of the height**; above that there is only dim wall, rafters and hanging shapes, below it only the counter's front and shadow, nothing that would be
> missed. The scene is told from left to right, like a frieze. **The counter is a counter**: everybody
> stands or sits on the floor **behind** it, hidden by it from the waist or the chest down; nobody sits, kneels or puts a foot on it, and only goods and tools lie on top. **Everyone holds a tool or a weapon the right way round, as
> somebody who uses it every day**: the grip in the hand, the working end away from the body, never pointed at another person. Things have their true size against the hands and faces beside them. No text, no letters, no price marks, no signs with writing, no borders, no frames.

## The weaponsmith

<!-- paint: art_source/gemini/places/place_weaponsmith.png | attach: art_source/gemini/places/place_smith.jpeg; art_source/gemini/places/tavern.jpeg | prefix: Create an image, 16:9. | note: the weaponsmith's shop; shown as a very slim strip -->
> [the shop picture style above]
>
> **A narrow stone cellar shop where swords are sold, by the light of one iron lamp.** The first attached picture is the town's mender; this is another house, another person and another kind of place: no forge, no fire, no apron.
> In the middle, behind a plank laid over two barrels, a **very tall, thin man of seventy, bald, with a long white moustache waxed to points and a black silk patch over his left eye**, in a faded plum-coloured doublet buttoned to the chin that was once
> a rich man's. He holds a naked arming sword **level before his good eye, the hilt at his cheek and the point toward the left**, sighting down it as one looks along a plank for a warp; his other hand's long fingers barely touch the flat, near the tip. The lamp's light
> runs the whole length of the blade in one thin line, the brightest thing in the picture, and lies across his cheekbone. On the right, leaning on the plank with both forearms, a **broad young mercenary woman with a freshly split lip and cropped black hair** watches
> not the sword but him, as one watches a card player, her thumb rubbing the pommel of a cheap, notched sword of her own that lies before her: she hopes to trade it in. On the left, along the wall at the height of their faces, a rack of grips and pommels seen end on: a flanged
> mace, two axes with their edges cased in leather, a flail with its chain looped on a nail, three spearheads without shafts lying on grey wool. Between the man and the rack, on a folded cloth, a small brass balance on which a dagger is being weighed against a stone.
> The wall behind is damp blocks, black with lamp smoke; the light is yellow and narrow, everything beyond it brown and blue-black.
> It must **not** look like: a forge or a blacksmith at work, an armoury with shining rows of weapons, a duel, a wizard's shop; no suits of armour, no shields, nobody smiling, no sparks.

## The armourer

**The first try** (`places/first/place_armourer.jpeg`, 2026-12-24) is right but for one thing: "breath shows" came out as two clouds of steam on both sides of the veteran's neck, as if from his ears. So that very picture is attached and only corrected; its
strip stays in the game until then. If Gemini changes more than the breath, throw it away and ask again.

<!-- paint: art_source/gemini/places/place_armourer.png | attach: art_source/gemini/places/first/place_armourer.jpeg | prefix: Edit the attached picture and give it back as a large, high-resolution image, 16:9. | note: the armourer's shop, ONE correction: no steam beside the veteran's neck -->
> **Give back the attached picture exactly as it is**, the same people, faces, hands, armour, bench, window, wall, light, colours, brushwork and framing, everything in the same place and at the same size. **Change one thing only: take away the two pale clouds of steam beside the neck of
> the bald man in the middle**, the one to the left of his beard and the one to the right of it. Where they were, paint what lies behind them: the dim grey stone wall with its joints, as dark as the wall round it, and the clean outline of his grey beard, his jaw, his ears and the steel collar
> in front of it. There is no steam, smoke, mist or breath anywhere in the picture.
>
> What the picture shows, so that nothing of it is lost:
>
> **An armourer's fitting room on a bright, freezing morning, all grey daylight and steel.** A tall window of small greenish panes on the left lets in flat white light. In the middle stands the customer, seen from the front from the chest up: a **stout, balding
> veteran of fifty with a grey stubble beard and a red, frost-bitten nose**, arms held out stiffly to both sides like a scarecrow, half inside a breastplate that is still open at one side, his chin pushed up by the collar, his eyes rolled down trying to see what is being done to
> him. At his right side, face close to his ribs, the armourer works: a **small, round, dark-skinned woman of forty with a shaved head, thick eyebrows and a mouth full of rivets held between her lips**, sleeves of a quilted green jacket pushed up, pulling a strap tight with
> one fist while with the other she taps a buckle flat with a hammer no longer than her hand. On his left side her apprentice, a **solemn boy with ears that stick out**, holds up the backplate against the light and looks at us **through the hole a crossbow bolt has made in it**, one eye exactly
> in the hole. Along the bench at the same height, left to right: a closed helmet with its visor up and a cat's grey paw reaching out of it, a sleeve of mail poured in a heap like water, a kettle hat upside down full of rivets, a round shield with a new iron rim shining against the
> old wood. The steel is dull grey with cold blue light on its edges; the only warm colours are the veteran's nose, the woman's jacket and the leather straps.
> It must **not** look like: a knight being armed for glory, a museum of armour, a forge with a fire, a shop of shining suits in a row; no swords, no plumes, no heraldry, nobody heroic.

## The leatherworker

**The first try** (`places/first/place_leatherworker.jpeg`, 2026-12-24) had him cross-legged on top of the counter, as this prompt asked, and a customer's bare foot beside him among the goods; the owner: weird. Now all three are behind it. The first try is
**not** attached: Gemini would copy the pose.

<!-- paint: art_source/gemini/places/place_leatherworker.png | attach: art_source/gemini/places/tavern.jpeg; art_source/gemini/places/place_kennel.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the leatherworker's shop AGAIN: everybody behind the counter, nobody on it -->
> [the shop picture style above]
>
> **A leatherworker's low loft at dusk, under hanging hides, warm, brown and close.** The light comes from the right, from a small round window with the last orange of the day in it, and shines **through** the hides so that they glow like dull amber and every vein in them shows. A
> long, scarred cutting table runs across the whole picture between us and three people. In the middle, **on a stool on the floor behind the table, so that the table's edge hides him from the ribs down**, sits the leatherworker, seen from the front: a **huge, soft, slope-shouldered
> man of thirty-five with a boy's round clean-shaven face, a thick brown plait down his chest and round horn spectacles on the end of his nose, his small intent eyes seen clearly over them**. A boiled-leather jack, dark as wet bark, lies **flat on the table in front of him**, and he bends
> over it, forearms on the wood, absurdly delicate, pulling two needles apart, one in each hand, so that one waxed thread stands tight between them out of the shoulder seam; his fingertips are stained walnut black, his mouth is shut and holds nothing. At the left end of the table his
> **mother, ninety and no bigger than a child, her face as creased and brown as the leather itself**, has fallen asleep in a high-backed chair, chin sunk on her shawl; her two small bare hands lie on the table's edge, still closed round a half-stitched glove with the needle standing in its
> seam. At the right end stands a **lanky mercenary with a carrot-red beard and a patched green hood**, leaning over the table on one elbow: with his other hand he holds a **new boot up before his nose** and squints down into it, doubtful, like a man looking for a mouse in a jug; the old boot
> lies on its side in front of him, its sole hanging loose like a tongue. The boots are plain medieval ones, ankle-high, of one soft piece of brown leather with a flat thin sole and one toggle at the side. Between the three, on the table at the height of their hands: a fan of awls stuck in a
> cork, a half-moon knife, a pile of paired gloves tied with string, a quilted gambeson folded with its stuffing coming out at one elbow, a pot of yellow wax with a wooden spoon. The air is thick with dust in the orange light.
> It must **not** look like: anybody sitting, kneeling or lying on the table, a leg, a knee or a foot anywhere in the picture, a tailor cross-legged; threads hanging from a mouth like whiskers; modern lace-up boots with thick soles; a butcher's or a tannery with carcasses and blood, a tailor's
> elegant shop, a saddler with a horse; no whole animal skins with heads or paws, no iron armour, no swords.

## The bowyer

**The first try** (`places/first/place_bowyer.jpeg`, 2026-12-24) had the boy aim a crossbow with its bow against his own face and its stock pointing forward: this prompt asked for "the wrong way round", as a joke, and it reads as a painter's mistake. He also stood in front of the drawn
bow. Now the partner is at the left, where leaning away from the bow makes sense, and the boy at the right behind her, aiming out of the picture, the crossbow the right way round. The first try is **not** attached: Gemini would copy the crossbow.

<!-- paint: art_source/gemini/places/place_bowyer.png | attach: art_source/gemini/places/tavern.jpeg; art_source/gemini/places/place_inn.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the bowyer's shop AGAIN: look at the crossbow, its butt at the boy's shoulder, its bow at the far right end -->
> [the shop picture style above]
>
> **A bowyer's open-sided shed at the edge of a wet wood, in soft green rain light.** Behind the people there is no wall, only posts and, beyond them, out of focus, dripping grey-green trunks. A long workbench runs across the picture between us and three people. In the middle, seen from
> the side from the chest up and facing left, the bowyer draws a new bow to try it: a **wiry elf woman past her youth, long pointed ears, silver-streaked copper hair tied back with a strip of bark, one cheek marked by an old white burn from a snapped string**, in a moss-brown wool tunic
> with the sleeves bound to her forearms. The string is back at the corner of her mouth, **there is no arrow on it**, and her eyes are shut: she is listening to the wood. The bow's pale new yew, cream outside and orange within, curves across the picture like a drawn line, tilted a little so
> that it points up over everybody's head into the rafters. On the left her partner, a **fat, freckled human man with a bald crown and curly yellow side-hair**, sits low behind the bench and leans well away from her out of long habit, one eye shut in case it breaks, while his hands go on by
> themselves binding a grey goose feather with red thread to the tail of one arrow; that arrow has feathers at that end only, and its other end is still bare wood.
>
> On the right, behind her back, a **boy of a mercenary, sixteen at most, in a kettle helmet too big for him**, tries a crossbow he cannot afford. He is seen **from the side, facing right**, away from the other two, aiming out into the wood past the right edge of the picture. **From left
> to right the crossbow goes: his shoulder; the broad wooden butt of the stock pressed into that shoulder, his cheek laid along its top; his right hand under the stock at the long iron trigger lever; his left hand farther right, holding the stock up from below; and last, at the far right
> end, farthest from his face, the short steel bow set crosswise, with the iron foot-stirrup in front of it.** The bow and the stirrup are the end that points away from him, at the trees. The string is slack, no bolt lies in the groove. The whole crossbow is inside the picture, with clear
> wood behind it. The tip of his tongue shows with the effort of holding it level.
>
> Along the bench at the height of their hands: a row of bare iron arrowheads with empty sockets, from needle-thin to broad as a leaf, laid out by size, a quiver packed so tightly that the feathers make one grey ball, a short javelin with a barbed iron, curls of pale shavings, a glue pot
> with a brush. Everything is damp, green and silver, but for the orange heart of the yew and the red thread.
> It must **not** look like: a crossbow held backwards, its steel bow near the boy's face or its wooden butt pointing away from him; a gun; anybody in front of a drawn bow or a crossbow; an arrow with feathers at both ends; a forest elf in armour or a warrior's portrait, an archery contest,
> a fairy-tale treehouse; no target, no arrow on the string, no glowing leaves, no swords.
