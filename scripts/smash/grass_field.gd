class_name GrassField
extends Node2D
## Yürünen zemindeki ot: öbekleri hep aynı yerlere diker; yatmayı, doğrulmayı ve biçilmeyi sütun sütun hesaplar.
## Kimin geçtiğini bilmez (GrassWatch söyler). Biçilen, oda yeniden kurulana dek kısa kalır.

signal mown(place: Vector2, direction: float)            ## Bir sütun biçildi

const GROUP := &"grass"
const CELL := 4.0
const UNCUT := 99.0
const STILL := 0.012                         ## Bundan az yatan ve yavaşlayan ot durur
const SHADER := preload("res://assets/scenery/shaders/grass_field.gdshader")
const KIND := "grass"
const TALLEST := 11.5                        ## Yerden en çok bu kadar (birim)

@export var settings: GrassSettings

var strips: Array[Strip] = []
var clump_count: int = 0
var _image: Image
var _texture: ImageTexture
var _changed: bool = false


## Tek düz zemin parçasının otu
class Strip:
	var left: float
	var y: float
	var row: int
	var lean: PackedFloat32Array
	var speed: PackedFloat32Array
	var tall: PackedFloat32Array             ## Kalan boy; UNCUT: biçilmemiş
	var grown: PackedFloat32Array            ## Ot boyu; 0: burada ot yok
	var moving: Dictionary[int, bool] = {}

	func right() -> float:
		return left + lean.size() * CELL

	func cell_at(x: float) -> int:
		return floori((x - left) / CELL)


func _ready() -> void:
	add_to_group(GROUP)


## Yalnız toprağa dikilir: çatlak dere tabanında ve basamakta bitmez
func plant(look: RoomLook, ground: RoomGround, room_id: String) -> void:
	var share: float = settings.cover.get(room_id, 0.0)
	var kinds := look.props.filter(func(prop: PropLook) -> bool: return prop.kind == KIND)
	if share <= 0.0 or kinds.is_empty():
		return
	var dice := RandomNumberGenerator.new()
	dice.seed = room_id.hash()
	var has_planks := not look.ground.plank_steps.is_empty()      # tahtada ot bitmez
	var width := 1
	for one: RoomGround.Floor in ground.floors:
		if one.value == GroundPainter.SOLID and not (has_planks and ground.is_plank(Vector2(one.left, one.y))):
			_add_strip(one)
			width = maxi(width, strips[-1].lean.size())
	if strips.is_empty():
		return
	_image = Image.create_empty(width, strips.size(), false, Image.FORMAT_RGF)
	_image.fill(Color(0.0, UNCUT, 0.0))
	_texture = ImageTexture.create_from_image(_image)
	var owed := dice.randf_range(0.0, 20.0)
	for strip: Strip in strips:
		owed = _sow(strip, kinds, share, dice, owed)


func _add_strip(one: RoomGround.Floor) -> void:
	var strip := Strip.new()
	strip.left = one.left
	strip.y = one.y
	strip.row = strips.size()
	var count := roundi((one.right - one.left) / CELL)
	for list: PackedFloat32Array in [strip.lean, strip.speed, strip.tall, strip.grown]:
		list.resize(count)
	strip.tall.fill(UNCUT)
	strips.append(strip)


## Kümeler: içinde öbekler birbirine değer, aralarında boşluk kalır. owed: payından artan ya da eksilen ot (birim), sonraki
## parçaya geçer; dar basamakların kimi böylece çıplak kalır
func _sow(strip: Strip, kinds: Array, share: float, dice: RandomNumberGenerator, owed: float) -> float:
	var paint := ShaderMaterial.new()
	paint.shader = SHADER
	for entry: Array in [[&"field", _texture], [&"row", float(strip.row)], [&"left", strip.left], [&"floor_y", strip.y], [&"cell", CELL]]:
		paint.set_shader_parameter(entry[0], entry[1])
	var x := strip.left + dice.randf_range(4.0, 20.0)
	var planted := 0.0
	while x < strip.right() - 12.0:
		if planted > (x - strip.left) * share + owed:
			x += settings.least_gap
			continue
		for i in dice.randi_range(settings.clump_count.x, settings.clump_count.y):
			var look := kinds[dice.randi() % kinds.size()] as PropLook
			var wide := look.texture.get_width() / look.pixels_per_unit
			if x + wide > strip.right() - 1.0:
				break
			_put(look, Vector2(x, strip.y), paint, strip)
			x += wide * dice.randf_range(0.78, 0.98)
			planted += wide * 0.88
		x += settings.least_gap * dice.randf_range(1.0, 2.0)
	return owed + (strip.right() - strip.left) * share - planted


