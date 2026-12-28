extends "res://tools/check_steppe.gd"
## Kül Bozkırı denemesinin dövüşü, pencere açmaz: yerinde duranlar, bir kez gelenler, iki geliş biçimi, Okçu Körmös ve oku, saldırı sırası, diziliş, balta izi, tuşlar.
## godot --headless --fixed-fps 60 --path . res://tools/check_steppe_fight.tscn

const SLAM := 0
const MOUNTAIN := 1
const FLAT := "Flat"                     ## Denetimin eklediği dümdüz, düşmansız oda


func _run() -> void:
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	await _check_waiting()
	await _check_first_room()
	await _check_landing_spot()
	await _check_slam()
	await _check_slam_escape()
	await _check_shock()
	await _check_boar()
	await _check_creek()
	await _check_climb()
	await _check_climber()
	await _check_off_screen()
	await _check_slam_mark()
	await _check_archer()
	await _check_shot_figure()
	await _check_arrow()
	await _check_queue()
	await _check_ranks()
	await _check_axe_trail()
	await _check_choices()
	_finish()


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _frames(1)
	Input.action_release(action)


func _slam() -> SlamEntrance:
	for node: Node in world.fight.get_children():
		if node is SlamEntrance and not node.is_queued_for_deletion():
			return node as SlamEntrance
	return null


func _of(type: Script) -> Array[Enemy]:
	return _living().filter(func(enemy: Enemy) -> bool: return is_instance_of(enemy, type))


## 1. odada çizgiyi geçirir: üç kişi gelir. İlk Körmös ölmüş olur
func _cross_line(entrance: int, tempo: int = 0) -> void:
	await _open_room(0, entrance, tempo)
	_kill(_living()[0])
	player.place_at(Vector2(500.0, FLOOR))
	await _until(func() -> bool: return world.fight.coming() > 0, 10)


## Dümdüz oda: okçunun ölçüleri burada alınır
func _flat_room() -> void:
	var levels := world.loader.levels
	if not world.fights.has(FLAT):
		var flat := levels[0].duplicate(true)
		flat["identifier"] = FLAT
		for layer: Dictionary in flat["layerInstances"]:
			if layer["__identifier"] == "Collision":
				var width := int(layer["__cWid"])
				var cells: Array = layer["intGridCsv"]
				for i in cells.size():
					cells[i] = int(i / width >= 15 or i % width == 0 or i % width == width - 1)
			else:
				layer["entityInstances"] = (layer["entityInstances"] as Array).filter(func(entity: Dictionary) -> bool: return entity["__identifier"] in ["PlayerStart", "Exit"])
		levels.append(flat)
		world.fights[FLAT] = RoomFightPlan.new()
		world.loader.room_looks[FLAT] = world.loader.room_looks[world.loader.level_id(0)]
	await _quiet_room(levels.size() - 1)


# ---------------- Yerinde duranlar ----------------

func _check_waiting() -> void:
	await _open_room(0)
	var first := _living()[0] as Kormos
	_check("1. oda: tek Kormos, 42 can, parry tepkisi 0,8", _living().size() == 1 and first.hp == 42 and first.visual.parry_reel and is_equal_approx(first.parry_stagger, 0.8))
	var places: Array[float] = []
	for i in 600:
		await _frames(1)
		places.append(first.position.x)
	_check("  gormeden yerinin cevresinde gezer, basamagindan inmez", places.max() - places.min() > 40.0 and places.min() > 280.0 and places.max() < 376.0 and is_equal_approx(first.position.y, 208.0), [places.min(), places.max()])
	# 28 Aralık: odanın baltalısı artık yeni (KormosYeni); fark edince önce savunur (onaylı davranış, check_kormos_yeni ve check_gecis sınar).
	# Burada sınanan yürüyüş, irkilme payı ve hendek: savunmasız hâliyle, eşikler aynı
	first.guard = null
	first.position.x = 370.0
	player.place_at(Vector2(310.0, 208.0))
	await _until(func() -> bool: return first.awareness.state == EnemyAwareness.State.NOTICE, 10)
	var wait := await _wait_until(func() -> bool: return first.velocity.x == -85.0, 60)
	_check("  gorunce once irkilir, 0,3 sn sonra 85 ile yurur", absf(wait - 0.3) < 0.04, wait)
	player.place_at(Vector2(232.0, FLOOR))
	var hp := player.health.hp
	var trod := await _wait_until(func() -> bool: return first.state == Kormos.State.TREAD, 120)
	_check("  diz boyu hendege iner", trod < 1.9 and absf(first.position.y - FLOOR) < 1.0 and player.health.hp == hp, [trod, first.position])
	var raised := await _wait_until(func() -> bool: return first.state == Kormos.State.RAISE, 120)
	_check("  inince hemen vurmaz: en az 0,35 sn", raised >= 0.33 and raised < 1.5, raised)
	_kill(first)
	player.place_at(Vector2(START, 208.0))
	await _frames(900)
	_check("  15 sn beklese de kimse gelmez, dovus bitmez", world.fight.coming() == 0 and _living().is_empty() and not world.fight.is_over)


# ---------------- Dağdan inenler ----------------

func _check_first_room() -> void:
	await _open_room(0, MOUNTAIN)
	player.place_at(Vector2(480.0, FLOOR))
	await _frames(10)
	_check("cizgiden once kimse gelmez", world.fight.coming() == 0)
	var calls: Array[int] = []
	world.fight.wave_came.connect(calls.append)
	player.place_at(Vector2(500.0, FLOOR))
	await _frames(3)
	_check("  cizgiyi gecince uc tane yolda, sahnede degil", world.fight.coming() == 3 and _living().size() == 1, world.fight.coming())
	var hp := player.health.hp
	var arrivals: Array = await _wait_arrivals(_living(), 1)
	_check("  dagdan inis 0,7 sn", absf(arrivals[0] - 0.68) < 0.06, arrivals[0])
	var landed := _living()[1] as Kormos
	_check("  iner inmez baltasi sapli, soker", landed.state == Kormos.State.PULL and landed.visual.attack_figure.visible and landed.hp == 42)
	arrivals[1].append_array((await _wait_arrivals(_living(), 2))[1])
	_check("  onde ve arkada, 56-150 arasi", _in_range(arrivals[1]) and signf(arrivals[1][0]) != signf(arrivals[1][1]), arrivals[1])
	_check("  gelirken vurmaz", player.health.hp == hp)
	for enemy: Enemy in _living():
		_kill(enemy)
	player.place_at(Vector2(START, 208.0))
	await _frames(30)
	player.place_at(Vector2(500.0, FLOOR))
	await _frames(200)
	_check("  bir kez gelir: donup yine gecse de", calls == ([1] as Array[int]) and _living().is_empty() and world.fight.coming() == 0, calls)
	await _win()
	_check("  hepsi gelip olunce dovus biter", world.fight.is_over)
	await _open_room(0, MOUNTAIN)
	player.place_at(Vector2(500.0, FLOOR))
	await _frames(3)
	player.place_at(_exit())
	_check("  dovus surerken de gecilir", await _until(func() -> bool: return world.current_index == 1, 10))


