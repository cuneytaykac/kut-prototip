extends "res://tools/demo_steppe_tough.gd"
## Bozkır denemesi: ağaç ve yay sıçrayışa kendi karşılığını verir. Beş çizim, sağa ve sola; sonra sallanırken yeniden itilen ağaç.

const LOOKS: Array[LeapLook] = [
	preload("res://data/scenery/leap_tree.tres"), preload("res://data/scenery/leap_tree_b.tres"), preload("res://data/scenery/leap_tree_c.tres"),
	preload("res://data/scenery/leap_bow.tres"), preload("res://data/scenery/leap_bow_b.tres"),
]


func _run_all() -> void:
	for look: LeapLook in LOOKS:
		for side: float in [1.0, -1.0]:
			await _leap(look, side)


func _leap(look: LeapLook, side: float) -> void:
	_title.text = look.resource_name
	_world.load_room(0)
	_world.fight.set_physics_process(false)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	var stone := get_tree().get_nodes_in_group(LeapStone.GROUP).filter(func(one: Node) -> bool: return not one.is_queued_for_deletion())[0] as LeapStone
	stone.look = look
	stone.body.dress(look)
	_player.place_at(stone.global_position + Vector2(-6.0 * side, 0.0))
	_player.facing = side
	await _wait(35)
	print("AN %s %+d %.2f yer %s" % [look.resource_name, side, _seconds(), stone.get_global_transform_with_canvas().origin])
	Input.action_press(&"dash")
	await _wait(2)
	Input.action_release(&"dash")
	await _wait(75)
