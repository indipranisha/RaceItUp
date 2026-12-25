shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform float amount;
uniform float turn;
uniform int camera;
void fragment(){
	vec2 p = SCREEN_UV - vec2(0.5, camera==0 ? 0.36 : 0.46);
	float weight = smoothstep(0.16,0.57,length(p));
	// Keep the vehicle, instruments, horizon and traffic ahead readable.
	if(camera==0) weight *= smoothstep(0.145,0.24,abs(p.x));
	if(camera==1 || camera==2) weight *= 1.0-smoothstep(0.61,0.76,SCREEN_UV.y);
	vec2 velocity = (p+vec2(turn*0.11,0.0))*weight*amount;
	vec3 c=texture(scene,SCREEN_UV).rgb*0.28;
	for(int i=1;i<=4;i++){
		vec2 offset=velocity*float(i)*0.25;
		c+=(texture(scene,SCREEN_UV+offset).rgb+texture(scene,SCREEN_UV-offset).rgb)*0.09;
	}
	COLOR=vec4(c,1.0);
}
