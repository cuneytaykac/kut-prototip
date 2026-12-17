class_name DetourController
extends Node
## Parça 4.8 — Sapma Odası akışı
## Adında "Detour" geçen oda ana sıranın dışındadır. Kapıdan girilir (koşu başına bir kez), içeride saniyede
## Kara İz birikir; bütün düşmanlar yenilince Sunak Kut Özü ve Totem seçimi verir, sonra ana yola dönülür.

signal enter_requested(level_index: int)
signal return_requested(level_index: int, position: Vector2)

@export var corruption_per_sec: int = 4   ## Sapma Odası'nda saniyede biriken Kara İz
@export var kut_essence_reward: int = 2   ## Sunak ödülü

var player: Player
var detour_index: int = -1
var in_detour: bool = false
var done: bool = false          ## Bu koşuda girildi mi (kapı mühürlenir)
var _return_level: int = -1
var _return_pos: Vector2 = Vector2.ZERO
var _tick: float = 0.0
var _remaining: int = 0
var _altar: DetourAltar = null


func _ready() -> void:
	Events.enemy_killed.connect(_on_enemy_killed)


## Odaları ayırır; ana yol sırasını döndürür
func split_levels(loader: LdtkLevelLoader) -> Array[int]:
	var main_order: Array[int] = []
	for i in loader.level_count():
		if "Detour" in loader.level_id(i):
			detour_index = i
		else:
			main_order.append(i)
	return main_order


func reset_run() -> void:
	done = false


func on_level_loading(index: int) -> void:
	in_detour = index == detour_index and detour_index >= 0
	_tick = 0.0
	_remaining = 0
	_altar = null


func on_level_built() -> void:
	if _altar:
		_altar.set_remaining(_remaining)


func register_door(door: DetourDoor, level_index: int) -> void:
	door.set_sealed(done or detour_index < 0)
	door.entered.connect(func(d: DetourDoor) -> void:
		_return_level = level_index
		_return_pos = d.position
		enter_requested.emit(detour_index))


func register_altar(altar: DetourAltar) -> void:
	_altar = altar
	altar.used.connect(_on_altar_used)
	altar.returned.connect(_on_altar_returned)


func register_enemy() -> void:
	if in_detour:
		_remaining += 1


func _on_enemy_killed(_iid: String) -> void:
	if in_detour:
		_remaining = maxi(_remaining - 1, 0)
		if _altar:
			_altar.set_remaining(_remaining)


func _on_altar_used() -> void:
	Meta.add_kut_essence(kut_essence_reward)
	print("Sapma ödülü: +%d Kut Özü (toplam %d)" % [kut_essence_reward, Meta.kut_essence])
	Events.totem_choice_requested.emit.call_deferred("Sapma ödülü · +%d Kut Özü · Bir Totem seç" % kut_essence_reward)


func _on_altar_returned() -> void:
	done = true
	return_requested.emit(_return_level, _return_pos)


func _process(delta: float) -> void:
	# Kara Sis yoğun: Kara İz sürekli birikir
	if in_detour and player and not get_tree().paused:
		_tick += delta
		if _tick >= 1.0:
			_tick -= 1.0
			player.add_corruption(corruption_per_sec, &"mist")
