# The gear's paper-doll layers: Gemini prompts (step 33f-2)

*Written by `tools/gear_layers.gd -- prompts` from `gear_layers/pieces.md` (each piece's description, in painting order)
and the gear still without art of its own: change those, not this file, and write it again.*

The owner, 2026-12-20: figures and gear come from Gemini (`CLAUDE.md`, *Figures, gear and animations from Gemini*), seven
peoples a picture. Each picture is one piece of armor worn by every people of a sheet at once, painted over their
mannequins (the bare bodies, flat green, `gear_layers/mannequins_<sheet>.png`), with the same peoples in their own clothes
attached for the style (`dressed_<sheet>.png`):

- **men**: the human, dwarf, elf, winged, orc and goblin men; **men and the dead** adds the skeleton and the draugr, for
  the pieces the dead wear too;
- **women**: the human, dwarf, elf, winged, orc and goblin women. The women's picture attaches the men's, painted first,
  so the piece is the same on everyone.

Painted in the paint queue (`tools\paint_queue.ps1`), one picture a chat. Then Claude cuts each into the layer of every
people that lacks it (the "Cut for" line), fitted to their idle, walk and hit, and writes a `_check.png` beside it:

```
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/gear_layers.gd -- cut ID
tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
```

The pieces are also worn by peoples who already have art for them (a human's chainmail); they are painted on everyone for
the likeness and cut only where they are missing. The painted blows (Gemini's action sheets) keep each piece's recoloured
stand-in until it is painted on them too. Gloves are not here: the figures draw no hands slot yet.

<!-- paint-style: men sheet -->

> The first attached picture redrawn exactly as it is, keep the background pure white: the same 6 figures, in the same places and the same poses, pixel for pixel, each the same size. Every figure is a mannequin, a flat silhouette in two greens only, bright green for the body and dark green for its outline and inner lines, standing seen three-quarters from above and facing the lower right. They are, in the top row from left to right: a human man, of middling build, a dwarf man, short, broad and barrel-chested, with thick arms, an elf man, tall and slender, with long pointed ears swept back; in the bottom row from left to right: a winged man, of a hawk-headed folk with a hooked beak, his two great feathered wings folded around his sides, an orc man, big and heavy, with huge shoulders, a thick neck and tusks, a goblin man, small and hunched, with big ears and long thin arms. Keep every mannequin exactly as it is wherever it shows: the same two flat greens, no shading, no face, no skin, no hair, no other colour on it.
>
> Add only one thing, the same on every figure: the piece described below, worn as it would sit on a real body and fitted to each one's own build (wider on the broad ones, longer on the tall ones, smaller on the small ones), each the same piece in the same colours, with the same marks and the same wear, only its size and cut fitted to the body. A winged figure's wings stay exactly as they are, mannequin green: the piece passes under them. Draw it in crisp pixel art exactly like the second attached picture, which shows the same peoples dressed by this game's own artist (for the style only: do not copy their clothes): the same big square pixels, each pixel of a mannequin one pixel of the art, the same dark outline, the same few flat shades with hard edges, the light from the upper left. Nothing on the added thing is green: no green tint, no green reflection, no green shadow or rim of light on it, and no white outline around it; where it covers a figure, the figure does not show through. Which hand is which: the figures face the lower right, so each one's RIGHT hand is the one on the LEFT side of the figure. Change nothing else: not a pose, not a hand, not a wing, not the mannequins' greens, not the background; no ground, no shadow, no text, no other figure.
>
> Every texture must read at this size, from across a battlefield: mail is a fine even checker of single grey pixels; scales are stepped rows of small rounded tiles, each with a pale top edge and a dark tip, the rows offset like brickwork, never a checker; plate is broad smooth shapes with one bright highlight and dark hollows; leather is flat colour with a few creases and stitch lines; cloth is soft folds. Two pieces of a different make must never share a texture.
>
> The grade must read at a glance: a Common piece is plain, rough and cheap (iron, leather, cord, a little rust); a Quality one clean and well made; a Professional one a soldier's pride (bright steel, good leather, a little brass); a Masterwork one a master's, mirror-bright, with a maker's mark; a Named one old and famous, the one thing on a battlefield you would look at twice.

<!-- paint-style: men and dead sheet -->

> The first attached picture redrawn exactly as it is, keep the background pure white: the same 8 figures, in the same places and the same poses, pixel for pixel, each the same size. Every figure is a mannequin, a flat silhouette in two greens only, bright green for the body and dark green for its outline and inner lines, standing seen three-quarters from above and facing the lower right. They are, in the top row from left to right: a human man, of middling build, a dwarf man, short, broad and barrel-chested, with thick arms, an elf man, tall and slender, with long pointed ears swept back, a winged man, of a hawk-headed folk with a hooked beak, his two great feathered wings folded around his sides; in the bottom row from left to right: an orc man, big and heavy, with huge shoulders, a thick neck and tusks, a goblin man, small and hunched, with big ears and long thin arms, a skeleton, bare bones, a draugr, a dead northern warrior, gaunt and withered. Keep every mannequin exactly as it is wherever it shows: the same two flat greens, no shading, no face, no skin, no hair, no other colour on it.
>
> Add only one thing, the same on every figure: the piece described below, worn as it would sit on a real body and fitted to each one's own build (wider on the broad ones, longer on the tall ones, smaller on the small ones), each the same piece in the same colours, with the same marks and the same wear, only its size and cut fitted to the body. A winged figure's wings stay exactly as they are, mannequin green: the piece passes under them. Draw it in crisp pixel art exactly like the second attached picture, which shows the same peoples dressed by this game's own artist (for the style only: do not copy their clothes): the same big square pixels, each pixel of a mannequin one pixel of the art, the same dark outline, the same few flat shades with hard edges, the light from the upper left. Nothing on the added thing is green: no green tint, no green reflection, no green shadow or rim of light on it, and no white outline around it; where it covers a figure, the figure does not show through. Which hand is which: the figures face the lower right, so each one's RIGHT hand is the one on the LEFT side of the figure. Change nothing else: not a pose, not a hand, not a wing, not the mannequins' greens, not the background; no ground, no shadow, no text, no other figure.
>
> Every texture must read at this size, from across a battlefield: mail is a fine even checker of single grey pixels; scales are stepped rows of small rounded tiles, each with a pale top edge and a dark tip, the rows offset like brickwork, never a checker; plate is broad smooth shapes with one bright highlight and dark hollows; leather is flat colour with a few creases and stitch lines; cloth is soft folds. Two pieces of a different make must never share a texture.
>
> The grade must read at a glance: a Common piece is plain, rough and cheap (iron, leather, cord, a little rust); a Quality one clean and well made; a Professional one a soldier's pride (bright steel, good leather, a little brass); a Masterwork one a master's, mirror-bright, with a maker's mark; a Named one old and famous, the one thing on a battlefield you would look at twice.

<!-- paint-style: women sheet -->

> The first attached picture redrawn exactly as it is, keep the background pure white: the same 6 figures, in the same places and the same poses, pixel for pixel, each the same size. Every figure is a mannequin, a flat silhouette in two greens only, bright green for the body and dark green for its outline and inner lines, standing seen three-quarters from above and facing the lower right. They are, in the top row from left to right: a human woman, of middling build, a dwarf woman, short, broad and sturdy, an elf woman, tall and slender, with long pointed ears swept back; in the bottom row from left to right: a winged woman, of an owl-like, bird-headed folk with a small beak, her two great feathered wings folded at her sides, an orc woman, with tusks, her build here as slim as the human woman's, a goblin woman, small and wiry, with big ears and long thin arms. Keep every mannequin exactly as it is wherever it shows: the same two flat greens, no shading, no face, no skin, no hair, no other colour on it.
>
> Add only one thing, the same on every figure: the piece described below, worn as it would sit on a real body and fitted to each one's own build (wider on the broad ones, longer on the tall ones, smaller on the small ones), each the same piece in the same colours, with the same marks and the same wear, only its size and cut fitted to the body. A winged figure's wings stay exactly as they are, mannequin green: the piece passes under them. Draw it in crisp pixel art exactly like the second attached picture, which shows the same peoples dressed by this game's own artist (for the style only: do not copy their clothes): the same big square pixels, each pixel of a mannequin one pixel of the art, the same dark outline, the same few flat shades with hard edges, the light from the upper left. Nothing on the added thing is green: no green tint, no green reflection, no green shadow or rim of light on it, and no white outline around it; where it covers a figure, the figure does not show through. Which hand is which: the figures face the lower right, so each one's RIGHT hand is the one on the LEFT side of the figure. Change nothing else: not a pose, not a hand, not a wing, not the mannequins' greens, not the background; no ground, no shadow, no text, no other figure.
>
> Every texture must read at this size, from across a battlefield: mail is a fine even checker of single grey pixels; scales are stepped rows of small rounded tiles, each with a pale top edge and a dark tip, the rows offset like brickwork, never a checker; plate is broad smooth shapes with one bright highlight and dark hollows; leather is flat colour with a few creases and stitch lines; cloth is soft folds. Two pieces of a different make must never share a texture.
>
> The grade must read at a glance: a Common piece is plain, rough and cheap (iron, leather, cord, a little rust); a Quality one clean and well made; a Professional one a soldier's pride (bright steel, good leather, a little brass); a Masterwork one a master's, mirror-bright, with a maker's mark; a Named one old and famous, the one thing on a battlefield you would look at twice.

### 1. Thick tunic (`tunic`, chest, basic)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, human_female, human_male, winged_female, winged_male (as `top-tunic`).

<!-- paint: art_source/gemini/gear_layers/tunic_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Thick tunic, men -->

> [the men sheet above]
>
> The thing to add: **the thick tunic**. A thick tunic of undyed wool, the cheapest thing a sellsword wears to a fight: it hangs from the shoulders to the middle of the thighs, with **short loose sleeves to the elbow** and a plain round neck, belted at the waist with a length of knotted **hemp cord**, the cloth bunching over it. Oatmeal grey-brown, a darker band of grime along the hem, a **sewn patch of a different, rust-red cloth on the left side of the chest** where a cut was mended, loose threads at the hem. Soft folds, no padding, no stitching pattern. Common: it must not look like a gambeson (no quilting), a robe (it stops at mid-thigh) or a shirt of a richer cloth.

<!-- paint: art_source/gemini/gear_layers/tunic_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/tunic_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Thick tunic, women -->

> [the women sheet above]
>
> The thing to add: **the thick tunic**. A thick tunic of undyed wool, the cheapest thing a sellsword wears to a fight: it hangs from the shoulders to the middle of the thighs, with **short loose sleeves to the elbow** and a plain round neck, belted at the waist with a length of knotted **hemp cord**, the cloth bunching over it. Oatmeal grey-brown, a darker band of grime along the hem, a **sewn patch of a different, rust-red cloth on the left side of the chest** where a cut was mended, loose threads at the hem. Soft folds, no padding, no stitching pattern. Common: it must not look like a gambeson (no quilting), a robe (it stops at mid-thigh) or a shirt of a richer cloth.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 2. Leather cuirass (`leather_armor`, chest, quality)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, winged_female, winged_male (as `top-leather-armor`).

<!-- paint: art_source/gemini/gear_layers/leather_armor_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Leather cuirass, men -->

> [the men sheet above]
>
> The thing to add: **the leather cuirass**. A leather cuirass: a **front and back of thick, stiff brown leather** shaped to the chest, from the base of the neck to the hips, laced together **down each side with leather thongs**, over a dull **olive-green cloth shirt** whose sleeves show to the elbow. Two broad leather straps over the shoulders, buckled with plain iron buckles; the leather a warm saddle brown, darker where it is worn, with a **pale scuffed patch** at the belly; a raised edge rolled around the neck and armholes. Quality: clean, well oiled, evenly stitched. It must not look like a waistcoat, a steel breastplate or a padded coat.

<!-- paint: art_source/gemini/gear_layers/leather_armor_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/leather_armor_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Leather cuirass, women -->

> [the women sheet above]
>
> The thing to add: **the leather cuirass**. A leather cuirass: a **front and back of thick, stiff brown leather** shaped to the chest, from the base of the neck to the hips, laced together **down each side with leather thongs**, over a dull **olive-green cloth shirt** whose sleeves show to the elbow. Two broad leather straps over the shoulders, buckled with plain iron buckles; the leather a warm saddle brown, darker where it is worn, with a **pale scuffed patch** at the belly; a raised edge rolled around the neck and armholes. Quality: clean, well oiled, evenly stitched. It must not look like a waistcoat, a steel breastplate or a padded coat.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 3. Ring jerkin (`ring_jerkin`, chest, common)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-ring-jerkin`).

<!-- paint: art_source/gemini/gear_layers/ring_jerkin_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Ring jerkin, men -->

> [the men sheet above]
>
> The thing to add: **the ring jerkin**. A ring jerkin, a poor man's mail: a **sleeveless jerkin of brown leather** from the shoulders to the hips, **sewn all over with flat iron rings** in close rows, each ring a single dull grey pixel or two, some missing so the leather shows in gaps; a **rough hemp shirt** shows at the arms to the elbow. A leather belt with a plain iron buckle; a few rings rusted orange; the hem uneven where the leather was cut by eye. Common: rough, heavy, cheap. It must not look like real mail (the leather shows between the rings) or a studded biker's vest.

<!-- paint: art_source/gemini/gear_layers/ring_jerkin_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/ring_jerkin_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Ring jerkin, women -->

> [the women sheet above]
>
> The thing to add: **the ring jerkin**. A ring jerkin, a poor man's mail: a **sleeveless jerkin of brown leather** from the shoulders to the hips, **sewn all over with flat iron rings** in close rows, each ring a single dull grey pixel or two, some missing so the leather shows in gaps; a **rough hemp shirt** shows at the arms to the elbow. A leather belt with a plain iron buckle; a few rings rusted orange; the hem uneven where the leather was cut by eye. Common: rough, heavy, cheap. It must not look like real mail (the leather shows between the rings) or a studded biker's vest.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 4. Scale coat (`scale_coat`, chest, quality)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-scale-coat`).

<!-- paint: art_source/gemini/gear_layers/scale_coat_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Scale coat, men -->

> [the men sheet above]
>
> The thing to add: **the scale coat**. A scale coat: a coat from the shoulders to the middle of the thighs, **covered all over, chest, belly, back, skirt and sleeves, in overlapping iron scales like a fish's or a roof's shingles**, every scale pointing down. At this size draw the scales as **clear stepped rows of small rounded tiles**: each row a band two pixels high, each scale in it two or three pixels wide with a **pale curved top edge and a dark pointed bottom tip**, the tips of one row overlapping the tops of the row below, the rows **offset by half a scale like brickwork**, so the whole coat reads as horizontal scalloped stripes from across the field. Never a checkerboard of single grey and dark pixels: that is mail, and this is not mail. The scales are sewn on a **brown leather backing** that shows only at the neck opening and the hem; **short sleeves of scales** to above the elbow; a split at the front of the skirt; a **broad brown leather belt** with an iron buckle. Iron grey with a warm, oiled sheen, the pale tops catching the light from the upper left; **one row near the hem of bronze scales**, replacements. Quality. It must not look like chainmail (no rings, no fine checker), a dragon's hide or plate.

<!-- paint: art_source/gemini/gear_layers/scale_coat_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/scale_coat_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Scale coat, women -->

> [the women sheet above]
>
> The thing to add: **the scale coat**. A scale coat: a coat from the shoulders to the middle of the thighs, **covered all over, chest, belly, back, skirt and sleeves, in overlapping iron scales like a fish's or a roof's shingles**, every scale pointing down. At this size draw the scales as **clear stepped rows of small rounded tiles**: each row a band two pixels high, each scale in it two or three pixels wide with a **pale curved top edge and a dark pointed bottom tip**, the tips of one row overlapping the tops of the row below, the rows **offset by half a scale like brickwork**, so the whole coat reads as horizontal scalloped stripes from across the field. Never a checkerboard of single grey and dark pixels: that is mail, and this is not mail. The scales are sewn on a **brown leather backing** that shows only at the neck opening and the hem; **short sleeves of scales** to above the elbow; a split at the front of the skirt; a **broad brown leather belt** with an iron buckle. Iron grey with a warm, oiled sheen, the pale tops catching the light from the upper left; **one row near the hem of bronze scales**, replacements. Quality. It must not look like chainmail (no rings, no fine checker), a dragon's hide or plate.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 5. Chainmail (`chainmail`, chest, professional)

Cut for: dwarf_female, dwarf_male, elf_male, goblin_female, goblin_male, winged_female, winged_male (as `top-chainmail`).

<!-- paint: art_source/gemini/gear_layers/chainmail_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Chainmail, men -->

> [the men sheet above]
>
> The thing to add: **the chainmail**. Chainmail, the hauberk of a sellsword who has worn it for years: a shirt of riveted iron rings from the shoulders to the middle of the thighs, split up the front of the skirt for striding, its **short sleeves ending just above the elbows**, the round neck close (no hood of mail). At this size the rings are a fine even texture of single pixels, dull steel grey on darker iron, never a smooth sheet, a cool blue-grey sheen on the shoulders and chest, darker where it bags at the waist. A plain **dark brown leather belt** with a square iron buckle; the hem and sleeve ends edged with **a row of brass rings, dulled and faintly green**; at the left hip a few rings broken and rust-brown. Professional. It must not look like scale, plate, a knitted jumper or shining silver.

<!-- paint: art_source/gemini/gear_layers/chainmail_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/chainmail_men.png | prefix: Create an image, 16:9. | note: Chainmail, women -->

> [the women sheet above]
>
> The thing to add: **the chainmail**. Chainmail, the hauberk of a sellsword who has worn it for years: a shirt of riveted iron rings from the shoulders to the middle of the thighs, split up the front of the skirt for striding, its **short sleeves ending just above the elbows**, the round neck close (no hood of mail). At this size the rings are a fine even texture of single pixels, dull steel grey on darker iron, never a smooth sheet, a cool blue-grey sheen on the shoulders and chest, darker where it bags at the waist. A plain **dark brown leather belt** with a square iron buckle; the hem and sleeve ends edged with **a row of brass rings, dulled and faintly green**; at the left hip a few rings broken and rust-brown. Professional. It must not look like scale, plate, a knitted jumper or shining silver.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 6. Boiled leather jack (`boiled_jack`, chest, professional)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-boiled-jack`).

<!-- paint: art_source/gemini/gear_layers/boiled_jack_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Boiled leather jack, men -->

> [the men sheet above]
>
> The thing to add: **the boiled leather jack**. A boiled leather jack: a **close-fitting coat of leather boiled hard**, from the neck to the hips, in **broad horizontal bands** across the chest and belly, each band's lower edge overlapping the next like a lobster's tail, the leather a deep **oxblood brown** with a dull varnished shine and paler worn edges; a **high stiff collar** around the neck; **shoulder cops of the same hard leather**, cupped and rounded, over sleeves of soft brown leather to the wrist. Brass rivets, one pixel each, hold the bands at the sides. Professional: a soldier's pride. It must not look like a soft leather jacket, plate armour or a corset.

<!-- paint: art_source/gemini/gear_layers/boiled_jack_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/boiled_jack_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Boiled leather jack, women -->

> [the women sheet above]
>
> The thing to add: **the boiled leather jack**. A boiled leather jack: a **close-fitting coat of leather boiled hard**, from the neck to the hips, in **broad horizontal bands** across the chest and belly, each band's lower edge overlapping the next like a lobster's tail, the leather a deep **oxblood brown** with a dull varnished shine and paler worn edges; a **high stiff collar** around the neck; **shoulder cops of the same hard leather**, cupped and rounded, over sleeves of soft brown leather to the wrist. Brass rivets, one pixel each, hold the bands at the sides. Professional: a soldier's pride. It must not look like a soft leather jacket, plate armour or a corset.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 7. Coat of plates (`coat_of_plates`, chest, quality)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-coat-of-plates`).

<!-- paint: art_source/gemini/gear_layers/coat_of_plates_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Coat of plates, men -->

> [the men sheet above]
>
> The thing to add: **the coat of plates**. A coat of plates: a **sleeveless coat of heavy canvas, dyed dark blue**, from the shoulders to the hips, with **iron plates riveted inside it** so their rows show as rows of **round iron rivet heads** across the chest and belly; a short skirt of the same canvas over the hips, split at the front; under it, **mail sleeves** to the elbow. The blue faded and stained grey-black in patches, the rivets bright points; a **red cord** lacing at the left side. Quality: sturdy and plain. It must not look like a velvet brigandine (no rich cloth, no gilt), a waistcoat or plate armour.

<!-- paint: art_source/gemini/gear_layers/coat_of_plates_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/coat_of_plates_men.png; art_source/gemini/gear_layers/full_plate_women.png | prefix: Create an image, 16:9. | note: Coat of plates, women -->

> [the women sheet above]
>
> The thing to add: **the coat of plates**. A coat of plates: a **sleeveless coat of heavy canvas, dyed dark blue**, from the shoulders to the hips, with **iron plates riveted inside it** so their rows show as rows of **round iron rivet heads** across the chest and belly; a short skirt of the same canvas over the hips, split at the front; under it, **mail sleeves** to the elbow. The blue faded and stained grey-black in patches, the rivets bright points; a **red cord** lacing at the left side. Quality: sturdy and plain. It must not look like a velvet brigandine (no rich cloth, no gilt), a waistcoat or plate armour.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 8. Old breastplate (`old_breastplate`, chest, common)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-old-breastplate`).

<!-- paint: art_source/gemini/gear_layers/old_breastplate_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Old breastplate, men -->

> [the men sheet above]
>
> The thing to add: **the old breastplate**. An old breastplate: a **single dented iron breastplate**, rounded over the chest and belly, from the base of the neck to the waist, **held on by cracked leather straps** over the shoulders and around the back, over a **faded grey-green gambeson** that shows at the shoulders, the arms to the elbow and below the plate to the middle of the thighs. The iron is dark and dull, **pitted with rust**, a **deep dent on the right side of the chest** and a lighter scratch across it; a rolled rim at the neck. Common: a generation old, heavy for what it covers. It must not look like polished plate or a full suit.

<!-- paint: art_source/gemini/gear_layers/old_breastplate_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/old_breastplate_men.png; art_source/gemini/gear_layers/full_plate_women.png | prefix: Create an image, 16:9. | note: Old breastplate, women -->

> [the women sheet above]
>
> The thing to add: **the old breastplate**. An old breastplate: a **single dented iron breastplate**, rounded over the chest and belly, from the base of the neck to the waist, **held on by cracked leather straps** over the shoulders and around the back, over a **faded grey-green gambeson** that shows at the shoulders, the arms to the elbow and below the plate to the middle of the thighs. The iron is dark and dull, **pitted with rust**, a **deep dent on the right side of the chest** and a lighter scratch across it; a rolled rim at the neck. Common: a generation old, heavy for what it covers. It must not look like polished plate or a full suit.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.
>
> On the last try the breastplate was a straight box from the armpits to the belt, and too wide on the winged woman. Here its iron is **beaten round to her**: it curves out over the bust, then draws in to a waist clearly narrower than her chest, and the gambeson's skirt flares again over the hips.

### 9. Plate cuirass (`plate_armor`, chest, professional)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, orc_female, orc_male, winged_female, winged_male (as `top-plate-armor`).

<!-- paint: art_source/gemini/gear_layers/plate_armor_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Plate cuirass, men -->

> [the men sheet above]
>
> The thing to add: **the plate cuirass**. A plate cuirass: a **breastplate and backplate of bright steel**, the breast with a sharp **centre ridge** running down from the neck, flaring at the waist into **two short lames** over the belly, and **rounded pauldrons** over each shoulder; under it, a **mail shirt** shows at the arms to the elbow and as a short mail skirt to the upper thigh. The steel a cool silver with a crisp white highlight down the ridge and on the pauldrons, darker steel in the hollows; leather straps and small brass buckles at the sides. Professional. It must not look like the knight's full plate (no arm or leg plate here), a breastplate of iron rusted dark or fantasy armour with spikes.

<!-- paint: art_source/gemini/gear_layers/plate_armor_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/plate_armor_men.png; art_source/gemini/gear_layers/full_plate_women.png | prefix: Create an image, 16:9. | note: Plate cuirass, women -->

> [the women sheet above]
>
> The thing to add: **the plate cuirass**. A plate cuirass: a **breastplate and backplate of bright steel**, the breast with a sharp **centre ridge** running down from the neck, flaring at the waist into **two short lames** over the belly, and **rounded pauldrons** over each shoulder; under it, a **mail shirt** shows at the arms to the elbow and as a short mail skirt to the upper thigh. The steel a cool silver with a crisp white highlight down the ridge and on the pauldrons, darker steel in the hollows; leather straps and small brass buckles at the sides. Professional. It must not look like the knight's full plate (no arm or leg plate here), a breastplate of iron rusted dark or fantasy armour with spikes.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.
>
> On the last try the round shoulder plates were as big as the men's and the orc woman's stood up beside her cheeks. Here each pauldron is a **small smooth cap, no bigger than her own shoulder**, its top level with the base of her neck, and the breastplate rises over the bust and draws in at the waist above its two lames.

### 10. Riveted mail (`riveted_mail`, chest, masterwork)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-riveted-mail`).

