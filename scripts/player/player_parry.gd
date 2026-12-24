class_name PlayerParry
extends Node
## Parry: ayrı tuş, kısa pencere. player.tscn açar (enabled); kapatınca tuş iş yapmaz.
## Oyuncudan ve düşmanlardan önce işlenir: tuşa basılan karede pencere açıktır.
## Yürümeyi, zıplamayı, dash'i hiç bekletmez; yalnız vuruşu bekletir.

const ABSORB_TIME := 0.04             ## Korunurken gelen balta inişi sürdükçe (her karede vurur) koruma uzar
const SLIDE_END_SPEED := 8.0         ## Altında kayma bitmiş sayılır (PlayerAnimator.run_min_speed ile aynı)

signal started(settings: ParrySettings)
signal clashed(contact: Vector2, facing: float, feel: ParrySettings)
signal met(enemy: Enemy)             ## Kimin hamlesi karşılandı; düşman daha tepki vermedi
signal cleared                       ## Oda değişti: görünüş ve ses de silinir
signal released(feel: ParrySettings) ## Çarpma duraksaması bitti, kayma başlıyor

enum Pose { NONE, RAISE, GUARD, RELEASE }

@export var enabled: bool = false
@export var settings: ParrySettings  ## Pencere ve ceza hep buradan; çarpma da, düşman başkasını istemezse

var frozen: bool = false             ## Çarpma duraksaması: basılan tuşlar bekler, bitince çıkar
var _buffer: float = 0.0
var _window: float = 0.0
var _lock: float = 0.0               ## Vuruşun beklemesi
var _parry_lock: float = 0.0         ## Parry'nin beklemesi: art arda ıskada uzar
var _protect: float = 0.0
var _since_press: float = INF
var _misses: int = 0                 ## Art arda boşa basış
var _clashed: bool = false           ## Bu pencere bir vuruş karşıladı
var _pose_time: float = 0.0
var _release: float = 0.0
var _riposte: float = 0.0
var _sliding: bool = false           ## Çarpmadan sonra geri kayıyor: duruş kayma bitene kadar sürer (yalnız görüntü)
var _feel: ParrySettings             ## Son çarpmanın ayarı
var _freeze_id: int = 0              ## Sıfırlanan duraksama sonradan bitip yenisini bozmasın
var _target: Enemy                   ## Son karşılanan düşman

@onready var _player: Player = get_parent() as Player


func _ready() -> void:
	process_physics_priority = -10
	set_physics_process(enabled)


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("parry"):
		_buffer = settings.buffer_time
		if _since_press >= settings.forgive_time:
			_misses = 0
			_parry_lock = 0.0
		_since_press = 0.0               # beklemede yutulan basış da sayılır: tuşu ezen cezadan çıkamaz
	else:
		_buffer -= delta
	_since_press += delta
	_lock -= delta
	_parry_lock -= delta
	_protect -= delta
	_release -= delta
	_riposte -= delta
	_pose_time += delta
	if not frozen:
		_sliding = _sliding and _player.state == Player.State.MOVE and Input.get_axis("move_left", "move_right") == 0.0 and absf(_player.velocity.x) > SLIDE_END_SPEED
	if _window > 0.0:
		_window -= delta
		if _window <= 0.0005:
			_close(settings.release_time)
		elif not _player.is_on_floor() or _player.state != Player.State.MOVE:
			_close(0.0)
	if _buffer > 0.0 and _parry_lock <= 0.0005 and (_window <= 0.0 or _clashed) and not frozen and _player.can_parry():
		_open()


## Yeni oda ya da yeni koşu: ceza, pencere ve süren çarpma silinir
func reset() -> void:
	_window = 0.0
	_buffer = 0.0
	_lock = 0.0
	_parry_lock = 0.0
	_protect = 0.0
	_release = 0.0
	_riposte = 0.0
	_misses = 0
	_since_press = INF
	_clashed = false
	_sliding = false
	_target = null
	frozen = false
	_freeze_id += 1
	cleared.emit()


func is_open() -> bool:
	return _window > 0.0


func is_protected() -> bool:
	return frozen or _protect > 0.0


## Pencere boşa açıkken ve hemen ardından vuruş bekler; karşıladıysa beklemez
## Yeni vuruş en az bu kadar bekler (geri çevrilen vuruş); basılan tuş eskimez, dash ve parry beklemez
func delay_attack(time: float) -> void:
	if enabled:
		_lock = maxf(_lock, time)


func blocks_attack() -> bool:
	return frozen or (_window > 0.0 and not _clashed) or _lock > 0.0005


func pose() -> Pose:
	if frozen:
		return Pose.GUARD
	if _window > 0.0 and not _clashed:
		return Pose.RAISE if _pose_time < settings.raise_time else Pose.GUARD
	return Pose.RELEASE if _release > 0.0 or (_sliding and not _player.combat.is_charging()) else Pose.NONE


## Çarpmanın ağırlığını düşman söyler (EnemyStats.parry_feel)
func feel_for(enemy: Enemy) -> ParrySettings:
	return enemy.stats.parry_feel if enemy.stats.parry_feel else settings


## Önden gelen, karşılanabilir vuruş pencereye denk geldiyse ya da başarının koruması sürüyorsa true: hasar işlenmez
func try_parry(hit: HitData) -> bool:
	if hit.attacker == null:
		return false
	if _window <= 0.0 or (hit.source_x - _player.global_position.x) * _player.facing < 0.0:
		if is_protected():
			_protect = maxf(_protect, ABSORB_TIME)
			return true
		return false
	_clashed = true
	_misses = 0
	_since_press = INF
	_protect = settings.protect_time
	_target = hit.attacker
	_feel = feel_for(_target)
	met.emit(_target)                    # düşman o anki hamlesindeyken
	_target.parried(_player, _feel)
	_riposte = _target.open_left()       # karşılık penceresi düşmanın sersemliği kadar
	_player.velocity.x = -_player.facing * ParrySettings.launch_speed(_feel.slide, _player.movement.ground_decel)
	_sliding = true
	var contact := _target.stats.parry_contact if _target.stats.parry_contact else _feel.contact
	clashed.emit(_player.global_position + Vector2(contact.x * _player.facing, contact.y), _player.facing, _feel)
	if not frozen:
		_freeze()
	return true


## Karşılık vuruşu: düşman geri itildiyse ilk vuruş aradaki yolu kalkışında kapatır
func riposte_speed(startup: float) -> float:
	if _riposte <= 0.0 or not is_instance_valid(_target) or _target.dead:
		return 0.0
	var there := _target.global_position.x + _target.velocity.x * _feel.riposte_lead
	var gap := (there - _player.global_position.x) * _player.facing
	return clampf((gap - _feel.riposte_gap) / startup, 0.0, _feel.riposte_max_speed)


func _open() -> void:
	_window = settings.windows[mini(_misses, settings.windows.size() - 1)]
	_misses += 1
	_buffer = 0.0
	_pose_time = 0.0
	_clashed = false
	_player.begin_parry()
	started.emit(settings)


func _close(release: float) -> void:
	_window = 0.0
	if not _clashed:
		_lock = settings.miss_lock
		_parry_lock = settings.parry_locks[mini(_misses, settings.parry_locks.size()) - 1]
		_release = release


func _freeze() -> void:
	frozen = true
	_freeze_id += 1
	var id := _freeze_id
	var feel := _feel
	if feel.shake_push:
		_player.fx.jolt(Vector2(-_player.facing, 0.35), feel.shake, feel.shake_time)
	else:
		_player.fx.shake(feel.shake, feel.shake_time)
	await _player.fx.hitstop(feel.hitstop, true)
	if id != _freeze_id:
		return
	frozen = false
	_release = settings.release_time
	released.emit(feel)
