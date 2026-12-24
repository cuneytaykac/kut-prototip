class_name Kormos
extends Enemy
## Körmös: ağır adımlı baltalı dövüşçü (tasarim.md, 8. bölüm; yalnız balta indirme, yer süpürme yok). Baltası parry ile karşılanır.
## Görür → yürür → gözleri yanar, baltayı kaldırır → indirir → balta saplı kalır (açığı) → yeniden yürür.
## Yönü hazırlık başında kilitlenir: içinden dash atan arkasında kalır.
## Farkındalığı varsa (EnemyAwareness) görene kadar devriye atar, unutunca döner; yetişemediği oyuncunun altında gezinir.

signal state_changed(state: State)
signal axe_dropped                           ## Sert düşmanın kalkan baltası vuruşla düştü
signal trod                                  ## Basamaktan indi ya da çıktı, yere bastı

const GROUP := &"kormos"
const SKID_SPEED := 60.0                     ## Geri savrulurken bunun altında toz kalkmaz
const LEDGE_AHEAD := 26.0                    ## Bu kadar ilerisinde zemin arar: kenarın ucunda değil, biraz içeride durur
const SPACING_SLACK := 8.0                   ## Duran, arkadaşı bu kadar daha uzaklaşınca yürür: sınırda titremesin

enum State { IDLE, WALK, RAISE, HOLD, STRIKE, STUCK, PULL, STAGGER, CROUCH, HOP, TREAD }   ## Son üçü: diz boyu basamak (KneeStep)
enum Order { NONE, BACK_OFF, PASS }          ## Dizilişin isteği (FightRanks): çekil ya da oyuncunun öbür yanına geç

@export var tough_rules: ToughRules
@export var shoulder_rules: ShoulderRules   ## Omuz mesafesi: iç içe giren Körmös'lerden biri yana kayar. Boşsa ya da is_on kapalıysa kaymaz
@export var parry_stagger: float = 0.0       ## Baltası karşılanınca sersemliği (sn); 0: çarpmanın ayarındaki (ParrySettings, 1,9; 24 Aralık öncesi)

var tough: ToughRules:                       ## Doluysa sert: kalkan baltası iner, vurulunca borçlanır. Kapatmak: tough_rules'ın is_on'u
	get:
		return tough_rules if tough_rules and tough_rules.is_on else null
var is_answering: bool = false               ## Süren hamlesi, yediği vuruşun karşılığı
var guard: KormosGuard                       ## Doluysa savunan (deneme, GuardRules): duruş alır, önden gelen vuruşu geri çevirir. Ana oyunda hep boş
var state: State = State.IDLE
var facing: float = -1.0
var order: Order = Order.NONE                ## Ana oyunda hep NONE
var pass_side: float = 0.0                   ## PASS: gideceği yan
var _timer: float = 0.0
var _cooldown: float = 0.0
var _haste: float = 1.0                      ## Süren hamlenin hazırlığı, saplılığı ve söküşü bu oranda kısalır
var _debt: float = 0.0                       ## Artıysa vuruşun karşılığını borçlu: serbest kaldığı ilk karede baltasını kaldırır
var _rush: float = 1.0                       ## Yürüyüş hızının çarpanı (FriendRush)
var _offered: bool = false                   ## Bu hamle parry'ye sunuldu (bir kez)
var _parry: ParrySettings                    ## Doluysa baltası karşılandı, sersem: yediği vuruş süreyi kısaltmaz
var _knee: KneeStep
var _shoulder: ShoulderRoom
var _slides: bool = false                    ## Bu karede arkadaşından yana kaydı
var _hop_speed: float = 0.0                  ## Havadayken yatay hızı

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
	_knee = KneeStep.new(self, _data)
	_shoulder = ShoulderRoom.new(self, shoulder_rules)
	_face(facing)


