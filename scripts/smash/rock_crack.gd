class_name RockCrack
extends Node2D
## Kayada kalan bir kırık (FloorCrack, WallCrack). Hızla açılır, sonra oda boyunca durur. Aynı yere yeniden vurulunca bir kademe
## uzar ve kalınlaşır. Bütün kademelerin yolu baştan belirlenir: büyüyen kırık yer değiştirmez.

const OPEN_TIME := 0.07                      ## Uzama (sn)
const FIRST_SHARE := 0.5                     ## İlk karede bu kadarı açıktır: duraklamada altı boş görünmesin
const GRAIN := 0.25                          ## Pikseli (birim)
const LIGHT_SHARE := 0.55                    ## Işık vuran kenarın opaklığı

var stage: int = 1
var side: float = 0.0                        ## Kaya hangi yanda (1 sağ, -1 sol); 0: yerde
var spot: Vector2                            ## Vurulan yer
var area: Rect2                              ## Bütün kademeleriyle kaplayacağı yer
var dark: Color
var light: Color
var growth: PackedFloat32Array               ## Kademelerin boyu ve eni; ilkleri 1
var thickness: PackedFloat32Array
var is_rock: Callable                        ## (yer) -> bool; kırık yalnız oradan geçer
var _unit: float
var _lines: Array[Line] = []
var _age: float = 0.0
var _dice := RandomNumberGenerator.new()     ## Kendi zarı: oyunun rastgeleliğini kaydırmaz
var _points: PackedVector2Array
var _colors: PackedColorArray
var _indices: PackedInt32Array


class Line:
	var points := PackedVector2Array()       ## Piksel piksel, baştan uca
	var ends := PackedInt32Array()           ## Kademe kademe kaç noktası görünür
	var start: float = 0.0                   ## Açıldığı kademede sırası (0 baş, 1 uç)
	var width: Vector2                       ## Başındaki ve ucundaki eni (birim)
	var is_flat: bool                        ## Yana gider: eni aşağı doğru
	var swell: float = 0.0                   ## Baştan bu kadar noktada enine ulaşır: ucu küt durmaz

	func count(at_stage: int) -> int:
		return ends[at_stage - 1] if at_stage > 0 else 0


## Çizgileri kurar; sahnedeyken çağrılır
func open() -> void:
	_unit = PixelGrid.fit(self, GRAIN)
	_trace()
	area = Rect2(spot, Vector2.ZERO)
	for line: Line in _lines:
		for place: Vector2 in line.points:
			area = area.expand(place)


## Bir kademe büyür; sonuncudaysa false
func grow() -> bool:
	if stage >= growth.size():
		return false
	stage += 1
	_age = 0.0
	queue_redraw()
	return true


## Bu kademede görünen her nokta
func places() -> PackedVector2Array:
	var found := PackedVector2Array()
	for line: Line in _lines:
		found.append_array(line.points.slice(0, line.count(stage)))
	return found


## Kopan taşın götürdüğü yerler: kırık boşlukta asılı kalmaz
func lose(is_gone: Callable) -> void:
	for line: Line in _lines:
		var kept := PackedVector2Array()
		var ends := line.ends.duplicate()
		for i in line.points.size():
			if not is_gone.call(line.points[i]):
				kept.append(line.points[i])
				continue
			for at in ends.size():
				ends[at] -= int(line.ends[at] > i)
		line.points = kept
		line.ends = ends
	queue_redraw()


# ---------------- Yol ----------------

func _trace() -> void:
	pass


func _add_line(width: Vector2, is_flat: bool, start: float) -> Line:
	var line := Line.new()
	line.width = width
	line.is_flat = is_flat
	line.start = start
	_lines.append(line)
	return line


## Orada kaya yoksa çizgi biter
func _step(line: Line, place: Vector2) -> bool:
	var is_whole: bool = is_rock.call(place)
	if is_whole:
		line.points.append(place)
	return is_whole


## Uzamayan kol: step kademesinde açılır
func _close(line: Line, step: int) -> void:
	for other in growth.size():
		line.ends.append(line.points.size() if other >= step else 0)


## O yerin pikselinin ortası: adım adım sayılan yer iki pikselin arasında kalmasın
func _middle_of(place: Vector2) -> Vector2:
	return ((place / _unit).floor() + Vector2(0.5, 0.5)) * _unit


# ---------------- Çizim ----------------

func _process(delta: float) -> void:
	if _age >= OPEN_TIME:
		return
	_age += delta
	queue_redraw()


func _draw() -> void:
	_points.clear()
	_colors.clear()
	_indices.clear()
	var opened := minf(_age / OPEN_TIME, 1.0)
	if stage == 1:
		opened = lerpf(FIRST_SHARE, 1.0, opened)
	for line: Line in _lines:
		var before := line.count(stage - 1)
		var last := line.count(stage)
		var share := clampf((opened - line.start) / maxf(1.0 - line.start, 0.01), 0.0, 1.0)
		for i in before + roundi((last - before) * share):
			var wide := maxi(roundi(lerpf(line.width.x, line.width.y, float(i) / last) * minf((i + 1) / (line.swell + 1.0), 1.0) * thickness[stage - 1] / _unit), 1)
			var pixel := Vector2i((line.points[i] / _unit).floor())
			if side < 0.0:                   # eni hep kayanın içine doğru
				pixel.x -= wide - 1
			_add_box(pixel, Vector2i(1, wide) if line.is_flat else Vector2i(wide, 1), dark)
			_add_box(pixel + (Vector2i(0, wide) if line.is_flat else Vector2i(wide, 0)), Vector2i.ONE, Color(light, LIGHT_SHARE))
	if not _indices.is_empty():
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), _indices, _points, _colors)


## Köşeler tam sayıdan çarpılır: yan yana iki kutunun ortak kenarı aynı sayıdır, arada çizgi açılmaz
func _add_box(pixel: Vector2i, size: Vector2i, color: Color) -> void:
	var first := _points.size()
	var from := Vector2(pixel) * _unit
	var to := Vector2(pixel + size) * _unit
	_points.append_array([from, Vector2(to.x, from.y), to, Vector2(from.x, to.y)])
	_colors.append_array([color, color, color, color])
	_indices.append_array([first, first + 1, first + 2, first, first + 2, first + 3])
