# Skill icons: Gemini prompts (step 14a)

48 icons: one per skill branch (43) and one per battle ability (5). The owner paints them in Gemini by hand
with these prompts. Each prompt asks for a **sheet of 16 icons in a 4x4 grid**, so one sheet shares the same
frame, light and palette. Three sheets cover all 48.

**Start with sheet A as the test** (the plan: each part of step 14 starts with a small test the owner
approves). Only then paint B and C.

## Where the pictures go

Save each sheet as a PNG, at the size Gemini gives, in this folder with these names:

- `art_source/gemini/skill_icons/sheet_a.png`
- `art_source/gemini/skill_icons/sheet_b.png`
- `art_source/gemini/skill_icons/sheet_c.png`

Several tries of one sheet: `sheet_a_2.png`, `sheet_a_3.png`... Claude cuts the sheet into its 16 cells,
shrinks each to 48x48 and snaps it to the grimdark palette (`tools/snap_palette.gd --size=48x48`); the
originals stay here.

## Tips for Gemini

- Ask for a **square (1:1)** picture.
- If it writes words or letters on the icons, answer: *"The same sheet with no text, letters or numbers
  anywhere."*
- If the grid comes out uneven (cells of different sizes, icons crossing the lines), answer: *"Redo it as an
  exact 4x4 grid of equal square cells, every icon centred in its own cell and not touching the edges."*
- If one icon is wrong, ask for that cell again by its number (cells count from 1, left to right, top to bottom).
- For sheets B and C, give Gemini the picture of the sheet A you kept and say *"in exactly the same style as
  this sheet"*: that keeps the three sheets alike.

## The style (the same at the start of every prompt)

> A sheet of 16 skill icons for a grim, low-fantasy mercenary game, arranged as an exact 4x4 grid of equal
> square cells separated by thin near-black lines. Each cell holds one emblem, centred, with a margin all round,
> on a plain very dark charcoal background. Painted style: bold, simple silhouettes that read at a small size,
> a dark outline around each object, detailed but restrained shading, a clear light side and shadow side, lit
> by warm firelight from the upper left. Muted, weathered colours: worn iron, dark leather, dull brass, aged
> wood, bone and soot; deep red only for blood or a war banner. Plain, worn mercenary gear, not heroic or
> ornate; grim, bleak, weathered. No text, no letters, no numbers, no frames or borders inside the cells, no
> glow effects, no people's faces in close-up.

## Sheet A: weapons, armor and roles (the test)

> [the style above]
>
> The 16 icons, left to right, top to bottom:
> 1. Swords: a notched arming sword, point down.
> 2. Spears: two crossed ash-wood spears with leaf-shaped iron heads.
> 3. Axes: a bearded war axe with a worn haft.
> 4. Maces and hammers: a flanged iron mace crossed with a war hammer.
> 5. Daggers: a long dagger with a wrapped grip, blade angled down.
> 6. Bows and crossbows: a yew longbow with an arrow nocked, beside a small crossbow.
> 7. Two-handed weapons: a huge two-handed greatsword, point down, longer than the cell is tall, shown at an angle so it fits.
> 8. Light armor: a quilted gambeson jacket, stitched and patched.
> 9. Heavy armor: a dented steel breastplate over chain mail.
> 10. Shields: a battered round wooden shield with an iron boss.
> 11. Vanguard: a large shield planted in the mud with a spear standing behind it.
> 12. Skirmisher: a hooded cloak and a throwing knife in mid-flight.
> 13. Veteran: an old scarred helmet with a notch cut in it, resting on a crossed sword and axe.
> 14. Duelist: two blades crossing, sparks where they meet.
> 15. Survivor: a broken arrow shaft beside a bloodied bandage roll.
> 16. Leadership: a tattered war banner on a pole, dark red cloth.

## Sheet B: footwork, techniques, races, abilities, first backgrounds

> [the style above]
>
> The 16 icons, left to right, top to bottom:
> 1. Footwork: a worn leather boot mid-step, with a faint trail of footprints in mud.
> 2. Techniques: a weathered leather manual of combat, open, with a sword lying across it.
> 3. Human: a simple iron helmet with a nasal guard.
> 4. Dwarf: a heavy dwarven helm with a braided beard hanging below it.
> 5. Elf: a slender leaf-bladed knife and a pointed leaf.
> 6. Centaur: a horseshoe with a spear crossing it.
> 7. Winged: a single large dark grey feathered wing.
> 8. Aimed shot: an arrow drawn back on a bowstring, a small target ring ahead of it.
> 9. Shield bash: a round shield thrust forward with a burst of impact lines.
> 10. Wide swing: an axe sweeping in a wide arc, the arc drawn as a pale smear.
> 11. Shield Wall: three shields overlapping side by side in a row.
> 12. War cry: a horn of bone and brass, sound waves coming from its mouth.
> 13. Farmer: a pitchfork and a sheaf of wheat.
> 14. Fisherman: a fishing net with a hooked fish.
> 15. Hunter: a hunting horn and a deer antler.
> 16. Woodcutter: a felling axe sunk into a stump.

## Sheet C: the other backgrounds

> [the style above]
>
> The 16 icons, left to right, top to bottom:
> 1. Miller: a millstone with a sack of flour.
> 2. Blacksmith: a hammer resting on an anvil.
> 3. Shepherd: a crooked shepherd's staff and a tuft of wool.
> 4. Beggar: a cracked wooden bowl with a single copper coin.
> 5. Thief: a cut leather coin purse and a small knife.
> 6. Raider: a burning torch crossed with a hand axe.
> 7. Deserter: a torn military tabard dropped on the ground beside a discarded helmet.
> 8. Militiaman: a simple spear and a plain kettle hat.
> 9. Monk: a wooden prayer bead string and a small closed book.
> 10. Retired mercenary: an old sword hanging on a wall peg next to a tankard.
> 11. Squire: a polished helmet held in a cloth, with a pair of spurs.
> 12. Sellsword: a sword lying on a small pile of silver coins.
> 13. Gravedigger: a spade stuck in a fresh mound of earth.
> 14. Pit fighter: a pair of spiked knuckle-wraps, stained with blood.
> 15. Poacher: a snare of wire with a dead rabbit.
> 16. Caravan hand: a wooden cart wheel and a coiled rope.

## The other skills

Every other skill shows its branch's icon with its tier marked in code (`I`, `II`, `III`), so it needs no picture
of its own. An icon for every skill can come later, if wanted.
