extends "res://tools/demo_gameplay.gd"
## Körmös denetimi (pencere açmaz): test odasında boy, yürüyüş, hamle süreleri, menzil, itilme, kesilme, ölüm, doğuş.
## godot --headless --fixed-fps 60 --path . res://tools/check_kormos.tscn   (APPDATA yolunda kut_demo olmalı)

const ROOM := "res://scenes/test_room.tscn"
const FLOOR_Y := 238.0
const SOURCE := "res://art_src/enemies/kul_bozkiri/kormos/anim/yurume_v4.json"
const SPOT := 470.0          ## Üstü açık, düz zemin
const LIMIT := 200.0         ## Denetimin en uzun süresi (sn)

var kormos: Kormos
var room: Node
var passed := 0
var failed := 0
var clock := 0.0             ## Oyun süresi: vuruş duraksaması sayılmaz
var entered: Dictionary[Kormos.State, float] = {}


func _play() -> void:
	room = (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if (node is Enemy and node.name != &"Kormos") or node is TrainingDummy:
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	kormos = room.get_node("Kormos") as Kormos
	add_child(room)
	kormos.state_changed.connect(func(s: Kormos.State) -> void: entered[s] = clock)
	await _frames(5)
	_check_look()
	await _check_walk()
	await _check_walk_frames()
	await _check_swing()
	await _check_dash_through()
	await _check_idle()
	await _check_light_hit()
	await _check_flinch()
	await _check_hurt_frames()
	await _check_heavy_hits()
	await _check_kill()
	await _check_deaths()
	await _check_death_pair()
	await _check_pair()
	await _check_shoulder()
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


func _physics_process(delta: float) -> void:
	clock += delta


## Denetim 70 saniyeyi geçti (omuz mesafesi eklenince): süre sınırı demo_gameplay.gd'dekinden geniş
func _process(_delta: float) -> void:
	_elapsed += 1
	if _elapsed > LIMIT * FPS:
		print("TAKILDI: süre doldu")
		get_tree().quit(1)


func _check(label: String, ok: bool, value: Variant = "") -> void:
	passed += int(ok)
	failed += int(not ok)
	print("%s  %s  %s" % ["gecti" if ok else "KALDI", label, value])


## Körmös SPOT'ta sola bakar hâlde, oyuncu yanında; herkes dinlenmiş ve tam can
func _reset(gap: float) -> void:
	_release_all()
	await _until(func() -> bool: return player.state != Player.State.DEAD)
	player.place_at(Vector2(SPOT + gap, FLOOR_Y))
	player.state = Player.State.MOVE
	player.combat.end(false)
	player.health.fill()
	player._iframe_timer = 0.0
	player.facing = -signf(gap)
	kormos.global_position = Vector2(SPOT, FLOOR_Y)
	kormos.velocity = Vector2.ZERO
	kormos.hp = kormos.stats.max_hp
	kormos._knock_timer = 0.0
	kormos._debt = 0.0
	kormos._enter(Kormos.State.IDLE)
	kormos._cooldown = 0.0
	kormos.visual.restore()
	await _frames(3)


func _check_look() -> void:
	# Duruşun ve darbenin her karesinde ayak aynı çizgide; duruş 164 px
	for pose: Node2D in [kormos.visual.stance, kormos.visual.hurt_figure]:
		var sprite := pose.get_node("Body") as Sprite2D
		var sheet := sprite.texture.get_image()
		var cell := Vector2i(sheet.get_width() / sprite.hframes, sheet.get_height() / sprite.vframes)
		var grounded := true
		var tall: Array[float] = []
		for i in sprite.hframes * sprite.vframes:
			var used := sheet.get_region(Rect2i(Vector2i(i % sprite.hframes, i / sprite.hframes) * cell, cell)).get_used_rect()
			grounded = grounded and used.end.y + sprite.offset.y == 0.0
			tall.append(used.size.y * kormos.visual.figure.scale.y * 4.0)
		_check("%s: butun karelerde ayak yerde" % pose.name, grounded)
		if pose == kormos.visual.stance:
			_check("boy 1080p'de 164 px", tall[0] == 164.0 and tall.min() >= 160.0 and tall.max() <= 165.0, tall)
	_check("can 6", kormos.hp == 6, kormos.hp)


func _check_walk() -> void:
	await _reset(-160.0)
	_check("150 birimden uzakta durur", kormos.state == Kormos.State.IDLE, kormos.state)
	await _reset(-120.0)
	_check("gorunce yurur", kormos.state == Kormos.State.WALK, kormos.state)
	var from := kormos.global_position.x
	await _wait(0.5)
	_check("ayardaki hizla yurur", absf(from - kormos.global_position.x - _data().walk_speed / 2.0) < 1.1, "%.1f" % (from - kormos.global_position.x))
	_check("sola bakar, resim aynalanmaz", kormos.facing == -1.0 and kormos.visual.scale.x == 1.0)
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE)
	var gap := absf(player.global_position.x - kormos.global_position.x)
	_check("34 birimde baltayi kaldirir", gap <= 34.0 and gap > 32.0, "%.1f" % gap)


