extends Node
## Yeni Okçu'nun filmi, oyun hızında (deneme odası: scenes/trial/okcu_yeni_trial.tscn). Oyuncu betikle sürülür:
## uzaktan bekler (okçu gezer, görür, koşar), okları üstünden atlar / karşılar, yaklaşır, kombo vurur, okçu ölür,
## ikinci dalgada okçu + sıradan Körmös; sonunda yukarı ve aşağı atış (KURGULANMIŞ: oda tek okçuyla yeniden kurulup
## oyuncu ile okçu basamağa yerleştirilir). Olaylar "OLAY kare ne" diye yazılır.
## tools/film_gizli.ps1 ile çekilir (ayrı kullanıcı klasörü). Sınıf adları yazılmaz: döngüsel derleme sırasına takılır.

const SAFE_MARK := "kut_demo"
const SCENE := "res://scenes/trial/okcu_yeni_trial.tscn"

var _world
var _player
var _archer
var _running: bool = false


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


## Koşu klibinin ne zaman ekranda olduğu (filmde bakılacak kareler)
func _physics_process(_delta: float) -> void:
	var now: bool = is_instance_valid(_archer) and _archer.visual.run_figure.visible
	if now != _running:
		_running = now
		_note("kosu %s: okcu x %.0f, oyuncu x %.0f" % ["basladi" if now else "bitti", _archer.global_position.x if is_instance_valid(_archer) else 0.0, _player.global_position.x])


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
	if _archer == null:
		_note("DURDU: okcu cikmadi")
		get_tree().quit(1)
		return
	_archer.state_changed.connect(_on_state)
	_note("okcu cikti: x %.0f, oyuncu x %.0f" % [_archer.global_position.x, _player.global_position.x])
	await _first_wave()
	await _second_wave()
	_note("son: oyuncu can %d" % _player.health.hp)
	await _angles()
	await _frames(60)
	print("SONUC sure %.1f" % (Engine.get_process_frames() / 60.0))
	get_tree().quit()


func _find_archer():
	if _world == null or _world.fight == null:
		return null
	for e in _world.fight.living():
		if is_instance_valid(e) and e.get_script().get_global_name() == &"KormosArcher":
			return e
	return null


func _on_state(state: int) -> void:
	var names := ["IDLE", "WALK", "DRAW", "LOOSE", "RECOVER", "HURT", "LAND"]
	_note("okcu %s (x %.0f, aci %.0f)" % [names[state], _archer.global_position.x, rad_to_deg(_archer.aim.angle) if _archer.aim else 0.0])


