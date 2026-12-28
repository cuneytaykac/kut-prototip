extends "res://tools/check_awareness.gd"
## Okçu Körmös'ün nişanı, pencere açmaz: duran vurulur, aynı hızla koşan vurulur, son anda duran, dönen, dash atan kurtulur;
## parry ve dash her açıda işler, kilitten sonra açı değişmez, ok saplandığı kayadan parça koparır, Okçu açı bulduğu yere yürür,
## asılıp çıkana darbe işlemez.
## godot --headless --fixed-fps 60 --path . res://tools/check_archer_aim.tscn

## Yükseklik farkı → vurabileceği yatay uzaklıklar; Okçu basamağın kenarında, yüzü oyuncuya
const BELOW: Dictionary[float, Array] = {0.0: [40.0, 110.0, 190.0], 32.0: [40.0, 70.0, 110.0, 190.0], 64.0: [70.0, 110.0, 150.0, 190.0], 96.0: [70.0, 110.0, 150.0, 190.0], 128.0: [110.0, 150.0, 190.0]}
const ABOVE: Dictionary[float, Array] = {32.0: [40.0, 70.0, 110.0, 190.0], 64.0: [70.0, 110.0, 150.0, 190.0], 96.0: [110.0, 150.0, 190.0], 128.0: [150.0, 190.0]}
const REACT := 18                            ## Oyuncu kilitten bu kadar kare sonra davranır (0,3 sn)
const RUN := 130.0
const SHALLOW := 25.0                        ## Derece
const UNTIL_LOCK := 0.55                     ## Germenin başından kilide


func _run() -> void:
	seed(1)                                  # zar hep aynı: kalan satır tekrarlanabilsin
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	await _flat_room()
	await _check_standing()
	await _check_runner()
	await _check_hopping()
	await _check_answers()
	await _check_lock()
	await _check_stuck()
	await _check_stand()
	await _check_limits()
	await _check_foresight()
	await _check_climb_safe()
	await _check_sees_what_it_hits()
	await _check_covered_way()
	await _check_stone_trips()
	_finish()


# ---------------- Sahne ----------------

## Okçu, basamağının kenarında, `height` kadar yukarıda; eksi: oyuncunun durduğu ince basamak yukarıda. Oyuncu `gap` solunda
func _scene_at(height: float, gap: float) -> KormosArcher:
	var enemy := (await _stage([ARCHER], [Vector2(SPOT, FLOOR)]))[0] as KormosArcher
	var root := Vector2(SPOT, FLOOR - maxf(height, 0.0))
	if height > 0.0:
		_block(Rect2(SPOT - EDGE_GAP[ARCHER], root.y, 160.0, height))
	elif height < 0.0:
		_block(Rect2(SPOT - gap - 16.0, FLOOR + height, 32.0, 8.0), true)
	enemy.position = root
	await _frames(2)
	enemy.position = root
	_turn(enemy, -1.0)
	player.place_at(Vector2(SPOT - gap, FLOOR + minf(height, 0.0)))
	player.facing = 1.0
	return enemy


func _is_hurt() -> bool:
	return player.health.hp < player.health.max_hp


## Bütün yerlerde bir kez: iş, okçuyu ve yerini alır
func _each_place(job: Callable) -> void:
	for height: float in BELOW:
		for gap: float in BELOW[height]:
			await job.call(await _scene_at(height, gap), "%.0f altta, %.0f otede" % [height, gap])
	for height: float in ABOVE:
		for gap: float in ABOVE[height]:
			await job.call(await _scene_at(-height, gap), "%.0f ustte, %.0f otede" % [height, gap])


# ---------------- Kim vurulur ----------------

func _check_standing() -> void:
	var slowest := [0]
	var tried := [0]
	var missed: Array[String] = []
	var angles: Array[int] = []
	await _each_place(func(archer: KormosArcher, title: String) -> void:
		var shots: Array[Arrow] = []
		archer.loosed.connect(shots.append)
		var noticed := -1
		var drew := -1
		for i in 200:
			await _frames(1)
			noticed = i if noticed < 0 and archer.awareness.is_fighting() else noticed
			drew = i if drew < 0 and archer.state == KormosArcher.State.DRAW else drew
			if _is_hurt():
				break
		tried[0] += 1
		angles.append(roundi(rad_to_deg(archer.aim.angle)))
		slowest[0] = maxi(slowest[0], drew - noticed if noticed >= 0 and drew >= 0 else 999)
		if not _is_hurt() or shots.size() != 1:
			missed.append(title))
	_check("duran oyuncu, %d yer (%d ile %d derece): hepsinde ilk okta vurulur" % [tried[0], angles.min(), angles.max()], missed.is_empty(), missed)
	_check("  gorunce en gec 0,2 sn'de gerer", slowest[0] <= 12, "%d kare" % slowest[0])


