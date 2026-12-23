shader_type canvas_item;
// Ateşin figürün kenarına vurduğu ışık: yalnız ateşe bakan dış kenarda ince, kesintisiz bir şerit; içeriye tek tonda hafif bir ısınma.
// Kenar, ateşe doğru yürüyerek bulunur. Kol ile gövde arası gibi iç boşluklar kenar sayılmaz. Göz ışığı (mavi) ışık almaz.

const int LIGHTS = 2;
const int STEPS = 8;

uniform vec4 lights[LIGHTS];         // sol, sağ, zemin, güç (dünya)
uniform vec4 region;                 // karenin dokudaki yeri (UV)
uniform float reach = 46.0;
uniform float flame = 27.0;          // ateşin boyu: ışık bu yükseklikten de vurur
uniform float strip = 0.375;         // şeridin kalınlığı (birim): 3 kaynak piksel
uniform float warm_depth = 4.5;      // ısınmanın içeri uzandığı yol
uniform float warmth = 0.17;
uniform float clock = 0.0;

varying vec2 world;
varying flat vec2 per_unit;          // dünyada bir birim, dokuda kaç UV

float hash(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

float flicker(float at) {
	float i = floor(at);
	return mix(hash(i), hash(i + 1.0), smoothstep(0.0, 1.0, fract(at)));
}

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	per_unit = TEXTURE_PIXEL_SIZE / vec2(MODEL_MATRIX[0][0], MODEL_MATRIX[1][1]);
}

bool inside(vec2 at) {
	return all(greaterThan(at, region.xy)) && all(lessThan(at, region.zw));
}

// Makro: TEXTURE işleve parametre olarak verilince Godot derleyicisi hata satırı yazıyor
#define FILLED(at) (inside(at) && textureLod(TEXTURE, at, 0.0).a >= 0.5)

void fragment() {
	vec4 own = textureLod(TEXTURE, UV, 0.0);
	if (own.a < 0.5 || own.b > max(own.r, own.g * 0.92) + 0.12) {
		discard;
	}
	float thick = max(strip, 1.1 * abs(dFdx(world.x)));      // ekranda en az bir piksel: şerit kopmaz
	float edge = 0.0;
	float warm = 0.0;
	for (int i = 0; i < LIGHTS; i++) {
		if (lights[i].w <= 0.0) {
			continue;
		}
		vec2 to = vec2(clamp(world.x, lights[i].x, lights[i].y), clamp(world.y, lights[i].z - flame * min(lights[i].w, 1.0), lights[i].z)) - world;
		float away = length(to);
		float strength = min(lights[i].w, 1.0) * (1.0 - smoothstep(6.0, reach, away));
		// Ateşin içindeyken ışık alevin çoğunun olduğu yandan ve aşağıdan vurur
		float half_wide = max((lights[i].y - lights[i].x) / 2.0, 1.0);
		vec2 mass = vec2(((lights[i].x + lights[i].y) / 2.0 - world.x) / half_wide * 8.0, 4.0);
		vec2 way = normalize(to + mass * (1.0 - smoothstep(0.0, 10.0, away)) + vec2(0.0, 0.01));
		float depth = -1.0;
		for (int k = 0; k < STEPS; k++) {
			float at = thick + (warm_depth - thick) * float(k) / float(STEPS - 1);
			if (!FILLED(UV + way * at * per_unit)) {
				depth = at;
				break;
			}
		}
		if (depth < 0.0 || FILLED(UV + way * (depth + 1.5) * per_unit) || FILLED(UV + way * (depth + 3.5) * per_unit)) {
			continue;
		}
		if (depth <= thick && FILLED(UV - way * 1.3 * per_unit)) {   // saç teli gibi ince uçlar parlamaz
			edge = max(edge, strength);
		}
		warm = max(warm, strength * (1.0 - (depth - thick) / warm_depth));
	}
	float beat = 0.8 + 0.3 * flicker(clock * 11.0) * flicker(clock * 4.3 + 17.0);
	if (edge > 0.05) {
		COLOR = vec4(1.0, 0.6, 0.22, min(edge * 1.5, 1.0) * 0.85 * beat);
	} else if (warm > 0.02) {
		COLOR = vec4(1.0, 0.45, 0.13, warm * warmth * beat);
	} else {
		discard;
	}
}
