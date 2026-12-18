class_name PlayerLedgeClimb
extends Node
## Engelin üst köşesine tutunup üstüne çıkma: ayrı tuşu ve asılı beklemesi yok, koşullar tutunca kendiliğinden başlar.
## Gövde önce yukarı, sonra içeri taşınır: hiçbir an engelin içine girmez, darbe yarıda kesse de sıkışmaz.
## Hareketin yolculuğu karelerin içinde çizilidir; görsel bu yüzden varış noktasına sabitlenir (visual_position).

signal grabbed(corner: Vector2)             ## Eller kenarda
signal arrived(foot: Vector2)               ## Ayaklar üstte

const FACE_STEP := 8.0                      ## Dik yüz bu aralıklarla yoklanır (birim)
const SKIN := 0.5                           ## Yoklama payı (birim)
const SETTLE_SPEED := 30.0                  ## Varınca zemine oturtan küçük hız

@export var ledge_climb_enabled: bool = true ## KAPAT: tutunma hiç olmaz, hareket eskisiyle aynı

@export_group("Koşullar")
@export var min_height: float = 10.0        ## Köşe ayaktan en az bu kadar yukarıda (birim)
@export var max_height: float = 22.0        ## Köşe ayaktan en çok bu kadar yukarıda
@export var reach: float = 3.0              ## Gövdenin önü ile engel arasındaki en büyük boşluk
@export var max_rise_speed: float = 60.0    ## Bundan hızlı yükselirken tutunmaz (birim/sn)
@export var min_drift_speed: float = 20.0   ## Yön tuşu yoksa engele doğru en az bu hızla gidiyor olmalı
@export var min_wall_height: float = 24.0   ## Köşenin altındaki dik yüz en az bu kadar; bacaklar bu kadar aşağı sarkar

@export_group("Süre")
@export var climb_time: float = 0.3         ## Çıkışın tamamı (klibin süresi)
@export var input_time: float = 0.255       ## Yürüme, zıplama ve dash bu andan sonra çıkışı bitirir
@export var grab_time: float = 0.065        ## Ellerin kenara değdiği an (toz)
@export var body_time: float = 0.23         ## Gövdenin üste vardığı an
@export_range(0.1, 0.9) var rise_share: float = 0.6 ## Gövde bu sürenin ne kadarında yükselir; kalanında içeri geçer

@export_group("Çizim")
@export var stand_inset: float = 9.9        ## Bitişte ayağın köşeden içeri uzaklığı; klibin kökü
@export var first_pose: Vector2 = Vector2(-2.5, 15.7) ## İlk karede çizilen gövdenin köşeye göre yeri
@export var blend_time: float = 0.04        ## Oyuncunun yerinden ilk kareye yumuşak geçiş (ilk karenin süresi)

var side: float = 1.0                       ## Engel hangi yanda (1 sağ, -1 sol)
var corner: Vector2
var target: Vector2                         ## Bitişte ayağın yeri
var _start: Vector2
var _elapsed: float = 0.0


## Koşullar tutuyorsa köşeyi bulur ve çıkışı başlatır
func try_start(body: CharacterBody2D, shape: CollisionShape2D, dir: float, facing: float) -> bool:
	if not ledge_climb_enabled or body.velocity.y < -max_rise_speed:
		return false
	var toward := signf(dir)
	if toward == 0.0 and absf(body.velocity.x) >= min_drift_speed and signf(body.velocity.x) == facing:
		toward = facing
	if toward == 0.0 or not _find_ledge(body, shape, toward):
		return false
	_start = body.global_position
	_elapsed = 0.0
	body.velocity = Vector2.ZERO
	return true


## Çıkış karesini işler; bittiyse true döner
func process(body: CharacterBody2D, delta: float) -> bool:
	var before := _elapsed
	_elapsed += delta
	body.velocity = Vector2.ZERO
	if before < grab_time and _elapsed >= grab_time:
		grabbed.emit(corner)
	var moved := clampf(_elapsed / body_time, 0.0, 1.0)
	body.global_position = Vector2(
			lerpf(_start.x, target.x, smoothstep(rise_share, 1.0, moved)),
			lerpf(_start.y, target.y, smoothstep(0.0, rise_share, moved)))
	if moved >= 1.0:
		body.velocity.y = SETTLE_SPEED
		body.move_and_slide()
		if before < body_time:
			arrived.emit(target)
	return _elapsed >= climb_time - 0.001


