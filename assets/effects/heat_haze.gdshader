shader_type canvas_item;
// Sıcak hava kırılması: arkadaki görüntü yana, tam ekran pikseli kadar kayar; bulanıklık ve saydamlık yok.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_nearest;
uniform float shift = 1.0;           // en çok kayma (birim)
uniform float clock = 0.0;
uniform float unit = 0.25;           // en ince piksel (birim)

const float seed = 0.0;
varying vec2 world;
varying float amount;

float hash2(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1137) + seed * 0.013);
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 7.13);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), f.x), mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	amount = COLOR.a;
}

void fragment() {
	vec2 p = (floor(world / unit) + 0.5) * unit;
	float edge = smoothstep(0.0, 0.15, UV.x) * (1.0 - smoothstep(0.85, 1.0, UV.x)) * smoothstep(0.0, 0.45, UV.y);
	float wave = noise(vec2(p.x * 0.07, p.y * 0.2 + clock * 7.0)) + 0.5 * noise(vec2(p.x * 0.19 + 7.0, p.y * 0.5 + clock * 12.0)) - 0.75;
	float moved = floor(wave * 2.4 * shift * edge * amount / unit + 0.5);
	if (moved == 0.0) {
		discard;
	}
	float pixels = floor(unit / abs(dFdx(world.x)) + 0.5);        // bir ince piksel kaç ekran pikseli
	COLOR = vec4(textureLod(screen, SCREEN_UV + vec2(moved * pixels * SCREEN_PIXEL_SIZE.x, 0.0), 0.0).rgb, 1.0);
}
