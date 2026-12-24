shader_type canvas_item;
// Ovanın ot katı: her pikselin dibinden yüksekliği haritada (değer x 255 / 8 piksel). Uzaktaki ot kısa çizilmiştir, o kadar az kayar.
// Esinti, ucu açılan bir bant olarak sağa yürür.

uniform sampler2D height_map : filter_nearest, repeat_enable;
uniform float span = 1920.0;             // Bkz. wind_on_plain
uniform float pixels_per_unit = 4.0;
uniform float reach = 0.46;              // Esintide bir noktanın yana kayması, boyunun payı (öndeki otunki kadar)
uniform float glint = 0.08;              // Esintide ucunun açılması

varying vec2 ground;                     // Dünyadaki yeri (birim)

#include "res://assets/scenery/shaders/wind.gdshaderinc"
#include "res://assets/scenery/shaders/gust.gdshaderinc"

void vertex() {
	ground = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	float up = texture(height_map, UV).r * 255.0 / 8.0;
	if (up <= 0.0) {
		discard;
	}
	float lean = gust(ground);
	vec2 air = wind_on_plain(UV, 1.0 / (TEXTURE_PIXEL_SIZE * pixels_per_unit), span);
	float shift = round(reach * up * air.x * (1.0 - abs(lean)) + 0.75 * up * lean);
	COLOR = texture(TEXTURE, vec2(fract(UV.x - shift * TEXTURE_PIXEL_SIZE.x), UV.y));
	COLOR.rgb *= 1.0 + glint * air.y * min(up / 7.0, 1.0);
}
