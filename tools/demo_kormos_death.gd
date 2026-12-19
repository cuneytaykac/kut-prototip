extends "res://tools/demo_kormos.gd"
## Kısa çekim (~4 sn): iki Körmös'ün ardışık ölümü. Oyuncu görüş dışında durur, örtmez.
## Komut satırında `-- top`: baştan ayağa çözülen deneme; `-- 0.5`: o parça boyuyla.


func _play() -> void:
	var room := (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if (node is Enemy and node is not Kormos) or node is TrainingDummy:
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	player.position.x = 344.0
	var first := room.get_node("Kormos") as Kormos
	var second := room.get_node("Kormos2") as Kormos
	first.position.x = 506.0
	second.position.x = 556.0
	add_child(room)
	await _hold(&"move_right", 0.02)
	for kormos: Kormos in [first, second]:
		kormos.respawns = false
		for arg: String in OS.get_cmdline_user_args():
			if arg == "top":
				kormos.visual.ash_dissolve.from_top = true
			elif arg.is_valid_float():
				kormos.visual.ash_dissolve.cell_size = arg.to_float()
	await _wait(0.5)
	for kormos: Kormos in [first, second]:
		_stage("olum")
		print("FILM ", Engine.get_frames_drawn())
		kormos.hurtbox.receive_hit(HitData.create(9, 1.0, 190.0, 0.0))
		await _wait(1.6)
	print("SONUC: bitti")
	get_tree().quit()
