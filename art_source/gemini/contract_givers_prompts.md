# The contract givers: Gemini prompts (step 28a)

Each settlement has one person who hands out its contracts (`scripts/data/givers.gd`): a **reeve** in a village, a
**guild master** or a **merchant** in a town, a **steward** in a city, a **castellan** in a castle. Each is a man or a
woman, and has a personality (stingy, proud, nervous, desperate, cunning or kindly) that colours what they say. Their
portrait stands at the top left of the contract talks (the opening, when a contract is taken, and the closing, when it
is paid), beside their name.

The owner paints them in Gemini by hand with these prompts (the rule in `CLAUDE.md`); Claude crops and shrinks them and
puts them in the game. Until a portrait is painted, the game draws a plain bust in its place.

**10 portraits**, one for each role and sex:

| File | Who |
|---|---|
| `reeve_m`, `reeve_f` | a village reeve, man and woman |
| `guild_master_m`, `guild_master_f` | a town's guild master, man and woman |
| `merchant_m`, `merchant_f` | a town's richest merchant, man and woman |
| `steward_m`, `steward_f` | a city's steward, man and woman |
| `castellan_m`, `castellan_f` | a castle's castellan, man and woman |

The same portrait serves every giver of that role and sex, whatever their personality, so each face is **calm and
readable, not frozen in one strong mood**: a nervous giver and a proud one may share it. What makes each portrait its
own is the person: their age, build, face, clothes, the one object that is theirs, and the room behind them.

## Start with the test (two pictures)

Paint `reeve_m` first, then `steward_f` with `reeve_m` attached as the style. Once the owner likes both side by side
in the game, the other eight, each with `reeve_m` attached.

**Done (2026-12-17):** `reeve_m` and `reeve_f`, both in the game and readable at the talks' size. Left: the guild
masters, merchants, stewards and castellans (eight), each with `reeve_m` attached as the style.

## Where the pictures go

Save each as a PNG or JPEG, at the size Gemini gives, in `art_source/gemini/givers/`, named as in the table
(`reeve_m.png`, `castellan_f.jpeg`...). Several tries of one: `reeve_m_2.png`... Claude cuts them to squares in
`assets/illustrations/givers/` (`reeve_m.jpg`, shown at 150 by 150).

## Tips for Gemini

- Ask for a **square picture**. The game shows it **whole**, small (150 by 150 on a 1280 by 720 screen): the face
  must read at that size, so it fills the upper half of the square, the shoulders the lower half.
- For every portrait after the first one kept, attach that first one and say *"in exactly the same painting style,
  palette and light as this picture, but a completely different person"*: that keeps the ten alike without making
  them one face.
- If it writes words, letters or signs (on a ledger, a seal), answer: *"The same picture with no text, letters or
  signs anywhere."*
