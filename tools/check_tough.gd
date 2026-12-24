extends "res://tools/demo_gameplay.gd"
## Sert Körmös bozkırın dışında da oyunun kendi hâli mi (pencere açmaz): test odası ve ana oyun. Bozkırınki check_feel'de.
## godot --headless --fixed-fps 60 --path . res://tools/check_tough.tscn   (APPDATA yolunda kut_demo olmalı)

const TEST_ROOM := "res://scenes/test_room.tscn"
const KORMOS := "res://scenes/kormos.tscn"
const TOUGH := "res://data/enemies/kormos_tough.tres"
const LEVEL := "Room2"

var pack: ToughPack
var tough: ToughRules
var home: Node                                ## Düşmanların eklendiği düğüm
var spot: Vector2                             ## Üstü açık, düz zemin
var passed := 0
var failed := 0
var clock := 0.0


func _play() -> void:
	tough = load(TOUGH) as ToughRules
	print("--- test odası ---")
	var room := (load(TEST_ROOM) as PackedScene).instantiate()
	add_child(room)
	player = room.get_node("Player") as Player
	pack = room.get_node("ToughPack") as ToughPack
	home = room
	spot = Vector2(470.0, 238.0)
	await _frames(10)
	await _check_world(room)
	room.free()
	print("--- ana oyun ---")
	Meta.flags = {"intro_seen": true, "forest_spirit_met": true}
	game = (load(GAME) as PackedScene).instantiate() as GameWorld
	add_child(game)
	player = game.player
	pack = game.tough_pack
	for i in game.loader.level_count():
		if game.loader.level_id(i).begins_with(LEVEL):
			game.load_level(i)
	await _frames(10)
	var first := _enemies().filter(func(enemy: Enemy) -> bool: return enemy is Kormos)[0] as Kormos
	home = first.get_parent()
	spot = Vector2(FIGHT_X, first.global_position.y)
	await _check_world(game)
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


func _physics_process(delta: float) -> void:
	clock += delta


func _check(label: String, ok: bool, value: Variant = "") -> void:
	passed += int(ok)
	failed += int(not ok)
	print("%s  %s  %s" % ["gecti" if ok else "KALDI", label, value])


func _enemies() -> Array[Enemy]:
	var found: Array[Enemy] = []
	for node: Node in get_tree().root.find_children("*", "", true, false):
		if node is Enemy and not node.is_queued_for_deletion():
			found.append(node as Enemy)
	return found


func _within(condition: Callable, limit: int) -> bool:
	for i in limit:
		if condition.call():
			return true
		await _frames(1)
	return condition.call()


## Oyuncu yerinde, dokunulmaz; yanında yalnız bu uzaklıklardaki Körmösler (artı: sağında). Herkes dinlenmiş, kendiliğinden vurmaz
func _pack_of(gaps: Array[float]) -> Array[Kormos]:
	_release_all()
	for enemy: Enemy in _enemies():
		enemy.queue_free()
	await _frames(2)
	pack._start_over()
	pack.friends._rest = 0.0
	player.place_at(spot)
	player.state = Player.State.MOVE
	player.health.fill()
	player._iframe_timer = 99.0
	var found: Array[Kormos] = []
	for gap: float in gaps:
		var kormos := (load(KORMOS) as PackedScene).instantiate() as Kormos
		kormos.position = spot + Vector2(gap, 0.0)
		home.add_child(kormos)
		found.append(kormos)
	await _frames(3)
	for kormos: Kormos in found:
		kormos.global_position.x = spot.x + gaps[found.find(kormos)]
		kormos._enter(Kormos.State.IDLE)
		kormos._cooldown = 9.0
	pack.queue._since_hit = INF
	await _frames(1)
	return found


func _hit(kormos: Kormos, knockback: float = 30.0, crushing: bool = false) -> void:
	var blow := HitData.create(1, signf(kormos.global_position.x - player.global_position.x), knockback, 0.0)
	blow.crushing = crushing
	kormos.hurtbox.receive_hit(blow)


func _check_world(world: Node) -> void:
	await _check_default(world)
	await _check_answer()
	await _check_axe()
	await _check_friend()
	await _check_turns()
	await _check_boar()
	await _check_way_back()


func _check_default(world: Node) -> void:
	var one := (await _pack_of([30.0] as Array[float]))[0]
	_check("kendiliginden sert", tough.is_on and one.tough == tough and pack.rules.tough == tough)
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = KEY_8
		event.physical_keycode = KEY_8
		event.pressed = down
		Input.parse_input_event(event)
		await _frames(2)
	_check("8 tusu bir sey yapmaz", tough.is_on and one.tough == tough)
	var texts := world.find_children("*", "Label", true, false).map(func(label: Label) -> String: return label.text)
	_check("ekranda yazisi yok", texts.all(func(text: String) -> bool: return not text.contains("[8]") and not text.to_lower().contains("sert")), texts.size())


