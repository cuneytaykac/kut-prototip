class_name GroundPainter
extends Node2D
## Zemini hücrelerden boyar: arka duvar, dolgu, yan yüzler, üst kenar, köşeler. Çarpışma kutularına karışmaz.
## Odanın iki yanındaki sınır sütunu duvar gibi çizilmez, komşusu gibi görünür: bozkırın ucunda duvar yok.

const SOLID := 1
const CRACKED := 2       ## Katı, üstü çatlak çamur
const BACK := 3          ## Katı değil: çukurun gerisindeki duvar
const PLATFORM := 4      ## Alttan geçilen basamak: yalnız üstüne basılır

const CORNERS: Array[Vector2] = [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)]
const WHITE: PackedColorArray = [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]

var _look: GroundLook
var _grid: int
var _width: int
var _height: int
var _cells: Array
var _floor_row: int = 0                     ## Asıl zemin: en alçak basılan satır. Üstü gün görür, altı koyulur
var _steps: Array[GroundSteps.Step] = []    ## Kendi resmiyle çizilen basamaklar
var _strokes: Array[Dictionary] = []        ## Çizim sırasıyla: resim, yer (birim), resimdeki parça (piksel), varsa dört köşenin rengi


static func is_solid(value: int) -> bool:
	return value == SOLID or value == CRACKED


func setup(look: GroundLook, layer: Dictionary, grid: int) -> void:
	_look = look
	_grid = grid
	_width = int(layer["__cWid"])
	_height = int(layer["__cHei"])
	_cells = layer["intGridCsv"]
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	for y in range(1, _height):
		if range(_width).any(func(x: int) -> bool: return _solid(x, y) and not _solid(x, y - 1)):
			_floor_row = y
	if not _look.rock_steps.is_empty() and not _look.plank_steps.is_empty():
		_steps = GroundSteps.find(_cell, _width, _height)
	_add_back()
	_add_fill(_look.body, _look.body_dark, func(_x: int, _y: int) -> bool: return true, _body_place)
	_add_fill(_look.left, _look.left_dark, func(x: int, y: int) -> bool: return not _earth(x - 1, y), _left_place)
	_add_fill(_look.right, _look.right_dark, func(x: int, y: int) -> bool: return not _earth(x + 1, y), _right_place)
	_add_bottoms()
	_add_steps()
	_add_tops()
	_add_heaps()
	if _look.depth_color.a > 0.0:
		_add_depth()


## Toprağa gömülü resim: dolgunun üstünde, derinlik karartmasının altında
func bury(picture: Node2D) -> void:
	add_child(picture)
	move_child(picture, 0)


# ---------------- Hücreler ----------------

func _cell(x: int, y: int) -> int:
	return int(_cells[clampi(y, 0, _height - 1) * _width + clampi(x, 1, _width - 2)])


## Dolu çizilen hücre: katılar ve basamaklar
func _solid(x: int, y: int) -> bool:
	return is_solid(_cell(x, y)) or _cell(x, y) == PLATFORM


## Dolu ve toprak: tahta basamağın yanındaki kaya, yanı boşmuş gibi kenar alır
func _earth(x: int, y: int) -> bool:
	return _solid(x, y) and not _is_plank(x, y)


func _step_at(x: int, y: int) -> GroundSteps.Step:
	for step: GroundSteps.Step in _steps:
		if step.holds(Vector2i(x, y)):
			return step
	return null


func _is_plank(x: int, y: int) -> bool:
	var step := _step_at(x, y)
	return step != null and step.is_plank


## Aynı değeri (0 değil) taşıyan hücreleri şeritlere toplar, birim olarak verir. Yana (across) ya da aşağı
func _runs(value_at: Callable, across: bool) -> Array[Rect2]:
	var runs: Array[Rect2] = []
	for line in (_height if across else _width):
		var start := 0
		var current := 0
		var count := _width if across else _height
		for i in count + 1:
			var value: int = 0 if i == count else value_at.call(i if across else line, line if across else i)
			if value == current:
				continue
			if current != 0:
				var cells := Rect2(start, line, i - start, 1) if across else Rect2(line, start, 1, i - start)
				runs.append(Rect2(cells.position * _grid, cells.size * _grid))
			start = i
			current = value
	return runs


# ---------------- Parçalar ----------------

