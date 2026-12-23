class_name EmberGrains
extends Node2D
## Ateşten kopan tek piksellik kıvılcımlar: yükselir, savrulur, soğuyup kararır. Dünyada durur (top_level), oyunun saatiyle yürür.

const DRAG := 2.2
const TONES: Array[Color] = [Color(1.0, 0.95, 0.66), Color(1.0, 0.6, 0.16), Color(0.85, 0.24, 0.05), Color(0.4, 0.08, 0.05), Color(0.13, 0.11, 0.12)]

var _grains: Array[Grain] = []


class Grain:
	var position: Vector2
	var velocity: Vector2
	var lift: float
	var age: float = 0.0
	var lifetime: float
	var size: float                          ## Birim


func _ready() -> void:
	top_level = true


func emit(at: Vector2, velocity: Vector2, lifetime: float, lift: float = 60.0, size: float = 0.25) -> void:
	var grain := Grain.new()
	grain.position = at
	grain.velocity = velocity
	grain.lifetime = lifetime
	grain.lift = lift
	grain.size = size
	_grains.append(grain)


func clear() -> void:
	_grains.clear()
	queue_redraw()


func count() -> int:
	return _grains.size()


func _process(delta: float) -> void:
	if _grains.is_empty() or delta <= 0.0:
		return
	for grain: Grain in _grains:
		grain.age += delta
		grain.velocity.x += sin(grain.age * 23.0 + grain.lifetime * 90.0) * 90.0 * delta
		grain.velocity.y -= grain.lift * delta
		grain.velocity *= exp(-DRAG * delta)
		grain.position += grain.velocity * delta
	_grains = _grains.filter(func(grain: Grain) -> bool: return grain.age < grain.lifetime)
	queue_redraw()


func _draw() -> void:
	for grain: Grain in _grains:
		var side := PixelGrid.fit(self, grain.size)
		draw_rect(Rect2(grain.position.snappedf(side), Vector2(side, side)), TONES[mini(int(grain.age / grain.lifetime * TONES.size()), TONES.size() - 1)])