<!-- paint: art_source/gemini/gear_layers/riveted_mail_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Riveted mail, men -->

> [the men sheet above]
>
> The thing to add: **the riveted mail**. Riveted mail, a master's: a **long hauberk of fine riveted rings** from the shoulders to the knees, **long sleeves to the wrists**, a **standing mail collar** around the neck and a skirt split front and back for riding. The rings finer than the chainmail's, a bright, even **silver-grey**, almost glittering, darker in the folds; the hem, the sleeve ends and the collar edged with a **band of solid brass links**; a **sword belt of black leather** with a polished steel buckle; a tiny **maker's mark, a brass ring with a stamped star**, at the centre of the chest. Masterwork. It must not look like the plain chainmail (longer, brighter, full sleeves), a silver robe or scale.

<!-- paint: art_source/gemini/gear_layers/riveted_mail_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/riveted_mail_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Riveted mail, women -->

> [the women sheet above]
>
> The thing to add: **the riveted mail**. Riveted mail, a master's: a **long hauberk of fine riveted rings** from the shoulders to the knees, **long sleeves to the wrists**, a **standing mail collar** around the neck and a skirt split front and back for riding. The rings finer than the chainmail's, a bright, even **silver-grey**, almost glittering, darker in the folds; the hem, the sleeve ends and the collar edged with a **band of solid brass links**; a **sword belt of black leather** with a polished steel buckle; a tiny **maker's mark, a brass ring with a stamped star**, at the centre of the chest. Masterwork. It must not look like the plain chainmail (longer, brighter, full sleeves), a silver robe or scale.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 11. Duellist's brigandine (`duellists_brigandine`, chest, masterwork)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-duellists-brigandine`).

<!-- paint: art_source/gemini/gear_layers/duellists_brigandine_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Duellist's brigandine, men -->

> [the men sheet above]
>
> The thing to add: **the duellist's brigandine**. A duellist's brigandine: a **close-cut coat of deep wine-red velvet**, from the neck to the hips, fitted to the waist like a fencer's doublet, **small steel plates riveted inside it** so it is studded all over with **rows of gilt rivet heads**, bright single pixels in diagonal lines; a **high collar**, slashed **sleeves of black velvet** to the wrist with red showing in the slashes; a **narrow black sword belt** at the waist. The velvet rich, with a soft sheen on the chest; one **gilt lion's-head clasp** at the throat, the maker's mark. Masterwork: light, proud and costly. It must not look like the coat of plates (no faded canvas), a jester's suit or a nobleman's gown.

<!-- paint: art_source/gemini/gear_layers/duellists_brigandine_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/duellists_brigandine_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Duellist's brigandine, women -->

> [the women sheet above]
>
> The thing to add: **the duellist's brigandine**. A duellist's brigandine: a **close-cut coat of deep wine-red velvet**, from the neck to the hips, fitted to the waist like a fencer's doublet, **small steel plates riveted inside it** so it is studded all over with **rows of gilt rivet heads**, bright single pixels in diagonal lines; a **high collar**, slashed **sleeves of black velvet** to the wrist with red showing in the slashes; a **narrow black sword belt** at the waist. The velvet rich, with a soft sheen on the chest; one **gilt lion's-head clasp** at the throat, the maker's mark. Masterwork: light, proud and costly. It must not look like the coat of plates (no faded canvas), a jester's suit or a nobleman's gown.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.
>
> On the last try the sleeves were as thick as a man's and the orc woman wore a man's coat, twice her width. Here the coat is **the closest-fitting of them all**, a fencer's doublet cut to her: slim sleeves no thicker than her own arms, a narrow waist under the sword belt, a short skirt over the hips; its collar is low and leaves her neck and head free.

### 12. Knight's plate (`full_plate`, chest, masterwork)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-full-plate`).

