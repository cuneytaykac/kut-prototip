extends "res://tools/check_awareness.gd"
## Yeni baltalının ana oyuna geçişi, pencere açmaz: yolun oda verileri yeni sahneyi ister, eski Körmös'ü kullananlar eskisiyle kalır,
## can eski Körmös'ünkiyle aynı (42 / 65), kalabalıkta tek savunan, ağır çekim ve parry sesi takılı kalmaz. Ayrı kullanıcı klasörü ister.
## godot --headless --fixed-fps 60 --path . res://tools/check_gecis.tscn

const OLD_PATH := "res://scenes/kormos.tscn"
const NEW_PATH := "res://scenes/kormos_yeni.tscn"
const MAIN := "res://scenes/kul_bozkiri.tscn"
const CROWD: Array[float] = [-20.0, 60.0, 140.0]      ## Üç baltalının oyuncunun önündeki yeri (SPOT'tan)
const CROWD_TIME := 30.0


## check_steppe "bu klasörde kayıt varsa durur" der; burada ana oyun sahnesi de açılıyor (demir kayda yazılır), onun için yalnız ayrı klasör aranır
func _ready() -> void:
	OS.add_logger(errors)
	if not OS.get_user_data_dir().contains("kut_demo") or FileAccess.file_exists(Meta.PATH):
		print("DURDU: kullanici klasoru ayri ve bos degil (", OS.get_user_data_dir(), ")")
		get_tree().quit(2)
		return
	_run.call_deferred()


func _finish() -> void:
	_check("hata satiri yok", errors.total == 0, "%d %s" % [errors.total, errors.first])
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


func _run() -> void:
	reparent(get_tree().root)
	get_tree().current_scene = null
	seed(3)
	_check_data()
	_check_health()
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	await _flat_room()
	await _check_crowd(AXE_NEW)
	await _check_crowd(KORMOS)
	await _check_clash()
	world.queue_free()
	await _frames(3)
	await _check_slow()
	_finish()


# ---------------- Veri ----------------

func _check_data() -> void:
	var files: Array[String] = ["res://data/run/kul_bozkiri.tres"]
	for name: String in DirAccess.get_files_at("res://data/run/fights"):
		files.append("res://data/run/fights/" + name.trim_suffix(".remap"))
	for i in 3:
		files.append("res://data/trial/steppe_fight_%d.tres" % (i + 1))
	var old: Array[String] = []
	var new := 0
	for path: String in files:
		var text := FileAccess.get_file_as_string(path)
		if text.contains('"%s"' % OLD_PATH):
			old.append(path.get_file())
		if text.contains('"%s"' % NEW_PATH):
			new += 1
	_check("yolun dovus dosyalarinda eski baltali yok", old.is_empty() and new == 19, "yeni %d dosya, eski %s" % [new, old])
	for path: String in ["res://scenes/game.tscn", "res://scenes/test_room.tscn", "res://scenes/kormos_chief.tscn"]:
		var text := FileAccess.get_file_as_string(path)
		_check("%s eski Kormos'te" % path.get_file(), text.contains(OLD_PATH) and not text.contains(NEW_PATH))
	for path: String in [OLD_PATH, "res://scenes/kormos_chief.tscn"]:
		var foe := (load(path) as PackedScene).instantiate() as Kormos
		var rules: Variant = foe.get(&"guard_rules")           # eski Körmös'te alan yok ya da boş; kurulunca da savunma almaz
		_check("%s yeni baltali degil, savunmasi yok" % path.get_file(), not foe is KormosYeni and (rules == null or not rules.is_on), foe.get_script().resource_path.get_file())
		foe.free()


func _check_health() -> void:
	var got: Array[String] = []
	var right := true
	for part: Array in [["start", 42], ["start_sturdy", 65], ["mastery", 42], ["mastery_sturdy", 65]]:
		var power := load("res://data/trial/steppe_power_%s.tres" % part[0]) as FightPower
		var old := (load(OLD_PATH) as PackedScene).instantiate() as Enemy
		var new := (load(NEW_PATH) as PackedScene).instantiate() as Enemy
		var archer := (load("res://scenes/okcu_yeni.tscn") as PackedScene).instantiate() as Enemy
		power.prepare(old)
		power.prepare(new)
		power.prepare(archer)
		got.append("%s: eski %d, yeni %d, okcu %d" % [part[0], old.max_hp, new.max_hp, archer.max_hp])
		right = right and new.max_hp == part[1] and old.max_hp == part[1] and archer.max_hp == (40 if (part[0] as String).ends_with("sturdy") else 20)
		old.free()
		new.free()
		archer.free()
	_check("yeni baltalinin cani dort gucte de eski Kormos'unkiyle ayni (42 / 65); okcu degismedi", right, "; ".join(got))


