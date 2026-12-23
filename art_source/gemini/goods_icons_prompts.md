# Trade goods and valuables: Gemini icon prompts (step 32f)

48 icons for the things the company carries only to sell (`Goods`, `docs/trade.md`): fourteen trade goods and the two raw loads
off robbed carts, and thirty-two valuables, four for each enemy, the last the finest a legendary band can leave. The owner paints
them by hand in Gemini from the paint queue; Claude cuts them into `assets/ui/goods_icons/<id>.png` (until then the game draws a
corded bale or a cut stone). They are seen at 32 pixels in the market, beside the supplies' icons, so they match their style.

| Sheet | Icons, left to right, top to bottom |
|---|---|
| A, trade goods (4x4) | salt, wine, mead, amber / furs, spices, incense, silverwork / dyed cloth, glass, walrus ivory, beeswax / tin, fine linen, bundle of hides, seasoned timber |
| B, what people and the dead leave (4x4) | purse of rings, silver spoons, wedding chain, bishop's ring / hacked silver, string of tusks, lord's banner, chief's torque / shiny rubbish, church candlesticks, the one true gem, a child-king's crown / coins of the dead, barrow arm-ring, king's comb, burial mask |
| C, what beasts leave (4x4) | wolf pelts, black pelt, warg's teeth, dire wolf hide / bristle hides, boar tusks, great boar's tusks, razorback's ridge / skein of silk, venom glands, cocoon silk, spinneret / gold dust, nest wax, queen's scent gland, heart-nugget |

If the grid comes out uneven: *"Redo it as an exact 4x4 grid of equal square cells filling the whole picture, every icon centred
in its own cell and not touching the edges."* One icon wrong: ask for that cell again by its number.

## The shared style

<!-- paint-style: goods style -->
> A sheet of 16 icons for a grim, low-fantasy mercenary game, arranged as an exact 4x4 grid of equal square cells that fills
> the whole square picture, the cells separated by thin near-black lines. Each cell holds one thing (or one small heap of a
> thing), centred, with a margin all round, lying or standing on a small dark patch of ground in the middle of a plain, very
> dark charcoal background that is seen all round it. Painted style: bold, simple silhouettes that read at 32 pixels, a
> dark outline round each object, detailed but restrained shading, a clear light side and shadow side, lit by warm
> firelight from the upper left. The base colours are weathered; **on top of that each icon has one strong colour of its own**,
> named in its cell, so that no two cells are alike in colour or in outline. Everything looks handled, carried and used:
> dents, stains, frayed cord. Nothing floats, nothing hangs in the air, no pale ground, cloth or smoke reaches a cell's
> edge, light is shown by what it does to things and never by drawn rays, stars or halos. No people, no hands, no faces but
> those said in a cell, no text, no letters, no numbers, no labels, no frames inside the cells, no magic glow.

## Sheet A: trade goods (4x4, 16 icons)

