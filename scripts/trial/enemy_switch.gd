class_name EnemySwitch
extends Label
## Yalnız test odası: F3 odadaki düşmanları değiştirir, oyuncuyu onların karşısına koyar; köşede hangisi olduğu yazar.
## F7 zincir dövüşünü kurar; yeniden basınca baştan kurar.
## Odanın kendi düşmanlarından biri eksikse (denetim ve çekim betikleri çıkarır) hiç karışmaz.

@export var player: Player
@export var room_enemies: Array[NodePath]
@export var sets: Array[EnemySet]
@export var fight: EnemySet                  ## F7

var index: int = -1
var _room_set: Array[Dictionary] = []        ## Odanın kendi düşmanları: sahne, yer, ad
var _living: Array[Node] = []

@onready var _room: Node = owner


func _ready() -> void:
	visible = room_enemies.all(func(path: NodePath) -> bool: return has_node(path))
	set_process_unhandled_key_input(visible)
	if not visible:
		return
	for path: NodePath in room_enemies:
		var enemy := get_node(path) as Enemy
		_room_set.append({"scene": load(enemy.scene_file_path), "spot": enemy.position, "name": enemy.name})
		_living.append(enemy)
	choose.call_deferred(0)                  # oda kurulurken düğüm eklenip çıkarılamaz


func choose(new_index: int) -> void:
	index = new_index
	_build(sets[index])


func _build(wanted: EnemySet) -> void:
	text = "Düşman: %s  [F3]     Zincir dövüşü  [F7]" % wanted.title
	for enemy: Variant in _living:           # ölen geri gelmiyorsa listede silinmiş durur
		if is_instance_valid(enemy):
			_room.remove_child(enemy)
			enemy.queue_free()
	_living.clear()
	if wanted.scenes.is_empty():
		for entry: Dictionary in _room_set:
			_add(entry["scene"], entry["spot"], true, entry["name"])
	for i in wanted.scenes.size():
		_add(wanted.scenes[i], wanted.spots[i], wanted.respawns)
	player.place_at(wanted.player_spot)
	player.on_room_entered()
	player.health.fill()


func _add(scene: PackedScene, spot: Vector2, respawns: bool, enemy_name: String = "") -> void:
	var enemy := scene.instantiate() as Enemy
	enemy.position = spot
	enemy.respawns = respawns
	if enemy_name:
		enemy.name = enemy_name
	_room.add_child(enemy)
	_room.move_child(enemy, player.get_index())   # çırağın arkasında çizilir
	_living.append(enemy)


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo or player.parry.frozen or player.state == Player.State.DEAD:
		return
	match key.physical_keycode:
		KEY_F3:
			choose((index + 1) % sets.size())
		KEY_F7:
			_build(fight)
