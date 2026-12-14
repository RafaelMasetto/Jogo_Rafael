extends RefCounted
## Step 21f: finds the labels in a window that name a game term (a stat, Glory, Mood, Wages... the Glossary's terms) and
## explain nothing on hover: no tooltip on the label nor on the row or button it sits in. Prose (a long text) is left
## out: it tells, it does not show a number. Used by the contracts test (the world's windows) and the battle input test.

const PROSE_LENGTH := 70
const ANCESTORS := 3


## Every label under "root" that names a term and has no tooltip, as "window: text" (shown or not, as built).
static func untipped(root: Node, window: String) -> Array:
	var out: Array = []
	var names := term_names()
	for node in root.find_children("*", "Label", true, false):
		var l: Label = node
		var text := l.text.strip_edges()
		if text == "" or text.length() > PROSE_LENGTH:
			continue
		if not _names_a_term(text, names):
			continue
		if _has_tip(l):
			continue
		out.append("%s: %s" % [window, text.replace("\n", " / ")])
	return out


## The terms' names as the player reads them, in the language shown.
static func term_names() -> Array:
	var out: Array = []
	for id in Glossary.TERMS:
		out.append(Glossary.term_name(id))
	return out


static func _names_a_term(text: String, names: Array) -> bool:
	for name in names:
		var re := RegEx.create_from_string("(?<![\\p{L}])" + Glossary._escaped(str(name)) + "(?![\\p{L}])")
		if re.search(text) != null:
			return true
	return false


## A tooltip on the label, or on the row, cell or button it sits in (a few levels up).
static func _has_tip(c: Control) -> bool:
	var node: Node = c
	for i in ANCESTORS + 1:
		if node is Control and (node as Control).tooltip_text != "":
			return true
		node = node.get_parent()
		if node == null:
			return false
	return false