func accepts_input() -> bool:
	return _elapsed >= input_time


## Klibin kökü varış noktasında durur; yalnız ilk karede oyuncunun yerinden oraya kayar
func visual_position() -> Vector2:
	var jump := _start - (corner + Vector2(first_pose.x * side, first_pose.y))
	return target + jump * (1.0 - clampf(_elapsed / blend_time, 0.0, 1.0))


# ---------------- Köşe arama ----------------

func _find_ledge(body: CharacterBody2D, shape: CollisionShape2D, toward: float) -> bool:
	var foot := body.global_position
	var half := (shape.shape as RectangleShape2D).size.x / 2.0
	var wall := _wall_x(body, foot.y - min_height + SKIN, foot.x, toward, half + reach)
	if is_nan(wall):
		return false
	var top := _ray(body, Vector2(wall + toward, foot.y - max_height), Vector2(wall + toward, foot.y - min_height + SKIN))
	if top.is_empty() or (top.normal as Vector2).y > -0.99:
		return false
	var edge := Vector2(wall, (top.position as Vector2).y)
	# Yüz aşağıya kadar düz ve dik olmalı: ince platformda sarkan bacağın kesik yeri görünür, alçak basamakta yere batar
	var depth := SKIN
	while depth < min_wall_height:
		if not _same_wall(body, edge, depth, toward, half + reach):
			return false
		depth += FACE_STEP
	if not _same_wall(body, edge, min_wall_height - SKIN, toward, half + reach):
		return false
	var stand := edge + Vector2(stand_inset * toward, 0.0)
	# Üstte iki ayağın altı da zemin; gövdeye hem köşenin önünde hem üstünde yer var
	var far := Vector2(stand.x + toward * (half - SKIN), stand.y)
	var under := _ray(body, far + Vector2.UP * SKIN, far + Vector2.DOWN * SKIN)
	if under.is_empty() or not _fits(body, shape, Vector2(foot.x, edge.y)) or not _fits(body, shape, stand):
		return false
	side = toward
	corner = edge
	target = stand
	return true


func _same_wall(body: CharacterBody2D, edge: Vector2, depth: float, toward: float, distance: float) -> bool:
	var wall := _wall_x(body, edge.y + depth, body.global_position.x, toward, distance)
	return not is_nan(wall) and absf(wall - edge.x) < 0.1


## O yükseklikteki dik yüzün x'i; yoksa NAN
func _wall_x(body: CharacterBody2D, y: float, from_x: float, toward: float, distance: float) -> float:
	var hit := _ray(body, Vector2(from_x, y), Vector2(from_x + toward * distance, y))
	if hit.is_empty() or (hit.normal as Vector2).x * toward > -0.99:
		return NAN
	return (hit.position as Vector2).x


## Tek yönlü platforma tutunulmaz: oyuncu zaten içinden geçip üstüne çıkar
func _ray(body: CharacterBody2D, from: Vector2, to: Vector2) -> Dictionary:
	var query := PhysicsRayQueryParameters2D.create(from, to, body.collision_mask, [body.get_rid()])
	var hit := body.get_world_2d().direct_space_state.intersect_ray(query)
	var solid := hit.get("collider") as CollisionObject2D
	if solid and solid.is_shape_owner_one_way_collision_enabled(solid.shape_find_owner(hit.shape)):
		return {}
	return hit


func _fits(body: CharacterBody2D, shape: CollisionShape2D, foot: Vector2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	var box := RectangleShape2D.new()
	box.size = (shape.shape as RectangleShape2D).size - Vector2.ONE * SKIN
	query.shape = box
	query.transform = Transform2D(0.0, foot + shape.position + Vector2.UP * SKIN)
	query.collision_mask = body.collision_mask
	query.exclude = [body.get_rid()]
	return body.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()
