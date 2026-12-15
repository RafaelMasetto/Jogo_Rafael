# Arms and armour: a study for the game

The owner's ask of 2026-12-15: a thorough study of historical weapons and armour and how they were used, attack and
defence, so the game can keep adding weapons for every faction and region, and keep making new animations for the
actions of every weapon. This file is the history and the ideas it gives; its companion, `docs/weapon_motions.md`, turns
the techniques into animation rows for the Gemini sheets of step 25.

Nothing here is decided: it is a **reference and a menu**. Every new weapon, action or name still goes through the owner
like the rest (`docs/actions.md`, `docs/identity.md`), and every number is a first guess for the balance runs.

**How sure is it?** Written from the fencing manuals and their modern translations (Wiktenauer, ARMA, Acta Periodica
Duellatorum), museum catalogues (the Met, the Pitt Rivers, the Royal Armouries), experimental archaeology and the better
popular histories (*A Collection of Unmitigated Pedantry*). Where scholars disagree it says so (*disputed*). Saga and
epic material is marked as such: good for flavour, weak as evidence. Sources are at the end.

## Contents

1. How to use this file
2. Ten truths of real fighting (what carries over to the game)
3. Armour: what it was, what it stopped, how it was beaten
4. The weapon families, one by one
5. The technique vocabulary: actions to build
6. The regions and factions: a palette for each
7. Backlog: new weapons, ready to pick from
8. Myths to keep out of the game and the art
9. Sources

---

## 1. How to use this file

**To add a weapon:**
1. Pick **who carries it** (part 6: region, faction, race; early, mid or late game).
2. Find its **family** (part 4) and read what it was for: what it beat, what beat it, how it was held.
3. Give it **actions** from the family's list, or one of its own (part 5). A weapon is worth adding when it fights
   differently, not only harder (the rule of `docs/actions.md`).
4. Give it a **damage kind** (cut, pierce, crush) and check it against part 3's table.
5. Find its **motion rows** in `docs/weapon_motions.md`; a weapon that needs a new motion waits for that row's bare
   sheet, or uses the nearest one.
6. Write its art prompt as the art rules say (CLAUDE.md), with part 8's *must not look like*.

**To add an animation:** start from part 5's technique, then `docs/weapon_motions.md`.

**Names.** The game names things in plain English of its own (*Ring the helm*, *Make kindling*, *Stake down*). The
historical names (Zornhau, othismos) are given so the idea can be looked up; the name ideas in part 5 are drafts, and
part 5 also lists the names a certain other game uses, to stay away from (`docs/identity.md`).

---

## 2. Ten truths of real fighting

What every tradition agrees on, from Greek hoplites to Liechtenauer's longsword to the Mamluk cavalry manuals. These are
the rules a weapon's numbers and actions should follow, so the game feels true without anyone knowing why.

1. **Reach first, then speed.** In the open the longer weapon strikes first: a spear keeps a sword out, a pike keeps a
   spear out. Once the short weapon is **inside the point**, the long one is clumsy and the short one wins. Every
   culture's answer to a spear is a shield to get past the point and a short weapon to finish. *Game: reach 2, free
   attacks on whoever steps in (Levelled spear), and a way to get inside (Slip past; a "past the point" bonus for short
   weapons next to a spear).*
2. **Every attack defends, every defence attacks.** The German masters' first lesson: the best defence is a strike that
   closes the line while it hits (the Zornhau, the *Versetzen*, "displacements"). Fiore's: every guard is a place to
   strike from. A pure block that does nothing else is a beginner's move. *Game: Answering steel; stances that also give a
   free blow; parries that pay off.*
3. **Initiative is everything.** Liechtenauer's *Vor, Nach, Indes*: *before* (strike first and keep him answering),
   *after* (answer his blow), *during* (the instant in between, when the masters act). George Silver (1599): the hand
   moves before the body, the body before the feet; a fighter who steps first is slower than one who strikes first. *Game:
   reactions on the enemy's turn (stances, free attacks), cheap fast weapons, the cost of moving before striking.*
4. **Cut, thrust, crush, and armour decided which mattered.** Against cloth, the cut is the killer (big wounds, bleeding).
   Against mail, cuts mostly fail and bruise; thrusts and blunt blows work. Against plate, almost nothing works head-on:
   fighters go for the **gaps** (armpit, groin, inside the elbow, the visor, the palm, the back of the knee), use
   **concussion** (maces, hammers, the sword turned round), or **wrestle the man down** and finish him with a dagger.
   Weapons changed with armour: the sword's point grew sharper, the axe grew a spike, the polearm grew a hammer.
