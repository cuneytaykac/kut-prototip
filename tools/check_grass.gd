extends "res://tools/check_steppe.gd"
## Tepki veren otun denetimi, pencere açmaz: yerleri, koşu, dash, kılıç, çakış, Çakılanlar, domuz, saman teli sınırı.
## Sayılara bakar (başsız koşuda resim çizilmez). godot --headless --fixed-fps 60 --path . res://tools/check_grass.tscn

const LOW := 240.0

var grass: GrassField
var straws: Straws
var most_straws := 0
var oldest := 0.0


func _run() -> void:
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	await _check_places()
	await _check_run()
	await _check_dash()
	await _check_blade()
	await _check_pound()
	await _check_rustle()
	await _check_enemies()
	await _check_reload()
	_check("ayni anda en cok 40 tel", most_straws <= 40 and most_straws > 12, most_straws)
	_check("  omru en cok 0,8 sn", oldest <= 0.82, oldest)
	_finish()


func _process(_delta: float) -> void:
	if is_instance_valid(straws):
		most_straws = maxi(most_straws, straws.count())
		for straw: Straws.Straw in straws._straws:
			oldest = maxf(oldest, straw.age)


# ---------------- Yardımcı ----------------

func _fresh(index: int) -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_down", &"jump", &"dash", &"attack"]:
		Input.action_release(action)
	await _quiet_room(index)
	for enemy: Enemy in _living():
		enemy.queue_free()
	grass = world.smash.grass
	straws = world.smash.straws
	player.combat.end(false)
	player.combat.drop_buffer()
	player.dash.refill()
	player.dash._last_tap_timer = 0.0
	player.facing = 1.0
	await _frames(14)


func _tap(action: StringName, after: int = 0) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(after)


func _strip(x: float, y: float) -> GrassField.Strip:
	for strip: GrassField.Strip in grass.strips:
		if is_equal_approx(strip.y, y) and x >= strip.left and x < strip.right():
			return strip
	return null


## O aralıktaki otlu sütunlar
func _cells(strip: GrassField.Strip, from: float, to: float) -> Array[int]:
	var found: Array[int] = []
	for i in range(maxi(strip.cell_at(from), 0), mini(strip.cell_at(to), strip.lean.size() - 1) + 1):
		if strip.grown[i] > grass.settings.stubble.y:
			found.append(i)
	return found


func _mown(strip: GrassField.Strip) -> int:
	return Array(strip.tall).filter(func(tall: float) -> bool: return tall < GrassField.UNCUT).size()


# ---------------- Yer ----------------

func _check_places() -> void:
	var first: Array = []
	for index in 3:
		await _fresh(index)
		var floors := 0.0
		var grown := 0.0
		for strip: GrassField.Strip in grass.strips:
			floors += strip.right() - strip.left
			grown += _cells(strip, strip.left, strip.right() - 1.0).size() * GrassField.CELL
		var clumps := grass.get_children().filter(func(node: Node) -> bool: return node is Sprite2D)
		first.append(clumps.map(func(node: Node) -> Vector2: return (node as Sprite2D).position))
		var wanted: float = grass.settings.cover[world.loader.level_id(index)]
		_check("%d. oda: topragin %%%d'i otlu, istenen %%%d" % [index + 1, grown / floors * 100.0, wanted * 100.0], absf(grown / floors - wanted) < 0.13, clumps.size())
		_check("  boyu en cok 12 birim", clumps.all(func(node: Node) -> bool:
			var strip := _strip((node as Sprite2D).position.x, _foot(node))
			return strip != null and strip.y - (node as Sprite2D).position.y <= 12.0))
		var order := (grass.get_parent() as Node2D).z_index + grass.z_index
		_check("  karakterlerin ve kirilanin arkasinda", order < LdtkLevelLoader.SCENERY_Z + 1 and world.smash.watch.whole().all(func(thing: Node2D) -> bool: return thing.z_index == order and thing.get_index() > world.smash.get_index()), order)
	await _fresh(1)
	_check("dere tabaninda ve basamakta ot yok", _strip(300.0, LOW) == null and _strip(300.0, 176.0) == null and _strip(460.0, 160.0) == null)
	for index in 3:
		await _fresh(index)
		_check("yerleri her acilista ayni, oda %d" % (index + 1), first[index] == grass.get_children().filter(func(node: Node) -> bool: return node is Sprite2D).map(func(node: Node) -> Vector2: return (node as Sprite2D).position))


