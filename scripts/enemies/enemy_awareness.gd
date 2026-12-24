class_name EnemyAwareness
extends Node
## Düşmanın farkındalığı, bütün düşmanlarda aynı: devriye → fark etti → savaş → arıyor → devriye.
## Savaşta karar düşmanın kendisindedir. Ötekilerde nereye bakacağı (look) ve ne hızla yürüyeceği (pace) buradan okunur.
## Enemy, stats.awareness doluysa kurar; boşsa (ana oyun) bu kod hiç çalışmaz.

signal startled                              ## Fark etti: durur, döner, irkilir. Beklemeden saldıran (Okçu) irkilmez

enum State { PATROL, NOTICE, FIGHT, SEARCH }

const PLAYER_MIDDLE := Vector2(0, -15)       ## Oyuncunun gövdesinin ortası, ayağına göre
const BODY_MIDDLE := Vector2(0, -18)
const FLOOR_STEP := 8.0                      ## Önündeki zemin bu aralıkla yoklanır
const NEXT_STEP := 1.0                       ## Yürüyen, bir karede bundan az gider
const ARRIVED := 2.0
const SAME_FLOOR := 20.0
const JUMP_TIME := 0.3                       ## Oyuncu bu kadar süredir yüksekteyse yetişilmez sayılır: zıplamak saymaz

var state: State = State.PATROL
var look: float = -1.0
var pace: float = 0.0                        ## Birim/sn, yönüyle; 0: durur
var sees: bool = false                       ## Oyuncuyu şu an görüyor
var is_off_level: bool = false               ## Oyuncu yetişemeyeceği yükseklikte
var last_seen: Vector2                       ## Oyuncunun ayağı, son gördüğünde
var _enemy: Enemy
var _settings: AwarenessSettings
var _player: Player
var _patrol: Pacing
var _pacing: Pacing                          ## Yetişemediği oyuncunun altında
var _is_pacing: bool = false
var _always: bool = false                    ## Dalgayla geldi: hep savaşta
var _timer: float = 0.0
var _unseen: float = 0.0
var _looks: int = 0                          ## Ararken kaçıncı yana bakıyor; 0: yolda
var _called_in: float = INF                  ## Arkadaşının haberine kalan süre
var _off_level_for: float = 0.0
var _dice := RandomNumberGenerator.new()


static func of(enemy: Enemy) -> EnemyAwareness:
	var awareness := EnemyAwareness.new()
	awareness.name = &"Awareness"
	awareness._enemy = enemy
	awareness._settings = enemy.stats.awareness
	enemy.add_child(awareness)
	return awareness


func _ready() -> void:
	process_physics_priority = -8            # dizilişten ve düşmandan önce
	_dice.seed = randi()
	_patrol = Pacing.new(_settings.patrol_reach, _settings.rest, is_open)
	_patrol.walk_share = _settings.walk_share
	_patrol.leg = _settings.leg
	_pacing = Pacing.new(_settings.pace_reach, _settings.pace_rest, is_open)
	look = _facing()
	_patrol.begin(_enemy.global_position.x, look)
	_widen_detector.call_deferred()          # düşman kendi hazırlığında boyunu verir


## Oyuncuyu detektör bulur, kararı burası verir: alanı görüşün tamamını kaplar
func _widen_detector() -> void:
	if not _always:
		var reach := maxf(_settings.sight_range, _settings.hearing) + 40.0
		((_enemy.detector.get_child(0) as CollisionShape2D).shape as RectangleShape2D).size = Vector2.ONE * reach * 2.0


## Dalgayla gelen: hep savaşta, hiç unutmaz
func stay_alert() -> void:
	_always = true
	state = State.FIGHT


func is_fighting() -> bool:
	return state == State.FIGHT


## Başka bir zemine geçti: oyuncuyu unutursa artık orada gezer
func settle() -> void:
	_patrol.center = _enemy.global_position.x


## Bildiği oyuncu; savaşta değilse yok
func prey() -> Player:
	return _player if state == State.FIGHT else null


## Savaşta ama oyuncu yetişemeyeceği yükseklikte: altında gezinir
func is_out_of_reach() -> bool:
	return state == State.FIGHT and _off_level_for > JUMP_TIME


## Vuruldu ya da üstüne parça düştü: beklemeden savaşa geçer
func wake() -> void:
	_unseen = 0.0
	if state == State.FIGHT or not _knows_player():
		return
	_enter_fight(true)


## Arkadaşı oyuncuyu gördü
func hear_call(player: Player) -> void:
	if state == State.PATROL or state == State.SEARCH:
		_player = player
		_called_in = minf(_called_in, _dice.randf_range(_settings.call_delay.x, _settings.call_delay.y))


func _physics_process(delta: float) -> void:
	if _enemy.dead:
		return
	sees = _knows_player() and _can_see()
	pace = 0.0
	match state:
		State.PATROL, State.SEARCH:
			_called_in -= delta
			if sees or _called_in <= 0.0:
				_notice(sees)
			elif state == State.PATROL:
				pace = _patrol.step(delta, _enemy.global_position.x) * _settings.patrol_speed
				look = _patrol.side
			else:
				_search(delta)
		State.NOTICE:
			look = _side_of_player()
			_timer -= delta
			if _timer <= 0.0:
				_enter_fight(false)
		State.FIGHT:
			_fight(delta)


