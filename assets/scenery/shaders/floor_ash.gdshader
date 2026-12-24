shader_type canvas_item;
// Basılan yerin hemen üstünden akan kül (FloorAsh). Rüzgârla aynı hızda gider, esintiyle gelir; zemin parçasının iki ucunda söner.

uniform float strength = 0.75;
uniform vec2 ends;                       // Parçanın sol ve sağ ucu (birim)
varying vec2 here;

#include "res://assets/scenery/shaders/wind.gdshaderinc"

void vertex() {
	here = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	float x = fract(here.x * 4.0 * TEXTURE_PIXEL_SIZE.x - TIME * GUST_GAP / GUST_TIME * 4.0 * TEXTURE_PIXEL_SIZE.x);
	COLOR = texture(TEXTURE, vec2(x, UV.y));
	float edge = smoothstep(0.0, 14.0, here.x - ends.x) * smoothstep(0.0, 14.0, ends.y - here.x);
	COLOR.a *= strength * edge * mix(0.12, 1.0, wind(here.x).y);
}
