class_name SlamEntrance
extends MountainEntrance
## Çakılanlar: dağın yarığı çakar, ince kara bir çizgi hızla gelir, yerde halka büyür; Körmös baltasıyla halkaya çakılır.
## İlk düşman oyuncunun üstüne iner; yeri inişe lock_time kala kilitlenir. İniş vurur: çekilerek, dash'le ya da parry ile kurtulunur
## (yukarıdan gelir, parry'nin yönü aranmaz). Yakınındaki öteki düşmanlar sarsılır.

const RING := Color(0.15, 0.745, 0.77)
const RING_LIGHT := Color(0.745, 1.0, 0.98)
const LOW := 26.0                            ## Ayağı bundan yüksekteki oyuncuya değmez

@export var lock_time: float = 0.3
@export var radius: float = 22.0             ## Halka: vurduğu yer tam bu
@export var damage: int = 1
@export var shock_radius: float = 28.0
@export var shock_push: float = 20.0
@export var shock_time: float = 0.3
@export var hitstop: float = 0.05
@export var grass_bend: float = 0.9          ## Çevredeki otun yatışı (0..1)
@export var grass_time: float = 0.75         ## Dalganın yayılıp otun doğrulması (sn)
@export var impact_sound: AudioStream
@export var impact_db: float = -3.0

var _starts: PackedFloat32Array = []
var _impacts: Array[Impact] = []


class Impact:
	var enemy: Enemy
	var ticks: int = 0
	var place: Vector2


func bring(enemies: Array[Enemy], refit: Callable) -> void:
	for enemy: Enemy in enemies:             # her iniş, öncekilerle birlikte süren bütün isabetlerden uzakta
		var moment := fight.queue.free_moment(fall_time)
		_starts.append(moment - fall_time)
		enemy.falling_in = moment
		fight.queue.expect(enemy)
	super(enemies, refit)


func _start_of(index: int) -> float:
	return _starts[index]


func _physics_process(delta: float) -> void:
	for impact: Impact in _impacts.duplicate():
		_strike(impact, delta)
	super(delta)
	for fall: Fall in _falls:
		fall.enemy.falling_in = maxf(fall.start + fall_time - _time, 0.0)


func _aim(fall: Fall, left: float) -> void:
	if left > lock_time:
		_refit.call(fall.enemy)


func _land(fall: Fall) -> void:
	super(fall)
	var impact := Impact.new()
	impact.enemy = fall.enemy
	impact.place = fall.enemy.global_position
	fall.enemy.falling_in = 0.0
	_impacts.append(impact)
	_shake_others(fall.enemy)
	fight.player().fx.hitstop(hitstop)
	get_tree().call_group(Backdrop.GROUP, &"bend_grass", impact.place, grass_bend, grass_time)
	get_tree().call_group(GrassField.GROUP, &"pound", impact.place)
	_play_sound(impact.place)


## Ses, bu düğüm silinse de sonuna dek çalar
func _play_sound(place: Vector2) -> void:
	var voice := AudioStreamPlayer2D.new()
	voice.stream = impact_sound
	voice.volume_db = impact_db
	voice.bus = &"SFX"
	voice.position = place
	voice.finished.connect(voice.queue_free)
	fight.add_child(voice)
	voice.play()


## İlk karede yalnız karşılanabilir, hasar sonrakinde
func _strike(impact: Impact, delta: float) -> void:
	if delta <= 0.0:
		return
	impact.ticks += 1
	var enemy: Enemy = impact.enemy if is_instance_valid(impact.enemy) else null
	if enemy and enemy.is_landing() and not enemy.dead:
		_hit_player(enemy, impact.place, impact.ticks == 1)
	if impact.ticks > 1 or enemy == null or not enemy.is_landing():
		_impacts.erase(impact)
		if enemy:
			enemy.falling_in = INF
			fight.queue.landed(enemy)


func _hit_player(enemy: Enemy, place: Vector2, parry_only: bool) -> void:
	var player := fight.player()
	var off := player.global_position - place
	if absf(off.x) > radius or absf(off.y) > LOW or not HitPath.is_open(enemy, player.hurtbox):
		return
	var side := signf(-off.x) if off.x != 0.0 else -player.facing
	var hit := HitData.create(damage, -side, 0.0, player.global_position.x + (player.facing if player.parry.is_open() else side))
	hit.attacker = enemy
	hit.parry_only = parry_only
	player.hurtbox.receive_hit(hit)


func _shake_others(landed: Enemy) -> void:
	for enemy: Enemy in fight.living():
		var gap := enemy.global_position - landed.global_position
		if enemy != landed and absf(gap.x) <= shock_radius and absf(gap.y) <= LOW:
			enemy.shaken(signf(gap.x) if gap.x != 0.0 else landed.scale.x, shock_push, shock_time)


## Dıştaki halka vuracağı yer, içindeki dolunca iner; kilitlenince parlar
func _draw_shadow(fall: Fall, share: float) -> void:
	var locked := share * fall_time >= fall_time - lock_time
	var foot := fall.enemy.position
	_draw_ellipse(foot, radius * share, Color(SHADOW, 0.6), true)
	_draw_ellipse(foot, radius + 1.0, Color(SHADOW, 0.9), false)
	_draw_ellipse(foot, radius, RING_LIGHT if locked else RING, false)


## Yere yatmış elips, piksel satırlarıyla
func _draw_ellipse(center: Vector2, half: float, color: Color, filled: bool) -> void:
	var unit := PixelGrid.fit(self, 1.0)
	var tall := half * 0.2
	var before := 0.0
	for row in range(-ceili(tall / unit), ceili(tall / unit) + 1):
		var y := row * unit
		var wide := half * sqrt(maxf(1.0 - pow(y / maxf(tall, unit), 2.0), 0.0))
		var top := center.y - 1.0 + y
		if filled:
			draw_rect(Rect2(center.x - wide, top, wide * 2.0, unit), color)
		else:
			var edge := maxf(absf(wide - before), unit * 2.0)
			draw_rect(Rect2(center.x - wide, top, edge, unit), color)
			draw_rect(Rect2(center.x + wide - edge, top, edge, unit), color)
		before = wide
