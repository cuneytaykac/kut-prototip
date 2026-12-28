extends "res://tools/check_steppe_game.gd"
## Düşman canı denemesi (HealthSwitch, C), pencere açmaz: dosyalardaki sayılar, her vuruş türüyle kaç vuruş, ana oyunda gerçek
## oyuncuyla tek düşmana karşı kaç isabet, tuşun odayı yeniden kurması, seçimin ölüm ve yeni koşudan sonra kalması, ustalık.
## Kullanıcının kaydına yazmasın diye AYRI bir kullanıcı klasörüyle çalıştırılır; kayıt bulursa çıkar.
## godot --headless --fixed-fps 60 --path . res://tools/check_health.tscn

const KORMOS_SCENE := "res://scenes/kormos.tscn"
const ARCHER_SCENE := "res://scenes/kormos_archer.tscn"
const OLD := {"start": "res://data/trial/steppe_power_start.tres", "mastery": "res://data/trial/steppe_power_mastery.tres"}
const NEW := {"start": "res://data/trial/steppe_power_start_sturdy.tres", "mastery": "res://data/trial/steppe_power_mastery_sturdy.tres"}


func _run() -> void:
	seed(7)
	late.process_priority = 1000
	late.process_mode = Node.PROCESS_MODE_ALWAYS
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(late)
	reparent(get_tree().root)
	get_tree().current_scene = null
	_check_data()
	await _enter_from_menu("giris")
	await _check_table()
	await _check_default()
	await _check_live()
	await _check_key()
	await _check_kept()
	await _check_mastery()
	_check("hata satiri yok", errors.total == 0, errors.first)
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


func _check_data() -> void:
	var want := {"start": [1.0, 42, 20], "mastery": [1.41, 42, 20]}
	for level: String in want:
		var old := load(OLD[level]) as FightPower
		var new := load(NEW[level]) as FightPower
		_check("%s: eski dosya yerinde (42 / 20), yeni 65 / 40 (yeni baltali dahil); domuz 80, Bas Kormos 200, carpan ayni" % level,
				[old.strength, old.kormos_hp, old.archer_hp] == want[level] and new.kormos_hp == 65 and new.kormos_yeni_hp == 65 and old.kormos_yeni_hp == 0 and new.archer_hp == 40 and new.boar_hp == old.boar_hp and new.boar_hp == 80
				and new.chief_hp == 200 and old.chief_hp == 200 and is_equal_approx(new.strength, old.strength), [new.strength, new.kormos_hp, new.archer_hp, new.boar_hp, new.chief_hp])


## Vuruş dosyalarındaki hasarlarla, gerçek düşmana: tablo (hamle sıra sıra uygulanır, ölünceye dek başa döner)
func _check_table() -> void:
	var combo := (load("res://data/player_combo.tres") as Resource).get(&"steps") as Array
	var light: Array[int] = []
	for step: AttackStep in combo:
		light.append(step.damage)
	var heavy := (load("res://data/player_heavy.tres") as AttackStep).damage
	var slam := (load("res://data/player_slam.tres") as AttackStep).damage
	var air := (load("res://data/player_air_attack.tres") as AttackStep).damage
	var leap := (load("res://data/leap_stone.tres") as LeapSettings).slam_damage
	var burn := (load("res://data/damga/fire_combo_settings.tres") as FireSettings).hit_damage
	var moves := {"kombo": [light, false], "agir": [[heavy], false], "cakis": [[slam], false], "tastan cakis": [[leap], false], "havada": [[air], false],
			"parry sonrasi kombo+agir": [light + [heavy], false], "kombo+yanik": [[light[0], light[1], light[2], -burn], false]}
	_check("vurus hasarlari: kombo 1-1-2, agir 3, cakis 2 (tastan 3), havada 1, yanik 1", light == [1, 1, 2] and [heavy, slam, leap, air, burn] == [3, 2, 3, 1, 1], [light, heavy, slam, leap, air, burn])
	var counts: Dictionary[String, int] = {}
	for level: String in OLD:
		for age: Array in [["eski", OLD], ["yeni", NEW]]:
			for kind: Array in [["Kormos", KORMOS_SCENE], ["Okcu", ARCHER_SCENE]]:
				for move: String in moves:
					var enemy := (load(kind[1]) as PackedScene).instantiate() as Enemy
					(load(age[1][level]) as FightPower).prepare(enemy)
					world._room.add_child(enemy)
					enemy.global_position = player.global_position + Vector2(200.0, -40.0)
					var steps: Array = moves[move][0]
					var hits := 0
					var index := 0
					while not enemy.dead and hits < 30:
						var damage: int = steps[index % steps.size()]
						index += 1
						if damage < 0:
							enemy.take_burn(-damage)
						else:
							hits += 1
							enemy.take_hit(HitData.create(damage, 1.0, 0.0, enemy.global_position.x - 10.0))
					counts["%s %s %s %s" % [level, age[0], kind[0], move]] = hits
					enemy.queue_free()
		await _frames(2)
	for move: String in moves:
		for level: String in OLD:
			print("TABLO %s | %s | Kormos %d -> %d | Okcu %d -> %d" % [move, level, counts["%s eski Kormos %s" % [level, move]], counts["%s yeni Kormos %s" % [level, move]],
					counts["%s eski Okcu %s" % [level, move]], counts["%s yeni Okcu %s" % [level, move]]])
	_check("komboyla: Kormos ustaliksiz 6, ustalikli 4; Okcu 3 ve 3", [counts["start yeni Kormos kombo"], counts["mastery yeni Kormos kombo"], counts["start yeni Okcu kombo"], counts["mastery yeni Okcu kombo"]] == [6, 4, 3, 3])
	_check("parry sonrasi tam kombo + agir vurus (4 isabet) Kormos'u yine oldurur", counts["start yeni Kormos parry sonrasi kombo+agir"] <= 4)


