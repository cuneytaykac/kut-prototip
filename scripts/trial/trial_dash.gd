class_name TrialDash
extends Node
## Isı denemesi: atılma. PlayerDash ile aynı hesap; sayılar HeatTrialConfig'ten.
## Atılırken dokunulmazlık vardır. Havada bir kez.

signal afterimage_due

var config: HeatTrialConfig
var direction: float = 1.0
var _timer: float = 0.0
var _cooldown_timer: float = 0.0
var _buffer_timer: float = 0.0
var _air_available: bool = true
var _afterimage_timer: float = 0.0
var _last_tap_dir: float = 0.0
var _last_tap_timer: float = 0.0
var _dir_override: float = 0.0


func tick(delta: float, on_floor: bool) -> void:
	if on_floor:
		_air_available = true
	if Input.is_action_just_pressed("dash"):
		_buffer_timer = config.dash_buffer_time
	else:
		_buffer_timer -= delta
	_check_double_tap(delta)
	if _buffer_timer <= 0.0:
		_dir_override = 0.0
	_cooldown_timer -= delta


func can_start(on_floor: bool) -> bool:
	return _buffer_timer > 0.0 and _cooldown_timer <= 0.0 and (on_floor or _air_available)


func start(on_floor: bool, input_dir: float, facing: float) -> void:
	_buffer_timer = 0.0
	_timer = config.dash_duration
	if _dir_override != 0.0:
		direction = _dir_override
	elif input_dir != 0.0:
		direction = signf(input_dir)
	else:
		direction = facing
	_dir_override = 0.0
	_afterimage_timer = 0.0
	if not on_floor:
		_air_available = false


## Atılma karesini işler; atılma bittiyse true döner
func process(body: CharacterBody2D, delta: float) -> bool:
	body.velocity = Vector2(direction * config.dash_distance / config.dash_duration, 0.0)
	_afterimage_timer -= delta
	if _afterimage_timer <= 0.0:
		_afterimage_timer = config.afterimage_interval
		afterimage_due.emit()
	_timer -= delta
	if _timer <= 0.0 or body.is_on_wall():
		_cooldown_timer = config.dash_cooldown
		body.velocity.x = direction * config.max_speed * config.dash_end_speed_mult
		return true
	return false


func _check_double_tap(delta: float) -> void:
	# Aynı yöne iki hızlı basış = o yöne atılma
	_last_tap_timer -= delta
	if not config.double_tap_dash:
		return
	var tap := 0.0
	if Input.is_action_just_pressed("move_left"):
		tap = -1.0
	elif Input.is_action_just_pressed("move_right"):
		tap = 1.0
	if tap == 0.0:
		return
	if tap == _last_tap_dir and _last_tap_timer > 0.0:
		_buffer_timer = config.dash_buffer_time
		_dir_override = tap
		_last_tap_dir = 0.0
	else:
		_last_tap_dir = tap
		_last_tap_timer = config.double_tap_window
