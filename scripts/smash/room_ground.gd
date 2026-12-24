class_name RoomGround
extends RefCounted
## Odanın zemini, sayı olarak: parça nereye düşer, ot nerede biter. Fizik sormaz; perde ve eşya burada yoktur.

const SHAFT_WIDE := 5                        ## Baca en çok bu kadar hücre geniştir
const SHAFT_HIGH := 6                        ## Duvarları en az bu kadar hücre yüksektir
const SHAFT_MOUTH := 5                       ## Dipteki girişi en çok bu kadar hücre yüksektir

var floors: Array[Floor] = []                ## Basılan her düz parça
var _cells: Array
var _width: int
var _height: int
var _steps: Array[GroundSteps.Step] = []


class Floor:
	var left: float
	var right: float
	var y: float
	var value: int                           ## IntGrid değeri (GroundPainter)


static func read(level: Dictionary) -> RoomGround:
	var ground := RoomGround.new()
	for layer: Dictionary in level["layerInstances"]:
		if layer["__identifier"] == "Collision":
			ground._cells = layer["intGridCsv"]
			ground._width = int(layer["__cWid"])
			ground._height = int(layer["__cHei"])
	ground._find_floors()
	ground._steps = GroundSteps.find(ground._value, ground._width, ground._height)
	return ground


func width() -> float:
	return _width * LdtkLevelLoader.GRID


func is_solid(place: Vector2) -> bool:
	return GroundPainter.is_solid(_at(place))


## Orada kaya çizili mi: katı hücre ya da içinden geçilen basamak. Tahta hücresinin altı boştur
func is_drawn(place: Vector2) -> bool:
	if is_plank(place) and fposmod(place.y, LdtkLevelLoader.GRID) > GroundSteps.PLANK_DEEP:
		return false
	return is_solid(place) or _at(place) == GroundPainter.PLATFORM


## place'in altındaki ilk zeminin y'si; yoksa odanın çok altı
func below(place: Vector2) -> float:
	var nearest := 9999.0
	for one: Floor in floors:
		if place.x >= one.left and place.x < one.right and one.y >= place.y - 1.0:
			nearest = minf(nearest, one.y)
	return nearest


## O yer tahta basamak mı
func is_plank(place: Vector2) -> bool:
	var cell := Vector2i((place / LdtkLevelLoader.GRID).floor())
	return _steps.any(func(step: GroundSteps.Step) -> bool: return step.is_plank and step.holds(cell))


## place'teki duvarın bittiği yer (y); orada duvar yoksa INF
func wall_top(place: Vector2) -> float:
	if not is_solid(place):
		return INF
	var y := floori(place.y / LdtkLevelLoader.GRID)
	var x := floori(place.x / LdtkLevelLoader.GRID)
	while y > 0 and GroundPainter.is_solid(_value(x, y - 1)):
		y -= 1
	return y * float(LdtkLevelLoader.GRID)


## Ayağı foot'ta duran bir bacadaysa (iki yanı duvar, üstü açık) iki duvarın birlikte bittiği yer (y); değilse INF
func shaft_top(foot: Vector2) -> float:
	var x := floori(foot.x / LdtkLevelLoader.GRID)
	var low := floori((foot.y - 1.0) / LdtkLevelLoader.GRID)
	var mouth := 0
	while mouth < SHAFT_MOUTH and not _is_walled(x, low - mouth):      # girişi bir yandan açıktır
		if GroundPainter.is_solid(_value(x, low - mouth)):
			return INF
		mouth += 1
	var top := low - mouth
	if not _is_walled(x, top):
		return INF
	var bottom := top
	while _is_walled(x, top - 1):
		top -= 1
	while _is_walled(x, bottom + 1):
		bottom += 1
	return top * float(LdtkLevelLoader.GRID) if bottom - top + 1 >= SHAFT_HIGH else INF


## Boş hücrenin iki yanında da, baca genişliğinde duvar var mı
func _is_walled(x: int, y: int) -> bool:
	if y < 1 or y >= _height or GroundPainter.is_solid(_value(x, y)):
		return false
	var left := x
	var right := x
	while x - left < SHAFT_WIDE and not GroundPainter.is_solid(_value(left - 1, y)):
		left -= 1
	while right - x < SHAFT_WIDE and not GroundPainter.is_solid(_value(right + 1, y)):
		right += 1
	return right - left + 1 <= SHAFT_WIDE


func _at(place: Vector2) -> int:
	return _value(floori(place.x / LdtkLevelLoader.GRID), floori(place.y / LdtkLevelLoader.GRID))


func _value(x: int, y: int) -> int:
	return int(_cells[clampi(y, 0, _height - 1) * _width + clampi(x, 0, _width - 1)])


func _stands(x: int, y: int) -> bool:
	var value := _value(x, y)
	return (GroundPainter.is_solid(value) or value == GroundPainter.PLATFORM) and not GroundPainter.is_solid(_value(x, y - 1))


func _find_floors() -> void:
	for y in range(1, _height):
		var current: Floor = null
		for x in _width:
			if not _stands(x, y):
				current = null
				continue
			if current == null or current.value != _value(x, y):
				current = Floor.new()
				current.left = x * LdtkLevelLoader.GRID
				current.y = y * LdtkLevelLoader.GRID
				current.value = _value(x, y)
				floors.append(current)
			current.right = (x + 1) * LdtkLevelLoader.GRID