func _check_default() -> void:
	var label := world.get_node_or_null(^"HUDLayer/HealthSwitch") as Label
	_check("ana oyun yeni canla acilir, sol altta yazar", world.is_sturdy and label != null and label.text == "Can: Yeni  [C]", label.text if label else "")
	var tempo := world.get_node(^"HUDLayer/TempoSwitch") as Label
	_check("  tempo yazisinin yaninda, ustune binmez", label.global_position.x >= tempo.global_position.x + tempo.get_minimum_size().x + 4.0 and is_equal_approx(label.global_position.y, tempo.global_position.y),
			[tempo.global_position.x + tempo.get_minimum_size().x, label.global_position.x])
	var enemy := await _first_fighter()
	# 28 Aralık: odalardaki baltalı artık yeni (KormosYeni). Canı eski Körmös'ünkiyle aynı: "Yeni"de 65, "Eski"de 42 (kullanıcı, "çıkart")
	_check("  ilk odadaki baltali (yeni) 65 canli", enemy is KormosYeni and enemy.max_hp == 65, [enemy.max_hp, enemy.damage_scale])


func _first_fighter() -> Enemy:
	await _until(func() -> bool: return world.fight != null and not world.fight.living().is_empty(), 120)
	return world.fight.living()[0]


## Gerçek oyuncu, gerçek isabet: tek düşman, ölene dek kombo. calm: düşman saldırmaz, kombo kesilmez. [hasarlar, kılıç isabeti, saniye]
func _duel(scene: String, calm: bool) -> Array:
	world.retry()
	await _frames(5)
	await _first_fighter()
	world.fight._waiting.clear()
	for other: Enemy in world.fight.living():
		other.free()
	player.place_at(Vector2(150.0, player.global_position.y))
	await _frames(20)
	var enemy := (load(scene) as PackedScene).instantiate() as Enemy
	world.fight._power.prepare(enemy)
	enemy.position = player.position + Vector2(34.0, -2.0)
	world.fight.add_child(enemy)
	if calm:
		enemy.attack_gate = func(_enemy: Enemy, _lead: float) -> bool: return false
	await _frames(20)
	var landed := [0]
	var count := func(_step: AttackStep) -> void: landed[0] += 1
	player.combat.hit_landed.connect(count)
	var drops: Array[int] = []
	var hp := enemy.hp
	var ticks := 0
	while is_instance_valid(enemy) and not enemy.dead and ticks < 900:
		ticks += 1
		player.health.fill()
		var gap := enemy.global_position.x - player.global_position.x
		if player.state != Player.State.ATTACK:
			player.facing = signf(gap)
		if absf(gap) > 36.0:
			Input.action_press(&"move_right" if gap > 0.0 else &"move_left")
		else:
			Input.action_release(&"move_left")
			Input.action_release(&"move_right")
		if ticks % 12 == 0:
			Input.action_press(&"attack")
		elif ticks % 12 == 3:
			Input.action_release(&"attack")
		await _frames(1)
		if is_instance_valid(enemy) and enemy.hp < hp:
			drops.append(hp - enemy.hp)
			hp = enemy.hp
	for action: StringName in [&"move_left", &"move_right", &"attack"]:
		Input.action_release(action)
	player.combat.hit_landed.disconnect(count)
	return [drops, landed[0], ticks / 60.0]


