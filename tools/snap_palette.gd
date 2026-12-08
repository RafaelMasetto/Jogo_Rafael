extends SceneTree
## Snaps a picture's colours to the game's grimdark world palette, so art from different tools
## (PixelLab map objects, Gemini, Pixel Engine) matches the PixelLab tilesets, which are drawn
## with this same palette.
##
## Each opaque pixel becomes the nearest palette colour ("redmean" distance, close to how the
## eye judges colour); half-transparent pixels become fully opaque or fully clear.
##
## Usage (from the project folder; paths absolute or res://):
##   tools\godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/snap_palette.gd -- [--map=FROM:TO,...] [--banner] INPUT OUTPUT.png [INPUT OUTPUT.png ...]
##
## --map=FROM:TO,... swaps palette colours after snapping, in every picture of the call. The desert
## pieces use it to dull the two brightest sand tones:
##   --map=d4b46a:a8946c,b8873e:917a58
##
## --banner keeps a house banner repaintable: strongly saturated red and yellow pixels (the banner
## asked for in flat #FF0000 and #FFFF00) become marker colours instead of palette colours, a light
## and a shade of each (see BANNER_MARKERS), which WorldArt.house_icon() repaints in the house's
## colours. The palette's rust and firelight are not saturated enough to count.

## The grimdark world palette (32 colours): darks and greys, olive and moss greens, mud and peat
## browns, murky water, snow and ice, rust and dried blood, firelight.
const PALETTE := [
	"1b1a1d", "2a2a2e", "3d3e42", "55565a", "72726f", "8f8d86", "aba79c", "c9c4b6",
	"2c3326", "3a4430", "4b5638", "5e6a44", "737d52", "8a9162",
	"2f261f", "45372b", "5c4a37", "765f45", "917a58", "a8946c",
	"1f2a33", "2b3a45", "3a4d59", "4f6470", "6a7f88",
	"b9c0c4", "d6dadb",
	"4a2320", "6b2f27", "8a4232",
	"b8873e", "d4b46a",
]

## The banner markers: [red light, red shade, yellow light, yellow shade]. Keep in step with
## WorldArt.BANNER_MARKERS.
const BANNER_MARKERS := ["ff0000", "a00000", "ffff00", "a0a000"]


func _init() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var swaps := {}
	var banner := false
	while not args.is_empty() and String(args[0]).begins_with("--"):
		if args[0] == "--banner":
			args.pop_front()
			banner = true
			continue
		for pair in String(args.pop_front()).get_slice("=", 1).split(","):
			if pair.contains(":"):
				swaps[Color(pair.get_slice(":", 0)).to_rgba32()] = Color(pair.get_slice(":", 1))
	if args.size() < 2 or args.size() % 2 != 0:
		print("Usage: ... --script res://tools/snap_palette.gd -- [--map=FROM:TO,...] [--banner] INPUT OUTPUT.png [INPUT OUTPUT.png ...]")
		quit(1)
		return
	var colors: Array = PALETTE.map(func(h): return Color(h))
	for i in range(0, args.size(), 2):
		var img := Image.load_from_file(args[i])
		if img == null:
			print("Could not open ", args[i])
			quit(1)
			return
		img.convert(Image.FORMAT_RGBA8)
		var cache := {}
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				if c.a < 0.5:
					img.set_pixel(x, y, Color(0, 0, 0, 0))
					continue
				var key := c.to_rgba32()
				if not cache.has(key):
					var marker := _banner_marker(c) if banner else -1
					if marker >= 0:
						cache[key] = Color(BANNER_MARKERS[marker])
					else:
						var snapped := _nearest(c, colors)
						cache[key] = swaps.get(snapped.to_rgba32(), snapped)
				img.set_pixel(x, y, cache[key])
		img.save_png(args[i + 1])
		print("%s -> %s (%d colours in, snapped%s)" % [args[i], args[i + 1], cache.size(), ", swapped" if not swaps.is_empty() else ""])
	quit()


## The banner marker for a banner pixel (an index into BANNER_MARKERS), or -1. A banner pixel is a
## red or yellow that is either a bright light (saturated, value 0.75 and up) or a deep shade (very
## saturated). No palette colour is either, so the palette's rust and firelight never count; dark
## outlines (value under 0.3) stay outlines.
static func _banner_marker(c: Color) -> int:
	if c.v < 0.3:
		return -1
	var shade: int
	if c.v >= 0.75 and c.s >= 0.6:
		shade = 0
	elif c.s >= 0.75:
		shade = 1
	else:
		return -1
	if c.h < 0.05 or c.h > 0.9:
		return shade
	if c.h >= 0.05 and c.h < 0.2:
		return 2 + shade
	return -1


static func _nearest(c: Color, colors: Array) -> Color:
	var best: Color = colors[0]
	var best_d := INF
	for p in colors:
		var pc: Color = p
		var rmean := (c.r + pc.r) * 0.5
		var dr := c.r - pc.r
		var dg := c.g - pc.g
		var db := c.b - pc.b
		var d := (2.0 + rmean) * dr * dr + 4.0 * dg * dg + (3.0 - rmean) * db * db
		if d < best_d:
			best_d = d
			best = pc
	return best
