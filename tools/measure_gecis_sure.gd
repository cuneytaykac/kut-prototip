extends "res://tools/measure_road.gd"
## Çok baltalılı odada kare süresi: ana oyunun odasını robot oynar (canlar doldurulur, düşman ölmez), dikey eşleme kapalı; her karenin
## baştan sona gerçek süresi (betik + fizik + çizim) saatten ölçülür. Gerçek çizim ister (başsız çalışmaz), ayrı kullanıcı klasörü ister.
## (Performance.TIME_PROCESS kullanılmaz: ortalama değil, son saniyenin en kötü karesidir.)
## godot --fixed-fps 60 --disable-vsync --path . res://tools/measure_gecis_sure.tscn -- <oda> ...
## Satır: "SURE oda baltali ortalama_ms orta_ms en_yavas_%1_ms en_kotu_ms cizim_gpu_ms"

const WARM := 90
const FRAMES := 600


func _run() -> void:
	reparent(get_tree().root)
	get_tree().current_scene = null
	var viewport := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(viewport, true)
	for level: String in OS.get_cmdline_user_args():
		seed(5)
		get_tree().change_scene_to_file(SCENE)
		await _frames(2)
		while not get_tree().current_scene is SteppeTrial:
			await _frames(1)
		world = get_tree().current_scene as SteppeTrial
		await _frames(5)
		world.chain.passed.clear()
		world.chain.teaching = false
		world.loader.run_seed = 5
		world.chain.deal(5)
		world.load_room.call_deferred(world.chain.level_named(level))
		await _frames(3)
		_set_robot(level, "siradan", 5, false)
		var total := 0.0
		var gpu := 0.0
		var last := 0
		var steps: Array[float] = []
		var most := 0
		for tick in WARM + FRAMES:
			await get_tree().process_frame
			if not is_instance_valid(world) or world.fight == null:
				break
			world.player.health.fill()
			var axes := 0
			for enemy: Enemy in world.fight.living():
				enemy.hp = enemy.max_hp
				axes += int(enemy is Kormos)
			most = maxi(most, axes)
			var now := Time.get_ticks_usec()
			var step := (now - last) / 1000.0
			last = now
			if tick < WARM:
				continue
			total += step
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(viewport)
			steps.append(step)
		steps.sort()
		var count := maxi(steps.size(), 1)
		print("SURE %s %d %.2f %.2f %.2f %.2f %.2f" % [level, most, total / count, steps[steps.size() / 2] if steps else 0.0,
				steps[int(steps.size() * 0.99)] if steps else 0.0, steps[-1] if steps else 0.0, gpu / count])
		robot.let_go()
		robot.queue_free()
		await _frames(2)
	print("SONUC: olcum bitti")
	get_tree().quit()
