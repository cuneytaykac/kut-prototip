class_name FireTrail
extends Node2D
## Bir dash'in bıraktığı ateş: damlalar kından dökülür, değdiği zemini tutuşturur, iz yanıp söner.
## Yüksek alev kütlesi ve ışıma herkesin arkasında, alçak bir ön sıra önünde çizilir: içine giren ateşin içinde durur, yüzü açık kalır.
## İz aynı düşmanı bir kez tutuşturur. Çıraktan habersizdir; ona zarar vermez.

const FLOOR_LAYER := 1
const HURTBOX_LAYER := 4
const FIGURE_LAYERS := 4 | 8                 ## Düşmanın ve çırağın gövdesi: hemen arkalarında alev koyulur
const FIGURE_REACH := 60.0                   ## Zeminden bu yüksekliğe kadar (birim)
const FIGURE_SHARE := 1.35                   ## Koyulan yer, gövde kutusunun bu katı
const SCENERY_Z := -3                        ## Zeminle aynı sıra (ldtk_level_loader.gd): düşmanların arkası
const CELL := 3.0
const FRONT_Z := 1                           ## Çırağın da önü
const GROW_TIME := 0.05
const REST_TIME := 0.22                      ## Parlamadan oturmaya geçiş
const EDGE: Array[float] = [0.3, 0.5, 0.7, 0.85]       ## İzin ucundaki gözler alçalır: alev duvar gibi kesilmez
const DASH_LENGTH := 72.0                    ## İz bu yol boyunca gürleşir: dash'in ucunda en gür
const SPREAD_TIME := 0.07                    ## Tutuşan göz komşusunu bu kadar sonra tutuşturur: arada boşluk kalmaz
const EMBER_RATE := 1.5                      ## Yanan göz başına saniyede kıvılcım
const TONES: Array[Color] = [Color(0.43, 0.07, 0.05), Color(0.83, 0.22, 0.05), Color(1.0, 0.48, 0.09), Color(1.0, 0.77, 0.26), Color(1.0, 0.95, 0.66)]

var settings: FireSettings
var embers: EmberGrains = EmberGrains.new()
var _air: Node2D = Node2D.new()              ## Düşen damlalar
var _drops: Array[Drop] = []
var _tail: FireWall = FireWall.new()        ## Dash boyunca çırağın arkasında savrulan alev
var _tail_born: PackedFloat32Array = []
var _rows: Dictionary[float, Row] = {}       ## Zemin yüksekliği → o zemindeki iz
var _start: float = 0.0                      ## Dash'in başladığı x
var _origin: float = 0.0                     ## İlk gözün sol kenarı
var _age: float = 0.0
var _fed: bool = false                       ## Dash bitti, yeni damla gelmeyecek
var _touched: Dictionary[int, bool] = {}     ## Bu izin tutuşturduğu düşmanlar


class Drop:
	var position: Vector2
	var velocity: Vector2
	var limit: float                         ## Bunun altına inerse kaybolur
	var size: float


class Row:
	var glow: FireGlow
	var back: FireWall                       ## Yüksek kütle
	var front: FlameRow                      ## Alçak ön sıra
	var born: PackedFloat32Array = []        ## Gözün tutuştuğu an; negatif: yanmadı
	var share: PackedFloat32Array = []       ## Gözün boyu: arka kütle
	var low_share: PackedFloat32Array = []   ## Ön sıra


func _ready() -> void:
	z_index = SCENERY_Z
	_start = global_position.x
	_origin = floorf(global_position.x / CELL - FlameRow.CELLS / 2.0) * CELL
	global_position = Vector2.ZERO
	_tail_born.resize(FireWall.CELLS)
	_tail_born.fill(-INF)
	_tail.cell_size = CELL
	_tail.height = settings.tail_height
	_tail.under = settings.tail_height * 0.4
	_tail.swirl = 1.6
	_tail.position.x = _origin
	add_child(_tail)
	_air.z_index = -SCENERY_Z
	_air.draw.connect(_draw_drops)
	add_child(_air)
	embers.z_index = 0
	add_child(embers)


func pour(at: Vector2, velocity: Vector2) -> void:
	var drop := Drop.new()
	drop.position = at
	drop.velocity = velocity
	drop.limit = at.y + settings.fall_limit
	drop.size = randf_range(0.5, 1.1)
	_drops.append(drop)


## Kından savrulan kuyruk: bu yolda alev havada kalır ve arkada söner
func stream(from: Vector2, to: Vector2) -> void:
	var steps := maxi(ceili(absf(to.x - from.x) / CELL), 1)
	for i in steps + 1:
		var at := from.lerp(to, i / float(steps))
		var cell := floori((at.x - _origin) / CELL)
		if cell >= 0 and cell < FireWall.CELLS:
			_tail_born[cell] = _age
			_tail.bases[cell] = at.y
	for i in FireWall.CELLS:
		if _tail_born[i] < 0.0:
			_tail.bases[i] = to.y
	_tail.lean = -signf(to.x - from.x) * 0.9


