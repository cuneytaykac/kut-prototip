extends "res://tools/check_steppe.gd"
## Kırıp parçalama denetimi, pencere açmaz: taştan sıçrayışın çakışı, kırılan eşya, çatlak perde, parça sınırları, iki kademe,
## her nesnenin kendi sesi, yere düşen parçanın sesi.
## godot --headless --fixed-fps 60 --path . res://tools/check_smash.tscn

const HIGH := 208.0                          ## 1. odanın üst katı
const WHEEL := Vector2(824, 240)
const WALL := Vector2(664, 208)
const CURTAIN := ""                          ## Perdenin resmi yok
## Kırılan her resim: kendi sesi, kaç çeşidi var, yere düşen parçasının sesi (ses oturumunun tablosu)
const OWN_SOUNDS: Dictionary[String, Array] = {
	"catlak_tas_1": [&"kir_iri_tas", 3, &"parca_tas"],
	"catlak_tas_2": [&"kir_yassi_tas", 3, &"parca_tas"],
	"catlak_tas_3": [&"kir_dik_tas", 3, &"parca_tas"],
	"kagni_tekeri": [&"kir_teker", 3, &"parca_tahta"],
	"bayrak_direk": [&"kir_direk", 3, &"parca_tahta"],
	"siper": [&"kir_teker", 3, &"parca_tahta"],      # kendi sesi gelene dek tekerinki
	CURTAIN: [&"kir_perde", 2, &"parca_tas"],
}
const STEP := 1.0 / 60.0

var watch: SmashWatch
var blows: Array[Blow] = []
var broken: Array[Node2D] = []
var landed := false
var most_shown := 0
var oldest := 0.0
var heard: Array[Heard] = []                ## _listen'den sonra çalan her kırılma sesi


class Heard:
	var kind: StringName
	var variant: int
	var pitch: float
	var db: float
	var time: float                          ## Parçaların saatiyle
	var frozen: bool                         ## Duraklama başlamış mıydı


func _run() -> void:
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	await _check_slam_kill()
	await _check_slam_survivor()
	await _check_ground_marks()
	await _check_ground_limit()
	await _check_other_deaths()
	await _check_props_break()
	await _check_stagger()
	await _check_boar_breaks()
	await _check_barricade()
	await _check_wall()
	await _check_leap_through()
	await _check_levels()
	await _check_limits()
	await _check_crumbs()
	await _check_mix()
	await _check_own_sounds()
	await _check_silent_thing()
	await _check_knocks()
	await _check_quiet_pieces()
	await _check_knocks_live()
	_check_sounds()
	_check_main_game()
	_check_ceiling()
	_finish()


func _process(_delta: float) -> void:
	if is_instance_valid(watch) and is_instance_valid(watch.pieces):
		most_shown = maxi(most_shown, watch.pieces.shown())
		for piece: SmashPieces.Piece in watch.pieces.pieces():
			oldest = maxf(oldest, piece.age)


# ---------------- Yardımcı ----------------

## Oda baştan; kimse gelmez, var olanlar kıpırdamaz. enemies: kalsın mı
func _fresh(index: int, enemies: bool = false, is_mild: bool = false) -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_down", &"jump", &"dash", &"attack"]:
		Input.action_release(action)
	await _quiet_room(index)
	for enemy: Enemy in _living():
		enemy.set_physics_process(false)
		if not enemies:
			enemy.queue_free()
	watch = world.smash.watch
	if is_mild:                              # SmashLevel'in kendi sayıları: karşılaştırmak için
		watch.settings = watch.settings.duplicate() as SmashSettings
		watch.settings.level = SmashLevel.new()
	blows.clear()
	broken.clear()
	watch.broke.connect(func(thing: Node2D, blow: Blow) -> void:
		broken.append(thing)
		blows.append(blow))
	player.combat.end(false)
	player.combat.drop_buffer()
	player.dash.refill()
	player.dash.drop_buffer()
	player.dash._last_tap_timer = 0.0
	player.health.fill()
	player._iframe_timer = 0.0
	player.facing = 1.0
	await _frames(14)


func _put(place: Vector2, facing: float = 1.0) -> void:
	player.place_at(place)
	player.facing = facing
	await _frames(4)


func _tap(action: StringName, after: int = 0) -> void:
	Input.action_press(action)
	await _frames(2)
	Input.action_release(action)
	await _frames(after)


func _enemy(path: String, place: Vector2, hp: int = 99, awake: bool = false) -> Enemy:
	var enemy := (load(path) as PackedScene).instantiate() as Enemy
	enemy.max_hp = hp
	enemy.position = place
	world.fight.add_child(enemy)
	enemy.set_physics_process(awake)
	return enemy


func _thing(place: Vector2) -> Node2D:
	for thing: Node2D in watch.whole():
		if thing.global_position.distance_to(place) < 1.0:
			return thing
	return null


## Duraklama bitene dek: [kaç kare durdu, görüntünün en büyük kayması]
func _feel() -> Array:
	var stopped := 0
	var pushes: Array[Vector2] = []
	for i in 40:
		stopped += int(Engine.time_scale == 0.0)
		pushes.append(player.camera.offset)
		await _frames(1)
	return [stopped / 60.0, pushes]


func _ash() -> Array:
	return watch.pieces.pieces().filter(func(piece: SmashPieces.Piece) -> bool: return piece.is_ash)


## T1'den K1'e çakar; çakış ânında döner
func _slam_down(hp: int, is_mild: bool = false) -> Enemy:
	await _fresh(0, false, is_mild)
	var enemy := _enemy("res://scenes/kormos.tscn", Vector2(328, HIGH), hp)
	await _put(Vector2(168, HIGH))
	landed = false
	watch.slam_landed.connect(func(_foot: Vector2) -> void: landed = true, CONNECT_ONE_SHOT)
	await _tap(&"dash")
	await _until(func() -> bool: return landed, 60)
	return enemy


# ---------------- Sıçrayıp çakma ----------------

