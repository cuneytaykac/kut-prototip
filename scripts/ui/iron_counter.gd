class_name IronCounter
extends Control
## Demir sayacı: sağ üstte külçe ve sayı. Kayıttan (Meta) okur; toplayınca külçe kısa süre büyür.
## Demir yokken de görünür: ustalığın fiyatı onunla okunur.

const IRON := Color(0.66, 0.67, 0.72)
const EDGE := Color(0.13, 0.11, 0.12)
const SHINE := Color(1.0, 0.96, 0.86)
const AT := Vector2(444.0, 8.0)              ## Külçenin sol üst köşesi (480'lik ekranda)
const INGOT := Vector2(9.0, 6.0)
const PULSE_RATE := 4.0

var amount: int = 0
var _pulse: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	amount = Meta.iron
	Meta.iron_changed.connect(_on_iron_changed)


func _process(delta: float) -> void:
	if _pulse > 0.0:
		_pulse = maxf(_pulse - delta * PULSE_RATE, 0.0)
		queue_redraw()


func _on_iron_changed(now: int) -> void:
	if now > amount:
		_pulse = 1.0
	amount = now
	queue_redraw()


func _draw() -> void:
	var grow := roundf(_pulse * 2.0)
	var box := Rect2(AT, INGOT).grow(grow)
	draw_rect(box.grow(1.0), EDGE)
	draw_rect(box, IRON)
	draw_rect(Rect2(box.position + Vector2(2.0, 1.0), Vector2(box.size.x - 5.0, 1.0)), SHINE)
	var font := ThemeDB.fallback_font
	var at := AT + Vector2(INGOT.x + 5.0, 7.0)
	draw_string_outline(font, at, str(amount), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 3, EDGE)
	draw_string(font, at, str(amount), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, SHINE)