<!-- paint: art_source/gemini/gear_layers/full_plate_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Knight's plate, men -->

> [the men sheet above]
>
> The thing to add: **the knight's plate**. Knight's plate: **a whole harness of bright steel from the neck to the hips and down the arms**: a breastplate with a strong centre ridge, a fauld of **four overlapping lames** over the belly and hips, big **rounded pauldrons** layered over the shoulders, **rerebraces, couters with fan-shaped wings at the elbows, and vambraces** down each arm to the wrist, a **steel gorget** around the neck. Mirror-bright silver, the light from the upper left in white streaks on every curve, dark blue-grey reflections in the hollows; **brass edging along every plate's rim** and a **maker's mark punched on the breast, a small crowned hammer**. Masterwork. It must not look like fantasy armour (no spikes, no skulls, no glowing lines), the plate cuirass (this has the arms) or a robot.

<!-- paint: art_source/gemini/gear_layers/full_plate_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/full_plate_men.png | prefix: Create an image, 16:9. | note: Knight's plate, women -->

> [the women sheet above]
>
> The thing to add: **the knight's plate**. Knight's plate: **a whole harness of bright steel from the neck to the hips and down the arms**: a breastplate with a strong centre ridge, a fauld of **four overlapping lames** over the belly and hips, big **rounded pauldrons** layered over the shoulders, **rerebraces, couters with fan-shaped wings at the elbows, and vambraces** down each arm to the wrist, a **steel gorget** around the neck. Mirror-bright silver, the light from the upper left in white streaks on every curve, dark blue-grey reflections in the hollows; **brass edging along every plate's rim** and a **maker's mark punched on the breast, a small crowned hammer**. Masterwork. It must not look like fantasy armour (no spikes, no skulls, no glowing lines), the plate cuirass (this has the arms) or a robot.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 13. The Gilded Hauberk (`gilded_hauberk`, chest, named)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `top-gilded-hauberk`).

<!-- paint: art_source/gemini/gear_layers/gilded_hauberk_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: The Gilded Hauberk, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the Gilded Hauberk**. The Gilded Hauberk, a prince's wedding mail worn to war: a **long hauberk of rings each dipped in gold**, from the shoulders to the knees, long sleeves to the wrist, a standing collar. The whole of it a **warm, deep gold**, not yellow paint: each ring a tiny bright point, shading to old bronze-brown in the folds, with **a few rings knocked bare to grey steel at the left shoulder and across the belly** where blows landed; a **sash of faded wedding-white silk** knotted at the waist, its ends hanging on the left hip, frayed and stained. Named: the one thing on a battlefield you would look at twice. It must not look like plate, a golden robe or a costume: real mail, gilded and fought in.

<!-- paint: art_source/gemini/gear_layers/gilded_hauberk_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/gilded_hauberk_men_dead.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: The Gilded Hauberk, women -->

> [the women sheet above]
>
> The thing to add: **the Gilded Hauberk**. The Gilded Hauberk, a prince's wedding mail worn to war: a **long hauberk of rings each dipped in gold**, from the shoulders to the knees, long sleeves to the wrist, a standing collar. The whole of it a **warm, deep gold**, not yellow paint: each ring a tiny bright point, shading to old bronze-brown in the folds, with **a few rings knocked bare to grey steel at the left shoulder and across the belly** where blows landed; a **sash of faded wedding-white silk** knotted at the waist, its ends hanging on the left hip, frayed and stained. Named: the one thing on a battlefield you would look at twice. It must not look like plate, a golden robe or a costume: real mail, gilded and fought in.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 14. The Red Jack (`the_red_jack`, chest, named)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-the-red-jack`).

<!-- paint: art_source/gemini/gear_layers/the_red_jack_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: The Red Jack, men -->

> [the men sheet above]
>
> The thing to add: **the Red Jack**. The Red Jack, worn by the captain of the Red Company through forty fights and never cut through: a **jack of boiled leather dyed a deep madder red**, from the neck to the middle of the thighs, in **broad overlapping bands** like the boiled jack's but heavier, with **shoulder cops** and sleeves of the same red leather to the wrist; the red **darkened almost to black at the seams and edges**, the bands crossed by **pale old scratches that never went through**. A **black leather baldric** crosses from the right shoulder to the left hip; on the chest a **small brass badge of a red company's emblem, a plain shield**. Named. It must not look like the plain boiled jack recoloured: deeper, heavier, the scratches and the baldric are its own.

<!-- paint: art_source/gemini/gear_layers/the_red_jack_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/the_red_jack_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: The Red Jack, women -->

