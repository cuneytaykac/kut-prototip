class_name RockLip
extends Node2D
## Tutunan yumruğun kavradığı küçük taş dudağı: kayanın kendi resminden kesilir, parmakların ucunu örter. El bırakınca kopar,
## öteki kırık parçalar gibi düşer; yeri oyuk kalır (RockHollows).
## Yalnız görüntü. Kaya hangi resimle çizilirse dudak da onun rengindedir.

## Resim pikseliyle (GroundLook.pixels_per_unit), yumruğun ortasına göre; x kayanın içine, y aşağı. İlk iki köşe parmakların yanında
const SHAPE: PackedVector2Array = [Vector2(4, 1), Vector2(6, -4), Vector2(11, -6), Vector2(19, -5), Vector2(26, -6), Vector2(33, -1),
	Vector2(31, 5), Vector2(23, 8), Vector2(17, 12), Vector2(10, 10), Vector2(5, 6)]
const STILL_CORNERS := 2                     ## Bunlar her tutunuşta aynı, ötekiler bir piksel oynar
const ENOUGH := 0.4                          ## Biçimin bu kadarı yerinde değilse taş kopmaz: yumruk kayanın kendisini tutar
const TORN := 2.0                            ## Taş koparken çevresinden bu kadarı da dökülür (piksel): oyuk taştan biraz büyüktür
const GROW_TIME := 0.05
const FIRST_SIZE := 0.55
const LIT := 0.2                             ## Öne çıkan taşın güneş payı: arkasındaki kayadan ayrılsın
const RIM: Array[float] = [0.95, 0.6]        ## Üstteki iki sıranınki
const FOOT: Array[float] = [0.9, 0.6, 0.3]   ## Alttaki sıraların gölge payı
const SHADOW := Vector2(0.5, 1.25)           ## Kayaya düşen gölgesi bu kadar aşağıda (birim)
const SHADOW_SHARE := 0.6

var place: Vector2                           ## Yumruğun duvardaki yeri
var torn: Array[Vector2i] = []               ## Koparken kayadan eksilecek pikseller, dünyada
var sun: Color                               ## Kayanın en açık ve en koyu rengi; çatlak da bunlarla çizilir
var shade: Color
var _pieces: SmashPieces
var _rock: Image
var _unit: float                             ## Bir resim pikseli kaç birim
var _side: float
var _corner: Vector2                         ## Resmin sol üstü, dünyada
var _texture: ImageTexture
var _age: float = 0.0
var _dice := RandomNumberGenerator.new()     ## Kendi zarı: oyunun rastgeleliğini kaydırmaz


func setup(look: GroundLook, pieces: SmashPieces) -> void:
	_pieces = pieces
	_unit = 1.0 / look.pixels_per_unit
	_rock = look.body.get_image()
	if _rock.is_compressed():
		_rock.decompress()
	var colors := Array(Crumbs.colors_of(look.body) + Crumbs.colors_of(look.left if look.left else look.body))
	colors.sort_custom(func(a: Color, b: Color) -> bool: return a.get_luminance() < b.get_luminance())
	sun = colors[-1]
	shade = (colors[0] as Color).darkened(0.65)


func _ready() -> void:
	top_level = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func is_out() -> bool:
	return _texture != null


## fist: yumruğun çizildiği yer. side: kaya hangi yanda (1 sağ, -1 sol). hollows: kayanın eksilen yerleri
func grow(fist: Vector2, side: float, hollows: RockHollows) -> void:
	place = fist
	_side = side
	_age = 0.0
	var shape := SHAPE.duplicate()
	for i in range(STILL_CORNERS, shape.size()):
		shape[i] += Vector2(_dice.randi_range(-1, 1), _dice.randi_range(-1, 1))
	var whole := _pixels(shape)
	var there := _found(whole, hollows)
	torn = _found(_pixels(Geometry2D.offset_polygon(shape, TORN)[0]), hollows)
	if there.size() >= whole.size() * ENOUGH and hollows.can_spare(torn, fist.x, side):
		_carve(there)
	queue_redraw()


## Kopar ve verilen hızla düşer
func break_off(velocity: Vector2) -> SmashPieces.Piece:
	var size := _texture.get_size()
	var whole: PackedVector2Array = [Vector2.ZERO, Vector2(size.x, 0.0), size, Vector2(0.0, size.y)]
	var piece := _pieces.throw(ShardCutter.dress([whole], _texture, Rect2())[0], _corner + size * _unit / 2.0, velocity, Vector2.ONE * _unit)
	_texture = null
	queue_redraw()
	return piece


func _process(delta: float) -> void:
	if _texture and _age < GROW_TIME:
		_age += delta
		queue_redraw()


func _draw() -> void:
	if _texture == null:
		return
	var grown := lerpf(FIRST_SIZE, 1.0, minf(_age / GROW_TIME, 1.0))
	var box := Rect2(_corner - place, _texture.get_size() * _unit)
	draw_set_transform(place, 0.0, Vector2.ONE * grown)
	draw_texture_rect(_texture, Rect2(box.position + SHADOW * Vector2(_side, 1.0), box.size), false, Color(0.0, 0.0, 0.0, SHADOW_SHARE))
	draw_texture_rect(_texture, box, false)


## Biçimin içindeki pikseller, yumruğa göre
func _pixels(shape: PackedVector2Array) -> Array[Vector2i]:
	var box := Rect2i(Vector2i(shape[0]), Vector2i.ZERO)
	for corner: Vector2 in shape:
		box = box.expand(Vector2i(corner))
	var found: Array[Vector2i] = []
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), shape):
				found.append(Vector2i(x, y))
	return found


## Yumruğa göre verilen piksellerin dünyadaki yeri; taş olmayanlar atılır
func _found(spots: Array[Vector2i], hollows: RockHollows) -> Array[Vector2i]:
	var fist := Vector2i((place / _unit).round())
	var found: Array[Vector2i] = []
	for spot: Vector2i in spots:
		var pixel := fist + Vector2i(spot.x if _side > 0.0 else -1 - spot.x, spot.y)
		if hollows.has_stone(pixel):
			found.append(pixel)
	return found


## Biçimi kayanın o yerindeki desenle doldurur: üstü güneş görür, altı gölgede
func _carve(stone: Array[Vector2i]) -> void:
	var box := Rect2i(stone[0], Vector2i.ONE)
	var known: Dictionary[Vector2i, bool] = {}
	for pixel: Vector2i in stone:
		box = box.expand(pixel).expand(pixel + Vector2i.ONE)
		known[pixel] = true
	var image := Image.create_empty(box.size.x, box.size.y, false, Image.FORMAT_RGBA8)
	for pixel: Vector2i in stone:
		var color := _rock.get_pixel(posmod(pixel.x, _rock.get_width()), posmod(pixel.y, _rock.get_height()))
		color = color.lerp(sun, LIT).lerp(shade, _edge(known, pixel, Vector2i.DOWN, FOOT)).lerp(sun, _edge(known, pixel, Vector2i.UP, RIM))
		image.set_pixelv(pixel - box.position, Color(color, 1.0))
	_corner = Vector2(box.position) * _unit
	_texture = ImageTexture.create_from_image(image)


## O yandaki kenara kaçıncı sıradaysa payı; içerideyse 0
func _edge(known: Dictionary[Vector2i, bool], pixel: Vector2i, towards: Vector2i, shares: Array[float]) -> float:
	for i in shares.size():
		if not known.has(pixel + towards * (i + 1)):
			return shares[i]
	return 0.0
