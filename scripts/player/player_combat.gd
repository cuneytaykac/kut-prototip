class_name PlayerCombat
extends Node
## R5 — Vuruş kombosu (Parça 3.5): J / sol fare tuşu. 3 vuruş, veriler data/player_combo.tres.
## Tuş yerde basılı tutulunca ağır vuruş (start_heavy): ilk vuruş beklemeden çıkar, tuş hâlâ basılıysa ağır vuruş toplanır.
## Havada tek vuruş (start_air) ve aşağı vuruşun çarpışı (start_slam) aynı alanı ve aşamaları kullanır.
## Vuruş alanına giren Hurtbox'lara, arada duvar yoksa (HitPath) HitData gönderir; isabette hit_landed yayar.

signal hit_aimed(target: Hurtbox, hit: HitData)   ## Vuruş işlenmeden önce: dinleyen değiştirebilir
signal hit_landed(step: AttackStep)               ## Son vuruş sayılan isabette kombonun son adımı gelir
signal hit_turned(hit: HitData)                   ## Vurulan geri çevirdi (savunan Körmös): hasar yok, hit_landed gelmez
signal slammed(hit_any: bool)   ## Çarpışın ilk isabet taraması bitti
signal phase_started(new_phase: Phase, new_move: Move, index: int)   ## Vuruşun bir aşaması başladı (index: kombonun kaçıncı vuruşu); ses ve efekt dinler

enum Phase { NONE, STARTUP, ACTIVE, RECOVERY }
enum Move { COMBO, AIR, SLAM, HEAVY }

@export var combo: AttackCombo
@export var air_step: AttackStep             ## Havada vuruş
@export var slam_step: AttackStep            ## Aşağı vuruşun yere çarpışı
@export var heavy_step: AttackStep           ## Ağır vuruş
@export var hitbox: Area2D
@export var hitbox_shape: CollisionShape2D
@export var slash: ColorRect
@export var attack_buffer_time: float = 0.20 ## Vuruş sürerken basılan sonraki vuruşu hatırla
@export var combo_grace: float = 0.25        ## Son vuruştan sonra kombonun devam edebildiği süre
@export var hold: HoldRules                  ## Ağır vuruş için basılı tutma (data/player_hold.tres)

var phase: Phase = Phase.NONE
var move: Move = Move.COMBO
var _slam_unchecked: bool = false
var _index: int = 0
var _phase_timer: float = 0.0
var _buffer_timer: float = 0.0
var _grace_timer: float = 0.0
var _hold_timer: float = 0.0
var _hold_armed: bool = false    ## Tuş yerde basıldı ve hâlâ basılı
var _rest_timer: float = 0.0     ## Ağır vuruşun yürüyerek kesilen toparlanması: bitmeden yeni vuruş çıkmaz
var _hit_targets: Array[Hurtbox] = []
var last_hit: HitData            ## Son isabet
var recoil_left: float = 0.0     ## Geri çevrilen vuruşun resmi bu kadar daha geri oynar (PlayerAnimator)
var recoil_time: float = 0.0
var recoil_frames: int = 0
var recoil_index: int = -1       ## Geri çevrilen, kombonun kaçıncı vuruşuydu; -1: kombo değil, geri oynamaz
var facing: float = 1.0          ## Bu vuruşun yönü (zincirlenen vuruş yeni yönü alabilir)


func _ready() -> void:
	slash.visible = false


func is_attacking() -> bool:
	return phase != Phase.NONE


func in_recovery() -> bool:
	return phase == Phase.RECOVERY


func tick(delta: float, on_floor: bool) -> void:
	if Input.is_action_just_pressed("attack"):
		_buffer_timer = attack_buffer_time
		_hold_timer = 0.0
		_hold_armed = true
	else:
		_buffer_timer -= delta
		if _hold_runs():
			_hold_timer += delta
	if not on_floor or not Input.is_action_pressed("attack"):
		_hold_armed = false  # ağır vuruş yalnız yerde: zıplamak ya da düşmek de hazırlığı bozar
	_rest_timer = _rest_timer - delta if on_floor else 0.0
	recoil_left -= delta
	_grace_timer -= delta


## Vuruş şimdi çıkamıyorsa (parry penceresi) basılan tuş eskimesin
func keep_buffer(delta: float) -> void:
	if _buffer_timer + delta > 0.0:
		_buffer_timer += delta


## Son komut geçerlidir: parry'den önce basılmış vuruş sonradan çıkmaz
func drop_buffer() -> void:
	_buffer_timer = 0.0


func wants_attack() -> bool:
	return _buffer_timer > 0.0 and _rest_timer <= 0.0


func wants_heavy() -> bool:
	return _hold_armed and _hold_timer >= hold.time and _rest_timer <= 0.0


## Bekleyen basış, süren vuruş ve ağır vuruşun toparlanması bitti. Basış hiç vuruş çıkaramadıysa da işler, asılı kalmaz
func _hold_runs() -> bool:
	return phase == Phase.NONE and _buffer_timer <= 0.0 and _rest_timer <= 0.0


## Ağır vuruşun başlamasına kalan süre
func charge_left() -> float:
	return hold.time - _hold_timer


## Ağır vuruş hazırlanıyor
func is_charging() -> bool:
	return _hold_armed and _hold_runs()


## Süren vuruşu çıkaran tuş hâlâ basılı: ardından ağır vuruş toplanacak
func holds_strike() -> bool:
	return _hold_armed and is_attacking()


## Hazırlıktan vazgeçilir; yeniden toplamak için tuşa yeniden basılır
func cancel_charge() -> void:
	_hold_armed = false


