class_name SwordSounds
extends Node
## Yalnız test odası: kılıç seslerini doğru anda çalar. Oyuncuyu yalnız okur (PlayerEffects gibi), hiçbir şeyini değiştirmez.
## Fizik önceliği 1: oyuncu o kareyi işledikten sonra bakar, ses vuruşla aynı karede başlar.

const SWING := &"savurma"
const HIT := &"isabet"
const CHARGE := &"hazirlik"
const LANDING := &"inis"
const SLAM := &"cakis"
const KINDS: Array[StringName] = [SWING, HIT, CHARGE, LANDING, SLAM]
const QUIET := 0.001                         ## Hazırlığın girişteki ve çıkıştaki gürlüğü

@export var player: Player
@export var rules: SwordSoundRules

var sounds: Dictionary[StringName, VariedSound] = {}

var _phase := PlayerCombat.Phase.NONE
var _phase_left: float = 0.0
var _swing: String = ""                      ## Gecikmesi dolunca çalacak savurma
var _swing_wait: float = 0.0
var _charging: bool = false                  ## Hazırlık ya da ağır vuruşun kalkışı sürüyor
var _charge_voice: AudioStreamPlayer
var _charge_level: float = 1.0               ## Hazırlık sesinin bu çalıştaki tam gürlüğü
var _charge_fade: Tween

@onready var _combat: PlayerCombat = player.get_node("Combat") as PlayerCombat   # player.combat oyuncu hazır olunca dolar


func _ready() -> void:
	process_physics_priority = 1
	for kind: StringName in KINDS:
		var sound := VariedSound.new()
		sound.name = String(kind)
		sound.volume_db = rules.volume_db
		sound.pitch_spread = rules.hit_pitch_spread if kind == HIT else rules.pitch_spread
		sound.volume_spread = rules.volume_spread
		add_child(sound)
		sounds[kind] = sound
	_combat.hit_landed.connect(_on_hit_landed)
	(player.get_node("Plunge") as PlayerPlunge).landed.connect(func() -> void: sounds[SLAM].play())


## Boş takım: sessiz
func use(set_of_sounds: SoundSet) -> void:
	for kind: StringName in KINDS:
		sounds[kind].stop()
		sounds[kind].variants = set_of_sounds.streams(kind)
	_charge_voice = null
	_swing = ""


func _physics_process(delta: float) -> void:
	var phase := _combat.phase
	var move := _combat.move
	var began := phase == PlayerCombat.Phase.STARTUP and (_phase != phase or _combat._phase_timer > _phase_left)
	if phase != PlayerCombat.Phase.STARTUP:
		_swing = ""                          # vuruş inmeden kesildi
	_swing_wait -= delta
	if began and move == PlayerCombat.Move.COMBO:
		_swing = "%s_%d" % [SWING, _combat._index + 1]
		_swing_wait = rules.swing_delays[_combat._index]
	elif began and move == PlayerCombat.Move.AIR:
		sounds[SWING].play()
	elif phase == PlayerCombat.Phase.ACTIVE and _phase != phase and move == PlayerCombat.Move.HEAVY:
		sounds[LANDING].play()
	if _swing and _swing_wait <= 0.0:
		sounds[SWING].play_named(_swing)
		_swing = ""
	_phase = phase
	_phase_left = _combat._phase_timer
	_set_charging(_combat.is_charging() or (phase == PlayerCombat.Phase.STARTUP and move == PlayerCombat.Move.HEAVY))


func _on_hit_landed(_step: AttackStep) -> void:
	if _combat.is_first_target():
		var on_landing := _combat.move == PlayerCombat.Move.HEAVY or _combat.move == PlayerCombat.Move.SLAM
		sounds[HIT].play(rules.hit_under_landing_db if on_landing else 0.0)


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
