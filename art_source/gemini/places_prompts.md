# The places you enter: Gemini prompts (step 14b)

A painted picture at the top of each window the company walks into. The owner paints them in Gemini by hand
with these prompts (the rule in `CLAUDE.md`); Claude crops, shrinks and places them in the windows.

40 pictures in all:

| Set | Pictures | Window |
|---|---|---|
| Settlements | 24: village, town, city and castle in each of the six regions | the settlement window |
| Inside a settlement | 3: tavern, market, quartermaster | the tavern list, the market, a castle's quartermaster |
| Warbands met on the road | 6: bandits, orcs, goblins, the undead, wolves, giant spiders | the encounter window |
| Lairs | 6: bandit camp, orc warcamp, goblin den, undead barrow, wolf den, spider nest | the lair window |
| The end | 1: the company's end | the game-over window |

## Start with the test (three pictures)

The plan: each part of step 14 starts with a small test the owner approves, to settle the size, the look and how
they sit in the windows. Paint these three first, one of each kind of window:

1. `town_heartlands` (a settlement),
2. `tavern` (an inside),
3. `encounter_bandits` (a warband on the road).

Then, when they are approved, the rest in any order.

## Where the pictures go

Save each as a PNG or JPEG, at the size Gemini gives, in `art_source/gemini/places/`, named as in the headings
below (`town_heartlands.png`, `encounter_orcs.jpeg`...). Several tries of one: `town_heartlands_2.png`...

## Tips for Gemini

- Ask for a **wide 16:9 picture**. The windows will show a **wide strip** of it (about 3:1), so the prompts keep
  the subject in the middle band: the top and the bottom may be cropped.
- If it writes words, letters or signs, answer: *"The same picture with no text, letters or signs anywhere."*
- For every picture after the first one you keep, give Gemini that first picture and say *"in exactly the same
  painting style, palette and light as this picture"*: that keeps the 40 alike.
- The banners are plain on purpose: a settlement belongs to a noble house whose colours the game knows, so the
  picture must not paint other colours on them.

## The style (the same at the start of every prompt)

> A wide 16:9 painted illustration for a grim, low-fantasy mercenary game. Painted style: detailed but
> restrained, clear shapes, visible brushwork, a clear light side and shadow side, deep shadows. Dark, muted,
> weathered colours: soot, mud, dark timber, wet grey stone, worn iron, dull brass; deep red only for blood.
> Cold overcast daylight unless the scene says firelight. Grim, bleak, weathered, muddy, crooked, sagging, cold;
> nothing lush, bright, cheerful or heroic. A plain, worn medieval world with a little folklore, no high magic.
> Keep the main subject in the middle band of the picture, with calm sky or ground above and below it that
> can be cropped away. No text, no letters, no signs with writing, no borders, no frames, no interface. Any
> banners or flags are plain undyed cloth with no emblem.

## Settlements (24)

The company arrives at the settlement along the road: every picture is seen from the road outside, at about
eye level, a little above, with the settlement filling the middle of the picture.

The kinds, the same in every region:

- **village**: a poor hamlet of a few houses around a muddy yard, a fence or palisade, chimney smoke;
- **town**: a walled market town seen at its gate, roofs crowded behind the wall, one taller building;
- **city**: a large walled city, high walls and towers and a gatehouse, many roofs and spires behind them;
- **castle**: the stronghold of a noble house, and above all a **fortress built to survive a siege**: high thick
  walls, towers, a keep, a defended gate, a ditch or a cliff, arrow slits and no low windows. Each region gives it
  its look (its stone, timber, roofs and ornament), never the shape of a house: "a lord's seat" and "a great hall"
  made Gemini paint a manor, so every castle prompt ends by saying it is not a manor.

### Heartlands (the plain style)

The Heartlands: human kingdoms, walled towns, dark forests and mines (Germanic folklore).

**`village_heartlands`**
> [the style above]
>
> A poor hamlet in a dark forest clearing, seen from the muddy road: four small dark timber hovels with sagging
> soot-stained thatched roofs, a crooked wooden palisade, a muddy yard with a well and a cart, thin chimney smoke,
> dark fir forest behind, overcast sky.

