# Action icons: Gemini prompts (step 17f)

16 icons for the battle actions that came with step 17 (`GameData.ACTIONS`, `docs/actions.md`): the weapons' own
blows (7) and the actions of 17b (9). The owner paints them in Gemini by hand with the prompt below: **one sheet
of 16 icons in a 4x4 grid**, in the same style as the skill icons of step 14a, so the bottom bar looks like one
set. Until a picture comes, a plain blow's button shows its weapon and the others only their name.

The five actions painted in 14a keep their icons: Aimed shot, Shield bash, Shield Wall, War Cry, and Wide swing
(which the Roundhouse borrows).

## Sheets C and D (painted and in the game, 2026-12-17)

Both painted by the owner from the blocks below at the first try (`action_icons/sheet_c.jpeg`, `sheet_d.jpeg`) and cut as
whole scenes like sheets B and E:

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=2x2 --inset=12 --tolerance=-1 --size=48 res://art_source/gemini/action_icons/sheet_c.jpeg res://assets/ui/skill_icons bows crossbows shield_and_steel two_weapons
    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=3x2 --inset=12 --tolerance=-1 --size=48 res://art_source/gemini/action_icons/sheet_d.jpeg res://assets/ui/skill_icons cast_the_net dirt_in_the_eyes set_a_snare bitter_draught play_dead wind_rider

Every icon sheet is now painted. Everything below this section is the history of sheets A, B and E and the cells' first
drafts.

### Sheet C: the four branch emblems (4 icons, 2x2)

What it is for: the skill tree shows an emblem for each weapon branch; four of them borrow other pictures today (Bows,
Crossbows, Shield and steel, Two weapons).

1. A new Gemini chat (Hydrogen, thinking on High). Ask for a **square (1:1)** picture.
2. Attach **`action_icons/sheet_b.jpeg`** and **`action_icons/sheet_e.jpeg`** (the style to copy).
3. Paste the whole text below in one go.
4. Save the picture as **`art_source/gemini/action_icons/sheet_c.png`** (or .jpeg). Claude cuts it into `bows`,
   `crossbows`, `shield_and_steel`, `two_weapons`.

> In exactly the same style as the two attached sheets.
>
> A sheet of 4 skill icons for a grim, low-fantasy mercenary game, arranged as an exact 2x2 grid of equal
> square cells separated by thin near-black lines. Each cell holds one emblem, centred, with a margin all round,
> on a plain very dark charcoal background. Painted style: bold, simple silhouettes that read at a small size,
> a dark outline around each object, detailed but restrained shading, a clear light side and shadow side, lit
> by warm firelight from the upper left. The base colours are weathered: worn iron, dark leather, dull brass,
> aged wood, bone and soot; **on top of that, each icon has one strong accent colour of its own** (named in its
> cell): fresh blood spatter in deep crimson, a burst of orange sparks, flying ochre wood chips, faded blue
> shield paint, green fletching, brass glints. The accent is bold and saturated, so the icons are told
> apart by colour as well as by shape. Plain, worn mercenary gear, not heroic or ornate; grim, bleak, weathered,
> violent. No text, no letters, no numbers, no frames or borders inside the cells, no magical glow, no people's
> faces in close-up.
>
> The 4 icons, left to right, top to bottom. Each is one emblem, still and at rest (these are the emblems of four ways of
> fighting, not moves), and each is built around its own accent colour:
>
> 1. **Bows, the branch's emblem** (accent: honey-coloured yew). A single tall yew longbow standing unstrung and
>    slightly curved, from the lower left to the upper right, its back pale honey sapwood and its belly dark orange
>    heartwood, both plainly seen, with small carved horn nocks at the tips and a grip bound in worn green cloth; its
>    loose bowstring hangs in one slow S from the upper nock and loops round the lower limb. Leaning across its foot,
>    a soft round leather quiver with a frayed strap, five grey and white goose-feathered arrows standing in it at
>    uneven heights, one feather broken. Calm, waiting, nothing in motion. It must **not** look like: the Aimed shot
>    icon (not strung, not drawn, no arrow on the string, no target); a crossbow anywhere; a harp.
> 2. **Crossbows, the branch's emblem** (accent: oiled walnut brown and dull brass). A heavy crossbow seen from above
>    at a slant, lying still across the cell from the upper left to the lower right: the thick stock of oiled walnut
>    worn pale where the cheek rests, the short black steel bow arms, the twisted hemp string at rest, an iron foot
>    stirrup at the nose, a dull brass plate round the trigger with three scratched tally marks. Over the stock hangs
>    an iron belt hook for drawing the string, on a broad strap; below it lie two short thick bolts with leather
>    vanes, side by side. It must **not** look like: the Point blank icon (not from the front, not aimed at the
>    viewer, no dust); a longbow or long arrows; a rifle.
> 3. **Shield and steel, the branch's emblem** (accent: deep oxblood red). A round wooden shield painted deep oxblood red,
>    much used, seen three-quarters from the right, its iron rim polished bright at the top edge by years of blows;
>    over that rim, resting in a groove worn into it, lies the blade of a short broad arming sword, pointing up and to
>    the left, both held still, ready, as one single tool. On the red boards, seven short tally cuts in two rows, and one
>    replaced plank of raw new wood. The sword's grip is wrapped in the same red leather as the shield's strap, which
>    shows hanging below. It must **not** look like: the Shields branch icon or the Shield Wall (never a shield alone,
>    nor a row of them); the Shield bash (nothing is being struck, no impact lines); a heraldic coat of arms, crossed
>    swords behind a shield, a trophy on a wall.
> 4. **Two weapons, the branch's emblem** (accent: one hilt wrapped in bright verdigris green cord, the other in bone
>    white). Two worn weapons hanging side by side, upright, points down, from one broad, cracked black leather belt
>    that crosses the top of the cell: on the left a narrow sword, its grip bound in verdigris-green cord, on the
>    right a small flanged iron mace, its grip bound in bone-white cord. Their shadows fall on the dark wall behind
>    and there, and only there, they cross. The belt is worn through in two places where they have knocked
>    for years, and an old brass ring joins the two hangers. Still, heavy, at rest, a traveller's tools after the
>    day. It must **not** look like: the Parry icon or any X of crossed blades (they hang parallel, they never touch);
>    a matched pair of twin swords or daggers; a shop display, a coat of arms; hands or a figure.

### Sheet D: six actions (6 icons, 3 columns x 2 rows)

What it is for: six action buttons that borrow their skill branch's picture today: Cast the net, Dirt in the eyes, Set a
snare, Bitter draught, Play dead (the backgrounds' actions) and Wind rider (the winged's).

1. A new Gemini chat (Hydrogen, thinking on High). Ask for a **3:2** picture (wider than tall).
2. Attach **`action_icons/sheet_b.jpeg`** and **`action_icons/sheet_e.jpeg`** (the style to copy).
3. Paste the whole text below in one go.
4. Save the picture as **`art_source/gemini/action_icons/sheet_d.png`** (or .jpeg). Claude cuts it into
   `cast_the_net`, `dirt_in_the_eyes`, `set_a_snare`, `bitter_draught`, `play_dead`, `wind_rider`.

