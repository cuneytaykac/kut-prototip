extends "res://tools/check_awareness.gd"
## Körmös'ün diz boyu basamağı (KneeStep), pencere açmaz: savaştayken iner, çömelip çıkar; hasarsız, kırıntılı, basınca hemen vurmadan.
## 48 birimi ne iner ne çıkar; devriyede yerinde kalır; ana oyunda yoktur.
## godot --headless --fixed-fps 60 --path . res://tools/check_knee_step.tscn

const KNEE := 32.0
const TOP := FLOOR - KNEE
const LIP := 480.0                           ## Basamağın kenarı; çukur solunda


## Bir iniş ya da çıkışta kare kare görülen
class Trip:
	var states: Array[Kormos.State] = []     ## Girdikleri, sırayla
	var at: Dictionary[Kormos.State, float] = {}   ## İlk giriş (sn)
	var crouch_time := 0.0
	var frames: Dictionary[Kormos.State, Array] = {}   ## [duruş, kare]
	var highest := INF                       ## Ayağının en yüksek yeri
	var hits := 0
	var hit_at := -1.0
	var rested := 0.0                        ## Kenarda, inmeden önce en uzun duruşu
	var overhang := 0.0                      ## Yürürken ortası kenarı en çok bu kadar geçti
	var crumbs := 0
	var ash := 0
	var trod := 0
	var steps: Array[float] = []             ## Basışta çalan sesin düzeyi (dB)
	var spot: Vector2                        ## Bastığı yer


func _run() -> void:
	seed(1)
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	await _flat_room()
	await _check_down()
	await _check_up()
	await _check_both_ways()
	await _check_limits()
	await _check_struck_midway()
	await _check_patrol_stays()
	await _check_new_home()
	await _check_pair()
	await _check_real_pits()
	_check_main_has_none()
	_finish()


## Körmös `x`te, `top` yüksekliğinde; çukurun iki yanında `deep` derinliğinde basamak
func _pit(x: float, top: float, deep: float = KNEE, wide: float = 160.0) -> Kormos:
	var kormos := (await _stage([KORMOS], [Vector2(x, top)]))[0] as Kormos
	_block(Rect2(LIP, FLOOR - deep, 200.0, deep))
	_block(Rect2(LIP - wide - 200.0, FLOOR - deep, 200.0, deep))
	kormos.position = Vector2(x, top)
	await _frames(2)
	kormos.position = Vector2(x, top)
	_turn(kormos, -1.0)
	return kormos


## Savaşı başlatır; `time` saniye izler, `until` olunca bitirir
func _follow(kormos: Kormos, time: float, until: Kormos.State = Kormos.State.RAISE) -> Trip:
	var trip := Trip.new()
	var still := 0.0
	var step_in := func(_enemy: Enemy) -> void: trip.trod += 1
	world.fight.trod.connect(step_in)
	var sound := world.smash.watch.sounds.sounds[SmashSounds.CHIP]
	var hear := func(_variant: int, _pitch: float, db: float) -> void: trip.steps.append(db)
	sound.played.connect(hear)
	await _rouse(kormos)
	for i in roundi(time * 60.0):
		await _frames(1)
		var now := (i + 1) / 60.0
		if trip.states.is_empty() or trip.states[-1] != kormos.state:
			trip.states.append(kormos.state)
			if not trip.at.has(kormos.state):
				trip.at[kormos.state] = now
		if not trip.frames.has(kormos.state):
			trip.frames[kormos.state] = []
		var shown := _pose(kormos)
		if not shown in trip.frames[kormos.state]:
			trip.frames[kormos.state].append(shown)
		trip.crouch_time += 1.0 / 60.0 if kormos.state == Kormos.State.CROUCH else 0.0
		trip.highest = minf(trip.highest, kormos.position.y)
		if kormos.state == Kormos.State.WALK and absf(kormos.position.y - TOP) < 0.5:
			trip.overhang = maxf(trip.overhang, LIP - kormos.position.x if kormos.position.x < LIP else 0.0)
		if kormos.state == Kormos.State.TREAD:
			trip.spot = kormos.position if trip.spot == Vector2.ZERO else trip.spot
			trip.crumbs = maxi(trip.crumbs, world.smash.watch.crumbs._grains.size())
			trip.ash = maxi(trip.ash, kormos.visual.ash._grains.size())
		still = still + 1.0 / 60.0 if kormos.state == Kormos.State.IDLE and not trip.at.has(Kormos.State.HOP) else 0.0
		trip.rested = maxf(trip.rested, still)
		if player.health.hp < player.health.max_hp:
			trip.hits += 1
			trip.hit_at = now if trip.hit_at < 0.0 else trip.hit_at
			player.health.fill()
		if kormos.state == until and trip.at.has(Kormos.State.TREAD):
			break
	world.fight.trod.disconnect(step_in)
	sound.played.disconnect(hear)
	return trip


