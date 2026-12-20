extends "res://tools/demo_gameplay.gd"
## Ana oyunda parry çekimi: 2. oda, yürüyüş, Körmös, parry, vuruş ve ağır vuruş, ölüm. Çalıştırma koşulu demo_gameplay.gd ile aynı.


func _play() -> void:
	Meta.run_count = 0
	Meta.carried_sparks = 0
	Meta.flags = {"intro_seen": true}
	game = (load(GAME) as PackedScene).instantiate() as GameWorld
	game.start_level = 1
	add_child(game)
	player = game.player
	Events.player_health_changed.connect(_on_health_changed)
	player.parry.clashed.connect(func(_at: Vector2, _facing: float, _feel: ParrySettings) -> void: _stage("CARPMA kare %d" % Engine.get_frames_drawn()))
	await _wait(1.0)
	var killed := await _fight_kormos()
	await _run_to(player.global_position.x + 40.0)
	await _wait(1.0)
	print("SONUC: %.1f sn, kormos %s, alinan darbe %d, kivilcim %d" % [_elapsed / float(FPS), "oldu" if killed else "YASIYOR", _hurts, player.spark_count()])
	get_tree().quit()
