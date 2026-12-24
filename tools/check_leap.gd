extends "res://tools/check_steppe.gd"
## Sıçrama taşının denetimi, pencere açmaz: boş atılış, düşmana iniş, yanan uyarı, koşan domuz, art arda kullanma, havada zincir, taşsız dash.
## Düz bir zeminde kendi taşını ve düşmanını kurar. godot --headless --fixed-fps 60 --path . res://tools/check_leap.tscn

const PLAYER := "res://scenes/player.tscn"
const STONE := "res://scenes/leap_stone.tscn"
const KORMOS := "res://scenes/kormos.tscn"
const ARCHER := "res://scenes/kormos_archer.tscn"
const BOAR := "res://scenes/boar.tscn"
const HOME := 1000.0                         ## Taşın yeri
const LOOKS: Array[LeapLook] = [
	preload("res://data/scenery/leap_tree.tres"), preload("res://data/scenery/leap_tree_b.tres"), preload("res://data/scenery/leap_tree_c.tres"),
	preload("res://data/scenery/leap_bow.tres"), preload("res://data/scenery/leap_bow_b.tres"),
]
const RULES := preload("res://data/leap_stone.tres")
const SLAMMED := 96                      ## 99 canlının taştan çakıştan sonraki canı: 3 hasar

var ground: Node2D
var made: Array[Node] = []
var clock := 0.0                             ## Oyun süresi: duraksama sayılmaz


## Bir sıçrayışın ölçüsü; uzaklıklar kopulan yerden
class Flight:
	var from: Vector2
	var to: Vector2
	var top := 0.0
	var time := 0.0
	var burst := 0.0                         ## İlk 0,16 sn'de alınan yol
	var guarded := 0.0                       ## Dokunulmaz geçen süre
	var climbed := false
	var hits := 0


func _physics_process(delta: float) -> void:
	clock += delta


func _run() -> void:
	ground = Node2D.new()
	add_child(ground)
	_box(Rect2(-1000.0, FLOOR, 6000.0, 60.0))
	player = (load(PLAYER) as PackedScene).instantiate() as Player
	ground.add_child(player)
	await _check_without_stone()
	await _check_ahead()
	await _check_reach()
	await _check_again()
	await _check_air()
	await _check_free_moves()
	await _check_target()
	await _check_choice()
	await _check_edges()
	await _check_warning()
	await _check_answer()
	await _check_boar()
	await _check_mark()
	await _check_push()
	await _check_lines()
	await _check_dust()
	_finish()


# ---------------- Yardımcılar ----------------

