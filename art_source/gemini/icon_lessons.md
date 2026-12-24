# What painted icons and small scenes have taught us (Gemini)

The owner, 2026-12-20: "let's fix everything that looks weird, it's gonna help improve generation of future stuff". This
file is the shared text for every prompt that asks Gemini for **icons or small scenes on a sheet** (skill and action
icons, item icons, supply icons, any grid of little pictures): read it before writing such a prompt, put its rules into the
set's shared style block, and add to it whenever a painted sheet teaches something new (CLAUDE.md, *Corrections carry
forward*). The figure sheets have their own rules (`$WEAPON_RULES` and `$GRID` in `figures_12_prompts.ps1`).

Each lesson says what went wrong, on which picture, and the words that prevent it. The words are in the style block of
`skill_pictures_1_prompts.md` (the *skill style*), ready to copy.

## 1. Headless bodies

**What happened** (the 16 skill sheets, 2026-12-20): asked for "no faces in close-up, never a whole person", Gemini painted
torsos whose collar ends in nothing: a mail shirt pulled on by nobody (Second skin), a back carrying a sack with no head
(Broad back), a captain with an empty neck (Watchful eye), a jerkin shoved by a pole (Long pole), an archer shooting at an
empty jerkin (Parting shot).

**The rule:** every body in a cell has its head, or the cell's own edge cuts it off. Either frame it so the **top edge cuts
across the chest or the shoulders** (the head is above the picture), or show the head: **behind a closed visor, a dim face
under a nasal or a hood, or from behind** (not "a face lost in shadow": lesson 7). Never a collar, a neck or a pair of shoulders with nothing above them. "No faces"
means hidden faces, not missing heads; say how each face is hidden.

## 2. Parts with nobody in them

**What happened:** empty helmets floating in a ring round a fist (Brute force), a pauldron and a cloak hanging in the air
(Rides the blow), a fist growing out of the straw (Plays to the crowd), an arm fixed straight onto a wing (Diving strike),
two arms rising from the bottom holding swords out sideways (Eyes on both sides).

**The rule:** a hand, an arm, a wing, a leg **comes in from the cell's edge**, where its body is, or belongs to a body we
see. Armour and helmets are **worn** (somebody inside, cut by an edge if need be) or **lying on the ground**, never hanging
in the air. A winged person's wings grow from the shoulder blades of a whole upper body. One person's two arms come from
one body: say where that body is (seen from above, from behind...).

## 3. Light grounds that fill the cell

**What happened:** two cells (Pack hunter, Blood trail) painted the whole cell as bright white snow; at 48 pixels among
sixty dark icons they read as blank squares.

**The rule:** the scene stands on **a small patch of ground in the middle of the plain dark charcoal background**. Snow is
a drift or a strip, water a pool, sky a band: **never a light ground, sky or water reaching the cell's edges**. Say it in
the style block, and again in any cell about snow, sky, mist, salt or water.

## 4. Directions turned round

**What happened:** "his back to the wall" came out as a knight facing the wall, seen from behind (Back to the wall); "an
enemy's back slammed against a rock" as a figure seen from behind, facing the rock (Against the wall).

**The rule:** say **where we look from and which way the chest and face point**: "seen from the front: his chest and
face-plate toward us, the wall behind him, its stones showing round his shoulders". Never rely on an idiom ("back to the
wall", "against", "faces") alone.

## 5. Symbols drawn as flat shapes

**What happened:** "a hard white sun disc above it" became a flat white circle that reads as a hole (Between fire and sun).

**The rule:** show light, heat, sound or time **by what they do to things**: glare and short hard shadows, shimmering air,
ripples, a guttering candle. No drawn sun, moon, halo or ring floating in the dark.

## 6. Creatures drifting to a common animal

**What happened:** the old dire wolf (Elder) came out as a clean grey-and-white husky, not the rust-and-soot war-beast of
the creatures' design sheet.

**The rule:** in every cell that shows a creature, **repeat its line from the design sheet** (`event_pictures_prompts.md`,
*The creatures*): its colours, its shape and its *must not look like*; "a wolf" alone gets Gemini's average wolf.

## 7. A face "lost in shadow" painted as a black hole

**What happened** (the repair sheet 17, 2026-12-21): asked for heads "in a helmet whose face is lost in shadow", Gemini
filled every open helmet with **flat solid black** (Against the wall, Long pole, Parting shot's enemy, Brute force's three
enemies, Rides the blow). On the dark charcoal ground the black reads as an empty helmet, the very fault of lesson 2.

**The rule:** never ask for a face "in shadow". Say what is **seen** in the helmet instead: **a closed visor or face-plate**
of iron with a narrow eye-slit or breathing holes, **a nasal bar over a dim face** whose nose, cheek and jaw catch a little
of the firelight, or **a mail coif and a scarf** pulled up to the eyes; or turn the head away (from behind, in profile
under a brim). The inside of a helmet is **never a flat black shape**; say so in the cell. Faces may be dim and small, but
something of a face or of the iron in front of it must be there.

## 8. Frost in a star, dust to the edges

**What happened** (the undead's sheet E, 2026-12-22): "frozen stiff in a star of white-cyan rime" came out as a **drawn
snowflake** round the boot (Grave chill), lesson 5 again; "the dust round his boots is blown back" filled the foot of the cell
with fog from edge to edge (Word of the king), lesson 3 again. Both are clear at 48 pixels and stay.

**The rule:** never name a shape for frost, light or blood to spread in ("a star", "a ring"): say what it lies on ("every
blade of grass white and stiff, thickest at the boot"). Dust and smoke are **a few small puffs at the feet**, with the plain dark
ground seen all round them.

## 9. Too many cells on a sheet

**What happened** (the orcs' sheet G, 2026-12-22, twenty cells at 5:4): it came back at 1120x895, half the size of the sixteen-cell
sheets, with thick dark dividers, a lighter grey ground, and the earth running from edge to edge of most cells. The nine-cell
sheet painted with it (H) followed every rule.

**The rule:** **sixteen cells at most, in a square**; nine for scenes with several figures. More icons go on another sheet.

## 10. The wrong one holds the thing

**What happened** (the goblin leaders' sheet J, 2026-12-22): "a knight's breastplate, worn by a man cut off at the neck, the boss's grin
mirrored in it" came out as a **goblin wearing the breastplate**; "dropping a net onto the raised hands of a small netter" as that
goblin **caught in the net**.

**The rule:** when a cell is about who has what, show **both whole, heads and all**, say which people each is of and which one never has
the thing ("a human knight, never a goblin"), and say the state the object is **not** in ("a tied bundle, never open"). No reflections that
carry the meaning, and nobody known only by a body cut off at the neck.

## 11. "The shape of a..." paints that thing

**What happened** (the goods' sheet C, 2026-12-22): "a black horn cone the shape of a big thimble" came out as a **sewing thimble**; "one
pelt draped whole over a log, the four paws hanging" as a **dead wolf** on a log.

**The rule:** never compare an icon's object to a common household thing: Gemini paints the household thing. Say its own parts and
what it grew on. A skin is **stretched flat in a frame, rolled or folded**, with no head, never draped with its paws.

## 12. "As big in the picture as..." paints a giant

**What happened** (three event pictures, 2026-12-23; the owner: "messed objects proportions"): so that small things would show in the game's narrow strip, the prompts asked for treasures "each as big in the picture as a man's
head", a spoon "as long in the picture as a man's forearm", a crow "large, exactly in the centre", all in views with whole people in them. Gemini painted a comb as big as a sitting woman, a spoon as long as a leg, a crow like a dog.

**The rule:** never give a thing's size **in the picture**; give its **true size against a hand, a foot or a face that is beside it** ("no longer than the hand next to it"). If it must be seen, **bring the eye closer** and let the
people be cut off by the frame: a still life with a bare foot in it, a face and a hand, never a whole group with a big object in front. Say in the *must not* line what it must not be larger than. The words are in the events' shared style.

## 13. What did work (keep doing it)

- One strong accent colour per cell, named in the cell, different on every cell of the sheet: the sheets read at 48 pixels.
- Small whole scenes on the dark charcoal ground, lit from the upper left, attached earlier sheets as the style: every
  sheet matched the set at the first try.
- A concrete object that carries the idea (an hourglass for speed, a thistle seed for stillness, a coin for a decision).
- A *must not look like* list naming the nearest other icon of the set.

## 14. A joke about the wrong use reads as a painter's mistake

**What happened** (the shops, 2026-12-24; the owner: "weird things"): the bowyer's prompt had a boy who "holds a crossbow the wrong way round and looks into the end of it", the leatherworker's a man "cross-legged on the cutting
table itself". Gemini painted both as asked: a crossbow aimed stock first, a big man sitting on his own counter among the goods, a customer's bare foot beside them. Nobody sees a joke in a small strip, only a mistake.

**The rule:** everybody uses things **the right way round and in the right place**; the humour comes from faces, sizes and what people think of each other, never from a misused tool. People are behind a counter, not on it. For anything with two
ends (a crossbow, a spear, a boot, an arrow) say **what is at each end, from left to right, and which end is at the body**: Gemini turns a crossbow round by itself. Never attach the wrong try to its repaint: the fault is copied. The words are in
the shops' shared style.

## 15. A plain word gets the modern thing

**What happened** (the dogs' icons and the leatherworker's shop, 2026-12-24): "a small brass-yellow whistle on a cord" came out as a **football referee's whistle**, "a leash with its loose clip" with a **modern snap hook**, "a new boot" as a
laced army boot with a thick sole.

**The rule:** for anything still made today (a whistle, a boot, a buckle, a leash, a lamp, scissors, a bottle) say **what it is made of and of what parts**, as a medieval hand would make it, and name the modern one in the *must not* line: "a whistle carved
from a hollow bone, a straight tube no longer than a finger, never a referee's round one".

## 16. A bite that only sniffs

**What happened** (the same sheet: Take the arm, To the knees): "hangs from the forearm by its jaws" came out as a dog **standing beside the arm with its nose against it**, its mouth half open in front of the sleeve.

**The rule:** say what is **inside the mouth and hidden by it**: "the forearm lies crosswise in the wide-open jaws, as far back as the corner of the mouth; the upper teeth are over it, the lower under it, and a hand's breadth of the sleeve cannot be seen because the
muzzle is round it". Then what the bite does: the sleeve pulled into folds, the arm dragged down.

**And then the hand came off** (the repaint, 2026-12-24; the owner: "the hand isn't really connected to the arm"): the dog hanging from an arm that still held an axe came out with the sleeve ending in the axe's **haft** and the glove beside it, on
nothing. In sheet C a bitten ankle came out again as a mouth **beside** a boot. **What worked** (the same sheet's fourth cell): seen **from close by**, the great head filling half the cell, the limb **level**, in from one edge, through the jaws and out on the
other side in the same straight line, with its **open, empty** hand at its end. So: one limb, one straight line, told from the edge to the fingertips, the hand holding nothing. A bitten hand that also holds a weapon is two hard things in one cell.

## 17. "Breath shows" comes out of the ears

**What happened** (the armourer's shop, 2026-12-24): "breath shows" in the cold was painted as two clouds, left and right of a man's neck.

**The rule:** leave breath out unless it matters; then give it to **one** person, in **one** small thin wisp **straight in front of the lips**, and say that there is none anywhere else.

## 18. Many small things on a sheet of pixels come out too fine

**What happened** (the world map, 2026-12-24): the mountains, hills and grounds came on their grid of 256 pixels, but the sheets of **small, made things** (the fields, the West's stones, the East's trees and things) on pixels two or three times finer.

**The rule:** say in the pixel style that **small things are made simpler, never finer** (a spoke is one whole pixel wide). If it happens anyway, do not ask from words again: shrink the sheet to the right grid by machine, attach **that** and ask for it to be
drawn again by hand (`world_map/refs/`). The fields and the stones came back right at the first try.

## 19. An animal is what its first line says it is for

**What happened** (the war hog, 2026-12-24; the owner: "It resembles too much a giant pig bred for eating"): the prompt opened with "a farm boar that grew too big and too bad-tempered to be bacon", with a swinging belly and ears like cabbage leaves, and hung the war on it afterwards as iron caps and scars. Gemini painted the bacon.

**The rule:** a fighting animal's **body** says that it fights: where the weight is, where the muscles show, how it stands just before it moves, where the eye looks. Gear, brands and scars only sign it. No joke about what else it could have been, and none of the soft words (belly, folds, floppy, creased) for a beast that should be feared.

## 20. "A winged man" gets a gargoyle

**What happened** (the fighting pit, 2026-12-24): "a dark-winged man perched on a post" came out as a naked, bald, grey gargoyle. The game's winged folk have a hawk's head, feathers and talons, and wear clothes like everybody; the prompt said none of it.

**The rule:** whoever is not human gets the whole line of their people (`event_pictures_prompts.md`, *The peoples*): size, head, clothes, and what they must not look like; for the winged and the centaurs attach `peoples/winged.png` or `peoples/centaurs.png` too.
**And do put them in now and then** (the owner, the same day: the pictures "usually only have humans"): a hand, a face or a figure of another people where it suits the cell. Where a cell has several people, they may be of several peoples. No quota; an icon about something else stays about that.
