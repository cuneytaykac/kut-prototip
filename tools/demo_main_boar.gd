extends "res://tools/demo_gameplay.gd"
## Ana oyunda Kül Domuzu'nun iki karşılaşması (2. ve 3. odanın son düzlüğü). Oyuncu gerçek tuşlarla oynar.
## Film: tools/film_gizli.ps1. Çalıştırma koşulu demo_gameplay.gd ile aynı.
## Başsız: `-- olc` iki karşılaşmanın süresi ve darbesi, `-- bolum` ilk odadan boss'a yürüyüp dövüşerek gider.

const FIELD_X := 660.0                           ## İki odada da son düzlüğün önündeki blokun üstü
const RUNS := 20
const REACH := 44.0
const AXE_FALL := 0.6                            ## Körmös'ün hamlesinde baltanın inişi
const LEADS: Dictionary[String, float] = {"parry": 0.08, "dash": 0.1, "zipla": 0.2}

var _slack: float = 0.0                          ## Basışın sapması (sn, standart sapma)
var _lead: float = 0.08
var _limit: float = 60.0
var _from: float = 690.0                         ## Bunun solundaki düşmana bakmaz (son düzlük)
var _range: float = 400.0


func _process(_delta: float) -> void:
	_elapsed += 1
	if _elapsed > _limit * FPS:
		print("TAKILDI: süre doldu, %s, x %s" % [game.loader.level_id(game.current_index), player.global_position])
		get_tree().quit(1)


func _play() -> void:
	Meta.run_count = 0
	Meta.carried_sparks = 0
	Meta.flags = {"intro_seen": true}
	var args := OS.get_cmdline_user_args()
	game = (load(GAME) as PackedScene).instantiate() as GameWorld
	game.start_level = 0 if "bolum" in args else 1
	add_child(game)
	player = game.player
	player.health.changed.connect(_on_health_changed)
	if "olc" in args:
		_limit = 3000.0
		await _measure()
	elif "bolum" in args:
		_limit = 300.0
		_from = -INF
		_range = 170.0
		await _walk_chapter()
	else:
		await _film()
	get_tree().quit()


func _film() -> void:
	player.parry.clashed.connect(func(_at: Vector2, _facing: float, _feel: ParrySettings) -> void: _stage("CARPMA"))
	for index: int in [1, 2]:
		if index == 2:
			game.load_level(game.main_order[index])
		player.place_at(Vector2(FIELD_X if index == 1 else FIELD_X + 12.0, 208.0 if index == 1 else 224.0))
		player.camera.reset_smoothing()
		var shade := _first(CorruptionShade)         # yolda kesilmiş sayılır
		shade.take_hit(HitData.create(99, 1.0, 0.0, shade.global_position.x))
		_watch()
		_stage("oda %d" % (index + 1))
		await _wait(0.4)
		_lead = LEADS["parry"]
		await _walk_until(&"move_right", func() -> bool: return _notices())
		await _clear("parry")
		await _wait(0.6)
	print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])


func _notices() -> bool:
	for enemy: Enemy in _near():
		var boar := enemy as Boar
		if boar and boar.state != Boar.State.IDLE:
			return true
	return false


func _watch() -> void:
	for enemy: Enemy in _near():
		var boar := enemy as Boar
		if boar:
			boar.state_changed.connect(func(s: Boar.State) -> void: _stage("    domuz %s x %d can %d" % [Boar.State.keys()[s], boar.position.x, boar.hp]))
		var kormos := enemy as Kormos
		if kormos:
			kormos.state_changed.connect(func(s: Kormos.State) -> void: _stage("    Kormos %s x %d can %d" % [Kormos.State.keys()[s], kormos.position.x, kormos.hp]))


# ---------------- Ölçüm ----------------

func _measure() -> void:
	for index: int in [1, 2]:
		for way: String in ["parry", "dash", "zipla", "dalan"]:
			for slack: float in ([0.0, 0.04, 0.07] if way == "parry" else [0.0]):
				var seconds := 0.0
				var hurts := 0
				var worst := 0
				var close := 0
				var lost := 0
				var low := INF
				var high := -INF
				for i in RUNS:
					_slack = slack
					game.killed_iids.clear()
					game.load_level(game.main_order[index])
					player.health.fill()
					player.corruption.set_value(0)
					player.place_at(Vector2(FIELD_X if index == 1 else FIELD_X + 12.0, 208.0 if index == 1 else 224.0))
					player.state = Player.State.MOVE
					_new_lead(way)
					await _frames(5 + randi() % 20)
					var kormos: Kormos = null
					for enemy: Enemy in _near():
						if enemy is Kormos:
							kormos = enemy as Kormos
					var broke := [0]
					if kormos:
						kormos.hurtbox.hit_received.connect(func(hit: HitData) -> void: broke[0] = maxi(broke[0], int(hit.crushing and hit.damage == 1)))
					_hurts = 0
					var began := _elapsed
					await _walk_until(&"move_right", func() -> bool: return player.global_position.x > 705.0)
					while not _near().is_empty() and (_elapsed - began) / float(FPS) < 60.0:
						if player.health.hp < 2:
							player.health.fill()
						for enemy: Enemy in _near():
							low = minf(low, enemy.global_position.x - (20.0 if enemy is Boar else 9.0))
							high = maxf(high, enemy.global_position.x + (20.0 if enemy is Boar else 9.0))
						await _step(way)
					_release_all()
					seconds += (_elapsed - began) / float(FPS)
					hurts += _hurts
					worst = maxi(worst, _hurts)
					lost += int(_hurts >= 5)
					close += broke[0]
					await _wait(0.5)
				print("%d. oda, %s%s: ortalama %.1f sn, darbe %.2f (en cok %d), 5+ darbe %d/%d, govdeler x %.0f..%.0f%s" % [index + 1, way, " (sapma %d ms)" % int(slack * 1000.0) if way == "parry" else "",
						seconds / RUNS, hurts / float(RUNS), worst, lost, RUNS, low, high, ", parca Kormos'e degdi %d/%d" % [close, RUNS] if index == 2 else ""])


