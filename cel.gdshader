shader_type spatial;
render_mode unshaded;
uniform vec3 tint : source_color = vec3(1.);
uniform bool hull;
uniform int look_id;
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
	if(look_id==1 || look_id==3){
		shade=mix(vec3(.46,.48,.67),vec3(1.18,1.08,.88),smoothstep(-.5,1.,v));
	}
	if(look_id==2) shade=v<.21?vec3(.42,.38,.65):vec3(1.2,1.14,1.);
	if(look_id==4) shade=vec3(.46,.52,.71)+max(0.,v)*.73;
	if(look_id==5) shade=vec3(.23,.30,.56)+max(0.,v)*vec3(.41,.33,.57);
	vec3 lit=c*shade;
	if(look_id==1) lit+=pow(max(0.,dot(NORMAL,normalize(vec3(-.3,.54,.78)))),16.)*.19;
	if(look_id==5 && c.r>.78 && c.g<.64) lit+=vec3(.68,.1,.01);
	if(c.g>.78 && c.r<.45) lit=mix(lit,c,.72);
	ALBEDO=clamp(lit+vec3(.026,.025,.06),vec3(.04),vec3(1.));
}
