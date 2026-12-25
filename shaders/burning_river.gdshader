shader_type canvas_item;
// Step 46a: the burning river under the Kalinov bridge, in the board's own pixels (32 to a tile), flowing down the board: dark crust, seams of fire, sparks.
uniform vec2 tiles = vec2(12.0, 6.0);
uniform vec2 from = vec2(0.0);

float dot2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(dot2(i), dot2(i + vec2(1.0, 0.0)), f.x), mix(dot2(i + vec2(0.0, 1.0)), dot2(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = floor((UV * tiles + from) * 32.0) / 32.0;
	float t = floor(TIME * 8.0) / 8.0;
	vec2 q = p + vec2(0.35 * noise(p * 0.8 + vec2(0.0, -t * 0.25)), -t * 0.32);
	float crust = noise(q * 1.1) * 0.62 + noise(q * 2.9 + 7.0) * 0.38;
	float seam = 1.0 - abs(crust - 0.5) * 7.5;
	vec3 c = vec3(0.12, 0.05, 0.05);
	c = seam > 0.05 ? vec3(0.30, 0.07, 0.04) : c;
	c = seam > 0.38 ? vec3(0.58, 0.14, 0.04) : c;
	c = seam > 0.66 ? vec3(0.86, 0.36, 0.08) : c;
	c = seam > 0.88 ? vec3(0.98, 0.70, 0.28) : c;
	vec2 cell = floor(p * 32.0);
	float spark = dot2(cell + floor(t * 2.0));
	c = spark > 0.9985 ? vec3(1.0, 0.92, 0.6) : c;
	COLOR = vec4(c, 1.0);
}
