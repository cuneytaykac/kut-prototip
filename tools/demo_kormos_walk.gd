extends "res://tools/demo_kormos.gd"
## Kısa çekim (~11 sn): yürüyüş, boşa giden vuruş, oyuncuyu yitirince duruş, yeniden yürüyüş ve isabet.

const START := 428.0                             ## 332 ile basamak (576) arası açık zemin

var _frames_shown: Array = []                    ## [film karesi, yürüyüş karesi (-1: duruş), Körmös ekranda x, y]: filmde baş ölçümü için


func _play() -> void:
	var room := (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if (node is Enemy and node.name != &"Kormos") or node is TrainingDummy:
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	player.position.x = START
	var kormos := room.get_node("Kormos") as Kormos
	kormos.position.x = START + 132.0
	add_child(room)
	Events.player_health_changed.connect(_on_health_changed)
	kormos.state_changed.connect(func(s: Kormos.State) -> void: _stage("  kormos " + Kormos.State.keys()[s]))
	RenderingServer.frame_post_draw.connect(_note_frame.bind(kormos))
	await _hold(&"move_right", 0.03)
	_stage("geri cekilme: balta bosa iner")
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE)
	await _run_to(kormos.global_position.x - 56.0)
	await _hold(&"move_right", 0.05)                 # ona döner
	_stage("ikinci hamlenin icinden dash, gorusten cikma")
	await _until(func() -> bool: return kormos.state == Kormos.State.PULL)
	await _until(func() -> bool: return kormos.state == Kormos.State.HOLD)
	await _wait(0.05)
	await _dash_toward(&"move_right")
	await _run_and_jump(540.0, 0.3)                  # basamağa çıkar: 150 birimden uzak
	_release(&"move_right")
	await _run_to(612.0)
	await _hold(&"move_left", 0.05)
	_stage("durus")
	await _until(func() -> bool: return kormos.visual.settle_figure.visible)
	await _wait(1.1)
	_stage("geri gelme, isabet")
	await _run_to(kormos.global_position.x + 105.0)
	await _until(func() -> bool: return player.health.hp < player.health.max_hp)
	await _wait(0.9)
	print("KARELER ", _frames_shown)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()


func _note_frame(kormos: Kormos) -> void:
	var visual := kormos.visual
	_frames_shown.append([Engine.get_frames_drawn(), (visual.walk_figure.get_node("Body") as Sprite2D).frame if visual.walk_figure.visible else -1,
			snappedf(kormos.get_global_transform_with_canvas().origin.x, 0.01), snappedf(kormos.get_global_transform_with_canvas().origin.y, 0.01)])
