extends "res://tools/check_leap.gd"
## Duvara tek elle tutunma, karşıya kopuş ve kılıcın düz kayaya değmesi, pencere açmaz. Önce düz zeminde kendi duvarları,
## sonra deneme odaları. godot --headless --fixed-fps 60 --path . res://tools/check_wall_kick.tscn

const HOLD := preload("res://data/player_wall_hold.tres")
const FACE := 1200.0                         ## Kendi duvarının sol yüzü
const HALF := 7.0                            ## Oyuncunun yarı eni
const HIGH := 100.0                          ## Havadaki sınamaların başladığı y
const LEDGE := Vector2(752.0, 320.0)         ## 3. oda: çıkıntının ardındaki duvarın yüzü ve çıkıntının zemini
const STEP := Rect2(608.0, 256.0, 48.0, 0.0) ## karşısındaki taşlı basamak
const KEYS: Array[String] = ["duvara", "yok", "karsiya"]
const POSE_FACES: Array[Array] = [[752.0, 1.0, 270.0], [400.0, -1.0, 140.0]]   ## 3. oda: duvarın yüzü, yanı, tutunulan y
const SOLE_BAND := 2.5                       ## Taban, beklenen yükseklikten en çok bu kadar oynar
const WALK_TIME := 60.0                      ## Rastgele gezen oyuncunun her odadaki süresi (sn)
const TURN := 6.0                            ## Bu kadar sürede bir yeniden bir duvarın dibine bırakılır
## Odaların dik yüzleri: x, duvarın yanı, bırakılacağı en yüksek ve en alçak y. İlk iki odadakiler 64 birim boyunda:
## orada hep kenara asılınır, tutunulan duvar yalnız 3. odadadır
const FACES: Array[Array] = [
	[[656.0, 1.0, 150.0, 185.0], [672.0, -1.0, 150.0, 210.0]],
	[[176.0, -1.0, 185.0, 218.0], [576.0, 1.0, 185.0, 218.0]],
	[[752.0, 1.0, 180.0, 298.0], [384.0, 1.0, 95.0, 190.0], [400.0, -1.0, 95.0, 170.0], [848.0, 1.0, 200.0, 360.0], [784.0, -1.0, 200.0, 330.0]],
]
const PLANK := Rect2(528.0, 272.0, 32.0, GroundSteps.PLANK_DEEP)   ## 3. odanın katı tahta basamağı
const SHAFT := Rect2(784.0, 144.0, 64.0, 240.0)    ## 3. oda: sahanlığın altındaki tünelden girilen baca; üstü tek yönlü kapak

var is_wooden: bool = false                  ## Bu maddelerde kütük duvar kütük kalır
var dice := RandomNumberGenerator.new()
var heard: Dictionary[StringName, int] = {}


func _run() -> void:
	dice.seed = 7
	ground = Node2D.new()
	add_child(ground)
	_box(Rect2(-1000.0, FLOOR, 6000.0, 60.0))
	player = (load(PLAYER) as PackedScene).instantiate() as Player
	ground.add_child(player)
	await _check_main_game()
	PlayerWallHold.on(player, HOLD)
	await _check_grip()
	await _check_not_a_wall()
	await _check_ledge_first()
	await _check_exits()
	await _check_hurt()
	await _check_flight()
	await _check_one_wall()
	await _check_two_walls()
	await _check_early_press()
	ground.queue_free()
	await _frames(2)
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _check_picture()
	await _check_camera()
	await _check_showcase()
	await _check_curtain()
	await _check_blade()
	await _check_pose()
	await _check_rock()
	await _check_wood()
	await _check_marks()
	await _check_reach()
	await _check_mark_limit()
	await _check_shaft()
	await _check_look_up()
	await _check_wanderer()
	_release_all()
	_finish()


# ---------------- Yardımcılar ----------------

func _tall_wall(face: float = FACE, towards: float = 1.0) -> void:
	_wall(Rect2(face if towards > 0.0 else face - 64.0, -900.0, 64.0, 900.0 + FLOOR))


func _key(towards: float) -> StringName:
	return &"move_right" if towards > 0.0 else &"move_left"


## Havaya; basılan yerin payı (coyote) bitmiş olarak
func _drop_in(x: float, y: float, speed: float = 0.0) -> void:
	player.place_at(Vector2(x, y - 300.0))
	await _frames(8)
	player.place_at(Vector2(x, y))
	player.velocity.x = speed


## Havaya, duvarın dibine; yön tuşu ona basılı. Tutununca döner
func _hold(y: float = HIGH, face: float = FACE, towards: float = 1.0) -> bool:
	player.place_at(Vector2(face - towards * (HALF + 1.0), y))
	Input.action_press(_key(towards))
	return await _until(func() -> bool: return player.state == Player.State.WALL, 5)


func _held(y: float = HIGH) -> bool:
	await _fresh(FACE - 60.0)
	_tall_wall()
	await _frames(2)
	var held := await _hold(y)
	await _frames(6)
	return held


## Basışı oyuncunun gördüğü ilk karenin sonunda döner (motor, basışı bir sonraki karede gösterir)
func _press(action: StringName) -> void:
	Input.action_press(action)
	await _frames(2)


## Yön tuşu ise hemen görünür: ilk karenin sonunda döner
func _steer(action: StringName) -> void:
	Input.action_press(action)
	await _frames(1)


func _set_key(key: String, towards: float) -> void:
	Input.action_release(&"move_left")
	Input.action_release(&"move_right")
	if key != "yok":
		Input.action_press(_key(towards if key == "duvara" else -towards))


func _jump_off(short: bool = false) -> void:
	await _press(&"jump")
	if short:
		Input.action_release(&"jump")


## Yeniden tutunana, inene ya da asılana dek; geçen kare
func _fly(limit: int = 150) -> int:
	for i in limit:
		if player.state == Player.State.WALL or player.state == Player.State.CLIMB or player.is_on_floor():
			return i
		await _frames(1)
	return limit


# ---------------- Ana oyun ----------------

func _check_main_game() -> void:
	var paths := []
	for with_wall: bool in [false, true]:
		await _fresh(FACE - HALF)
		if with_wall:
			_tall_wall()
			await _frames(2)
		var path := PackedFloat32Array()
		await _press(&"jump")
		for i in 60:
			if i == 12 or i == 24:
				Input.action_release(&"jump")
				await _press(&"jump")
			else:
				await _frames(1)
			path.append(player.global_position.y)
		paths.append(path)
	_check("ana oyun: duvarin dibinde havada zipla tusu bir sey yapmaz", player.wall_hold == null and paths[0] == paths[1] and player.is_on_floor())
	await _fresh(FACE - HALF - 20.0)
	_tall_wall()
	await _frames(2)
	Input.action_press(&"move_right")
	await _press(&"jump")
	var gripped := false
	for i in 70:
		gripped = gripped or player.state != Player.State.MOVE
		await _frames(1)
	_check("ana oyun: duvara tutunulmaz", not gripped and player.is_on_floor())


# ---------------- Tutunma ----------------

func _check_grip() -> void:
	await _fresh(FACE - HALF - 14.0)
	_tall_wall()
	await _frames(2)
	Input.action_press(&"move_right")
	await _press(&"jump")
	var early := false
	var top := 0.0
	for i in 40:
		if player.state == Player.State.WALL:
			break
		top = maxf(top, FLOOR - player.global_position.y)
		early = early or player.velocity.y < 0.0 and player.state == Player.State.WALL
		await _frames(1)
	_check("yukselirken tutunmaz, tepede tutunur", player.state == Player.State.WALL and not early and top > 47.0, "%.1f birim" % top)
	var spot := player.global_position
	_set_key("yok", 1.0)
	await _frames(300)
	_check("  tus birakilinca da durur, 5 sn kaymaz", player.state == Player.State.WALL and absf(player.global_position.y - spot.y) < 0.01 and player.facing == 1.0,
			"%.2f birim" % (player.global_position.y - spot.y))
	_check("  govdesi duvarda", absf(FACE - HALF - player.global_position.x) < 0.3, "%.2f" % (FACE - HALF - player.global_position.x))
	await _fresh(FACE - 60.0)
	_tall_wall()
	await _frames(2)
	await _drop_in(FACE - HALF - 1.0, HIGH)
	await _fly()
	_check("yon tusu ve hizi yoksa tutunmaz, duser", player.is_on_floor())
	await _drop_in(FACE - HALF - 9.0, HIGH, 110.0)
	await _fly()
	_check("tus yokken duvara dogru giden tutunur", player.state == Player.State.WALL)
	for one: Array in [[19.0, false], [27.0, true]]:
		await _held()
		player.place_at(Vector2(FACE - HALF - 1.0, FLOOR - float(one[0])))
		await _fly(6)
		_check("ayagi yerden %d yukarida: %s" % [one[0], "tutunur" if one[1] else "tutunmaz"], (player.state == Player.State.WALL) == bool(one[1]))
	await _fresh(FACE - 60.0)
	_tall_wall()
	await _frames(2)
	Input.action_press(&"move_down")
	_check("asagi basiliyken tutunmaz", not await _hold())
	await _fresh(FACE - 90.0)
	_tall_wall()
	await _frames(2)
	player.place_at(Vector2(FACE - 60.0, HIGH))
	await _tap(&"dash")
	await _fly()
	_check("havada dash duvarda bitince tutunur", player.state == Player.State.WALL and not player.dash.is_full(), "dash hakki geri gelmedi")
	_stone(FACE - 90.0)
	await _fresh(FACE - 90.0)
	_tall_wall()
	_stone(FACE - 90.0)
	await _frames(3)
	await _tap(&"dash")
	await _fly()
	_check("bosa tas atilisi duvarda bitince tutunur", player.state == Player.State.WALL and player.leap._thrown_by == 0, "%.0f yukarida" % (FLOOR - player.global_position.y))


