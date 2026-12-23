class_name RimLight
extends Node2D
## Bir gövde resminin ateşe bakan kenarındaki sıcak ışık. Gövdenin çocuğudur, aynı kareyi kenar gölgelendiricisiyle yeniden çizer;
## gövdenin üstünde, göz ışığının altındadır.

const SHADER := preload("res://assets/effects/rim_light.gdshader")
const FOLLOW := 11.0                         ## Işık birden yanıp sönmez

var settings: LivingFireSettings
var figure: Node2D
var lights: Array = []                       ## En çok FigureLight.LIGHTS ateş: sol, sağ, zemin, güç
var _shown: PackedVector4Array = []
var _clock: float = WindEmbers.dice.randf() * 20.0
var _material: ShaderMaterial = ShaderMaterial.new()


static func wrap(body: Sprite2D, owner_figure: Node2D, rules: LivingFireSettings) -> RimLight:
	var rim := RimLight.new()
	rim.settings = rules
	rim.figure = owner_figure
	body.add_child(rim)
	body.move_child(rim, 0)
	return rim


func _ready() -> void:
	_shown.resize(FigureLight.LIGHTS)
	material = _material
	_material.shader = SHADER
	_material.set_shader_parameter(&"reach", settings.light_reach)


func _process(delta: float) -> void:
	_clock += delta
	if not (get_parent() as Sprite2D).is_visible_in_tree():
		return                               # düşmanın öteki duruşlarının resmi
	var bright := false
	for i in _shown.size():
		var wanted := lights[i] as Vector4 if i < lights.size() else Vector4(_shown[i].x, _shown[i].y, _shown[i].z, 0.0)
		var power := lerpf(_shown[i].w, wanted.w * settings.light_strength, 1.0 - exp(-FOLLOW * delta))
		_shown[i] = Vector4(wanted.x, wanted.y, wanted.z, power)
		bright = bright or power > 0.03
	if figure is Enemy and (figure as Enemy).dead:
		_shown.fill(Vector4.ZERO)            # dağılan gövdenin üstünde ışık kalmaz
		bright = false
	visible = bright
	if bright:
		_material.set_shader_parameter(&"lights", _shown)
		_material.set_shader_parameter(&"clock", _clock)
		queue_redraw()


func is_lit() -> bool:
	return visible


func _draw() -> void:
	var body := get_parent() as Sprite2D
	var sheet := body.texture.get_size()
	var size := sheet / Vector2(body.hframes, body.vframes)
	var from := Vector2(body.frame_coords) * size
	_material.set_shader_parameter(&"region", Vector4(from.x / sheet.x, from.y / sheet.y, (from.x + size.x) / sheet.x, (from.y + size.y) / sheet.y))
	var corner := body.offset - (size / 2.0 if body.centered else Vector2.ZERO)
	draw_texture_rect_region(body.texture, Rect2(corner, size), Rect2(from, size))
