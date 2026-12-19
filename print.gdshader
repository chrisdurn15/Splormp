shader_type canvas_item;
uniform sampler2D picture : hint_screen_texture, filter_nearest, repeat_disable;
float luma(vec2 uv){
	return dot(textureLod(picture,uv,0.).rgb,vec3(.25,.65,.10));
}
void fragment(){
	vec2 grid=SCREEN_PIXEL_SIZE*2.;
	vec2 cell=floor(SCREEN_UV/grid);
	vec2 uv=(cell+.5)*grid;
	vec3 c=textureLod(picture,uv,0.).rgb;
	vec2 x=vec2(grid.x,0.), y=vec2(0.,grid.y);
	float L=luma(uv);
	float edge=max(max(luma(uv+x),luma(uv-x)),max(luma(uv+y),luma(uv-y)))-L;
	float d=mod(cell.x+cell.y,2.)-.5;
	c=floor(c*22.+.5+d*.68)/22.;
	c=mix(c,vec3(.052,.063,.127),smoothstep(.18,.34,edge)*.93);
	COLOR=vec4(c,1.);
}
