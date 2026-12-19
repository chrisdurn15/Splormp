shader_type spatial;
render_mode unshaded;
uniform vec3 sea : source_color;
uniform vec3 land : source_color;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
	vec3 q=floor(p*105.)/105.;
	float f=sin(q.x*17.+sin(q.y*21.))+cos(q.z*22.+q.y*8.)+.55*cos(dot(q,vec3(40.,32.,18.)));
	vec3 color=mix(sea,land,floor(clamp(.52+f*.22,0.,1.)*5.)*.2);
	if(sin(q.y*84.+f*1.9)>.78) color=mix(color,vec3(.72,.81,.95),.26);
	float rim=pow(1.-max(0.,dot(NORMAL,VIEW)),4.);
	ALBEDO=color*(.18+.85*max(0.,dot(NORMAL,normalize(vec3(-1.,1.,.25)))))+rim*(land+vec3(.34));
}
