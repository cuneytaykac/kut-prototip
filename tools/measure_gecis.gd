extends "res://tools/measure_road.gd"
## Yeni baltalıya geçişin önce/sonra ölçümü, pencere açmaz: ana oyunun yolundaki dövüşlü oda, sıradan ve acemi oynatıcıyla, oda başına
## birkaç tohumla baştan çıkışa oynanır: oda süresi, alınan can, ölüm. Tanıtım dövüşü olan odanın ilk koşu hâli ayrı istenir (oda adı + "@ilk").
## Kullanıcının kaydına yazmasın diye AYRI bir kullanıcı klasörüyle çalıştırılır.
## godot --headless --fixed-fps 60 --path . res://tools/measure_gecis.tscn -- <yeni|eski (can)> <tohum sayısı> <oda[@ilk]> ...
## Satır: "GECIS can oda oynatici tohum sonuc sure kayip"

const FIRST_MARK := "@ilk"
const KINDS: Array[String] = ["siradan", "acemi"]
const FIRST_SEED := 300

var _lost := 0
var _hp := 0


func _run() -> void:
	reparent(get_tree().root)
	get_tree().current_scene = null
	var asked := OS.get_cmdline_user_args()
	var sturdy: bool = asked[0] == "yeni"
	for name: String in Array(asked).slice(2):
		for kind: String in KINDS:
			for i in int(asked[1]):
				var result: Array = await _play_room(name.trim_suffix(FIRST_MARK), kind, FIRST_SEED + i, name.ends_with(FIRST_MARK), sturdy)
				print("GECIS %s %s %s %d %s %.2f %d" % [asked[0], name, kind, FIRST_SEED + i, result[0], result[1], result[2]])
	print("SONUC: olcum bitti")
	get_tree().quit()


func _on_health(hp: int, _max_hp: int) -> void:
	_lost += maxi(_hp - hp, 0)
	_hp = hp


## [sonuç (cikti, oldu, takildi, sure), süre (sn), alınan can]
func _play_room(level: String, kind: String, run_seed: int, first: bool, sturdy: bool) -> Array:
	seed(run_seed)
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file(SCENE)
	await _frames(2)
	while not get_tree().current_scene is SteppeTrial:
		await _frames(1)
	world = get_tree().current_scene as SteppeTrial
	await _frames(5)
	world.is_sturdy = sturdy
	world.chain.passed.clear()
	world.chain.teaching = first
	world.loader.run_seed = run_seed
	world.chain.deal(run_seed)
	world.load_room.call_deferred(world.chain.level_named(level))
	await _frames(3)
	var player := world.player
	var room := world.current_index
	_hp = player.health.hp
	_lost = 0
	player.health.changed.connect(_on_health)
	_set_robot(level, kind, run_seed, false)
	var ticks := 0
	var result := "sure"
	var last_spot := player.global_position
	var still := 0
	while ticks < int(LIMIT * 60.0):
		await _frames(1)
		ticks += 1
		if not is_instance_valid(world) or not get_tree().current_scene is SteppeTrial or player.state == Player.State.DEAD:
			result = "oldu"
			break
		if world.current_index != room:
			result = "cikti"
			break
		if ticks % 60 == 0:
			still = still + 1 if player.global_position.distance_to(last_spot) < 6.0 else 0
			last_spot = player.global_position
			if still >= int(STUCK):
				result = "takildi"
				break
	robot.let_go()
	robot.queue_free()
	if result == "oldu":
		while not get_tree().current_scene is HomeFireside:
			await _frames(1)
	await _frames(6)
	return [result, ticks / 60.0, _lost]