> [the women sheet above]
>
> The thing to add: **the Red Jack**. The Red Jack, worn by the captain of the Red Company through forty fights and never cut through: a **jack of boiled leather dyed a deep madder red**, from the neck to the middle of the thighs, in **broad overlapping bands** like the boiled jack's but heavier, with **shoulder cops** and sleeves of the same red leather to the wrist; the red **darkened almost to black at the seams and edges**, the bands crossed by **pale old scratches that never went through**. A **black leather baldric** crosses from the right shoulder to the left hip; on the chest a **small brass badge of a red company's emblem, a plain shield**. Named. It must not look like the plain boiled jack recoloured: deeper, heavier, the scratches and the baldric are its own.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 15. The Iron Saint (`the_iron_saint`, chest, named)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-the-iron-saint`).

<!-- paint: art_source/gemini/gear_layers/the_iron_saint_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: The Iron Saint, men -->

> [the men sheet above]
>
> The thing to add: **the Iron Saint**. The Iron Saint, plate made for a statue of a warrior saint: a **massive harness of dark iron from the neck to the hips and down the arms**, broader and heavier than a knight's, its breastplate **shaped like the saint's own robed chest, with folds of a stone robe hammered into the iron**, a **round halo-like gorget** standing up behind the neck, huge layered pauldrons, and a **mason's chisel-marks** left all over its surface. Dark iron grey, almost the colour of weathered stone, with **old gilding left in the hollows of the robe folds**; a **smith's leather apron strap** still crossing the waist. Named. It must not look like the knight's plate (no mirror shine), a statue (it is worn, with arms that move) or holy armour that glows.

<!-- paint: art_source/gemini/gear_layers/the_iron_saint_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/the_iron_saint_men.png; art_source/gemini/gear_layers/full_plate_women.png | prefix: Create an image, 16:9. | note: The Iron Saint, women -->

> [the women sheet above]
>
> The thing to add: **the Iron Saint**. The Iron Saint, plate made for a statue of a warrior saint: a **massive harness of dark iron from the neck to the hips and down the arms**, broader and heavier than a knight's, its breastplate **shaped like the saint's own robed chest, with folds of a stone robe hammered into the iron**, a **round halo-like gorget** standing up behind the neck, huge layered pauldrons, and a **mason's chisel-marks** left all over its surface. Dark iron grey, almost the colour of weathered stone, with **old gilding left in the hollows of the robe folds**; a **smith's leather apron strap** still crossing the waist. Named. It must not look like the knight's plate (no mirror shine), a statue (it is worn, with arms that move) or holy armour that glows.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.
>
> On the last try the shoulder plates bulged past her on both sides and the harness hid her waist. Here it is **massive by its thick dark iron and its deep-cut robe folds, not by its width**: the pauldrons are layered but small and close to her shoulders, the folds of the robe run in toward a clear waist and out again, the edges clean and whole.

### 16. Hood (`hood`, head, basic)

Cut for: draugr_male, orc_female, orc_male, skeleton (as `head-hood`).

<!-- paint: art_source/gemini/gear_layers/hood_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Hood, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the hood**. A hood: a **plain cowl of coarse grey-brown wool** over the whole head, open at the face, the point falling back behind the head, with a **short cape over the shoulders** to the top of the chest, its edge ragged. Undyed, darker inside the face opening, a **knotted cord** at the throat. Common: a herder's hood. It must not look like a monk's deep cowl hiding the face, a wizard's hat, a cloak or a mail coif.

<!-- paint: art_source/gemini/gear_layers/hood_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/hood_men_dead.png | prefix: Create an image, 16:9. | note: Hood, women -->

> [the women sheet above]
>
> The thing to add: **the hood**. A hood: a **plain cowl of coarse grey-brown wool** over the whole head, open at the face, the point falling back behind the head, with a **short cape over the shoulders** to the top of the chest, its edge ragged. Undyed, darker inside the face opening, a **knotted cord** at the throat. Common: a herder's hood. It must not look like a monk's deep cowl hiding the face, a wizard's hat, a cloak or a mail coif.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 17. Iron helmet (`helmet`, head, common)

Cut for: dwarf_female, dwarf_male, elf_male, winged_female, winged_male (as `head-helmet`).

<!-- paint: art_source/gemini/gear_layers/helmet_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Iron helmet, men -->

> [the men sheet above]
>
> The thing to add: **the iron helmet**. The iron helmet, a soldier's plain cap: a **rounded skull of dark, smoky iron** raised from one plate, sitting snug on the head down to just above the brows and to the nape, with a **low ridge over the crown from brow to nape** and a **straight iron nasal bar** down over the bridge of the nose; a riveted band around the rim, its rivets single bright pixels; a pale highlight on the dome, the iron near black at the rim; **a dent above the left brow, rimmed with a bright scratch**. The ears show below the rim. Common. It must not look like a bucket, a pot, a horned helmet or a closed helm.

<!-- paint: art_source/gemini/gear_layers/helmet_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/helmet_men.png | prefix: Create an image, 16:9. | note: Iron helmet, women -->

> [the women sheet above]
>
> The thing to add: **the iron helmet**. The iron helmet, a soldier's plain cap: a **rounded skull of dark, smoky iron** raised from one plate, sitting snug on the head down to just above the brows and to the nape, with a **low ridge over the crown from brow to nape** and a **straight iron nasal bar** down over the bridge of the nose; a riveted band around the rim, its rivets single bright pixels; a pale highlight on the dome, the iron near black at the rim; **a dent above the left brow, rimmed with a bright scratch**. The ears show below the rim. Common. It must not look like a bucket, a pot, a horned helmet or a closed helm.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 18. Kettle hat (`kettle_hat`, head, quality)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, winged_female, winged_male (as `head-kettle-hat`).

<!-- paint: art_source/gemini/gear_layers/kettle_hat_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Kettle hat, men -->

> [the men sheet above]
>
> The thing to add: **the kettle hat**. A kettle hat: a **rounded steel skull with a wide, flat brim all around**, like an upturned bowl on a plate, the brim sloping slightly down and **casting a band of shadow across the eyes**; under it, a **padded arming cap of brown cloth** shows at the ears and nape; a **leather chin strap** under the jaw. Grey steel, cleanly hammered, a light ring along the brim's top edge, **a riveted seam across the crown front to back**. Quality. It must not look like a cowboy hat, a straw hat, a soup bowl or the barbute.

<!-- paint: art_source/gemini/gear_layers/kettle_hat_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/kettle_hat_men.png | prefix: Create an image, 16:9. | note: Kettle hat, women -->

> [the women sheet above]
>
> The thing to add: **the kettle hat**. A kettle hat: a **rounded steel skull with a wide, flat brim all around**, like an upturned bowl on a plate, the brim sloping slightly down and **casting a band of shadow across the eyes**; under it, a **padded arming cap of brown cloth** shows at the ears and nape; a **leather chin strap** under the jaw. Grey steel, cleanly hammered, a light ring along the brim's top edge, **a riveted seam across the crown front to back**. Quality. It must not look like a cowboy hat, a straw hat, a soup bowl or the barbute.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 19. Spangenhelm (`spangenhelm`, head, common)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `head-spangenhelm`).

<!-- paint: art_source/gemini/gear_layers/spangenhelm_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Spangenhelm, men -->

> [the men sheet above]
>
> The thing to add: **the spangenhelm**. A spangenhelm, an old helm of the north: a **conical helm built of four iron bands** riveted to a brow band, the plates between them darker, its point a little forward; a **broad nasal** down the nose, and **a curtain of mail hanging from the rim over the whole face below the eyes and around the neck to the shoulders**, so only the eyes show in a dark slit. Dull iron, the bands brighter than the plates, **one band's rivets replaced with copper**; the mail curtain a fine grey texture. Common. It must not look like a viking horned helm, a bucket or a modern helmet.

<!-- paint: art_source/gemini/gear_layers/spangenhelm_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/spangenhelm_men.png | prefix: Create an image, 16:9. | note: Spangenhelm, women -->

> [the women sheet above]
>
> The thing to add: **the spangenhelm**. A spangenhelm, an old helm of the north: a **conical helm built of four iron bands** riveted to a brow band, the plates between them darker, its point a little forward; a **broad nasal** down the nose, and **a curtain of mail hanging from the rim over the whole face below the eyes and around the neck to the shoulders**, so only the eyes show in a dark slit. Dull iron, the bands brighter than the plates, **one band's rivets replaced with copper**; the mail curtain a fine grey texture. Common. It must not look like a viking horned helm, a bucket or a modern helmet.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 20. Closed helmet (`closed_helmet`, head, quality)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, orc_female, orc_male, winged_female, winged_male (as `head-closed-helmet`).

<!-- paint: art_source/gemini/gear_layers/closed_helmet_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Closed helmet, men -->

> [the men sheet above]
>
> The thing to add: **the closed helmet**. A closed helmet: a **round steel helm that covers the whole head**, with a **pointed visor hinged at the temples** pulled down over the face, pierced with **a narrow eye-slit and a few breathing holes**; a **mail collar** below it over the neck to the shoulders. Grey steel, the visor's snout catching the light from the upper left, darker steel in the slit; a **single brass rivet at each hinge**. Quality: a footman's good helm. It must not look like a knight's flat-topped great helm, a fishbowl or a space helmet.

<!-- paint: art_source/gemini/gear_layers/closed_helmet_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/closed_helmet_men.png | prefix: Create an image, 16:9. | note: Closed helmet, women -->

> [the women sheet above]
>
> The thing to add: **the closed helmet**. A closed helmet: a **round steel helm that covers the whole head**, with a **pointed visor hinged at the temples** pulled down over the face, pierced with **a narrow eye-slit and a few breathing holes**; a **mail collar** below it over the neck to the shoulders. Grey steel, the visor's snout catching the light from the upper left, darker steel in the slit; a **single brass rivet at each hinge**. Quality: a footman's good helm. It must not look like a knight's flat-topped great helm, a fishbowl or a space helmet.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 21. Sallet (`sallet`, head, professional)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, winged_female, winged_male (as `head-sallet`).

<!-- paint: art_source/gemini/gear_layers/sallet_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Sallet, men -->

> [the men sheet above]
>
> The thing to add: **the sallet**. A sallet: a **smooth steel helm, rounded over the crown and sweeping back into a long pointed tail** that covers the back of the neck, open at the face from the brows down, with a **short visor brow** over the eyes; a **leather chin strap**. The steel bright and clean, **one long white highlight along the whole curve** from brow to tail tip, the inside of the brim dark; a **small brass rose rivet** at each side. Professional. It must not look like a German army helmet, a bicycle helmet or the kettle hat (no round brim).

<!-- paint: art_source/gemini/gear_layers/sallet_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/sallet_men.png | prefix: Create an image, 16:9. | note: Sallet, women -->

> [the women sheet above]
>
> The thing to add: **the sallet**. A sallet: a **smooth steel helm, rounded over the crown and sweeping back into a long pointed tail** that covers the back of the neck, open at the face from the brows down, with a **short visor brow** over the eyes; a **leather chin strap**. The steel bright and clean, **one long white highlight along the whole curve** from brow to tail tip, the inside of the brim dark; a **small brass rose rivet** at each side. Professional. It must not look like a German army helmet, a bicycle helmet or the kettle hat (no round brim).
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 22. Bascinet (`bascinet`, head, professional)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `head-bascinet`).

<!-- paint: art_source/gemini/gear_layers/bascinet_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Bascinet, men -->

> [the men sheet above]
>
> The thing to add: **the bascinet**. A bascinet: a **tall pointed steel helm**, its crown rising to a **sharp point at the back**, with a **long beaked visor ("pig-faced")** pushed down over the face, pierced by **two eye-slits and rows of breathing holes** along the snout; a **mail collar (aventail)** hanging from the rim over the neck and shoulders. Bright grey steel, the snout's ridge catching a white highlight, the holes black dots; **brass edging around the visor's rim**. Professional. It must not look like a bird's head, a plague doctor's mask or the closed helmet (the beak is longer, the crown taller).

<!-- paint: art_source/gemini/gear_layers/bascinet_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/bascinet_men.png | prefix: Create an image, 16:9. | note: Bascinet, women -->

> [the women sheet above]
>
> The thing to add: **the bascinet**. A bascinet: a **tall pointed steel helm**, its crown rising to a **sharp point at the back**, with a **long beaked visor ("pig-faced")** pushed down over the face, pierced by **two eye-slits and rows of breathing holes** along the snout; a **mail collar (aventail)** hanging from the rim over the neck and shoulders. Bright grey steel, the snout's ridge catching a white highlight, the holes black dots; **brass edging around the visor's rim**. Professional. It must not look like a bird's head, a plague doctor's mask or the closed helmet (the beak is longer, the crown taller).
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 23. Barbute (`barbute`, head, masterwork)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, winged_female, winged_male (as `head-barbute`).

<!-- paint: art_source/gemini/gear_layers/barbute_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Barbute, men -->

> [the men sheet above]
>
> The thing to add: **the barbute**. A barbute, a master's battle helmet of the fifteenth century, raised from one sheet of steel: a rounded helmet that comes **down over the back and sides of the head to the jaw line**, with a **T-shaped opening** at the front (a level opening at eye height, a narrower upright one below its middle), the steel smooth and unbroken; a **low ridge** over the crown. Mirror-bright silver, a crisp white light on the crown and the sides, the T opening a sharp dark shape; **a maker's mark, a tiny stamped crowned letter, above the opening**. Masterwork. It must not look like the closed helmet (no hinged visor) or an ancient Greek helmet with a crest.

<!-- paint: art_source/gemini/gear_layers/barbute_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/barbute_men.png | prefix: Create an image, 16:9. | note: Barbute, women -->

> [the women sheet above]
>
> The thing to add: **the barbute**. A barbute, a master's battle helmet of the fifteenth century, raised from one sheet of steel: a rounded helmet that comes **down over the back and sides of the head to the jaw line**, with a **T-shaped opening** at the front (a level opening at eye height, a narrower upright one below its middle), the steel smooth and unbroken; a **low ridge** over the crown. Mirror-bright silver, a crisp white light on the crown and the sides, the T opening a sharp dark shape; **a maker's mark, a tiny stamped crowned letter, above the opening**. Masterwork. It must not look like the closed helmet (no hinged visor) or an ancient Greek helmet with a crest.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 24. Great helm (`great_helm`, head, masterwork)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `head-great-helm`).

<!-- paint: art_source/gemini/gear_layers/great_helm_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Great helm, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the great helm**. A great helm: a **flat-topped steel cylinder** that covers the whole head down to the shoulders, its front flat and **pierced by two long horizontal eye-slits** with a **cross-shaped reinforcement** riveted down the middle and over the brows, a **field of small breathing holes** on the right cheek. Polished steel, the flat top with a bright rim, the slits black, **brass rivets** around its brow band and a **thin band of brass** at the base. Masterwork: a knight's helm. It must not look like a bucket with holes, a robot's head or the bascinet (no beak, no point).

<!-- paint: art_source/gemini/gear_layers/great_helm_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/great_helm_men_dead.png | prefix: Create an image, 16:9. | note: Great helm, women -->

> [the women sheet above]
>
> The thing to add: **the great helm**. A great helm: a **flat-topped steel cylinder** that covers the whole head down to the shoulders, its front flat and **pierced by two long horizontal eye-slits** with a **cross-shaped reinforcement** riveted down the middle and over the brows, a **field of small breathing holes** on the right cheek. Polished steel, the flat top with a bright rim, the slits black, **brass rivets** around its brow band and a **thin band of brass** at the base. Masterwork: a knight's helm. It must not look like a bucket with holes, a robot's head or the bascinet (no beak, no point).
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 25. The Bellman's Kettle (`the_bellmans_kettle`, head, named)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, winged_female, winged_male (as `head-the-bellmans-kettle`).

<!-- paint: art_source/gemini/gear_layers/the_bellmans_kettle_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: The Bellman's Kettle, men -->

> [the men sheet above]
>
> The thing to add: **the Bellman's Kettle**. The Bellman's Kettle, the kettle hat of a town's bellman who held the tower stair alone: a **kettle hat with a wide sloping brim**, older and heavier than the plain one, its steel **darkened to a smoky bronze-brown**, with **seven arrow marks**: three **broken arrowheads still lodged in the brim and crown**, sticking out at angles, and four **bright scars** where others glanced off. A **small bronze bell** hangs from a cord at the left side of the brim, and a **red cloth band**, faded to pink, winds around the crown. Named. It must not look like the plain kettle hat, a sombrero or a cartoon with arrows: a real, battered helm.

<!-- paint: art_source/gemini/gear_layers/the_bellmans_kettle_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/the_bellmans_kettle_men.png | prefix: Create an image, 16:9. | note: The Bellman's Kettle, women -->

> [the women sheet above]
>
> The thing to add: **the Bellman's Kettle**. The Bellman's Kettle, the kettle hat of a town's bellman who held the tower stair alone: a **kettle hat with a wide sloping brim**, older and heavier than the plain one, its steel **darkened to a smoky bronze-brown**, with **seven arrow marks**: three **broken arrowheads still lodged in the brim and crown**, sticking out at angles, and four **bright scars** where others glanced off. A **small bronze bell** hangs from a cord at the left side of the brim, and a **red cloth band**, faded to pink, winds around the crown. Named. It must not look like the plain kettle hat, a sombrero or a cartoon with arrows: a real, battered helm.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 26. The Houndskull (`the_houndskull`, head, named)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `head-the-houndskull`).

<!-- paint: art_source/gemini/gear_layers/the_houndskull_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: The Houndskull, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the Houndskull**. The Houndskull, the helm a knight wore eleven years hunting his brother's killer: a **bascinet with a very long snouted visor shaped like a hound's muzzle**, the snout's ridge running forward and down, **two narrow eye-slits like a dog's eyes** set close and slanted, rows of breathing holes along the jaw-line like a dog's lips, and **two small pointed ear-like flanges** at the top of the crown. **Blackened steel** with the edges worn back to bright silver, a **long scar across the snout**; a **mail aventail** to the shoulders. Named. It must not look like a wolf's head with fur, a cartoon dog or the plain bascinet: a grim steel visor in the shape of a hound.

<!-- paint: art_source/gemini/gear_layers/the_houndskull_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/the_houndskull_men_dead.png | prefix: Create an image, 16:9. | note: The Houndskull, women -->

> [the women sheet above]
>
> The thing to add: **the Houndskull**. The Houndskull, the helm a knight wore eleven years hunting his brother's killer: a **bascinet with a very long snouted visor shaped like a hound's muzzle**, the snout's ridge running forward and down, **two narrow eye-slits like a dog's eyes** set close and slanted, rows of breathing holes along the jaw-line like a dog's lips, and **two small pointed ear-like flanges** at the top of the crown. **Blackened steel** with the edges worn back to bright silver, a **long scar across the snout**; a **mail aventail** to the shoulders. Named. It must not look like a wolf's head with fur, a cartoon dog or the plain bascinet: a grim steel visor in the shape of a hound.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 27. Leather leggings (`leather_leggings`, legs, common)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `bottoms-leather-leggings`).

<!-- paint: art_source/gemini/gear_layers/leather_leggings_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Leather leggings, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the leather leggings**. Leather leggings: **close-fitting leggings of soft dark-brown leather** from the waist to the ankles, over the whole of both legs, with **stitched seams down the outside of each leg**, the leather creased behind the knees and **paler and scuffed on the knees and thighs**; a plain leather belt with a small iron buckle at the waist. The feet stay mannequin. Common. It must not look like riding chaps, trousers of cloth or plate.

<!-- paint: art_source/gemini/gear_layers/leather_leggings_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/leather_leggings_men_dead.png | prefix: Create an image, 16:9. | note: Leather leggings, women -->

> [the women sheet above]
>
> The thing to add: **the leather leggings**. Leather leggings: **close-fitting leggings of soft dark-brown leather** from the waist to the ankles, over the whole of both legs, with **stitched seams down the outside of each leg**, the leather creased behind the knees and **paler and scuffed on the knees and thighs**; a plain leather belt with a small iron buckle at the waist. The feet stay mannequin. Common. It must not look like riding chaps, trousers of cloth or plate.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 28. Splinted leggings (`splinted_leggings`, legs, quality)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `bottoms-splinted-leggings`).

<!-- paint: art_source/gemini/gear_layers/splinted_leggings_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Splinted leggings, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the splinted leggings**. Splinted leggings: leather leggings, from the waist to the ankles, with **strips of iron riveted down the front of the shins and the outside of the thighs**, three or four narrow upright splints on each, their rivets bright pixels; **round iron knee cops** strapped over the knees. The leather a mid brown, the iron dull grey with **orange rust where the rivets bite**. The feet stay mannequin. Quality. It must not look like full plate legs or a ribcage.

<!-- paint: art_source/gemini/gear_layers/splinted_leggings_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/splinted_leggings_men_dead.png | prefix: Create an image, 16:9. | note: Splinted leggings, women -->

> [the women sheet above]
>
> The thing to add: **the splinted leggings**. Splinted leggings: leather leggings, from the waist to the ankles, with **strips of iron riveted down the front of the shins and the outside of the thighs**, three or four narrow upright splints on each, their rivets bright pixels; **round iron knee cops** strapped over the knees. The leather a mid brown, the iron dull grey with **orange rust where the rivets bite**. The feet stay mannequin. Quality. It must not look like full plate legs or a ribcage.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 29. Mail chausses (`mail_chausses`, legs, professional)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `bottoms-mail-chausses`).

<!-- paint: art_source/gemini/gear_layers/mail_chausses_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Mail chausses, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the mail chausses**. Mail chausses: **leggings of riveted mail** from the waist to the ankles, covering both legs, laced up the back, **tied to the belt with leather points**; a **padded quilted pair of cloth trousers** shows only at the waist; **round steel knee cops** over the knees. The mail a fine grey texture like the chainmail's, darker in the folds behind the knees; a **brass ring at each knee cop's strap**. The feet stay mannequin. Professional. It must not look like grey tights, knitted wool or plate.

<!-- paint: art_source/gemini/gear_layers/mail_chausses_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/mail_chausses_men_dead.png | prefix: Create an image, 16:9. | note: Mail chausses, women -->

> [the women sheet above]
>
> The thing to add: **the mail chausses**. Mail chausses: **leggings of riveted mail** from the waist to the ankles, covering both legs, laced up the back, **tied to the belt with leather points**; a **padded quilted pair of cloth trousers** shows only at the waist; **round steel knee cops** over the knees. The mail a fine grey texture like the chainmail's, darker in the folds behind the knees; a **brass ring at each knee cop's strap**. The feet stay mannequin. Professional. It must not look like grey tights, knitted wool or plate.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 30. Plate greaves (`plate_greaves`, legs, masterwork)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `bottoms-plate-greaves`).

<!-- paint: art_source/gemini/gear_layers/plate_greaves_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Plate greaves, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the plate greaves**. Plate greaves: **full steel leg harness** from the hips to the ankles: **cuisses** over the thighs, **articulated poleyns** with **fan-shaped side wings** at the knees, and **closed greaves** around the shins and calves, buckled at the side. Mirror-bright silver, white highlights down each shin, brass edging on every rim, **a small maker's mark at each knee**. The feet stay mannequin. Masterwork. It must not look like a robot's legs, boots up to the hips or fantasy armour with spikes.

<!-- paint: art_source/gemini/gear_layers/plate_greaves_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/plate_greaves_men_dead.png | prefix: Create an image, 16:9. | note: Plate greaves, women -->

> [the women sheet above]
>
> The thing to add: **the plate greaves**. Plate greaves: **full steel leg harness** from the hips to the ankles: **cuisses** over the thighs, **articulated poleyns** with **fan-shaped side wings** at the knees, and **closed greaves** around the shins and calves, buckled at the side. Mirror-bright silver, white highlights down each shin, brass edging on every rim, **a small maker's mark at each knee**. The feet stay mannequin. Masterwork. It must not look like a robot's legs, boots up to the hips or fantasy armour with spikes.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 31. The Marcher's Greaves (`the_marchers_greaves`, legs, named)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `bottoms-the-marchers-greaves`).

<!-- paint: art_source/gemini/gear_layers/the_marchers_greaves_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: The Marcher's Greaves, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the Marcher's Greaves**. The Marcher's Greaves, worn by a march-warden who walked the border wall every night for thirty years: **old steel leg harness** from the hips to the ankles (cuisses, poleyns, greaves), the steel **dark and patinated grey-brown**, scratched all over, the **knee plates worn thin and bright, almost through, from kneeling** at his men's graves; on each shin a **small engraved line of a wall with towers**, the warden's march; the straps replaced with **mismatched new leather**. The feet stay mannequin. Named. It must not look like the bright plate greaves recoloured: dark, old, the worn knees and the engraved wall are theirs.

<!-- paint: art_source/gemini/gear_layers/the_marchers_greaves_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/the_marchers_greaves_men_dead.png | prefix: Create an image, 16:9. | note: The Marcher's Greaves, women -->

> [the women sheet above]
>
> The thing to add: **the Marcher's Greaves**. The Marcher's Greaves, worn by a march-warden who walked the border wall every night for thirty years: **old steel leg harness** from the hips to the ankles (cuisses, poleyns, greaves), the steel **dark and patinated grey-brown**, scratched all over, the **knee plates worn thin and bright, almost through, from kneeling** at his men's graves; on each shin a **small engraved line of a wall with towers**, the warden's march; the straps replaced with **mismatched new leather**. The feet stay mannequin. Named. It must not look like the bright plate greaves recoloured: dark, old, the worn knees and the engraved wall are theirs.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 32. Hobnailed boots (`hobnailed_boots`, feet, common)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `shoes-hobnailed-boots`).

<!-- paint: art_source/gemini/gear_layers/hobnailed_boots_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Hobnailed boots, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the hobnailed boots**. Hobnailed boots: **heavy brown leather boots to mid-calf**, over the feet and lower legs, **laced up the front with rawhide**, their thick soles **studded with iron hobnails** that show as a row of grey dots along the sole's edge; the toes scuffed pale, **a patch stitched on the right boot's side**, mud dried grey on the soles. Common. It must not look like riding boots, modern combat boots or sabatons.

<!-- paint: art_source/gemini/gear_layers/hobnailed_boots_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/hobnailed_boots_men_dead.png | prefix: Create an image, 16:9. | note: Hobnailed boots, women -->

> [the women sheet above]
>
> The thing to add: **the hobnailed boots**. Hobnailed boots: **heavy brown leather boots to mid-calf**, over the feet and lower legs, **laced up the front with rawhide**, their thick soles **studded with iron hobnails** that show as a row of grey dots along the sole's edge; the toes scuffed pale, **a patch stitched on the right boot's side**, mud dried grey on the soles. Common. It must not look like riding boots, modern combat boots or sabatons.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 33. Iron-toed boots (`iron_toed_boots`, feet, quality)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `shoes-iron-toed-boots`).

<!-- paint: art_source/gemini/gear_layers/iron_toed_boots_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Iron-toed boots, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the iron-toed boots**. Iron-toed boots: **brown leather boots to mid-calf** with **an iron cap riveted over each toe** and **an iron plate at the heel**, laced up the front, hobnailed soles; the leather dark and well greased, the iron caps **dull grey with a bright worn tip**. Quality. It must not look like plate sabatons (only the toe and heel are iron), steel-capped work boots or the plain hobnailed boots.

<!-- paint: art_source/gemini/gear_layers/iron_toed_boots_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/iron_toed_boots_men_dead.png | prefix: Create an image, 16:9. | note: Iron-toed boots, women -->

> [the women sheet above]
>
> The thing to add: **the iron-toed boots**. Iron-toed boots: **brown leather boots to mid-calf** with **an iron cap riveted over each toe** and **an iron plate at the heel**, laced up the front, hobnailed soles; the leather dark and well greased, the iron caps **dull grey with a bright worn tip**. Quality. It must not look like plate sabatons (only the toe and heel are iron), steel-capped work boots or the plain hobnailed boots.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 34. Splinted boots (`splinted_boots`, feet, professional)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `shoes-splinted-boots`).

<!-- paint: art_source/gemini/gear_layers/splinted_boots_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Splinted boots, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the splinted boots**. Splinted boots: **tall boots of dark leather up to just below the knee**, with **iron splints riveted down the front of the shin** (four narrow upright strips) and **a riveted steel toe cap**, buckled at the side with **three small brass buckles**; thick soles. The leather nearly black, the iron bright grey. Professional. It must not look like knee-high fashion boots, greaves or cowboy boots.

<!-- paint: art_source/gemini/gear_layers/splinted_boots_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/splinted_boots_men_dead.png | prefix: Create an image, 16:9. | note: Splinted boots, women -->

> [the women sheet above]
>
> The thing to add: **the splinted boots**. Splinted boots: **tall boots of dark leather up to just below the knee**, with **iron splints riveted down the front of the shin** (four narrow upright strips) and **a riveted steel toe cap**, buckled at the side with **three small brass buckles**; thick soles. The leather nearly black, the iron bright grey. Professional. It must not look like knee-high fashion boots, greaves or cowboy boots.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 35. Sabatons (`sabatons`, feet, masterwork)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `shoes-sabatons`).

<!-- paint: art_source/gemini/gear_layers/sabatons_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Sabatons, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the sabatons**. Sabatons: **steel foot armour** over the whole foot, **articulated in overlapping lames** from the ankle to the toe, the toe a **rounded, slightly pointed cap**, with a **steel ankle cuff** joining the greave; the sole leather. Mirror-bright silver, each lame's edge a white line, **brass rivets** at the joints. Masterwork. It must not look like a robot's foot, a duck's pointed shoe or plain boots.

<!-- paint: art_source/gemini/gear_layers/sabatons_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/sabatons_men_dead.png | prefix: Create an image, 16:9. | note: Sabatons, women -->

> [the women sheet above]
>
> The thing to add: **the sabatons**. Sabatons: **steel foot armour** over the whole foot, **articulated in overlapping lames** from the ankle to the toe, the toe a **rounded, slightly pointed cap**, with a **steel ankle cuff** joining the greave; the sole leather. Mirror-bright silver, each lame's edge a white line, **brass rivets** at the joints. Masterwork. It must not look like a robot's foot, a duck's pointed shoe or plain boots.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 36. The Long Road (`the_long_road`, feet, named)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `shoes-the-long-road`).

<!-- paint: art_source/gemini/gear_layers/the_long_road_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: The Long Road, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the Long Road**. The Long Road, sabatons a smith gave a barefoot penitent and would take no pay for: **articulated steel sabatons** over the whole foot and ankle, **worn smooth and dulled to a soft pewter grey** by a pilgrimage's miles, the toe lames dented, and on each instep **a small engraved scallop shell**, the pilgrim's mark, still bright in its lines; a **knotted leather pilgrim's cord** tied around each ankle. Named. It must not look like the bright sabatons recoloured: old, softened, the shells and the cords are theirs.

<!-- paint: art_source/gemini/gear_layers/the_long_road_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/the_long_road_men_dead.png | prefix: Create an image, 16:9. | note: The Long Road, women -->

> [the women sheet above]
>
> The thing to add: **the Long Road**. The Long Road, sabatons a smith gave a barefoot penitent and would take no pay for: **articulated steel sabatons** over the whole foot and ankle, **worn smooth and dulled to a soft pewter grey** by a pilgrimage's miles, the toe lames dented, and on each instep **a small engraved scallop shell**, the pilgrim's mark, still bright in its lines; a **knotted leather pilgrim's cord** tied around each ankle. Named. It must not look like the bright sabatons recoloured: old, softened, the shells and the cords are theirs.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 37. Hide jerkin (`orc_hide_jerkin`, chest, common)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, human_female, human_male, winged_female, winged_male (as `top-orc-hide-jerkin`).

<!-- paint: art_source/gemini/gear_layers/orc_hide_jerkin_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Hide jerkin, men -->

> [the men sheet above]
>
> The thing to add: **the hide jerkin**. A hide jerkin, as the orcs make it: a **sleeveless jerkin of thick boar hide** from the shoulders to the hips, the **bristly hair left on** at the shoulders and back, **sewn with fat sinew in big crude stitches**, and **flat plates of bone** tied on over the chest and belly; a rope belt. Hide a dirty grey-brown, the bones a yellowed ivory, one **painted with a red hand print**. Common. It must not look like a fur coat, a neat leather cuirass or a skeleton's ribcage.

<!-- paint: art_source/gemini/gear_layers/orc_hide_jerkin_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/orc_hide_jerkin_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Hide jerkin, women -->

> [the women sheet above]
>
> The thing to add: **the hide jerkin**. A hide jerkin, as the orcs make it: a **sleeveless jerkin of thick boar hide** from the shoulders to the hips, the **bristly hair left on** at the shoulders and back, **sewn with fat sinew in big crude stitches**, and **flat plates of bone** tied on over the chest and belly; a rope belt. Hide a dirty grey-brown, the bones a yellowed ivory, one **painted with a red hand print**. Common. It must not look like a fur coat, a neat leather cuirass or a skeleton's ribcage.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 38. Scrap mail (`orc_scrap_mail`, chest, quality)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-orc-scrap-mail`).

