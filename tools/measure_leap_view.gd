extends "res://tools/demo_steppe_tough.gd"
## Sıçrama nesnesi kopuştan sonra ne kadar ekranda kalıyor: tepesi (dalların ortası) ve bütünü. Kendi görünüşüyle, sonra beş çizim tek yerde.
## Godot --headless --fixed-fps 60 --path . res://tools/measure_leap_view.tscn

const LOOKS: Array[LeapLook] = [
	preload("res://data/scenery/leap_tree.tres"), preload("res://data/scenery/leap_tree_b.tres"), preload("res://data/scenery/leap_tree_c.tres"),
	preload("res://data/scenery/leap_bow.tres"), preload("res://data/scenery/leap_bow_b.tres"),
]
const ROOMS := 3


func _run_all() -> void:
	for room in ROOMS:
		_world.load_room(room)
		await _wait(5)
		for i in _stones().size():
			for side: float in [1.0, -1.0]:
				await _measure(room, i, side, null)
	for look: LeapLook in LOOKS:
		for side: float in [1.0, -1.0]:
			await _measure(0, 0, side, look)


func _stones() -> Array:
	return get_tree().get_nodes_in_group(LeapStone.GROUP).filter(func(one: Node) -> bool: return not one.is_queued_for_deletion())


func _measure(room: int, index: int, side: float, look: LeapLook) -> void:
	_world.load_room(room)
	_world.fight.set_physics_process(false)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	var stone := _stones()[index] as LeapStone
	if look:
		stone.look = look
		stone.body.dress(look)
	_player.health.fill()
	_player.place_at(stone.global_position + Vector2(-6.0 * side, 0.0))
	_player.facing = side
	await _wait(60)
	Input.action_press(&"dash")
	await _wait(2)
	Input.action_release(&"dash")
	var picture := stone.look.frames[0]
	var used := picture.get_image().get_used_rect()
	var left := (used.position.x - stone.look.foot.x) / stone.look.pixels_per_unit
	var right := (used.end.x - stone.look.foot.x) / stone.look.pixels_per_unit
	var crown_gone := INF
	var all_gone := INF
	Input.action_press(&"move_right" if side > 0.0 else &"move_left")      # oyuncu tuşu bırakmaz, koşup gider
	var name_of := stone.look.resource_name
	var side_at := {}
	for tick in 180:
		if not is_instance_valid(stone):         # oda bitti, sonrakine geçti
			break
		var at := stone.get_global_transform_with_canvas()
		var from := (at * Vector2(left, -40.0)).x
		var to := (at * Vector2(right, -40.0)).x
		var middle := (from + to) / 2.0
		if tick in [15, 30, 60]:
			side_at[tick] = roundi(middle)
		if crown_gone == INF and (middle < 0.0 or middle > 480.0):
			crown_gone = tick / 60.0
		if all_gone == INF and (to < 0.0 or from > 480.0):
			all_gone = tick / 60.0
			break
		await _wait(1)
	Input.action_release(&"move_right")
	Input.action_release(&"move_left")
	print("GORUS oda %d nesne %d %s | %s | %+d | yarisi cikti %.2f | hepsi cikti %.2f | ortasi 0,25 0,5 1 sn: %s" % [room + 1, index + 1, "yerinde" if look == null else "cizim", name_of, side, crown_gone, all_gone, side_at])
