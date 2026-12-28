extends Node
## Koşunun oda zinciri (RunChain, RunPlan, RunStop, RunRoom), pencere açmaz: duraklardan tohumla seçim ve diziliş, ilk koşunun
## öğretme sırası, oda dosyaları (kutu odaların ölçüleri, duvar boyları, dövüş yerleri), menüden açılan oyunda baştan sona yürüyüş
## (iki bozkır odası, iki oba, ara ocak, iki kurgan, boss alanı), koşu başına köz kuralı, mezardaki demir yığını, ara ocağa konan ateş,
## ocak kancası (room_entered), bitince ve ölünce ev ocağı,
## geliştiricinin oda atlayıcısı (RoomJump), zincirsiz deneme sahnesinin eskisi gibi kalması.
## Kullanıcının kaydına yazmasın diye AYRI bir kullanıcı klasörüyle çalıştırılır; kayıt bulursa çıkar.
## godot --headless --fixed-fps 60 --path . res://tools/check_run_chain.tscn

const PLAN := "res://data/run/kul_bozkiri.tres"
const GAME := "res://scenes/kul_bozkiri.tscn"
const HOME := "res://scenes/fireside/home_fireside.tscn"
const TRIAL := "res://scenes/trial/steppe.tscn"
const DEV := "res://scenes/trial/steppe_chain.tscn"
const MENU := "res://scenes/main_menu.tscn"
const MAIN_FILE := "res://levels/kul_bozkiri.ldtk"
const ROAD_FILE := "res://levels/kul_bozkiri_yol.ldtk"
const STOPS: Array[StringName] = [&"acik_bozkir", &"yikik_oba", &"ara_ocak", &"kurganlar", &"bozkirin_sonu"]
const STEPPE: Array[String] = ["Steppe1_Fight", "Steppe2_TwoPaths", "Steppe3_Climb"]
const CAMPS: Array[String] = ["Camp1_Pen", "Camp2_Alleys", "Camp3_Tower", "Camp4_Square"]             ## İlk ikisi kolay küme (1. sıra), son ikisi zor küme (2. sıra)
const BARROWS: Array[String] = ["Barrow1_Twins", "Barrow2_Roof", "Barrow3_Slope", "Barrow4_Great"]
const EMBER_ROOMS: Array[String] = ["Camp2_Alleys", "Barrow2_Roof", "Barrow4_Great"]                  ## Közü olan odalar; boss alanında da bir tane var
const EMBER_RULES := "res://data/objects/ember.tres"   ## Kodlama'nın közü: sayıyı köz kendi tutar
const EMBER_PICTURE := "koz"                           ## Eski köz resmi: yol odalarında artık yok
const BOAR_WALL_ROOMS: Array[String] = ["Camp1_Pen", "Camp4_Square"]                                  ## Domuzun kırdığı barikat
const TOMB := "Barrow4_Great"
const TOMB_OLD := "res://data/run/fights/barrow4_tomb.tres"   ## Baş Körmös'ten önceki ikili (Körmös, domuz): dosyası duruyor, odada yok
const TOMB_CHIEF := "res://data/run/fights/barrow4_tomb_chief.tres"
const CHIEF_SCENE := "res://scenes/kormos_chief.tscn"   ## Kodlama'nın Baş Körmös'ü
const CACHE_SCENE := "res://scenes/iron_cache.tscn"
const STEPPE_FIGHTS: Array[String] = ["res://data/trial/steppe_fight_1.tres", "res://data/trial/steppe_fight_2.tres", "res://data/trial/steppe_fight_3.tres"]   ## Bozkır odalarının her zamanki dövüşü: deneme sahnesinden gelir (Kodlama'nın)
const KINDS := {"res://scenes/kormos.tscn": "kormos", "res://scenes/kormos_yeni.tscn": "kormos",      ## 28 Aralık: odaların baltalısı yeni sahne, aynı rol
		"res://scenes/boar.tscn": "boar", "res://scenes/okcu_yeni.tscn": "archer", "res://scenes/kormos_chief.tscn": "chief"}
const FIRST_SIZES := {"Steppe1_Fight": [1, 1, 1], "Steppe2_TwoPaths": [1, 2], "Camp1_Pen": [1, 1, 1], "Camp4_Square": [2, 1, 2], "Barrow1_Twins": [1, 2, 1, 1], "Barrow4_Great": [4, 1, 2]}   ## İlk koşunun dalgaları
const FIRST_AT_START := {"Steppe1_Fight": ["kormos"], "Steppe2_TwoPaths": ["kormos"], "Camp1_Pen": ["boar"], "Camp4_Square": [], "Barrow1_Twins": ["archer"],
		"Barrow4_Great": ["archer", "archer", "chief", "kormos", "kormos"]}          ## İlk koşuda oda açılınca yerinde duranlar
const USUAL_MIX := {"Camp1_Pen": [2, 2, 0], "Camp2_Alleys": [5, 1, 1], "Camp3_Tower": [3, 2, 1], "Camp4_Square": [5, 1, 1], "Barrow1_Twins": [4, 0, 2], "Barrow2_Roof": [3, 0, 1],
		"Barrow3_Slope": [4, 2, 1], "Barrow4_Great": [5, 0, 2]}                      ## Sonraki koşular: Körmös, domuz, Okçu (geliş biçimi değişti, bileşim değişmedi)
const SLAM_SHARE := Vector2(0.37, 0.43)      ## Çakılan Körmös'ün payı: yaklaşık yüzde 40 (karar 26 Aralık)
const HEARTH := "Steppe_Hearth"
const BOSS := "Steppe_Boss"
const ROAD_LEVELS: Array[String] = ["Steppe_Hearth", "Steppe_Boss", "Camp1_Pen", "Camp2_Alleys", "Barrow1_Twins", "Barrow2_Roof", "Camp3_Tower", "Camp4_Square", "Barrow3_Slope", "Barrow4_Great"]
const FIRST_ROAD: Array[String] = ["Steppe1_Fight", "Steppe2_TwoPaths", "Camp1_Pen", "Camp4_Square", "Steppe_Hearth", "Barrow1_Twins", "Barrow4_Great", "Steppe_Boss"]   ## İlk koşu: öğretme sırası
const ROAD_SIZE := 8
const WALL_SIZES: Array[Vector2] = [Vector2(16, 64), Vector2(64, 16), Vector2(16, 48)]   ## Dik perde, yatay kapak, yırtık keçe
const BOSS_CURTAIN := Vector2(16, 80)        ## Boss alanının perdesi
const START := 40.0                      ## Oyuncu her odada solda başlar
const SEEDS := 300
const DEATH_TIME := 1.3
const GRID := 16

var errors := ErrorCount.new()
var world: SteppeTrial
var game: SteppeGame
var chain: RunChain
var player: Player
var entered: Array = []                  ## room_entered ile gelenler: [tür, oda adı]
var deals := 0
var passed := 0
var failed := 0


## Koşu sırasında motorun ve betiklerin yazdığı hatalar (uyarılar sayılmaz)
class ErrorCount extends Logger:
	var total := 0
	var first := ""

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor: bool, type: int, _traces: Array[ScriptBacktrace]) -> void:
		if type != ERROR_TYPE_WARNING:
			total += 1
			if first.is_empty():
				first = "%s:%d %s %s" % [file, line, code, rationale]


func _ready() -> void:
	OS.add_logger(errors)
	if FileAccess.file_exists(Meta.PATH):
		print("DURDU: burada bir kayıt var (", OS.get_user_data_dir(), "). Ayrı kullanıcı klasörüyle çalıştır.")
		get_tree().quit(2)
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _run() -> void:
	seed(7)
	reparent(get_tree().root)           # sahne değişince betik silinmesin
	get_tree().current_scene = null
	_check_plan()
	_check_dealing()
	_check_files()
	_check_fights()
	_check_intro()
	await _open(GAME)
	_check_scene()
	await _check_walk()
	await _check_end_and_home()
	await _check_second_run()
	await _check_death()
	await _open(GAME)
	await _check_walk_in_and_fire()
	await _check_walk_ins()
	await _check_retry_and_stray()
	await _check_other_order()
	await _check_stop_flags()
	_close()
	await _open(DEV)
	await _check_jump()
	_close()
	await _check_plain_trial()
	_check("kayit: yalniz 'bir kosu sona erdi' ve 'durak gecildi' bayraklari; demir ve ustalik yazilmadi", Meta.has_flag(SteppeGame.RUN_ENDED) and Meta.iron == 0 and Meta.mastery == 0
			and Meta.flags.keys().all(func(flag: String) -> bool: return flag == SteppeGame.RUN_ENDED or flag.begins_with(SteppeGame.STOP_PASSED)), Meta.flags)
	_check("hata satiri yok", errors.total == 0, errors.first)
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


# ---------------- Yardımcılar ----------------

func _check(label: String, ok: bool, value: Variant = "") -> void:
	passed += int(ok)
	failed += int(not ok)
	print("%s  %s  %s" % ["ok   " if ok else "KALDI", label, value])


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _until(condition: Callable, limit: int) -> bool:
	for i in limit:
		if condition.call():
			return true
		await _frames(1)
	return condition.call()


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await _frames(2)


## Sahneyi açar (menüden açılır gibi: ağacın açık sahnesi olur); koşunun sahnesiyse dünyayı ve zinciri tutar
func _open(scene: String) -> void:
	var before := get_tree().current_scene.get_instance_id() if get_tree().current_scene else 0      # eski sahne silinir: düğümün kendisi tutulmaz
	get_tree().change_scene_to_file(scene)
	await _until(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.get_instance_id() != before, 120)
	_take(get_tree().current_scene as SteppeTrial)
	await _frames(5)


func _take(trial: SteppeTrial) -> void:
	world = trial
	game = world.get_node_or_null(^"Game") as SteppeGame if world else null
	chain = world.chain if world else null
	player = world.player if world else null
	entered.clear()
	deals = 0
	if chain:
		chain.room_entered.connect(func(kind: RunRoom.Kind, room: RunRoom) -> void: entered.append([kind, room.level]))
		chain.dealt.connect(func() -> void: deals += 1)


func _close() -> void:
	get_tree().paused = false
	Engine.time_scale = 1.0


func _home() -> HomeFireside:
	return get_tree().current_scene as HomeFireside


func _level() -> String:
	return world.loader.level_id(world.current_index)


func _road() -> Array:
	return _names(chain.order)


func _room() -> Node2D:
	return world.get_child(0) as Node2D


func _in_room(fits: Callable) -> Array[Node]:
	return _room().get_children().filter(func(node: Node) -> bool: return fits.call(node) and not node.is_queued_for_deletion())


## Odada sağ olan düşmanların türleri, sıralı
func _living_kinds() -> Array:
	var kinds: Array = world.fight.living().map(func(enemy: Enemy) -> String: return KINDS[enemy.scene_file_path]) if world.fight else []
	kinds.sort()
	return kinds


func _captions() -> Array:
	return _in_room(func(node: Node) -> bool: return node is RoomCaption).map(func(node: Node) -> String: return (node as Label).text)


func _named(node_name: String) -> Node2D:
	return _room().get_node_or_null(node_name) as Node2D


## Odadaki közler (yanık ya da sönük)
func _embers() -> Array[Node]:
	return _in_room(func(node: Node) -> bool: return node is Ember)


## Odadaki süs köz resimleri (ana dosyanın bozkır odalarında; zincir gizler)
func _fake_embers() -> Array[Node]:
	var look := world.loader.room_looks.get(_level()) as RoomLook
	var fakes: Array = look.props.filter(func(prop: PropLook) -> bool: return prop.kind == EMBER_PICTURE).map(func(prop: PropLook) -> Texture2D: return prop.texture) if look else []
	return _in_room(func(node: Node) -> bool: return node is SceneryProp and (node as SceneryProp).texture in fakes)


## Odadaki közlerin hepsi yanık mı
func _lit() -> bool:
	return _embers().all(func(node: Node) -> bool: return (node as Ember).is_lit)


func _firesides() -> Array[Node]:
	return _in_room(func(node: Node) -> bool: return node is Fireside)


