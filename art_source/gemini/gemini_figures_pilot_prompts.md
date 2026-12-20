# Figures from Gemini, no PixelLab: the pilot (2026-12-19)

The owner's question (2026-12-19): can Gemini make the character models too, instead of waiting on PixelLab's limited
generations? What PixelLab still does for figures is three things: a new beast's first sprite, a people's bare body with its
idle, walk and hit, and the paper-doll layers of what they wear (the free peoples' mail, plate, scale and helmets are all the
gambeson or the hood recoloured, `Paperdoll.BODY_ART`, `HEAD_ART`; step 33f-2's layers wait on credits). This pilot tries
the first and the last with three pictures, painted from the paint queue like any other:

1. **The gold ant's whole sheet, with no PixelLab sprite.** A beast's still is its sheet's first frame already (since the
   dire wolf), so PixelLab's picture was only ever the reference the sheet was painted from, and Gemini "made right" the
   boars' anyway. Here Gemini designs the ant straight into the sheet from its line in the creatures' design sheet
   (`event_pictures_prompts.md`, *The creatures*), with the wild boar's sheet attached for the layout and the art only.
   Saved where the beasts' sheets go, so `tools/cut_beast_sheet.gd` cuts it as it cuts the boars, and the code drawing
   steps aside by itself (`PixelArt.is_code_beast`).
2. **The elf woman's chainmail and 3. her iron helmet, as still paper-doll layers.** Painted over the still mannequin
   (`pilot/elf_female_still_mannequin.png`: `figures/refs/elf_female_bare.png`, the set's `bare.png` enlarged, through
   `tools/make_mannequin.gd`), so they can be cut by their colour, as the action sheets' layers are. Once in, Claude cuts
   each back onto the set's 76x76 canvas (registered by the mannequin's green), snaps it, and puts it beside the
   recoloured gambeson and hood in battle for the owner to judge; the idle, walk and hit then come from the fitter
   (`tools/anim_fit.gd`) as PixelLab's layers do. The cutting tool is written once the pictures are in.

**What the pilot answers**: whether the ant reads as clean at the board's size as the boars did without a PixelLab start;
whether a Gemini layer sits on PixelLab's body pixel-exact and looks crisp beside its PixelLab neighbours (the trousers,
the boots). If both hold, the conventions in `CLAUDE.md` change (PixelLab kept for the tiles and map pieces) and the
gold ants' other looks, the soldier and the queen, and 33f-2's layers, are written for Gemini.

## 1. The gold ant (`ant_gold`)

Its look in the game is `ant_gold` (`GameData` creature `gold_ant`, the worker); the rust-red one, `ant_red`, follows from
the kept sheet if the pilot holds. **No nugget in the jaws**, unlike the design sheet: at the board's size it is two pixels,
and it would pop in and out between the idle and the bite. Its gold is the dust in its seams and hairs.

<!-- paint: art_source/gemini/beasts/ant_gold.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: pilot: no PixelLab sprite, Gemini designs the ant -->