## İnecekleri yere koşan oyuncunun üstüne inmezler
func _check_landing_spot() -> void:
	await _cross_line(MOUNTAIN)
	player.place_at(Vector2(470.0, FLOOR))   # dash taşa varmasın: sıçrayış olur
	await _frames(18)
	Input.action_press(&"move_right")
	await _frames(12)
	Input.action_press(&"dash")
	await _frames(1)
	Input.action_release(&"dash")
	var arrivals: Array = await _wait_arrivals([], 3)
	Input.action_release(&"move_right")
	_check("inecegi yere kosana 56'dan yakin inmez", _in_range(arrivals[1]), arrivals[1])


# ---------------- Çakılanlar ----------------

func _call_slam() -> SlamEntrance:
	await _cross_line(SLAM)
	return _slam()


func _check_slam() -> void:
	var slam := await _call_slam()
	var first := slam._falls[0].enemy as Kormos
	_check("cakilanlar: uc tane yolda, ilki 0,55 sn sonra", world.fight.coming() == 3 and absf(first.falling_in - 0.55) < 0.03, first.falling_in)
	var starts := slam._falls.map(func(fall: MountainEntrance.Fall) -> float: return (fall.enemy as Kormos).falling_in)
	_check("  inisler birbirinden en az 0,4 sn", starts[1] - starts[0] >= 0.39 and starts[2] - starts[1] >= 0.39, starts)
	_check("  oyuncunun ustune", absf(first.position.x - player.global_position.x) < 1.0)
	Input.action_press(&"move_right")
	await _frames(12)
	_check("  yururken izler", absf(first.position.x - player.global_position.x) < 4.0, first.position.x - player.global_position.x)
	await _until(func() -> bool: return first.falling_in <= 0.29, 30)
	var locked := first.position.x
	var hp := player.health.hp
	await _until(func() -> bool: return first.is_inside_tree(), 30)
	_check("  son 0,3 sn'de yer kilitli", is_equal_approx(first.position.x, locked) and player.global_position.x > locked + 22.0, player.global_position.x - locked)
	await _frames(3)
	Input.action_release(&"move_right")
	_check("  yuruyup cikan kurtulur", player.health.hp == hp)
	_check("  inince duraksama, baltasi sapli", first.state == Kormos.State.PULL and first.visual.attack_figure.visible)
	var arrivals: Array = await _wait_arrivals(_living(), 2)
	_check("  otekiler uzaga, 90-150", arrivals[1].size() == 2 and arrivals[1].all(func(gap: float) -> bool: return absf(gap) >= 86.0 and absf(gap) <= 154.0), arrivals[1])
	var pulled := _living()[-1] as Kormos
	_check("  0,3 sn'de soker, yurur", await _until(func() -> bool: return pulled.state != Kormos.State.PULL, 24))
	await _call_slam()
	await _frames(6)
	var orphans := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	world.load_room(0)
	await _frames(4)
	_check("  gelirken oda degisirse artik kalmaz", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) < orphans, orphans)


## Duran 1 can kaybeder; dash, parry kurtarır; parry'de geri seker ve 0,8 sn sersemler
func _check_slam_escape() -> void:
	for action: StringName in [&"", &"dash", &"parry"]:
		var slam := await _call_slam()
		var first := slam._falls[0].enemy as Kormos
		var hp := player.health.hp
		await _until(func() -> bool: return first.falling_in <= 0.1, 60)
		if action != &"":
			await _tap(action)
		await _until(func() -> bool: return first.is_inside_tree(), 30)
		var ticks := 0
		await _frames(4 if action == &"parry" else 12)
		if action == &"parry":
			_check("  parry: can gitmez, Kormos geri seker ve sersemler", player.health.hp == hp and first.state == Kormos.State.STAGGER, first.state)
			var from := first.position.x
			var far := 0.0                       # sonraki Çakılan onu geri itebilir: en uzağı sayılır
			while first.state == Kormos.State.STAGGER and ticks < 120:
				ticks += int(Engine.time_scale > 0.0)
				await _frames(1)
				far = maxf(far, absf(first.position.x - from))
			_check("    0,8 sn", absf(ticks / 60.0 - 0.8) < 0.08 and far > 4.0, "%.2f sn, %.0f birim" % [ticks / 60.0, far])
		elif action == &"dash":
			_check("  dash kurtarir", player.health.hp == hp)
		else:
			_check("  duran 1 can kaybeder", player.health.hp == hp - 1, hp - player.health.hp)


## İniş yakındakileri iter ve sersemletir, can almaz; uzaktakine dokunmaz
func _check_shock() -> void:
	await _open_room(0, SLAM)
	var first := _living()[0] as Kormos
	player.place_at(Vector2(500.0, FLOOR))
	await _until(func() -> bool: return _slam() != null, 10)
	var faller := _slam()._falls[0].enemy as Kormos
	await _until(func() -> bool: return faller.falling_in <= 0.03, 60)
	first.position = Vector2(faller.position.x + 20.0, FLOOR)
	var from := first.position.x
	var hp := first.hp
	await _until(func() -> bool: return faller.is_inside_tree(), 10)
	var ticks := 0
	while first.state != Kormos.State.STAGGER and ticks < 5:
		ticks += 1
		await _frames(1)
	_check("  yakindaki Kormos sersemler, cani eksilmez", first.state == Kormos.State.STAGGER and first.hp == hp)
	await _frames(24)
	_check("    20 birim itilir", absf(first.position.x - from - 20.0) < 5.0, first.position.x - from)


