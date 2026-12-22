# Supply icons: Gemini prompts (step 30g)

31 icons for the company's supplies (step 30, `scripts/data/supplies.gd`, `docs/supplies.md`): the four counters of the
top bar (food, tools, medicine, the load), the thirteen kinds of supply in the stash and the market, the two beasts
of burden, and since step 32d the twelve things of the peoples' own. The owner paints them in Gemini by hand (`CLAUDE.md`); Claude cuts them, and the game shows them as soon as
they are in `assets/ui/supply_icons/` (until then it draws its own small sack, hammer, cross and pack frame).

**Three sheets**, in the style of the action and skill icons, so the market, the stash and the top bar look like one set:

| Sheet | Grid | Icons |
|---|---|---|
| A, food | 3x3 | the food counter, bread and cheese, sack of grain, salt pork, dried fish, hardtack, fresh meat, roots and berries, the load counter |
| B, tools and medicine | 4x2 | the tools counter, tool roll, smith's kit, scrap iron, the medicine counter, bandages, herbs and salves, surgeon's chest |
| C, the beasts | 2x1 | pack mule, cart and horse |
| D, the peoples' own (step 32d, 2026-12-22) | 4x3 | goat's cheese, dried hare, smoked trout, basket of fish, bear-grease salve, barrel of nails; and the company's kit: felt tent, stone-wool wraps, lichen flask, bark-tanned soles, fur cloaks, centaur harness |

**The counters must read at 22 pixels**, in the top bar beside a number: one bold object each, a strong silhouette and its
type's own colour (food warm straw gold, tools cold steel grey, medicine linen white with a red mark, the load
weathered brown leather), with almost no small detail. The kinds are seen at 32 to 48 pixels, in rows of the market and
the stash: each its own object, and **no two alike in shape or colour**, so a sack of grain is never mistaken for a sack
of herbs.

## How to paint each sheet

1. A new Gemini chat (Helium, thinking on High); or the paint queue (`tools\paint_queue.ps1`), which copies each sheet's text and files and files the picture. Ask for a **square (1:1)** picture for sheets A and B, **wide (2:1)**
   for sheet C.
2. Attach **`art_source/gemini/action_icons/sheet_b.jpeg`** and **`art_source/gemini/action_icons/sheet_e.jpeg`** (the
   style to copy). For sheets B and C, attach your kept **sheet A** too and say *"in exactly the same style as the
   attached sheets"*.
3. Paste the whole text of the sheet below in one go.
4. Save the picture as `art_source/gemini/supply_icons/sheet_a.png` (or `.jpeg`), `sheet_b`, `sheet_c`. Several tries:
   `sheet_a_2.png`... Claude cuts each with `tools/cut_icon_sheet.gd` (commands at the end).

If Gemini writes words or letters: *"The same sheet with no text, letters or numbers anywhere."* If the grid comes out
uneven: *"Redo it as an exact 3x3 grid of equal square cells, every icon centred in its own cell and not touching the
edges."* One icon wrong: ask for that cell again by its number (left to right, top to bottom).

## The shared style (the start of every sheet's text)

<!-- paint-style: shared style -->
> A sheet of icons for a grim, low-fantasy mercenary game, arranged as an exact grid of equal square cells separated by
> thin near-black lines. Each cell holds one object, centred, with a margin all round, on a plain very dark charcoal
> background. Painted style: bold, simple silhouettes that read at a small size, a dark outline around each object,
> detailed but restrained shading, a clear light side and shadow side, lit by warm firelight from the upper left. The
> base colours are weathered: worn iron, dark leather, dull brass, aged wood, coarse hemp, bone and soot; **on top of
> that, each icon has one strong colour of its own** (named in its cell), bold and saturated, so the icons are told apart
> by colour as well as by shape. These are the plain, worn stores of a company of sellswords on the march, nothing
> rich, nothing magical: grim, bleak, weathered, used. No text, no letters, no numbers, no labels or tags with writing,
> no frames or borders inside the cells, no glow, no people, no hands.

