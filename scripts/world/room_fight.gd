class_name RoomFight
extends Node2D
## Bir odanın dövüşünü yürütür: yerinde duranları koyar, çizgi geçilince gelenleri bir kez çağırır, yerlerini seçer.
## Yol hiç kapanmaz: isteyen koşup geçer. Gelmekte olan da sahada sayılır.

signal wave_came(index: int)
signal cleared
signal startled(enemy: Enemy)                ## Yerinde duran biri oyuncuyu fark etti
signal loosed(arrow: Arrow)                  ## Okçu attı
signal trod(enemy: Enemy)                    ## Körmös basamaktan indi ya da çıktı, yere bastı
signal landed(enemy: Enemy)                  ## Gökten indi
signal joined(enemy: Enemy)                  ## Sahaya girdi
signal made(wave: FightWave, group: Array[Enemy], striker: Enemy)   ## Dalganın düşmanları yerinde, daha ağaçta değil; striker: oyuncunun üstüne inen, yoksa boş (GuardTrial)
signal set_off(enemy: Enemy, time: float)    ## Gökten inmeye başladı; time: yere değmesine

const SIGHT := Vector2(1800, 600)            ## Gelen düşman oyuncuyu odanın her yerinden görür; yerinde duran kendi görüşüyle bekler
const NEAREST := 56.0                        ## Giriş oyuncuya bundan yakın
const FARTHEST := 150.0                      ## ve bundan uzak olmaz
const WANTED := Vector2(84, 108)             ## İstenen uzaklık; yer yoksa sınırlar içinde en yakını
const WANTED_ASIDE := Vector2(96, 130)       ## Çakılanların oyuncuyu hedef almayanları: öbür yana, uzağa
const ASIDE := Vector2(90, 150)
const ON_SCREEN := 8.0
const APART := 34.0                          ## İki düşman birbirine bundan yakın inmez
const WANTED_CORNERED := Vector2(112, 116)   ## Bir yanında yer yokken: duvarla arasında kaçacak yer kalsın
const EDGE := 24.0                           ## Odanın kenarına bundan yakın inilmez
const SAME_FLOOR := 40.0                     ## Ayağı floor_y'den en çok bu kadar uzaktaki o kattadır (diz boyu basamak dahil)
const HEADROOM := 44.0                       ## Zemin, bilinen basamağın en çok bu kadar yukarısından aranır: üstteki katta kalmasın
const HIDDEN := 12.0                         ## Yürüyerek giren ekranın kenarından en az bu kadar dışarıda doğar; doğamıyorsa gökten iner
const DOOR_REACH := 320.0                    ## Yürüyecekken gökten inen, girdiği kenardan en çok bu kadar içeri iner
const DOOR_STEP := 8.0                       ## Girişin önündeki zemin bu adımla yoklanır
const DOOR_LEVEL := 20.0                     ## ve bu kadar inip çıkana dek aynı zemin sayılır

var queue := AttackQueue.new()
var ranks := FightRanks.new()
var is_over: bool = false
var _plan: RoomFightPlan
var _tempo: FightTempo
var _power: FightPower
var _entrance: PackedScene
var _player: Player
var _player_floor: float                     ## Oyuncunun son bastığı yükseklik
var _width: float
var _waiting: Array[FightWave] = []
var _coming: int = 0
var _ticks: int = 0
var _stats: Dictionary[EnemyStats, EnemyStats] = {}


## entrance: gelişin biçimi. Yürüyerek gelenlerinki hep EdgeEntrance
func setup(player: Player, plan: RoomFightPlan, tempo: FightTempo, power: FightPower, entrance: PackedScene, room_width: float) -> void:
	_player = player
	_plan = plan
	_waiting = plan.waves.duplicate()
	_player_floor = player.global_position.y
	_tempo = tempo
	_power = power
	_entrance = entrance
	_width = room_width
	queue.max_attackers = tempo.max_attackers
	queue.hit_gap = tempo.hit_gap
	add_child(queue)
	ranks.spacing = tempo.spacing
	ranks.setup(player, living, _can_stand)
	add_child(ranks)


