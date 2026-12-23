class_name GroundMark
extends Node2D
## Ateşin zeminde bıraktığı yanık: kurum ve soğuyan kor çatlaklar, üstünde ince duman. İzden uzun yaşar, hasar vermez.
## Kurum zemin çizgisinin altında kalır: yanan alevle karışmaz. Orijin izin ilk gözünün sol ucu ve zemin.

const SCORCH := preload("res://assets/effects/scorch.gdshader")
const SMOKE := preload("res://assets/effects/smoke.gdshader")
const DEPTH := 6.0
const CHAR_TIME := 0.25                      ## Zeminin kararması (sn)
const SMOKE_HEIGHT := 92.0
const SMOKE_RISE := 0.5                      ## Dumanın toplanması (sn)
const SMOKE_LATE := 0.9                      ## ve ateş sönünce dağılması

var settings: LivingFireSettings
var cell_size: float = 3.0
var heat: PackedFloat32Array = []            ## 1 yanıyor, sonra soğur
var _smoke: PackedFloat32Array = []
var _fed: PackedFloat32Array = []
var _clock: float = 0.0
var _lit: bool = false                       ## Bir kez ısındı
var _scorch: ShaderMaterial = ShaderMaterial.new()
var _wisps: ShaderMaterial = ShaderMaterial.new()
var _soot: Node2D = Node2D.new()


func _init() -> void:
	heat.resize(FlameRow.CELLS)
	_smoke.resize(FlameRow.CELLS)
	_fed.resize(FlameRow.CELLS)


func _ready() -> void:
	material = _wisps
	_scorch.shader = SCORCH
	_wisps.shader = SMOKE
	_soot.material = _scorch
	_soot.z_index = 1                        # ışımanın ve zeminin önünde, figürlerin arkasında
	_soot.draw.connect(func() -> void: _cover(_soot, heat, 0.0, DEPTH, 1))
	add_child(_soot)
	_clock = WindEmbers.dice.randf() * 60.0
	for paint: ShaderMaterial in [_scorch, _wisps]:
		paint.set_shader_parameter(&"cell_size", cell_size)
		paint.set_shader_parameter(&"seed", WindEmbers.dice.randf() * 40.0)
	_wisps.set_shader_parameter(&"height", SMOKE_HEIGHT)


## İz her karede yanan gözü haber verir
func feed(cell: int, power: float) -> void:
	_fed[cell] = power


func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return
	_clock += delta
	var left := false
	for i in FlameRow.CELLS:
		if _fed[i] <= 0.0 and heat[i] <= 0.0:
			continue
		heat[i] = move_toward(heat[i], 1.0, delta / CHAR_TIME) if _fed[i] > 0.0 else maxf(heat[i] - delta / settings.scorch_time, 0.0)
		_smoke[i] = move_toward(_smoke[i], minf(_fed[i], 1.0), delta / (SMOKE_RISE if _fed[i] > 0.0 else SMOKE_LATE))
		_fed[i] = 0.0
		left = left or heat[i] > 0.0
	_lit = _lit or left
	if _lit and not left:
		queue_free()


func _process(_delta: float) -> void:
	var unit := PixelGrid.fit(self, FlameRow.FINE)
	for paint: ShaderMaterial in [_scorch, _wisps]:
		paint.set_shader_parameter(&"clock", _clock)
		paint.set_shader_parameter(&"unit", unit)
	visible = _lit
	_scorch.set_shader_parameter(&"power", heat)
	_wisps.set_shader_parameter(&"power", _smoke)
	queue_redraw()
	_soot.queue_redraw()


func _draw() -> void:
	_cover(self, _smoke, -SMOKE_HEIGHT, 0.0, 8)


## Dolu gözleri örten dikdörtgen
func _cover(on: Node2D, cells: PackedFloat32Array, top: float, bottom: float, spread: int) -> void:
	var first := -1
	var last := -1
	for i in cells.size():
		if cells[i] > 0.0:
			first = i if first < 0 else first
			last = i
	if first >= 0:
		on.draw_rect(Rect2((first - spread) * cell_size, top, (last - first + 1 + spread * 2) * cell_size, bottom - top), Color.WHITE)
