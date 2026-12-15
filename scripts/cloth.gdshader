shader_type canvas_item;
#include "res://scripts/relief.gdshaderinc"
uniform vec4 hue : source_color;
uniform bool rage;
uniform bool blank;
void fragment() {
 RELIEF;
 vec4 c=COLOR;
 if(c.r>c.b*1.6 && c.g<c.r*0.55){
  c.rgb=c.r*hue.rgb;
  if(blank)c.rgb=vec3(c.r*0.7);
 }
 if(rage) c.rgb=mix(c.rgb,vec3(0.94,0.11,0.43),0.28+sin(TIME*12.)*0.11);
 COLOR=c;
}
