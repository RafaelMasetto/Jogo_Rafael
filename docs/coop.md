# Playing together: local and online co-op (step 40)

The owner (2026-12-22): "Can we make it coop? Online and local coop". **Settled with the owner**
(2026-12-22: every suggested answer accepted, at the end). **40a, local co-op, is in the game** (2026-12-22, save version 66; the README's
*Playing together*); the owner plays it with a friend before anything else begins. **40c and 40d, online battles, are in too** (2026-12-22 and 23), **40e, the map on
the friend's screen, and 40f, the friend's hands on it** (2026-12-23).

## In short

1. **One company, shared.** Each fighter belongs to a player, who gives that fighter's orders in battle and spends their level-up points.
   Gold, stash and road are everybody's; one player is the **captain** and has the last word.
2. **Local**: the same PC, the same screen, the mouse passed around. The game says whose turn it is.
3. **Online battles**: every PC plays the same battle by itself, and only the orders travel between them.
4. **Online campaign**: the captain's PC runs the world and the others see it; what they do there is asked of the captain's PC.

What it should feel like: two people running one band of killers, arguing over the last forty gold. Not two games side by side.

**Left out**: two companies on one map, players against each other, split screen. Each is nearly another game.

## How it is today

| | What the code does | What it means for co-op |
|---|---|---|
| Battle turns | One fighter acts at a time, in the order of Initiative | Nobody ever acts at the same moment as another: the hardest problem of most online games is not here |
| Battle dice | One generator, started from the battle's seed (`battle_seed`) | The same seed and the same orders should give the same battle |
| Battle orders | A few kinds: move, strike or use an action, swap from the bag, wait, end the turn, retreat | Little to send |
| Questions to the player ("Walk into a free attack?") | Asked before anything is rolled | An order leaves the PC only once it is final |
| The map | Runs in real time, by the length of each frame | Two PCs would drift apart: one has to run it, and the other to watch |
| The windows on the map | Change the game directly, in 28 places at least (company 8, market 9, contracts and events 5, tavern, inn and healers 6) | Each has to become a request |
| Saves | The whole campaign as one dictionary, 50 to 100 KB | It can be sent to whoever joins |
| Input | Mouse and keyboard only | A gamepad is work of its own |

**Tried** (2026-12-22): two battles played by the AI on both sides (goblins, seed 11, 16 rounds; undead, seed 12, 13 rounds), each run at two speeds.
The logs came out the same line by line. That is one PC, and the log only.

**Tried again with 40c** (2026-12-22): thirteen battles against every people and with every way of beginning, the company played by orders, recorded
and played again: the same at every turn, down to each fighter's fatigue, at speeds from x20 to x1000, in the other language, with and without the
panels, the mouse wandering. Still one PC (the home one): **the work PC's turn is `tools\coop_check.ps1`**.

## The company of several

**Whose fighter is whose**
- Each player has a colour and a name. The colour shows in the turn queue, under the fighter's feet, on the sheet and in the Company screen.
- **At the start** the four are shared out in turn: two each for two players.
- **A new hire** goes to whoever has the fewest fighters. In the Company screen a fighter can be handed to another player at any time.
- A fighter keeps their player in the save.

**Who decides what**

| | Their player | Anyone | The captain |
|---|---|---|---|
| In battle | Every order of their own fighters | Marking a tile or an enemy for the others | The retreat |
| The company | Level-up points and gear of their own fighters | Buying, selling, supplies, mending | Handing a fighter over when they disagree |
| The road | | Pausing | Where to go, camping, attacking a band or a lair |
| Settlements | | Reading the contracts, looking at recruits | Signing, hiring, the inn |
| Events | | Saying what they would choose | The choice |

On the same PC the game enforces none of it: people beside each other can talk. It only shows whose turn it is.

**Allies and the panicking** stay with the AI, as today. **The difficulty does not change**: it is the same company against the same bands.

## Local co-op

- **New campaign** asks *How many players?* and their names. A campaign already begun can become a shared one, and back, from the pause menu.
- **In battle**, when the next fighter belongs to somebody else, the name of the player comes up in their colour ("Ana: Walter's turn") for a
  second. Nothing waits for a click.
- **After a battle** the level-ups are listed by player.
- **One mouse, passed around.** Two mice would not help: the game sees them as one.
- **A gamepad** (40b) lets each player sit back with their own: the stick moves a cursor from tile to tile, the shoulders go through the enemies as
  `Tab` does, and the four buttons pick, confirm, take back and end the turn. In battle first; the windows full of small lists are much more work.

