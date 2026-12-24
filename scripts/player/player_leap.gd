class_name PlayerLeap
extends Node
## Sıçrama taşından kopuş: taşın yanında çıkan dash'in yerini alır. Önü boşsa uzun bir atılış, düşman varsa üstüne iniş.
## Bu düğüm player.tscn'de yoktur: oyuncu ilk taşa yaklaşınca kurulur (of). Taşsız odada hiçbir kodu çalışmaz.
## Kopunca dash'in dokunulmazlığı ve hızı aynen sürer; sonrası açıktır.
## Havada dash geri verildiği için aynı taş, oyuncu bir yere basana, asılana ya da duvara değene dek onu havada yeniden tutmaz:
## sonsuz döngü olmasın.

signal kicked_off                            ## Taştan koptu; henüz yerinden kıpırdamadı
signal landing                               ## Düşmanın üstüne indi: çarpış birazdan başlar

const PATH_STEPS := 8                        ## Düşmana giden yayın yoklandığı parça sayısı
const FOOTING := 5.0                         ## İniş yerinin bu kadar gerisinde de zemin olmalı
const SMASHED_WALLS := &"smashed_walls"      ## Sıçrayışın kırıp geçtiği gövdeler
const LIFT := 2.0                            ## Yay yoklanırken gövde yerden bu kadar kalkık

var direction: float = 1.0
var from_air: bool = false                   ## Süren dash havada başladı: üstünden geçtiği taş onu tutar
var clip: StringName                         ## Son fırlatan nesneden kopuş hareketi (LeapLook.clip)
var kicks: int = 0                           ## Kaç kez fırlatıldı
var target: Enemy                            ## Üstüne inilen; boşsa ileri atılış
var is_landing: bool = false                 ## Süren çarpış bu sıçrayışın inişi
var carries_strike: bool = false             ## Süren havada vuruş bu sıçrayışın içinde: yol aynı kalır
var _stones: Array[LeapStone] = []           ## Yakındakiler
var _thrown_by: int = 0                      ## Son fırlatan taşın kimliği; yere basınca ve asılınca 0
var _rules: LeapSettings
var _time: float = 0.0
var _length: float = 0.0                     ## Uçuşun süresi
var _path: float = 0.0                       ## Yatay yol
var _fast: float = 0.0                       ## İlk atılışın hızı
var _from: Vector2
var _to: Vector2                             ## Düşman ölürse son yeri
var _arc: float = 0.0                        ## Yayın, iki ucunu birleştiren çizginin üstündeki tepesi
var _strikes: bool = false                   ## İnişte çarpar
var _lost: float = 0.0                       ## Geri tuşunun aldığı hız

@onready var _player: Player = get_parent() as Player


static func of(player: Player) -> PlayerLeap:
	if player.leap == null:
		player.leap = PlayerLeap.new()
		player.add_child(player.leap)
		player.combat.hit_aimed.connect(player.leap._shape_slam)
		LeapLines.follow(player)
		var sounds := player.get_node_or_null(^"SwordSounds") as SwordSounds
		if sounds:
			player.leap.kicked_off.connect(sounds.kick_off)
	return player.leap


func come_near(stone: LeapStone) -> void:
	_stones.append(stone)


func go_away(stone: LeapStone) -> void:
	_stones.erase(stone)


func _physics_process(_delta: float) -> void:
	var on_wall := _player.state == Player.State.WALL or _player.wall_hold != null and _player.wall_hold.is_carrying()
	if on_wall or _player.state == Player.State.CLIMB or _player.is_on_floor() and _player.state != Player.State.LEAP:
		_thrown_by = 0


# ---------------- Kopuş ----------------

## Burada başlayan dash sıçrayış olur mu
func catches() -> bool:
	return _stone_here() != null


## Havada başlamış dash bir taşın üstünden geçiyor mu
func catches_passing() -> bool:
	return from_air and catches()


func start(towards: float) -> void:
	var stone := _stone_here()
	_thrown_by = stone.get_instance_id()
	_rules = stone.settings
	clip = stone.look.clip
	kicks += 1
	direction = towards
	is_landing = false
	carries_strike = false
	_time = 0.0
	_lost = 0.0
	_from = _player.global_position
	_player.dash.hand_over()
	_player.movement.drop_jump()
	var foot := stone.global_position
	target = _find_target(foot)
	_strikes = target != null
	if target:
		_to = _landing_spot(target)
		_arc = _arc_to(_to, foot.y)
		_length = _time_to(target)
	else:
		_to = Vector2(foot.x + direction * _rules.distance, foot.y)
		_arc = _arc_over(foot.y - _from.y, _rules.height)
		_length = _rules.time
	_path = absf(_to.x - _from.x)
	_fast = _player.dash.dash_distance / _player.dash.dash_duration
	if target:
		_fast = minf(_fast, _rules.target_burst * _path / _length)
	stone.use(direction)
	kicked_off.emit()
	_player.fx.hitstop(_rules.hitstop)


