shader_type canvas_item;
render_mode unshaded;
// Göz ışığı (EyeGlowMap atlası): R çekirdek, G yakın hale, B parlama halesi. Ayrı katman: gövdenin beyaz parlamasından etkilenmez.
// level: yanma gücü (0 karanlık, .6 kısık, 1 tam); burst: yanma ya da uyarı anındaki parlama (1 → 0).

uniform vec3 core_color : source_color = vec3(0.745, 1.0, 0.980);
uniform vec3 halo_color : source_color = vec3(0.118, 0.784, 0.808);
uniform float level : hint_range(0.0, 1.0) = 0.0;
uniform float burst : hint_range(0.0, 1.0) = 0.0;

varying vec4 worn;

void vertex() {
	worn = COLOR;
}

void fragment() {
	vec3 m = texture(TEXTURE, UV).rgb;
	float core = clamp(m.r * level, 0.0, 1.0);
	float near = min(0.784, m.g * (1.5 + 2.0 * burst) * level);
	float far = min(0.902, m.b * 7.0 * burst * level);
	float halo = 1.0 - (1.0 - far) * (1.0 - near);
	float alpha = core + halo * (1.0 - core);
	vec3 color = alpha > 0.0 ? (core_color * core + halo_color * halo * (1.0 - core)) / alpha : halo_color;
	COLOR = vec4(color, alpha) * worn;
}
