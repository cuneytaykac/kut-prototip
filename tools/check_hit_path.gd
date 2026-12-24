extends "res://tools/check_leap.gd"
## Vuruş duvardan geçmez (HitPath), pencere açmaz: oyuncunun ve düşmanların vuruşları duvara, zemine, basamağa ve çatlak perdeye
## takılır; bugün inen vuruş da inmeye devam eder. godot --headless --fixed-fps 60 --path . res://tools/check_hit_path.tscn

const THICK := 16.0                          ## Perde kadar
const TALL_WALL := 64.0
const SIDE := 7.5                            ## Duvara yaslı oyuncunun ortası
const KORMOS_SIDE := 9.5
const BOAR_SIDE := 20.5

var strikes: int = 0                         ## Çıkan vuruş
var reached: int = 0                         ## Vuruş alanı düşmanın gövdesine değen vuruş: duvar olmasa inerdi
var lost: Array[String] = []                 ## Alanı değdiği hâlde hiçbir vuruşu inmeyen hamle
var _victim: Enemy
var _seen: bool = false


func _run() -> void:
	ground = Node2D.new()
	add_child(ground)
	_box(Rect2(-1000.0, FLOOR, 6000.0, 60.0))
	player = (load(PLAYER) as PackedScene).instantiate() as Player
	ground.add_child(player)
	_listen()
	await _check_open()
	await _check_wall()
	await _check_step_above()
	await _check_axe()
	await _check_boar_through_wall()
	await _check_wave()
	await _check_other_strikes()
	await _check_two_victims()
	await _check_geometry()
	_release_all()
	ground.free()
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	_listen()
	await _check_curtain()
	await _check_props_behind_wall()
	_finish()


func _listen() -> void:
	player.combat.phase_started.connect(func(phase: PlayerCombat.Phase, _move: PlayerCombat.Move, _index: int) -> void:
		if phase == PlayerCombat.Phase.ACTIVE:
			strikes += 1
			_seen = false)


## Vuruş alanı düşmanın gövdesine her değdiğinde sayılır, vuruş başına bir kez
func _physics_process(delta: float) -> void:
	super(delta)
	if is_instance_valid(_victim) and is_instance_valid(player) and not _seen and player.combat.phase == PlayerCombat.Phase.ACTIVE and player.combat.hitbox.overlaps_area(_victim.hurtbox):
		_seen = true
		reached += 1


func _count(victim: Enemy) -> void:
	_victim = victim
	strikes = 0
	reached = 0
	lost.clear()
	victim.max_hp = 999
	victim.hp = 999


## Oyuncuyu yerine koyar, vuruşu yapar, bitmesini bekler. Hamlenin itişi yer değiştirtir: her vuruştan önce yerine döner
func _swing(kind: String, spot: Vector2, facing: float) -> void:
	player.place_at(spot)
	player.facing = facing
	player.dash.refill()
	await _frames(3)
	var before := _victim.hp
	var touched := reached
	match kind:
		"kombo":
			for i in 3:
				await _tap(&"attack", 14)
		"agir":
			Input.action_press(&"attack")
			await _until(func() -> bool: return player.combat.move == PlayerCombat.Move.HEAVY and player.combat.phase == PlayerCombat.Phase.ACTIVE, 90)
			Input.action_release(&"attack")
		"hava":
			await _tap(&"jump", 4)
			await _tap(&"attack")
		"alcak hava":                                # inerken, ayağı yere yakınken
			await _tap(&"jump")
			await _until(func() -> bool: return player.velocity.y > 0.0 and player.global_position.y > spot.y - 12.0, 60)
			await _tap(&"attack")
		"cakis":
			await _tap(&"jump", 8)
			Input.action_press(&"move_down")
			await _tap(&"attack")
			await _until(func() -> bool: return player.combat.move == PlayerCombat.Move.SLAM and player.combat.phase == PlayerCombat.Phase.ACTIVE, 60)
			Input.action_release(&"move_down")
		"dash":
			await _tap(&"dash")
			await _tap(&"attack", 12)
	await _until(func() -> bool: return player.state == Player.State.MOVE and player.is_on_floor() and not player.combat.is_attacking(), 90)
	if reached > touched and _victim.hp == before:
		lost.append(kind)
	player.combat.end(false)
	player.combat.drop_buffer()
	player.combat._rest_timer = 0.0


