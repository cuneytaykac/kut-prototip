shader_type canvas_item;
render_mode blend_premul_alpha;
// Savunan Körmös'ün dağ parçası: taş ve kor katmanı, bir de kırılınca düşen yarılar.
// Küçültme ve parlama character_body.gdshader ile aynı (o dosya değişirse bu da elle güncellenir).
// Güneş kenarı yalnız figürün gerçek kenarına çizilir: parçanın altındaki gövde resmine (under) bakar,
// gövdenin üstüne binen kenarda çizgi çıkmaz. Kor katmanında kenar yoktur (rim 0); saydamlığı ısıdır (strength).

uniform vec4 overlay : source_color = vec4(1.0);       // Parlama rengi (hasar)
uniform float overlay_amount : hint_range(0.0, 1.0) = 0.0;
uniform float rim : hint_range(0.0, 1.0) = 1.0;        // Güneş kenarı: taşta 1, korda 0
uniform float strength : hint_range(0.0, 1.0) = 1.0;   // Kor: ısı. Düşen yarı: solma

// Altındaki resimler (gövde; pozda baş da): aynı sütun ve satır, ayrı hücre ölçüsü
uniform bool has_under = false;
uniform sampler2D under : filter_nearest;
uniform bool has_over = false;
uniform sampler2D over : filter_nearest;
uniform vec2 frames = vec2(1.0);                       // Sütun, satır
uniform vec2 cell = vec2(1.0);                         // Bu resmin hücresi (piksel)
uniform vec2 under_cell = vec2(1.0);                   // Alttakinin hücresi
uniform vec2 under_shift = vec2(0.0);                  // Bu hücrenin köşesi, alttakinin hücresinde (piksel)

global uniform vec4 sun_rim;                           // Odanın güneşi (RoomLook.rim); saydamsa kenar ışığı yok
global uniform float sun_place;                        // Güneşin dünyadaki yana yeri (Backdrop)
varying float sunward;                                 // 1: güneş sağda

const int TAPS = 4;

void vertex() {
	sunward = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).x < sun_place ? 1.0 : -1.0;
}

// Bu noktada parçanın altındaki resim dolu mu (0..1)
float beneath(vec2 uv, vec2 index) {
	if (!has_under) {
		return 0.0;
	}
	vec2 at = (uv * frames - index) * cell + under_shift;
	if (at.x < 0.0 || at.y < 0.0 || at.x >= under_cell.x || at.y >= under_cell.y) {
		return 0.0;
	}
	vec2 there = (index + at / under_cell) / frames;
	float alpha = texture(under, there).a;
	return has_over ? max(alpha, texture(over, there).a) : alpha;
}

void fragment() {
	vec2 footprint = abs(vec2(dFdx(UV.x), dFdy(UV.y)));
	vec4 sum = vec4(0.0);
	for (int y = 0; y < TAPS; y++) {
		for (int x = 0; x < TAPS; x++) {
			vec2 offset = (vec2(float(x), float(y)) + 0.5) / float(TAPS) - 0.5;
			vec4 texel = texture(TEXTURE, UV + offset * footprint);
			sum += vec4(texel.rgb * texel.a, texel.a);
		}
	}
	sum /= float(TAPS * TAPS);
	if (rim > 0.0 && sun_rim.a > 0.0 && sum.a > 0.0) {
		vec2 index = floor(UV * frames);
		vec2 pixel = vec2(dFdx(UV.x), abs(dFdy(UV.y)));
		vec2 right = UV + vec2(pixel.x, 0.0);
		vec2 left = UV - vec2(pixel.x, 0.0);
		vec2 down = UV + vec2(0.0, pixel.y);
		vec2 up = UV - vec2(0.0, pixel.y);
		vec2 sun = UV + vec2(sunward * pixel.x, -pixel.y) * 1.5;
		float all = min(min(max(texture(TEXTURE, right).a, beneath(right, index)), max(texture(TEXTURE, left).a, beneath(left, index))),
				min(max(texture(TEXTURE, down).a, beneath(down, index)), max(texture(TEXTURE, up).a, beneath(up, index))));
		float lit = max(texture(TEXTURE, sun).a, beneath(sun, index));
		float edge = max(0.38 * (1.0 - all), 0.92 * (1.0 - lit));
		sum.rgb = mix(sum.rgb, sun_rim.rgb * sum.a, rim * sun_rim.a * edge);
	}
	vec3 rgb = mix(sum.rgb, overlay.rgb * sum.a, overlay_amount);
	COLOR = vec4(rgb, sum.a) * strength;
}
