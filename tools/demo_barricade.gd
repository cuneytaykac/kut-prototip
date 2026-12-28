extends Node
## Domuzun barikatı kırdığı kısa film, oyun hızında: çırak barikatın önünde bekler, domuz koşar, çırak son anda dash ile
## içinden geçer, domuz barikatı parçalar ve 1,6 sn açık kalır, çırak kombo girer.
## tools/film_gizli.ps1 ile çekilir (ayrı kullanıcı klasörü). Bozkır denemesinin 1. odası; barikatı betik koyar
## (odalarda LDtk'ten gelir: CrackedWall + BoarBreaks). Olaylar kütüğe "OLAY kare ne" diye yazılır.

const SAFE_MARK := "kut_demo"
const SCENE := "res://scenes/trial/steppe.tscn"
const WALL := "res://scenes/trial/cracked_wall.tscn"
const BOAR := "res://scenes/boar.tscn"
const BARRICADE := Vector2(760, 240)
const STAND := 796.0                         ## Çırağın beklediği yer: barikatın hemen önü
const BOAR_X := 936.0
const DODGE_AT := 0.12                       ## Domuzun burnu varmadan bu kadar önce dash (sn)

var _world: SteppeTrial
var _player: Player


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _play() -> void:
	seed(7)
	reparent(get_tree().root)                    # sahne değişince betik silinmesin
	get_tree().current_scene = null
	get_tree().change_scene_to_file(SCENE)
	await _until(func() -> bool: return get_tree().current_scene is SteppeTrial, 120)
	_world = get_tree().current_scene as SteppeTrial
	_player = _world.player
	(_world.get_node(^"HUDLayer/TrialSwitch") as CanvasItem).visible = false
	_world.fight.set_physics_process(false)
	for enemy: Enemy in _world.fight.living():
		enemy.queue_free()
	await _frames(4)
	var watch := _world.smash.watch
	var wall := (load(WALL) as PackedScene).instantiate() as CrackedWall
	wall.boar_breaks = true
	wall.position = BARRICADE
	_world.smash.get_parent().add_child(wall)
	wall.z_index = SmashRoom.Z
	for kind: StringName in [wall.sound, wall.piece_sound]:
		watch.sounds.prepare(kind)
	watch.broke.connect(func(thing: Node2D, blow: Blow) -> void: _note("kirildi %s %s" % [thing.name, Blow.Kind.keys()[blow.kind]]))
	_player.place_at(Vector2(STAND, 240.0))
	Input.action_press(&"move_right")
	await _frames(3)
	Input.action_release(&"move_right")
	await _frames(40)
	var boar := (load(BOAR) as PackedScene).instantiate() as Boar
	boar.max_hp = 4                          # bir tam kombo (1, 1, 2)
	boar.position = Vector2(BOAR_X, 240.0)
	_world.fight.add_child(boar)
	boar.state_changed.connect(func(state: Boar.State) -> void: _note("domuz %s" % Boar.State.keys()[state]))
	_note("domuz geldi")
	await _until(func() -> bool: return boar.state == Boar.State.RUN and boar.hit_in() <= DODGE_AT, 400)
	_note("dash")
	Input.action_press(&"dash")
	await _frames(2)
	Input.action_release(&"dash")
	await _until(func() -> bool: return boar.state == Boar.State.PANT, 120)
	_note("domuz acik %.2f sn, barikat %s, can %d" % [boar.open_left(), "kirik" if not wall.is_whole else "DURUYOR", _player.health.hp])
	await _until(func() -> bool: return _player.state == Player.State.MOVE, 60)
	# Açık kalan domuza döner, kombo girer
	var is_dead: Array[bool] = [false]
	for i in 240:
		var gap := boar.global_position.x - _player.global_position.x
		if absf(gap) <= 30.0:
			break
		Input.action_press(&"move_left" if gap < 0.0 else &"move_right")
		await _frames(1)
	Input.action_release(&"move_left")
	Input.action_release(&"move_right")
	for swing in 6:
		is_dead[0] = not is_instance_valid(boar) or boar.dead
		if is_dead[0]:
			_note("domuz oldu")
			break
		_note("vurus %d, domuzun acigi %.2f" % [swing + 1, boar.open_left()])
		Input.action_press(&"attack")
		await _frames(3)
		Input.action_release(&"attack")
		await _frames(14)
	await _frames(90)
	print("SONUC barikat %s domuz %s sure %.1f" % ["kirik" if not wall.is_whole else "duruyor", "oldu" if is_dead[0] else "yasiyor", Engine.get_process_frames() / 60.0])
	get_tree().quit()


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
