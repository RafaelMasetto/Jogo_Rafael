# The centaurs' barding, saddlebags and shoes: Gemini prompts (step 45b)

What a centaur wears on the horse's half, in the slots of `docs/centaur_gear.md`. **Seven pictures**: five bardings and the saddlebags, one a picture, worn by the man and the woman; then one sheet of ten icons.

| # | Saved as (`art_source/gemini/centaur/barding/`) | What |
|---|---|---|
| 1 | `padded_trapper` | Common: quilted linen, with a patch |
| 2 | `leather_barding` | Quality: oxblood leather boiled hard, in bands |
| 3 | `mail_trapper` | Professional: grey rings, one patch of new ones |
| 4 | `plate_barding` | Masterwork: bright steel, a fan of ridges on the rump |
| 5 | `the_fordkeeper` | Named: slate-dark steel with the river's line on it |
| 6 | `saddlebags` | two dark bags, a blue blanket, a copper pan |
| 7 | `icons` | ten icons, 5 by 2 |

**How it is made**: over the green mannequins, as the chest pieces (`centaur_gear_prompts.md`), whose first two came back right at the first try: on the grid, the mannequins untouched. The second attachment gives **the material** as it is already painted in the game, so
that a centaur in boiled leather above and below looks dressed by one armourer.

**The hem stops just under the belly**, on all of them, not at the knees as a real trapper's would: the piece is painted once, standing, and laid along the gallop, where the legs swing out in front and behind; cloth painted over a knee would stay hanging in the air.

**What to look at before keeping one**: the human halves bare green down to the waist (no shirt, no breastplate); the tail green and **outside** the piece; the legs green from just under the belly; nobody's near hand covered.

**To cut** (Claude, 45c): `tools/cut_centaur_gear.py` reads `centaur/barding/` too; `tools/import_centaurs.gd` lays it along the horse in the three moves (`tools/lay_barding.gd`; done 2026-12-24, all six right at the first try); drawn **under** the chest's layer, whose skirt falls over it.

<!-- paint-style: barding piece -->
> **The first attached picture redrawn exactly as it is**, pure white background: the same two figures in the same places and the same poses, block for
> block. They are mannequins of two centaurs, a man on the left and a woman on the right, flat silhouettes in two greens: bright green for the body,
> dark green for its outline and inner lines, seen three-quarters from above and facing the lower right.
>
> **Add only one thing, the same on both: what is described below, worn on the HORSE'S half of the body and nowhere else.** The human halves wear
> nothing: head, shoulders, chest, arms and hands stay bare flat green, down to the waist.
>
> The tail hangs outside, all of it, green and untouched. The near forearm and hand, on the left side of each human half, are in front of the thing: it passes behind them and never covers them.
>
> **The second attached picture is only for the MATERIAL**: how that stuff is drawn in this game, its colours, its light and its shade. **Nothing worn in it is to be painted**: no coat, no
> shirt, no breastplate, no trousers, no boots, no faces.
>
> **True pixel art, perfectly crisp**: every block is one flat colour, all blocks are one size, **exactly the size of the mannequins' own**, on the same
> grid. No half blocks, no blur, no gradients, no shades between two colours, no texture finer than a block; a small thing (a buckle, a rivet, a ring) is **one or two whole blocks, made
> simpler and never finer**. A dark outline one block thick; three to five flat tones; the light from the upper left, so the top of the back and of the rump is brightest and the flank darkens toward the hem.
>
> Nothing on the piece is green: no green tint, reflection or rim, and no white outline round it. Where it covers a mannequin the green does not show
> through; everywhere else the mannequins stay exactly as they are. Nobody rides a centaur: **no saddle, no stirrups, no reins, no bridle, no horse's head**. No ground, no shadow, no text, no other figure.

<!-- paint-style: lie of a barding -->
> **Where it lies**, the same for every piece of this set: it begins in a neat edge **round the waist, where the human belly becomes the horse**, with no gap; it goes
> back **over the withers, the back and the whole rump to the root of the tail**, and down over the horse's chest, its near shoulder, its flank and its near thigh. **The hem
> hangs only two or three blocks below the line of the belly**, all the way round: below it the four legs are bare green, whole, with their knees, hocks and hooves.
> The far legs show under the hem as they do in the first picture. **The tail hangs outside**, all of it, green and untouched. The near forearm and hand, on the left side of each
> human half, are **in front of the piece**: it passes behind them and never covers them.
>
> It follows the round of the horse: tight over the back and the rump, one block outside the green outline at the most, so that one still sees a strong small horse
> under it and not a box or a tent. The woman's horse is a little finer than the man's, and hers is cut to it.

