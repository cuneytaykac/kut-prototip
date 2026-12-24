extends "res://tools/demo_parry.gd"
## Körmös'ün parry tepkisi, test odası, yazısız: önce beklemeli, sonra tam kombolu. `-- eski`: 24 Aralık öncesinin tepkisi de çekilir. Çalıştırma koşulu demo_gameplay.gd ile aynı.

var _room: Node


func _play() -> void:
	_room = (load(ROOM) as PackedScene).instantiate()
	for node: Node in _room.get_children():
		if node is Enemy or node is TrainingDummy or node.name == &"StepLow":
			_room.remove_child(node)
			node.free()
	for layer: Node in _room.find_children("*", "CanvasLayer", true, false):
		(layer as CanvasLayer).visible = false      # kayıtta yazı olmasın
	player = _room.get_node("Player") as Player
	player.position.x = CENTER
	add_child(_room)
	Events.player_health_changed.connect(_on_health_changed)
	for take in 4 if "eski" in OS.get_cmdline_user_args() else 2:
		player.place_at(Vector2(CENTER, player.global_position.y))
		player.facing = 1.0
		player.camera.reset_smoothing()
		var kormos := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
		kormos.position = Vector2(player.global_position.x + 36.0, player.global_position.y)
		if take >= 2:
			kormos.parry_stagger = 0.0
			(kormos.get_node(^"Visual") as KormosVisual).parry_reel = false
		_room.add_child(kormos)
		kormos.state_changed.connect(func(s: Kormos.State) -> void: _stage("    %s can %d kare %d" % [Kormos.State.keys()[s], kormos.hp, _elapsed]))
		await _parry_at(kormos, READ)
		_stage("eski" if take >= 2 else "yeni")
		await _wait(0.15)
		for i in 3 * (take % 2):
			await _strike()
		await _until(func() -> bool: return kormos.state != Kormos.State.STAGGER)
		await _wait(0.03)
		_room.remove_child(kormos)
		kormos.queue_free()
	_release_all()
	await _wait(0.03)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()
