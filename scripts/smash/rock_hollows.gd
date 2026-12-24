class_name RockHollows
extends Node
## Kopan taşların yerinde kalan oyuklar. Kaya orada gerçekten eksik çizilir: ağzından arkası görünür, içi kendi dokusunun
## gölgesidir, tabanına ışık vurur. Zemini boyayanın (GroundPainter) gölgelendiricisine iner; bu düğüm yoksa zemin eskisi gibidir.
## Yalnız görüntü: çarpışma değişmez. Yerler dünyadaki resim pikseliyle (GroundLook.pixels_per_unit) sayılır.

const MOST := 32                             ## Gölgelendiricideki dizinin boyu
const SHEET := Vector2i(64, 192)             ## Bir oyuğun levhası (piksel)
const OUTSIDE := 14                          ## Levhanın, kayanın yüzünden dışarıda kalan eni
const ABOVE := 84                            ## ve ilk yumruğun üstünde kalan boyu
const EDGE := 12                             ## Basılan kenarın bu kadar altından yukarısı kopmaz
const MOUTH := 10                            ## Ağzın en derin yeri: buraya dek arkası görünür
const DEEPER := 6                            ## Yüz orada zaten girintiliyse ondan bu kadar daha derin
const TOOTH := 4                             ## Üst üste iki boşluğun arasında bundan ince kalan taş da dökülür
const LOOSE := 12                            ## İki ağzın arasındaki, ucu boşta duran taş daha kalınken de
const LONGEST := 52                          ## Oyuk üst üste bundan uzun olmaz: yumruk ortasından bile sağlam bir kenara yetişir
const NAIL := 3                              ## Yumruğun tuttuğu taş: kayanın görünen yüzü ve bu kadar içerisi yerindedir
const ON_RIM := 2                            ## Yumruğun ortası, oyuğun alt kenarında taşın bu kadar içindedir: parmaklar kenara kancalanır
const UNDER_ROOF := 4                        ## üst kenarında bu kadar
const LIKES_RIM := 4                         ## Üst kenar bundan çok yakın değilse alt kenar tutulur
const DARKEST := 0.8                         ## Tavanın dibindeki gölge
const DARK := 0.5                            ## ve oyuğun açık yerindeki
const SHADOW := 9                            ## Gölgenin tavandan aşağı açıldığı boy
const FLOOR_LIGHT: Array[float] = [0.95, 0.6, 0.25]  ## Tabanın ilk sıralarına vuran ışık
const BROW: Array[float] = [0.55, 0.25]      ## Tavanın üstündeki iki sıranın gölgesi
const FLAT: PackedInt32Array = [0]           ## Yan yüzün resmi yoksa
enum Gone { NO, INSIDE, MOUTH }

var _ground: RoomGround
var _scale: float = 1.0
var _paint: ShaderMaterial
var _sheets := Texture2DArray.new()
var _hollows: Array[Hollow] = []
var _gone: Dictionary[Vector2i, Gone] = {}   ## Bütün oyukların pikselleri
var _owners: Dictionary[Vector2i, Hollow] = {}           ## ve sahibi: komşu oyuklar bir pikseli iki kez boyamasın
var _fresh: Rect2i                           ## Bu kopuşta eksilenlerin kapladığı yer
var _faces: Dictionary[float, PackedInt32Array] = {}     ## Yana göre: yüzün her satırda kayanın kaç piksel içinde başladığı


class Hollow:
	var crack: RockCrack
	var wall: int                            ## Kayanın çarpışma yüzü
	var sheet: Rect2i                        ## Levhanın dünyadaki yeri
	var pixels: Array[Vector2i] = []
	var image: Image

	## Yüzden içeri kaç piksel, ve tersi
	func inward(x: int) -> int:
		return x - wall if crack.side > 0.0 else wall - 1 - x

	func column(inward_by: int) -> int:
		return wall + inward_by if crack.side > 0.0 else wall - 1 - inward_by


