extends "res://tools/demo_wall_hold.gd"
## Çırağın hareketleri tek çekimde, oyun hızında: üç vuruş, ağır vuruş, zıplama ve havada vuruş, dash, kenara tırmanış, duvara tutunma.
## Boya ya da kare değişince eski ve yeni kopyada aynı tuşlarla çekilip yan yana konur. Oyuncunun yeri ve karesi kütüğe yazılır.
## tools/film_gizli.ps1 ile çekilir.

const FLAT := Vector2(500.0, 240.0)
const EDGE := Vector2(420.0, 278.0)          ## Havada, basamağın köşesinin yanı

var _title := Label.new()


func _process(_delta: float) -> void:
	if player and is_instance_valid(player):
		var at := player.get_global_transform_with_canvas().origin
		print("P %d %.1f %.1f %s %d" % [Engine.get_process_frames(), at.x, at.y, player.visual.clip.clip_name, player.visual.frame])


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
	await _stand("Üç vuruş", 0, FLAT)
	for i in 3:
		await _tap(&"attack")
		await _wait(15)
	await _wait(35)
	_title.text = "Ağır vuruş"
	Input.action_press(&"attack")
	await _wait(75)
	Input.action_release(&"attack")
	await _wait(25)
	_title.text = "Zıplama, havada vuruş"
	Input.action_press(&"jump")
	await _wait(20)
	Input.action_release(&"jump")
	await _until(player.is_on_floor)
	await _wait(25)
	Input.action_press(&"jump")
	await _wait(12)
	Input.action_release(&"jump")
	await _tap(&"attack")
	await _until(player.is_on_floor)
	await _wait(25)
	_title.text = "Koşu, dash"
	Input.action_press(&"move_right")
	await _wait(25)
	await _tap(&"dash")
	await _wait(35)
	Input.action_release(&"move_right")
	await _wait(25)
	await _stand("Kenara tırmanış", 2, EDGE)
	Input.action_press(&"move_right")
	Input.action_press(&"jump")
	await _wait(4)
	Input.action_release(&"jump")
	await _until(func() -> bool: return player.state == Player.State.CLIMB)
	Input.action_release(&"move_right")
	await _wait(60)
	await _stand("Duvara tutunma", 2, LEDGE)
	await _hold_wall()
	await _wait(45)
	await _jump()
	await _until(player.is_on_floor)
	await _wait(30)
	print("SONUC bitti ", Engine.get_process_frames() / 60.0)
	get_tree().quit()


## Düşmansız odada durur
func _stand(title: String, room: int, spot: Vector2) -> void:
	_title.text = title
	world.load_room(room)
	if world.fight:
		world.fight.set_physics_process(false)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	await _wait(2)
	player.place_at(spot)
	player.facing = 1.0
	await _wait(0 if spot == EDGE else 30)
