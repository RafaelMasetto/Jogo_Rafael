# Armor, shields and accessories: Gemini prompts (step 33f-2)

Step 33e put everything worn on paths through the five grades (`docs/armor_paths.md`, `GameData.ARMOR_PATHS`) and 33f-1
filled them: 38 new pieces, art borrowed until now. This file is the painted part of their art, for the owner to paint in
Gemini by hand (`CLAUDE.md`); Claude cuts the sheets and wires them in. **The grades must read at a glance**, in every
sheet: a **Common** piece is plain, rough and cheap (iron, wood, leather, cord, a little rust); a **Quality** one clean and
well made; a **Professional** one a soldier's pride (bright steel, good leather, a little brass); a **Masterwork** one a
master's, mirror-bright, with a maker's mark; a **Named** one old and famous, the one thing in its row you would look at
twice, each with its own story (`"story"` in `GameData.ARMORS`).

| Sheet | What | Background | Saved as | Cut by |
|---|---|---|---|---|
| A | the 15 accessories: amulets, rings, medallions, one row each, Common to Named | charcoal grid (icons) | `art_source/gemini/armor/sheet_a.png` | `tools/cut_icon_sheet.gd` |
| B | the 5 gloves, Common to Named | charcoal grid (icons) | `art_source/gemini/armor/sheet_b.png` | `tools/cut_icon_sheet.gd` |
| C | the 10 bucklers and round shields, Common to Named | chroma green | `art_source/gemini/armor/sheet_c.png` | `tools/cut_weapon_sheet.gd` |
| D | the 10 heaters and tower shields, Common to Named | chroma green | `art_source/gemini/armor/sheet_d.png` | `tools/cut_weapon_sheet.gd` |

