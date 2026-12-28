extends Node
## ESKİ AKIŞ (25 Aralık'tan önce): menü doğrudan bozkırı açar, ölünce koşu 1. odadan sürerdi. Artık menü ev ocağını açıyor, ölünce
## ev ocağında uyanılıyor, yol altı oda: bu betik o hâliyle çalışmaz (bozkırın açılmasını bekler). Yerine: tools/demo_road. Malzeme diye durur.
## Menüden açılan oyunun baştan sona görüntüsü (film için, tools/film_gizli.ps1): ana menü → Kül Bozkırı → savunmayan oyuncu ölür →
## koşu 1. odadan yeniden başlar → yolu bilen kusurlu oynatıcı (ParkurPlayer) üç odayı geçer → bitiş ekranı → E ile baştan.
## -Sahne res://tools/demo_steppe_game.tscn -Ek "<tohum>". Kesme yok: oynatıcı ölürse koşu yine 1. odadan sürer.

const SAFE_MARK := "kut_demo"
const MENU := "res://scenes/main_menu.tscn"
const MENU_STAY := 100                       ## Menüde bu kadar kare
const WALK_TO := 230.0                       ## Savunmayan oyuncu buraya yürür, durur
const END_STAY := 190                        ## Bitiş ekranında bu kadar kare
const AFTER := 100                           ## Baştan başladıktan sonra
const LIMIT := 170 * 60

var world: SteppeTrial
var game: SteppeGame
var robot: ParkurPlayer
var number := 7
var ticks := 0
var deaths := 0
var plays := false                           ## Oynatıcı devrede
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
	get_tree().change_scene_to_file(MENU)
	await _frames(MENU_STAY)
	await _key(KEY_ENTER)
	while not get_tree().current_scene is SteppeTrial:
		await _frames(1)
	world = get_tree().current_scene as SteppeTrial
	game = world.get_node(^"Game") as SteppeGame
	_mark("bozkira girildi")
	Events.player_died.connect(func() -> void:
		deaths += 1
		_mark("oldu, oda %d" % (world.current_index + 1))
		_drop_robot())
	world.room_changed.connect(_on_room_changed)
	await _frames(50)
	# Savunmayan oyuncu: düşmanların ortasına yürür, durur
	Input.action_press(&"move_right")
	while world.player.global_position.x < WALK_TO and deaths == 0:
		await _frames(1)
	Input.action_release(&"move_right")
	while deaths == 0:
		await _frames(1)
	plays = true                             # yeniden başlayınca oynatıcı devralır
	while not game.end_screen.is_open():
		await _frames(1)
	_mark("bitis ekrani: %s, %d kivilcim" % [SteppeEndScreen.clock(game.end_screen._time), game.end_screen._sparks])
	plays = false
	_drop_robot()
	await _frames(END_STAY)
	await _key(KEY_E)
	_mark("bastan")
	await _frames(AFTER)
	_finish(0)


func _finish(code: int) -> void:
	_drop_robot()
	print("SONUC: %.1f sn, olum %d | %s" % [ticks / 60.0, deaths, " | ".join(marks)])
	get_tree().quit(code)


func _mark(text: String) -> void:
	marks.append("%.1f %s" % [ticks / 60.0, text])


func _on_room_changed(index: int) -> void:
	_mark("oda %d" % (index + 1))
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
	if world.fight == null:                  # zincirin boş odası (ara ocak, boss): oynatıcı dövüşsüz odada durur, çıkışa düz yürünür
		Input.action_press(&"move_right")
		return
	robot = ParkurPlayer.new()
	robot.world = world
	robot.random.seed = number + index
	add_child(robot)
	robot.process_mode = Node.PROCESS_MODE_PAUSABLE
	robot.follow(ParkurPlayer.STONES[index])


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
