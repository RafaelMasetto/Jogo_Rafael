# Writes art_source/gemini/figures_12_<set>.md, the 12-frame sheets' Gemini prompts (2026-12-17,
# art_source/gemini/figures_12frame_plan.md), sheet by sheet. Each sheet: its bare sheet, then the same sheet with one
# thing added (each worn thing and hair look, each weapon of its kind, each shield). Grow $SHEETS as sheets are written.
#   art_source\gemini\figures_12_prompts.ps1 -Out art_source\gemini\figures_12_elf_female.md
param([string]$Out = 'art_source\gemini\figures_12_elf_female.md')

$P = @{ SET = 'elf_female'; S = 'she'; Sc = 'She'; O = 'her'; P = 'her'; Pc = 'Her'; W = 'elf woman'
  DESC = 'a tall, slender elf woman, bald, with long pointed ears swept back, pale ivory skin with a faint pink warmth, a narrow face with high cheekbones and large eyes, long thin arms and long legs, wearing only a plain dark grey cloth top and dark grey briefs'
  WORN = @(
    @('top-gambeson', 'her gambeson: a long quilted cloth coat'),
    @('bottoms-wool-trousers', 'her wool trousers'),
    @('shoes-leather-boots', 'her leather boots'),
    @('head-hood', 'her hood, with its short cape on her shoulders'))
  HAIR = @(
    @('hair-hair-1-long-silver', 'her long silver hair'),
    @('hair-hair-2-golden-braid', 'her golden braid'),
    @('hair-hair-3-black-topknot', 'her black topknot'),
    @('hair-hair-4-wavy-auburn', 'her wavy auburn hair')) }

# How each is carried (docs/arms_and_armor.md, 3.3): the round shields by a grip behind the boss, in the fist, the arm free
# to punch them out; the heater and the tower strapped along the forearm; the buckler in the fist at arm's length.
$SHIELDS = @(
  @('wooden', 'wooden_shield', 'the round wooden shield', 'held by the grip behind its boss in {P} LEFT fist, the forearm behind it'),
  @('heater', 'heater_shield', 'the heater shield', 'strapped along {P} LEFT forearm, {P} fist on its inner grip'),
  @('tower', 'tower_shield', 'the tall tower shield', 'strapped along {P} LEFT forearm, {P} fist on its inner grip'),
  @('reinforced', 'reinforced_shield', 'the iron-rimmed reinforced round shield', 'held by the grip behind its boss in {P} LEFT fist, the forearm behind it'),
  @('buckler', 'buckler_shield', 'the small round buckler', 'held by its grip in {P} LEFT fist, a little out in front of {O}'))

# Shared by every bare sheet: the grid, the view, the rules that the elf man's sheets taught (figures_12frame_plan.md).
$GRID = 'Create an image, 16:9, keep the background pure white: a sprite sheet of pixel-art animation frames for a 2D tactical game, of the figure in the attached picture: {DESC}; crisp pixel art with a dark outline. Take from the attached picture only, and exactly: {P} face, skin colour, ears, build, proportions and clothes: draw that elf and no one else. The sheet is exactly 6 columns and 4 rows of equal cells, one frame in each cell, the figure the same size in every cell, filling about four fifths of the cell''s height, {P} feet on the same ground line in every cell of a row. In every frame {S} is seen as in the attached picture: a three-quarter view from slightly above, the body turned towards the lower right, where {P} enemy stands. {Pc} body never turns around: in every frame {P} chest and belly face the viewer, only {P} arms reach toward the lower right; {S} never twists so far that {P} back or a shoulder blade shows, not even at the full reach of a blow, where {S} leans in and lunges instead of turning. The hands close on nothing, as if gripping. Which hand is which: {S} faces the viewer, so {P} RIGHT hand is the one on the LEFT side of the picture and {P} LEFT hand the one on the right side. The sheet holds two moves of twelve frames each, read like a book: frames 1 to 6 on the first row of the move, frames 7 to 12 on the row below. The motion is smooth and even, like the frames of a film: each frame moves only a little further than the one before it, never a jump, and the weight shows: the body leads, the arm follows, the feet set the rhythm. {Pc} stance is the same at the start and at the end of each move: frame 12 leads straight back into frame 1, {P} feet a stride apart in both, the left foot forward toward the lower right, never brought together. No motion lines, no smears, no shadow on the ground, no effects: only the figure.'

