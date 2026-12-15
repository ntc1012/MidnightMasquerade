// Height gradients sampled from the diffuse atlas at native pixel spacing.
float height_at(vec4 px) {
	return px.a*(0.16+dot(px.rgb,vec3(0.21,0.72,0.07)));
}
#define RELIEF vec3 dx = vec3(TEXTURE_PIXEL_SIZE.x,0.0,TEXTURE_PIXEL_SIZE.y); NORMAL = normalize(vec3(height_at(texture(TEXTURE, UV-dx.xy))-height_at(texture(TEXTURE, UV+dx.xy)),height_at(texture(TEXTURE, UV-dx.yz))-height_at(texture(TEXTURE, UV+dx.yz)),0.8))
