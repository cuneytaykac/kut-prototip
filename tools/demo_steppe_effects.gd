extends Node
## Oyunun kendi efektlerini boş ovada sırayla oynatır: kılıç izi, Körmös'ün göz ve balta izi, parry, ok, ateş Damgası. Film içindir.
## tools/film_gizli.ps1 ile: -Sahne res://tools/demo_steppe_effects.tscn -Ek "<ince kontur 0/1>"
## Hangi karede ne olduğunu yazar: çekilen filmden kareler bununla seçilir.

const SAFE_MARK := "kut_demo"
const PLACE := Vector2(300.0, 240.0)

var _world: SteppeTrial
var _frame := 0


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil.")
		get_tree().quit(2)
		return
	seed(4)
	_play.call_deferred()


func _process(_delta: float) -> void:
	_frame += 1


func _play() -> void:
	var args := OS.get_cmdline_user_args()
	_world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	_world.fights = {}
	add_child(_world)
	if args.size() > 0:
		(_world.get_node(^"EffectOutlines") as EffectOutlines).set_on(args[0] == "1")
	var player := _world.player
	player.set_max_hp(20)
	player.health.fill()
	player.place_at(PLACE)
	await _wait(50)
	await _combo("kilic")
	var kormos := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
	kormos.max_hp = 90
	kormos.position = PLACE + Vector2(46.0, 0.0)
	player.place_at(PLACE)
	player.get_parent().add_child(kormos)
	for turn in 2:
		while kormos.state != Kormos.State.HOLD:
			await _wait(1)
		print("KARE goz ", _frame)
		while kormos.hit_in() > 0.06:
			await _wait(1)
		if turn == 1:
			_tap(&"parry")
		else:
			player._iframe_timer = 0.3
		print("KARE ", "balta " if turn == 0 else "parry ", _frame + 4)
		await _wait(8)
	kormos.queue_free()
	await _wait(60)
	var archer := (load("res://scenes/kormos_archer.tscn") as PackedScene).instantiate() as KormosArcher
	archer.position = PLACE + Vector2(130.0, 0.0)
	player.place_at(PLACE)
	player.facing = 1.0
	player.get_parent().add_child(archer)
	await archer.loosed
	print("KARE ok ", _frame + 9)
	await _wait(14)
	_tap(&"parry")
	print("KARE okparry ", _frame + 6)
	await _wait(20)
	archer.queue_free()
	await _wait(50)
	var slots := (load("res://scenes/damga/damga_slots.tscn") as PackedScene).instantiate() as DamgaSlots
	slots.player = player
	player.add_child(slots)
	for name: String in ["fire_dash", "fire_combo", "fire_heavy"]:
		slots.equip(load("res://data/damga/%s.tres" % name) as Damga)
	player.place_at(PLACE)
	player.facing = 1.0
	await _wait(50)
	await _combo("ates")
	await _wait(20)
	_tap(&"dash")
	print("KARE atesdash ", _frame + 12)
	await _wait(60)
	get_tree().quit()


func _combo(title: String) -> void:
	for i in 3:
		_tap(&"attack")
		print("KARE %s%d " % [title, i + 1], _frame + 5)
		await _wait(15)
	await _wait(30)


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _wait(3)
	Input.action_release(action)


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame
