# The interface's pieces: Gemini prompts (step 24b)

The owner's word of 2026-12-14: the look drawn in code (24a, `scripts/ui/ui_frame.gd`) "is not looking good at all";
the interface's pieces are painted in Gemini instead, like the icons and the places. Five pictures, each its own
request, each unlike the others, all of one company's belongings: **the window frame** (A), **the title plaque** (B),
**the button** (C), **the parchment page** (D) and **the small ornaments** (E, a sheet).

The idea that ties them: the interface is **the company's own kit**. The windows are the lid of its war chest, the
titles a plaque nailed to it, the buttons the brass-shod tabs of its ledger, the words its quartermaster's pages.
Nothing royal, nothing elven, nothing glowing: worn, mended, used for years by sellswords who carved their tallies
into it. Our own, not like any other game's: no stone slabs, no gold filigree, no blue glass gems.

## Where each picture goes

Save each as it comes from Gemini (PNG or JPEG), here:

- `art_source/gemini/ui/frame_a.png`: A, the window frame
- `art_source/gemini/ui/plaque_b.png`: B, the title plaque
- `art_source/gemini/ui/button_c.png`: C, the button
- `art_source/gemini/ui/parchment_d.png`: D, the parchment page
- `art_source/gemini/ui/ornaments_e.png`: E, the ornaments sheet

Several tries: `frame_a_2.png`... Claude cuts them, shrinks them and puts them in `assets/ui/frames/`, where the
game slices the frame, the plaque, the button and the page in nine (their corners kept, their sides and middle
stretched or tiled), so each fits a window of any size.

## Tips for Gemini

- Thinking on **High**, checked before every picture (a new page drops it to Low); Neon where the account has it.
- From the second picture on, **attach the frame (A) kept** and say *"in exactly the same painted style, light and
  materials as this picture"*, so the five look like one set.
- **No text, letters, numbers or runes anywhere**: if any come, *"The same picture with no text, letters, numbers or
  runes anywhere."*
- **Straight on, flat, no perspective**: the pieces are cut and stretched, so a tilt or a shadow falling across them
  spoils them. If one comes tilted: *"The same, seen exactly straight on, perfectly flat and square to the frame,
  with no perspective and no cast shadow."*
- **The middle plain**: the frame's, the plaque's, the button's and the page's middles are stretched to any size,
  so they must be even, with nothing in them. If something is painted there: *"The same with the middle completely
  plain and even: no carving, no nails, no marks in it."*
- **On flat pure white** (B, C and E): their edges are cut from the white. If it comes on a table, a wall or a
  gradient: *"The same object alone on a flat, pure white background, no shadow, no surface under it."*

## The shared style (in every prompt)

> A painted game-interface asset for a grim, low-fantasy mercenary game, in a rich, detailed hand-painted style
> like a fine oil illustration with crisp edges: every material clearly readable (grained oak, hammered iron,
> worn brass, cracked leather, rough paper), a dark warm palette of deep browns, soot black, dull brass and old
> iron, lit by warm lantern light from the upper left, so every raised edge has a thin bright highlight on its
> upper left and a dark shadow on its lower right. Seen exactly straight on, perfectly flat, with no perspective,
> no tilt and no cast shadow. Worn by years of use, mended, scratched and dented, never new, never royal, never
> ornate with gold filigree, gems or glowing magic. No text, no letters, no numbers, no runes anywhere.

## A. The window frame (1:1, square)

> [the shared style]
>
> A square window frame made like the lid of an old mercenary company's war chest, filling the whole picture edge
> to edge. The frame's border is about a tenth of the picture's width on every side, and all four sides are the
> same width. It is built of thick, dark smoke-stained oak boards, their grain running along each side, the boards
> joined at the corners with a mitre. Along the middle of each side runs a flat strap of black hammered iron, held
> down by round-headed iron rivets spaced evenly, every rivet the same, the iron pitted and worn bright on its
> edges where hands have rubbed it.
>
> At each of the four corners sits a heavy corner guard of dull, greenish-brown old brass, shaped like the
> cross-guard of a sword bent around the corner: two short quillons running along the two sides, ending in small
> rounded knobs, and in the corner itself a square boss with a deep-set iron nail. The four guards are identical,
> each turned to its corner. The brass is scratched and darkened in the hollows, worn golden on the knobs.
>
> The one thing that belongs to this frame alone: on the inner edge of the oak, all round, small notches are cut
> in groups of five, the company's tally of battles survived, four upright strokes and one across, carved with a
> knife, some older and darkened, some fresh and pale; they are small, quiet, and stay on the inner edge only.
> Between the oak and the middle runs a thin inner moulding, a rounded bead of darker wood, which casts a soft
> shadow inward.
>
> The middle of the frame, the large square inside it, is the chest's lid seen from inside: completely plain,
> even, flat dark walnut-brown wood with a fine, quiet vertical grain, the same tone everywhere, slightly darker
> than the frame, with no knots, no carving, no nails, no marks, nothing in it at all, so text can be read on it.
>
> It must not look like stone, a gilded picture frame, an elven or a sci-fi panel, or a chest seen at an angle:
> only the frame, straight on, filling the picture.

## B. The title plaque (16:9, the plaque wide across the middle)

