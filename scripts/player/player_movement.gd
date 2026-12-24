class_name PlayerMovement
extends Node
## R5 — Yürüme ve zıplama (Parça 3.2). Birimler piksel, 1 karo = 16 px.
## Kendi girdisini (zıplama) okur; yatay yönü oyuncu verir.

@export_group("Yürüme")
@export var max_speed: float = 130.0      ## Saniyede ~8 karo
@export var ground_accel: float = 1600.0  ## Tam hıza ~0.08 sn
@export var ground_decel: float = 2000.0  ## Tuşu bırakınca ~0.065 sn'de durur
@export var air_accel: float = 1100.0     ## Havada biraz daha az kontrol
@export var air_decel: float = 700.0

@export_group("Zıplama")
@export var jump_height: float = 48.0     ## 3 karo
@export var time_to_apex: float = 0.36    ## Tepeye çıkış süresi
@export var fall_gravity_mult: float = 1.6 ## İnişte daha hızlı düşüş (daha "sıkı" his)
@export var jump_cut_mult: float = 0.45   ## Tuş erken bırakılırsa kısa zıplama
@export var max_fall_speed: float = 380.0
@export var coyote_time: float = 0.10     ## Kenardan düştükten sonra zıplama toleransı
@export var jump_buffer_time: float = 0.12 ## Yere değmeden hemen önce basılan zıplamayı hatırla

var keeps_rise: bool = false                 ## Duvardan koptu (PlayerWallHold): tuşu bırakmak yükselişini kesmez; yere basınca biter
var _gravity: float
var _jump_velocity: float
var _coyote_timer: float = 0.0
var _buffer_timer: float = 0.0


func tick(delta: float, on_floor: bool) -> void:
	# Yükseklik ve süreden yerçekimi/hız (Inspector'da canlı ayar için her karede)
	_gravity = 2.0 * jump_height / (time_to_apex * time_to_apex)
	_jump_velocity = -2.0 * jump_height / time_to_apex
	if on_floor:
		_coyote_timer = coyote_time
		keeps_rise = false
	else:
		_coyote_timer -= delta
	if Input.is_action_just_pressed("jump"):
		_buffer_timer = jump_buffer_time
	else:
		_buffer_timer -= delta


func wants_jump() -> bool:
	return _buffer_timer > 0.0 and _coyote_timer > 0.0


## Zıplamaya az önce basıldı, daha hiçbir şeye harcanmadı
func remembers_jump() -> bool:
	return _buffer_timer > 0.0


func apply_gravity(body: CharacterBody2D, delta: float, on_floor: bool) -> void:
	if on_floor:
		return
	var g := _gravity
	if body.velocity.y > 0.0:
		g *= fall_gravity_mult
	body.velocity.y = minf(body.velocity.y + g * delta, max_fall_speed)


## Bekleyen zıplama basışı ve kenar payı silinir
func drop_jump() -> void:
	_buffer_timer = 0.0
	_coyote_timer = 0.0


## Basılan yer geride kaldı: sıradaki basış yer zıplaması olmaz
func forget_floor() -> void:
	_coyote_timer = 0.0


## Gövdeyi bu kadar yükselten hız; tuş bırakılınca kesilmez
func launch(body: CharacterBody2D, height: float) -> void:
	body.velocity.y = -sqrt(2.0 * _gravity * height)
	keeps_rise = true


## Yükselen gövde tuş basılı kalırsa daha ne kadar çıkar (birim)
func rise_left(body: CharacterBody2D, delta: float) -> float:
	var speed := maxf(-body.velocity.y, 0.0)
	return maxf(speed * speed / (2.0 * _gravity) - speed * delta / 2.0, 0.0)


## Dikey hızı `speed` olan serbest gövde bu süre sonra ne kadar aşağıda (birim); eksi: yukarıda
func drop_after(speed: float, time: float) -> float:
	var rise_time := clampf(-speed / _gravity, 0.0, time)
	var drop := speed * rise_time + _gravity * rise_time * rise_time / 2.0
	var pull := _gravity * fall_gravity_mult
	var left := time - rise_time
	var from := maxf(speed, 0.0)
	var gaining := clampf((max_fall_speed - from) / pull, 0.0, left)
	return drop + from * gaining + pull * gaining * gaining / 2.0 + max_fall_speed * (left - gaining)


func decelerate(body: CharacterBody2D, delta: float, factor: float = 1.0) -> void:
	body.velocity.x = move_toward(body.velocity.x, 0.0, ground_decel * factor * delta)


func process_free_move(body: CharacterBody2D, delta: float, on_floor: bool, dir: float, speed_mult: float) -> void:
	apply_gravity(body, delta, on_floor)
	# Zıplama
	if wants_jump():
		body.velocity.y = _jump_velocity
		_buffer_timer = 0.0
		_coyote_timer = 0.0
	# Değişken yükseklik: tuş erken bırakılırsa yükseliş kesilir
	if Input.is_action_just_released("jump") and body.velocity.y < 0.0 and not keeps_rise:
		body.velocity.y *= jump_cut_mult
	# Yatay hareket
	var rate: float
	if dir != 0.0:
		rate = ground_accel if on_floor else air_accel
	else:
		rate = ground_decel if on_floor else air_decel
	body.velocity.x = move_toward(body.velocity.x, dir * max_speed * speed_mult, rate * delta)
