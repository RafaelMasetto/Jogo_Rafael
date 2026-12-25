shader_type canvas_item;
render_mode unshaded;
// The world map's ground (step 41b): each land's own earth, laid over one another through ragged edges, then the ways and the water. See LandPainter.
#include "res://shaders/world_light.gdshaderinc"

uniform sampler2D fields : filter_linear, repeat_disable;   // how many tiles inside: r the mountains, g the woods, b the lakes, a the hills
uniform sampler2D fens : filter_linear, repeat_disable;     // the same: the swamps
uniform sampler2D ways : filter_linear, repeat_disable;     // the same: r the rivers, g the roads and tracks, b the tracks alone
uniform sampler2D grounds : filter_nearest, repeat_disable; // tools/cut_world_map.py, GROUNDS
uniform bool river_ice;                                     // the North's rivers, in winter

const int CELL = 200;
const int ROCK = 6;
const int FLOOR = 7;
const int LEAF = 8;
const int WATER = 10;
const int CRACKED = 9;
const int ICE = 11;
const int MUD = 12;
const int BOG = 13;

vec3 soil(int row, vec2 p) {
	ivec2 q = ivec2(p);
	return texelFetch(grounds, ivec2(q.x % CELL, q.y % CELL + row * CELL), 0).rgb;
}

// Whether a ground whose field is `f` lies here, breaking up into specks over `soft` tiles instead of ending in a line.
bool lies(float f, float soft, vec2 p, float g) {
	return f + (g - 0.5) * 2.0 * soft * (0.35 + 0.65 * (swell(p, 0.5, soft * 9.0) * 0.5 + 0.5)) > 0.0;
}