# A weapon sheet's frame: the shared start and end of every "the same sheet with only X added" prompt.
$EDIT = 'Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 24 frames, the same cells, the same {W} in the same poses pixel for pixel, the same size and position in every cell. Add only one thing: {THING} of the second attached picture'
$TAIL = 'Which hand is which: {S} faces the viewer, so {P} RIGHT hand is the one on the LEFT side of the picture and {P} LEFT hand the one on the right side. Every frame named shows it: none left empty. Change nothing else: not a pose, not a hand, not the background. Keep the background pure white.'

# The sheets. For each: its folder, its moves, the bare prompt's body, the weapons and how each move holds them.
$SHEETS = @(
  @{ FOLDER = 'swords'; TITLE = 'Sheet 1: the one-handed sword (slash and parry)'
    NOTE = 'The sword of the knight and the man-at-arms (docs/arms_and_armor.md, 4.2 and 4.4): a cut-and-thrust blade about as long as her arm, carried with a shield on the other arm. Its blow is a diagonal cut from high on her right, the blade swinging over her shoulder and down across the enemy (the German masters'' *Zornhau*, the "strike of wrath"); its defence is a **roof**: the blade raised level over her head, the edge up, catching the blow, then beating it aside (every defence an attack: the beat opens the enemy). The parry''s last four frames loop while the stance lasts (HOLD 4).'
    BARE = 'Rows 1 and 2: a one-handed diagonal sword cut, for a sword in {P} right hand and a shield on {P} left arm (neither is drawn). {Pc} left arm is the shield arm: in all twelve frames its fist is held bent in front of {P} chest at the height of {P} chin, on the right side of the picture, and it only moves with {P} body. Frame 1, guard: {P} right fist raised beside {P} right shoulder, the elbow bent and low, as if holding a sword upright and ready; knees bent, the weight even, the left foot forward. Frame 2: the right fist rising to the height of {P} ear, {P} eyes on the lower right. Frame 3: the right fist above {P} right shoulder, the elbow lifting out to the side, the weight beginning to move onto {P} back foot. Frame 4, the wind-up: the right fist high above and a little behind {P} right shoulder, the forearm beside {P} head, the elbow up, as if the blade lay back over {P} shoulder. Frame 5, the top: the right fist at its highest and furthest back, the body coiled like a spring, the back knee bent deeper, the front heel light; {P} chest still toward the viewer. Frame 6, the cut begins: the fist is STILL HIGH, above {P} right ear, only a little further forward than in frame 5: the elbow moves forward first and the fist has not yet come down; the arm is bent, NOT straight; the front foot lifting to step. Frame 7: the right fist high in front of {P} forehead, ABOVE the level of {P} eyes, the arm half straight and still bent at the elbow, coming down, the front foot coming down a short step forward. The arm is straight only from frame 8: frames 6 and 7 are the cut on its way down from above, between the top of frame 5 and the blow of frame 8, and they are clearly different from frame 8. Frame 8, the blow lands: the right arm out long to the lower right at the height of {P} chest, the body leaning in behind it, the front knee bent, the weight on the front foot. Frame 9, cutting through: the right fist drawn down and across, at the height of {P} belly in front of {O}, the arm still long, the weight still forward. Frame 10, the follow-through: the right fist low in front of {P} left hip, {P} right shoulder rolled forward, the body leaning over the front knee. Frame 11, recovering: the right fist rising back up past {P} chest toward {P} right shoulder, the weight sliding back to even, the front foot drawn back to its place. Frame 12: the right fist beside {P} right shoulder again, almost the guard of frame 1, the feet as in frame 1.

Rows 3 and 4: a parry with the sword, a guard held against a blow from the lower right, the shield on {P} left arm (neither is drawn). Frame 1, guard: exactly as frame 1 of row 1. Frame 2: {S} sees the blow coming: {P} eyes on the lower right, {P} knees bending a little, the right fist starting to lift. Frame 3: the right fist rising in front of {P} right shoulder toward {P} forehead, the elbow coming up and out; the left fist rising with it. Frame 4: the right fist rising ABOVE the top of {P} head, a little to the left side of the picture, the knuckles up, the elbow bent out to the side and the forearm level above {P} brow, as if holding a sword across over {P} head like a roof; the left fist raised in front of {P} left shoulder at the height of {P} chin. This is not a boxer''s guard: the right fist is higher than {P} head from frame 4 to frame 12, never in front of {P} face. Frame 5, the guard: both fists set, the right one high above {P} head, the arm raised, {P} knees bent, the weight even and low, braced. Frame 6, the blow lands: a jolt: the right fist pushed down a little toward {P} head, {P} knees sinking, {P} body rocked back onto the back foot. Frame 7: {S} holds against it: the right fist pushed back up, the knees straightening a little, the weight coming forward again. Frame 8, the beat: the right fist swept out to the lower right and a little down, the forearm turning, as if knocking the enemy''s blade aside. Frame 9: back into the guard of frame 5, braced, the fists in the same places. Frames 10, 11 and 12: the guard held, exactly as frame 9, only breathing: in frame 11 {P} shoulders rise a little, in frame 12 they settle again; nothing else moves.'
    REPAIR = @(
      ,@('the slash''s frame 7, the cut on its way down (the second painting went from the fist above her head, frame 7, straight to the arm out at the enemy, frame 8)',
        'Create an image, 16:9: the attached sprite sheet redrawn exactly as it is, keep the background pure white, the same 24 frames, the same cells, the same elf woman, every frame pixel for pixel the same, with ONE change: the first frame of the second row (frame 7 of the sword cut) is drawn again. In it the cut is halfway down, between the frame before it (the last frame of the first row, the right fist high above and behind her head) and the frame after it (the second frame of the second row, the right arm straight out to the lower right): her right fist (on the LEFT side of the picture) is in front of her forehead, a little above the level of her eyes and a little forward of her face, the arm half straight with the elbow bent and pointing down and forward, the forearm slanting down toward the lower right as if the blade were coming down over her head; her body leaning in a little more than in the frame before, her front foot coming down a short step forward; her left fist bent in front of her chest at the height of her chin, as in every frame of the row; her chest toward the viewer. It must look clearly between the two frames beside it: not the fist above her head, not the arm straight. Change nothing else in the sheet: not another frame, not a pose, not the background. Keep the background pure white.'))
    WEAPONS = @(
      @('short_sword', 'short_sword.png', 'the short sword: a cut-and-thrust arming sword about as long as her forearm and hand together, a cross guard and a round pommel'),
      @('undead_rusted_sword', 'undead_rusted_sword.png', 'the rusted sword: an old pitted blade, red-brown with rust, a plain cross guard'))
    HOLD = 'In BOTH moves it is held in {P} RIGHT fist only (on the left side of the picture), the blade coming out of the top of the fist, the pommel below it; {P} left fist never touches it. It is drawn IN FRONT of {O}, over {O}: never hidden behind {P} head, shoulders or body. In rows 1 and 2, the cut: frame 1, the blade upright from the fist, the point up and a little forward toward the upper right, ready, never hanging down, never across {P} body; frame 2, the same, rising with the fist; frame 3, the blade tilting back over {P} right shoulder, the point up and back; frame 4, the blade lying back behind {P} head, the point toward the upper left; frame 5, the point at its furthest back, behind {P} head toward the upper left; frame 6, the blade swinging up and over, the point straight up above the fist; frame 7, the blade swinging forward, still ABOVE the fist, the point toward the upper right like the hand of a clock at one o''clock, the edge leading down; frame 8, the blow: the blade out from the fist to the lower right, slanting a little down, the edge leading, at the height of {P} chest; frame 9, the blade slanting down to the lower right, the point at the height of {P} knee ahead of {O}; frame 10, the follow-through, the point down toward the ground ahead of {P} front foot; frame 11, the blade rising back, the point coming up toward the upper right; frame 12, upright from the fist as in frame 1. The flat of the blade faces the viewer, the point always leading the edge''s way. In rows 3 and 4, the parry: frame 1, upright as in row 1, frame 1; frames 2 and 3, still upright, rising with the fist; frame 4, the blade turned across in front of {P} forehead, nearly level, the hilt in {P} fist on the left side of the picture and the point to the right, beyond {P} left fist, slanting a little up, like a roof over {P} head, the edge up; frame 5, the roof set, a little higher; frame 6, the blade pushed down a little toward {P} head by the blow, still level; frame 7, pushed back up; frame 8, the point swept out and down to the lower right, beating the blow aside; frames 9, 10, 11 and 12, the roof again, exactly as frame 5, the same in all four.'
    SHIELD = 'It is on {P} LEFT arm (on the right side of the picture) in all 24 frames, {MOUNT}, never in {P} right hand, never on the sword arm. In rows 1 and 2, the cut: the shield covers the front of {P} left side from {P} chin to {P} hip, its face turned to the lower right, and it stays there, moving only with {P} body; {P} right arm swings over and in front of it in frames 7 to 10, never behind it. In rows 3 and 4, the parry: frames 1 and 2 as in row 1; from frame 3 the shield rises with {P} left fist to cover {P} left side from {P} brow to {P} hip, its face to the lower right, and it holds there to frame 12, jolted back a little with {P} body in frame 6.' }
)