**Playing online before the online part exists**: as soon as the local part is in, a program that shares the captain's screen and
mouse (Parsec, or Steam's Remote Play Together once the game is on Steam) lets a friend play from their home. It costs no code.

## Online battles

**How**: the captain's PC sends the start of the battle (the company, the enemies, the seed). From there each PC plays it by itself.

1. A player gives an order. Their PC checks it as it does today and sends it to the captain's.
2. The captain's PC checks that the order is allowed and whose fighter it is, gives it a number and sends it to everybody.
3. Every PC plays the orders in the order of their numbers, at its own animation speed.
4. At the end of each turn every PC works out a **fingerprint** of the battle (the state of the dice, and everyone's tile, Health, armor,
   action points, fatigue, morale and effects) and they are compared.

**The other way** would be the captain's PC playing the battle and sending what happened. It cannot come apart, but every blow, push, float and
sound would have to be described and sent, and the battle's rules and its pictures are woven together in `battle.gd`. More work now,
and more with each new action.

**If the fingerprints differ**, the battle goes on at the captain's PC alone, with all the fighters in the captain's hands, and the game says so. The
orders are kept in a file, so the battle can be played again and the fault found. **The campaign is never at risk**: only the captain's result counts.

**What had to be put right first** (40c, done 2026-12-22)
- **The fog is brought up to date on every frame** (`_fog_tick`), and it changes rules, not only the picture: where each side last saw the other, and
  who is still lying low. Two PCs do not draw the same frames. It has to happen at fixed points of the turn.
  *Now: right where something changes (`settle_fog`).*
- ***End the turn by itself*** is an option of each player's. The end of a turn has to be an order, sent by the PC of whoever is acting. *Now it is.*
- **Orders name fighters by a number** given at the start (and to those who arrive later: spawn, the raised), never by a place in a list.
- **The same game on every PC**: another version of the rules is refused when joining, with the two versions named. *`BattleRecord.rules_version` is
  the version, made from the battle's scripts; joining refuses another one (40d).*
- **Found on the way**: half the melee fighters chose whether to go for a cargo's wagon by their **name**, and names are written in each PC's language:
  by their number now. A battle also reads the campaign (the region, the hour, last night's watch, the named pieces already found): all of it goes
  with the battle's start.

**As it was built** (40d, 2026-12-23; the README's *Playing together* has it for the player)
- **Nobody comes in unasked** (added while building it: the port is open to the internet): the captain presses *Let in*. Whoever was let in once comes straight
  back after a lost connection, by a password their game was given.
- **A friend's order is asked of the captain's PC and played when it comes back**, on theirs too, so there is one order of things. It says after how many orders it was
  given: one overtaken by the captain's retreat is refused, and the friend asked again.
- **The captain may retreat in the friend's turn.** Before the company's own ambush each places their fighters; the captain says when.
- **Each fighter belongs to whoever is there**: the captain gives the orders of any whose player is not in the battle.
- **Tried** with two games on the home PC (`tools\net_try.ps1`): whole battles the same turn by turn, a friend leaving and coming back or giving no orders, the captain leaving, a
  battle tampered with, forged orders and nonsense, another version, somebody turned away. **Two PCs are still to be tried.**

## The online campaign

- **The captain's PC is the campaign.** It alone runs time, the bands, the events and the dice, and it alone writes the save.
- **The others see it**: the whole campaign when they join, then the places and the hour several times a second, and the company, the
  gold and the stash when they change.
- **What they do is a request** ("buy this", "wear that"). The captain's PC does it if it still can: the last loaf goes to whoever asked first.
- **Time stops while anyone has a window open**, with their name shown ("Ana is in the market"). The captain can start it again.
- **Speaking**: marks on the map and the battlefield. No chat of ours: people who play together already have one.
- **Each in their own language.** Battles and windows are in the player's. The journal is kept as finished text, so it would come in the
  captain's; so would any name the save keeps in words.
- **The negotiator's AI** (step 28d) runs only on the captain's PC, so the others need neither the plugin nor the model.

**As the map was built** (40e, 2026-12-23)
- **The friend's PC gets the campaign as a save holds it** (about 60 KB), and from then on only what is no longer as last sent: the hour and where everybody is
  seven times a second (`tick`), a part when it changes (the company and the purse, a settlement, a band, the carts, the lairs), each line of the
  journal as it is written. Some 10 KB a second on the road, nothing while the captain stands still.
- **It is looked at, never played**: no time runs there and no dice are rolled, so nothing can come apart. It is **never saved** there (`Game.borrowed`).
- **Every button that changes the campaign is marked** (`UIStyle.deed`): greyed out for a friend, or a request (40f).

**As the hands were built** (40f, 2026-12-23), by the table of *Who decides what*
- **Requests** (`Requests`): eight about a fighter (their player's), ten of trade and mending (anybody's, where the company is). At the captain's PC they are done at once,
  as before; a friend's is looked at again there: whose fighter, which settlement, whether the thing is still there (by what it is, not by its place in a list).
- **The captain keeps out of a friend's fighters** while the friend is there: their gear and levels are greyed out for the captain too, who may hand them over.
- **Time** stands still while a friend has a window open; the captain's `Space` goes on without waiting. Stopping the company is anybody's.
- **Events** open on both screens, each in its own language; the friend's wish shows beside the choice. An encounter's and a lair's window stay the captain's: the
  friend reads that the captain is deciding.
- **Marks**: `M`, on the map and in battle, only drawn.

**Someone leaves**: their fighters pass to the captain at once, in the middle of a battle too, and go back to them when they return. Whoever comes back during a
battle watches the waiting screen until it ends. **The captain leaves**: the others are told, and the campaign waits in its save.

## Finding each other

| | What it takes | For whom |
|---|---|---|
| The same house | Nothing: the address of the captain's PC | The first tests |
| Two homes, by address | The captain opens a port on the router. The players see each other's internet address | Friends who know how |
| Steam | The game on Steam (a fee, once), and a plugin kept up to date with Godot | Everybody: an invitation to a friend |
| A server of ours in between | Monthly cost, and somebody to look after it | Nobody, while the game is free of Steam |

The code that sends the orders does not care which one it is, so Steam can come last.

**What arrives from another PC is never trusted**: plain data only (never objects or scripts), only the known orders, each one checked again by the captain's PC.

## In the code

- **`Combatant.player`** (0 for the captain): saved. **A new save version**; older saves are all the captain's.
- **`Players`** (`scripts/data/players.gd`): the names, the colours, the sharing out (40a). Who is at this PC and
  `may(player, what)`, the table above in one place, are for the first part with more than one PC. For battles it is there: `may_order` (40c)
  lets each order their own fighters, and the captain alone the retreat.
- **`BattleOrder`**: every order of the player goes through one function, from the mouse, the keys, the gamepad or the network. The AI keeps
  calling the battle directly, because it decides the same on every PC.
- **`Requests`** (40f): the 28 places and the map's own orders, each with a name and its values. Alone, they are carried out at once: a campaign without
  co-op must feel exactly as it does now.
- **`Net`** (`scripts/net/`): Godot's own networking (ENet) under a thin layer, so that Steam can take its place.

**Tests** (a ninth suite, `coop_test`): fighters shared out and handed over, old saves (in since 40a); each rule of who may do what; **a battle's orders recorded and
played again give the same fingerprint every turn**, for each kind of enemy and at two speeds; orders refused (another's fighter, out of turn, nonsense);
a player leaving in the middle. Two games on one PC talk to each other in a script of its own, outside the suites.

**What it costs from then on**: every new battle action must play the same everywhere. No dice but the battle's, nothing that depends on
frames or on what is drawn. The test above is what catches it.

## The parts

- ~~**40a. Local co-op**~~ (done 2026-12-22): whose fighter is whose, the colours, the name at each turn, the Company screen, the save. **Small**, and already a game for two.
- **40b. The gamepad**, in battle. **Medium.** **Set aside** until the owner wants to play on a sofa; nothing else waits for it.
- **After 40a the owner decides** whether to go on, having played it with a friend.
- ~~**40c. The orders**~~ (done 2026-12-22, but for the run on the second PC): one function for them all, the fog off the frames, the fingerprint, the recorded battle, the same battle on the owner's two PCs.
  Nothing to see in the game. **Medium.** It decides whether 40d works.
- ~~**40d. An online battle**~~ (done 2026-12-23, but for two real PCs): joining by address, the captain's campaign, the others there in its battles and on a waiting screen in between. **Medium.**
- ~~**40e. The map for all**~~ (done 2026-12-23, but for two real PCs): the others see the road, the settlements and the company, without touching. **Large.**
- ~~**40f. Hands on**~~ (done 2026-12-23, but for two real PCs): their requests, the marks, the events, time and its windows. **Large.**
- **40g. Steam**: invitations. Only once the game goes there.

After each part the owner plays with somebody before the next begins. **Stopping after any of them leaves something whole.**

**After step 36**: 36b to 36e still change how a battle opens and what is hidden from whom, exactly what 40c has to pin down.

**Painting: none.** The colours and marks are drawn in code.

## Questions for the owner (answered 2026-12-22: all as suggested)

1. **How many players?** *Suggested: two, with the code ready for four.* A company starts with four people and holds ten: with four players each
   would begin with one, and watch most of the battle.
2. **Is the purse shared?** *Suggested: yes, all of it.* A purse for each is more bookkeeping than game, and the wages are one bill.
3. **Who chooses in an event?** *Suggested: the captain, with what the others would choose shown beside it.* The other ways are a vote
   (a tie with two players) or whoever's fighter the event is about (closer to the story, but most events are about nobody).
4. **Who buys and sells?** *Suggested: anyone; only signing, hiring and the inn are the captain's.* It trusts your friend with the gold.
5. **What if a friend leaves for good?** *Suggested: their fighters pass to the captain, and the campaign goes on alone.*
6. **Is the gamepad wanted?** *Suggested: only if you mean to play on a sofa.* Otherwise 40b is skipped and nothing else changes.
7. **How far to go now?** *Suggested: 40a after step 36, played with a friend through Parsec, and then decide on 40c and 40d.* The online map
   (40e and 40f) is more than all the rest together, and worth it only if the battles for two turned out to be fun.
