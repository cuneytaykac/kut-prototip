class_name FriendRush
extends Node
## Bozkır denemesi, sert düşman: bir Körmös ya da Okçu vurulunca oyuncuya en yakın boştaki Körmös saldırı sırasını alır ve koşar.
## Aynı anda bir kişi; hamleye başlayınca ya da süresi dolunca biter. Kaç kişinin saldıracağını ve isabetlerin arasını yine AttackQueue söyler.

signal called(kormos: Kormos)                ## Seçildi: hız almadan önce kısa bir an durur
signal set_off(kormos: Kormos)               ## Koşmaya başladı
signal finished(kormos: Kormos)              ## Koşusu bitti

var rules: FeelRules
var is_on: bool = false:
	set(value):
		is_on = value
		set_physics_process(value)
		if not value:
			_finish(0.0)
var runner: Kormos                           ## Koşan; yoksa boş
var _fight: RoomFight
var _left: float = 0.0
var _ready_left: float = 0.0                 ## Hızlanmasına kalan süre
var _rest: float = 0.0


func setup(_player: Player, with_rules: FeelRules) -> void:
	rules = with_rules
	process_physics_priority = -3            # dizilişten sonra, düşmanlardan önce
	set_physics_process(is_on)               # kapalıyken hiç işlemez


func enter(fight: RoomFight) -> void:
	_finish(0.0)
	_fight = fight


func watch(enemy: Enemy) -> void:
	if enemy is Kormos or enemy is KormosArcher:
		enemy.hurtbox.hit_received.connect(_call_for.bind(enemy))


## Yanık arkadaşını çağırmaz
func _call_for(hit: HitData, victim: Enemy) -> void:
	if not is_on or hit.keeps_attack or runner or _rest > 0.0:
		return
	var here := _fight.player().global_position
	var nearest := INF
	for enemy: Enemy in _fight.living():
		var friend := enemy as Kormos
		if friend == null or friend == victim or not friend.can_rush() or absf(friend.global_position.y - here.y) > FightRanks.LEVEL or not RoomFight.is_on_screen(friend):
			continue
		var gap := absf(friend.global_position.x - here.x)
		if gap < nearest:
			nearest = gap
			runner = friend
	if runner:
		_left = rules.rush_time
		_ready_left = rules.rush_ready
		runner.rush(0.0)
		_fight.queue.first = runner
		called.emit(runner)


func is_running() -> bool:
	return runner != null and _ready_left <= 0.0


func _physics_process(delta: float) -> void:
	_rest -= delta
	_left -= delta
	if not runner:
		return
	if not is_instance_valid(runner) or runner.dead or runner.state > Kormos.State.WALK and runner.state < Kormos.State.CROUCH:
		_finish(rules.rush_rest)
	elif _left <= 0.0:
		_finish(0.0)
	elif _ready_left > 0.0:
		_ready_left -= delta
		if _ready_left <= TimedClip.TOLERANCE:
			_ready_left = 0.0
			runner.rush(rules.rush_speed)
			set_off.emit(runner)


func _finish(rest: float) -> void:
	if is_instance_valid(runner):
		runner.rush(1.0)
		finished.emit(runner)
	runner = null
	_rest = rest
	if is_instance_valid(_fight):
		_fight.queue.first = null
