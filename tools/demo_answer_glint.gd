extends "res://tools/demo_steppe_tough.gd"
## Bozkır denemesi, sert düşman açık: karşılık baltasının parlaması (hafif vuruş, ağır vuruş, üç Körmös); domuzun koşusunda ve okta Q dersi.


func _run_all() -> void:
	_world.toggle(TrialTweaks.Tweak.TOUGH)
	await _duel("Vurunca karşılık baltası parlar", Guard.PARRY)
	await _duel("Ağır vuruş: ilk darbede yine parlar", Guard.HEAVY)
	await _fight("Üç Körmös: hangi balta kalktı")
	await _lesson("Domuz: ilk karşılayışa dek Q", "res://scenes/boar.tscn", 120.0)
	await _lesson("Ok: ilk karşılayışa dek Q", "res://scenes/kormos_archer.tscn", 120.0)


## İki kez gelir: ilkinde Q görünür, karşılanınca bir daha çıkmaz
func _lesson(title: String, scene: String, gap: float) -> void:
	for i in 2:
		_title.text = title if i == 0 else "ikincisinde işaret yok"
		_world.load_room(0)
		_world.fight.set_physics_process(false)
		for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
			enemy.free()
		_player.health.fill()
		_player.place_at(Vector2(START, FLOOR))
		_player.facing = 1.0
		var enemy := (load(scene) as PackedScene).instantiate() as Enemy
		enemy.position = Vector2(START + gap, FLOOR)
		_world.fight._admit(enemy)
		print("AN ders ", _seconds())
		for tick in 400:
			if enemy.hit_in() <= 0.07:
				break
			await _wait(1)
		Input.action_press(&"parry")
		await _wait(2)
		Input.action_release(&"parry")
		await _wait(45)
