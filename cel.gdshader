shader_type spatial;
render_mode unshaded;
uniform vec3 tint : source_color = vec3(1.);
uniform bool hull;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
	vec3 c=hull?tint:COLOR.rgb;
	float v=dot(NORMAL,normalize(vec3(-.58,.76,.43)));
	float f=step(.04,v)*.23+step(.43,v)*.28+step(.8,v)*.12;
	vec3 shade=mix(vec3(.44,.46,.64),vec3(1.15,1.09,.94),f*1.56);
	if(hull){
		vec3 tile=floor(pos*2.);
		if(mod(abs(tile.x),13.)==10. && abs(pos.x)>3.) c*=.55;
		if(abs(pos.x)>6. && abs(pos.z)<1.3) c=mod(tile.x+tile.z,4.)<2. ? vec3(1.,.68,.13) : vec3(.1,.12,.19);
		if(mod(tile.x+3.*tile.z,19.)==0.) c*=.87;
	}
	vec3 lit=c*shade;
	if(c.g>.78 && c.r<.45) lit=mix(lit,c,.72);
	ALBEDO=clamp(lit+vec3(.026,.025,.06),vec3(.04),vec3(1.));
}
