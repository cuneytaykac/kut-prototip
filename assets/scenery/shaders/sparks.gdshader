shader_type canvas_item;
// Közden kalkan kıvılcım: tek tek, bir iki piksel; yukarı çıkarken rüzgâra yatar, kızarır, söner.

uniform vec2 size = vec2(48.0, 48.0);    // Kapladığı yer (birim); dibi közün üstü
uniform float grain = 0.5;               // Bir kıvılcımın boyu (birim)
const int COUNT = 14;

float dice(float n) {
	return fract(sin(n * 91.17) * 43758.5453);
}

void fragment() {
	vec2 at = vec2(UV.x - 0.5, 1.0 - UV.y) * size;
	COLOR = vec4(0.0);
	for (int i = 0; i < COUNT; i++) {
		float n = float(i) + 1.0;
		float turn = TIME / mix(1.6, 3.0, dice(n)) + dice(n + 20.0);
		float age = fract(turn);
		float round_id = floor(turn);
		vec2 spot = vec2(mix(-13.0, 6.0, dice(n + round_id * 3.7)) + 16.0 * age * age + 1.5 * sin(age * 12.0 + n), 2.0 + age * mix(20.0, 38.0, dice(n + 40.0)));
		vec2 off = abs(floor(at / grain) - floor(spot / grain));
		if (off.x + off.y < 0.5) {
			COLOR = vec4(1.0, 0.69 - 0.35 * age, 0.27 - 0.16 * age, pow(1.0 - age, 0.8));
		}
	}
}
