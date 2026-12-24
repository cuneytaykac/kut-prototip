shader_type canvas_item;
// Tepki veren ot: her dört birimlik sütunun yatması ve boyu haritadadır (GrassField). Dibi sabit; yatınca kısalır, biçilince üstü yoktur.
// Rüzgâr öbeği bütün eğer; yatırılmış ot onu dinlemez, biçilmiş dip kıpırdamaz.

uniform sampler2D field : filter_nearest, repeat_disable;     // r: yatma (-1..1, artı sağa), g: kalan boy (birim)
uniform float row = 0.0;                 // Bu zeminin satırı
uniform float left = 0.0;                // İlk sütunun solu (birim)
uniform float floor_y = 0.0;
uniform float cell = 4.0;
uniform float pixels_per_unit = 4.0;

const float MARGIN = 14.0;               // Yatan uç resmin dışına çıkar (birim)
const float TIP = 3.7;                   // Esintide sekiz birimlik otun ucunun gittiği yol (birim)
const float GLINT = 0.08;                // Esintide ucunun açılması

varying vec2 ground;                     // Dünyadaki yeri (birim)
varying flat vec2 air;                   // x: rüzgârın yatırması, y: esinti

#include "res://assets/scenery/shaders/wind.gdshaderinc"

// Yattıkça alçalır: ekranda up yüksekliğindeki nokta, dik otun hangi boyudur
float along(float up, float lean) {
	return up / (1.0 - 0.62 * abs(lean) * abs(lean));
}

float aside(float up, float lean) {
	return lean * up * (0.75 + 0.05 * up);
}

void vertex() {
	vec2 corner = MODEL_MATRIX[3].xy;
	float high = floor_y - corner.y;
	air = wind(corner.x + 0.5 / (TEXTURE_PIXEL_SIZE.x * pixels_per_unit));
	air.x *= TIP * pow(high / 8.0, 0.4) / aside(high, 1.0);      // kısa ot da uzun ot da yaklaşık aynı yolu gider
	float side = UV.x * 2.0 - 1.0;
	VERTEX.x += side * MARGIN * pixels_per_unit;
	UV.x += side * MARGIN * pixels_per_unit * TEXTURE_PIXEL_SIZE.x;
	ground = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

vec2 state(float x) {
	float place = (x - left) / cell - 0.5;
	ivec2 size = textureSize(field, 0);
	int first = clamp(int(floor(place)), 0, size.x - 1);
	int second = min(first + 1, size.x - 1);
	float lean = mix(texelFetch(field, ivec2(first, int(row)), 0).r, texelFetch(field, ivec2(second, int(row)), 0).r, fract(place));
	int own = clamp(int(floor((x - left) / cell)), 0, size.x - 1);
	return vec2(lean, texelFetch(field, ivec2(own, int(row)), 0).g);
}

float dice(float x) {
	return fract(sin(x * 12.9898) * 43758.5453);
}

float with_wind(float lean) {
	return lean + air.x * (1.0 - min(abs(lean), 1.0));
}

void fragment() {
	float up = max(floor_y - ground.y, 0.0);
	float lean = with_wind(state(ground.x).x);
	vec2 near = state(ground.x - aside(along(up, lean), lean));      // yatanın dibi başka yerde
	bool mown = near.y < 20.0;
	lean = mown ? near.x : with_wind(near.x);
	float tall = along(up, lean);
	float shift = round(aside(tall, lean) * pixels_per_unit);
	float column = floor((ground.x * pixels_per_unit - shift));
	vec2 from = vec2(UV.x - shift * TEXTURE_PIXEL_SIZE.x, UV.y - (tall - up) * pixels_per_unit * TEXTURE_PIXEL_SIZE.y);
	if (from.x < 0.0 || from.x > 1.0 || from.y < 0.0 || tall > near.y + (mown ? dice(column) * 1.2 - 0.6 : 0.0)) {
		discard;
	}
	vec4 tone = texture(TEXTURE, from);
	// Dibi koyu, ucu parlak: aynı renkteki ovanın önünde seçilsin. Yatan otun ucu ışığı daha çok alır
	COLOR = vec4(tone.rgb * mix(0.62, 1.1 + 0.12 * abs(near.x) + GLINT * air.y, clamp(tall / 8.0, 0.0, 1.0)), tone.a);
}
