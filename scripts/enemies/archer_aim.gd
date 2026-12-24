class_name ArcherAim
extends RefCounted
## Okçu'nun nişanı: açı, kilit ve atabileceği yer. Görüş ışını ile okun yolu aynıdır: gördüğünü vurur, vuramadığını görmez.
## Germede oyuncuyu izler; kilitlenince açı değişmez, ok oyuncunun aynı şeyi sürdürürse olacağı yere gider. Açı radyan, yukarı artı.

const CHEST := Vector2(0, -19)
const STEP := 8.0                            ## Atacak yer bu aralıkla aranır
const POINT_BLANK := 34.0                    ## Aynı yükseklikteki oyuncu bundan yakınsa bu uzaklıktaymış gibi nişan alır: dibindekinden kaçmaz
const MEETINGS := 3                          ## Buluşma yeri bu kadar adımda hesaplanır
const WAY_STEPS := 4                         ## Oyuncunun gideceği yol bu kadar parçada yoklanır
const LEAP_FALL := 64.0                      ## Sıçrayışın bittiği yerden zemin bundan derinse arada bir yere atılır
const AIR_MEMORY := 0.8                      ## Oyuncunun havada geçirdiği pay bu sürede ortalanır (sn)
const HOPPING := 0.7                         ## Payı bundan çoksa hiç yere basmıyordur: durmadan zıplıyor ya da taştan taşa gidip geliyor
const HOP_DIP := 12.0                        ## Zıplayışının tepesinden bu kadar aşağısı: vaktinin çoğu orada geçer

var angle: float = 0.0
var is_locked: bool = false
var _air: float = 0.0                        ## Oyuncunun son sırada havada geçirdiği pay
var _peak: float = INF                       ## Süren zıplayışının en yüksek yeri (ayağının y'si)
var _top: float = INF                        ## Bir öncekinin
var _archer: KormosArcher
var _data: ArcherStats
var _pose: AimPose
var _limit: float


func _init(archer: KormosArcher, data: ArcherStats, pose: AimPose) -> void:
	_archer = archer
	_data = data
	_pose = pose
	_limit = deg_to_rad(data.aim_limit)


# ---------------- Ölçü ----------------

## Okun ucu. root: Okçu'nun ayağı, side: baktığı yan
func tip(root: Vector2, side: float, at: float) -> Vector2:
	var off := _pose.tip_at(at)
	return root + Vector2(off.x * side, -off.y)


## Okun uçtuğu yön
func way(side: float, at: float) -> Vector2:
	return Vector2(side * cos(at), -sin(at))


func _angle_to(root: Vector2, side: float, spot: Vector2) -> float:
	var off := Vector2((spot.x - root.x) * side, root.y - spot.y)
	if absf(off.y + EnemyAwareness.PLAYER_MIDDLE.y) <= _data.level_range:
		off.x = maxf(off.x, POINT_BLANK)
	return _pose.angle_to(off)


func _side_of(root: Vector2, spot: Vector2) -> float:
	return signf(spot.x - root.x) if spot.x != root.x else _archer.facing


# ---------------- Yol ----------------

## Oku oraya varır: açı sınırın içinde, yol açık
func can_hit(root: Vector2, spot: Vector2) -> bool:
	var side := _side_of(root, spot)
	var wanted := _angle_to(root, side, spot)
	return absf(wanted) <= _limit and _is_clear(root, side, wanted, spot)


## Orayı görür. Tam üstündekine ya da altındakine atamaz ama onu bilir
func can_see(root: Vector2, spot: Vector2) -> bool:
	var side := _side_of(root, spot)
	return _is_clear(root, side, clampf(_angle_to(root, side, spot), -_limit, _limit), spot)


## Gövdeden okun ucuna, oradan hedefe. Yayının içindekine bakarken arkasındaki duvar görüşü kesmez
func _is_clear(root: Vector2, side: float, at: float, spot: Vector2) -> bool:
	var from := tip(root, side, at)
	var chest := root + CHEST
	if chest.distance_to(spot) < chest.distance_to(from):
		return _is_free(chest, spot)
	return _is_free(chest, from) and _is_free(from, spot)


func _is_free(from: Vector2, to: Vector2) -> bool:
	return HitPath.is_free(_archer.get_world_2d(), from, to)


## Kendi zemininde, oradan orayı vurabileceği en yakın x; yoksa INF. Duvar ve kenar aramayı keser
func find_stand(spot: Vector2) -> float:
	var here := _archer.global_position
	var first := _side_of(here, spot)
	var sides: Array[float] = [first, -first]
	for i in range(1, floori(_data.stand_reach / STEP) + 1):
		for side: float in sides.duplicate():
			var root := here + Vector2(side * i * STEP, 0.0)
			if not _can_step(root, side):
				sides.erase(side)
			elif can_hit(root, spot):
				return root.x
	return INF


