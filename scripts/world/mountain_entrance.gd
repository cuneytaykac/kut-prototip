class_name MountainEntrance
extends EnemyEntrance
## Dağdan inenler: dağın yarığı parlar, oradan koyu bir iz gökte yay çizip iner; ineceği yerde gölge büyür.
## Körmös baltasını yere saplayarak iner, söküp yürür; Okçu dizinin üstüne iner, doğrulur. İniş vurmaz.

const CRACK := Vector2(306.5, 127.0)         ## Yarığın ekrandaki yeri; kamera odanın solundayken
const CRACK_FOLLOW := 0.05                   ## Dağ katının kayması (steppe_look, mountain)
const CRACK_SINK := 0.2                      ## ve kamera yükselince inmesi
const GLOW_LAYER := "mountain_glow"
const FLASH := Vector2(3.0, 19.0)            ## Yarıkta yanan ışığın yarı boyları (birim)
const SHADOW := Color(0.09, 0.08, 0.11)

@export var fall_time: float = 0.7           ## Parlamadan inişe (sn)
@export var leave_time: float = 0.12         ## İz yarıktan bu kadar sonra çıkar
@export var pull_time: float = 0.25          ## Saplı baltayı sökmesi
@export var stagger: float = 0.12            ## Aynı dalgada iki iniş arası
@export var arc_height: float = 110.0        ## Yayın yarıktan yukarı çekilişi
@export var arc_speed: float = 1.5           ## 1: düzgün hız; büyüdükçe uzakta ağır, inerken hızlı
@export var smoke_life: float = 0.3
@export var smoke_size: Vector2 = Vector2(0.7, 2.6)   ## Dağdayken ve inerken yarıçap (birim)
@export var smoke_drift: Vector2 = Vector2(3.0, 16.0) ## Dağılma hızı, dağdayken ve inerken (birim/sn)
@export var smoke_color: Color = Color(0.13, 0.12, 0.17)
@export var smoke_edge: Color = Color(0.27, 0.25, 0.31)
@export var tip_color: Color = Color(0.36, 0.93, 0.87)
@export var landing_dust: DustBurst
@export var landing_shake: Vector2 = Vector2(2.0, 0.12)   ## Güç, süre

var _time: float = 0.0
var _falls: Array[Fall] = []
var _puffs: Array[Puff] = []
var _far := Node2D.new()                     ## Yarığın ışığı burada çizilir: dağ gibi zeminin arkasında kalır

@onready var dust: PixelDust = $Dust


class Fall:
	var enemy: Enemy
	var start: float
	var flown: float = 0.0
	var lit: bool = false


class Puff:
	var position: Vector2
	var radius: float
	var drift: Vector2
	var age: float = 0.0


func _ready() -> void:
	_far.z_as_relative = false
	_far.z_index = LdtkLevelLoader.SCENERY_Z - 1
	_far.draw.connect(_draw_far)
	add_child(_far)


func bring(enemies: Array[Enemy], refit: Callable) -> void:
	super(enemies, refit)
	for i in enemies.size():
		var fall := Fall.new()
		fall.enemy = enemies[i]
		fall.start = _start_of(i)
		_falls.append(fall)


## Kaçıncı düşman ne zaman yola çıkar
func _start_of(index: int) -> float:
	return index * stagger


func _physics_process(delta: float) -> void:
	_time += delta
	for puff: Puff in _puffs:
		puff.age += delta
		puff.position += puff.drift * delta
	_puffs = _puffs.filter(func(puff: Puff) -> bool: return puff.age < smoke_life)
	for fall: Fall in _falls.duplicate():
		var time := _time - fall.start
		if time < 0.0:
			continue
		if not fall.lit:
			fall.lit = true
			set_off.emit(fall.enemy, fall_time - time)
			get_tree().call_group(Backdrop.GROUP, &"flash", GLOW_LAYER, fall_time * 0.6)
		_aim(fall, fall_time - time)
		_fly(fall, clampf((time - leave_time) / (fall_time - leave_time), 0.0, 1.0))
		if time + TimedClip.TOLERANCE >= fall_time:
			_land(fall)
	queue_redraw()
	_far.queue_redraw()
	if _falls.is_empty() and _puffs.is_empty() and _time > smoke_life + landing_dust.lifetime + fall_time + stagger:
		queue_free()


func _aim(fall: Fall, _left: float) -> void:
	_refit.call(fall.enemy)


