# Weapons: Gemini prompts (the still pictures the figures hold and the market shows)

The owner, 2026-12-17: weapons are painted in Gemini from now on, not PixelLab. The game draws **one picture per weapon**:
upright, the grip at the bottom, about 25 to 60 px tall (`assets/units/weapons/<name>.png`, `Paperdoll._weapon`). The figure
holds it level in the near hand, pointing at the enemy (the picture turned a quarter clockwise: its top points right), or
upright in the far hand for a bow; the market and the company show it as the item's icon. PixelLab made the first 26 as
8-direction objects, but the game only ever used one view; and since step 25 the attacks are painted in Gemini, so a sword
painted in Gemini now looks like the sword that swings.

About 75 weapons still borrow another weapon's picture, recoloured (`"art_tint"`: iron, fine, gilded); each gets its own
here, a sheet at a time. A weapon with a picture of its own gets `"picture": "<id>"` in `GameData.WEAPONS`; its attack keeps
the borrowed `"art"`, whose painted frames the figures already have.

**Start with sheet A as the test.** Claude cuts it and puts it beside the PixelLab pictures; only when the owner likes how
they read in a battle, paint sheet B and the faction sheets (written once A is approved).

## How to paint a sheet

A new Gemini chat, Hydrogen, thinking on High. Attach `art_source/pixellab/previews/weapons.png` (the PixelLab weapons: the
scale of detail, the upright pose, which way each kind faces), and for every sheet after A the sheet A that was kept as well
(the style). Paste the sheet's prompt as it is.

Save the sheet as `art_source/gemini/weapons/sheet_a.png` (`sheet_b.png`...; a second try `sheet_a_2.png`). PNG is best;
JPEG or WebP do too.

**Tips for Gemini**
- If the background is not a flat bright green: *"The same sheet on a flat pure chroma green background, #00FF00, the same
  green everywhere, no shadow, no gradient."*
- If a weapon is tilted, lying down or upside down: *"Redraw weapon N standing straight up, the grip at the bottom."* (a
  little tilt is fine: the cutting tool stands it up).
- If it writes names or numbers: *"The same sheet with no text, letters or numbers anywhere."*
- If two weapons touch or overlap: *"The same sheet with clear green space around every weapon."*
- If one weapon is wrong, ask for that one again by its number (left to right, top row first).

**Sheets B to H are painted and in the game** (2026-12-19, 68 weapons, each now `"picture": "<id>"` with no borrowed
picture or tint; the commands as written under each sheet, with three changes): the seven mauls of sheet C cut a little
less widened (`:1.15`, their heads are broad blocks already); the three javelins of sheet G more (`javelin:34:2.2
barbed_javelin:36:2 angon:40:2`: at 1.4 their narrow heads vanished into the shafts); every sheet read upright and the
right way round, so no `--flip` or `--mirror`. The war maul's picture, enlarged ten times, is
`art_source/gemini/figures/refs/maul.png` for the figures' maul sheets; the game's `maul.png` (the art the figures swing)
waits until those sheets are painted.