> In exactly the same style as the two attached sheets.
>
> A sheet of 6 skill icons for a grim, low-fantasy mercenary game, arranged as an exact grid of 3 columns and 2 rows of square cells of equal
> square cells separated by thin near-black lines. Each cell holds one emblem, centred, with a margin all round,
> on a plain very dark charcoal background. Painted style: bold, simple silhouettes that read at a small size,
> a dark outline around each object, detailed but restrained shading, a clear light side and shadow side, lit
> by warm firelight from the upper left. The base colours are weathered: worn iron, dark leather, dull brass,
> aged wood, bone and soot; **on top of that, each icon has one strong accent colour of its own** (named in its
> cell): fresh blood spatter in deep crimson, a burst of orange sparks, flying ochre wood chips, faded blue
> shield paint, green fletching, brass glints. The accent is bold and saturated, so the icons are told
> apart by colour as well as by shape. Plain, worn mercenary gear, not heroic or ornate; grim, bleak, weathered,
> violent. No text, no letters, no numbers, no frames or borders inside the cells, no magical glow, no people's
> faces in close-up.
>
> The 6 icons, left to right, top row first. Each is one emblem caught at its most telling instant, and each is built
> around its own accent colour:
>
> 1. **Cast the net** (accent: sea-green cord with pale cork floats). Seen from below and a little behind, at the instant the
>    throw opens: a big round fisherman's net, knotted from thick wet sea-green cord, spreads across two thirds of the
>    cell like a huge uneven flower, flung from the lower left corner, where only two wet, red-knuckled hands and the frayed
>    cuffs of a tarred wool jersey still show, fingers wide open, just empty. Round its rim fly small grey lead weights and
>    a few pale, chewed cork floats, each dragging its piece of the edge at its own pace, so the mouth is ragged and not a
>    perfect circle. Fine drops of cold water shake off the knots and catch the warm light. One big fish scale and a
>    strand of brown weed are caught in the mesh. On the far right, half under the falling edge, the crest of an iron helmet
>    and the point of a raised sword are already snagged and dragged down to one side. It must **not** look like: the
>    Fisherman's emblem (nothing hung up to dry, no boat, no hook); a spider's web (heavy, wet, knotted rope, no spokes
>    meeting in a centre); a catch of fish; a lasso; a modern sports net.
> 2. **Dirt in the eyes** (accent: hot rust-brown earth with one raw pink eye). Very close, from the side: a filthy open hand in
>    a fingerless leather glove, with black nails and a bent little finger that once broke and set badly, has just been
>    thrust in from the left edge, and out of it bursts a dense fan of rust-brown dirt, thickest at the palm and ragged at
>    the front: crumbs of clay, three small pebbles, a bent rusty nail, a torn dandelion root with its white hair, dry
>    grass. On the right, cut off by the edge so that no whole face is seen, the target: the dented brow and cheek plate of
>    an open iron helmet snapping backward, and in the gap one single eye, squeezed almost shut, raw pink and streaming,
>    with grit on the lashes and a clean wet track running down through the dust. Behind the fan of dirt everything is a
>    brown haze. It must **not** look like: the Reaver's emblem (no axe, no ship); a spell or a puff of magic
>    powder (heavy lumps, real earth, no glow); an explosion; a farmer sowing seed; a slap or a punch (the hand never
>    touches).
> 3. **Set a snare** (accent: frost white and pale birch bark, with one thread of red wool). Seen from above, close to the ground,
>    in cold early light: on a path of trodden snow between two dead bracken stems lies an open noose of thin, dark,
>    greased cord, as wide as a boot, so well laid that only its upper half shows, the rest already dusted over with
>    snow. From the knot the cord runs tight to a forked peg of pale birch, its bark peeling in curls, hammered into the
>    frozen earth and notched by a knife, and from the notch up to a bent green sapling that leaves the cell at the top right
>    like a drawn bow, trembling with force. A hand in a rabbit-fur mitten is just letting go of the peg with two fingers,
>    as carefully as if it were asleep. A single thread of red wool, tied by the trapper as their own mark, hangs from
>    the fork. One clear, big, nailed boot print in the snow points straight at the noose, a step away. It must **not** look
>    like: the Trapper's emblem (no iron jaws, no pelt, no bow); a toothed bear trap; a gallows or a hangman's noose (flat on
>    the ground, thin, with no thick coils); a caught animal; a fishing line.
> 4. **Bitter draught** (accent: murky yellow-green, like pond water with the sun in it). Close and quiet: a small, squat,
>    chipped horn cup with a split rim mended with pitch is tipped toward the viewer's right by a steady old hand with
>    earth in the creases and a burnt thumb, and a thick, murky yellow-green liquid slides over the lip in one slow tongue,
>    with a sliver of root, a bay leaf and some seeds going down with it. It is so bitter that the steam rising off it
>    curls back on itself. Beneath the cup, cut off by the lower edge, only the cracked lips and the stubbled chin of a
>    spent fighter, grey with dust, pulled into a grimace, a green drop already running down to the collar of a sweat-dark
>    gambeson. On the left, hanging from the healer's wrist on a string, a bunch of dried wormwood and a tiny bone spoon.
>    It must **not** look like: the Herbalist's emblem (no mortar, no basket of flowers); a glass potion bottle, anything that
>    glows or bubbles; a toast or a tavern cup (the Call them out tankard is pewter, upside down and full of ale); a
>    chalice; a poisoning.
> 5. **Play dead** (accent: faded harlequin patches, mustard yellow and plum, on grey ground). Seen low along the ground: someone lies
>    flat on their back among trampled grass and broken arrows, shown only from the chest to the top of the head and
>    turned three quarters away, in a worn, patched player's jacket of faded mustard and plum diamonds, one brass bell still
>    on the collar. An arrow stands upright out of the armpit, plainly held there by the arm. The limp hand lies palm up in
>    the mud with a smear of something red that is too bright, and a crushed red berry beside it gives the trick away. A fat
>    black crow has landed on the chest and leans down, head cocked, staring; and under the half-closed lashes one eye
>    has slid open just enough to look straight back at it. Past them, out of focus, two pairs of heavy boots walk by
>    without stopping. It must **not** look like: the Mummer's emblem (no mask, no juggling balls, no stage); a real
>    corpse, a skull, a grave or anything gory; someone asleep; a jester laughing; the Last kindness icon (no second
>    person tending them, no candlelight).
> 6. **Wind rider** (accent: high cold sky blue with a rim of white gold). Seen from far above, looking down past a wing: one huge
>    brown and cream wing, like a buzzard's, strong and torn, with two primaries missing and one bound with a strip of
>    leather, sweeps in from the upper left, bent by the force of the air until its long finger-feathers spread and curl
>    upward at the tips, every edge lit with white gold. The wind itself can be seen: three thick, pale blue streams, like
>    combed wool, roll under the wing and lift it, carrying dry leaves, a loose feather and a torn scrap of pennant. Far
>    below, tiny and tilted, a patchwork of brown fields, a thread of river and a cluster of toy-small shields and
>    spears look up from their own shadows. It must **not** look like: the Winged's emblem (not a pair of open wings seen
>    from the front, not a crest); an angel, a white dove or an eagle on a coat of arms; an arrow's fletching; a bird with
>    a head and a beak; magic swirls.

If a cell comes out wrong, ask in the same chat: *"The same sheet, with only cell N painted again: [what was wrong]."*
If it writes text on the icons: *"The same sheet with no text, letters or numbers anywhere."*

## Where the picture goes

Save the sheet as a PNG, at the size Gemini gives, here:

- `art_source/gemini/action_icons/sheet_a.png` (or `.jpeg`; the first sheet came as `sheet_a.jpeg`, painted and
  cut 2026-12-11)

Several tries: `sheet_a_2.png`, `sheet_a_3.png`... Claude cuts it into its 16 cells, shrinks each to 48x48 and
puts them in `assets/ui/skill_icons/` under the names below (`tools/cut_icon_sheet.gd`); the original stays here.

## Tips for Gemini

- Ask for a **square (1:1)** picture.
- **Give Gemini the skill icons' sheet A** (`art_source/gemini/skill_icons/sheet_a.png`) and say *"in exactly
  the same style as this sheet"*: that keeps the action icons like the skill icons.
- If it writes words or letters on the icons, answer: *"The same sheet with no text, letters or numbers
  anywhere."*
- If the grid comes out uneven, answer: *"Redo it as an exact 4x4 grid of equal square cells, every icon centred
  in its own cell and not touching the edges."*
- If one icon is wrong, ask for that cell again by its number (left to right, top to bottom).
- Each icon should **show the move, not only the weapon**: the blows are told apart by the motion (a cut, a
  thrust, a chop from above) and by **what the move does**: blood, sparks, splinters, dust, a dent.