## Odanın çıkışına koyar: oyuncu oradan kendi geçmiş gibi. Sıradaki oda kurulana dek bekler
func _walk_out() -> void:
	var from := _room().get_instance_id()            # eski oda silinir: düğümün kendisi tutulmaz
	var exits := _in_room(func(node: Node) -> bool: return node is RoomExit)
	player.place_at((exits[0] as Node2D).global_position - Vector2(2.0, 0.0))
	await _until(func() -> bool: return _room().get_instance_id() != from, 30)
	await _frames(8)


func _jumps(from: Node = null, found: Array[Node] = []) -> Array[Node]:
	for child: Node in (from if from else world).get_children():
		if child is RoomJump:
			found.append(child)
		_jumps(child, found)
	return found


func _order(run_seed: int, plan: RunPlan, teaching: bool = false) -> Array:
	return _names(plan.deal(run_seed, teaching))


func _levels_of(path: String) -> Array:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	return data["levels"]


func _level_named(level: String) -> Dictionary:
	for one: Dictionary in _levels_of(MAIN_FILE) + _levels_of(ROAD_FILE):
		if one["identifier"] == level:
			return one
	return {}


func _entities(level: Dictionary, kind: String) -> Array:
	var found: Array = []
	for layer: Dictionary in level["layerInstances"]:
		for entity: Dictionary in layer["entityInstances"]:
			if entity["__identifier"] == kind:
				found.append(entity)
	return found


func _field(entity: Dictionary, field_name: String) -> Variant:
	for field: Dictionary in entity["fieldInstances"]:
		if field["__identifier"] == field_name:
			return field["__value"]
	return null


## O noktadaki hücre: 0 boş, 1 zemin, 2 çatlak zemin, 3 arka duvar, 4 tahta; odanın dışı boş
func _cell(level: Dictionary, x: float, y: float) -> int:
	var layer: Dictionary = (level["layerInstances"] as Array).filter(func(one: Dictionary) -> bool: return one["__identifier"] == "Collision")[0]
	var cx := floori(x / GRID)
	var cy := floori(y / GRID)
	if cx < 0 or cy < 0 or cx >= int(layer["__cWid"]) or cy >= int(layer["__cHei"]):
		return 0
	return int(layer["intGridCsv"][cy * int(layer["__cWid"]) + cx])


## Ayak orada yere basar mı: altı dolu (zemin ya da tahta), kendisi boş
func _stands(level: Dictionary, foot: Vector2) -> bool:
	return _cell(level, foot.x, foot.y + 1.0) in [1, 2, 4] and _cell(level, foot.x, foot.y - 1.0) in [0, 3, 4]


## Kayıtta "geçildi" bayrağı olan duraklar, plandaki sırayla
func _passed_stops() -> Array[StringName]:
	return STOPS.filter(func(id: StringName) -> bool: return Meta.has_flag(SteppeGame.STOP_PASSED + id))


## Odanın tanıtım dövüşü; yoksa null
func _first_of(level: String) -> RoomFightPlan:
	for room: RunRoom in chain.plan.rooms():
		if room.level == level:
			return room.first_fight
	return null


## O x'te, y'ye en yakın basılır yer (16'lık adımlarla, en çok 128 birim uzakta); yoksa y'nin kendisi
func _foot_at(level: Dictionary, x: float, y: float) -> float:
	for step in 9:
		for way: float in [1.0, -1.0]:
			if _stands(level, Vector2(x, y + way * step * GRID)):
				return y + way * step * GRID
	return y


## Denetimin kendi durağı: plandaki odalara dokunmadan seçimi dener. slots: her odanın sırası; teachers: öğretme odalarının yeri
func _stop(id: StringName, slots: Array[int], teachers: Array[int] = []) -> RunStop:
	var stop := RunStop.new()
	stop.id = id
	for index in slots.size():
		var room := RunRoom.new()
		room.level = "%s_%d" % [id, index]
		room.slot = slots[index]
		room.teaches = index in teachers
		stop.rooms.append(room)
	return stop


func _names(rooms: Array) -> Array:
	return rooms.map(func(room: RunRoom) -> String: return room.level)


func _teachers(stop: RunStop) -> Array:
	return _names(stop.rooms.filter(func(room: RunRoom) -> bool: return room.teaches))


func _is_idle() -> bool:
	return player.state == Player.State.MOVE and player.combat.phase == PlayerCombat.Phase.NONE


## Durağın soluna geçer, yüzünü ona döner, bir kez savurur
func _strike(station: Node2D) -> void:
	await _until(_is_idle, 90)
	player.place_at(Vector2(station.global_position.x - 14.0, station.global_position.y))
	Input.action_press(&"move_right")
	await _frames(2)
	Input.action_release(&"move_right")
	await _until(func() -> bool: return player.is_on_floor() and absf(player.velocity.x) < 1.0, 40)
	Input.action_press(&"attack")
	await _frames(3)
	Input.action_release(&"attack")
	await _until(func() -> bool: return player.combat.phase == PlayerCombat.Phase.ACTIVE, 30)
	await _until(_is_idle, 90)
	await _frames(2)


# ---------------- Plan ve seçim ----------------

func _check_plan() -> void:
	var plan := load(PLAN) as RunPlan
	_check("plan: bes durak, yol sirasiyla", plan != null and plan.stops.map(func(stop: RunStop) -> StringName: return stop.id) == STOPS, plan.stops.map(func(stop: RunStop) -> StringName: return stop.id))
	_check("  her duragin adi var", plan.stops.all(func(stop: RunStop) -> bool: return not stop.title.is_empty()))
	var steppe := plan.stops[0]
	_check("  acik bozkir: havuzda uc oda, kosuya ikisi (ilki sabit, sonra 2. ya da 3.)", _names(steppe.rooms) == STEPPE and steppe.slots() == [1, 2] and _names(steppe.rooms_in(1)) == [STEPPE[0]]
			and _names(steppe.rooms_in(2)) == [STEPPE[1], STEPPE[2]] and steppe.rooms.map(func(room: RunRoom) -> int: return room.tier) == [1, 2, 3], steppe.slots())
	var hearth := plan.stops[2].rooms
	var last := plan.stops[4].rooms
	_check("  ara ocak: tek oda, turu belli, yer tutucu yazisi kalkti (ates gercek)", hearth.size() == 1 and hearth[0].level == HEARTH and hearth[0].kind == RunRoom.Kind.HEARTH and hearth[0].caption.is_empty() and hearth[0].look != null)
	_check("  boss: bozkirin sonunun son sirasinda tek oda, turu ve yazisi belli", last[-1].level == BOSS and last[-1].kind == RunRoom.Kind.BOSS and last[-1].caption == "BOSS"
			and plan.stops[4].slots()[-1] == last[-1].slot and plan.stops[4].rooms_in(last[-1].slot).size() == 1, plan.stops[4].slots())
	for pair: Array in [[plan.stops[1], CAMPS, "yikik oba"], [plan.stops[3], BARROWS, "kurganlar"]]:
		var stop := pair[0] as RunStop
		_check("  %s: dort oda iki sirada (kolay kumeden biri, sonra zor kumeden biri), dovusu ve gorunusu kendi verisinde" % pair[2], _names(stop.rooms) == pair[1] and stop.slots() == [1, 2]
				and _names(stop.rooms_in(1)) == (pair[1] as Array).slice(0, 2) and _names(stop.rooms_in(2)) == (pair[1] as Array).slice(2)
				and stop.rooms.all(func(room: RunRoom) -> bool: return room.kind == RunRoom.Kind.FIGHT and room.fight != null and not room.fight.waves.is_empty() and room.look != null and room.caption.is_empty()), _names(stop.rooms))
	_check("  ogretme odalari: 2. bozkir odasi, Oba 1 ve 4, Kurgan 1 ve 4", _teachers(plan.stops[0]) == [STEPPE[1]] and _teachers(plan.stops[1]) == [CAMPS[0], CAMPS[3]] and _teachers(plan.stops[3]) == [BARROWS[0], BARROWS[3]]
			and _teachers(plan.stops[2]).is_empty() and _teachers(plan.stops[4]).is_empty())
	var names := _names(plan.rooms())
	_check("  bir oda yalniz bir durakta", names.all(func(level: String) -> bool: return names.count(level) == 1), names)
	_check("  stop_of odanin duragini verir", plan.stop_of(hearth[0]) == plan.stops[2] and plan.stop_of(RunRoom.new()) == null)
	var same := true
	var shaped := true
	var taught := true
	var roads: Dictionary[String, bool] = {}
	for run_seed in SEEDS:
		var order := _order(run_seed, plan)
		same = same and order == _order(run_seed, plan)
		shaped = shaped and order.size() == ROAD_SIZE and order[0] == STEPPE[0] and order[1] in [STEPPE[1], STEPPE[2]] and order[2] in CAMPS.slice(0, 2) and order[3] in CAMPS.slice(2)
		shaped = shaped and order[4] == HEARTH and order[5] in BARROWS.slice(0, 2) and order[6] in BARROWS.slice(2) and order[7] == BOSS
		taught = taught and _order(run_seed, plan, true) == FIRST_ROAD
		roads["%s %s %s %s %s" % [order[1], order[2], order[3], order[5], order[6]]] = true
	_check("  ayni tohum ayni dizilis (%d tohum)" % SEEDS, same)
	_check("  her kosu sekiz oda: iki bozkir odasi, kolay oba, zor oba, ara ocak, kolay kurgan, zor kurgan, boss", shaped)
	_check("  ilk kosu hangi tohumla olursa olsun ogretme sirasiyla (Oba 1, Oba 4, Kurgan 1, Kurgan 4)", taught, _order(1, plan, true))
	_check("  sonraki kosular karisik: otuz iki ayri yolun hepsi cikar", roads.size() == 32, roads.size())
	_check_embers(plan)


## Köz: üç odada ve boss alanında var. Kaçının yanık geleceğini köz kendi sayar (ilk karşılaşılan ikisi); zincir seçmez
func _check_embers(plan: RunPlan) -> void:
	var marked := _names(plan.rooms().filter(func(room: RunRoom) -> bool: return room.ember))
	var rules := load(EMBER_RULES) as EmberRules
	_check("koz: Oba 2, Kurgan 2, Kurgan 4 ve boss alaninda; sayiyi koz tutar, en cok 2 (zincirde ayri secim yok)", marked == [EMBER_ROOMS[0], EMBER_ROOMS[1], EMBER_ROOMS[2], BOSS]
			and rules != null and rules.max_per_run == 2 and plan.get(&"max_embers") == null and not plan.has_method(&"embers_of"), [marked, rules.max_per_run if rules else -1])
	var counts: Dictionary[int, int] = {}
	for run_seed in SEEDS:
		var places := _names(plan.deal(run_seed)).filter(func(level: String) -> bool: return level in EMBER_ROOMS + [BOSS])
		counts[places.size()] = counts.get(places.size(), 0) + 1
	_check("  bir kosunun yolunda 1-4 koz olur (boss alaninki hep var) (%d tohum)" % SEEDS, counts.keys().min() == 1 and counts.keys().max() == 4 and counts.size() == 4, counts)
	var fixed: Array[String] = []
	for level_name: String in EMBER_ROOMS + [BOSS]:
		if _entities(_level_named(level_name), "Ember").all(func(entity: Dictionary) -> bool: return _field(entity, "AlwaysLit") == true):
			fixed.append(level_name)
	_check("  mezarin ve boss alaninin kozu hep yanik (AlwaysLit), sayiya girmez; sayiya giren yalniz Oba 2 ve Kurgan 2: hicbir koz sonuk gelmez", fixed == [TOMB, BOSS]
			and EMBER_ROOMS.size() - 1 <= rules.max_per_run, fixed)
	var first := _names(plan.deal(1, true)).filter(func(level: String) -> bool: return level in EMBER_ROOMS + [BOSS])
	_check("  ilk kosunun yolunda iki koz: Kurgan 4'un mezari ve boss alani", first == [TOMB, BOSS], first)


## Havuzdan seçim, denetimin kendi duraklarıyla: oda planındaki kurallar (ilk oda kolay kümeden, ikincisi zor kümeden; nefes odası hep sonda)
func _check_dealing() -> void:
	var plan := RunPlan.new()
	plan.stops = [_stop(&"a", [1, 2, 2]), _stop(&"oba", [1, 1, 2, 2, 2]), _stop(&"son", [1, 1, 2, 9])]
	var oba := plan.stops[1]
	var seen: Dictionary[String, int] = {}
	var pairs: Dictionary[String, bool] = {}
	var sized := true
	var easy_first := true
	var framed := true
	var same := true
	for run_seed in SEEDS:
		var order := _names(plan.deal(run_seed))
		sized = sized and order.size() == 7
		easy_first = easy_first and order[2] in ["oba_0", "oba_1"] and order[3] in ["oba_2", "oba_3", "oba_4"]
		framed = framed and order[0] == "a_0" and order[1] in ["a_1", "a_2"] and order[4] in ["son_0", "son_1"] and order[5] == "son_2" and order[6] == "son_3"
		same = same and order == _names(plan.deal(run_seed))
		pairs[order[2] + order[3]] = true
		for level: String in order:
			seen[level] = seen.get(level, 0) + 1
	_check("secim: her siradan bir oda gelir (uc durak, yedi sira, yedi oda)", sized)
	_check("  obada once kolay kumeden, sonra zor kumeden", easy_first)
	_check("  duraklarin ve siralarin yeri bozulmaz; sirada tek olan oda her kosuda gelir", framed and seen["a_0"] == SEEDS and seen["son_2"] == SEEDS and seen["son_3"] == SEEDS)
	_check("  ayni tohum ayni dizilis", same)
	_check("  havuzdaki her oda siraya girer, kosular birbirine benzemez", seen.size() == 12 and seen.values().min() > SEEDS / 10 and pairs.size() == 6, [seen, pairs.size()])
	_check("  dizilisi sira belirler, listedeki yer degil", _names(_stop(&"x", [3, 1, 2]).deal(5)) == ["x_1", "x_2", "x_0"], _names(_stop(&"x", [3, 1, 2]).deal(5)))
	_check("  bos durak kosuya oda vermez", _stop(&"e", []).deal(5).is_empty() and _stop(&"e", []).slots().is_empty())
	# İlk koşu: öğretme odası olan sırada zar atılmaz; olmayan sıra her zamanki zarını atar
	var school := _stop(&"okul", [1, 1, 2, 2, 2], [1, 3])
	var plain := _stop(&"okul", [1, 1, 2, 2, 2])
	var half := _stop(&"yari", [1, 1, 2, 2], [0])
	var first_fixed := true
	var later_mixed: Dictionary[String, bool] = {}
	var untouched := true
	for run_seed in SEEDS:
		first_fixed = first_fixed and _names(school.deal(run_seed, true)) == ["okul_1", "okul_3"]
		later_mixed["".join(_names(school.deal(run_seed)))] = true
		untouched = untouched and _names(school.deal(run_seed)) == _names(plain.deal(run_seed))
		untouched = untouched and _names(half.deal(run_seed, true))[0] == "yari_0" and _names(half.deal(run_seed, true))[1] == _names(half.deal(run_seed))[1]
	_check("  ilk kosu: ogretme odasi olan sirada o oda gelir (%d tohum)" % SEEDS, first_fixed and school.teacher_in(1) == school.rooms[1] and school.teacher_in(2) == school.rooms[3] and plain.teacher_in(1) == null)
	_check("  sonraki kosularda ogretme isareti secimi degistirmez; ogretme odasi olmayan sira ilk kosuda da zar atar", untouched and later_mixed.size() == 6, later_mixed.size())
	# Başka sıraya, başka durağa oda eklemek ya da araya durak koymak bu sıranın seçimini değiştirmez: her sıra kendi zarını atar
	var before: Array = []
	for run_seed in 60:
		before.append(_names(oba.deal(run_seed))[0])
	var extra := RunRoom.new()
	extra.level = "oba_yeni"
	extra.slot = 2
	oba.rooms.append(extra)
	plan.stops[0].rooms.append(RunRoom.new())
	plan.stops.insert(1, _stop(&"new", [1, 1]))
	var kept := true
	var comes := false
	for run_seed in 60:
		var order := _names(plan.deal(run_seed))
		kept = kept and order[3] == before[run_seed]
		comes = comes or order[4] == "oba_yeni"
	_check("  baska siraya ya da duraga oda, araya durak eklemek bu siranin secimini degistirmez", kept)
	_check("  havuza eklenen oda kosuya girer: kod degismeden", comes)


# ---------------- Oda dosyaları ----------------

func _check_files() -> void:
	var plan := load(PLAN) as RunPlan
	_check("oda dosyalari: plan ek dosyayi gosterir", plan.level_files == [ROAD_FILE], plan.level_files)
	var levels := _levels_of(MAIN_FILE) + _levels_of(ROAD_FILE)
	var names := levels.map(func(level: Dictionary) -> String: return String(level["identifier"]))
	_check("  ana dosya uc oda (dokunulmadi), ek dosya ara ocak, boss alani ve sekiz kutu oda", _levels_of(MAIN_FILE).size() == 3 and names == STEPPE + ROAD_LEVELS, names)
	_check("  plandaki her oda dosyalarda var, ad cakismasi yok", plan.rooms().all(func(room: RunRoom) -> bool: return names.count(room.level) == 1) and plan.rooms().size() == names.size())
	var doors := true
	for level: Dictionary in levels:
		var starts := _entities(level, "PlayerStart")
		var exits := _entities(level, "Exit")
		doors = doors and starts.size() == 1 and exits.size() == 1 and absf(float(starts[0]["px"][0]) - START) < 1.0 and float(exits[0]["px"][0]) > float(level["pxWid"]) - 16.0
		doors = doors and _stands(level, Vector2(starts[0]["px"][0], starts[0]["px"][1])) and _stands(level, Vector2(exits[0]["px"][0], exits[0]["px"][1]))
	_check("  her odada bir giris (solda) ve bir cikis (sag kenarda), ikisi de yere basar", doors)
	for level_name: String in [HEARTH]:
		var level := _level_named(level_name)
		var cells: Array = (level["layerInstances"] as Array).filter(func(layer: Dictionary) -> bool: return layer["__identifier"] == "Collision")[0]["intGridCsv"]
		_check("  %s: bir ekran, duz zemin, baska varlik yok" % level_name, int(level["pxWid"]) == 480 and int(level["pxHei"]) == 272 and cells.slice(0, 450).max() == 0 and cells.slice(450).min() == 1
				and (level["layerInstances"] as Array).all(func(layer: Dictionary) -> bool: return (layer["entityInstances"] as Array).size() in [0, 2]))
	_check_boss_file()
	var look := load("res://data/scenery/steppe_dusk_look.tres") as RoomLook
	var sizes := {"Camp1_Pen": Vector2i(1280, 272), "Camp2_Alleys": Vector2i(1440, 272), "Barrow1_Twins": Vector2i(1280, 336), "Barrow2_Roof": Vector2i(1120, 400),
			"Camp3_Tower": Vector2i(960, 544), "Camp4_Square": Vector2i(1280, 272), "Barrow3_Slope": Vector2i(960, 480), "Barrow4_Great": Vector2i(1280, 432)}
	var walls := {"Camp1_Pen": [Vector2(16, 64)], "Camp2_Alleys": [Vector2(16, 48)], "Barrow1_Twins": [], "Barrow2_Roof": [Vector2(64, 16), Vector2(16, 64)],
			"Camp3_Tower": [], "Camp4_Square": [Vector2(16, 64)], "Barrow3_Slope": [], "Barrow4_Great": [Vector2(64, 16), Vector2(16, 64)]}
	var plan_rooms := (load(PLAN) as RunPlan).rooms()
	for level_name: String in CAMPS + BARROWS:
		var level := _level_named(level_name)
		_check("  %s: boyu plandaki gibi" % level_name, Vector2i(int(level["pxWid"]), int(level["pxHei"])) == sizes[level_name], [level["pxWid"], level["pxHei"]])
		var loose: Array = []
		for kind: String in ["LeapStone", "Breakable", "Scenery"]:
			for entity: Dictionary in _entities(level, kind):
				if not _stands(level, Vector2(entity["px"][0], entity["px"][1])):
					loose.append([kind, entity["px"]])
		_check("    sicrama nesneleri, esya ve sus yere basar (%d sicrama, %d esya)" % [_entities(level, "LeapStone").size(), _entities(level, "Breakable").size()], loose.is_empty()
				and _entities(level, "LeapStone").size() >= 1 and _entities(level, "Breakable").size() >= 5, loose)
		var silent: Array = []
		for entity: Dictionary in _entities(level, "Breakable"):
			var prop := look.props.filter(func(one: PropLook) -> bool: return one.resource_name == _field(entity, "Picture"))
			if prop.size() != 1 or (prop[0] as PropLook).sound.is_empty() or (prop[0] as PropLook).piece_sound.is_empty():
				silent.append(_field(entity, "Picture"))
		_check("    kirilan her esyanin resmi ve sesi var", silent.is_empty(), silent)
		var found := _entities(level, "CrackedWall")
		var boxes := found.map(func(entity: Dictionary) -> Vector2: return Vector2(entity["width"], entity["height"]))
		_check("    catlak duvarlar: sayisi ve boylari plandaki gibi, hepsi bilinen uc boydan", boxes == walls[level_name] and boxes.all(func(box: Vector2) -> bool: return box in WALL_SIZES), boxes)
		var rested := true
		for entity: Dictionary in found:
			var foot := Vector2(entity["px"][0], entity["px"][1])
			var wide := float(entity["width"])
			if wide > float(entity["height"]):        # yatay kapak: iki ucu zemine oturur, deliği tam örter, altı boş
				rested = rested and _cell(level, foot.x - wide / 2.0 - 1.0, foot.y - 1.0) == 1 and _cell(level, foot.x + wide / 2.0 + 1.0, foot.y - 1.0) == 1 and _cell(level, foot.x, foot.y + 1.0) == 0
				rested = rested and _cell(level, foot.x - wide / 2.0 + 1.0, foot.y - 1.0) == 0 and _cell(level, foot.x + wide / 2.0 - 1.0, foot.y - 1.0) == 0
			else:
				rested = rested and _stands(level, foot)
		_check("    duvarlar yerine oturur (dik olan yere basar; kapak deligi tam orter, alti bos)", rested)
		var boar_breaks := found.map(func(entity: Dictionary) -> bool: return _field(entity, "BoarBreaks") == true)
		_check("    domuzun kirdigi barikat yalniz Oba 1 ve Oba 4'te", boar_breaks.count(true) == int(level_name in BOAR_WALL_ROOMS), boar_breaks)
		var tags := (found + _entities(level, "LeapStone")).map(func(entity: Dictionary) -> String: return String(_field(entity, "Name")))
		_check("    duvarlarin ve sicrama nesnelerinin adi var, odada tek", tags.all(func(one: String) -> bool: return one.length() == 2 and tags.count(one) == 1), tags)
		var embers := _entities(level, "Ember")
		var pictures := _entities(level, "Scenery").filter(func(entity: Dictionary) -> bool: return _field(entity, "Picture") == EMBER_PICTURE)
		var room: RunRoom = plan_rooms.filter(func(one: RunRoom) -> bool: return one.level == level_name)[0]
		var caches := _entities(level, "IronCache")
		_check("    kozu verideki isaretle ayni (%d), gercek koz (Ember), yere basar, resim koz kalmadi; demir yigini yalniz Kurgan 4'te" % embers.size(), embers.size() == int(level_name in EMBER_ROOMS)
				and room.ember == (level_name in EMBER_ROOMS) and pictures.is_empty() and embers.all(func(entity: Dictionary) -> bool: return _stands(level, Vector2(entity["px"][0], entity["px"][1])))
				and caches.size() == int(level_name == TOMB), [embers.size(), pictures.size(), caches.size()])
	var tomb := _level_named(TOMB)
	var lid: Dictionary = _entities(tomb, "CrackedWall")[0]
	var cache: Dictionary = _entities(tomb, "IronCache")[0]
	var cache_at := Vector2(cache["px"][0], cache["px"][1])
	var chief := load(TOMB_CHIEF) as FightWave
	var pair := load(TOMB_OLD) as FightWave
	var tomb_fight := (plan_rooms.filter(func(one: RunRoom) -> bool: return one.level == TOMB)[0] as RunRoom).fight
	var ember: Dictionary = _entities(tomb, "Ember")[0]
	_check("  Kurgan 4'un mezari: demir yigini mezarin icinde yere basar, sayisi kuraldan (alan bos)", _stands(tomb, cache_at) and cache_at.y > float(lid["px"][1]) + 100.0 and _field(cache, "Amount") == null
			and (load(CACHE_SCENE) as PackedScene) != null, [cache_at, _field(cache, "Amount")])
	_check("  mezarda Bas Kormos: yalniz, kapagin tam altinda, yere basar; eski ikili (Kormos, domuz) odada yok, dosyasi duruyor", chief.enemies.size() == 1 and chief.spots.size() == 1
			and chief.enemies[0].resource_path == CHIEF_SCENE and is_equal_approx(chief.spots[0].x, float(lid["px"][0])) and _stands(tomb, chief.spots[0])
			and tomb_fight.waves.has(chief) and not tomb_fight.waves.has(pair) and pair != null and pair.enemies.size() == 2, chief.spots)
	_check("  mezarda uc sey birlikte: Bas Kormos, koz, demir yigini (koz ve yigin kapagin altindaki katta)", int(ember["px"][1]) == int(cache_at.y) and int(ember["px"][1]) == int(chief.spots[0].y)
			and float(ember["px"][0]) < cache_at.x and cache_at.x < chief.spots[0].x, [ember["px"], cache_at, chief.spots[0]])
	var road_defs: Array = (JSON.parse_string(FileAccess.get_file_as_string(ROAD_FILE)) as Dictionary)["defs"]["entities"]
	var cache_defs: Array = road_defs.filter(func(one: Dictionary) -> bool: return one["identifier"] == "IronCache")
	var ember_defs: Array = road_defs.filter(func(one: Dictionary) -> bool: return one["identifier"] == "Ember")
	_check("  demir yigininin LDtk tanimi ek dosyada: alani Amount", cache_defs.size() == 1 and (cache_defs[0]["fieldDefs"] as Array).map(func(field: Dictionary) -> String: return field["identifier"]) == ["Amount"])
	_check("  kozun LDtk tanimi ek dosyada: adi Ember, tek alani AlwaysLit (bossa false), ayagi alt ortada", ember_defs.size() == 1 and (ember_defs[0]["fieldDefs"] as Array).map(func(field: Dictionary) -> String: return field["identifier"]) == ["AlwaysLit"]
			and ember_defs[0]["fieldDefs"][0]["defaultOverride"]["params"] == [false] and is_equal_approx(ember_defs[0]["pivotX"], 0.5)
			and is_equal_approx(ember_defs[0]["pivotY"], 1.0), ember_defs.size())


