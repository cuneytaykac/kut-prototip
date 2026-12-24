extends Node
## Kül Bozkırı denemesi (scenes/trial/steppe.tscn), pencere açmaz: oda, zemin, basamak, arka plan katları, yüksek oda, geçiş, ölüm.
## Dövüşü check_steppe_fight dener; ortak yardımcılar burada.
## Kullanıcının kaydına yazmasın diye AYRI bir kullanıcı klasörüyle çalıştırılır; kayıt bulursa çıkar.
## godot --headless --fixed-fps 60 --path . res://tools/check_steppe.tscn

const ENTRANCES: Array[PackedScene] = [preload("res://scenes/trial/slam_entrance.tscn"), preload("res://scenes/trial/mountain_entrance.tscn")]    ## Oyundaki Çakılanlar; dağdan inen dosyada durur
const SCENE := "res://scenes/trial/steppe.tscn"
const FLOOR := 240.0
const VIEW := Vector2(480, 270)
const PLAIN := "Plain"                   ## Denetimin eklediği, görünüşü verilmemiş ikinci oda

const START := 40.0                      ## Oyuncu her odada solda başlar
const PROP_COUNTS: Array[int] = [11, 10, 23]
const PLANK_COUNTS: Array[int] = [0, 0, 1]   ## Kendi resmiyle çizilen katı tahta
const STONE_COUNTS: Array[int] = [3, 4, 4]
const WINDY: Array[String] = ["plain_far", "plain_grass", "grass_front", "mountain_smoke", "smoke_far", "blown_far", "blown_mid"]
const PLANK_LEAPS: Array[String] = ["2 (320.0, 176.0)", "2 (480.0, 160.0)", "3 (504.0, 160.0)"]      ## Tahtada duran sıçrama nesneleri
const TALL := 2                          ## Bir ekrandan yüksek oda
const SKY_STEP := 221.0                  ## Gök resminin düz renge geçtiği yer: ovanın arkasında kalmalı

var errors := ErrorCount.new()
var world: SteppeTrial
var player: Player
var drawn := 0.0                         ## Çizilen kareleri sayan saat (sn): kendi kendine kayan katlar için
var passed := 0
var failed := 0


## Koşu sırasında motorun ve betiklerin yazdığı hatalar (uyarılar sayılmaz)
class ErrorCount extends Logger:
	var total := 0
	var first := ""

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor: bool, type: int, _traces: Array[ScriptBacktrace]) -> void:
		if type != ERROR_TYPE_WARNING:
			total += 1
			if first.is_empty():
				first = "%s:%d %s %s" % [file, line, code, rationale]


func _ready() -> void:
	OS.add_logger(errors)
	if FileAccess.file_exists(Meta.PATH):
		print("DURDU: burada bir kayıt var (", OS.get_user_data_dir(), "). Ayrı kullanıcı klasörüyle çalıştır.")
		get_tree().quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	_check_room()
	_check_ground()
	_check_terrain()
	world.fight.set_physics_process(false)    # arka plana bakılırken kimse gelmesin
	await _check_backdrop()
	await _check_shake()
	await _check_grass()
	await _check_walk()
	await _check_platform()
	await _check_tall_room()
	await _check_leap_looks()
	await _check_floor_life()
	await _check_figures()
	await _check_transition()
	await _check_routes()
	await _check_death()
	await _check_lost_walker()
	_check_other_kormos()
	_finish()


func _process(delta: float) -> void:
	drawn += delta


func _finish() -> void:
	_check("kayda yazilmadi", not FileAccess.file_exists(Meta.PATH))
	_check("hata satiri yok", errors.total == 0, "%d %s" % [errors.total, errors.first])
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


func _check(label: String, ok: bool, value: Variant = "") -> void:
	passed += int(ok)
	failed += int(not ok)
	print("%s  %s  %s" % ["gecti" if ok else "KALDI", label, value])


