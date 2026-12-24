class_name FightRanks
extends Node
## Körmöslerin dizilişi: aynı yanda duranlar üst üste binmez, arkadaki yarım adım çekilir;
## oyuncunun öbür yanı boşsa oraya dolanır. Baltasını kaldıran ötekilerin önünde çizilir. Oyuncuyu fark etmemiş olan dizilmez.

const LEVEL := 40.0                          ## Oyuncuyla aynı yükseklikte sayılma payı
const PASSED := 30.0                         ## Öbür yanda bu kadar uzaklaşınca dolanma biter
const PASS_ROOM := 44.0                      ## Orada en az bu kadar basılacak yer olmalı
const PATIENCE := 0.15                       ## Yan bu kadar süre boş kalmadan kimse dolanmaz (sn)

var spacing: float = 34.0
var _player: Player
var _living: Callable                        ## () → Array[Enemy]
var _can_stand: Callable                     ## (x) → bool
var _raised: Dictionary[int, bool] = {}     ## Hamlesi sürenlerin kimliği: öne bir kez alınır
var _empty_for: Dictionary[float, float] = {-1.0: 0.0, 1.0: 0.0}


func setup(player: Player, living: Callable, can_stand: Callable) -> void:
	_player = player
	_living = living
	_can_stand = can_stand
	process_physics_priority = -5            # düşmanlar yürümeden önce


func _physics_process(delta: float) -> void:
	var sides: Dictionary[float, Array] = {-1.0: [], 1.0: []}
	for enemy: Enemy in _living.call():
		_bring_forward(enemy)
		if not enemy is Kormos:
			continue
		var kormos := enemy as Kormos
		if not kormos.is_alert() or absf(kormos.global_position.y - _player.global_position.y) > LEVEL:
			kormos.order = Kormos.Order.NONE
			continue
		var side := _side_of(kormos)
		if kormos.order == Kormos.Order.PASS:
			if kormos.state > Kormos.State.WALK or side == kormos.pass_side and absf(_gap(kormos)) >= PASSED or not _can_pass(kormos.pass_side):
				kormos.order = Kormos.Order.NONE
			else:
				side = kormos.pass_side
		sides[side].append(kormos)
	for side: float in sides:
		sides[side].sort_custom(func(a: Kormos, b: Kormos) -> bool: return absf(_gap(a)) < absf(_gap(b)))
		_empty_for[side] = 0.0 if not sides[side].is_empty() else _empty_for[side] + delta
	for side: float in sides:
		_space_out(sides[side])
		if _empty_for[-side] >= PATIENCE and sides[side].size() > 1 and _can_pass(-side):
			_send_around(sides[side], -side)


func _gap(kormos: Kormos) -> float:
	return kormos.global_position.x - _player.global_position.x


func _side_of(kormos: Kormos) -> float:
	return 1.0 if _gap(kormos) >= 0.0 else -1.0


func _can_pass(side: float) -> bool:
	return _can_stand.call(_player.global_position.x + side * PASS_ROOM)


## Yakındakine fazla sokulmuş olan çekilir
func _space_out(line: Array) -> void:
	var front: Kormos = null
	for kormos: Kormos in line:
		if kormos.order == Kormos.Order.PASS:
			continue
		var crowded := front != null and absf(kormos.global_position.x - front.global_position.x) < spacing
		kormos.order = Kormos.Order.BACK_OFF if crowded else Kormos.Order.NONE
		front = kormos


## Öndeki kalır, sıradaki hamlede olmayan dolanır
func _send_around(line: Array, side: float) -> void:
	for kormos: Kormos in line.slice(1):
		if kormos.state <= Kormos.State.WALK:
			kormos.order = Kormos.Order.PASS
			kormos.pass_side = side
			kormos.get_parent().move_child(kormos, 0)
			return


## Hamleye başlayan, sonra başlayan olmadıkça en önde çizilir
func _bring_forward(enemy: Enemy) -> void:
	if enemy.hit_in() == INF:
		_raised.erase(enemy.get_instance_id())
	elif not _raised.has(enemy.get_instance_id()):
		_raised[enemy.get_instance_id()] = true
		enemy.get_parent().move_child(enemy, -1)
