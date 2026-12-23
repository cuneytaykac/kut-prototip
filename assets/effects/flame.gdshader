shader_type canvas_item;
// Alev dilleri: her göz (cell) kendi dilini yükseltir; kenarı yukarı akan gürültüyle yenir, ucu kopar.
// Renkler keskin basamaklıdır, saydam piksel yoktur. Ölçü dünya birimi, y yukarı.

const int CELLS = 64;

uniform float power[CELLS];
uniform float cell_size = 3.0;
uniform float height = 12.0;
uniform float tongue_width = 2.3;
uniform float bed = 1.0;
uniform float tallest = 100.0;       // hiçbir dil bundan uzun olmaz (birim)
uniform float soot = 1.0;            // dillerin üstündeki is (0: yok)
uniform float clock = 0.0;
uniform float seed = 0.0;
uniform float unit = 0.25;

const vec3 CORE = vec3(1.0, 0.95, 0.66);
const vec3 YELLOW = vec3(1.0, 0.77, 0.26);
const vec3 ORANGE = vec3(1.0, 0.48, 0.09);
const vec3 RED = vec3(0.83, 0.22, 0.05);
const vec3 DARK_RED = vec3(0.43, 0.07, 0.05);
const vec3 SOOT = vec3(0.1, 0.085, 0.095);

varying vec2 spot;

float hash(float n) {
	return fract(sin(n * 127.1 + seed) * 43758.5453);
}

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7)) + seed) * 43758.5453);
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
	vec2 p = (floor(spot / unit) + 0.5) * unit;
	float up = -p.y;
	if (up < 0.0) {
		discard;
	}
	float fine = noise(vec2(p.x * 1.1, up * 0.55 - clock * 13.0));
	float coarse = noise(vec2(p.x * 0.42 + 9.0, up * 0.2 - clock * 5.0));
	float heat = 0.0;
	float smoke = 0.0;
	int middle = int(floor(p.x / cell_size));
	for (int i = middle - 3; i <= middle + 3; i++) {
		if (i < 0 || i >= CELLS || power[i] <= 0.0) {
			continue;
		}
		float n = float(i);
		// Dilin boyu kendi ritminde yükselip alçalır; komşular aynı anda parlamaz
		float beat = noise(vec2(n * 5.3, clock * (4.5 + 2.5 * hash(n + 3.0))));
		float tall = height * power[i] * (0.42 + 0.28 * hash(n) + 0.55 * beat);
		tall = min(tall, tallest * (0.86 + 0.14 * hash(n + 31.0)));
		float share = up / tall;
		// Uzun dil daha geniş ve aynı kıvrımla yükselir: ucu ip gibi incelip savrulmaz
		float slim = min(12.0 / tall, 1.0);
		float sway = (sin(clock * 7.0 + n * 2.4 - up * 0.5 * slim) * 0.09 + (coarse - 0.5) * 0.55) * mix(1.0, slim, 0.8);
		float root = (n + 0.5 + (hash(n + 7.0) - 0.5) * 0.7) * cell_size;
		float middle_x = root + sway * up;
		float wide = tongue_width * (0.45 + 0.55 * power[i]) * (0.75 + 0.5 * hash(n + 11.0));
		wide *= inversesqrt(slim);
		wide *= pow(max(1.0 - share, 0.0), 0.8) * (0.72 + 0.55 * smoothstep(0.0, 0.22, share) * (1.0 - share));
		if (share < 1.0) {
			// Tabakasız alev tek başına durur: dibi damla gibi yuvarlak, yanları daha yukarıdan başlar
			if (bed <= 0.0) {
				float lift = 0.9 * hash(n + 21.0) + 0.35 * abs(p.x - root);
				wide *= smoothstep(lift - 0.3, lift + 2.2, up);
			}
			float inside = 1.0 - abs(p.x - middle_x) / max(wide, 0.001);
			inside -= (fine - 0.35) * (0.25 + 0.75 * share);
			heat = max(heat, inside * (1.2 - 0.62 * share) * (0.55 + 0.45 * min(power[i], 1.15)));
		}
		// Kopan uçlar ve is, dilin hemen üstünde
		float over = share * (1.0 + 0.25 * (coarse - 0.5));
		if (over > 0.8 && over < 1.75 && abs(p.x - middle_x) < tongue_width * 0.9) {
			float speck = noise(vec2(p.x * 1.5 + n * 3.0, up * 0.8 - clock * 11.0));
			if (over < 1.3 && speck > 0.79) {
				heat = max(heat, 0.34 - 0.22 * (over - 0.8));
			} else if (over > 1.0 && up > height * power[i] * 0.5 && speck > 0.76 + 0.14 * (over - 1.0) && soot > 0.0) {
				smoke = 1.0;
			}
		}
		// Kor tabakası: dillerin dibi birleşir, iz kopuk mumlar gibi durmaz
		float near = 1.0 - abs(p.x - (n + 0.5) * cell_size) / (cell_size * 1.1);
		if (near > 0.0 && bed > 0.0) {
			float deep = bed * power[i] * (0.5 + 2.4 * fine * coarse + 0.5 * beat) * min(near * 1.8, 1.0);
			heat = max(heat, (1.0 - up / max(deep, 0.001)) * 0.75);
		}
	}
	// Basamak sınırları tek piksel karışır: düz bant görünmez
	float grain = (mod(floor(spot.x / unit) + floor(spot.y / unit), 2.0) - 0.5) * 0.035;
	heat += grain * step(0.02, heat);
	if (heat > 0.86) {
		COLOR = vec4(CORE, 1.0);
	} else if (heat > 0.58) {
		COLOR = vec4(YELLOW, 1.0);
	} else if (heat > 0.34) {
		COLOR = vec4(ORANGE, 1.0);
	} else if (heat > 0.17) {
		COLOR = vec4(RED, 1.0);
	} else if (heat > 0.03) {
		COLOR = vec4(DARK_RED, 1.0);
	} else if (smoke > 0.5) {
		COLOR = vec4(SOOT, 1.0);
	} else {
		discard;
	}
}
