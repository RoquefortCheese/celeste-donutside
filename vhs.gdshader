shader_type canvas_item;
#include "functions!.gdshaderinc"

uniform sampler2D screen: hint_screen_texture;

void fragment() {
	vec2 point = UV;
	point.x += 0.006 * (noise(point.y * 48. + TIME * 4., 0, 2., 0.5, 4) * 2. - 1.);
	vec3 sum = vec3(0);
	for (float dx = -0.004; dx <= 0.004; dx += 0.002) {
		for (float dy = -0.004; dy <= 0.004; dy += 0.002) {
			vec2 subpoint = point + vec2(dx, dy);
			vec3 sample;
			for (int ch = 0; ch < 3; ch++) {
				vec2 chrpoint = subpoint;
				chrpoint.x += float(ch - 1) * 0.008;
				sample[ch] = texture(screen, chrpoint)[ch];
			}
			// sample *= pow((cos(subpoint.y * TAU * 32.) + 1.) * 0.5, 0.5);
			sum += sample;
		}
	}
	COLOR.rgb = sum / 25.;
}
