class_name AxeGlint
extends Sprite2D
## Yediği vuruşun karşılığını kaldıran Körmös'ün balta ağzı bir an parlar: hangi balta, ne zaman kalktı seçilsin. Yalnız görüntü.
## Işığın kendi resmi yok: vuruş karesinden balta ağzının yerini kesip tek renkle çizer.

var _look: AxeGlintLook
var _swing: Sprite2D                         ## Vuruşun gövdesi
var _left: float = 0.0


func setup(swing: Sprite2D) -> void:
	_swing = swing
	texture = swing.texture
	centered = false
	region_enabled = true
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://assets/effects/axe_glint.gdshader")
	material = paint
	visible = false


func flare(look: AxeGlintLook) -> void:
	_look = look
	_left = look.time
	_follow()


func _process(delta: float) -> void:
	if _left > 0.0:
		_left -= delta
		_follow()


## Balta indiyse ya da hamle kesildiyse söner
func _follow() -> void:
	var frame := _swing.frame
	visible = _left > 0.0 and _swing.is_visible_in_tree() and frame < _look.blades.size()
	if not visible:
		return
	var cell := _swing.texture.get_size() / Vector2(_swing.hframes, _swing.vframes)
	var blade := _look.blades[frame].grow(_look.halo_width + 1.0).intersection(Rect2(Vector2.ZERO, cell))
	region_rect = Rect2(blade.position + cell * Vector2(_swing.frame_coords), blade.size)
	offset = _swing.offset + blade.position
	var paint := material as ShaderMaterial
	paint.set_shader_parameter(&"core", _look.core)
	paint.set_shader_parameter(&"halo", _look.halo)
	paint.set_shader_parameter(&"halo_width", _look.halo_width)
	paint.set_shader_parameter(&"strength", clampf(_left / (_look.time - _look.hold), 0.0, 1.0))
