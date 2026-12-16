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

## The boars (step 26, 2026-12-15)

The owner chose the boars as the next creature (`docs/creature_research.md`): a third hunt beast beside the wolves and the
spiders, in three kits, each with its line in the creatures' design sheet (`event_pictures_prompts.md`): the **wild
boar**, the **great boar** that leads the sounder, and the late **razorback**. One PixelLab picture each, from text,
facing right (Pixflux, 1 generation each, from the day's free ones; `art_source/pixellab/beasts/boar_1_brown`,
`boar_5_great`, `boar_7_razorback`), enlarged six times on white in `beasts/refs/boar_brown.png`, `boar_great.png`,
`boar_razorback.png`. **The pictures are a start, not the look**: the wild boar came out plain (no mud, small tusks, its
crest flat), and the great boar's tusk sits on the tip of its nose like a rhinoceros's horn. The sheets below put that
right; the razorback's red blade-ridge is good as it is.

**Eight sheets**, saved as `beasts/<look>.png`, each in its own chat (Hydrogen, thinking on High):

| Sheet | Attach | Kit |
|---|---|---|
| `boar_brown` | `refs/boar_brown.png` and `dire_wolf_scarred.png` (the layout) | wild boar |
| `boar_black`, `boar_grizzled`, `boar_red` | the kept `boar_brown.png` | wild boar |
| `boar_great` | `refs/boar_great.png` and the kept `boar_brown.png` | great boar |
| `boar_great_black` | the kept `boar_great.png` | great boar |
| `boar_razorback` | `refs/boar_razorback.png` and the kept `boar_brown.png` | razorback |
| `boar_white` | the kept `boar_razorback.png` | razorback |

### The boars' sheet (the same in every prompt)

