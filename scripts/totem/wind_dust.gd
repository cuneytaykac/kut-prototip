class_name WindDust
extends Node2D
## Yel Adımı'nın ince beyaz tozu: dash dolunca ayakta açılan halka, dolu dash'te iki yana açılan kül.
## Taneler karakterin ayrıntısı kadar ince. Dünyada durur, oyunun saatiyle yürür.

const DRAG := 7.0
const FLATNESS := 0.24                       ## Halka yandan görünür: boyu eninin bu kadarı
const FALL := 60.0
const TONES: Array[Color] = [Color(1.0, 1.0, 0.98), Color(0.93, 0.92, 0.89), Color(0.76, 0.74, 0.71), Color(0.56, 0.54, 0.52)]

var _grains: Array[Grain] = []


class Grain:
	var position: Vector2
	var velocity: Vector2
	var age: float = 0.0
	var lifetime: float
	var size: float                          ## Birim


func _ready() -> void:
	top_level = true


func ring(foot: Vector2, rules: WindStepRules) -> void:
	for i in rules.ring_grains:
		var way := Vector2.from_angle(TAU * (i + randf()) / rules.ring_grains) * Vector2(1.0, FLATNESS)
		var push := rules.ring_radius * DRAG * randf_range(0.88, 1.05)   # sürtünmeyle tam yarıçapta durur
		_add(foot + way * 3.0 + Vector2(0.0, -1.0), way * push + Vector2(0.0, -randf_range(0.0, 7.0)), rules.ring_time * randf_range(0.75, 1.0), 0.5 if i % 3 == 0 else 0.25)


func part(foot: Vector2, direction: float, rules: WindStepRules) -> void:
	for i in rules.parted_grains:
		var side := 1.0 if i % 2 else -1.0       # biri öne (aşağı), biri arkaya (yukarı)
		_add(foot + Vector2(-direction * randf_range(0.0, 7.0), -0.5), Vector2(-direction * randf_range(5.0, 45.0), side * randf_range(6.0, 26.0) - (30.0 if side < 0.0 else 0.0)),
				rules.ring_time * randf_range(0.5, 1.0), 0.5 if i % 4 == 0 else 0.25)


func count() -> int:
	return _grains.size()


func _add(at: Vector2, velocity: Vector2, lifetime: float, size: float) -> void:
	var grain := Grain.new()
	grain.position = at
	grain.velocity = velocity
	grain.lifetime = lifetime
	grain.size = size
	_grains.append(grain)
	queue_redraw()


func _process(delta: float) -> void:
	if _grains.is_empty() or delta <= 0.0:
		return
	for grain: Grain in _grains:
		grain.age += delta
		grain.position += grain.velocity * delta
		grain.velocity *= exp(-DRAG * delta)
		grain.velocity.y += FALL * delta * grain.age / grain.lifetime
	_grains = _grains.filter(func(grain: Grain) -> bool: return grain.age < grain.lifetime)
	queue_redraw()


func _draw() -> void:
	for grain: Grain in _grains:
		var side := PixelGrid.fit(self, grain.size)
		draw_rect(Rect2(grain.position.snappedf(side), Vector2(side, side)), TONES[mini(int(grain.age / grain.lifetime * TONES.size()), TONES.size() - 1)])
