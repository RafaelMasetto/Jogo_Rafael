class_name PlacePictures
extends RefCounted
## The painted pictures of the places you enter (step 14b): a wide strip at the top of the settlement window
## (by kind and region), the tavern, the market or a castle's quartermaster, the encounter with each faction's
## warband, each kind of lair, and the company's end. Painted by the owner in Gemini
## (art_source/gemini/places_prompts.md), cut by tools/cut_places.ps1 into 1080x360 strips (3:1).
##
## A place whose picture is not painted yet shows none: its window looks as it did before.

const DIR := "res://assets/illustrations/places/"
## The events' pictures (step 15f), cut the same way (tools/cut_places.ps1 -Set events), named after the event.
const EVENT_DIR := "res://assets/illustrations/events/"
## The strips' shape: windows show them whole (3:1), or a slimmer band of their middle.
const ASPECT := 3.0
## WorldState.Region, in order, as the pictures name them.
const REGIONS := ["heartlands", "north", "west", "east", "south", "desert"]


## The picture's path for a name ("town_north", "tavern"...; in EVENT_DIR an event's id), or "" if it is not
## painted yet.
static func path(picture: String, dir := DIR) -> String:
	var p := dir + picture + ".jpg"
	return p if ResourceLoader.exists(p) else ""


static func settlement(town: Town) -> String:
	return "%s_%s" % [town.kind, REGIONS[clampi(town.region, 0, REGIONS.size() - 1)]]


## A picture in this settlement's region ("tavern_north", 2026-12-24), or the plain one while the region's is not painted.
static func regional(picture: String, town: Town) -> String:
	var own := "%s_%s" % [picture, REGIONS[clampi(town.region, 0, REGIONS.size() - 1)]]
	return own if path(own) != "" else picture


static func encounter(party: EnemyParty) -> String:
	return "encounter_" + party.faction


static func lair(the_lair: Lair) -> String:
	return "lair_" + the_lair.kind


## The market window's picture: a castle's quartermaster, else its region's market.
## Step 42b: an arms shop's own, once painted.
static func market(town: Town, shop := "") -> String:
	if shop != "" and path("place_" + shop) != "":
		return "place_" + shop
	return "quartermaster" if town.kind == "castle" else regional("market", town)


## The picture as a control of this size, covering it (a slimmer box shows the middle band), or null if it is
## not painted yet. Painted, so it is filtered smoothly, not as pixel art.
static func strip(picture: String, size: Vector2, dir := DIR) -> TextureRect:
	var p := path(picture, dir)
	if p == "":
		return null
	var rect := TextureRect.new()
	rect.name = "Picture_" + picture
	rect.texture = load(p)
	rect.custom_minimum_size = size
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	rect.clip_contents = true
	return rect
