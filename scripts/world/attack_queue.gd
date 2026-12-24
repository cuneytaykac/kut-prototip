class_name AttackQueue
extends Node
## Saldırı sırası: aynı anda en çok max_attackers düşman hamlede olur, iki isabet birbirine hit_gap'ten yakın düşmez.
## Düşman hamleye başlamadan sorar (Enemy.attack_gate). Gökten çakılanın inişi de isabettir: vakti buradan alınır.

var max_attackers: int = 2
var hit_gap: float = 0.65
var first: Enemy                             ## Sırayı alan: hamleye başlayana dek ona bir yer ayrılır (FriendRush). Boşsa kimseye
var _enemies: Array[Enemy] = []
var _falling: Array[Enemy] = []              ## Henüz sahnede değil, inişi vuracak
var _since_hit: float = INF


func add(enemy: Enemy) -> void:
	_enemies.append(enemy)


func living() -> Array[Enemy]:
	return _enemies.filter(func(enemy: Variant) -> bool: return is_instance_valid(enemy) and not (enemy as Enemy).dead)


func expect(enemy: Enemy) -> void:
	_falling.append(enemy)


func landed(enemy: Enemy) -> void:
	_falling.erase(enemy)


## Hamlede olanlar, düşmekte olanlarla
func attackers() -> Array[Enemy]:
	return (living() + _falling).filter(func(enemy: Enemy) -> bool: return enemy.hit_in() < INF)


## after'dan sonra, öteki isabetlerden hit_gap uzaktaki ilk an
func free_moment(after: float) -> float:
	var moment := maxf(after, hit_gap - _since_hit)
	var hits := attackers()
	while hits.any(func(enemy: Enemy) -> bool: return absf(enemy.hit_in() - moment) < hit_gap + enemy.hit_slack()):
		moment += 1.0 / 60.0
	return moment


func _physics_process(delta: float) -> void:
	_since_hit += delta
	_enemies = living()
	for enemy: Enemy in attackers():
		if enemy.hit_in() <= delta:
			_since_hit = 0.0


## lead: hamle şimdi başlarsa isabete kalan süre
func may_attack(enemy: Enemy, lead: float) -> bool:
	if _since_hit + lead < hit_gap:
		return false
	var attacking := int(is_instance_valid(first) and not first.dead and first != enemy and first.hit_in() == INF)
	for other: Enemy in attackers():
		var left := other.hit_in()
		if other == enemy:
			continue
		attacking += int(not other in _falling)
		if absf(left - lead) < hit_gap + enemy.hit_slack() + other.hit_slack():
			return false
	return attacking < max_attackers
