# Event pictures, batch 7: the second scenes

**Painted, cut and in the game (2026-12-24).**

Most events are one scene, and one picture tells it. These seventeen pictures are for the fourteen events where one is not enough
(the owner, 2026-12-22: "if you feel an event needs more than one art, just write the prompts, I'll paint it"):

- **The event opens on something else** than its picture shows, by its hidden state: the widow's son found dead under a picture of
  him alive (3 pictures).
- **A choice leads to another place or turns the scene over**: the tomb's officer sits up, the ditch was an ambush, the member
  rides off with the Hunt (14 pictures).

Each is painted in a chat of its own from the paint queue and saved as `art_source/gemini/event_pictures/<event>_<scene>.png`;
Claude cuts them with `tools\cut_places.ps1 -Set events`. The game asks for them by name already (`scripts/data/events.gd`,
`"pictures"` and `"picture"`): one not painted yet leaves the event's first picture on show. The four that follow a picture of
batch 6 wait in the queue until that one is painted, because they attach it.

| Picture | When it shows |
|---|---|
| `battle_widow_son_dead` | the event opens: her son is among the dead |
| `town_widow_return_dead` | the event opens: the company brings only the ring |
| `return_married_back` | the event opens: the member is back, and does not want to talk about it |
| `road_man_in_ditch_ambush` | the wounded man was bait |
| `road_man_in_ditch_carter` | he was not: his wound is bound (and the page after) |
| `road_nokk_rescue` | the others go into the river after the member |
| `road_gallows_crow_grave` | the Barrow-warden buries the hanged man |
| `road_empty_cart_alive` | the cart's owner is found alive |
| `road_empty_cart_robbers` | the men who did it are found |
| `camp_wild_hunt_rider` | the member answers the Hunt, and is gone |
| `camp_grave_goods_polisher` | the member is found polishing asleep |
| `battle_captive_guide_gully` | the captive led the company into a trap |
| `battle_legion_tomb_pay` | the officer lies still among his pay |
| `battle_legion_tomb_wakes` | the officer sits up |
| `town_sweetheart_wedding` | the wedding, whoever pays for it or says the words |
| `town_two_guilds_smashed` | both workshops smashed at once |
| `town_plague_gates_inside` | inside the shut town |

**What a second scene has to do**, for every later one: attach the event's first picture, so the people, the place and the brush are
the same; say who is who from it; and say that the view is new, because Gemini otherwise paints the attached picture again with
one thing changed. The company's member can be a man or a woman of any people, so their face is always hidden, and how it is hidden
is said (`icon_lessons.md`, 1 and 7: never a flat black hole in a hood or a helmet).

<!-- paint-style: style -->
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
>
> **This is a later moment of the story in the first attached picture.** Take from it the painting style, the palette, and the
> people and places named below as "from the attached picture", so that they are recognised at once. **Do not repeat its
> composition**: this is a new view, from another distance and another side, with the people in other places and other poses.

## The event opens on another scene (3)

**`battle_widow_son_dead`** (Red hair: he is among the dead)
<!-- paint: art_source/gemini/event_pictures/battle_widow_son_dead.png | attach: art_source/gemini/event_pictures/battle_widow_son.jpeg | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. -->
> [the style above]
>
> The same battlefield as the attached picture, an hour later, seen **from very low, almost from the grass**, in the last grey light;
> the fires have burnt down to two thin threads of smoke, and a fine drizzle has begun. Across the middle of the frame, close to us
> and large, lies **the red-haired youth from the attached picture, dead**: on his back in flattened wet grass, his head toward
> the left, his face turned to the sky and quite clean, washed by the rain, the thin old scar cutting through one eyebrow, his eyes
> closed. He looks younger than his sixteen years, as if he had fallen asleep in a field. The brown tunic is far too
> big for him and somebody else's sword-belt has been wound twice round his waist; one small dark stain under the ribs is the only
> blood. His open hand lies palm up, a few raindrops standing in it. At the right a mercenary has gone down on one knee beside him,
> cut by the frame at the shoulder so that we see only a muddied cloak, a mailed arm and a bare hand which has pulled off its glove:
> the hand holds **the little carved wooden horse**, stopped in the air a hand's breadth above the boy's chest, not yet put
> down. Behind them, small and blurred by the drizzle, two of the company stand with their helmets under their arms, and one crow walks in the
> grass and does not come nearer. The red of the wet hair is the only warm colour in a picture of pewter grey, dun and dull green.
> **It must not show a gory wound, staring eyes, weeping, or a hero's death on a shield, and the boy is not kneeling or alive**: a
> lad in a man's belt, and a keepsake that has come too late.