function Fill([string]$t, $extra = @{}) {
  $s = $t
  foreach ($k in $extra.Keys) { $s = $s.Replace('{' + $k + '}', [string]$extra[$k]) }
  foreach ($k in $P.Keys) { if ($P[$k] -is [string]) { $s = $s.Replace('{' + $k + '}', $P[$k]) } }
  return $s
}
function Quote([string]$t) { ($t -split "`n" | ForEach-Object { '> ' + $_.Trim() }) -join "`n" }

$md = [System.Collections.Generic.List[string]]::new()
function L([string]$s = '') { $md.Add($s) }

L "# The 12-frame sheets: the $($P.W)'s Gemini prompts"
L
L '*Written by `figures_12_prompts.ps1` (run it again after editing it). The plan: `figures_12frame_plan.md`.*'
L
L 'Each sheet is a folder in `art_source/gemini/figures/' + $P.SET + '/12/`. Paint its **bare sheet first** and send it to'
L 'Claude; then the rest, each "the same sheet with only one thing added", with the bare sheet attached first. Attach'
L 'paths are under `art_source/gemini/figures/`. Every picture: 16:9, 6 columns by 4 rows, pure white.'
L
L '**Check every bare sheet before going on**: 24 frames; her face and skin her own; her chest toward the viewer in every'
L 'frame; her feet a stride apart in frames 1 and 12 of each move (no hop when it loops); each frame a little further than'
L 'the one before; which hand does what, as the prompt says. A weapon sheet: the weapon in every frame named, held as said,'
L 'never cut off at a row''s top (it may run on into the row above). A shield: on her left arm in all 24 frames.'

