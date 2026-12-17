class_name CorruptionPool
extends Area2D
## Kara İz birikintisi (Parça 3.6): kısa bir uyarıdan sonra etkinleşir,
## içinde duran oyuncuya aralıklarla Kara İz biriktirir (Parça 4.4), sonra söner.

@export var arm_time: float = 0.35      ## Açılır açılmaz değil, kısa uyarıdan sonra yakar
@export var life_time: float = 3.0
@export var tick_interval: float = 0.8
@export var corruption_per_tick: int = 15

const WARN_COLOR := Color(0.35, 0.15, 0.45, 0.45)
const ARMED_COLOR := Color(0.22, 0.05, 0.3, 0.9)

var _t: float = 0.0
var _tick: float = 0.0
var _fading: bool = false

@onready var visual: ColorRect = $Visual


func _ready() -> void:
	visual.color = WARN_COLOR
	visual.scale.x = 0.2
	var tw := create_tween()
	tw.tween_property(visual, "scale:x", 1.0, 0.25)


func _physics_process(delta: float) -> void:
	_t += delta
	if _fading:
		return
	if _t >= arm_time:
		visual.color = ARMED_COLOR
		_tick -= delta
		if _tick <= 0.0:
			for a: Area2D in get_overlapping_areas():
				var hb := a as Hurtbox
				if hb:
					hb.receive_corruption(corruption_per_tick, &"pool")
					_tick = tick_interval
	if _t >= life_time:
		_fading = true
		var tw := create_tween()
		tw.tween_property(visual, "modulate:a", 0.0, 0.3)
		tw.tween_callback(queue_free)