<!-- paint: art_source/gemini/gear_layers/orc_scrap_mail_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Scrap mail, men -->

> [the men sheet above]
>
> The thing to add: **the scrap mail**. Scrap mail: a **shirt of rings, links and nails of every size**, from the shoulders to the thighs, hammered together anyhow, the rings **big and small, round and square, some chain links, some bent nails**, sleeves of uneven length (the left to the elbow, the right to the shoulder only); the hem ragged; **rust in orange patches**; a **broken chain** hanging from the left hip. Dark iron, uneven sheen. Quality for an orc. It must not look like neat chainmail or a pile of junk with no shape: a shirt, crude but whole.

<!-- paint: art_source/gemini/gear_layers/orc_scrap_mail_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/orc_scrap_mail_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Scrap mail, women -->

> [the women sheet above]
>
> The thing to add: **the scrap mail**. Scrap mail: a **shirt of rings, links and nails of every size**, from the shoulders to the thighs, hammered together anyhow, the rings **big and small, round and square, some chain links, some bent nails**, sleeves of uneven length (the left to the elbow, the right to the shoulder only); the hem ragged; **rust in orange patches**; a **broken chain** hanging from the left hip. Dark iron, uneven sheen. Quality for an orc. It must not look like neat chainmail or a pile of junk with no shape: a shirt, crude but whole.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 39. Pot-iron plates (`orc_pot_plates`, chest, professional)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-orc-pot-plates`).

<!-- paint: art_source/gemini/gear_layers/orc_pot_plates_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Pot-iron plates, men -->

> [the men sheet above]
>
> The thing to add: **the pot-iron plates**. Pot-iron plates: **iron plates hammered from a whole village's pots, riveted onto a hide coat** from the shoulders to the hips; the plates **round and curved like pot bottoms and sides**, overlapping unevenly, **a pot handle still riveted on the right shoulder**, a **blackened soot crust** on some and **copper-red** on one or two (a copper pot); the hide shows at the edges and the arms to the elbow. Heavy, crude. Professional for an orc. It must not look like neat plate, a turtle shell or a kitchen costume.

<!-- paint: art_source/gemini/gear_layers/orc_pot_plates_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/orc_pot_plates_men.png; art_source/gemini/gear_layers/full_plate_women.png | prefix: Create an image, 16:9. | note: Pot-iron plates, women -->

> [the women sheet above]
>
> The thing to add: **the pot-iron plates**. Pot-iron plates: **iron plates hammered from a whole village's pots, riveted onto a hide coat** from the shoulders to the hips; the plates **round and curved like pot bottoms and sides**, overlapping unevenly, **a pot handle still riveted on the right shoulder**, a **blackened soot crust** on some and **copper-red** on one or two (a copper pot); the hide shows at the edges and the arms to the elbow. Heavy, crude. Professional for an orc. It must not look like neat plate, a turtle shell or a kitchen costume.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.
>
> On the last try it was the orc man's armor on every woman, half again as wide as she is. Here the pots are **smaller and fewer**, beaten to her: one curved plate over the bust, small ones overlapping down a narrow waist, a little pot bottom for a cap on each shoulder, a short fringe of plates over the hips. As crude as the men's, and as close as mail.

### 40. Black warplate (`orc_black_warplate`, chest, masterwork)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-orc-black-warplate`).

