# Beasts' animation sheets: Gemini prompts (the dire wolf, step 23d)

The owner's idea of 2026-12-14: Gemini drew the dire wolf's animation frames from its PixelLab picture
(`beasts/dire_wolf_a.webp` and `dire_wolf_b.webp`, the owner's first two sheets), and they came out clean at the
board's size. So the dire wolf's frames come from Gemini, an exception to the rule that figures and their animations are
PixelLab's (the owner's call); the board shows beasts side-on only (facing right, mirrored when they face left), so one
view is every angle the game uses.

The dire wolf's marks (its line in the creatures' design sheet, `event_pictures_prompts.md`): **a heavy dark mane over the
neck and shoulders, almost a lion's, that bristles when it snarls, and old bone-white scars**. The spear shaft of the first
picture is dropped (the owner: it "had no place in the design").

## Where the sheets go

`art_source/gemini/beasts/`: `dire_wolf_scarred.png` (the rust one, with its scars), `dire_wolf_tawny.png`,
`dire_wolf_pale.png` (the two new looks). Claude cuts each cell, takes out the white, shrinks it to the board's size and
lines the frames up on one ground line (`tools/cut_beast_sheet.gd`), then writes the strips the game plays.

## The sheet (the same in every prompt)

> A sprite sheet of pixel-art animation frames for a 2D tactical game, on a flat pure white background: exactly 6 columns
> and 5 rows of equal cells, one frame in each, every frame the same size and seen exactly from the side, the wolf facing
> right, its paws on the same ground line in every cell of a row, no shadow, no ground, no text, no numbers, no grid lines.
> Crisp pixel art with a dark outline, the same wolf in every frame. Row 1: standing still, breathing (6 frames, the chest
> rising and falling, the mane stirring). Row 2: walking (6 frames). Row 3: a full gallop (6 frames). Row 4: a lunging bite
> (6 frames: crouch, spring, jaws open wide, snap, pull back, stand). Row 5: flinching from a blow (2 frames), then falling
> dead (4 frames: knocked over, then lying still on its side).

## 1. The rust dire wolf, scarred (attach `dire_wolf_a.webp`)

> The same sprite sheet as the picture attached, the same rust-brown dire wolf in the same 30 poses, frame for frame, in the
> same pixel art: a huge hulking wolf, heavy shoulders higher than its hips, a big blunt head, coarse rust-brown fur going to
> soot black on the legs, amber eyes, and its heavy dark-brown mane over the neck and shoulders like a lion's, bristling when
> it snarls. Add only its old scars, in every frame, in the same places: three bone-white claw scars raked across the left
> flank, a pale scar across the bridge of the muzzle, and a notch torn out of the right ear. Nothing else changes: no spear, no
> collar, no armour, nothing glowing.

## 2. The tawny old one (attach the scarred sheet kept)

> [the sheet]
>
> In exactly the same pixel art, size, poses and layout as the attached sheet, a different dire wolf of the same kind: an
> old pack-father, the same hulking build and the same heavy lion-like mane, but his coat is a dusty tawny dun going grey
> along the muzzle and jaw, his mane coal black, and his left eye is gone: a milky-white blind eye under a long pale scar
> from brow to cheek; more old scars, bone-white, on his shoulders. He moves a little stiffer but just as heavy. It must not
> look like the rust wolf recoloured only: grey muzzle, the black mane and the blind eye are his.

## 3. The pale winter one (attach the scarred sheet kept)

> [the sheet]
>
> In exactly the same pixel art, size, poses and layout as the attached sheet, a different dire wolf of the same kind, from
> the frozen north: the same hulking build and the same heavy lion-like mane, but her coat is a dirty bone-cream white with
> faint grey dapples, her mane iron grey and frosted at the tips, her legs ash grey, her eyes pale ice blue; long pale-pink
> scars show through the thin fur of her flank, and frozen clumps hang from her mane. It must not look like a snow fox, a
> white husky or a ghost: a huge, heavy, dirty-white wolf with an iron-grey mane.

## Painted so far

