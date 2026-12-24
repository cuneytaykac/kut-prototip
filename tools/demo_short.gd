extends "res://tools/demo_kormos.gd"
## Tam 10 saniyelik oynanış (600 kare): koşu, asılıp çıkma, iki Körmös. Çalıştırma koşulu demo_gameplay.gd ile aynı.
## StepLow yalnız burada çıkarılır: alçak, Körmös altından geçemez.
## Canlar, hasarlar ve düşmanın sertliği oyundaki gibidir. Dövüşü kusursuz oynatıcı oynar: düşman vuruşa karşılık verdiği için tuşlar önceden dizilemez.

const LENGTH := 600                              ## Kare
const RUN_X := -52.0
const FIRST_X := 222.0
const SECOND_X := 340.0
const SEED := 1


## Kusursuz oynatıcı bu odada
class Robot:
	extends FlawedPlayer
	var room: Node
	var hero: Player

	func _hero() -> Player:
		return hero

	func _is_on() -> bool:
		return true

	func _living() -> Array[Enemy]:
		var found: Array[Enemy] = []
		for node: Node in room.get_children():
			if node is Enemy and not (node as Enemy).dead:
				found.append(node as Enemy)
		return found

	func _attackers() -> Array[Enemy]:
		return _living().filter(func(enemy: Enemy) -> bool: return enemy.hit_in() < INF)


func _process(delta: float) -> void:
	super(delta)
	if _elapsed == LENGTH:
		print("SONUC: %.1f sn, alinan darbe %d" % [_elapsed / float(FPS), _hurts])
		get_tree().quit()


func _play() -> void:
	var room := (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if (node is Enemy and node is not Kormos) or node is TrainingDummy or node.name == &"StepLow":
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	player.position.x = RUN_X
	var first := room.get_node("Kormos") as Kormos
	var second := room.get_node("Kormos2") as Kormos
	first.position.x = FIRST_X
	second.position.x = SECOND_X
	add_child(room)
	Events.player_health_changed.connect(_on_health_changed)
	for kormos: Kormos in [first, second]:
		kormos.respawns = false
		kormos.state_changed.connect(func(s: Kormos.State) -> void: _stage("    %s %s x %d can %d" % [kormos.name, Kormos.State.keys()[s], kormos.position.x, kormos.hp]))
	_stage("kosu")
	await _leap(&"move_right", THIN_FACE, 36.0)
	await _until(func() -> bool: return player.state == Player.State.CLIMB)
	_stage("tutundu")
	_release(&"jump")
	await _until(func() -> bool: return player.state != Player.State.CLIMB)
	_stage("ustte, kosarak iner")
	await _until(func() -> bool: return not player.is_on_floor())
	await _until(player.is_on_floor)
	_stage("yerde")
	_stage("iki sert Kormos: karsilar, dash atar, aciga vurur")
	_release(&"move_right")
	var robot := Robot.new()
	robot.room = room
	robot.hero = player
	robot.random.seed = SEED
	robot.play_as("usta")
	robot.dash_share = 0.4
	add_child(robot)
	await _until(func() -> bool: return robot._living().is_empty())
	robot.queue_free()
	_release_all()
	_stage("bitti: kosar, ziplar, dash")
	while _elapsed < LENGTH:
		for way: StringName in [&"move_left", &"move_right"]:
			_press(way)
			await _wait(0.4)
			await _tap(&"jump")
			await _wait(0.6)
			await _tap(&"dash")
			await _wait(0.5)
			_release(way)
			await _wait(0.2)


## Vuruş erişiminde ve yüzü dönükse yön tuşuna basmaz: aynı yöne iki kısa basış dash sayılır
func _close_in(kormos: Kormos) -> void:
	var gap := kormos.global_position.x - player.global_position.x
	if absf(gap) > STRIKE_RANGE or signf(gap) != player.facing:
		await super(kormos)
