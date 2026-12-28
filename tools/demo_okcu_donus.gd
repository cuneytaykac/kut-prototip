extends "res://tools/check_archer_aim.gd"
## Yeni Okçu'nun germede dönüşünün kısa filmi (tools/film_gizli.ps1, ayrı kullanıcı klasörü): düz odada tek okçu; oyuncu
## yalnız tuşlarla içinden dash atar. İlk ikisi ok kilitlenmeden (döner), üçüncüsü kilitten sonra (dönmez).
## Üstteki yazı filmin yazısıdır, oyunun değil.

const PASSES: Array = [                                   ## [germenin kaçıncı saniyesinde dash, üstteki yazı]
	[0.15, "Ok kilitlenmeden arkasina gecince: yayi gerili doner"],
	[0.40, "Kilide az kala arkasina gecince: yine doner, ok biraz gecikir"],
	[0.62, "Kilitten sonra icinden dash: donmez"],
]

var _label: Label


func _run() -> void:
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	var hud := world.get_node_or_null(^"HUDLayer/TrialSwitch") as CanvasItem
	if hud:
		hud.visible = false
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	_label = Label.new()
	_label.position = Vector2(0.0, 40.0)
	_label.size = Vector2(get_viewport().get_visible_rect().size.x, 20.0)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override(&"font_size", 11)
	_label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_label.add_theme_constant_override(&"outline_size", 4)
	layer.add_child(_label)
	await _flat_room()
	var archer := await _scene_at(0.0, 64.0)
	var tick := [0]
	get_tree().physics_frame.connect(func() -> void: tick[0] += 1)
	archer.loosed.connect(func(arrow: Arrow) -> void: print("OLAY %.2f ok atildi, yon %s" % [tick[0] / 60.0, arrow.way]))
	for i in PASSES.size():
		_label.text = PASSES[i][1]
		player.health.fill()
		await _until(func() -> bool: return archer.state == KormosArcher.State.DRAW, 240)
		var side := signf(archer.global_position.x - player.global_position.x)
		await _until(func() -> bool: return archer._data.draw_time - archer._timer >= float(PASSES[i][0]) - 0.001, 60)
		var toward := &"move_right" if side > 0.0 else &"move_left"
		Input.action_press(toward)
		Input.action_press(&"dash")
		print("OLAY %.2f dash (germenin %.2f sn'si)" % [tick[0] / 60.0, PASSES[i][0]])
		var facing := archer.facing
		await _frames(9)
		Input.action_release(&"dash")
		await _frames(6)
		Input.action_release(toward)
		await _face_archer(archer)
		print("OLAY %.2f okcu %s (oyuncu %+.0f)" % [tick[0] / 60.0, "dondu" if archer.facing != facing else "donmedi", player.global_position.x - archer.global_position.x])
		await _answer(archer)
		await _frames(20)
	await _frames(20)
	_release_keys()
	get_tree().quit()


## Oyuncu okçuya döner (yerinde, bir kare basıp bırakır)
func _face_archer(archer: KormosArcher) -> void:
	var side := signf(archer.global_position.x - player.global_position.x)
	if player.facing == side:
		return
	var toward := &"move_right" if side > 0.0 else &"move_left"
	Input.action_press(toward)
	await _frames(2)
	Input.action_release(toward)


## Ok kendisine geliyorsa parry'ler; gitmiyorsa bekler
func _answer(archer: KormosArcher) -> void:
	for i in 90:
		var side := signf(archer.global_position.x - player.global_position.x)
		if archer.hit_in() <= 0.08 and signf(archer.facing) == -side:
			await _face_archer(archer)
			Input.action_press(&"parry")
			await _frames(4)
			Input.action_release(&"parry")
			return
		await _frames(1)
