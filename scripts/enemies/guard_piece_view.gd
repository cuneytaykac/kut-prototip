class_name GuardPieceView
extends Node
## Savunan Körmös'ün dağ parçası (omuzdaki ham demir): her klipte ve savunma pozunda ayrı katman, taş ve kor.
## Taş kendi koyu renginde; kor yalnız yarıkta parlar, ağır ağır solur, sekmede bir an tam yanar.
## Omuz demiri kırılınca ya da Körmös ölünce katmanlar gizlenir, parça ikiye ayrılıp düşer (GuardPieceHalves). Yalnız görüntü.
## GuardRules.piece_on kapalıyken (25 Aralık: görünüş reddedildi) katman eklemez, pozdaki parçayı gizler, çalışmaz: yalnız omuzun yerini söyler (kıymıklar oradan saçılır).

const STONE := &"Iron"
const GLOW := &"IronGlow"

var _kormos: Kormos
var _guard: KormosGuard
var _rules: GuardRules
var _pose: Node2D
var _clips: Dictionary[Node2D, GuardPieceClip] = {}
var _layers: Array[Sprite2D] = []
var _stones: Array[ShaderMaterial] = []
var _glow := ShaderMaterial.new()
var _time: float = 0.0
var _bump: float = 0.0                       ## Artıysa sekmeden beri kalan tam parlaklık (sn)
var _fell: bool = false                      ## Ölürken düştü


func _init(kormos: Kormos, pose: Node2D) -> void:
	_kormos = kormos
	_guard = kormos.guard
	_rules = _guard.rules
	_pose = pose
	_glow.shader = _rules.piece_shader
	_glow.set_shader_parameter(&"rim", 0.0)
	var figure := kormos.visual.figure
	for clip: GuardPieceClip in _rules.piece.clips:
		var stand := figure.get_node(clip.pose) as Node2D
		_clips[stand] = clip
		if not _rules.piece_on:
			continue
		var body := stand.get_node(^"Body") as Sprite2D
		var stone := _layer(STONE, clip.stone, clip, body)
		var glow := _layer(GLOW, clip.glow, clip, body)
		stone.material = _stone(stone, body, null)
		glow.material = _glow
		stand.add_child(stone)
		stand.add_child(glow)
		stand.move_child(stone, body.get_index() + 1)
		stand.move_child(glow, stone.get_index() + 1)
		_layers.append_array([stone, glow])
	if pose:
		var stone := pose.get_node(^"Iron") as Sprite2D
		var glow := pose.get_node(^"IronGlow") as Sprite2D
		stone.visible = false
		glow.visible = false
	if pose and _rules.piece_on:
		var stone := pose.get_node(^"Iron") as Sprite2D
		var glow := pose.get_node(^"IronGlow") as Sprite2D
		stone.material = _stone(stone, pose.get_node(^"Body") as Sprite2D, pose.get_node(^"Head") as Sprite2D)
		glow.material = _glow
		_layers.append_array([stone, glow])
	_paint()


func _ready() -> void:
	set_process(_rules.piece_on)             # kapalıyken hiç çalışmaz


func _layer(named: StringName, texture: Texture2D, clip: GuardPieceClip, body: Sprite2D) -> Sprite2D:
	var layer := Sprite2D.new()
	layer.name = named
	layer.texture = texture
	layer.centered = false
	layer.offset = clip.offset
	layer.hframes = clip.hframes
	layer.vframes = clip.vframes
	layer.frame = body.frame
	return layer


## Taşın boyası: güneş kenarı için altındaki gövdeye (pozda başa da) bakar
func _stone(layer: Sprite2D, body: Sprite2D, head: Sprite2D) -> ShaderMaterial:
	var frames := Vector2(layer.hframes, layer.vframes)
	var material := ShaderMaterial.new()
	material.shader = _rules.piece_shader
	material.set_shader_parameter(&"has_under", true)
	material.set_shader_parameter(&"under", body.texture)
	material.set_shader_parameter(&"has_over", head != null)
	if head:
		material.set_shader_parameter(&"over", head.texture)
	material.set_shader_parameter(&"frames", frames)
	material.set_shader_parameter(&"cell", layer.texture.get_size() / frames)
	material.set_shader_parameter(&"under_cell", body.texture.get_size() / frames)
	material.set_shader_parameter(&"under_shift", layer.offset - body.offset)
	_stones.append(material)
	return material


func _process(delta: float) -> void:
	if not _rules.piece_on:
		return
	_time += delta
	_bump = maxf(_bump - delta, 0.0)
	if _kormos.dead and not _fell and _guard.has_iron():
		drop(signf(_kormos.visual.scale.x))      # ölürken havada asılı kalmaz: geriye düşer
		_fell = true
	elif not _kormos.dead:
		_fell = false
	_paint()


## Parça yerinde: demir sağlam, Körmös ayakta
func is_worn() -> bool:
	return _rules.piece_on and _guard.has_iron() and not _kormos.dead


## Korun parlaklığı (0..1)
func glow() -> float:
	if _bump > 0.0:
		return 1.0
	return lerpf(_rules.glow_low, 1.0, 0.5 + 0.5 * sin(TAU * _time / _rules.glow_period))


## Sekme: kor bir an tam yanar
func flare() -> void:
	_bump = _rules.glow_bump


## Parçanın ortasının dünyadaki yeri
func shoulder() -> Vector2:
	if _pose and _pose.visible:
		return _pose.to_global(_rules.pose_spot)
	var stand := _shown()
	if stand:
		var points := _clips[stand].shoulders
		return stand.to_global(points[clampi((stand.get_node(^"Body") as Sprite2D).frame, 0, points.size() - 1)])
	return _kormos.visual.figure.to_global(_rules.pose_spot)


## Parça bu karede geriye yatık
func is_laid() -> bool:
	var stand := _shown()
	return stand != null and (stand.get_node(^"Body") as Sprite2D).frame in _clips[stand].laid


## Parça ikiye ayrılıp düşer; direction: gideceği yan
func drop(direction: float) -> GuardPieceHalves:
	var halves := GuardPieceHalves.new(_rules, shoulder(), _kormos.visual.figure.global_scale, is_laid(), direction, _kormos.global_position.y)
	_kormos.get_parent().add_child(halves)
	return halves


func _shown() -> Node2D:
	for stand: Node2D in _clips:
		if stand.visible:
			return stand
	return null


func _paint() -> void:
	var body := _kormos.visual.body_material()
	var worn := is_worn()
	for layer: Sprite2D in _layers:
		layer.visible = worn
	for material: ShaderMaterial in _stones:
		_flash(material, body)
	_flash(_glow, body)
	_glow.set_shader_parameter(&"strength", glow())


## Hasar parlaması gövdeninkiyle birlikte
func _flash(material: ShaderMaterial, body: ShaderMaterial) -> void:
	material.set_shader_parameter(&"overlay", body.get_shader_parameter(&"overlay"))
	material.set_shader_parameter(&"overlay_amount", body.get_shader_parameter(&"overlay_amount"))
