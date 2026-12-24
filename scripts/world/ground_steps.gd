class_name GroundSteps
extends RefCounted
## Odanın kendi resmiyle çizilen basamakları: iki ucu ve altı boş tek sıra çıkıntı, bir de alttan geçilen basamak (o hep tahtadır,
## iki kayanın arasında da olsa). Tahta mı kaya mı burada bellidir; zemini boyayan (GroundPainter), ot ve sıçrama nesnesi
## (RoomGround) aynı cevabı okur.

const LEAST := 2
const MOST := 4                              ## Bundan uzunu saçaktır, dolguyla çizilir
const PLANK_MOST := 3                        ## Katı basamak bundan genişse kayadır
const PLANK_DEEP := 8.0                      ## Tahtanın resmi üstünden bu kadar aşağı iner (birim); hücresi daha derindir


class Step:
	var cell: Vector2i                       ## Sol hücre
	var count: int
	var is_plank: bool

	func holds(at: Vector2i) -> bool:
		return at.y == cell.y and at.x >= cell.x and at.x < cell.x + count


## value_at(x, y): hücrenin IntGrid değeri
static func find(value_at: Callable, width: int, height: int) -> Array[Step]:
	var steps: Array[Step] = []
	for y in range(1, height - 1):
		var x := 1
		while x < width - 1:
			var first := x
			var is_platform: bool = value_at.call(x, y) == GroundPainter.PLATFORM
			while x < width - 1 and _is_thin(value_at, x, y, is_platform):
				x += 1
			var count := x - first
			var is_free := is_platform or not _is_drawn(value_at.call(first - 1, y)) and not _is_drawn(value_at.call(x, y))
			if count >= LEAST and count <= MOST and is_free:
				var step := Step.new()
				step.cell = Vector2i(first, y)
				step.count = count
				step.is_plank = is_platform or count <= PLANK_MOST
				steps.append(step)
			x = maxi(x, first + 1)
	return steps


## Üstü ve altı boş, aynı cinsten hücre
static func _is_thin(value_at: Callable, x: int, y: int, is_platform: bool) -> bool:
	var value: int = value_at.call(x, y)
	return (value == GroundPainter.PLATFORM if is_platform else GroundPainter.is_solid(value)) and not _is_drawn(value_at.call(x, y - 1)) and not _is_drawn(value_at.call(x, y + 1))


static func _is_drawn(value: int) -> bool:
	return GroundPainter.is_solid(value) or value == GroundPainter.PLATFORM
