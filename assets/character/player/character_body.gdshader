shader_type canvas_item;
render_mode blend_premul_alpha;
// Tam boyda birleştirilmiş karakteri ekrana küçültür. Her ekran pikseli, altına düşen kaynak
// piksellerin ortalamasıdır (alan ortalaması): 1080p'de 2x2 kaynak pikseli = 1 ekran pikseli.
// Kaynak kareler ikili saydamlıkta olduğu için birleşik doku "premultiplied" gibi davranır; kenarda kararma olmaz.

uniform vec4 tint : source_color = vec4(1.0);          // Kalıcı renk (Yoğun Kara İz)
uniform vec4 overlay : source_color = vec4(1.0);       // Parlama rengi (hasar, dash, Ocak)
uniform float overlay_amount : hint_range(0.0, 1.0) = 0.0;

const int TAPS = 4;

void fragment() {
	vec2 footprint = abs(vec2(dFdx(UV.x), dFdy(UV.y)));
	vec4 sum = vec4(0.0);
	for (int y = 0; y < TAPS; y++) {
		for (int x = 0; x < TAPS; x++) {
			vec2 offset = (vec2(float(x), float(y)) + 0.5) / float(TAPS) - 0.5;
			vec4 texel = texture(TEXTURE, UV + offset * footprint);
			sum += vec4(texel.rgb * texel.a, texel.a);
		}
	}
	sum /= float(TAPS * TAPS);
	vec3 rgb = mix(sum.rgb * tint.rgb, overlay.rgb * sum.a, overlay_amount);
	COLOR = vec4(rgb, sum.a);
}
