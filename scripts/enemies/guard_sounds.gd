class_name GuardSounds
extends Node
## Savunan Körmös'ün sesi (deneme, GuardRules): geri çevrilen vuruşta kalın bir direnç, demir kırılınca çatlama. Eldeki seslerle; yeni ses yok.

var _guard: KormosGuard
var _bounce := VariedSound.new()
var _break := VariedSound.new()


func _init(guard: KormosGuard) -> void:
	_guard = guard
	var rules := guard.rules
	_bounce.variants = rules.bounce_sounds
	_bounce.volume_db = rules.bounce_db
	_break.variants = rules.break_sounds
	_break.volume_db = rules.break_db
	add_child(_bounce)
	add_child(_break)
	guard.bounced.connect(_on_bounced)
	guard.iron_broke.connect(func(_direction: float) -> void: _break.play())


func _on_bounced(_hit: HitData) -> void:
	var voice := _bounce.play()
	if voice:
		voice.pitch_scale *= _guard.rules.bounce_pitch
