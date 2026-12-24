class_name LeapBody
extends Node2D
## Sıçrama nesnesinin gövdesi (resim ve bez). Oyuncuyu fırlatınca ters yana bükülür, boşalır, sallanarak durur; itişi o verir.
## Nasıl sallandığı ve ne döktüğü nesnesine göredir (LeapSway). Yalnız görüntü: tutma alanı ve bez düğümünün işi değişmez.

const HALF := 13.0                           ## Dibinin yarı eni (birim)
const TOP := 78.0                            ## Nesnenin tepesi (resmin pikseli)
const ROOT := 8.0                            ## Dibinden savrulan, arka kenarının bu kadarından çıkar
const MOST := 260                            ## Aynı anda en çok tane: dallarının külü dibinden savrulanı silmesin
const PERCH := 3                             ## Kül, dalın üstünde bu kadar pikselde bir durur
const MARGIN := 72                           ## Bükülürken dal kesilmesin diye resmin iki yanına eklenen boşluk (piksel)

static var _known: Dictionary[LeapLook, PackedVector2Array] = {}     ## Dalların üstü bir kez okunur

var _side: float = 0.0
var _clock: float = INF                      ## İtileli beri; INF: duruyor
var _bent_from: float = 0.0                  ## Yeniden itilince salındığı yerden sürer
var _lean: float = 0.0                       ## Tepesinin yana kayması (birim)
var _has_turned: bool = false                ## İlk geri dönüşün külü döküldü
var _look: LeapLook
var _perches: PackedVector2Array = []        ## Dalların üst kenarı, ayağa göre (birim)
var _sway: LeapSway

@onready var crumbs: Crumbs = $"../Crumbs"
@onready var _picture: Sprite2D = $Picture
@onready var _cloth: Sprite2D = $Cloth
@onready var _bend: ShaderMaterial = _picture.material


func dress(look: LeapLook) -> void:
	_look = look
	_sway = look.sway
	crumbs.most = MOST
	_perches = _perches_of(look) if _sway.burst or _sway.fall else PackedVector2Array()
	for part: Sprite2D in [_picture, _cloth]:
		part.scale = Vector2.ONE / look.pixels_per_unit
		part.offset = -look.foot
	_picture.region_enabled = true
	_picture.region_rect = Rect2(Vector2.ZERO, look.frames[0].get_size()).grow_individual(MARGIN, 0.0, MARGIN, 0.0)
	_picture.offset.x -= MARGIN
	_bend.set_shader_parameter(&"foot", look.foot.y)
	_bend.set_shader_parameter(&"top", TOP)
	_bend.set_shader_parameter(&"hum_from", _sway.hum_from)
	(_cloth.material as ShaderMaterial).set_shader_parameter(&"knot", look.knot)
	_pose(0, 0.0, 0.0)


## towards: oyuncunun fırladığı yön; nesne öbür yana bükülür
func kick(towards: float, settings: LeapSettings) -> void:
	_side = -towards
	_clock = 0.0
	_bent_from = _lean
	_has_turned = false
	_pose(1, _lean, 0.0)
	var colors := Crumbs.colors_of(_picture.texture)
	var foot := global_position
	crumbs.burst(settings.kick, Rect2(foot.x + _side * HALF - ROOT / 2.0, foot.y - 3.0, ROOT, 3.0), _side, colors)
	crumbs.burst(_sway.shed, Rect2(foot.x - HALF, foot.y - tall() * 0.9, HALF * 2.0, tall() * 0.9), _side, colors)
	_drop(_sway.burst, _side)


func tall() -> float:
	return (_look.foot.y - TOP) / _look.pixels_per_unit


## Tepesinin yana kayması (birim)
func lean() -> float:
	return _lean


func _process(delta: float) -> void:
	if _clock == INF:
		return
	_clock += delta
	if _clock >= _sway.time:
		_clock = INF
		_pose(0, 0.0, 0.0)
		return
	var since := _clock - _sway.loose_at()
	var frame := 1 if _clock < _sway.drawn_time else 2
	if since < 0.0:
		_pose(frame, lerpf(_bent_from, _side * _sway.push, smoothstep(0.0, 1.0, minf(_clock / _sway.bend_time, 1.0))), 0.0)
		return
	_pose(frame, _side * _sway.push * _sway.swing(since) - _side * _sway.quiver(since), _sway.string(since) if frame == 2 else 0.0)
	if not _has_turned and since >= _sway.period / 2.0:
		_has_turned = true
		_drop(_sway.fall)


## Dallarındaki kül
func _drop(ash: CrumbBurst, side: float = 0.0) -> void:
	if ash:
		var spots := PackedVector2Array()
		for perch: Vector2 in _perches:
			spots.append(global_position + perch + Vector2(_lean * pow(-perch.y / tall(), 2.0), 0.0))
		crumbs.burst(ash, Rect2(global_position, Vector2.ZERO), side, _sway.fall_colors, spots)


## Külün durduğu yerler: resimde üstü boş olan pikseller, ayağın yukarı yarısında
func _perches_of(look: LeapLook) -> PackedVector2Array:
	if _known.has(look):
		return _known[look]
	var image := look.frames[0].get_image()
	if image.is_compressed():
		image.decompress()
	var found := PackedVector2Array()
	for x in range(0, image.get_width(), PERCH):
		for y in range(1, int(look.foot.y - tall() * look.pixels_per_unit * _sway.ash_above)):
			if image.get_pixel(x, y).a > 0.5 and image.get_pixel(x, y - 1).a <= 0.5:
				found.append((Vector2(x, y) - look.foot) / look.pixels_per_unit)
	_known[look] = found
	return found


func _pose(frame: int, bent: float, hum: float) -> void:
	_lean = bent
	_picture.texture = _look.frames[frame]
	_cloth.texture = _look.cloths[frame]
	var pixels := _look.pixels_per_unit
	var row: float = _look.knot_rows[frame]
	var up := (_look.foot.y - row) / (_look.foot.y - TOP)
	_bend.set_shader_parameter(&"bend", bent * pixels)
	_bend.set_shader_parameter(&"hum", hum * pixels)
	_cloth.position.x = (roundf(bent * pixels * up * up) + roundf(hum * pixels * sin(up * PI))) / pixels
