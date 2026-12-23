extends "res://tools/demo_chain.gd"
## Totem çekimi (test odası). `-- yel`: iki Körmös'ün arasında dash, vur, dash, vur. `-- ors`: baltası saplanan, sonra karşılanan Körmös.
## `-- ors domuz`: karşılanan, demiri kırılan domuz. `ates` eklenirse kombo ateşi de takılı. Çalıştırma koşulu demo_gameplay.gd ile aynı.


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
	player.combat.hit_landed.connect(func(_step: AttackStep) -> void: _stage("KARE isabet %d, hasar %d" % [_elapsed, player.combat.last_hit.damage]))
	player.dash.started.connect(func() -> void: _stage("KARE dash %d" % _elapsed))
	var args := OS.get_cmdline_user_args()
	if "ates" in args:
		await _press_key(KEY_F4)
		await _press_key(KEY_F5)
		await _press_key(KEY_F5)
	await _press_key(KEY_F1)
	if "ors" in args:
		await _press_key(KEY_F1)
		if "domuz" in args:
			await _anvil_boar()
		else:
			await _anvil()
	else:
		await _wind()
	await _wait(1.0)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()


func _alive() -> Array[Node]:
	return _room.get_children().filter(func(node: Node) -> bool: return node is Enemy and not (node as Enemy).dead)


func _wind() -> void:
	_place(_room, "res://scenes/kormos.tscn", START + 95.0)
	_place(_room, "res://scenes/kormos.tscn", START + 150.0)
	await _until(func() -> bool: return _alive().any(func(e: Kormos) -> bool: return e.state == Kormos.State.RAISE))
	_stage("KARE basla %d" % _elapsed)
	for i in 14:
		if _alive().is_empty():
			break
		var near := _alive()[0] as Enemy
		for enemy: Enemy in _alive():
			if absf(enemy.global_position.x - player.global_position.x) < absf(near.global_position.x - player.global_position.x):
				near = enemy
		await _until(func() -> bool: return player.dash.is_full())
		var side: StringName = &"move_right" if near.global_position.x > player.global_position.x else &"move_left"
		_release_all()
		_press(side)
		await _tap(&"dash")
		await _until(func() -> bool: return player.state == Player.State.DASH or _alive().is_empty())
		await _frames(4)
		_release_all()
		if is_instance_valid(near) and signf(near.global_position.x - player.global_position.x) != player.facing:
			_press(&"move_left" if near.global_position.x < player.global_position.x else &"move_right")
		await _frames(2)
		await _tap(&"attack")
		await _until(func() -> bool: return player.state != Player.State.DASH)
		await _frames(2)
		_release_all()
		await _until(func() -> bool: return player.combat.in_recovery() or not player.combat.is_attacking())
	_release_all()


func _anvil_boar() -> void:
	var enemy := _place(_room, "res://scenes/boar.tscn", START + 140.0) as Boar
	await _until(func() -> bool: return enemy.state == Boar.State.RUN and enemy.global_position.x - player.global_position.x <= 62.0)
	await _tap(&"parry")
	await _until(func() -> bool: return player.parry.frozen)
	_stage("KARE parry %d" % _elapsed)
	await _until(func() -> bool: return not player.parry.frozen)
	await _wait(0.25)
	await _strike()
	await _strike()
	await _strike()


func _anvil() -> void:
	var enemy := _place(_room, "res://scenes/kormos.tscn", START + 80.0) as Kormos
	enemy.max_hp = 12
	enemy.hp = 12
	await _until(func() -> bool: return enemy.state == Kormos.State.RAISE)
	await _wait(0.3)
	_press(&"move_left")                     # erişiminden çıkar, balta boşa iner
	await _wait(0.2)
	_release_all()
	await _until(func() -> bool: return enemy.state == Kormos.State.STUCK)
	_stage("KARE saplandi %d" % _elapsed)
	_press(&"move_right")
	await _until(func() -> bool: return absf(enemy.global_position.x - player.global_position.x) < 27.0)
	_release_all()
	await _strike()
	await _strike()
	await _until(func() -> bool: return not enemy.is_open())
	_stage("KARE sondu %d" % _elapsed)
	await _until(func() -> bool: return enemy.state == Kormos.State.HOLD and enemy._timer < 0.06)
	await _tap(&"parry")
	await _until(func() -> bool: return player.parry.frozen)
	_stage("KARE parry %d" % _elapsed)
	await _until(func() -> bool: return not player.parry.frozen)
	await _strike()
	await _strike()
	await _strike()
	await _strike()
