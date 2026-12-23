class_name EnemyBurn
extends Node2D
## Tutuşmuş düşman: sırtında kesintisiz bir alev yelesi, gövdesinde küçük alevler yanar, canı değdiği anda ve aralıklarla eksilir. Yanarken yeniden tutuşmaz.
## Hamlesini kesmez, sersemletmez, itmez (Enemy.take_burn). Alevler sırt ve bacak çizgisine oturur, gövdeyle eğilir;
## yüz, göz ışığı ve silah açıkta kalır.

const NODE_NAME := "Burn"
const GROW_TIME := 0.06
const CELL := 1.7
const CELLS := 4                             ## Bir alevin dil sayısı
const SHAPE: Array[float] = [0.55, 1.0, 0.8, 0.5]
const SINK := 1.4                            ## Alevin dibi gövdenin bu kadar içinde (birim)
const FOLLOW := 40.0                         ## Kare değişince alev yeni yerine bu hızla kayar: titremez
const LEAP := 3.0                            ## Gövde bir karede bundan çok yer değiştirdiyse (şahlanma) alev de onunla atlar; parry donmasında geride kalmaz
const BOX_SIZE := 0.75
const HEIGHT := 19.0                         ## Gövdenin önündeki tam boy alev (birim)
const MANE_CELL := 1.5
const MANE_SINK := 5.0                       ## Yelenin dibi sırt çizgisinin bu kadar altında: gövdeyle arasında boşluk kalmaz
const MANE_EDGE := 5.0                       ## Yelenin ucunda alçaldığı yol
const MANE_OUT := 1.8                        ## Bunun gövdeden taşan payı
const LEAN_SPEED := 520.0                    ## Koşarken yele geride kalır; bu hızda 45 derece yatar
const BURST_REST := 0.2                      ## Tutuşma patlamasından oturmaya geçiş (sn)
## Resmi ölçülmemiş (kutulu) düşmanda yer: hurtbox'ın yarı eni (-1 arkası, 1 önü) ve boyu (0 taban, 1 tepe) cinsinden
const BOX_SPOTS: Array[Vector2] = [Vector2(-0.9, 0.9), Vector2(-0.2, 0.95), Vector2(0.4, 0.9), Vector2(-0.6, 0.35), Vector2(0.4, 0.3)]
const BOX_MANE := 3                          ## Bunların ilk kaçı yelenin

var settings: FireSettings
var enemy: Enemy
var _bodies: Array[Sprite2D] = []            ## Resimli düşmanın hâl hâl gövdeleri; biri görünür
var points: PackedVector2Array = []          ## Alevlerin gövdedeki yeri, düşmanın ayağına göre
var power: float = 0.0                       ## 1 tam boy, üstü patlama
var _mane: Array[bool] = []                  ## Nokta yelenin mi
var _sizes: PackedFloat32Array = []
var _wall: FireWall = FireWall.new()        ## Sırttan yükselen yele, gövdenin arkasında
var _flames: Dictionary[int, FlameRow] = {}  ## Gövdenin önündeki küçük alevler: nokta → alev
var _ticks: Array[float] = []                ## Bekleyen hasarların kalan süresi
var _dealt: int = 0                          ## Bu yanmanın işlediği vuruşlar
var _left: float = 0.0                       ## Alevin kalan süresi
var _since: float = 0.0                      ## Tutuştuğundan beri
var _dying: bool = false
var _side: float = 0.0                       ## Resmin baktığı yan: düşman dönünce alevler de aynalanır, gövdenin üstünden kaymaz
var _sounding: float = 0.0                   ## Tutuşma sesinin kalan süresi
var _embers: EmberGrains = EmberGrains.new()
var _sound: AudioStreamPlayer = AudioStreamPlayer.new()


## Düşmanı tutuşturur; zaten bu kadar ya da daha güçlü yanıyorsa false
static func ignite(target: Enemy, rules: FireSettings) -> bool:
	var burn := target.get_node_or_null(NODE_NAME) as EnemyBurn
	if burn == null:
		burn = EnemyBurn.new()
		burn.name = NODE_NAME
		burn.enemy = target
		burn.settings = rules
		target.add_child(burn)
	return burn._catch_fire(rules)