func _check_answer() -> void:
	var one := (await _pack_of([30.0] as Array[float]))[0]
	_hit(one)
	await _frames(2)
	_check("vurulan baltasini kaldirir, %.2f sn'de iner" % tough.answer_time, one.state == Kormos.State.RAISE and one.is_answering and absf(one.hit_in() - tough.answer_time) < 0.04, one.hit_in())
	player._iframe_timer = 0.0
	var hp := player.health.hp
	var began := clock
	await _within(func() -> bool: return player.health.hp < hp, 60)
	_check("  karsilanmazsa can gider", player.health.hp == hp - 1 and absf(clock - began - tough.answer_time) < 0.05, "%.3f" % (clock - began))
	await _within(func() -> bool: return one.state == Kormos.State.STUCK, 30)
	began = clock
	await _within(func() -> bool: return one.state < Kormos.State.RAISE, 90)
	_check("  balta yerde %.2f sn kalir" % (tough.stuck_time + tough.pull_time), absf(clock - began - tough.stuck_time - tough.pull_time) < 0.04, "%.3f" % (clock - began))


func _check_axe() -> void:
	for crushing: bool in [false, true]:
		var one := (await _pack_of([30.0] as Array[float]))[0]
		one._cooldown = 0.0
		await _within(func() -> bool: return one.state == Kormos.State.RAISE, 30)
		var raised := one.state == Kormos.State.RAISE
		_hit(one, 190.0, crushing)
		await _frames(1)
		_check("kalkmis baltayi %s" % ("agir vurus dusurur" if crushing else "kombo durdurmaz"), raised and (one.state == Kormos.State.STAGGER) == crushing, Kormos.State.keys()[one.state])


func _check_friend() -> void:
	var two := await _pack_of([30.0, 90.0] as Array[float])
	_hit(two[0])
	_check("vurulanin arkadasi secilir, sirayi alir", pack.friends.runner == two[1] and pack.queue.first == two[1])
	var from := two[1].global_position.x
	await _within(func() -> bool: return pack.friends.is_running(), 60)
	var began := clock
	from = two[1].global_position.x
	await _frames(12)
	var speed := (from - two[1].global_position.x) / (clock - began)
	var walk := (two[1].stats as KormosStats).walk_speed
	_check("  kosar", speed > walk * 1.2, "%.0f, yuruyus %.0f" % [speed, walk])
	two = await _pack_of([30.0, 90.0] as Array[float])
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(8.0, 80.0)
	wall.add_child(shape)
	wall.position = spot + Vector2(60.0, -40.0)
	home.add_child(wall)
	await _frames(2)
	_hit(two[0])
	_check("  yolu kapali arkadas cagrilmaz", pack.friends.runner == null)
	wall.free()


## Dört Körmös, oyuncu dokunulmaz: 12 sn boyunca aynı anda kaç balta kalkar, iki isabet arası en az kaç sn
func _check_turns() -> void:
	for hp: int in [5, 1]:
		var four := await _pack_of([30.0, -30.0, 40.0, -40.0] as Array[float])
		player.health.hp = hp
		await _frames(2)
		var most := 0
		var strikes: Array[float] = []
		var was: Dictionary[Kormos, Kormos.State] = {}
		for i in 12 * FPS:
			for kormos: Kormos in four:
				kormos._cooldown = minf(kormos._cooldown, 0.0)
				if kormos.state == Kormos.State.STRIKE and was.get(kormos) != Kormos.State.STRIKE:
					strikes.append(clock)
				was[kormos] = kormos.state
			most = maxi(most, pack.queue.attackers().size())
			await _frames(1)
		var least := INF
		for i in range(1, strikes.size()):
			least = minf(least, strikes[i] - strikes[i - 1])
		var limit := tough.tuned_attackers(pack.tempo, hp)
		var gap := tough.tuned_gap(pack.tempo, hp)
		_check("can %d, dort Kormos: ayni anda en cok %d balta, isabet arasi en az %.2f sn" % [hp, limit, gap], strikes.size() >= 4 and most <= limit and most >= mini(limit, 2) and least > gap - 0.035, "%d, %.2f, %d isabet" % [most, least, strikes.size()])


func _check_boar() -> void:
	await _pack_of([30.0] as Array[float])
	var boar := (load("res://scenes/boar.tscn") as PackedScene).instantiate() as Boar
	boar.position = spot + Vector2(-90.0, 0.0)
	home.add_child(boar)
	await _frames(5)
	_check("domuz siraya girmez", not boar.attack_gate.is_valid() and not boar in pack.queue.living() and pack.queue.living().size() == 1, pack.queue.living().size())


## Tek satır: is_on = false eski yumuşak hâl
func _check_way_back() -> void:
	tough.is_on = false
	var two := await _pack_of([30.0, -60.0] as Array[float])
	_hit(two[0])
	await _frames(3)
	_check("is_on kapaninca: vurulan karsilik vermez, arkadasi gelmez, sira beklenmez", two[0].tough == null and two[0].state != Kormos.State.RAISE and pack.friends.runner == null and pack.queue.may_attack(two[0], 0.6) and two[0].attack_gate.call(two[0], 0.0))
	two[0]._cooldown = 0.0
	await _within(func() -> bool: return two[0].state == Kormos.State.RAISE, 40)
	var raised := two[0].state == Kormos.State.RAISE
	_hit(two[0], 190.0)
	await _frames(1)
	_check("  kombo kalkmis baltayi yine dusurur", raised and two[0].state == Kormos.State.STAGGER, Kormos.State.keys()[two[0].state])
	tough.is_on = true