foreach ($sh in $SHEETS) {
  $dir = "$($P.SET)/12/$($sh.FOLDER)"
  L; L "## $($sh.TITLE)"
  L; L $sh.NOTE
  L; L "**The bare sheet (first)**: **``$dir/actions_bare.png``**  attach: ``refs/$($P.SET)_bare.png``"
  L; L (Quote ((Fill $GRID) + "`n" + (Fill $sh.BARE)))
  foreach ($r in $sh.REPAIR) {
    L; L "**Repair of the bare sheet**: $($r[0]). Save over **``$dir/actions_bare.png``**  attach: ``$dir/actions_bare.png`` (the current one)"
    L; L (Quote $r[1])
  }
  L; L "**What $($P.S) wears and $($P.P) hair (8)**: attach ``$dir/actions_bare.png``, then the reference named."
  foreach ($w in ($P.WORN + $P.HAIR)) {
    L; L "**``$dir/$($w[0]).png``**  attach: ``$dir/actions_bare.png``, then ``refs/$($P.SET)_$($w[0]).png``"
    L; L (Quote ((Fill $EDIT @{ THING = $w[1] }) + ', worn in all 24 frames, fitted to her body in each pose, moving with it (cloth folds and swings a little after the body; hair trails a little behind the head''s motion). ' + (Fill $TAIL)))
  }
  L; L "**The weapons ($($sh.WEAPONS.Count))**: attach ``$dir/actions_bare.png``, then the weapon's reference."
  foreach ($w in $sh.WEAPONS) {
    L; L "**``$dir/weapon-$($w[0]).png``**  attach: ``$dir/actions_bare.png``, then ``refs/$($w[1])``"
    L; L (Quote ((Fill $EDIT @{ THING = $w[2] }) + ', in all 24 frames. ' + (Fill $sh.HOLD) + ' ' + (Fill $TAIL)))
  }
  if ($sh.SHIELD) {
    L; L "**The shields (5)**: attach ``$dir/actions_bare.png``, then the shield's reference."
    foreach ($s in $SHIELDS) {
      L; L "**``$dir/shield-$($s[0]).png``**  attach: ``$dir/actions_bare.png``, then ``refs/$($s[1]).png``"
      L; L (Quote ((Fill $EDIT @{ THING = $s[2] }) + '. ' + (Fill $sh.SHIELD @{ MOUNT = (Fill $s[3]) }) + ' ' + (Fill $TAIL)))
    }
  }
}
[IO.File]::WriteAllText((Join-Path (Get-Location) $Out), ($md -join "`n") + "`n")
"lines: $($md.Count)"