## Yürüyüş kareleri: zemin ve baş hizası, iki hızda tur süresi, duruşa geçiş
func _check_walk_frames() -> void:
	var visual := kormos.visual
	var clip := visual.walk_clip
	var body := visual.walk_figure.get_node("Body") as Sprite2D
	var sheet := body.texture.get_image()
	var cell := Vector2i(sheet.get_width() / body.hframes, sheet.get_height() / body.vframes)
	var source: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
	var frames: Array = source["kareler"]
	_check("24 kare", clip.frame_count == 24 and frames.size() == 24, clip.frame_count)
	var same_head := true
	for i in frames.size():
		var used := sheet.get_region(Rect2i(Vector2i(i % body.hframes, i / body.hframes) * cell, cell)).get_used_rect()
		# Baş v6'nınki: miğfer ucu v6'da 43. satırda, kaynaktaki kayma kadar aşağıda; zemin 383
		same_head = same_head and used.position.y + body.offset.y == 43.0 + float(frames[i]["bas"][1]) - float(source["zemin_y"])
	_check("bas her karede v4 kaynagindaki yerde", same_head)
	var usual := _data().walk_speed
	for speed: float in [60.0, 45.0]:
		_data().walk_speed = speed
		await _reset(-148.0)
		await _until(func() -> bool: return visual.walk_figure.visible)
		_check("%d: yururken yalniz yuruyus gorunur" % int(speed), _shown() == "Walk" and body.frame == clip.start_frame, body.frame)
		var seen := {}
		var began := clock
		await _until(func() -> bool: return body.frame != clip.start_frame)
		while body.frame != clip.start_frame:
			seen[body.frame] = true
			await _frames(1)
		await _until(func() -> bool: return body.frame != clip.start_frame)
		_check("%d: tur %.2f sn, butun kareler" % [int(speed), 30.5 / speed], absf(clock - began - (30.5 + 30.5 / 24.0) / speed) < 0.04 and seen.size() == 23, "%.2f, %d" % [clock - began, seen.size()])
		_check("%d: yururken goz sonuk" % int(speed), not visual.eyes_lit())
		# Oyuncuya varınca geçiş beklenmez: balta hemen kalkar
		var poses := {}
		while kormos.state < Kormos.State.RAISE:
			await _frames(1)
			poses[_shown()] = true
		_check("%d: yuruyusten vurusa dogrudan" % int(speed), not poses.has("Settle") and _shown() == "Attack", poses.keys())
	_data().walk_speed = usual
	# Vuruş beklerken duran: geçiş kareleri, sonra duruş. Yürüyüşün her karesinden girilir
	await _reset(-200.0)                             # görüş dışında: hamle başlamasın
	var settle := visual.settle_figure.get_node("Body") as Sprite2D
	var right := true
	var longest := 0.0
	for frame in clip.frame_count:
		visual._travel = clip.start_of(frame) + 0.01
		visual._show(visual.walk_figure)
		visual.halt()
		var began := clock
		var entry := visual.settle_clip.entry_frames[frame]
		right = right and (_shown() == "Walk" if entry < 0 else _shown() == "Settle" and settle.frame == entry)
		await _until(func() -> bool: return _shown() == "Stance")
		longest = maxf(longest, clock - began)
	_check("gecis her adimdan girer, durusta biter", right and longest < 0.5, "%.2f" % longest)
	await _reset(-60.0)
	kormos._cooldown = 1.0
	await _until(func() -> bool: return _shown() == "Settle")
	_check("gecis davranisi bekletmez", kormos.state == Kormos.State.IDLE)
	kormos._cooldown = 0.0
	await _frames(1)
	_check("hamle gecisi keser", kormos.state == Kormos.State.RAISE and _shown() == "Attack", _shown())
	# Menzilin kıyısında gidip gelen oyuncu: resim titremez
	await _reset(-30.0)
	kormos._cooldown = 9.0
	await _frames(10)
	var changes := 0
	var was := _shown()
	for i in 60:
		player.global_position.x = kormos.global_position.x - (34.5 if i % 2 else 33.5)
		await _frames(1)
		changes += int(was != _shown())
		was = _shown()
	_check("menzil kiyisinda resim titremez", changes <= 1, changes)


