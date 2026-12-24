extends Node
## Duvara tutunma, tek çekim (film için, tools/film_gizli.ps1): atla, tut, bir nefes asılı kal, karşıya it, öteki duvarı tut,
## aşağı kay, yeniden kavra, iki duvar arasında yukarı çık. 3. odanın kayası. Oyunda karşılıklı duvar yok: taşlı basamağın
## üstüne yalnız bu filmde bir duvar örülür, tavan aralanır. Düşman yok.

const START := Vector2(708.0, 320.0)
const FILM_LEVEL := "user://film_duvari.ldtk"
const GRID := 16
const WALL := Rect2i(38, 10, 3, 6)           ## Filmin duvarı (hücre)
const HOLE := Rect2i(41, 9, 6, 1)            ## ve tavandaki açıklık
const LIMIT := 180

var world: SteppeTrial
var player: Player
var _tick: int = 0


func _physics_process(_delta: float) -> void:
	_tick += 1


func _ready() -> void:
	_start.call_deferred()


func _start() -> void:
	seed(4)
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	(world.get_node(^"LevelLoader") as LdtkLevelLoader).ldtk_path = _with_wall()
	add_child(world)
	world.load_room(2)
	player = world.player
	world.fight.set_physics_process(false)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.queue_free()
	player.wall_hold.gripped.connect(func(_hand: Vector2, side: float, _wall: StaticBody2D) -> void: _note("tuttu %+.0f" % side))
	player.wall_hold.kicked.connect(func(_foot: Vector2, side: float, _wall: StaticBody2D) -> void: _note("itti %+.0f" % side))
	await _wait(2)
	player.place_at(START)
	await _wait(40)
	Input.action_press(&"move_right")
	await _until(func() -> bool: return player.global_position.x > 722.0)
	Input.action_press(&"jump")
	await _holds()
	Input.action_release(&"jump")
	Input.action_release(&"move_right")
	await _wait(105)
	await _kick()
	await _holds()
	await _wait(26)
	Input.action_press(&"move_down")
	_note("kayiyor")
	await _wait(17)
	Input.action_release(&"move_down")
	_note("durdu")
	await _wait(40)
	while player.state == Player.State.WALL:
		await _kick()
		await _until(func() -> bool: return player.state in [Player.State.WALL, Player.State.CLIMB] or player.is_on_floor())
		await _wait(16)
	await _until(func() -> bool: return player.is_on_floor() and player.state == Player.State.MOVE)
	await _wait(50)
	print("SONUC: %s, %s" % ["yukari cikti" if player.global_position.y < 150.0 else "CIKAMADI", player.global_position.round()])
	get_tree().quit()


## Odanın dosyası, basamağın üstüne örülmüş duvarla
func _with_wall() -> String:
	var project: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://levels/kul_bozkiri.ldtk"))
	for layer: Dictionary in project["levels"][2]["layerInstances"]:
		if layer["__identifier"] == "Collision":
			_fill(layer, WALL, 1)
			_fill(layer, HOLE, 0)
	FileAccess.open(FILM_LEVEL, FileAccess.WRITE).store_string(JSON.stringify(project))
	return FILM_LEVEL


func _fill(layer: Dictionary, area: Rect2i, value: int) -> void:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			layer["intGridCsv"][y * int(layer["__cWid"]) + x] = value


func _note(what: String) -> void:
	print("AN %.2f %s %s" % [_tick / 60.0, what, player.global_position.round()])


func _holds() -> void:
	await _until(func() -> bool: return player.state == Player.State.WALL)


func _kick() -> void:
	Input.action_press(&"jump")
	await _wait(2)
	Input.action_release(&"jump")
	await _wait(2)


func _until(done: Callable) -> void:
	for i in LIMIT:
		if done.call():
			return
		await _wait(1)
	push_error("demo_wall_catch: beklenen an gelmedi, oyuncu %s" % player.global_position.round())


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame
