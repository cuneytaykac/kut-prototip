shader_type canvas_item;
render_mode blend_add;
// Örsteki demir, ikinci kat: ısıyla ışır. Isı kaynak pikselleri kadar ince lekelerle, yavaş kıpırdar.

#include "hot_iron.gdshaderinc"

uniform vec3 color : source_color = vec3(1.0, 0.24, 0.02);

float hash(vec2 at) {
	return fract(sin(dot(at, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 at) {
	vec2 i = floor(at);
	vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(at));
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0)), f.x), f.y);
}

void fragment() {
	COVER(share)
	vec2 cell = floor(UV / TEXTURE_PIXEL_SIZE / 2.0);
	float beat = 0.6 + 0.8 * noise(cell / 9.0 + vec2(0.0, TIME * 2.2));
	COLOR = vec4(color * share * amount * beat, 1.0);
}