## Görünen hâlin adı; birden çoksa hepsi
func _shown() -> String:
	var names: PackedStringArray = []
	for pose: Node2D in kormos.visual.figure.get_children():
		if pose.visible:
			names.append(pose.name)
	return "+".join(names)


func _check_swing() -> void:
	var visual := kormos.visual
	var body := visual.attack_figure.get_node("Body") as Sprite2D
	for side: float in [-1.0, 1.0]:
		await _reset(33.0 * side)
		var name := "sola" if side < 0.0 else "saga"
		_check("%s: hazirlikta goz isigi yanar" % name, kormos.state == Kormos.State.RAISE and visual.eyes_lit(), kormos.state)
		_check("%s: ayna" % name, visual.scale.x == -side and kormos.facing == side)
		var at := {}                                 # kare → ilk göründüğü an
		var straight := true
		var lit := true
		var hit_at := -1.0
		var trail_at := -1.0
		var dust := 0
		visual.ash._grains.clear()
		while kormos.state >= Kormos.State.RAISE:
			if not at.has(body.frame):
				at[body.frame] = clock
			straight = straight and _shown() == "Attack" and visual.figure.skew == 0.0 and visual.position == Vector2.ZERO
			lit = lit and visual.eyes_lit() == (body.frame < 8)
			if trail_at < 0.0 and visual.axe_trail.is_playing():
				trail_at = clock
			if hit_at < 0.0 and player.health.hp < 5:
				hit_at = clock
				dust = visual.ash._grains.size()
			await _frames(1)
		var raise := entered[Kormos.State.RAISE]
		var strike := entered[Kormos.State.STRIKE]
		var stuck := entered[Kormos.State.STUCK]
		_check("%s: hazirlik 600, vurus 100, toparlanma %.0f ms" % [name, (kormos.tough.stuck_time + kormos.tough.pull_time) * 1000.0], _near(strike - raise, 0.6) and _near(stuck - strike, 0.1) and _near(clock - stuck, kormos.tough.stuck_time + kormos.tough.pull_time), "%.3f / %.3f / %.3f" % [strike - raise, stuck - strike, clock - stuck])
		_check("%s: hasar 1, vurusun basinda" % name, player.health.hp == 4 and hit_at - strike < 0.04, "%.3f" % (hit_at - strike))
		_check("%s: 14 kare, isabet karesi vurusla ayni anda" % name, at.size() == 14 and absf(at[6] - strike) < 0.018 and absf(at[8] - stuck) < 0.018, "%d, %.3f, %.3f" % [at.size(), at[6] - strike, at[8] - stuck])
		_check("%s: figur yatmaz, kaymaz" % name, straight)
		_check("%s: goz 0-7 arasi yanar" % name, lit)
		_check("%s: balta izi balta indigi karede baslar, biter" % name, absf(trail_at - at[6]) < 0.001 and not visual.axe_trail.is_playing(), "%.3f" % (trail_at - at[6]))
		_check("%s: saplaninca toprak sicrar" % name, dust >= visual.strike_dust.count, dust)
		_check("%s: sonra durus" % name, _shown() == "Stance", _shown())
	# Saplanan balta alçaktan vurur: üstünden geçen kurtulur, yere basan ve içine koşan vurulur. [yükseklik, vuruştan sonra, değer mi]
	for item: Array in [[0.0, 0.0, true], [30.0, 0.0, true], [30.0, 0.04, false], [0.0, 0.04, true], [0.0, 0.05, true]]:
		await _reset(-33.0)
		if item[1] > 0.0:
			player.global_position.x = kormos.global_position.x - 80.0
		await _until(func() -> bool: return kormos.state == Kormos.State.STRIKE if item[1] > 0.0 else clock - entered[Kormos.State.RAISE] > 0.57)
		await _until(func() -> bool: return item[1] == 0.0 or clock - entered[Kormos.State.STRIKE] >= item[1])
		while kormos.state < Kormos.State.STUCK and player.health.hp == 5:
			player.global_position = Vector2(kormos.global_position.x - 28.0, FLOOR_Y - item[0])
			player.velocity = Vector2.ZERO
			await _frames(1)
		_check("ayak %d birimde, vurustan %d ms sonra: %s" % [item[0], item[1] * 1000.0, "deger" if item[2] else "degmez"], (player.health.hp == 4) == item[2], player.health.hp)
	for gap: float in [44.0, 50.0]:
		await _reset(-33.0)
		player.global_position.x = kormos.global_position.x - gap
		await _until(func() -> bool: return kormos.state == Kormos.State.STUCK)
		_check("%d birimde %s" % [int(gap), "deger" if gap < 46.0 else "degmez"], (player.health.hp == 4) == (gap < 46.0), player.health.hp)


func _data() -> KormosStats:
	return kormos.stats as KormosStats


