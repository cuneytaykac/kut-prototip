class_name KutSpark
extends CharacterBody2D
## Parça 4.2 — Kut Kıvılcımı
## Yenilen düşmandan saçılır, yere düşer; kısa bir an sonra oyuncu Mıknatıs alanına girince ona uçar ve toplanır.

@export var value: int = 1
@export var gravity: float = 600.0
@export var attract_delay: float = 0.35   ## Saçıldıktan sonra toplanmaya hazır olana kadar
@export var attract_accel: float = 1400.0
@export var max_attract_speed: float = 340.0

var _age: float = 0.0
var _target: Player = null

@onready var visual: ColorRect = $Visual
@onready var pickup: Area2D = $Pickup
@onready var magnet: Area2D = $Magnet   ## ~3.5 karo yarıçap


func _physics_process(delta: float) -> void:
	_age += delta
	if _target == null and _age >= attract_delay:
		for b: Node2D in magnet.get_overlapping_bodies():
			_target = b as Player
			if _target:
				collision_mask = 0  # artık zemine takılmadan uçsun
				break

	if _target:
		var to := _target.global_position + Vector2(0, -16) - global_position  # göğüs hizası
		velocity = velocity.move_toward(to.normalized() * max_attract_speed, attract_accel * delta)
		global_position += velocity * delta
	else:
		velocity.y = minf(velocity.y + gravity * delta, 300.0)
		if is_on_floor():
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
		move_and_slide()

	if _age >= attract_delay:
		for b: Node2D in pickup.get_overlapping_bodies():
			var collector := b as Player
			if collector:
				collector.add_sparks(value)
				queue_free()
				return

	# Hafif parıltı
	visual.color = Color(1.0, 0.72 + 0.2 * sin(_age * 12.0), 0.3, 1)