func _rouse(kormos: Kormos) -> void:
	for i in 30:
		if kormos.awareness.is_fighting():
			return
		kormos.awareness.wake()
		await _frames(1)


## Görünen duruş ve karesi
func _pose(kormos: Kormos) -> Array:
	for figure: Node2D in kormos.visual.get_node(^"Figure").get_children():
		if figure.visible:
			return [String(figure.name), (figure.get_child(0) as Sprite2D).frame]
	return []


func _names(states: Array[Kormos.State]) -> Array:
	return states.map(func(state: Kormos.State) -> String: return Kormos.State.keys()[state])


## Basınca en az step_cooldown sonra kalkar balta; ondan önce darbe yok
func _waits(kormos: Kormos, trip: Trip) -> bool:
	var tread: float = trip.at.get(Kormos.State.TREAD, INF)
	return trip.at.get(Kormos.State.RAISE, -1.0) - tread >= kormos._data.step_cooldown - 0.02 and trip.hits == 0


func _check_down() -> void:
	var kormos := await _pit(LIP + 60.0, TOP)
	player.place_at(Vector2(LIP - 70.0, FLOOR))
	var trip := await _follow(kormos, 4.0)
	_check("cukurdaki oyuncuya iner", absf(kormos.position.y - FLOOR) < 0.5 and trip.at.has(Kormos.State.HOP) and not trip.at.has(Kormos.State.CROUCH), _names(trip.states))
	_check("  kenarda beklemez, boslukta yurumez", trip.rested < 0.1 and trip.overhang < 3.0, [trip.rested, trip.overhang])
	_check("  kenardan kopar, bacagi uzanir, basinca dizleri bukulur", trip.frames.get(Kormos.State.HOP, []) == [["Walk", kormos.visual.step_poses.rise_frame], ["Walk", kormos.visual.step_poses.fall_frame]] and trip.frames.get(Kormos.State.TREAD, []).size() == 4, [trip.frames.get(Kormos.State.HOP), trip.frames.get(Kormos.State.TREAD)])
	_check("  basinca kul ve kirinti kalkar, bir kez", trip.crumbs >= 16 and trip.ash >= 9 and trip.trod == 1, [trip.crumbs, trip.ash, trip.trod])
	_check("  basinca kirinti sesi, bir kez ve kisik", trip.steps == ([world.smash.watch.sounds.rules.tread_db] as Array[float]) and trip.steps[0] <= -9.0, trip.steps)
	_check("  inerken vurmaz, basinca en az 0,35 sn bekler", _waits(kormos, trip), [trip.at, trip.hits])


func _check_up() -> void:
	var kormos := await _pit(LIP - 60.0, FLOOR)
	player.place_at(Vector2(LIP - 160.0 - 90.0, TOP))
	var trip := await _follow(kormos, 4.0)
	var frames: Array = trip.frames.get(Kormos.State.CROUCH, [])
	_check("basamagin ustundeki oyuncuya cikar", absf(kormos.position.y - TOP) < 0.5 and trip.states.count(Kormos.State.CROUCH) == 1 and trip.trod == 1, _names(trip.states))
	_check("  once 0,22 sn comelir: dizler giderek bukulur", absf(trip.crouch_time - kormos._data.step_crouch_time) < 0.02 and frames == [["Reel", 24], ["Reel", 23], ["Reel", 9]], [trip.crouch_time, frames])
	_check("  cikarken dizi kalkik, inerken bacagi uzanir", trip.frames.get(Kormos.State.HOP, []) == [["Walk", kormos.visual.step_poses.rise_frame], ["Walk", kormos.visual.step_poses.fall_frame]], trip.frames.get(Kormos.State.HOP))
	_check("  basamagi 3-8 birim asar, govdesi ustune iner", TOP - trip.highest >= 3.0 and TOP - trip.highest <= 8.0 and trip.spot.x <= LIP - 160.0 - 2.0, [TOP - trip.highest, trip.spot])
	_check("  basinca hemen vurmaz", _waits(kormos, trip), [trip.at, trip.hits])
	kormos = await _pit(LIP - 9.5, FLOOR)        # basamağa dayanmış
	player.place_at(Vector2(LIP + 90.0, TOP))
	trip = await _follow(kormos, 4.0)
	_check("  dibindeyken de cikar", absf(kormos.position.y - TOP) < 0.5 and trip.states.count(Kormos.State.CROUCH) == 1 and trip.spot.x >= LIP, [trip.spot, _names(trip.states)])


