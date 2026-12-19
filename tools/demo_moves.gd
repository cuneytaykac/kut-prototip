extends "res://tools/demo_gameplay.gd"
## Kısa tanıtım (~32 sn): test odasında yalnız karakterin hareketleri; düşman yok, ağır vuruş için tek kukla var.
## Çalıştırma ve kullanıcı klasörü koşulu demo_gameplay.gd ile aynı.

const ROOM := "res://scenes/test_room.tscn"
const START_X := 112.0
const DUMMY_X := 548.0                           ## Dash'in bittiği yerin ilerisi; kombo boşa çıkar, ağır vuruş kuklaya değer

const TALL := Vector2(-144.0, -80.0)             ## Yüksek bloğun sol ve sağ yüzü (test odasının sol ucu)
const CLOSED_FACE := -208.0                      ## Tutunmaya kapalı (no_ledge) bloğun sağ yüzü
const THIN_FACE := 48.0                          ## Asılı ince platformun (LedgeTooHigh) sol ucu


func _play() -> void:
	var room := (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if node is Enemy or (node.name.begins_with("Dummy") and node.name != &"Dummy1"):
			room.remove_child(node)
			node.free()
	(room.get_node("Dummy1") as Node2D).position.x = DUMMY_X
	player = room.get_node("Player") as Player
	player.position.x = START_X
	add_child(room)
	Events.player_health_changed.connect(_on_health_changed)
	_stage("bekleme")
	await _wait(2.0)
	_stage("kosu ve durus")
	await _run_to(228.0)
	await _wait(0.6)
	_stage("ziplama")
	await _jump(0.42)
	await _wait(0.4)
	_stage("kosarak ziplama")
	await _run_and_jump(250.0, 0.42)
	await _run_to(438.0)                             # basamaktan iner, üstü açık zemine varır
	await _wait(0.6)
	_stage("yerde dash")
	await _tap(&"dash")
	await _wait(0.9)
	_stage("havada dash (geriye)")
	_press(&"move_left")
	await _wait(0.1)
	_press(&"jump")
	await _until(func() -> bool: return not player.is_on_floor())
	await _until(func() -> bool: return player.velocity.y > -70.0)
	await _tap(&"dash")
	_release(&"jump")
	_release(&"move_left")
	await _until(player.is_on_floor)
	await _wait(0.6)
	_stage("uclu kombo")
	await _hold(&"move_right", 0.1)
	await _wait(0.3)
	for i in 3:
		await _strike()
	await _until(func() -> bool: return not player.combat.is_attacking())
	await _wait(0.6)
	await _run_to(DUMMY_X - 36.0)
	await _wait(0.3)
	_stage("agir vurus (basili tutma baslar)")
	_press(&"attack")
	await _until(func() -> bool: return player.combat.move == PlayerCombat.Move.HEAVY and player.combat.phase == PlayerCombat.Phase.ACTIVE)
	_stage("agir vurusun isabeti")
	await _until(func() -> bool: return player.combat.in_recovery())
	_release(&"attack")
	print("         kuklaya toplam hasar ", (room.get_node("Dummy1") as TrainingDummy)._total)
	await _until(func() -> bool: return not player.combat.is_attacking())
	await _wait(0.8)
	_stage("havada vurus (iki kez)")
	_press(&"jump")
	await _until(func() -> bool: return player.velocity.y > -200.0 and not player.is_on_floor())
	for i in 2:
		await _tap(&"attack")
		await _until(func() -> bool: return not player.combat.is_attacking())
	_release(&"jump")
	await _until(player.is_on_floor)
	await _wait(0.6)
	_stage("asagi vurus")
	await _plunge()
	_stage("  yerde, kalkis")
	await _wait(1.1)                                 # duran oyuncu: çarpış, kalkış, bekleme
	await _plunge()
	_stage("  yerde, hemen kosu")
	await _run_to(player.global_position.x - 70.0)
	await _wait(0.5)
	_stage("darbe alma")
	player.take_damage(1, player.global_position.x + 10.0)
	await _wait(1.6)
	player.place_at(Vector2(TALL.y + 110.0, 238.0)) # odanın öbür ucu: yürünmez, kesmeyle geçilir
	await _wait(0.5)
	_stage("yuksek bloga tutunma (sola)")
	await _climb(&"move_left", TALL.y)
	_press(&"move_left")                             # öbür yandan iner
	await _until(func() -> bool: return not player.is_on_floor())
	await _until(player.is_on_floor)
	_release(&"move_left")
	await _wait(0.4)
	_stage("isaretli bloga tutunamama")
	await _leap(&"move_left", CLOSED_FACE)
	await _until(func() -> bool: return player.state == Player.State.CLIMB or player.is_on_floor())
	_stage("  TUTUNDU, YANLIS" if player.state == Player.State.CLIMB else "  tutunmadi")
	_release(&"jump")
	_release(&"move_left")
	await _wait(0.5)
	_stage("yuksek bloga tutunma (saga)")
	await _climb(&"move_right", TALL.x)
	_stage("ince platforma yandan tutunma")
	await _climb(&"move_right", THIN_FACE, 36.0)     # dibinden zıplarsa altına girer
	_stage("olum")
	var collapse := player.respawn_delay
	player.respawn_delay = 60.0                      # film, doğuştan önce yerde biter
	player.take_damage(player.health.hp, player.global_position.x + 10.0)
	await _wait(collapse + 1.0)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
	get_tree().quit()


## Dik yüze doğru koşar, önünde tam zıplar; tuşlar basılı kalır
func _leap(direction: StringName, face: float, gap: float = 22.0) -> void:
	_press(direction)
	await _until(func() -> bool: return player.is_on_floor() and absf(face - player.global_position.x) < gap)
	_press(&"jump")
	await _until(func() -> bool: return not player.is_on_floor())


## Zıplayıp köşeye tutunur, tutununca tuşları bırakır
func _climb(direction: StringName, face: float, gap: float = 22.0) -> void:
	await _leap(direction, face, gap)
	await _until(func() -> bool: return player.state == Player.State.CLIMB)
	_stage("  tutundu")
	_release(&"jump")
	_release(direction)
	await _until(func() -> bool: return player.state != Player.State.CLIMB)
	_stage("  ustte")
	await _wait(0.8)


## Tepeye yakın AŞAĞI + vuruş; yere çarpana kadar bekler
func _plunge() -> void:
	_press(&"jump")
	await _until(func() -> bool: return player.velocity.y > -40.0 and not player.is_on_floor())
	_press(&"move_down")
	await _tap(&"attack")
	_release(&"move_down")
	_release(&"jump")
	await _until(player.is_on_floor)


func _stage(label: String) -> void:
	print("%5.1f sn  %s  (x %d, y %d)" % [_elapsed / float(FPS), label, int(player.position.x), int(player.position.y)])
