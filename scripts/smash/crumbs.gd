class_name Crumbs
extends Node2D
## Taş kırıntısı ve kül: resmin kendi renginde, karakterin pikseli kadar ince taneler. Kırıntı düşer, seker, yatar;
## kül savrulur, havada süzülüp söner. Yalnız görüntü. Dünyada durur (top_level), oyunun saatiyle yürür.

const FINEST := 0.25                         ## En ince tanenin boyu (birim): kül
const GRAVITY := 640.0
const BOUNCE := 0.32
const SLIDE := 0.5                           ## Sekince kalan yatay hız
const REST_SPEED := 40.0
const ASH_DRAG := 5.0
const ASH_DRIFT := Vector2(9, 7)             ## Hızı bitince külün süzülüşü: rüzgâr dağa doğru
const WANE := 0.35                           ## Ömrün son bu kadarında ufalır
const SHADE := 0.4                           ## İri tanenin alt sırası bu kadar koyu
const COLORS := 48                           ## Bir resimden okunan renk sayısı
const DARKEST := 0.27                        ## Resmin kenar çizgisi kadar koyu renk alınmaz

var most: int = 120                          ## Aynı anda en çok tane; yer yoksa en eskisi gider
var ground: RoomGround                       ## Boşsa çıktığı yerin zemini her yana sürer
var _grains: Array[Grain] = []
var _dice := RandomNumberGenerator.new()     ## Kendi zarı: oyunun rastgeleliğini kaydırmaz

static var _known: Dictionary[String, PackedColorArray] = {}     ## Resmin renkleri bir kez okunur


class Grain:
	var position: Vector2
	var velocity: Vector2
	var floor_y: float
	var size: float
	var is_flat: bool                        ## Eni boyundan bir piksel uzun
	var is_ash: bool
	var is_resting: bool = false
	var age: float = 0.0
	var lifetime: float
	var color: Color


func _ready() -> void:
	top_level = true


## Resmin dolu yerlerinden rastgele alınmış renkler
static func colors_of(texture: Texture2D) -> PackedColorArray:
	if _known.has(texture.resource_path):
		return _known[texture.resource_path]
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	var dice := RandomNumberGenerator.new()
	dice.seed = 1
	var colors := PackedColorArray()
	for i in COLORS * 40:
		var color := image.get_pixel(dice.randi() % image.get_width(), dice.randi() % image.get_height())
		if color.a > 0.9 and color.v > DARKEST:
			colors.append(color)
		if colors.size() == COLORS:
			break
	_known[texture.resource_path] = colors
	return colors


func count() -> int:
	return _grains.size()


func clear() -> void:
	_grains.clear()
	queue_redraw()


## area: tanelerin çıktığı yer, alt kenarı zemin. direction 0: ortadan iki yana; -1 / 1: çoğu o yana. spots: verilirse yalnız bu noktalardan
func burst(spec: CrumbBurst, area: Rect2, direction: float, colors: PackedColorArray, spots: PackedVector2Array = []) -> void:
	for i in spec.crumbs + spec.ash:
		var grain := Grain.new()
		grain.is_ash = i >= spec.crumbs
		grain.position = area.position + Vector2(_dice.randf(), _dice.randf()) * area.size if spots.is_empty() else spots[_dice.randi() % spots.size()]
		var side := direction if direction != 0.0 else signf(grain.position.x - area.get_center().x)
		if direction != 0.0 and _dice.randf() < spec.strays:
			side *= -0.5
		grain.velocity = Vector2(side * _dice.randf_range(spec.side_speed.x, spec.side_speed.y), -_dice.randf_range(spec.rise_speed.x, spec.rise_speed.y))
		grain.floor_y = area.end.y
		grain.size = _ash_size(spec) if grain.is_ash else _dice.randf_range(spec.size.x, spec.size.y)
		grain.is_flat = _dice.randf() < 0.6
		grain.lifetime = _dice.randf_range(spec.lifetime.x, spec.lifetime.y)
		grain.color = colors[_dice.randi() % colors.size()]
		_grains.append(grain)
	if _grains.size() > most:
		_grains = _grains.slice(-most)
	queue_redraw()


## İnce kül zar atmaz: eski savruluşlar aynı kalır
func _ash_size(spec: CrumbBurst) -> float:
	return spec.ash_size.x if spec.ash_size.x == spec.ash_size.y else _dice.randf_range(spec.ash_size.x, spec.ash_size.y)


func _process(delta: float) -> void:
	if _grains.is_empty():
		return
	for grain: Grain in _grains:
		grain.age += delta
		if grain.is_ash:
			_drift(grain, delta)
		elif not grain.is_resting:
			_fall(grain, delta)
	_grains = _grains.filter(func(grain: Grain) -> bool: return grain.age < grain.lifetime)
	queue_redraw()


func _drift(grain: Grain, delta: float) -> void:
	grain.velocity = ASH_DRIFT + (grain.velocity - ASH_DRIFT) * exp(-ASH_DRAG * delta)
	grain.position += grain.velocity * delta


func _fall(grain: Grain, delta: float) -> void:
	grain.velocity.y += GRAVITY * delta
	var before := grain.position
	grain.position += grain.velocity * delta
	if grain.velocity.y <= 0.0:
		return
	var floor_y := ground.below(Vector2(grain.position.x, before.y)) if ground else grain.floor_y
	if grain.position.y < floor_y:
		return
	grain.position.y = floor_y
	grain.is_resting = grain.velocity.y < REST_SPEED
	grain.velocity = Vector2(grain.velocity.x * SLIDE, -grain.velocity.y * BOUNCE)


func _draw() -> void:
	var unit := PixelGrid.fit(self, FINEST)
	for grain: Grain in _grains:
		var left := 1.0 - grain.age / grain.lifetime
		var wide := maxi(roundi(grain.size * minf(left / WANE, 1.0) / unit), 1)
		var tall := wide - 1 if grain.is_flat and wide > 1 else wide
		var corner := (grain.position / unit).round() - Vector2(wide / 2, tall)
		if tall == 1:
			draw_rect(Rect2(corner * unit, Vector2(wide, 1) * unit), grain.color)
			continue
		var notch := 1 if wide > 2 else 0     # iri tane tam kare değil: üstünün bir köşesi eksik
		draw_rect(Rect2((corner + Vector2(notch if grain.is_flat else 0, 0)) * unit, Vector2(wide - notch, tall - 1) * unit), grain.color)
		draw_rect(Rect2((corner + Vector2(0, tall - 1)) * unit, Vector2(wide, 1) * unit), grain.color.darkened(SHADE))
