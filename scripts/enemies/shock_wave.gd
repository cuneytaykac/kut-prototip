class_name ShockWave
extends Area2D
## 4.9 — Kara Sis Yere Vuruşu'nun şok dalgası: zeminde tek yöne ilerler, duvara çarpınca söner.
## Değdiği oyuncuya hasar + Kara İz verir (oyuncunun dokunulmazlığı tekrarları engeller).

const SIZE := Vector2(16, 14)

var direction: float = 1.0
var speed: float = 200.0
var damage: int = 1
var corruption: int = 10
var _visual: ColorRect


func _ready() -> void:
	collision_layer = 0
	collision_mask = 8   # oyuncu Hurtbox'ı
	monitorable = false
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = SIZE
	shape.shape = rect
	shape.position = Vector2(0, -SIZE.y / 2.0)
	add_child(shape)
	_visual = ColorRect.new()
	_visual.position = Vector2(-SIZE.x / 2.0, -SIZE.y)
	_visual.size = SIZE
	_visual.color = Color(0.56, 0.36, 0.82, 1)
	_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_visual)


func _physics_process(delta: float) -> void:
	var step := direction * speed * delta
	# Önünde duvar var mı (sadece dünya katmanı)
	var from := global_position + Vector2(0, -SIZE.y / 2.0)
	var query := PhysicsRayQueryParameters2D.create(from, from + Vector2(direction * (SIZE.x / 2.0 + absf(step)), 0), HitPath.SOLID)
	if not get_world_2d().direct_space_state.intersect_ray(query).is_empty():
		queue_free()
		return
	position.x += step
	_visual.modulate.a = 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.03)
	for a: Area2D in get_overlapping_areas():
		var hb := a as Hurtbox
		if hb and HitPath.is_open(self, hb):
			hb.receive_hit(HitData.create(damage, direction, 0.0, global_position.x - direction * 8.0, corruption))
