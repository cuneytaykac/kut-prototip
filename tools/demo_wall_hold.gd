extends Node
## Duvara tutunma ve kılıcın kayaya değmesi, tek çekim (film için, tools/film_gizli.ps1). 3. odanın çıkıntısında: kayaya üç
## vuruş; duvara tutun, karşıdaki basamağa geç; geri in, tutun, biraz in, karşıya kop, taşı havada yakala, Okçu'nun üstüne
## çakıl. Düşmanlar oyundaki gibi davranır.

const LEDGE := Vector2(708.0, 320.0)
const LIMIT := 180                           ## Bir adım en çok bu kadar kare sürer

var world: SteppeTrial
var player: Player


func _ready() -> void:
	_start.call_deferred()


func _start() -> void:
	seed(4)
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	world.load_room(2)
	player = world.player
	await _wait(2)
	player.place_at(LEDGE)
	await _wait(30)
	await _strike_rock()
	await _go(-1.0, func() -> bool: return player.global_position.x < 714.0)
	await _hold_wall()
	await _wait(40)
	await _jump()
	await _until(func() -> bool: return player.is_on_floor())
	await _wait(14)
	await _go(1.0, func() -> bool: return player.is_on_floor() and player.global_position.y > 300.0)
	await _hold_wall()
	await _wait(16)
	Input.action_press(&"move_down")
	await _wait(10)
	Input.action_release(&"move_down")
	await _wait(12)
	await _jump()
	await _until(func() -> bool: return player.global_position.x < 668.0)
	await _tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.ATTACK)
	print("SONUC: %s, can %d" % ["Okcu'nun ustune indi" if player.combat.move == PlayerCombat.Move.SLAM else "INEMEDI", player.health.hp])
	await _wait(75)
	get_tree().quit()


func _strike_rock() -> void:
	await _go(1.0, func() -> bool: return player.global_position.x > 731.0)
	await _wait(6)
	for i in 3:
		await _tap(&"attack")
		await _wait(15)
	await _until(func() -> bool: return not player.combat.is_attacking())


## Koşup zıplar, tutununca tuşları bırakır
func _hold_wall() -> void:
	Input.action_press(&"move_right")
	await _until(func() -> bool: return player.global_position.x > 722.0)
	Input.action_press(&"jump")
	await _until(func() -> bool: return player.state == Player.State.WALL)
	Input.action_release(&"jump")
	Input.action_release(&"move_right")


func _jump() -> void:
	await _tap(&"jump")
	await _wait(3)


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
	push_error("demo_wall_hold: beklenen an gelmedi, oyuncu %s" % player.global_position.round())


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame
