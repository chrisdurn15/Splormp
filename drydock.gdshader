shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 p;
varying vec3 normal_view;

#include "res://enamel.gdshaderinc"
void vertex(){
	p=VERTEX;
	normal_view=MODELVIEW_NORMAL_MATRIX*NORMAL;
}
void fragment(){
	vec3 n=normalize(normal_view);
	float v=dot(n,normalize(vec3(.47,.85,.55)));
	vec3 color=pow(COLOR.rgb,vec3(.454545));
	vec3 a=abs(p);
	vec3 d=vec3(.5,.5,a.z>.502 ? 1. : .5)-a;
	float seam=min(max(d.x,d.y),min(max(d.x,d.z),max(d.y,d.z)));
	color=enamel(color,p,seam);
	vec3 light=mix(vec3(.54,.59,.77),vec3(1.23,1.22,1.26),smoothstep(-.42,.98,v));
	vec3 lit=color*light;
	if(COLOR.r>.97) lit=vec3(1.,.75,.28);
	ALBEDO=lit;
}