## Okçu yukarıda, oyuncu aşağıda koşuyor. Kilitten 0,3 sn sonra: koşmayı sürdürür, durur, döner ya da dash atar.
## Yaklaşanın uzaklığı 160'ı geçmez: daha uzaktan koşana kilitlenirken Okçu ekranın dışında kalır, yayı indirir
func _check_runner() -> void:
	var hits: Dictionary[String, int] = {"kosar": 0, "durur": 0, "doner": 0, "dash": 0}
	var tried := 0
	var shallow := 0                         # yatık okta durmak yetmez: yol gövdeyi yine keser
	var odd: Array[String] = []
	for height: float in [64.0, 96.0, 128.0]:
		for toward: float in [1.0, -1.0]:
			for gap: float in ([110.0, 135.0, 160.0] if toward > 0.0 else [150.0, 165.0, 180.0]):
				tried += 1
				for act: String in hits:
					var angle := [0.0]
					var hit := await _shoot_runner(height, gap, toward, act, angle)
					if act == "durur" and absf(angle[0]) < SHALLOW:
						shallow += 1
						continue
					hits[act] += int(hit)
					if (act == "kosar") != hit:
						odd.append("%s %.0f altta %s %.0f, aci %.0f" % [act, height, "yaklasan" if toward > 0.0 else "uzaklasan", gap, angle[0]])
	_check("ayni hizla kosmayi surduren vurulur", hits["kosar"] == tried, "%d / %d" % [hits["kosar"], tried])
	_check("  0,3 sn icinde duran kurtulur (%.0f dereceden dik okta)" % SHALLOW, hits["durur"] == 0 and shallow <= tried / 3, "%d / %d vuruldu" % [hits["durur"], tried - shallow])
	_check("  donen kurtulur", hits["doner"] == 0, "%d / %d vuruldu" % [hits["doner"], tried])
	_check("  dash atan kurtulur (biri okun ustune duser)", hits["dash"] <= 1, "%d / %d vuruldu %s" % [hits["dash"], tried, odd])


func _shoot_runner(height: float, gap: float, toward: float, act: String, angle: Array) -> bool:
	var start := gap + toward * RUN * (UNTIL_LOCK + REACT / 60.0)
	var archer := await _scene_at(height, start + toward * 12.0)
	var ahead := &"move_right" if toward > 0.0 else &"move_left"
	player.collision_layer = 0
	Input.action_press(ahead)
	await _until(func() -> bool: return (player.global_position.x - (SPOT - start)) * toward >= 0.0, 30)
	player.collision_layer = 2
	archer.awareness.stay_alert()
	archer.aim.begin(player)
	archer._enter(KormosArcher.State.DRAW)
	await _until(func() -> bool: return archer.aim.is_locked, 60)
	angle[0] = rad_to_deg(archer.aim.angle)
	await _frames(REACT)
	if act == "durur" or act == "doner":
		Input.action_release(ahead)
	if act == "doner":
		Input.action_press(&"move_left" if toward > 0.0 else &"move_right")
	if act == "dash":
		Input.action_press(&"dash")
	await _until(_is_hurt, 60)
	_release_keys()
	return _is_hurt()


## Zıplayıp durmak zırh değildir; koşup dönen de vurulur, ama her ok değil.
## Yerinde zıplayan ölçümde okların 0,68–0,86'sını yer (12 zar, ortalama 0,78): sınır 7/8, zar önceki denetimlere bağlı kalmasın
func _check_hopping() -> void:
	seed(1)
	for way: String in ["yerinde ziplayan", "ziplayarak gidip gelen", "gidip gelen"]:
		var fired := 0
		var landed := 0
		for height: float in [0.0, 64.0, 96.0]:
			var archer := await _scene_at(height, 140.0)
			var shots := [0]
			archer.loosed.connect(func(_arrow: Arrow) -> void: shots[0] += 1)
			var hits := 0
			var side := 1.0
			for i in 60 * 24:
				if way != "gidip gelen":
					if player.is_on_floor() and not Input.is_action_pressed(&"jump"):
						Input.action_press(&"jump")
					elif player.velocity.y > 0.0:
						Input.action_release(&"jump")
				if way != "yerinde ziplayan":
					side = -1.0 if player.global_position.x > SPOT - 90.0 else (1.0 if player.global_position.x < SPOT - 190.0 else side)
					Input.action_press(&"move_right" if side > 0.0 else &"move_left")
					Input.action_release(&"move_left" if side > 0.0 else &"move_right")
				await _frames(1)
				if _is_hurt():
					hits += 1
					player.health.fill()
			_release_keys()
			fired += shots[0]
			landed += hits
		_check("%s bagisik degil, her ok da vurmaz" % way, landed >= fired / 8 and landed <= fired * 7 / 8, "%d okta %d isabet" % [fired, landed])


# ---------------- Savunma ----------------

