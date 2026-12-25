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