## Boss alanı: Oynanış'ın ölçüleri. Giriş üst sahanlıkta, iki perde arenayı kapatır, iki zincir halkası, iki tahta; boss'un kendisi yok
func _check_boss_file() -> void:
	var level := _level_named(BOSS)
	var start := _entities(level, "PlayerStart")[0]["px"] as Array
	var walls := _entities(level, "CrackedWall")
	var leaps := _entities(level, "LeapStone")
	_check("  %s: 960x320, giris ust sahanlikta (y 128), cikis zeminde" % BOSS, int(level["pxWid"]) == 960 and int(level["pxHei"]) == 320 and int(start[1]) == 128 and int(_entities(level, "Exit")[0]["px"][1]) == 288, start)
	var closed := true
	for wall: Dictionary in walls:
		var foot := Vector2(wall["px"][0], wall["px"][1])
		closed = closed and Vector2(wall["width"], wall["height"]) == BOSS_CURTAIN and _stands(level, foot) and _cell(level, foot.x, foot.y - BOSS_CURTAIN.y - 1.0) == 1 and _field(wall, "BoarBreaks") == false
	_check("    iki perde (16x80): P1 x 184, P2 x 776; ikisi de yere basar, ustleri kapali (asilmaz)", walls.size() == 2 and closed
			and walls.map(func(wall: Dictionary) -> int: return int(wall["px"][0])) == [184, 776], walls.map(func(wall: Dictionary) -> Array: return wall["px"]))
	_check("    tek sicrama nesnesi (T1 x 400; x 560'taki kalkti), arenada yere basar; iki tahta y 224'te", leaps.map(func(leap: Dictionary) -> Vector2: return Vector2(leap["px"][0], leap["px"][1])) == [Vector2(400, 288)]
			and _cell(level, 320.0, 225.0) == 4 and _cell(level, 640.0, 225.0) == 4, leaps.map(func(leap: Dictionary) -> Array: return leap["px"]))
	var arena := true
	for x in range(200, 768, 16):
		arena = arena and _stands(level, Vector2(x, 288.0))
	var embers := _entities(level, "Ember")
	_check("    arena duz (x 192-768); kozu (Ember) sol perdenin ardinda; dusman ve demir yok", arena and embers.size() == 1 and int(embers[0]["px"][0]) < 184 and _entities(level, "IronCache").is_empty()
			and _entities(level, "Kormos").is_empty() and _entities(level, "Breakable").size() == 2, embers.size())


## Kutu odaların dövüşleri: baştan duranlar yere basar, gökten inenlerin alanı odanın içinde ve zeminin üstünde
func _check_fights() -> void:
	var plan := load(PLAN) as RunPlan
	var counts := {"Camp1_Pen": [2, 1, 1], "Camp2_Alleys": [3, 1, 2, 1], "Barrow1_Twins": [3, 2, 1], "Barrow2_Roof": [4],
			"Camp3_Tower": [5, 1], "Camp4_Square": [2, 3, 2], "Barrow3_Slope": [3, 3, 1], "Barrow4_Great": [4, 1, 3]}
	for room: RunRoom in plan.stops[1].rooms + plan.stops[3].rooms:
		_check_fight("dovus %s" % room.level, room.level, room.fight, counts[room.level])
	for room: RunRoom in plan.rooms():
		if room.first_fight:
			_check_fight("ilk kosunun dovusu %s" % room.level, room.level, room.first_fight, FIRST_SIZES.get(room.level, []))


func _check_fight(label: String, level_name: String, fight: RoomFightPlan, wanted: Array) -> void:
	var level := _level_named(level_name)
	var wide := float(level["pxWid"])
	var loose: Array = []
	var sizes: Array = []
	for wave: FightWave in fight.waves:
		sizes.append(wave.enemies.size() + wave.on_foot.size())
		for spot: Vector2 in wave.spots:
			if not _stands(level, spot):
				loose.append(spot)
		if not wave.spots.is_empty() and wave.spots.size() != wave.enemies.size():
			loose.append("yer sayisi")
		if wave.spots.is_empty() and not wave.enemies.is_empty():
			if wave.ground.x < 0.0 or wave.ground.y > wide or wave.ground.x >= wave.ground.y or not _stands(level, Vector2(wave.ground.x, wave.floor_y)) or not _stands(level, Vector2(wave.ground.y, wave.floor_y)):
				loose.append(wave.ground)
		if wave.spots.is_empty() and wave.zone.has_area():       # alanla gelen: alan odanın içinde, bastıkları kat alanın içinde
			if not Rect2(0.0, 0.0, wide, float(level["pxHei"])).encloses(wave.zone) or wave.floor_y < wave.zone.position.y or wave.floor_y > wave.zone.end.y:
				loose.append(wave.zone)
		elif wave.spots.is_empty() and (wave.past_x <= START or wave.past_x >= wide):
			loose.append(wave.past_x)
	_check("%s: gelisler plandaki gibi %s; duranlar yere basar, inenlerin alani zeminde, cizgiler odanin icinde" % [label, wanted], sizes == wanted and loose.is_empty(), [sizes, loose])


# ---------------- Tanıtım sırası ve geliş biçimi ----------------

func _kinds(scenes: Array) -> Array:
	return scenes.map(func(scene: PackedScene) -> String: return KINDS[scene.resource_path])


## Dövüşün sayımı: türler ve Körmös'ün gelişi (slam gökten çakılan, foot kenardan yürüyen, stand yerinde duran)
func _tally(fight: RoomFightPlan) -> Dictionary:
	var tally := {"kormos": 0, "boar": 0, "archer": 0, "chief": 0, "slam": 0, "foot": 0, "stand": 0}
	for wave: FightWave in fight.waves:
		for kind: String in _kinds(wave.enemies):
			tally[kind] += 1
			if kind == "kormos":
				tally["slam" if wave.spots.is_empty() else "stand"] += 1
		for kind: String in _kinds(wave.on_foot):
			tally[kind] += 1
			if kind == "kormos":
				tally["foot"] += 1
	return tally


## Oda açılınca yerinde duranlar (yeri verilen dalgalar hemen gelir), sıralı
func _at_start(fight: RoomFightPlan) -> Array:
	var kinds: Array = []
	for wave: FightWave in fight.waves:
		if not wave.spots.is_empty():
			kinds.append_array(_kinds(wave.enemies))
	kinds.sort()
	return kinds


## Odanın her zamanki dövüşü: kendi verisindeki, yoksa deneme sahnesindeki (bozkır odaları)
func _usual(room: RunRoom) -> RoomFightPlan:
	if room.fight:
		return room.fight
	return load(STEPPE_FIGHTS[STEPPE.find(room.level)]) as RoomFightPlan if room.level in STEPPE else null


func _sum(tallies: Array, key: String) -> int:
	return tallies.reduce(func(total: int, tally: Dictionary) -> int: return total + int(tally[key]), 0)


## Üç ve daha çok Körmös'ü birden getiren dalgada en az biri çakılır (yerinde duranlar gelen sayılmaz)
func _has_plain_trio(fight: RoomFightPlan) -> bool:
	return fight.waves.any(func(wave: FightWave) -> bool:
		var slams := _kinds(wave.enemies).count("kormos") if wave.spots.is_empty() else 0
		return wave.spots.is_empty() and slams + _kinds(wave.on_foot).count("kormos") >= 3 and slams == 0)


func _check_intro() -> void:
	var plan := load(PLAN) as RunPlan
	var rooms: Array = plan.deal(1, true).filter(func(room: RunRoom) -> bool: return room.kind == RunRoom.Kind.FIGHT)
	_check("tanitim: ilk kosunun alti dovus odasinin ilk kosu dovusu var, oteki odalarin yok", rooms.size() == 6 and plan.rooms().all(func(room: RunRoom) -> bool: return (room.first_fight != null) == (room in rooms)),
			_names(plan.rooms().filter(func(room: RunRoom) -> bool: return room.first_fight != null)))
	if rooms.any(func(room: RunRoom) -> bool: return room.first_fight == null):
		return
	var firsts: Array = rooms.map(func(room: RunRoom) -> Dictionary: return _tally(room.first_fight))
	var starts: Array = rooms.map(func(room: RunRoom) -> Array: return _at_start(room.first_fight))
	_check("  oda acilinca yerinde duranlar plandaki gibi", range(6).all(func(i: int) -> bool: return starts[i] == FIRST_AT_START[rooms[i].level]), starts)
	_check("  acik bozkirda yalniz Kormos; ilk karsilasma tek Kormos", _sum(firsts.slice(0, 2), "boar") + _sum(firsts.slice(0, 2), "archer") == 0 and starts[0] == ["kormos"] and starts[1] == ["kormos"], starts.slice(0, 2))
	_check("  obada domuz ilk kez tek basina (Oba 1); obadan once domuz yok", starts[2] == ["boar"] and _sum(firsts.slice(0, 2), "boar") == 0 and firsts[2]["boar"] > 0, starts[2])
	_check("  kurganda Okcu ilk kez tek basina (Kurgan 1); kurgandan once Okcu yok", starts[4] == ["archer"] and _sum(firsts.slice(0, 4), "archer") == 0 and firsts[4]["archer"] > 0, starts[4])
	_check("  Bas Kormos yalniz buyuk kurganin mezarinda", firsts[5]["chief"] == 1 and _sum(firsts, "chief") == 1)
	var first_share := _sum(firsts, "slam") / float(_sum(firsts, "kormos"))
	_check("  ilk kosu: 17 Kormos, 4 domuz, 4 Okcu; Kormos'un 7'si cakilir, 6'si kenardan yuruyerek girer, 4'u yerinde durur", [_sum(firsts, "kormos"), _sum(firsts, "boar"), _sum(firsts, "archer"), _sum(firsts, "slam"), _sum(firsts, "foot"),
			_sum(firsts, "stand")] == [17, 4, 4, 7, 6, 4], [_sum(firsts, "kormos"), _sum(firsts, "boar"), _sum(firsts, "archer"), _sum(firsts, "slam"), _sum(firsts, "foot"), _sum(firsts, "stand")])
	_check("  ilk kosuda cakilan payi yaklasik yuzde 40", first_share >= SLAM_SHARE.x and first_share <= SLAM_SHARE.y, "%.1f" % (first_share * 100.0))
	# Sonraki koşular: bileşim bugünkü, geliş biçimi değişti
	var mix_ok := plan.stops[1].rooms + plan.stops[3].rooms
	_check("sonraki kosular: oba ve kurgan odalarinin bilesimi degismedi (Kormos, domuz, Okcu)", mix_ok.all(func(room: RunRoom) -> bool:
		var tally := _tally(room.fight)
		return [tally["kormos"], tally["boar"], tally["archer"]] == USUAL_MIX[room.level]))
	var roads: Dictionary[String, Array] = {}
	for run_seed in SEEDS:
		var order: Array = plan.deal(run_seed)
		roads[" ".join(_names(order))] = order
	var shares: Array[float] = []
	var slams := 0
	var kormos := 0
	var walkers: Array[int] = []
	for road: String in roads:
		var tallies: Array = roads[road].filter(func(room: RunRoom) -> bool: return _usual(room) != null).map(func(room: RunRoom) -> Dictionary: return _tally(_usual(room)))
		shares.append(_sum(tallies, "slam") / float(_sum(tallies, "kormos")))
		slams += _sum(tallies, "slam")
		kormos += _sum(tallies, "kormos")
		walkers.append(_sum(tallies, "foot"))
	var share := slams / float(maxi(kormos, 1))
	_check("  32 yolun ortalamasinda cakilan Kormos payi yaklasik yuzde 40", roads.size() == 32 and share >= SLAM_SHARE.x and share <= SLAM_SHARE.y,
			"ortalama %.1f, en az %.1f, en cok %.1f; kosu basina %.1f Kormos, %.1f cakilan" % [share * 100.0, shares.min() * 100.0, shares.max() * 100.0, kormos / 32.0, slams / 32.0])
	_check("  her kosuda en az bir Kormos kenardan yuruyerek girer", walkers.min() >= 1, "en az %d, en cok %d, ortalama %.1f" % [walkers.min(), walkers.max(), walkers.reduce(func(a: int, b: int) -> int: return a + b, 0) / 32.0])
	var trios: Array = plan.rooms().filter(func(room: RunRoom) -> bool: return (_usual(room) != null and _has_plain_trio(_usual(room))) or (room.first_fight != null and _has_plain_trio(room.first_fight)))
	_check("  uc Kormos birden duz gelmez: uc ve daha cok Kormos getiren her dalgada en az biri cakilir", trios.is_empty(), _names(trios))


# ---------------- Oyunda ----------------

func _check_scene() -> void:
	_check("oyun: zincir kurulu, plani yuklu", chain != null and chain.plan == load(PLAN) and chain.trial == world and game != null)
	_check("  on uc oda yuklu, ilk ucu ana dosyanin odalari", world.loader.level_count() == 13 and (STEPPE + ROAD_LEVELS).all(func(level: String) -> bool: return chain.level_named(level) == (STEPPE + ROAD_LEVELS).find(level)), world.loader.level_count())
	_check("  temiz kayitta ilk kosu: ogretme sirasi (2. bozkir odasi, Oba 1, Oba 4, ara ocak, Kurgan 1, Kurgan 4, boss)", chain.teaching and _road() == FIRST_ROAD and chain.size() == ROAD_SIZE, _road())
	_check("  zincir koz secmez: sayim kozun (ilk oda acik, yanik gelen koz yok)", chain.get(&"embers") == null and not chain.has_method(&"ember_in") and Ember.lit_this_run() == 0, Ember.lit_this_run())
	_check("  ilk oda acik, zincirin basi", world.current_index == 0 and world.first_room() == 0 and world.last_room() == chain.level_named(BOSS) and chain.place_of(0) == 0 and chain.current() == chain.order[0])
	_check("  boss alani: dovusu yok (boss daha yok), gorunusu var; otekilerin gorunusu, dovus odalarinin dovusu yerinde", not world.fights.has(HEARTH) and not world.fights.has(BOSS) and world.loader.room_looks.has(BOSS)
			and (STEPPE + CAMPS + BARROWS).all(func(level: String) -> bool: return world.fights.has(level) and world.loader.room_looks.has(level)) and world.loader.room_looks.has(HEARTH))
	_check("  oda yazisi bozkir odasinda yok", _captions().is_empty())
	var menu := (load(MENU) as PackedScene).instantiate()
	var home := (load(HOME) as PackedScene).instantiate() as HomeFireside
	_check("  menu ev ocagini acar, ev ocagi bu sahneyi; oda atlayici yok", menu.get(&"game_scene") == HOME and home.run_scene == GAME and game.home_scene == HOME and _jumps().is_empty()
			and not Array(ResourceLoader.get_dependencies(GAME)).any(func(item: String) -> bool: return item.contains("room_jump")), [menu.get(&"game_scene"), home.run_scene])
	menu.free()
	home.free()
	var loops := world.get_children().filter(func(node: Node) -> bool: return node is RunLoop)
	_check("  dongunun kancasi kabukta, bir tane, kabuktan sonra; olunce ev ocagi", loops.size() == 1 and loops[0].get_index() > game.get_index() and (loops[0] as RunLoop).home_scene == HOME, loops.size())


## Baştan sona: her odanın çıkışından sıradakine
func _check_walk() -> void:
	entered.clear()
	player.add_sparks(3)
	_check("ilk kosu: zincir odalara tanitim dovuslerini kurdu; ilk odada tek Kormos", chain.teaching and chain.order.all(func(room: RunRoom) -> bool: return room.first_fight == null or world.fights[room.level] == room.first_fight)
			and _living_kinds() == FIRST_AT_START[FIRST_ROAD[0]], _living_kinds())
	var road := world.get_node(^"RoadFireside")      # türü adıyla yazılmaz: sınıf listesi eski kalmış projede de yüklensin
	for place in range(1, FIRST_ROAD.size()):
		var seed_before := world.loader.run_seed
		await _walk_out()
		var start := _entities(_level_named(FIRST_ROAD[place]), "PlayerStart")[0]["px"] as Array
		_check("cikistan %d. oda: %s" % [place + 1, FIRST_ROAD[place]], _level() == FIRST_ROAD[place] and chain.place_of(world.current_index) == place, _level())
		_check("  oyuncu odanin girisinde, yerde; kivilcim tasinir, tohum ayni", player.global_position.distance_to(Vector2(start[0], start[1])) < 20.0 and player.is_on_floor() and player.spark_count() == 3 and world.loader.run_seed == seed_before,
				[player.global_position, player.spark_count()])
		_check("  bitis ekrani acilmaz", not game.end_screen.is_open() and not get_tree().paused)
		if FIRST_ROAD[place] == HEARTH:
			await _check_road_fire(road)
		elif FIRST_ROAD[place] != BOSS:
			var boar_walls := _in_room(func(node: Node) -> bool: return node is CrackedWall).map(func(node: Node) -> bool: return (node as CrackedWall).boar_breaks)
			_check("  domuzun kirdigi barikat yalniz Oba 1 ve Oba 4'te, oyunda da (alan dosyadan duvara gecer)", boar_walls.count(true) == int(FIRST_ROAD[place] in BOAR_WALL_ROOMS), boar_walls)
			var caches := _in_room(func(node: Node) -> bool: return node.scene_file_path == CACHE_SCENE)
			var is_road_room: bool = FIRST_ROAD[place] in CAMPS + BARROWS        # bozkır odalarındaki köz süstür (ana dosya): koşunun köz kuralına girmez
			_check("  sus koz resmi gorunmez: bozkir odasinda bir tane var, gizli; yol odasinda hic yok", _fake_embers().size() == int(not is_road_room)
					and _fake_embers().all(func(node: Node) -> bool: return not (node as Node2D).visible), _fake_embers().size())
			_check("  demir yigini yalniz Kurgan 4'un mezarinda; koz yalniz kozu olan odada, yanik; mezarinki isaretli (hep yanik), sayiya girmez", caches.size() == int(FIRST_ROAD[place] == TOMB) and (not is_road_room or _embers().size() == int(FIRST_ROAD[place] in EMBER_ROOMS))
					and _lit() and Ember.lit_this_run() == 0 and _embers().all(func(node: Node) -> bool: return (node as Ember).always_lit), [caches.size(), _embers().size(), Ember.lit_this_run()])
			_check("  dovusu kurulu, resimli zemin; ates yok", world.fight != null and _in_room(func(node: Node) -> bool: return node is GroundPainter).size() == 1
					and _firesides().is_empty() and road.get(&"fireside") == null)
			_check("  ilk kosunun dovusu: oda acilinca yerinde duranlar tanitim sirasindaki gibi %s" % [FIRST_AT_START[FIRST_ROAD[place]]], _living_kinds() == FIRST_AT_START[FIRST_ROAD[place]], _living_kinds())
	_check("kanca: her oda icin bir kez, turuyle (dovus x3, ocak, dovus x2, boss)", entered == [[RunRoom.Kind.FIGHT, STEPPE[1]], [RunRoom.Kind.FIGHT, CAMPS[0]], [RunRoom.Kind.FIGHT, CAMPS[3]], [RunRoom.Kind.HEARTH, HEARTH],
			[RunRoom.Kind.FIGHT, BARROWS[0]], [RunRoom.Kind.FIGHT, BARROWS[3]], [RunRoom.Kind.BOSS, BOSS]], entered)
	var curtains := _in_room(func(node: Node) -> bool: return node is CrackedWall)
	_check("boss alani: yazisi var, dovus yok, resimli zemin; iki perde 16x80, tek sicrama nesnesi, kozu hep yanik (isaretli, sayiya girmez)", _captions() == ["BOSS"] and world.fight == null and get_tree().get_nodes_in_group(Kormos.GROUP).is_empty()
			and _in_room(func(node: Node) -> bool: return node is GroundPainter).size() == 1 and curtains.size() == 2 and curtains.all(func(node: Node) -> bool: return (node as CrackedWall).size == BOSS_CURTAIN)
			and _in_room(func(node: Node) -> bool: return node is LeapStone).size() == 1 and _embers().size() == 1 and _lit() and (_embers()[0] as Ember).always_lit and Ember.lit_this_run() == 0, [_captions(), curtains.size(), _embers().size(), Ember.lit_this_run()])
	_check("  perdeler ve sicrama nesnesi adlariyla bulunur: P1 solda, P2 sagda, T1 x 400'de; T2 yok (boss'un kodu bunlari arar)", _named("P1") is CrackedWall and _named("P2") is CrackedWall and _named("P1").position.x < _named("P2").position.x
			and _named("T1") is LeapStone and is_equal_approx(_named("T1").position.x, 400.0) and _named("T2") == null, curtains.map(func(node: Node) -> StringName: return node.name))
	_check("  oyuncu ust sahanlikta baslar: arenaya yukaridan iner", absf(player.global_position.y - 128.0) < 2.0 and player.is_on_floor(), player.global_position)
	var caption := _in_room(func(node: Node) -> bool: return node is RoomCaption)[0] as RoomCaption
	_check("  yazi ekranin ortasinda, zeminin ustunde", is_equal_approx(caption.position.x + caption.size.x / 2.0, 240.0) and caption.position.y > 40.0 and caption.position.y + caption.size.y < 200.0, caption.position)
	_check("  zincirin sonu", world.current_index == world.last_room() and chain.title_of(chain.current()) == "Bozkırın sonu", chain.title_of(chain.current()))


