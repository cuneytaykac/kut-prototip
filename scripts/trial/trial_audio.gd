class_name TrialAudio
extends Node
## Isı denemesi: yedi geçici ses (tools/trial/make_trial_sounds.py üretir).
## Kızıl vuruşun perdesi ısıyla yükselir: silahın ne kadar kızdığı kulaktan da anlaşılır.

const SOUNDS: Dictionary[StringName, AudioStream] = {
	&"hit_cold": preload("res://assets/trial/hit_cold.wav"),
	&"hit_red": preload("res://assets/trial/hit_red.wav"),
	&"hit_white": preload("res://assets/trial/hit_white.wav"),
	&"bellows": preload("res://assets/trial/bellows.wav"),
	&"steam": preload("res://assets/trial/steam.wav"),
	&"darken": preload("res://assets/trial/darken.wav"),
	&"warning": preload("res://assets/trial/warning.wav"),
}

var config: HeatTrialConfig
var heat: TrialHeat
var play_count: Dictionary[StringName, int] = {}   ## Denetim betiği hangi sesin çaldığını buradan okur
var _players: Dictionary[StringName, AudioStreamPlayer] = {}


func _ready() -> void:
	for sound: StringName in SOUNDS:
		var p := AudioStreamPlayer.new()
		p.stream = SOUNDS[sound]
		p.max_polyphony = 4
		add_child(p)
		_players[sound] = p
		play_count[sound] = 0


func play(sound: StringName, pitch: float = 1.0, extra_db: float = 0.0) -> void:
	var p := _players[sound]
	p.pitch_scale = pitch
	p.volume_db = config.volume_db + extra_db
	p.play()
	play_count[sound] += 1


## Vuruş sesi silahın hâline göre değişir; ağır vuruşlar daha kalın
func play_hit(stage: TrialHeat.Stage, strong: bool) -> void:
	var pitch := randf_range(0.97, 1.03) * (0.86 if strong else 1.0)
	match stage:
		TrialHeat.Stage.COLD:
			play(&"hit_cold", pitch)
		TrialHeat.Stage.RED:
			var rise := inverse_lerp(config.red_threshold, config.heat_max, heat.value)
			play(&"hit_red", pitch * lerpf(0.92, 1.15, clampf(rise, 0.0, 1.0)))
		TrialHeat.Stage.WHITE:
			play(&"hit_white", pitch)


## Titreşim uyarısı kalan süreye oturur; akkor uzar, harcanır ya da biterse susar
func set_warning(on: bool) -> void:
	if on:
		play(&"warning")
	else:
		_players[&"warning"].stop()
