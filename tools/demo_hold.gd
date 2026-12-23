extends "res://tools/demo_chain.gd"
## Ağır vuruşun hazırlığının çekimi (test odası): dururken, yürürken ve yürüyüp durunca basılı tutma; önce yeni kural, sonra aynı tuşlarla bugünkü.


func _play() -> void:
	_room = (load(ROOM) as PackedScene).instantiate()
	for node: Node in _room.get_children():
		if node is Enemy or node is TrainingDummy:
			_room.remove_child(node)
			node.free()
	player = _room.get_node("Player") as Player
	player.position = Vector2(START, FLOOR)
	add_child(_room)
	await _wait(0.7)
	for new: bool in [true, false]:
		(_room.get_node("HUDLayer/HoldSwitch") as HoldSwitch).set_on(new)
		for part: String in ["dururken", "yururken", "yuruyup durunca"]:
			var walking := part != "dururken"
			var enemy := _place(_room, "res://scenes/kormos.tscn", START + (82.0 if walking else 25.0))
			enemy.set_physics_process(false)     # yerinde dursun
			await _wait(0.2)
			if walking:
				_press(&"move_right")
				await _wait(0.08)
			_stage("KARE %s %s %d" % ["yeni" if new else "bugunku", part, _elapsed])
			_press(&"attack")
			if part == "yuruyup durunca":
				await _wait(0.42)            # vuruş 0,27 sn: hazırlığın ortasında yönü bırakır
				_release(&"move_right")
				await _wait(0.58)
			else:
				await _wait(1.0)
			_release_all()
			await _wait(0.3)
			await _clear()
	get_tree().quit()
