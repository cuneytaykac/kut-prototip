class_name SwordSounds
extends Node
## Çırağın dövüş ve adım seslerini doğru anda çalar. Oyuncuyu yalnız dinler ve okur (PlayerEffects gibi), hiçbir şeyini değiştirmez.
## Fizik önceliği 1: oyuncu o kareyi işledikten sonra bakar, ses vuruşla aynı karede başlar.
## Bir savuruş kaç düşmana değerse değsin tek isabet sesi ve altında tek düşman sesi çıkar; hangisi olduğu, o karedeki bütün isabetlerden sonra seçilir.

const SWING := &"savurma"
const HIT := &"isabet"
const CHARGE := &"hazirlik"
const LANDING := &"inis"
const SLAM := &"cakis"
const KINDS: Array[StringName] = [SWING, HIT, CHARGE, LANDING, SLAM]
const FINISH := &"isabet_son"                ## Kombonun son vuruşu; takımda yoksa isabet çalar
const KILL := &"olum"                        ## Öldüren vuruş; takımda yoksa isabet çalar
const HELD := &"darbe_kormos_direnc"         ## Kalkmış baltayı durdurmayan vuruş; takımda yoksa isabet çalar
const DASH := &"dash"
const BONE := &"darbe_kormos"                ## Vurulan Körmös, isabetin altında
const HIDE := &"darbe_domuz"                 ## Vurulan domuz
const LEAP := &"sicrayis"
const STEP := &"adim"
const EXTRAS: Array[StringName] = [FINISH, KILL, HELD, DASH, BONE, HIDE, LEAP, STEP]   ## Takımda yoksa susar; kanalları, takım getirince kurulur
const STRUCK: Array[StringName] = [HIT, FINISH, KILL, HELD]   ## Hepsi isabettir: perdesi az oynar, gürlüğü birlikte kısılır
const QUIET := 0.001                         ## Hazırlığın girişteki ve çıkıştaki gürlüğü

@export var player: Player
@export var rules: SwordSoundRules

var sounds: Dictionary[StringName, VariedSound] = {}

var _swing: int = -1                         ## Gecikmesi dolunca çalacak savurma; -1: yok
var _swing_wait: float = 0.0
var _charging: bool = false                  ## Hazırlık ya da ağır vuruşun kalkışı sürüyor
var _charge_voice: AudioStreamPlayer
var _charge_level: float = 1.0               ## Hazırlık sesinin bu çalıştaki tam gürlüğü
var _charge_fade: Tween
var _hushed: Dictionary[StringName, float] = {}      ## Ses → düzeyi (dB); başka gür seslerle aynı anda çalarken
var _struck: Array[Enemy] = []               ## Bu karede vurulan düşmanlar
var _hit_kind: StringName = &""              ## Bu karede çalacak isabet sesi; boş: yok
var _hit_gain: float = 0.0
var _has_mourned: bool = false               ## Bu savuruşun ölüm sesi çaldı
var _feet := RandomNumberGenerator.new()     ## Kendi zarı: oyunun rastgeleliğini kaydırmaz

@onready var _combat: PlayerCombat = player.get_node("Combat") as PlayerCombat   # player.combat oyuncu hazır olunca dolar


func _ready() -> void:
	process_physics_priority = 1
	for kind: StringName in KINDS:
		_add(kind)
	use(rules.streams())
	_combat.phase_started.connect(_on_phase_started)
	_combat.hit_landed.connect(_on_hit_landed)
	(player.get_node("Dash") as PlayerDash).started.connect(_on_dash_started)
	(player.get_node("GroundDust") as GroundDust).stepped.connect(_tread)
	(player.get_node("Plunge") as PlayerPlunge).landed.connect(func() -> void: sounds[SLAM].play(_hushed.get(SLAM, 0.0)))


func _add(kind: StringName) -> void:
	var sound := VariedSound.new()
	sound.name = String(kind)
	sound.volume_db = rules.volume_db
	sound.pitch_spread = rules.hit_pitch_spread if kind in STRUCK else rules.pitch_spread
	sound.volume_spread = _spread_of(kind)
	add_child(sound)
	sounds[kind] = sound


func _spread_of(kind: StringName) -> float:
	return rules.step_volume_spread if kind == STEP else rules.volume_spread


## Verilen sesler, boşu verilene dek bu düzeyde ve oynamadan çalar (kırılma denemesi: SmashSounds)
func hush(levels: Dictionary[StringName, float]) -> void:
	_hushed = levels
	for kind: StringName in sounds:
		sounds[kind].volume_spread = 0.0 if levels.has(HIT if kind in STRUCK or kind in [BONE, HIDE] else kind) else _spread_of(kind)


## Çalınacak sesler (ses → çeşitleri); verilmeyen ses susar
func use(streams: Dictionary[StringName, Array]) -> void:
	for kind: StringName in EXTRAS:
		if streams.get(kind, []) and not sounds.has(kind):
			_add(kind)
	for kind: StringName in sounds:
		sounds[kind].stop()
		sounds[kind].variants = streams.get(kind, [])
	_charge_voice = null
	_swing = -1


