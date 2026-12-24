extends Node
## Ateş Damgaları Kül Bozkırı'nda (film için, tools/film_gizli.ps1): menüden açılan oyunun sahnesi doğrudan yüklenir.
## Önce otun içinde tek dash (iz, yanık, duman görünsün diye durup beklenir), sonra yolu bilen kusurlu oynatıcı üç odayı oynar:
## kombo ateşi, 3. vuruşun patlaması, tutuşan Körmös ve Okçu kendiliğinden gelir. Bitiş ekranında durur.
## -Sahne res://tools/demo_steppe_fire.tscn -Ek "<tohum> [son oda 1-3]". Sonunda ateşin her anını kare numarasıyla yazar.

const SAFE_MARK := "kut_demo"
const GAME := "res://scenes/kul_bozkiri.tscn"
const WAIT := 50
const WATCH := 130                           ## Dash'ten sonra ize bakılan süre (kare)
const LIMIT := 150 * 60

var world: SteppeTrial
var game: SteppeGame
var robot: ParkurPlayer
var number := 21
var last_room := 3
var ticks := 0
var deaths := 0
var plays := false
var marks: Array[String] = []
var seen: Dictionary[String, int] = {}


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
	number = int(args[0]) if args else 21
	last_room = int(args[1]) if args.size() > 1 else 3
	seed(number)
	process_mode = Node.PROCESS_MODE_ALWAYS
	reparent(get_tree().root)
	get_tree().current_scene = null
	get_tree().node_added.connect(_on_node_added)
	get_tree().change_scene_to_file(GAME)
	while not get_tree().current_scene is SteppeTrial:
		await _frames(1)
	world = get_tree().current_scene as SteppeTrial
	game = world.get_node(^"Game") as SteppeGame
	Events.player_died.connect(func() -> void:
		deaths += 1
		_mark("oldu")
		_drop_robot())
	world.room_changed.connect(_on_room_changed)
	await _frames(WAIT)
	if args.size() > 2 and args[2] == "okcu":
		await _burn_archer()
		_finish(0)
		return
	# Otun içinde tek dash, sonra durup ize bakılır
	Input.action_press(&"move_right")
	await _frames(14)
	Input.action_press(&"dash")
	await _frames(3)
	Input.action_release(&"dash")
	await _frames(20)
	Input.action_release(&"move_right")
	await _frames(WATCH)
	plays = true
	_take_room.call_deferred(world.current_index)
	while not game.end_screen.is_open() and not (world.current_index >= last_room):
		await _frames(1)
	plays = false
	_drop_robot()
	await _frames(70)
	_finish(0)


## Yalnız bakmak için: oynatıcı Okçu'yu tutuşturmadan öldürüyor. 2. odada ilk Okçu'nun yanına gidilir, dash ateşinin kuralıyla tutuşturulur
func _burn_archer() -> void:
	world.load_room(1)
	var archers: Array[Node] = []
	while archers.is_empty():
		await _frames(1)
		archers = world.find_children("*", "KormosArcher", true, false)
	var archer := archers[0] as Enemy
	await _frames(30)
	world.player.place_at(archer.global_position + Vector2(-46.0, 0.0))
	await _frames(20)
	_mark("okcu %s can %d" % [Vector2i(archer.global_position), archer.hp])
	EnemyBurn.ignite(archer, (load("res://data/damga/fire_dash.tres") as Damga).settings as FireSettings)
	for i in 150:
		await _frames(1)
		if i % 30 == 0 and is_instance_valid(archer):
			_mark("  can %d, olu %s" % [archer.hp, archer.dead])


func _finish(code: int) -> void:
	_drop_robot()
	print("SONUC: %.1f sn, olum %d, %s" % [ticks / 60.0, deaths, seen])
	for line: String in marks:
		print("  ", line)
	get_tree().quit(code)


## Ateşin dünyaya koyduğu her şey: ne, nerede, hangi karede
func _on_node_added(node: Node) -> void:
	var kind := ""
	if node is EnemyBurn:
		kind = "tutustu " + (node.get_parent().get_script() as Script).get_global_name()
	elif node is LivingTrail:
		kind = "dash izi"
	elif node is GroundMark:
		kind = "yanik iz"
	elif node is FlameFan:
		kind = "yelpaze" + (" (isabet)" if (node as FlameFan).whole else "")
	if kind.is_empty() or world == null:
		return
	seen[kind.get_slice(" ", 0)] = seen.get(kind.get_slice(" ", 0), 0) + 1
	_mark("%s, oyuncu %s" % [kind, Vector2i(world.player.global_position)])


func _mark(text: String) -> void:
	marks.append("kare %d (%.1f sn) oda %d: %s" % [Engine.get_process_frames(), ticks / 60.0, world.current_index + 1 if world else 0, text])


func _on_room_changed(index: int) -> void:
	_mark("oda %d" % (index + 1))
	_drop_robot()
	if plays and not game.end_screen.is_open():
		_take_room.call_deferred(index)


func _take_room(index: int) -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	if world.current_index != index or game.end_screen.is_open() or robot:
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
