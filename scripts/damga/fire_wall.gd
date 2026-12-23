class_name FireWall
extends Node2D
## Alev kütlesi: fire_wall.gdshader ile üç sıra, ekran pikseli inceliğinde. Orijin ilk gözün sol ucu.
## Her göze güç (0 sönük, 1 tam boy, üstü parlama) ve taban yüksekliği verilir. Oyunun saatiyle yanar, duraksamada donar.

const SHADER := preload("res://assets/effects/fire_wall.gdshader")
const CELLS := 64                            ## Gölgelendiricideki dizinin boyu
const SHADES := 4                            ## Arkasında alevin koyulduğu en çok figür
const REACH := 1.5                           ## Kopan parçalar boyun bu katına kadar çıkar

@export var cell_size: float = 3.0
@export var height: float = 32.0             ## Tam güçte en uzun dil (birim)
@export var under: float = 0.0               ## Tabanın altına inen pay (havadaki kuyruk)
@export var swirl: float = 1.0

var powers: PackedFloat32Array = []
var bases: PackedFloat32Array = []           ## Taban çizgisi, düğümün düzleminde y; sönük gözde de komşusununki yazılır
var lean: float = 0.0                        ## Yana yatma: koşan gövdede alev geride kalır
var shades: PackedVector4Array = []          ## Önünde duran figürler: orta (x, y), yarı en, yarı boy; düğümün düzleminde
var _clock: float = 0.0
var _material: ShaderMaterial = ShaderMaterial.new()


func _init() -> void:
	powers.resize(CELLS)
	bases.resize(CELLS)
	shades.resize(SHADES)
	_material.shader = SHADER


func _ready() -> void:
	material = _material
	_clock = randf() * 100.0
	for value: Array in [[&"seed", randf() * 50.0], [&"cell_size", cell_size], [&"height", height], [&"under", under], [&"swirl", swirl]]:
		_material.set_shader_parameter(value[0], value[1])


func _process(delta: float) -> void:
	_clock += delta
	if is_burning():
		_material.set_shader_parameter(&"clock", _clock)
		_material.set_shader_parameter(&"power", powers)
		_material.set_shader_parameter(&"base", bases)
		_material.set_shader_parameter(&"lean", lean)
		_material.set_shader_parameter(&"shades", shades)
		_material.set_shader_parameter(&"unit", PixelGrid.fit(self, FlameRow.FINE))
	queue_redraw()


func is_burning() -> bool:
	return Array(powers).max() > 0.0


## Gövde kutusunun (hurtbox) duvarın düzlemindeki yeri: orta ve yarı ölçü
static func shade_of(box: Node2D, wall: Node2D, share: float) -> Vector4:
	var shape := box.get_node(^"CollisionShape2D") as CollisionShape2D
	var middle := wall.to_local(shape.global_position)
	var half := shape.shape.get_rect().size / 2.0 * share
	return Vector4(middle.x, middle.y, half.x, half.y)


## Yalnız yanan gözlerin üstünü boyar
func _draw() -> void:
	var first := -1
	var last := -1
	var top := INF
	var bottom := -INF
	for i in CELLS:
		if powers[i] > 0.0:
			first = i if first < 0 else first
			last = i
			top = minf(top, bases[i] - height * powers[i] * REACH)
			bottom = maxf(bottom, bases[i] + under * powers[i])
	if first >= 0:
		var side := (bottom - top) * (0.3 + absf(lean))
		draw_rect(Rect2(first * cell_size - side, top, (last - first + 1) * cell_size + side * 2.0, bottom - top), Color.WHITE)
