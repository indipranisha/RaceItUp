shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, skip_vertex_transform;
// Analytic hot steel fragments. Project the head and the trailing edge into
// view space to get a short exposure streak even in the rear-view mirror.
uniform float age;
uniform float seed;
uniform float slip;
uniform vec3 source;
varying float heat;
varying float variation;
float random(float n){
	return fract(sin(n*127.1+seed*13.7)*43758.5453);
}
void vertex(){
	float i=float(INSTANCE_ID);
	float delay=random(i+57.0)*.13;
	float t=max(0.,age-delay);
	variation=random(i+.15);
	float lifetime=.115+variation*.26;
	float speed=clamp(slip*.69,7.5,34.);
	vec3 v=vec3(sign(source.x)*(.7+random(i+17.)*3.6),
		-4.3+random(i+9.)*6.3,speed*(.27+random(i+29.)*.92));
	vec3 p=source+v*t;
	p.y-=7.5*t*t;
	v.y-=15.*t;
	if(p.y<.028){
		p.y=.028+(.028-p.y)*.23;
		v.y*=-.23;
	}
	heat=step(delay,age)*(1.-smoothstep(.0,lifetime,t));
	vec3 eye=(MODELVIEW_MATRIX*vec4(p,1.)).xyz;
	vec3 dv=mat3(MODELVIEW_MATRIX)*v;
	vec2 projected=dv.xy-eye.xy*dv.z/min(-.001,eye.z);
	float length_px=length(projected);
	vec2 dir=projected/max(length_px,.001);
	vec2 cross_dir=vec2(-dir.y,dir.x);
	float width=(.006+.012*random(i+5.))*max(1.,-eye.z*.19);
	eye.xy+=dir*(UV.x-.5)*(.035+min(.65,length_px*(.011+variation*.013)));
	eye.xy+=cross_dir*(UV.y-.5)*width*3.6;
	VERTEX=eye;
}
void fragment(){
	float edge=abs(UV.y*2.-1.);
	float trail=smoothstep(.0,.75,UV.x)*(1.-smoothstep(.88,1.,UV.x));
	float core=exp(-edge*edge*34.);
	vec3 hot=mix(vec3(1.,.11,.008),vec3(1.,.84,.42),heat*core);
	ALBEDO=hot*(1.55+variation);
	ALPHA=heat*trail*(core+.31*exp(-edge*edge*3.6));
}