func _physics_process(delta: float) -> void:
	if _combat.phase != PlayerCombat.Phase.STARTUP:
		_swing = -1                          # vuruş inmeden kesildi
	if _swing >= 0 and _swing_wait <= 0.0:
		sounds[SWING].play_at(_swing)
		_swing = -1
	_swing_wait -= delta
	_play_hit()
	_set_charging(_is_gathering())


## Ağır vuruş toplanıyor ya da kalkıyor. Ölürken ve sersemken basılı tuş toplanma sayılmaz
func _is_gathering() -> bool:
	if player.state != Player.State.MOVE and player.state != Player.State.ATTACK:
		return false
	return _combat.is_charging() or (_combat.phase == PlayerCombat.Phase.STARTUP and _combat.move == PlayerCombat.Move.HEAVY)


func _on_phase_started(phase: PlayerCombat.Phase, move: PlayerCombat.Move, index: int) -> void:
	if phase == PlayerCombat.Phase.STARTUP:
		_has_mourned = false
	if phase == PlayerCombat.Phase.STARTUP and move == PlayerCombat.Move.COMBO:
		_swing = index
		_swing_wait = rules.swing_delays[index]
	elif phase == PlayerCombat.Phase.STARTUP and move == PlayerCombat.Move.AIR:
		sounds[SWING].play()
	elif phase == PlayerCombat.Phase.ACTIVE and move == PlayerCombat.Move.HEAVY:
		sounds[LANDING].play()


func _on_hit_landed(step: AttackStep) -> void:
	var enemy := _combat.last_target().get_parent() as Enemy
	if enemy:
		_struck.append(enemy)
	var on_landing := _combat.move == PlayerCombat.Move.HEAVY or _combat.move == PlayerCombat.Move.SLAM
	_hit_gain = _hushed.get(HIT, rules.hit_under_landing_db if on_landing else 0.0)
	if _combat.is_first_target():
		_hit_kind = FINISH if step == _combat.combo.steps[-1] and _has(FINISH) else HIT
	if _hit_kind and enemy is Kormos and (enemy as Kormos).holds_axe() and _has(HELD):   # sonra bakılmaz: boştaki, vuruşun ardından aynı karede kalkabilir
		_hit_kind = HELD


## Ölen varsa ölüm sesi, isabetinkinin yerine. Savuruş sürerken sonradan değdiği ölürse o da duyulur, bir kez
func _play_hit() -> void:
	if not _has_mourned and _has(KILL) and _struck.any(func(enemy: Enemy) -> bool: return enemy.dead):
		_has_mourned = true
		_hit_kind = KILL
	if _hit_kind:
		sounds[_hit_kind].play(_hit_gain)
	if _hit_kind in [HIT, FINISH]:
		_play_answer()
	_struck.clear()
	_hit_kind = &""


## Vurulanın sesi; aynı anda ikisine değen savuruşta bir kez
func _play_answer() -> void:
	for enemy: Enemy in _struck:
		var kind := HIDE if enemy is Boar else BONE if enemy is Kormos or enemy is KormosArcher else &""
		if kind and _has(kind):
			sounds[kind].play(_hit_gain)
			return


## Taştan kopuş (PlayerLeap). Havadaki dash taşta yakalandıysa onun sesi kesilir
func kick_off() -> void:
	if _has(LEAP):
		sounds[DASH].stop()
		sounds[LEAP].play()


## Ayak yere değdi (0 ya da 1)
func _tread(foot: int) -> void:
	if _has(STEP):
		sounds[STEP].play_at(foot + 2 * _feet.randi_range(0, 1))


func _has(kind: StringName) -> bool:
	return sounds.has(kind) and not sounds[kind].variants.is_empty()


func _on_dash_started() -> void:
	if _has(DASH):
		sounds[DASH].play()


func _set_charging(on: bool) -> void:
	if on == _charging:
		return
	_charging = on
	if on:
		_charge_voice = sounds[CHARGE].play()
		if _charge_voice:
			_charge_level = _charge_voice.volume_linear
			_charge_voice.volume_linear = _charge_level * QUIET
			_fade_charge(_charge_level, rules.charge_fade_in, Tween.EASE_IN)
	elif _charge_voice and _charge_voice.playing:
		_fade_charge(_charge_level * QUIET, rules.charge_fade_out, Tween.EASE_OUT).tween_callback(_charge_voice.stop)


## Vuruş duraksaması (Engine.time_scale) kısılmayı yavaşlatmasın
func _fade_charge(to: float, time: float, ease_type: Tween.EaseType) -> Tween:
	if _charge_fade:
		_charge_fade.kill()
	_charge_fade = create_tween().set_ignore_time_scale().set_trans(Tween.TRANS_QUAD).set_ease(ease_type)
	_charge_fade.tween_property(_charge_voice, "volume_linear", to, time)
	return _charge_fade
