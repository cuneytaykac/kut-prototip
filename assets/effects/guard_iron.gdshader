shader_type canvas_item;
render_mode blend_premul_alpha;
// Savunan Körmös (deneme): character_body.gdshader ile aynı, üstüne omuz demirini kızdırır. O dosya değişirse bu da elle güncellenir.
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

// Omuz demiri: iron_spot çevresindeki koyu pikseller (demir, kürk) kızarır; açık pikseller (ten) boyanmaz
uniform vec2 iron_spot = vec2(0.0);                    // Resim pikseli, ayağa göre
uniform float iron_radius = 40.0;
uniform vec4 iron_color : source_color = vec4(1.0, 0.5, 0.1, 1.0);
uniform float iron_dark = 0.42;
uniform float iron_heat : hint_range(0.0, 1.0) = 0.0;   // 0: soğuk (kırık), 1: kızgın
varying vec2 figure_px;

global uniform vec4 sun_rim;                           // Odanın güneşi (RoomLook.rim); saydamsa kenar ışığı yok
global uniform float sun_place;                        // Güneşin dünyadaki yana yeri (Backdrop)
varying float sunward;                                 // 1: güneş sağda

const int TAPS = 4;

void vertex() {
	figure_px = VERTEX;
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
	if (iron_heat > 0.0 && sum.a > 0.0) {
		float near = 1.0 - smoothstep(iron_radius * 0.55, iron_radius, distance(figure_px, iron_spot));
		float light = dot(sum.rgb / sum.a, vec3(0.3, 0.59, 0.11));
		float metal = 1.0 - smoothstep(iron_dark * 0.7, iron_dark, light);
		vec3 hot = iron_color.rgb * (0.55 + 1.6 * light) * sum.a;
		sum.rgb = mix(sum.rgb, hot, iron_heat * near * metal);
	}
	vec3 rgb = mix(sum.rgb * tint.rgb, overlay.rgb * sum.a, overlay_amount);
	COLOR = vec4(rgb, sum.a);
}
