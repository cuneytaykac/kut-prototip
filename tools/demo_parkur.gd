extends Node
## Parkur odalarının görüntüsü (film için, tools/film_gizli.ps1).
## `-- gez <oda 1-3> x,y x,y ...` oyuncuyu sırayla o yerlere koyar, düşman gelmez.
## `-- oyna <oda 1-3> <tohum>` ParkurPlayer taşlarla baştan sona geçer; sona `tassiz` yazılırsa taşlara dokunmadan,
## `bacadan` yazılırsa (3. oda) duvardan duvara.

const STAY := 24                             ## Her yerde bu kadar kare
const LIMIT := 60 * 60
const AFTER := 30

var world: SteppeTrial
var hurts := 0


func _ready() -> void:
	_start.call_deferred()


func _start() -> void:
	var args := OS.get_cmdline_user_args()
	if args[0] == "oyna":
		seed(int(args[2]))
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	world.load_room(int(args[1]) - 1)
	await get_tree().physics_frame
	await get_tree().physics_frame
	if args[0] == "gez":
		await _tour(args.slice(2))
	else:
		await _play(int(args[1]) - 1, int(args[2]), args[3] if args.size() > 3 else "")
	get_tree().quit()


func _tour(places: PackedStringArray) -> void:
	world.fight.set_physics_process(false)
	for place: String in places:
		var parts := place.split_floats(",")
		world.player.place_at(Vector2(parts[0], parts[1]))
		for i in STAY:
			await get_tree().physics_frame


func _play(room: int, number: int, way: String) -> void:
	var left: Array[int] = []
	var robot := ParkurPlayer.new()
	world.room_changed.connect(func(index: int) -> void:
		if index != room:
			left.append(index))
	Events.player_died.connect(func() -> void: robot.stuck_at = "OLDU")
	Events.player_health_changed.connect(func(hp: int, max_hp: int) -> void: hurts += int(hp < max_hp))
	robot.world = world
	robot.random.seed = number
	add_child(robot)
	robot.follow(ParkurPlayer.SHAFT if way == "bacadan" else (ParkurPlayer.PLAIN if way == "tassiz" else ParkurPlayer.STONES)[room])
	var ticks := 0
	while left.is_empty() and ticks < LIMIT and robot.stuck_at.is_empty():
		ticks += 1
		await get_tree().physics_frame
	print("SONUC: oda %d, tohum %d, %.1f sn, darbe %d, %s %s" % [room + 1, number, ticks / 60.0, hurts, robot.counts, robot.stuck_at])
	robot.let_go()
	robot.queue_free()
	for i in AFTER:
		await get_tree().physics_frame
