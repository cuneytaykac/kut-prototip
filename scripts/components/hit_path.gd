class_name HitPath
extends RefCounted
## Vuruşun yolu açık mı: duvar, zemin, çatlak perde ve basamak keser. Oyuncunun ve düşmanların bütün yakın vuruşları buradan
## sorar; ok da aynı katmana takılır (SOLID). Vuran duvara yaslıysa ya da hedefle iç içeyse de iner.

const SOLID := 1
const INSET := 2.0                           ## Işın, gövdenin kenarından bu kadar içeriden geçer: basılan zemine sürtmesin


static func is_open(striker: CollisionObject2D, target: CollisionObject2D) -> bool:
	return is_clear(striker.get_world_2d(), box_of(striker), box_of(target))


## Vuranın gövde sütunundan hedefin ayak, orta ve baş hizasına üç ışın; biri açıksa vuruş iner
static func is_clear(world: World2D, striker: Rect2, target: Rect2) -> bool:
	var x := striker.get_center().x
	var near_x := clampf(x, target.position.x + INSET, target.end.x - INSET)
	for y: float in [target.end.y - INSET, target.get_center().y, target.position.y + INSET]:
		var from := Vector2(x, clampf(y, striker.position.y + INSET, striker.end.y - INSET))
		if world.direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, Vector2(near_x, y), SOLID)).is_empty():
			return true
	return false


## Tek ışın: arada engel yok
static func is_free(world: World2D, from: Vector2, to: Vector2) -> bool:
	return world.direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, SOLID)).is_empty()


## İlk çarpışma kutusu, dünyadaki yeriyle
static func box_of(object: CollisionObject2D) -> Rect2:
	var shape_owner := object.get_shape_owners()[0]
	return object.global_transform * object.shape_owner_get_transform(shape_owner) * object.shape_owner_get_shape(shape_owner, 0).get_rect()
