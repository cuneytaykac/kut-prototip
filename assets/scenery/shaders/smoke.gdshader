shader_type canvas_item;
// Duman: deseni kendi dış çizgisinin içinde yukarı akar. İki evre; biri sönerken öteki gelir, başa sarması görünmez.
// Esinti gelince üstü rüzgâra yatar.

uniform vec2 travel = vec2(60.0, -92.0); // Bir evrede deseninin yolu (piksel): dumanın kendi eğimi
uniform float period = 9.0;
uniform float bend = 0.0;                // Esintide üst ucunun kayması (piksel)
uniform float gain = 1.0;                // İki evre karışınca soluklaşır; koyuluğu buradan geri gelir
varying float here;                     // Dünyada yana yeri (birim)

#include "res://assets/scenery/shaders/wind.gdshaderinc"

void vertex() {
	here = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).x;
}

void fragment() {
	float up = 1.0 - UV.y;
	vec2 uv = UV - vec2(bend * wind(here).y * up * up * TEXTURE_PIXEL_SIZE.x, 0.0);
	float first = fract(TIME / period);
	float second = fract(first + 0.5);
	vec2 at_one = uv - (first - 0.5) * travel * TEXTURE_PIXEL_SIZE;
	vec2 at_two = uv - (second - 0.5) * travel * TEXTURE_PIXEL_SIZE;
	vec4 one = texture(TEXTURE, vec2(fract(at_one.x), at_one.y)) * step(0.0, at_one.y) * step(at_one.y, 1.0);
	vec4 two = texture(TEXTURE, vec2(fract(at_two.x), at_two.y)) * step(0.0, at_two.y) * step(at_two.y, 1.0);
	vec4 mixed = mix(vec4(one.rgb * one.a, one.a), vec4(two.rgb * two.a, two.a), abs(2.0 * first - 1.0));
	COLOR = vec4(mixed.rgb / max(mixed.a, 0.001), min(mixed.a * gain, 1.0)) * vec4(1.0, 1.0, 1.0, COLOR.a);
}
