extends "res://tools/demo_damga.gd"
## Kılıçtaki ateşin çekimi (test odası, üç ateş Damgası da takılı): boşa kombo, Körmös'ü karşılayıp kombo,
## domuzu karşılayıp ağır vuruş, sonra dash + kombo + ağır vuruş art arda. Çalıştırma koşulu demo_gameplay.gd ile aynı.

func _fight() -> void:
	var room := (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if node is Enemy or node is TrainingDummy:
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	player.position = Vector2(800.0, FLOOR)
	add_child(room)
	await _press_key(KEY_F4)
	_stage("yuruyus")
	await _hold(&"move_right", 0.42)
	_stage("KARE bos %d" % _elapsed)
	for i in 3:
		await _strike()
	_kormos = _place(room, "res://scenes/kormos.tscn", player.global_position.x + 95.0) as Kormos
	await _until(func() -> bool: return _kormos.state == Kormos.State.RAISE)
	await _parry_at(_kormos, 0.52)
	await _wait(0.12)
	_stage("KARE kormos %d" % _elapsed)
	for i in 4:
		await _strike()
	await _wait(0.35)
	_boar = _place(room, "res://scenes/boar.tscn", player.global_position.x + 140.0) as Boar
	await _until(func() -> bool: return _boar.state == Boar.State.RUN and _boar.global_position.x - player.global_position.x <= 62.0)
	await _tap(&"parry")
	await _wait(0.25)
	_stage("KARE domuz %d" % _elapsed)
	await _heavy()
	await _wait(0.75)
	var last := _place(room, "res://scenes/kormos.tscn", player.global_position.x + 56.0) as Kormos
	await _until(func() -> bool: return last.state == Kormos.State.RAISE)
	await _wait(0.28)
	_stage("KARE hepsi %d" % _elapsed)
	await _dash_toward(&"move_right")
	await _hold(&"move_left", 0.03)
	for i in 3:
		await _strike()
	await _heavy()
	await _wait(1.3)
	_kormos = last if is_instance_valid(last) else null
