class_name Breakable
extends Node2D
## Kırılan eşya (teker, direk, çatlak taş): yolu kesmez, bir kez kırılır, dibi yerinde kalır.
## Kendisi vuruş aramaz: SmashWatch bulur, parçalarını oradan savurur.

const GROUP := &"breakable"

@export var picture: String = ""             ## RoomLook'taki resmin adı (LDtk alanı)
@export var look: RoomLook

var is_whole: bool = true
var sound: StringName                        ## Resmin kendi sesi
var piece_sound: StringName
var _prop: PropLook
var _sprite: SceneryProp
var _stump: Array[ShardCutter.Cut] = []

static var _outlines: Dictionary[String, Array] = {}     ## Resmin çevresi bir kez okunur


func _ready() -> void:
	add_to_group(GROUP)
	for prop: PropLook in look.props:
		if prop.resource_name == picture:
			_prop = prop
	_sprite = SceneryProp.new()
	_sprite.setup(_prop, global_position.x)
	add_child(_sprite)
	sound = _prop.sound
	piece_sound = _prop.piece_sound
	outline_of(_prop.texture)
	colors()


static func outline_of(texture: Texture2D) -> Array:
	if not _outlines.has(texture.resource_path):
		_outlines[texture.resource_path] = ShardCutter.outline(texture.get_image())
	return _outlines[texture.resource_path]


## Vurulan yer: resmin kendisi, dünyada
func box() -> Rect2:
	var size := _prop.texture.get_size() / _prop.pixels_per_unit
	return Rect2(global_position - _prop.foot / _prop.pixels_per_unit, Vector2(size.x, _prop.foot.y / _prop.pixels_per_unit))


## Parçalara böler, dibini yerinde bırakır. Dönen parçaların yeri: place_of
func fall_apart(count: int, stump: float) -> Array[ShardCutter.Cut]:
	is_whole = false
	var dice := RandomNumberGenerator.new()
	dice.randomize()
	var whole: Array[PackedVector2Array] = []
	whole.assign(outline_of(_prop.texture))
	var region := Rect2(Vector2.ZERO, _prop.texture.get_size())
	var parts := ShardCutter.shear(whole, _prop.foot.y - stump * _prop.pixels_per_unit, dice)
	_stump = ShardCutter.dress(parts[1], _prop.texture, region)
	_sprite.visible = false
	queue_redraw()
	return ShardCutter.dress(ShardCutter.split(parts[0], count, dice), _prop.texture, region)


## Direğin bezi, o anki karesiyle; yoksa boş
func cloth() -> Array[ShardCutter.Cut]:
	if _prop.extra == null:
		return []
	var rag := _sprite.get_child(0) as SceneryProp
	var size := Vector2(_prop.extra.texture.get_width() / float(_prop.extra.frames), _prop.extra.texture.get_height())
	var region := Rect2(Vector2(rag.frame * size.x, 0.0), size)
	var dice := RandomNumberGenerator.new()
	dice.randomize()
	return ShardCutter.cut(_prop.extra.texture, region, _prop.extra.texture.get_image().get_region(region), 3, dice)


## Kırıntısının renkleri
func colors() -> PackedColorArray:
	return Crumbs.colors_of(_prop.texture)


func place_of(piece: ShardCutter.Cut) -> Vector2:
	var foot := _prop.foot if piece.texture == _prop.texture else _prop.extra.foot
	return global_position + (piece.middle - foot) / _prop.pixels_per_unit


func piece_scale() -> Vector2:
	return Vector2.ONE / _prop.pixels_per_unit


func _draw() -> void:
	for piece: ShardCutter.Cut in _stump:
		draw_set_transform((piece.middle - _prop.foot) / _prop.pixels_per_unit, 0.0, piece_scale())
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), piece.indices, piece.points,
				PackedColorArray([Color.WHITE]), piece.uvs, PackedInt32Array(), PackedFloat32Array(), piece.texture.get_rid())