func start_next(dir: float) -> void:
	if _grace_timer <= 0.0:
		_index = 0
	_start(_index, dir)


## Havada vuruş: kombonun parçası değil, her basışta yeniden yapılabilir
func start_air(dir: float) -> void:
	_grace_timer = 0.0
	_begin(Move.AIR, 0, dir)


## Ağır vuruş: kombonun parçası değil, kombo baştan başlar
func start_heavy(dir: float) -> void:
	cancel_charge()
	_grace_timer = 0.0
	_begin(Move.HEAVY, 0, dir)


## Yere çarpış: hazırlığı iniş olduğu için vuruş alanı hemen açılır
func start_slam(dir: float) -> void:
	_grace_timer = 0.0
	_begin(Move.SLAM, 0, dir)
	_slam_unchecked = true
	_set_phase(Phase.ACTIVE, slam_step.active, null)


func _start(index: int, dir: float) -> void:
	_begin(Move.COMBO, index, dir)


func _begin(new_move: Move, index: int, dir: float) -> void:
	move = new_move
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
		_check_hits(body)
		if _slam_unchecked:
			_slam_unchecked = false
			slammed.emit(not _hit_targets.is_empty())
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
			end(true, chain_facing, body.is_on_floor())


## can_chain false: kombo sırasında havada kalındı, tampondaki basışı oyuncu havada vuruşa çevirir
func end(completed: bool, chain_facing: float = 0.0, can_chain: bool = true) -> void:
	phase = Phase.NONE
	_slam_unchecked = false
	slash.visible = false
	if completed and move == Move.COMBO and _index < combo.steps.size() - 1:
		# Sonraki vuruşa geçilebilir: hemen basılmışsa zincirlenir
		_index += 1
		_grace_timer = combo_grace
		if _buffer_timer > 0.0 and can_chain:
			_start(_index, chain_facing if chain_facing != 0.0 else facing)
	else:
		_index = 0
		_grace_timer = 0.0


## Dash ya da parry vuruşu keser; sıra link_time kadar durur (0: silinir). Hiç inmemiş vuruş yeniden, inmişse sonraki çıkar
func break_off(link_time: float) -> void:
	var next := _index if phase == Phase.STARTUP else _index + 1
	var keeps := link_time > 0.0 and move == Move.COMBO and next < combo.steps.size()
	end(false)
	if keeps:
		_index = next
		_grace_timer = link_time


## Vuruş geri çevrildi (savunan Körmös): break_off gibi kesilir, sıra durur; resmi biraz geri oynar
func turn_back(link_time: float, rules: GuardRules) -> void:
	recoil_index = _index if move == Move.COMBO else -1
	recoil_time = rules.wait
	recoil_left = rules.wait
	recoil_frames = rules.recoil_frames
	break_off(link_time)


## Süren sıranın süresini baştan başlatır; sıra yoksa bir şey yapmaz
func keep_order(link_time: float) -> void:
	if _grace_timer > 0.0:
		_grace_timer = link_time


func drop_order() -> void:
	_grace_timer = 0.0


## Toparlanırken yürünür, ama yeni vuruş toparlanma süresinin dolmasını bekler
func walk_out() -> void:
	_rest_timer = _phase_timer
	end(false)


## Vuruş alanının dünyadaki yeri
func area() -> Rect2:
	var size := (hitbox_shape.shape as RectangleShape2D).size
	return Rect2(hitbox.global_position - size / 2.0, size)


## Çarpışın isabet taraması bitti (alanı bir süre daha açıktır)
func has_slammed() -> bool:
	return move == Move.SLAM and phase == Phase.ACTIVE and not _slam_unchecked


func startup_time() -> float:
	return _step().startup


## hit_landed içinde: bu savuruşun değdiği ilk düşman mı
func is_first_target() -> bool:
	return _hit_targets.size() == 1


## hit_landed içinde: şimdi vurulan
func last_target() -> Hurtbox:
	return _hit_targets[-1]


func _step() -> AttackStep:
	match move:
		Move.AIR:
			return air_step
		Move.SLAM:
			return slam_step
		Move.HEAVY:
			return heavy_step
	return combo.steps[_index]


func _set_phase(p: Phase, duration: float, body: CharacterBody2D) -> void:
	phase = p
	_phase_timer = duration
	slash.visible = p == Phase.ACTIVE
	if p == Phase.ACTIVE and body and _step().lunge > 0.0:
		body.velocity.x = facing * _step().lunge  # vuruşla birlikte küçük ileri adım
	phase_started.emit(p, move, _index)


func _check_hits(body: CharacterBody2D) -> void:
	var s := _step()
	for area: Area2D in hitbox.get_overlapping_areas():
		var target := area as Hurtbox
		if target == null or not target.active or target in _hit_targets or not HitPath.is_open(body, target):
			continue
		_hit_targets.append(target)
		var direction := facing
		var source_x := hitbox.global_position.x
		if move == Move.SLAM:
			# Çarpış ortadan iki yana savurur
			source_x -= hitbox.position.x
			if target.global_position.x != source_x:
				direction = signf(target.global_position.x - source_x)
		var hit := HitData.create(s.damage, direction, s.knockback, source_x)
		hit.crushing = s.crushing
		hit_aimed.emit(target, hit)
		last_hit = hit
		target.receive_hit(hit)
		if hit.turned:
			hit_turned.emit(hit)
			return                               # savuruş kesildi: arkadakilere değmez
		hit_landed.emit(combo.steps[-1] if hit.finisher and not s.heavy else s)
