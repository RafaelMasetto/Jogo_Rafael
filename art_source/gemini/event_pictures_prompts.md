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
- **Now and then somebody in a picture is a dwarf, an elf, a centaur or one of the winged, and often there are several peoples at once**
  (the owner, 2026-12-24): the pictures had almost only humans in them. How often, and how each people looks, is in *The peoples* below; never just "a dwarf" or "a winged man".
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
> can be cropped away: the game shows **only a strip three times as wide as it is high**, so every head and every
> thing that matters lies between a fifth and four fifths of the picture's height, and nobody standing is taller than that. No text, no letters, no signs with writing, no borders, no frames, no interface. Any
> banners or flags are plain undyed cloth with no emblem.
> **Everything is its true size**, measured against the hands and faces nearest to it: a comb is as long as a hand, a spoon as long as a hand, a coin as wide as a thumb, a ring fits
> a finger, a mask covers one face, a crow is as long as a forearm. A small thing that matters is made plain by **looking at it from close by**, or by a hand or a foot beside it: never by painting it bigger
> than it is, not even in the foreground.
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
| **War dog** (the company's own, step 43a; every kennel; a battle figure) | a rangy, scruffy **mongrel**, a little higher than a man's knee: deep narrow chest, tucked-up belly, **long straight legs**, the neck held **up** | **rough, wiry, tufted** coat; a long **square muzzle with a beard** and bushy eyebrows; **one ear up, one folded over**, half its edge chewed off; dark brown eyes | **pale straw and dirty cream**, one **fox-red patch** like a slipped saddle and another on the cheek, muddy legs | a **black studded leather collar with a knotted madder-red rag**, and a **thin tail curled over the back like a sickle**, its tip white | a wolf, a husky, a German shepherd, a greyhound, a fox, the bull mastiff, a smiling pet |
| **Bull mastiff** (the company's own, step 43a; the Heartlands' kennels; a battle figure) | **a block, as wide as it is high**, as high as a man's thigh and heavier than he is: a **huge square head**, no neck, a barrel chest between short bowed legs, smaller behind | **short, smooth** coat over muscle and **deep loose folds**; blunt muzzle, **underslung jaw with two lower teeth showing**, hanging lips, cropped ears; small patient red-lidded eyes | **clay and old honey**, dark tiger stripes, a **coal-black mask** | an **iron collar with six blunt spikes** and three links of broken chain; a white scar in the shape of a **bull's horn** on the shoulder | the war dog, a wolf, a modern bulldog, a pug, a bear, a boar, a hellhound with red eyes and foam |
| **Elkhound** (the company's own, step 43b; the North; a battle figure) | **square and compact**, as high as a man's knee, as long as it is tall: a thick upright neck, a short straight back | **very dense stand-off fur**, a ruff like a muff; small **pricked triangular ears**, a wedge of a face; dark, merry, stubborn eyes | **iron grey tipped with black**, silver legs, belly and tail, a black muzzle | a **tail wound twice into a tight ring** on its back, and a **bronze bell without a clapper** on a birch-bark collar | a wolf, a husky with blue eyes, a German shepherd, the war dog (it is lanky, pale and bearded), a fox, a toy spitz |
| **Wolfhound** (the company's own, step 43b; the West; a battle figure) | **enormously tall and narrow**, its back at a man's hip: a greyhound's arched loin and tucked belly on **stilts of legs**, a long low-carried head | **harsh wiry coat**, thin on the ribs, wild brows and beard; small **folded-back ears**; sad amber eyes | **slate-blue brindle** going to charcoal on the face, a white blaze on the chest | a **broad flat collar of green enamel and silver knotwork**, a king's gift, one plate missing; a long tail **hanging like a sabre** | the war dog made bigger, a greyhound (it is rough-haired), a wolf, a deer, a werewolf |
| **Steppe sheepdog** (the company's own, step 43b; the East; a battle figure) | **a hill of a dog**, as high as a man's waist and wider than it looks, standing foursquare; a bear's head on no neck at all | **long white corded coat hanging in felted ropes** to the ground like a wet mop, the **eyes hidden**; huge feet | **yellowed ivory and dirty snow**, grey mud on the lowest ropes, a big black nose | a **wide collar of long iron nails, points outward**, half buried in the ropes, and a **lamb's bell** tied under it | a sheep, a polar bear, a Komondor groomed for a show, the bull mastiff, a yeti |
| **War hog** (the company's own, step 43b, redesigned 2026-12-24; the South; a battle figure) | **a battering ram**: huge neck and shoulders **as high as a man's waist**, the back sloping down to narrow, sinewy quarters, the **belly tucked up like a hound's**, long hard legs, a long straight wedge of a head | **short, tight, shining bristle**, scarred, over plain muscle, no fat; small torn pricked ears; fixed amber eyes | **black, with one broad bone-white band** over the shoulders and down the forelegs | a **mane cut square and dyed brick red** from brow to withers; **long tusks sheathed in iron points**; a **brand of a rising sun** on the ham; a brass ring in one ear | a farm pig (pink, fat, flap ears, snub), the wild boar, the great boar, the razorback (no shaggy brown or grey coat, no mud, no wild crest), a warthog, a rhinoceros |
| **Caracal** (the company's own, step 43b; the Desert; a battle figure) | **a cat, low and long**, as high as a man's knee: hindquarters higher than the shoulders, a small round head, a **short tail** | **short plush coat** without a mark on it; **long black-backed ears ending in tufts** as long as the ears; pale green eyes lined in black | **brick-red sand** above, chalk-white beneath, black lines from eye to nose | a **narrow collar of turquoise beads with a cut jess of red leather** trailing from it, like a hawk's | a lynx (no ruff, no spots, no grey), a lion cub, a leopard, a fox, a house cat, any dog |
| **Mine badger** (the company's own, step 43f; the dwarves; a battle figure) | **a low wedge**, a man's shin high and twice as long, no neck, all its weight over the bowed forelegs, the head low | **long, coarse, loose coat a size too big**, a fringe to the ground; five ivory **digging claws as long as fingers** on each forefoot; calm dark-orange eyes | **slate grizzled with silver**, soot-black belly and legs, a **bone-white face with a black stripe through each eye** | a **riveted leather harness with a small lantern of horn and copper** on its back | a skunk, a raccoon, a mole, a wolverine, a bear cub, a boar, a cuddly cartoon badger |
| **White hound** (the company's own, step 43f; the elves; the hounds of the Celtic otherworld; a battle figure) | **slim, smooth, long-legged hunting hound**, mid-thigh high, one unbroken line, a swan's neck, caught in a silent step | **satin-short coat** without one mark; pale silver-green unblinking eyes | **milk white with cold blue-grey shadows**, and only the **ears blood red**, as if dipped | a **living strand of dark ivy** knotted round its neck, no collar | the wolfhound (rough, grey, bearded), a greyhound, a white wolf, a ghost with mist and glow, a hellhound with red eyes |
| **Hunting eagle** (the company's own, step 43f; the winged folk; a battle figure) | **in the air, talons swung forward**, two great wings thrown up and back like open hands, the tail a fan; the body no bigger than a cat's | feathers edged pale **like scales of mail**, legs feathered to the toes; huge amber eyes under a flat scowling brow | **walnut brown, old gold** on crown and nape, ash-grey bars under the wings, one black band on the tail | **sky-blue leather cuffs** on the ankles, a **silver bell** on two short thongs | a bald eagle, a vulture, a heraldic eagle, a phoenix, a griffin, a hooded falcon on a glove |
| **Coursers** (the company's own, step 43f; the centaurs; a battle figure of two) | **two dogs, always side by side**, the far one half a body ahead: dry, light, arched racing dogs a little over a man's knee | **short thin coat**, veins under the skin; brown excited eyes; she with ears up and head high, he with ears flat and head low | she **barley fawn** with white socks, he **dark brindle, burnt wood**, with a black mask | the **one strap of white and crimson horsehair that joins their collars**, a bronze disc with a hoof print hanging from it | one dog with two heads, greyhounds with race numbers, the wolfhound, sledge dogs |
| **Will-o'-the-wisps** (every swamp, step 41h; an event) | **three small lights and nothing that carries them**, at the height of a hanging lantern, never two at the same height; under each its long broken reflection on black water | not a body: a flame **the size of a hen's egg, with no wick and no smoke**, white at its heart | cold **greenish white** going to nothing within an arm's length; everything else ink black, peat brown, dusk violet | the **reflection that does not match**: under one of them it shows a hand holding it | fairies, faces in the flame, glowing orbs, fireflies, a magic spell, torches |
| **Boginka** (the East's old tales; every swamp, step 41h; an event) | **a tall stooped mother, all arms**: long, long arms bent at the elbow in front of her as if a child lay in them, narrow shoulders, a heavy hanging head; only down to the hips, the rest is under the reeds' water | skin **brown and creased like wet leather and peat**, strong, not starved; a **broad, soft, middle-aged face, full of love and disappointment**, large wet dark eyes; hair of **reddish-brown rush roots**, dripping, tied up in a neat kerchief | peat brown, rust, dull ochre reeds, one grey-white kerchief | a **willow cradle full of green moss**, tucked in like a child | the Banshee's silver hair and gown, a grey ghoul, a rotting corpse, long claws, a hag with a hooked nose, a naked nymph |
| **Bolotnik** (the master of the mire, step 41h; an event) | **a very fat old man sitting**, as wide as he is high, no neck, short bowed legs with **big splayed feet in a puddle**; at home wherever he sits, hands folded on his belly | skin **smooth, wet, spotted olive and yellow like a frog's belly**; a wide lipless comfortable mouth, **two bulging golden eyes that look two ways**; a great white beard **full of duckweed** with a snail in it | olive, wet yellow-green, muddy brown, the dirty white of the beard, in warm firelight | the **duckweed beard**, and a coat of **woven rushes** buttoned with freshwater mussels | the Alp's hairy brown dwarf, a gnome or garden dwarf, a troll, a frog in clothes, a king with a crown |
| **The Chudo-Yudo** (the Kalinov bridge in the East, step 46; one of a kind; `chudo_yudo_prompts.md`, whose painted body and biter one attaches) | **a landslide of a body as large as a barn, twelve collars in its breast, and out of them six, nine or twelve necks as long as ships' masts**; the heads each other: biters blunt as anvils, burners long, thin and sooty, one old one with a beard; a hand like oak roots with one burning finger | round scales as large as a hand, **bottle green, moss green in the light, black-green in the folds**; level plates of dirty ochre horn on throat and breast | bone white, wine-red mouths, **amber eyes with a goat's level bar** (the old head's pale blue) | a horseshoe brand, swallows' nests, a birch on its back; a boot between its teeth; a small yellow flame on the forefinger | wings, a dragon on a coat of arms, a Greek hydra, a heap of snakes, a dinosaur, heads that are all the same |
| **Bronze birds** (every swamp, step 41i; `bronze_birds_prompts.md`) | **the young: lean marsh birds as tall as a man's chest**, a bare neck folded in an S, a dead straight awl of a beak a third of the bird, long trailing legs. **The old one: a hunched mound higher than a man** on two thick legs, wings like slabs, a neck like a python | bare **slate-grey skin**, mud-brown and ash feathers, **every long one ending in a notched bronze blade**; the old one green with verdigris, weed on its back, one eye red and one milk white | no eagle or hooked beak, no stork, no golden or shining bird, no machine with rivets, no dragon |
| **Wild Hunt** (Heartlands, the sky) | a **charge of horsemen** across the storm, led by one huge rider | the riders are dead hunters in rotted furs and old hunting finery, faces in shadow under hoods and hats, never gaunt grey faces with white hair | storm black, **smoky orange torchlight**, the black hounds' **ember-red eyes** | the leader: a one-eyed old huntsman in a **wide-brimmed hat** and a long dark cloak, a **spear** raised, on a huge **black eight-legged horse** (the repaint gave him four legs: kept, it reads well); the riders' **burning torches** and hunting horns; **black hounds** | white horses, white-haired ghosts, a grey misty blur |

## The peoples: how they look (read before putting one into a picture)

The owner, 2026-12-24: "it helps with immersion if every now and then other races show up in those arts". **Where it suits the scene; no quota.** A dwarf at a forge's door, a centaur who
must wait outside the tavern: somebody who lives in this world, with something of their own to do, never a row of one of each. Most people are human (about seven in ten), then dwarves, and few of the others; the dwarves are at home in the North, the elves
and the winged in the West, the centaurs in the East, but the roads, the towns and the company have all of them. Orcs and goblins are enemies: they are never townspeople or customers. A picture whose event says who somebody is keeps them so, and people taken from an attached picture stay as they were.

**More than one people in a picture is welcome** (the owner, the same day, of the first batch: they "really do flesh the world out"; "I see no problem seeing a few dwarves, elves or whatever here and there"). What to write:
- **A crowd, a market, a tavern, a gate, a camp, the company marching or eating**: two or three peoples as a matter of course, and more than one of a people where they would keep together: three dwarves sharing a bench, two elves who came to sell something, a winged man on the roof beam because there is room for his wings.
- **A scene of two or three people**, or one about somebody: as the event says, all human if it says nothing; one of them another people now and then.
- **Each has something to do in the story**, and stands among the others, never in a row of one of each and never posing as "the elf". One or two are near and told in full (their whole line below); those further back get a few words that still tell them apart ("two broad dwarves, a red beard and a grey one, no higher than the others' shoulders").
- **Or only one people**, or mostly one, where the place or the story is theirs (the owner: "feel free to do so"): an all-dwarf hall under a mountain, a camp of nothing but centaurs, an elf funeral with one human who does not know where to stand. The shares above are a habit, not a rule.
- The fighting pit's second try is the model: an elf on the sand, a winged man on the fence, two dwarves shouting in the crowd, and everybody else human.

**Say how they look every time.** "A dark-winged man" in the fighting pit's prompt came out as a naked, bald, grey gargoyle with bat-like wings, because nothing said that the winged have a bird's head. For the winged and the centaurs also attach their picture (`art_source/gemini/peoples/`, the game's own
figures) and say in the prompt that it is pixel art, there only to show what that people looks like, and that the picture itself is painted.

| People | Size and shape | Head and skin | Clothes and marks | Never |
|---|---|---|---|---|
| **Dwarf** | to a human's shoulder, as broad as one or broader; a long deep body on short, thick, slightly bowed legs, no neck, big square hands | ruddy; a big broad nose, a heavy brow; the men with great beards (red and braided, black and forked, blond with rings, grey), the women **beardless**, round strong faces, thick braids (auburn, black, blond, copper) | the same worn clothes as everybody, thick and well stitched | a gnome with a pointed hat, a child, a hobbit, a fat man, horned helmets |
| **Elf** | a human's height or a little more, narrow, long-limbed | fair or very pale, **long pointed ears** that show through the hair, a fine sharp face, no beard; hair pale blond, silver, black or copper, long or tied | the same worn clothes, as muddy as anybody's | a glowing elf-lord, a fairy, silk robes, jewels, a leaf crown |
| **Centaur** | a human from the waist up on **the body of a small sturdy horse, four legs**, the crown a head and a half above a standing human; needs a horse's room | a human face, hair and beard; coat dun as dry grass, or grey, black, chestnut, with dark legs and a dark tail | dressed from the waist up, the horse's body bare or under a blanket, straps and bags; unshod hooves | a rider, a riding saddle (bags and blankets, yes), a unicorn, a Greek statue, bare-chested in the cold, two legs or five |
| **Winged** | a human's height, stocky; **two great feathered wings folded at the back**, their tips near the ground; **a man's or a woman's body, with broad human shoulders, two human arms and two hands with five fingers** besides the wings: always say so, and what both hands do (the Kalinov rumour's, 2026-12-26, said only "a hawk-headed man" and came out a giant hawk in a shirt) | **the head of a hawk or an eagle**: feathers, a short hooked beak, fierce round eyes; the men mostly walnut brown with a cream breast and yellow hands, the women slate grey with a pale throat; some with a crest, owl's tufts or beaded tassels | dressed as everybody, a coat cut open at the back for the wings; **bird's feet with talons** | an angel, a human face, bat's wings, a gargoyle, a demon, a naked grey body, wings in place of arms, a big bird in clothes |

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

In a file of its own since 2026-12-22, for the paint queue: `event_pictures_supplies_prompts.md`.
