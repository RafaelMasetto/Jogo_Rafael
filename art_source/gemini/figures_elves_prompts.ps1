# Generates art_source/gemini/figures_elves_prompts.md (step 25d, the elves). Tokens: {S} she/he, {Sc} She/He,
# {O} her/him, {P} her/his, {W} woman/man, {SET} elf_female/elf_male, {DESC} the figure's description.
param([string]$Out)

$people = @(
  @{ SET='elf_male'; S='he'; Sc='He'; O='him'; P='his'; W='man'; GUIDE='human_male/actions_bare.png'; GUIDEW='the human man';
     DESC='a tall, lean elf man, bald, with long pointed ears swept back, warm tanned skin, a narrow face with high cheekbones and a calm, hard look, long wiry arms and long legs, wearing only a dark grey loincloth';
     HAIR=@(@('hair-hair-1-long-pale-blond','long pale blond hair'),@('hair-hair-2-black-side-braids','black hair in braids at the sides'),@('hair-hair-3-silver-ponytail','silver hair tied in a ponytail'),@('hair-hair-4-short-copper','short copper hair')) },
  @{ SET='elf_female'; S='she'; Sc='She'; O='her'; P='her'; W='woman'; GUIDE='human_female/actions_bare.png'; GUIDEW='the human woman';
     DESC='a tall, slender elf woman, bald, with long pointed ears swept back, pale ivory skin with a faint pink warmth, a narrow face with high cheekbones and large eyes, long thin arms and long legs, wearing only a plain dark grey cloth top and dark grey briefs';
     HAIR=@(@('hair-hair-1-long-silver','long silver hair'),@('hair-hair-2-golden-braid','a long golden braid'),@('hair-hair-3-black-topknot','black hair tied in a topknot'),@('hair-hair-4-wavy-auburn','wavy auburn hair')) }
)

$EDIT = 'Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same elf {W} in the same poses pixel for pixel, the same size and position in every cell.'
$TAIL = 'Change nothing else. Keep the background pure white.'
$HAND = 'Which hand is which: {S} faces the viewer, so {P} RIGHT hand is the one on the LEFT side of the picture. The fist on the right side of the picture, bent in front of {P} chest, is {P} LEFT hand: it stays empty in every frame and never touches the weapon.'

$BARE_A = 'Create an image, 16:9, keep the background pure white: a sprite sheet of pixel-art animation frames for a 2D tactical game, of the figure in the first attached picture: {DESC}; crisp pixel art with a dark outline. Take from the FIRST picture only, and exactly: the figure''s face, skin colour, ears, build, proportions and clothes: draw that elf and no one else. Take from the SECOND picture only: the picture size, exactly 6 columns and 5 rows of equal cells, the figure''s size in its cell, the view, and the poses of rows 4 and 5; never its face, skin, hair or body, which belong to another person. In every frame the elf is seen as in the first picture: a three-quarter view from slightly above, the body turned towards the lower right, the same size, the feet on the same ground line in every cell of a row. The hands close on nothing, as if gripping. The body never turns around: in every frame {P} chest and belly face the viewer as in the first picture, only the arms reach toward the lower right; {S} never twists so far that {P} back or a shoulder blade shows, not even at the full reach of a blow or a stab, where {S} leans in and lunges instead of turning. Which hand is which: {S} faces the viewer, so {P} RIGHT hand is the one on the LEFT side of the picture. Row 1, a one-handed overhead blow, for a weapon in the right hand and a shield on the left arm (neither is drawn). {P_c} left arm is the guard arm: in all six frames of the row its fist is held bent in front of {P} chest, on the right side of the picture, and it barely moves. Frame 1, guard: the right fist raised in front of {P} right shoulder, the elbow bent and low, as if holding a weapon upright and ready; knees bent, the weight even. Frame 2, the wind-up: the right fist lifted high above and behind {P} right shoulder, the elbow up beside {P} head, the body turning a little away, the weight on the back foot. Frame 3, the swing: the right fist coming down and forward in front of {P} face, the front foot stepping forward. Frame 4, the blow: the right arm out long to the lower right at waist height, the body leaning in, the front knee bent, the weight on the front foot. Frame 5, the follow-through: the right fist low in front of {P} front thigh, the body still leaning forward. Frame 6, back on guard, exactly as frame 1. Row 2, a one-handed stab with a short blade: frame 1, ready: the right fist at {P} right hip; frame 2, drawn back: the right fist behind {P} right hip, the body turning, the weight on the back foot; frames 3 and 4, the stab: the right fist driven straight forward to the lower right, the arm fully out, the body leaning into it; frame 5, the right fist pulled straight back to {P} RIGHT hip, on the far side of {P} body from {P} left arm, never across {P} chest or belly; frame 6, ready as in frame 1. {P_c} left fist stays bent in front of {P} chest through the whole row. Row 3, a two-handed overhead chop toward the lower right, one smooth arc from high behind {O} to low in front of {O}, both fists always together, one just above the other, on one long grip as if it were a big axe handle. Frame 1, guard: fists together at {P} belly, forearms level, the grip pointing up and forward to the lower right. Frame 2, the lift: fists raised to the front of {P} right shoulder, elbows bent. Frame 3, top of the wind-up: fists high above {P} head, arms stretched up and a little back, body leaning back, weight on the back foot. Frame 4, halfway down: fists in front of {P} face, coming down and forward toward the lower right. Frame 5, the blow: fists swept down in front of {O} to waist height toward the lower right, body leaning forward, front knee bent. Frame 6, recover: fists back at {P} belly as in frame 1. From frame 3 to frame 5 the fists only ever move down and forward, never back to the left. Row 4, a bow shot, and row 5, a death (struck, staggering back, falling, landing on the back, lying still): copy these two rows'' poses from the second picture, frame for frame, with the elf of the first picture. Flat pure white background, no shadow, no ground, no text, no grid lines. Keep the background pure white.'

