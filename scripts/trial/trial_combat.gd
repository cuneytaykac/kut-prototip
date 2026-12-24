class_name TrialCombat
extends Node
## Isı denemesi: üçlü kombo, basılı tutunca ağır vuruş, akkorken basılı tutunca su verme.
## Tuşa basınca ilk vuruş beklemeden çıkar; tuş hâlâ basılıysa ağır vuruş (ya da su verme) toplanır.

signal strike_landed(strike: TrialStrike, stage: TrialHeat.Stage, at: Vector2)

enum Phase { NONE, STARTUP, ACTIVE, RECOVERY }
enum Kind { COMBO, HEAVY, QUENCH }

@export var hitbox: Area2D
@export var hitbox_shape: CollisionShape2D
@export var slash: ColorRect

var config: HeatTrialConfig
var heat: TrialHeat
var phase: Phase = Phase.NONE
var kind: Kind = Kind.COMBO
var facing: float = 1.0
var _strike: TrialStrike
var _index: int = 0
var _damage: int = 1
var _stage: TrialHeat.Stage = TrialHeat.Stage.COLD  ## Vuruş savrulduğu andaki hâl
var _phase_timer: float = 0.0
var _phase_length: float = 1.0
var _buffer_timer: float = 0.0
var _grace_timer: float = 0.0
var _hold_timer: float = 0.0
var _hold_armed: bool = false
var _pressed_white: bool = false     ## Tuşa basıldığında silah akkor muydu
var _hit_targets: Array[TrialHurtbox] = []


func _ready() -> void:
	slash.visible = false
	hitbox_shape.shape = RectangleShape2D.new()


func is_striking() -> bool:
	return phase != Phase.NONE


func in_recovery() -> bool:
	return phase == Phase.RECOVERY


## Vuruş savruluyor (hazırlık ya da isabet anı), toparlanma henüz başlamadı
func is_committed() -> bool:
	return phase == Phase.STARTUP or phase == Phase.ACTIVE


func current_strike() -> TrialStrike:
	return _strike


## Vuruş aşamasının ne kadarı geçti (0–1); kılıç kutusunun açısı buna bakar
func phase_ratio() -> float:
	return clampf(1.0 - _phase_timer / maxf(_phase_length, 0.001), 0.0, 1.0)


## Basılı tutma ne kadar doldu (0–1)
func hold_ratio() -> float:
	return clampf(_hold_timer / config.hold_time, 0.0, 1.0) if _hold_armed else 0.0


func tick(delta: float) -> void:
	if Input.is_action_just_pressed("attack"):
		_buffer_timer = config.attack_buffer_time
		_hold_timer = 0.0
		_hold_armed = true
		_pressed_white = heat.is_white()
	else:
		_buffer_timer -= delta
		_hold_timer += delta
	if not Input.is_action_pressed("attack"):
		_hold_armed = false
	_grace_timer -= delta


func wants_strike() -> bool:
	return _buffer_timer > 0.0


func wants_held_strike() -> bool:
	return _hold_armed and _hold_timer >= config.hold_time


func start_next(dir: float) -> void:
	if _grace_timer <= 0.0:
		_index = 0
	_start(Kind.COMBO, config.combo[_index], dir)


func start_held(dir: float) -> void:
	_hold_armed = false
	# Akkordan önce basılmış tuş su vermez: akkora giren oyuncu ısısını istemeden boşaltmasın
	if heat.is_white() and _pressed_white:
		heat.clock_paused = true  # son anda basılan su verme, savrulurken sönmesin
		_start(Kind.QUENCH, config.quench, dir)
	else:
		_start(Kind.HEAVY, config.heavy, dir)


func _start(p_kind: Kind, strike: TrialStrike, dir: float) -> void:
	kind = p_kind
	_strike = strike
	facing = dir
	_buffer_timer = 0.0
	_hit_targets.clear()
	(hitbox_shape.shape as RectangleShape2D).size = strike.hitbox_size
	hitbox.position = Vector2(strike.hitbox_offset.x * facing, strike.hitbox_offset.y)
	slash.size = strike.hitbox_size
	slash.position = -strike.hitbox_size / 2.0
	_set_phase(Phase.STARTUP, strike.startup)


## Vuruş karesini işler (yerçekimi ve yavaşlama oyuncuda).
## chain_facing: zincirlenen sonraki vuruşun yönü (o an basılı yön tuşu)
func process(body: CharacterBody2D, delta: float, chain_facing: float) -> void:
	if phase == Phase.ACTIVE:
		_check_hits()
	_phase_timer -= delta
	if _phase_timer > 0.0:
		return
	match phase:
		Phase.STARTUP:
			_stage = heat.stage
			_damage = _release_damage()
			_set_phase(Phase.ACTIVE, _strike.active)
			body.velocity.x = facing * _strike.lunge  # vuruşla birlikte küçük ileri adım
		Phase.ACTIVE:
			_set_phase(Phase.RECOVERY, _strike.recovery)
		Phase.RECOVERY:
			end(true, chain_facing)


## Vuruşun hasarı savrulduğu anda belli olur. Su verme bütün ısıyı burada harcar (boşa gitse de).
func _release_damage() -> int:
	if kind == Kind.QUENCH and heat.is_white():
		heat.clock_paused = false
		return _strike.damage + heat.quench() * config.quench_damage_per_second
	return _strike.damage + (config.white_damage_bonus if heat.is_white() else 0)


func end(completed: bool, chain_facing: float = 0.0) -> void:
	phase = Phase.NONE
	heat.clock_paused = false
	slash.visible = false
	if completed and kind == Kind.COMBO and _index < config.combo.size() - 1:
		# Sonraki vuruşa geçilebilir: hemen basılmışsa zincirlenir
		_index += 1
		_grace_timer = config.combo_grace
		if _buffer_timer > 0.0:
			_start(Kind.COMBO, config.combo[_index], chain_facing if chain_facing != 0.0 else facing)
	else:
		_index = 0
		_grace_timer = 0.0


func _set_phase(p: Phase, duration: float) -> void:
	phase = p
	_phase_timer = duration
	_phase_length = duration
	slash.visible = p == Phase.ACTIVE


func _check_hits() -> void:
	for area: Area2D in hitbox.get_overlapping_areas():
		var target := area as TrialHurtbox
		if target == null or not target.active or target in _hit_targets or not HitPath.is_open(hitbox.get_parent() as CollisionObject2D, target):
			continue
		_hit_targets.append(target)
		target.receive(TrialHit.create(_damage, facing, _strike.knockback))
		strike_landed.emit(_strike, _stage, target.global_position)
