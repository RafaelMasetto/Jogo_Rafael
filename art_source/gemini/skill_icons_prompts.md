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

## Sheet D: the backgrounds of our world (step 22b)

Step 22b replaced the backgrounds that were too like another game's and gave each region and race its own. Five of sheet
C's pictures fit the new trades and only changed name (Deserter -> `bg_turncloak`, Militiaman -> `bg_watchman`,
Sellsword -> `bg_free_lance`, Poacher -> `bg_trapper`, Caravan hand -> `bg_drover`). These 16 are new: one sheet,
each icon with its own accent colour, as the action icons have (painted and cut 2026-12-12, the first try). Save it as `art_source/gemini/skill_icons/sheet_d.png`
(or `.jpeg`; tries: `sheet_d_2`...).

The whole prompt, ready to paste:

> Create one square 1:1 image: a sheet of 16 skill icons for a grim, low-fantasy mercenary game, arranged as an exact 4x4 grid of equal square cells separated by thin near-black lines. Each cell holds one emblem, centred, with a clear margin all round so nothing touches the cell's edge, on a plain, flat, very dark charcoal background. Painted style: bold, simple silhouettes that read at a very small size, a dark outline around each object, detailed but restrained shading, a clear light side and shadow side, lit by warm firelight from the upper left. The base colours are weathered: worn iron, dark leather, dull brass, aged wood, bone and soot; on top of that each icon has one strong, saturated accent colour of its own, named in its cell, so the sixteen are told apart by colour as well as by shape. Plain, worn things that poor people used every day, not heroic, not ornate. No text, no letters, no numbers, no frames or borders inside the cells, no magical glow, no human faces or whole people. Each icon is the one object that tells an old trade. The 16 icons, left to right, top to bottom:
>
> 1. RAT-CATCHER (accent: sickly yellow-green). A rusty iron jaw trap, small and cruel, snapped shut on the long naked pink tail of a fat black rat; the rat itself, greasy fur standing in spikes, twists back over the trap with bared yellow teeth and one bright yellow-green eye. A crust of mouldy yellow-green cheese lies beside the trap's chain. Not a cute mouse, not a wooden spring trap.
> 2. REAVER (accent: deep sea teal). The carved prow of a northern longship seen from the side: a snarling wolf's head in dark tarred oak, its neck rising in one strong curve, the wood scarred by axe cuts and crusted white with salt, two lines of worn knotwork down the neck; a curl of cold deep-teal sea water breaks against its foot in heavy drops. Not a dragon, no fire, no whole ship, no sail.
> 3. BORDER VETERAN (accent: orc green). A massive severed orc tusk, thick as a wrist, yellowed ivory with a cracked tip and an iron band round its root, hanging by a frayed cord from the broken shaft of an old spear; tied beneath it a torn strip of orc war-cloth in strong dirty green, and along the spear's shaft a long row of small notches cut by knife, one for each year on the marches. No skull, no head.
> 4. CASTLE GUARD (accent: royal purple). A heavy iron ring of five huge old gate keys, the teeth of each key different, hung over the top of a small section of portcullis: thick black crossed iron bars ending in sharp points; knotted to the ring a faded but strong purple ribbon of a lord's livery with a lead seal. No helmet, no castle tower, no shield.
> 5. BARROW-WARDEN (accent: cold moss green-blue). A low grassy burial mound seen from the front, its dark doorway of three rough stones blocked by one great round slab, and across the slab a thick rusted chain pulled tight and locked with a crude iron padlock; bright blue-green moss creeps over the stones, and a small clay oil lamp stands at the foot of the slab. No skeleton, no cross, no gravestone, no spade.
> 6. FAIR CHAMPION (accent: bright poppy red). A broad old leather wrestler's belt, coiled in a loop and standing on its edge, with a big round battered brass buckle stamped with a charging ram; knotted through it a prize ribbon of bright poppy red, its two ends flying, and trampled straw sticking to the leather. No fists, no gloves, no blood, no gold cup.
> 7. CHARCOAL BURNER (accent: ember orange). A squat dome-shaped charcoal kiln of black earth and turf, as round as a beehive, cracked down one side so that a jagged line of deep ember orange shows from inside, a thick twist of grey-blue smoke leaning away from the hole at the top; a long wooden rake with soot-black teeth leans on it. No open flames, no campfire, no house.
> 8. TUNNEL-DIGGER (accent: lamp gold). A miner's short heavy pickaxe, its iron worn blunt and bright at both points, driven into a block of grey rock which splits in two around it; from the pick's haft hangs a small caged iron lamp with a strong golden light, which picks out a thin crooked vein of gold running through the broken rock. No cart, no helmet, no person.
> 9. STONE-KEEPER (accent: rowan-berry scarlet). One tall leaning standing stone of pale grey granite, pierced by a round hole through its upper half, three worn spirals carved below the hole; hung around it on a plait of grass a small garland of rowan with clusters of scarlet berries, and at its foot a shallow wooden bowl of white milk. No glow, no runes, no stone circle.
> 10. BARGEMAN (accent: river blue). The blunt square bow of a flat river barge seen from the front at a slight angle, its tarred planks patched with tin, an iron mooring ring with a wet rope on it; a long pole with a forked iron foot crosses in front of it diagonally, and strong blue river water folds away from the bow in two thick curls. No sail, no sea waves, no carved figurehead.
> 11. STEPPE RUNNER (accent: saffron yellow). A tall whipping switch of steppe grass bent flat by the wind, and bursting through it a short recurved horn bow with an arrow laid on the string; tied to the bow's upper tip two long narrow saffron-yellow streamers flying straight out to the right, like speed itself. No horse, no horseshoe, no saddle, no longbow.
> 12. CLIFF LOOKOUT (accent: sky blue). A dark jagged cliff ledge jutting from the left side with nothing beneath it, and on its very tip a curved signal horn of grey ram's horn with a bright sky-blue cord and tassel hanging over the drop; one large grey-and-white feather drifts down past the ledge. No bird, no wing, no tower, no person.
> 13. VINEYARD HAND (accent: grape purple). A short hooked pruning knife with a worn olive-wood handle, its curved blade stained, cutting through the woody stem of a heavy bunch of dark purple grapes; one broad vine leaf turning rust-red, and three drops of dark juice falling from the cut. No wine cup, no barrel, no basket.
> 14. SALT-BOILER (accent: crystal white and fire red). A wide shallow iron pan on three stubby legs, its rim crusted with thick sharp white crystals of salt heaped in the middle like a small snowy hill, with white steam rising in one slow curl; under the pan a bed of fire-red coals. A flat wooden skimmer rests across the rim. Not a cooking pot, no soup, no cauldron.
> 15. MUMMER (accent: motley red and mustard, in diamonds). A battered carved wooden stage mask of a laughing fool with a long hooked nose, one half painted faded red and the other half mustard, cracked down the middle, two drooping cloth horns with small dull brass bells; three leather juggling balls in the same red and mustard are caught in the air above it. A mask only, hollow-eyed, not a living face, not a skull, no playing cards.
> 16. HERBALIST (accent: fresh leaf green). A squat stone mortar with its pestle leaning in it, dark green pulp crushed inside and running down the lip; behind it a tied bundle of fresh bright green herbs with tiny white flowers, and across the front one twisted forked mandrake root, pale brown with fine hairs. No bottle, no potion, no skull, no book.

The command, once the sheet is saved (one line):

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --trim --inset=16 --size=48 res://art_source/gemini/skill_icons/sheet_d.jpeg res://assets/ui/skill_icons bg_rat_catcher bg_reaver bg_border_veteran bg_castle_guard bg_barrow_warden bg_fair_champion bg_charcoal_burner bg_tunnel_digger bg_stone_keeper bg_bargeman bg_steppe_runner bg_cliff_lookout bg_vineyard_hand bg_salt_boiler bg_mummer bg_herbalist

Four cells (Reaver, Barrow-warden, Bargeman, Steppe runner) have ground or water down to the corners: cut again with
`--top-corners` (and `-` for the others), or a dark square stays behind them. then `--import`.