- **Each icon has its own accent colour** (the owner's ask, 2026-12-11: not all pale): blood red, spark orange,
  wood-chip ochre, faded blue paint, brass gold, fletching green... listed in each cell below. If two icons come
  out in the same colours, ask for one again: *"Cell N again, with [its accent] as the strong colour."*
- If an icon comes out pale, washed out or faint: *"Cell N again, darker and with stronger contrast, the
  [accent] bold and saturated against the dark background."*

## The style (the same as the skill icons')

> A sheet of 16 skill icons for a grim, low-fantasy mercenary game, arranged as an exact 4x4 grid of equal
> square cells separated by thin near-black lines. Each cell holds one emblem, centred, with a margin all round,
> on a plain very dark charcoal background. Painted style: bold, simple silhouettes that read at a small size,
> a dark outline around each object, detailed but restrained shading, a clear light side and shadow side, lit
> by warm firelight from the upper left. The base colours are weathered: worn iron, dark leather, dull brass,
> aged wood, bone and soot; **on top of that, each icon has one strong accent colour of its own** (named in its
> cell): fresh blood spatter in deep crimson, a burst of orange sparks, flying ochre wood chips, faded blue
> shield paint, green fletching, brass glints. The accent is bold and saturated, so the sixteen icons are told
> apart by colour as well as by shape. Plain, worn mercenary gear, not heroic or ornate; grim, bleak, weathered,
> violent. No text, no letters, no numbers, no frames or borders inside the cells, no magical glow, no people's
> faces in close-up.

## Sheet A: the blows and the new actions

> [the style above]
>
> The 16 icons, left to right, top to bottom. Each shows a combat move at the instant it lands or is caught, never
> a weapon lying still, and each is built around its own accent colour:
>
> 1. **Slash** (accent: bright crimson). An arming sword with a plain cross-guard and a leather-wrapped grip,
>    caught mid-swing from left to right, its blade tilted, a wide curved smear of motion behind the edge; from
>    the tip a long arc of fresh crimson blood flies off in drops and streaks, following the swing.
> 2. **Thrust** (accent: cold blue-white). A spear with a long leaf-shaped iron head and an ash shaft, driving
>    straight at the upper right corner; the head is wet and gleaming with a hard cold blue-white glint along its
>    edge, three straight speed lines behind it, and a single dark red drop flicking off the point.
> 3. **Chop** (accent: ochre). A short bearded hand axe biting deep into the edge of a round wooden shield seen
>    edge-on, the blow coming down at an angle; a spray of pale ochre wood chips and splinters bursting outward
>    from the cut, a crack running down the planks.
> 4. **Downward strike** (accent: dust brown and a red smear). A huge two-handed axe falling straight down, seen
>    from the side, its long haft vertical, its broad crescent head buried in cracked earth at the bottom of the
>    cell; a fan of brown dust and flung clods rising on both sides, a smear of red on the blade's top.
> 5. **Bash** (accent: bone white). A heavy wooden club studded with iron nails, swung sideways from the right,
>    meeting something hard: a star-shaped burst of white impact lines, and small white fragments like chipped
>    bone or teeth scattering away from the point of impact, a few dark red flecks among them.
> 6. **Stab** (accent: dark wine red). A narrow dagger held point-down in a gloved fist, driven straight down;
>    from the point drip thick drops of very dark, almost black-red blood, and a small pool of it spreads at the
>    bottom of the cell; a thin bright highlight down the blade.
> 7. **Shoot** (accent: green). A long arrow in flight from lower left to upper right, its fletching three
>    vivid dark-green dyed goose feathers, a bodkin point of dark iron, the shaft bending slightly; behind it a
>    faint straight trail cutting through the air and a few torn green threads from the feathers.
> 8. **Parry** (accent: orange sparks). Two swords meeting in a cross at the centre, one blade from the lower
>    left, one from the lower right, edge biting into edge; a bright fountain of orange and yellow sparks bursting
>    from the point where they meet, a small nick of bright steel on one edge.
> 9. **Overhead cut** (accent: rust red). A long two-handed greatsword raised high above, seen at the top of its
>    swing, about to fall; its blade streaked with dried rust-red blood from earlier fights, a long heavy curved
>    arc of motion sweeping down from above, the weight of it obvious.
> 10. **Spearwall** (accent: deep red pennants). Three spear points side by side, levelled forward toward the
>    viewer like the teeth of a fence, ash shafts going back in perspective; small torn deep-red cloth pennants
>    tied below each head, the iron points sharp and close together.
> 11. **Sweep** (accent: mud brown). A spear shaft swung low and flat across the bottom of the cell, hitting a
>    leg at the ankle; above it a booted foot kicked up off the ground into the air, clods of brown mud and water
>    flying from the sole, a curved line of motion under the shaft.
> 12. **Hook shield** (accent: faded blue). The bearded hook of an axe catching the rim of a round shield from
>    behind and wrenching it aside; the shield's face painted in faded, chipped blue and off-white quarters, its
>    rim splintering where the hook bites, a short pull line showing it being dragged away.
> 13. **Daze** (accent: yellow). A flanged iron mace head striking the side of a round iron helmet, the helmet
>    dented deep at the point of impact and tilting away; a ring of small yellow-white stars and short impact
>    lines circling the helmet, the ringing of the blow almost visible.
> 14. **Find the gap** (accent: thin bright red). A slim stiletto sliding point-first into the narrow seam
>    between two overlapping steel plates of armour, seen close; from the seam a single thin bright-red line of
>    blood runs down the polished plate, the only colour on the cold grey metal.
> 15. **Point blank** (accent: brass gold). A heavy crossbow seen straight from the front at very close range,
>    its bow arms spreading wide, the taut string, the square iron head of the bolt aimed right at the viewer in
>    the centre; brass fittings on the stock catching gold firelight, a wisp of dust in front of it.
> 16. **Shield shove** (accent: ochre and black paint). A round wooden shield painted with a faded ochre and
>    black chevron, rammed forward hard toward the right, its iron boss leading; a burst of dust and a strong
>    curved motion arc behind it, and at the right edge a foot stumbling backwards off balance.

## The names to cut it into

Left to right, top to bottom, the cells become (in `assets/ui/skill_icons/`):

`slash`, `thrust`, `chop`, `downward_strike`, `bash`, `stab`, `shoot`, `parry`, `overhead_cut`, `spearwall`,
`sweep`, `hook_shield`, `daze`, `find_the_gap`, `point_blank`, `shield_shove`

The command, once the sheet is saved (one line):

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --trim --size=48 res://art_source/gemini/action_icons/sheet_a.png res://assets/ui/skill_icons slash thrust chop downward_strike bash stab shoot parry overhead_cut spearwall sweep hook_shield daze find_the_gap point_blank shield_shove

(the first sheet: the Thrust cut again with `--inset=24`, its shaft touched the corner), then `--import`, and the
battle bar shows them (each action names its picture in `GameData.ACTIONS`, "icon").

## Catch breath (step 19, one icon)

Catch breath (`GameData.ACTIONS["catch_breath"]`, 0 AP) is every fighter's last action: they stop, stand their
ground and get fatigue back at once, and it ends their turn; each enemy next to them gets a free blow first. So the
icon is **stillness in the middle of a fight, and its price**: the only icon on the bar where nothing is being
swung. Its accent, **cold pale teal** (the breath on cold air), is one no other icon has.

Save it as `art_source/gemini/action_icons/catch_breath.png` (tries: `catch_breath_2.png`...). Ask for a
**square (1:1)** picture, give Gemini **sheet A** (`action_icons/sheet_a.jpeg`) and say *"one single icon, in
exactly the same style as this sheet, filling the whole picture as one of its cells would"*.

> [the style above, but: "A single skill icon" instead of "A sheet of 16 skill icons", and no grid]
>
> **Catch breath** (accent: cold pale teal). A spent mercenary's moment of rest in the middle of a battle, shown as
> one emblem. In the centre, a battered arming sword is planted point-down in dark trampled mud, leaning a little to
> the right, its plain iron cross-guard nicked and its leather grip unravelling; resting on its pommel are two
> hands in worn, cracked brown leather gloves, one over the other, the weight of a whole tired body sagging onto
> them, the knuckles slack. Above the hands, where the fighter's bowed head would be just out of the cell, rises a
> **thick, slow cloud of breath steaming on cold air**, rendered in cold pale teal and frost white: it billows up
> and out in two soft heavy puffs, the only soft shape among hard ones, and the strongest colour in the icon. A few
> beads of sweat fall from above into the mud beside the blade, catching the firelight. At the foot of the sword,
> the mud is churned with bootprints and a dented open iron helmet lies on its side, taken off and dropped, a thin
> trickle of steam rising from inside it too. Around the edges of the cell, faint and dark, the threat that makes it
> a gamble: from the right edge the tip of an enemy's spear reaches in, out of focus and still, pointed at the
> hands, a single small dark red drop on its point. The light is the same warm firelight from the upper left as
> the other icons, glinting on the guard and the helmet's rim, so the cold teal breath stands out against it.
> It must **not** look like: a ghost, a spirit or a soul leaving the body (the breath is plain steam, short and
> close, not a wispy figure or face); magic, wind or an air swirl (no spirals, no glow, no sparkles); a war cry or
> a shout (no open mouth, nothing aggressive); a grave marker or a sword planted over the dead (the hands are
> alive and holding on, the helmet is dropped, not laid down with care); the Shield Wall or Parry icons (no shield,
> no crossed blades). No text, no letters, no numbers, no frame or border, no face.

If Gemini paints the fighter's whole figure or face: *"Only the planted sword, the two gloved hands on its pommel,
the breath above them, the dropped helmet and the spear tip: no head, no face, no body."* If the breath comes out
grey or faint: *"The breath bigger and bolder, in cold pale teal and frost white, the strongest colour in the
icon."*

The command, once it is saved (one line):

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=1x1 --trim --size=48 res://art_source/gemini/action_icons/catch_breath.png res://assets/ui/skill_icons catch_breath

then `--import`: the action already names its picture (`"icon": "catch_breath"`), so its button shows it with no
code change.

## The third actions (step 18b, seven icons) and the two bow branches

**Sheet B is painted and in the game** (2026-12-12): all sixteen actions, `action_icons/sheet_b.jpeg`, in the owner's personal
Gemini (Hydrogen, thinking on High, sheet A attached, the whole prompt in one go). The first try was right but for two cells:
Answering steel came out as two crossed swords, like the Parry, and Trade places as a handshake; one request for those two,
saying exactly where each thing lies in the cell, put them right and kept the other fourteen. Its cells are whole scenes, so they
were cut as squares, without clearing the background (it ate holes in the skies and shadows):

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --inset=12 --tolerance=-1 --size=48 res://art_source/gemini/action_icons/sheet_b.jpeg res://assets/ui/skill_icons answering_steel stake_down make_kindling break_their_nerve last_kindness rain_of_arrows bolt_through by_the_collar false_blow whirl_of_steel slip_past trade_places call_them_out heels_in_the_mud bind_the_wound sound_the_horn

Sheet C, the four branch emblems, is still to paint, and so is sheet D, the six actions of step 18g-2 (2026-12-13).

The skill at tier 6 of each weapon branch opens that weapon type's **third action** (`GameData.THIRD_ACTIONS`). Until
these are painted, its button on the bar shows its name, and the skill shows its branch's icon marked VI. Two more
cells are the **branch emblems** of Bows and of Crossbows, two branches since 18b: the old picture showed both weapons, so
today they borrow the Aimed shot's and Point blank's.

**Waiting (the owner, 2026-12-12): paint these only when there are 16.** **They are 16 now** (2026-12-12, after 18e; read *The
sheets* at the end of the cells first: the sixteen actions make sheet B, the four branch emblems a small sheet C); then the sheet is a 4x4 grid of 16, like sheet A: change the 9 and the 3x3 in the
text and in the command. As written today, for nine:

**One sheet of 9 in a 3x3 grid**, saved as `art_source/gemini/action_icons/sheet_b.png` (tries: `sheet_b_2.png`...).
Ask for a **square (1:1)** picture, give Gemini **sheet A** (`action_icons/sheet_a.jpeg`) and say *"in exactly the same
style as this sheet"*. Each icon has an accent colour no neighbour has, and each must be told at a glance from its
weapon's other two actions (named in its *must not look like*).

> [the style above, but: "A sheet of 9 skill icons" instead of 16, and "an exact 3x3 grid of equal square cells"]
>
> The 9 icons, left to right, top to bottom. Each is one emblem caught at its most telling instant, and each is built
> around its own accent colour:
>
> 1. **Answering steel** (accent: cold moonlight silver, with one ember-orange glint). The instant after a blow has
>    missed. On the left, an enemy's heavy notched falchion, dark and rusty, has swung past and buried its tip in the
>    dirt at the bottom of the cell, throwing up a little black soil; its wielder's gloved fist and ragged brown
>    sleeve are just entering from the left edge, stretched too far, off balance. From the right, sliding along the
>    back of that wasted blade and already past it, comes the answer: a slim, straight, well-kept arming sword,
>    point first, aimed back along the enemy's own arm toward the sleeve. It is the brightest thing in the icon, its
>    edge a long clean line of cold moonlight silver, with a single small ember-orange spark where the two blades
>    still touch. A thin curved ghost of motion shows how it turned round the falchion. Its grip is wrapped in plain
>    dark cord, its pommel a worn iron disc. It must **not** look like: the Parry icon (no X of two crossed swords in
>    the centre, no fountain of sparks: one blade is down and beaten, the other is travelling); a Slash (no sweeping
>    arc, no blood); a duel between two equals.
> 2. **Stake down** (accent: wet clay red). Seen from low down, close to the ground. A spear has been driven straight
>    down from the upper left through the top of a big, heavy, hobnailed leather boot and deep into the mud beneath
>    it, nailing the foot to the earth: the ash shaft stands at a steep slant and is still quivering, shown by two
>    thin ghost lines on each side of it; only the socket and the very top of the iron head show above the instep,
>    with the leather puckered and torn round them. The boot strains upward, its heel lifted a finger's width, the
>    sole bending, but the toe cannot leave. The ground is the strongest colour: thick, wet, clay-red earth, cracked
>    in a star round the point where the spear went in, squeezed up in a ridge on both sides of the sole, with two
>    round pebbles and a crushed yellow weed. The trouser leg above is coarse grey wool cut off by the top of the
>    cell, a leather thong wound round it. It must **not** look like: the Sweep icon (the foot is pinned, not kicked
>    into the air; the shaft is upright, not low and flat); the Thrust icon (not a clean spearhead flying at a
>    corner); a tent peg, a grave marker or a flag planted in the ground.
> 3. **Make kindling** (accent: fresh pale yellow pine wood against faded moss-green paint). A round wooden shield,
>    seen square from the front, at the very instant it comes apart: a short, thick, plain hand axe is buried to its
>    socket in the middle of the planks, and from it the shield splits in two along the grain, the two halves
>    swinging open like a book. The face is painted in flaking moss green with one broken white stripe; the torn
>    edges inside are raw, clean, pale yellow pine, far brighter than anything else in the icon. The iron rim has
>    snapped at the top and springs outward in a loose curl; the round iron boss hangs by a single bent nail. Long
>    thin splinters, like sticks ready for a fire, fall in a little crossed pile at the bottom of the cell. It must
>    **not** look like: the Hook shield icon (no hooked beard pulling at the rim, no blue and white quarters: this
>    shield is destroyed, not dragged aside); the Chop icon (the shield faces the viewer and is in two pieces, not
>    edge-on with a notch); a Shield Wall; a campfire with flames.
> 4. **Break their nerve** (accent: sickly pale violet). An open-faced, dented iron kettle helmet seen from the
>    front, worn by someone we hardly see: under its brim there is only deep shadow and, in it, two wide, white,
>    terrified eyes with tiny pupils, looking up. Above the helmet, filling the top of the cell, hangs the huge
>    blunt underside of a spiked iron mace head, seen from below, out of proportion, dark and near, about to come
>    down again; it throws its shadow over the brim. Down the side of the helmet runs a forked crack in the shape
>    of a lightning branch, and out of that crack and from under the brim seeps a thin, cold, sickly pale-violet
>    vapour, as if courage itself were leaking away; a bead of sweat hangs from the chin strap, and the strap's loose
>    end trembles, drawn with two ghost lines. It must **not** look like: the Ring the helm icon (no ring of yellow
>    stars, no mace hitting the side, the helmet does not tilt); a skull, a ghost or a monster (living, human,
>    frightened eyes); the War Cry icon (no open mouth, no horn); magic glow.
> 5. **Last kindness** (accent: soft candle gold on one side, deep plum shadow on the other). A quiet, close,
>    almost tender scene, the stillest icon of the sheet. A slim, narrow-bladed dagger with a plain bone handle, its
>    blade clean, is held low and almost upright by a hand in a fingerless grey wool glove; the other hand, bare, old
>    and gentle, lies flat on the chest of a fallen soldier, over a torn quilted gambeson, as one would calm a sick
>    man. The soldier shows only as that chest, a slack open hand at the edge of the cell with a thin copper ring on
>    its finger, and a small wooden charm on a string fallen to one side. A low warm gold light, like one candle,
>    comes from the left and runs down the edge of the blade and over the knuckles; all the right side sinks into
>    deep plum shadow. No blow yet, no blood. It must **not** look like: the Stab icon (not a fist driving a blade
>    down, no dripping blood, no pool); the Find the gap icon (no armour plates, no seam); a murder in an alley, a
>    ritual sacrifice, a doctor's operation; no faces.
> 6. **Rain of arrows** (accent: storm blue-grey sky with dark green fletching). The view from below, looking up and
>    ahead: a dense flock of a dozen arrows falls out of a heavy storm blue-grey sky, all slanting the same way from
>    the upper right, the nearest three big and sharp with iron bodkin points and dark-green goose fletching, those
>    behind smaller and smaller until they are only a slant of thin dark lines like real rain. At the bottom of the
>    cell the ground is a narrow strip of trampled yellow grass where four arrows already stand, stuck at the same
>    slant, one of them through a dropped leather cap, another still shivering with two ghost lines. It must **not**
>    look like: the Shoot icon (never one single arrow flying up to the right: many, and falling); the Aimed shot icon
>    (no bow, no target ring); lightning, meteors or fire arrows.
> 7. **Bolt through** (accent: arterial red on cold steel). Seen exactly from the side, like a cross-section: one
>    thick, short crossbow bolt flying flat from left to right across the middle of the cell has just gone clean
>    through a first breastplate, and its square iron head is beginning to bite into a second one behind. The first
>    plate, on the left, is seen edge-on, bent, with a round hole whose torn steel edges curl outward like petals on
>    the side where the bolt came out; a straight spray of bright arterial red follows the bolt through the gap
>    between the two plates. The second, darker plate on the right dimples inward round the point, a few white sparks
>    jumping from it. The bolt has two stubby leather vanes, the rear one shredded. Three straight speed lines behind
>    it. It must **not** look like: the Point blank icon (no crossbow in sight, nothing pointing at the viewer); the
>    Find the gap icon (the steel is pierced, not slipped between); an arrow with long feathers.
> 8. **Bows, the branch's emblem** (accent: honey-coloured yew). A single tall yew longbow standing unstrung and
>    slightly curved, from the lower left to the upper right, its back pale honey sapwood and its belly dark orange
>    heartwood, both plainly seen, with small carved horn nocks at the tips and a grip bound in worn green cloth; its
>    loose bowstring hangs in one slow S from the upper nock and loops round the lower limb. Leaning across its foot,
>    a soft round leather quiver with a frayed strap, five grey and white goose-feathered arrows standing in it at
>    uneven heights, one feather broken. Calm, waiting, nothing in motion. It must **not** look like: the Aimed shot
>    icon (not strung, not drawn, no arrow on the string, no target); a crossbow anywhere; a harp.
> 9. **Crossbows, the branch's emblem** (accent: oiled walnut brown and dull brass). A heavy crossbow seen from above
>    at a slant, lying still across the cell from the upper left to the lower right: the thick stock of oiled walnut
>    worn pale where the cheek rests, the short black steel bow arms, the twisted hemp string at rest, an iron foot
>    stirrup at the nose, a dull brass plate round the trigger with three scratched tally marks. Over the stock hangs
>    an iron belt hook for drawing the string, on a broad strap; below it lie two short thick bolts with leather
>    vanes, side by side. It must **not** look like: the Point blank icon (not from the front, not aimed at the
>    viewer, no dust); a longbow or long arrows; a rifle.

If Gemini paints faces in cells 4 or 5: *"Cell 4 with only the two eyes in the shadow under the brim; cell 5 with no
head at all, only the hands, the dagger and the chest."* If cells 1 and 7 come out alike: *"Cell 1 cold silver with
no blood at all; cell 7 with the bright red spray between the two plates."*

Left to right, top to bottom, the cells become: `answering_steel`, `stake_down`, `make_kindling`, `break_their_nerve`,
`last_kindness`, `rain_of_arrows`, `bolt_through`, `bows`, `crossbows`. The command, once the sheet is saved (one line):

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=3x3 --trim --size=48 res://art_source/gemini/action_icons/sheet_b.png res://assets/ui/skill_icons answering_steel stake_down make_kindling break_their_nerve last_kindness rain_of_arrows bolt_through bows crossbows

then `--import`. The actions and their skills already name their pictures; for the two branches, take the `"icon"` off
`"bows"` and `"crossbows"` in `GameData.SKILL_BRANCHES`.

### Cells 10 to 12 (step 18c, the fighting styles)

By the collar and False blow are the free hand's two actions; the third is the emblem of the branch Shield and steel,
which borrows the Shield bash's picture today.

> 10. **By the collar** (accent: mustard yellow cloth). Seen close, from the side, at the height of the chest: a big bare
>     left hand, scarred across the knuckles and with a dirty linen wrap round the palm, has closed on the bunched
>     collar of an enemy's quilted mustard-yellow jacket and is hauling it hard round to the right, so that the cloth is
>     twisted into a tight spiral of folds under the fist, two wooden toggles flying off it and one seam bursting white
>     stuffing. The jacket is empty of a face: the top of the cell cuts it at the throat, where a loose chain and a
>     small tin badge swing out sideways with the turn. Under the fist two curved, worn boot-scrapes in the dust make a
>     half circle on the ground, the path of two people changing places. At the left edge, held low, back and out of the
>     way, the pommel of the sword that this hand does not need. It must **not** look like: the Shield shove icon (no
>     shield, no flat push: the movement is a turn); a punch or a brawl (the hand grips, it does not strike); a
>     hanging or a strangling; a handshake; no faces.
> 11. **False blow** (accent: ghostly pale blue against one true line of warm white steel). One and the same sword
>     drawn twice. High on the left, coming down in a wide, showy cut, is the lie: a sword of nothing but thin pale
>     blue outline and mist, see-through, its tail of motion fraying into smoke. Low on the right, coming up short and
>     straight from below, is the truth: the same sword solid, plain, nicked, its edge lit warm white. Between them,
>     in the middle of the cell, an enemy's round iron-rimmed buckler has been lifted high to meet the false one and
>     has left everything beneath it bare: we see its worn inside, the straps, the forearm, and under the raised arm a
>     wide open patch of undyed shirt. It must **not** look like: the Parry icon (the blades never touch, no sparks);
>     the Answering steel icon (no beaten blade in the dirt, the same sword twice); magic or a ghost (the pale sword is
>     a trick of the eye, drawn like smoke, no glow); two fighters, no faces.
> 12. **Shield and steel, the branch's emblem** (accent: deep oxblood red). A round wooden shield painted deep oxblood red,
>     much used, seen three-quarters from the right, its iron rim polished bright at the top edge by years of blows;
>     over that rim, resting in a groove worn into it, lies the blade of a short broad arming sword, pointing up and to
>     the left, both held still, ready, as one single tool. On the red boards, seven short tally cuts in two rows, and one
>     replaced plank of raw new wood. The sword's grip is wrapped in the same red leather as the shield's strap, which
>     shows hanging below. It must **not** look like: the Shields branch icon or the Shield Wall (never a shield alone,
>     nor a row of them); the Shield bash (nothing is being struck, no impact lines); a heraldic coat of arms, crossed
>     swords behind a shield, a trophy on a wall.

They become `by_the_collar`, `false_blow` and `shield_and_steel` (then take the `"icon"` off that branch in
`GameData.SKILL_BRANCHES`).

### Cells 13 and 14 (step 18d, two weapons)

The mastery's action, and the emblem of the branch Two weapons (which borrows the Parry's picture today).