void fragment() {
	vec2 p = floor(UV * map_size) + 0.5;
	vec2 uv = p / map_size;
	float g = grain(p);
	vec4 f = texture(fields, uv);
	vec3 way = texture(ways, uv).rgb;
	int land = land_at(p, 1.0);
	bool white = snow_on(p) > 0.5 && land != 1 && land != 5;
	bool cold = white || land == 1;
	float fen = texture(fens, uv).r;
	float lake = f.b + swell(p, 0.7, 1.0) * 0.12;
	float river = way.r + swell(p, 0.6, 2.0) * 0.07;
	float water = max(lake, river);

	// The open land is not one colour: dry on its swells, dark in its hollows, darker toward the high ground and by the water.
	float dry = steps(swell(p, 7.0, 0.2) * 0.6 + swell(p, 2.6, 0.4) * 0.3 + 0.45, 4.0, g);
	float heath = steps(clamp(0.55 + f.r * 0.24 + swell(p, 3.6, 0.6) * 0.35, 0.0, 1.0), 4.0, g);
	float damp = steps(clamp(1.05 + max(water * 0.75, fen * 0.9) + swell(p, 2.0, 0.8) * 0.2, 0.0, 1.0), 4.0, g);
	vec3 c = white ? soil(1, p) : soil(land, p);
	if (cold) {
		c *= 0.93 + 0.07 * dry;
		c *= 1.0 - 0.07 * heath;
	} else {
		c = c * (1.0 + 0.10 * (dry - 0.4)) + vec3(0.05, 0.02, -0.02) * dry * (land == 0 || land == 2 ? 1.0 : 0.3);
		c = c * (1.0 - 0.13 * heath) + vec3(0.06, 0.016, 0.0) * heath;
		c = c * (1.0 - 0.20 * damp) + vec3(-0.02, 0.0, 0.008) * damp;
	}

	// Woods: the shade they throw at their foot, then their floor.
	vec3 open = c;
	if (lies(f.g + 0.40, 0.35, p, g)) {
		c *= cold ? 0.88 : 0.82;
	}
	if (lies(f.g + 0.02, 0.22, p, g)) {
		if (land == 5) {
			c = open * 0.80;
		} else if (cold) {
			c = g < 0.35 ? soil(FLOOR, p) * 1.3 : soil(1, p) * 0.72;
		} else {
			c = texture(relief, uv).a > 0.1 ? soil(LEAF, p) * 0.8 : soil(FLOOR, p);
		}
	}
	// Up to the range the turf thins and breaks into stones before it is rock.
	float climb = steps(clamp((f.r + 1.1) / 1.2, 0.0, 1.0), 5.0, g);
	vec3 stone = land == 1 ? vec3(0.52, 0.55, 0.60) : (land == 3 ? vec3(0.37, 0.35, 0.25) : (land == 4 ? vec3(0.60, 0.55, 0.46) : (land == 5 ? vec3(0.62, 0.38, 0.25) : vec3(0.44, 0.42, 0.41))));
	if (white) {
		stone = mix(stone, vec3(0.66, 0.70, 0.74), 0.5);
	}
	c = mix(c, stone, 0.32 * climb);
	vec3 rough = soil(ROCK, p) * 0.55 + stone * 0.46;
	if (lies(f.r + 0.30, 0.80, p, g)) {
		c = rough * 0.93;
	}
	if (lies(f.r - 0.05, 0.30, p, g)) {
		c = rough;
	}

	// Swamps: a rim of black mud, then tussocks and dark water; half frozen in the snow.
	vec3 mud = soil(MUD, p);
	if (lies(fen + 0.16, 0.22, p, g)) {
		c = cold ? mix(mud, vec3(0.50, 0.56, 0.62), 0.6) : mud * 0.72;
	}
	if (lies(fen, 0.14, p, g)) {
		vec3 bog = soil(BOG, p);
		if (cold) {
			// Its water is ice, its tussocks stand white out of it.
			float wet = step((bog.r + bog.g + bog.b) / 3.0, 0.20);
			bog = mix(mix(soil(1, p) * 0.86, bog, 0.22), soil(ICE, p) * 1.25 + vec3(0.07, 0.09, 0.10), wet);
		}
		c = bog;
	}

	// Water: a wet bank, a dark lip, then the water, darker where it is deep; ice in the snow.
	vec3 bank = cold ? mix(mud, vec3(0.55, 0.60, 0.66), 0.55) : (land == 5 ? mix(mud, vec3(0.62, 0.50, 0.34), 0.5) : mud);
	// Here and there a lake's shore opens into a beach: shingle, or sand in the dry lands.
	float beach = clamp(swell(p, 3.4, 8.0) * 1.7 - 0.25, 0.0, 1.0) * step(f.g, 0.0) * step(fen, -0.1);
	if (beach > 0.0 && lies(lake + 0.10 + 0.34 * beach, 0.12, p, g)) {
		vec3 strand = land == 5 || land == 3 ? soil(5, p) * 0.94 : (land == 4 ? soil(5, p) * vec3(1.02, 0.96, 0.90) : mix(mud * 1.25, vec3(0.50, 0.49, 0.45), 0.55));
		strand *= g < 0.10 ? 0.82 : (g > 0.93 ? 1.12 : 1.0);
		c = cold ? mix(strand, vec3(0.70, 0.74, 0.78), 0.7) : strand;
	}
	if (lies(water + 0.13, 0.10, p, g)) {
		c = beach > 0.35 && lake > river ? c * 0.80 : bank * 0.82;
	}
	bool frozen = lake >= river ? cold : (river_ice && land == 1);
	if (water > -0.03) {
		float deep = steps(clamp(water * 0.75, 0.0, 1.0), 4.0, g);
		vec3 w = frozen ? soil(ICE, p) * 1.35 + vec3(0.10, 0.12, 0.13) : soil(WATER, p) * (1.28 - 0.42 * deep);
		c = water > 0.0 ? w : w * 0.6;
		// The water's edge catches the light: broken strokes of it a little way out.
		if (!frozen && water > 0.05 && water < 0.13 && mod(p.y, 3.0) < 1.0 && swell(vec2(p.x, p.y * 3.0), 0.7, 6.0) > 0.05) {
			c += 0.10;
		}
	} else {
		// Roads and tracks: ruts at their edges, trodden earth between.
		float road = way.g + swell(p, 0.5, 4.0) * 0.05;
		vec3 trod = land == 5 ? mix(mud, vec3(0.50, 0.36, 0.22), 0.45) : (land == 4 || land == 3 ? mix(mud, vec3(0.36, 0.26, 0.17), 0.35) : mud);
		if (lies(road + 0.055, 0.05, p, g)) {
			c = trod * 0.70;
		}
		if (lies(road, 0.03, p, g)) {
			c = trod * 1.14;
			float worn = swell(p, 1.2, 9.0);
			if (way.b > way.g - 0.02) {
				// A village track: two thin ruts, and grass left between them where fewer carts go.
				if (road > 0.115 && worn > -0.25 && !cold) {
					c = mix(open, trod, 0.35);
				}
			} else if (land == 4 && !white && worn > -0.45) {
				// The South's roads are the old empire's: worn flagstones, gone where the carts have broken them.
				c = soil(CRACKED, p * 1.4) * vec3(0.78, 0.72, 0.62);
			} else if (road > 0.085 && road < 0.145 && worn > -0.5) {
				c = trod * (g < 0.75 ? 0.80 : 0.95);  // the wheels' two ruts
			} else if (g > 0.965) {
				c = trod * 1.4;  // a pebble
			}
			if (cold && g < 0.16) {
				c = vec3(0.62, 0.66, 0.70);
			}
		}
	}
	float rock = clamp(f.r + 0.6, 0.0, 1.0);
	COLOR = vec4(clamp(lit(c, p, land, rock), 0.0, 1.0), 1.0);
}