> A sprite sheet of pixel-art animation frames for a 2D tactical game, on a flat pure white background: exactly 6 columns
> and 5 rows of equal cells, one frame in each, every frame the same size and seen exactly from the side, the ant facing
> right, its feet on the same ground line in every cell of a row, no shadow, no ground, no text, no numbers, no grid lines,
> the background pure white (#FFFFFF) and nothing else. Crisp pixel art with a dark outline, the same ant in every frame.
> Use the attached picture only for the layout of the sheet, the size of the cells and the figure in them, and its pixel
> art (the size of the pixels, the dark outline, the few hard-edged shades, the light from the upper left); not for the
> animal: there is no boar in this sheet.
>
> The animal is a **giant gold-digging ant of the southern deserts, as big as a fox**: low and long, its body in three
> clear parts. Behind, a big round glossy **gaster**, the size of its head and thorax together, carried a little raised;
> then a **pinched waist** of two small beads; then a narrow, humped thorax; and in front a **broad wedge of a head** carried
> forward and a little low, wider than the thorax, with tiny clustered black eyes on its sides and **short, curved scissor
> jaws** that close across each other like shears. Two long **elbowed feelers** spring from the front of the head, bent
> sharply in the middle, and are **never still**: in every frame they sweep, tap and point somewhere new. **Six thin,
> jointed legs**, all from the thorax, splayed wide and stepping high, three on the near side drawn whole and the three on
> the far side showing past them, darker; each leg ends in a small hooked foot. Its shell is **hard and lacquered like a
> beetle's**, a deep **amber-brown going to black at every joint**, with a sharp pale highlight along the top of the gaster
> and the dome of the head; a **fringe of short tawny hairs** stands at every joint of the legs, around the waist and along
> the edge of the gaster (the old writers said their skins were sold as furs), and **gold dust is caught in every seam and
> every hair, glinting** in tiny bright yellow points, more of it on the jaws and the front feet, which dig; a few grains
> fall from it as it runs.
>
> Row 1: standing still, alive (6 frames: the gaster pulsing slowly, the jaws working open and shut a little, the feelers
> sweeping and tapping the air, one front foot lifting and setting down). Row 2: walking (6 frames, the ant's own gait: three
> legs on the ground at once, the front and back legs of one side with the middle leg of the other, then the other three,
> the body level and gliding, not bobbing like a dog). Row 3: a fast scuttle (6 frames: the body low and straight, the legs
> a blur of quick steps, the feelers swept back along the head, a trail of glittering sand kicked up behind in two of them).
> Row 4: a biting lunge (6 frames: the front of the body rising, the jaws opening wide as shears, a dart forward with the
> head low, the jaws snapping shut, the gaster curling under in the snap, back to standing). Row 5: flinching from a blow
> (2 frames: the feelers jerking back flat, the body recoiling and the legs bunching), then dying (4 frames: knocked over
> onto its side, rolling onto its back, the six legs curling up tight above it, lying still).
>
> It must not look like a spider (no eight legs, no fangs, no web, no hairy round body), a beetle (no wing cases, no
> horn), a scorpion (no claws, no stinging tail), a cockroach (no flat body, no long whips), a cartoon ant (no face, no
> big eyes, no upright stance, no smile) or anything metal: it is not made of gold, not a statue and not shiny all over;
> it is a living insect with a lacquered shell and gold dust in its fur.

## 2. and 3. The elf woman's chainmail and iron helmet (still layers)

Attach the still mannequin first, then the set's own picture named, which shows how this set's clothes are drawn and how
a thing sits on her.

<!-- paint-style: still layer -->

> The first attached picture redrawn exactly as it is, keep the background pure white: the same single figure standing in
> the same pose, pixel for pixel, the same size and the same place in the picture. The figure is a mannequin, a flat
> silhouette of a tall, slender elf woman with long pointed ears swept back, seen three-quarters from above and facing the
> lower right, in two greens only: bright green for the body and dark green for its outline and inner lines. Keep the
> mannequin exactly as it is wherever it shows: the same two flat greens, no shading, no face, no skin, no hair, no other
> colour on it. Add only one thing, worn as it would sit on a real body, in crisp pixel art exactly like the second
> attached picture (the same elf woman dressed by this game's own artist): the same big square pixels, the same dark
> outline, the same few flat shades with hard edges, the light from the upper left. Nothing on the added thing is green:
> no green tint, no green reflection, no green shadow or rim of light on it, and no white outline around it; where it
> covers the figure, the figure does not show through. Which hand is which: the figure faces the viewer, so its RIGHT hand
> is the one on the LEFT side of the picture and its LEFT hand the one on the right side. Change nothing else: not the
> pose, not the hands, not the ears, not the mannequin's greens, not the background; no ground, no shadow, no text, no
> second figure.

**The chainmail** (`chainmail`, "Chainmail"; the orcs' scrap mail and the barrow mail are drawn as it too). The second
picture is her gambeson, for how a long coat hangs on her.

<!-- paint: art_source/gemini/pilot/elf_female_top-chainmail.png | attach: art_source/gemini/pilot/elf_female_still_mannequin.png; art_source/gemini/figures/refs/elf_female_top-gambeson.png | prefix: Create an image, 9:16. | note: pilot: still layer over the mannequin -->

> [the still layer above]
>
> The thing to add: **her chainmail**, the hauberk of a sellsword who has worn it for years. A shirt of riveted iron rings
> that hangs from her shoulders to the middle of her thighs, split up the front of the skirt so she can stride, its
> **short sleeves ending just above the elbows**, the round neck close about the base of her neck (no hood of mail: the
> head and neck stay the mannequin's). At this size the rings are a fine even texture of single pixels, dull steel grey
> on darker iron, never a smooth sheet: a cool blue-grey sheen where the light from the upper left falls on her shoulders
> and the curve of her chest, darker iron in the hollows and where the mail bags at her waist. A plain **dark brown leather
> belt** with a square iron buckle cinches it at the waist, so the mail hangs heavy and a little loose over it. The hem and
> the sleeve ends are edged with **a row of brass rings, dulled and faintly green with age**, this shirt's own mark; at the
> left hip a few rings are broken and rust-brown where a blade once caught it. It drapes and weighs like iron, narrowing
> where the belt pulls it in and flaring a little at the hem. The forearms, the hands and the legs below the hem stay the
> mannequin. It must not look like scale armour, plate, a grey knitted jumper, a chain-link fence or shining silver: heavy,
> supple, worn iron mail.

**The iron helmet** (`helmet`, "Iron helmet"; every helmet of the look "helmet", the kettle hat, the sallet and the
barbute among them, borrows it until each has its own). The second picture is her hood, for how big her head is and how
headwear sits on it.

<!-- paint: art_source/gemini/pilot/elf_female_head-helmet.png | attach: art_source/gemini/pilot/elf_female_still_mannequin.png; art_source/gemini/figures/refs/elf_female_head-hood.png | prefix: Create an image, 9:16. | note: pilot: still layer over the mannequin -->

> [the still layer above]
>
> The thing to add: **her iron helmet**, a soldier's plain cap, nothing grand. A rounded skull of dark, smoky iron raised
> from one plate, sitting snug on her head and coming down to just above her brows at the front and to the nape at the
> back, with a **low ridge running over the crown from brow to nape** and a **straight iron nasal bar** hanging down over the
> bridge of her nose. A riveted band runs around the rim, its rivets single bright pixels; a pale highlight on the dome
> where the light from the upper left falls, the iron darkening to near black towards the rim; **a dent above the left
> brow, rimmed with a bright scratch**, the one mark that is this helmet's own. The rim passes above her long swept-back
> ears, which stay the mannequin's and show below it, their tips pointing back past the helmet; her face below the brow
> stays the mannequin's, the nasal bar on top of it. Nothing hangs from the helmet: no mail curtain, no plume, no horns,
> no strap across the face. It must not look like a bucket, a pot, a crown, a horned viking helmet, a knight's closed helm
> or a modern army helmet: a small, plain, battered iron cap with a nose guard.

## Painted so far

Nothing yet.