## Figürün bütün parçaları gitti, yerde kül de yok
func _gone(who: Kormos) -> bool:
	return who.visual.ash_dissolve.is_finished()


func _whole(who: Kormos) -> bool:
	var visual := who.visual
	var body := visual.stance.get_node("Body") as Sprite2D
	var hurt := visual.hurt_figure.get_node("Body") as Sprite2D
	return visual.stance.visible and not visual.hurt_figure.visible and hurt.material == body.material \
			and not visual.ash_dissolve.is_playing() and body.material.get_shader_parameter(&"overlay_amount") == 0.0


## Her hâlde ölüm: açık darbe karesi, küle dönüş; ölü vurmaz, vurulmaz, 1,2 sn'de biter
func _check_deaths() -> void:
	var blow := HitData.create(9, 1.0, 190.0, 0.0)
	for when: StringName in [&"hazirlikta", &"vururken", &"saplanmisken", &"yururken", &"bosta", &"sersemken"]:
		await _reset(-160.0 if when == &"bosta" else (-120.0 if when == &"yururken" else -30.0))
		match when:
			&"hazirlikta":
				await _until(func() -> bool: return kormos.state == Kormos.State.HOLD)
			&"vururken":
				player.global_position.x = kormos.global_position.x - 80.0
				await _until(func() -> bool: return kormos.state == Kormos.State.STRIKE)
			&"saplanmisken":
				player.global_position.x = kormos.global_position.x - 80.0
				await _until(func() -> bool: return kormos.state == Kormos.State.STUCK)
			&"yururken":
				await _until(func() -> bool: return _shown() == "Walk")
			&"sersemken":
				kormos.hurtbox.receive_hit(HitData.create(1, 1.0, 190.0, 0.0))
				await _frames(3)
		var before := _sparks()
		player.health.fill()
		kormos.hurtbox.receive_hit(blow)
		await _frames(1)
		var visual := kormos.visual
		var opened := kormos.dead and _shown() == "Hurt" and _frame_of(visual.hurt_figure) == visual.hurt_clip.hold_frame and not visual.eyes_lit() and not visual.axe_trail.is_playing()
		_check("%s olur: en acik darbe karesi, goz ve iz sonuk" % when, opened, _shown())
		_check("  kivilcim hemen", _sparks() - before == kormos.stats.spark_drop, _sparks() - before)
		var died := clock
		var started := -1.0
		var finished := -1.0
		var lowest := -INF
		var highest := INF
		player.global_position.x = kormos.global_position.x - 20.0
		while clock - died < 1.3:
			if started < 0.0 and visual.ash_dissolve.is_playing():
				started = clock - died
			if finished < 0.0 and _gone(kormos):
				finished = clock - died
			for grain: AshDissolve.Grain in visual.ash_dissolve._grains:
				lowest = maxf(lowest, grain.position.y)
				highest = minf(highest, grain.position.y)
			if clock - died > 0.5:
				kormos.hurtbox.receive_hit(blow)
			await _frames(1)
		_check("  once acilir, 1,2 sn'de biter", started > 0.12 and started < 0.18 and finished > 0.9 and finished <= 1.22, "%.2f / %.2f" % [started, finished])
		_check("  kul yerin altina ve basin ustune cikmaz", lowest <= FLOOR_Y and highest > FLOOR_Y - 45.0, "%.1f - %.1f" % [FLOOR_Y - lowest, FLOOR_Y - highest])
		_check("  olu vurmaz, vurulmaz", player.health.hp == player.health.max_hp and kormos.hp <= 0 and _sparks() <= before + kormos.stats.spark_drop, player.health.hp)
		player.place_at(Vector2(160.0, FLOOR_Y))
		await _until(func() -> bool: return not kormos.dead)
		_check("  yeniden dogunca tam gorunur", _whole(kormos), _shown())


func _sparks() -> int:
	return room.get_children().filter(func(node: Node) -> bool: return node is KutSpark).size()


## İki ölüm birbirine karışmaz; yarıda silinen hata bırakmaz; ölü arkadaşın yolunu kesmez
func _check_death_pair() -> void:
	await _reset(-120.0)
	var pair: Array[Kormos] = []
	for i in 2:
		var one := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
		one.position = Vector2(SPOT - 20.0 * (i + 1), FLOOR_Y)
		room.add_child(one)
		pair.append(one)
	await _frames(2)
	_check("onundeki diri yol keser", kormos._ally_ahead())
	for one: Kormos in pair:
		one.hurtbox.receive_hit(HitData.create(9, 1.0, 190.0, 0.0))
	_check("onundeki olu yol kesmez", not kormos._ally_ahead())
	await _wait(0.45)
	var first := pair[0].visual.ash_dissolve
	var second := pair[1].visual.ash_dissolve
	_check("ikisi ayri ayri cozulur", first._material != second._material and first.grain_count() > 0 and second.grain_count() > 0, [first.grain_count(), second.grain_count()])
	_check("diri olan etkilenmez", kormos.visual.hurt_figure.get_node("Body").material == kormos.visual.stance.get_node("Body").material)
	pair[0].queue_free()
	await _frames(2)
	_check("yarida silinen gider, oteki surer", not is_instance_valid(pair[0]) and second.is_playing() and second.grain_count() > 0)
	await _wait(1.0)
	_check("oteki de biter, silinir", not is_instance_valid(pair[1]))


