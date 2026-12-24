extends Node
## Kırılmanın ve tepkili otun kare süresine kattığı: aynı koşu ot varken ve yokken; sonra en kalabalık kırılma ânı.
## Ayrı kullanıcı klasörü ve gerçek çizim ister: --disable-vsync --fixed-fps 60 (her kareye tam bir fizik adımı düşer).
## Sıra dönüşümlü (var, yok, var, yok): bilgisayarın o anki yükü ikisine de biner.

const FRAMES := 480
const WARM_UP := 60
const TURNS := 4

var world: SteppeTrial
var player: Player


func _ready() -> void:
	if not OS.get_user_data_dir().contains("kut_demo"):
		print("DURDU: kullanıcı klasörü ayrı değil")
		get_tree().quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	print("kart: ", RenderingServer.get_video_adapter_name(), ", pencere ", get_window().size)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var rows: Dictionary[bool, Array] = {true: [], false: []}
	for turn in TURNS * 2:
		var grown := turn % 2 == 0
		rows[grown].append(await _busy_run(grown))
	for grown: bool in [true, false]:
		print("OLCUM ot %s: %s" % ["var" if grown else "yok", _summary(rows[grown])])
	await _smash_moment()
	get_tree().quit()


## Otlu düzlükte durmadan koşar, dash atar, vurur; üç düşman da yürür
func _busy_run(grown: bool) -> Array:
	world.load_room(0)
	await get_tree().process_frame
	world.fight.set_physics_process(false)
	if not grown:
		world.smash.grass_watch.set_physics_process(false)
		world.smash.grass.set_process(false)
		world.smash.grass.visible = false
	player.place_at(Vector2(900.0, 240.0))
	for i in 3:
		var kormos := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
		kormos.position = Vector2(700.0 + 20.0 * i, 240.0)
		world.fight.add_child(kormos)
		kormos.attack_gate = func(_who: Enemy, _lead: float) -> bool: return false
	var whole: Array[float] = []
	var cpu: Array[float] = []
	var gpu: Array[float] = []
	var view := get_viewport().get_viewport_rid()
	for i in FRAMES + WARM_UP:
		_keys(i)
		player._iframe_timer = 1.0
		var began := Time.get_ticks_usec()
		await get_tree().process_frame
		if i >= WARM_UP:
			whole.append((Time.get_ticks_usec() - began) / 1000.0)
			cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(view) + RenderingServer.get_frame_setup_time_cpu())
			gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(view))
	_release()
	return [whole, cpu, gpu]


func _keys(i: int) -> void:
	var beat := i % 160
	if beat == 0 or beat == 80:
		_release()
		Input.action_press(&"move_left" if beat == 0 else &"move_right")
	if beat % 40 == 20:
		Input.action_press(&"attack")
	elif beat % 40 == 22:
		Input.action_release(&"attack")
	if beat % 80 == 50:
		Input.action_press(&"dash")
	elif beat % 80 == 52:
		Input.action_release(&"dash")


func _release() -> void:
	for action: StringName in [&"move_left", &"move_right", &"attack", &"dash"]:
		Input.action_release(action)


## Ortanca ve en kötü yüzde beş
func _summary(runs: Array) -> String:
	var parts: PackedStringArray = []
	for k in 3:
		var all: Array[float] = []
		for run: Array in runs:
			all.append_array(run[k])
		all.sort()
		parts.append("%s %.2f ms (en kotu %%5: %.2f)" % [["butun kare", "cizim islemci", "ekran karti"][k], all[all.size() / 2], all[int(all.size() * 0.95)]])
	return ", ".join(parts)


## "Daha sert": perde, direk ve çakışla ölen düşman bir arada; en yavaş kareler
func _smash_moment() -> void:
	for turn in 3:
		world.smash_index = 1
		world.load_room(0)
		await get_tree().process_frame
		world.fight.set_physics_process(false)
		var watch := world.smash.watch
		var kormos := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
		kormos.position = Vector2(736.0, 240.0)
		kormos.max_hp = 2
		world.fight.add_child(kormos)
		kormos.set_physics_process(false)
		player.place_at(Vector2(584.0, 240.0))
		player.facing = 1.0
		player.dash.refill()
		for i in 60:
			await get_tree().process_frame
		var times: Array[float] = []
		var most := 0
		var grains := 0
		Input.action_press(&"dash")
		for i in 260:
			var began := Time.get_ticks_usec()
			await get_tree().process_frame
			times.append((Time.get_ticks_usec() - began) / 1000.0)
			most = maxi(most, watch.pieces.shown())
			grains = maxi(grains, watch.crumbs.count())
			if i == 30:
				Input.action_release(&"dash")
		var sorted := times.duplicate()
		sorted.sort()
		print("OLCUM kirilma: ortanca %.2f ms, en yavas 3 kare %s ms, en cok %d parca, %d kirinti" % [sorted[sorted.size() / 2], sorted.slice(-3).map(func(time: float) -> float: return snappedf(time, 0.1)), most, grains])
