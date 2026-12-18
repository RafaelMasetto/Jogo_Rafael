# The negotiation table and the contract: Gemini prompts (step 28e)

Steps 28b and 28c drew the table, the money bags, the contract and the givers' wax seals in code: a flat brown panel,
tan circles for the bags, the quartermaster's ledger page (24b's `parchment_d`) for the contract, a red disc with a
line drawing of the giver's office for the seal. Step 28e paints them. **Four pictures**, each its own request:

| | Picture | Shape | Where the game shows it |
|---|---|---|---|
| A | **the giver's counting table** | 4:1 | behind the bags, the gold, the round and the patience, at the top of the table window (about 630 by 110 on a 1280 by 720 screen, taller when terms are granted) |
| B | **the money bags**, a sheet of six | 3:2 | the bags on the table, up to twelve in two rows, each about 34 by 40 |
| C | **the contract**, a vellum indenture | 4:3 | the signing page: the terms, the line the captain signs on, the seal beside it (about 630 by 300) |
| D | **the five wax seals**, a sheet of six | 3:2 | beside the signature once pressed, about 76 by 76; one for each giver's office |

All four belong to **the giver's side of the table**: the war chest and the ledger (24b) are the company's own things,
worn and mended; these are the settlement's, the counting house's and the council's: better made, kept with care,
counted and locked away. They must sit well beside 24b's pieces (same light, same painted hand) and yet not look like
the company's kit: more cloth, vellum, wax and polished wood than iron, rivets and scorch marks.

## Where each picture goes

Save each as it comes from Gemini (PNG or JPEG), here:

- `art_source/gemini/negotiation/table_a.png`: A, the counting table
- `art_source/gemini/negotiation/bags_b.png`: B, the money bags sheet
- `art_source/gemini/negotiation/contract_c.png`: C, the contract
- `art_source/gemini/negotiation/seals_d.png`: D, the seals sheet

Several tries: `table_a_2.png`... Claude cuts them, shrinks them and wires them in (the table and the contract sliced in
nine as the window frame is, their corners kept and their middles stretched; the bags and seals cut from the white).
Until a picture is in, the game keeps drawing it in code, as today.

## What to attach

- **To every prompt: `art_source/gemini/ui/frame_a.png`** (the war-chest frame), with *"in exactly the same painted
  style, light and finish as this picture, but a different object"*, so the four sit with the window around them.
- **C also gets `art_source/gemini/ui/parchment_d.png`**, with *"this is the ledger page we already have: the contract
  must look clearly different from it"* (the line is in C's prompt).
- **D also gets B, once B is kept**, so the wax and the bags' cloth share the light.
- Paint them in this order: A, B, C, D, in one Gemini chat (Hydrogen, thinking on High, checked before every picture).

## Tips for Gemini

- **No text, letters, numbers or runes anywhere**: not on the contract (the game writes the terms), not on the seals
  (only the picture of the office), not on the bags. If any come: *"The same picture with no text, letters, numbers or
  runes anywhere."*
- **Straight on, flat, no perspective** for A and C (they are cut and stretched): if one comes tilted, *"The same, seen
  exactly straight on from above, perfectly flat and square to the frame, with no perspective and no cast shadow."*
- **The middles plain** in A and C: words are written on them. If something is painted there: *"The same with the
  middle completely plain and even: nothing on it."*
- **On flat pure white** for B and D: their edges are cut from the white. If they come on a table: *"The same objects
  alone on a flat, pure white background, no shadow, no surface under them."*
- **An exact grid** for B and D, every thing the same size, centred in its cell, none touching another or the edge: if
  Gemini drifts, *"The same six, laid out as an exact 3 by 2 grid of equal cells, each centred, all the same size."*

## The shared style (in every prompt)

> A painted game-interface asset for a grim, low-fantasy mercenary game, in a rich, detailed hand-painted style like a
> fine oil illustration with crisp edges: every material clearly readable (waxed oak, felted wool, coarse sackcloth,
> scraped calfskin vellum, sealing wax, linen cord), a dark warm palette of deep browns, soot black, dull brass, old
> red and the green of a counting cloth, lit by warm candle light from the upper left, so every raised edge has a thin
> bright highlight on its upper left and a soft shadow on its lower right. Things kept with care by a settlement's
> council and counting house: well made, used for years and cleaned, not battered, not royal, never ornate with gold
> filigree, gems or glowing magic. No text, no letters, no numbers, no runes anywhere.

## A. The giver's counting table (4:1, very wide, the table top filling the picture)

