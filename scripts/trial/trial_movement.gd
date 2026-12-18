class_name TrialMovement
extends Node
## Isı denemesi: yürüme ve zıplama. PlayerMovement ile aynı hesap; sayılar HeatTrialConfig'ten.

var config: HeatTrialConfig
var _gravity: float
var _jump_velocity: float
var _coyote_timer: float = 0.0
var _buffer_timer: float = 0.0


## hold_jump: vuruş savrulurken basılan zıplama unutulmaz, toparlanma başlayınca çıkar
func tick(delta: float, on_floor: bool, hold_jump: bool) -> void:
	_gravity = 2.0 * config.jump_height / (config.time_to_apex * config.time_to_apex)
	_jump_velocity = -2.0 * config.jump_height / config.time_to_apex
	if on_floor:
		_coyote_timer = config.coyote_time
	else:
		_coyote_timer -= delta
	if Input.is_action_just_pressed("jump"):
		_buffer_timer = config.jump_buffer_time
	elif not hold_jump:
		_buffer_timer -= delta


func wants_jump() -> bool:
	return _buffer_timer > 0.0 and _coyote_timer > 0.0


func apply_gravity(body: CharacterBody2D, delta: float, on_floor: bool) -> void:
	if on_floor:
		return
	var g := _gravity
	if body.velocity.y > 0.0:
		g *= config.fall_gravity_mult
	body.velocity.y = minf(body.velocity.y + g * delta, config.max_fall_speed)


func decelerate(body: CharacterBody2D, delta: float, factor: float = 1.0) -> void:
	body.velocity.x = move_toward(body.velocity.x, 0.0, config.ground_decel * factor * delta)


func process_free_move(body: CharacterBody2D, delta: float, on_floor: bool, dir: float, speed_mult: float) -> void:
	apply_gravity(body, delta, on_floor)
	if wants_jump():
		body.velocity.y = _jump_velocity
		_buffer_timer = 0.0
		_coyote_timer = 0.0
	# Değişken yükseklik: tuş erken bırakılırsa yükseliş kesilir
	if Input.is_action_just_released("jump") and body.velocity.y < 0.0:
		body.velocity.y *= config.jump_cut_mult
	var rate: float
	if dir != 0.0:
		rate = config.ground_accel if on_floor else config.air_accel
	else:
		rate = config.ground_decel if on_floor else config.air_decel
	body.velocity.x = move_toward(body.velocity.x, dir * config.max_speed * speed_mult, rate * delta)
