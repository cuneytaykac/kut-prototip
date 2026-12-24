shader_type canvas_item;
// Yerden sürünen kül: kat kendi hızıyla sağa kayar, esinti gelince koyulaşır, dinince neredeyse kaybolur.

uniform float strength = 0.62;
uniform float calm = 0.28;               // Esinti yokken kalan pay
varying vec2 here;                      // Dünyadaki yeri (birim)

#include "res://assets/scenery/shaders/wind.gdshaderinc"

void vertex() {
	here = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	COLOR = texture(TEXTURE, UV);
	COLOR.a *= strength * mix(calm, 1.0, wind(here.x + here.y * FRONT_SLANT).y);
}
