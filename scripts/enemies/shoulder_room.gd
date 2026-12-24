class_name ShoulderRoom
extends RefCounted
## Omuz mesafesi: gövdesine girmiş bir Körmös varsa bu Körmös'ün hangi yana kayacağını söyler (ShoulderRules).
## Baltası kalkmamış olan kayar; ikisi aynıysa oyuncuya uzak olan; o kayamıyorsa (sersem, zıplıyor, baltası yerde) öteki.
## Zıplarken, sersemken, dolanırken, baltası yere saplıyken ve onu sökerken, duvara ya da kenara doğru kaymaz.
## Yalnız yönü bulur; hızı Körmös verir.

const STILL: Array[Kormos.State] = [Kormos.State.STUCK, Kormos.State.PULL, Kormos.State.STAGGER, Kormos.State.CROUCH, Kormos.State.HOP, Kormos.State.TREAD]

var _kormos: Kormos
var _rules: ShoulderRules


func _init(kormos: Kormos, rules: ShoulderRules) -> void:
	_kormos = kormos
	_rules = rules


## -1, 1 ya da 0: kaymaz
func side() -> float:
	if _rules == null or not _rules.is_on or not _can_move(_kormos):
		return 0.0
	var player := _kormos.target()
	if player == null:
		return 0.0
	var mine := absf(_kormos.global_position.x - player.global_position.x)
	var swings := _kormos.hit_in() < INF
	if swings and mine > _rules.swing_reach:
		return 0.0
	for ally: Kormos in _kormos.get_tree().get_nodes_in_group(Kormos.GROUP):
		if ally == _kormos or ally.dead or _passes(ally) or not _is_inside(ally):
			continue
		if _can_move(ally) and not _yields_to(ally, swings, mine, absf(ally.global_position.x - player.global_position.x)):
			continue                             # sıra arkadaşında ve o kayabiliyor
		var away := signf(_kormos.global_position.x - ally.global_position.x)
		if away == 0.0:
			away = 1.0 if _is_later_than(ally) else -1.0
		return away if _has_way(away) else 0.0
	return 0.0


## Sersem, zıplayan, dolanan, baltası yerde olan (saplı, söküyor) ve duruştaki savunan kaymaz: sıra ondaysa da yerini arkadaşı açar
func _can_move(one: Kormos) -> bool:
	return one.state not in STILL and not _passes(one) and not (one.guard and one.guard.in_stance())


## Oyuncunun öbür yanına dolanan (FightRanks) arkadaşlarının içinden geçer: ne iter ne itilir
func _passes(one: Kormos) -> bool:
	return one.order == Kormos.Order.PASS


func _is_inside(ally: Kormos) -> bool:
	var off := ally.global_position - _kormos.global_position
	return absf(off.x) < _rules.gap and absf(off.y) < _rules.level


## İkisinden biri kayar: baltası kalkmamış olan; ikisi aynıysa oyuncuya uzak olan; o da aynıysa sonra doğan
func _yields_to(ally: Kormos, swings: bool, mine: float, theirs: float) -> bool:
	var ally_swings := ally.hit_in() < INF
	if swings != ally_swings:
		return not swings
	return mine > theirs or mine == theirs and _is_later_than(ally)


func _is_later_than(ally: Kormos) -> bool:
	return _kormos.get_instance_id() > ally.get_instance_id()


## O yanda duvar yok, yerdeyse ayağının basacağı zemin var
func _has_way(away: float) -> bool:
	if _kormos.test_move(_kormos.global_transform, Vector2(away, 0.0)):
		return false
	if not _kormos.is_on_floor():
		return true
	var ahead := _kormos.global_position + Vector2(away * Kormos.LEDGE_AHEAD, -2.0)
	var ray := PhysicsRayQueryParameters2D.create(ahead, ahead + Vector2(0.0, 8.0), _kormos.collision_mask)
	return not _kormos.get_world_2d().direct_space_state.intersect_ray(ray).is_empty()
