# A tutorial: tips along the way (step 39)

The owner (2026-12-22): "a simple tutorial to explain the basics of the game", and then: **no tutorial battle, "just the tutorial windows
explaining things here and there"**. **All twenty-three tips and the Help window are in
the game** (39a to 39c, 2026-12-22). Left: 39d, a new player watched.

## In short

1. **Tips along the way**: a small window the first time something matters in the real campaign and its battles (the first settlement, the
   first turn of a fight, the food running low). One at a time, two or three lines, never again once read.
2. **A Help window** (`F1`): every tip, to read again.

## What the game explains today

- Every stat, term, number and button has a tooltip (step 21), and `F1` lists the keys in battle. On the map `F1` does nothing.
- One line of keys sits at the bottom of the map, and one hint line in battle ("Your turn! Pick an action below...").
- So the game answers **"what is this?"** well, to whoever thinks to hover. It never answers **"what do I do now?"**. A new campaign
  opens on a map with one line in the journal ("The company sets out from X in search of fortune").

What a new player has at that moment: four people, 350 gold, 40 units of food (ten days for four), tools and bandages. Wages go
every midnight. Nothing says that a contract is what pays them.

## The rules of the tips

1. **They never take the controls away**: read it or close it, and play on.
2. **One thing at a time**, 35 words at most, in plain words, with the key or the button named.
3. **They say what to do and why it matters**; the numbers stay in the tooltips.
4. **They come when the thing is there to see**, never as a lesson in advance.
5. **Little on what can wait**: wares and trade, seasons and relations have one tip each, on the day they first matter; skill branches, Load and
   lying low have none.

## The tips along the way

**The window**: small, at the lower left of the map, in battle over the foot of the side panel (the log), clear of what matters: a title, two or three lines, *Got it* and
*No more tips*. **Time stops on the map while one is up.** Never over another window's choices: it waits until that window closes, or
sits beside what it is about. If two are due, the more urgent goes first (as built, one that answers what has just happened comes a
breath later; the others wait half a day), and in battle the other waits until another turn of the company's, **four at most in one battle**.

| | The first time that | The tip |
|---|---|---|
| **First steps** | the map opens | Click to travel, `Space` stops time. Start with the settlement: work pays, and wages go every midnight. |
| | a settlement opens | The contracts, the tavern, the market: what each is for, in one line each. |
| | a contract is on the table | What is asked, by when, for how much; the pay can be argued; it holds once signed. |
| | a contract is signed | `J` shows where to go and how many days are left. |
| | a warband is close, or clicked | Its size and strength show on hovering. A bigger band can be left alone: running is no shame. |
| | after the first battle won | What was found is in the stash: `I`, then Equip. Worn armor needs mending: tools on the road, or a smith. |
| **In battle** | a turn of yours starts with nobody in sight | You see only what one of yours sees. Blue tiles are where they can walk; every step costs action points. |
| | an enemy is in sight on your turn | Pick the action first (`1`, or its button), then the enemy. Hover them: the chance to hit, and what lowers it. |
| | a blow lands on armor | Armor takes most of a blow until it is worn through; then it is Health. |
| | an enemy stands next to the one acting | An amber border: walking away gives them a free attack. |
| | someone with a shield acts, from the second round on | Actions come from the gear: Shield Wall, 4 points. `Space` ends the turn, `W` waits for later in the round. |
| | someone with a bow or a crossbow has a target | They need arrows or bolts and a clear line; whatever stands in the way spoils the shot. |
| | someone's morale breaks, on either side | The shaken fight worse, the fleeing run; many fights end that way. |
| **The company** | someone levels up | Points to spend, in `I`; the flames show where they have a gift. |
| | someone is hurt or injured | Camp (`R`) heals faster and spends medicine. An injury lowers a stat until it heals. |
| | someone falls | Not everyone who falls is dead; who came back, and with what. |
| | an event opens | What a choice leads to is not told; some choices are there because of who is in the company. |
| **Trouble** | food for three days or less | Each eats one unit a night. Markets sell it; hunger stops the healing and sours the mood. |
| | gold for two days of wages or less | A missed payday does not make people leave, a bad mood does. The nearest work is in a settlement. |
| | someone sinks to Unhappy | What lifts a mood: wins, pay, a night at an inn. |
| **Later on** | a market with goods to trade | Cheap where it is made, dear where it is wanted. |
| | the first change of season | What the season changes on the road. |
| | the first house's opinion changes | `H`: who likes the company, and what that is worth. |

Twenty-three windows. A usual first campaign should meet about six on its first day, four in its first battle, and one every day or two
after that; more than that is noise, and the later ones go first.

**Two examples**, for the voice:

> **Midnight.** Every midnight they want their pay, and they all eat. You have gold for eight days and food for ten. Find work before
> either runs out: settlements have it.

> **An amber edge.** He is next to you. Step away and he gets a blow for nothing. Kill him, or stay and make him pay for it.

## The Help window

- `F1` on the map, and a button in the pause menu (`Esc`). In battle `F1` stays the list of keys, with a *Help* button under it.
- Every tip by group, those not met yet too, the same texts as the windows; the terms in them explain themselves on hover (`Glossary`).

## Options

One row, **Tips**: *Yes*, *No*, *Show them all again*. The tips read are remembered with the settings, for the player and not for the
campaign (*Decided*), so a second campaign is quiet.

## In the code

- **`Tips`** (`scripts/data/tips.gd`): the table (id, group, title, text, how urgent), what has been read, the queue; kept in `user://settings.cfg`
  as `BattleSettings` is. **No new save version.**
- **As built** (39a): nothing is queued. The map asks which tip's moment it is now (`WorldMap._tip_due`: a contract held, a battle won, a
  warband near), so none is lost on the way through a battle or a save; a battle asks the same on each turn of the player's (`Battle.due_tip`); a window says which tip is its own (`WorldHUD._window_tip`).
- **Off by itself** in the tests, with `--autoplay` and with the screenshot options, or a tip would sit over every picture; `--tips=ID` shows one, for the
  pictures.
- **Tests**: every tip has a text, a group and a translation; each comes once; none comes with tips off; two at once wait for each
  other; no more than four in a battle. Pictures of the tip on the map and in battle and of the Help window, in both languages, at both shapes.

## The parts (a draft)

- ~~**39a. The tips**: the window, Options, and the six of the first steps.~~ Done (2026-12-22).
- ~~**39b. The seven in battle.**~~ Done (2026-12-22).
- ~~**39c. The other ten**, and the Help window.~~ Done (2026-12-22).
- **39d. A new player**: someone who has never played, twenty minutes, nobody helping. Where they stop is what the tips are missing. Then the
  words again.

**Painting: none.**

## Decided

- **No tutorial battle** (the owner, 2026-12-22): windows only.
- **Plain text, nobody speaking**: the old mercenary of the first draft was the battle's teller and went with it.
- **Taken as suggested, unless the owner says otherwise**: each tip once per player and not per campaign, with *Show them all again* in Options;
  time stops on the map while one is up.