## Parry oku her açıda kırar, dash her açıda içinden geçer
func _check_answers() -> void:
	for action: StringName in [&"parry", &"dash"]:
		var tried := [0]
		var failed_at: Array[String] = []
		await _each_place(func(archer: KormosArcher, title: String) -> void:
			var shots: Array[Arrow] = []
			archer.loosed.connect(shots.append)
			await _until(func() -> bool: return archer.hit_in() <= 0.07, 120)
			player.facing = 1.0
			if action == &"dash":
				Input.action_press(&"move_right")
			Input.action_press(action)
			await _frames(20)
			_release_keys()
			tried[0] += 1
			var arrow := shots[0] if not shots.is_empty() and is_instance_valid(shots[0]) else null
			var answered := arrow != null and (arrow.state == Arrow.State.BROKEN if action == &"parry" else arrow.state != Arrow.State.BROKEN)
			if _is_hurt() or not answered:
				failed_at.append(title)
			elif action == &"parry" and (arrow.position.y < player.position.y - 41.0 or arrow.position.y > player.position.y - 19.0):
				failed_at.append(title + ": kilictan uzakta kirildi"))
		_check("%s her acida isler (%d yer)" % [action, tried[0]], failed_at.is_empty(), failed_at)


# ---------------- Kilit ----------------

## Atıştan 0,25 sn önce kilitlenir: çizgi yanar, açı ve yön bir daha değişmez, ok çizginin yolundan gider; çizilen yay da orayı gösterir
func _check_lock() -> void:
	var late: Array[float] = []
	var turned := 0.0
	var off_line := 0.0
	var off_picture := 0.0
	var off_step := 0.0
	var stray_line := 0
	var askew := 0.0
	var angles: Array[int] = []
	for place: Vector2 in [Vector2(64, 70), Vector2(128, 110), Vector2(96, 150), Vector2(0, 130), Vector2(-64, 110), Vector2(-96, 110)]:
		var archer := await _scene_at(place.x, place.y)
		var line := archer._line
		var shots: Array[Arrow] = []
		archer.loosed.connect(shots.append)
		await _until(func() -> bool: return archer.state == KormosArcher.State.DRAW, 60)
		while not archer.aim.is_locked:
			stray_line += int(line.visible)
			await _frames(1)
		var angle := archer.aim.angle
		angles.append(roundi(rad_to_deg(angle)))
		stray_line += int(not line.visible)
		off_line = maxf(off_line, line._way.distance_to(archer._way()) + line._from.distance_to(archer._muzzle()))
		player.place_at(Vector2(SPOT - 200.0, FLOOR))     # artık başka yerde: ok yine kilitlendiği yere gider
		var ticks := 0
		while shots.is_empty() and ticks < 60:
			ticks += 1
			turned = maxf(turned, absf(archer.aim.angle - angle))
			if archer._timer < 0.15:         # gerili kare
				off_picture = maxf(off_picture, _off_paint(archer))
				var row := archer.visual.aim_figure.arms.frame / archer.visual.aim_figure.arms.hframes
				off_step = maxf(off_step, absf(deg_to_rad((row - 6) * ArcherAimSprites.STEP_DEG) - angle))
			await _frames(1)
		late.append(ticks / 60.0)
		stray_line += int(line.visible)
		off_line = maxf(off_line, shots[0].way.distance_to(line._way) + (archer.global_position + line._from).distance_to(shots[0]._start))
		askew = maxf(askew, shots[0].figure.global_transform.basis_xform(Vector2.LEFT).normalized().distance_to(shots[0].way))   # resimde uç solda
		askew = maxf(askew, absf((shots[0].get_node(^"CollisionShape2D") as Node2D).global_transform.basis_xform(Vector2.RIGHT).normalized().cross(shots[0].way)))
	_check("atistan 0,25 sn once kilitlenir", late.all(func(time: float) -> bool: return absf(time - 0.25) < 0.02), late)
	_check("  kilitten sonra aci degismez", turned == 0.0, turned)
	_check("  cizgi yalniz kilitte yanar, ok onun yolundan gider", stray_line == 0 and off_line < 0.001, [stray_line, off_line])
	_check("  okun resmi ve vurus alani yolu boyunca yatar", askew < 0.01, askew)
	_check("  cizilen okun ucu, ucacak okun ucunda", off_picture <= 1.5 and off_step <= deg_to_rad(5.01), "%.3f birim, %.1f derece sapma, %s derece" % [off_picture, rad_to_deg(off_step), angles])
	var data := (await _scene_at(64.0, 110.0)).stats as ArcherStats
	_check("  cizgi 40-60 birim, okun izinin renginde", data.line_length >= 40.0 and data.line_length <= 60.0 and data.arrow.trail_color.is_equal_approx(Color(0.15, 0.745, 0.77)), data.line_length)
	for kills: bool in [false, true]:
		var archer := await _scene_at(64.0, 110.0)
		await _until(func() -> bool: return archer.aim.is_locked and archer._line.visible, 120)
		archer.take_hit(HitData.create(99 if kills else 1, -1.0, 0.0, player.global_position.x))
		await _frames(1)
		_check("  kilitteyken %s: cizgi soner, ok cikmaz" % ("olen" if kills else "vurulan"), not archer._line.visible and archer.dead == kills and (kills or archer.hit_in() == INF))


