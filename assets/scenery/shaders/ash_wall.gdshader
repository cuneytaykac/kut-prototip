shader_type canvas_item;
// Ayakta duran kül fırtınası: dönerek yükselen ince teller ve taneler, arkası biraz görünür. UV.y yerden yukarı 0..1.

uniform float density = 1.0;
uniform vec2 size = vec2(90.0, 250.0);

#include "res://assets/scenery/shaders/ash.gdshaderinc"

void fragment() {
	vec2 at = floor(UV * size * 2.0) / 2.0;
	float high = at.y / size.y;
	float sway = (sin(at.y * 0.035 - TIME * 2.3) + 0.6 * sin(at.y * 0.08 - TIME * 3.7)) * 7.0 * (0.35 + high);
	float side = (at.x - size.x * 0.5 - sway) / (size.x * mix(0.30, 0.46, high));      // -1..1, yukarıda açılır
	float round_x = asin(clamp(side, -1.0, 1.0));                                      // direğin çevresinde döner
	float threads = ash_cloud(vec2(round_x * 1.6 + TIME * 1.9, at.y * 0.05 + round_x * 1.4 - TIME * 1.1));
	float fine = ash_cloud(vec2(round_x * 3.5 + TIME * 3.4, at.y * 0.17 - TIME * 3.0));
	float body = (1.0 - side * side) * (1.0 - smoothstep(0.55, 1.0, high)) * (1.0 + 0.5 * smoothstep(0.12, 0.0, high));
	float cover = body * density * smoothstep(0.30, 0.66, threads * 0.6 + fine * 0.4) * 1.9;
	// Dışarı savrulan tek tek taneler
	vec2 grain_at = vec2(at.x + sin(at.y * 0.06 + TIME) * 6.0 - TIME * 14.0, at.y - TIME * 70.0);
	float speck = step(0.988, ash_hash(floor(grain_at / 1.5))) * step(abs(at.x / size.x * 2.0 - 1.0), 0.95) * (1.0 - high) * density;
	COLOR = vec4(ash_tone(fine * 1.1 + threads * 0.6 - 0.42), max(ash_cover(cover, at * 2.0) * 0.95, speck * 0.8));
}
