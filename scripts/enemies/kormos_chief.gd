class_name KormosChief
extends Kormos
## Baş Körmös (elit, kredisiz deneme; ChiefRules): iri, ağır, tek hamlede iki balta indirir.
## 1. balta → hemen ardından 2. balta: kaldırırken oyuncuya DÖNER ve ilerler, donunca yönü kilitlenir → balta saplı kalır (açığı).
## Vurulunca hazırlığı kesilmez; onu yalnız demirinin kopması ve 2. baltasının karşılanması durdurur.
## İki omuz demiri: dururken kombo ve havada vuruş yarı hasar verir (kılıç sekmez). Ağır vuruş ya da yere çakış bir demiri koparır.
## 2. baltası karşılanınca demirler kızarır: o sürede ağır vuruş ya da çakış kalanların hepsini koparır.
## Kopan demir uçtuğu yandaki düşmana ve eşyaya çarpar. İki demir gidince hafifler: hızlanır, baltasını daha çabuk kaldırır.
## Savunma duruşu yoktur. Görünüşü yer tutucudur (ChiefIrons).

signal iron_rang(hit: HitData)               ## Demire vuruldu: yarı hasar işledi
signal iron_torn(direction: float, left: int) ## Bir demir koptu; direction: uçtuğu yan, left: kalan
signal heated                                ## 2. baltası karşılandı: demirler kızardı
signal cooled                                ## Kızgınlık bitti ya da demir kalmadı

const GROUP_ELITE := &"elite"                ## Düşürdüğü demir (FiresideRules.iron_by_group)

@export var rules: ChiefRules

var irons: int = 0
var swing: int = 0                           ## Süren hamlede kaçıncı balta (1, 2); 0: hamlede değil
var _heat_left: float = 0.0                  ## Artıysa demirler kızgın
var _step_left: float = 0.0                  ## 2. baltayı kaldırırken ilerleyeceği yolun kalanı
var _second_time: float = 0.0                ## 2. kaldırışın süresi (1. balta karşılandıysa geri tepmesi de içinde)
var _recoils: bool = false                   ## 1. baltası karşılandı: balta yerden sökülmez, geri tepip yeniden kalkar


func _ready() -> void:
	stats = stats.duplicate() as EnemyStats  # kendi kopyası: hafifleyince hızı değişir, tempo (FightTempo.tuned) Körmös'ünkini yazmış olabilir
	_data = stats as KormosStats
	_data.walk_speed = rules.walk_speed
	_data.axe_raise_time = rules.first_raise
	_data.axe_hold_time = rules.hold
	_data.axe_active_time = rules.active
	_data.axe_stuck_time = rules.stuck
	_data.axe_pull_time = rules.pull
	_data.axe_reach = rules.reach
	_data.axe_trigger_range = rules.trigger_range
	_data.stagger_knockback = INF            # hiçbir vuruş sersemletmez: yalnız kopan demir ve karşılanan 2. balta
	_data.knockback_mult *= rules.knockback_share
	tough_rules = null                       # sert düşmanın karşılığı ve omuz kayması onda yok
	shoulder_rules = null
	parry_stagger = rules.heat_time
	irons = rules.irons
	super()
	add_to_group(GROUP_ELITE)
	_fit_body()
	visual.figure.scale *= rules.size
	add_child(ChiefIrons.new(self))


func _physics_process(delta: float) -> void:
	if not dead and delta > 0.0:
		_cool(delta)
		_turn_and_step(delta)
	super(delta)


func is_heated() -> bool:
	return _heat_left > 0.0 and irons > 0


func take_hit(hit: HitData) -> void:
	if dead:
		return
	var worn := irons
	var full := damage_scale
	if worn > 0 and not hit.crushing:
		damage_scale = full * rules.iron_share
	super(hit)
	damage_scale = full
	if dead or worn == 0:
		return
	if hit.crushing:
		_tear(irons if is_heated() else 1, hit.direction)
	else:
		iron_rang.emit(hit)


## 1. balta karşılanırsa balta geri teper ama 2. yine gelir, açık ancak ondan sonra. 2. karşılanırsa durur, demirler kızarır
func parried(by: Node2D, parry: ParrySettings) -> void:
	if swing == 1 and state >= State.RAISE and state <= State.STRIKE:
		_recoil(by, parry)
		return
	super(by, parry)
	if irons > 0:
		_heat_left = _timer
		heated.emit()


## Sarsılır ama hazırlığı kesilmez
func shaken(direction: float, push: float, _time: float) -> void:
	if awareness:
		awareness.wake()
	velocity.x = direction * ParrySettings.launch_speed(push, _data.push_friction) * rules.knockback_share


## 2. baltaya geçer: 1. baltanın isabeti bitince ya da karşılanınca. İki isabetin arası hep aynı kalır
func _advance(next: State) -> void:
	if next == State.STUCK and swing == 1:
		next = State.RAISE
	super(next)


func _enter(next: State) -> void:
	if next == state and next != State.STAGGER:
		return
	var from := state
	super(next)
	match next:
		State.RAISE:
			swing = 2 if from == State.STRIKE else 1
			if swing == 2:
				_second_time = rules.second_raise
				_step_left = rules.second_step
				_timer = _second_time
		State.HOLD:
			if swing == 2:
				velocity.x = 0.0                 # donar: ilerleyişi kaymadan biter
		State.STRIKE, State.STUCK, State.PULL:
			pass
		State.HOP:
			swing = 0
			if from != State.CROUCH and _hop_speed != 0.0:   # basamaktan iniyor
				_hop_speed = signf(_hop_speed) * maxf(absf(_hop_speed), rules.step_off_pace)
		_:
			swing = 0
			_recoils = false
			_step_left = 0.0


