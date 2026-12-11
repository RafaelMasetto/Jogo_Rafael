# Action icons: Gemini prompts (step 17f)

16 icons for the battle actions that came with step 17 (`GameData.ACTIONS`, `docs/actions.md`): the weapons' own
blows (7) and the actions of 17b (9). The owner paints them in Gemini by hand with the prompt below: **one sheet
of 16 icons in a 4x4 grid**, in the same style as the skill icons of step 14a, so the bottom bar looks like one
set. Until a picture comes, a plain blow's button shows its weapon and the others only their name.

The five actions painted in 14a keep their icons: Aimed shot, Shield bash, Shield Wall, War Cry, and Wide swing
(which the Roundhouse borrows).

## Where the picture goes

Save the sheet as a PNG, at the size Gemini gives, here:

- `art_source/gemini/action_icons/sheet_a.png`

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
  thrust, a chop from above), so a smear of motion or an impact mark helps.

## The style (the same as the skill icons')

> A sheet of 16 skill icons for a grim, low-fantasy mercenary game, arranged as an exact 4x4 grid of equal
> square cells separated by thin near-black lines. Each cell holds one emblem, centred, with a margin all round,
> on a plain very dark charcoal background. Painted style: bold, simple silhouettes that read at a small size,
> a dark outline around each object, detailed but restrained shading, a clear light side and shadow side, lit
> by warm firelight from the upper left. Muted, weathered colours: worn iron, dark leather, dull brass, aged
> wood, bone and soot; deep red only for blood or a war banner. Plain, worn mercenary gear, not heroic or
> ornate; grim, bleak, weathered. No text, no letters, no numbers, no frames or borders inside the cells, no
> glow effects, no people's faces in close-up.

## Sheet A: the blows and the new actions

> [the style above]
>
> The 16 icons, left to right, top to bottom. Each shows a combat move, with a pale smear for the motion:
> 1. Slash: an arming sword cutting sideways, a curved pale smear behind the blade.
> 2. Thrust: a leaf-headed spear driving straight forward, short speed lines behind the point.
> 3. Chop: a hand axe coming down at an angle, a short pale arc behind its head.
> 4. Downward strike: a heavy two-handed axe falling straight down onto a split log.
> 5. Bash: a spiked wooden club swung sideways, a small burst of impact lines at its head.
> 6. Stab: a dagger driven point-first downward, a drop of blood at the point.
> 7. Shoot: an arrow in flight, fletching and all, with a faint straight trail behind it.
> 8. Parry: two swords meeting edge to edge in a cross, a few sparks where they meet.
> 9. Overhead cut: a greatsword raised high above, about to fall, a long pale arc from above.
> 10. Spearwall: three spear points side by side, levelled forward like a fence.
> 11. Sweep: a spear shaft sweeping low across the ground, a boot knocked off its feet above it.
> 12. Hook shield: the bearded hook of an axe catching the rim of a round shield and pulling it aside.
> 13. Daze: a mace's head striking an iron helmet, a ring of small stars and impact lines.
> 14. Find the gap: a thin dagger slipping between two overlapping steel plates.
> 15. Point blank: a crossbow seen from the front at close range, the bolt's point aimed straight at the viewer.
> 16. Shield shove: a round shield pushed forward with force, a curved arrow showing the push.

## The names to cut it into

Left to right, top to bottom, the cells become (in `assets/ui/skill_icons/`):

`slash`, `thrust`, `chop`, `downward_strike`, `bash`, `stab`, `shoot`, `parry`, `overhead_cut`, `spearwall`,
`sweep`, `hook_shield`, `daze`, `find_the_gap`, `point_blank`, `shield_shove`

The command, once the sheet is saved (one line):

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --trim --size=48 res://art_source/gemini/action_icons/sheet_a.png res://assets/ui/skill_icons slash thrust chop downward_strike bash stab shoot parry overhead_cut spearwall sweep hook_shield daze find_the_gap point_blank shield_shove

then `--import`, and the battle bar shows them (each action names its picture in `GameData.ACTIONS`, "icon").

## Later

Beasts' blows (Bite) and an own picture for the Roundhouse can come with a second sheet when wanted.
