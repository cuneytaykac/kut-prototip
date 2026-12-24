shader_type canvas_item;
// Yukarıdan asılı saçak (tuğun at kuyruğu): üstü sabit, ucu rüzgârla sağa savrulur.

uniform float held = 14.0;               // Üstten bu kadarı kıpırdamaz (piksel)
uniform float reach = 24.0;              // Esintide ucunun yolu (piksel)
uniform float margin = 44.0;
varying float here;

#include "res://assets/scenery/shaders/wind.gdshaderinc"

void vertex() {
	float side = UV.x * 2.0 - 1.0;
	VERTEX.x += side * margin;
	UV.x += side * margin * TEXTURE_PIXEL_SIZE.x;
	here = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).x;
}

void fragment() {
	float down = max(UV.y / TEXTURE_PIXEL_SIZE.y - held, 0.0) * TEXTURE_PIXEL_SIZE.y;
	vec2 air = wind(here);
	float shift = round(pow(down, 1.5) * (reach * (0.35 + 0.65 * air.x) + 7.0 * sin(TIME * 2.6 - down * 2.6) + 2.5 * sin(TIME * 6.1 + down * 4.0)));
	float x = UV.x - shift * TEXTURE_PIXEL_SIZE.x;
	COLOR = texture(TEXTURE, vec2(x, UV.y)) * step(0.0, x) * step(x, 1.0);
}