func _box(rect: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	body.position = rect.get_center()
	body.add_child(shape)
	ground.add_child(body)
	return body


func _wall(rect: Rect2) -> void:
	made.append(_box(rect))


func _stone(x: float = HOME, y: float = FLOOR) -> LeapStone:
	var stone := (load(STONE) as PackedScene).instantiate() as LeapStone
	stone.position = Vector2(x, y)
	ground.add_child(stone)
	made.append(stone)
	return stone


## Kıpırdamayan düşman; awake: kendi aklıyla
func _enemy(path: String, x: float, y: float = FLOOR, awake: bool = false, hp: int = 99) -> Enemy:
	var enemy := (load(path) as PackedScene).instantiate() as Enemy
	enemy.position = Vector2(x, y)
	enemy.max_hp = hp
	ground.add_child(enemy)
	enemy.set_physics_process(awake)
	made.append(enemy)
	return enemy


func _release_all() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_down", &"jump", &"dash", &"attack", &"parry"]:
		Input.action_release(action)


## Sahne boş, oyuncu dinlenmiş, yerde
func _fresh(x: float, y: float = FLOOR, facing: float = 1.0) -> void:
	_release_all()
	for node: Variant in made:
		if is_instance_valid(node):
			(node as Node).queue_free()
	made.clear()
	await _frames(12)
	player.on_room_entered()
	player.combat.end(false)
	player.combat.drop_buffer()
	player.combat.cancel_charge()
	player.state = Player.State.MOVE
	player.place_at(Vector2(x, y))
	player.health.fill()
	player._iframe_timer = 0.0
	player.dash.drop_buffer()
	player.dash.refill()
	player.dash._last_tap_timer = 0.0
	player.facing = facing
	await _frames(3)


## Basar; oyuncu basışı işlemiş olarak döner
func _tap(action: StringName, after: int = 0) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(after)


## Dash'e basar, sıçrayış bitene (inene, tutunana, kesilene) dek izler
func _leap(press: Callable = _tap.bind(&"dash")) -> Flight:
	await press.call()
	return await _watch()


func _watch() -> Flight:
	var flight := Flight.new()
	flight.from = player.global_position
	var hp := player.health.hp
	for i in 90:
		if player.state != Player.State.LEAP:
			break
		flight.from = player.leap._from
		flight.top = maxf(flight.top, flight.from.y - player.global_position.y)
		if player.leap._time <= player.dash.dash_duration + 0.001:
			flight.burst = absf(player.global_position.x - flight.from.x)
		if player.is_invulnerable():
			flight.guarded = player.leap._time
		flight.to = player.global_position
		await _frames(1)
	if player.leap:
		flight.time = player.leap._time
		if player.state == Player.State.ATTACK or player.state == Player.State.CLIMB:
			flight.to = player.global_position
	flight.climbed = player.state == Player.State.CLIMB
	flight.hits = hp - player.health.hp
	return flight


# ---------------- Boş atılış ----------------

func _check_without_stone() -> void:
	await _fresh(HOME)
	var from := player.global_position.x
	await _tap(&"dash")
	var ticks := 0
	while player.state == Player.State.DASH:
		ticks += 1
		await _frames(1)
	_check("tas yok: dash 72 birim, sicrayis kodu kurulmamis", player.leap == null and absf(player.global_position.x - from - 72.0) < 8.0 and ticks <= 11, "%.1f birim, %d kare" % [player.global_position.x - from, ticks])


func _check_ahead() -> void:
	for side: float in [1.0, -1.0]:
		for off: float in [0.0, -15.0, 15.0]:
			await _fresh(HOME + off, FLOOR, side)
			_stone()
			await _frames(4)
			var flight := await _leap()
			var reach := (flight.to.x - HOME) * side
			_check("bos atilis, yon %+d, tasa %+d" % [side, off], absf(reach - RULES.distance) < 4.0 and absf(flight.top - RULES.height) < 1.5 and flight.time <= 0.6 and player.is_on_floor(), "tastan %.1f, tepe %.1f, %.2f sn" % [reach, flight.top, flight.time])
			_check("  ilk 0,16 sn dash hizi, o kadar dokunulmaz", absf(flight.burst - 67.5) < 1.0 and absf(flight.guarded - 0.15) < 0.01, "%.1f birim, %.2f sn" % [flight.burst, flight.guarded])
	await _check_path()
	await _fresh(HOME)
	_stone()
	await _frames(4)
	var twice := func() -> void:
		await _tap(&"move_right")
		await _frames(3)
		Input.action_press(&"move_right")
		await _frames(2)
	var flight := await _leap(twice)
	_check("ayni yone cift basis da firlatir", absf(flight.to.x - HOME - RULES.distance) < 4.0, flight.to.x - HOME)
	await _fresh(HOME, FLOOR, 1.0)
	_stone()
	await _frames(4)
	Input.action_press(&"move_left")
	flight = await _leap()
	_check("basili yon, bakilan yonden once gelir", absf(HOME - flight.to.x - RULES.distance) < 4.0, HOME - flight.to.x)
	await _fresh(HOME)
	_stone()
	await _frames(4)
	flight = await _leap()
	await _frames(1)
	_check("inince hemen yururluk, dash hazir", player.state == Player.State.MOVE and player.dash.is_full())


## Yükseklik alınan yola bağlı: yolun ortasında tepe, 80 birimdeki 32'lik kayanın 14 üstünden geçer
func _check_path() -> void:
	await _fresh(HOME)
	_stone()
	await _frames(4)
	await _tap(&"dash")
	var from := player.leap._from
	var worst := 0.0
	while player.state == Player.State.LEAP and player.leap._time < 0.5:
		var share := (player.global_position.x - from.x) / RULES.distance
		worst = maxf(worst, absf(from.y - player.global_position.y - 4.0 * RULES.height * share * (1.0 - share)))
		await _frames(1)
	_check("yukseklik yola bagli: 200 s (L - s) / L2", worst < 1.0, "en buyuk sapma %.2f birim" % worst)


## Yerde yalnız yanında başlayan dash sayılır
func _check_reach() -> void:
	for off: float in [-20.0, 20.0, -60.0]:
		await _fresh(HOME + off)
		var uses := _count_uses(_stone())
		await _frames(4)
		var from := player.global_position.x
		await _tap(&"dash")
		var leapt := false
		while player.state == Player.State.DASH or player.state == Player.State.LEAP:
			leapt = leapt or player.state == Player.State.LEAP
			await _frames(1)
		_check("tastan %+d birimde: siradan dash" % off, not leapt and uses[0] == 0 and absf(player.global_position.x - from - 72.0) < 8.0, player.global_position.x - from)
	await _fresh(HOME)
	_stone()
	await _frames(4)
	Input.action_press(&"move_right")
	await _frames(30)
	Input.action_release(&"move_right")
	_check("yanindan yurumek firlatmaz", player.state == Player.State.MOVE and player.is_on_floor())


## Taşın kullanılışlarını sayar
func _count_uses(stone: LeapStone) -> Array[int]:
	var uses: Array[int] = [0]
	stone.used.connect(func() -> void: uses[0] += 1)
	return uses


## Beklemesi yok: yerden her basışta fırlatır. Havada aynı taş, bir yere basana dek ikinci kez tutmaz: yoksa üstünde dash–taş–dash
## diye hiç inmeden ve dokunulmaz dönülürdü
func _check_again() -> void:
	await _fresh(HOME)
	var stone := _stone()
	var uses := _count_uses(stone)
	await _frames(30)
	var lost: Array[int] = [0]
	var watch := func() -> void: lost[0] += int(not stone.cloth.is_visible_in_tree() or stone.cloth.texture == null or stone.cloth.self_modulate.a < 1.0)
	get_tree().physics_frame.connect(watch)
	var start := clock
	for i in 5:
		await _leap()
		player.place_at(Vector2(HOME, FLOOR))        # inişin ertesinde yine taşın yanında
		await _frames(4)
	_check("ayni tas yerden art arda 5 kez, beklemeden", uses[0] == 5 and clock - start < 5 * (RULES.time + 0.13), "%d kez, %.2f sn" % [uses[0], clock - start])
	await _frames(30)
	get_tree().physics_frame.disconnect(watch)
	_check("  al bezi hic kaybolmaz", lost[0] == 0, lost[0])
	# Havada geri dönüp aynı taşın üstünden geçer
	for airborne: bool in [true, false]:
		await _fresh(HOME)
		uses = _count_uses(_stone())
		await _frames(4)
		await _tap(&"dash")
		if airborne:
			await _frames(9)
		else:                                            # önce iner, sonra havadan yeniden gelir
			await _watch()
			await _frames(4)
			player.place_at(Vector2(HOME + 60.0, FLOOR))
			await _frames(12)
			await _tap(&"jump", 8)
		Input.action_press(&"move_left")
		await _tap(&"dash")
		var nearest := INF
		var leapt := false
		for i in 16:
			nearest = minf(nearest, absf(player.global_position.x - HOME))
			leapt = leapt or player.state == Player.State.LEAP and uses[0] == 2
			await _frames(1)
		Input.action_release(&"move_left")
		if airborne:
			_check("ayni tas havada ikinci kez tutmaz", uses[0] == 1 and nearest <= RULES.reach, "%.0f birim yanindan gecti" % nearest)
		else:
			_check("  yere basinca havadan yine tutar", uses[0] == 2 and leapt, uses[0])
	# İki taş arasında, yere basmadan
	await _fresh(HOME)
	var pair: Array[LeapStone] = [_stone(), _stone(HOME + 150.0)]
	var counts: Array[Array] = [_count_uses(pair[0]), _count_uses(pair[1])]
	await _frames(4)
	await _tap(&"dash")
	var touched := false
	for trip in 6:
		var next := pair[1 - trip % 2]
		var side := 1.0 if trip % 2 == 0 else -1.0
		for i in 40:
			touched = touched or player.is_on_floor()
			if not player.leap.is_bursting() and (next.global_position.x - player.global_position.x) * side < 6.0:
				break
			await _frames(1)
		var back := &"move_left" if side > 0.0 else &"move_right"
		Input.action_press(back)
		await _tap(&"dash")
		Input.action_release(back)
	_check("iki tas arasinda havada gidip gelir", counts[0][0] == 4 and counts[1][0] == 3 and not touched, "%s, yere %s" % [counts, "basti" if touched else "basmadi"])


# ---------------- Havada ----------------

func _check_air() -> void:
	await _fresh(HOME - 60.0)
	_stone()
	await _frames(4)
	Input.action_press(&"jump")
	await _frames(12)
	var height := FLOOR - player.global_position.y
	await _tap(&"dash")
	_check("havada: tasa varmadan dash", player.state == Player.State.DASH)
	await _until(func() -> bool: return player.state != Player.State.DASH, 20)
	_check("  tasin ustunden gecince sicrayis olur", player.state == Player.State.LEAP, "%.0f birim yukarida" % height)
	var flight := await _watch()
	_check("  tastan 176'ya iner, en cok 0,6 sn", absf(flight.to.x - HOME - RULES.distance) < 4.0 and flight.time <= 0.6, "%.1f, %.2f sn" % [flight.to.x - HOME, flight.time])
	await _fresh(HOME - 60.0)
	_stone(HOME, FLOOR + 40.0)
	await _frames(4)
	await _tap(&"dash")
	await _frames(1)
	_check("yerden baslayan dash, kenardan tasa ucsa da firlatmaz", player.state == Player.State.DASH)
	# Taştan taşa: her birinin üstünde yeniden dash, yere hiç basmadan
	await _fresh(HOME)
	var stones: Array[LeapStone] = []
	var spent: Dictionary[LeapStone, bool] = {}
	for i in 4:
		var stone := _stone(HOME + i * 170.0)
		stone.used.connect(func() -> void: spent[stone] = true)
		stones.append(stone)
	await _frames(4)
	await _tap(&"dash")
	var touched := false
	var lit := 1
	for i in 200:
		await _frames(1)
		touched = touched or player.is_on_floor()
		var used := spent.size()
		if used > lit:
			lit = used
		if used == 4:
			break
		var next := stones[used]
		if player.state == Player.State.LEAP and not player.leap.is_bursting() and next.global_position.x - player.global_position.x < 66.0 and player.dash.is_full():
			await _tap(&"dash")
	_check("dort tas, yere basmadan zincir", lit == 4 and not touched, "%d tas, yere %s" % [lit, "basti" if touched else "basmadi"])


func _check_free_moves() -> void:
	await _fresh(HOME)
	_stone()
	await _frames(4)
	await _tap(&"dash")
	await _tap(&"attack")
	await _frames(4)
	_check("ilk 0,16 sn vurus cikmaz", player.state == Player.State.LEAP)
	_check("  sonra havada vurus cikar", await _until(func() -> bool: return player.state == Player.State.ATTACK and player.combat.move == PlayerCombat.Move.AIR, 14))
	await _until(func() -> bool: return player.is_on_floor(), 60)
	_check("  havada vuran da ayni yere iner", absf(player.global_position.x - HOME - RULES.distance) < 5.0, player.global_position.x - HOME)
	await _fresh(HOME)
	_stone()
	await _frames(4)
	await _tap(&"dash")
	await _frames(16)
	Input.action_press(&"move_down")
	await _tap(&"attack")
	await _frames(1)
	_check("asagi + vurus: yere cakis", player.state == Player.State.PLUNGE)
	await _fresh(HOME)
	_stone()
	await _frames(4)
	await _tap(&"dash")
	await _frames(16)
	await _tap(&"dash")
	_check("havada bir dash hakki var", player.state == Player.State.DASH)
	await _fresh(HOME)
	_stone()
	_wall(Rect2(HOME + 120.0, FLOOR - 92.0, 200.0, 92.0))
	await _frames(4)
	var flight := await _leap()
	_check("92 birim yuksek kenara asilir", flight.climbed)
	await _until(func() -> bool: return player.state == Player.State.MOVE, 40)
	_check("  ustune cikar", absf(player.global_position.y - (FLOOR - 92.0)) < 1.0, FLOOR - player.global_position.y)
	await _fresh(HOME)
	_stone()
	await _frames(4)
	await _tap(&"dash")
	await _frames(20)
	player.take_damage(1, player.global_position.x + 10.0)
	_check("ilk 0,16 sn'den sonra vurulur", player.state == Player.State.HURT)


# ---------------- Düşmana ----------------

func _check_target() -> void:
	for gap: float in [12.0, 30.0, 40.0, 100.0, 169.0]:
		await _fresh(HOME)
		_stone()
		var enemy := _enemy(KORMOS, HOME + gap)
		await _frames(4)
		var flight := await _leap()
		_check("%d birimdeki dusmanin onune iner" % gap, player.combat.move == PlayerCombat.Move.SLAM and absf(enemy.global_position.x - player.global_position.x - minf(RULES.target_gap, gap)) < 3.0, "%.1f onu, %.2f sn" % [enemy.global_position.x - player.global_position.x, flight.time])
		_check("  suresi 0,28-0,4", flight.time > 0.27 and flight.time < 0.43, flight.time)
		var landed := player.global_position.x
		await _frames(3)
		_check("  cakisin hasari, itisi", enemy.hp == SLAMMED and enemy.velocity.x > 0.0, enemy.velocity.x)
		await _frames(27)
		_check("  indigi yerde kalir, kaymaz", absf(player.global_position.x - landed) < 2.0, player.global_position.x - landed)
	await _fresh(HOME)
	_stone()
	var walker := _enemy(KORMOS, HOME + 150.0, FLOOR, true)
	await _frames(20)
	await _leap()
	await _frames(3)
	_check("yuruyen dusmani da bulur", walker.hp == SLAMMED, walker.global_position.x - player.global_position.x)
	await _fresh(HOME)
	_stone()
	var dying := _enemy(KORMOS, HOME + 150.0, FLOOR, false, 1)
	await _frames(4)
	await _tap(&"dash")
	await _frames(12)
	_kill(dying)
	await _frames(40)
	_check("yolda olen dusmanin yerine cakar, takilmaz", player.is_on_floor() and player.state == Player.State.MOVE and absf(player.global_position.x - HOME - 138.0) < 8.0, player.global_position.x - HOME)


func _check_choice() -> void:
	var cases := [
		["171 birimde", Vector2(HOME + 172.0, FLOOR), false],
		["arkada", Vector2(HOME - 60.0, FLOOR), false],
		["%d yukarida" % RULES.target_level, Vector2(HOME + 100.0, FLOOR - RULES.target_level + 1.0), true],
		["%d'dan yukarida" % RULES.target_level, Vector2(HOME + 100.0, FLOOR - RULES.target_level - 3.0), false],
	]
	for one: Array in cases:
		await _fresh(HOME)
		_stone()
		_enemy(KORMOS, one[1].x, one[1].y)
		await _frames(4)
		await _tap(&"dash")
		_check("dusman %s: %s" % [one[0], "ustune gider" if one[2] else "bos atilis"], player.state == Player.State.LEAP and player.leap.strikes() == one[2])
	await _fresh(HOME)
	_stone()
	_wall(Rect2(HOME + 60.0, FLOOR - 120.0, 10.0, 120.0))
	_enemy(KORMOS, HOME + 100.0)
	await _frames(4)
	await _tap(&"dash")
	_check("arada duvar varsa dusmana gitmez", not player.leap.strikes())
	await _fresh(HOME)
	_stone()
	_enemy(KORMOS, HOME + 140.0)
	var near := _enemy(ARCHER, HOME + 90.0)
	await _frames(4)
	await _tap(&"dash")
	_check("iki dusmanin yakinina", player.leap.target == near)


## Odaların istediği dört durum: kenardaki düşman, aşağıdaki düşman, havadan geçilen taş, taşın öbür yanında tutulmak
func _check_edges() -> void:
	for inside: float in [6.0, 12.0, 20.0]:
		await _fresh(HOME, FLOOR - 32.0)
		_wall(Rect2(HOME - 60.0, FLOOR - 32.0, 80.0, 32.0))
		_wall(Rect2(HOME + 100.0, FLOOR - 32.0, 120.0, 32.0))
		await _frames(2)
		player.place_at(Vector2(HOME, FLOOR - 32.0))
		_stone(HOME, FLOOR - 32.0)
		var enemy := _enemy(KORMOS, HOME + 100.0 + inside, FLOOR - 32.0)
		await _frames(4)
		await _leap()
		await _frames(20)
		_check("kenardan %d iceride duranin ustune inen bosluga dusmez" % inside, absf(player.global_position.y - FLOOR + 32.0) < 1.0 and enemy.hp == SLAMMED, player.global_position - Vector2(HOME, FLOOR))
	for step: float in [RULES.target_level - 1.0, RULES.target_level + 3.0, 64.0]:
		await _fresh(HOME, FLOOR - step)
		_wall(Rect2(HOME - 60.0, FLOOR - step, 80.0, step))
		await _frames(2)
		player.place_at(Vector2(HOME, FLOOR - step))
		_stone(HOME, FLOOR - step)
		_enemy(KORMOS, HOME + 120.0)
		await _frames(4)
		await _tap(&"dash")
		_check("%d asagida duran dusman: %s" % [step, "ustune gider" if step <= RULES.target_level else "bos atilis"], player.state == Player.State.LEAP and player.leap.strikes() == (step <= RULES.target_level))
	await _fresh(HOME - 40.0)
	_stone()
	var low := _enemy(ARCHER, HOME + 150.0)
	await _frames(4)
	Input.action_press(&"jump")
	await _frames(12)
	await _tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.LEAP, 20)
	_check("havadan geceni de tasin hizasindaki dusmana atar", player.state == Player.State.LEAP and player.leap.target == low and FLOOR - player.global_position.y > RULES.target_level, FLOOR - player.global_position.y)


	# Üçüncü odanın sol yolu: sağdan havada gelen taşın sağında tutulur; Okçu taşa 168 birimde, oyuncuya daha uzak
	for from: float in [38.0, 50.0, 62.0]:
		await _fresh(HOME + from)
		_stone()
		var far := _enemy(ARCHER, HOME - 168.0)
		await _frames(4)
		Input.action_press(&"jump")
		await _frames(12)
		Input.action_release(&"jump")
		Input.action_press(&"move_left")
		await _tap(&"dash")
		Input.action_release(&"move_left")
		await _until(func() -> bool: return player.state == Player.State.LEAP, 20)
		var caught := player.global_position.x - HOME
		await _watch()
		await _frames(3)
		_check("sagdan havada, tasin %+.0f yaninda tutulan 168 birimdeki Okcu'ya cakilir" % caught, caught > 0.0 and far.hp == SLAMMED, "oyuncuya %.0f birimdi" % (caught + 168.0))