# ---------------- Odalar ----------------

## Perdeyi geçince sağdan koşarak: perdenin önünde duran, onu aşmadan görmez
func _check_boar() -> void:
	for entrance in 2:
		await _cross_line(entrance)
		await _until(func() -> bool: return world.fight.coming() == 0, 200)
		_kill(_living()[0])
		player.place_at(Vector2(648.0, 208.0))
		await _frames(5)
		_check("1. oda, gelis %d: perdeyi gecmeden domuz gelmez" % (entrance + 1), _of(Boar).is_empty() and world.fight.coming() == 0)
		player.health.fill()
		player.place_at(Vector2(682.0, 208.0))
		Input.action_press(&"move_right")
		await _until(func() -> bool: return not _of(Boar).is_empty(), 20)
		Input.action_release(&"move_right")
		var boar := _of(Boar)[0] as Boar if not _of(Boar).is_empty() else null
		_check("  sagdan domuz dalar, 80 can", boar != null and boar.hp == 80 and boar.entering and boar.position.x > _camera_corner().x + VIEW.x and absf(boar.position.y - FLOOR) < 1.0, boar.position if boar else Vector2.ZERO)
		player.place_at(Vector2(720.0, FLOOR))
		_check("    gorununce kosuya hazirlanir", boar != null and await _until(func() -> bool: return not boar.entering and boar.hit_in() < INF, 120), boar.position.x if boar else 0.0)


func _check_creek() -> void:
	await _open_room(1, SLAM)
	var archers := _of(KormosArcher)
	_check("2. oda: derede iki Kormos, 42 can; iki Okcu, 20 can", _of(Kormos).size() == 2 and archers.size() == 2 and _living().all(func(enemy: Enemy) -> bool: return enemy.hp == (42 if enemy is Kormos else 20)) and _of(Kormos).all(func(enemy: Enemy) -> bool: return absf(enemy.position.y - FLOOR) < 1.0))
	var heights := [160.0, 176.0]
	_check("  Okcunun biri derenin ustundeki basamakta, oteki karsi kiyida", range(2).all(func(i: int) -> bool: return absf(archers[i].position.y - heights[i]) < 1.0), archers.map(func(enemy: Enemy) -> Vector2: return enemy.position))
	player.place_at(Vector2(200.0, FLOOR))
	var drew := 0
	for tick in 150:
		player.health.fill()
		await _frames(1)
		drew += archers.filter(func(enemy: Enemy) -> bool: return (enemy as KormosArcher).state > KormosArcher.State.WALK).size()
	_check("  derenin basindayken Okcular yerinde, atmaz", drew == 0 and range(2).all(func(i: int) -> bool: return absf(archers[i].position.y - heights[i]) < 1.0), drew)
	player.place_at(Vector2(340.0, FLOOR))
	var shots := [0]
	var turned := [true]                     # devriyede yüzü rastgele yandadır; atarken oyuncuya dönük olmalı
	world.fight.loosed.connect(func(arrow: Arrow) -> void:
		shots[0] += int(arrow.way.y > 0.0)
		var from := archers.filter(func(enemy: Enemy) -> bool: return is_instance_valid(enemy) and absf(enemy.position.x - arrow.position.x) < 50.0)
		turned.append([arrow.position, player.global_position, archers.map(func(enemy: Enemy) -> Array: return [enemy.position, (enemy as KormosArcher).facing])])
		turned[0] = turned[0] and from.size() == 1 and (from[0] as KormosArcher).facing == signf(player.global_position.x - from[0].position.x))
	for tick in 360:
		player.health.fill()
		await _frames(1)
	_check("    atarken oyuncuya bakar (devriyede yuzu rastgele yanda)", shots[0] > 0 and turned[0], turned)
	_check("  derenin ortasindakine basamaktaki asagi atar, inmez", shots[0] > 0 and is_equal_approx(archers[0].position.y, heights[0]), shots)
	player.place_at(Vector2(690.0, 176.0))
	await _frames(4)
	_check("  dort dusman sahadayken yenisi gelmez", world.fight.coming() == 0 and _living().size() == 4)
	(_of(Kormos)[0] as Kormos).guard = null      # 28 Aralık: savunan yeni baltalı bu vuruşu geri çevirir; burada sınanan dalga kuralı
	_kill(_of(Kormos)[0])
	_check("  biri olunce tek Cakilan", await _until(func() -> bool: return world.fight.coming() == 1, 10))
	var before := _living()
	await _wait_arrivals(before, 1)
	var fresh := _living().filter(func(enemy: Enemy) -> bool: return not enemy in before)
	_check("    kiyiya iner", fresh.size() == 1 and absf((fresh[0] as Enemy).position.y - 176.0) < 1.0, fresh.map(func(enemy: Enemy) -> Vector2: return enemy.position))


## Yüksek oda: herkes kendi katında durur, tepeye gelen tepeye iner; altta bırakılan düşman tepedeki dövüşü tutmaz
func _check_climb() -> void:
	for entrance in 2:
		await _open_room(2, entrance)
		await _frames(120)
		_check("3. oda, gelis %d: iki Okcu, iki Kormos kendi basamaginda" % (entrance + 1), _of(KormosArcher).size() == 2 and _of(Kormos).size() == 2 and _living().all(func(enemy: Enemy) -> bool: return absf(enemy.position.y - enemy.spawn_position.y) < 1.0 and absf(enemy.position.x - enemy.spawn_position.x) < 56.0), _living().map(func(enemy: Enemy) -> Vector2: return enemy.position))
		var low := _of(KormosArcher).filter(func(enemy: Enemy) -> bool: return enemy.position.y > 400.0)[0] as KormosArcher
		player.place_at(Vector2(104.0, 448.0))
		await _until(func() -> bool: return low.awareness.sees, 400)
		_check("  ilk tastayken Okcu gorunce gerer", await _wait_state(low, KormosArcher.State.DRAW, 60) <= 12)
		player.health.fill()
		var top := _living().filter(func(enemy: Enemy) -> bool: return enemy.position.y < 150.0)
		player.place_at(Vector2(816.0, 384.0))
		await _frames(20)
		_check("  tepede tek Kormos var; bacanin dibindeyken kimse inmez", top.size() == 1 and top[0] is Kormos and world.fight.coming() == 0, top)
		player.place_at(Vector2(816.0, 300.0))             # önce bacanın içinde havada: ayağı yerden kesilsin
		await _frames(3)
		player.place_at(Vector2(816.0, 96.0))
		await _frames(3)
		var in_air := not player.is_on_floor() and world.fight.coming() == 0
		_check("  bacadan cikan havadayken de inmez; kapaga basinca uc tane, altta uc dusman kalmisken", in_air and await _until(func() -> bool: return world.fight.coming() == 3, 40) and player.is_on_floor() and _living().size() == 4, [in_air, _living().size()])
		var before := _living()
		await _wait_arrivals(before, 3)
		var fresh := _living().filter(func(enemy: Enemy) -> bool: return not enemy in before)
		_check("    tepeye iner, alttaki kata degil", fresh.size() == 3 and fresh.all(func(enemy: Enemy) -> bool: return absf(enemy.position.y - 144.0) < 1.0 and enemy.position.x >= 576.0), fresh.map(func(enemy: Enemy) -> Vector2: return enemy.position))
		await _win()
		_check("  hepsi olunce biter", world.fight.is_over)


