shader_type canvas_item;
render_mode blend_premul_alpha;
// Ateşin çevreye vurduğu sıcak ışık: basamaklı, ince taneli (Bayer) piksel dokusu; bulanık değil. Ölçü dünya birimi, y yukarı.
// Alevle aynı güç dizisini okur (FlameRow): alev nerede gürse ışık orada geniş.

const int CELLS = 64;
const int REACH = 12;                // yanlara bu kadar göz yayılır
const float STEPS = 4.0;
const float GRAIN = 2.0;             // tane, alev pikselinin iki katı: basamak gözle seçilir

uniform float power[CELLS];
uniform float cell_size = 3.0;
uniform float height = 62.0;         // zeminden yukarı ulaştığı yer
uniform float depth = 10.0;           // zeminin içine
uniform float clock = 0.0;
uniform float seed = 0.0;
uniform float unit = 0.25;
uniform vec3 tint = vec3(1.0, 0.38, 0.07);
uniform float strength = 0.3;        // eklenen ışık
uniform float cover = 0.3;           // altındaki rengi kapatma: gri zemin pembeye dönmez, kızarır

varying vec2 spot;

float hash(float n) {
	return fract(sin(n * 127.1 + seed) * 43758.5453);
}

float flicker(float at) {
	float i = floor(at);
	return mix(hash(i), hash(i + 1.0), smoothstep(0.0, 1.0, fract(at)));
}

float bayer2(vec2 a) {
	a = floor(a);
	return fract(a.x / 2.0 + a.y * a.y * 0.75);
}

float bayer4(vec2 a) {
	return bayer2(0.5 * a) * 0.25 + bayer2(a);
}

void vertex() {
	spot = VERTEX;
}

void fragment() {
	vec2 pixel = floor(spot / (unit * GRAIN));
	vec2 p = (pixel + 0.5) * unit * GRAIN;
	float at = p.x / cell_size - 0.5;
	int middle = int(floor(at + 0.5));
	float total = 0.0;
	float weights = 0.0;
	for (int i = middle - REACH; i <= middle + REACH; i += 2) {
		float away = (float(i) - at) / float(REACH + 1);
		float weight = max(1.0 - away * away, 0.0);
		weights += weight;
		if (i >= 0 && i < CELLS) {
			total += power[i] * weight;
		}
	}
	float light = total / weights * (0.82 + 0.3 * flicker(clock * 9.0) * flicker(clock * 3.7 + 40.0 + p.x * 0.06));
	float up = -p.y;
	if (up >= 0.0) {
		light *= max(1.0 - up / (height * (0.55 + 0.45 * min(light, 1.2))), 0.0) * 0.72;
	} else {
		light *= max(1.0 + up / depth, 0.0) * 1.35;
	}
	float level = floor(light * STEPS + bayer4(pixel)) / STEPS;
	if (level <= 0.0) {
		discard;
	}
	level = min(level, 1.4);
	COLOR = vec4(tint * level * strength, level * cover);
}