## Uyarısı yanan düşmanın canı eksilir, hamlesi sürer, itilmez
func _check_warning() -> void:
	await _fresh(HOME)
	_stone()
	var kormos := _enemy(KORMOS, HOME + 100.0, FLOOR, false) as Kormos
	await _frames(4)
	kormos._enter(Kormos.State.RAISE)
	kormos.visual.swing(0.0)
	await _leap()
	kormos.set_physics_process(true)
	var place := kormos.global_position.x
	await _frames(3)
	_check("turkuaz Kormos: cani eksilir, hamlesi surer", kormos.hp == SLAMMED and kormos.state == Kormos.State.RAISE and absf(kormos.global_position.x - place) < 0.5, "%d can, %s" % [kormos.hp, Kormos.State.keys()[kormos.state]])
	var hp := player.health.hp
	_check("  baltasi iner, duran oyuncuya vurur", await _until(func() -> bool: return player.health.hp < hp, 60))
	await _fresh(HOME)
	_stone()
	var archer := _enemy(ARCHER, HOME + 100.0) as KormosArcher
	await _frames(4)
	archer._enter(KormosArcher.State.DRAW)
	await _leap()
	await _frames(3)
	_check("geren okcu: cani eksilir, germesi surer", archer.hp == SLAMMED and archer.state == KormosArcher.State.DRAW)
	await _fresh(HOME)
	_stone()
	var boar := _enemy(BOAR, HOME + 100.0) as Boar
	await _frames(4)
	boar._enter(Boar.State.HOLD)
	await _leap()
	await _frames(3)
	_check("gozu yanan domuz: cani eksilir, itilmez", boar.hp < 99 and boar.state == Boar.State.HOLD and is_zero_approx(boar.velocity.x), "%d can" % boar.hp)
	await _fresh(HOME)
	_stone()
	var calm := _enemy(KORMOS, HOME + 100.0) as Kormos
	await _frames(4)
	await _leap()
	await _frames(3)
	_check("uyarisi yanmayan sersemler", calm.state == Kormos.State.STAGGER)
	# Taşın inişi değilse eski çakış aynıdır
	await _fresh(HOME + 98.0)
	var other := _enemy(KORMOS, HOME + 100.0) as Kormos
	other._enter(Kormos.State.RAISE)
	other.visual.swing(0.0)
	Input.action_press(&"jump")
	await _frames(16)
	Input.action_press(&"move_down")
	await _tap(&"attack")
	await _until(func() -> bool: return other.hp < 99, 40)
	_check("siradan yere cakis turkuazi yine keser", other.state == Kormos.State.STAGGER)


