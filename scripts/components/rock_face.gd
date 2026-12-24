class_name RockFace
extends RefCounted
## Kayanın dik yüzü: el tutunur, ayak iter, kılıç değer. Çatlak perde de kayadır. Basamağın yanı, düşman ve
## odanın iki ucundaki sınır (duvar gibi çizilmez) kaya değildir.

const UPRIGHT := 0.99
const SKIN := 0.5

var x: float
var wall: StaticBody2D


## from'dan towards yönünde (1 sağ, -1 sol) en çok reach uzaktaki yüz; ilk çarpılan kaya değilse null
static func find(world: World2D, from: Vector2, towards: float, reach: float, edges: Vector2) -> RockFace:
	var hit := world.direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, from + Vector2(towards * reach, 0.0), HitPath.SOLID))
	var body := hit.get("collider") as StaticBody2D
	if body == null or (hit.normal as Vector2).x * towards > -UPRIGHT or _is_step(body, hit.shape):
		return null
	var face := RockFace.new()
	face.x = (hit.position as Vector2).x
	face.wall = body
	return face if face.x > edges.x + SKIN and face.x < edges.y - SKIN else null


## Oda bu kadar genişse iki yan sınırının iç yüzleri (x)
static func edges_of(width: float) -> Vector2:
	return Vector2(LdtkLevelLoader.GRID, width - LdtkLevelLoader.GRID)


static func _is_step(body: StaticBody2D, shape: int) -> bool:
	return body.is_shape_owner_one_way_collision_enabled(body.shape_find_owner(shape))