<!-- paint: art_source/gemini/gear_layers/orc_black_warplate_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Black warplate, men -->

> [the men sheet above]
>
> The thing to add: **the black warplate**. Black warplate: **plates of blackened orc steel as thick as a thumb** from the neck to the hips and over the shoulders, **huge layered pauldrons each with three short iron spikes**, a breastplate hammered with **a rough snarling orc face**, the edges jagged rather than rolled; **chains** across the belly hold the plates. Black steel with a dull blue-grey sheen, the spikes and edges worn bright; **a red war-paint smear** across the chest. Masterwork for an orc: brutal, not elegant. It must not look like a knight's plate painted black or fantasy armour covered in spikes.

<!-- paint: art_source/gemini/gear_layers/orc_black_warplate_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/orc_black_warplate_men.png; art_source/gemini/gear_layers/full_plate_women.png | prefix: Create an image, 16:9. | note: Black warplate, women -->

> [the women sheet above]
>
> The thing to add: **the black warplate**. Black warplate: **plates of blackened orc steel as thick as a thumb** from the neck to the hips and over the shoulders, **huge layered pauldrons each with three short iron spikes**, a breastplate hammered with **a rough snarling orc face**, the edges jagged rather than rolled; **chains** across the belly hold the plates. Black steel with a dull blue-grey sheen, the spikes and edges worn bright; **a red war-paint smear** across the chest. Masterwork for an orc: brutal, not elegant. It must not look like a knight's plate painted black or fantasy armour covered in spikes.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 41. Bone cap (`orc_bone_cap`, head, common)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, winged_female, winged_male (as `head-orc-bone-cap`).

<!-- paint: art_source/gemini/gear_layers/orc_bone_cap_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Bone cap, men -->

> [the men sheet above]
>
> The thing to add: **the bone cap**. A bone cap: **the top of a big beast's skull** worn as a cap, **its brow ridges over the eyes**, lined with **grey fur** that shows in a ragged ring around the rim and over the ears; a **leather thong** under the chin. The bone a dirty yellowed ivory, cracked, with **two holes where horns were sawn off**. Common. It must not look like a human skull with a face, a white helmet or a fur hat.

<!-- paint: art_source/gemini/gear_layers/orc_bone_cap_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/orc_bone_cap_men.png | prefix: Create an image, 16:9. | note: Bone cap, women -->

> [the women sheet above]
>
> The thing to add: **the bone cap**. A bone cap: **the top of a big beast's skull** worn as a cap, **its brow ridges over the eyes**, lined with **grey fur** that shows in a ragged ring around the rim and over the ears; a **leather thong** under the chin. The bone a dirty yellowed ivory, cracked, with **two holes where horns were sawn off**. Common. It must not look like a human skull with a face, a white helmet or a fur hat.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 42. Horned helm (`orc_horned_helm`, head, quality)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, winged_female, winged_male (as `head-orc-horned-helm`).

<!-- paint: art_source/gemini/gear_layers/orc_horned_helm_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Horned helm, men -->

> [the men sheet above]
>
> The thing to add: **the horned helm**. A horned helm: **a crude iron pot** hammered round over the head to the brow, with **a bull's two curved horns** riveted on its sides, sweeping out and up; a **rim of rough rivets**; under it, a **fur lining** at the ears. The iron dark and dented, the horns pale yellow-brown, **one horn's tip broken off**. Quality for an orc. It must not look like a viking costume helmet, a devil's horns or the dwarves' fine helms.

<!-- paint: art_source/gemini/gear_layers/orc_horned_helm_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/orc_horned_helm_men.png | prefix: Create an image, 16:9. | note: Horned helm, women -->

> [the women sheet above]
>
> The thing to add: **the horned helm**. A horned helm: **a crude iron pot** hammered round over the head to the brow, with **a bull's two curved horns** riveted on its sides, sweeping out and up; a **rim of rough rivets**; under it, a **fur lining** at the ears. The iron dark and dented, the horns pale yellow-brown, **one horn's tip broken off**. Quality for an orc. It must not look like a viking costume helmet, a devil's horns or the dwarves' fine helms.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 43. Iron war-mask (`orc_iron_mask`, head, professional)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `head-orc-iron-mask`).

<!-- paint: art_source/gemini/gear_layers/orc_iron_mask_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Iron war-mask, men -->

> [the men sheet above]
>
> The thing to add: **the iron war-mask**. An iron war-mask: a **closed helm** with a **snarling face of riveted iron** over the whole face: heavy brows, **two round eye-holes**, a broad flat nose and **a mouth of iron fangs**, the jaw a separate plate hinged at the cheeks; the back of the head covered by the helm's bowl. Dark iron, the face's features catching the light, **a red stripe painted across the eyes**. Professional for an orc. It must not look like a theatre mask, a demon's face with horns or a knight's visor.

<!-- paint: art_source/gemini/gear_layers/orc_iron_mask_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/orc_iron_mask_men.png | prefix: Create an image, 16:9. | note: Iron war-mask, women -->

> [the women sheet above]
>
> The thing to add: **the iron war-mask**. An iron war-mask: a **closed helm** with a **snarling face of riveted iron** over the whole face: heavy brows, **two round eye-holes**, a broad flat nose and **a mouth of iron fangs**, the jaw a separate plate hinged at the cheeks; the back of the head covered by the helm's bowl. Dark iron, the face's features catching the light, **a red stripe painted across the eyes**. Professional for an orc. It must not look like a theatre mask, a demon's face with horns or a knight's visor.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 44. Dread helm (`orc_dread_helm`, head, masterwork)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `head-orc-dread-helm`).

