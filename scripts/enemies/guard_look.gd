class_name GuardLook
extends Node2D
## Savunan Körmös'ün görünüşü (deneme, GuardRules): boyu biraz büyük, omuz demiri kızgın; duruşta kendi pozu görünür (balta önde, ağzı yukarı).
## Pozda omuz demiri ayrı katmandır; öteki resimlerde gövdenin omuz çevresi boyanır. Sekmede küçük kıvılcım ve kısa duraksama;
## demir kırılınca parçalar omuzdan saçılır, kızgınlık söner. Yalnız görüntü.

var _kormos: Kormos
var _guard: KormosGuard
var _rules: GuardRules
var _material: ShaderMaterial
var _pose: Node2D
var _plate: ShaderMaterial                   ## Pozdaki omuz demiri
var _heat: float = 1.0                       ## 1 kızgın, 0 sönük
var _sparks := ParrySparks.new()
var _shards := IronShards.new()
var _braced: bool = false


func _init(kormos: Kormos) -> void:
	_kormos = kormos
	_guard = kormos.guard
	_rules = _guard.rules
	kormos.ready.connect(_dress)


func _dress() -> void:
	var visual := _kormos.visual
	visual.figure.scale *= _rules.size
	_material = visual.body_material()
	if _rules.iron_shader:
		_material.shader = _rules.iron_shader
		_material.set_shader_parameter(&"iron_spot", _rules.iron_spot)
		_material.set_shader_parameter(&"iron_radius", _rules.iron_radius)
		_material.set_shader_parameter(&"iron_color", _rules.iron_color)
		_material.set_shader_parameter(&"iron_dark", _rules.iron_dark)
	if _rules.pose:
		_pose = _rules.pose.instantiate() as Node2D
		for layer: Sprite2D in _pose.get_children():
			layer.material = _material
		_plate = ShaderMaterial.new()
		_plate.shader = _rules.plate_shader
		plate().material = _plate
		visual.figure.add_child(_pose)
		visual.guard_figure = _pose
	_paint()
	add_child(_sparks)
	add_child(_shards)
	_guard.bounced.connect(_on_bounced)
	_guard.iron_broke.connect(_on_iron_broke)


func _process(_delta: float) -> void:
	if _material == null or _kormos.dead:
		return
	var braces := _guard.in_stance() and _kormos.state <= Kormos.State.WALK
	if braces:
		_kormos.visual.brace()
	elif _braced and _kormos.state <= Kormos.State.WALK and is_posed():
		_kormos.visual.stand()                   # poz hâlâ görünüyorsa: irkilme ya da hamle resmi çıktıysa ona dokunmaz
	_braced = braces
	_paint()


## Savunma pozu görünüyor
func is_posed() -> bool:
	return _pose != null and _pose.visible


## Pozdaki omuz demiri katmanı
func plate() -> Sprite2D:
	return _pose.get_node(^"Iron") as Sprite2D


## Omuzun dünyadaki yeri
func shoulder() -> Vector2:
	if is_posed():
		return plate().to_global(_rules.plate_spot)
	return _kormos.visual.figure.to_global(_rules.iron_spot)


## Pozda demirin kendi katmanı yanar; gövdenin omuz boyası o sırada kapalıdır (pozda omuz başka yerde)
func _paint() -> void:
	_material.set_shader_parameter(&"iron_heat", 0.0 if is_posed() else _heat)
	if _plate:
		_plate.set_shader_parameter(&"heat", _heat * _rules.plate_heat)
		_plate.set_shader_parameter(&"overlay_amount", _material.get_shader_parameter(&"overlay_amount"))
		plate().visible = _guard.has_iron()


func _on_bounced(hit: HitData) -> void:
	var player := _kormos.target()
	var at := _kormos.global_position + Vector2(-hit.direction * 12.0, -24.0)
	if _rules.spark:
		_sparks.burst(at, -hit.direction, _rules.spark)
	if player and _rules.hitstop > 0.0:
		player.fx.hitstop(_rules.hitstop)


func _on_iron_broke(direction: float) -> void:
	_shards.burst(shoulder(), _rules.shard_radius, direction, _kormos.global_position.y)
	var tween := create_tween()
	tween.tween_method(func(amount: float) -> void: _heat = amount, 1.0, 0.0, _rules.cool_time)
