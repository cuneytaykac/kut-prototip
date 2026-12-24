class_name StepSounds
extends Node
## Çırağın adım sesi: ayak yere değdiği karede (GroundDust.stepped), bastığı yere göre toprak ya da tahta sesi.
## İki ayak aynı havuzdan çalar; son adımların sesi hemen dönmez, uzayan koşuda ses biraz kısılır.
## Oyuncuyu yalnız dinler ve okur. Takım değişir (choose): hangisinin kalacağı karar bekliyor.

signal chosen

@export var player: Player
@export var rules: StepRules

var earth := VariedSound.new()
var wood := VariedSound.new()
var current: int = 0                         ## Çalan takım (rules.sets içindeki sırası)

var _dice := RandomNumberGenerator.new()     ## Kendi zarı: oyunun rastgeleliğini kaydırmaz
var _trod: Dictionary[VariedSound, Array] = {earth: [], wood: []}   ## Son adımların sesleri
var _strides: int = 0                        ## Ara vermeden kaçıncı adım
var _rest: float = 0.0                       ## Son adımdan beri (sn)

@onready var _dust: GroundDust = player.get_node("GroundDust") as GroundDust


func _ready() -> void:
	for sound: VariedSound in [earth, wood]:
		sound.pitch_spread = rules.pitch_spread
		sound.volume_spread = rules.volume_spread
		add_child(sound)
	earth.name = "Earth"
	wood.name = "Wood"
	choose(rules.choice)
	_dust.stepped.connect(_tread)


func _process(delta: float) -> void:
	_rest += delta


func choose(index: int) -> void:
	current = posmod(index, rules.sets.size())
	earth.variants = rules.sets[current].earth
	wood.variants = rules.sets[current].wood
	for sound: VariedSound in _trod:
		sound.stop()
		_trod[sound].clear()
	_strides = 0
	chosen.emit()


func next() -> void:
	choose(current + 1)


func title() -> String:
	return rules.sets[current].title


## Ayak yere değdi (0 ya da 1)
func _tread(foot: int) -> void:
	_strides = _strides + 1 if _rest < rules.rest_time else 1
	_rest = 0.0
	var sound := wood if _dust.is_on_wood() and not wood.variants.is_empty() else earth
	if rules.sets[current].by_foot:
		sound.play_at(foot + 2 * _dice.randi_range(0, 1))
	elif not sound.variants.is_empty():
		sound.play_at(_fresh(sound), rules.step_db + (rules.settle_db if _strides > rules.settle_after else 0.0))


## Son adımlarda çalmamış bir ses
func _fresh(sound: VariedSound) -> int:
	var count := sound.variants.size()
	var recent: Array = _trod[sound]
	var free := range(count).filter(func(i: int) -> bool: return i not in recent)
	var pick: int = free[_dice.randi() % free.size()]
	recent.append(pick)
	while recent.size() > mini(rules.memory, count / 2):
		recent.pop_front()
	return pick