## Yeni Okçu'nun nişanı parçalı değil, 10'ar derecelik hazır karelerdir: okun doğduğu noktanın en yakın boyalı
## piksele uzaklığı (birim)
func _off_paint(archer: KormosArcher) -> float:
	var arms := archer.visual.aim_figure.arms
	var sheet := arms.texture.get_image()
	var cell := Vector2i(sheet.get_width() / arms.hframes, sheet.get_height() / arms.vframes)
	var corner := Vector2i(arms.frame % arms.hframes, arms.frame / arms.hframes) * cell
	var spot := arms.to_local(archer.global_position + archer._muzzle()) - arms.offset
	var best := INF
	for y in range(-20, 21):
		for x in range(-20, 21):
			var at := Vector2i(spot.floor()) + Vector2i(x, y)
			if Rect2i(Vector2i.ZERO, cell).has_point(at) and sheet.get_pixelv(corner + at).a > 0.5:
				best = minf(best, spot.distance_to(Vector2(at) + Vector2(0.5, 0.5)))
	return best * absf(arms.global_scale.y)


# ---------------- Saplanma ----------------

## Zemine, duvara ve perdeye saplanır; kayadan kendi renginde kırıntı ve topak kopar
func _check_stuck() -> void:
	for part: Array in [["zemine", 96.0, 150.0], ["duvara", 0.0, 130.0]]:
		var archer := await _scene_at(part[1], part[2])
		if part[0] == "duvara":
			_block(Rect2(SPOT - 250.0, FLOOR - 160.0, 16.0, 160.0))
		var watch := world.smash.watch
		var shots: Array[Arrow] = []
		var struck: Array[Dictionary] = []
		archer.loosed.connect(func(arrow: Arrow) -> void:
			shots.append(arrow)
			arrow.stuck.connect(struck.append))
		await _until(func() -> bool: return archer.aim.is_locked, 120)
		player.place_at(Vector2(SPOT + 300.0, FLOOR))
		archer.aim.angle = archer.aim.angle if part[0] == "zemine" else 0.0
		await _until(func() -> bool: return not struck.is_empty(), 90)
		var crumbs := watch.crumbs.count()
		var lumps := watch.pieces.shown()
		var hit: Dictionary = struck[0] if not struck.is_empty() else {}
		_check("ok %s saplanir" % part[0], not hit.is_empty() and shots[0].state == Arrow.State.STUCK and (absf(hit["position"].y - FLOOR) < 0.1 if part[0] == "zemine" else absf(hit["position"].x - (SPOT - 234.0)) < 0.1), hit.get("position"))
		_check("  kayanin renginde kirinti ve topak kopar", crumbs >= 9 and lumps >= 1 and watch.crumbs._grains.all(func(grain: Crumbs.Grain) -> bool: return grain.color in watch.soil), [crumbs, lumps])
	await _open_room(2)
	var top := _of(Kormos).filter(func(enemy: Enemy) -> bool: return enemy.position.y < 200.0)[0] as Kormos
	var wall := _all("StaticBody2D").filter(func(body: Node) -> bool: return body is CrackedWall)[0] as CrackedWall
	var archer := _of(KormosArcher)[0] as KormosArcher
	var arrow := archer.arrow_scene.instantiate() as Arrow
	arrow.setup(archer, (archer.stats as ArcherStats).arrow, Vector2.LEFT)
	arrow.position = wall.position + Vector2(40.0, -20.0)
	_kill(top)
	world._room.add_child(arrow)
	archer.loosed.emit(arrow)
	await _until(func() -> bool: return arrow.state == Arrow.State.STUCK, 30)
	_check("ok perdeye saplanir", arrow.state == Arrow.State.STUCK and absf(arrow.position.x - wall.position.x) < 12.0, arrow.position - wall.position)
	world.smash.watch._strike(wall, Blow.create(Blow.Kind.LEAP, wall.box(), -1.0, wall.box()))
	await _frames(1)
	_check("  perde yikilinca duser, havada asili kalmaz", arrow.state == Arrow.State.BROKEN)


# ---------------- Atacak yer ----------------

func _check_stand() -> void:
	var from_edge := await _walk_and_shoot(Vector2(80.0, -96.0), Vector2(-110.0, 0.0), Rect2(-EDGE_GAP[ARCHER], -96.0, 240.0, 96.0), false)
	_check("basamagin icinden goremeyen Okcu kenara gelir, atar, vurur", from_edge[0] < 40.0 and from_edge[1] and from_edge[2] < 1.0, from_edge)
	var from_below := await _walk_and_shoot(Vector2.ZERO, Vector2(-40.0, -110.0), Rect2(-56.0, -110.0, 32.0, 8.0), true)
	_check("tepesindekine atamayan yana cekilir, atar, vurur", absf(from_below[0]) > 15.0 and from_below[1] and from_below[2] < 1.0, from_below)
	var archer := await _scene_at(0.0, 60.0)
	archer.awareness.stay_alert()
	_block(Rect2(SPOT - 34.0, FLOOR - 400.0, 10.0, 400.0))
	await _frames(2)
	archer.take_hit(HitData.create(1, 1.0, 0.0, player.global_position.x))
	var turns := 0
	var shots := [0]
	archer.loosed.connect(func(_arrow: Arrow) -> void: shots[0] += 1)
	var facing := archer.facing
	for i in 300:
		await _frames(1)
		turns += int(archer.facing != facing)
		facing = archer.facing
	_check("atacak yeri yoksa bekler: bosa atmaz, titremez", shots[0] == 0 and turns <= 1, [shots[0], turns])


