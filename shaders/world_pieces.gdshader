shader_type canvas_item;
render_mode unshaded;
// What stands on the world map (step 41b): the painted pieces, in the land's one light, white on top where winter's snow lies. A black piece is a shadow.
#include "res://shaders/world_light.gdshaderinc"

uniform sampler2D fields : filter_linear, repeat_disable;

varying vec2 at;
varying vec4 tint;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	tint = COLOR;
}

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	if (t.a < 0.5) {
		discard;
	}
	if (tint.r + tint.g + tint.b < 0.01) {
		COLOR = vec4(0.055, 0.063, 0.102, tint.a);
	} else {
		vec2 p = floor(at) + 0.5;
		int land = land_at(p, 0.0);
		vec3 c = t.rgb * tint.rgb;
		if (land != 5 && snow_on(p) > 0.5) {
			// Snow lies on whatever faces the sky: under an open pixel, and on what the light falls on.
			float above = min(texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a, texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y * 2.0)).a);
			float bright = (c.r + c.g + c.b) / 3.0;
			if (above < 0.5) {
				c = vec3(0.80, 0.84, 0.88);
			} else {
				c = mix(c, vec3(0.76, 0.80, 0.85), 0.80 * steps(clamp((bright - 0.12) * 2.3, 0.0, 1.0), 4.0, grain(p + 7.0)));
			}
		}
		float rock = clamp(texture(fields, p / map_size).r + 0.6, 0.0, 1.0);
		COLOR = vec4(clamp(lit(c, p, land, rock), 0.0, 1.0), 1.0);
	}
}