func living() -> Array[Enemy]:
	return queue.living()


func player() -> Player:
	return _player


func tempo() -> FightTempo:
	return _tempo


## Süren hamleler; gökten çakılmakta olanlar da
func attackers() -> Array[Enemy]:
	return queue.attackers()


## Henüz yere basmamış, yolda olan düşman sayısı
func coming() -> int:
	return _coming


func _physics_process(_delta: float) -> void:
	_ticks += 1
	if _player.is_on_floor():
		_player_floor = _player.global_position.y
	if _ticks < 2 or is_over or _player.state == Player.State.DEAD:   # yeni zemin fizikte ilk karede yok
		return
	for wave: FightWave in _waiting.duplicate():
		if _is_due(wave):
			_waiting.erase(wave)
			_call_wave(wave)
			wave_came.emit(_plan.waves.find(wave))
	if _waiting.is_empty() and living().is_empty() and _coming == 0:
		is_over = true
		cleared.emit()


func _is_due(wave: FightWave) -> bool:
	if not wave.spots.is_empty():
		return true
	var foot := _player.global_position
	var there := wave.zone.has_point(foot) if wave.zone.has_area() else foot.x >= wave.past_x
	if wave.standing and not (_player.is_on_floor() and _player.state != Player.State.CLIMB):
		return false
	return there and (wave.most_left < 0 or _left_for(wave) <= wave.most_left)


## O dalganın beklediği düşmanlar, yoldakilerle
func _left_for(wave: FightWave) -> int:
	var left := living()
	if wave.counts_floor:
		left = left.filter(func(enemy: Enemy) -> bool: return absf(enemy.position.y - wave.floor_y) < SAME_FLOOR)
	return left.size() + _coming


func _call_wave(wave: FightWave) -> void:
	if not wave.on_foot.is_empty() and _door_shows(wave):
		_fall_by_door(_make(wave.on_foot), _by_the_door(wave))
	elif not wave.on_foot.is_empty():
		_walk_in(_make(wave.on_foot), wave)
	if wave.enemies.is_empty():
		return
	var group := _make(_with_extra(wave))
	if not wave.spots.is_empty():
		for i in group.size():
			group[i].position = wave.spots[i]
		made.emit(wave, group, null)
		for enemy: Enemy in group:
			_admit(enemy, false)
		return
	var entrance := _fall_entrance(group.size())
	if not wave.lands.is_empty():
		for i in group.size():
			group[i].position = wave.lands[i]
		made.emit(wave, group, null)
		entrance.bring(group, func(_enemy: Enemy) -> void: pass)
		return
	var target := group[0] if entrance.strikes else null
	_place(group, target, wave)
	made.emit(wave, group, target)
	entrance.bring(group, _keep_range.bind(target, group, wave))


## Gökten gelişin düğümü
func _fall_entrance(count: int) -> EnemyEntrance:
	var entrance := _entrance.instantiate() as EnemyEntrance
	_open(entrance, count)
	entrance.stepped_in.connect(landed.emit)
	return entrance


func _open(entrance: EnemyEntrance, count: int) -> void:
	entrance.fight = self
	add_child(entrance)
	entrance.set_off.connect(set_off.emit)
	entrance.stepped_in.connect(func(enemy: Enemy) -> void:
		_coming -= 1
		_admit(enemy))
	_coming += count


## Ekranın kenarından
func _walk_in(group: Array[Enemy], wave: FightWave) -> void:
	var entrance := EdgeEntrance.new()
	_open(entrance, group.size())
	entrance.side = wave.foot_side
	entrance.bring(group, func(enemy: Enemy, x: float) -> void: _stand(enemy, clampf(x, EDGE, _width - EDGE), wave.floor_y))