func setup(painter: GroundPainter, look: GroundLook, ground: RoomGround, sun: Color) -> void:
	_ground = ground
	_scale = look.pixels_per_unit
	_faces = {1.0: _face_of(look.left, look.overhang, false), -1.0: _face_of(look.right, look.overhang, true)}
	var blank: Array[Image] = []
	for i in MOST:
		blank.append(Image.create_empty(SHEET.x, SHEET.y, false, Image.FORMAT_RGBA8))
	_sheets.create_from_images(blank)
	_paint = ShaderMaterial.new()
	_paint.shader = preload("res://assets/effects/rock_hollow.gdshader")
	_paint.set_shader_parameter(&"hollows", _sheets)
	_paint.set_shader_parameter(&"sun", sun)
	painter.material = _paint


func count() -> int:
	return _hollows.size()


func has_room() -> bool:
	return _hollows.size() < MOST


## Orada taş var mı: dolu hücre, daha önce kopmamış, basılan kenara yakın değil
func has_stone(pixel: Vector2i) -> bool:
	if _gone.has(pixel):
		return false
	var place := Vector2(pixel) / _scale
	return _ground.is_solid(place) and _ground.is_solid(place - Vector2(0.0, EDGE / _scale))


func is_gone(place: Vector2) -> bool:
	return _gone.has(Vector2i((place * _scale).floor()))


## Kayanın o yükseklikteki görünen yüzü, çarpışma yüzünden kaç birim içeride (dışarıdaysa eksi)
func face(y: float, side: float) -> float:
	return _skin(floori(y * _scale), side) / _scale


## Orada yumruğun tutacağı taş var mı
func holds(hand: Vector2, side: float) -> bool:
	return _is_whole(floori(hand.y * _scale), hand.x, side)


## Yumruğu bir oyuğa denk gelen elin, oyuğun en yakın sağlam kenarına uzanması gereken yol (birim, aşağı artı)
func way_to_stone(hand: Vector2, side: float) -> float:
	var row := floori(hand.y * _scale)
	if _is_whole(row, hand.x, side):
		return 0.0
	var down := _rows_to_stone(row, 1, ON_RIM, hand.x, side)
	var up := _rows_to_stone(row, -1, UNDER_ROOF, hand.x, side)
	return (down if down <= up + LIKES_RIM else -up) / _scale


## Bu taş da koparsa oyuk LONGEST'i aşmaz
func can_spare(stone: Array[Vector2i], face_x: float, side: float) -> bool:
	return _hole_past(stone[0].y, -1, face_x, side) + stone[-1].y - stone[0].y + 1 + _hole_past(stone[-1].y, 1, face_x, side) <= LONGEST


## Kopan taşın pikselleri; taş ile kayanın yüzünün arası da gider. crack: hangi kırığın yeri. Eksilen yeri verir (birim)
func dig(crack: RockCrack, stone: Array[Vector2i]) -> Rect2:
	var hollow := _hollow_of(crack)
	if stone.is_empty() or hollow == null:
		return Rect2()
	_fresh = Rect2i(stone[0], Vector2i.ONE)
	var first: Dictionary[int, int] = {}     # satır satır, taşın yüze en yakın yeri
	var middle := (stone[0].y + stone[-1].y + 1) / 2.0     # satır satır dizilidir
	var half := (stone[-1].y + 1 - stone[0].y) / 2.0
	for pixel: Vector2i in stone:
		first[pixel.y] = mini(first.get(pixel.y, SHEET.x), hollow.inward(pixel.x))
		_take(hollow, pixel, Gone.INSIDE)
	for y: int in first:
		if first[y] > MOUTH:
			continue
		var skin := _skin(y, crack.side)
		var bow := sqrt(maxf(1.0 - pow((y + 0.5 - middle) / half, 2.0), 0.0))
		var rough := posmod(hash(y >> 1), 3) - 1
		var mouth := skin + roundi((maxi(MOUTH - skin, DEEPER) + rough) * bow)
		for inward in range(mini(skin, first[y]), first[y] if mouth >= first[y] - TOOTH and mouth < first[y] else mouth):
			_take(hollow, Vector2i(hollow.column(inward), y), Gone.MOUTH if inward < mouth else Gone.INSIDE)
	_drop_teeth(hollow)
	_repaint(_fresh.grow_individual(0, BROW.size(), 0, SHADOW))
	return Rect2(Vector2(_fresh.position) / _scale, Vector2(_fresh.size) / _scale)