## What Claude does with a sheet

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_weapon_sheet.gd -- --rows=2 --keep-tilt=battle_axe,dane_axe --preview=art_source/gemini/weapons/sheet_a_preview.png art_source/gemini/weapons/sheet_a.jpeg - broadsword:27 knights_sword:30 rondel_dagger:15 battle_axe:21 morning_star:23:1.15 war_spear:46 partisan:48 dane_axe:40 longbow:40 war_bow:42 arbalest:26:1
```

**Sheet A is painted and in the game** (2026-12-17, the command above as it was run): the two axes kept as painted (their
heads made the tool turn them 9 to 10 degrees), the morning star and the arbalest less widened (a round ball, a bow), the
plain sword left out (`-`): it was the yardstick, and its PixelLab picture stays until the owner says otherwise. The first cut
was too thin and faint (slender blades 2 px wide, the painted outline lost when shrunk): the tool now widens the weapons and
draws a 1 px outline round them. Then cut again shorter (the owner: "a wee bit too huge for the characters"): the
heights had been the borrowed pictures', which are oversized themselves (a 32 px sword beside a 45 px man is 1.3 m). **The
lengths now**: a pixel is about 4 cm (the human man is 45 px tall, about 1.8 m), and a weapon is drawn about a sixth
longer than true, to read: a sword 27 to 30 px, a dagger 15, a one-handed axe or mace 21 to 23, a crossbow 26, a two-handed
axe 40, a bow 40 to 42 (about the archer's height), a spear 46 to 48 (a little taller than its bearer). Use these for the
next sheets.

The tool clears the green, finds the weapons left to right and row by row, stands each one up, shrinks it to its height in
the game's pixels (the number after the name), darkens its edge into an outline, and writes `assets/units/weapons/<id>.png`;
the preview shows each beside the picture it replaces. Then `--headless --import`, `"picture"` in `GameData.WEAPONS`, and the
tests. Options for a weapon that came out wrong: `--flip=` (painted upside down), `--mirror=` (an axe's bit or a bow's string
on the wrong side), `--keep-tilt=` (an axe whose heavy head made the tool turn it).

## The style (the same in every prompt)

Every weapon is shrunk to 25 to 60 pixels tall, so what matters is **a clear silhouette and big shapes**: a blade's outline,
a guard's width, an axe's bit, the colour of a grip. Fine engraving vanishes; a red tassel, a brass pommel, a bright edge band
or a dark wrapped grip stays. Every weapon faces the same way as the PixelLab ones: **an axe's bit on the LEFT of its haft, a
bow's string on the RIGHT with the bow's belly bulging left, a crossbow's bow at the TOP and its stock's butt at the bottom**.

## Sheet A: the masterwork and late weapons of the markets (the test)

Twelve weapons sold in the cities and castles from Hard times on, and carried by deadly and legendary warbands. Today they are
the common pictures in bright steel. Row 1 the one-handed ones, row 2 the long ones. The first (the plain sword) is the one
weapon everyone sees: a yardstick to set against its PixelLab picture.

> Create an image, 16:9, on a flat pure chroma green background (#00FF00, the same green everywhere): a game sprite sheet of
> twelve medieval weapons in crisp pixel art with a dark outline, in two rows of six, each weapon standing perfectly straight
> up, seen flat from the side, the grip or butt at the bottom and the point or head at the top, every weapon alone with clear
> green space all round it, none touching another; the long ones in row 2 drawn longer than the short ones in row 1, at their
> true lengths beside each other. Draw them like the attached weapons: the same upright pose, the same chunky pixel art with
> few colours and a dark outline, the same muted, worn, grimdark palette, but bigger and with more care, as weapons a
> smith would be proud of. Every axe has its bit on the left of the haft; every bow its string on the right and its belly
> bulging to the left; the crossbow stands with its bow at the top and its stock's butt at the bottom. No hands, no
> belts, no scabbards, no shadows, no ground, no text, no numbers, no grid lines. Twelve weapons, each unlike every other:
>
> Row 1, left to right:
> 1. A plain soldier's arming sword, the first sword a mercenary buys: a straight double-edged blade of dull grey steel
>    with nicks along both edges and a shallow fuller, a simple straight iron crossguard a little rusty at its square ends, a
>    grip of dark brown leather cord wound tight and frayed near the guard, and a plain round iron pommel. Honest, worn,
>    nothing gilded.
> 2. A broadsword of quality steel: a wider blade than the plain sword, bright and clean, with a deep fuller running down two
>    thirds of it, its edges sharp and unchipped; a crossguard whose two arms curve gently down toward the blade; a grip of
>    oxblood-red leather over cords that make three raised ribs; a heavy wheel-shaped pommel of blackened steel with a bright
>    polished rim.
> 3. A knight's sword, long and slender, a smith's masterpiece: a long tapering blade, light grey and mirror-bright, with a
>    narrow fuller and a small inlaid brass cross just below the guard (the smith's mark); a long straight crossguard with
>    flared fish-tail ends; a grip bound in twisted silver-grey wire; a pommel shaped like a brazil nut, of polished steel. It
>    is the longest of row 1 and the most elegant.
> 4. A rondel dagger: a stiff, narrow blade of square section that tapers to a needle point for the gaps in plate, dark
>    blue-grey steel with a bright ridge down the middle; a flat round disc for a guard and another flat round disc for a
>    pommel, both of dark iron, the hand's place between them on a grip of pale ash wood wrapped with a black leather strap.
>    The shortest weapon of the sheet.
> 5. A one-handed battle axe with a bearded bit: a short haft of dark oiled ash with a leather strip wound around its lower
>    third for the grip; at its top, on the LEFT side of the haft, a steel bit whose lower edge hooks down far along the haft
>    (the beard), its cutting edge a bright band of polished steel against the darker forged body; two iron straps (langets)
>    riveted down the haft below the head; a short square iron spike sticking out on the right side opposite the bit.
> 6. A morning star: a heavy round ball of dark iron studded with eight short pyramid spikes in a ring and one on top, on a
>    straight steel haft as long as a forearm, a grip of brown leather with a looped leather wrist-thong hanging from the
>    bottom, and a small iron collar where the haft meets the ball. Dull, heavy, scratched; no chain.
>
> Row 2, left to right:
> 7. A war spear: a long thick shaft of pale ash, straight and smooth, with a dark iron butt-cap at the bottom; at the top a
>    broad leaf-shaped steel head as long as a hand and a half, with a raised middle ridge, and just below the head two small
>    square lugs sticking out to each side to stop a blade sliding down; a band of red-brown leather wound around the shaft
>    where the hands go.
> 8. A partisan: a long black-stained ash pole with iron studs in a spiral near the bottom and a pointed iron butt-spike;
>    at its top a big, broad, flat triangular blade, and at the base of the blade two large curved wings sweeping up and out
>    on both sides like the horns of a crescent moon, all of bright steel with an etched dark line along the middle; a
>    bushy tassel of red horsehair tied where the blade meets the pole. Unmistakably not the war spear: its head is twice as
>    wide, with those big upswept wings and the red tassel.
> 9. A Dane axe: a very long, slim haft of pale ash with a slight curve, as tall as a man, wrapped in dark leather only at the
>    bottom; at its top, on the LEFT side of the haft, a thin, wide crescent bit far taller than the socket that holds it, its
>    curved edge a bright line of steel, the rest dark grey with a pattern of hammer marks; the bit's top corner curls up and
>    its lower corner sweeps down in a long beard. Long and elegant, made for both hands.
> 10. A longbow of plain elm: a tall straight stave, pale honey-yellow, thick in the middle and thinning to both tips, a grip
>     of plain brown leather at its middle, and simple notched tips; strung, the string a thin pale line on the RIGHT, the
>     wood's belly bulging gently to the LEFT. Plain, light-coloured, a working bow.
> 11. A war bow of yew, taller and thicker than the longbow: its belly the deep orange-brown of heartwood and its back the
>     pale cream of sapwood, so the stave shows two colours side by side; tips capped with black horn nocks; a grip bound in
>     red-dyed linen; strung tight, the string dark on the RIGHT, the belly bulging to the LEFT. Dark, heavy, a bow few men can
>     draw.
> 12. An arbalest, standing on its butt: at the TOP a short, thick bow of dark steel (the prod) with a steel stirrup loop
>     above it for the foot; below it a long, heavy stock of dark walnut with iron bands, a thick twisted string drawn back
>     across the stock to the trigger nut; at the BOTTOM of the stock a windlass of two iron crank handles and a small wheel
>     with coiled cord. Heavy, iron-bound, a siege weapon carried by one man.

## Sheet B: the named weapons (seven, after A)

The seven named weapons of step 23c, one of each in the world, found in the late lairs' hoards and on the late chiefs. Today
they are common pictures, gilded. One row, on magenta (the bell's green patina would go with a green background). Cut with `--rows=1 --key=magenta ... mercy_of_saint_ilse:30 the_toll_taker:40
the_long_answer:48 herons_neck:42 bell_of_the_barrow:23:1.15 the_last_word:15 the_magistrate:26:1`. Attach the sheet A kept too.

> Create an image, 16:9, on a flat pure magenta background (#FF00FF, the same magenta everywhere): a game sprite sheet of
> seven legendary medieval weapons in one row, in crisp pixel art with a dark outline, in exactly the style of the first
> attached sheet (the same chunky pixel art, the same upright pose, the same outline and palette), each weapon standing
> perfectly straight up, seen flat from the side, the grip or butt at the bottom, alone with clear magenta space all round it;
> the long ones drawn longer, at their true lengths beside each other. Every axe has its bit on the left of the haft; the bow
> its string on the right and its belly bulging to the left; the crossbow its bow at the top and its stock's butt at the
> bottom. No hands, no shadows, no ground, no text, no numbers, no grid lines. Each is famous, old and unlike any other weapon:
>
> 1. Mercy of Saint Ilse, a temple sword: a long slim blade of pale silvery steel, almost white, etched from guard to point
>    with tiny dark lines of writing (the names of the spared: at this size a fine dark stripe down the blade); a crossguard
>    shaped like two open hands, palms up, in old gold; a grip wound in white cord gone ivory with age; a round pommel of
>    clear blue glass set in gold, like a drop of water. Holy and gentle, the palest weapon of the sheet.
> 2. The Toll-taker, a huge two-handed orc axe: a thick crooked haft of black wood, and hammered into it all the way up, in
>    crowded rows, hundreds of little coins of copper, silver and green-stained bronze, so the haft glitters with them; at the
>    top, on the LEFT of the haft, a bit as wide as a man's chest, of dark pitted iron with a ragged bright edge, rough and
>    brutal; a dirty red rag knotted below the head. Ugly, heavy, rich.
> 3. The Long Answer, a winged spear: a long pole of black ash, polished, with three bands of dull gold along it and a gold
>    butt-cap; at the top a long narrow blade of dark blued steel, with two short straight wings below it like a cross, and a
>    small black-and-gold pennant knotted under the wings, hanging still. Tall, severe, a lord's weapon: dark and gold only.
> 4. Heron's Neck, a pale bow: a very thin, very tall bow of bleached wood, pale grey-white like driftwood, with a long, gentle
>    double curve like a heron's neck; its tips carved as small heron heads with long beaks; a grip wound in grey feathers and
>    cord; strung with a thin grey string on the RIGHT, the belly bulging to the LEFT. The lightest, slimmest weapon of the
>    sheet.
> 5. Bell of the Barrow, a mace: a heavy head cast in green-brown temple bronze in the shape of a small bell, with flanges
>    standing out from it like the bell's ribs and a green patina in its hollows; on a straight iron haft wound with black
>    leather, ending in a little bronze knob. It should look like a bell made into a weapon.
> 6. The Last Word, a slim rondel dagger: a thin needle blade of dark steel with a gilded line down its middle; a gilded disc
>    for a guard and another gilded disc for a pommel, both engraved with a crown; a grip of black wood with gold wire wound
>    in a spiral. Small, rich, quiet, the shortest weapon of the sheet.
> 7. The Magistrate, a crossbow, standing on its butt: at the TOP a slim steel bow polished bright, with a steel stirrup above
>    it; the stock of dark red-brown wood, inlaid along its side with a large round seal of white bone carved with a pair of
>    scales; brass fittings and a brass trigger; the string drawn back. Neat, precise, expensive, a judge's weapon, not a
>    soldier's.

## Sheet C: the mauls (seven: three man-made, four orc; the war maul is the maul the figures swing)

Written 2026-12-18 for the 12-frame sheets' maul (the plan's sheet 12, `figures_12frame_plan.md`), with the man-made mauls
the owner asked for the same day (a low, a mid and a high tier: the mallet, the war maul, the knight's maul, in
`GameData.WEAPONS`) beside the four two-handed orc maces (the orc maul, the iron-shod maul, the ram's-head maul, the
Gatebreaker). All seven borrow the war axe's frames and the war hammer's picture today. Each gets its own picture here;
**the second, the war maul, is also the maul every figure swings** (the art `maul`: `assets/units/weapons/maul.png` and
`art_source/gemini/figures/refs/maul.png`, the others tinted from it as today: the plainest, made by men, it reads right in
anyone's hands). One row, on green, after sheet A (attach it, as the style). Cut with `--rows=1 --keep-tilt=orc_rams_head_maul
... mallet:38 war_maul:40 knights_maul:41 orc_maul:40 orc_iron_maul:40 orc_rams_head_maul:41 orc_gatebreaker:43` (a
two-handed maul as long as a two-handed axe). A maul's head is a block set crossways on the haft's top, its two ends the
striking faces: the head is wider than it is tall, standing out to both sides of the haft, unlike an axe's bit on one side.

**Brought up to step 33c** (2026-12-19): the three man-made mauls are now three grades of the two-handed blunt path,
**mallet (Common) → war maul (Quality) → great hammer (Professional, sheet E) → knight's maul (Masterwork) → Anvil-Song
(Named, sheet H)**, and the orc mauls a line of their own (the orc maul Common, the iron-shod maul Quality, the ram's-head
maul Professional, the Gatebreaker Masterwork). So each must read as a clear step above the one before; and the knight's
maul, which once had a toothed face and a spike, would now be the great hammer's twin (a toothed face and a crow's beak):
it is rewritten below as a fluted, flanged steel head with no beak and no teeth, the great hammer's step up and nothing
like it.

> Create an image, 16:9, on a flat pure chroma green background (#00FF00, the same green everywhere): a game sprite sheet of
> seven great two-handed mauls in one row, in crisp pixel art with a dark outline, in exactly the style of the attached
> sheet (the same chunky pixel art, the same upright pose, the same outline and palette), each maul standing perfectly
> straight up, seen flat from the side, the butt of the haft at the bottom and the head at the top, alone with clear green
> space all round it, none touching another, all seven about the same height, each as tall as a man to his shoulder. Each
> head is a heavy block set CROSSWAYS on the top of the haft, standing out to BOTH sides of it, wider than it is tall, its
> two ends the flat striking faces: never an axe's blade on one side, never a ball, never a pick's beak. The first three
> are made by men and are three grades of one path, each a plain step above the one before: a cheap village tool, a sound
> town-forged weapon, a master's showpiece; the last four by orcs, brutal, crude, dark iron and dark wood, and they too climb
> from a crude club to a warchief's treasure. No hands, no shadows, no ground, no text, no numbers, no grid lines. Seven
> mauls, each unlike every other:
>
> 1. The mallet, a farmer's tool, the cheapest of the seven: a haft of plain pale ash, straight and smooth, a little
>    shorter than the others, with no wrapping at all, only the wood darkened by sweaty hands near its bottom; at its top,
>    crossways, a great barrel-shaped head of pale grey-brown elm wood, round in section, as thick as a man's thigh, its two
>    ends flat and bruised dark from driving fence posts, a hairline crack running along it, a thin rusty iron hoop shrunk
>    round each end to stop it splitting. No iron but the hoops: wood, honest, cheap, a little battered.
> 2. The war maul, a soldier's weapon from a town forge, clearly a step up from the mallet: a straight haft of dark oiled
>    ash, wrapped in brown leather where the hands go and fitted with two iron straps riveted down its upper part; at its
>    top, crossways, a block of dark grey forged iron, square in section, as long as a forearm, its edges bevelled, its two
>    ends flat square striking faces worn a little bright. Plain, solid, clean, well made but undecorated: iron and leather,
>    nothing shiny but the worn faces.
> 3. The knight's maul, a master's piece, the finest of the three men's mauls by far: a haft of black-stained ash banded
>    every hand's width with a ring of mirror-bright steel and ending in a pointed steel butt-cap, a grip of oxblood-red
>    leather bound with brass wire; at its top, crossways, a long head of polished steel shaped like a short thick column
>    lying on its side, its sides cut into six deep flutes running end to end so it catches the light in bright and dark
>    stripes, its two ends broad round faces, each ringed by a raised rim of brass; a small square brass plate on the head's
>    middle, stamped with the maker's mark. Symmetrical, gleaming, both ends the same: no teeth on its faces, no beak, no
>    spike (that is the great hammer, a grade below). Bright, precise, expensive.
> 4. The orc maul, the plainest of the orcs': a long straight haft of pale ash, scarred and greasy, wrapped at its bottom in
>    a strip of grubby brown leather tied off with cord; at its top, crossways, a stump of dark knotted hardwood the size of a
>    man's head, roughly round in section, its two ends sawn flat and split with old cracks, bound near each end by a rough
>    band of black iron hammered tight and nailed through with three square nails. Ugly and honest: the club of a strong arm.
> 5. The iron-shod maul, the orcs' step up: a haft of dark brown ash with two long iron straps riveted down its upper third;
>    at its top, crossways, a block of black iron the size of a head, rough-cast and pitted, its edges uneven, its two ends
>    flat striking faces scarred with dents; a thick crude iron collar where the haft goes through the block, its rivets
>    standing out. Squarer and heavier than the orc maul, all iron at the head, but cruder than the man-made war maul.
> 6. The ram's-head maul, a veteran orc's pride: a haft of black-stained wood wound in a spiral with thick dark leather; at
>    its top a head cast in dull dark bronze in the shape of a ram's skull seen from the side, its broad brow the striking
>    face on the RIGHT end and the back of the skull the other face on the LEFT, a great ridged horn curling round and down
>    on each side of the skull, the empty eye socket a deep black hole, the bronze green-black in the hollows. Unmistakably
>    a skull.
> 7. The Gatebreaker, a warchief's maul, the top of the orcs' line: the longest and heaviest of the seven, its haft thick
>    and black, banded every hand's width with a ring of dull gold; at its top, crossways, a huge iron cylinder like the head
>    of a battering ram, as wide as a man's shoulders, studded all round with rows of square rivets, its two flat ends ringed
>    with gilded bands, a short thick chain hanging from its middle with three big yellowed teeth threaded on it. Grand,
>    gilded, brutal: a weapon that broke a castle's gate. Rough and riveted where the knight's maul is smooth and fluted.

**Cut 2026-12-19**: the seven have their own `"picture"`, and the war maul's is `art_source/gemini/figures/refs/maul.png`.
**Still to do, once the figures' maul sheets are baked**: copy it to `assets/units/weapons/maul.png` and give the mauls
`"art": "maul"` (each keeping its tint), and then the figures' maul sheets (`figures_12_elf_female.md`, sheets 9a and 9b) can be painted. Before switching
the art, Claude checks what the sets without maul frames (every set but the elf woman's, for now) would play with it
(`Paperdoll.attack_clips` falls back clip by clip), and keeps the war axe's art for them if they would lose their swing.

## Sheets D to H: the weapons of step 33c (52, written 2026-12-18)

Step 33c gave every weapon type a path through five grades (`docs/todo.md`, step 33): 52 new weapons, borrowing another
weapon's picture tinted by grade today (iron, plain, steel, fine, gilded). Each gets its own here, in five sheets: **D** the
blades, **E** the axes, maces and flails and the big two-handers, **F** the spears and polearms, **G** the thrown weapons
and a crossbow, **H** the eleven named weapons. Paint them in that order, each in a new chat, attaching sheet A (the style)
and `art_source/pixellab/previews/weapons.png` as for every sheet. The grades must read at a glance: a **Common** weapon
is plain, rough, cheap (iron, wood, cord, a little rust); a **Quality** one clean and well made; a **Professional** one a
soldier's pride, bright steel and good leather; a **Masterwork** one a master's, mirror-bright with a mark of the maker; a
**Named** one old and famous, each with its own story.

**How a flail stands** (sheets E and H): there is no upright flail without a stiff chain, so the prompts ask for the
chain drawn **straight up** above the handle, link on link, with the head at the very top, as if frozen at the top of a
swing. The cutting tool then stands it like any weapon.

**When a sheet is cut**: Claude gives each weapon `"picture": "<id>"` in `GameData.WEAPONS` (taking off its borrowed
`"picture"` and `"picture_tint"`; the `"art"` and `"art_tint"` the figures swing stay), imports, and runs the tests.

### Sheet D: the blades (twelve)

Row 1 the one-handed blades, row 2 the two-handed ones. Cut with `--rows=2 ... chopper:21 falchion:27 grand_messer:30
arming_sword:28 seax:18 stiletto:16 longsword:34 bastard_sword:36 zweihander:42 butchers_great_cleaver:36
great_cleaver:38 war_knife:38`.

> Create an image, 16:9, on a flat pure chroma green background (#00FF00, the same green everywhere): a game sprite sheet of
> twelve medieval blades in crisp pixel art with a dark outline, in two rows of six, in exactly the style of the first
> attached sheet (the same chunky pixel art, the same upright pose, the same outline and the same muted, worn, grimdark
> palette), each blade standing perfectly straight up, seen flat from the side, the grip at the bottom and the point or the
> blade's end at the top, every one alone with clear green space all round it, none touching another; the two-handed ones
> in row 2 drawn longer than the one-handed ones in row 1, at their true lengths beside each other. Single-edged blades
> have their edge on the LEFT and their thick back on the RIGHT. No hands, no belts, no scabbards, no shadows, no ground, no
> text, no numbers, no grid lines. Twelve blades, each unlike every other:
>
> Row 1, left to right:
> 1. A chopper, a heavy butcher's blade made into a weapon: a short, deep, almost square blade of dark grey iron, much taller
>    than it is long, its edge on the LEFT straight and chipped, its back on the RIGHT as thick as a thumb and black with old
>    grease, a round hole punched through its upper corner for hanging it on a hook; a short grip of two pale wooden slabs
>    held by three big brass rivets, the wood stained dark. Brutal and squat, a kitchen tool gone to war.
> 2. A falchion, a cleaver made into a soldier's sword: a single-edged blade that is narrow at the guard and widens toward
>    its end, where it bellies out on the LEFT (the edge) and then cuts back in a sharp clipped point at the top; clean grey
>    steel with one dark fuller along its back; a short straight crossguard of blackened iron, a grip of brown leather over
>    cords, a small flat disc pommel. Broad-ended, heavy at the tip, unlike any sword.
> 3. A grand messer, a burgher's long war knife: a long, slightly curved single-edged blade of bright steel, its edge on the
>    LEFT, its back on the RIGHT straight until the last hand's width where it sweeps down into the point; a short straight
>    crossguard, and sticking out sideways from the guard's middle, on the RIGHT, a small hook-shaped nail (the nail guard)
>    to shield the knuckles; a grip of two smooth dark walnut slabs riveted with brass, ending in a pommel bent over like a
>    bird's head. Long, curved, a knife grown into a sword.
> 4. An arming sword, a quality soldier's sword: a straight double-edged blade of clean, evenly polished grey steel, a little
>    longer and broader than a plain sword, a shallow fuller down its first half; a straight crossguard with small rounded
>    knobs at its ends; a grip of dark blue-black leather over a wooden core; a wheel-shaped pommel of polished iron with a
>    raised rim. Neat, balanced, honest: well made, nothing gilded.
> 5. A seax, a long single-edged knife worn across the belly: a straight, thick blade with its edge on the LEFT and its back
>    on the RIGHT running straight and then breaking at an angle down to the point two thirds of the way up (the broken
>    back), the blade dark grey with a faint pattern of wavy lines; no crossguard at all, only a thin bronze collar; a long
>    grip of pale antler, ridged and yellowed. A knife, but longer than any dagger.
> 6. A stiletto, the shortest weapon of the sheet: a thin, stiff, three-sided spike of a blade with no edge at all, tapering
>    to a needle, bright steel with a dark line down each face; a small crossguard bent into a shallow S; a grip of black
>    horn wound in fine brass wire; a small ball pommel. Slim as a pen, made only to slide into mail.
>
> Row 2, left to right:
> 7. A longsword of plain steel, a hand-and-a-half sword: a long straight double-edged blade of dull grey steel with a few
>    nicks, a narrow fuller down half of it; a long plain straight crossguard of dark iron; a long grip, room for two hands,
>    wrapped in plain brown cord; a pear-shaped iron pommel. Plain and cheap, but long: a peasant's idea of a knight's sword.
> 8. A bastard sword: a long double-edged blade of clean steel, narrowing just above the guard into a short square unsharpened
>    part (the ricasso) where a hand can grip, then widening into the blade; a crossguard whose arms bend gently up toward the
>    point; a long grip of oxblood leather with a waist in its middle; a pommel shaped like a scent stopper, faceted. Longer
>    and more shaped than the longsword.
> 9. A zweihander, the tallest weapon of the sheet, as tall as its bearer: a very long, broad double-edged blade of bright
>    steel; above a long leather-wrapped ricasso, two small curved hooks sticking out to each side (the parrying lugs); a
>    huge wide crossguard with its arms ending in rings, and a ring standing out from its middle on each side; a long grip of
>    black leather with a red silk tassel tied below it; a big faceted pommel. Grand, enormous, a master's weapon.
> 10. A butcher's great cleaver, the slaughterhouse's two-handed blade: a long, very deep rectangular blade of dark grey iron,
>     edge on the LEFT, a thick flat back on the RIGHT, its square end cut straight across; a long round wooden handle of pale
>     beech, bare and worn smooth, with an iron ferrule at the blade and a leather loop at the bottom. A huge kitchen cleaver
>     on a long handle, crude and plain.
> 11. A great cleaver forged for war: a long single-edged blade, deep and straight, edge on the LEFT, its back on the RIGHT
>     straight until it rises at the end into a short upturned corner; clean dark steel with a bright edge band; a short
>     straight crossguard of iron and a long two-handed grip wound in black leather with a square iron pommel. A war blade, not
>     a kitchen tool: cleaner and squarer than the butcher's.
> 12. A war knife, a two-handed single-edged blade: long and only a little curved, edge on the LEFT, bright steel with a
>     narrow fuller near its back on the RIGHT; a short S-shaped crossguard and a long grip of dark walnut slabs riveted with
>     steel, long enough for two hands, ending in a pommel bent down like a bird's beak. A messer grown long for both hands,
>     slimmer than the great cleaver.

### Sheet E: axes, maces, flails and the big two-handers (twelve)

Row 1 the one-handed ones, row 2 the two-handed ones. Every axe's bit on the LEFT. Cut with `--rows=2
--keep-tilt=horsemans_axe,captains_axe,broad_axe ... horsemans_axe:21 captains_axe:22 war_mace:22 ball_and_chain:23
spiked_flail:24 twin_flail:24 kriegsmesser:39 broad_axe:40 great_hammer:40 threshing_flail:42 war_flail:42
great_flail:43`.

> Create an image, 16:9, on a flat pure chroma green background (#00FF00, the same green everywhere): a game sprite sheet of
> twelve medieval weapons in crisp pixel art with a dark outline, in two rows of six, in exactly the style of the first
> attached sheet (the same chunky pixel art, the same upright pose, the same outline and palette), each weapon standing
> perfectly straight up, seen flat from the side, the grip or butt at the bottom and the head at the top, every one alone
> with clear green space all round it, none touching another; the two-handed ones in row 2 drawn longer, at their true
> lengths. Every axe has its bit on the LEFT of the haft. Every flail is drawn with its chain held STRAIGHT UP above the
> handle, link on link, and its head at the very top, as if frozen at the top of a swing. No hands, no shadows, no ground,
> no text, no numbers, no grid lines. Twelve weapons, each unlike every other:
>
> Row 1, left to right:
> 1. A horseman's axe: a slim haft of dark oiled ash, longer than a hand axe's, with a leather wrist loop at its bottom; at
>    its top, on the LEFT, a narrow bit that flares into a short curved edge, of clean steel with a bright edge band; on the
>    RIGHT, opposite the bit, a short straight square spike. Light and narrow, a rider's tool, not a woodsman's.
> 2. A captain's axe, a masterwork: a bearded bit on the LEFT of the haft, its long beard hooking down along it, the steel
>    patterned with dark wavy lines (forge-welded) and a bright mirror edge; a small brass inlay of a star at the bit's middle;
>    a haft of black-stained ash bound every hand's width with a band of brass; a grip of oxblood leather and a brass butt-cap.
>    The finest one-handed axe on the sheet.
> 3. A war mace: a straight haft of iron, black and slender, a grip of dark brown leather with a steel ring below it; at its
>    top a head of seven tall flat flanges standing out in a ring like the fins of an arrow, each flange with a curved outer
>    edge, of dark grey steel worn bright on the edges, and a short square spike on top. Fins, not a ball, not spikes.
> 4. A ball and chain, the plainest flail: a short handle of rough pale wood, split at its bottom and bound with cord; a short
>    chain of six dark iron links held STRAIGHT UP from the handle's top; at the top a plain round ball of black cast iron, no
>    spikes, pitted and dull, a little bigger than a fist. Cheap and crude.
> 5. A spiked flail: a handle of dark wood bound in two spiral bands of steel with a steel cap at its bottom; a chain of eight
>    forged steel links held STRAIGHT UP; at the top a round iron ball studded all over with short sharp pyramid spikes, its
>    spikes bright on their points. Meaner and better made than the ball and chain.
> 6. A twin flail, a masterwork: a handle of polished steel with a grip of red leather and a ring pommel; from its top TWO
>    chains held STRAIGHT UP side by side, a little apart, each ending in its own head: on the LEFT a small spiked ball, on the
>    RIGHT a short flanged cylinder; both heads bright steel with a gilded band. Two heads, unmistakably.
>
> Row 2, left to right:
> 7. A kriegsmesser, the mercenaries' two-handed messer: a long broad curved single-edged blade of mirror-bright steel, edge on
>    the LEFT, its back on the RIGHT sweeping down to the point, a narrow etched line along the back; a nail guard sticking out
>    sideways from a short crossguard; a long two-handed grip of black leather with brass rivets and a pommel bent like a
>    hawk's beak. The proudest blade of the sheet.
> 8. A broad axe: a long straight haft of pale ash, waxed and clean, wrapped in leather at the bottom; at the top, on the LEFT,
>    a very wide, flat, almost rectangular bit, its long straight edge bright, the bit as tall as a forearm and flat as a
>    board (a carpenter's hewing axe made big), its back against the haft square and heavy. Wide and flat, not curved.
> 9. A great hammer, a two-handed war hammer: a long haft of dark ash with steel straps riveted down its top third and a grip
>    of brown leather; at its top, crossways, a head with a square flat face on the RIGHT, its face cut with a grid of small
>    teeth, and on the LEFT a long curved beak like a crow's bill, a short spike on top. A hammer and a pick in one, big:
>    lopsided (face one side, beak the other), never a maul's even block with the same face at both ends.
> 10. A threshing flail, the farmer's own: a long straight handle of pale ash, worn smooth, as long as a man is tall to the
>     chest; at its top a short wooden club (the swingle) of darker oak, as long as a forearm, joined to the handle by a loop of
>     knotted leather thong and drawn STRAIGHT UP above it, the two pieces of wood in one line with the leather knot between
>     them. All wood and leather, no iron at all.
> 11. A war flail, a threshing flail made for war: the same long ash handle, but its swingle shod with three rings of iron
>     and studded with rows of short iron spikes, joined by a short iron chain of three links drawn STRAIGHT UP; an iron cap
>     on the handle's top. Clearly the farmer's tool armed with iron.
> 12. A great flail: a long two-handed haft of dark wood banded in steel, a grip of black leather; a heavy chain of steel links
>     drawn STRAIGHT UP from its top; at the top a long iron bar as long as a forearm, set lengthwise, studded with four rows
>     of spikes. Longer and darker than the war flail, its head a spiked bar, not a club.

### Sheet F: the spears and polearms (twelve)

All long, one row each of six. Cut with `--rows=2 --keep-tilt=billhook,voulge,glaive,halberd ... knights_flail:43
boar_spear:46 winged_spear:46 ox_tongue_spear:47 pitchfork:46 ranseur:48 billhook:46 voulge:47 glaive:48 halberd:48
hunting_bow:38 heavy_crossbow:27:1`.

> Create an image, 16:9, on a flat pure chroma green background (#00FF00, the same green everywhere): a game sprite sheet of
> twelve long medieval weapons in crisp pixel art with a dark outline, in two rows of six, in exactly the style of the first
> attached sheet (the same chunky pixel art, the same upright pose, the same outline and palette), each standing perfectly
> straight up, seen flat from the side, the butt at the bottom and the head at the top, alone with clear green space all
> round it, none touching another; the spears and polearms all about as tall as a man and a little more, the bow and the
> crossbow at the end shorter, at their true lengths. The flail has its chain held STRAIGHT UP above the handle; the bow its
> string on the RIGHT and its belly bulging to the LEFT; the crossbow its bow at the TOP and its stock's butt at the
> bottom; every polearm's main blade or hook on the LEFT. No hands, no shadows, no ground, no text, no numbers, no grid
> lines. Twelve weapons, each unlike every other:
>
> Row 1, left to right:
> 1. A knight's flail, a masterwork two-hander: a long haft of polished steel tubing with a grip of red leather and a steel
>    butt-ring; a short chain of bright links drawn STRAIGHT UP; at the top a heavy steel weight shaped like a short cylinder
>    ringed with six sharp flanges, with a gilded band round its middle. Bright, precise, expensive.
> 2. A boar spear: a stout shaft of dark brown ash, rough-barked near the bottom and smooth above; a broad leaf-shaped head of
>    grey iron, wide as a palm; just below it a stout crossbar of iron, a hand wide, sticking out to both sides (to stop a boar
>    running up the shaft); a strap of hide wound below the crossbar. A hunter's spear, thick and plain.
> 3. A winged spear: a straight shaft of pale ash with a band of dark leather where the hands go; a long narrow steel head with
>    a raised spine; below it two short, flat, triangular wings, angled a little up like a small arrowhead's barbs; an iron
>    socket ringed with two raised bands. Neater and slimmer than the boar spear.
> 4. An ox-tongue spear, a masterwork: a slim black-stained shaft with a spiral of thin brass wire; a very long broad head that
>    tapers smoothly from a wide base to a sharp point like an ox's tongue, of mirror-bright steel with a dark etched line down
>    its middle and a small gilded collar at its base. The longest and most elegant head of the row.
> 5. A pitchfork made into a weapon: a pale, crooked, unpainted wooden pole, a little bent; at its top two long iron tines,
>    straightened and filed sharp, set side by side, their bases bound to the pole with rope and a rusty iron band. A farm
>    tool, two prongs, rough and poor.
> 6. A ranseur: a long shaft of dark wood with iron studs near the top; at its top a long narrow spear point, and at its base
>    two long thin side blades curving up and outward like a trident's outer prongs, but slimmer and hooked at their tips,
>    all of clean steel. Three points, narrow and spiky, not the partisan's broad wings.
>
> Row 2, left to right:
> 7. A billhook on a pole: a long rough pole of pale ash; at its top a broad curved hedging blade of dark iron, its edge on the
>    LEFT, curving forward at the top into a sharp hook like a parrot's beak, with a short straight spike on its back on the
>    RIGHT; the blade's socket nailed to the pole. A hedger's tool grown long, crude and dark.
> 8. A voulge: a long pole of brown ash with a leather grip; at its top a tall, narrow cleaver blade of grey steel, much longer
>    than it is wide, bound to the pole by two iron rings on its back on the RIGHT, its edge on the LEFT a straight line that
>    sweeps up at the top into a sharp point above the pole's end. A tall flat blade on a stick.
> 9. A glaive: a long pole of dark ash with a steel butt-spike; at its top a great curved single-edged blade like a huge knife,
>    its edge on the LEFT curving forward, its back on the RIGHT straight, and on its back a small sharp hook pointing down;
>    clean steel with a bright edge band and a small red tassel at the socket. A knife on a pole, curved and graceful.
> 10. A halberd, a masterwork: a long haft of black wood strapped in steel down its top third; at the top a long square spike;
>     below it on the LEFT a broad axe blade with a convex edge, bright as a mirror, and on the RIGHT a curved hook pointing
>     down; a gilded rivet at the head's centre and a steel tassel-ring. Axe, spike and hook in one, grand and bright.
> 11. A hunting bow: a straight bow of yew-backed wood, shorter than a longbow, its back a pale cream stripe and its belly a
>     honey-brown, the tips wrapped in green-dyed thread; a grip of plain grey leather; strung, the string a thin pale line on
>     the RIGHT, the belly bulging gently to the LEFT. A hunter's bow, neater than a peasant's.
> 12. A heavy crossbow, standing on its butt: at the TOP a short thick steel bow (prod) with a small stirrup loop above it;
>     below it a stock of dark oak bound with iron bands, and a curved iron lever (the goat's-foot spanning lever) hanging
>     along its side on the LEFT, the string drawn back to the nut. Heavier than a hunting crossbow, lighter than an arbalest:
>     no crank.

### Sheet G: the thrown weapons and the light crossbow (seven)

One row. Cut with `--rows=1 --keep-tilt=throwing_axe,francisca,hurlbat ... light_crossbow:22:1 javelin:34
barbed_javelin:36 angon:40 throwing_axe:14 francisca:15 hurlbat:15`. The plain javelin and throwing axe (the Common step of
the two thrown paths: javelin → barbed javelin → angon, throwing axe → francisca → hurlbat) were added 2026-12-19: they
borrowed the spear's and the hand axe's pictures. Each of the three on a path must read as a step up from the one before.

> Create an image, 16:9, on a flat pure chroma green background (#00FF00, the same green everywhere): a game sprite sheet of
> seven medieval missile weapons in one row, in crisp pixel art with a dark outline, in exactly the style of the attached
> sheet (the same chunky pixel art, the same upright pose, the same outline and palette), each standing perfectly straight
> up, seen flat from the side, alone with clear green space all round it, at their true lengths beside each other (the
> javelins long, the axes small). The crossbow has its bow at the TOP and its stock's butt at the bottom; each axe its bit on
> the LEFT. No hands, no shadows, no ground, no text, no numbers, no grid lines. Seven weapons, each unlike every other; the
> three javelins climb from a cheap plain one to a fearsome iron one, and the three axes from a plain woodsman's to an
> all-iron killer:
>
> 1. A light crossbow, a hunter's, standing on its butt: at the TOP a slim bow of horn and wood bound with cord, its string
>    pale; a short, light stock of pale walnut with a small belt hook of iron hanging at its side, a simple iron trigger.
>    Small, light and plain: the smallest crossbow there is.
> 2. A plain javelin, the cheapest missile a mercenary buys: a light, straight shaft of pale unfinished ash, a little
>    knotty, as long as a man is tall to the shoulder, with nothing on it but a few turns of rough brown cord at its middle
>    for the grip; at its top a small plain leaf-shaped head of dull grey iron, no barbs, no ridge, a little rust at its
>    socket; the bottom end cut square and bare. Simple, thin, cheap: the shortest and plainest of the three javelins.
> 3. A barbed javelin: a light shaft of pale ash as long as a man is tall to the chin, with a cord grip in its middle; at its
>    top a narrow iron head with two long backward barbs like a fish-hook's, dark and sharp. Long, thin, the barbs the thing
>    you see.
> 4. An angon: a heavy throwing spear whose top third is all iron: a long, thin iron shank rising from a wooden shaft, ending
>    in a small barbed point; the iron shank dark grey, the wood below brown, bound where they meet by a thick iron ring. Half
>    iron, half wood, unlike any spear.
> 5. A plain throwing axe, a woodsman's hatchet balanced to throw: a short straight haft of pale ash no longer than a
>    forearm, its end cut square with a notch for the fingers; at its top, on the LEFT, a small plain wedge-shaped bit of
>    dull grey iron, its edge straight and only a thin bright line, its back flat and short; no spike, no curve, no
>    ornament. Small, plain and cheap: the smallest and simplest of the three axes.
> 6. A francisca: a short throwing axe, its haft of pale wood no longer than a forearm; its head on the LEFT a curved arched
>    bit, its upper edge sweeping up and its lower edge curving deep down so the whole head looks like an S on its side, of
>    dark iron with a bright edge. Small, arched, elegant.
> 7. A hurlbat: a small throwing axe all of iron, haft and head forged in one piece: a short bit on the LEFT, a spike on the
>    RIGHT, a spike on top, and a short spike at the haft's bottom too, so it has points all round; dark grey iron, a little
>    rusty, a leather strip at the grip. Points everywhere: whichever way it turns, it bites.

### Sheet H: the eleven named weapons of step 33c

One of each in the world, each with its story in `GameData.WEAPONS` (`"story"`). On magenta like sheet B (gold and bronze
read better on it). Row 1 the four one-handed ones, row 2 the seven long ones. Attach sheet B (if painted) and sheet A.
Cut with `--rows=2 --key=magenta --keep-tilt=grandmothers_axe,treefall ... grandmothers_axe:21 the_butcher_of_veyle:22
the_bishops_rod:23 the_penitent:24 the_bridge_warden:41 the_last_boar:46 treefall:41 red_harvest:39 the_ferry_hook:48
anvil_song:40 threshing_day:43`.

> Create an image, 16:9, on a flat pure magenta background (#FF00FF, the same magenta everywhere): a game sprite sheet of
> eleven legendary medieval weapons, in crisp pixel art with a dark outline, in exactly the style of the attached sheets (the
> same chunky pixel art, the same upright pose, the same outline and palette), row 1 four one-handed weapons, row 2 seven
> long ones, each standing perfectly straight up, seen flat from the side, the grip or butt at the bottom, alone with clear
> magenta space all round it, at their true lengths beside each other. Every axe has its bit on the LEFT; the two flails
> their chains held STRAIGHT UP above the handle, the head at the top; every single-edged blade its edge on the LEFT. No
> hands, no shadows, no ground, no text, no numbers, no grid lines. Each is famous, old and unlike any other weapon:
>
> Row 1, left to right:
> 1. Grandmother's Axe: a plain small hand axe, a peasant's, its bit on the LEFT of grey iron worn thin and bright along the
>    edge from fifty years of sharpening; its haft of ash gone almost black and glassy-smooth where one pair of hands held it,
>    lighter and rougher only near the head; a little blue ribbon, faded, tied below the head. Humble and loved, the plainest
>    named weapon there is.
> 2. The Butcher of Veyle: a broad square cleaver, its blade dark grey and spotted with old rust, a round hanging hole in its
>    top corner with a short loop of red cord through it; its edge on the LEFT bright and wavy from a hundred sharpenings; a
>    handle of dark wood with three iron rivets, one of them missing. A butcher's tool that became a legend, ugly and true.
> 3. The Bishop's Rod: a mace whose head is a cross: four short thick arms of gilded bronze standing out from the top of the
>    haft, each arm ending in a flat square face, the gold rubbed off at the faces to the bronze beneath; a straight haft of
>    silver-grey iron wound with purple cord; a small gilded ball at its bottom. Holy and heavy, gold and purple.
> 4. The Penitent: a flail of three short knotted chains of black iron held STRAIGHT UP side by side from one handle, each
>    chain ending in a small iron weight shaped like a teardrop; the handle of grey wood wound in rough undyed rope, with a
>    small wooden prayer bead knotted at its bottom. Grim, ascetic, three chains.
>
> Row 2, left to right:
> 5. The Bridge-Warden: a great two-handed sword, its long blade grey and nicked along both edges with dozens of small notches
>    so its outline looks gnawed; a plain wide crossguard of dark iron, one arm bent a little; a long grip wound in faded
>    green cloth; a round iron pommel stamped with a small bridge. Old, battered, still standing.
> 6. The Last Boar: a winged boar spear blackened by smoke from its head to half its shaft, the rest of the shaft pale; its
>    crossbar carved into the shape of two curved boar's tusks of yellowed ivory pointing out to the sides; the leaf head dark
>    with a bright edge; a tuft of coarse black boar bristle bound below the crossbar. Dark, rustic, the tusks the thing you see.
> 7. Treefall: a forester's great two-handed axe, its haft of rough grey oak as thick as a wrist with the bark still on near
>    the bottom; at its top, on the LEFT, a huge long bit as long as a forearm, of dark iron with a bright curved edge, its back
>    a heavy square poll; a sprig of green oak leaves tied below the head with twine. Huge, rough, a woodsman's pride.
> 8. Red Harvest: a two-handed war knife with a long curved blade like a scythe's, edge on the LEFT, the steel bright with a
>    reddish sheen near the edge; a nail guard of brass; a long grip of black leather; on the pommel a round brass seal with a
>    sheaf of wheat; a short red sash tied at the guard. Bright, cruel, mercenary.
> 9. The Ferry Hook: a long bill on a haft of black bog oak, dark and twisted; its blade on the LEFT dark iron, and its big
>    forward hook worn bright silver from use; a ferryman's iron ring and a short length of wet-dark rope knotted below the
>    head. The longest of the row, dark and river-worn.
> 10. Anvil-Song: a smith's two-handed sledge, its haft of plain ash blackened by soot, its head a block of iron set crossways,
>     the RIGHT face worn into a shallow cup by years at the anvil, the LEFT face flat and bright; small sparks of brass
>     hammered into the head's sides like stars. Plain, heavy, glowing faintly orange at the cupped face as if still hot.
> 11. Threshing Day: a war flail with a long handle of grey ash notched along its length with dozens of small cuts (one for
>     each manor burned), and a swingle of black iron studded with spikes, joined by three dark links drawn STRAIGHT UP; a
>     knot of red cloth, a rebel's ribbon, tied at the handle's top. Dark iron and grey wood, defiant.

## Later sheets (written once sheet A is approved)

- **The orcs' lines** (about 30: hewers, clubs, great cleavers, great axes, mauls, horn bows, cleavers, hammers), in sheets
  of twelve, from their names and descriptions in `GameData.WEAPONS`.
- **The goblins' lines** (about 25: knives, hook blades, spears, pole-cleavers, bows, crank crossbows, scrap swords). Goblin
  weapons may carry green rags: cut those sheets on magenta (`--key=magenta`, the background asked as #FF00FF).
- **The undead lines** (about 20: barrow blades, legion spears, draugr axes, maces, greatswords, long axes, bone bows).
- **The enemies' thrown weapons** (20: the orcs' 8 javelins and throwing axes, the goblins' 8 darts and knives, the
  undead's 4 pila), with the three lines above: **written after step 33g** (the owner, 2026-12-19), once the warbands by
  step have settled which enemy weapons stay.
- **Shields** (the code-drawn heater, tower and buckler, the factions' shields): seen from the front, a sheet of their own.
- **Redos of the PixelLab weapons**, if sheet A's sword reads better than its PixelLab picture: the owner's call.
