// Çakılan yerden dışarı yayılan yatma (Backdrop.bend_grass doldurur).
uniform vec4 gusts[4];                   // xy: yer (birim), z: yaş (0..1), w: güç; 0: yok
uniform float gust_reach = 60.0;         // Bundan uzakta etkisi sıfır (birim)

const float GUST_SPREAD = 0.4;           // Dalganın kenara varışı, süresinin payı
const float GUST_RISE = 0.14;            // Ot bu payda yatar, kalanında yumuşak doğrulur
const float GUST_DEPTH = 1.6;            // Yerde yatık halka: yukarı uzaklık bu kat sayılır

// -1..1: eksi sola, artı sağa yatar (hep dışarı)
float gust(vec2 place) {
	float lean = 0.0;
	for (int i = 0; i < 4; i++) {
		vec2 off = (place - gusts[i].xy) * vec2(1.0, GUST_DEPTH);
		float far = length(off) / gust_reach;
		if (gusts[i].w <= 0.0 || far >= 1.0) {
			continue;
		}
		float age = gusts[i].z - far * GUST_SPREAD;
		float bent = smoothstep(0.0, GUST_RISE, age) * (1.0 - smoothstep(GUST_RISE, 1.0 - GUST_SPREAD, age));
		lean += gusts[i].w * bent * (1.0 - smoothstep(0.0, 1.0, far)) * clamp(off.x / 20.0, -1.0, 1.0);
	}
	return clamp(lean, -1.0, 1.0);
}