<!-- paint: art_source/gemini/goods_icons/sheet_a.png | attach: art_source/gemini/supply_icons/sheet_a_2.jpeg; art_source/gemini/supply_icons/sheet_b.jpeg | prefix: Create an image, square 1:1, in exactly the same painted style as the attached sheets. | grid: 4x4 -->
> [the goods style above]
>
> These are merchants' loads: each is packed for the road, and the packing is part of its silhouette. The 16 icons:
>
> 1. **Salt** (colour: pale grey-pink). Two rough-sawn blocks of rock salt, one leaning on the other, their sawn faces
>    showing bands of dirty rose and grey, the corners licked round by an animal; a rope sling still knotted under the
>    lower one, and a drift of coarse crystals crumbled at the foot. Must **not** look like: ice, snow, bricks, cheese.
> 2. **Wine** (colour: black-red). A tall two-handled southern clay jar with a pointed foot, held upright in an iron ring
>    stand, its mouth sealed with a fat plug of black pitch; a purple-black dribble has run from the plug down the whole
>    belly and dried there. Must **not** look like: a glass bottle, a barrel, a flower vase, an oil lamp.
> 3. **Mead** (colour: honey gold). A small round-bellied northern keg lying on its side on two chocks, bound with split
>    hazel instead of iron, a sprig of purple heather stuffed in the bung-hole and a slow golden drop swelling under it,
>    one wasp walking on the staves. Must **not** look like: the oak barrel of nails, a beer mug, a honey pot.
> 4. **Amber** (colour: burning orange). Five raw lumps heaped in a scrap of sealskin, their crusts dull brown and
>    cracked, the broken faces clear burning orange with the fire shining right through; the biggest holds a whole
>    long-legged gnat, black and perfect. Must **not** look like: cut gems, honey, coals, eggs.
> 5. **Furs** (colour: deep sable brown). A square corded bale of a dozen pelts packed skin side out, so it is mostly
>    pale scraped leather, with thick dark sable fur bursting out all round the edges and at one corner a whole white
>    fox-tail hanging over the side to the ground. Must **not** look like: a live animal, a rolled cloak, a cushion.
> 6. **Spices** (colour: saffron yellow and pepper red). Three small clay jars of different heights pressed together in a
>    palm-leaf basket, their cloth caps tied with red thread; the front jar has cracked, and a cone of brick-red powder
>    and a few black peppercorns has run out over a curl of brown bark. Must **not** look like: potions, sand, flour.
> 7. **Incense** (colour: milky yellow resin on dark cedar). A shallow open box of dark cedar with a sliding lid half
>    drawn, brim-full of pale, milky, tear-shaped lumps of resin dusted in their own powder; one tear smoulders in a
>    little bronze dish before it, giving a single thin short thread of smoke. Must **not** look like: teeth, pebbles,
>    popcorn, a treasure chest.
> 8. **Silverwork** (colour: cold bright silver). A stemmed silver cup lying on its side in an unwrapped grey rag, a big
>    ornate belt-buckle leaning in its mouth, and in front a salt-cellar in the form of a tiny ship with a square sail,
>    all crisp highlights and black tarnish in the hollows. Must **not** look like: gold, a holy grail, tableware laid out.
> 9. **Dyed cloth** (colour: crimson and indigo). Two thick bolts of wool cloth crossed one over the other like logs, the
>    upper deep crimson, the lower midnight indigo, their ends showing tight spirals; a tongue of the crimson has come
>    loose and lies in heavy folds on the ground. Must **not** look like: carpets, flags, scrolls, blood.
> 10. **Glass** (colour: sea green). Three thick beakers of bubbled sea-green and blue glass standing in a nest of yellow
>     straw inside a broken-sided crate, one with trails of glass wound round it like thread; the firelight throws one small
>     green gleam on the straw beside them. Must **not** look like: potion bottles, modern drinking glasses, ice.
> 11. **Walrus ivory** (colour: old yellow cream). Two long curved tusks, roped together at both ends with tarred cord,
>     the tips worn blunt and brown, the sawn roots showing a grainy core; a half-carved bearded chessman the size of a
>     thumb leans against them, still joined to its block. Must **not** look like: elephant tusks (they are short, thick and
>     nearly straight), horns, bananas, swords.
> 12. **Beeswax** (colour: warm butter yellow). A stack of three round flat cakes of wax, each pressed with the mark of a
>     bee in a ring of dots, the top one with a wedge cut out showing its smooth dense inside; two dark hive-combs' edges
>     and a bent candle-wick lie at the foot. Must **not** look like: wheels of cheese with rind or holes, bread, coins.
> 13. **Tin** (colour: dull blue-white metal). A pile of four ingots cast like knucklebones, wide at both ends and
>     narrow in the waist, crossing one another, their skin dimpled and frosty blue-white, one chiselled half through and
>     bent to show it is soft. Must **not** look like: silver bars, bones, axe heads, dumb-bells.
> 14. **Fine linen** (colour: cool white with a cornflower-blue hem). A folded white cloth packed in a tight square and tied
>     both ways with a blue ribbon, so fine that the edges of a dozen folds show as thin as pages; three round drops of
>     water stand on top of it like beads. Must **not** look like: bandages, a book, a pillow, a letter.
> 15. **Bundle of hides** (colour: raw reddish brown). A clumsy roll of stiff untanned cattle hides, hair side out in
>     patches of red-brown and white, tied round with their own twisted tails, one hoofed leg-skin sticking out stiffly at
>     the side; flies on it. A broken cart-spoke is still caught in the cord. Must **not** look like: the neat bale of furs,
>     a barrel, a cow.
> 16. **Seasoned timber** (colour: pale ash gold with grey bark). A short stack of split staves and squared beams of ash
>     and oak, end-on to us so their growth-rings show, chocked with a wedge and bound with a chain; a long clean curl
>     of shaving hangs on one corner. Must **not** look like: firewood logs, a camp-fire, planks of a fence.