**`town_heartlands`** (test)
> [the style above]
>
> A walled market town seen from the road at its gate: a rough stone wall and a squat gate tower with the gate
> open, crowded dark half-timbered houses with dull red and grey roofs behind the wall, a squat stone church tower
> above them, a gibbet beside the road, muddy ruts, overcast sky.

**`city_heartlands`**
> [the style above]
>
> A large walled city seen from the road: thick soot-blackened grey stone walls with round towers and a great
> gatehouse, dozens of crowded dark houses with red and slate roofs rising behind them, a tall dark cathedral
> spire in the middle, carts and a few small figures at the gate, overcast sky.

**`castle_heartlands`**
> [the style above]
>
> A grim stone castle built to withstand a siege, the stronghold of a noble house, on a rocky hill above the
> road at the edge of a dark forest. A tall square crenellated keep of dark weathered stone; a high thick curtain
> wall with round flanking towers and wooden hoardings over the battlements; a twin-towered gatehouse with a
> portcullis and a drawbridge over a deep water-filled moat; arrow slits, murder holes and no windows low down; a
> few soot-stained half-timbered roofs just visible inside the walls; a plain undyed banner on the keep; a muddy
> track winding up to the gate, bare trees. It is a military fortress, heavy and forbidding, not a manor, not a
> palace. Overcast sky.

### North (Norse)

Fjords, snow, barrows and raiders' halls.

**`village_north`**
> [the style above]
>
> A poor Norse hamlet by a grey fjord, seen from the snowy track: three dark timber longhouses with turf roofs
> dusted with grey snow, a log fence, drying racks with fish, smoke from the roof holes, dark mountains behind,
> cold grey sky.

**`town_north`**
> [the style above]
>
> A Norse market town seen from the snowy road at its gate: a palisade of sharpened logs with a timber gate tower,
> crowded longhouses with turf and shingle roofs behind it, a large carved hall with dragon-head gables above
> them, a frozen fjord beyond, cold grey sky.

**`city_north`**
> [the style above]
>
> A great Norse stronghold town seen from the road: a high double palisade of logs on an earth bank with timber
> towers and a great gate, many longhouses and carved halls with dragon-head gables crowded inside, smoke over
> the roofs, snowy mountains and a fjord behind, cold grey sky.

**`castle_north`**

(The first version asked for "a lord's seat" with "a great hall" and Gemini painted a manor. This one asks for a
fortress built to hold out against a siege, in the northern style: stone below, heavy timber above.)

> [the style above]
>
> A grim northern fortress built to withstand a siege, the stronghold of a noble house, on a steep rocky crag
> above a frozen fjord, seen from the snowy road below. Thick high curtain walls of dark rough-cut stone on the
> bare rock, topped with heavy covered timber fighting galleries with arrow slits; squat round stone towers at the
> corners; a massive square stone keep in the middle, its upper storey of black tarred timber with a steep
> shingle roof and carved dragon-head gable ends; a fortified gatehouse with a heavy iron-bound timber gate and a
> wooden bridge over a deep rock-cut ditch; a single narrow switchback path climbing to the gate; walls with no
> windows low down, only arrow slits; snow on the battlements, icicles, smoke from inside the walls; one plain
> undyed banner on the keep. It is a military fortress, cold and forbidding, not a manor, not a hall, not a
> farmhouse. Cold grey sky.

### West (Celtic)

Misty moors, standing stones and sea cliffs.

**`village_west`**
> [the style above]
>
> A poor Celtic hamlet on a misty moor, seen from the track: three round stone houses with conical thatched
> roofs, a dry-stone wall ring, peat smoke, a lone standing stone nearby, low mist, grey sky.

**`town_west`**
> [the style above]
>
> A Celtic market town seen from the road at its gate: an earth bank topped with a dry-stone wall and a timber
> gate, crowded round houses with conical thatched roofs behind it, a larger round hall in the middle, standing
> stones on the hill behind, low mist over the moor, grey sky.

