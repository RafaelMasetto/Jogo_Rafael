# The Chudo-Yudo: the pilot (step 46a)

The first big monster (`docs/chudo_yudo.md`): six, nine and twelve heads at the Kalinov bridge. **Two pictures first, to see whether the thing holds together**: its body, without necks, and one of its heads, without a neck. The necks between them are drawn by code (`scripts/art/neck_art.gd`), scale over scale in the hide's own colours, bending as the heads move.

| Picture | What | Then |
|---|---|---|
| `beasts/chudo_body_design` | the body: shoulders, breast, forefeet, back; **where the necks come out only stumps of collars** | `still_from_design.py` over `chudo_body`, about 200 pixels wide; its colours into `NeckArt.HIDE` |
| `beasts/chudo_biter_design` | one biter's head | the same, `chudo_biter`, about 50 wide |

Then `tools/neck_preview.gd -- OUT.png` lays them out as a battle would. If the necks sit between them as if painted, the other heads, the hand, the stump, the bridge and the animation sheets are written; if not, the design changes first. **Both are painted facing LEFT**, toward the company's bank, unlike every other creature, with the light from the upper left all the same. (The heads' stills are then turned to the right, as every figure is kept: the battle turns the enemy's back.)

<!-- paint-style: chudo design -->
> One single picture of what is described below, big, in the middle of a flat pure white background (#FFFFFF) and nothing else: no grid, no other frames, no ground, no shadow, no text, no fire, no smoke. Crisp pixel art exactly like the
> attached picture (the same big square pixels, the same thick near-black outline unbroken all round, the same few flat shades with hard edges, the light from the upper left); **use the attached picture only for that**, not for the
> animal in it, which must not appear, nor lend this one its shape, its coat or its pose. Seen from the side and a little from above, facing LEFT.
>
> **The hide, the same wherever this creature is painted**: round overlapping scales as large as a hand, **dull bottle green, moss green where the light falls, almost black-green in the folds**; along everything that hangs or lies
> underneath, broad level plates of **dirty ochre yellow like old horn**; along everything that is a back, a ridge of short dark spines. Only these colours, besides bone white for teeth, horns and claws.

## 1. The body, without its necks

<!-- paint: art_source/gemini/beasts/chudo_body_design.png | attach: art_source/gemini/beasts/boar_brown.png | prefix: Create an image, 16:9. | note: TRY THIS FIRST. The body only: no heads, no necks, just twelve round collars where they will go -->
> [the chudo design above]
>
> What is painted is **only the body of a many-headed monster, as large as a barn: it has no neck and no head in this picture, and none must be drawn**. They are added afterwards.
>
> It lies across the end of a bridge as a landslide lies across a road: **a mountain of a thing, wider than it is high, all its weight pressed forward to the left on two forefeet**, each as broad as a cartwheel, planted wide apart, with
> four blunt bone-white claws as long as swords that have gone deep into something. Between them the breast comes down like the bow of a ship, in level plates of dirty yellow horn, scratched, two of them cracked across. Behind, the back
> rises in one great hunched curve to its highest point over the shoulders, then falls away to the right, darker and darker, to haunches one hardly makes out and the root of a tail that leaves the shape low on the right; along the whole
> curve runs the ridge of spines, tallest at the top, several broken.
>
> **The shoulders, the whole upper left quarter of it, are where the necks will come out, and that is the most important part of the picture: there stand twelve round collars of thick folded hide, like the mouths of sacks turned back**,
> each as wide as a man's height, set close together in three rough rows one above another as rooks nest in a tree, the lower ones overlapping the upper; each collar's opening is turned to the left and a little up, and is **filled with
> plain flat black-green shadow**: no stump of flesh, no bone, no blood, nothing coming out. Between them the scales are worn smooth and pale from twelve necks rubbing.
>
> What has happened to it in three hundred years: on the near shoulder an old brand in the shape of a horseshoe, as large as a table; a ferryman's chain, rusted fast round the near foreleg, with one link hanging; in the folds behind the
> foreleg swallows have built three small mud nests; and moss grows along the top of the back, with one thin birch sapling in it.
>
> It must not look like: a dragon with wings (it has none); a dinosaur, a tortoise or a snail with a shell; a heap of snakes; the Lernaean hydra of a Greek vase; a body with wounds or cut-off necks; a face hidden anywhere in it; a rock;
> anything cute, bright or glossy.

## 2. A biter's head, without its neck

<!-- paint: art_source/gemini/beasts/chudo_biter_design.png | attach: art_source/gemini/beasts/boar_brown.png; art_source/gemini/beasts/chudo_body_design.jpeg | prefix: Create an image, square 1:1. | note: one head, cut off cleanly behind the skull; paint after the body, whose hide it shares -->
> [the chudo design above]
>
> The second attached picture is the body this belongs to: **take its colours and its scales from it, exactly**, and nothing else.
>
> What is painted is **one head of a many-headed monster, and nothing but the head: it ends just behind the skull in a clean, straight, upright edge as wide as the back of the head**, where a neck will be set on afterwards. No neck, no
> stump, no blood, no ragged edge there: the scales simply stop.
>
> It is one of its **biters: a head made for nothing but closing**. As large as a horse's body, wedge-shaped, twice as long as it is high, **flat on top like an anvil**, the muzzle blunt and square; the great knots of muscle that shut it
> stand out behind the eye like two loaves. **The mouth is open by the width of a man**, and inside it is dark wine red. The teeth do not match: above, a row of long bone-white pegs, crooked, one missing, one grown out through the lip;
> below, short broad ones like a horse's, worn flat with chewing. From the lower jaw hangs a beard of three fleshy ochre wattles. The eye is small for so great a thing, set high and far forward, **amber, with a pupil like a goat's, a
> level bar**, and what is in it is not rage but appetite. Two short horns of grey bone sweep back from the brow, the near one sawn off flat, long ago, with a copper ring hammered round the stump.
>
> What belongs to it alone: **between two of its lower teeth is wedged a boot**, a good one, with a spur.
>
> It must not look like: a dragon's head on a coat of arms; a crocodile, a snake, a dinosaur, a dog; a skull; a head on a neck; a severed head, with blood or a tongue hanging out; anything noble, beautiful or clever: that is another
> head's.

# The other heads, and the hand (2026-12-26, the pilot holds)

The body and the biter stand in the game, and the necks sit between them as if painted. Seven more pictures: a head each of two other looks for the biter, three for the burning head, the old head, and the hand. **Any order, but each kind's first before its looks** (`chudo_burner` before the crested and the cracked one, which attach it).
All face LEFT and end behind in the same clean upright edge, where the neck (the hand's arm) is set on by code.

| Picture | What | At a glance, 50 pixels wide |
|---|---|---|
| `chudo_biter_horned_design` | a biter, the ram | two great curled horns of pale bone |
| `chudo_biter_scarred_design` | a biter, the blind one | a white eye, a pale scar across it, half a lip |
| `chudo_burner_design` | the burning head | long, narrow, black with soot to the eyes, an orange light behind the teeth, mouth nearly shut |
| `chudo_burner_crested_design` | a burner, the crested one | a tall torn sail of skin over the brow, scorched at the edge |
| `chudo_burner_cracked_design` | a burner, the cracked one | glowing cracks all over the cheek, like cooling coals |
| `chudo_old_head_design` | the old head | lichen grey, mouth shut, a long white beard, one wide pale blue eye |
| `chudo_hand_design` | the hand with the fiery finger | roots of fingers, and one held out with a candle's flame on it |

**When they are in** (Claude): `python tools/still_from_design.py art_source/gemini/beasts/<name>_design.jpeg art_source/pixellab/beasts/<name>/east.png HEIGHT`, turned to face right as every figure is kept, about 50 pixels wide (the hand 60); `tools/import_beasts.gd`; its line out of `tools/draw_chudo_yudo.py`, which would paint over it; then `--chudo=1` to `3`. The old head's neck and the hand's arm may want a paler hide in `NeckArt.draw`.
Then the stump, the bridge and the animation sheets.

## 3. A biter: the ram

<!-- paint: art_source/gemini/beasts/chudo_biter_horned_design.png | attach: art_source/gemini/beasts/boar_brown.png; art_source/gemini/beasts/chudo_biter_design.jpeg | prefix: Create an image, square 1:1. | note: a second biter: the same kind of head, another animal: two great ram's horns. One head, cut off cleanly behind -->
> [the chudo design above]
>
> The second attached picture is another head of the same monster: **take from it the colours, the scales, the ochre plates of the throat, and the way it ends behind, in one clean edge**. This is its brother, not its copy: another skull, another mouth, another temper.
>
> What is painted is **one head of a many-headed monster, and nothing but the head**: it ends just behind the skull in the same clean, straight, upright edge as wide as the back of the head. No neck, no stump, no blood.
>
> This one **strikes before it bites: it is a battering ram**. The head is short, high and thick, almost as high as it is long, carried low, the brow pushed forward like a gate. **From the brow grow two enormous horns of pale bone, as thick at the root as a man's waist, ridged like a ram's; the near one curls back over the skull, down behind the eye and forward again past the hinge of the jaw, one whole turn**, its tip pointing at the viewer's left; it is the largest thing in the picture, a third of the whole head, and stands clear of the green in broad, light, simple shapes. Of the far horn only the arch is seen behind the crown. Where the two meet over the brow they have grown together into one scarred boss of bone, flattened by what it has run against, with a long crack in it, and in the crack is wedged a splinter of a painted door.
> The muzzle is short and wrinkled like a mastiff's, the nostril wide open. The mouth is a hand's breadth open, no more, and **shows only the lower teeth, four short thick tusks that stand up outside the lip**; the upper lip hangs over the rest. Under the chin no wattles but one heavy double fold of ochre hide. The eye sits deep in the shadow under the boss, small, **amber with a level black bar for a pupil**, and looks up from below, as a bull looks before it runs.
>
> What belongs to it alone, besides the horns: **round the near horn hangs a farmer's broken fence, one rail and a loop of willow**, as a drunk wears a wreath.
>
> It must not look like: the attached head with horns stuck on; a goat, a sheep or a real ram (no wool, no soft nose); a demon or a devil's head; a dragon on a coat of arms; a triceratops; a helmet; a head on a neck; anything noble.

## 4. A biter: the blind one

<!-- paint: art_source/gemini/beasts/chudo_biter_scarred_design.png | attach: art_source/gemini/beasts/boar_brown.png; art_source/gemini/beasts/chudo_biter_design.jpeg | prefix: Create an image, square 1:1. | note: a third biter: lean, one white eye, a pale scar, half its lip gone. Old scars only, no blood -->
> [the chudo design above]
>
> The second attached picture is another head of the same monster: **take from it the colours, the scales, the ochre plates of the throat, and the way it ends behind, in one clean edge**. This is its brother, not its copy: another skull, another mouth, another temper.
>
> What is painted is **one head of a many-headed monster, and nothing but the head**: it ends just behind the skull in the same clean, straight, upright edge as wide as the back of the head. No neck, no stump, no blood.
>
> This one has been in every fight there ever was at that bridge and has won most of them. It is **lean and long, twice as long as it is high, all bone and sinew, the scales worn thin**, the cheek sunk in below the eye, the jaw muscle standing out like a rope. **Across the near side of the face runs one old scar as broad as a hand, pale as tallow**, from the crown, through the eye, down to the corner of the mouth: no scales have grown on it again. **The eye in its path is blind: a large round ball, milk white, no pupil**, wide open. It hears instead: behind the eye the ear is a wide dark slit with a torn frill of skin standing up round it, turned forward.
> **The upper lip is gone along half its length**, long healed, so that there the teeth are always seen, gum and all: a crooked row of narrow bone-white teeth, long and short, standing in every direction; the jaws are open by the length of an arm and set a little askew, the lower one shifted toward us, because it was broken once. From the chin hangs one single ragged ochre wattle. Of the horns one is left, thin, straight, swept back; the other is a low worn knob.
>
> What belongs to it alone: **in the thick of the cheek, below the scar, sticks the rusted head of a boar spear with a hand's breadth of broken shaft**, and the hide has long since grown up round it as a tree grows round a nail.
>
> It must not look like: the attached head with a scar drawn on it; a zombie, a rotting or a skinned head; a crocodile, a snake or a wolf; a fresh wound, blood, red flesh; a pirate; a head on a neck; anything pitiful.

## 5. The burning head

<!-- paint: art_source/gemini/beasts/chudo_burner_design.png | attach: art_source/gemini/beasts/boar_brown.png; art_source/gemini/beasts/chudo_body_design.jpeg | prefix: Create an image, square 1:1. | note: a new kind of head: long, narrow, black with soot, the fire only behind its teeth. No flames outside the mouth. Paint before its two brothers below -->
> [the chudo design above]
>
> The second attached picture is the body this belongs to: **take its colours and its scales from it, exactly**, and nothing else. One thing differs from what is said above: this head has a **light inside its mouth**. It is painted as flat patches of orange and pale yellow, with hard edges, **inside the outline of the head**: no flame, no spark, no smoke and no glow outside it.
>
> What is painted is **one head of a many-headed monster, and nothing but the head**: it ends just behind the skull in a clean, straight, upright edge as wide as the back of the head, where a neck will be set on afterwards. No neck, no stump, no blood.
>
> It is one of those that breathe fire: **a head like a blacksmith's bellows with a long nozzle**. Behind it is broad and deep, the cheek and the throat blown up round and tight, the scales on them pulled apart so that thin ochre skin shows between; from there it narrows quickly forward into **a long, slender, straight muzzle, twice as long as the rest, like a heron's bill made of iron**, slightly bent down at its end. **From the tip of the muzzle to just before the eye everything is black with soot**, dull, cracked in small squares like the wall of a chimney, with an edge as ragged as spilt ink against the green; the nostrils, two upright slits far in front, have a **red rim that glows**.
> **The mouth is nearly shut**, open by the breadth of two fingers along its whole length, and all along that line, behind a row of small, even, close-set teeth, **there is fire: a long streak of orange, almost white-yellow at the back**, as one sees it through the bars of a stove; the teeth stand black before it. The eye is long and narrow, **pale yellow, its bar of a pupil almost closed**, half shut against its own heat, and wet: a black streak of old tears runs down from it through the soot. No horns: over each eye only a short thick ridge of scales burnt blunt.
>
> What belongs to it alone: **under the chin, where in the others wattles hang, a row of stalactites of black slag**, five of them, as long as a forearm, the longest in front, with one dull red drop at its tip.
>
> It must not look like: the biting heads of this monster (no open jaws, no big teeth, no blunt snout); a dragon spewing flames; a crocodile or a gharial; a crow's or a plague doctor's beak; a skull; a jack-o'-lantern; a machine with rivets; anything shining, golden or cheerful.

## 6. A burning head: the crested one

<!-- paint: art_source/gemini/beasts/chudo_burner_crested_design.png | attach: art_source/gemini/beasts/boar_brown.png; art_source/gemini/beasts/chudo_burner_design.jpeg | prefix: Create an image, square 1:1. | note: a second burning head, with a tall torn crest. The head smaller in the picture than the last, so that the whole crest has room -->
> [the chudo design above]
>
> The second attached picture is another burning head of the same monster: **take from it the colours, the soot, the way the fire is painted (flat patches of orange and pale yellow inside the outline only, none outside), and the clean edge behind**. This is its brother, not its copy.
>
> What is painted is **one head of a many-headed monster, and nothing but the head**: it ends just behind the skull in the same clean, straight, upright edge. No neck, no stump, no blood. The head fills the lower two thirds of the picture, and what stands on it the upper third: nothing is cut off by the picture's edge.
>
> This one is **vain, and shows it**. **From between the eyes to the back of the skull stands a crest as high as the head itself: a sail of thin, dull ochre-green skin stretched between seven long dark spines**, spread like the fin of a perch or a fan held up in anger; the spines lean back, the third the longest, the last two broken short. The skin between them has burnt through in four or five ragged holes, through which one sees the white behind, and **its whole upper edge is scorched black and curled like burnt paper**. It is the first thing one sees, a great jagged triangle over a narrow head.
> The head itself is carried high and drawn back, the chin on the throat like a bridling horse's; the muzzle long, slender and sooty to the eye like its brother's, but **bent upward at the tip, and the mouth shut altogether in front and open only at the corner, near the cheek, where a tongue-shaped patch of orange light shows between the back teeth**. The throat below is swollen as round as a kettle, and through the stretched skin between its scales the fire shines in three or four thin orange lines. The eye is wide open, pale yellow, round, looking down its nose at whoever stands before it.
>
> What belongs to it alone, besides the crest: **on one of the spines, stuck there like a letter on a nail, hangs a scorched straw hat**.
>
> It must not look like: the attached head with a fin stuck on; a cockerel, a cockatoo or a parrot; a dinosaur with a sail; a frilled lizard; a mohawk or a helmet's plume; a dragon spewing flames; anything gaudy: the crest is dirty, thin and torn.

## 7. A burning head: the cracked one

<!-- paint: art_source/gemini/beasts/chudo_burner_cracked_design.png | attach: art_source/gemini/beasts/boar_brown.png; art_source/gemini/beasts/chudo_burner_design.jpeg | prefix: Create an image, square 1:1. | note: a third burning head, cracked like a log in the embers. The light only in the cracks and the mouth, none outside the outline -->
> [the chudo design above]
>
> The second attached picture is another burning head of the same monster: **take from it the colours, the soot, the way the fire is painted (flat patches of orange and pale yellow inside the outline only, none outside), and the clean edge behind**. This is its brother, not its copy.
>
> What is painted is **one head of a many-headed monster, and nothing but the head**: it ends just behind the skull in the same clean, straight, upright edge. No neck, no stump, no blood.
>
> This one has **swallowed its own fire once too often, and it is burning out from within, like a log that keeps its shape in the embers**. The head is heavy and drooping, shorter than its brother's, the muzzle thick and blunt at the end where a piece of it has broken off. **Two thirds of it, from the nose to far behind the eye, are charred to coal-black and dark grey plates like the bark of a burnt pine; only at the back, near the clean edge, are the scales still green. Between the plates run the cracks: seven or eight of them, broad and forked like lightning or like a river seen from a mountain, bright orange, pale yellow where they meet**, the widest from the corner of the mouth across the whole cheek and up behind the eye. They are bold, simple lines, two or three of the big square pixels wide, that can be seen from far away.
> The lower jaw hangs down, too tired to close: the mouth is open by an arm's length, toothless in front, with only three blackened stumps, and inside it is all one even dull orange like an oven one has left open. The eye on this side has burnt out: **where it was is a round hole with a small steady yellow light in it, like a lamp in a window**. One ear-frill is a few curled black shreds. Flakes of grey ash cling along the brow and the bridge of the nose like the first snow.
>
> What belongs to it alone: **on the cooler, green part of the head, just before the clean edge, a wood-hen has scraped herself a hollow between two scales and left three speckled eggs in it**: it is always warm there.
>
> It must not look like: the attached head with lines drawn on it; a lava monster or a rock golem; a jack-o'-lantern; a skull; a dragon spewing flames; an open wound; anything raging or strong: it is slow, hot and nearly done.

## 8. The old head

<!-- paint: art_source/gemini/beasts/chudo_old_head_design.png | attach: art_source/gemini/beasts/boar_brown.png; art_source/gemini/beasts/chudo_body_design.jpeg | prefix: Create an image, square 1:1. | note: the one that thinks: grey, mouth shut, a long white beard, one pale blue eye. The beard hangs down whole inside the picture -->
> [the chudo design above]
>
> The second attached picture is the body this belongs to: **take from it only the shape and size of its scales and its ochre plates**. This head is far older than the rest, and its colours are the exception to what is said above: **the green has faded to the grey of lichen on a gravestone, pale ash grey where the light falls, with bottle green left only in the folds and at the back edge**; beard and brows are a dirty white.
>
> What is painted is **one head of a many-headed monster, and nothing but the head**: it ends just behind the skull in a clean, straight, upright edge as wide as the back of the head, where a neck will be set on afterwards. No neck, no stump, no blood. The head fills the upper two thirds of the picture, and its beard hangs down into the lower third, whole.
>
> **This is the one that thinks for the others. It has not bitten anybody in a hundred years; it has them bitten.** The skull is high and narrow, domed at the back; the skin has grown too large for it and hangs in folds, over the brow, under the eye, along the jaw, like an old hound's; the scales have fallen out in patches, and the bare skin there is thin and spotted. The muzzle is long, fine and a little hooked at its end like an old man's nose. **The mouth is shut, and its long lip runs back and up to the cheek in the smallest of smiles**, one single long yellow tooth resting on the lower lip.
> **The eye is the largest of all this monster's, round, wide open, clear pale blue with a black level bar, awake, and it looks straight at us**, as somebody looks who has just remembered our name. Over it stands a tuft of long white bristles like an owl's brow. **From the chin and all along the jaw hangs its beard: seven or eight thick strands of white, as long as the head is high, matted like wet wool, moss-green at the tips**, and it has been combed. Three thin horns, each forked at the end like a twig, lie back flat along the skull.
>
> What belongs to it alone: **knotted into the strands of the beard, as other people keep letters, hang small things that had owners: a child's wooden whistle, a wedding ring, a pewter button, the key of a house**, four in all, each no larger than a thumb, dark against the white.
>
> It must not look like: the biting or the burning heads of this monster; a kindly wizard, a wise dragon of a children's book, a Chinese dragon; a goat; a skull or a corpse; a ghost; anything roaring, or with its mouth open. It is polite, and that is the worst of it.

## 9. The hand with the fiery finger

<!-- paint: art_source/gemini/beasts/chudo_hand_design.png | attach: art_source/gemini/beasts/boar_brown.png; art_source/gemini/beasts/chudo_body_design.jpeg | prefix: Create an image, 16:9. | note: the hand alone, cut off cleanly at the wrist on the right. Exactly five fingers: four like roots, the forefinger with a small candle flame. No blood -->
> [the chudo design above]
>
> The second attached picture is the body this belongs to: **take its colours and its scales from it, exactly**, and nothing else. One thing differs from what is said above: **on the tip of one finger there is a small flame**. It is painted as pixel art like the rest, flat patches of orange, yellow and near white with hard edges and a thin dark outline of its own: no sparks, no smoke, no glow round it.
>
> What is painted is **one hand of a monster as large as a barn, and nothing but the hand**: it lies on its side of the picture as if it had come over the edge of a bridge, and **ends on the right, behind the wrist, in a clean, straight, upright edge**, where an arm will be set on afterwards. No arm, no stump, no blood, no ragged edge there.
>
> It is as wide as a cart and rests on the ground, seen from the side and a little from above, the palm down, the back of it a low hill of round overlapping scales, black-green, moss green on the knuckles, with veins as thick as ropes; along its under side level plates of dirty ochre horn. **It has exactly five fingers. Four of them are like the roots of an old oak: knotted, crooked, of different lengths, with too many joints**, black-green, mud dried in their cracks, each ending in a short blunt claw of bone, worn round; three stand on their tips in front like the legs of something that waits, pressed a little into the ground, and the fourth, the thumb, is folded under.
> **The fifth, the forefinger, is another matter.** It is held out straight to the left and a little up, away from all the others, well clear of them, longer by half than any, and careful as the finger of somebody who snuffs a candle. It has no claw. **From its middle joint on, the hide goes over from green into dark red, then into orange like iron in the forge, and on its tip stands one small, steady, pointed flame, no larger than the nail would be**, yellow with a white heart. The flame has not eaten it.
>
> What belongs to it alone, besides the finger: **round the wrist, just before the clean edge, a bracelet it has made for itself: seven horse bells, green with age, on a ship's rope**; and on the back of the hand lies a dead leaf that nobody has brushed away.
>
> It must not look like: a human hand painted green, a zombie's hand from a grave, a glove; a dragon's or an eagle's claw; a spider or a crab; a fist; a torch with a hand; a hand on an arm; more or fewer than five fingers. It is old and patient, and does with one finger what a mother does who strokes a forehead.
