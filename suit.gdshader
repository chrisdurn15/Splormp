shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 local;
varying vec3 facing;

void vertex() {
	local = VERTEX;
	facing = MODELVIEW_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	vec3 n = normalize(facing);
	vec3 c = COLOR.rgb;
	float light = max(0., dot(n, normalize(vec3(.5,.85,.6))));
	vec3 paint = c * (.64 + .54 * light);
	// Wear is anchored to each plate. Only the blue enamel chips.
	if (c.b > .35 && c.r < .32) {
		vec3 cell = floor(local * 94.);
		float fleck = fract(sin(dot(cell,vec3(17.,71.,29.))) * 4375.);
		paint *= .96 + .08 * fleck;
		if (fleck > .984) paint = vec3(.95,.54,.26);
	}
	if (c.r > .94) paint = c;
	ALBEDO = paint;
}