func _fourth_archer() -> KormosArcher:
	return _of(KormosArcher).filter(func(enemy: Enemy) -> bool: return absf(enemy.position.x - 604.0) < 50.0 and absf(enemy.position.y - 256.0) < 1.0).pop_front() as KormosArcher


func _stone_at(x: float) -> Breakable:
	for thing: Node2D in world.smash.watch.whole():
		if thing is Breakable and absf(thing.position.x - x) < 4.0 and thing.position.y == 256.0:
			return thing as Breakable
	return null


## Tırmanan, ikinci basamağa geçince bıraktığı basamağa bir Okçu çakılır: oradaki taşı ezer, dizinden doğrulur, yukarı atar
func _check_climber() -> void:
	for entrance in 2:
		await _open_room(2, entrance)
		for enemy: Enemy in _living():
			_kill(enemy)
		var coming := 0
		for spot: Vector2 in [Vector2(680, 384), Vector2(712, 320), Vector2(632, 256)]:
			player.place_at(spot)
			for i in 40:
				await _frames(1)
				coming += world.fight.coming()
		_check("tirmanis, gelis %d: ana zeminde, sahanlikta, ilk basamakta kimse gelmez" % (entrance + 1), coming == 0 and _stone_at(605.0) != null)
		var blows: Array[Blow] = []
		world.smash.watch.broke.connect(func(_thing: Node2D, blow: Blow) -> void: blows.append(blow))
		player.place_at(Vector2(486.0, 256.0))
		_check("  ikinci basamaga gecince biri yolda", await _until(func() -> bool: return world.fight.coming() == 1, 3))
		var whole := _stone_at(605.0) != null
		var fell := await _wait_until(func() -> bool: return world.fight.coming() == 0, 60)
		var archer := _fourth_archer()
		_check("  0,55-0,7 sn sonra birakilan basamakta", archer != null and fell > 0.5 and fell < 0.72, fell)
		if archer == null:
			return
		_check("  altindaki catlak tas onun inisiyle kirilir", whole and _stone_at(605.0) == null and blows.size() == 1 and blows[0].kind == Blow.Kind.FALL, blows.size())
		# Yeni Okçu'nun atışında diz çökme karesi yok: iniş, darbe klibinin basış karesidir (ArcherVisualYeni.rise)
		var knelt: int = (archer.visual.hurt_figure.get_node(^"Body") as Sprite2D).frame
		_check("    diz cokmus iner", archer.state == KormosArcher.State.LAND and archer.visual.hurt_figure.visible and knelt == ArcherVisualYeni.LAND_CROUCH, knelt)
		var rose := await _wait_until(func() -> bool: return archer.state != KormosArcher.State.LAND, 40)
		_check("    0,3 sn'de dogrulur (cakilisin 0,05 sn'lik duraklamasi ayri), beklemeden gerer", rose < 0.39 and await _wait_until(func() -> bool: return archer.state == KormosArcher.State.DRAW, 20) < 0.3, rose)
		player.place_at(Vector2(434.0, 192.0))
		var ways: Array[Vector2] = []
		world.fight.loosed.connect(func(arrow: Arrow) -> void: ways.append(arrow.way))
		var hp := player.health.hp
		await _until(func() -> bool: return player.health.hp < hp, 300)
		_check("  ucuncu basamakta duran, asagidan gelen okla vurulur", player.health.hp == hp - 1 and not ways.is_empty() and ways[-1].y < -0.2, ways)
		_kill(archer)
		player.place_at(Vector2(632.0, 256.0))
		await _frames(30)
		player.place_at(Vector2(486.0, 256.0))
		await _frames(60)
		_check("  bir kez gelir", world.fight.coming() == 0 and _living().is_empty())
	for parries: bool in [false, true]:
		await _open_room(2, SLAM)
		for enemy: Enemy in _living():
			_kill(enemy)
		player.place_at(Vector2(486.0, 256.0))
		await _until(func() -> bool: return world.fight.coming() == 1, 3)
		var hp := player.health.hp
		player.place_at(Vector2(596.0, 256.0))
		var fall := _slam()._falls[0]
		await _until(func() -> bool: return fall.enemy.falling_in <= 0.1, 60)
		if parries:
			await _tap(&"parry")
		await _until(func() -> bool: return world.fight.coming() == 0, 30)
		await _frames(4 if parries else 12)      # darbe, inişin duraklamasından sonraki karede işler
		var archer := _fourth_archer()
		if parries:
			_check("  ustune inerken parry: can gitmez, Okcu sersemler", player.health.hp == hp and archer.state == KormosArcher.State.HURT and archer.open_left() > 0.7, [player.health.hp, archer.open_left()])
		else:
			_check("  geri donen, inisin altinda kalirsa 1 can", player.health.hp == hp - 1, player.health.hp)


