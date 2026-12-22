# Events with choices, and the company's mood

Decided with the owner on 2026-12-10. This is the design for step 15 of `docs/todo.md`, the way
`docs/characters.md` was for step 12. Numbers marked *draft* are starting points to tune in play.

## The idea

Small happenings that interrupt the map: a text, a painted picture, two to four choices, and what follows.
They make the road feel lived in, give the company's people a story, and tie into what the game already has
(gold, wounds, reputation, Glory, recruits, traits, the regions' folklore, warbands and lairs).

## Where and how often

- **Four places** (the owner's choice: all of them):
  - **On the road**, while the company travels: a broken cart, a stranger, tracks, a creature of the region;
  - **At camp**, while camped: a night visitor, a quarrel by the fire, a sleeper with nightmares;
  - **Entering a settlement**, on a visit, before its window opens: a beggar, a feud, a fair, a noble's request;
  - **After a battle**, on the field, before the end window: a dying enemy begs, a cursed-looking blade.
- **About one every 2-3 days** *(draft)*. A clock counts the days since the last event; the chance of one grows
  with it, so two never come back to back and a long dry spell ends. Road and camp events roll as time passes;
  settlement and battle events roll on arriving or on winning (not every visit or every fight: *draft* 1 in 4).
- Each event has its own **cooldown** (*draft*: 30 days, some once a campaign), so repeats are rare.
- An event can need things to come up at all (its **conditions**): a region (the Nøkk only in the North, at a
  river), terrain (forest, river, snow), a settlement kind, someone in the company with a background, trait or
  race, a mood, enough gold, a wounded member, a contract of some kind, a Glory tier, a flag from an earlier
  event. The game picks among the events whose conditions hold, weighted (*draft*: rarer ones weigh less).
- Time stops while an event window is open.

## The event window

- A painted picture at the top, the event's title, its text (a few short paragraphs; the names of the company's
  people filled in), then the choices as buttons.
- **Outcomes are hidden** (the owner's choice): a choice shows only its story text. It may say what the company
  offers in its own words ("Give her twenty gold"), but never the odds or the results. A choice the company
  cannot make is not shown (not enough gold), unless showing it greyed tells the story better.
- **Choices from the company's people**: some choices only appear when someone qualifies, and name them:
  "[Hunter] Eirik reads the tracks", "[Farsighted] Ada spots something on the ridge", "[Dwarf] Brokk knows this
  stone". Backgrounds, traits and races all open choices this way.
- After choosing, a **result page**: the text of what happened and a plain list of exactly what changed (+35 gold,
  Eirik: a broken rib, 9 days; Reputation with Hollin: +5; Ada gains the trait Brave), then *Continue*. A choice
  can lead to a second page with its own choices (a short branch), *draft* at most three pages deep.
- The log keeps a line for each event and its result.

## What a result can do

- Gold up or down; items gained (from the market lists or the loot tables) or lost from the stash.
- **Injuries** to a member (`Combatant.add_injury`), healing them, or time lost (a day or two of waiting).
- **XP** for a member or the company.
- **Reputation** with the settlement or house (a reputation event with its own reason, as contracts do), and
  **Glory**.
- **Mood** up or down, for one member or everyone (see below).
- **Traits**: gain or lose one (the owner's choice: traits can change). Never two that contradict (a new
  Brave removes Craven); race traits never change.
- **A recruit joins**, free or for a price: someone made like a tavern recruit, with a background that fits.
- **A fight**: the choice starts a battle with the event's own enemies (ambushers, a creature, an angry mob),
  on the terrain where the company stands; the event can have a page for winning and one for losing.
- **A member leaves**, only in the ways below; **no one dies from text alone** (the owner's choice).
- **A mark for later** (see *Chains*): a flag, or a follow-up event set to come in some days.
- **The map**: a lair or a warband revealed, a contract offered, a rumour.

## The company's mood

New with this step: every member has a **mood**, apart from battle morale.

- A number, *draft* 0 to 100, starting at 60 for a new recruit, shown on the sheet and the company list as a
  word and a colour: **Content** (60+), **Restless** (40-59), **Unhappy** (20-39), **Ready to quit** (below 20).
- **What lowers it**: a missed payday (sharply: *draft* -20; Greedy more, Frugal less); **a lost battle or a
  retreat** (the owner's ask); a friend's death in battle; being wounded; long marches without a night in a town;
  a wage low for their level; events.
- **What lifts it**: **a won battle** (the owner's ask; more for a hard one); loot and contract pay shared out;
  a night at an inn; a raise; a feast or a good event; levelling up.
- It drifts slowly back toward 50 when nothing happens *(draft)*.
- Traits play in: Greedy cares about pay, Hot-headed swings faster, Steady swings slower, Brave shrugs off
  defeats *(draft)*.
- In battle *(draft, open)*: an Unhappy member has a little less Resolve; a Content one maybe a little more.

### Wages and desertion

- **No more instant desertion when the gold runs out** (today `Game._pay_wages` sends someone away at once).
  A missed payday hits everyone's mood instead, so a broke company slides toward desertion events.
- **Only a member at the bottom (Ready to quit) can get a desertion event**, so the player sees it coming and
  has had chances to fix it. The event gives a choice: raise their pay, plead, promise the next contract's
  share, let them go, threaten them... Each has a chance to work or fail, hidden like any outcome (a raise
  works more often than a plea; a Greedy one listens to gold, a Brave one to shame).

## Losing a member

Losing someone is harsh, so **the player always has a hand in it** (the owner's rule):

- either the player **gives their blessing** (a member falls in love and wants to marry and stay in the
  village; a monk is called to a shrine; a farmer's family needs him for the harvest), and could have said no,
  at a cost to that member's mood;
- or the member is **Ready to quit** after a slide the player could see, and the desertion event offered a way
  to keep them.

**Those who leave usually come back.** A member who leaves gets a follow-up set for some days later: the one
who went off with the stranger turns up again with the stranger, and asks to rejoin, with new items, skills or
traits from where they went; the married one sends their brother, or rejoins when the marriage sours. Their
character is kept (stats, level, skills) while they are away, so the one who returns is the same person.

## Chains

A choice can leave a mark that a later event looks for (the owner's choice: simple chains):

- **Flags**: named marks on the campaign ("spared_the_thief", "helped_hollin_mill"), some tied to a settlement
  or a member; an event's conditions can need or forbid a flag.
- **Follow-ups**: an event set to come after some days (*draft* 5 to 20), maybe only where something holds
  (back in that settlement, on the road in that region).
- Examples: the thief you spared turns up as a recruit or robs you; the village you helped sends someone to
  join; the member who left comes back.

## Pictures

**More than one where an event needs it** (the owner, 2026-12-22): when an event opens on another scene by its hidden state (the
widow's son found dead) or a choice turns the scene over (the tomb's officer sits up), that scene has a picture of its own, named
`<event>_<scene>`: `"pictures": {state: name}` on the event, `"picture": name` on the outcome (`scripts/data/events.gd`). It stays on
the pages after it, and until it is painted the event's first picture shows. The first seventeen, for fourteen events, are in
`art_source/gemini/event_pictures_scenes_prompts.md`. A new event is written with this in mind; most still need only one.

**One painted picture per event** (the owner's choice), in the step 10 direction (`docs/world_art_prompts.md`),
like the large illustrations of step 14b (320x180 shown at 4x). **Painted by the owner in Gemini, from prompts**
(the owner's rule, in `CLAUDE.md`): Claude writes one prompt per event into
`art_source/gemini/event_pictures_prompts.md` (a shared style block, then each event's scene, and where to save
the file), the owner paints them by hand and saves them in `art_source/gemini/event_pictures/`, and Claude cuts
and shrinks them as the places of step 14b (a wide strip, kept painted, not snapped to the palette) and wires them in. Not PixelLab, and not
`tools/gemini_image.ps1`. The prompts come in batches as the events are written; for later batches the owner gives
Gemini a kept picture as the style to match. A placeholder picture stands in until an event's own is painted.
Step 14c is this.

Later (15g, the owner's wish): a settlement event may have a picture by the settlement's wealth, a little more
cheerful in a big, prosperous city (a richer fair), still grimdark; see `docs/todo.md`, step 15g.

## The first batch

**40 or more events** (the owner's choice) before the step is called done, about ten per place, a fifth of them
with regional folklore. They are written in full, in both languages, in `docs/event_texts.md`, in batches the
owner reviews (batch 1, twelve events for 15b, is written and in the game; batch 2, nine for 15c, is written for review). A first list to write from *(draft)*:

**On the road**
1. A cart with a broken axle and a frightened merchant (help: time and goodwill; rob him: gold and bad repute;
   [Blacksmith] fix it fast).
2. Fresh tracks off the road ([Hunter], [Trapper] read them: a deer for a feast, or the warband's camp).
3. A wounded man in the ditch, maybe bait for an ambush ([Farsighted] spots the archers; help him: a fight or
   a grateful recruit).
4. A toll at a bridge, by men who are not the lord's (pay; refuse: a fight; [Watchman] calls their bluff).
5. Pilgrims who ask for an escort to the next settlement (slower travel, reputation, a monk's blessing).
6. A peddler with a "magic" amulet (buy: a real accessory or a fake; [Thief] sees the trick).
7. A gallows with a body still warm, and a crow that talks (folklore; [Barrow-warden]).
8. *(North)* A Nøkk playing at a river ford; someone wades toward the music ([Steady] holds them back; Brave
   gained or a member nearly drowned: an injury).
9. *(East)* The Leshy leads the company astray in the forest (days lost; an offering; [Forest-born] finds the
   path).
10. *(Heartlands, legendary)* The Wild Hunt crosses the sky: hide, watch, or join it (once a campaign; a member
    may ride off with it and return changed: the follow-up).
11. A deserter from a lord's army begs to join (a recruit; that house's reputation if found out: a chain).

**At camp**
12. A quarrel by the fire between two members (side with one: moods; [Hot-headed] it comes to blows: an injury).
13. An Alp sits on a sleeper (*Heartlands*): nightmares, mood down; [Monk] drives it off.
14. A homesick farmer wants to go home for the harvest (the blessing: leaves, comes back after the season).
15. Someone sneaks off at night: a Ready-to-quit member (the desertion event; see *Wages and desertion*).
16. A stranger asks to share the fire and tells of a treasure (a rumour: a lair revealed; or a thief).
17. Wolves circle the camp (a fight, or [Hunter] keeps them off with fire).
18. A night of stories: the veterans teach the young ones (XP for the lowest levels; [Border veteran]).
19. A member's old wound flares up (an injury; rest a day; [Monk] eases it).
20. Bad meat: half the company falls sick (injuries or days lost; [Frugal] kept better food).
21. A member falls for someone met on the road: the marriage asks for a blessing (leaves; a chain).

**Entering a settlement**
22. A beggar child asks for coin (give: mood and repute; [Rat-catcher] knows the story).
23. A brawl in the tavern started by a local bully ([Fair champion] takes him on; a fight with no deaths).
24. The house's steward asks a favour off the books (gold and house reputation; rivals' anger).
25. A fair: games of strength and archery (XP and gold; [Strong], [Farsighted] win more).
26. A plague scare: the gates are shut to strangers (pay, wait, or sneak in).
27. A local accuses a member of an old crime ([Thief], [Raider], [Turncloak]: hand them over, pay, or stand by
    them: reputation against mood).
28. A smith offers to reforge a weapon cheaply, if the company brings him ore (a chain).
29. A widow asks the company to find her son, who left with raiders (a contract-like chain).
30. A recruit in the square who will only join if someone beats them in a duel.
31. The town celebrates a saint's day (a feast: mood up; a pickpocket: gold down).

**After a battle**
32. A dying enemy begs for mercy (spare: a prisoner to sell, a rumour, or a knife in the back later; finish
    him: mood of the Steady and the Hot-headed).
33. A blade on the field that hums ([Barrow-warden] says leave it; take it: a good weapon or a curse, a chain).
34. Villagers come to strip the dead before the company does (share, chase them off, or [Shepherd] talks).
35. A captive offers to lead the company to his band's camp (a lair revealed, or a trap).
36. A member saw a friend fall and wants to bury him properly (time; mood).
37. An enemy's banner: keep it as a trophy (Glory) or sell it.
38. A wounded enemy beast: kill it, leave it, or [Hunter] tames it (a war dog later, if animals ever join).
39. *(West)* A Banshee wails over the field: mood down for all; [Brave] steadies them, and a Craven one may lose
    Craven.
40. *(South)* An old legionary's tomb opened by the fight (treasure or the Dead Legion: a fight).

**Chains and returns** (set by the events above)
41. The stranger returns with the member who went off with them, and both ask to join.
42. The married member rejoins, or sends a kinsman.
43. The spared thief: a recruit, or the stash robbed.
44. The farmer back from the harvest, with a gift from home.

## The parts *(draft, to settle in the todo)*

- **15a. The mood.** Each member's mood, shown on the sheet and the list; what moves it (paydays, battles won and
  lost, inns, wounds, deaths); unpaid wages lower it instead of the instant desertion. Save version up.
- **15b. The event system and window.** Event data (`scripts/data/events.gd`), conditions, the clock and
  cooldowns, the four places, the window with pages and the result list, the effects, and the first ten
  events (two or three per place); a placeholder picture; `--event=ID` to open one in the tests and screenshots.
- **15c. The company's people.** Choices opened by background, trait and race; events about a member; trait
  changes; the desertion event; leaving with a blessing and members kept while away.
- **15d. Chains.** Flags, follow-ups, the returns.
- **15e. The rest of the forty**, in batches, played between them.
- **15f. Pictures** (14c): Gemini prompts per event, painted by the owner in batches.

## Open questions

- Mood numbers, and whether mood touches battle (Resolve) at all.
- Whether mood also replaces today's rule for very long marches (none today) or a company too big for its Glory.
- How long a member who left stays away, and whether some never come back.
- Whether events can involve the allies (caravan guards, militia) during an escort.
- The pictures' look, settled with a test of one to three painted in Gemini, as in step 14.