## Resmi verilen yere serer; desen dünyadaki yere göre döner (anchor: resmin 0,0'ı sayılan yer).
## Odanın kenarına değen dışarı da taşar: sarsıntıda kamera kenarı bir an aşar, altından ova görünmesin
func _tile(texture: Texture2D, place: Rect2, anchor: Vector2) -> void:
	var left := Backdrop.SHAKE_ROOM if place.position.x <= 0.0 else 0.0
	var right := Backdrop.SHAKE_ROOM if place.end.x >= _width * _grid else 0.0
	var under := Backdrop.SHAKE_ROOM if place.end.y >= _height * _grid else 0.0
	place = place.grow_individual(left, 0.0, right, under)
	_strokes.append({"texture": texture, "place": place, "part": Rect2((anchor - Vector2(left, 0.0)) * _look.pixels_per_unit, place.size * _look.pixels_per_unit)})


func _put(texture: Texture2D, spot: Vector2) -> void:
	_strokes.append({"texture": texture, "place": Rect2(spot, _size(texture)), "part": Rect2(Vector2.ZERO, texture.get_size())})


func _size(texture: Texture2D) -> Vector2:
	return texture.get_size() / _look.pixels_per_unit


func _add_back() -> void:
	if _look.back == null:
		return
	for run: Rect2 in _runs(func(x: int, y: int) -> int: return int(_cell(x, y) == BACK), false):
		_tile(_look.back, run, run.position)
	for run: Rect2 in _runs(func(x: int, y: int) -> int: return int(_cell(x, y) == BACK and _cell(x, y - 1) == 0), true):
		if _look.back_lip:
			_tile(_look.back_lip, Rect2(run.position.x, run.position.y - _look.back_lip_rise, run.size.x, _size(_look.back_lip).y), Vector2(run.position.x, 0.0))


## Hücre hücre: önce güneş gören resim, üstüne derinliğe göre koyusu. place_at hücrenin yerini ve resimdeki başlangıcını verir
func _add_fill(lit: Texture2D, dark: Texture2D, wanted: Callable, place_at: Callable) -> void:
	for pass_texture: Texture2D in [lit, dark]:
		if pass_texture == null:
			continue
		for y in _height:
			for x in _width:
				if not _solid(x, y) or _step_at(x, y) or not wanted.call(x, y):
					continue
				var colors := _corner_colors(x, y, pass_texture == dark)
				if colors[0].a + colors[1].a + colors[2].a + colors[3].a > 0.0:
					var spot: Array = place_at.call(x, y)
					_tile(pass_texture, spot[0], spot[1])
					_strokes[-1]["colors"] = colors


func _body_place(x: int, y: int) -> Array:
	var place := _trim(Rect2(Vector2(x, y) * _grid, Vector2.ONE * _grid), x, y)
	place = place.grow_individual(0.0 if _earth(x - 1, y) else -_look.side_inset, 0.0, 0.0 if _earth(x + 1, y) else -_look.side_inset, 0.0)
	return [place, place.position]


func _left_place(x: int, y: int) -> Array:
	var place := _trim(Rect2(x * _grid - _look.overhang, y * _grid, _size(_look.left).x, _grid), x, y)
	return [place, Vector2(0.0, place.position.y)]


func _right_place(x: int, y: int) -> Array:
	var width := _size(_look.right).x
	var place := _trim(Rect2((x + 1) * _grid + _look.overhang - width, y * _grid, width, _grid), x, y)
	return [place, Vector2(0.0, place.position.y)]


## Üstü ya da altı açık hücrede dolgu kenara kadar gitmez; orayı üst ve alt kenar resmi örter
func _trim(place: Rect2, x: int, y: int) -> Rect2:
	return place.grow_individual(0.0, 0.0 if _solid(x, y - 1) else -_look.top_inset, 0.0, 0.0 if _solid(x, y + 1) else -_look.bottom_inset)


func _corner_colors(x: int, y: int, dark: bool) -> PackedColorArray:
	var colors := PackedColorArray()
	for corner: Vector2 in CORNERS:
		var line := y + int(corner.y)
		var light := _light(x + int(corner.x), line)
		var steps := _look.dark_by_row
		colors.append(Color(light, light, light, steps[clampi(line - _floor_row + steps.size() - 2, 0, steps.size() - 1)] if dark else 1.0))
	return colors


