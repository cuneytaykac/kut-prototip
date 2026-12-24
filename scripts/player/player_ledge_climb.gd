class_name PlayerLedgeClimb
extends Node
## Elin yetiştiği köşeye asılıp üstüne çıkma: duvar, blok, asılı ya da tek yönlü platform. Ayrı tuşu ve asılı beklemesi yok.
## Oda tasarlayan bir şey işaretlemez; tutunulmaması gereken yüzeyin gövdesi NO_LEDGE_GROUP grubuna eklenir.
## Gövde önce yukarı, sonra içeri taşınır: hiçbir an engelin içine girmez, darbe yarıda kesse de sıkışmaz.
## Hareketin yolculuğu karelerin içinde çizilidir; görsel bu yüzden varış noktasına sabitlenir (visual_position).
## Hareketli platform henüz yok: corner, target ve _start dünya konumudur. Gerekirse _corner_at'in bulduğu gövdeye göre
## tutulup process içinde dünyaya çevrilir; başka yer değişmez.

signal grabbed(corner: Vector2)             ## Eller kenarda
signal arrived(foot: Vector2)               ## Ayaklar üstte

const NO_LEDGE_GROUP := &"no_ledge"         ## Bu gruptaki gövdeye tutunulmaz
const SKIN := 0.5                           ## Yoklama payı (birim)
const SETTLE_SPEED := 30.0                  ## Varınca zemine oturtan küçük hız

@export var ledge_climb_enabled: bool = true ## KAPAT: tutunma hiç olmaz, hareket eskisiyle aynı
@export var settings: LedgeClimbSettings    ## Bütün sayılar (data/player_ledge.tres)

var side: float = 1.0                       ## Köşe hangi yanda (1 sağ, -1 sol)
var corner: Vector2
var target: Vector2                         ## Bitişte ayağın yeri
var _start: Vector2
var _elapsed: float = 0.0
var _safe_left: float = 0.0                 ## Darbe işlemeyen sürenin kalanı (settings.is_safe)


func _physics_process(delta: float) -> void:
	_safe_left -= delta


## Koşullar tutuyorsa köşeyi bulur ve çıkışı başlatır. rise_left: gövde daha ne kadar yükselecek; aşacağı köşeye tutunmaz
func try_start(body: CharacterBody2D, shape: CollisionShape2D, dir: float, facing: float, rise_left: float) -> bool:
	if not ledge_climb_enabled:
		return false
	var toward := signf(dir)
	if toward == 0.0 and absf(body.velocity.x) >= settings.min_drift_speed and signf(body.velocity.x) == facing:
		toward = facing
	if toward == 0.0 or not _find_ledge(body, shape, toward, rise_left):
		return false
	_start = body.global_position
	_elapsed = 0.0
	_keep_safe()
	body.velocity = Vector2.ZERO
	return true


## Çıkış karesini işler; bittiyse true döner
func process(body: CharacterBody2D, delta: float) -> bool:
	var before := _elapsed
	_elapsed += delta
	_keep_safe()
	body.velocity = Vector2.ZERO
	if before < settings.grab_time and _elapsed >= settings.grab_time:
		grabbed.emit(corner)
	var moved := clampf(_elapsed / settings.body_time, 0.0, 1.0)
	body.global_position = Vector2(
			lerpf(_start.x, target.x, smoothstep(settings.rise_share, 1.0, moved)),
			lerpf(_start.y, target.y, smoothstep(0.0, settings.rise_share, moved)))
	if moved >= 1.0:
		body.velocity.y = SETTLE_SPEED
		body.move_and_slide()
		if before < settings.body_time:
			arrived.emit(target)
	return _elapsed >= settings.climb_time - 0.001


func accepts_input() -> bool:
	return _elapsed >= settings.input_time


func is_protected() -> bool:
	return _safe_left > 0.0


func _keep_safe() -> void:
	if settings.is_safe:
		_safe_left = settings.safe_after


## Klibin kökü varış noktasında durur; yalnız ilk karede oyuncunun yerinden oraya kayar
func visual_position() -> Vector2:
	var pose := settings.first_pose
	var jump := _start - (corner + Vector2(pose.x * side, pose.y))
	return target + jump * (1.0 - clampf(_elapsed / settings.blend_time, 0.0, 1.0))


