extends Node
## Bozkır denemesinde çırağın bütün sesleri, dinlemek için, yaklaşık 20 sn: koşu, dash, kombo, havada vuruş, parry, öldüren kombo;
## sert düşmanın kalkmış baltasına vuruş; taştan sıçrayış; domuzun demir yüzü. tools/film_gizli.ps1 ile çekilir.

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
	_title.add_theme_font_size_override(&"font_size", 16)
	_title.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.08))
	_title.add_theme_constant_override(&"outline_size", 6)
	_world.get_node(^"HUDLayer").add_child(_title)
	_log_sounds()
	await _run()
	await _fight("Dash, kombo, parry, öldüren vuruş")
	await _axe()
	await _leap()
	await _boar()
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


func _clear(title: String, place: Vector2, room: int = 0) -> void:
	_title.text = title
	_world.load_room(room)
	_world.fight.set_physics_process(false)
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	_player.health.fill()
	_player.place_at(place)
	_player.facing = 1.0


func _run() -> void:
	_clear("Koşu adımı", Vector2(START, FLOOR))
	await _wait(40)
	print("AN kosu ", _seconds())
	Input.action_press(&"move_right")
	await _wait(80)
	Input.action_release(&"move_right")
	await _wait(30)


## Boştakine ilk vuruş, kalkan baltasına ikincisi, sonra parry
func _axe() -> void:
	_clear("Kalkmış baltaya vuruş: durmadı", Vector2(START, FLOOR))
	_world.toggle(TrialTweaks.Tweak.TOUGH)
	var kormos := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
	kormos.position = Vector2(START + GAP, FLOOR)
	_world.fight._admit(kormos)
	kormos.hp = 99
	kormos._cooldown = 9.0
	await _wait(40)
	for i in 2:
		print("AN karsilik ", _seconds())
		await _tap(&"attack")
		while kormos.state != Kormos.State.RAISE:
			await _wait(1)
		while _player.combat.is_attacking():
			await _wait(1)
		await _tap(&"attack")
		while kormos.hit_in() > 0.09:
			await _wait(1)
		await _tap(&"parry")
		await _wait(70)
		kormos._enter(Kormos.State.IDLE)
		kormos._cooldown = 9.0
		await _stand_by(kormos)
	_world.toggle(TrialTweaks.Tweak.TOUGH)


func _leap() -> void:
	_clear("Sıçrayış", Vector2(START, FLOOR))
	var stone := get_tree().get_nodes_in_group(LeapStone.GROUP).filter(func(one: Node) -> bool: return not one.is_queued_for_deletion())[0] as LeapStone
	_player.place_at(stone.global_position + Vector2(-6.0, 0.0))
	await _wait(50)
	print("AN sicrayis ", _seconds())
	await _tap(&"dash")
	await _wait(80)


func _boar() -> void:
	_clear("Domuzun demir yüzü", Vector2(START, FLOOR))
	var boar := (load("res://scenes/boar.tscn") as PackedScene).instantiate() as Boar
	boar.position = Vector2(START + 120.0, FLOOR)
	_world.fight._admit(boar)
	while boar.hit_in() > 0.07:
		await _wait(1)
	print("AN domuz ", _seconds())
	await _tap(&"parry")
	await _wait(40)
	await _stand_by_boar(boar)
	await _combo()
	await _wait(60)


func _stand_by_boar(boar: Boar) -> void:
	_player.place_at(Vector2(boar.global_position.x - 34.0, FLOOR))
	_player.facing = 1.0
	await _wait(2)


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
