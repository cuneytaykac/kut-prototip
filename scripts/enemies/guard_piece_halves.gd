class_name GuardPieceHalves
extends Node2D
## Savunan Körmös'ün kırılan dağ parçası: iki yarı yarıktan ayrılıp düşer, korları söner; yere değince durur, bir süre kalır, sonra solar.
## Yalnız görüntü; dünyada durur (odanın çocuğu), kendini siler. Oyunun saatiyle yürür: kırılmanın duraksamasında havada asılı görünür.

const BOUNCE := 0.28                         ## İlk değişte kalan dikey hız
const REST_SPEED := 70.0                     ## Bundan yavaş inen artık sekmez
const LYING := 0.3                           ## Yerde, yüksekliğinin bu kadarı zeminin üstünde ortalanır

var age: float = 0.0
var _rules: GuardRules
var _ground: float
var _turns: Array[Node2D] = []               ## Her yarının dönen düğümü; annesi yeri ve yüzün yönünü taşır
var _velocities: Array[Vector2] = []
var _spins: Array[float] = []
var _heights: Array[float] = []
var _resting: Array[bool] = []
var _stone := ShaderMaterial.new()
var _glow := ShaderMaterial.new()


## at: parçanın ortası (dünya); size: figürün dünyadaki ölçeği (x eksi: sağa bakıyor); laid: parça geriye yatıktı
func _init(rules: GuardRules, at: Vector2, size: Vector2, laid: bool, direction: float, ground: float) -> void:
	_rules = rules
	_ground = ground
	_stone.shader = rules.piece_shader
	_glow.shader = rules.piece_shader
	_glow.set_shader_parameter(&"rim", 0.0)
	var starts := rules.half_laid_starts if laid else rules.half_starts
	for i in rules.half_stones.size():
		var spot := Node2D.new()
		var turn := Node2D.new()
		spot.position = at + starts[i] * size
		spot.scale = size
		turn.rotation = PI / 2.0 if laid else 0.0
		for layer: Array in [[rules.half_stones[i], _stone], [rules.half_glows[i], _glow]]:
			var sprite := Sprite2D.new()
			sprite.texture = layer[0]
			sprite.material = layer[1]
			turn.add_child(sprite)
		spot.add_child(turn)
		add_child(spot)
		_turns.append(turn)
		_velocities.append(Vector2(direction * rules.half_speeds[i].x, -rules.half_speeds[i].y))
		_spins.append(rules.half_spins[i] * direction * signf(size.x))
		_heights.append(rules.half_stones[i].get_height() * absf(size.y))
		_resting.append(false)


## Yarıların dünyadaki yerleri
func spots() -> PackedVector2Array:
	return PackedVector2Array(_turns.map(func(turn: Node2D) -> Vector2: return (turn.get_parent() as Node2D).global_position))


func is_resting() -> bool:
	return not _resting.has(false)


## Korun kalan ısısı (0..1)
func heat() -> float:
	return clampf(1.0 - age / _rules.cool_time, 0.0, 1.0)


func _process(delta: float) -> void:
	age += delta
	for i in _turns.size():
		if _resting[i]:
			continue
		var spot := _turns[i].get_parent() as Node2D
		var floor_y := _ground - _heights[i] * LYING
		_velocities[i].y += _rules.half_gravity * delta
		spot.position += _velocities[i] * delta
		_turns[i].rotation += _spins[i] * delta
		if spot.position.y >= floor_y and _velocities[i].y > 0.0:
			spot.position.y = floor_y
			if _velocities[i].y < REST_SPEED:
				_resting[i] = true
				continue
			_velocities[i] = Vector2(_velocities[i].x * 0.5, -_velocities[i].y * BOUNCE)
			_spins[i] *= 0.4
	_glow.set_shader_parameter(&"strength", heat())
	var left := _rules.half_rest + _rules.half_fade - age
	_stone.set_shader_parameter(&"strength", clampf(left / _rules.half_fade, 0.0, 1.0))
	if left <= 0.0:
		queue_free()
