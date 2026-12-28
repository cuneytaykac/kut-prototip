class_name RunChain
extends Node
## Koşunun oda zinciri: plandaki duraklardan tohumla oda seçer, sıraya dizer; deneme sahnesi (SteppeTrial) sıradaki odayı buna sorar.
## Aynı tohum aynı dizilişi verir. Oda eklemek veri işidir: LDtk'de oda, bir RunRoom, durağın listesine satır.
## Odaya özel işler (ocak, boss) tek kancaya bağlanır: room_entered. Kayda (Meta) hiçbir şey yazmaz.
## Tanıtım durak durak sürer: oyuncunun daha önce geçmediği durak öğretme odaları ve tanıtım dövüşleriyle gelir (teaches).
## Hangi durağın geçildiğini kabuk kayıttan okuyup söyler (passed); yeni geçileni zincir haber verir (stop_passed).
## Bir tür, kendi tanıtım durağı geçilene dek daha önceki duraklarda çıkmaz: dalgalar aynı kalır, o türün yerine düz düşman gelir (hidden_kinds).

signal room_entered(kind: RunRoom.Kind, room: RunRoom)   ## Zincirin bir odası kuruldu, oyuncu yerinde
signal dealt                                             ## Yeni diziliş
signal stop_passed(stop: RunStop)                        ## Oyuncu durağın son odasından sonraki durağa geçti

@export var plan: RunPlan

const FAKE_EMBER := "koz"                    ## Köz RESMİ (Scenery.Picture): can vermez, gerçek közle (Ember) karışır; zincirin odalarında görünmez

var order: Array[RunRoom] = []               ## Bu koşunun odaları, sırayla
var teaching: bool = false                   ## Tanıtım açık: geçilmemiş duraklar öğretme sırasıyla gelir. Kabuk söyler (kaydı o okur)
var passed: Array[StringName] = []           ## Oyuncunun daha önce geçtiği duraklar (RunStop.id): her zamanki hâlleriyle gelirler. Kabuk söyler
var trial: SteppeTrial
var _levels: Dictionary[String, int] = {}    ## LDtk oda adı → yükleyicideki sırası
var _usual: Dictionary[String, RoomFightPlan] = {}   ## Odanın her zamanki dövüşü: durağı geçilince geri konur
var _place: int = -1                         ## Açık odanın zincirdeki yeri: durağın geçildiği buradan anlaşılır


## Deneme sahnesi oda dosyasını okuduktan sonra çağırır: ek odaları, dövüşlerini ve görünüşlerini ona tanıtır
func setup(owner_trial: SteppeTrial) -> void:
	trial = owner_trial
	for path: String in plan.level_files:
		_add_levels(path)
	_levels.clear()
	for index in trial.loader.level_count():
		_levels[trial.loader.level_id(index)] = index
	for room: RunRoom in plan.rooms():
		if not _levels.has(room.level):
			push_error("Zincir: '%s' adlı oda hiçbir oda dosyasında yok" % room.level)
		if room.fight:
			trial.fights[room.level] = room.fight
		if trial.fights.has(room.level):
			_usual[room.level] = trial.fights[room.level]
		if room.look:
			trial.loader.room_looks[room.level] = room.look
	trial.room_changed.connect(_on_room_changed)


## Yeni koşu: odalar yeniden seçilir ve dizilir; tanıtımı süren durağın odaları tanıtım dövüşleriyle gelir,
## sonraki durakların daha tanıtmadığı türler dalgalardan çıkar
func deal(run_seed: int) -> void:
	for stop: RunStop in plan.stops:
		var hidden := hidden_kinds(stop)
		for room: RunRoom in stop.rooms:
			var fight: RoomFightPlan = room.first_fight if room.first_fight and teaches(stop) else _usual.get(room.level)
			if fight:
				trial.fights[room.level] = fight if hidden.is_empty() else _without(fight, hidden, room)
	order.assign(plan.deal(run_seed, teaching, passed).filter(func(room: RunRoom) -> bool: return _levels.has(room.level)))
	_place = -1
	Ember.start_run()                            # közler koşu başına sayılır; aynı sahnede yeni koşu da baştan sayar
	dealt.emit()


## Bu durak tanıtımla mı gelir: tanıtım açık ve oyuncu durağı daha önce geçmemiş
func teaches(stop: RunStop) -> bool:
	return teaching and stop != null and not passed.has(stop.id)


## Bu durakta daha çıkmayan türler: sonraki, tanıtımı süren durakların tanıttıkları (RunStop.introduces)
func hidden_kinds(stop: RunStop) -> Array[PackedScene]:
	var kinds: Array[PackedScene] = []
	for later in range(plan.stops.find(stop) + 1, plan.stops.size()):
		if teaches(plan.stops[later]):
			kinds.append_array(plan.stops[later].introduces)
	return kinds


## Dövüşün o türlerden arınmış kopyası: yerlerine düz düşman konur (RunPlan.stand_in), aynı yerde ve aynı gelişle;
## dar tünektekiler atlanır (RunRoom.perches) ya da yakındaki geniş zemine alınır (RunRoom.perch_moves). Boş kalan dalga gelmez. Hiçbir dalga değişmediyse dövüşün kendisi döner; asıl dosya değişmez
func _without(fight: RoomFightPlan, kinds: Array[PackedScene], room: RunRoom) -> RoomFightPlan:
	var waves: Array[FightWave] = []
	var is_changed := false
	for wave: FightWave in fight.waves:
		if not (wave.enemies + wave.on_foot).any(func(scene: PackedScene) -> bool: return scene in kinds):
			waves.append(wave)
			continue
		is_changed = true
		var places := wave.spots if not wave.spots.is_empty() else wave.lands
		var enemies: Array[PackedScene] = []
		var kept: PackedVector2Array = []
		for i in wave.enemies.size():
			var is_hidden := wave.enemies[i] in kinds
			if is_hidden and (plan.stand_in == null or i < places.size() and room.perches.has(places[i])):
				continue
			enemies.append(plan.stand_in if is_hidden else wave.enemies[i])
			if i < places.size():
				var move := room.perch_moves.find(places[i]) if is_hidden else -1
				kept.append(room.perch_moves[move + 1] if move >= 0 and move % 2 == 0 else places[i])
		var on_foot: Array[PackedScene] = []
		for scene: PackedScene in wave.on_foot:
			if scene not in kinds:
				on_foot.append(scene)
			elif plan.stand_in:
				on_foot.append(plan.stand_in)
		if enemies.is_empty() and on_foot.is_empty():
			continue
		var copy := wave.duplicate() as FightWave
		copy.enemies = enemies
		copy.on_foot = on_foot
		if not wave.spots.is_empty():
			copy.spots = kept
		elif not wave.lands.is_empty():
			copy.lands = kept
		waves.append(copy)
	if not is_changed:
		return fight
	var filtered := fight.duplicate() as RoomFightPlan
	filtered.waves = waves
	return filtered


func size() -> int:
	return order.size()


## Yükleyicideki sıra (SteppeTrial.load_room'a verilen sayı)
func level_of(room: RunRoom) -> int:
	return _levels.get(room.level, -1)


## Adı verilen LDtk odasının yükleyicideki sırası; yoksa -1
func level_named(level: String) -> int:
	return _levels.get(level, -1)


func first() -> int:
	return level_of(order[0])


func last() -> int:
	return level_of(order[-1])


## O odanın zincirdeki yeri; zincirde yoksa -1
func place_of(level_index: int) -> int:
	for place in order.size():
		if level_of(order[place]) == level_index:
			return place
	return -1


## O odadan sonra gelen; son odadan ve zincirde olmayan odadan sonra ilk oda
func after(level_index: int) -> int:
	return level_of(order[(place_of(level_index) + 1) % order.size()])


## Açık olan oda; zincirde değilse null
func current() -> RunRoom:
	var place := place_of(trial.current_index)
	return order[place] if place >= 0 else null


func title_of(room: RunRoom) -> String:
	var stop := plan.stop_of(room)
	return stop.title if stop else ""


func _add_levels(path: String) -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Zincir: oda dosyası okunamadı: " + path)
		return
	for level: Dictionary in (data as Dictionary)["levels"]:
		trial.loader.levels.append(level)


func _on_room_changed(_index: int) -> void:
	var before := _place
	_place = place_of(trial.current_index)
	var room := current()
	if room == null:
		return
	# Zincirde bir sonraki odaya yürüyerek geçildi ve durak değişti: eski durak geçilmiş olur. Baştan kurulan ya da atlanan oda sayılmaz
	if before >= 0 and _place == before + 1 and plan.stop_of(order[before]) != plan.stop_of(room):
		stop_passed.emit(plan.stop_of(order[before]))
	if not room.caption.is_empty():
		var level := trial.loader.levels[trial.current_index]
		RoomCaption.on(trial.get_child(0) as Node2D, room.caption, Vector2(level["pxWid"], level["pxHei"]))     # yeni oda hep en arkadaki çocuktur
	_hide_fake_embers(room, trial.get_child(0))
	room_entered.emit(room.kind, room)


## Ana oda dosyasının bozkır odalarında süs olarak köz resmi durur; koşuda gerçek köz can verir, resmi olan yanıltır: gizlenir.
## Oda dosyasına dokunmaz; zincirsiz deneme sahnesinde resimler yerinde kalır
func _hide_fake_embers(room: RunRoom, root: Node) -> void:
	var look: RoomLook = trial.loader.room_looks.get(room.level)
	if look == null:
		return
	var fakes: Array = look.props.filter(func(prop: PropLook) -> bool: return prop.kind == FAKE_EMBER).map(func(prop: PropLook) -> Texture2D: return prop.texture)
	for child: Node in root.get_children():
		var picture := child as SceneryProp
		if picture and picture.texture in fakes:
			picture.visible = false

