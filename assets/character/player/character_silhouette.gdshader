shader_type canvas_item;
// Katmanları tek renkli siluete çevirir (dash gölgesi). Saydamlığı üstteki CanvasGroup verir.

uniform vec4 silhouette_color : source_color = vec4(1.0);

void fragment() {
	COLOR = vec4(silhouette_color.rgb, step(0.5, texture(TEXTURE, UV).a));
}
