class_name FriendRush
extends Node
## Sert düşman: bir Körmös ya da Okçu vurulunca oyuncuya en yakın boştaki Körmös saldırı sırasını alır ve koşar.
## Aynı anda bir kişi; hamleye başlayınca ya da süresi dolunca biter. Kaç kişinin saldıracağını ve isabetlerin arasını yine AttackQueue söyler.

signal called(kormos: Kormos)                ## Seçildi: hız almadan önce kısa bir an durur
signal set_off(kormos: Kormos)               ## Koşmaya başladı
signal finished(kormos: Kormos)              ## Koşusu bitti

var rules: FeelRules
var runner: Kormos                           ## Koşan; yoksa boş
var _player: Player
var _living: Callable                        ## () → Array[Enemy]: çağrılabilecekler
var _queue: AttackQueue
var _left: float = 0.0
var _ready_left: float = 0.0                 ## Hızlanmasına kalan süre
var _rest: float = 0.0


func setup(player: Player, with_rules: FeelRules) -> void:
	_player = player
	rules = with_rules
	process_physics_priority = -3            # dizilişten sonra, düşmanlardan önce


## Yeni oda. Dövüşsüz odada ikisi de boş
func enter(living: Callable, queue: AttackQueue) -> void:
	_finish(0.0)
	_living = living
	_queue = queue


func watch(enemy: Enemy) -> void:
	if enemy is Kormos or enemy is KormosArcher:
		enemy.hurtbox.hit_received.connect(_call_for.bind(enemy))


## Yanık arkadaşını çağırmaz
func _call_for(hit: HitData, victim: Enemy) -> void:
	if not rules.tough.is_on or hit.keeps_attack or runner or _rest > 0.0:
		return
	var here := _player.global_position
	var nearest := INF
	for enemy: Enemy in _living.call():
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
		_queue.first = runner
		called.emit(runner)


func is_running() -> bool:
	return runner != null and _ready_left <= 0.0


func _physics_process(delta: float) -> void:
	_rest -= delta
	_left -= delta
	if not runner:
		return
	if not rules.tough.is_on:
		_finish(0.0)
	elif not is_instance_valid(runner) or runner.dead or runner.state > Kormos.State.WALK and runner.state < Kormos.State.CROUCH:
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
	if is_instance_valid(_queue):
		_queue.first = null
