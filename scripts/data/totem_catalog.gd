class_name TotemCatalog
extends Resource
## R4 — Oyundaki bütün Totem'ler ve eksenleri (data/totem_catalog.tres)

@export var axes: Array[TotemAxis] = []
@export var totems: Array[TotemDefinition] = []


func get_totem(id: StringName) -> TotemDefinition:
	for def: TotemDefinition in totems:
		if def.id == id:
			return def
	return null