## İnince parry ve dash, çarpışın bitmesini beklemez
func _check_answer() -> void:
	for action: StringName in [&"parry", &"dash"]:
		await _fresh(HOME)
		_stone()
		var kormos := _enemy(KORMOS, HOME + 100.0) as Kormos
		await _frames(4)
		await _leap()
		Input.action_press(action)
		var wait := 0.0
		var from := clock
		await _until(func() -> bool: return player.parry.is_open() or player.state == Player.State.DASH, 20)
		wait = clock - from
		_check("inince %s %.3f sn icinde, vurus inmis" % [action, wait], wait <= 0.051 and kormos.hp == SLAMMED, kormos.hp)
		Input.action_release(action)
	# Turkuazın üstüne in, baltasını karşıla
	await _fresh(HOME)
	_stone()
	var axe := _enemy(KORMOS, HOME + 100.0) as Kormos
	await _frames(4)
	axe._enter(Kormos.State.RAISE)
	axe.visual.swing(0.0)
	await _leap()
	axe.set_physics_process(true)
	await _until(func() -> bool: return axe.hit_in() < 0.09, 60)
	await _tap(&"parry")
	await _frames(12)
	_check("  baltayi karsilar", axe.state == Kormos.State.STAGGER and player.health.is_full(), Kormos.State.keys()[axe.state])


