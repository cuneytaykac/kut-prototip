extends "res://tools/demo_short.gd"
## Ateş Damgası çekimi (test odası, Damga açık): domuz izin üstünden koşar ve 2 sn yanar, sonra Körmös'ün içinden dash.
## `-- parry`: domuzun koşusu yanarken karşılanır (demir kırılması ve sersemlik, yalnız bakmak için).
## Çalıştırma koşulu demo_gameplay.gd ile aynı.

const FLOOR := 238.0
const OPEN_X := 905.0
const BOAR_AT := 1010.0

var _kormos: Kormos
var _boar: Boar


func _process(_delta: float) -> void:
	_elapsed += 1
	if _elapsed > 30 * FPS:
		print("TAKILDI: süre doldu")
		get_tree().quit(1)


func _play() -> void:
	Events.player_health_changed.connect(_on_health_changed)
	seed(11)
	await _fight()
	print("SONUC: %.1f sn, alinan darbe %d, domuz can %d, kormos can %s" % [_elapsed / float(FPS), _hurts, _boar.hp if is_instance_valid(_boar) else 0, _kormos.hp if is_instance_valid(_kormos) else "-"])
	get_tree().quit()


func _fight() -> void:
	var room := (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if node is Enemy or node is TrainingDummy:
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	player.position = Vector2(OPEN_X, FLOOR)
	_boar = _place(room, "res://scenes/boar.tscn", BOAR_AT) as Boar
	add_child(room)
	_boar.set_physics_process(false)             # sırası gelene dek bekler
	_boar.state_changed.connect(func(s: Boar.State) -> void: _stage("    domuz %s x %d can %d" % [Boar.State.keys()[s], _boar.position.x, _boar.hp]))
	await _press_key(KEY_F4)
	await _wait(0.35)
	_boar.set_physics_process(true)
	await _until(func() -> bool: return _boar.state == Boar.State.PAW)
	await _wait(0.2)
	_stage("dash, iz domuzun yolunda")
	await _dash_toward(&"move_left")
	await _hold(&"move_right", 0.03)
	if "parry" in OS.get_cmdline_user_args():
		await _until(func() -> bool: return _boar.state == Boar.State.RUN and _boar.global_position.x - player.global_position.x <= 62.0)
		await _tap(&"parry")
		await _wait(2.6)
		return
	await _until(func() -> bool: return _boar.state == Boar.State.RUN and _boar.global_position.x - player.global_position.x <= 100.0)
	await _jump(0.4)
	_release_all()
	await _wait(1.55)
	_stage("Kormos")
	_boar.set_physics_process(false)
	_kormos = _place(room, "res://scenes/kormos.tscn", player.global_position.x + 100.0) as Kormos
	_kormos.state_changed.connect(func(s: Kormos.State) -> void: _stage("    kormos %s x %d can %d" % [Kormos.State.keys()[s], _kormos.position.x, _kormos.hp]))
	await _hold(&"move_right", 0.03)
	await _until(func() -> bool: return _kormos.global_position.x - player.global_position.x < 44.0)
	_stage("Kormos'un icinden dash")
	await _dash_toward(&"move_right")
	await _hold(&"move_left", 0.03)
	await _wait(2.1)


func _place(room: Node, path: String, x: float) -> Enemy:
	var enemy := (load(path) as PackedScene).instantiate() as Enemy
	enemy.position = Vector2(x, FLOOR)
	enemy.respawns = false
	room.add_child(enemy)
	room.move_child(enemy, room.get_node("Player").get_index())
	return enemy


func _press_key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var key := InputEventKey.new()
		key.physical_keycode = code
		key.pressed = pressed
		Input.parse_input_event(key)
	await get_tree().process_frame
	await get_tree().process_frame
