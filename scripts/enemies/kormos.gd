class_name Kormos
extends Enemy
## Körmös: ağır adımlı baltalı dövüşçü (tasarim.md, 8. bölüm; yalnız balta indirme, yer süpürme yok). Baltası parry ile karşılanır.
## Görür → yürür → gözleri yanar, baltayı kaldırır → indirir → balta saplı kalır (açığı) → yeniden yürür.
## Yönü hazırlık başında kilitlenir: içinden dash atan arkasında kalır.

signal state_changed(state: State)

const GROUP := &"kormos"
const SKID_SPEED := 60.0                     ## Geri savrulurken bunun altında toz kalkmaz
const SPACING_SLACK := 8.0                   ## Duran, arkadaşı bu kadar daha uzaklaşınca yürür: sınırda titremesin

enum State { IDLE, WALK, RAISE, HOLD, STRIKE, STUCK, PULL, STAGGER }

var state: State = State.IDLE
var facing: float = -1.0
var _timer: float = 0.0
var _cooldown: float = 0.0
var _offered: bool = false                   ## Bu hamle parry'ye sunuldu (bir kez)
var _parry: ParrySettings                    ## Doluysa baltası karşılandı, sersem: yediği vuruş süreyi kısaltmaz

@onready var visual: KormosVisual = $Visual
@onready var axe: Area2D = $Axe
@onready var _axe_shape: CollisionShape2D = $Axe/CollisionShape2D
@onready var _sight_shape: CollisionShape2D = $Detector/CollisionShape2D
@onready var _data: KormosStats = stats as KormosStats


func _ready() -> void:
	super()
	add_to_group(GROUP)
	var sight := _sight_shape.shape as RectangleShape2D
	sight.size.x = _data.sight_range * 2.0
	_face(facing)


func _physics_process(delta: float) -> void:
	if dead:
		return
	apply_gravity(delta)
	_timer -= delta
	_cooldown -= delta
	_knock_timer -= delta
	var walking := 0.0
	match state:
		State.IDLE, State.WALK:
			walking = _approach()
		State.RAISE:
			_advance(State.HOLD)
		State.HOLD:
			_advance(State.STRIKE)
			if not _offered and (_timer <= TimedClip.TOLERANCE or state == State.STRIKE):
				_offered = true
				damage_overlapping(axe, 0, 0, self, true)  # parry, balta yerde görünmeden tutar (resim iniş karesine bu payla geçer)
		State.STRIKE:
			damage_overlapping(axe, _data.axe_damage, 0, self)
			# Alan değişikliği bir sonraki karede geçerli olur: o kare için ayarla
			if _data.axe_active_time - _timer + delta > _data.axe_high_time + delta / 2.0:
				_fit_axe(_data.axe_low_height)
			_advance(State.STUCK)
		State.STUCK:
			_advance(State.PULL)
		State.PULL:
			_advance(State.IDLE)
		State.STAGGER:
			if _parry and _parry.push_dust and delta > 0.0 and absf(velocity.x) > SKID_SPEED:
				visual.skid(_parry.push_dust, signf(velocity.x), delta)
			if _timer <= 0.0:
				_cooldown = 0.0  # ayılınca beklemeden yeni hamle
				_enter(State.IDLE)
	if walking != 0.0:
		velocity.x = walking * _data.walk_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, _data.push_friction * delta)
	move_and_slide()
	if walking != 0.0:
		visual.walk(absf(get_position_delta().x))
	elif state >= State.RAISE and state <= State.PULL:
		visual.swing(_swing_time())


func take_hit(hit: HitData) -> void:
	super(hit)
	if dead:
		return
	var strong := hit.knockback >= _data.stagger_knockback
	if _parry:
		velocity.x *= _parry.hit_push_share
		_timer = maxf(_timer, _data.stagger_time if strong else 0.0)
		visual.stagger(_timer)
	elif strong:
		_enter(State.STAGGER)


## Balta saplıyken ve sökülürken açık; sersemken de
func open_left() -> float:
	match state:
		State.STUCK:
			return _timer + _data.axe_pull_time
		State.PULL, State.STAGGER:
			return _timer
	return 0.0


