class_name VariedSound
extends Node
## Çeşitli tek ses: çeşit rastgeledir ama aynısı art arda gelmez, perde ve gürlük her çalışta azıcık oynar.
## Her çalış ayrı kanaldan çıkar: yenisi, süren kuyruğun perdesini değiştirmez.

signal played(variant: int, pitch: float, volume_db: float)

const VOICES := 3

var variants: Array = []                     ## AudioStreamWAV, adı resource_name; boşsa ses susar
var volume_db: float = 0.0
var pitch_spread: float = 0.0                ## 0,05: perde en çok %5 oynar
var volume_spread: float = 0.0               ## dB

var _random := RandomNumberGenerator.new()   ## Kendi zarı: oyunun rastgeleliğini kaydırmaz
var _last: int = -1
var _next_voice: int = 0
var _voices: Array[AudioStreamPlayer] = []


func _ready() -> void:
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		voice.bus = &"SFX"
		add_child(voice)
		_voices.append(voice)


## Rastgele bir çeşit, gain_db kadar kısık ya da gür. Çalan kanalı döndürür; çeşit yoksa null
func play(gain_db: float = 0.0) -> AudioStreamPlayer:
	return null if variants.is_empty() else _start(_pick(), gain_db)


## Adı verilen çeşit; o dosya yoksa susar
func play_named(title: String) -> AudioStreamPlayer:
	var index := variants.find_custom(func(stream: AudioStreamWAV) -> bool: return stream.resource_name == title)
	return null if index < 0 else _start(index)


func _start(variant: int, gain_db: float = 0.0) -> AudioStreamPlayer:
	_last = variant
	var voice := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	voice.stream = variants[_last]
	voice.pitch_scale = 1.0 + _random.randf_range(-pitch_spread, pitch_spread)
	voice.volume_db = volume_db + gain_db + _random.randf_range(-volume_spread, volume_spread)
	voice.play()
	played.emit(_last, voice.pitch_scale, voice.volume_db)
	return voice


func stop() -> void:
	for voice: AudioStreamPlayer in _voices:
		voice.stop()
	_last = -1


func _pick() -> int:
	if variants.size() == 1:
		return 0
	if _last < 0:
		return _random.randi() % variants.size()
	return (_last + _random.randi_range(1, variants.size() - 1)) % variants.size()
