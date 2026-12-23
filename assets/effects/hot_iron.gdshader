shader_type canvas_item;
render_mode blend_mul;
// Örsteki demir, birinci kat: gövdenin soğuk rengini kora çevirir, çizimin açık-koyusu kalır. Işıması ikinci katta (hot_iron_light).
// Yalnız gövdenin pikselleri; mavi göz almaz.

#include "hot_iron.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.4, 0.15);

void fragment() {
	COVER(share)
	COLOR = vec4(mix(vec3(1.0), color, share * min(amount * 1.4, 1.0)), 1.0);
}
