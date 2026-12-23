shader_type canvas_item;
// Yanık zemin: kurum lekesi ve içinde soğuyan kor çatlaklar. y = 0 zemin çizgisi, aşağı artı. Saydam piksel yok.

const int CELLS = 64;
uniform float power[CELLS];          // 1 yanıyor, 0 soğudu
uniform float cell_size = 3.0;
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

float heat_at(float x) {
	float at = clamp(x / cell_size - 0.5, 0.0, float(CELLS) - 1.001);
	return mix(power[int(at)], power[int(at) + 1], fract(at));
}

void vertex() {
	spot = VERTEX;
}

void fragment() {
	vec2 pixel = floor(spot / unit);
	vec2 p = (pixel + 0.5) * unit;
	float heat = heat_at(p.x);
	float around = (heat_at(p.x - 7.0) + heat_at(p.x - 3.5) + heat + heat_at(p.x + 3.5) + heat_at(p.x + 7.0)) / 5.0;   // ucunda incelir
	float grain = mod(pixel.x + pixel.y, 2.0) * 0.5;
	// Kurum: altı düzensiz, soğudukça incelir
	float soot = (1.0 + 3.6 * noise(vec2(p.x * 0.22, 3.0)) + grain * 0.7) * smoothstep(0.1, 0.8, around) * smoothstep(0.0, 0.3, heat);
	if (p.y > soot) {
		discard;
	}
	vec2 bent = p + vec2(noise(p * 0.6) * 1.6, 0.0);
	float crack = abs(noise(bent * vec2(0.36, 0.62) + 9.0) - 0.5);
	float beat = 0.8 + 0.2 * noise(vec2(p.x * 0.2, clock * 3.0));
	float glow = heat * beat - p.y * 0.07 - crack * 5.5;
	if (p.y < unit * 2.0) {
		glow = max(glow, heat * beat - 0.95 * noise(vec2(p.x * 0.8, 21.0)));       // yüzeydeki közler
	}
	vec3 rgb = vec3(0.115, 0.1, 0.115);
	if (glow > 0.62) {
		rgb = vec3(1.0, 0.62, 0.17);
	} else if (glow > 0.42) {
		rgb = vec3(0.9, 0.31, 0.06);
	} else if (glow > 0.24) {
		rgb = vec3(0.55, 0.12, 0.05);
	} else if (glow > 0.1) {
		rgb = vec3(0.27, 0.075, 0.06);
	}
	COLOR = vec4(rgb, 1.0);
}