func _check_not_a_wall() -> void:
	await _fresh(FACE - 60.0)
	_tall_wall()
	await _frames(2)
	player.wall_hold.edges = Vector2(-INF, FACE)
	_check("odanin siniri tutulmaz", not await _hold())
	player.wall_hold.edges = Vector2(-INF, INF)
	await _fresh(FACE - 60.0)
	var step := _box(Rect2(FACE, HIGH - 60.0, 64.0, 120.0))
	made.append(step)
	(step.get_child(0) as CollisionShape2D).one_way_collision = true
	await _frames(2)
	_check("basamagin yani tutulmaz", not await _hold())
	await _fresh(FACE - 60.0)
	_enemy(KORMOS, FACE + 9.0, HIGH + 4.0)
	await _frames(2)
	_check("dusman tutulmaz", not await _hold())
	await _fresh(FACE - 60.0)
	_wall(Rect2(FACE, HIGH - 30.0, 64.0, FLOOR - HIGH + 30.0))
	await _frames(2)
	player.climb.ledge_climb_enabled = false
	_check("elin degecegi yer bossa tutunulmaz", not await _hold())
	player.climb.ledge_climb_enabled = true


func _check_ledge_first() -> void:
	await _fresh(FACE - HALF - 14.0)
	_wall(Rect2(FACE, FLOOR - 88.0, 64.0, 88.0))
	await _frames(2)
	Input.action_press(&"move_right")
	await _press(&"jump")
	await _fly()
	_check("kenara yetisiyorsa asilir", player.state == Player.State.CLIMB)
	await _fresh(FACE - HALF - 14.0)
	_wall(Rect2(FACE, FLOOR - 48.0, 64.0, 48.0))
	await _frames(2)
	Input.action_press(&"move_right")
	await _jump_off(true)
	await _frames(6)
	Input.action_press(&"jump")
	await _frames(3)
	Input.action_release(&"jump")
	var away := false
	for i in 40:
		away = away or player.velocity.x < 0.0
		await _frames(1)
	_check("ustune cikacagi basamakta ikinci basis onu geri atmaz", not away)
	for far: Array in [[60.0, Player.State.CLIMB, "kenari tutacaksa geri atmaz, asilir"], [110.0, Player.State.MOVE, "kenara yetismeyecekse kopar"]]:
		await _fresh(FACE - 60.0)
		_wall(Rect2(FACE, HIGH - 40.0, 64.0, FLOOR - HIGH + 40.0))
		await _frames(2)
		await _drop_in(FACE - HALF - 1.0, HIGH - 40.0 + float(far[0]))
		player.velocity.y = -180.0
		Input.action_press(&"move_right")
		await _press(&"jump")
		await _until(func() -> bool: return player.state == Player.State.CLIMB or player.velocity.x < 0.0, 20)
		_check("  yukselirken basan, ust kenar %d yukarida: %s" % [far[0], far[2]], player.state == far[1])


# ---------------- Çıkışlar ----------------

func _check_exits() -> void:
	for key: String in KEYS:
		await _held()
		_set_key(key, 1.0)
		await _press(&"jump")
		_check("zipla (%s): ilk karede kopar" % key, player.state == Player.State.MOVE and is_equal_approx(player.velocity.x, -HOLD.speed) and player.velocity.y < -250.0 and player.facing == -1.0, player.velocity)
	for late: Array in [[5, true], [9, false]]:
		await _held()
		_set_key("yok", 1.0)
		await _steer(&"move_left")
		var left := player.state == Player.State.MOVE and player.facing == -1.0 and player.velocity.x < 0.0
		await _frames(int(late[0]) - 2)
		await _press(&"jump")
		_check("karsi yon: ilk karede birakir; %d kare sonra zipla: %s" % [late[0], "tam kopar" if late[1] else "gec"], left and (player.velocity.x == -HOLD.speed) == bool(late[1]), player.velocity)
	await _held()
	var from := player.global_position.y
	await _steer(&"move_down")
	var began := player.global_position.y > from
	await _frames(29)
	var gone := player.global_position.y - from
	Input.action_release(&"move_down")
	await _frames(2)
	var stopped := player.global_position.y
	await _frames(30)
	_check("asagi: basiliyken iner, birakinca tutunur", began and absf(gone - HOLD.slide_speed * 0.5) < 3.0 and player.state == Player.State.WALL and player.global_position.y == stopped, "yarim sn'de %.0f birim" % gone)
	Input.action_press(&"move_down")
	_check("  yere kadar iner", await _until(func() -> bool: return player.is_on_floor() and player.state == Player.State.MOVE, 120))
	await _held()
	Input.action_press(&"move_down")
	await _press(&"attack")
	_check("asagi + vurus: ilk karede yere cakis", player.state == Player.State.PLUNGE)
	await _held()
	await _press(&"dash")
	_check("dash (tus duvara basili): ilk karede acik yana", player.state == Player.State.DASH and player.dash.direction == -1.0)
	await _until(func() -> bool: return player.state != Player.State.DASH, 20)
	await _frames(4)
	_check("  bitince duvara geri donmez", player.facing == -1.0 and player.velocity.x <= 0.0)
	await _held()
	await _press(&"attack")
	_check("vurus (tus duvara basili): ilk karede acik yana", player.state == Player.State.ATTACK and player.combat.move == PlayerCombat.Move.AIR and player.combat.facing == -1.0)
	await _held()
	player.dash._air_available = false
	await _tap(&"dash", 2)
	_check("dash hakki yoksa dash tusu birakmaz", player.state == Player.State.WALL)
	await _held()
	for i in 2:
		Input.action_release(&"move_right")
		await _frames(2)
		await _press(&"move_right")
	await _frames(2)
	_check("duvara cift basis dash sayilmaz", player.state == Player.State.WALL and player.dash.is_full())


func _check_hurt() -> void:
	await _held()
	player.take_damage(1, FACE - 60.0)
	_check("darbe isler ve dusurur", player.state == Player.State.HURT and player.health.hp == player.health.max_hp - 1)
	var again := false
	for i in 120:
		again = again or player.state == Player.State.WALL
		await _frames(1)
	_check("  tus basili kalsa da yere dek duser", not again and player.is_on_floor())
	await _held()
	player.take_damage(1, FACE - 60.0)
	await _until(func() -> bool: return player.state == Player.State.MOVE and player.velocity.y >= 0.0, 40)
	Input.action_release(&"move_right")
	await _frames(1)
	Input.action_press(&"move_right")
	_check("  yeniden basinca yeniden tutunur", await _until(func() -> bool: return player.state == Player.State.WALL, 4))
	await _fresh(FACE - 60.0)
	var wall := _box(Rect2(FACE, -200.0, 16.0, 200.0 + FLOOR))
	await _frames(2)
	await _hold()
	wall.queue_free()
	await _frames(3)
	_check("tuttugu duvar yikilinca duser", player.state == Player.State.MOVE and player.velocity.y > 0.0)


# ---------------- Uçuş ----------------