## Yolun bu karede geçilen parçasına duman bırakır
func _fly(fall: Fall, share: float) -> void:
	var goal := pow(share, arc_speed)
	var steps := ceili((goal - fall.flown) / 0.004)
	for i in steps:
		var at := lerpf(fall.flown, goal, (i + 1.0) / steps)
		var puff := Puff.new()
		puff.radius = lerpf(smoke_size.x, smoke_size.y, at) * randf_range(0.35, 1.0)
		puff.position = _path(fall, at) + Vector2.from_angle(randf() * TAU) * puff.radius * randf_range(0.0, 0.7)
		puff.drift = Vector2(randf_range(-1.0, 1.0), randf_range(-1.2, 0.2)) * lerpf(smoke_drift.x, smoke_drift.y, at)
		_puffs.append(puff)
	fall.flown = goal


func _draw_far() -> void:
	for fall: Fall in _falls:
		if fall.lit:
			_draw_flash(clampf((_time - fall.start) / (fall_time * 0.45), 0.0, 1.0))


## Yarığın içi bir an turkuaz yanar
func _draw_flash(share: float) -> void:
	var power := sin(share * PI)
	if power <= 0.0:
		return
	var at := _crack()
	for row in range(-floori(FLASH.y), floori(FLASH.y) + 1):
		var half := FLASH.x * (1.0 - absf(row) / FLASH.y) * power
		_far.draw_rect(Rect2(at.x - half * 2.2, at.y + row, half * 4.4, 1.0), Color(tip_color, 0.35 * power))
		_far.draw_rect(Rect2(at.x - half, at.y + row, half * 2.0, 1.0), tip_color.lerp(Color.WHITE, 0.6))


func _crack() -> Vector2:
	var corner := Backdrop.view_corner(get_viewport())      # dağ sarsıntıda dünyada durur, ışığı da
	var risen := get_viewport().get_camera_2d().limit_bottom - Backdrop.VIEW.y - corner.y
	return corner + CRACK + Vector2(-corner.x * CRACK_FOLLOW, risen * CRACK_SINK)


func _path(fall: Fall, share: float) -> Vector2:
	var from := _crack()
	var to := fall.enemy.position + Vector2(0.0, -16.0)
	var bend := Vector2(lerpf(from.x, to.x, 0.7), from.y - arc_height)
	return from.lerp(bend, share).lerp(bend.lerp(to, share), share)


func _land(fall: Fall) -> void:
	_falls.erase(fall)
	_step_in(fall.enemy)
	fall.enemy.land(pull_time)
	for side: float in [-1.0, 1.0]:
		dust.emit_burst(landing_dust, fall.enemy.global_position, side)
	Events.screen_shake_requested.emit(landing_shake.x, landing_shake.y)


func _draw() -> void:
	var unit := PixelGrid.fit(self, 0.5)
	for fall: Fall in _falls:
		if fall.lit:
			_draw_shadow(fall, clampf((_time - fall.start) / fall_time, 0.0, 1.0))
	for puff: Puff in _puffs:
		_draw_disc(puff.position, _puff_size(puff) + unit, smoke_edge, unit)
	for puff: Puff in _puffs:
		_draw_disc(puff.position, _puff_size(puff), smoke_color, unit)
	for fall: Fall in _falls:
		if fall.flown > 0.0:
			_draw_disc(_path(fall, fall.flown), lerpf(1.0, 2.2, fall.flown), tip_color, unit)
			_draw_disc(_path(fall, fall.flown), lerpf(0.5, 1.0, fall.flown), Color.WHITE, unit)


## Uçta kalın, geride hızla ufalanır
func _puff_size(puff: Puff) -> float:
	return puff.radius * pow(1.0 - puff.age / smoke_life, 1.8)


func _draw_shadow(fall: Fall, share: float) -> void:
	var half := lerpf(6.0, 24.0, share)
	var foot := fall.enemy.position
	for row in 5:
		var width := half * sqrt(1.0 - pow((row - 2.0) / 2.6, 2.0))
		draw_rect(Rect2(foot.x - width, foot.y - 3.0 + row, width * 2.0, 1.0), Color(SHADOW, lerpf(0.35, 0.8, share)))


## Keskin kenarlı yuvarlak
func _draw_disc(center: Vector2, radius: float, color: Color, unit: float) -> void:
	var step := unit if radius < 3.0 else maxf(unit, 1.0)
	for row in range(-floori(radius / step), floori(radius / step) + 1):
		var y := row * step
		var half := snappedf(sqrt(maxf(radius * radius - y * y, 0.0)), unit)
		if half > 0.0:
			draw_rect(Rect2(snappedf(center.x, unit) - half, snappedf(center.y, unit) + y, half * 2.0, step), color)
