extends "res://tools/demo_steppe_run.gd"
## Yeni koşu oyun hızında, oyunun kendi görüntüsünde: bozkırda düz koşu, kalkış, fren, dönüş, zıplama, dash, vuruştan dönüş; sonra ana oyundan bir bölüm.
## tools/film_gizli.ps1 ile çekilir.


var _track: Player                           ## Kare sayfası onu izlesin: ekrandaki yeri kütüğe yazılır


func _process(_delta: float) -> void:
	if _track:
		var at := _track.get_global_transform_with_canvas().origin
		print("P %d %.1f %.1f %s %d" % [Engine.get_process_frames(), at.x, at.y, _track.visual.clip.clip_name, _track.visual.frame])


func _play() -> void:
	seed(7)
	var top := CanvasLayer.new()
	top.layer = 100
	add_child(top)
	top.add_child(_title)
	_title.position = Vector2(110.0, 6.0)
	_open(SCREEN, 0, true, "")
	_track = _worlds[0].player
	await _moves("BOZKIR")
	_track = null
	_close()
	await _main_game()
	_track = null
	print("SONUC bitti ", Engine.get_process_frames() / 60.0)
	get_tree().quit()


func _moves(name_: String) -> void:
	await _start(name_ + ": düz koşu", 60.0)
	await _hold(&"move_right", 150)
	await _wait(25)
	await _start(name_ + ": kalkış ve fren", 100.0)
	for i in 3:
		await _hold(&"move_right", 41 + i * 6)
		await _wait(28)
	await _start(name_ + ": dönüş", 200.0)
	for action: StringName in [&"move_right", &"move_left", &"move_right", &"move_left"]:
		await _hold(action, 40)
	await _wait(20)
	await _start(name_ + ": koşarken zıplama", 60.0)
	await _hold(&"move_right", 150, {25: &"jump", 88: &"jump"})
	await _wait(15)
	await _start(name_ + ": dash'ten koşuya", 60.0)
	await _hold(&"move_right", 120, {25: &"dash", 75: &"dash"})
	await _wait(15)
	await _start(name_ + ": 1 vuruştan koşuya", 60.0)
	await _hold(&"move_right", 110, {25: &"attack"})
	await _wait(15)
	await _start(name_ + ": 3 vuruştan koşuya", 60.0)
	await _hold(&"move_right", 150, {25: &"attack", 45: &"attack", 65: &"attack"})
	await _wait(20)


func _main_game() -> void:
	Meta.run_count = 0
	Meta.carried_sparks = 0
	Meta.flags = {"intro_seen": true}             # açılış konuşması oyunu durdurmasın
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate() as GameWorld
	game.start_level = 1
	add_child(game)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	_track = game.player
	_track.place_at(Vector2(236.0, 238.0))
	await _wait(30)
	print("AN %.2f ANA OYUN" % [Engine.get_process_frames() / 60.0])
	_title.text = "ANA OYUN: koşu, fren, dönüş"
	await _hold(&"move_left", 45)
	await _wait(25)
	await _hold(&"move_right", 50)
	await _hold(&"move_left", 30)
	await _hold(&"move_right", 30)
	await _wait(20)
	_title.text = "ANA OYUN: zıplama, vuruş, koşu"
	await _hold(&"move_left", 45, {15: &"jump"})
	await _wait(15)
	await _hold(&"move_right", 75, {20: &"attack", 40: &"attack"})
	await _wait(25)
