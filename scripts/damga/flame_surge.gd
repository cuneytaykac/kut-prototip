class_name FlameSurge
extends LivingTrail
## Ağır vuruşun ateşi: kılıcın indiği yerden öne koşar, kenarda ve duvarda durur, sonra dik ve yüksek bir duvar olarak yanar.
## Yakması, ışığı ve yanık izi LivingTrail'den; dash izinden farkı biçimi: kısa, boyu her yerinde aynı, iki ucu dik.

const STEEP: Array[float] = [0.42, 0.74, 0.93] ## Uçtaki üç göz; dash izinin ucu dört gözde alçalır
const WALL_MARGIN := 4.0                     ## Duvar, zeminin bu kadar üstünden aranır

var cells: int = 0                           ## Tutuşan göz


## foot: çırağın ayağı. Sahneye eklendikten sonra çağrılır
func run(foot: Vector2, direction: float) -> void:
	var rules := settings as SwordFireSettings
	_direction = direction
	_wave_start = _age
	finish()
	var space := get_world_2d().direct_space_state
	var ground := roundf(foot.y)
	var x := foot.x
	var gone := 0.0
	while gone < rules.surge_from + rules.surge_length:
		var next := x + direction * CELL
		var low := Vector2(x, ground - WALL_MARGIN)
		if not space.intersect_ray(PhysicsRayQueryParameters2D.create(low, Vector2(next, low.y), FLOOR_LAYER)).is_empty():
			break
		var cell := floori((next - _origin) / CELL)
		if not _has_floor(cell, ground):
			break
		x = next
		gone += CELL
		if gone < rules.surge_from:
			continue
		if not _rows.has(ground):
			_rows[ground] = _new_row(ground)
			_start = x
		_light(_rows[ground], cell, _age + absf(x - _start) / rules.wave_speed)
		cells += 1


func _new_row(ground: float) -> Row:
	var row := super(ground)
	row.front.tallest = (settings as SwordFireSettings).surge_front
	for i in FlameRow.CELLS:
		row.share[i] = WindEmbers.dice.randf_range(0.97, 1.1)
	return row


func _edge(born: PackedFloat32Array, cell: int) -> float:
	for step in STEEP.size():
		for near: int in [cell - step - 1, cell + step + 1]:
			if near < 0 or near >= FlameRow.CELLS or born[near] < 0.0 or born[near] > _age:
				return STEEP[step]
	return 1.0
