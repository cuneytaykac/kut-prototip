extends Node
## Kül Bozkırı denemesinin bir odasını kusurlu oynatıcıyla (FlawedPlayer) oynatır; film içindir, oda bitince çıkar.
## tools/film_gizli.ps1 ile: -Sahne res://tools/demo_steppe_fight.tscn -Ek "<oda 1-3> <tempo 0/1> <geliş 0/1> [tohum]"

const SAFE_MARK := "kut_demo"
const LIMIT := 40 * 60
const AFTER := 110                       ## Oda bitince bu kadar kare daha

var _world: SteppeTrial
var _robot: FlawedPlayer
var _elapsed := 0
var _left := -1
var _hurts := 0
var _deaths := 0


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil (", OS.get_user_data_dir(), "); oyun açılmadı.")
		get_tree().quit(2)
		return
	_play.call_deferred()


func _play() -> void:
	var args := OS.get_cmdline_user_args()
	var number := int(args[3]) if args.size() > 3 else 7
	seed(number)
	_world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(_world)
	_world.tempo_index = int(args[1])
	_world.entrance = load("res://scenes/trial/%s_entrance.tscn" % ["slam", "mountain"][int(args[2])]) as PackedScene
	_world.choice_changed.emit()
	_world.load_room(int(args[0]) - 1)
	_robot = FlawedPlayer.new()
	_robot.world = _world
	_robot.random.seed = number
	add_child(_robot)
	Events.player_health_changed.connect(func(hp: int, max_hp: int) -> void: _hurts += int(hp < max_hp))
	Events.player_died.connect(func() -> void: _deaths += 1)


func _process(_delta: float) -> void:
	_elapsed += 1
	if _left < 0 and _world and _world.fight.is_over:
		print("ODA BITTI: %.1f sn, darbe %d, olum %d, %s" % [_elapsed / 60.0, _hurts, _deaths, _robot.counts])
		_left = AFTER
	_left -= 1
	if _left == 0 or _elapsed > LIMIT:
		print("SONUC: %.1f sn" % (_elapsed / 60.0))
		get_tree().quit(int(_elapsed > LIMIT))
