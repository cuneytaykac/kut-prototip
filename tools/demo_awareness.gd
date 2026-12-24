extends Node
## Devriye, fark etme, haber: tek çekim (film için, tools/film_gizli.ps1). Düşmanlar oyundaki gibi davranır.
## 1. oda: Körmös gezinir, dönünce görür, irkilir; taştan üstüne çakılır, vurup öldürür. 2. oda: derede iki Körmös gezinir; biri
## kıyıdaki oyuncuyu görür, ötekine haber verir; ikisi de altında gezinirken taştan üstlerine çakılır.
## -- bak <oda 1-3> <sn>: kimse oyuncuyu görmeden yalnız bakar.

const LIMIT := 240                           ## Bir adım en çok bu kadar kare sürer

var world: SteppeTrial
var player: Player


func _ready() -> void:
	_start.call_deferred()


func _start() -> void:
	var args := OS.get_cmdline_user_args()
	seed(5)
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	if args.size() > 0 and args[0] == "bak":
		world.load_room(int(args[1]) - 1)
		await _wait(int(args[2]) * 60)
	else:
		await _play()
	get_tree().quit()


func _play() -> void:
	await _first_room()
	await _creek()


func _first_room() -> void:
	await _wait(6)
	var kormos := world.fight.living()[0] as Kormos
	await _wait(60)
	await _until(func() -> bool: return kormos.awareness.look > 0.0)
	await _go(1.0, func() -> bool: return player.global_position.x > 160.0)
	await _until(kormos.awareness.is_fighting)
	await _wait(20)
	await _slam_on(kormos)
	await _until(func() -> bool: return player.state == Player.State.MOVE)
	for i in 14:
		if kormos == null or kormos.dead:
			break
		await _tap(&"attack")
		await _wait(8)
	await _wait(45)


func _creek() -> void:
	world.fade.cover_then_reveal()
	world.load_room(1)
	await _wait(6)
	var pair: Array[Enemy] = world.fight.living().filter(func(enemy: Enemy) -> bool: return enemy is Kormos)
	await _wait(80)
	await _until(func() -> bool: return (pair[1] as Enemy).awareness.look > 0.0)
	await _go(1.0, func() -> bool: return player.global_position.x > 151.0)
	await _until((pair[0] as Enemy).awareness.is_fighting)
	await _until((pair[1] as Enemy).awareness.is_fighting)
	print("SONUC: haber verildi")
	await _wait(80)
	await _dive_on(pair[1])
	for i in 9:
		if not is_instance_valid(pair[1]) or pair[1].dead:
			break
		await _tap(&"attack")
		await _wait(8)
	Input.action_press(&"move_right")        # ötekinin baltası iniyor: kaçar
	await _wait(1)
	await _tap(&"dash")
	await _wait(12)
	Input.action_release(&"move_right")
	await _wait(34)


## Taştan fırlar, tam üstündeyken aşağı çakılır
func _dive_on(enemy: Enemy) -> void:
	Input.action_press(&"move_right")
	await _wait(1)
	await _tap(&"dash")
	await _until(func() -> bool: return enemy.global_position.x - player.global_position.x - player.velocity.x * 0.05 < 10.0)
	Input.action_press(&"move_down")
	await _wait(1)
	await _tap(&"attack")
	Input.action_release(&"move_right")
	await _until(func() -> bool: return player.is_on_floor())
	Input.action_release(&"move_down")


## Taşın yanından dash: en yakın düşmanın üstüne
func _slam_on(kormos: Kormos) -> void:
	Input.action_press(&"move_right")
	await _wait(1)
	await _tap(&"dash")
	Input.action_release(&"move_right")
	var hp := kormos.hp
	await _until(func() -> bool: return not is_instance_valid(kormos) or kormos.hp < hp)


func _go(towards: float, done: Callable) -> void:
	var key := &"move_right" if towards > 0.0 else &"move_left"
	Input.action_press(key)
	await _until(done)
	Input.action_release(key)


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _wait(2)
	Input.action_release(action)


func _until(done: Callable) -> void:
	for i in LIMIT:
		if done.call():
			return
		await _wait(1)
	push_error("demo_awareness: beklenen an gelmedi, oyuncu %s" % player.global_position.round())


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame
