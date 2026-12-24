extends Node
## Sıçrama taşının üç ölçüsü, pencere açmaz: taşın yanında istemeden sıçrama, sıçrayışın kombo yanındaki gücü, havada fren.
## godot --headless --fixed-fps 60 --path . res://tools/measure_leap.tscn -- istemeden <oda 1-3> <koşu> [tohum] [dash payı]
## ... -- guc
## ... -- fren
## Oynatıcı (FlawedPlayer) taşı bilmez: kaçmak için dash atar. Çıkan her sıçrayış istemedendir.

const LIMIT := 60 * 60

var world: SteppeTrial


func _ready() -> void:
	_start.call_deferred()


func _start() -> void:
	var args := OS.get_cmdline_user_args()
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	if args[0] == "guc":
		await _power()
	elif args[0] == "fren":
		await _brake()
	else:
		await _unwanted(int(args[1]) - 1, int(args[2]), int(args[3]) if args.size() > 3 else 1, float(args[4]) if args.size() > 4 else 0.25)
	get_tree().quit()


func _unwanted(room: int, runs: int, first: int, share: float) -> void:
	var dashes := [0]
	var leaps := [0]
	var struck := [0]
	var hurt := [0]
	var time := [0]
	var last := [-1000]
	Events.player_health_changed.connect(func(hp: int, max_hp: int) -> void: hurt[0] += int(hp < max_hp and time[0] - last[0] < 45))
	for run in runs:
		seed(first + run)
		var robot := FlawedPlayer.new()
		robot.world = world
		robot.random.seed = first + run
		robot.dash_share = share
		world.player.begin_run(world.max_hp, 0)
		world.load_room(room)
		add_child(robot)
		for stone: Node in world._room.get_children():
			if stone is LeapStone:
				(stone as LeapStone).used.connect(func() -> void:
					leaps[0] += 1
					last[0] = time[0]
					struck[0] += int(world.player.leap.strikes()))
		var ticks := 0
		while ticks < LIMIT and world.fight and not world.fight.is_over and world.current_index == room:
			ticks += 1
			time[0] += 1
			world.player.health.fill()
			await get_tree().physics_frame
		dashes[0] += robot.counts["dash"]
		robot.let_go()
		robot.free()
	print("SONUC oda %d: %d kosu, %.0f sn dovus, %d dash, %d'i sicrayis oldu (%d'i dusmana), dakikada %.2f; sonraki 0,75 sn'de %d darbe" % [room + 1, runs, time[0] / 60.0, dashes[0], leaps[0], struck[0], leaps[0] / (time[0] / 3600.0), hurt[0]])


## 10 saniyede duran bir hedefe: yalnız kombo; taştan sıçra, bir kombo kes, dön; yalnız taştan sıçra (taşın beklemesi yok)
func _power() -> void:
	for kind: String in ["kombo", "tas + kombo", "yalniz tas"]:
		world.load_room(0)
		await _frames(3)
		world.fight.set_physics_process(false)
		for enemy: Enemy in world.fight.living():
			enemy.queue_free()
		var stone := (world._room.get_children().filter(func(node: Node) -> bool: return node is LeapStone)[-1] as LeapStone).position.x
		var stand := stone + 72.0
		var target := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
		target.position = Vector2(stand, 240.0)
		target.max_hp = 999
		world._room.add_child(target)
		target.set_physics_process(false)
		var player := world.player
		_let_go()
		player.combat.end(false)
		player.state = Player.State.MOVE
		player.place_at(Vector2(stand - 14.0 if kind == "kombo" else stone, 240.0))
		player.facing = 1.0
		await _frames(30)
		var seen: Array[String] = []
		var before := target.hp
		var strike_until := 600 if kind == "kombo" else 0     # taşa dönmeden önce bir kombo süresi
		for tick in range(1, 601):
			_let_go()
			var gap := stone - player.global_position.x
			if player.state == Player.State.LEAP:
				strike_until = tick + (75 if kind == "tas + kombo" else 0)
			elif tick < strike_until:
				if player.global_position.x < stand - 16.0:
					Input.action_press(&"move_right")
				if player.state == Player.State.ATTACK:       # hamlenin itişi hedefin içinden geçirmesin
					player.global_position.x = minf(player.global_position.x, stand - 12.0)
				if tick % 6 == 0:
					Input.action_press(&"attack")
			elif absf(gap) > 8.0:
				Input.action_press(&"move_right" if gap > 0.0 else &"move_left")
			elif tick % 4 == 0:
				player.facing = 1.0
				Input.action_press(&"dash")
			await _frames(1)
			if target.hp != before:
				seen.append("%.2f:%d" % [tick / 60.0, before - target.hp])
				before = target.hp
		_let_go()
		print("SONUC guc, %s: 10 sn'de %d hasar  %s" % [kind, 999 - target.hp, seen])


func _let_go() -> void:
	for key: StringName in [&"attack", &"dash", &"move_left", &"move_right"]:
		Input.action_release(key)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


# ---------------- Havada fren ----------------

## Düz, uzun bir zeminde taştan sağa uçar. Geri tuşu kopuştan `press` sn sonra basılır, `hold` sn tutulur
func _brake() -> void:
	world.fight.set_physics_process(false)
	var free := await _flight(0.0, 0.0)
	print("SONUC tussuz: inis %.0f birim, %.2f sn; hiz %s" % [free["way"], free["time"], free["speeds"]])
	for one: Vector2 in [Vector2(0.0, 9.0), Vector2(0.1, 9.0), Vector2(0.2, 9.0), Vector2(0.3, 9.0), Vector2(0.4, 9.0), Vector2(0.15, 0.1), Vector2(0.25, 0.1), Vector2(0.4, 0.1), Vector2(0.15, 0.2)]:
		var got := await _flight(one.x, one.y)
		print("SONUC geri %.2f sn'de, %s: inis %.0f birim (%.0f kisa), %.2f sn; durma %s; hiz %s" % [one.x, "basili" if one.y > 1.0 else "%.1f sn" % one.y, got["way"], free["way"] - got["way"], got["time"], got["stop"], got["speeds"]])


func _flight(press: float, hold: float) -> Dictionary:
	const TOP := Vector2(0.0, -4000.0)
	var ground := StaticBody2D.new()
	ground.collision_layer = world.player.collision_mask
	var box := CollisionShape2D.new()
	box.shape = RectangleShape2D.new()
	(box.shape as RectangleShape2D).size = Vector2(4000.0, 40.0)
	ground.add_child(box)
	ground.position = TOP + Vector2(0.0, 20.0)
	add_child(ground)
	var stone := (load("res://scenes/leap_stone.tscn") as PackedScene).instantiate() as LeapStone
	stone.position = TOP
	add_child(stone)
	var player := world.player
	_let_go()
	player.place_at(TOP)
	player.facing = 1.0
	await _frames(30)
	Input.action_press(&"dash")
	while player.state != Player.State.LEAP:
		await _frames(1)
	Input.action_release(&"dash")
	var from := player.global_position.x
	var time := 0.0
	var stop := "yok"
	var speeds: Array[int] = []
	var tick := 1.0 / Engine.physics_ticks_per_second
	while time < 2.0:
		if hold > 0.0 and time >= press - 0.001 and time < press + hold - 0.001:
			Input.action_press(&"move_left")
		else:
			Input.action_release(&"move_left")
		var before := player.leap._time
		await _frames(1)
		if player.state == Player.State.LEAP and player.leap._time == before:      # kopuştaki kısa duraklama
			continue
		time += tick
		if roundi(time / tick) % 3 == 0:
			speeds.append(roundi(player.velocity.x))
		if stop == "yok" and hold > 0.0 and time > press and player.velocity.x <= 1.0:
			stop = "%.2f sn" % time
		if player.is_on_floor():
			break
	var way := player.global_position.x - from
	_let_go()
	stone.free()
	ground.free()
	return {"way": way, "time": time, "stop": stop, "speeds": speeds}
