class_name Player
extends CharacterBody2D
## R5 — Oyuncu koordinatörü. Durum makinesi + bileşenler:
##   PlayerMovement (yürüme/zıplama) · PlayerDash · PlayerCombat · PlayerPlunge (aşağı vuruş) · PlayerLedgeClimb (tutunup çıkma) · PlayerParry (karşılama) · PlayerChain (kombo zinciri; ana oyunda kapalı) · PlayerLeap (sıçrama taşı; yalnız taş olan odada) · PlayerWallHold (duvara tutunma; yalnız takan sahnede) · PlayerFx (görsel geri bildirim)
##   PlayerVisual (katmanlı karakter) · PlayerAnimator (hangi hareket oynar)
##   Health · CorruptionMeter (Kara İz) · SparkWallet (Kut Kıvılcımı) · Hurtbox
## Değişiklikleri Events'e bildirir (HUD vb. oyuncuyu aramaz). Totem etkileri Loadout'tan okunur.
## Parça 3.6 can/hasar · 4.2 kıvılcım · 4.3 Ocak · 4.4 Kara İz, yatıştırma (R) · 4.6 Son Nefes · 4.7 Totemler

signal hurt                                   ## Darbe canını eksiltti (Son Nefes ve ölüm dahil)
signal died  ## Dünya bağlıysa koşuyu bitirir; bağlı değilse (test odası) yerinde doğulur

enum State { MOVE, DASH, ATTACK, HURT, SOOTHE, DEAD, PLUNGE, CLIMB, LEAP, WALL }

@export var use_character_visual: bool = false  ## Açık: demirci çırağı görünür; kapalı: renkli kutu

@export_group("Can")
@export var hurt_iframes: float = 0.8        ## Hasar sonrası dokunulmazlık (sersemleme bitince karakter yanıp söner)
@export var hurt_stun: float = 0.25          ## Hasar sonrası kontrolün kısa süre kaybı
@export var hurt_knockback: Vector2 = Vector2(150, -150)
@export var respawn_delay: float = 1.3        ## Ölümden doğuşa süre; ölüm klibi kadar (eskisi 0.6)

@export_group("Kara İz")
@export var soothe_cost: int = 2             ## Yatıştırma bedeli (Kut Kıvılcımı)
@export var soothe_amount: int = 25          ## Yatıştırmanın düşürdüğü Kara İz
@export var soothe_time: float = 0.35        ## Yatıştırırken hareketsiz kalınan süre (risk)

const DASH_COLOR := Color(1.0, 0.85, 0.55, 1)
const HURT_COLOR := Color(1.0, 0.3, 0.3, 1)
const WARM_COLOR := Color(1.0, 0.95, 0.75, 1)
const DEATH_FALL_LIMIT := 1.5    ## Altında zemin yoksa doğuş beklemesin (sn)
const DENSE_TINT := Color(0.78, 0.62, 1.0, 1)

var state: State = State.MOVE
var facing: float = 1.0          ## 1 sağ, -1 sol
var spawn_position: Vector2
var has_last_breath: bool = false     ## Ocak ağacı "Son Nefes" açık mı
var last_breath_used: bool = false    ## Bu odada kullanıldı mı (her odada sıfırlanır)
var leap: PlayerLeap                  ## Sıçrama taşı; ilk taşa yaklaşınca dolar, taş görmemiş oyuncuda boş
var wall_hold: PlayerWallHold         ## Duvara tutunma; takılmadıysa boş (ana oyun)
var _state_timer: float = 0.0
var _iframe_timer: float = 0.0
var _speed_buff_timer: float = 0.0    ## Yel Adımı: dash sonrası hız