## Sheet A: food (3x3, 9 icons)

<!-- paint: art_source/gemini/supply_icons/sheet_a.png | attach: art_source/gemini/action_icons/sheet_b.jpeg; art_source/gemini/action_icons/sheet_e.jpeg | prefix: Create an image, square 1:1. | grid: 3x3 -->
> [the shared style above]
>
> An exact 3x3 grid. The 9 icons, left to right, top to bottom:
>
> 1. **The food counter** (colour: warm straw gold; it is shown tiny, at 22 pixels, so make it bold and simple). One fat
>    round-bellied hemp sack standing upright and slightly squashed, its neck gathered and tied tight with a dark
>    leather thong in a single knot, two ears of wheat sticking out of the knot. The sack is bright straw gold, lit
>    strongly from the upper left, with only three or four broad folds; nothing else in the cell. It must **not** look
>    like: a coin purse or money bag (no coins, no drawstring of a purse), a flour sack with printing, a pillow.
> 2. **Bread and cheese** (colour: golden-brown crust and pale butter yellow). A round, scored peasant loaf with a dark
>    burnt edge and a cracked, flour-dusted top, a quarter of it torn off and the soft grey-white crumb showing; leaning
>    against it a thick wedge cut from a hard wheel of cheese, pale yellow inside with small holes and a waxed rind of dark
>    red. It must **not** look like: a cake, a pie, a pastry, sliced modern bread.
> 3. **Sack of grain** (colour: oat beige and sackcloth brown, a different brown from the food counter's gold). A tall,
>    heavy coarse-weave sack lying on its side, its mouth open towards the viewer and **pale oats and barley spilling out
>    in a little fan** across the dark ground, a wooden scoop half buried in the spill. The weave of the sack is plain to
>    see, patched with a square of darker cloth. It must **not** look like: the food counter (lying down, open, spilling,
>    not tied), a sandbag, a bag of coins.
> 4. **Salt pork** (colour: raw pink and white fat, crusted with coarse grey salt). A thick slab of salted pork belly, the
>    pink meat layered with bands of white fat, its surface crusted with big grey crystals of salt, lying on a square of
>    stained waxed cloth with a hemp string tied once round it. A few loose salt crystals on the cloth. It must **not**
>    look like: a ham with a bone, a steak, sausages, bacon rashers in a pan.
> 5. **Dried fish** (colour: smoked silver-grey and amber). Three split, flattened cod hung from a short peg by a cord
>    through their tails, stiff and dry, their skins silver-grey and wrinkled, the opened flesh amber and translucent at
>    the edges, the heads gone. Arranged as a fan, the middle one longest. It must **not** look like: fresh fish, a fish on
>    a plate, a single fish, fish bones.
> 6. **Hardtack** (colour: pale bone and dull tan). A small neat stack of five square ship's biscuits, each pierced with a
>    regular grid of little holes, hard and pale, the edges chipped; the top one broken in two with a sharp clean break,
>    a weevil hole in one piece. They sit on a scrap of brown paper-like cloth. It must **not** look like: crackers in a
>    box, cookies, a brick, tiles.
> 7. **Fresh meat** (colour: deep wet crimson). A haunch of venison freshly cut, the dark red meat glistening, a white
>    knob of bone at the top and a flap of brown hide with hair still on it at one side, hung from an iron hook on a short
>    chain, a few drops of blood falling from it. It must **not** look like: a cooked roast, a drumstick, the salt pork
>    (no salt, no cloth, raw and red).
> 8. **Roots and berries** (colour: bright blackberry purple and leaf green). A small open basket of split willow, its
>    rim broken in one place, heaped with gathered things: shiny black-purple blackberries, a few red rosehips, three
>    brown hazelnuts, a twist of pale wild-garlic leaves and nettle tops spilling green over the side, a knobbly brown
>    root with soil on it. It must **not** look like: a fruit bowl, grapes, a market display, apples.
> 9. **The load counter** (colour: weathered saddle brown; shown tiny, at 22 pixels: bold and simple). A soldier's pack
>    frame seen from behind: two upright ash poles joined by crossbars, with a big rolled bundle strapped to it by two
>    broad leather straps with iron buckles, a blanket roll across the top and a dented tin cup hanging from one pole.
>    It must **not** look like: a modern backpack or rucksack, a chair, a ladder, a suitcase.

## Sheet B: tools and medicine (4x2, 8 icons)

<!-- paint: art_source/gemini/supply_icons/sheet_b.png | attach: art_source/gemini/action_icons/sheet_b.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/gemini/supply_icons/sheet_a.png | prefix: Create an image, square 1:1, in exactly the same style as the attached sheets. | grid: 4x2 -->
> [the shared style above]
>
> An exact grid of 4 columns and 2 rows of equal square cells. The top row is tools, the bottom row medicine. The 8
> icons, left to right, top to bottom:
>
> 1. **The tools counter** (colour: cold blued steel grey; shown tiny, at 22 pixels: bold and simple). A single heavy
>    smith's cross-peen hammer standing head up, its dark iron head big and square with a bright worn striking face, the
>    ash handle short, wrapped near the end with a band of dark leather. Nothing else. It must **not** look like: a war
>    hammer or a weapon (no spike, no long haft), a mallet, a pickaxe.
> 2. **Tool roll** (colour: oiled tan leather and bright brass). A leather tool roll laid open flat, its tie-thong
>    trailing, showing a row of pockets holding a small hammer, an awl with a wooden handle, a pair of pliers, a curved
>    sail needle and a coil of waxed yellow thread; a scatter of brass rivets in the fold. It must **not** look like: a
>    surgeon's kit (no blades, no saw, no glass), a wallet, a book.
> 3. **Smith's kit** (colour: black iron with a single glowing orange hot edge). A small portable anvil, the size of a
>    loaf, with a pair of long tongs leaning against it and a stack of three flat spare iron plates beside it; on the
>    anvil's face lies a bent piece of iron, its tip still **glowing orange from the forge**, the only bright colour, with
>    two sparks above it. It must **not** look like: the tools counter (an anvil, not a hammer), a cannon, a
>    blacksmith's whole shop.
> 4. **Scrap iron** (colour: rust orange-brown). A small heap of battlefield scrap: a snapped sword blade, a tangle of
>    broken mail rings, two bent nails, a cracked buckle and a dented, rusted helmet cheek-piece, all streaked with
>    orange rust. It must **not** look like: treasure, coins, weapons laid out to sell; nothing whole, nothing shiny.
> 5. **The medicine counter** (colour: clean linen white with a strong red mark; shown tiny, at 22 pixels: bold and
>    simple). A single fat roll of white linen bandage standing on end, its loose end hanging down, with a **broad stripe
>    of deep red dye** wound round its middle. Nothing else. It must **not** look like: a modern red cross or first-aid
>    sign, a toilet roll, a cake.
> 6. **Bandages** (colour: off-white linen and dark amber pitch). Three rolls of boiled grey-white linen lying together,
>    one half unrolled across the cell, and beside them a small clay pot of dark amber pine pitch with a wooden stick
>    standing in it, a drip of pitch down its side. It must **not** look like: the medicine counter (several rolls, no red
>    stripe, lying down), rope, scrolls of parchment.
> 7. **Herbs and salves** (colour: bright fresh green and honey gold). A bunch of fresh-picked herbs tied with twine at
>    the stems (feathery yarrow with white flower heads, broad furry comfrey leaves, a strip of grey willow bark), lying
>    across a small round wooden salve pot with its lid off, full of golden honey-coloured salve with a fingermark in it.
>    It must **not** look like: a salad, a bouquet of garden flowers, a potion bottle, anything glowing or magical.
> 8. **Surgeon's chest** (colour: polished brass and dark mahogany, with one small blue glass glint). A small iron-bound
>    dark wooden chest with brass corners, its lid open, showing a fitted interior: a fine bone saw, a row of curved
>    needles in a leather strip, a coil of silk thread, a small cobalt-blue glass phial and a squat brown bottle stoppered
>    with red wax. It must **not** look like: a treasure chest (no gold, no jewels), the tool roll, an alchemist's lab.

## Sheet C: the beasts of burden (2x1, 2 icons, wide picture)

<!-- paint: art_source/gemini/supply_icons/sheet_c.png | attach: art_source/gemini/action_icons/sheet_b.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/gemini/supply_icons/sheet_a.png | prefix: Create an image, wide 2:1, in exactly the same style as the attached sheets. | grid: 2x1 -->
> [the shared style above]
>
> An exact grid of 2 equal square cells side by side, on a wide 2:1 picture. Each beast is seen from the side, standing,
> whole, with its load, filling its cell:
>
> 1. **Pack mule** (colour: mouse grey with a dark stripe, and the brown of its load). A short, sturdy grey mule with long
>    ears, a dark stripe down its back and dark legs, standing side-on facing left, one hind hoof cocked, looking at the
>    viewer with flat-eared suspicion. On its back a wooden pack saddle with two bulging canvas panniers, a coil of rope
>    and a cooking pot tied on top. A scar shows pale on its rump. It must **not** look like: a horse (long ears, short
>    mane, thin tail with a tuft), a donkey cartoon, a riding animal with a saddle for a rider.
> 2. **Cart and horse** (colour: the cart's faded canvas cover in dull ochre yellow, the horse bay brown). A heavy old bay
>    draught horse with shaggy white feathering at the hooves, head low, harnessed to a two-wheeled cart facing left; the
>    cart has spoked wooden wheels with iron tyres, a patched ochre canvas cover stretched over hoops, and sacks and a
>    barrel showing at the open back. It must **not** look like: a merchant's caravan wagon with four wheels, a war
>    chariot, a carriage, a farm cart heaped with hay.

## Sheet D: the peoples' own supplies and the company's kit (4x3, 12 icons)

What the dwarves, elves, winged and centaurs sell where they live (`Gifts`), found in no other market. The things are as worn
and plain as the rest of the stores, but **each shows the hands it comes from**: the dwarves' is heavy, squat and stamped;
the elves' fine-woven and bound with grass; the winged's light, bundled small and tied with down and cord; the centaurs'
broad, long-strapped and stitched thick. The lessons of `icon_lessons.md` are in the text: nothing hangs in the air, no light
ground fills a cell, nobody's empty clothes stand up by themselves.

<!-- paint: art_source/gemini/supply_icons/sheet_d.png | attach: art_source/gemini/supply_icons/sheet_a_2.jpeg; art_source/gemini/supply_icons/sheet_b.jpeg | prefix: Create an image, 4:3, in exactly the same style as the attached sheets. | grid: 4x3 | note: the grid must fill the whole picture, edge to edge -->
> [the shared style above]
>
> The grid fills the whole 4:3 picture, edge to edge: exactly 4 columns and 3 rows of equal square cells. Every object
> lies or stands on a small dark patch of ground in the middle of its cell, with the plain dark charcoal seen all round it;
> nothing floats, nothing is cut by the cell's edge, and no pale cloth, snow or smoke reaches the edges. No two cells may
> share a silhouette. The 12 icons, left to right, top to bottom:
>
> 1. **Goat's cheese** (colour: chalk white against blue-black ash). A leaning stack of three small, squat, drum-shaped
>    cheeses, no bigger than a fist each, rolled in ash so their rinds are a mottled blue-black grey; the top one is cut in
>    half, and its broken face shows a dense, crumbling, chalk-white inside with a thin yellowish line under the rind. A
>    short iron knife with a thick dwarf-made handle, square and stamped with a row of notches, lies against the stack, a
>    white smear on its blade. A few crumbs and two bent straws at the foot. It must **not** look like: a yellow wheel of
>    cheese with holes, bread, stones, a cake.
> 2. **Dried hare** (colour: deep wine red with amber edges). A flat bundle of long, thin, twisted ribbons of dried meat,
>    dark wine red and half see-through at the edges where the firelight shines amber, tied across the middle with grey
>    cord and a tuft of white down. Two long dried hare's ears, brown with black tips, stick out of the top of the bundle
>    like a crest, so it is known at a glance. It looks weightless: some ribbons curl upward at the ends. It must **not**
>    look like: a whole dead rabbit, salt pork (no fat, no thick slab), a bunch of twigs, leather straps.
> 3. **Smoked trout** (colour: burnished copper gold). Two whole trout lying side by side, head beside tail, their skins
>    smoked to a glossy burnished copper with the dark spots still showing along the flanks, the eyes gone dull, the
>    bellies split and pinned open with peeled hazel sticks. They lie on a mat of wet green juniper sprigs with a few
>    blue-black berries, bound to it by two loops of plaited grass. A last thread of smoke, thin and short, over the
>    juniper. It must **not** look like: the pale split dried fish hanging on a rack of the earlier sheet, a live fish, a
>    plate of food.
> 4. **Basket of fish** (colour: wet silver blue in dull brown wicker). A tall, narrow wicker basket, taller than wide and
>    a little crushed on one side, with two rope shoulder-loops, crammed to overflowing with whole small silver-blue fish,
>    all heads up, mouths open, glittering with coarse grey salt; three have slid out and lie on the wet ground at its
>    foot. A single long grey-white wing feather is caught in the weave of the rim. It must **not** look like: a sack, a
>    barrel, a fisherman's net, a basket of bread.
> 5. **Bear-grease salve** (colour: thick tar black and yellow fat). A fat, low, wide-mouthed pot of rough brown clay with
>    two stubby handles, a bear's paw pressed into its side as a stamp (a broad pad and five claws), filled over the brim
>    with stiff yellowish grease streaked with black pine tar; it has run down one side and set there in a heavy tongue.
>    A flat wooden paddle stands upright in it, held by the thickness of the stuff, and a piece of dark fur is tied round
>    the neck with a cord. It must **not** look like: a jar of honey (no golden shine, no dipper), the small round salve
>    pot with green herbs of the earlier sheet, a cooking pot, a beer mug.
> 6. **Barrel of nails** (colour: cold blue iron with orange rust). A short, squat oak keg, its three iron hoops as thick as
>    a finger, the lid stove in on one side, packed to the brim with hand-forged square nails, points every way, a few
>    horseshoes jammed down among them and one hooked over the rim. A small heavy square-headed hammer leans on the keg,
>    and a spill of nails and rivets has run out through a broken stave. It must **not** look like: a barrel of ale, the
>    heap of scrap iron of the earlier sheet, a treasure keg, a bucket of arrows.
> 7. **Felt tent** (colour: undyed cream felt with a broad band of madder red). A small, round, low-domed tent pitched and
>    pegged on its patch of ground: thick cream-coloured felt, stained with soot round the open smoke-hole at the top, a
>    broad band of madder red with running-horse shapes sewn along its foot, the door flap thrown back on a warm dark
>    inside where the glow of a small fire is seen on the rugs. Heavy horsehair ropes cross over the dome. It must **not**
>    look like: a pointed soldier's tent, a tepee, a striped circus tent, a house, a haystack.
> 8. **Stone-wool wraps** (colour: silver grey with a cold green thread). Three folded squares of heavy, coarse, silver-grey
>    cloth in a stack, their edges bristling with short stiff glassy fibres that catch the light, a dull green thread woven
>    in a dwarvish pattern of steps along the hems. The top one is half wrapped round a loaf and a lump of cheese; on
>    its corner lies **a live red ember that has burnt nothing**, the cloth round it whole and unmarked. It must **not** look
>    like: bandages (not white, not rolls), a blanket on a bed, chainmail, a fire.
> 9. **Lichen flask** (colour: strong orange lichen). A flat, round leather flask stoppered with a carved grey bone peg on a
>    cord, standing propped against a small wet rock, its whole belly crusted with frilled patches of bright orange and
>    pale grey-green lichen as if it had grown there for years; a thread of cloudy orange liquid runs from the stopper
>    down its side. A curled dead spider lies on its back at the foot of the rock, legs folded. It must **not** look like: a
>    glass potion bottle, a wineskin, a water canteen, anything glowing or bubbling.
> 10. **Bark-tanned soles** (colour: deep red-brown bark). A pair of thick new leather boot-soles laid one across the other,
>     deep red-brown, their edges stitched with pale sinew in small even stitches, the upper one seen from below with
>     rows of round wooden pegs and a leaf shape cut in the heel; beside them a curl of the oak bark that tanned them, and
>     an awl with a hazel-wood handle standing in it. They are soles only, flat and separate, no boots on them. It must
>     **not** look like: a pair of boots or shoes, footprints, slices of meat, a shield.
> 11. **Fur cloaks** (colour: warm russet marten with a spotted cream lining of lynx). A tight round bale of three heavy fur
>     cloaks rolled together and lying on its side, bound with two broad straps and a plaited cord with a grey wing
>     feather in the knot; the thick russet-brown marten fur stands up along the roll and ruffles in the wind, and at the
>     open end the spiral of the roll shows the cream lynx lining with its black spots. A little snow lies melting on the
>     top of the bale. It must **not** look like: a live animal, a bear's head or paws, a cloak standing or hanging with
>     nobody in it, a log.
> 12. **Centaur harness** (colour: bright saddle tan with dull bronze). A great heap of broad straps coiled on the ground:
>     belts as wide as a hand in rich saddle-tan leather, sewn in thick double rows of white thread, with heavy bronze
>     rings and three-tongued buckles; a padded breast-collar, far too wide for any mule, leans against the heap from
>     behind and gives it its shape, a bronze boss in the form of a running centaur at its middle. It must **not** look
>     like: a saddle, a bridle, a coil of rope, armour, a snake.

## Cutting them (Claude)

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=3x3 --inset=12 --trim --size=48 res://art_source/gemini/supply_icons/sheet_a.png res://assets/ui/supply_icons food bread grain salt_pork dried_fish hardtack game forage load
    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=4x2 --inset=12 --trim --size=48 res://art_source/gemini/supply_icons/sheet_b.png res://assets/ui/supply_icons tools tool_roll smith_kit scrap_iron medicine bandages herbs surgeon_chest
    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=2x1 --inset=12 --trim --size=48 res://art_source/gemini/supply_icons/sheet_c.png res://assets/ui/supply_icons mule cart
    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=4x3 --inset=12 --trim --size=48 res://art_source/gemini/supply_icons/sheet_d.png res://assets/ui/supply_icons goat_cheese dried_hare smoked_trout fish_basket bear_salve nail_barrel felt_tent stone_wool_wraps lichen_flask marching_boots fur_cloaks centaur_harness

Then `--import`. The names are the game's own ids (`Supplies.KINDS`, `Supplies.TYPES`, `load`, `Supplies.BEASTS`, `Gifts.KIT`); a
picture missing keeps the drawn icon. Painted and cut 2026-12-19, the first three (sheet D is to paint; sheet A from `sheet_a_2.jpeg`; sheet B's grid filled only the middle half of a square picture, so it was cut from the band y 512 to 1536).