# ---------------- Kalabalık ----------------

## Üç baltalı, okçu ve domuz düz odada; robot dövüşür, canı doldurulur. Aynı düzen eski Körmös'le de oynanır: omuz payı karşılaştırılır
func _check_crowd(kind: String) -> void:
	var spots: PackedVector2Array = []
	for x: float in CROWD:
		spots.append(Vector2(SPOT + x, FLOOR))
	spots.append(Vector2(SPOT + 220.0, FLOOR))
	spots.append(Vector2(SPOT + 270.0, FLOOR))
	var foes := await _stage([kind, kind, kind, ARCHER, BOAR], spots)
	player.place_at(Vector2(SPOT - 120.0, FLOOR))
	var bot := FlawedPlayer.new()
	bot.world = world
	bot.random.seed = 5
	bot.play_as("acemi")                       # ağır vuran usta, savunanı hemen kırıp dövüşü kısaltıyor
	add_child(bot)
	var axes: Array[Kormos] = []
	for foe: Enemy in foes:
		if foe is Kormos:
			axes.append(foe as Kormos)
	var most := 0
	var guarding := 0                          # biri savunurken geçen kare
	var held := 0                              # savunan sırada görünen kare
	var others := 0                            # biri savunurken başka baltalının kaldırdığı balta
	var was: Dictionary[int, int] = {}
	var close := 0                             # iki baltalının gövdesi iç içe (ayakta, aynı zeminde)
	var deep := 0                              # yarı paydan da yakın: üst üste binmiş görünür
	var by_guard := 0                          # iç içe karelerin biri savunanla
	var run := 0                               # aralıksız en uzun derin iç içelik (kare)
	var longest := 0
	var standing := 0
	for tick in int(CROWD_TIME * 60.0):
		await _frames(1)
		player.health.fill()
		if world.fight == null or world.fight.is_over:
			break
		var defenders := 0
		for axe: Kormos in axes:
			if not is_instance_valid(axe) or axe.dead:
				continue
			var stance := axe.guard != null and axe.guard.in_stance()
			defenders += int(stance)
			held += int(stance and world.fight.queue.attackers().has(axe))
		most = maxi(most, defenders)
		guarding += int(defenders > 0)
		for i in axes.size():
			var axe := axes[i]
			if not is_instance_valid(axe) or axe.dead:
				continue
			if defenders > 0 and axe.state == Kormos.State.RAISE and was.get(i, -1) != Kormos.State.RAISE and not (axe.guard and axe.guard.in_stance()):
				others += 1
			was[i] = axe.state
			for j in range(i + 1, axes.size()):
				var other := axes[j]
				if is_instance_valid(other) and not other.dead and axe.state <= Kormos.State.WALK and other.state <= Kormos.State.WALK and absf(axe.position.y - other.position.y) < 4.0:
					standing += 1
					var off := absf(axe.position.x - other.position.x)
					close += int(off < APART)
					deep += int(off < APART / 2.0)
					by_guard += int(off < APART and (axe.guard != null and axe.guard.in_stance() or other.guard != null and other.guard.in_stance()))
					run = run + 1 if off < APART / 2.0 else 0
					longest = maxi(longest, run)
	bot.let_go()
	bot.queue_free()
	var left := axes.filter(func(axe: Variant) -> bool: return is_instance_valid(axe) and not axe.dead).size()
	var share := 100.0 * close / maxi(standing, 1)
	if kind == AXE_NEW:
		_check("kalabalik: ayni anda en cok bir baltali savunur", most == 1, "en cok %d, savunmali %.1f sn" % [most, guarding / 60.0])
		_check("kalabalik: savunan saldiri sirasini tutmuyor", held == 0, "%d kare" % held)
		_check("kalabalik: biri savunurken otekiler saldiriyor", others > 0, "%d balta kalkisi" % others)
	print("not   kalabalik %s: omuz payindan yakin %%%.1f (%d/%d kare, %d'i savunanla), yari paydan yakin %d kare, en uzun %.2f sn, sonda ayakta baltali %d"
			% [kind, share, close, standing, by_guard, deep, longest / 60.0, left])


# ---------------- Ağır çekim, ses ----------------

