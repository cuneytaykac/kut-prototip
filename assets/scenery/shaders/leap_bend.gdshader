shader_type canvas_item;
// Sıçrama nesnesinin bükülmesi: her piksel sırası bütün olarak kayar, tepeye doğru daha çok. Dibi yerinde kalır, çizgiler kırılmaz.

uniform float bend = 0.0;                // Tepenin kayması (piksel)
uniform float hum = 0.0;                 // Kirişin ortasının kayması (piksel)
uniform float hum_from = 400.0;          // Kiriş bu sütunun sağında
uniform float foot = 304.0;              // Ayağın ve tepenin sırası
uniform float top = 78.0;

void fragment() {
	vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 at = UV * size;
	float up = clamp((foot - at.y) / (foot - top), 0.0, 1.0);
	at.x -= round(bend * up * up);
	at.x -= round(hum * sin(up * PI)) * step(hum_from, at.x);
	vec4 color = texture(TEXTURE, at / size);
	COLOR = color * step(0.0, at.x) * step(at.x, size.x);
}
