shader_type canvas_item;
#include "res://scripts/relief.gdshaderinc"
uniform sampler2D normals : hint_normal, filter_nearest, repeat_disable;
uniform bool baked = false;
uniform bool mirrored = false;
uniform bool detailed = true;
uniform vec4 trim : source_color = vec4(0.96, 0.8, 0.54, 1.0);
uniform float rim = 0.0;
void fragment() {
	if (COLOR.a < 0.01) {discard;}
	if (baked) {
		vec3 n = texture(normals, UV).rgb * 2.0 - 1.0;
		NORMAL = normalize(vec3(n.x, -n.y, max(n.z, 0.4)));
	} else if (detailed) {
		RELIEF;
	}
	if (mirrored) {NORMAL.x = -NORMAL.x;}
	if (rim > 0.0) {
		vec2 d = TEXTURE_PIXEL_SIZE;
		float edge = 1.0 - min(texture(TEXTURE,UV-vec2(0.0,d.y)).a,
			texture(TEXTURE,UV+vec2(mirrored ? d.x : -d.x,0.0)).a);
		COLOR.rgb += trim.rgb * rim * edge;
	}
}
void light() {
	float facing = max(dot(NORMAL,LIGHT_DIRECTION),0.0);
	float band = 0.16 + 0.38 * step(0.25,facing) + 0.42 * step(0.72,facing);
	LIGHT = vec4(COLOR.rgb * LIGHT_COLOR.rgb * LIGHT_ENERGY * band, LIGHT_COLOR.a);
}
