class_name StormWall
extends StaticBody2D
## Kül fırtınası: dövüş sürerken yolu kapatır, bitince dağılır.

const WIDTH := 90.0                          ## Görünen genişlik; durdurduğu yer bundan dar
const HEIGHT := 250.0
const SOLID_WIDTH := 20.0

const SHADER := preload("res://assets/scenery/shaders/ash_wall.gdshader")
const CLOSE_TIME := 0.3
const OPEN_TIME := 0.45

var is_open: bool = false
var _shape := CollisionShape2D.new()


func _ready() -> void:
	z_index = 3
	collision_layer = 1
	collision_mask = 0
	var box := RectangleShape2D.new()
	box.size = Vector2(SOLID_WIDTH, 600.0)
	_shape.shape = box
	_shape.position.y = -300.0
	add_child(_shape)
	var used := ShaderMaterial.new()
	used.shader = SHADER
	used.set_shader_parameter(&"size", Vector2(WIDTH, HEIGHT))
	material = used
	_set_density(0.0)
	create_tween().tween_method(_set_density, 0.0, 1.0, CLOSE_TIME)


func open() -> void:
	is_open = true
	_shape.disabled = true
	create_tween().tween_method(_set_density, 1.0, 0.0, OPEN_TIME)


func _set_density(amount: float) -> void:
	(material as ShaderMaterial).set_shader_parameter(&"density", amount)


func _draw() -> void:
	draw_polygon(
		PackedVector2Array([Vector2(-WIDTH / 2.0, -HEIGHT), Vector2(WIDTH / 2.0, -HEIGHT), Vector2(WIDTH / 2.0, 0.0), Vector2(-WIDTH / 2.0, 0.0)]),
		PackedColorArray([Color.WHITE]),
		PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]))
