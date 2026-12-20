# A picture for every skill, part 1: the weapon skills (sheets 1 to 5)

**All 16 sheets painted and in the game** (2026-12-20, `skill_pictures/sheet_01.jpeg` to `sheet_16.jpeg`, every one at the
first try; cut with the commands under each sheet, `.jpeg`). Sixteen weak cells (two snow scenes filling the cell,
headless bodies, floating armour, people facing the wrong way) are painted again on a repair sheet,
`skill_pictures_repairs_prompts.md`; what they taught is in `icon_lessons.md` and in the style block below.

The owner, 2026-12-19: **every skill gets a picture of its own**. Until now only the branches and the skills that open an
action had one; every other skill showed its branch's emblem with its tier in Roman numerals (`SkillIcons.skill_icon`:
a skill's own picture wins as soon as `assets/ui/skill_icons/<skill id>.png` exists, and then no numeral is drawn).

249 skills need one (the three tier 6 skills of the cleaver, flail and polearm come with
`cleaver_flail_polearm_icons_prompts.md`'s sheet F). They are painted on **16 sheets of 16, 4x4** (the last one 3x3),
in the skill tree's order:

| File | Sheets | Skills |
|---|---|---|
| `skill_pictures_1_prompts.md` (this one) | 1 to 5 | swords, spears, axes, maces, daggers, bows, crossbows, cleavers, flails, polearms, two-handed weapons, the first two of shield and steel |
| `skill_pictures_2_prompts.md` | 6 to 10 | shield and steel, two weapons, duelist, shields, light, medium and heavy armor, vanguard, skirmisher, veteran, survivor, the first two of leadership |
| `skill_pictures_3_prompts.md` | 11 to 16 | leadership, footwork, the races, the beasts and the orcs, the backgrounds |

A sheet may end in the middle of a branch: every cell stands on its own.

## How to paint them

1. The paint queue (`tools\paint_queue.ps1`) copies each sheet's text and files and files the picture. By hand: a new
   Gemini chat (Helium, thinking on High), a **square (1:1)** picture.
2. Attach **`art_source/gemini/skill_icons/sheet_d.jpeg`** and **`art_source/gemini/action_icons/sheet_e.jpeg`** (the
   style: one accent colour a cell, small whole scenes), and from sheet 2 on the sheet 1 you kept too, so all sixteen
   look like one set.
3. Paste the whole text of the sheet in one go.
4. Save it as `art_source/gemini/skill_pictures/sheet_NN.png` (a second try `sheet_01_2.png`; JPEG does too).

If Gemini writes words, letters or numerals: *"The same sheet with no text, letters, numbers or Roman numerals
anywhere."* If the grid comes out uneven: *"Redo it as an exact 4x4 grid of equal square cells, every icon centred in its
own cell and not touching the edges."* One icon wrong: ask for it again by its number (left to right, top row first).

## Cutting them

Each sheet's command is under it (whole scenes, as the action sheets). Then `--import`. Nothing else to wire: the game
finds each picture by its skill's name.

## The style

<!-- paint-style: skill style -->
> A sheet of 16 skill icons for a grim, low-fantasy mercenary game, arranged as an exact 4x4 grid of equal square cells
> separated by thin near-black lines. Each cell is one small scene or emblem, centred, with a clear margin all round so
> nothing touches the cell's edge, on a plain, flat, very dark charcoal background. Painted style: bold, simple
> silhouettes that read at a very small size (48 pixels), a dark outline around each thing, detailed but restrained
> shading, a clear light side and shadow side, lit by warm firelight from the upper left. The base colours are weathered:
> worn iron, dark leather, dull brass, aged wood, bone and soot; on top of that **each icon has one strong, saturated
> accent colour of its own**, named in its cell, and no two cells share one, so the sixteen are told apart by colour as
> well as by shape. Each icon shows one skill of a hardened fighter: what the skill does, as one telling moment or one
> telling object, never a generic weapon on its own. Plain, worn mercenary and peasant gear, not heroic, not ornate, no
> gold leaf; grim, bleak, weathered, violent. No text, no letters, no numbers, no Roman numerals, no runes that read as
> writing, no frames or borders inside the cells, no magical glow. **People:** no face is ever seen (it is lost in a
> helmet's shadow, under a hood, or the head is seen from behind), but every body has its head or is cut off by the cell's
> own edge: never a collar or a neck with nothing above it. A hand, an arm, a wing or a leg comes in from the cell's edge,
> where its body is, or belongs to a body we see; armour and helmets are worn by somebody or lie on the ground, never
> float in the air. Say which way each body faces. **Ground:** each scene stands on a small patch of ground in the middle
> of the dark charcoal background; snow, water, sky or mist never fill a cell to its edges. Light and heat are shown by
> what they fall on, never by a drawn sun or moon disc. (These rules: `art_source/gemini/icon_lessons.md`.)

## Sheet 1: swords, spears, the first two of the axes

<!-- paint: art_source/gemini/skill_pictures/sheet_01.png | attach: art_source/gemini/skill_icons/sheet_d.jpeg; art_source/gemini/action_icons/sheet_e.jpeg | prefix: Create an image, square 1:1, in exactly the same style as the attached sheets. | grid: 4x4 -->
> [the skill style above]
>
> The 16 icons, left to right, top to bottom:
>
> 1. **Sword drills** (a sword skill; accent: straw gold). A practice pell: a thick wooden post wrapped in sacking and
>    tied round with rope, scarred by dozens of old diagonal cuts, and a notched arming sword caught at the very end of a
>    fresh slash across it, the cut gaping and a burst of **bright golden straw** spilling from it in a fan. The post's top
>    is chopped ragged; one loose rope end swings. A soldier's daily practice, nothing more. It must **not** look like a
>    sword alone at rest, point down.
> 2. **Loose wrist** (a sword skill: less fatigue; accent: sky blue). A bare, sinewy hand, fingers open and easy, lets an
>    arming sword hang by its grip between thumb and two fingers, the blade swinging gently like a pendulum, a faint pale
>    arc showing its swing; round the wrist a frayed band of **sky-blue** cloth, dark with sweat at the edge. Relaxed, no
>    strain in the tendons at all. Not a fist, not a sword raised to strike.
> 3. **Quick guard** (a sword skill: the parry comes faster; accent: amber). A small brass hourglass standing upright,
>    its **amber** sand just begun to run, only a pinch in the lower bulb, and already in front of it a sword has snapped
>    up into a high horizontal guard, its blade's shadow falling across the glass. The point: the guard is there before
>    the sand. No second weapon, no sparks.
> 4. **True edge** (a sword skill: every sword blow surer; accent: cobalt blue). A **cobalt-blue** silk ribbon drifting
>    in the air, cut clean in two by the edge of a sword passing through it, the two halves fluttering apart with perfect
>    straight ends, the blade's edge shining in one bright line. Precision, not force. No target board, no blood.
> 5. **The whole blade** (a sword skill: the parry turns arrows too; accent: leaf green). A sword held flat across the
>    cell, its blade at an angle, and an arrow glancing off the steel in a small spray of splinters and one spark, the
>    arrow spinning away with its **leaf-green** goose fletching tumbling end over end. It must **not** look like two
>    blades crossing.
> 6. **Quick blade** (a sword skill: every sword blow costs less time; accent: violet). One sword shown three times in
>    the same instant, three overlapping pale ghost blades fanned like a hand of cards along a tight zigzag, the third and
>    sharpest at the end of the move; tied to the pommel, a short **violet** tassel streaming in the same zigzag. Speed.
>    It must **not** look like three different swords or a circle.
> 7. **Sword song** (a sword skill: each hit makes them harder to hit; accent: scarlet). A sword held upright by a
>    leather-gloved fist, the blade quivering after a blow, drawn with fine, close, curved lines of vibration along its
>    length like a struck bell, and a curve of small **scarlet** drops flicking off its point. It rings. Not a glow, no
>    musical notes.
> 8. **Spear drills** (a spear skill; accent: rust orange). An iron ring, rusted to a bright **rust orange**, hanging on a
>    cord from a bare branch and spinning, with the leaf-shaped point of a spear passing exactly through its centre
>    without touching it; the ash shaft comes in from the lower left. A drill of the eye and hand.
> 9. **Steady shaft** (a spear skill: less fatigue; accent: ochre). A long spear balanced perfectly level on one bare
>    upturned forefinger, at its point of balance, where a band of worn **ochre** leather is wrapped round the shaft; the
>    point at one side, the iron butt at the other, both still. Weightless and calm.
> 10. **Heel on the shaft** (a spear skill: the levelled spear and the sweep come faster; accent: verdigris). Two hands on
>    a spear shaft, the rear one sliding right back to the very heel of the shaft, where a bronze butt-cap has gone a
>    strong **verdigris green**; pale polished stripes on the ash show where hands have slid a thousand times. Quick,
>    practised hands; the point out of the cell to the right.
> 11. **Eye for distance** (a spear skill: every spear blow surer; accent: teal). A spear lying along the bottom of the
>    cell, its point to the right, and beyond the point a short wooden stake with a **teal** rag tied to it; between them,
>    three white pebbles laid in a line on the dark ground, a pace apart: the spearman's measured reach.
> 12. **Keep at bay** (a spear skill: free blows with a spear land more often; accent: crimson). A spear's leaf point
>    levelled at the right, and just beyond it an enemy's bare sword hand recoiling, jerked back, its knuckles opened by a
>    fresh **crimson** scratch from the point; the hand's sword tilts away. Nobody comes closer.
> 13. **Driven point** (a spear skill: a harder thrust; accent: lemon yellow). A spear point driven clean through a thick
>    oak plank, the iron coming out the back in a star of bursting splinters, the fresh heartwood inside showing a bright
>    **lemon yellow** against the dark weathered grey of the plank's face.
> 14. **Hedge of points** (a spear skill: whoever steps in is struck; accent: plum). One spear set low and slanting across
>    the cell, point forward, and twined round its shaft a cut branch of blackthorn, long black thorns and clusters of
>    dusky **plum-purple** sloes; an enemy boot halts just short of the point. It must **not** look like a row of spears
>    or a shield wall.
> 15. **Axe drills** (an axe skill; accent: rose pink). The trunk of a felled tree lying on its side, an old ring of
>    **rose-pink** paint daubed on the bark as a mark, and a bearded hand axe sunk dead in its centre, two earlier cuts
>    close beside it. A woodsman's target. It must **not** look like a shield or a chopping block.
> 16. **Let the weight work** (an axe skill: less fatigue; accent: birch white). Two open, relaxed hands just above an axe
>    that falls by its own weight, head first, into a log of **white birch** with black marks in its bark; the log is
>    splitting cleanly under it, the halves beginning to part. Nobody strains: gravity does it.

The command, once it is saved:

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --inset=12 --tolerance=-1 --size=48 res://art_source/gemini/skill_pictures/sheet_01.png res://assets/ui/skill_icons sword_drills loose_wrist quick_guard true_edge whole_blade flurry sword_song spear_drills steady_shaft heel_on_the_shaft eye_for_distance keep_at_bay driven_point hedge_of_points axe_drills let_the_weight_work

## Sheet 2: the axes, the maces, the first four of the daggers

<!-- paint: art_source/gemini/skill_pictures/sheet_02.png | attach: art_source/gemini/skill_icons/sheet_d.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/gemini/skill_pictures/sheet_01.png | prefix: Create an image, square 1:1, in exactly the same style as the attached sheets. | grid: 4x4 -->
> [the skill style above]
>
> The 16 icons, left to right, top to bottom:
>
> 1. **Crooked bite** (an axe skill: hooking shields comes surer; accent: rose pink). A close-up of a bearded axe's
>    crooked lower horn, the hook of the blade, with a torn strip of a shield's **rose-pink** leather rim-binding caught on
>    it, nails still hanging from the leather. Only the axe head and the shred. It must **not** look like a whole shield
>    being hooked.
> 2. **Feller's eye** (an axe skill: every axe blow surer; accent: amber). A tall pine trunk with a clean wedge-shaped
>    notch cut in it at exactly the right height, the inner wood pale, and beads of **amber** resin welling from the cut
>    and running down; the axe leans against the foot of the trunk. A feller who knows where the tree will fall.
> 3. **Hew** (an axe skill: shields help little against their axe; accent: mustard yellow). A round wooden shield painted
>    **mustard yellow**, split in two down its boards by one axe blow, the two halves falling apart, its iron rim snapped,
>    the axe still buried in the left half. The shield is ruined, not the man.
> 4. **Deep bite** (an axe skill: harder chops; accent: oxblood red). An axe sunk to its eye in a thick oaken door painted
>    **oxblood red**, a long crack running from the blade to the iron hinge, paint flakes bursting out round the cut.
> 5. **Carry through** (an axe skill: a killing blow swings on into the next enemy; accent: scarlet). One long, unbroken
>    curve of an axe's swing across the whole cell: on the left a broken shield rim falling away, the axe in the middle of
>    its arc, a line of **scarlet** drops flung along the curve, and on the right the edge just reaching the side of a
>    second iron helmet. One swing, two men.
> 6. **Mace drills** (a mace skill; accent: verdigris). An old bronze helmet set on a wooden stake as a practice head,
>    battered all over with round dents, the bronze gone a mottled **verdigris green**, a flanged iron mace leaning
>    against the stake. It must **not** look like a helmet being struck now.
> 7. **Falling weight** (a mace skill: less fatigue; accent: bone white dust). A war hammer dropping head first from a
>    just-opened hand onto a flat stone, striking it with its own weight; a puff of **bone-white** stone dust bursts from
>    under the head. The hand does nothing but let go.
> 8. **Bell-ringer** (a mace skill: Ring the helm comes faster; accent: bronze gold). A small **bronze-gold** chapel bell
>    hanging from a dark wooden yoke, swung hard, and in place of its clapper an iron mace head striking it from inside,
>    ringing curves spreading from its lip. It must **not** look like a helmet.
> 9. **Heavy hand** (a mace skill: every blunt blow surer; accent: copper). A mace head lowered onto a wooden table and
>    pressing a single **copper** coin flat into the boards, exactly on its centre, the coin squashed and bright. Weight
>    put precisely where it is wanted.
> 10. **Long echo** (a mace skill: the stunned lose more time; accent: teal). An iron helmet lying on its side in mud,
>    still shuddering, and a dozen widening rings spreading out from it across a **teal** puddle like ripples, the water
>    trembling, a dent in the helmet's crown.
> 11. **Bruiser** (a mace skill: harder bashes; accent: plum). A broad bare shoulder and upper arm, muscle and old scars,
>    marked by a huge round **plum-purple** bruise, and the spiked mace that made it resting across the shoulder. Not a
>    face, not a whole man.
> 12. **Dent the plate** (a mace skill: blunt blows wear armor away; accent: cobalt blue). A steel breastplate caved in by
>    the square face of a war hammer, the dent deep as a bowl, two rivets popped and flying, flakes of **cobalt-blue**
>    painted enamel cracking off round the blow.
> 13. **Knife drills** (a dagger skill; accent: saffron yellow). A hanging sack of corn stabbed with a dagger, the blade
>    still in it, and from the hole a thin stream of bright **saffron-yellow** maize grains running down into a little
>    heap below.
> 14. **Light hand** (a dagger skill: less fatigue; accent: sky blue). An open palm, calloused, with a slim dagger lying
>    across it, and beside the dagger a single small **sky-blue** jay's feather resting on the palm: the knife weighs no
>    more than the feather.
> 15. **Seam-finder** (a dagger skill: Find the gap comes surer; accent: lime green). The point of a dagger following the
>    stitched seam of a quilted gambeson, the stitches in bright **lime-green** thread, the point slipping between two
>    stitches. It must **not** look like steel plates.
> 16. **Close work** (a dagger skill: every dagger blow surer; accent: russet). A dagger held reversed in a fist, pressed
>    hard up against an enemy's wide **russet** leather belt beside its brass buckle, so close there is no room to swing:
>    only the belt, the buckle and the fist.

The command:

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --inset=12 --tolerance=-1 --size=48 res://art_source/gemini/skill_pictures/sheet_02.png res://assets/ui/skill_icons crooked_bite fellers_eye hew cleave carry_through mace_drills falling_weight bell_ringer heavy_hand long_echo bruiser dent_the_plate knife_drills light_hand seam_finder close_work

## Sheet 3: the daggers, the bows, the crossbows

<!-- paint: art_source/gemini/skill_pictures/sheet_03.png | attach: art_source/gemini/skill_icons/sheet_d.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/gemini/skill_pictures/sheet_01.png | prefix: Create an image, square 1:1, in exactly the same style as the attached sheets. | grid: 4x4 -->
> [the skill style above]
>
> The 16 icons, left to right, top to bottom:
>
> 1. **Between the plates** (a dagger skill: past armor, every turn; accent: crimson). A closed great helm seen from the
>    front, flat-topped and riveted, and the slim point of a dagger resting in its narrow eye-slit; one bright **crimson**
>    drop runs from the slit down the dark steel. No face shows inside, only shadow.
> 2. **Quick stab** (a dagger skill: every dagger blow costs less time; accent: emerald green). A dagger stabbing forward
>    so fast it is three overlapping see-through blades in one straight line, and alongside it, striking the same way, a
>    small **emerald-green** viper, mouth open, fangs out, its coils behind.
> 3. **Knife and smoke** (a dagger skill: they slip away unpunished; accent: dusky teal). A dagger left stuck in a wooden
>    post, its grip wrapped in **dusky teal** cord, and where its owner stood a thick curl of grey smoke twisting away in
>    an S, thinning to nothing: gone.
> 4. **Bow drills** (a bow skill; accent: chalk white). A round straw archery butt on a wooden tripod, its painted rings
>    faded **chalk white** and black, five arrows clustered tight in the inner ring, two more missed into the straw edge.
> 5. **Easy draw** (a bow skill: less fatigue; accent: copper). Three relaxed fingers in a leather tab with **copper**
>    rivets drawing a bowstring back, the string curving smoothly, the fingers easy, no strain; only the hand, the tab, a
>    piece of the string and of the bow.
> 6. **Held string** (a bow skill: the aimed shot comes faster; accent: lilac). An arrow held at full draw, perfectly
>    still, and in the air just in front of its head a single thistle seed with a **lilac** tuft hanging motionless: not a
>    breath moves.
> 7. **Deadeye** (a bow skill: every shot surer; accent: maple orange). An arrow pinning a falling **maple-orange**
>    autumn leaf to a tree trunk, right through the leaf's centre, the leaf's points curling, a second leaf still falling
>    past. It must **not** look like an arrow splitting another arrow.
> 8. **Arcing shot** (a bow skill: their arrows fly over people; accent: goldfinch yellow). A thin pale curved trail
>    rising from the lower left, over the tops of three iron helmets in a row, and coming down at the lower right, where
>    an arrow with bright **goldfinch-yellow** fletching drops steeply to its mark. The helmets are only their tops.
> 9. **Soft marks** (a bow skill: harder hits on the unarmored; accent: ochre). A wide barbed broadhead arrow sunk to its
>    fletching in a plain quilted jerkin of **ochre** linen hanging on a wall peg, the cloth puckered round the shaft. No
>    armour anywhere.
> 10. **Eagle eye** (a bow skill: farther, and the arrow rain spares friends; accent: lime green). A long arrow with
>    barred brown eagle-feather fletching flying away into a far distance, smaller and smaller, towards a tiny **lime
>    green** pennon on a far hill. It must **not** look like a bird.
> 11. **Crossbow drills** (a crossbow skill; accent: cobalt blue). A wooden board target nailed to a dark barn wall, a
>    **cobalt-blue** circle painted on it, one thick crossbow bolt in its centre, two older bolt holes close by.
> 12. **Steady crank** (a crossbow skill: less fatigue; accent: amber oil). A hand winding a crossbow's windlass, the
>    crank handle and the toothed iron gears, glossy **amber** oil shining on the teeth and one drop falling. Smooth, even
>    work.
> 13. **Near enough** (a crossbow skill: the point-blank shot from three paces; accent: sky blue). The nose of a crossbow
>    at the left, an enemy's shield edge at the right, and between them three boot prints in the mud, a pace apart, each
>    filled with **sky-blue** rainwater reflecting the sky.
> 14. **Rested stock** (a crossbow skill: every shot surer; accent: plum). A crossbow resting its stock on a folded
>    **plum-purple** cloak laid over the top of a low stone wall, steady as the stone, its bolt laid and the string drawn.
> 15. **Into the breastplate** (a crossbow skill: point blank through armor; accent: vermilion). A thick bolt punched
>    through a steel breastplate, the metal round the hole torn open in petals, a ripped **vermilion** surcoat over the
>    plate hanging in shreds around it.
> 16. **Heavy bolts** (a crossbow skill: bolts through armor; accent: violet). Three thick quarrels with square iron heads
>    lying side by side, their vanes of **violet**-dyed leather, and a fourth standing upright, driven head first deep
>    into a block of oak.

The command:

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --inset=12 --tolerance=-1 --size=48 res://art_source/gemini/skill_pictures/sheet_03.png res://assets/ui/skill_icons between_the_plates quick_stab knife_and_smoke bow_drills easy_draw held_string deadeye arcing_shot soft_marks eagle_eye crossbow_drills steady_crank near_enough rested_stock into_the_breastplate heavy_bolts

## Sheet 4: the last crossbow skill, the cleavers, the flails, the first polearm skill

<!-- paint: art_source/gemini/skill_pictures/sheet_04.png | attach: art_source/gemini/skill_icons/sheet_d.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/gemini/skill_pictures/sheet_01.png | prefix: Create an image, square 1:1, in exactly the same style as the attached sheets. | grid: 4x4 -->
> [the skill style above]
>
> The cleaver is a broad, heavy, single-edged chopping blade with a squared tip and a short horn grip; the flail is a
> short haft with a chain and a spiked iron ball; the polearm is a hooked cutting blade on a long pole. The 16 icons,
> left to right, top to bottom:
>
> 1. **Dug in** (a crossbow skill: surer shots for not moving; accent: terracotta). A shallow scrape dug in the ground,
>    its rim of fresh **terracotta** clay, a crossbow resting on the lip pointing out, a short spade stuck in the heap
>    beside it.
> 2. **Butcher's hand** (a cleaver skill; accent: raw meat pink). A thick, scarred butcher's hand bringing a cleaver down
>    on a joint of meat on a block, the bone cut exactly through at a scored line, the **raw pink** meat glistening.
> 3. **Swing from the shoulder** (a cleaver skill: less fatigue; accent: mustard). A broad shoulder in a padded jack of
>    **mustard** wool, and from it one smooth, easy curve of motion as a cleaver swings out from the shoulder, not the
>    wrist; only the shoulder, the arm and the arc.
> 4. **Find the meat** (a cleaver skill: Open the wound comes easier; accent: linen white). The squared corner of a
>    cleaver touching the side of a leather jerkin where its laces are loose, a gap of bright **white linen** shirt showing
>    between the lacing, exactly where the corner rests.
> 5. **Steady chopping** (a cleaver skill: every cleaver blow surer; accent: beetroot magenta). A row of beetroot on a
>    board, cut into slices exactly even, each the same thickness, the **magenta** juice spreading, the cleaver resting at
>    the end of the row. Rhythm and care.
> 6. **Let it run** (a cleaver skill: wounds bleed longer; accent: deep crimson). A thin rivulet of **deep crimson**
>    running the length of a cleaver's broad blade, gathering at its squared corner and dripping steadily into a wooden
>    bucket below, one drop in mid-air.
> 7. **Heavy spine** (a cleaver skill: harder chops; accent: ember orange). A cleaver seen from its back, its spine as
>    thick as a thumb, a blacksmith's hammer resting on it, and at one end the spine still glowing **ember orange** where a
>    new bar of iron was just forged on.
> 8. **The butcher's block** (a cleaver skill: more damage to the bleeding; accent: sea teal). A great scarred butcher's
>    block, a cleaver standing in it, and above it iron hooks on a beam; from one hook hangs a stiff, stained butcher's
>    apron dyed **sea teal**. Grim, quiet, waiting.
> 9. **Flail drills** (a flail skill; accent: wheat gold). A stuffed sack hanging from a barn beam on a threshing floor,
>    hit by a flail's spiked ball, chaff and **wheat-gold** grain bursting out in a cloud.
> 10. **Keep it moving** (a flail skill: less fatigue; accent: sky blue). A flail's ball swinging in a loose figure-eight
>    in front of the haft, a soft blur in two loops, and a short **sky-blue** ribbon on the haft tracing the same eight.
> 11. **Short chain** (a flail skill: Ring the helm comes faster; accent: verdigris). A flail's chain on an anvil, two
>    links just cut off and lying apart, a cold chisel beside them, the shortened chain bound at its swivel with
>    **verdigris-green** copper wire.
> 12. **Feel the swing** (a flail skill: every flail blow surer; accent: rose pink). A flail's chain pulled taut and dead
>    straight from haft to ball at the instant before the blow, and beside it a hanging plumb-bob on a **rose-pink** cord
>    making exactly the same line.
> 13. **Wrap the weapon** (a flail skill: the struck man's weapon is fouled; accent: violet). A flail's chain wrapped three
>    times round an enemy's sword blade and yanking it askew, the sword's grip wrapped in **violet** leather, its hand
>    losing hold.
> 14. **Iron head** (a flail skill: harder bashes; accent: indigo). A flail's spiked ball smashing a big earthen jar of
>    **indigo** dye to pieces, shards and a splash of deep blue flying outward.
> 15. **Never still** (a flail skill: always whirling; accent: amber sparks). The flail head mid-swing trailing one long,
>    unbroken looping path across the whole cell, loop after loop like a coiled spring, small **amber** sparks along the
>    trail. It must **not** look like a flat circle seen from above.
> 16. **Pole drills** (a polearm skill; accent: moss green). A polearm's hooked blade slicing through a bundle of **moss
>    green** reeds tied round a post, the cut reeds falling in a clean slant, the blade at the end of its stroke.

The command:

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --inset=12 --tolerance=-1 --size=48 res://art_source/gemini/skill_pictures/sheet_04.png res://assets/ui/skill_icons dug_in butchers_hand swing_from_the_shoulder find_the_meat steady_chopping let_it_run heavy_spine the_butchers_block flail_drills keep_it_moving short_chain feel_the_swing wrap_the_weapon iron_head never_still pole_drills

## Sheet 5: the polearms, the two-handed weapons, the first two of shield and steel

<!-- paint: art_source/gemini/skill_pictures/sheet_05.png | attach: art_source/gemini/skill_icons/sheet_d.jpeg; art_source/gemini/action_icons/sheet_e.jpeg; art_source/gemini/skill_pictures/sheet_01.png | prefix: Create an image, square 1:1, in exactly the same style as the attached sheets. | grid: 4x4 -->
> [the skill style above]
>
> The polearm is a hooked cutting blade on a long pole; the two-handed weapons are greatswords, great axes and mauls,
> held in both hands. The 16 icons, left to right, top to bottom:
>
> 1. **Hands apart** (a polearm skill: less fatigue; accent: ochre). Two hands holding a long pole far apart, each on a
>    grip of **ochre** leather, the long stretch of ash between them, the pole level and easy. Only hands and pole.
> 2. **Crook of the blade** (a polearm skill: Pull down comes surer; accent: saffron). A close-up of a polearm's hook, and
>    caught deep in its crook a coil of **saffron-yellow** rope pulled taut, the rope's fibres straining.
> 3. **Second rank** (a polearm skill: every polearm blow surer; accent: royal blue). The top edge of a round shield
>    painted **royal blue**, held by a front-rank man (only the shield's rim and his helmet's crown), and a polearm passing
>    over his shoulder from behind to strike beyond him.
> 4. **Off the horse** (a polearm skill: Pull down hurts more; accent: scarlet). A polearm's hook caught in a rider's iron
>    stirrup, the riding boot with its spur jerked out of it, and the fringe of a **scarlet** saddle-cloth above. No whole
>    horse, no rider's body.
> 5. **Weight of the head** (a polearm skill: harder strikes; accent: copper). The heavy glaive head lying on one pan of
>    iron merchant's scales, the pan slammed down, the other pan flung up with a pile of **copper** weights not enough to
>    balance it.
> 6. **Hedge and hook** (a polearm skill: whoever steps in is pulled down; accent: chalk white). A thin line of **chalk
>    white** drawn on the dark ground, and a boot just stepping over it, caught round the ankle by a polearm's hook coming
>    from the left. The line is the polearm's reach.
> 7. **Firm grip** (a two-handed skill; accent: teal). Two big hands wrapped one above the other round the long grip of a
>    greatsword, bound in fresh **teal** cord, knuckles pale with the grip, the crossguard above them.
> 8. **Hips, not arms** (a two-handed skill: less fatigue; accent: rust orange). A belted waist twisting, a **rust-orange**
>    sash knotted at the hip flying with the turn, and a greatsword's blade trailing from it in one long curved smear. The
>    power comes from the turn.
> 9. **Long swing** (a two-handed skill: the great blows land surer; accent: pale lime). A greatsword's long half-moon arc
>    sweeping through three tall stalks of **pale lime** grass, all three cut at once, their tops in the air.
> 10. **Sweeping blows** (a two-handed skill: harder blows; accent: fresh amber splinters). A great axe at the end of a
>    broad sweep scattering broken arrow shafts and a toppled helmet, a spray of fresh **amber** splinters in its wake.
> 11. **No second thoughts** (a two-handed skill: the great blows come round sooner; accent: gold). A **gold** coin spinning
>    in the air, not yet landed, and the greatsword already falling past it: the choice made before the coin decides.
> 12. **Room to swing** (a two-handed skill: the great blows push back; accent: violet). An enemy's boots sliding backward
>    through mud, leaving two long furrows, the hem of a **violet** cloak flying forward with the shove, a greatsword's flat
>    just past them.
> 13. **Crushing force** (a two-handed skill: blows cost the struck man time; accent: verdigris). A maul pressing down on an
>    enemy's raised spear shaft, bending it into a bow on the point of snapping, its bronze fittings gone **verdigris
>    green**.
> 14. **Two at a swing** (a two-handed skill: one blow, two enemies; accent: crimson horsehair). Two straw practice pells
>    side by side, both cut through by one stroke of a greatsword, their two tops flying, each topped with a tuft of
>    **crimson** horsehair.
> 15. **Over the rim** (a shield and steel skill: a surer blow over the shield; accent: moss green). A round shield painted
>    **moss green** held high, and a sword's point darting out over its rim, quick as a snake's head.
> 16. **Used to the weight** (a shield and steel skill: less fatigue with a shield; accent: sky blue). A heavy round shield
>    hanging from a thick, relaxed forearm by worn straps of **sky-blue** leather, the arm loose at the side, the shield's
>    weight hanging easy.

The command:

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_icon_sheet.gd -- --inset=12 --tolerance=-1 --size=48 res://art_source/gemini/skill_pictures/sheet_05.png res://assets/ui/skill_icons hands_apart crook_of_the_blade second_rank off_the_horse weight_of_the_head hedge_and_hook firm_grip hips_not_arms long_swing sweeping_blows no_second_thoughts room_to_swing crushing_force two_at_a_swing over_the_rim used_to_the_weight