**`city_west`**
> [the style above]
>
> A large Celtic hill town seen from the road: rings of earth banks and dry-stone walls climbing a hill, dozens
> of round thatched houses crowded inside, a great round hall on the summit, a stone gate passage, sea cliffs
> and mist beyond, grey sky.

**`castle_west`**
> [the style above]
>
> A grim Celtic fortress built to withstand a siege, the stronghold of a noble house, on a sea headland whose
> cliffs drop on three sides, seen from the misty moor road. Across the neck of the headland, three rings of
> deep ditches and high earth ramparts faced with massive dry-stone walls, sharpened stakes along their tops; a
> narrow stone-lined gate passage through them with heavy timber gates and a stone tower on each side; inside,
> a tall round stone broch tower, thick-walled and windowless, with a timber fighting platform on its top;
> standing stones carved with spirals beside the outer ditch; a plain undyed banner on the broch. It is a
> military fortress, hard and forbidding, not a manor, not a village. The grey sea, mist, grey sky.

### East (Slavic)

Endless forests and rivers, the steppe beyond.

**`village_east`**
> [the style above]
>
> A poor Slavic hamlet at the edge of a dark birch and pine forest, seen from the muddy road: three dark log
> houses with carved gables and shingle roofs, a wattle fence, a small wooden well with a sweep pole, smoke,
> overcast sky.

**`town_east`**
> [the style above]
>
> A Slavic market town seen from the road at its gate: a log wall with a wooden gate tower with a pointed roof,
> crowded dark log houses with carved gables behind it, a wooden church with small onion domes above them, a
> river behind, overcast sky.

**`city_east`**
> [the style above]
>
> A large Slavic fortified city seen from the road: high log walls with many wooden towers with pointed roofs and
> a great gate tower, dozens of log houses crowded inside, several wooden churches with dark onion domes, a wide
> river beside it, overcast sky.

**`castle_east`**
> [the style above]
>
> A grim Slavic fortress built to withstand a siege, the stronghold of a noble house, on a steep hill where two
> rivers meet, seen from the muddy road below. High walls of massive dark logs filled with earth and stone, on a
> tall earth rampart above a deep ditch; many square wooden towers with steep pointed shingle roofs and
> overhanging fighting galleries; a great gate tower with a heavy gate and a log bridge over the ditch; inside,
> a tall dark log keep with carved gables and a small wooden church with a dark onion dome rising above the walls;
> arrow slits and no windows low down; a plain undyed banner on the gate tower; the dark forest beyond the
> rivers. It is a military fortress, heavy and forbidding, not a manor, not a house. Overcast sky.

### South (Greco-Roman)

Sun-baked hills and the ruins of a fallen empire.

**`village_south`**
> [the style above]
>
> A poor southern hamlet on a dry hillside, seen from the dusty road: three cracked whitewashed houses with faded
> terracotta roofs, a low stone wall, dry olive trees, a broken old column by the road, hazy pale sky (still
> muted, no bright sun).

**`town_south`**
> [the style above]
>
> A southern market town seen from the road at its gate: a crumbling pale stone wall with a square gate tower,
> crowded whitewashed houses with faded terracotta roofs behind it, an old columned temple above them, dry hills
> and cypress trees behind, hazy pale sky.

**`city_south`**
> [the style above]
>
> A large old southern city seen from the road: high pale stone walls patched with newer stone, an old arched
> gate, many terracotta roofs, columned temples and a broken aqueduct behind them, the ruins of a fallen empire
> around, hazy pale sky.

**`castle_south`**
> [the style above]
>
> A grim southern citadel built to withstand a siege, the stronghold of a noble house, on a steep rocky hill
> above the dusty road. High thick walls of pale cut stone, the lower courses huge old blocks of a fallen empire
> and the upper ones rougher newer stone; many square towers with crenellations; a massive arched gate between
> two towers, with a heavy bronze-bound gate; a rock-cut ditch and a zigzag ramp up to it; a tall square keep on
> the summit; arrow slits and no windows low down; broken columns and old statues built into the walls as rubble;
> a plain undyed banner on the keep; dry hills and cypress trees. It is a military fortress, hard and forbidding,
> not a villa, not a palace, not a temple. Hazy pale sky (still muted, no bright sun).

