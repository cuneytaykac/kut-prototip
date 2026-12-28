class_name DamgaShelf
extends RefCounted
## Eldeki ve takılı Damgalar: kayıttaki (Meta) kimlikleri Damga dosyalarına çevirir, yuvaları kayda uydurur.
## Damga kalıcıdır, ölünce takılı olduğu yerde kalır; her ateşte bedava takılır ve çıkarılır.
## Bulma daha yok: ilk açılışta FiresideRules.start_damgas eldedir ve takılıdır.

const TRIBES: Array[String] = ["Ateş", "Şimşek", "Don"]
const MOVES: Array[String] = ["Kombo", "Ağır vuruş", "Dash"]


## Bu harekete takılabilen, eldeki Damgalar
static func found(rules: FiresideRules, slot: Damga.Slot) -> Array[Damga]:
	_begin(rules)
	var list: Array[Damga] = []
	for damga: Damga in rules.damgas:
		if damga.slot == slot and String(damga.id) in Meta.damgas_found:
			list.append(damga)
	return list


## Bu harekette takılı olan; yoksa null
static func worn(rules: FiresideRules, slot: Damga.Slot) -> Damga:
	for damga: Damga in found(rules, slot):
		if String(damga.id) in Meta.damgas_worn:
			return damga
	return null


## Taşa vurunca sıradaki: eldekiler sırayla, sonuncudan sonra boş
static func next(rules: FiresideRules, slot: Damga.Slot) -> Damga:
	var list := found(rules, slot)
	var at := list.find(worn(rules, slot)) + 1
	return list[at] if at < list.size() else null


## Hareketin Damgasını değiştirir (null: çıkarır) ve kayda yazar
static func wear(rules: FiresideRules, slot: Damga.Slot, damga: Damga) -> void:
	var ids: Array[String] = []
	for other: Damga in rules.damgas:
		if other.slot != slot and String(other.id) in Meta.damgas_worn:
			ids.append(String(other.id))
	if damga:
		ids.append(String(damga.id))
	Meta.set_damgas(Meta.damgas_found, ids)


## Yuvaları kayda uydurur: fazlasını çıkarır, eksiğini takar
static func dress(slots: DamgaSlots, rules: FiresideRules) -> void:
	for slot: Damga.Slot in Damga.Slot.values():
		var wanted := worn(rules, slot)
		if slots.damga_in(slot) == wanted:
			continue
		if wanted:
			slots.equip(wanted)
		else:
			slots.unequip(slot)


## Kayıtta Damga yoksa başlangıç takımı eldedir ve takılıdır; kayda ilk değişiklikte yazılır
static func _begin(rules: FiresideRules) -> void:
	if Meta.has_damgas:
		return
	var ids: Array[String] = []
	for damga: Damga in rules.start_damgas:
		ids.append(String(damga.id))
	Meta.damgas_found = ids
	Meta.damgas_worn = ids.duplicate()
	Meta.has_damgas = true