func _check_slam_kill() -> void:
	var enemy := await _slam_down(2)
	var foot := player.global_position
	var body := _ash()
	_check("cakisla olen parcalanir: 12-21 parca", enemy.dead and body.size() >= 12 and body.size() <= 21, body.size())
	_check("  govdesi yerinde kalmaz", not enemy.visible)
	_check("  parcalar vurusun yonune, yukari", body.all(func(piece: SmashPieces.Piece) -> bool: return piece.velocity.x > 0.0 and piece.velocity.y < 0.0))
	_check("  yer catlar", watch.cracks.count() == 1)
	var crack := watch.cracks.on_ground()[0]
	var ends := _ends(crack, foot.x)
	_check("    iki yana 24-40 birim (zeminin bittigi yerde durur)", ends.y >= 23.0 and ends.y <= 41.0 and ends.x < -5.0 and ends.x >= -41.0, ends)
	var chunks := watch.pieces.pieces().filter(func(piece: SmashPieces.Piece) -> bool: return piece.cut.texture in [world.smash.look.ground.top, world.smash.look.ground.body])
	_check("    zeminin kendi parcalari kalkar", chunks.size() >= 8, chunks.size())
	var feel: Array = await _feel()
	var pushes: Array[Vector2] = feel[1]
	var turns := 0
	for i in range(1, pushes.size()):
		turns += int(signf(pushes[i].y) * signf(pushes[i - 1].y) < 0.0)
	_check("  asagi tek sarsinti, geri sallanmaz en cok bir kez", pushes[0].y < -3.0 and absf(pushes[0].y) <= 6.2 and pushes.all(func(push: Vector2) -> bool: return push.x == 0.0) and turns <= 1, pushes.slice(0, 13).map(func(push: Vector2) -> float: return push.y))
	_check("    0,22 sn'de biter", pushes.slice(13).all(func(push: Vector2) -> bool: return push == Vector2.ZERO))
	var resting := func() -> int: return _ash().filter(func(piece: SmashPieces.Piece) -> bool: return piece.resting).size()
	await _until(func() -> bool: return resting.call() >= 4, 40)   # iniş ânı her parçada başka
	_check("  yere iner", resting.call() >= 4, resting.call())
	await _frames(68)
	_check("  parcalar gider, catlak kalir", _ash().is_empty() and watch.cracks.count() == 1)
	var was := crack.places()
	await _frames(400)
	_check("  catlak silinmez: 7 sn sonra da ayni yerde, ayni boyda", watch.cracks.on_ground()[0] == crack and crack.places() == was)
	_check("  dusman sahneden silindi", not is_instance_valid(enemy) or enemy.is_queued_for_deletion())
	var stops: Array[float] = [feel[0]]      # donma gerçek saatle biter, bilgisayar takılırsa bir kare oynar: beş çakışın ortancası
	for i in 4:
		await _slam_down(2)
		stops.append((await _feel())[0])
	stops.sort()
	_check("  duraklama 0,15-0,17 sn", stops[2] >= 0.148 and stops[2] <= 0.175, stops)
	Settings.screen_shake = false
	await _slam_down(2)
	feel = await _feel()
	_check("  ekran sarsintisi kapaliysa sarsmaz", (feel[1] as Array[Vector2]).all(func(push: Vector2) -> bool: return push == Vector2.ZERO))
	Settings.screen_shake = true


func _check_slam_survivor() -> void:
	var enemy := await _slam_down(99)
	await _frames(3)
	_check("cakisla olmeyen yalniz itilir", not enemy.dead and enemy.visible and _ash().is_empty() and enemy.velocity.x > 0.0, enemy.velocity.x)
	await _frames(40)
	_check("  sonra baska vurusla olurse parcalanmaz", not enemy.shatters.is_valid())
	enemy.take_hit(HitData.create(999, 1.0, 0.0, player.global_position.x))
	await _frames(2)
	_check("    eski olum", enemy.dead and _ash().is_empty())
	var plain := _bone_of("res://scenes/kormos.tscn")
	var archer := _bone_of("res://scenes/okcu_yeni.tscn")
	_check("  Okcu'nun parcalarinda borku kemik kalir, Kormos'unki degismez", archer == [1.0] and plain == [0.0], [archer, plain])


## O düşmanın parçalarındaki börk rengi (ayrı ayrı değerler)
func _bone_of(scene: String) -> Array:
	watch.pieces.clear()
	var enemy := _enemy(scene, Vector2(328, HIGH), 1)
	watch._shatter(enemy)
	var found := []
	for piece: SmashPieces.Piece in _ash():
		if not piece.cap_bone in found:
			found.append(piece.cap_bone)
	enemy.queue_free()
	watch.pieces.clear()
	return found


## Kırığın sol ve sağ ucu, verilen yere göre
func _ends(crack: RockCrack, x: float) -> Vector2:
	var ends := Vector2.ZERO
	for place: Vector2 in crack.places():
		ends = Vector2(minf(ends.x, place.x - x), maxf(ends.y, place.x - x))
	return ends


## Aynı yere çakınca eskisi büyür, en çok üç kademe; ince basamakta da kayanın dışına taşmaz
func _check_ground_marks() -> void:
	await _fresh(2)
	var cracks := watch.cracks
	var foot := Vector2(560.0, 384.0)
	var stages: Array[int] = []
	var wide: Array[float] = []
	for off: float in [0.0, 12.0, -16.0, 8.0, 0.0]:
		cracks.open(foot + Vector2(off, 0.0), watch.settings.crack_reach)
		await _frames(8)
		var ends := _ends(cracks.on_ground()[0], foot.x)
		stages.append(cracks.on_ground()[0].stage)
		wide.append(ends.y - ends.x)
	_check("ayni yere cakinca yenisi acilmaz, eskisi uc kademe buyur", cracks.count() == 1 and stages == ([1, 2, 3, 3, 3] as Array[int]), stages)
	_check("  her kademe uzar, ucuncuden sonra durur", wide[1] > wide[0] * 1.2 and wide[2] > wide[1] * 1.15 and wide[4] == wide[2], wide)
	cracks.open(foot + Vector2(40.0, 0.0), watch.settings.crack_reach)
	_check("  baska yere cakinca yenisi acilir", cracks.count() == 2)
	for spot: Vector2 in [Vector2(626.0, 256.0), Vector2(544.0, 272.0), Vector2(386.0, 192.0), Vector2(504.0, 160.0), Vector2(700.0, 144.0)]:
		for i in 3:
			cracks.open(spot, watch.settings.crack_reach)
	await _frames(8)
	var off := _off_rock(cracks)
	_check("  basamaklarda da kayanin ustunde, basilan kenarin altinda", cracks.count() == 7 and off.is_empty(), off.slice(0, 4))
	_check("  zeminin onunde, karakterlerin arkasinda", cracks.z_index == LdtkLevelLoader.SCENERY_Z and cracks.get_index() > _all("GroundPainter")[0].get_index())
	await _fresh(2)
	_check("  oda yeniden baslayinca kirik yok", watch.cracks.count() == 0)