## Ara ocak: ateşin başı odada, sönük; kılıçla yakılır, sonra örs ve taşlar uyanır
func _check_road_fire(road: Node) -> void:
	var sites := _firesides()
	var site := sites[0] as Fireside if sites.size() == 1 else null
	_check("  ara ocak: atesin basi odada, yol hali, sonuk; dovus ve yer tutucu yazi yok", site != null and road.get(&"fireside") == site and site.kind == Fireside.Kind.ROAD and not site.is_lit and site.player == player
			and site.slots == world.get_node(^"Damga") and world.fight == null and _captions().is_empty(), sites.size())
	if site == null:
		return
	var fire := site.get_node(^"Fire") as FiresideFire
	var anvil := site.get_node(^"Anvil") as FiresideAnvil
	var level := _level_named(HEARTH)
	_check("    duraklar yerde, odanin icinde, girisle cikisin arasinda", site.stations().size() == 5 and site.stations().all(func(station: FiresideStation) -> bool:
			return _stands(level, station.global_position) and station.global_position.x > START + 30.0 and station.global_position.x < float(level["pxWid"]) - 60.0))
	_check("    sonukken ors uyur, isik guvenli degil", not anvil.is_awake() and not site.is_safe(site.global_position))
	var lights: Array[bool] = []
	site.lit.connect(func() -> void: lights.append(true))
	await _strike(fire)
	_check("    kilicla vurunca yanar: bir kez; ors uyanir, isigin ici guvenli", site.is_lit and lights == [true] and anvil.is_awake() and site.is_safe(site.global_position), [site.is_lit, lights])
	_check("    kayda yazilmaz: ates kosuya ait (kayitta yalniz gecilen duraklar)", Meta.flags.keys().all(func(flag: String) -> bool: return flag.begins_with(SteppeGame.STOP_PASSED)) and Meta.iron == 0, Meta.flags)


## Son odanın çıkışında bitiş ekranı; E ile ev ocağı
func _check_end_and_home() -> void:
	var seed_before := world.loader.run_seed
	var dealt_before := deals
	_check("bitisten once kayitta yalniz gecilen duraklar: 'bir kosu sona erdi' yazilmadi, son durak yazilmadi", not Meta.has_flag(SteppeGame.RUN_ENDED) and _passed_stops() == STOPS.slice(0, 4) and Meta.flags.size() == 4, Meta.flags)
	await _walk_out()
	await _until(func() -> bool: return game.end_screen.is_open(), 30)
	_check("boss odasinin cikisinda bitis ekrani acilir, oyun durur", game.end_screen.is_open() and get_tree().paused and game.end_screen._sparks == 3, game.end_screen._sparks)
	_check("  yazisi yolun bittigi yeri soyler, acik bozkiri degil; notu bos boss alanini soyler (yolun odalari geldi)", not game.end_screen.title.contains("Açık bozkır") and not game.end_screen.title.is_empty() and game.end_screen.note == "Aldaçı burada bekleyecek.", [game.end_screen.title, game.end_screen.note])
	_check("  arkada ilk oda kurulu, yeniden dizilmedi", world.current_index == world.first_room() and deals == dealt_before and world.loader.run_seed == seed_before)
	_check("  kayda 'bir kosu sona erdi' yazildi", Meta.has_flag(SteppeGame.RUN_ENDED) and FileAccess.file_exists(Meta.PATH))
	_check("  kayda gecilen dort durak yazildi (acik bozkir, yikik oba, ara ocak, kurganlar); son durak yazilmaz", _passed_stops() == STOPS.slice(0, 4), _passed_stops())
	await _until(func() -> bool: return game.end_screen.takes_keys(), 60)
	await _key(KEY_E)
	await _until(func() -> bool: return _home() != null, 120)
	_check("E ile ev ocagi acilir, oyun akar", _home() != null and not get_tree().paused and is_equal_approx(Engine.time_scale, 1.0))


## İkinci koşu: ev ocağından inilir, odalar artık karışık
func _check_second_run() -> void:
	if _home() == null:
		return
	await _frames(5)
	_home().leave()
	await _until(func() -> bool: return get_tree().current_scene is SteppeTrial, 120)
	_take(get_tree().current_scene as SteppeTrial)
	await _frames(5)
	_check("ev ocagindan inis: kosunun sahnesi, ilk oda, dolu can", world != null and world.scene_file_path == GAME and _level() == STEPPE[0] and player.health.is_full(), _level() if world else "")
	_check("  butun duraklar gecildi: ikinci kosu ogretme sirasiyla degil, dizilis tohumun dizilisi", not chain.teaching and chain.passed == STOPS.slice(0, 4) and _road() == _order(world.loader.run_seed, chain.plan) and chain.size() == ROAD_SIZE, _road())
	_check("  ikinci kosuda her zamanki dalgalar geri gelir: bozkir odalarinda deneme sahnesininki, yol odalarinda kendi verisindeki", chain.plan.rooms().all(func(room: RunRoom) -> bool:
		return _usual(room) == null or world.fights[room.level] == _usual(room)) and _living_kinds().size() == 1 and (world.fights[STEPPE[0]] as RoomFightPlan).waves[1].enemies.size() == 3, _living_kinds())
	var mixed := false
	for run_seed in 40:
		chain.deal(run_seed)
		mixed = mixed or _road() != FIRST_ROAD
	_check("  baska tohumlarla baska yollar cikar", mixed)
	# Üç közlü oda birden gelen bir koşu: dördü de yanık (Oba 2 ve Kurgan 2 sayılır, mezar ve boss alanı işaretli); yeni koşuda sayım baştan
	var crowded := -1
	for run_seed in 400:
		chain.deal(run_seed)
		if _road().filter(func(level: String) -> bool: return level in EMBER_ROOMS).size() == 3:
			crowded = run_seed
			break
	var lit: Array[bool] = []
	for level: String in EMBER_ROOMS + [BOSS, EMBER_ROOMS[0]]:
		world.load_room(chain.level_named(level))
		await _frames(6)
		lit.append(_embers().size() == 1 and _lit())
	_check("  uc kozlu odasi olan kosuda dort koz de yanik: sayiya giren iki (Oba 2, Kurgan 2), mezarinki ve boss alaninki isaretli; donulen odanin kozu biraktigi gibi", crowded >= 0
			and lit == [true, true, true, true, true] and Ember.lit_this_run() == 2, [crowded, lit, Ember.lit_this_run()])
	chain.deal(crowded)
	_check("  yeni kosuda (ayni sahnede) sayim bastan", Ember.lit_this_run() == 0, Ember.lit_this_run())
	world.load_room(chain.level_named(EMBER_ROOMS[1]))
	await _frames(6)
	_check("    ilk karsilasilan koz yine yanik, sayi 1", Ember.lit_this_run() == 1 and _embers().size() == 1 and _lit(), Ember.lit_this_run())
	chain.deal(world.loader.run_seed)
	world.load_room(world.first_room())
	await _frames(6)


## Ara ocakta ölen ev ocağında uyanır
func _check_death() -> void:
	world.load_room(chain.level_named(HEARTH))
	await _frames(8)
	_check("ara ocak: ates her giriste yeniden sonuk, dovus yok", _level() == HEARTH and _firesides().size() == 1 and not (_firesides()[0] as Fireside).is_lit and world.fight == null and chain.current().kind == RunRoom.Kind.HEARTH)
	player.take_damage(99, player.global_position.x + 20.0)
	_check("  olur", player.state == Player.State.DEAD)
	var ticks := 0
	while _home() == null and ticks < 400:
		ticks += 1
		await _frames(1)
	_check("olunce ev ocagi acilir", _home() != null, ticks)
	_check("  olum hareketi kesilmez", ticks >= int(DEATH_TIME * 60.0) - 2 and ticks < 300 and not get_tree().paused, "%.2f sn" % (ticks / 60.0))
	await _frames(10)
	_check("  ates basinda, dolu canla, ayakta", _home() != null and _home().player.health.is_full() and _home().player.state == Player.State.MOVE and _home().fireside.is_lit)


## Tempo değişince oda baştan kurulur: zincirdeki yer aynı. Zincirde olmayan oda kancayı tetiklemez, çıkışı başa götürür
func _check_retry_and_stray() -> void:
	world.load_room(chain.level_named(BOSS))
	await _frames(4)
	entered.clear()
	var before := _room()
	await _key(KEY_T)
	await _frames(4)
	_check("tempo degisince ayni oda bastan: yeri ayni, yazi tek, kanca yeniden, bitis ekrani acilmaz", _room() != before and _level() == BOSS and _captions() == ["BOSS"] and entered == [[RunRoom.Kind.BOSS, BOSS]]
			and not game.end_screen.is_open(), [_captions(), entered])
	world.load_room(chain.level_named(HEARTH))
	await _frames(4)
	before = _room()
	await _key(KEY_T)
	await _frames(4)
	_check("  ara ocakta da: ates tek, yeniden sonuk", _room() != before and _firesides().size() == 1 and not (_firesides()[0] as Fireside).is_lit, _firesides().size())
	var stray := world.loader.levels[chain.level_named(BOSS)].duplicate(true)
	stray["identifier"] = "Stray"
	world.loader.levels.append(stray)
	entered.clear()
	world.load_room(world.loader.level_count() - 1)
	await _frames(4)
	_check("zincirde olmayan oda: kanca calismaz, yazi ve ates yok, sirasi yok", entered.is_empty() and _captions().is_empty() and _firesides().is_empty() and chain.current() == null and chain.place_of(world.current_index) == -1)
	_check("  cikisi zincirin basina goturur", world.next_room() == world.first_room())
	world.loader.levels.pop_back()
	world.load_room(world.first_room())
	await _frames(4)
	var again := chain.order.duplicate()
	chain.deal(12345)
	var one := chain.order.duplicate()
	chain.deal(12345)
	_check("ayni tohumla iki kez dizmek ayni yolu verir", chain.order == one and one.size() == again.size())


## Yolu zincir belirler, dosyadaki sıra değil: denetimin kendi planıyla (1. bozkır odası, boss, ara ocak, 2. bozkır odası)
func _check_other_order() -> void:
	var real := chain.plan
	var road: Array[String] = [STEPPE[0], BOSS, HEARTH, STEPPE[1]]
	var stop := RunStop.new()
	stop.id = &"test"
	for place in road.size():
		var room := RunRoom.new()
		room.level = road[place]
		room.slot = place + 1
		room.kind = RunRoom.Kind.HEARTH if road[place] == HEARTH else RunRoom.Kind.FIGHT
		stop.rooms.append(room)
	var plan := RunPlan.new()
	plan.stops = [stop]
	chain.plan = plan
	world.new_seed()
	world.load_room(world.first_room())
	await _frames(8)
	_check("baska plan: dort oda, son oda 2. bozkir odasi", chain.size() == 4 and _level() == STEPPE[0] and world.loader.level_id(world.last_room()) == STEPPE[1], world.loader.level_id(world.last_room()))
	for place in range(1, road.size()):
		await _walk_out()
		_check("  cikistan %s: dosyadaki sira degil zincirin sirasi, bitis ekrani acilmaz" % road[place], _level() == road[place] and not game.end_screen.is_open(), _level())
	await _walk_out()
	await _until(func() -> bool: return game.end_screen.is_open(), 30)
	_check("  zincirin son odasinin cikisinda bitis ekrani (dosyanin son odasi degil)", game.end_screen.is_open() and get_tree().paused)
	chain.plan = real