## Sheet B: what people and the dead leave (4x4, 16 icons)

<!-- paint: art_source/gemini/goods_icons/sheet_b.png | attach: art_source/gemini/supply_icons/sheet_b.jpeg; art_source/gemini/goods_icons/sheet_a.png | prefix: Create an image, square 1:1, in exactly the same painted style as the attached sheets. | grid: 4x4 -->
> [the goods style above]
>
> Four rows, each a robber's hoard with a look of its own: **bandits** steal small fine household things and keep them in rags;
> **orcs** hack, string and hammer what they take; **goblins** hoard whatever shines, bitten and sticky; **the dead** carry what was
> buried with them, green, black and cold. In each row the things grow finer from left to right. The 16 icons:
>
> 1. **Purse of rings** (colour: brass yellow on dirty red leather). A small drawstring purse of cracked red leather
>    spilled open, nine or ten thin rings of tin and brass run out of its mouth in a crooked line, one slim gold one among
>    them with a pale band of dust still inside it. Must **not** look like: a purse of coins, a chain.
> 2. **Silver spoons** (colour: soft grey silver). Six slender spoons fanned out in a torn piece of green velvet, their
>    handles ending in little acorns, a tiny engraved crest on each, one bent double by a boot. Must **not** look like:
>    knives, modern cutlery, arrows.
> 3. **Wedding chain** (colour: bright silver with a drop of dried blood brown). A heavy necklace of flat interlocked links
>    coiled twice round on itself, its broad clasp of two clasped hands lying open in front with scratches inside, and a
>    faded blue ribbon knotted through three of the links. Must **not** look like: an iron prisoner's chain, mail.
> 4. **Bishop's ring** (colour: deep garnet red). One single huge ring filling the cell: a thick gold hoop with a
>    hazelnut-sized dark red garnet held by four tiny kneeling saints, the stone throwing a wine-red stain of light on a
>    scrap of purple glove, whose empty ring finger has been cut off. Must **not** look like: the heap of rings, a crown,
>    a severed finger (no flesh at all).
> 5. **Hacked silver** (colour: raw white cuts in black tarnish). A pile of silver plate chopped with an axe into thumb-long
>    lumps: a wedge of engraved dish, half a cup-foot, a twisted handle, every edge a bright fresh cut, heaped on an
>    iron axe-blade used as a tray. Must **not** look like: ore, broken glass, coins.
> 6. **String of tusks** (colour: yellow ivory on red sinew). A thick red-brown sinew cord laid in an open curve, strung
>    with boar tusks, long wolf fangs and three small square human teeth, big wooden beads daubed red between them. Must
>    **not** look like: a jaw, a crown, a rosary, the walrus ivory.
> 7. **Lord's stolen banner** (colour: royal blue and dirty gold). A big heraldic banner bundled and lashed across a snapped
>    lance-shaft on the ground: heavy blue silk with half a golden stag showing in the folds, a gold fringe torn away along
>    one side, a horse-sweat stain and a greasy saddle-girth mark across the middle. Must **not** look like: a flag flying
>    or hanging, a rolled carpet, a cape.
> 8. **Chief's torque** (colour: heavy red gold). A massive open neck-ring as thick as a thumb, twisted from four ropes of
>    red gold, its ends two snarling boar heads almost touching; bits of old crowns (a point, a fleur, a jewel's empty
>    socket) can still be made out beaten into the twist. It lies on black bear fur. Must **not** look like: a bracelet, a
>    snake, a horseshoe, a thin necklace.
> 9. **Sack of shiny rubbish** (colour: every glint at once on slimy green). A small patched sack slumped open, stuffed with
>    brass buttons, a glass doorknob, fish-scales, a spoon bowl, a thimble and a bit of blue tile, all glittering, green
>    slime on the rim and tooth-marks on the knob. Must **not** look like: a treasure sack of gold, the sack of grain.
> 10. **Church candlesticks** (colour: gilded brass over green verdigris). Two tall altar candlesticks crossed on the ground,
>     with knopped stems and lion-paw feet; wax still in one, and the other bitten through its gilding by a row of small
>     sharp teeth, showing brass beneath. Must **not** look like: goblets, sceptres, maces, table legs.
> 11. **The one true gem** (colour: clear emerald green). A single uncut-looking but flawless green emerald the size of a
>     plum stone, lying in the bottom of a rusty tin cup tipped over toward us, among two dull buttons and a dead beetle;
>     only the gem is clean, and lights the inside of the cup green. Must **not** look like: a ring, a pile of gems, a bottle.
> 12. **A child-king's crown** (colour: thin pale old gold). A very small, plain circlet of beaten pale gold with five low
>     round points, slightly crushed on one side, far too little for a grown head, sitting on a filthy scrap of yellow
>     blanket; one goblin fingerprint of mud, and a single river-pearl left of five. Must **not** look like: a big royal crown
>     with jewels and arches, a ring, a paper crown.
> 13. **Coins of the dead** (colour: bright verdigris green). Two large worn coins lying side by side like a pair of eyes on
>     a strip of grey grave-cloth, crusted copper green, with a crowned head just to be guessed on each, and a few smaller black
>     silver ones scattered below. Must **not** look like: gold coins, a purse, real eyes, buttons.
> 14. **Barrow arm-ring** (colour: dark bronze with frost white in the grooves). A spiral arm-ring of three coils, bronze gone
>     almost black, standing on its edge in a little heap of grave-earth, each end a long-jawed beast's head biting the
>     coil; rime lies white in the carved lines and nowhere else. Must **not** look like: the gold torque, a spring, a snake.
> 15. **King's comb** (colour: cream ivory and three red garnets). A broad double-edged comb of walrus ivory lying aslant, its
>     back carved with two interlaced beasts and set with three red garnets, four teeth broken; several very long white hairs
>     are wound in it and trail over the dark ground. Must **not** look like: a jawbone, a modern comb, a rake.
> 16. **Burial mask** (colour: beaten yellow gold, cracked blue enamel eyelids). A life-size man's face hammered out of thin
>     gold sheet, laid on dark earth and seen from the front, the beard a pattern of fine lines, the eyes closed under
>     lids of cracked blue enamel, one cheek dented in; soil in the corners of the mouth. It is metal and hollow, its torn
>     edge plain to see. Must **not** look like: a living face, a skull, a pharaoh with a striped head-cloth, a theatre mask.

