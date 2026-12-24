extends Node
## Bozkır denemesinde aynı dövüş iki kez: önce oyunun dövüş sesiyle, sonra U'nun takımıyla. Yaklaşık 17 sn; dinlemek içindir.
## Dash, üç vuruşluk kombo, havada vuruş, parry, sonra öldüren kombo. tools/film_gizli.ps1 ile çekilir.

const START := 470.0
const FLOOR := 240.0
const GAP := 26.0

var _world: SteppeTrial
var _player: Player
var _title := Label.new()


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
	_title.position = Vector2(150.0, 20.0)
	_title.add_theme_font_size_override(&"font_size", 22)
	_title.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.08))
	_title.add_theme_constant_override(&"outline_size", 6)
	_world.get_node(^"HUDLayer").add_child(_title)
	_log_sounds()
	await _fight("ESKİ SES (oyundaki)")
	_press_key(KEY_U)
	await _wait(6)
	_log_sounds()
	await _fight("YENİ SES (%s)" % _world.sound_switch.current)
	print("SONUC bitti ", _seconds())
	get_tree().quit()


func _fight(title: String) -> void:
	_title.text = title
	_world.load_room(0)
	_world.fight.set_physics_process(false)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	_player.place_at(Vector2(START, FLOOR))
	_player.facing = 1.0
	var kormos := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
	kormos.max_hp = 999
	kormos.position = Vector2(START + 78.0, FLOOR)
	_world.fight._admit(kormos)
	await _wait(3)
	kormos.set_physics_process(false)            # sırası gelene dek bekler: iki geçiş aynı olsun
	await _wait(50)
	print("AN dash ", _seconds())
	await _tap(&"dash")
	await _wait(24)
	await _stand_by(kormos)
	print("AN kombo ", _seconds())
	await _combo()
	await _wait(30)
	print("AN hava ", _seconds())
	await _hold(&"jump", 8)
	await _tap(&"attack")
	await _wait(50)
	await _stand_by(kormos)
	print("AN parry ", _seconds())
	kormos.set_physics_process(true)
	kormos._enter(Kormos.State.RAISE)
	while kormos.hit_in() > 0.09:
		await _wait(1)
	await _tap(&"parry")
	await _wait(22)
	var steps := _player.combat.combo.steps
	kormos.hp = steps[0].damage + steps[1].damage + 1
	print("AN olduren ", _seconds())
	await _combo()
	await _wait(75)


## Düşman, vuruşun yetişeceği uzaklıkta
func _stand_by(kormos: Kormos) -> void:
	kormos.global_position = Vector2(_player.global_position.x + GAP, FLOOR)
	_player.facing = 1.0
	await _wait(2)


func _combo() -> void:
	for i in 3:
		await _tap(&"attack")
		while _player.combat.phase != PlayerCombat.Phase.RECOVERY:
			await _wait(1)
		while _player.combat.is_attacking():
			await _wait(1)


func _log_sounds() -> void:
	var sounds := _player.get_node(^"SwordSounds") as SwordSounds
	for kind: StringName in sounds.sounds:
		var sound := sounds.sounds[kind]
		if sound.played.get_connections().is_empty():
			sound.played.connect(func(variant: int, _pitch: float, db: float) -> void: print("SES %.2f %s_%d %.1f" % [_seconds(), kind, variant + 1, db]))


func _press_key(key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	Input.parse_input_event(event)


func _seconds() -> float:
	return Engine.get_process_frames() / 60.0


func _tap(action: StringName) -> void:
	await _hold(action, 2)


func _hold(action: StringName, frames: int) -> void:
	Input.action_press(action)
	await _wait(frames)
	Input.action_release(action)


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame
