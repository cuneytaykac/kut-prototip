class_name IronShards
extends Node2D
## Kırılan demir yüzün parçaları: ince, düzensiz kıymıklar. Kızgın fırlar, yere düşüp seker, soğuyup kararır, incelip kaybolur.
## Yalnız görüntü; dünyada durur (top_level). Oyunun saatiyle yürür: kırılmanın duraksamasında havada asılı görünür.

const GRAVITY := 760.0
const BOUNCE := 0.38                         ## Sekince kalan dikey hız
const REST_SPEED := 45.0                     ## Bundan yavaş inen artık sekmez
const FADE := 0.25                           ## Sonunda bu sürede incelir
const TONES: Array[Color] = [Color(1.0, 0.98, 0.87), Color(1.0, 0.75, 0.28), Color(0.94, 0.41, 0.09), Color(0.59, 0.13, 0.06), Color(0.3, 0.31, 0.35)]
const STOPS: Array[float] = [0.0, 0.15, 0.35, 0.65, 1.0]     ## Soğumanın payı; boar_body.gdshader ile aynı sıra

@export var count: int = 14
@export var length: Vector2 = Vector2(1.6, 4.0)          ## Birim
@export var width: Vector2 = Vector2(0.7, 1.5)
@export var side_speed: Vector2 = Vector2(-60.0, 190.0)  ## Vuruşun yönüne
@export var rise_speed: Vector2 = Vector2(40.0, 230.0)
@export var cool_time: Vector2 = Vector2(0.35, 0.85)     ## Akkordan soğuk demire
@export var lifetime: float = 1.5

var _shards: Array[Shard] = []
var _ground: float = 0.0
var _age: float = 0.0


class Shard:
	var position: Vector2
	var velocity: Vector2
	var angle: float
	var spin: float
	var corners: PackedVector2Array          ## Dörtgen, ortasına göre
	var cool_time: float
	var resting: bool = false


func _ready() -> void:
	top_level = true


## at: yüzün ortası; radius: parçaların dağıldığı yarıçap; direction: vuruşun yönü; ground: zeminin y'si
func burst(at: Vector2, radius: float, direction: float, ground: float) -> void:
	_shards.clear()
	_ground = ground
	_age = 0.0
	for i in count:
		var shard := Shard.new()
		var from := Vector2.from_angle(TAU * (i + randf()) / count) * radius * randf_range(0.4, 1.15)
		shard.position = at + from
		shard.velocity = Vector2(direction * randf_range(side_speed.x, side_speed.y) + from.x * 9.0, -randf_range(rise_speed.x, rise_speed.y))
		shard.angle = randf() * TAU
		shard.spin = randf_range(9.0, 24.0) * (1.0 if i % 2 else -1.0)
		shard.cool_time = randf_range(cool_time.x, cool_time.y)
		var half := Vector2(randf_range(length.x, length.y), randf_range(width.x, width.y)) / 2.0
		# Kırık levha: dört köşesi de eğri, uçları küt
		shard.corners = [Vector2(-half.x * randf_range(0.5, 1.0), -half.y * randf_range(0.3, 1.0)), Vector2(half.x * randf_range(0.1, 1.0), -half.y),
			Vector2(half.x, half.y * randf_range(0.0, 0.9)), Vector2(-half.x * randf_range(0.1, 1.0), half.y)]
		_shards.append(shard)
	queue_redraw()


func clear() -> void:
	_shards.clear()
	queue_redraw()


func time_left() -> float:
	return 0.0 if _shards.is_empty() else maxf(lifetime - _age, 0.0)


func shown() -> int:
	return _shards.size()


func _process(delta: float) -> void:
	if _shards.is_empty() or delta <= 0.0:
		return
	_age += delta
	if _age >= lifetime:
		clear()
		return
	for shard: Shard in _shards:
		if not shard.resting:
			_fly(shard, delta)
	queue_redraw()


func _fly(shard: Shard, delta: float) -> void:
	shard.velocity.y += GRAVITY * delta
	shard.position += shard.velocity * delta
	shard.angle += shard.spin * delta
	if shard.position.y < _ground - 0.5 or shard.velocity.y < 0.0:
		return
	shard.position.y = _ground - 0.5
	if shard.velocity.y > REST_SPEED:
		shard.velocity = Vector2(shard.velocity.x * 0.55, -shard.velocity.y * BOUNCE)
		shard.spin *= -0.5
		return
	shard.resting = true
	shard.angle = roundf(shard.angle / PI) * PI  # yassı yatar


func _tone(shard: Shard) -> Color:
	var share := minf(_age / shard.cool_time, 1.0)
	for i in range(1, STOPS.size()):
		if share <= STOPS[i]:
			return TONES[i - 1].lerp(TONES[i], (share - STOPS[i - 1]) / (STOPS[i] - STOPS[i - 1]))
	return TONES.back()


func _draw() -> void:
	var unit := PixelGrid.fit(self, 0.25)
	var thin := clampf((lifetime - _age) / FADE, 0.0, 1.0)
	for shard: Shard in _shards:
		_draw_shard(shard, unit, thin)


## Satır satır doldurur: kenarı ekran pikseline oturur; alt satırı koyu, kıymığın kalınlığı görünsün
func _draw_shard(shard: Shard, unit: float, thin: float) -> void:
	var points: PackedVector2Array = []
	var top := INF
	var bottom := -INF
	for corner: Vector2 in shard.corners:
		var point := shard.position + (corner * thin).rotated(shard.angle)
		points.append(point)
		top = minf(top, point.y)
		bottom = maxf(bottom, point.y)
	var tone := _tone(shard)
	var first := floori(top / unit)
	var last := ceili(bottom / unit) - 1
	for row in range(first, last + 1):
		var left := INF
		var right := -INF
		var y := clampf((row + 0.5) * unit, top, bottom)
		for i in points.size():
			var a := points[i]
			var b := points[(i + 1) % points.size()]
			if minf(a.y, b.y) <= y and maxf(a.y, b.y) >= y:
				var x := a.x if is_equal_approx(a.y, b.y) else lerpf(a.x, b.x, (y - a.y) / (b.y - a.y))
				left = minf(left, x)
				right = maxf(right, x)
		if left > right:
			continue
		var from := floorf(left / unit) * unit
		var wide := maxf(ceilf(right / unit) * unit - from, unit)
		draw_rect(Rect2(from, row * unit, wide, unit), tone.darkened(0.35) if row == last and last > first else tone)
