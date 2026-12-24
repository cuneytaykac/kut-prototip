class_name Arrow
extends Area2D
## Okçu Körmös'ün oku: atıldığı yönde dümdüz uçar. Dash'in içinden geçer, zıplayanın altından geçer, parry'de kırılır,
## zemine, duvara ve perdeye saplanır. Kök noktası okun ucudur; vuruş alanı aşağı doğru paylıdır (sahnede).

signal stuck(hit: Dictionary)                ## Saplandı; ışının bulduğu: position, normal, collider

const LENGTH := 10.0
const BREAK_AHEAD := 14.0
const BREAK_HEIGHT := Vector2(20, 40)        ## Dik gelen ok da kılıcın hizasında kırılır (oyuncunun ayağından yukarı)
const BROKEN_GRAVITY := 620.0

enum State { FLYING, STUCK, BROKEN }

var state: State = State.FLYING
var way: Vector2 = Vector2.LEFT              ## Uçtuğu yön, birim vektör; hiç dik değildir
var direction: float = -1.0                  ## Yatay yönü
var shooter: Enemy
var stats: ArrowStats
var _start: Vector2
var _passed: bool = false                    ## Oyuncu atışta okun ucundan yakındı: ona değmez
var _touching: bool = false
var _pieces: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]   ## Kırık parçaların hızı

@onready var figure: Node2D = $Figure
@onready var flying: Node2D = $Figure/Flying
@onready var front: Sprite2D = $Figure/Front
@onready var back: Sprite2D = $Figure/Back
@onready var sparks: PixelDust = $Sparks


func setup(from: Enemy, rules: ArrowStats, toward: Vector2) -> void:
	shooter = from
	stats = rules
	way = toward
	direction = signf(toward.x)


func _ready() -> void:
	_start = global_position
	figure.scale.x *= -direction              # resimde uç sola bakar
	figure.rotation = Vector2(direction, 0.0).angle_to(way)
	var shape := $CollisionShape2D as CollisionShape2D
	shape.position = -way * LENGTH / 2.0 + Vector2(0.0, shape.position.y)
	shape.rotation = figure.rotation
	var player := shooter.target()
	_passed = player != null and (player.global_position + EnemyAwareness.PLAYER_MIDDLE - global_position).dot(way) < 0.0


func _physics_process(delta: float) -> void:
	match state:
		State.FLYING:
			_fly(delta)
		State.BROKEN:
			_pieces[0].y += BROKEN_GRAVITY * delta
			_pieces[1].y += BROKEN_GRAVITY * delta
			front.position += _pieces[0] * delta
			back.position += _pieces[1] * delta
			front.rotation -= 9.0 * delta
			back.rotation += 7.0 * delta


func _fly(delta: float) -> void:
	var step := way * stats.speed * delta
	var ray := PhysicsRayQueryParameters2D.create(global_position, global_position + step, HitPath.SOLID)
	var wall := get_world_2d().direct_space_state.intersect_ray(ray)
	if not wall.is_empty():
		global_position = wall["position"] + way * 1.5
		_stick(stats.stick_time)
		stuck.emit(wall)
		return
	global_position += step
	if _start.distance_to(global_position) > stats.reach:
		queue_free()
		return
	_strike()
	queue_redraw()


## İlk temas karesi yalnız karşılanabilir, hasar sonrakinde (domuzun burnu gibi)
func _strike() -> void:
	var touched := false
	for area: Area2D in get_overlapping_areas():
		var box := area as Hurtbox
		var player := box.owner as Player if box else null
		if player == null or _passed or player.state == Player.State.DASH:
			continue
		touched = true
		if not is_instance_valid(shooter):
			_break_apart()
			return
		var before := player.health.hp
		var hit := HitData.create(stats.damage, direction, 0.0, player.global_position.x - direction * 8.0)
		hit.attacker = shooter
		hit.parry_only = not _touching
		box.receive_hit(hit)
		if state != State.FLYING:
			return
		if player.parry.is_protected():      # az önce başka bir hamleyi karşıladı: ok da kırılır
			_break_apart()
			return
		if player.health.hp < before:
			queue_free()
			return
	_touching = touched


## Parry: ikiye bölünür, parçalar düşer
func _break_apart() -> void:
	var player := shooter.target() if is_instance_valid(shooter) else null
	if player:                               # ucu gövdeye girmişti: kılıcın önünde kırılır
		var foot := player.global_position
		global_position = Vector2(foot.x - direction * BREAK_AHEAD, clampf(global_position.y, foot.y - BREAK_HEIGHT.y, foot.y - BREAK_HEIGHT.x))
	_fall_in_two()
	if stats.spark_burst:
		sparks.emit_burst(stats.spark_burst, global_position, -direction)
	_fade(0.35)
	queue_redraw()


func break_apart() -> void:
	if state == State.FLYING:
		_break_apart()


## Saplandığı perde yıkıldı
func knock_off() -> void:
	if state == State.STUCK:
		_fall_in_two()


## Parçalar düşer: figür düzelir, açıyı parçalar taşır
func _fall_in_two() -> void:
	state = State.BROKEN
	flying.visible = false
	for piece: Sprite2D in [front, back]:
		piece.visible = true
		piece.rotation = figure.rotation * signf(figure.scale.x)
	figure.rotation = 0.0
	_pieces = [Vector2(-40.0, -120.0), Vector2(70.0, -170.0)]


func _stick(time: float) -> void:
	state = State.STUCK
	_fade(time)
	queue_redraw()


func _fade(after: float) -> void:
	set_deferred(&"monitoring", false)
	var tween := create_tween()
	tween.tween_interval(after)
	tween.tween_property(figure, ^"modulate:a", 0.0, stats.fade_time)
	tween.tween_callback(queue_free)


## Dipten geriye turkuaz iz: önde parlak, sona doğru saydam
func _draw() -> void:
	if state != State.FLYING:
		return
	var unit := PixelGrid.fit(self, 0.5)
	var flown := minf(_start.distance_to(global_position), stats.trail_length)
	var steps := floori(flown / unit)
	for i in steps:
		var share := float(i) / steps
		var spot := -way * (LENGTH + i * unit)
		if way.y != 0.0:
			spot = (spot / unit).round() * unit
		draw_rect(Rect2(spot.x - unit / 2.0, spot.y - stats.trail_width / 2.0 - unit / 2.0, unit, stats.trail_width + unit), Color(stats.trail_color, (1.0 - share) * 0.8))
		draw_rect(Rect2(spot.x - unit / 2.0, spot.y - unit / 2.0, unit, unit), Color(stats.trail_light, pow(1.0 - share, 2.0)))