func _check_flight() -> void:
	var reached: Array[float] = []
	var tops: Array[float] = []
	for key: String in KEYS:
		for short: bool in [true, false]:
			await _held(FLOOR - 60.0)
			_set_key(key, 1.0)
			var from := player.global_position
			await _jump_off(short)
			var slow := false
			var top := from.y
			for i in 150:
				if player.is_on_floor():
					break
				slow = slow or not is_equal_approx(player.velocity.x, -HOLD.speed)
				top = minf(top, player.global_position.y)
				await _frames(1)
			reached.append(from.x - player.global_position.x)
			tops.append(from.y - top)
			_check("ucus (%s, %s basis): hizi dusmez" % [key, "kisa" if short else "uzun"], not slow, "%.0f uzaga, %.1f yukari" % [reached[-1], tops[-1]])
	_check("  altisi da ayni yere iner", reached.max() - reached.min() < 1.0 and tops.max() - tops.min() < 1.0 and tops.min() > 45.0)
	await _held()
	var from := player.global_position
	await _jump_off()
	await _frames(12)
	Input.action_release(&"move_right")
	await _frames(2)
	await _press(&"move_right")
	await _fly()
	_check("taze geri basis duvara dondurur", player.state == Player.State.WALL and player.global_position.y > from.y, "%.0f asagida" % (player.global_position.y - from.y))
	await _held()
	from = player.global_position
	Input.action_press(&"jump")
	await _frames(12)
	Input.action_release(&"move_right")
	await _frames(1)
	Input.action_press(&"move_right")
	await _frames(1)
	Input.action_release(&"jump")
	var peak := from.y
	for i in 30:
		peak = minf(peak, player.global_position.y)
		await _frames(1)
	_check("geri basarken ziplamayi birakmak da yukselisi kesmez", from.y - peak > 45.0, "%.1f yukari" % (from.y - peak))


## En erken geri basisla. dash_on: kacinci donuste havadaki dash da kullanilir (-1: hic)
func _climb_alone(times: int, dash_on: int) -> Array[float]:
	await _held(-300.0)
	var heights: Array[float] = [player.global_position.y]
	for i in times:
		await _jump_off()
		Input.action_release(&"move_right")
		await _frames(9)
		Input.action_press(&"move_right")
		Input.action_release(&"jump")
		if i == dash_on:
			await _frames(6)
			Input.action_press(&"dash")
		await _fly()
		Input.action_release(&"dash")
		await _frames(4)
		heights.append(player.global_position.y)
	return heights


func _check_one_wall() -> void:
	var heights := await _climb_alone(5, -1)
	var falls := range(1, heights.size()).all(func(i: int) -> bool: return heights[i] > heights[i - 1] + 5.0)
	_check("tek duvarda 5 kez kop, geri don: her seferinde daha alcakta", falls and player.state == Player.State.WALL, heights.map(func(y: float) -> int: return roundi(heights[0] - y)))
	heights = await _climb_alone(5, 1)
	var rises := range(1, heights.size()).filter(func(i: int) -> bool: return heights[i] < heights[i - 1]).size()
	_check("  dash'le en cok bir kez yukselir", rises <= 1 and heights[-1] > heights[0], heights.map(func(y: float) -> int: return roundi(heights[0] - y)))


func _check_two_walls() -> void:
	for gap: float in [48.0, 64.0, 80.0, 96.0]:
		for fluid: bool in [false, true]:
			await _fresh(FACE - 300.0)
			_tall_wall(FACE)
			_tall_wall(FACE - gap, -1.0)
			await _frames(2)
			await _hold(FLOOR - 60.0)
			var gains: Array[int] = []
			var waited := 0
			for i in 5:
				var from := player.global_position.y
				await _jump_off(true)
				var side := player.facing
				if fluid:                    # tutunmayi beklemez: duvara deger degmez basar
					await _until(func() -> bool: return (FACE - gap / 2.0 - player.global_position.x) * -side > gap / 2.0 - HALF - 14.0, 60)
					Input.action_press(&"jump")
					await _until(func() -> bool: return player.velocity.x * side < 0.0 or player.state == Player.State.WALL, 12)
					Input.action_release(&"jump")
					waited += int(player.state == Player.State.WALL)
					gains.append(roundi(from - player.global_position.y))
					await _frames(2)
					continue
				await _fly()
				gains.append(roundi(from - player.global_position.y))
				await _frames(3)
			if fluid:
				_check("  beklemeden: hic tutunmadan ziplar", waited == 0 and gains.max() > 0, gains)
			else:
				_check("%d aralik: duvar, duvar, duvar; tus hic degismeden" % gap, player.state == Player.State.WALL and gains.min() >= 30, gains)
	await _fresh(FACE - 300.0)
	_tall_wall(FACE)
	_tall_wall(FACE - 144.0, -1.0)
	await _frames(2)
	await _hold(HIGH)
	await _jump_off()
	await _fly()
	_check("144 aralik: karsida daha alcakta", player.state == Player.State.WALL and player.global_position.y > HIGH + 20.0, "%.0f" % (HIGH - player.global_position.y))


func _check_early_press() -> void:
	for before: int in [2, 6]:
		await _fresh(FACE - 60.0)
		_tall_wall()
		await _frames(2)
		await _drop_in(FACE - HALF - 3.0 - (before + 1) * 2.17, HIGH, 130.0)
		Input.action_press(&"move_right")
		await _press(&"jump")
		var held := false
		await _until(func() -> bool: return player.velocity.x < -100.0 or player.state == Player.State.WALL, 12)
		held = player.state == Player.State.WALL
		_check("duvara degmeden %d kare once basan tutunmadan kopar" % before, not held and player.velocity.x == -HOLD.speed, player.velocity)
	await _fresh(FACE - HALF)
	_tall_wall()
	await _frames(2)
	Input.action_press(&"move_right")
	await _jump_off()
	await _until(func() -> bool: return FLOOR - player.global_position.y > HOLD.floor_gap, 20)
	Input.action_release(&"jump")
	await _frames(1)
	var rising := player.velocity.y < 0.0
	await _press(&"jump")
	_check("yukselirken duvarin dibinde basan hemen kopar", rising and player.state == Player.State.MOVE and player.velocity.x == -HOLD.speed, "%.0f yukarida" % (FLOOR - player.global_position.y))


# ---------------- Odalar ----------------

func _calm(index: int) -> void:
	_release_all()
	world.load_room(index)
	await _frames(6)
	world.fight.set_physics_process(false)
	for enemy: Enemy in _living():
		enemy.set_physics_process(false)
	player.combat.end(false)
	player.combat.drop_buffer()
	player.state = Player.State.MOVE
	player.health.fill()
	player.dash.refill()
	if not is_wooden:                            # kaya maddeleri kaya duvarda ölçülür: 3. odanın iki duvarı artık kütük
		world.smash.watch.timber._logs.clear()


func _check_picture() -> void:
	await _calm(2)
	for key: String in KEYS:
		for short: bool in [true, false]:
			var landed := 0
			var missed := []
			for y in range(272, 301, 4):
				_release_all()
				await _frames(2)
				await _hold(y, LEDGE.x)
				await _frames(3)
				_set_key(key, 1.0)
				await _jump_off(short)
				await _until(func() -> bool: return player.is_on_floor() and player.state == Player.State.MOVE, 120)
				var foot := player.global_position
				if absf(foot.y - STEP.position.y) < 0.5 and foot.x > STEP.position.x - HALF and foot.x < STEP.end.x + HALF + 0.5:
					landed += 1
				else:
					missed.append([y, foot.round()])
			_check("resimdeki yer (%s, %s basis): tasli basamaga iner" % [key, "kisa" if short else "uzun"], landed == 8, "%d / 8 %s" % [landed, missed])


func _check_camera() -> void:
	await _calm(2)
	player.place_at(LEDGE + Vector2(-26.0, 0.0))
	await _frames(40)
	Input.action_press(&"move_right")
	await _jump_off()
	await _fly()
	await _frames(60)
	var view := Rect2(_camera_corner(), VIEW)
	_check("tutunurken karsidaki basamak ve ustu gorunur", player.state == Player.State.WALL and view.has_point(STEP.get_center() - Vector2(0.0, 60.0)) and view.has_point(player.global_position + Vector2(0.0, 40.0)),
			"%.0f - %.0f, oyuncu %.0f" % [view.position.y, view.end.y, player.global_position.y])