## İki Körmös aynı yandan gelir: üst üste binmez; birinin alçalan vuruş alanı ötekini değiştirmez
func _check_pair() -> void:
	await _reset(-120.0)
	var second := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	second.position = Vector2(SPOT + 20.0, FLOOR_Y)
	room.add_child(second)
	player._iframe_timer = 9.0
	var closest := INF
	var other_height := 0.0
	var flips := 0
	var was := second.state
	for i in 240:
		await _frames(1)
		if i > 60:
			closest = minf(closest, absf(second.global_position.x - kormos.global_position.x))
		if was != second.state and second.state == Kormos.State.IDLE:
			flips += 1
		was = second.state
		if kormos.state == Kormos.State.STUCK:
			other_height = (second.axe.get_node("CollisionShape2D") as CollisionShape2D).shape.size.y
	_check("ikisi ust uste binmez", closest > _data().ally_spacing - 5.0, "%.1f" % closest)
	_check("arkadaki yurur durur titremez", flips <= 4, flips)
	_check("vurus alanlari ayri", other_height == _data().axe_reach.y, other_height)
	second.queue_free()


func _near(measured: float, seconds: float) -> bool:
	return absf(measured - seconds) < 0.026


func _check_dash_through() -> void:
	await _reset(-30.0)
	await _until(func() -> bool: return kormos.state == Kormos.State.HOLD)
	await _dash_toward(&"move_right")
	await _until(func() -> bool: return kormos.state == Kormos.State.STUCK)
	_check("icinden dash: hasar yok, arkasina gecer", player.health.hp == 5 and player.global_position.x > kormos.global_position.x, player.health.hp)
	_check("vururken donmez", kormos.facing == -1.0)
	await _until(func() -> bool: return kormos.state < Kormos.State.RAISE)
	await _frames(2)
	_check("sonra doner", kormos.facing == 1.0)
	var pull_end := clock
	player.global_position.x = kormos.global_position.x + 30.0
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE)
	_check("hamle arasi ayardaki kadar", _near(clock - pull_end, _data().attack_cooldown), "%.3f" % (clock - pull_end))


func _frame_of(pose: Node2D) -> int:
	return (pose.get_node("Body") as Sprite2D).frame


## Boşta durma: ilk kareden başlar, sırayla döner; birlikte duran iki Körmös aynı anda solumaz
func _check_idle() -> void:
	await _reset(-200.0)
	var second := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	second.position = Vector2(SPOT + 40.0, FLOOR_Y)
	room.add_child(second)
	kormos.visual.stand()
	second.visual.stand()
	_check("durus ilk kareden baslar", _frame_of(kormos.visual.stance) == 0 and _frame_of(second.visual.stance) == 0)
	var order: Array[int] = [0]
	var starts: Array[float] = []
	var together := 0
	for i in 330:
		await _frames(1)
		var frame := _frame_of(kormos.visual.stance)
		if frame != order[-1]:
			order.append(frame)
			if frame == 1:
				starts.append(clock)
		together += int(frame in [7, 8] and _frame_of(second.visual.stance) in [7, 8])   # başın en alçak olduğu kareler
	_check("kareler sirayla doner", order.slice(0, 25) == range(12) + range(12) + [0], order)
	_check("dongu 1,8 sn", starts.size() >= 2 and _near(starts[1] - starts[0], 1.8), starts)
	_check("ikisi ayni anda solumaz", together < 8, together)
	_check("dururken goz sonuk", not kormos.visual.eyes_lit())
	var clip := kormos.visual.idle_clip
	var wrapped: Array[int] = []
	for before: float in [0.0004, 0.0001, 0.000001, 0.0]:   # turun bitmesine bu kadar kala (TimedClip.TOLERANCE içinde)
		for time: float in [clip.length() - 0.05, clip.length() - before]:
			kormos.visual._idle_time = time
			kormos.visual._process(0.0)
			wrapped.append(_frame_of(kormos.visual.stance))
	_check("turun sonunda ilk kareye sarar", wrapped == ([11, 0, 11, 0, 11, 0, 11, 0] as Array[int]), wrapped)
	second.queue_free()


