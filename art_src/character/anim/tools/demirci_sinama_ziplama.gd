extends SceneTree
## Zıplama sınaması (başsız): yükseklik, süre, klip ve kare akışı, inişte girdinin beklememesi.
var p: Node
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var room: Node = load("res://scenes/test_room.tscn").instantiate()
	root.add_child(room)
	current_scene = room
	p = room.get_node("Player")
	for i in 60: await physics_frame
	await _jump("dik", "", 60, "")
	await _jump("kisa", "", 4, "")
	await _jump("kosarak", "move_right", 60, "")
	await _jump("iniste kosu", "", 60, "move_left")
	await _jump("iniste zipla", "", 60, "jump")
	quit()
## held: zıplama tuşunun basılı kaldığı kare; land_input: yere değince basılan tuş
func _jump(label: String, side: String, held: int, land_input: String) -> void:
	if side != "":
		Input.action_press(side)
		for i in 15: await physics_frame
	var y0: float = p.global_position.y
	var top := 0.0
	var seen: Array = []
	var landed := -1
	var answer := -1
	var t := 0
	Input.action_press("jump")
	for i in 110:
		await physics_frame
		await process_frame
		t += 1
		if t == held: Input.action_release("jump")
		top = maxf(top, y0 - p.global_position.y)
		var s := "%s%d" % [p.visual.clip.clip_name, p.visual.frame]
		if p.visual.clip.clip_name in [&"run", &"idle"]: s = String(p.visual.clip.clip_name)
		if seen.is_empty() or seen[-1][0] != s: seen.append([s, 0])
		seen[-1][1] += 1
		if landed < 0 and t > 5 and p.is_on_floor():
			landed = t
			if land_input != "":
				Input.action_release(land_input)
				Input.action_press(land_input)
		elif landed > 0 and answer < 0 and (absf(p.velocity.x) > 8.0 or p.velocity.y < 0.0): answer = t - landed
		if landed > 0 and t > landed + 30: break
	for a: String in ["jump", "move_right", "move_left"]: Input.action_release(a)
	print(label, ": yukseklik %.1f, havada %d kare, inis girdisine cevap %d kare, akis %s" % [top, landed, answer, seen])
	for i in 40: await physics_frame