> 13. **Whirl of steel** (accent: burnt copper-orange leaves and dust). Seen straight from above, like looking down a
>     well: on trampled autumn ground two weapons sweep round one empty centre, chasing each other's tail. On the
>     upper right a straight arming sword, on the lower left a short-hafted bearded axe, quite unlike each other, both
>     pointing outward and both in mid-sweep the same way round, so that together they draw one broken ring. Behind
>     each edge trails a thick curved band of flung copper-orange oak leaves, grit and dust, strong and opaque,
>     thickest just behind the steel and thinning into single tumbling leaves. In the very centre, small, only the
>     twisted print of one boot heel, ground deep into the earth. At the rim of the ring, three cut things fly outward:
>     half a spear shaft, a snapped strap, a splinter of shield. It must **not** look like: the Roundhouse's old icon
>     (never one single axe in a circle: two different weapons, and seen from above); a tornado, wind magic or fire (the
>     orange is leaves and dust, no glow); a saw blade, a yin-yang or a recycling sign; no person in the middle.
> 14. **Two weapons, the branch's emblem** (accent: one hilt wrapped in bright verdigris green cord, the other in bone
>     white). Two worn weapons hanging side by side, upright, points down, from one broad, cracked black leather belt
>     that crosses the top of the cell: on the left a narrow sword, its grip bound in verdigris-green cord, on the
>     right a small flanged iron mace, its grip bound in bone-white cord. Their shadows fall on the dark wall behind
>     and there, and only there, they cross. The belt is worn through in two places where they have knocked
>     for years, and an old brass ring joins the two hangers. Still, heavy, at rest, a traveller's tools after the
>     day. It must **not** look like: the Parry icon or any X of crossed blades (they hang parallel, they never touch);
>     a matched pair of twin swords or daggers; a shop display, a coat of arms; hands or a figure.

