extends "res://tools/measure_road.gd"
## Düşman canı denemesinin ölçümü, pencere açmaz: sıradan oynatıcı ANA OYUNU (kul_bozkiri.tscn, baştan takılı ateş Damgasıyla) karışık
## yolda baştan bitiş ekranına oynar. Her düşman için ölmeden tamamladığı hamle (balta indi, ok çıktı), ilk isabetten ölüme süre ve
## dövüşe girişinden ölümüne süre; her oda için kaybedilen can ve süre; her koşu için sonuç.
## Kullanıcının kaydına yazmasın diye AYRI bir kullanıcı klasörüyle çalıştırılır (ustalık ve demir kayda yazılır).
## godot --headless --fixed-fps 60 --path . res://tools/measure_health.tscn -- <eski|yeni> <ustalık 0|1> <hizli|daha> <ilk tohum> <koşu sayısı>

const GAME := "res://scenes/kul_bozkiri.tscn"
const TEMPOS := {"hizli": 0, "daha": 1}

var _lost := 0
var _hp := 0


func _run() -> void:
	reparent(get_tree().root)
	get_tree().current_scene = null
	var asked := OS.get_cmdline_user_args()
	var label := "%s %s %s" % [asked[0], asked[1], asked[2]]
	Meta.set_mastery(int(asked[1]))
	for i in int(asked[4]):
		await _one_run(label, int(asked[3]) + i, asked[0] == "yeni", TEMPOS[asked[2]])
	print("SONUC: olcum bitti")
	get_tree().quit()


func _on_health(hp: int, _max_hp: int) -> void:
	_lost += maxi(_hp - hp, 0)
	_hp = hp


func _one_run(label: String, run_seed: int, sturdy: bool, tempo: int) -> void:
	seed(run_seed)
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file(GAME)
	await _frames(2)
	while not get_tree().current_scene is SteppeTrial:
		await _frames(1)
	world = get_tree().current_scene as SteppeTrial
	await _frames(5)
	var game := world.get_node(^"Game") as SteppeGame
	world.is_sturdy = sturdy
	world.tempo_index = tempo
	world.chain.passed.clear()
	world.chain.teaching = false
	world.loader.run_seed = run_seed
	world.chain.deal(run_seed)
	world.load_room.call_deferred(world.first_room())
	await _frames(3)
	var player := world.player
	_hp = player.health.hp
	player.health.changed.connect(_on_health)
	var result := "bitti"
	var total := 0
	var deaths_at := ""
	while result == "bitti" and not game.end_screen.is_open():
		var room := world.current_index
		var level := world.loader.level_id(room)
		_set_robot(level, "siradan", run_seed, true)
		_lost = 0
		var ticks := 0
		var still := 0
		var last_spot := player.global_position
		var foes: Dictionary[int, Dictionary] = {}
		while world.current_index == room and not game.end_screen.is_open():
			await _frames(1)
			ticks += 1
			if not is_instance_valid(world) or not get_tree().current_scene is SteppeTrial or player.state == Player.State.DEAD:
				result = "oldu"
				deaths_at = level
				break
			_watch(foes, ticks)
			if ticks > int(LIMIT * 60.0):
				result = "sure"
				deaths_at = level
				break
			if ticks % 60 == 0:
				still = still + 1 if player.global_position.distance_to(last_spot) < 6.0 else 0
				last_spot = player.global_position
				if still >= int(STUCK):
					result = "takildi"
					deaths_at = level
					break
		total += ticks
		for foe: Dictionary in foes.values():
			var died: int = foe["died"]
			print("DUSMAN %s | %d | %s | %s | hamle %d | oldu %d | temas %.2f | omur %.2f" % [label, run_seed, level, foe["kind"], foe["attacks"], int(died >= 0),
					(died - foe["hit"]) / 60.0 if died >= 0 and foe["hit"] >= 0 else -1.0, (died - foe["born"]) / 60.0 if died >= 0 else -1.0])
		print("ODA %s | %d | %s | dovus %d | kayip %d | sure %.1f" % [label, run_seed, level, int(not foes.is_empty()), _lost, ticks / 60.0])
		robot.let_go()
		robot.queue_free()
		await _frames(6)
	print("KOSU %s | %d | %s | %s | sure %.1f | can %d" % [label, run_seed, result, deaths_at, total / 60.0, player.health.hp if result != "oldu" and is_instance_valid(player) else 0])
	if result == "oldu":
		while not get_tree().current_scene is HomeFireside:
			await _frames(1)
	get_tree().paused = false
	await _frames(6)


## Dövüşteki her düşman: hamlesi (balta indi / ok çıktı), ilk isabet, ölüm
func _watch(foes: Dictionary[int, Dictionary], tick: int) -> void:
	if world.fight == null:
		return
	for enemy: Enemy in world.fight.living():
		var id := enemy.get_instance_id()
		if not foes.has(id):
			var kind := "BasKormos" if enemy is KormosChief else "Okcu" if enemy is KormosArcher else "Kormos" if enemy is Kormos else "Domuz"
			foes[id] = {"enemy": enemy, "kind": kind, "born": tick, "hit": -1, "died": -1, "attacks": 0, "state": -1}
	for foe: Dictionary in foes.values():
		if foe["died"] >= 0:
			continue
		var held: Variant = foe["enemy"]
		if not is_instance_valid(held):
			foe["died"] = tick
			continue
		var enemy := held as Enemy
		if foe["hit"] < 0 and enemy.hp < enemy.max_hp:
			foe["hit"] = tick
		var state: Variant = enemy.get(&"state")
		if state != null and state != foe["state"]:
			if enemy is Kormos and state == Kormos.State.STRIKE or enemy is KormosArcher and state == KormosArcher.State.LOOSE:
				foe["attacks"] += 1
			foe["state"] = state
		if enemy.dead:
			foe["died"] = tick
