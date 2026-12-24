class_name AshDissolve
extends Node2D
## Bir figürü küle çevirip dağıtır: resim öbek öbek aşınır, aşınan yerden figürün kendi renginde ince tanecikler
## savrulup yere iner, kısa süre alçak bir yığın olarak kalıp söner. Sahibini tanımaz; hazır bir Sprite2D ve zemin
## yüksekliği verilir. Çözülürken figür aşağı çöker: ayağı gitmiş gövde havada asılı kalmasın.

signal began                                 ## Küle dönmeye başladı

const SHADER := preload("res://assets/effects/ash_dissolve.gdshader")
const NOISE_SIZE := 256                      ## Gürültü dokusunun kenarı (piksel)
const NOISE_PIXEL := 0.25                    ## Gürültünün bir pikseli (birim): öbek, parça boyundan bağımsız kalır

@export var dissolve_time: float = 0.6       ## İlk parçadan son parçaya (sn)
@export var linger_time: float = 0.45        ## Son parçadan sonra külün yerde kalıp sönmesi (sn)
@export var from_top: bool = false           ## Kapalı: ayaktan başa. Açık: baştan ayağa (çökme olmaz)
@export_range(0.0, 1.0) var sink: float = 0.75       ## Boyunun ne kadarı kadar çöker; 0: hiç. Zemine değen parça kül olur, yere gömülmez
@export_range(0.0, 0.9) var roughness: float = 0.35  ## Sınırın düzensizliği; 0: düz çizgi
@export_range(0.2, 3.0) var ease_in: float = 1.25    ## 1: düzgün hız; büyüdükçe yavaş başlar, hızlanır
@export var cell_size: float = 0.25          ## Parçanın boyu (birim; 0.25: 1080p'de 1 piksel). 0.25'in katı olmalı
@export var clump_size: float = 4.0          ## Birlikte aşınan öbeğin yaklaşık boyu (birim)

@export_group("Kül")
@export var max_grains: int = 1400           ## Bir ölümdeki tanecik sayısı: figürün büyüklüğünden bağımsız üst sınır
@export var grain_size: float = 0.75         ## En iri tanecik (birim); en incesi bir parça
@export var ash_color: Color = Color(0.97, 0.97, 1.0)
@export_range(0.0, 1.0) var ash_lift: float = 0.24       ## Külün en koyu tonu; ışık-gölge bunun üstüne biner
@export_range(0.0, 1.0) var ash_contrast: float = 0.75
@export_range(0.0, 1.0) var grain_fade: float = 0.6  ## Tanecik figürün renginden küle ne kadar döner
@export var side_speed: float = 16.0         ## İki yana en yüksek savrulma (birim/sn)
@export var wind: float = 16.0               ## Vuruşun yönüne eklenen savrulma
@export var rise_speed: float = 24.0         ## Yukarı en yüksek savrulma
@export var gravity: float = 190.0
@export var pile_height: float = 2.0         ## Yığının ortadaki en yüksek yeri (birim); kenarlara incelir

static var _shapes: Dictionary[String, Shape] = {}       ## Kareler bir kez okunur
static var _noises: Dictionary[float, Image] = {}        ## Öbek boyu → gürültü

var _sprite: Sprite2D
var _sprite_material: Material
var _material: ShaderMaterial
var _shape: Shape
var _shift: Vector2i
var _elapsed: float = -1.0                   ## Eksi: çalışmıyor
var _ground: float = 0.0
var _direction: float = 0.0
var _scale: float = 1.0                      ## Bir kaynak pikseli kaç birim
var _sources: Array[Source] = []             ## Taneciklerin çıkacağı parçalar, silinme sırasıyla
var _next: int = 0
var _grains: Array[Grain] = []
var _pile: Dictionary[int, float] = {}       ## Sütun → külün yüksekliği (birim)


## Bir karenin dolu parçaları
class Shape:
	var image: Image
	var part: int                        ## Parçanın boyu (kaynak pikseli)
	var columns: int
	var cells: PackedInt32Array = []
	var top: int
	var bottom: int
	var left: int
	var right: int


class Source:
	var at: float                        ## Silinme anı (0–1)
	var position: Vector2                ## Sprite'ın kendi ölçüsünde orta nokta
	var color: Color


class Grain:
	var position: Vector2                ## Alt kenarının ortası
	var velocity: Vector2
	var resting: bool = false
	var ends: float
	var color: Color
	var size: float


func _ready() -> void:
	top_level = true


func length() -> float:
	return dissolve_time + linger_time


func is_playing() -> bool:
	return _elapsed >= 0.0


## Figür de kül de kalmadı
func is_finished() -> bool:
	return _elapsed >= dissolve_time and _next == _sources.size() and _grains.is_empty()


func grain_count() -> int:
	return _grains.size()


