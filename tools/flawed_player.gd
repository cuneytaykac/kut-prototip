class_name FlawedPlayer
extends Node
## Kusurlu oynatıcı: Kül Bozkırı denemesini insan gibi oynar. Hamleyi geç fark eder, parry'nin bir bölümünü kaçırır,
## gördüğü en yakına saldırır. Ölçüm (measure_steppe) ve film (demo_steppe_fight) kullanır.

const STRIKE_RANGE := 30.0
const DIVE_RANGE := 105.0                    ## Bu uzaklıktan dash'le girer
const PLUNGE_DROP := 26.0                    ## Bu kadar yukarıdan yere çakılır
const SLAM_NOTICE := 0.55                    ## Halka inişten bu kadar önce belirir
const SLAM_RANGE := 26.0
const ARROW_REACH := 24.0                    ## Yolu gövdenin ortasından bundan uzak geçen ok değmez
const TAPPED: Array[StringName] = [&"attack", &"parry", &"dash", &"jump"]

enum Answer { PARRY, MISSED_PARRY, DASH }

var world: SteppeTrial
var random := RandomNumberGenerator.new()
var reaction := Vector2(0.24, 0.40)          ## Hamlenin başını fark etme gecikmesi (sn)
var miss_share := 1.0 / 3.0                  ## Kaçırılan parry
var dash_share := 0.25                       ## Parry yerine dash
var heavy_share := 0.35                      ## Açığa ağır vuruş
var tap_gap := Vector2(0.09, 0.2)            ## İki vuruş basışı arası
var opens_heavy := false                     ## Her düşmana ağır vuruşla başlar
var dives := false                           ## Yürümez, dash'le dalıp ilk vuran olur
var counts: Dictionary[String, int] = {"parry": 0, "missed": 0, "dash": 0, "heavy": 0, "plunge": 0, "leap": 0, "dive": 0}
var _threats: Dictionary[int, Threat] = {}   ## Hamledeki düşmanın kimliğiyle
var _tap_left: float = 0.0
var _heavy_on: Enemy = null
var _judged: Dictionary[int, bool] = {}      ## Bu açığa ağır vuruş kararı verildi
var _opened: Dictionary[int, bool] = {}      ## Ağır vuruşla başlanan
var _jump_left: float = 0.0
var _guard_left: float = 0.0                 ## Parry'ye bastı: karşılayana dek hamlenin geldiği yana bakar
var _guarded: int = 0


class Threat:
	var unseen: float
	var answer: Answer
	var at: float                            ## Yanıt, isabete bu kadar kala
	var answered: bool = false


func _ready() -> void:
	process_physics_priority = -20    # tuşlar oyuncudan ve parry'den önce basılmış olsun


## Üç oyuncu: acemi parry'nin üçte ikisini kaçırır, vuruşlarının arasını açar; usta hiç kaçırmaz; sıradan varsayılanlardır
func play_as(kind: String) -> void:
	match kind:
		"acemi":
			miss_share = 2.0 / 3.0
			tap_gap = Vector2(0.3, 0.6)
		"usta":
			miss_share = 0.0
			dash_share = 0.0
			reaction = Vector2(0.2, 0.2)


func let_go() -> void:
	for action: StringName in TAPPED + [&"move_left", &"move_right", &"move_down"] as Array[StringName]:
		Input.action_release(action)
	_heavy_on = null
	_threats.clear()


func _physics_process(delta: float) -> void:
	var player := _hero()
	_tap_left -= delta
	_jump_left -= delta
	_guard_left -= delta
	for action: StringName in TAPPED:
		if Input.is_action_pressed(action) and (action != &"attack" or _heavy_on == null) and (action != &"jump" or _jump_left <= 0.0):
			Input.action_release(action)
	if player.state == Player.State.DEAD or player.state == Player.State.HURT or not _is_on():
		let_go()
		return
	var enemies := _living()
	_watch(_attackers(), delta)
	var danger := _nearest_danger(player)
	if danger and _answer(player, danger, _threats[danger.get_instance_id()]):
		return
	if _guard_left > 0.0 and _threats.has(_guarded):
		var enemy := instance_from_id(_guarded) as Enemy
		var side := signf(enemy.position.x - player.global_position.x)
		_go(0.0 if _is_falling(enemy) or player.facing == side else side)
		return
	_act(player, enemies)


