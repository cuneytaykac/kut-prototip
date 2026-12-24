extends Node
## Bozkır denemesinde yeni koşu (9): önce tek başına oyunun kendi görüntüsünde, sonra aynı tuşlarla üstte eski altta yeni, sonra yakından yarı hızda.
## İki şerit iki ayrı oda: tuşlar ikisine birden gider, aynı karede aynı yerdedirler. Yaklaşık 40 sn. tools/film_gizli.ps1 ile çekilir.

const FLOOR := 240.0
const SCREEN := Vector2i(1440, 810)
const STRIP := Vector2i(1440, 400)
const MARK_GAP := 8.0                        ## Yerdeki işaretlerin arası (birim)


## Yerdeki sabit çizgiler: basan ayak yanlarında durmalı
class Marks:
	extends Node2D
	func _draw() -> void:
		for x in range(0, 960, int(MARK_GAP)):
			draw_rect(Rect2(x, FLOOR + 1.0, 0.5, 5.0 if x % 40 == 0 else 3.0), Color(1.0, 0.95, 0.8))


var _worlds: Array[SteppeTrial] = []
var _views: Array[Node] = []
var _title := _label(24)


func _ready() -> void:
	if not OS.get_user_data_dir().contains("kut_demo"):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _play() -> void:
	seed(7)
	var top := CanvasLayer.new()
	top.layer = 100
	add_child(top)
	top.add_child(_title)
	_title.position = Vector2(12.0, 4.0)
	_open(SCREEN, 0, true, "")
	await _moves("YENİ KOŞU")
	_close()
	AudioServer.set_bus_volume_db(0, -6.0)           # aynı ses iki odadan birden gelir
	_open(STRIP, 0, false, "ESKİ")
	_open(STRIP, SCREEN.y - STRIP.y, true, "YENİ")
	await _moves("AYNI TUŞLAR")
	for world: SteppeTrial in _worlds:
		world.player.fx.camera.zoom = Vector2.ONE * 2.2
		var marks := Marks.new()
		marks.z_index = 50
		world.player.get_parent().add_child(marks)
	await _start("YAKINDAN, YARI HIZ", 120.0)
	Engine.time_scale = 0.5
	await _hold(&"move_right", 110)
	await _wait(20)
	await _hold(&"move_left", 50)
	await _wait(20)
	Engine.time_scale = 1.0
	print("SONUC bitti ", Engine.get_process_frames() / 60.0)
	get_tree().quit()


func _moves(name_: String) -> void:
	await _start(name_ + ": düz koşu", 100.0)
	await _hold(&"move_right", 130)
	await _wait(25)
	await _start(name_ + ": kalkış, koşu, fren", 200.0)
	for i in 2:
		await _hold(&"move_right", 45)
		await _wait(28)
	await _start(name_ + ": dönüş", 250.0)
	for action: StringName in [&"move_right", &"move_left", &"move_right"]:
		await _hold(action, 42)
	await _wait(20)
	await _start(name_ + ": dash'ten koşuya", 100.0)
	await _hold(&"move_right", 100, {30: &"dash"})
	await _wait(15)
	await _start(name_ + ": inişten koşuya", 100.0)
	await _hold(&"move_right", 110, {25: &"jump"})
	await _wait(15)
	await _start(name_ + ": koşarken vuruş", 100.0)
	await _hold(&"move_right", 150, {30: &"attack", 80: &"attack", 92: &"attack", 104: &"attack"})
	await _wait(20)


func _start(title: String, x: float) -> void:
	_title.text = title
	for world: SteppeTrial in _worlds:
		world.player.place_at(Vector2(x, FLOOR))
		world.player.facing = 1.0
	await _wait(20)
	print("AN %.2f %s" % [Engine.get_process_frames() / 60.0, title])


func _open(size: Vector2i, y: int, is_new: bool, name_: String) -> void:
	var view := SubViewport.new()
	view.size = size
	view.size_2d_override = size / 3
	view.size_2d_override_stretch = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	view.audio_listener_enable_2d = true
	add_child(view)
	var layer := CanvasLayer.new()
	add_child(layer)
	var picture := Sprite2D.new()
	picture.centered = false
	picture.texture = view.get_texture()
	picture.scale = Vector2.ONE / 3.0
	picture.position.y = y / 3.0
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	layer.add_child(picture)
	var tag := _label(32)
	tag.text = name_
	tag.position = Vector2(12.0, y / 3.0 + 108.0)
	layer.add_child(tag)
	_views.append_array([view, layer])
	var world := (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	view.add_child(world)
	_worlds.append(world)
	if not is_new:
		world.player.visual.plant = load("res://data/trial/run_foot_plant.tres") as FootPlant
	(world.get_node(^"HUDLayer") as CanvasLayer).hide()
	_flatten(world)
	world.load_room(0)
	world.fight.set_physics_process(false)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()


func _close() -> void:
	for node: Node in _views:
		node.queue_free()
	_views.clear()
	_worlds.clear()


## Yol düz: çukur, taş ve basamak koşuyu kesmesin
func _flatten(world: SteppeTrial) -> void:
	for layer: Dictionary in world.loader.levels[0]["layerInstances"]:
		if layer["__identifier"] == "Collision":
			var width := int(layer["__cWid"])
			var cells: Array = layer["intGridCsv"]
			for i in cells.size():
				@warning_ignore("integer_division")
				cells[i] = int(i / width >= 15 or i % width == 0 or i % width == width - 1)
		else:
			layer["entityInstances"] = (layer["entityInstances"] as Array).filter(func(entity: Dictionary) -> bool: return entity["__identifier"] in ["PlayerStart", "Exit"])


## presses: tutarken kaçıncı karede hangi tuşa basılır
func _hold(action: StringName, frames: int, presses: Dictionary[int, StringName] = {}) -> void:
	Input.action_press(action)
	for i in frames:
		if presses.has(i):
			Input.action_press(presses[i])
		if presses.has(i - 4):
			Input.action_release(presses[i - 4])
		await get_tree().physics_frame
	Input.action_release(action)


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _label(font_size: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override(&"font_size", font_size / 2)
	label.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.08))
	label.add_theme_constant_override(&"outline_size", 4)
	return label
