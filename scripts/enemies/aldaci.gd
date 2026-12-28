class_name Aldaci
extends Enemy
## Aldaçı, Kül Bozkırı'nın boss'u. Kutu gövdeyle mekanik denemesi (bolum_bitirme/aldaci_dovus_2.md; 1 ve 1b dilimleri).
## 1. aşama (yerde): oyuncuya süzülür, geniş savuruş (Q'lanırsa uzun açık).
## Canı yarılanınca yükselir. 2. aşama (havada): saldırıları arasında ALÇAKTA süzülür (zıplayanın kılıcı yetişir), sonra yükselip
## oyuncunun yanında yerini alır, donar (kanat kapanır, yönü kilitlenir), dalar, yere vurup kayar, saplanır.
## Havadayken açık KANADI da vurulur (gövdeyle aynı can, bir savuruş bir isabet). Üç isabet düşürür; altıncı isabet ya da can çeyreğe
## inince kanat kırılır: 3. aşama, uçamaz, yerde kalır (bu dilimde yeni hamlesi yok, yalnız savurur).
## Dalış ya da kayış çatlak perdeye çarparsa perde yıkılır (SmashWatch), taşların altında uzun süre açık kalır.
## Dalışı Q'lanırsa olduğu yere düşer. Her an hasar alır; itilmez, sersemlemez.
## Öteki hamleler (çağırma, çift savuruş, fırlatma, yere vurma, sarınma, süzülüş, tüy yağmuru, 3. aşamanın hamleleri) bu dilimde yok.

signal state_changed(state: State)
signal phase_changed(phase: int)
signal air_struck(count: int)                ## Havadayken isabet aldı
signal knocked_down                          ## Havada üç isabet: düştü
signal wing_broken                           ## Kanadı kırıldı: 3. aşama
signal buried(wall: CrackedWall)             ## Perdeyi yıktı, altında kaldı

const GROUP_BOSS := &"boss"                  ## IronDrops: 12 demir
const RAM_GRACE := 0.05                      ## Saplandıktan sonra bu kadar daha kırar: duvara değdiği kare kaçmasın

enum State { SLEEP, STALK, SWEEP_PULL, SWEEP_HOLD, SWEEP, OPEN, STAGGER, RISE, HOVER, AIM, LOCK, DIVE, SLIDE, STUCK, BURIED, DOWN }

const AIR_STATES: Array[State] = [State.RISE, State.HOVER, State.AIM, State.LOCK]
const WING_STATES: Array[State] = [State.HOVER, State.AIM]   ## Kanat açık: vurulur. Yükselirken açılır (daha vurulmaz), donunca kapanır
const OPEN_STATES: Array[State] = [State.OPEN, State.STAGGER, State.STUCK, State.BURIED, State.DOWN]

var state: State = State.SLEEP
var phase: int = 1
var facing: float = -1.0
var dive_way: Vector2 = Vector2.ZERO         ## Kilitlenen dalış yönü
var dive_goal: Vector2 = Vector2.ZERO        ## Kilitlendiği an hedeflediği yer
var air_hits: int = 0
var _timer: float = 0.0
var _cooldown: float = 0.0
var _prey: Player
var _home_y: float = 0.0                     ## Alanın zemini: durduğu yükseklik buna göre
var _touching: bool = false
var _dive_left: float = 0.0
var _slide_brake: float = 0.0
var _state_age: float = 0.0
var _bury_x: float = 0.0                     ## Yıktığı perdenin yeri
var _planks: Array[StaticBody2D] = []        ## Dalarken içinden geçtiği tahtalar

@onready var sweep: Area2D = $Sweep
@onready var strike: Area2D = $Strike
@onready var look: AldaciBox = $Look
@onready var wing: CollisionShape2D = $Hurtbox/Wing
@onready var _data: AldaciStats = stats as AldaciStats


func _ready() -> void:
	super()
	add_to_group(GROUP_BOSS)
	_home_y = global_position.y
	(($Detector/CollisionShape2D as CollisionShape2D).shape as RectangleShape2D).size = _data.wake_size
	(($Sweep/CollisionShape2D as CollisionShape2D).shape as RectangleShape2D).size = _data.sweep_reach
	sweep.position.y = -_data.sweep_reach.y / 2.0
	(($Strike/CollisionShape2D as CollisionShape2D).shape as RectangleShape2D).size = _data.strike_size
	strike.position.y = -_data.body_size.y / 2.0
	(wing.shape as RectangleShape2D).size = Vector2(_data.wing_reach * 2.0, _data.wing_below + _data.wing_above)
	wing.position.y = (_data.wing_below - _data.wing_above) / 2.0 - hurtbox.position.y
	wing.disabled = true
	_face(facing)


