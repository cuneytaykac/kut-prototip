class_name KormosYeniRoom
extends Node
## Yeni baltalının deneme odası: odadaki SON düşman ölünce kısa bir ağır çekim. Son düşen yeni baltalıysa ağır çekim ölüm
## klibinin olaylarına bağlıdır (çatlağın sonundan dağılmanın başına); değilse (okçu) süreli. Oyuncunun girdisi yutulmaz:
## yalnız oyunun hızı düşer. Ana oyunda da aynı düğüm (kul_bozkiri.tscn): yalnız içinde yeni baltalı ölen odada işler,
## Baş Körmös'ün mezarı gibi baltalısız odaya dokunmaz.

const SLOW := 0.3                            ## Ağır çekimde oyunun hızı
const SLOW_TIME := 0.6                       ## Süreli ağır çekim, gerçek saatle (sn)
const FRESH := 0.1                           ## Oda temizlendiğinde bundan yeni ölüm klibi: son düşen o

@export var trial: SteppeTrial

var is_slow: bool = false

var _deaths: Array[KormosYeniDeath] = []
var _last: KormosYeniDeath                   ## Ağır çekimi süren klip


func _ready() -> void:
	trial.room_changed.connect(_on_room_changed)


func _exit_tree() -> void:
	_resume()


func _on_room_changed(_index: int) -> void:
	_resume()
	_deaths.clear()
	_last = null
	if trial.fight:
		trial.fight.joined.connect(_on_joined)
		trial.fight.cleared.connect(_on_cleared.bind(trial.fight))


func _on_joined(enemy: Enemy) -> void:
	var kormos := enemy as KormosYeni
	if kormos:
		(kormos.visual as KormosVisualYeni).dying.connect(_on_dying)


func _on_dying(death: KormosYeniDeath) -> void:
	_deaths.append(death)
	death.beat.connect(_on_beat.bind(death))


func _on_beat(name: StringName, death: KormosYeniDeath) -> void:
	if death != _last:
		return
	if name == &"slow_from":
		_slow()
	elif name == &"slow_to":
		_resume()


func _on_cleared(fight: RoomFight) -> void:
	if _deaths.is_empty():                       # bu odada yeni baltalı yoktu
		return
	for death: KormosYeniDeath in _deaths:
		if is_instance_valid(death) and death.time < FRESH:
			_last = death
			return
	_slow_down(fight)


## Vuruş duraksaması bitsin, sonra yavaşlar: son darbe önce hissedilir
func _slow_down(fight: RoomFight) -> void:
	while Engine.time_scale == 0.0:
		await get_tree().process_frame
	if fight != trial.fight:
		return
	_slow()
	await get_tree().create_timer(SLOW_TIME, true, false, true).timeout
	if fight == trial.fight:
		_resume()


func _slow() -> void:
	is_slow = true
	Engine.time_scale = SLOW


func _resume() -> void:
	if is_slow and Engine.time_scale == SLOW:
		Engine.time_scale = 1.0
	is_slow = false
