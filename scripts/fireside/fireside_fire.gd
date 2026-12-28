class_name FiresideFire
extends FiresideStation
## Ateşin kendisi. Evdeki hep yanar; yoldaki sönüktür, kılıçla vurunca yanar. Işığın içi güvenlidir.

const ASH := Color(0.36, 0.33, 0.34)
const EMBER := Color(0.93, 0.42, 0.14)
const FLAME := Color(1.0, 0.72, 0.24)
const CORE := Color(1.0, 0.93, 0.66)
const LIGHT := Color(1.0, 0.72, 0.36, 0.1)
const TONGUES := 3                           ## Alev dili sayısı
const FLICKER := 7.0                         ## Titreme hızı

@export var lit_line: String = "Ateş. Işığın içi güvenli."
@export var dark_line: String = "Sönük ateş. Kılıcınla yak."


func is_awake() -> bool:
	return true                              # ateş hep vurulabilir: sönükken yakılır


func strike() -> void:
	if site.is_lit:
		flash(false)
		return
	site.light()
	flash(true)


func line() -> String:
	return lit_line if site.is_lit else dark_line


func tint() -> Color:
	return EMBER if site.is_lit else ASH


func _draw_detail() -> void:
	if not site.is_lit:
		return
	draw_circle(Vector2(0.0, -size.y * 0.5), site.rules.light_radius, LIGHT)
	draw_circle(Vector2(0.0, -size.y * 0.5), site.rules.light_radius * 0.55, LIGHT)
	var width := size.x / TONGUES
	for index: int in TONGUES:
		var beat := 0.5 + 0.5 * sin(_age * FLICKER + index * 2.1)
		var height := size.y * (0.7 + 0.6 * beat)
		var left := -size.x * 0.5 + index * width
		draw_rect(Rect2(left, -size.y - height * 0.5, width, height * 0.5 + 2.0), FLAME)
		draw_rect(Rect2(left + 1.0, -size.y - height * 0.2, width - 2.0, height * 0.2 + 2.0), CORE)
