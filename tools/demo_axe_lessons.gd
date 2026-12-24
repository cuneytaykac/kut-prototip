extends "res://tools/demo_steppe_tough.gd"
## Bozkır denemesi, sert düşman açık: Q dersi olağan ve karşılık baltasında ayrı sayılır.
## Olağanınki üç karşılamada küçülerek, karşılığınki iki karşılamada küçülmeden biter.


func _run_all() -> void:
	_world.toggle(TrialTweaks.Tweak.TOUGH)
	for i in 4:
		await _axe("Olağan balta, %d. kez" % (i + 1), false)
	for i in 3:
		await _axe("Karşılık baltası, %d. kez" % (i + 1), true)


func _axe(title: String, is_answer: bool) -> void:
	_title.text = title
	_world.load_room(0)
	_world.fight.set_physics_process(false)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	_player.health.fill()
	_player.place_at(Vector2(START, FLOOR))
	_player.facing = 1.0
	var kormos := _enter(30.0)
	kormos._cooldown = 3.0 if is_answer else 0.5
	if is_answer:
		await _wait(25)
		Input.action_press(&"attack")
		await _wait(2)
		Input.action_release(&"attack")
	for tick in 300:
		if kormos.hit_in() <= 0.3:
			break
		await _wait(1)
	print("AN %s %.2f %s" % ["karsilik" if kormos.is_answering else "olagan", _seconds(), _player.get_node(^"KeySigns").shown().map(func(one: KeySigns.Sign) -> Array: return [one.text, snappedf(one.size, 0.01)])])
	for tick in 60:
		if kormos.hit_in() <= 0.07:
			break
		await _wait(1)
	Input.action_press(&"parry")
	await _wait(2)
	Input.action_release(&"parry")
	await _wait(45)
