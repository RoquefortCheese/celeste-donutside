float random(vec4 point) {
	return fract(sin(dot(point, vec4(12.34, 56.78, 90.12, 34.56))) * 78901.23);
}

float random(vec3 point) {
	return random(vec4(point, 45.67));
}

float random(vec2 point) {
	return random(vec3(point, 89.01));
}

float random(float point) {
	return random(vec2(point, 23.45));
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

float noise(vec2 point, int seed, float zoom, float diffusion, int octaves) {
	return noise(vec3(point, 0), seed, zoom, diffusion, octaves);
}

float noise(float point, int seed, float zoom, float diffusion, int octaves) {
	return noise(vec2(point, 0), seed, zoom, diffusion, octaves);
}
