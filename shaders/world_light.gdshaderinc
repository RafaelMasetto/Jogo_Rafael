// The light of the world map's one land (step 41b), shared by the ground (world_ground.gdshader) and by all that stands on it (world_pieces.gdshader):
// one height lies under everything, so whole flanks are bright or dark together, the crest is flecked with old snow, valleys are deep and far summits pale.
// The numbers are those that looked right in tools/world_map_layout.py.

uniform sampler2D relief : filter_linear, repeat_disable;  // r: the height, smoothed; g: the ridges; b: how far up the range; a: which wood grows here
uniform sampler2D lands : filter_nearest, repeat_disable;  // r: the land (LandPainter.lands), one pixel a tile
uniform sampler2D cloud : filter_linear, repeat_enable;    // seamless noise, two of them
uniform sampler2D winter : filter_linear, repeat_disable;  // r: 1 where winter's snow lies on temperate land, one pixel a tile
uniform vec2 map_size;                                     // in pixels

float grain(vec2 p) {
	vec2 q = floor(p);
	return fract(sin(dot(q, vec2(12.9898, 78.233))) * 43758.5453);
}

float swell(vec2 p, float tiles, float shift) {  // -1 to 1, with swells this many tiles wide
	return texture(cloud, p / (tiles * 32.0 * 8.0) + vec2(shift * 0.37, shift * 0.61)).r * 2.0 - 1.0;
}

// A smooth value cut into a few flat steps with a ragged edge, so a tint stays pixel art.
float steps(float v, float n, float g) {
	return floor(clamp(v + (g - 0.5) * 0.5 / n, 0.0, 0.999) * n) / (n - 1.0);
}

int land_at(vec2 p, float ragged) {
	vec2 off = vec2(swell(p, 2.0, 3.0), swell(p, 2.0, 7.0)) * 34.0 + (vec2(grain(p + 3.0), grain(p + 11.0)) - 0.5) * 22.0;
	return int(texture(lands, (p + off * ragged) / map_size).r * 255.0 + 0.5);
}

float snow_on(vec2 p) {  // whether winter's snow lies here: 0 or 1, ragged at its line
	return step(0.5, texture(winter, p / map_size).r + swell(p, 1.5, 5.0) * 0.28 + (grain(p + 5.0) - 0.5) * 0.3);
}

vec3 lit(vec3 c, vec2 p, int land, float rock) {
	vec2 uv = p / map_size;
	vec4 r = texture(relief, uv);
	vec2 e = vec2(5.0, 0.0);
	float sx = (texture(relief, (p + e.xy) / map_size).r - texture(relief, (p - e.xy) / map_size).r) * 10.9;
	float sy = (texture(relief, (p + e.yx) / map_size).r - texture(relief, (p - e.yx) / map_size).r) * 10.9;
	float slope = clamp((sx * 0.8 + sy * 0.6) / sqrt(1.0 + sx * sx + sy * sy), -1.0, 1.0);
	float g = grain(p);
	c *= 0.74 + 0.52 * steps(slope * 0.5 + 0.5, 11.0, g);
	float bright = (c.r + c.g + c.b) / 3.0;
	float old_snow = clamp((r.r - 0.82) * 1.6, 0.0, 0.30) * (land == 5 ? 0.0 : (land == 4 ? 0.4 : 1.0)) * rock;
	if (bright > 0.5 && g < old_snow) {
		c = c * 0.35 + vec3(0.808, 0.827, 0.839) * 0.65;
	}
	float haze = steps(clamp((r.r - 0.75) * 1.6, 0.0, 1.0), 5.0, g) * 0.14 * rock;
	c = mix(c, land == 5 ? vec3(0.74, 0.62, 0.52) : vec3(0.69, 0.714, 0.73), haze);
	float hollow = steps(clamp((0.62 - r.g) * 1.6, 0.0, 1.0) * clamp((r.b - 0.45) * 2.4, 0.0, 1.0), 5.0, g) * 0.28 * rock;
	return mix(c, land == 5 ? vec3(0.23, 0.13, 0.11) : vec3(0.133, 0.157, 0.212), hollow);
}
