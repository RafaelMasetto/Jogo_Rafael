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

## The women and the dwarves (written 2026-12-21)

The pilot held (the goblin man and the orc man, cut by `tools/cut_body_sheet.gd`), so the other bodies that are the wrong
size follow, the same way: **the dwarf man** (now 42 tall and 872 body pixels; to reach **about 36**, as broad as now),
**the dwarf woman** (44 and 844; **about 35**), **the goblin woman** (46 and 734, bigger than the human woman; **about
32**, wiry as her man) and **the orc woman** (46 and 583, no bigger than the human woman's 579; **about 51**, a head taller
than the human woman and far heavier). The human and elf men and women stay as they are.

Each attaches its people **now** (bare, then dressed: its face, skin and ears, not its body), the human man or woman (the
scale), and a kept sheet for the layout: the goblin and orc women **their own men's sheets** (the same people, so the same
face and skin; but **a woman's body**, the prompt says how it differs), the dwarf man the goblin man's sheet (for the layout
only: nothing like a dwarf's body, so nothing to copy), the dwarf woman the dwarf man's sheet once it is in. Cut each with
`tools/cut_body_sheet.gd`:

    tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/cut_body_sheet.gd -- art_source/gemini/bodies/dwarf_male_basics.jpeg dwarf_male 36
    (dwarf_female 35, goblin_female 32, orc_female 51)

**The women's underclothes.** The women's mannequins wear a plain grey band over the chest and plain grey briefs. Their
prompts call these **plain, modest underclothes of dark grey linen** and say what they are for (the base under armour
painted on separately); never "bare" or "nothing else" on a woman's body: Gemini refused a helmet painted over the women's
mannequins once (2026-12-21) and such words are the likeliest trigger.

<!-- paint-style: body sheet, woman -->

> A sprite sheet of pixel-art animation frames for a 2D tactical game, on a flat pure white background (#FFFFFF) and
> nothing else: exactly 6 columns and 4 rows of equal cells, one frame in each cell, the figure the same size in every cell,
> filling about four fifths of the cell's height, its feet on the same ground line in every cell of a row. Crisp pixel art
> exactly like the attached pictures, which are this game's own: big square pixels, a dark outline, a few flat shades with
> hard edges, the light from the upper left. In every frame the figure is seen as in the attached pictures: a
> three-quarter view from slightly above, the body turned towards the lower right; it never turns around, its front always
> faces the viewer. Which hand is which: it faces the viewer, so its RIGHT hand is the one on the LEFT side of the picture.
> She is a fighter's **base figure, the body her armour and clothes are painted over later**, so she is dressed only in
> **plain, modest underclothes of dark grey linen**: a **wide band of grey cloth wrapped round her chest** from the armpits
> to below the bust, and **plain grey shorts**; no other clothes, no belt, no jewellery, no hair (her hair is drawn on
> separately), nothing in her hands. The arms hang a little apart from the body, so the outline reads.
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

## 3. The dwarf man

<!-- paint: art_source/gemini/bodies/dwarf_male_basics.png | attach: art_source/gemini/bodies/refs/dwarf_male_now.png; art_source/gemini/bodies/refs/human_male.png; art_source/gemini/bodies/goblin_male_basics.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the dwarf man: short and as broad as now -->

> [the body sheet above]
>
> The third attached picture is another people's sheet painted for this game: take from it only **the layout** (6 by 4
> cells, what each row does, how big a figure stands in its cell) and the pixel art; **not the goblin**, nothing of its
> body or face.
>
> The figure is **a dwarf man, short and immensely solid**: he would stand only **to the shoulder of the human man** in the
> second attached picture, but **as broad as him or broader**, built like a stone doorpost. Take from the first attached
> picture **his face, his skin and his bald head**: the ruddy pink skin, the heavy brow over small deep-set eyes, the
> big broad nose, the jutting jaw, the small ears. Bald, and **beardless here**: his great beard is drawn on separately, so
> his chin and jaw show. **Not the first picture's proportions**: there he is a man's height made wide. Redraw him
> **short in the legs and long in the body**: his head about a **fifth of his height**, set on **a neck so thick it is
> hardly there**; **shoulders as wide as a door's lintel**, round and heavy with muscle; a **deep barrel chest** and a
> **solid, rounded belly**, hard, not soft; **arms as long and thick as his legs**, the forearms like hams, the hands broad,
> square and calloused, big for his size; **short, thick, slightly bowed legs**, as long as a third of his height, ending in
> **broad flat feet**. His weight sits low: he looks impossible to push over. He stands **planted and square**, feet wide,
> chin up. When he walks he **marches**, short heavy strides, arms swinging stiffly, the body hardly rising; when struck he
> rocks on his heels like a barrel and comes straight back.
> He must not look like: the first picture's tall, wide man; a fat man (his bulk is muscle and bone); a child or a gnome
> with a pointed hat; a hobbit (no big hairy feet, no soft round face); the goblin of the third picture; a bodybuilder
> posing. A short, broad, hard dwarf, his strength in his shoulders and his stance.

## 4. The dwarf woman

<!-- paint: art_source/gemini/bodies/dwarf_female_basics.png | attach: art_source/gemini/bodies/refs/dwarf_female_now.png; art_source/gemini/bodies/refs/human_female.png; art_source/gemini/bodies/dwarf_male_basics.png | prefix: Create a large, high-resolution image, 16:9. | note: the dwarf woman: short and sturdy, after the dwarf man -->

> [the body sheet, woman above]
>
> The third attached picture is this game's dwarf man, painted just before her: **her sheet has the same layout, the same
> pixel art and the same scale of people**, and she is plainly of his folk; but **she is a woman**, as described here.
>
> The figure is **a dwarf woman, short and sturdy**: she would stand **to the shoulder of the human woman** in the second
> attached picture, a little shorter than the dwarf man, and **broad**, though less massive than him. Take from the first
> attached picture **her face and her skin**: the warm rosy skin, the round face with high, full cheeks, the strong small
> nose, the steady eyes under straight brows, the small ears; her head is drawn **without hair** here (her braids are drawn
> on separately), round and smooth. **Not the first picture's proportions**: there she is nearly a woman's full height.
> Redraw her **short in the legs and long in the body**: her head about a **fifth of her height** on a short, strong neck;
> **broad, square shoulders**; a **strong, thick waist** and wide hips; **sturdy arms**, round with muscle, the hands
> broad and capable; **short, solid legs**, about a third of her height, ending in broad flat feet. She stands **square and
> steady**, feet apart, chin up, hands loose at her sides. When she walks she **strides**, brisk and short, arms swinging;
> when struck she plants her feet, sways back and comes straight back.
> She must not look like: the first picture's tall woman; a child, a girl or a doll; a fat woman (her bulk is strength); the
> dwarf man with a woman's face (she is narrower in the shoulders and wider in the hips than he); a gnome or a hobbit. A
> short, broad, strong dwarf woman.

## 5. The goblin woman

<!-- paint: art_source/gemini/bodies/goblin_female_basics.png | attach: art_source/gemini/bodies/refs/goblin_female_now.png; art_source/gemini/bodies/refs/human_female.png; art_source/gemini/bodies/goblin_male_basics.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the goblin woman: small and wiry, after the goblin man -->

> [the body sheet, woman above]
>
> The third attached picture is this game's goblin man, painted for these sheets: **her sheet has the same layout, the same
> pixel art, the same mossy green skin and the same small, wiry build of his folk**; but **she is a woman**, as described
> here.
>
> The figure is **a goblin woman, small and wiry**: she would stand only **as high as the chest of the human woman** in the
> second attached picture, about as tall as the goblin man. Take from the first attached picture **her face, her skin and
> her ears**: the mossy green skin, darker in the creases; the **long pointed ears** sticking out sideways and drooping a
> little at the tips; the sly, narrow yellow eyes; the **small sharp nose** (smaller than the man's hooked one); the wide
> mouth with one small tusk showing at a corner when she grins. Her head is drawn **without hair** here (it is drawn on
> separately). **Not the first picture's body**: there she is as tall as a human woman. Redraw her **lean and spindly**:
> **a big head for her size**, about a quarter of her height; **narrow, sloping shoulders**; a **thin, flat body**, the ribs
> faintly showing above the chest band, a narrow waist; **long thin arms** reaching past her hips, with **knobbly hands
> and long fingers**; **thin, slightly bowed legs**, knobbly at the knee; **big flat bare feet** with long toes. She
> stands **hunched forward a little**, head pushed out, weight on her toes, quick and wary. When she walks she
> **slinks**, light and quick, her long arms swinging; when struck she flinches and ducks, then darts back.
> She must not look like: the first picture's tall body; the goblin man (her shoulders narrower, her face finer); a child, a
> fairy, a pixie or an elf; a cartoon; anything pretty and harmless. A small, thin, sharp-eyed goblin woman.

## 6. The orc woman

<!-- paint: art_source/gemini/bodies/orc_female_basics.png | attach: art_source/gemini/bodies/refs/orc_female_now.png; art_source/gemini/bodies/refs/human_female.png; art_source/gemini/bodies/orc_male_basics_c.jpeg | prefix: Create a large, high-resolution image, 16:9. | note: the orc woman: tall and heavy, after the orc man -->

> [the body sheet, woman above]
>
> The third attached picture is this game's orc man, painted for these sheets: **her sheet has the same layout, the same
> pixel art, the same grey-green skin and the same clearly drawn face of his folk** (the red eyes, the dark brow, the
> tusks); but **she is a woman**, as described here, smaller than him and far from slight.
>
> The figure is **an orc woman, tall and powerful**: she would stand **a head taller than the human woman** in the second
> attached picture and **half again as broad**, a little shorter than the orc man. Take from the first attached picture
> **her face and her skin**: the grey-green skin with a cold blue cast; and draw her face **as clearly as the orc man's**,
> in clear pixels in every frame: a **heavy brow** in a dark band over **small red eyes**, a **broad flat nose**, a strong
> jaw, and **two short pale tusks** rising from her lower jaw at the corners of the mouth; small pointed ears. Her head is
> drawn **without hair** here (her braids are drawn on separately), about **a sixth of her height**, carried up and
> forward above the shoulders. **Not the first picture's body**: there she is as slight as a human woman. Redraw her
> **strong and heavy**: **broad, round shoulders**, thick with muscle; **long, heavy arms**, the forearms thick, the hands
> big; a **deep chest** and a **thick, strong waist**; **wide hips**; **long, thick legs**, planted wide; big flat feet.
> **Old pale scars** on one shoulder and one forearm. She stands **upright and square**, chin up, weight forward,
> menacing. When she walks she **strides**, long and heavy, the shoulders rolling; when struck she barely rocks back,
> bares her tusks, and leans in again.
> She must not look like: the first picture's slight body; a troll, an ogre or a stone golem; a hulk-like giant; a
> bodybuilder posing; the orc man with a woman's face (she is a little smaller, her shoulders narrower and her hips wider
> than his); a green-skinned human woman. A big, battle-hardened orc woman, her tusks and her scowl in every frame.

**First try** (`bodies/orc_female_basics.jpeg`, 2026-12-21; cut at 51 tall, 25 wide, 805 body pixels): the height is
right, the layout and the moves hold (the idle shifts, the walk strides, the hit recoils), but **she is slim, not heavy**:
the shoulders, arms and legs of the human woman made taller, the head small and low. And **her face is an orc's only in the
hit row** (frames 2 and 3: the jaw open, the tusks bared); everywhere else it is a plain grey-green face with two dark
eyes and no tusks, as the orc man's second try. The sheet also came at half size (1344x756), as his second try did. **The
second try** (the owner asked for it) takes his third try's lessons: her first try attached for the layout and the moves,
the orc man's third try for the face drawn pixel by pixel and the bulk of his folk, the head raised and a fifth of her
height, the face spelled out, a large picture asked for; and her heaviness put in measures against the two others.
**Painted, and it holds** (`bodies/orc_female_basics_b.jpeg`, 2026-12-21; cut at 51 tall, 29 wide, 939 body pixels, the
first try 25 and 805): broad shoulders, thick arms and thighs, red eyes and pale tusks in every row, the hit a roar with the
jaw open. The idle barely moves. Still half size (1344x756), which cost nothing once cut. **The dwarf woman is painted too**
(`bodies/dwarf_female_basics.jpeg`; 35 tall, 26 wide, 606 pixels, the old one 44 and 844): short, stout, bald as asked, a
clear stride and flinch; her idle is six near copies, as the dwarf man's.

<!-- paint: art_source/gemini/bodies/orc_female_basics_b.png | attach: art_source/gemini/bodies/orc_female_basics.jpeg; art_source/gemini/bodies/orc_male_basics_c.jpeg; art_source/gemini/bodies/refs/human_female.png | prefix: Create a large, high-resolution image, 16:9. | note: the orc woman, second try: heavier, her face in every frame -->

> [the body sheet, woman above]
>
> The first attached picture is the last try at this very sheet: **keep its layout, its colours and its moves** (the six
> idle frames, the twelve-frame stride, the six-frame hit) and its plain dark grey linen chest band and shorts, and change
> what is said here: **her build, which is far too slight, and her face, which is an orc's only in the hit row**. The
> second attached picture is this game's orc man, painted for these sheets: **she is of his folk**, the same grey-green
> skin with a cold blue cast, the same pixel art, **the same clearly drawn face in every frame**, and **nearly his bulk**:
> a little shorter than him, her shoulders a little narrower and her hips wider, but no slimmer in the arms and legs. The
> third attached picture is the human woman, for the scale: the orc woman stands **a head taller than her** and is
> **twice as broad** across the shoulders and the hips.
>
> **The head**: **about a fifth of her height**, and **raised**: the whole face, from the top of the brow to the bottom of
> the chin, sits **above the line of the shoulders**, carried up and a little forward on a thick neck, never sunk between
> the shoulders. Turned three-quarters toward the viewer, as the body is, so both eyes and both tusks show. Her head is
> drawn without hair (her braids are drawn on separately), round and smooth on top, lit pale where the light from the
> upper left falls on it.
>
> **The face, drawn in clear pixels**, as the orc man's (it must read at a glance even when the picture is shrunk to the
> size of a thumb): a **brow ridge** as one band of the darkest grey-green across the face, a little lighter than his but
> plainly there; under it **two eyes, each a single bright red pixel with a dark pixel beside it**, in the shadow of the
> brow; a **broad flat nose**, a lighter grey-green blob with two dark nostril pixels; a **wide mouth**, one dark line
> across the lower face, set hard even at rest; and **two tusks, each two pixels wide and three pixels tall, pale
> bone-yellow with a dark outline**, rising from the corners of the lower jaw past the upper lip, one on each side of the
> mouth, the brightest things on her head (shorter than his, but always there). A **strong, square jaw**. **Small pointed
> ears** at the sides of the head, a little lower than the eyes. The same face, the same size, in the same place on the
> head, **in every one of the 24 frames**: only the mouth opens in the hit, baring the tusks.
>
> **The body, strong and heavy**: **broad, round shoulders**, thick with muscle, as wide as the orc man's chest; **heavy
> arms**, each upper arm as thick as the human woman's leg, **the forearms thicker still**, ending in **big hands that
> close into fists**; a **deep, broad chest** and a **thick, solid waist**, barely taken in (a fighter's trunk, not a
> slim one); **wide, heavy hips**; **long, thick legs**, the thighs as wide as her waist is deep, planted wide; **big flat
> feet**, each joined to its leg. **Old pale scars** on one shoulder and one forearm. She stands **upright and square**,
> chin up, weight forward, menacing. **Standing still she breathes** (no two idle frames alike: the chest and shoulders
> rising and falling, the fists flexing); **walking she strides**, long and heavy, the shoulders rolling, the head steady;
> **struck** she barely rocks back, bares her tusks, and leans in again.
>
> Draw the figure big: it fills **four fifths of its cell's height**, the art pixels crisp, square and clearly separate,
> never smudged. She must not look like: the first attached picture's slight body; a green-skinned human woman; a troll, an
> ogre or a stone golem; a hulk-like giant; a bodybuilder posing; the orc man with a woman's face (her shoulders a little
> narrower and her hips wider than his). A big, battle-hardened orc woman, **her tusks and her scowl showing in every
> frame**.