$WORN = @(
  @('top-gambeson','the quilted gambeson that {S} wears in the second attached picture, in every frame, following {P} body as it moves'),
  @('bottoms-wool-trousers','the wool trousers that {S} wears in the second attached picture, in every frame, following {P} legs as they move'),
  @('shoes-leather-boots','the leather boots that {S} wears in the second attached picture, in every frame, following {P} feet as they move'),
  @('head-hood','the hood that {S} wears in the second attached picture, in every frame, following {P} head as it moves'))

# One-handed blows, row 1: [art, name, the part that leads, extra]
$AXE = 'How an axe is drawn: its blade sticks out from ONE side of the haft, at the top end, and the sharp edge is the blade''s far side. In every frame the blade is on the side of the haft that faces the enemy or the way the weapon is moving: forward to the right in frames 1, 3 and 4, up in frame 2, down at the ground in frame 5; never toward {P} own head or body.'
$EDGE = 'The cutting edge always faces the way the weapon is moving or the enemy: forward to the right in frames 1, 3 and 4, up in frame 2, down at the ground in frame 5; never back toward {O}.'
$ONE = @(
  @('short_sword','the short sword','the blade','The flat of the blade faces the viewer, its point always leading.'),
  @('hand_axe','the hand axe','the axe head',$AXE),
  @('cleaver','the cleaver','the broad blade',$EDGE),
  @('club','the wooden club','the thick end',''),
  @('hammer','the war hammer','the hammer head','Its flat striking face always leads, toward the right in frames 1, 3 and 4.'),
  @('undead_flanged_mace','the rusted flanged mace','the flanged head',''),
  @('orc_cleaver','the crude black-iron orc cleaver','the broad blade',$EDGE),
  @('orc_axe','the crude orc axe','the axe head',$AXE),
  @('orc_spiked_club','the orc spiked club','the spiked end',''),
  @('undead_rusted_sword','the rusted old sword','the blade','The flat of the blade faces the viewer, its point always leading.'))
$ROW1 = 'Add only one thing: {NAME} of the second attached picture, held in {P} RIGHT fist only, in row 1 only (the one-handed blow), placed frame by frame like this. Frame 1, guard: {P} right fist is raised in front of {P} right shoulder, as in the first picture, and the weapon is held UP from it, {PART} above the fist, pointing up and a little forward toward the upper right, ready to strike; never hanging down, never lying across {P} body, never pointing back behind {O}. Frame 2, the wind-up: {P} fist high above and behind {P} right shoulder, {PART} up and back behind {P} head. Frame 3, the swing: {P} fist forward at the height of {P} face, and {PART} still ABOVE the fist, pointing up and forward toward the upper right, like the hand of a clock at one o''clock, just starting to come down; NOT yet pointing down or level: it only points down in frame 5. Frame 4, the blow: {P} arm out to the lower right, {PART} at the end of it, out to the right at waist height. Frame 5, the follow-through: {PART} low in front of {O}, pointing down at the ground ahead of {P} front foot. Frame 6, back on guard, exactly as frame 1. {EXTRA} {HAND} Rows 2 to 5 stay exactly as they are, with nothing added.'
$FLAIL = 'Add only one thing: the flail of the second attached picture, held in {P} RIGHT fist only, in row 1 only (the one-handed blow), placed frame by frame like this. The spiked ball hangs on a short chain from the top of the handle. Frame 1, guard: {P} right fist raised in front of {P} right shoulder, the handle pointing straight up from it, the ball hanging on its chain beside the top of the handle, close to {P} head on the right; never hanging down by {P} leg. Frame 2, the wind-up: the fist high above and behind {P} right shoulder, the handle up, the ball swung up and hanging just above and behind {P} head, close to it: never out to the left side of the picture beyond {P} shoulder. Frame 3, the swing: the ball flying forward at the end of its chain toward the right, in front of {P} face. Frame 4, the blow: the ball out low at the lower right, the chain taut. Frame 5, the follow-through: the ball low on the ground ahead of {P} front foot. Frame 6, back on guard, exactly as frame 1. {HAND} Rows 2 to 5 stay exactly as they are, with nothing added.'
$STAB = @(
  @('dagger','the dagger','It is SMALL: the whole of it, grip and blade, no longer than {P} forearm. Frame 1, ready: {P} right fist low at {P} right hip, on the left side of the picture, the blade held LEVEL at the height of {P} hips and pointing straight to the right, in front of {P} thigh. Frame 2, drawn back: the fist behind {P} right hip, the blade still level and still pointing to the right, partly hidden by {P} hip. Frames 3 and 4, the stab: at the end of {P} straight right arm, the blade pointing straight out to the right, in line with {P} arm. Frame 5, pulled back: exactly as frame 1. Frame 6, ready: exactly as frame 1. In every frame of row 2 the blade points to the right side of the picture, level: never backward to the left, never up, never down, never across {P} body.'),
  @('goblin_shiv','the goblin shiv','It is SMALL: the whole of it, grip and blade, no longer than {P} forearm. Frame 1, ready: {P} right fist low at {P} right hip, on the left side of the picture, the blade held LEVEL at the height of {P} hips and pointing straight to the right, in front of {P} thigh. Frame 2, drawn back: the fist behind {P} right hip, the blade still level and still pointing to the right, partly hidden by {P} hip. Frames 3 and 4, the stab: at the end of {P} straight right arm, the blade pointing straight out to the right, in line with {P} arm. Frame 5, pulled back: exactly as frame 1. Frame 6, ready: exactly as frame 1. In every frame of row 2 the blade points to the right side of the picture, level: never backward to the left, never up, never down, never across {P} body.'),
  @('goblin_sickle','the goblin sickle','Its hooked blade always curves forward, its sharp inner edge facing the right side of the picture where the enemy is, never back toward {O}. Frame 1, ready: the fist at {P} right hip, the hook forward to the lower right; frame 2, drawn back behind {P} hip, the hook still forward; frames 3 and 4, at the end of {P} straight right arm, the hook reaching out to the right; frame 5, pulled back to {P} hip; frame 6, as frame 1.'))
