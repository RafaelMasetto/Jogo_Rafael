# The people's actions: Gemini prompts (step 25)

How it works (the experiment, `figures_experiment.md`): Gemini paints a paper-doll set's **bare body** as an actions sheet,
then, for each piece of gear and each weapon, **the same sheet with only that thing added**. The difference of the two
sheets is the thing's own frames (`tools/sheet_layer.gd`), cut onto the set's canvas (`tools/cut_figure_sheet.gd`) and baked
as the set's attack and death clips (`tools/import_figure_actions.gd`). Idle, walk and hit stay PixelLab's, fitted as before.

Both of the owner's Gemini accounts (Claude in Chrome; set thinking on High in each new chat). The owner: the limits reset
every few hours.

More sheets (guard and shield, polearms, throws, grappling, war cries), each row frame by frame with the actions that would
play it: `docs/weapon_motions.md`.

**Ready to paste** (2026-12-16, the owner paints by hand): the dwarf man's buckler and all of the dwarf woman's sheets,
each prompt whole, with its file name and what to attach: `figures_dwarf_prompts.md`.

## Where the sheets go

`art_source/gemini/figures/<set>/`: `actions_bare.png`, then one per thing, named after its layer or weapon:
`top-gambeson.png`, `head-helmet.png`, `hair-hair-1-short-beard.png`, `weapon-short_sword.png`, `shield-wooden.png`...

## The bare actions sheet (attach the set's `refs/<set>_bare.png`)

