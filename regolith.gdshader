shader_type spatial;
uniform vec3 base : source_color;
uniform vec3 ridge : source_color;
varying vec3 local;
void vertex(){ local = VERTEX; }
float hash(vec3 p){
	p = fract(p * .1031);
	p += dot(p,p.yzx + 33.33);
	return fract((p.x+p.y)*p.z);
}
void fragment(){
	vec3 p = floor(local*5.)*.2;
	float t = sin(p.x*1.5+p.z*.9)+cos(p.z*2.3-p.y*.8)+sin(p.y*2.+p.x*.7);
	float a = floor(3.+t+hash(p)*.9)*.12;
	ALBEDO = mix(base,ridge,a);
	if(hash(p+1.)>.975) ALBEDO *= .64;
	ROUGHNESS = 1.;
}
