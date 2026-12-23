shader_type canvas_item;
// Alevden hilal: kılıcın çizdiği yol boyunca yanar, dilleri yolun dışına ve geriye yatar, kuyruğundan yırtılarak söner.
// UV birimdir: x yol boyunca (0 kuyruk), y namlunun ucundan dışarı (eksi: kabzaya doğru).

uniform float path = 60.0;           // yolun boyu
uniform float inner = 9.0;           // namludan içeri kalınlık
uniform float lick = 15.0;           // dışarı uzanan dillerin boyu
uniform float head = 1.0;            // yolun bu payına kadar açıldı
uniform float age = 0.0;             // 0–1
uniform float tone = 1.0;            // arka katman koyu
uniform float clock = 0.0;
uniform float seed = 0.0;
uniform float unit = 0.25;
uniform float ground = 1000.0;       // bunun altına çizilmez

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

void vertex() {
	spot = VERTEX;
}

void fragment() {
	// Yol koordinatı da pikselin ortasından okunur: eğri kenar keskin basamaklı kalır
	vec2 pixel = floor(spot / unit);
	vec2 off = (pixel + 0.5) * unit - spot;
	vec2 at = UV + dFdx(UV) * off.x / dFdx(spot.x) + dFdy(UV) * off.y / dFdy(spot.y);
	float share = at.x / path;
	if (share > head || share < 0.0 || spot.y + off.y > ground) {
		discard;
	}
	float full = mix(0.3, 1.0, pow(share, 0.7));             // kuyrukta ince, namluya doğru gür
	full *= 1.0 - 0.8 * smoothstep(0.72 * head, head, share + max(at.y, 0.0) / path * 0.9);   // namlunun ucunda kapanır: düz kesik kalmaz
	float along = at.x + max(at.y, 0.0) * 1.1;               // diller geriye yatar
	float torn = noise(vec2(along * 0.16 + clock * 16.0, at.y * 0.12)) * 0.6 + noise(vec2(along * 0.42 + clock * 26.0, at.y * 0.3)) * 0.4;
	float heat;
	if (at.y > 0.0) {
		float tall = lick * full * (0.35 + 1.1 * noise(vec2(along * 0.21 + clock * 10.0, clock * 5.0)));
		heat = 1.05 - at.y / tall + (torn - 0.5) * 0.7;
	} else {
		float deep = -at.y / (inner * full);
		heat = 1.1 - deep * 0.95 + (torn - 0.5) * (0.25 + 0.9 * deep);
	}
	// Söner: kuyruk önce, sonra her yer delik deşik
	heat -= smoothstep(0.0, 1.0, age) * (1.25 - 0.55 * share) + (1.0 - torn) * age * 0.9;
	heat = heat > 0.03 ? heat * tone + (mod(pixel.x + pixel.y, 2.0) - 0.5) * 0.05 : heat;
	if (heat > 0.8) {
		COLOR = vec4(CORE, 1.0);
	} else if (heat > 0.52) {
		COLOR = vec4(YELLOW, 1.0);
	} else if (heat > 0.31) {
		COLOR = vec4(ORANGE, 1.0);
	} else if (heat > 0.15) {
		COLOR = vec4(RED, 1.0);
	} else if (heat > 0.03) {
		COLOR = vec4(DARK_RED, 1.0);
	} else {
		discard;
	}
}