## Okçu ekranda görünmüyorsa germez; gererken ekranın dışında kalırsa kilitlenince yayı indirir, ok atmaz
func _check_off_screen() -> void:
	await _open_room(2, SLAM)
	for enemy: Enemy in _living():
		_kill(enemy)
	player.place_at(Vector2(486.0, 256.0))
	await _until(func() -> bool: return _fourth_archer() != null, 60)
	var archer := _fourth_archer()
	var shots := [0]
	world.fight.loosed.connect(func(_arrow: Arrow) -> void: shots[0] += 1)
	await _until(func() -> bool: return archer.state == KormosArcher.State.DRAW, 60)
	await _frames(12)
	var low := Vector2(604.0, 500.0)                 # aynı hizada, bir ekran aşağıda
	archer.position = low
	world._room.add_child(_ledge(low))
	await _until(func() -> bool: return archer.state != KormosArcher.State.DRAW, 60)
	_check("gererken ekranin altinda kalan Okcu kilitlenince yayi indirir", archer.state != KormosArcher.State.DRAW and archer.aim.is_locked and shots[0] == 0, KormosArcher.State.keys()[archer.state])
	var drew := 0
	for i in 180:
		await _frames(1)
		drew += int(archer.state == KormosArcher.State.DRAW)
	_check("  orada hic germez, ok cikmaz", drew == 0 and shots[0] == 0, [drew, shots[0]])


## Gökten çakılan yeri çatlatır: oyuncunun çakışıyla aynı çatlak, daha geniş. Dağdan süzülüp inen çatlatmaz
func _check_slam_mark() -> void:
	for entrance: int in [SLAM, MOUNTAIN]:
		await _cross_line(entrance)
		var watch := world.smash.watch
		var before := watch.cracks.on_ground().size()
		await _until(func() -> bool: return world.fight.coming() == 0, 600)
		await _frames(10)
		var marks := watch.cracks.on_ground()
		var stages := 0
		for crack: RockCrack in marks:
			stages += crack.stage
		if entrance == SLAM:
			var wide := watch.settings.landing_reach
			_check("gokten cakilan uc Kormos yerde iz birakir: oyuncununkinden genis, ayni yere inen izi buyutur", before == 0 and stages == 3 and wide.x > watch.settings.crack_reach.x
					and marks.all(func(crack: RockCrack) -> bool: return (crack as FloorCrack).reach == wide and absf(crack.spot.y - FLOOR) < 1.0), [marks.size(), stages])
			var spot := marks[0].spot
			var was := marks[0].stage
			watch.cracks.open(spot, watch.settings.crack_reach)
			_check("  oyuncu ayni yere cakilinca yeni iz acilmaz, o buyur", watch.cracks.on_ground().size() == marks.size() and marks[0].stage == mini(was + 1, 3), marks[0].stage)
		else:
			_check("  dagdan suzulup inen iz birakmaz", before == 0 and marks.is_empty(), marks.size())