## Sınır dolunca en eskisi gider, ama yalnız ekranda görünmezken
func _check_ground_limit() -> void:
	await _fresh(2)
	await _put(Vector2(560.0, 384.0))
	await _frames(60)
	var cracks := watch.cracks
	var most := watch.settings.most_ground_cracks
	for i in most + 3:
		cracks.open(Vector2(740.0 - 27.0 * i, 384.0), watch.settings.crack_reach)
	var all := cracks.on_ground()
	cracks.open(all[0].spot, watch.settings.crack_reach)
	var kept := all.slice(4)
	kept.append(all[0])
	await _frames(30)
	_check("sinir asilsa da gorunen kirik silinmez", most == 12 and cracks.count() == most + 3, cracks.count())
	await _put(Vector2(40.0, 512.0))
	await _frames(120)
	var left := cracks.on_ground()
	_check("  gorusten cikinca en eski ucu gider, buyuyen kalir", left == kept, left.map(func(crack: RockCrack) -> float: return crack.spot.x))


## Kılıçla ölen, taşsız çakışla ölen: hiçbir şey değişmez
func _check_other_deaths() -> void:
	await _fresh(0)
	var enemy := _enemy("res://scenes/kormos.tscn", Vector2(236, 240), 1)
	await _put(Vector2(216, 240))
	await _tap(&"attack")
	await _until(func() -> bool: return enemy.dead, 30)
	await _frames(2)
	_check("kilicla olen eskisi gibi", enemy.dead and enemy.visible and watch.pieces.shown() == 0 and watch.cracks.count() == 0)
	await _fresh(0)
	enemy = _enemy("res://scenes/kormos.tscn", Vector2(236, 240), 1)
	await _put(Vector2(226, 240))
	await _tap(&"jump", 14)
	Input.action_press(&"move_down")
	await _tap(&"attack")
	await _until(func() -> bool: return player.combat.has_slammed(), 60)
	var feel: Array = await _feel()
	Input.action_release(&"move_down")
	_check("tassiz cakis eskisi gibi: catlak, parca yok", enemy.dead and enemy.visible and watch.pieces.shown() == 0 and watch.cracks.count() == 0 and feel[0] < 0.1, feel[0])


# ---------------- Kırılan eşya ----------------

func _check_props_break() -> void:
	await _fresh(0)
	_check("1. odada alti esya, bir perde", watch.whole().size() == 7)
	await _put(Vector2(790, 240))
	Input.action_press(&"move_right")
	await _frames(30)
	Input.action_release(&"move_right")
	_check("yuruyunce kirilmaz, yolu kesmez", broken.is_empty() and player.global_position.x > 840.0, player.global_position.x)
	await _put(Vector2(790, 240))
	await _tap(&"attack")
	await _until(func() -> bool: return not broken.is_empty(), 20)
	_check("kilic kirar", broken.size() == 1 and blows[0].kind == Blow.Kind.COMBO)
	var count := watch.pieces.shown()
	_check("  9-19 parca, vurusun yonune", count >= 9 and count <= 20 and watch.pieces.pieces().all(func(piece: SmashPieces.Piece) -> bool: return piece.velocity.x > 0.0), count)
	_check("  duraklama yok", Engine.time_scale == 1.0)
	await _tap(&"attack", 20)
	_check("  tek kullanimlik", broken.size() == 1 and _thing(WHEEL) == null)
	await _frames(90)
	var drops := world.find_children("*", "Area2D", true, false).filter(func(area: Node) -> bool: return area is KutSpark)
	_check("  odul cikmaz", drops.is_empty(), drops.size())
	var from := _dash_length(await _dash_by(Vector2(856, 240)))
	await _fresh(0)
	var through := _dash_length(await _dash_by(Vector2(790, 240)))
	_check("dash kirar, hiz kesilmez", broken.size() == 1 and blows[0].kind == Blow.Kind.DASH and absf(through - from) < 0.5, "%.1f, bos yolda %.1f" % [through, from])
	await _fresh(0)
	await _put(Vector2(824, 240))
	await _tap(&"jump", 14)
	Input.action_press(&"move_down")
	await _tap(&"attack")
	await _until(func() -> bool: return player.combat.has_slammed(), 60)
	Input.action_release(&"move_down")
	_check("cakis kirar", broken.size() >= 1 and blows[0].kind == Blow.Kind.SLAM, broken.size())
	await _fresh(0)
	_check("oda yenilenince yine saglam", watch.whole().size() == 7)


func _dash_by(from: Vector2) -> Vector2:
	await _put(from)
	var start := player.global_position.x
	await _tap(&"dash")
	await _until(func() -> bool: return player.state != Player.State.DASH, 20)
	return Vector2(start, player.global_position.x)


func _dash_length(ends: Vector2) -> float:
	return ends.y - ends.x


## O yönde 40 birim içindeki düşman 0,3 sn sersemler, hamlesi kesilir, canı eksilmez
func _check_stagger() -> void:
	await _fresh(0)
	var near := _enemy("res://scenes/kormos.tscn", WHEEL + Vector2(38, 0)) as Kormos
	var far := _enemy("res://scenes/kormos.tscn", WHEEL + Vector2(48, 0)) as Kormos
	var archer := _enemy("res://scenes/okcu_yeni.tscn", WHEEL + Vector2(30, 0)) as KormosArcher
	var behind := _enemy("res://scenes/kormos.tscn", WHEEL + Vector2(-60, 0)) as Kormos
	await _frames(4)
	near._enter(Kormos.State.RAISE)
	archer._enter(KormosArcher.State.DRAW)
	far._enter(Kormos.State.IDLE)
	behind._enter(Kormos.State.IDLE)
	await _put(Vector2(772, 240))
	for enemy: Enemy in [near, far, archer, behind]:
		enemy.set_physics_process(true)
	await _tap(&"dash")
	await _until(func() -> bool: return not broken.is_empty(), 20)
	_check("esya 40 birimdekini sersemletir, hamlesi kesilir", near.state == Kormos.State.STAGGER and near.hit_in() == INF and near.hp == 99, Kormos.State.keys()[near.state])
	_check("  okcunun germesi de", archer.state == KormosArcher.State.HURT and archer.hp == 99)
	_check("  48 birimdekine, arkadakine dokunmaz", far.state != Kormos.State.STAGGER and behind.state != Kormos.State.STAGGER)
	var ticks := 0
	while near.state == Kormos.State.STAGGER and ticks < 60:
		ticks += int(Engine.time_scale > 0.0)
		await _frames(1)
	_check("  0,3 sn", absf(ticks / 60.0 - 0.3) < 0.04, ticks / 60.0)