# ---------------- Koşan domuz ----------------

func _check_boar() -> void:
	var hits := 0
	var struck := 0
	for gap: int in [60, 90, 120, 150, 180, 210]:
		await _fresh(HOME)
		_stone()
		var boar := _enemy(BOAR, HOME + 420.0) as Boar
		await _frames(4)
		boar.set_physics_process(true)
		boar._face(-1.0)
		boar._enter(Boar.State.HOLD)
		boar._enter(Boar.State.RUN)
		await _until(func() -> bool: return boar.global_position.x - player.global_position.x <= gap, 120)
		var flight := await _leap()
		struck += int(player.leap.strikes())
		hits += flight.hits
		await _frames(2)
	_check("kosan domuz hedef sayilmaz", struck == 0)
	_check("  ustunden atlanir (60-210 birimde, 6 deneme)", hits == 0, "%d isabet" % hits)


func _check_mark() -> void:
	await _fresh(HOME + 60.0)
	var stone := _stone()
	await _frames(40)
	var rest := stone.cloth.stir
	player.place_at(Vector2(HOME, FLOOR))
	await _frames(20)
	var near := stone.cloth.stir
	var most: Array[float] = [0.0]
	stone.used.connect(func() -> void: most[0] = stone.cloth.stir)
	await _leap()
	await _frames(60)
	_check("al bez: uzaktayken yalniz ruzgarda, yaninda canlanir, firlatinca savrulur, sonra durulur", rest < 0.01 and absf(near - LeapCloth.NEAR) < 0.01 and most[0] == 1.0 and stone.cloth.stir < 0.01, [rest, near, most[0], stone.cloth.stir])
	for look: LeapLook in LOOKS:
		_check("  %s: bezi al, turkuaza yaklasmaz; uc kare, uc bez, hepsi ayni tuvalde" % look.resource_name, look.cloths.all(_is_red) and look.frames.size() == 3 and look.cloths.size() == 3
			and (look.frames + look.cloths).all(func(picture: Texture2D) -> bool: return picture.get_size() == look.frames[0].get_size()), look.frames[0].get_size())


func _is_red(cloth: Texture2D) -> bool:
	return Array(Crumbs.colors_of(cloth)).all(func(color: Color) -> bool: return color.r > color.b * 1.3 and color.r > color.g * 1.3)


# ---------------- Görünüş ----------------

## Ağaç ve yay ayrı karşılık verir; oyuncunun yolu ikisinde aynıdır
func _check_push() -> void:
	var paths: Array[PackedVector2Array] = []
	for look: LeapLook in [LOOKS[0], LOOKS[3]]:
		for side: float in [1.0, -1.0]:
			paths.append(await _check_sway(look, side))
	_check("oyuncu ikisinden de ayni yoldan ucar", paths[0] == paths[2] and paths[1] == paths[3] and paths[0].size() > 30, paths[0].size())
	for look: LeapLook in LOOKS:
		_check("  %s: salinimi ve hareket adi turune gore" % look.resource_name, look.sway == LOOKS[0 if look.place == LeapLook.Place.SOIL else 3].sway and look.clip == (&"leap_tree" if look.place == LeapLook.Place.SOIL else &"leap_bow"), look.clip)
	await _check_shed()
	await _check_push_again()
	await _check_clip()


func _check_sway(look: LeapLook, side: float) -> PackedVector2Array:
	var is_tree := look.sway.fall != null
	await _fresh(HOME, FLOOR, side)
	var stone := _stone()
	stone.look = look
	stone.body.dress(look)
	await _frames(4)
	var before := stone.body.lean()
	var kicked: Array[float] = [0.0]
	stone.used.connect(func() -> void: kicked[0] = clock)
	await _tap(&"dash")
	var picture := stone.get_node(^"Body/Picture") as Sprite2D
	var bend := picture.material as ShaderMaterial
	var path := PackedVector2Array()
	var most := 0.0
	var full := 0.0                          # en bükülü hâline ilk vardığı an
	var last := 0.0                          # ve oradan ayrıldığı
	var back := 0.0
	var passes := 0
	var was := 0.0
	var hum := 0.0
	var cloth_off := 0.0
	var shown: Array[int] = []
	var time := 0.0
	for i in 110:
		var lean := stone.body.lean()
		var frame := look.frames.find(picture.texture)
		if player.state == Player.State.LEAP:
			path.append(player.global_position)
		if lean * -side > look.sway.push * 0.9:
			full = clock - kicked[0] if full == 0.0 else full
			last = clock - kicked[0]
		most = maxf(most, lean * -side)
		back = maxf(back, lean * side)
		if absf(lean) > 1.0:                  # görülecek kadar
			passes += int(was * lean < 0.0)
			was = lean
			hum = maxf(hum, absf(bend.get_shader_parameter(&"hum")))
			if is_tree:
				cloth_off = maxf(cloth_off, absf(stone.cloth.position.x / lean - (0.25 if frame == 1 else 0.4)) if absf(lean) > 2.0 else 0.0)
		if shown.is_empty() or shown[-1] != frame:
			shown.append(frame)
		if stone.cloth.texture != look.cloths[frame]:
			shown.append(-1)
		if lean == 0.0 and frame == 0:
			time = clock - kicked[0] if time == 0.0 else time
			if player.state != Player.State.LEAP:
				break
		await _frames(1)
	_check("%s, yon %+d: ters yana bukulur, tepesi %.1f birim" % [look.resource_name, side, look.sway.push], before == 0.0 and absf(most - look.sway.push) < 0.5, snappedf(most, 0.01))
	_check("  en bukulu hali kopus aninda%s" % (", 0,05 sn kalir" if is_tree else ""), full <= 0.07 and last <= 0.15 and (last - full >= 0.045 or not is_tree), [snappedf(full, 0.001), snappedf(last, 0.001)])
	_check("  sonra oyuncunun gittigi yana gecer, %s" % ("bir iki kez sallanir" if is_tree else "cok ve kisa titrer"), back > look.sway.push * 0.4 and (passes in [2, 3] if is_tree else passes >= 4), [snappedf(back, 0.01), passes])
	_check("  %.2f sn'de durur" % look.sway.time, absf(time - look.sway.time) < 0.05, snappedf(time, 0.01))
	_check("  %s" % ("kirisi titremez; bezi ipiyle birlikte kayar" if is_tree else "kirisi titrer"), hum == 0.0 and cloth_off < 0.12 if is_tree else hum > 1.0, [hum, cloth_off])
	_check("  gerilir, bosalir, durur; bez hep ayni karede", shown == ([1, 2, 0] as Array[int]), shown)
	_check("  dibi yerinde, sonunda dumduz", stone.body.transform == Transform2D.IDENTITY and stone.global_position == Vector2(HOME, FLOOR) and stone.cloth.position.x == 0.0 and bend.get_shader_parameter(&"bend") == 0.0)
	return path


