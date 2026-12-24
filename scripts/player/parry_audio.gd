class_name ParryAudio
extends Node
## Parry sesleri (tools/trial/make_parry_sounds.py üretir): basışta kısık savurma, çarpmada üç çeşit demir.

const CLASHES: Array[AudioStream] = [
	preload("res://assets/trial/parry_1.wav"),
	preload("res://assets/trial/parry_2.wav"),
	preload("res://assets/trial/parry_3.wav"),
]

var trial_clashes: Array = []        ## Denenen takımın çarpmaları; boşsa oyununkiler. Gürlükleri dosyanın kendisinde
var clash_count: int = 0             ## Denetim betiği okur
var swing_count: int = 0
var _last: int = -1

@onready var _swing: AudioStreamPlayer = $Swing
@onready var _clash: AudioStreamPlayer = $Clash


func play_swing(settings: ParrySettings) -> void:
	swing_count += 1
	_play(_swing, settings.swing_db, settings.pitch_spread)


func play_clash(_contact: Vector2, _facing: float, feel: ParrySettings) -> void:
	clash_count += 1
	_swing.stop()
	var sounds: Array = trial_clashes if trial_clashes else feel.clash_sounds if feel.clash_sounds else CLASHES
	_last = (_last + randi_range(1, sounds.size() - 1)) % sounds.size()  # aynı çeşit üst üste gelmez
	_clash.stream = sounds[_last]
	_play(_clash, 0.0 if trial_clashes else feel.clash_db, feel.pitch_spread)


func stop() -> void:
	_swing.stop()
	_clash.stop()


func _play(player: AudioStreamPlayer, volume: float, spread: float) -> void:
	player.volume_db = volume
	player.pitch_scale = 1.0 + randf_range(-spread, spread)
	player.play()
