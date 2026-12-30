shader_type canvas_item;
render_mode unshaded;

uniform sampler2D backdrop : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 mist : source_color;
uniform vec4 beam : source_color;
uniform float clock;
uniform float scroll;
uniform float waterline;
uniform int area;

float band(float x) {
	return sin(x*8.1)*0.33+sin(x*17.7)*0.21+sin(x*4.2)*0.46;
}

void fragment() {
	vec2 uv=SCREEN_UV;
	float x=uv.x+scroll;
	float t=clock;
	vec2 sample_uv=uv;
	if (area==2 || area==4) {
		float heat=smoothstep(0.35,0.82,uv.y);
		sample_uv.x+=heat*0.002*sin(uv.y*91.0-t*4.0+sin(x*39.0));
	}
	vec3 col=textureLod(backdrop,sample_uv,0.0).rgb;
	float lum=dot(col,vec3(0.2126,0.7152,0.0722));
	col=mix(vec3(lum),col,0.83)*0.84;
	// Recover luminous windows and hot metal before the glow pass.
	col+=max(col-vec3(0.34),vec3(0.0))*0.85;
	float wind=band(x*1.3+t*0.057)*0.065;
	float fog=exp(-abs(uv.y-0.62-wind)*10.0)*(0.44+0.2*band(x*3.0-t*0.08));
	fog+=0.21*exp(-abs(uv.y-0.41+wind*0.52)*14.0);
	float ray=x+uv.y*0.29+0.015*sin(t*0.45);
	float shafts=pow(clamp(0.51+0.53*band(ray*2.6),0.0,1.0),4.0);
	col+=mist.rgb*fog*0.29+beam.rgb*shafts*0.13*(1.0-uv.y);
	if(area==2 && uv.y>waterline) {
		float d=uv.y-waterline;
		float ripple=sin(floor(uv.y*270.0)*13.73+t*2.2);
		vec2 mirror=vec2(uv.x+0.014*ripple,waterline-d*1.6+0.004*ripple);
		vec3 reflected=textureLod(backdrop,mirror,0.0).rgb;
		col=mix(col,reflected*vec3(0.94,0.42,0.29),0.56);
	}
	// Cool moving caustics under the canal surface, warm shimmer over the forge.
	if ((area==2 || area==4) && uv.y>waterline) {
		float row=floor(uv.y*225.0);
		float glint=smoothstep(0.68,0.91,band(x*5.0+sin(row*7.0+t)+t*0.24));
		vec3 hue=area==2 ? vec3(0.11,0.42,0.55) : beam.rgb;
		col+=hue*glint*0.24*(1.0-smoothstep(waterline,1.0,uv.y));
	}
	float edge=dot(uv-0.5,uv-0.5);
	COLOR=vec4(max(col*(1.0-0.8*edge),vec3(0.0)),1.0);
}
