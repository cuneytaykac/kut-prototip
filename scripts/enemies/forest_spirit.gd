class_name ForestSpirit
extends Node2D
## 4.9 — Orman İyesi (1. Bölüm'ün büyük İyesi). Öldürülmez, arındırılır.
## Tasarım: "Orman İyesi ve Diyaloglar — Tasarım" tuvali. Akış:
##   Uyku → Uyanış (diyalog) → Saldırı döngüsü (Kök Süpürme ↔ Kara Sis Yere Vuruşu)
##   → Açık pencere (katmana vuruş işler) → Katman kırıldı → Arındırma penceresi (E + Kut)
##   → Yatışma → Kut Yankısı, kapanış diyaloğu, bölüm sonu.
## Pencere kaçarsa katman yeniden örülür. Değerler: BossStats (data/bosses/forest_spirit.tres).

enum State { SLEEP, WAKING, IDLE, SWEEP_TELEGRAPH, SWEEP_STRIKE, SWEEP_WINDOW, SLAM_TELEGRAPH, SLAM_WINDOW, STAGGER, PURIFY_WINDOW, CALMING, PURIFIED }

const SPARK_SCENE := preload("res://scenes/kut_spark.tscn")
const BODY_COLOR := Color(0.24, 0.27, 0.21, 1)
const CALM_COLOR := Color(0.5, 0.69, 0.54, 1)
const LAYER_COLOR := Color(0.56, 0.36, 0.82, 1)
const WINDOW_COLOR := Color(0.94, 0.63, 0.29, 1)
const BROKEN_COLOR := Color(0.95, 0.77, 0.42, 1)
const ROOT_COLOR := Color(0.36, 0.29, 0.21, 1)
const ROOT_IDLE_COLOR := Color(0.29, 0.24, 0.18, 1)
const BODY_HALF_WIDTH := 24.0

@export var stats: BossStats
@export var wake_dialog: DialogData
@export var wake_again_dialog: DialogData
@export var outro_dialog: DialogData
@export var arena_size: Vector2 = Vector2(640, 272)  ## Sis renginin kaplayacağı alan (oda boyutu)

var state: State = State.SLEEP
var layer: int
var facing: float = -1.0
var _timer: float = 0.0
var _window_total: float = 1.0
var _next_is_sweep: bool = true
var _deny_timer: float = 0.0
var _flash: float = 0.0
var _t: float = 0.0
var _pending_dialog: DialogData

@onready var mist_tint: ColorRect = $MistTint
@onready var visual: Node2D = $Visual
@onready var outline: ColorRect = $Visual/Outline
@onready var body: ColorRect = $Visual/Body
@onready var layer_rect: ColorRect = $Visual/Layer
@onready var cracks: Node2D = $Visual/Cracks
@onready var root_area: Area2D = $Root
@onready var root_shape: CollisionShape2D = $Root/CollisionShape2D
@onready var root_visual: ColorRect = $Root/Visual
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var contact: Area2D = $Contact
@onready var slam_area: Area2D = $Slam
@onready var detector: TargetDetector = $Detector
@onready var zone: InteractionZone = $PurifyZone
@onready var prompt: Label = $Prompt


func _ready() -> void:
	layer = stats.layer_max
	hurtbox.hit_received.connect(_on_hit)
	zone.interacted.connect(_on_purify_pressed)
	Events.dialog_finished.connect(_on_dialog_finished)
	mist_tint.position = -position
	mist_tint.size = arena_size
	root_visual.visible = false
	prompt.visible = false
	cracks.visible = false


# ---------------- Durum makinesi ----------------

func _physics_process(delta: float) -> void:
	_t += delta
	_timer -= delta
	_deny_timer -= delta
	_flash = maxf(_flash - delta * 6.0, 0.0)
	var p := detector.target
	match state:
		State.SLEEP:
			if p and p.global_position.x >= stats.wake_x:
				_wake()
		State.IDLE:
			_face(p)
			_contact_damage()
			if _timer <= 0.0:
				_enter(State.SWEEP_TELEGRAPH if _next_is_sweep else State.SLAM_TELEGRAPH)
				_next_is_sweep = not _next_is_sweep
		State.SWEEP_TELEGRAPH:
			_face(p)
			_contact_damage()
			if _timer <= 0.0:
				_enter(State.SWEEP_STRIKE)
		State.SWEEP_STRIKE:
			_contact_damage()
			_set_root_length(stats.sweep_reach * clampf(1.0 - _timer / stats.sweep_strike, 0.0, 1.0))
			_damage_area(root_area, stats.sweep_damage, stats.sweep_corruption)
			if _timer <= 0.0:
				_enter(State.SWEEP_WINDOW)
		State.SWEEP_WINDOW:
			if _timer <= 0.0:
				_enter(State.IDLE)
		State.SLAM_TELEGRAPH:
			_face(p)
			_contact_damage()
			visual.position.y = -stats.slam_rise * clampf(1.0 - _timer / stats.slam_telegraph, 0.0, 1.0)
			if _timer <= 0.0:
				_slam_impact()
				_enter(State.SLAM_WINDOW)
		State.SLAM_WINDOW:
			if _timer <= 0.0:
				_enter(State.IDLE)
		State.STAGGER:
			if _timer <= 0.0:
				_enter(State.PURIFY_WINDOW)
		State.PURIFY_WINDOW:
			Events.boss_purify_window.emit(maxf(_timer, 0.0) / _window_total)
			if _timer <= 0.0:
				_purify_failed()
		State.CALMING:
			if _timer <= 0.0:
				_purified()
	_update_visuals()


func _enter(s: State) -> void:
	state = s
	visual.position.y = 0.0
	match s:
		State.IDLE:
			root_visual.visible = false
			_timer = stats.idle_time_low if layer * 2 < stats.layer_max else stats.idle_time
		State.SWEEP_TELEGRAPH:
			_timer = stats.sweep_telegraph
			_set_root_length(0.0)
			Events.screen_shake_requested.emit(1.0, stats.sweep_telegraph)
		State.SWEEP_STRIKE:
			_timer = stats.sweep_strike
			root_visual.visible = true
			root_visual.color = ROOT_COLOR
		State.SWEEP_WINDOW:
			_timer = stats.sweep_window
			root_visual.color = ROOT_IDLE_COLOR
		State.SLAM_TELEGRAPH:
			_timer = stats.slam_telegraph
			Events.screen_shake_requested.emit(1.0, stats.slam_telegraph)
		State.SLAM_WINDOW:
			_timer = stats.slam_window
		State.STAGGER:
			_timer = stats.stagger_time
			root_visual.visible = false
			Events.screen_shake_requested.emit(2.0, 0.2)
		State.PURIFY_WINDOW:
			_window_total = stats.purify_window * (stats.mist_hook_window_mult if Loadout.has_totem(&"mist_hook") else 1.0)
			_timer = _window_total
		State.CALMING:
			_timer = stats.calm_time
			Events.boss_purify_window.emit(-1.0)


func _face(p: Player) -> void:
	if p == null:
		return
	var d := signf(p.global_position.x - global_position.x)
	if d != 0.0:
		facing = d
		visual.scale.x = -d  # gözler oyuncuya baksın (çizim sola bakar)


func is_open() -> bool:
	return state == State.SWEEP_WINDOW or state == State.SLAM_WINDOW


# ---------------- Uyanış ve diyalog ----------------

func _wake() -> void:
	state = State.WAKING
	var first := not Meta.has_flag("forest_spirit_met")
	Meta.set_flag("forest_spirit_met")
	_pending_dialog = wake_dialog if first else wake_again_dialog
	Events.dialog_requested.emit(_pending_dialog)


func _on_dialog_finished(dialog: DialogData) -> void:
	if state == State.WAKING and dialog == _pending_dialog:
		Events.boss_awakened.emit(stats.display_name, layer, stats.layer_max)
		_enter(State.IDLE)
	elif state == State.PURIFIED and dialog == outro_dialog:
		Events.chapter_completed.emit(stats.kut_essence_reward)


# ---------------- Saldırılar ----------------

func _set_root_length(length: float) -> void:
	var size := Vector2(maxf(length, 1.0), stats.sweep_height)
	var center := Vector2(facing * (BODY_HALF_WIDTH + size.x / 2.0), -size.y / 2.0)
	(root_shape.shape as RectangleShape2D).size = size
	root_shape.position = center
	root_visual.size = size
	root_visual.position = center - size / 2.0


func _slam_impact() -> void:
	visual.position.y = 0.0
	_damage_area(slam_area, stats.slam_damage, stats.slam_corruption)
	for dir: float in [-1.0, 1.0]:
		var wave := ShockWave.new()
		wave.direction = dir
		wave.speed = stats.wave_speed
		wave.damage = stats.slam_damage
		wave.corruption = stats.slam_corruption
		wave.position = position + Vector2(dir * (BODY_HALF_WIDTH + ShockWave.SIZE.x / 2.0), 0)
		get_parent().add_child(wave)
	Events.screen_shake_requested.emit(3.0, 0.15)


func _contact_damage() -> void:
	_damage_area(contact, stats.contact_damage, 0)


func _damage_area(area: Area2D, amount: int, corruption: int) -> void:
	for a: Area2D in area.get_overlapping_areas():
		var hb := a as Hurtbox
		if hb and HitPath.is_open(contact, hb):
			hb.receive_hit(HitData.create(amount, signf(hb.global_position.x - global_position.x), 0.0, global_position.x, corruption))


