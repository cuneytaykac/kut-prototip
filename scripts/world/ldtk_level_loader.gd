class_name LdtkLevelLoader
extends Node
## Parça 4.1 — LDtk oda okuyucu (eklentisiz, düz JSON)
## levels/chapter1.ldtk dosyasını okur ve istenen odayı verilen kök node'un altına kurar:
##   Collision (IntGrid: 1 zemin, 2 çatlak zemin, 3 arka duvar, 4 alttan geçilen basamak; 3 basılmaz) → birleştirilmiş katı bloklar
##   Entities → PlayerStart (sinyal), Exit (RoomExit), diğerleri entity_scenes sözlüğündeki sahneler
##   Görünüşü verilen oda (room_looks) resimle, verilmeyen gri kutularla çizilir; çarpışma ikisinde de aynıdır. Tek fark:
##   resmi hücresinden ince olan tahta basamağın kutusu da o kadar incedir (GroundSteps.PLANK_DEEP), üstü aynı yerdedir
## Kurulan her varlık için entity_spawned yayılır; neyle ne yapılacağına dünya karar verir.

signal entity_spawned(entity_id: String, node: Node2D)
signal player_start_found(position: Vector2)
signal exit_reached

const LEAP_ID := "LeapStone"
const GRID := 16
const SOLID_COLOR := Color(0.42, 0.43, 0.45, 1)
const SCENERY_Z := -3        ## Zemin ve eşya; önünde domuz (-2), Körmös (-1), öteki düşmanlar, oyuncu ve efektler (0)

@export_file("*.ldtk") var ldtk_path: String = "res://levels/chapter1.ldtk"
@export var entity_scenes: Dictionary = {}   ## LDtk varlık adı → PackedScene
@export var room_looks: Dictionary[String, RoomLook] = {}   ## LDtk oda adı → görünüş

var levels: Array[Dictionary] = []
var run_seed: int = 0                        ## Koşu başında değişir: koşu boyunca aynı yerde aynı sıçrama nesnesi
var shadows: FootShadows                     ## Kurulan odanınki; görünüşünde gölge yoksa null
var _ground: RoomGround                      ## Kurulan odanınki
var _painter: GroundPainter
var _buried: Array[SceneryProp] = []         ## Toprağa gömülecekler: varlıklar zeminden önce okunabilir


func load_project() -> bool:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(ldtk_path))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("LDtk dosyası okunamadı: " + ldtk_path)
		return false
	levels.clear()
	for lvl: Dictionary in (data as Dictionary)["levels"]:
		levels.append(lvl)
	return true


func level_count() -> int:
	return levels.size()


func level_id(index: int) -> String:
	return String(levels[index]["identifier"])


## Odayı root altına kurar; oda boyutunu (piksel) döndürür. skip_iids: bu koşuda öldürülmüş varlıklar
func build(index: int, root: Node2D, skip_iids: Dictionary, bg_color: Color) -> Vector2i:
	var lvl: Dictionary = levels[index]
	var size := Vector2i(int(lvl["pxWid"]), int(lvl["pxHei"]))
	var look: RoomLook = room_looks.get(level_id(index))
	_ground = RoomGround.read(lvl) if look else null
	_painter = null
	_buried.clear()
	shadows = null
	if look:
		var backdrop := Backdrop.new()
		backdrop.setup(look, size)
		root.add_child(backdrop)
	else:
		_add_plain_background(size, bg_color, root)
	for layer: Dictionary in lvl["layerInstances"]:
		match String(layer["__identifier"]):
			"Collision":
				_build_collision(layer, root, look)
			"Entities":
				_build_entities(layer, root, skip_iids, look)
	if _painter:
		for picture: SceneryProp in _buried:
			_painter.bury(picture)
	if look:
		_add_floor_life(root, look)
	return size


## Zeminin üstünde yaşayan iki şey: figürlerin gölgesi, akan kül
func _add_floor_life(root: Node2D, look: RoomLook) -> void:
	if look.foot_shadow.a > 0.0:
		shadows = FootShadows.new()
		shadows.setup(look.foot_shadow, _ground)
		shadows.z_index = SCENERY_Z
		root.add_child(shadows)
	if look.floor_ash:
		var ash := FloorAsh.new()
		ash.setup(look.floor_ash, _ground)
		ash.z_index = SCENERY_Z
		root.add_child(ash)


func _add_plain_background(size: Vector2i, color: Color, root: Node2D) -> void:
	var bg := ColorRect.new()
	bg.size = size
	bg.color = color
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.z_index = SCENERY_Z
	root.add_child(bg)


# ---------------- Zemin ----------------

func _build_collision(layer: Dictionary, root: Node2D, look: RoomLook) -> void:
	if look and look.ground:
		var painter := GroundPainter.new()
		painter.setup(look.ground, layer, GRID)
		painter.z_index = SCENERY_Z
		root.add_child(painter)
		_painter = painter
	# Yan yana ve alt alta dolu hücreleri büyük dikdörtgenlerde birleştir (az sayıda çarpışma kutusu)
	var cw := int(layer["__cWid"])
	var ch := int(layer["__cHei"])
	var csv: Array = layer["intGridCsv"]
	var used := PackedByteArray()
	used.resize(cw * ch)
	for y in ch:
		var x := 0
		while x < cw:
			if _solid(csv, used, cw, x, y):
				var x2 := x
				while x2 + 1 < cw and _solid(csv, used, cw, x2 + 1, y):
					x2 += 1
				var y2 := y
				while y2 + 1 < ch and _row_solid(csv, used, cw, x, x2, y2 + 1):
					y2 += 1
				for yy in range(y, y2 + 1):
					for xx in range(x, x2 + 1):
						used[yy * cw + xx] = 1
				var block := Rect2(x * GRID, y * GRID, (x2 - x + 1) * GRID, (y2 - y + 1) * GRID)
				if look and look.ground and _ground.is_plank(block.position + Vector2.ONE):      # başı, tahtanın altındaki boşluğa çarpmasın
					block.size.y = GroundSteps.PLANK_DEEP
				_add_block(block, root, look == null or look.ground == null)
				x = x2 + 1
			else:
				x += 1
	_build_platforms(csv, cw, ch, root, look == null or look.ground == null)


