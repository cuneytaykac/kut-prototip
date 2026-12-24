extends Node
## Zıplama nesnesinin bütün biçimleri 1. odada yan yana (gerçek oyunda bu kadarı bir araya gelmez), her üç karesiyle; ardından seçim sayımı.
## bash cesit.sh → $S/bak/cesit_1..3.png ve sayım satırları

const SAFE_MARK := "kut_demo"
const LOOKS := ["leap_tree", "leap_bow", "leap_tree_b", "leap_bow_b", "leap_tree_c"]
const PLACES := [514.0, 594.0, 727.0, 812.0, 894.0]
const DRAWS := 1000


func _ready() -> void:
	if not OS.get_user_data_dir().contains(SAFE_MARK):
		print("DURDU: kullanıcı klasörü ayrı değil")
		get_tree().quit(2)
		return
	_shoot.call_deferred()


func _shoot() -> void:
	var out := OS.get_cmdline_user_args()[0]
	var world := (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	await _count(world)
	world.load_room(0)
	for f in 3:
		await get_tree().process_frame
	if world.fight:
		world.fight.process_mode = Node.PROCESS_MODE_DISABLED
	var camera := Camera2D.new()
	camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	add_child(camera)
	var root: Node = null
	for stone: LeapStone in world.find_children("*", "LeapStone", true, false):
		root = stone.get_parent()
		stone.queue_free()
	var stones: Array[LeapStone] = []
	for i in LOOKS.size():
		var stone := (load("res://scenes/leap_stone.tscn") as PackedScene).instantiate() as LeapStone
		stone.look = load("res://data/scenery/%s.tres" % LOOKS[i])
		stone.position = Vector2(PLACES[i], 240.0)
		root.add_child(stone)
		stones.append(stone)
		var greens := Array(Crumbs.colors_of(stone.look.frames[0])).filter(func(c: Color) -> bool: return c.g > c.r * 1.2 and c.b > c.r * 1.2).size()
		var reds := stone.look.cloths.all(func(t: Texture2D) -> bool: return Array(Crumbs.colors_of(t)).all(func(c: Color) -> bool: return c.r > c.b * 1.3 and c.r > c.g * 1.3))
		print("BICIM %s | bez al: %s | turkuaz: %d | tuval %s" % [stone.look.resource_name, reds, greens, stone.look.frames[0].get_size()])
	world.player.position = Vector2(558.0, 240.0)
	camera.position = Vector2(476.0, 2.0)
	for shot in 3:
		for f in 40 if shot == 0 else 2:
			await get_tree().process_frame
			camera.make_current()
		if shot:
			for stone: LeapStone in stones:
				(stone.get_node(^"Body/Picture") as Sprite2D).texture = stone.look.frames[shot]
				stone.cloth.texture = stone.look.cloths[shot]
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/cesit_%d.png" % [out, shot + 1])
	get_tree().quit()


## Aynı ekrana sığan iki yerde aynı biçim ne sıklıkta çıkıyor, toprakta ağacın payı kaç
func _count(world: SteppeTrial) -> void:
	var look: RoomLook = world.loader.room_looks["Steppe1_Fight"]
	var trees := 0
	var soil := 0
	var small := Vector2i.ZERO
	for room in 3:
		world.load_room(room)
		for f in 3:                  # eski oda gerçekten kalksın
			await get_tree().process_frame
		var stones := world.find_children("*", "LeapStone", true, false).filter(func(s: LeapStone) -> bool: return not s.is_queued_for_deletion())
		var planks := stones.map(func(s: LeapStone) -> bool: return world.smash.ground.is_plank(s.position))
		var same := {}
		for draw in DRAWS:
			var picks := []
			for i in stones.size():
				var one := look.leap(planks[i], hash([draw * 7919, world.loader.ldtk_path, stones[i].position]))
				picks.append(one)
				soil += int(not planks[i])
				if draw < 40:            # check_steppe'nin baktığı kadarı
					small += Vector2i(int(not planks[i] and one.place == LeapLook.Place.SOIL), int(not planks[i]))
				trees += int(not planks[i] and one.place == LeapLook.Place.SOIL)
			for a in stones.size():
				for b in range(a + 1, stones.size()):
					var gap: Vector2 = (stones[a].position - stones[b].position).abs()
					if gap.x < 440.0 and gap.y < 200.0:
						var key := "%d. oda %s - %s" % [room + 1, stones[a].position, stones[b].position]
						same[key] = same.get(key, 0) + int(picks[a] == picks[b])
		for key: String in same:
			print("SAYIM %s aynı biçim %%%.0f" % [key, 100.0 * same[key] / DRAWS])
	print("SAYIM toprakta ağaç %%%.1f, ilk 40 koşuda %d / %d = %.3f" % [100.0 * trees / soil, small.x, small.y, small.x / float(small.y)])