# Oynadığı yer: bozkır denemesi. Ana oyununki FlawedMainPlayer'da

func _hero() -> Player:
	return world.player


func _is_on() -> bool:
	return world.fight != null


func _living() -> Array[Enemy]:
	return world.fight.living()


func _attackers() -> Array[Enemy]:
	return world.fight.attackers()


## Tehlike yokken: düşman varsa ona, yoksa çıkışa
func _act(player: Player, enemies: Array[Enemy]) -> void:
	if enemies.is_empty():
		_go(1.0)
		_hop(player)
	else:
		_attack(player, enemies)


func _watch(enemies: Array[Enemy], delta: float) -> void:
	for id: int in _threats.keys():
		var known := instance_from_id(id) as Enemy
		if known == null or known.dead or known.hit_in() == INF:
			_threats.erase(id)
	for enemy: Enemy in enemies:
		if _is_falling(enemy) and enemy.hit_in() > SLAM_NOTICE:
			continue
		if not _threats.has(enemy.get_instance_id()):
			var threat := Threat.new()
			threat.unseen = random.randf_range(reaction.x, reaction.y)
			threat.answer = Answer.DASH if random.randf() < dash_share else (Answer.MISSED_PARRY if random.randf() < miss_share else Answer.PARRY)
			threat.at = random.randf_range(0.03, 0.15)
			if threat.answer == Answer.MISSED_PARRY:
				threat.at = random.randf_range(0.24, 0.34) if random.randf() < 0.6 else -1.0
			_threats[enemy.get_instance_id()] = threat
		_threats[enemy.get_instance_id()].unseen -= delta


## Fark edilmiş, oyuncuyu tutacak hamlelerden isabeti en yakını
func _nearest_danger(player: Player) -> Enemy:
	var found: Enemy = null
	for id: int in _threats.keys():
		var enemy := instance_from_id(id) as Enemy
		if _threats[id].unseen > 0.0 or _threats[id].answered:
			continue
		if _is_falling(enemy):
			if absf(enemy.position.x - player.global_position.x) < SLAM_RANGE and (found == null or enemy.hit_in() < found.hit_in()):
				found = enemy
			continue
		var ahead := (player.global_position.x - enemy.position.x) * float(enemy.get(&"facing"))
		if ahead < -4.0 or (enemy is Kormos and ahead > 50.0) or not _is_in_line(enemy, player):
			continue
		if found == null or enemy.hit_in() < found.hit_in():
			found = enemy
	return found


## Balta ve burun kendi yüksekliğinde işler; ok, yolu gövdesine yakın geçiyorsa
func _is_in_line(enemy: Enemy, player: Player) -> bool:
	var archer := enemy as KormosArcher
	if archer == null:
		return absf(player.global_position.y - enemy.position.y) <= 50.0
	var from := archer.global_position + archer._muzzle()
	var way := archer._way()
	if is_instance_valid(archer._arrow) and archer.state != KormosArcher.State.DRAW:
		from = archer._arrow.global_position
		way = archer._arrow.way
	return absf((player.global_position + EnemyAwareness.PLAYER_MIDDLE - from).cross(way)) <= ARROW_REACH


func _is_falling(enemy: Enemy) -> bool:
	return enemy.falling_in < INF


## Yanıtın sırası geldiyse verir; doğruysa başka tuşa basılmaz
func _answer(player: Player, enemy: Enemy, threat: Threat) -> bool:
	if enemy.hit_in() > 0.34:
		return false                         # daha var: vurmayı sürdürür
	_drop_heavy()
	var side := player.facing if _is_falling(enemy) else signf(enemy.position.x - player.global_position.x)
	if player.facing != side and side != 0.0:
		_go(side)
	else:
		_go(0.0)
	if enemy.hit_in() > threat.at:
		return true
	threat.answered = true
	if threat.answer == Answer.DASH or not player.is_on_floor():
		_go(side)
		_tap(&"dash", "dash")
	else:
		_guard_left = 0.2
		_guarded = enemy.get_instance_id()
		_tap(&"parry", "parry" if threat.answer == Answer.PARRY else "missed")
	return true