## Oyuncu çukurun bir içinde bir üstünde: peşinden gelir, yerinde zıplayıp durmaz
func _check_both_ways() -> void:
	var kormos := await _pit(LIP + 60.0, TOP)
	kormos.attack_gate = func(_enemy: Enemy, _lead: float) -> bool: return false
	var levels: Array[float] = []
	var hops := 0
	var was := Kormos.State.IDLE
	for spot: Vector2 in [Vector2(LIP - 80.0, FLOOR), Vector2(LIP + 90.0, TOP), Vector2(LIP - 80.0, FLOOR), Vector2(LIP - 230.0, TOP)]:
		player.place_at(spot)
		await _rouse(kormos)
		for i in 240:
			await _frames(1)
			hops += int(kormos.state == Kormos.State.HOP and was != Kormos.State.HOP)
			was = kormos.state
		levels.append(kormos.position.y)
	var wanted: Array[float] = [FLOOR, TOP, FLOOR, TOP]
	_check("oyuncu cukura girip ciktikca pesinden gelir", range(4).all(func(i: int) -> bool: return absf(levels[i] - wanted[i]) < 0.5) and hops == 4, [levels, hops])


func _check_limits() -> void:
	for deep: float in [48.0, 64.0]:
		var kormos := await _pit(LIP + 60.0, FLOOR - deep, deep)
		player.place_at(Vector2(LIP - 70.0, FLOOR))
		var trip := await _follow(kormos, 4.0)
		_check("%.0f birimlik basamaktan inmez, kenarinda bekler" % deep, absf(kormos.position.y - (FLOOR - deep)) < 0.5 and not trip.at.has(Kormos.State.HOP) and not trip.at.has(Kormos.State.RAISE) and trip.hits == 0, _names(trip.states))
		kormos = await _pit(LIP - 60.0, FLOOR, deep)
		player.place_at(Vector2(LIP + 90.0, FLOOR - deep))
		trip = await _follow(kormos, 4.0)
		_check("  cikmaz da", absf(kormos.position.y - FLOOR) < 0.5 and not trip.at.has(Kormos.State.CROUCH), _names(trip.states))
	for part: Array in [["ustu basik", Rect2(LIP - 20.0, TOP - 58.0, 120.0, 20.0)], ["ardi duvar", Rect2(LIP + 14.0, TOP - 90.0, 20.0, 90.0)]]:
		var kormos := await _pit(LIP - 60.0, FLOOR)
		_block(part[1])
		await _frames(2)
		player.place_at(Vector2(LIP + 6.0 if part[0] == "ardi duvar" else LIP + 90.0, TOP))
		kormos.attack_gate = func(_enemy: Enemy, _lead: float) -> bool: return false
		var trip := await _follow(kormos, 3.0)
		_check("  %s basamaga sicramaz" % part[0], absf(kormos.position.y - FLOOR) < 0.5 and not trip.at.has(Kormos.State.CROUCH), _names(trip.states))
	for inside: float in [6.0, 16.0, 24.0]:
		var near := await _pit(LIP - 60.0, FLOOR)
		player.place_at(Vector2(LIP + inside, TOP))
		var close := await _follow(near, 2.5)
		_check("kenardan %.0f birim icerdekine asagidan vurur, once cikmaz" % inside, close.hits > 0 and close.at.get(Kormos.State.RAISE, INF) < close.at.get(Kormos.State.CROUCH, INF), [close.hits, _names(close.states)])