@onready var movement: PlayerMovement = $Movement
@onready var dash: PlayerDash = $Dash
@onready var combat: PlayerCombat = $Combat
@onready var plunge: PlayerPlunge = $Plunge
@onready var climb: PlayerLedgeClimb = $LedgeClimb
@onready var parry: PlayerParry = $Parry
@onready var chain: PlayerChain = $Chain
@onready var fx: PlayerFx = $Fx
@onready var health: Health = $Health
@onready var corruption: CorruptionMeter = $Corruption
@onready var wallet: SparkWallet = $SparkWallet
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var camera: Camera2D = $Camera2D
@onready var visual: PlayerVisual = $Visual
@onready var _animator: PlayerAnimator = $Animator
@onready var _body: ColorRect = $Body
@onready var _eye: ColorRect = $Eye
@onready var _shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	spawn_position = global_position
	_setup_visual()
	health.changed.connect(func(hp: int, max_hp: int) -> void: Events.player_health_changed.emit(hp, max_hp))
	wallet.changed.connect(func(amount: int) -> void: Events.kut_sparks_changed.emit(amount))
	corruption.changed.connect(func(value: int, tier: int) -> void: Events.corruption_changed.emit(value, tier))
	hurtbox.hit_received.connect(_on_hit_received)
	hurtbox.corruption_received.connect(add_corruption)
	combat.hit_landed.connect(fx.on_hit_landed)
	combat.hit_turned.connect(_on_hit_turned)
	combat.slammed.connect(fx.on_slammed)
	dash.afterimage_due.connect(fx.spawn_afterimage)
	Events.screen_shake_requested.connect(fx.shake)
	_broadcast_state.call_deferred()


func _setup_visual() -> void:
	_body.visible = not use_character_visual
	_eye.visible = not use_character_visual
	if use_character_visual:
		fx.visual = visual
		return
	visual.queue_free()
	_animator.queue_free()
	visual = null
	_animator = null


func _broadcast_state() -> void:
	Events.player_health_changed.emit(health.hp, health.max_hp)
	Events.kut_sparks_changed.emit(wallet.amount)
	Events.corruption_changed.emit(corruption.value, corruption.tier())


# ---------------- Durum makinesi ----------------

