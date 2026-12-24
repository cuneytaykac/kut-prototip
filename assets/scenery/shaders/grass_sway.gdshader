shader_type canvas_item;
// Tek ot resmi: dibi sabit, ucu rüzgârla yana kayar (tam piksel).

uniform float tip = 3.7;                 // Esintide ucunun gittiği yol (birim)
uniform float glint = 0.08;              // Esintide ucunun açılması
uniform float margin = 20.0;             // Eğilen uç resmin dışına çıkabilsin (piksel)
uniform float pixels_per_unit = 4.0;

varying vec2 ground;                     // Dünyadaki yeri; yüksekliği dibininki (birim)

#include "res://assets/scenery/shaders/wind.gdshaderinc"
#include "res://assets/scenery/shaders/gust.gdshaderinc"

void vertex() {
	float side = UV.x * 2.0 - 1.0;
	VERTEX.x += side * margin;
	UV.x += side * margin * TEXTURE_PIXEL_SIZE.x;
	ground = (MODEL_MATRIX * vec4(VERTEX.x, VERTEX.y + (1.0 - UV.y) / TEXTURE_PIXEL_SIZE.y, 0.0, 1.0)).xy;
}

void fragment() {
	float up = 1.0 - UV.y;
	float lean = gust(ground);
	vec2 air = wind(ground.x);
	float shift = round((air.x * (1.0 - abs(lean)) * tip * pixels_per_unit + 0.31 * lean / TEXTURE_PIXEL_SIZE.y) * up * up);
	float x = UV.x - shift * TEXTURE_PIXEL_SIZE.x;
	COLOR = texture(TEXTURE, vec2(x, UV.y)) * step(0.0, x) * step(x, 1.0);
	COLOR.rgb *= 1.0 + glint * air.y * up;
}
