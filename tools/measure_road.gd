extends Node
## Yol odalarının ölçümü, pencere açmaz: oynatıcı her odayı baştan çıkışa oynar; süre, ölüm, kalan can. Düz obaları kusurlu oynatıcı
## (FlawedPlayer) kendi oynar; yolu bilinmesi gereken kurganları yolu bilen (RoadPlayer) oynar: dövüşte ikisi aynıdır.
## Oda, geliştirici sahnesinde (scenes/trial/steppe_chain.tscn) adıyla açılır; ölünce ev ocağı açılır, sıradaki deneme yeni sahneyle başlar.
## Kullanıcının kaydına yazmasın diye AYRI bir kullanıcı klasörüyle çalıştırılır (demir kayda yazılır).
## godot --headless --fixed-fps 60 --path . res://tools/measure_road.tscn [-- <oda adı> ...]
## Oda adının sonuna "+" yazılırsa odanın isteğe bağlı yolu oynanır (RoadPlayer.DETOURS: Kurgan 4'ün mezarı).
## Satırlar: "OLCUM oda oyuncu tohum sonuc sure can olen" ve odanın özeti "OZET ...".
## Koşunun tamamı:  ... res://tools/measure_road.tscn -- kosu   → zincirin sekiz odası baştan bitiş ekranına, oda oda süre ve toplam
## ("KOSU ..." satırları): ilk koşunun öğretme sırası üç oynatıcıyla, sonra karışık tohumlar. Ara ocakta yalnız yürünür, ateş yakılmaz.

const SAFE_MARK := "kut_demo"
const SCENE := "res://scenes/trial/steppe_chain.tscn"
const ROOMS: Array[String] = ["Camp1_Pen", "Camp2_Alleys", "Camp3_Tower", "Camp4_Square", "Barrow1_Twins", "Barrow2_Roof", "Barrow3_Slope", "Barrow4_Great", "Barrow4_Great+", "Steppe_Boss"]
const RUN_WORD := "kosu"
const RUNS: Array[Array] = [["siradan", 200, true], ["usta", 201, true], ["acemi", 202, true], ["siradan", 203, false], ["siradan", 204, false], ["siradan", 205, false],
	["usta", 206, false], ["usta", 207, false], ["acemi", 208, false], ["acemi", 209, false]]   ## [oynatıcı, tohum, ilk koşu mu]
const FIRST_RUNS: Array[Array] = [["siradan", 210, true], ["siradan", 211, true], ["siradan", 212, true], ["siradan", 213, true], ["usta", 214, true], ["usta", 215, true],
	["acemi", 216, true], ["acemi", 217, true], ["acemi", 218, true], ["acemi", 219, true]]   ## KUT_ILK=1 ile: yalnız ilk koşu, on deneme
const OLD_WAVES := "KUT_ESKI"                ## Bu ortam değişkeni bir klasör gösterirse yol odalarının dövüşü oradaki eski dosyalardan okunur ve ilk koşu dövüşü kullanılmaz (önce/sonra ölçümü)
const DETOUR_MARK := "+"
const PLAYERS: Array[String] = ["siradan", "siradan", "siradan", "siradan", "usta", "usta", "acemi", "acemi"]
const TRACE_PLAYERS: Array[String] = ["siradan"]     ## KUT_IZ=1 ile: tek deneme, adım adım iz
const LIMIT := 150.0                         ## Bir deneme en çok bu kadar sürer (sn, oyun saati)
const STUCK := 12.0                          ## Bu kadar süre yerinden kıpırdamayan takılmıştır (sn)

