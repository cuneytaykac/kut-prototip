extends Node
## Kül Bozkırı'nın görünüşüne bakmak için: odayı kurar, kamerayı verilen köşeye koyar, kare kaydeder. Dövüş başlamaz.
## tools/film_gizli.ps1 -Sahne res://tools/look_shots.tscn -Ek "<klasör> oda:köşe_x:köşe_y:oyuncu_x:oyuncu_y[:bekleme] ..."

const SAFE_MARK := "kut_demo"


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil")
		get_tree().quit(2)
		return
	_shoot.call_deferred()


func _shoot() -> void:
	var args := OS.get_cmdline_user_args()
	var world := (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	var camera := Camera2D.new()
	camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	add_child(camera)
	for i in range(1, args.size()):
		var part := args[i].split(":")
		if world.current_index != int(part[0]) - 1 or i == 1:
			world.load_room(int(part[0]) - 1)
			if world.fight and not part[0].ends_with("d"):
				world.fight.process_mode = Node.PROCESS_MODE_DISABLED
		world.player.position = Vector2(float(part[3]), float(part[4]))
		camera.position = Vector2(float(part[1]), float(part[2]))
		camera.make_current()
		camera.reset_smoothing()
		for f in (int(part[5]) if part.size() > 5 else 30):
			await get_tree().process_frame
			camera.make_current()
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/b%02d.png" % [args[0], i])
	get_tree().quit()
