extends "res://tools/demo_step_sounds.gd"
## Ölçüm (pencere açmaz): art arda iki adım sesi üst üste biniyor mu? Her takımda (D, C) düz koşu, Yel Adımı (dash'ten sonraki
## hızlı adım), yön değiştirme, dur-kalk, koşarken dash, tahta şerit ve odadaki tahta. Sesin boyu dosyanın boyu / perde.
## Hiçbir şeyi düzeltmez, yalnız yazar.
## godot --headless --fixed-fps 60 --path . res://tools/measure_step_overlap.tscn

const FPS := 60.0
const GROUND := Vector2(60.0, 240.0)

var _tread: StepSounds
var _heard: Array[Array] = []                ## [kare, boy (sn, perdeyle), tahta mı, kaçıncı ses]
var _lasting: bool = false                   ## Yel Adımı'nın hızı ölçüm boyunca sürsün (en kötü hâl)


func _process(_delta: float) -> void:
	pass                                     # demo_paint her kareyi kütüğe yazar; burada gerekmez


func _physics_process(_delta: float) -> void:
	if _lasting and player:
		player._speed_buff_timer = 1.0


func _start() -> void:
	seed(4)
	world = (load("res://scenes/trial/steppe.tscn") as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	var strip := _add_strip()
	_tread = player.get_node(^"StepSounds") as StepSounds
	_tread.earth.played.connect(_note.bind(_tread.earth, false))
	_tread.wood.played.connect(_note.bind(_tread.wood, true))
	for title: String in ["D", "C"]:
		_tread.choose(_set_index(_tread, title))
		var lengths := _tread.earth.variants.map(func(stream: AudioStream) -> int: return roundi(stream.get_length() * 1000.0))
		var planks := _tread.wood.variants.map(func(stream: AudioStream) -> int: return roundi(stream.get_length() * 1000.0))
		print("TAKIM %s  toprak boy (ms) %s  tahta boy (ms) %s  perde +-%d%%" % [title, lengths, planks, roundi(_tread.rules.pitch_spread * 100.0)])
		await _steady(title, strip)
		await _wind(title, strip)
		await _turns(title, strip)
		await _stops(title, strip)
		await _jumps(title, strip)
		await _planks(title, strip)
	print("SONUC bitti ", Engine.get_process_frames() / FPS)
	get_tree().quit()


## Oyunun listesinde olmayan takım (karardan sonra C) diskten, yalnız bu araç için eklenir; dosyaya yazılmaz
func _set_index(tread: StepSounds, title: String) -> int:
	var same := func(one: StepSet) -> bool: return one.title == title
	if not tread.rules.sets.any(same):
		tread.rules.sets.append(load("res://data/steps/step_%s.tres" % title.to_lower()) as StepSet)
	return tread.rules.sets.find_custom(same)


func _note(variant: int, pitch: float, _db: float, sound: VariedSound, is_wood: bool) -> void:
	_heard.append([Engine.get_process_frames(), (sound.variants[variant] as AudioStream).get_length() / pitch, is_wood, variant])


## Düz koşu: aralık hep aynı mı
func _steady(title: String, strip: int) -> void:
	await _stand("", strip, GROUND)
	_heard.clear()
	await _run(&"move_right", 190)
	_report(title, "duz kosu")


## Yel Adımı: dash'ten sonra 0,4 sn 1,25 kat hız (Player._end_dash; eski Totem takılıysa). Bozkırda takılı olmadığından hız
## burada elle verilir: önce oyundaki süresiyle, sonra hiç bitmezse (en kötü hâl)
func _wind(title: String, strip: int) -> void:
	_heard.clear()
	for hold: int in range(24, 62, 3):
		await _place(GROUND)
		Input.action_press(&"move_right")
		await _wait(hold)
		await _tap(&"dash")
		await _until(func() -> bool: return player.state == Player.State.DASH)
		await _until(func() -> bool: return player.state != Player.State.DASH)
		player._speed_buff_timer = 0.4       # Player._end_dash'in Yel Adımı takılıyken yaptığı; bozkırda Totem takılı değil
		await _wait(70)
		Input.action_release(&"move_right")
		await _wait(40)
	_report(title, "kosarken dash, bitince 0,4 sn Yel Adimi hizi (13 deneme)")
	await _stand("", strip, GROUND)
	_heard.clear()
	_lasting = true
	await _run(&"move_right", 150)
	_lasting = false
	_report(title, "Yel Adimi hizi hic bitmezse (en kotu hal)")


## Koşarken geri dönmek: adımın her evresinde
func _turns(title: String, _strip: int) -> void:
	_heard.clear()
	for hold: int in range(20, 64, 2):
		await _place(Vector2(250.0, GROUND.y))
		Input.action_press(&"move_right")
		await _wait(hold)
		Input.action_release(&"move_right")
		Input.action_press(&"move_left")
		await _wait(45)
		Input.action_release(&"move_left")
		await _wait(40)
	_report(title, "kosarken geri donmek (22 deneme)")
	_heard.clear()
	for beat: int in [5, 7, 9, 11, 13, 16, 20, 24]:
		await _place(Vector2(250.0, GROUND.y))
		for i in 8:
			var way := &"move_right" if i % 2 == 0 else &"move_left"
			Input.action_press(way)
			await _wait(beat)
			Input.action_release(way)
		await _wait(40)
	_report(title, "saga sola hizli basis (8 hiz)")


## Dur-kalk: tuşu kısa bırakıp yeniden basmak
func _stops(title: String, _strip: int) -> void:
	_heard.clear()
	for pause: int in [1, 2, 3, 4, 6, 8, 10, 12, 15, 18, 22, 26]:
		for hold: int in [30, 37, 44, 51]:
			await _place(Vector2(150.0, GROUND.y))
			Input.action_press(&"move_right")
			await _wait(hold)
			Input.action_release(&"move_right")
			await _wait(pause)
			Input.action_press(&"move_right")
			await _wait(40)
			Input.action_release(&"move_right")
			await _wait(40)
	_report(title, "dur-kalk (48 deneme)")


## Koşarken zıplayıp inmek
func _jumps(title: String, _strip: int) -> void:
	_heard.clear()
	for hold: int in range(24, 62, 3):
		await _place(Vector2(100.0, GROUND.y))
		Input.action_press(&"move_right")
		await _wait(hold)
		await _tap(&"jump")
		await _until(func() -> bool: return not player.is_on_floor())
		await _until(player.is_on_floor)
		await _wait(40)
		Input.action_release(&"move_right")
		await _wait(40)
	_report(title, "kosarken ziplayip inmek (13 deneme)")


## Tahta: deneme şeridinde koşu, Yel Adımı hızıyla koşu, topraktan tahtaya geçiş, odadaki gerçek basamak
func _planks(title: String, strip: int) -> void:
	await _stand("", strip, Vector2(STRIP_START, STRIP_ROW * 16.0))
	_heard.clear()
	await _run(&"move_right", RUN)
	_report(title, "tahta serit, duz kosu")
	await _stand("", strip, Vector2(STRIP_START, STRIP_ROW * 16.0))
	_heard.clear()
	_lasting = true
	await _run(&"move_right", 90)
	_lasting = false
	_report(title, "tahta serit, Yel Adimi hizi hic bitmezse")
	await _stand("", 1, PLANK)
	_heard.clear()
	for i in 6:
		await _run(&"move_right", 15 + i * 3)
		await _run(&"move_left", 15 + i * 3)
	_report(title, "odadaki tahta basamak, toprakla karisik")


func _place(spot: Vector2) -> void:
	player.place_at(spot)
	player.facing = 1.0
	await _until(func() -> bool: return player.is_on_floor() and player.dash.is_ready(true))
	await _wait(34)                          # yarım saniyeden uzun ara: denemeler birbirine karışmasın


## Art arda adımların arası, en uzun ses, binen çift sayısı ve en büyük binme (ms)
func _report(title: String, scene: String) -> void:
	var gaps: Array[float] = []
	var over: Array[float] = []
	var most := 1
	var worst := ""
	for i in range(1, _heard.size()):
		var gap := (int(_heard[i][0]) - int(_heard[i - 1][0])) / FPS
		var lap := float(_heard[i - 1][1]) - gap
		if gap < 0.5:
			gaps.append(gap * 1000.0)
		if lap > 0.0:
			if over.is_empty() or lap * 1000.0 > float(over.max()):
				worst = "  en buyugu: %s %d. ses (%d ms) calarken %d ms sonra %s %d. ses" % ["tahta" if _heard[i - 1][2] else "toprak", int(_heard[i - 1][3]) + 1, roundi(float(_heard[i - 1][1]) * 1000.0), roundi(gap * 1000.0), "tahta" if _heard[i][2] else "toprak", int(_heard[i][3]) + 1]
			over.append(lap * 1000.0)
		var still := 1
		for j in range(i):
			still += int(int(_heard[j][0]) / FPS + float(_heard[j][1]) > int(_heard[i][0]) / FPS)
		most = maxi(most, still)
	var longest := 0.0
	for one: Array in _heard:
		longest = maxf(longest, float(one[1]) * 1000.0)
	print("OLCUM %s | %s | adim %d | en kisa ara %s ms | en uzun ses %d ms | binen cift %d | en buyuk binme %s ms | ayni anda en cok %d ses%s" % [
		title, scene, _heard.size(), "-" if gaps.is_empty() else str(roundi(gaps.min())), roundi(longest), over.size(), "0" if over.is_empty() else str(roundi(over.max())), most, worst])
	if scene.begins_with("duz kosu") or scene.begins_with("tahta serit, duz"):
		print("  aralar (ms): ", gaps.map(func(gap: float) -> int: return roundi(gap)))