func _foot(node: Node) -> float:
	return ((node as Sprite2D).material as ShaderMaterial).get_shader_parameter(&"floor_y")


# ---------------- Yatma ----------------

## Bir sütunun yatışı, bırakıldıktan sonra: [tepe, ters yöne en çok, doğrulma süresi]
func _swing(strip: GrassField.Strip, i: int) -> Array:
	var most := strip.lean[i]
	var back := 0.0
	var upright := 0.0
	for tick in 70:
		await _frames(1)
		var lean := strip.lean[i]
		most = maxf(most, absf(lean))
		back = minf(back, lean * signf(most))
		if absf(lean) > 0.12:
			upright = (tick + 1) / 60.0
	return [most, back, upright]


func _check_run() -> void:
	await _fresh(0)
	var strip := _strip(860.0, LOW)
	player.place_at(Vector2(760.0, LOW))
	await _frames(4)
	Input.action_press(&"move_right")
	var i := _cells(strip, 800.0, 860.0)[0]
	var x := strip.left + (i + 0.5) * GrassField.CELL
	await _until(func() -> bool: return player.global_position.x > x, 90)
	_check("kosarken degdigi ot gidis yonune yatar", strip.lean[i] > 0.6, strip.lean[i])
	_check("  30 birim ondeki daha yatmaz", _cells(strip, x + 26.0, x + 60.0).all(func(k: int) -> bool: return strip.lean[k] == 0.0))
	await _until(func() -> bool: return player.global_position.x > x + 12.0, 30)
	Input.action_release(&"move_right")
	var swing: Array = await _swing(strip, i)
	_check("  bir kez ters yone tasar", swing[1] < -0.12 and swing[1] > -0.5, swing[1])
	_check("  0,35-0,5 sn'de dogrulur", swing[2] >= 0.3 and swing[2] <= 0.52, swing[2])
	_check("  bicilmez", _mown(strip) == 0)
	await _frames(100)
	_check("  duran otta hesap yapilmaz", strip.moving.is_empty(), strip.moving.size())


func _check_dash() -> void:
	await _fresh(0)
	var strip := _strip(450.0, LOW)
	var x := 392.0                           # yolunda en çok ot olan yer, taştan uzak
	for from in range(392, 490, 4):
		if _cells(strip, from + 16.0, from + 60.0).size() > _cells(strip, x + 16.0, x + 60.0).size():
			x = from
	player.place_at(Vector2(x, LOW))
	await _frames(40)
	await _tap(&"dash")
	var orders: Array[int] = []
	var cells := _cells(strip, x + 24.0, x + 60.0)
	var first: Dictionary[int, int] = {}
	for tick in 12:
		for i: int in cells:
			if strip.lean[i] > 0.5 and not first.has(i):
				first[i] = tick
		await _frames(1)
	for i: int in cells:
		orders.append(first.get(i, -1))
	var sorted := orders.duplicate()
	sorted.sort()
	_check("dash'in gectigi hat sirayla yatar", not orders.is_empty() and not orders.has(-1) and orders == sorted and orders[0] < orders[-1], orders)
	_check("  ardindan saman telleri", straws.count() >= 2, straws.count())
	var plain := (get_tree().get_nodes_in_group(Backdrop.SWAYING)[0] as CanvasItem).material as ShaderMaterial
	var gusts := plain.get_shader_parameter(&"gusts") as PackedVector4Array
	_check("  ovanin yakin otu dalgalanir", Array(gusts).any(func(gust: Vector4) -> bool: return gust.w > 0.0))
	_check("  bicilmez", _mown(strip) == 0)
	await _fresh(0)
	strip = _strip(860.0, LOW)
	player.place_at(Vector2(736.0, LOW))
	await _frames(4)
	await _tap(&"dash", 18)
	_check("sicrayis, altindaki otu yatirir", player.state == Player.State.LEAP and _cells(strip, 764.0, player.global_position.x).any(func(i: int) -> bool: return absf(strip.lean[i]) > 0.3), _cells(strip, 764.0, player.global_position.x).map(func(i: int) -> float: return snappedf(strip.lean[i], 0.01)))


# ---------------- Biçme ----------------

