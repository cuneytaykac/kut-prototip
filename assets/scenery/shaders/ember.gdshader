shader_type canvas_item;
// Köz ışığı: her öbek kendi vaktinde ağır ağır nefes alır, hiç sönmez.

uniform float rest = 0.66;               // Ortalama parlaklık
uniform float swing = 0.30;              // Nefesin genişliği
uniform float pace = 1.7;                // Hızı (açısal, sn başına)
uniform float apart = 0.011;             // Yana ayrılık: komşu obalar birlikte yanıp sönmez

void fragment() {
	float x = UV.x / TEXTURE_PIXEL_SIZE.x * apart;
	COLOR = texture(TEXTURE, UV);
	COLOR.a *= rest + swing * (0.7 * sin(TIME * pace + x) + 0.3 * sin(TIME * pace * 2.3 + x * 1.7 + 1.0));
}