const ALL: Array[String] = ["kombo", "agir", "hava", "alcak hava", "cakis", "dash"]


# ---------------- Açık yer: bugün inen iner ----------------

func _check_open() -> void:
	var cases := [
		["duz yerde", 24.0, 0.0, 0.0],
		["bir karo yukaridakine", 24.0, 16.0, 0.0],
		["bir karo asagidakine", 24.0, 0.0, 16.0],
		["ic iceyken", 0.0, 0.0, 0.0],
		["sirti duvara yasliyken", 24.0, 0.0, 0.0],
	]
	for one: Array in cases:
		await _fresh(HOME)
		var up: float = one[2]
		var down: float = one[3]
		if up > 0.0:
			_wall(Rect2(HOME + SIDE + 0.5, FLOOR - up, 120.0, up))
		if down > 0.0:
			_wall(Rect2(HOME - 60.0, FLOOR - down, 60.0 + SIDE, down))
		if (one[0] as String).begins_with("sirti"):
			_wall(Rect2(HOME - SIDE - THICK, FLOOR - TALL_WALL, THICK, TALL_WALL))
		await _frames(2)
		var enemy := _enemy(KORMOS, HOME + one[1], FLOOR - up)
		await _frames(3)
		_count(enemy)
		for kind: String in ["kombo", "agir", "hava", "alcak hava", "cakis"]:
			await _swing(kind, Vector2(HOME, FLOOR - down), 1.0)
		_check("%s: alani degen her vurus iner" % one[0], reached >= 7 and lost.is_empty(), "%d vurus, %d degdi, bosa giden %s" % [strikes, reached, lost])


# ---------------- Duvarın ardı ----------------

func _check_wall() -> void:
	for side: float in [1.0, -1.0]:
		await _fresh(HOME)
		var wall := Rect2(HOME + (SIDE if side > 0.0 else -SIDE - THICK), FLOOR - TALL_WALL, THICK, TALL_WALL)
		_wall(wall)
		var enemy := _enemy(KORMOS, HOME + side * (SIDE + THICK + KORMOS_SIDE))
		await _frames(4)
		_count(enemy)
		for i in 2:
			for kind: String in ALL:
				await _swing(kind, Vector2(HOME, FLOOR), side)
		_check("yon %+d: duvarin ardina yasli Kormos'e hicbir vurus inmez" % side, enemy.hp == 999 and strikes >= 14 and reached >= 6, "%d vurus, %d'inin alani degdi" % [strikes, reached])


## Basamağın altından üstündekine: alan başın 9 birim üstüne çıkar, ince basamağı aşar
func _check_step_above() -> void:
	for solid: bool in [false, true]:
		await _fresh(HOME)
		var step := _box(Rect2(HOME - 60.0, FLOOR - 56.0, 120.0, 4.0))
		(step.get_child(0) as CollisionShape2D).one_way_collision = not solid
		made.append(step)
		var enemy := _enemy(KORMOS, HOME + 12.0, FLOOR - 56.0)
		await _frames(4)
		_count(enemy)
		for i in 3:                                  # basamağın içinden geçmeden, başı değecek kadar
			player.place_at(Vector2(HOME, FLOOR - 19.0))
			player.velocity = Vector2(0.0, -30.0)
			await _tap(&"attack", 30)
			await _until(func() -> bool: return player.state == Player.State.MOVE and player.is_on_floor(), 60)
			player.combat.end(false)
		_check("%s altindan ustundekine inmez" % ("zeminin" if solid else "basamagin"), enemy.hp == 999 and reached >= 3, "%d vurus, %d'inin alani degdi" % [strikes, reached])


# ---------------- Düşmanın vuruşu ----------------

## Körmös baltasını kendi hızıyla indirir; oyuncunun kaybettiği can
func _axe_blow(kormos: Kormos, facing: float) -> int:
	player.health.fill()
	player._iframe_timer = 0.0
	kormos.facing = facing
	kormos.scale.x = absf(kormos.scale.x)
	kormos.set_physics_process(true)
	kormos._enter(Kormos.State.RAISE)
	var spot := player.global_position
	await _until(func() -> bool: return kormos.state in [Kormos.State.PULL, Kormos.State.IDLE, Kormos.State.WALK] or not player.health.is_full(), 160)
	kormos.set_physics_process(false)
	var lost := player.health.max_hp - player.health.hp
	player.state = Player.State.MOVE
	player.place_at(spot)
	await _frames(2)
	return lost


func _check_axe() -> void:
	var cases := [
		["acikta", 0.0, 0.0, 0.0, 1],
		["bir karo yukaridan", 0.0, 16.0, 0.0, 1],
		["bir karo asagidan", 0.0, 0.0, 16.0, 1],
		["duvarin ardindan", TALL_WALL, 0.0, 0.0, 0],
	]
	for side: float in [1.0, -1.0]:                  # oyuncu Körmös'ün hangi yanında
		for one: Array in cases:
			await _fresh(HOME, FLOOR, -side)
			var wall: float = one[1]
			var up: float = one[2]
			var down: float = one[3]
			var gap := SIDE + THICK + KORMOS_SIDE if wall > 0.0 else SIDE + KORMOS_SIDE + 6.0
			if wall > 0.0:
				_wall(Rect2(HOME - THICK / 2.0 - side * (SIDE + THICK / 2.0), FLOOR - wall, THICK, wall))
			if up > 0.0:
				_wall(Rect2(minf(HOME - side * (SIDE + 1.0), HOME - side * 140.0), FLOOR - up, 131.5, up))
			if down > 0.0:
				_wall(Rect2(minf(HOME + side * (-SIDE - 1.0), HOME + side * 140.0), FLOOR - down, 148.5, down))
			await _frames(2)
			var kormos := _enemy("res://scenes/trial/steppe_kormos.tscn", HOME - side * gap, FLOOR - up) as Kormos
			player.place_at(Vector2(HOME, FLOOR - down))
			await _frames(4)
			var lost: int = await _axe_blow(kormos, side)
			_check("balta %s, yon %+d: %s" % [one[0], side, "iner" if one[4] else "inmez"], int(lost > 0) == one[4], "%d can" % lost)


## Koşan domuz duvara toslar; ardındaki oyuncuya diş işlemez
func _check_boar_through_wall() -> void:
	for walled: bool in [false, true]:
		await _fresh(HOME, FLOOR, 1.0)
		if walled:
			_wall(Rect2(HOME + SIDE, FLOOR - TALL_WALL, THICK, TALL_WALL))
		var boar := _enemy(BOAR, HOME + 140.0) as Boar
		await _frames(4)
		player.health.fill()
		boar.set_physics_process(true)
		boar._face(-1.0)
		boar._enter(Boar.State.HOLD)
		boar._enter(Boar.State.RUN)
		var nearest := INF
		for i in 60:
			nearest = minf(nearest, absf(boar.global_position.x - player.global_position.x))
			await _frames(1)
		var lost := player.health.max_hp - player.health.hp
		_check("domuz %s" % ("duvarin ardindakine vuramaz" if walled else "aciktakine vurur"), (lost == 0) == walled and (not walled or nearest < 46.0), "%d can, en yakin %.0f" % [lost, nearest])


func _check_wave() -> void:
	for walled: bool in [false, true]:
		await _fresh(HOME)
		if walled:
			_wall(Rect2(HOME + SIDE, FLOOR - TALL_WALL, THICK, TALL_WALL))
		await _frames(2)
		player.health.fill()
		var wave := ShockWave.new()
		wave.direction = -1.0
		wave.position = Vector2(HOME + 80.0, FLOOR)
		ground.add_child(wave)
		made.append(wave)
		await _frames(40)
		_check("sok dalgasi %s" % ("duvarda soner" if walled else "aciktakine deger"), player.health.is_full() == walled)


## Ana oyunun öteki vuruşları ince bir duvarın ardından: kurdun ısırığı, orman ruhunun yere vuruşu, domuzun demir parçaları
func _check_other_strikes() -> void:
	const THIN := 4.0
	for walled: bool in [false, true]:
		var tail := "duvarin ardina gecmez" if walled else "aciktakine iner"
		var right := HOME + SIDE + THIN              # duvarın öbür yüzü
		for path: String in ["res://scenes/mist_wolf.tscn", "res://scenes/forest_spirit.tscn"]:
			await _fresh(HOME)
			if walled:
				_wall(Rect2(HOME + SIDE, FLOOR - TALL_WALL, THIN, TALL_WALL))
			var beast := (load(path) as PackedScene).instantiate() as Node2D
			beast.position = Vector2(right + (12.5 if beast is MistWolf else 24.5), FLOOR)
			ground.add_child(beast)
			beast.set_physics_process(false)
			made.append(beast)
			await _frames(4)
			player.health.fill()
			if beast is MistWolf:
				(beast as MistWolf).damage_overlapping((beast as MistWolf).bite, 1)
			else:
				(beast as ForestSpirit)._damage_area((beast as ForestSpirit).slam_area, 1, 0)
			_check("%s %s" % ["isirik" if beast is MistWolf else "orman ruhunun yere vurusu", tail], player.health.is_full() == walled)
		await _fresh(HOME - 300.0)
		if walled:
			_wall(Rect2(HOME + SIDE, FLOOR - TALL_WALL, THIN, TALL_WALL))
		var victim := _enemy(KORMOS, HOME - 2.5)
		var boar := _enemy(BOAR, right + BOAR_SIDE) as Boar
		await _frames(4)
		boar._break_iron()
		_check("domuzun demir parcalari %s" % tail, (victim.hp == 99) == walled, victim.hp)


## Aynı savuruşun alanında biri açıkta, biri duvarın ardında
func _check_two_victims() -> void:
	await _fresh(HOME)
	_wall(Rect2(HOME + SIDE, FLOOR - TALL_WALL, THICK, TALL_WALL))
	var hidden := _enemy(KORMOS, HOME + SIDE + THICK + KORMOS_SIDE)
	var near := _enemy(KORMOS, HOME - 4.0)
	await _frames(4)
	_count(hidden)
	near.hp = 999
	await _swing("agir", Vector2(HOME, FLOOR), 1.0)
	_check("ayni savurusta aciktaki yer, duvarin ardindaki yemez", hidden.hp == 999 and near.hp < 999, "%d, %d" % [hidden.hp, near.hp])


# ---------------- Bütün yerler ----------------

const SWORD: Array[Rect2] = [                ## Kombo 1-3, ağır, hava, çakış: ayağa göre, sağa bakarken
	Rect2(4, -25, 24, 18), Rect2(4, -19, 24, 14), Rect2(3, -27, 32, 22), Rect2(3, -37, 32, 36), Rect2(2, -39, 36, 32), Rect2(-19, -16, 48, 16)]
const AXE: Array[Rect2] = [Rect2(0, -45, 40, 45)]


## Alanlardan biri hedefe değiyorsa sayar: [değen, yolu kapalı olan]
func _tally(counts: Array[int], striker: Rect2, target: Rect2, foot: Vector2, areas: Array[Rect2], facing: float) -> void:
	for area: Rect2 in areas:
		var box := Rect2(foot.x + (area.position.x if facing > 0.0 else -area.end.x), foot.y + area.position.y, area.size.x, area.size.y)
		if box.intersects(target):
			counts[0] += 1
			counts[1] += int(not HitPath.is_clear(player.get_world_2d(), striker, target))
			return


## Binlerce duruş: açıkta her zaman açık, duvarın iki yanında her zaman kapalı
func _check_geometry() -> void:
	var space := player.get_world_2d()
	var size := Vector2(14.0, 30.0)
	var body := func(x: float, y: float) -> Rect2: return Rect2(x - size.x / 2.0, y - size.y, size.x, size.y)
	var target := func(x: float, y: float) -> Rect2: return Rect2(x - 11.0, y - 38.0, 22.0, 38.0)
	await _fresh(HOME - 500.0)
	await _frames(2)
	var tried := 0
	var closed := 0
	for x in range(-60, 61):
		for up in range(0, 60, 4):                   # havadaki oyuncu
			tried += 1
			closed += int(not HitPath.is_clear(space, body.call(HOME, FLOOR - up), target.call(HOME + x, FLOOR)))
			closed += int(not HitPath.is_clear(space, target.call(HOME + x, FLOOR), body.call(HOME, FLOOR - up)))
	_check("duz yerde %d durusun hepsi acik" % tried, closed == 0, closed)
	for step: float in [16.0, 32.0, 48.0]:           # sağ yan bir, iki, üç karo yüksek
		await _fresh(HOME - 500.0)
		_wall(Rect2(HOME, FLOOR - step, 200.0, step))
		await _frames(2)
		var counts: Array[int] = [0, 0]
		for low in range(0, 60, 2):
			for high in range(0, 60, 2):
				for up in range(0, 64, 4):           # oyuncu havada olabilir
					var below := Vector2(HOME - SIDE - low, FLOOR - up)
					var above := Vector2(HOME + high, FLOOR - step - up)
					_tally(counts, body.call(below.x, below.y), target.call(HOME + high, FLOOR - step), below, SWORD, 1.0)
					_tally(counts, body.call(above.x, above.y), target.call(HOME - KORMOS_SIDE - low, FLOOR), above, SWORD, -1.0)
					_tally(counts, target.call(HOME + high, FLOOR - step), body.call(below.x, below.y), Vector2(HOME + high, FLOOR - step), AXE, -1.0)
					_tally(counts, target.call(HOME - KORMOS_SIDE - low, FLOOR), body.call(above.x, above.y), Vector2(HOME - KORMOS_SIDE - low, FLOOR), AXE, 1.0)
		_check("%d birimlik kenarda alani degen %d durusun hepsi iner" % [step, counts[0]], counts[0] > 500 and counts[1] == 0, "%d kesildi" % counts[1])
	await _fresh(HOME - 500.0)
	_wall(Rect2(HOME, FLOOR - TALL_WALL, THICK, TALL_WALL))
	await _frames(2)
	tried = 0
	var opened := 0
	for left in range(0, 30, 2):
		for right in range(0, 30, 2):
			for up in range(0, 24, 4):
				tried += 1
				opened += int(HitPath.is_clear(space, body.call(HOME - SIDE - left, FLOOR - up), target.call(HOME + THICK + KORMOS_SIDE + 1.5 + right, FLOOR)))
				opened += int(HitPath.is_clear(space, target.call(HOME + THICK + KORMOS_SIDE + 1.5 + right, FLOOR), body.call(HOME - SIDE - left, FLOOR - up)))
	_check("duvarin iki yaninda %d durusun hepsi kapali" % tried, opened == 0, opened)


# ---------------- Gerçek odadaki çatlak perde ----------------

const CURTAIN := Vector2(664.0, 208.0)       ## 1. oda, 16 x 64

