class_name SwordFire
extends DamgaEffect
## Gün boyunun kılıç yuvalarındaki ortak yanı: namlu yanar, savuruşun hilali alevdir, yanan yerler ortak sahneye bildirilir.

var _stage: FireStage
var _flames: Array[Node2D] = []              ## Dünyada bıraktıkları: hilal, yelpaze, duvar

@onready var _rules: SwordFireSettings = damga.settings as SwordFireSettings


func _ready() -> void:
	_stage = FireStage.join(self, _rules)
	_stage.burn_blade(self, _rules)
	Events.room_entered.connect(func(_id: String, _title: String) -> void: clear())


func clear() -> void:
	for node: Variant in _flames:
		if is_instance_valid(node):
			(node as Node).queue_free()
	_flames.clear()


func removed() -> void:
	_stage.leave(self)


func _physics_process(_delta: float) -> void:
	_flames = _flames.filter(func(old: Variant) -> bool: return is_instance_valid(old))
	var fires: Array[Vector4] = []
	var hot: Array[Vector4] = []
	for node: Node2D in _flames:
		if node is WindEmbers and (node as WindEmbers).count() == 0:
			node.queue_free()
		elif node is LivingTrail:
			fires.append_array((node as LivingTrail).fires())
			hot.append_array((node as LivingTrail).fires())
		elif node.has_method(&"fire"):
			fires.append(node.call(&"fire"))
	_stage.set_fires(self, fires, hot)


## Dünyaya, çırağın hemen arkasına
func _put(node: Node2D) -> void:
	var world := player.get_parent()
	world.add_child(node)
	world.move_child(node, player.get_index())
	_flames.append(node)


func _crescent(grow: float) -> void:
	if player.visual == null:
		return
	var effects := player.get_node(^"Effects") as PlayerEffects
	var crescent := FlameCrescent.new()
	crescent.settings = _rules
	crescent.player = player
	crescent.arc = effects.trail.arcs[effects._arc_index()]
	crescent.grow = grow
	_put(crescent)


func _fan(at: Vector2, whole: bool, reach: float, life: float) -> FlameFan:
	var fan := FlameFan.new()
	fan.position = at
	fan.whole = whole
	fan.reach = reach
	fan.life = life
	fan.direction = player.combat.facing
	fan.floor_y = player.global_position.y
	var wall := player.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(at, at + Vector2(fan.direction * reach * 1.6, 0.0), FireTrail.FLOOR_LAYER))
	if not wall.is_empty() and not whole:
		fan.limit_x = (wall["position"] as Vector2).x
	_put(fan)
	return fan


func _spray(at: Vector2, way: Vector2, count: int, speed: float) -> void:
	var embers := WindEmbers.new()
	embers.floor_y = player.global_position.y
	_put(embers)
	for i in count:
		var turned := way.rotated(WindEmbers.dice.randf_range(-0.75, 0.75)) if way != Vector2.ZERO else Vector2.from_angle(WindEmbers.dice.randf() * TAU)
		embers.emit(at + Vector2(WindEmbers.dice.randf_range(-4.0, 4.0), WindEmbers.dice.randf_range(-6.0, 6.0)), turned * speed * WindEmbers.dice.randf_range(0.35, 1.0), WindEmbers.dice.randf_range(0.45, 1.05), 0.0, 0.5 if i % 4 == 0 else 0.25)
