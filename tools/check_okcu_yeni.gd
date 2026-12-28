extends "res://tools/check_archer_aim.gd"
## Yeni Okçu'nun denetimi: sahne, nişan açıları ve sayfa boyları, klip süreleri, ok çıkışı, germede arkasına geçilince dönüş,
## atış arası. Eski Okçu'nun verisi değişmemiş olmalı.
## godot --headless --fixed-fps 60 --path . res://tools/check_okcu_yeni.tscn

func _run() -> void:
	seed(1)
	# Önce dünya kurulur: Enemy gibi temel sınıflar bu sırayla derlenir (tek başına Okçu derlenmez)
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	var packed := load("res://scenes/okcu_yeni.tscn") as PackedScene
	_check("sahne yüklenir", packed != null)
	var archer: Node = packed.instantiate()
	_check("gövde KormosArcher", archer != null and archer.get_script().get_global_name() == &"KormosArcher")
	add_child(archer)
	var visual = archer.get("visual")
	_check("görünüş ArcherVisualYeni", visual != null and visual.get_script().get_global_name() == &"ArcherVisualYeni")
	var data = archer.get("stats")
	_check("veri: yürüyüş 60 (kovalama)", data != null and is_equal_approx(data.walk_speed, 60.0))
	var pose = visual.aim_figure.pose
	_check("nişan: ilk kare 5", pose.first_frame == 5)
	_check("nişan: 5-13 kapsanır, 4 ve 14 değil", pose.covers(5) and pose.covers(13) and not pose.covers(4) and not pose.covers(14))
	_check("ok çıkışı 0°: (19, 32) köke göre", pose.tip_at(0.0).is_equal_approx(Vector2(19, 32)))
	var aim = visual.aim_figure
	aim.show_frame(9, 0.0, deg_to_rad(-60.0))
	_check("sayfa −60°: satır 0, sütun 4", aim.arms.frame == 4)
	aim.show_frame(9, 0.0, 0.0)
	_check("sayfa 0°: satır 6, sütun 4", aim.arms.frame == 58)
	aim.show_frame(13, 0.0, deg_to_rad(60.0))
	_check("sayfa +60°: satır 12, sütun 8", aim.arms.frame == 116)
	aim.show_frame(5, 0.0, deg_to_rad(31.0))
	_check("sayfa 31° → 30°: satır 9, sütun 0 (çizilen yay oktan en çok 5° ayrılır)", aim.arms.frame == 81)
	var worst := 0.0
	for tenth in range(-600, 601):
		aim.show_frame(9, 0.0, deg_to_rad(tenth / 10.0))
		worst = maxf(worst, absf(tenth / 10.0 - (aim.arms.frame / 9 - 6) * 10.0))
	_check("her açıda sayfa ile ok arası en çok 5°", worst <= 5.001)
	for sheet: Array in [["walk", 8, 4, 32], ["run", 7, 3, 21], ["idle", 4, 2, 8], ["shot", 7, 4, 28], ["hurt", 6, 1, 6], ["aim", 9, 13, 117]]:
		var tex := load("res://assets/character/okcu_yeni/%s.png" % sheet[0]) as Texture2D
		var sized: bool = tex != null and tex.get_width() % sheet[1] == 0 and tex.get_height() % sheet[2] == 0
		_check("sayfa %s: %d kare, boyları tutar" % [sheet[0], sheet[3]], sized and sheet[1] * sheet[2] >= sheet[3])
	var walk = load("res://data/enemies/okcu_yeni_walk.tres")
	_check("devriye klibi 32 kare, yol 28 × 0,947", walk.frame_count == 32 and absf(walk.distance - 26.516) < 0.01)
	var run = load("res://data/enemies/okcu_yeni_run.tres")
	_check("koşu klibi 21 kare, yol 60 × 1,01", run.frame_count == 21 and absf(run.distance - 60.6) < 0.01)
	# Basan ayak yerde kaymaz: yerdeki karelerde topuk, klibin o karede ilerlettiği kadar geri gitmeli (artık = kayma)
	var scale_of: float = visual.get_node("Figure").scale.x
	for part: Array in [["walk", walk, 8, 4], ["run", run, 7, 3]]:
		var clip = part[1]
		var slide := _planted_slide("res://assets/character/okcu_yeni/%s.png" % part[0], part[2], part[3], clip.frame_count, clip.distance / clip.frame_count / scale_of)
		_check("%s: basan ayak kaymaz (kare başına ortanca %.1f piksel = %.2f birim)" % [part[0], slide, slide * scale_of], slide <= 2.5)
	var old_step: float = 45.0 * 0.947 / walk.frame_count / scale_of
	_check("ölçü ayırt eder: eski 42,6'lık yolla yürüyüş kayardı", _planted_slide("res://assets/character/okcu_yeni/walk.png", 8, 4, 32, old_step) > 2.5)
	var walking = load("res://data/trial/okcu_yeni_fast.tres").archer_awareness
	_check("deneme odasında devriye 28; eski okçunun verisi 34 kaldı", walking.patrol_speed == 28.0
			and load("res://data/trial/steppe_archer_awareness.tres").patrol_speed == 34.0)
	var trial := (load("res://scenes/trial/okcu_yeni_trial.tscn") as PackedScene).instantiate()
	_check("deneme odası bu veriyi kullanır", trial.tempos.size() == 2 and trial.tempos.all(func(t) -> bool: return t.archer_awareness.patrol_speed == 28.0))
	trial.free()
	_aim_whole()
	var shot = load("res://data/enemies/okcu_yeni_shot.tres")
	_check("atış 1,21 sn (germe 0,8, bırakış 0,06, toparlanma 0,35)", absf(shot.length() - 1.21) < 0.001 and shot.durations.size() == 28)
	_check("  klip hamleyle biter: toparlanma yarıda kesilmez", absf(shot.length() - (data.draw_time + data.loose_time + data.recover_time)) < 0.001 and absf(shot.start_of(14) - data.draw_time) < 0.001)
	_check("atıştan sonra: toparlanma 0,35, bekleme 0,1 + en çok 0,2", is_equal_approx(data.recover_time, 0.35) and is_equal_approx(data.attack_cooldown, 0.1) and is_equal_approx(data.cooldown_spread, 0.2))
	var hurt = load("res://data/enemies/okcu_yeni_hurt.tres")
	_check("vuruş 0,30 sn, 6 kare", absf(hurt.length() - 0.3) < 0.001 and hurt.durations.size() == 6)
	var idle = load("res://data/enemies/okcu_yeni_idle.tres")
	_check("bekleme 8 kare, 180 ms", idle.durations.size() == 8 and absf(idle.durations[0] - 0.18) < 0.001)
	var off := []                        # paketleyici hücreyi büyütürse sahnedeki ofset eski kalır: figür yere gömülür ya da uçar
	for sprite: Sprite2D in visual.find_children("*", "Sprite2D", true, false):
		if sprite.texture != null and sprite.offset.y < -100.0 and sprite.texture.get_height() / sprite.vframes != int(-sprite.offset.y):
			off.append("%s %d/%d" % [sprite.name, sprite.texture.get_height() / sprite.vframes, int(-sprite.offset.y)])
	_check("her sayfanin hucre boyu sahnedeki ofsetle ayni", off.is_empty())
	_check("durma kareleri atanmış", visual.halt_frames.size() > 0)
	aim.show_frame(9, 0.0, 0.0)
	_check("göz ışığı: 13 açı, görünür, başın üstünde değil gözde", pose.eye.size() == 13 and aim.eye.visible and aim.eye.position == pose.eye[6] and pose.eye[6].y < -200.0)
	visual.face(1.0)
	var right: float = visual.scale.x
	visual.face(-1.0)
	_check("sağa bakan çizim: sağda aynalanmaz, solda aynalanır", right == 1.0 and visual.scale.x == -1.0)
	var old = load("res://data/enemies/kormos_archer.tres")
	_check("eski Okçu verisi aynı (yürüyüş 60, nişan kapalı)", old.walk_speed == 60.0 and not old.aims)
	archer.queue_free()
	await _flat_room()
	for at: float in [0.2, 0.4, 0.5]:
		await _check_turns(at)
	for at: float in [0.6, 0.75]:
		await _check_holds(at)
	await _check_overhead()
	await _check_to_and_fro()
	await _check_after_shot()
	_finish()


# ---------------- Germede arkasına geçmek ----------------

## Oyuncu önünde 140 birimde; Okçu germeye başlar, `at` saniye sonra döner
func _drawing(at: float) -> KormosArcher:
	var archer := await _scene_at(0.0, 140.0)
	archer.awareness.stay_alert()
	await _until(func() -> bool: return archer.state == KormosArcher.State.DRAW, 90)
	await _until(func() -> bool: return archer._data.draw_time - archer._timer >= at - 0.001, 60)
	return archer


func _check_turns(at: float) -> void:
	var archer := await _drawing(at)
	var shots: Array[Vector2] = []                     # ok vurunca silinir: yönü atıldığı an alınır
	archer.loosed.connect(func(arrow: Arrow) -> void: shots.append(arrow.way))
	var before := archer._shot_time()
	player.place_at(Vector2(SPOT + 110.0, FLOOR))
	await _frames(2)
	var turned := archer.facing
	var left := archer._timer
	var hit := archer.hit_in()
	var picture := archer.visual.shot_figure.visible
	var lowest := archer._shot_time() - before
	var ticks := 2
	while shots.is_empty() and ticks < 120:
		var time := archer._shot_time()
		await _frames(1)
		ticks += 1
		if shots.is_empty():
			lowest = minf(lowest, archer._shot_time() - time)
	_check("germenin %.1f. saniyesinde arkaya gecen: doner, oka en az 0,45 sn kalir" % at, turned == 1.0 and ticks / 60.0 >= 0.45 - 0.02 and hit >= left, [turned, snappedf(ticks / 60.0, 0.01), snappedf(left, 0.01), snappedf(hit, 0.01)])
	_check("  gecis yari gerili kare; yay geri gevsemez", picture and lowest >= -0.001, [picture, lowest])
	await _until(_is_hurt, 90)
	_check("  ok yeni yana gider, duran oyuncuyu vurur; resim de o yana bakar", not shots.is_empty() and shots[0].x > 0.9 and _is_hurt() and archer.visual.scale.x == 1.0, [shots, _is_hurt()])


