extends SceneTree
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var room: Node = load("res://scenes/test_room.tscn").instantiate()
	root.add_child(room)
	current_scene = room
	var p: Node = room.get_node("Player")
	for i in 60: await process_frame
	for a: Array in [["move_right", 30], ["", 40], ["move_right", 4], ["", 30], ["move_right", 30], ["move_left", 30], ["", 30], ["jump", 60]]:
		if a[0] != "": Input.action_press(a[0])
		var seen: Array = []
		for i in a[1]:
			await process_frame
			var t := "%s%d" % [p.visual.clip.clip_name, p.visual.frame]
			if p.visual.clip.clip_name in [&"run", &"idle"]: t = String(p.visual.clip.clip_name)
			if seen.is_empty() or seen[-1] != t: seen.append(t)
		if a[0] != "": Input.action_release(a[0])
		print(a[0], " ", seen)
	quit()