func _physics_process(delta: float) -> void:
	if dead:
		return
	apply_gravity(delta)
	_timer -= delta
	_cooldown -= delta
	_knock_timer -= delta
	_debt -= delta
	var walking := 0.0
	if guard and state > State.WALK:
		guard.wait(delta)
	match state:
		State.IDLE, State.WALK:
			if guard and guard.holds(delta):
				_enter(State.IDLE)               # duruşta ya da komboyu yerken: yürümez, balta kaldırmaz
			elif _can_pay():
				_answer(tough.answer_time)
			else:
				walking = _approach(delta) if _rush > 0.0 else 0.0
		State.CROUCH:
			_advance(State.HOP)
		State.HOP:
			if is_on_floor() and velocity.y >= 0.0:
				_enter(State.TREAD)
		State.TREAD:
			_advance(State.IDLE)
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
			elif _parry:
				visual.reel(_timer)
	if walking != 0.0 and _knee.is_past_edge():
		velocity = Vector2(walking * _data.walk_speed * _rush, -_data.step_off_speed)
		_hop_speed = velocity.x
		_enter(State.HOP)
		walking = 0.0
	if state == State.HOP:
		velocity.x = _hop_speed
	elif walking != 0.0:
		velocity.x = walking * _data.walk_speed * _rush
	else:
		velocity.x = move_toward(velocity.x, 0.0, _data.push_friction * delta)
	var aside := _shoulder.side()
	if aside != 0.0:
		velocity.x = aside * shoulder_rules.speed
	move_and_slide()
	var slid := _slides
	_slides = aside != 0.0
	if state >= State.CROUCH:
		_show_step()
	elif walking != 0.0 or _slides and shoulder_rules.steps and state == State.IDLE:
		visual.walk(get_position_delta().x * facing)
	elif slid and shoulder_rules.steps and state == State.IDLE:
		visual.halt()                        # kayma bitti: adımını bitirip durur
	elif state >= State.RAISE and state <= State.PULL:
		visual.swing(_swing_time())


func take_hit(hit: HitData) -> void:
	if guard and guard.turns(hit):
		_counter()
		return
	var is_up := state >= State.RAISE and state <= State.STRIKE
	if tough and is_up and not hit.crushing and not _drops_axe(hit):
		_take_on_axe(hit)
		return
	var saw_it := is_alert() or facing * hit.direction <= 0.0
	super(hit)
	if dead:
		return
	if guard and guard.broken_by(hit):
		var raised := state == State.RAISE or state == State.HOLD
		_lie_open()
		if tough and raised:
			axe_dropped.emit()
		return
	var strong := hit.knockback >= _data.stagger_knockback
	if _parry:
		velocity.x *= _parry.hit_push_share
		_timer = maxf(_timer, _data.stagger_time if strong else 0.0)
		visual.jolt(_timer)
	elif strong and guard and guard.braces(hit, state <= State.WALK):
		_debt = 0.0                              # son vuruş iter, sersemletmez: cevabı duruşta
		_enter(State.IDLE)
		return
	elif strong:
		var had_axe := state == State.RAISE or state == State.HOLD
		_enter(State.STAGGER)
		if tough and had_axe:
			axe_dropped.emit()
	if tough and not is_up and saw_it:
		_debt = tough.debt_time


## Ağaca girmeden önce: savunan olur (deneme, GuardTrial)
func arm(rules: GuardRules) -> void:
	guard = KormosGuard.new(self, rules)
	max_hp = roundi((max_hp if max_hp > 0 else stats.max_hp) * rules.hp_share)


## Savunan, vuruşu geri çevirdi: karşılık baltası. Vuruş tuşu hâlâ basılıysa biraz geç: ağır vuruş yetişsin. Sıra doluysa borçlanır
func _counter() -> void:
	if tough == null:
		_cooldown = 0.0
		return
	var p := target()
	var time := guard.rules.held_answer_time if p and p.combat.holds_strike() else guard.rules.answer_time
	if state <= State.WALK and _may_attack(time):
		_answer(time)
	else:
		_debt = tough.debt_time


## Omuz demiri ağır vuruşla kırıldı: uzun süre açık; açıkken yediği vuruş süreyi kısaltmaz
func _lie_open() -> void:
	_enter(State.STAGGER)
	_parry = guard.rules.open_feel
	_timer = guard.rules.open_time
	visual.stagger(_timer)


func is_rushing() -> bool:
	return _rush > 1.0


## Vuruşun itişi sürüyor
func is_knocked() -> bool:
	return _knock_timer > 0.0


## Hamle arasını beklemez
func hurry() -> void:
	_cooldown = 0.0


## Savunan duruşa geçerken oyuncuya döner; duruşta dönmez (_face)
func turn_to(direction: float) -> void:
	_face(direction)


## Vuruşu yiyince irkilmez, baltasını hemen ve biraz daha hızlı kaldırır
func _answer(time: float) -> void:
	_debt = 0.0
	is_answering = true
	_haste = time / (_data.axe_raise_time + _data.axe_hold_time)
	_enter(State.RAISE)
	visual.swing(_swing_time())              # irkilme karesi araya girmesin
	if tough.glint:
		visual.flare(tough.glint)


## Kalkmış baltada vurulan sert düşman: canı eksilir, sarsılır, baltası sürer
func _take_on_axe(hit: HitData) -> void:
	super.take_hit(hit)
	if dead:
		return
	var most := tough.push * _data.knockback_mult
	velocity.x = clampf(velocity.x, -most, most)
	visual.bear(hit.direction, tough)


## Sert vuruş, hazırlığın drop_share kadarı dolmadıysa sert düşmanın da baltasını düşürür
func _drops_axe(hit: HitData) -> bool:
	if hit.knockback < _data.stagger_knockback or state > State.HOLD:
		return false
	return 1.0 - hit_in() / ((_data.axe_raise_time + _data.axe_hold_time) * _haste) < tough.drop_share


## Borcunu şimdi ödeyebilir: oyuncu görünüyor, baltasının boyunda ve yakınında, sıra boş. Oyuncuya döner
func _can_pay() -> bool:
	if tough == null or _debt <= 0.0 or not is_on_floor() or not is_alert() or not sees_target():
		return false
	var p := target()
	if p == null or p.state == Player.State.DEAD or not p.is_on_floor() and not p.dash.is_full():
		return false                             # havada, dash'i boş: savunamaz; borç inişini bekler
	if p.combat.holds_strike():
		return false                             # ağır vuruşa başlayan: karşılık ilk vuruş bitince kalkar, ağır ona yetişir
	var gap := p.global_position - global_position
	if absf(gap.x) > tough.answer_range or -gap.y >= _data.axe_reach.y or _knee.is_below(gap.y) or _data.keeps_ledge and gap.y > _data.axe_low_height or not _may_attack(tough.answer_time):
		return false
	_face(signf(gap.x))
	return true


## Boşta ve oyuncunun peşinde: arkadaşı vurulunca atılabilir
func can_rush() -> bool:
	return is_alert() and state <= State.WALK and is_on_floor() and not (guard and guard.in_stance())


## speed: yürüyüş hızının çarpanı. Hızlanan, hamle arasını da beklemez; 1 olağan hâli, 0 yerinde durur
func rush(speed: float) -> void:
	_rush = speed
	if speed == 0.0:
		velocity.x = 0.0                         # ayağı kaymasın
	if speed > 1.0:
		_cooldown = 0.0


## Balta saplıyken ve sökülürken açık; sersemken de
func open_left() -> float:
	match state:
		State.STUCK:
			return _timer + (tough.pull_time if tough else _data.axe_pull_time)
		State.PULL, State.STAGGER:
			return _timer
	return 0.0


func is_warning() -> bool:
	return visual.eyes_lit()


func hit_in() -> float:
	if falling_in < INF:
		return falling_in
	match state:
		State.RAISE:
			return _timer + _data.axe_hold_time * _haste
		State.HOLD:
			return _timer
		State.STRIKE:
			return 0.0
	return INF


## Baltası yerde saplı, söküp yürür
func land(time: float) -> void:
	_enter(State.PULL)
	_timer = time
	_haste = 1.0
	visual.swing(_swing_time())
	visual.axe_trail.stop()                  # indi, vurmadı: kesme izi yok


func is_landing() -> bool:
	return state == State.PULL


## Adımının ortasında belirir (MountainEntrance, SlamEntrance)
func walk_in() -> void:
	visual.walk(visual.walk_start_distance)


## Baltası havada ve yediği vuruş onu durdurmadı (Sert düşman)
func holds_axe() -> bool:
	return tough != null and not dead and state >= State.RAISE and state <= State.STRIKE


## Baltası karşılandı: silahlar değerken donar, geri teper, uzun süre açık kalır
func parried(by: Node2D, rules: ParrySettings) -> void:
	_parry = rules
	var gap := global_position.x - by.global_position.x
	var side := signf(gap) if gap != 0.0 else -facing
	move_and_collide(Vector2(side * clampf(absf(gap), rules.clash_gap.x, rules.clash_gap.y) - gap, 0.0))
	_enter(State.STAGGER)
	_timer = parry_stagger if parry_stagger > 0.0 else rules.stagger_time
	if guard and guard.parried(side):
		_timer = guard.rules.open_time           # sekmenin karşılığı karşılandı: omuz demiri kırıldı
	visual.clash(_timer, rules)
	velocity.x = side * ParrySettings.launch_speed(rules.push, _data.push_friction)


## Parry sersemliği sürerken yalnız itilir: açığı kısalmaz
func shaken(direction: float, push: float, time: float) -> void:
	super(direction, push, time)
	if guard:
		guard.shaken()
	if _parry == null:
		_enter(State.STAGGER)
		_timer = time
	velocity.x = direction * ParrySettings.launch_speed(push, _data.push_friction)


## Yürüyüş yönünü verir (0: durur); oyuncu yakınsa hamleyi başlatır
func _approach(delta: float) -> float:
	if awareness and (not awareness.is_fighting() or awareness.is_out_of_reach()):
		return _roam(delta)
	var p := target()
	if p == null or p.state == Player.State.DEAD:
		_enter(State.IDLE)
		return 0.0
	var gap := p.global_position - global_position
	_face(pass_side if order == Order.PASS else signf(gap.x))
	if _knock_timer > 0.0:
		return 0.0
	if order == Order.PASS and not _blocked(facing, _data.step_height):
		_enter(State.WALK)
		return facing
	if order == Order.BACK_OFF and not _blocked(-facing):
		_enter(State.WALK)
		return -facing * _data.back_off_share
	if absf(gap.x) > _data.axe_trigger_range or _knee.is_below(gap.y):
		if _ally_ahead():
			_enter(State.IDLE)
			return 0.0
		var step := _knee.finds(facing)
		if step and not _knee.reaches_from_foot(absf(gap.x)):
			_enter(State.CROUCH)
			return 0.0
		if not step and _blocked(facing, _data.step_height):
			_enter(State.IDLE)
			return 0.0
		_enter(State.WALK)
		return facing
	_enter(State.IDLE)
	if _data.keeps_ledge and gap.y > _data.axe_low_height:
		return 0.0
	if _cooldown <= 0.0 and -gap.y < _data.axe_reach.y and sees_target() and _may_attack(_data.axe_raise_time + _data.axe_hold_time):
		_enter(State.RAISE)
	return 0.0


## Devriye, arama, fark etme ve yetişemediği oyuncunun altında gezinme: nereye bakıp ne hızla gideceğini farkındalığı söyler
func _roam(delta: float) -> float:
	_face(awareness.look)
	if _knock_timer > 0.0:
		return 0.0
	var pace := _stride_to(awareness.pace, delta)
	_enter(State.WALK if pace != 0.0 else State.IDLE)
	return pace / _data.walk_speed


func way_to_halt(ahead: float = 0.0) -> float:
	return visual.way_to_halt(ahead)