func fill(crack: RockCrack) -> void:
	for i in _hollows.size():
		var hollow := _hollows[i]
		if hollow.crack == crack:
			for pixel: Vector2i in hollow.pixels:
				_gone.erase(pixel)
				_owners.erase(pixel)
			_hollows[i] = _hollows[-1]       # sonuncusu boşalan katmana geçer
			_hollows.pop_back()
			_paint.set_shader_parameter(&"count", _hollows.size())
			if i < _hollows.size():
				_show(i)
			_repaint(hollow.sheet)
			return


## O sırada kayanın yüzü de hemen ardı da yerinde: sığ bir oyuk bile yoktur
func _is_whole(row: int, face_x: float, side: float) -> bool:
	var skin := maxi(_skin(row, side), 0)
	for inward: int in [skin, skin + NAIL]:
		var pixel := Vector2i(roundi(face_x * _scale) + (inward if side > 0.0 else -1 - inward), row)
		if _gone.has(pixel) or not _ground.is_solid(Vector2(pixel) / _scale):
			return false
	return true


## O yöndeki ilk sağlam kenardan into sıra içerisi, row'dan kaç sıra ötede; kenarı da içi de sağlam olmalı
func _rows_to_stone(row: int, step: int, into: int, face_x: float, side: float) -> int:
	for i in range(1, LONGEST * 2):
		if _is_whole(row + step * i, face_x, side) and _is_whole(row + step * (i + into), face_x, side):
			return i + into
	return LONGEST * 2


## row'dan öteye boşluk kaç sıra sürer; arada LOOSE'dan ince kalan taş da dökülür, boşluktan sayılır
func _hole_past(row: int, step: int, face_x: float, side: float) -> int:
	var far := 0
	for i in range(1, LONGEST + 1):
		if not _is_whole(row + step * i, face_x, side):
			far = i
		elif i - far > LOOSE:
			break
	return far


func _hollow_of(crack: RockCrack) -> Hollow:
	for hollow: Hollow in _hollows:
		if hollow.crack == crack:
			return hollow
	if not has_room():
		return null
	var hollow := Hollow.new()
	hollow.crack = crack
	hollow.wall = roundi(crack.spot.x * _scale)
	hollow.sheet = Rect2i(Vector2i(hollow.wall - (OUTSIDE if crack.side > 0.0 else SHEET.x - OUTSIDE), floori(crack.spot.y * _scale) - ABOVE), SHEET)
	hollow.image = Image.create_empty(SHEET.x, SHEET.y, false, Image.FORMAT_RGBA8)
	_hollows.append(hollow)
	return hollow


## Kayanın o satırdaki görünen yüzü, çarpışma yüzünden kaç piksel içeride
func _skin(y: int, side: float) -> int:
	var rows: PackedInt32Array = _faces.get(side, FLAT)
	return rows[posmod(y, rows.size())]


func _take(hollow: Hollow, pixel: Vector2i, what: Gone) -> void:
	var was: Gone = _gone.get(pixel, Gone.NO)
	if what <= was or not hollow.sheet.has_point(pixel):
		return
	if was == Gone.NO:
		_owners[pixel] = hollow
		hollow.pixels.append(pixel)
	_gone[pixel] = what
	_fresh = _fresh.expand(pixel).expand(pixel + Vector2i.ONE)


## Üst üste iki boşluğun arasında ince kalan taş. Ağızdaysa kayanın dışına bakan ucu da gider: havada asılı kalmasın
func _drop_teeth(hollow: Hollow) -> void:
	var region := _fresh.grow_individual(0, LOOSE + 1, 0, LOOSE + 1)
	for x in range(region.position.x, region.end.x):
		var above := region.position.y - SHEET.y
		var was := Gone.NO
		for y in range(region.position.y, region.end.y):
			var what: Gone = _gone.get(Vector2i(x, y), Gone.NO)
			if what == Gone.NO:
				continue
			var is_mouth := what == Gone.MOUTH and was == Gone.MOUTH
			if y - above - 1 <= (LOOSE if is_mouth else TOOTH):
				for row in range(above + 1, y):
					for inward in range(_skin(row, hollow.crack.side) if is_mouth else hollow.inward(x), hollow.inward(x) + 1):
						_take(hollow, Vector2i(hollow.column(inward), row), what)
			above = y
			was = what


## O yerdeki bütün oyukları yeniden boyar
func _repaint(region: Rect2i) -> void:
	for i in _hollows.size():
		var there := region.intersection(_hollows[i].sheet)
		if there.has_area():
			_shade(_hollows[i], there)
			_show(i)


## Sütun sütun, yukarıdan aşağı. Tavan gölgeli, taban ışıklı: öne çıkan taşın tersi. Her oyuk yalnız kendi piksellerini ve
## onların kenarını boyar
func _shade(hollow: Hollow, region: Rect2i) -> void:
	for x in range(region.position.x, region.end.x):
		var open := 0                        # üstte kaç sıradır boş
		var solid := FLOOR_LIGHT.size()      # üstte kaç sıradır dolu
		var last: Hollow = null              # üstteki boşluk kimin
		for y in range(region.position.y - SHADOW, region.end.y):
			var pixel := Vector2i(x, y)
			var whose: Hollow = _owners.get(pixel)
			if y >= region.position.y:
				var paint := Color.BLACK
				if whose == hollow:
					if _gone[pixel] == Gone.MOUTH:
						paint.b = 1.0
					else:
						paint.r = lerpf(DARKEST, DARK, minf(float(open) / SHADOW, 1.0))
				elif whose == null and solid < FLOOR_LIGHT.size():
					paint.g = FLOOR_LIGHT[solid] if last == hollow else 0.0
				elif whose == null:
					for i in BROW.size():
						if _owners.get(pixel + Vector2i(0, i + 1)) == hollow:
							paint.r = BROW[i]
							break
				hollow.image.set_pixelv(pixel - hollow.sheet.position, paint)
			if whose:
				open += 1
				solid = 0
				last = whose
			else:
				open = 0
				solid += 1


func _show(index: int) -> void:
	_sheets.update_layer(_hollows[index].image, index)
	var places: Array[Vector4] = []
	for i in MOST:
		var corner := Vector2(_hollows[i].sheet.position) / _scale if i < _hollows.size() else Vector2.ZERO
		places.append(Vector4(corner.x, corner.y, SHEET.x / _scale, SHEET.y / _scale))
	_paint.set_shader_parameter(&"places", places)
	_paint.set_shader_parameter(&"count", _hollows.size())


## Yan yüzün resminde her satırın ilk dolu pikseli, çarpışma yüzünden içeri doğru; resim yoksa düz
func _face_of(texture: Texture2D, overhang: float, is_right: bool) -> PackedInt32Array:
	if texture == null:
		return FLAT
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	var rows := PackedInt32Array()
	for y in image.get_height():
		var skin := 0
		while skin < image.get_width() and image.get_pixel(image.get_width() - 1 - skin if is_right else skin, y).a == 0.0:
			skin += 1
		rows.append(skin - roundi(overhang * _scale))
	return rows
