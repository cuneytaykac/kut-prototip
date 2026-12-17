class_name MenuController
extends Node
## Oyunu durduran menüleri açar ve kapatır:
##   Ocak menüsü (HearthTree, Parça 4.6) · Totem seçimi (TotemChoice, Parça 4.7; Events.totem_choice_requested)
## Satın alınan Ocak düğümünü dünyaya unlock_purchased ile bildirir.

signal unlock_purchased(id: StringName)

@export var tree_data: HearthTreeData


func _ready() -> void:
	Events.totem_choice_requested.connect(open_totem_choice)


func open_hearth_menu() -> void:
	var layer := _overlay(5)
	var tree := HearthTree.new()
	tree.data = tree_data
	layer.add_child(tree)
	tree.purchased.connect(unlock_purchased.emit)
	tree.closed.connect(_close.bind(layer))


func open_totem_choice(title: String) -> void:
	var pool := Loadout.unowned()
	if pool.is_empty():
		return
	pool.shuffle()
	var layer := _overlay(6)
	var ui := TotemChoice.new()
	ui.options.assign(pool.slice(0, mini(3, pool.size())))
	ui.title = title
	layer.add_child(ui)
	ui.picked.connect(func(id: StringName) -> void:
		Loadout.give(id)
		_close(layer))


func _overlay(z: int) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.layer = z
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	get_tree().paused = true
	return layer


func _close(layer: CanvasLayer) -> void:
	layer.queue_free()
	get_tree().set_deferred("paused", false)  # kapatan tuş aynı karede oyunu etkilemesin
