shader_type spatial;
render_mode unshaded;
uniform bool ice;
uniform int treatment;
uniform int look_id;
varying vec3 p;
void vertex(){p=VERTEX;}
float hash(vec3 v){
	v=fract(v*.1031);
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise3(vec3 v){
	vec3 a=floor(v),u=smoothstep(vec3(0.),vec3(1.),fract(v));
	vec3 x=vec3(1,0,0),y=x.zxy,z=x.yzx;
	return mix(mix(mix(hash(a),hash(a+x),u.x),mix(hash(a+y),hash(a+y+x),u.x),u.y),
	mix(mix(hash(a+z),hash(a+x+z),u.x),mix(hash(a+y+z),hash(a+x+y+z),u.x),u.y),u.z);
}
// Project the print onto three local planes so it follows the globe even at the poles.
float dots(vec2 plane,float radius){
	vec2 grid=vec2(plane.x+plane.y,plane.x-plane.y)*5.;
	float footprint=max(length(dFdx(grid)),length(dFdy(grid)));
	float dist=length(fract(grid)-.5);
	float aa=clamp(footprint*.55,.025,.22);
	return (1.-smoothstep(radius-aa,radius+aa,dist))*(1.-smoothstep(.25,.52,footprint));
}
float halftone(vec3 pos,float shade){
	vec3 w=pow(abs(normalize(pos)),vec3(8.));
	w/=w.x+w.y+w.z;
	float r=.10+.21*shade;
	return dot(w,vec3(dots(pos.yz,r),dots(pos.xz,r),dots(pos.xy,r)));
}
void fragment(){
	vec3 q=floor(p*12.)/12.;
	if(look_id==1 || look_id==2 || look_id==3 || look_id==4) q=p;
	float h=COLOR.r*6.-2.;
	float a=noise3(q*.28+2.);
	float b=noise3(q*1.8);
	float sun=dot(NORMAL,normalize(vec3(-.54,.71,.49)));
	float t=a*.56+b*.17+.32*sun+clamp(h*.05,-.12,.13);
	float d=mod(floor(FRAGCOORD.x/2.)+floor(FRAGCOORD.y/2.),2.);
	t+=(look_id==2?.5:d)*.035;
	vec3 deep=ice?vec3(.105,.168,.304):vec3(.16,.105,.25);
	vec3 mid=ice?vec3(.275,.53,.615):vec3(.6,.245,.33);
	vec3 top=ice?vec3(.824,.902,.86):vec3(.985,.68,.39);
	vec3 c=mix(deep,mid,clamp(floor((t-.18)*8.)/3.,0.,1.));
	c=mix(c,top,clamp(floor((t-.57)*12.)/4.,0.,1.));
	if(h<-.78) c=mix(deep,mid,.22+step(.5,b)*.17);
	float split=abs(noise3(q*.52)+b*.07-.51);
	if(split<.029) c=mix(c,deep,.6);
	if(split<.009) c=ice?vec3(.46,.82,.83):vec3(1.,.51,.18);
	if(look_id!=2 && hash(q)>.986) c*=.71;
	if(h>1. && fract(h*1.55)<.14) c*=.81;
	if(treatment>0){
		// Broad deposits and wind-scoured bands leave quiet areas around actors.
		vec3 bed=ice?vec3(.15,.265,.39):vec3(.29,.16,.25);
		vec3 dust=ice?vec3(.65,.79,.82):vec3(.89,.49,.32);
		float mass=noise3(q*.115+5.);
		float slope=dot(NORMAL,normalize(vec3(-.55,.65,.52)));
		float value=mass*.52+slope*.29+.15*b+h*.074;
		if(treatment==2){
			float stripes=sin(q.x*1.7+q.z*3.5+mass*12.+a*6.);
			value+=.095*stripes+.075*a;
			bed=ice?vec3(.185,.19,.34):vec3(.20,.13,.24);
			dust=ice?vec3(.63,.76,.94):vec3(.99,.64,.32);
		}
		if(treatment==3){
			float stripe=sin(q.x*1.7+q.z*3.5+mass*12.+a*6.);
			value+=smoothstep(.2,.74,a)*(.083*stripe+.035);
			bed=mix(bed,ice?vec3(.185,.19,.34):vec3(.20,.13,.24),.43);
			dust=mix(dust,ice?vec3(.63,.76,.94):vec3(.99,.64,.32),.43);
		}
		float level=clamp(floor(value*8.)/7.,0.,1.);
		if(look_id==1) level=smoothstep(.12,1.02,value);
		if(look_id==2){
			level=.16+.32*smoothstep(.434,.452,value)+.37*smoothstep(.661,.679,value);
			level+=.08*(b-.5);
		}
		if(look_id==3){
			level=smoothstep(.05,.92,value+.08*noise3(q*vec3(2.,5.,17.)));
			bed=ice?vec3(.21,.38,.45):vec3(.41,.17,.22);
			dust=ice?vec3(.93,.91,.71):vec3(1.,.83,.54);
		}
		if(look_id==4){
			vec3 face=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
			if(face.z<0.) face=-face;
			level=clamp(.45*value+.63*dot(face,normalize(vec3(-.68,.38,.55))),0.,1.);
			bed=ice?vec3(.05,.20,.28):vec3(.33,.08,.18);
			dust=ice?vec3(.45,.91,.82):vec3(.99,.54,.24);
		}
		if(look_id==5){
			bed=vec3(.043,.034,.14);
			dust=ice?vec3(.23,.26,.54):vec3(.55,.17,.39);
		}
		c=mix(bed,dust,level);
		if(look_id!=5 && h<-.78) c=mix(c,ice?vec3(.1,.57,.61):vec3(.38,.16,.15),.52);
		if(look_id!=2 && hash(q*2.)>.993) c*=.8;
		if(h>1.2 && slope<.45) c*=.73;
	}
	if(look_id==5){
		vec3 local=(MODEL_MATRIX*vec4(p,1.)).xyz;
		c+=vec3(.16,.78,.84)*exp(-length(local)*.94);
		if(split<.013) c+=ice?vec3(.05,.22,.42):vec3(.42,.11,.02);
	}
	if(look_id==2){
		float shade=1.-smoothstep(.16,.55,dot(c,vec3(.25,.65,.10)));
		c*=1.-.48*shade*halftone(p,shade);
	}
	ALBEDO=c;
}
