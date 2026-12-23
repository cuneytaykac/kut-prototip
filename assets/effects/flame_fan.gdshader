shader_type canvas_item;
// Açılan alev: bir noktadan yelpaze ya da top gibi dışarı fışkırır, uçları yırtılır, içinden boşalarak söner ve yukarı kıvrılır.
// Ölçü dünya birimi, y aşağı; +x ileri.

const int SHADES = 4;

uniform float reach = 66.0;
uniform vec2 span = vec2(-0.2, 1.25);    // açı aralığı (radyan, yukarı artı)
uniform float whole = 0.0;               // 1: her yöne (patlama topu)
uniform float age = 0.0;                 // 0–1
uniform float ground = 1000.0;           // bunun altına çizilmez
uniform float limit = 1000.0;            // duvar: bundan ileri çizilmez
uniform vec4 shades[SHADES];             // önünde duran figürler: orta (x, y), yarı en, yarı boy
uniform float clock = 0.0;
uniform float seed = 0.0;
uniform float unit = 0.25;

const vec3 CORE = vec3(1.0, 0.95, 0.66);
const vec3 YELLOW = vec3(1.0, 0.77, 0.26);
const vec3 ORANGE = vec3(1.0, 0.48, 0.09);
const vec3 RED = vec3(0.83, 0.22, 0.05);
const vec3 DARK_RED = vec3(0.43, 0.07, 0.05);

varying vec2 spot;

float hash2(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1137) + seed * 0.013);
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 7.13);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), f.x), mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), f.x), f.y);
}

// Bir sıranın ısısı: arkadaki uzun ve koyu, öndeki kısa ve akkor
float layer(vec2 p, float tall, float index) {
	float r = length(p);
	vec2 way = p / max(r, 0.01);
	float angle = atan(-way.y, way.x);
	float side = 1.0;
	if (whole < 0.5) {
		float ragged = (noise(vec2(r * 0.09 - clock * 5.0, index * 9.0)) - 0.5) * 0.5;
		side = min(angle - span.x, span.y - angle) + ragged + 0.12;
		if (side <= 0.0) {
			return 0.0;
		}
		side = smoothstep(0.0, 0.45, side);
	}
	float away = index * 23.0;
	float open = 1.0 - exp(-age * 9.0);
	float crest = 0.5 + 0.34 * noise(way * 3.2 + vec2(away, clock * 2.0)) + 0.36 * noise(way * 9.0 + vec2(away, clock * 3.5));
	float front = reach * tall * open * crest * (0.45 + 0.55 * side);
	float back = reach * tall * 0.95 * smoothstep(0.3, 1.0, age);
	if (r > front * 1.9) {
		return 0.0;
	}
	float share = r / max(front, 0.01);
	// Uzunlamasına çizgiler dışarı akar
	float torn = noise(way * 11.0 + vec2(away - r * 0.03 + clock * 1.5, r * 0.075 - clock * 7.0)) * 0.6 + noise(way * 24.0 + vec2(away, r * 0.17 - clock * 12.0)) * 0.4;
	float heat = 1.12 - share + (torn - 0.5) * (0.4 + 1.3 * min(share, 1.0));
	heat -= smoothstep(1.0, -0.4, (r - back) / (reach * 0.3)) * step(0.3, age) * 1.6;
	heat -= smoothstep(0.55, 1.0, age) * (0.5 + (1.0 - torn) * 0.8);
	if (heat <= 0.03 && share > 0.8 && age < 0.85) {
		float loose = noise(way * 14.0 + vec2(away + r * 0.05, r * 0.16 - clock * 6.0)) - 0.72 - 0.15 * (share - 0.8);
		heat = loose > 0.0 ? 0.06 + loose * 3.0 : 0.0;
	}
	return heat;
}

void vertex() {
	spot = VERTEX;
}

void fragment() {
	vec2 pixel = floor(spot / unit);
	vec2 p = (pixel + 0.5) * unit;
	if (p.y > ground || p.x > limit) {
		discard;
	}
	vec2 q = p;
	q.y += age * age * 0.45 * length(p);                     // geç kalan alev yukarı kıvrılır
	q += (vec2(noise(p * 0.1 + clock * 3.0), noise(p * 0.1 + 37.0 - clock * 3.0)) - 0.5) * 7.0;
	float heat = layer(q, 0.7, 1.0);
	float tone = 1.0;
	if (heat <= 0.03) {
		heat = layer(q, 0.9, 2.0);
		tone = 0.8;
		if (heat <= 0.03) {
			heat = layer(q, 1.0, 3.0);
			tone = 0.58;
		}
	}
	if (heat <= 0.03) {
		discard;
	}
	float cool = 0.0;
	for (int i = 0; i < SHADES; i++) {
		if (shades[i].z > 0.0) {
			cool = max(cool, 1.0 - smoothstep(0.75, 1.3, length((p - shades[i].xy) / shades[i].zw)));
		}
	}
	heat = min(heat, 1.1) * tone * (1.0 - 0.6 * cool) * (1.0 - 0.35 * age) + (mod(pixel.x + pixel.y, 2.0) - 0.5) * 0.05;
	if (heat > 0.8) {
		COLOR = vec4(CORE, 1.0);
	} else if (heat > 0.52) {
		COLOR = vec4(YELLOW, 1.0);
	} else if (heat > 0.31) {
		COLOR = vec4(ORANGE, 1.0);
	} else if (heat > 0.15) {
		COLOR = vec4(RED, 1.0);
	} else {
		COLOR = vec4(DARK_RED, 1.0);
	}
}
