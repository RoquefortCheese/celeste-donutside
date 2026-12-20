shader_type spatial;
#include "functions!.gdshaderinc"

uniform sampler2D john;

const float nzoom = 2.;
const float ndiffusion = 0.875;
const int noctaves = 8;

varying vec3 fragpoint;



void vertex() {
	fragpoint = VERTEX;
}

void fragment() {
	// vec3 point = (INV_VIEW_MATRIX * vec4(VERTEX, 1.)).xyz;
	vec3 point = fragpoint;
	ALBEDO.r = noise(point, 0, nzoom, ndiffusion, noctaves);
	ALBEDO.g = noise(point, 1, nzoom, ndiffusion, noctaves);
	ALBEDO.b = 1.;
	// ALBEDO *= 0.5 + length(texture(john, UV * 8.)) / sqrt(3) * 0.5;
}
