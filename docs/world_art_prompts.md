# World map art: prompt sheet

Prompts for the world map art (the *World art* step of `docs/todo.md`). The tone is **grimdark-ish**: bleak,
weathered, overcast; mud, palisades, gibbets, dead trees. Everything ends up in one muted palette of 32 colours
(`tools/snap_palette.gd`).

## Art direction

Since 2026-12-08 every **new** piece of pixel art steers toward the look of The Iron Oath. Take its qualities,
never its assets or its exact look:

- packed with detail at a size that can hold it: armour plates, straps, worn cloth, cracked timber, wet stone;
- careful, detailed shading and crisp pixels (no blur, no soft gradients on the figures themselves);
- dark and muted, lit by warm firelight or cold daylight, with clear light and shadow sides;
- battle figures bigger on screen (drawn at a whole-number scale, not more art pixels: see *What the reference
  taught* below), with many animation frames (idle breathing, wind-up and follow-through, hit reactions, brutal
  deaths); battlefields layered, with depth;
- and always our own: see *Keeping it our own* below.

Only the look changes, not the structure: units stay paper dolls. Each one is a plain base model (by race and
sex), and every equipped item is its own layer, drawn on the model and changing its look, for every animation
frame. Never bake gear into a figure.

In PixelLab ask for high detail and detailed shading; battle figures stay at today's size (the target below),
scenery and illustrations take the larger sizes. Don't match a new piece to the
older, simpler art already in the game: that art gets redrawn later (art step 10 of `docs/todo.md`). Painted
art (portraits, location pictures, talents) stays painted and must sit well beside the pixel art.

### Keeping it our own

The Iron Oath is a reference for qualities, never a source. Nothing of it goes into the project: no screenshots
in the repository, no pictures of it given to PixelLab or Gemini as references, no prompts that name it, and no
figure, costume, palette, interface or battlefield copied from it. What makes ours our own:

