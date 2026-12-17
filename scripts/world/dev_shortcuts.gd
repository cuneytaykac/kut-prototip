class_name DevShortcuts
extends Node
## Geliştirme kısayolları (sadece editörden çalıştırınca; dışa aktarılan oyunda kapalı)
##   6 = odadaki düşmanları yen / boss katmanını kır · 7 = sonraki oda · 8 = +5 Kut Özü · 9 = rastgele Totem
## Not: F9/F10 Godot'nun gömülü oyun görünümünde Duraklat / Kare ilerlet tuşlarıdır, kullanma.

signal next_room_requested
signal clear_room_requested


func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.physical_keycode:
		KEY_6:
			print("[Geliştirme] Odadaki düşmanlar yenildi")
			clear_room_requested.emit()
		KEY_7:
			print("[Geliştirme] Sonraki oda")
			next_room_requested.emit()
		KEY_8:
			Meta.add_kut_essence(5)
			print("[Geliştirme] +5 Kut Özü → ", Meta.kut_essence)
		KEY_9:
			var pool := Loadout.unowned()
			if not pool.is_empty():
				Loadout.give(pool.pick_random())