**Not here**: the body armor, helmets, leggings, boots and gloves **worn on the figures** are paper-doll layers, made in
PixelLab (the rules: PixelLab for the figures and their gear), a layer for each figure set (*PixelLab layers*, at the end);
their attack and death sheets get the new pieces as Gemini layers later (step 25's way, `figures_12_prompts.ps1`), when a
set's sheets are painted. The peoples' own shields and accessories come with the enemy weapon sheets (after step 33g,
`weapons_prompts.md`, *Later sheets*).

## How to paint a sheet

1. A new Gemini chat (Helium, thinking on High). Or the paint queue (`tools\paint_queue.ps1`): it copies each sheet's text and files, and files the picture.
2. **Sheets A and B** (icons): attach **`art_source/gemini/action_icons/sheet_b.jpeg`** and
   **`art_source/gemini/action_icons/sheet_e.jpeg`** (the icon style to copy, as the supply icons do), and for B the
   sheet A you kept too; ask for a **wide 5:3** picture for A, a **wide 5:1** for B. **Sheets C and D** (shields): attach **`art_source/gemini/weapons/sheet_a.jpeg`** (the weapons' style: the
   same pixel art, outline and palette) and ask for **16:9**.
3. Paste the whole text of the sheet in one go.
4. Save it as named above (a second try `sheet_a_2.png`...). PNG is best; JPEG or WebP do too.

If Gemini writes words or numbers: *"The same sheet with no text, letters or numbers anywhere."* If the grid comes out
uneven (A, B): *"Redo it as an exact 5x3 grid of equal square cells, every icon centred in its own cell."* If a shield
leans or turns (C, D): *"Redraw shield N facing straight at the viewer, upright."* One piece wrong: ask for it again by
its number (left to right, top row first).

## The icon style (the start of sheets A and B)

<!-- paint-style: icon style -->
> A sheet of item icons for a grim, low-fantasy mercenary game, arranged as an exact grid of equal square cells separated
> by thin near-black lines. Each cell holds one object, centred, with a margin all round, on a plain very dark charcoal
> background. Painted style: bold, simple silhouettes that read at 32 pixels, a dark outline around each object, detailed
> but restrained shading, a clear light side and shadow side, lit by warm firelight from the upper left. Each object is
> seen a little from above and in front, lying or hanging as it would on a dark cloth. **Each row climbs from cheap to
> priceless, left to right**: the first a poor soldier's trinket, the second clean and well made, the third a veteran's
> pride, the fourth a master's work, mirror-bright with a maker's mark, the fifth an old, famous piece with a story, the
> one thing on the sheet you would look at twice. No text, no letters, no numbers, no runes that read as writing, no
> frames inside the cells, no glow, no magic sparkles, no people, no hands.

## Sheet A: the accessories (5x3, 15 icons)

The amulets give Resolve, the rings Initiative, the medallions both. Cut to `assets/ui/item_icons/<id>.png` (32x32, as
the three Pixel Engine icons there; this sheet replaces those three too, so the fifteen look like one set: the owner's
call once it is cut).

<!-- paint: art_source/gemini/armor/sheet_a.png | attach: art_source/gemini/action_icons/sheet_b.jpeg; art_source/gemini/action_icons/sheet_e.jpeg | prefix: Create an image, wide 5:3. | grid: 5x3 -->
> [the icon style above]
>
> An exact 5x3 grid: row 1 five amulets on cords, row 2 five finger rings, row 3 five medallions on ribbons or chains,
> each row from cheap (left) to priceless (right). The 15 icons, left to right, top to bottom:
>
> Row 1, the amulets (worn at the throat for courage):
> 1. **A bone amulet**: a single long, yellowed animal fang, a wolf's or a big dog's, bored through at its root and hung
>    on a frayed loop of brown leather thong, knotted twice; the tooth chipped at its tip and stained dark at the root.
>    Cheap, rough, a soldier's charm. Colour: old bone yellow against dark leather.
> 2. **A saint's pendant**: a small flat figure of a saint cast in dull grey pewter, standing with hands folded, the face
>    worn almost smooth by thumbs, hung on a plain leather cord with a single blue glass bead above it. Clean, simple,
>    blessed at a roadside shrine. Colour: soft pewter grey and one bead of cobalt blue. It must **not** look like a
>    crucifix or a coin.
> 3. **An oathstone**: an oval river stone, black and polished smooth, as big as a thumb, cut across its face with a
>    deep carved line of old knotwork (not letters), the cut filled with white chalk so it shows; bound to a braided
>    black cord by a neat cage of thin iron wire. Heavy, dark, serious. Colour: glossy black stone, white-filled carving.
> 4. **An iron torc**: a thick open neck-ring of twisted black iron, its two ends swelling into heavy knobs shaped like
>    bulls' heads facing each other across the gap, the twist polished bright on its ridges and dark in its grooves; a
>    tiny maker's stamp on one bull's brow. A master smith's work, no cord: the ring itself is worn. Colour: black iron
>    with bright steel ridges.
> 5. **The Widow's Locket**: a small oval locket of worn gold, its lid open on a tiny hinge; inside, behind a sliver of
>    old glass, a curled lock of dark auburn hair tied with a thread of red silk; the gold rubbed thin and dented on one
>    side, as if it stopped a blow; on a fine gold chain broken once and mended with a twist of iron wire. Tender, old,
>    worn smooth by a thumb for years. Colour: soft old gold and a lock of auburn hair. The most precious of the row.
>
> Row 2, the rings (worn on the finger for quickness):
> 6. **A copper ring**: a plain band of copper, a little bent out of round, green-brown verdigris in the scratches, nothing
>    set in it. Cheap and honest. Colour: dull copper with green in the scratches.
> 7. **A silver ring**: a clean band of polished silver with a small round blue stone set in four little claws. Well made
>    and plain. Colour: bright silver and a pale sky-blue stone.
> 8. **A falconer's ring**: a broad silver signet whose bezel holds an oval stone of clear golden amber, a dark slit in
>    its middle like a bird's pupil (a falcon's eye), the band chased with two small feathers wrapping round to the back.
>    A veteran's pride. Colour: silver and glowing honey amber.
> 9. **A gilded ring**: a heavy ring of gilt steel, its shoulders shaped as two hands clasping a square-cut deep red
>    stone, mirror-bright, a tiny maker's mark inside the band where it shows. A master goldsmith's work. Colour: bright
>    gold and garnet red.
> 10. **The Ring of the Drowned Queen**: a slender ring of pale greenish-white gold, worn thin, set with a single
>    tear-shaped pearl gone faintly grey, and around the band a tiny wave pattern; a strand of dried dark river-weed still
>    caught under the pearl's setting, beads of water on the gold. Cold, sad, royal. Colour: pale water-gold and grey
>    pearl. Unmistakably not the gilded ring: thin, pale, wet, a pearl.
>
> Row 3, the medallions (hung on the breast for both courage and quickness):
> 11. **A tin medal**: a small dull tin disc stamped with a crude crossed-swords mark, worn soft, on a short faded strip
>    of brown-red ribbon with a frayed end and a bent pin. Cheap, given out by the hundred. Colour: dull tin grey and faded
>    rust-red ribbon.
> 12. **A silver medal**: a clean round silver medal stamped with a little tower (a city's walls) and a beaded rim, on a
>    neat ribbon striped blue and white, with a small silver bar at the top. A militia's honour for a siege held. Colour:
>    clean silver, blue and white ribbon.
> 13. **A bronze medallion**: a heavy cast bronze disc as wide as a palm's middle, a stag's head in relief with a ring of
>    oak leaves around it, the high parts rubbed bright, green in the hollows, on a short dark iron chain. A veteran's
>    pride. Colour: warm bronze with green patina.
> 14. **A gilded medallion**: a gilt medallion in a frame of small pointed rays, its centre a shield of deep blue enamel
>    with a white lion standing on it, on a chain of flat gold links, mirror-bright, a maker's stamp on the top link. A
>    lord's household guard's, a master's work. Colour: bright gold and royal blue enamel.
> 15. **The Captain's Star**: an eight-pointed star of old red-gold, worn smooth at the points, a black-and-gold ribbon
>    knotted through its top ring and dark with old blood at one edge; at its heart a small round of black enamel cracked
>    across, and on one point a nick where a blade once caught it. Old, famous, passed from hand to hand. Colour:
>    red-gold, black and gold. The most precious of the row.

Cut (Claude): `tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd
-- --grid=5x3 --inset=12 --trim --size=32 res://art_source/gemini/armor/sheet_a.png res://assets/ui/item_icons bone_amulet
saints_pendant oathstone iron_torc the_widows_locket copper_ring silver_ring falconers_ring gilded_ring
ring_of_the_drowned_queen tin_medal silver_medal bronze_medallion gilded_medallion the_captains_star` (to keep a Pixel
Engine icon, put `-` in its place).

## Sheet B: the gloves (5x1, 5 icons)

Cut to `assets/ui/item_icons/<id>.png` (32x32); the game draws its own small glove until then (`PixelArt.glove_image`),
and loads these once `PixelArt.item_texture` reads the hands from that folder (Claude, when it is cut). On the figures,
the gloves are a PixelLab layer (*PixelLab layers*, below).

<!-- paint: art_source/gemini/armor/sheet_b.png | attach: art_source/gemini/action_icons/sheet_b.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/gemini/armor/sheet_a.png | prefix: Create an image, wide 5:1, in exactly the same style as the attached sheets. | grid: 5x1 -->
> [the icon style above]
>
> An exact 5x1 grid of five square cells in one row. Five right-hand gloves, each seen from the back of the hand, fingers
> up, thumb out to the left, the cuff at the bottom, from cheap (left) to priceless (right):
>
> 1. **Leather gloves**: a thick riding glove of dark oiled brown leather, its seams sewn with pale thread, the palm side
>    worn shiny where it shows at the thumb, a short cuff tied with a thong. Plain, cheap, a working glove. Colour: dark
>    brown leather.
> 2. **Riveted gloves**: a glove of tan leather with rows of small round iron studs riveted over the back of the hand and
>    along each knuckle, a longer cuff with a buckle strap. Clean and well made. Colour: tan leather and grey iron studs.
> 3. **Mail mittens**: a mitten of fine steel mail sewn over a padded glove, the four fingers in one bag of rings, the
>    thumb separate, a leather palm edge showing, a padded cuff of dark red cloth. A soldier's pride. Colour: grey mail
>    and a dark red cuff.
> 4. **Plate gauntlets**: an hourglass gauntlet of bright articulated steel plates, a flaring bell cuff, overlapping lames
>    over the fingers, the knuckles ridged, brass rivets, mirror-bright, a tiny maker's mark on the cuff. A knight's,
>    a master armourer's work. Colour: bright steel and small brass rivets.
> 5. **The Saint's Hands**: a gauntlet of old steel blued almost black, its cuff edged in worn gold, on its back a small
>    gold sunburst, and across the palm edge a long bright scar in the steel where it once caught a falling blade; a strip
>    of faded white linen (a relic's wrapping) tied round the wrist. Old, holy, famous. Colour: blue-black steel and old
>    gold. The most precious of the row, and nothing like the plate gauntlet beside it: dark, gold-edged, scarred.

Cut (Claude): `... cut_icon_sheet.gd -- --grid=5x1 --inset=12 --trim --size=32 res://art_source/gemini/armor/sheet_b.png
res://assets/ui/item_icons leather_gloves riveted_gloves mail_mittens plate_gauntlets the_saints_hands`.

## The shield style (the start of sheets C and D)

Shields are held in the far hand on the figures and shown as items in the market and the Company screen: one picture
each, **seen straight from the front**, upright, the top at the top. Today they share a picture by kind
(`assets/units/weapons/<look>_shield.png`, or drawn in code); each gets its own (`"picture"` on the shield, read by
`Paperdoll`: Claude adds that when the sheets are cut). **Sizes in the game** (the human figure 45 px): a buckler 12 px,
a round shield 20 to 22, a heater 22 to 24, a pavise or tower shield 30 to 32 (`cut_weapon_sheet.gd` heights below).

<!-- paint-style: shield style -->
> Create an image, 16:9, on a flat pure chroma green background (#00FF00, the same green everywhere): a game sprite
> sheet of ten medieval shields in crisp pixel art with a dark outline, in exactly the style of the attached weapons
> sheet (the same chunky pixel art with few colours, the same outline, the same muted, worn, grimdark palette), in two
> rows of five, **each shield seen straight from the front**, upright, flat to the viewer, not tilted, not turned, alone
> with clear green space all round it, none touching another, at their true sizes beside each other. Each row climbs from
> cheap (left) to priceless (right): a plain, rough first shield, a clean well-made second, a soldier's pride third, a
> master's mirror-bright fourth with a maker's mark, and an old famous fifth with its own story. No hands, no arms, no
> straps seen from behind, no shadows, no ground, no text, no letters, no numbers, no heraldic writing, no grid lines.

## Sheet C: bucklers and round shields (2 rows of 5)

<!-- paint: art_source/gemini/armor/sheet_c.png | attach: art_source/gemini/weapons/sheet_a.jpeg -->
> [the shield style above]
>
> Row 1, five **bucklers** (small round fist-shields, as wide as a forearm is long, the smallest shields of the sheet):
> 1. **A buckler**: a plain disc of dark hammered iron, a little dished, a round boss in the middle, a few dents and a
>    brown rust bloom at the rim. Plain and cheap.
> 2. **A steel buckler**: a clean disc of grey steel, smooth and evenly dished, a neat raised boss, a rolled rim polished
>    bright. Well made.
> 3. **A spiked buckler**: a steel buckler with a long sharp spike standing out of its boss straight at the viewer (seen
>    head-on as a bright point in a ring), concentric hammered rings around it, a brass rim. A veteran's, as much a
>    weapon as a guard.
> 4. **A duellist's buckler**: a mirror-bright steel buckler with a rim bent into small hooks all round (to catch a
>    blade), a fluted boss like a flower, a tiny maker's mark stamped near the rim. A master's.
> 5. **The Master's Buckler**: an old buckler of dark blued steel whose whole face is scored with thousands of fine bright
>    scratches crossing in every direction (ten thousand turned blows), the boss worn to a bright dome, a thin gold rim
>    worn through to the steel in places. Old and famous; nothing like the others: dark, scarred all over, a gold rim.
>
> Row 2, five **round shields** (as wide as a man's chest, made of boards):
> 6. **A wooden shield**: plain linden boards, unpainted pale wood gone grey, a dark iron boss, cut and chipped at the
>    edge, no rim. Plain and cheap.
> 7. **An iron-rimmed shield**: linden boards painted a plain dull green, a clean iron rim nailed round the edge, a
>    round iron boss. Well made.
> 8. **A reinforced shield**: boards faced with hard brown leather and crossed with four iron bands from the boss to the
>    rim, studded with rivets, a heavy boss. A soldier's pride.
> 9. **A bossed war shield**: a master's round shield faced with dark red leather over steel, a great polished steel
>    boss as wide as a hand in the middle, a bright steel rim, a ring of brass rivets, a maker's stamp on the boss.
> 10. **The Sea-King's Board**: an old round shield painted with a black longship on a sea of faded blue and white waves,
>    its rim bound in salt-whitened bronze, the paint flaking, a green-bronze boss, a few barnacles still crusted near the
>    bottom edge. Old and famous: the only painted scene on the sheet.

Cut (Claude): `tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_weapon_sheet.gd
-- --rows=2 --keep-tilt=buckler,steel_buckler,spiked_buckler,duellists_buckler,the_masters_buckler,wooden_shield,iron_rimmed_shield,reinforced_shield,bossed_war_shield,the_sea_kings_board
art_source/gemini/armor/sheet_c.png buckler:12:1 steel_buckler:12:1 spiked_buckler:12:1 duellists_buckler:13:1
the_masters_buckler:13:1 wooden_shield:20:1 iron_rimmed_shield:20:1 reinforced_shield:21:1 bossed_war_shield:22:1
the_sea_kings_board:22:1` (round things: no widening).

## Sheet D: heaters and tower shields (2 rows of 5)

<!-- paint: art_source/gemini/armor/sheet_d.png | attach: art_source/gemini/weapons/sheet_a.jpeg; art_source/gemini/armor/sheet_c.png | note: sheet C is attached too, for the same style -->
> [the shield style above]
>
> Row 1, five **heater shields** (a knight's shape: a flat top, sides curving down to a point, as tall as a man's
> chest):
> 1. **A board heater**: boards under stretched rawhide, pale and blotchy, no paint, a plain iron rim only at the top,
>    scuffed. A militia's, plain and cheap.
> 2. **A painted heater**: faced with linen and painted in two colours split down the middle, dull yellow and black, an
>    iron rim all round. Clean, well made, a soldier's colours.
> 3. **A heater shield**: a soldier's heater of laminated wood, painted deep blue with a single white chevron, a bright
>    steel rim, a little scarred. A soldier's pride.
> 4. **A knight's heater**: mirror-bright steel over laminated wood, painted in quarters of crimson and gold with a black
>    lion in one quarter, a gilt rim, a maker's stamp at the top corner. A master's work.
> 5. **The Last Blazon**: an old heater whose arms are faded almost away (a silver tower on a field of green gone grey),
>    split by a long crack mended with iron staples, its top edge cut deep by many blows, a black mourning ribbon tied
>    through a rivet hole. Old and famous; dark, faded, mended.
>
> Row 2, five **tower shields and pavises** (tall rectangles a man can hide behind, as tall as he is to the chin, the
>    tallest of the sheet):
> 6. **A wicker pavise**: a tall rectangle of woven grey-brown willow over a frame of poles, the weave plain to see, a
>    few broken withies sticking out, a pole foot at the bottom. Cheap and light.
> 7. **A boarded pavise**: a tall shield of planks under grey canvas, a raised ridge running down its middle, iron
>    corners. Well made.
> 8. **An iron-faced pavise**: a tall plank pavise faced with overlapping sheets of dark iron, rows of rivets, a small
>    square peep-hole near the top, a heavy ridge. A soldier's pride, heavy enough to stand on its own.
> 9. **A tower shield**: a tall curved shield of steel-bound oak painted dark red with a bright steel rim and a long
>    steel spine down the middle, mirror-bright fittings, a maker's stamp. A master's work.
> 10. **The Doorward**: an old castle door cut down into a shield: dark oak planks, black iron strap hinges still on it,
>    a great ring knocker in the middle, arrows' broken shafts stuck in the wood, scorch marks at the bottom. Old and
>    famous; unmistakably a door.

Cut (Claude): `... cut_weapon_sheet.gd -- --rows=2 --keep-tilt=board_heater,painted_heater,heater_shield,knights_heater,the_last_blazon,wicker_pavise,boarded_pavise,iron_faced_pavise,tower_shield,the_doorward
art_source/gemini/armor/sheet_d.png board_heater:22:1 painted_heater:22:1 heater_shield:23:1 knights_heater:24:1
the_last_blazon:24:1 wicker_pavise:30:1 boarded_pavise:30:1 iron_faced_pavise:31:1 tower_shield:32:1 the_doorward:32:1`.

## When the sheets are cut (Claude)

- A and B: the icons go to `assets/ui/item_icons/`; `PixelArt.item_texture` reads the hands from there too (today only the
  accessories); the progression test's list of pieces drawn in code shrinks.
- C and D: each shield gets `"picture": "<id>"` and `Paperdoll` holds and shows its own picture (today a shield's picture is
  its `look`'s); the figures still draw the shield where they hold one.
- Then `--headless --import`, the eight suites, window shots of the market and the Company screen.

## PixelLab layers (Claude, not Gemini: ask the owner before spending credits)

The paper-doll layers the figures wear, made with PixelLab's `character_equipment` on each figure set (as the gambeson,
the chainmail and the helmets were, step 8d), named `<slot>-<item>` (`top-ring-jerkin`, `head-sallet`...). Until made,
the pieces wear the nearest layer recoloured (`"art_as"`, a helmet's `look`), which already works:

- **Body armor**: ring jerkin, old breastplate, duellist's brigandine, The Red Jack.
- **Helmets** (by look today: open `helmet`, closed `closed_helmet` / `great_helm`): spangenhelm, sallet, bascinet, barbute,
  The Bellman's Kettle, The Houndskull; and the kettle hat, which still borrows the iron helmet.
- **Legs and feet**: splinted leggings, The Marcher's Greaves, iron-toed boots, splinted boots, The Long Road.
- **Hands** (new: the figures draw no gloves yet): a `hands-` layer for each set, five pieces, and `Paperdoll` drawing it
  over the arms (the near hand holds the weapon, the far one the shield or bow); then the gloves in the figures' Gemini
  action layers.