- If two portraits come out looking like relatives (Gemini's habit), say what must differ: *"a different face: a
  broad flat nose, deep-set eyes, a square jaw..."*.

## The style (the same at the start of every prompt)

> A square painted portrait for a grim, low-fantasy mercenary game, head and shoulders, the person seen from the
> chest up, a little turned, looking at the viewer across a table, as if a mercenary captain had just walked in. The
> face fills the upper half of the square and must read clearly when the picture is shown very small. Painted style:
> detailed but restrained, visible brushwork, a clear light side and shadow side, deep shadows, like an old oil
> portrait gone dark with age. Dark, muted, weathered colours: soot, mud, dark timber, worn wool and leather, dull
> brass, candle and hearth light; one quiet colour of their own. A plain, worn medieval world, no high magic. A real,
> particular face with its own flaws, never a handsome or pretty stock face; no smile frozen on it, no grimace: calm,
> readable, alive. The room behind them is dark and soft, only hinted at. No text, no letters, no writing, no
> borders, no frames, no interface.

## The village reeve

The reeve is a villager the others chose: they work the land like everyone else, keep the lord's dues and speak for
the village. Earth-coloured, practical, poor but proud of it; the room is a cottage or the village's one hall.

### `reeve_m`: the reeve, a man

> [The style.] A village reeve in his late fifties, a broad, heavy-shouldered farmer gone a little soft at the belly,
> seated at a scarred oak table in the smoky main room of his cottage. His face is wide and weather-beaten, red at the
> cheeks and nose from wind and ale, a thick grey moustache that hides his upper lip and a jaw of white stubble; small
> pale blue eyes in deep creases, measuring the viewer with the patience of a man who has haggled over every pig in
> the valley. His thinning grey hair is cut short with sheep shears, uneven. He wears a coarse undyed wool tunic
> patched at the elbow with a darker cloth, over it a sleeveless jerkin of greasy brown sheepskin with the fleece
> turned in, and a thin leather cord around his neck. His one object: a long **tally stick** of pale hazel, notched
> along its edge, that he holds upright in a thick fist like a staff of office, its notches catching the light. Behind
> him, soft in the dark: a hearth with a black cauldron, strings of onions and a smoked ham hanging from the beams, a
> pitchfork leaning in the corner. The light is the hearth's, low and orange from the left, the right side of his face
> in brown shadow. His colour: the dull ochre of the sheepskin. He must not look like a noble, a priest or a soldier:
> no fine cloth, no metal, no weapon, a farmer through and through.

### `reeve_f`: the reeve, a woman

> [The style.] A village reeve, a lean, wiry widow of about forty-five, standing at a plank table in the low, dim hall
> of a village where the elders meet, her hands flat on the wood. Her face is narrow and hard-boned, sharp cheekbones,
> a long straight nose, thin lips pressed together, dark brown eyes under heavy straight brows that miss nothing; a
> thin white scar runs through her left eyebrow from a sickle years ago. Her dark hair, threaded with grey, is pulled
> back tightly under a plain linen kerchief knotted at the nape. She wears a faded woad-blue wool kirtle, much
> washed, its sleeves rolled to the elbow over strong freckled forearms, and a stained apron of sacking; at her belt a
> heavy iron **ring of keys**, the keys to the village granary, the tithe barn and the chest of the lord's dues: her
> one object, prominent at her hip in the lower half of the picture. Behind her, soft in the dark: sacks of grain
> stacked against a wattle wall, a clay lamp on a shelf, the frame of a loom. The light comes from a small window to
> the right, cold grey daylight on her face, the room warm-dark behind. Her colour: the faded woad blue. She must not
> look like a nun, a servant or a witch: she is in charge here, plainly dressed but straight-backed and certain.

## The guild master

The head of a town's guilds: a craftsman who rose to rule the others, rich from trade but still a maker. A guildhall
of dark panelled wood, the tools and marks of a craft, solid wealth rather than show.

### `guild_master_m`: the guild master, a man

> [The style.] A guild master, a stocky, bald-headed master smith of about sixty, standing in the oak-panelled
> chamber of the guildhall, his thick forearms crossed on his chest. His head is shaved and shining, a heavy brow, a
> broken nose set crooked long ago, a short square beard of iron grey with a burnt patch at one side of the jaw, and
> grey-green eyes set deep and steady. His face and hands are pitted with small black burn scars from a lifetime of
> sparks. He wears a fine but plain doublet of deep russet wool with brass buttons, too tight over his barrel chest,
> and over his shoulders a heavy **chain of office** of linked iron plates, each plate stamped with a hammer, hanging
> on his chest: the guild's chain, his one object, bright against the russet. A leather smith's apron, cracked and
> scorched, still hangs from a peg behind him. Behind him, soft in the dark: carved panels, a row of guild masters'
> portraits gone black, a small forge-glow through a doorway. The light is a warm amber from the doorway to his right,
> catching the iron chain and his scalp. His colour: deep russet. He must not look like a warrior or a lord: no
> weapon, no fur, no crown; a craftsman who became a power.

### `guild_master_f`: the guild master, a woman

> [The style.] A guild master, the head of the weavers' and dyers' guilds, a tall, big-boned woman of about fifty,
> seated very upright in a high-backed chair carved with a loom shuttle, in the guildhall's counting room. Her face is
> long and pale with a strong square jaw and a wide mouth, grey eyes a little hooded, fine lines at their corners from
> squinting at thread, a dusting of freckles; her greying copper-red hair is braided and coiled in a tight crown on
> her head, held with plain wooden pins. Her fingertips are stained a permanent dark blue from the dye vats. She wears
> a gown of heavy wool dyed a deep, even madder red, the guild's own pride, with narrow black bands of tablet-woven
> trim at the neck and wrists; on her breast a large round **brass guild seal** on a black cord, a shuttle crossed with
> a dye-paddle cast on it, worn like a medal: her one object. Behind her, soft in the dark: shelves of folded bolts of
> cloth in muted colours, a hanging length of blue-dyed wool, a brass balance. The light is a tall window's cool grey
> daylight from the left, falling across the red gown. Her colour: madder red. She must not look like a queen or a
> noblewoman: no jewels, no crown, no lace; rich, but with dyed hands and a working woman's bearing.

## The merchant

The richest merchant in town, who speaks for the council when there is fighting to pay for: wealth that shows, goods
from far away, a counting house with ledgers and strongboxes. Sleeker and more foreign than the guild masters.

### `merchant_m`: the merchant, a man

> [The style.] A rich merchant of about forty, slender and long-necked, leaning back in a carved chair behind a
> counting table in his counting house, the fingertips of both hands pressed together under his chin. His face is
> olive-skinned and clean-shaven, narrow and fine-boned, with a long hooked nose, a small pointed chin and dark,
> heavy-lidded, amused eyes; his black hair is oiled and combed straight back from a high forehead, curling at his
> collar. He wears a long gown of dark bottle-green velvet, worn shiny at the cuffs, over a shirt of fine linen, and
> a soft black cap; on the little finger of his left hand a heavy gold **signet ring** with a dark red stone, which he
> turns with his thumb: his one object, catching the candlelight between his fingers. On the table before him, at the
> bottom edge of the picture, a pair of brass coin scales and a few coins of different foreign shapes. Behind him,
> soft in the dark: shelves of rolled documents, a locked iron-banded chest, a hanging brass lamp. The light is two
> candles on the table, warm from below, the top of his face in shadow. His colour: bottle green. He must not look
> like a noble, a wizard or a villain from a play: no fur trim, no beard, no sneer; smooth and pleasant, a man who
> knows the price of everything.

### `merchant_f`: the merchant, a woman

> [The style.] A rich merchant, a short, round, energetic woman of about sixty-five, standing among bales and barrels
> in the loading hall of her warehouse, one hand resting on a sealed wine cask. Her face is round and plump with full
> cheeks, a double chin, a small upturned nose and bright, shrewd black eyes like currants, laughter lines and a mole
> on her left cheek; her white hair is tucked under a starched white wimple and a dark blue hood folded back. Her skin
> is warm brown, weathered from years on the roads with her caravans. She wears a sturdy travelling gown of deep
> indigo wool, belted high, with a leather purse and a little iron-bound **ledger** on a chain at the belt, its
> corners worn round with handling, held open against her hip with a stub of charcoal pencil tucked in the spine: her
> one object. Behind her, soft in the dark: stacked bolts of cloth, a sack of spices split open showing red and yellow
> powder, a rope-and-pulley hoist, the arch of a wide door with grey daylight. The light comes from the big door
> behind and to her left, cool and wide, rim-lighting her hood, her face lit softer from the front. Her colour: deep
> indigo. She must not look like a grandmother in a fairy tale or a nun: she is a hard trader who has bought out
> rivals, sharp-eyed under the kindly face.

## The steward

The city's steward keeps the treasury and the walls for the council: an administrator of a great place, stone halls,
records, keys and order, cold and formal.

### `steward_m`: the steward, a man

> [The style.] A city steward, a very tall, gaunt man of about seventy, standing perfectly straight in the cold stone
> hall of the city's treasury, his long thin hands folded over the head of a black staff. His face is long, hollow-
> cheeked and grey, a high bald crown with a fringe of long white hair falling to his collar, a thin white beard
> trimmed to a point, a long thin nose, and pale grey watery eyes behind small round spectacles of horn and glass,
> looking down that nose with polite contempt. His skin is papery and spotted with age. He wears a long black gown of
> fine heavy wool, high-collared, buttoned to the throat with small jet buttons, and a narrow stole of grey fur over
> his shoulders, thin and worn. His one object: the tall **black staff of office**, ebony, topped with a silver knob
> shaped as a city gate with its portcullis down, under his folded hands at the level of his chest. Behind him, soft
> in the dark: a vaulted stone ceiling, a wall of pigeonholes stuffed with sealed scrolls, a heavy chained ledger on a
> lectern. The light is a high narrow window's cold white daylight from above right, sharp on his bald head and the
> silver gate. His colour: the silver of the staff's head on black. He must not look like a wizard or a priest: no
> robes with stars, no hood, no holy symbol; a clerk who rules a city's money.

### `steward_f`: the steward, a woman

> [The style.] A city steward, a compact, square-shouldered woman of about thirty-five, young for the post, seated at
> a broad desk heaped with papers in an office high in the city's wall, writing, her quill lifted as she looks up at
> the viewer. Her face is square and strong, with dark brown skin, high cheekbones, a wide flat nose, full lips held
> firm, and very dark, alert eyes under a straight fringe; her black hair is cut short to the jaw, severe and
> practical. A smear of ink on her right cheekbone where she touched it. She wears a fitted doublet of charcoal-grey
> wool with a high collar and a narrow white linen band at the throat, sleeves fastened tight with many small pewter
> buttons, ink stains on the cuffs; around her neck on a long chain a single huge **iron key**, as long as her hand,
> ornate, the key to the city's treasury vault, lying on the papers in front of her: her one object. Behind her, soft
> in the dark: an arrow-slit window with a sliver of grey sky, a rack of rolled maps, a sand-glass on a shelf. The light
> is the arrow slit's narrow cold beam across the desk and a candle at her elbow, warm on her face. Her colour: the
> grey-blue of the charcoal doublet in candlelight. She must not look like a noblewoman or a scholar from a story: no
> gown, no jewels; a sharp, overworked official who counts every arrow the city buys.

## The castellan

The castellan keeps the castle and its lands for the noble house: a soldier-administrator, armed, weathered by
sieges and patrols, in a hard stone keep.

### `castellan_m`: the castellan, a man

> [The style.] A castellan, a powerfully built old soldier of about fifty-five, standing at a heavy table in the great
> hall of a stone keep, his scarred fists resting on it. His face is square and battered, with a flattened nose broken
> more than once, a missing piece of his right ear, a thick neck, short-cropped iron-grey hair and a close grey beard;
> his left eye is milky and half-closed from an old blow, the right one dark and hard. Deep lines run from his nose to
> his mouth. He wears a quilted gambeson of faded dark blue, laced at the front, over it a worn mail shirt showing at
> the collar and shoulders, and a broad leather baldric across his chest; pinned at his shoulder, holding a short dark
> cloak, a big round **bronze cloak brooch** cast with a tower, the house's gift to its castellan: his one object,
> green-gold and worn smooth. Behind him, soft in the dark: rough stone walls, a rack of spears, a torch in an iron
> bracket, a faded plain banner on the wall. The light is the torch's, from behind his left shoulder, and a fire's red
> glow from below on the right, hard shadows across the broken face. His colour: faded dark blue. He must not look
> like a king, a knight in shining armour or a bandit: worn practical gear, no crown, no polished plate; a sergeant
> who earned a castle.

### `castellan_f`: the castellan, a woman

> [The style.] A castellan, a rangy, weather-browned woman of about forty-five, standing on the wall-walk of a castle
> at dusk, one gauntleted hand on the cold stone of a merlon, the other on the pommel of a sword at her hip, half
> turned toward the viewer as if she had been watching the road. Her face is long and lean, weathered and wind-burned,
> a strong aquiline nose, a wide thin mouth, pale hazel eyes narrowed against the wind, crow's feet, and a long old
> scar from her temple down to her jaw on the left side; her ash-blonde hair is cut short as a man's and blown across
> her forehead. She wears a padded jack of dark oxblood leather riveted with iron studs, a mail coif pushed back on
> her shoulders like a hood, and a thick wool cloak of undyed grey fastened at the throat; hanging from her belt, in
> the lower part of the picture, a curved **horn** banded with brass, for calling the garrison to the walls: her one
> object. Behind her, soft and blurred: the battlements going away, a guard tower with a single lit window, the last
> red light of the sun under heavy cloud. The light is the low red sunset from the right, rim-lighting her hair and
> scar, her face otherwise in cool dusk blue. Her colour: oxblood. She must not look like a queen, a sorceress or a
> pin-up warrior: no bare skin, no shining armour, no jewellery; a hard captain who has held this wall through
> winters.

## Once painted

`python tools/cut_givers.py` crops each to a square, shrinks it to 512 by 512 and saves it as
`assets/illustrations/givers/<file>.jpg`; `Givers.portrait_path` finds it and the talks show it instead of the bust.
