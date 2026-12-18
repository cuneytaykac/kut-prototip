extends SceneTree
func _initialize() -> void:
	_run.call_deferred()
func _f(n: int) -> void:
	for i in n: await physics_frame
func _run() -> void:
	root.borderless = true
	root.unfocusable = true
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	root.size = Vector2i(1920, 1080)
	var room: Node = load("res://scenes/test_room.tscn").instantiate()
	root.add_child(room)
	current_scene = room
	var p: Node = room.get_node("Player")
	var v: Node = p.visual
	await _f(60)
	var shots := {}
	var turns := 0
	var last: int = v.frame
	for i in 400:
		await physics_frame
		if v.clip.clip_name != &"idle":
			print("BEKLEMEDE BASKA KLIP ", v.clip.clip_name, " hiz ", p.velocity, " sag ", Input.is_action_pressed("move_right"), " sol ", Input.is_action_pressed("move_left"), " odak ", root.has_focus())
			quit()
			return
		if v.frame < last: turns += 1
		last = v.frame
		shots[v.frame] = true
		if shots.size() == v.clip.frame_count() and turns > 1: break
	print("bekleme ", v.clip.clip_name, " kare ", shots.keys(), " tur ", turns)
	var all := {}
	for a: Array in [["move_right", 25], ["dash", 12], ["jump", 45], ["attack", 40], ["move_left", 25]]:
		Input.action_press(a[0])
		for i in a[1]:
			await physics_frame
			if v.clip.clip_name == &"run" and v._rate > 1.0: all["oran %.2f" % v._rate] = true
			if p.state == p.State.ATTACK: all["vurus %s %d" % [v.clip.clip_name, v.frame]] = true
			else: all[str(p.state) + ":" + v.clip.clip_name] = true
		Input.action_release(a[0])
		await _f(25)
	await _f(60)
	print("sonunda ", v.clip.clip_name, " ", v.frame, " oran ", v._rate)
	print(all.keys())
	for layer: StringName in v.layer_names():
		v.set_layer_visible(layer, false)
		await _f(1)
		v.set_layer_visible(layer, true)
	quit()