func _check_boar_breaks() -> void:
	await _fresh(0)
	var boar := _enemy("res://scenes/boar.tscn", Vector2(920, 240)) as Boar
	var near := _enemy("res://scenes/kormos.tscn", WHEEL + Vector2(-34, 0)) as Kormos
	await _put(Vector2(712, 240))
	boar.facing = -1.0
	boar.set_physics_process(true)
	boar._enter(Boar.State.RUN)              # near yerinde bekler: yürürse 40 birimin dışına çıkar
	await _until(func() -> bool: return not broken.is_empty(), 90)
	_check("kosan domuz yolundaki tekeri parcalar", broken.size() == 1 and blows[0].kind == Blow.Kind.BOAR and boar.state == Boar.State.RUN)
	_check("  parcalar onun yonune", watch.pieces.pieces().all(func(piece: SmashPieces.Piece) -> bool: return piece.velocity.x < 0.0))
	_check("  kimseyi sersemletmez", near.state != Kormos.State.STAGGER and near.hp == 99, Kormos.State.keys()[near.state])


# ---------------- Barikat: domuzun kırdığı perde ----------------

const BARRICADE := Vector2(760, 240)


## Alt kata bir perde koyar, sağından domuzu üstüne koşturur
func _ram(is_barricade: bool, state: Boar.State = Boar.State.RUN, speed: float = 0.0, from: float = 880.0) -> Array:
	await _fresh(0)
	var wall := _place(CURTAIN, BARRICADE) as CrackedWall
	wall.boar_breaks = is_barricade
	var boar := _enemy("res://scenes/boar.tscn", Vector2(from, 240)) as Boar
	await _put(Vector2(712, 240))
	broken.clear()
	blows.clear()
	boar.facing = -1.0
	boar.set_physics_process(true)
	boar._enter(state)
	if state == Boar.State.SKID:
		boar.velocity.x = -speed
	await _until(func() -> bool: return boar.state == Boar.State.PANT or boar.state == Boar.State.IDLE, 120)
	return [wall, boar]


func _check_barricade() -> void:
	await _fresh(0)
	_check("bugunku perde barikat degil: domuz kirmaz", not (_thing(WALL) as CrackedWall).boar_breaks)
	var found := await _ram(false)
	var wall := found[0] as CrackedWall
	var boar := found[1] as Boar
	_check("  siradan perdeye kosan domuz toslar, perde durur", wall.is_whole and not broken.has(wall) and boar.state == Boar.State.PANT and boar.global_position.x > BARRICADE.x, [Boar.State.keys()[boar.state], boar.global_position.x])
	found = await _ram(true)
	wall = found[0] as CrackedWall
	boar = found[1] as Boar
	var data := boar.stats as BoarStats
	_check("barikat: kosan domuz carpinca kirilir", not wall.is_whole and wall.collision_layer == 0 and broken.has(wall) and blows[broken.find(wall)].kind == Blow.Kind.BOAR, broken.size())
	_check("  domuz carpmis sayilir: 1,6 sn acik", boar.state == Boar.State.PANT and absf(boar.open_left() - data.crash_time) < 0.05 and is_equal_approx(data.crash_time, 1.6), boar.open_left())
	_check("  icinden gecmez: barikatin onunde kalir, geri teper", boar.global_position.x > BARRICADE.x + wall.size.x / 2.0 and boar.velocity.x >= 0.0, [boar.global_position.x, boar.velocity.x])
	_check("  parcalar domuzun gittigi yone", watch.pieces.shown() > 0 and watch.pieces.pieces().filter(func(piece: SmashPieces.Piece) -> bool: return piece.velocity.x > 0.0).size() * 4 < watch.pieces.shown(), watch.pieces.shown())
	_check("  oyuncuyu duraklatmaz", not player.fx._hitstop_running and Engine.time_scale == 1.0, Engine.time_scale)
	var open := 0
	while boar.state == Boar.State.PANT and open < 200:
		open += 1
		await _frames(1)
	_check("  acik kalisi gercekten 1,6 sn surer", absf(open / 60.0 - data.crash_time) < 0.1, open / 60.0)
	found = await _ram(true, Boar.State.SKID, data.ram_speed + 110.0, 800.0)
	_check("  kosunun sonunda hizla kayarken de kirar (%d birim/sn ustu)" % int(data.ram_speed), not (found[0] as CrackedWall).is_whole and (found[1] as Boar).state == Boar.State.PANT, Boar.State.keys()[(found[1] as Boar).state])
	found = await _ram(true, Boar.State.SKID, data.ram_speed - 40.0, 800.0)
	_check("  yavaslamis domuz kirmaz", (found[0] as CrackedWall).is_whole, (found[1] as Boar).global_position.x)
	# Oyuncu barikatı da herkes gibi kırar
	await _fresh(0)
	wall = _place(CURTAIN, BARRICADE) as CrackedWall
	wall.boar_breaks = true
	await _put(Vector2(BARRICADE.x - 18.0, 240))
	broken.clear()
	blows.clear()
	await _heavy()
	_check("  agir vurus barikati da kirar", broken.has(wall) and blows[0].kind == Blow.Kind.HEAVY, broken.size())


# ---------------- Perde ----------------

func _check_wall() -> void:
	await _fresh(0)
	var wall := _thing(WALL) as CrackedWall
	_check("perde 16-24 kalin, 64-80 yuksek", wall != null and wall.size.x >= 16.0 and wall.size.x <= 24.0 and wall.size.y >= 64.0 and wall.size.y <= 80.0, wall.size)
	await _put(Vector2(648, HIGH))
	_kill_flag()
	Input.action_press(&"move_right")
	await _frames(20)
	Input.action_release(&"move_right")
	_check("  yolu keser", player.global_position.x < 650.0, player.global_position.x)
	broken.clear()
	for i in 3:
		await _tap(&"attack", 16)
	_check("  kombo kirmaz, kiymik koparir", wall.is_whole and broken.is_empty() and watch.pieces.shown() > 0, watch.pieces.shown())
	await _tap(&"dash", 20)
	_check("  siradan dash kirmaz", wall.is_whole and player.global_position.x < 650.0)
	Input.action_press(&"move_right")
	Input.action_press(&"jump")
	await _frames(24)
	Input.action_release(&"jump")
	await _until(func() -> bool: return player.is_on_floor() and player.global_position.x > 670.0, 90)
	Input.action_release(&"move_right")
	_check("  ustunden asilir", wall.is_whole and player.global_position.x > 670.0, player.global_position)
	await _fresh(0)
	await _put(Vector2(646, HIGH))
	_kill_flag()
	broken.clear()
	blows.clear()
	await _heavy()
	_check("agir vurus kirar", broken.size() == 1 and blows[0].kind == Blow.Kind.HEAVY, broken.size())
	await _fresh(0)
	await _put(Vector2(664, HIGH - 64.0))
	_check("  tepesinde durulur", player.is_on_floor())
	await _tap(&"jump", 14)
	Input.action_press(&"move_down")
	await _tap(&"attack")
	await _until(func() -> bool: return not broken.is_empty() and broken[-1] is CrackedWall, 60)
	Input.action_release(&"move_down")
	_check("tepesine cakinca da kirilir", not broken.is_empty() and broken[-1] is CrackedWall and blows[-1].kind == Blow.Kind.SLAM)


