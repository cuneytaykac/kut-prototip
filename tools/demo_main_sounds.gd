extends "res://tools/demo_main_boar.gd"
## Ana oyunun sesli kaydı, yaklaşık 13 sn, 2. oda: Körmös'e parry ve ağır vuruş; koşup domuza parry, havadan çakış, kombo.
## Film: tools/film_gizli.ps1. Çalıştırma koşulu demo_gameplay.gd ile aynı. `tohum=<sayı>`: insan gecikmeleri değişir.


func _film() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("tohum="):
			seed(int(arg.trim_prefix("tohum=")))
	_from = -INF
	_range = 170.0
	player.place_at(Vector2(200.0, 238.0))
	player.camera.reset_smoothing()
	var shade := _first(CorruptionShade)             # yolda kesilmiş sayılır
	shade.take_hit(HitData.create(99, 1.0, 0.0, shade.global_position.x))
	for node: Node in game.find_children("*", "", true, false):
		if node is RoomBanner:
			node.set("visible", false)           # kayıtta yazı olmasın
	_log_sounds()
	player.parry.clashed.connect(func(_at: Vector2, _facing: float, _feel: ParrySettings) -> void: _stage("CARPMA"))
	_lead = LEADS["parry"]
	await _wait(0.8)
	var kormos := _first(Kormos) as Kormos
	kormos.state_changed.connect(func(s: Kormos.State) -> void: _stage("    Kormos %s x %d can %d" % [Kormos.State.keys()[s], kormos.position.x, kormos.hp]))
	await _walk_until(&"move_right", func() -> bool: return kormos.global_position.x - player.global_position.x < 62.0)
	await _parry_next()
	await _wait(randf_range(0.05, 0.12))
	await _face(kormos)
	await _heavy_strike()
	while _alive_near():
		await _strike()
	await _wait(0.25)
	_press(&"move_right")
	while _near().is_empty():
		await _frames(1)
		if player.is_on_wall() and player.is_on_floor():
			_press(&"jump")
			await _wait(0.3)
			_release(&"jump")
	var boar := _near()[0] as Boar
	boar.state_changed.connect(func(s: Boar.State) -> void: _stage("    domuz %s x %d can %d" % [Boar.State.keys()[s], boar.position.x, boar.hp]))
	_range = 400.0
	await _until(func() -> bool: return boar.state != Boar.State.IDLE and player.is_on_floor())
	await _parry_next()
	await _wait(randf_range(0.05, 0.12))
	await _face(boar)
	await _slam_on(boar)
	while is_instance_valid(boar) and not boar.dead:
		await _step("parry")
	_release_all()
	await _wait(1.6)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])


func _alive_near() -> bool:
	return not _near().is_empty()


func _threat() -> Enemy:
	var worst: Enemy = null
	for enemy: Enemy in _near():
		if worst == null or _due(enemy) < _due(worst):
			worst = enemy
	return worst


func _slam_on(enemy: Enemy) -> void:
	_press(_toward(enemy))
	_press(&"jump")
	await _until(func() -> bool: return absf(enemy.global_position.x - player.global_position.x) < 14.0 or player.velocity.y > 40.0)
	_release_all()
	_press(&"move_down")
	await _tap(&"attack")
	await _until(func() -> bool: return player.state != Player.State.PLUNGE)
	_release_all()
	await _until(func() -> bool: return player.state == Player.State.MOVE)


## Sıradaki vuruşu bekleyip karşılar
func _parry_next() -> void:
	_release_all()
	while _due(_threat()) > _lead:
		await _face(_threat())
		await _frames(1)
	await _answer("parry", _threat())


func _heavy_strike() -> void:
	_press(&"attack")
	await _until(func() -> bool: return (player.combat.move == PlayerCombat.Move.HEAVY and player.combat.in_recovery()) or player.state == Player.State.HURT)
	_release_all()
	await _until(func() -> bool: return player.state == Player.State.MOVE)


func _log_sounds() -> void:
	var sounds := player.get_node("SwordSounds") as SwordSounds
	for kind: StringName in sounds.sounds:
		sounds.sounds[kind].played.connect(func(_variant: int, _pitch: float, db: float) -> void: print("SES %.2f %s %.1f dB" % [_elapsed / float(FPS), kind, db]))
