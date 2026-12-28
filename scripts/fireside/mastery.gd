class_name Mastery
extends RefCounted
## Ustalık: çırağın seviyesi, silahın değil. Her ateşte demirle alınır, kalıcıdır (Meta), ölünce kalır.
## Bölge başına bir seviye açılır: boss yenilmeden sıradaki alınamaz (FiresideRules.open_levels).

enum State { READY, POOR, LOCKED, FULL }     ## Alınır · demir yetmiyor · bölge kilidi · en yüksek seviye


static func state(rules: FiresideRules) -> State:
	if Meta.mastery >= rules.mastery_prices.size():
		return State.FULL
	if Meta.mastery >= rules.open_levels:
		return State.LOCKED
	return State.READY if Meta.iron >= price(rules) else State.POOR


## Sıradaki seviyenin fiyatı; seviye kalmadıysa 0
static func price(rules: FiresideRules) -> int:
	return rules.mastery_prices[Meta.mastery] if Meta.mastery < rules.mastery_prices.size() else 0


## Demiri harcar, seviyeyi kayda yazar. Alınamıyorsa hiçbir şey değişmez
static func buy(rules: FiresideRules) -> bool:
	if state(rules) != State.READY or not Meta.spend_iron(price(rules)):
		return false
	Meta.set_mastery(Meta.mastery + 1)
	return true


## Eldeki seviyenin gücü: düşmanın yediği her hasarın çarpanı (FightPower)
static func power(rules: FiresideRules) -> FightPower:
	if rules.mastery_powers.is_empty():
		return null
	return rules.mastery_powers[mini(Meta.mastery, rules.mastery_powers.size() - 1)]
