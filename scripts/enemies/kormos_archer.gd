class_name KormosArcher
extends Enemy
## Okçu Körmös: menzile yürür, diz çöküp gerer, bel üstünden tek ok atar. Geri kaçmaz; her isabet hamlesini keser.
## Nişan alan, ok kilitlenmeden arkasına geçilirse yayı gerili döner, nişanı yeniden alır; kilitten sonra dönmez.
## Ekran dışındayken germez; kilitlendikten sonra dışında kalırsa yayı indirir (nişan alan).
## Oku karşılanınca sersemlemez, ok kırılır. Gökten de inebilir (MountainEntrance): dizinin üstüne iner, doğrulur.
## Farkındalığı varsa (EnemyAwareness) görene kadar basamağında gezinir, görünce beklemeden gerer.
## Nişan alıyorsa (ArcherStats.aims) ok oyuncunun olduğu yüksekliğe gider; kapalıysa hep düz.

signal state_changed(state: State)
signal loosed(arrow: Arrow)

const BODY := 14.0                           ## Ok bu kadar geçince arkasında kalmıştır
const FRONT := 8.0                           ## Gövdenin önü: ok ortasına varmadan değer
const PATH_STEP := 16.0
const RANGE_SLACK := 8.0                     ## Duran, oyuncu bu kadar daha uzaklaşınca yürür: sınırda titremesin
const THINK_TIME := 0.2                      ## Atacak yeri bu kadar arayla yeniden arar (sn)
const TURN_DEAD := 10.0                      ## Oyuncu bu kadar arkaya geçmeden dönmez: tepesinde zıplayanda titremesin
const TURN_LEFT := 0.45                      ## Dönüşten sonra oka en az bu kadar kalır (sn): dönüş ve çizgi görülür
const TURN_WAIT := 0.65                      ## Uzayan ok başka bir isabetin üstüne düşerse boş anı en çok bu kadar bekler (sn)
const TURNS := 2                             ## Bir germede en çok

enum State { IDLE, WALK, DRAW, LOOSE, RECOVER, HURT, LAND }

@export var arrow_scene: PackedScene

var state: State = State.IDLE
var facing: float = -1.0
var aim: ArcherAim                           ## Nişanı; almıyorsa boş
var _line: AimLine
var _stand: float = INF                      ## Atabilmek için gittiği yer; yoksa INF
var _think_in: float = 0.0
var _timer: float = 0.0
var _cooldown: float = 0.0
var _stop: float = 0.0                       ## Bu okçunun durduğu uzaklık
var _arrow: Arrow                            ## Havadaki oku
var _turns: int = 0                          ## Bu germede kaç kez döndü
var _held: float = 0.0                       ## Dönüşte resmin vardığı yer: süre uzayınca yay geri gevşemez

@onready var visual: ArcherVisual = $Visual
@onready var _data: ArcherStats = stats as ArcherStats
@onready var _body_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	super()
	_stop = randf_range(_data.stop_range.x, _data.stop_range.y)
	(($Detector/CollisionShape2D as CollisionShape2D).shape as RectangleShape2D).size.x = _data.stop_range.y * 3.0
	if _data.aims:
		aim = ArcherAim.new(self, _data, visual.aim_figure.pose)
		_line = AimLine.of(self, _data)
	_face(facing)


func _physics_process(delta: float) -> void:
	if dead:
		return
	apply_gravity(delta)
	_timer -= delta
	_cooldown -= delta
	var walking := 0.0
	if aim and awareness.is_fighting() and target():
		aim.watch(target(), delta)
	match state:
		State.IDLE, State.WALK:
			walking = _approach(delta)
		State.DRAW:
			if aim and aim.is_locked and not _on_screen(0.0):
				_enter(State.IDLE)               # kilitlendikten sonra ekranın dışında kaldı: yayı indirir, görünmeden ok atmaz
			else:
				if aim:
					_turn_after()
					_take_aim()
				if _timer <= 0.0:
					_loose()
				_advance(State.LOOSE)
		State.LOOSE:
			_advance(State.RECOVER)
		State.RECOVER, State.HURT, State.LAND:
			_advance(State.IDLE)
	velocity.x = walking * _data.walk_speed if walking != 0.0 else move_toward(velocity.x, 0.0, _data.push_friction * delta)
	move_and_slide()
	if walking != 0.0:
		visual.walk(absf(get_position_delta().x))
	elif state >= State.DRAW and state <= State.RECOVER:
		if aim:
			visual.aim(_shot_time(), aim.angle)
		else:
			visual.shoot(_shot_time())
	elif state == State.LAND:
		visual.rise(_timer)


func is_warning() -> bool:
	return state == State.DRAW


func open_left() -> float:
	return _timer if state in [State.RECOVER, State.HURT, State.LAND] else 0.0


