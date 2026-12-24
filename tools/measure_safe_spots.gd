extends "res://tools/check_steppe.gd"
## Kül Bozkırı denemesinde güvenli nokta arar: basılan her yerde, 32 birimde bir, hiçbir şey yapmadan 8 sn durur. Düşmanın onu
## gördüğü hâlde vuramadığı yerleri yazar; oradan kılıç sallayınca düşmana işliyor mu, düşman karşılık veriyor mu, ona da bakar.
## Yalnız ölçer. Pencere açmaz, bir oda bir dakikadan kısa sürer.
## godot --headless --fixed-fps 60 --path . res://tools/measure_safe_spots.tscn -- <oda 1-3>

const GAP := 32.0
const GRID := 16.0
const STAY := 8 * 60
const SEEN_LONG := 120                       ## Bu kadar kare görülüp hiç vurulmadıysa güvenli sayılır
const BODY := Vector2(14, 30)
const GATHER := 120                          ## Vurmadan önce düşmanların toplanması için beklenen kare
const SWING := 5 * 60


func _run() -> void:
	var room := int(OS.get_cmdline_user_args()[0]) - 1
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _open_room(room)
	var spots := _floors()
	var hit := 0
	var unseen: Array[Vector2] = []
	var safe: Array[String] = []
	for spot: Vector2 in spots:
		seed(int(spot.x) * 1000 + int(spot.y))
		await _open_room(room)
		player.place_at(spot)
		var seen: Dictionary[String, int] = {}
		var longest := 0
		var hits := 0
		for tick in STAY:
			await _frames(1)
			for enemy: Enemy in _living():
				if enemy.awareness and enemy.awareness.sees and enemy.awareness.is_fighting():
					var kind := "Okcu" if enemy is KormosArcher else ("Domuz" if enemy is Boar else "Kormos")
					seen[kind] = seen.get(kind, 0) + 1
					longest = maxi(longest, seen[kind])
			if player.health.hp < player.health.max_hp:
				hits += 1
				player.health.fill()
		if hits > 0:
			hit += 1
		elif longest < SEEN_LONG:
			unseen.append(spot)
		else:
			safe.append("%s gorulme %s, oradan vurunca %s" % [spot, seen, await _swing_from(room, spot)])
	print("SONUC: oda %d, %d yer: %d vurulur, %d gorulmez, %d gorulur ama vurulmaz" % [room + 1, spots.size(), hit, unseen.size(), safe.size()])
	for line: String in safe:
		print("GUVENLI ", line)
	print("GORULMEZ ", unseen)
	get_tree().quit()


## Yerine sabitlenmiş oyuncu en yakın düşmana kılıç sallar (hamle onu basamaktan aşağı taşımasın). Dönen: verdiği hasar, yediği darbe
func _swing_from(room: int, spot: Vector2) -> Dictionary[String, int]:
	await _open_room(room)
	player.place_at(spot)
	await _frames(GATHER)
	player.health.fill()
	var crowd := _living()
	var before := 0
	for enemy: Enemy in crowd:
		before += enemy.hp
	var hits := 0
	for tick in SWING:
		var near := _living()
		if near.is_empty():
			break
		near.sort_custom(func(one: Enemy, other: Enemy) -> bool: return one.global_position.distance_to(spot) < other.global_position.distance_to(spot))
		player.facing = signf(near[0].global_position.x - player.global_position.x)
		if tick % 12 == 0:
			Input.action_press(&"attack")
		elif tick % 12 == 3:
			Input.action_release(&"attack")
		await _frames(1)
		player.global_position = spot
		if player.health.hp < player.health.max_hp:
			hits += 1
			player.health.fill()
	Input.action_release(&"attack")
	var left := 0
	for enemy: Enemy in crowd.filter(is_instance_valid):
		left += maxi(enemy.hp, 0)
	return {"hasar": before - left, "darbe": hits}


## Gövdenin sığdığı bütün üst yüzler
func _floors() -> Array[Vector2]:
	var found: Array[Vector2] = []
	var space := world.get_world_2d().direct_space_state
	var end := Vector2(960, 544)
	var x := GAP / 2.0
	while x < end.x:
		var y := GRID
		while y <= end.y:
			var top := space.intersect_ray(PhysicsRayQueryParameters2D.create(Vector2(x, y - 3.0), Vector2(x, y + 3.0), 1))
			if not top.is_empty() and absf((top.position as Vector2).y - y) < 0.6 and _fits(space, Vector2(x, y)):
				found.append(Vector2(x, y))
			y += GRID
		x += GAP
	return found


func _fits(space: PhysicsDirectSpaceState2D, foot: Vector2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	var box := RectangleShape2D.new()
	box.size = BODY - Vector2.ONE
	query.shape = box
	query.transform = Transform2D(0.0, foot - Vector2(0.0, BODY.y / 2.0 + 1.0))
	query.collision_mask = 1
	return space.intersect_shape(query, 1).is_empty()
