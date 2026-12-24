class_name PlayerDash
extends Node
## R5 — Dash (Parça 3.4): Shift / K ya da aynı yön tuşuna çift basış.
## Kısa, sabit hızlı yatay atılma; isteğe bağlı dokunulmazlık. Havada bir kez.

signal started
signal ended
signal afterimage_due

@export var dash_distance: float = 72.0   ## 4.5 karo
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.45   ## Dash bitiminden itibaren bekleme
@export var dash_buffer_time: float = 0.10
@export var dash_end_speed_mult: float = 1.0 ## Dash bitince koşu hızının ne kadarı korunur
@export var invulnerable: bool = true        ## Dash sırasında düşman saldırılarından geçilir
@export var afterimage_interval: float = 0.03
@export var double_tap_dash: bool = true
@export var double_tap_window: float = 0.22

var cooldown_mult: float = 1.0    ## Totem etkileri (oyuncu ayarlar)
var cooldown_bonus: float = 0.0
var memory: float = 0.0           ## Kombo zinciri (oyuncu ayarlar): basış en az bu kadar hatırlanır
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
		_buffer_timer = maxf(dash_buffer_time, memory)
	else:
		_buffer_timer -= delta
	_check_double_tap(delta)
	if _buffer_timer <= 0.0:
		_dir_override = 0.0
	_cooldown_timer -= delta


func drop_buffer() -> void:
	_buffer_timer = 0.0


## Duvara tutunurken duvara çift basış dash sayılmaz: havadaki hak boşa gitmesin
func forget_double_tap(towards: float) -> void:
	if _dir_override == towards:
		_dir_override = 0.0
		drop_buffer()


func is_full() -> bool:
	return _cooldown_timer <= 0.0 and _air_available


## Beklemeyi ve havadaki tek dash hakkını hemen geri verir (Yel Adımı Totem'i)
func refill() -> void:
	_cooldown_timer = 0.0
	_air_available = true


func can_start(on_floor: bool) -> bool:
	return _buffer_timer > 0.0 and is_ready(on_floor)


## Tuşa şimdi basılsa dash çıkar
func is_ready(on_floor: bool) -> bool:
	return _cooldown_timer <= 0.0 and (on_floor or _air_available)


## Şimdi başlasa hangi yöne giderdi: çift basılan yön, basılı yön, bakılan yön
func aim(input_dir: float, facing: float) -> float:
	if _dir_override != 0.0:
		return _dir_override
	return signf(input_dir) if input_dir != 0.0 else facing


## Yerini sıçrayış aldı (PlayerLeap): basış harcandı, bekleme ve havadaki hak geri gelir
func hand_over() -> void:
	drop_buffer()
	_dir_override = 0.0
	refill()


func start(on_floor: bool, input_dir: float, facing: float) -> void:
	_buffer_timer = 0.0
	_timer = dash_duration
	direction = aim(input_dir, facing)
	_dir_override = 0.0
	_afterimage_timer = 0.0
	if not on_floor:
		_air_available = false
	started.emit()


## Dash karesini işler; dash bittiyse true döner
func process(body: CharacterBody2D, delta: float, run_speed: float) -> bool:
	body.velocity = Vector2(direction * dash_distance / dash_duration, 0.0)
	_afterimage_timer -= delta
	if _afterimage_timer <= 0.0:
		_afterimage_timer = afterimage_interval
		afterimage_due.emit()
	_timer -= delta
	if _timer <= 0.0 or body.is_on_wall():
		_finish()
		body.velocity.x = direction * run_speed * dash_end_speed_mult
		return true
	return false


func interrupt() -> void:
	## Hasar alınca dash kesilir (Totem indirimi uygulanmaz)
	_cooldown_timer = dash_cooldown


func _finish() -> void:
	_cooldown_timer = dash_cooldown * cooldown_mult
	if cooldown_bonus > 0.0:
		_cooldown_timer = maxf(_cooldown_timer - cooldown_bonus, 0.1)
	ended.emit()


func _check_double_tap(delta: float) -> void:
	# Aynı yöne iki hızlı basış = o yöne dash
	_last_tap_timer -= delta
	if not double_tap_dash:
		return
	var tap := 0.0
	if Input.is_action_just_pressed("move_left"):
		tap = -1.0
	elif Input.is_action_just_pressed("move_right"):
		tap = 1.0
	if tap == 0.0:
		return
	if tap == _last_tap_dir and _last_tap_timer > 0.0:
		_buffer_timer = maxf(dash_buffer_time, memory)
		_dir_override = tap
		_last_tap_dir = 0.0
	else:
		_last_tap_dir = tap
		_last_tap_timer = double_tap_window