## The bardings

### 1. `padded_trapper`

<!-- paint: art_source/gemini/centaur/barding/padded_trapper.png | attach: art_source/gemini/centaur/gear/refs/mannequins.png; art_source/gemini/centaur/gear/gambeson.png | prefix: Edit the first attached picture and give it back as a large, high-resolution image, 16:9. | note: the plainest of the set: a good one to try first -->
> [the barding piece above]
>
> [the lie of a barding above]
>
> The thing to add: **a padded trapper**, the cheapest armour a centaur can put on its horse's half: a thick quilted blanket cut to the body, sewn at home out of old linen and stuffed with rags and
> horsehair. The second picture's coat shows the stuff: **undyed off-white linen**, cream in the light, warm grey in the folds. But this is quilted in **broad diamonds**, five or six
> blocks from corner to corner, their lines one block of warm grey, each diamond a soft cushion a shade lighter at its middle, where the coat's quilting ran in upright lines.
>
> It is made of two halves, tied along the ridge of the back with **four small knotted tapes of brown cord**, a block or two each, and once more across the horse's chest. The hem is bound with a **strip of plain
> brown wool, one block wide**, and hangs a little uneven, heavier behind; it is stained tan with road dust along its lowest two blocks.
>
> What belongs to it alone: on the near flank, behind the hand, **one square patch of faded blue cloth, about six blocks wide, sewn on with big crooked stitches of brown thread**, where something once went
> through. The only colour on it, and the first thing one sees.
>
> Common, honest, homely, well worn. It must **not** look like: a knight's tournament caparison (no heraldry, no long skirts to the hooves, no bright silks), a bed quilt with a pattern, a carpet, a saddlecloth
> covering only the back, a sheep's fleece, or the second picture's coat worn by the man.

### 2. `leather_barding`

<!-- paint: art_source/gemini/centaur/barding/leather_barding.png | attach: art_source/gemini/centaur/gear/refs/mannequins.png; art_source/gemini/centaur/gear/refs/boiled_jack.png | prefix: Edit the first attached picture and give it back as a large, high-resolution image, 16:9. -->
> [the barding piece above]
>
> [the lie of a barding above]
>
> The thing to add: **a barding of boiled leather**, thick hide boiled in wax until it knocks like wood. The second picture's jack shows the stuff and its colour: a deep **oxblood brown-red** with a dull varnished shine, paler and
> scuffed along every edge. The sleeves and trousers there are not part of it.
>
> It is built of **five broad bands that run from the spine down the flank and round the rump, side by side from the withers to the tail, each one's back edge overlapping the next**, four or five blocks
> wide, with one dark line of shadow under each overlap and one lighter block-line along each rim. The bands are upright on the barrel and curve round with the rump. In front, on the horse's chest, a separate **breast piece of two
> level bands**, joined to the first one at the shoulder by a strap. The bands are laced to each other with **pale rawhide thongs**: a small cream stitch of one block, three to each join, in even rows. The hem is the
> bands' own rounded ends, a row of shallow scallops.
>
> What belongs to it alone: on the near side of the breast piece, just before the shoulder, **one round boss of brass, three blocks wide**, with a bright block at its upper left; a strap runs from it back under the near arm.
>
> Clean and well made, the work of a good harness-maker, dark and glossy against the cream of cloth and the grey of iron. It must **not** look like: a soft leather blanket or a sofa, plate armour painted red, a beetle or a
> lobster (no legs, no joints, no spikes), a saddle, a ribcage, or the second picture's jack worn by the man.

### 3. `mail_trapper`