## Duvara, basamağa ya da altına sığmadığı platforma dayandı: adımının ortasında donmaz, durur. keeps_ledge: zeminin ucuna da;
## orada `drop` kadar aşağıda zemin varsa durmaz
func _blocked(side: float = facing, drop: float = 0.0) -> bool:
	if test_move(global_transform, Vector2(side, 0.0)):
		return true
	if not _data.keeps_ledge or not is_on_floor():
		return false
	var ahead := global_position + Vector2(side * LEDGE_AHEAD, -2.0)
	var ray := PhysicsRayQueryParameters2D.create(ahead, ahead + Vector2(0.0, maxf(8.0, drop + 2.0 + KneeStep.SLACK)), collision_mask)
	return get_world_2d().direct_space_state.intersect_ray(ray).is_empty()


func _show_step() -> void:
	match state:
		State.CROUCH:
			visual.crouch(1.0 - _timer / _data.step_crouch_time)
		State.HOP:
			visual.hop(velocity.y < 0.0)
		State.TREAD:
			visual.tread(1.0 - _timer / _data.step_land_time)


## Yürüyeceği yönde çok yakın bir Körmös var mı
func _ally_ahead() -> bool:
	if _data.ally_spacing <= 0.0:
		return false
	var room := _data.ally_spacing + (0.0 if state == State.WALK else SPACING_SLACK)
	for ally: Kormos in get_tree().get_nodes_in_group(GROUP):
		var ahead := (ally.global_position.x - global_position.x) * facing
		if ally != self and not ally.dead and ally.order != Order.PASS and ahead > 0.0 and ahead < room and absf(ally.global_position.y - global_position.y) < _data.axe_reach.y:
			return true
	return false


## Hazırlığın başından beri geçen süre; resim bununla yürür, hasarla aynı saatte kalır. Hızlı hazırlıkta kareler de hızlanır
func _swing_time() -> float:
	var end := 0.0
	var phases: Array[float] = [_data.axe_raise_time, _data.axe_hold_time, _data.axe_active_time, _data.axe_stuck_time, _data.axe_pull_time]
	for i in state - State.RAISE + 1:
		end += phases[i]
	return end - maxf(_timer, 0.0) / (_haste if state != State.STRIKE else 1.0)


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
	if next < State.RAISE or next > State.STRIKE:
		_haste = 1.0
		is_answering = false
	match next:
		State.RAISE:
			_timer = _data.axe_raise_time * _haste
			_offered = false
			_fit_axe(_data.axe_reach.y)
		State.HOLD:
			_timer = _data.axe_hold_time * _haste
		State.STRIKE:
			_timer = _data.axe_active_time
		State.STUCK:
			if guard:
				guard.swung()
			_timer = tough.stuck_time if tough else _data.axe_stuck_time
			_haste = _timer / _data.axe_stuck_time
		State.PULL:
			_timer = tough.pull_time if tough else _data.axe_pull_time
			_haste = _timer / _data.axe_pull_time
		State.STAGGER:
			_timer = _data.stagger_time
			visual.stagger(_data.stagger_time)
		State.CROUCH:
			_timer = _data.step_crouch_time
		State.HOP:
			if previous == State.CROUCH:
				velocity = _knee.launch(facing)
				_hop_speed = velocity.x
		State.TREAD:
			_timer = _data.step_land_time
			_cooldown = maxf(_cooldown, _data.step_cooldown)
			if awareness:
				awareness.settle()
			trod.emit()
		State.IDLE:
			if previous == State.PULL:
				_cooldown = _data.attack_cooldown
				visual.stand()
			elif previous == State.STAGGER or previous == State.TREAD:
				visual.stand()
			elif previous == State.WALK:
				visual.halt()
	state_changed.emit(next)


func _face(direction: float) -> void:
	if direction == 0.0 or guard and guard.in_stance():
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


func corpse() -> Sprite2D:
	return visual.corpse()


func _show_death() -> Tween:
	return visual.dissolve()


func _show_alive() -> void:
	visual.restore()


func _on_respawn() -> void:
	velocity = Vector2.ZERO
	_cooldown = 0.0
	_debt = 0.0
	_enter(State.IDLE)
