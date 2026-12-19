extends "res://tools/demo_moves.gd"
## Kısa çekim (~13 sn): test odasında çırak ve bir Körmös. Çalıştırma koşulu demo_gameplay.gd ile aynı.

const KORMOS_X := 560.0
const PLAYER_X := 428.0


func _play() -> void:
	var room := (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if (node is Enemy and node.name != &"Kormos") or node is TrainingDummy:
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	player.position.x = PLAYER_X
	var kormos := room.get_node("Kormos") as Kormos
	kormos.position.x = KORMOS_X
	kormos.respawns = false
	add_child(room)
	Events.player_health_changed.connect(_on_health_changed)
	kormos.state_changed.connect(func(s: Kormos.State) -> void: _stage("  kormos " + Kormos.State.keys()[s]))
	await _hold(&"move_right", 0.03)
	_stage("yaklasma, ilk vurusu yer")
	await _until(func() -> bool: return player.health.hp < player.health.max_hp)
	await _until(func() -> bool: return player.state == Player.State.MOVE and player.is_on_floor())
	_stage("ikinci vurustan dash ile kacis")
	await _until(func() -> bool: return kormos.state == Kormos.State.HOLD)
	await _wait(0.05)
	await _dash_toward(&"move_right")
	await _hold(&"move_left", 0.06)                  # arkasına döner
	await _close_in(kormos)
	_stage("tam kombo")
	for i in 3:
		await _strike()
	await _until(func() -> bool: return kormos.state == Kormos.State.HOLD or kormos.state == Kormos.State.STAGGER)
	await _wait(0.35)
	await _until(func() -> bool: return kormos.state == Kormos.State.HOLD)
	_stage("ucuncu hamleden kacis ve olum")
	await _wait(0.05)
	var through := &"move_right" if kormos.global_position.x > player.global_position.x else &"move_left"
	await _dash_toward(through)
	while not kormos.dead:
		await _close_in(kormos)
		await _strike()
	_release_all()
	_stage("kormos oldu")
	await _wait(1.6)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()


## Vuruş erişimine yürür ve yüzünü Körmös'e döner
func _close_in(kormos: Kormos) -> void:
	var toward := &"move_right" if kormos.global_position.x > player.global_position.x else &"move_left"
	_press(toward)
	await _until(func() -> bool: return absf(kormos.global_position.x - player.global_position.x) <= STRIKE_RANGE)
	await _frames(2)
	_release(toward)