<!-- paint: art_source/gemini/centaur/barding/mail_trapper.png | attach: art_source/gemini/centaur/gear/refs/mannequins.png; art_source/gemini/centaur/gear/chainmail.png | prefix: Edit the first attached picture and give it back as a large, high-resolution image, 16:9. -->
> [the barding piece above]
>
> [the lie of a barding above]
>
> The thing to add: **a mail trapper**, a whole cloth of riveted iron rings laid over the horse, the pride of a rider who can pay for forty thousand of them. The second picture's shirt shows the stuff exactly: **a fine even checker of
> single blocks, dull steel grey on darker iron**, with a cool blue-grey light. The shirt itself is not to be painted, nor its belt: the man and the woman are bare above the waist.
>
> It hangs like heavy wet cloth: **smooth and tight over the back and the rump**, where the grey is lightest; then falling straight, in **three or four soft upright folds** down the flank, each one a darker stripe two blocks wide in the
> checker. Along the ridge of the spine, from the waist to the tail, runs **a strap of dark brown leather two blocks wide**, to which the two halves are riveted, with a small iron rivet every fourth block. **The hem is cut in
> pointed teeth**, broad triangles four or five blocks wide, each edged with **a row of dulled brass rings**; they swing a little out of line with each other. Across the horse's chest it closes with two short dark straps, one above the other.
>
> What belongs to it alone: on the near flank, **a patch as wide as two hands where the rings are new**: clean, pale, almost silver, with a ragged edge against the old dark ones, where a lance once went in and somebody mended it with
> better iron than he had found there.
>
> Professional, heavy, cared for, long in use. It must **not** look like: a knitted blanket, fish or dragon scales, one smooth grey sheet, shining silver all over, a net one can see the horse through, or a shirt on the human half.

### 4. `plate_barding`

<!-- paint: art_source/gemini/centaur/barding/plate_barding.png | attach: art_source/gemini/centaur/gear/refs/mannequins.png; art_source/gemini/centaur/gear/refs/full_plate.png | prefix: Edit the first attached picture and give it back as a large, high-resolution image, 16:9. -->
> [the barding piece above]
>
> [the lie of a barding above]
>
> The thing to add: **a barding of plate**, a great armourer's masterpiece, made to go with the second picture's harness: the same **mirror-bright silver steel**, white streaks where the light falls from the upper left, dark blue-grey in the
> hollows, and **a thin brass edge along every plate's rim**. That harness itself is not to be painted: the man and the woman are bare above the waist.
>
> It is made of **four great plates, each a broad smooth shape one can tell from the others at a glance**, and between them, in gaps two blocks wide, a dark line of mail:
> **the breast**, a rounded prow over the horse's chest with a strong ridge down its middle, its lower edge turned outward; **the shoulder**, one big smooth rounded plate behind it, over the top of the near foreleg; **the flank**, a
> long plate along the barrel with one level crease from end to end, cut away in a shallow curve where the near hand hangs; and **the rump**, one great dome over the whole hindquarters. Along the spine the two sides meet under a narrow raised rib of steel with
> brass rivets, one block each, every third block.
>
> What belongs to it alone: the dome of the rump is beaten into **a fan of six ridges that spread from one point beside the root of the tail** forward and down to its rim, bright on one side and dark on the other, each two or three blocks wide at the rim. At
> the point where they meet sits **one small brass boss**.
>
> Masterwork: hard, clean, costly, and heavy to look at: this centaur will not be quick. It must **not** look like: fantasy armour (no spikes, no wings, no skulls, no horns, no glowing lines), a robot or a machine, a barrel with hoops,
> a turtle's shell, a parade barding covered in engraving, white cloth, or a suit on the human half.

### 5. `the_fordkeeper`

