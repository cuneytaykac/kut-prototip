class_name CorruptionShade
extends Enemy
## Kara İz Gölgesi — alan baskısı testi (Parça 3.6)
## Yavaşça yaklaşır, dokunana zarar verir. Belirli aralıklarla titreyip (uyarı)
## oyuncunun durduğu yere bir Kara İz birikintisi açar; oyuncuyu hareket etmeye zorlar.
## Parça 4.4: Birikinti can değil Kara İz biriktirir; dokunuş 1 can + Kara İz.

@export var move_speed: float = 28.0
@export var keep_distance: float = 36.0
@export var cast_interval: float = 3.2     ## İki birikinti arası süre
@export var telegraph_time: float = 0.6    ## Birikinti öncesi uyarı (titreme)
@export var contact_damage: int = 1
@export var contact_corruption: int = 8    ## Dokunuşta ek Kara İz (hasar işlenirse)
@export var pool_scene: PackedScene

const TELEGRAPH_COLOR := Color(0.6, 0.3, 0.8, 1)

var _cast_timer: float = 1.5
var _telegraph: float = 0.0
var _time: float = 0.0

@onready var touch: Area2D = $Touch


func _physics_process(delta: float) -> void:
	if dead:
		return
	_time += delta
	body.position.y = -26.0 + roundf(sin(_time * 3.0) * 2.0)  # süzülme
	if _knock_timer > 0.0:
		_knock_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
		move_and_slide()
		return
	damage_overlapping(touch, contact_damage, contact_corruption)
	var p := target()
	if _telegraph > 0.0:
		_telegraph -= delta
		velocity.x = 0.0
		body.color = base_color.lerp(TELEGRAPH_COLOR, 0.5 + 0.5 * sin(_time * 30.0))
		if _telegraph <= 0.0:
			body.color = base_color
			_cast(p)
	elif p:
		var dx := p.global_position.x - global_position.x
		velocity.x = signf(dx) * move_speed if absf(dx) > keep_distance else 0.0
		_cast_timer -= delta
		if _cast_timer <= 0.0:
			_telegraph = telegraph_time
			_cast_timer = cast_interval
	else:
		velocity.x = 0.0
	move_and_slide()


func _cast(p: Node2D) -> void:
	if p == null or pool_scene == null:
		return
	var pool := pool_scene.instantiate() as Node2D
	# Oyuncunun altındaki zemini bul
	var space := get_world_2d().direct_space_state
	var q := PhysicsRayQueryParameters2D.create(p.global_position + Vector2(0, -4), p.global_position + Vector2(0, 300), 1)
	var hit := space.intersect_ray(q)
	get_parent().add_child(pool)
	pool.global_position = hit.position if hit else p.global_position


func _on_respawn() -> void:
	_cast_timer = 1.5
	_telegraph = 0.0