$ROW2 = 'Add only one thing: {NAME} of the second attached picture, held in {P} RIGHT fist only, in row 2 only (the one-handed stab). {BODY} {HAND} Rows 1, 3, 4 and 5 stay exactly as they are, with nothing added.'
$SWING_AXE = 'How an axe is drawn: its blade sticks out from ONE side of the haft, at the top end, and the sharp edge is the blade''s far side, away from the haft. In every frame the blade sticks out on the side of the haft that faces the enemy or the way the axe is moving, never toward {P} own body or head. Frame 1, the haft upright in front of {O}, the head at the top, the blade sticking out to the RIGHT of the haft, the edge facing right; frame 2, lifted to {P} right shoulder, the head above {P} head, the blade on the right-hand side of the haft, the edge facing right; frame 3, high above {P} head and slanting back: the blade sticks UP from the haft, the edge toward the sky, never hanging down toward {P} head; frame 4, coming down in front of {O}, the head forward and level with {P} head, the edge facing forward to the right; frame 5, swung down to the lower right, the haft slanting from {P} fists down to the right, the head low beside {P} front foot, the blade on the LOWER side of the haft, the edge facing down at the ground ahead of {O}, as if it had just bitten into a log at {P} feet; frame 6, upright in front of {O} again as in frame 1.'
$TWO = @(
  @('greatsword','the greatsword','gripped in both {P} fists together, only in row 3 (the two-handed chop). The blade always points away from {P} fists, up or toward the right side of the picture where the enemy is, never back across {P} own body to the left. Frame 1, upright in front of {O}, the point up; frame 2, lifted straight up beside {P} right shoulder, the point up; frame 3, high above {P} head, slanting back, the point up and back; frame 4, chopping down in front of {O}, {P} fists out in front of {P} chest and the blade still ABOVE them, slanting up and forward toward the upper right, like the hand of a clock at one or two o''clock, the edge cutting downward: a chop halfway down, NOT level, NOT pointing straight at the enemy (that would be a thrust, which this is not); frame 5, swung down to the lower right, the point low beside {P} front foot; frame 6, upright in front of {O} again as in frame 1. The weapon is long: where it reaches past the top edge of row 3, keep drawing it whole over the white space of row 2 above, never cut off at the edge of the cell and never shortened; row 2 stays exactly as it is. Rows 1, 2, 4 and 5 stay exactly as they are, with no greatsword.'),
  @('war_axe','the two-handed war axe','gripped in both {P} fists together, only in row 3 (the two-handed chop). {SWING_AXE} The weapon is long: where it reaches past the top edge of row 3, keep drawing it whole over the white space of row 2 above, never cut off at the edge of the cell and never shortened; row 2 stays exactly as it is. Rows 1, 2, 4 and 5 stay exactly as they are, with no axe.'),
  @('shortbow','the short bow','held upright in {P} left fist, only in row 4 (the bow shot), its string drawn back to {P} cheek by {P} right hand and released, in each of its six frames. Rows 1, 2, 3 and 5 stay exactly as they are, with no bow.'),
  @('orc_horn_bow','the orc horn bow','held upright in {P} left fist, only in row 4 (the bow shot), its string drawn back to {P} cheek by {P} right hand and released, in each of its six frames. Rows 1, 2, 3 and 5 stay exactly as they are, with no bow.'),
  @('goblin_bow','the goblin bow','held upright in {P} left fist, only in row 4 (the bow shot), its string drawn back to {P} cheek by {P} right hand and released, in each of its six frames. Rows 1, 2, 3 and 5 stay exactly as they are, with no bow.'),
  @('crossbow','the crossbow','only in row 4 (the shot), held level and aimed to the lower right, its stock in {P} left fist and its butt drawn back to {P} cheek by {P} right hand, which pulls the trigger, in each of its six frames. Rows 1, 2, 3 and 5 stay exactly as they are, with no crossbow.'))