## Sheet C: what beasts leave (4x4, 16 icons)

<!-- paint: art_source/gemini/goods_icons/sheet_c.png | attach: art_source/gemini/supply_icons/sheet_b.jpeg; art_source/gemini/goods_icons/sheet_a.png | prefix: Create an image, square 1:1, in exactly the same painted style as the attached sheets. | grid: 4x4 -->
> [the goods style above]
>
> Four rows of trophies, each row one kind of beast: **wolves** (grey and black fur, long bone-white teeth), **wild boars**
> (coarse brown bristle, yellow curved tusks), **giant spiders** (pale silk, black horn), **giant gold ants** (gold and amber). In each row
> they grow finer from left to right. No whole animals and no heads anywhere. The 16 icons:
>
> 1. **Wolf pelts** (colour: ash grey). Three thin grey pelts folded flat in a pile, tails hanging out on one side, old bald
>    scars and an arrow-hole in the top one, tied with a strip of bark. Must **not** look like: a live or sleeping wolf, the
>    square bale of furs, a blanket.
> 2. **Black wolf pelt** (colour: glossy blue-black). One splendid black pelt draped whole over a short log, its long guard
>    hairs catching a cold blue edge of light, the four paws hanging with their claws, the skin side showing pale at one
>    turned-back edge. Must **not** look like: the grey pile, a bear, a cloak on a person, a cat.
> 3. **Warg's teeth** (colour: bone white with blood-red gums' stain). Four enormous curved fangs, each as long as a finger,
>    set in a row upright in a split stick of dark wood like a rack, the roots stained rust red, one with a splinter of a
>    shield still wedged in a groove. Must **not** look like: a jaw, a crown, horns, the string of tusks.
> 4. **Dire wolf hide** (colour: rust and soot, tawny red over black). A gigantic hide rolled up like a rug and still taller
>    than the log it leans on, rust-red and soot-black fur as thick as a hedge, one paw as broad as a plate flopped out in
>    front with black claws like hooks, straining the two ropes that hold it. Must **not** look like: a grey or white husky, a
>    bear, the small pelts.
> 5. **Bristle hides** (colour: mud brown). Two stiff folded boar hides standing up by themselves like boards, their edges
>    thick with coarse upright bristles, and before them a neat bundle of plucked bristles tied like a paint-brush. Must
>    **not** look like: a hedgehog, a brush for sweeping, wolf fur.
> 6. **Boar tusks** (colour: butter yellow). A single pair of short curved tusks laid as if in brackets facing each other, one
>    tip chipped and with a smear of blue shield-paint in the crack, brown at the roots. Must **not** look like: the walrus
>    tusks roped together, bananas, a moustache.
> 7. **Great boar's tusks** (colour: dark old ivory banded with silver). Two tusks as big as sickles standing point upward,
>    crossed and tied at the roots with a boar-hide thong, deeply grooved, brown-black at the base and polished bright at
>    the tips by years of whetting, a sprig of oak with acorns under the thong. Must **not** look like: the small pair, sabres,
>    drinking horns with rims.
> 8. **Razorback's ridge** (colour: slate grey with iron-blue bristles). A long strip of thick slate-grey hide coiled once on
>    the ground like a belt, and all along its back a crest of bristles stiff as iron nails, blue-black, tallest in the
>    middle, that have pricked right through the leather glove dropped on them. Must **not** look like: a saw, a fish's fin, a
>    porcupine, a snake.
> 9. **Skein of spider silk** (colour: moon white with a violet sheen). A fat, uneven skein of silk wound round a forked
>    hazel stick, shining white with a faint violet where the light slides along it; loose threads stretch sticky to the
>    ground and hold two dead leaves. Must **not** look like: wool on a distaff, a cobweb drawn flat, a bandage.
> 10. **Venom glands** (colour: poisonous yellow-green). Three soft, veined, pear-shaped sacs of bright yellow-green lying in
>     coarse grey salt in a wide clay jar with its waxed cloth pulled aside; a drop on the rim has eaten a pale spot in the
>     glaze. Must **not** look like: fruit, eggs, eyes, the pot of bear grease.
> 11. **Cocoon silk** (colour: pale gold-cream). A broad flat hank of finest raw silk, creamy and gleaming like water, folded
>     like a figure eight and tied in the middle with black thread; beside it the split husk of a cocoon as long as a man's
>     forearm, dull and papery, empty, a boot-buckle fallen out of it. Must **not** look like: the skein on its stick, hair, a
>     mummy, linen.
> 12. **Broodmother's spinneret** (colour: jet black with threads of silver). A black horn cone the shape of a big thimble,
>     ribbed and glossy, its domed tip pierced with hundreds of tiny holes, from which a dozen silver threads still run, all
>     drawn together and wound on a bone needle lying in front. Must **not** look like: a beehive, a bell, a pepper-pot, a
>     spider.
> 13. **Gold dust** (colour: bright yellow gold). A square of dark felt gathered up at the corners into a pouch and falling
>     open, a cone of fine glittering gold dust in it, with three broken, jointed, gold-brown ant legs and a pebble or two
>     among it. Must **not** look like: spice powder in a jar, sand, coins, flour.
> 14. **Nest wax** (colour: translucent red amber). A heavy irregular slab of clear red-amber wax, broken from a bigger one,
>     six-sided cells pressed deep in its upper face, some still full of cloudy syrup, the thin edge glowing where the fire
>     shines through. Must **not** look like: the round yellow cakes of beeswax, raw amber lumps, meat.
> 15. **Queen's scent gland** (colour: rose pink and gold). A small, smooth, teardrop-shaped sac, pearly rose with fine gold
>     veins, resting on moss in half a walnut shell lined with wax, a thin gold wire twisted round its stalk; four little
>     worker ants of gold-brown stand round it with their feelers raised, quite still. Must **not** look like: the green
>     venom glands, a heart, a flower bud, a jewel in a ring.
> 16. **Heart-nugget** (colour: deep molten gold). A lump of raw native gold as big as two fists, heavy and egg-smooth on one
>     side where it has been licked for years, rough and pitted with quartz on the other, bedded in a scooped hollow of pale
>     sand with the prints of many feet round it, throwing a warm yellow light on the sand. Must **not** look like: a gold bar,
>     an egg with a shell, a potato, cheese.

