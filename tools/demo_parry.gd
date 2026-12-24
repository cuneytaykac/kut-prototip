extends "res://tools/demo_short.gd"
## Parry çekimleri; hangisi olduğu komut satırından: -- basari | iska | cift | yuru [normal]; his sert gelir. Çalıştırma koşulu demo_gameplay.gd ile aynı.

const CENTER := 470.0
const READ := 0.5                    ## Hamlenin bu anında basılır: iniş 0,6'da

var _kormoses: Array[Kormos] = []


func _process(_delta: float) -> void:
	_elapsed += 1
	if _elapsed > 20 * FPS:
		print("TAKILDI: süre doldu")
		get_tree().quit(1)


func _play() -> void:
	var take := OS.get_cmdline_user_args()[0]
	var room := (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if (node is Enemy and (node is not Kormos or (node.name == &"Kormos2" and take != "cift"))) or node is TrainingDummy or node.name == &"StepLow":
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	player.position.x = CENTER
	for node: Node in room.get_children():
		if node is Kormos:
			_kormoses.append(node as Kormos)
	_kormoses[0].position.x = CENTER + 80.0
	if take == "cift":
		_kormoses[1].position.x = CENTER - 122.0
	add_child(room)
	if "normal" in OS.get_cmdline_user_args():
		for kormos: Kormos in _kormoses:
			kormos.stats = kormos.stats.duplicate() as KormosStats
			kormos.stats.parry_feel = load("res://data/player_parry.tres") as ParrySettings
	Events.player_health_changed.connect(_on_health_changed)
	player.parry.clashed.connect(func(_at: Vector2, _facing: float, _feel: ParrySettings) -> void: _stage("CARPMA kare %d" % Engine.get_frames_drawn()))
	for kormos: Kormos in _kormoses:
		kormos.respawns = false
		kormos.state_changed.connect(func(s: Kormos.State) -> void: _stage("    %s %s x %d can %d" % [kormos.name, Kormos.State.keys()[s], kormos.position.x, kormos.hp]))
	match take:
		"basari":
			await _parry_at(_kormoses[0], READ)
			await _wait(0.15)
			for i in 3:
				await _strike()
			await _heavy()
		"iska":
			await _parry_at(_kormoses[0], 0.25)
			await _until(func() -> bool: return _hurts > 0)
			await _until(func() -> bool: return player.state == Player.State.MOVE)
		"yuru":
			_press(&"move_left")
			await _wait(0.5)
			for i in 2:
				_stage("yururken parry kare %d" % Engine.get_frames_drawn())
				await _tap(&"parry")
				await _wait(0.6)
			_release(&"move_left")
		"cift":
			await _parry_at(_kormoses[0], READ)
			await _until(func() -> bool: return _kormoses[1].state == Kormos.State.RAISE)
			await _hold(&"move_left", 0.06)
			await _parry_at(_kormoses[1], READ)
			await _wait(0.15)
			for i in 3:
				await _strike()
			await _heavy()
	_release_all()
	await _wait(0.8 if take == "cift" else 1.5)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()