func _build_platforms(csv: Array, cw: int, ch: int, root: Node2D, painted: bool) -> void:
	for y in ch:
		var first := -1
		for x in cw + 1:
			var here := x < cw and int(csv[y * cw + x]) == GroundPainter.PLATFORM
			if here and first < 0:
				first = x
			elif not here and first >= 0:
				_add_block(Rect2(first * GRID, y * GRID, (x - first) * GRID, GRID), root, painted, true)
				first = -1


func _solid(csv: Array, used: PackedByteArray, cw: int, x: int, y: int) -> bool:
	var i := y * cw + x
	return GroundPainter.is_solid(int(csv[i])) and used[i] == 0


func _row_solid(csv: Array, used: PackedByteArray, cw: int, x1: int, x2: int, y: int) -> bool:
	for x in range(x1, x2 + 1):
		if not _solid(csv, used, cw, x, y):
			return false
	return true


func _add_block(r: Rect2, root: Node2D, painted: bool, one_way: bool = false) -> void:
	var body := StaticBody2D.new()
	body.position = r.get_center()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	shape.shape = rect
	shape.one_way_collision = one_way
	body.add_child(shape)
	if painted:
		var vis := ColorRect.new()
		vis.position = -r.size / 2.0
		vis.size = r.size
		vis.color = SOLID_COLOR
		vis.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.add_child(vis)
	body.z_index = SCENERY_Z
	root.add_child(body)


# ---------------- Varlıklar ----------------

## Varlığın LDtk'daki alanı; alan yoksa ya da boşsa fallback
func _field(entity: Dictionary, field_name: String, fallback: Variant) -> Variant:
	for field: Dictionary in entity["fieldInstances"]:
		if field["__identifier"] == field_name and field["__value"] != null:
			return field["__value"]
	return fallback


## LDtk "Scenery": yalnız görünüştür, üstüne basılmaz
func _add_prop(entity: Dictionary, pos: Vector2, root: Node2D, look: RoomLook) -> void:
	var prop := look.prop(String(_field(entity, "Picture", "")), pos.x) if look else null
	if prop == null:
		return
	var picture := SceneryProp.new()
	picture.setup(prop, pos.x)
	picture.position = pos
	if prop.buried and look.ground:
		_buried.append(picture)
		return
	picture.z_index = SCENERY_Z - int(prop.behind)
	root.add_child(picture)


## Düşman olmayan varlığın LDtk alanları, aynı adlı @export değerlerine yazılır (Group → group)
func _fill_fields(entity: Dictionary, node: Node2D) -> void:
	for field: Dictionary in entity["fieldInstances"]:
		var property := String(field["__identifier"]).to_snake_case()
		if field["__value"] != null and property in node:
			node.set(property, field["__value"])


## Sıçrama nesnesi durduğu yere uyar: toprakta çoğunlukla ağaç, tahtada yalnız yay; komşusuyla aynı biçimde olmaz
func _cast_leaps(layer: Dictionary, look: RoomLook) -> Dictionary[Vector2, LeapLook]:
	var places: Array[Vector2] = []
	for entity: Dictionary in layer["entityInstances"]:
		if entity["__identifier"] == LEAP_ID:
			places.append(Vector2(entity["px"][0], entity["px"][1]))
	var planks := places.filter(func(place: Vector2) -> bool: return _ground.is_plank(place))
	return look.cast_leaps(places, planks, func(place: Vector2) -> int: return hash([run_seed, ldtk_path, place]))


func _build_entities(layer: Dictionary, root: Node2D, skip_iids: Dictionary, look: RoomLook) -> void:
	var leaps: Dictionary[Vector2, LeapLook] = {}
	if look:
		leaps = _cast_leaps(layer, look)
	for e: Dictionary in layer["entityInstances"]:
		var id := String(e["__identifier"])
		var iid := String(e["iid"])
		var pos := Vector2(e["px"][0], e["px"][1])  # pivot: alt orta = ayak noktası
		if skip_iids.has(iid):
			continue
		match id:
			"PlayerStart":
				player_start_found.emit(pos)
			"Scenery":
				_add_prop(e, pos, root, look)
			"Exit":
				var exit := RoomExit.new()
				exit.position = pos
				exit.setup(Vector2(e["width"], e["height"]))
				exit.z_index = SCENERY_Z
				exit.visible = look == null      # resimli odada yol açık görünür, gri kutu işareti gerekmez
				exit.player_reached.connect(exit_reached.emit)
				root.add_child(exit)
			_:
				if not entity_scenes.has(id):
					push_warning("LDtk: tanımsız varlık '%s' atlandı" % id)
					continue
				var node := (entity_scenes[id] as PackedScene).instantiate() as Node2D
				node.position = pos
				var enemy := node as Enemy
				if enemy:
					enemy.entity_iid = iid
					enemy.max_hp = int(_field(e, "Hp", 0))
				elif not node is ForestSpirit:
					node.z_index = SCENERY_Z
					_fill_fields(e, node)
					if node is CrackedWall:              # boyu odada verilir: dik perde, yatay kapak, alçak keçe
						(node as CrackedWall).size = Vector2(e["width"], e["height"])
					if leaps.has(pos):
						(node as LeapStone).look = leaps[pos]
				root.add_child(node)
				entity_spawned.emit(id, node)