## Yürüyerek gireceklerin doğacağı yer ekranın içinde kalıyor: odanın o kenarı ekranda (oyuncu kenara yakınken geç çağrılan dalga).
## Orada yoktan belirmesin diye o düşmanlar gökten iner (_fall_by_door); dalga bekletilmez, atlanmaz
func _door_shows(wave: FightWave) -> bool:
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	var edge := view.end.x if wave.foot_side > 0.0 else view.position.x
	var door := clampf(edge + wave.foot_side * EdgeEntrance.OUTSIDE, EDGE, _width - EDGE)
	return (door - edge) * wave.foot_side < HIDDEN


## Dalganın, girdiği kenarın önündeki zemine inen kopyası: yürüyecekleri zeminin kenardan içeri uzanan parçası
func _by_the_door(wave: FightWave) -> FightWave:
	var copy := wave.duplicate() as FightWave
	var door := _width - EDGE if wave.foot_side > 0.0 else EDGE
	var level := _floor_at(door, wave.floor_y)
	var far := door
	while absf(far - door) < DOOR_REACH and absf(_floor_at(far - wave.foot_side * DOOR_STEP, level) - level) <= DOOR_LEVEL:
		far -= wave.foot_side * DOOR_STEP
	copy.ground = Vector2(minf(door, far), maxf(door, far))
	copy.floor_y = level
	return copy


## Yürüyecekken gökten inenler: hiçbiri oyuncunun üstüne inmez, girişin önündeki zeminden dışarı düşmez
func _fall_by_door(group: Array[Enemy], wave: FightWave) -> void:
	var entrance := _fall_entrance(group.size())
	_place(group, null, wave)
	for enemy: Enemy in group:
		_keep_by_door(enemy, group, wave)
	entrance.bring(group, _keep_by_door.bind(group, wave))


func _keep_by_door(enemy: Enemy, group: Array[Enemy], wave: FightWave) -> void:
	_keep_range(enemy, null, group, wave)
	if _fits(enemy.position.x, wave):
		return
	var back := group.find(enemy) * APART * (1.0 if enemy.position.x < wave.ground.x else -1.0)   # zeminin oyuncuya yakın ucu, sırayla içeri
	_stand(enemy, clampf(clampf(enemy.position.x, wave.ground.x, wave.ground.y) + back, wave.ground.x, wave.ground.y), wave.floor_y)


func _with_extra(wave: FightWave) -> Array[PackedScene]:
	var scenes := wave.enemies.duplicate()
	if wave.takes_extra:
		for i in _tempo.extra_enemies:
			scenes.append(wave.enemies[0])
	return scenes


func _make(scenes: Array[PackedScene]) -> Array[Enemy]:
	var group: Array[Enemy] = []
	for scene: PackedScene in scenes:
		var enemy := scene.instantiate() as Enemy
		if not _stats.has(enemy.stats):
			_stats[enemy.stats] = _tempo.tuned(enemy.stats)
		enemy.stats = _stats[enemy.stats]
		_power.prepare(enemy)
		enemy.attack_gate = _may_attack
		group.append(enemy)
	return group


## Ekran dışındaki hamleye başlamaz
func _may_attack(enemy: Enemy, lead: float) -> bool:
	return is_on_screen(enemy) and queue.may_attack(enemy, lead)


static func is_on_screen(enemy: Enemy) -> bool:
	var view := enemy.get_canvas_transform().affine_inverse() * enemy.get_viewport_rect()
	return view.grow(-ON_SCREEN).has_point(enemy.global_position)


## knows_player: dalgayla gelen baştan savaşta, hiç unutmaz. Yerinde duran devriyede başlar
func _admit(enemy: Enemy, knows_player: bool = true) -> void:
	enemy.set(&"facing", -1.0 if _player.global_position.x < enemy.position.x else 1.0)
	add_child(enemy)
	joined.emit(enemy)
	if knows_player:
		((enemy.detector.get_child(0) as CollisionShape2D).shape as RectangleShape2D).size = SIGHT
	if enemy.awareness and knows_player:
		enemy.awareness.stay_alert()
	elif enemy.awareness:
		enemy.awareness.startled.connect(startled.emit.bind(enemy))
	if enemy is KormosArcher:
		(enemy as KormosArcher).loosed.connect(loosed.emit)
	elif enemy is Kormos:
		(enemy as Kormos).trod.connect(trod.emit.bind(enemy))
	queue.add(enemy)


