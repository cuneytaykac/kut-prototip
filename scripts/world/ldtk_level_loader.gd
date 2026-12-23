class_name LdtkLevelLoader
extends Node
## Parça 4.1 — LDtk oda okuyucu (eklentisiz, düz JSON)
## levels/chapter1.ldtk dosyasını okur ve istenen odayı verilen kök node'un altına kurar:
##   Collision (IntGrid, 1 = zemin) → birleştirilmiş katı bloklar
##   Entities → PlayerStart (sinyal), Exit (RoomExit), diğerleri entity_scenes sözlüğündeki sahneler
## Kurulan her varlık için entity_spawned yayılır; neyle ne yapılacağına dünya karar verir.

signal entity_spawned(entity_id: String, node: Node2D)
signal player_start_found(position: Vector2)
signal exit_reached

const GRID := 16
const SOLID_COLOR := Color(0.42, 0.43, 0.45, 1)
const SCENERY_Z := -3        ## Zemin ve eşya; önünde domuz (-2), Körmös (-1), öteki düşmanlar, oyuncu ve efektler (0)

@export_file("*.ldtk") var ldtk_path: String = "res://levels/chapter1.ldtk"
@export var entity_scenes: Dictionary = {}   ## LDtk varlık adı → PackedScene

var levels: Array[Dictionary] = []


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
	var bg := ColorRect.new()
	bg.size = size
	bg.color = bg_color
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.z_index = SCENERY_Z
	root.add_child(bg)
	for layer: Dictionary in lvl["layerInstances"]:
		match String(layer["__identifier"]):
			"Collision":
				_build_collision(layer, root)
			"Entities":
				_build_entities(layer, root, skip_iids)
	return size


# ---------------- Zemin ----------------

func _build_collision(layer: Dictionary, root: Node2D) -> void:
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
				_add_block(Rect2(x * GRID, y * GRID, (x2 - x + 1) * GRID, (y2 - y + 1) * GRID), root)
				x = x2 + 1
			else:
				x += 1


func _solid(csv: Array, used: PackedByteArray, cw: int, x: int, y: int) -> bool:
	var i := y * cw + x
	return int(csv[i]) == 1 and used[i] == 0


func _row_solid(csv: Array, used: PackedByteArray, cw: int, x1: int, x2: int, y: int) -> bool:
	for x in range(x1, x2 + 1):
		if not _solid(csv, used, cw, x, y):
			return false
	return true


func _add_block(r: Rect2, root: Node2D) -> void:
	var body := StaticBody2D.new()
	body.position = r.get_center()
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = r.size
	shape.shape = rect
	body.add_child(shape)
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


func _build_entities(layer: Dictionary, root: Node2D, skip_iids: Dictionary) -> void:
	for e: Dictionary in layer["entityInstances"]:
		var id := String(e["__identifier"])
		var iid := String(e["iid"])
		var pos := Vector2(e["px"][0], e["px"][1])  # pivot: alt orta = ayak noktası
		if skip_iids.has(iid):
			continue
		match id:
			"PlayerStart":
				player_start_found.emit(pos)
			"Exit":
				var exit := RoomExit.new()
				exit.position = pos
				exit.setup(Vector2(e["width"], e["height"]))
				exit.z_index = SCENERY_Z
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
				root.add_child(node)
				entity_spawned.emit(id, node)