### Desert (Arabian and Persian)

Dunes, oasis city-states and buried tombs.

**`village_desert`**
> [the style above]
>
> A poor desert hamlet by a failing oasis, seen from the sandy track: three sun-bleached flat-roofed adobe houses,
> a mud-brick wall, a dry well, a few dead and dying palms, dunes behind, dusty pale sky.

**`town_desert`**
> [the style above]
>
> A desert market town seen from the road at its gate: a mud-brick wall with a tall gate, crowded flat-roofed adobe
> houses behind it, a mud-brick tower above them, palms, dunes behind, dusty pale sky.

**`city_desert`**
> [the style above]
>
> A large desert city-state seen from the road: high mud-brick walls with square towers and a great arched gate,
> many flat-roofed houses crowded inside, a few domes and a tall slender tower, an oasis with palms beside it,
> dunes, dusty pale sky.

**`castle_desert`**
> [the style above]
>
> A grim desert fortress built to withstand a siege, the stronghold of a noble house, on a rocky outcrop rising
> from the sand, seen from the caravan road below. Massive thick sloping walls of sun-baked mud brick on a stone
> base, crowned with pointed merlons; tall square and round towers along them; a fortified gate in a deep arched
> recess between two towers, with an iron-studded gate and a bent entrance; a tall square keep and a slender
> watchtower inside; arrow slits and no windows low down; a well inside the walls; a plain undyed banner on the
> keep; sand drifting against the walls, dead palms. It is a military fortress, hard and forbidding, not a palace,
> not a house. Dusty pale sky.

## Inside a settlement (3)

**`tavern`** (test)
> [the style above]
>
> Inside a grim roadside tavern, lit by firelight: a low smoky room with dark timber beams, a big hearth fire,
> rough tables and benches, hard-faced mercenaries in worn quilted jackets and hoods drinking and talking in small
> groups, a tired innkeeper behind a plank counter, tankards, candles, warm firelight and deep shadows.

**`market`**
> [the style above]
>
> A muddy market square in a grim walled town: stalls with patched awnings selling old weapons, mended mail,
> leather boots, sacks and tools, a smith's stall with a glowing forge, a few townsfolk and a guard, dark
> half-timbered houses around the square, overcast sky.

**`quartermaster`**
> [the style above]
>
> Inside a castle's armoury, lit by a brazier and a high narrow window: racks of spears, swords and shields,
> mail shirts on wooden stands, helmets on shelves, a grim old quartermaster at a table with a ledger, cold stone
> walls, firelight and cold daylight mixing.

## Warbands met on the road (8)

Every picture: the warband in the road ahead, coming at the viewer or blocking the way, seen at about eye level,
the menace clear.

**`encounter_bandits`** (test)
> [the style above]
>
> A band of ragged bandits blocking a muddy forest road: six hard men in worn quilted jackets, hoods and patched
> leather, armed with short swords, axes, a spear and a crossbow, their leader in front with a hand axe, a felled
> tree across the road behind them, dark forest, overcast sky.

**`encounter_orcs`**
> [the style above]
>
> An orc war party coming up a road across the cold steppe: big heavy-shouldered orcs in bone plates and hide
> straps, horned iron helmets, fur boots, carrying heavy cleavers, crude axes and spiked clubs, one with a horn
> bow, a crude bone standard, dust and grey sky.

**`encounter_goblins`**
> [the style above]
>
> A gang of goblins swarming out of the ditches beside a road in the hills: small hunched goblins in patched
> jerkins and rag foot wraps, red caps, with rusty shivs, crude stick spears and sickles, one with a tiny bow,
> grinning, sneaky, overcast sky.

**`encounter_undead`**
> [the style above]
>
> The restless dead on a road at dusk by an old burial mound: skeletons in rusted mail and rotting cloth, a big
> draugr in front with a Norse spectacle helm and a bearded axe, rusted swords and an old spear, cold mist,
> dead grass, a pale cold light.

**`encounter_wolves`**
> [the style above]
>
> A wolf pack on a snowy forest road at dusk: five lean grey wolves with bared teeth circling ahead, a huge dark
> warg leading them, their breath steaming, dark pines, cold grey light.