func _ready() -> void:
	for node: Node in enemy.find_children("*", "Sprite2D", true, false):
		if settings.body_spots.knows(node as Sprite2D):
			_bodies.append(node as Sprite2D)
	_wall.cell_size = MANE_CELL
	_wall.height = settings.body_height
	_wall.swirl = 0.5                        # dar kütlede çok savrulan dil gövdeden kopuk durur
	_wall.position.x = -FireWall.CELLS * MANE_CELL / 2.0
	_wall.z_index = -1                       # sırtın arkasından yükselir: yüz ve göz ışığı açıkta
	add_child(_wall)
	add_child(_embers)
	_sound.stream = settings.ignite_sound
	_sound.volume_db = -15.0
	_sound.bus = &"SFX"
	add_child(_sound)
	_place(0.0)


func is_burning() -> bool:
	return _left > 0.0


func _catch_fire(rules: FireSettings) -> bool:
	if is_burning() or not _ticks.is_empty():
		return _strengthen(rules)
	settings = rules
	_dealt = 0
	_since = 0.0
	_left = settings.body_burn_time
	_sound.pitch_scale = randf_range(1.35, 1.6)
	_sounding = settings.ignite_sound.get_length() / _sound.pitch_scale
	_sound.play()
	for i in range(1, settings.hit_count):
		_ticks.append(settings.hit_interval * i)
	_hurt()
	for at: Vector2 in points:               # patlamanın savurduğu kıvılcımlar
		for i in 8:
			_embers.emit(to_global(at) + Vector2(randf_range(-4.0, 4.0), -3.0), Vector2(randf_range(-45.0, 45.0), randf_range(-190.0, -60.0)), randf_range(0.4, 0.9), 60.0, 0.5 if i == 0 else 0.25)
	return true


## Daha güçlü ateş değdi: yanma onunkine döner. Toplanmaz; işlenmiş vuruşlar yeni toplamdan düşer
func _strengthen(rules: FireSettings) -> bool:
	if _dying or rules.hit_count <= settings.hit_count:
		return false
	settings = rules
	_left = settings.body_burn_time
	_since = GROW_TIME                       # sönmeden yeniden parlar
	_ticks.clear()
	for i in range(1, settings.hit_count - _dealt + 1):
		_ticks.append(settings.hit_interval * i)
	return true


func _hurt() -> void:
	_dealt += 1
	for at: Vector2 in points:
		for i in 3:
			_embers.emit(to_global(at) + Vector2(randf_range(-3.0, 3.0), -2.0), Vector2(randf_range(-40.0, 40.0), randf_range(-70.0, -20.0)), randf_range(0.25, 0.55))
	enemy.take_burn(settings.hit_damage)


func _physics_process(delta: float) -> void:
	if delta <= 0.0:
		return
	_since += delta
	_left -= delta
	_sounding -= delta
	var due := 0
	for i in _ticks.size():
		_ticks[i] -= delta
		due += int(_ticks[i] <= 0.0)
	_ticks = _ticks.filter(func(left: float) -> bool: return left > 0.0)
	for i in due:
		_hurt()
	if enemy.dead and not _dying:            # külüyle birlikte söner
		_dying = true
		_ticks.clear()
		_left = settings.body_fade_time if _left > 0.0 or due > 0 else 0.0
	if _left <= 0.0 and _ticks.is_empty() and _embers.count() == 0 and _sounding <= 0.0:
		queue_free()


func _process(delta: float) -> void:
	_place(delta)


# ---------------- Alevlerin yeri ----------------