> [the shared style]
>
> The top of a settlement's counting table, the one a steward or a guild master sits behind when a mercenary captain
> comes to haggle over a contract, seen exactly straight down from above and filling the whole picture edge to edge,
> about four times as wide as it is tall.
>
> Its border, all the way round, about a sixth of the picture's height on every side and the same width on all four, is
> the table's heavy rim of old black-brown walnut, waxed and polished for generations until it shines softly where
> sleeves and elbows rub it, the grain running along each side, the boards joined at the corners with a plain mitre.
> The rim's inner edge is a small rounded step down to the cloth, catching a thin line of candle light along its top.
> In each corner a small square inlay of paler boxwood, plain, the same in all four corners, flush with the walnut.
>
> The middle, everything inside the rim, is a stretched counting cloth of thick felted wool, a deep, dark bottle green
> gone brownish with age, laid over the board and held tight under the rim, so that money can be counted on it without
> the coins rolling. Across it, very faint, almost lost in the nap of the wool, runs a large grid of darker green lines
> where an old chequer was once stitched, each square about as tall as half the cloth, the lines worn nearly away. The
> cloth is even everywhere, the same quiet dark green from end to end, dark enough that pale gold writing reads
> clearly on it; no coin, no bag, no pen, no paper, no stain, nothing lies on it.
>
> The one thing that belongs to this table alone: along the inner edge of the rim, on the near (bottom) side only, a row
> of small, shallow round hollows worn into the walnut, like the dents of a thousand coins pushed one by one into the
> same places to be counted in tens; they are small, quiet, and stay on the rim, never on the cloth.
>
> It must not look like a billiard or a card table (no bright green, no pockets, no felt seen in perspective), a
> war-chest lid, a stone slab, or a gilded desk; not the company's iron-strapped oak (the picture attached): finer,
> smoother, a counting house's furniture, the rim and the cloth only, straight down, filling the picture.

## B. The money bags (3:2, a sheet of six on white)

> [the shared style]
>
> A sheet of six small money bags, the coin purses a settlement's giver sets on the counting table one at a time as
> the price of a contract rises, laid out as an exact 3 by 2 grid of equal cells on a flat pure white background, each
> bag centred in its cell with white all round it, none touching another or the edge. All six are the **same size and
> the same shape**, so they can stand side by side in a row of twelve: a squat, rounded sack about as wide as it is
> tall, sitting on its own flat bottom, heavy with coins so that its belly sags and bulges outward at the sides, its
> neck gathered tight in a short ruffled crown of cloth above a cord tied twice round it. Each is seen from the front
> and a little from above, its bottom resting on an invisible floor at the same height in every cell. The bags are
> shown very small in the game, so each has a bold, simple silhouette, a dark outline where it meets the white, and a
> clear light side (upper left) and shadow side (lower right); the coins show as the rounded lumps pressing through the
> cloth, not drawn one by one.
>
> The top row is the giver's old purses, used for years, each different in one thing so that a row of them never looks
> stamped out:
>
> 1. Undyed, coarse brown sackcloth gone dark at the bottom from damp counters, tied with a frayed hemp cord; one gold
>    coin's rim just shows where the neck gapes.
> 2. The same sackcloth, a shade greyer, with a square patch of darker cloth sewn on its belly in big uneven stitches
>    and the cord tied in a fat knot whose two ends hang down its front.
> 3. Faded oxblood-red wool, worn pale on the bulges, tied with a thin leather thong; a small lead tag the size of a
>    fingernail hangs from the thong, plain, with nothing stamped on it.
>
> The bottom row is the same three purses, **just put down**, each the twin of the one above it, same cloth and same
> tie, but brighter: the cloth a little paler and cleaner where the candle catches it, the belly fuller, and from its
> neck a little spill of three or four bright gold coins lying on the white beside its foot, as if it had only now been
> set down hard enough to slop over:
>
> 4. the brown sackcloth bag of cell 1, fresh;
> 5. the patched bag of cell 2, fresh;
> 6. the red wool bag of cell 3, fresh.
>
> It must not look like a cartoon money sack with a dollar or any sign on it, a leather pouch on a belt, a treasure
> chest, a drawstring backpack, or a pile of coins without a bag; no faces, no letters, nothing glowing, no table under
> them: six bags alone on white.

## C. The contract (4:3, the page filling the picture)

