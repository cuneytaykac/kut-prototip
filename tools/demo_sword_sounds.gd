extends "res://tools/demo_chain.gd"
## Kılıç seslerinin dinleme kaydı (test odası), yaklaşık 11 sn: boşa kombo, havada vuruş, boşa ağır vuruş, yarıda bırakılan hazırlık,
## yere çakış; sonra Körmös'e karşı kombo, çakış ve ağır vuruş. `-- set_0`: takım. Damga kapalıdır, yalnız kılıç duyulur.
## Çalıştırma koşulu demo_gameplay.gd ile aynı.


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
	var sounds := player.get_node("SwordSounds") as SwordSounds
	var picker := SwordSoundSwitch.new()
	picker.player = player
	add_child(picker)
	picker.choose(OS.get_cmdline_user_args()[0])
	picker.queue_free()
	_show_title(OS.get_cmdline_user_args()[0])
	for kind: StringName in sounds.sounds:
		sounds.sounds[kind]._random.seed = 7     # takımlar aynı çeşit, perde ve gürlükle çalsın: yalnız dosya farkı duyulsun
		sounds.sounds[kind].played.connect(func(variant: int, pitch: float, db: float) -> void:
			print("SES %d %s %.5f %.3f" % [_elapsed, sounds.sounds[kind].variants[variant].resource_name, pitch, db]))
	await _wait(0.4)
	for i in 3:
		await _strike()
	await _rest(0.35)
	await _air_strike()
	await _rest(0.35)
	await _heavy()
	await _rest(0.5)
	await _hold(&"attack", 0.45)                 # hazırlık yarıda kalır
	await _rest(0.4)
	await _slam()
	await _rest(0.5)
	var enemy := _place(_room, "res://scenes/kormos.tscn", player.global_position.x + 30.0) as Kormos
	enemy.max_hp = 99
	enemy.hp = 99
	enemy.set_physics_process(false)             # dinleme kaydı: karşılık vermez
	await _wait(0.4)
	for i in 3:
		await _strike()
	await _rest(0.4)
	await _slam()
	await _rest(0.4)
	await _heavy()
	await _wait(1.0)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()


## Telefonda da okunsun; çalan dosyaların sağlaması da kayda yazılır
func _show_title(title: String) -> void:
	var label := Label.new()
	label.text = "KILIÇ SESİ: %s" % title
	label.position = Vector2(150.0, 24.0)
	label.add_theme_font_size_override(&"font_size", 24)
	_room.get_node("HUDLayer").add_child(label)
	var folder := "res://art_src/audio/setler/" + title
	for file: String in DirAccess.get_files_at(folder):
		print("DOSYA %s %s" % [FileAccess.get_sha256(folder.path_join(file)), file])


func _rest(seconds: float) -> void:
	await _until(func() -> bool: return player.state == Player.State.MOVE and not player.combat.is_attacking() and player.is_on_floor())
	await _wait(seconds)


func _air_strike() -> void:
	_press(&"jump")
	await _wait(0.2)
	await _tap(&"attack")
	_release(&"jump")


func _slam() -> void:
	_press(&"jump")
	await _wait(0.25)
	_press(&"move_down")
	await _tap(&"attack")
	_release(&"jump")
	await _until(func() -> bool: return player.state == Player.State.ATTACK)
	_release(&"move_down")
