class_name SoundCeiling
extends Node
## En son çıkışa tavan: kaya, tahta ve kılıç sesi üst üste binince patlamaz. Tavanın altındaki sese dokunmaz.
## Yalnız bu düğüm sahnedeyken; çıkarken kaldırır.

@export var bus: StringName = &"Master"
@export var ceiling_db: float = -0.3          ## En gür tek ses -1,5: yalnız üst üste binenlere değer

var _limiter := AudioEffectHardLimiter.new()


func _enter_tree() -> void:
	_limiter.ceiling_db = ceiling_db
	AudioServer.add_bus_effect(AudioServer.get_bus_index(bus), _limiter)


func _exit_tree() -> void:
	var index := AudioServer.get_bus_index(bus)
	for i in AudioServer.get_bus_effect_count(index):
		if AudioServer.get_bus_effect(index, i) == _limiter:
			AudioServer.remove_bus_effect(index, i)
			return
