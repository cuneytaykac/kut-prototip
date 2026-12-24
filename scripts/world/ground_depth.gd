class_name GroundDepth
extends Sprite2D
## Toprağın içine doğru koyulan renk (GroundLook.depth_color). Basılan kenara değmez: ilk birkaç birim saydamdır.

const FINE := 2                              ## Bir hücre yana ve aşağı bu kadar noktaya bölünür
const SPARE := 1                             ## Kenarda bu kadar hücre fazla: sarsıntıda ucu görünmesin
const FAR := 9999.0


## is_solid(x, y): hücre dolu mu; oda dışı komşusu gibi sayılır
func setup(is_solid: Callable, room: Vector2i, grid: int, look: GroundLook) -> void:
	var size := (room + Vector2i.ONE * SPARE * 2) * FINE
	var far := PackedFloat32Array()
	far.resize(size.x * size.y)
	for y in size.y:
		for x in size.x:
			far[y * size.x + x] = FAR if is_solid.call(x / FINE - SPARE, y / FINE - SPARE) else 0.0
	var step := float(grid) / FINE
	_spread(far, size, step, 1)
	_spread(far, size, step, -1)
	var image := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in size.y:
		for x in size.x:
			var share := clampf((far[y * size.x + x] - step * 0.5 - look.depth.x) / (look.depth.y - look.depth.x), 0.0, 1.0)
			image.set_pixel(x, y, Color(look.depth_color, look.depth_color.a * pow(share, 0.8)))
	texture = ImageTexture.create_from_image(image)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	centered = false
	scale = Vector2.ONE * step
	position = -Vector2.ONE * SPARE * grid


## Bir köşeden ötekine süpürür: her nokta, geçtiği komşularının en yakınından bir adım uzak
func _spread(far: PackedFloat32Array, size: Vector2i, step: float, way: int) -> void:
	var rows := range(size.y) if way > 0 else range(size.y - 1, -1, -1)
	var columns := range(size.x) if way > 0 else range(size.x - 1, -1, -1)
	for y: int in rows:
		for x: int in columns:
			var i := y * size.x + x
			var near := far[i]
			if near == 0.0:
				continue
			var back := x - way
			var above := y - way
			if back >= 0 and back < size.x:
				near = minf(near, far[i - way] + step)
			if above >= 0 and above < size.y:
				near = minf(near, far[i - way * size.x] + step)
				if back >= 0 and back < size.x:
					near = minf(near, far[i - way * size.x - way] + step * 1.41)
				if x + way >= 0 and x + way < size.x:
					near = minf(near, far[i - way * size.x + way] + step * 1.41)
			far[i] = near
