class_name TotemSwitch
extends Label
## Yalnız test odası: F1 Totem'leri sırayla değiştirir: yok, her biri tek başına, hepsi birden. Köşede yazar. Kapalı başlar.

@export var slots: TotemSlots
@export var totems: Array[Totem]

var mode: int = 0                            ## 0 yok, i yalnız i. Totem, sonuncusu hepsi


func _ready() -> void:
	_show()


func mode_count() -> int:
	return totems.size() + 2


func choose(new_mode: int) -> void:
	mode = new_mode
	for i in totems.size():
		if mode == i + 1 or mode == mode_count() - 1:
			slots.equip(totems[i])
		else:
			slots.unequip(totems[i])
	_show()


func _show() -> void:
	var worn := totems.filter(func(totem: Totem) -> bool: return totem in slots.equipped())
	var titles := worn.map(func(totem: Totem) -> String: return totem.title)
	text = "Totem: %s  [F1]" % (" + ".join(titles) if titles else "yok")


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key.pressed and not key.echo and key.physical_keycode == KEY_F1:
		choose((mode + 1) % mode_count())
