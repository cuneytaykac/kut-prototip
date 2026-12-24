extends Node
## Bir karenin işlemci ve ekran kartı süresi: gri test odası, ana oyunun 2. odası, bozkır. Kamera oda boyunca kayar.
## Ayrı kullanıcı klasörü ve gerçek çizim ister (başsız çalışmaz); eşitleme kapalı olmalı (--disable-vsync).

const FRAMES := 240
const WARM_UP := 40


func _ready() -> void:
	if not OS.get_user_data_dir().contains("kut_demo"):
		print("DURDU: kullanıcı klasörü ayrı değil")
		get_tree().quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	print("kart: ", RenderingServer.get_video_adapter_name(), ", pencere ", get_window().size)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	Meta.flags = {"intro_seen": true}
	for item: Array in [["test odasi", "res://scenes/test_room.tscn"], ["ana oyun 2. oda", "res://scenes/game.tscn"], ["bozkir", "res://scenes/trial/steppe.tscn"], ["bozkir, katsiz", "res://scenes/trial/steppe.tscn"], ["dagdan inenler", "res://scenes/trial/steppe.tscn"], ["cakilanlar", "res://scenes/trial/steppe.tscn"]]:
		var scene := (load(item[1]) as PackedScene).instantiate()
		add_child(scene)
		if scene is GameWorld:
			(scene as GameWorld).load_level((scene as GameWorld).main_order[1])
		if String(item[0]).ends_with("katsiz"):
			(scene.find_children("*", "Backdrop", true, false)[0] as Backdrop).visible = false
		if item[0] in ["dagdan inenler", "cakilanlar"]:
			(scene as SteppeTrial).entrance = load("res://scenes/trial/%s_entrance.tscn" % ("slam" if item[0] == "cakilanlar" else "mountain")) as PackedScene
			_keep_coming(scene as SteppeTrial)
		await _measure(item[0], scene.find_children("*", "Player", true, false)[0] as Player)
		scene.queue_free()
		await get_tree().process_frame
	get_tree().quit()


## 3. odada dalgalar ölçüm boyunca art arda gelir
func _keep_coming(world: SteppeTrial) -> void:
	world.load_room(2)
	while is_instance_valid(world) and not world.is_queued_for_deletion():
		await get_tree().create_timer(0.35).timeout
		if not is_instance_valid(world):
			return
		if world.fight.is_over:
			world.load_room(2)
		for enemy: Enemy in world.fight.living().slice(1):
			enemy.take_hit(HitData.create(99, 1.0, 0.0, enemy.position.x))


func _measure(title: String, player: Player) -> void:
	var view := get_viewport().get_viewport_rid()
	var cpu: Array[float] = []
	var gpu: Array[float] = []
	var whole: Array[float] = []
	player.set_physics_process(false)
	for i in FRAMES + WARM_UP:
		player.global_position.x = 240.0 + 480.0 * i / (FRAMES + WARM_UP)
		var began := Time.get_ticks_usec()
		await get_tree().process_frame
		if i >= WARM_UP:
			whole.append((Time.get_ticks_usec() - began) / 1000.0)
			cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(view) + RenderingServer.get_frame_setup_time_cpu())
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(view))
	for list: Array[float] in [cpu, gpu, whole]:
		list.sort()
	print("OLCUM %-16s cizim islemci %.2f ms, ekran karti %.2f ms (en kotu %%5: %.2f), butun kare %.2f ms, doku %.0f MB" % [title,
		cpu[FRAMES / 2], gpu[FRAMES / 2], gpu[int(FRAMES * 0.95)], whole[FRAMES / 2], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])
