class_name LeapBody
extends Node2D
## Sıçrama nesnesinin gövdesi (resim ve bez). Oyuncuyu fırlatınca gerilir, boşalır, doğrulur, birkaç kırıntı döker: itişi o verir.
## Dibi yerinde kalır, üstü kayar; piksel sıraları bozulmasın diye dönmez, eğilir (skew).

const DRAWN := 0.35                          ## Eğilmenin ilk bu kadarında gerilmiş, sonra boşalmış kare
const HALF := 13.0                           ## Dibinin yarı eni (birim)
const TOP := 78.0                            ## Nesnenin tepesi (resmin pikseli)
const ROOT := 8.0                            ## Dibinden savrulan, arka kenarının bu kadarından çıkar

var _side: float = 0.0
var _left: float = 0.0                       ## Doğrulmasına kalan
var _settings: LeapSettings
var _look: LeapLook

@onready var crumbs: Crumbs = $"../Crumbs"
@onready var _picture: Sprite2D = $Picture
@onready var _cloth: Sprite2D = $Cloth


func dress(look: LeapLook) -> void:
	_look = look
	for part: Sprite2D in [_picture, _cloth]:
		part.scale = Vector2.ONE / look.pixels_per_unit
		part.offset = -look.foot
	(_cloth.material as ShaderMaterial).set_shader_parameter(&"knot", look.knot)
	_show(0)


## towards: oyuncunun fırladığı yön; taş öbür yana yatar
func kick(towards: float, settings: LeapSettings) -> void:
	_settings = settings
	_side = -towards
	_left = settings.lean_time
	_tilt()
	var colors := Crumbs.colors_of(_picture.texture)
	var foot := global_position
	crumbs.burst(settings.kick, Rect2(foot.x + _side * HALF - ROOT / 2.0, foot.y - 3.0, ROOT, 3.0), _side, colors)
	crumbs.burst(settings.shed, Rect2(foot.x - HALF, foot.y - tall() * 0.9, HALF * 2.0, tall() * 0.9), _side, colors)


func tall() -> float:
	return (_look.foot.y - TOP) / _look.pixels_per_unit


## Tepesinin yana kayması (birim)
func lean() -> float:
	return tan(skew) * tall()


func _process(delta: float) -> void:
	if _left <= 0.0:
		return
	_left = maxf(_left - delta, 0.0)
	_tilt()


func _tilt() -> void:
	skew = atan(_side * _settings.lean / tall()) * smoothstep(0.0, 1.0, _left / _settings.lean_time)
	_show(0 if _left <= 0.0 else (1 if 1.0 - _left / _settings.lean_time < DRAWN else 2))


func _show(frame: int) -> void:
	_picture.texture = _look.frames[frame]
	_cloth.texture = _look.cloths[frame]