## Dash bitti: kalanlar düşer, iz yanıp biter ve düğüm silinir
func finish() -> void:
	_fed = true


func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return
	_age += delta
	_fall(delta)
	var burning := false
	for ground: float in _rows:
		burning = _burn(_rows[ground], ground, delta) or burning
	burning = _burn_tail() or burning
	_shade()
	_touch()
	if _fed and not burning and _drops.is_empty() and embers.count() == 0:
		queue_free()


func _process(_delta: float) -> void:
	_air.queue_redraw()


# ---------------- Damlalar ----------------

func _fall(delta: float) -> void:
	var space := get_world_2d().direct_space_state
	for drop: Drop in _drops:
		drop.velocity.y += settings.drop_gravity * delta
		var next := drop.position + drop.velocity * delta
		var hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(drop.position, next, FLOOR_LAYER))
		if hit.is_empty():
			drop.position = next
		elif (hit["normal"] as Vector2).y < -0.5:
			_ignite((hit["position"] as Vector2))
			drop.limit = -INF
		else:
			drop.velocity.x = 0.0            # duvardan aşağı akar
	_drops = _drops.filter(func(drop: Drop) -> bool: return drop.position.y < drop.limit)


func _draw_drops() -> void:
	var unit := PixelGrid.fit(_air, FlameRow.FINE)
	for drop: Drop in _drops:
		var back := -drop.velocity.normalized()
		var steps := 14
		for i in range(steps, -1, -1):       # kuyruktan başa: parlak olan üstte
			var share := 1.0 - i / float(steps)
			var side := maxf(snappedf(drop.size * share, unit), unit)
			var at := drop.position + back * i * 0.34 + Vector2(sin(i * 0.9 + drop.position.x) * 0.3 * (1.0 - share), 0.0)
			_air.draw_rect(Rect2((at - Vector2(side, side) / 2.0).snappedf(unit), Vector2(side, side)), TONES[mini(int(share * TONES.size()), TONES.size() - 1)])


# ---------------- Yerdeki iz ----------------

func _ignite(at: Vector2) -> void:
	var ground := roundf(at.y)
	if not _rows.has(ground):
		_rows[ground] = _new_row(ground)
	var cell := floori((at.x - _origin) / CELL)
	_light(_rows[ground], cell, _age)
	for side: int in [-1, 1]:
		if _has_floor(cell + side, ground):
			_light(_rows[ground], cell + side, _age + SPREAD_TIME)
	for i in 2:
		embers.emit(at, Vector2(randf_range(-45.0, 45.0), randf_range(-75.0, -25.0)), randf_range(0.2, 0.5))


func _light(row: Row, cell: int, at_time: float) -> void:
	if cell >= 0 and cell < FlameRow.CELLS and (row.born[cell] < 0.0 or row.born[cell] > at_time):
		row.born[cell] = at_time


func _has_floor(cell: int, ground: float) -> bool:
	var top := Vector2(_origin + (cell + 0.5) * CELL, ground - 1.0)
	return not get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(top, top + Vector2(0.0, 3.0), FLOOR_LAYER)).is_empty()


func _new_row(ground: float) -> Row:
	var row := Row.new()
	row.born.resize(FlameRow.CELLS)
	row.born.fill(-1.0)
	for i in FlameRow.CELLS:
		var grown := lerpf(0.85, 1.1, clampf(absf(_origin + i * CELL - _start) / DASH_LENGTH, 0.0, 1.0))
		row.share.append(randf_range(0.9, 1.08) * grown)
		row.low_share.append(randf_range(0.65, 1.1) * grown)
	row.glow = FireGlow.new()
	row.glow.cell_size = CELL
	row.glow.position = Vector2(_origin, ground)
	add_child(row.glow)
	row.back = FireWall.new()
	row.back.cell_size = CELL
	row.back.height = settings.flame_height
	row.back.position = Vector2(_origin, ground)
	add_child(row.back)
	row.front = FlameRow.new()
	row.front.cell_size = CELL
	row.front.height = settings.front_height
	row.front.tongue_width = 1.8
	row.front.soot = 0.0                     # parlak kütlenin önünde benek gibi durur
	row.front.tallest = settings.touch_height
	row.front.position = Vector2(_origin, ground)
	row.front.z_index = FRONT_Z - SCENERY_Z
	add_child(row.front)
	return row


