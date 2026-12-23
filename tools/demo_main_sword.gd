extends "res://tools/demo_gameplay.gd"
## Ana oyunda yanan kılıcın çekimi: Körmös'e kombo ve ağır vuruş, resimsiz gölgeye kombo, boss'un açığında kombo.
## Çalıştırma koşulu demo_gameplay.gd ile aynı.


func _play() -> void:
	Meta.run_count = 0
	Meta.carried_sparks = 0
	Meta.flags = {"intro_seen": true}
	game = (load(GAME) as PackedScene).instantiate() as GameWorld
	game.start_level = 1
	add_child(game)
	player = game.player
	Events.player_health_changed.connect(_on_health_changed)
	await _wait(0.6)
	await _run_and_jump(134.0, 0.12)
	await _run_to(FIGHT_X)
	var kormos := _first(Kormos) as Kormos
	kormos.hp = 7                                    # çekimde parry'den (1) ve komboya (4 + yanma 1) sonra ayakta kalsın
	await _parry_at(kormos, 0.5)
	await _combo("kormos")
	await _wait(0.5)
	if is_instance_valid(kormos) and not kormos.dead:
		kormos.hp = 4
		await _step_to(kormos)
	_mark("agir")
	await _heavy()
	_release_all()
	await _wait(1.0)
	var shade := _first(CorruptionShade) as CorruptionShade
	shade.hp = 5
	await _step_to(shade)
	await _combo("golge")
	await _wait(0.8)
	game.load_level(game.main_order[-1])
	await _wait(0.3)
	var boss := game._room_boss
	player.place_at(boss.global_position + Vector2(-150.0, 0.0))
	boss._enter(ForestSpirit.State.SLAM_WINDOW)
	boss._timer = 3.0
	await _step_to(boss)
	await _combo("boss")
	await _wait(0.8)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()


func _step_to(target: Node2D) -> void:
	player.place_at(target.global_position + Vector2(-30.0 if not target is ForestSpirit else -44.0, 0.0))
	player.facing = 1.0
	await _wait(0.1)


func _combo(label: String) -> void:
	for i in 3:
		_mark("%s %d" % [label, i + 1])
		await _strike()


func _mark(label: String) -> void:
	_stage("KARE %s %d" % [label, _elapsed])
