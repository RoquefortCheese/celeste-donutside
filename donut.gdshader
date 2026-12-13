shader_type spatial;

const float nzoom = 2.;
const float ndiffusion = 0.875;
const int noctaves = 16;

varying vec3 fragpoint;

float random(vec4 point) {
	return fract(sin(dot(point, vec4(19.82, 32.09, 41.51, 24.65))) * 96185.49);
}

float noise(vec3 point, int seed, float zoom, float diffusion, int octaves) {
	float total = 0.;
	float maxtot = 0.;
	for (int octave = 0; octave < octaves; octave++) {
		float fourseed = float(octave + seed * octaves);
		vec3 sampoint = point * pow(zoom, float(octave));
		vec3 cornpoint = floor(sampoint);
		float avg = 0.;
		float maxsum = 0.;
		for (int dx = 0; dx < 2; dx++) {
			for (int dy = 0; dy < 2; dy++) {
				for (int dz = 0; dz < 2; dz++) {
					vec3 newpoint = cornpoint + vec3(float(dx), float(dy), float(dz));
					vec3 disp = abs(newpoint - sampoint);
					float antidist = pow(1. - max(disp.x, max(disp.y, disp.z)), 4.);
					avg += random(vec4(newpoint, fourseed)) * antidist;
					maxsum += antidist;
				}
			}
		}
		float scaling = pow(diffusion, float(octave));
		total += avg / maxsum * scaling;
		maxtot += scaling;
	}
	return total / maxtot;
}

void vertex() {
	fragpoint = VERTEX;
}

void fragment() {
	// vec3 point = (INV_VIEW_MATRIX * vec4(VERTEX, 1.)).xyz;
	vec3 point = fragpoint;
	ALBEDO.r = noise(point, 0, nzoom, ndiffusion, noctaves);
	ALBEDO.g = noise(point, 1, nzoom, ndiffusion, noctaves);
	ALBEDO.b = 1.;
}
