class_name WallCrack
extends RockCrack
## Tutunan yumruğun kırığı: kayanın yüzünün hemen içinden aşağı inen ana çizgi, ondan içeri ayrılan kısa kollar.

const INWARD := 7.5                          ## Ana çizgi kayanın en çok bu kadar içinden iner
const OUTWARD := 1.0                         ## ve en az; kayanın yüzü orada girintiliyse SKIN kadar içinden
const SKIN := 2.0                            ## Görünen yüzle arasındaki en az yol (piksel)
const WIDTH := Vector2(1.6, 0.35)            ## Başındaki ve ucundaki eni
const SWELL := 2.5                           ## Bu kadar yolda kalınlaşır
const LEAN := Vector2(0.2, 0.95)             ## Aşağı inerken yana kayması: sırayla içe ve dışa
const TURN := Vector2(1.4, 3.6)              ## Düz parçaların boyu
const ARMS: Array[Vector3] = [Vector3(0, 0.2, 0.3), Vector3(0, 0.52, 0.26), Vector3(1, 0.68, 0.24), Vector3(2, 0.76, 0.22)]     ## [kademe, ana boydaki yeri, boyu]
const ARM_STRAY := 0.07                      ## Kolun yeri bu kadar oynar
const ARM_WIDTH := 0.55                      ## Ana çizginin enine göre
const ARM_LEAN: Array[Vector2] = [Vector2(0.9, 1.9), Vector2(0.05, 0.5)]     ## Kolunki sırayla yatık ve dik, hep içe: ana çizgiyi bir daha kesmez
const ARM_TURN := Vector2(0.8, 2.2)

var below: float                             ## Yumruğun ortasından bu kadar aşağıda başlar
var length: float
var face: Callable                           ## (y) -> kayanın o yükseklikteki görünen yüzü, çarpışma yüzünden kaç birim içeride


func _trace() -> void:
	_run_down(_middle_of(spot).y + below)
	for arm: Vector3 in ARMS:
		if arm.x < growth.size():
			_branch(int(arm.x), arm.y + _dice.randf_range(-ARM_STRAY, ARM_STRAY), length * growth[int(arm.x)] * arm.z)


## Yüzden inward kadar içerideki yer; görünen yüzün dışına çıkmaz. Pikselin ortası: iki pikselin arasında gidip gelmesin
func _place(inward: float, y: float) -> Vector2:
	return Vector2(spot.x + side * (maxf(inward, _least(y)) + _unit / 2.0), y)


func _least(y: float) -> float:
	return maxf(face.call(y) + SKIN * _unit, OUTWARD)


## Kısa düz parçalar, sert dönüşler
func _run_down(from: float) -> void:
	var line := _add_line(WIDTH, false, 0.0)
	line.swell = SWELL / _unit
	var inward := OUTWARD
	var is_inward := false
	var lean := 0.0
	var next_turn := 0.0
	var gone := 0.0
	var is_whole := true
	for size: float in growth:
		while gone < length * size and is_whole:
			if gone >= next_turn:
				is_inward = not is_inward
				lean = _dice.randf_range(LEAN.x, LEAN.y) * (1.0 if is_inward else -0.8)
				next_turn = gone + _dice.randf_range(TURN.x, TURN.y)
			gone += _unit
			inward = clampf(inward + lean * _unit, _least(from + gone), INWARD)
			if inward == (INWARD if is_inward else _least(from + gone)):
				next_turn = gone             # kenara gelen çizgi hemen döner
			is_whole = _step(line, _place(inward, from + gone))
		line.ends.append(line.points.size())


## Ana çizginin at yerinden ayrılan kol; step: hangi kademede açıldığı
func _branch(step: int, at: float, reach: float) -> void:
	var trunk := _lines[0]
	var from := int(trunk.count(step + 1) * at)
	if from >= trunk.points.size():
		return
	var line := _add_line(WIDTH * ARM_WIDTH, false, at if step == 0 else 0.0)
	var inward := (trunk.points[from].x - spot.x) * side
	var lean := 0.0
	var turns := 0
	var next_turn := 0.0
	for i in roundi(reach / _unit):
		if i * _unit >= next_turn:
			lean = _dice.randf_range(ARM_LEAN[turns % 2].x, ARM_LEAN[turns % 2].y)
			next_turn += _dice.randf_range(ARM_TURN.x, ARM_TURN.y)
			turns += 1
		inward += lean * _unit
		if not _step(line, _place(inward, trunk.points[from].y + (i + 1) * _unit)):
			break
	_close(line, step)