func _ledge(foot: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(80.0, 8.0)
	body.add_child(shape)
	body.position = foot + Vector2(0.0, 4.0)
	return body


# ---------------- Okçu Körmös ----------------

## Boş odada tek okçu
func _lone_archer(gap: float, aimed: bool = false) -> KormosArcher:
	await _flat_room()
	for enemy: Node in world._room.get_children() + world.fight.get_children():
		if enemy is Enemy:
			enemy.queue_free()
	player.health.fill()
	player.place_at(Vector2(300.0, FLOOR))
	player.facing = 1.0
	await _frames(70)
	var archer := (load("res://scenes/okcu_yeni.tscn") as PackedScene).instantiate() as KormosArcher
	archer.position = Vector2(300.0 + gap, FLOOR)
	if aimed:
		archer.stats = (load("res://data/trial/steppe_fast.tres") as FightTempo).tuned(archer.stats)    # oyundaki gibi: nışan ve farkındalık
	world._room.add_child(archer)
	((archer.detector.get_child(0) as CollisionShape2D).shape as RectangleShape2D).size = RoomFight.SIGHT
	await _frames(2)
	return archer


## Koşul oluşana dek geçen süre (sn)
func _wait_until(condition: Callable, limit: int) -> float:
	var ticks := 0
	while not condition.call() and ticks < limit:
		ticks += 1
		await _frames(1)
	return ticks / 60.0


func _wait_state(archer: KormosArcher, state: KormosArcher.State, limit: int = 200) -> int:
	var ticks := 0
	while archer.state != state and ticks < limit:
		ticks += 1
		await _frames(1)
	return ticks


func _check_archer() -> void:
	var archer := await _lone_archer(230.0)
	_check("Okcu: 4 can, 3 kivilcim", archer.hp == 4 and archer.stats.spark_drop == 3)
	var from := archer.position.x
	_check("  menzile yurur", await _wait_state(archer, KormosArcher.State.WALK, 10) < 10)
	from = archer.position.x
	await _frames(30)
	_check("    60 birim/sn", absf(from - archer.position.x - 30.0) < 3.0, from - archer.position.x)
	await _wait_state(archer, KormosArcher.State.DRAW)
	var stop := archer.position.x - player.global_position.x
	_check("  110-170 arasinda durur, ekranda", stop >= 108.0 and stop <= 171.0, stop)
	_check("  hazirlik 0,8 sn", absf(await _wait_state(archer, KormosArcher.State.LOOSE) / 60.0 - 0.8) < 0.03)
	_check("  atis 0,06", absf(await _wait_state(archer, KormosArcher.State.RECOVER) / 60.0 - 0.06) < 0.03)
	_check("  toparlanma 0,35", absf(await _wait_state(archer, KormosArcher.State.IDLE) / 60.0 - 0.35) < 0.12)     # kullanici: "tepki suresi yavas" (eskisi 0,64)
	archer = await _lone_archer(60.0)
	from = archer.position.x
	await _wait_state(archer, KormosArcher.State.DRAW)
	_check("  yakindayken geri kacmaz", is_equal_approx(from, archer.position.x))
	await _frames(20)
	var arrows: Array[Arrow] = []
	archer.loosed.connect(arrows.append)
	archer.take_hit(HitData.create(1, 1.0, 0.0, player.global_position.x))
	_check("  isabet germeyi keser", archer.state == KormosArcher.State.HURT and archer.hit_in() == INF)
	await _frames(40)
	_check("    ok cikmaz", arrows.is_empty())
	archer = await _lone_archer(10.0)
	archer.loosed.connect(arrows.append)
	var hp := player.health.hp
	await _until(func() -> bool: return not arrows.is_empty(), 120)
	await _frames(40)
	_check("  dibindeyken oku degmez", arrows.size() == 1 and player.health.hp == hp)
	archer = await _lone_archer(330.0)
	(archer.stats as ArcherStats).stop_range.y = 400.0     # menzili ekrandan uzun olsa da
	var hidden := 0
	var early := false
	while archer.state != KormosArcher.State.DRAW and hidden < 300:
		hidden += int(not archer._on_screen())
		early = early or (archer.state == KormosArcher.State.DRAW and not archer._on_screen())
		await _frames(1)
	(archer.stats as ArcherStats).stop_range.y = 170.0
	_check("  ekran disindayken atmaz", hidden > 20 and not early and archer._on_screen(), "%d kare disarida" % hidden)


## Bir karenin dolu yeri, okçunun köküne göre (birim; resim -x'e bakar). `foot`: yalnız son 37 satır
func _drawn(sprite: Sprite2D, frame: int, foot: bool = false) -> Rect2:
	var sheet := sprite.texture.get_image()
	var cell := Vector2i(sheet.get_width() / sprite.hframes, sheet.get_height() / sprite.vframes)
	var part := sheet.get_region(Rect2i(Vector2i(frame % sprite.hframes, frame / sprite.hframes) * cell, cell))
	var from := 0
	if foot:
		from = -int(sprite.offset.y) - 37
		part = part.get_region(Rect2i(0, from, cell.x, cell.y - from))
	var used := Rect2(part.get_used_rect())
	return Rect2((used.position + Vector2(0.0, from) + sprite.offset) / 8.0, used.size / 8.0)


## Sırtından ok çekme (v4): kökler, süreler, göz ışığı, iki yön, her aşamada kesilme
func _check_shot_figure() -> void:
	var archer := await _lone_archer(130.0)
	var visual := archer.visual
	var data := archer.stats as ArcherStats
	var clip := visual.shot_clip
	var body := visual.shot_figure.get_node(^"Body") as Sprite2D
	var idle := visual.stance.get_node(^"Body") as Sprite2D
	var frames := clip.durations.size()
	_check("ok cekme: 28 kare; hazirlik, atis, toparlanma kareye denk", frames == 28 and is_equal_approx(clip.start_of(14), data.draw_time) and is_equal_approx(clip.start_of(15), data.draw_time + data.loose_time) and absf(clip.length() - 1.21) < 0.001, clip.length())     # toparlanma kisaldi: 1,5 idi
	var grounded := true
	for sprite: Sprite2D in [idle, body, visual.walk_figure.get_node(^"Body"), visual.hurt_figure.get_node(^"Body")]:
		for i in (frames if sprite == body else 4):
			grounded = grounded and absf(_drawn(sprite, i).end.y) < 0.4
	_check("  dort klipte de ayak zeminde", grounded)
	var rest := _drawn(idle, 0, true)
	var gaps: Array[float] = []
	for i: int in [0, frames - 1]:
		var foot := _drawn(body, i, true)
		gaps.append(maxf(absf(foot.position.x - rest.position.x), absf(foot.end.x - rest.end.x)))
	_check("  beklemeden girerken ve cikarken ayak oynamaz", gaps.max() < 0.6, gaps)
	var top := 0.0
	for i in frames:
		top = maxf(top, -_drawn(body, i).position.y)
	_check("  vurulabilir kutu ayni, yalniz resim yukselir", ((archer.get_node(^"Hurtbox/CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D).size == Vector2(22, 36) and ((archer.get_node(^"CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D).size == Vector2(18, 38) and top > 40.0, top)    # yeni çizim yayı baş hizasında gerer: kol başın üstüne kalkmaz
	for side: float in [1.0, -1.0]:
		archer = await _lone_archer(130.0 * side)
		body = archer.visual.shot_figure.get_node(^"Body") as Sprite2D
		var arrows: Array[Arrow] = []
		var born: Array[Vector2] = []
		archer.loosed.connect(func(arrow: Arrow) -> void:
			arrows.append(arrow)
			born.append(arrow.global_position - archer.global_position))
		await _wait_state(archer, KormosArcher.State.DRAW)
		var seen: Array[int] = []
		var shot_at := -1.0
		var tick := 0
		while archer.state != KormosArcher.State.IDLE and tick < 120:
			if not body.frame in seen:
				seen.append(body.frame)
			if shot_at < 0.0 and not arrows.is_empty():
				shot_at = tick / 60.0
				_check("    ok, atis karesiyle birlikte cikar", body.frame == 14, body.frame)
			tick += 1
			await _frames(1)
		var title := "sola" if side > 0.0 else "saga"
		_check("  %s: her kare sirayla gorunur" % title, seen == range(frames), seen)
		# Yeni çizimin ok ucu gövdeye daha yakın ve daha yüksek
		_check("    ok 0,8'de; 19 onde, 32 yukarida", absf(shot_at - 0.8) < 0.03 and born[0].is_equal_approx(Vector2(-19.0 * side, -32.0)), [shot_at, born])
		_check("    resim oyuncuya bakar, ucu okun ciktigi yerde", signf(archer.visual.scale.x) == -side and archer.visual.to_global(Vector2(_drawn(body, 13).end.x, 0.0)).x * -side > archer.global_position.x * -side + 18.0)    # yeni çizim sağa bakar
		# Yeni Okçu'da EyeGlow düğümü yok: göz ışığı nişan katmanındadır (nişan oyunda hep açık)
		archer = await _lone_archer(130.0 * side, true)
		await _wait_state(archer, KormosArcher.State.DRAW)
		var glowing := 0
		tick = 0
		while archer.state != KormosArcher.State.IDLE and tick < 120:
			glowing += int(archer.visual.aim_figure.visible and archer.visual.aim_figure.eye.visible)
			tick += 1
			await _frames(1)
		_check("    goz nisanda yanar, sonra soner", glowing > 20 and not archer.visual.aim_figure.visible, glowing)
	for moment: float in [0.03, 0.12, 0.2, 0.26, 0.33, 0.45, 0.7]:
		archer = await _lone_archer(130.0)
		var arrows: Array[Arrow] = []
		archer.loosed.connect(arrows.append)
		await _wait_state(archer, KormosArcher.State.DRAW)
		await _frames(int(moment * 60.0))
		var frame := (archer.visual.shot_figure.get_node(^"Body") as Sprite2D).frame
		var spot := archer.global_position.x
		archer.take_hit(HitData.create(1, 1.0, 0.0, player.global_position.x))
		var clean := true
		for i in 17:
			var hurt := archer.visual.hurt_figure
			clean = clean and hurt.visible and not archer.visual.shot_figure.visible and not archer.visual.stance.visible and not archer.visual.walk_figure.visible
			await _frames(1)
		await _frames(3)
		_check("  %d. karede kesilince ayni anda darbe klibi, sonra bekleme" % frame, clean and arrows.is_empty() and archer.visual.stance.visible and not archer.visual.shot_figure.visible and absf(archer.global_position.x - spot) < 12.0, archer.global_position.x - spot)
	archer = await _lone_archer(130.0)
	await _wait_state(archer, KormosArcher.State.DRAW)
	await _frames(12)
	archer.take_hit(HitData.create(9, 1.0, 0.0, player.global_position.x))
	_check("  ok cekerken olurse kol havada kalmaz", archer.dead and archer.visual.hurt_figure.visible and not archer.visual.shot_figure.visible)
	for room in [1, 2]:
		await _open_room(room, SLAM)
		var floor_y := 176.0 if room == 1 else 256.0
		player.place_at(Vector2(700.0, floor_y) if room == 1 else Vector2(490.0, floor_y))
		player.health.fill()
		await _frames(40)
		_check("  %d. odada ekranin ustunde kirpilmaz" % (room + 1), floor_y - top > _camera_corner().y + 2.0, floor_y - top - _camera_corner().y)


func _check_arrow() -> void:
	for action: StringName in [&"", &"parry", &"dash", &"jump"]:
		var archer := await _lone_archer(130.0)
		var arrows: Array[Arrow] = []
		archer.loosed.connect(arrows.append)
		await _until(func() -> bool: return not arrows.is_empty(), 150)
		var arrow := arrows[0]
		var hp := player.health.hp
		if action == &"":
			_check("ok: 32 yukseklikte, okun ucundan", absf(FLOOR - arrow.global_position.y - 32.0) < 0.6, FLOOR - arrow.global_position.y)
			var from := arrow.global_position.x
			await _frames(6)
			_check("  320 birim/sn, duz", absf(from - arrow.global_position.x - 32.0) < 6.0 and absf(FLOOR - arrow.global_position.y - 32.0) < 0.6, from - arrow.global_position.x)
		var early := 45.0 if action != &"jump" else 90.0
		await _until(func() -> bool: return not is_instance_valid(arrow) or arrow.global_position.x - player.global_position.x < early, 60)
		if action != &"":
			Input.action_press(action)
		await _frames(24)
		Input.action_release(action) if action != &"" else null
		match action:
			&"":
				_check("  duran 1 can kaybeder, ok biter", player.health.hp == hp - 1 and not is_instance_valid(arrow), hp - player.health.hp)
			&"parry":
				_check("  parry kirar, Okcu sersemlemez", player.health.hp == hp and arrow.state == Arrow.State.BROKEN and archer.state != KormosArcher.State.HURT)
				_check("    parcalar duser", arrow.front.visible and arrow.back.visible and not arrow.flying.visible)
			&"dash":
				_check("  dash icinden gecer, ok surer", player.health.hp == hp and arrow.state == Arrow.State.FLYING)
			&"jump":
				_check("  zipla ustunden gecer", player.health.hp == hp and arrow.state == Arrow.State.FLYING)
	var shooter := await _lone_archer(130.0)
	player.place_at(Vector2(60.0, FLOOR))
	var shot := (shooter.arrow_scene.instantiate()) as Arrow
	shot.setup(shooter, (shooter.stats as ArcherStats).arrow, Vector2.LEFT)
	shot.position = Vector2(40.0, FLOOR - 27.5)
	world._room.add_child(shot)
	_check("  duvara saplanir", await _until(func() -> bool: return shot.state == Arrow.State.STUCK, 30), shot.global_position)
	await _frames(84)
	_check("    1,5 sn sonra soner", is_instance_valid(shot))
	await _frames(26)
	_check("    silinir", not is_instance_valid(shot))


# ---------------- Sıra, diziliş, seçimler ----------------

## Duran oyuncunun başında bir kalabalık: isabetler (inişler ve oklar da) aralıklı, hamledekiler sınırlı
func _check_queue() -> void:
	for tempo in 2:
		await _cross_line(SLAM, tempo)
		var last := -1
		var closest := 9999
		var strikes := 0
		var most := 0
		var striking: Array[int] = []
		for tick in 1300:
			player.health.fill()
			await _frames(1)
			for enemy: Enemy in _living():
				enemy.hp = 4
			most = maxi(most, _living().filter(func(enemy: Enemy) -> bool: return enemy.hit_in() < INF and not (enemy is Kormos and (enemy as Kormos).falling_in < INF)).size())
			for enemy: Enemy in world.fight.attackers():
				var id := enemy.get_instance_id()
				if enemy.hit_in() > 0.0:
					striking.erase(id)
				elif not id in striking:
					striking.append(id)
					strikes += 1
					if last >= 0:
						closest = mini(closest, tick - last)
					last = tick
		var tempo_data := world.tempos[tempo]
		_check("%s: isabet arasi en az 0,4 sn" % tempo_data.title, tempo_data.hit_gap == 0.4 and strikes > 12 and closest / 60.0 >= 0.38, "%d isabet, %.2f sn" % [strikes, closest / 60.0])
		_check("  ayni anda en cok %d hamlede" % tempo_data.max_attackers, most <= tempo_data.max_attackers, most)


## Duran oyuncunun başındaki Körmösler üst üste durmaz, ikisi de aynı yandaysa biri dolanır
func _check_ranks() -> void:
	await _cross_line(MOUNTAIN)
	await _until(func() -> bool: return world.fight.coming() == 0 and _living().size() == 3, 150)
	for i in 3:
		_living()[i].position.x = 550.0 + i * 8.0
	var stacked := 0
	var sides := 0
	for tick in 600:
		player.health.fill()
		await _frames(1)
		var places := _living().map(func(enemy: Enemy) -> float: return enemy.position.x)
		places.sort()
		if tick > 120:
			stacked += int(places[1] - places[0] < 12.0 or places[2] - places[1] < 12.0)
			sides += int(places[0] < player.global_position.x and places[2] > player.global_position.x)
	_check("ayni yana yigilan uc Kormos dagilir", stacked < 48, "%d / 480 karede ust uste" % stacked)
	_check("  oyuncunun iki yanina", sides > 400, "%d / 480" % sides)


## Odadaki düşmanın yerine aynı yerde, aynı ayarla eski Körmös
func _old_in_place_of(fresh: Enemy) -> Kormos:
	var old := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	old.stats = world.fight._tempo.tuned(old.stats)
	world.fight._power.prepare(old)
	old.attack_gate = world.fight._may_attack
	old.position = fresh.position
	fresh.free()
	world.fight._admit(old)
	return old


## Balta oyuncuya vurunca oyun durur; izi o sırada da erir, ucu baltada kalır, kuyruğu oraya çekilir
func _check_axe_trail() -> void:
	await _open_room(0, MOUNTAIN)
	# 28 Aralık: odanın baltalısı artık yeni, izi kendi karelerinde; SwordTrail eski Körmös'te (Baş Körmös, eski bölüm) sürdüğü için o sınanır
	var kormos := _old_in_place_of(_living()[0])
	var trail := kormos.visual.axe_trail
	player.place_at(Vector2(kormos.position.x + 36.0, 208.0))
	for i in 400:
		await get_tree().process_frame
		if trail.is_playing():
			break
	var hp := player.health.hp
	var blade := Vector2(kormos.visual.axe_tip, 0.0)
	var frames := 0
	var stopped := 0
	var melted := 0                                  # duraklamada eriyen kare
	var gap := 0.0
	var reaches: Array[float] = []
	while trail.is_playing() and frames < 60:
		var near := INF
		var far := 0.0
		for cell: Vector2i in trail.pixels():
			var distance := (Vector2(cell) + Vector2(0.5, 0.5)).distance_to(blade)
			near = minf(near, distance)
			far = maxf(far, distance)
		gap = maxf(gap, near)
		reaches.append(far)
		var count := trail.pixels().size()
		await get_tree().process_frame
		frames += 1
		if Engine.time_scale == 0.0:
			stopped += 1
			melted += int(trail.pixels().size() < count)
	_check("balta izi: duraklamada donmaz, 0,13 sn'de biter", player.health.hp == hp - 1 and stopped >= 3 and melted >= stopped - 1 and frames <= 9, "%d kare, %d'i duraklamada, %d'inde eridi" % [frames, stopped, melted])
	var shrinking := range(1, reaches.size()).all(func(i: int) -> bool: return reaches[i] <= reaches[i - 1] + 0.01)
	_check("  ucu baltada kalir, kuyrugu oraya cekilir", gap < 3.0 and shrinking and reaches[-1] < 15.0, "bosluk en cok %.1f, uzaklik %.0f -> %.0f" % [gap, reaches[0], reaches[-1]])
	var other := (load("res://scenes/kormos.tscn") as PackedScene).instantiate()
	_check("  eski bolumun baltasinda da; oyuncunun kilicinda yok", (other.get_node(^"Visual/AxeTrail") as SwordTrail).real_time and not (player.get_node(^"Effects") as PlayerEffects).trail.real_time)
	other.free()
	await _frames(20)


func _press_key(code: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.pressed = true
	Input.parse_input_event(key)
	await _frames(8)


func _check_choices() -> void:
	await _open_room(1, SLAM)
	var label := world.get_node("HUDLayer/TrialSwitch") as Label
	player.take_damage(1, player.global_position.x + 10.0)
	await _press_key(KEY_F8)
	_check("F8: Daha hizli, ayni oda bastan, can dolu", world.tempo_title() == "Daha hızlı" and label.text.contains("Daha hızlı") and world.current_index == 1 and player.health.is_full() and _living().size() == 4, label.text)
	_check("  yurume 100", (_of(Kormos)[0].stats as KormosStats).walk_speed == 100.0)
	world.load_room(0)
	await _frames(3)
	player.place_at(Vector2(500.0, FLOOR))
	await _frames(3)
	_check("  iki dusman fazla", world.fight.coming() == 5, world.fight.coming())
	world.load_room(1)
	await _press_key(KEY_T)
	_check("  T geri getirir", world.tempo_title() == "Hızlı" and (_of(Kormos)[0].stats as KormosStats).walk_speed == 85.0)
	_check("  acilistaki guc sol altta yazmaz", not label.text.contains("Güç") and not label.text.contains("F7"), label.text)
	await _press_key(KEY_F7)
	_check("F7: Ustaligi aldin, ayni oda bastan", world.power_title() == "Ustalığı aldın" and label.text.contains("Güç: Ustalığı aldın") and world.current_index == 1 and player.health.is_full() and _living().size() == 4, label.text)
	await _press_key(KEY_Y)
	_check("  Y: Guclenmeden 2. bolge, canlar 59 ve 28", world.power_title() == "Güçlenmeden 2. bölge" and _living().all(func(enemy: Enemy) -> bool: return enemy.hp == (59 if enemy is Kormos else 28)))
	await _press_key(KEY_F7)
	await _press_key(KEY_F7)
	_check("  dort hal, basa doner", world.power_title() == "Yeni geldin" and _of(Kormos)[0].hp == 42)
	var before := label.text
	var room := world._room
	for key: Key in [KEY_F9, KEY_G, KEY_F10, KEY_H]:
		await _press_key(key)
	_check("F9, G, F10, H bos: oda surer, yazi degismez", world._room == room and label.text == before and not before.contains("Geliş") and not before.contains("Kırılma"), before)
	var plain := (load(SCENE) as PackedScene).instantiate() as SteppeTrial      # denetimin değiştirmediği sahne
	_check("  gelis hep Cakilanlar", plain.entrance == ENTRANCES[SLAM], plain.entrance.resource_path)
	plain.free()
	var trail := (_of(Kormos)[0] as Kormos).visual.axe_trail
	_check("balta izi kontursuz", trail.outline.a == 0.0)
	var power := world.smash.watch.settings.level
	_check("kirilmanin gucu hep Daha sert", is_equal_approx(power.pieces, 1.5) and power.slam_hitstop > SmashLevel.new().slam_hitstop and power.wall_shake > SmashLevel.new().wall_shake, power.pieces)
	world.load_room(1)
	await _frames(3)
	_check("  odayla degismez", world.smash.watch.settings.level == power)
