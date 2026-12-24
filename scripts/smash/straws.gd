class_name Straws
extends Node2D
## Havalanan saman telleri: ince, hafif, kendi rengiyle. Sayısı ve ömrü sınırlı; yer yoksa yenisi çıkmaz.

const GRAVITY := 210.0
const DRAG := 2.6
const TURNS := 16.0
const TONES: Array[Color] = [Color(0.98, 0.86, 0.52), Color(0.87, 0.67, 0.29), Color(0.72, 0.52, 0.2), Color(0.5, 0.42, 0.22)]     ## Ot resimlerinin kendi tonları

var settings: GrassSettings
var _straws: Array[Straw] = []


class Straw:
	var position: Vector2
	var velocity: Vector2
	var angle: float
	var spin: float
	var length: float
	var color: Color
	var age: float = 0.0
	var lifetime: float
	var floor_y: float


func count() -> int:
	return _straws.size()


func room_left() -> int:
	return settings.most_straws - _straws.size()


func fling(place: Vector2, direction: float, power: float, floor_y: float) -> void:
	if room_left() <= 0:
		return
	var straw := Straw.new()
	straw.position = place + Vector2(randf_range(-2.0, 2.0), randf_range(-3.0, 2.0))
	straw.velocity = Vector2(direction * randf_range(25.0, 150.0) + randf_range(-18.0, 18.0), -randf_range(35.0, 135.0)) * power
	straw.angle = randf_range(-0.5, 0.5) - PI / 2.0
	straw.spin = randf_range(3.0, 15.0) * (direction if randf() < 0.8 else -direction)
	straw.length = randf_range(settings.straw_length.x, settings.straw_length.y)
	straw.color = TONES[randi() % TONES.size()]
	straw.lifetime = randf_range(settings.straw_life.x, settings.straw_life.y)
	straw.floor_y = floor_y
	_straws.append(straw)


func _process(delta: float) -> void:
	if _straws.is_empty():
		return
	if delta > 0.0:
		for straw: Straw in _straws:
			straw.age += delta
			straw.velocity.y += GRAVITY * delta
			straw.velocity *= exp(-DRAG * delta)
			straw.position += straw.velocity * delta
			straw.angle += straw.spin * delta
			if straw.position.y > straw.floor_y - 0.5:
				straw.position.y = straw.floor_y - 0.5
				straw.velocity = Vector2.ZERO
				straw.spin = 0.0
				straw.angle = 0.0
		_straws = _straws.filter(func(straw: Straw) -> bool: return straw.age < straw.lifetime)
	queue_redraw()


func _draw() -> void:
	var unit := PixelGrid.fit(self, 0.5)
	for straw: Straw in _straws:
		var left := clampf((straw.lifetime - straw.age) / 0.2, 0.0, 1.0)
		var half := Vector2.from_angle(roundf(straw.angle / TAU * TURNS) / TURNS * TAU) * straw.length * left / 2.0
		draw_line(straw.position - half, straw.position + half, straw.color, unit)