var world: SteppeTrial
var robot: FlawedPlayer
var _arrivals: Array[Dictionary] = []        ## KUT_GELIS=1 ile: odaya giren her düşman (tür, yer, ekranda mı, oyuncuya ne zaman ulaştı)


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), ").")
		get_tree().quit(2)
		return
	_run.call_deferred()


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _run() -> void:
	reparent(get_tree().root)
	get_tree().current_scene = null
	var asked := OS.get_cmdline_user_args()
	if not asked.is_empty() and asked[0] == RUN_WORD:
		await _measure_runs()
		print("SONUC: olcum bitti")
		get_tree().quit()
		return
	var rooms: Array[String] = []
	rooms.assign(Array(asked) if not asked.is_empty() else ROOMS)
	for level: String in rooms:
		var times: Array[float] = []
		var deaths := 0
		var stuck := 0
		var players := TRACE_PLAYERS if OS.get_environment("KUT_IZ") == "1" else PLAYERS
		for index in players.size():
			var result: Array = await _play(level, players[index], 100 + index)
			print("OLCUM %s %s %d %s %.1f can %d olen %d yer %s" % [level, players[index], 100 + index, result[0], result[1], result[2], result[3], result[4]])
			if result[0] == "cikti":
				times.append(result[1])
			elif result[0] == "oldu":
				deaths += 1
			else:
				stuck += 1
		times.sort()
		print("OZET %s: %d denemede %d cikis, %d olum, %d takilma; sure en az %.0f, orta %.0f, en cok %.0f sn" % [level, players.size(), times.size(), deaths, stuck,
				times[0] if times else 0.0, times[times.size() / 2] if times else 0.0, times[-1] if times else 0.0])
	print("SONUC: olcum bitti")
	get_tree().quit()


## Odanın oynatıcısı: bozkır odalarını ParkurPlayer, yolu bilinen odaları RoadPlayer, ötekileri kusurlu oynatıcı kendi oynar
func _set_robot(level: String, kind: String, run_seed: int, detour: bool) -> void:
	var steppe := world.current_index < ParkurPlayer.STONES.size()
	var here := world.chain.current()            # koşunun yolunda olmayan oda adıyla açılmışsa null
	var hearth := here != null and here.kind == RunRoom.Kind.HEARTH
	robot = ParkurPlayer.new() if steppe else RoadPlayer.new() if RoadPlayer.knows(level) or hearth else FlawedPlayer.new()
	robot.world = world
	robot.random.seed = run_seed
	robot.play_as(kind)
	add_child(robot)
	if steppe:
		(robot as ParkurPlayer).follow(ParkurPlayer.STONES[world.current_index])
	elif robot is RoadPlayer and not RoadPlayer.knows(level):
		(robot as RoadPlayer).follow([["go", float(world.loader.levels[world.current_index]["pxWid"]) - 6.0]])      # ara ocak: yürüyüp geçer
	elif robot is RoadPlayer and detour and RoadPlayer.DETOURS.has(level):
		(robot as RoadPlayer).detour(level)
	elif robot is RoadPlayer:
		(robot as RoadPlayer).take(level)
	if robot is RoadPlayer:
		(robot as RoadPlayer).trace = OS.get_environment("KUT_IZ") == "1"


func _measure_runs() -> void:
	var totals: Array[float] = []
	for run: Array in (FIRST_RUNS if OS.get_environment("KUT_ILK") == "1" else RUNS):
		var result: Array = await _play_run(run[0], run[1], run[2])
		print("KOSU %s %d %s: %s; toplam %.0f sn (%.1f dk) %s can %d" % [run[0], run[1], "ilk" if run[2] else "karisik", result[0], result[1], result[1] / 60.0, result[2], result[3]])
		if result[2] == "bitti":
			totals.append(result[1])
	totals.sort()
	print("OZET kosu: %d kosudan %d bitti; toplam en az %.0f, orta %.0f, en cok %.0f sn" % [RUNS.size(), totals.size(), totals[0] if totals else 0.0, totals[totals.size() / 2] if totals else 0.0,
			totals[-1] if totals else 0.0])


