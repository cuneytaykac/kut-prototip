class_name RoomBanner
extends CanvasLayer
## 4.11 — Odaya girince üstte kısa süre oda adı görünür ("Oda 3 · Mühür Kayası").
## Oyuncu nerede olduğunu ve ilerlediğini anlasın diye; Events.room_entered'ı dinler.

@export var show_time: float = 1.6
@export var fade_time: float = 0.5

var _label: Label
var _tween: Tween


func _ready() -> void:
	_label = Label.new()
	_label.position = Vector2(0, 46)
	_label.size = Vector2(480, 16)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override("font_size", 12)
	_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.6))
	_label.add_theme_color_override("font_outline_color", Color(0.06, 0.05, 0.07))
	_label.add_theme_constant_override("outline_size", 3)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.modulate.a = 0.0
	add_child(_label)
	Events.room_entered.connect(_on_room_entered)


func _on_room_entered(_room_id: String, title: String) -> void:
	_label.text = title
	if _tween:
		_tween.kill()
	_label.modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(_label, "modulate:a", 1.0, 0.25)
	_tween.tween_interval(show_time)
	_tween.tween_property(_label, "modulate:a", 0.0, fade_time)