$SHIELDS = @(
  @('wooden','wooden_shield','the round wooden shield','strapped on {P} LEFT forearm'),
  @('heater','heater_shield','the heater shield','strapped on {P} LEFT forearm'),
  @('tower','tower_shield','the tall tower shield','strapped on {P} LEFT forearm'),
  @('reinforced','reinforced_shield','the reinforced shield','strapped on {P} LEFT forearm'),
  @('buckler','buckler_shield','the small round buckler','held by its grip in {P} LEFT fist'))
$SHIELD_A = 'Add only one thing: {NAME} of the second attached picture, {MOUNT}, in rows 1 and 2 only. {P_c} left arm is the guard arm: in every frame of both rows its fist is held bent in front of {P} chest, on the right side of the picture, and it barely moves; the shield is on it, in front of {P} left side at chest height, its face turned to the lower right, in nearly the same place in all twelve frames. {P_c} right arm is the weapon arm: it swings in row 1 and stabs in row 2; it stays bare and empty in every frame. The shield NEVER travels with the right arm and never comes down to meet it: in frames 3, 4 and 5 of each row, where the right arm swings or reaches out to the lower right, the shield stays back on {P} left arm at {P} chest, and the right fist and forearm pass IN FRONT of it, in plain sight, never hidden behind it, never touching it, so that nobody could think {P} right hand holds it. Rows 3, 4 and 5 stay exactly as they are, with no shield.'

