extends Node
## Kırıp parçalamanın ve otun yakın çekimi (film için, tools/film_gizli.ps1). Oyuncuyu gerçek tuşlarla oynatır.
## `-- kirilma` taştan sıçrayıp Körmös'ü parçalar, sonra direği ve perdeyi kırıp geçer; ardından ikisi "Daha sert" hâliyle.
## `-- cimen` koşu, dash, kombo, çakış, koşan domuz.

const NEAR := 1.9                            ## Yakınlaştırma

var world: SteppeTrial
var player: Player


func _ready() -> void:
	_start.call_deferred()


func _start() -> void:
	seed(7)
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(3)
	world.get_node(^"HUDLayer").set(&"visible", false)
	if OS.get_cmdline_user_args()[0] == "cimen":
		await _grass()
	else:
		await _smash()
	get_tree().quit()


func _smash() -> void:
	for level in 2:
		world.load_room(0)
		await _frames(3)
		if level == 0:
			world.smash.watch.settings = world.smash.watch.settings.duplicate() as SmashSettings
			world.smash.watch.settings.level = SmashLevel.new()
		await _look(Vector2(104, 208), NEAR, 5)
		var victim := world.fight.living()[0]
		victim.hp = 2
		await _tap(&"dash", 26)                  # önce yoldaki taşı kırar, sıçrama taşının dibinde durur
		await _tap(&"dash", 2)
		await _until(func() -> bool: return player.combat.is_attacking(), 80)
		await _frames(56)
		world.fight.set_physics_process(false)
		await _look(Vector2(574, 240), 1.5, 6)
		Input.action_press(&"move_right")
		await _frames(2)
		await _tap(&"dash", 6)
		Input.action_release(&"move_right")
		await _frames(66)


func _grass() -> void:
	world.load_room(0)
	await _frames(3)
	world.fight.set_physics_process(false)
	for enemy: Enemy in world.fight.living():
		enemy.queue_free()
	await _look(Vector2(850, 240), 2.5)      # ot en çok 12 birim: uzaktan seçilmez
	Input.action_press(&"move_right")        # koşu
	await _frames(36)
	Input.action_release(&"move_right")
	await _frames(34)
	Input.action_press(&"move_left")         # dash
	await _frames(2)
	await _tap(&"dash", 8)
	Input.action_release(&"move_left")
	await _frames(40)
	Input.action_press(&"move_right")
	await _frames(3)
	Input.action_release(&"move_right")
	for i in 3:                              # kombo
		await _tap(&"attack", 17)
	await _frames(26)
	Input.action_press(&"move_right")        # çakış
	await _frames(4)
	await _tap(&"jump", 20)
	Input.action_release(&"move_right")
	Input.action_press(&"move_down")
	await _tap(&"attack", 30)
	Input.action_release(&"move_down")
	await _frames(40)
	world.load_room(0)                       # domuz: ot yeniden ayakta
	await _frames(1)
	world.fight.set_physics_process(false)
	for enemy: Enemy in world.fight.living():
		enemy.queue_free()
	await _look(Vector2(736, 240), 1.9)
	var boar := (load("res://scenes/boar.tscn") as PackedScene).instantiate() as Boar
	boar.position = Vector2(910, 240)
	boar.facing = -1.0
	world.fight.add_child(boar)
	await _until(func() -> bool: return boar.state == Boar.State.RUN and boar.global_position.x < 852.0, 200)
	await _tap(&"dash", 100)


# ---------------- Yardımcı ----------------

func _look(foot: Vector2, zoom: float, rest: int = 12) -> void:
	player.place_at(foot)
	player.fx.camera.zoom = Vector2.ONE * zoom
	player.fx.camera.reset_smoothing()
	await _frames(rest)


func _tap(action: StringName, after: int) -> void:
	Input.action_press(action)
	await _frames(3)
	Input.action_release(action)
	await _frames(after)


func _until(done: Callable, most: int) -> void:
	while most > 0 and not done.call():
		most -= 1
		await get_tree().physics_frame


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