## Germede: atışa kalan + okun yolu. Ok havadayken: varışına kalan. İkisi birden olabilir (okçu oku varmadan yeniden
## gerer): sıradaki isabet hangisiyse o
func hit_in() -> float:
	if falling_in < INF:
		return falling_in
	var flying := _flight(_arrow.global_position, _arrow.way) if is_instance_valid(_arrow) and _arrow.state == Arrow.State.FLYING else INF
	if state == State.DRAW:
		return minf(flying, maxf(_timer, 0.0) + _flight(global_position + _muzzle(), _way()))
	return flying


## Oyuncu okun yolunda yürüyebilir
func hit_slack() -> float:
	return 0.1


func take_hit(hit: HitData) -> void:
	super(hit)
	if not dead:
		_enter(State.HURT)


## Dizinin üstüne iner, doğrulur
func land(time: float) -> void:
	_enter(State.LAND)
	_timer = time
	visual.rise(_timer)


func is_landing() -> bool:
	return state == State.LAND


## Ok kırılır; kendisi uzaktadır, sersemlemez. İnişi karşılanınca sersemler
func parried(by: Node2D, rules: ParrySettings) -> void:
	if state == State.LAND:
		shaken(signf(global_position.x - by.global_position.x), rules.push, rules.stagger_time)
	elif is_instance_valid(_arrow):
		_arrow.break_apart()


func shaken(direction: float, push: float, time: float) -> void:
	super(direction, push, time)
	_enter(State.HURT)
	_timer = time
	velocity.x = direction * ParrySettings.launch_speed(push, _data.push_friction)


## Ucun oyuncuya değmesi, yol boyunca; gövdesinin üstündeyken 0, arkasında kaldıysa INF
func _flight(from: Vector2, way: Vector2) -> float:
	var p := target()
	if p == null:
		return INF
	var gap := (p.global_position + EnemyAwareness.PLAYER_MIDDLE - from).dot(way)
	return INF if gap < -BODY else maxf(gap - FRONT, 0.0) / _data.arrow.speed


## Okun ucu (köke göre) ve yönü
func _muzzle() -> Vector2:
	return aim.tip(Vector2.ZERO, facing, aim.angle) if aim else Vector2(_data.muzzle.x * facing, _data.muzzle.y)


func _way() -> Vector2:
	return aim.way(facing, aim.angle) if aim else Vector2(facing, 0.0)


func has_line_to(spot: Vector2) -> bool:
	return aim.can_see(global_position, spot) if aim else super(spot)


func _approach(delta: float) -> float:
	if awareness and not awareness.is_fighting():
		return _roam(delta)
	var p := target()
	if p == null or p.state == Player.State.DEAD:
		_enter(State.IDLE)
		return 0.0
	var gap := p.global_position - global_position
	_face(signf(gap.x))
	if aim:
		return _hunt(p, delta)
	var level := absf(gap.y) <= _data.level_range
	var far := _is_far(gap.x)
	if far and level and is_on_floor() and _way_is_flat(gap.x) and not test_move(global_transform, Vector2(facing, 0.0)):
		_enter(State.WALK)
		return facing
	_enter(State.IDLE)
	if _cooldown <= 0.0 and p.is_on_floor() and absf(gap.x) <= _data.stop_range.y + RANGE_SLACK and level and sees_target() and _on_screen() and is_on_floor():
		_start_draw()
	return 0.0


## Nişan alan: gördüğü anda gerer. Atamıyorsa atabileceği yere, iki atış arasında menziline yürür
func _hunt(p: Player, delta: float) -> float:
	var can := sees_target() and aim.can_hit(global_position, p.global_position + EnemyAwareness.PLAYER_MIDDLE)
	if can and _cooldown <= 0.0 and is_on_floor() and _on_screen() and _start_draw():
		return 0.0
	var side := _side_to_range(p) if can else _side_to_stand(delta)
	if side == 0.0 or not is_on_floor() or not awareness.is_open(side):
		_enter(State.IDLE)
		return 0.0
	_face(side)
	_enter(State.WALK)
	return side


## Menziline girmek için yürüyeceği yan; oradan da atabilecekse
func _side_to_range(p: Player) -> float:
	var step := global_position + Vector2(facing * ArcherAim.STEP, 0.0)
	return facing if _is_far(p.global_position.x - global_position.x) and aim.can_hit(step, p.global_position + EnemyAwareness.PLAYER_MIDDLE) else 0.0


## Oyuncuyu son gördüğü yeri vurabileceği yere
func _side_to_stand(delta: float) -> float:
	_think_in -= delta
	if _think_in <= 0.0:
		_think_in = THINK_TIME
		var spot := awareness.last_seen + EnemyAwareness.PLAYER_MIDDLE
		_stand = INF if aim.can_hit(global_position, spot) else aim.find_stand(spot)
	var way := _stand - global_position.x
	return 0.0 if _stand == INF or absf(way) < 1.0 else signf(way)


func _is_far(gap: float) -> bool:
	return absf(gap) > _stop + (0.0 if state == State.WALK else RANGE_SLACK) or not _on_screen()


## Saldırı sırası varsa gerer
func _start_draw() -> bool:
	if aim:
		aim.begin(target())
	var flight := _flight(global_position + _muzzle(), _way())
	if not _may_attack(_data.draw_time + (0.0 if flight == INF else flight)):
		return false
	_enter(State.DRAW)
	return true


