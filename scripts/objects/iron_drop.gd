class_name IronDrop
extends CharacterBody2D
## Demir: ölen düşmandan düşer, yere iner; kısa bir an sonra oyuncu yaklaşınca ona uçar ve toplanır.
## Toplandığı anda kayda yazılır (Meta): kalıcıdır, ölünce kalır. Toplanmadan odadan çıkılırsa orada kalır, gider.
## Şimdilik kutu; resmi sonra gelir.

@export var value: int = 1
@export var gravity: float = 600.0
@export var fall_speed: float = 300.0
@export var floor_brake: float = 500.0       ## Yere değince yana kayışı böyle durur (birim/sn²)
@export var attract_delay: float = 0.45      ## Saçıldıktan sonra toplanmaya hazır olana kadar (sn)
@export var attract_accel: float = 1400.0
@export var max_attract_speed: float = 340.0
@export var chest: float = 16.0              ## Oyuncunun ayağından bu kadar yukarı uçar (birim)
@export var glint_rate: float = 5.0          ## Parıltının hızı

var _age: float = 0.0
var _target: Player

@onready var _visual: ColorRect = $Visual
@onready var _shine: ColorRect = $Visual/Shine
@onready var _pickup: Area2D = $Pickup
@onready var _magnet: Area2D = $Magnet


func _physics_process(delta: float) -> void:
	_age += delta
	if _target == null and _age >= attract_delay:
		for body: Node2D in _magnet.get_overlapping_bodies():
			_target = body as Player
			if _target:
				collision_mask = 0               # artık zemine takılmadan uçsun
				break
	if _target:
		var to := _target.global_position + Vector2(0.0, -chest) - global_position
		velocity = velocity.move_toward(to.normalized() * max_attract_speed, attract_accel * delta)
		global_position += velocity * delta
	else:
		velocity.y = minf(velocity.y + gravity * delta, fall_speed)
		if is_on_floor():
			velocity.x = move_toward(velocity.x, 0.0, floor_brake * delta)
		move_and_slide()
	if _age >= attract_delay:
		for body: Node2D in _pickup.get_overlapping_bodies():
			if body is Player:
				Meta.add_iron(value)
				queue_free()
				return
	_shine.color.a = 0.35 + 0.35 * sin(_age * glint_rate)