**`encounter_spiders`**
> [the style above]
>
> Giant spiders dropping onto a forest road from the trees: three spiders as big as dogs and a huge bloated
> broodmother behind them, thick grey webs strung between the trunks, a wrapped body hanging in the webs, gloom,
> cold green-grey light.

**`encounter_boars`** (step 26, 2026-12-15; painted by the owner 2026-12-16)
> [the style above]
>
> A sounder of wild boars bursting out of a beech and oak wood across a muddy forest track, seen from the track at
> the height of a man's knee, in the last grey light of an autumn afternoon. In the middle of the band, charging
> straight at the viewer, a **great boar as big as a pony**: a hump of muscle over the shoulders, its head held low
> like a ram's, a shaggy black crest of bristles standing straight up along its spine, its shoulders and flanks
> **plated with cracked grey dried mud and amber pine resin like old armour**, yellowed tusks as long as daggers
> curving up out of its lower jaw on each side of the mouth, small red-rimmed eyes, a torn left ear, clods of mud
> flying from its hooves. Beside and behind it four or five ordinary wild boars, low dark-brown wedges with
> short white tusks, crests raised, one black, one grizzled grey, one young and reddish, all running flat out,
> one leaping a fallen trunk. Under the trees on the left, half hidden, a churned wallow of black mud and two
> tree trunks rubbed pale and smeared with mud where the boars scratch; on the right, a broken boar-spear lying in
> the ruts of the track and a dropped wicker basket of acorns. Wet brown leaves, ferns trampled flat, steam from
> the animals' breath and flanks, cold grey light through bare branches behind them, the bristles rim-lit. It
> must not look like farm pigs (no pink skin, no curly tails, no round bellies), warthogs, a cartoon, or demon pigs
> with fire or glowing eyes: wild, heavy, real animals, the most dangerous thing in the forest.

**`encounter_ants`** (step 29, 2026-12-16; painted 2026-12-17, in the game, its strip centred at 0.6)
> [the style above]
>
> A brood of giant gold ants pouring out of the sand across a dry caravan road in the hills of the south, seen from
> the road at the height of a man's knee, at the white blinding hour just after noon, the sky bleached almost
> colourless, the light flat and hard, short black shadows. In the middle of the band, coming straight at the
> viewer with its front legs braced, a **gold-ant soldier as big as a large dog**: a heavy square head like a
> helmet, dull near-black shell scratched like old armour, small red eyes, and **mandibles as long as a forearm,
> hooked at the tips**, still clamped on a torn strip of leather and half a broken spear. Around and behind it a
> dozen **workers, ants as big as foxes**, low and long, glossy amber-brown shells, tawny hairs at the joints, **gold
> dust glinting in every seam**, streaming out of three fresh holes in a slope of pale yellow sand, their feelers
> waving; one carries a gold nugget in its jaws, another drags a leather water skin. On the right, the reason they
> came out: an overturned two-wheeled cart, its sacks split and **spilling glittering gold-bearing sand** onto the
> road, a pickaxe and a sieve dropped beside it, and far off up the road two camels running away with their loads
> bouncing, their drivers clinging on. Dry thorn bushes, a dead olive tree, heat shimmer over the sand, sweat-dark
> dust. It must not look like spiders, beetles or scorpions, nor a cartoon, nor a cave: real ants made huge, in the
> open, in the heat.

## Lairs (8)

Every picture: the lair seen from cover, a little above, at the moment the company is about to attack it.

**`lair_bandit_camp`**
> [the style above]
>
> A bandit camp in a forest hollow: ragged tents and lean-tos around a campfire, a crude palisade of stakes,
> stolen crates and barrels, a lookout on a platform in a tree, smoke, evening firelight against a dark forest.

**`lair_orc_warcamp`**
> [the style above]
>
> An orc warcamp on the steppe: hide tents and a big ugly hall of logs and bones, a ring of sharpened stakes with
> skulls on them, a crude bone totem, fires and smoke, dark storm clouds.

