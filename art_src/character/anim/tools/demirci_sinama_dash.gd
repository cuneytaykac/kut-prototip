extends SceneTree
## Dash sınaması (başsız): yerde, koşarken ve havada dash; klip akışı, dash süresi ve vuruştan sonra dash.
const DASH := 1      # Player.State.DASH; tür burada anılırsa betik autoload yüklenmeden derlenir
class Late extends Node:
	signal done
	func _process(_d: float) -> void: done.emit()
var p: Node
var late := Late.new()
var home: Vector2
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var room: Node = load("res://scenes/test_room.tscn").instantiate()
	root.add_child(room)
	current_scene = room
	p = room.get_node("Player")
	late.process_priority = 1000
	root.add_child(late)
	for i in 60: await physics_frame
	home = p.global_position
	print("dash suresi ", p.dash.dash_duration)
	await _test("durarak", {0: ["dash"]}, {3: ["dash"]})
	await _test("kosarken", {0: ["move_right"], 25: ["dash"]}, {28: ["dash"], 60: ["move_right"]})
	await _test("sola kosarken", {0: ["move_left"], 25: ["dash"]}, {28: ["dash"], 60: ["move_left"]})
	await _test("havada", {0: ["jump"], 12: ["dash"]}, {15: ["dash"], 20: ["jump"]})
	await _test("vurus toparlanmasinda", {0: ["attack"], 12: ["dash"]}, {3: ["attack"], 15: ["dash"]})
	quit()
func _test(label: String, down: Dictionary, up: Dictionary) -> void:
	var seen: Array = []
	var wrong := 0
	var n := 0
	p.global_position = home      # her deneme aynı açık yerden başlar
	p.velocity = Vector2.ZERO
	p.facing = 1.0
	for i in 20: await physics_frame
	var x0: float = p.global_position.x
	var wall := false
	for t in 80:
		for a: String in down.get(t, []): Input.action_press(a)
		for a: String in up.get(t, []): Input.action_release(a)
		await late.done
		var c: StringName = p.visual.clip.clip_name
		if (p.state == DASH) != (c == &"dash"): wrong += 1
		if c == &"dash":
			n += 1
			wall = wall or p.is_on_wall()
		var s := "%s:%d" % [c, p.visual.frame] if c != &"idle" and not (c == &"run" and seen and String(seen[-1][0]).begins_with("run")) else String(c)
		if seen.is_empty() or seen[-1][0] != s: seen.append([s, 0])
		seen[-1][1] += 1
	print(label, ": dash karesi ", n, ", yanlis kare ", wrong, ", duvar ", wall, ", yol %.0f" % (p.global_position.x - x0), ", akis ", seen)
	for i in 40: await physics_frame