## Karenin şeklini ve gürültüyü önceden hazırlar; ilk ölümde takılma olmasın
func prepare(sprite: Sprite2D, frame: int) -> void:
	_read_shape(sprite, frame)
	_read_noise()


## Figürün o anki karesi, tek resim olarak
func picture(sprite: Sprite2D) -> Image:
	return _read_shape(sprite, sprite.frame).image


## ground: zeminin dünya y'si; direction: vuruşun yönü (0: yönsüz)
func play(sprite: Sprite2D, ground: float, direction: float) -> void:
	reset()
	_sprite = sprite
	_sprite_material = sprite.material
	_ground = ground
	_direction = direction
	_scale = absf(sprite.global_scale.y)
	_shape = _read_shape(sprite, sprite.frame)
	_shift = Vector2i(randi() % NOISE_SIZE, randi() % NOISE_SIZE)
	_elapsed = 0.0
	_pick_sources()
	_material = _build_material()
	sprite.material = _material
	began.emit()


## Figürü eski hâline döndürür, külü siler
func reset() -> void:
	if _sprite:
		_sprite.material = _sprite_material
		_sprite = null
	_elapsed = -1.0
	_next = 0
	_sources.clear()
	_grains.clear()
	_pile.clear()
	queue_redraw()


func _process(delta: float) -> void:
	if _elapsed < 0.0 or _elapsed > length():
		return
	_elapsed += delta
	var progress := pow(minf(_elapsed / dissolve_time, 1.0), ease_in)
	var lowered := 0.0
	if not from_top:
		lowered = sink * (_shape.bottom - _shape.top + 1) * _shape.part * progress
		lowered = snappedf(lowered, PixelGrid.fit(self, NOISE_PIXEL) / _scale)
	_material.set_shader_parameter(&"progress", progress)
	_material.set_shader_parameter(&"sink", lowered)
	while _next < _sources.size() and _sources[_next].at <= progress:
		_grains.append(_release(_sources[_next], lowered))
		_next += 1
	for grain: Grain in _grains:
		if not grain.resting:
			_fall(grain, delta)
	_grains = _grains.filter(func(grain: Grain) -> bool: return _elapsed < grain.ends)
	queue_redraw()


func _release(source: Source, lowered: float) -> Grain:
	var from := _sprite.to_global(source.position + Vector2(0.0, lowered))
	var grain := Grain.new()
	grain.position = Vector2(from.x, minf(from.y, _ground))
	grain.velocity = Vector2(randf_range(-1.0, 1.0) * side_speed + _direction * randf() * wind, -randf() * rise_speed)
	grain.ends = length()
	grain.color = source.color
	# İnceler çoğunlukta
	grain.size = cell_size * (1 + int(pow(randf(), 2.0) * roundf(grain_size / cell_size)))
	return grain


func _fall(grain: Grain, delta: float) -> void:
	grain.velocity.y += gravity * delta
	grain.position += grain.velocity * delta
	if grain.position.y < _ground - pile_height:
		return
	var column := roundi((grain.position.x - grain.size / 2.0) / cell_size)
	var width := roundi(grain.size / cell_size)
	var base := 0.0
	for i in width:
		base = maxf(base, _pile.get(column + i, 0.0))
	if grain.position.y < _ground - base:
		return
	if base + grain.size > _pile_limit(grain.position.x):
		if base > 0.0 or grain.size > cell_size:
			grain.ends = 0.0                 # yığın burada dolu
			return
	for i in width:
		_pile[column + i] = base + grain.size
	grain.position = Vector2(column * cell_size + grain.size / 2.0, _ground - base)
	grain.resting = true
	# Yığın üstten ve kenardan erir
	var height := base / maxf(pile_height, cell_size)
	grain.ends = dissolve_time + linger_time * clampf(randf_range(0.65, 1.0) - 0.35 * height, 0.35, 1.0)


## Yığının bu x'te çıkabileceği yükseklik: ortada tam, kenarlara doğru düzensizce incelir
func _pile_limit(x: float) -> float:
	var left := _sprite.to_global(_sprite.offset + Vector2(_shape.left * _shape.part, 0.0)).x
	var right := _sprite.to_global(_sprite.offset + Vector2((_shape.right + 1) * _shape.part, 0.0)).x
	var from_middle := absf(x - (left + right) / 2.0) / (absf(right - left) / 2.0)
	var bumps := _read_noise().get_pixel(posmod(roundi(x / NOISE_PIXEL) + _shift.x, NOISE_SIZE), _shift.y).r
	return pile_height * maxf(1.0 - from_middle * from_middle, 0.0) * lerpf(0.7, 1.15, bumps)


func _draw() -> void:
	var unit := PixelGrid.fit(self, cell_size)
	for grain: Grain in _grains:
		var size := maxf(roundf(grain.size / unit), 1.0) * unit
		var corner := grain.position - Vector2(size / 2.0, size)
		corner.x = roundf(corner.x / unit) * unit
		if not grain.resting:
			corner.y = roundf(corner.y / unit) * unit
		draw_rect(Rect2(corner, Vector2.ONE * size), grain.color)


