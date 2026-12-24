extends Node
## Bozkırın üç odasında bir karenin bedeli: çizim (işlemci, ekran kartı) ve oyunun hesabı. Kamera oda boyunca kayar.
## tools/film_gizli.ps1 -Sahne res://tools/measure_look_cost.tscn [-Ek "genişlik yükseklik"]. Son satır: arka plan gizliyken.

const FRAMES := 160
const WARM_UP := 30


func _ready() -> void:
	if not OS.get_user_data_dir().contains("kut_demo"):
		print("DURDU: kullanıcı klasörü ayrı değil")
		get_tree().quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 1:
		get_window().size = Vector2i(int(args[0]), int(args[1]))
	var view := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(view, true)
	var world := (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	print("kart: ", RenderingServer.get_video_adapter_name(), ", pencere ", get_window().size)
	for item: Array in [["1. oda", 0, true], ["2. oda", 1, true], ["3. oda", 2, true], ["3. oda, arka plansiz", 2, false]]:
		var begun := Time.get_ticks_usec()
		world.load_room(item[1])
		print("OLCUM kurulus %s: %.1f ms" % [item[0], (Time.get_ticks_usec() - begun) / 1000.0])
		(world._room.find_children("*", "Backdrop", true, false)[0] as Backdrop).visible = item[2]
		world.player.set_physics_process(false)
		var lists: Array[PackedFloat32Array] = [[], [], [], []]
		for i in FRAMES + WARM_UP:
			world.player.global_position.x = 240.0 + 480.0 * i / (FRAMES + WARM_UP)
			await get_tree().process_frame
			if i >= WARM_UP:
				var draw := RenderingServer.viewport_get_measured_render_time_cpu(view) + RenderingServer.get_frame_setup_time_cpu()
				var card := RenderingServer.viewport_get_measured_render_time_gpu(view)
				var game := (Performance.get_monitor(Performance.TIME_PROCESS) + Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0
				for pair: Array in [[0, draw], [1, card], [2, game], [3, draw + game]]:
					lists[pair[0]].append(pair[1])
		var late := 0
		for i in FRAMES:
			late += int(lists[3][i] > 16.6)
		print("OLCUM gec kare %s: %d, ilk %.1f, son %.1f" % [item[0], late, lists[3][0], lists[3][-1]])
		for list in lists:
			list.sort()
		print("OLCUM %-22s cizim %.2f ms, ekran karti %.2f ms (en kotu %%5: %.2f), oyun %.2f ms, islemci toplam %.2f (en kotu %%5: %.2f), doku %.0f MB, cizim cagrisi %d" % [item[0],
			lists[0][FRAMES / 2], lists[1][FRAMES / 2], lists[1][int(FRAMES * 0.95)], lists[2][FRAMES / 2], lists[3][FRAMES / 2], lists[3][int(FRAMES * 0.95)],
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	get_tree().quit()