## Çıkıntıdan zıpla, tutun, karşıya kop, taşın üstünden geçerken dash: Okçu'nun üstüne
func _check_showcase() -> void:
	var slams := 0
	var tries := 0
	for start: float in [714.0, 724.0, 734.0]:
		for wait: int in [4, 14, 24]:
			for late: float in [-10.0, 0.0, 10.0]:
				await _calm(2)
				var archer := _living().filter(func(enemy: Enemy) -> bool: return enemy.global_position.distance_to(Vector2(464, 256)) < 30.0)[0] as Enemy
				var slammed: Array[bool] = [false]
				player.combat.slammed.connect(func(hit: bool) -> void: slammed[0] = slammed[0] or hit, CONNECT_ONE_SHOT)
				player.place_at(Vector2(start, LEDGE.y))
				await _frames(4)
				Input.action_press(&"move_right")
				await _jump_off()
				await _until(func() -> bool: return player.state == Player.State.WALL, 60)
				Input.action_release(&"jump")
				await _frames(wait)
				await _jump_off(true)
				Input.action_release(&"move_right")
				await _until(func() -> bool: return player.global_position.x < 632.0 + late, 60)
				await _tap(&"dash")
				await _until(func() -> bool: return player.state == Player.State.ATTACK, 60)
				await _frames(4)
				tries += 1
				slams += int(archer.dead or slammed[0])
				for one: Dictionary in player.combat.slammed.get_connections():
					if (one.flags & CONNECT_ONE_SHOT) != 0:
						player.combat.slammed.disconnect(one.callable)
	_check("vitrin zinciri: tutun, karsiya kop, tasi havada yakala, Okcu'nun ustune cakil", slams == tries, "%d / %d" % [slams, tries])


func _check_curtain() -> void:
	await _calm(0)
	var curtain := _all("CrackedWall")[0] as CrackedWall
	curtain.size.y = 200.0
	var shape := curtain.get_child(0) as CollisionShape2D
	(shape.shape as RectangleShape2D).size.y = 200.0
	shape.position.y = -100.0
	_listen()
	await _frames(2)
	var held := await _hold(curtain.global_position.y - 60.0, curtain.box().position.x)
	_check("catlak perdeye tutunulur, kiymik kopar", held and heard.get(&"kiymik", 0) == 1 and curtain.is_whole, heard)
	await _frames(6)
	_check("  perdede tas dudagi ve catlak yok", not world.smash.rock_touch.lip.is_out() and world.smash.watch.cracks.count() == 0)
	world.smash.watch._break_wall(curtain, Blow.create(Blow.Kind.HEAVY, curtain.box(), 1.0, curtain.box()))
	await _frames(3)
	_check("  perde yikilinca duser, geride iz kalmaz", player.state == Player.State.MOVE and player.velocity.y > 0.0 and world.smash.watch.cracks.count() == 0 and world.smash.watch.cracks.hollows.count() == 0)


# ---------------- Kılıç kayaya değince ----------------

## Bundan sonra çalan sesleri sayar
func _listen() -> void:
	heard.clear()
	for kind: StringName in world.smash.watch.sounds.sounds:
		var voice := world.smash.watch.sounds.sounds[kind]
		if voice.played.get_connections().is_empty():
			voice.played.connect(func(_variant: int, _pitch: float, _db: float) -> void: heard[kind] = heard.get(kind, 0) + 1)


## Bir savuruş; [çıkan taş sesi, kopan tane, süren kare]
func _swing(action: StringName = &"attack", frames: int = 40) -> Array[int]:
	var crumbs := world.smash.rock_touch.crumbs
	crumbs.clear()
	_listen()
	await _press(action)
	Input.action_release(action)
	var grains := 0
	var lasted := 0
	for i in frames:
		grains = maxi(grains, crumbs.count())
		lasted += int(player.combat.is_attacking())
		await _frames(1)
	return [heard.get(&"kaya", 0), grains, lasted]


func _check_blade() -> void:
	await _calm(2)
	player.place_at(Vector2(LEDGE.x - 18.0, LEDGE.y))
	player.facing = 1.0
	await _frames(4)
	var blade := world.smash.watch.settings.blade_crumbs
	var touch := await _swing()
	_check("kilic kayaya degince: bir ses, 3-5 kirinti", touch[0] == 1 and touch[1] == blade.crumbs + blade.ash and blade.crumbs >= 3 and blade.crumbs <= 5, touch)
	_check("  taneler oyuncuya dogru sicrar", blade.strays == 0.0 and blade.side_speed.x > 0.0)
	player.facing = -1.0
	player.place_at(Vector2(LEDGE.x - 18.0, LEDGE.y))
	await _frames(4)
	var free := await _swing()
	_check("bosa savurusta ses de kirinti da yok", free[0] == 0 and free[1] == 0, free)
	_check("  kayaya degmek vurusu yavaslatmaz", free[2] == touch[2], [touch[2], free[2]])
	player.place_at(Vector2(LEDGE.x - 34.0, LEDGE.y))
	player.facing = 1.0
	await _frames(4)
	_check("kilicin yetismedigi kaya susar", (await _swing())[0] == 0)
	for i in 3:
		player.place_at(Vector2(LEDGE.x - 18.0, LEDGE.y))
		player.facing = 1.0
		await _frames(30)
	_listen()
	for i in 3:
		await _tap(&"attack", 14)
	await _frames(30)
	_check("uc vurusluk komboda uc ses", heard.get(&"kaya", 0) == 3, heard)
	player.facing = 1.0
	player.place_at(Vector2(LEDGE.x - 18.0, LEDGE.y - 30.0))
	_check("havada vurus da deger", (await _swing())[0] == 1)
	player.place_at(Vector2(LEDGE.x - 18.0, LEDGE.y))
	player.facing = 1.0
	await _frames(4)
	player.combat.start_heavy(1.0)
	player.state = Player.State.ATTACK
	var heavy := await _swing(&"soothe", 45)
	_check("agir vurus: bir ses, daha cok kirinti", heavy[0] == 1 and heavy[1] > touch[1], heavy)
	Input.action_press(&"move_down")
	player.place_at(Vector2(LEDGE.x - 18.0, LEDGE.y - 40.0))
	await _frames(2)
	_check("yere cakis kayaya degme sayilmaz", (await _swing())[0] == 0)
	Input.action_release(&"move_down")
	await _frames(20)
	var enemy := _enemy_in_room(Vector2(LEDGE.x - 10.0, LEDGE.y))
	player.place_at(Vector2(LEDGE.x - 24.0, LEDGE.y))
	player.facing = 1.0
	await _frames(4)
	var hp := enemy.hp
	var struck := await _swing()
	_check("dusmana inen savurusta taş sesi yok", enemy.hp < hp and struck[0] == 0, [hp - enemy.hp, struck])
	enemy.queue_free()
	player.place_at(Vector2(16.0 + 18.0, 512.0))
	player.facing = -1.0
	await _frames(4)
	_check("odanin gorunmez siniri susar", (await _swing())[0] == 0)
	await _calm(0)
	var curtain := _all("CrackedWall")[0] as CrackedWall
	player.place_at(Vector2(curtain.box().position.x - 18.0, curtain.global_position.y))
	player.facing = 1.0
	await _frames(4)
	var chipped := await _swing()
	_check("catlak perdede yalniz kiymik", chipped[0] == 0 and heard.get(&"kiymik", 0) == 1, heard)
	var rules := world.smash.watch.sounds.rules
	_check("uc cesit taş sesi, isabetten belirgin kisik", (world.smash.watch.sounds.sounds[SmashSounds.ROCK] as VariedSound).variants.size() == 3 and rules.rock_db <= -10.0 and rules.heavy_rock_db <= -8.0)
	await _calm(2)
	_listen()
	await _hold(280.0, LEDGE.x)
	await _frames(20)
	var grip := heard.duplicate()
	await _jump_off()
	await _frames(20)
	_check("tutununca kiymik, koparken taş sesi: birer kez", grip == {&"kiymik": 1} and heard == {&"kiymik": 1, &"kaya": 1}, heard)


func _enemy_in_room(place: Vector2) -> Enemy:
	var enemy := (load(KORMOS) as PackedScene).instantiate() as Enemy
	enemy.position = place
	enemy.max_hp = 99
	world._room.add_child(enemy)
	enemy.set_physics_process(false)
	return enemy


# ---------------- Görünüş ----------------

func _check_pose() -> void:
	var shown: Array[Array] = []
	for one: Array in POSE_FACES:
		shown.append(await _check_order(one[0], one[1], one[2]))
	_check("  iki yone de ayni", shown[0] == shown[1], shown)
	await _check_short_touch()
	await _check_late_kick()
	await _check_slide()


## Son çizilen: klip, kare, çizimin duvara doğru kayması
func _drawn(towards: float) -> Array:
	return [player.visual.clip.clip_name, player.visual.frame, snappedf(player.visual.position.x * towards, 0.01)]


func _draws(count: int, towards: float) -> Array[Array]:
	var list: Array[Array] = []
	for i in count:
		list.append(_drawn(towards))
		await _frames(1)
	return list


