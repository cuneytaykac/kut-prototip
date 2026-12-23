class_name FlameCrescent
extends Node2D
## Bir savuruşun alevden hilali. Kılıç izinin (SwordTrail) yolunu kullanır, onun üstüne biner; iz olduğu gibi kalır.
## İki kat: uzun dilli kütle figürlerin arkasında, namlu yolundaki ince akkor şerit önünde ve kısa ömürlü.
## Vuruş sürerken çırakla gider, sonra yerinde söner.

const SHADER := preload("res://assets/effects/flame_crescent.gdshader")
const STEPS := 56
const FRONT_TIME := 0.42                     ## Ön şeridin ömrü, hilalinkinin payı
const FRONT_LICK := 0.3
const BACK_Z := -3
const INNER := 0.72                          ## Kalınlık, namlu boyunun payı

var settings: SwordFireSettings
var arc: SwordTrailArc
var player: Player
var source_scale: float = 0.125
var grow: float = 1.0                        ## Son vuruşun hilali daha büyük
var age: float = 0.0
var _path: float = 0.0
var _inner: float = 0.0
var _held: bool = true
var _clock: float = WindEmbers.dice.randf() * 60.0
var _coats: Array[Node2D] = []


func _ready() -> void:
	scale.x = signf(player.combat.facing)
	global_position = player.global_position
	for front: bool in [false, true]:
		var coat := Node2D.new()
		var paint := ShaderMaterial.new()
		paint.shader = SHADER
		var lick := settings.crescent_lick * grow * (FRONT_LICK if front else 1.0)
		var mesh := _strip(lick)
		coat.material = paint
		coat.z_index = 1 if front else BACK_Z
		coat.draw.connect(func() -> void: coat.draw_mesh(mesh, null))
		for value: Array in [[&"path", _path], [&"inner", _inner * (0.45 if front else 1.0)], [&"lick", lick], [&"tone", 1.0 if front else 0.8], [&"seed", WindEmbers.dice.randf() * 40.0], [&"ground", 0.0]]:
			paint.set_shader_parameter(value[0], value[1])
		add_child(coat)
		_coats.append(coat)
	_show()


func _process(delta: float) -> void:
	age += delta
	_clock += delta
	_held = _held and player.combat.phase == PlayerCombat.Phase.ACTIVE
	if _held:
		global_position = player.global_position
	if age >= settings.crescent_time:
		queue_free()
	_show()


func _show() -> void:
	var opened := 1.0 if arc.head_time <= 0.0 else lerpf(arc.head_start, 1.0, minf(age / arc.head_time, 1.0))
	for i in _coats.size():
		var paint := _coats[i].material as ShaderMaterial
		paint.set_shader_parameter(&"age", minf(age / (settings.crescent_time * (FRONT_TIME if i == 1 else 1.0)), 1.0))
		paint.set_shader_parameter(&"head", opened)
		paint.set_shader_parameter(&"clock", _clock)
		paint.set_shader_parameter(&"unit", PixelGrid.fit(self, FlameRow.FINE))
		_coats[i].queue_redraw()


## Işık kaynağı: yolun öndeki yarısı
func fire() -> Vector4:
	var tip := arc.tip_at(0.75) * source_scale
	var x := global_position.x + tip.x * scale.x
	return Vector4(x - 8.0, x + 8.0, global_position.y + minf(tip.y + 14.0, 0.0), 1.0 - age / settings.crescent_time)


## Yol boyunca şerit; UV: yol boyunca ve uçtan dışarı, birim
func _strip(lick: float) -> ArrayMesh:
	var points: PackedVector3Array = []
	var uvs: PackedVector2Array = []
	var indices: PackedInt32Array = []
	_path = 0.0
	_inner = 0.0
	for i in STEPS + 1:
		_inner = maxf(_inner, (arc.tip_at(i / float(STEPS)) - arc.hilt_at(i / float(STEPS))).length() * source_scale * INNER)
	var before := arc.tip_at(0.0) * source_scale
	for i in STEPS + 1:
		var tip := arc.tip_at(i / float(STEPS)) * source_scale
		var hilt := arc.hilt_at(i / float(STEPS)) * source_scale
		var out := (tip - hilt).normalized()
		_path += tip.distance_to(before)
		before = tip
		for depth: float in [-minf(_inner, tip.distance_to(hilt)), lick * 1.5]:
			var at := tip + out * depth
			points.append(Vector3(at.x, at.y, 0.0))
			uvs.append(Vector2(_path, depth))
		if i > 0:
			var k := i * 2
			indices.append_array([k - 2, k - 1, k, k - 1, k + 1, k])
	var parts: Array = []
	parts.resize(Mesh.ARRAY_MAX)
	parts[Mesh.ARRAY_VERTEX] = points
	parts[Mesh.ARRAY_TEX_UV] = uvs
	parts[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts)
	return mesh
