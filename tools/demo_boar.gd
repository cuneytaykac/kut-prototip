extends "res://tools/demo_short.gd"
## Kül Domuzu çekimi (test odası, tek domuz): üstünden zıplama ve vuruş, içinden dash ve vuruş, parry, kombo, ağır vuruş, ölüm.
## Çalıştırma koşulu demo_gameplay.gd ile aynı.

const TOUCH := 30.0                  ## Burnun çırağa değdiği aralık

var _boar: Boar


func _process(_delta: float) -> void:
	_elapsed += 1
	if _elapsed > 30 * FPS:
		print("TAKILDI: süre doldu")
		get_tree().quit(1)


func _play() -> void:
	var room := (load(ROOM) as PackedScene).instantiate()
	player = room.get_node("Player") as Player
	add_child(room)
	await _frames(3)                             # F3 düzeni kurulsun
	for node: Node in room.get_children():
		if node is Boar:
			_boar = node as Boar
	_boar.respawns = false
	Events.player_health_changed.connect(_on_health_changed)
	player.parry.clashed.connect(func(_at: Vector2, _facing: float, _feel: ParrySettings) -> void: _stage("CARPMA"))
	_boar.state_changed.connect(func(s: Boar.State) -> void: _stage("    domuz %s x %d can %d" % [Boar.State.keys()[s], _boar.position.x, _boar.hp]))
	await _wait(0.6)
	await _run_to(868.0)
	await _before_touch(0.2)
	_stage("ustunden ziplama")
	await _jump(0.4)
	await _chase_down()
	await _strike()
	await _back_off(95.0)
	await _before_touch(0.1)
	_stage("icinden dash")
	await _dash_toward(_toward())
	await _chase_down()
	await _strike()
	await _back_off(95.0)
	await _before_touch(0.08)
	_stage("parry")
	await _tap(&"parry")
	await _until(func() -> bool: return not player.parry.frozen)
	for i in 3:
		await _strike()
	await _heavy()
	_release_all()
	await _wait(1.6)
	print("SONUC: %.1f sn, domuz %s, alinan darbe %d" % [_elapsed / float(FPS), "oldu" if not is_instance_valid(_boar) or _boar.dead else "YASIYOR", _hurts])
	get_tree().quit()


func _toward() -> StringName:
	return &"move_right" if _boar.global_position.x > player.global_position.x else &"move_left"


## Burun değmeden `seconds` önceye kadar bekler
func _before_touch(seconds: float) -> void:
	await _until(func() -> bool: return _boar.state == Boar.State.RUN and absf(_boar.global_position.x - player.global_position.x) - TOUCH <= seconds * 380.0)


func _chase_down() -> void:
	var toward := _toward()
	_press(toward)
	await _until(func() -> bool: return absf(_boar.global_position.x - player.global_position.x) <= 46.0)
	await _frames(2)
	_release(toward)


## Yeni koşuya yer açar, sonra domuza döner
func _back_off(distance: float) -> void:
	await _until(func() -> bool: return not player.combat.is_attacking())
	var away := &"move_left" if _toward() == &"move_right" else &"move_right"
	_press(away)
	await _until(func() -> bool: return absf(_boar.global_position.x - player.global_position.x) >= distance)
	_release(away)
	await _wait(0.1)
	await _hold(_toward(), 0.03)
