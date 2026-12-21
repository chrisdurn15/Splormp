float noise3(vec3 p0) {
	vec3 i=floor(p0);
	vec3 t=smoothstep(vec3(0.),vec3(1.),fract(p0));
	vec4 a=dot(i,vec3(1.,57.,113.))+vec4(0.,1.,57.,58.);
	vec4 f=mix(fract(sin(a)*4387.1),fract(sin(a+113.)*4387.1),t.z);
	return mix(mix(f.x,f.y,t.x),mix(f.z,f.w,t.x),t.y);
}
vec3 enamel(vec3 color, vec3 coord, float seam) {
	float grain=noise3(coord*vec3(49.,76.,65.));
	float wash=noise3(coord*14.);
	if(color.b>.38 && color.b>color.r*1.25){
		color*=.86+.16*wash+.17*grain;
		float wear=(grain*.7+wash*.3)+.47*(1.-smoothstep(.012,.065,seam));
		color=mix(color,vec3(.91,.54,.32),smoothstep(.885,.935,wear));
	}
	return color;
}
