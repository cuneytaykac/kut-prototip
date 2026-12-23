class_name TotemSlots
extends Node
## Koşuda takılı Totem'ler. Boşken hiçbir şey yapmaz.

@export var player: Player

var _effects: Dictionary[Totem, TotemEffect] = {}


func equip(totem: Totem) -> void:
	if _effects.has(totem):
		return
	var effect := totem.effect.instantiate() as TotemEffect
	effect.player = player
	effect.totem = totem
	_effects[totem] = effect
	add_child(effect)


func unequip(totem: Totem) -> void:
	if not _effects.has(totem):
		return
	var effect := _effects[totem]
	_effects.erase(totem)
	effect.removed()
	remove_child(effect)
	effect.free()


func equipped() -> Array[Totem]:
	return _effects.keys()


func effect_of(totem: Totem) -> TotemEffect:
	return _effects.get(totem)
