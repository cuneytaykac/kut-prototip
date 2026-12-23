extends "res://tools/demo_gameplay.gd"
## Ana oyunda kombo zinciri ve yürürken ağır vuruş çekimi: 2. oda. İki vuruş, baltanın içinden dash, dönüp 3. vuruş; sonra gölgeye koşarken basılı tutma.
## Çalıştırma koşulu demo_gameplay.gd ile aynı.

const HEAVY_FROM := 92.0                     ## Gölgeye bu kadar kala basılı tutmaya başlar


func _play() -> void:
	Meta.run_count = 0
	Meta.carried_sparks = 0
	Meta.flags = {"intro_seen": true}
	game = (load(GAME) as PackedScene).instantiate() as GameWorld
	game.start_level = 1
	add_child(game)
	player = game.player
	Events.player_health_changed.connect(_on_health_changed)
	player.combat.hit_landed.connect(func(_s: AttackStep) -> void: _stage("  isabet: %s" % ("agir" if player.combat.move == PlayerCombat.Move.HEAVY else "%d. vurus" % (player.combat._index + 1))))
	var kormos := _enemy(Kormos) as Kormos
	var shade := _enemy(CorruptionShade)
	player.place_at(Vector2(236, 238))
	await _wait(0.8)
	_stage("KARE zincir %d" % _elapsed)
	_press(&"move_right")
	await _until(func() -> bool: return kormos.global_position.x - player.global_position.x < 32.0)
	_release(&"move_right")
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE)
	await _strike()
	await _strike()
	_press(&"move_right")
	_press(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH)
	_stage("KARE dash %d" % _elapsed)
	await _frames(4)
	_release(&"dash")
	_release(&"move_right")
	_press(&"move_left")
	await _frames(2)
	await _tap(&"attack")
	await _until(func() -> bool: return player.state == Player.State.ATTACK)
	_release_all()
	await _until(func() -> bool: return player.combat.in_recovery())
	while is_instance_valid(kormos) and not kormos.dead:
		await _strike()
	await _wait(0.5)
	_stage("KARE kosarak agir %d" % _elapsed)
	_press(&"move_right")
	await _until(func() -> bool: return shade.global_position.x - player.global_position.x < HEAVY_FROM)
	_stage("KARE basti %d" % _elapsed)
	_press(&"attack")
	await _until(func() -> bool: return player.combat.move == PlayerCombat.Move.HEAVY and player.combat.in_recovery())
	_release_all()
	while is_instance_valid(shade) and not shade.dead:
		await _strike()
	await _wait(1.0)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()


func _enemy(type: Script) -> Enemy:
	for enemy: Enemy in game._room_enemies:
		if is_instance_of(enemy, type):
			return enemy
	return null
