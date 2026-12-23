shader_type canvas_item;
// Alev kütlesi: arka arkaya üç sıra (koyu kızıl en yüksek, turuncu, sarı-akkor en alçak) tek çizimde. Dibi dolu, ucu yırtılır,
// kopan parçalar yukarı süzülür. Taban çizgisi göz göz verilir (base): zeminde düz, düşmanın sırtında eğri.
// Renkler keskin basamaklıdır, saydam piksel yoktur. Ölçü dünya birimi, y aşağı.

const int CELLS = 64;
const int SHADES = 4;

uniform float power[CELLS];
uniform float base[CELLS];
uniform float cell_size = 3.0;
uniform float height = 32.0;         // tam güçte arka sıranın boyu
uniform float under = 0.0;           // tabanın altına inen pay (havadaki kuyruk); 0: taban düz
uniform float lean = 0.0;            // yukarı çıktıkça yana yatma (birim/birim)
uniform float swirl = 1.0;           // kıvrılma
uniform vec4 shades[SHADES];         // önünde duran figürler: orta (x, y), yarı en, yarı boy; 0: yok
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

float at_cell(float x, out float ground) {
	float at = clamp(x / cell_size - 0.5, 0.0, float(CELLS) - 1.001);
	int i = int(at);
	float part = at - float(i);
	ground = mix(base[i], base[i + 1], part);
	return mix(power[i], power[i + 1], part);
}

// Bir sıranın ısısı: 0 altı boş
float layer(vec2 p, float tall_share, float index) {
	float ground;
	at_cell(p.x, ground);
	float rise = max(ground - p.y, 0.0);
	// Kıvrım yukarı akar; boyu sınırlı: diller savrulur ama ip gibi uzamaz
	float curl = noise(vec2(rise * 0.075 - clock * 2.6, p.x * 0.035 + index * 17.0)) - 0.5;
	float x = p.x - lean * rise - curl * swirl * 13.0 * (1.0 - exp(-rise / 20.0));
	float force = at_cell(x, ground);
	if (force <= 0.0) {
		return 0.0;
	}
	if (under > 0.0) {
		ground += (noise(vec2(p.x * 0.11, clock * 4.0)) - 0.5) * under * 1.6;   // havadaki kuyruğun ekseni dalgalanır
	}
	float up = ground - p.y;
	if (up < 0.0) {
		if (under <= 0.0) {
			return 0.0;
		}
		return 1.0 + up / (under * force) - (0.25 + 0.75 * noise(vec2(x * 0.3, up * 0.25 + clock * 8.0))) * 0.75;
	}
	float away = index * 41.0;
	// Tepeler: geniş kabarma ve dar diller; her biri kendi hızında yükselip alçalır
	float crest = 0.56 + 0.26 * noise(vec2(x * 0.075 + away, clock * 2.1)) + 0.36 * noise(vec2(x * 0.24 + away, clock * 3.6));
	float share = up / (height * tall_share * force * crest);
	if (share > 1.9) {
		return 0.0;
	}
	float torn = noise(vec2(x * 0.36 + away, up * 0.1 - clock * 5.2)) * 0.62 + noise(vec2(x * 0.95 + away, up * 0.26 - clock * 9.0)) * 0.38;
	float heat = 1.08 - share + (torn - 0.5) * (0.35 + 1.5 * min(share, 1.0));
	heat *= 0.72 + 0.28 * min(force, 1.0);
	// Kopan alev parçaları; kütlenin alçalan ucunda kopmaz, orada dik kesik bir şerit olurdu
	if (heat <= 0.03 && share > 0.8) {
		float loose = noise(vec2(x * 0.5 + away, up * 0.2 - clock * 6.5)) - 0.74 - 0.16 * (share - 0.8) - 0.3 * (1.0 - smoothstep(0.3, 0.7, force));
		heat = loose > 0.0 ? 0.06 + loose * 3.2 : 0.0;
	}
	return heat;
}

void vertex() {
	spot = VERTEX;
}

void fragment() {
	vec2 pixel = floor(spot / unit);
	vec2 p = (pixel + 0.5) * unit;
	// Önden arkaya: ilk dolu sıra görünür, kendi koyu kenarıyla arkadakinden ayrılır
	float heat = layer(p, 0.5, 1.0);
	float tone = 1.0;
	if (heat <= 0.03) {
		heat = layer(p, 0.76, 2.0);
		tone = 0.74;
		if (heat <= 0.03) {
			heat = layer(p, 1.0, 3.0);
			tone = 0.5;
		}
	}
	if (heat <= 0.03) {
		float ground;
		float force = at_cell(p.x, ground);
		float up = (ground - p.y) / (height * max(force, 0.01));
		if (force > 0.0 && up > 0.45 && up < 1.5 && noise(vec2(p.x * 1.3, p.y * 0.8 + clock * 11.0)) > 0.93 + 0.04 * up) {
			COLOR = vec4(SOOT, 1.0);
		} else {
			discard;
		}
	} else {
		// Açık renkli figürün hemen arkasında alev koyulur; boyu kısalmaz
		float cool = 0.0;
		for (int i = 0; i < SHADES; i++) {
			if (shades[i].z > 0.0) {
				cool = max(cool, 1.0 - smoothstep(0.75, 1.3, length((p - shades[i].xy) / shades[i].zw)));
			}
		}
		float grain = (mod(pixel.x + pixel.y, 2.0) - 0.5) * 0.05;
		heat = min(heat, 1.1) * tone * (1.0 - 0.6 * cool) + grain;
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
}