func _attack(player: Player, enemies: Array[Enemy]) -> void:
	var goal: Enemy = null
	var best := INF
	for enemy: Enemy in enemies:
		var off := enemy.global_position - player.global_position
		var cost := absf(off.x) + (120.0 if off.y < -20.0 else 0.0)
		if cost < best:
			best = cost
			goal = enemy
	if goal == null:
		_go(0.0)
		return
	var gap := goal.global_position - player.global_position
	var side := signf(gap.x)
	if not player.is_on_floor():
		_fall_on(player, gap)
		return
	if gap.y > PLUNGE_DROP and absf(gap.x) < 62.0:   # aşağıda duruyor: üstüne atlar
		_go(side)
		_jump(0.12)
		return
	if absf(gap.x) > STRIKE_RANGE or gap.y < -PLUNGE_DROP:   # uzakta ya da yukarıda: gider, duvara gelince tırmanır
		_drop_heavy()
		_go(side)
		_hop(player)
		if dives and absf(gap.y) < 12.0 and absf(gap.x) < DIVE_RANGE and player.facing == side and goal.hit_in() == INF and player.state == Player.State.MOVE and player.dash.is_full():
			_tap(&"dash", "dive")
		return
	_go(side if player.facing != side else 0.0)
	_strike(goal)


func _strike(goal: Enemy) -> void:
	if _heavy_on:
		if _heavy_on != goal or _hero().combat.move == PlayerCombat.Move.HEAVY and _hero().combat.is_attacking():
			_drop_heavy()
		return
	if opens_heavy and not _opened.has(goal.get_instance_id()):
		_opened[goal.get_instance_id()] = true
		_heavy_on = goal
		counts["heavy"] += 1
		Input.action_press(&"attack")
		return
	if goal.open_left() > 0.55 and not _judged.has(goal.get_instance_id()):
		_judged[goal.get_instance_id()] = true
		if random.randf() < heavy_share:
			_heavy_on = goal
			counts["heavy"] += 1
			Input.action_press(&"attack")
			return
	if goal.open_left() == 0.0:
		_judged.erase(goal.get_instance_id())
	if _tap_left <= 0.0:
		_tap_left = random.randf_range(tap_gap.x, tap_gap.y)
		Input.action_press(&"attack")


## Havada: altındakinin üstüne gelince yere çakılır
func _fall_on(player: Player, gap: Vector2) -> void:
	_go(signf(gap.x) if absf(gap.x) > 6.0 or gap.y < 0.0 else 0.0)   # yukarıdakine tırmanırken yönü bırakmaz
	if player.state == Player.State.PLUNGE or absf(gap.x) > 20.0 or gap.y < PLUNGE_DROP or player.velocity.y < -40.0:
		Input.action_release(&"move_down")
		return
	if not Input.is_action_pressed(&"move_down"):
		Input.action_press(&"move_down")
	elif _tap_left <= 0.0:
		_tap_left = 0.3
		_tap(&"attack", "plunge")


func _hop(player: Player) -> void:
	if player.is_on_wall() and player.is_on_floor():
		_jump(0.25)


## Basılıyken yeniden basılmaz: bırakılmadan yeni zıplama sayılmaz
func _jump(hold: float) -> void:
	if Input.is_action_pressed(&"jump"):
		return
	_jump_left = hold
	Input.action_press(&"jump")


func _drop_heavy() -> void:
	if _heavy_on:
		_heavy_on = null
		Input.action_release(&"attack")


func _tap(action: StringName, kind: String) -> void:
	counts[kind] += 1
	Input.action_press(action)


func _go(direction: float) -> void:
	for action: StringName in [&"move_left", &"move_right"]:
		var wanted := direction != 0.0 and (action == &"move_right") == (direction > 0.0)
		if wanted and not Input.is_action_pressed(action):
			Input.action_press(action)
		elif not wanted:
			Input.action_release(action)