# ---------------- Kara İz katmanı ----------------

func _on_hit(hit: HitData) -> void:
	if not is_open():
		if state != State.SLEEP and state != State.WAKING and state < State.STAGGER:
			_flash = 0.5  # sekip geçer: katman sağlamken hasar yok
		return
	var damage := hit.damage + (stats.crack_breaker_bonus if Loadout.has_totem(&"crack_breaker") else 0)
	layer = maxi(layer - damage, 0)
	_flash = 1.0
	_drop_spark()
	Events.boss_layer_changed.emit(layer, stats.layer_max)
	if layer == 0:
		_enter(State.STAGGER)


func break_layer_for_debug() -> void:
	## Geliştirme kısayolu (6): katmanı kırar, arındırma penceresine geçer
	if state == State.SLEEP or state == State.WAKING or state >= State.STAGGER:
		return
	layer = 0
	Events.boss_layer_changed.emit(layer, stats.layer_max)
	_enter(State.STAGGER)


func _drop_spark() -> void:
	var sp := SPARK_SCENE.instantiate() as KutSpark
	sp.position = position + Vector2(0, -40)
	sp.velocity = Vector2(randf_range(-110.0, 110.0), randf_range(-240.0, -150.0))
	get_parent().add_child.call_deferred(sp)


# ---------------- Arındırma ----------------

func _on_purify_pressed(p: Player) -> void:
	print("Arındırma denemesi (durum %s, kıvılcım %d)" % [State.keys()[state], p.spark_count()])
	if state != State.PURIFY_WINDOW:
		return
	if p.spend_sparks(stats.purify_cost):
		_enter(State.CALMING)
	else:
		prompt.text = "Yetersiz Kut (%d/%d)" % [p.spark_count(), stats.purify_cost]
		_deny_timer = 1.2


func _purify_failed() -> void:
	print("Arındırma penceresi kaçtı: katman %d'ye örüldü" % stats.regrow_to)
	layer = stats.regrow_to
	Events.boss_purify_window.emit(-1.0)
	Events.boss_layer_changed.emit(layer, stats.layer_max)
	Events.boss_message.emit("Katman yeniden örüldü")
	_enter(State.IDLE)


func _purified() -> void:
	state = State.PURIFIED
	Meta.add_kut_essence(stats.kut_essence_reward)  # Kut Yankısı
	Meta.set_flag("forest_spirit_purified")
	if detector.target:
		detector.target.rest()
	print("Orman İyesi arındırıldı: +%d Kut Özü (toplam %d)" % [stats.kut_essence_reward, Meta.kut_essence])
	Events.boss_purified.emit()
	Events.dialog_requested.emit(outro_dialog)


# ---------------- Görünüm ----------------

func _update_visuals() -> void:
	var calm := state == State.CALMING or state == State.PURIFIED
	var broken := state == State.STAGGER or state == State.PURIFY_WINDOW
	# Gövde: açık pencerede çöker, sakinleşince yosun yeşiline döner
	body.offset_top = -58.0 if (is_open() or broken) else -64.0
	if calm:
		var k := 1.0 if state == State.PURIFIED else 1.0 - clampf(_timer / stats.calm_time, 0.0, 1.0)
		body.color = BODY_COLOR.lerp(CALM_COLOR, k)
	else:
		body.color = BODY_COLOR.lerp(Color.WHITE, _flash * 0.6)
	# Kara İz katmanı
	var telegraph := state == State.SWEEP_TELEGRAPH or state == State.SLAM_TELEGRAPH
	var alpha := 0.0 if (layer == 0 or calm or broken) else 0.25 + 0.35 * float(layer) / float(stats.layer_max)
	if telegraph:
		alpha = minf(alpha + 0.25 + 0.15 * sin(_t * 18.0), 1.0)
	layer_rect.color = Color(LAYER_COLOR, alpha)
	layer_rect.offset_top = body.offset_top
	# Kenar: turuncu = açık pencere, altın = katman kırıldı
	outline.visible = is_open() or broken
	outline.color = BROKEN_COLOR if broken else WINDOW_COLOR
	outline.offset_top = body.offset_top - 2.0
	cracks.visible = broken
	# Sis: arındırma penceresinde açılır
	var tint := 0.12 if (broken or calm) else 0.0
	mist_tint.color.a = move_toward(mist_tint.color.a, tint, get_physics_process_delta_time() * 0.3)
	# İstem
	var show_prompt := state == State.PURIFY_WINDOW and (zone.has_player() or _deny_timer > 0.0)
	prompt.visible = show_prompt
	if show_prompt and _deny_timer <= 0.0:
		prompt.text = "[E] Kut ile yatıştır · %d Kut" % stats.purify_cost