func _put(look: PropLook, left_foot: Vector2, paint: ShaderMaterial, strip: Strip) -> void:
	var clump := Sprite2D.new()
	clump.texture = look.texture
	clump.centered = false
	clump.scale = Vector2.ONE / look.pixels_per_unit
	var high := look.foot.y / look.pixels_per_unit
	clump.position = Vector2(left_foot.x, left_foot.y - minf(high, TALLEST))
	clump.material = paint
	add_child(clump)
	clump_count += 1
	for i in range(maxi(strip.cell_at(left_foot.x), 0), mini(strip.cell_at(left_foot.x + look.texture.get_width() / look.pixels_per_unit), strip.lean.size() - 1) + 1):
		strip.grown[i] = maxf(strip.grown[i], minf(high, TALLEST))


# ---------------- Tepki ----------------

## from ile to arasındaki ot o yöne yatar (lean 1: yere yatık, eksi: sola); y'deki zeminin otu
func press(strip: Strip, from: float, to: float, lean: float) -> void:
	for i in range(maxi(strip.cell_at(from), 0), mini(strip.cell_at(to), strip.lean.size() - 1) + 1):
		if strip.grown[i] > 0.0 and (absf(strip.lean[i]) < absf(lean) or signf(strip.lean[i]) != signf(lean)):
			strip.lean[i] = move_toward(strip.lean[i], lean, 0.34)
			strip.speed[i] = 0.0
			strip.moving[i] = true


## Biçer: üstü gider, dibi kalır. Kaç sütun biçtiğini döndürür
func mow(strip: Strip, from: float, to: float, direction: float) -> int:
	var count := 0
	for i in range(maxi(strip.cell_at(from), 0), mini(strip.cell_at(to), strip.lean.size() - 1) + 1):
		if strip.grown[i] <= settings.stubble.y or strip.tall[i] < UNCUT:
			continue
		strip.tall[i] = randf_range(settings.stubble.x, settings.stubble.y)
		strip.moving[i] = true
		count += 1
		mown.emit(Vector2(strip.left + (i + 0.5) * CELL, strip.y - strip.grown[i] * 0.6), direction)
	return count


## Yere inen sert vuruş (ağır vuruş, çakış, Çakılanlar): ortası biçilir, çevresi dışarı yatar. Biçilen sütun sayısını döndürür
func pound(place: Vector2) -> int:
	var count := 0
	for strip: Strip in strips:
		if absf(strip.y - place.y) > settings.step_height:
			continue
		for side: float in [-1.0, 1.0]:
			count += mow(strip, minf(place.x, place.x + side * settings.pound_mow), maxf(place.x, place.x + side * settings.pound_mow), side)
			var far := 0.0
			while far < settings.pound_reach:
				var i := strip.cell_at(place.x + side * far)
				if i >= 0 and i < strip.lean.size() and strip.grown[i] > 0.0:
					strip.lean[i] = side * (1.0 - far / settings.pound_reach * 0.8)
					strip.speed[i] = 0.0
					strip.moving[i] = true
				far += CELL
	return count


func is_mown(strip: Strip, x: float) -> bool:
	var i := strip.cell_at(x)
	return i >= 0 and i < strip.tall.size() and strip.tall[i] < UNCUT


func _process(delta: float) -> void:
	for strip: Strip in strips:
		if not strip.moving.is_empty():
			_settle(strip, delta)
	if _changed:
		_changed = false
		_texture.update(_image)


func _settle(strip: Strip, delta: float) -> void:
	var step := minf(delta, 0.03)
	for i: int in strip.moving.keys():
		var lean := strip.lean[i]
		var speed := strip.speed[i]
		speed += (-settings.beat * settings.beat * lean - 2.0 * settings.damping * settings.beat * speed) * step
		lean = clampf(lean + speed * step, -1.0, 1.0)
		if delta > 0.0 and absf(lean) < STILL and absf(speed) < STILL * settings.beat:
			lean = 0.0
			speed = 0.0
			strip.moving.erase(i)
		strip.lean[i] = lean
		strip.speed[i] = speed
		_image.set_pixel(i, strip.row, Color(lean, strip.tall[i], 0.0))
	_changed = true