func _physics_process(delta: float) -> void:
	var on_floor := is_on_floor()
	var dir := Input.get_axis("move_left", "move_right")
	if wall_hold:
		wall_hold.tick(delta, on_floor)
		dir = wall_hold.steer(dir)
	if dir != 0.0 and state == State.MOVE:
		facing = signf(dir)
	movement.tick(delta, on_floor)
	dash.memory = chain.rules.dash_memory
	dash.tick(delta, on_floor)
	combat.tick(delta, on_floor)
	if combat.is_charging() and (Input.is_action_just_pressed("move_left") or Input.is_action_just_pressed("move_right")):
		combat.cancel_charge()  # hazırlık yeni bir yön basışıyla bozulur; zaten basılı yönde yürünür
	if parry.blocks_attack():
		combat.keep_buffer(delta)
	chain.tick(delta, on_floor)
	_iframe_timer -= delta
	_speed_buff_timer -= delta
	_update_totem_modifiers()
	if parry.frozen:
		return  # parry çarpması: basılan tuşlar tamponda, duraksama bitince çıkar

	if Input.is_action_just_pressed("soothe") and state == State.MOVE and corruption.value > 0:
		_try_soothe()

	var from_dash := false
	var from_leap := false
	match state:
		State.SOOTHE:
			_state_timer -= delta
			movement.apply_gravity(self, delta, on_floor)
			movement.decelerate(self, delta)
			if _state_timer <= 0.0:
				state = State.MOVE
			move_and_slide()
			return
		State.HURT, State.DEAD:
			# Hasar alınca kısa süre kontrol yok: sadece savrulma ve yerçekimi
			_state_timer -= delta
			movement.apply_gravity(self, delta, on_floor)
			movement.decelerate(self, delta, 0.3)
			if state == State.HURT and _state_timer <= 0.0:
				state = State.MOVE
			move_and_slide()
			return
		State.ATTACK:
			if _can_leave_attack(on_floor, dir):
				_leave_attack(on_floor)
				state = State.MOVE
			else:
				_process_attack(delta, on_floor, dir)
				move_and_slide()
				return
		State.DASH:
			if leap and leap.catches_passing():
				fx.clear_color()
				_start_leap(dash.direction)
				_process_leap(delta)
				return
			if dash.process(self, delta, movement.max_speed):
				_end_dash()
				from_dash = chain.strikes_from_dash(on_floor)
			if not from_dash:
				move_and_slide()
				return
		State.PLUNGE:
			plunge.process(self, delta)
			move_and_slide()
			if is_on_floor():
				_land_plunge()
			return
		State.LEAP:
			if not _can_leave_leap(on_floor, dir):
				_process_leap(delta)
				return
			state = State.MOVE
			from_leap = not on_floor and not leap.is_over()
			if on_floor:
				velocity.x = clampf(velocity.x, -movement.max_speed, movement.max_speed)  # indiği yerde kalır, kaymaz
		State.CLIMB:
			if not climb.accepts_input() or not (dir != 0.0 or movement.wants_jump() or dash.can_start(on_floor)):
				if climb.process(self, delta):
					state = State.MOVE
				return
			state = State.MOVE  # ayaklar üstte: aşağıdaki serbest hareket aynı karede başlar
			if dir != 0.0:
				facing = signf(dir)
		State.WALL:
			dash.forget_double_tap(wall_hold.side)
			var strikes := dash.can_start(on_floor) or combat.wants_attack()
			if not strikes and wall_hold.process(delta, dir):
				move_and_slide()
				return
			if strikes:
				wall_hold.let_go()
			state = State.MOVE  # dash, vuruş ve kopuş aynı karede, açık yana
			dir = wall_hold.steer(dir)
			if not wall_hold.is_lost:
				facing = -wall_hold.side

	# MOVE: dash, vuruş ya da serbest hareket
	if dash.can_start(on_floor):
		if leap and leap.catches():
			_start_leap(dash.aim(dir, facing))
			_process_leap(delta)
			return
		_start_dash(on_floor, dir)
		dash.process(self, delta, movement.max_speed)
		move_and_slide()
		return
	var heavy := combat.wants_heavy()
	if not parry.blocks_attack() and (heavy or combat.wants_attack()):
		if dir != 0.0:
			facing = signf(dir)  # vuruşa basarken yön tuşuna basılıyorsa o yöne vur
		if _wants_plunge(on_floor):
			_start_plunge(delta)
			return
		if heavy:
			combat.start_heavy(facing)
		elif on_floor:
			combat.start_next(facing)
		else:
			combat.start_air(facing)
		if on_floor:
			velocity.x = facing * maxf(velocity.x * facing, parry.riposte_speed(combat.startup_time()))
		state = State.ATTACK
		if leap:
			leap.carries_strike = from_leap
		chain.begin_strike(from_dash, delta)
		_process_attack(delta, on_floor, dir)
		move_and_slide()
		return
	var towards := wall_hold.heading() if wall_hold and dir == 0.0 else dir
	if not on_floor and not movement.wants_jump() and not Input.is_action_pressed("move_down") and climb.try_start(self, _shape, towards, facing, movement.rise_left(self, delta)):
		facing = climb.side
		state = State.CLIMB
		return
	if wall_hold and wall_hold.can_kick(dir):
		wall_hold.kick()
		facing = -wall_hold.side
	elif wall_hold and wall_hold.can_grip(dir):
		facing = wall_hold.side
		state = State.WALL
		wall_hold.grip(delta)
		move_and_slide()
		return
	if wall_hold and wall_hold.coasts(dir):
		movement.apply_gravity(self, delta, on_floor)
	else:
		movement.process_free_move(self, delta, on_floor, dir, _speed_mult())
	move_and_slide()


## Yel Adımı sürerken yürüyüş de havada vuruş da hızlıdır
func _speed_mult() -> float:
	return 1.25 if _speed_buff_timer > 0.0 else 1.0


## Havada, dibindeki duvardan sekecek ya da ona tutunacak
func _wants_wall(dir: float) -> bool:
	return wall_hold != null and (wall_hold.can_kick(dir) or wall_hold.can_grip(dir))