$BARE_C = 'Create an image, 16:9, keep the background pure white: a sprite sheet of pixel-art animation frames for a 2D tactical game, of the figure in the first attached picture: {DESC}; crisp pixel art with a dark outline. Take from the FIRST picture only, and exactly: the figure''s face, skin colour, ears, build and clothes. Take from the SECOND picture, {P} first sheet of actions, only: the picture size, exactly 6 columns and 5 rows of equal cells, one frame in each, the figure''s size in its cell and the view (a three-quarter view from slightly above, the body turned towards the lower right, the feet on the same ground line in every cell of a row); not its poses. These are the moves of a spear or a long weapon. The body never turns around: in every frame of every row {P} chest and belly face the viewer as in the first picture (the three-quarter view from the front), only the arms and the weapon reach toward the lower right; {S} never twists so far that {P} back or a shoulder blade shows, not even at the full reach of a thrust, where {S} leans in and lunges instead of turning. The hands close on nothing, as if gripping a shaft. In rows 1, 2, 4 and 5 both hands are on one long shaft, the left hand in front of the right, a forearm''s length apart; row 3 is the only row with one hand on the weapon. Which hand is which: {S} faces the viewer, so {P} RIGHT hand is the one on the LEFT side of the picture and {P} LEFT hand the one on the right side. Row 1, a two-handed thrust with a long spear, toward the lower right: frame 1, guard: both fists low at {P} right hip, apart on one level shaft that points forward to the lower right at waist height, the left fist in front, the right fist behind at the hip; frame 2, drawn back: both fists pulled back together along that same line, the right fist behind {P} right hip, the weight on the back foot; frame 3, the drive: both fists pushed forward together along the line, the front foot stepping forward; frame 4, the hit: both arms extended forward to the lower right, the left arm almost straight, the right fist close behind the left one on the same line at {P} chest, BOTH fists up at chest height, the right fist NOT dropped to {P} hip, the full weight on the front foot; frame 5, both fists pulled back TOGETHER along the same line, still on one level line, the left fist in front of {P} belly and the right fist at {P} right hip, never one fist up at the chest while the other is down; frame 6, guard as frame 1. The shaft keeps ONE angle through the whole row, level at waist height and pointing to the lower right: from frame to frame it only slides back and forward along its own line, like a piston, and its head never swings up toward the sky or down toward the ground. In all six frames both fists grip one invisible shaft: a straight ruler laid through the two fists points to the lower right, and both fists sit on it, never crossing, never one above {P} head, never one fist free. Row 2, a polearm''s long cut, diagonal, from high on {P} right down to the lower right, the hands apart on the long shaft the whole time, the right fist near its end, the left a forearm''s length up it: frame 1, guard as in row 1; frame 2, both fists lifted high above {P} right shoulder, the right fist behind {P} head, the left in front of it and higher; frame 3, the left fist pulled down and forward, the right fist pushed up and over, the body turning to the lower right; frame 4, the hit: both arms long in front of {O}, the left fist at the lower right at waist height, the right fist at {P} chest, the front knee bent; frame 5, both fists low beside {P} front knee, the back bent forward; frame 6, back to guard. Row 3, a one-handed overhand spear thrust over a shield, as in a shield wall, toward the lower right; only {P} RIGHT hand holds the unseen short spear, {P} LEFT arm carries an unseen shield. The left arm: in all six frames its fist is raised, bent, in front of {P} left shoulder at chin height, the forearm across the front of {P} chest, and it barely moves. The right arm holds the spear overhand, the fist above {P} right shoulder, the knuckles up, the elbow raised out to the side. Frame 1, guard: the right fist just above and beside {P} right shoulder; knees bent. Frame 2, drawn back: the right fist pulled back beside {P} ear, the weight on the back foot. Frame 3, the hit: the RIGHT arm, the one that starts on the LEFT side of the picture, reaches straight out to the lower right at shoulder height, passing above the left fist, the body turned and leaning in so that the right shoulder comes forward, the front knee bent; the LEFT fist stays raised at the left shoulder on the right side of the picture and is NEVER the arm that reaches out (it holds the shield). Frame 4, the hit held: EXACTLY the same pose as frame 3, the right arm still straight out at shoulder height; never crouching, never pulling the fist back to the chest. Frame 5, pulled back: the right fist back above {P} right shoulder as in frame 1. Frame 6, guard as frame 1. In this row the right fist is always at or above {P} shoulder, never at {P} hip, never below {P} left fist. Row 4, hook and pull: frame 1, both fists raised high and forward, as if a hooked polearm reached out; frame 2, reached out high to the lower right, arms stretched; frame 3, the fists brought down as if the hook came down over something; frame 4, caught: the arms locked, leaning back; frame 5, pulling back hard, the back foot braced, the body low; frame 6, back to guard. Row 5, bracing for a charge: frame 1, guard as in row 1; frame 2, dropping onto {P} right knee; frame 3, both fists low and apart as if setting a long spear''s butt in the ground behind {P} back foot, the unseen point angled up to the lower right at chest height; frames 4 to 6, held there, kneeling, the hands tight. Flat pure white background, no shadow, no ground, no text, no grid lines. Keep the background pure white.'
# Sheet C's poses are painted in two steps (2026-12-17): the elf man's first bare sheet C let a fist drift off the shaft in
# row 1 (frames 4 and 5), and every spear came out one-handed there. Holding a real pole, Gemini keeps both fists on it.
$GUIDE_C = $BARE_C.Replace('The hands close on nothing, as if gripping a shaft.', 'In THIS sheet {S} truly holds a plain training staff in every frame: a straight, thin, pale wooden pole with no head and no point, about as long as {S} is tall, drawn whole and unbroken; {P} fists close around it, so the pole shows exactly where they are. In rows 1, 2, 4 and 5 BOTH fists grip the pole in every frame, never one fist off it; in row 3, the only one-handed row, it is a shorter staff in {P} right fist alone, held overhand.')
$FROM_GUIDE = 'Create an image, 16:9: the attached sprite sheet (the first picture) redrawn exactly as it is, keep the background pure white, the same 30 frames, the same cells, the same elf {W} in the same poses pixel for pixel, the same size and position in every cell, {P} fists in exactly the same places, still closed as if gripping. Take away only one thing: the plain wooden staff, in every frame where it is; where it was, draw the white background, or the part of {P} body or loincloth it hid. Nothing else moves: not a fist, not an arm, not a foot. The face and skin stay those of the second attached picture. Keep the background pure white.'
$SPEARS = @(
  @('spear','spear.png','the spear','a long two-handed war spear like it but longer, with a broad steel head','the spear and the war spear'),
  @('goblin_spear','goblin_spear.png','the goblin spear','a long goblin polearm like it but longer','the goblin spear and the goblin polearms'),
  @('undead_old_spear','undead_old_spear.png','the old rusted spear','a long old rusted polearm like it but longer','the old spear and the undead polearms'))
