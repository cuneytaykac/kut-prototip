class_name VariedSound
extends Node
## Çeşitli tek ses: çeşit rastgeledir ama aynısı art arda gelmez, perde ve gürlük her çalışta azıcık oynar.
## Her çalış ayrı kanaldan çıkar: yenisi, süren kuyruğun perdesini değiştirmez.
## Yeri olan ses (play_from) o yandan biraz daha gür duyulur; uzaklık sesi kısmaz.

signal played(variant: int, pitch: float, volume_db: float)

const VOICES := 3
const CENTER_DB := 6.02                      ## 2B kanal ortadaki sesi iki kulağa böler; ortadan çalanla aynı gürlükte olsun
const FAR := 100000.0

var voices: int = VOICES                     ## Aynı anda en çok; fazlası en eskisini keser
@export var variants: Array = []                     ## AudioStream; sırası play_at içindir. Boş yer (null): o çeşit yok, susar
var volume_db: float = 0.0
@export var pitch_spread: float = 0.0                ## 0,05: perde en çok %5 oynar
var volume_spread: float = 0.0               ## dB

var _random := RandomNumberGenerator.new()   ## Kendi zarı: oyunun rastgeleliğini kaydırmaz
var _last: int = -1
var _next_voice: int = 0
var _voices: Array[AudioStreamPlayer] = []
var _placed: Array[AudioStreamPlayer2D] = []
var _next_placed: int = 0


func _ready() -> void:
	for i in voices:
		var voice := AudioStreamPlayer.new()
		voice.bus = &"SFX"
		add_child(voice)
		_voices.append(voice)


## Rastgele bir çeşit, gain_db kadar kısık ya da gür. Çalan kanalı döndürür; çeşit yoksa null
func play(gain_db: float = 0.0) -> AudioStreamPlayer:
	var index := _pick()
	return null if index < 0 else _start(index, gain_db)


## Sıradaki çeşit (0: ilki), gain_db kadar kısık ya da gür; yoksa susar
func play_at(index: int, gain_db: float = 0.0) -> AudioStreamPlayer:
	return _start(index, gain_db) if index < variants.size() and variants[index] else null


func _start(variant: int, gain_db: float = 0.0) -> AudioStreamPlayer:
	_last = variant
	var voice := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % voices
	voice.stream = variants[_last]
	voice.pitch_scale = 1.0 + _random.randf_range(-pitch_spread, pitch_spread)
	voice.volume_db = volume_db + gain_db + _random.randf_range(-volume_spread, volume_spread)
	voice.play()
	played.emit(_last, voice.pitch_scale, voice.volume_db)
	return voice


## play gibi, ama place'ten (dünya) gelir. pan: ekranın kenarındaki ses o yana ne kadar kayar (0: ortada, 1: çok)
func play_from(place: Vector2, pan: float, gain_db: float = 0.0) -> AudioStreamPlayer2D:
	var index := _pick()
	if index < 0:
		return null
	if _placed.is_empty():
		_make_placed()
	_last = index
	var voice := _placed[_next_placed]
	_next_placed = (_next_placed + 1) % voices
	voice.position = place
	voice.panning_strength = pan
	voice.stream = variants[index]
	voice.pitch_scale = 1.0 + _random.randf_range(-pitch_spread, pitch_spread)
	var level := volume_db + gain_db + _random.randf_range(-volume_spread, volume_spread)
	voice.volume_db = level + CENTER_DB
	voice.play()
	played.emit(index, voice.pitch_scale, level)
	return voice


func _make_placed() -> void:
	for i in voices:
		var voice := AudioStreamPlayer2D.new()
		voice.bus = &"SFX"
		voice.attenuation = 0.0
		voice.max_distance = FAR
		add_child(voice)
		_placed.append(voice)


func stop() -> void:
	for voice: AudioStreamPlayer in _voices:
		voice.stop()
	for voice: AudioStreamPlayer2D in _placed:
		voice.stop()
	_last = -1


## Son çalandan başkası; tek çeşit varsa o. Hiç yoksa -1
func _pick() -> int:
	var others := range(variants.size()).filter(func(i: int) -> bool: return variants[i] != null and i != _last)
	if others.is_empty():
		return _last
	return others[_random.randi() % others.size()]
