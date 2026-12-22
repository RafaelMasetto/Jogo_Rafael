# Event pictures: Gemini prompts (step 15f, the plan's 14c), batches 1 to 4

A painted picture at the top of each event's window (`docs/events.md`, *Pictures*). The owner paints them in
Gemini by hand with these prompts (the rule in `CLAUDE.md`); Claude crops, shrinks and places them in the window.
Until an event has its own, the window shows a stand-in (the main menu's backdrop).

The second scenes of the events that need more than one picture are in `event_pictures_scenes_prompts.md` (batch 7).

Batch 1: the twelve events already in the game (`docs/event_texts.md`, batch 1). The next batches come with their
events (15c, 15d, 15e).

## Start with a small test (three pictures)

The look is the one settled by the places of step 14b, so this test only checks how a scene sits in the event
window's strip. Paint these three first, one of each kind of scene:

1. `road_man_in_ditch` (a road at dusk),
2. `camp_wolves` (night, firelight),
3. `tavern_bully` (an inside, a crowd).

Then the rest in any order.

## Where the pictures go

Save each as a PNG or JPEG, at the size Gemini gives, in `art_source/gemini/event_pictures/`, named after the
event (`road_man_in_ditch.jpeg`, `town_fair.png`...). Several tries of one: `town_fair_2.png`...

## Tips for Gemini

- Ask for a **wide 16:9 picture**. The event window shows a **wide strip** of it (about 3:1 to 4:1), so the
  prompts keep the scene in the middle band: the top and the bottom will be cropped. Faces and hands that matter
  belong in the middle.
- Give Gemini **one of the places' pictures you kept** (`art_source/gemini/places/tavern.jpeg` for the insides
  and night scenes, `encounter_bandits.jpeg` for the outdoors) and say *"in exactly the same painting style,
  palette and light as this picture"*: events and places then look like one game.
- If it writes words, letters or signs, answer: *"The same picture with no text, letters or signs anywhere."*
- The company's members can be of any race and either sex, so the mercenaries in these scenes stay plain:
  hooded, from behind, or half in shadow, never a hero in the middle.
- **Every prompt here is written out in full** (the owner's rule, `CLAUDE.md`): each picture should be splendid,
  creative and unlike every other in the game, and only detail gets that from Gemini. The first prompts of batches
  1 to 4 were short; the creatures' are the model to follow for every new one.
- **A creature is painted from its line in the design sheet below**, never from "a pale figure": give Gemini
  its silhouette, skin, colours and object, and its *must not look like* line. If it comes out like another
  creature, answer: *"The same picture, but the creature must look like this: [its line]. It must not look like
  [its Never]."*

## The style (the same at the start of every prompt)

> A wide 16:9 painted illustration for a grim, low-fantasy mercenary game. Painted style: detailed but
> restrained, clear shapes, visible brushwork, a clear light side and shadow side, deep shadows. Dark, muted,
> weathered colours: soot, mud, dark timber, wet grey stone, worn iron, dull brass; deep red only for blood.
> Cold overcast daylight unless the scene says firelight. Grim, bleak, weathered, muddy, crooked, sagging, cold;
> nothing lush, bright, cheerful or heroic. A plain, worn medieval world with a little folklore, no high magic.
> Keep the main subject in the middle band of the picture, with calm sky or ground above and below it that
> can be cropped away. No text, no letters, no signs with writing, no borders, no frames, no interface. Any
> banners or flags are plain undyed cloth with no emblem.
## The creatures: a design sheet (read before painting any of them)

The first paintings of the Nøkk, the Alp, the Banshee and the Wild Hunt all came out as **the same creature**: a
gaunt, grey-skinned, starved humanoid with lank pale hair. Gemini falls back on that "pale ghoul" whenever a prompt
says only *pale figure* or *grey shape*. So each creature below has its own silhouette, size, skin, colours and
one object that belongs to it alone, and each prompt names what it must **not** look like. When a new creature
comes, it gets an entry here first, and its silhouette must not match any other's.

| Creature | Silhouette and size | Skin and body | Colours | Its own object | Never |
|---|---|---|---|---|---|
| **Nøkk** (North, the ford) | a handsome young man, life-size, upright on a rock, half in the water | smooth and **beautiful**, healthy, faintly blue-green and wet like a fish's flank; long black hair full of green river-weed; webbed fingers; from the knees down he is the dark water itself | cold teal, black-green, silver water | a **dark old fiddle** strung with what looks like his own hair; in the water below him, the reflection of a **white horse** | gaunt, starved, bony, grey, old, ugly, a ghoul |
| **Alp** (Heartlands, a sleeper's chest) | **squat and heavy**, the size of a three-year-old child but dense as a sack of stones; round-bellied, hunched, sitting | warty, hairy, **brown like a toad**, thick neck, flat wide face, lipless grin, tiny black eyes, stubby clawed fingers | earthy brown and ochre in red firelight | a battered **floppy white felt cap** (the Alp's hat, of the old tales), bright against the dark | thin, tall, long-limbed, grey, pale, a goblin, a ghoul |
| **Leshy** (East, the forest) | a gaunt **giant of bark and roots**, twice a man's height, standing among trunks | grey bark, root sinews, moss beard, a crown of bare branches | grey-green, moss, mist | twig fingers on two trunks, small green eyes | *(the second painting is right; keep it)* |
| **Banshee** (West, the battlefield) | a **tall, upright woman**, still and veiled, standing above the field, her feet hidden in mist | not starved: a pale, sorrowful, ageless face, eyes **red-rimmed from weeping**, long straight **silver hair** to her knees | a **dark green gown** under a long **grey hooded cloak**, silver hair, moonlight | a **silver comb** in one hand, drawn through her hair as she keens | crouched, ragged, clawing, screaming like a hag, a ghoul, grey skin |
| **Dire wolf** (the late wolf packs, step 23d; a battle figure, PixelLab) | a wolf **as tall at the shoulder as a man's chest**, hulking in front and low behind, short thick neck, a **massive blunt head** with a heavy underslung jaw | coarse fur **scorched rust-brown going to soot black** on the legs; **old bone-white scars**: three claw scars raked across the flank, one across the muzzle, a notch torn from one ear | rust, soot, dark brown, **amber eyes** | **a heavy dark mane over the neck and shoulders, almost a lion's**, that bristles when it snarls (the owner, 2026-12-14: the first picture's spear shaft dropped, "it had no place in the design"); its other looks: a tawny old one with a black mane and a blind eye, a pale winter one with an iron-grey mane | the warg (dark grey, lean, long fangs), a werewolf on two legs, a hellhound with fire, any wolf of the packs merely made bigger |
| **Spitting spider** (the late broods, step 23d; a battle figure, PixelLab) | **long thin jointed legs** that hold a small body **high off the ground**, like a harvestman, the abdomen swollen behind | **bone-white** carapace banded with black, the abdomen **swollen and half see-through**, its **sickly yellow-green venom sacs** showing inside | bone white, black bands, poison yellow-green | a **thread of green venom** hanging from its fangs, a drop about to fall | the brown hairy skull-backed broodmother, the round black or cave spiders, a scorpion, anything glowing like magic |
| **Spiderling** (the broodmother's young, step 38; a battle figure) | **the size of a cat**, all legs: a tiny body on **legs twice too long for it**, bobbing high and jerky like a crane fly's, the abdomen a **big smooth pale egg** behind, bigger than the rest of it (so painted, 2026-12-21, and kept) | **brown and fuzzy**, softer and lighter than its mother, the hairs sticking out like thistledown; a cluster of **glossy black bead eyes** too big for its head; no skull pattern yet | warm tan going to dark brown at the joints, the egg cream and butter yellow, black eyes | a **single white silk thread trailing behind it** back to where it came from, as if still tied to its mother; **specks of torn egg-sac silk** stuck to its legs | the black, cave or red-striped spiders made small, the spitting spider, a tick, a crab, anything cute or cartoon-like, a grown spider merely shrunk |
| **Wild boar** (the sounders, step 26; every temperate region; a battle figure) | **a wedge**: low and long, the weight all in the front, a shoulder **higher than the hips**, short thin legs, a long straight snout; the size of a big dog, heavier | coarse **bristles**, longer along the spine in a crest that stands up when it charges; small dark eyes; mud caked on the legs and belly from the wallow | dark earth brown, grey-black mud, the white of the tusks | **short white tusks curving up and out of the lower jaw**, and the **crest of bristles** raised along its back; its other looks: a black forest boar, a grizzled old one with silver-tipped bristles, a red-ginger one with a pale snout | a pink farm pig, a warthog, a bear, a wolf, a cartoon pig, anything with horns |
| **Great boar** (the sounder's leader, step 26) | the wild boar's wedge **as big as a pony**, a **hump of muscle over the shoulders**, its head carried low like a ram | thick hide **plated with dried grey mud and pine resin** over the shoulders and flanks, cracked like old armour (boars rub on resin trees); a torn ear; small **red-rimmed eyes** | brown-black, the **ash grey of the dried mud plates**, amber resin, yellowed tusks | **tusks as long as daggers**, curving up past the snout, and the **cracked mud-and-resin plates** over its shoulders; its other look: a black one with a long white scar down its snout | the wild boar merely bigger, a rhinoceros, a bull, an armoured war-pig with gear |
| **Razorback** (the late sounders, step 26; the gloson and Twrch Trwyth of the lore) | a monstrous boar, its shoulder **as high as a man's chest**, a mountain of a hump, a short thick neck, a huge long head | slate-grey hide, bald and scarred where the bristles are gone; along the whole spine a **ridge of long stiff bristles like a row of iron-grey blades**, stained rust-red at the tips | slate grey, black, rust red, **old yellowed ivory** | **two pairs of tusks**, the lower ones grown so long they **curl back into almost full rings**; the **razor ridge** on its back; its other look: **the white boar** of the Celtic tales, a bone-white razorback with red ears and pale pink eyes, that leads hunters off into the mist | the great boar merely bigger, a dinosaur, a triceratops, a rhinoceros, a demon pig with fire or glowing eyes, the dire wolf's mane |
| **Gold ant** (the broods, step 29; the myrmekes of Herodotus, the South and the Desert; a battle figure) | **an ant as big as a fox**, low and long, seen from the side: a big round **gaster** behind, a pinched waist, a narrow thorax, a **broad wedge of a head** carried forward, six thin jointed legs splayed wide, two elbowed **feelers** always moving | a **hard, glossy shell**, lacquered like a beetle's, with a **fringe of short tawny hairs** at the joints (the old writers said their skins were sold as furs); tiny clustered black eyes; small scissor jaws | dark **amber-brown** shell going to black at the joints, **gold dust caught in every seam and hair**, glinting; its other look: a **rust-red** one with black legs | **gold**: grains of it caught in its hairs and stuck to its jaws, and a **nugget held in its mandibles** like a crumb; behind it, a trail of glittering sand | the spiders (no eight legs, no fangs, no web), a beetle, a scorpion, a cockroach, a cartoon ant, anything shiny like metal or a statue |
| **Gold-ant soldier** (the broods, step 29) | the worker's shape **as big as a large dog**, but with a **head as big as its gaster**, square and heavy like a helmet, set on a short thick neck; it stands higher, its front legs braced | the same lacquered shell, **thicker and dull**, scratched and chipped like old armour plate; a ridge across the top of the head; small **red eyes** | **near-black brown**, the **gold dust** only along the jaws and the head's ridge, the red of the eyes | **mandibles as long as a forearm**, curved and **hooked at the tips**, with a row of teeth along the inside, **closed on a torn piece of leather and a broken spear shaft**; they lock and do not let go | the worker merely bigger, a stag beetle with antler jaws, a crab, a mantis, the spitting spider |
| **Gold-ant queen** (the strong broods, step 29) | **a third bigger than a soldier**, long rather than tall: an enormous **swollen gaster**, as big as a barrel, dragging close to the ground, a small head, short legs straining under the weight; **wings worn to stumps**, two pairs of torn glassy wings folded on her back | the shell **gilded** all over by a lifetime underground in gold-bearing sand, the gaster **banded** in bright gold and dark brown like a great striped cask, its skin stretched thin and shining; heavy, slow, soft at the waist | **burnished gold** bands, dark bronze, the smoky glass of the wing stumps | the **gold**: her gaster ringed with **bands of gold** as if hooped, gold dust falling from her as she moves, and the **torn glassy wings** on her back | a wasp, a bee, a termite queen like a white grub, a spider's egg sac, a dragon, anything that flies |
| **Wild Hunt** (Heartlands, the sky) | a **charge of horsemen** across the storm, led by one huge rider | the riders are dead hunters in rotted furs and old hunting finery, faces in shadow under hoods and hats, never gaunt grey faces with white hair | storm black, **smoky orange torchlight**, the black hounds' **ember-red eyes** | the leader: a one-eyed old huntsman in a **wide-brimmed hat** and a long dark cloak, a **spear** raised, on a huge **black eight-legged horse** (the repaint gave him four legs: kept, it reads well); the riders' **burning torches** and hunting horns; **black hounds** | white horses, white-haired ghosts, a grey misty blur |

## On the road (3)

**`road_broken_axle`**
> [the style above]
>
> A merchant's covered cart tilted in the mud of a narrow forest road, one wheel lying flat beside its cracked
> axle, sacks and a small chest spilling from the back. A thin, nervous merchant with ink-stained fingers stands
> beside it, his mule tied to a tree, both looking warily towards the viewer. Dark trees close on both sides,
> deep wheel ruts full of water, overcast light.

**`road_fresh_tracks`**
> [the style above]
>
> A muddy forest path seen from low down, close to the ground: the deep hoofprints of a great stag cross it, and
> among them, half on top of one, the fresh print of a man's boot. Wet ferns and roots on both sides, the path
> running off into the trees, pale morning mist between the trunks.

**`road_man_in_ditch`** (test)
> [the style above]
>
> A wounded man lying in a muddy roadside ditch, his shirt dark with blood, one hand raised weakly towards the
> viewer; his face pale and frightened. Beside him the road bends away into a dark wood. Dusk: the last cold grey
> light behind the trees, the ditch in deep shadow.

## At camp (3)

**`camp_wolves`** (test)
> [the style above]
>
> Night in a dark pine forest with a thin crust of snow. A campfire seen from outside its circle of light, from
> the darkness: sleeping shapes rolled in blankets around it, packs and spears stacked, one sentry nodding. In
> the foreground, at the edge of the dark, the shapes of grey wolves crouching between the trunks, their eyes
> catching the firelight. Warm orange firelight in the middle, cold blue darkness around it.

**`camp_old_stories`**
> [the style above]
>
> A grizzled old mercenary with a scarred face sitting by a campfire at night, his hands raised and shaping a
> shield wall in the air as he talks; two young recruits in worn quilted jackets listen across the fire, wide-eyed.
> Shields and a spear propped against a log, a pot over the fire, dark trees behind. Warm firelight on the faces,
> deep shadows.

**`camp_stranger_at_fire`**
> [the style above]
>
> An old woman in a patched, hooded cloak sitting at a mercenaries' campfire at night, her lined face lit from
> below by the flames, one bony hand pointing off into the dark hills; hooded mercenaries around the fire turn to
> look where she points. Behind them, bare low hills under a cold night sky with a thin moon. Firelight and deep
> shadows, a little uncanny.

## Entering a settlement (3)

**`town_beggar_child`**
> [the style above]
>
> A thin barefoot child in rags standing at a town gate, holding out a cupped hand, looking up silently. In the
> foreground, close to the viewer and cut by the edge of the picture, a mercenary's muddy boots and the tip of a
> scabbard. Behind the child, the gate's dark stone arch and a busy muddy street: townsfolk, a cart, dark
> half-timbered houses. Overcast light.

**`tavern_bully`** (test)
> [the style above]
>
> Inside a crowded, smoky tavern lit by firelight: a huge, heavy man in a leather apron looming over a seated
> mercenary at a rough table, ale spilled across the table and dripping to the floor; the mercenary seen half
> from behind, still sitting. The other drinkers on the benches turning to watch, some grinning, some wary. Dark
> timber beams, a hearth fire behind, warm firelight and deep shadows.

**`town_fair`**
> [the style above]
>
> A muddy town square on fair day: stalls with patched awnings, strings of faded cloth pennants between the
> houses, an archery butt of straw at one end with a few arrows in it, and a wrestling ring of straw bales where
> two men grapple. A crowd of townsfolk in faded dyed cloth, dark half-timbered houses around the square,
> overcast sky. Busy, but worn and poor, not cheerful.

## After a battle (3)

**`battle_dying_enemy`**
> [the style above]
>
> A battlefield at evening: a wounded raider lying on his back in trampled grass, one hand gripping a mercenary's
> boot, looking up; the mercenary stands over him, seen from behind, the sword lowered. Fallen bodies and dropped
> shields around, crows on a broken cart nearby. Low cold evening light, long shadows, smoke on the horizon.

**`battle_villagers_strip`**
> [the style above]
>
> Ragged villagers with sacks creeping among the fallen on a misty field after a battle: a woman pulling the boots
> off a dead raider, a man lifting a helmet, a child carrying a bundle of belts. On a low hill behind them, a few
> mercenaries stand watching in silhouette. Grey mist low on the ground, cold pale light.

**`battle_trophy_banner`**
> [the style above]
>
> A torn plain war banner lying in trampled mud on a battlefield, a mercenary seen from behind lifting it on its
> broken pole, the cloth hanging heavy and wet. Broken spears and shields around, dark smoke rising behind, cold
> grey light.

---

# Batch 2: the company's people (step 15c)

The nine events of batch 2 (`docs/event_texts.md`), in the game since 15c with the stand-in picture. The same
style block, tips and folder as batch 1; give Gemini a batch 1 picture you kept as the style to match. Save each
in `art_source/gemini/event_pictures/` named after the event, then `tools\cut_places.ps1 -Set events`.

## At camp (6)

**`camp_quarrel`**
> [the style above]
>
> Night at a camp: two mercenaries on their feet across a campfire, one jabbing a finger, the other with a hand on
> a knife hilt; the rest of the company watching from their blankets, half in shadow. Firelight from below, deep
> shadows, sparks rising.

**`camp_harvest_home`**
> [the style above]
>
> Dawn at the edge of a camp: a mercenary sitting apart from the dying campfire, a worn folded letter in hand,
> looking past the trees at a field of ripe grain bending in the wind. Pale cold morning light, mist in the field.

**`camp_desertion`**
> [the style above]
>
> The grey light before dawn: a mercenary with a pack on the back stepping between sleeping shapes toward the dark
> trees, seen from behind; a sentry by the dead fire raising a hand. Cold blue-grey light, mist between the trunks.

**`camp_alp`**
> [the style above]
>
> Night in a forest camp, lit only by the low red embers of a dying fire. In the middle of the picture a
> mercenary lies asleep on his back on a blanket, face twisted in a nightmare, mouth open, one hand clawing at the
> ground, his chest crushed under a weight. **The main subject is the Alp**, sitting heavily on the sleeper's chest
> like a sack of stones: a squat, round-bellied creature the size of a small child but dense and heavy, hunched
> forward, its short thick legs folded under it, its stubby clawed hands pressed flat on the sleeper's ribs. Its
> skin is brown, warty and hairy like an old toad's; its face is flat and wide with a thick neck, a lipless grin
> from ear to ear and tiny shining black eyes. On its head sits a battered, floppy **white felt cap**, the one
> bright thing in the dark. The ember light catches its warty back from the left. The rest of the company sleeps
> around the fire under blankets, unaware. A folk-tale dread, nothing gory.
> **The Alp must not look gaunt, thin, long-limbed, tall, grey or pale, and it is not a goblin or a ghoul**: it is
> short, fat, heavy, brown and warty, with the white cap.

**`camp_old_wound`**
> [the style above]
>
> A cold dawn on a snowy hillside camp: a scarred veteran sitting on a log, rubbing an old wound on the knee, breath
> steaming; the company packing up around, hooded and blurred. Pale grey light, frost on the ground.

**`camp_bad_meat`**
> [the style above]
>
> Dusk at a campfire: mercenaries around a cooking pot, one holding up a slab of grey-green salt pork on a knife and
> wrinkling his nose, the others looking at it doubtfully. Warm firelight on the faces, dark woods behind.

## Entering a settlement (3)

**`town_sweetheart`**
> [the style above]
>
> Dusk in a village lane: a mercenary holding the hands of someone half hidden in a doorway, warm light inside the
> house; the company's packs waiting in the muddy road behind. Sagging thatch, a cold sky, the one warm window.

**`town_old_crime`**
> [the style above]
>
> A muddy town square: a townsman pointing and shouting at a mercenary, two watchmen with halberds hurrying up behind
> him, townsfolk gathering; the mercenary seen from behind, a hand resting near a sword hilt. Overcast light.

**`town_challenge`**
> [the style above]
>
> A ring of townsfolk in a muddy square around two fighters squaring off with blunt practice swords: a tall stranger
> in a battered gambeson, and a mercenary seen from behind. Timber houses around, an upturned barrel, grey light.

# Batch 3: chains and returns (step 15d)

Thirteen pictures, in the same style; give Gemini one of the kept pictures as the style to match. The widow, her
son and the smith come back across their chain's pictures: keep them recognisable (the widow's dark shawl, the
boy's red hair and scarred eyebrow, the smith's broad build and leather apron). Save each in `art_source/gemini/event_pictures/`
named after the event, then `tools\cut_places.ps1 -Set events`.

## The returns, at camp (4)

**`return_harvest`**
> [the style above]
>
> Evening at a roadside camp: a sunburnt mercenary walking in with a full sack over one shoulder and a wheel of
> cheese under the arm; the others getting up from the fire to meet them. Long low light over stubble fields.

**`return_married`**
> [the style above]
>
> Dawn at the edge of a camp: a young traveller with a bundle on the back and a folded letter in hand, standing
> where the firelight ends; mercenaries looking up from their blankets. Mist between the trees, a cold sky.

**`return_held`**
> [the style above]
>
> Dawn at a town gate: a gaunt mercenary with a freshly shaved, scabbed head walking out under the arch, squinting
> at the light; the company waiting by the roadside with the packs. A watchman leaning in the gateway behind.

**`return_training`**
> [the style above]
>
> Dusk on a road climbing toward a camp: an old swordsman with a grey beard, a long blade across his shoulders, and
> beside him a mercenary who walks lightly now, hand near the hilt. The campfire small and warm up ahead.

## Chains and those who come back (9)

**`town_deserter_back`**
> [the style above]
>
> A muddy street in front of a tavern: a ragged mercenary sitting alone on the steps, an empty cup between the
> boots, looking up as the company comes down the street. Warm light in the tavern window, grey day outside.

**`camp_sword_master`**
> [the style above]
>
> Night at the edge of a camp: a mercenary drilling alone with a blade; from the dark beyond the firelight an old
> swordsman with a grey beard watches, leaning on a long sword. The rest of the camp asleep in their blankets.

**`camp_spared_raider`**
> [the style above]
>
> Night at a camp: a thin man with a dirty bandage round his belly standing at the edge of the firelight with his
> empty hands raised, a sentry's spear point at his chest, a bundle of sacking at his feet. Faces turned to him.

**`town_widow`**
> [the style above]
>
> A muddy village street by a well: a widow in a dark shawl holding out a small carved wooden horse; a mercenary
> stooping to take it. Low thatched cottages, bare trees, an overcast sky.

**`battle_widow_son`**
> [the style above]
>
> A battlefield at evening: a red-haired youth with a scar through one eyebrow on his knees among beaten bandits,
> hands bound, staring at a small carved wooden horse held out to him by a mercenary. Smoke, crows, trampled grass.

**`town_widow_return`**
> [the style above]
>
> A cottage doorway in a village: the widow in her dark shawl clutching the red-haired youth, her face buried in his
> shoulder; the company standing back in the muddy street. Warm light from inside the cottage.

**`town_smith_ore`**
> [the style above]
>
> Inside a smithy: a broad smith in a leather apron holding a mercenary's sword up to the forge's glow, squinting
> along the edge; sparks on the anvil, tongs and horseshoes on the wall, the mercenary watching.

**`battle_ore`**
> [the style above]
>
> A rocky hillside after a fight: a mercenary hauling a heavy sack of dark, rust-flecked stones out of the mouth of a
> goblin tunnel; a pickaxe left on the ground, a broken goblin spear. Grey sky, wind in the dry grass.

**`town_smith_reforge`**
> [the style above]
>
> Night in a smithy: the broad smith hammering a glowing blade on the anvil, sparks flying; a mercenary watching with
> arms crossed, the forge lighting both faces orange, a sack of dark ore spilled on the floor.

# Batch 4: folklore and the rest (step 15e)

Eighteen pictures, in the same style; give Gemini one of the kept pictures as the style to match. Save each in
`art_source/gemini/event_pictures/` named after the event, then `tools\cut_places.ps1 -Set events`.

**`road_toll_bridge`**
> [the style above]
>
> A narrow stone bridge over a brown river, a log laid across it, four ragged men with spears and a crossbow behind
> it, one with a hand held out; the company coming up the road. Grey morning, reeds on the banks.

**`road_pilgrims`**
> [the style above]
>
> A line of pilgrims in grey robes on a muddy road, staffs and shell badges, an old woman at the front carrying a
> wooden saint on a pole; the company's mercenaries looking on from the roadside. Low clouds, bare hedges.

**`road_peddler_amulet`**
> [the style above]
>
> A peddler with a mule hung with pots, ribbons and charms, holding up a yellowed bone amulet on a cord with a
> showman's flourish; a mercenary leaning in, sceptical. A muddy road, a crooked signpost.

**`road_gallows_crow`**
> [the style above]
>
> A gallows at a crossroads under a grey sky, a body still hanging, a big black crow on the beam looking down at a
> mercenary; the company standing back. Wind in the dry grass, a village roof far off.

**`road_nokk`**
> [the style above]
>
> A northern river ford at dusk among dark pines, mist lying on fast black water, cold blue-green light. **The main
> subject is the Nøkk**, sitting on a wet boulder in mid-stream just left of centre, upright and calm: a
> breathtakingly **beautiful young man**, healthy and well-made, his smooth skin faintly blue-green and wet like the
> flank of a fish, long black hair hanging to his waist and tangled with green river-weed, his fingers webbed.
> From the knees down he has no legs: he becomes the dark water itself, which pours off him into the river. He
> plays a dark old fiddle with his eyes half closed and a sad, sweet, knowing smile; water runs from the fiddle
> and his hair. In the still water beside his rock, his reflection is **not a man but a white horse**. On the
> right, a mercenary wades toward him waist-deep, smiling, arms loose, enchanted; behind him another runs down
> the bank shouting, reaching for him.
> **The Nøkk must not look gaunt, starved, bony, old, grey or ugly, and he is not a ghoul or a corpse**: the danger
> is that he is beautiful.

**`road_leshy`**
> [the style above]
>
> A dark old eastern forest of oak and birch, grey-green light through the canopy, ferns and roots across a muddy
> path that loops back on itself. **The main subject is the Leshy, the lord of the forest**, standing in the middle
> distance just right of centre, clearly visible and sharply painted: a gaunt giant twice the height of a man, his
> body made of grey bark and twisted roots, long arms ending in twig fingers resting on two trunks, a beard of
> hanging moss and lichen, a crown of bare branches like antlers, two small pale green eyes in a face of knotted
> wood, a sly, silent smile. He is solid and dark against a paler mist behind him, so his whole outline reads
> at once; he is the first thing the eye finds. In the foreground on the left, smaller, five mercenaries in worn
> mail and leather are lost and arguing over a map beside a split birch; one of them has turned and seen him,
> frozen. Keep the Leshy from the crown of his branches to his knees inside the middle band of the picture.
> One continuous painting with even light from top to bottom: no bands, stripes or seams across it.

If he comes out faint, small or half hidden again, answer: *"The same picture, but make the Leshy larger, darker
and sharper, clearly separate from the trees around him, with the mist behind him so his outline stands out."*
If a band or seam crosses the picture: *"Repaint it as one continuous image with no horizontal band or seam."*

**`road_deserter_begs`**
> [the style above]
>
> A young soldier in a torn tabard with the badge ripped off, kneeling in the mud of a roadside with hands clasped;
> horsemen small on a far hill behind, a castle on the skyline. Overcast.

**`camp_wild_hunt`**
> [the style above]
>
> Night on an open moor, a storm sky torn by wind. Across the upper middle of the picture **the Wild Hunt** charges
> from left to right over the clouds, as solid and dark as real riders: at its head **one huge rider**, a one-eyed
> old huntsman with a long grey beard, a **wide-brimmed hat** and a long dark cloak streaming behind him, a spear
> raised high, on an enormous **black horse with eight legs**. Behind him a dozen dead hunters in rotted furs,
> leather and old hunting finery, their faces hidden in shadow under hoods and hats, blow curved hunting horns
> and hold up **burning torches** that throw smoky orange light across the clouds; black horses with flaring
> nostrils. Ahead of them run **black hounds** with ember-red eyes. Below, on the dark moor, a small camp: a fire,
> two lean-tos, mercenaries thrown flat on the ground with their arms over their heads, and one standing in the
> firelight with a hand raised toward the leader, who looks down at him.
> **The riders must not be white-haired grey ghosts on white horses, and not a pale misty blur**: they are dark,
> solid, torch-lit hunters on black horses.

**`return_hunt`**
> [the style above]
>
> Dawn mist at a camp: a mercenary walking out of it alone, white-haired and older-looking, an antler-hilted knife
> at the belt; the others by the fire staring.

**`town_steward`**
> [the style above]
>
> A dim tavern corner: a thin steward in a dark velvet coat sliding a purse across the table to a mercenary, a
> sealed letter under his other hand; candlelight, the rest of the room in shadow.

**`town_plague_gates`**
> [the style above]
>
> A town gate shut tight, a chalk cross on the planks, a guard on the wall with a cloth over his face waving the
> company away; a cart under sacking by the ditch, smoke rising behind the walls.

**`town_saints_day`**
> [the style above]
>
> A village feast day: garlands across the street, tables of food outside, a wooden saint carried shoulder-high;
> mercenaries at a long table, one with a cup raised, a small boy's hand slipping into a belt pouch.

**`battle_humming_blade`**
> [the style above]
>
> A battlefield at dusk: a mercenary kneeling over a sword stuck upright in the earth among the dead, the blade
> faintly glowing and trembling; the others keeping their distance. Crows, smoke.

**`battle_captive_guide`**
> [the style above]
>
> A captured raider with his hands tied, kneeling, pointing with his chin toward far hills; a mercenary holding
> the rope, the company resting among the dead. Late afternoon light.

**`battle_burial`**
> [the style above]
>
> A mercenary digging a grave alone on a hillside at sunset, a sword stuck in the earth as a marker; the rest of
> the company waiting by the road below.

**`battle_wounded_beast`**
> [the style above]
>
> A forest clearing after a fight: a great grey wolf lying wounded, teeth bared; a mercenary crouching a few steps
> away holding out a strip of meat. Trampled snow or leaves, dark trees.

**`battle_banshee`**
> [the style above]
>
> A misty western moor at night after a battle, cold moonlight through the clouds, the dead lying in the heather.
> **The main subject is the Banshee**, standing tall and still on a rock above the field, left of centre: an
> ageless woman, not old and not starved, with a pale, sorrowful, beautiful face, her eyes **red-rimmed from
> weeping**, her mouth open in a long keening wail. She wears a **dark green gown** under a long **grey hooded
> cloak**, the hood fallen back; her straight **silver hair** falls to her knees, and with one hand she draws a
> **silver comb** slowly through it. Her feet are hidden in the mist, which rises around her like water. On the
> right, the surviving mercenaries kneel among the bodies with their hands pressed over their ears.
> **The Banshee must not be crouched, ragged, clawing, grey-skinned or hag-like, and not a ghoul**: she stands
> upright, still and veiled in sorrow, with the silver comb.

**`battle_legion_tomb`**
> [the style above]
>
> A cracked stone tomb door in a dry southern hillside, opened by the fighting, old imperial letters carved over
> it; a mercenary holding a torch to the dark inside, rusted legionary shields stacked within.

## Batch 5, supplies (step 30f-2, 5)

Five events about the company's food and medicine. Attach `art_source/gemini/places/encounter_bandits.jpeg` for the
outdoor ones and `art_source/gemini/places/tavern.jpeg` for the night ones, and say *"in exactly the same painting
style, palette and light as this picture"*.

**`road_farmers_cart`**
> [the style above]
>
> A rutted dirt road between bare stubble fields on a cold, bright autumn morning, low sun from the left throwing long
> shadows across the ruts. In the middle of the frame a heavy two-wheeled farm cart, its sides patched with newer
> planks, heaped with fat hemp sacks of grain tied at the neck, a round of pale cheese wrapped in cloth and a glazed
> brown crock of butter wedged between them. It is yoked to a **single great dun ox** standing with its head low and
> its **left forefoot lifted off the ground**, the hoof cradled in the hands of the farmer: a broad, thick-necked man
> in a sweat-darkened linen shirt and a leather jerkin, sleeves rolled over sunburnt forearms, crouched at the ox's leg
> and **twisting round to look over his shoulder** with a wary, measuring face. Beside the ox's head his daughter, a
> sturdy girl of about fifteen with a brown headscarf and bare red hands, holds the rope lead tight and stares straight
> at the viewer, chin up, not afraid and not friendly. On the right edge, half cut off by the frame, the company
> arrives: three mercenaries seen from behind and the side, hooded, spear-points and a shield rim catching the low
> sun. Crows pick in the stubble behind the cart; a distant village of thatched roofs and one thin chimney smoke on
> the horizon. Warm straw colours of grain and cart against the cold blue-grey sky.
> **It must not look like a market, a merchant caravan or a picnic**: one cart, one ox, one lame hoof, on an empty road.

**`road_smuggler`**
> [the style above]
>
> A lonely heath road at dusk, a line of wind-bent gorse and one leaning milestone, the sky a bruised violet-grey
> after rain, puddles in the ruts holding the last light. Left of centre stands the smuggler: a lean, long-faced man in
> his forties in **a once-fine plum-coloured coat now ragged at the cuffs and hem**, a stained lace stock at his
> throat, a wide-brimmed hat pushed back, a too-easy smile with one gold tooth. He holds the **lid of a brass-cornered
> oak chest** open towards the viewer with a showman's flourish, and inside, catching the light, lie **rolled white
> linen, a leather needle case, and rows of small cobalt-blue glass jars**, with a squat brown bottle stoppered with
> wax. The chest and a second one are strapped across the back of **a small, mouse-grey mule with a black stripe down
> its spine** that looks at the viewer with deep suspicion, ears flattened. On the right, two hooded mercenaries in
> shadow, one leaning on a spear, the other with arms folded; one of them **holds up a single blue jar to the light**,
> squinting at it. No markings, letters or seals on the chests: plain brass corners and old scuffed wood.
> **It must not look like a merchant's stall, a wizard or an alchemist**: a shabby, charming rogue on a wet road.

**`camp_wet_sack`**
> [the style above]
>
> A grey, dripping morning at a camp under dark pines, everything wet: a smoking, half-drowned fire, a sagging canvas
> lean-to with **a ragged hole in its roof** through which a thin trickle of water still falls. In the middle of the
> frame a mercenary, hooded, seen side-on, **lifts a big sodden hemp food sack with both arms**; it hangs heavy and
> shapeless, water streaming from its bottom, the lower third stained dark and **blooming with pale green-white
> mould**, a few swollen grains spilling out. On the ground in front, spread on two cloaks, the company's food laid out
> to dry: grey loaves, a wheel of cheese with a green rind, strips of salt pork. A second mercenary crouches over them,
> sniffing a loaf with a disgusted grimace. Mist between the trees, beads of water on every needle, a wet crow on a
> branch watching the food. Colours: cold grey-green, wet brown canvas, sickly pale mould.
> **It must not look like a swamp, a battle or a feast**: a miserable, ordinary wet morning.

**`camp_rats`**
> [the style above]
>
> Dawn at a camp, cold pink-grey light low between the trees, frost on the grass. Under the back of a supply cart,
> a mercenary on one knee **drags a grain sack out by its neck**, and from **a ragged hole chewed in the sack's
> bottom** a stream of **brown rats pours out across the frosty ground** in all directions, a dozen of them, tails
> whipping, one leaping over the mercenary's boot. Spilled oats and chewed husks scatter in a fan from the hole. The
> mercenary's face, under the hood, is a mask of fury and disgust. Behind, another member of the company has jumped
> back onto a log holding a pot lid like a shield; a third, still in a bedroll, sits up blinking. A tethered dog at the
> left strains against its rope, barking. Breath steaming in the cold. Colours: frost white, oat gold, rat brown,
> dawn pink.
> **It must not look like a plague, a horror scene or a giant monster**: ordinary rats, a farce of a morning.

**`town_hungry_village`**
> [the style above]
>
> A poor village square of trodden mud on a grey late-autumn afternoon, a stone well with a broken bucket in the
> middle, low sagging cottages with patchy thatch around it, a single bare apple tree. In the centre stands the
> reeve, an old stooped woman in a patched dun dress and a dark shawl, **a big iron ring of keys at her belt**, her
> lined face steady and proud, holding out **both hands, palms up**, towards the company on the right (hooded
> mercenaries with full packs and sacks on their shoulders, seen from behind and the side). In every doorway behind
> her, thin children with big eyes and bony arms, and their mothers, watch the sacks, not the weapons. A thin dog
> sits by the well. An empty cart with no wheels lies on its side by a wall; the field beyond the cottages is black
> and flattened, ruined. Muted colours, grey and earth brown; the only warm colour is the grain-gold of the company's
> sacks.
> **It must not look like a plague village, a ruin after a raid or a market**: a whole village going hungry, with dignity.