func _check_blade() -> void:
	for airborne: bool in [false, true]:
		await _fresh(0)
		var strip := _strip(860.0, LOW)
		var cells := _cells(strip, 850.0, 940.0)
		var x := strip.left + cells[0] * GrassField.CELL - 14.0
		player.place_at(Vector2(x, LOW))
		await _frames(4)
		if airborne:                         # inerken, yere yakın
			await _tap(&"jump", 6)
			await _until(func() -> bool: return player.velocity.y > 0.0 and player.global_position.y > LOW - 30.0, 60)
		var stopped := 0
		Input.action_press(&"attack")
		await _frames(2)
		Input.action_release(&"attack")
		var least := 0
		for i in 30:
			stopped += int(Engine.time_scale == 0.0)
			least = maxi(least, straws.count())
			await _frames(1)
		var cut := _cells(strip, x + 6.0, x + 26.0).filter(func(i: int) -> bool: return strip.tall[i] <= grass.settings.stubble.y)
		_check("%s ot bicer" % ("havadaki vurus" if airborne else "kombo"), cut.size() >= 2, cut.size())
		_check("  saman telleri dagilir, duraklama yok", least >= 2 and stopped == 0, least)
		_check("  uzaktaki kalir", _cells(strip, x + 50.0, x + 90.0).all(func(i: int) -> bool: return strip.tall[i] == GrassField.UNCUT))
		await _frames(300)
		_check("  5 sn sonra da kisa", cut.all(func(i: int) -> bool: return strip.tall[i] <= grass.settings.stubble.y))
		var drops := world.find_children("*", "Area2D", true, false).filter(func(area: Node) -> bool: return area is KutSpark)
		_check("  odul yok", drops.is_empty())


## 24 birim içi biçilir, 60'a kadar dışarı yatar
func _is_pounded(place: Vector2, side: float) -> bool:
	var strip := _strip(place.x, place.y)
	var inside := _cells(strip, minf(place.x, place.x + side * 20.0), maxf(place.x, place.x + side * 20.0))
	var outside := _cells(strip, minf(place.x + side * 30.0, place.x + side * 56.0), maxf(place.x + side * 30.0, place.x + side * 56.0))
	var beyond := _cells(strip, minf(place.x + side * 68.0, place.x + side * 90.0), maxf(place.x + side * 68.0, place.x + side * 90.0))
	return inside.all(func(i: int) -> bool: return strip.tall[i] < GrassField.UNCUT) \
			and outside.all(func(i: int) -> bool: return strip.lean[i] * side > 0.05 and strip.tall[i] == GrassField.UNCUT) \
			and beyond.all(func(i: int) -> bool: return strip.lean[i] == 0.0) and inside.size() + outside.size() >= 4


func _check_pound() -> void:
	await _fresh(0)
	player.place_at(Vector2(856.0, LOW))
	await _frames(4)
	await _tap(&"jump", 16)
	Input.action_press(&"move_down")
	await _tap(&"attack")
	await _until(func() -> bool: return player.combat.has_slammed(), 60)
	Input.action_release(&"move_down")
	_check("cakis: 24 bicer, 60'a dek disari yatirir", _is_pounded(Vector2(856, LOW), 1.0) or _is_pounded(Vector2(856, LOW), -1.0))
	await _fresh(0)
	get_tree().call_group(GrassField.GROUP, &"pound", Vector2(856.0, LOW))
	_check("Cakilanlarin inisi de", _is_pounded(Vector2(856, LOW), 1.0) or _is_pounded(Vector2(856, LOW), -1.0))
	await _open_room(0)
	_kill(_living()[0])
	player.place_at(Vector2(520.0, LOW))
	grass = world.smash.grass
	var strip := _strip(520.0, LOW)
	await _until(func() -> bool: return _living().size() >= 1, 120)
	await _frames(3)
	_check("  gercekten inince", _mown(strip) > 0, _mown(strip))