- **Our world and its gear.** Every figure comes from `docs/world_lore.md`: the six regions, the noble houses'
  colours and sigils, the faction gear themes (orc bone and hide, goblin patches, the draugr's rusted mail).
  Its gear is plain and worn mercenary kit, not hero costumes: quilted cloth, mended mail, hoods, rope belts.
- **Our proportions.** Stocky, grounded bodies with big hands and heads a little large for the body, so faces and
  helmets read at a small size; dwarves broad, elves tall and narrow, goblins hunched, orcs heavy-shouldered.
- **Our palette and light.** The grimdark world palette (`tools/snap_palette.gd`) for the ground and the scenery;
  cold overcast daylight by default, firelight as the game's own tint of the board; blood and heraldry the only
  strong colours.
- **Our board.** A square grid seen from a low three-quarter view, not hexes; battlefields built from our own
  map regions (moor, snow, desert, forest, the lairs).
- **Our motion.** Heavy, weighty blows with a clear wind-up, the paper-doll gear moving with the body, and deaths
  that leave the body on the ground for the rest of the battle.

### What the reference taught (2026-12-09)

Measured on two battle screenshots of its store page (1920x1080), only to learn sizes:

- **The figures are not big in art pixels.** A standing man is about **38-42 art pixels** tall, drawn at a clean
  **3x** on a 1080p screen (that is 2x on our 1280x720 canvas), so about 11% of the screen's height. Ours are about
  45 art pixels tall (a 48 px PixelLab body on a 76 px canvas), at **1.5x**, about 9% of the height.
- **So the difference is not size but treatment:** whole-number scaling, so every art pixel is the same square
  (at 1.5x with nearest filtering, ours come out one or two screen pixels wide at random, which reads as rough);
  hand-placed shading with clear light and shadow sides; real animation frames instead of tweens of one picture;
  and a lit, layered battlefield behind the figures.
- **The first draft (96 px figures) is withdrawn.** It would have doubled the art pixels of every figure and
  every paper-doll layer, made every animation about three times dearer, and thrown away the 14 masters and their
  gear already made, for a finer look that is further from the 16-bit feel we want.

### The target for battle figures (step 10, revised 2026-12-09)

| | Today | Target |
|---|---|---|
| Canvas | 76 px masters (48 px bodies, 68-80 with items) | **the same**: today's masters and gear are kept |
| Body height | about 45 px | the same (dwarves and goblins shorter, as now) |
| On screen | 1.5x, uneven pixels | **2x**, every pixel a 2x2 square; the battle tile grows to fit (the battle view, after step 8) |
| Facings | one, south-east, mirrored for the enemy | the same |
| Idle | 1 frame, sunk 1 px by a tween | **8 frames** of breathing (a loop of about 1.2 s) |
| Attack | a tween lunge | **8-12 frames**: wind-up, the blow, follow-through and recovery |
| Hit | a tween shake | **6 frames** of recoil and recovery |
| Death | the picture tips over and fades | **7-12 frames** ending on the ground; the last frame stays as the corpse |
| Walk | a tween slide | **6-8 frames**, one step cycle per tile |

- **Light**: one key light from the upper left (the figure faces south-east, so its front is lit), cold daylight.
- **Colours**: each figure under about 48 colours, muted; checked beside the world palette, not snapped to it.
- **Layers**: each item keeps its one layer, drawn on the master's rotation as today, and code moves it with the
  body on every frame (*The free way* below); `character_equipment dress_animation` (about 6 generations per item
  per animation) only where a pose leaves the rest pose too far, for the most-seen items.
- **Weapons and shields** stay pictures placed in code at the hand, as today, now at the hand's place on each
  frame (see *The free way* below): drawing them as items on every frame costs too much.
- **Battlefields**: painted backdrops in layers (a blurred foreground strip, the fighting ground, a background),
  dark and muted, in the 16-bit feel.

### The test unit and its price

The human man master (`6d6a245d-62fe-4842-a22e-184e413234ea`) with the four starting items he already wears
(wool trousers, leather boots, gambeson, hood) and one new short sword as a hands item, south-east only:

| Piece | How | Generations |
|---|---|---|
| Idle | template `fight-stance-idle-8-frames` (or `breathing-idle`, 4) | 1 |
| Attack | v3 or pixminimax, 8-12 frames, a heavy overhead blow | 2-3 |
| Hit | template `taking-punch` (6) | 1 |
| Death | template `falling-back-death` (7) | 1 |
| Walk | template `walking-8-frames` | 1 |
| Short sword | `make_item`, `slot="hands"` | 6 |
| Dressing the five items on the five animations | `dress_animation`, priced by PixelLab only once an animation exists (`estimate=true`, free) | unknown |
| One test battlefield | `create_image_pro`, 320x180 at 4x | 10 |
| Retakes (animation is hit and miss: two or three takes are normal) | | about 10 |

About **32 generations before dressing**. 282 generations were left until 2027-01-07, and step 8d needs some for
leggings, chausses, boots and accessories.

**Dressing is the dear part (measured 2026-12-09).** The idle was made (template `fight-stance-idle-8-frames`,
south-east, group `a946404a-fde6-4abc-a816-d28b1a5adbff` on the human man master, 1 generation; a fists-up
stance, fine as a base but a boxer's guard). `dress_animation` of his four worn items on those 8 frames is priced
at **24 generations**, about 6 per item per animation, plus 2 for each retry of a cut-out that comes back empty.
So the full test unit (5 items on 5 animations) would cost about 150 for dressing alone, and the whole roster
(14 masters, their gear and every animation) thousands: far beyond 2000 a month. Dressing every item on every
frame through PixelLab can only be done for a few items and animations; the rest needs a cheaper way (see 10b in
`docs/todo.md`).

Then compare, side by side, in a test scene of its own: today's figure at 1.5x, the same figure at 2x, and the
animated test unit at 2x on the test battlefield. Check that every item layer lines up on every frame. Only after
step 8 is merged: decide the battle view (tile size, camera, how much of the board fits) and fold it into the game.

### The free way: today's layers follow the animation (tested 2026-12-09)

With step 8 the gear grows to seven slots and about ten items per master, so PixelLab dressing (about 6
generations per item per animation) cannot be the main way. The free way: animate only the **bare** master in
PixelLab, and let code move every existing item layer with the body, frame by frame. `tools/anim_fit_test.gd`
does it: for each frame it finds where every 4x4 block of the body came from in the rest pose (block matching),
pulls each item layer through that motion, and puts the weapon at the moved hand, as the game places weapons
today (weapons stay in code, at the hand, not drawn on each frame by PixelLab). The sources and results are in
`art_source/pixellab/step10/` (`idle/` the frames and the rest pose, `fit_test.png` and `fit_test_zoom.png` the
sheets: today's figure at 1.5x and 2x, the bare frames, the dressed frames).

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/anim_fit_test.gd -- --zoom=5
```

What it showed, on the 8-frame idle:
- **Whatever keeps the rest pose follows well:** the hood, the face and hair, the gambeson's body, the trousers and
  the boots ride the breathing and the sway without tearing.
- **Whatever leaves the rest pose breaks:** this idle is a fists-up guard, so the far arm is raised, unlike in the
  rotation the items were drawn on. Its sleeve tears into smears, the bare fist shows through, and the sword stays
  low at the hip while the hands are up.
- So the free way needs **animations that stay close to the rest pose** (arms down, the weapon hand where the
  rotation has it): breathing, walking, a hit recoil, and attacks that swing from the rest pose. Each animation
  must also give the weapon hand's path (the tool finds it; it needs the hand to be visible on every frame).
- Big pose changes (an overhead swing, a fall) still need art drawn in that pose: PixelLab dressing for those
  frames of the most-seen items only, or the tween kept for them.
- The fight-stance idle is not used.

**The arms-down idle works.** The `breathing-idle` template (4 frames, south-east, 1 generation, group
`7b107b74-f573-4ff4-bfd8-44526b51f068`, frames in `art_source/pixellab/step10/breathing/`) keeps the rest pose:
the hood, gambeson, trousers, boots and sword follow every frame with no tearing, only a stray pixel or two at the
hood's edge, and the sword rises and falls with the hand (sheet `fit_breathing_zoom.png`, run with
`--frames=res://art_source/pixellab/step10/breathing`). Its motion is gentle (4 frames, 1-2 px), a calm stance
rather than a guard. So the free way is good for idles.

**The walk mostly works.** The `walking-8-frames` template (south-east, 1 generation, group
`87e28683-5c7e-4024-b978-fc90d28c178f`, frames in `art_source/pixellab/step10/walk/`): the hood, the gambeson and
the sword follow every step. The legs are harder: where the two legs cross, a block drags bits of trousers and
boots along and leaves them floating beside the feet (`fit_walk_zoom.png`). Clipping the trousers and boots to
the frame's body, keeping only pixels on it or 1 px from it (`--clip=bottoms,shoes`, `fit_walk_clip_zoom.png`),
clears those bits; what is left is a muddled pixel or two where the legs cross in the last frames, which a walk
played at speed hides. So the legs and feet layers are always clipped this way.

**The template hit recoil breaks.** The `taking-punch` template (6 frames, south-east, 1 generation, group
`ea16f6a0-8122-449e-9c18-2759140ee729`, frames in `art_source/pixellab/step10/hit/`) is not a recoil from our
rest pose: it hunches the man into a wide boxer's crouch and snaps the head sideways and down, tilting it. The
hood splits in two, the face goes dark and the gambeson's shoulders tear (`fit_hit_zoom.png`). A wider search
(16 px instead of 10) made it no better: the tool follows parts that slide, not parts that turn. The lesson for
every animation: PixelLab's templates bring their own stance, so only those that keep ours (the breathing idle,
the walk) can be fitted for free.

Ways forward for the hit, and later the attack:
- **keep the tween** (today's shake) for hits: free, already in the game;
- **a custom v3 animation from the rotation** ("flinches backward a little, head stays level, arms low"), about
  3 generations, which keeps our stance because it starts from our pose;
- **fit by body parts** in the tool: the head, the torso, each arm and each leg moved as a whole and turned, not
  block by block. Free, but more work; worth it only if the attack needs it too.

**A custom animation from our own pose works.** v3, south-east, `frame_count=6` (7 frames with the rotation as
frame 0), group `9ad24086-a9ca-41b2-9b5d-3f7053250880`, frames in `art_source/pixellab/step10/hit_custom/`, with
the prompt *"flinches from a blow to the chest: the torso rocks back a little and the shoulders hunch for a
moment, then he recovers to the same standing pose; head stays upright and level, arms stay low at his sides,
feet stay planted"*. It cost **1 generation**, not 3: the canvas stayed at 76 px. It starts and ends on the rest
pose, so it loops back into the idle; the hood, gambeson, trousers, boots and sword follow every frame
(`fit_hit_custom_zoom.png`), with only a pixel or two of sleeve at the far elbow in the deepest hunch.

So the rule for every animation of a master: **v3 from the rotation** (not a template), a prompt that names what
must stay as it is (head level, arms low, feet planted), frame 0 the rest pose. Templates only where they keep
our stance (the breathing idle, the walk).

**The attack does not fit the free way.** v3 from the rotation, south-east, `frame_count=8` (9 frames), 1
generation, group `9a098829-9ee4-4a0f-b481-9c47a17b3ba7`, frames in `art_source/pixellab/step10/attack_custom/`,
prompted as a one-handed slash that returns to the standing pose (`fit_attack_custom_zoom.png`). Three things go
wrong, and only the first is PixelLab's:
- **PixelLab turns him.** From frame 5 he faces east in profile, punching forward, and he never comes back to the
  rest pose, though the prompt asked for it.
- **An arm that leaves the body loses its sleeve.** The swinging arm, stretched out away from the body, is matched
  to nothing in the rest pose, so it stays bare while the gambeson stays on the torso.
- **The sword cannot swing.** It is a picture placed level at the hand, and the tool finds the hand by where it
  was at rest, so the sword stays at the waist while the arm swings. A swing needs the sword turned along the
  forearm on each frame, which the tool does not know.

What it would take: fitting by body parts (each arm as its own piece, moved and turned, with the sword turned
along the forearm), or PixelLab dressing for attacks only (about 6 generations per item per attack, so hundreds
for the whole roster), or attacks kept as today's tween lunge of the dressed figure. Deaths raise the same
questions (a fall turns the whole body), and today's tween (the figure tips over) does them for free.

**Decided (2026-12-09):** idle, walk and hit are animated the free way; attacks and deaths stay tweens of the
dressed figure, made better (wind-up, the weapon turning through the swing, follow-through; a heavier fall). In the
game since step 10c: `tools/import_animations.gd` bakes the fitted layers, and the README's *Animated figures* says
how a set gets its animations. Body-part fitting stays an experiment for later, if the tweened attacks feel flat.

Also seen: today's figure at 1.5x has uneven pixels (rows and columns one or two screen pixels wide) next to the
clean 2x, as measured in 10a.

### The test battlefield (step 10f, 2026-12-10)

PixelLab `create_image_pro`, 288x192 (9x6 battle tiles of 32 art px; the whole 12x8 board, 384x256, would have
cost 15 generations instead of 10), `no_background=False`, the 32 world palette colours (not the four banner
markers), 10 generations, one candidate (`art_source/pixellab/step10/battlefield/test_moor_road_288x192.png`):

> high top-down view of a bleak muddy battlefield ground for a tactical game, seen from above at a low angle: a
> rutted brown dirt road with wheel ruts and puddles crossing dull olive moorland grass, trampled mud, a few
> scattered grey stones, dark withered tufts, a cold burnt-out campfire ring, a broken cart wheel half sunk in mud;
> mostly open ground so figures standing on it stay readable; grim, weathered, overcast cold daylight from the
> upper left, muted colours, careful detailed shading, crisp pixels, no people, no text, no grid

`compare_today_vs_test.png` puts it beside today's battle at the same screen scale (1920x1080), with the game's 2x
figures standing on it. What it showed:
- far richer than today's tiles: ruts, mud, worn grass, the fire ring and the cart wheel read as a real place, dark
  and muted as the target asks, and the palette holds;
- the figures stay readable on it, with a little less contrast than on the flat tiles (the rings at their feet
  matter more);
- but it is **one painted picture**, while every battle builds its field from tiles (roads, forest, rocks, huts
  that block cells, by terrain and climate). A painted field only works if the painting and the blocked cells agree.

Ways to bring it into the game (a step of its own, not decided): painted backdrops per terrain and climate with
their obstacles placed by hand to match (few layouts, much art); painted ground tiles and larger painted pieces
(rocks, a fire, a cart, ruts) laid over the tile ground by the generator (any layout, closest to today's code); or
a painted ground with the generator choosing obstacles only where the painting has open ground.

### Battlefield pieces (step 16)

Painted details scattered over the battle ground (`BattleGrid.scatter_pieces`). PixelLab
`create_1_direction_object`, view `top-down`, 16 `item_descriptions` in one review pack at 48 px (10 generations),
the 32 world palette colours, and as `style_images` three 48x48 patches cut from the test battlefield (mud, stones on
grass, the road), so the pieces share its look. Description: *a small ground detail lying flat on muddy moorland, seen
from high above, transparent around it, grim weathered muted colours, detailed shading, crisp pixels*. Sources in
`art_source/pixellab/battle_pieces/<climate>/` (the object id in `README.txt`), then `tools/import_battle_pieces.gd`.

**The rule the first set taught (16a):** shown at 2x, a 45 px piece is wider than a battle tile, so anything tall,
dark or hard-edged reads as an obstacle (stones, a dark tuft, a clump of weeds) or as a hole (ruts, trampled mud),
and misleads the player about where they can walk. Of 16 temperate pieces, 9 are used: two puddles and hoof prints
(road), moss with pebbles and dead flowers (grass), a cold fire ring, a cart wheel, a plank and a broken arrow with a
rag (features). For the next sets ask for pieces that are **flat, pale against the ground, low-contrast and about
24-32 px**, with soft ragged edges, never filling the canvas: stains, scatters and flat litter, not objects that
stand up.

**The rule tested (second temperate set, 2026-12-10):** the description *pale and low-contrast against the ground,
soft ragged edges, small in the middle of the canvas with plenty of empty transparent space around it, nothing
standing up, no hard dark outline*, with one short line per piece, gave 14 usable pieces of 16 (object
`749641ce-...`). The two misses were a patch that still filled its canvas and a cracked-earth square that read as
flagstones: avoid "patch of earth" and anything with a grid of cracks. Scatters (pebbles, grit, leaves, feathers,
straw) and small litter (a rag, shards, a horseshoe) work best.

**Snow and desert (16b, 2026-12-10):** the same description with the ground named (*on dirty trampled snow*, *on dry
ochre sand and dust*) and three 48x48 patches cut from the game's own ground at 2x as `style_images` (objects
`fea2fac5-...`, `88ffd733-...`). 14 snow and 11 desert pieces of 32. **Never ask for something that is the ground
itself** (wind ripples, a sand drift, a salt crust, pebbles *in* sand, tracks *in* sand): the model paints a full
square of that ground. Ask for things lying *on* it instead; faint prints on snow can come back blank.

**Forest, hills, lairs and the settlement (16c, 2026-12-10):** four packs (objects `f72d8717-...`, `44a7efdf-...`,
`54cd10f0-...`, `2ef04d76-...`), one set per kind and per faction's lair, 52 of 55 kept pieces used. **The style
patches steer the ground under the piece**: the settlement pack styled on road and grass patches came back as
tangles on a dark ground, and the same items on grass and mud patches came out clean. **Dark slabs read as
obstacles** (shale, crumbled rocks, a fallen tombstone): keep stones pale and small. A dark purse of coins sits close
to a rock; prefer light or bright small litter.

## Which tool

- **Ground**: PixelLab `create_topdown_tileset`, `mode="pro"`, 32 px tiles, transition 0.25 (a low bank), with the
  grimdark palette passed as `palette` (the colours are listed in `tools/snap_palette.gd`). One tileset joins two
  grounds; a new set reuses the grounds already made through `lower_base_tile_id` / `upper_base_tile_id` (the ids
  are in `art_source/pixellab/world/ids.md`), and then takes no `lower_walkable` / `upper_walkable` for them.
  15 generations each.
- **Forests, hills, mountains, settlements, lairs, bridges**: PixelLab `create_map_object` (1 generation each),
  high top-down view, detailed shading and high detail (see "Art direction"; the pieces made before 2026-12-08 used medium shading and detail). Then snap the colours to the palette:

  ```
  tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/snap_palette.gd -- INPUT OUTPUT.png
  ```

  Keep the original in `art_source/pixellab/world/` and add its id to `art_source/pixellab/world/ids.md`.
- **Painted art** (skill icons, portraits, the backgrounds of places, event pictures): **Gemini, from prompts**
  (the owner's rule since 2026-12-10, also in `CLAUDE.md`). Claude writes the prompts into `art_source/gemini/`,
  the owner paints them in Gemini by hand and saves them there, and Claude shrinks and snaps them with
  `snap_palette.gd --size=WxH` (320x180 for a window header, shown at 4x; 48x48 for an icon). Small pictures go
  as sheets of several in one prompt (a 4x4 grid), so a set shares its light and palette; for the later sheets
  of a set, the owner gives Gemini the first sheet kept, as the style to match. Not PixelLab's `create_image_pro`,
  and not `tools\gemini_image.ps1` (it needs Cloud Billing on the key's project).

## Words that set the tone

Add some of these to every description: *grim, bleak, weathered, overcast, muted colours, soot-stained, muddy,
crooked, sagging, dark timber, cold*. Avoid *lush, bright, cheerful, vibrant*.

## Grounds

| Ground | Description |
|---|---|
| water | dark murky lake water under an overcast sky |
| ice (water in the snow) | dark frozen lake ice, cracked grey-blue, with dull frost streaks under an overcast sky |
| moorland | dull olive-green moorland grass, sparse, weathered and windswept |
| snow | dirty grey-white snow, trampled and wind-packed, with a few dark frozen tufts poking through |
| sand | dry cracked ochre sand and pale dust, sun-bleached, harsh and bleak (snapped duller with `--map`) |

## Forests, hills and mountains by climate

Files are `<terrain>_<n>.png` for the temperate lands and `<terrain>_snow_<n>.png` / `<terrain>_desert_<n>.png`.
What worked:

- **Snow**: snow-laden dark firs; bare dead trunks; a snow-capped rocky knoll; snow-capped boulders; a snow-streaked
  dark peak.
- **Desert**: a dead tree on dust; a thorny acacia; two dead date palms among thorny scrub; a low rounded rocky hill
  of dusty brown earth with grey stones; a weathered sandstone outcrop; a tall weathered rock butte of dull
  brown-grey stone; a pair of jagged red-brown rock spires.

What did not: narrow dark crags (stacked in a range, they read as one giant fir), mesas with purple shadows (they
snap to black), and pale sand dunes (they vanish into the sand ground). Mountains need a broad base and light
faces that differ from the ground under them.

## Sizes

Art pixels, drawn one-to-one on the 32 px map tile.

| Piece | Canvas |
|---|---|
| Forest, hill | 32x32 (one tile) |
| Mountain | 32x40 (overlaps the tile above) |
| Village | 48x40 |
| Town | 64x56 |
| City | 80x64 |
| Castle | 64x64 |
| Lair | 48x40 |
| Bridge | 32x32 |

## Settlements

Castles show the owning noble house's banner. Ask for it in **flat pure red (#FF0000) with a flat pure yellow
(#FFFF00) mark**; PixelLab still shades it (pinkish reds, warm yellows), so snap the picture with `--banner`: bright
or deeply saturated reds and yellows become four marker colours, and the game repaints them in the house's colours
(`WorldArt.house_icon()`). The city snaps with `--map=b8873e:8a4232,d4b46a:a8946c`, so its roofs come out rust,
not firelight orange.

| Id | Description |
|---|---|
| `village` (done) | a poor grim medieval hamlet: three small dark timber hovels with sagging soot-stained thatched roofs, a crooked wooden palisade, a muddy yard, a thin wisp of chimney smoke, muted overcast colours, strategy map icon seen from above at an angle |
| `town` (done) | a grim walled medieval market town: crowded dark half-timbered houses with dull red and grey roofs around a squat stone church tower, a rough wooden palisade with a gate, a gibbet by the road, muted overcast colours, strategy map icon seen from above at an angle |
| `city` (done) | a large grim walled city, its inside completely packed with dozens of crowded dark houses with dull red and slate roofs, narrow lanes, a tall dark cathedral spire in the middle, thick soot-blackened grey stone walls with round towers and a gatehouse, muted overcast colours, strategy map icon seen from above at an angle |
| `castle` (done) | a grim stone castle keep on a rocky rise: a square crenellated keep of dark weathered stone, a curtain wall with two corner towers, one tall banner pole on the keep with a large hanging banner in flat pure red #FF0000 with a simple flat pure yellow #FFFF00 shape, no shading on the banner, muted overcast colours, strategy map icon seen from above at an angle |

### Regional variants (done)

`<kind>_<region>.png` (`village_north`, `castle_desert`...): a settlement uses its region's icon, and the Heartlands
use the plain ones. Each region's look:

- **North** (Norse): dark timber longhouses with turf roofs dusted with grey snow, carved halls with dragon-head
  gables, log palisades; the castle is a timber great hall in a ring of sharpened logs.
- **West** (Celtic): round stone houses with conical thatched roofs, dry-stone and earth-bank rings, standing stones;
  the castle is a round stone broch.
- **East** (Slavic): dark log houses with carved gables and shingle roofs, wooden churches with onion domes, log
  walls; the castle is a tall log keep.
- **South** (Greco-Roman): cracked whitewashed houses with faded terracotta roofs, columned temples, crumbling pale
  stone walls; the castle is a pale stone citadel.
- **Desert**: sun-bleached flat-roofed adobe houses, mud-brick towers and walls, dry wells and dead palms; the
  castle is a mud-brick fortress.

What worked for towns and cities: "a cluster of eight ... houses around a ..., enclosed by a ... wall with a gate".
"Crowded ... houses" gave scattered fragments three times, and "its inside completely packed with ..." often gave
an empty walled yard around one building.

## Lairs

All done. Each description also ends with "muted overcast colours, strategy map icon seen from above at an angle".
A first city ("many roofs packed inside") came out an empty walled yard, a first goblin den a bare doorframe, and a
first spider nest a purple tree with no webs: say "completely packed", "dug into a mossy grey rock mound" and
"draped in thick webs".

| Id | Description |
|---|---|
| `bandit_camp` | a grim bandit camp in the wild: two patched filthy canvas tents, a smoky campfire, a crude wooden lookout post, stolen crates and a body hanging from a tree |
| `orc_warcamp` | a brutal orc war camp: crude hide tents on bone poles, a palisade of sharpened stakes, a tall pole topped with a horned skull, a smoky red fire |
| `goblin_den` | a goblin burrow: a dark cave hole dug into a mossy grey rock mound, crooked rotten wooden beams propping the entrance, piles of junk and bones outside, a tattered rag flag on a stick |
| `undead_barrow` | an ancient burial mound: a dark grassy barrow with a doorway of three huge stone slabs, leaning runestones, a faint cold blue glow from the entrance |
| `wolf_den` | a wolf den: a hollow under the roots of a huge dead tree among boulders, scattered gnawed bones, a pair of yellow eyes glinting in the dark |
| `spider_nest` | a giant spider nest: a gnarled dead tree draped in thick white-grey spider webs, several white silk cocoons hanging from its branches, a dark burrow hole at its roots, bones on the ground |

## Map tokens (done)

48x48, "a small band of three ... marching" (or a pack of wolves, two spiders), ending with "strategy map token seen
from above at an angle". The figures should face right (the game mirrors them when they walk left). The game trims
the empty canvas around them. The descriptions are in `art_source/pixellab/world/ids.md`.

## Battlefields (done)

The battle grid reuses the map's grounds and adds a muddy road, joined to each climate's ground by a pro tileset with
transition 0 ("a trampled muddy dirt road with wheel ruts, puddles and scattered stones"). Its obstacles are
map objects in the **low** top-down view (the battle's camera), trees 32x40 and rocks 32x32, ending with "muted
overcast colours, game obstacle": a gnarled leafless oak, a dark fir and a mossy boulder; a snow-laden fir, a dead
frosted tree and a snow-capped boulder; a dead date palm, a twisted thorny acacia and a sandstone boulder. The game
draws them at 2 screen pixels per art pixel. Check the road sheets for straight lines at the tile edges: one came
out with a stray grey-blue stripe.

## Main menu (done)

`assets/illustrations/menu_background.png`: PixelLab `create_image_pro`, 320x180, no background, the grimdark palette.
The menu's title sits on the sky, its panel in the middle and its figures on the road, so the picture keeps the
sky and the middle calm and runs a road along the bottom:

> Wide landscape backdrop for a grim dark fantasy game's title screen, seen from the side like a painting. A bleak
> medieval moor under a heavy overcast sky at dusk. A muddy rutted dirt road runs straight across the whole bottom
> of the picture from the left edge to the right edge, in the foreground. Beyond it a cold windswept moor with a few
> dead crooked trees and a crooked wooden gibbet, crows circling. In the far distance on a hill, a dark walled town
> with a soot-stained castle keep and a few dim warm lit windows; low mist in the valleys. Muted, desaturated
> colours: greys, olive green, mud brown and slate blue, a touch of rust red and dim firelight. Calm, empty clouded
> sky in the upper half and open moorland in the middle, leaving space for a title and a menu. No people, no text,
> no border.

The cheaper `create_image_pixflux` (1 generation) gave a letterboxed picture and one with its castle right behind
the menu panel, under a bright yellow sky.

## Tips

- Judge every piece on the map, at its real size, not in the thumbnail.
- If a picture reads as something else (a face, a haystack), make another one: it costs 1 generation.
- Forests, hills and mountains need few pictures: the game also uses each one mirrored, and nudges them off
  the grid.