func _first_wave() -> void:
	# Devriye (28 hızda): oyuncu görüşün dışında beklerken filme özel ikinci kamera okçuya bakar
	var follow := get_viewport().get_camera_2d()
	var watch := Camera2D.new()
	watch.zoom = follow.zoom
	watch.position = Vector2(_archer.global_position.x - 40.0, 210.0)
	_world.add_child(watch)
	watch.make_current()
	_note("devriye gorunuyor")
	await _frames(480)
	follow.make_current()
	watch.queue_free()
	# Görüş alanına girer: okçu görür, menzile yürür (koşu klibi)
	await _walk_to(_archer.global_position.x - 230.0, 400)
	await _frames(90)
	# Okların üstünden atlama ve parry
	for i in 3:
		await _until(func() -> bool: return not is_instance_valid(_archer) or _archer.state == 2, 240)
		if i == 1:
			await _until(func() -> bool: return _archer.hit_in() <= 0.25, 120)
			await _jump()
		else:
			await _until(func() -> bool: return _archer.hit_in() <= 0.08, 150)
			await _press(&"parry", 2)
		await _until(func() -> bool: return _archer.state != 2 and _archer.state != 3, 120)
	# Geri çekil: okçu peşinden koşar (koşu klibi)
	_note("geri cekil")
	_player.health.fill()
	# Oyuncu görüşte ama menzil dışında kalacak kadar geri gider: okçu kesintisiz koşar. Kamera okçuyla gider
	await _walk_to(maxf(_archer.global_position.x - 220.0, 60.0), 200)
	var chase := Camera2D.new()
	chase.zoom = follow.zoom
	_world.add_child(chase)
	chase.position = Vector2(_archer.global_position.x - 130.0, 210.0)
	chase.make_current()
	for i in 210:
		var gap: float = _archer.global_position.x - _player.global_position.x
		if gap < 212.0 and _player.global_position.x > 60.0:
			Input.action_press(&"move_left")
		elif gap > 222.0 or _player.global_position.x <= 60.0:
			Input.action_release(&"move_left")
		chase.position = Vector2(_archer.global_position.x - 130.0, 210.0)
		_player.health.fill()
		await get_tree().physics_frame
	Input.action_release(&"move_left")
	follow.make_current()
	chase.queue_free()
	# Önce tek vuruş (irkilme ve savrulma görünsün), sonra kombo
	await _walk_to(_archer.global_position.x - 32.0 * signf(_archer.global_position.x - _player.global_position.x), 200)
	await _face(signf(_archer.global_position.x - _player.global_position.x))
	await _combo(1)
	_note("tek vurus sonrasi okcu can %d" % (_archer.hp if is_instance_valid(_archer) else 0))
	await _frames(30)
	for i in 6:
		if not is_instance_valid(_archer) or _archer.dead:
			break
		await _walk_to(_archer.global_position.x - 50.0 * signf(_archer.global_position.x - _player.global_position.x), 150)
		await _face(signf(_archer.global_position.x - _player.global_position.x))
		await _combo(3)
		if is_instance_valid(_archer):
			_note("kombo sonrasi okcu can %d" % _archer.hp)
	await _until(func() -> bool: return not is_instance_valid(_archer) or _archer.dead, 120)
	_note("okcu oldu" if not is_instance_valid(_archer) or _archer.dead else "okcu olmedi")


func _second_wave() -> void:
	await _until(func() -> bool: return _find_archer() != null and _find_archer() != _archer, 600)
	var second = _find_archer()
	if second == null or second == _archer:
		_note("ikinci dalga okcusu gorulmedi")
		return
	_archer = second
	_archer.state_changed.connect(_on_state)
	_note("ikinci dalga: okcu x %.0f" % _archer.global_position.x)
	for i in 240:
		_player.health.fill()
		await get_tree().physics_frame
	for i in 4:
		if not is_instance_valid(_archer) or _archer.dead:
			break
		_player.health.fill()                    # film ölümle kesilmesin
		await _walk_to(_archer.global_position.x - 40.0 * signf(_archer.global_position.x - _player.global_position.x), 150)
		await _face(signf(_archer.global_position.x - _player.global_position.x))
		await _combo(3)
	await _frames(60)


## ad, oyuncunun ayağı, okçunun ayağı (zemin 288; basamak 224)
func _angles() -> void:
	for part: Array in [["yukari atis", Vector2(320, 224), Vector2(450, 288)], ["asagi atis", Vector2(510, 288), Vector2(640, 224)]]:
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
		_archer.set(&"facing", signf(part[1].x - part[2].x))         # oyuncuya dönük başlasın
		var seen := {}
		var was := -1
		for i in 240:
			_player.health.fill()
			await get_tree().physics_frame
			if _archer.state == 3 and was != 3:
				seen[roundi(rad_to_deg(_archer.aim.angle))] = true
			was = _archer.state
		_note("%s: aci %s" % [part[0], seen.keys()])


func _walk_to(x: float, limit: int = 300) -> void:
	for i in limit:
		var off: float = x - _player.global_position.x
		if absf(off) <= 4.0:
			break
		Input.action_release(&"move_left" if off > 0.0 else &"move_right")
		Input.action_press(&"move_right" if off > 0.0 else &"move_left")
		await _frames(1)
	Input.action_release(&"move_left")
	Input.action_release(&"move_right")


func _face(side: float) -> void:
	if side == 0.0 or _player.facing == side:
		return
	var action: StringName = &"move_right" if side > 0.0 else &"move_left"
	await _press(action, 2)


func _jump() -> void:
	await _press(&"jump", 12)


func _combo(swings: int) -> void:
	for swing in swings:
		await _press(&"attack", 3)
		await _frames(14)


func _press(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await _frames(frames)
	Input.action_release(action)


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