func _check_holds(at: float) -> void:
	var archer := await _drawing(at)
	var shots: Array[Vector2] = []
	archer.loosed.connect(func(arrow: Arrow) -> void: shots.append(arrow.way))
	player.place_at(Vector2(SPOT + 110.0, FLOOR))
	var turned := false
	for i in 60:
		if not shots.is_empty():
			break
		turned = turned or archer.facing != -1.0
		await _frames(1)
	await _frames(40)
	_check("germenin %.2f. saniyesinde gecen (kilitli): donmez, ok kilitli yone gider" % at, not turned and not shots.is_empty() and shots[0].x < -0.9 and not _is_hurt(), [turned, shots.size(), _is_hurt()])


## Tam tepesinde zıplayıp duran (her karede Okçu'nun üstünde, 6 birim sağa sola): germede dönmez.
## Germe dışında atacak yer aramak için yana çekilirken döner; o eski davranış, burada sayılmaz
func _check_overhead() -> void:
	var archer := await _drawing(0.1)
	var turns := 0
	var drawing := 0
	var facing := archer.facing
	var state := archer.state
	for i in 240:
		player.place_at(Vector2(archer.position.x + (6.0 if i / 4 % 2 == 0 else -6.0), FLOOR - 30.0 - 30.0 * absf(sin(i * 0.12))))
		player.health.fill()
		await _frames(1)
		if archer.state == KormosArcher.State.DRAW and state == KormosArcher.State.DRAW:
			drawing += 1
			turns += int(archer.facing != facing)
		facing = archer.facing
		state = archer.state
	_check("tepesinde zipliyana germede titremez", turns == 0 and drawing >= 30, [turns, drawing])