# ---------------- Yer ----------------

## Biri önde, biri arkada; target doluysa o oyuncunun üstünde. Bir yanda yer yoksa öteki yana, birbirinden ayrı
func _place(group: Array[Enemy], target: Enemy, wave: FightWave) -> void:
	var taken: Array[float] = []
	for enemy: Enemy in living():
		taken.append(enemy.position.x)
	var side := _player.facing if target == null else -_player.facing
	var cornered := not (_has_room(-1.0, wave) and _has_room(1.0, wave))
	for enemy: Enemy in group:
		if enemy == target:
			_keep_range(enemy, target, group, wave)
			continue
		var range_wanted := WANTED_ASIDE if target else (WANTED_CORNERED if cornered else WANTED)
		_stand(enemy, _pick_x(side, randf_range(range_wanted.x, range_wanted.y), taken, wave), wave.floor_y)
		taken.append(enemy.position.x)
		side = -side


## Gelirken oyuncu yürüdüyse yeri sınıra kayar; oraya sığmıyorsa yeniden seçilir. target hep oyuncunun üstünde
func _keep_range(enemy: Enemy, target: Enemy, group: Array[Enemy], wave: FightWave) -> void:
	if enemy == target:
		_stand(enemy, clampf(_player.global_position.x, EDGE, _width - EDGE), _player_floor)
		return
	var limits := ASIDE if target else Vector2(NEAREST, FARTHEST)
	var gap := enemy.position.x - _player.global_position.x
	if absf(gap) >= limits.x and absf(gap) <= limits.y:
		return
	var taken: Array[float] = []             # birlikte gelenler ve sahadakiler: üst üste inmesin
	for other: Enemy in living() + group.filter(func(one: Enemy) -> bool: return not one.is_inside_tree()):
		if other != enemy:
			taken.append(other.position.x)
	_stand(enemy, _pick_x(signf(gap), clampf(absf(gap), limits.x, limits.y), taken, wave), wave.floor_y)


func _stand(enemy: Enemy, x: float, near_y: float) -> void:
	enemy.position = Vector2(x, _floor_at(x, near_y))


func _pick_x(side: float, wanted: float, taken: Array[float], wave: FightWave) -> float:
	var here := _player.global_position.x
	var best := here
	var best_cost := INF
	for x in range(ceili(maxf(EDGE, here - FARTHEST)), floori(minf(_width - EDGE, here + FARTHEST)) + 1):
		var gap := absf(x - here)
		if gap < NEAREST:
			continue
		var cost := absf(gap - wanted)
		cost += 500.0 if signf(x - here) != side else 0.0
		cost += 1000.0 if taken.any(func(other: float) -> bool: return absf(other - x) < APART) else 0.0
		cost += 0.0 if _fits(x, wave) else 2000.0
		if cost < best_cost:
			best_cost = cost
			best = x
	return best


## Oyuncunun o yanında inecek yer var mı
func _has_room(side: float, wave: FightWave) -> bool:
	return _fits(_player.global_position.x + side * NEAREST, wave)


## Oyuncunun bastığı yükseklikte zemin
func _can_stand(x: float) -> bool:
	return x >= EDGE and x <= _width - EDGE and absf(_floor_at(x, _player_floor) - _player.global_position.y) < FightRanks.LEVEL


func _fits(x: float, wave: FightWave) -> bool:
	return x >= wave.ground.x and x <= wave.ground.y


## near_y basamağının biraz üstünden aşağı ilk zemin; yüksek odada üstteki kat aranmaz
func _floor_at(x: float, near_y: float) -> float:
	var top := maxf(near_y - HEADROOM, 4.0)
	var ray := PhysicsRayQueryParameters2D.create(Vector2(x, top), Vector2(x, top + 600.0), 1)
	return get_world_2d().direct_space_state.intersect_ray(ray).get("position", Vector2(x, near_y)).y
