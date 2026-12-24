extends Node
## Akşam altını filmleri. tools/film_gizli.ps1 -Sahne res://tools/demo_dusk.tscn -Ek "<kosu|dovus> [tohum] [saniye]"
## kosu: 1. ve 2. oda, düşmansız; koşar, sıçrar, önüne geleni kırar. dovus: 3. odanın ortası, kusurlu oynatıcı

const SAFE_MARK := "kut_demo"

var _world: SteppeTrial
var _robot: FlawedPlayer
var _left := 12 * 60
var _run := false
var _smashed: Dictionary[int, bool] = {}
var _hurts := 0


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _play() -> void:
	var args := OS.get_cmdline_user_args()
	_run = args[0] == "kosu"
	var number := int(args[1]) if args.size() > 1 else 7
	_left = int(float(args[2]) * 60.0) if args.size() > 2 else _left
	seed(number)
	_world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(_world)
	(_world.get_node(^"HUDLayer/TrialSwitch") as CanvasItem).visible = false
	_world.loader.run_seed = number
	_world.load_room(0 if _run else 2)
	Events.player_health_changed.connect(func(hp: int, max_hp: int) -> void: _hurts += int(hp < max_hp))
	if _run:
		_clear()
		await _wait(45)
		_robot = ParkurPlayer.new()
		_start_robot(number)
		_follow()
	else:
		_world.player.place_at(Vector2(400.0, 384.0))
		_robot = ParkurPlayer.new()
		_start_robot(number)
		(_robot as ParkurPlayer).follow((ParkurPlayer.STONES[2] as Array).slice(4))


func _start_robot(number: int) -> void:
	_robot.world = _world
	_robot.random.seed = number
	add_child(_robot)


func _follow() -> void:
	var route := (ParkurPlayer.STONES[_world.current_index] as Array).filter(func(step: Array) -> bool: return step[0] != "fight" and step[0] != "boar")
	route[-1] = ["go", 975 if _world.current_index == 0 else 925]   # 1. odadan 2.ye koşarak geçer
	(_robot as ParkurPlayer).follow(route)


func _clear() -> void:
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
		enemy.remove_from_group(Enemy.GROUP_ALL)
		(enemy as Node2D).position.y = -900.0
	_world.fight.process_mode = Node.PROCESS_MODE_DISABLED


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


var _room := 0


func _physics_process(_delta: float) -> void:
	_left -= 1
	if _left <= 0:
		print("SONUC: darbe %d, kirilan %d, oda %d" % [_hurts, _smashed.size(), _world.current_index + 1])
		get_tree().quit()
		return
	if _robot == null:
		return
	if _run and _world.current_index != _room:
		_room = _world.current_index
		_clear()
		_follow()
	var player := _world.player
	for thing: Node in get_tree().get_nodes_in_group(Breakable.GROUP):
		var piece := thing as Breakable
		var gap := (piece.global_position.x - player.global_position.x) * signf(player.velocity.x)
		if piece.is_whole and not _smashed.has(piece.get_instance_id()) and gap > 0.0 and gap < 34.0 and absf(piece.global_position.y - player.global_position.y) < 6.0 and player.is_on_floor():
			_smashed[piece.get_instance_id()] = true
			Input.action_press(&"attack")
			get_tree().create_timer(0.05).timeout.connect(func() -> void: Input.action_release(&"attack"))