## Toparlanma kesilebilir: her vuruşta dash ve zıplama; havada vuruşta yere inmek ya da aşağı vuruş;
## çarpışta yürümek ya da yeniden vurmak; ağır vuruşta yürümek. Ağır vuruşun kısa kalkışını da dash ve zıplama keser
func _can_leave_attack(on_floor: bool, dir: float) -> bool:
	var lifting := combat.move == PlayerCombat.Move.HEAVY and combat.phase == PlayerCombat.Phase.STARTUP
	if not combat.in_recovery() and not lifting:
		return _leap_frees_landing() and dash.can_start(on_floor)
	if dash.can_start(on_floor) or movement.wants_jump():
		return true
	match combat.move:
		PlayerCombat.Move.AIR:
			return on_floor or _wants_plunge(on_floor) or _wants_wall(dir)
		PlayerCombat.Move.SLAM:
			return dir != 0.0 or combat.wants_attack()
		PlayerCombat.Move.HEAVY:
			return dir != 0.0 and not lifting
	return false


func _leave_attack(on_floor: bool) -> void:
	if on_floor and dash.can_start(on_floor):
		combat.break_off(chain.rules.link_time)
	elif combat.move == PlayerCombat.Move.HEAVY and not dash.can_start(on_floor) and not movement.wants_jump():
		combat.walk_out()
	else:
		combat.end(false)


func _wants_plunge(on_floor: bool) -> bool:
	return not on_floor and combat.wants_attack() and Input.is_action_pressed("move_down")


func _start_plunge(delta: float) -> void:
	state = State.PLUNGE
	plunge.start()
	plunge.process(self, delta)
	move_and_slide()


## Vuruşu geri çevrildi (savunan Körmös): can gitmez, sersemlemez. Yeni vuruş kısa süre bekler; dash ve parry beklemez, kombo sırası durur
func _on_hit_turned(hit: HitData) -> void:
	combat.turn_back(chain.rules.link_time, hit.turned)
	parry.delay_attack(hit.turned.wait)


## Parry vuruşun hazırlığını ve toparlanmasını keser, isabet karelerini kesmez
func can_parry() -> bool:
	return is_on_floor() and (state == State.MOVE or (state == State.ATTACK and (combat.phase != PlayerCombat.Phase.ACTIVE or _leap_frees_landing())))


func begin_parry() -> void:
	combat.cancel_charge()
	combat.drop_buffer()
	chain.forget_dash()
	if state == State.ATTACK:
		combat.break_off(chain.rules.link_time)
	state = State.MOVE
	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0:
		facing = signf(dir)


# ---------------- Sıçrama taşı ----------------

func _start_leap(direction: float) -> void:
	combat.cancel_charge()
	chain.forget_order()
	facing = direction
	state = State.LEAP
	leap.start(direction)


func _process_leap(delta: float) -> void:
	leap.process(delta, _air_key())
	move_and_slide()
	if leap.has_landed():
		leap.land()
		facing = leap.direction
		_land_plunge()
		return
	if leap.strikes() or is_on_floor() or Input.is_action_pressed("move_down"):
		return
	var dir := Input.get_axis("move_left", "move_right")
	if wall_hold:
		dir = wall_hold.steer(dir)
	if climb.try_start(self, _shape, dir if dir != 0.0 else leap.direction, facing, leap.rise_left()):
		facing = climb.side
		state = State.CLIMB


## Uçuşa giden yön. Duvara basılı kalmış tuş sayılmaz (PlayerWallHold.steer): sekip taşa atlayan kısa düşmesin
func _air_key() -> float:
	var key := Input.get_axis("move_left", "move_right")
	return wall_hold.steer(key) if wall_hold else key


## İlk atılış kesilmez. Sonra dash her zaman; boşa atılışta vuruş, yere çakış ve duvar da keser
func _can_leave_leap(on_floor: bool, dir: float) -> bool:
	if leap.is_bursting():
		return false
	if dash.can_start(on_floor):
		return true
	return not leap.strikes() and (on_floor or leap.is_over() or combat.wants_attack() or _wants_wall(dir))


