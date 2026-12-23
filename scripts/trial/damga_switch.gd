class_name DamgaSwitch
extends Label
## Yalnız test odası: F4 ateş Damgalarını takar ve çıkarır, F5 hangilerinin takılı olduğunu sırayla değiştirir. Köşede yazar. Kapalı başlar.

const MODES: Array[String] = ["hepsi", "yalnız dash", "yalnız kombo", "yalnız ağır vuruş"]

@export var slots: DamgaSlots
@export var damgas: Array[Damga]             ## Sırası: dash, kombo, ağır vuruş (MODES ile aynı)

var mode: int = 0
var _on: bool = false


func _ready() -> void:
	_show()


func is_on() -> bool:
	return _on


func _show() -> void:
	text = "Ateş Damgası: %s  [F4]     %s  [F5]" % ["açık" if _on else "kapalı", MODES[mode]]


func _apply() -> void:
	for i in damgas.size():
		var wanted := _on and (mode == 0 or mode == i + 1)
		var worn := slots.damga_in(damgas[i].slot) == damgas[i]
		if wanted and not worn:
			slots.equip(damgas[i])
		elif worn and not wanted:
			slots.unequip(damgas[i].slot)
	_show()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	match key.physical_keycode:
		KEY_F4:
			_on = not _on
			_apply()
		KEY_F5:
			mode = (mode + 1) % MODES.size()
			_apply()
