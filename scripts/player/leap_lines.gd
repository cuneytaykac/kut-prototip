class_name LeapLines
extends Node2D
## Taştan sıçrayışın hız çizgileri. SpeedLines düz çizer; burada çizgi, oyuncunun geçtiği eğri yolu izler: yukarı giderken yukarı,
## tepede yatay. İlk atılış boyunca uzar, sonra birer birer kopup söner. Karakterin arkasında çizilir.
## Görünüşü (renk, sayı, boy) dash çizgilerinden gelir. PlayerLeap ile birlikte kurulur: taşsız odada yoktur.

const MIDDLE := 18.0                         ## Yol, ayağın bu kadar üstünden: gövdenin ortası
const SPREAD := 10.0                         ## En dıştaki çizginin yola uzaklığı

var _style: SpeedLines
var _player: Player
var _path: PackedVector2Array = []           ## Gövdenin ortasının geçtiği yerler
var _gone: PackedFloat32Array = []           ## Her birine dek alınan yol
var _lines: Array[Line] = []
var _elapsed: float = 0.0


class Line:
	var across: float                        ## Yola dik uzaklığı
	var gap: float
	var length: float
	var thickness: int                       ## Piksel
	var release_at: float
	var released: bool = false
	var head: float = 0.0                    ## Ucunun yoldaki yeri
	var fade: float = 0.0


## Oyuncuya bir kez takılır; renkli kutu görünüşünde çizgi yoktur
static func follow(player: Player) -> void:
	var effects := player.get_node_or_null(^"Effects") as PlayerEffects
	if effects == null:
		return
	var lines := LeapLines.new()
	lines._player = player
	lines._style = effects.speed_lines
	player.add_child(lines)
	player.move_child(lines, effects.speed_lines.get_index())
	player.leap.kicked_off.connect(lines._start)
	Events.room_entered.connect(lines._on_room_entered)


func is_playing() -> bool:
	return not _lines.is_empty()


func clear() -> void:
	_lines.clear()
	queue_redraw()


func _on_room_entered(_room_id: String, _title: String) -> void:
	clear()


func _start() -> void:
	_lines.clear()
	_path = [_middle()]
	_gone = [0.0]
	_elapsed = 0.0
	var order := range(_style.count)
	order.shuffle()
	for i in _style.count:
		var share := float(order[i]) / (_style.count - 1)
		var line := Line.new()
		line.across = lerpf(-SPREAD, SPREAD, (i + randf_range(-0.25, 0.25)) / (_style.count - 1))
		line.gap = randf_range(_style.gap.x, _style.gap.y)
		line.length = lerpf(_style.length.x, _style.length.y, share)
		line.thickness = 2 if order[i] % 2 else 1
		line.release_at = _player.dash.dash_duration * lerpf(1.0, 0.5, share)
		_lines.append(line)


func _middle() -> Vector2:
	return _player.global_position - Vector2(0.0, MIDDLE)


func _process(delta: float) -> void:
	if _lines.is_empty():
		return
	_elapsed += delta
	var step := _middle().distance_to(_path[-1])
	if step > 0.0:
		_path.append(_middle())
		_gone.append(_gone[-1] + step)
	for line: Line in _lines:
		if line.released:
			line.fade += delta / _style.fade_time
			continue
		line.head = _gone[-1] - line.gap
		line.released = _elapsed >= line.release_at or _player.state != Player.State.LEAP
	_lines = _lines.filter(func(line: Line) -> bool: return line.fade < 1.0)
	queue_redraw()


func _draw() -> void:
	draw_set_transform(-global_position)
	var unit := PixelGrid.fit(self, _style.pixel_size)
	for line: Line in _lines:
		var reach := minf(line.head, line.length) * (1.0 - line.fade)
		if reach < unit:
			continue
		var bright := reach * SpeedLines.BRIGHT_SHARE if line.fade < 0.5 else 0.0
		_trace(line, line.head - reach, line.head - bright, _style.color.darkened(0.4), unit)
		_trace(line, line.head - bright, line.head, _style.color, unit)


## Yolun [from, to] arası, yandan `across` kadar kaymış
func _trace(line: Line, from: float, to: float, tone: Color, unit: float) -> void:
	if to - from < unit:
		return
	var points := PackedVector2Array([_beside(from, line.across)])
	for i in _gone.size():
		if _gone[i] > from and _gone[i] < to:
			points.append(_beside(_gone[i], line.across))
	points.append(_beside(to, line.across))
	draw_polyline(points, tone, line.thickness * unit)


func _beside(gone: float, across: float) -> Vector2:
	var i := clampi(_gone.bsearch(gone), 1, _gone.size() - 1)
	var way := _path[i] - _path[i - 1]
	return _path[i - 1] + way * inverse_lerp(_gone[i - 1], _gone[i], gone) + way.normalized().orthogonal() * across