> A sprite sheet of pixel-art animation frames for a 2D tactical game, on a flat pure white background: exactly 6 columns
> and 5 rows of equal cells, one frame in each, every frame the same size and seen exactly from the side, the boar facing
> right, its hooves on the same ground line in every cell of a row, no shadow, no ground, no text, no numbers, no grid lines,
> the background pure white (#FFFFFF) and nothing else. Crisp pixel art with a dark outline, the same boar in every frame.
> Row 1: standing still, breathing (6 frames: the flanks rising and falling, the snout lifting to sniff, an ear flicking).
> Row 2: trotting (6 frames). Row 3: a headlong charge (6 frames: head low, tusks forward, the crest of bristles standing
> straight up, all four legs off the ground in two of them). Row 4: a goring strike (6 frames: head dropped low, a short
> lunge, the head ripping up and sideways so the tusks hook upward, the head high, pulling back, standing). Row 5: flinching
> from a blow (2 frames, the head jerking aside), then falling dead (4 frames: the legs buckling, toppling onto its side,
> lying still with its legs stiff).

### 1. `boar_brown`, the wild boar (attach `refs/boar_brown.png` and `dire_wolf_scarred.png`)

> [the sheet] Use the second picture attached only for the layout of the sheet and the size of the cells, not for the
> animal. The boar is the one in the first picture, made right: a European wild boar, a low **wedge** of an animal with all
> its weight in front, the shoulders clearly higher than the hips, a deep chest, short thin legs and small hooves, a long
> straight snout ending in a flat pink-grey disc, small dark eyes set high, small upright pointed ears. Its coat is coarse
> dark earth-brown bristles, darker on the legs, with a **crest of longer black bristles along the spine** from the neck to
> the hips, lying flat when it stands and **bristling straight up when it charges or gores**. **Short white tusks curve up
> and out of the lower jaw**, on the side of the mouth, never on top of the snout. Grey-black **mud** caked on its legs and
> belly from the wallow, a thin tail with a black tuft. It must not look like a farm pig (no pink skin, no curly tail, no
> round belly), a warthog, a bear or a cartoon: a wild animal, wary and dangerous.

### 2. The other wild boars (attach the kept `boar_brown.png`)

> [the sheet] In exactly the same pixel art, size, poses and layout as the attached sheet, a different wild boar of the
> same kind, the same wedge build, crest and short upcurved tusks:

- `boar_black`: **a black forest boar**, its coat coal black with a faint blue sheen, the crest a little longer and shaggier,
  the snout dark grey, the tusks bright white against the black; heavier in the neck. Not a black pig: wild, bristly, lean
  behind.
- `boar_grizzled`: **an old grizzled boar**, its dark grey-brown bristles **tipped with silver** all over so it looks
  frosted, grey around the eyes and snout, one ear torn into a notch, its tusks longer and yellowed, a little slower and
  stiffer in every pose. Not white, not a ghost: an old grey boar.
- `boar_red`: **a red-ginger boar**, its coat a rusty foxy red-brown, darker along the crest, a **pale cream snout and
  cheeks**, dark stockings on the legs, a slimmer, longer-legged build. Not a fox, not a deer: a boar.

### 3. `boar_great`, the great boar (attach `refs/boar_great.png` and the kept `boar_brown.png`)

> [the sheet] Use the second picture attached for the layout, the poses and the art; the animal is the first picture's,
> made right: a **great boar as big as a pony**, the wild boar's wedge build made massive, a **hump of muscle over the
> shoulders**, the head carried low like a ram's, a long shaggy black crest from the hump to the neck. Its shoulders and
> flanks are **plated with dried ash-grey mud and amber pine resin, cracked into plates like old armour**, flaking at the
> edges; the bare hide between them brown-black. **Its tusks are as long as daggers, yellowed, curving up out of the lower
> jaw on each side of the mouth** and past the snout; nothing grows on top of the snout (it must not look like a
> rhinoceros). A torn left ear, small **red-rimmed eyes**. It must not look like the wild boar only bigger, a bull or a
> war-pig in armour: the mud and resin plates are the hide's own.

### 4. `boar_great_black` (attach the kept `boar_great.png`)

> [the sheet] In exactly the same pixel art, size, poses and layout as the attached sheet, a different great boar of the
> same kind, the same hump, crest and dagger-long tusks: its bristles are **black**, the mud plates darker, a slate-grey
> clay, and a **long white scar runs down its snout** from between the eyes to the nose disc, where no bristle grows; one
> tusk is broken off short. Not a recolour only: the scar and the broken tusk are his.

### 5. `boar_razorback`, the razorback (attach `refs/boar_razorback.png` and the kept `boar_brown.png`)

> [the sheet] Use the second picture attached for the layout, the poses and the art; the animal is the first picture's,
> kept as it is and made bigger and older: a **monstrous boar, its shoulder as high as a man's chest**, a mountain of a hump,
> a short thick neck, a huge long head. **Slate-grey hide**, scarred and bald in patches where the bristles are gone. Along
> the whole spine from the head to the tail a **ridge of long stiff bristles like a row of iron-grey blades, stained rust-red
> at the tips**, that rises and fans out in the charge and the gore. **Two pairs of old yellowed ivory tusks**: the upper
> ones short and thick, the lower ones grown so long that they **curl back toward the eyes into almost full rings**. Small
> pale eyes. It must not look like the great boar only bigger, a dinosaur, a triceratops, a rhinoceros, or a demon with fire
> or glowing eyes.

### 6. `boar_white`, the white boar (attach the kept `boar_razorback.png`)

> [the sheet] In exactly the same pixel art, size, poses and layout as the attached sheet, a different razorback of the same
> kind, the white boar of the old Celtic tales that leads hunters off into the mist: the same huge build, the same
> blade-ridge and ringed tusks, but its hide and bristles are **bone white**, the blade-ridge pale grey stained dark red at
> the tips, its **ears red** inside and out, its eyes **pale pink**, its tusks ivory. Faint old scars show grey on the white.
> It must not glow, be see-through or look like a ghost: a living white boar, heavy and real.

### Cutting

`tools/cut_beast_sheet.gd` as for the wolves; the boars' folders: `boar_1_brown`, `boar_2_black`, `boar_3_grizzled`,
`boar_4_red`, `boar_5_great`, `boar_6_great_black`, `boar_7_razorback`, `boar_8_white`. Heights on the board (to try in
play): the wild boar a little under a wolf (about 34 pixels), the great boar about the warg's (46), the razorback the
dire wolf's or a little more (about 52). The boar's rows: idle, walk (the trot), run (the charge), the attack (the gore),
then the flinch and the death, as the wolves'.

### Painted so far: the boars (2026-12-16)

All eight, in the owner's personal account ("Browser 3" in Claude in Chrome; Hydrogen, thinking on High): the school
account and the other one were both at their image limit ("I can create more images as soon as your limit resets"). The
first try of `boar_brown` came back as text (a prompt to paste elsewhere); asked again in a new chat, it painted. Then three
chats at a time, every sheet kept at the first try: `boar_black`, `boar_grizzled`, `boar_red` (the brown sheet attached),
`boar_great` and `boar_razorback` (their PixelLab refs, the brown sheet for the layout), `boar_great_black` and `boar_white`
(their own kind's sheet). What came out: the great boar's tusks rightly from the lower jaw (no horn on the nose), its
mud plates only faint patches; the razorback's rust-red blade ridge and big curved tusks (short of full rings); the black
great boar mostly a recolour (no clear scar or broken tusk; named "Black great boar", not after a scar it does not show).
Cut at 36 pixels (the wild boars), 48 (the great boars) and 60 (the razorbacks; the white one with the stricter white,
0.97); the brown, great and razorback ones into `<folder>/gemini/`, so PixelLab's first pictures stay beside.