> Create an image, 16:9: a sprite sheet of pixel-art animation frames for a 2D tactical game, of the figure in the attached
> picture, exactly as drawn there [the set's body: "a bald, stocky man with tanned skin wearing only a dark grey
> loincloth"], crisp pixel art with a dark outline. Flat pure white background, exactly 6 columns and 5 rows of equal cells,
> one frame in each, every frame the same size, no shadow, no ground, no text, no grid lines. In every frame he is seen
> exactly as in the attached picture: a three-quarter view from slightly above, his body turned towards the lower right, the
> same size, his feet on the same ground line in every cell of a row. His hands close on nothing, as if gripping.
> Row 1, a one-handed slash: right fist raised high, wound back, swung down and forward, follow through, recover, stand.
> Row 2, a one-handed thrust: right fist drawn back at the hip, then driven straight forward to the lower right, and back.
> Row 3, a two-handed swing: both fists together on one grip, raised over the right shoulder, swung down hard across, follow
> through low, recover, stand.
> Row 4, a bow shot: left fist held out to the lower right as if holding a bow, right hand draws back to the cheek, holds,
> releases, lowers.
> Row 5, a death: struck, staggering back, falling, landing on his back, lying still (6 frames).

## An edit (attach the bare actions sheet, and a picture of the thing when there is one)

> Edit the attached sprite sheet, a new image, 16:9: keep everything exactly as it is, the same 30 frames, the same cells,
> the same figure in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: [the
> thing], [where: in every frame / only in rows N]. Change nothing else.

- Worn things (trousers, boots, body armour, helmets, hair): in every frame, following the body.
- Weapons: only in the rows that use them (a one-handed sword, axe or mace in row 1; a spear or dagger in row 2; a two-handed
  weapon in row 3; a bow in the left fist in row 4, its string drawn by the right; a crossbow held at the shoulder in row 4).
  Not in the death row: the battle drops the fallen's weapon beside them.
- Shields: on the left forearm in rows 1 and 2. **Use the fixed shield prompt below**, not this line alone.

## Fixes for the next sheets (the owner, 2026-12-15)

The owner saw two faults in the people's attacks in the game. The sheets already baked (the human man and woman, and the
dwarf man's weapons) are to be fixed later; every new sheet uses these.

**1. Shields changed hands.** With only "on the left forearm in rows 1 and 2", Gemini put the shield on the striking arm in
frames 3 and 4 of both rows (and the buckler in frames 2 to 4), where the body turns, the left arm is hidden and the right
arm reaches out: the shield jumped from one hand to the other. It was so in every shield of the man, the woman and the
dwarf. The fix, tried on the dwarf's heater shield and right at the first try: name which arm is which and where the shield
stays when the other arm reaches out. The prompt (after the "Create an image ... redrawn exactly as it is" opening):

> Add only one thing: the [shield] of the second attached picture, strapped on his LEFT forearm only, in rows 1 and 2 only.
> His left arm is the guard arm: in frame 1 of each row it is the fist held bent in front of his belly, on the right-hand
> side of the figure, and it barely moves. His right arm is the weapon arm: it rises and swings down in row 1 and punches
> straight out to the lower right in row 2; it stays bare and empty in every frame, the shield never touches it and never
> travels out along it. So the shield stays in nearly the same place in all twelve frames, close in front of his left side
> at chest height, its face turned to the lower right; in frames 3 and 4 of each row, where the right arm reaches far out,
> the shield stays back against his chest and the outstretched right arm passes in front of it. In frame 5 of row 2, where
> the right fist is drawn back across his chest after the thrust, the shield stays on the left forearm at his left side and
> the right fist passes in front of it, empty, never gripping it. Rows 3, 4 and 5 stay exactly as they are, with no
> shield. Change nothing else. Keep the background pure white.

The "frame 5 of row 2" sentence came after the dwarf's heater, wooden, tower and reinforced shields (the owner, 2026-12-15):
in those, the right fist drawn back after the thrust lands on the shield's face, so the shield looks held in the right
hand for that frame. They were kept as they are, to be fixed with the rest later; the buckler was the first painted with it.
For the buckler: "held by its grip in his LEFT fist", the rest the same. Look at frames 2 to 5 of rows 1 and 2 of every
shield sheet before keeping it: the shield must be on the side of the figure's left fist, never at the end of the punching
arm, and never under the right fist.

**2. The two-handed swing (row 3) moves badly.** The man's bare sheet, which every set copies as its pose guide, has a row 3
that does not read as one blow: the fists go up in front (frame 1), behind the head (2), out to the upper LEFT, away from
the enemy (3), down to the lower right (4), up in front again (5) and off to the side (6). The weapons drawn on it follow
those jumps. The fix is in the bare sheet, since every edit keeps its poses: a new set's bare sheet copies rows 1, 2, 4 and 5
from the man's and paints row 3 from this description instead (to be tried on the next set; then the man's, the woman's and
the dwarf's bare sheets and their two-handed weapons are redone with it):

> Row 3 is NOT copied from the second picture: paint it from this description. A two-handed overhead chop toward the lower
> right, one smooth arc from high behind him to low in front of him, both fists always together, one just above the other,
> on one long grip as if it were a big axe handle. Frame 1, guard: fists together at his belly, forearms level, the grip
> pointing up and forward to the lower right. Frame 2, wind-up: fists lifted high above and behind his right shoulder,
> elbows up, body leaning back, weight on the back foot. Frame 3, top of the swing: fists straight above his head, arms
> stretched up, body upright, about to come down. Frame 4, the blow: fists swept down in front of him to waist height
> toward the lower right, body leaning forward, front knee bent, weight on the front foot. Frame 5, follow-through: fists low
> beside his front knee, back bent forward, the blow finished. Frame 6, recover: standing again, fists back at his belly as
> in frame 1. From frame 3 to frame 5 the fists only ever move down and forward, never back to the left.

And the two-handed weapons' edits say where the weapon points: "the blade above the fists, pointing up and back in frames 2
and 3, swept down to the lower right in frames 4 and 5".

**3. Still wrong after the fixes (the owner, 2026-12-16)**: with the buckler painted from the fixed prompt, frame 5 of the
thrust still looks like the shield in the right hand: the bare pose itself draws that fist back across the chest, onto the
shield. The sets painted from the man's poses (the human man and woman, the dwarf man) now leave out the thrust's frame 5
and the two-handed swing's frames 3 and 6 when baked (`tools/import_figure_actions.gd`, `KEEP_FRAMES`). A new set's bare
sheet paints row 2 from a description too, frame 5's fist pulled back to the RIGHT hip (`figures_dwarf_prompts.md`, the
dwarf woman's bare sheet), and keeps all six frames.

## Sheet B: guard and shield (step 27, planned 2026-12-15)

The second actions sheet (`docs/weapon_motions.md`, *Sheet B*): how a person guards, braces, punches with a shield and is
thrown back, so the stances (Parry, Shield Wall, Levelled spear, Heels in the mud) have a body, the Shield shove and
Shield bash a blow of their own, and a man shoved, swept or dazed a reaction. **Not painted yet**: step 27a (the code)
comes first.

**Where:** `art_source/gemini/figures/<set>/b/`, the same names as sheet A's: `b/actions_bare.png`, then one per thing,
`b/top-gambeson.png`, `b/weapon-short_sword.png`, `b/shield-wooden.png`...

**The bare sheet** (attach the set's `refs/<set>_bare.png`, then its sheet A `actions_bare.png` as the guide for the size,
the cells and the drawing, not the poses). For the human man:

> Create an image, 16:9, keep the background pure white: a sprite sheet of pixel-art animation frames for a 2D tactical
> game, of the figure in the first attached picture, exactly as drawn there: a bald, stocky man with tanned skin wearing
> only a dark grey loincloth; crisp pixel art with a dark outline. Draw it exactly as the second attached picture is drawn,
> his first sheet of actions: the same picture size, exactly 6 columns and 5 rows of equal cells, one frame in each, every
> frame the same size, the man the same size as there, seen the same way, a three-quarter view from slightly above with his
> body turned towards the lower right, his feet on the same ground line in every cell of a row. Only the poses are new:
> these are not blows but how he guards himself. His hands close on nothing, as if gripping.
> Row 1, a one-handed guard: first standing ready, the right fist at his right shoulder and the left forearm held forward
> at chest height as if bearing a shield; then the right fist swung up and across in front of his face, the elbow high,
> as if holding a sword point-up with its blade before his eyes; then that arm braced and the shoulders tensed, as if a
> blow lands on the blade; then three frames held in that guard, his shoulders rising and falling a little with his breath.
> Row 2, a two-handed guard: first both fists together on one grip low at his right hip, as if holding a long weapon;
> then the fists raised to the front of his right shoulder, so that the unseen weapon would lie across his body, its tip up
> and to the left; then braced, the knees bent, as if a blow lands on it; then three frames held, breathing.
> Row 3, braced behind a shield: first standing ready; then the left forearm raised square in front of his chest and face,
> as if bearing a round shield; then the knees bending, the left shoulder leaning into the forearm, the right fist drawn
> back high beside his head as if ready to strike over a shield's rim; then three frames held low and braced, breathing.
> Row 4, a shield punch: first standing ready; then the left forearm drawn back across his chest, the body turning away;
> then driven forward hard from the shoulder, the left foot stepping forward; then the left forearm fully out to the lower
> right, his weight behind it; then drawn back; then standing ready.
> Row 5, thrown back and down: first struck in the chest, his body jerked back, his arms flung wide; then staggering a step
> back; then down on his right knee with his left hand on the ground; then pushing up on the knee; then rising; then
> standing ready.
> Flat pure white background, no shadow, no ground, no text, no grid lines. Keep the background pure white.

For the woman and the other sets, the man's sheet B is the pose guide, as with sheet A ("copy its layout, cell sizes and
every pose exactly, frame for frame, only with [the set's figure] instead of the man").

**An edit**: as sheet A's (the set's sheet B `actions_bare.png` attached first, the thing's picture second), with these
rows:
- Worn things and hair: in every frame, following the body.
- One-handed weapons (swords, axes, maces, the flail, cleavers, clubs, hammers, daggers, sickles, one-handed spears):
  in the right fist in **rows 1, 3, 4 and 5**: row 1 held up before the face, point up (a spear's shaft upright, its head
  above); row 3 drawn back high over the shield's rim; row 4 held back at the hip; row 5 kept in the fist.
- Two-handed weapons (the greatsword, the war axe, war spears): in both fists in **rows 2 and 5**: row 2 across the body,
  the tip or the head up and to the left; row 5 kept in the right fist. The bearded axe (one- and two-handed) in all five.
- Bows and crossbows: in **row 5** only, in the right fist, held low (worth painting last: an archer is rarely shoved).
- Shields: on the left forearm in **rows 1, 3, 4 and 5** (in row 4 its face leads the punch); the buckler in the left fist.

What it costs: the human man has 50 things (20 worn and hair, 5 shields, 24 weapons), so about 50 edits a set, as sheet A.

## Painted so far

**The human man, step 25a (2026-12-14)**: `human_male/actions_bare.png` (the personal account), then ten edits, each kept at
the first try, five in each account, two chats at a time: `top-gambeson`, `bottoms-wool-trousers`, `shoes-leather-boots`,
`head-helmet`, `hair-hair-1-short-beard` (personal, Hydrogen on High), `weapon-short_sword`, `weapon-spear`,
`weapon-greatsword`, `weapon-shortbow`, `shield-wooden` (school, Neon on High). Each edit had the bare sheet attached again
(so it never builds on another edit) and the thing's own picture (`refs/`). Baked by `tools/import_figure_actions.gd`;
what the game draws: `human_male_clips_in_game.png`.

**The human man, step 25b (2026-12-14, first batch)**: 30 more edits, every one kept at the first try, two chats in each
account until both hit their limits: his other worn layers (`top-chainmail`, `top-leather-armor`, `top-plate-armor`,
`bottoms-leather-leggings`, `bottoms-mail-chausses`, `shoes-hobnailed-boots`, `head-closed-helmet`, `head-hood`), the seven
other hair looks (`hair-hair-2` to `hair-hair-8`), and fifteen weapons: `hand_axe`, `cleaver`, `club`, `hammer`, `flail`,
`undead_flanged_mace`, `orc_cleaver`, `orc_axe`, `orc_spiked_club` (row 1), `dagger`, `goblin_shiv`, `goblin_spear` (row 2),
`war_axe` (row 3), `crossbow` (row 4: the bow's pose holds it well, no row of its own needed), `orc_horn_bow` (row 4). What
the game draws for ten kits: `human_male_clips_25b.png` (idle, attack, death).

**The human man, step 25b (2026-12-15, the rest)**: nine more edits, every one kept at the first try, three chats at a time
in the personal account (Hydrogen on High; the school account was not signed in on this PC's Chrome): the weapons
`goblin_sickle` (row 2), `goblin_bow` (row 4), `undead_rusted_sword` (row 1), `undead_old_spear` (row 2) and
`undead_bearded_axe` (rows 1 and 3, asked for in one sheet: the woodcutter's axe is two-handed, the bearded axe one-handed),
and the shields `heater`, `tower`, `buckler` (in the fist) and `reinforced` (rows 1 and 2, on the left forearm, like the
wooden one). Each prompt named the thing's look in a few words besides attaching its picture. The human man is now whole:
every worn thing, hair look, weapon and shield. What the game draws for seven of the new kits: `human_male_clips_25b_rest.png`.

**The human woman, step 25c (2026-12-15, first batch)**: her references made by `tools/figure_refs.gd human_female`; her
bare actions sheet, painted from `refs/human_female_bare.png` with **the man's `actions_bare.png` attached as the pose guide**
("copy its layout, cell sizes and every pose exactly, frame for frame, only with the woman of the first picture instead of the
man", then the rows as above): the same 30 poses at the first try. Then nine edits (worn things: "Add only one thing: the
[thing] that she wears in the second attached picture, in every frame, following her body as it moves"), all kept at the
first try, three chats at a time, until the personal account's limit (19 pictures that day with the rest of 25b; Gemini
said it would reset at 10:33, two hours later):
`top-gambeson`, `top-chainmail`, `top-leather-armor`, `top-plate-armor`, `bottoms-wool-trousers`,
`bottoms-leather-leggings`, `bottoms-mail-chausses`, `shoes-leather-boots`, `shoes-hobnailed-boots`.

**The human woman, second batch (2026-12-15, the school account)**: her three headwears, eight hair looks and 14 weapons
(`short_sword`, `spear`, `greatsword`, `shortbow`, `hand_axe`, `cleaver`, `club`, `hammer`, `flail`, `undead_flanged_mace`,
`orc_cleaver`, `orc_axe`, `orc_spiked_club`, `dagger`), in the owner's school account (a second Chrome window, "Browser 2" in
Claude in Chrome). What went wrong and what to do about it:
- **Say "keep the background pure white"**, at the start and the end: one helmet sheet came back on green (redone). Every prompt
  since says it twice.
- **Neon on High thinks for up to ten minutes**; a chat reloaded while it thinks is lost. Neon ran out after about six
  pictures and the account fell back to Hydrogen (just as good here); the account's images ran out after about 19.
- **Set the thinking level from the page, not by clicking places on the screen**: the window's height changes (Chrome's
  download bar), and the menu moves. In the page: click `button[aria-label^="Abrir seletor de modo"]`, then the
  `[role=menuitem]` "Nível de raciocínio", then the `[role=menuitemradio]` "Alto"; the button's label then reads "... Alto".
- Gemini once answered with text (it "cannot edit images"); asked again in a new chat, it painted.
- That window saves downloads under their real names (the first one, under `.tmp` names).

**The human woman, the rest (2026-12-15, the personal account again, Hydrogen on High)**: 15 more edits, every one
kept: the weapons `goblin_shiv`, `goblin_spear`, `goblin_sickle`, `undead_old_spear` (row 2), `war_axe` (row 3),
`crossbow`, `orc_horn_bow`, `goblin_bow` (row 4), `undead_rusted_sword` (row 1), `undead_bearded_axe` (rows 1 and 3), and
the five shields (`wooden`, `heater`, `tower`, `buckler`, `reinforced`). One came back with a "temporary service
interruption" and was asked again. **The human woman is whole.** What the game draws for six of her kits:
`human_female_clips_25c.png`.

**A new set, step by step** (as the woman was done): `tools/figure_refs.gd SET` for its references; the bare actions sheet
from `refs/SET_bare.png` with the man's `actions_bare.png` attached as the pose guide; then one edit per worn layer, hair
look, weapon and shield, the set's own bare sheet attached each time, with the same rows as the man's; three chats at a
time; `tools/import_figure_actions.gd SET`; a test like the woman's in the progression test.

**The dwarf man, step 25d (first set; references made 2026-12-15)**: `tools/figure_refs.gd dwarf_male` made his nine
references (`refs/dwarf_male_*.png`). His set has fewer worn things than the humans' (the game draws only these on him):
`top-gambeson`, `bottoms-wool-trousers`, `shoes-leather-boots`, `head-hood`, and four hair looks (`hair-hair-1` to
`hair-hair-4`, each with its beard). So his sheets are: the bare one, 8 worn and hair edits, the 24 weapon pictures (the
same rows as the man's; `undead_bearded_axe` in rows 1 and 3) and the five shields: 38 in all.
- **The bare sheet** (attach `refs/dwarf_male_bare.png`, then the man's `human_male/actions_bare.png`): "Create an image,
  16:9, keep the background pure white: a sprite sheet of pixel-art animation frames for a 2D tactical game, of the figure in
  the first attached picture, exactly as drawn there: a short, broad dwarf, bald, with tanned skin and thick arms and a barrel
  chest, wearing only a dark grey loincloth; crisp pixel art with a dark outline. Copy the second attached picture's layout,
  cell sizes and every pose exactly, frame for frame, only with the dwarf of the first picture instead of the man, keeping
  the dwarf's own short, stocky build (his head large, his legs short): ..." then the rows of *The bare actions sheet*, and
  "Flat pure white background, no shadow, no ground, no text, no grid lines."
- **An edit**: as the woman's ("Add only one thing: the [thing] that he wears in the second attached picture, in every frame,
  following his body as it moves"), the dwarf's bare sheet attached first. For a hair look, "his hair and beard" (the beard
  hangs over the chest and swings with him).
- **Painted (2026-12-15, the personal account, Hydrogen on High, each kept at the first try)**: `actions_bare` (the same 30
  poses as the man's, his short build kept), `top-gambeson`, `bottoms-wool-trousers`, `shoes-leather-boots`. Then both
  accounts were at their limit (the personal one used earlier that day; it said it would reset at 15:33). The owner then
  opened a third Chrome with a third account (the school's IT one, "TI Insa", Edu), which painted 18 more before its own
  limit: `head-hood`, the four hair looks, and the weapons `short_sword`, `hand_axe`, `cleaver`, `club`, `hammer`, `flail`,
  `undead_flanged_mace`, `orc_cleaver`, `orc_axe`, `orc_spiked_club`, `undead_rusted_sword` (row 1), `spear` (row 2),
  `greatsword` (row 3), `shortbow` (row 4). All kept; `orc_axe`'s first frame has the axe in the wrong hand (the other five
  are right): redo it if a picture is to spare. Hair look 4's ring topknot and the skin through the beard are in its
  reference too. **Left (15)**: `dagger`, `goblin_shiv`, `goblin_spear`, `goblin_sickle`, `undead_old_spear` (row 2),
  `war_axe` (row 3), `crossbow`, `orc_horn_bow`, `goblin_bow` (row 4), `undead_bearded_axe` (rows 1 and 3), and the five
  shields. **Then (2026-12-15, after 16:00, the personal account again)**: those ten weapons, all kept, and the shields:
  the first four (wooden, heater, tower, reinforced) came back with the shield on the striking arm in frames 3 and 4 and
  were redone with the fixed prompt (*Fixes for the next sheets*); kept, with the small fault of frame 5 of the thrust.
  The buckler is left (every account at its limit). **The buckler was painted on 2026-12-16** (the owner, by hand):
  the dwarf man is whole. Weapon edits: "... Add only one thing: the [look] of the second attached picture, gripped in his right fist, only
  in row 1 (the one-handed slash), following the swing in each of its six frames. Rows 2 to 5 stay exactly as they are, with
  no [thing]..." (row 2: "its point driven forward to the lower right with the fist"; row 3: "gripped in both his fists
  together ... raised over his shoulder and swung down across"; row 4: "held upright in his left fist ... its string drawn
  back to his cheek by his right hand and released").
- **Gemini answered with text about one time in four** in that account ("cannot output edited image files", a Python script
  instead). Asked again in a new chat with the prompt starting "Create an image, 16:9: the attached sprite sheet (the first
  picture) redrawn exactly as it is, keep the background pure white, the same 30 frames..." instead of "Edit the attached
  sprite sheet", every one painted. Use that opening from the start. At the account's limit it says "I can create more
  images as soon as your limit resets".
- The save script can name the download (`a.download = 'weapon-club.png'`): this Chrome keeps the name, so three sheets
  are saved at once and moved in from Downloads by name. Wait about three seconds after opening a new chat before looking
  for its file input, or the page is not ready.
- The first edit prompt used: "Edit the attached sprite "Edit the attached sprite
  sheet (the first picture), a new image, 16:9, keep the background pure white: keep everything exactly as it is, the same
  30 frames, the same cells, the same dwarf in the same poses pixel for pixel, the same size and position in every cell.
  Add only one thing: the [thing] that he wears in the second attached picture, in every frame, following his [body / legs
  / feet / head] as it moves. Change nothing else. Keep the background pure white." For hair: "his hair and beard as in the
  second attached picture ([its look]), in every frame, following his head as it moves, the beard swinging with him."
- In the personal account the thinking menu item reads "Nível de pensamento" (the school one, "Nível de raciocínio"); the
  page script that sets it should look for either. When the account is at its limit, a "Limite atingido" line shows above
  the prompt box, with the reset time.

Chrome deletes the `.tmp` downloads after a while: copy each in as soon as it is saved, before leaving the chat.

Saving a sheet: the generated picture on the page (`generated-image img`, 1344 by 756, the size of the bare sheet) drawn on a
canvas and saved as a PNG through a link with `download` (Chrome keeps it in Downloads under a `.tmp` name; copy it in).
Gemini's own download button gives a 2688 by 1512 JPEG instead, which is not what the import expects.