## Hafif vuruş: dururken 120 ms ilk darbe karesi; hamleyi ve yürüyüşü bölmez
func _check_flinch() -> void:
	var light := HitData.create(1, 1.0, 30.0, 0.0)
	await _reset(-30.0)
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE)
	kormos.hurtbox.receive_hit(light)
	await _frames(1)
	_check("hamlede irkilme karesi yok", _shown() == "Attack" and kormos.state == Kormos.State.RAISE, _shown())
	await _reset(-30.0)
	kormos._enter(Kormos.State.IDLE)
	kormos._cooldown = 9.0
	kormos.visual.stand()
	await _frames(40)
	kormos.hurtbox.receive_hit(light)
	kormos._debt = 0.0                               # borçlu olan irkilmeyi yarıda bırakır, baltasını kaldırır
	var began := clock
	var only_first := true
	_check("dururken irkilir", _shown() == "Hurt" and not kormos.visual.eyes_lit(), _shown())
	while _shown() == "Hurt":
		only_first = only_first and _frame_of(kormos.visual.hurt_figure) == 0
		await _frames(1)
	_check("irkilme 120 ms, tek kare, sonra durus", only_first and _near(clock - began, 0.12) and _shown() == "Stance" and _frame_of(kormos.visual.stance) == 0, "%.3f" % (clock - began))
	kormos.hurtbox.receive_hit(light)
	await _frames(2)
	_check("  borcluysa irkilmeden baltasini kaldirir", kormos.is_answering and _shown().begins_with("Attack"), _shown())
	await _reset(-140.0)
	await _until(func() -> bool: return _shown() == "Walk")
	kormos.hurtbox.receive_hit(light)
	await _frames(1)
	_check("yururken yuruyus karesi kalir", _shown() == "Walk", _shown())


## Sersemleme: dört kare süresinde, yatış yok; uzatılınca artan süre en açık karede
func _check_hurt_frames() -> void:
	var heavy := HitData.create(1, 1.0, 190.0, 0.0)
	for extra: float in [0.0, 0.4]:
		await _reset(-200.0)
		_data().stagger_time = 0.3 + extra
		kormos.hurtbox.receive_hit(heavy)
		var spent := [0, 0, 0, 0]
		var straight := true
		while kormos.state == Kormos.State.STAGGER:
			spent[_frame_of(kormos.visual.hurt_figure)] += 1
			straight = straight and _shown() == "Hurt" and kormos.visual.figure.skew == 0.0 and not kormos.visual.eyes_lit()
			await _frames(1)
		var wanted := [0.06, 0.12 + extra, 0.06, 0.06]
		var right := true
		for i in 4:
			right = right and absf(spent[i] / 60.0 - wanted[i]) < 0.026
		_check("sersemleme %d ms: dort kare suresinde" % int(300 + extra * 1000), right, spent)
		_check("  yatmaz, goz sonuk, durusun ilk karesine doner", straight and _shown() == "Stance" and _frame_of(kormos.visual.stance) == 0, _shown())
	_data().stagger_time = 0.3


func _check_light_hit() -> void:
	await _reset(-30.0)
	var from := kormos.global_position.x
	await _strike()
	await _wait(0.2)
	_check("kombo 1: 1 hasar, ~2 birim itilir", kormos.hp == 5 and absf(kormos.global_position.x - from - 2.0) < 0.5, "%.2f" % (kormos.global_position.x - from))
	await _until(func() -> bool: return kormos.state == Kormos.State.STRIKE)
	_check("hafif vurus hamleyi kesmez", _near(clock - entered[Kormos.State.RAISE], 0.6), "%.3f" % (clock - entered[Kormos.State.RAISE]))


func _check_heavy_hits() -> void:
	await _reset(-30.0)
	player._iframe_timer = 9.0                       # tam kombo 0,63 sn'de biter, balta 0,60'ta iner: ölçüm bölünmesin
	for i in 2:
		await _strike()
	var from := kormos.global_position.x
	await _until(func() -> bool: return kormos.state == Kormos.State.STUCK)   # kalkmış baltayı kombo durdurmaz (check_feel)
	await _strike()
	_check("kombo 3 sapli baltada sersemletir", kormos.state == Kormos.State.STAGGER and not kormos.visual.eyes_lit() and not kormos.visual.axe_trail.is_playing() and _shown() == "Hurt", kormos.state)
	_check("tam kombo 4 hasar", kormos.hp == 2, kormos.hp)
	var since := entered[Kormos.State.STAGGER]
	await _until(func() -> bool: return kormos.state != Kormos.State.STAGGER)
	var pushed := kormos.global_position.x - from
	_check("17-20 birim itilir", pushed > 16.0 and pushed < 21.0, "%.1f" % pushed)
	_check("300 ms sersemler", _near(clock - since, 0.3), "%.3f" % (clock - since))
	player.global_position.x = kormos.global_position.x - 30.0
	var free_at := clock
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE)
	_check("ayilinca beklemeden hamle", clock - free_at < 0.04, "%.3f" % (clock - free_at))
	for step: AttackStep in [player.combat.heavy_step, player.combat.slam_step]:
		await _reset(-30.0)
		var raised := kormos.state == Kormos.State.RAISE
		var blow := HitData.create(step.damage, 1.0, step.knockback, 0.0)
		blow.crushing = step.crushing
		kormos.hurtbox.receive_hit(blow)
		await _frames(1)
		from = SPOT
		_check("%s kalkmis baltayi keser" % step.resource_name, raised and kormos.state == Kormos.State.STAGGER, kormos.state)
		await _until(func() -> bool: return kormos.state != Kormos.State.STAGGER)
		_check("%s 17-20 birim iter" % step.resource_name, kormos.global_position.x - from > 16.0 and kormos.global_position.x - from < 21.0, "%.1f" % (kormos.global_position.x - from))


func _check_kill() -> void:
	await _reset(-30.0)
	player._iframe_timer = 9.0
	var sparks := player.spark_count()
	for i in 5:
		if not kormos.dead:
			if i == 3:
				player.global_position.x = kormos.global_position.x - 26.0
			await _strike()
	_check("tam kombo + 2 vurusta olur", kormos.dead, kormos.hp)
	await _wait(1.25)
	_check("figur ve kul kaybolur", _gone(kormos), kormos.visual.ash_dissolve.grain_count())
	player.place_at(Vector2(160.0, FLOOR_Y))
	await _wait(3.0)
	_check("3 sn sonra yerinde dogar", not kormos.dead and kormos.hp == 6 and kormos.hurtbox.active, kormos.hp)
	_check("  tam gorunur", _whole(kormos), _shown())
	var alone := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	alone.position = Vector2(SPOT, FLOOR_Y)
	room.add_child(alone)
	await _frames(2)
	alone.hurtbox.receive_hit(HitData.create(9, 1.0, 80.0, 0.0))
	await _wait(1.3)
	_check("dogma kapaliyken silinir", not is_instance_valid(alone))
	print("kivilcim: ", sparks, " -> ", player.spark_count())


