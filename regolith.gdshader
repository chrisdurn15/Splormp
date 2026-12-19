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
float field(vec3 p){
	vec3 i=floor(p), f=smoothstep(vec3(0.),vec3(1.),fract(p));
	vec3 x=vec3(1,0,0), y=x.zxy, z=x.yzx;
	return mix(mix(mix(hash(i),hash(i+x),f.x),mix(hash(i+y),hash(i+x+y),f.x),f.y),
		mix(mix(hash(i+z),hash(i+x+z),f.x),mix(hash(i+y+z),hash(i+x+y+z),f.x),f.y),f.z);
}
uniform bool ice;
void fragment(){
	vec3 p = floor(local*7.)/7.;
	float broad = field(p*.23+3.5);
	float grit = field(p*1.3);
	float h = broad*.75+grit*.21+hash(p)*.04;
	vec3 col = mix(base,ridge,clamp(floor((h-.24)*12.)/6.,0.,1.));
	float seam = abs(field(p*.45)+.06*grit-.54);
	if(seam<.032) col *= .56;
	if(seam<.011) col = ice ? vec3(.14,.46,.54) : vec3(.95,.16,.045);
	if(h>.67) col=mix(col,ice ? vec3(.46,.72,.82) : vec3(.63,.23,.18),.72);
	if(hash(p+1.)>.976) col*=.41;
	float height = COLOR.r*6.-2.;
	vec3 low = ice ? vec3(.022,.25,.34) : vec3(.12,.04,.066);
	vec3 high = ice ? vec3(.315,.455,.56) : vec3(.19,.115,.2);
	col=mix(col,low*(.56+h),1.-smoothstep(-1.,-.64,height));
	col=mix(col,high*(.36+h*.74),smoothstep(1.,1.5,height));
	if(height>1.24 && fract(height*1.75)<.12) col*=.64;
	ALBEDO=col;
	ROUGHNESS=1.;
}
