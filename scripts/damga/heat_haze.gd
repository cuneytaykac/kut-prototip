class_name HeatHaze
extends Node2D
## Alevin üstünde titreşen sıcak hava: arkadaki resmi tam ekran pikselleriyle kaydırır. Düşmanların arkasında çizilir; hamleleri bozulmaz.
## Dünyada tektir: ekranın kopyası bir kez alınır, iki iz birbirinin alevini silmez.

const SHADER := preload("res://assets/effects/heat_haze.gdshader")
const BEHIND := -3                           ## Zeminle aynı sıra: figürlerin arkası. Alevden sonra çizilsin diye ağaçta izlerden sonra durur
const SIDE := 8.0
const FROM := 10.0                           ## Zeminden bu kadar yukarıda başlar

var settings: LivingFireSettings
var zones: Array[Vector4] = []               ## Yanan yerler: sol, sağ, zemin, güç
var _clock: float = 0.0
var _material: ShaderMaterial = ShaderMaterial.new()


func _ready() -> void:
	top_level = true
	z_index = BEHIND
	material = _material
	_material.shader = SHADER
	_material.set_shader_parameter(&"shift", settings.haze_shift)


func _process(delta: float) -> void:
	_clock += delta
	_material.set_shader_parameter(&"clock", _clock)
	_material.set_shader_parameter(&"unit", PixelGrid.fit(self, FlameRow.FINE))
	visible = not zones.is_empty()
	queue_redraw()


func _draw() -> void:
	for zone: Vector4 in zones:
		draw_rect(Rect2(zone.x - SIDE, zone.z - settings.haze_height, zone.y - zone.x + SIDE * 2.0, settings.haze_height - FROM), Color(1.0, 1.0, 1.0, minf(zone.w, 1.0)))
