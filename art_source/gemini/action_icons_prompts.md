# Action icons: Gemini prompts (step 17f)

16 icons for the battle actions that came with step 17 (`GameData.ACTIONS`, `docs/actions.md`): the weapons' own
blows (7) and the actions of 17b (9). The owner paints them in Gemini by hand with the prompt below: **one sheet
of 16 icons in a 4x4 grid**, in the same style as the skill icons of step 14a, so the bottom bar looks like one
set. Until a picture comes, a plain blow's button shows its weapon and the others only their name.

The five actions painted in 14a keep their icons: Aimed shot, Shield bash, Shield Wall, War Cry, and Wide swing
(which the Roundhouse borrows).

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

## Later

Beasts' blows (Bite) and an own picture for the Roundhouse can come with a second sheet when wanted.