func _check_shed() -> void:
	for look: LeapLook in [LOOKS[0], LOOKS[3]]:
		await _fresh(HOME)
		var stone := _stone()
		stone.look = look
		stone.body.dress(look)
		var crumbs := stone.body.crumbs
		await _frames(4)
		await _tap(&"dash")
		var grains := crumbs._grains.duplicate()
		var ash := grains.filter(func(grain: Crumbs.Grain) -> bool: return grain.color in look.sway.fall_colors)
		var palette := look.frames.reduce(func(all: PackedColorArray, frame: Texture2D) -> PackedColorArray: return all + Crumbs.colors_of(frame), PackedColorArray()) as PackedColorArray
		_check("%s: kirinti ve kul doker" % look.resource_name, grains.size() == RULES.kick.crumbs + RULES.kick.ash + look.sway.shed.crumbs + (look.sway.burst.ash if look.sway.burst else 0), grains.size())
		_check("    tanesi 0,25-1,3 birim", grains.all(func(grain: Crumbs.Grain) -> bool: return grain.size >= 0.25 and grain.size <= 1.3))
		_check("    rengi kendi rengi ya da kul, turkuaz yok", grains.all(func(grain: Crumbs.Grain) -> bool: return grain in ash or grain.color in palette) and not Array(palette + look.sway.fall_colors).any(_is_turquoise))
		var low := FLOOR
		for grain: Crumbs.Grain in ash:
			low = minf(low, FLOOR - grain.position.y)
		_check("    %s" % ("dallarinin ustunden kul savrulur; dibinden savrulan silinmez" if look.sway.fall else "dali yok, kul suzulmez"), ash.size() == look.sway.burst.ash and low > 15.0 if look.sway.fall else ash.is_empty(), [ash.size(), low])
		await _frames(24)
		var later := crumbs._grains.filter(func(grain: Crumbs.Grain) -> bool: return grain.color in look.sway.fall_colors and grain not in grains).size()
		_check("    ilk geri donuste %s" % ("bir daha" if look.sway.fall else "de yok"), later == (look.sway.fall.ash if look.sway.fall else 0), later)
		await _frames(110)
		_check("    sonra kalkar", crumbs.count() == 0, crumbs.count())