func _stone_here() -> LeapStone:
	for stone: LeapStone in _stones:
		if is_caught_by(stone):
			return stone
	return null


## Oyuncu şimdi dash'e bassa bu taş onu fırlatır mı
func is_caught_by(stone: LeapStone) -> bool:
	return stone.reaches(_player.global_position) and (_player.is_on_floor() or stone.get_instance_id() != _thrown_by)


## Taşın dibinden `above` yukarıda başlayan yayın bombesi: tepesi taşın dibinden `height`, başladığı yerden en az least_rise
func _arc_over(above: float, height: float) -> float:
	var top := maxf(height, above + _rules.least_rise)
	return (2.0 * top - above + 2.0 * sqrt(top * (top - above))) / 4.0


# ---------------- Uçuş ----------------

## Dash'in süresi: bu sırada dokunulmaz, başka hareket araya girmez
func is_bursting() -> bool:
	return _time < _player.dash.dash_duration - 0.001


func is_protected() -> bool:
	return is_bursting() and _player.dash.invulnerable


func strikes() -> bool:
	return _strikes


func is_over() -> bool:
	return not _strikes and _time >= _length - 0.001


## Uçuşun ineceği yer; orada zemin yoksa daha aşağıya düşer
func lands_at() -> Vector2:
	return _to


## Tepeye daha ne kadar var (birim): aşacağı köşeye tutunmaz
func rise_left() -> float:
	var fall := _to.y - _from.y
	var top := clampf(0.5 - fall / (8.0 * _arc), 0.0, 1.0)
	return 0.0 if _share(_time) >= top else _point(_share(_time)).y - _point(top).y


## Bu karenin hızını verir. Yol, kare hızından bağımsız olsun diye eğrinin iki noktasının farkından çıkar.
## Boşa atılış uçuşun sonunda taşın dibi yüksekliğindedir; daha alçakta zemin varsa oyuncu düşmeyi sürdürür.
## key: yön tuşu (-1, 0, 1); düşmana inişte işlemez
func process(delta: float, key: float) -> void:
	if delta <= 0.0:                         # duraksama
		return
	var next := _time + delta
	if _strikes:
		_player.velocity = _chase(next, delta)
	else:
		_player.velocity = (_point(_share(next)) - _point(_share(_time))) / delta
		_brake(key * direction, delta)
	_time = next


## İlk atılıştan sonra geri tuşu frenler, geri götürmez; ileri tuşu eski hıza döndürür. Tuşsuz: yolun kendisi
func _brake(along: float, delta: float) -> void:
	if is_bursting():
		return
	var step := _player.movement.air_accel * delta
	if along < 0.0:
		_lost = minf(_lost + step, absf(_player.velocity.x))
	elif along > 0.0:
		_lost = maxf(_lost - step, 0.0)
	_player.velocity.x -= direction * minf(_lost, absf(_player.velocity.x))


## Yolun o ana dek alınan payı: önce dash hızında, sonra kalan süreye yayılmış
func _share(time: float) -> float:
	if _path <= 0.0:
		return clampf(time / _length, 0.0, 1.0)
	var burst := _player.dash.dash_duration
	var settle := _rules.settle_time
	var slow := (_path - _fast * (burst + settle / 2.0)) / (_length - burst - settle / 2.0)
	var after := time - burst
	var gone := _fast * time
	if after >= settle:
		gone = _fast * (burst + settle / 2.0) + slow * (after - settle / 2.0)
	elif after > 0.0:
		gone += (slow - _fast) * after * after / (2.0 * settle)
	return gone / _path


func _point(share: float) -> Vector2:
	return _arc_point(_to, _arc, share)


# ---------------- Düşmana ----------------

