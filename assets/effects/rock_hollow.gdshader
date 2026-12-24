shader_type canvas_item;
// Zeminin eksilen yerleri (RockHollows). Her katman bir oyuk: kırmızı gölge payı, yeşil ışık payı, mavi 1 ise orada kaya yok.
// Gölge ve ışık kayanın kendi rengine biner: zemin hangi resimle çizilirse oyuk da onun dokusundadır.

const int MOST = 32;
uniform sampler2DArray hollows : filter_nearest, repeat_disable;
uniform vec4 places[MOST];                   // oyuğun sol üstü ve boyu (birim)
uniform int count = 0;
uniform vec4 sun : source_color = vec4(1.0);
varying vec2 spot;

void vertex() {
	spot = VERTEX;
}

void fragment() {
	for (int i = 0; i < count; i++) {
		vec2 at = (spot - places[i].xy) / places[i].zw;
		if (min(at.x, at.y) >= 0.0 && max(at.x, at.y) < 1.0) {
			vec4 cut = textureLod(hollows, vec3(at, float(i)), 0.0);
			if (cut.b > 0.5) {
				discard;
			}
			COLOR.rgb = mix(COLOR.rgb * (1.0 - cut.r), sun.rgb, cut.g);
		}
	}
}