## Hücre köşesinin ışığı: asıl zeminin altında, çevresindeki dört hücrenin en sığına göre
func _light(x: int, line: int) -> float:
	if line <= _floor_row:
		return 1.0
	var shallow := _look.shade_by_depth.size() - 1
	for cell: Vector2i in [Vector2i(x - 1, line - 1), Vector2i(x, line - 1), Vector2i(x - 1, line), Vector2i(x, line)]:
		var depth := 0
		while cell.y - depth > 0 and _solid(cell.x, cell.y - depth - 1):
			depth += 1
		shallow = mini(shallow, depth if _solid(cell.x, cell.y) else 0)
	return _look.shade_by_depth[shallow]


func _add_bottoms() -> void:
	if _look.bottom:
		for run: Rect2 in _runs(func(x: int, y: int) -> int: return int(y < _height - 1 and _solid(x, y) and not _solid(x, y + 1) and _step_at(x, y) == null), true):
			_tile(_look.bottom, Rect2(run.position.x, run.end.y - _look.bottom_rise, run.size.x, _size(_look.bottom).y), Vector2(run.position.x, 0.0))


func _add_steps() -> void:
	for step: GroundSteps.Step in _steps:
		var pictures := _look.plank_steps if step.is_plank else _look.rock_steps
		var spot := _look.plank_step_spot if step.is_plank else _look.rock_step_spot
		_put(pictures[step.count - GroundSteps.LEAST], Vector2(step.cell * _grid) + spot)


func _add_depth() -> void:
	var depth := GroundDepth.new()
	depth.setup(_solid, Vector2i(_width, _height), _grid, _look)
	add_child(depth)


func _add_tops() -> void:
	var count := 0
	for run: Rect2 in _runs(func(x: int, y: int) -> int: return _cell(x, y) if y > 0 and _earth(x, y) and not _solid(x, y - 1) else 0, true):
		var cell := Vector2i(run.position / _grid)
		var last := cell.x + int(run.size.x / _grid) - 1
		var texture := _look.cracked_top if _cell(cell.x, cell.y) == CRACKED and _look.cracked_top else _look.top
		_tile(texture, Rect2(run.position.x, run.position.y - _look.rise, run.size.x, _size(texture).y), Vector2(run.position.x, 0.0))
		if not _look.left_lips.is_empty() and not _earth(cell.x - 1, cell.y):
			_put(_look.left_lips[count % _look.left_lips.size()], Vector2(run.position.x - _look.overhang, run.position.y - _look.rise))
		if not _look.right_lips.is_empty() and not _earth(last + 1, cell.y):
			var lip := _look.right_lips[count % _look.right_lips.size()]
			_put(lip, Vector2(run.end.x + _look.overhang - _size(lip).x, run.position.y - _look.rise))
		count += 1


func _add_heaps() -> void:
	for y in range(1, _height):
		for x in _width:
			if not _solid(x, y) or _solid(x, y - 1):
				continue
			var spot := Vector2(x, y) * _grid
			if _solid(x - 1, y - 1) and not _look.left_heaps.is_empty():
				_put(_look.left_heaps[x % _look.left_heaps.size()], spot + _look.heap_spot)
			if _solid(x + 1, y - 1) and not _look.right_heaps.is_empty():
				var heap := _look.right_heaps[x % _look.right_heaps.size()]
				_put(heap, spot + Vector2(_grid - _look.heap_spot.x - _size(heap).x, _look.heap_spot.y))


## Art arda aynı resmi kullananlar tek çizimde
func _draw() -> void:
	var first := 0
	for i in range(1, _strokes.size() + 1):
		if i == _strokes.size() or _strokes[i]["texture"] != _strokes[first]["texture"]:
			_draw_batch(first, i)
			first = i


func _draw_batch(first: int, end: int) -> void:
	var texture: Texture2D = _strokes[first]["texture"]
	var indices := PackedInt32Array()
	var points := PackedVector2Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	for i in range(first, end):
		var stroke := _strokes[i]
		var place: Rect2 = stroke["place"]
		var part: Rect2 = stroke["part"]
		for index: int in [0, 1, 2, 1, 3, 2]:
			indices.append(points.size() + index)
		for corner: Vector2 in CORNERS:
			points.append(place.position + place.size * corner)
			uvs.append((part.position + part.size * corner) / texture.get_size())
		colors.append_array(stroke.get("colors", WHITE))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, colors, uvs, PackedInt32Array(), PackedFloat32Array(), texture.get_rid())
