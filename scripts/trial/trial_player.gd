class_name TrialPlayer
extends CharacterBody2D
## Isı denemesi: kutu oyuncu. Durum makinesi; iş bileşenlerdedir (Movement, Dash, DashCut, Heat, Combat, Fx, Audio).
## Savunma yalnız atılma ve zıplamadır; ikisi de vuruşu keser, oyuncu yerinde beklemez.

signal hp_changed(hp: int, max_hp: int)

enum State { MOVE, DASH, STRIKE, HURT, DEAD }

const DASH_COLOR := Color(0.85, 0.85, 0.9, 1)
const HURT_COLOR := Color(0.85, 0.2, 0.3, 1)
const DEAD_COLOR := Color(0.2, 0.2, 0.22, 1)
const SPARK_RED := Color(1.0, 0.5, 0.15, 1)
const SPARK_WHITE := Color(1.0, 0.92, 0.6, 1)
const STEAM := Color(0.85, 0.9, 0.95, 0.7)

@export var config: HeatTrialConfig

var state: State = State.MOVE
var facing: float = 1.0
var hp: int = 0
var _spawn_position: Vector2
var _state_timer: float = 0.0
var _iframe_timer: float = 0.0

@onready var movement: TrialMovement = $Movement
@onready var dash: TrialDash = $Dash
@onready var dash_cut: TrialDashCut = $DashCut
@onready var heat: TrialHeat = $Heat
@onready var combat: TrialCombat = $Combat
@onready var fx: TrialFx = $Fx
@onready var audio: TrialAudio = $Audio
@onready var sword: TrialSwordView = $Sword
@onready var hurtbox: TrialHurtbox = $Hurtbox
@onready var _eye: ColorRect = $Eye


func _ready() -> void:
	_spawn_position = global_position
	hp = config.player_max_hp
	movement.config = config
	dash.config = config
	dash_cut.config = config
	heat.config = config
	combat.config = config
	combat.heat = heat
	fx.config = config
	audio.config = config
	audio.heat = heat
	sword.config = config
	sword.heat = heat
	sword.combat = combat
	hurtbox.hit_received.connect(_on_hit_received)
	dash.afterimage_due.connect(fx.spawn_afterimage)
	combat.strike_landed.connect(_on_strike_landed)
	heat.white_started.connect(_on_white_started)
	heat.white_expired.connect(_on_white_expired)
	heat.quenched.connect(_on_quenched)
	dash_cut.cut.connect(_on_dash_cut)
	heat.warning_changed.connect(audio.set_warning)


# ---------------- Durum makinesi ----------------

func _physics_process(delta: float) -> void:
	var on_floor := is_on_floor()
	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0 and state == State.MOVE:
		facing = signf(dir)
	movement.tick(delta, on_floor, combat.is_committed())
	dash.tick(delta, on_floor)
	heat.tick(delta)
	combat.tick(delta)
	_iframe_timer -= delta

	match state:
		State.HURT, State.DEAD:
			_process_helpless(delta, on_floor)
		State.DASH:
			_process_dash(delta)
		State.STRIKE:
			# Atılma vuruşu her an keser; zıplama toparlanmada keser, daha erken basılmışsa hatırlanır
			if dash.can_start(on_floor):
				combat.end(false)
				_start_dash(on_floor, dir)
				_process_dash(delta)
			elif combat.in_recovery() and movement.wants_jump():
				combat.end(false)
				state = State.MOVE
				movement.process_free_move(self, delta, on_floor, dir, 1.0)
			else:
				_process_strike(delta, on_floor, dir)
		State.MOVE:
			_process_move(delta, on_floor, dir)
	move_and_slide()


func _process_move(delta: float, on_floor: bool, dir: float) -> void:
	if dash.can_start(on_floor):
		_start_dash(on_floor, dir)
		_process_dash(delta)
		return
	if combat.wants_held_strike() or combat.wants_strike():
		if dir != 0.0:
			facing = signf(dir)  # vuruşa basarken yön tuşuna basılıyorsa o yöne vur
		if combat.wants_held_strike():
			combat.start_held(facing)
		else:
			combat.start_next(facing)
		state = State.STRIKE
		_process_strike(delta, on_floor, dir)
		return
	movement.process_free_move(self, delta, on_floor, dir, 1.0)


