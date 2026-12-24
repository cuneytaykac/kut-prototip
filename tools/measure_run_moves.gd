extends Node
## Koşudan çıkışlar ve koşuya girişler: koşunun her evresinden aynı hareket yapılır, ekrana gelen klip ve kare yazılır.
## El sıçraması bu kayıttan hesaplanır. Godot --headless --fixed-fps 60 --path . res://tools/measure_run_moves.tscn

const FLOOR := 240.0
const STEP := 2                              ## Koşunun kaçar karesinde bir denenir
const WATCH := 26                            ## Hareketten sonra izlenen kare
const MOVES: Array[StringName] = [&"dur", &"don", &"zipla", &"dash", &"vur", &"agir", &"dus"]
const BACK: Array[int] = [1, 2, 3]           ## Kombonun kaçıncı vuruşundan koşuya dönülür

var world: SteppeTrial
var player: Player


class Eye:
	extends Node
	signal drawn_now
	func _process(_delta: float) -> void:
		drawn_now.emit()


var eye := Eye.new()


func _ready() -> void:
	if not OS.get_user_data_dir().contains("kut_demo"):
		get_tree().quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	eye.process_priority = 1000
	add_child(eye)
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	for layer: Dictionary in world.loader.levels[0]["layerInstances"]:
		if layer["__identifier"] == "Collision":
			var width := int(layer["__cWid"])
			var cells: Array = layer["intGridCsv"]
			for i in cells.size():
				@warning_ignore("integer_division")
				cells[i] = int(i / width >= 15 or i % width == 0 or i % width == width - 1)
		else:
			layer["entityInstances"] = (layer["entityInstances"] as Array).filter(func(entity: Dictionary) -> bool: return entity["__identifier"] in ["PlayerStart", "Exit"])
	world.load_room(0)
	world.fight.set_physics_process(false)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	var count := player.visual._clips[player.visual.run_clip()].frame_count()
	print("KOSU ", player.visual.run_clip(), " ", count)
	for move: StringName in MOVES:
		for phase in range(0, count, STEP):
			await _leave(move, phase)
	for strike: int in BACK:
		await _return(strike)
	print("SONUC bitti")
	get_tree().quit()


func _let_go() -> void:
	for action: StringName in [&"move_left", &"move_right", &"jump", &"attack", &"dash", &"parry"]:
		Input.action_release(action)


func _to_run(phase: int) -> void:
	_let_go()
	player.place_at(Vector2(80.0, FLOOR))
	player.facing = 1.0
	await _frames(45)
	Input.action_press(&"move_right")
	var visual := player.visual
	for i in 200:
		await eye.drawn_now
		if i > 25 and visual.clip.clip_name == visual.run_clip() and visual.frame in [phase, phase + 1]:
			return


func _leave(move: StringName, phase: int) -> void:
	await _to_run(phase)
	print("CIKIS ", move, " ", phase)
	_see()
	match move:
		&"dur":
			Input.action_release(&"move_right")
		&"don":
			Input.action_release(&"move_right")
			Input.action_press(&"move_left")
		&"zipla":
			Input.action_press(&"jump")
		&"dash":
			Input.action_press(&"dash")
		&"dus":
			player.global_position.y -= 60.0         # kenardan çıkmış gibi: ayağının altı boş
		_:
			Input.action_press(&"attack")
	for i in WATCH + (30 if move == &"agir" else 0):
		await eye.drawn_now
		_see()
		if i == 4 and move != &"agir":
			for action: StringName in [&"jump", &"dash", &"attack"]:
				Input.action_release(action)


## Kombodan sonra yürüme tuşu basılıyken koşuya dönüş
func _return(strikes: int) -> void:
	await _to_run(10)
	print("DONUS ", strikes)
	for i in 90:
		if i % 20 == 0 and i < strikes * 20:
			Input.action_press(&"attack")
		elif i % 20 == 4:
			Input.action_release(&"attack")
		await eye.drawn_now
		_see()


func _see() -> void:
	var visual := player.visual
	print("K %s %d %d %.2f %.2f %.2f" % [visual.clip.clip_name, visual.frame, int(signf(visual._body.scale.x)), player.global_position.x + visual.position.x, player.global_position.y + visual.position.y, visual.lean()])


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
