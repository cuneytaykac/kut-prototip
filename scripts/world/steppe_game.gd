class_name SteppeGame
extends Node
## Menüden açılan Kül Bozkırı: deneme sahnesinin (SteppeTrial) üstüne ana oyunun kabuğu; SteppeTrial'ın çocuğudur.
## Son odadan sonra bitiş ekranı açılır; Esc menüsünden ana menüye dönülür. Ölünce ev ocağında uyanılır: onu döngünün
## kancası yapar (RunLoop, kabuktan sonraki kardeş); kanca yoksa koşu 1. odadan, dolu canla yeniden başlar.
## Odaların sırası denemenin zincirindedir (SteppeTrial.chain, RunChain): her yeni koşuda yeniden dizilir.
## Tanıtım durak durak sürer: oyuncu bir durağı ilk kez geçene dek o durak öğretme odaları ve tanıtım dövüşleriyle gelir;
## ölüm tanıtımı bitirmez. Geçilen her durak kayda bayrak olarak yazılır (STOP_PASSED + durağın adı).
## Denemenin tuşları çalışmaz (R, güç); ekranda yalnız karar bekleyen kalır (TempoSwitch). Kayda yalnız bu bayrakları ve RUN_ENDED'i yazar.
## Baştan takılı Damgalar (start_damgas) koşu boyunca takılı kalır; ateşin dünyada bıraktıkları oda değişince söner.

signal run_began

const RUN_ENDED := "steppe_run_ended"         ## Kayıttaki bayrak: bozkırda bir koşu sona erdi (ölüm ya da bitiş)
const STOP_PASSED := "steppe_passed_"         ## Kayıttaki bayrağın başı: ardından durağın adı (RunStop.id). Oyuncu o durağı bir kez geçti

@export_file("*.tscn") var main_menu_scene: String = "res://scenes/main_menu.tscn"
@export_file("*.tscn") var home_scene: String = ""       ## Ev ocağı: bitiş ekranının "yeniden"i burayı açar; boşsa koşu yerinde yeniden başlar
@export var end_screen: SteppeEndScreen
@export var trial_keys: Array[NodePath] = [^"HUDLayer/TrialSwitch"]    ## Denemenin tuşları ve yazısı: ana oyunda silinir
@export var damga_slots: DamgaSlots
@export var start_damgas: Array[Damga]       ## Baştan takılı Damgalar; bulma ve ocakta takma gelene dek. Boşsa Damgasız oynanır

static var _kept_lessons: Dictionary = {}    ## Öğrenilen tuş işaretleri: ölünce sahne değişir, oyuncu yenilenir; işaretler unutulmasın
static var _kept_tempo: int = 0              ## Seçilen tempo: yeni koşunun sahnesinde de o kalır

var run_time: float = 0.0                    ## Koşunun süresi (sn): duraklatma sayılmaz, vuruş duraksaması sayılır
var _trial: SteppeTrial
var _is_last_exit: bool = false               ## Son odanın çıkışından geçildi: sıradaki oda değişimi koşunun sonu
var _is_starting: bool = false
var _last_tick: int = 0


func _ready() -> void:
	_trial = get_parent() as SteppeTrial
	_trial.ready.connect(_take_over)
	_brief_chain()                               # deneme ilk dizilişi kendi _ready'sinde yapar: ondan önce
	if _trial.chain:
		_trial.chain.stop_passed.connect(_mark_stop_passed)
	if _kept_tempo < _trial.tempos.size():
		_trial.tempo_index = _kept_tempo
	Events.player_died.connect(_mark_run_ended)
	end_screen.again.connect(_again)
	end_screen.left.connect(_leave.bind(true))
	Events.run_abandon_requested.connect(_leave)


## Sahne kapanırken (ölüm, ev ocağı, menü): oturum boyunca kalacak olanlar saklanır
func _exit_tree() -> void:
	_kept_tempo = _trial.tempo_index
	var signs := _key_signs()
	if signs:
		_kept_lessons = {"leapt": signs._has_leapt, "met": signs._met.duplicate()}


func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED:
		_last_tick = Time.get_ticks_usec()


func _process(delta: float) -> void:
	var now := Time.get_ticks_usec()
	# Vuruş duraksamasında oyunun saati durur (Engine.time_scale 0); o süre gerçek saatten sayılır
	run_time += delta if Engine.time_scale > 0.0 else (now - _last_tick) / 1000000.0
	_last_tick = now


## Yeni koşu: 1. oda, dolu can, sıfır kıvılcım; odalar ve sıçrama nesneleri yeniden seçilir. Tuş işaretleri öğrenildiği gibi kalır
func start_run() -> void:
	_brief_chain()
	_trial.new_seed()
	_is_starting = true
	_trial.fade.cover_then_reveal()
	_trial.player.begin_run(_trial.max_hp, 0)
	_trial.load_room(_trial.first_room())
	_is_starting = false
	run_time = 0.0
	run_began.emit()


## Deneme sahnesi kurulduktan sonra: ölümü, R'yi ve deneme tuşlarını devralır
func _take_over() -> void:
	if _trial.player == null:
		return                                   # bölüm dosyası okunamadı
	_trial.player.died.disconnect(_trial.retry)
	_trial.player.died.connect(start_run)
	_trial.set_process_unhandled_key_input(false)
	for path: NodePath in trial_keys:
		var keys := _trial.get_node_or_null(path)
		if keys:
			keys.queue_free()
	_trial.room_changed.connect(_on_room_changed)
	_trial.loader.exit_reached.connect(_on_exit_reached)
	if damga_slots:
		damga_slots.player = _trial.player
		for damga: Damga in start_damgas:
			damga_slots.equip(damga)
	var signs := _key_signs()
	if signs and not _kept_lessons.is_empty():
		signs._has_leapt = _kept_lessons["leapt"]
		signs._met.assign(_kept_lessons["met"])
	_last_tick = Time.get_ticks_usec()


func _on_exit_reached() -> void:
	_is_last_exit = _trial.current_index == _trial.last_room()


## Deneme son odanın çıkışından ilk odaya döner; ana oyunda o an koşunun sonudur
func _on_room_changed(_index: int) -> void:
	put_out(damga_slots)
	var is_over := _is_last_exit and not _is_starting
	_is_last_exit = false
	if is_over:
		_mark_run_ended()
		end_screen.open(run_time, _trial.player.spark_count())


## Yeni oda: ateşin bıraktıkları (iz, alev, yanık, duman) eskisinde kalır. Eski bölümde bunu Events.room_entered yapar;
## bozkır o işareti vermez, verilirse toz zeminin rengini unutur (GroundDust)
static func put_out(slots: DamgaSlots) -> void:
	if slots == null:
		return
	for part: Node in slots.get_children():
		if part is DamgaEffect:
			(part as DamgaEffect).clear()
		elif part is FireStage:
			(part as FireStage).clear()


func _key_signs() -> KeySigns:
	return _trial.player.get_node_or_null(^"KeySigns") as KeySigns if _trial.player else null


## Zincire oyuncunun hangi durakları geçtiğini söyler: geçilmemiş durak tanıtımla gelir.
## Eski kayıtta durak bayrağı yoktur: bütün duraklar bir kez daha tanıtımla gelir, başka şey değişmez
func _brief_chain() -> void:
	var chain := _trial.chain
	if chain == null or chain.plan == null:
		return
	chain.passed.clear()
	for stop: RunStop in chain.plan.stops:
		if Meta.has_flag(STOP_PASSED + stop.id):
			chain.passed.append(stop.id)
	chain.teaching = chain.plan.stops.any(func(stop: RunStop) -> bool: return stop.has_lesson() and not chain.passed.has(stop.id))


func _mark_stop_passed(stop: RunStop) -> void:
	if not Meta.has_flag(STOP_PASSED + stop.id):
		Meta.set_flag(STOP_PASSED + stop.id)


func _mark_run_ended() -> void:
	if not Meta.has_flag(RUN_ENDED):
		Meta.set_flag(RUN_ENDED)


## Bitiş ekranının "yeniden"i: ev ocağı varsa orada uyanılır, yoksa koşu yerinde başlar
func _again() -> void:
	if home_scene.is_empty():
		start_run()
		return
	Engine.time_scale = 1.0
	get_tree().paused = false
	get_tree().change_scene_to_file(home_scene)


func _leave(to_main_menu: bool) -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	if to_main_menu:
		get_tree().change_scene_to_file(main_menu_scene)
	else:
		get_tree().quit()