## Germede iki yana gidip gelen: bir germede en çok iki dönüş
func _check_to_and_fro() -> void:
	var archer := await _drawing(0.05)
	var turns := 0
	var facing := archer.facing
	var i := 0
	while archer.state == KormosArcher.State.DRAW and i < 240:
		if i % 5 == 0:
			player.place_at(Vector2(SPOT + (90.0 if i % 10 == 0 else -90.0), FLOOR))
		await _frames(1)
		i += 1
		turns += int(archer.facing != facing)
		facing = archer.facing
	_check("bir germede en cok iki donus, ok yine cikar", turns == 2 and archer.state != KormosArcher.State.DRAW, [turns, snappedf(i / 60.0, 0.01)])


## Atıştan sonra arkada bekleyene: kısa toparlanmanın ardından döner, yeniden gerer
func _check_after_shot() -> void:
	var gaps: Array[float] = []
	var turned := true
	for i in 6:
		var archer := await _drawing(0.6)
		await _until(func() -> bool: return archer.state == KormosArcher.State.LOOSE, 60)
		player.place_at(Vector2(SPOT + 110.0, FLOOR))
		var ticks := 0
		while archer.state != KormosArcher.State.DRAW and ticks < 120:
			await _frames(1)
			ticks += 1
		gaps.append(snappedf(ticks / 60.0, 0.01))
		turned = turned and archer.facing == 1.0
	_check("atistan sonra arkada bekleyene 0,45-0,75 sn'de yeni germe", turned and gaps.min() >= 0.45 and gaps.max() <= 0.75, gaps)


## Basan ayağın kare başına artık kayması (sayfa pikseli, ortanca). Her karede alt 6 sıradaki öbeklerin topuk ucu alınır;
## iki karede de ayak yerdeyse, topuk `step` kadar geriye kaydırılınca sonraki karedeki en yakın topuktan ne kadar ayrı
func _planted_slide(path: String, columns: int, rows: int, count: int, step: float) -> float:
	var image := (load(path) as Texture2D).get_image()
	image.decompress()
	var cell := Vector2i(image.get_width() / columns, image.get_height() / rows)
	var lows: Array[int] = []
	var heels: Array = []
	for frame in count:
		var origin := Vector2i(frame % columns, frame / columns) * cell
		var low := -1
		for y in range(cell.y - 1, -1, -1):
			for x in cell.x:
				if image.get_pixel(origin.x + x, origin.y + y).a > 0.0:
					low = y
					break
			if low >= 0:
				break
		var found: Array[int] = []
		var last := -10
		for x in cell.x:
			var solid := false
			for y in range(low - 5, low + 1):
				solid = solid or image.get_pixel(origin.x + x, origin.y + y).a > 0.0
			if solid:
				if x - last > 3:
					found.append(x)
				last = x
		lows.append(low)
		heels.append(found)
	var ground: int = lows.max()
	var misses: Array[float] = []
	for frame in count:
		var next := (frame + 1) % count
		if ground - lows[frame] > 3 or ground - lows[next] > 3:
			continue
		var best := INF
		for heel: int in heels[frame]:
			for other: int in heels[next]:
				best = minf(best, absf(heel - step - other))
		misses.append(best)
	if misses.size() < count / 4:
		return INF
	misses.sort()
	return misses[misses.size() / 2]


