shader_type canvas_item;
// Düğümden sonrası dalgalanan bez (sıçrama nesnesinin al bezi). Düğüm yerinde kalır; esintide ve fırlatınca kabarır.

uniform float knot = 172.0;              // Düğümün resimdeki yeri (piksel)
uniform float stir = 0.0;                // Fırlatma anı: 1, sonra söner
varying float here;

#include "res://assets/scenery/shaders/wind.gdshaderinc"

void vertex() {
	here = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).x;
}

void fragment() {
	float x = UV.x / TEXTURE_PIXEL_SIZE.x;
	float out_by = max(x - knot, 0.0) / (1.0 / TEXTURE_PIXEL_SIZE.x - knot);
	float gale = wind(here).y;
	float shift = round(pow(out_by, 1.2) * (5.0 + 4.0 * gale + 7.0 * stir) * sin(TIME * (5.2 + 6.0 * stir) - out_by * 5.5) + out_by * 3.0 * sin(TIME * 3.5 + 1.0));
	float y = UV.y - shift * TEXTURE_PIXEL_SIZE.y;
	COLOR = texture(TEXTURE, vec2(UV.x, y)) * step(0.0, y) * step(y, 1.0);
}