$SPEAR_C = 'Add only one thing: {NAME} of the second attached picture, in rows 1, 3 and 5 only. In rows 1 and 5 it is {LONG}, held in BOTH {P} fists. In row 1 (the two-handed thrust) {P} left fist holds the shaft in front and {P} right fist behind, a forearm''s length apart, and the whole weapon lies on the line of {P} two fists, the head forward to the lower right beyond {P} left fist, the butt behind {P} right fist, out past {P} right hip: in frame 1 the head at waist height in front of {O}; in frame 2 drawn back; in frames 3 and 4 driven forward, the head far out to the right at chest height; in frame 5 drawn back; in frame 6 as frame 1. In all six frames of row 1 the weapon lies at the same angle, level at waist height: it only slides back and forward along its own line, its head never tilting up or down. The shaft never bends, never crosses {P} body upward, never leaves either hand. In row 5 (bracing) the butt is set on the ground behind {P} back foot and the head points up to the lower right at chest height, both hands on the shaft. In row 3 (the one-handed thrust over a shield) it is SHORT, about as long as {S} is tall, held in {P} RIGHT fist only, overhand, the knuckles up, the shaft along the top of {P} forearm, gripped a little behind its middle. The spear is in all six frames of row 3, frames 3 and 4 above all: there {P} right arm is straight out at shoulder height and the spear is in that fist, almost all of it in front of the fist, the head far out to the right; never an empty fist. In frames 1, 2, 5 and 6 the head points forward and a little down to the lower right, out beyond {P} left fist, and the butt sticks out behind {P} fist, up and to the left. In row 3 the spear is drawn IN FRONT of {O}, over {O}: no part of it is ever hidden behind {P} head, shoulders or body, and it never goes near {P} hips or legs. {P_c} left fist, raised in front of {P} left shoulder, never touches it: that hand holds the shield. Which hand is which: {S} faces the viewer, so {P} RIGHT hand is the one on the LEFT side of the picture. Count the frames: in rows 1, 3 and 5 all six frames show the weapon, eighteen in all, none left empty-handed, frame 5 included. Rows 2 and 4 stay exactly as they are, with nothing added.'
$SHIELD_C = 'Add only one thing: {NAME} of the second attached picture, {MOUNT}, in row 3 only (the overhand spear thrust). {P_c} left arm is the shield arm: in every frame of row 3 its fist is raised in front of {P} left shoulder, on the right side of the picture, and it barely moves; the shield is on it, covering the front of {P} left side from {P} chin down, its face turned to the lower right, its top rim just below {P} chin, in the same place in all six frames. {P_c} right arm, raised above {P} right shoulder on the left side of the picture, stays bare and empty; in frames 3 and 4 it reaches out to the right ABOVE the shield''s top rim, in front of it, never behind it. The shield never moves to {P} right arm. Rows 1, 2, 4 and 5 stay exactly as they are, with no shield.'

function Fill([string]$t, $p) {
  $t = $t.Replace('{SWING_AXE}', $SWING_AXE).Replace('{HAND}', $HAND)
  $t.Replace('{DESC}', $p.DESC).Replace('{Sc}', $p.Sc).Replace('{S}', $p.S).Replace('{O}', $p.O).Replace('{P_c}', ($p.P.Substring(0,1).ToUpper() + $p.P.Substring(1))).Replace('{P}', $p.P).Replace('{W}', $p.W).Replace('{SET}', $p.SET)
}
function Edit([string]$body, $p) { '> ' + (Fill "$EDIT $body $TAIL" $p) -replace '\s+', ' ' }

$md = New-Object System.Collections.Generic.List[string]
function L([string]$s = '') { $md.Add($s) }

