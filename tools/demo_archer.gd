extends "res://tools/demo_awareness.gd"
## Okçu'nun nişanı, 3. oda (film için, tools/film_gizli.ps1). Düşmanlar oyundaki gibi davranır; oyuncunun hamleleri okun
## gelişine göre verilir. Karşıdan gelen ok parry'lenir; çukurda basamağın dibine koşar, aşağı atılan ok arkasında yere saplanır;
## kenara asılıp çıkar, Okçu düşer.
## Sonra ikinci Okçu üst sahanlığın ucundakine yukarı atar; ok parry'lenir, oyuncu atlayıp üstüne çakılır.

const PARRY_AT := 0.07


func _play() -> void:
	world.load_room(2)
	await _wait(6)
	await _pit(_archer(0))
	world.fade.cover_then_reveal()
	world.load_room(2)
	await _wait(6)
	await _tower(_archer(1))


func _archer(index: int) -> KormosArcher:
	return world.fight.living().filter(func(enemy: Enemy) -> bool: return enemy is KormosArcher)[index]


func _pit(archer: KormosArcher) -> void:
	await _go(1.0, func() -> bool: return player.global_position.x > 66.0)
	await _hop(1.0, 448.0)
	await _go(1.0, func() -> bool: return player.global_position.x > 116.0)
	await _until(func() -> bool: return archer.hit_in() <= PARRY_AT)
	await _tap(&"parry")
	await _wait(24)
	Input.action_press(&"move_right")
	await _until(func() -> bool: return player.global_position.y > 500.0)
	await _until(func() -> bool: return player.global_position.x > 150.0)
	Input.action_release(&"move_right")
	await _until(func() -> bool: return archer.state == KormosArcher.State.DRAW and archer._timer < 0.42)
	Input.action_press(&"move_right")
	await _until(func() -> bool: return archer.aim.is_locked)
	print("KARE kilit, aci %.0f" % rad_to_deg(archer.aim.angle))
	await _until(func() -> bool: return player.global_position.x > 230.0)
	Input.action_release(&"move_right")
	await _until(func() -> bool: return archer.state == KormosArcher.State.RECOVER)
	await _wait(24)
	await _hop(1.0, 448.0)
	for i in 6:
		if archer.dead:
			break
		await _tap(&"attack")
		await _wait(8)
	await _wait(24)


## Üst sahanlığın ucuna yürür: ikinci Okçu aşağıdan yukarı atar. Oku kırar, atlayıp üstüne çakılır
func _tower(archer: KormosArcher) -> void:
	player.place_at(Vector2(604.0, 144.0))
	player.facing = -1.0
	await _wait(12)
	await _go(-1.0, func() -> bool: return player.global_position.x < 592.0)
	await _until(func() -> bool: return archer.aim.is_locked)
	print("KARE kilit, aci %.0f" % rad_to_deg(archer.aim.angle))
	await _until(func() -> bool: return archer.hit_in() <= PARRY_AT)
	await _tap(&"parry")
	await _wait(26)
	Input.action_press(&"move_left")
	Input.action_press(&"jump")
	await _until(func() -> bool: return player.global_position.x < 474.0)   # taşlı basamağın ucunu geçti: altı boş
	Input.action_press(&"move_down")
	await _wait(1)
	await _tap(&"attack")
	Input.action_release(&"move_left")
	Input.action_release(&"jump")
	await _until(func() -> bool: return player.is_on_floor())
	Input.action_release(&"move_down")
	await _wait(75)


## Zıplar, o yana tutunur, `floor_y` yüksekliğindeki zemine çıkar
func _hop(towards: float, floor_y: float) -> void:
	var key := &"move_right" if towards > 0.0 else &"move_left"
	Input.action_press(key)
	Input.action_press(&"jump")
	await _until(func() -> bool: return player.is_on_floor() and player.global_position.y < floor_y + 1.0)
	Input.action_release(&"jump")
	Input.action_release(key)