## Omuz mesafesi: iç içe giren iki Körmös'ten biri yana kayar (ShoulderRoom, data/enemies/kormos_shoulder.tres)
func _check_shoulder() -> void:
	var rules := kormos.shoulder_rules
	_check("omuz mesafesi acik: 18 birim, 20 yukseklik, 120 hiz, 34 balta payi", rules != null and rules.is_on and rules.gap == 18.0 and rules.level == 20.0 and rules.speed == 120.0 and rules.swing_reach == 34.0)
	_check("  kayarken yuruyus karesi kapali", rules != null and not rules.steps)
	var second := await _stack(-30.0, 6.0)
	var fastest := 0.0
	var pushed := 0                          ## İtildiği kare sayısı
	var stood := true
	var widest := 0.0
	for i in 150:
		var before := second.global_position.x
		var pushing := second._shoulder.side() != 0.0
		await _frames(1)
		fastest = maxf(fastest, second.global_position.x - before)
		pushed += int(pushing)
		stood = stood and (not pushing or second.visual.stance.visible and not second.visual.walk_figure.visible)
		widest = maxf(widest, second.global_position.x - kormos.global_position.x)
	_check("ic ice girenlerden oyuncuya uzak olan kayar, saniyede 120 birim", is_equal_approx(fastest, rules.speed / 60.0), fastest)
	_check("  aralari 18 birim olunca itme biter (6 kare)", pushed == 6, pushed)
	_check("  hizi sonerken en cok 32 birime acilir", widest > rules.gap and widest < 32.5, "%.1f" % widest)
	var apart := second.global_position.x - kormos.global_position.x
	_check("  sonra yuruyup yaklasir, durur; yeniden itilmez", apart >= rules.gap and apart <= _data().ally_spacing + 0.5 and second.state == Kormos.State.IDLE, "%.1f" % apart)
	_check("  oyuncuya yakin olan yerinde", absf(kormos.global_position.x - SPOT) < 0.5, kormos.global_position.x - SPOT)
	_check("  durdugu karede kayar: itilirken yuruyus karesi yok", stood)
	second.free()

	second = await _stack(-30.0, 3.0)
	second._enter(Kormos.State.RAISE)
	await _frames(12)
	_check("baltasi kalkmis olan yerini birakmaz, oteki kayar", absf(second.global_position.x - SPOT - 3.0) < 0.5 and kormos.global_position.x < SPOT - 10.0, [second.global_position.x - SPOT, kormos.global_position.x - SPOT])
	second.free()

	second = await _stack(-32.0, 6.0)
	kormos._enter(Kormos.State.RAISE)
	second._enter(Kormos.State.RAISE)
	await _frames(10)
	_check("ikisinin de baltasi kalkmis, uzaktaki oyuncuya 34'ten uzak: kimse kaymaz", absf(second.global_position.x - SPOT - 6.0) < 0.5 and absf(kormos.global_position.x - SPOT) < 0.5, [second.global_position.x - SPOT, kormos.global_position.x - SPOT])
	second.free()

	second = await _stack(-30.0, 6.0)
	second._enter(Kormos.State.STAGGER)
	await _frames(10)
	_check("sersem olan kaymaz, sira onda olsa da yerini oteki acar", absf(second.global_position.x - SPOT - 6.0) < 0.5 and kormos.global_position.x < SPOT - 10.0, [second.global_position.x - SPOT, kormos.global_position.x - SPOT])
	second.free()

	second = await _stack(-30.0, 6.0)
	second._enter(Kormos.State.STUCK)
	await _frames(10)
	_check("baltasi yere sapli olan kaymaz, sira onda olsa da yerini oteki acar", second.state == Kormos.State.STUCK and absf(second.global_position.x - SPOT - 6.0) < 0.5 and kormos.global_position.x < SPOT - 10.0, [second.global_position.x - SPOT, kormos.global_position.x - SPOT])
	second.free()

	second = await _stack(-30.0, 6.0)
	second._enter(Kormos.State.PULL)
	await _frames(5)
	_check("baltasini soken kaymaz, yerini oteki acar", second.state == Kormos.State.PULL and absf(second.global_position.x - SPOT - 6.0) < 0.5 and kormos.global_position.x < SPOT - 5.0, [Kormos.State.keys()[second.state], second.global_position.x - SPOT, kormos.global_position.x - SPOT])
	second.free()

	second = await _stack(-30.0, 6.0)
	second.order = Kormos.Order.PASS
	_check("oyuncunun obur yanina dolanan itilmez, itmez", second._shoulder.side() == 0.0 and kormos._shoulder.side() == 0.0)
	second.order = Kormos.Order.NONE
	second.global_position.y -= rules.level + 4.0
	_check("basamak ustundeki alttakini itmez", second._shoulder.side() == 0.0)
	second.free()

	second = await _stack(-30.0, 6.0)
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(8.0, 80.0)
	wall.add_child(shape)
	wall.collision_layer = (room.get_node("WallRight") as StaticBody2D).collision_layer
	wall.position = Vector2(SPOT + 6.0 + 14.0, FLOOR_Y - 40.0)
	room.add_child(wall)
	await _frames(12)
	_check("duvara dogru kaymaz", second.global_position.x - SPOT < 9.0, second.global_position.x - SPOT)
	wall.free()
	second.free()

	rules.is_on = false
	second = await _stack(-30.0, 6.0)
	await _frames(12)
	_check("tek satirla donus (is_on kapali): ic ice kalirlar", absf(second.global_position.x - SPOT - 6.0) < 0.5, second.global_position.x - SPOT)
	rules.is_on = true
	second.free()

	rules.steps = true
	second = await _stack(-30.0, 1.0)
	var stepped := false
	for i in 12:
		await _frames(1)
		stepped = stepped or second.visual.walk_figure.visible
	_check("yuruyus karesi acikken kayan adim atar", stepped)
	await _wait(0.8)
	_check("  kayma bitince durusa iner", second.visual.stance.visible and second.state == Kormos.State.IDLE, second.state)
	rules.steps = false
	second.free()
	await _frames(2)


## İkinci bir Körmös, ilkinin `inside` birim sağında; oyuncu `gap` ötede, ikisi de saldırmaz
func _stack(gap: float, inside: float) -> Kormos:
	await _reset(-200.0)
	kormos._cooldown = 9.0                   # oyuncu yanına gelince baltasını kaldırmasın
	kormos.global_position = Vector2(SPOT, FLOOR_Y)
	kormos.velocity = Vector2.ZERO
	kormos._enter(Kormos.State.IDLE)
	kormos.visual.restore()
	player.place_at(Vector2(SPOT + gap, FLOOR_Y))
	player._iframe_timer = 9.0
	var second := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	second.position = Vector2(SPOT + inside, FLOOR_Y)
	room.add_child(second)
	kormos._cooldown = 9.0
	second._cooldown = 9.0
	await _frames(2)                         # yenisi oyuncuyu görsün
	second.global_position.x = SPOT + inside
	second.velocity = Vector2.ZERO
	return second