func _physics_process(delta: float) -> void:
	if dead:
		return
	_timer -= delta
	_cooldown -= delta
	_state_age += delta
	if _prey == null and detector.target:
		_prey = detector.target
		if state == State.SLEEP:
			_cooldown = _data.first_wait
			_enter(State.STALK)
	if not is_instance_valid(_prey):
		_prey = null
	if state not in AIR_STATES and state != State.DIVE:
		apply_gravity(delta)
	match state:
		State.SLEEP:
			velocity.x = 0.0
		State.STALK:
			_stalk()
		State.SWEEP_PULL:
			velocity.x = 0.0
			_face_prey()
			_advance(State.SWEEP_HOLD)
		State.SWEEP_HOLD:
			_advance(State.SWEEP)
		State.SWEEP:
			_touching = damage_overlapping(sweep, _data.damage, 0, self, not _touching)
			if state == State.SWEEP:         # karşılanmış olabilir
				_advance(State.OPEN)
		State.OPEN, State.STAGGER:
			velocity.x = 0.0
			_advance(State.RISE if phase == 2 else State.STALK)
		State.RISE:
			velocity = Vector2(0.0, (glide_y() - global_position.y) / maxf(_timer, delta))
			_advance(State.HOVER)
		State.HOVER:
			_drift(_data.glide_gap, glide_y(), _data.hover_speed, _data.hover_speed, delta, true)   # alçakta, yavaş; yalnız yaklaşır, geri çekilmez
			if _cooldown <= 0.0 and _prey:
				_enter(State.AIM)
		State.AIM:
			_drift(_data.dive_run, hover_y(), _data.aim_speed, (_data.hover_height - _data.glide_height) / (_data.dive_aim * _data.aim_climb_share), delta)
			if _timer <= 0.0:
				_enter(State.LOCK if _dive_is_open() else State.STALK)   # dalamıyorsa yere iner, yürüyüp savurur
		State.LOCK:
			velocity = Vector2.ZERO
			_advance(State.DIVE)
		State.DIVE:
			velocity = dive_way * _data.dive_speed
			_dive_left -= _data.dive_speed * delta
			_touching = damage_overlapping(strike, _data.damage, 0, self, not _touching)
		State.SLIDE:
			velocity.x = move_toward(velocity.x, 0.0, _slide_brake * delta)
			if absf(velocity.x) >= _data.ram_speed:
				_touching = damage_overlapping(strike, _data.damage, 0, self, not _touching)
			if state == State.SLIDE and is_on_floor() and absf(velocity.x) < 1.0:
				_enter(State.STUCK)
		State.STUCK, State.BURIED, State.DOWN:
			velocity.x = (_bury_x - global_position.x) * _data.bury_pull if state == State.BURIED else 0.0   # yıkılan perdenin yerine yığılır
			if is_on_floor() or state == State.STUCK:
				_advance(State.RISE if phase == 2 else State.STALK)
	move_and_slide()
	if state == State.DIVE:
		if is_on_floor() and _passes_planks():
			velocity = dive_way * _data.dive_speed   # tahtanın içinden geçer: halkada duran da güvende değil
		elif is_on_floor():
			_land()
		elif is_on_wall() or is_on_ceiling() or _dive_left <= 0.0:
			velocity.x = 0.0                 # duvara çarptı ya da boşa uçtu: olduğu yerden düşer, yerde saplanır
			_enter(State.SLIDE)
	elif phase == 3 and state == State.DOWN and is_on_floor():
		_passes_planks()                     # kanadı kırıldı: tahtada kalmaz, alanın zeminine düşer (uçamayan tahtadan inemezdi)
	elif state in [State.STALK, State.OPEN, State.STAGGER] and is_on_floor():
		_home_y = global_position.y


# ---------------- Dışarıya ----------------

## Dalıştan önce çıktığı yükseklik (ayağı)
func hover_y() -> float:
	return _home_y - _data.hover_height


## Saldırıları arasında alçakta süzüldüğü yükseklik (ayağı)
func glide_y() -> float:
	return _home_y - _data.glide_height


## Kanadı açık: vurulur (yalnız 2. aşamada, alçakta süzülürken ve dalış için yerini alırken; donunca kapanır)
func has_open_wing() -> bool:
	return not dead and phase == 2 and state in WING_STATES


## Açık kanadın vurulan kutusu (dünya); kapalıysa boş
func wing_box() -> Rect2:
	if not has_open_wing():
		return Rect2()
	return Rect2(global_position + Vector2(-_data.wing_reach, -_data.wing_above), Vector2(_data.wing_reach * 2.0, _data.wing_above + _data.wing_below))


## Havada: yerden vurulmaz, taştan üstüne sıçranmaz
func is_aloft() -> bool:
	return state in AIR_STATES


func open_left() -> float:
	return maxf(_timer, 0.0) if state in OPEN_STATES else 0.0


func hit_in() -> float:
	match state:
		State.SWEEP_PULL:
			return _timer + _data.sweep_hold
		State.SWEEP_HOLD:
			return _timer
		State.SWEEP:
			return 0.0
		State.AIM:
			return _timer + _data.dive_lock + _fly_time()
		State.LOCK:
			return _timer + _fly_time()
		State.DIVE:
			return _fly_time()
	return INF


func is_warning() -> bool:
	return state == State.SWEEP_HOLD or state == State.LOCK


func can_be_leapt_on() -> bool:
	return not dead and not is_aloft() and state != State.DIVE


## Dalarken ve hızla kayarken önündekini kırar (SmashWatch): eşya dağılır, çatlak perde yıkılır
func is_ramming() -> bool:
	if dead:
		return false
	return state == State.DIVE or (state == State.SLIDE and absf(velocity.x) >= _data.ram_speed) or (state == State.STUCK and _state_age <= RAM_GRACE)


## Savuruşu sürüyor: önündeki eşyayı biçer (SmashWatch)
func sweep_box() -> Rect2:
	if dead or state != State.SWEEP:
		return Rect2()
	var reach := _data.sweep_reach
	return Rect2(global_position + Vector2(minf(0.0, facing * reach.x), -reach.y), reach)


## Çatlak perdeyi yıktı (SmashWatch çağırır): taşların altında kalır
func bury(wall: CrackedWall) -> void:
	_timer = _data.buried_time
	_bury_x = wall.global_position.x - facing * (wall.size.x + _data.body_size.x) / 2.0   # perdenin alana bakan yüzünde: üstündeki duvarın altına girmez
	_enter(State.BURIED)
	velocity = Vector2.ZERO
	buried.emit(wall)


func take_hit(hit: HitData) -> void:
	var speed := velocity
	var was_aloft := is_aloft()
	super(hit)
	if dead:
		return
	velocity = speed                         # itilmez, hazırlığı kesilmez
	if phase == 1 and hp <= roundi(max_hp * _data.phase2_share):
		phase = 2
		_timer = _data.rise_time
		_enter(State.RISE)
		_cooldown = _data.rise_time + _data.dive_gap
		phase_changed.emit(phase)
		return
	if phase != 2:
		return
	if was_aloft:
		air_hits += 1
		air_struck.emit(air_hits)
	if air_hits >= _data.wing_break_hits or hp <= roundi(max_hp * _data.phase3_share):
		_break_wing()
	elif was_aloft and air_hits % _data.air_hits_to_fall == 0:
		_timer = _data.knock_open
		_enter(State.DOWN)
		velocity = Vector2.ZERO
		knocked_down.emit()


## Kanadı kırıldı: olduğu yere düşer, uzun süre açık kalır, bir daha uçamaz (3. aşama)
func _break_wing() -> void:
	phase = 3
	_timer = _data.wing_break_open
	_enter(State.DOWN)
	velocity = Vector2.ZERO
	wing_broken.emit()
	phase_changed.emit(phase)


## Savuruşu karşılanınca kesilir, uzun süre açık kalır; dalışı karşılanınca olduğu yere düşer
func parried(_by: Node2D, _rules: ParrySettings) -> void:
	if state == State.SWEEP or state == State.SWEEP_HOLD:
		_timer = _data.sweep_parried_open
		_enter(State.STAGGER)
	elif state == State.DIVE or state == State.SLIDE:
		_timer = _data.dive_parried_open
		_enter(State.DOWN)
		velocity = Vector2.ZERO
	look.clash()


func current_color() -> Color:
	return _data.open_color if state in OPEN_STATES else _data.body_color


# ---------------- İçeride ----------------

func _stalk() -> void:
	if _prey == null:
		velocity.x = 0.0
		return
	if phase == 2 and _state_age >= _data.ground_chase_time and is_on_floor():
		_enter(State.RISE)                   # yetişemedi: yeniden havalanır
		return
	_face_prey()
	var gap := absf(_prey.global_position.x - global_position.x)
	velocity.x = facing * _data.walk_speed if gap > _data.sweep_trigger else 0.0
	if gap <= _data.sweep_trigger and _cooldown <= 0.0 and is_on_floor():
		_enter(State.SWEEP_PULL)


## Oyuncunun yanındaki yerine süzülür: gap kadar yanına, height yüksekliğine; yana ve yukarı ayrı hızla
func _drift(gap: float, height: float, speed: float, climb: float, delta: float, only_closer: bool = false) -> void:
	if _prey == null or delta <= 0.0:
		velocity = Vector2.ZERO
		return
	var off := _prey.global_position.x - global_position.x
	if absf(off) > 8.0:
		_face(signf(off))
	var spot_x := _prey.global_position.x - facing * gap
	if only_closer and absf(off) <= gap:
		spot_x = global_position.x
	velocity = Vector2(clampf(spot_x - global_position.x, -speed * delta, speed * delta), clampf(height - global_position.y, -climb * delta, climb * delta)) / delta


