extends Node
## Çakılma, sarsıntı ve balta vuruşu, 3. oda: iki çakılma, parry'lenen bir çakılma, sonra bir Körmös baltayla vurur, boşa indirir,
## karşılanır. Oyuncu yerinde durur ki görüntüdeki tek hareket efektler olsun. Film ve piksel ölçümü içindir; önemli kareleri yazar.
## tools/film_gizli.ps1 ile: -Sahne res://tools/demo_shake.tscn [-Ek "..."]
##   ot 0/1: düşmansız, sarsıntısız tek yatış; 0: hiç yatmaz    balta 0/1: yalnız balta; 1: efekt konturuyla

const SAFE_MARK := "kut_demo"
const PLACE := Vector2(480.0, 240.0)
const AXE_PLACE := Vector2(620.0, 240.0)     ## Arkasında bayrak yok: iz düz ovanın önünde

var _world: SteppeTrial
var _frame := 0


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil.")
		get_tree().quit(2)
		return
	seed(6)
	_play.call_deferred()


func _process(_delta: float) -> void:
	_frame += 1


func _play() -> void:
	var args := OS.get_cmdline_user_args()
	_world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	_world.fights = {}
	add_child(_world)
	_world.load_room(2)
	var player := _world.player
	player.place_at(PLACE)
	player.facing = 1.0
	await _wait(80)
	if args.size() > 1 and args[0] == "balta":
		(_world.get_node(^"EffectOutlines") as EffectOutlines).set_on(args[1] == "1")
		await _axe()
		get_tree().quit()
		return
	if args.size() > 1:
		print("KARE ot ", _frame)
		if args[1] == "1":
			get_tree().call_group(Backdrop.GROUP, &"bend_grass", PLACE, 0.9, 0.75)
		await _wait(60)
		get_tree().quit()
		return
	var fight := _fight()
	for turn in 3:
		var kormos := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
		var slam := (load("res://scenes/trial/slam_entrance.tscn") as PackedScene).instantiate() as SlamEntrance
		slam.fight = fight
		fight.add_child(slam)
		slam.stepped_in.connect(func(enemy: Enemy) -> void: fight.add_child(enemy))
		var x := PLACE.x + (0.0 if turn == 2 else -70.0 + turn * 150.0)
		kormos.position = Vector2(x, PLACE.y)
		slam.bring([kormos] as Array[Enemy], func(_enemy: Enemy) -> void: pass)
		while kormos.falling_in > 0.08:
			await _wait(1)
		if turn == 2:
			_tap(&"parry")
		while not kormos.is_inside_tree():
			await _wait(1)
		print("KARE ", "parry " if turn == 2 else "cakilma ", _frame, " x ", x)
		await _wait(26)
		kormos.queue_free()
		await _wait(50)
	await _axe()
	print("SONUC: ", _frame, " can ", player.health.hp)
	get_tree().quit()


## Aynı Körmös üç kez iner: vurur, boşa iner (oyuncu dokunulmaz), karşılanır
func _axe() -> void:
	var player := _world.player
	var kormos := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
	kormos.position = AXE_PLACE + Vector2(38.0, 0.0)
	_world._room.add_child(kormos)
	for turn: String in ["vurdu", "bosa", "parry"]:
		player.place_at(AXE_PLACE)
		player.facing = 1.0
		while kormos.state != Kormos.State.HOLD:
			await _wait(1)
		while kormos.hit_in() > 0.06:
			await _wait(1)
		if turn == "parry":
			_tap(&"parry")
		elif turn == "bosa":
			player._iframe_timer = 0.3
		while kormos.hit_in() > 0.0 and kormos.state == Kormos.State.HOLD:
			await _wait(1)
		var foot := get_viewport().canvas_transform * kormos.global_position
		print("KARE balta %s %d ekranda %.1f %.1f" % [turn, _frame, foot.x, foot.y])
		await _wait(60)
	kormos.queue_free()


## Dalgasız bir dövüş: çakılan, sırayı ve oyuncuyu ondan sorar
func _fight() -> RoomFight:
	var fight := RoomFight.new()
	fight.setup(_world.player, RoomFightPlan.new(), _world.tempos[0], _world.powers[0], null, 960.0)
	_world._room.add_child(fight)
	fight.set_physics_process(false)
	return fight


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await _wait(3)
	Input.action_release(action)


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame
