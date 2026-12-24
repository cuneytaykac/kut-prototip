shader_type canvas_item;
// Havada uçuşan kül: rüzgârla sağa giden, inip çıkan, dönerken incelip kalınlaşan pullar. Düzensiz; ovanın üstünde sık, yukarıda seyrek.
// kind 0 uzaktaki toz, 1 ortadaki pul, 2 yakındaki tek tük parça.

uniform int kind = 1;
uniform vec2 size = vec2(480.0, 480.0);  // Katın boyu (birim); yana döner
uniform float middle = 0.36;             // En sık olduğu yükseklik, boyun payı

const vec2 CELLS[3] = vec2[](vec2(16.0, 24.0), vec2(12.0, 16.0), vec2(6.0, 8.0));      // Bölme sayısı; her bölmede en çok bir pul
const float SPEED[3] = float[](15.0, 30.0, 58.0);                                      // Birim/sn
const float SHARE[3] = float[](0.55, 0.62, 0.34);                                      // Bölmelerin dolu payı, en sık yerde
const float HALF[3] = float[](0.3, 0.72, 1.35);                                        // Pulun yarı eni (birim)

float dice(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 grid = size / CELLS[kind];
	vec2 at = floor(UV * size * 4.0) / 4.0;
	at.x = mod(at.x - TIME * SPEED[kind], size.x);
	COLOR = vec4(0.0);
	vec2 cell = floor(at / grid);
	float seed = dice(cell + float(kind) * 37.0);
	float high = (cell.y + 0.5) / CELLS[kind].y;
	if (seed < SHARE[kind] * clamp(1.0 - abs(high - middle) / 0.30, 0.0, 1.0)) {
		float beat = TIME * mix(0.7, 1.5, dice(cell + 5.0)) + seed * 60.0;
		vec2 spot = (cell + vec2(mix(0.2, 0.8, dice(cell + 11.0)), 0.5 + 0.3 * sin(beat * 0.9))) * grid;
		vec2 off = at - spot;
		float wide = HALF[kind] * mix(0.8, 1.3, dice(cell + 23.0));
		if (kind == 0) {
			COLOR = vec4(0.588, 0.424, 0.345, 0.6) * step(abs(off.x), wide) * step(abs(off.y), 0.2);
		} else {
			float turn = sin(beat * 2.6);
			float tall = max(wide * (0.25 + 0.55 * abs(turn)), 0.25);
			off.y -= off.x * 0.35 * turn;
			float edge = abs(off.x) / wide + abs(off.y) / tall;
			vec3 tone = off.y < -tall * 0.35 ? vec3(0.88, 0.745, 0.588) : vec3(0.44, 0.337, 0.306);
			COLOR = vec4(tone, 0.88) * step(edge, 1.15);
		}
	}
}
