class_name Boar
extends Enemy
## Kül Domuzu (tasarim.md, 8. bölüm; ilk sürüm: yalnız koşu, diş yok). Koşusu parry ile karşılanır.
## Görür → yeri eşeler, oyuncuya döner → donar, gözü yanar, yönü kilitlenir → koşar → kayar → soluklanır (açığı) → geri yürür.
## Farkındalığı varsa (EnemyAwareness) görene kadar devriye atar; oyuncu başka yükseklikteyken koşmaz, gezinir.
## Koşarken yalnız ön yarısı çarpar; kenardan düşmez, duvara çarparsa uzun süre açık kalır. Ötekilerin içinden geçer.
## Barikatı (CrackedWall.boar_breaks) kırar ve yine çarpmış sayılır.

signal crashed                               ## Duvara tosladı
signal state_changed(state: State)

const SKID_SPEED := 40.0                     ## Bunun altında kayarken toz kalkmaz

enum State { IDLE, BACK, PAW, HOLD, RUN, SKID, PANT, STAGGER }

var state: State = State.IDLE
var facing: float = -1.0
var entering: bool = false                   ## Ekranın kenarından dalıyor: görününce koşuya hazırlanır (EdgeEntrance)
var _timer: float = 0.0
var _cooldown: float = 0.0
var _crowded: float = 0.0                    ## Koşu için fazla yakın oyuncudan kaçtığı süre
var _goal: float = 0.0                       ## Koşunun bittiği x
var _crashed: bool = false
var _front: float = 0.0                      ## Vuruş alanının önü: burun + bir karelik yol, çünkü motor teması bir kare geç bildirir
var _touching: bool = false                  ## Burnu önceki karede de birine değiyordu
var _iron_broken: bool = false               ## Demir yüzü parry ile kırıldı; yeniden doğana dek geri gelmez
var _breaking: bool = false                  ## Karşılandı, demiri akkor: donma bitince kırılacak
var _parry: ParrySettings                    ## Doluysa koşusu karşılandı: yediği vuruş sersemliği kısaltmaz

@onready var visual: BoarVisual = $Visual
@onready var tusks: Area2D = $Tusks
@onready var _tusks_shape: CollisionShape2D = $Tusks/CollisionShape2D
@onready var _body_shape: CollisionShape2D = $CollisionShape2D
@onready var _data: BoarStats = stats as BoarStats


func _ready() -> void:
	super()
	(($Detector/CollisionShape2D as CollisionShape2D).shape as RectangleShape2D).size.x = _data.sight_range * 2.0
	_front = _data.hit_front + _data.run_speed / Engine.physics_ticks_per_second
	(_tusks_shape.shape as RectangleShape2D).size = Vector2(_front + _data.hit_back, _data.hit_height)
	_face(facing)


func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	if dead:                                 # koşarken ölen kayarak dağılır
		velocity.x = move_toward(velocity.x, 0.0, _brake() * delta)
		_move()
		return
	if _breaking and delta > 0.0:
		_break_iron()
	_timer -= delta
	_cooldown -= delta
	var pace := 0.0
	match state:
		State.IDLE, State.BACK:
			pace = _trot_in() if entering else _wait_for_player(delta)
		State.PAW:
			if target():
				_face(signf(target().global_position.x - global_position.x))
			_advance(State.HOLD)
		State.HOLD:
			_advance(State.RUN)
		State.RUN:
			_chase()
			# Burun değdiği ilk kare yalnız karşılanabilir, hasar sonrakinde: temas görünmeden vurmasın
			_touching = damage_overlapping(tusks, _data.damage, 0, self, not _touching)
			if state == State.RUN:           # karşılanmış olabilir
				if (_goal - global_position.x) * facing <= 0.0 or _timer <= 0.0:
					_enter(State.SKID)
		State.SKID:
			_advance(State.PANT)
		State.PANT:
			_advance(State.IDLE)
		State.STAGGER:
			if _parry and _parry.push_dust and delta > 0.0 and absf(velocity.x) > SKID_SPEED:
				visual.skid_dust(_parry.push_dust, signf(velocity.x), delta)
			_advance(State.IDLE)
	if state == State.RUN:
		velocity.x = facing * _data.run_speed
	elif state == State.SKID:
		velocity.x = move_toward(velocity.x, 0.0, _brake() * delta)
	elif pace != 0.0:
		velocity.x = pace * (_data.enter_speed if entering else _data.walk_speed)
	else:
		velocity.x = move_toward(velocity.x, 0.0, _data.push_friction * delta)
	_move()
	if state == State.RUN and is_on_wall():
		_crash()
	match state:
		State.BACK, State.RUN:
			visual.travel(get_position_delta().x * facing)
		State.PAW:
			visual.paw(1.0 - maxf(_timer, 0.0) / _data.paw_time)
		State.SKID:
			if delta > 0.0 and absf(velocity.x) > SKID_SPEED:
				visual.skid_dust(visual.run_dust, facing, delta)


func take_hit(hit: HitData) -> void:
	var speed := velocity.x
	if _iron_broken:
		hit.damage += _data.broken_bonus
	super(hit)
	if dead:
		velocity.x = speed if state == State.RUN else 0.0
		return
	if state == State.RUN:
		velocity.x = speed                   # koşarken durmaz
		return
	var push := _data.crush_push if hit.crushing else _data.light_push
	if _parry:
		push *= _parry.hit_push_share
	velocity.x = hit.direction * ParrySettings.launch_speed(push, _data.push_friction)
	if not hit.crushing:
		return
	if _parry:
		_timer = maxf(_timer, _data.stagger_time)
	else:
		_enter(State.STAGGER)


## Soluklanırken (duvara çarpınca da) ve sersemken açık
func open_left() -> float:
	return _timer if state == State.PANT or state == State.STAGGER else 0.0


func is_warning() -> bool:
	return visual.eye_lit()


## Barikatı kıracak hızda: koşarken ve koşunun sonunda hızla kayarken
func is_ramming() -> bool:
	return not dead and (state == State.RUN or (state == State.SKID and absf(velocity.x) >= _data.ram_speed))


## Barikata tosladı (SmashWatch kırdı): duvara çarpmış sayılır, uzun süre açık kalır
func ram() -> void:
	_crash()


## Koşanın üstünden atlanır
func can_be_leapt_on() -> bool:
	return not dead and state != State.RUN


func hit_in() -> float:
	match state:
		State.PAW:
			return _timer + _data.hold_time + _run_left()
		State.HOLD:
			return _timer + _run_left()
		State.RUN:
			return _run_left()
	return INF


func hit_slack() -> float:
	return 0.2


## Burnunun oyuncuya varmasına kalan süre; oyuncu arkasında kaldıysa INF
func _run_left() -> float:
	var p := target()
	var gap := (p.global_position.x - global_position.x) * facing if p else -1.0
	return INF if gap < 0.0 else maxf(gap - _data.hit_front, 0.0) / _data.run_speed


## Koşusu karşılandı: burnu kılıca değer, çırağın önünde durur, geri teper ve uzun süre açık kalır.
## İlkinde demir yüzü donma boyunca akkordur, donma bitince kırılır
func parried(by: Node2D, rules: ParrySettings) -> void:
	_parry = rules
	var side := -facing
	move_and_collide(Vector2(by.global_position.x + side * _data.clash_gap - global_position.x, 0.0))
	_enter(State.STAGGER)
	_timer = rules.stagger_time
	_breaking = not _iron_broken
	velocity.x = side * ParrySettings.launch_speed(_data.break_push if _breaking else rules.push, _data.push_friction)
	visual.clash(rules, _breaking)


## Koşan domuzu durdurmaz
func shaken(direction: float, push: float, time: float) -> void:
	super(direction, push, time)
	if state == State.RUN or _breaking:
		return
	if _parry == null:
		_enter(State.STAGGER)
		_timer = time
	velocity.x = direction * ParrySettings.launch_speed(push, _data.push_friction)


## Demir yüz parçalanır; parçalar yakındaki öteki düşmanlara çarpar, onları sersemletir
func _break_iron() -> void:
	_breaking = false
	_iron_broken = true
	visual.shatter(_data.break_feel)
	var circle := CircleShape2D.new()
	circle.radius = _data.shard_range
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, hurtbox.global_position)
	query.collision_mask = hurtbox.collision_layer
	query.collide_with_areas = true
	query.collide_with_bodies = false
	query.exclude = [hurtbox.get_rid()]
	for result: Dictionary in get_world_2d().direct_space_state.intersect_shape(query):
		var victim := result["collider"] as Hurtbox
		if victim == null or not victim.active or not HitPath.is_open(self, victim):
			continue
		var side := signf(victim.global_position.x - global_position.x)
		var hit := HitData.create(_data.shard_damage, side if side != 0.0 else -facing, _data.shard_knockback, global_position.x)
		hit.crushing = true
		victim.receive_hit(hit)


func _trot_in() -> float:
	_enter(State.BACK)
	return facing


## Koşular arası; geri yürüyüşün yönünü verir (0: durur)
func _wait_for_player(delta: float) -> float:
	if awareness and (not awareness.is_fighting() or awareness.is_out_of_reach()):
		return _roam(delta)
	var p := target()
	if p == null or p.state == Player.State.DEAD:
		_crowded = 0.0
		_enter(State.IDLE)
		return 0.0
	var gap := p.global_position.x - global_position.x
	_face(signf(gap))
	var near := absf(gap) < _data.charge_range
	_crowded = _crowded + delta if near and _cooldown <= 0.0 else 0.0
	if _cooldown <= 0.0 and is_on_floor() and (not near or _crowded >= _data.crowded_time) and not (awareness and awareness.is_off_level) and _may_attack(_data.paw_time + _data.hold_time + _run_left()):
		_enter(State.PAW)
		return 0.0
	if absf(gap) < _data.retreat_range and _floor_ahead(-facing) and not test_move(global_transform, Vector2(-facing, 0.0)):
		_enter(State.BACK)
		return -facing
	_enter(State.IDLE)
	return 0.0


## Devriye, arama, fark etme ve yetişemediği oyuncunun altında gezinme
func _roam(delta: float) -> float:
	_crowded = 0.0
	_face(awareness.look)
	var pace := _stride_to(awareness.pace, delta)
	_enter(State.BACK if pace != 0.0 else State.IDLE)
	return pace / _data.walk_speed


func way_to_halt(ahead: float = 0.0) -> float:
	return visual.way_to_halt(ahead)


## Oyuncu önünde kaldıkça hedef onunla uzar: geriye kaçmak kurtarmaz. Arkasına düşen kurtulur
func _chase() -> void:
	var p := target()
	if p and (p.global_position.x - global_position.x) * facing > 0.0:
		_goal = p.global_position.x + facing * _data.overrun


func _crash() -> void:
	_crashed = true
	crashed.emit()
	visual.crash(facing)
	_enter(State.PANT)
	velocity.x = -facing * ParrySettings.launch_speed(_data.light_push, _data.push_friction)


func _brake() -> float:
	return _data.run_speed / _data.skid_time


## Kenara gelince burnunun üstünde durur, düşmez
func _move() -> void:
	if velocity.x != 0.0 and is_on_floor() and not _floor_ahead(signf(velocity.x)):
		velocity.x = 0.0
		if state == State.RUN:
			_enter(State.SKID)
	move_and_slide()


func _floor_ahead(direction: float) -> bool:
	var width := (_body_shape.shape as RectangleShape2D).size.x
	var step := absf(velocity.x) * get_physics_process_delta_time()   # bu karede gideceği yol: kutusu kenarı aşmasın
	return test_move(global_transform.translated(Vector2(direction * (width + step), -1.0)), Vector2(0.0, 8.0))


## Süre dolunca geçer; artan süre sonrakinden düşülür
func _advance(next: State) -> void:
	if _timer <= 0.0:
		var late := _timer
		_enter(next)
		_timer += late


func _enter(next: State) -> void:
	if next == state and next != State.STAGGER:
		return
	var previous := state
	state = next
	if next != State.STAGGER:
		_parry = null
	match next:
		State.PAW:
			_timer = _data.paw_time
		State.HOLD:
			_timer = _data.hold_time
			_goal = global_position.x + facing * (_data.sight_range + _data.overrun)   # görmeden de koşar
		State.RUN:
			_timer = _data.run_time
			_touching = false
		State.SKID:
			_timer = _data.skid_time
		State.PANT:
			_timer = _data.crash_time if _crashed else _data.pant_time
			_crashed = false
		State.STAGGER:
			_timer = _data.stagger_time
		State.IDLE:
			if previous == State.PANT or previous == State.STAGGER:
				_cooldown = _data.attack_cooldown
				_crowded = 0.0
	visual.show_state(next)
	state_changed.emit(next)


func _face(direction: float) -> void:
	if direction == 0.0:
		return
	facing = direction
	visual.face(facing)
	tusks.position = Vector2(facing * (_front - _data.hit_back) / 2.0, -_data.hit_height / 2.0)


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
	_iron_broken = false
	_breaking = false
	visual.mend_iron()
	_enter(State.IDLE)
	visual.show_state(State.IDLE)
