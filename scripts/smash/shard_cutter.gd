class_name ShardCutter
extends RefCounted
## Bir resmi düzensiz, tırtıklı parçalara böler. Parça resmin kendisidir: köşeler ve resimdeki yerleri; yeni resim üretmez.

const TOOTH := 7.0                           ## Kırık çizgisinin dişi (piksel)
const LEAST_AREA := 14.0                     ## Bundan küçük kırıntı atılır (piksel kare)
const TRIES := 6


class Cut:
	var texture: Texture2D
	var points: PackedVector2Array           ## Parçanın ortasına göre (piksel)
	var uvs: PackedVector2Array
	var indices: PackedInt32Array
	var middle: Vector2                      ## Resmin (region) sol üstüne göre
	var size: Vector2
	var area: float


## image: region'ın kendisi (saydam yeri boş sayılır). grain: çevresi bu katta küçültülmüş resimden okunur, ince çizimde hızlı
static func cut(texture: Texture2D, region: Rect2, image: Image, count: int, dice: RandomNumberGenerator, grain: int = 1) -> Array[Cut]:
	var whole := outline(image, grain)
	return dress(split(whole, count, dice), texture, region)


## Resmin dolu yerinin çevresi
static func outline(image: Image, grain: int = 1) -> Array[PackedVector2Array]:
	var small := image
	if grain > 1:
		small = image.duplicate() as Image
		small.resize(image.get_width() / grain, image.get_height() / grain, Image.INTERPOLATE_NEAREST)
	var mask := BitMap.new()
	mask.create_from_image_alpha(small, 0.5)
	var found: Array[PackedVector2Array] = []
	for polygon: PackedVector2Array in mask.opaque_to_polygons(Rect2i(Vector2i.ZERO, small.get_size()), 1.2):
		var full := Transform2D().scaled(Vector2.ONE * grain) * polygon
		if _area(full) >= LEAST_AREA:
			found.append(full)
	return found


## En büyüğü, count parça olana dek ortasından kırar
static func split(polygons: Array[PackedVector2Array], count: int, dice: RandomNumberGenerator) -> Array[PackedVector2Array]:
	var pieces := polygons.duplicate()
	var areas: Array[float] = []             # alan her turda yeniden hesaplanmasın: kırılma ânı bir karede biter
	for polygon: PackedVector2Array in pieces:
		areas.append(_area(polygon))
	var misses := 0
	while pieces.size() < count and misses < TRIES and not pieces.is_empty():
		var largest := areas.find(areas.max())
		var halves := _break(pieces[largest], dice)
		if halves.size() < 2:
			misses += 1
			continue
		pieces.remove_at(largest)
		areas.remove_at(largest)
		for half: PackedVector2Array in halves:
			pieces.append(half)
			areas.append(_area(half))
	return pieces


## Köşeli, düzensiz tek topak (piksel); radius en uzak köşesi
static func lump(middle: Vector2, radius: float, dice: RandomNumberGenerator) -> PackedVector2Array:
	var corners := dice.randi_range(5, 8)
	var squash := dice.randf_range(0.55, 1.0)
	var polygon := PackedVector2Array()
	for i in corners:
		var arm := Vector2.from_angle(TAU * (i + dice.randf_range(-0.3, 0.3)) / corners) * radius * dice.randf_range(0.55, 1.0)
		polygon.append(middle + arm * Vector2(1.0, squash))
	return polygon


## Damar boyunca (düşey) ince, iki ucu sivri kıymık (piksel)
static func sliver(middle: Vector2, length: float, width: float, dice: RandomNumberGenerator) -> PackedVector2Array:
	var half := Vector2(width, length) / 2.0
	return PackedVector2Array([middle + Vector2(dice.randf_range(-0.6, 0.6) * half.x, -half.y), middle + Vector2(half.x, -half.y * dice.randf_range(0.2, 0.7)),
			middle + Vector2(half.x * 0.8, half.y * dice.randf_range(0.2, 0.7)), middle + Vector2(dice.randf_range(-0.6, 0.6) * half.x, half.y), middle + Vector2(-half.x, half.y * dice.randf_range(-0.4, 0.4))])


