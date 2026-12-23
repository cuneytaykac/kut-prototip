shader_type canvas_item;
render_mode blend_premul_alpha;
// ash_dissolve.gdshader ile aynı silinme; sınırı kor gibi yanar: önce kızarır, akkor olur, kopar (burning_body.gd takar).

uniform sampler2D noise : filter_nearest;          // Öbekli gürültü (0–1), döşenir
uniform ivec2 noise_shift;                         // Her ölümde başka yerinden okunur
uniform int noise_step = 1;                        // Bir parça kaç gürültü pikseli
uniform vec4 region;                               // Karenin dokudaki yeri (UV: sol üst, boy)
uniform vec2 region_size;                          // Karenin boyu (kaynak pikseli)
uniform float cell = 2.0;                          // Parçanın boyu (kaynak pikseli)
uniform vec2 rows;                                 // Figürün ilk ve son parça satırı
uniform bool from_top = false;
uniform float roughness = 0.35;
uniform float sink_share = 0.75;
uniform float progress = 0.0;
uniform float sink = 0.0;                          // Aşağı çökme (kaynak pikseli)
uniform float edge = 0.18;                         // Silinmeden bu kadar önce küle dönmeye başlar
uniform vec4 ash : source_color = vec4(1.0);
uniform float ash_lift = 0.2;
uniform float ash_contrast = 0.75;

const int TAPS = 4;

void vertex() {
	VERTEX.y += sink;
}

float vanish_at(ivec2 part) {
	float height = rows.y - rows.x + 1.0;
	float rank = (from_top ? float(part.y) - rows.x : rows.y - float(part.y)) / height;
	ivec2 size = textureSize(noise, 0);
	float at = mix(rank, texelFetch(noise, (part * noise_step + noise_shift) % size, 0).r, roughness);
	return from_top || sink_share <= 0.0 ? at : min(at, rank / sink_share);
}

void fragment() {
	float left = vanish_at(ivec2((UV - region.xy) / region.zw * region_size / cell)) - progress;
	if (left <= 0.0) {
		discard;
	}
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
	// Küle dönerken renk solar ama ışık-gölge kalır
	float light = dot(sum.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 burnt = ash.rgb * (light * ash_contrast + ash_lift * sum.a);
	vec3 rgb = mix(sum.rgb, burnt, 1.0 - smoothstep(0.0, edge, left));
	if (left < 0.022) {
		rgb = vec3(1.0, 0.86, 0.45) * sum.a;
	} else if (left < 0.05) {
		rgb = vec3(1.0, 0.48, 0.09) * sum.a;
	} else if (left < 0.085) {
		rgb = mix(rgb, vec3(0.78, 0.19, 0.05) * sum.a, 0.85);
	} else if (left < 0.13) {
		rgb = mix(rgb, vec3(0.36, 0.07, 0.05) * sum.a, 0.6);
	}
	COLOR = vec4(rgb, sum.a);
}
