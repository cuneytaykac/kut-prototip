// Savrulan kül: yumuşatılmış rastgelelik ve taneli saydamlık.
float ash_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float ash_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 in_cell = fract(p);
	in_cell *= in_cell * (3.0 - 2.0 * in_cell);
	float top = mix(ash_hash(cell), ash_hash(cell + vec2(1.0, 0.0)), in_cell.x);
	float bottom = mix(ash_hash(cell + vec2(0.0, 1.0)), ash_hash(cell + vec2(1.0, 1.0)), in_cell.x);
	return mix(top, bottom, in_cell.y);
}

float ash_cloud(vec2 p) {
	return ash_noise(p) * 0.5 + ash_noise(p * 2.1 + 17.0) * 0.3 + ash_noise(p * 4.3 + 41.0) * 0.2;
}

// Koyu külden solgun altına, beş basamak: boyanmış toz gibi, tek parça durmaz
vec3 ash_tone(float amount) {
	return mix(vec3(0.33, 0.31, 0.34), vec3(0.86, 0.78, 0.60), floor(clamp(amount, 0.0, 0.99) * 5.0) / 4.0);
}

// Saydamlık da basamaklı; kenarı tane tane çözülür
float ash_cover(float amount, vec2 at) {
	return floor(clamp(amount + (ash_hash(floor(at)) - 0.5) * 0.22, 0.0, 1.0) * 5.0) / 5.0;
}
