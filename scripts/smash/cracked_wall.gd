class_name CrackedWall
extends StaticBody2D
## Çatlak kaya perdesi: zemin gibi katı, önünde durulur, tepesine asılınır, oku keser. Sıçrayış, çakış ve ağır vuruş kırar;
## barikat olanı (boar_breaks) domuz da kırar;
## kırılınca çarpışması aynı karede kalkar. Resmi odanın zemin dokusundan kurulur, çatlağı üstüne kazınır.

const GROUP := PlayerLeap.SMASHED_WALLS
const DARK := Color(0.05, 0.07, 0.11)
const LIGHT := Color(0.93, 0.84, 0.6)
const MARGIN := 3.0                          ## Resim gövdeden iki yana bu kadar taşar (birim)
const LIP := 1.0                             ## ve üstten

@export var look: RoomLook
@export var size: Vector2 = Vector2(16, 64)
@export var sound: StringName = &"kir_perde"
@export var piece_sound: StringName = &"parca_tas"
@export var boar_breaks: bool = false         ## Barikat: hızla çarpan domuz kırar ve çarpmış sayılır (LDtk: BoarBreaks)

var is_whole: bool = true
var _image: Image
var _texture: ImageTexture
var _unit: float                             ## Resmin bir birimi kaç piksel
var _outline: Array[PackedVector2Array]      ## Resmin çevresi, oda kurulurken okunur: kırılırken beklenmez


func _ready() -> void:
	add_to_group(GROUP)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	shape.position.y = -size.y / 2.0
	add_child(shape)
	_unit = look.ground.pixels_per_unit
	_paint()
	_outline = ShardCutter.outline(_image)


func box() -> Rect2:
	return Rect2(global_position - Vector2(size.x / 2.0, size.y), size)


func fall_apart(count: int) -> Array[ShardCutter.Cut]:
	is_whole = false
	collision_layer = 0
	visible = false
	var dice := RandomNumberGenerator.new()
	dice.randomize()
	return ShardCutter.dress(ShardCutter.split(_outline, count, dice), _texture, Rect2(Vector2.ZERO, _image.get_size()))


## Yüzünden kopan küçük parçalar
func chip(count: int, height: float) -> Array[ShardCutter.Cut]:
	var side := Vector2i(roundi(5.0 * _unit), roundi(5.0 * _unit))
	var corner := Vector2i(int((MARGIN + size.x / 2.0) * _unit) - side.x / 2, clampi(int((size.y + LIP - height) * _unit) - side.y / 2, 0, _image.get_height() - side.y))
	var region := Rect2i(corner, side)
	var dice := RandomNumberGenerator.new()
	dice.randomize()
	return ShardCutter.cut(_texture, region, _image.get_region(region), count, dice)


func place_of(piece: ShardCutter.Cut) -> Vector2:
	return global_position + Vector2(-size.x / 2.0 - MARGIN, -size.y - LIP) + piece.middle / _unit


func piece_scale() -> Vector2:
	return Vector2.ONE / _unit


func _draw() -> void:
	draw_texture_rect(_texture, Rect2(Vector2(-size.x / 2.0 - MARGIN, -size.y - LIP), Vector2(_image.get_size()) / _unit), false)


# ---------------- Resim ----------------

## GroundPainter'ın tek sütunluk zemini nasıl çizdiğine uyar: dolgu içeride biter, yan yüzler ve dudaklar kenarı örter
func _paint() -> void:
	var ground := look.ground
	var tall := roundi((size.y + LIP) * _unit)
	var wide := roundi((size.x + MARGIN * 2.0) * _unit)
	_image = Image.create_empty(wide, tall, false, Image.FORMAT_RGBA8)
	var top := roundi(LIP * _unit)
	var world_x := roundi(global_position.x * _unit)
	var inset := roundi((MARGIN + ground.side_inset) * _unit)
	var body := _picture(ground.body)
	for row in range(top + roundi(ground.top_inset * _unit), tall, body.get_height()):
		_lay(body, Rect2i(posmod(world_x, body.get_width() - wide), 0, wide - inset * 2, mini(body.get_height(), tall - row)), Vector2i(inset, row))
	var left := _picture(ground.left)
	var right := _picture(ground.right)
	for row in range(top + roundi(ground.top_inset * _unit), tall, left.get_height()):
		var high := mini(left.get_height(), tall - row)
		_lay(left, Rect2i(0, 0, left.get_width(), high), Vector2i(0, row))
		_lay(right, Rect2i(0, 0, right.get_width(), high), Vector2i(wide - right.get_width(), row))
	var cap := _picture(ground.top)
	_lay(cap, Rect2i(posmod(world_x, cap.get_width() - wide), 0, wide - roundi(MARGIN * 2.0 * _unit), cap.get_height()), Vector2i(roundi(MARGIN * _unit), top))
	var lips := [_picture(ground.left_lips[0]), _picture(ground.right_lips[0])]
	_lay(lips[0], Rect2i(Vector2i.ZERO, lips[0].get_size()), Vector2i(0, top))
	_lay(lips[1], Rect2i(Vector2i.ZERO, lips[1].get_size()), Vector2i(wide - lips[1].get_width(), top))
	_carve(wide, tall)
	_texture = ImageTexture.create_from_image(_image)


func _picture(texture: Texture2D) -> Image:
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	return image


func _lay(from: Image, part: Rect2i, at: Vector2i) -> void:
	_image.blend_rect(from, part, at)


## Boydan boya zikzak ana çatlak, iki yana dallar: "vur, kırılır" der. Yeri hep aynı
func _carve(wide: int, tall: int) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = int(global_position.x)
	var x := wide * 0.5
	var turn := 0
	var slope := 0.0
	for y in range(roundi(LIP * _unit) + 2, tall - 4):
		if turn <= 0:
			slope = dice.randf_range(0.5, 1.25) * (-1.0 if slope > 0.0 else 1.0)
			turn = dice.randi_range(9, 20)
			if dice.randf() < 0.85:
				_carve_branch(Vector2(x, y), -signf(slope), dice)
		turn -= 1
		x = clampf(x + slope, wide * 0.28, wide * 0.72)
		_scratch(roundi(x), y, 3)


func _carve_branch(from: Vector2, side: float, dice: RandomNumberGenerator) -> void:
	var place := from
	var slope := dice.randf_range(-0.7, 0.9)
	for i in dice.randi_range(12, 30):
		if i % 8 == 7:
			slope = dice.randf_range(-0.8, 1.0)
		place += Vector2(side, slope)
		_scratch(roundi(place.x), roundi(place.y), 2 if i < 12 else 1)


## Koyu yarık, sağ altında ışık alan ince kenar
func _scratch(x: int, y: int, thick: int) -> void:
	for i in thick + 1:
		var spot := Vector2i(x + i, y)
		if not Rect2i(Vector2i.ZERO, _image.get_size()).has_point(spot) or _image.get_pixelv(spot).a < 0.5:
			continue
		_image.set_pixelv(spot, DARK if i < thick else _image.get_pixelv(spot).lerp(LIGHT, 0.55))
