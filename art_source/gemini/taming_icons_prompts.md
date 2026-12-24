# Taming: 23 icons (step 43d)

**Painted, cut and in the game (2026-12-24).**

What the handlers know (`docs/pets.md`, *Taming*), the noose, what a tamed wolf and a tamed boar learn, and the catch-pole and cage among the company's kit. Three pictures. Until they are painted the skills borrow the beasts' emblem, the noose shows its name, and the kit a
pack frame. `icon_lessons.md` is in the style of `pets_icons_3_prompts.md`, which is used here as it is.

| Sheet | Cells, left to right, top to bottom |
|---|---|
| `sheet_f` (4x4) | `a_voice_they_know`, `whip_and_chain`, `raised_by_hand`, `sic` / `second_leash`, `reads_the_pack`, `mends_the_paw`, `dancing_bear` / `let_them_look`, `noose`, `handling` (the branch's emblem), `bite_and_gone` / `cuts_the_string`, `the_blind_side`, `one_of_the_pack`, `two_hunters` |
| `sheet_g` (3x2) | `a_longer_run`, `caked_in_mud`, `neck_like_an_oak` / `worse_when_hurt`, `under_the_rim`, `pet_tame_boar` (the branch's emblem) |
| `supply_icons/sheet_f` (1x1) | `catch_pole` |

Cut the first two with `tools/cut_icon_sheet.gd`, `--grid=4x4` and `--grid=3x2`, `--size=48 --bg=1c1c1c`, into `assets/ui/skill_icons/`; then take the names off `TO_PAINT` in `tests/progression_test.gd`, and the `"icon"` off the branches `handling` and `pet_tame_boar` in
`GameData.SKILL_BRANCHES`. The third as the supplies' (`supply_icons_prompts.md`), into `assets/ui/supply_icons/catch_pole.png`.

<!-- paint-style: taming style -->
> A sheet of skill icons for a grim, low-fantasy mercenary game, arranged as an exact grid of equal square cells separated by thin near-black lines (how many columns and rows is said below). Each cell is one small scene, centred, with a clear margin all round so nothing touches
> the cell's edge but what comes in from it, on a plain, flat, very dark charcoal background. **Painted** style, as in the first two attached sheets (never pixel art): bold, simple silhouettes that read at a very small size (48 pixels), a dark outline around each thing,
> detailed but restrained shading, a clear light side and shadow side, lit by warm firelight from the upper left. The base colours are weathered: worn iron, dark leather, dull brass, aged wood, bone and soot; on top of that **each icon has one strong, saturated accent colour
> of its own**, named in its cell. Grim, weathered, true to life. No text, no letters, no numbers, no frames or borders inside the cells, no magical glow, no drawn lines for sound, speed or pain.
>
> **People:** an arm or a leg comes in from the cell's edge, where its body is; a body is either whole, head and all, or cut off by the cell's own edge. A face is dim under a nasal bar or a hood, with the nose, the cheek and the teeth showing, never a flat black hole; or
> we see the person from behind. **Ground:** a small patch of bare earth in the middle of the dark background, never reaching the cell's edges. **Bites:** what is bitten lies crosswise **inside** the wide-open jaws, as far back as the corner of the mouth, the upper teeth over
> it and the lower under it: never a nose beside it. **The limb is one unbroken piece**: it comes in from the cell's edge, goes through the mouth and comes out on the other side in the same straight line. **A plain medieval world:** nothing in it is machine-made or modern.
>
> The first two attached sheets are the **style** alone: copy nothing from them. The others show **what an animal looks like**: paint it in the style of the first two, larger and in full detail, never as pixels.

## 1. The handlers' and the wolf's (`sheet_f`)

<!-- paint: art_source/gemini/pets_icons/sheet_f.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/pets_icons/sheet_c.jpeg | prefix: Create a large, high-resolution image, square 1:1, 4 columns and 4 rows, painted in exactly the same style as the first two attached sheets. | grid: 4x4 | note: what the handlers know, the noose, and what a tamed wolf learns. Cell 10: the noose must be round the neck, the pole one straight piece -->

> [the taming style above]
>
> 4 columns, 4 rows. **The wolf** of the cells that name it is always the same one, and it is no dog: gaunt and high-shouldered, narrow-chested, long thin legs with big feet, a hanging straight tail, a broad skull with a slanting pale yellow eye, winter fur of **ash grey and dirty white** with a black
> line down the spine, a bare ring worn into the fur of its neck by a collar, and a long pink scar over the ribs. It is painted differently in each cell.
>
> The 16 icons, left to right, top to bottom:
>
> 1. **A voice they know** (loosing and calling cost next to nothing; accent: copper red). Very close, in profile, facing right and cut off by the left edge: the lower half of an old woman's face, weathered and hairy-chinned, under the edge of a **copper-red** hood, her lips pursed for a word so low that nobody else will hear it; and an inch from
>    them, filling the right half of the cell, a huge rough brindled ear, turned inside out toward her mouth, every hair in it standing. Nothing of the dog but the ear and the corner of one closed eye.
> 2. **Whip and chain** (a half-wild beast never forgets itself; accent: rust orange). Seen from the side: a fist in a stitched leather gauntlet comes in from the right edge and holds a short **rust-orange** iron chain, wound twice round the wrist, stretched level and tight as a bar across the cell; at its left end the wolf, reared on its hind legs
>    against a broad iron collar, jaws open toward us, forepaws in the air, and it cannot come one inch nearer. A coiled whip hangs unused from the wrist.
> 3. **Raised by hand** (they learn faster; accent: milk white). Seen from above: two big, scarred, dirty hands held together like a bowl, cut off by the lower edge at the wrists; in them, asleep on its back, a blind round-bellied whelp no longer than the palms are wide, one drop of **white** milk on its chin and a twist of milk-soaked rag still in the
>    corner of its mouth. A scar of teeth, long healed, goes across one thumb.
> 4. **Sic!** (they point, and the animal goes for him; accent: poison green sleeve). From low behind a dog's shoulder: in the foreground, dark and big, only the back of a dog's head, both ears pricked forward, cut off by the lower edge; over it an arm in a **poison-green** sleeve comes in from the left edge, level, the finger stretched out; and small,
>    in the distance where the finger points, a man with a round shield, whole, in an iron face-plate, who has just understood.
> 5. **Second leash** (leads two; accent: one leash bright turquoise). Seen from the front: a pair of legs in patched breeches planted wide, cut off by the top edge at the belt, two fists at the belt; from the one fist a brown leash, from the other a **turquoise** one, both drawn tight and crossed in front of the knees, because the stocky yellow dog at the
>    left and the lean black one at the right have each decided on the other's side. The person leans back on the heels.
> 6. **Reads the pack** (sees whom each beast means to attack; accent: amber). A trodden patch of snow seen from straight above: the prints of four wolves come in from the four corners, each its own size and stride, and all of them bend toward the middle, where there is the single print of one hobnailed boot; beside it lies, forgotten, one lump of **amber**
>    resin on a thong. A gloved finger, from the lower edge, is held just over the deepest of the paw prints.
> 7. **Mends the paw** (10 Health to a hurt animal; accent: moss green salve). Close, from the side: a dog's great foreleg, come in from the left edge, lies across a knee in brown wool; one hand holds it still under the wrist, the fingers of the other are winding a clean strip of linen round the foot, **green** salve thick under the cloth and on the
>    fingertips; four of five claws show. Behind, dim, the dog's chin rests on the knee.
> 8. **Dancing bear** (coin wherever they go; accent: marigold yellow). Whole and from the front: a huge, old, moth-eaten **brown bear** stands upright on its hind legs on a cobble, a **marigold-yellow** paper ruff round its neck, an iron ring in its nose with the chain hanging slack, one forepaw lifted as delicately as a lady's hand; at its feet, upside
>    down, a greasy felt hat with seven dull coins in it. Its small eyes are patient and quite elsewhere.
> 9. **Let them look** (the enemy lose their nerve at the sight; accent: blood orange of a torch). From behind three spearmen, cut off by the lower edge at the waist, all in kettle helmets, and all three leaning back, the middle one already turning round, showing us half a dim face with the mouth open; over their helmets, in front of them, taller than any,
>    in the light of one **blood-orange** torch, the wolf stands on a boulder with its head low between its shoulders, and does nothing at all.
> 10. **Noose** (catches a beast alive; accent: straw-gold rope). Seen from the side: a long straight ash pole comes in from the left edge, held by two gloved fists, one behind the other; from its end a noose of **straw-gold** rope has closed round the neck of a grey wolf at the right, sunk deep in the fur; the wolf braces all four legs against it, head
>    twisted, one forepaw hooked over the pole. Pole and rope are one line; the noose is round the neck and nothing else.
> 11. **Handling**, the emblem of the branch (accent: oxblood leather). No scene: a heavy gauntlet of **oxblood** leather, seen from its back, upright, fingers up, chewed and torn at the edge of the palm by many teeth, and from its closed hand two short leash ends hanging down, each with its brass snap. Bold and symmetrical.
> 12. **Bite and gone** (snaps and is out of reach sooner; accent: torn scarlet cloth). From the side: the wolf seen from behind and the side, already leaping away to the left, all four feet off the ground, head turned back over its shoulder, a strip of **scarlet** cloth in its teeth; at the right edge a man's leg, cut off by the edge, the breeches torn open over
>    the calf, and the point of a sword stuck in the ground where the wolf was.
> 13. **Cuts the string** (lames more surely; accent: deep crimson). Close: the back of a bare calf and heel in a low shoe, coming in from the top edge; the wolf's narrow head, from the right, has the thick tendon above the heel crosswise far back in its jaws, where the side teeth meet like shears; two thin **crimson** lines run down into the shoe. The foot
>    has already begun to fold.
> 14. **The blind side** (surer after it has circled; accent: pale lemon moonlight). Seen from above: a knight in a closed helm, whole, small in the middle, his shield and sword held out toward the lower edge, where there is nobody; round him in the frost, a ring of prints three quarters closed; and where the ring ends, at his back, the wolf, flat to the
>    ground, only its spine and one ear edged with **pale lemon** light.
> 15. **One of the pack** (surer beside its handler; accent: ochre war-paint). Two profiles side by side, both facing right, cut off by the lower edge at the shoulders: the wolf's, and close against it, cheek to cheek, a man's, with a broken nose and a grey wolf-skin over his head whose muzzle hangs above his brow; across both, the beast's and the man's, at the same
>    height, run the same three finger-strokes of **ochre**.
> 16. **Two hunters** (it bites, and its handler strikes with it; accent: cobalt blue). From the side, one moment: in the middle a big man in a scale coat and an iron face-plate, whole, arms flung out; from the left, low, the wolf has the edge of his thigh crosswise in its jaws; from the right a woman in a **cobalt-blue** gambeson and nasal helm, whole, drives
>    a spear over his shield. The two attack along one line and he is the knot in it.

## 2. The boar's (`sheet_g`)

<!-- paint: art_source/gemini/pets_icons/sheet_g.png | attach: art_source/gemini/skill_pictures/sheet_17.jpeg; art_source/gemini/pets_icons/sheet_c.jpeg | prefix: Create a large, high-resolution image, landscape 3:2, 3 columns and 2 rows, painted in exactly the same style as the first two attached sheets. | grid: 3x2 | note: what a tamed boar learns, and its emblem -->

> [the taming style above]
>
> 3 columns, 2 rows. **The boar** is the same one in every cell, and it is no farm pig: a **wedge**, low and long, all its weight in front, the shoulder higher than the hips, short thin legs, a long straight snout; coarse earth-brown bristles, longer along the spine in a stiff crest, black mud on the legs and the
> belly, two short white tusks curving up. What tells it from any wild one: a frayed collar of plaited red rope, and a cowbell without a clapper on it. It is painted differently in each cell.
>
> The 6 icons, left to right, top to bottom:
>
> 1. **A longer run** (its charge reaches farther; accent: grass green clods). Seen from a little above and from the front left: the boar comes down the diagonal of the cell from the far upper right corner toward us, head down, crest up; behind it, all the way back and growing smaller, a dead-straight furrow torn through turf, and **bright green** clods hanging
>    in the air to both sides of it. The furrow is the picture: it is far too long.
> 2. **Caked in mud** (armor; accent: glazed wet clay, yellow-brown shining like lacquer). From the side, standing: the boar plated from neck to tail in thick, cracked, overlapping slabs of dried **yellow-brown** clay like a coat of plates, twigs and a snail shell baked into it; an arrow stands in the clay of its flank, stuck no deeper than its head, and another
>    lies broken under it. It is scratching its chin on a stump.
> 3. **Neck like an oak** (tosses more surely; accent: bright bronze). From the side: the boar, forelegs braced, head flung up and round, its neck swollen as wide as its body, and over its back, upside down in the air, whole, a man in **bronze** scale and an iron face-plate, both boots toward the sky, his spear in two pieces. The boar is not even looking at him.
> 4. **Worse when hurt** (its blow after a wound; accent: raging vermilion). The boar's head from the front, filling the cell, low, straight at us: a broken arrow shaft stands in its cheek, the crest is up like a saw behind the ears, froth hangs in ropes from the tusks, and both small eyes, lit from the side, have gone **vermilion** round the black. This is
>    the last thing somebody saw.
> 5. **Under the rim** (its tusks go in beneath the shield; accent: royal purple shield). From the side, close: a great round shield painted **royal purple**, its iron rim, seen edge-on in the middle; behind it, at the right, a warrior in a kettle helm, whole down to the knees where the edge cuts him off, bends over it to see what is happening; and below, the boar's
>    whole long snout has gone in under the rim, both tusks hooked behind the wood, lifting: the shield is tilting back against its owner's own chin.
> 6. **The boar**, the emblem of the branch (accent: red rope). No scene: the boar's head in profile, facing left, upright and heraldic, crest standing, tusks white, the plaited **red** collar with its dumb bell at the neck, where the picture ends in a clean, ragged-edged cut of fur. Bold, one silhouette.

## 3. The catch-pole and cage

<!-- paint: art_source/gemini/supply_icons/sheet_f.png | attach: art_source/gemini/supply_icons/sheet_c.jpeg | prefix: Create a large, high-resolution image, square 1:1, one single icon, in exactly the same painted style as the attached sheet. | note: one icon for the company's kit: the pole and the empty cage on wheels -->

> One single icon for a grim, low-fantasy mercenary game, to stand among the attached ones: the same painted style, the same light from the upper left, the same size of the thing in its frame, the same plain, flat, very dark charcoal background with a small dark patch of ground under it. Bold, simple silhouette that
> reads at 40 pixels, a dark outline round everything, detailed but restrained shading, a clear margin all round. No people, no animals, no text, no numbers, no frame.
>
> **An iron cage on two wooden wheels, and the pole that fills it** (colour: old red lead paint on the wheels). Three-quarter view from the front left: a low, strong, oblong cage as long as a man and as high as his belt, of flat black iron bars riveted crosswise, some of them bent outward from the inside, a few with pale tooth
> marks in the rust; it stands on two solid plank wheels painted **red** long ago, with a shaft for a mule lowered to the ground in front. The door at the end is open and hangs a little crooked, and the inside is quite empty but for flattened straw and one gnawed bone. Laid along the top, lashed with rope and longer than the
> whole cage, a straight ash pole, and from its end hangs an open noose of thick rope, plain to see against the dark. It must not look like: a birdcage, a prison wagon with people, a circus wagon with paint and gilding, a trap with teeth.
