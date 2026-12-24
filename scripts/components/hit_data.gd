class_name HitData
extends RefCounted
## R3 — Bir vuruşun bilgisi. Saldıran, Hurtbox'a bunu verir; sahibi nasıl tepki vereceğine kendisi karar verir.

var damage: int = 1
var direction: float = 1.0      ## Vuruş yönü (-1 sol, 1 sağ)
var knockback: float = 0.0
var source_x: float = 0.0       ## Saldıranın x konumu (savrulma yönü için)
var corruption: int = 0         ## Hasar işlenirse eklenecek Kara İz
var crushing: bool = false      ## AttackStep.crushing
var finisher: bool = false      ## Kombonun son vuruşu sayılır (Örs Totem'i)
var keeps_attack: bool = false  ## Yalnız can eksiltir: hamleyi kesmez, itmez (sıçrama taşından, uyarısı yanan düşmana)
var attacker: Enemy             ## Vuruşu parry ile karşılanabilen düşman; boşsa karşılanamaz
var parry_only: bool = false    ## Vuruşun ilk karesi: yalnız karşılanabilir, hasarı sonraki karede gelir
var turned: GuardRules          ## Doluysa vurulan geri çevirdi (savunan Körmös, deneme): hasar yok, vuran geri teper


static func create(p_damage: int, p_direction: float, p_knockback: float, p_source_x: float, p_corruption: int = 0) -> HitData:
	var hit := HitData.new()
	hit.damage = p_damage
	hit.direction = p_direction
	hit.knockback = p_knockback
	hit.source_x = p_source_x
	hit.corruption = p_corruption
	return hit
