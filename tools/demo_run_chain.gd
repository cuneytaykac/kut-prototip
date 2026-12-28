extends Node
## ESKİ YOL (25 Aralık, Adım 1): üç bozkır odası + iki yer tutucu. Artık yol altı oda (oba ve kurgan geldi), ölünce ev ocağı açılıyor:
## bu betik o hâliyle çalışmaz (ParkurPlayer.PLAIN yalnız üç bozkır odasını bilir). Yerine: tools/demo_road. Malzeme diye durur.
## Oda zincirinin baştan sona görüntüsü (film için, tools/film_gizli.ps1): menüden açılan oyun (scenes/kul_bozkiri.tscn) →
## yolu bilen oynatıcı (ParkurPlayer) üç bozkır odasını geçer → ara ocak ve boss yer tutucu odalarını yürür → bitiş ekranı → E ile yeni koşu.
## -Sahne res://tools/demo_run_chain.tscn -Ek "<tohum>". Kesme yok: oynatıcı ölürse koşu 1. odadan sürer.
## Bozkır odalarında dövüşmeden geçer (çıkış dövüş bitmeden açık): film zinciri gösterir, dövüşü değil.

const SAFE_MARK := "kut_demo"
const GAME := "res://scenes/kul_bozkiri.tscn"
const BEFORE := 70                           ## İlk odada oynatıcı devralmadan önce bu kadar kare
const END_STAY := 170                        ## Bitiş ekranında bu kadar kare
const AFTER := 110                           ## Yeni koşu başladıktan sonra
const LIMIT := 150 * 60

var world: SteppeTrial
var game: SteppeGame
var robot: ParkurPlayer
var number := 7
var ticks := 0
var deaths := 0
var plays := false
var marks: Array[String] = []


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _physics_process(_delta: float) -> void:
	ticks += 1
	if ticks > LIMIT:
		_finish(1)


func _play() -> void:
	var args := OS.get_cmdline_user_args()
	number = int(args[0]) if args else 7
	seed(number)
	process_mode = Node.PROCESS_MODE_ALWAYS
	reparent(get_tree().root)                # sahne değişince betik silinmesin
	get_tree().current_scene = null
	get_tree().change_scene_to_file(GAME)
	while not get_tree().current_scene is SteppeTrial:
		await _frames(1)
	world = get_tree().current_scene as SteppeTrial
	game = world.get_node(^"Game") as SteppeGame
	_mark("yol: %s" % " > ".join(world.chain.order.map(func(room: RunRoom) -> String: return room.level)))
	Events.player_died.connect(func() -> void:
		deaths += 1
		_mark("oldu, %s" % world.loader.level_id(world.current_index))
		_drop_robot())
	world.chain.room_entered.connect(func(kind: RunRoom.Kind, room: RunRoom) -> void:
		_mark("%s (%s, %s)" % [room.level, world.chain.title_of(room), RunRoom.Kind.find_key(kind)]))
	world.room_changed.connect(_on_room_changed)
	await _frames(BEFORE)
	plays = true
	_take_room(world.current_index)
	while not game.end_screen.is_open():
		await _frames(1)
	_mark("bitis ekrani: %s" % SteppeEndScreen.clock(game.end_screen._time))
	plays = false
	_drop_robot()
	await _frames(END_STAY)
	await _key(KEY_E)
	_mark("yeni kosu: %s" % world.loader.level_id(world.current_index))
	await _frames(AFTER)
	_finish(0)


func _finish(code: int) -> void:
	_drop_robot()
	print("SONUC: %.1f sn, olum %d | %s" % [ticks / 60.0, deaths, " | ".join(marks)])
	get_tree().quit(code)


func _mark(text: String) -> void:
	marks.append("%.1f %s" % [ticks / 60.0, text])


func _on_room_changed(index: int) -> void:
	Input.action_release(&"move_right")
	_drop_robot()
	if plays and not game.end_screen.is_open():
		_take_room.call_deferred(index)


## Oda kurulduktan iki kare sonra: taşlar ve zemin fizikte yerinde olsun
func _take_room(index: int) -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	if world.current_index != index or game.end_screen.is_open() or robot:
		return
	if world.fight == null:                  # boş oda (ara ocak, boss): oynatıcı dövüşsüz odada durur, çıkışa düz yürünür
		Input.action_press(&"move_right")
		return
	robot = ParkurPlayer.new()
	robot.world = world
	robot.random.seed = number + index
	add_child(robot)
	robot.process_mode = Node.PROCESS_MODE_PAUSABLE
	robot.follow(ParkurPlayer.PLAIN[index])


func _drop_robot() -> void:
	if robot:
		robot.let_go()
		robot.queue_free()
		robot = null


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await _frames(2)
