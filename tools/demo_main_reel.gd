extends "res://tools/demo_parry.gd"
## Körmös'ün parry tepkisi eski bölümde (menüden açılmayan `game.tscn`) ve test odasında: önce beklemeli, sonra tam kombolu, sonra iki vuruş ve ağır.
## Düşmanın yeri, hâli, kalan sersemliği ve canı kütüğe yazılır. tools/film_gizli.ps1 ile çekilir.

const SPOT := Vector2(300.0, 238.0)         ## 2. odada üstü açık zemin

var _title := Label.new()
var _foe: Kormos


func _process(delta: float) -> void:
	super(delta)
	if is_instance_valid(_foe) and _foe.is_inside_tree():
		var at := _foe.get_global_transform_with_canvas().origin
		print("P %d %.1f %.1f %s %.3f %d" % [Engine.get_process_frames(), at.x, at.y, Kormos.State.keys()[_foe.state], _foe.open_left(), _foe.hp])


func _play() -> void:
	var top := CanvasLayer.new()
	top.layer = 100
	add_child(top)
	top.add_child(_title)
	_title.position = Vector2(110.0, 20.0)
	_title.add_theme_font_size_override(&"font_size", 18)
	_title.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.08))
	_title.add_theme_constant_override(&"outline_size", 6)
	Events.player_health_changed.connect(_on_health_changed)
	Meta.run_count = 0
	Meta.carried_sparks = 0
	Meta.flags = {"intro_seen": true}             # açılış konuşması oyunu durdurmasın
	var world := (load("res://scenes/game.tscn") as PackedScene).instantiate() as GameWorld
	world.start_level = 1
	add_child(world)
	await _scene("ESKİ BÖLÜM", world, world.player, SPOT)
	world.free()
	var room := (load(ROOM) as PackedScene).instantiate()
	add_child(room)
	await _scene("TEST ODASI", room, room.get_node("Player") as Player, Vector2(CENTER, 238.0))
	print("SONUC: %.1f sn, alinan darbe %d" % [Engine.get_process_frames() / 60.0, _hurts])
	get_tree().quit()


func _scene(title: String, place: Node, hero: Player, spot: Vector2) -> void:
	player = hero
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	for take in 3:
		_title.text = "%s: %s" % [title, ["parry", "parry, tam kombo", "parry, ağır vuruş"][take]]
		player.place_at(spot)
		player.facing = 1.0
		player.camera.reset_smoothing()
		await _wait(0.4)
		_foe = (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
		_foe.position = player.global_position + Vector2(36.0, -4.0)
		_foe.respawns = false
		_foe.max_hp = 99
		place.add_child(_foe)
		_foe.hp = 99
		await _parry_at(_foe, READ)
		await _wait(0.12)
		if take == 1:
			for i in 3:
				await _strike()
		elif take == 2:
			await _heavy()
		await _until(func() -> bool: return _foe.state != Kormos.State.STAGGER)
		await _wait(0.7 if "uzun" in OS.get_cmdline_user_args() else 0.15)     # `-- uzun`: sersemlik bitince ne olduğu da kütüğe girer
		_foe.queue_free()
		_foe = null
	_release_all()