## Kenardan yürüyerek giren her düşman, çizgi geçildiği an ekranın dışında doğar. Oyuncu çizgiye soldan gelmiş gibi konur
## (kamera oturmuş); dalganın önündekiler ve odadaki düşmanlar kaldırılır: yalnız o dalganın gelişine bakılır
func _check_walk_ins() -> void:
	var shown: Array = []
	var absent: Array = []
	var count := 0
	var waves := 0
	var kept: Dictionary = world.fights.duplicate()
	var late := {"missing": [], "walked": [], "misplaced": [], "places": []}
	for room: RunRoom in chain.plan.rooms():
		var level := _level_named(room.level)
		for fight: RoomFightPlan in [room.first_fight, _usual(room)]:
			if fight == null:
				continue
			for index in fight.waves.size():
				var wave := fight.waves[index]
				if wave.on_foot.is_empty():
					continue
				waves += 1
				count += wave.on_foot.size()
				world.fights[room.level] = fight
				world.load_room(chain.level_named(room.level))
				await _frames(8)
				var came: Array = []
				var got: Array = []
				world.fight.joined.connect(func(enemy: Enemy) -> void:
					var view := enemy.get_canvas_transform().affine_inverse() * enemy.get_viewport_rect()
					came.append([enemy.position, (enemy.position.x - view.end.x) if wave.foot_side > 0.0 else (view.position.x - enemy.position.x), RoomFight.is_on_screen(enemy)]))
				world.fight.wave_came.connect(func(which: int) -> void:
					if which == index:
						got.append_array(came.slice(-wave.on_foot.size())))      # yürüyenler dalga çağrıldığı an sahaya girer; gökten inenler sonra
				for enemy: Enemy in world.fight.living():
					enemy.queue_free()
				var never := FightWave.new()         # hiç gelmeyen dalga: dövüş bitmiş sayılmasın, kamera otururken kimse gelmesin
				never.past_x = 1000000.0
				world.fight._waiting.assign([never])
				var x := wave.zone.position.x + 8.0 if wave.zone.has_area() else wave.past_x + 4.0
				if wave.zone.has_area():
					while x < wave.zone.end.x and not _stands(level, Vector2(x, wave.floor_y)):
						x += GRID
				player.place_at(Vector2(x, wave.floor_y if wave.zone.has_area() else _foot_at(level, x, wave.floor_y)))
				await _frames(45)                    # kamera yerine otursun: dalga ancak sonra beklemeye alınır
				came.clear()
				world.fight._waiting.assign([wave])
				await _until(func() -> bool: return not got.is_empty(), 60)
				var label := "%s %s %d. dalga" % [room.level, "tanitim" if fight == room.first_fight else "her zamanki", index + 1]
				if got.size() != wave.on_foot.size():
					absent.append(label)
				for one: Array in got:
					if one[2] or one[1] < 12.0:
						shown.append([label, one[0], "oyuncu %.0f" % player.global_position.x, "disarida %.0f" % one[1]])
				await _check_late_wave(room, level, wave, label, late)
	for level_name: String in kept:
		world.fights[level_name] = kept[level_name]
	world.load_room(world.first_room())
	await _frames(8)
	_check("yuruyerek giren her dusman (%d dalga, %d dusman; butun odalar, tanitim ve her zamanki dovus) cizgi gecildigi an gelir" % [waves, count], waves >= 15 and absent.is_empty(), absent)
	_check("  hepsi ekranin disinda dogar: gorunen kenardan en az 12 birim otede", shown.is_empty(), shown)
	_check("gec cagrilan dalga (oyuncu girisin dibinde, odanin o kenari ekranda): %d dalganin hicbiri atlanmaz, butun dusmanlari gelir" % waves, (late["missing"] as Array).is_empty(), late["missing"])
	_check("  yuruyerek giren hicbir dusman ekranin icinde dogmaz: kenar ekrandayken hepsi gokten iner (inis isareti verilir, kenardan giren olmaz)", (late["walked"] as Array).is_empty(), late["walked"])
	_check("  indikleri yer odanin icinde, zeminde ve oyuncunun ustunde degil", (late["misplaced"] as Array).is_empty(), late["misplaced"])
	print("GEC DALGA  " + "\nGEC DALGA  ".join(late["places"] as Array))
	var tower := load("res://data/run/fights/camp3_tower.tres") as RoomFightPlan
	_check("  Oba 3'te yuruyerek giren yok: ikinci domuz son zeminin sag ucunda bastan durur (oda dar, kenar ekranin icinde kaliyordu)", tower.waves.all(func(wave: FightWave) -> bool: return wave.on_foot.is_empty())
			and tower.waves[1].spots == PackedVector2Array([Vector2(856, 400)]) and _kinds(tower.waves[1].enemies) == ["boar"])


## Geç çağrılan dalga: oyuncu dalganın gireceği kenarın dibindeyken (kenar ekranda) dalganın yürüyenleri çağrılır.
## Kenardan giren olmamalı; hepsi gökten inmeli, odanın içinde zemine, oyuncunun üstüne değil
func _check_late_wave(room: RunRoom, level: Dictionary, wave: FightWave, label: String, late: Dictionary) -> void:
	world.load_room(chain.level_named(room.level))
	await _frames(8)
	for enemy: Enemy in world.fight.living():
		enemy.queue_free()
	var never := FightWave.new()
	never.past_x = 1000000.0
	world.fight._waiting.assign([never])
	var width := float(level["pxWid"])
	var door := width - 24.0 if wave.foot_side > 0.0 else 24.0
	var floor_y := _foot_at(level, door, wave.floor_y)  # yürüyenlerin kenarda bastığı zemin: dalganın katına en yakın, yoksa aşağı ilk basılır yer
	while not _stands(level, Vector2(door, floor_y)) and floor_y < float(level["pxHei"]):
		floor_y += GRID
	var x := width - 110.0 if wave.foot_side > 0.0 else 110.0
	while not _stands(level, Vector2(x, floor_y)) and absf(x - door) < 260.0:
		x -= wave.foot_side * GRID
	player.place_at(Vector2(x, floor_y))
	await _frames(45)
	var walkers: Array = []
	var falls: Array = []
	var landed: Array[Enemy] = []
	var spots: Array[Vector2] = []
	world.fight.child_entered_tree.connect(func(node: Node) -> void:
		if node is EdgeEntrance:
			walkers.append(node))
	world.fight.set_off.connect(func(enemy: Enemy, _time: float) -> void: falls.append(enemy))
	world.fight.joined.connect(func(enemy: Enemy) -> void:
		landed.append(enemy)
		spots.append(enemy.position))
	var only := wave.duplicate() as FightWave          # yalnız yürüyenleri, hemen: çizgi, alan, bekleme koşulu yok
	var none: Array[PackedScene] = []
	only.enemies = none
	only.past_x = 0.0
	only.zone = Rect2()
	only.most_left = -1
	only.standing = false
	world.fight._waiting.assign([only, never])
	await _until(func() -> bool: return landed.size() >= wave.on_foot.size(), 300)
	if landed.size() != wave.on_foot.size():
		(late["missing"] as Array).append([label, landed.size()])
	if not walkers.is_empty() or falls.size() != wave.on_foot.size():
		(late["walked"] as Array).append([label, "kenardan %d" % walkers.size(), "gokten %d" % falls.size()])
	var places: Array = []
	for i in landed.size():
		places.append("%s (%.0f, %.0f)" % [KINDS[landed[i].scene_file_path], spots[i].x, spots[i].y])
		if spots[i].x < 24.0 or spots[i].x > width - 24.0 or not _stands(level, spots[i]) or absf(spots[i].x - player.global_position.x) < 40.0:
			(late["misplaced"] as Array).append([label, spots[i], "oyuncu %.0f" % player.global_position.x])
	(late["places"] as Array).append("%s: oyuncu (%.0f, %.0f); %s" % [label, player.global_position.x, player.global_position.y, ", ".join(places)])


## Odanın dövüşünde o türden kaç düşman var (kormos, boar, archer)
func _mix(level: String) -> Array:
	var tally := _tally(world.fights[level])
	return [tally["kormos"], tally["boar"], tally["archer"]]


## Tanıtım durak durak sürer: ölüm tanıtımı bitirmez. Eski kayıt (durak bayrağı yok) çökmez; kayıt düzeni aynı kalır.
## Tür süzgeci: bir tür, tanıtım durağı geçilene dek önceki duraklarda çıkmaz; yerine düz Körmös gelir, dar tünektekiler atlanır
func _check_stop_flags() -> void:
	_close()
	var keys_before: Array = (JSON.parse_string(FileAccess.get_file_as_string(Meta.PATH)) as Dictionary).keys()
	Meta.flags = {SteppeGame.RUN_ENDED: true, SteppeGame.STOP_PASSED + "eski_durak": true, "baska_bayrak": 3}      # eski kayıt: koşu bitmiş, durak bayrağı yok; tanımadığı bayraklar da var
	Meta.save_data()
	var before := errors.total
	await _open(GAME)
	_check("eski kayit (durak bayragi yok, 'bir kosu sona erdi' var, taninmayan bayraklar): oyun acilir, hata satiri yok", world != null and chain != null and player != null and errors.total == before, errors.first)
	_check("  butun duraklar bir kez daha tanitimla gelir: ogretme sirasi, tanitim dovusleri", chain.teaching and chain.passed.is_empty() and _road() == FIRST_ROAD
			and chain.order.all(func(room: RunRoom) -> bool: return room.first_fight == null or world.fights[room.level] == room.first_fight) and _living_kinds() == FIRST_AT_START[FIRST_ROAD[0]], [_road(), chain.passed])
	await _walk_out()
	_check("duragin icinde oda degisince 'gecildi' yazilmaz (acik bozkirin 2. odasi)", _level() == FIRST_ROAD[1] and _passed_stops().is_empty(), _passed_stops())
	await _walk_out()
	_check("obaya girilince acik bozkir gecilmis olur: kayda yalniz o yazilir", _level() == FIRST_ROAD[2] and _passed_stops() == STOPS.slice(0, 1), _passed_stops())
	world.load_room(world.current_index)
	await _frames(8)
	world.load_room(chain.level_named(FIRST_ROAD[5]))            # atlanan oda yürünmüş sayılmaz
	await _frames(8)
	world.load_room(chain.level_named(FIRST_ROAD[2]))
	await _frames(8)
	_check("  oda bastan kurulunca ya da oda atlaninca baska durak yazilmaz", _passed_stops() == STOPS.slice(0, 1), _passed_stops())
	player.take_damage(99, player.global_position.x + 20.0)
	await _until(func() -> bool: return _home() != null, 400)
	await _frames(10)
	if _home() == null:
		_check("obada olunce ev ocagi acilir", false)
		return
	_home().leave()
	await _until(func() -> bool: return get_tree().current_scene is SteppeTrial, 120)
	_take(get_tree().current_scene as SteppeTrial)
	await _frames(5)
	var mixed := _order(world.loader.run_seed, chain.plan)
	_check("obada olunce tanitim bitmez: yeni kosuda acik bozkir her zamanki haliyle (tohumun odalari, her zamanki dalgalar)", chain.teaching and chain.passed == STOPS.slice(0, 1) and _road().slice(0, 2) == mixed.slice(0, 2)
			and STEPPE.all(func(level: String) -> bool: return world.fights[level].waves[0].spots == (load(STEPPE_FIGHTS[STEPPE.find(level)]) as RoomFightPlan).waves[0].spots.slice(0, 1) or level != STEPPE[0]), [_road(), chain.passed])
	_check("  ama oba ve kurgan gecilmedi: acik bozkirda domuz da Okcu da yok, yerlerine duz Kormos (Kormos, domuz, Okcu)", STEPPE.map(_mix) == [[5, 0, 0], [4, 0, 0], [6, 0, 0]], STEPPE.map(_mix))
	var two := world.fights[STEPPE[1]] as RoomFightPlan
	var climb := world.fights[STEPPE[2]] as RoomFightPlan
	_check("  Bozkir 1: domuzun yerine Kormos, yine sagdan yuruyerek, ayni cizgide", _kinds(world.fights[STEPPE[0]].waves[2].on_foot) == ["kormos"] and world.fights[STEPPE[0]].waves[2].past_x == 672.0 and world.fights[STEPPE[0]].waves.size() == 3)
	_check("  Bozkir 2: dar tunekteki Okcu atlanir, ust yolun sonundaki Okcu'nun yerinde Kormos durur", two.waves[0].spots == PackedVector2Array([Vector2(272, 240), Vector2(368, 240), Vector2(880, 176)]) and _kinds(two.waves[0].enemies) == ["kormos", "kormos", "kormos"], two.waves[0].spots)
	_check("  Bozkir 3: uc Okcu da dar tunekte; ikisi atlanir, orta tunektekinin yerine Kormos tirmanisin ortasindaki genis zeminde durur; tirmanirken inen Okcu'nun dalgasi gelmez", climb.waves.size() == 2
			and climb.waves[0].spots == PackedVector2Array([Vector2(568, 384), Vector2(400, 384), Vector2(664, 144)]) and _kinds(climb.waves[0].enemies) == ["kormos", "kormos", "kormos"]
			and _kinds(climb.waves[1].enemies) == ["kormos", "kormos", "kormos"] and climb.waves[1].zone.has_area() and _stands(_level_named(STEPPE[2]), Vector2(400, 384)), [climb.waves.size(), climb.waves[0].spots])
	_check("  asil dosyalar degismedi: Bozkir 2'nin dosyasinda iki, Bozkir 3'unkunde uc Okcu, Bozkir 1'inkinde domuz duruyor", STEPPE_FIGHTS.map(func(path: String) -> Array:
			var tally := _tally(load(path) as RoomFightPlan)
			return [tally["boar"], tally["archer"]]) == [[1, 0], [0, 2], [0, 3]])
	for level: String in [STEPPE[1], STEPPE[2]]:
		world.load_room(chain.level_named(level))
		await _frames(8)
		_check("  %s oyunda: odada Okcu yok, yalniz Kormos (%d)" % [level, world.fight.living().size()], _living_kinds() == ["kormos", "kormos", "kormos"]
				and _in_room(func(node: Node) -> bool: return node is KormosArcher or node is Boar).is_empty(), _living_kinds())
	world.load_room(world.first_room())
	await _frames(8)
	_check("  oba ve kurganlar yine tanitimla: Oba 1, Oba 4, ara ocak, Kurgan 1, Kurgan 4; tanitim dovusleriyle", _road().slice(2) == FIRST_ROAD.slice(2)
			and [CAMPS[0], CAMPS[3], BARROWS[0], BARROWS[3]].all(func(level: String) -> bool: return _first_of(level) != null and world.fights[level] == _first_of(level)), _road())
	for place in 4:
		await _walk_out()
	_check("ara ocaga varilinca yikik oba da gecilmis olur", _level() == HEARTH and _passed_stops() == STOPS.slice(0, 2), _passed_stops())
	game.start_run()
	await _frames(40)
	mixed = _order(world.loader.run_seed, chain.plan)
	_check("  sonraki kosuda oba da her zamanki haliyle; kurganlar hala tanitimla", chain.teaching and chain.passed == STOPS.slice(0, 2) and _road().slice(0, 5) == mixed.slice(0, 5) and _road().slice(5) == FIRST_ROAD.slice(5)
			and CAMPS.all(func(level: String) -> bool: return world.fights[level].waves.size() == _usual(chain.plan.rooms().filter(func(room: RunRoom) -> bool: return room.level == level)[0]).waves.size())
			and [BARROWS[0], BARROWS[3]].all(func(level: String) -> bool: return world.fights[level] == _first_of(level)), [_road(), chain.passed])
	_check("  oba gecildi, kurgan gecilmedi: acik bozkira domuz geri gelir (Bozkir 1 asil dosyasi), Okcu hala yok", world.fights[STEPPE[0]] == load(STEPPE_FIGHTS[0]) and STEPPE.map(_mix) == [[4, 1, 0], [4, 0, 0], [6, 0, 0]], STEPPE.map(_mix))
	_check("  obada da Okcu yok: Oba 2 ve Oba 3'te Okcu'nun yerinde Kormos durur, Oba 4'un dar tunegindeki atlanir; domuzlar yerinde", CAMPS.map(_mix) == [[2, 2, 0], [6, 1, 0], [4, 2, 0], [5, 1, 0]]
			and world.fights[CAMPS[0]] == load("res://data/run/fights/camp1_pen.tres") and world.fights[CAMPS[1]].waves[0].spots == PackedVector2Array([Vector2(416, 240), Vector2(640, 240), Vector2(720, 176)])
			and world.fights[CAMPS[2]].waves[0].spots.size() == 5 and world.fights[CAMPS[3]].waves[0].spots == PackedVector2Array([Vector2(400, 240)]), CAMPS.map(_mix))
	Meta.set_flag(SteppeGame.STOP_PASSED + STOPS[3])          # kurganlar da geçildi: her şey asıl hâliyle
	game.start_run()
	await _frames(40)
	_check("  kurganlar da gecilince butun odalar asil dovusleriyle gelir: Okcu acik bozkirda ve obada yerinde", not chain.teaching and (STEPPE + CAMPS + BARROWS).all(func(level: String) -> bool:
			return world.fights[level] == _usual(chain.plan.rooms().filter(func(room: RunRoom) -> bool: return room.level == level)[0])) and STEPPE.map(_mix) == [[4, 1, 0], [3, 0, 2], [5, 0, 3]], STEPPE.map(_mix))
	var saved := JSON.parse_string(FileAccess.get_file_as_string(Meta.PATH)) as Dictionary
	_check("kayit duzeni ayni: dosyanin alanlari degismedi, bayraklar 'flags' sozlugunde; eski bayraklar yerinde", saved.keys() == keys_before and (saved["flags"] as Dictionary).has(SteppeGame.STOP_PASSED + STOPS[1])
			and (saved["flags"] as Dictionary).has("baska_bayrak") and (saved["flags"] as Dictionary).has(SteppeGame.STOP_PASSED + "eski_durak"), saved.keys())
	Meta.flags.erase("baska_bayrak")
	Meta.save_data()


