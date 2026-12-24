extends "res://tools/demo_paint.gd"
## Koşudan çıkış, oyun hızında: kenardan düşme (koşunun ayrı evrelerinden) ve yürürken ağır vuruş. tools/film_gizli.ps1 ile çekilir.

const TOP := Vector2(705.0, 320.0)           ## 3. odanın çıkıntısı: sola koşunca kenardan düşülür


func _start() -> void:
	seed(4)
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	_title.position = Vector2(110.0, 20.0)
	_title.add_theme_font_size_override(&"font_size", 18)
	_title.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.08))
	_title.add_theme_constant_override(&"outline_size", 6)
	world.get_node(^"HUDLayer").add_child(_title)
	for i in 6:
		await _stand("Koşudan düşme", 2, TOP + Vector2(i * 7.0, 0.0))
		Input.action_press(&"move_left")
		await _until(func() -> bool: return not player.is_on_floor())
		await _until(player.is_on_floor)
		await _wait(8)
		Input.action_release(&"move_left")
		await _wait(20)
	for i in 3:
		await _stand("Yürürken ağır vuruş", 0, Vector2(470.0, 240.0))
		Input.action_press(&"move_right")
		await _wait(20 + i * 6)
		Input.action_press(&"attack")
		await _wait(62)
		Input.action_release(&"attack")
		Input.action_release(&"move_right")
		await _wait(35)
	print("SONUC bitti ", Engine.get_process_frames() / 60.0)
	get_tree().quit()
