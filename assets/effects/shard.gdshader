shader_type canvas_item;
// Kırık parça: resmin kendisi. Köşe rengi iş görür: a kalan pay (azaldıkça piksel piksel ufalanır), r küle dönüş, g beyaz parlama,
// b börkün kemik rengi (yalnız Okçu'nun parçalarında; malzemede cap_bone 1'dir).

#include "res://assets/effects/cap_bone.gdshaderinc"

const vec3 ASH = vec3(0.97, 0.97, 1.0);

varying vec4 state;

float dice(vec2 cell) {
	return fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
	state = COLOR;
}

void fragment() {
	vec4 tone = texture(TEXTURE, UV);
	tone.rgb = mix(tone.rgb, with_bone_cap(tone), state.b);
	vec2 pixel = floor(UV / TEXTURE_PIXEL_SIZE);
	if (tone.a < 0.5 || 0.6 * dice(floor(pixel / 3.0)) + 0.4 * dice(pixel) > state.a) {
		discard;
	}
	float light = dot(tone.rgb, vec3(0.299, 0.587, 0.114)) * 0.75 + 0.24;
	COLOR = vec4(mix(mix(tone.rgb, ASH * light, state.x), vec3(1.0, 0.98, 0.92), state.y), 1.0);
}