## Düşmanın üstüne inen, çarpışın bitmesini beklemeden parry ya da dash yapabilir
func _leap_frees_landing() -> bool:
	return leap != null and leap.frees_landing()


func _land_plunge() -> void:
	if leap:
		leap.is_landing = state == State.LEAP
		leap.carries_strike = false
	plunge.finish()
	combat.start_slam(facing)
	state = State.ATTACK


func _process_attack(delta: float, on_floor: bool, dir: float) -> void:
	var leaping := leap != null and leap.carries_strike and not on_floor and not leap.is_over()
	if leaping:
		leap.process(delta, dir)
	else:
		movement.apply_gravity(self, delta, on_floor)
		if not on_floor and dir != 0.0 and not (wall_hold and wall_hold.coasts(dir)):
			velocity.x = move_toward(velocity.x, dir * movement.max_speed * _speed_mult(), movement.air_accel * delta)
	# Yerde vuruş sırasında hızla yavaşla; havada yön tuşu işler, tuşsuz hız korunur
	if on_floor:
		movement.decelerate(self, delta, 0.5)
	combat.process(self, delta, signf(dir))
	facing = combat.facing
	chain.drive(delta)
	if not combat.is_attacking():
		state = State.LEAP if leaping else State.MOVE


func _start_dash(on_floor: bool, dir: float) -> void:
	combat.cancel_charge()
	if not on_floor:
		chain.forget_order()
	dash.start(on_floor, dir, facing)
	if leap:
		leap.from_air = not on_floor
	facing = dash.direction
	state = State.DASH
	fx.set_dash_color(DASH_COLOR)


func _end_dash() -> void:
	state = State.MOVE
	if Loadout.has_totem(&"wind_step"):
		_speed_buff_timer = 0.4
	fx.clear_color()


func _update_totem_modifiers() -> void:
	dash.cooldown_mult = 0.75 if Loadout.has_totem(&"wind_step") else 1.0
	dash.cooldown_bonus = 0.1 if Loadout.has_resonance(&"movement") else 0.0


func _process(_delta: float) -> void:
	# Bakış yönü göstergesi (sadece görsel)
	_eye.position.x = 2.0 if facing > 0.0 else -6.0
	# Yoğun Kara İz'de karakter morumsu görünür
	var tint := DENSE_TINT if corruption.is_dense() else Color.WHITE
	_body.modulate = tint
	if visual:
		visual.set_tint(tint)
	# Dokunulmazlıkta yanıp sönme; sersemlerken değil, darbe hareketi görünsün
	visible = state == State.DEAD or state == State.HURT or _iframe_timer <= 0.0 or int(_iframe_timer * 20.0) % 2 == 0


func is_invulnerable() -> bool:
	return (state == State.DASH and dash.invulnerable) or (state == State.LEAP and leap.is_protected()) or _iframe_timer > 0.0 or state == State.DEAD or parry.is_protected() or climb.is_protected()


# ---------------- Hasar ----------------

func _on_hit_received(hit: HitData) -> void:
	if parry.try_parry(hit) or hit.parry_only:
		return
	if take_damage(hit.damage, hit.source_x) and hit.corruption > 0:
		add_corruption(hit.corruption)


func take_damage(amount: int, from_x: float) -> bool:
	## Hasar işlendiyse true döner (dash ve dokunulmazlıkta işlenmez)
	if is_invulnerable():
		return false
	if corruption.is_dense():
		amount += 1  # Yoğun Kara İz: kırılganlık
	if health.hp - amount <= 0 and has_last_breath and not last_breath_used:
		last_breath_used = true
		health.set_hp(1)  # Son Nefes: odada bir kez ölümden kurtarır
	else:
		health.damage(amount)
	hurt.emit()
	combat.cancel_charge()
	if state == State.ATTACK:
		combat.end(false)
	chain.forget_order()
	if state == State.DASH:
		dash.interrupt()
	if state == State.PLUNGE:
		plunge.interrupt()
	var dir := signf(global_position.x - from_x)
	if dir == 0.0:
		dir = -facing
	velocity = Vector2(dir * hurt_knockback.x, hurt_knockback.y)
	state = State.HURT
	_state_timer = hurt_stun
	_iframe_timer = hurt_iframes
	fx.flash(HURT_COLOR, 0.25)
	fx.hitstop(0.06)
	fx.shake(2.0, 0.12)
	if health.hp <= 0:
		_die()
	return true