## Klip adları, art arda kaçar kare: ["wall_catch 13", ...]
func _runs(list: Array[Array]) -> Array[String]:
	var runs: Array[String] = []
	var count := 0
	for i in list.size():
		count += 1
		if i == list.size() - 1 or list[i + 1][0] != list[i][0]:
			runs.append("%s %d" % [list[i][0], count])
			count = 0
	return runs


## Yakala, asılı kal, it; iki taban itiş boyunca kayada. Çizilenleri döner
func _check_order(face: float, towards: float, y: float) -> Array:
	var where := "sagda" if towards > 0.0 else "solda"
	await _calm(2)
	await _hold(y, face, towards)
	var held := await _draws(20, towards)
	_check("duvar %s: yakalar, sonra asili kalir" % where, _runs(held) == (["wall_catch 13", "wall_hold 7"] as Array[String]), _runs(held))
	_check("  cizim sicramadan duvara oturur", absf(held[0][2]) < 0.1 and absf(held[8][2]) < 0.3 and range(1, 20).all(func(i: int) -> bool: return absf(held[i][2] - held[i - 1][2]) < 1.0),
			held.slice(0, 5).map(func(one: Array) -> float: return one[2]))
	var rest := _soles(face, towards, HOLD.hold_soles, player.global_position.y)
	_check("  asiliyken iki taban da kayada", rest.x > 1.0 and rest.x < 2.6 and rest.y > 1.0 and rest.y < 2.6, rest)
	var root := player.global_position.y
	await _jump_off()
	var pushed: Array[Array] = []
	var soles: Array[Vector2] = []
	for i in 13:
		pushed.append(_drawn(towards))
		if i < 4:
			soles.append(_soles(face, towards, HOLD.kick_soles, root))
		await _frames(1)
	_check("  iter, sonra yukselir", _runs(pushed) == (["wall_kick 9", "jump_rise 4"] as Array[String]) and pushed[0][1] == 0 and pushed[9][1] >= 3, [_runs(pushed), pushed[9][1]])
	var fixed := soles.all(func(sole: Vector2) -> bool: return minf(sole.x, sole.y) > 1.0 and maxf(sole.x, sole.y) < 2.6 and sole.distance_to(soles[0]) < 0.5)
	_check("  iterken iki taban 4 adim boyunca kayada, yerinde", fixed, soles)
	return [held, pushed]


## Çizmelerin duvara en yakın pikselleri yüzden ne kadar içeride (birim; eksi: boşlukta): kökten heights kadar yukarıdaki iki bantta
func _soles(face: float, towards: float, heights: Vector2, root: float) -> Vector2:
	var sheet := player.visual.layer_skin(&"boots").sheet_for(player.visual.clip.clip_name)
	var region := sheet.region(player.visual.clip.cell_of(player.visual.frame))
	var image := sheet.texture.get_image()
	var deepest := Vector2(-INF, -INF)
	for y in int(region.size.y):
		for x in int(region.size.x):
			if image.get_pixel(int(region.position.x) + x, int(region.position.y) + y).a < 0.5:
				continue
			var spot := Vector2(sheet.cell.position) + Vector2(x + 0.5, y + 0.5)
			var at := player.visual.global_position + Vector2(spot.x * player.facing, spot.y) * player.visual.pixel_scale
			for i in 2:
				if absf(root - at.y - heights[i]) < SOLE_BAND:
					deepest[i] = maxf(deepest[i], (at.x - face) * towards)
	return deepest


func _check_short_touch() -> void:
	for wait: int in [0, 2, 6]:
		await _calm(2)
		await _hold(270.0, LEDGE.x)
		await _frames(wait)
		await _jump_off(true)
		var list := await _draws(12, 1.0)
		_check("%d kare tutunup kopan takilmaz: hemen iter, sonra yukselir" % wait, _runs(list) == (["wall_kick 9", "jump_rise 3"] as Array[String]) and list[0][1] == 0, _runs(list))
	await _calm(2)
	await _hold(270.0, LEDGE.x)
	await _frames(2)
	_set_key("karsiya", 1.0)
	await _frames(1)
	var left := await _draws(3, 1.0)
	_check("dokunup birakan hemen duser", _runs(left) == (["jump_fall 3"] as Array[String]), left)
	await _calm(2)
	player.place_at(Vector2(LEDGE.x - 60.0, 230.0))
	await _frames(8)                         # basılan yerin payı bitsin
	player.place_at(Vector2(LEDGE.x - HALF - 12.0, 270.0))
	player.velocity.x = 130.0
	Input.action_press(&"move_right")
	await _press(&"jump")
	await _until(func() -> bool: return player.velocity.x < -100.0 or player.state == Player.State.WALL, 12)
	var straight := await _draws(12, 1.0)
	_check("tutunmadan kopan da iter", _runs(straight) == (["wall_kick 9", "jump_rise 3"] as Array[String]) and straight[0][1] == 0, [_runs(straight), straight[0]])


## Duvarı bırakıp geç zıplayan: yakınsa çizim duvara yanaşır, uzaksa ayakların ayrıldığı kareden başlar
func _check_late_kick() -> void:
	var seen: Array[String] = []
	var wrong: Array[String] = []
	for late in range(1, 8):
		await _calm(2)
		await _hold(270.0, LEDGE.x)
		await _frames(16)
		_set_key("karsiya", 1.0)
		await _frames(late)
		var gap := [0.0]
		player.wall_hold.kicked.connect(func(_foot: Vector2, _side: float, _wall: StaticBody2D) -> void: gap[0] = LEDGE.x - HALF - player.global_position.x, CONNECT_ONE_SHOT)
		await _jump_off()
		if player.wall_hold.kicks == 0 or player.velocity.x > -HOLD.speed + 0.1:
			continue
		var list := await _draws(10, 1.0)
		var is_far: bool = gap[0] > HOLD.lean_gap
		var note := "%d kare: %.1f birim, kare %d, kayma %s" % [late, gap[0], list[0][1], list.map(func(one: Array) -> float: return one[2])]
		seen.append("uzak" if is_far else "yakin")
		var leans: bool = range(4).all(func(i: int) -> bool: return absf(list[i][2] - gap[0]) < 0.05) and list[9][2] == 0.0 and list[0][1] == 0
		var frees: bool = list[0][1] == 4 and list.all(func(one: Array) -> bool: return one[2] == 0.0)
		if list[0][0] != &"wall_kick" or not (frees if is_far else leans):
			wrong.append(note)
	_check("gec kopus: %s birime kadar duvara yanasir, otesi ayrildigi kareden" % HOLD.lean_gap, wrong.is_empty() and seen.has("yakin") and seen.has("uzak"), [seen, wrong])


func _check_slide() -> void:
	await _calm(2)
	await _hold(190.0, LEDGE.x)
	await _frames(16)
	await _steer(&"move_down")
	var down := await _draws(20, 1.0)
	_check("asagi kayarken yuk altindaki kare durur", down.all(func(one: Array) -> bool: return one[0] == &"wall_catch" and one[1] == 3), _runs(down))
	Input.action_release(&"move_down")
	await _frames(1)
	var back := await _draws(14, 1.0)
	_check("  durunca oradan toparlanir", _runs(back).size() == 2 and back[0][1] >= 3 and back[-1][0] == &"wall_hold", [_runs(back), back[0]])


# ---------------- Kayanın tepkisi ----------------

## Bu adımda çıkan kırıntıların, verilen kökten yüksekliği
func _fresh_grains(root: float) -> Array[float]:
	var heights: Array[float] = []
	for grain: Crumbs.Grain in world.smash.rock_touch.crumbs._grains:
		if grain.age < 0.02:
			heights.append(root - grain.position.y)
	return heights


func _near(heights: Array[float], height: float) -> int:
	return heights.filter(func(one: float) -> bool: return absf(one - height) < RockTouch.TREAD / 2.0 + 2.0).size()


