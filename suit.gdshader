shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://enamel.gdshaderinc"
uniform bool from_blender;
varying vec3 local;
varying vec3 facing;

void vertex() {
	local = VERTEX;
	facing = MODELVIEW_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	vec3 n = normalize(facing);
	vec3 c = from_blender ? pow(COLOR.rgb,vec3(1./2.2)) : COLOR.rgb;
	float light = max(0., dot(n, normalize(vec3(.5,.85,.6))));
	// The chamfered edges carry a wear mask in UV.x.
	vec3 paint = enamel(c,local*2.,UV.x) * (.72 + .49 * light);
	if (c.r > .94) paint = c;
	ALBEDO = paint;
}
