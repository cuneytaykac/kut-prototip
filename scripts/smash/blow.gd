class_name Blow
extends RefCounted
## Bir karede kırılana değen vuruş: ne, nerede, ne yöne.

enum Kind { COMBO, AIR, SLAM, HEAVY, DASH, LEAP, BOAR, FALL, DIVE }   ## İlk dördü PlayerCombat.Move ile aynı sırada. FALL: gökten inen düşman. DIVE: Aldaçı'nın dalışı

const HEAVY_KINDS: Array[Kind] = [Kind.HEAVY, Kind.SLAM, Kind.LEAP]

var kind: Kind
var box: Rect2
var direction: float                         ## Parçaların gideceği yön; SLAM ve FALL ortadan iki yana
var from: Rect2                              ## Vuranın gövdesi: duvarın ardındaki eşyaya yetişmez (HitPath)


static func create(what: Kind, where: Rect2, towards: float, striker: Rect2 = where) -> Blow:
	var blow := Blow.new()
	blow.from = striker
	blow.kind = what
	blow.box = where
	blow.direction = towards
	return blow


## Çatlak perdeyi kırar mı
func is_heavy() -> bool:
	return kind in HEAVY_KINDS


func is_sword() -> bool:
	return kind <= Kind.HEAVY


func side_of(place: Vector2) -> float:
	var off := place.x - box.get_center().x
	return signf(off) if kind in [Kind.SLAM, Kind.FALL] and absf(off) > 2.0 else direction