## Okçu ve oyuncu SPOT'a göre; dönen: [Okçu'nun durduğu yer (SPOT'a göre), vurdu mu, ne kadar düştü]
func _walk_and_shoot(archer_at: Vector2, player_at: Vector2, block: Rect2, one_way: bool) -> Array:
	var archer := (await _stage([ARCHER], [Vector2(SPOT, FLOOR)]))[0] as KormosArcher
	var origin := Vector2(SPOT, FLOOR)
	_block(Rect2(origin + block.position, block.size), one_way)
	archer.position = origin + archer_at
	await _frames(2)
	archer.position = origin + archer_at
	player.place_at(origin + player_at)
	archer.awareness.stay_alert()
	archer.awareness.last_seen = player.global_position
	var lowest := archer.position.y
	var stood := INF
	for i in 400:
		await _frames(1)
		lowest = maxf(lowest, archer.position.y)
		if archer.state == KormosArcher.State.DRAW:
			stood = archer.position.x - SPOT
		if _is_hurt():
			break
	return [stood, _is_hurt(), lowest - (FLOOR + archer_at.y)]


## Oyuncu yerinde durur (vurulunca da kaymaz), Okçu `time` saniye izlenir; can hep dolar. Dönen: [atış, yürüdüğü yol, ekran dışında gerdiği kare]
func _watch_archer(archer: KormosArcher, time: float) -> Array:
	var shots := [0]
	archer.loosed.connect(func(_arrow: Arrow) -> void: shots[0] += 1)
	var walked := 0.0
	var hidden := 0
	var x := player.position.x
	for i in roundi(time * 60.0):
		await _frames(1)
		player.position.x = x
		player.health.fill()
		walked += absf(archer.get_position_delta().x)
		hidden += int(archer.state == KormosArcher.State.DRAW and not archer._on_screen())
	return [shots[0], walked, hidden]


## Ne zaman atmaz, ne zaman yürür
func _check_limits() -> void:
	var archer := (await _stage([ARCHER], [Vector2(SPOT, FLOOR)]))[0] as KormosArcher
	_block(Rect2(SPOT - 12.0, FLOOR - 120.0, 24.0, 8.0), true)
	archer.position = Vector2(SPOT, FLOOR - 120.0)
	await _frames(2)
	archer.position = Vector2(SPOT, FLOOR - 120.0)
	player.place_at(Vector2(SPOT - 34.0, FLOOR))
	archer.awareness.stay_alert()
	await _frames(6)
	var saw := archer.sees_target()
	var seen := await _watch_archer(archer, 3.0)
	_check("60 dereceden dikteki oyuncuyu gorur, bosa atmaz, basamagindan inmez", saw and seen[0] == 0 and archer.position.y < FLOOR - 119.0, seen)
	archer = (await _stage([ARCHER], [Vector2(SPOT, FLOOR)]))[0] as KormosArcher
	_block(Rect2(SPOT - 12.0, FLOOR - 10.0, 24.0, 10.0))
	_block(Rect2(SPOT - 45.0, FLOOR - 140.0, 10.0, 8.0), true)
	archer.position = Vector2(SPOT, FLOOR - 10.0)
	await _frames(2)
	archer.position = Vector2(SPOT, FLOOR - 10.0)
	player.place_at(Vector2(SPOT - 40.0, FLOOR - 140.0))
	archer.awareness.stay_alert()
	await _frames(6)
	saw = archer.sees_target()
	seen = await _watch_archer(archer, 3.0)
	_check("  tepedekine de", saw and seen[0] == 0 and archer.position.y < FLOOR - 9.0 and player.position.y < FLOOR - 139.0, seen)
	archer = await _scene_at(0.0, 140.0)
	archer.awareness.stay_alert()
	var times: Array[float] = []
	archer.loosed.connect(func(_arrow: Arrow) -> void: times.append(Engine.get_physics_frames() / 60.0))
	await _watch_archer(archer, 16.0)
	var waits: Array[float] = []
	for i in range(1, times.size()):
		waits.append(snappedf(times[i] - times[i - 1], 0.01))
	# Atış sonrası hızlandı (toparlanma 0,35, bekleme 0,1 + en çok 0,2; kullanıcı "tepki süresi yavaş"): eskisi 1,8-2,2 idi
	_check("iki atisin arasi hep ayni degil: 1,3-1,6 sn", waits.size() >= 9 and waits.min() > 1.28 and waits.max() < 1.6 and waits.max() - waits.min() > 0.08, waits)
	for gap: float in [8.0, 20.0]:
		archer = await _scene_at(0.0, gap)
		archer.awareness.stay_alert()
		seen = await _watch_archer(archer, 4.0)
		_check("dibindekinden (%.0f) kacmaz, atar" % gap, seen[0] >= 2 and seen[1] < 2.0, seen)
	archer = await _scene_at(0.0, 225.0)
	archer.awareness.stay_alert()
	seen = await _watch_archer(archer, 9.0)
	var gap := archer.position.x - player.position.x
	_check("uzaktaysa iki atis arasinda menziline yurur (110-170)", seen[0] >= 3 and gap >= 108.0 and gap <= 171.0 + KormosArcher.RANGE_SLACK, [seen, gap])
	archer = (await _stage([ARCHER], [Vector2(420.0, FLOOR)]))[0] as KormosArcher
	player.place_at(Vector2(40.0, FLOOR))
	await _frames(3)
	archer.awareness._player = player
	archer.awareness._enter_fight(false)
	seen = await _watch_archer(archer, 2.3)
	_check("gorusunden cikana (380 otede, ekranda) atmaz", seen[0] == 0 and seen[1] < 2.0 and archer._on_screen(), seen)
	archer = (await _stage([ARCHER], [Vector2(660.0, FLOOR)]))[0] as KormosArcher
	player.place_at(Vector2(320.0, FLOOR))
	await _frames(3)
	archer.awareness._player = player
	archer.awareness.stay_alert()
	var hid := not archer._on_screen()
	seen = await _watch_archer(archer, 4.0)
	_check("ekran disindayken germez, girince atar", hid and seen[2] == 0 and seen[0] >= 1, seen)


## Oyuncunun ineceği, duracağı yeri hesaba katar
func _check_foresight() -> void:
	var archer := await _scene_at(96.0, 58.0)
	_block(Rect2(SPOT - 177.0, FLOOR - 60.0, 20.0, 60.0))
	Input.action_press(&"move_left")
	archer.awareness.stay_alert()
	archer.aim.begin(player)
	archer._enter(KormosArcher.State.DRAW)
	await _until(func() -> bool: return archer.aim.is_locked, 60)
	var foot := archer.aim.meeting(player).x
	var ran := player.position.x - foot
	await _until(_is_hurt, 60)
	_check("duvara dogru kosani duvarin dibinde vurur", _is_hurt() and ran > 6.0 and absf(foot - SPOT + 150.0) < 2.0, "kilitte duvara %.0f var, nisan %.0f" % [ran, foot - SPOT])
	archer = await _scene_at(64.0, 130.0)
	archer.awareness.stay_alert()
	archer.aim.begin(player)
	archer._enter(KormosArcher.State.DRAW)
	while not archer.aim.is_locked:
		player.place_at(Vector2(SPOT - 130.0, FLOOR - 70.0))
		await _frames(1)
	await _until(_is_hurt, 60)
	_check("duseni indigi yerde vurur", _is_hurt() and player.position.y > FLOOR - 12.0, roundi(player.position.y - FLOOR))
	await _open_room(1)
	archer = _of(KormosArcher)[0] as KormosArcher
	for enemy: Enemy in _living():
		enemy.set_physics_process(false)
	var stones := world._room.get_children().filter(func(node: Node) -> bool: return node is LeapStone)
	player.place_at(stones[0].position)
	await _frames(20)
	_leap_towards(stones[1].position.x)
	await _until(func() -> bool: return player.state == Player.State.LEAP, 10)
	_release_keys()
	await _frames(8)
	var aimed := archer.aim.meeting(player) - EnemyAwareness.PLAYER_MIDDLE
	await _until(player.is_on_floor, 60)
	_check("tastan sicrayanin inecegi yere nisan alir", player.is_on_floor() and aimed.distance_to(player.position) < 12.0, [aimed.round(), player.position.round()])
	await _flat_room()


## Vurabileceğini hesapladığı duran oyuncuyu gerçekten vurur: 2. ve 3. odanın kendi zemininde, rastgele yerlerde
func _check_sees_what_it_hits() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 7
	for index: int in [1, 2]:
		await _open_room(index)
		var archers := _of(KormosArcher)
		world.fight.set_physics_process(false)      # yeni dalga gelmesin
		for enemy: Enemy in _living():
			enemy.set_physics_process(false)
			if enemy is not KormosArcher:
				enemy.collision_layer = 0
				enemy.position.y -= 1000.0
		var tried := 0
		var hit := 0
		var steep := 0
		var lost: Array[String] = []
		for i in 300:
			var archer := archers[dice.randi() % archers.size()] as KormosArcher
			var spot := _floor_near(archer.global_position + Vector2(dice.randf_range(-230.0, 230.0), dice.randf_range(-150.0, 150.0)))
			if spot == Vector2.INF or spot.distance_to(archer.global_position) < ArcherAim.POINT_BLANK:   # yayının içindekine değmez
				continue
			player.place_at(spot)
			player.health.fill()
			player._iframe_timer = 0.0
			archer._face(signf(spot.x - archer.global_position.x))
			await _frames(2)
			var middle := player.global_position + EnemyAwareness.PLAYER_MIDDLE
			if not player.is_on_floor() or not archer.aim.can_hit(archer.global_position, middle):
				steep += int(archer.aim.can_see(archer.global_position, middle))
				continue
			tried += 1
			archer.aim.begin(player)
			archer._loose()
			var arrow := archer._arrow
			for tick in 90:
				if _is_hurt() or not is_instance_valid(arrow) or arrow.state != Arrow.State.FLYING:
					break
				await _frames(1)
			hit += int(_is_hurt())
			if not _is_hurt():
				lost.append("%s -> %s, %.0f derece" % [archer.global_position.round(), spot.round(), rad_to_deg(archer.aim.angle)])
			if is_instance_valid(arrow):
				arrow.queue_free()
		_check("%d. oda: vurabilecegi duran oyuncuyu vurur" % (index + 1), tried >= 30 and hit == tried, "%d / %d (gordugu ama acisi yetmeyen %d) %s" % [hit, tried, steep, lost.slice(0, 4)])


## Koşan oyuncunun varacağı yere giden yol kapalıysa (kendi basamağının köşesi, üst sahanlığın ucu) ok oraya saplanmaz
func _check_covered_way() -> void:
	for plan: Array in [["cukurda dibine kosana", 0, Vector2(180.0, 512.0), 140.0, 228.0], ["ust sahanligin ucunda gezinene", 1, Vector2(590.0, 144.0), 580.0, 598.0]]:
		await _open_room(2)
		player.place_at(plan[2])
		var archer := _of(KormosArcher)[plan[1]] as KormosArcher
		for enemy: Enemy in _living():
			if enemy != archer:
				enemy.free()
		archer.awareness.stay_alert()
		var fired := [0]
		var ways: Array[float] = []
		archer.loosed.connect(func(arrow: Arrow) -> void:
			var from := arrow.global_position
			fired[0] += 1
			arrow.stuck.connect(func(wall: Dictionary) -> void: ways.append(from.distance_to(wall.position))))
		var hits := 0
		_run_towards(plan[4])
		for tick in 60 * 24:
			if player.position.x > plan[4]:
				_run_towards(plan[3])
			elif player.position.x < plan[3]:
				_run_towards(plan[4])
			await _frames(1)
			hits += int(_is_hurt())
			player.health.fill()
		Input.action_release(&"move_left")
		Input.action_release(&"move_right")
		var shortest: float = ways.min() if ways else INF
		_check("%s atilan ok yakindaki koseye saplanmaz" % plan[0], fired[0] >= 9 and hits >= fired[0] / 4 and shortest > 50.0, "%d ok, %d isabet, en kisa yol %.0f" % [fired[0], hits, shortest])


func _floor_near(spot: Vector2) -> Vector2:
	if spot.x < 20.0 or spot.x > 900.0:
		return Vector2.INF
	var ray := PhysicsRayQueryParameters2D.create(spot, spot + Vector2(0.0, 200.0), 1)
	ray.hit_from_inside = false
	var hit := world.get_world_2d().direct_space_state.intersect_ray(ray)
	return hit["position"] if not hit.is_empty() and hit["normal"].y < -0.5 else Vector2.INF


# ---------------- Asılıp çıkarken ----------------

## Her karede bir darbe ve oklar: asılıp çıkarken ve sonraki 0,1 sn'de hiçbiri işlemez, sonrasında işler; oyuncu yanıp sönmez
func _check_climb_safe() -> void:
	var tries := 0
	var arrows := 0
	var hurt := 0
	var blinks := 0
	var after: Array[int] = []
	for round_index in 24:
		var archer := await _climb_scene()
		var safe_left := 6
		while safe_left > 0:
			if player.state != Player.State.CLIMB:
				safe_left -= 1
			for i in 5:
				tries += 1
				player.take_damage(1, player.global_position.x + (20.0 if i % 2 else -20.0))
			for i in 2:
				var angle := randf_range(-1.0, 1.0)
				var way := Vector2(-cos(angle), -sin(angle))
				var arrow := archer.arrow_scene.instantiate() as Arrow
				arrow.setup(archer, (archer.stats as ArcherStats).arrow, way)
				arrow.position = player.position + EnemyAwareness.PLAYER_MIDDLE - way * 12.0
				world._room.add_child(arrow)
				arrow._passed = false
				arrows += 1
			hurt += int(_is_hurt())
			blinks += int(player._iframe_timer > 0.0)
			await _frames(1)
		for arrow: Node in world._room.get_children().filter(func(node: Node) -> bool: return node is Arrow):
			arrow.free()
		var ticks := 0
		while not _is_hurt() and ticks < 30:
			player.take_damage(1, player.global_position.x + 20.0)
			ticks += 1
			await _frames(1)
		after.append(ticks)
	_check("asilip cikarken ve sonraki 0,1 sn'de darbe islemez", hurt == 0 and tries > 2500 and arrows > 1000, "%d darbe, %d ok, %d isledi" % [tries, arrows, hurt])
	_check("  koruma uzamaz: hemen ardindan islar", after.max() <= 3, after)
	_check("  korunurken yanip sonmez", blinks == 0, blinks)
	player.climb.settings.is_safe = false
	await _climb_scene()
	player.take_damage(1, player.global_position.x + 20.0)
	_check("  ayar kapaliyken (ana oyun) islar", _is_hurt())
	player.climb.settings.is_safe = true
	_check("  ana oyunun verisinde kapali", not (load("res://data/player_ledge.tres") as LedgeClimbSettings).is_safe)
	_check("nisan ana veride kapali, denemede acik", not (load("res://data/enemies/okcu_yeni.tres") as ArcherStats).aims and (_of(KormosArcher)[0].stats as ArcherStats).aims)


