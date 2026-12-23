extends DamgaEffect
## Gün boyu, dash yuvası: dash boyunca kındaki kılıçtan ateş dökülür, yerde yanan iz kalır.
## Dash'in hızına, süresine ve dokunulmazlığına dokunmaz; yalnız gidilen yolu izler.

@export var pose: SwordPose

var _trail: FireTrail
var _trails: Array[FireTrail] = []

@onready var _settings: FireSettings = damga.settings as FireSettings
@onready var _pour: AudioStreamPlayer = $Pour


func _ready() -> void:
	_pour.stream = _settings.pour_sound
	Events.room_entered.connect(func(_id: String, _title: String) -> void: clear())


func move_began(at: Vector2) -> void:
	_trail = FireTrail.new()
	_trail.settings = _settings
	_trail.position = at
	var world := player.get_parent()
	world.add_child(_trail)
	world.move_child(_trail, player.get_index())   # çırağın arkasında
	_trails = _trails.filter(func(trail: Variant) -> bool: return is_instance_valid(trail))
	_trails.append(_trail)
	_pour.play()


func move_ran(from: Vector2, to: Vector2) -> void:
	if not is_instance_valid(_trail):
		return
	var hip := pose.dash_tip.lerp(pose.dash_mouth, 0.35) * player.visual.pixel_scale
	hip.x *= player.facing
	_trail.stream(_inside_room(from, from + hip), _inside_room(to, to + hip))
	for i in _settings.drop_rate:
		var foot := from.lerp(to, (i + randf()) / _settings.drop_rate)
		var along := pose.dash_tip.lerp(pose.dash_mouth, randf() * 0.7) * player.visual.pixel_scale
		_trail.pour(_inside_room(foot, foot + Vector2(along.x * player.facing, along.y)), Vector2(player.facing * randf_range(20.0, 90.0), randf_range(-50.0, 40.0)))
		if i % 2 == 0:
			_trail.embers.emit(foot + Vector2(along.x * player.facing, along.y), Vector2(-player.facing * randf_range(5.0, 50.0), randf_range(-50.0, 5.0)), randf_range(0.25, 0.6))


func move_ended() -> void:
	if is_instance_valid(_trail):
		_trail.finish()


func clear() -> void:
	for trail: Variant in _trails:
		if is_instance_valid(trail):
			(trail as FireTrail).queue_free()
	_trails.clear()


## Kının ucu duvarın içindeyse damla çırağın yanından düşer
func _inside_room(foot: Vector2, at: Vector2) -> Vector2:
	var middle := Vector2(foot.x, at.y)
	var hit := player.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(middle, at, FireTrail.FLOOR_LAYER))
	return at if hit.is_empty() else middle
