shader_type canvas_item;
render_mode blend_premul_alpha;
// Savunan Körmös'ün omuz demiri (savunma pozunda ayrı katman): kızgınken turuncu yanar, sönünce soğuk demir.
// Küçültme character_body.gdshader ile aynı (alan ortalaması); kızarma hesabı Kül Domuzu'nun yüz demirininki (boar_body.gdshader).

uniform float heat : hint_range(0.0, 1.0) = 0.0;       // 0 soğuk; 0,65 kızgın turuncu
uniform vec4 overlay : source_color = vec4(1.0);       // Parlama (hasar), gövdeninkiyle birlikte
uniform float overlay_amount : hint_range(0.0, 1.0) = 0.0;

const int TAPS = 4;
// Soğuk demir, kızıl, turuncu, sarı, akkor
const vec3 TONES[5] = vec3[](vec3(0.275, 0.29, 0.322), vec3(0.588, 0.133, 0.063), vec3(0.941, 0.408, 0.094), vec3(1.0, 0.745, 0.275), vec3(1.0, 0.98, 0.871));
const float STOPS[5] = float[](0.0, 0.35, 0.65, 0.85, 1.0);

vec3 glow(float at) {
	for (int i = 1; i < 5; i++) {
		if (at <= STOPS[i]) {
			return mix(TONES[i - 1], TONES[i], (at - STOPS[i - 1]) / (STOPS[i] - STOPS[i - 1]));
		}
	}
	return TONES[4];
}

void fragment() {
	vec2 footprint = abs(vec2(dFdx(UV.x), dFdy(UV.y)));
	vec4 sum = vec4(0.0);
	for (int y = 0; y < TAPS; y++) {
		for (int x = 0; x < TAPS; x++) {
			vec2 offset = (vec2(float(x), float(y)) + 0.5) / float(TAPS) - 0.5;
			vec4 texel = texture(TEXTURE, UV + offset * footprint);
			float light = 0.55 + dot(texel.rgb, vec3(1.0)) * 0.567;
			texel.rgb = mix(texel.rgb, min(glow(heat) * light, vec3(1.0)), min(1.0, heat * 1.5));
			sum += vec4(texel.rgb * texel.a, texel.a);
		}
	}
	sum /= float(TAPS * TAPS);
	COLOR = vec4(mix(sum.rgb, overlay.rgb * sum.a, overlay_amount), sum.a);
}