func _can_step(root: Vector2, side: float) -> bool:
	var edge := root + Vector2(side * _data.awareness.edge_gap, -2.0)
	return not _is_free(edge, edge + Vector2(0.0, 8.0)) and not _archer.test_move(Transform2D(0.0, root - Vector2(side * STEP, 0.0)), Vector2(side * STEP, 0.0))


# ---------------- Nişan ----------------

## Savaşta her karede: hiç yere basmıyor mu, ne kadar yükseliyor
func watch(player: Player, delta: float) -> void:
	var stands := _is_held(player)
	_air = lerpf(_air, float(not stands), minf(delta / AIR_MEMORY, 1.0))
	if not stands:
		_peak = minf(_peak, player.global_position.y)
	elif _peak < INF:
		_top = _peak if _air > HOPPING else INF
		_peak = INF


func _is_held(player: Player) -> bool:
	return player.is_on_floor() or player.state == Player.State.WALL or player.state == Player.State.CLIMB


## Oyuncuyu olduğu yerde nişanlar
func begin(player: Player) -> void:
	is_locked = false
	angle = clampf(_angle_to(_archer.global_position, _archer.facing, player.global_position + EnemyAwareness.PLAYER_MIDDLE), -_limit, _limit)


## Germede her karede. left: atışa kalan süre. player boşsa (görmüyorsa) nişan son yerinde kalır
func follow(player: Player, left: float) -> void:
	if is_locked:
		return
	var root := _archer.global_position
	if player and (player.global_position.x - root.x) * _archer.facing > 0.0:
		var wanted := clampf(_angle_to(root, _archer.facing, _open_spot(player)), -_limit, _limit)
		if _is_free(root + CHEST, tip(root, _archer.facing, wanted)):   # yayın ucu zeminin içine girmez
			angle = wanted
	is_locked = left <= _data.lock_time


## Buluşma yerine ok varamıyorsa (araya kendi basamağının köşesi giriyor, açı çok dik) oyuncunun oraya giderken geçeceği, okun
## varabildiği son yer: ok Okçu'nun ayağının dibine saplanmaz, oyuncunun arkasından geçer
func _open_spot(player: Player) -> Vector2:
	var root := _archer.global_position
	var here := player.global_position + EnemyAwareness.PLAYER_MIDDLE
	var there := meeting(player)
	for i in WAY_STEPS:
		var spot := there.lerp(here, float(i) / WAY_STEPS)
		if (spot.x - root.x) * _archer.facing > 0.0 and can_hit(root, spot):
			return spot
	return here


## Şimdi kilitlense, oyuncu aynı hızla sürdürürse okun onu bulacağı yer
func meeting(player: Player) -> Vector2:
	var root := _archer.global_position
	var spot := player.global_position + EnemyAwareness.PLAYER_MIDDLE
	for i in MEETINGS:
		var from := tip(root, _archer.facing, clampf(_angle_to(root, _archer.facing, spot), -_limit, _limit))
		spot = _later(player, _data.lock_time + from.distance_to(spot) / _data.arrow.speed) + EnemyAwareness.PLAYER_MIDDLE
	return spot


## Oyuncunun ayağı o kadar sonra nerede. Durmadan zıplayan indiği yerde değil, çıktığı yükseklikte karşılanır: zıplamak tek
## başına zırh değildir, çizgiyi görünce yerde kalan kurtulur
func _later(player: Player, time: float) -> Vector2:
	var spot := _landed(player, time)
	return Vector2(spot.x, minf(_peak, _top) + HOP_DIP) if _air > HOPPING else spot


## Duvara dayanır, havadaysa iner. Taştan sıçrayan havada savunamaz: ineceği yere atılır
func _landed(player: Player, time: float) -> Vector2:
	if player.state == Player.State.LEAP:
		return _floor_under(player, player.leap.lands_at(), LEAP_FALL)
	var run := Vector2(clampf(player.velocity.x, -_data.lead_speed, _data.lead_speed) * time, 0.0)
	var hit := KinematicCollision2D.new()
	if run.x != 0.0 and player.test_move(player.global_transform.translated(Vector2(0.0, -1.0)), run, hit):
		run = hit.get_travel()
	var foot := player.global_position + Vector2(run.x, 0.0)
	if _is_held(player):
		return foot
	var fall := player.movement.drop_after(player.velocity.y, time)
	return _floor_under(player, foot, fall) if fall > 0.0 else foot + Vector2(0.0, fall)


## Oradan en çok `drop` aşağıdaki zemin; yoksa o kadar aşağısı
func _floor_under(player: Player, foot: Vector2, drop: float) -> Vector2:
	var ray := PhysicsRayQueryParameters2D.create(foot + Vector2(0.0, -2.0), foot + Vector2(0.0, drop), HitPath.SOLID)
	return player.get_world_2d().direct_space_state.intersect_ray(ray).get("position", foot + Vector2(0.0, drop))