They become `whirl_of_steel` and `two_weapons` (then take the `"icon"` off that branch).

### Cells 15 to 20 (step 18e, the skills' own actions)

> 15. **Slip past** (accent: pale straw yellow). Seen low, from behind: a lean figure from the waist down only, in patched
>     dun trousers and soft wrapped shoes, is sliding sideways through a gap hardly wider than itself between two big
>     dark shapes, the hem of an enemy's mail on the left and the rim of a shield on the right, both cut off by the
>     edges of the cell. The trailing foot has just left a fresh, curved skid mark in a floor of pale straw, and the straw
>     it kicks up, light yellow, the brightest thing in the icon, hangs in the gap exactly where the body was a moment
>     ago; a rusty blade coming down from above cuts nothing but that straw. It must **not** look like: the boots icon of
>     On the move (a whole gap and two enemies, not a pair of shoes); someone running away in the open; a dancer.
> 16. **Trade places** (accent: two cloth armbands, one teal, one madder red). Two forearms, seen from above, gripping each
>     other just below the elbow in the middle of the cell, the left one in a boiled leather bracer with a teal armband,
>     the right one bare and hairy with a madder-red armband, each pulling the other past: round the clasp the two pairs
>     of boot prints in grey mud cross over in a figure of eight, the fresh ones deep and wet. The muscles are drawn
>     tight, the leather creaks, a little mud flies off one elbow. It must **not** look like: a friendly handshake or
>     arm-wrestling (they grip by the forearm and both lean past each other); the By the collar icon (no fist in
>     cloth, both willing); arrows or symbols of exchange.
> 17. **Call them out** (accent: spilt dark ale, amber brown). An insult made into an object: a dented pewter tankard,
>     upside down, has just been slammed on the top rim of a battered shield held flat like a table, and the last of the
>     dark amber ale leaps up from under it in a ragged crown of drops. Behind it, out of the dark, a crooked,
>     grimy finger in a torn glove beckons the viewer, once, plainly. A broken tooth lies on the shield beside the
>     tankard. It must **not** look like: the War Cry icon (no horn, no open mouth); a tavern sign or a toast (the cup is
>     upside down, everything is spilt); a rude modern gesture: the finger only beckons.
> 18. **Heels in the mud** (accent: thick wet slate-blue clay). Two heavy, iron-shod boots side by side, seen from
>     the front at ground level, driven ankle-deep into slick slate-blue clay, toes turned out; in front of them the clay
>     has been pushed up in a thick folded ridge, like cloth, by something that shoved and lost, and the broken butt of
>     a pole lies snapped against the left shin. Water fills the ruts behind the heels. Nothing moves; all the force
>     shows in the mud. It must **not** look like: the Stake down icon (nothing pierces the boots, no spear, two feet and
>     planted by choice); the On the move boots (sunk and immovable, not walking); roots or a tree.
> 19. **Bind the wound** (accent: clean white linen with one poppy-red stain). Close: a forearm lying on a folded cloak, and
>     round it a strip of clean white linen, half wound, the only bright clean thing on this whole sheet, with one
>     round poppy-red stain coming through the second turn. Two steady, weathered hands work it, one
>     holding the turn down with the thumb, the other pulling the strip taut toward the upper right, its end caught between
>     teeth that we only guess beyond the edge. Beside the arm a small open clay pot of green salve and a sprig of
>     yarrow. It must **not** look like: the Last kindness icon (no dagger, no candle, work and not farewell); a modern
>     bandage, a cross or a medical sign; a glove or a bracer; gore.
> 20. **Sound the horn** (accent: winter sunrise rose and gold on black horn). A huge curved aurochs war horn, black and
>     glossy, banded with three hammered bronze rings and chipped at the rim, rises diagonally from the lower left, its
>     wide mouth opening toward the upper right against a small patch of sky where a cold rose and gold dawn is breaking.
>     The breath of it comes out as a thick cone of frosty air that shakes the snow off a pine bough at the edge and
>     sets a torn pennant snapping. A mitten holds it from below, the strap swinging. It must **not** look like: the
>     **War Cry icon, which is also a horn** (that one is small, brown and aimed sideways; this one is huge, black and
>     banded, aimed up at a dawn); a drinking horn, a musical note, sound waves as lines; a hunting scene.

