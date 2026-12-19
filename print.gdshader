shader_type canvas_item;
uniform sampler2D picture : hint_screen_texture, filter_nearest, repeat_disable;
uniform int look_id;
vec3 sample_at(vec2 uv){return textureLod(picture,uv,0.).rgb;}
float gray(vec3 rgb){return dot(rgb,vec3(.25,.65,.10));}
float grain(vec2 p){return fract(52.982*fract(dot(p,vec2(.06711,.005837))));}
void fragment(){
	float size=(look_id==0 || look_id==5)?2.:(look_id==6?3.:1.);
	vec2 grid=SCREEN_PIXEL_SIZE*size;
	vec2 cell=floor(SCREEN_UV/grid);
	vec2 uv=(cell+.5)*grid;
	if(look_id==3) uv+=grid*(grain(cell)-.5)*1.6;
	vec3 c=sample_at(uv);
	vec2 x=vec2(grid.x,0.),y=vec2(0.,grid.y);
	float l=gray(c);
	float d=mod(cell.x+cell.y,2.)-.5;
	float vignette=dot(uv-.5,uv-.5);
	vec3 ink=vec3(.052,.063,.127);
	if(look_id==1 || look_id==3 || look_id==5){
		float radius=look_id==1?mix(.65,4.5,smoothstep(.18,.51,abs(uv.y-.48))):(look_id==3?1.45:2.9);
		vec3 blur=vec3(0.);
		for(int i=0;i<8;i++){
			float a=float(i)*.785398;
			blur+=sample_at(uv+grid*vec2(cos(a),sin(a))*radius)*.125;
		}
		if(look_id==1){
			c=mix(c,blur,.28+.48*smoothstep(.17,.45,abs(uv.y-.48)));
			c=pow(c,vec3(.96,1.,1.06))*(1.09-.62*vignette);
		}else if(look_id==3){
			c=mix(c,blur,.42);
			c=vec3(.98,.89,.71)*.18+c*.84+vec3((grain(cell)-.5)*.055);
		}else{
			c=(c+max(blur-.28,vec3(0.))*.86)*(1.12-vignette);
		}
	}else if(look_id!=4){
		// Scale print features with the window while retaining native scene detail.
		float scale_px = 1.0/(720.0*SCREEN_PIXEL_SIZE.y);
		float span=look_id==2?max(1.,2.35*scale_px):1.;
		float a=gray(sample_at(uv+span*x)),b=gray(sample_at(uv-span*x));
		float e=gray(sample_at(uv+span*y)),f=gray(sample_at(uv-span*y));
		float edge=max(max(a,b),max(e,f))-l;
		if(look_id==0){
			c=floor(c*22.+.5+d*.68)/22.;
			c=mix(c,ink,smoothstep(.18,.34,edge)*.93);
		}else if(look_id==2){
			// Eight directions keep diagonal strokes close to the weight of verticals.
			vec2 u=(x+y)*span*.7071, v=(x-y)*span*.7071;
			float hi=max(max(gray(sample_at(uv+u)),gray(sample_at(uv-u))),
				max(gray(sample_at(uv+v)),gray(sample_at(uv-v))));
			float stroke=smoothstep(.08,.235,max(edge,hi-l));
			float reverse=l-min(min(a,b),min(e,f));
			stroke=max(stroke,.85*smoothstep(.35,.55,reverse));
			c=mix(vec3(l),c,1.43);
			c=(c-.46)*1.16+.46;
			vec2 plate=vec2(uv.x+uv.y*0.5625,uv.x-uv.y*0.5625)*1280./9.;
			float dots=length(fract(plate)-.5);
			float shade=1.-smoothstep(.16,.55,l);
			float tone=(1.-smoothstep(.05+.21*shade,.15+.21*shade,dots))*shade;
			c=mix(c,vec3(.035,.027,.091),max(.67*tone,stroke));
		}else if(look_id==6){
			float tone=floor(clamp(l+d*.095,0.,.999)*5.)/4.;
			vec3 ramp=mix(vec3(.09,.06,.24),vec3(.24,.58,.64),min(1.,tone*2.));
			ramp=mix(ramp,vec3(1.,.95,.67),max(0.,tone*2.-1.));
			if(c.r-c.b>.16) ramp=mix(vec3(.65,.11,.26),vec3(1.,.76,.28),tone);
			if(c.g>.68 && c.g-c.r>.23) ramp=vec3(.28,.94,.92);
			if(c.b>c.g*1.45 && c.r>.35) ramp=vec3(.82,.4,.87);
			c=mix(ramp,ink,step(.26,edge));
		}else{
			float hatch=step(mod(cell.x+cell.y,5.),.5)*step(l,.52);
			hatch=max(hatch,step(mod(cell.x-cell.y,5.),.5)*step(l,.34));
			float stroke=max(smoothstep(.055,.17,max(abs(a-b),abs(e-f))),hatch*.68);
			vec3 paper=vec3(.99,.927,.76)+.055*(grain(cell)-.5);
			c=mix(ink,paper,clamp(l*1.48+.22,0.,1.));
			vec3 raw=sample_at(uv);
			if(raw.r>.8 && raw.r-raw.b>.43) c=vec3(.95,.36,.12);
			if(raw.g>.6 && raw.g-raw.r>.23) c=vec3(.13,.69,.73);
			if(raw.b>.61 && raw.b-raw.g>.18 && raw.r>.4) c=vec3(.68,.41,.86);
			c=mix(c,ink,stroke);
		}
	}
	COLOR=vec4(clamp(c,0.,1.),1.);
}
