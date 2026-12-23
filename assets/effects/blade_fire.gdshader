shader_type canvas_item;
// Yanan namlunun alevi: namludan kopan sıcak topaklar birleşip dil olur, savrulduğu yolda geride kalır.
// Topaklar BladeFire'dan gelir (dünya birimi, y aşağı). Renkler keskin basamaklıdır, saydam piksel yoktur.

const int BLOBS = 112;

uniform vec4 spots[BLOBS];           // yer (x, y), yarıçap, ısı; ısı 0: boş
uniform vec2 ways[BLOBS];            // uzadığı yön × uzama
uniform float clock = 0.0;
uniform float unit = 0.25;
uniform float ground = 100000.0;     // bunun altına çizilmez

const vec3 CORE = vec3(1.0, 0.95, 0.66);
const vec3 YELLOW = vec3(1.0, 0.77, 0.26);
const vec3 ORANGE = vec3(1.0, 0.48, 0.09);
const vec3 RED = vec3(0.83, 0.22, 0.05);
const vec3 DARK_RED = vec3(0.43, 0.07, 0.05);

varying vec2 spot;

float hash2(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1137));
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
	spot = VERTEX;
}

void fragment() {
	vec2 pixel = floor(spot / unit);
	vec2 p = (pixel + 0.5) * unit;
	if (p.y > ground) {
		discard;
	}
	vec2 curl = vec2(noise(p * 0.2 + vec2(0.0, clock * 9.0)), noise(p * 0.2 + vec2(43.0, clock * 7.0))) - 0.5;
	vec2 q = p + curl * vec2(6.5, 4.0);
	float heat = 0.0;
	for (int i = 0; i < BLOBS; i++) {
		if (spots[i].w <= 0.0) {
			continue;
		}
		vec2 away = q - spots[i].xy;
		float stretch = max(length(ways[i]), 1.0);
		vec2 way = ways[i] / stretch;
		float along = dot(away, way) / stretch;
		float across = dot(away, vec2(-way.y, way.x));
		float inside = 1.0 - (along * along + across * across) / (spots[i].z * spots[i].z);
		if (inside > 0.0) {
			heat += inside * inside * spots[i].w;
		}
	}
	if (heat <= 0.0) {
		discard;
	}
	float torn = noise(vec2(p.x * 0.6 + curl.y * 3.0, p.y * 0.17 + clock * 9.0)) * 0.6 + noise(vec2(p.x * 1.3, p.y * 0.4 + clock * 15.0)) * 0.4;
	heat = min(heat, 1.15) - (1.0 - torn) * 0.95 + 0.12 + (mod(pixel.x + pixel.y, 2.0) - 0.5) * 0.04;
	if (heat > 0.82) {
		COLOR = vec4(CORE, 1.0);
	} else if (heat > 0.55) {
		COLOR = vec4(YELLOW, 1.0);
	} else if (heat > 0.3) {
		COLOR = vec4(ORANGE, 1.0);
	} else if (heat > 0.13) {
		COLOR = vec4(RED, 1.0);
	} else if (heat > 0.03) {
		COLOR = vec4(DARK_RED, 1.0);
	} else {
		discard;
	}
}
