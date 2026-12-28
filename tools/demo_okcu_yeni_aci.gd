extends Node
## Yeni Okçu'nun yukarı ve aşağı nişanı, kısa film. KURGULANMIŞ: oyuncu ile okçu odanın basamak ve çıkıntılarına
## betikle yerleştirilir (bot oraya kendi çıkamıyor); nişan, ok ve çizim oyunun kendisi.
## tools/film_gizli.ps1 ile çekilir (ayrı kullanıcı klasörü). Sınıf adları yazılmaz: döngüsel derleme sırasına takılır.

const SAFE_MARK := "kut_demo"
const SCENE := "res://scenes/trial/okcu_yeni_trial.tscn"

var _world
var _player
var _archer
var _states: Array[String] = []


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _play() -> void:
	seed(7)
	reparent(get_tree().root)
	get_tree().current_scene = null
	get_tree().change_scene_to_file(SCENE)
	await _until(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.get("fight") != null, 240)
	_world = get_tree().current_scene
	_player = _world.player
	var hud = _world.get_node_or_null(^"HUDLayer/TrialSwitch")
	if hud:
		hud.visible = false
	await _until(func() -> bool: return _find_archer() != null, 300)
	_archer = _find_archer()
	# ad, oyuncunun ayağı, okçunun ayağı (zemin 288; basamak 224; çıkıntı 128)
	# OKCU_DIK=1: yalnız yukarı atış, üç yükseklik (KURGU)
	var cases: Array = [["yukari, basamak", Vector2(320, 224), Vector2(450, 288)], ["asagi, basamak", Vector2(510, 288), Vector2(640, 224)]]
	var steep := OS.get_environment("OKCU_DIK") == "1"
	if steep:
		# KURGU: okçu uyanık başlar, oyuncu bu film için konan küçük bir basamakta durur (odanın kendi basamakları oku keser)
		cases = [["yukari 1", Vector2(470, 250), Vector2(560, 288)], ["yukari 2", Vector2(480, 212), Vector2(560, 288)],
				["yukari 3", Vector2(480, 212), Vector2(532, 288)]]
	for part: Array in cases:
		# Oda her yerleşimde tek okçuyla yeniden kurulur: önceki sahnenin hafızası kalmaz
		var wave = load("res://scripts/data/fight_wave.gd").new()
		wave.enemies.append(load("res://scenes/okcu_yeni.tscn"))
		wave.spots = PackedVector2Array([part[2]])
		var waves: Array = _world.fights[_world.fights.keys()[0]].waves
		waves.clear()
		waves.append(wave)
		_world.load_room(_world.loader.levels.size() - 1)
		await _frames(2)
		_archer = _find_archer()
		_archer.position = part[2]
		_player.place_at(part[1])
		var floor_under: Node = _step_under(part[1]) if steep else null
		_archer.set(&"facing", signf(part[1].x - part[2].x))         # oyuncuya dönük başlasın
		if steep:
			_archer.awareness.stay_alert()
		var seen := {}
		var shots := 0
		var was := -1
		for i in (150 if steep else 260):
			_player.health.fill()
			await get_tree().physics_frame
			if _archer.state == 3 and was != 3:
				shots += 1
				seen[roundi(rad_to_deg(_archer.aim.angle))] = true
			was = _archer.state
		_note("%s: %d ok, aci %s, okcu (%.0f, %.0f)" % [part[0], shots, seen.keys(), _archer.global_position.x, _archer.global_position.y])
		if floor_under:
			floor_under.free()
	print("SONUC sure %.1f" % (Engine.get_process_frames() / 60.0))
	get_tree().quit()


## Oyuncunun ayağının altına dar bir basamak (üstten basılır)
func _step_under(at: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = at + Vector2(0, 3)
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(16, 6)
	shape.one_way_collision = true
	body.add_child(shape)
	var look := Polygon2D.new()
	look.polygon = PackedVector2Array([Vector2(-10, -3), Vector2(10, -3), Vector2(8, 4), Vector2(-8, 4)])
	look.color = Color(0.32, 0.24, 0.18)
	body.add_child(look)
	_world.add_child(body)
	return body


func _find_archer():
	if _world == null or _world.fight == null:
		return null
	for e in _world.fight.living():
		if is_instance_valid(e) and e.get_script().get_global_name() == &"KormosArcher":
			return e
	return null


func _note(what: String) -> void:
	print("OLAY %d %s" % [Engine.get_process_frames(), what])


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _until(condition: Callable, limit: int) -> bool:
	for i in limit:
		if condition.call():
			return true
		await get_tree().physics_frame
	return condition.call()
