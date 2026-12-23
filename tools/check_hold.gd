extends "res://tools/check_chain.gd"
## Ağır vuruşun yeni kuralının denetimi (pencere açmaz): süre, basışın çıkardığı vuruş bitince işler. Zincir açık ve kapalıyken.
## godot --headless --fixed-fps 60 --path . res://tools/check_hold.tscn   (APPDATA yolunda kut_demo olmalı)

const HEAVY := PlayerCombat.Move.HEAVY
const LATEST := 1.3                  ## Hangi anda basılırsa basılsın ağır vuruş en geç bu kadar sonra başlar (sn)


func _play() -> void:
	await _open_room()
	_check("test odasinda yeni kural acik baslar", hold.is_on() and hold.text == "Ağır vuruş: yeni  [F9]", hold.text)
	await _key(KEY_F9)
	_check("F9 eskiye doner, veri dosyasi degismez", not player.combat.hold.after_strike and hold.rules.after_strike and hold.text == "Ağır vuruş: eski  [F9]", hold.text)
	await _key(KEY_F9)
	_check("F9 yeniye doner, zincire dokunmaz", player.combat.hold.after_strike and switch.is_on())
	for new: bool in [true, false]:
		for chain: bool in [true, false]:
			print("--- agir vurus %s, zincir %s ---" % ["yeni" if new else "eski", "acik" if chain else "kapali"])
			hold.set_on(new)
			switch.set_on(chain)
			await _check_time(new)
			await _check_short(new)
			await _check_breaks(new)
			if new:
				await _check_walk()
			await _check_never_stuck()
	var world := (load(GAME) as PackedScene).instantiate()
	var plain := (world as GameWorld).player_scene.instantiate()
	var rules := (plain.get_node("Combat") as PlayerCombat).hold
	_check("ana oyunda yeni kural, data/player_hold.tres dosyasindan", rules.after_strike and rules.resource_path == "res://data/player_hold.tres", rules.resource_path)
	plain.free()
	world.free()
	_finish()


func _clip() -> StringName:
	return player.visual.clip.clip_name


func _charging() -> bool:
	return player.combat.is_charging() and player.state == Player.State.MOVE


## Basılı tutulan 1., 2. ve 3. vuruş: ağır vuruş ne zaman başlar, arada ne görünür
func _check_time(new: bool) -> void:
	for index in 3:
		await _fresh()
		for i in index:
			await _strike_once()
		strikes.clear()
		_press(&"attack")
		await _until(func() -> bool: return strikes.size() == 1)
		var pressed := ticks
		var ended := 0
		var early := 0                       # vuruş sürerken görünen hazırlık karesi
		var idle := 0                        # vuruş bitti, hazırlık görünmüyor
		var windup := {}
		while strikes.size() == 1 and ticks - pressed < 120:
			var over := not player.combat.is_attacking()
			if over and ended == 0:
				ended = ticks
			if _clip() == &"heavy_windup":
				windup[player.visual.frame] = true
				early += int(not over)
			elif over and ticks > ended:     # görüntü fizikten bir kare sonra yenilenir
				idle += 1
			await _frames(1)
		var from := ended if new else pressed
		var wait := (ticks - from) / float(FPS)
		var wanted := player.combat.hold.time if new or index < 2 else 0.48   # eskisinde 3. vuruşun kendisi (0,45) daha uzun
		_check("%d. vurus basili: agir vurus %s %d ms sonra" % [index + 1, "vurus bittikten" if new else "basistan", roundi(wanted * 1000.0)],
				strikes.size() == 2 and strikes[1]["move"] == HEAVY and absf(wait - wanted) <= 0.035, roundi(wait * 1000.0))
		if new:
			_check("  hazirlik vurus bitince baslar, bos bekleme yok, dort karesi gorunur", early == 0 and idle == 0 and windup.keys() == [0, 1, 2, 3], [early, idle, windup.keys()])


## Kısa basış ağır vuruş çıkarmaz; hazırlanırken bırakılınca da çıkmaz
func _check_short(new: bool) -> void:
	for time: float in [0.08, 0.15, 0.25, 0.32] if new else [0.08, 0.15, 0.32]:
		await _fresh()
		var seen := false
		_press(&"attack")
		for i in 70:
			if i == roundi(time * FPS):
				_release(&"attack")
			seen = seen or _clip() == &"heavy_windup"
			await _frames(1)
		_check("%d ms basis: yalniz ilk vurus" % roundi(time * 1000.0), strikes.size() == 1 and (not seen or time > 0.26), [strikes.size(), seen])


## Hazırlık: önceden basılı yönde yürünür; yeni yön, dash, parry, zıplama ve darbe bozar
func _check_breaks(new: bool) -> void:
	await _fresh(830.0)
	_press(&"move_right")
	await _frames(4)
	_press(&"attack")
	await _until(_charging)
	var from := player.global_position.x
	await _until(func() -> bool: return strikes.back()["move"] == HEAVY)
	_check("hazirlanirken basili yonde yurunur, agir vurus yine cikar", player.global_position.x - from > 3.0, "%.1f" % (player.global_position.x - from))
	for how: StringName in [&"move_left", &"dash", &"parry", &"jump", &"darbe"]:
		await _fresh()
		_press(&"attack")
		await _until(_charging)
		await _frames(6 if new else 0)       # eskisinde hazırlığın yalnız sonu serbesttir
		if how == &"darbe":
			player.take_damage(1, player.global_position.x + 10.0)
		else:
			_press(how)
		await _frames(3)
		var broke := not player.combat.is_charging()
		await _wait(1.0)
		_check("hazirlik bozulur: %s; tus basili kalsa da agir vurus cikmaz" % how, broke and strikes.size() == 1, [broke, strikes.size()])