func _kill_flag() -> void:
	var flag := _thing(Vector2(680, HIGH))
	if flag:
		(flag as Breakable).fall_apart(6, 4.0)


## Üç vuruş, üçüncüsü basılı
func _heavy() -> void:
	await _tap(&"attack", 18)
	await _tap(&"attack", 18)
	Input.action_press(&"attack")
	await _until(func() -> bool: return player.combat.move == PlayerCombat.Move.HEAVY and player.combat.phase == PlayerCombat.Phase.ACTIVE, 120)
	Input.action_release(&"attack")
	await _frames(12)


## Taştan perdeye: kırar, 0,05 durur, aynı yolda aynı hızla sürer
func _check_leap_through() -> void:
	var paths: Array[Dictionary] = []
	for with_wall: bool in [true, false]:
		await _fresh(0)
		if not with_wall:
			_thing(WALL).free()
		await _put(Vector2(584, 240))
		var path: Dictionary[int, Vector2] = {}
		await _tap(&"dash")
		var stopped := 0
		while player.state == Player.State.LEAP and path.size() < 80:
			stopped += int(Engine.time_scale == 0.0 and not broken.is_empty())   # taşın kendi duraklaması ayrı
			path[roundi(player.leap._time * 60.0)] = player.global_position
			await _frames(1)
		paths.append(path)
		if with_wall:
			_check("sicrayis diregi ve perdeyi kirip gecer", broken.size() == 2 and broken[0] is CrackedWall and broken[1] is Breakable and blows.all(func(blow: Blow) -> bool: return blow.kind == Blow.Kind.LEAP), broken.size())
			_check("  duraklama 0,05 sn", stopped >= 2 and stopped <= 4, stopped / 60.0)
			_check("  parcalar onunden savrulur", watch.pieces.pieces().filter(func(piece: SmashPieces.Piece) -> bool: return piece.velocity.x > 0.0).size() >= 8)
	var worst := 0.0
	for tick: int in paths[1]:
		if paths[0].has(tick):
			worst = maxf(worst, (paths[0][tick] as Vector2).distance_to(paths[1][tick]))
	_check("  hiz ve yol perdesizle ayni", worst < 0.6 and absi(paths[0].size() - paths[1].size()) <= 5, "en buyuk fark %.2f birim" % worst)
	await _fresh(0)
	var enemy := _enemy("res://scenes/kormos.tscn", Vector2(736, 240))
	await _put(Vector2(584, 240))
	await _tap(&"dash")
	_check("  ardindaki dusman hedef sayilir", player.leap.target == enemy)
	await _until(func() -> bool: return player.is_on_floor() and player.state != Player.State.LEAP, 60)
	await _frames(6)
	_check("    perdeyi kirip ustune cakar", enemy.hp == 96 and _thing(WALL) == null, enemy.hp)


# ---------------- Kademe, sınır, ses ----------------

func _check_levels() -> void:
	var rows: Array[Array] = []
	for is_mild: bool in [true, false]:
		await _slam_down(2, is_mild)
		var count := _ash().size()
		var feel: Array = await _feel()
		rows.append([count, feel[0], absf((feel[1] as Array[Vector2])[0].y)])
	_check("oyunun gucu: duraklama, sarsinti, parca SmashLevel'in kendisinden cok", rows[1][0] > rows[0][0] and rows[1][1] > rows[0][1] + 0.02 and rows[1][2] > rows[0][2], rows)


## En kalabalık an: çakış, ölüm, teker, ardından perde ve direk
func _check_limits() -> void:
	for is_mild: bool in [true, false]:
		await _slam_down(2, is_mild)
		await _frames(10)
		await _put(Vector2(584, 240))
		await _tap(&"dash", 40)
	_check("ekranda en cok 60 parca", most_shown <= 60 and most_shown > 25, most_shown)
	_check("  omru en cok 1,2 sn", oldest <= 1.22, oldest)
	_check("  ilk 0,1 sn'den sonra karakterlerin arkasinda", watch.pieces.z_index + watch.pieces.get_parent().get(&"z_index") < 0 and is_equal_approx(watch.settings.front_time, 0.1), watch.pieces.z_index)


## Yuvarlak toz yerine ince kırıntı: çakışta, boş inişte, kırılan eşyada ve perdede
func _check_crumbs() -> void:
	await _slam_down(99)
	var grains := watch.crumbs._grains
	var ring := watch.settings.ring
	_check("cakista kirinti ve kul", grains.size() >= ring.crumbs + ring.ash, grains.size())
	_check("  iki yana, yukari", grains.any(func(grain: Crumbs.Grain) -> bool: return grain.velocity.x < -30.0) and grains.any(func(grain: Crumbs.Grain) -> bool: return grain.velocity.x > 30.0) and grains.slice(-ring.crumbs).all(func(grain: Crumbs.Grain) -> bool: return grain.velocity.y < 0.0))
	_check("  tanesi 0,25-1 birim, zeminin kendi rengi", grains.slice(-ring.crumbs - ring.ash).all(func(grain: Crumbs.Grain) -> bool: return grain.size >= 0.25 and grain.size <= 1.0 and grain.color in watch.soil))
	_check("  karakterlerin arkasinda", watch.crumbs.z_index + watch.crumbs.get_parent().get(&"z_index") < 0)
	var ground := watch.ground
	await _until(func() -> bool: return watch.crumbs._grains.any(func(grain: Crumbs.Grain) -> bool: return grain.is_resting), 90)
	var resting := watch.crumbs._grains.filter(func(grain: Crumbs.Grain) -> bool: return grain.is_resting)
	_check("  zemine konar, boslukta durmaz", not resting.is_empty() and resting.all(func(grain: Crumbs.Grain) -> bool: return is_equal_approx(ground.below(grain.position), grain.position.y)), resting.size())
	await _fresh(0)
	await _put(Vector2(168, HIGH))
	await _tap(&"dash")
	while player.state == Player.State.LEAP or not player.is_on_floor():
		if not player.is_on_floor():
			watch.crumbs.clear()             # yolda kırılan tekerinki sayılmasın
		await _frames(1)
	var small := watch.settings.touchdown
	_check("bos inis: azi", watch.crumbs.count() == small.crumbs + small.ash, watch.crumbs.count())
	for place: Vector2 in [WHEEL, WALL]:
		await _fresh(0)
		var thing := _thing(place)
		var blow := Blow.create(Blow.Kind.LEAP, Rect2(place - Vector2(20.0, 20.0), Vector2(20.0, 10.0)), 1.0)
		watch._strike(thing, blow)
		_check("%s kirilinca da" % ("teker" if place == WHEEL else "perde"), watch.crumbs.count() >= 30 and watch.crumbs.count() <= watch.crumbs.most, watch.crumbs.count())
	_check("  kirilma takiminda yuvarlak toz yok", world.smash.find_children("*", "", true, false).all(func(node: Node) -> bool: return not node is PixelDust))


## Çakış ânının karışımı ses listesindeki gibi: düzeyler sabit, iki ölüye tek gövde sesi, 15 ms geç; sonra kılıcın sesi eskisine döner
func _check_mix() -> void:
	var sword := player.get_node(^"SwordSounds") as SwordSounds
	var heard: Dictionary[StringName, Array] = {}
	var listen := func(sound: VariedSound) -> void:
		sound.played.connect(func(_variant: int, _pitch: float, volume_db: float) -> void: heard.get_or_add(sound.name, []).append(volume_db))
	listen.call(sword.sounds[SwordSounds.SLAM])
	listen.call(sword.sounds[SwordSounds.KILL])      # ikisi de ölür: isabetin yerine
	var killed := 0
	for i in 4:
		await _fresh(0)
		listen.call(watch.sounds.sounds[SmashSounds.GROUND])
		listen.call(watch.sounds.sounds[SmashSounds.BODY])
		listen.call(watch.sounds.sounds[SmashSounds.GRASS])
		var pair := [_enemy("res://scenes/kormos.tscn", Vector2(326, HIGH), 1), _enemy("res://scenes/kormos.tscn", Vector2(332, HIGH), 1)]
		await _put(Vector2(168, HIGH))
		landed = false
		watch.slam_landed.connect(func(_foot: Vector2) -> void: landed = true, CONNECT_ONE_SHOT)
		await _tap(&"dash")
		await _until(func() -> bool: return landed, 60)
		killed += pair.filter(func(enemy: Enemy) -> bool: return enemy.dead).size()
		await _frames(6)
	var steady := func(kind: StringName, level: float) -> bool:
		return heard.get(kind, []).size() == 4 and heard[kind].all(func(db: float) -> bool: return is_equal_approx(db, level))
	_check("cakis karisimi: cakis -8, olum -12, yer -3, govde -5 dB, oynamaz", steady.call(SwordSounds.SLAM, -8.0) and steady.call(SwordSounds.KILL, -12.0) and steady.call(SmashSounds.GROUND, -3.0) and steady.call(SmashSounds.BODY, -5.0) and is_equal_approx(watch.sounds.rules.body_delay, 0.015), heard)
	_check("  iki olene tek govde sesi, ot sesi karismaz", killed == 8 and not heard.has(SmashSounds.GRASS), killed)
	await _until(func() -> bool: return not player.combat.is_attacking(), 90)
	await _frames(2)
	_check("  sonra kilicin sesi eskisi gibi", sword.sounds[SwordSounds.SLAM].volume_spread == sword.rules.volume_spread and sword._hushed.is_empty())


func _check_sounds() -> void:
	var sounds := watch.sounds.sounds
	var counts := SmashSounds.KINDS.map(func(kind: StringName) -> int: return sounds[kind].variants.size())
	_check("sesler bagli, otun uc cesidi var", counts.all(func(count: int) -> bool: return count >= 1) and counts[SmashSounds.KINDS.find(SmashSounds.GRASS)] == 3, counts)
	var empty := SmashSounds.new()
	empty.rules = watch.sounds.rules.duplicate() as SmashSoundRules
	empty.rules.folder = "res://assets/audio/yok"
	add_child(empty)
	for kind: StringName in SmashSounds.KINDS:
		empty.play(kind, 0.0)
	empty.play(&"kir_teker", 0.0)
	_check("  dosya yoksa sessiz gecer", empty.sounds.values().all(func(sound: VariedSound) -> bool: return sound.variants.is_empty()))
	empty.free()


# ---------------- Nesnenin kendi sesi ----------------

func _listen() -> void:
	heard.clear()
	for kind: StringName in watch.sounds.sounds:
		var sound := watch.sounds.sounds[kind]
		if sound.played.get_connections().is_empty():
			sound.played.connect(_on_heard.bind(kind))


func _on_heard(variant: int, pitch: float, db: float, kind: StringName) -> void:
	var one := Heard.new()
	one.kind = kind
	one.variant = variant
	one.pitch = pitch
	one.db = db
	one.time = watch.pieces.clock
	one.frozen = Engine.time_scale == 0.0
	heard.append(one)


func _picture_of(thing: Node2D) -> String:
	return (thing as Breakable).picture if thing is Breakable else CURTAIN


## Odaya yeni bir eşya ya da perde
func _place(picture: String, place: Vector2) -> Node2D:
	var path := "res://scenes/trial/cracked_wall.tscn" if picture == CURTAIN else "res://scenes/trial/breakable.tscn"
	var thing := (load(path) as PackedScene).instantiate() as Node2D
	if picture != CURTAIN:
		thing.set(&"picture", picture)
	thing.position = place
	world.smash.get_parent().add_child(thing)
	for kind: StringName in [thing.get(&"sound"), thing.get(&"piece_sound")]:
		watch.sounds.prepare(kind)
	return thing


func _shatter(thing: Node2D) -> void:
	watch._strike(thing, Blow.create(Blow.Kind.LEAP, Rect2(thing.global_position - Vector2(24.0, 26.0), Vector2(20.0, 20.0)), 1.0))


## Kırılınca ya da parçası düşünce susacak eşya
func _mute(things: Array[Node2D]) -> Array[Node2D]:
	var sounds := watch.sounds
	return things.filter(func(thing: Node2D) -> bool:
		for kind: StringName in [thing.get(&"sound"), thing.get(&"piece_sound")]:
			sounds.prepare(kind)
			if not sounds.sounds.has(kind) or sounds.sounds[kind].variants.is_empty():
				return true
		return false)


## Üç odadaki her eşya ve perde
func _check_own_sounds() -> void:
	var wrong: Array[String] = []
	var seen: Dictionary[String, bool] = {}
	var frozen := 0
	var ready := true
	for index in 3:
		await _fresh(index)
		for thing: Node2D in watch.whole():
			var picture := _picture_of(thing)
			var own: Array = OWN_SOUNDS.get(picture, [&"", 0, &""])
			seen[picture] = true
			ready = ready and watch.sounds.sounds.has(own[0]) and watch.sounds.sounds.has(own[2])
			_listen()
			_shatter(thing)
			var right: bool = heard.size() == 1 and heard[0].kind == own[0] and is_zero_approx(heard[0].db) and absf(heard[0].pitch - 1.0) <= 0.0401
			if not right or watch.sounds.sounds[own[0]].variants.size() != own[1] or thing.get(&"piece_sound") != own[2]:
				wrong.append("oda %d %s: %s" % [index + 1, picture, heard.map(func(one: Heard) -> String: return "%s %.1f" % [one.kind, one.db])])
			frozen += int(picture == CURTAIN and not heard.is_empty() and heard[0].frozen)
			await _until(func() -> bool: return Engine.time_scale > 0.0, 30)
	_check("uc odada her resim kendi sesiyle kirilir, 0 dB", wrong.is_empty() and seen.size() == OWN_SOUNDS.size(), wrong if wrong else seen.keys())
	_check("  sesler oda kurulurken okunur", ready)
	_check("  perdeninki duraklamadan once baslar", frozen == 0, frozen)
	_check("  eski tas ve tahta sesi yok", not watch.sounds.sounds.has(&"tas") and not watch.sounds.sounds.has(&"tahta"))


func _check_silent_thing() -> void:
	var mute := 0
	for index in 3:
		await _fresh(index)
		mute += _mute(watch.whole()).size()
	_check("sesi olmayan kirilan esya yok", mute == 0, mute)
	var fresh := _place("balbal_1", Vector2(600, 144))
	_check("  sesi verilmeden konan yeni esya yakalanir", _mute([fresh]).size() == 1)
	_listen()
	_shatter(fresh)
	_check("    kirilir, susar", not fresh.get(&"is_whole") and heard.is_empty())


# ---------------- Yere düşen parça ----------------

## Kare beklemeden, adım adım: her eşya iki kademede on ikişer kez kırılır. Beklenen, parçanın kendi hareketinden çıkarılır
func _check_knocks() -> void:
	var most: Dictionary[bool, int] = {}
	var counts: Array[int] = []
	var bad: Dictionary[StringName, String] = {}
	var gap := INF
	var loudest := -INF                      # her eşyanın alışılmış (ortanca) kırılması; tek tük üst üste binen parçayı SoundCeiling tutar
	var top := -INF
	for is_mild: bool in [true, false]:
		await _fresh(0, false, is_mild)
		for picture: String in OWN_SOUNDS:
			var peaks: Array[float] = []
			for i in 12:
				var name_of := "%s %s" % ["hafif" if is_mild else "oyundaki", picture]
				watch.pieces.clear()
				var thing := _place(picture, Vector2(800, 240))
				_listen()
				_shatter(thing)
				var chosen := watch.pieces.pieces().filter(func(piece: SmashPieces.Piece) -> bool: return piece.sound != &"")
				var others := watch.pieces.pieces().filter(func(piece: SmashPieces.Piece) -> bool: return piece.sound == &"" and piece.weight == 1.0)
				var smallest := chosen.reduce(func(least: float, piece: SmashPieces.Piece) -> float: return minf(least, piece.area()), INF) as float
				var is_lone := chosen.size() == 1 and others.all(func(piece: SmashPieces.Piece) -> bool: return piece.area() <= smallest + 0.01)     # hepsi ufak: yalnız en irisi
				if smallest < 15.0 and not is_lone or others.any(func(piece: SmashPieces.Piece) -> bool: return piece.area() >= 15.0 and (piece.area() > smallest + 0.01 or chosen.size() < (5 if picture == CURTAIN else 3))):
					bad[&"secim"] = name_of
				if chosen.any(func(piece: SmashPieces.Piece) -> bool: return piece.sound != OWN_SOUNDS[picture][2]):
					bad[&"cins"] = name_of
				most[picture == CURTAIN] = maxi(most.get(picture == CURTAIN, 0), chosen.size())
				var expected := _fall(chosen)
				var knocks := heard.slice(1)
				counts.append(knocks.size())
				if not _is_same(knocks, expected, OWN_SOUNDS[picture][2]):
					bad[&"an"] = "%s: %s, beklenen %s" % [name_of, knocks.map(func(one: Heard) -> Array: return [one.kind, snappedf(one.time, 0.001), one.db]), expected]
				for k in range(1, knocks.size()):
					gap = minf(gap, knocks[k].time - knocks[k - 1].time)
				if i < 5:
					peaks.append(_peak_db(heard))
				thing.free()
			peaks.sort()
			loudest = maxf(loudest, peaks[2])
			top = maxf(top, peaks[4])
	_check("yere dusen parca duyulur: en irilerinden, esyada en cok 3, perdede 5", not bad.has(&"secim") and most == ({false: 3, true: 5} as Dictionary[bool, int]), bad.get(&"secim", most))
	_check("  tas parcasi tas, tahta parcasi tahta", not bad.has(&"cins"), bad.get(&"cins", ""))
	_check("  yere ilk degdigi an, bir kez, boyuna gore -4, -8, -12 dB", not bad.has(&"an"), bad.get(&"an", ""))
	_check("  aralari en az 50 ms", gap >= 0.0499 and gap < 0.06, gap)
	_check("  kirilmalarin hepsinde en az bir, ortalama ikiden cok", counts.count(0) <= 2 and counts.reduce(func(sum: int, one: int) -> int: return sum + one) > counts.size() * 2, "%d kirilma, sessiz %d" % [counts.size(), counts.count(0)])
	_check("  kirilma ve parcalari birlikte tavana degmez", loudest < -0.3 and loudest > -12.0, "en gur esya %.2f dB, tek kirilmada en cok %.2f" % [loudest, top])
	var near := INF
	var sizes: Array[int] = []                # parça sayısı rastgele: tek kırılmada iki ses de çıkabilir, sekiz çifte birlikte bakılır
	for i in 8:
		watch.pieces.clear()
		var pair := [_place("kagni_tekeri", Vector2(800, 240)), _place("catlak_tas_1", Vector2(816, 240))]
		_listen()
		for thing: Node2D in pair:
			_shatter(thing)
		_fall([])
		var both := heard.slice(2)
		sizes.append(both.size())
		for k in range(1, both.size()):
			near = minf(near, both[k].time - both[k - 1].time)
		for thing: Node2D in pair:
			thing.free()
	sizes.sort()
	_check("  ust uste iki kirilmada da ayni aralik", sizes[4] >= 3 and near >= 0.0499, "%s ses, %.3f" % [sizes, near])