They become `slip_past`, `trade_places`, `call_them_out`, `heels_in_the_mud`, `bind_the_wound` and `sound_the_horn`.

### Cells 21 to 26 (step 18g-2, the backgrounds' new actions and the Wind rider)

Until these are painted, the six buttons borrow the picture of their background's (or the winged's) skill branch, so each must be
told at a glance from that emblem too.

> 21. **Cast the net** (accent: sea-green cord with pale cork floats). Seen from below and a little behind, at the instant the
>     throw opens: a big round fisherman's net, knotted from thick wet sea-green cord, spreads across two thirds of the
>     cell like a huge uneven flower, flung from the lower left corner, where only two wet, red-knuckled hands and the frayed
>     cuffs of a tarred wool jersey still show, fingers wide open, just empty. Round its rim fly small grey lead weights and
>     a few pale, chewed cork floats, each dragging its piece of the edge at its own pace, so the mouth is ragged and not a
>     perfect circle. Fine drops of cold water shake off the knots and catch the warm light. One big fish scale and a
>     strand of brown weed are caught in the mesh. On the far right, half under the falling edge, the crest of an iron helmet
>     and the point of a raised sword are already snagged and dragged down to one side. It must **not** look like: the
>     Fisherman's emblem (nothing hung up to dry, no boat, no hook); a spider's web (heavy, wet, knotted rope, no spokes
>     meeting in a centre); a catch of fish; a lasso; a modern sports net.
> 22. **Dirt in the eyes** (accent: hot rust-brown earth with one raw pink eye). Very close, from the side: a filthy open hand in
>     a fingerless leather glove, with black nails and a bent little finger that once broke and set badly, has just been
>     thrust in from the left edge, and out of it bursts a dense fan of rust-brown dirt, thickest at the palm and ragged at
>     the front: crumbs of clay, three small pebbles, a bent rusty nail, a torn dandelion root with its white hair, dry
>     grass. On the right, cut off by the edge so that no whole face is seen, the target: the dented brow and cheek plate of
>     an open iron helmet snapping backward, and in the gap one single eye, squeezed almost shut, raw pink and streaming,
>     with grit on the lashes and a clean wet track running down through the dust. Behind the fan of dirt everything is a
>     brown haze. It must **not** look like: the Reaver's emblem (no axe, no ship); a spell or a puff of magic
>     powder (heavy lumps, real earth, no glow); an explosion; a farmer sowing seed; a slap or a punch (the hand never
>     touches).
> 23. **Set a snare** (accent: frost white and pale birch bark, with one thread of red wool). Seen from above, close to the ground,
>     in cold early light: on a path of trodden snow between two dead bracken stems lies an open noose of thin, dark,
>     greased cord, as wide as a boot, so well laid that only its upper half shows, the rest already dusted over with
>     snow. From the knot the cord runs tight to a forked peg of pale birch, its bark peeling in curls, hammered into the
>     frozen earth and notched by a knife, and from the notch up to a bent green sapling that leaves the cell at the top right
>     like a drawn bow, trembling with force. A hand in a rabbit-fur mitten is just letting go of the peg with two fingers,
>     as carefully as if it were asleep. A single thread of red wool, tied by the trapper as their own mark, hangs from
>     the fork. One clear, big, nailed boot print in the snow points straight at the noose, a step away. It must **not** look
>     like: the Trapper's emblem (no iron jaws, no pelt, no bow); a toothed bear trap; a gallows or a hangman's noose (flat on
>     the ground, thin, with no thick coils); a caught animal; a fishing line.
> 24. **Bitter draught** (accent: murky yellow-green, like pond water with the sun in it). Close and quiet: a small, squat,
>     chipped horn cup with a split rim mended with pitch is tipped toward the viewer's right by a steady old hand with
>     earth in the creases and a burnt thumb, and a thick, murky yellow-green liquid slides over the lip in one slow tongue,
>     with a sliver of root, a bay leaf and some seeds going down with it. It is so bitter that the steam rising off it
>     curls back on itself. Beneath the cup, cut off by the lower edge, only the cracked lips and the stubbled chin of a
>     spent fighter, grey with dust, pulled into a grimace, a green drop already running down to the collar of a sweat-dark
>     gambeson. On the left, hanging from the healer's wrist on a string, a bunch of dried wormwood and a tiny bone spoon.
>     It must **not** look like: the Herbalist's emblem (no mortar, no basket of flowers); a glass potion bottle, anything that
>     glows or bubbles; a toast or a tavern cup (the Call them out tankard is pewter, upside down and full of ale); a
>     chalice; a poisoning.
> 25. **Play dead** (accent: faded harlequin patches, mustard yellow and plum, on grey ground). Seen low along the ground: someone lies
>     flat on their back among trampled grass and broken arrows, shown only from the chest to the top of the head and
>     turned three quarters away, in a worn, patched player's jacket of faded mustard and plum diamonds, one brass bell still
>     on the collar. An arrow stands upright out of the armpit, plainly held there by the arm. The limp hand lies palm up in
>     the mud with a smear of something red that is too bright, and a crushed red berry beside it gives the trick away. A fat
>     black crow has landed on the chest and leans down, head cocked, staring; and under the half-closed lashes one eye
>     has slid open just enough to look straight back at it. Past them, out of focus, two pairs of heavy boots walk by
>     without stopping. It must **not** look like: the Mummer's emblem (no mask, no juggling balls, no stage); a real
>     corpse, a skull, a grave or anything gory; someone asleep; a jester laughing; the Last kindness icon (no second
>     person tending them, no candlelight).
> 26. **Wind rider** (accent: high cold sky blue with a rim of white gold). Seen from far above, looking down past a wing: one huge
>     brown and cream wing, like a buzzard's, strong and torn, with two primaries missing and one bound with a strip of
>     leather, sweeps in from the upper left, bent by the force of the air until its long finger-feathers spread and curl
>     upward at the tips, every edge lit with white gold. The wind itself can be seen: three thick, pale blue streams, like
>     combed wool, roll under the wing and lift it, carrying dry leaves, a loose feather and a torn scrap of pennant. Far
>     below, tiny and tilted, a patchwork of brown fields, a thread of river and a cluster of toy-small shields and
>     spears look up from their own shadows. It must **not** look like: the Winged's emblem (not a pair of open wings seen
>     from the front, not a crest); an angel, a white dove or an eagle on a coat of arms; an arrow's fletching; a bird with
>     a head and a beak; magic swirls.

They become `cast_the_net`, `dirt_in_the_eyes`, `set_a_snare`, `bitter_draught`, `play_dead` and `wind_rider`.

### The sheets

- **Sheet B, 4x4, the sixteen actions**: cells 1 to 7, 10, 11, 13 and 15 to 20, in that order (use sheet A's style text as it is,
  "a sheet of 16 skill icons", "an exact 4x4 grid"). Save it as `art_source/gemini/action_icons/sheet_b.png`. The command:

      tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --trim --size=48 res://art_source/gemini/action_icons/sheet_b.png res://assets/ui/skill_icons answering_steel stake_down make_kindling break_their_nerve last_kindness rain_of_arrows bolt_through by_the_collar false_blow whirl_of_steel slip_past trade_places call_them_out heels_in_the_mud bind_the_wound sound_the_horn

- **Sheet C, 2x2, the four branch emblems**: cells 8, 9, 12 and 14 ("a sheet of 4 skill icons", "an exact 2x2 grid"), saved as
  `sheet_c.png` and cut with `--grid=2x2` into `bows crossbows shield_and_steel two_weapons`; then take the `"icon"` off
  those four branches. They already borrow good pictures, so this sheet can wait.

- **Sheet D, 3x2, the six actions of 18g-2** (still to paint): cells 21 to 26, in that order ("a sheet of 6 skill icons", "an exact grid
  of 3 columns and 2 rows of equal square cells", a 3:2 picture), with sheet B attached as the style. Save it as
  `art_source/gemini/action_icons/sheet_d.png`. The command, then each action's `"icon"` in `GameData.ACTIONS` becomes its own id:

      tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --grid=3x2 --trim --size=48 res://art_source/gemini/action_icons/sheet_d.png res://assets/ui/skill_icons cast_the_net dirt_in_the_eyes set_a_snare bitter_draught play_dead wind_rider

The sixteen prompts are long: if Gemini will not take them in one go, ask for the sheet in two halves of 8 (a 4x2 grid each),
the first attached as the style of the second.

## Sheet E: the beasts, the throw, the bag and three emblems (2026-12-16)

**Painted and in the game** (2026-12-16): `action_icons/sheet_e.jpeg`, the owner's Gemini, every cell right at the first
try. Cut as whole scenes, like sheet B:

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --inset=12 --tolerance=-1 --size=48 res://art_source/gemini/action_icons/sheet_e.jpeg res://assets/ui/skill_icons bite gore spit hamstring drag_down web blinding_spit bowl_over throw use_bag roundhouse medium_armor beast orc venom blood_fury

Sixteen pictures the game still borrows or lacks, gathered into one 4x4 sheet (the list comes from `GameData.ACTIONS` and
`SKILL_BRANCHES`, every `"icon"` that names someone else's picture):

- the beasts' blows and second actions (steps 23d, 23e, 26), which the player sees on the enemy's turn, in the battle log
  and in the enemy's tooltip: **Bite** and **Gore** (no picture at all), **Spit** (the Shoot's), **Hamstring** (Stake
  down's), **Drag down**, **Bowl over** (both the Sweep's), **Web** (the Fisherman's), **Blinding spit** (the Reaver's);
- the company's own new buttons: **Throw** (step 23h-3, the Shoot's) and **Bag** (step 23h-1, none at all);
- the **Roundhouse**, which has always borrowed the Wide swing's;
- three branch emblems: **Medium armor** (step 20a-3, the Heavy armor's), **Beast** and **Orc** (the heritage skills, which
  show on every wolf's, spider's, boar's and orc's sheet: today the Hunter's and the Reaver's);
