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

float signpow(float point, float power) {
	return pow(abs(point), power) * sign(point);
}

vec2 signpow(vec2 point, float power) {
	return vec2(signpow(point.x, power), signpow(point.y, power));
}

float abspow(float point, float power) {
	return pow(abs(point), power);
}

vec3 saturate(vec3 color) {
	if (color.r == color.g && color.r == color.b) {
		return vec3(1);
	}
	float mi = min(color.r, min(color.g, color.b));
	float ma = max(color.r, max(color.g, color.b));
	return (color - mi) / (ma - mi);
}

float brightness(vec3 color) {
	return length(color) / sqrt(3);
}

float saturation(vec3 color) {
	for (int i = 0; i < 2; i++) {  // bubblesorting a vector yippee
		for (int ch = 0; ch < 2; ch++) {
			float first = color[ch];
			float second = color[ch + 1];
			if (first > second) {
				color[ch] = second;
				color[ch + 1] = first;
			}
		}
	}
	return (color[2] - color[0]) - min(abs(color[1] - color[2]), abs(color[1] - color[0]));
}

float brightsat(vec3 color) {
	return brightness(color) * 2. + saturation(color);
}