> [the shared style]
>
> A long horizontal name plaque, as a mercenary company nails over the door of its quarters, alone in the middle
> of a flat pure white background, about four times as wide as it is tall, filling most of the picture's width.
> Its body is a single thick board of dark oak with the grain running along it, its long top and bottom edges
> bevelled, and the board's face slightly darker toward its middle. The middle two thirds of its face are plain
> and even, with nothing on them, where the title is written.
>
> Each end of the plaque is capped by a piece of blackened iron folded over the board's end like the ferrule of a
> spear, ending in a short, broad leaf-shaped point that juts out beyond the board on the left and on the right,
> the two ends mirror images of each other. Each iron cap is held by two big square-headed nails, one above the
> other. Where the iron meets the wood, a narrow band of old brass wire is wound three times round the board.
>
> The one thing that belongs to this plaque alone: a short length of rough, frayed hemp rope hangs in a slack
> curve from the top of the left cap to the top of the right cap, above the board, as if the plaque had been hung
> by it on a nail; the rope is pale straw-coloured against the dark wood. Thin hairline cracks run along the grain
> near the ends; one corner of the board is chipped.
>
> It must not look like a scroll, a ribbon banner, a stone tablet, a gold nameplate or a shop sign with painted
> words: a plain oak plaque with iron ends, its middle empty.

## C. The button (16:9, the button wide in the middle)

> [the shared style]
>
> One wide button for the game's menus, alone in the middle of a flat pure white background, about three times as
> wide as it is tall, filling half the picture's width: a raised slab of thick, oiled, dark red-brown leather
> stretched tight over a wooden block, its face gently domed so it catches the light along its top edge and falls
> into shadow along its bottom one. Its corners are rounded, only a little.
>
> Its edge, all the way round, is bound in a narrow strip of worn brass, folded over the leather like the binding
> of an old ledger's corner, held by small round brass studs spaced evenly along the long sides, three on the
> top, three on the bottom, one on each short side. On each of the four corners sits a small triangular brass
> corner cap, like those on a book cover, worn to a soft gold where thumbs have pressed.
>
> The one thing that belongs to this button alone: the leather's face is stitched around, just inside the brass,
> with a single line of pale, waxed linen thread in even saddle stitches, and in the very middle of the face the
> leather has darkened and gone smooth from years of being pressed; that middle stays plain and even, with no
> mark, no symbol, no tooling, nothing in it, because words are written there.
>
> It must not look like a modern app button, a gem, a stone, a metal plate with rivets all over, or glowing:
> leather, brass, linen thread, worn by hands.

## D. The parchment page (4:3, the page filling the picture)

> [the shared style]
>
> A single page of the company quartermaster's ledger, filling the whole picture edge to edge, seen exactly flat
> from above: heavy, rough, cream to warm honey-coloured paper made from rags, with a faint laid texture of fine
> parallel lines and a few small dark flecks in the pulp. The middle of the page, three quarters of it, is even and
> plain, an evenly lit warm cream, quiet enough that dark ink written on it reads easily; nothing is written,
> drawn or stamped anywhere.
>
> Toward the edges the paper darkens to deep honey and then to brown, as if it had been carried for years in a
> leather satchel and dried by the fire: the outer edge, about a twelfth of the page wide, is singed in an uneven
> brown band, and at the very rim a thin line of black char, the edge itself ragged and bitten but never torn
> through, all four sides alike.
>
> The one thing that belongs to this page alone: in the upper left corner, a faint ring left by the foot of an ale
> cup, a pale brown circle half faded; and along the right edge, two tiny holes where a needle once stitched the
> page into its book. Nothing else: no writing, no drawings, no seal, no ribbon.
>
> It must not look like a scroll with rolled ends, a treasure map, a clean white sheet, or old paper photographed
> on a table: the page alone, flat, filling the picture.

## E. The small ornaments (1:1, a sheet of six on white)

> [the shared style]
>
> A sheet of six small interface ornaments for the same game, laid out as an exact 3 by 2 grid of equal cells on
> a flat pure white background, each ornament centred in its cell with white all round it, none touching another
> or the edge, all in old brass, blackened iron and dark oak, all lit the same way.
>
> 1. A long, thin horizontal divider, the full width of its cell: a narrow strap of blackened iron with a small
>    round brass rivet at each end and, in its middle, a small brass boss shaped like a coin seen flat, with no
>    face or letters on it, only a raised rim.
> 2. A single brass corner piece for a small box: an L shape of folded brass with a rivet where its arms meet,
>    pointing to the upper left, its two arms the same length.
> 3. A small round brass stud the size of a coin, domed, worn bright on its top, with a dark ring of grime around
>    its base.
> 4. A horizontal empty bar holder, wide and thin, four times as wide as tall: a narrow trough of dark oak edged
>    in blackened iron, its long inside empty and plain dark, for a coloured bar of health to fill.
> 5. A small, square tooltip frame: a thin border of dark leather stitched with pale thread, with tiny brass
>    corner caps, its middle plain dark brown leather, even and empty.
> 6. A small crest made of two short crossed sword blades behind a round iron buckler, plain, no emblem on the
>    buckler, the size of an icon.
>
> No text, letters or numbers anywhere; nothing glowing.

## Painted so far

All five, 2026-12-14, batch 1, in one Gemini chat ("Mercenary Chest Frame", the owner's account, Hydrogen on High), A
first and B to E asked "in exactly the same painted style" as it, each kept at the first try:

- `frame_a.png` (and Gemini's full size, `frame_a_full.jpg`): as asked, tally marks and all.
- `plaque_b.png`: the brass wire came as bands of wire wound across the board; kept.
- `button_c.png`, `parchment_d.png`: as asked.
- `ornaments_e.png`: the brass corner points the wrong way (unused so far); the crest is kept for the main menu (24c).

Cut by `tools/cut_ui_frames.gd` into `assets/ui/frames/`: window, plaque, button, page, strap and coin (the divider,
its coin cut out so the strap stretches), trough, leather.
