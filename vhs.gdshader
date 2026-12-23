shader_type canvas_item;
#include "functions!.gdshaderinc"

const float cr2 = 1.5;
const float zoom = 0.8;
const float wobblemag = 1.;
const float wobblefreq = 24.;
const float wobblespeed = 4.;
const float chromamag = 1.25;
const int pixheight = 64;

uniform bool warpon;
uniform bool fadeon;
uniform bool zoomon;
uniform bool pixelon;
uniform bool lineson;
uniform bool wobbleon;
uniform bool chromaon;
uniform bool bluron;
uniform bool saturon;

uniform int seed;
uniform sampler2D screen: hint_screen_texture, filter_nearest;

void fragment() {
	
	vec2 point = UV;
	
	vec2 cent = point * 2. - 1.;
	if (zoomon) cent /= zoom;
	if (warpon) cent *= sqrt((cr2 - 1.) / (cr2 - pow(length(cent), 2.)));
	
	float neumann = max(abs(cent.x), abs(cent.y));
	float dist = length(cent);
	
	point = (cent + 1.) / 2.;
	
	vec2 pixsize = SCREEN_PIXEL_SIZE / float(pixheight) / SCREEN_PIXEL_SIZE.y * vec2(1, 1);
	vec2 stepsize = bluron ? pixsize / 3. : vec2(0);
	vec2 pixel = pixelon ? floor(point / pixsize) * pixsize : point;
	vec2 pixcent = pixelon ? pixel + pixsize / 2. : point;
	vec2 pixcentcent = pixcent * 2. - 1.;
	vec2 pixdisp = (point - pixcent) / (pixsize / 2.);
	
	float wobble = wobbleon ? wobblemag * (noise(pixcent.y * wobblefreq + TIME * wobblespeed, seed, 2., 0.5, 4) * 2. - 1.) : 0.;
	
	vec3 sum = vec3(0);
	for (int dx = -1; dx <= 1; dx++) {
		for (int dy = -1; dy <= 1; dy++) {
			vec2 subpoint = pixcent + vec2(float(dx), float(dy)) * stepsize + vec2(wobble * pixsize.x, 0);
			vec3 nochromasample = texture(screen, subpoint).rgb;
			vec3 sample;
			for (int ch = 0; ch < 3; ch++) {
				vec2 chrpoint = subpoint;
				if (chromaon) chrpoint.x += float(ch - 1) * chromamag * pixsize.x;
				sample[ch] = texture(screen, chrpoint)[ch];
			}
			sum += sample;
		}
	}
	vec3 color = sum / 9.;
	
	if (saturon) {
		color *= 1. + 0.25 * length(saturate(color) - color) / sqrt(3);
		color = clamp(color, vec3(0), vec3(1));
	}
	
	if (lineson) color *= 0.75 + sqrt(1. - (pow(pixdisp.x, 6.) + pow(pixdisp.y, 6.))) * 0.25;
	
	if (fadeon) color *= sqrt(1. - (pow(cent.x, 4.) + pow(cent.y, 4.)));
	if (neumann > 1.) {
		color = vec3(0);
	}
	
	COLOR.rgb = color;
	
}