## Parçaları 1,25 sn düşürür. Dönen: seçilenlerin yere ilk değdiği anlardan araya sığanlar, [an, düzey]
func _fall(chosen: Array) -> Array[Array]:
	var expected: Array[Array] = []
	var waiting := chosen.duplicate()
	for tick in 75:
		var speeds := waiting.map(func(piece: SmashPieces.Piece) -> float: return piece.velocity.y)
		watch.pieces._process(STEP)
		var down := range(waiting.size()).filter(func(k: int) -> bool: return waiting[k].resting or waiting[k].velocity.y < speeds[k])
		for k: int in down:
			var area: float = waiting[k].area()
			if expected.is_empty() or watch.pieces.clock - expected[-1][0] > 0.049:
				expected.append([watch.pieces.clock, -4.0 if area >= 70.0 else -8.0 if area >= 35.0 else -12.0])
		down.reverse()
		for k: int in down:
			waiting.remove_at(k)
	return expected


func _is_same(knocks: Array, expected: Array[Array], kind: StringName) -> bool:
	if knocks.size() != expected.size():
		return false
	for k in knocks.size():
		if knocks[k].kind != kind or absf(knocks[k].time - expected[k][0]) > 0.001 or not is_equal_approx(knocks[k].db, expected[k][1]):
			return false
	return true


## Dosyaları çalındıkları anda, düzeyde ve perdede toplar
func _peak_db(plays: Array[Heard]) -> float:
	var sum := PackedFloat32Array()
	for one: Heard in plays:
		var samples := _samples("res://assets/audio/smash/%s_%d.wav" % [one.kind, one.variant + 1])
		var from := int((one.time - plays[0].time) * 44100.0)
		var count := int((samples.size() - 1) / one.pitch)
		if sum.size() < from + count:
			sum.resize(from + count)
		var gain := db_to_linear(one.db)
		for k in count:
			sum[from + k] += samples[int(k * one.pitch)] * gain
	var peak := 0.0
	for value: float in sum:
		peak = maxf(peak, absf(value))
	return linear_to_db(peak)


## 16 bit, tek kanal, 44,1 kHz
func _samples(path: String) -> PackedFloat32Array:
	var bytes := FileAccess.get_file_as_bytes(path)
	var at := 12
	while bytes.slice(at, at + 4).get_string_from_ascii() != "data":
		at += 8 + bytes.decode_u32(at + 4)
	var samples := PackedFloat32Array()
	samples.resize(bytes.decode_u32(at + 4) / 2)
	for k in samples.size():
		samples[k] = bytes.decode_s16(at + 8 + k * 2) / 32768.0
	return samples


## Bez, perdenin kıymığı, yerden kalkan topak, düşmanın parçası
func _check_quiet_pieces() -> void:
	await _fresh(0)
	var pole := _place("bayrak_direk", Vector2(800, 240)) as Breakable
	var cloth := pole.look.props.filter(func(prop: PropLook) -> bool: return prop.resource_name == "bayrak_direk")[0].extra.texture as Texture2D
	_shatter(pole)
	var rags := watch.pieces.pieces().filter(func(piece: SmashPieces.Piece) -> bool: return piece.cut.texture == cloth)
	_check("bez ses cikarmaz", rags.size() >= 1 and rags.all(func(piece: SmashPieces.Piece) -> bool: return piece.sound == &""), rags.size())
	watch.pieces.clear()
	watch.chip(_thing(WALL) as CrackedWall, 180.0, -1.0)
	watch.throw_lumps(Vector2(800, 230), 5, 1.0)
	watch._throw_ground(Vector2(800, 240), 12)
	_check("  kiymik ve topak da", watch.pieces.shown() > 12 and watch.pieces.pieces().all(func(piece: SmashPieces.Piece) -> bool: return piece.sound == &""), watch.pieces.shown())
	await _slam_down(2)
	_check("  dusmanin parcasi da", _ash().size() >= 8 and _ash().all(func(piece: SmashPieces.Piece) -> bool: return piece.sound == &""))


## Oynanırken: kılıç tekeri kırar, parçaları yere düşünce duyulur
func _check_knocks_live() -> void:
	await _fresh(0)
	await _put(Vector2(790, 240))
	_listen()
	await _tap(&"attack")
	await _until(func() -> bool: return not broken.is_empty(), 20)
	await _frames(50)
	var sounds := heard.map(func(one: Heard) -> StringName: return one.kind).filter(func(kind: StringName) -> bool: return kind != SmashSounds.GRASS)
	_check("oynarken: once teker, sonra parcalari", sounds.size() >= 2 and sounds[0] == &"kir_teker" and sounds.slice(1).all(func(kind: StringName) -> bool: return kind == &"parca_tahta"), sounds)


## Kaya, tahta ve kılıç aynı anda çalınca ses patlamasın; ana oyunun kanalı sahne kapanınca eskisi gibi
func _check_ceiling() -> void:
	var bus := AudioServer.get_bus_index(&"Master")
	_check("ust uste binen sesler tavani asmaz", AudioServer.get_bus_effect_count(bus) == 1 and (AudioServer.get_bus_effect(bus, 0) as AudioEffectHardLimiter).ceiling_db < 0.0)
	world.free()
	_check("  sahneden cikinca kalkar", AudioServer.get_bus_effect_count(bus) == 0)


## Ana oyunda ve test odasında deneme yok
func _check_main_game() -> void:
	var clean := true
	for path: String in ["res://scenes/game.tscn", "res://scenes/test_room.tscn", "res://scenes/player.tscn", "res://scenes/kormos.tscn"]:
		for dependency: String in ResourceLoader.get_dependencies(path):
			clean = clean and not dependency.contains("smash") and not dependency.contains("breakable") and not dependency.contains("grass_field")
	_check("ana oyun ve test odasi kirilmayi, tepkili otu yuklemez", clean)
