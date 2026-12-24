class_name FloorCrack
extends RockCrack
## Çakışın kırığı: ayağın altından kayanın içine dağılan kollar. İkisi yana uzar, kısaları daha dik iner. Basılan kenarın
## ışıklı çizgisine değmez: nereye basılacağı hep görünür.

const EDGE := 2.25                           ## Basılan kenarın kalınlığı: kırık bunun altında başlar
const DEEP := 12.5                           ## En derin yer: içinden geçilen basamağın altına çıkmaz
const WIDTH := Vector2(1.7, 0.35)            ## Ayağın dibindeki ve uçtaki eni
const TURN := Vector2(1.2, 5.0)              ## Düz parçaların boyu
const JAG := Vector2(0.1, 0.6)               ## Bir parça ortalamadan bu kadar dik iner, sonraki bu kadar yatık
## [kademe, yan (-1 sol, 1 sağ), uzun kolun boyuna göre, ucu ne kadar derinde (DEEP'e göre)]. İlk ikisi her kademede uzar
const ARMS: Array[Vector4] = [Vector4(0, -1, 1.0, 0.75), Vector4(0, 1, 1.0, 0.75), Vector4(0, -1, 0.34, 0.85), Vector4(0, 1, 0.42, 0.8),
	Vector4(1, 1, 0.2, 1.4), Vector4(1, -1, 0.6, 0.85), Vector4(2, -1, 0.16, 1.4), Vector4(2, 1, 0.72, 0.85)]
const FORK := Vector2(0.35, 0.7)             ## Kolun çatallandığı yer
const FORK_LENGTH := 0.3
const ONCE: PackedFloat32Array = [1.0]

var reach: Vector2                           ## İki yanın uzunluğu, en az ve en çok (birim)


func _trace() -> void:
	var lengths: Dictionary[float, float] = {-1.0: _dice.randf_range(reach.x, reach.y), 1.0: _dice.randf_range(reach.x, reach.y)}
	for arm: Vector4 in ARMS:
		var step := int(arm.x)
		if step >= growth.size():
			continue
		var is_long := arm.z == 1.0
		var length := lengths[arm.y] * arm.z * growth[step]
		var slope := arm.w * (DEEP - EDGE) / (length * (growth[-1] if is_long else 1.0))
		var line := _add_line(WIDTH * (1.0 if is_long else 0.7), slope < 1.0, 0.0)
		_run(line, _middle_of(spot + Vector2(arm.y * (0.5 if is_long else _dice.randf_range(0.5, 2.5)), EDGE)), arm.y, slope, length, growth if is_long else ONCE)
		if not is_long:
			line.ends.clear()
			_close(line, step)
		_fork(line, arm.y, slope, length * FORK_LENGTH, step)


## Kısa düz parçalar, sert dönüşler; ortalaması slope kadar iner
func _run(line: Line, place: Vector2, towards: float, slope: float, length: float, sizes: PackedFloat32Array) -> void:
	var gone := 0.0
	var next_turn := 0.0
	var lean := 0.0
	var is_low := false
	var is_whole := true
	for size: float in sizes:
		while gone < length * size and is_whole:
			if gone >= next_turn:
				is_low = not is_low
				lean = slope + _dice.randf_range(JAG.x, JAG.y) * (1.0 if is_low else -1.0)
				next_turn = gone + _dice.randf_range(TURN.x, TURN.y)
			gone += _unit
			place += (Vector2(towards, lean) if line.is_flat else Vector2(towards / maxf(lean, 0.7), 1.0)) * _unit
			place.y = maxf(place.y, spot.y + EDGE)
			if line.is_flat and place.y >= spot.y + DEEP:
				place.y = spot.y + DEEP      # uzun kol dibe varınca bitmez, yukarı döner
				is_low = true
				next_turn = gone
			is_whole = place.y <= spot.y + DEEP and _step(line, place)
		line.ends.append(line.points.size())


## Koldan ayrılıp daha dik inen ince çatal
func _fork(arm: Line, towards: float, slope: float, length: float, step: int) -> void:
	var from := int(arm.count(step + 1) * _dice.randf_range(FORK.x, FORK.y))
	if from >= arm.points.size():
		return
	var line := _add_line(arm.width * 0.6, false, 0.5)
	var place := arm.points[from]
	var lean := towards * _dice.randf_range(0.2, 0.9) / (1.0 + slope)
	for i in roundi(length / _unit):
		if i % 7 == 6:
			lean = towards * _dice.randf_range(-0.2, 1.0) / (1.0 + slope)
		place += Vector2(lean, 1.0) * _unit
		if place.y > spot.y + DEEP or not _step(line, place):
			break
	_close(line, step)
