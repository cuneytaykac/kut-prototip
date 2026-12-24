class_name TrialKormos
extends CharacterBody2D
## Isı denemesi: kutu körmös. Döngü ve süreler bugünkü Sis Kurdu ile aynı:
## devriye → siner ve parlar (işaret) → düz hatta atılır → toparlanır (açık kaldığı an).
## Her atılma en çok bir kez sayılır.

signal died(kormos: TrialKormos)

enum State { PATROL, TELEGRAPH, LUNGE, RECOVER, DEAD }

const IDLE_COLOR := Color(0.28, 0.3, 0.4, 1)
const RECOVER_COLOR := Color(0.18, 0.19, 0.25, 1)
const SIGNAL_COLOR := Color(0.55, 0.95, 0.9, 1)   ## Kılıcın kızılıyla ve mor saldırıyla karışmayan işaret rengi
const EYE_IDLE := Color(0.7, 0.85, 0.9, 1)
const EYE_SIGNAL := Color(1, 1, 1, 1)

var config: HeatTrialConfig
var player: TrialPlayer
var attack_permit: Callable                        ## () -> bool: şimdi saldırabilir miyim?
var state: State = State.PATROL
var hp: int = 1
var _home_x: float = 0.0
var _timer: float = 0.0
var _cooldown: float = 0.0
var _knock_timer: float = 0.0
var _hit_flash: float = 0.0
var _dir: float = -1.0
var _patrol_dir: float = 1.0
var _attack_spent: bool = false

@onready var body: ColorRect = $Body
@onready var eye: ColorRect = $Eye
@onready var hurtbox: TrialHurtbox = $Hurtbox
@onready var bite: Area2D = $Bite


func _ready() -> void:
	hp = config.kormos_max_hp
	_home_x = global_position.x
	hurtbox.hit_received.connect(_on_hit_received)
	_enter(State.PATROL)


func is_attacking() -> bool:
	return state == State.TELEGRAPH or state == State.LUNGE


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + config.kormos_gravity * delta, 400.0)
	_cooldown -= delta
	_timer -= delta
	_hit_flash -= delta
	if _knock_timer > 0.0:
		_knock_timer -= delta
		velocity.x = move_toward(velocity.x, 0.0, 1200.0 * delta)
		move_and_slide()
		return
	match state:
		State.PATROL:
			_process_patrol()
		State.TELEGRAPH:
			velocity.x = move_toward(velocity.x, 0.0, 1500.0 * delta)
			_face(signf(player.global_position.x - global_position.x))
			if _timer <= 0.0:
				_enter(State.LUNGE)
		State.LUNGE:
			velocity.x = _dir * config.kormos_lunge_speed
			_try_bite()
			if state == State.LUNGE and (_timer <= 0.0 or is_on_wall()):
				_enter(State.RECOVER)
		State.RECOVER:
			velocity.x = move_toward(velocity.x, 0.0, 1800.0 * delta)
			if _timer <= 0.0:
				_enter(State.PATROL)
	move_and_slide()


func _process_patrol() -> void:
	var from_home := global_position.x - _home_x
	if absf(from_home) > config.kormos_patrol_range:
		_patrol_dir = -signf(from_home)
	velocity.x = _patrol_dir * config.kormos_patrol_speed
	_face(_patrol_dir)
	if _cooldown <= 0.0 and _sees_player() and attack_permit.call():
		_enter(State.TELEGRAPH)


func _sees_player() -> bool:
	if player.state == TrialPlayer.State.DEAD:
		return false
	var gap := (player.global_position - global_position).abs()
	return gap.x <= config.kormos_sight.x and gap.y <= config.kormos_sight.y


func _try_bite() -> void:
	if _attack_spent:
		return
	for area: Area2D in bite.get_overlapping_areas():
		var target := area as TrialHurtbox
		if target == null or not HitPath.is_open(self, target):
			continue
		var hit := TrialHit.create(config.kormos_damage, _dir, 0.0)
		target.receive(hit)
		_attack_spent = hit.landed
		return


func _face(d: float) -> void:
	if d == 0.0:
		return
	_dir = d
	eye.position.x = 8.0 if _dir > 0.0 else -11.0
	bite.position.x = 14.0 * _dir


func _enter(s: State) -> void:
	state = s
	body.offset_top = -14.0
	match s:
		State.PATROL:
			_cooldown = config.kormos_cooldown
		State.TELEGRAPH:
			_timer = config.kormos_telegraph_time
			body.offset_top = -10.0   # siner
		State.LUNGE:
			_timer = config.kormos_lunge_time
			_attack_spent = false
			body.offset_top = -12.0
		State.RECOVER:
			_timer = config.kormos_recover_time


func _process(_delta: float) -> void:
	if state == State.DEAD:
		return
	body.color = Color.WHITE if _hit_flash > 0.0 else _state_color()
	eye.color = EYE_SIGNAL if is_attacking() else EYE_IDLE


func _state_color() -> Color:
	match state:
		State.TELEGRAPH:
			# Atılma yaklaştıkça parlar: oyuncu anı renkten okur
			var charge := 1.0 - _timer / config.kormos_telegraph_time
			return IDLE_COLOR.lerp(SIGNAL_COLOR, clampf(0.25 + charge * 0.75, 0.0, 1.0))
		State.LUNGE:
			return SIGNAL_COLOR
		State.RECOVER:
			return RECOVER_COLOR
	return IDLE_COLOR


func _on_hit_received(hit: TrialHit) -> void:
	hit.landed = true
	hp -= hit.damage
	velocity.x = hit.direction * hit.knockback * config.kormos_knockback_mult
	_knock_timer = 0.12
	_hit_flash = 0.08
	if hp <= 0:
		_die()


func _die() -> void:
	state = State.DEAD
	hurtbox.active = false
	died.emit(self)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.3)
	tw.tween_callback(queue_free)
