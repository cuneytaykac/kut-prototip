extends Node
## Bozkır denemesi, sert düşman: aynı dövüş eski yumuşak hâliyle (veride kapatılarak) ve oyunun kendi hâliyle; sonra vurulanın arkadaşı atılır; tek Körmös'le
## savunmadan kesen, Q ile karşılayan ve baltayı ağır vuruşla kıran. Yaklaşık 22 sn, sesli. Kuralı hepsinde aynı: keser; balta inmeye yakınsa ilkini karşılar, sonrakilerden dash'le geçer.
## tools/film_gizli.ps1 ile çekilir.

enum Guard { NONE, PARRY, HEAVY }

const START := 470.0
const OPEN := 570.0                          ## Solunda koşacak düz yer olan
const FLOOR := 240.0
const REACH := 32.0
const DIVE := 105.0                          ## Bu uzaklıktan dash'le girer
const LIMIT := 420                           ## Bir geçiş en çok bu kadar sürer (kare)
const THREAT := 0.13                         ## Baltanın inmesine bu kadar kala savunur (sn)

var _world: SteppeTrial
var _player: Player
var _title := Label.new()
var _parries: int = 0
var _met: int = 0                            ## Gerçekten karşılanan balta
var _busy: int = 0                           ## Bu kareye dek yeni savunmaya basmaz


func _ready() -> void:
	if not OS.get_user_data_dir().contains("kut_demo"):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _play() -> void:
	seed(7)
	_world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(_world)
	_player = _world.player
	_player.parry.clashed.connect(func(_contact: Vector2, _facing: float, _feel: ParrySettings) -> void: _met += 1)
	_title.position = Vector2(110.0, 20.0)
	_title.add_theme_font_size_override(&"font_size", 20)
	_title.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.08))
	_title.add_theme_constant_override(&"outline_size", 6)
	_world.get_node(^"HUDLayer").add_child(_title)
	await _run_all()
	print("SONUC bitti ", _seconds())
	get_tree().quit()


func _run_all() -> void:
	_world.tweaks.rules.tough.is_on = false
	await _fight("ESKİ: yumuşak düşman")
	_world.tweaks.rules.tough.is_on = true
	await _fight("OYUNUN KENDİ HÂLİ: sert düşman")
	await _duel("Vurulanın arkadaşı atılır", Guard.PARRY, -115.0)
	await _duel("Savunmazsa: balta iner", Guard.NONE)
	await _duel("Q ile: komboya devam", Guard.PARRY)
	await _duel("Ağır vuruş: balta düşer", Guard.HEAVY)


func _fight(title: String) -> void:
	_title.text = title
	_world.load_room(0)
	_world.fight.set_physics_process(false)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	_player.health.fill()
	_player.place_at(Vector2(START, FLOOR))
	_player.facing = 1.0
	_parries = 0
	_busy = 0
	var all: Array[Kormos] = [_enter(75.0), _enter(-115.0), _enter(160.0)]
	await _wait(3)
	for kormos: Kormos in all:
		kormos._cooldown = 1.2
	print("AN basladi ", _seconds())
	for i in LIMIT:
		var living := all.filter(func(one: Variant) -> bool: return is_instance_valid(one) and not (one as Kormos).dead)
		if living.is_empty():
			break
		_act(living, i)
		await _wait(1)
	_let_go()
	print("AN bitti ", _seconds(), " can ", _player.health.hp, " parry ", _parries, " tuttu ", _met)
	await _wait(50)


func _enter(gap: float) -> Kormos:
	var kormos := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	kormos.stats = _world.fight._tempo.tuned(kormos.stats)
	_world.fight._power.prepare(kormos)
	kormos.attack_gate = _world.fight._may_attack
	kormos.position = Vector2(START + gap, FLOOR)
	_world.fight._admit(kormos)
	return kormos


func _act(living: Array, tick: int) -> void:
	_let_go()
	var here := _player.global_position.x
	var target: Kormos = living[0]
	for kormos: Kormos in living:
		var gap := absf(kormos.global_position.x - here)
		if kormos.hit_in() <= THREAT and gap < 46.0 and tick > _busy and _player.state != Player.State.DASH and not _player.parry.blocks_attack():
			_busy = tick + 14
			print("AN savundu %.2f %s" % [_seconds(), "karsilik" if kormos.is_answering else "olagan"])
			if _parries == 0 or not _player.dash.is_full():
				_parries += 1
				Input.action_press(&"parry")
			else:
				_face(signf(kormos.global_position.x - here))
				Input.action_press(&"dash")
			return
		if gap < absf(target.global_position.x - here):
			target = kormos
	var away := target.global_position.x - here
	if absf(away) > REACH or signf(away) != _player.facing:
		_face(signf(away))
		if absf(away) < DIVE and signf(away) == _player.facing and target.hit_in() == INF and _player.state == Player.State.MOVE and _player.dash.is_full():
			Input.action_press(&"dash")
	elif tick % 4 == 0:
		Input.action_press(&"attack")


func _face(side: float) -> void:
	Input.action_press(&"move_right" if side > 0.0 else &"move_left")


func _let_go() -> void:
	for action: StringName in [&"attack", &"dash", &"parry", &"move_left", &"move_right"]:
		Input.action_release(action)


func _seconds() -> float:
	return Engine.get_process_frames() / 60.0


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


## friend: arkadaşının uzaklığı; 0: yalnız
func _duel(title: String, guard: Guard, friend: float = 0.0) -> void:
	_title.text = title
	_world.load_room(0)
	_world.fight.set_physics_process(false)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	_player.health.fill()
	_player.place_at(Vector2(START, FLOOR))
	_player.facing = 1.0
	var shift := OPEN - START if friend != 0.0 else 0.0
	_player.global_position.x += shift
	var kormos := _enter(shift + 28.0)
	kormos._cooldown = 9.0
	if friend != 0.0:
		_enter(shift + friend)._cooldown = 9.0
	var dropped: Array[bool] = [false]
	kormos.axe_dropped.connect(func() -> void: dropped[0] = true)
	await _wait(40)
	_busy = 0
	print("AN duello ", _seconds())
	for i in 150:
		if not is_instance_valid(kormos) or kormos.dead or dropped[0]:
			break
		if guard != Guard.HEAVY:
			_let_go()
		if guard == Guard.HEAVY:
			if i == 0:
				Input.action_press(&"attack")
		elif guard == Guard.PARRY and kormos.hit_in() <= 0.25:         # vurmayı bırakır, inerken bir kez karşılar
			if kormos.hit_in() <= THREAT and i > _busy:
				_busy = i + 14                   # her karede yeniden basılan tuş hiç basılmamış sayılır
				Input.action_press(&"parry")
		elif i % 4 == 0:
			Input.action_press(&"attack")
		await _wait(1)
	_let_go()
	print("AN karsilanan ", _met)
	print("AN duello bitti ", _seconds(), " can ", _player.health.hp)
	await _wait(18 if dropped[0] else 45)
