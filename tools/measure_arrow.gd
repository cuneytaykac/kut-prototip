extends Node
## Okçu Körmös'ün okuna karşı parry, dash ve zıplamanın kaç karelik penceresi var: tuşa değmeden kaç kare önce basılırsa kurtulunur.
## godot --headless --fixed-fps 60 --path . res://tools/measure_arrow.tscn

const EARLY := 24                            ## Değmeden en çok bu kadar kare önce

var world: SteppeTrial


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	world.fights = {}
	add_child(world)
	await _wait(5)
	var player := world.player
	for gap: float in [60.0, 110.0, 170.0]:
		for action: StringName in [&"", &"parry", &"dash", &"jump"]:
			var safe: Array[int] = []
			for before in range(0, EARLY + 1) if action != &"" else [0]:
				if not await _shoot(player, gap, action, before):
					safe.append(before)
			print("%3.0f birim  %-6s kurtaran kareler: %s" % [gap, action, safe])
	get_tree().quit()


## Can gittiyse true
func _shoot(player: Player, gap: float, action: StringName, before: int) -> bool:
	player.health.fill()
	player.place_at(Vector2(200.0, 240.0))
	player.facing = 1.0
	await _wait(75)
	var archer := (load("res://scenes/kormos_archer.tscn") as PackedScene).instantiate() as KormosArcher
	archer.position = player.global_position + Vector2(gap, 0.0)
	player.get_parent().add_child(archer)
	archer.set_physics_process(false)        # kendi atmasın
	var hp := player.health.hp
	var arrow := archer.arrow_scene.instantiate() as Arrow
	arrow.setup(archer, (archer.stats as ArcherStats).arrow, Vector2.LEFT)
	arrow.position = archer.position + Vector2(-31.0, -27.5)
	archer.get_parent().add_child(arrow)
	archer._arrow = arrow
	for i in 90:
		if action != &"" and is_instance_valid(arrow) and roundi((arrow.global_position.x - player.global_position.x - 6.0) / arrow.stats.speed * 60.0) <= before:
			Input.action_press(action)
			action = &""
		await _wait(1)
	for name: StringName in [&"parry", &"dash", &"jump"]:
		Input.action_release(name)
	archer.queue_free()
	await _wait(2)
	return player.health.hp < hp


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame
