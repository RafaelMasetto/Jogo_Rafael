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

A new Gemini chat, Helium, thinking on High. Attach `art_source/pixellab/previews/weapons.png` (the PixelLab weapons: the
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

## Sheets I to P: the enemies' own weapons (94, written 2026-12-21)

The faction lines, written once step 33g settled which enemy weapons stay (the owner, 2026-12-19): the **orcs** (sheets I
and J), the **goblins** (K, L and M), the **undead** (N, O and P, with the orcs' javelins). Every one of them borrows another
weapon's picture today, tinted by grade. Paint them in order, each in a new chat, attaching sheet A (the style), sheet D (the
blades) and `art_source/pixellab/previews/weapons.png`, as for every sheet; the paint queue does it. The twelve PixelLab
weapons of the start (the plain sword, spear, axe and the rest) are not here: redoing them is the owner's call.

**What makes each people's weapons their own** (say it in every prompt, so a goblin knife never looks like a market one):
- **Orcs**: **black iron**, hammered thick and crude, the hammer marks showing, edges ground bright on a dark body; hafts of
  thick dark oak or bone, wound with **rawhide** and **rusty wire**; trophies (teeth, knucklebones, a jaw), **ochre-red war
  paint** daubed on; heavy and oversized, a sixth bigger than a man's of the same kind. The grades climb from scrap beaten
  into shape to a war-smith's life's work.
- **Goblins**: **scrap**, small and mean: stolen blades cut down and reground, saw teeth filed in, hooks and barbs
  everywhere; grips of **rag** (dirty green, yellow, brown), **gut cord** and **bone**; cave-wyrm teeth and black glass at
  the top. Their sheets are on **magenta** (#FF00FF): their green rags would vanish on a green background.
- **Undead** (the barrows, the draugr, the lost legion): **old, buried and dug up again**: **dark bronze** gone brown and
  **verdigris-green** at the edges (the legion's), **black iron** pitted with rust (the barrow's), **dead silver** inlay gone
  grey (the draugr's), **grave earth** in the cracks, hafts black with age, a **pale frost** on the coldest. Never shiny,
  never new, never glowing: their age and the grave are what they show. The bronze's green would sit on a green background:
  their sheets are on **magenta** too.

**All eight are painted and in the game** (2026-12-22, 94 weapons; the commands as written under each sheet, with these changes for
the smallest): `goblin_wyrmtooth:15:1.7 goblin_nightblade:17:2` on K; on M the darts `:14:1.1` with `--keep-tilt`, the knives
`goblin_throwing_knives:13:1.8 goblin_balanced_knives:13:1.7 goblin_whisper_knives:14:1.9 goblin_nightfall_knives:15:2.1` (at 1.4 a
black knife was a line), and the Widow's kiss from a crop of the sheet with its needles thickened first (`:15:1.1`; as painted they
vanished). **For a weapon this small, ask for thicker parts**: nothing thinner than a tenth of the picture's height survives.

**When a sheet is cut**: Claude gives each weapon `"picture": "<id>"` in `GameData.WEAPONS` (taking off its borrowed
`"picture"` and `"picture_tint"`; the `"art"` and `"art_tint"` the figures swing stay), imports, and runs the tests.

<!-- paint-style: weapon sheet -->

> A game sprite sheet of medieval weapons in crisp pixel art with a dark outline, in exactly the style of the first two
> attached sheets (the same chunky pixel art, the same upright pose, the same outline, the same muted, worn, grimdark
> palette), each weapon standing perfectly straight up, seen flat from the side, the grip, butt or handle at the bottom and
> the point or head at the top, every one alone with clear background space all round it, none touching another; drawn at
> their true lengths beside each other, the long ones longer. Every axe has its bit on the LEFT of its haft; a single-edged
> blade has its edge on the LEFT and its back on the RIGHT; a bow its string on the RIGHT and its belly bulging to the LEFT;
> a crossbow stands with its bow at the TOP and its stock's butt at the bottom. Big clear shapes that read when shrunk to a
> thumbnail: a blade's outline, a head's shape, the colour of a grip or a rag; no fine engraving. No hands, no belts, no
> scabbards, no shadows, no ground, no text, no numbers, no grid lines. Each weapon is unlike every other on the sheet.

### Sheet I: the orcs' axes and cleavers (twelve)

Row 1 six one-handed ones, row 2 the four great axes and two more one-handed ones. Cut with `--rows=2 --keep-tilt=orc_axe,orc_hewer,orc_skullreaver,orc_crescent_axe,orc_great_axe,orc_twin_moon_axe,orc_chieftains_axe,orc_worldsplitter ... orc_cleaver:21
orc_axe:22 orc_hewer:23 orc_skullreaver:23 orc_butcher_slab:22 orc_flaying_cleaver:24 orc_great_axe:40
orc_twin_moon_axe:41 orc_chieftains_axe:42 orc_worldsplitter:44 orc_maw_cleaver:25 orc_crescent_axe:23` (the order
of the cut is the order of the sheet: see the rows below).

<!-- paint: art_source/gemini/weapons/sheet_i.png | attach: art_source/gemini/weapons/sheet_a.jpeg; art_source/gemini/weapons/sheet_d.jpeg; art_source/pixellab/previews/weapons.png | prefix: Create an image, 16:9, on a flat pure chroma green background (#00FF00, the same green everywhere). | note: the orcs' axes and cleavers -->

> [the weapon sheet above]
>
> Twelve **orc** weapons, in two rows of six. Orc weapons are **black iron**, hammered thick and crude with the hammer marks
> showing, their edges ground to a bright grey band on the dark body; hafts of thick dark oak or bone wound with **rawhide**
> and **rusty wire**; trophies and **ochre-red war paint**; each a sixth bigger and heavier than a man's of its kind. They
> climb from scrap to a war-smith's masterpiece.
>
> Row 1, left to right (one-handed):
> 1. An orc cleaver: a **slab of black iron** like a door hinge with an edge, as tall as it is long, its edge on the LEFT a
>    ragged bright band with two big chips out of it, its back on the RIGHT as thick as a finger; no guard, a short haft of
>    split oak driven into it and bound with rawhide, a **knucklebone** tied to the end by a thong. Ugly and blunt-looking.
> 2. An orc axe: a **crude crescent of black iron** on a haft as thick as a wrist, its bit on the LEFT fanning wide top and
>    bottom, its edge a bright uneven band, the iron pitted; the head held on by **three turns of rusty wire** and an iron
>    wedge; the lower haft wrapped in greasy black leather. Heavier than any man's hand axe.
> 3. A black-iron hewer, a war chief's axe: a **tall, square-cornered bit** on the LEFT, much taller than wide, as if cut from
>    a cart's iron tyre, hammered thick, its edge ground bright and straight; a **short spike** on the RIGHT behind the head;
>    the haft of dark oak shod with an **iron band every hand's width**; three **red ochre stripes** daubed across the bit.
> 4. The Skullreaver, an orc smith's life work: a **crescent of blackened steel** on the LEFT, its edge mirror-bright, and on
>    the flat of the bit a **human skull hammered flat** into the iron in relief, pale bone showing; a long back spike on the
>    RIGHT; the haft of black bog oak wound with **red-dyed rawhide**, a tuft of black horsehair tied below the head. Fine for
>    an orc: grim and proud.
> 5. A butcher's slab: a cleaver **as broad as a spade**, a huge rectangle of dark iron much wider than its grip, its edge on
>    the LEFT long and bright, a hole punched through its top corner with an **iron ring** hanging in it; a stubby bone grip
>    bound with gut. It looks like it was made for carving oxen.
> 6. A flaying cleaver: a **long, narrow cleaver** of black iron, its edge on the LEFT gently curved, its top ending in a
>    **hook bent back** over the edge like a skinner's knife, for peeling hide; a grip of yellowed bone with three iron
>    rivets; a strip of **dried hide** knotted at the pommel. Long and cruel, the longest of the cleavers.
>
> Row 2, left to right (the four great axes, two-handed, then the last two one-handed ones):
> 7. An orc great axe: a **crude, heavy bit** of black iron on the LEFT, wide as a shovel and thick, its edge a rough bright
>    band, bolted to a **haft of oak as thick as an arm**, nearly as tall as a man, wound at the bottom with rawhide; a
>    lump of iron at the butt for balance. Plain, massive, brutal.
> 8. A twin-moon axe: **two crescent bits back to back**, one on the LEFT and one on the RIGHT of the haft, like two moons
>    touching, both of black iron with bright edges, joined by a thick iron collar; a long oak haft with **rawhide bands**
>    and a red ochre ring painted round it below the head.
> 9. A chieftain's axe: a great **bearded bit** on the LEFT, its lower edge hooking far down the haft, the iron blackened
>    and its edge bright; from the haft just below the head hang **strings of beads, teeth and small bones**, one string for
>    each clan it brought to heel, swinging in a fringe; the haft of dark oak, iron-shod at the butt.
> 10. The Worldsplitter, the orcs' legend: the **biggest weapon of the sheet**, a huge **half-moon bit** on the LEFT, as tall as
>     a man's torso, of **black iron with a dull red sheen** as if forged in a volcano, its edge a bright band, a crack
>     running across the bit and **riveted shut with iron staples**; a haft of black wood bound in iron and wire from end to
>     end; a great iron spike at its top. It looks too heavy to lift.
> 11. The Maw of the Clan: a war-cleaver whose **back on the RIGHT is toothed like a jaw**, a row of big triangular teeth
>     filed along it, its edge on the LEFT broad and bright; the blade a **black iron slab** daubed with **old red paint**
>     going brown; the grip wound in **braided human hair** over rawhide, a heavy iron ring for a pommel. A chief's
>     heirloom, menacing.
> 12. The Black Crescent: a **moon-shaped axe**, its bit on the LEFT a full crescent whose **two horns curl up and down**
>     and are ground sharp as points, the whole bit black iron with a bright edge all round the curve; a short, thick haft of
>     oak with a **knob of iron** at the butt; a band of ochre red where the bit meets the haft.

### Sheet J: the orcs' clubs and hammers, and their throwing axes (twelve)

Row 1 the clubs and hammers, row 2 two more hammers and the four throwing axes. Cut with `--rows=2
--keep-tilt=orc_throwing_axe,orc_hurling_axe,orc_skull_hatchet,orc_bloodmoon_axe ... spiked_club:22 orc_ironclub:23
orc_skullcrusher:23 orc_bonebreaker:24:1.15 orc_stone_hammer:21:1.15 orc_pick_hammer:22 orc_rivet_driver:22:1.15
orc_anvilfist:24:1.15 orc_throwing_axe:15 orc_hurling_axe:15 orc_skull_hatchet:16 orc_bloodmoon_axe:16`.

<!-- paint: art_source/gemini/weapons/sheet_j.png | attach: art_source/gemini/weapons/sheet_i.png; art_source/gemini/weapons/sheet_a.jpeg; art_source/pixellab/previews/weapons.png | prefix: Create an image, 16:9, on a flat pure chroma green background (#00FF00, the same green everywhere). | note: the orcs' clubs, hammers and throwing axes -->

> [the weapon sheet above]
>
> Twelve **orc** weapons, in two rows of six, the same orcs' work as the first attached sheet: **black iron**, crude and
> heavy, rawhide and rusty wire, bone and **ochre-red war paint**. A hammer's head is a block set crossways on its haft,
> standing out to both sides.
>
> Row 1, left to right (one-handed clubs and hammers):
> 1. A spiked club: a **knotted club of dark root wood**, thick at the top and thin at the grip, with a dozen **iron nails
>    driven right through** its head, their points sticking out on every side, rusty; the grip worn smooth and pale.
> 2. An iron-banded club: the same kind of knotted club, bigger, its head **bound in three bands of black iron** with short
>    spikes standing out of the bands, the wood between them dark and split; a rawhide wrist loop at the bottom.
> 3. A skull-crusher: an **iron ball as big as a head** on a thick wooden haft, the ball **studded all over with nail heads**
>    like a cobbled road, a ring of iron where ball meets haft; the haft wound with rusty wire.
> 4. A bonebreaker: a **block of black iron** set crossways on an iron haft like a small maul, each face flat and scarred,
>    and for a guard below the head the **jawbone of some big beast** bound on with wire, its teeth still in; a red ochre
>    handprint daubed on the head.
> 5. A stone hammer: a **smooth grey river stone** the size of a loaf, lashed across the top of a forked wooden haft with
>    **wet hide that dried hard**, the hide pale and cracked, wrapped round and round; the oldest, plainest weapon an orc
>    makes.
> 6. An iron pick-hammer: a miner's pick beaten into a war hammer: a **square hammer face** on the LEFT and a **long curved
>    spike** on the RIGHT, both of black iron, on a haft of oak with iron langets riveted down it; a miner's iron ring at
>    the butt.
>
> Row 2, left to right:
> 7. A rivet-driver: a **smith's hammer** with a **square, flat, chequered face** on the LEFT for driving rivets and a **wedge
>    peen** on the RIGHT, the head bright where it strikes and black elsewhere, on a short iron-bound haft with a leather
>    grip black with sweat.
> 8. The Anvilfist: the **horn of a stolen anvil**, a heavy tapering cone of grey-black iron, set crossways on top of an
>    **all-iron haft**, its broad end on the LEFT and its point on the RIGHT, still showing the anvil's worn smooth top; a
>    loop of chain at the butt. Ponderous, the heaviest one-handed thing on the sheet.
> 9. An orc throwing axe: a **small slab of black iron** on a short haft, its bit on the LEFT square and thick, no spike; the
>    haft cut short and bound with rawhide, a notch at its end. Small, crude, thrown overhand.
> 10. An orc hurling axe: a throwing axe with **a second bit**, one on the LEFT and a smaller one on the RIGHT, both short and
>     thick, so whichever way it lands it bites; a short iron-bound haft.
> 11. A skull-splitter hatchet: a **heavy, deep-bellied hatchet**, its bit on the LEFT curving down into a hook, of black iron
>     with a bright edge, the top of the head flat as a hammer; a short haft of bone; a **red ochre stripe** across the bit.
> 12. Bloodmoon: a throwing axe **lacquered deep red** all over its bit, the lacquer worn through to dark iron at the edge,
>     which shines bright; the bit on the LEFT a neat half-moon; a short black haft with a **red tassel** at its end. The one
>     fine thing among the orcs' throwing axes.

### Sheet K: the goblins' knives, sickles and swords (twelve)

All small. Row 1 the knives and sickles, row 2 two more and the swords. On magenta. Cut with `--rows=2 --key=magenta ...
goblin_shiv:13 goblin_sickle:15 goblin_notched_knife:15 goblin_hookblade:15 goblin_wyrmtooth:15 goblin_nightblade:16
goblin_gutting_hook:16 goblin_reapers_grin:17 goblin_scrap_sword:22 goblin_sawback:23 goblin_fang_sword:23
goblin_grinning_edge:24`.

<!-- paint: art_source/gemini/weapons/sheet_k.png | attach: art_source/gemini/weapons/sheet_a.jpeg; art_source/gemini/weapons/sheet_d.jpeg; art_source/pixellab/previews/weapons.png | prefix: Create an image, 16:9, on a flat pure magenta background (#FF00FF, the same magenta everywhere). | note: the goblins' knives and swords, on magenta -->

> [the weapon sheet above]
>
> Twelve **goblin** weapons, in two rows of six, **on a flat pure magenta background**. Goblin weapons are **scrap**, small
> and mean: stolen blades cut down and reground, saw teeth filed in, hooks and barbs; grips of **dirty rag** (green, yellow,
> brown), **gut cord** and **bone**; the best of them of a cave-wyrm's tooth or black glass. They are small: a goblin's
> sword is a man's long knife. Hooked blades stand with their handle at the bottom and the curve at the top, the inner
> edge facing LEFT.
>
> Row 1, left to right:
> 1. A goblin shiv: a **jagged little blade** snapped off something bigger, its edges uneven, one side chipped like a saw,
>    dull grey with rust spots; no guard, the tang wrapped in a **wad of dirty green rag** tied with gut. The smallest weapon
>    of the sheet.
> 2. A goblin sickle: a **rusty reaping hook**, a thin crescent of brown-orange iron curving up and to the LEFT, only its inner
>    edge sharpened bright; a short handle of pale split wood bound with cord, a notch cut in its end.
> 3. A notched knife: a **long straight knife** of grey iron, its edge on the LEFT bright, its back on the RIGHT **filed into a
>    row of saw teeth**; a crossguard of a bent nail; a grip of **yellow rag** over bone.
> 4. A hookblade: a sickle beaten into a **sharp hook**: the blade bends right over at the top into a closed hook like a
>    question mark, with **an edge on the inside of the curve**; dark iron; a bone grip with three brass tacks.
> 5. A wyrmtooth knife: a blade that is **one long curved tooth**, ivory-white going yellow at the root, translucent at its
>    point, set in a **grip of knuckly bone** bound with black gut; a few small pale teeth hung from the pommel on a cord.
> 6. A night-blade, made for the boss's own hand: a **slim black blade** with a dull, matt surface that drinks the light,
>    only its very edge a thin line of cold grey; a crossguard of two small curved claws; a grip of **black rag** tight-wound,
>    a red glass bead for a pommel.
>
> Row 2, left to right:
> 7. A gutting hook: a hooked blade like a **fish hook grown big**, curving up and over to the LEFT, with **a second edge inside
>    the curve** and a barb at its point; dark iron with a bright inner edge; a grip of brown rag over bone.
> 8. The Reaper's Grin: a **black sickle shaped like a smile**, its curve wide and shallow, the edge a bright silver line
>    along the inside of the smile, **notches along its back like teeth**; a handle of black wood with a **silver ring**; a
>    strip of red rag knotted at the end. Wicked, the finest of the hooks.
> 9. A scrap sword: a **broken sword ground down to a goblin's size**, its point reground blunt and uneven, the blade grey
>    and pitted with a crack across it; the old crossguard bent; the grip wrapped in **dirty green rag** coming loose.
> 10. A sawback sword: a **short, wide sword** of grey iron, its edge on the LEFT plain and bright, its back on the RIGHT **filed
>     into big saw teeth** all the way up; a guard of an iron strip bent into a loop round the knuckles; a grip of gut cord.
> 11. A fang sword: a curved blade **cut from a cave-wyrm's fang**, long and **ivory-yellow**, harder than iron, its inner
>     edge on the LEFT bright and smooth, its root dark brown where it left the jaw; the grip a **bone haft** wound with gut,
>     a black stone set in the pommel. Pale, curved and strange.
> 12. The Grinning Edge: a **knight's sword cut down to goblin length**, its blade bright and good, shortened, the point
>     reground; its once-straight crossguard **bent up at both ends into a grin** like a smile; a grip of fine red leather
>     gone dirty, a big round steel pommel too big for it. Stolen quality, mocked.

### Sheet L: the goblins' spears, polearms and bows (twelve)

All long. Row 1 the spears and two polearms, row 2 the other polearms and the bows. On magenta. Cut with `--rows=2
--key=magenta --keep-tilt=goblin_pole_cleaver,goblin_crows_beak,goblin_gutting_glaive,goblin_moonhook ... goblin_spear:40
goblin_hook_spear:41 goblin_barbed_pike:44 goblin_kings_sting:42 goblin_pole_cleaver:42 goblin_crows_beak:43
goblin_gutting_glaive:44 goblin_moonhook:45 goblin_bow:30 goblin_recurve_bow:30 goblin_barbed_bow:33
goblin_widowmaker:34`.

<!-- paint: art_source/gemini/weapons/sheet_l.png | attach: art_source/gemini/weapons/sheet_k.png; art_source/gemini/weapons/sheet_a.jpeg; art_source/pixellab/previews/weapons.png | prefix: Create an image, 16:9, on a flat pure magenta background (#FF00FF, the same magenta everywhere). | note: the goblins' spears, polearms and bows, on magenta -->

> [the weapon sheet above]
>
> Twelve **goblin** weapons, in two rows of six, **on a flat pure magenta background**, the same goblins' work as the first
> attached sheet: **scrap** iron, crooked poles, rags (dirty green, yellow, brown), gut cord and bone, hooks and barbs. The
> spears and polearms are long and thin, a little crooked; the bows are small, a goblin's height.
>
> Row 1, left to right:
> 1. A goblin spear: a **crooked pole** of grey unbarked wood, bent in two places, with a **point of scrap iron** (a flat,
>    roughly triangular piece) lashed into a split at its top with gut; a strip of green rag tied below the head.
> 2. A hook spear: a straight pole with a **barbed iron hook** curving out to the LEFT below a short point, for pulling riders
>    down; the iron black, its inner edge bright; the pole wound with **yellow rag** at two places.
> 3. A barbed pike: the **longest of the row**, a thin dark pole with a long narrow iron head covered in **backward barbs**
>    like a fishbone, three on each side; a pennant of **brown rag** tied below the head.
> 4. The King's Sting: a spear whose point is a **stolen dagger blade**, bright steel with its little crossguard still on it,
>    bound to a **black-painted pole** with silver wire; a **crown-shaped ring** of brass on the pole below it; a tuft of
>    white fur.
> 5. A pole-cleaver: a **butcher's cleaver nailed to a long pole**: the square iron cleaver sticking out to the LEFT at the top,
>    three big nail heads showing through it, the pole of rough wood; a twist of rag at the joint.
> 6. A crow's beak: a long pole with a **hooked iron beak** curving down to the LEFT at its top like a crow's bill, black and
>    pointed, a short spike on top; black **crow feathers** tied in a bunch below the head.
>
> Row 2, left to right:
> 7. A gutting glaive: a **curved blade** on a pole twice a goblin's height, the blade's edge on the LEFT bellied and bright,
>    its back on the RIGHT ending in a **hook bent back**; dark iron; the pole bound with gut in rings.
> 8. The Moonhook, the goblin king's own: a **crescent of pale steel**, almost white, mounted on the top of a **black pole**
>    with its horns pointing up and to the LEFT, its inner curve the edge, polished bright; a silver ferrule; a long
>    **ribbon of green silk**, the only clean thing goblins own. The longest and finest weapon of the sheet.
> 9. A goblin bow: a **small, crooked bow** of dark wood, a goblin's height, unevenly bent, strung with **pale gut**; its grip
>    wrapped in dirty rag. String on the RIGHT, belly bulging LEFT.
> 10. A recurve bow: a small bow **bent back on itself** at both tips, the tips curling away to the LEFT, of horn and wood in
>     dark and pale strips; a grip of brown leather; string on the RIGHT.
> 11. A barb-arrow bow: a stronger small bow of **black-stained wood** with **iron caps** on the tips; a little quiver of
>     barbed arrows tied flat against the grip, their **barbed heads** showing above it; string on the RIGHT.
> 12. The Widowmaker: a **black bow** with a deep, perfect curve, its tips ending in **little carved skulls** of bone; strung
>     with a dark **wyvern sinew**, glistening; the grip bound in red. The best bow a goblin ever drew; string on the RIGHT.

### Sheet M: the goblins' crossbows, darts and throwing knives (twelve)

All small. Row 1 the four crank crossbows and two sets of darts, row 2 the rest of the darts and knives. On magenta. A set
of darts is drawn as **three darts held together**, fanned a little from one point at the bottom (they are thrown three at a
time); a set of knives as **one knife**. Cut with `--rows=2 --key=magenta ... goblin_crank_bow:20:1 goblin_spitfire:21:1
goblin_ratcatcher:22:1 goblin_deathwhistle:23:1 goblin_darts:12 goblin_barbed_darts:12 goblin_wasp_darts:12
goblin_widows_kiss:11 goblin_throwing_knives:12 goblin_balanced_knives:12 goblin_whisper_knives:12
goblin_nightfall_knives:13`.

<!-- paint: art_source/gemini/weapons/sheet_m.png | attach: art_source/gemini/weapons/sheet_k.png; art_source/gemini/weapons/sheet_g.jpeg; art_source/pixellab/previews/weapons.png | prefix: Create an image, 16:9, on a flat pure magenta background (#FF00FF, the same magenta everywhere). | note: the goblins' crossbows, darts and knives, on magenta -->

> [the weapon sheet above]
>
> Twelve **goblin** missile weapons, in two rows of six, **on a flat pure magenta background**, the same goblins' work as the
> first attached sheet (scrap, rag, gut, bone, barbs). The crossbows stand on their butts, their bow at the TOP, each with a
> **crank** for arms too weak to span them; a set of **darts** is three darts held together, fanned a little from one point
> at the bottom; a set of **knives** is one knife, standing point up.
>
> Row 1, left to right:
> 1. A crank crossbow: a **small crossbow** with a bow of bent wood bound with cord at the TOP, a short crooked stock of grey
>    wood, and on the stock's side a **crude iron crank handle** with a wooden knob; string of gut.
> 2. A spitfire crossbow: its bow a **curved steel strip from a wagon spring**, bright and black, bolted across the TOP of a
>    dark stock with a big iron crank and a ratchet wheel on its side; a rag tied round the butt.
> 3. A rat-catcher crossbow: **two cranks**, one on each side of the stock, and an **iron stirrup** at the TOP above the steel
>    bow; a stock of black wood with iron bands; a little dead rat's tail tied to the stirrup.
> 4. The Deathwhistle: a **long, slim crossbow** of black wood and dark steel, the bow at the TOP sharply recurved, a fine crank
>    of brass on its side; a **whistling bolt** set in the groove, its head bored with holes.
> 5. Goblin darts: **three short darts** fanned from one point, each a thin iron spike with a little barb and a tuft of
>    **grey feathers** at its tail.
> 6. Barbed darts: **three darts** fanned, each with a **fish-hook barb** curling back from its point, the iron dark, the
>    tails fletched with **brown feathers**.
>
> Row 2, left to right:
> 7. Wasp darts: **three iron darts** fanned, their tails fletched with **amber, veined wasp wings**, the iron bright yellow
>    near the tip where it was dipped in something.
> 8. Widow's kiss: **three long black needles** fanned, as thin as wire, from a small **silver case** with a lid at the bottom
>    of the fan, its silver tarnished. The finest of the darts.
> 9. Goblin throwing knives: **one thin knife with no grip**, a flat leaf of grey iron wrapped at the base with a turn of
>    gut cord; a hole punched through its base.
> 10. Balanced knives: **one knife** whose blade **widens toward the point**, heavy at the tip, with a lead weight showing as
>     a **dull grey lump** at the top of the blade; a short iron handle with a ring.
> 11. Whisper knives: **one slim knife**, the blade **blackened with soot**, matt, only a faint grey edge; the grip a thin
>     strip of black rag. Almost invisible.
> 12. Nightfall knives: **one black steel knife** with a sharp leaf blade and a short crossbar, a **name scratched** into the
>     blade as a pale scratch line, a ring at the pommel with a scrap of a black leather bandolier strap through it.

### Sheet N: the undead's swords, axes and maces (twelve)

One-handed. Row 1 the swords and two axes, row 2 two more axes and the maces. On magenta. Cut with `--rows=2 --key=magenta
--keep-tilt=bearded_axe,draugr_war_axe,draugr_doom_axe,draugr_rime_axe ... rusted_sword:27 barrow_blade:28
legion_sword:24 grave_kings_blade:30 bearded_axe:22 draugr_war_axe:23 draugr_doom_axe:24 draugr_rime_axe:23
flanged_mace:22 barrow_maul:23:1.15 deathknell:23 mourning_mace:23`.

<!-- paint: art_source/gemini/weapons/sheet_n.png | attach: art_source/gemini/weapons/sheet_a.jpeg; art_source/gemini/weapons/sheet_d.jpeg; art_source/pixellab/previews/weapons.png | prefix: Create an image, 16:9, on a flat pure magenta background (#FF00FF, the same magenta everywhere). | note: the undead's one-handed weapons, on magenta -->

> [the weapon sheet above]
>
> Twelve weapons **of the undead**, in two rows of six, **on a flat pure magenta background**: weapons buried with the dead
> for centuries and dug up again in their hands. **Old, never shiny, never new, never glowing**: the barrow's **black iron**
> pitted with rust, the lost legion's **dark bronze** gone brown with **verdigris-green** at its edges, the draugr's **dead
> silver** inlay gone grey, **grave earth** in every crack, grips of rotted leather or bare wood black with age, a **pale
> frost** on the coldest.
>
> Row 1, left to right:
> 1. A rusted sword: an old grave-sword **eaten by rust**, its blade orange-brown and flaking, holes eaten through it near the
>    point, its edges still a thin grey line; a plain crossguard, the grip's leather rotted away to the bare wooden core.
> 2. A barrow blade: a straight sword laid in a barrow with its lord, its blade **dark grey-black iron**, still keen along a
>    narrow bright edge, a wide fuller full of **grave earth**; a crossguard of dark bronze; a pommel shaped like a closed eye.
> 3. A legion sword: a **short, broad, leaf-shaped sword** of **dark bronze**, its edges and point gone **verdigris-green**,
>    widest two thirds of the way up; a ribbed grip of yellowed bone and a **round bronze ball pommel**. Short and wide,
>    unlike any other sword.
> 4. The grave-king's blade: a king's long sword, its blade **black iron with a rime of pale frost** along the fuller, the
>    edges bright grey; a guard of **dead silver** shaped like two curled ravens; a grip of black leather; a pommel set with
>    a **dull grey stone**. Cold and regal, the longest of the row.
> 5. A bearded axe: an old northern axe, its bit on the LEFT with a **long beard** hooking down the haft, of **black iron
>    pitted with rust**; a haft of grey weathered wood split along its length and bound with old iron wire.
> 6. A draugr war axe: a long-bearded bit on the LEFT inlaid with **lines of dead silver** in knotwork gone grey, the iron
>    dark, the edge bright; a haft of black wood; **a strip of rotted cloth** hanging from below the head.
>
> Row 2, left to right:
> 7. The Doom axe, a barrow king's: a **broad, heavy bit** on the LEFT, its edge sweeping up into a point at the top corner,
>    black iron with **dead silver** along the edge's back like a frost line; a **crack** across the bit; the haft bound in
>    silver rings at the top and bottom.
> 8. The Rime axe: a bearded bit on the LEFT **furred with white frost**, little crystals standing up along its top edge and
>    beard, the iron beneath it blue-black; a haft of pale grey wood rimed white near the head.
> 9. A flanged mace: a **head of six iron flanges** standing out round a short iron haft, each flange a sharp triangle,
>    dark iron rusted at the tips; a plain leather grip black with age.
> 10. A barrow maul: a **heavy flanged maul**, its head a big block of dark iron ringed with **four thick flanges**, much bigger
>     than the flanged mace; a short haft of black wood bound with iron straps; **grave earth** caked between the flanges.
> 11. The Deathknell: a mace whose head is a **small bronze funeral bell** cast with **flanges** on its sides, dark bronze
>     with **verdigris-green** in the hollows, the bell's mouth at the top; a bronze haft; a clapper hanging inside the
>     bell's mouth.
> 12. A mourning mace: a **flanged mace wound in black funeral cloth**, the cloth wrapped round the haft and loose round the
>     head, the iron flanges showing through the rags; a long trailing **end of black cloth** hanging from the head.

### Sheet O: the undead's spears, greatswords and great axes (twelve)

All long. Row 1 the spears and two greatswords, row 2 two more greatswords and the great axes. On magenta. Cut with
`--rows=2 --key=magenta --keep-tilt=barrow_long_axe,draugr_broad_axe,wights_axe,hels_harvest ... old_spear:46
legion_spear:46 barrow_pike:48 deathless_spear:47 rusted_greatsword:40 barrow_greatsword:41 gravewarden_sword:42
draugr_kingsword:44 barrow_long_axe:44 draugr_broad_axe:41 wights_axe:42 hels_harvest:44`.

<!-- paint: art_source/gemini/weapons/sheet_o.png | attach: art_source/gemini/weapons/sheet_n.png; art_source/gemini/weapons/sheet_a.jpeg; art_source/pixellab/previews/weapons.png | prefix: Create an image, 16:9, on a flat pure magenta background (#FF00FF, the same magenta everywhere). | note: the undead's long weapons, on magenta -->

> [the weapon sheet above]
>
> Twelve long weapons **of the undead**, in two rows of six, **on a flat pure magenta background**, the same buried and
> dug-up arms as the first attached sheet: black iron pitted with rust, dark bronze gone **verdigris-green**, **dead
> silver** inlay gone grey, **grave earth**, shafts black with age, a **pale frost** on the coldest. Never shiny, never new,
> never glowing.
>
> Row 1, left to right:
> 1. A barrow spear: a **shaft black with age**, cracked along its length, with a **leaf-shaped iron head** pitted and dark,
>    a ring of corroded bronze where head meets shaft; a rotted leather strip hanging below.
> 2. A legion spear: a **narrow bronze head** gone **verdigris-green**, with a long thin socket, on a shaft that is **grey and
>    fibrous like bone**, not quite wood; a bronze butt-spike.
> 3. A barrow pike: the **longest of the row**, a long thin shaft of black wood with a **black leaf-shaped blade**, long and
>    narrow, and **iron langets** running a forearm down the shaft below it; a tattered black pennant.
> 4. A deathless spear: a spear that has outlived a hundred bearers: a **dark bronze head** worn thin and bright at its
>    edges, its shaft **wound with dozens of strips of old cloth and leather**, one over another, each from a different
>    hand; a **dead silver** collar.
> 5. A rusted greatsword: a long two-handed grave-sword **eaten by rust**, its blade orange-brown, its edges broken into a
>    **jagged line** in places; a long crossguard bent at one end; a long grip of bare black wood.
> 6. A barrow greatsword: a champion's two-handed sword, its long blade **dark iron with a bright edge**, a **runic band**
>    of pale grey inlay down its fuller (no letters that read, only lines); a heavy straight guard of bronze; a grip of
>    rotted leather showing the wood.
>
> Row 2, left to right:
> 7. A gravewarden's sword: the blade of the barrow-door guards, **very broad at the base** and tapering, its edge kept
>    **keen and bright** on a dark blade; a guard shaped like a **door's iron bar**; a pommel like a heavy iron key's bow.
> 8. A draugr kingsword: a great sword **as long as a grave is deep**, the longest blade of the sheet, its steel dark with a
>    **frost** along the fuller; a broad guard of **dead silver** with knotwork; a long grip bound in silver wire; a
>    pommel of a **raven's head**.
> 9. A barrow long-axe: a northern axe on a **haft as tall as a man**, black with grave earth; its bit on the LEFT small and
>    narrow for the length, with a long sweeping beard, dark iron; a band of corroded bronze below the head.
> 10. A draugr broad-axe: a **wide axe-bit** on the LEFT, as wide as it is tall, its face **inlaid with dead silver** in a
>     coiled serpent, the iron dark, the edge bright; a long haft of black wood.
> 11. A wight's axe: a great axe whose haft is **pale grey and cold**, **rimed with frost** its whole length; its bit on the
>     LEFT a long crescent of **blue-black iron**, frost on its back edge; a strip of grey cloth hanging stiff and frozen.
> 12. Hel's Harvest: a great axe whose bit on the LEFT is **shaped like a scythe blade**, a long curving crescent sweeping
>     down past the haft, its edge bright, the iron **black with a sheen of old blood-brown**; the haft wound with **bone
>     rings** like vertebrae; a skull-shaped iron cap at the butt. The grimmest weapon of all.

### Sheet P: the undead's bows and pila, and the orcs' javelins (ten)

All long. Two rows of five. On magenta. The javelins and pila are thin: cut them widened more, as sheet G's javelins.
Cut with `--rows=2 --key=magenta ... bone_bow:38 barrow_bow:40 grave_pilum:36:2 legion_pilum:37:2 barrow_pilum:38:2
deathless_pilum:39:2 orc_heavy_javelin:36:2 orc_barbed_javelin:37:2 orc_iron_spit:42:2 orc_chiefs_skewer:40:2`.

<!-- paint: art_source/gemini/weapons/sheet_p.png | attach: art_source/gemini/weapons/sheet_o.png; art_source/gemini/weapons/sheet_g.jpeg; art_source/pixellab/previews/weapons.png | prefix: Create an image, 16:9, on a flat pure magenta background (#FF00FF, the same magenta everywhere). | note: the undead's bows and pila, the orcs' javelins, on magenta -->

> [the weapon sheet above]
>
> Ten long missile weapons, in two rows of five, **on a flat pure magenta background**, in the style of the first attached
> sheet (the undead's buried arms) and drawn like the second attached sheet's javelins (thin and straight, at true length).
> The bows have their string on the RIGHT and their belly bulging LEFT. A **pilum** is the old legion's javelin: a wooden
> shaft with a **long thin iron shank** half its length, ending in a small point.
>
> Row 1, left to right (the undead's):
> 1. A bone bow: a bow made of **yellowed bone** in sections joined with black cord, uneven and knuckled, strung with **grey
>    grave-cord**; the grip wrapped in rotted leather.
> 2. A barrow bow: a long bow of **black yew**, dark and glossy with age, its tips capped in **corroded bronze**, strung with
>    a dark string; a grip of black leather. Strong, plain and dark.
> 3. A grave pilum: a pilum whose wooden shaft is **grey and cracked**, its long iron shank **rusted orange-brown**, its small
>    point bent a little; grave earth on the shaft.
> 4. A legion pilum: a pilum with a **pale ash shaft** and a long **soft iron shank** gone dark, a **bronze collar** where they
>    join, and a small square pyramid point. Plain and regular, a soldier's issue.
> 5. A barrow pilum: a pilum whose shank ends in a **barbed pyramid point**, its barbs turned back; the shank black iron; the
>    shaft black wood with a **lead weight** as a dull grey ball at the joint.
>
> Row 2, left to right:
> 6. A deathless pilum, the eagle-bearer's: a pilum of **dark bronze** from end to end, the shank and point **verdigris-green**
>    and never rusted; a small **bronze eagle's wing** cast on the collar. The finest of the pila.
> 7. An orc heavy javelin: a **shaft as thick as a wrist** of dark oak, with a heavy **iron cap and short thick point** of
>    black iron at the top, wound with rawhide at its middle; crude, short and heavy.
> 8. A barbed orc javelin: a thick shaft with a long black-iron head **covered in barbs** that point back, three pairs of
>    them, ugly; a red ochre band painted round the shaft.
> 9. An iron spit: a **roasting spit as long as a man**, all iron, black with old soot and grease, square in section, sharpened
>    to a point at the top, with a **bent crank handle** at the bottom from the hearth. The longest of the sheet.
> 10. A chief's skewer: a **black steel javelin**, slim and straight, its head a long narrow spike with a bright edge, the
>     shaft of black wood bound with **iron rings** every hand's width; a **knot of red horsehair** below the head. The
>     orcs' finest missile.

### Sheet Q: the four left over (four, written 2026-12-22; painted and in the game the same day, cut as below)

The orcs' three finest great cleavers and the wraith bow, which borrowed a picture with no prompt of their own (found by the test when
I to P went in). One row of four. On magenta. Cut with `--rows=1 --key=magenta --keep-tilt=orc_headtaker,orc_bonesplitter,orc_gutripper
... orc_headtaker:42 orc_bonesplitter:43 orc_gutripper:44 wraith_bow:41`, give each its `"picture"`, and take the four out of the
test's list (`progression_test`, *every enemy weapon has its own picture*).

<!-- paint: art_source/gemini/weapons/sheet_q.png | attach: art_source/gemini/weapons/sheet_i.jpeg; art_source/gemini/weapons/sheet_p.jpeg; art_source/pixellab/previews/weapons.png | prefix: Create an image, 16:9, on a flat pure magenta background, #FF00FF, the same magenta everywhere. | note: the last four enemy weapons: three orc great cleavers and the wraith bow -->
> [the weapon sheet above]
>
> **Four** weapons in **one row**, each as tall as the picture allows, with wide clear magenta between them. The first three are
> **orc** two-handed great cleavers: **black iron** hammered thick, the hammer marks showing, the edge on the LEFT ground to a bright
> band, on hafts as long as the blade and as thick as a wrist, made for two huge hands. They must be told apart by their outline
> alone. The fourth is a dead archer's bow. Nothing on any of them is thinner than a finger: they are shrunk very small.
>
> Left to right:
> 1. **The Headtaker**, a warchief's: a **long, straight, square-ended blade** of black iron like a door plank with an edge, its top
>    cut off flat; along its thick back on the RIGHT a row of **seven deep square notches**, one for every chief it has beheaded; a
>    band of **ochre-red war paint** across the middle of the blade; the haft dark oak wound with rawhide, a big iron ring at the butt.
> 2. **The Bonesplitter**, heavier: a **broad blade that swells toward the top** like a paddle or a butcher's chopper, widest at its
>    upper end, the edge on the LEFT one long bulging curve with a single great chip out of it; two round holes pierced near the
>    back; the blade riveted between two halves of a **split thighbone** that make the haft, bound with rusty wire.
> 3. **The Gutripper**, an orc smith's masterpiece: a blade whose top sweeps forward to the LEFT into a **long hooked beak**, the edge
>    under it a deep bright hollow curve like a bird's throat, the back on the RIGHT set with **three short curved iron teeth**
>    pointing up; the steel blackened, its edge mirror-bright; the haft of black bog oak with a grip of **red-dyed rawhide** and a
>    tuft of black horsehair at the butt.
> 4. **The wraith bow**, of the barrows: a tall war bow of **grey, dead, driftwood-pale yew**, split along the grain, belly to the LEFT, its
>    string on the RIGHT a twist of **white hair**; both tips are **antler points** gone green-black, and rags of a **grey burial
>    shroud** are wound round the grip and hang from it in two short torn strips. Cold and faded, never glowing, no ghost, no mist.
>    It must not look like the bone bow of joined bones or the dark barrow bow of the second attached sheet.

## Later sheets

- **Shields** (the code-drawn heater, tower and buckler, the factions' shields): seen from the front, a sheet of their own.
- **Redos of the PixelLab weapons** (the twelve of the start: sword, spear, axe, war axe, bow, greatsword, dagger, club,
  cleaver, war hammer, flail, crossbow), if sheet A's sword reads better than its PixelLab picture: the owner's call.