## Çömelirken yediği üçüncü vuruş onu yine düşürür; havada da
func _check_struck_midway() -> void:
	for moment: Kormos.State in [Kormos.State.CROUCH, Kormos.State.HOP]:
		var kormos := await _pit(LIP - 60.0, FLOOR)
		player.place_at(Vector2(LIP + 90.0, TOP))
		await _rouse(kormos)
		await _until(func() -> bool: return kormos.state == moment, 240)
		await _frames(4)
		kormos.take_hit(HitData.create(1, -1.0, 200.0, player.global_position.x))
		await _frames(1)
		var fell := kormos.state == Kormos.State.STAGGER
		await _frames(2)
		var landed := await _until(func() -> bool: return kormos.is_on_floor(), 40)
		_check("%s agir vurus yiyince sersemler, yere duser" % ("comelirken" if moment == Kormos.State.CROUCH else "sicrarken"), fell and landed, Kormos.State.keys()[kormos.state])


## Devriyede ne iner ne çıkar: 40 sn
func _check_patrol_stays() -> void:
	for part: Array in [["basamagin ustunde", LIP + 40.0, TOP], ["cukurda", LIP - 50.0, FLOOR]]:
		var kormos := await _pit(part[1], part[2], KNEE, 100.0)
		player.collision_layer = 0
		kormos.awareness._patrol._resting = 0.3
		var places: Array[float] = []
		var left := 0
		for i in 2400:
			await _frames(1)
			places.append(kormos.position.x)
			left += int(absf(kormos.position.y - float(part[2])) > 0.5 or kormos.state > Kormos.State.WALK)
		player.collision_layer = 2
		_check("devriyede %s kalir, gezer" % part[0], left == 0 and places.max() - places.min() > 30.0, [left, places.min(), places.max()])


## Çukura inip oyuncuyu yitirirse devriyesi artık oradadır: eski yerine dönmek için duvara dayanmaz
func _check_new_home() -> void:
	var kormos := await _pit(LIP + 60.0, TOP)
	player.place_at(Vector2(LIP - 70.0, FLOOR))
	var trip := await _follow(kormos, 4.0, Kormos.State.IDLE)
	_check("indigi yer yeni devriyesidir", absf(kormos.awareness._patrol.center - trip.spot.x) < 3.0 and trip.spot.x < LIP, [kormos.awareness._patrol.center, trip.spot])


## İki Körmös de iner; üst üste binmezler, ikisi de vurur
func _check_pair() -> void:
	var pair := await _stage([KORMOS, KORMOS], [Vector2(LIP + 50.0, TOP), Vector2(LIP + 100.0, TOP)])
	_block(Rect2(LIP, TOP, 200.0, KNEE))
	_block(Rect2(LIP - 392.0, TOP, 200.0, KNEE))
	for i in 2:
		pair[i].position = Vector2(LIP + 50.0 + i * 50.0, TOP)
	await _frames(2)
	for i in 2:
		pair[i].position = Vector2(LIP + 50.0 + i * 50.0, TOP)
	player.place_at(Vector2(LIP - 96.0, FLOOR))
	for enemy: Enemy in pair:
		await _rouse(enemy as Kormos)
	var stacked := 0
	var longest := 0
	var struck: Dictionary[int, bool] = {}
	for i in 600:
		await _frames(1)
		player.health.fill()
		stacked = stacked + 1 if pair[0].position.distance_to(pair[1].position) < 12.0 else 0
		longest = maxi(longest, stacked)
		for enemy: Enemy in pair:
			if (enemy as Kormos).state == Kormos.State.STRIKE:
				struck[enemy.get_instance_id()] = true
	_check("iki Kormos de iner, ikisi de vurur; ic ice durmazlar", struck.size() == 2 and longest < 40, "%d vurdu, en cok %d kare ic ice" % [struck.size(), longest])


## Odalardaki diz boyu çukurlar: ortasında dinlenen vurulur (eskiden 1. odada kenarda bekliyordu)
func _check_real_pits() -> void:
	for part: Array in [[0, Vector2(232.0, FLOOR), "1. oda, ilk cukur"], [1, Vector2(384.0, FLOOR), "2. oda, derenin basamaginin dibi"]]:
		await _open_room(part[0])
		player.place_at(part[1])
		var first := -1.0
		for i in 600:
			await _frames(1)
			if player.health.hp < player.health.max_hp:
				first = (i + 1) / 60.0
				break
		_check("%s: dinlenen vurulur" % part[2], first > 0.0, first)


func _check_main_has_none() -> void:
	var plain := load("res://data/enemies/kormos.tres") as KormosStats
	var figure := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	_check("eski bolumde basamak yok: yuksekligi 0, durusu var ama kullanilmaz", plain.step_height == 0.0 and figure.stats == plain and (figure.get_node(^"Visual") as KormosVisual).step_poses != null)
	figure.free()
