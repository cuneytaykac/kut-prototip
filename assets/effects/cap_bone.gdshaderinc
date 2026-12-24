// Okçu'nun börkü ve sadağı: resimde 254 saydamlıkla işaretli pikseller (araclar/okcu_isaret.py).
// cap_bone 1: kemik rengi, uzaktan "bu ok atar" diye tanınır. 0: işaret okunmaz, resim eski koyu hâliyle çizilir.
uniform float cap_bone : hint_range(0.0, 1.0) = 0.0;

const vec3 BONE_DARK = vec3(0.25, 0.18, 0.16);
const vec3 BONE = vec3(0.78, 0.68, 0.52);
const vec3 BONE_LIGHT = vec3(0.97, 0.91, 0.76);

vec3 with_bone_cap(vec4 texel) {
	if (cap_bone <= 0.0 || texel.a < 0.994 || texel.a > 0.998) {
		return texel.rgb;
	}
	float light = dot(texel.rgb, vec3(0.299, 0.587, 0.114));
	vec3 bone = mix(BONE_DARK, BONE, smoothstep(0.03, 0.085, light));
	return mix(texel.rgb, mix(bone, BONE_LIGHT, smoothstep(0.085, 0.2, light)), cap_bone);
}