## İki yığın: tırtıklı bir çizginin üstünde kalanlar, altında kalanlar. y: çizginin yeri (piksel)
static func shear(polygons: Array[PackedVector2Array], y: float, dice: RandomNumberGenerator) -> Array[Array]:
	var box := _box(polygons)
	var blade := _blade(Vector2(box.get_center().x, y), Vector2.RIGHT, box.size.x + 40.0, dice, 0.9)
	var above: Array[PackedVector2Array] = []
	var below: Array[PackedVector2Array] = []
	for polygon: PackedVector2Array in polygons:
		below.append_array(_kept(Geometry2D.intersect_polygons(polygon, blade)))
		above.append_array(_kept(Geometry2D.clip_polygons(polygon, blade)))
	return [above, below]


static func dress(polygons: Array[PackedVector2Array], texture: Texture2D, region: Rect2) -> Array[Cut]:
	var cuts: Array[Cut] = []
	for polygon: PackedVector2Array in polygons:
		var one := Cut.new()
		one.indices = Geometry2D.triangulate_polygon(polygon)
		if one.indices.is_empty():
			continue
		var box := _box([polygon])
		one.texture = texture
		one.middle = box.get_center()
		one.size = box.size
		one.area = _area(polygon)
		for point: Vector2 in polygon:
			one.points.append(point - one.middle)
			one.uvs.append((region.position + point) / texture.get_size())
		cuts.append(one)
	return cuts


## Uzun yanına aşağı yukarı dik kırılır
static func _break(polygon: PackedVector2Array, dice: RandomNumberGenerator) -> Array[PackedVector2Array]:
	var box := _box([polygon])
	var along := Vector2.DOWN if box.size.x > box.size.y else Vector2.RIGHT
	var place := box.position + box.size * Vector2(dice.randf_range(0.36, 0.64), dice.randf_range(0.36, 0.64))
	var blade := _blade(place, along.rotated(dice.randf_range(-0.7, 0.7)), box.size.length(), dice)
	var halves: Array[PackedVector2Array] = []
	halves.append_array(_kept(Geometry2D.intersect_polygons(polygon, blade)))
	halves.append_array(_kept(Geometry2D.clip_polygons(polygon, blade)))
	return halves


## Bir kenarı tırtıklı, ötesi geniş bir yarım düzlem
static func _blade(place: Vector2, along: Vector2, reach: float, dice: RandomNumberGenerator, bite: float = 0.42) -> PackedVector2Array:
	var side := along.orthogonal() * -1.0
	var blade := PackedVector2Array()
	var at := -reach
	while at < reach:                        # dişler eşit aralıklı değil: testere gibi durmasın
		blade.append(place + along * at + side * dice.randf_range(-bite, bite) * TOOTH)
		at += TOOTH * dice.randf_range(0.5, 2.1)
	blade.append(place + along * reach + side * reach * 3.0)
	blade.append(place - along * reach + side * reach * 3.0)
	return blade


static func _kept(polygons: Array[PackedVector2Array]) -> Array[PackedVector2Array]:
	return polygons.filter(func(polygon: PackedVector2Array) -> bool:
		return not Geometry2D.is_polygon_clockwise(polygon) and _area(polygon) >= LEAST_AREA)


static func _area(polygon: PackedVector2Array) -> float:
	var twice := 0.0
	for i in polygon.size():
		twice += polygon[i].cross(polygon[(i + 1) % polygon.size()])
	return absf(twice) / 2.0


static func _box(polygons: Array[PackedVector2Array]) -> Rect2:
	var box := Rect2(polygons[0][0], Vector2.ZERO)
	for polygon: PackedVector2Array in polygons:
		for point: Vector2 in polygon:
			box = box.expand(point)
	return box
