shader_type canvas_item;
// Uzak ova: otu eğilmesi seçilmeyecek kadar küçük; esinti yalnız uçlarının ışığından okunur.

uniform float span = 3840.0;             // Bkz. wind_on_plain
uniform float pixels_per_unit = 4.0;
uniform float glint = 0.06;

#include "res://assets/scenery/shaders/wind.gdshaderinc"

void fragment() {
	float light = dot(COLOR.rgb, vec3(0.30, 0.59, 0.11));
	COLOR.rgb *= 1.0 + glint * wind_on_plain(UV, 1.0 / (TEXTURE_PIXEL_SIZE * pixels_per_unit), span).y * smoothstep(0.68, 0.80, light);
}