<!-- paint: art_source/gemini/gear_layers/orc_dread_helm_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Dread helm, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the dread helm**. A dread helm, a warchief's: **a tall closed helm of black steel**, its face a **grille of iron bars** with a jutting jaw, **crowned with the tusks of rivals**: a ring of five or six yellowed tusks riveted upright around the top like a crown, of different sizes; heavy cheek plates, **chains hanging from the rim** at the back. Black steel with a blue-grey sheen, the tusks ivory, **notches cut on the brow**, one for each rival. Masterwork for an orc. It must not look like a king's crown, a knight's great helm or a horned helmet.

<!-- paint: art_source/gemini/gear_layers/orc_dread_helm_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/orc_dread_helm_men_dead.png | prefix: Create an image, 16:9. | note: Dread helm, women -->

> [the women sheet above]
>
> The thing to add: **the dread helm**. A dread helm, a warchief's: **a tall closed helm of black steel**, its face a **grille of iron bars** with a jutting jaw, **crowned with the tusks of rivals**: a ring of five or six yellowed tusks riveted upright around the top like a crown, of different sizes; heavy cheek plates, **chains hanging from the rim** at the back. Black steel with a blue-grey sheen, the tusks ivory, **notches cut on the brow**, one for each rival. Masterwork for an orc. It must not look like a king's crown, a knight's great helm or a horned helmet.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 45. Scrap-ring shirt (`goblin_scrap_shirt`, chest, quality)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, human_female, human_male, winged_female, winged_male (as `top-goblin-scrap-shirt`).

<!-- paint: art_source/gemini/gear_layers/goblin_scrap_shirt_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Scrap-ring shirt, men -->

> [the men sheet above]
>
> The thing to add: **the scrap-ring shirt**. A scrap-ring shirt: a **leather shirt** from the shoulders to the hips, **threaded with rings picked from the dead**: brass rings, iron rings, **finger rings, a bent bracelet, a buckle, a key**, all hung on thongs and threaded through holes in rows, clinking; short sleeves to the elbow. The leather a greasy dark brown, the rings every metal colour, a **single bright gold ring** among them. Quality for a goblin: proud of its loot. It must not look like real mail, a jewellery shop or a pirate's costume.

<!-- paint: art_source/gemini/gear_layers/goblin_scrap_shirt_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/goblin_scrap_shirt_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Scrap-ring shirt, women -->

> [the women sheet above]
>
> The thing to add: **the scrap-ring shirt**. A scrap-ring shirt: a **leather shirt** from the shoulders to the hips, **threaded with rings picked from the dead**: brass rings, iron rings, **finger rings, a bent bracelet, a buckle, a key**, all hung on thongs and threaded through holes in rows, clinking; short sleeves to the elbow. The leather a greasy dark brown, the rings every metal colour, a **single bright gold ring** among them. Quality for a goblin: proud of its loot. It must not look like real mail, a jewellery shop or a pirate's costume.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 46. Lizard-scale coat (`goblin_lizard_scale`, chest, professional)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-goblin-lizard-scale`).

<!-- paint: art_source/gemini/gear_layers/goblin_lizard_scale_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Lizard-scale coat, men -->

> [the men sheet above]
>
> The thing to add: **the lizard-scale coat**. A lizard-scale coat: the **scales of a cave lizard**, overlapping like a fish's, sewn on a coat from the shoulders to the middle of the thighs, **short sleeves** to the elbow; the scales **greenish-grey to bronze**, iridescent, each with a pale edge, **bigger on the back and shoulders, smaller at the belly**; the lizard's **spiny crest** left on along the shoulders in a row of small spikes. Light for what it stops. Professional for a goblin. It must not look like iron scale, a dragon or a green costume: a real cave lizard's hide.

<!-- paint: art_source/gemini/gear_layers/goblin_lizard_scale_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/goblin_lizard_scale_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Lizard-scale coat, women -->

> [the women sheet above]
>
> The thing to add: **the lizard-scale coat**. A lizard-scale coat: the **scales of a cave lizard**, overlapping like a fish's, sewn on a coat from the shoulders to the middle of the thighs, **short sleeves** to the elbow; the scales **greenish-grey to bronze**, iridescent, each with a pale edge, **bigger on the back and shoulders, smaller at the belly**; the lizard's **spiny crest** left on along the shoulders in a row of small spikes. Light for what it stops. Professional for a goblin. It must not look like iron scale, a dragon or a green costume: a real cave lizard's hide.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 47. Shadow mail (`goblin_shadow_mail`, chest, masterwork)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-goblin-shadow-mail`).

<!-- paint: art_source/gemini/gear_layers/goblin_shadow_mail_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Shadow mail, men -->

> [the men sheet above]
>
> The thing to add: **the shadow mail**. Shadow mail: **fine blackened mail** from the shoulders to the thighs, **long sleeves to the wrists**, a **mail hood thrown back** onto the shoulders in soft folds, every ring **dulled black so it makes no sound and catches no light**; the only shine a faint grey on the shoulders; a **black cloth sash** at the waist with a **small bone toggle**. Masterwork for a goblin: the boss's own guards. It must not look like a ninja's suit, black leather or plain chainmail recoloured: the mail texture shows, only it is black.

<!-- paint: art_source/gemini/gear_layers/goblin_shadow_mail_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/goblin_shadow_mail_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Shadow mail, women -->

> [the women sheet above]
>
> The thing to add: **the shadow mail**. Shadow mail: **fine blackened mail** from the shoulders to the thighs, **long sleeves to the wrists**, a **mail hood thrown back** onto the shoulders in soft folds, every ring **dulled black so it makes no sound and catches no light**; the only shine a faint grey on the shoulders; a **black cloth sash** at the waist with a **small bone toggle**. Masterwork for a goblin: the boss's own guards. It must not look like a ninja's suit, black leather or plain chainmail recoloured: the mail texture shows, only it is black.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 48. Red cap (`goblin_red_cap`, head, common)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `head-goblin-red-cap`).

<!-- paint: art_source/gemini/gear_layers/goblin_red_cap_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Red cap, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the red cap**. A red cap: a **tall pointed cap of red felt**, its point flopping over to one side, pulled down over the ears, **the red a deep blood red, darker and stiff in blotches**; a **rolled brim**, a **bone bead** at the point. Common. Goblins say it is not dye. It must not look like a Santa hat, a wizard's hat or a jester's cap.

<!-- paint: art_source/gemini/gear_layers/goblin_red_cap_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/goblin_red_cap_men_dead.png | prefix: Create an image, 16:9. | note: Red cap, women -->

> [the women sheet above]
>
> The thing to add: **the red cap**. A red cap: a **tall pointed cap of red felt**, its point flopping over to one side, pulled down over the ears, **the red a deep blood red, darker and stiff in blotches**; a **rolled brim**, a **bone bead** at the point. Common. Goblins say it is not dye. It must not look like a Santa hat, a wizard's hat or a jester's cap.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 49. Pot helm (`goblin_pot_helm`, head, quality)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, winged_female, winged_male (as `head-goblin-pot-helm`).

<!-- paint: art_source/gemini/gear_layers/goblin_pot_helm_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Pot helm, men -->

> [the men sheet above]
>
> The thing to add: **the pot helm**. A pot helm: **a cooking pot worn upside down** on the head, its rim over the brows and ears, **its two handles still on, one at each side**, **a chin strap of knotted rope**; dented and **black with soot outside**, the inside brown with old stew; a hole punched on top. Quality for a goblin. It must not look like a knight's kettle hat or a clean bucket: a real pot, funny and filthy.

<!-- paint: art_source/gemini/gear_layers/goblin_pot_helm_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/goblin_pot_helm_men.png | prefix: Create an image, 16:9. | note: Pot helm, women -->

> [the women sheet above]
>
> The thing to add: **the pot helm**. A pot helm: **a cooking pot worn upside down** on the head, its rim over the brows and ears, **its two handles still on, one at each side**, **a chin strap of knotted rope**; dented and **black with soot outside**, the inside brown with old stew; a hole punched on top. Quality for a goblin. It must not look like a knight's kettle hat or a clean bucket: a real pot, funny and filthy.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 50. Spiked helm (`goblin_spiked_helm`, head, professional)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `head-goblin-spiked-helm`).

<!-- paint: art_source/gemini/gear_layers/goblin_spiked_helm_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Spiked helm, men -->

> [the men sheet above]
>
> The thing to add: **the spiked helm**. A spiked helm: **a tall iron helm with a long spike on top**, taller than the head itself, **to look bigger than it is**, closed over the face with **a visor of crossed iron strips**; **big ear-guards flaring out** like a goblin's own ears. Dark iron, rusted, the spike **bent a little forward**, a **tuft of red-dyed hair** tied below the spike. Professional for a goblin. It must not look like a German pickelhaube, a unicorn or a knight's bascinet.

<!-- paint: art_source/gemini/gear_layers/goblin_spiked_helm_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/goblin_spiked_helm_men.png | prefix: Create an image, 16:9. | note: Spiked helm, women -->

> [the women sheet above]
>
> The thing to add: **the spiked helm**. A spiked helm: **a tall iron helm with a long spike on top**, taller than the head itself, **to look bigger than it is**, closed over the face with **a visor of crossed iron strips**; **big ear-guards flaring out** like a goblin's own ears. Dark iron, rusted, the spike **bent a little forward**, a **tuft of red-dyed hair** tied below the spike. Professional for a goblin. It must not look like a German pickelhaube, a unicorn or a knight's bascinet.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 51. Crowned helm (`goblin_crowned_helm`, head, masterwork)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `head-goblin-crowned-helm`).

<!-- paint: art_source/gemini/gear_layers/goblin_crowned_helm_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Crowned helm, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the crowned helm**. A crowned helm: **a closed helm with a crown of iron teeth** around the top, the teeth **uneven, filed sharp, some real teeth among them**, the face behind **a grille in the shape of a wide grin**, with **two great ear-flaps** of plate; **a boss's helm, until someone takes it**: scratched with the marks of many owners. Dark iron, the teeth catching the light, **one gilt tooth** in the middle. Masterwork for a goblin. It must not look like a king's gold crown, the orcs' tusk crown or a smile emoji.

<!-- paint: art_source/gemini/gear_layers/goblin_crowned_helm_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/goblin_crowned_helm_men_dead.png | prefix: Create an image, 16:9. | note: Crowned helm, women -->

> [the women sheet above]
>
> The thing to add: **the crowned helm**. A crowned helm: **a closed helm with a crown of iron teeth** around the top, the teeth **uneven, filed sharp, some real teeth among them**, the face behind **a grille in the shape of a wide grin**, with **two great ear-flaps** of plate; **a boss's helm, until someone takes it**: scratched with the marks of many owners. Dark iron, the teeth catching the light, **one gilt tooth** in the middle. Masterwork for a goblin. It must not look like a king's gold crown, the orcs' tusk crown or a smile emoji.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 52. Grave wrappings (`grave_wrappings`, chest, common)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, human_female, human_male, winged_female, winged_male (as `top-grave-wrappings`).

<!-- paint: art_source/gemini/gear_layers/grave_wrappings_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Grave wrappings, men -->

> [the men sheet above]
>
> The thing to add: **the grave wrappings**. Grave wrappings: **burial cloth** wound round and round the body from the shoulders to the thighs and down the arms to the wrists, in **strips that overlap and cross**, stiff with age; the cloth **yellowed and stained brown and grey**, **ragged ends hanging** at the hips and the elbows; a **corroded bronze pin** at the chest holds the last strip. Common. It must not look like a cartoon mummy, bandages of a hospital or a white robe.

<!-- paint: art_source/gemini/gear_layers/grave_wrappings_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/grave_wrappings_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Grave wrappings, women -->