## Sheet D: two of the beasts' again (2x2, 4 cells: two tries of each)

Sheet C's second and twelfth came out wrong (2026-12-22): the black pelt was a **dead wolf** over a log, the spinneret a **sewing
thimble** (a witch's hat at 32 pixels; the prompt said "the shape of a big thimble"). The better try of each is cut.

<!-- paint: art_source/gemini/goods_icons/sheet_d.png | attach: art_source/gemini/goods_icons/sheet_a.jpeg; art_source/gemini/goods_icons/sheet_c.jpeg | prefix: Create an image, square 1:1, in exactly the same painted style as the attached sheets. | grid: 2x2 | note: two goods icons again, two tries of each -->
> [the goods style above]
>
> **This sheet has 4 icons, not 16: exactly 2 across and 2 down**, equal square cells, everything else as said above. The attached sheets
> are for the **style** alone: copy nothing from them.
>
> **Top row: two different tries of one icon, "Black wolf pelt"** (colour: glossy blue-black). One splendid pelt, **skinned, scraped and
> stretched flat to dry: a flat skin, with no body in it**, laced by its edges with rawhide thongs into a **square frame of four peeled
> pale poles**, the frame leaning back a little on a short prop. The skin fills the frame, its outline that of a hide spread out flat: a
> neck stump above (no head, no ears, no face), four short flat leg-flaps drawn out to the corners, the tail hanging down in the middle.
> The long guard hairs shine, a cold blue light along each ridge; one lower corner has come loose and curls over, showing the pale
> scraped leather of the inside. The first try is seen straight from the front; the second a little from the side, the frame's far poles
> foreshortened. It must **not** look like: a wolf, a dog or any animal alive or dead, anything lying over a log, a cloak, a bear rug
> with a head, the folded grey pelts.
>
> **Bottom row: two different tries of one icon, "Broodmother's spinneret"** (colour: jet black with bright silver threads). The silk organ
> cut from a giant spider, a thing of **horn and gristle, plainly part of a creature**: from one thick, torn, dark-red stump, tied
> round with a cord, grow **three fat, curved, jointed black fingers of glossy horn**, spread and bent toward each other like a claw
> about to pick something up, thinly bristled, each ending in a pale pad pricked with tiny holes. **From each of the three tips runs a
> shining silver thread**, and the three are drawn together before it and twisted into one bright cord, wound on a bone bobbin lying on
> the ground. The first try is seen from the side, the claw pointing left; the second from above at a slant, the three fingers open toward
> us like a flower. It must **not** look like: a thimble, a bell, a hat, a cone, a beehive, a whole spider, a bird's foot, a hand.

## Cutting them (Claude)

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=4x4 --inset=12 --trim --size=48 res://art_source/gemini/goods_icons/sheet_a.png res://assets/ui/goods_icons salt wine mead amber furs spices incense silverwork dyed_cloth glass walrus_ivory beeswax tin fine_linen hide_bundle seasoned_timber
    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=4x4 --inset=12 --trim --size=48 res://art_source/gemini/goods_icons/sheet_b.png res://assets/ui/goods_icons tin_rings silver_spoons wedding_chain bishops_ring hacked_silver tusk_trophy lords_banner chiefs_torque shiny_rubbish church_candlesticks true_gem childs_crown old_coins arm_ring kings_comb burial_mask
    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=4x4 --inset=12 --trim --size=48 res://art_source/gemini/goods_icons/sheet_c.png res://assets/ui/goods_icons wolf_pelts black_pelt warg_teeth dire_hide bristle_hide boar_tusks great_tusks iron_ridge silk_skein venom_gland silk_bolt spinneret gold_dust nest_wax queens_scent heart_nugget

**Sheets A, B and C are painted and in the game** (2026-12-22, as above, sheets B and C with `--inset=6` as they came at 1024 pixels;
C without `black_pelt` and `spinneret`: sheet D, `--grid=2x2`, "-" for the tries left out).

Then `--import`. The names are `Goods`' ids; a picture missing keeps the drawn icon.
