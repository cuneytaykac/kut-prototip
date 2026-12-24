extends "res://tools/demo_gameplay.gd"
## Kalıcı olan tuş işareti, fren ve toz: ana oyunda koşu, fren, dönüş; dört baltada Q; bozkırda taşın Shift'i. Sonda test odasının ekranı.
## Çalıştırma koşulu demo_gameplay.gd ile aynı.

const STEPPE := "res://scenes/trial/steppe.tscn"
const ROOM := "res://scenes/test_room.tscn"
const FLOOR_Y := 240.0

var _title := Label.new()


func _play() -> void:
	Meta.run_count = 0
	Meta.carried_sparks = 0
	Meta.flags = {"intro_seen": true}
	var layer := CanvasLayer.new()
	layer.layer = 60
	add_child(layer)
	_title.position = Vector2(8.0, 40.0)
	_title.add_theme_font_size_override(&"font_size", 9)
	_title.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.08))
	_title.add_theme_constant_override(&"outline_size", 3)
	layer.add_child(_title)
	game = (load(GAME) as PackedScene).instantiate() as GameWorld
	add_child(game)
	player = game.player
	await _wait(1.0)
	await _show_run("ana oyun")
	await _show_axes()
	game.queue_free()
	await _show_stone()
	await _show_test_room()
	print("SONUC: %.1f sn" % (_elapsed / float(FPS)))
	get_tree().quit()


func _mark(text: String) -> void:
	_title.text = text
	print("KARE %d %s" % [_elapsed, text])


func _show_run(where: String) -> void:
	_mark("%s: koşu, dönüş, duruş" % where)
	player.place_at(Vector2(player.global_position.x - 20.0, player.global_position.y))
	_press(&"move_right")
	await _wait(0.5)
	_release(&"move_right")
	_press(&"move_left")
	await _wait(0.45)
	_release(&"move_left")
	await _wait(0.7)


func _show_axes() -> void:
	game.load_level(game.main_order[1])
	await _wait(0.6)
	var kormos: Kormos
	for node: Node in get_tree().get_nodes_in_group(Kormos.GROUP):
		if not node.is_queued_for_deletion():
			kormos = node as Kormos
			break
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		if node != kormos:
			node.queue_free()
	kormos.max_hp = 999
	kormos.hp = 999
	(player.get_node(^"KeySigns") as KeySigns).start_over()
	for i in 4:
		_mark("ana oyun: %d. balta" % (i + 1))
		await _until(func() -> bool: return kormos.state == Kormos.State.IDLE or kormos.state == Kormos.State.WALK)
		player.place_at(kormos.global_position + Vector2(-30.0, 0.0))
		player.facing = 1.0
		kormos.facing = -1.0
		kormos._cooldown = 0.0
		await _until(func() -> bool: return kormos.state == Kormos.State.HOLD and kormos.hit_in() <= 0.1)
		await _tap(&"parry")
		await _wait(0.5)


func _show_stone() -> void:
	var world := (load(STEPPE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _wait(0.2)
	world.fight.set_physics_process(false)
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		node.queue_free()
	var stone := get_tree().get_nodes_in_group(LeapStone.GROUP).filter(func(one: Node) -> bool: return not one.is_queued_for_deletion())[0] as LeapStone
	player.place_at(stone.global_position + Vector2(-95.0, 0.0))
	await _wait(0.5)
	_mark("bozkır: taş, işaret yalnız fırlatacağı yerde")
	_press(&"move_right")
	await _until(func() -> bool: return player.global_position.x > stone.global_position.x - 14.0)
	_release(&"move_right")
	await _wait(0.8)
	await _tap(&"dash")
	await _wait(1.2)
	_mark("bozkır: yeni koşu")
	player.place_at(Vector2(560.0, FLOOR_Y))
	await _wait(0.3)
	_press(&"move_right")
	await _wait(1.0)
	_release(&"move_right")
	await _wait(0.4)
	world.queue_free()
	await _wait(0.05)


func _show_test_room() -> void:
	var room := (load(ROOM) as PackedScene).instantiate()
	add_child(room)
	_mark("")
	await _wait(1.0)