func _open_curtain_room() -> Enemy:
	_release_all()
	await _quiet_room(0)
	for enemy: Enemy in _living():
		enemy.queue_free()
	player.combat.end(false)
	player.combat.drop_buffer()
	player.combat._rest_timer = 0.0
	player.health.fill()
	await _frames(4)
	var kormos := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
	kormos.max_hp = 999
	kormos.position = CURTAIN + Vector2(8.0 + KORMOS_SIDE, 0.0)
	world.fight.add_child(kormos)
	kormos.set_physics_process(false)
	await _frames(4)
	_count(kormos)
	return kormos


func _curtain() -> CrackedWall:
	return get_tree().get_first_node_in_group(CrackedWall.GROUP) as CrackedWall


func _check_curtain() -> void:
	var spot := CURTAIN - Vector2(8.0 + SIDE, 0.0)
	var kormos: Enemy = await _open_curtain_room()
	for i in 4:
		for kind: String in ["kombo", "hava", "alcak hava", "dash"]:
			await _swing(kind, spot, 1.0)
	_check("perdenin ardinda yasli Kormos: kombo, hava, dash, cani eksilmez", kormos.hp == 999 and strikes >= 20 and reached >= 6, "%d vurus, %d'inin alani degdi" % [strikes, reached])
	_check("  perde yerinde", _curtain() != null and _curtain().is_whole)
	var taken: int = await _axe_blow(kormos as Kormos, -1.0)
	_check("  baltasi perdenin ardindaki oyuncuya inmez", taken == 0, taken)
	_check("  gokten perdenin ardina cakilan da degmez", not _fall_beside(kormos))
	for kind: String in ["agir", "cakis"]:
		kormos = await _open_curtain_room()
		await _swing(kind, spot, 1.0)
		var curtain := _curtain()
		_check("%s perdeyi kirar, ayni savurus ardindakine iner" % kind, (curtain == null or not curtain.is_whole) and kormos.hp < 999, "%d can" % (999 - kormos.hp))
	kormos = await _open_curtain_room()
	await _swing("agir", spot, 1.0)
	kormos.hp = 999
	kormos.global_position = CURTAIN + Vector2(8.0 + KORMOS_SIDE, 0.0)
	await _frames(3)
	await _swing("kombo", spot, 1.0)
	_check("  perde yikilinca kombo da gecer", kormos.hp < 999, 999 - kormos.hp)
	player.place_at(spot)
	kormos.global_position = CURTAIN + Vector2(8.0 + KORMOS_SIDE, 0.0)
	await _frames(3)
	_check("  gokten cakilan da deger", _fall_beside(kormos))


## Çakılanın (SlamEntrance) halkası oyuncuya değer mi; halkanın ortası perdenin yeri
func _fall_beside(kormos: Enemy) -> bool:
	player.health.fill()
	player._iframe_timer = 0.0
	var entrance := (world.entrances.values()[0] as PackedScene).instantiate() as SlamEntrance
	entrance.fight = world.fight
	entrance._hit_player(kormos, CURTAIN, false)
	entrance.free()
	return not player.health.is_full()


## Kırılan eşya da duvarın ardından kırılmaz
func _check_props_behind_wall() -> void:
	await _quiet_room(0)
	for enemy: Enemy in _living():
		enemy.queue_free()
	await _frames(4)
	var thing := world.smash.watch.whole().filter(func(one: Node2D) -> bool: return one is Breakable)[0] as Breakable
	var box := thing.box()
	var foot := thing.global_position
	for walled: bool in [true, false]:
		var wall: StaticBody2D = null
		if walled:
			ground = world._room
			wall = _box(Rect2(box.position.x - 4.0, foot.y - 80.0, 4.0, 80.0))
			await _frames(2)
		player.place_at(Vector2(box.position.x - 4.0 - SIDE, foot.y))
		player.facing = 1.0
		await _frames(3)
		await _tap(&"attack", 30)
		await _tap(&"attack", 30)
		if walled:
			_check("duvarin ardindaki esya kirilmaz", thing.is_whole)
			wall.free()
			await _frames(2)
		else:
			_check("  duvar yokken kirilir", not is_instance_valid(thing) or not thing.is_whole)
