extends "res://tools/demo_kormos.gd"
## Kısa çekim (~11 sn): boşta duran iki Körmös, sonra biri üçlü komboyla sersemler.

const FAR := 168.0                               ## Görüşün (150) dışı


func _play() -> void:
	var room := (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if (node is Enemy and node is not Kormos) or node is TrainingDummy:
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	player.position.x = 344.0
	var kormos := room.get_node("Kormos") as Kormos
	var second := room.get_node("Kormos2") as Kormos
	kormos.position.x = player.position.x + FAR
	second.position.x = kormos.position.x + 50.0
	add_child(room)
	Events.player_health_changed.connect(_on_health_changed)
	kormos.state_changed.connect(func(s: Kormos.State) -> void: _stage("  kormos " + Kormos.State.keys()[s]))
	await _hold(&"move_right", 0.02)
	_stage("ikisi bosta")
	await _wait(4.6)
	second.queue_free()
	_stage("icinden dash, arkadan uclu kombo")
	await _run_to(kormos.global_position.x - 90.0)
	await _until(func() -> bool: return kormos.state == Kormos.State.HOLD)
	await _wait(0.05)
	await _dash_toward(&"move_right")
	await _hold(&"move_left", 0.06)
	await _close_in(kormos)
	for i in 3:
		await _strike()
	_stage("sersemledi mi: %s" % (kormos.state == Kormos.State.STAGGER))
	print("FILM ", Engine.get_frames_drawn())
	await _wait(1.2)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()
