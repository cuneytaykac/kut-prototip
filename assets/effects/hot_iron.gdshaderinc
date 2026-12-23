uniform float amount = 0.0;          // ısı, 0–1

const int TAPS = 4;

// share: ekran pikselinin ne kadarı gövde; mavi göz sayılmaz.
// Makro: TEXTURE işleve parametre olarak verilince Godot derleyicisi hata satırı yazıyor
#define COVER(share) \
	float share = 0.0; \
	for (int y = 0; y < TAPS; y++) { \
		for (int x = 0; x < TAPS; x++) { \
			vec2 offset = (vec2(float(x), float(y)) + 0.5) / float(TAPS) - 0.5; \
			vec4 texel = textureLod(TEXTURE, UV + offset * vec2(dFdx(UV.x), dFdy(UV.y)), 0.0); \
			share += float(texel.a >= 0.5 && texel.b <= max(texel.r, texel.g * 0.92) + 0.12) / float(TAPS * TAPS); \
		} \
	}