func _knows_player() -> bool:
	if _player == null:
		_player = _enemy.detector.target
	return _player != null and _player.state != Player.State.DEAD


func _facing() -> float:
	return float(_enemy.get(&"facing"))


func _side_of_player() -> float:
	var side := signf(_player.global_position.x - _enemy.global_position.x)
	return side if side != 0.0 else look


# ---------------- Görüş ----------------

func _can_see() -> bool:
	var spot := _player.global_position + PLAYER_MIDDLE
	var off := spot - _enemy.eye_spot()
	var distance := off.length()
	if state == State.FIGHT:
		return (_always or distance <= _settings.sight_range * _settings.keep_share) and _enemy.has_line_to(spot)
	var ahead := distance <= _settings.sight_range and absf(rad_to_deg(Vector2(look, 0.0).angle_to(off))) <= _settings.sight_angle
	return (ahead or distance <= _settings.hearing) and _enemy.has_line_to(spot)


## Oku ve baltayı da kesen katman
func _is_free(from: Vector2, to: Vector2) -> bool:
	return HitPath.is_free(_enemy.get_world_2d(), from, to)


# ---------------- Fark etme, haber ----------------

## calls: kendi gözüyle gördü, arkadaşlarına da haber verir. Haberle uyanan bir daha haber vermez
func _notice(calls: bool) -> void:
	if _settings.notice_time <= 0.0:
		_enter_fight(calls)
		return
	state = State.NOTICE
	_timer = _settings.notice_time
	look = _side_of_player()
	_called_in = INF
	if calls:
		_call_friends()
	startled.emit()


func _enter_fight(calls: bool) -> void:
	state = State.FIGHT
	look = _side_of_player()
	_unseen = 0.0
	last_seen = _player.global_position
	_called_in = INF
	_off_level_for = 0.0
	_measure_level(0.0)                      # düşman aynı karede karar verir
	if calls:
		_call_friends()


func _call_friends() -> void:
	var here := _enemy.global_position + BODY_MIDDLE
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		var friend := node as Enemy
		if friend == _enemy or friend.dead or friend.awareness == null:
			continue
		var there := friend.global_position + BODY_MIDDLE
		if here.distance_to(there) <= _settings.call_range and _is_free(here, there):
			friend.awareness.hear_call(_player)


# ---------------- Savaş, unutma, arama ----------------

func _measure_level(delta: float) -> void:
	var rise := _enemy.global_position.y - _player.global_position.y
	is_off_level = _settings.above > 0.0 and rise > _settings.above or _settings.below > 0.0 and -rise > _settings.below
	_off_level_for = _off_level_for + delta if is_off_level else 0.0


func _fight(delta: float) -> void:
	if not _knows_player():
		return
	_measure_level(delta)
	if not is_out_of_reach():
		_is_pacing = false
	else:
		if not _is_pacing:
			_is_pacing = true
			_pacing.begin(_enemy.global_position.x, _facing())
		_pacing.follow(_player.global_position.x, _enemy.global_position.x)
		pace = _pacing.step(delta, _enemy.global_position.x) * _settings.pace_speed
		look = _pacing.side
	if sees:
		_unseen = 0.0
		last_seen = _player.global_position
	elif not _always:
		_unseen += delta
		if _unseen >= _settings.lose_time:
			state = State.SEARCH
			look = _facing()
			_looks = 0


## Son gördüğü yere kadar, kendi zemininde; orada iki yana bakar, sonra devriyesine döner
func _search(delta: float) -> void:
	var gap := last_seen.x - _enemy.global_position.x
	if _looks == 0:
		if absf(gap) > ARRIVED and is_open(signf(gap)):
			look = signf(gap)
			pace = look * _settings.search_speed
			return
		_looks = 1
		_timer = _settings.look_time
	_timer -= delta
	if _timer > 0.0:
		return
	if _looks == 2:
		state = State.PATROL
		_patrol.begin(_patrol.center, look)
		return
	_looks = 2
	_timer = _settings.look_time
	look = -look


# ---------------- Yol ----------------

## O yana `far` kadar gidebilir mi: duvar, kenar, arkadaş yok. En az, yarım kalan adımını bitireceği yol açık olmalı
func is_open(side: float, far: float = 0.0) -> bool:
	var way := maxf(far, _enemy.way_to_halt(NEXT_STEP))
	if _enemy.test_move(_enemy.global_transform, Vector2(side * way, 0.0)) or _has_friend_ahead(side, way + _settings.friend_gap):
		return false
	for i in ceili(way / FLOOR_STEP) + 1:
		var spot := _enemy.global_position + Vector2(side * (_settings.edge_gap + minf(i * FLOOR_STEP, way)), -2.0)
		if _is_free(spot, spot + Vector2(0.0, 8.0)):
			return false
	return true


func _has_friend_ahead(side: float, reach: float) -> bool:
	for node: Node in get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		var friend := node as Enemy
		var off := friend.global_position - _enemy.global_position
		if friend != _enemy and not friend.dead and absf(off.y) < SAME_FLOOR and off.x * side > 0.0 and off.x * side < reach:
			return true
	return false