## foot: taşın ayağı. Uzaklık ve yükseklik oradan ölçülür: havadan geçen de, taşın öbür yanında tutulan da aynı düşmana gider
func _find_target(foot: Vector2) -> Enemy:
	var nearest: Enemy = null
	for enemy: Enemy in _player.get_tree().get_nodes_in_group(Enemy.GROUP_ALL):
		var gap := (enemy.global_position.x - _from.x) * direction
		var off := enemy.global_position - foot
		if not enemy.can_be_leapt_on() or gap <= 0.0 or off.x * direction > _rules.target_range or absf(off.y) > _rules.target_level:
			continue
		if (nearest == null or gap < (nearest.global_position.x - _from.x) * direction) and _is_open_way(enemy, foot.y):
			nearest = enemy
	return nearest


func _time_to(enemy: Enemy) -> float:
	return remap(clampf(absf(enemy.global_position.x - _from.x), _rules.short_range, _rules.target_range),
			_rules.short_range, _rules.target_range, _rules.target_time.x, _rules.target_time.y)


## Düşmanın hemen önü; orası boşluksa (kenarda duruyorsa) kendi yeri
func _landing_spot(enemy: Enemy) -> Vector2:
	var gap := (enemy.global_position.x - _from.x) * direction
	var spot := enemy.global_position - Vector2(direction * minf(_rules.target_gap, gap), 0.0)
	return spot if _has_floor(spot - Vector2(direction * FOOTING, 0.0)) else enemy.global_position


func _has_floor(spot: Vector2) -> bool:
	var ray := PhysicsRayQueryParameters2D.create(spot + Vector2(0.0, -LIFT), spot + Vector2(0.0, LIFT * 2.0), _player.collision_mask)
	return not _player.get_world_2d().direct_space_state.intersect_ray(ray).is_empty()


func _arc_to(to: Vector2, foot_y: float) -> float:
	return _arc_over(maxf(foot_y - _from.y, 0.0), minf(_rules.height, absf(to.x - _from.x) * _rules.target_slope))


func _arc_point(to: Vector2, arc: float, share: float) -> Vector2:
	return _from.lerp(to, share) + Vector2(0.0, -4.0 * arc * share * (1.0 - share))


## Gövde yay boyunca bir duvara takılmadan gidebiliyor mu. Çatlak perde yolu kapatmaz: içinden geçilir
func _is_open_way(enemy: Enemy, foot_y: float) -> bool:
	var walls := _player.get_tree().get_nodes_in_group(SMASHED_WALLS)
	for wall: PhysicsBody2D in walls:
		_player.add_collision_exception_with(wall)
	var open := _is_clear(_landing_spot(enemy), foot_y)
	for wall: PhysicsBody2D in walls:
		_player.remove_collision_exception_with(wall)
	return open


func _is_clear(to: Vector2, foot_y: float) -> bool:
	var arc := _arc_to(to, foot_y)
	var before := _from
	for i in range(1, PATH_STEPS + 1):
		var after := _arc_point(to, arc, float(i) / PATH_STEPS)
		if _player.test_move(Transform2D(0.0, before + Vector2(0.0, -LIFT)), after - before):
			return false
		before = after
	return true


## Düşman yürüdükçe iniş yeri de kayar. Süre dolunca zemine dek dümdüz iner
func _chase(next: float, delta: float) -> Vector2:
	if is_instance_valid(target) and not target.dead:
		_to = _landing_spot(target)
	if next > _length + 0.001:
		return Vector2(0.0, _player.plunge.fall_speed)
	var way := _point(minf(_share(next), 1.0)) - _player.global_position
	return (way / delta).limit_length(_rules.target_speed)


# ---------------- İniş ----------------

func has_landed() -> bool:
	return _strikes and _time > _length / 2.0 and _player.is_on_floor()


## Ayağı uçuş bitmeden de değebilir: indiği yerde kalır, uçuş hızıyla kayıp basamaktan düşmez
func land() -> void:
	_player.velocity.x = 0.0
	if is_instance_valid(target) and target.global_position.x != _player.global_position.x:
		direction = signf(target.global_position.x - _player.global_position.x)
	landing.emit()


## Çarpış isabetini verdi: parry ve dash onun bitmesini beklemez
func frees_landing() -> bool:
	return is_landing and _player.combat.has_slammed()


## İnişteki çakışın hasarı taşın ayarındadır. Bedava vuruş yok: saldırı uyarısı yanan düşmanın canı eksilir, hamlesi sürer
func _shape_slam(victim: Hurtbox, hit: HitData) -> void:
	if _player.combat.move != PlayerCombat.Move.SLAM or not is_landing:
		return
	if _rules.slam_damage > 0:
		hit.damage = _rules.slam_damage
	var enemy := victim.get_parent() as Enemy
	hit.keeps_attack = enemy != null and enemy.is_warning()