func _check_rock() -> void:
	await _calm(2)
	var touch := world.smash.rock_touch
	var cracks := world.smash.watch.cracks
	var pieces := world.smash.watch.pieces
	touch.crumbs.clear()
	_listen()
	await _hold(270.0, LEDGE.x)
	await _frames(HOLD.touch_steps - 1)
	_check("yumruk kapanmadan kaya kipirdamaz", not touch.lip.is_out() and cracks.count() == 0 and touch.crumbs.count() == 0)
	await _frames(1)
	var root := player.global_position.y
	var grains := _fresh_grains(root)
	var hand := player.wall_hold.hand()
	_check("  kapaninca dudak ve catlak, tam yumrugun yerinde", touch.lip.is_out() and touch.lip.place.distance_to(hand) < 0.5 and player.visual.frame == 1 and cracks.count() == 1, touch.lip.place - hand)
	var crack := cracks.on_walls()[0]
	_check("  catlak yuzden iceride, yumrugun altinda", crack.places().size() > 20 and Array(crack.places()).all(func(place: Vector2) -> bool: return place.x > LEDGE.x and place.y > hand.y and place.y < hand.y + HOLD.crack_length + 6.0), crack.places().size())
	var fist := HOLD.grip_crumbs
	var dust := HOLD.sole_dust
	_check("  yumruktan kirinti, iki tabandan azicik toz", _near(grains, HOLD.hand_height) == fist.crumbs + fist.ash and _near(grains, HOLD.hold_soles.x) == dust.crumbs + dust.ash and _near(grains, HOLD.hold_soles.y) == dust.crumbs + dust.ash, grains.size())
	await _frames(120)
	_check("  asiliyken durur, cogalmaz", touch.lip.is_out() and cracks.count() == 1 and heard == ({&"kiymik": 1} as Dictionary[StringName, int]), heard)
	var before := pieces.shown()
	root = player.global_position.y
	await _jump_off()
	await _frames(HOLD.touch_steps - 1)
	var waits := touch.lip.is_out() and pieces.shown() == before
	await _frames(1)
	grains = _fresh_grains(root)
	var kick := HOLD.kick_crumbs
	_check("itince: bacaklar acilinca dudak kopar", waits and not touch.lip.is_out() and pieces.pieces().any(func(piece: SmashPieces.Piece) -> bool: return piece.sound == RockTouch.LIP_SOUND), pieces.shown() - before)
	_check("  kirinti iki ayaktan ayri ayri", _near(grains, HOLD.kick_soles.x) == kick.crumbs + kick.ash and _near(grains, HOLD.kick_soles.y) == kick.crumbs + kick.ash and grains.size() == 2 * (kick.crumbs + kick.ash), grains.size())
	await _frames(400)
	_check("  catlak ve oyuk kalir, kopan tas yerde ses cikarir", cracks.on_walls().has(crack) and cracks.count() == 1 and cracks.hollows.count() == 1 and heard.get(RockTouch.LIP_SOUND, 0) == 1, heard)
	await _calm(2)
	touch = world.smash.rock_touch
	_listen()
	await _hold(190.0, LEDGE.x)
	await _frames(10)
	Input.action_press(&"move_down")
	await _frames(6)
	var slid := not touch.lip.is_out()
	await _frames(14)
	Input.action_release(&"move_down")
	await _frames(8)
	_check("kayinca dudak kopar, durunca yeni yerden kavrar", slid and touch.lip.is_out() and touch.lip.place.distance_to(player.wall_hold.hand()) < 0.5 and heard.get(&"kiymik", 0) == 2, heard)
	player.take_damage(1, LEDGE.x - 60.0)
	await _frames(3)
	_check("  darbe dusurunce de kopar", not touch.lip.is_out())
	await _calm(2)
	touch = world.smash.rock_touch
	var other := GroundLook.new()
	var paint := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	paint.fill(Color(0.7, 0.2, 0.1))
	other.body = ImageTexture.create_from_image(paint)
	touch.set_physics_process(false)
	touch.lip.setup(other, world.smash.watch.pieces)
	touch.lip.grow(LEDGE - Vector2(0.0, 60.0), 1.0, world.smash.watch.cracks.hollows)
	var middle := touch.lip._texture.get_image().get_pixelv(touch.lip._texture.get_size() / 2.0)
	_check("dudak kayanin renginde: kizil kayada kizil", middle.r > middle.b + 0.2, middle)


# ---------------- Kütük duvar ----------------

## Kütükte tahta sesi ve kıymık: dudak, oyuk, taş sesi, taş topağı yok. İki kütük duvarın iki yüzü de tahta, karşı kaya değil
func _check_wood() -> void:
	is_wooden = true
	await _calm(2)
	var timber := world.smash.watch.timber
	var faces: Array = [[384.0, 1.0, 120.0], [400.0, -1.0, 120.0], [752.0, 1.0, 270.0], [784.0, -1.0, 270.0]]
	_check("kutuk duvarlarin iki yuzu tahta", faces.all(func(face: Array) -> bool: return timber.at(Vector2(face[0] + face[1], face[2])) != null))
	_check("  karsi duvar, zemin ve kaya basamak kaya", [Vector2(849.0, 270.0), Vector2(500.0, 390.0), Vector2(464.0, 262.0)].all(func(place: Vector2) -> bool: return world.smash.ground.is_solid(place) and timber.at(place) == null))
	_check("  tahta basamak da tahta", timber.at(Vector2(504.0, 164.0)) != null)
	var touch := world.smash.rock_touch
	var cracks := world.smash.watch.cracks
	var pieces := world.smash.watch.pieces
	touch.crumbs.clear()
	pieces.clear()
	_listen()
	await _hold(270.0, LEDGE.x)
	await _frames(HOLD.touch_steps + 1)
	var wood := timber.at(LEDGE + Vector2(1.0, -50.0))
	var is_own := func() -> bool: return pieces.pieces().all(func(piece: SmashPieces.Piece) -> bool: return piece.cut.texture == wood and piece.cut.size.y > piece.cut.size.x * 2.0)
	_check("kutuge tutununca tahta sesi ve kiymik", heard == ({&"parca_tahta": 1} as Dictionary[StringName, int]) and pieces.shown() >= 2 and is_own.call(), [heard, pieces.shown()])
	var colors := Crumbs.colors_of(wood)
	_check("  kirintilar kutugun renginde", touch.crumbs.count() > 0 and touch.crumbs._grains.all(func(grain: Crumbs.Grain) -> bool: return colors.has(grain.color)), touch.crumbs.count())
	_check("  dudak yok, el oldugu yerde, yarik kalir", not touch.lip.is_out() and player.wall_hold.stretch == 0.0 and cracks.count() == 1)
	var before := pieces.shown()
	await _jump_off()
	await _frames(HOLD.touch_steps)
	_check("  itince iki ayaktan kiymik, tahta sesi", heard == ({&"parca_tahta": 2} as Dictionary[StringName, int]) and pieces.shown() - before >= 4 and is_own.call(), [heard, pieces.shown() - before])
	_check("  oyuk acilmaz", cracks.hollows.count() == 0)
	await _calm(2)
	player.place_at(Vector2(LEDGE.x - 18.0, LEDGE.y))
	player.facing = 1.0
	await _frames(4)
	world.smash.watch.pieces.clear()
	var blade := await _swing()
	_check("kilic kutuge degince: tahta sesi, kiymik", blade[0] == 0 and heard.get(&"parca_tahta", 0) == 1 and world.smash.watch.pieces.shown() >= 1, [heard, world.smash.watch.pieces.shown()])
	is_wooden = false


# ---------------- Duvarda kalan iz ----------------

## Tutunur, karşı yöne basıp bırakır: tuttuğu taş kopar. Yumruk kapandığı anda çizildiği yerde taş varsa true
func _grip(y: float, face: float = LEDGE.x, towards: float = 1.0) -> bool:
	await _hold(y, face, towards)
	await _frames(HOLD.touch_steps)
	var fist := player.wall_hold.hand() + Vector2(0.0, player.visual.position.y)
	var is_on_stone := world.smash.watch.cracks.hollows.holds(fist, towards)
	await _frames(8)
	Input.action_release(_key(towards))
	await _steer(_key(-towards))
	await _frames(4)
	_release_all()
	return is_on_stone and player.visual.position.y == 0.0


## Her noktada iki kutu çizilir, ilki koyu olan: yüze bakan kenarı noktanın pikselinde kalır
func _widens_inward(crack: RockCrack) -> bool:
	var places := crack.places()
	for i in places.size():
		var pixel := floorf(places[i].x / crack._unit) + (0.0 if crack.side > 0.0 else 1.0)
		if not is_equal_approx(crack._points[i * 8 + (0 if crack.side > 0.0 else 2)].x, pixel * crack._unit):
			return false
	return true


## Oyuğun levhasında arkası görünen pikseller, dünyada
func _holes(hollow: RockHollows.Hollow) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	for y in hollow.image.get_height():
		for x in hollow.image.get_width():
			if hollow.image.get_pixel(x, y).b > 0.5:
				found.append(hollow.sheet.position + Vector2i(x, y))
	return found