## Ok kilitlenmeden arkasına geçen oyuncuya yayı gerili döner: o yandan vurabiliyorsa
func _turn_after() -> void:
	var p := target()
	if p == null or aim.is_locked or _turns >= TURNS or _timer <= _data.lock_time or not sees_target():
		return
	if (p.global_position.x - global_position.x) * facing > -TURN_DEAD or not aim.can_hit(global_position, p.global_position + EnemyAwareness.PLAYER_MIDDLE):
		return
	_turns += 1
	_held = _shot_time()
	_face(-facing)
	aim.begin(p)
	visual.turn()
	if _timer < TURN_LEFT:
		_timer = _free_time(TURN_LEFT)


## `least`ten sonra, saldırı sırasının öteki isabetlerden uzak bulduğu ilk an; bulamazsa `least`
func _free_time(least: float) -> float:
	var flight := _flight(global_position + _muzzle(), _way())
	var extra := 0.0
	while extra < TURN_WAIT and not _may_attack(least + flight + extra):
		extra += 1.0 / 60.0
	return least + (extra if extra < TURN_WAIT else 0.0)


## Kilitlenene dek oyuncuyu izler; kilitlenince çizgi yanar
func _take_aim() -> void:
	if aim.is_locked:
		return
	aim.follow(target() if sees_target() else null, _timer)
	if aim.is_locked:
		_line.open(_muzzle(), _way())


## Devriye ve arama
func _roam(delta: float) -> float:
	_face(awareness.look)
	var pace := _stride_to(awareness.pace, delta)
	_enter(State.WALK if pace != 0.0 else State.IDLE)
	return pace / _data.walk_speed


func way_to_halt(ahead: float = 0.0) -> float:
	return visual.way_to_halt(ahead)


## Ekranın en az `margin` içinde. Nişan alan yukarıda ya da aşağıda da kalabilir: gövdesinin ortasına bakılır
func _on_screen(margin: float = 8.0) -> bool:
	var view := get_viewport().get_canvas_transform().affine_inverse() * get_viewport_rect()
	if aim:
		return view.grow(-margin).has_point(global_position + ArcherAim.CHEST)
	return global_position.x > view.position.x + margin and global_position.x < view.end.x - margin


## Oyuncuya dek zemin sürüyor. Arada çukur varsa yerinde kalır: kenarına dek gelirse atacak uzaklığı kalmaz
func _way_is_flat(gap: float) -> bool:
	var space := get_world_2d().direct_space_state
	for i in range(1, int(absf(gap) / PATH_STEP) + 1):
		var spot := global_position + Vector2(facing * i * PATH_STEP, -4.0)
		if space.intersect_ray(PhysicsRayQueryParameters2D.create(spot, spot + Vector2(0.0, 12.0), 1)).is_empty():
			return false
	return true


func _loose() -> void:
	_arrow = arrow_scene.instantiate() as Arrow
	_arrow.setup(self, _data.arrow, _way())
	_arrow.position = position + _muzzle()
	get_parent().add_child(_arrow)
	loosed.emit(_arrow)


## Germenin başından beri geçen süre; resim bununla yürür
func _shot_time() -> float:
	var end := 0.0
	var phases: Array[float] = [_data.draw_time, _data.loose_time, _data.recover_time]
	for i in state - State.DRAW + 1:
		end += phases[i]
	return maxf(end - maxf(_timer, 0.0), _held)


func _advance(next: State) -> void:
	if _timer <= 0.0:
		var late := _timer
		_enter(next)
		_timer += late


func _enter(next: State) -> void:
	if next == state and next != State.HURT:
		return
	var previous := state
	state = next
	if _line:
		_line.close()
	match next:
		State.DRAW:
			_timer = _data.draw_time
			_turns = 0
			_held = 0.0
		State.LOOSE:
			_timer = _data.loose_time
		State.RECOVER:
			_timer = _data.recover_time
		State.HURT:
			_timer = _data.hurt_time
			visual.hurt()
		State.IDLE:
			if previous >= State.DRAW and previous != State.LAND:
				_cooldown = _data.attack_cooldown + (randf() * _data.cooldown_spread if _data.cooldown_spread > 0.0 else 0.0)
			visual.stand()
	state_changed.emit(next)


func _face(direction: float) -> void:
	if direction != 0.0:
		facing = direction
		visual.face(facing)


func _die() -> void:
	if _line:
		_line.close()
	super()


func _on_hit(direction: float) -> void:
	visual.flash(direction)


func _show_hit() -> void:
	pass  # parlama ve kül _on_hit içinde: vuruşun yönü gerekir


func corpse() -> Sprite2D:
	return visual.corpse()


func _show_death() -> Tween:
	return visual.dissolve()


func _show_alive() -> void:
	visual.restore()


func _on_respawn() -> void:
	velocity = Vector2.ZERO
	_cooldown = 0.0
	_enter(State.IDLE)
