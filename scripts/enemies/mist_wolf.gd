class_name MistWolf
extends Enemy
## Sis Kurdu — hızlı atılma / kaçınma testi (Parça 3.6)
## Döngü: devriye → oyuncuyu görünce sinme (uyarı) → hızlı atılma (ısırık) → toparlanma (açık pencere)
## Sinme anında morarır ve gözü kızarır: dash ile içinden geç ya da geri çekil, toparlanırken vur.

@export var patrol_speed: float = 30.0
@export var patrol_range: float = 40.0
@export var telegraph_time: float = 0.45   ## Uyarı süresi (sinme)
@export var lunge_speed: float = 550.0     ## Atılma hızı (~150 px)
@export var lunge_time: float = 0.28
@export var recover_time: float = 0.70     ## Açık pencere: vurulmaya en müsait an
@export var attack_cooldown: float = 0.5
@export var bite_damage: int = 1

enum State { PATROL, TELEGRAPH, LUNGE, RECOVER }

const TELEGRAPH_COLOR := Color(0.45, 0.25, 0.55, 1)
const RECOVER_COLOR := Color(0.2, 0.22, 0.28, 1)
const EYE_NORMAL := Color(0.7, 0.85, 0.9, 1)
const EYE_ALERT := Color(1.0, 0.25, 0.25, 1)

var state: State = State.PATROL
var _timer: float = 0.0
var _cooldown: float = 0.0
var _dir: float = -1.0
var _patrol_dir: float = 1.0

@onready var eye: ColorRect = $Eye
@onready var bite: Area2D = $Bite


func _ready() -> void:
	super()
	_enter(State.PATROL)


func _physics_process(delta: float) -> void:
	if dead:
		return
	apply_gravity(delta)
	_cooldown -= delta
	_timer -= delta
	if _knock_timer > 0.0:
		_knock_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
		move_and_slide()
		return
	var p := target()
	match state:
		State.PATROL:
			if absf(global_position.x - spawn_position.x) > patrol_range:
				_patrol_dir = -signf(global_position.x - spawn_position.x)
			velocity.x = _patrol_dir * patrol_speed
			_face(_patrol_dir)
			if p and _cooldown <= 0.0:
				_enter(State.TELEGRAPH)
		State.TELEGRAPH:
			velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
			if p:
				_face(signf(p.global_position.x - global_position.x))
			if _timer <= 0.0:
				_enter(State.LUNGE)
		State.LUNGE:
			velocity.x = _dir * lunge_speed
			damage_overlapping(bite, bite_damage)
			if _timer <= 0.0 or is_on_wall():
				_enter(State.RECOVER)
		State.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
			if _timer <= 0.0:
				_enter(State.PATROL)
	move_and_slide()


func _face(d: float) -> void:
	if d == 0.0:
		return
	_dir = d
	eye.position.x = 8.0 if _dir > 0.0 else -11.0
	bite.position.x = 14.0 * _dir


func _enter(s: State) -> void:
	state = s
	match s:
		State.PATROL:
			_cooldown = attack_cooldown
			eye.color = EYE_NORMAL
			body.offset_top = -14.0
		State.TELEGRAPH:
			_timer = telegraph_time
			eye.color = EYE_ALERT
			body.offset_top = -10.0   # siner
		State.LUNGE:
			_timer = lunge_time
			body.offset_top = -12.0
		State.RECOVER:
			_timer = recover_time
			eye.color = EYE_NORMAL
			body.offset_top = -14.0
	body.color = current_color()


func current_color() -> Color:
	match state:
		State.TELEGRAPH:
			return TELEGRAPH_COLOR
		State.RECOVER:
			return RECOVER_COLOR
	return base_color


func _on_respawn() -> void:
	_enter(State.PATROL)
