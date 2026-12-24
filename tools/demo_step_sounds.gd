extends "res://tools/demo_paint.gd"
## Çırağın adım sesi, oyun hızında ve sesli: karar bekleyen takımlar art arda (bugünkü, A, B, C). Her birinde toprakta koşu,
## dur-kalk, tahta şeritte koşu (yalnız bu çekim için kurulan oda: oyundaki en geniş tahta 64 birim) ve odadaki gerçek tahta basamak.
## Çalan her adım kütüğe yazılır: kare, zemin, kaçıncı ses, düzey. tools/film_gizli.ps1 ile çekilir.

const STRIP := "PlankStrip"
const STRIP_ROW := 13                        ## Şeridin hücre sırası; altı boş, zemin 15. sırada
const STRIP_FROM := 30                       ## Şeridin ilk hücresi; solu toprakta koşuya kalır
const STRIP_START := 526.0                   ## Buradan koşan, şeridin aradaki kaya hücrelerine basmaz (adım 41 birimde bir)
const PLANK := Vector2(452.0, 160.0)         ## 2. odadaki tahta basamağın sol ucu (x 448-512)
const RUN := 110                             ## Koşu (kare)


func _start() -> void:
	seed(4)
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	_title.position = Vector2(90.0, 20.0)
	_title.add_theme_font_size_override(&"font_size", 18)
	_title.add_theme_color_override(&"font_outline_color", Color(0.1, 0.08, 0.08))
	_title.add_theme_constant_override(&"outline_size", 6)
	world.get_node(^"HUDLayer").add_child(_title)
	var strip := _add_strip()
	var tread := player.get_node(^"StepSounds") as StepSounds
	tread.earth.played.connect(func(variant: int, _pitch: float, db: float) -> void: print("ADIM %d toprak %d %.1f" % [Engine.get_process_frames(), variant, db]))
	tread.wood.played.connect(func(variant: int, _pitch: float, db: float) -> void: print("ADIM %d tahta %d %.1f" % [Engine.get_process_frames(), variant, db]))
	for index in tread.rules.sets.size():
		tread.choose(index)
		var set_title := "Adım: %s" % tread.title()
		print("TAKIM %d %s" % [Engine.get_process_frames(), tread.title()])
		await _scene(set_title + "  ·  toprak", strip, Vector2(60.0, 240.0))
		await _run(&"move_right", RUN)
		_mark(set_title + "  ·  dur-kalk")
		for i in 3:
			await _run(&"move_left", 36)
		await _scene(set_title + "  ·  tahta şerit (deneme)", strip, Vector2(STRIP_START, STRIP_ROW * 16.0))
		await _run(&"move_right", RUN)
		await _scene(set_title + "  ·  odadaki tahta", 1, PLANK)
		for i in 2:
			await _run(&"move_right", 15)
			await _run(&"move_left", 15)
	print("SONUC bitti ", Engine.get_process_frames() / 60.0)
	get_tree().quit()


func _scene(title: String, room: int, spot: Vector2) -> void:
	await _stand(title, room, spot)
	_mark(title)


## Sahnenin başı kütüğe: kare sayfası buradan böler
func _mark(title: String) -> void:
	_title.text = title
	print("SAHNE %d %s" % [Engine.get_process_frames(), title])


func _run(way: StringName, frames: int) -> void:
	Input.action_press(way)
	await _wait(frames)
	Input.action_release(way)
	await _wait(32)


## Düz oda, üstünde tahta şerit: dört hücre tahta, bir hücre kaya. Dosyaya yazılmaz; odanın sırasını döndürür
func _add_strip() -> int:
	var levels := world.loader.levels
	var room := levels[0].duplicate(true)
	room["identifier"] = STRIP
	for layer: Dictionary in room["layerInstances"]:
		if layer["__identifier"] == "Collision":
			var width := int(layer["__cWid"])
			var cells: Array = layer["intGridCsv"]
			for i in cells.size():
				var x := i % width
				cells[i] = int(i / width >= 15 or x == 0 or x == width - 1)
				if i / width == STRIP_ROW and x >= STRIP_FROM and x < width - 9:
					cells[i] = GroundPainter.PLATFORM if (x - STRIP_FROM) % 5 < 4 else GroundPainter.SOLID
		else:
			layer["entityInstances"] = (layer["entityInstances"] as Array).filter(func(entity: Dictionary) -> bool: return entity["__identifier"] in ["PlayerStart", "Exit"])
	levels.append(room)
	world.fights[STRIP] = RoomFightPlan.new()
	world.loader.room_looks[STRIP] = world.loader.room_looks[world.loader.level_id(0)]
	return levels.size() - 1