## Yürürken hazırlık: koşu sürer, duruş sona kalır; yön bırakılınca hemen başlar; duvara karşı da öyle. Bir kez başlayınca bozulmaz
func _check_walk() -> void:
	for part: String in ["yururken", "yuruyup durunca", "duvara karsi"]:
		await _fresh(BLOCK_FACE - HALF - 0.5 if part == "duvara karsi" else 830.0)
		_press(&"move_right")
		await _frames(5)
		_press(&"attack")
		await _until(_charging)
		var began := ticks
		var slid := 0.0
		var order: Array[StringName] = []
		var before := player.global_position.x
		var glow := 1.0                      # Kor'un en parlak hâli
		var painted := 0.0                   # gövdeye binen renk: hiç olmamalı
		while player.state == Player.State.MOVE and ticks - began < 60:
			if part == "yuruyup durunca" and ticks - began == 9:
				_release(&"move_right")
			await _frames(1)
			if player.state != Player.State.MOVE:
				break
			if order.is_empty() or order.back() != _clip():
				order.append(_clip())
			glow = maxf(glow, player.visual.layer_node(&"ember").modulate.r)
			var overlay: Variant = player.visual._material.get_shader_parameter(&"overlay_amount")
			painted = maxf(painted, overlay if overlay != null else 0.0)
			if _clip() == &"heavy_windup":
				slid += absf(player.global_position.x - before)
			before = player.global_position.x
		var wait := (ticks - began) / float(FPS)
		var ran := order.has(&"run")
		_check("hazirlik %s: %s, kayma az, agir vurus ayni anda" % [part, "once kosu, sonra durus" if part != "duvara karsi" else "durus hemen"],
				order.back() == &"heavy_windup" and order.count(&"heavy_windup") == 1 and not order.has(&"idle") and ran == (part != "duvara karsi") and slid < 8.0
				and player.combat.move == HEAVY and absf(wait - player.combat.hold.time) <= 0.035, [order, "%.1f" % slid, roundi(wait * 1000.0)])
		if part != "duvara karsi":
			_check("  baslarken yalniz Kor kizisir, govde boyanmaz", glow > 2.0 and painted == 0.0, [snappedf(glow, 0.1), painted])
			await _wait(0.2)
			_check("  Kor kendi rengine doner", player.visual.layer_node(&"ember").modulate == Color.WHITE, player.visual.layer_node(&"ember").modulate)


## Vuruşun hemen çıkamadığı bir anda basılıp tutulan tuş: ağır vuruş sonunda çıkar, bir kez
func _check_never_stuck() -> void:
	var cases := {
		"bosa parry penceresi": [&"parry", [1, 6, 12]],
		"dash": [&"dash", [0, 3, 6, 9]],
		"3. vurusun icinde": [&"ucuncu", [0, 6, 12, 18, 24]],
		"agir vurusun toparlanmasi": [&"agir", [0, 6, 12, 17]],
		"agir vurustan yuruyup cikinca": [&"agir yuru", [4, 10]],
		"karsilamanin donmasi": [&"karsila", [1, 6]],
		"darbe": [&"darbe", [1, 8, 14]],
	}
	for label: String in cases:
		var worst := 0.0
		var good := 0
		var late: Array = cases[label][1]
		for wait: int in late:
			await _fresh()
			match cases[label][0]:
				&"parry", &"dash":
					await _tap(cases[label][0])
				&"ucuncu":
					for i in 2:
						await _strike_once()
					await _tap(&"attack")
					await _until(func() -> bool: return player.combat._index == 2 and player.combat.phase == PlayerCombat.Phase.STARTUP)
				&"agir", &"agir yuru":
					await _heavy()
					if cases[label][0] == &"agir yuru":
						_press(&"move_right")
						await _frames(2)
						_release(&"move_right")
				&"karsila":
					await _tap(&"parry")
					var enemy := _stand(player.global_position.x + 30.0)
					await _frames(1)
					var hit := HitData.create(1, -1.0, 0.0, enemy.global_position.x)
					hit.attacker = enemy
					player.hurtbox.receive_hit(hit)
				&"darbe":
					player.take_damage(1, player.global_position.x + 10.0)
					await _frames(3)
					await _until(player.is_on_floor)
			await _frames(wait)
			strikes.clear()
			_press(&"attack")
			var at := clock
			var heavies := func() -> int: return strikes.filter(func(s: Dictionary) -> bool: return s["move"] == HEAVY).size()
			while heavies.call() == 0 and clock - at < 3.0:
				await _frames(1)
			worst = maxf(worst, clock - at)
			await _wait(1.2)
			good += int(heavies.call() == 1)
			_release(&"attack")
		_check("basili tutulan tus asili kalmaz: %s" % label, good == late.size() and worst <= LATEST, "%d/%d, en gec %.2f sn" % [good, late.size(), worst])
