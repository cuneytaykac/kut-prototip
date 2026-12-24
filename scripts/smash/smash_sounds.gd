class_name SmashSounds
extends Node
## Kırılma seslerini çalar. Kırılan eşyanın sesi adıyla gelir: her resmin kendi sesi var (PropLook.sound).
## Çakış anında kılıcın sesini kısar: birlikte çalınca tavanı aşmasınlar.

const GROUND := &"yer"
const BODY := &"govde"
const CHIP := &"kiymik"
const ROCK := &"kaya"
const LAUNCH := &"firla"
const GRASS := &"ot"
const WOOD := &"parca_tahta"
const KINDS: Array[StringName] = [GROUND, BODY, CHIP, ROCK, LAUNCH, GRASS, WOOD]   ## Her odada gereken
const MOST_VARIANTS := 6

@export var rules: SmashSoundRules

var sounds: Dictionary[StringName, VariedSound] = {}


func _ready() -> void:
	for kind: StringName in KINDS:
		prepare(kind)


## Dosyalarını önceden okur: kırılma ânında disk beklenmesin
func prepare(kind: StringName) -> void:
	if kind.is_empty() or sounds.has(kind):
		return
	var sound := VariedSound.new()
	sound.name = String(kind)
	sound.variants = _files(kind)
	sound.pitch_spread = 0.0 if kind == GROUND or kind == BODY else rules.pitch_spread
	add_child(sound)
	sounds[kind] = sound


## place: sesin geldiği yer (dünya); verilmezse ortadan. Kırılan eşyanın sesi durduğu yandan biraz daha gür duyulur
func play(kind: StringName, gain_db: float, place: Vector2 = Vector2.INF) -> void:
	prepare(kind)
	if not sounds.has(kind):
		return
	if place.is_finite():
		sounds[kind].play_from(place, rules.pan, gain_db)
	else:
		sounds[kind].play(gain_db)


## Taştan sıçrayışın çakışı: yer çatlar, ölen varsa gövdesi bir an sonra
func play_slam(killed: bool) -> void:
	play(GROUND, rules.ground_db)
	if not killed:
		return
	await get_tree().create_timer(rules.body_delay, true, false, true).timeout
	play(BODY, rules.body_db)


## Bu inişte kılıcın çakışı ve isabeti kısık çalsın; boş verilince eskisine döner
func hush(sword: SwordSounds, on: bool) -> void:
	var levels: Dictionary[StringName, float] = {}
	if on:
		levels = {SwordSounds.SLAM: rules.slam_db, SwordSounds.HIT: rules.hit_db}
	sword.hush(levels)


func _files(kind: StringName) -> Array:
	var found := []
	for i in range(1, MOST_VARIANTS + 1):
		var path := "%s/%s_%d.wav" % [rules.folder, kind, i]
		if ResourceLoader.exists(path):
			found.append(load(path))
	return found