func _frames(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _until(condition: Callable, limit: int) -> bool:
	for i in limit:
		if condition.call():
			return true
		await _frames(1)
	return condition.call()


func _all(type: String) -> Array[Node]:
	return world._room.find_children("*", type, true, false)


func _camera_corner() -> Vector2:
	return player.camera.get_screen_center_position() - VIEW / 2.0


## Kırıkların kayadan taşan pikselleri: basılan kenarda, görünen yüzün dışında ya da eksilen yerde çizilenler
func _off_rock(cracks: GroundCracks) -> Array[Vector2]:
	var off: Array[Vector2] = []
	for crack: RockCrack in cracks.on_walls() + cracks.on_ground():
		var points := crack._points
		for i in range(0, points.size(), 4):
			for spot: Vector2 in [points[i].lerp(points[i + 2], 0.05), points[i].lerp(points[i + 2], 0.95)]:
				var on_rock := cracks.ground.is_drawn(spot) and cracks.ground.is_drawn(spot - Vector2(0.0, 2.0))
				if crack.side != 0.0:
					on_rock = on_rock and (spot.x - crack.spot.x) * crack.side >= cracks.hollows.face(spot.y, crack.side)
				if not on_rock:
					off.append(spot)
	return off


## Çarpışma kutuları, sıradan bağımsız. Kırılan perde sayılmaz: o zemin değil
func _boxes(root: Node) -> Array:
	var bodies := root.find_children("*", "StaticBody2D", true, false).filter(func(body: Node) -> bool: return not body is CrackedWall)
	var list := bodies.map(func(body: StaticBody2D) -> String:
		return "%s %s" % [body.position, ((body.get_child(0) as CollisionShape2D).shape as RectangleShape2D).size])
	list.sort()
	return list


## Resmi olmayan odadaki tek sıra tahtaların kutusunu, üstü yerinde kalarak resmin derinliğine indirir; kaç tane olduğunu döner
func _thin_planks(plain: Node) -> int:
	var count := 0
	for body: StaticBody2D in plain.find_children("*", "StaticBody2D", true, false):
		if body is CrackedWall:
			continue
		var shape := body.get_child(0) as CollisionShape2D
		var box := shape.shape as RectangleShape2D
		var top := body.position.y - box.size.y / 2.0
		if shape.one_way_collision or not world.smash.ground.is_plank(Vector2(body.position.x, top + 1.0)):
			continue
		box.size.y = GroundSteps.PLANK_DEEP
		body.position.y = top + GroundSteps.PLANK_DEEP / 2.0
		count += 1
	return count


# ---------------- Oda ----------------

func _check_room() -> void:
	_check("ilk oda kuruldu", world.current_index == 0 and world.loader.level_id(0) == "Steppe1_Fight")
	_check("  960 birim, kamera sinirlari oda kadar", player.camera.limit_right == 960 and player.camera.limit_bottom == 272)
	var enemies := _all("CharacterBody2D")
	_check("  tek dusman, Kormos, 42 can", enemies.size() == 1 and enemies[0] is Kormos and (enemies[0] as Kormos).hp == 42, enemies)
	_check("  ilk yarim ekran bos", (enemies[0] as Node2D).position.x >= 240.0 + player.global_position.x, (enemies[0] as Node2D).position.x)
	_check("  gri kutu ve duz renk yok", _all("ColorRect").size() == 1, "yalniz cikisin isareti")
	_check_props(0)


## Süsler plandaki sayıda ve hiçbiri havada durmaz: önde duranın ayağı zeminde, arkadakinin ayağı zeminin bir birim içinde,
## basamağın ayağı basamağa değer, gömülü olan toprağın içindedir
func _check_props(index: int) -> void:
	var painter := _all("GroundPainter")[0] as GroundPainter
	var props := (world._room.get_children() + painter.get_children()).filter(func(node: Node) -> bool: return node is SceneryProp)
	var lost := props.filter(func(prop: SceneryProp) -> bool: return not _is_placed(prop, painter)).map(func(prop: SceneryProp) -> String: return "%s %s" % [prop.texture.resource_path.get_file(), prop.position])
	_check("  susler yerde", props.size() == PROP_COUNTS[index] and lost.is_empty(), [props.size(), lost])
	var stones := world._room.get_children().filter(func(node: Node) -> bool: return node is LeapStone)
	var firm := stones.all(func(stone: LeapStone) -> bool: return is_equal_approx(world.fight._floor_at(stone.position.x, stone.position.y), stone.position.y))
	_check("  sicrama taslari yerde", stones.size() == STONE_COUNTS[index] and firm, stones.size())


func _is_placed(prop: SceneryProp, painter: GroundPainter) -> bool:
	var at := prop.position
	var look: PropLook = world.loader.room_looks[world.loader.level_id(world.current_index)].props.filter(func(one: PropLook) -> bool: return one.texture == prop.texture)[0]
	if look.is_log:                              # kütük duvar: toprağın üstünde, boydan boya duvarın içinde
		return prop.get_parent() == painter and range(4, int(prop.texture.get_height() * prop.scale.y) - 4, 8).all(func(down: int) -> bool: return _is_rock(painter, at + Vector2(0.0, down)))
	if look.buried:
		return prop.get_parent() == painter and prop.get_index() < painter.get_child_count() - 1 and _is_rock(painter, at) and _is_rock(painter, at - Vector2(0.0, 1.0))
	if look.behind and (look.kind.begins_with("ayak_") or look.kind.ends_with("_ayak")):
		return prop.z_index < painter.z_index and range(0, ceili(prop.texture.get_width() * prop.scale.x), 8).any(func(along: int) -> bool: return range(12).any(func(up: int) -> bool: return _is_step(painter, at + Vector2(prop.offset.x * prop.scale.x + along, -up))))
	var sunk := 1.0 if look.behind else 0.0
	return prop.z_index == painter.z_index - int(look.behind) and _is_rock(painter, at) and not _is_rock(painter, at - Vector2(0.0, 2.0)) and is_equal_approx(fmod(at.y, LdtkLevelLoader.GRID), sunk)


## Ayağın değdiği: katı hücre ya da basamağın hücresinden aşağı sarkan resmi
func _is_step(painter: GroundPainter, at: Vector2) -> bool:
	var ground := world.loader.room_looks[world.loader.level_id(world.current_index)].ground
	var drawn := ground.rock_steps + ground.plank_steps
	return _is_rock(painter, at) or painter._strokes.any(func(stroke: Dictionary) -> bool: return stroke["texture"] in drawn and Rect2(stroke["place"]).has_point(at))


func _is_rock(painter: GroundPainter, at: Vector2) -> bool:
	return painter._solid(floori(at.x / LdtkLevelLoader.GRID), floori(at.y / LdtkLevelLoader.GRID))


func _check_ground() -> void:
	var plain := Node2D.new()
	var looks := world.loader.room_looks
	world.loader.room_looks = {}
	world.loader.build(world.current_index, plain, {}, Color.BLACK)
	world.loader.room_looks = looks
	var thin := _thin_planks(plain)
	_check("carpisma, gorunusu olmayan odayla ayni; yalniz tahtanin kutusu resmi kadar", _boxes(plain) == _boxes(world._room) and thin == PLANK_COUNTS[world.current_index], [_boxes(plain).size(), thin])
	plain.free()
	var painter := _all("GroundPainter")[0] as GroundPainter
	if thin > 0:
		var drawn := _thickness(painter._look.plank_steps[0]) / painter._look.pixels_per_unit
		_check("    kutunun kalinligi, cizilen tahtaninki (en cok 1,5 birim fark)", absf(GroundSteps.PLANK_DEEP - drawn) <= 1.5, [GroundSteps.PLANK_DEEP, drawn])
	_check("  cikis isareti gorunmez ama calisir", not (_all("RoomExit")[0] as RoomExit).visible)
	_check("  boyanan zemin carpismayla ayni, yan sinirlar duvar gibi cizilmez", _body_matches(painter))
	var painted := Rect2(painter._strokes[0]["place"])
	for stroke: Dictionary in painter._strokes:
		painted = painted.merge(stroke["place"])
	var room := Vector2(painter._width, painter._height) * LdtkLevelLoader.GRID
	_check("  zemin oda kenarindan tasar: sarsintida altindan ova gorunmez", painted.position.x <= -8.0 and painted.end.x >= room.x + 8.0 and painted.end.y >= room.y + 8.0, painted)


## Resmin gövdesi kaç satır: en geniş satırın yarısından dolu olanlar (ot ve sarkan ip sayılmaz)
func _thickness(texture: Texture2D) -> int:
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	var rows: Array[int] = []
	for y in image.get_height():
		rows.append(range(image.get_width()).filter(func(x: int) -> bool: return image.get_pixel(x, y).a > 0.5).size())
	return rows.filter(func(width: int) -> bool: return width > rows.max() * 0.5).size()


## Dolgunun kapladığı hücreler = katı hücreler (sınır sütunu komşusu gibi)
func _body_matches(painter: GroundPainter) -> bool:
	var painted: Dictionary[Vector2i, bool] = {}
	for stroke: Dictionary in _strokes(painter, painter._look.body):
		var place: Rect2 = stroke["place"]
		for y in range(floori(place.position.y / 16.0), ceili(place.end.y / 16.0)):
			painted[Vector2i(int(place.position.x / 16.0), y)] = true
	for step: GroundSteps.Step in painter._steps:
		var span := Rect2(Vector2(step.cell) * 16.0, Vector2(step.count, 1) * 16.0)
		for stroke: Dictionary in _strokes(painter, (painter._look.plank_steps if step.is_plank else painter._look.rock_steps)[step.count - 2]):
			var place: Rect2 = stroke["place"]
			if place.position.x <= span.position.x and place.end.x >= span.end.x and place.end.y >= span.position.y + 8.0 and absf(place.position.y - span.position.y) < 4.0:
				for i in step.count:
					painted[step.cell + Vector2i(i, 0)] = true
	for y in painter._height:
		for x in painter._width:
			var value := int(painter._cells[y * painter._width + clampi(x, 1, painter._width - 2)])
			if painted.has(Vector2i(x, y)) != (GroundPainter.is_solid(value) or value == GroundPainter.PLATFORM):
				return false
	return true


func _strokes(painter: GroundPainter, texture: Texture2D) -> Array[Dictionary]:
	return painter._strokes.filter(func(stroke: Dictionary) -> bool: return stroke["texture"] == texture)


## Küçük örnek: basamak, havada platform, çatlak taban, arka duvar
func _check_terrain() -> void:
	var rows := ["........", "..11....", "........", "113333..", "113333.1", "11222211"]
	var cells := []
	for row: String in rows:
		for letter in row:
			cells.append(0 if letter == "." else int(letter))
	var look := (load("res://data/scenery/steppe_look.tres") as RoomLook).ground     # tek resimlik basamağı olmayan görünüş
	var painter := GroundPainter.new()
	painter.setup(look, {"__cWid": 8, "__cHei": 6, "intGridCsv": cells}, 16)
	_check("ornek zemin: dolgu", _body_matches(painter))
	var tops := _strokes(painter, look.top).map(func(s: Dictionary) -> Rect2: return s["place"])
	_check("  ust kenar: platform, sol yar, sagdaki duz", tops.size() == 3 and tops[0].position == Vector2(32, 16) and tops[1].position == Vector2(-8, 48) and tops[2].position == Vector2(96, 80), tops)
	var cracked := _strokes(painter, look.cracked_top)
	_check("  catlak taban ayri resim", cracked.size() == 1 and cracked[0]["place"].position == Vector2(32, 80) and is_equal_approx(cracked[0]["place"].size.x, 64.0), cracked.size())
	_check("  arka duvar 8 hucre, basilmaz", _strokes(painter, look.back).size() == 4 and _strokes(painter, look.back_lip).size() == 1 and not GroundPainter.is_solid(GroundPainter.BACK))
	_check("  yan yuzler: platformun solu; sagi ve yar", _strokes(painter, look.left).size() == 1 and _strokes(painter, look.right).size() == 3)
	_check_shade(painter, look)
	_check("  duvar dibine kul", painter._strokes.filter(func(s: Dictionary) -> bool: return s["texture"] in look.left_heaps).size() == 1)
	_check("  basamak ve derinlik verilmeyen gorunus eskisi gibi", painter._steps.is_empty() and painter.get_child_count() == 0)
	painter.free()
	_check_steps()


## Tek sıra basamak kendi resmiyle: 3 hücre tahta, 4 hücre kaya, iki kayanın arasındaki geçilen basamak tahta
func _check_steps() -> void:
	var rows := ["............", "..111.1111..", "............", "1144111.....", "11..111.....", "111111111111", "111111111111", "111111111111", "111111111111"]
	var cells := []
	for row: String in rows:
		for letter in row:
			cells.append(0 if letter == "." else int(letter))
	var look := world.loader.room_looks["Steppe1_Fight"].ground
	var painter := GroundPainter.new()
	painter.setup(look, {"__cWid": 12, "__cHei": 9, "intGridCsv": cells}, 16)
	var found := painter._steps.map(func(step: GroundSteps.Step) -> Array: return [step.cell, step.count, step.is_plank])
	_check("  basamaklar: 3 hucre tahta, 4 hucre kaya, iki kaya arasi tahta", found == [[Vector2i(2, 1), 3, true], [Vector2i(6, 1), 4, false], [Vector2i(2, 3), 2, true]], found)
	_check("    her biri tek resim, altinda dolgu yok", _strokes(painter, look.plank_steps[1]).size() == 1 and _strokes(painter, look.rock_steps[2]).size() == 1 and _strokes(painter, look.plank_steps[0]).size() == 1
		and _strokes(painter, look.body).all(func(s: Dictionary) -> bool: return s["place"].position.y >= 48.0) and _body_matches(painter))
	var tops := _strokes(painter, look.top).map(func(s: Dictionary) -> Rect2: return s["place"])
	_check("    toprak kabuk yalniz kayada; tahtanin yanindaki kaya kendi kenarini alir", tops.size() == 5 and tops[0].position.x == 96.0 and tops[1].end.x == 32.0 and tops[2].position.x == 64.0, tops)
	var depth := painter.get_child(-1) as GroundDepth
	var shades := depth.texture.get_image() if depth else null
	var dark := func(cell: Vector2i) -> float: return shades.get_pixelv((cell + Vector2i.ONE * GroundDepth.SPARE) * GroundDepth.FINE).a
	_check("    toprak derine indikce koyulur, basilan kenari acik", depth != null and dark.call(Vector2i(8, 5)) < 0.05 and dark.call(Vector2i(8, 6)) > dark.call(Vector2i(8, 5)) and dark.call(Vector2i(8, 8)) > dark.call(Vector2i(8, 6)) and dark.call(Vector2i(8, 8)) <= look.depth_color.a, range(5, 9).map(func(y: int) -> float: return dark.call(Vector2i(8, y))) if depth else [])
	painter.free()


## Asıl zemin 5. satır: iki satır yukarıda güneş gören hâl, zeminde koyusu biner
func _check_shade(painter: GroundPainter, look: GroundLook) -> void:
	var dark: Dictionary[float, PackedColorArray] = {}
	for stroke: Dictionary in _strokes(painter, look.body_dark):
		dark[floorf(stroke["place"].position.y / 16.0)] = stroke["colors"]
	_check("  yukarisi gunesli, asagisi koyu", not dark.has(1.0) and is_zero_approx(dark[3.0][0].a) and is_equal_approx(dark[4.0][0].a, 0.2) and is_equal_approx(dark[5.0][0].a, 0.75) and is_equal_approx(dark[5.0][3].a, 1.0), dark.keys())
	_check("  derinde isik azalir", painter._light(1, 5) == 1.0 and painter._light(1, 6) < 1.0, painter._light(1, 6))
	var inside := _strokes(painter, look.body).all(func(s: Dictionary) -> bool: return s["place"].position.y != 48.0)
	_check("  dolgu acik kenardan iceride", inside)


# ---------------- Arka plan ----------------

func _check_backdrop() -> void:
	var look := world.loader.room_looks["Steppe1_Fight"]
	var planes := _all("Parallax2D")
	_check("arka plan: her kat bir dugum", planes.size() == look.layers.size() and planes.size() == 26, planes.size())
	var ordered := true
	for i in look.layers.size():
		var order := look.layers[i].order
		ordered = ordered and (order > 0 if look.layers[i].resource_name == "grass_front" else order < LdtkLevelLoader.SCENERY_Z) and (i == 0 or order > look.layers[i - 1].order)
	_check("  sirasi: hepsi zeminin arkasinda, yalniz on ot onde", ordered)
	var starts: Array[Vector2] = []
	var from := _camera_corner()
	for plane: Parallax2D in planes:
		starts.append(plane.get_child(0).global_position)
	player.place_at(Vector2(900.0, FLOOR))
	await _frames(5)
	var moved := _camera_corner() - from
	_check("  kamera kaydi", moved.x > 400.0, moved)
	for i in planes.size():
		var layer := look.layers[i]
		var plane := planes[i] as Parallax2D
		var slide := (plane.get_child(0) as Node2D).global_position.x - starts[i].x - moved.x * (1.0 - layer.follow)
		if layer.repeats:
			slide = wrapf(slide, -layer.size().x / 2.0, layer.size().x / 2.0)
		_check("  %s: kayma orani %.2f" % [layer.resource_name, layer.follow], absf(slide - layer.drift * 5.0 / 60.0) < 0.5, "%.2f" % slide)
		var corner := (plane.get_child(0) as Node2D).global_position - _camera_corner()
		var reach := (plane.repeat_times - 1) / 2.0 * plane.repeat_size.x
		if layer.repeats:
			_check("    ekranin iki ucunu da kaplar", corner.x - reach <= 0.0 and corner.x + layer.size().x + reach >= VIEW.x)
	var sky := look.layers[0]
	var plain := look.layers[look.layers.find_custom(func(layer: BackdropLayer) -> bool: return layer.resource_name == "plain_mid")]
	var above := Vector2(VIEW.x, plain.spot.y + 30.0)                  # altını ova kapatır
	_check("  gok, ovanin arkasina kadar butun ekrani kaplar", Rect2(sky.spot, sky.size()).encloses(Rect2(Vector2.ZERO, above)) and plain.spot.y + plain.size().y >= FLOOR + 10.0 and sky.follow == 0.0, [sky.spot, sky.size(), plain.spot, plain.size()])
	var clouds := look.layers.find_custom(func(layer: BackdropLayer) -> bool: return layer.resource_name == "clouds")
	var cloud := planes[clouds].get_child(0) as Node2D
	var before := cloud.global_position.x
	await _frames(120)
	var round := look.layers[clouds].size().x
	var drifted := wrapf(cloud.global_position.x - before, -round / 2.0, round / 2.0)            # başa dönmüş olabilir
	_check("  bulut kendi kendine kayar", absf(drifted - look.layers[clouds].drift * 2.0) < 0.2, "%.2f birim / 2 sn" % drifted)
	var pictures := planes.map(func(plane: Node) -> CanvasItem: return plane.get_child(0))
	_check("  arka plan yumusak suzgecle, zemin ve susler keskin", pictures.all(func(item: CanvasItem) -> bool: return item.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR) and (_all("GroundPainter") + _all("SceneryProp")).all(func(item: CanvasItem) -> bool: return item.texture_filter == CanvasItem.TEXTURE_FILTER_PARENT_NODE))
	var glow := pictures[look.layers.find_custom(func(layer: BackdropLayer) -> bool: return layer.resource_name == "mountain_glow")] as CanvasItem
	var seen: Array[float] = []
	for i in 62:
		await _frames(5)
		seen.append(glow.modulate.a)
	_check("  dagin isigi nefes alir", absf(seen.min() - 0.58) < 0.02 and absf(seen.max() - 1.0) < 0.02, "%.2f-%.2f" % [seen.min(), seen.max()])
	var windy := look.layers.filter(func(layer: BackdropLayer) -> bool: return layer.material != null)
	var moved_by_wind := windy.filter(func(layer: BackdropLayer) -> bool: return layer.resource_name in WINDY)
	var shaders := moved_by_wind.map(func(layer: BackdropLayer) -> Shader: return (layer.material as ShaderMaterial).shader) + [(look.prop("grass", 0.0).material as ShaderMaterial).shader, GrassField.SHADER]
	_check("  ruzgar: ova, on ot, duman, yer kulu, ot susu, yurunen ot; hepsi ayni ruzgari okur", windy.size() == 14 and moved_by_wind.size() == WINDY.size() and shaders.all(func(shader: Shader) -> bool: return shader.code.contains("wind.gdshaderinc")), windy.size())
	for layer: BackdropLayer in windy:
		var span: Variant = (layer.material as ShaderMaterial).get_shader_parameter(&"span")
		if span != null:
			_check("  %s: dalga, katin hizinda; ek yerinde kopmaz" % layer.resource_name, is_zero_approx(fmod(span, 1920.0)) and absf(layer.size().x / layer.follow / span - 1.0) < 0.1, span)
	var grass := look.layers[-1]
	_check("  on ot ayagi ortmez", grass.spot.y > FLOOR, grass.spot.y)


## Sarsıntı ve parry itmesi bütün görüntüyü birlikte oynatır; ölçü 1080p pikseli
func _check_shake() -> void:
	var layers := world.loader.room_looks["Steppe1_Fight"].layers
	var pushes: Dictionary[String, Callable] = {
		"sarsinti": func() -> void: Events.screen_shake_requested.emit(4.0, 0.3),
		"parry itmesi": func() -> void: player.fx.jolt(Vector2(-1.0, 0.35), 6.0, 0.3),
	}
	await _frames(30)
	for push: String in pushes:
		var still := _seen_at()
		var most := 0.0
		var worst := 0.0
		var which := ""
		var start := drawn
		pushes[push].call()
		for i in 18:
			await get_tree().process_frame
			var now := _seen_at()
			var ground := now[-1] - still[-1]
			most = maxf(most, maxf(absf(ground.x), absf(ground.y)))
			for k in layers.size():
				var own := Vector2(layers[k].drift * (drawn - start) * 4.0, 0.0)      # bulut ve kül zaten sürüklenir: çizilen süre kadar
				var gap := _turned(now[k] - still[k] - ground - own, layers[k])
				if maxf(absf(gap.x), absf(gap.y)) > worst:
					worst = maxf(absf(gap.x), absf(gap.y))
					which = layers[k].resource_name
		_check("%s: butun katlar zeminle ayni kayar (fark en cok 1 piksel)" % push, most > 4.0 and worst <= 1.0, "zemin %.1f, en buyuk fark %.2f %s" % [most, worst, which])
		await _frames(30)
	await get_tree().create_timer(0.02).timeout  # geçiş gibi kare sonunda kurulur: katlar o karede _process görmez
	world.load_room(0)
	world.fight.set_physics_process(false)
	player.place_at(Vector2(900.0, FLOOR))
	await get_tree().process_frame
	var first := _seen_at()
	var start := drawn
	await _frames(3)
	var later := _seen_at()
	_check("oda kurulunca katlar ilk karede yerinde", range(layers.size()).all(func(k: int) -> bool: return _turned(later[k] - first[k] - Vector2(layers[k].drift * (drawn - start) * 4.0, 0.0), layers[k]).length() <= 1.0) and first[-1].distance_to(later[-1]) <= 1.0)


## Yana dönen katta tam tur kayma sayılmaz
func _turned(gap: Vector2, layer: BackdropLayer) -> Vector2:
	var turn := layer.size().x * 4.0
	return Vector2(wrapf(gap.x, -turn / 2.0, turn / 2.0), gap.y) if layer.repeats else gap


## Katların, en sonda da zeminin ekrandaki yeri (1080p pikseli)
func _seen_at() -> Array[Vector2]:
	var places: Array[Vector2] = []
	var onto := get_viewport().canvas_transform
	for plane: Node in _all("Parallax2D"):
		places.append(onto * (plane.get_child(0) as Node2D).global_position * 4.0)
	places.append(onto * (_all("GroundPainter")[0] as Node2D).global_position * 4.0)
	return places


## Çakılmanın otu: yalnız çevresi yatar, sonra kendi rüzgârına döner. Burada gölgelendiriciye giden sayılara
## bakılır (başsız koşuda resim çizilmez); piksel ölçümü tools/demo_shake "ot 1" ile "ot 0" filmlerinin farkıdır.
func _check_grass() -> void:
	var leaning: Array[ShaderMaterial] = []
	for node: Node in get_tree().get_nodes_in_group(Backdrop.SWAYING):
		leaning.append((node as CanvasItem).material as ShaderMaterial)
	var place := Vector2(900.0, FLOOR)
	get_tree().call_group(Backdrop.GROUP, &"bend_grass", place, 0.9, 0.5)
	await _frames(6)
	var local := leaning.all(func(shaded: ShaderMaterial) -> bool:
		var gusts: Variant = shaded.get_shader_parameter(&"gusts")
		var reach: Variant = shaded.get_shader_parameter(&"gust_reach")
		return gusts is PackedVector4Array and Vector2(gusts[0].x, gusts[0].y) == place and gusts[0].w > 0.0 and reach <= 60.0)
	_check("cakilinca ot: dalga cakilan yerde, 60 birimde biter; 100 birim otesi degismez", local and leaning.size() >= 2, leaning.size())
	_check("  butun otu birden yatiran deger yok", leaning.all(func(shaded: ShaderMaterial) -> bool: return shaded.shader.get_shader_uniform_list().all(func(entry: Dictionary) -> bool: return entry.name != "gust")))
	await _frames(40)
	_check("  sonra kendi ruzgarina doner", leaning.all(_is_calm))
	get_tree().call_group(Backdrop.GROUP, &"bend_grass", place, 0.9, 0.5)
	await _frames(3)
	world.load_room(0)
	world.fight.set_physics_process(false)
	await _frames(3)
	_check("  yarim kalan dalga yeni odaya gecmez", leaning.all(_is_calm))


func _is_calm(shaded: ShaderMaterial) -> bool:
	var gusts: Variant = shaded.get_shader_parameter(&"gusts")
	return gusts is PackedVector4Array and Array(gusts).all(func(gust: Vector4) -> bool: return gust.w == 0.0)


# ---------------- Oynanış ----------------

func _check_walk() -> void:
	await _quiet_room(0)
	player.place_at(Vector2(START, 208.0))
	await _frames(5)
	_check("zemine basiyor", player.is_on_floor() and absf(player.global_position.y - 208.0) < 0.5, player.global_position)
	Input.action_press(&"move_right")
	var grounded := true
	for i in 60:
		await _frames(1)
		grounded = grounded and player.is_on_floor()
	Input.action_release(&"move_right")
	_check("  yururken hep yerde", grounded and player.global_position.x > 150.0, player.global_position)
	Input.action_press(&"move_left")
	await _frames(150)
	Input.action_release(&"move_left")
	_check("  sol sinirdan cikamaz", player.global_position.x > 16.0 and player.is_on_floor(), player.global_position)


## Sıçrama nesnesi yere uyar: tahtada yalnız yay, toprakta çoğunlukla ağaç. Koşu boyunca aynı kalır, R'de yeniden seçilir
func _check_leap_looks() -> void:
	var looks := world.loader.room_looks["Steppe1_Fight"]
	var on_plank: Dictionary[String, bool] = {}
	var trees := 0
	var on_soil := 0
	var wrong: Array[String] = []
	var twins: Array[String] = []            # komşu iki nesne aynı biçimde
	var pairs := 0
	var shapes: Dictionary[LeapLook, int] = {}
	for draw in 40:
		world.loader.run_seed = draw * 7919
		for index in 3:
			world.load_room(index)
			var stones := _leaps()
			for i in stones.size():
				for k in i:
					if stones[i].position.distance_to(stones[k].position) <= RoomLook.LEAP_NEAR:
						pairs += 1
						if stones[i].look == stones[k].look:
							twins.append("%d %s %s" % [index + 1, stones[i].position, stones[k].position])
			for stone: LeapStone in stones:
				shapes[stone.look] = shapes.get(stone.look, 0) + 1
				var plank := world.smash.ground.is_plank(stone.position)
				on_plank["%d %s" % [index + 1, stone.position]] = plank
				if plank and stone.look.place == LeapLook.Place.SOIL:
					wrong.append("%d %s" % [index + 1, stone.position])
				on_soil += int(not plank)
				trees += int(not plank and stone.look.place == LeapLook.Place.SOIL)
		await _frames(1)
	var planks := on_plank.keys().filter(func(place: String) -> bool: return on_plank[place])
	_check("sicrama nesnesi: tahtada hic agac yok", wrong.is_empty() and planks == PLANK_LEAPS, planks)
	_check("  toprakta cogunlukla agac, arada yay (3'e 1)", looks.leaps.size() == 5 and absf(trees / float(on_soil) - 0.75) < 0.08, "%d / %d" % [trees, on_soil])
	_check("  komsu iki nesne ayni bicimde degil", twins.is_empty() and pairs >= 40 * 5, "%d cift, %s" % [pairs, twins.slice(0, 4)])
	_check("  bes bicimin besi de cikar", shapes.size() == 5 and shapes.values().min() >= 20, shapes.values())
	world.load_room(2)
	var before := _leaps().map(func(stone: LeapStone) -> LeapLook: return stone.look)
	world.load_room(0)
	world.load_room(2)
	world.retry()
	await _frames(2)
	_check("  olup donunce ve odaya yeniden girince ayni nesneler", _leaps().map(func(stone: LeapStone) -> LeapLook: return stone.look) == before)
	var seeds: Dictionary[int, bool] = {}
	for i in 5:
		world.restart()
		seeds[world.loader.run_seed] = true
	_check("  yeni kosuda yeniden secilir", seeds.size() == 5)
	await _frames(2)


func _leaps() -> Array[Node]:
	return world._room.get_children().filter(func(node: Node) -> bool: return node is LeapStone)


## Tahtada ot bitmez; akan kül dar parçada akmaz, ayağı örtmez; gölge ayağın altındaki zemindedir
func _check_floor_life() -> void:
	var sown := 0
	var on_wood := 0
	for index in 3:
		world.load_room(index)
		for strip: GrassField.Strip in (_all("GrassField")[0] as GrassField).strips:
			sown += 1
			on_wood += int(world.smash.ground.is_plank(Vector2(strip.left, strip.y)))
	_check("tahtada ot bitmez", sown > 5 and on_wood == 0, [sown, on_wood])
	var cracks := world.smash.watch.cracks
	var hung: Array = []
	for foot: Vector2 in [Vector2(816.0, 144.0), Vector2(504.0, 160.0), Vector2(544.0, 272.0)]:
		for i in 3:
			cracks.open(foot, Vector2(52.0, 52.0))
		for crack: RockCrack in cracks.on_ground().filter(func(one: RockCrack) -> bool: return one.spot == foot):
			hung += Array(crack._points).filter(func(point: Vector2) -> bool: return world.smash.ground.is_plank(point) and point.y > foot.y + GroundSteps.PLANK_DEEP + 1.0)
	_check("  tahtada catlak havaya tasmaz", cracks.on_ground().size() == 3 and hung.is_empty() and _off_rock(cracks).is_empty(), [cracks.on_ground().size(), hung.size()])
	var flows := (_all("FloorAsh")[0] as FloorAsh).get_children()
	_check("  akan kul: genis parcalarda, zeminin ustunde", flows.size() > 3 and flows.all(func(flow: Sprite2D) -> bool:
		var place := flow.get_rect()
		return place.size.x * flow.scale.x >= FloorAsh.LEAST and world.smash.ground.is_drawn(flow.position + Vector2(4.0, place.size.y * flow.scale.y + 1.0))), flows.size())
	_check("  golge: oyuncuyu bilir, zemin katinda", world.loader.shadows != null and world.loader.shadows.player == player and world.loader.shadows.z_index < player.z_index)
	await _frames(2)


## Kenar ışığının rengi odanın görünüşünden gelir, oyunun kendi değeri sönüktür (ekran kartındaki değer penceresiz koşuda okunmaz); Okçu'nun börkü kemiktir ve ölürken rengini korur
func _check_figures() -> void:
	world.load_room(1)
	await _frames(2)
	var sun := world.loader.room_looks[world.loader.level_id(1)]
	var still := (ProjectSettings.get_setting("shader_globals/sun_rim") as Dictionary)["value"] as Color
	_check("kenar isigi: bozkirda gunesin rengi, ana oyunda sonuk", sun.rim.a == 1.0 and sun.sun_x >= 0.0 and still.a == 0.0, [sun.rim, still])
	var archer := (load("res://scenes/kormos_archer.tscn") as PackedScene).instantiate() as KormosArcher
	archer.position = Vector2(700.0, 176.0)
	world._room.add_child(archer)
	await _frames(2)
	var worn := func() -> Array: return archer.find_children("*", "Sprite2D", true, false).filter(func(one: Sprite2D) -> bool: return one.visible and one.material is ShaderMaterial).map(func(one: Sprite2D) -> ShaderMaterial: return one.material as ShaderMaterial)
	var alive: Array = worn.call()
	_check("  Okcu'nun borku kemik", alive.size() >= 1 and alive.all(func(one: ShaderMaterial) -> bool: return one.get_shader_parameter(&"cap_bone") == 1.0), alive.size())
	archer._die()
	await _frames(20)
	var dying: Array = worn.call().filter(func(one: ShaderMaterial) -> bool: return one.shader == AshDissolve.SHADER)
	_check("  olurken borkun rengi atlamaz", dying.size() == 1 and dying[0].get_shader_parameter(&"cap_bone") == 1.0, dying.size())


func _check_transition() -> void:
	var plain := world.loader.levels[0].duplicate(true)
	plain["identifier"] = PLAIN
	world.loader.levels.append(plain)
	world.load_room(0)
	player.take_damage(1, player.global_position.x + 10.0)
	await _frames(60)
	var hp := player.health.hp
	for index in world.loader.level_count():
		await _frames(4)
		var fighting := world.fight != null and not world.fight.is_over and not _living().is_empty()
		player.place_at(_exit())
		var arrived := await _until(func() -> bool: return world.current_index == (index + 1) % world.loader.level_count(), 10)
		await _frames(10)
		_check("%s: cikis dovus bitmeden acik" % world.loader.level_id(index), arrived and (fighting or world.loader.level_id(index) == PLAIN), world.current_index)
		_check("  yeni odanin basinda, yerde", absf(player.global_position.x - START) < 20.0 and player.is_on_floor(), player.global_position)
		if world.current_index > 0 and world.loader.level_id(world.current_index) != PLAIN:
			_check_ground()
			_check_props(world.current_index)
		elif world.current_index > 0:
			_check("  gorunusu olmayan oda gri kutularla", _all("Parallax2D").is_empty() and _all("GroundPainter").is_empty() and _all("ColorRect").size() == 2 + _boxes(world._room).size(), "%d, %d" % [_all("ColorRect").size(), _boxes(world._room).size()])
	_check("oda degisince can dolmaz", player.health.hp == hp and hp == world.max_hp - 1, hp)
	var key := InputEventKey.new()
	key.physical_keycode = KEY_R
	key.pressed = true
	world.load_room(1)
	Input.parse_input_event(key)
	await _frames(10)
	_check("R bastan baslatir, can dolu", world.current_index == 0 and player.health.is_full())


func _exit() -> Vector2:
	return (_all("RoomExit")[0] as Node2D).position - Vector2(2.0, 0.0)


## Her oda baştan sona yürünür: taşlara dokunmadan da, taşlarla da; 3. oda bacadan da, duvarda geç basıp arada düşen acemiyle de.
## Düşman yok: yalnız yol
func _check_routes() -> void:
	for index in 3:
		var ways: Array[Array] = [["tassiz", ParkurPlayer.PLAIN[index]], ["taslarla", ParkurPlayer.STONES[index]]]
		if index == 2:
			ways += [["bacadan", ParkurPlayer.SHAFT], ["bacadan, acemi", ParkurPlayer.SHAFT]]
		for way: Array in ways:
			var stones: bool = way[0] != "tassiz"
			var robot := ParkurPlayer.new()
			robot.world = world
			robot.random.seed = 3
			if way[0] == "bacadan, acemi":
				robot.grip_wait = Vector2(0.25, 0.7)
				robot.slip_share = 0.2
			await _quiet_room(index)
			for enemy: Enemy in _living():
				enemy.process_mode = Node.PROCESS_MODE_DISABLED
				enemy.remove_from_group(Enemy.GROUP_ALL)
				enemy.position.y = -400.0
			add_child(robot)
			var jumps := []
			var count := func(_stone: LeapStone) -> void: jumps.append(1)
			for stone: Node in world._room.get_children():
				if stone is LeapStone:
					(stone as LeapStone).used.connect(count.bind(stone))
			robot.follow(way[1])
			var ticks := 0
			var grips := [0]
			var on_grip := func(_hand: Vector2, _side: float, _wall: StaticBody2D) -> void: grips[0] += 1
			player.wall_hold.gripped.connect(on_grip)
			while world.current_index == index and ticks < 3000 and robot.stuck_at.is_empty():
				ticks += 1
				await _frames(1)
			player.wall_hold.gripped.disconnect(on_grip)
			var climbed: bool = (grips[0] >= 4) == (way[1] == ParkurPlayer.SHAFT) and (robot.slips > 0) == (way[0] == "bacadan, acemi")
			_check("%s: cikisa varilir, %s" % [world.loader.level_id(index), way[0]], world.current_index == index + 1 and (jumps.size() > 0) == stones and climbed, "%.1f sn, %d sicrayis, %d tutunus, %d dusus %s" % [ticks / 60.0, jumps.size(), grips[0], robot.slips, robot.stuck_at])
			robot.let_go()
			robot.free()


# ---------------- Basamak ve yüksek oda ----------------

## Alttan geçilir, üstüne basılır
func _check_platform() -> void:
	await _quiet_room(1)
	player.place_at(Vector2(312.0, 240.0))
	await _frames(4)
	Input.action_press(&"jump")
	await _frames(20)
	Input.action_release(&"jump")
	await _until(func() -> bool: return player.is_on_floor(), 60)
	_check("basamagin altindan ziplayinca carpmaz", absf(player.global_position.y - 240.0) < 1.0 or absf(player.global_position.y - 176.0) < 1.0, player.global_position)
	player.place_at(Vector2(312.0, 150.0))
	await _frames(4)
	await _until(func() -> bool: return player.is_on_floor(), 60)
	_check("  ustune basilir", absf(player.global_position.y - 176.0) < 1.0, player.global_position)
	var bodies := _all("StaticBody2D").filter(func(body: Node) -> bool: return (body.get_child(0) as CollisionShape2D).one_way_collision)
	_check("  iki basamak, yalniz onlar tek yonlu", bodies.size() == 2, bodies.size())


func _top(title: String, names: Array) -> float:
	return (_all("Parallax2D")[names.find(title)].get_child(0) as Node2D).global_position.y


## 544 birimlik oda: kamera zıplayışla oynamaz, katlar her yükseklikte ekranı doldurur, ufuk tek parça iner
func _check_tall_room() -> void:
	await _quiet_room(TALL)
	var look := world.loader.room_looks[world.loader.level_id(TALL)]
	_check("yuksek oda: kamera siniri 544", player.camera.limit_bottom == 544)
	var names := look.layers.map(func(layer: BackdropLayer) -> String: return layer.resource_name)
	var horizon: Array[float] = []
	for place: Vector2 in [Vector2(40, 512), Vector2(264, 448), Vector2(400, 384), Vector2(640, 256), Vector2(424, 192), Vector2(700, 144)]:
		player.place_at(place)
		await _frames(6)
		var corner := _camera_corner()
		_check("  oyuncu %s: ayagi ekranda, ustunde yer var" % place, player.is_on_floor() and place.y - corner.y > 120.0 and place.y - corner.y < 245.0, place.y - corner.y)
		var bottom := INF
		for title: String in ["plain_mid", "plain_grass"]:
			var plane := _all("Parallax2D")[names.find(title)]
			var lowest := -INF
			for picture: Node in plane.get_children():
				lowest = maxf(lowest, (picture as Node2D).global_position.y + look.layers[names.find(title)].size().y)
			bottom = minf(bottom, lowest)
		var sky := _all("Parallax2D")[names.find("sky")].get_child(0) as Node2D
		_check("    gogun ustu bos kalmaz, rengi ufkun altinda degisir", sky.global_position.y - corner.y < 8.0 and sky.global_position.y - corner.y + SKY_STEP > _top("plain_far", names) - corner.y, sky.global_position.y - corner.y)
		_check("    ovanin alti bos kalmaz", bottom >= corner.y + VIEW.y, bottom - corner.y - VIEW.y)
		var tops := ["mountain", "hills", "plain_far", "plain_mid"].map(func(title: String) -> float:
			var at := names.find(title)
			return (_all("Parallax2D")[at].get_child(0) as Node2D).global_position.y - corner.y - look.layers[at].spot.y)
		horizon.append(tops[0])
		_check("    dag, tepeler ve ova birlikte iner", tops.max() - tops.min() < 0.1, tops)
	_check("  tirmaninca ufuk asagida kalir", horizon[-1] > 40.0 and absf(horizon[0]) < 1.0, horizon)
	player.place_at(Vector2(400.0, 384.0))
	await _frames(30)
	var still := _camera_corner().y
	Input.action_press(&"jump")
	var moved := 0.0
	var risen := 0.0
	for i in 50:
		await _frames(1)
		moved = maxf(moved, absf(_camera_corner().y - still))
		risen = maxf(risen, 384.0 - player.global_position.y)
	Input.action_release(&"jump")
	_check("  ziplayinca kamera oynamaz", risen > 40.0 and moved < 1.0, "%.0f birim zipladi, kamera %.1f" % [risen, moved])
	await _quiet_room(0)
	_check("  alcak odada kamera eskisi gibi", player.camera.position == Vector2(0.0, FloorCamera.REST), player.camera.position)


# ---------------- Dövüş ----------------

## Oda düşmansız ve dalgasız: yalnız yer denenir
func _quiet_room(index: int) -> void:
	world.load_room(index)
	world.fight.set_physics_process(false)
	await _frames(3)


func _open_room(index: int, entrance: int = 0, tempo: int = 0) -> void:
	world.entrance = ENTRANCES[entrance]
	world.tempo_index = tempo
	player.health.fill()
	world.load_room(index)
	await _frames(6)


func _living() -> Array[Enemy]:
	return world.fight.living()


func _kill(enemy: Enemy) -> void:
	enemy.take_hit(HitData.create(999, 1.0, 0.0, enemy.global_position.x))


## Sıradaki her düşmanı düşürür, dövüş bitene dek
func _win() -> void:
	for i in 900:
		if world.fight == null or world.fight.is_over:
			return
		for enemy: Enemy in _living():
			_kill(enemy)
		if world.fight.coming() == 0 and _living().is_empty() and not world.fight._waiting.is_empty():
			var wave := world.fight._waiting[0]
			player.place_at(wave.zone.get_center() if wave.zone.has_area() else Vector2(wave.past_x + 2.0, wave.floor_y))
		await _frames(1)


## Yeni gelen (sayı, süre, en uzak ve en yakın yerler)
func _wait_arrivals(before: Array[Enemy], count: int) -> Array:
	var ticks := 0
	var gaps: Array[float] = []
	var seen := before.duplicate()
	while gaps.size() < count and ticks < 200:
		ticks += 1
		await _frames(1)
		for enemy: Enemy in _living():
			if not enemy in seen:
				seen.append(enemy)
				gaps.append(enemy.position.x - player.global_position.x)
	return [ticks / 60.0, gaps]


func _in_range(gaps: Array) -> bool:
	return gaps.all(func(gap: float) -> bool: return absf(gap) >= RoomFight.NEAREST - 3.0 and absf(gap) <= RoomFight.FARTHEST + 3.0)


func _check_death() -> void:
	await _open_room(1)
	_kill(_living()[0])
	await _frames(70)
	var old := world.fight
	player._iframe_timer = 0.0
	player.take_damage(99, player.global_position.x + 10.0)
	var ticks := 0
	while is_instance_valid(old) and ticks < 200:
		ticks += 1
		await _frames(1)
	_check("olunce ayni oda, yarim saniyede", world.current_index == 1 and ticks <= 40, "%.2f sn" % (ticks / 60.0))
	await _frames(6)
	_check("  can dolu, dovus bastan", player.health.is_full() and _living().size() == 4 and world.fight.coming() == 0)
	_check("  yerde ve oynanir", await _until(func() -> bool: return player.is_on_floor() and player.state == Player.State.MOVE, 30) and player.global_position.x < 260.0)


## Kenardan gelen, görünmeden silinirse gelişi de silinir
func _check_lost_walker() -> void:
	await _open_room(0)
	_kill(_living()[0])
	player.place_at(Vector2(500.0, FLOOR))
	await _until(func() -> bool: return world.fight.coming() == 0 and _living().size() == 3, 200)
	player.place_at(Vector2(676.0, FLOOR))
	await _until(func() -> bool: return world.fight._waiting.is_empty(), 10)
	var entrances: Array = world.fight.get_children().filter(func(node: Node) -> bool: return node is EdgeEntrance)
	var walker: Enemy = null
	for enemy: Enemy in _living():
		walker = enemy if enemy is Boar else walker
	_check("domuz kenardan gelir", entrances.size() == 1 and walker != null and (walker as Boar).entering)
	walker.queue_free()
	await _frames(4)
	_check("  gorunmeden silinirse gelisi de silinir", entrances.all(func(node: Variant) -> bool: return not is_instance_valid(node)), entrances.size())


## Öteki yerlerin Körmös'ü ve domuzu bu odalardan etkilenmez
func _check_other_kormos() -> void:
	var stats := load("res://data/enemies/kormos.tres") as KormosStats
	var other := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	_check("ana oyunun Kormos'u ayni", stats.walk_speed == 60.0 and stats.sight_range == 150.0 and stats.max_hp == 6 and not stats.keeps_ledge and not other.attack_gate.is_valid() and other.stats == stats)
	var trail := other.get_node(^"Visual/AxeTrail") as SwordTrail
	_check("  baltasinin izi kontursuz", trail.outline.a == 0.0)
	_check("  domuzu ayni", (load("res://data/enemies/boar.tres") as BoarStats).sight_range == 180.0)
	other.free()
