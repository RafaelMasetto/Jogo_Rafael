# The peoples' bodies at their right sizes: Gemini prompts (the pilot: the goblin man and the orc man)

The owner, 2026-12-20: "Dwarves and Goblins WAY TOO BIG AND THICK, and Orcs, who are supposed to be the Big and Thick
dudes, are... so thin and weak looking". PixelLab drew every people to fill the same canvas and the battle shows them all
at one scale, so every body is about 42 to 47 art pixels tall: the dwarf a human-height man made wide, the goblin man the
bulkiest walking body of all (968 body pixels to the human man's 660), the orcs no bigger than humans (the orc woman 583,
the human woman 579).

**The sizes to reach** (art pixels, feet to crown; the human stays as he is): human 46, elf 47, **dwarf about 36** (as
broad as now), **goblin about 33** (wiry, not bulky), **orc about 54** (half again a human's bulk). Gemini cannot count
pixels: the cut shrinks each body to its height, so the prompts carry the **proportions** (a goblin's big head on a spindly
body, an orc's small head on a massive one) and the cut gives the size.

**The pilot**, as `CLAUDE.md` asks for a new people's body: the goblin man and the orc man, the two ends, each as one sheet
of its basics, the moves PixelLab gave every set: **row 1 the idle** (6 frames), **rows 2 and 3 the walk** (12 frames, a
full stride), **row 4 the hit** (6 frames, struck and back). Once in, Claude cuts each (a tool to write then: the cells cut
from the white, shrunk so the first idle frame stands at its height, set on the canvas by the feet) and shows the new body
beside the human and the old one, standing and moving. If they hold: the women and the dwarves the same way, then each
people's own clothes and hair painted over its new mannequin (the gear's way), and the gear already painted caught up on
one sheet of the three peoples per piece. The gear painting can go on meanwhile: whatever is painted on the old bodies is
caught up the same way.

Attach first the people as they are now (bare, then dressed: take the face, the skin, the ears from it, not the body),
then the human man (this game's own pixel art, and the scale to measure against).

<!-- paint-style: body sheet -->

> A sprite sheet of pixel-art animation frames for a 2D tactical game, on a flat pure white background (#FFFFFF) and
> nothing else: exactly 6 columns and 4 rows of equal cells, one frame in each cell, the figure the same size in every cell,
> filling about four fifths of the cell's height, its feet on the same ground line in every cell of a row. Crisp pixel art
> exactly like the attached pictures, which are this game's own: big square pixels, a dark outline, a few flat shades with
> hard edges, the light from the upper left. In every frame the figure is seen as in the attached pictures: a
> three-quarter view from slightly above, the body turned towards the lower right; it never turns around, its chest and
> belly always face the viewer. Which hand is which: it faces the viewer, so its RIGHT hand is the one on the LEFT side of
> the picture. It wears only plain dark grey cloth briefs, and nothing else: no clothes, no belt, no hair, no jewellery,
> nothing in its hands (its clothes, hair and weapons are drawn on separately and must fit over this bare body). The arms
> hang a little apart from the body, so the outline reads.
>
> Row 1: standing still, alive, a loop (frame 6 leads back into frame 1): breathing, the chest and shoulders rising and
> falling, a slight shift of the weight, the hands loose; the feet a stride apart, the left foot a little forward.
> Rows 2 and 3: walking toward the lower right, in place (the figure does not move across its cell), twelve frames read
> like a book, a loop (frame 12 leads back into frame 1): frames 1 to 6 the left foot steps forward while the right arm
> swings forward, frames 7 to 12 the right foot steps forward while the left arm swings forward; the body rises a little
> as each foot passes under it. Row 4: struck by a blow from the lower right: frame 1 standing as in row 1; frame 2 the
> blow lands, the head snaps back and the shoulders jerk; frame 3 recoiling, leaning back, the arms flung up a little;
> frame 4 a half step back, staggering; frame 5 recovering, leaning forward again; frame 6 standing as in frame 1.
>
> The motion is smooth and even, like the frames of a film: each frame moves only a little further than the one before
> it, never a jump. The body is exactly the same in every frame: the same size, the same proportions, the same face. No
> motion lines, no shadow on the ground, no effects, no text, no numbers, no grid lines: only the figure.

## 1. The goblin man

<!-- paint: art_source/gemini/bodies/goblin_male_basics.png | attach: art_source/gemini/bodies/refs/goblin_male_now.png; art_source/gemini/bodies/refs/human_male.png | prefix: Create an image, 16:9. | note: pilot: the goblin man, small and wiry -->

> [the body sheet above]
>
> The figure is **a goblin man, small and wiry**: he would stand only as high as the chest of the human man in the second
> attached picture. Take from the first attached picture **only his face, his skin and his ears**: the mossy green skin,
> darker in the creases; the long pointed ears sticking out sideways and drooping a little at the tips; the small mean
> yellow eyes under a heavy brow; the long hooked nose, orange-brown at its tip; the wide mouth with two small tusks
> poking up from the lower jaw. **Not his body**: that one is far too big and thick. Redraw the body **lean and spindly**:
> **a big head for his size**, about a quarter of his height; **narrow, sloping shoulders**; a **thin chest with the ribs
> showing** and a **small round pot belly** below them; **long thin arms** that hang almost to his knees, with **big knobbly
> hands** and long fingers; **short, bowed, skinny legs** with knobbly knees; **big flat bare feet** with long toes. He stands
> **hunched forward**, his head pushed out in front of his shoulders, his knees bent, ready to dart away. Bald. When he walks
> he scurries, quick and furtive, his long arms swinging low; when struck he cringes. He must not look fat, broad,
> muscular, stocky or heavy, nor like a child, an imp with wings, a gremlin or a cartoon: a small, thin, nasty goblin.

## 2. The orc man

**First try** (`bodies/orc_male_basics.jpeg`, 2026-12-21): big and heavy, but **a stone troll, not an orc** (the owner asked
for a repaint): no tusks to be seen, the face a smear with a few yellow dots, the "small head, a seventh of his height"
sunk down between the shoulders so it barely shows, the idle row six copies of one frame, a foot loose from its leg in
several frames. **The second try** below keeps the bulk and puts the face first: a head a sixth of his height, pushed
forward on the thick neck, its brow, eyes, nose, jaw and two big tusks drawn clearly; the idle breathing; the goblin's
sheet attached for the layout, as it came right.

<!-- paint: art_source/gemini/bodies/orc_male_basics_b.png | attach: art_source/gemini/bodies/refs/orc_male_now.png; art_source/gemini/bodies/refs/human_male.png; art_source/gemini/bodies/goblin_male_basics.jpeg | prefix: Create an image, 16:9. | note: the orc man again: an orc's face and tusks, not a troll -->

> [the body sheet above]
>
> The third attached picture is another people's sheet painted for this game: take from it only **the layout** (6 by 4
> cells, what each row does, how big a figure stands in its cell) and the pixel art; **not the goblin**.
>
> The figure is **an orc man, huge and heavy**: he would stand **a head taller** than the human man in the second attached
> picture and **twice as broad**. **His face comes first and must read clearly at this size**, exactly as in the first
> attached picture: the **grey-green skin with a cold blue cast**; a **heavy, jutting brow ridge** in one dark band over
> **small deep-set eyes that glint red**; a **broad, flat, squashed nose**; a **huge underslung jaw** pushed forward past
> the upper face; and **two big yellowed tusks**, each as long as his nose, jutting **straight up** from the lower jaw past
> the upper lip on either side of the mouth, **pale against the dark skin so they show in every frame**. His **head is
> about a sixth of his height**, carried **forward and up on the neck, never sunk down between the shoulders**: the whole
> face, brow to chin, is above the line of the shoulders, the ears small and pointed at its sides. Bald.
> Redraw the body **massive and powerful** (not the first picture's, which is too thin and stooped): **enormous rounded
> shoulders**; a **neck as thick as his head**, rising from the shoulders, not swallowing the head; a **deep barrel chest**
> and a **heavy hard gut**; **arms as thick as a man's legs**, the forearms heavier than the upper arms, ending in **huge
> fists**; **thick, solid legs** planted wide, each foot joined to its leg, **big flat feet** with blunt toes. **Old pale
> scars** across his chest and one shoulder. He stands **upright and square**, chest out, chin up, weight forward,
> menacing. Standing still, **he breathes**: in each of the six frames the chest and shoulders rise or fall a little and
> the fists flex, so **no two frames of row 1 are alike**. When he walks he stomps, his shoulders rolling; when struck he
> barely rocks back, a grunt with the tusks bared, then leans in again.
> He must not look like a troll, a stone golem, an ogre, an ape, a hulk-like green giant or a bodybuilder posing, and his
> face must never be a blank lump with dots for eyes: a big, brutal, battle-scarred **orc**, his tusks and his scowl the
> first thing anyone sees.

**Second try** (`bodies/orc_male_basics_b.jpeg`, 2026-12-21): better. The bulk holds, the idle breathes, and **the hit row
(frames 2 to 5) is an orc at last**: the jaw thrown open, the tusks and teeth bared, a red eye under the brow. But in the
idle and most of the walk the face is still a lump with two yellow dots for tusks, the head still low between the
shoulders, and the sheet came at half the first's size (1344x756), so each art pixel is a smudge. **The third try** (the
owner asked for it) attaches the second try for the body and points at its hit frames for the face, makes the head a
fifth of his height and lifts it, and spells out the face pixel by pixel, the way the small figures of this game are
drawn: at this size a face is a handful of pixels, so each must be named.

<!-- paint: art_source/gemini/bodies/orc_male_basics_c.png | attach: art_source/gemini/bodies/orc_male_basics_b.jpeg; art_source/gemini/bodies/refs/orc_male_now.png; art_source/gemini/bodies/refs/human_male.png | prefix: Create a large, high-resolution image, 16:9. | note: the orc man, third try: his face in every frame -->

> [the body sheet above]
>
> The first attached picture is the last try at this very sheet: **keep its layout, its body, its bulk, its colours and its
> moves exactly** (the six idle frames, the twelve-frame stomp, the six-frame hit), and change only what is said here. Its
> hit row, frames 2 to 5, has the face this orc must have **in every one of the 24 frames**: the heavy brow, the red eye,
> the open jaw with the tusks. The second attached picture is his face and skin as the game has them now; the third is the
> human man, for the scale (the orc stands a head taller than him and twice as broad).
>
> **The head**: bigger than in the first attached sheet, **about a fifth of his height**, and **raised**: the whole face,
> from the top of the brow to the bottom of the chin, sits **above the line of the shoulders**, pushed forward on the thick
> neck like a bull's, never sunk between the shoulders. The face is turned three-quarters toward the viewer, as the body
> is, so both eyes and both tusks show.
>
> **The face, drawn in clear pixels** (it must read at a glance even when the picture is shrunk to the size of a thumb):
> a **brow ridge** as one thick band of the darkest green-grey right across the face, overhanging; under it **two eyes, each
> a single bright red pixel with a dark pixel beside it**, deep in the shadow of the brow; a **broad flat nose**, a lighter
> grey-green blob with two dark nostril pixels; a **wide mouth**, one dark line across the lower face, slightly open in a
> sneer even at rest; and **two tusks, each two pixels wide and three to four pixels tall, pale bone-yellow with a dark
> outline**, rising from the corners of the lower jaw past the upper lip, one on each side of the mouth, the brightest
> things on his head. A **jutting underjaw**, squarer and wider than the brow. **Small pointed ears** at the sides of the
> head, a little lower than the eyes. Bald, the top of the skull lit pale where the light from the upper left falls on it.
> The same face, the same size, in the same place on the head, in every frame: only the mouth opens wider in the hit.
>
> **The body as in the first attached sheet**: enormous rounded shoulders, a deep barrel chest and a heavy hard gut, arms
> as thick as a man's legs ending in huge fists, thick legs planted wide, each foot joined to its leg; the grey-green skin
> with a cold blue cast, darker in the hollows of the muscles; old pale scars across the chest and one shoulder; plain dark
> grey cloth briefs. **Standing still he breathes** (no two idle frames alike: the chest rising and falling, the fists
> flexing); **walking he stomps**, the shoulders rolling, the head steady and forward; **struck** he barely rocks back,
> the jaw thrown open on the tusks, then leans in again.
>
> Draw the figure big: it fills **four fifths of its cell's height**, the art pixels crisp, square and clearly separate,
> never smudged. He must not look like a troll, a stone golem, an ogre, an ape or a hulk-like giant, and his face must
> never be a blank lump with two dots: a big, brutal, battle-scarred orc whose **tusks and scowl show in every frame**.

**Third try** (`bodies/orc_male_basics_c.jpeg`, 2026-12-21): **it holds**. The red eyes, the dark brow and the pale tusks show
in every one of the 24 frames, the head sits above the shoulders, the hit roars with the jaw open, and the sheet came at full
size (2688x1512). Kept for the pilot's cut.

The first try's prompt, kept as it was:

<!-- (painted: art_source/gemini/bodies/orc_male_basics.jpeg) -->

> [the body sheet above]
>
> The figure is **an orc man, huge and heavy**: he would stand **a head taller** than the human man in the second attached
> picture and **twice as broad**. Take from the first attached picture **only his face and his skin**: the grey-green skin
> with a cold blue cast, darker in the hollows of the muscles; the heavy brow over small deep-set eyes; the broad flat
> nose; the jutting underjaw. **Not his body**: that one is too thin, too short and too stooped, like an ape. Redraw the
> body **massive and powerful**: **enormous rounded shoulders** that rise almost to his ears; a **neck as thick as his
> head**; a **small head for his size**, about a seventh of his height; a **deep barrel chest** and a **heavy hard gut**;
> **arms as thick as a man's legs**, the forearms heavier than the upper arms, ending in **huge fists**; **thick, solid legs**
> planted wide; big flat feet. **Two big yellowed tusks** jut up from his lower jaw past his upper lip. **Old pale scars**
> across his chest and one shoulder. Bald. He stands **upright and square**, chest out, chin down, weight forward, menacing,
> not stooped. When he walks he stomps, his shoulders rolling; when struck he barely rocks back, a grunt, then leans in
> again. He must not look like an ape, a troll, an ogre, a hulk-like green giant or a bodybuilder posing: a big, brutal,
> battle-scarred orc, heavy in every part.