## Klipteki yer: 1. balta eldeki balta klibi (kaldırışı uzar); 2. baltada önce söküş kareleri, sonra kaldırış kareleri
func _swing_time() -> float:
	var clip := visual.attack_clip
	match state:
		State.RAISE:
			if swing < 2:
				return _span(clip, 0, 5, 1.0 - _timer / _data.axe_raise_time)
			var share := 1.0 - _timer / _second_time
			var pulls := 1.0 - (1.0 - rules.second_pull_share) * rules.second_raise / _second_time
			if share >= pulls:
				return _span(clip, 1, 5, (share - pulls) / (1.0 - pulls))
			if _recoils:
				return _span(clip, 1, 5, 1.0 - share / pulls)    # geri teper: kalkış kareleri tersine
			return _span(clip, 11, 14, share / pulls)
		State.HOLD:
			return _span(clip, 5, 6, 1.0 - _timer / _data.axe_hold_time)
		State.STRIKE:
			return _span(clip, 6, 8, 1.0 - _timer / _data.axe_active_time)
		State.STUCK:
			return _span(clip, 8, 11, 1.0 - _timer / _data.axe_stuck_time)
	return _span(clip, 11, 14, 1.0 - _timer / _data.axe_pull_time)


## first karesinin başından last karesinin başına, payıyla
static func _span(clip: TimedClip, first: int, last: int, share: float) -> float:
	var from := clip.start_of(first)
	return from + (clip.start_of(last) - from) * clampf(share, 0.0, 0.999)


func _on_respawn() -> void:
	irons = rules.irons
	_heat_left = 0.0
	_data.walk_speed = rules.walk_speed
	_data.axe_raise_time = rules.first_raise
	super()


func _fit_body() -> void:
	var body_shape := RectangleShape2D.new()
	body_shape.size = rules.body_size
	var body_node := $CollisionShape2D as CollisionShape2D
	body_node.shape = body_shape
	body_node.position = Vector2(0.0, -rules.body_size.y / 2.0)
	var hurt_shape := RectangleShape2D.new()
	hurt_shape.size = rules.hurt_size
	(hurtbox.get_child(0) as CollisionShape2D).shape = hurt_shape
	hurtbox.position = Vector2(0.0, -rules.hurt_size.y / 2.0)


func _cool(delta: float) -> void:
	if _heat_left <= 0.0:
		return
	_heat_left -= delta
	if _heat_left <= 0.0 or state != State.STAGGER or irons == 0:
		_heat_left = 0.0
		cooled.emit()


## 2. baltayı kaldırırken: oyuncuya döner, ona doğru ilerler. Donunca (HOLD) yönü kilitlenir
func _turn_and_step(delta: float) -> void:
	if state != State.RAISE or swing != 2:
		return
	var p := target()
	if p == null or p.state == Player.State.DEAD:
		return
	var gap := p.global_position.x - global_position.x
	if gap != 0.0:
		_face(signf(gap))
	if _step_left <= 0.0 or absf(gap) <= rules.step_stop or not is_on_floor() or _blocked(facing):
		return
	var way := minf(rules.second_step / rules.second_raise * delta, _step_left)
	_step_left -= way
	velocity.x = facing * (way / delta + _data.push_friction * delta)   # Körmös bu karede sürtünmeyi düşer: geriye tam yol kalır


## 1. baltası karşılandı: balta geri teper, 2. balta aynı anda gelir (iki isabetin arası değişmez)
func _recoil(by: Node2D, parry: ParrySettings) -> void:
	var until_second := maxf(_timer, 0.0) + (rules.active if state != State.STRIKE else 0.0)
	var gap := global_position.x - by.global_position.x
	var side := signf(gap) if gap != 0.0 else -facing
	move_and_collide(Vector2(side * clampf(absf(gap), parry.clash_gap.x, parry.clash_gap.y) - gap, 0.0))
	state = State.STRIKE                     # 2. baltaya buradan geçilir (_enter)
	_enter(State.RAISE)
	_recoils = true
	_second_time = rules.second_raise + until_second
	_timer = _second_time
	visual.axe_trail.stop()
	visual.ash.clear()
	visual.swing(_swing_time())


## Demir kopar: uçtuğu yandakilere çarpar, Baş Körmös sersemler. İkisi de gidince hafifler
func _tear(count: int, direction: float) -> void:
	var open := maxf(open_left(), rules.tear_stagger)
	for i in count:
		irons -= 1
		iron_torn.emit(direction, irons)
		_throw(direction)
	if _heat_left > 0.0:
		_heat_left = 0.0
		cooled.emit()
	_enter(State.STAGGER)
	_parry = rules.open_feel
	_timer = open
	visual.stagger(_timer)
	if irons == 0:
		_data.walk_speed = rules.bare_walk_speed
		_data.axe_raise_time = rules.bare_first_raise


## Kopan demir: uçtuğu yanda, yakındaki düşmana ve eşyaya çarpar (domuzun yüz demiri gibi)
func _throw(direction: float) -> void:
	var circle := CircleShape2D.new()
	circle.radius = rules.shard_range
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
		if (victim.global_position.x - global_position.x) * direction < -rules.shard_slack:
			continue
		var hit := HitData.create(rules.shard_damage, direction, rules.shard_knockback, global_position.x)
		hit.crushing = true
		victim.receive_hit(hit)
