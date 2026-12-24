class_name SceneryProp
extends Sprite2D
## PropLook'u çizer: ayağı düğümün yerinde durur; kareliyse kendi kendine oynar.

var _time: float = 0.0
var _frame_time: float = 0.0


func setup(look: PropLook, start_time: float) -> void:
	texture = look.texture
	hframes = look.frames
	centered = false
	offset = -look.foot
	scale = Vector2.ONE / look.pixels_per_unit
	material = look.material
	if material:
		add_to_group(Backdrop.SWAYING)
	_frame_time = look.frame_time
	_time = start_time
	set_process(look.frames > 1)
	if look.extra:
		var part := SceneryProp.new()
		part.setup(look.extra, start_time)
		part.scale = Vector2.ONE * look.pixels_per_unit / look.extra.pixels_per_unit    # ölçek ana parçadan gelir
		add_child(part)


func _process(delta: float) -> void:
	_time += delta
	frame = int(_time / _frame_time) % hframes