func _process_strike(delta: float, on_floor: bool, dir: float) -> void:
	if combat.in_recovery() and dir != 0.0:
		# Toparlanırken yürünebilir; yeni vuruş yine toparlanmanın bitmesini bekler
		movement.process_free_move(self, delta, on_floor, dir, 1.0)
	else:
		movement.apply_gravity(self, delta, on_floor)
		if on_floor:
			movement.decelerate(self, delta, 0.5)
	combat.process(self, delta, signf(dir))
	facing = combat.facing
	if not combat.is_striking():
		state = State.MOVE


func _start_dash(on_floor: bool, dir: float) -> void:
	dash.start(on_floor, dir, facing)
	facing = dash.direction
	state = State.DASH
	dash_cut.begin()
	fx.set_body_color(DASH_COLOR)


func _process_dash(delta: float) -> void:
	if heat.is_white():
		dash_cut.process(dash.direction)
	if dash.process(self, delta):
		state = State.MOVE
		fx.clear_body_color()


func _process_helpless(delta: float, on_floor: bool) -> void:
	# Darbe yiyince kısa süre kontrol yok: yalnız savrulma ve yerçekimi
	_state_timer -= delta
	movement.apply_gravity(self, delta, on_floor)
	movement.decelerate(self, delta, 0.3)
	if _state_timer > 0.0:
		return
	if state == State.DEAD:
		reset()
	else:
		state = State.MOVE


func _process(_delta: float) -> void:
	_eye.position.x = 2.0 if facing > 0.0 else -6.0
	sword.facing = facing
	visible = state == State.DEAD or _iframe_timer <= 0.0 or int(_iframe_timer * 20.0) % 2 == 0


# ---------------- Vuruş ----------------

func _on_strike_landed(strike: TrialStrike, stage: TrialHeat.Stage, at: Vector2) -> void:
	audio.play_hit(stage, strike.shake > 0.0)
	_spark(stage, at)
	fx.freeze(strike.hitstop)
	fx.shake(strike.shake, 0.1)
	heat.add(strike.heat)


func _spark(stage: TrialHeat.Stage, at: Vector2) -> void:
	match stage:
		TrialHeat.Stage.RED:
			fx.burst(at, 4, SPARK_RED, 16.0, 6.0, 2.0, 0.25)
		TrialHeat.Stage.WHITE:
			fx.burst(at, 16, SPARK_WHITE, 34.0, 12.0, 2.0, 0.4)


# ---------------- Isı ----------------

func _on_white_started() -> void:
	audio.play(&"bellows")
	fx.freeze(config.white_enter_freeze)
	fx.burst(sword.global_position, 14, SPARK_WHITE, 24.0, 14.0, 2.0, 0.45)


func _on_quenched() -> void:
	audio.play(&"steam")
	sword.darken()
	fx.burst(global_position + Vector2(22.0 * facing, -14.0), 22, STEAM, 38.0, 22.0, 4.0, 0.7)
	fx.flash_screen(config.quench_flash, config.quench_flash_time)


func _on_dash_cut(at: Vector2) -> void:
	audio.play_hit(TrialHeat.Stage.WHITE, false)
	_spark(TrialHeat.Stage.WHITE, at)
	fx.freeze(config.dash_cut_hitstop)


func _on_white_expired() -> void:
	audio.play(&"darken")
	sword.darken()


# ---------------- Hasar ----------------

func is_invulnerable() -> bool:
	return state == State.DASH or state == State.DEAD or _iframe_timer > 0.0


func _on_hit_received(hit: TrialHit) -> void:
	if is_invulnerable():
		return
	hit.landed = true
	_take_damage(hit)


func _take_damage(hit: TrialHit) -> void:
	hp = maxi(hp - hit.damage, 0)
	hp_changed.emit(hp, config.player_max_hp)
	heat.on_hurt()
	if state == State.STRIKE:
		combat.end(false)
	velocity = Vector2(hit.direction * config.hurt_knockback.x, config.hurt_knockback.y)
	_iframe_timer = config.hurt_iframes
	fx.freeze(0.06)
	fx.shake(2.0, 0.12)
	if hp > 0:
		state = State.HURT
		_state_timer = config.hurt_stun
		fx.flash_body(HURT_COLOR, 0.25)
	else:
		state = State.DEAD
		_state_timer = config.respawn_delay
		fx.set_body_color(DEAD_COLOR)


## Deneme başa döner: can dolu, silah soğuk, başlangıç yerinde
func reset() -> void:
	combat.end(false)
	heat.reset()
	global_position = _spawn_position
	velocity = Vector2.ZERO
	hp = config.player_max_hp
	hp_changed.emit(hp, config.player_max_hp)
	_iframe_timer = 1.0
	state = State.MOVE
	fx.clear_body_color()
