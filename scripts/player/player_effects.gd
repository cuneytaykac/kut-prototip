class_name PlayerEffects
extends Node2D
## Karakterden ayrı efekt katmanı: savurma izini, dash ve iniş çizgilerini ve ayak tozunu doğru anda başlatır.
## Oyuncuyu yalnız okur (PlayerAnimator gibi); hareketi, dövüşü ve zamanlamayı etkilemez.
## İşlem önceliği 1: animatör, iz ve toz o kareyi işledikten sonra bakar, iz ilk karede tam görünür.

signal dust_due(kind: StringName, place: Vector2, direction: float)   ## Başkasına bırakılan toz (handed)
signal leap_landed(foot: Vector2)               ## Taştan sıçrayan yere indi: tozu burada kalkmaz, kırıntısını deneme sahnesi savurur

const AIR_ARC := 3                              ## Havada vuruşun izi: SwordTrail.arcs içinde komboyu izler
const HEAVY_ARC := 4                            ## Ağır vuruşun izi

@export var player: Player
@export var speed_lines: SpeedLines             ## Karakterin arkasında çizilsin diye bu sahnenin dışında, Visual'dan önce durur
@export var dive_lines: SpeedLines              ## Aşağı vuruşun dikey çizgileri; aynı yerde durur

@export_group("Toz")
@export var jump_dust: DustBurst
@export var land_dust: DustBurst
@export var run_start_dust: DustBurst
@export var run_stop_dust: DustBurst
@export var dash_dust: DustBurst
@export var slam_dust: DustBurst                ## Aşağı vuruş yere çarpınca (iniş tozunun yerine)
@export var grab_dust: DustBurst                ## Engelin kenarına tutununca
@export var climb_dust: DustBurst               ## Engelin üstüne varınca
@export var land_min_fall_speed: float = 150.0  ## Daha yavaş inişte toz kalkmaz (animatörün çömelme eşiği)
@export var still_speed: float = 8.0            ## Bunun altı "duruyor" sayılır (birim/sn)
@export var still_time: float = 0.08            ## Koşu tozu için önce en az bu kadar durmuş olmalı
@export var start_speed: float = 40.0           ## Kalkışta bu hıza varınca toz
@export var stop_from_speed: float = 100.0      ## Duruş tozu için yakın geçmişte bu hıza çıkmış olmalı
@export var stop_window: float = 0.12           ## "Ani" sayılan yavaşlama süresi

var handed: Array[StringName] = []              ## Bu tozları başkası çizer (GroundDust): &"grab", &"climb", &"run_start", &"run_stop"
var _trail_shown: bool = false                  ## Bu vuruşun izi başladı mı
var _by_leap: bool = false                      ## Yerden taşla kalktı
var _was_on_floor: bool = true
var _foot: Vector2                              ## Yere son basılan nokta
var _fall_speed: float = 0.0
var _still_timer: float = 0.0
var _fast_timer: float = 0.0                    ## Son hızlı andan bu yana kalan "ani duruş" süresi
var _fast_direction: float = 1.0

@onready var trail: SwordTrail = $SwordTrail
@onready var dust: PixelDust = $Dust


func _ready() -> void:
	if not player.use_character_visual:
		queue_free()  # renkli kutu eski görünüşünde kalır
		return
	var combat := player.get_node("Combat") as PlayerCombat  # player.combat oyuncu hazır olunca dolar
	(player.get_node("Dash") as PlayerDash).started.connect(_on_dash_started)
	var plunge := player.get_node("Plunge") as PlayerPlunge
	plunge.dive_started.connect(_on_dive_started)
	plunge.landed.connect(_on_plunge_landed)
	var climb := player.get_node("LedgeClimb") as PlayerLedgeClimb
	climb.grabbed.connect(func(corner: Vector2) -> void: _raise(&"grab", grab_dust, corner, 0.0))
	climb.arrived.connect(func(foot: Vector2) -> void: _raise(&"climb", climb_dust, foot, 0.0))
	(player.get_node("Parry") as PlayerParry).released.connect(_on_parry_released)
	combat.slash.self_modulate.a = 0.0  # geçici beyaz dikdörtgenin yerini iz alır
	Events.room_entered.connect(_on_room_entered)


