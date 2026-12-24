shader_type canvas_item;
// Balta ağzının parlaması (AxeGlint): keskin kenar tam parlar, demirin koyusu biraz az, çevresine ince bir ışık taşar.

uniform vec4 core : source_color;
uniform vec4 halo : source_color;
uniform float halo_width = 6.0;
uniform float strength : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec4 metal = texture(TEXTURE, UV);
	float near = 0.0;
	for (int i = 0; i < 8; i++) {
		float turn = float(i) * PI / 4.0;
		near = max(near, texture(TEXTURE, UV + vec2(cos(turn), sin(turn)) * halo_width * TEXTURE_PIXEL_SIZE).a);
	}
	float shine = dot(metal.rgb, vec3(0.3, 0.5, 0.2));
	vec4 blade = vec4(core.rgb, mix(0.72, 1.0, smoothstep(0.1, 0.35, shine)) * strength);
	COLOR = metal.a > 0.5 ? blade : vec4(halo.rgb, halo.a * near * strength);
}