> [the women sheet above]
>
> The thing to add: **the grave wrappings**. Grave wrappings: **burial cloth** wound round and round the body from the shoulders to the thighs and down the arms to the wrists, in **strips that overlap and cross**, stiff with age; the cloth **yellowed and stained brown and grey**, **ragged ends hanging** at the hips and the elbows; a **corroded bronze pin** at the chest holds the last strip. Common. It must not look like a cartoon mummy, bandages of a hospital or a white robe.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 53. Barrow mail (`barrow_mail`, chest, quality)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-barrow-mail`).

<!-- paint: art_source/gemini/gear_layers/barrow_mail_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Barrow mail, men -->

> [the men sheet above]
>
> The thing to add: **the barrow mail**. Barrow mail: **mail from a barrow, rusted black but whole**, a hauberk from the shoulders to the thighs with **short sleeves**, its rings **crusted black-brown with grave rust**, **roots and earth caught** in the links at the hem; a **corroded bronze brooch** at the throat; the mail texture still clear. Quality. It must not look like clean chainmail, rags or moss costume.

<!-- paint: art_source/gemini/gear_layers/barrow_mail_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/barrow_mail_men.png; art_source/gemini/gear_layers/chainmail_women.png | prefix: Create an image, 16:9. | note: Barrow mail, women -->

> [the women sheet above]
>
> The thing to add: **the barrow mail**. Barrow mail: **mail from a barrow, rusted black but whole**, a hauberk from the shoulders to the thighs with **short sleeves**, its rings **crusted black-brown with grave rust**, **roots and earth caught** in the links at the hem; a **corroded bronze brooch** at the throat; the mail texture still clear. Quality. It must not look like clean chainmail, rags or moss costume.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 54. Barrow plate (`barrow_plate`, chest, professional)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-barrow-plate`).

<!-- paint: art_source/gemini/gear_layers/barrow_plate_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Barrow plate, men -->

> [the men sheet above]
>
> The thing to add: **the barrow plate**. Barrow plate, a champion's burial plate no blade has dented in a thousand years: an **ancient breastplate and shoulder plates of bronze-like steel turned green with age**, **verdigris** in streaks and patches over a dark bronze, from the neck to the hips; **spiral patterns** hammered into the breast, worn soft; a **leather-and-mail skirt**, rotted to strips, to the thighs. Professional. It must not look like a knight's plate, a Roman's lorica or a green-painted costume.

<!-- paint: art_source/gemini/gear_layers/barrow_plate_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/barrow_plate_men.png; art_source/gemini/gear_layers/full_plate_women.png | prefix: Create an image, 16:9. | note: Barrow plate, women -->

> [the women sheet above]
>
> The thing to add: **the barrow plate**. Barrow plate, a champion's burial plate no blade has dented in a thousand years: an **ancient breastplate and shoulder plates of bronze-like steel turned green with age**, **verdigris** in streaks and patches over a dark bronze, from the neck to the hips; **spiral patterns** hammered into the breast, worn soft; a **leather-and-mail skirt**, rotted to strips, to the thighs. Professional. It must not look like a knight's plate, a Roman's lorica or a green-painted costume.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 55. Deathless plate (`deathless_plate`, chest, masterwork)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `top-deathless-plate`).

<!-- paint: art_source/gemini/gear_layers/deathless_plate_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Deathless plate, men -->

> [the men sheet above]
>
> The thing to add: **the deathless plate**. Deathless plate, a barrow king's, of a steel nobody makes: **plate from the neck to the hips and over the arms**, its steel a **cold blue-black with a faint frost-white sheen**, **wolf-shaped pauldrons** (a wolf's head on each shoulder, the jaws open over the arm), knotwork engraved on the breast, the edges **rimed with frost**; a **torn black cloak** hanging from the shoulders down the back. Masterwork. It must not look like the knight's plate, ice armour that glows or fantasy armour with spikes.

<!-- paint: art_source/gemini/gear_layers/deathless_plate_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/deathless_plate_men.png; art_source/gemini/gear_layers/full_plate_women.png | prefix: Create an image, 16:9. | note: Deathless plate, women -->

> [the women sheet above]
>
> The thing to add: **the deathless plate**. Deathless plate, a barrow king's, of a steel nobody makes: **plate from the neck to the hips and over the arms**, its steel a **cold blue-black with a faint frost-white sheen**, **wolf-shaped pauldrons** (a wolf's head on each shoulder, the jaws open over the arm), knotwork engraved on the breast, the edges **rimed with frost**; a **torn black cloak** hanging from the shoulders down the back. Masterwork. It must not look like the knight's plate, ice armour that glows or fantasy armour with spikes.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
>
> The fourth attached picture is another armor of this game, **already right on these same six women**: take from it **only the fit**, never its look: how close it sits to each body, how small its shoulders are, how it draws in at the waist. Yours sits exactly as close.
>
> **Check it in squares** (one square is one pixel of the art): at the shoulders and arms the piece stands **at most one square** outside her green outline on either side; the **small white gap between her near arm and her waist stays white and open**; it is narrowest at the waist; her neck and her whole head stay green. The **orc woman's mannequin is as slim as the human woman's**: hers is the same size as the human's, never a man's.

### 56. Grave cap (`grave_cap`, head, common)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, winged_female, winged_male (as `head-grave-cap`).

<!-- paint: art_source/gemini/gear_layers/grave_cap_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Grave cap, men -->

> [the men sheet above]
>
> The thing to add: **the grave cap**. A grave cap: **a rusted iron cap** from a grave, a simple round skull with a short **nasal bar**, **crusted orange and black with rust**, **pierced with holes** where the rust ate through, **earth in the seams**. Common. It must not look like the clean iron helmet, a bowl or a skull.

<!-- paint: art_source/gemini/gear_layers/grave_cap_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/grave_cap_men.png | prefix: Create an image, 16:9. | note: Grave cap, women -->

> [the women sheet above]
>
> The thing to add: **the grave cap**. A grave cap: **a rusted iron cap** from a grave, a simple round skull with a short **nasal bar**, **crusted orange and black with rust**, **pierced with holes** where the rust ate through, **earth in the seams**. Common. It must not look like the clean iron helmet, a bowl or a skull.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 57. Legion helm (`legion_helm`, head, quality)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, winged_female, winged_male (as `head-legion-helm`).

<!-- paint: art_source/gemini/gear_layers/legion_helm_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Legion helm, men -->

> [the men sheet above]
>
> The thing to add: **the legion helm**. A legion helm, of the forgotten legion: **a bronze helm with broad cheek-guards** hinged at the sides, **a neck-guard flaring at the back**, and **a crest of stiff black horsehair, gone ragged**, running front to back; the bronze **dark and green with age**, a **brow band** with a row of rivets. Quality. It must not look like a Spartan helmet with a tall red crest, a firefighter's helmet or a Roman centurion in a film: old, dark, dead.

<!-- paint: art_source/gemini/gear_layers/legion_helm_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/legion_helm_men.png | prefix: Create an image, 16:9. | note: Legion helm, women -->

> [the women sheet above]
>
> The thing to add: **the legion helm**. A legion helm, of the forgotten legion: **a bronze helm with broad cheek-guards** hinged at the sides, **a neck-guard flaring at the back**, and **a crest of stiff black horsehair, gone ragged**, running front to back; the bronze **dark and green with age**, a **brow band** with a row of rivets. Quality. It must not look like a Spartan helmet with a tall red crest, a firefighter's helmet or a Roman centurion in a film: old, dark, dead.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 58. Barrow visor (`barrow_visor`, head, professional)

Cut for: dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, winged_female, winged_male (as `head-barrow-visor`).

<!-- paint: art_source/gemini/gear_layers/barrow_visor_men.png | attach: art_source/gemini/gear_layers/mannequins_men.png; art_source/gemini/gear_layers/dressed_men.png | prefix: Create an image, 16:9. | note: Barrow visor, men -->

> [the men sheet above]
>
> The thing to add: **the barrow visor**. A barrow visor: **a closed helm with eye-rings**, as the barrow guards wore: a round iron bowl with **two round "spectacle" eye-guards** joined over a nose guard, and **a curtain of black rusted mail** hanging over the rest of the face and the neck; **a low crest ridge** over the crown. Black-brown rusted iron, the eye-rings a little brighter, **dark empty shadow** behind them. Professional. It must not look like goggles, the draugr's own helm exactly or a diving helmet.

<!-- paint: art_source/gemini/gear_layers/barrow_visor_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/barrow_visor_men.png | prefix: Create an image, 16:9. | note: Barrow visor, women -->

> [the women sheet above]
>
> The thing to add: **the barrow visor**. A barrow visor: **a closed helm with eye-rings**, as the barrow guards wore: a round iron bowl with **two round "spectacle" eye-guards** joined over a nose guard, and **a curtain of black rusted mail** hanging over the rest of the face and the neck; **a low crest ridge** over the crown. Black-brown rusted iron, the eye-rings a little brighter, **dark empty shadow** behind them. Professional. It must not look like goggles, the draugr's own helm exactly or a diving helmet.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 59. Death-mask helm (`death_mask_helm`, head, masterwork)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `head-death-mask-helm`).

<!-- paint: art_source/gemini/gear_layers/death_mask_helm_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Death-mask helm, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the death-mask helm**. A death-mask helm: **a king's helm with a mask of beaten gold** over the face, the mask a **serene, closed-eyed face** with a straight nose and thin lips, its gold **dented and worn dull**, **dark empty slits** behind the eyelids; the bowl of the helm **dark iron**, with **gold bands** over the crown and **a curtain of black mail** behind. Masterwork. It must not look like a pharaoh's mask, a theatre mask or a golden robot.

<!-- paint: art_source/gemini/gear_layers/death_mask_helm_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/death_mask_helm_men_dead.png | prefix: Create an image, 16:9. | note: Death-mask helm, women -->

> [the women sheet above]
>
> The thing to add: **the death-mask helm**. A death-mask helm: **a king's helm with a mask of beaten gold** over the face, the mask a **serene, closed-eyed face** with a straight nose and thin lips, its gold **dented and worn dull**, **dark empty slits** behind the eyelids; the bowl of the helm **dark iron**, with **gold bands** over the crown and **a curtain of black mail** behind. Masterwork. It must not look like a pharaoh's mask, a theatre mask or a golden robot.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.

### 60. Crown-helm of Hrafn (`crown_helm_of_hrafn`, head, named)

Cut for: draugr_male, dwarf_female, dwarf_male, elf_female, elf_male, goblin_female, goblin_male, human_female, human_male, orc_female, orc_male, skeleton, winged_female, winged_male (as `head-crown-helm-of-hrafn`).

<!-- paint: art_source/gemini/gear_layers/crown_helm_of_hrafn_men_dead.png | attach: art_source/gemini/gear_layers/mannequins_men_dead.png; art_source/gemini/gear_layers/dressed_men_dead.png | prefix: Create an image, 16:9. | note: Crown-helm of Hrafn, men and the dead -->

> [the men and dead sheet above]
>
> The thing to add: **the crown-helm of hrafn**. The Crown-helm of Hrafn, a northern king's helm that draugr bow to: **a tall iron helm with spectacle eye-guards**, **a thin crown of silver hammered into the brow**, its points like **raven's feathers**, and **two small raven's wings of iron** spread from the temples; **a curtain of fine mail** at the neck; the iron **black and frost-rimed**, the silver crown **still bright**, **knotwork of ravens** engraved on the bowl. Named. It must not look like a viking costume with feather wings, a royal gold crown or the plain barrow visor.

<!-- paint: art_source/gemini/gear_layers/crown_helm_of_hrafn_women.png | attach: art_source/gemini/gear_layers/mannequins_women.png; art_source/gemini/gear_layers/dressed_women.png; art_source/gemini/gear_layers/crown_helm_of_hrafn_men_dead.png | prefix: Create an image, 16:9. | note: Crown-helm of Hrafn, women -->

> [the women sheet above]
>
> The thing to add: **the crown-helm of hrafn**. The Crown-helm of Hrafn, a northern king's helm that draugr bow to: **a tall iron helm with spectacle eye-guards**, **a thin crown of silver hammered into the brow**, its points like **raven's feathers**, and **two small raven's wings of iron** spread from the temples; **a curtain of fine mail** at the neck; the iron **black and frost-rimed**, the silver crown **still bright**, **knotwork of ravens** engraved on the bowl. Named. It must not look like a viking costume with feather wings, a royal gold crown or the plain barrow visor.
>
> The third attached picture is the same piece painted on the men, before this one: take from it **only its design**: its colours, its marks and wear, its parts (which plates, straps, rings and edges, how far down it reaches). **Not its shape and not its size**: it was cut for men's bodies, and these are women's. Here the piece is **made for each woman**, as an armourer would make it for her: **narrower across the shoulders**, its shoulder pieces smaller and sitting on her own shoulders, never standing out past them; **shaped over her chest** (a plate rises in a curve over the bust, mail and cloth fall from it in a curve); **taken in at the waist**; **cut wider at the hips**, the skirt or hem flaring over them; a helmet or hood **sized to her head**. Every edge of it follows **her own outline** in the first attached picture, at most a pixel or two outside it for the piece's thickness, **never the men's broader outline**: where the men's piece is wider or squarer than her body, draw it narrower and rounder. Each woman's body is her own (the dwarf broad, the elf slender, the orc strong, the goblin small): fit each one.