**`lair_goblin_den`**
> [the style above]
>
> A goblin den at the mouth of an old mine in a hillside: a dark tunnel propped with rotten timbers, heaps of
> junk and stolen things, crude spiked barricades, little fires inside, a rusty cart on rails, gloomy overcast
> sky.

**`lair_undead_barrow`**
> [the style above]
>
> An ancient burial mound in a bleak moor: a grassy barrow with a dark stone doorway framed by great slabs,
> standing stones around it, an open broken grave, cold mist on the ground, a pale cold light, dead trees.

**`lair_wolf_den`**
> [the style above]
>
> A wolf den in a rocky slope in a snowy pine forest: a dark hollow under the roots and boulders, gnawed bones
> scattered in the snow, paw tracks, eyes glinting in the dark, cold grey light.

**`lair_spider_nest`**
> [the style above]
>
> A giant spider nest in a dead forest: thick grey webs covering the trees like sheets, wrapped bodies hanging
> from them, egg sacs, a dark hole in the ground at the centre, gloom, cold green-grey light.

**`lair_boar_wallow`** (step 26, 2026-12-15; painted by the owner 2026-12-16)
> [the style above]
>
> A boar wallow in the heart of an old oak wood, seen from behind a fallen trunk a little above, at the still grey
> hour of dawn with mist lying low between the trees. In the middle of the band, a **round churned pool of glossy
> black mud** the size of a cottage floor, its edge trampled into a ring of deep hoof prints, a few dark wild boars
> lying half sunk in it like stones, only their bristled backs, snouts and white tusks showing; one stands at the
> edge shaking itself, mud flying. At the far side, the **razorback**: a monstrous slate-grey boar as tall at the
> shoulder as a man's chest, scarred and bald in patches, a **ridge of long stiff bristles like a row of iron-grey
> blades stained rust-red at the tips** along its whole spine, two pairs of old yellowed tusks, the lower ones curled
> back into almost full rings, standing still and looking straight at the viewer. Around the wallow, the oaks'
> lower trunks rubbed smooth and pale and smeared grey with dried mud to the height of a man's waist, their roots
> grubbed up, the ground torn open in long furrows where the boars have rooted for acorns, a heap of dug-up earth, a
> sow's nest of broken branches and dry ferns under a holly bush, and the half-eaten carcass of a deer at the edge.
> Grey-green moss, rotten leaves, pale mist, no sun: cold, still, and wrong. It must not look like a farmyard, a
> pigsty, a swamp with water birds, or a pretty pond: a place the wood itself avoids.

**`lair_ant_hill`** (step 29, 2026-12-16; painted 2026-12-17, in the game, its strip centred at 0.51)
> [the style above]
>
> A gold-ant hill in a stony desert valley, seen from behind a boulder a little above, in the copper light of late
> afternoon with long shadows stretching east. In the middle of the band, a **great cone of pale sand as high as a
> house**, its sides streaked with **seams of glittering gold dust** where the ants have thrown up the spoil from
> below, ringed at the foot by smaller heaps and a dozen dark tunnel mouths. Ant workers as big as foxes stream up
> and down its sides in lines, glossy amber-brown, gold dust sparkling on their backs; two dog-sized soldiers with
> huge hooked jaws stand guard at the largest tunnel. Half out of that tunnel, the **queen**: long and enormous,
> her **swollen gaster banded in burnished gold and dark bronze like a great hooped cask**, dragging on the sand,
> **two pairs of torn glassy wing stumps** on her back, gold dust falling from her as she moves. Around the hill,
> what is left of the men who came for the gold: a **camel skeleton** half buried, sacks and leather buckets, a
> broken ladder, a sun-bleached sieve, a gold-digger's straw hat, a dropped knife. Red rock walls, a few dusty
> palm trees at the valley's end, a hawk circling. It must not look like a termite tower, a sandcastle, a spider
> nest or a cave: a heap of riches that something huge is guarding.

## The end (1)

**`game_over`**
> [the style above]
>
> The end of a mercenary company: an abandoned battlefield at dusk, a torn plain banner lying in the mud, a broken
> sword stuck in the ground, crows on dropped shields and helmets, smoke on the horizon, a cold grey light.
