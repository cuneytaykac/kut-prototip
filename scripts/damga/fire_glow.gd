class_name FireGlow
extends Node2D
## Ateşin zemine ve çevresine vurduğu titrek ışık: fire_glow.gdshader ile, ince taneli basamaklarla. Orijin ilk gözün sol ucu ve taban.
## Güçler FlameRow ile aynı düzendedir.

const SHADER := preload("res://assets/effects/fire_glow.gdshader")
const SPREAD := 12                           ## Gölgelendiricideki REACH: ışık yanlara bu kadar göz taşar

@export var cell_size: float = 3.0
@export var height: float = 62.0
@export var depth: float = 10.0              ## Zeminin üst yüzünde aşağı inişi

var powers: PackedFloat32Array = []
var _clock: float = 0.0
var _material: ShaderMaterial = ShaderMaterial.new()


func _init() -> void:
	powers.resize(FlameRow.CELLS)
	_material.shader = SHADER


func _ready() -> void:
	material = _material
	for value: Array in [[&"seed", randf() * 50.0], [&"cell_size", cell_size], [&"height", height], [&"depth", depth]]:
		_material.set_shader_parameter(value[0], value[1])


func _process(delta: float) -> void:
	_clock += delta
	_material.set_shader_parameter(&"clock", _clock)
	_material.set_shader_parameter(&"power", powers)
	_material.set_shader_parameter(&"unit", PixelGrid.fit(self, FlameRow.FINE))
	queue_redraw()


func _draw() -> void:
	var first := -1
	var last := -1
	for i in FlameRow.CELLS:
		if powers[i] > 0.0:
			first = i if first < 0 else first
			last = i
	if first >= 0:
		draw_rect(Rect2((first - SPREAD) * cell_size, -height * 1.1, (last - first + 1 + SPREAD * 2) * cell_size, height * 1.1 + depth), Color.WHITE)
