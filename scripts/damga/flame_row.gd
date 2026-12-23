class_name FlameRow
extends Node2D
## Yan yana alev dilleri: flame.gdshader ile, ekran pikseli inceliğinde çizilir. Orijin sol uç ve taban çizgisi.
## Her göze (cell) ayrı güç verilir: 0 sönük, 1 tam boy, üstü parlama. Oyunun saatiyle yanar, duraksamada donar.

const SHADER := preload("res://assets/effects/flame.gdshader")
const CELLS := 64                            ## Gölgelendiricideki dizinin boyu
const FINE := 0.25                           ## İstenen piksel (birim)

@export var cell_size: float = 3.0
@export var height: float = 12.0             ## Tam güçte en uzun dil
@export var tongue_width: float = 2.3        ## Dilin yarı genişliği
@export var tallest: float = 100.0           ## Parlarken bile aşılmayan boy (birim)
@export var bed: float = 1.0                 ## Dillerin dibini birleştiren kor tabakası (0: yok)
@export var soot: float = 1.0                ## Üstündeki is (0: yok)

var powers: PackedFloat32Array = []
var _clock: float = 0.0
var _material: ShaderMaterial = ShaderMaterial.new()


func _init() -> void:
	powers.resize(CELLS)
	_material.shader = SHADER


func _ready() -> void:
	material = _material
	_clock = randf() * 100.0
	for value: Array in [[&"seed", randf() * 50.0], [&"cell_size", cell_size], [&"height", height], [&"tongue_width", tongue_width], [&"bed", bed], [&"tallest", tallest], [&"soot", soot]]:
		_material.set_shader_parameter(value[0], value[1])


func _process(delta: float) -> void:
	_clock += delta
	_material.set_shader_parameter(&"clock", _clock)
	_material.set_shader_parameter(&"power", powers)
	_material.set_shader_parameter(&"unit", PixelGrid.fit(self, FINE))
	queue_redraw()


func is_burning() -> bool:
	return Array(powers).any(func(power: float) -> bool: return power > 0.0)


## Yalnız yanan gözlerin üstünü boyar
func _draw() -> void:
	var first := -1
	var last := -1
	var top := minf(height * 1.8 * maxf(Array(powers).max(), 1.0), tallest * 1.8)
	for i in CELLS:
		if powers[i] > 0.0:
			first = i if first < 0 else first
			last = i
	if first >= 0:
		draw_rect(Rect2((first - 3) * cell_size, -top, (last - first + 7) * cell_size, top + 1.0), Color.WHITE)