**`town_widow_return_dead`** (The widow's door: only the ring)
<!-- paint: art_source/gemini/event_pictures/town_widow_return_dead.png | attach: art_source/gemini/event_pictures/town_widow_return.jpeg; art_source/gemini/event_pictures/town_widow.jpeg | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached pictures. -->
> [the style above]
>
> The widow's cottage from the attached pictures, now seen **straight on and close**, in flat white morning light with no shadows and a
> little old snow along the foot of the wall. The door stands open behind her, and **this time the hearth inside is cold**: a grey
> room, a table laid with two bowls and two spoons. In the centre, on the stone doorstep, **the widow has sat down all at once**, the
> way one sits when the knees go: a small lined woman of fifty in the dark shawl of the attached pictures, fallen back now from her
> grey hair, her knees apart under the patched skirt, her shoes not quite side by side. Her two hands lie open in her lap, one in the
> other, and in the upper palm there is **a thin, cheap brass ring**, so small that we would miss it if she were not looking at it and
> at nothing else. Her face is not crying; it is empty and very attentive, like someone trying to hear a word said in another
> room. A wooden bucket she was carrying has tipped over beside the step, and its water has run out across the mud toward us in one long
> bright tongue. On the right, two or three steps off and cut by the frame, stands the one who gave her the ring: a mercenary seen from
> behind, bareheaded in the cold with the helmet hanging from one hand by its strap. At the left a neighbour, an old man with a hayfork,
> has stopped at the corner of the fence and taken off his cap. Colours: chalk white, ash, weak brown; no fire anywhere.
> **It must not show the red-haired boy, an embrace, a body, warm firelight, or a woman wailing with raised arms**: a doorstep, a
> ring, and two bowls on the table.

**`return_married_back`** (Word from the settlement: "Don't ask")
<!-- paint: art_source/gemini/event_pictures/return_married_back.png | attach: art_source/gemini/event_pictures/return_married.jpeg | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. -->
> [the style above]
>
> The company's camp in the bare forest of the attached picture, but **at night, in steady rain**, seen from close beside the
> fire, under a sagging canvas sheet slung between two trees. An iron pot hangs steaming over good red flames in the middle. To the left of it, on a log with the firelight full on them,
> **somebody has sat down as if they had never been away**: a mercenary in an old travelling cloak black with rain, water still running
> from the hem and the raised hood, bent so low over a wooden bowl that we see only the hood's worn edge, the tip of a red cold nose and the steam
> of the stew. The pack beside them is the same old pack, but tied onto it is **one absurd thing from a house: a good painted
> wooden stool, one of its three legs snapped off short**. The hand that holds the spoon is **raw across the knuckles with a new, badly
> healed scar**, and on one finger there is a pale band of skin where a ring has been. On the other side of the fire
> three of the company, a grey-bearded man with a ladle, a broad woman with a plait, a lean youth wrapped in a blanket, sit
> in a row, bursting with questions; the youth has his mouth open to speak, and **the woman, without looking at him, has laid her whole
> hand over it**. The old one is already holding out the ladle, full, for a second bowl. The drops along the canvas's edge catch the fire like a string of gold beads; behind,
> the blue dark and the black trunks. Colours: ember orange, wool brown, rain blue, one flash of the stool's faded green paint.
> **It must not show a young stranger with a letter, a weeping or drunken figure, or a merry feast**: dry comedy, great
> tact, and stew. The hooded one's face is bowed and lit from below at chin and nose, never a black hole.

## A choice turns the scene over: on the road (6)

**`road_man_in_ditch_ambush`** (The man in the ditch: he was bait)
<!-- paint: art_source/gemini/event_pictures/road_man_in_ditch_ambush.png | attach: art_source/gemini/event_pictures/road_man_in_ditch.jpeg | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. -->
> [the style above]
>
> The same wooded road at dusk as in the attached picture, half a breath after the trap has sprung, seen from **inside the ditch itself,
> looking up**. In the centre, twisting up out of the mud straight at us, is **the "wounded" man of the attached picture**, the same dark
> wet hair, the same pale quilted jacket soaked with blood on the chest; but he is not hurt at all, he is grinning with his teeth
> together, one knee already under him, and his right hand comes round low with **a short broad butcher's knife**. His jacket has fallen
> open, and inside it hangs **a burst pig's bladder, still dripping the red that fooled everyone**. Bending over him, thrown
> back in surprise and seen from behind at the left, is the mercenary who came down to help: a grey cloak flying, one hand flung out, and in
> the other **a roll of clean white bandage that has come loose and is unwinding through the air in a long pale ribbon** across the
> whole middle of the picture. Above them, on the lip of the road, black trunks against a strip of dying orange sky; between the
> trunks two archers have stepped out, wrapped in brush and rags, one still at full draw; three arrows are in the picture: one
> standing in the mud, one through the ribbon of linen, one only a dark streak. Colours: bruise-blue dusk, wet black earth, the strip of
> orange, the white of the linen, the false red.
> **The man must not look like a victim or a corpse, and it must not become a big battle with many fighters**: one liar, one kind
> person, a bandage and three arrows.

**`road_man_in_ditch_carter`** (The man in the ditch: only a hurt man)
<!-- paint: art_source/gemini/event_pictures/road_man_in_ditch_carter.png | attach: art_source/gemini/event_pictures/road_man_in_ditch.jpeg | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. -->
> [the style above]
>
> The same road through the autumn wood as in the attached picture, **up on its grassy edge now, by lantern light**, when dusk has almost
> become night. **The hurt man of the attached picture**, the same dark wet hair and long worn face, sits propped against
> a milestone furred with moss, a horse-blanket round his legs, his blood-stiff quilted jacket cut open and
> **clean linen wound round his ribs**; he is grey with pain, and alive. On his knees, forgotten, lies **a mule's bridle with brass bells, cut
> through with a knife**: all that is left of his living. He is not looking at the person who saved him. He is looking past the lantern at **the
> company's spears and swords, stacked in a neat cone against a tree**, their edges picking up the yellow light one after the other, and there
> is a thought in his face that was not there this morning. Beside him a mercenary kneels, back three-quarters to us, a hood down
> over the brow, biting off the end of the bandage with the teeth while both hands hold the knot. In front, on the ground, a tin
> basin of pink water with the lantern's flame reflected in it. Behind, at the edge of the light, a second mercenary stands guard with
> a spear, turned toward the empty dark trees. Rain has just stopped; every twig holds a drop. Colours: lantern yellow and linen
> white in a deep brown-green night.
> **It must not show an attack, archers, a dying man or a tender painting of a saint**: practical hands, a ruined carter, and
> a decision beginning.

**`road_nokk_rescue`** (The music at the ford: hauled out)
<!-- paint: art_source/gemini/event_pictures/road_nokk_rescue.png | attach: art_source/gemini/event_pictures/road_nokk.jpeg | prefix: Create an image, 16:9, in exactly the same painting style, palette and light as the attached picture. -->
> [the style above]
>
> The same dark northern ford as in the attached picture, seen **from the middle of the river looking back to the bank**, at the instant
> the music stops. Across the whole width of the picture, from the right bank into the deep water, stretches **a human chain of the
> company, hand to wrist, hand to wrist**: on the shore a huge man with his boots dug in among pine roots, one arm hooked round a
> trunk that bends; then a woman to her thighs in foam, teeth bared with the strain; then a third to the chest; and at the end of the chain, in the
> centre of the frame, the last one has **both fists in the belt and collar of the enchanted one** and is heaving
> backward. The enchanted one, in mail and an open iron cap, is up to the armpits in black water, body slack, head fallen back on the
> rescuer's shoulder, water streaming from the hair across the eyes and cheeks; **one arm is still stretched out, fingers open, toward the
> rock**. And at the left, close to us, stands **the rock from the attached picture, empty**: only a sheet of water pouring off it as
> if somebody had that moment slid away, a twist of green river-weed, and **the old dark fiddle's bow left lying across the wet stone**. In the
> black water at its foot a white shape is going down: the long pale head and mane of **a horse, half foam**, one calm eye turned back.
> Cold teal and black-green, silver water, the pale hands the brightest thing.
> **It must not show the Nøkk himself, a ghoul, a drowned corpse, or a sea storm**: he has gone, he is not angry, and he can wait.

**`road_gallows_crow_grave`** (The gallows: "Thank you"; again, 2026-12-23: the first, kept in `event_pictures/first/`, has a crow as big as the grave-digger's chest, as the prompt asked
for it "large")
<!-- paint: art_source/gemini/event_pictures/road_gallows_crow_grave.png | attach: art_source/gemini/event_pictures/road_gallows_crow.jpeg | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. | note: again: the crow its true size, on the spade -->
> [the style above]
>
> The crossroads of the attached picture toward evening. **We are close to the two who are talking**, no further than the other side of a small grave, our eye at the height of a kneeling person's chest. The cloud has lifted a finger's breadth along the horizon, and one low band of
> tarnished yellow light runs through under it and along the grass.
>
> On the right of the middle, seen from the waist up behind a **new, narrow, well-made mound of dark wet earth edged with flat stones**, kneels the grave-digger: one of the company in a long earth-coloured hooded coat, sleeves rolled over strong, muddy forearms, a bone charm on a cord at the wrist; the hood hides the brow and
> eyes, and the yellow light catches the mouth and chin, perfectly serious, as one listens to a neighbour. The digger's hands hold **the short iron-shod wooden spade upright in front of them, its blade in the earth**; and **on the top of its handle, face to face with the hood, a forearm's length away, sits the crow
> from the attached picture**. It is **a crow of a crow's size: from beak to tail as long as the digger's forearm, its head no bigger than the digger's fist**; its feet just close round the handle. Glossy blue-black, a white scar in the beak. It has lowered its head and half opened one wing toward
> the hood, **like a man making a bow with his hat**. The bright band of sky lies exactly behind the bird, so that, small as it is, its black shape is the first thing we see.
>
> At the head of the grave, at the left, instead of a cross, the dead man's two broken shoes stand side by side. Beyond them, at the left edge and further off, the foot of the gallows and **a cut end of rope turning in the wind, nobody on it**. Far back on the road the rest of the company waits by the mule, very small, and not
> one of them has come any nearer.
> **It must not show** a giant bird: no crow as big as a head, a chest or a dog; nor the hanged body, a skeleton, glowing eyes, a flock of crows or a churchyard: one grave, one bird with good manners, one person who is not surprised.

**`road_empty_cart_alive`** (Nobody on the box: the hat's owner)
<!-- paint: art_source/gemini/event_pictures/road_empty_cart_alive.png | attach: art_source/gemini/event_pictures/road_empty_cart.png | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. -->
> [the style above]
>
> Half a league back along the willow road of the attached picture, the mist thinning to a white glare. We look across the road **into the ditch
> under a bare blackthorn hedge**, and there, sitting bolt upright in a foot of brown water as if in his own armchair, is **the owner of
> the green hat, alive and absolutely furious**: a stout, bald man of sixty with a magnificent ginger-and-white moustache full of
> mud, a purple face, a merchant's good plum-coloured coat ripped from shoulder to cuff, thorns stuck in his bald head like pins. With his right
> hand he is **holding his own left forearm shut**, blood between the fingers; and since he has no hand left to shake he is
> swearing with his whole head, eyes popping, mouth wide open, breath steaming, at the sky, the robbers, the horse and the
> company alike. In front of him on the bank crouches one of the company with a strip of linen ready, seen from behind, leaning back a
> little as one leans from a hot oven; another, a tall hooded woman, stands on the road and holds out to him, very politely, by its
> brim, **the green felt hat with the pheasant feather**. Behind them the old white cart-horse from the attached picture looks
> over the hedge with its ears forward, chewing. Hoof-marks and a long slide in the mud show where he threw himself off and
> rolled. Colours: bone white, thorn black, mud, the plum coat, the green hat, a little true red.
> **It must not look like a dying man, a corpse, a fight, or a cartoon**: a real wound, real mud, and the most living man on the road.

**`road_empty_cart_robbers`** (Nobody on the box: something under a cloak)
<!-- paint: art_source/gemini/event_pictures/road_empty_cart_robbers.png | attach: art_source/gemini/event_pictures/road_empty_cart.png | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. -->
> [the style above]
>
> A hollow beside the willow road of the attached picture, roofed over by the drooping black twigs of one enormous old pollard willow; the mist
> outside is white, and everything under the tree is brown gloom. We stand at the edge of the hollow, just arrived. **Four men are sitting round
> an upturned crate on which coins have been counted into four little towers, one of them lower than the others**, and all four have just
> lifted their heads and are looking at us. That is the picture: four faces, no two alike, with no surprise in them: a
> grandfatherly one in a knitted cap, a coin still between finger and thumb; a very handsome one with a broken front tooth and a woman's
> fur collar; a boy of fifteen gnawing a chicken leg, who has stopped chewing; and nearest to us, side-on, a massive man with a
> neck like an ox and a stiff leg stuck straight out, whose hand has **already, without hurry, closed round the haft of the hatchet standing in
> the crate**. Behind them, at the foot of the trunk, half in the ferns, lies **something long and still under a good plum-coloured travelling cloak**,
> only the soles of two well-made boots showing, toes up; one of the robbers is drying his socks on a twig just above it. A purse
> turned inside out, a cut strongbox strap, a tin mug. No movement at all except a drip from the willow. Colours: mould
> brown, moss, fog white behind, the wine-dark cloak and the small cold shine of silver.
> **It must not show a fight in progress, masks, a jolly bandit camp with a fire, or the dead man's face**: silence, four
> men at work, and the moment before somebody stands up.

## A choice turns the scene over: at camp (2)

**`camp_wild_hunt_rider`** (The Wild Hunt: it is answered)
<!-- paint: art_source/gemini/event_pictures/camp_wild_hunt_rider.png | attach: art_source/gemini/event_pictures/camp_wild_hunt.jpeg | prefix: Create an image, 16:9, in exactly the same painting style, palette and light as the attached picture. -->
> [the style above]
>
> The moor and the storm of the attached picture, but now we are **up in the air among the clouds, level with the riders, looking down**. In
> the middle of the frame, huge and close, seen from behind and a little above, **a black horse climbs the sky at full gallop**, its
> hooves striking sparks and torn wisps from the top of a cloud as if from a hill road, its mane and tail blown out like smoke; and on
> its bare back, bent low, both fists wound in the mane, rides **one of the company in the plain clothes of someone just out of their
> blankets**: a linen shirt flattened by the wind, one boot on and **one foot bare**, a grey blanket still caught round the shoulders and
> flying out behind like a cloak, the hair blown forward so that the face cannot be seen. From above right **the one-eyed old huntsman of the
> attached picture**, wide-brimmed hat, long grey beard, spear, has turned in the saddle on his great black horse and holds out to
> the newcomer, at arm's length, **a curved hunting horn with a silver rim**; his one eye is bright with something like welcome. Two of the
> black hounds with ember-red eyes run alongside, looking up at the new rider the way dogs look at someone they already know. Around
> them the smoky orange light of the torches. And below, through a ragged hole in the cloud, terribly small and far down, is the
> camp: **one spark of fire, two scraps of tent, and three tiny figures standing with their faces turned up**; one has run a few steps
> with a hand raised. Colours: storm black and slate, torch orange, the pale shirt.
> **The riders must not be ghosts, skeletons or white-haired grey shapes on white horses, and the newcomer is not frightened or dragged**: it
> is glorious, and it is the worst thing that could have happened.

**`camp_grave_goods_polisher`** (What the dead keep: who does it)
<!-- paint: art_source/gemini/event_pictures/camp_grave_goods_polisher.png | attach: art_source/gemini/event_pictures/camp_grave_goods.png | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. -->
> [the style above]
>
> The moorland camp of the attached picture in the dead of night, seen from very near, **across the bed of red embers**, which is the only light.
> Behind it, filling the middle of the picture, **one of the company sits cross-legged on the frozen ground, fast asleep and working**: in a
> crumpled undershirt with a blanket slipped to the hips, the head sunk forward and to one side so that loose hair hides the eyes
> and only a slack, peaceful, slightly open mouth shows in the red light. The hands alone are awake. In the lap, held as one holds a baby,
> lies **the thin gold mask of the bearded man from the attached picture**, and the right hand goes round and round on its cheek with a
> scrap of wool; **the fingertips are rubbed raw**, and there is a small smear of blood on the gold, which is being
> polished away. The other treasures of the attached picture, the ivory comb with garnets, the bronze arm-ring, the four coins,
> already lie finished in their straight row at the edge of the embers, throwing little red points of light up onto the sleeper's chin. On
> the right two of the company have crept up with a shuttered lantern, a small freckled human woman and **a dwarf**, no taller than her shoulder and twice as broad,
> with a big blunt nose, a ruddy face and a great red beard in two braids, a blanket round him like a cloak; she has one hand stretched out to
> touch the sleeper's shoulder and has not dared, he has crammed his thick knuckles into his mouth and we cannot tell **whether it is to stop a laugh
> or a scream**. Frost on every blanket behind them, black sky, the standing stones. Colours: ember red and old gold, everything else
> nearly black, the frost a faint green-grey.
> **It must not show a ghost, a skeleton, open or glowing eyes, a gnome or a pointed hat, or anyone possessed in a theatrical way**: a tired person, asleep,
> doing a servant's work for somebody who is not there.

## A choice turns the scene over: after a battle (3)

**`battle_captive_guide_gully`** (The captive: a gully full of friends)
<!-- paint: art_source/gemini/event_pictures/battle_captive_guide_gully.png | attach: art_source/gemini/event_pictures/battle_captive_guide.jpeg; art_source/gemini/peoples/winged.png | prefix: Create an image, 16:9, in exactly the same painting style and palette as the first attached picture. | note: one of the company is of the winged: a hawk's head, never a gargoyle or an angel -->
> [the style above]
>
> The bottom of **a narrow, crooked gully** in the hills of the attached picture, two walls of wet black shale leaning toward each other so that
> the sky is only a jagged white crack that runs across the top of the picture; a thin stream among fallen stones, a dead sheep's skull, no way out but
> the way in. We are at the back of the company, looking along it from behind: five or six mercenaries in single file, helmets and cloaks and
> shoulders, **all stopped in the middle of a step**, the nearest one's shield just beginning to come up. **The third in the file is one of the winged folk**, a people
> with a hawk's head: from behind we see a sleek walnut-brown feathered head turned a little, so that the short hooked beak shows against the light, a plain
> padded coat, and two great brown feathered wings folded tight, which **scrape the wet rock on both sides: there is no room here to open them**. (The second
> attached picture is pixel art and shows only what this people looks like; take nothing else from it, and paint them as the rest is painted.) Ahead of them, in the centre
> of the frame where a shaft of white light falls to the gully's floor, stands **the captive of the attached picture**, the same bearded
> man in a ragged brown fur-collared coat. He has turned round to face them. **He has slipped his ropes and is holding them out in one hand, neatly
> coiled, as one gives back something borrowed**; the other hand scratches his beard; and on his face is a small, embarrassed, not
> unfriendly smile, the smile of a man at whose house it has turned out there are other guests. And all along both rims, high
> up, black against the white crack of sky, **shapes are standing up, one after another**: a dozen crouched and rising silhouettes
> with bows, spears and lifted stones, too dark against the light to tell what they are or even whether they are men, small and large
> ones. A trickle of pebbles, knocked loose, is falling down the left wall and is the only thing that moves. Colours: slate black, cold
> white, the brown coat, the pale rope.
> **It must not show the fight, a wide valley, clear faces, armour or skin on the ambushers, spread wings, an angel, a gargoyle or a second winged one**: the ambushers are only outlines; the one clear
> face is his.

**`battle_legion_tomb_pay`** (The legionary's tomb: his pay, never spent)
<!-- paint: art_source/gemini/event_pictures/battle_legion_tomb_pay.png | attach: art_source/gemini/event_pictures/battle_legion_tomb.jpeg | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. -->
> [the style above]
>
> Deep under the hillside of the attached picture, at the bottom of the stairs: a low, dry, barrel-vaulted burial chamber of pale southern
> stone, its plaster painted long ago with a faded garden of lemon trees and small birds, now flaking. The view is **along the length of the
> room from the foot of the bed**. In the middle, on a plain stone couch, lies **an officer of the old empire, dead for a thousand years and perfectly
> in order**: a brown, dry, dignified skeleton in a bronze muscle cuirass gone green, the crested helmet set beside the
> head, its horsehair turned to grey fluff, a short sword laid along the leg, the finger-bones folded over the hilt. **Round the couch, in
> dozens of small identical clay jars standing in ranks like soldiers on parade, is his pay**; most are still sealed with
> wax, but the nearest three have cracked with age, and out of them **silver coins have run down over the step in a frozen
> little waterfall**, dull grey with dust except where one mercenary's torch finds a clean edge. That mercenary stands at the right, bent
> under the vault, one hand cupped round the flame to keep it quiet, a deep hood drawn forward so that only the jaw and the held breath show; and
> **tiptoes**: one boot is lifted, looking for a place among the jars to come down. One line of footprints in the dust leads in
> from the stairs, where a thread of daylight falls. Colours: honey stone, green bronze, dust grey, the small warm torch.
> **It must not look like a dragon's hoard, a pharaoh's golden tomb, or a skeleton that moves, and nothing glows**: a careful man's savings, and a
> careful thief.

**`battle_legion_tomb_wakes`** (The legionary's tomb: the officer sits up)
<!-- paint: art_source/gemini/event_pictures/battle_legion_tomb_wakes.png | attach: art_source/gemini/event_pictures/battle_legion_tomb.jpeg | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. | note: Paint this after battle_legion_tomb_pay; if you like that chamber, attach it too. -->
> [the style above]
>
> The burial hall under the hillside of the attached picture, seen **from the stairs, over the shoulders of the company**, by the light of a torch that
> has just been dropped: it lies on the floor in the middle foreground, still burning, and lights everything **from below**, throwing
> enormous shadows up a long barrel vault of pale stone. At the centre, on a stone couch, **the officer has sat up**: a dry brown
> skeleton in a green bronze muscle cuirass, straight-backed as a man woken by a trumpet, his crested helmet already in his hands and
> **halfway to his head**, the two empty sockets turned patiently to the door. Dust is still pouring off his shoulders in two thin
> streams. To left and right of him the walls are cut with long shelves, three high, like bunks in a barracks, and **on every shelf, all down
> the hall into the dark, dead legionaries are getting up at the same instant with the same movement**: one hand on the edge, one
> on the shield, forty right feet coming down together; rusted segmented armour, cheek-pieced helmets, tall curved rectangular
> shields with the red paint flaking. The repetition is the horror of it: not a mob but a drill. In the near foreground, large and
> dark, the backs of two of the company: one has flung out an arm across the other's chest to push both of them back up the
> stairs. Colours: torch orange from below, bone brown, verdigris, dull red shields, black vault.
> **No glowing eyes, no green or blue magic light, no rotting flesh, no clawing zombies, no snarling skulls**: they are
> soldiers, they have heard the alarm, and they are in no hurry.

## A choice turns the scene over: in a settlement (3)

**`town_sweetheart_wedding`** (Someone in the settlement: the wedding)
<!-- paint: art_source/gemini/event_pictures/town_sweetheart_wedding.png | attach: art_source/gemini/event_pictures/town_sweetheart.jpeg; art_source/gemini/peoples/centaurs.png | prefix: Create an image, 16:9, in exactly the same painting style and palette as the first attached picture. | note: a centaur woman stands at the end of the company's line; count her legs, four -->
> [the style above]
>
> The poor thatched village of the attached picture on the evening of the wedding: a wet lane, a sky of torn violet cloud, and in the middle of it all
> **a very old, hollow, lightning-split oak that serves the village as its shrine**, a small weather-worn wooden saint standing inside the
> hollow with a dozen tallow stubs burning round its feet, so that the tree is lit from within like a lantern. Before it, seen from
> behind and dark against that glow, stand the two who are marrying, close together, **their joined hands raised between
> them and bound round and round with a strip of undyed linen**. One wears a mercenary's battered shoulder-plate and mail under a
> crown of ivy and rowan berries, the sword-belt hanging off on somebody else's arm; the other wears a brown homespun
> cloak, the hood up, wreathed with the same red berries. Neither face can be seen; their foreheads almost touch. On the left are the
> villagers: a grandmother in her one good apron, wiping her nose on it; a fiddler tuning; two small girls holding a third up
> to see; a long plank table on barrels with bread, a cheese, one roast goose for forty people. On the right, awkwardly in a line,
> stands **the company, scrubbed, with wet combed hair and all their scars**, hands not knowing what to do without weapons: a giant with a
> flower behind his ear and tears running openly into his beard, a hard-faced woman staring very fixedly at the sky, and **between them a gap
> just one person wide, which nobody has closed up**. At the far end of the line, a head taller than the others, stands **a centaur woman**: a human woman in a mended grey wool
> coat, with a long brown braid, down to the waist, and from there the body of a small sturdy dun horse on four dark legs, brushed until it shines; somebody has plaited rowan berries into her
> tail, and she looks round at it, not sure what she thinks. (The second attached picture is pixel art and shows only what her people looks like; take nothing else from it, and paint her as the rest is painted.) Their packs lie ready by the road behind them. Colours: tallow gold, violet dusk,
> mud brown, the red berries.
> **It must not look like a noble wedding, a white dress, a church, a merry peasant dance or a summer's day**, and nobody is riding a horse: happiness, in the cold,
> with a gap in the line.

**`town_two_guilds_smashed`** (One contract, two weavers: in agreement at last)
<!-- paint: art_source/gemini/event_pictures/town_two_guilds_smashed.png | attach: art_source/gemini/event_pictures/town_two_guilds.png | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. -->
> [the style above]
>
> A steep, narrow street of leaning timber houses a quarter of an hour after midnight, wet cobbles, a small hard moon. **On both sides of
> the street a workshop has been wrecked**: on the left a door off its hinges, a loom pushed half out through a broken window like a
> rib-cage, and **crimson wool spilling down the steps**; on the right the same ruin, and **indigo wool**; the two spills of unravelled
> thread have run down over the cobbles and met in the gutter, **where they are hopelessly tangled together in one long red-and-blue
> river that flows straight toward us**. And down the middle of that river, side by side, in step, come **the two master weavers of the attached
> picture**: the immensely tall thin one, now in a nightshirt with the crimson gown thrown over it and his pointed beard in a curling-cloth, and the
> short wide bald one with the blue hands, in one slipper. They carry one lantern between them, each with a hand on its ring; each has his
> other arm stretched out and is **pointing at exactly the same spot, which is us**; and their two utterly different faces wear
> one and the same expression. Behind them, sheepish, trudge the apprentices, red caps and blue caps mixed up on the wrong heads, one with a black
> eye. In the near foreground, dark and from behind, cut at the shoulders by the frame's lower edge where their heads are turned to each other in
> profile, are two of the company who had been sitting on a doorstep exactly halfway between; one is slowly **pushing a leather purse out of sight
> behind the other's back**. Shutters opening above, a candle, a nightcap. Colours: moon grey and lantern yellow, and the crimson
> and indigo.
> **It must not look like a riot, a fire, a murder or a slapstick cartoon**: two ruined, tired, furious men who have finally found
> something to agree on.

**`town_plague_gates_inside`** (Shut gates: the empty streets)
<!-- paint: art_source/gemini/event_pictures/town_plague_gates_inside.png | attach: art_source/gemini/event_pictures/town_plague_gates.jpeg | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. -->
> [the style above]
>
> Inside the walls of the plague-shut town of the attached picture, at noon, under a low yellow-grey sky thick with the smoke of the pyres. The
> main street runs away from us, wide, crooked, **completely empty**, as clean of people as a dry riverbed; grass has begun to show between the
> cobbles. All the shutters are closed, and **a white chalk cross is on every second door**, the farther ones only pale scratches in the haze.
> In the middle of the street stands the town's well, and round its rim **somebody has set out food for the houses that may not open:
> thirty bowls in a ring, each with a wooden lid and a pebble on it**, and only a few have been taken. Beyond, very small, a
> hand-cart waits with its shafts on the ground, a grey sheet over it, a pair of thick gloves laid on top. The only living thing in
> the whole length of the street is **one white goose, walking down the exact centre of it toward us, as if it owned the
> town**. At the left edge, in the shadow of a small side door in the wall, just let in, stand three of the company: wet cloths tied over nose and
> mouth, only their eyes and brows showing between scarf and helmet rim; the first holds an arm out to keep the others from
> touching the door-post, the last looks back, because somebody outside is already closing it. High on the right, behind a pane of
> horn, there is the dim shape of a child's hand laid flat against the window. Colours: sulphur grey, chalk white, dead timber, the goose
> almost shining.
> **It must not show corpses, heaps of dead, beaked plague-doctor masks, rats or a skeleton with a scythe**: a tidy, silent town, holding
> its breath.

**`road_boginka_hag`** (The cradle in the reeds, when it was no child)
<!-- paint: art_source/gemini/event_pictures/road_boginka_hag.png | attach: art_source/gemini/event_pictures/road_boginka.png | prefix: Create an image, 16:9, in exactly the same painting style and palette as the attached picture. -->
> [the style above]
>
> The reeds and the willow cradle are those of the attached picture, a moment later and from close by. Deep in tall ochre reeds at dusk, seen from close by, as if we stood to the thighs in the water ourselves. **The main subject is the Boginka**, half turned to us just right of the middle, risen out of black water to her hips: a tall, stooped, broad-boned woman made of the bog, her skin **peat brown, wet and finely creased like old leather**, strong and well fed, never starved. Her face is a **mother's face of fifty, broad and soft**, the large dark wet eyes full of tears, the mouth just closing on a word: she is terribly, humanly disappointed. Her hair is a mass of **rust-brown rush roots**, dripping, and over it, knotted neatly under the chin, sits a clean **grey-white kerchief**, the lightest thing in the picture. Her arms are far too long: they are bent before her, elbows out, the big gentle hands still curved round the shape of something that has just been pulled out of them.
> At the left, close to her, **a willow cradle rocks**, tipped toward us so that we see into it: it is packed with bright wet green moss, tucked in under a corner of blanket, with a small hollow where a head would be. Between cradle and woman the water is torn white, and at the left edge, cut by the frame, two mercenaries haul a third backward by his belt and collar: a bareheaded man, soaked, mouth wide open for air, peat streaming from his sleeves; one of those who pull is a broad dwarf with a red beard tucked into his jerkin, up to his chest in it. Cold violet dusk behind the reeds, a last strip of yellow low in the sky. Colours: peat, rust, ochre, black water, one grey-white and one green.
> **She must not look like a ghost, a banshee with silver hair, a grey ghoul, a corpse, a witch with a hooked nose, or a nymph**, has no claws and no fangs: the horror is how much she wanted it.
