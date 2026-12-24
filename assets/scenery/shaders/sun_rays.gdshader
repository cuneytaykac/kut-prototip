shader_type canvas_item;
// Güneş ışınları: resmin ortasından çıkan yumuşak, düzensiz demetler. 22 saniyede ağır ağır gezer, açılıp kısılır.
// Bulut katları üstüne çizilir: ışığı onlar keser.

uniform float size = 760.0;              // Katın eni (birim)
uniform float strength = 1.0;
uniform float slow = 22.0;               // Bir gezinişin süresi (sn)
uniform vec4 tone : source_color = vec4(1.0, 0.851, 0.627, 1.0);
const float GROUND = 22.0;               // Güneşin bu kadar altında biter: ovaya inmez (birim)

#include "res://assets/scenery/shaders/dither.gdshaderinc"

void fragment() {
	vec2 off = (UV - 0.5) * size;
	float far = length(off);
	float around = atan(off.y, off.x);
	float t = TAU * TIME / slow;
	float beam = 0.5 + 0.30 * sin(9.0 * around + 1.0 + 0.7 * sin(t)) + 0.26 * sin(17.0 * around + 2.2 - 0.8 * sin(t + 1.0))
			+ 0.20 * sin(31.0 * around + 0.4 + 0.9 * sin(t + 2.5)) + 0.12 * sin(53.0 * around + 1.2 * sin(t * 2.0));
	beam = pow(clamp(beam, 0.0, 1.0), 1.7);
	float open = 0.86 + 0.14 * sin(t * 1.5 + 0.6);
	float shaft = 0.69 * open * beam * clamp((far - 16.0) / 26.0, 0.0, 1.0) * exp(-far / 150.0);
	float halo = min(0.47, max(1.35 * exp(-length(off * vec2(1.0, 1.1)) / 105.0) - 0.086, 0.0) * 0.8);
	float light = min((halo + shaft - 0.078) * 1.04, 0.60) * smoothstep(GROUND, -GROUND, off.y - 6.0);
	COLOR = vec4(tone.rgb, stepped(max(light, 0.0) * strength, 40.0, FRAGCOORD.xy));
}
