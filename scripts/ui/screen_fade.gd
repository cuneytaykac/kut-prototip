class_name ScreenFade
extends CanvasLayer
## Ölümde ekranı kısa süre karartan perde

@export var hold_time: float = 0.25
@export var reveal_time: float = 0.6

var _rect: ColorRect


func _ready() -> void:
	_rect = ColorRect.new()
	_rect.color = Color(0.05, 0.04, 0.06, 1)
	_rect.size = Vector2(480, 270)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.modulate.a = 0.0
	add_child(_rect)


func cover_then_reveal() -> void:
	_rect.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(hold_time)
	tw.tween_property(_rect, "modulate:a", 0.0, reveal_time)