## Ana oyun baştan takılı ateş Damgasıyla oynanır: kombonun son vuruşu yanık da verir, sayı tablodan bir düşük olabilir
func _check_live() -> void:
	var want := {"eski": [{"Kormos": 3, "Okcu": 2}, {"Kormos": 3, "Okcu": 2}], "yeni": [{"Kormos": 5, "Okcu": 3}, {"Kormos": 3, "Okcu": 3}]}
	for age: Array in [["eski", false], ["yeni", true]]:
		for level: int in 2:
			world.is_sturdy = age[1]
			world.power_index = level
			for kind: Array in [["Kormos", KORMOS_SCENE], ["Okcu", ARCHER_SCENE]]:
				var label: String = "%s | %s | %s" % [kind[0], "ustalikli" if level else "ustaliksiz", age[0]]
				var calm: Array = await _duel(kind[1], true)
				var fought: Array = await _duel(kind[1], false)
				print("CANLI %s: saldirmayana %d isabet %s %.1f sn; saldirana %d isabet %s %.1f sn" % [label, calm[1], calm[0], calm[2], fought[1], fought[0], fought[2]])
				_check("  canli, kombo kesilmeden: %s %d isabette olur" % [label, want[age[0]][level][kind[0]]], calm[1] == want[age[0]][level][kind[0]], calm[1])
	world.is_sturdy = true
	world.power_index = 0
	world.retry()
	await _frames(5)


func _check_key() -> void:
	var label := world.get_node(^"HUDLayer/HealthSwitch") as Label
	await _first_fighter()
	var fight := world.fight
	player.health.damage(2)
	await _key(KEY_C)
	await _frames(5)
	var enemy := await _first_fighter()
	_check("C: eski can, oda bastan, can dolu", not world.is_sturdy and label.text == "Can: Eski  [C]" and world.fight != fight and enemy.max_hp == 42 and player.health.is_full()
			and _prepared(KORMOS_SCENE) == 42 and _prepared(ARCHER_SCENE) == 20,
			[label.text, enemy.max_hp, player.health.hp])
	await _key(KEY_C)
	await _frames(5)
	enemy = await _first_fighter()
	# 28 Aralık: C yeni baltalıyı da değiştirir (42/65), eski Körmös ve Okçu (20/40) gibi
	_check("  yeniden C: yeni can", world.is_sturdy and label.text == "Can: Yeni  [C]" and enemy.max_hp == 65 and _prepared(KORMOS_SCENE) == 65 and _prepared(ARCHER_SCENE) == 40, [label.text, enemy.max_hp])


## Bu seçenekte hazırlanan düşmanın canı (odaya koymadan)
func _prepared(scene: String) -> int:
	var enemy := (load(scene) as PackedScene).instantiate() as Enemy
	world.fight._power.prepare(enemy)
	var hp := enemy.max_hp
	enemy.free()
	return hp


## Ölüm → ev ocağı → yeni koşu
func _die_and_return() -> void:
	player.take_damage(99, player.global_position.x + 20.0)
	await _until(func() -> bool: return get_tree().current_scene is HomeFireside, 400)
	await _descend()


func _check_kept() -> void:
	await _key(KEY_C)
	await _frames(5)
	await _die_and_return()
	var enemy := await _first_fighter()
	var label := world.get_node(^"HUDLayer/HealthSwitch") as Label
	_check("secim yeni kosuda da kalir: eski", not world.is_sturdy and label.text == "Can: Eski  [C]" and enemy.max_hp == 42, [label.text, enemy.max_hp])
	await _key(KEY_C)
	await _frames(5)
	await _die_and_return()
	enemy = await _first_fighter()
	_check("  yeni de kalir", world.is_sturdy and enemy.max_hp == 65 and _prepared(KORMOS_SCENE) == 65 and _prepared(ARCHER_SCENE) == 40, enemy.max_hp)


func _check_mastery() -> void:
	Meta.set_mastery(1)
	await _die_and_return()
	var enemy := await _first_fighter()
	_check("ustalik yeni canla: ocakta alinan guc isler, yeni baltali 65, hasar 1,41 kat", world.power_index == 1 and world.fight_power() == load(NEW["mastery"]) and enemy.max_hp == 65 and _prepared(KORMOS_SCENE) == 65
			and is_equal_approx(enemy.damage_scale, 14.1), [world.power_index, enemy.max_hp, enemy.damage_scale])
	await _key(KEY_C)
	await _frames(5)
	enemy = await _first_fighter()
	_check("  C ile eski: ayni ustalik, can 42", world.fight_power() == load(OLD["mastery"]) and enemy.max_hp == 42 and is_equal_approx(enemy.damage_scale, 14.1), [enemy.max_hp, enemy.damage_scale])
	await _key(KEY_C)
	await _frames(5)