<!-- paint: art_source/gemini/centaur/barding/the_fordkeeper.png | attach: art_source/gemini/centaur/gear/refs/mannequins.png; art_source/gemini/centaur/gear/refs/full_plate.png | prefix: Edit the first attached picture and give it back as a large, high-resolution image, 16:9. | note: a famous old piece: it must not come out as the bright plate barding in blue -->
> [the barding piece above]
>
> [the lie of a barding above]
>
> The thing to add: **The Fordkeeper**, a famous old barding with a story: it was made for a mare of the eastern steppe who stood in a ford for a day and a night, alone, while her herd crossed behind her. The river left its line on the steel,
> and no smith has been able to polish it out.
>
> From the second picture take only how plate is shaded: broad smooth shapes, one highlight, hard edges. **The colour is another: steel as dark as wet slate**, blue-black in the shade, slate grey in the light, with thin cold highlights and no mirror anywhere. No brass
> edges. And it is built otherwise than a knight's: **long narrow plates laid level, one below another**, five rows from the spine to the hem, each three or four blocks high, overlapping downward, running without
> a break from the horse's chest along the flank and round the rump. The ends of the plates are riveted at the breast with a double row of dull iron rivets, one block each.
>
> What belongs to it alone, and what everybody knows it by: **the water line. The lowest two rows are another colour: rust brown and ochre, mottled, matt**, and they end above in **one perfectly level line that runs straight across all of it**, from the chest to the tail,
> across plates and rivets, whatever way the plates curve. Above the line dark slate, below it river rust. Over the line, on the near side of the rump, is riveted **a small heron of pale worn bronze, standing on one leg in the water, six or seven blocks
> high**: a long neck, a long beak pointing to the right, one thin leg going down to touch the line. In the edge of the top row at the shoulder there are three notches, where axes fell.
>
> Old, quiet and dangerous, mended often and never made pretty. It must **not** look like: the bright silver barding in another colour, a boat or a barrel, neglected scrap iron (it is oiled and cared for: only the river's part is brown), a painted
> stripe of heraldry, something burning, or something magic (no glow, no runes, no water running).

## The saddlebags

### 6. `saddlebags`

<!-- paint: art_source/gemini/centaur/barding/saddlebags.png | attach: art_source/gemini/centaur/gear/refs/mannequins.png; art_source/gemini/centaur/gear/refs/leather_armor.png | prefix: Edit the first attached picture and give it back as a large, high-resolution image, 16:9. | note: this one leaves most of the horse bare -->
> [the barding piece above]
>
> **It is no armour, and most of the horse stays bare flat green**: the chest, the shoulder, the belly, the whole rump, the thigh and the four legs.
>
> The thing to add: **a pair of saddlebags** thrown over the horse's back behind the human half, halfway between the waist and the rump, as a travelling centaur packs itself. The second picture shows how leather is drawn; the bags are **much darker, a nearly black
> walnut brown**, so that they stand out on a tan horse.
>
> The **near bag** hangs on the flank, whole and plain to see: a deep square pouch some ten blocks wide and nine high, bulging, its lower corners round and rubbed pale, with a broad flap over its upper half closed by **two straps with small iron buckles**, one block each. Of the
> **far bag** only the top shows, as a low hump beyond the spine. A wide band of the same leather joins them over the back, and **one girth strap, two blocks wide**, goes down from it round the belly behind the near foreleg; a second, thinner one runs back along the flank and round
> under the root of the tail, so that nothing slides forward at a gallop.
>
> On top, across the back, lies **a rolled blanket of faded blue wool**, a thick roll four blocks high with two brown straps round it, its near end showing the spiral of the roll. What belongs to it alone: tied to the near bag's side by a bit of cord hangs **a small dented copper
> pan, four blocks across**, warm orange with one bright block, its bottom to us.
>
> Practical, full, a little too full, everything tied twice. It must **not** look like: a saddle or a seat (nobody sits there), a modern rucksack or a leather briefcase (no zips, no steel clips), a pack mule's mountain of goods, a barding, a second small animal
> on its back.

## The icons

Ten, five by two: the bardings from cheap to priceless, then the saddlebags and the four shoes. Cut to `assets/ui/item_icons/<id>.png` (32 by 32), as the gloves. **At that size the outline is all one sees**, so each barding stands on its rest with a shape of its own.

### 7. `icons`

<!-- paint: art_source/gemini/centaur/barding/icons.png | attach: art_source/gemini/armor/sheet_a.png; art_source/gemini/armor/sheet_b.png | prefix: Create an image, wide 5:2, in exactly the same style as the attached sheets. | grid: 5x2 -->
> A sheet of item icons for a grim, low-fantasy mercenary game, arranged as **an exact grid of 5 columns and 2 rows of equal square cells** separated by thin near-black lines. Each cell holds one object, centred, with a margin all round, on a plain very dark charcoal
> background that reaches every edge of its cell. Painted style, that of the two attached sheets: bold, simple silhouettes that read at 32 pixels, a dark outline around each object, detailed but restrained shading, a clear light side and shadow
> side, lit by warm firelight from the upper left. No text, no letters, no numbers, no runes, no frames inside the cells, no glow, no sparkles. **No people, no hands, no horse and no centaur anywhere**, not a head, not a leg, not a tail: only the
> things. Copy nothing that is on the attached sheets but the way it is painted.
>
> **Row 1: five bardings, the armour for a horse's body, from cheap (left) to priceless (right).** Each is **laid over an armourer's rest: a short, thick, round log of plain wood, lying level on four low splayed legs**, seen from its right side and a little from
> above; the piece lies over the log as it would over a horse's back and hangs down on our side to just above the rest's feet, its front to the right. The log's round end shows at the left, so that one sees it is wood. Nothing
> hangs in the air. The five must be told apart by their outlines and colours alone:
>
> 1. **A padded trapper**: a thick quilted blanket of undyed off-white linen, sewn in big soft diamonds, bulging, its hem sagging and uneven and bound in brown wool; two knotted tapes along the top; in the middle of the side **one square patch of faded blue cloth**
>    with big crooked stitches. Outline: soft and lumpy. Colour: cream and one square of blue. It must not look like a pillow or a bed.
> 2. **A barding of boiled leather**: five hard, broad upright bands of glossy oxblood brown-red leather, each overlapping the next, laced with cream rawhide, the hem a row of round scallops, a round brass boss at the front. Outline: ribbed on top, scalloped
>    below. Colour: dark red-brown and one spot of brass. It must not look like a beetle, a barrel or a roast.
> 3. **A mail trapper**: a heavy cloth of grey iron rings falling in three straight folds, a dark leather strap along the top, **the hem cut in long pointed teeth** edged with brass rings; on the side one patch of new, almost silver rings. Outline: smooth on
>    top, sharp teeth below. Colour: iron grey and thin brass. It must not look like a fishing net or a curtain.
> 4. **A barding of plate**: mirror-bright silver steel edged with brass: a rounded breastplate for a horse at the right, jutting forward to a ridge, a long smooth flank plate in the middle, and at the left a great dome beaten into **a fan of six
>    ridges** round a small brass boss. Outline: two swelling curves with a waist between them. Colour: white silver and brass. It must not look like a man's breastplate, a seashell or a teapot.
> 5. **The Fordkeeper**: old plate as dark as wet slate, in five long, narrow, level plates one below another, notched along the top edge by axes; **the lowest third is matt river rust, brown and ochre, ending in one perfectly level line**; above that line stands
>    a small heron of pale bronze on one leg. Outline: long, low and plain. Colour: blue-black over rust, one pale bird. The most precious of the row, and the darkest. It must not look like a boat.
>
> **Row 2: five things for the road.** The four horseshoes are each **one single shoe standing upright, seen straight from the front, its open end down**, filling most of the cell (the spiked one alone is turned a little), and each is forged by hand, never a smooth modern one, never golden, never a
> lucky charm with a ribbon:
>
> 6. **Saddlebags**: two deep, bulging pouches of nearly black walnut leather joined by a wide band, laid over the same wooden rest, the near one whole, with a flap and two iron buckles; a **rolled blanket of faded blue wool** tied on top, and a small dented **copper pan**
>    hanging from a cord. It must not look like a rucksack, a briefcase or a saddle.
> 7. **A plain shoe**: a simple curved bar of dull grey-brown iron, of even width, worn thin and shiny at the toe, seven square nail holes, one of them with its nail still in it, bent. Ordinary, a little rusty. The plainest thing on the sheet.
> 8. **A light shoe**: the same shape but **half as wide, a slim, clean ring of pale polished steel**, open wider at the bottom, with a fine groove running all the way round it and six tiny nails; one can see how little it weighs. Colour: pale silver
>    grey with a cold **blue** shine. It must not look like a bracelet, a torc or a letter.
> 9. **A spiked shoe**: a sturdy dark iron shoe turned three-quarters to the left, so that one sees its underside, from which stand **four short, thick, square iron spikes, two at the toe and one at each heel**, their points filed bright; bits of ochre **clay and a blade of dry
>    grass** are stuck between them. Colour: black iron, four bright points. It must not look like a crown, a trap or a dog's collar.
> 10. **A war shoe**: the heaviest: **a shoe twice as broad as the plain one, with a thick ridged iron plate closing the upper half of its opening**, its front edge sharpened and dented, big round-headed nails like a shield's all round, and an old dark red
>     stain dried in the ridges. Colour: black iron and dull **dark red**. It must not look like a shield, a helmet, a face or a door knocker.

Cut (Claude): `tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=5x2 --inset=12 --trim --size=32 res://art_source/gemini/centaur/barding/icons.jpeg res://assets/ui/item_icons
padded_trapper leather_barding mail_trapper plate_barding the_fordkeeper saddlebags plain_shoes light_shoes spiked_shoes war_shoes`.