5. **Shields were weapons.** Not boards to hide behind: the Viking shield was thin and light and moved to meet blows; the
   Roman shield's boss punched faces; the buckler of the I.33 manuscript works with the sword as one weapon; the shield's
   edge hooks, binds and strikes. In a line, shields overlap into a wall and shove (the Greeks' *push of shields*). *Game:
   Shield shove, Shield bash, Shield Wall, and more below.*
6. **Missiles open a fight; melee ends it.** Romans threw their pila, Franks their axes, Gaels their darts, Norsemen their
   spears, all in the last steps before contact, to break shields and nerve. Then the hand weapons. Archers shoot until the
   lines meet, then shoot past them or draw their knives. *Game: throwing weapons as a one-shot opening (part 5).*
7. **Battles were lost in the mind.** Most deaths came after a line broke, in the pursuit. Fear, noise and the sight of
   friends falling decided more battles than skill. War horns, war cries, standards, painted faces and whistling arrows
   were weapons against the mind. *Game: Resolve, the mood, Break their nerve, Sound the horn, War Cry.*
8. **Everybody had a knife, and wrestling was under everything.** Fiore's book starts with wrestling, then the dagger,
   then the sword. A fight that closes too far for weapons turns into grappling; in armour the fight usually ends on the
   ground. *Game: By the collar, a dagger in the off hand, trips and throws (part 5).*
9. **Weapons follow money.** Spears, axes, bows, clubs and tools were the common man's (cheap iron, a lot of wood); a sword
   was costly and a mark of rank; mail was a fortune, plate a lord's. Peasants fought with what they farmed with: flails,
   bills, forks, scythes set straight on the pole. *Game: the cheap weapons in villages, swords and armour in towns, plate
   from Hard times on; a brigand's tools, a knight's steel.*
10. **Armour is heavy, but less than legend says, and heat and breath were worse than weight.** A mail shirt weighs about 9
    to 14 kg, a full plate harness of the 1400s about 15 to 25 kg, spread over the whole body: a man in it could run,
    climb and get on a horse. What wore him out was heat and breathing through a closed visor (walking and running in plate
    costs about twice the energy; Askew et al., 2011). Fighters lifted their visors between bouts. *Game: Fatigue, and a
    closed helm's cost in breath and sight.*

---

## 3. Armour

### 3.1 Body armour, kind by kind

| Kind | What it is | Where and when | Stops | Fails against | Notes for the game and the art |
|---|---|---|---|---|---|
| **Padded** (gambeson, aketon, jack; the Aztec *ichcahuipilli*; Indian and Persian quilted coats) | many layers of linen or cotton quilted together, often stuffed | everywhere, always; worn alone by the poor, **under** mail by everyone else | cuts well, arrows at a distance; deadens blows | thrusts and heavy blows; soaked, it is heavy | The most common armour in history. Tests: mail with padding under it greatly reduces, but does not end, the danger from arrows; the padding matters at least as much as the mail. A Venetian report (1557) calls padded jackets "very safe shelter against the fury of the arrows". In game: tunic, gambeson. |
| **Leather and rawhide** | hardened leather (*cuir bouilli*) for pieces: greaves, vambraces, helmets, small plates; rawhide shields in Africa and Asia | everywhere as **pieces**, rarely as a whole coat | glancing cuts, light arrows | anything heavy; rots in wet | A full "leather armour" suit is mostly a game idea. Boiled-leather pieces over padding are true. In game: the leather cuirass, boiled jack. |
| **Mail** (byrnie, hauberk, haubergeon; Roman *lorica hamata*; Rus *kolchuga*; Persian *zirih*) | interlinked iron rings, each riveted (the good ones) or butted (cheap, rings open) | Celts invented it (c. 300 BC); Rome, the whole medieval world; in Islamic lands until the 1800s | **cuts** almost entirely | **thrusts** with a narrow point (bodkin arrows, rondel daggers, awl-pikes); **blows**, which break bones beneath it | Never worn without padding. The great armour of 1000 years. A cut that cannot get through still breaks a collarbone. In game: chainmail, riveted mail, mail chausses. |
| **Scale** (Roman *lorica squamata*, steppe, Dacian, Egyptian) | small plates sewn or wired onto a backing, overlapping downwards like a fish | the ancient world, the steppe, the Near East | cuts and downward blows | upward thrusts that lift the scales | Cheaper than mail to make. The look of tomb kings, the Dead Legion's officers, steppe chiefs. In game: scale coat. |
| **Lamellar** (Byzantine *klivanion*, Rus *dospekh*, Mongol, Persian *jawshan*, Japanese *o-yoroi*) | small plates laced to **each other** in rows, needing no backing | the steppe and everything it touched: Byzantium, Rus, Persia, China, Korea, Japan, Tibet | cuts and arrows very well; stiff | the laces: cut or rot them and it falls apart | The steppe armour. Rows of plates in a strong vertical rhythm, often lacquered or leather. Orcs (bone lamellar), steppe nomads, Rus nobles, the Distant East. Not yet in game. |
| **Linen and bronze** (Greek *linothorax*, the bronze muscle cuirass) | glued layers of linen; a bronze shell shaped like a torso | the Greek and Hellenistic world | cuts, arrows | heavy blows | The South's ancient look, for the Dead Legion's elders and the centaurs. |
| **Segmented plate** (*lorica segmentata*) | iron bands around the torso on leather straps | Rome, c. 1st to 3rd century | cuts, thrusts, blows | the straps and buckles failed often | The look everyone knows as "Roman": the Dead Legion. |
| **Coat of plates, brigandine, jack of plates** | iron plates riveted **inside** a cloth or leather coat (brigandine: many small plates; coat of plates: a few large ones; jack of plates: small plates stitched between linen layers) | Europe, c. 1250 to 1600; the Chinese *dingjia* is the same idea | almost everything, cheaply | gaps; blows | The Visby mass graves (1361) held many coats of plates. A soldier's armour: brigands, Landsknechte, archers, sergeants. Looks like a padded or velvet coat studded with rivet heads. In game: coat of plates. |
| **Plate** (the harness, *white armour*) | shaped steel plates covering the whole body, joined by rivets and leathers so they slide | Europe, c. 1400 to 1600 (transitional plate from c. 1330) | **all cuts, most thrusts, arrows except at close range or the gaps** | the gaps (armpit, groin, visor, palm, back of knee, the slots); concussion; wrestling him down; the dagger after | Cuts against it are useless (the reason the longsword went half-sword and the axe grew a hammer). Italian (smooth, rounded) and German (fluted, pointed, "Gothic") styles. In game: plate cuirass, Knight's plate, plate greaves, sabatons. |
| **Mail-and-plate** (Persian *chahar-aina* "four mirrors", Ottoman and Rus *bekhter* and *yushman*, Indian) | mail shirt with plates set into it, or four plates worn over mail | Iran and Anatolia, from the early 1400s; then the Ottomans, Rus, Mughal India | like coat of plates | blows | The Desert's and the East's late armour: bright mirror plates over mail. |
| **Cane and hide** (Ottoman cane shields; African rawhide; Mesoamerican cotton and feathers) | woven cane, rawhide, quilted cotton | hot lands | cuts, light missiles | heavy weapons | A good look for the Desert's and the distant lands' light troops. |

### 3.2 Helmets

The head was always armoured first: the cheapest life-saving piece. Under every helmet went a padded cap.

| Helmet | Where and when | What it is | Look |
|---|---|---|---|
| Spangenhelm | Late Rome to the early Middle Ages, everywhere | a cone of plates on a frame of strips | early, simple |
| Nasal helm | Norse, Norman, c. 900 to 1200 | a conical cap with a bar down the nose | the Bayeux Tapestry |
| Spectacle helm (Gjermundbu, Vendel, Valsgärde) | Vendel and Viking Sweden and Norway | a rounded cap with an iron "mask" around the eyes and nose; mail curtain behind | the **draugr** (already the plan); the only complete Viking helmet, Gjermundbu, is of this kind |
| Corinthian, Attic, Chalcidian | Greece | bronze, the Corinthian a whole face with eye slots | the South's ancient look |
| Montefortino, Imperial Gallic | Rome | a bowl with a neck guard and cheek pieces | the Dead Legion |
| Great helm | Europe, c. 1220 to 1350 | a flat-topped or sugar-loaf bucket, a face plate with slits, worn over a mail coif | the crusader; already in game |
| Bascinet with aventail; "pig-face" visor (*hounskull*) | Europe, c. 1330 to 1420 | a pointed skull, a mail curtain to the shoulders, a snouted visor for breath | the Heartlands' 1300s knight |
| Kettle hat (*chapel de fer*) | Europe, c. 1200 to 1500 | a wide brim like an upturned bowl, keeps falling blows and arrows off the face | foot soldiers, archers; already in game |
| Sallet with bevor; armet; close helm | Europe, c. 1420 to 1600 | the sallet a sweeping tail and a chin guard; the armet and close helm wrap the whole head | late knights, Landsknechte |
| Barbute | Italy, 1400s | a T- or Y-shaped face opening, very like the Corinthian | Italian soldiers |
| Morion, burgonet | 1500s | the crested, boat-brimmed helmet of pikemen | late Heartlands |
| Spired helm (*shelom*), *misiurka*, *shishak* | Rus, the steppe | a tall pointed cone with a spike, often a mail curtain and a nasal or a face mask | the East |
| *Kulah khud*, turban helm, *chichak* | Persia, the Ottomans, the Mamluks | a dome with a spike, a sliding nasal bar, a mail curtain; turban helmets wide and fluted | the Desert |
| *Kabuto* with *menpō*, *mempo* | Japan | a bowl of riveted plates, a wide neck guard, crest; a lacquered face mask with a moustache | distant East |

**Helmet against weapon:** a helmet turns most cuts; a hard blow still stuns, which is why maces, clubs and the sword's
pommel were aimed at heads. Closed helmets cost sight and breath: an open face is safer from fatigue, a closed one from
blows. *Game: the head is its own layer since 20b; ideas: a closed helm lowers Vision or the hit chance of a free attack,
and costs more Fatigue; crush weapons that hit the head stun more.*

### 3.3 Shields

| Shield | Who and when | Grip | Size and shape | How it was used |
|---|---|---|---|---|
| **Aspis** (*hoplon*) | Greek hoplites | arm through a band at the centre (*porpax*), hand on a grip at the rim (*antilabe*) | round, about 90 to 100 cm, deep bowl, bronze-faced | held on the forearm, rim resting on the shoulder; overlapping in the phalanx; the **push of shields** (Thucydides' *othismos aspidon*); its rim protects the man on the left |
| **Scutum** | Roman legionaries | horizontal grip behind a central boss (*umbo*) | tall curved rectangle (oval earlier), about 6 to 10 kg | leaned into the enemy, punched with the boss, the sword thrust from behind its edge; held overhead in the **testudo**; carried plumbata darts in its hollow (Vegetius) |
| **Thureos** | Celts, Hellenistic and Iberian armies | central grip, boss | long oval | the Celts' long oval shield, long enough to cover most of the body |
| **Round shield** | Norse, Saxon, Slav, Rus, the whole early medieval north | central grip behind a boss | about 80 to 90 cm, thin planks (often under 1 cm), leather or rawhide on the rim | light, held at arm's length and **moved to meet the blow**, angled so blows glance; its rim and boss strike; in a line, overlapped into the shield wall (*bordweall* in the poem of Maldon). Disputed: how much Vikings fought in a fixed shield wall (Rolf Warming's tests suggest active, loose use; the Maldon poem describes a wall) |
| **Kite shield** | Normans, Byzantines, Rus, c. 1000 to 1200 | straps (*enarmes*) on the forearm, a strap over the neck (*guige*) | tall teardrop | covers a rider's left leg; on foot it rests on the ground |
| **Heater** | Europe, c. 1200 to 1400 | enarmes and guige | a smaller flat-topped triangle | a knight's shield on horse and foot; painted with arms; in game |
| **Buckler** | everyone in Europe, c. 1200 to 1600, as a civilian sidearm too | a fist grip behind the boss | 20 to 40 cm, round, steel or wood | **with** the sword, never apart: it covers the sword hand (I.33), punches, binds the enemy's blade, hits with its rim; in game |
| **Targe** | Highland Scots, 1600s | enarmes | round, about 50 cm, studded leather, often a spike in the boss | broadsword and targe, the Highland charge; a dirk held behind it in the left hand |
| **Pavise** | crossbowmen and archers, Europe, 1300s to 1500s | a grip, and a prop or spike to stand it on the ground | tall, rectangular, a ridge down the middle | carried on the back; set on the ground for a crossbowman to span his bow behind; the Hussites' wagon fort lined with them |
| **Tower shield** | the ancient world, sieges | — | a whole man's height | sieges and the front of a wall; in game |
| **Dhal**, **kalkan**, **sipar** | India, Persia, the Ottomans | two grips behind four bosses (dhal); cane shields wound with silk (kalkan) | round, convex, small to middle | used actively like the buckler; the Indian *madu* adds buck horns to it as a parrying weapon |
| **Isihlangu** | Zulu | a stick behind it | tall cowhide oval | hook the enemy's shield aside with its edge, then stab with the iklwa into the opened side |
| **Chimalli** | Aztec | a grip | round, wood or cane, feathered | covered the left side while the macuahuitl cut |
| **Sode** (shoulder boards) | Japan | worn, not held | flat rectangles on the shoulders | the mounted archer's "shield", turning arrows while both hands were on the bow |

**What a shield does in a fight** (all of them, part 5 lists the actions): cover yourself; cover the man beside you;
punch with the boss; strike with the rim (to throat, face, shin); bind the enemy's weapon or shield and open him; hook his
shield aside; push; brace against a charge; lift against arrows; overlap into a wall; break (a cut stuck in it, a pilum
weighing it down, an axe splitting it). In a holmgang (the Norse duel; *Kormáks saga*) each man had three shields, and
when all three were hewn apart he fought on with only his weapon; a good flavour for shields that break.

### 3.4 Limbs, hands and horses

- **Legs** were struck far more than games show: in the Visby graves (1361) most of the cut wounds were to the **lower
  legs**, mostly the left, below the shield. Mail chausses and then plate greaves came for this reason. *Game: legs as a
  target; a "low cut" that goes under the shield.*
- **Hands and arms** were the commonest target in single combat (Liechtenauer's *Krumphau*; I.33's fear for the sword
  hand). Gauntlets were the last piece of plate to give up.
- **Horses**: mail trappers, padded trappers (the Sahel's *lifidi*, quilted horse armour), plate *barding* for the rich;
  bodkin arrows and longbowmen at Crécy and Agincourt struck the horses first. *For centaurs and future cavalry.*

### 3.5 What beats what

How the three damage kinds of step 20b met each armour, as the history tells it. A guide for the numbers, not numbers:

| | Cloth and padding | Leather pieces | Mail | Scale and lamellar | Coat of plates, brigandine | Plate |
|---|---|---|---|---|---|---|
| **Cut** (sword, axe, cleaver, sabre) | **very good**: big wounds, bleeding | good | **poor**: bruises, breaks bones beneath | poor | poor | **useless** |
| **Pierce** (spear, dagger, arrow, bolt, awl-pike) | good | good | **fair**: a narrow point pushes rings apart; the bodkin arrow | fair (upwards, between plates) | poor | **only the gaps** |
| **Crush** (mace, hammer, club, flail, pommel) | fair | fair | **good**: through the rings, breaks the bone | good | good | **fair**: concussion, dents, the head |

And the four answers to a man in good armour, each an action idea (part 5):

1. **The gaps**: a narrow point guided by both hands (the half-sword, the dagger, the poleaxe's spike) into the armpit,
   groin, visor or palm. *Find the gap; Shorten the sword.*
2. **Concussion**: the hammer, the mace, the sword turned round to strike with its hilt (the *Mordschlag*). *Ring the
   helm; Hilt first.*
3. **Down and finish**: wrestle or hook him to the ground, then the dagger at the visor. The Towton grave (1461) holds men
   killed with many blows to heads whose helmets had been taken off. *Bear him down; Last kindness.*
4. **Tire him and get around**: heat and breath; the horses; the sides and back. *Fatigue; flanking.*

---

## 4. The weapon families

Each family: what it is, how it was held and used (attack, defence), what it beat and what beat it, the historical
weapons by region, and the game's ideas. *In game* marks weapons the game has. Motion ids (A1, B3...) are the rows of
`docs/weapon_motions.md`.

### 4.1 Knives and daggers

**What:** a short blade, the one weapon everybody carried: a tool at the table and the last weapon in a fight.
**How:** held **point up** (sabre grip) for quick stabs and slashes, or **point down** (reverse, "ice-pick") for the
strong downward stab, the grip the fencing manuals favour in earnest and in armour. Fiore's dagger section is mostly
**disarms**, arm locks and throws: the dagger fight is a wrestling fight with a blade. In armour, the dagger is the
finisher: through the visor, the armpit, the palm.
**Beats:** anyone you are grappling; a man down; the gaps of plate (the rondel's long square point). **Beaten by:** reach.
| Weapon | Where, when | Notes |
|---|---|---|
| Rondel dagger | Europe, 1300s to 1500s | a stiff square spike with disc guard and pommel; the armour-killer; *in game* |
| Misericorde | Europe | the "mercy" dagger for the coup de grâce; *Last kindness* |
| Baselard, bollock dagger, Bauernwehr | Europe | the civilian's long knife; the Bauernwehr ("farmer's defence") a big working knife every German peasant was allowed |
| Seax (*scramasax*) | Franks, Saxons, Norse | a single-edged long knife, from a hand to a forearm long; the backup weapon if sword or axe was lost |
| Pugio | Rome | the legionary's leaf-bladed dagger |
| Skean (*scian*) | Ireland | the kern's long dagger |
| Dirk | Highland Scotland | long, single-edged, held behind the targe |
| Khanjar, jambiya | Arabia, Persia, India | curved double-edged, worn at the front of the belt; rank and threat |
| Katar | India | a punch dagger with an H-shaped grip; driven by the fist, can pierce mail |
| Kris | Malay world | a wavy blade, a sacred object (for distant lands) |
| Bagh nakh ("tiger claws") | India | four or five curved blades on a bar between the fingers; concealed |
| Tantō | Japan | the samurai's knife; finishing and grappling |

**Game ideas:** *Stab* and *Find the gap* exist. Add: **reverse-grip stab** (*set aside with close fighting, the owner,
2026-12-15*: more damage, a shorter range only for a man already in your grip or down); **a thrown knife** (one use, short range); **an off-hand dagger** (the dual-wielding skill
of step 18 already opens this: a parrying dagger gives a little Defence); **disarm** (*set aside too*: a grapple that knocks a weapon out of
an enemy's hand; Fiore). Bagh nakh: a hidden weapon for an assassin or a monster-hunter. Motions: A2 (thrust), E1
(reverse stab), D2 (throw).

### 4.2 One-handed swords, straight and double-edged

**What:** the noble weapon: costly, balanced, good at everything, best at nothing. A cutting-and-thrusting blade of about
70 to 90 cm, 1 to 1.4 kg (never the 4 kg of legend).
**How:** with a shield or buckler, or alone. It cuts (from the shoulder, the elbow or the wrist), thrusts, and above all
**defends**: its crossguard catches blows, its blade beats aside, binds and slides into the counter. Roman training
favoured the **thrust** from behind the shield (it needs less room and is harder to see); the medieval knight's sword
moved from cutting (against mail it bruised) to thrusting as plate came.
**Beats:** unarmoured men, other swordsmen; an all-rounder. **Beaten by:** reach in the open; plate.
| Weapon | Where, when | Notes |
|---|---|---|
| Xiphos | Greece | a short leaf-shaped sidearm for when the spear broke |
| Gladius (*hispaniensis*, Pompeii) | Rome, from Iberia | short (50 to 70 cm), thrust from behind the scutum; *the Dead Legion's* |
| Spatha | late Rome, the barbarian kingdoms | long, for cavalry and then for everyone |
| La Tène long sword | Celts | at first short, later long and made for cutting; Polybius' tale of Gallic swords bending is disputed |
| "Viking" sword (Petersen types; the Ulfberht blades) | Norse, Frankish, Rus | wide, fullered, cut-and-thrust; heirlooms with names |
| Arming sword, knightly sword | Europe, 1000 to 1500 | the cross-hilted sword everybody pictures; *in game: sword, Knight's sword* |
| Katzbalger | Landsknechte, 1500s | short, wide, an S-shaped guard; the close-in brawler's sword in the press of pikes |
| Saif | Arabia | straight, double-edged; the early Islamic sword |
| Khanda | India (Rajputs) | straight, broad, blunt-tipped, a basket hilt |
| Jian | China | straight, double-edged, light; the "gentleman of weapons" |
| Takouba | Tuareg, Sahel | straight, long, double-edged; carried by the Saharan rider |
| Kaskara | Sudan | long, straight, cross-hilted; carried across the back |

**Game ideas:** *Slash, Parry, Answering steel* exist. From the manuals: **a thrust** for every sword (most cut-and-thrust
swords could do both; a sword thrust vs mail does better than a cut), **feint** (*False blow* exists), **bind and wind**
(see 5.2), **strike the hands** (Krumphau), **pommel strike**. Motions: A1, A2, E2 (rising cut), B1 (parry).

### 4.3 Single-edged and curved swords (falchions, messers, sabres)

**What:** a heavier blade with one edge, often curved, built to **cut**: a curve slices as it lands, and from a horse a
curved blade does not stick in what it hits.
**How:** wide, wrist-and-elbow cuts, drawing the blade through the cut; from horseback, cuts passing as the horse goes by.
The German **Messer** (a big knife made into a sword, legally a knife: so a burgher could wear it where swords were
forbidden) has its own master, Johannes Lecküchner (1478), with the same strikes as the longsword one-handed and much
wrestling with the free hand.
**Beats:** cloth and padding badly (great cuts, bleeding); riders' sabres the unarmoured foot. **Beaten by:** mail and plate.
| Weapon | Where, when | Notes |
|---|---|---|
| Kopis, falcata, machaira | Greece, Iberia | a forward-curving chopper; the falcata of the Iberians |
| Khopesh | Bronze Age Egypt and Canaan | the sickle-sword; **the tomb kings'** |
| Falchion | Europe, 1200s to 1500s | a broad cleaver of a sword, cheap and brutal; *in game, the Cleaver is its peasant cousin* |
| Messer (*langes Messer*, *Großes Messer*) | Heartlands, 1300s to 1500s | the burgher's sword; a nail guard to protect the hand |
| Dussack | Heartlands, 1500s | a wooden or iron training messer of the fencing schools (Joachim Meyer, 1570) |
| Sabre (Rus, steppe, Hungarian) | the steppe and its neighbours from the 800s | light, curved, a rider's sword |
| Shamshir | Persia, 1500s to 1700s | sharply curved, thin; much sought after |
| Kilij | Ottomans | curved, the last third widened (*yelman*) for a heavier cut |
| Talwar | India, Mughal | curved, a disc pommel that locks the wrist |
| Dao (*niuweidao*, *liuyedao*) | China | the common sabre of soldiers |
| Tachi, katana | Japan | the mounted samurai's tachi hung edge down; the katana, later, worn edge up |
| Shotel | Ethiopia | a sickle sword whose curve reaches **around** the enemy's shield |

**Game ideas:** a curved blade gives **bleeding** on a hit against light armour (the wolves' Tearing jaws already work
this way), less against mail. The shotel and khopesh: **around the shield** (ignore the shield, like the flail). The messer:
cheap swords for Heartland brigands and burghers. Motions: A1, E2; a rider's passing cut later.

### 4.4 Sword and buckler

The first fencing manual we have, **Royal Armouries MS I.33** (around 1300; dated anywhere from the late 1200s to c.
1330), teaches only this: a priest teaching a scholar, seven "wards" (the first, held under the left arm; the long point;
the "fiddle-bow"; and more) and how to break each. Its core: **the buckler and the sword hand move together**, so the
buckler always covers the hand; the fighters **bind** blades and then the buckler pins the enemy's sword or hand while the
sword strikes (*schiltslac*, the shield strike; *stichslac*). Later masters (Lignitzer, 1400s) kept the art. In England and
Italy, sword and buckler was the street and fair weapon of apprentices and servants ("swashbucklers").
**Game ideas:** the buckler gives *Shield bash* (in game). Add: **Pin the blade** (buckler and sword bind the enemy's weapon:
he cannot attack next turn, or attacks at a penalty; you get a free blow if he moves away), **Cover the hand** (a stance:
the next blow against you is worse, and you strike back). Motions: B3 (buckler punch), B1 (guard).

### 4.5 The longsword (hand-and-a-half)

**What:** a sword with a grip for two hands, about 110 to 130 cm, 1.2 to 1.8 kg; the sword of the knight on foot from
c. 1350, and the sword the great German and Italian manuals teach.
**How (unarmoured, *Blossfechten*):** four guards in the German school, **Vom Tag** (high, "from the roof"), **Ochs** (the
ox: hilt beside the head, point at the face), **Pflug** (the plough: hilt at the hip, point at the face), **Alber** (the
fool: point down, inviting). Five **master strikes**, four of them made to break a guard while defending: the **Zornhau**
(wrath strike: a strong diagonal blow that covers and threatens the face at once), **Krumphau** (crooked strike: to the
hands, crossing over), **Zwerchhau** (thwart strike: a horizontal blow to the head, the hilt high to cover), **Schielhau**
(squinting strike: with the short edge, breaking the plough and a long point), **Scheitelhau** (scalp strike: a long
vertical drop on the head, against the fool's guard). Then the **bind**: when blades meet, feel whether he is hard or
soft and **wind** the point round to his opening (*Winden*), slice his arms (*Abschneiden*), press his hands, or close in
and wrestle. Fiore (c. 1400 to 1410) teaches the same weapon with his own guards (*posta di donna*, *finestra*, *porta di
ferro* "iron door", *dente di zenghiaro* "boar's tooth", *posta longa*, *coda longa*...) and his four virtues: the lynx's
foresight, the tiger's speed, the lion's daring, the elephant's steadiness.
**How (in armour, *Harnischfechten*):** cuts are useless; the fighter grips **the middle of his blade** with the left hand
(**half-sword**) and drives the point into gaps like a short spear, or grips the blade with both hands and strikes with the
hilt like a hammer (**the murder-stroke**, *Mordschlag*), or hooks the leg with the crossguard and throws.
**Game ideas:** the game has the greatsword (*Headsman's cut*); a **longsword** of its own would be the master's weapon:
one or two hands (with a shield or not), and **three grips** as actions: **Strike** (cuts and thrusts), **Shorten the
sword** (half-sword: a sure thrust, ignores part of the armour, short range), **Hilt first** (murder-stroke: crush damage,
stuns, good against plate and helmets). And the masters' cuts as rare skills or actions: *Wrath-stroke* (attack that
gives Defence until your turn: the Zornhau's "strike and cover"), *Crooked stroke* (to the hands: the enemy's next blow is
weaker or he drops his weapon), *Squinting stroke* (breaks a spear's guard: cancels Levelled spear). Motions: A3, C1
(two-handed thrust), C4 (hilt first), B1.

### 4.6 Great swords

**What:** two-handed swords made bigger: the German **Zweihänder** (up to about 1.8 m, 2 to 3.5 kg, a long ricasso to grip
below the guard, side lugs), the Scottish **claymore** (*claidheamh mòr*, quatrefoil hilt), the executioner's sword (no
point), the Japanese **nodachi**.
**How:** held with one hand on the ricasso like a short spear, or swung in wide figures of eight; carried by the
Landsknechte's *Doppelsöldner* (double-pay men) to guard a banner or to beat aside the heads of enemy pikes and open the
square (the details are disputed: most of it comes from later writers). Slow to recover; terrifying in open space.
**Game ideas:** in game (greatsword). Add the **wide figure-eight** (Roundhouse for swords: everyone around, but a
penalty for the next turn's defence), **beat the pikes** (against a spear or polearm: no damage, but it cancels its
stance and opens the man for the next ally), and the **ricasso grip** (a close thrust). Motions: A3, C2 (horizontal sweep).

### 4.7 One-handed axes

**What:** a wedge of iron on a wooden haft: cheaper than a sword, a tool turned weapon.
**How:** chopping blows, mostly from above and the sides; the **beard** (the long lower edge) **hooks**: a shield's rim, a
weapon, an ankle, a neck; the haft parries. Thrown (the Frankish **francisca**, about 600 g, thrown at about 12 m just before
contact, to break the shield wall's nerve and shields). Axes split shields and bit deep into wood.
**Beats:** shields; unarmoured men. **Beaten by:** reach; it overcommits (a missed axe blow leaves you open).
| Weapon | Where, when | Notes |
|---|---|---|
| Bearded axe | Norse, Saxon | the hook; *in game* |
| Francisca | Franks, 500 to 750 | the thrown axe |
| Tomahawk | North America (distant lands) | thrown and swung |
| Topor, chekan | Rus | the common soldier's axe; the chekan with a hammer back |
| Tabarzin ("saddle axe") | Persia | a small axe hung from the saddle; also a dervish's emblem |
| Ono | Japan | a woodsman's and warrior-monk's axe |
| Dagger-axe (*ge*) | Bronze Age China | a blade at right angles on a pole: the ancestor of the *ji* |

**Game ideas:** *Chop, Hook shield, Make kindling* exist. Add **Throw the axe** (one use, from 2 tiles; on a hit, the
shield is lowered), **Hook the ankle** (drags the target one tile, or trips him), **Bearded hook at the neck** (pull an
enemy out of a shield wall). Motions: A1, D2 (throw), C3 (hook and pull).

### 4.8 Two-handed and long axes

**What:** a big axe on a long haft (1.2 to 1.8 m).
**How:** huge diagonal and overhead blows, the hands sliding along the haft; the butt end thrusts and parries; hooks with the
blade's horns. The **Dane axe** of the late Viking age, the housecarls at Hastings, then the **gallowglass** of Ireland and
Scotland with the **sparth** (about six feet). The East's **bardiche** (a long crescent blade on a pole) went to the Rus
streltsy (that it was also their musket rest is a myth). The **Lochaber axe** of Scotland adds a hook on top.
**Beats:** shields, men on horseback (a famous claim: a Dane axe could take a horse's head off), padding and mail by sheer
weight. **Beaten by:** the reach of spears, the speed of a sword inside its swing; it leaves its bearer without a shield,
so arrows.
**Game ideas:** in game (war axe, Dane axe, woodcutter's axe; Downward strike, Roundhouse). Add **Butt-end thrust** (a quick
blow with the haft's end: crush, pushes back one tile), **Haft parry** (a stance), and the **gallowglass** as an enemy
kit (sparth, mail shirt, aketon, conical helm). Motions: A3, C2, C3.

### 4.9 Clubs, maces, hammers and picks

**What:** weight on a stick: the oldest weapon and the answer to armour.
**How:** short, fast blows (a mace needs no edge alignment, so it is easy to use well); aimed at **heads, hands, elbows,
knees**. The flanged mace (flanges bite on plate instead of glancing), the war hammer (a hammer face to stun, a spike or
beak to punch through), the horseman's pick (*bec de corbin* one-handed, the *klevets*). Clubs were also the commonest
weapon of **judicial duels** in most of Europe (Talhoffer's duellists with faceted clubs and tall shields); the Aztec
*cuauhololli* knocked men senseless **to capture them**.
**Beats:** mail (breaks the bone under it), plate (concussion, dents that trap the joints, the pick through the plate).
**Beaten by:** reach; it has almost no parry.
| Weapon | Where, when | Notes |
|---|---|---|
| Club, cudgel, shillelagh | everywhere | *in game* |
| Knobkerrie (*iwisa*) | southern Africa | a throwing and striking club with a knob |
| Flanged mace, *pernach*, *shestopyor* ("six-feather") | Europe, Rus, Ottomans | a rank symbol too; *in game (flanged mace)* |
| *Gorz* (the ox-headed mace) | Persia (the *Shahnameh*: Fereydun's, Rostam's) | a legendary weapon for a named piece |
| *Dabbus*, *bozdoğan* | Mamluks, Ottomans | the rider's mace, carried at the saddle |
| War hammer, Lucerne hammer (as a polearm) | Europe, 1300s to 1500s | *in game (war hammer)* |
| Morning star (*Morgenstern*) | Heartlands | a spiked ball on a staff; townsmen's and peasants' weapon; *in game* |
| Gada | India | a heavy ball on a shaft; the weapon of Bhima and Hanuman in the epics |
| Kanabō | Japan | an iron-studded club **made to beat armour**; the **oni's** weapon in folklore ("like giving an oni an iron club") |
| Macuahuitl | Aztec | a wooden bat edged with obsidian blades: a club that cuts; brittle against steel |

**Game ideas:** *Bash, Ring the helm, Break their nerve* exist. Add **Strike the hand** (the target's weapon is worse or
dropped), **Knee breaker** (a low blow: slows the target), **Pick through** (the hammer's spike turned: pierce that ignores
part of the armour), **Take alive** (blunt damage that knocks out instead of killing: contracts to bring a man back
alive; the Aztec flower wars). Motions: A1, A3, C4.

### 4.10 Flails

**What:** a striking head on a chain or strap. Two quite different weapons share the name:
- the **one-handed flail** (a ball on a chain): **rarer than films show**; some historians think the chain-and-ball knight's
  flail was mostly a later romantic idea. Truer: the **kisten** of the Rus and the steppe (a weight on a strap, from the
  900s), a rider's and a robber's weapon, easy to hide in a sleeve;
- the **military flail** (a two-handed thresher with an iron-shod swingle): the peasants' and the **Hussites'** weapon
  (1420s), swung over the walls of their war wagons.
**How:** whirled and swung; the head **wraps around** a shield or a parry. Hard to control: it can hit its owner, and a
miss is a long recovery.
**Game ideas:** the game's flail ignores shields and has Daze. Add: **Whirl** (a stance: a free blow on anyone who steps
next to you, like a spear's, but with the flail's crush), the **military flail** (two-handed, cheap, a village and
peasant-revolt weapon, big damage, poor to hit), **Wrap the weapon** (catches the enemy's weapon: a disarm chance).
Motions: E5 (flail whirl and strike), A3 (the thresher).

### 4.11 Spears

**What:** a point on a pole, 2 to 3 m: the true king of the battlefield for most of history. Cheap, long, easy to learn,
good alone or in a line, with or without a shield.
**How:** **one-handed with a shield** (the Greek hoplite, the Norseman, the Zulu): thrust **overhand** (down over the
shield rims, at faces and necks) or **underhand** (at the belly and legs) (which grip the hoplites used is disputed). Its
back end has a **butt-spike** (the Greek *sauroter*, the "lizard-killer"), a counterweight, a second point if the head
breaks, and a way to finish men on the ground as the line steps over them. **Two-handed** (the boar spear, the hunting
*rogatina* with its crossbar to stop the beast running up the shaft): thrusts that slide in and out, the back hand
pushing, the front hand guiding; quick feints high and low. Fiore and the later masters taught spear-against-spear duels.
**Thrown** (see 4.15).
**Beats:** everything that comes at it head-on; horses and charging beasts (**brace the butt on the ground**). **Beaten
by:** a man inside its point; a shield that beats it aside; a cut to the shaft (rarely, it is hard).
| Weapon | Where, when | Notes |
|---|---|---|
| Dory | Greece | with the aspis |
| Hasta | early Rome | before the pilum |
| Krókspjót, winged spear | Norse, Franks | barbed or winged (lugs under the head) |
| Rogatina, boar spear | Rus, all Europe | crossbar lugs; for bear and boar; **the beast-hunter's weapon** |
| Iklwa | Zulu | the short stabbing spear, used with the isihlangu; its name is said to be the sound it makes coming out |
| Assegai | much of Africa | a light throwing spear |
| Yari | Japan | the infantry spear after 1460s |
| Qiang | China | "king of weapons"; a tassel to confuse the eye and stop blood running down |
| Lance | everywhere with horses | **couched** under the arm in the 1000s (the shock charge of the knights), a lance rest on the breastplate from the late 1300s; earlier and elsewhere held overhand or thrown |

**Game ideas:** *Thrust, Levelled spear, Stake down, Sweep* exist. Add: **Brace for the charge** (kneel, butt on the
ground: double damage to anything that charges or jumps you; beasts and cavalry), **Butt-spike** (a quick crush blow on
an adjacent enemy, no reach needed; or the finisher on a downed one), **Overhand stab** (over a shield: ignores part of the
shield), **Feint high, strike low**, **Throw the spear** (one use). Motions: A2, C1, C5 (brace), D1 (throw).

### 4.12 Pikes and long spears

**What:** the spear made long: the Macedonian **sarissa** (about 5 to 7 m, two hands, a small shield hung from the neck),
the Byzantine **kontarion** (2.5 to 4 m) and **menavlion** (a thick heavy spear for the flanks and against cavalry; what
exactly it was is disputed), the Scottish **schiltron**, the **Swiss** and **Landsknecht** pike square (from the 1300s and
1400s, about 5 m).
**How:** only in a formation: three to five rows of points out in front, the back rows' pikes up to break arrows; the square
moves and turns as one; "push of pike" when two squares meet. Halberds and two-handed swords guard its flanks and break in
when the pikes have locked.
**Game:** a battle grid of a few dozen fighters cannot field a pike square, but a **long spear of reach 3** is possible
(the third rank strikes past two friends), weak alone, very strong behind a shield wall. **Hedgehog** (allies with long
spears side by side: their Levelled spears overlap, each stronger). Motions: C1.

### 4.13 Polearms

A blade, hook, hammer or spike on a 1.8 to 2.5 m pole: the foot soldier's answer to the horseman and the armoured man.
Two kinds:

**Cutting and hooking** (cheap, many uses at once):
| Weapon | Where, when | What it does |
|---|---|---|
| Glaive | Europe | a big knife blade on a pole: cuts and thrusts |
| Bill (*brown bill*, *forest bill*) | England, Italy | a farm billhook made long: the hook pulls riders down and shields aside, the spike thrusts, the blade cuts; George Silver (1599) thought the short staff and bill the best of weapons |
| Guisarme, glaive-guisarme | France | a glaive with a hook |
| Halberd | the Swiss, then everyone, from the 1300s | **three weapons in one**: an axe blade to cleave helmets, a spike to thrust, a back hook to pull. The Swiss halberds broke the Habsburg knights (Morgarten, 1315; Sempach, 1386) |
| Voulge, Lochaber axe, bardiche | France, Scotland, Rus | long chopping blades |
| Partisan | 1500s | a broad spearhead with side lugs; a guard's and officer's weapon; *in game* |
| Atgeir | the Norse sagas | Gunnar of Hlíðarendi's "halberd" in *Njáls saga* (what it really was is unknown): saga flavour for a named piece |
| Naginata | Japan | a curved blade on a pole: wide sweeping cuts, against horses' legs; the warrior-monks' and, later, samurai women's weapon; it forced greaves into Japanese armour |
| Guandao (*yanyuedao*) | China | a heavy crescent blade on a pole, with a back spike |
| Ji | China | a spear with a crescent blade on the side |
| Tepoztopilli | Aztec | a broad wooden head edged with obsidian |

**Armour-breaking** (for knights on foot):
| Weapon | Where, when | What it does |
|---|---|---|
| Poleaxe (*pollaxe*, *Mordaxt*, *azza*) | Europe, 1400s | an axe blade or hammer head on one side, a spike or beak on the other, a top spike, a butt spike, often langets and a rondel to guard the hands; the knight's weapon of the foot tourney and the judicial duel (Fiore's *azza*; the treatise *Le Jeu de la Hache*). Used close, the hands far apart, hooking, thrusting the top spike to the face, striking with the hammer, levering the man down |
| Lucerne hammer, bec de corbin | Swiss, French | a hammer face of prongs, a long beak behind, a top spike |
| Ahlspiess (awl-pike) | Heartlands | a long square spike on a pole with a rondel: pierces plate like a needle |

**Game ideas:** a **polearm** family is the largest gap in the game today (only the partisan, filed as a spear). Its two
first actions could be **Strike** (a cut or a thrust) and **Pull down** (the hook: brings an enemy one tile closer, or
drags him to the ground; double against riders and centaurs later); a halberd adds **Cleave the helm**, a poleaxe **Top
spike** (pierce, through the visor) and **Lever him down**. Reach 2 like the spears. Motions: A3, C1, C3.

### 4.14 Staffs

The **quarterstaff** (England; about 2 to 2.7 m of hardwood), the **short staff** and **long staff** of George Silver and
Joachim Meyer, the Japanese **bō**, the Chinese **gun**. The poor man's weapon and the training weapon: strikes from both
ends, quick sweeping blows at the legs, thrusts, guards across the body. A pilgrim's and a monk's weapon; **the satyrs'
thyrsus** (a staff tipped with a pine cone) is its folklore form.
**Game ideas:** cheap, crush, reach 1 or 2; actions **Sweep the legs** (knocks down), **Ward** (a stance: blocks blows
from two sides). Motions: A3, C2.

### 4.15 Thrown weapons

| Weapon | Where | Notes |
|---|---|---|
| Pilum | Rome | a heavy javelin with a long thin iron shank; each legionary carried two (one heavy, one light), thrown at 10 to 20 m just before the charge; it pierced shields and stuck, weighing them down (that its shank was **meant** to bend is disputed) |
| Plumbata (*martiobarbulus*) | late Rome | a lead-weighted dart, five carried in the shield's hollow (Vegetius); found at Wroxeter |
| Angon | Franks | a barbed javelin with a long iron neck; the thrower **stepped on its shaft** to drag the enemy's shield down and struck the man behind (Agathias) |
| Gaesum, soliferrum | Celts, Iberians | the all-iron javelin; the *Gaesatae* were named for it |
| Sulitsa | Rus, Slavs | short javelins, several in a quiver |
| Irish darts | Gaelic Ireland | the kern's light javelins, thrown with skill (the English found them "more noisome to the horse than deadly") |
| Assegai | Africa | the throwing spear |
| Atlatl darts | Mesoamerica | a spear-thrower: a hooked stick that lengthens the arm and throws darts far harder and farther than a hand |
| Francisca | Franks | the thrown axe |
| Kpinga | Azande (Central Africa) | a many-bladed throwing knife, thrown flat after the spears; spins and hits with whatever blade it meets |
| Chakram | Sikh India | a sharpened steel ring, spun on the finger and thrown, carried on the turban |
| Shuriken | Japan | small, distracting; far less important than films say |
| Stones | everywhere | the first and last weapon; still deadly |

**Game ideas:** a **thrown weapon** as an off-hand or a belt item, one throw (or two or three) per battle: thrown at range
2 to 4 before the lines meet. Each gives something besides damage: the **pilum** fouls the shield (the shield gives no
Defence until its bearer spends AP to drop or clear it), the **angon** pulls it down, the **francisca** shakes Resolve,
the **plumbata** falls on the second rank, the **kpinga** ignores part of a shield (it spins round it). Motions: D1
(overhand javelin), D2 (side throw).

### 4.16 Slings and staff slings

The sling: two cords and a pouch, a stone or a lead bullet (Greek and Roman bullets were cast with jokes and insults on
them); the **Balearic** islanders were the ancient world's famous slingers (Vegetius thought they invented it), and the
hillforts of Iron Age Britain held heaps of sling stones. A slinger's bullet hits like a crush weapon: it rings helmets,
breaks bones under mail. The **staff sling** (a sling on a pole) throws heavier stones in an arc, over walls and shields.
The Aztecs fielded slingers too.
**Game ideas:** a cheap ranged **crush** weapon: short range, poor against shields, good against helmets (*a head hit
dazes*); for goblins, shepherds, the West's hill clans and a beggar's start. Motions: D3 (whirl and release).

### 4.17 Bows

**What:** the **self bow** (one piece of wood: the English and Welsh **longbow** of yew, about 1.8 m; the Hedeby bow of the
Norse), the **composite bow** (horn, wood and sinew glued together: shorter and stronger for its size, the bow of the steppe,
Persia, the Ottomans, the Mamluks, China, Korea; ruined by damp because the glue dissolves), the Japanese **yumi** (long,
asymmetric, gripped below the middle so it can be shot from a horse).
**How:** two draws: the **Mediterranean** draw (three fingers on the string; Europe) and the **thumb draw** (the thumb hooked
round the string, protected by a thumb ring of bone, horn, leather or stone; the steppe and all of Asia; not only the
Mongols'). Horse archers shot forward, sideways and **backwards** while riding away (the **Parthian shot**), and made it a
tactic: the **feigned retreat** that drew pursuers into an ambush. The Mamluk and steppe manuals (*Saracen Archery*, c.
1368, and others) teach **rapid shooting** with arrows held in the draw hand or the bow hand. English longbowmen shot in
**volleys** at the high arc, planted stakes before their lines (Agincourt), and shot the horses. Arrowheads: the
**broadhead** (wide, for hunting and unarmoured men and horses), the **bodkin** (narrow, against mail), fire arrows, and
the Mongols' **whistling arrow** (a signal, and a sound to frighten).
**Against armour:** mail plus padding greatly reduces but does not end the danger; plate was rarely pierced except at close
range or the gaps (how deadly the longbow really was against armour is argued both ways).
**Game ideas:** *Shoot, Aimed shot, Rain of arrows* exist. Add: **Quick shot** (two weak shots for the AP of one; steppe and
Mamluk rapid shooting; but avoid the *name*, see 5.4: **Arrows in hand**), **Shoot and fall back** (shoot, then step away
a tile: the Parthian shot; for the steppe, centaurs, elves), **Broadhead** and **bodkin** (an arrow choice: bleeding vs.
armour), **Fire arrow** (on a lit camp or a burning field; sets the target alight), **Whistling arrow** (no damage: shakes
the target's side's Resolve), **Stakes** (an archer plants a stake in front of himself: anything that charges into it
stops). Motions: A4, F4 (high volley), F5 (quick release).

### 4.18 Crossbows

**What:** a short, stiff bow on a stock, spanned by hand, with a belt hook and a stirrup, a goat's-foot lever, a windlass
(*cranequin*) or a winch, and shot with a trigger: anyone can aim it, nobody can shoot it fast. Bolts (quarrels) are short
and heavy. Europe from the 900s on (the Church banned it against Christians in 1139; nobody listened), the Genoese at Crécy,
city militias, castle walls. China had it from the 400s BC and a **repeating crossbow** (*zhuge nu*), weak but fast. The
Byzantines had a **solenarion**, a tube that shot short darts (the "mice") from a bow.
**How:** spanned behind cover (a **pavise**), shot, then spanned again; a strong crossbow (an arbalest with a windlass) shot
two bolts a minute at best.
**Game ideas:** *Shoot, Point blank, Bolt through* exist. Add the **span** as its own action (the crossbow must be spanned
again after each shot unless the shooter has the AP left: the real cost of the weapon, and a reason to stand behind a
pavise), **Set the pavise** (a portable cover tile in front of the shooter), the **repeating crossbow** (distant lands:
weak bolts, three at once). Motions: A4 (shoot), D4 (span with the stirrup).

### 4.19 Odd and rare weapons

| Weapon | Where | How | Game idea |
|---|---|---|---|
| Net and trident | the Roman *retiarius* (gladiator) | the net entangles, the trident keeps him off | *Cast the net* exists; a trident as a spear that catches blades |
| Lasso | the steppe, the Mamluks (their manuals teach lasso fighting) | caught a rider or a runner and pulled him down | **Rope him**: pull an enemy one or two tiles, or off a horse |
| Rope dart, meteor hammer | China | a weight or a blade on a long rope, whirled and shot out | reach 3 crush; for the distant East |
| Kusarigama | Japan | a sickle on a chain with a weight | entangle and cut |
| Urumi | South India | a whip-sword of thin flexible steel bands; dangerous to its own wielder | strikes everyone in an arc; a fumble hurts the wielder |
| Hook swords | Qing China | swords with hooked tips, linked to catch and pull | disarm and trip |
| Whip | everywhere for herding; the **Dullahan's** in Irish folklore is a human spine | stings, entangles, frightens horses | reach 2, light damage, disarm; **the Dullahan's spine-whip** |
| War scythe, military fork, pitchfork | peasant revolts everywhere | the scythe blade set straight on the pole | cheap polearms for village militia and the Heartlands' peasant risings |
| Mancatcher | Europe, 1500s | a forked pole with spring jaws to catch a man by the neck | **Take alive**: holds an enemy in place |
| Caltrops | everywhere | four-pointed iron spikes strewn on the ground | *Set a snare* exists; a scattered field of them |
| Fire pots, Greek fire, naft | Byzantium, the Mamluks (naft throwers) | thrown or sprayed fire | a grenade-like fire action for the Desert and the South |
| Sling-stone in a veil | Talhoffer's duel of man and woman (the man in a pit with a club, the woman with a stone in a cloth) | | a woman's improvised weapon in an event |

### 4.20 Wrestling and the empty hand

**Set aside (the owner, 2026-12-15): close fighting and wrestling are not for now.** Kept here for later; the actions
below (and Bear him down, Trip, Disarm and Kick in 5.2) are not to be built until the owner brings them back. The
**knocked down** state stays useful without them: Pull down (the polearm's hook) and Play dead need it.

Every manual has it: **Ringen** in German, Fiore's *abrazare*. Throws over the hip, trips behind the leg, arm locks,
knee strikes, pushing a man off balance, and **in armour** throwing him down to finish him with a dagger. A disarm is a
grapple. A kick to the knee or the groin is in the manuals too.
**Game ideas:** *By the collar* (step 18c, the free hand) exists. Add **Trip** (the target falls: loses Defence and AP),
**Throw** (pushes him one tile and down), **Disarm** (his weapon drops beside him; picking it up costs AP), **Kick** (a
quick shove: one tile, no damage). The fallen get up at a cost: a **knocked down** state, which several of the actions above
would share. Motions: E3 (grapple and throw), E4 (kick), B5 (fall and get up).

### 4.21 From the saddle (for centaurs and cavalry to come)

The **couched lance** (a knight's charge, the lance gripped under the arm, aimed across the horse's head; from the 1000s;
the lance rest on the breastplate from the late 1300s), the **overhand spear** and **thrown javelins** (older and eastern
riders), the **horse bow** (the Parthian shot), the rider's **sabre**, **mace** and **pick** (hung at the saddle: the Mamluk
manuals say one weapon in hand at a time, the others in their places), the **lasso**. The Mamluk *furusiyya* manuals
(al-Aqsara'i's *Nihayat al-su'l*, 1300s; the Treatise in the British Library, Add MS 20736) teach lance drills, group
exercises and dismounting an enemy. *Game: the centaurs' Gallop already charges; a couched lance would hit harder the more
tiles it galloped.*

---

## 5. The technique vocabulary: actions to build

### 5.1 What the game has, and its history

| In game | Its real technique |
|---|---|
| Slash, Chop, Bash, Thrust, Stab, Shoot | the plain blows |
| Parry | the sword's displacement (*Versetzen*), the guard (*posta*) |
| Answering steel | the counter-cut of the German school (*Nachschlag*, the Zornhau's answer); Fiore's *contrario* |
| Headsman's cut | the Scheitelhau; the great overhead blow |
| Hook shield | the bearded axe's hook (the sagas); the Zulu isihlangu hooking the shield aside |
| Ring the helm (Daze) | concussion through the helmet: maces, pommels, sling stones |
| Find the gap | the dagger and half-sword into the gaps of armour |
| Levelled spear | the spear held out to receive; the spear wall |
| Sweep | the spear's or staff's low sweep at the legs |
| Shield Wall, Shield shove, Shield bash | the shield wall; the push of shields; the boss punch |
| Roundhouse, Whirl of steel | the great sweeping blow of the two-handed axe and sword |
| Aimed shot, Rain of arrows, Point blank, Bolt through | the archer's aimed and volley shooting; the crossbow at close range |
| Stake down | pinning a man with a spear |
| Make kindling | the axe splitting a shield (holmgang: shields hewn apart) |
| Break their nerve | the terror of the mace and the war cry |
| Last kindness | the misericorde, the mercy stroke after Towton's kind of battle |
| False blow | the feint (*Fehler*) |
| By the collar | wrestling with the free hand |
| Slip past | stepping inside the point; Fiore's passing step |
| Heels in the mud | standing firm against a push |
| Cast the net | the retiarius |

### 5.2 New attack actions

*Close fighting and wrestling are set aside (the owner, 2026-12-15)*: the rows marked *(set aside)* stay for later.

Names are drafts in the game's voice; the second column says where the idea comes from. "Kind": a for attack, s for
stance, m for move, r for ranged. Motions refer to `docs/weapon_motions.md`.

| Draft name | History | Kind | What it does (draft) | Weapons | Motion |
|---|---|---|---|---|---|
| **Wrath-stroke** | the Zornhau: a strong blow that covers as it strikes | a | a blow that also gives +Defence until your next turn | longsword, swords | A1 / A3 |
| **Crooked stroke** | the Krumphau, to the hands | a | low damage; the target's next attack is weaker, a small chance he drops his weapon | swords, longsword, messer | E2 |
| **Squinting stroke** | the Schielhau, breaks the plough and the long point | a | against a spear or polearm: cancels its stance (Levelled spear), then strikes | longsword, greatsword | A3 |
| **Thwart stroke** | the Zwerchhau, a horizontal blow at the head with the hilt high | a | aimed at the head (its own head-hit chance), +Defence against blows from above | longsword, sabre | C2 |
| **Shorten the sword** | half-swording | a | a sure thrust, pierce, ignores part of the armour; adjacent only | longsword, greatsword, swords | C1 |
| **Hilt first** | the murder-stroke (*Mordschlag*) | a | the sword reversed: crush damage, good against plate and helmets, dazes | longsword, greatsword, swords | C4 |
| **Pommel strike** | everywhere in the manuals | a | a cheap quick blow to the face: low crush damage, pushes back | swords, daggers | B3 (as a punch) |
| **Bind and wind** | the bind (*Winden*) | a | the two weapons lock: neither may attack anyone else until one breaks off; the stronger (Melee) wins a free blow | swords, longsword, spears | B1 |
| **Pin the blade** | the buckler pins the sword (I.33) | a | the target cannot use his weapon next turn, or at a penalty | sword and buckler | B3 |
| **Strike the hand** | the commonest target of single combat | a | low damage; his weapon's damage falls until he binds the hurt or rests | maces, swords | E2 |
| **Knee breaker** | the low blow under the shield (Visby) | a | to the legs, under the shield; slows the target | maces, axes, swords | E2 |
| **Throw the axe / Throw the spear / Throw the knife** | francisca, javelin, kern's darts | r | one throw a battle from 2 to 4 tiles; the weapon lies where it fell | axes, spears, daggers, javelins | D1, D2 |
| **Foul the shield** | the pilum and angon in the shield | r | a hit leaves the target's shield useless until he spends AP to clear it | pilum, angon | D1 |
| **Pull down** | the bill's and halberd's hook; the bearded axe | a | drags the target one tile closer, or down (knocked down) | polearms, bearded axe | C3 |
| **Cleave the helm** | the halberd's blade | a | a heavy overhead blow at the head | halberd, poleaxe | A3 |
| **Top spike** | the poleaxe's point to the visor | a | pierce, ignores most armour at the head; the hand must be steady (−to hit) | poleaxe, awl-pike | C1 |
| **Butt-spike** | the sauroter; the butt of every polearm | a | a quick blow behind or beside, no reach needed; finishes a man down | spears, polearms | C1 (reversed) |
| **Overhand stab** | the hoplite's thrust over the shield rims | a | ignores part of the target's shield, worse to hit | spears with a shield | A2 (overhand variant) |
| **Feint high, strike low** | the spear's feints | a | after a miss on the target last turn, sure to hit | spears | C1 |
| **Bear him down** *(set aside)* | wrestling a man in armour to the ground | a | knocked down; costs much AP; strength against strength | anyone with a free hand | E3 |
| **Trip** *(set aside)* | the manuals' leg trip | a | knocked down on a hit; no damage | daggers, staffs, polearms, the free hand | E3 |
| **Disarm** *(set aside)* | Fiore's dagger disarms | a | his weapon falls beside him | daggers, the free hand, hook swords, whips | E3 |
| **Kick** *(set aside)* | the manuals' kicks | a | a shove of one tile, no damage; cheap | anyone | E4 |
| **Take alive** | the club of the Aztec flower wars; contracts for living men | a | a blow that knocks out at 0 Health instead of killing | clubs, staffs | A1 |
| **Rope him** | the lasso of the steppe and the Mamluks | r | pulls an enemy one or two tiles; a rider falls | lasso | D3 (the throw) |
| **Arrows in hand** | the rapid shooting of the steppe and the Mamluks | r | two shots at −to hit each, for the AP of one and a half | horn bow, short bows | F5 |
| **Shoot and fall back** | the Parthian shot | r | shoot, then step a tile away from the nearest enemy | horse bows, horn bow | A4 + move |
| **Whistling arrow** | the Mongols' signal arrow | r | no damage; the target's side loses Resolve | horn bow | A4 |
| **Fire arrow** | fire arrows at sieges | r | sets the target alight (damage over time), only from a lit fire | bows | A4 |
| **Sling stone to the head** | the slinger's bullet | r | crush; a head hit dazes | slings | D3 |
| **Span** | spanning the crossbow | m | the crossbow must be spanned after a shot (a cost now hidden in its AP) | crossbows | D4 |

### 5.3 New defensive actions and stances

| Draft name | History | What it does (draft) | Weapons | Motion |
|---|---|---|---|---|
| **High guard** | Vom Tag, Fiore's *finestra* and *posta di donna* | stance: the next blow you strike is stronger; you defend worse | swords, longsword, axes | B1 (high) |
| **Low guard** | Alber, *porta di ferro*: the inviting guard | stance: worse Defence, but anyone who misses you takes a free blow | swords, longsword | B1 (low) |
| **Point on line** | Pflug, Ochs, *posta longa* | stance: a free thrust on the first enemy who steps next to you (a sword's Levelled spear) | swords, longsword, spears | B1 |
| **Cover a friend** | the shield wall's overlap; the aspis covering the man on the left | stance: an adjacent ally gets your shield's Defence too | shields | B2 |
| **Brace for the charge** | the spear's butt set in the ground; the schiltron | stance: double damage to an enemy that charges or leaps on you | spears, pikes, polearms | C5 |
| **Raise the shield** | lifting the shield against arrows; the testudo | stance: big Defence against arrows and bolts, none against blows | shields | B2 |
| **Push of shields** | the Greeks' *othismos* | a shove that pushes the target and moves you into his tile; allies with shields beside you add to it | shields | B3 |
| **Set the pavise** | the crossbowman's pavise | places a cover tile in front of the shooter | pavise | B2 (kneel) |
| **Haft ward** | the staff's and long axe's guard across the body | stance: blocks the first blow from the front or the side | staffs, long axes | B1 |
| **Step out of line** | Fiore's footwork, the void | after an attack misses you, a free step | anyone light | B4 |
| **Duck** | going under a swing | the next sweep (Roundhouse, Whirl) misses you | anyone light | B4 |
| **Whirl** | the flail kept moving | stance: a free crush blow on whoever steps next to you | flails | E5 |
| **Stakes** | the longbowmen's stakes at Agincourt | places a stake tile in front: anything that charges into it stops and is hurt | bows | B2 (kneel) |

### 5.4 Names to stay away from

`docs/identity.md` asks for names of our own. These skill names belong to *Battle Brothers* and should not be used, even
where the technique is the same: Riposte, Split, Split Shield, Split Man, Decapitate, Knock Out, Knock Over, Knock Back,
Strike Down, Impale, Repel, Hook, Reap, Lunge, Gash, Puncture, Deathblow, Quick Shot, Thresh, Lash, Hail, Pound, Cudgel,
Smite, Shatter, Batter, Prong, Rotation, Footwork, Indomitable, Overwhelm, Adrenaline. Shieldwall, Spearwall and Aimed
Shot are common words the game already handles (Levelled spear for its spearwall).

### 5.5 A few formation ideas (for later, with more fighters a side)

The **shield wall** and the **swine array** (*svinfylking*: the Norse wedge, two men in front), the **testudo**, the
**phalanx** and **pike square**, the **schiltron** (a ring of spears), the **bull's horns** (*impondo zankomo*: the Zulu
chest and two horns closing round the flanks), the **feigned retreat** of the steppe, the **wagon fort** of the Hussites
(wagons chained in a ring, flails and handguns inside), the **Highland charge** (a volley, then everyone runs in with
sword and targe). For a game of a dozen a side, these can live as **adjacency bonuses** (allies with shields side by
side), as **AI behaviours** of a faction (the steppe orcs' feigned retreat; the Dead Legion's testudo), or as lair layouts
(the brigands' wagon ring).

---

## 6. The regions and factions

Each region of `docs/world_lore.md` borrows its folklore from a real tradition; its arms can borrow from the same one, so
a warband reads at a glance (the art rule of *Faction gear themes*). Below, per region: the period to borrow from, its armour
and weapons, how its people fight, and what each faction or race there could carry. ★ marks the best first picks.

### 6.1 The Heartlands (Germanic folklore; the Holy Roman Empire, 1300s to 1500s)

- **Period:** the late Middle Ages and the Landsknecht age: fencing schools, walled towns, peasant risings, Hussite wagons.
- **Armour:** gambeson and jack; brigandine ★; mail; Gothic plate for knights; kettle hat, sallet and bevor ★, bascinet,
  morion; the town militia's breastplate.
- **Weapons:** the **messer** ★ (burghers and brigands), **longsword** ★ (the fencing master's), **halberd** ★, **Lucerne
  hammer**, **awl-pike**, **morning star** (in game), **crossbow** with **pavise** ★, Zweihänder, katzbalger, Bauernwehr
  ★; the peasant's **military flail** ★, **bill**, **war scythe**, **pitchfork**.
- **How they fight:** schooled fencers (the *Fechtschulen*: Liechtenauer's art), crossbow militias behind pavises, pike and
  halberd, the peasants' wagon fort.
- **Factions:** *brigands* (messer, Bauernwehr, flail, crossbow; a robber baron in Gothic plate with a poleaxe ★);
  *deserters* (halberd, katzbalger, brigandine); *the Hexe's thralls* (pitchforks, scythes, sickles); *Kobolds* (miners:
  **pick**, small hammer, a lamp and a short crossbow ★); *Nachzehrer* (grave tools: **spade**, **mattock**, shroud and
  coffin nails as claws); *the Wild Hunt* (spectral boar spears, hunting horns); *werewolf hunters* (**boar spear**,
  silver).

### 6.2 The North (Norse; the Viking age, 800s to 1000s, and the Vendel age before it)

- **Armour:** padded coat, mail byrnie for the rich, **spectacle helm** ★ (Gjermundbu), nasal helm; round shield ★ (thin,
  painted, active).
- **Weapons:** **spear** (winged, barbed *krókspjót*) ★, **bearded axe** (in game), **Dane axe** (in game), sword (with a
  name), **seax** ★, **throwing spears** ★, the Hedeby **self bow**.
- **How they fight:** shields active, at arm's length, or overlapped in a wall; spears thrown before the clash; the wedge;
  the holmgang (three shields each); berserkers biting their shield rims (the Lewis chessmen).
- **Factions:** *northern raiders* (spear, seax, round shield, throwing spears; a chief with a named sword and mail);
  *Draugr* ★ (the barrow dead: **Vendel** helms with eyebrows of bronze, **ring-swords**, rusted mail, bronze-age **lurs**
  for horns); *Trolls* (uprooted trees, boulders thrown); *Jötnar* (huge stone clubs, ice); *Dwarves* (their homes are in
  the North's mountains: see 6.8).

### 6.3 The West (Celtic; the Iron Age La Tène, then Gaelic Ireland and Scotland)

- **Armour:** little: cloaks, torcs, painted skin; mail **invented here** (for chiefs); the long oval shield ★; later the
  gallowglass's mail and aketon, the Highlanders' targe.
- **Weapons:** **La Tène long sword**, **gaesum** (iron javelin) ★, **sling** ★ (the hillforts' sling stones), **carnyx** (the
  boar-headed war horn: *Sound the horn*) ★; later the **sparth** (gallowglass axe) ★, **Irish darts** ★, **skean**, the
  **claymore**, **targe and dirk**.
- **How they fight:** noise and terror before the clash (the carnyx, chariots, the naked *Gaesatae* of Telamon), javelins,
  then the charge with sword and shield; the kern skirmishing with darts, the gallowglass standing like a rock.
- **Factions:** *the Fair Folk* ★: **no iron** (cold iron is their bane in folklore): **bronze** leaf-shaped swords and
  spearheads of the Bronze Age, **flint "elf-shot"** arrows (the old Scots and English name for flint arrowheads found in
  fields was *elf-arrows*: they were thought to be fairies' darts that brought sickness), gold and antler; *Redcaps*
  (goblin-kin: in the Border tales the Redcap carries a **pikestaff** and wears **iron boots**) ★; *the Dullahan* (the
  **spine-whip** ★, a black horse, a head held high as a lantern); *Fomorians* (fishing gaffs, anchors, whale-bone clubs);
  *West's hill clans* (slings, darts, oval shields).

### 6.4 The East (Slavic; Kievan Rus and the steppe, 900s to 1400s; Muscovy later)

- **Armour:** **lamellar** ★ and mail, the **spired helm** ★ with a mail curtain or an iron face mask, the misiurka, the
  teardrop and round shields; later the *bekhter* and *yushman* (mail-and-plate).
- **Weapons:** **rogatina** (the boar-and-bear spear) ★, **sulitsa** javelins ★, **kisten** (the strap-flail) ★,
  **shestopyor** and **bulava** maces ★, the **topor** and **chekan** axes, **sabre** ★, **composite bow**, the **lasso**;
  later the **bardiche** ★ (the streltsy).
- **How they fight:** the druzhina (a prince's mailed retinue), the town militia with axes and hunting spears, the steppe
  riders' arrows, feigned retreats and lassos.
- **Factions:** *steppe nomads* (brigands' flavour: horn bow, lasso, sabre, lamellar of leather ★); *Orcs* (from beyond
  the steppe: **bone lamellar** (in game), the **horn bow** (in game), a heavy **broad sabre** or **cleaver**, the **lasso**,
  the **war pick** to crack armour, the **whistling arrow** to frighten ★; their tactic: feigned retreat and the pack);
  *Strigoi* (old boyars: a gilded **pernach** of rank, a long kaftan over mail); *the Leshy's men* (woodsmen's axes); *the
  Hut-witch* (a **mortar and pestle**, the folklore's own: Baba Yaga flies in a mortar and steers with the pestle) ★.

### 6.5 The South (Greco-Roman; classical Greece, the Roman legions, and Byzantium after)

- **Armour:** linothorax, bronze cuirass, **lorica segmentata** ★, mail and scale; Corinthian and Montefortino helms;
  Byzantine lamellar (*klivanion*), padded *kavadion*.
- **Weapons:** **dory and aspis** ★, xiphos, kopis; **gladius, pilum ★, scutum ★, plumbata ★**, spatha; the sarissa;
  the Byzantine **kontarion**, **menavlion**, **paramerion** (single-edged sword), mace, axe (*tzikourion*), the
  **solenarion** (dart tube), **Greek fire** ★.
- **How they fight:** the phalanx and the push of shields; the legion: pila, then gladius and scutum, the testudo; the
  Byzantines: arrows first, then spears in a wall, cavalry with maces.
- **Factions:** *the Dead Legion* ★ (pilum volley at the start of battle, scutum walls, gladius; the testudo against
  arrows as their behaviour); *Centaurs* (javelins and the **kontos** lance, a bow, a light round shield; the charge);
  *Minotaurs* (the **labrys**, the Minoan double axe ★, a labyrinth's own weapon); *Cyclopes* (thrown boulders, a smith's
  hammer: the Cyclopes forged Zeus's thunderbolts); *Satyrs* (the **thyrsus**, wineskins, pan pipes that befuddle);
  *Harpies* (talons); *Lamia, gorgons* (bronze mirrored shields are the folklore's answer to a gorgon: Perseus's shield ★
  as a named piece).

### 6.6 The Desert (Arabian and Persian; the early caliphates, the Mamluks, Safavid Persia)

- **Armour:** padded coats, mail (*zirih*), **lamellar** (*jawshan*), the **mail-and-mirror** coat (*chahar-aina*) ★, the
  **kazaghand** (padded coat with mail inside, plain outside); the spiked helm with a nasal and a mail curtain ★; the cane
  shield (*kalkan*) and the round *dhal*.
- **Weapons:** the straight **saif** ★, later the **shamshir** and **kilij** ★; the **khanjar** and **jambiya** ★; the
  **tabarzin** (saddle axe) ★; the **dabbus** and **gorz** maces; the **lance** (*rumh*); the **composite bow** with thumb
  ring ★; darts; **naft** fire pots ★; the camel.
- **How they fight:** the furusiyya of the Mamluks (lance games, rapid archery, one weapon in hand at a time), Bedouin raids,
  archers on camels.
- **Factions:** *desert bandits* (jambiya, a lance, a cane shield, a horse bow ★); *city-state guards* (mail-and-mirror,
  kilij, round shield); *Tomb kings* ★ (Egyptian Bronze Age: the **khopesh**, bronze **scale**, linen wrappings, the **was
  sceptre** as a mace, gold); *Ghuls* (bone claws); *Scorpion-men* (the bow: in the Gilgamesh epic they guard the gate of
  the sun); *Djinn* (scimitars of smokeless fire, a named piece or two).

### 6.7 Distant lands (later expansions)

| Land | Armour | Weapons | Monster ties |
|---|---|---|---|
| **East Asian** | lamellar, *ō-yoroi* (boxy, for mounted archers) and *dō-maru* (for foot), *kabuto* and *menpō*; Chinese brigandine and "mountain pattern" | **yumi** (shot from the horse: *the way of horse and bow*), **naginata**, **yari**, **tachi**, **kanabō**; **jian**, **dao**, **qiang**, **ji**, **guandao**, rope dart, meteor hammer, hook swords, repeating crossbow | **oni** with a kanabō (the proverb); **jiangshi** fought with a **peachwood sword** (Taoist folklore) ★; kappa (water) |
| **Indian** | padded coats, *zirah bagtar* (mail-and-plate), *chahar-aina*, the *dhal* | **khanda**, **talwar**, **pata** (gauntlet sword), **katar**, **urumi**, **gada**, **chakram**, **bagh nakh**, **madu**, **ankus** (elephant goad) | **rakshasa** (giant gada), **naga** (tridents), **vetala** |
| **West and Central African** | quilted cotton and mail for the Sahel's riders; the horses' **lifidi** (quilted barding); hide shields | **takouba**, **kaskara**, **shotel** (around the shield), **iklwa** and **assegai**, **isihlangu**, **knobkerrie**, **kpinga** ★ | Ninki Nanka, the tikoloshe (a knobkerrie-wielding imp) |
| **Mesoamerican** | **ichcahuipilli** (thick quilted cotton, said to be soaked in brine), the feathered *tlahuiztli* suits of the eagle and jaguar warriors, the **chimalli** | **macuahuitl** ★ (obsidian-edged club), **tepoztopilli**, **atlatl** ★ and darts, **sling**, **cuauhololli** (a club to take captives alive) | ahuizotl, the nagual (a jaguar man) |

### 6.8 The races and the monsters

- **Dwarves** (Norse *dvergar*, the North's mountains; the smiths of the gods' treasures): mining **mattocks** and **picks** ★,
  **hammers**, **axes**, heavy mail and plate (they made it), **crossbows**; short weapons for tunnels. A dwarf fights low:
  the leg cut and the knee breaker. Named pieces in the spirit of the dwarf-made treasures (Gungnir, Mjölnir, Draupnir).
- **Elves** (Norse *álfar*, Celtic *aos sí*): see the Fair Folk (6.3): bronze, flint, antler, **no iron**; the longbow and
  **elf-shot** ★; light, quick, the step out of line.
- **Centaurs** (Greek, the southern plains): javelins, the kontos, the bow and the Parthian shot ★, a light round shield;
  their kick is a weapon.
- **Winged** (Slavic Sirin and Alkonost, eastern and southern peaks): fight from above: **light javelins and darts dropped
  from height** ★, a short spear, a sling; little armour (weight); no shields.
- **Fairies** (milestone 9): tiny weapons, thorns and needles, elf-shot.
- **Orcs**: see 6.4. Their weapons should be **crude copies** of the East's and the heartland's: a cleaver made from a
  plough-share, a club with a dwarf's helmet nailed on, a bone lamellar.
- **Goblins**: cheap and many: the shiv, the stick spear, the sickle, the tiny bow (in game); add the **sling** ★, the
  **net**, **caltrops**, **pitchfork**; kobolds' mining tools; redcaps' pikestaff and iron boots.
- **Undead**: each flavour borrows its living culture's arms, rusted: draugr Norse (6.2), the Dead Legion Roman (6.5), tomb
  kings Egyptian (6.6), the Dullahan Celtic (6.3), strigoi Rus (6.4), nachzehrer the Heartlands' grave tools (6.1). The
  necromancer's **sickle and lantern**.

---

## 7. Backlog: new weapons, ready to pick from

A pool, not a plan. "New family" means the game needs that family's actions, skills branch, icons and motions first (the
polearm, thrown, sling and staff families are the biggest gaps). Kinds: c cut, p pierce, k crush. Stage: E early, M mid, L
late (the campaign's stages of 23a).

| Weapon | Family | Hands | Kind | Stage | Who carries it | Actions (draft) | Motion |
|---|---|---|---|---|---|---|---|
| Messer | sword | 1 | c | E | Heartland brigands, burghers | Slash, Parry; Crooked stroke | A1 |
| Bauernwehr | dagger | 1 | c | E | peasants, militia | Stab, Find the gap | A2 |
| Seax | dagger | 1 | c | E | northern raiders, draugr | Stab, Strike the hand | A2 |
| Skean | dagger | 1 | p | E | the West's kern | Stab, Throw the knife | A2, D2 |
| Jambiya | dagger | 1 | c | E | desert bandits | Stab, Find the gap | A2 |
| Longsword | sword (new grips) | 1–2 | c/p | M | fencing masters, knights, deserters | Slash, Shorten the sword, Hilt first | A3, C1, C4 |
| Gladius | sword | 1 | p | E | the Dead Legion | Thrust-first sword: Stab, Parry | A2 |
| Sabre | sword | 1 | c | M | steppe riders, Rus | Slash (bleeds), Parry | A1 |
| Kilij / shamshir | sword | 1 | c | L | the Desert's guards | Slash (bleeds), Parry | A1 |
| Khopesh | sword | 1 | c | M | tomb kings | Slash, Around the shield | A1 |
| Katzbalger | sword | 1 | c | M | Landsknecht deserters | Slash, Pommel strike | A1 |
| Zweihänder | sword | 2 | c | L | Doppelsöldner | Slash, Squinting stroke, figure-eight | A3, C2 |
| Francisca | thrown (new) | 1 | c | E | raiders, northern raiders | Throw the axe | D2 |
| Tabarzin | axe | 1 | c | M | desert riders | Chop, Hook shield | A1 |
| Sparth | axe | 2 | c | M | gallowglass (West) | Downward strike, Roundhouse, Butt-end thrust | A3, C2 |
| Bardiche | axe / polearm | 2 | c | L | the East's guards | Downward strike, Pull down | A3, C3 |
| Labrys | axe | 2 | c | M | minotaurs | Downward strike, Roundhouse | A3 |
| Halberd | polearm (new) | 2 | c/p | M | Heartland militia, deserters | Strike, Pull down, Cleave the helm | A3, C1, C3 |
| Bill | polearm | 2 | c | E | English-style militia, peasants | Strike, Pull down | A3, C3 |
| Glaive | polearm | 2 | c | M | guards | Strike, Sweep | A3, C2 |
| Poleaxe | polearm | 2 | k/p | L | robber barons, knights | Strike (hammer), Top spike, Bear him down | A3, C1 |
| Awl-pike | polearm | 2 | p | L | late militia | Thrust, Top spike | C1 |
| War scythe | polearm | 2 | c | E | peasant risings, the Hexe's thralls | Strike, Sweep | C2 |
| Pitchfork | spear | 2 | p | E | villagers | Thrust, Levelled spear | C1 |
| Boar spear / rogatina | spear | 2 | p | E | hunters, the East | Thrust, Brace for the charge | C1, C5 |
| Pike | spear (reach 3) | 2 | p | M | late militia | Thrust (reach 3), Levelled spear | C1 |
| Pilum | thrown | 1 | p | E | the Dead Legion | Foul the shield | D1 |
| Angon | thrown | 1 | p | M | raiders | Foul the shield (pulls it down) | D1 |
| Javelins (sulitsa, darts, gaesum) | thrown | 1 | p | E | the West, the East, centaurs, winged | Throw (2 or 3 a battle) | D1 |
| Plumbata | thrown | 1 | p | M | the Dead Legion | Throw over the front rank | D1 |
| Kpinga | thrown | 1 | c | M | distant Africa | Throw (around the shield) | D2 |
| Sling | sling (new) | 1 | k | E | goblins, shepherds, the West | Sling stone, to the head | D3 |
| Staff sling | sling | 2 | k | M | goblins, sieges | Lob over shields (an area) | D3 |
| Quarterstaff | staff (new) | 2 | k | E | pilgrims, beggars, monks | Strike, Sweep the legs, Haft ward | A3, C2 |
| Mattock / miner's pick | mace (pick) | 2 | p | E | kobolds, dwarves, nachzehrer | Strike, Pick through | A3 |
| Spade | mace | 2 | c/k | E | nachzehrer, gravediggers | Bash, Sweep | A3 |
| Kisten | flail | 1 | k | E | steppe robbers, Rus | Bash, Whirl | E5 |
| Military flail | flail | 2 | k | E | peasants, Hussite-like wagoners | Bash (over the shield), Daze | E5 / A3 |
| Shestopyor / pernach | mace | 1 | k | M | Rus boyars, strigoi | Bash, Ring the helm | A1 |
| War pick (klevets, horseman's pick) | mace | 1 | p | M | orcs, steppe riders | Pick through, Ring the helm | A1 |
| Kanabō | mace | 2 | k | L | oni (distant East) | Bash, Ring the helm, Break their nerve | A3 |
| Macuahuitl | mace (cuts) | 1–2 | c | M | distant Mesoamerica | Slash, Take alive | A1 |
| Horse bow | bow | 2 | p | M | steppe riders, centaurs | Shoot, Shoot and fall back | A4 |
| Elf-shot bow | bow | 2 | p | M | the Fair Folk | Shoot (flint: poor vs mail, sickness on a hit) | A4 |
| Yumi | bow | 2 | p | L | distant East | Shoot, Aimed shot | A4 |
| Stirrup crossbow + pavise | crossbow + shield | 2 | p | M | Heartland militia | Shoot, Span, Set the pavise | A4, D4 |
| Repeating crossbow | crossbow | 2 | p | M | distant East | three weak bolts | A4 |
| Lasso | thrown | 1 | — | M | steppe nomads, orcs | Rope him | D3 |
| Net | thrown | 1 | — | E | goblins, gladiator-like pit fighters | Cast the net (the skill's, on an item) | D2 |
| Spine-whip | whip (new) | 1 | c | L | the Dullahan | Lash at reach 2, Break their nerve | E2 |
| Pavise | shield | — | — | M | crossbowmen | Set the pavise, Shield Wall | B2 |
| Scutum | shield | — | — | E | the Dead Legion | Shield Wall, Push of shields, Raise the shield | B2, B3 |
| Aspis | shield | — | — | E | the South's hoplite dead | Shield Wall, Cover a friend | B2 |
| Round shield (Norse) | shield | — | — | E | northern raiders, draugr | Shield shove, Hook back | B2, B3 |
| Targe | shield | — | — | M | Highland-like clans of the West | Shield bash (spiked boss) | B3 |
| Kite shield | shield | — | — | M | the East's nobles | Shield Wall, covers the legs (no low hits) | B2 |
| Isihlangu | shield | — | — | M | distant Africa | Hook shield with the shield's edge | B3 |
| Bronze mirror shield | shield (named) | — | — | L | a named piece (the gorgon's bane) | turns a gaze back | B2 |

Armour pieces worth adding, by the same reasoning: **lamellar** (the East, orcs in bone, the Desert in leather) ★,
**brigandine** (the Heartlands' soldiers) ★, **mail-and-mirror coat** (the Desert), **lorica segmentata** (the Dead Legion),
**spectacle helm** (draugr), **spired helm** (the East), **sallet and bevor** (late Heartlands), **turban helm** (the Desert),
**gauntlets** (a new hands slot, for the Strike the hand actions to have an answer).

---

## 8. Myths to keep out of the game and the art

Gemini (and many games) drift towards these; they belong in the art prompts' *must not look like* lines.

- **Heavy swords.** A one-handed sword is about 1 kg, a longsword 1.2 to 1.8, the biggest Zweihänder 3.5. No slabs of iron.
- **Huge shoulder plates, spikes everywhere, skulls on armour.** Real armour is smooth (blows glance off), close-fitting, and
  its pauldrons are modest. Spikes catch blows. (Orcs may break this rule on purpose: they copy armour badly.)
- **Horned Viking helmets.** Horned helmets are Bronze Age ritual objects (Veksø), not war gear; the Norse helmet is a plain
  cap, often with a nasal or spectacles.
- **Studded leather armour.** A misreading of brigandines (the rivets are of plates inside); leather coats with studs did not
  exist as armour.
- **Knights craned onto horses, unable to rise.** A man in plate could mount, run and get up from the ground.
- **Ball-and-chain flails as the knight's weapon.** Rare at best; the flail is the peasant's thresher and the steppe's
  strap-flail.
- **Katanas cutting through plate, swords breaking swords.** Edges chip; swords rarely broke; plate defeats every cut.
- **Arrows piercing plate at any range.** They glanced; they killed horses and found gaps.
- **Shields that never break.** Thin planks: they split, and a holmgang came with three.
- **Ninjas, shuriken barrages, "the deadliest weapon".** Popular-history sites love superlatives; keep weapons honest.
- **One-handed spears held at the very end.** Spears are held near the balance, a third of the way from the butt, or with
  the hands apart when two-handed.

---

## 9. Sources

The fencing masters and manuals:
- [Johannes Liechtenauer](https://www.wikipedia.com/wiki/Johannes_Lichtenauer); [The German school](https://en.wikipedia.com/wiki/Fechtschule);
  [Sigmund Ringeck's gloss, translations on Wiktenauer](https://wiktenauer.com/wiki/Sigmund_ain_Ringeck/Keith_Farrell_2010);
  [The master cuts (ARMA)](https://thearma.org/essays/mastercuts.html); [The basic guards (ARMA)](https://thearma.org/essays/StancesIntro.htm);
  [Call to Arms: the German longsword (myArmoury)](https://myarmoury.com/feature_arms_gls.html).
- [Fiore dei Liberi](https://en.wikipedia.com/wiki/Fiore_dei_Liberi); [Fiore's poleaxe (Wiktenauer)](https://wiktenauer.com/wiki/Fiore_de'i_Liberi/Poleaxe);
  [Interpretation of Fiore's spear plays (Acta Periodica Duellatorum)](https://bop.unibe.ch/apd/article/view/7703);
  [The Flower of Battle (JWMA)](https://ejmas.com/jwma/articles/2003/jwmaart_galas_0603.htm).
- [The guards of I.33 (ARMA)](https://thearma.org/essays/I33-guards-footwork.html); [I.33 guards (ARMA)](https://www.thearma.org/Manuals/I33-guards.html);
  [Lignitzer's sword and buckler](https://thearma.org/essays/LeignitzerSandB.htm); [A textbook example (Hamburg CSMC)](https://www.csmc.uni-hamburg.de/about/blog/2022-04-22-sword-fighting.html).
- [Half-sword](https://en.wikipedia.org/wiki/Half-sword); [Mordhau](https://en.wikipedia.org/wiki/Mordhau_(weaponry)).
- [Hans Talhoffer's fight book (the Met)](https://www.metmuseum.org/essays/hans-talhoffers-fight-book-a-sixteenth-century-manuscript-about-the-art-of-fighting);
  [Talhoffer's unusual weapons (Acta Periodica Duellatorum)](https://bop.unibe.ch/apd/article/view/6870).
- [Mamluk treatise on horsemanship and arms, BL Add MS 20736 (Qatar Digital Library)](https://www.qdl.qa/archive/81055/vdc_100149816191.0x000018);
  [A Mamluk training manual](https://the-mamluk-faris.blogspot.com/2005/06/know-your-weapons-know-your-enemy.html).
- [Byzantine military manuals](https://Www.Wikipedia.org/wiki/Byzantine_military_manuals); [On handling the menavlion (Cambridge)](https://cambridge.org/core/journals/byzantine-and-modern-greek-studies/article/on-handling-the-menavlion/4E7F0E3EFEDA1F4F090C413A11077049);
  [Flies, mice and the Byzantine crossbow (Cambridge)](https://cambridge.org/core/journals/byzantine-and-modern-greek-studies/article/flies-mice-and-the-byzantine-crossbow/7F74D906892119AB1BDEE057DEC99E2D).

Armour and how it worked:
- [Experimental tests of arrows against mail and padding (Journal of Medieval Military History)](https://www.cambridge.org/core/books/abs/journal-of-medieval-military-history/experimental-tests-of-arrows-against-mail-and-padding/BEBF228DC18DB9A7F8CACE58AFAEA4C3);
  [Evaluation of mail horse armour (EXARC)](https://exarc.net/ark:/88735/10624); [Punching through some armor myths (ACOUP)](https://acoup.blog/2019/06/21/collections-punching-through-some-armor-myths/).
- [Islamic arms and armor in the Metropolitan Museum (PDF)](https://resources.metmuseum.org/resources/metpublications/pdf/Islamic_Arms_and_Armor_in_The_Metropolitan_Museum_of_Art.pdf).
- [The couched lance (Medievalists.net)](https://www.medievalists.net/2022/11/lance/); [Couched lance and mounted shock combat in the East: the Georgian experience](https://www.cambridge.org/core/books/journal-of-medieval-military-history/couched-lance-and-mounted-shock-combat-in-the-east-the-georgian-experience/284C6A12C754708E71B95827D6A16F5C).
- Askew, Formenti and Minetti (2011), *Limitations imposed by wearing armour on Medieval soldiers' locomotor performance*,
  Proceedings of the Royal Society B (walking and running in plate).

The regions:
- Greece and Rome: [Hoplite Wars I: the othismos (ACOUP)](https://acoup.blog/2025/11/14/collections-hoplite-wars-part-i-the-othismos-over-othismos/);
  [Hoplite Wars II: equipment (ACOUP)](https://acoup.blog/2025/11/21/collections-hoplite-wars-part-ii-hoplite-equipment-hoplight-or-hopheavy/);
  [Dory](https://EN.wikipedia.com/wiki/Dory_(spear)); [Why the pilum and not a spear? (ACOUP)](https://acoup.blog/2023/11/24/collections-roman-infantry-tactics-why-the-pilum-and-not-a-spear/);
  [Roman gladius and scutum (HistoryNet)](https://www.historynet.com/roman-gladius-and-scutum-carving-out-an-empire.htm); [Plumbata](https://en.wikipedia.org/wiki/Plumbata).
- The North: [Viking Age arms and armour](https://EN.wikipedia.com/wiki/Viking_helmet); [Weapons and armour in Anglo-Saxon England](https://Www.wikipedia.org/wiki/Anglo-Saxon_sword);
  [Vikings did not hide behind shield walls (Warming's argument)](https://www.ancient-origins.net/node/8969); [Dane axe](https://Www.wikipedia.org/wiki/Dane_axe);
  [Francisca](https://Www.Wikipedia.org/wiki/Francisca).
- The West: [Ancient Celtic warfare](https://Www.wikipedia.org/wiki/Celtic_warfare); [Celtic warfare (World History Encyclopedia)](https://www.worldhistory.org/Celtic_Warfare/);
  [Gaelic warfare](https://EN.wikipedia.com/wiki/Gaelic_warfare); [Galloglass](https://Www.wikipedia.org/wiki/Galloglass);
  [Kern](https://en.wikipedia.org/wiki/Kern_(soldier)); [Late medieval Irish kern (History Ireland)](https://historyireland.com/?p=6049);
  [Renaissance armies: the Irish (myArmoury)](https://myarmoury.com/feature_armies_irish.html).
- The East: [Military of Kievan Rus'](https://EN.wikipedia.com/wiki/Military_of_Kievan_Rus%27); [Bardiche](https://en.wikipedia.org/wiki/Bardiche);
  [Flail](https://Www.wikipedia.org/wiki/Flail_(weapon)); [The medieval flail (HistoryNet)](https://historynet.com/medieval-flail/);
  [Mongol bow](https://en.wikipedia.org/wiki/Mongol_bow); [Mounted archery](https://EN.wikipedia.com/wiki/Horse_archer).
- The Heartlands: [Landsknecht](https://www.wikipedia.com/wiki/Landsknecht); [Halberd](https://Www.Wikipedia.org/wiki/Halberd);
  [Renaissance armies: the Swiss (myArmoury)](https://myarmoury.com/feature_armies_swiss.php); [Polearm](https://www.wikipedia.org/wiki/Polearm);
  [Bec de corbin](https://en.wikipedia.org/wiki/Bec_de_corbin).
- The Desert: [Shamshir](https://en.Wikipedia.com/wiki/Shamshir); [Arab sword](https://EN.wikipedia.com/wiki/Arab_sword); [Scimitar](https://wikipedia.com/wiki/Scimitar).
- Distant lands: [Naginata](https://en.wikipedia.org/wiki/Naginata); [Beyond the katana](https://www.thecollector.com/lesser-known-japanese-weapons);
  [Guandao](https://www.Wikipedia.com/wiki/Guandao); [Meteor hammer](https://www.wikipedia.com/wiki/Fire_meteor); [Rope dart](https://en.wikipedia.com/wiki/Rope_dart);
  [Indian sword](https://en.wikipedia.com/wiki/Indian_sword); [Khanda](https://en.wikipedia.com/wiki/Khanda_(sword)); [Talwar](https://en.wikipedia.com/wiki/Talwar);
  [Iklwa](https://EN.wikipedia.com/wiki/Iklwa); [All you need to know about iklwas](https://the-past.com/military-history/108/objects/all-you-need-to-know-about-iklwas/);
  [Pitt Rivers Museum: arms and armour of Africa](https://weapons.prm.ox.ac.uk/index.php/tour-by-region/africa/index.html);
  [Throwing knife (UMMA)](https://umma.umich.edu/objects/throwing-knife-1983-1-149/); [Knobkerrie](https://Www.wikipedia.org/wiki/Knobkerrie);
  [Aztec warfare](https://en.wikipedia.com/wiki/Aztec_army); [Aztec warfare (World History Encyclopedia)](https://www.worldhistory.org/Aztec_Warfare/).

Also leaned on, from general knowledge and not re-checked this session (worth a look before a fact goes into the game's
own text): the Visby and Towton graves, Agathias on the angon, Kormáks saga's holmgang, Njáls saga's atgeir, Silver's
*Paradoxes of Defence* (1599), Meyer's *Gründtliche Beschreibung* (1570), Lecküchner's *Messer* (1478), *Saracen Archery*
(c. 1368), the folklore of elf-shot, the Redcap and the Dullahan's whip.