func _fly_time() -> float:
	if _prey == null:
		return INF
	var way := global_position.distance_to(dive_goal if state == State.DIVE else _prey.global_position)
	return maxf(way - _data.strike_lead, 0.0) / _data.dive_speed   # vuran gövdesi hedefe varmadan değer


func _face_prey() -> void:
	if _prey and absf(_prey.global_position.x - global_position.x) > 2.0:
		_face(signf(_prey.global_position.x - global_position.x))


func _face(side: float) -> void:
	facing = side
	sweep.position.x = side * _data.sweep_reach.x / 2.0


## Dalışın hedefi: oyuncunun ayağı; durduğu yükseklikten en az min_drop aşağıda
func _goal() -> Vector2:
	var goal := _prey.global_position if _prey else global_position + Vector2(facing * _data.dive_run, _data.hover_height)
	goal.y = maxf(goal.y, global_position.y + _data.min_drop)
	return goal


## Durduğu yerden hedefe gövdesi geçebiliyor mu? Tahta (içinden geçer) ve çatlak perde (yıkar) engel sayılmaz.
## Hedefe dive_miss kala çarpması da sayılmaz: duvar dibindeki oyuncuya dalış perdeye çarpacaktır, istenen de o.
func _dive_is_open() -> bool:
	var motion := _goal() - global_position
	var skipped: Array[PhysicsBody2D] = []
	var hit := KinematicCollision2D.new()
	var open := true
	for i in 6:
		if not test_move(global_transform, motion, hit):
			break
		var thing := hit.get_collider() as PhysicsBody2D
		var shape := hit.get_collider_shape() as CollisionShape2D
		if thing and (thing is CrackedWall or (shape and shape.one_way_collision)):
			add_collision_exception_with(thing)
			skipped.append(thing)
			continue
		open = hit.get_travel().length() >= motion.length() - _data.dive_miss
		break
	for thing: PhysicsBody2D in skipped:
		remove_collision_exception_with(thing)
	return open


## Dalarken bastığı yer tek yönlü tahtaysa (zincir halkası) ona takılmaz: havaya dönene dek içinden geçer
func _passes_planks() -> bool:
	var found := false
	for i in get_slide_collision_count():
		var plank := get_slide_collision(i).get_collider() as StaticBody2D
		var shape := get_slide_collision(i).get_collider_shape() as CollisionShape2D
		if plank and shape and shape.one_way_collision:
			add_collision_exception_with(plank)
			_planks.append(plank)
			found = true
	return found


## Yere vurdu: kayar
func _land() -> void:
	var speed := 2.0 * _data.slide_distance / _data.slide_time
	_slide_brake = speed / _data.slide_time
	velocity = Vector2(facing * speed, 0.0)
	_enter(State.SLIDE)
	look.thud()


func _advance(next: State) -> void:
	if _timer <= 0.0:
		_enter(next)


func _enter(next: State) -> void:
	var from := state
	state = next
	_state_age = 0.0
	match next:
		State.STALK:
			if from != State.SLEEP:
				_cooldown = _data.move_gap
			_forget_planks()
		State.SWEEP_PULL:
			_timer = _data.sweep_pull
		State.SWEEP_HOLD:
			_timer = _data.sweep_hold
		State.SWEEP:
			_timer = _data.sweep_active
			_touching = false
		State.OPEN:
			_timer = _data.sweep_open
		State.RISE:
			if from != State.RISE and phase == 2 and _timer <= 0.0:
				_timer = _data.return_time   # saplandığı ya da düştüğü yerden
				_cooldown = maxf(_data.dive_gap, _data.return_time)
		State.HOVER:
			velocity = Vector2.ZERO
			_forget_planks()
		State.AIM:
			_timer = _data.dive_aim
		State.LOCK:
			_timer = _data.dive_lock
			dive_goal = _goal()
			dive_way = (dive_goal - global_position).normalized()
			if absf(dive_way.x) > 0.01:
				_face(signf(dive_way.x))
		State.DIVE:
			_dive_left = _data.dive_reach
			_touching = false
		State.STUCK:
			_timer = _data.stuck_time
			velocity.x = 0.0
	wing.set_deferred(&"disabled", not has_open_wing())
	if from != next:
		modulate = Color.WHITE
		if body:
			body.color = current_color()
		state_changed.emit(next)


## Dalarken içinden geçtiği tahtalar yeniden katı olur
func _forget_planks() -> void:
	for plank: StaticBody2D in _planks:
		if is_instance_valid(plank):
			remove_collision_exception_with(plank)
	_planks.clear()


func _on_respawn() -> void:
	phase = 1
	air_hits = 0
	wing.set_deferred(&"disabled", true)
	_prey = null
	state = State.SLEEP
