class_name PixelDust
extends Node2D
## Ayak tozu: az sayıda, kısa ömürlü, keskin kenarlı yuvarlak topaklar. Dünyada durur, oyuncuyla sürüklenmez (top_level).

const DRAG := 7.0

@export var light_color: Color = Color(0.72, 0.68, 0.62, 1.0)
@export var dark_color: Color = Color(0.5, 0.47, 0.45, 1.0)
@export var pixel_size: float = 0.5  ## İstenen piksel boyu (birim); PixelGrid ekrana oturtur

var _grains: Array[Grain] = []


class Grain:
	var position: Vector2
	var velocity: Vector2
	var ground_y: float
	var size: int
	var age: float = 0.0
	var lifetime: float
	var color: Color


func _ready() -> void:
	top_level = true


func _process(delta: float) -> void:
	if _grains.is_empty():
		return
	for grain: Grain in _grains:
		grain.age += delta
		grain.position += grain.velocity * delta
		grain.velocity *= exp(-DRAG * delta)
	_grains = _grains.filter(func(grain: Grain) -> bool: return grain.age < grain.lifetime)
	queue_redraw()


## direction 0: iki yana; -1 / 1: yalnız o yana savrulur
func emit_burst(burst: DustBurst, foot: Vector2, direction: float) -> void:
	for i in burst.count:
		var side := direction if direction != 0.0 else (1.0 if i % 2 else -1.0)
		var grain := Grain.new()
		grain.position = foot + Vector2(side * randf_range(1.0, 5.0), 0.0)
		grain.velocity = Vector2(side * randf_range(0.35, 1.0) * burst.side_speed, -randf_range(0.2, 1.0) * burst.rise_speed)
		grain.ground_y = foot.y
		grain.size = maxi(burst.size - i % 2, 1)
		grain.lifetime = burst.lifetime * randf_range(0.7, 1.0)
		grain.color = dark_color if i % 3 == 2 else light_color
		_grains.append(grain)
	queue_redraw()


func clear() -> void:
	_grains.clear()
	queue_redraw()


func _draw() -> void:
	if _grains.is_empty():
		return
	var shown := pixels()
	for rect: Rect2 in shown:
		draw_rect(rect, shown[rect])


## O an görünen piksel satırları ve renkleri (dünya konumu)
func pixels() -> Dictionary[Rect2, Color]:
	var shown: Dictionary[Rect2, Color] = {}
	var unit := PixelGrid.fit(self, pixel_size)
	for grain: Grain in _grains:
		var rows := ceili(grain.size * (1.0 - grain.age / grain.lifetime) / unit)
		var bottom := minf(grain.position.y, grain.ground_y)
		var center := snappedf(grain.position.x, unit)
		var radius := rows / 2.0
		for row in rows:
			var half := ceilf(sqrt(radius * radius - pow(row + 0.5 - radius, 2.0)) - 0.5) * unit
			if half > 0.0:
				shown[Rect2(center - half, bottom - (rows - row) * unit, half * 2.0, unit)] = grain.color
	return shown
