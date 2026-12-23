shader_type canvas_item;
// Damga işareti: kılıç katmanının kendi pikselleri akkor boyanır; katmanın dışına taşmaz.
// Namluda kazınmış güneş (halka, göbek, iki ışın), kındaki kılıçta yalnız kor.

uniform bool shown = false;
uniform bool etched = true;
uniform vec2 region;                 // hücrenin sayfadaki sol üst köşesi
uniform vec2 at;                     // işaretin hücredeki yeri (piksel)
uniform vec2 direction = vec2(1.0, 0.0);
uniform vec4 mark_color : source_color = vec4(1.0, 0.36, 0.1, 1.0);
uniform float glow = 1.0;
uniform float burn = 0.0;            // namlu boydan boya yanıyor (BladeFire); 0: yalnız işaret
uniform float clock = 0.0;

float hash(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

float ripple(float n) {
	return mix(hash(floor(n)), hash(floor(n) + 1.0), smoothstep(0.0, 1.0, fract(n)));
}

void fragment() {
	vec4 color = texture(TEXTURE, UV);
	if (shown && color.a > 0.0) {
		vec2 away = floor(UV / TEXTURE_PIXEL_SIZE) + 0.5 - region - at;
		float u = dot(away, direction);
		float v = dot(away, vec2(-direction.y, direction.x));
		float far = length(vec2(u, v));
		vec3 hot = mix(mark_color.rgb, vec3(1.0, 0.93, 0.62), 0.55 * glow);
		float halo = etched ? 1.0 - length(vec2(u / 19.0, v / 13.0)) : 1.0 - far / 11.0;
		vec3 lit = mix(color.rgb, mark_color.rgb * (0.35 + 0.65 * dot(color.rgb, vec3(0.4))), clamp(halo * 1.5, 0.0, 0.85) * glow);
		if (etched) {
			bool ring = far > 2.9 && far < 5.0;
			bool ray = abs(v) < 1.1 && abs(u) > 6.6 && abs(u) < 12.5;
			if (ring || ray || far < 1.2) {
				lit = hot;
			}
		} else if (far < 3.2) {
			lit = hot;
		}
		if (burn > 0.0) {
			// Akkor namlu: ısı dipten uca akar; gölgeli yanı koyu kalır ki alevin içinde kılıç gibi okunsun
			float heat = 0.3 + 0.55 * ripple(u * 0.09 - clock * 7.0) + 0.25 * ripple(u * 0.23 - clock * 13.0 + v * 0.2) + 0.9 * (dot(color.rgb, vec3(0.333)) - 0.45);
			vec3 fire = heat > 0.9 ? vec3(1.0, 0.95, 0.66) : (heat > 0.55 ? vec3(1.0, 0.77, 0.26) : (heat > 0.3 ? vec3(1.0, 0.48, 0.09) : vec3(0.83, 0.22, 0.05)));
			lit = mix(lit, fire, 0.9 * burn);
		}
		color.rgb = lit;
	}
	COLOR = color;
}