> [the shared style]
>
> A mercenary contract, as a council of the Middle Ages wrote it: one sheet of fine calfskin vellum, seen exactly flat
> from above and filling the whole picture edge to edge. The vellum is smooth, creamy white with a faint warm grey
> tinge, its surface softly mottled with the pale ghosts of the animal's hair follicles and a few faint darker veins
> running through the skin; it is thinner and cleaner than rag paper, with a slight sheen where the candle light falls.
> The middle of the sheet, four fifths of it, is even and plain, the same quiet cream everywhere, so that dark ink
> written on it reads easily; nothing is written, drawn or stamped anywhere.
>
> The one thing that belongs to this contract alone: its **top edge is cut in a deep wavy line**, a row of even,
> rounded scallops running the whole width of the sheet, because the contract was written twice on one skin and cut
> apart through the middle, the giver keeping the other half; only the two halves laid together fit, and so prove the
> deal. The cut is clean, done with a knife, the vellum's edge along it very slightly thicker and paler. The other three
> edges are straight and trimmed, with a faint shadow of handling along them.
>
> Down both sides, a finger's width in from the edge, runs a column of tiny pinpricks, evenly spaced, from top to bottom,
> where the scribe pricked the sheet to rule it; between them, so faint that they nearly vanish, fine dry-point ruled
> lines cross the sheet from side to side, blind, without ink, catching the light only as hairlines. Along the bottom
> edge the vellum is folded up on itself in a narrow, flat turned-up strip, the width of a thumb, the full width of the
> sheet, and through that fold, in its middle, two small slits are cut side by side, as for a seal's tag; no tag, no
> cord and no seal hang from them.
>
> It must not look like the ledger page attached (no honey-coloured rag paper, no singed brown edges, no char, no ale
> ring), nor a scroll with rolled ends, a treasure map, a clean modern sheet of paper, or an illuminated page with gold
> and pictures: a pale, plain, carefully ruled sheet of vellum with its one scalloped edge, flat, filling the picture.

## D. The five wax seals (3:2, a sheet of six on white)

> [the shared style]
>
> A sheet of seals of sealing wax, the seals the contract givers of a mercenary game press beside a captain's
> signature to make the contract binding, laid out as an exact 3 by 2 grid of equal cells on a flat pure white
> background, each seal centred in its cell with white all round it, none touching another or the edge, all six the
> **same size**. Each is seen exactly straight down from above: a round blob of wax that has spread unevenly on the
> vellum, its rim thick, lumpy and glossy, a few little drips and tongues of wax run out beyond the round on one side;
> in its middle a deep round impression pressed by a seal matrix, about two thirds of the blob's width, with a raised
> plain ring as its border and, inside the ring, one picture standing up in relief, bold and simple enough to read when
> the seal is shown very small. The wax is shiny where it bulges, catching a small hot highlight on the upper left, and
> dull in the deep places of the impression. No letters, no words, no numbers in the ring or anywhere: only the picture.
>
> 1. **The reeve's** (a village): natural, unbleached beeswax, a warm honey-brown, slightly cloudy; the picture a sheaf
>    of three ears of wheat bound round the middle with a twisted band, the ears' grains each a little bead.
> 2. **The guild master's** (a town): a dark green wax, deep and glossy, nearly black in the hollows; the picture a
>    stonemason's or smith's hammer standing upright, its head across the top and its handle down the middle.
> 3. **The merchant's** (a town): bright vermilion red wax; the picture a hanging balance, a short beam across the top
>    with a pan hanging from each end on three fine cords, the two pans level.
> 4. **The steward's** (a city): a deep crimson wax with a darker, almost purple, core; the picture a large key standing
>    upright, its round bow at the top, its bit with two square teeth at the bottom right.
> 5. **The castellan's** (a castle): a dark oxblood-brown red wax, heavy and thick, its rim the lumpiest of all; the
>    picture a square castle tower seen from the front, three battlements on top and a narrow arched door at its foot.
> 6. **A fresh drop, not yet pressed**: a pool of the steward's crimson wax just poured, round, smooth and glassy, its
>    top bulging and plain with no ring and no picture, a curl of wax trailing from it where the stick was lifted away.
>
> The five pressed seals must not look alike apart from their colour: each picture stands out from its own wax as
> plainly as the others, each blob spread in its own lumpy way. It must not look like a coin, a badge, a medal, a
> button or a gem, nor carry a coat of arms, a lion, a crown, a face, a cross or any letters; no ribbon, cord, paper or
> table under them: six blobs of wax alone on white.

## Painted so far

All four, 2026-12-18, each kept at the first try (`table_a.jpeg`, `bags_b.jpeg`, `contract_c.jpeg`, `seals_d.jpeg`): the
table's old chequer came as dashed stitching, the contract on a dark ground (taken out by the cut). Cut by
`tools/cut_negotiation.gd` into `assets/ui/negotiation/`.
