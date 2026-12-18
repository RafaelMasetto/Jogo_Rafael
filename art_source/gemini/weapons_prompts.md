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

> Create an image, 16:9, on a flat pure chroma green background (#00FF00, the same green everywhere): a game sprite sheet of
> seven great two-handed mauls in one row, in crisp pixel art with a dark outline, in exactly the style of the attached
> sheet (the same chunky pixel art, the same upright pose, the same outline and palette), each maul standing perfectly
> straight up, seen flat from the side, the butt of the haft at the bottom and the head at the top, alone with clear green
> space all round it, none touching another, all seven about the same height, each as tall as a man to his shoulder. Each
> head is a heavy block set CROSSWAYS on the top of the haft, standing out to BOTH sides of it, wider than it is tall, its
> two ends the flat striking faces: never an axe's blade on one side, never a ball. The first three are made by men, in a
> village, a town forge and a master's workshop; the last four by orcs, brutal, crude, dark iron and dark wood. No hands, no
> shadows, no ground, no text, no numbers, no grid lines. Seven mauls, each unlike every other:
>
> 1. The mallet, a farmer's tool: a haft of plain pale ash, straight and smooth, a little shorter than the others; at its
>    top, crossways, a great barrel-shaped head of pale grey-brown elm wood, round in section, as thick as a man's thigh,
>    its two ends flat and bruised dark from driving fence posts, a thin iron hoop shrunk round each end to stop it
>    splitting. No iron but the hoops: wood, honest and cheap.
> 2. The war maul, a soldier's weapon from a town forge: a straight haft of dark oiled ash, wrapped in brown leather where
>    the hands go and fitted with two iron straps riveted down its upper part; at its top, crossways, a block of dark grey
>    forged iron, square in section, as long as a forearm, its edges bevelled, its two ends flat square striking faces worn
>    a little bright. Plain, solid, workmanlike: the maul to set beside a war hammer.
> 3. The knight's maul, a master's piece: a haft of black-stained ash banded every hand's width with a ring of bright steel,
>    a grip of oxblood-red leather; at its top, crossways, a head of polished steel, its RIGHT end a broad square face cut
>    with a grid of small pyramid teeth for grip, its LEFT end drawn out into a short thick spike curving a little down, a
>    small brass cap on top of the head where the haft comes through. Bright, precise, expensive: the finest of the seven.
> 4. The orc maul, the plainest of the orcs': a long straight haft of pale ash, scarred and greasy, wrapped at its bottom in
>    a strip of grubby brown leather tied off with cord; at its top, crossways, a stump of dark knotted hardwood the size of a
>    man's head, roughly round in section, its two ends sawn flat and split with old cracks, bound near each end by a rough
>    band of black iron hammered tight and nailed through with three square nails. Ugly and honest: the club of a strong arm.
> 5. The iron-shod maul: a haft of dark brown ash with two long iron straps riveted down its upper third; at its top,
>    crossways, a block of black iron the size of a head, rough-cast and pitted, its edges uneven, its two ends flat striking
>    faces scarred with dents; a thick crude iron collar where the haft goes through the block, its rivets standing out.
>    Squarer and heavier than the orc maul, all iron at the head, but cruder than the man-made war maul.
> 6. The ram's-head maul: a haft of black-stained wood wound in a spiral with thick dark leather; at its top a head cast in
>    dull dark bronze in the shape of a ram's skull seen from the side, its broad brow the striking face on the RIGHT end and
>    the back of the skull the other face on the LEFT, a great ridged horn curling round and down on each side of the skull,
>    the empty eye socket a deep black hole, the bronze green-black in the hollows. Unmistakably a skull.
> 7. The Gatebreaker, a warchief's maul: the longest and heaviest of the seven, its haft thick and black, banded every hand's
>    width with a ring of dull gold; at its top, crossways, a huge iron cylinder like the head of a battering ram, as wide as
>    a man's shoulders, studded all round with rows of square rivets, its two flat ends ringed with gilded bands, a short
>    thick chain hanging from its middle with three big yellowed teeth threaded on it. Grand, gilded, brutal: a weapon that
>    broke a castle's gate.

**When it is cut**: Claude copies the war maul's picture to `assets/units/weapons/maul.png` and to
`art_source/gemini/figures/refs/maul.png`, gives the seven mauls their own `"picture"` and `"art": "maul"` (each keeping
its tint), and then the figures' maul sheets (`figures_12_elf_female.md`, sheets 9a and 9b) can be painted. Before switching
the art, Claude checks what the sets without maul frames (every set but the elf woman's, for now) would play with it
(`Paperdoll.attack_clips` falls back clip by clip), and keeps the war axe's art for them if they would lose their swing.

## Later sheets (written once sheet A is approved)

- **The orcs' lines** (about 30: hewers, clubs, great cleavers, great axes, mauls, horn bows, cleavers, hammers), in sheets
  of twelve, from their names and descriptions in `GameData.WEAPONS`.
- **The goblins' lines** (about 25: knives, hook blades, spears, pole-cleavers, bows, crank crossbows, scrap swords). Goblin
  weapons may carry green rags: cut those sheets on magenta (`--key=magenta`, the background asked as #FF00FF).
- **The undead lines** (about 20: barrow blades, legion spears, draugr axes, maces, greatswords, long axes, bone bows).
- **Shields** (the code-drawn heater, tower and buckler, the factions' shields): seen from the front, a sheet of their own.
- **Redos of the PixelLab weapons**, if sheet A's sword reads better than its PixelLab picture: the owner's call.