- two skills of their own, the ones the player meets most on the enemy: **Venom** (every spider) and **Blood fury**
  (every orc).

So that the sheet is told apart at a glance from sheets A and B, **ten of the sixteen are about beasts and orcs**: they
must look like the enemy's tools, never like the company's. The beasts' cells show **only part of the beast** (a jaw, a
leg, a tusk, a strand of web), never a whole animal portrait, and each beast's part matches its line in the creatures'
design sheet (`event_pictures_prompts.md`, *The creatures*): the dire wolf's rust and soot fur and bone-white scars, the
spitting spider's bone-white carapace with black bands and yellow-green venom, the boars' bristles, dried mud and
yellowed tusks.

**How to paint it:** a **square (1:1)** picture, in a new chat, with **sheet B attached** (`action_icons/sheet_b.jpeg`,
the most recent painted sheet) and **sheet A attached** too (`action_icons/sheet_a.jpeg`), saying *"in exactly the same
style as these two sheets"*. Paste the style of sheet A (above, *The style*) as it is ("a sheet of 16 skill icons", "an
exact 4x4 grid"), then the text below. Save it as `art_source/gemini/action_icons/sheet_e.png` (tries: `sheet_e_2.png`...).
If Gemini will not take the whole prompt in one go, ask for cells 1 to 8 as a 4x2 sheet first and cells 9 to 16 as a
second 4x2 sheet with the first attached; save them as `sheet_e_top.png` and `sheet_e_bottom.png`.