## Baltası karşılandı: silahlar değerken donar, geri teper, uzun süre açık kalır
func parried(by: Node2D, rules: ParrySettings) -> void:
	_parry = rules
	var gap := global_position.x - by.global_position.x
	var side := signf(gap) if gap != 0.0 else -facing
	move_and_collide(Vector2(side * clampf(absf(gap), rules.clash_gap.x, rules.clash_gap.y) - gap, 0.0))
	_enter(State.STAGGER)
	_timer = rules.stagger_time
	visual.clash(_timer, rules)
	velocity.x = side * ParrySettings.launch_speed(rules.push, _data.push_friction)


## Yürüyüş yönünü verir (0: durur); oyuncu yakınsa hamleyi başlatır
func _approach() -> float:
	var p := target()
	if p == null or p.state == Player.State.DEAD:
		_enter(State.IDLE)
		return 0.0
	var gap := p.global_position - global_position
	_face(signf(gap.x))
	if _knock_timer > 0.0:
		return 0.0
	if absf(gap.x) > _data.axe_trigger_range:
		if _ally_ahead() or _blocked():
			_enter(State.IDLE)
			return 0.0
		_enter(State.WALK)
		return facing
	_enter(State.IDLE)
	if _cooldown <= 0.0 and -gap.y < _data.axe_reach.y:
		_enter(State.RAISE)
	return 0.0


## Duvara, basamağa ya da altına sığmadığı platforma dayandı: adımının ortasında donmaz, durur
func _blocked() -> bool:
	return test_move(global_transform, Vector2(facing, 0.0))


## Yürüyeceği yönde çok yakın bir Körmös var mı
func _ally_ahead() -> bool:
	if _data.ally_spacing <= 0.0:
		return false
	var room := _data.ally_spacing + (0.0 if state == State.WALK else SPACING_SLACK)
	for ally: Kormos in get_tree().get_nodes_in_group(GROUP):
		var ahead := (ally.global_position.x - global_position.x) * facing
		if ally != self and not ally.dead and ahead > 0.0 and ahead < room and absf(ally.global_position.y - global_position.y) < _data.axe_reach.y:
			return true
	return false


## Hazırlığın başından beri geçen süre; resim bununla yürür, hasarla aynı saatte kalır
func _swing_time() -> float:
	var end := 0.0
	var phases: Array[float] = [_data.axe_raise_time, _data.axe_hold_time, _data.axe_active_time, _data.axe_stuck_time, _data.axe_pull_time]
	for i in state - State.RAISE + 1:
		end += phases[i]
	return end - maxf(_timer, 0.0)


## Süre dolunca geçer; artan süre sonrakinden düşülür, aşamalar eklenirken hamle uzamaz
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
		State.RAISE:
			_timer = _data.axe_raise_time
			_offered = false
			_fit_axe(_data.axe_reach.y)
		State.HOLD:
			_timer = _data.axe_hold_time
		State.STRIKE:
			_timer = _data.axe_active_time
		State.STUCK:
			_timer = _data.axe_stuck_time
		State.PULL:
			_timer = _data.axe_pull_time
		State.STAGGER:
			_timer = _data.stagger_time
			visual.stagger(_data.stagger_time)
		State.IDLE:
			if previous == State.PULL:
				_cooldown = _data.attack_cooldown
				visual.stand()
			elif previous == State.STAGGER:
				visual.stand()
			elif previous == State.WALK:
				visual.halt()
	state_changed.emit(next)


func _face(direction: float) -> void:
	if direction == 0.0:
		return
	facing = direction
	visual.face(facing)
	_fit_axe(_data.axe_reach.y)


## Alan yerden başlar, baktığı yöne uzanır
func _fit_axe(height: float) -> void:
	(_axe_shape.shape as RectangleShape2D).size = Vector2(_data.axe_reach.x, height)
	axe.position = Vector2(facing * _data.axe_reach.x, -height) / 2.0


func _on_hit(direction: float) -> void:
	_knock_timer = _data.flinch_time
	visual.flash(direction)
	if hp > 0 and state < State.RAISE:
		visual.flinch(_data.flinch_time)


func _show_hit() -> void:
	pass  # parlama ve kül _on_hit içinde: vuruşun yönü gerekir


func _show_death() -> Tween:
	return visual.dissolve()


func _show_alive() -> void:
	visual.restore()


func _on_respawn() -> void:
	velocity = Vector2.ZERO
	_cooldown = 0.0
	_enter(State.IDLE)