2026-12-14, in the owner's Gemini through Claude in Chrome (Hydrogen on High), one chat ("Dire Wolf Sprite Sheet"), each kept
at the first try: `dire_wolf_scarred.png` (from the owner's `dire_wolf_a.webp` attached, scars added), `dire_wolf_tawny.png`
and `dire_wolf_pale.png` (asked "in exactly the same pixel art ... as the scarred sheet"). 1344x756 each. Cut by
`tools/cut_beast_sheet.gd` (the standing figure 60 pixels high) into the looks `wolf_dire`, `wolf_dire_tawny`,
`wolf_dire_pale`: idle (row 1), walk (the gallop, row 3), hit (the still, the two flinches and back), attack (the bite,
row 4) and death (row 5's last four frames). The tawny one's blind eye hardly shows at the board's size.

## The other beasts (2026-12-14, the owner: "animate everything we need in the game")

Every beast look gets a sheet, so all of them breathe, run, bite, flinch and die the same way: the eight wolves (the
grey, black and warg ones had PixelLab's idle, walk and hit; their sheets add the bite and the death) and the five
spiders. Each prompt attaches the look's own standing picture (`beasts/refs/<look>.png`, the board's sprite enlarged six
times) and keeps the sheet's layout above. Saved as `beasts/<look>.png`.

**The wolves** (rows as the dire wolf's: idle, walk, gallop, lunging bite, two flinches and a death):

- `wolf_grey`: a lean grey timber wolf, pale grey and cream under the jaw and belly, darker saddle along the back, yellow
  eyes; ordinary, wiry, alert, the commonest of the packs.
- `wolf_black`: a jet-black wolf, coat glossy blue-black, a little heavier in the chest, amber eyes that catch the light;
  nothing grey on it.
- `wolf_red`: a red-brown wolf, fox-coloured back, dark brown saddle and tail tip, cream throat and legs, a narrow
  pointed muzzle.
- `wolf_scarred`: a grey wolf covered in old wounds: red half-healed gashes on the shoulder and flank, a torn ear,
  patchy fur where the scars are; it limps a little on the walk.
- `wolf_mangy`: a starved brown wolf with mange: thin, ribs showing, bald patches of grey skin on the back and legs, a
  ragged tail; hungry and desperate, head held low.
- `wolf_brindled`: a dark brown wolf with a brindled coat, black streaks over tawny brown, a dark mask over the eyes,
  pale cream legs.
- `wolf_snow`: a pure white snow wolf, thick soft fur, ice-blue eyes, a bushy tail; not a fox, not a dog: a wolf.
- `warg`: a monstrous dark-grey warg, lean and bony, a bristling ridge of grey fur from neck to tail, long yellowed fangs
  always showing, small pale eyes; bigger than a wolf, smaller than the dire wolf, without its mane.

**The spiders** (rows: 1 standing, legs shifting and body bobbing; 2 walking, a scuttle; 3 running, a fast scuttle;
4 a strike, rearing up on the back legs and lunging down with the fangs (the spitting spider: rearing up and spitting a
glob of green venom forward); 5 two frames flinching, then four dying, legs curling under it, falling on its back):

- `spider_black`: a giant black widow-like spider, glossy black body and long black legs, a blood-red hourglass mark on
  the round abdomen, red fangs.
- `spider_cave`: a blind pale cave spider, ghostly white and glassy, no eyes, long thin translucent legs, a small body;
  nothing green on it.
- `spider_venom`: a red-and-black striped spider, bulbous striped abdomen, striped legs, dripping fangs.
- `spider_skullback`: the broodmother: a big brown hairy spider, thick hairy legs, a pale skull-shaped pattern on its
  round abdomen, many black eyes.
- `spider_spitting`: the spitting spider: bone-white on long legs, black bands, its swollen abdomen showing yellow-green
  venom sacs through the skin, a green thread of venom at its fangs.

### Painted so far: the other beasts (2026-12-14)

All thirteen, in an afternoon, two chats at a time in each of the owner's two accounts (the personal one, Hydrogen on High,
took the wolves and the spitting spider; the school one, Neon on High, took four spiders, then said "image generation
tools are currently unavailable", its day's limit): `wolf_grey`, `wolf_black`, `wolf_red`, `wolf_scarred`, `wolf_mangy`,
`wolf_brindled`, `wolf_snow`, `warg`, `spider_black`, `spider_cave` (at the second try: the first ended in an error),
`spider_venom`, `spider_skullback`, `spider_spitting` (it came cream rather than bone-white, with its green sacs and the
glob flying in row 4: kept). The first sheet of each chat had the dire wolf's sheet (or the black spider's) attached for
the layout and the look's enlarged sprite (`refs/`); the next ones only the sprite, "exactly the same sheet as your ...
sheet". Cut at the looks' old heights (wolves 38 to 41 pixels, the warg 46, the spiders 42 to 48); the snow wolf with a
stricter white (0.98) so its fur stays. Each look's still is now its sheet's first frame
(`art_source/pixellab/beasts/<folder>/gemini/east.png`).
