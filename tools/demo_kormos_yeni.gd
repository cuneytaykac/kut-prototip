extends Node
## Yeni baltalı Körmös'ün filmi, oyun hızında (deneme odası: scenes/trial/kormos_yeni_trial.tscn). Oyuncu yalnız tuşlarla sürülür
## (hiçbir düşman kurulmaz, taşınmaz): 1) tek baltalı: devriyede gözü karanlık, fark edince yanar; savunur, vuruş seker, karşılık
## baltası parry'lenir, sendelerken biter;
## 2) iki baltalı: savunana basılı tutup ağır vuruş (seker, sonra kırar), ötekinin baltası parry; 3) okçu + baltalı: önce okçu,
## son baltalıda ağır çekim ve zırhın dağılması. Olaylar "OLAY kare ne" diye yazılır. tools/film_gizli.ps1 ile çekilir.

const SAFE_MARK := "kut_demo"
const SCENE := "res://scenes/trial/kormos_yeni_trial.tscn"
const REACH := 29.0                          ## Kılıcın rahat değdiği uzaklık
const WARN := 0.1                            ## İsabete bu kadar kala Q

var _world
var _player
var _tick := 0
var _bounced := 0
var _parried := 0


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _physics_process(_delta: float) -> void:
	_tick += 1


func _note(text: String) -> void:
	print("OLAY %d %s" % [Engine.get_process_frames(), text])


func _play() -> void:
	seed(7)
	reparent(get_tree().root)
	get_tree().current_scene = null
	get_tree().change_scene_to_file(SCENE)
	await _until(func() -> bool: return get_tree().current_scene != null and get_tree().current_scene.get("fight") != null, 240)
	_world = get_tree().current_scene
	_player = _world.player
	_player.combat.hit_turned.connect(func(_hit) -> void: _bounced += 1; _note("SEKTI"))
	_player.parry.clashed.connect(func(_at, _facing, _feel) -> void: _parried += 1; _note("PARRY"))
	await _first_wave()
	await _second_wave()
	await _third_wave()
	await _frames(175)
	_note("son: can %d, seken %d, parry %d" % [_player.health.hp, _bounced, _parried])
	print("SONUC sure %.1f" % (Engine.get_process_frames() / 60.0))
	get_tree().quit()


# ---------------- Dalgalar ----------------

func _first_wave() -> void:
	await _until(func() -> bool: return _axes().size() == 1, 300)
	var foe = _axes()[0]
	_note("1. dalga: tek baltali x %.0f, oyuncu x %.0f" % [foe.global_position.x, _player.global_position.x])
	foe.awareness.startled.connect(func() -> void: _note("FARK ETTI, ara %.0f" % _gap(foe)))
	foe.get_node(^"Sounds").sounds[&"savunma_kur"].played.connect(func(_v: int, _p: float, _l: float) -> void: _note("ses savunma_kur"))
	# Görüşün dışında durup devriyesine bakar, sonra yaklaşır; fark edilince durur, o koşup gelir ve savunmaya geçer
	await _until(func() -> bool: _go(1.0); return _player.global_position.x >= 375.0, 600)
	_go(0.0)
	await _frames(170)
	_note("devriye, goz %.2f" % foe.get_node(^"Visual").eye_level())
	await _until(func() -> bool:
		var calm: bool = foe.awareness.state == EnemyAwareness.State.PATROL
		_go(1.0 if calm and _gap(foe) > 165.0 else 0.0)
		return not calm, 420)
	_go(0.0)
	await _until(func() -> bool: return foe.guard.in_stance(), 240)
	_note("savunmaya gecti, ara %.0f" % _gap(foe))
	await _close_in(foe)
	await _until(func() -> bool: return foe.guard.is_guarding(), 30)
	await _frames(20)
	_face(foe)
	_tap(&"attack")
	await _until(func() -> bool: return foe.guard.is_countering, 30)
	_note("karsilik baltasi kalkti")
	await _until(func() -> bool: return foe.hit_in() <= WARN, 90)
	_face(foe)
	_tap(&"parry")
	await _until(func() -> bool: return foe.state == foe.State.STAGGER, 40)
	_note("sendeledi, can %d" % foe.hp)
	await _frames(34)
	await _finish_off(foe)
	_note("1. baltali oldu")