## Bir koşu, ilk odadan bitiş ekranına: [oda oda süreler (yazı), toplam süre, sonuç (bitti, oldu, takildi, sure), kalan can]
func _play_run(kind: String, run_seed: int, teaching: bool) -> Array:
	seed(run_seed)
	get_tree().paused = false
	get_tree().change_scene_to_file(SCENE)
	await _frames(2)
	while not get_tree().current_scene is SteppeTrial:
		await _frames(1)
	world = get_tree().current_scene as SteppeTrial
	await _frames(5)
	var game := world.get_node(^"Game") as SteppeGame
	world.chain.passed.clear()                   # ölçümün kaydında önceki koşunun geçtiği duraklar durur: koşunun türünü ölçüm söyler
	world.chain.teaching = teaching
	world.loader.run_seed = run_seed
	world.chain.deal(run_seed)
	if OS.has_environment(OLD_WAVES):
		for room: RunRoom in world.chain.plan.rooms():
			var old := "%s/%s" % [OS.get_environment(OLD_WAVES), room.fight.resource_path.get_file()] if room.fight else ""
			if room.fight:
				world.fights[room.level] = load(old) as RoomFightPlan
			elif world.chain._usual.has(room.level):
				world.fights[room.level] = world.chain._usual[room.level]
	world.load_room.call_deferred(world.first_room())
	await _frames(3)
	var player := world.player
	var parts: Array[String] = []
	var total := 0
	var result := "bitti"
	while result == "bitti" and not game.end_screen.is_open():
		var room := world.current_index
		var level := world.loader.level_id(room)
		_set_robot(level, kind, run_seed, true)      # koşuda mezara da iner (Kurgan 4): uzun yol ölçülür
		var ticks := 0
		var still := 0
		var last_spot := player.global_position
		_watch_arrivals()
		while world.current_index == room and not game.end_screen.is_open():
			await _frames(1)
			ticks += 1
			_follow_arrivals(player)
			if not is_instance_valid(world) or not get_tree().current_scene is SteppeTrial or player.state == Player.State.DEAD:
				result = "oldu"
				break
			if ticks > int(LIMIT * 60.0):
				result = "sure"
				break
			if ticks % 60 == 0:
				still = still + 1 if player.global_position.distance_to(last_spot) < 6.0 else 0
				last_spot = player.global_position
				if still >= int(STUCK):
					result = "takildi"
					break
		total += ticks
		parts.append("%s %.0f%s" % [level, ticks / 60.0, " (can %d)" % player.health.hp if OS.get_environment("KUT_CAN") == "1" and is_instance_valid(player) else ""])
		_print_arrivals(level)
		if result != "bitti" and robot is ParkurPlayer and not (robot as ParkurPlayer).stuck_at.is_empty():
			parts.append("adim " + (robot as ParkurPlayer).stuck_at)
		robot.let_go()
		robot.queue_free()
		await _frames(6)
	var hp := player.health.hp if is_instance_valid(player) else 0
	if result == "oldu":
		while not get_tree().current_scene is HomeFireside:
			await _frames(1)
	get_tree().paused = false
	await _frames(6)
	return [", ".join(parts), total / 60.0, result, hp]


# ---------------- Gelişler (KUT_GELIS=1) ----------------

## Odanın dövüşüne giren her düşmanı kaydeder: yerinde duran (ilk karelerde), gökten inen, kenardan yürüyen
func _watch_arrivals() -> void:
	_arrivals.clear()
	if OS.get_environment("KUT_GELIS") != "1" or world.fight == null:
		return
	var fight := world.fight
	var born := [0]
	var count := func() -> void: born[0] += 1
	get_tree().physics_frame.connect(count)
	fight.tree_exiting.connect(func() -> void: get_tree().physics_frame.disconnect(count))
	var fallen: Array[Enemy] = []
	fight.set_off.connect(func(enemy: Enemy, _time: float) -> void: fallen.append(enemy))
	fight.joined.connect(func(enemy: Enemy) -> void:
		var kind := "Bas" if enemy is KormosChief else "Okcu" if enemy is KormosArcher else "Kormos" if enemy is Kormos else "Domuz"
		var how := "gokten" if fallen.has(enemy) else "yerinde" if born[0] < 6 else "yuruyerek"
		_arrivals.append({"enemy": enemy, "kind": kind, "how": how, "at": enemy.position, "seen": RoomFight.is_on_screen(enemy), "tick": born[0], "player": world.player.global_position, "reached": -1, "now": 0}))


func _follow_arrivals(player: Player) -> void:
	for one: Dictionary in _arrivals:
		one["now"] += 1
		var enemy: Variant = one["enemy"]
		if one["reached"] < 0 and is_instance_valid(enemy) and (enemy as Enemy).global_position.distance_to(player.global_position) < 70.0:
			one["reached"] = one["now"]


func _print_arrivals(level: String) -> void:
	for one: Dictionary in _arrivals:
		var enemy: Variant = one["enemy"]
		var alive := is_instance_valid(enemy) and not (enemy as Enemy).is_queued_for_deletion()
		print("GELIS %s %s %s %.1f sn yer (%d, %d) oyuncu (%d, %d) %s; %s; %s" % [level, one["kind"], one["how"], one["tick"] / 60.0, one["at"].x, one["at"].y, one["player"].x, one["player"].y,
				"EKRANDA BELIRDI" if one["seen"] and one["how"] == "yuruyerek" else "ekranda" if one["seen"] else "ekran disinda",
				"oyuncuya %.1f sn'de ulasti" % (one["reached"] / 60.0) if one["reached"] >= 0 else "OYUNCUYA ULASMADI",
				"oda bitince sag, yeri (%d, %d)" % [(enemy as Enemy).global_position.x, (enemy as Enemy).global_position.y] if alive else "oldu"])


## Bir deneme: [sonuç (cikti, oldu, takildi, sure), süre, kalan can, ölen düşman, son yer]
func _play(level: String, kind: String, run_seed: int) -> Array:
	seed(run_seed)
	get_tree().paused = false                    # boss alanının çıkışı bitiş ekranını açar, oyun durur
	get_tree().change_scene_to_file(SCENE)
	await _frames(2)
	while not get_tree().current_scene is SteppeTrial:
		await _frames(1)
	world = get_tree().current_scene as SteppeTrial
	await _frames(5)
	var detour := level.ends_with(DETOUR_MARK)
	level = level.trim_suffix(DETOUR_MARK)
	world.load_room.call_deferred(world.chain.level_named(level))
	await _frames(3)
	var player := world.player
	var room := world.current_index
	_set_robot(level, kind, run_seed, detour)
	var killed := [0]
	var seen: Dictionary[int, bool] = {}
	var ticks := 0
	var result := "sure"
	var last_spot := player.global_position
	var still := 0
	while ticks < int(LIMIT * 60.0):
		await _frames(1)
		ticks += 1
		if not is_instance_valid(world) or not get_tree().current_scene is SteppeTrial or player.state == Player.State.DEAD:
			result = "oldu"
			break
		if world.current_index != room:
			result = "cikti"
			break
		if world.fight:
			for enemy: Enemy in world.fight.living():
				seen[enemy.get_instance_id()] = true
			killed[0] = seen.size() - world.fight.living().size()
		if ticks % 60 == 0:
			still = still + 1 if player.global_position.distance_to(last_spot) < 6.0 else 0
			last_spot = player.global_position
			if still >= int(STUCK):
				result = "takildi"
				break
	var hp := player.health.hp if is_instance_valid(player) else 0
	var spot := "%s" % Vector2i(player.global_position) if is_instance_valid(player) else ""
	if robot is ParkurPlayer and not (robot as ParkurPlayer).stuck_at.is_empty():
		spot += " adim " + (robot as ParkurPlayer).stuck_at
	robot.let_go()
	robot.queue_free()
	if result == "oldu":
		while not get_tree().current_scene is HomeFireside:
			await _frames(1)
	await _frames(6)                             # oda geçişi bitsin: sahne, geçişin ortasında değişmesin
	return [result, ticks / 60.0, hp, killed[0], spot]