# ---------------- Bölümü baştan sona yürümek ----------------

func _walk_chapter() -> void:
	var fills := 0
	while game.current_index != game.main_order.back():
		var room := game.current_index
		_stage(game.loader.level_id(room))
		while game.current_index == room:
			if player.health.hp < 2:
				player.health.fill()
				fills += 1
			if not _near().is_empty() and (player.global_position.y > 230.0 or not player.is_on_floor()):   # blokun üstündeyken önce iner
				await _step("parry")
				continue
			_press(&"move_right")
			await _frames(1)
			if player.is_on_wall() and player.is_on_floor():
				await _jump(0.3)
	_release_all()
	await _wait(0.5)
	_stage("boss odasi")
	print("SONUC: boss odasina varildi, %.1f sn, %d darbe, can %d kez dolduruldu, oldurulen %d" % [_elapsed / float(FPS), _hurts, fills, game.killed_iids.size()])


# ---------------- Dövüş ----------------

## Bakılan alandaki canlı düşmanlar, en yakını başta
func _near() -> Array[Enemy]:
	var found: Array[Enemy] = []
	for item: Variant in game._room_enemies:
		if not is_instance_valid(item):
			continue
		var enemy := item as Enemy
		var away := (enemy.global_position - player.global_position).abs()
		if not enemy.dead and enemy.global_position.x > _from and away.x < _range and away.y < 40.0:
			found.append(enemy)
	found.sort_custom(func(a: Enemy, b: Enemy) -> bool: return absf(a.global_position.x - player.global_position.x) < absf(b.global_position.x - player.global_position.x))
	return found


## Vuruşunun değmesine kalan süre
func _due(enemy: Enemy) -> float:
	var gap := enemy.global_position.x - player.global_position.x
	var boar := enemy as Boar
	if boar and gap * boar.facing < 0.0:
		var path := maxf(absf(gap) - 30.0, 0.0) / 380.0
		match boar.state:
			Boar.State.PAW:
				return boar._timer + 0.15 + path
			Boar.State.HOLD:
				return boar._timer + path
			Boar.State.RUN:
				return path
	var kormos := enemy as Kormos
	if kormos and gap * kormos.facing < 0.0 and absf(gap) < 50.0 and (kormos.state == Kormos.State.RAISE or kormos.state == Kormos.State.HOLD):
		return AXE_FALL - kormos._swing_time()
	return INF


func _new_lead(way: String) -> void:
	_lead = maxf(LEADS.get(way, 0.0) + randfn(0.0, _slack), 0.0)


## Bir adım: vuruş geliyorsa `way` ile karşılar, yoksa en yakına vurur. "dalan" hiç savunmaz
func _step(way: String) -> void:
	var enemies := _near()
	if enemies.is_empty():
		await _frames(1)
		return
	var threat := enemies[0]
	for enemy: Enemy in enemies:
		if _due(enemy) < _due(threat):
			threat = enemy
	var left := _due(threat) if way != "dalan" else INF
	if left <= _lead:
		await _answer(way, threat)
		_new_lead(way)
	elif left < 0.45:
		_release_all()
		await _face(threat)
		await _frames(1)
	else:
		var prey := enemies[0]
		for enemy: Enemy in enemies:                 # sersem ya da açıkta olan önce
			if enemy is Boar and (enemy as Boar).state in [Boar.State.STAGGER, Boar.State.PANT]:
				prey = enemy
		if prey is CorruptionShade and absf(prey.global_position.x - player.global_position.x) < 70.0:
			await _shade_step(prey as CorruptionShade)
		else:
			await _hunt(prey)


func _answer(way: String, threat: Enemy) -> void:
	_release_all()
	await _face(threat)
	match way:
		"parry":
			await _tap(&"parry")
			await _wait(0.05)
			await _until(func() -> bool: return not player.parry.frozen)
		"dash":
			await _dash_toward(_toward(threat))
		"zipla":
			_press(&"jump")
			await _wait(0.1)
			await _until(player.is_on_floor)
			_release(&"jump")


func _hunt(prey: Enemy) -> void:
	if absf(prey.global_position.x - player.global_position.x) > REACH:
		_press(_toward(prey))
		await _frames(1)
		if player.is_on_wall() and player.is_on_floor():
			await _jump(0.3)
		return
	_release_all()
	await _face(prey)
	await _strike()


func _face(enemy: Enemy) -> void:
	if signf(enemy.global_position.x - player.global_position.x) != player.facing:
		await _hold(_toward(enemy), 0.03)


func _toward(enemy: Enemy) -> StringName:
	return &"move_right" if enemy.global_position.x > player.global_position.x else &"move_left"


func _clear(way: String) -> void:
	while not _near().is_empty():
		await _step(way)
	_release_all()
