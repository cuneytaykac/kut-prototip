shader_type canvas_item;
render_mode blend_premul_alpha;
// Tam boyda birleştirilmiş karakteri ekrana küçültür. Her ekran pikseli, altına düşen kaynak
// piksellerin ortalamasıdır (alan ortalaması): 1080p'de 2x2 kaynak pikseli = 1 ekran pikseli.
// Kaynak kareler ikili saydamlıkta olduğu için birleşik doku "premultiplied" gibi davranır; kenarda kararma olmaz.

#include "res://assets/effects/cap_bone.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);          // Kalıcı renk (Yoğun Kara İz)
uniform vec4 overlay : source_color = vec4(1.0);       // Parlama rengi (hasar, dash, Ocak)
uniform float overlay_amount : hint_range(0.0, 1.0) = 0.0;

// Koşuda basan ayak yerde dursun: resmin altı yana kayar, kalçaya doğru azalır (kaynak pikseli; PlayerVisual verir)
uniform float foot_shift = 0.0;
uniform float foot_ground = 0.0;                       // Tabanın satırı
uniform vec2 foot_heights = vec2(1.0, 2.0);            // Buraya dek bütünüyle, buradan yukarısı hiç

global uniform vec4 sun_rim;                           // Odanın güneşi (RoomLook.rim); saydamsa kenar ışığı yok
global uniform float sun_place;                        // Güneşin dünyadaki yana yeri (Backdrop)
varying float sunward;                                 // 1: güneş sağda

const int TAPS = 4;

void vertex() {
	sunward = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).x < sun_place ? 1.0 : -1.0;
}

void fragment() {
	float height = foot_ground - UV.y / TEXTURE_PIXEL_SIZE.y;
	float lean = foot_shift * (1.0 - smoothstep(foot_heights.x, foot_heights.y, height));
	vec2 uv = UV - vec2(lean * TEXTURE_PIXEL_SIZE.x, 0.0);
	vec2 footprint = abs(vec2(dFdx(UV.x), dFdy(UV.y)));
	vec4 sum = vec4(0.0);
	for (int y = 0; y < TAPS; y++) {
		for (int x = 0; x < TAPS; x++) {
			vec2 offset = (vec2(float(x), float(y)) + 0.5) / float(TAPS) - 0.5;
			vec4 texel = texture(TEXTURE, uv + offset * footprint);
			sum += vec4(with_bone_cap(texel) * texel.a, texel.a);
		}
	}
	sum /= float(TAPS * TAPS);
	if (sun_rim.a > 0.0 && sum.a > 0.0) {
		// Güneş arkada: silüetin çevresinde ince altın hat, güneşe bakan yanda ve üstte tam.
		// Turkuaz göz ışığına değmez: uyarının rengi bozulmasın
		vec2 pixel = vec2(dFdx(UV.x), abs(dFdy(UV.y)));
		float all = min(min(texture(TEXTURE, uv + vec2(pixel.x, 0.0)).a, texture(TEXTURE, uv - vec2(pixel.x, 0.0)).a),
				min(texture(TEXTURE, uv + vec2(0.0, pixel.y)).a, texture(TEXTURE, uv - vec2(0.0, pixel.y)).a));
		float lit = texture(TEXTURE, uv + vec2(sunward * pixel.x, -pixel.y) * 1.5).a;
		float edge = max(0.38 * (1.0 - all), 0.92 * (1.0 - lit)) * step(sum.b - sum.r, 0.25);
		sum.rgb = mix(sum.rgb, sun_rim.rgb * sum.a, sun_rim.a * edge);
	}
	vec3 rgb = mix(sum.rgb * tint.rgb, overlay.rgb * sum.a, overlay_amount);
	COLOR = vec4(rgb, sum.a);
}