# ---------------- Köşe arama ----------------

func _find_ledge(body: CharacterBody2D, shape: CollisionShape2D, toward: float, rise_left: float) -> bool:
	var foot := body.global_position
	var half := (shape.shape as RectangleShape2D).size.x / 2.0
	# El aralığı aşağıdan yukarı yoklanır: yüzü ince olan platform da bir ışına denk gelir
	var height := settings.min_height - SKIN
	while height < settings.max_height:
		var edge := _corner_at(body, foot.y - height, toward, half)
		if is_finite(edge.x) and foot.y - edge.y > rise_left and _can_climb(body, shape, edge, toward, half):
			side = toward
			corner = edge
			target = edge + Vector2(settings.stand_inset * toward, 0.0)
			return true
		height += settings.min_thickness
	return false


## O yükseklikteki dik yüzün üst köşesi; tutunulacak köşe yoksa Vector2.INF.
## Işın gövdenin ortasından çıkar: ortası platformun altında ya da içindeyken (içinden geçerken) yüz görülmez, tutunulmaz
func _corner_at(body: CharacterBody2D, y: float, toward: float, half: float) -> Vector2:
	var foot := body.global_position
	var face := _ray(body, Vector2(foot.x, y), Vector2(foot.x + toward * (half + settings.reach), y))
	if face.is_empty() or (face.normal as Vector2).x * toward > -0.99 or _is_closed(face):
		return Vector2.INF
	var wall := (face.position as Vector2).x
	var top := _ray(body, Vector2(wall + toward, foot.y - settings.max_height), Vector2(wall + toward, foot.y - settings.min_height + SKIN))
	if top.is_empty() or (top.normal as Vector2).y > -0.99 or _is_closed(top):
		return Vector2.INF
	return Vector2(wall, (top.position as Vector2).y)


## Zıplayarak çıkılamıyor, üstünde basacak zemin var, yol ve varış yeri gövdeye açık
func _can_climb(body: CharacterBody2D, shape: CollisionShape2D, edge: Vector2, toward: float, half: float) -> bool:
	var foot := body.global_position
	for x: float in [foot.x - half + SKIN, foot.x + half - SKIN]:
		if not _ray(body, Vector2(x, foot.y - SKIN), Vector2(x, edge.y + settings.min_drop - SKIN)).is_empty():
			return false
	var stand := edge + Vector2(settings.stand_inset * toward, 0.0)
	var under := stand + Vector2(SKIN * toward, 0.0)
	return not _ray(body, under + Vector2.UP * SKIN, under + Vector2.DOWN * SKIN).is_empty() \
			and _fits(body, shape, Vector2(foot.x, edge.y), foot.y - edge.y) and _fits(body, shape, stand)


func _is_closed(hit: Dictionary) -> bool:
	return (hit.collider as Node).is_in_group(NO_LEDGE_GROUP)


func _ray(body: CharacterBody2D, from: Vector2, to: Vector2) -> Dictionary:
	var query := PhysicsRayQueryParameters2D.create(from, to, body.collision_mask, [body.get_rid()])
	return body.get_world_2d().direct_space_state.intersect_ray(query)


## Ayak foot'tayken gövdeye yer var mı; below: altındaki bu kadar yol da boş olmalı. Tek yönlü platform yolu kapatmaz
func _fits(body: CharacterBody2D, shape: CollisionShape2D, foot: Vector2, below: float = 0.0) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	var box := RectangleShape2D.new()
	box.size = (shape.shape as RectangleShape2D).size + Vector2(0.0, below) - Vector2.ONE * SKIN
	query.shape = box
	query.transform = Transform2D(0.0, foot + shape.position + Vector2(0.0, below / 2.0 - SKIN))
	query.collision_mask = body.collision_mask
	query.exclude = [body.get_rid()]
	return not body.get_world_2d().direct_space_state.intersect_shape(query).any(_blocks)


func _blocks(hit: Dictionary) -> bool:
	var solid := hit.collider as CollisionObject2D
	return solid == null or not solid.is_shape_owner_one_way_collision_enabled(solid.shape_find_owner(hit.shape))
