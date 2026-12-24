class_name SteppeGame
extends Node
## Menüden açılan Kül Bozkırı: deneme sahnesinin (SteppeTrial) üstüne ana oyunun kabuğu; SteppeTrial'ın çocuğudur.
## Ölünce koşu 1. odadan, dolu canla yeniden başlar; son odadan sonra bitiş ekranı açılır; Esc menüsünden ana menüye dönülür.
## Denemenin tuşları çalışmaz (R, güç); ekranda yalnız karar bekleyen kalır (TempoSwitch). Kayda (Meta) hiçbir şey yazmaz.
## Baştan takılı Damgalar (start_damgas) koşu boyunca takılı kalır; ateşin dünyada bıraktıkları oda değişince söner.

signal run_began

@export_file("*.tscn") var main_menu_scene: String = "res://scenes/main_menu.tscn"
@export var end_screen: SteppeEndScreen
@export var trial_keys: Array[NodePath] = [^"HUDLayer/TrialSwitch"]    ## Denemenin tuşları ve yazısı: ana oyunda silinir
@export var damga_slots: DamgaSlots
@export var start_damgas: Array[Damga]       ## Baştan takılı Damgalar; bulma ve ocakta takma gelene dek. Boşsa Damgasız oynanır

var run_time: float = 0.0                    ## Koşunun süresi (sn): duraklatma sayılmaz, vuruş duraksaması sayılır
var _trial: SteppeTrial
var _room: int = 0
var _is_starting: bool = false
var _last_tick: int = 0


func _ready() -> void:
	_trial = get_parent() as SteppeTrial
	_trial.ready.connect(_take_over)
	end_screen.again.connect(start_run)
	end_screen.left.connect(_leave.bind(true))
	Events.run_abandon_requested.connect(_leave)


func _notification(what: int) -> void:
	if what == NOTIFICATION_UNPAUSED:
		_last_tick = Time.get_ticks_usec()


func _process(delta: float) -> void:
	var now := Time.get_ticks_usec()
	# Vuruş duraksamasında oyunun saati durur (Engine.time_scale 0); o süre gerçek saatten sayılır
	run_time += delta if Engine.time_scale > 0.0 else (now - _last_tick) / 1000000.0
	_last_tick = now


## Yeni koşu: 1. oda, dolu can, sıfır kıvılcım; sıçrama nesneleri yeniden seçilir. Tuş işaretleri öğrenildiği gibi kalır
func start_run() -> void:
	var dice := RandomNumberGenerator.new()      # kendi zarı: oyunun rastgeleliğini kaydırmaz
	dice.randomize()
	_trial.loader.run_seed = dice.randi()
	_is_starting = true
	_trial.fade.cover_then_reveal()
	_trial.player.begin_run(_trial.max_hp, 0)
	_trial.load_room(0)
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
	_room = _trial.current_index
	if damga_slots:
		damga_slots.player = _trial.player
		for damga: Damga in start_damgas:
			damga_slots.equip(damga)
	_last_tick = Time.get_ticks_usec()


## Deneme son odadan ilk odaya döner; ana oyunda o an koşunun sonudur
func _on_room_changed(index: int) -> void:
	put_out(damga_slots)
	var is_over := not _is_starting and index == 0 and _room == _trial.loader.level_count() - 1
	_room = index
	if is_over:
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


func _leave(to_main_menu: bool) -> void:
	Engine.time_scale = 1.0
	get_tree().paused = false
	if to_main_menu:
		get_tree().change_scene_to_file(main_menu_scene)
	else:
		get_tree().quit()
