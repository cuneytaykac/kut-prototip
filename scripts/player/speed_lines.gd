class_name SpeedLines
extends Node2D
## Hız çizgileri: karakterin ardında uzayan, birer birer kopup kısalarak sönen çizgiler (dash'te yatay, inişte dikey).
## Player'ın altında Visual'dan önce durur; böylece hep karakterin arkasında çizilir.
## Çizgiler dünyada yaşar: kopan çizgi olduğu yerde kalır, karakter uzaklaşır.

const BRIGHT_SHARE := 0.55     ## Çizginin öndeki ne kadarı açık ton; arkası koyu

@export var vertical: bool = false              ## Açık: aşağı inen hareket için dikey çizgiler
## Tek renk ayarı; arka uçtaki koyu ton bundan türer
@export var color: Color = Color(0.9, 0.88, 0.82, 1.0)
@export_range(4, 6) var count: int = 5
@export var top: float = 31.0                   ## En üstteki çizginin ayaktan yüksekliği (birim); dikeyde bir kenarın ayağın ortasından uzaklığı
@export var bottom: float = 5.0                 ## En alttakinin yüksekliği; dikeyde öbür kenar
@export var length: Vector2 = Vector2(16, 36)   ## En kısa ve en uzun çizgi (birim)
@export var gap: Vector2 = Vector2(5, 11)       ## Çizginin karakterin ortasından en az ve en çok uzaklığı
@export var start_back: float = 0.0             ## Çizgiler başlangıç noktasının ne kadar gerisine uzanabilir (birim)
@export var fade_time: float = 0.08             ## Kopan çizginin sönme süresi (sn)
@export var pixel_size: float = 0.5             ## İstenen piksel boyu (birim); PixelGrid ekrana oturtur

var _lines: Array[Line] = []
var _direction: float = 1.0
var _start_at: float = 0.0     ## Çizgiler buradan geriye taşmaz
var _elapsed: float = 0.0


class Line:
	var across: float            ## Hareket yönüne dik konumu (dünya): yatay çizgide y, dikeyde x
	var gap: float
	var length: float
	var thickness: int           ## Piksel
	var release_at: float        ## Karakterden koptuğu an
	var released: bool = false
	var head: float              ## Öndeki ucu (dünya, hareket yönünde)
	var fade: float = 0.0


## move_time: hareketin süresi; baştan bilinmiyorsa INF (çizgiler release ile kopar)
func start(direction: float, move_time: float) -> void:
	_lines.clear()
	_direction = direction
	_start_at = _along(global_position) - direction * start_back
	_elapsed = 0.0
	var spacing := (top - bottom) / (count - 1)
	var base := global_position.x if vertical else global_position.y
	var order := range(count)
	order.shuffle()
	for i in count:
		var line := Line.new()
		line.across = base - bottom - spacing * i + randf_range(-0.25, 0.25) * spacing
		line.gap = randf_range(gap.x, gap.y)
		line.length = lerpf(length.x, length.y, float(order[i]) / (count - 1))
		line.thickness = 2 if order[i] % 2 else 1
		line.release_at = move_time * lerpf(0.5, 1.0, float(order[count - 1 - i]) / (count - 1))
		line.head = _start_at
		_lines.append(line)
	queue_redraw()


## Dash bitti ya da kesildi: kalan çizgiler de kopar
func release() -> void:
	for line: Line in _lines:
		line.released = true


## Başlamış çizgileri uzatır
func stretch(times: float) -> void:
	for line: Line in _lines:
		line.length *= times


func clear() -> void:
	_lines.clear()
	queue_redraw()


func is_playing() -> bool:
	return not _lines.is_empty()


func _process(delta: float) -> void:
	if _lines.is_empty():
		return
	_elapsed += delta
	for line: Line in _lines:
		if line.released:
			line.fade += delta / fade_time
			continue
		line.head = _along(global_position) - _direction * line.gap
		line.released = _elapsed >= line.release_at
	_lines = _lines.filter(func(line: Line) -> bool: return line.fade < 1.0)
	queue_redraw()


func _draw() -> void:
	var shown := pixels()
	for rect: Rect2 in shown:
		draw_rect(Rect2(rect.position - global_position, rect.size), shown[rect])


## O an görünen parçalar ve renkleri (dünya konumu)
func pixels() -> Dictionary[Rect2, Color]:
	var shown: Dictionary[Rect2, Color] = {}
	var unit := PixelGrid.fit(self, pixel_size)
	var dim := color.darkened(0.4)
	for line: Line in _lines:
		var reach := minf((line.head - _start_at) * _direction, line.length) * (1.0 - line.fade)
		if reach < unit:
			continue
		var bright := reach * BRIGHT_SHARE if line.fade < 0.5 else 0.0
		_add_part(shown, line, 0.0, bright, unit, color)
		_add_part(shown, line, bright, reach, unit, dim)
	return shown


## Çizginin ucundan geriye doğru [from, to] arası
func _add_part(shown: Dictionary[Rect2, Color], line: Line, from: float, to: float, unit: float, tone: Color) -> void:
	var near := snappedf(line.head - _direction * from, unit)
	var far := snappedf(line.head - _direction * to, unit)
	if near == far:
		return
	var rect := Rect2(minf(near, far), snappedf(line.across, unit), absf(near - far), line.thickness * unit)
	if vertical:
		rect = Rect2(rect.position.y, rect.position.x, rect.size.y, rect.size.x)
	shown[rect] = tone


func _along(point: Vector2) -> float:
	return point.y if vertical else point.x