L '# The elves'' actions: prompts ready to paste (step 25d, 2026-12-17)'
L
L 'Every sheet of the elf man and the elf woman, in the order to paint them: for each, its file name, the pictures to attach'
L 'and the text to paste, ready as it is. Their references were made on 2026-12-17 (`tools/figure_refs.gd elf_male elf_female`:'
L '`refs/elf_*.png`). This file is written by `figures_elves_prompts.ps1` beside it (one template per kind of sheet,'
L 'so every prompt says the same things the same way): to change a prompt, change the script and run it again'
L '(`art_source\gemini\figures_elves_prompts.ps1 -Out art_source\gemini\figures_elves_prompts.md`); for the next sets, copy it and change the people.'
L
L '**How to paint each one:** a new Gemini chat, Hydrogen, thinking on High; attach the pictures in the order given; paste the'
L 'text. Save it under `art_source/gemini/figures/` at the path given (PNG or JPEG, any name ending; save a redo over the old'
L 'file). Paths in the attach lines are under `art_source/gemini/figures/`. Claude bakes and checks them (`tools/import_figure_actions.gd`).'
L
L '**What is new since the dwarves** (the owner''s asks of 2026-12-16 and 2026-12-17; `docs/weapon_motions.md`, *For the next set*):'
L
L '- **The face and skin come from the elf''s own reference only.** The bare sheets say which picture gives what: the dwarf'
L '  woman''s sheet A, painted with the dwarf man''s sheet as the pose guide, took his face and skin.'
L '- **Row 1 is a real one-handed blow**, painted from a description: the guard is the weapon fist raised at the shoulder, the'
L '  weapon held up and ready, never hanging point-down; every weapon is placed frame by frame (an axe''s blade on the side of'
L '  the haft that leads).'
L '- **Row 2 is the blade''s stab only** (dagger, shiv, sickle). The spears thrust on **sheet C** (row 3, overhand over a'
L '  shield; rows 1 and 5 two-handed), with every worn thing painted again on it.'
L '- **The shields** stay on the left arm while the right arm swings or stabs past them, in plain sight.'
L
L '**Look closely at each bare sheet before going on** (every other sheet attaches it):'
L '- sheet A: in row 1, frames 1 and 6, the right fist raised at the shoulder; the left fist still in front of the chest in'
L '  all of row 1; in row 2, frame 5, the right fist back at the hip, never across the chest; in row 3, from frame 3 to 5,'
L '  the fists only move down and forward; and the face and skin those of the reference, not of the pose guide;'
L '- sheet C (painted in two steps: a pose guide holding a plain staff, then the same sheet with the staff taken away): in rows'
L '  1, 2, 4 and 5 of the guide both fists on the staff in every frame, in row 1 on one straight line to the lower right; in'
L '  the bare sheet the staff gone and no fist moved; in row 3 the right fist above the shoulder in'
L '  every frame and frame 4 the same as frame 3 (the dwarf woman''s crouched).'
L '- both sheets: the chest toward the viewer in every frame, never the back or a shoulder blade (the elf man twisted round'
L '  at the full reach of his thrusts, and the clips flicked between his front and his back); in sheet C, row 1, the shaft at'
L '  one angle in every frame, only sliding back and forward.'
L 'If one is wrong, ask again in a new chat; after three tries, tell Claude (a bad frame can be left out or shown twice in code).'
L
L 'Per elf: sheet A, 35 sheets (the bare one, 8 worn things and hair looks, 21 weapons, 5 shields); sheet C, 18 (the pose guide,'
L 'the bare one, the same 8, the 3 spear pictures, 5 shields). **106 in all.** Paint the elf man first, both sheets; then the elf woman.'
L
L '**The elf man''s sheet C is to paint again** (2026-12-17): his first bare sheet C held the fists apart in row 1, frames 4 and 5,'
L 'and every spear came out one-handed there. Paint his pose guide, then his bare sheet C from it, then his 16 other sheet C'
L 'pictures again (the 8 worn things and hair looks, the 3 spears, the 5 shields), over the new bare one.'

