class_name FlameFan
extends Node2D
## Bir anda açılan alev: 3. vuruşta öne açılan yelpaze ya da isabette her yöne patlayan top. Yalnız görüntü; yakmaz.
## Figürlerin arkasındadır; önünde duranın hemen arkasında koyulur (FireWall gibi), hamle okunur. Oyunun saatiyle yürür.

const SHADER := preload("res://assets/effects/flame_fan.gdshader")
const BACK_Z := -3
const CELL := 3.0

var reach: float = 66.0
var life: float = 0.5
var span: Vector2 = Vector2(-0.25, 1.1)      ## Açı aralığı (radyan, yukarı artı)
var whole: bool = false                      ## Her yöne
var direction: float = 1.0
var floor_y: float = INF                     ## Dünyada zemin; altına çizilmez
var limit_x: float = INF                     ## Dünyada duvar; ötesine çizilmez
var age: float = 0.0
var _clock: float = 0.0
var _glow: FireGlow
var _material: ShaderMaterial = ShaderMaterial.new()


func _ready() -> void:
	scale.x = direction
	z_index = BACK_Z
	material = _material
	_material.shader = SHADER
	for value: Array in [[&"reach", reach], [&"span", span], [&"whole", float(whole)], [&"seed", WindEmbers.dice.randf() * 40.0]]:
		_material.set_shader_parameter(value[0], value[1])
	if floor_y < INF:
		_material.set_shader_parameter(&"ground", floor_y - global_position.y)
	if limit_x < INF:
		_material.set_shader_parameter(&"limit", absf(limit_x - global_position.x))
	if floor_y < INF and not whole:
		_glow = FireGlow.new()
		_glow.cell_size = CELL
		_glow.show_behind_parent = true
		add_child(_glow)
		_glow.position.y = floor_y - global_position.y
	_show()


func power() -> float:
	return minf(age / 0.05, 1.0) * (1.0 - smoothstep(0.45, 1.0, age / life))


## Işık kaynağı: sol, sağ, zemin, güç
func fire() -> Vector4:
	var from := global_position.x - (reach * 0.5 if whole else 0.0)
	var to := global_position.x + direction * reach * (0.5 if whole else 0.7)
	return Vector4(minf(from, to), maxf(from, to), minf(global_position.y + 12.0, floor_y), power() * 1.2)


func _process(delta: float) -> void:
	age += delta
	_clock += delta
	if age >= life:
		queue_free()
	_show()


func _show() -> void:
	_material.set_shader_parameter(&"age", minf(age / life, 1.0))
	_material.set_shader_parameter(&"clock", _clock)
	_material.set_shader_parameter(&"unit", PixelGrid.fit(self, FlameRow.FINE))
	if _glow:
		for i in FlameRow.CELLS:
			_glow.powers[i] = power() * clampf(1.4 - i * CELL / reach, 0.0, 1.0) if i * CELL < minf(reach, absf(limit_x - global_position.x)) else 0.0
	queue_redraw()


func _physics_process(_delta: float) -> void:
	var circle := CircleShape2D.new()
	circle.radius = reach
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, global_position)
	query.collision_mask = FireTrail.FIGURE_LAYERS
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var shades: PackedVector4Array = []
	for result: Dictionary in get_world_2d().direct_space_state.intersect_shape(query, FireWall.SHADES):
		shades.append(FireWall.shade_of(result["collider"] as Node2D, self, FireTrail.FIGURE_SHARE))
	shades.resize(FireWall.SHADES)
	_material.set_shader_parameter(&"shades", shades)


func _draw() -> void:
	draw_rect(Rect2(-reach, -reach, reach * 2.0, reach * 2.0).grow(reach * 0.7), Color.WHITE)