## Taneciklerin çıkacağı parçaları seçer. Bütün parçaları gezmez: süre figürün değil tanecik sayısının büyüklüğünde
func _pick_sources() -> void:
	var count := mini(max_grains, _shape.cells.size())
	for i in count:
		# Her dilimden bir parça: rastgele ama her yere dağılmış
		var index := _shape.cells[int((i + randf()) * _shape.cells.size() / count)]
		var cell := Vector2i(index % _shape.columns, index / _shape.columns)
		var middle := cell * _shape.part + Vector2i.ONE * (_shape.part / 2)
		var source := Source.new()
		source.at = _vanish_at(cell)
		source.position = _sprite.offset + Vector2(middle)
		source.color = _burn(_shape.image.get_pixelv(middle))
		_sources.append(source)
	_sources.sort_custom(func(a: Source, b: Source) -> bool: return a.at < b.at)


## Parçanın silinme anı (0–1); gölgelendiricideki `vanish_at` ile aynı
func _vanish_at(cell: Vector2i) -> float:
	var rank := float(cell.y - _shape.top if from_top else _shape.bottom - cell.y) / (_shape.bottom - _shape.top + 1)
	var place := (cell * _noise_step() + _shift) % NOISE_SIZE
	var at := lerpf(rank, _read_noise().get_pixelv(place).r, roughness)
	return at if from_top or sink <= 0.0 else minf(at, rank / sink)   # rank / sink: zemine indiği an


func _noise_step() -> int:
	return maxi(roundi(cell_size / NOISE_PIXEL), 1)


## Figürün rengi küle doğru solar, kendi açıklığı kalır
func _burn(from: Color) -> Color:
	var light := from.get_luminance() * ash_contrast + ash_lift
	var burnt := Color(ash_color.r * light, ash_color.g * light, ash_color.b * light)
	return Color(from.lerp(burnt, grain_fade), 1.0)


func _build_material() -> ShaderMaterial:
	var frames := Vector2(_sprite.hframes, _sprite.vframes)
	var corner := Vector2(_sprite.frame_coords) / frames
	var material := ShaderMaterial.new()
	material.shader = SHADER
	for entry: Array in [
		[&"noise", ImageTexture.create_from_image(_read_noise())], [&"noise_shift", _shift], [&"noise_step", _noise_step()],
		[&"region", Vector4(corner.x, corner.y, 1.0 / frames.x, 1.0 / frames.y)], [&"region_size", Vector2(_shape.image.get_size())],
		[&"cell", float(_shape.part)], [&"rows", Vector2(_shape.top, _shape.bottom)], [&"from_top", from_top],
		[&"roughness", roughness], [&"sink_share", sink], [&"ash", ash_color], [&"ash_lift", ash_lift], [&"ash_contrast", ash_contrast],
	]:
		material.set_shader_parameter(entry[0], entry[1])
	var worn := _sprite_material as ShaderMaterial
	if worn and worn.get_shader_parameter(&"cap_bone") != null:                  # ölürken börkün rengi atlamasın
		material.set_shader_parameter(&"cap_bone", worn.get_shader_parameter(&"cap_bone"))
	return material


func _read_shape(sprite: Sprite2D, frame: int) -> Shape:
	var part := maxi(roundi(cell_size / absf(sprite.global_scale.y)), 1)
	var key := "%s|%d|%d" % [sprite.texture.resource_path, frame, part]
	if _shapes.has(key):
		return _shapes[key]
	var size := Vector2i(sprite.texture.get_width() / sprite.hframes, sprite.texture.get_height() / sprite.vframes)
	var shape := Shape.new()
	shape.image = sprite.texture.get_image().get_region(Rect2i(Vector2i(frame % sprite.hframes, frame / sprite.hframes) * size, size))
	shape.part = part
	shape.columns = size.x / part
	var used := shape.image.get_used_rect()
	shape.left = used.position.x / part
	shape.top = used.position.y / part
	shape.right = mini((used.end.x - 1) / part, shape.columns - 1)
	shape.bottom = mini((used.end.y - 1) / part, size.y / part - 1)
	for y in range(shape.top, shape.bottom + 1):
		for x in range(shape.left, shape.right + 1):
			if shape.image.get_pixel(x * part + part / 2, y * part + part / 2).a > 0.5:
				shape.cells.append(y * shape.columns + x)
	_shapes[key] = shape
	return shape


func _read_noise() -> Image:
	if not _noises.has(clump_size):
		var noise := FastNoiseLite.new()
		noise.frequency = NOISE_PIXEL / clump_size
		noise.fractal_octaves = 3                # kaba öbek + ince aşınma
		_noises[clump_size] = noise.get_seamless_image(NOISE_SIZE, NOISE_SIZE)
	return _noises[clump_size]