## Nişan sayfasının 117 hücresi: (1) kiriş dışında kopuk büyük parça yok (kol, gövde, baş tek parça; ok yaya değdiği için
## aynı parçadır), (2) uzak kol omza bağlı: omuz ekseninden yaya doğru kol çizgisi boyunca saydam piksel yok.
## İkincisi asıl ölçüdür: kök eksikken yukarı açılarda kol başka yerinden figüre değdiği için "tek parça" görünüyordu
func _aim_whole() -> void:
	var sheet := (load("res://assets/character/okcu_yeni/aim.png") as Texture2D).get_image()
	sheet.decompress()
	sheet.convert(Image.FORMAT_RGBA8)
	var cell := Vector2i(sheet.get_width() / 9, sheet.get_height() / 13)
	var loose: Array[String] = []
	var holes: Array[String] = []
	for row in 13:
		var angle := (row - 6) * 10
		for column in 9:
			var bytes := sheet.get_region(Rect2i(Vector2i(column, row) * cell, cell)).get_data()
			var second := _second_piece(bytes, cell)
			if second >= 20:
				loose.append("%+d/%d: %d" % [angle, column, second])
			var empty := _arm_holes(bytes, cell, angle)
			if empty > 0:
				holes.append("%+d/%d: %d" % [angle, column, empty])
	_check("nişan: her açı ve karede tek parça (kopuk büyük parça yok) %s" % ", ".join(loose.slice(0, 4)), loose.is_empty())
	_check("nişan: uzak kol her açıda omza bağlı %s" % ", ".join(holes.slice(0, 4)), holes.is_empty())


## Kiriş rengi dışındaki dolu piksel mi (bytes: RGBA8 hücre)
func _solid(bytes: PackedByteArray, at: int) -> bool:
	return bytes[at + 3] > 0 and not (bytes[at] == 196 and bytes[at + 1] == 190 and bytes[at + 2] == 172)


## En büyükten sonraki bağlı parçanın boyu (çalışan ölçekte: 2x2 sayfa pikseli = 1; köşeden değen bağlı sayılır)
func _second_piece(bytes: PackedByteArray, cell: Vector2i) -> int:
	var size := cell / 2
	var filled := PackedByteArray()
	filled.resize(size.x * size.y)
	for y in size.y:
		for x in size.x:
			filled[y * size.x + x] = 1 if _solid(bytes, (y * 2 * cell.x + x * 2) * 4) else 0
	var sizes: Array[int] = [0, 0]
	for start in filled.size():
		if filled[start] == 0:
			continue
		filled[start] = 0
		var piece := PackedInt32Array([start])
		var i := 0
		while i < piece.size():
			var here := Vector2i(piece[i] % size.x, piece[i] / size.x)
			i += 1
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var next := here + Vector2i(dx, dy)
					if next.x >= 0 and next.y >= 0 and next.x < size.x and next.y < size.y and filled[next.y * size.x + next.x] == 1:
						filled[next.y * size.x + next.x] = 0
						piece.append(next.y * size.x + next.x)
		sizes.append(piece.size())
	sizes.sort()
	return sizes[-2]


## Kol çizgisi boyunca saydam kalan nokta sayısı. Noktalar nisan.py'nin 320x230 ölçeğinde: omuz (146,25, 93,75), kolun
## ortası y 99, gövde eğimi açının 0,22'si; hücre = tuval (2x) - (95, 18)
func _arm_holes(bytes: PackedByteArray, cell: Vector2i, angle: int) -> int:
	var shoulder := Vector2(146.25, 93.75)
	var lean := Vector2(-tan(deg_to_rad(angle * 0.22)) * 31.25, 0.0)
	var empty := 0
	for x in range(148, 177):
		for y: int in [97, 99, 101]:
			var at := shoulder + (Vector2(x, y) - shoulder).rotated(deg_to_rad(-angle)) + lean
			var spot := Vector2i((at * 2.0).round()) - Vector2i(95, 18)
			if not _solid(bytes, (spot.y * cell.x + spot.x) * 4):
				empty += 1
	return empty
