class_name TotemLoadout
extends Node
## R5 — Koşuya ait Totem durumu (autoload: Loadout)
## Sahip olunan Totem'ler, yuvalar (soldan sağa) ve etki sorguları. Her koşu başında sıfırlanır.
## Aynı eksenden iki Totem komşu yuvalardaysa o eksen "Rezonans"a girer.

const CATALOG: TotemCatalog = preload("res://data/totem_catalog.tres")

var owned: Array[StringName] = []
var equipped: Array[StringName] = []   ## &"" = boş yuva


func reset(slot_count: int) -> void:
	owned.clear()
	equipped.clear()
	set_slot_count(slot_count)


func set_slot_count(count: int) -> void:
	while equipped.size() < count:
		equipped.append(&"")
	Events.totems_changed.emit()


func has_totem(id: StringName) -> bool:
	## Totem takılı mı (sahip olmak yetmez, yuvada olmalı)
	return id in equipped


func axis_of(id: StringName) -> StringName:
	var def := CATALOG.get_totem(id)
	return def.axis.id if def else &""


func has_resonance(axis_id: StringName) -> bool:
	for i in range(equipped.size() - 1):
		var a: StringName = equipped[i]
		var b: StringName = equipped[i + 1]
		if a != &"" and b != &"" and axis_of(a) == axis_id and axis_of(b) == axis_id:
			return true
	return false


func unowned() -> Array[StringName]:
	var result: Array[StringName] = []
	for def: TotemDefinition in CATALOG.totems:
		if not def.id in owned:
			result.append(def.id)
	return result


func give(id: StringName) -> void:
	if id in owned:
		return
	owned.append(id)
	var empty := equipped.find(&"")
	if empty >= 0:
		equipped[empty] = id  # boş yuva varsa otomatik tak
	Events.totems_changed.emit()
	print("Totem kazanıldı: ", CATALOG.get_totem(id).display_name)


func set_slot(slot: int, id: StringName) -> void:
	if slot < 0 or slot >= equipped.size():
		return
	equipped[slot] = id
	Events.totems_changed.emit()
