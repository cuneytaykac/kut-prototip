extends "res://tools/demo_step_sounds.gd"
## Adım sesi, karar filmi (oyun hızında, sesli, ~16 sn; karar 24 Aralık: D): önce D, sonra C (C diskten, yalnız çekim için). Her birinde toprakta koşu, iki kısa dönüş ve
## tahta şeritte koşu (şerit yalnız çekim için kurulur: oyundaki en geniş tahta 64 birim).
## Çalan her adım kütüğe yazılır: kare, zemin, kaçıncı ses, düzey. tools/film_gizli.ps1 ile çekilir.

const ORDER: Array[String] = ["D", "C"]
const EARTH_RUN := 140                       ## Toprakta koşu (kare): 7 adım
const TURN_RUN := 36
const PAUSE := 22


func _process(_delta: float) -> void:
	pass                                     # demo_paint her kareyi kütüğe yazar; burada gerekmez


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
	tread.earth.played.connect(func(variant: int, pitch: float, db: float) -> void: print("ADIM %d toprak %d %.1f %.3f" % [Engine.get_process_frames(), variant, db, pitch]))
	tread.wood.played.connect(func(variant: int, pitch: float, db: float) -> void: print("ADIM %d tahta %d %.1f %.3f" % [Engine.get_process_frames(), variant, db, pitch]))
	print("ACILIS %s" % tread.title())
	for title: String in ORDER:
		tread.choose(_set_index(tread, title))
		var set_title := "Adım sesi: %s" % tread.title()
		print("TAKIM %d %s" % [Engine.get_process_frames(), tread.title()])
		await _scene(set_title + "  ·  toprak", strip, Vector2(60.0, 240.0))
		await _go_for(&"move_right", EARTH_RUN)
		_mark(set_title + "  ·  toprak, dönüş")
		await _go_for(&"move_left", TURN_RUN)
		await _go_for(&"move_right", TURN_RUN)
		await _scene(set_title + "  ·  tahta şerit (yalnız çekim için)", strip, Vector2(STRIP_START, STRIP_ROW * 16.0))
		await _go_for(&"move_right", RUN)
	print("SONUC bitti ", Engine.get_process_frames() / 60.0)
	get_tree().quit()


## Oyunun listesinde olmayan takım (karardan sonra C) diskten, yalnız bu araç için eklenir; dosyaya yazılmaz
func _set_index(tread: StepSounds, title: String) -> int:
	var same := func(one: StepSet) -> bool: return one.title == title
	if not tread.rules.sets.any(same):
		tread.rules.sets.append(load("res://data/steps/step_%s.tres" % title.to_lower()) as StepSet)
	return tread.rules.sets.find_custom(same)


func _go_for(way: StringName, frames: int) -> void:
	Input.action_press(way)
	await _wait(frames)
	Input.action_release(way)
	await _wait(PAUSE)