## Sallanırken yeniden itilen ağaç salındığı yerden sürer, sıçramaz
func _check_push_again() -> void:
	await _fresh(HOME)
	var stone := _stone()
	stone.look = LOOKS[0]
	stone.body.dress(LOOKS[0])
	await _frames(4)
	stone.use(1.0)
	await _frames(16)
	var was := stone.body.lean()
	stone.use(-1.0)
	_check("sallanirken yeniden itilen, oldugu yerden surer", absf(was) > 0.5 and stone.body.lean() == was, [was, stone.body.lean()])
	await _frames(70)
	_check("  yine dumduz durur", stone.body.lean() == 0.0)


## Ağaçtan ve yaydan kopuşun kendi hareketi var; hareketi olmayan nesnede dash duruşu
func _check_clip() -> void:
	var bare := LOOKS[0].duplicate() as LeapLook
	bare.clip = &""
	await _fresh(HOME)
	_stone().look = bare
	await _frames(4)
	await _tap(&"dash")
	await _frames(2)
	_check("hareketi olmayan nesnede dash durusu", player.visual.clip.clip_name == &"dash", player.visual.clip.clip_name)
	for look: LeapLook in [LOOKS[0], LOOKS[3]]:
		var own := &"leap_tree" if look == LOOKS[0] else &"leap_bow"
		_check("  %s: hareketi oyuncunun kliplerinde, dongusuz" % own, player.visual._clips.has(own) and not (player.visual._clips[own] as CharacterClip).loop)
		await _fresh(HOME)
		_stone().look = look
		await _frames(4)
		await _tap(&"dash")
		await _frames(2)
		_check("  %s kendi hareketi oynar" % ("agacta" if look == LOOKS[0] else "yayda"), player.visual.clip.clip_name == own, player.visual.clip.clip_name)
		var early := player.visual.frame
		await _frames(6)
		_check("    kareler ilerler, bastan baslamaz", player.visual.clip.clip_name == own and player.visual.frame > early, [early, player.visual.frame])
		await _frames(60)
		_check("    bitince dusus ya da yer: hareket takili kalmaz", player.visual.clip.clip_name != own, player.visual.clip.clip_name)
	await _fresh(HOME)


## Saldırı uyarısının rengine yakın: canlı mavi yeşil
func _is_turquoise(color: Color) -> bool:
	return color.s > 0.5 and color.v > 0.6 and color.h > 0.4 and color.h < 0.6


## Çizgi gidiş yönüne bakar ve gövdenin ardındadır; dash'in yatay çizgileri sıçrayışta görünmez
func _check_lines() -> void:
	var effects := player.get_node(^"Effects") as PlayerEffects
	for side: float in [1.0, -1.0]:
		await _fresh(HOME, FLOOR, side)
		_stone()
		await _frames(4)
		await _tap(&"dash")
		var lines := player.find_children("*", "LeapLines", false, false)[0] as LeapLines
		var worst := 0.0
		var farthest := 0.0
		var seen := 0
		var straight := false
		while player.state == Player.State.LEAP and player.leap.is_bursting():
			straight = straight or effects.speed_lines.is_playing()
			for line: LeapLines.Line in lines._lines:
				if line.released or line.head < 8.0:
					continue
				seen += 1
				var tip := lines._beside(line.head, line.across)
				worst = maxf(worst, absf((tip - lines._beside(line.head - 5.0, line.across)).angle_to(player.velocity)))
				farthest = maxf(farthest, tip.distance_to(player.global_position - Vector2(0.0, 18.0)))
			await _frames(1)
		_check("yon %+d: hiz cizgileri gidis yonune uyar" % side, seen > 10 and worst < deg_to_rad(15.0), "%d cizgi, en cok %.0f derece" % [seen, rad_to_deg(worst)])
		_check("  govdenin hemen ardinda", farthest < 18.0 and lines.get_index() < player.visual.get_index(), farthest)
		_check("  dash'in yatay cizgileri yok", not straight)
		await _frames(14)
		_check("  atilis bitince soner", not lines.is_playing())
	await _fresh(HOME + 400.0)
	await _tap(&"dash")
	_check("tassiz dash'te eski cizgiler", effects.speed_lines.is_playing() and not (player.find_children("*", "LeapLines", false, false)[0] as LeapLines).is_playing())


## Taştan kalkışta ve inişte yuvarlak toz yok; sıradan inişte eskisi gibi
func _check_dust() -> void:
	var effects := player.get_node(^"Effects") as PlayerEffects
	var landings: Array[Vector2] = []
	effects.leap_landed.connect(func(foot: Vector2) -> void: landings.append(foot))
	for on_enemy: bool in [false, true]:
		await _fresh(HOME)
		_stone()
		if on_enemy:
			_enemy(KORMOS, HOME + 120.0)
		await _frames(40)
		landings.clear()
		await _tap(&"dash")
		var round_dust := 0
		for i in 70:
			round_dust = maxi(round_dust, effects.dust._grains.size())
			await _frames(1)
		_check("%s: yuvarlak toz kalkmaz" % ("dusmana inis" if on_enemy else "bos inis"), round_dust == 0 and landings.size() == int(not on_enemy), [round_dust, landings.size()])
	await _fresh(HOME + 400.0)
	await _frames(40)
	await _tap(&"jump")
	await _until(func() -> bool: return player.is_on_floor(), 90)
	await _frames(1)
	_check("  sonraki siradan iniste eski toz", effects.dust._grains.size() == effects.land_dust.count, effects.dust._grains.size())
