extends "res://tools/demo_awareness.gd"
## Nesneye göre kırılma sesleri, 1. oda (film için, tools/film_gizli.ps1; sesiyle). Düşman yok: yalnız oyuncu ve kırılanlar duyulur.
## Bir yürüyüşte altı eşya ayrı ayrı kırılır: iri taş, yassı taş, dikili taş, direk, perde, teker. Sonra taştan sıçrayıp direği ve
## perdeyi birlikte kırar; bu ikinci yarıda oda oyundaki gibidir. İlk yarıda yassı taş (1. odada yok) eklenir, direk basamaktan
## yere alınır: perdenin dibindeyken ikisi aynı vuruşta kırılıyor, sesi ayrı duyulmuyordu.

const FLAT_STONE := Vector2(496, 240)
const POLE := Vector2(616, 240)
const REST := 50                             ## Sesin kuyruğu ve düşen parçalar duyulsun
const NAMES: Dictionary[String, String] = {
	"catlak_tas_1": "iri taş", "catlak_tas_2": "yassı taş", "catlak_tas_3": "dikili taş", "kagni_tekeri": "teker", "bayrak_direk": "direk",
}

var _caption := Label.new()
var _said_at := -100


func _play() -> void:
	_add_caption()
	await _empty_room()
	_rearrange()
	await _one_by_one()
	world.fade.cover_then_reveal()
	await _empty_room()
	await _leap_through()


func _empty_room() -> void:
	world.load_room(0)
	await _wait(3)
	world.fight.set_physics_process(false)
	for enemy: Enemy in world.fight.living():
		enemy.queue_free()
	world.smash.watch.broke.connect(func(thing: Node2D, _blow: Blow) -> void: _say(NAMES[(thing as Breakable).picture] if thing is Breakable else "kaya perdesi"))


func _rearrange() -> void:
	var stone := (load("res://scenes/trial/breakable.tscn") as PackedScene).instantiate() as Breakable
	stone.picture = "catlak_tas_2"
	stone.position = FLAT_STONE
	stone.z_index = SmashRoom.Z
	world.smash.get_parent().add_child(stone)
	for thing: Node2D in world.smash.watch.whole():
		if thing is Breakable and (thing as Breakable).picture == "bayrak_direk":
			thing.position = POLE


func _one_by_one() -> void:
	player.place_at(Vector2(396, 240))
	player.facing = 1.0
	player.camera.reset_smoothing()
	await _wait(30)
	for x: float in [448.0, FLAT_STONE.x, 544.0, POLE.x]:
		await _go(1.0, func() -> bool: return player.global_position.x > x - 28.0)
		await _tap(&"attack")
		await _wait(REST)
	Input.action_press(&"move_right")        # basamağa çıkar, perdenin dibinde durur
	await _until(func() -> bool: return player.global_position.x > 616.0)
	Input.action_press(&"jump")
	await _until(func() -> bool: return player.global_position.y < 206.0)   # basamağa yetsin, perdenin tepesine tutunmasın
	Input.action_release(&"jump")
	await _until(func() -> bool: return player.is_on_floor() and player.global_position.y < 209.0)
	await _until(func() -> bool: return player.global_position.x > 644.0)
	Input.action_release(&"move_right")
	for i in 2:
		await _tap(&"attack")
		await _wait(15)
	Input.action_press(&"attack")            # üçüncüsü basılı: ağır vuruş
	await _until(func() -> bool: return _curtain() == null)
	Input.action_release(&"attack")
	await _wait(REST + 20)
	await _go(1.0, func() -> bool: return player.global_position.x > 770.0)
	Input.action_press(&"move_right")
	await _wait(1)
	await _tap(&"dash")                      # teker
	Input.action_release(&"move_right")
	await _wait(REST + 10)


func _leap_through() -> void:
	player.place_at(Vector2(574, 240))
	player.facing = 1.0
	player.camera.reset_smoothing()
	await _wait(40)
	Input.action_press(&"move_right")
	await _wait(1)
	await _tap(&"dash")
	Input.action_release(&"move_right")
	await _until(func() -> bool: return _curtain() == null)
	await _wait(REST + 40)


func _curtain() -> CrackedWall:
	for thing: Node2D in world.smash.watch.whole():
		if thing is CrackedWall:
			return thing
	return null


# ---------------- Yazı ----------------

func _add_caption() -> void:
	_caption.position = Vector2(0.0, 246.0)
	_caption.size = Vector2(480.0, 20.0)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.add_theme_font_size_override(&"font_size", 13)
	_caption.add_theme_color_override(&"font_outline_color", Color(0.05, 0.05, 0.08))
	_caption.add_theme_constant_override(&"outline_size", 4)
	world.get_node(^"HUDLayer").add_child(_caption)


## Aynı anda kırılanlar yan yana yazılır
func _say(title: String) -> void:
	var now := Engine.get_physics_frames()
	_caption.text = _caption.text + " + " + title if now - _said_at < 20 else title
	_said_at = now
	print("KARE %d %s" % [now, _caption.text])
