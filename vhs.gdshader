shader_type canvas_item;
#include "functions!.gdshaderinc"

const float cr2 = 1.5;
const float wobblemag = 1.;
const float wobblefreq = 24.;
const float wobblespeed = 4.;
const float chromamag = 1.25;
const int pixheight = 96;

uniform int seed;
uniform sampler2D screen: hint_screen_texture, filter_nearest;

void fragment() {
	
	vec2 point = UV;
	
	// apply curvature
	
	vec2 cent = point * 2. - 1.;
	cent /= 0.8;
	cent *= sqrt((cr2 - 1.) / (cr2 - pow(length(cent), 2.)));
	
	float neumann = max(abs(cent.x), abs(cent.y));
	float dist = length(cent);
	
	point = (cent + 1.) / 2.;
	
	vec2 pixsize = SCREEN_PIXEL_SIZE / float(pixheight) / SCREEN_PIXEL_SIZE.y * vec2(1, 1);
	vec2 stepsize = pixsize / 3.;
	vec2 pixel = floor(point / pixsize) * pixsize;
	vec2 pixcent = pixel + pixsize / 2.;
	vec2 pixcentcent = pixcent * 2. - 1.;
	vec2 pixdisp = (point - pixcent) / (pixsize / 2.);
	
	float wobble = wobblemag * (noise(pixcent.y * wobblefreq + TIME * wobblespeed, seed, 2., 0.5, 4) * 2. - 1.);
	
	// blur and chromatic aberration
	vec3 sum = vec3(0);
	for (float dx = -stepsize.x; dx <= stepsize.x; dx += stepsize.x) {
		for (float dy = -stepsize.y; dy <= stepsize.y; dy += stepsize.y) {
			vec2 subpoint = pixcent + vec2(dx, dy) + vec2(wobble * pixsize.x, 0);
			vec3 nochromasample = texture(screen, subpoint).rgb;
			vec3 sample;
			for (int ch = 0; ch < 3; ch++) {
				vec2 chrpoint = subpoint;
				chrpoint.x += float(ch - 1) * chromamag * pixsize.x;
				sample[ch] = texture(screen, chrpoint)[ch];
			}
			if (brightsat(nochromasample) > brightsat(sample)) {
				sample = nochromasample;
			}
			sum += sample;
		}
	}
	vec3 color = sum / 9.;
	
	// fade based off of curvature
	
	color *= 1. + 0.25 * length(saturate(color) - color) / sqrt(3);
	color = clamp(color, vec3(0), vec3(1));
	
	color *= 0.75 + sqrt(1. - (pow(pixdisp.x, 6.) + pow(pixdisp.y, 6.))) * 0.25;
	
	color *= sqrt(1. - (pow(cent.x, 4.) + pow(cent.y, 4.)));
	if (neumann > 1.) {
		color = vec3(0);
	}
	
	
	COLOR.rgb = color;
	
}
