extends Node
## Sert Körmös üç yerde de kendiliğinden: ana oyun, test odası, Kül Bozkırı. Hiçbir tuşa basılmaz, "sıradan" oynatıcı oynar.
## Oyun hızında, sesli, yaklaşık 30 sn. tools/film_gizli.ps1 ile çekilir.

const FIGHT_LIMIT := 13.0                     ## Bir yerdeki dövüş en çok bu kadar (sn)
const TEST_LIMIT := 6.0                       ## Test odasında ölen yerinde dirilir, dövüş bitmez
const ROOM := "Room3b"
const PACK := "Körmös'ler"                    ## Test odasındaki takım
const SEEDS: Array[int] = [2, 2, 1]           ## Yer yer robotun tohumu; `-- 3 7 9` başkasını dener

var _title := Label.new()
var _layer := CanvasLayer.new()
var _known: Dictionary[int, bool] = {}       ## Dinlenen düşmanlar


## Test odasında ve ana oyunda sahnedeki bütün düşmanlarla dövüşür
class Robot extends FlawedMainPlayer:
	var hero: Player

	func _hero() -> Player:
		return hero

	func _living() -> Array[Enemy]:
		var found: Array[Enemy] = []
		for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
			if not (node as Enemy).dead:
				found.append(node as Enemy)
		return found


func _ready() -> void:
	if not OS.get_user_data_dir().contains("kut_demo"):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _play() -> void:
	seed(11)
	_title.position = Vector2(110.0, 20.0)
	_title.add_theme_font_size_override(&"font_size", 18)
	_title.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.08))
	_title.add_theme_constant_override(&"outline_size", 6)
	_layer.layer = 50
	_layer.add_child(_title)
	add_child(_layer)
	Meta.flags = {"intro_seen": true, "forest_spirit_met": true}
	var game := (load("res://scenes/game.tscn") as PackedScene).instantiate() as GameWorld
	add_child(game)
	for i in game.loader.level_count():
		if game.loader.level_id(i).begins_with(ROOM):
			game.load_level(i)
	await _fight("ANA OYUN", game.player, game.tough_pack)
	game.free()
	var room := (load("res://scenes/test_room.tscn") as PackedScene).instantiate()
	add_child(room)
	await _wait(0.1)
	var switch := room.get_node("HUDLayer/EnemySwitch") as EnemySwitch
	for i in switch.sets.size():
		if switch.sets[i].title == PACK:
			switch.choose(i)
	await _fight("TEST ODASI", room.get_node("Player") as Player, room.get_node("ToughPack") as ToughPack)
	room.free()
	var steppe := (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(steppe)
	_title.text = "KÜL BOZKIRI"
	_listen(steppe.player, steppe.tweaks.friends)
	var robot := FlawedPlayer.new()
	robot.world = steppe
	robot.random.seed = _seed(2)
	add_child(robot)
	await _wait(FIGHT_LIMIT)
	print("SONUC bitti")
	get_tree().quit()


## Kare sayfası için: önemli anlar kayıt günlüğüne kare numarasıyla yazılır
func _process(_delta: float) -> void:
	for node: Node in get_tree().get_nodes_in_group(Kormos.GROUP):
		if _known.has(node.get_instance_id()):
			continue
		_known[node.get_instance_id()] = true
		var kormos := node as Kormos
		kormos.state_changed.connect(func(state: Kormos.State) -> void:
			if state == Kormos.State.RAISE and kormos.is_answering:
				_note("KARSILIK", kormos))
		kormos.axe_dropped.connect(func() -> void: _note("BALTA_DUSTU", kormos))


func _note(what: String, at: Node2D) -> void:
	var on_screen := at.get_global_transform_with_canvas().origin
	print("OLAY %d %.0f %.0f %s %s" % [Engine.get_process_frames(), on_screen.x, on_screen.y, _title.text.replace(" ", "_"), what])


func _listen(player: Player, friends: FriendRush) -> void:
	player.parry.clashed.connect(func(_contact: Vector2, _facing: float, _feel: ParrySettings) -> void: _note("Q", player))
	player.health.changed.connect(func(hp: int, _max: int) -> void: _note("CAN_%d" % hp, player))
	friends.set_off.connect(func(kormos: Kormos) -> void: _note("ARKADAS", kormos))


func _fight(title: String, player: Player, pack: ToughPack) -> void:
	_title.text = title
	_listen(player, pack.friends)
	var robot := Robot.new()
	robot.hero = player
	robot.random.seed = _seed(int(title != "ANA OYUN"))
	add_child(robot)
	await _wait(0.4)
	robot.is_playing = true
	for i in int((TEST_LIMIT if title == "TEST ODASI" else FIGHT_LIMIT) * 60.0):
		await get_tree().physics_frame
		if robot._living().is_empty() or player.state == Player.State.DEAD:
			break
	robot.is_playing = false
	robot.let_go()
	await _wait(0.8)
	robot.free()


func _seed(place: int) -> int:
	var args := OS.get_cmdline_user_args()
	return int(args[place]) if args.size() > place else SEEDS[place]


func _wait(seconds: float) -> void:
	for i in int(seconds * 60.0):
		await get_tree().physics_frame