func _check_marks() -> void:
	await _calm(2)
	var cracks := world.smash.watch.cracks
	var hollows := cracks.hollows
	var stages: Array[int] = []
	var ends: Array[float] = []
	var deep: Array[int] = []
	var on_stone: Array[bool] = []
	for y: float in [250.0, 250.0, 250.0, 250.0, 253.0]:
		on_stone.append(await _grip(y))
		var crack := cracks.on_walls()[0]
		stages.append(crack.stage)
		ends.append(Array(crack.places()).map(func(place: Vector2) -> float: return place.y).max() - crack.spot.y)
		deep.append(hollows._hollows[0].pixels.size())
	_check("ayni yere yeniden tutununca yeni catlak acilmaz, eskisi uc kademe buyur", cracks.count() == 1 and hollows.count() == 1 and stages == ([1, 2, 3, 3, 3] as Array[int]), stages)
	_check("  catlak uzar, oyuk derinlesir, ucuncuden sonra ikisi de durur", ends[1] > ends[0] + 4.0 and ends[2] > ends[1] + 4.0 and ends[4] == ends[2] and deep[1] > deep[0] * 1.2 and deep[2] > deep[1] and deep[4] == deep[2], [ends, deep])
	_check("  yumruk boslugu tutmaz: her seferinde altinda tas var, birakinca cizim govdede", not on_stone.has(false), on_stone)
	var hand := cracks.on_walls()[0].spot
	var holes := _holes(hollows._hollows[0])
	var paint := (_all("GroundPainter")[0] as GroundPainter).material as ShaderMaterial
	_check("  oyukta kaya cizilmez, arkasi gorunur", paint != null and paint.get_shader_parameter(&"count") == 1 and holes.size() > 100 and holes.all(func(pixel: Vector2i) -> bool: return hollows.is_gone(Vector2(pixel) / 4.0 + Vector2.ONE * 0.1)), holes.size())
	_check("  ilk yumrugun yeri bos, ustu ve basilan kenar saglam", hollows.is_gone(hand + Vector2(3.0, 0.5)) and hollows.has_stone(Vector2i((hand + Vector2(3.0, -12.0)) * 4.0)) and not hollows.has_stone(Vector2i(Vector2(LEDGE.x + 3.0, 146.0) * 4.0)) and hollows.has_stone(Vector2i(Vector2(LEDGE.x + 3.0, 148.0) * 4.0)))
	await _grip(270.0)
	_check("  baska yukseklikte yeni catlak", cracks.count() == 2 and hollows.count() == 2, cracks.count())
	for i in 3:
		await _grip(140.0, POSE_FACES[1][0], POSE_FACES[1][1])
	await _grip(110.0, FACES[2][1][0], FACES[2][1][1])
	_check("  sola bakan yuzde ve ince direkte de", cracks.count() == 4 and cracks.on_walls()[2].side == -1.0)
	await _frames(8)
	_check("  kalinlasan cizgi kayanin icine dogru genisler", cracks.on_walls().all(_widens_inward), cracks.on_walls().map(func(crack: RockCrack) -> int: return crack.stage))
	var off := _off_rock(cracks)
	_check("  hepsi kayanin gorunen yerinde, basilan kenarin altinda", off.is_empty(), off.slice(0, 4))
	_check("  oyuktan gecen cizgi kalmaz", cracks.on_walls().all(func(crack: RockCrack) -> bool: return not Array(crack.places()).any(hollows.is_gone)))
	await _calm(2)
	_check("  oda yeniden baslayinca duvar saglam", world.smash.watch.cracks.count() == 0 and world.smash.watch.cracks.hollows.count() == 0 and ((_all("GroundPainter")[0] as GroundPainter).material as ShaderMaterial).get_shader_parameter(&"count") == null)


## Duvarın her yerine rastgele, hep yeniden: oyuklar uzayıp birleşmez, yumruk her seferinde yakındaki sağlam taşa yetişir
func _check_reach() -> void:
	await _calm(2)
	var touch := world.smash.rock_touch
	var hollows := world.smash.watch.cracks.hollows
	touch.set_physics_process(false)
	var own_dice := RandomNumberGenerator.new()      # ötekilerin zarını kaydırmasın
	own_dice.seed = 11
	var farthest := 0.0
	var missed := 0
	for i in 300:
		var face: Array = [[752.0, 1.0, 150.0, 256.0], [384.0, 1.0, 60.0, 146.0], [400.0, -1.0, 60.0, 146.0]][i % 3]
		var hand := Vector2(face[0], own_dice.randf_range(face[2], face[3]))
		var way := hollows.way_to_stone(hand, face[1])
		farthest = maxf(farthest, absf(way))
		missed += int(not hollows.holds(hand + Vector2(0.0, way), face[1]))
		var crack := world.smash.watch.cracks.split(hand, face[1], RockTouch.CRACK_BELOW, HOLD.crack_length)
		if crack:
			touch.lip.grow(hand + Vector2(0.0, way), face[1], hollows)
			if touch.lip.is_out():
				touch.lip.break_off(Vector2.ZERO)
				world.smash.watch.cracks.dig(crack, touch.lip.torn)
	_check("300 rastgele tutunusta yumruk hep tasa yetisir, en cok 8 birim uzanir", missed == 0 and farthest > 3.0 and farthest <= 8.0, [missed, farthest])


## Sınır dolunca en eskisi oyuğuyla gider, ama yalnız ekranda görünmezken
func _check_mark_limit() -> void:
	await _calm(2)
	player.place_at(Vector2(560.0, 272.0))
	await _frames(60)
	var cracks := world.smash.watch.cracks
	var hollows := cracks.hollows
	var most := cracks.rules.most_wall_cracks
	var made: Array[RockCrack] = []
	for face: Array in [[752.0, 1.0, 172.0], [384.0, 1.0, 90.0], [400.0, -1.0, 90.0]]:
		for i in 9:
			var hand := Vector2(face[0], float(face[2]) + 13.0 * i)
			made.append(cracks.split(hand, face[1], 2.0, HOLD.crack_length))
			var stone: Array[Vector2i] = []
			for x in range(4, 20):
				stone.append(Vector2i(hand * 4.0) + Vector2i(x if face[1] > 0.0 else -1 - x, 2))
			cracks.dig(made[-1], stone)
	await _frames(30)
	_check("sinir asilsa da gorunen catlak ve oyuk silinmez", most == 24 and cracks.count() == 27 and hollows.count() == 27, cracks.count())
	var old := made[0].spot + Vector2(3.0, 0.6)
	var was_gone := hollows.is_gone(old)
	_release_all()
	player.place_at(Vector2(40.0, 512.0))
	await _frames(120)
	_check("  gorusten cikinca en eski ucu gider, oyuklari dolar", was_gone and cracks.on_walls() == made.slice(3) and hollows.count() == most and not hollows.is_gone(old) and hollows.is_gone(made[4].spot + Vector2(3.0, 0.6)), cracks.count())
	cracks.rules = cracks.rules.duplicate()
	cracks.rules.most_wall_cracks = 99
	cracks.rules.same_wall = 2.0
	var refused := 0
	for i in 12:
		refused += int(cracks.split(Vector2(752.0, 178.0 + 13.0 * i), 1.0, 2.0, HOLD.crack_length) == null)
		if cracks.on_walls().size() > hollows.count():
			cracks.dig(cracks.on_walls()[-1], [Vector2i(752 * 4 + 5, roundi(cracks.on_walls()[-1].spot.y * 4.0) + 2)])
	_check("  oyuk yeri kalmayinca yeni catlak acilmaz", hollows.count() == RockHollows.MOST and refused == 4 and cracks.count() == RockHollows.MOST, [hollows.count(), refused])


# ---------------- Baca ----------------

## 3. odanın bacası: iki duvarın her yüksekliğinden, tuş değişmeden zıplaya zıplaya tepeye çıkılır; arada tutunulamayan yükseklik yok
func _check_shaft() -> void:
	var failed: Array[String] = []
	var tried := 0
	for towards: float in [1.0, -1.0]:
		var face := SHAFT.end.x if towards > 0.0 else SHAFT.position.x
		for y in range(196, 366 if towards > 0.0 else 340, 7):
			tried += 1
			await _calm(2)
			_empty_room()
			await _hold(y, face, towards)
			var how := await _kick_up()
			if not how.begins_with("tepe"):
				failed.append("%s %d: %s" % ["sag" if towards > 0.0 else "sol", y, how])
	_check("baca: iki duvarin %d yuksekliginden de tepeye cikilir" % tried, failed.is_empty(), failed)
	await _calm(2)
	_empty_room()
	player.place_at(Vector2(624.0, 352.0))             # sahanlığın önündeki basamaktan iner, altından geçer
	Input.action_press(&"move_right")
	await _until(func() -> bool: return player.global_position.x > SHAFT.end.x - 24.0, 240)
	var walked := player.is_on_floor() and absf(player.global_position.y - SHAFT.end.y) < 0.1
	await _press(&"jump")
	await _frames(6)
	Input.action_release(&"jump")
	var from_floor := await _kick_up()
	_check("  tunelden yuruyup girilir; dipten sag duvara ziplayan, tusu degistirmeden tepeye cikar", walked and from_floor.begins_with("tepe"), from_floor)
	_check("  kapagin ustunde durulur, cikis yolu acik", player.is_on_floor() and player.global_position.y < SHAFT.position.y + 1.0 and world.current_index == 2, player.global_position)
	_release_all()
	player.place_at(Vector2(SHAFT.get_center().x, SHAFT.position.y + 60.0))
	await _frames(4)
	await _until(func() -> bool: return player.is_on_floor(), 120)
	_check("  dusen bacanin dibine iner, oradan yeniden baslar", absf(player.global_position.y - SHAFT.end.y) < 0.1 and SHAFT.has_point(player.global_position - Vector2(0.0, 1.0)), player.global_position)


## Bacanın dibinde tepesi görünür; geçiş yumuşaktır, kısa dokunuşta ve vururken kamera kıpırdamaz, çıkınca eski yerine döner.
## İnce tahtanın altından zıplayanın başı tahtanın resmine değer, altındaki boşluğa değil
func _check_look_up() -> void:
	await _calm(2)
	_empty_room()
	player.place_at(Vector2(560.0, SHAFT.end.y))
	await _frames(60)
	var usual := player.global_position.y - _camera_corner().y
	player.place_at(Vector2(SHAFT.get_center().x, SHAFT.end.y))
	var before := player.camera.position.y
	var fastest := 0.0
	for i in 90:
		await _frames(1)
		fastest = maxf(fastest, absf(player.camera.position.y - before))
		before = player.camera.position.y
	var view := Rect2(_camera_corner(), VIEW)
	_check("bacanin dibinden tepesi gorunur, ayagin alti da", view.position.y <= SHAFT.position.y - 8.0 and view.end.y >= SHAFT.end.y + 8.0, "%.0f - %.0f" % [view.position.y, view.end.y])
	_check("  yumusak: karede en cok 2 birim", fastest > 0.0 and fastest <= 2.0, fastest)
	var look := player.camera.position.y
	await _tap(&"attack")
	var swayed := 0.0
	while player.state == Player.State.ATTACK:
		await _frames(1)
		swayed = maxf(swayed, absf(player.camera.position.y - look))
	_check("  vururken kipirdamaz", swayed < 0.5, swayed)
	player.place_at(Vector2(560.0, SHAFT.end.y))
	await _frames(150)
	_check("  bacadan cikinca eski yerine doner", absf(player.global_position.y - _camera_corner().y - usual) < 1.0, player.global_position.y - _camera_corner().y)
	await _hold(300.0, SHAFT.end.x, 1.0)
	await _frames(5)
	_release_all()
	player.place_at(Vector2(560.0, SHAFT.end.y))
	await _frames(20)
	_check("  duvara kisa dokunusta kipirdamaz", absf(player.camera.position.y - FloorCamera.LOOK_UP) < 0.5, player.camera.position.y)
	player.place_at(Vector2(PLANK.get_center().x, PLANK.end.y + 60.0))
	await _frames(1)
	player.velocity.y = -420.0
	var highest := INF
	for i in 20:
		await _frames(1)
		highest = minf(highest, player.global_position.y)
	var head := highest - (player.get_node(^"CollisionShape2D") as CollisionShape2D).shape.get_rect().size.y
	_check("  tahtanin altinda bas, resmin altina degene dek yukselir", absf(head - PLANK.end.y) < 1.0, "bas %.1f, tahtanin alti %.1f" % [head, PLANK.end.y])


## Tutununca dört kare bekleyip zıplar, tuşa dokunmaz; tepeye basana ya da dibe düşene dek. Nereden tutunduğunu da verir
func _kick_up() -> String:
	var grips: Array[int] = []
	var held := 0
	for i in 600:
		await _frames(1)
		if player.state == Player.State.WALL:
			held += 1
			if held == 1:
				grips.append(roundi(player.global_position.y))
			if held == 4:
				Input.action_press(&"jump")
			elif held == 8:
				Input.action_release(&"jump")
		else:
			if held > 0:
				Input.action_release(&"jump")
			held = 0
		if player.is_on_floor() and player.global_position.y < SHAFT.position.y + 1.0:
			return "tepe %s" % [grips]
		if player.is_on_floor() and player.global_position.y > SHAFT.end.y - 4.0 and not grips.is_empty():
			return "dustu %s" % [grips]
	return "kaldi %s %s" % [grips, player.global_position.round()]


# ---------------- Rastgele gezen ----------------

## Her odada tuşlara rastgele basar, arada bir duvarın dibine bırakılır: oda dışına çıkmaz, kayanın içinde kalmaz,
## bir yerde kilitlenmez
func _check_wanderer() -> void:
	for index in 3:
		await _calm(index)
		_empty_room()
		var size := Vector2(player.camera.limit_right, player.camera.limit_bottom)
		var grips: Array[int] = [0, 0]
		var on_grip := func(_hand: Vector2, _side: float, _wall: StaticBody2D) -> void: grips[0] += 1
		var on_kick := func(_sole: Vector2, _side: float, _wall: StaticBody2D) -> void: grips[1] += 1
		player.wall_hold.gripped.connect(on_grip)
		player.wall_hold.kicked.connect(on_kick)
		var outside := 0
		var stuck := 0
		var inside: Array[String] = []
		var spots: Dictionary[Vector2i, bool] = {}
		for turn in int(WALK_TIME / TURN):
			var face: Array = FACES[index][turn % FACES[index].size()]
			var towards: float = face[1]
			_release_all()
			player.place_at(Vector2(float(face[0]) - towards * (HALF + 1.0), dice.randf_range(face[2], face[3])))
			Input.action_press(_key(towards))
			var from := player.global_position
			var far := 0.0
			for i in int(TURN * 60.0):
				await _frames(1)
				if i % 9 == 8:
					_mash()
				if world.current_index != index:
					world.load_room(index)
					world.fight.set_physics_process(false)
					_empty_room()
					break
				var foot := player.global_position
				far = maxf(far, foot.distance_to(from))
				outside += int(foot.x < 16.0 or foot.x > size.x + 8.0 or foot.y > size.y + 8.0)
				spots[Vector2i(foot / 48.0)] = true
				if player.state != Player.State.CLIMB and _is_in_rock():
					inside.append("%s %s" % [foot.round(), Player.State.keys()[player.state]])
			stuck += int(far < 24.0)
		player.wall_hold.gripped.disconnect(on_grip)
		player.wall_hold.kicked.disconnect(on_kick)
		if index == 2:
			var cracks := world.smash.watch.cracks
			var off := _off_rock(cracks)
			_check("rastgele tutunmalarin izi de kayanin ustunde", cracks.count() > 0 and off.is_empty(), "%d catlak, %d oyuk, tasan %s" % [cracks.on_walls().size(), cracks.hollows.count(), off.slice(0, 4)])
		_check("oda %d, %d sn rastgele: disari cikmaz, kayaya girmez, kilitlenmez" % [index + 1, WALK_TIME], outside == 0 and inside.is_empty() and stuck == 0 and (index < 2 or grips[0] >= 10),
				"%d tutunma, %d kopus, %d ayri yer, disari %d, icine %s, kilit %d" % [grips[0], grips[1], spots.size(), outside, inside.slice(0, 4), stuck])


func _empty_room() -> void:
	for enemy: Enemy in _living():
		enemy.queue_free()


## Gövdenin ortası dolu mu; basamağın içinden geçilir
func _is_in_rock() -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	var body := RectangleShape2D.new()
	body.size = HitPath.box_of(player).size - Vector2(2.0, 2.0)
	query.shape = body
	query.transform = Transform2D(0.0, HitPath.box_of(player).get_center())
	query.collision_mask = 1
	return player.get_world_2d().direct_space_state.intersect_shape(query).any(func(hit: Dictionary) -> bool:
		var solid := hit.collider as StaticBody2D
		return solid != null and not solid.is_shape_owner_one_way_collision_enabled(solid.shape_find_owner(hit.shape)))


func _mash() -> void:
	_release_all()
	var towards := dice.randf()
	if towards < 0.85:
		Input.action_press(&"move_right" if towards < 0.45 else &"move_left")
	if dice.randf() < 0.45:
		Input.action_press(&"jump")
	if dice.randf() < 0.12:
		Input.action_press(&"dash")
	if dice.randf() < 0.1:
		Input.action_press(&"attack")
	if dice.randf() < 0.1:
		Input.action_press(&"move_down")