## Geliştiricinin oda atlayıcısı (yalnız steppe_chain.tscn)
## Kenardan yürüyerek giren Körmös (Oba 1'in ikinci dalgası) ve ateş izi yanarken odanın yeniden kurulması
func _check_walk_in_and_fire() -> void:
	world.load_room(chain.level_named(CAMPS[0]))
	await _frames(8)
	# Ateş izi yanarken oda yeniden kurulur: izin yanığı odanın düğümündedir, iz dünyada; kabuk her oda değişiminde ateşi söndürür
	var before := errors.total
	var burned: Array[bool] = []
	var left: Array[int] = []
	for rebuild: Callable in [func() -> void: world.load_room(world.current_index), func() -> void: world.retry(), func() -> void: world.load_room(world.next_room())]:
		Input.action_press(&"move_right")
		await _frames(6)
		Input.action_press(&"dash")
		await _frames(3)
		Input.action_release(&"dash")
		await _frames(30)
		Input.action_release(&"move_right")
		burned.append(not world.find_children("*", "LivingTrail", true, false).is_empty() and not world.find_children("*", "GroundMark", true, false).is_empty())
		rebuild.call()
		await _frames(40)
		left.append(world.find_children("*", "LivingTrail", true, false).size() + world.find_children("*", "GroundMark", true, false).size())
	_check("ates izi yanarken oda yeniden kurulur (ayni oda, bastan, sonraki oda): hata satiri yok, eski odanin atesi kalmaz", burned == [true, true, true] and left == [0, 0, 0] and errors.total == before, [burned, left, errors.first])
	# Yürüyerek giriş
	world.load_room(chain.level_named(CAMPS[0]))
	await _frames(8)
	var fallen := [0]
	var came: Array = []
	world.fight.landed.connect(func(_enemy: Enemy) -> void: fallen[0] += 1)
	world.fight.joined.connect(func(enemy: Enemy) -> void: came.append([enemy, RoomFight.is_on_screen(enemy), enemy.position]))
	for enemy: Enemy in world.fight.living():    # dalga, baştakilerden en çok biri kalınca gelir
		enemy.queue_free()
	player.place_at(Vector2(916.0, 240.0))       # barikatla tümseğin arası: çizgi 960'ta, tümseğin üstünde
	await _frames(45)                            # kamera yerine otursun
	_check("yuruyerek giris (Oba 1): cizgiden once kimse gelmez", came.is_empty(), came.size())
	player.place_at(Vector2(966.0, 208.0))
	await _until(func() -> bool: return not came.is_empty(), 60)
	var walker := came[0][0] as Kormos if not came.is_empty() else null
	_check("  cizgi gecilince bir Kormos gelir: gokten degil, ekranin sag kenarinin disindan, yerde", came.size() == 1 and walker != null and not came[0][1] and fallen[0] == 0
			and (came[0][2] as Vector2).x > player.global_position.x + 180.0 and absf((came[0][2] as Vector2).y - 240.0) < 2.0, came.map(func(one: Array) -> Array: return [one[1], one[2]]))
	var near := func() -> bool: return not is_instance_valid(walker) or absf(walker.global_position.x - player.global_position.x) < 90.0
	_check("  oyuncuyu bilir, yanina yurur (7 sn icinde)", walker != null and await _until(near, 420) and is_instance_valid(walker) and fallen[0] == 0, walker.global_position if is_instance_valid(walker) else Vector2.ZERO)
	world.load_room(world.first_room())
	await _frames(8)


func _check_jump() -> void:
	var jump := world.get_node_or_null(^"HUDLayer/RoomJump") as RoomJump
	var road := _road()
	_check("gelistirici sahnesi: oyunun aynisi, ustune oda atlayici", jump != null and game != null and chain != null and chain.size() == ROAD_SIZE and _level() == road[0])
	if jump == null:
		return
	_check("  yazi: kacinci oda, durak, oda adi, tuslar", jump.text == "Oda 1/8  Açık bozkır  ·  Steppe1_Fight  [PgUp / PgDn]", jump.text)
	player.add_sparks(2)
	for place in range(1, road.size()):
		await _key(KEY_PAGEDOWN)
		await _frames(3)
		_check("  PgDn: %s" % road[place], _level() == road[place] and jump.text.begins_with("Oda %d/8" % (place + 1)) and jump.text.contains(road[place]), jump.text)
	_check("  boss yazisi atlayinca da gelir; kosu surer (kivilcim durur)", _captions() == ["BOSS"] and player.spark_count() == 2 and jump.text.contains("Bozkırın sonu"), jump.text)
	await _key(KEY_PAGEDOWN)
	await _frames(3)
	_check("  son odada PgDn basa sarmaz, bitis ekrani acilmaz", _level() == BOSS and not game.end_screen.is_open() and not get_tree().paused)
	await _key(KEY_PAGEUP)
	await _frames(3)
	_check("  PgUp: bir onceki oda", _level() == road[6] and jump.text.contains("Kurganlar"), jump.text)
	for back in 2:
		await _key(KEY_PAGEUP)
		await _frames(3)
	_check("  ara ocaga atlayinca ates de gelir", _level() == HEARTH and _firesides().size() == 1 and jump.text.contains("Ara ocak"), jump.text)
	await _key(KEY_HOME)
	await _frames(3)
	var at_home := _level()
	await _key(KEY_PAGEUP)
	await _frames(3)
	_check("  Home ilk oda; orada PgUp bir sey yapmaz", at_home == road[0] and _level() == road[0] and not game.end_screen.is_open())
	await _key(KEY_END)
	await _frames(3)
	var before := _room()
	await _key(KEY_PAGEDOWN)
	await _frames(3)
	_check("  End son oda; orada PgDn odayi yeniden kurmaz", _level() == BOSS and _room() == before)
	await _key(KEY_HOME)
	await _frames(3)
	_check("  son odadan Home: ilk oda, kosu bitmis sayilmaz", _level() == road[0] and not game.end_screen.is_open() and not get_tree().paused)
	_check("  adiyla acma: zincire girmemis oda da acilir, olmayan acilmaz", jump.open_named("Barrow2_Roof") and _level() == "Barrow2_Roof" and jump.open_named(HEARTH) and _level() == HEARTH and not jump.open_named("Yok") and _level() == HEARTH)
	await _frames(3)
	entered.clear()
	await _walk_out()
	_check("  atlanan odadan cikis zincirin sirasiyla surer", _level() == road[5] and entered == [[RunRoom.Kind.FIGHT, road[5]]], [_level(), entered])


## Zincirsiz deneme sahnesi: eskisi gibi üç oda, sondan başa
func _check_plain_trial() -> void:
	await _open(TRIAL)
	_check("deneme sahnesi zincirsiz: uc oda, ek dosya yuklenmez", chain == null and world.loader.level_count() == 3 and game == null, world.loader.level_count())
	_check("  ilk oda 0, son oda 2, sondan sonra ilk", world.current_index == 0 and world.first_room() == 0 and world.last_room() == 2 and world.next_room() == 1)
	world.load_room(2)
	await _frames(3)
	_check("  son odanin cikisi basa doner", world.next_room() == 0)
	_check("  oda atlayici, oda yazisi, ates ve dongu kancasi yok", _jumps().is_empty() and _captions().is_empty() and _firesides().is_empty() and world.get_children().filter(func(node: Node) -> bool: return node is RunLoop or node.name == &"RoadFireside").is_empty())
	_close()
