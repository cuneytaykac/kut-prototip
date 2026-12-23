class_name HotBody
extends Node
## Açıktaki düşmanın kızarması: gövde resimlerinin ("Body") üstüne aynı karenin biçiminde iki kat. Biri rengi kora çevirir, öteki ışıtır.
## Düşmanın koduna ve malzemesine dokunmaz.
## Göz ışığı ve hasar parlaması görünür kalır. Açıkla aynı karede başlar ve biter; son anlarında soğur.

const SHADERS: Array[Shader] = [preload("res://assets/effects/hot_iron.gdshader"), preload("res://assets/effects/hot_iron_light.gdshader")]

var enemy: Enemy
var rules: AnvilRules
var heat: float = 0.0
var _coats: Array[Coat] = []
var _materials: Array[ShaderMaterial] = []


## Bir gövde resminin üstündeki kat
class Coat:
	extends Node2D

	func _draw() -> void:
		var body := get_parent() as Sprite2D
		var size := body.texture.get_size() / Vector2(body.hframes, body.vframes)
		draw_texture_rect_region(body.texture, Rect2(body.offset - (size / 2.0 if body.centered else Vector2.ZERO), size), Rect2(Vector2(body.frame_coords) * size, size))


static func wrap(target: Enemy, look: AnvilRules) -> HotBody:
	var hot := HotBody.new()
	hot.enemy = target
	hot.rules = look
	target.add_child(hot)
	return hot


func _ready() -> void:
	process_priority = 1                     # düşmanın görünüşü o karenin resmini seçtikten sonra
	for i in SHADERS.size():
		_materials.append(ShaderMaterial.new())
		_materials[i].shader = SHADERS[i]
		_materials[i].set_shader_parameter(&"color", [rules.iron_color, rules.glow_color][i])
	for node: Node in enemy.find_children("Body", "Sprite2D", true, false):
		for i in _materials.size():
			var coat := Coat.new()
			coat.material = _materials[i]
			node.add_child(coat)
			node.move_child(coat, i)         # göz ışığının altında
			_coats.append(coat)
	_refresh()


func _process(_delta: float) -> void:
	_refresh()


func _refresh() -> void:
	heat = lerpf(rules.cool_floor, 1.0, smoothstep(0.0, rules.cool_time, enemy.open_left())) if enemy.is_open() else 0.0
	var flash := 0.0                         # hasarın beyaz parlaması kora boyanmasın
	for coat: Coat in _coats:
		coat.visible = heat > 0.0
		if coat.is_visible_in_tree():
			coat.queue_redraw()
			flash = ((coat.get_parent() as Sprite2D).material as ShaderMaterial).get_shader_parameter(&"overlay_amount")
	for material: ShaderMaterial in _materials:
		material.set_shader_parameter(&"amount", heat * (1.0 - flash))


func put_out() -> void:
	for coat: Coat in _coats:
		coat.queue_free()
	queue_free()
