extends "res://tools/demo_damga.gd"
## Kombo zincirinin çekimi (test odası): Kaç ve Bitir, sonra Birinden Ötekine; önce zincir açık, sonra aynı tuşlarla kapalı.
## `-- ates`: dash ve kombo ateşi takılı (ana oyundaki gibi). Çalıştırma koşulu demo_gameplay.gd ile aynı.

const START := 850.0

var _room: Node


func _play() -> void:
	seed(11)
	_room = (load(ROOM) as PackedScene).instantiate()
	for node: Node in _room.get_children():
		if node is Enemy or node is TrainingDummy:
			_room.remove_child(node)
			node.free()
	player = _room.get_node("Player") as Player
	player.position = Vector2(START, FLOOR)
	add_child(_room)
	Events.player_health_changed.connect(_on_health_changed)
	player.combat.hit_landed.connect(func(_step: AttackStep) -> void: _stage("    isabet: %d. vurus" % (player.combat._index + 1)))
	if "ates" in OS.get_cmdline_user_args():
		await _press_key(KEY_F4)
	for on: bool in [true, false]:
		for part: Callable in [_escape_finish, _one_to_other]:
			(_room.get_node("HUDLayer/ChainSwitch") as ChainSwitch).set_on(on)
			await part.call()
			await _clear()
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()


## Tuş sırası ikisinde de aynıdır; vuruşa dash sürerken basılır
func _dash_strike(turn: StringName) -> void:
	_press(&"move_right")
	_press(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH)
	await _frames(4)
	_release(&"dash")
	if turn:
		_release(&"move_right")
		_press(turn)
	await _frames(2)
	await _tap(&"attack")
	await _until(func() -> bool: return player.state == Player.State.ATTACK)
	_release_all()                               # yön, vuruş çıkana kadar basılı


func _escape_finish() -> void:
	var enemy := _place(_room, "res://scenes/kormos.tscn", START + 80.0) as Kormos
	await _until(func() -> bool: return enemy.state == Kormos.State.RAISE)
	_stage("KARE kac %d" % _elapsed)
	await _wait(0.05)
	await _strike()
	await _strike()
	await _dash_strike(&"move_left")
	await _wait(0.9)
	_stage("KARE kac-son %d" % _elapsed)


func _one_to_other() -> void:
	var near := _place(_room, "res://scenes/kormos.tscn", START + 80.0) as Kormos
	var far := _place(_room, "res://scenes/kormos.tscn", START + 135.0)
	far.set_physics_process(false)               # öteki uzakta kalsın: birinci hamleye başlayınca yürür
	await _until(func() -> bool: return near.state == Kormos.State.RAISE)
	far.set_physics_process(true)
	_stage("KARE oteki %d" % _elapsed)
	await _wait(0.05)
	await _strike()
	await _strike()
	await _dash_strike(&"")
	await _wait(0.9)
	_stage("KARE oteki-son %d" % _elapsed)


func _clear() -> void:
	for node: Node in _room.get_children():
		if node is Enemy:
			node.queue_free()
	player.on_room_entered()
	player.place_at(Vector2(START, FLOOR))
	player.facing = 1.0
	player.health.fill()
	await _wait(0.7)