func _place(delta: float) -> void:
	var spots := _spots()
	if _dying and spots.is_empty():          # ölüm resmine geçti: alev son yerinde söner
		spots = points
	if points.is_empty():
		points = spots.duplicate()
		_read_kinds()
	power = clampf(_left / settings.body_fade_time, 0.0, 1.0) * clampf(_since / GROW_TIME, 0.0, 1.0)
	power *= lerpf(settings.body_burst, 1.0, smoothstep(settings.body_burst_time, settings.body_burst_time + BURST_REST, _since))
	for i in points.size():
		var shown := i < spots.size() and spots[i] != Vector2.ZERO
		if shown:
			var near := points[i].distance_to(spots[i]) < LEAP
			points[i] = points[i].lerp(spots[i], 1.0 - exp(-FOLLOW * delta)) if near else spots[i]
		if _flames.has(i):
			_flames[i].position = points[i] + Vector2(-CELL * CELLS / 2.0, SINK)
			for cell in CELLS:
				_flames[i].powers[cell] = power * SHAPE[cell] if shown else 0.0
	_place_mane(delta)


## Yelenin tabanı sırt noktalarından geçer; iki ucu alçalır
func _place_mane(delta: float) -> void:
	var line: Array[Vector3] = []            # x, y, boy payı
	for i in points.size():
		if _mane[i] and points[i] != Vector2.ZERO:
			line.append(Vector3(points[i].x, points[i].y, _sizes[i]))
	line.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.x < b.x)
	for cell in FireWall.CELLS:
		var x := _wall.position.x + (cell + 0.5) * MANE_CELL
		var share := 0.0
		if not line.is_empty():
			var at := 0
			while at < line.size() - 2 and x > line[at + 1].x:
				at += 1
			var here := line[at]
			if line.size() > 1:
				var next := line[at + 1]
				here = here.lerp(next, clampf((x - here.x) / maxf(next.x - here.x, 0.01), 0.0, 1.0))
			share = here.z * smoothstep(0.0, 1.0, (minf(x - line[0].x, line[-1].x - x) + MANE_OUT) / MANE_EDGE)
			_wall.bases[cell] = here.y + MANE_SINK
		_wall.powers[cell] = power * share
	_wall.lean = lerpf(_wall.lean, clampf(-enemy.velocity.x / LEAN_SPEED, -0.8, 0.8), 1.0 - exp(-9.0 * delta))
	_wall.shades[0] = FireWall.shade_of(enemy.hurtbox, _wall, 1.0)


## Gövde noktaları, düşmanın ayağına göre
func _spots() -> PackedVector2Array:
	for sprite: Sprite2D in _bodies:
		if sprite.is_visible_in_tree() and settings.body_spots.knows(sprite):
			_turn(signf(sprite.global_transform.x.x))
			var spots := settings.body_spots.of(sprite)
			for i in spots.size():
				if spots[i] != Vector2.ZERO:
					spots[i] = to_local(sprite.to_global(spots[i]))
			return spots
	return _box_spots() if _bodies.is_empty() else PackedVector2Array()


func _turn(side: float) -> void:
	if _side != 0.0 and side != _side:
		for i in points.size():
			points[i].x = -points[i].x
		_wall.lean = -_wall.lean
	_side = side


func _box_spots() -> PackedVector2Array:
	var box := enemy.hurtbox.get_node(^"CollisionShape2D") as CollisionShape2D
	var size := (box.shape as RectangleShape2D).size
	var foot := enemy.hurtbox.position + box.position + Vector2(0.0, size.y / 2.0)
	var spots: PackedVector2Array = []
	for spot: Vector2 in BOX_SPOTS:
		spots.append(foot + Vector2(spot.x * size.x / 2.0, -spot.y * size.y))
	return spots


## Hangi nokta yelenin, hangisi gövdenin önündeki küçük alevin: resimli düşmanın bütün sayfalarında aynı
func _read_kinds() -> void:
	var sheet := "" if _bodies.is_empty() else _bodies[0].texture.resource_path
	for i in points.size():
		_mane.append(settings.body_spots.mane[sheet][i] == 1 if sheet else i < BOX_MANE)
		_sizes.append(settings.body_spots.sizes[sheet][i] if sheet else BOX_SIZE)
		if _mane[i]:
			continue
		var flames := FlameRow.new()
		flames.cell_size = CELL
		flames.height = HEIGHT * _sizes[i]
		flames.tongue_width = 1.9
		flames.tallest = settings.body_burst * flames.height
		flames.bed = 0.0
		add_child(flames)
		_flames[i] = flames