func _process(_delta: float) -> void:
	var striking := player.combat.phase == PlayerCombat.Phase.ACTIVE
	if striking and not _trail_shown and player.combat.move != PlayerCombat.Move.SLAM:
		trail.play(_arc_index(), player.combat.facing)
	_trail_shown = striking
	if player.state != Player.State.DASH:
		speed_lines.release()
	if player.state != Player.State.PLUNGE:
		dive_lines.release()


func _raise(kind: StringName, burst: DustBurst, place: Vector2, direction: float) -> void:
	if kind in handed:
		dust_due.emit(kind, place, direction)
	else:
		dust.emit_burst(burst, place, direction)


func _arc_index() -> int:
	match player.combat.move:
		PlayerCombat.Move.AIR:
			return AIR_ARC
		PlayerCombat.Move.HEAVY:
			return HEAVY_ARC
	return player.combat._index


## Oyuncu henüz yerinden kıpırdamadan gelir: konum, dash'in başladığı nokta
func _on_dash_started() -> void:
	var dash := player.dash
	speed_lines.start(dash.direction, dash.dash_duration)
	if player.is_on_floor():
		dust.emit_burst(dash_dust, player.global_position, -dash.direction)


## Çırak geri kayar: toz kaydığı yöne, topuğunun ardına
func _on_parry_released(feel: ParrySettings) -> void:
	if feel.slide_dust:
		dust.emit_burst(feel.slide_dust, player.global_position, -player.facing)


func _on_dive_started() -> void:
	dive_lines.start(1.0, INF)


func _on_plunge_landed() -> void:
	_foot = player.global_position
	_was_on_floor = true  # sıradan iniş tozu ayrıca kalkmasın
	if player.leap == null or not player.leap.is_landing:
		dust.emit_burst(slam_dust, _foot, 0.0)


## Oyuncu yeni odaya ışınlandı: eski odanın efektleri kalmasın, hızın sıfırlanması "ani duruş" sayılmasın
func _on_room_entered(_room_id: String, _title: String) -> void:
	trail.stop()
	speed_lines.clear()
	dive_lines.clear()
	dust.clear()
	_foot = player.global_position
	_still_timer = 0.0
	_fast_timer = 0.0


func _physics_process(delta: float) -> void:
	var on_floor := player.is_on_floor()
	var moving := player.state == Player.State.MOVE
	if _was_on_floor and not on_floor and moving and player.velocity.y < 0.0:
		dust.emit_burst(jump_dust, _foot, 0.0)
	_by_leap = _by_leap or player.state == Player.State.LEAP
	if on_floor:
		_foot = player.global_position
		if not _was_on_floor and _fall_speed >= land_min_fall_speed:
			_raise_landing_dust()
		_by_leap = false
	else:
		_fall_speed = player.velocity.y
	_was_on_floor = on_floor
	_watch_run(delta, on_floor and moving)


func _raise_landing_dust() -> void:
	if _by_leap:
		leap_landed.emit(_foot)
	else:
		dust.emit_burst(land_dust, _foot, 0.0)


func _watch_run(delta: float, grounded: bool) -> void:
	var speed := absf(player.velocity.x)
	var direction := signf(player.velocity.x)
	_fast_timer -= delta
	if not grounded:
		_still_timer = 0.0
		_fast_timer = 0.0
		return
	if speed >= start_speed and _still_timer >= still_time:
		_raise(&"run_start", run_start_dust, _foot, -direction)  # itilen ayağın arkasına
	if speed >= stop_from_speed:
		_fast_timer = stop_window
		_fast_direction = direction
	elif _fast_timer > 0.0 and (speed < still_speed or direction != _fast_direction):
		_fast_timer = 0.0
		if not player.is_on_wall():
			_raise(&"run_stop", run_stop_dust, _foot, _fast_direction)  # kayan ayağın önüne
	if speed < still_speed:
		_still_timer += delta
	elif speed >= start_speed:
		_still_timer = 0.0