func _check_slow() -> void:
	var seen := await _open_main("Barrow2_Roof")
	var node := world.get_node_or_null(^"KormosYeniRoom") as KormosYeniRoom
	_check("ana oyunda agir cekim dugumu var", node != null and node.trial == world)
	if node == null:
		return
	# son düşen baltalı: klibin olaylarıyla yavaşlar, döner
	var rest := _living()
	rest.sort_custom(func(a: Enemy, b: Enemy) -> bool: return int(a is KormosArcher) > int(b is KormosArcher))
	for foe: Enemy in rest:
		_kill(foe)
		await _frames(1 if foe == rest[-1] else 30)
	_check("son baltali olunce agir cekim", await _until(func() -> bool: return Engine.time_scale == KormosYeniRoom.SLOW, 120), Engine.time_scale)
	_check("agir cekim biter", await _until(func() -> bool: return Engine.time_scale == 1.0, 240), Engine.time_scale)
	# yavaşken R
	await _open_main("Barrow2_Roof", seen)
	await _start_slow()
	world.retry()
	await _frames(20)
	_check("agir cekimde R: oyun hizi doner", Engine.time_scale == 1.0, Engine.time_scale)
	# yavaşken sonraki oda
	await _start_slow()
	world.load_room(world.chain.level_named("Camp1_Pen"))
	await _frames(20)
	_check("agir cekimde oda gecisi: oyun hizi doner", Engine.time_scale == 1.0, Engine.time_scale)
	# yavaşken ölüm
	await _open_main("Barrow2_Roof", seen)
	await _start_slow()
	player.take_damage(99, player.global_position.x + 20.0)
	for i in 600:
		await _frames(1)
		if get_tree().current_scene is HomeFireside:
			break
	await _frames(30)
	_check("agir cekimde olum: ev ocaginda oyun hizi 1", get_tree().current_scene is HomeFireside and Engine.time_scale == 1.0, Engine.time_scale)
	# baltalısız dövüş: yavaşlamaz
	await _open_main("Camp1_Pen", seen, true)
	var waves := 0
	var slowed := false
	for i in 900:
		await _frames(1)
		player.health.fill()
		for foe: Enemy in _living():
			if foe is Boar:
				_kill(foe)
				waves += 1
		slowed = slowed or world.get_node(^"KormosYeniRoom").is_slow
		if waves > 0 and _living().is_empty():
			break
	_check("baltali olmeden biten dalga yavaslatmaz", waves > 0 and not slowed, "%d domuz" % waves)


## Tek yeni baltalı ölümsüz tutulur, usta robot parry eder: yeni baltalının parry sesi bir kare için takılır, sonra oyunun sesleri döner
func _check_clash() -> void:
	await _stage([AXE_NEW], [Vector2(SPOT, FLOOR)])
	player.place_at(Vector2(SPOT - 60.0, FLOOR))
	var bot := FlawedPlayer.new()
	bot.world = world
	bot.random.seed = 9
	bot.play_as("usta")
	add_child(bot)
	var audio := player.get_node(^"Parry/Audio") as ParryAudio
	var clashes := [0]
	var count := func(_at: Vector2, _facing: float, _feel: ParrySettings) -> void: clashes[0] += 1
	player.parry.clashed.connect(count)
	var stuck := 0
	for i in 2400:
		await _frames(1)
		player.health.fill()
		stuck += int(not audio.trial_clashes.is_empty())
		for foe: Enemy in _living():
			foe.hp = foe.max_hp
		if clashes[0] >= 3:
			break
	await _frames(3)
	stuck += int(not audio.trial_clashes.is_empty())
	player.parry.clashed.disconnect(count)
	bot.let_go()
	bot.queue_free()
	_check("parry sesi takili kalmaz", stuck == 0 and clashes[0] > 0, "%d parry, %d kare takili" % [clashes[0], stuck])


## Odadakilerin hepsini düşürür; son baltalının ağır çekimi başlayana dek bekler
func _start_slow() -> void:
	await _until(func() -> bool: return world.fight != null and not _living().is_empty(), 120)
	for foe: Enemy in _living():
		_kill(foe)
	await _until(func() -> bool: return Engine.time_scale == KormosYeniRoom.SLOW, 120)
	_check("hazirlik: agir cekim basladi", Engine.time_scale == KormosYeniRoom.SLOW, Engine.time_scale)


## Ana oyunu (menüden açılan sahne) o odada açar. Dönen: sahne sayacı
func _open_main(level: String, count: int = 0, first: bool = false) -> int:
	seed(20 + count)
	Engine.time_scale = 1.0
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN)
	await _frames(3)
	await _until(func() -> bool: return get_tree().current_scene is SteppeTrial, 120)
	world = get_tree().current_scene as SteppeTrial
	await _frames(5)
	player = world.player
	world.chain.passed.clear()
	world.chain.teaching = first
	world.chain.deal(7)
	world.load_room.call_deferred(world.chain.level_named(level))
	await _frames(4)
	await _until(func() -> bool: return world.fight != null and (not _living().is_empty() or first), 240)
	player.health.fill()
	return count + 1
