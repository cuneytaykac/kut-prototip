// Rüzgâr: bulutlar gibi sağa yürüyen esintiler, aralarında hafif salınım. Bütün ot katları buradan okur: öndeki ve arkadaki tek rüzgârdır.
// Yana 1920 birimde, zamanda 15 saniyede başa sarar: yana dönen kat ek yerinde kopmaz.
const float GUST_GAP = 640.0;                    // İki esinti arasındaki yol (birim)
const float GUST_TIME = 5.0;                     // ve süre; dalga saniyede 128 birim yürür
const vec3 GUST_LATE = vec3(0.0, 0.2, 0.08);     // Art arda üç esintinin gecikmesi, sürenin payı: 4,4–6 saniyede bir gelirler
const vec3 GUST_POWER = vec3(1.0, 0.86, 0.93);
const float FRONT_SLANT = 1.4;                   // Dalganın yüzü ovada çapraz: bir birim yukarıda bu kadar önde
const float SCREEN_MIDDLE = 240.0;               // Dalga burayı bütün katlarda aynı anda geçer (birim)

// place: dünyada yana yer (birim). x: yatma (dingin 0,05–0,35, esintide 1'e kadar), y: esinti (0..1)
vec2 wind(float place) {
	float waves = TIME / GUST_TIME - place / GUST_GAP;
	int turn = int(mod(floor(waves), 3.0));
	float since = (fract(waves) - GUST_LATE[turn]) * GUST_TIME;                  // Esinti buraya geleli (sn)
	float gale = smoothstep(0.0, 0.7, since) * (1.0 - smoothstep(0.9, 2.7, since)) * GUST_POWER[turn];
	float sway = 0.6 * sin(TAU * (TIME / 2.5 - place / 240.0)) + 0.4 * sin(TAU * (TIME * 0.6 - place / 160.0) + 1.3);
	return vec2(0.2 + 0.15 * sway + 0.75 * gale, gale);
}

// Yana dönen ova katının bir noktasında. size: resmin boyu (birim). world: resmin tamamının dünyada tuttuğu yer (eni / kayma oranı);
// 1920'nin katı olmalı. Uzak katta büyüktür: dalga ekranda o kadar yavaş yürür
vec2 wind_on_plain(vec2 uv, vec2 size, float world) {
	return wind((uv.x - SCREEN_MIDDLE / size.x) * world + SCREEN_MIDDLE - (1.0 - uv.y) * size.y * FRONT_SLANT);
}
