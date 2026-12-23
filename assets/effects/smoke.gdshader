shader_type canvas_item;
// Duman bulutu: alevin tepesinden kabararak yükselen geniş, koyu, seyrek taneli öbekler; piksel ya doludur ya boş. Ölçü dünya birimi, yukarısı eksi.

const int CELLS = 64;
uniform float power[CELLS];
uniform float cell_size = 3.0;
uniform float height = 92.0;
uniform float clock = 0.0;
uniform float seed = 0.0;
uniform float unit = 0.25;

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

float bayer2(vec2 a) {
	a = floor(a);
	return fract(a.x / 2.0 + a.y * a.y * 0.75);
}

float bayer8(vec2 a) {
	return (bayer2(a * 0.25) * 0.25 + bayer2(a * 0.5)) * 0.25 + bayer2(a);
}

void vertex() {
	spot = VERTEX;
}

void fragment() {
	float rise = clock * 15.0;
	vec2 pixel = floor(spot / unit);
	vec2 p = (pixel + 0.5) * unit;
	float share = -p.y / height;
	float x = p.x + (noise(vec2(p.y * 0.03 + clock * 0.45, 4.0)) - 0.5) * 22.0 * share;
	float force = 0.0;
	for (int i = -2; i <= 2; i++) {
		float at = clamp((x + float(i) * 5.0) / cell_size - 0.5, 0.0, float(CELLS) - 1.001);
		force += mix(power[int(at)], power[int(at) + 1], fract(at)) * 0.2;
	}
	vec2 puff = vec2(x, p.y + rise);
	float cloud = noise(puff * vec2(0.035, 0.042)) * 0.75 + noise(puff * vec2(0.09, 0.1) + 9.0) * 0.25;
	float dense = smoothstep(0.32, 0.8, cloud) * force * smoothstep(0.2, 0.5, share) * (1.0 - smoothstep(0.5, 1.0, share));
	if (dense * 0.8 <= bayer8(pixel) + 0.02) {
		discard;
	}
	COLOR = vec4(0.12, 0.125, 0.16, 1.0);
}