func _die() -> void:
	state = State.DEAD
	velocity.y = maxf(velocity.y, 0.0)  # yerinde yığılır, havaya savrulmaz
	Events.player_died.emit()
	# Havada öldüyse önce yere insin; doğuş süresi yere değince başlar
	var falling := 0.0
	while not is_on_floor() and falling < DEATH_FALL_LIMIT:
		await get_tree().physics_frame
		falling += get_physics_process_delta_time()
	await get_tree().create_timer(respawn_delay, false).timeout
	velocity = Vector2.ZERO
	health.fill()
	corruption.set_value(0)
	if died.get_connections().is_empty():
		global_position = spawn_position  # test odası: aynı yerde doğ
	else:
		died.emit()                       # oda dünyası: koşu biter
	_iframe_timer = 1.0
	combat.cancel_charge()
	state = State.MOVE


# ---------------- Dünyanın kullandığı arayüz ----------------

func begin_run(max_hp: int, sparks: int) -> void:
	health.max_hp = max_hp
	health.fill()
	wallet.set_amount(sparks)
	corruption.set_value(0)


func set_max_hp(value: int) -> void:
	health.set_max_hp(value)


func place_at(pos: Vector2) -> void:
	global_position = pos
	velocity = Vector2.ZERO
	if state == State.CLIMB or state == State.LEAP or state == State.WALL:
		state = State.MOVE  # çıkış, sıçrayış ve tutunma eski odaya göreydi
	if wall_hold:
		wall_hold.reset()
	spawn_position = pos
	camera.reset_smoothing.call_deferred()


func on_room_entered() -> void:
	last_breath_used = false
	if wall_hold:
		wall_hold.reset()
	parry.reset()
	fx.reset()


func set_camera_limits(size: Vector2i) -> void:
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = size.x
	camera.limit_bottom = size.y
	camera.reset_smoothing.call_deferred()


# ---------------- Ocak / İye arayüzü ----------------

func needs_rest() -> bool:
	return not health.is_full() or corruption.value > 0


func rest() -> void:
	## Ocak: can dolar, Kara İz arınır, karakter kısa süre sıcak parlar
	var was_missing := not health.is_full()
	health.fill()
	corruption.set_value(0)
	fx.flash(WARM_COLOR, 0.45)
	if was_missing:
		fx.heal_motes()


func heal(amount: int) -> void:
	health.heal(amount)
	fx.heal_motes()


func corruption_tier() -> int:
	return corruption.tier()


# ---------------- Kut ----------------

func add_sparks(amount: int) -> void:
	wallet.add(amount)


func spark_count() -> int:
	return wallet.amount


func spend_sparks(amount: int) -> bool:
	if not wallet.spend(amount):
		return false
	if amount > 0 and Loadout.has_totem(&"hearth_breath"):
		wallet.add(1)  # Ocak Nefesi: harcamada 1 geri
	return true


# ---------------- Kara İz ----------------

func add_corruption(amount: int, source: StringName = &"") -> void:
	if state == State.DEAD:
		return
	if state == State.DASH and Loadout.has_totem(&"wind_step"):
		return  # Yel Adımı: dash sırasında Kara İz alınmaz
	var a := float(amount)
	if source == &"pool" and Loadout.has_totem(&"mist_hook"):
		a *= 0.5
	if Loadout.has_resonance(&"corruption"):
		a *= 0.75
	corruption.add(int(roundf(a)))


func _try_soothe() -> void:
	if not spend_sparks(soothe_cost):
		return
	combat.cancel_charge()
	state = State.SOOTHE
	_state_timer = soothe_time
	corruption.add(-soothe_amount)
	fx.soothe_motes()
