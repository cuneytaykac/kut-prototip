class_name SwordTrail
extends Node2D
## Kılıç savurma izi: namlunun yolunu dolduran, kuyruğundan eriyen hilal.
## Karakter görselinden bağımsızdır; yolu SwordTrailArc'tan alır. Orijin karakterin ayak tabanıdır.
## Hilal açılışta bir kez piksel hücrelerine bölünür, çizerken yalnız görünen hücreler seçilir: kenar hep keskin.

const SAMPLE_STEP := 0.3       ## Hücreleri doldururken örnek aralığı (piksel)
const EDGE_SHARE := 0.34       ## Hilalin dıştan içe ne kadarı parlak kenar
const CORE_SHARE := 0.72       ## Nereye kadar ana renk; kalanı gölge
const MAX_WIDTH_SHARE := 0.2  ## Kısa yolda hilal yamaya dönmesin: kalınlık yol boyunun en çok bu kadarı
const CORE_LIFT := 0.35        ## Konturluyken tonlar bu kadar açılır
const FADE_AT := 0.5           ## Ömrün bu noktasından sonra bütün tonlar bir basamak söner

## İzin tek renk ayarı; kenar ve gölge tonu bundan türer (ileride kılıcın ısısı bunu değiştirir)
@export var color: Color = Color(0.74, 0.84, 0.94, 1.0)
@export var arcs: Array[SwordTrailArc]                    ## Kombodaki vuruş sırasıyla, sonra havada vuruş ve ağır vuruş
@export var duration: float = 0.10                        ## İzin ömrü (sn)
@export_range(0.1, 1.0) var thickness: float = 0.6        ## En kalın yeri, namlu boyunun oranı
@export var pixel_size: float = 1.0                       ## Bir iz pikseli kaç dünya birimi (1 = 480×270 tabanın pikseli)
@export var source_scale: float = 0.125                   ## PlayerVisual.pixel_scale ile aynı
@export var blade_scale: float = 1.0                      ## Daha uzun ya da kısa kılıç takılınca namlu boyu oranı
@export var real_time: bool = false                       ## Vuruş duraksamasında da erir: oyun dururken havada asılı kalmaz

## Açık zeminde seçilsin diye ince koyu kontur ve parlak çekirdek; saydamsa yok (EffectOutlines)
var outline: Color = Color.TRANSPARENT
var _cells: Array[Dictionary] = []    ## Vuruş → { hücre: Vector3(yol oranı, dış kenardan derinlik, o yerdeki kalınlık) }
var _index: int = -1                  ## Görünen vuruş; -1: iz yok
var _elapsed: float = 0.0
var _clock: Tween                     ## real_time: duraksamada da işleyen saat


func _ready() -> void:
	for arc: SwordTrailArc in arcs:
		_cells.append(_rasterize(arc))


func _process(delta: float) -> void:
	if _index >= 0 and not real_time:
		_set_elapsed(_elapsed + delta)


func _set_elapsed(time: float) -> void:
	_elapsed = time
	if _elapsed >= duration:
		_index = -1
	queue_redraw()


func play(index: int, facing: float) -> void:
	_index = index if index < arcs.size() else -1
	_elapsed = 0.0
	scale.x = signf(facing)
	_stop_clock()
	if real_time and _index >= 0:
		_clock = create_tween().set_ignore_time_scale(true)
		_clock.tween_method(_set_elapsed, 0.0, duration, duration)
	queue_redraw()


func stop() -> void:
	_index = -1
	_stop_clock()
	queue_redraw()


func _stop_clock() -> void:
	if _clock:
		_clock.kill()
		_clock = null


func is_playing() -> bool:
	return _index >= 0


func _draw() -> void:
	var shown := pixels()
	if outline.a > 0.0:
		var edge := PixelGrid.fit(self, 0.3)
		for cell: Vector2i in shown:
			draw_rect(Rect2(Vector2(cell) * pixel_size, Vector2.ONE * pixel_size).grow(edge), outline)
	for cell: Vector2i in shown:
		var tone := shown[cell] if outline.a == 0.0 else Color(shown[cell].lightened(CORE_LIFT), 1.0)
		draw_rect(Rect2(Vector2(cell) * pixel_size, Vector2.ONE * pixel_size), tone)


## O an görünen hücreler ve renkleri (sağa bakan karaktere göre)
func pixels() -> Dictionary[Vector2i, Color]:
	var shown: Dictionary[Vector2i, Color] = {}
	if _index < 0:
		return shown
	var arc := arcs[_index]
	var progress := _elapsed / duration
	var tail := progress
	var head := 1.0 if arc.head_time <= 0.0 else lerpf(arc.head_start, 1.0, minf(_elapsed / arc.head_time, 1.0))
	var tones: Array[Color] = [color.lightened(0.65), color, Color(color.darkened(0.35), 0.6 * color.a)]
	var fade := 1 if progress >= FADE_AT else 0
	var cells := _cells[_index]
	for cell: Vector2i in cells:
		var data: Vector3 = cells[cell]
		if data.x < tail or data.x > head:
			continue
		# Kuyrukta ince, namluya doğru kalın; en az bir piksel
		var width := maxf(data.z * pow((data.x - tail) / maxf(head - tail, 0.001), 0.7), pixel_size)
		var share := data.y / width
		if share >= 1.0:
			continue
		var tone := fade + (0 if share < EDGE_SHARE else (1 if share < CORE_SHARE else 2))
		if tone < tones.size():
			shown[cell] = tones[tone]
	return shown


func _rasterize(arc: SwordTrailArc) -> Dictionary:
	var cells := {}
	var nearest: Dictionary[Vector2i, float] = {}
	var length := 0.0
	for i in range(1, arc.tip_points.size()):
		length += arc.tip_points[i].distance_to(arc.tip_points[i - 1]) * source_scale
	var steps := ceili(length * maxf(blade_scale, 1.0) / (SAMPLE_STEP * pixel_size))
	for step in steps + 1:
		var ratio := float(step) / steps
		var hilt := arc.hilt_at(ratio) * source_scale
		var blade := (arc.tip_at(ratio) * source_scale - hilt) * blade_scale
		var width := minf(blade.length() * thickness, length * blade_scale * MAX_WIDTH_SHARE)
		var depth := 0.0
		while depth < width:
			var point := (hilt + blade - blade.normalized() * depth) / pixel_size
			var cell := Vector2i(point.floor())
			var distance := point.distance_squared_to(Vector2(cell) + Vector2(0.5, 0.5))
			if distance < nearest.get(cell, INF):
				nearest[cell] = distance
				cells[cell] = Vector3(ratio, depth, width)
			depth += SAMPLE_STEP * pixel_size
	return cells
