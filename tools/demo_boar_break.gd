extends "res://tools/demo_boar.gd"
## Kül Domuzu'nun demir yüzü kırılırken (test odası), üç sahne: ilk Q ve bitiriş; ilk Q, kaçırılan açık, ikinci Q ve bitiriş; domuz ve Körmös.
## Film: tools/film_gizli.ps1. Çalıştırma koşulu demo_gameplay.gd ile aynı.

const FLOOR_Y := 238.0
const MEET_X := 900.0
const CHARGE_X := 1000.0
const OTHER_X := 1010.0              ## Körmös domuzun ardında: parçalar ona da değer

var _room: Node


func _play() -> void:
	_room = (load(ROOM) as PackedScene).instantiate()
	player = _room.get_node("Player") as Player
	player.position.x = MEET_X
	add_child(_room)
	await _frames(3)                             # F3 düzeni kurulsun
	for node: Node in _room.get_children():
		if node is Boar:
			node.free()
	Events.player_health_changed.connect(_on_health_changed)
	player.parry.clashed.connect(func(_at: Vector2, _facing: float, _feel: ParrySettings) -> void: _stage("CARPMA"))
	_stage("1 ilk Q, kombo, bitiris")
	await _enter_boar()
	await _meet()
	await _finish(_boar)
	await _wait(0.15)
	_stage("2 ilk Q, bekler, ikinci Q")
	await _enter_boar()
	await _meet()
	await _until(func() -> bool: return _boar.state != Boar.State.STAGGER)
	await _meet()
	await _finish(_boar)
	await _wait(0.15)
	_stage("3 domuz ve Kormos")
	var kormos := _add("res://scenes/kormos.tscn", OTHER_X) as Kormos
	kormos.state_changed.connect(func(s: Kormos.State) -> void: _stage("    Kormos %s x %d can %d" % [Kormos.State.keys()[s], kormos.position.x, kormos.hp]))
	await _enter_boar()
	await _meet()
	await _finish(_boar)
	await _finish(kormos)
	await _wait(0.3)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()


func _add(path: String, x: float) -> Enemy:
	var enemy := (load(path) as PackedScene).instantiate() as Enemy
	enemy.position = Vector2(x, FLOOR_Y)
	enemy.respawns = false
	_room.add_child(enemy)
	_room.move_child(enemy, player.get_index())
	return enemy


func _enter_boar() -> void:
	player.place_at(Vector2(MEET_X, FLOOR_Y))
	player.facing = 1.0
	_boar = _add("res://scenes/boar.tscn", CHARGE_X) as Boar
	var boar := _boar
	boar.state_changed.connect(func(s: Boar.State) -> void: _stage("    domuz %s x %d can %d" % [Boar.State.keys()[s], boar.position.x, boar.hp]))


func _meet() -> void:
	await _before_touch(0.08)
	await _tap(&"parry")
	await _until(func() -> bool: return player.parry.frozen)
	await _until(func() -> bool: return not player.parry.frozen)


## Ölene dek yanına gider, en sık vurur
func _finish(enemy: Enemy) -> void:
	var frame := 0
	while is_instance_valid(enemy) and not enemy.dead:
		var gap := enemy.global_position.x - player.global_position.x
		_release(&"move_left")
		_release(&"move_right")
		if player.state == Player.State.MOVE and (absf(gap) > 48.0 or (signf(gap) != player.facing and absf(gap) > 10.0)):
			_press(&"move_right" if gap > 0.0 else &"move_left")
		if frame % 4 == 0:
			_press(&"attack")
		elif frame % 4 == 2:
			_release(&"attack")
		frame += 1
		await _frames(1)
	_release_all()
