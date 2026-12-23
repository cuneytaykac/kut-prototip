class_name FigureLight
extends Node
## Ateşe yakın çırağın ve düşmanların kenarına sıcak ışık vurur: figürün gövde resminin üstüne bir RimLight takar, figürün koduna dokunmaz.

const FIGURE_LAYERS := 4 | 8
const LIGHTS := 2                            ## Bir figüre en çok bu kadar ateş vurur

var settings: LivingFireSettings
var _known: Dictionary[int, Array] = {}      ## Figürün kimliği → gövde resimleri; her karede aranmaz
var _rims: Dictionary[int, RimLight] = {}    ## Gövde resminin kimliği → ışığı


func clear() -> void:
	for rim: Variant in _rims.values():
		if is_instance_valid(rim):
			(rim as Node).queue_free()
	_rims.clear()
	_known.clear()


## fires: sol, sağ, zemin, güç
func shine(fires: Array[Vector4], world: Node2D) -> void:
	for id: int in _rims.keys():
		if is_instance_valid(_rims[id]):
			_rims[id].lights = []
		else:
			_rims.erase(id)
	var lit: Dictionary[Node2D, Array] = {}
	for fire: Vector4 in fires:
		for figure: Node2D in _figures_near(fire, world):
			if not lit.has(figure):
				lit[figure] = []
			lit[figure].append(fire)
	for figure: Node2D in lit:
		var lights: Array = lit[figure]
		var at := figure.global_position
		lights.sort_custom(func(a: Vector4, b: Vector4) -> bool: return _brightness(a, at) > _brightness(b, at))
		if figure is Enemy and (figure as Enemy).dead:
			continue
		if not _known.has(figure.get_instance_id()):
			_known[figure.get_instance_id()] = _bodies(figure)
		for sprite: Sprite2D in _known[figure.get_instance_id()]:
			var id := sprite.get_instance_id()
			if not _rims.has(id):
				_rims[id] = RimLight.wrap(sprite, figure, settings)
			_rims[id].lights = lights.slice(0, LIGHTS)


func _brightness(fire: Vector4, at: Vector2) -> float:
	return fire.w * (1.0 - absf(clampf(at.x, fire.x, fire.y) - at.x) / (settings.light_reach * 2.0))


func _figures_near(fire: Vector4, world: Node2D) -> Array[Node2D]:
	var reach := settings.light_reach
	var shape := RectangleShape2D.new()
	shape.size = Vector2(fire.y - fire.x + reach * 2.0, reach * 2.0)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, Vector2((fire.x + fire.y) / 2.0, fire.z - reach / 2.0))
	query.collision_mask = FIGURE_LAYERS
	query.collide_with_areas = true
	query.collide_with_bodies = false
	var list: Array[Node2D] = []
	for result: Dictionary in world.get_world_2d().direct_space_state.intersect_shape(query):
		var figure := (result["collider"] as Node).get_parent() as Node2D
		if figure and not list.has(figure):
			list.append(figure)
	return list


## Figürün gövde resimleri: göz ışığı ve silah parıltısı ayrı resimdir, ışık almaz
func _bodies(figure: Node2D) -> Array[Sprite2D]:
	var list: Array[Sprite2D] = []
	if figure is Player and (figure as Player).visual:
		list.append((figure as Player).visual.get_node(^"Body") as Sprite2D)
	elif figure is Enemy:
		for node: Node in figure.find_children("*", "Sprite2D", true, false):
			if settings.body_spots.knows(node as Sprite2D):
				list.append(node as Sprite2D)
	return list