> [the style above]
>
> The 16 icons, left to right, top to bottom. Each is one emblem caught at its most telling instant, each is built around
> its own accent colour, and no two share one. Cells 1 to 8 are a wild animal's attacks: show only the part of the beast
> that does it (jaws, a leg, tusks, a spinneret), close and huge, never a whole animal standing for a portrait, never a
> cute or noble animal. They are things done **to** a soldier, so the soldier's worn gear is in each of them too, small.
>
> 1. **Bite** (accent: wet raw pink of the gums and tongue, with ivory teeth). Seen from just in front, at the instant
>    the jaws close: the open mouth of a huge wolf fills the cell from the upper right, the heavy underslung lower jaw
>    and the upper one closing on the leather-bound forearm of a soldier that comes in from the lower left. The fur round
>    the muzzle is coarse, rust-brown going to soot black, with one old bone-white scar across the nose. The gums are
>    drawn back, glistening **raw pink**, the strongest colour, with a thick rope of saliva stretched between the teeth;
>    the long yellowed ivory canines sink into a boiled-leather bracer and crack it, two of its brass studs popping off
>    and flying. The soldier's fist is clenched, a broken strap swinging. It must **not** look like: a dog's head on a
>    coat of arms, a snarling wolf portrait with both eyes looking at us (the eyes are out of the cell or a single slit at
>    the top edge); a dragon or a monster's maw (four plain wolf canines, no rows of fangs); the Stab icon's dark blood.
> 2. **Gore** (accent: muddy yellow-ivory tusks with a smear of fresh scarlet). Seen low, from the side, at ground level:
>    the long straight snout of a wild boar comes in from the left, its head jerked **upward** at the very end of the
>    thrust, so that one curved, chipped, yellow-ivory tusk, long as a knife, is hooking up from under the hem of a quilted
>    gambeson that hangs in from the right. The quilting splits along a seam and spills grey wool stuffing; one bright
>    scarlet streak runs along the inner curve of the tusk. The boar's snout is a wet, flat, black disc of a nose caked
>    with grey mud; its bristles stand up along the top of the head like a brush; clods of dry mud fall off the jaw. It
>    must **not** look like: the Bite icon (no open mouth, no wolf, no teeth closing: one tusk, hooking upward); a
>    mammoth's or elephant's tusk; a horn on a ram or a bull; a hunting trophy on a wall.
> 3. **Spit** (accent: sickly poison yellow-green). Seen from the side: from the upper left corner a narrow, pointed,
>    bone-white spider's head, banded with black, between two long thin jointed legs raised high like the poles of a tent,
>    **spits** a single long, thick, glistening string of poison yellow-green venom that arcs across the cell in a
>    curve and lands, at the lower right, on the iron rim of a round shield, where it sizzles and pits the metal in
>    little craters, sending up three thin grey threads of fume and dripping off the rim in heavy drops. The shield's
>    wood beside it is blackening. It must **not** look like: the Shoot icon (no arrow, no bow); a dragon's fire, a magic
>    bolt or anything that glows (the venom is wet and heavy, it drips, it falls in an arc); a snake; vomit; the Venom
>    icon (cell 15, where the poison is in a bite, not spat across the air).
> 4. **Hamstring** (accent: the bright scarlet line of a cut sinew, on grey wool). Seen low from behind, close to the
>    ground: the back of a soldier's lower leg, in coarse grey wool hose and a battered boot with its heel lifted mid-step.
>    From the lower right corner, low along the earth, a grey wolf's long muzzle has darted in and is already pulling
>    **away**, its jaws snapping shut on nothing, two thin ghost lines behind it showing how fast it came and went. Above
>    the boot top, across the back of the ankle, the hose is sliced open in one clean diagonal, and from it a thin, bright
>    scarlet line, the only red in the icon, runs down into the boot. The knee above has started to buckle, the whole leg
>    beginning to fold, a scuff of dust under the heel. It must **not** look like: the Stake down icon (no spear, nothing
>    pins the foot: the leg is folding, the wolf is leaving); the Sweep icon (no shaft, the foot is not kicked up into the
>    air); the Bite icon (the wolf does not hold on).
> 5. **Drag down** (accent: deep soot black of a huge mane, with one ember-orange glint in the eye). Seen from above and to
>    the side: a hulking dire wolf, only its massive blunt head, its short thick neck and a heavy dark mane, almost a lion's,
>    filling the left half of the cell, has its jaws locked on the leather shoulder strap of a soldier's mail shirt and is
>    **hauling it down and backward** with all its weight, its forelegs braced, claws digging four furrows into the earth.
>    The soldier is only the shoulder, the strap pulled taut as a bowstring, the mail sagging off it in a heavy grey fold,
>    and a gloved hand thrown out to the right, open, grabbing at air for balance, a dropped iron helmet tumbling past it.
>    The wolf's single visible eye is a small ember-orange glint in the black. It must **not** look like: the Bite icon (it
>    is about the weight and the pull, the jaws on the strap, not on flesh; no pink gums); a dog playing tug-of-war; the
>    Sweep icon (no shaft, no foot in the air); a hunting tapestry.
> 6. **Web** (accent: wet silver-white silk, glistening). Seen from in front: a soldier's arm, raised to strike, holding a
>    short sword, is caught in mid-swing by **thick ropes of sticky silver-white silk** that have just been thrown over it
>    from the upper left and stretch back out of the cell toward their spinner, of which only the tips of two long, thin,
>    jointed black-and-bone-banded legs show at the very edge. The silk is not a neat round web: it is heavy, wet, clinging
>    strands and sheets, beaded with glistening droplets, wound round the wrist and the blade and glued to the shoulder,
>    pulling the arm back. The sword's point is stuck fast to a strand that stretches like melted cheese. It must **not**
>    look like: the Cast the net icon (no knotted green cord, no cork floats, no fisherman's hands); a neat spoked spider's
>    web with dew on it in a garden; cotton wool or cloud; Halloween decoration; a whole spider.
> 7. **Blinding spit** (accent: acid lime green on a dented iron helmet). Very close, from the side: the dented brow and
>    cheek plate of an open iron helmet, the head inside it **jerking back and away** to the left; a thick splash of
>    bright acid lime-green venom has just struck the eye-opening of the helmet, spattering across the brow in a fan of
>    drops, eating little smoking pits into the iron and running down into the gap where the eye is, shown only as tightly
>    squeezed lashes and a wet track. A gloved hand flies up from below to cover it, too late, its fingers spread. From the
>    right edge, the thin, bone-white, black-banded tip of a spider's leg is just being drawn back. It must **not** look
>    like: the Dirt in the eyes icon (no brown dirt, no pebbles, no open hand throwing: the hand here is the victim's,
>    covering); the Spit icon (cell 3: no long arc across the cell, the venom has already landed, in the face); magic; a
>    whole face.
> 8. **Bowl over** (accent: flying clods of dark peat-brown mud and a burst of white dust). Seen from the side, at ground
>    level, at the instant of the impact: the hunched, bristling shoulder of a great boar, plated with cracked dried grey
>    mud and pine resin like old armour, slams in from the left **low, at knee height**, into a soldier's legs; the
>    soldier is only two legs in the air from the knees down, boots flipped up off the ground, toes pointing at the sky,
>    a dropped spear spinning above them. A huge spray of dark peat-brown mud clods and a burst of pale dust fly from where
>    the boar's front hooves dig in. A motion arc runs behind the shoulder, short and enormously heavy. It must **not**
>    look like: the Sweep icon (no spear shaft hitting the ankle, one boot only there: here a whole body is thrown, by an
>    animal's bulk); the Shield shove icon (no shield); the Gore icon (no tusk in the cloth: here it is the shoulder, the
>    weight); a bull at a bullfight.
>
> Cells 9 to 11 are the company's own moves.
>
> 9. **Throw** (accent: ash-pale wood and a red cloth grip, against a cold sky blue). Seen from just behind and below the
>    thrower's shoulder: a bare, sinewy right arm, sleeve rolled up, wrist band of plain leather, at the end of a full
>    overarm throw, the hand open and the fingers still spread, while a short heavy javelin, its ash shaft pale and its
>    middle wrapped in a grip of worn red cloth, its small barbed iron head pointing up and away, flies off **toward the
>    upper right** into a pale cold blue sky, spinning slightly so its tail is blurred. Behind it in the same arc, a second
>    weapon tumbling end over end, a little bearded throwing axe, shows it is a throw of many. It must **not** look like:
>    the Shoot icon (no bow, no feathered arrow, the shaft is thick and short); the Thrust icon (the spear has left the
>    hand, it is flying, the hand is empty); the Rain of arrows icon; a sport, an Olympic javelin.
> 10. **Bag** (accent: warm saddle brown leather with a bright brass buckle). The swap made into one picture: a worn
>    soldier's satchel of saddle-brown leather, its flap thrown back, its strap slung over a shoulder that we only guess at
>    the top edge, a **bright brass buckle** swinging open, the strongest colour. Out of its mouth a hand in a cracked
>    glove pulls the grip of a short spare sword, half drawn, while a second hand pushes into it from the other side a
>    dented quiver with three grey-fletched arrows: one thing going in, one coming out, at the same instant. Peeking out of
>    the bag's corner, a corked clay flask and a coil of cord. It must **not** look like: a merchant's money pouch or a
>    sack of gold (no coins anywhere); a traveller's backpack on a hook; a treasure chest; the Bind the wound icon (no
>    linen, no salve).
> 11. **Roundhouse** (accent: cold steel grey with a scarlet streak, against a dust-yellow blur). Seen straight from above,
>    like looking down on a fighter from a tower: a big two-handed war axe at the end of its long haft, sweeping in **one
>    full circle** around a single pair of iron-shod boots planted in pale yellow dust, the dust ripped up in a wide ring
>    by the blade; at three points of the ring, the axe's long blur strikes something and flings it outward: a splintered
>    shield rim, a spear's broken head, a spray of scarlet. Only one weapon, one boot pair, one ring. It must **not** look
>    like: the Whirl of steel icon (that one is two different weapons chasing each other, with copper-orange leaves; this is
>    one axe, a closed ring of yellow dust, a pair of boots); the Wide swing icon (seen from the side, a half arc); a saw
>    blade; a tornado.
>
> Cells 12 to 14 are the emblems of three kinds of skills: calm, still, nothing moving, like a still life.
>
> 12. **Medium armor, the branch's emblem** (accent: blue-black oiled scale with one warm brass edge). A short coat of
>    small overlapping iron scales, laid flat and slightly crumpled on a dark board, like a sleeping animal, each scale
>    blued almost black by oil and heat, with a thin brass edge round every row so the coat ripples with warm brass lines.
>    The leather lining shows at the turned-up hem; one scale is missing, its two lacing holes empty, and a new bright
>    scale waits beside it with a curved awl and a coil of fine wire. A mail coif, plain grey rings, lies half under the
>    coat's collar. It must **not** look like: the Heavy armor icon (no plate, no breastplate, nothing polished); a fish or
>    a dragon's scales; a chainmail shirt alone; a fantasy knight's armour on a stand.
> 13. **Beast, the branch's emblem** (accent: amber yellow of an animal's eye in the dark). Night, close, the stillest of
>    the beasts' cells: out of a deep black-green thicket of bracken, at the height of a man's knee, **two round amber eyes
>    shine**, set close together, low, steady, watching; between the stems below them a single huge clawed paw print, fresh,
>    pressed into wet black earth, the water still filling it; a tuft of coarse grey fur caught on a thorn on the left, and a
>    gnawed white rib bone on the right. Nothing else of the animal is seen. It must **not** look like: the Hunter's emblem
>    (no bow, no hunter's tools, no snare); a cat's face, a cartoon of eyes in the dark; a werewolf; a moon.
> 14. **Orc, the branch's emblem** (accent: dried blood brown-red on iron, and one yellowed tusk). A crude orc war-cleaver,
>    broad, heavy, hammered out of black pot-iron with the hammer marks still on it and a wedge of a blade notched like a
>    saw, driven upright into a stump, its haft wrapped in strips of hide; tied round the haft with sinew hangs a single
>    huge yellowed **tusk**, chipped, carved with three rough rings, swinging on its thong; the iron is crusted with dried
>    brown-red at the edge, and a crude red handprint is smeared on the stump below. Around it, trampled ground, a broken
>    horn bow. It must **not** look like: the Reaver's emblem (no Norse bearded axe, no ship, no braids); a butcher's
>    kitchen cleaver; a goblin's knife; a tribal mask; a skull totem.
>
> Cells 15 and 16 are two skills that the enemy is born with.
>
> 15. **Venom** (accent: thick poison yellow-green going into dark purple veins). Close, from above: a soldier's bare
>    forearm laid on dark ground, and on it **two small round puncture wounds** side by side, from which the skin all round
>    has turned a bruised dark purple, with thin dark veins spreading out from them in a branching star, toward the elbow;
>    one fat drop of yellow-green venom still sits glistening in one of the holes. Beside the arm, the long, curved,
>    glossy black fang that did it, snapped off at the root, lies in the dirt. The fingers of the hand are clenched and
>    pale. It must **not** look like: the Bitter draught icon (no cup, no liquid poured, no herbs); a snake bite with a
>    snake; a potion or a skull-and-bones; the Spit icon (nothing flies; the poison is in the arm); gore.
> 16. **Blood fury** (accent: hot furious crimson red, the strongest red on the sheet). Very close, from the side: the
>    grey-green knuckles of a huge orc fist, scarred, with a heavy iron ring on one finger, clenched so hard round the hide
>    grip of a notched cleaver that the hide creaks; down the back of the hand and the wrist run **three fresh wounds**, a
>    cut, a stab, an arrow still stuck in the forearm with its shaft broken off, and from them flows bright crimson blood
>    that the orc does not care about at all. Steam rises off the hot blood and off the skin. The fist is not falling:
>    it is rising, lifting the cleaver for the next blow. It must **not** look like: the Orc emblem (cell 14: no stump, no
>    tusk, this is a living fist in the fight); the War Cry (no mouth, no horn); a face; fire or a magic aura (the heat is
>    steam off blood, no glow).

If two of the beasts' cells come out alike: *"Cell N again: [its accent] the strongest colour, and [its one telling
thing] much bigger."* If Gemini paints whole animals: *"Cells 1 to 8 with only the part of the beast that acts (the
jaws, the tusk, the leg tips, the shoulder), cut by the edges of the cell, no whole animal."* If the orc in cell 16
comes out green like a cartoon: *"Cell 16 with the skin a dark, dull grey-green, scarred and weathered, nothing
bright except the blood."*

The cells become (in `assets/ui/skill_icons/`): `bite`, `gore`, `spit`, `hamstring`, `drag_down`, `web`,
`blinding_spit`, `bowl_over`, `throw`, `use_bag`, `roundhouse`, `medium_armor`, `beast`, `orc`, `venom`, `blood_fury`.
The command, once the sheet is saved (one line; for a sheet of whole little scenes like sheet B's, `--inset=12
--tolerance=-1` instead of `--trim`):

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --trim --size=48 res://art_source/gemini/action_icons/sheet_e.png res://assets/ui/skill_icons bite gore spit hamstring drag_down web blinding_spit bowl_over throw use_bag roundhouse medium_armor beast orc venom blood_fury

then `--import`. Then in `GameData.ACTIONS` each of the eleven actions' `"icon"` becomes its own id (Bite and Gore get
one), and the `"icon"` comes off `medium_armor`, `beast` and `orc` in `GameData.SKILL_BRANCHES`; Venom and Blood fury need
nothing (a skill shows its own picture when there is one). The test of step 14a (every branch and action has a picture)
still passes.

## Later

Sheet C (the four branch emblems) and sheet D (the six actions of 18g-2) are written above, still to paint. Step 27's
sheet B of the figures (guards, braces, the shield punch) will want buttons of its own when its stances are on the bar.
