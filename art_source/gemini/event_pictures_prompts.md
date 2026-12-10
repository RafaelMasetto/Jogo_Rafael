# Event pictures: Gemini prompts (step 15f, the plan's 14c), batches 1 and 2

A painted picture at the top of each event's window (`docs/events.md`, *Pictures*). The owner paints them in
Gemini by hand with these prompts (the rule in `CLAUDE.md`); Claude crops, shrinks and places them in the window.
Until an event has its own, the window shows a stand-in (the main menu's backdrop).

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

## The style (the same at the start of every prompt)

> A wide 16:9 painted illustration for a grim, low-fantasy mercenary game. Painted style: detailed but
> restrained, clear shapes, visible brushwork, a clear light side and shadow side, deep shadows. Dark, muted,
> weathered colours: soot, mud, dark timber, wet grey stone, worn iron, dull brass; deep red only for blood.
> Cold overcast daylight unless the scene says firelight. Grim, bleak, weathered, muddy, crooked, sagging, cold;
> nothing lush, bright, cheerful or heroic. A plain, worn medieval world with a little folklore, no high magic.
> Keep the main subject in the middle band of the picture, with calm sky or ground above and below it that
> can be cropped away. No text, no letters, no signs with writing, no borders, no frames, no interface. Any
> banners or flags are plain undyed cloth with no emblem.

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
> Night: a mercenary asleep by a dying fire, face twisted in a nightmare, and squatting on the sleeper's chest a
> small grey grinning shape with long fingers, half lost in shadow; the others asleep around them. Low red embers,
> deep shadows, a folk-tale dread, nothing gory.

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
