class_name SwordTrailArc
extends Resource
## Bir vuruşta namlunun çizdiği yol: sıralı duruşlarda namlu ucunun ve kabza ağzının yeri.
## Noktalar kaynak pikselidir; ayak tabanına göre, sağa bakan karakter için (kliplerle aynı ölçü).

@export var tip_points: PackedVector2Array        ## Namlu ucu (izin dış kenarı)
@export var hilt_points: PackedVector2Array       ## Aynı duruşlarda namlunun kabzaya değdiği yer
@export_range(0.0, 1.0) var head_start: float = 1.0 ## İsabet anında namlu yolun ne kadarını almış (1: sonunda)
@export var head_time: float = 0.0                ## Kalan yolu aldığı süre (sn)


func tip_at(ratio: float) -> Vector2:
	return _sample(tip_points, ratio)


func hilt_at(ratio: float) -> Vector2:
	return _sample(hilt_points, ratio)


## Noktalardan geçen yumuşak eğri; ratio 0 = ilk duruş, 1 = son duruş
func _sample(points: PackedVector2Array, ratio: float) -> Vector2:
	var last := points.size() - 1
	var at := clampf(ratio, 0.0, 1.0) * last
	var i := mini(int(at), last - 1)
	return points[i].cubic_interpolate(points[i + 1], points[maxi(i - 1, 0)], points[mini(i + 2, last)], at - i)
