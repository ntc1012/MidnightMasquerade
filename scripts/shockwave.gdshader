shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec2 center;
uniform float progress;
uniform vec4 hue : source_color;
void fragment(){
	vec2 delta=(SCREEN_UV-center)*vec2(1.77778,1.0);
	float radius=length(delta);
	float ring=1.0-smoothstep(0.0,0.052,abs(radius-progress*0.61));
	float power=ring*(1.0-progress);
	vec2 shift=delta/max(radius,0.001)*vec2(0.005,0.009)*power;
	COLOR=vec4(textureLod(scene,SCREEN_UV-shift,0.0).rgb+hue.rgb*power*0.42,1.0);
}
