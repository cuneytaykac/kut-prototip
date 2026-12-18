extends SceneTree
## Vuruş sınaması (başsız): kombo, tek vuruş, havada vuruş, toparlanmada atılma; klip akışı ve isabet anında görünen kare.
const CLIPS := [&"attack_1", &"attack_2", &"attack_3"]
const HIT := [2, 1, 2]
## Karenin sonunda (animatör ve görsel işledikten sonra) haber verir; process_frame sinyali onlardan önce gelir
class Late extends Node:
	signal done
	func _process(_d: float) -> void: done.emit()
var p: Node
var late := Late.new()
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var room: Node = load("res://scenes/test_room.tscn").instantiate()
	root.add_child(room)
	current_scene = room
	p = room.get_node("Player")
	late.process_priority = 1000
	root.add_child(late)
	p.combat.hit_landed.connect(func(_s: AttackStep) -> void: print("  isabet: ", p.visual.clip.clip_name, p.visual.frame))
	for i in 60: await physics_frame
	var sure := {}
	for c: CharacterClip in p.visual.sprites.clips:
		var ms := 0
		for m in c.frame_ms: ms += m
		sure[c.clip_name] = ms
	for i in 3:
		var s: AttackStep = p.combat.combo.steps[i]
		print(CLIPS[i], " klip ", sure[CLIPS[i]], " ms, kod ", roundi((s.startup + s.active) * 1000), " ms; toparlanma klip ", sure[StringName(CLIPS[i] + "_rec")], " ms, kod ", roundi(s.recovery * 1000), " ms")
	await _test("kombo", 75, func(t: int) -> void: if t % 8 == 0 and t < 45: _tap("attack"))
	await _test("tek vurus", 40, func(t: int) -> void: if t == 0: _tap("attack"))
	await _test("havada vurus", 60, func(t: int) -> void:
		if t == 0: Input.action_press("jump")
		if t == 10: _tap("attack")
		if t == 25: Input.action_release("jump"))
	await _test("toparlanmada atilma", 45, func(t: int) -> void:
		if t == 0: _tap("attack")
		if t == 12: _tap("dash"))
	var hedef: Node2D = current_scene.get_node("Dummy1")
	p.global_position = hedef.global_position + Vector2(-26, 0)
	p.facing = 1.0
	await _test("kuklaya kombo", 80, func(t: int) -> void: if t % 8 == 0 and t < 45: _tap("attack"))
	quit()
func _tap(action: String) -> void:
	Input.action_press(action)
	await physics_frame
	await physics_frame
	Input.action_release(action)
func _test(label: String, frames: int, act: Callable) -> void:
	print(label)
	var seen: Array = []
	var wrong := 0
	var active := 0
	for t in frames:
		act.call(t)
		await late.done
		var s := "%s:%d" % [p.visual.clip.clip_name, p.visual.frame]
		if p.visual.clip.clip_name in [&"run", &"idle"]: s = String(p.visual.clip.clip_name)
		if seen.is_empty() or seen[-1][0] != s: seen.append([s, 0])
		seen[-1][1] += 1
		if p.combat.phase == PlayerCombat.Phase.ACTIVE:
			active += 1
			if p.visual.clip.clip_name != CLIPS[p.combat._index] or p.visual.frame < HIT[p.combat._index]: wrong += 1
	print("  akis ", seen)
	print("  vurus alani acikken yanlis kare: ", wrong, " / ", active)
	for a: String in ["attack", "jump", "dash"]: Input.action_release(a)
	for i in 40: await physics_frame
