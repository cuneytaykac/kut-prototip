class_name Timber
extends RefCounted
## Odanın tahta yerleri: kütük kaplı duvar (PropLook.is_log) ve tahta basamak. Tutunan el, iten ayak, kılıç ve ok
## buraya sorar: tahtadan kıymık kopar, tahta sesi çıkar; dudak ve oyuk olmaz. Çarpışmayı bilmez.

const EDGE := 1.5                            ## Resmin kenarı duvarın yüzünden bu kadar içeride kalabilir (birim)

var _logs: Array[Log] = []
var _plank: Texture2D
var _ground: RoomGround


class Log:
	var place: Rect2
	var texture: Texture2D


func setup(level: Dictionary, look: RoomLook, ground: RoomGround) -> void:
	_ground = ground
	if look.ground and not look.ground.plank_steps.is_empty():
		_plank = look.ground.plank_steps[0]
	for layer: Dictionary in level["layerInstances"]:
		if layer["__identifier"] != "Entities":
			continue
		for entity: Dictionary in layer["entityInstances"]:
			if entity["__identifier"] == "Scenery":
				_read(entity, look)


## O yerdeki tahtanın resmi; kayaysa null
func at(place: Vector2) -> Texture2D:
	for one: Log in _logs:
		if one.place.has_point(place):
			return one.texture
	return _plank if _ground.is_plank(place) else null


func _read(entity: Dictionary, look: RoomLook) -> void:
	var foot := Vector2(entity["px"][0], entity["px"][1])
	for field: Dictionary in entity["fieldInstances"]:
		if field["__identifier"] != "Picture":
			continue
		var prop := look.prop(String(field["__value"]), foot.x)
		if prop and prop.is_log:
			var one := Log.new()
			one.texture = prop.texture
			one.place = Rect2(foot - prop.foot / prop.pixels_per_unit, prop.texture.get_size() / prop.pixels_per_unit).grow_individual(EDGE, 0.0, EDGE, 0.0)
			_logs.append(one)