## Ot sesi: ot biçen her savuruşta bir kez, kaç öbek ve kaç karede biçilirse biçilsin; aynı çeşit art arda gelmez; çakışta yok
func _check_rustle() -> void:
	await _fresh(0)
	var strike: Array[int] = [0]
	var heard: Dictionary[int, int] = {}     ## Vuruş → ot sesi
	var moments: Dictionary[int, Array] = {} ## Vuruş → ot biçtiği kareler
	var variants: Array[int] = []
	var clumps: Array[int] = [0]
	player.combat.phase_started.connect(func(phase: PlayerCombat.Phase, _move: PlayerCombat.Move, _index: int) -> void: strike[0] += int(phase == PlayerCombat.Phase.STARTUP))
	world.smash.grass_watch.cut_grass.connect(func() -> void: heard[strike[0]] = heard.get(strike[0], 0) + 1)
	world.smash.watch.sounds.sounds[SmashSounds.GRASS].played.connect(func(variant: int, _pitch: float, _db: float) -> void: variants.append(variant))
	grass.mown.connect(func(_place: Vector2, _direction: float) -> void:
		clumps[0] += 1
		var frames: Array = moments.get_or_add(strike[0], [])
		if Engine.get_physics_frames() not in frames:
			frames.append(Engine.get_physics_frames()))
	for strip: GrassField.Strip in grass.strips:
		var x := strip.left
		while x < strip.right() - 30.0 and variants.size() < 14:
			if _cells(strip, x, x + 30.0).size() > 3:
				player.place_at(Vector2(x - 6.0, strip.y))
				Input.action_press(&"move_right")
				await _tap(&"jump", 4)       # havada vuruş yürürken biçer: birkaç kareye yayılır
				await _tap(&"attack", 26)
				Input.action_release(&"move_right")
				await _tap(&"attack", 24)
			x += 34.0
	var spread := moments.values().map(func(frames: Array) -> int: return frames.size())
	_check("ot sesi: bicen her vurusta bir kez", heard.size() >= 6 and heard.size() == moments.size() and heard.values().all(func(times: int) -> bool: return times == 1), "%d vurus, %d obek" % [heard.size(), clumps[0]])
	_check("  birkac kareye yayilan biciste de", spread.max() >= 2, spread)
	var repeats := 0
	for i in range(1, variants.size()):
		repeats += int(variants[i] == variants[i - 1])
	_check("  ayni cesit art arda gelmez", variants.size() == heard.size() and repeats == 0, variants)
	await _fresh(0)
	var rustles: Array[int] = [0]
	world.smash.grass_watch.cut_grass.connect(func() -> void: rustles[0] += 1)
	player.place_at(Vector2(856.0, LOW))
	await _frames(4)
	await _tap(&"jump", 16)
	Input.action_press(&"move_down")
	await _tap(&"attack")
	await _until(func() -> bool: return player.combat.has_slammed(), 60)
	Input.action_release(&"move_down")
	_check("  cakista calmaz", rustles[0] == 0 and _mown(_strip(860.0, LOW)) > 0)


func _check_enemies() -> void:
	await _fresh(0)
	var strip := _strip(860.0, LOW)
	var kormos := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
	kormos.position = Vector2(930.0, LOW)
	world.fight.add_child(kormos)
	player.place_at(Vector2(790.0, LOW))
	var most := 0.0
	for i in 70:
		await _frames(1)
		for k in strip.lean.size():
			if absf(strip.left + k * GrassField.CELL - player.global_position.x) > 24.0:
				most = maxf(most, absf(strip.lean[k]))
	_check("yuruyen dusmanda yarisi kadar", absf(most - grass.settings.run_lean / 2.0) < 0.12, most)
	await _fresh(0)
	strip = _strip(860.0, LOW)
	var boar := (load("res://scenes/boar.tscn") as PackedScene).instantiate() as Boar
	boar.position = Vector2(930.0, LOW)
	boar.facing = -1.0
	world.fight.add_child(boar)
	player.place_at(Vector2(700.0, LOW))
	player._iframe_timer = 9.0
	var rustles: Array[int] = [0]
	world.smash.grass_watch.cut_grass.connect(func() -> void: rustles[0] += 1)
	boar._enter(Boar.State.RUN)
	await _until(func() -> bool: return boar.global_position.x < 800.0, 120)
	var trail := _cells(strip, 812.0, 920.0)
	_check("kosan domuz gectigi yeri bicer", trail.size() > 4 and trail.all(func(i: int) -> bool: return strip.tall[i] < GrassField.UNCUT), trail.size())
	_check("  kosu basina bir ot sesi", rustles[0] == 1, rustles[0])
	_check("  onundeki daha ayakta", _cells(strip, 700.0, 770.0).all(func(i: int) -> bool: return strip.tall[i] == GrassField.UNCUT))


func _check_reload() -> void:
	var cut := 0
	for strip: GrassField.Strip in grass.strips:
		cut += _mown(strip)
	await _fresh(0)
	var left := 0
	for strip: GrassField.Strip in grass.strips:
		left += _mown(strip)
	_check("oda yenilenince ot geri gelir", cut > 0 and left == 0, "%d sutun bicikti, simdi %d" % [cut, left])
