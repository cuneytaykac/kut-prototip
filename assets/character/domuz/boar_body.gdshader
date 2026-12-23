shader_type canvas_item;
render_mode blend_premul_alpha;
// character_body.gdshader ile aynı küçültme; her kaynak pikseli önce demir yüzün hâline göre seçilir:
// kırıksa bare_face'ten okunur, kızgınsa iron_face'in işaretlediği pikseller kendi açık-koyusunu koruyarak parlar.

uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 overlay : source_color = vec4(1.0);       // Parlama rengi (hasar, çarpma)
uniform float overlay_amount : hint_range(0.0, 1.0) = 0.0;

uniform sampler2D bare_face : filter_nearest;          // Yüz kareleri, demiri kırık
uniform sampler2D iron_face : filter_nearest;          // Aynı düzen: 0 demir değil, değilse ışığın payı
uniform vec2 face_from;                                // Bu karenin yüzü: sayfadaki köşe (piksel)
uniform vec2 face_at;                                  // ve yüz resimlerindeki köşe
uniform bool broken = false;
uniform float heat : hint_range(0.0, 1.0) = 0.0;       // 1 akkor, 0 soğuk

const int TAPS = 4;
const float FACE = 96.0;                               // tools/pack_domuz_anim.py, FACE
// Soğuk demir, kızıl, turuncu, sarı, akkor (domuz_tav.py, AKKOR)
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
			vec2 at = UV + offset * footprint;
			vec4 texel = texture(TEXTURE, at);
			vec2 inside = floor(at / TEXTURE_PIXEL_SIZE) - face_from;
			if ((broken || heat > 0.0) && min(inside.x, inside.y) >= 0.0 && max(inside.x, inside.y) < FACE) {
				ivec2 cell = ivec2(inside + face_at);
				if (broken) {
					texel = texelFetch(bare_face, cell, 0);
				} else {
					float share = min(1.0, heat * 1.5) * texelFetch(iron_face, cell, 0).r;
					float light = 0.55 + dot(texel.rgb, vec3(1.0)) * 0.567;
					texel.rgb = mix(texel.rgb, min(glow(heat) * light, vec3(1.0)), share);
				}
			}
			sum += vec4(texel.rgb * texel.a, texel.a);
		}
	}
	sum /= float(TAPS * TAPS);
	vec3 rgb = mix(sum.rgb * tint.rgb, overlay.rgb * sum.a, overlay_amount);
	COLOR = vec4(rgb, sum.a);
}