func _climb_scene() -> KormosArcher:
	var top := FLOOR - 64.0
	var archer := (await _stage([ARCHER], [Vector2(SPOT + 100.0, FLOOR)]))[0] as KormosArcher
	_block(Rect2(SPOT - 90.0, top, 160.0, 64.0))
	archer.set_physics_process(false)
	player.place_at(Vector2(SPOT - 98.0, top - 200.0))
	await _frames(8)
	player.place_at(Vector2(SPOT - 98.0, top + 26.0))
	Input.action_press(&"move_right")
	await _until(func() -> bool: return player.state == Player.State.CLIMB, 20)
	Input.action_release(&"move_right")
	player._iframe_timer = 0.0
	return archer


# ---------------- Taştan taşa ----------------

## 2. odanın ilk iki taşı arasında 40 sefer: hiç yere basmayan da, taşta soluklanan da darbesiz süremez
func _check_stone_trips() -> void:
	for rest: int in [0, 12]:
		var hits: Array[int] = []
		var arrows := 0
		var done := true
		for number in 6:
			seed(number + 1)
			var seen := await _trips(rest)
			done = done and seen[0] == 40
			hits.append(seen[1])
			arrows += seen[2]
		_check("2. oda, iki tas arasinda 40 sefer, %s: darbesiz surmez" % ("yere basmadan" if rest == 0 else "tasta 0,2 sn durarak"), done and hits.min() > 0 and hits.reduce(func(sum: int, one: int) -> int: return sum + one, 0) >= 9, "6 kosuda isabet %s, %d ok" % [hits, arrows])


## Dönen: [sefer, isabet, ok]
func _trips(rest: int) -> Array:
	await _open_room(1)
	var shots := [0]
	world.fight.loosed.connect(func(_arrow: Arrow) -> void: shots[0] += 1)
	var stones := world._room.get_children().filter(func(node: Node) -> bool: return node is LeapStone)
	player.place_at(stones[0].position)
	await _frames(20)
	var trips := 0
	var hits := 0
	var time := 0
	var at := 0
	var resting := 0
	var was_leaping := false
	while trips < 40 and time < 60 * 60:
		await _frames(1)
		time += 1
		if _is_hurt() or player.global_position.y > 200.0:   # vuruldu ya da dereye düştü: taşına döner
			hits += int(_is_hurt())
			_release_keys()
			player.health.fill()
			player._iframe_timer = 0.0
			player.combat.end(false)
			player.state = Player.State.MOVE
			player.place_at(stones[at].position)
			resting = 30
			continue
		var leaping := player.state == Player.State.LEAP
		var gap := absf(player.global_position.x - stones[1 - at].position.x)
		trips += int(leaping and not was_leaping)
		was_leaping = leaping
		if Input.is_action_pressed(&"dash"):
			Input.action_release(&"dash")
		elif leaping and gap < 8.0 and player.velocity.y > 0.0 or not leaping and player.is_on_floor() and gap < 30.0:
			at = 1 - at                      # vardı
			resting = rest
			was_leaping = false
			_release_keys()
			if rest == 0:
				_leap_towards(stones[1 - at].position.x)
		elif not leaping and player.is_on_floor():
			resting -= 1
			if absf(player.global_position.x - stones[at].position.x) > 10.0:
				_run_towards(stones[at].position.x)
			else:
				_release_keys()
				if resting <= 0 and player.dash._cooldown_timer <= 0.0:
					_leap_towards(stones[1 - at].position.x)
	_release_keys()
	return [trips, hits, shots[0]]


func _leap_towards(x: float) -> void:
	_run_towards(x)
	Input.action_press(&"dash")


func _run_towards(x: float) -> void:
	var right := x > player.global_position.x
	Input.action_release(&"move_left" if right else &"move_right")
	Input.action_press(&"move_right" if right else &"move_left")