$n = 1
foreach ($p in $people) {
  $who = Fill 'the elf {W}' $p
  L; L "## $n. The elf $($p.W) (52 sheets)"; $n++
  L; L '### Sheet A'
  L; L "**The bare sheet (first)**: **``$($p.SET)/actions_bare.png``**  attach: ``refs/$($p.SET)_bare.png``, then ``$($p.GUIDE)`` (only for the cells, and the bow and death poses of rows 4 and 5)"
  L; L ('> ' + ((Fill $BARE_A $p) -replace '\s+', ' '))
  L; L "**What $($p.S) wears and $($p.P) hair (8)**: attach ``$($p.SET)/actions_bare.png``, then the reference named."
  foreach ($w in $WORN) {
    L; L "**``$($p.SET)/$($w[0]).png``**  attach: ``$($p.SET)/actions_bare.png``, then ``refs/$($p.SET)_$($w[0]).png``"
    L; L (Edit "Add only one thing: $($w[1])." $p)
  }
  foreach ($h in $p.HAIR) {
    L; L "**``$($p.SET)/$($h[0]).png``**  attach: ``$($p.SET)/actions_bare.png``, then ``refs/$($p.SET)_$($h[0]).png``"
    L; L (Edit "Add only one thing: {P} hair as in the second attached picture ($($h[1])), in every frame, following {P} head as it moves, the hair swinging with {O}." $p)
  }
  L; L "**$((Fill '{P}' $p).Substring(0,1).ToUpper() + (Fill '{P}' $p).Substring(1)) weapons (21)**: attach ``$($p.SET)/actions_bare.png``, then the weapon's reference. Row 1, the one-handed blow (11):"
  foreach ($w in $ONE) {
    L; L "**``$($p.SET)/weapon-$($w[0]).png``**  attach: ``$($p.SET)/actions_bare.png``, then ``refs/$($w[0]).png``"
    L; L (Edit ($ROW1.Replace('{NAME}', $w[1]).Replace('{PART}', $w[2]).Replace('{EXTRA}', $w[3])) $p)
  }
  L; L "**``$($p.SET)/weapon-flail.png``**  attach: ``$($p.SET)/actions_bare.png``, then ``refs/flail.png``"
  L; L (Edit $FLAIL $p)
  L; L 'Row 2, the blade''s stab (3):'
  foreach ($w in $STAB) {
    L; L "**``$($p.SET)/weapon-$($w[0]).png``**  attach: ``$($p.SET)/actions_bare.png``, then ``refs/$($w[0]).png``"
    L; L (Edit ($ROW2.Replace('{NAME}', $w[1]).Replace('{BODY}', $w[2])) $p)
  }
  L; L 'Rows 3 and 4 (6), and the bearded axe in rows 1 and 3 (1):'
  foreach ($w in $TWO) {
    L; L "**``$($p.SET)/weapon-$($w[0]).png``**  attach: ``$($p.SET)/actions_bare.png``, then ``refs/$($w[0]).png``"
    L; L (Edit "Add only one thing: $($w[1]) of the second attached picture, $($w[2])" $p)
  }
  $bearded = 'Add only one thing: the rusted bearded axe of the second attached picture, in rows 1 and 3 only. In row 1 (the one-handed blow) it is in {P} RIGHT fist only. ' + $ROW1.Substring($ROW1.IndexOf('Frame 1, guard')).Replace('{PART}', 'the axe head').Replace('{EXTRA}', $AXE).Replace(' Rows 2 to 5 stay exactly as they are, with nothing added.', '') + ' In row 3 (the two-handed chop) it is gripped in both {P} fists together. {SWING_AXE} Rows 2, 4 and 5 stay exactly as they are, with no axe.'
  L; L "**``$($p.SET)/weapon-undead_bearded_axe.png``**  attach: ``$($p.SET)/actions_bare.png``, then ``refs/undead_bearded_axe.png``"
  L; L (Edit $bearded $p)
  L; L "**$((Fill '{P}' $p).Substring(0,1).ToUpper() + (Fill '{P}' $p).Substring(1)) shields (5)**: attach ``$($p.SET)/actions_bare.png``, then the shield's reference."
  foreach ($s in $SHIELDS) {
    L; L "**``$($p.SET)/shield-$($s[0]).png``**  attach: ``$($p.SET)/actions_bare.png``, then ``refs/$($s[1]).png``"
    L; L (Edit ($SHIELD_A.Replace('{NAME}', $s[2]).Replace('{MOUNT}', $s[3])) $p)
  }
  L; L '### Sheet C (the spears and polearms; in the folder `c/`)'
  L; L "**The pose guide for sheet C (first)**: **``guides/$($p.SET)_c.png``** (in ``art_source/gemini/figures/guides/``, never in ``$($p.SET)/``: the bake would take it for a layer)  attach: ``refs/$($p.SET)_bare.png``, then ``$($p.SET)/actions_bare.png`` ($($p.P) sheet A, only for the cells and the size). Check that both fists hold the staff in every frame of rows 1, 2, 4 and 5."
  L; L ('> ' + ((Fill $GUIDE_C $p) -replace '\s+', ' '))
  L; L "**The bare sheet C (second)**: **``$($p.SET)/c/actions_bare.png``**  attach: ``guides/$($p.SET)_c.png``, then ``refs/$($p.SET)_bare.png``. Check that the staff is gone and no fist moved."
  L; L ('> ' + ((Fill $FROM_GUIDE $p) -replace '\s+', ' '))
  L; L "**What $($p.S) wears and $($p.P) hair on sheet C (8)**: the same 8 as on sheet A, saved in ``c/`` under the same names, with ``$($p.SET)/c/actions_bare.png`` attached first and the reference second:"
  foreach ($w in $WORN) {
    L; L "**``$($p.SET)/c/$($w[0]).png``**  attach: ``$($p.SET)/c/actions_bare.png``, then ``refs/$($p.SET)_$($w[0]).png``"
    L; L (Edit "Add only one thing: $($w[1])." $p)
  }
  foreach ($h in $p.HAIR) {
    L; L "**``$($p.SET)/c/$($h[0]).png``**  attach: ``$($p.SET)/c/actions_bare.png``, then ``refs/$($p.SET)_$($h[0]).png``"
    L; L (Edit "Add only one thing: {P} hair as in the second attached picture ($($h[1])), in every frame, following {P} head as it moves, the hair swinging with {O}." $p)
  }
  L; L 'The three spear pictures on sheet C (rows 1, 3 and 5):'
  foreach ($s in $SPEARS) {
    L; L "**``$($p.SET)/c/weapon-$($s[0]).png``** ($($s[4]))  attach: ``$($p.SET)/c/actions_bare.png``, then ``refs/$($s[1])``"
    L; L (Edit ($SPEAR_C.Replace('{NAME}', $s[2]).Replace('{LONG}', $s[3])) $p)
  }
  L; L "$((Fill '{P}' $p).Substring(0,1).ToUpper() + (Fill '{P}' $p).Substring(1)) shields on sheet C (row 3 only):"
  foreach ($s in $SHIELDS) {
    L; L "**``$($p.SET)/c/shield-$($s[0]).png``**  attach: ``$($p.SET)/c/actions_bare.png``, then ``refs/$($s[1]).png``"
    L; L (Edit ($SHIELD_C.Replace('{NAME}', $s[2]).Replace('{MOUNT}', $s[3])) $p)
  }
}
L
L 'When an elf''s sheets are in, Claude bakes them (`tools/import_figure_actions.gd elf_male`), tests them and shows what the'
L 'battle draws. The next sets after the elves: the winged, then the orcs, goblins and the undead (the same way).'
[IO.File]::WriteAllText($Out, ([string]::Join("`n", $md) + "`n"), (New-Object Text.UTF8Encoding $false))
"lines: $($md.Count)"
