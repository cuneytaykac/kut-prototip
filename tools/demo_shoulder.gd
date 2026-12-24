extends Node
## Omuz mesafesi (ShoulderRoom): önce aynı yere yığılmış üç Körmös duran oyuncunun önünde, sonra 1. odanın dövüşü kusurlu oynatıcıyla.
## -Ek "<kapali | acik | adim> [tohum]": kapali = is_on false (24 Aralık öncesi), adim = kayarken yürüyüş karesi (steps).
## Her karede Körmös'lerin yeri kütüğe yazılır; iç içe geçen kareler sayılır. tools/film_gizli.ps1 ile çekilir.

const SAFE_MARK := "kut_demo"
const RULES := "res://data/enemies/kormos_shoulder.tres"
const SPOT := Vector2(470.0, 240.0)
const PILE := 22.0                           ## Yığın oyuncudan bu kadar ötede: balta menzilinde, yürümeleri gerekmez
const PILE_FRAMES := 300
const FIGHT_LIMIT := 26 * 60
const INSIDE := 12.0                         ## Bundan yakın iki Körmös iç içe sayılır
const SHIELD := 0.92                         ## Darbe almama süresi her kare buna çekilir; bu değerde oyuncu yanıp sönmez (Player: süre x 20 çiftse görünür)

var _world: SteppeTrial
var _player: Player
var _title := Label.new()
var _shielded := false
var _inside := 0                             ## İç içe geçen kare
var _hurts := 0


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _physics_process(_delta: float) -> void:
	if _player == null:
		return
	if _shielded:
		_player.health.fill()
		_player._iframe_timer = SHIELD
	var places: Array[float] = []
	for kormos: Kormos in get_tree().get_nodes_in_group(Kormos.GROUP):
		if not kormos.dead and not kormos.is_queued_for_deletion():
			places.append(kormos.get_global_transform_with_canvas().origin.x)
	places.sort()
	var close := false
	for i in range(1, places.size()):
		close = close or places[i] - places[i - 1] < INSIDE
	_inside += int(close)
	print("K %d %s %s" % [Engine.get_process_frames(), int(close), " ".join(places.map(func(x: float) -> String: return "%.1f" % x))])


func _play() -> void:
	var args := OS.get_cmdline_user_args()
	var mode: String = args[0] if args.size() > 0 else "acik"
	var number := int(args[1]) if args.size() > 1 else 7
	seed(number)
	var rules := load(RULES) as ShoulderRules     # sahnedeki Körmös'lerle aynı kaynak; dosya değişmez
	rules.is_on = mode != "kapali"
	rules.steps = mode == "adim"
	_world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(_world)
	_player = _world.player
	_title.position = Vector2(90.0, 20.0)
	_title.add_theme_font_size_override(&"font_size", 18)
	_title.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.08))
	_title.add_theme_constant_override(&"outline_size", 6)
	_world.get_node(^"HUDLayer").add_child(_title)
	var name: String = {"kapali": "Omuz mesafesi KAPALI (önceki)", "acik": "Omuz mesafesi AÇIK", "adim": "AÇIK, kayarken adım atar"}[mode]
	await _pile(name)
	await _fight(name, number)
	print("SONUC bitti %.1f" % (Engine.get_process_frames() / 60.0))
	get_tree().quit()


## Üç Körmös aynı yerde; oyuncu durur, darbe almaz
func _pile(name: String) -> void:
	_title.text = name + "  ·  üçü aynı yerde (diziliş kapalı: yalnız omuz kuralı)"
	_world.load_room(0)
	_world.fight.set_physics_process(false)
	_world.fight.ranks.set_physics_process(false)   # diziliş (çekil, dolan) kapalı: kayan ayak tek başına görünsün
	for enemy: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		enemy.free()
	_player.place_at(SPOT)
	_player.facing = 1.0
	_shielded = true
	for i in 3:
		var kormos := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
		kormos.stats = _world.fight._tempo.tuned(kormos.stats)
		_world.fight._power.prepare(kormos)
		kormos.attack_gate = _world.fight._may_attack
		kormos.position = SPOT + Vector2(PILE + 3.0 * i, 0.0)
		_world.fight._admit(kormos)
		kormos._cooldown = 0.5 + 0.35 * i
	_inside = 0
	print("SAHNE %d yigin" % Engine.get_process_frames())
	for i in PILE_FRAMES:
		await get_tree().physics_frame
	print("ICICE yigin %d / %d kare" % [_inside, PILE_FRAMES])
	_shielded = false


## 1. odanın dövüşü, kusurlu oynatıcı
func _fight(name: String, number: int) -> void:
	_title.text = name + "  ·  1. oda"
	_world.load_room(0)
	_world.fight.set_physics_process(true)
	_player.health.fill()
	var robot := FlawedPlayer.new()
	robot.world = _world
	robot.random.seed = number
	add_child(robot)
	Events.player_health_changed.connect(func(hp: int, max_hp: int) -> void: _hurts += int(hp < max_hp))
	_inside = 0
	var from := Engine.get_process_frames()
	print("SAHNE %d dovus" % from)
	for i in FIGHT_LIMIT:
		await get_tree().physics_frame
		if _world.fight.is_over:
			break
	var frames := Engine.get_process_frames() - from
	print("ICICE dovus %d / %d kare (%.1f sn), darbe %d, %s" % [_inside, frames, frames / 60.0, _hurts, "bitti" if _world.fight.is_over else "SURUYOR"])
	for i in 60:
		await get_tree().physics_frame
