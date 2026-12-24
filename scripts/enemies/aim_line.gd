class_name AimLine
extends Node2D
## Nişan kilitlenince yaydan hedefe uzanan ince turkuaz çizgi: ok buradan gidecek. Ucu söner; ok çıkınca ya da
## Okçu vurulunca kaybolur.

const GROW_TIME := 0.06

var _data: ArcherStats
var _from: Vector2
var _way: Vector2
var _time: float = 0.0


static func of(archer: KormosArcher, data: ArcherStats) -> AimLine:
	var line := AimLine.new()
	line.name = "AimLine"
	line._data = data
	line.visible = false
	archer.add_child(line)
	return line


## from: okun ucu, Okçu'nun köküne göre
func open(from: Vector2, way: Vector2) -> void:
	_from = from
	_way = way
	_time = 0.0
	visible = true


func close() -> void:
	visible = false


func _process(delta: float) -> void:
	if visible:
		_time += delta
		queue_redraw()


func _draw() -> void:
	var unit := PixelGrid.fit(self, 0.5)
	var drawn := _data.line_length * clampf(_time / GROW_TIME, 0.0, 1.0)
	for i in floori(drawn / unit):
		var left := 1.0 - i * unit / _data.line_length
		var corner := ((_from + _way * i * unit) / unit).round() * unit
		draw_rect(Rect2(corner - Vector2.ONE * unit, Vector2.ONE * unit * 2.0), Color(_data.arrow.trail_color, left * 0.45))
		draw_rect(Rect2(corner - Vector2.ONE * unit / 2.0, Vector2.ONE * unit), Color(_data.arrow.trail_light, left))