## Gözlerin gücünü yazar; hâlâ yanan varsa true
func _burn(row: Row, ground: float, delta: float) -> bool:
	var burning := false
	for i in FlameRow.CELLS:
		var power := 0.0
		if row.born[i] >= 0.0:
			var age := _age - row.born[i]
			burning = burning or age < settings.burn_time
			power = clampf(age / GROW_TIME, 0.0, 1.0) * clampf((settings.burn_time - age) / settings.fade_time, 0.0, 1.0)
			if power > 0.2 and randf() < EMBER_RATE * delta:
				embers.emit(Vector2(_origin + (i + randf()) * CELL, ground - randf_range(1.0, settings.flame_height * 0.8)), Vector2(randf_range(-14.0, 14.0), randf_range(-45.0, -12.0)), randf_range(0.4, 1.0))
		var flared := 0.0
		if power > 0.0:
			power *= _edge(row.born, i)              # yalnız görüntü
			flared = power * _flare(_age - row.born[i])
		row.back.powers[i] = flared * row.share[i]
		row.front.powers[i] = power * row.low_share[i]
		row.glow.powers[i] = flared
	return burning


func _burn_tail() -> bool:
	var burning := false
	for i in FireWall.CELLS:
		var left := 1.0 - (_age - _tail_born[i]) / settings.tail_time
		_tail.powers[i] = sqrt(left) * _edge(_tail_born, i) if left > 0.0 else 0.0
		burning = burning or left > 0.0
	return burning


## Alevin önünde duran figürler: arkalarındaki alev koyulur, açık renkli gövde ateşin içinde kaybolmaz
func _shade() -> void:
	for ground: float in _rows:
		var wall := _rows[ground].back
		var shades: PackedVector4Array = []
		var shape := RectangleShape2D.new()
		shape.size = Vector2(FireWall.CELLS * CELL, FIGURE_REACH)
		var query := PhysicsShapeQueryParameters2D.new()
		query.shape = shape
		query.transform = Transform2D(0.0, Vector2(_origin + shape.size.x / 2.0, ground - FIGURE_REACH / 2.0))
		query.collision_mask = FIGURE_LAYERS
		query.collide_with_areas = true
		query.collide_with_bodies = false
		for result: Dictionary in get_world_2d().direct_space_state.intersect_shape(query, FireWall.SHADES):
			shades.append(FireWall.shade_of(result["collider"] as Node2D, wall, FIGURE_SHARE))
		shades.resize(FireWall.SHADES)
		wall.shades = shades


## İzin ucuna yakın gözün boy payı
func _edge(born: PackedFloat32Array, cell: int) -> float:
	for step in EDGE.size():
		for near: int in [cell - step - 1, cell + step + 1]:
			if near < 0 or near >= FlameRow.CELLS or born[near] < 0.0 or born[near] > _age:
				return EDGE[step]
	return 1.0


## Tutuşma anındaki parlama: önce gür, sonra oturur
func _flare(age: float) -> float:
	return lerpf(settings.flare, 1.0, smoothstep(settings.flare_time, settings.flare_time + REST_TIME, age))


## Göz şu an yakıyor mu
func _is_hot(row: Row, cell: int) -> bool:
	var age := _age - row.born[cell]
	return row.born[cell] >= 0.0 and age >= 0.0 and age < settings.burn_time - settings.fade_time / 2.0


func hot_cells() -> int:
	var total := 0
	for row: Row in _rows.values():
		for i in FlameRow.CELLS:
			total += int(_is_hot(row, i))
	return total


## Yan yana yanan gözler tek dikdörtgen: değen düşman tutuşur
func _touch() -> void:
	for ground: float in _rows:
		var from := -1
		for i in FlameRow.CELLS + 1:
			var hot := i < FlameRow.CELLS and _is_hot(_rows[ground], i)
			if hot and from < 0:
				from = i
			elif not hot and from >= 0:
				_touch_span(_origin + from * CELL, _origin + i * CELL, ground)
				from = -1


func _touch_span(left: float, right: float, ground: float) -> void:
	var shape := RectangleShape2D.new()
	shape.size = Vector2(right - left, settings.touch_height)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, Vector2((left + right) / 2.0, ground - settings.touch_height / 2.0))
	query.collision_mask = HURTBOX_LAYER
	query.collide_with_areas = true
	query.collide_with_bodies = false
	for result: Dictionary in get_world_2d().direct_space_state.intersect_shape(query):
		var area := result["collider"] as Hurtbox
		var enemy := area.get_parent() as Enemy if area else null
		if enemy == null or not area.active or _touched.has(enemy.get_instance_id()):
			continue
		if EnemyBurn.ignite(enemy, settings):
			_touched[enemy.get_instance_id()] = true