func _second_wave() -> void:
	await _until(func() -> bool: return _axes().size() == 2 and _world.fight.coming() == 0 and _axes().all(func(e) -> bool: return e.falling_in == INF), 400)
	_note("2. dalga: iki baltali")
	await _frames(20)
	var keeper = null
	await _until(func() -> bool:
		_dodge()
		return _axes().any(func(e) -> bool: return e.guard.is_guarding()), 420)
	for enemy in _axes():
		if enemy.guard.is_guarding():
			keeper = enemy
	if keeper:
		_note("savunan var, ara %.0f" % _gap(keeper))
		await _close_in(keeper)
		_face(keeper)
		_go(0.0)
		await _frames(2)
		Input.action_press(&"attack")
		_note("tus basili (agir vurus)")
		await _until(func() -> bool: return keeper.dead or not keeper.guard.has_iron(), 90)
		Input.action_release(&"attack")
		_note("savunma kirildi %s, can %d" % [not keeper.guard.has_iron(), keeper.hp])
		await _frames(30)
		await _finish_off(keeper)
		_note("savunan oldu")
	for enemy in _axes():
		await _parry_and_kill(enemy)


func _third_wave() -> void:
	await _until(func() -> bool: return _living().size() == 2 and _world.fight.coming() == 0 and _living().all(func(e) -> bool: return e.falling_in == INF), 400)
	_note("3. dalga: okcu + baltali")
	await _frames(15)
	for enemy in _living():
		if enemy.get_script().get_global_name() == &"KormosArcher":
			await _finish_off(enemy)
			_note("okcu oldu")
	if not _axes().is_empty():
		await _finish_off(_axes()[0])
		_note("SON baltali oldu")


# ---------------- Oyuncunun yapabildikleri ----------------

func _living() -> Array:
	return _world.fight.living() if _world.fight else []


func _axes() -> Array:
	return _living().filter(func(e) -> bool: return e.get_script().get_global_name() == &"KormosYeni")


func _gap(foe) -> float:
	return absf(foe.global_position.x - _player.global_position.x)


func _go(direction: float) -> void:
	for action: StringName in [&"move_left", &"move_right"]:
		var wanted := direction != 0.0 and (action == &"move_right") == (direction > 0.0)
		if wanted and not Input.is_action_pressed(action):
			Input.action_press(action)
		elif not wanted:
			Input.action_release(action)


## Ona doğru bakar (tek karelik yön basışı)
func _face(foe) -> void:
	var side := signf(foe.global_position.x - _player.global_position.x)
	if _player.facing != side:
		_go(side)


func _tap(action: StringName) -> void:
	Input.action_press(action)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(action)


## Gelen balta ya da ok varsa Q; true: bu kare savunmada
func _dodge() -> bool:
	for enemy in _living():
		if enemy.falling_in == INF and enemy.hit_in() <= WARN and absf(enemy.global_position.x - _player.global_position.x) < (56.0 if enemy.get_script().get_global_name() != &"KormosArcher" else 400.0):
			_face(enemy)
			if not Input.is_action_pressed(&"parry"):
				_tap(&"parry")
			return true
	return false


func _close_in(foe) -> void:
	await _until(func() -> bool:
		if _dodge():
			return false
		var side := signf(foe.global_position.x - _player.global_position.x)
		if _gap(foe) > REACH:
			_go(side)
			return false
		_go(0.0)
		return true, 240)


## Kombo ile bitirir; gelen darbeyi karşılar
func _finish_off(foe) -> void:
	var wait := 0
	for i in 900:
		if not is_instance_valid(foe) or foe.dead:
			break
		await get_tree().physics_frame
		wait -= 1
		if not is_instance_valid(foe) or foe.dead or _dodge():
			continue
		var side := signf(foe.global_position.x - _player.global_position.x)
		if _gap(foe) > REACH:
			_go(side)
			if _player.is_on_wall() and _player.is_on_floor():
				_tap(&"jump")
			continue
		_go(side if _player.facing != side else 0.0)
		if wait <= 0:
			wait = 11
			_tap(&"attack")
	_go(0.0)


## Baltasını kaldırmasını bekler, parry'ler, sonra bitirir
func _parry_and_kill(foe) -> void:
	if not is_instance_valid(foe) or foe.dead:
		return
	for i in 420:
		await get_tree().physics_frame
		if foe.dead or foe.state == foe.State.STAGGER:
			break
		if _dodge():
			continue
		var side := signf(foe.global_position.x - _player.global_position.x)
		if _gap(foe) > 34.0:
			_go(side)
		else:
			_go(side if _player.facing != side else 0.0)
	_go(0.0)
	await _frames(20)
	await _finish_off(foe)
	_note("oteki de oldu")


func _until(condition: Callable, limit: int) -> void:
	for i in limit:
		if condition.call():
			return
		await get_tree().physics_frame


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame
