class_name IronCache
extends Node2D
## Odaya konan demir ödülü (demir kapısının ardı, Sapma Odası, mezarın içi): kılıçla vurulur, kırılır, demiri saçılır.
## Saçılan demir toplanınca kayda yazılır (IronDrop). Oda yeniden kurulunca yığın da yeniden gelir: koşu başına bir kez.
## Şimdilik kutu; resmi ve sesi sonra gelir. LDtk'te varlık adı IronCache, alanı Amount.

signal broke(cache: IronCache)

const HURT_LAYER := 4                        ## Oyuncunun kılıcının aradığı katman (Hurtbox)
const INK := Color(0.13, 0.11, 0.12)
const CRATE := Color(0.33, 0.3, 0.33)
const IRON := Color(0.66, 0.67, 0.72)
const GLINT := Color(1.0, 0.96, 0.86)

@export var rules: FiresideRules
@export var drop_scene: PackedScene
@export var amount: int = 0                  ## Verdiği demir; 0 ise FiresideRules.cache_iron
@export var size: Vector2 = Vector2(18.0, 20.0)   ## Kutunun eni ve boyu; ayağı düğümün yerinde

var is_whole: bool = true
var _age: float = 0.0
var _dice := RandomNumberGenerator.new()     ## Kendi zarı: oyunun rastgeleliğini kaydırmaz


func _ready() -> void:
	_dice.randomize()
	var hurtbox := Hurtbox.new()
	hurtbox.name = "Hurtbox"
	hurtbox.collision_layer = HURT_LAYER
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	hurtbox.position = Vector2(0.0, -size.y * 0.5)
	var shape := CollisionShape2D.new()
	shape.name = "CollisionShape2D"
	var box := RectangleShape2D.new()
	box.size = size
	shape.shape = box
	hurtbox.add_child(shape)
	add_child(hurtbox)
	hurtbox.hit_received.connect(_on_hit)


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()


func iron() -> int:
	return amount if amount > 0 else rules.cache_iron


func _on_hit(hit: HitData) -> void:
	if not is_whole:
		return
	is_whole = false
	($Hurtbox as Hurtbox).active = false
	for index: int in iron():
		var drop := drop_scene.instantiate() as IronDrop
		drop.position = position + Vector2(0.0, -size.y)
		# Vuruşun gittiği yana, yukarı doğru saçılır
		drop.velocity = Vector2(hit.direction * _dice.randf_range(0.2, 1.0) * rules.iron_throw.x, -_dice.randf_range(0.6, 1.0) * rules.iron_throw.y)
		get_parent().add_child.call_deferred(drop)
	broke.emit(self)


func _draw() -> void:
	var box := Rect2(Vector2(-size.x * 0.5, -size.y), size)
	if not is_whole:                         # kırık: yalnız tabanı kalır
		draw_rect(Rect2(box.position + Vector2(0.0, size.y - 3.0), Vector2(size.x, 3.0)).grow(1.0), INK)
		draw_rect(Rect2(box.position + Vector2(0.0, size.y - 3.0), Vector2(size.x, 3.0)), CRATE.darkened(0.3))
		return
	draw_rect(box.grow(1.0), INK)
	draw_rect(box, CRATE)
	var bar := Vector2(6.0, 3.0)
	for index: int in mini(iron(), 4):       # üstünde külçeler: ne verdiği görünür
		var at := box.position + Vector2(2.0 + (index % 2) * 8.0, 2.0 + (index / 2) * 5.0)
		draw_rect(Rect2(at, bar), IRON)
		draw_rect(Rect2(at + Vector2(1.0, 0.0), Vector2(3.0, 1.0)), Color(GLINT, 0.35 + 0.35 * sin(_age * 5.0 + index)))
