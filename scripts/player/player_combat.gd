class_name PlayerCombat
extends Node
## R5 — Vuruş kombosu (Parça 3.5): J / sol fare tuşu. 3 vuruş, veriler data/player_combo.tres.
## Vuruş alanına giren Hurtbox'lara HitData gönderir; isabette hit_landed yayar.

signal hit_landed(step: AttackStep)

enum Phase { NONE, STARTUP, ACTIVE, RECOVERY }

@export var combo: AttackCombo
@export var hitbox: Area2D
@export var hitbox_shape: CollisionShape2D
@export var slash: ColorRect
@export var attack_buffer_time: float = 0.20 ## Vuruş sürerken basılan sonraki vuruşu hatırla
@export var combo_grace: float = 0.25        ## Son vuruştan sonra kombonun devam edebildiği süre

var phase: Phase = Phase.NONE
var _index: int = 0
var _phase_timer: float = 0.0
var _buffer_timer: float = 0.0
var _grace_timer: float = 0.0
var _hit_targets: Array[Hurtbox] = []
var facing: float = 1.0          ## Bu vuruşun yönü (zincirlenen vuruş yeni yönü alabilir)


func _ready() -> void:
	slash.visible = false


func is_attacking() -> bool:
	return phase != Phase.NONE


func in_recovery() -> bool:
	return phase == Phase.RECOVERY


func tick(delta: float) -> void:
	if Input.is_action_just_pressed("attack"):
		_buffer_timer = attack_buffer_time
	else:
		_buffer_timer -= delta
	_grace_timer -= delta


func wants_attack() -> bool:
	return _buffer_timer > 0.0


func start_next(dir: float) -> void:
	if _grace_timer <= 0.0:
		_index = 0
	_start(_index, dir)


func _start(index: int, dir: float) -> void:
	facing = dir
	_index = index
	_buffer_timer = 0.0
	_hit_targets.clear()
	var s := _step()
	(hitbox_shape.shape as RectangleShape2D).size = s.hitbox_size
	hitbox.position = Vector2(s.hitbox_offset.x * facing, s.hitbox_offset.y)
	slash.size = s.hitbox_size
	slash.position = -s.hitbox_size / 2.0
	slash.color = Color(1.0, 0.8, 0.45, 0.75) if s.heavy else Color(1, 1, 1, 0.6)
	_set_phase(Phase.STARTUP, s.startup, null)


## Vuruş karesini işler (yerçekimi ve yavaşlama oyuncuda).
## chain_facing: zincirlenen sonraki vuruşun yönü (o an basılı yön tuşu)
func process(body: CharacterBody2D, delta: float, chain_facing: float) -> void:
	if phase == Phase.ACTIVE:
		_check_hits()
	_phase_timer -= delta
	if _phase_timer > 0.0:
		return
	var s := _step()
	match phase:
		Phase.STARTUP:
			_set_phase(Phase.ACTIVE, s.active, body)
		Phase.ACTIVE:
			_set_phase(Phase.RECOVERY, s.recovery, body)
		Phase.RECOVERY:
			end(true, chain_facing)


func end(completed: bool, chain_facing: float = 0.0) -> void:
	phase = Phase.NONE
	slash.visible = false
	if completed and _index < combo.steps.size() - 1:
		# Sonraki vuruşa geçilebilir: hemen basılmışsa zincirlenir
		_index += 1
		_grace_timer = combo_grace
		if _buffer_timer > 0.0:
			_start(_index, chain_facing if chain_facing != 0.0 else facing)
	else:
		_index = 0
		_grace_timer = 0.0


func _step() -> AttackStep:
	return combo.steps[_index]


func _set_phase(p: Phase, duration: float, body: CharacterBody2D) -> void:
	phase = p
	_phase_timer = duration
	slash.visible = p == Phase.ACTIVE
	if p == Phase.ACTIVE and body:
		body.velocity.x = facing * _step().lunge  # vuruşla birlikte küçük ileri adım


func _check_hits() -> void:
	var s := _step()
	for area: Area2D in hitbox.get_overlapping_areas():
		var target := area as Hurtbox
		if target == null or not target.active or target in _hit_targets:
			continue
		_hit_targets.append(target)
		target.receive_hit(HitData.create(s.damage, facing, s.knockback, hitbox.global_position.x))
		hit_landed.emit(s)
