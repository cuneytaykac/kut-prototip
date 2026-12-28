extends "res://tools/check_steppe_fight.gd"
## Oyuncunun kendi davranışı (ana oyunun yalın oyuncusunda da): havada yön, tuş işareti, fren ve toz. Kül Bozkırı denemesinin
## sert düşmanı, yeni koşusu ile beş ağır anın sesi, dövüş seslerinin U anahtarı. Pencere açmaz.
## godot --headless --fixed-fps 60 --path . res://tools/check_feel.tscn

const STONE_ROOM := 0
const HEAVY := {&"balta_yer": 2, &"domuz_duvar": 2, &"can_gitti": 3, &"dusman_kul": 3, &"gok_in": 2}

const PLAIN_WAY := 179.5                            ## Tuşsuz uçuşun yolu (birim); havada yön gelmeden önceki de buydu
const CARRIED := 39.0                               ## Havada vuruş yön dinlemezken, sola basılı da olsa sağa bu kadar gidilirdi

var clock: float = 0.0                              ## Oyunun saati: donma sayılmaz
var heard: Dictionary[StringName, Array] = {}        ## Ses → çaldığı anlar (fizik karesi) ve düzeyi


func _run() -> void:
	world = (load(SCENE) as PackedScene).instantiate() as SteppeTrial
	add_child(world)
	player = world.player
	await _frames(5)
	for kind: StringName in world.tweaks.sounds.sounds:
		world.tweaks.sounds.sounds[kind].played.connect(func(_variant: int, _pitch: float, db: float) -> void: _hear(kind, db))
	await _check_keys()
	await _check_leap_brake()
	await _check_air_strike()
	await _check_signs()
	await _check_run()
	await _check_plant()
	await _check_edge_dust()
	await _check_soft()
	await _check_friend()
	await _check_tough()
	await _check_axe_sound()
	await _check_other_sounds()
	await _check_sides()
	await _check_fight_sounds()
	await _check_plain_player()
	_finish()


func _physics_process(delta: float) -> void:
	clock += delta


func _hear(kind: StringName, db: float) -> void:
	if not heard.has(kind):
		heard[kind] = []
	heard[kind].append([Engine.get_physics_frames(), db, clock])


func _count(kind: StringName) -> int:
	return heard.get(kind, []).size()


## Yumuşak düşmana tek satırla dönülür (ToughRules.is_on); veri paylaşılır, dosyaya yazılmaz
func _turn(on: bool) -> void:
	world.tweaks.rules.tough.is_on = on


func _let_go() -> void:
	for action: StringName in [&"move_left", &"move_right", &"jump", &"attack", &"dash", &"parry"]:
		Input.action_release(action)


## 28 Aralık: yeni baltalının sert verisi ayrı dosyada; öteki sayıları aynı, yalnız balta kutuları yeni çizimin
func _tough_as_ruled(kormos: Kormos, shared: ToughRules) -> bool:
	if kormos is KormosYeni:
		return kormos.tough != null and kormos.tough.resource_path == "res://data/enemies/kormos_yeni_tough.tres"
	return kormos.tough == shared


# ---------------- Tuşlar ----------------

func _check_keys() -> void:
	var label := world.get_node(^"HUDLayer/TrialSwitch") as TrialSwitch
	var rules := world.tweaks.rules
	var first := _living().filter(func(enemy: Enemy) -> bool: return enemy is Kormos)
	_check("aciklik: sert dusman acik, Kormos'un kendi verisi", rules.tough.is_on and rules.tough.resource_path == "res://data/enemies/kormos_tough.tres" and not first.is_empty() and first.all(_tough_as_ruled.bind(rules.tough)), first.size())
	_check("  ekranda yalniz karar bekleyen yazar: tempo (adim sesinin karari verildi, yazisi yok)", label.text == "Tempo: Hızlı  [F8 / T]", label.text)
	var font := label.get_theme_font(&"font")
	_check("    hicbir satir ekrandan tasmaz", Array(label.text.split("\n")).all(func(line: String) -> bool: return label.global_position.x + font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size(&"font_size")).x <= world.get_viewport().get_visible_rect().size.x) and label.global_position.y + label.get_minimum_size().y <= world.get_viewport().get_visible_rect().size.y, [label.global_position, label.get_minimum_size()])
	var room := world._room
	for number: Key in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9]:
		_press_number(label, number)
	_check("  1-9 bosta: karari verilenin tusu ve yazisi yok, oda surer", rules.tough.is_on and label.text == "Tempo: Hızlı  [F8 / T]" and world._room == room, label.text)
	_check("  kalici olanlar oyuncunun kendisinde: isaret, toz, fren", _signs() != null and _dust() != null and (player.get_node(^"Animator") as PlayerAnimator).brake.resource_path == "res://data/player_run_brake.tres")
	_check("  kosu oyuncunun kendisinde", player.visual.run_clip() == &"run_v3" and player.visual.plant.resource_path == "res://data/player_run_plant.tres", player.visual.run_clip())
	var hud := world.get_node(^"HUDLayer/HUD") as Hud
	_check("  ustteki siyah cubuk denemede yok, ana oyunda durur", not hud.shows_corruption and Hud.new().shows_corruption)
	for kind: StringName in HEAVY:
		var sound := world.tweaks.sounds.sounds.get(kind) as VariedSound
		_check("  %s: %d cesit yuklu" % [kind, HEAVY[kind]], sound != null and sound.variants.size() == HEAVY[kind])


func _press_number(label: TrialSwitch, number: Key) -> void:
	label._unhandled_key_input(_key_press(number))


func _key_press(code: Key) -> InputEventKey:
	var key := InputEventKey.new()
	key.physical_keycode = code
	key.keycode = code
	key.pressed = true
	return key


# ---------------- Havada yön ----------------

func _stone() -> LeapStone:
	return get_tree().get_nodes_in_group(LeapStone.GROUP).filter(func(one: LeapStone) -> bool: return not one.is_queued_for_deletion())[0] as LeapStone


## Taştan sağa uçar; burst bitince key'e basar. Dönen: yere değene ya da limit kareye dek gittiği yol
func _leap_far(key: StringName) -> float:
	_let_go()
	await _quiet_room(STONE_ROOM)
	for enemy: Enemy in _living():
		enemy.free()
	player.place_at(_stone().global_position + Vector2(-6.0, 0.0))
	player.facing = 1.0
	await _frames(6)
	var from := player.global_position.x
	await _tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.LEAP, 6)
	if key != &"":
		Input.action_press(key)
	for i in 34:
		await _frames(1)
		if player.state != Player.State.LEAP:
			break
	var gone := player.global_position.x - from
	_let_go()
	return gone


func _check_leap_brake() -> void:
	var free := await _leap_far(&"")
	var ahead := await _leap_far(&"move_right")
	var back := await _leap_far(&"move_left")
	_check("tastan ucus: tussuz ve ileride yolun kendisi", absf(free - PLAIN_WAY) < 0.5 and absf(ahead - PLAIN_WAY) < 0.5, [free, ahead])
	_check("  geri tusu frenler ama geri goturmez", back < free - 30.0 and back > 60.0, back)


## Sağa koşup zıplar, havada vururken sola basar; vuruş boyunca gittiği yol
func _strike_back() -> float:
	_let_go()
	await _quiet_room(STONE_ROOM)
	for enemy: Enemy in _living():
		enemy.free()
	player.place_at(Vector2(560.0, FLOOR))
	await _frames(4)
	Input.action_press(&"move_right")
	await _frames(12)
	Input.action_press(&"jump")
	await _frames(6)
	await _tap(&"attack")
	await _until(func() -> bool: return player.state == Player.State.ATTACK, 4)
	Input.action_release(&"move_right")
	Input.action_press(&"move_left")
	var from := player.global_position.x
	while player.state == Player.State.ATTACK and not player.is_on_floor():
		await _frames(1)
	var gone := player.global_position.x - from
	_let_go()
	return gone


func _check_air_strike() -> void:
	var gone := await _strike_back()
	_check("havada vururken yon isler: ters tus durdurup geri goturur", gone < CARRIED - 20.0, gone)


# ---------------- Tuş işareti ----------------

func _signs() -> KeySigns:
	return player.get_node_or_null(^"KeySigns") as KeySigns


func _dust() -> GroundDust:
	return player.get_node_or_null(^"GroundDust") as GroundDust


func _texts() -> Array:
	return _signs().shown().map(func(one: KeySigns.Sign) -> Array: return [one.text, one.is_bright])


func _check_signs() -> void:
	_let_go()
	_signs().start_over()
	await _quiet_room(STONE_ROOM)
	var stone := _stone().global_position
	player.place_at(stone + Vector2(-150.0, 0.0))
	await _frames(6)
	_check("tasa uzakken isaret yok", _texts().is_empty(), _texts())
	player.place_at(stone + Vector2(-60.0, 0.0))
	await _frames(4)
	_check("  yaklasinca da yok: silik hal kalkti", _texts().is_empty(), _texts())
	player.place_at(stone + Vector2(-6.0, 0.0))
	await _frames(4)
	_check("  firlatacagi yerde Shift, parlak", _texts() == [["Shift", true]], _texts())
	var visitor := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	visitor.position = stone + Vector2(60.0, 0.0)
	world.fight._admit(visitor, false)
	visitor.set_physics_process(false)
	await _frames(2)
	_check("    yaninda dusman varken cikmaz", _texts().is_empty(), _texts())
	visitor.free()
	player.dash._cooldown_timer = 0.2
	await _frames(2)
	var waiting := _texts().is_empty()
	await _frames(14)
	_check("    dash dolmadan cikmaz, dolunca cikar", waiting and _texts() == [["Shift", true]], _texts())
	await _check_sign_tells_truth(stone)
	player.dash._cooldown_timer = 0.0
	player.facing = 1.0
	player.place_at(stone + Vector2(-6.0, 0.0))
	await _frames(20)
	await _tap(&"dash")
	await _frames(4)
	_check("  sicrayinca kaybolur", player.state == Player.State.LEAP and _texts().is_empty(), _texts())
	await _frames(60)
	player.place_at(stone + Vector2(-6.0, 0.0))
	await _frames(4)
	_check("    bir daha cikmaz", _texts().is_empty(), _texts())
	await _check_axe_lessons()
	world.restart()
	await _frames(20)
	player.place_at(_stone().global_position + Vector2(-6.0, 0.0))
	for enemy: Enemy in _living():
		enemy.free()
	await _frames(4)
	_check("  R ikisini de yeniden ogretir", _signs()._met[KeySigns.Lesson.AXE] == 0 and _texts() == [["Shift", true]], [_signs()._met[KeySigns.Lesson.AXE], _texts()])


## Taşın çevresinde her yerde: işaret, dash'in gerçekten fırlattığı yerde vardır, başka yerde yoktur
func _check_sign_tells_truth(stone: Vector2) -> void:
	var wrong: Array = []
	var launched := 0
	for facing: float in [1.0, -1.0]:
		for x in range(-48, 49, 6):
			_signs().start_over()
			player.place_at(stone + Vector2(x, 0.0))
			player.facing = facing
			player.velocity = Vector2.ZERO
			player.state = Player.State.MOVE
			player.dash.refill()
			player.dash._cooldown_timer = 0.0
			await _frames(4)
			var told := not _texts().is_empty()
			await _tap(&"dash")
			await _until(func() -> bool: return player.state != Player.State.MOVE, 4)
			var leapt := player.state == Player.State.LEAP
			launched += int(leapt)
			if told != leapt:
				wrong.append([facing, x, told, leapt])
			await _until(func() -> bool: return player.state == Player.State.MOVE, 90)
	_check("  34 yerde denendi: isaret = basinca gercekten firlatir", wrong.is_empty() and launched >= 6 and launched <= 28, [launched, wrong])
	_signs().start_over()


## Q: üç başarıya dek, her başarıda bir kademe ufak ve silik; oda değişse de unutulmaz
func _check_axe_lessons() -> void:
	var rules := _signs().rules
	var seen: Array[Array] = []
	for i in rules.axe_lessons + 1:
		var kormos := await _duel(28.0)
		kormos._enter(Kormos.State.RAISE)
		await _frames(1)
		var dim := _texts()
		var lit_at := INF
		var big := 0.0
		var strong := 0.0
		while kormos.hit_in() > 0.1:
			await _frames(1)
			if not _texts().is_empty():
				big = _signs().shown()[-1].size
				strong = _signs().shown()[-1].strength
			if lit_at == INF and _texts() == [["Q", true]]:
				lit_at = kormos.hit_in()
		if i == 0:
			_check("  balta kalkinca Q silik, inmesine 0,4 sn kala parlar", dim == [["Q", false]] and absf(lit_at - rules.bright) < 0.034, [dim, lit_at])
		await _tap(&"parry")
		await _until(func() -> bool: return kormos.state == Kormos.State.STAGGER, 20)
		await _frames(2)
		if i == 0:
			_check("  karsilayinca kaybolur", kormos.state == Kormos.State.STAGGER and _texts().is_empty(), _texts())
		seen.append([snappedf(big, 0.01), snappedf(strong, 0.01)])
	_check("  Q uc basariya dek, her birinde ufalir ve silinir; dorduncude yok", rules.axe_lessons == 3 and str(seen) == str([[1.0, 1.0], [0.85, 0.75], [0.7, 0.5], [0.0, 0.0]]), seen)
	_signs()._met[KeySigns.Lesson.AXE] = 1
	var missed := await _duel(28.0)
	missed._enter(Kormos.State.RAISE)
	await _until(func() -> bool: return missed.state == Kormos.State.PULL or missed.state == Kormos.State.STUCK, 120)
	_check("    karsilanmayan balta sayilmaz", _signs()._met[KeySigns.Lesson.AXE] == 1, _signs()._met[KeySigns.Lesson.AXE])
	_signs()._met[KeySigns.Lesson.AXE] = rules.axe_lessons
	await _check_other_lessons()


## Domuzun koşusu ve ok ayrı derstir: balta öğrenilmişken de çıkar, ilk karşılamada biter
func _check_other_lessons() -> void:
	var rules := _signs().rules
	for scene: String in ["res://scenes/boar.tscn", "res://scenes/okcu_yeni.tscn"]:
		var title := "domuz" if scene.contains("boar") else "ok"
		var lesson := KeySigns.Lesson.CHARGE if title == "domuz" else KeySigns.Lesson.ARROW
		var axes: int = _signs()._met[KeySigns.Lesson.AXE]
		for i in 3:                                   # ilki karşılanmaz, ikincisi karşılanır, üçüncüde işaret yok
			(await _duel(28.0)).free()
			var enemy := (load(scene) as PackedScene).instantiate() as Enemy
			enemy.position = Vector2(520.0, FLOOR)
			world.fight._admit(enemy)
			var dim := false
			var lit_at := INF
			var early := 0
			for tick in 400:
				if enemy.hit_in() <= 0.06:
					break
				await _frames(1)
				if _texts().is_empty():
					continue
				early += int(enemy.hit_in() == INF)
				dim = dim or _texts() == [["Q", false]]
				if lit_at == INF and _texts() == [["Q", true]]:
					lit_at = enemy.hit_in()
			if i == 0:
				_check("  %s gelirken Q silik, %.1f sn kala parlar; hamlesiz yok" % [title, rules.bright], dim and absf(lit_at - rules.bright) < 0.05 and early == 0, [dim, lit_at, early])
				await _until(func() -> bool: return player.health.hp < player.health.max_hp, 60)
				_check("    karsilanmayan sayilmaz", _signs()._met[lesson] == 0 and player.health.hp < player.health.max_hp, _signs()._met)
			elif i == 1:
				await _tap(&"parry")
				await _frames(20)
				_check("    ilk karsilayista ogrenilir; baltanin sayisi degismez", _signs()._met[lesson] == 1 and _signs()._met[KeySigns.Lesson.AXE] == axes and player.health.is_full(), _signs()._met)
			else:
				_check("    sonra cikmaz", not dim and lit_at == INF and enemy.hit_in() <= 0.06, [dim, lit_at])
			await _until(func() -> bool: return Engine.time_scale == 1.0 and player.state == Player.State.MOVE, 120)


## Düz odada oyuncu ve gap birim sağında, ona bakan tek Körmös
## is_tuned: denemedeki gibi görüşü ve farkındalığı var
func _duel(gap: float, hp: int = 99, is_tuned: bool = false) -> Kormos:
	_let_go()
	await _flat_room()
	for enemy: Enemy in _living():
		enemy.free()
	player.health.fill()
	player._iframe_timer = 0.0
	player.place_at(Vector2(400.0, FLOOR))
	player.facing = 1.0
	var kormos := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	kormos.max_hp = hp
	if is_tuned:
		kormos.stats = world.fight._tempo.tuned(kormos.stats)
	kormos.position = Vector2(400.0 + gap, FLOOR)
	world.fight._admit(kormos)
	await _frames(3)
	return kormos


# ---------------- Fren ve toz ----------------

## Sağa koş, dön, bırak. Her karede: hız, klip, kare, bakılan yön
func _run_about() -> Array[Array]:
	_let_go()
	await _flat_room()
	for enemy: Enemy in _living():
		enemy.free()
	player.place_at(Vector2(300.0, FLOOR))
	await _frames(20)
	var seen: Array[Array] = []
	for i in 150:
		if i == 0:
			Input.action_press(&"move_right")
		elif i == 60:
			Input.action_release(&"move_right")
			Input.action_press(&"move_left")
		elif i == 120:
			Input.action_release(&"move_left")
		await _frames(1)
		seen.append([player.velocity.x, player.visual.clip.clip_name, player.visual.frame, signf(player.visual._body.scale.x), player.global_position])
	_let_go()
	return seen


func _check_run() -> void:
	for part: Node in [player.get_node(^"Animator"), _dust(), _signs()]:      # yalnız görüntüyü çizenler durur
		part.process_mode = Node.PROCESS_MODE_DISABLED
	var before := await _run_about()
	for part: Node in [player.get_node(^"Animator"), _dust(), _signs()]:
		part.process_mode = Node.PROCESS_MODE_INHERIT
	var puffs: Array[int] = [0]
	var crumbs := _dust().crumbs
	var late: Array[int] = [0, 0]
	var watcher := func() -> void:
		var braking := _dust()._brakes
		if braking and late[0] == 0:
			puffs[0] += int(crumbs._grains.filter(func(grain: Crumbs.Grain) -> bool: return grain.age < 0.04).size() >= 60)
		late[0] = int(braking)
	get_tree().process_frame.connect(watcher)
	var after := await _run_about()
	get_tree().process_frame.disconnect(watcher)
	var speeds := func(run: Array[Array]) -> Array: return run.map(func(one: Array) -> float: return snappedf(one[0], 0.01))
	_check("fren: hiz, goruntusuz oyuncununkiyle her karede ayni, kontrol gecikmez", speeds.call(before) == speeds.call(after) and before[59][0] > 129.0)
	_check("  frene basar basmaz gittigi yone toz kalkar", puffs[0] == 2, puffs)
	var skid := after.slice(58, 75).filter(func(one: Array) -> bool: return one[1] == &"jump_land")
	var eased := func(from: int, to: int) -> Array: return after.slice(from, to).filter(func(one: Array) -> bool: return one[1] == &"run_start" and one[2] == 1 and one[3] > 0.0)
	_check("  donerken eski yone bakarak kayar", skid.size() >= 2 and skid.all(func(one: Array) -> bool: return one[3] > 0.0 and one[2] == 3), skid.size())
	_check("    once 2 karelik ara durus: donuste eski yone bakarak", eased.call(58, 66).size() == 2, eased.call(58, 66).size())
	var stop := after.slice(120).map(func(one: Array) -> StringName: return one[1])
	_check("  durunca comelip dogrulur, 0,2 sn'de bekleyise doner", stop.count(&"run_start") == 2 and stop.count(&"jump_land") >= 5 and stop.count(&"jump_land") <= 8 and stop[-1] == &"idle", stop.count(&"jump_land"))
	crumbs = _dust().crumbs
	Input.action_press(&"move_right")
	await _until(func() -> bool: return player.visual.clip.clip_name == player.visual.run_clip(), 30)
	var steps := 0
	var was := false
	for i in 78:                                    # klibin iki turu: 164,7 birim, 130 hızda 1,27 sn
		await _frames(1)
		var fresh := crumbs._grains.filter(func(grain: Crumbs.Grain) -> bool: return grain.age < 0.017).size()
		steps += int(fresh >= 5 and not was)
		was = fresh >= 5
	_let_go()
	_check("  her adimda ince toz: iki turda 4 (kosu ortadan baslar, 3-5)", steps >= 3 and steps <= 5, steps)
	var grains := crumbs._grains
	_check("    ince (en cok 0,5 birim), yerin renginde", grains.all(func(grain: Crumbs.Grain) -> bool: return grain.size <= 0.5 and grain.color in world.smash.watch.soil), grains.size())
	_check("    eski gri toz kalkmaz", (player.get_node(^"Effects") as PlayerEffects).dust._grains.is_empty())


# ---------------- Ayak yere bassın ----------------

const PIXEL := 4.0                                  ## 1 birim, 1080p'de

## Herkes işini bitirince: ekrana gelen hâl
class Seen:
	extends Node
	signal drawn_now
	func _process(_delta: float) -> void:
		drawn_now.emit()


## Kalkıştan tam hıza düz koşu; push: hızın çarpanı (Yel Adımı 1,25). Dönen: her basışın dünyada gezindiği yol (ekran pikseli), ilki kalkış.
## Ayağın yerini görüntüden okur: tablo ve gölgelendiriciye giden kayma; PlayerVisual'ın kendi hesabına inanmaz
func _planted(push: float) -> Array[float]:
	var plant := player.visual.plant
	_let_go()
	await _flat_room()
	for enemy: Enemy in _living():
		enemy.free()
	player.place_at(Vector2(60.0, FLOOR))
	var base := player.movement.max_speed
	player.movement.max_speed = base * push
	await _frames(20)
	var eye := Seen.new()
	eye.process_priority = 1000
	add_child(eye)
	Input.action_press(&"move_right")
	var steps: Array[Array] = []
	var last := [&"", -1]
	for i in 150:
		await eye.drawn_now
		var visual := player.visual
		var now := [visual.clip.clip_name, visual.frame]
		if not plant.covers(now[0]) or not plant.is_down(now[0], now[1]):
			last = [&"", -1]
			continue
		if last[1] < 0 or not plant.is_same_step(last[0], last[1], now[0], now[1]):
			steps.append([])
		var shift: Variant = visual._material.get_shader_parameter(&"foot_shift")
		steps[-1].append(player.global_position.x + plant.x_of(now[0], now[1]) + (0.0 if shift == null else float(shift)) * visual.pixel_scale)
		last = now
	eye.queue_free()
	player.movement.max_speed = base
	_let_go()
	var spans: Array[float] = []
	for step: Array in steps.slice(0, -1):
		spans.append(snappedf((float(step.max()) - float(step.min())) * PIXEL, 0.1))
	return spans


## Taban düz basarken (basışın ilk 5 karesi) çizmenin yere değen piksellerinin ortası ile tablonun arası (kaynak pikseli)
func _sole_offsets(plant: FootPlant, steps: Array) -> Array[float]:
	var sheet := player.visual._skins[&"boots"].sheet_for(plant.clip)
	var image := sheet.texture.get_image()
	var found: Array[float] = []
	for first: int in steps:
		for frame in range(first, first + 5):
			var region := Rect2i(sheet.region(frame))
			var total := 0.0
			var count := 0
			for y in range(-10 - sheet.cell.position.y, region.size.y):
				for x in region.size.x:
					if image.get_pixel(region.position.x + x, region.position.y + y).a > 0.5:
						total += x + sheet.cell.position.x
						count += 1
			found.append(snappedf(absf(total / maxi(count, 1) - plant.foot_x[frame] / player.visual.pixel_scale), 0.1))
	return found


func _check_plant() -> void:
	var visual := player.visual
	var plant := visual.plant
	var clip := visual._clips[plant.clip]
	_check("yeni kosu: tablo klibin kareleriyle ayni sayida", plant.clip == &"run_v3" and plant.contact.size() == clip.frame_count() and plant.foot_x.size() == clip.frame_count() and plant.frame_way.size() == clip.frame_count(), plant.contact.size())
	_check("  yol hizla uyusur", range(clip.frame_count()).all(func(i: int) -> bool: return absf(plant.frame_way[i] - clip.frame_ms[i] * clip.reference_speed / 1000.0) < 0.001))
	var steps := range(clip.frame_count()).filter(plant.starts_step)
	_check("  adim tozu ayagin yere degdigi karelerde", steps == [6, 25], steps)
	var off := _sole_offsets(plant, steps)
	_check("  tablodaki ayak resimdeki tabanin ortasinda (yarim birim)", off.size() == 10 and off.max() <= 4.0, off)
	for push: float in [1.0, 1.25]:
		var on := await _planted(push)
		_check("  hiz x%.2f: basan ayak en cok 1 piksel oynar, kalkis dahil" % push, on.size() >= 6 and on.max() <= 1.0, on)
	await _frames(20)
	_check("  durunca bacak duzelir", is_zero_approx(visual.lean()) and visual.clip.clip_name == &"idle", visual.lean())
	Input.action_press(&"move_right")
	await _until(func() -> bool: return visual.clip.clip_name == plant.clip, 30)
	_check("  kalkistan basan ayakla girer", visual.frame == plant.lead_frame, visual.frame)
	await _frames(10)
	var most := 0.0
	player.place_at(Vector2(60.0, FLOOR))
	for i in 40:
		await _frames(1)
		most = maxf(most, absf(visual._shift))
	_let_go()
	_check("  baska yere konunca bacak ucup gitmez", most <= plant.most + 1.0, most)
	await _check_run_entries()
	var fresh := await _run_about()
	visual.plant = null                             # ayak tablosuz eski koşu
	var old := await _run_about()
	visual.plant = plant
	var again := await _run_about()
	var body := func(run: Array[Array]) -> Array: return run.map(func(one: Array) -> Array: return [one[0], one[4]])
	_check("  hiz ve yer eski kosuyla kare kare ayni", body.call(fresh) == body.call(old))
	_check("  tablo yalniz cizimi degistirir, geri konunca ayni", fresh == again and fresh != old)


## Yeni koşuya inişten ve dash'ten, iki ayak havadayken değil notun verdiği kareden girilir
func _check_run_entries() -> void:
	var visual := player.visual
	for way: StringName in [&"jump", &"dash"]:
		await _flat_room()
		for enemy: Enemy in _living():
			enemy.free()
		player.place_at(Vector2(300.0, FLOOR))
		await _frames(20)
		Input.action_press(&"move_right")
		await _until(func() -> bool: return visual.clip.clip_name == visual.run_clip(), 30)
		await _frames(20)
		Input.action_press(way)
		await _until(func() -> bool: return visual.clip.clip_name != visual.run_clip(), 10)
		Input.action_release(way)
		await _until(func() -> bool: return visual.clip.clip_name == visual.run_clip(), 120)
		var wanted := 6 if way == &"dash" else 9
		_check("  %s sonrasi kosuya %d. kareden girer" % ["dash" if way == &"dash" else "inis", wanted], visual.frame - wanted in [0, 1], visual.frame)
		_let_go()
	# Vuruştan: araya bekleyiş ve kalkış girmeden, vuruşa en yakın kareden
	for strikes: int in [1, 2, 3]:
		await _flat_room()
		for enemy: Enemy in _living():
			enemy.free()
		player.place_at(Vector2(200.0, FLOOR))
		await _frames(20)
		Input.action_press(&"move_right")
		await _frames(30)
		var after: Array[StringName] = []
		var entered := -1
		for i in 100:
			if i % 20 == 0 and i < strikes * 20:
				Input.action_press(&"attack")
			elif i % 20 == 4:
				Input.action_release(&"attack")
			var was := visual.clip.clip_name
			await _frames(1)
			after.append(visual.clip.clip_name)
			if was == StringName("attack_%d_rec" % strikes) and visual.clip.clip_name == visual.run_clip():
				entered = visual.frame
		_let_go()
		var wanted: int = [32, 25, 12][strikes - 1]
		_check("  %d. vurustan kosuya %d. kareden, araya bekleyis girmeden" % [strikes, wanted], entered == wanted and not after.has(&"idle") and not after.has(&"run_start"), [entered, after.count(&"idle"), after.count(&"run_start")])
	await _check_run_jump()


## Koşudan zıplarken açık kollar tek karede toplanmasın: çıkış klibi ortasından. Dururken zıplayış baştan
func _check_run_jump() -> void:
	var frames: Array[int] = []
	for runs: bool in [true, false]:
		player.place_at(Vector2(200.0, FLOOR))
		await _frames(20)
		if runs:
			Input.action_press(&"move_right")
			await _frames(30)
		Input.action_press(&"jump")
		await _until(func() -> bool: return player.visual.clip.clip_name == &"jump_rise", 10)
		frames.append(player.visual.frame)
		_let_go()
		await _until(func() -> bool: return player.is_on_floor() and player.visual.clip.clip_name == &"idle", 90)
	_check("  kosudan ziplayis 3. kareden, durustan ziplayis bastan", frames == [3, 0], frames)
	await _check_run_exits()


## Koşudan düşerken ve ağır vuruşun hazırlığına girerken tek kare kolu kapalı koşu; yalnız görüntü, zaman ve yer değişmez
func _check_run_exits() -> void:
	var visual := player.visual
	var brake := (player.get_node(^"Animator") as PlayerAnimator).brake
	var count := visual._clips[visual.run_clip()].frame_count()
	var tables := brake.fall_close.size() == count and brake.heavy_close.size() == count
	_check("  kosudan cikis: ara kare tablosu kosunun her karesine", tables and Array(brake.fall_close + brake.heavy_close).all(func(frame: int) -> bool: return frame >= -1 and frame < count), [brake.fall_close.size(), brake.heavy_close.size(), count])
	if not tables:
		return
	var steps: Array[int] = []
	var note := func(foot: int) -> void: steps.append(foot)
	_dust().stepped.connect(note)
	var wrong: Array[Array] = []
	var bridged := 0
	for phase in range(0, count, 3):
		await _run_until(phase)
		var from := visual.frame
		steps.clear()
		player.global_position.y -= 60.0
		var seen: Array[Array] = []
		for i in 4:
			await _shown_frame()
			seen.append([visual.clip.clip_name, visual.frame])
		var close := brake.fall_close[from]
		bridged += int(close >= 0)
		var wanted: Array[Array] = [[&"jump_fall", 0]]
		if close >= 0:
			wanted.push_front([visual.run_clip(), close])
		if seen.slice(0, wanted.size()) != wanted or not steps.is_empty():
			wrong.append([from, seen, steps.size()])
	_check("    duserken en cok bir kare, adim tozu ve sesi cikarmaz", wrong.is_empty() and bridged >= 5, [bridged, wrong])
	var ways: Array[Array] = []
	for time: float in [brake.close_time, 0.0]:
		var kept := brake.close_time
		brake.close_time = time
		await _run_until(10)
		ways.append(await _heavy_on_the_run(steps))
		brake.close_time = kept
	_check("    agir vurusun hazirligina tek kare araya girer", ways[0][0] == [brake.heavy_close[ways[0][1]]] and ways[1][0].is_empty(), [ways[0][0], ways[1][0]])
	_check("      vurus ayni anda, ayni yerde baslar; fazladan adim yok", ways[0].slice(2) == ways[1].slice(2) and ways[0][2] < 120, [ways[0].slice(2), ways[1].slice(2)])
	await _run_until(12)
	Input.action_press(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH, 6)
	await _shown_frame()
	_check("    dash'e dogrudan girilir", visual.clip.clip_name == &"dash", visual.clip.clip_name)
	_dust().stepped.disconnect(note)
	_let_go()
	await _frames(40)


## Düz yerde sağa koşar, koşu bu kareye gelince döner
func _run_until(phase: int) -> void:
	_let_go()
	player.place_at(Vector2(80.0, FLOOR))
	await _frames(45)
	Input.action_press(&"move_right")
	await _frames(25)
	for i in 100:
		await _shown_frame()
		if player.visual.clip.clip_name == player.visual.run_clip() and player.visual.frame in [phase, phase + 1]:
			return


## Yürürken basılı tutar: [araya giren koşu kareleri, koşunun önceki karesi, vuruşa kadar kare, gittiği yol, adım]
func _heavy_on_the_run(steps: Array[int]) -> Array:
	var visual := player.visual
	Input.action_press(&"attack")
	var from := player.global_position.x
	var shown: Array[Array] = []
	var ticks := 0
	steps.clear()
	while not (player.combat.is_attacking() and player.combat.move == PlayerCombat.Move.HEAVY) and ticks < 120:
		await _shown_frame()
		ticks += 1
		shown.append([visual.clip.clip_name, visual.frame])
	var at := shown.find_custom(func(one: Array) -> bool: return one[0] == &"heavy_windup")
	var between: Array[int] = []
	if at < 1:
		return [between, 0, ticks, snappedf(player.global_position.x - from, 0.01), steps.size()]
	var before := at - 1
	while before > 0 and absi(shown[before][1] - shown[before - 1][1]) > 3 and shown[before - 1][0] == visual.run_clip():
		between.push_front(shown[before][1])
		before -= 1
	return [between, shown[before][1], ticks, snappedf(player.global_position.x - from, 0.01), steps.size()]


## Ekrana çıkan kare: görüntü de işledikten sonra
func _shown_frame() -> void:
	await get_tree().process_frame
	await get_tree().physics_frame


func _check_edge_dust() -> void:
	await _quiet_room(STONE_ROOM)
	var effects := player.get_node(^"Effects") as PlayerEffects
	effects.dust.clear()
	_dust().crumbs.clear()
	_dust().crumbs.clear()
	player.climb.grabbed.emit(Vector2(192.0, 208.0))
	var grab := _dust().crumbs.count()
	player.climb.arrived.emit(Vector2(180.0, 208.0))
	_check("kenar tozu yerin renginde", grab > 0 and _dust().crumbs.count() > grab and effects.dust._grains.is_empty() and _dust().crumbs._grains.all(func(grain: Crumbs.Grain) -> bool: return grain.color in world.smash.watch.soil), [grab, _dust().crumbs.count()])


# ---------------- Karşılık baltası ----------------

func _hit(kormos: Kormos, knockback: float) -> void:
	kormos.take_hit(HitData.create(1, 1.0, knockback, player.global_position.x))


## Düz odada, duran, kendiliğinden hamle yapmayacak Körmös
func _calm_duel(gap: float, hp: int = 99) -> Kormos:
	var kormos := await _duel(gap, hp, true)
	player.combat.drop_order()
	kormos._enter(Kormos.State.IDLE)
	kormos.visual.stand()
	kormos._cooldown = 9.0
	await _frames(3)
	return kormos


## Sert düşman veride kapatılınca eski yumuşak hâli: karşılık yok, sert vuruş kalkan baltayı işaretsiz düşürür
func _check_soft() -> void:
	_turn(false)
	var kormos := await _calm_duel(60.0)
	var drops: Array[int] = [0]
	kormos.axe_dropped.connect(func() -> void: drops[0] += 1)
	_hit(kormos, 10.0)
	_check("sert dusman kapali: vurulan karsilik vermez", kormos.state != Kormos.State.RAISE and not kormos.is_answering and kormos._debt <= 0.0, Kormos.State.keys()[kormos.state])
	kormos._enter(Kormos.State.RAISE)
	_check("  balta 0.60 sn sonra iner", absf(kormos.hit_in() - 0.6) < 0.001, kormos.hit_in())
	await _frames(4)
	_check("  balta kaldirilir", kormos.visual.eyes_lit())
	_hit(kormos, 10.0)
	_check("  hafif vurus durdurmaz, govde resmi kaymaz", kormos.state == Kormos.State.RAISE and kormos.visual.figure.position.x == 0.0)
	_hit(kormos, kormos._data.stagger_knockback)
	_check("  sert vurus dusurur, isaretsiz", kormos.state == Kormos.State.STAGGER and drops[0] == 0 and not world.tweaks.axe_drop._sparks.is_playing(), drops[0])
	kormos._enter(Kormos.State.STUCK)
	_check("  balta yerde bugunku kadar kalir", is_equal_approx(kormos.open_left(), kormos._data.axe_stuck_time + kormos._data.axe_pull_time), kormos.open_left())
	_turn(true)


## Balta, isabet karesi göründüğü anda vurur; kareler atlanmaz
func _check_answer_picture() -> void:
	var kormos := await _calm_duel(40.0)
	var body := kormos.visual.attack_figure.get_node(^"Body") as Sprite2D
	_hit(kormos, 10.0)
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE, 3)   # borç, vuruştan sonraki karede ödenir
	var shown: Array[int] = []
	var held: Dictionary[int, int] = {}          # kare: kaç fizik karesi göründü
	var ticks := 0
	var glows: Array[int] = []                   # parladığı kareler
	var astray := 0
	var look := world.tweaks.rules.tough.glint
	while kormos.state < Kormos.State.STRIKE and ticks < 60:
		if not body.frame in shown:
			shown.append(body.frame)
		held[body.frame] = held.get(body.frame, 0) + 1
		var glint := kormos.visual._glint
		if glint and glint.visible:
			glows.append(ticks)
			var cell := body.texture.get_size() / Vector2(body.hframes, body.vframes)
			var corner := cell * Vector2(body.frame_coords)
			astray += int(not Rect2(corner, cell).encloses(glint.region_rect) or glint.global_position != body.global_position or not (glint.offset - body.offset).is_equal_approx(glint.region_rect.position - corner))
		await _frames(1)
		ticks += 1
	_check("  kareleri de hizlanir: alti hazirlik karesi sirayla, balta %d karede vurus resmiyle iner" % roundi(world.tweaks.rules.tough.answer_time * 60.0),
		shown.slice(0, 6) == [0, 1, 2, 3, 4, 5] and body.frame == kormos.visual.strike_frame and range(5).all(func(i: int) -> bool: return held.get(i, 0) in [4, 5]) and absi(ticks - roundi(world.tweaks.rules.tough.answer_time * 60.0)) <= 1, [ticks, held, body.frame])
	_check("  balta kalkarken agzi parlar: ilk karede baslar, %.1f sn'de soner, resmin ustunde" % look.time, not glows.is_empty() and glows[0] <= 1 and absi(glows.size() - roundi(look.time * 60.0)) <= 2 and astray == 0, [glows.size(), astray])
	var plain := await _calm_duel(40.0)
	plain._enter(Kormos.State.RAISE)
	await _frames(6)
	_check("    olagan hamlede parlamaz", plain.visual._glint == null and plain.state == Kormos.State.RAISE)
	var cut := await _calm_duel(28.0)
	_hit(cut, 10.0)
	await _until(func() -> bool: return cut.state == Kormos.State.RAISE, 3)
	await _frames(4)
	var lit := cut.visual._glint.visible
	cut.parried(player, player.parry.settings)
	await _frames(3)
	_check("    hamle kesilince soner", lit and not cut.visual._glint.visible)


## Gerçek tuşlarla, komboyu sürdürürken: savunmayan üçüncüden önce vurulur; ortasında dash ya da parry kurtarır
func _check_answer_escape() -> void:
	for action: StringName in [&"", &"dash", &"parry"]:
		var kormos := await _calm_duel(28.0)
		var blows: Array[int] = [0]
		var count := func(_step: AttackStep) -> void: blows[0] += 1
		player.combat.hit_landed.connect(count)
		var since := -1
		var lost := false
		var landed := false
		for i in 90:
			since += int(since >= 0 or blows[0] > 0)
			for key: StringName in [&"attack", &"dash", &"parry"]:
				Input.action_release(key)
			if action != &"" and since == 26:
				Input.action_press(action)
			elif i % 4 == 0 and (action == &"" or since < 26):
				Input.action_press(&"attack")
			await _frames(1)
			lost = lost or player.health.hp < player.health.max_hp
			landed = landed or kormos.state == Kormos.State.STUCK
			if lost or landed or since >= 0 and kormos.state == Kormos.State.STAGGER:
				break
		player.combat.hit_landed.disconnect(count)
		_let_go()
		match action:
			&"":
				_check("  hic savunmayan, ucuncu vurusundan once vurulur", lost and blows[0] == 2, [lost, blows[0]])
			&"dash":
				_check("  ikinci vurustan sonra dash kurtarir, balta saplanir", not lost and landed, [lost, Kormos.State.keys()[kormos.state]])
			&"parry":
				_check("  ikinci vurustan sonra parry karsilar", not lost and kormos._parry != null, [lost, Kormos.State.keys()[kormos.state]])
		await _until(func() -> bool: return Engine.time_scale == 1.0 and player.state == Player.State.MOVE, 90)


# ---------------- Arkadaşı atılır ----------------

## Düz odada, oyuncunun gaps kadar yanında, sırayı soran Körmösler
func _pack(gaps: Array[float]) -> Array[Kormos]:
	var first := await _calm_duel(gaps[0])
	var all: Array[Kormos] = [first]
	for gap: float in gaps.slice(1):
		var kormos := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
		kormos.max_hp = 99
		kormos.stats = world.fight._tempo.tuned(kormos.stats)
		kormos.position = Vector2(400.0 + gap, FLOOR)
		world.fight._admit(kormos)
		all.append(kormos)
	for kormos: Kormos in all:
		kormos.attack_gate = world.fight._may_attack
	await _frames(3)
	for kormos: Kormos in all:
		kormos._cooldown = 9.0
	return all


func _struck(victim: Enemy, burn: bool = false) -> void:
	var hit := HitData.create(1, 1.0, 10.0, player.global_position.x)
	hit.keeps_attack = burn
	victim.hurtbox.receive_hit(hit)


func _check_friend() -> void:
	var friends := world.tweaks.friends
	var rules := world.tweaks.rules
	for on: bool in [false, true]:
		_turn(on)
		var pack := await _pack([28.0, -90.0, -150.0])
		_struck(pack[0], true)
		_check("arkadasi %s: yanik kimseyi cagirmaz" % ("acik" if on else "kapali"), friends.runner == null)
		_struck(pack[0])
		if not on:
			await _frames(10)
			_check("  vurulunca kimse atilmaz", friends.runner == null and absf(absf(pack[1].velocity.x) - pack[1]._data.walk_speed) < 0.1 and world.fight.queue.first == null, pack[1].velocity.x)
			continue
		_check("  en yakindaki bos Kormos atilir, sira onun", friends.runner == pack[1] and world.fight.queue.first == pack[1])
		var stood := pack[1].global_position.x
		var visual := pack[1].visual
		await _frames(2)
		_check("    once irkilir: yerinde durur, geriye yaylanir", absf(pack[1].velocity.x) < 1.0 and visual.figure.skew > 0.02 and not friends.is_running(), [pack[1].velocity.x, visual.figure.skew])
		var stamps: Array[int] = [0]
		var count := func(_variant: int, _pitch: float, _db: float) -> void: stamps[0] += 1
		world.tweaks.rush_sign.stamp.played.connect(count)
		var crumbs := _dust().crumbs
		crumbs.clear()
		await _until(friends.is_running, 10)
		var slid := absf(pack[1].global_position.x - stood)
		_check("    kosana dek ayagi kaymaz", slid < 3.0, slid)
		var kicked := crumbs.count()
		await _frames(6)
		_check("    sonra ayagini vurur (ses bir kez), ayaginin altindan yerin renginde toz kalkar", stamps[0] == 1 and kicked > 20 and crumbs._grains.all(func(grain: Crumbs.Grain) -> bool: return grain.color in world.smash.watch.soil), [stamps[0], kicked])
		_check("    kosarken govdesi one egilir, otekiler dik", absf(visual.figure.skew + rules.rush_lean) < 0.001 and pack[2].visual.figure.skew == 0.0, visual.figure.skew)
		var before := crumbs._grains.filter(func(grain: Crumbs.Grain) -> bool: return grain.age < 0.1).size()
		_check("    ardinda toz birakir", before > 0, before)
		world.tweaks.rush_sign.stamp.played.disconnect(count)
		_check("    %.1f kat hizli yurur, oteki olagan hizinda" % rules.rush_speed, absf(pack[1].velocity.x - pack[1]._data.walk_speed * rules.rush_speed) < 0.1 and pack[2].velocity.x <= pack[2]._data.walk_speed + 0.1, [pack[1].velocity.x, pack[2].velocity.x])
		rules.tough.attackers = 2
		await _frames(1)
		pack[0]._enter(Kormos.State.RAISE)
		_check("    iki kisilik sirada, birinin hamlesi surerken ucuncuye sira yok", not world.fight.queue.may_attack(pack[2], 2.0) and world.fight.queue.may_attack(pack[1], 2.0))
		rules.tough.attackers = 3
		pack[0]._enter(Kormos.State.IDLE)
		var began := await _until(func() -> bool: return pack[1].state == Kormos.State.RAISE, 90)
		await _frames(2)
		_check("  varinca baltasini kaldirir, sira ve hiz geri doner", began and friends.runner == null and pack[1]._rush == 1.0 and world.fight.queue.first == null, Kormos.State.keys()[pack[1].state])
		await _frames(6)
		_check("    kosu bitince govdesi dikelir", is_zero_approx(visual.figure.skew), visual.figure.skew)
		_struck(pack[0])
		_check("  hemen ardindan baskasi cagrilmaz", friends.runner == null)
		await _frames(roundi(rules.rush_rest * 60.0) + 2)
		pack[0]._enter(Kormos.State.IDLE)
		pack[2]._enter(Kormos.State.IDLE)
		_struck(pack[0])
		_check("  bir saniye sonra yeniden", friends.runner != null)
	var apart := await _pack([28.0, -90.0])
	var view := player.get_viewport_rect().size.x
	apart[1].global_position.x = player.get_canvas_transform().affine_inverse().origin.x - 12.0
	_struck(apart[0])
	_check("  ekranda gorunmeyen atilmaz (ekran %.0f birim)" % view, friends.runner == null and not RoomFight.is_on_screen(apart[1]))
	var alone := await _pack([28.0])
	_struck(alone[0])
	await _frames(2)
	_check("  teke tekte hicbir sey degismez", friends.runner == null and alone[0]._rush == 1.0 and world.fight.queue.first == null)
	var pair := await _pack([60.0])
	var archer := (load("res://scenes/okcu_yeni.tscn") as PackedScene).instantiate() as KormosArcher
	archer.position = Vector2(430.0, FLOOR)
	world.fight._admit(archer)
	await _frames(3)
	_struck(archer)
	_check("  Okcu vurulunca da", friends.runner == pair[0])
	await _check_crowd()


## 20 sn, üç Körmös durmadan vurulur: aynı anda saldıran ve isabetlerin arası sıranın sınırını aşmaz
func _check_crowd() -> void:
	_turn(true)
	var pack := await _pack([28.0, -60.0, 110.0])
	var most := 0
	var strikes: Array[int] = []
	var striking: Dictionary[Kormos, bool] = {}
	for i in 1200:
		if i % 25 == 0:
			_struck(pack[i / 25 % 3])
		for kormos: Kormos in pack:
			kormos.hp = 99
			var strikes_now := kormos.state == Kormos.State.STRIKE
			if strikes_now and not striking.get(kormos, false):
				strikes.append(i)
			striking[kormos] = strikes_now
		player.health.fill()
		player._iframe_timer = 1.0
		most = maxi(most, world.fight.attackers().size())
		await _frames(1)
	var gaps := range(1, strikes.size()).map(func(i: int) -> int: return strikes[i] - strikes[i - 1])
	_check("  kalabalikta 20 sn: en cok %d saldirgan, isabet arasi en az %.1f sn" % [world.fight.queue.max_attackers, world.fight.queue.hit_gap], most >= 2 and most <= world.fight.queue.max_attackers and strikes.size() > 8 and gaps.min() >= roundi(world.fight.queue.hit_gap * 60.0) - 1, [most, strikes.size(), gaps.min()])


# ---------------- Sert düşman ----------------

const COMBO_PUSH := 80.0
const THIRD_PUSH := 220.0

func _check_tough() -> void:
	var tough := world.tweaks.rules.tough
	var tempo := world.fight.tempo()
	_turn(true)
	await _frames(2)
	_check("sert dusman: ayni anda %d saldirgan" % tough.attackers, world.fight.queue.max_attackers == maxi(tough.attackers, tempo.max_attackers) and world.fight.queue.hit_gap == tempo.hit_gap, world.fight.queue.max_attackers)
	player.health.set_hp(tough.last_life)
	await _frames(2)
	_check("  son canda sira yavaslar: tek saldirgan, %.1f sn ara" % tough.last_gap, world.fight.queue.max_attackers == tough.last_attackers and world.fight.queue.hit_gap == tough.last_gap)
	player.health.fill()
	await _frames(2)
	_check("    can dolunca eski hali", world.fight.queue.max_attackers == maxi(tough.attackers, tempo.max_attackers) and world.fight.queue.hit_gap == tempo.hit_gap)
	await _check_lifted_axe()
	await _check_debt()
	await _check_tough_race()
	await _check_heavy_race()
	await _check_answer_picture()
	await _check_answer_escape()
	await _check_tough_sign()
	_turn(false)
	await _frames(2)
	_check("  veride kapaninca sira eski halinde", world.fight.queue.max_attackers == tempo.max_attackers and world.fight.queue.hit_gap == tempo.hit_gap and _living().all(func(enemy: Enemy) -> bool: return not enemy is Kormos or (enemy as Kormos).tough == null))
	for enemy: Enemy in _living():
		world.tweaks.friends._call_for(HitData.create(1, 1.0, 30.0, 0.0), enemy)
	_check("  vurulanin arkadasi da atilmaz", world.tweaks.friends.runner == null and world.fight.queue.first == null and not _living().is_empty())
	_turn(true)
	await _frames(2)


## Kalkmış balta: kombo durdurmaz, ağır vuruş durdurur
func _check_lifted_axe() -> void:
	var tough := world.tweaks.rules.tough
	for state: Kormos.State in [Kormos.State.RAISE, Kormos.State.HOLD, Kormos.State.STRIKE]:
		var kormos := await _calm_duel(28.0)
		var drops: Array[int] = [0]
		kormos.axe_dropped.connect(func() -> void: drops[0] += 1)
		kormos._enter(state)
		var hp := kormos.hp
		var left := kormos._timer
		_hit(kormos, THIRD_PUSH)
		_check("  %s sirasinda ucuncu vurus: can gider, hamle ve suresi surer" % Kormos.State.keys()[state], kormos.state == state and kormos._timer == left and kormos.hp < hp and drops[0] == 0, Kormos.State.keys()[kormos.state])
		if state != Kormos.State.RAISE:
			continue
		var figure := kormos.visual.figure
		var eyes := kormos.visual.attack_figure.get_node(^"EyeGlow") as Sprite2D
		_check("    parlar, govde resmi %.0f birim kayar, goz daha parlak; kutu yerinde" % tough.shake, kormos.visual._material.get_shader_parameter(&"overlay_amount") == 1.0 and absf(figure.global_position.x - kormos.visual.global_position.x - tough.shake) < 0.01 and eyes.material != kormos.visual._material and kormos.visual.position.x == 0.0, figure.global_position.x - kormos.visual.global_position.x)
		_check("    itisi en cok %.0f" % tough.push, absf(kormos.velocity.x) <= tough.push * kormos._data.knockback_mult + 0.01, kormos.velocity.x)
		await _frames(roundi(tough.shake_time * 60.0) + 3)
		_check("    resim yerine doner", is_zero_approx(figure.position.x) and eyes.material == kormos.visual._material)
		await _until(func() -> bool: return kormos.state >= Kormos.State.STUCK or player.health.hp < player.health.max_hp, 60)
		_check("    ucuncu vurustan sonra balta oyuncuya yetisir", player.health.hp < player.health.max_hp)
		await _until(func() -> bool: return player.state == Player.State.MOVE, 90)
	var held := await _calm_duel(60.0)
	var fell: Array[int] = [0]
	held.axe_dropped.connect(func() -> void: fell[0] += 1)
	held._enter(Kormos.State.RAISE)
	var heavy := HitData.create(1, 1.0, 240.0, player.global_position.x)
	heavy.crushing = true
	held.take_hit(heavy)
	_check("  agir vurus ve cakis durdurur, kivilcimla", held.state == Kormos.State.STAGGER and fell[0] == 1)
	for share: float in [0.2, 0.8]:
		var half := await _calm_duel(60.0)
		tough.drop_share = 0.5
		half._enter(Kormos.State.RAISE)
		await _until(func() -> bool: return 1.0 - half.hit_in() / 0.6 >= share, 60)
		_hit(half, THIRD_PUSH)
		_check("  yedek kural (pay 0,5): hazirligin %%%d'inde ucuncu vurus %s" % [roundi(share * 100.0), "dusurur" if share < 0.5 else "durdurmaz"], (half.state == Kormos.State.STAGGER) == (share < 0.5), Kormos.State.keys()[half.state])
		tough.drop_share = 0.0
	var open := await _calm_duel(60.0)
	open._enter(Kormos.State.STUCK)
	_check("  balta yerde %.2f sn: saplilik ve sokus" % (tough.stuck_time + tough.pull_time), is_equal_approx(open.open_left(), tough.stuck_time + tough.pull_time), open.open_left())
	var body := open.visual.attack_figure.get_node(^"Body") as Sprite2D
	await _frames(1)                             # resim, durumun ardından gelen karede
	var ticks := 1
	var frames: Array[int] = []
	while open.state in [Kormos.State.STUCK, Kormos.State.PULL] and ticks < 90:
		if frames.is_empty() or frames[-1] != body.frame:
			frames.append(body.frame)
		ticks += 1
		await _frames(1)
	_check("    kareler atlanmadan hizlanir", absi(ticks - roundi((tough.stuck_time + tough.pull_time) * 60.0)) <= 1 and frames.size() >= 5 and range(1, frames.size()).all(func(i: int) -> bool: return frames[i] - frames[i - 1] == 1), [ticks, frames])
	var landed := await _calm_duel(60.0)
	landed.land(0.25)
	_check("    gokten inenin toparlanmasi degismez", landed.open_left() == 0.25 and is_equal_approx(landed._swing_time(), landed._data.axe_raise_time + landed._data.axe_hold_time + landed._data.axe_active_time + landed._data.axe_stuck_time + landed._data.axe_pull_time - 0.25))


## Vurulan borçlanır; serbest kalınca öder
func _check_debt() -> void:
	var tough := world.tweaks.rules.tough
	for how: String in ["dururken", "ikinci kez", "sersemken", "saplıyken", "sokerken", "yeni inmisken", "sira doluyken"]:
		var kormos := await _calm_duel(28.0)
		player.set_physics_process(false)
		var gate := kormos.attack_gate
		match how:
			"ikinci kez":
				_hit(kormos, 0.0)
				await _until(func() -> bool: return kormos.state == Kormos.State.PULL, 90)
				await _until(func() -> bool: return kormos.state == Kormos.State.IDLE, 90)
				kormos._cooldown = 9.0
			"sersemken":
				kormos._enter(Kormos.State.STAGGER)
			"saplıyken":
				kormos._enter(Kormos.State.STUCK)
			"sokerken":
				kormos._enter(Kormos.State.PULL)
			"yeni inmisken":
				kormos.land(0.25)
			"sira doluyken":
				kormos.attack_gate = func(_enemy: Enemy, _lead: float) -> bool: return false
		await _frames(2)
		var busy := kormos.state
		_hit(kormos, 0.0)
		kormos._cooldown = 9.0
		var early := false
		var wait := 0
		if how == "sira doluyken":
			await _frames(10)
			early = kormos.state >= Kormos.State.RAISE
			kormos.attack_gate = gate
		while kormos.state != Kormos.State.RAISE and wait < 60:
			await _frames(1)
			wait += 1
		_check("  borc, %s vurulan: serbest kalinca kaldirir, %.2f sn'de iner" % [how, tough.answer_time], kormos.state == Kormos.State.RAISE and kormos.is_answering and not early and absf(kormos.hit_in() - tough.answer_time) < 0.02 and wait <= (2 if busy <= Kormos.State.WALK else 36), [Kormos.State.keys()[busy], wait])
		player.set_physics_process(true)
	for how: String in ["yanik", "gormeden arkadan", "uzaktan", "duvar ardinda", "havada, dash bos", "suresi gecince"]:
		var kormos := await _calm_duel(80.0 if how == "uzaktan" else 28.0)
		match how:
			"yanik":
				kormos.take_burn(1)
				_check("  yanik borc yazmaz, sarsmaz", kormos._debt <= 0.0 and kormos.visual.figure.position.x == 0.0)
			"gormeden arkadan":
				kormos.awareness.state = EnemyAwareness.State.PATROL
				kormos.facing = 1.0
				_hit(kormos, 0.0)
				var first := kormos._debt
				_hit(kormos, 0.0)
				_check("  gormeden arkadan vurulan ilk vurusta borclanmaz, ikincide borclanir", first <= 0.0 and kormos._debt > 0.0, [first, kormos._debt])
			"uzaktan":
				_hit(kormos, 0.0)
				await _frames(3)
				_check("  oyuncu %.0f birimden uzaktaysa once yurur" % tough.answer_range, kormos.state <= Kormos.State.WALK, Kormos.State.keys()[kormos.state])
			"duvar ardinda":
				kormos.awareness.set_physics_process(false)
				kormos.awareness.sees = false
				_hit(kormos, 0.0)
				kormos.awareness.sees = false
				await _frames(3)
				_check("  oyuncuyu gormuyorsa baltasini kaldirmaz, borcu surer", kormos.state <= Kormos.State.WALK and kormos._debt > 0.0, Kormos.State.keys()[kormos.state])
			"havada, dash bos":
				player.set_physics_process(false)
				player.global_position.y -= 20.0
				player.velocity = Vector2.ZERO
				player.move_and_slide()                  # yerde olmadığını gövde böyle öğrenir
				player.dash._cooldown_timer = 0.4
				_hit(kormos, 0.0)
				await _frames(4)
				_check("  oyuncu havada ve dash'i bosken kaldirmaz, borcu surer", kormos.state <= Kormos.State.WALK and kormos._debt > 0.0 and not player.is_on_floor(), Kormos.State.keys()[kormos.state])
				player.dash.refill()
				await _frames(2)
				_check("    dash'i dolunca kaldirir", kormos.state == Kormos.State.RAISE, Kormos.State.keys()[kormos.state])
				player.set_physics_process(true)
			"suresi gecince":
				kormos.attack_gate = func(_enemy: Enemy, _lead: float) -> bool: return false
				_hit(kormos, 0.0)
				await _frames(roundi(tough.debt_time * 60.0) + 1)
				_check("  borc %.1f sn sonra duser" % tough.debt_time, kormos._debt <= 0.0)


## Gerçek tuşla, durmadan kesen oyuncuya karşı 42 canlı Körmös: baltası ölümünden önce iner
func _check_tough_race() -> void:
	for how: String in ["karsida duran", "yeni inmis", "baltasi sapli"]:
		var kormos := await _calm_duel(28.0, 42)
		player._iframe_timer = 99.0                  # vurulup kombosu kesilmesin: en sert hâl
		var blows: Array[int] = [0]
		var count := func(_step: AttackStep) -> void: blows[0] += 1
		player.combat.hit_landed.connect(count)
		var since := 0
		var landed := -1
		for i in 160:
			if blows[0] == 0:
				if how == "yeni inmis" and player.state == Player.State.ATTACK and kormos.state == Kormos.State.IDLE:
					kormos.land(0.25)
				elif how == "baltasi sapli" and player.state == Player.State.ATTACK and kormos.state == Kormos.State.IDLE:
					kormos._enter(Kormos.State.STUCK)
			Input.action_release(&"attack")
			if i % 4 == 0:
				Input.action_press(&"attack")
			await _frames(1)
			since += int(blows[0] > 0 and Engine.time_scale > 0.0)
			if not is_instance_valid(kormos) or kormos.dead:
				break
			if kormos.state == Kormos.State.STRIKE:
				landed = since
				break
		player.combat.hit_landed.disconnect(count)
		player._iframe_timer = 0.0
		_let_go()
		_check("  %s, kesmeyi birakmayana karsi balta olmeden iner" % how, landed > 0, "%.2f sn, %d vurus" % [landed / 60.0, blows[0]])
		await _until(func() -> bool: return Engine.time_scale == 1.0 and player.state == Player.State.MOVE, 90)


## Yanında ağır vuruşa başlayan: karşılık baltası ilk vuruş bitince kalkar, ağır vuruş onu düşürür. Başkasının baltası yine iner
func _check_heavy_race() -> void:
	for gap: float in [20.0, 28.0, 34.0]:
		for with_friend: bool in [false, true]:
			var gaps: Array[float] = [gap]
			if with_friend:
				gaps.append(-28.0)
			var pack := await _pack(gaps)
			var kormos := pack[0]
			await _until(func() -> bool: return player.combat._rest_timer <= 0.0 and player.state == Player.State.MOVE, 60)
			var dropped: Array[int] = [-1]
			kormos.axe_dropped.connect(func() -> void: dropped[0] = 1)
			var hp := player.health.hp
			var struck := -1
			var raised := -1
			var hurt := false
			Input.action_press(&"attack")
			for i in 90:
				await _frames(1)
				if with_friend and i == 0:
					pack[1]._enter(Kormos.State.RAISE)
				if struck < 0 and kormos._debt > 0.0:
					struck = i
				if raised < 0 and kormos.is_answering:
					raised = i
				hurt = hurt or player.health.hp < hp
				if dropped[0] > 0 or hurt:
					break
			_let_go()
			if with_friend:
				_check("  agir toplarken otekinin baltasi yine iner (%.0f birim)" % gap, hurt and dropped[0] < 0, [struck, raised])
			else:
				_check("  yaninda agir vurusa baslayan: balta kalkar, agir vurus dusurur (%.0f birim)" % gap, dropped[0] > 0 and not hurt and struck >= 0 and raised > struck, [struck, raised])
			await _until(func() -> bool: return Engine.time_scale == 1.0 and player.state == Player.State.MOVE, 120)


## Q işareti: olağan balta üç, karşılık baltası iki kez karşılanana dek; ikisi ayrı sayılır, karşılıkta levha küçülmez
func _check_tough_sign() -> void:
	var rules := _signs().rules
	for first: String in ["olagan", "karsilik"]:
		_signs().start_over()
		for kind: String in (["olagan", "karsilik"] if first == "olagan" else ["karsilik", "olagan"]):
			var most := rules.axe_lessons if kind == "olagan" else rules.answer_lessons
			var sizes: Array[float] = []
			for i in most + 1:
				var kormos := await _calm_duel(28.0)
				if kind == "olagan":
					kormos._enter(Kormos.State.RAISE)
				else:
					_hit(kormos, 10.0)
				await _frames(3)
				var here := _signs().shown().filter(func(one: KeySigns.Sign) -> bool: return one.text == "Q")
				sizes.append(snappedf(here[0].size, 0.01) if here else 0.0)
				await _until(func() -> bool: return kormos.hit_in() <= 0.08, 60)
				await _tap(&"parry")
				await _until(func() -> bool: return kormos.state == Kormos.State.STAGGER, 20)
				await _until(func() -> bool: return Engine.time_scale == 1.0, 60)
			_check("  Q, once %s; %s balta: %s" % [first, kind, "3 kez, kuculerek" if kind == "olagan" else "2 kez, ayni boyda"], str(sizes) == str([1.0, 0.85, 0.7, 0.0] if kind == "olagan" else [1.0, 1.0, 0.0]), sizes)
	_signs().start_over()
	var lander := await _calm_duel(28.0)
	lander._enter(Kormos.State.IDLE)
	player.parry.met.emit(lander)
	_check("  baltadan baska hamlesi (gokten inis) karsilaninca sayilmaz", _signs()._met.values().all(func(count: int) -> bool: return count == 0), _signs()._met)


# ---------------- Ağır sesler ----------------

func _check_axe_sound() -> void:
	for how: String in ["kacar", "yer", "karsilar"]:
		var kormos := await _duel(70.0 if how == "kacar" else 28.0)
		heard.clear()
		kormos._enter(Kormos.State.RAISE)
		var landed := -1
		for i in 90:
			await _frames(1)
			if landed < 0 and kormos.state == Kormos.State.STRIKE:
				landed = Engine.get_physics_frames()
			if how == "karsilar" and kormos.hit_in() < 0.08 and kormos.hit_in() > 0.06:
				Input.action_press(&"parry")
			if kormos.state in [Kormos.State.PULL, Kormos.State.IDLE] or kormos.state == Kormos.State.STAGGER and i > 60:
				break
		Input.action_release(&"parry")
		var times: Array = heard.get(&"balta_yer", [])
		match how:
			"kacar":
				_check("balta sesi: yere inince bir kez, bir kare icinde", times.size() == 1 and times[0][0] - landed <= 2 and times[0][1] > -1.5, [times, landed])
			"yer":
				_check("  can da gittiyse 6 dB kisik, can sesi bir kez", times.size() == 1 and times[0][1] < -4.5 and _count(&"can_gitti") == 1, [times, _count(&"can_gitti")])
			"karsilar":
				_check("  parry'de cikmaz, can sesi de", kormos.state == Kormos.State.STAGGER and times.is_empty() and _count(&"can_gitti") == 0, [times, Kormos.State.keys()[kormos.state]])


func _check_other_sounds() -> void:
	var kormos := await _duel(30.0)
	heard.clear()
	kormos.land(0.3)
	await _frames(30)
	_check("gokten inen baltasini saplar: balta sesi calmaz", _count(&"balta_yer") == 0, heard)
	var group: Array[Kormos] = [kormos]
	for i in 3:
		var more := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
		more.position = Vector2(440.0 + i * 40.0, FLOOR)
		world.fight._admit(more)
		group.append(more)
	await _frames(3)
	heard.clear()
	for one: Kormos in group:
		one._die()
	await _frames(30)
	var voices := world.tweaks.sounds.sounds[&"dusman_kul"]._placed
	_check("dort dusman birden olur: her biri bir kez, ayni anda en cok uc ses", _count(&"dusman_kul") == 4 and voices.size() == 3, [_count(&"dusman_kul"), voices.size()])
	kormos = await _duel(30.0)
	kormos.shatters = world.smash.watch._shatter
	heard.clear()
	kormos._die()
	await _frames(30)
	_check("  parcalanan kul sesi vermez", _count(&"dusman_kul") == 0, heard)
	var boar := (load("res://scenes/boar.tscn") as PackedScene).instantiate() as Boar
	boar.position = Vector2(world.fight._width - 140.0, FLOOR)
	world.fight._admit(boar)
	boar.facing = 1.0
	boar._goal = INF
	boar._enter(Boar.State.RUN)
	heard.clear()
	await _until(func() -> bool: return boar.state == Boar.State.PANT, 120)
	await _frames(10)
	_check("domuz duvara carpinca bir kez", _count(&"domuz_duvar") == 1 and boar.state == Boar.State.PANT, [heard, Boar.State.keys()[boar.state], boar.position.x, world.fight._width])
	heard.clear()
	await _cross_line(SLAM)
	var landings: Array[float] = []
	world.fight.landed.connect(func(_enemy: Enemy) -> void: landings.append(clock))
	await _until(func() -> bool: return world.fight.coming() == 0, 300)
	var falls: Array = heard.get(&"gok_in", [])
	var gaps := range(mini(falls.size(), landings.size())).map(func(i: int) -> float: return landings[i] - falls[i][2])
	_check("gokten inis: her biri icin bir kez, inisten 0,55 sn once", falls.size() >= 2 and falls.size() == landings.size() and gaps.all(func(gap: float) -> bool: return absf(gap - 0.55) < 0.05), [falls.size(), landings.size(), gaps])
	_check("  yere degiste cakis sesi degismedi", _slam() == null or _slam().impact_db == -3.0)


# ---------------- Sesin yanı ----------------

func _voice_of(sound: VariedSound) -> AudioStreamPlayer2D:
	return sound._placed[(sound._next_placed + sound.voices - 1) % sound.voices]


func _check_sides() -> void:
	await _quiet_room(0)
	var watch := world.smash.watch
	for thing: Node2D in watch.whole().slice(0, 3):
		var kind: StringName = thing.get(&"sound")
		watch._strike(thing, Blow.create(Blow.Kind.LEAP, Rect2(thing.global_position - Vector2(24.0, 26.0), Vector2(20.0, 20.0)), 1.0))
		var voice := _voice_of(watch.sounds.sounds[kind])
		_check("%s durdugu yerden duyulur, uzaklik kismaz" % kind, voice.position == thing.global_position and voice.attenuation == 0.0 and voice.max_distance >= 100000.0, [voice.position, thing.global_position])
		await _until(func() -> bool: return Engine.time_scale > 0.0, 30)
	var pan := watch.sounds.rules.pan * float(ProjectSettings.get_setting("audio/general/2d_panning_strength")) * 0.5
	var ears := [linear_to_db((0.5 - pan) * db_to_linear(VariedSound.CENTER_DB)), linear_to_db((0.5 + pan) * db_to_linear(VariedSound.CENTER_DB))]
	_check("  ekranin kenarinda iki kulak arasi 3-6 dB: tek kulaga yigilmaz", ears[1] - ears[0] >= 3.0 and ears[1] - ears[0] <= 6.0, ears)
	_check("  ortada, ortadan calan sesle ayni gurlukte", absf(linear_to_db(0.5) + VariedSound.CENTER_DB) < 0.01)
	_check("  agir seslerin yani da ayni", is_equal_approx(world.tweaks.rules.pan, watch.sounds.rules.pan))


# ---------------- Dövüş sesleri ----------------

var sword: SwordSounds
var rung: Array[StringName] = []                     ## Çırağın çalan sesleri, sırayla (savurma sayılmaz; adım StepSounds'ta)


func _listen() -> void:
	for kind: StringName in sword.sounds:
		var sound := sword.sounds[kind]
		if kind != SwordSounds.SWING:
			sound.played.connect(func(_variant: int, _pitch: float, _db: float) -> void: rung.append(kind))


## Duran, karşılık vermeyen Körmös
func _dummy(gap: float, hp: int) -> Kormos:
	var kormos := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	kormos.max_hp = hp
	kormos.position = player.global_position + Vector2(gap, 0.0)
	world._room.add_child(kormos)
	kormos.set_physics_process(false)
	return kormos


## Boş odada, her birinin canı `lives` olan düşmanlara `strikes` vuruş; çalanlar
func _ring_combo(lives: Array[int], strikes: int) -> Array[StringName]:
	_let_go()
	await _flat_room()
	player.place_at(Vector2(300.0, FLOOR))
	player.facing = 1.0
	player.combat.drop_order()
	for i in lives.size():
		_dummy(24.0 + i * 4.0, lives[i])
	await _frames(40)
	rung.clear()
	for i in strikes:
		await _tap(&"attack")
		await _until(func() -> bool: return player.combat.phase == PlayerCombat.Phase.RECOVERY, 40)
		await _until(func() -> bool: return not player.combat.is_attacking(), 40)
	await _frames(6)
	return rung.duplicate()


## İlkine değdikten sonra, vuruş alanı hâlâ açıkken ikincisi içine girer ve ölür
func _ring_late_kill() -> Array[StringName]:
	_let_go()
	await _flat_room()
	player.place_at(Vector2(300.0, FLOOR))
	player.facing = 1.0
	player.combat.drop_order()
	_dummy(24.0, 99)
	var second := _dummy(200.0, 1)
	await _frames(40)
	rung.clear()
	await _tap(&"attack")
	await _until(func() -> bool: return not rung.is_empty(), 30)
	second.position.x = player.global_position.x + 24.0
	await _frames(30)
	return rung.duplicate()


func _ring_dash() -> Array[StringName]:
	_let_go()
	await _flat_room()
	player.place_at(Vector2(300.0, FLOOR))
	await _frames(40)
	rung.clear()
	await _tap(&"dash")
	await _frames(20)
	return rung.duplicate()


## Çarpmanın dosyası ve gürlüğü
func _ring_parry() -> Array:
	var audio := player.get_node(^"Parry/Audio") as ParryAudio
	var before := audio.clash_count
	var kormos := await _duel(28.0)
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE, 90)
	await _until(func() -> bool: return kormos.hit_in() <= 0.09, 120)
	await _tap(&"parry")
	await _until(func() -> bool: return audio.clash_count > before, 30)
	var stream := audio._clash.stream
	await _until(func() -> bool: return Engine.time_scale == 1.0, 60)     # donma bitmeden oda silinmesin
	return [audio.clash_count - before, stream.resource_name if stream.resource_name else stream.resource_path.get_file().get_basename(), audio._clash.volume_db]


func _check_fight_sounds() -> void:
	sword = player.get_node(^"SwordSounds") as SwordSounds
	_check("ses anahtari kalkti: tek ses, oyunun kendisi", world.find_children("*", "", true, false).all(func(node: Node) -> bool: return node is not SwordSoundSwitch))
	_listen()
	var combo := await _ring_combo([99], 3)
	_check("  kombo: iki isabet, sonda isabet_son; her birinin altinda kemik", combo == [&"isabet", &"darbe_kormos", &"isabet", &"darbe_kormos", &"isabet_son", &"darbe_kormos"], combo)
	var kill := await _ring_combo([1], 1)
	_check("  olduren vurusta yalniz olum", kill == [&"olum"], kill)
	var step := player.combat.combo.steps
	var last := await _ring_combo([step[0].damage + step[1].damage + 1], 3)
	_check("  olduren 3. vurusta da yalniz olum", last == [&"isabet", &"darbe_kormos", &"isabet", &"darbe_kormos", &"olum"], last)
	for lives: Array in [[99, 1], [1, 99], [1, 1]]:
		var both := await _ring_combo(Array(lives, TYPE_INT, &"", null), 1)
		_check("  ayni savurusta iki dusman, canlari %s: tek ses, olum" % [lives], both == [&"olum"], both)
	var pair := await _ring_combo([99, 99], 1)
	_check("  iki dusmana degen savurus: tek isabet, tek kemik", pair == [&"isabet", &"darbe_kormos"], pair)
	var late := await _ring_late_kill()
	_check("  savurus surerken sonradan degdigi olurse o da duyulur", late == [&"isabet", &"darbe_kormos", &"olum"], late)
	var dash := await _ring_dash()
	_check("  dash'te bir dash", dash == [&"dash"], dash)
	var clash := await _ring_parry()
	_check("  parry'de yeni carpma, kisilmadan", clash[0] == 1 and clash[1] in ["parry_1", "parry_2", "parry_3"] and (player.get_node(^"Parry/Audio") as ParryAudio)._clash.stream.resource_path.begins_with("res://assets/audio/fight/") and is_zero_approx(clash[2]), clash)
	await _check_struck_kinds()
	await _check_held_sound()
	await _check_leap_sound()
	await _check_step_sound()
	await _check_iron_sound()


## Okçu Körmös'le aynı, domuzun kendi sesi var
func _check_struck_kinds() -> void:
	for item: Array in [["res://scenes/okcu_yeni.tscn", &"darbe_kormos"], ["res://scenes/boar.tscn", &"darbe_domuz"]]:
		_let_go()
		await _flat_room()
		player.place_at(Vector2(300.0, FLOOR))
		player.facing = 1.0
		player.combat.drop_order()
		var enemy := (load(item[0]) as PackedScene).instantiate() as Enemy
		enemy.position = player.global_position + Vector2(26.0, 0.0)
		world._room.add_child(enemy)
		enemy.set_physics_process(false)
		enemy.hp = 99
		await _frames(40)
		rung.clear()
		await _tap(&"attack")
		await _frames(30)
		_check("  %s vurulunca %s" % [(item[0] as String).get_file().get_basename(), item[1]], rung == ([&"isabet", item[1]] as Array[StringName]), rung)
		enemy.free()


## Sert düşman: kalkmış baltayı durdurmayan vuruşun sesi başka, kemik çalmaz. Boştakine ilk vuruş ve kapalıyken olağan
func _check_held_sound() -> void:
	for on: bool in [true, false]:
		_turn(on)
		await _frames(2)
		for state: Kormos.State in [Kormos.State.IDLE, Kormos.State.RAISE, Kormos.State.HOLD]:
			var kormos := await _calm_duel(28.0)
			player._iframe_timer = 99.0
			rung.clear()
			await _tap(&"attack")
			await _until(func() -> bool: return player.combat.phase == PlayerCombat.Phase.ACTIVE, 20)
			if state != Kormos.State.IDLE and rung.is_empty():
				kormos._enter(state)
			await _until(func() -> bool: return not rung.is_empty(), 20)
			var wanted: Array[StringName] = [&"isabet", &"darbe_kormos"]
			if on and state != Kormos.State.IDLE:
				wanted = [&"darbe_kormos_direnc"]
			_check("  sert dusman %s, vurulan %s: %s" % ["acik" if on else "kapali", Kormos.State.keys()[state], wanted[0]], rung == wanted, rung)
			await _until(func() -> bool: return player.state == Player.State.MOVE and Engine.time_scale == 1.0, 90)
	_turn(true)
	await _frames(2)
	for lives: Array in [[99, 99], [99, 1]]:
		var front := await _calm_duel(26.0)
		var other := _dummy(30.0, lives[1])
		player._iframe_timer = 99.0
		rung.clear()
		await _tap(&"attack")
		await _until(func() -> bool: return player.combat.phase == PlayerCombat.Phase.ACTIVE, 20)
		if rung.is_empty():
			front._enter(Kormos.State.RAISE)
		await _until(func() -> bool: return not rung.is_empty(), 20)
		await _frames(2)
		_check("  yaninda %s: %s" % ["bostaki de vurulur" if lives[1] > 1 else "oteki olur", "direnc" if lives[1] > 1 else "olum"], rung == ([&"darbe_kormos_direnc"] if lives[1] > 1 else [&"olum"]), rung)
		if is_instance_valid(other):
			other.free()
	player._iframe_timer = 0.0


## Kopuşta bir kez; dash'in sesi onun yanında çalmaz
func _check_leap_sound() -> void:
	_let_go()
	await _quiet_room(STONE_ROOM)
	player.place_at(_stone().global_position + Vector2(-6.0, 0.0))
	player.facing = 1.0
	await _frames(20)
	rung.clear()
	await _tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.LEAP, 20)
	await _frames(20)
	_check("  sicrayista bir sicrayis, dash sesi yok", rung == ([&"sicrayis"] as Array[StringName]), rung)
	await _until(func() -> bool: return player.state == Player.State.MOVE, 120)


## Adım tozuyla aynı karede; iki ayak aynı havuzdan, son üç adımın sesi dönmez, uzayan koşuda kısılır, tahtada tahta sesi.
## Havada, dururken, dash'te susar. Karar verildi (24 Aralık): oyunda her yerde yalnız D çalar, U tuşu ve yazısı yok.
## Bugünkü, A, B ve C oyunda yok, dosyaları diskte durur; bugünkünün eski ayak kuralı kodda durduğu sürece burada denenir
func _check_step_sound() -> void:
	_let_go()
	await _flat_room()
	player.place_at(Vector2(120.0, FLOOR))
	await _frames(40)
	var tread := player.get_node(^"StepSounds") as StepSounds
	var rules := tread.rules
	var steps: Array[int] = []
	var levels: Array[float] = []
	var woods: Array[bool] = []
	var feet: Array[int] = []
	var heard_at: Array[int] = []
	var trod_at: Array[int] = []
	var note := func(variant: int, _pitch: float, db: float, is_wood: bool) -> void:
		steps.append(variant)
		levels.append(db)
		woods.append(is_wood)
		heard_at.append(Engine.get_process_frames())
	var count := func(foot: int) -> void:
		feet.append(foot)
		trod_at.append(Engine.get_process_frames())
	var forget := func() -> void:
		for list: Array in [steps, levels, woods, feet, heard_at, trod_at]:
			list.clear()
	tread.earth.played.connect(note.bind(false))
	tread.wood.played.connect(note.bind(true))
	_dust().stepped.connect(count)
	_check("  oyunda tek takim: D, onunla acilir", rules.sets.map(func(one: StepSet) -> Array: return [one.title, one.earth.size(), one.wood.size(), one.by_foot]) == [["D", 8, 4, false]] and tread.title() == "D" and rules.choice == 0 and tread.current == 0, [tread.title(), rules.choice, rules.sets.size()])
	var folder_of := func(stream: AudioStream) -> String: return stream.resource_path.get_base_dir()
	_check("    D'nin on iki sesi de kendi klasorunden (adim_d), calan da o", (rules.sets[0].earth + rules.sets[0].wood).all(func(stream: AudioStream) -> bool: return folder_of.call(stream) == "res://assets/audio/steps/adim_d") and tread.earth.variants == rules.sets[0].earth and tread.wood.variants == rules.sets[0].wood, tread.earth.variants.map(folder_of))
	var shelved: Array[StepSet] = []
	for path: String in ["res://data/steps/step_today.tres", "res://data/steps/step_a.tres", "res://data/steps/step_b.tres", "res://data/steps/step_c.tres"]:
		shelved.append(load(path) as StepSet)
	_check("    bugunku, A, B ve C oyunda yok, dosyalari diskte durur", shelved.all(func(one: StepSet) -> bool: return one != null and one not in rules.sets and not one.earth.is_empty()) and shelved.map(func(one: StepSet) -> String: return one.title) == ["bugünkü", "A", "B", "C"], shelved.size())
	var menu_game := (load("res://scenes/kul_bozkiri.tscn") as PackedScene).instantiate() as SteppeTrial
	var menu_player := menu_game.player_scene.instantiate()
	var menu_tread := menu_player.get_node_or_null(^"StepSounds") as StepSounds
	var is_step_key := func(node: Node) -> bool: return node is StepSwitch
	_check("    menuden acilan oyun ayni dosyaya bakar (yalniz D), adim tusu yok", menu_tread != null and menu_tread.rules == rules and rules.resource_path == "res://data/player_steps.tres"
			and not menu_game.find_children("*", "", true, false).any(is_step_key), menu_tread)
	menu_player.free()
	menu_game.free()
	Input.action_press(&"move_right")
	await _frames(110)
	var is_fresh := func(list: Array[int], memory: int) -> bool:
		return range(list.size()).all(func(i: int) -> bool: return list[i] not in list.slice(maxi(i - memory, 0), i))
	_check("  kosarken adim sesi tozla ayni karede, toprakta toprak sesi", steps.size() >= 5 and steps.size() <= 9 and heard_at == trod_at and not woods.has(true), [steps, heard_at, trod_at])
	_check("    art arda dort adimda ayni ses yok", is_fresh.call(steps, 3), steps)
	_check("    ilk uc adim tam duzeyde, sonrakiler 3 dB kisik", range(levels.size()).all(func(i: int) -> bool: return absf(levels[i] - (rules.step_db + (rules.settle_db if i >= 3 else 0.0))) <= rules.volume_spread + 0.001) and is_equal_approx(rules.settle_db, -3.0), levels)
	Input.action_press(&"jump")
	await _until(func() -> bool: return not player.is_on_floor(), 10)
	await _frames(2)
	forget.call()
	await _frames(12)
	_check("    havada yok", not player.is_on_floor() and steps.is_empty(), steps)
	_let_go()
	await _frames(60)
	forget.call()
	await _tap(&"dash")
	await _frames(12)
	_check("    dururken ve dash'te yok", steps.is_empty(), steps)
	await _ring_parry()
	await _frames(20)
	_check("    parry'nin geri tepmesinde yok", steps.is_empty() and player.global_position.x < 399.0, [steps, player.global_position.x])
	await _frames(40)
	forget.call()
	Input.action_press(&"move_right")
	await _frames(40)
	_check("    yarim saniye durunca kosu bastan sayilir: ilk adim yine tam duzeyde", not levels.is_empty() and absf(levels[0] - rules.step_db) <= rules.volume_spread + 0.001, levels)
	_let_go()
	await _frames(40)
	forget.call()
	for i in 240:
		tread._tread(i % 2)
	var used: Dictionary[int, bool] = {}
	for variant: int in steps:
		used[variant] = true
	_check("    uzun kosuda sekiz ses de calar, hic biri uc adim icinde donmez", used.size() == 8 and is_fresh.call(steps, 3) and steps.size() == 240, used.keys())
	var label := world.get_node(^"HUDLayer/TrialSwitch") as TrialSwitch
	var titles: Array[String] = []
	var switched: Array[int] = []
	var hear := func() -> void: switched.append(tread.current)
	tread.chosen.connect(hear)
	var written := label.text
	for i in 4:
		_press_number(label, KEY_U)
		Input.parse_input_event(_key_press(KEY_U))
		await _frames(2)
		titles.append(tread.title())
	tread.chosen.disconnect(hear)
	_check("  U bosta: tus yok, takim degismez, D calar; ekranda adim sesi yazisi yok", titles == (["D", "D", "D", "D"] as Array[String]) and switched.is_empty() and tread.current == 0 and label.text == written
			and not label.text.contains("Adım sesi") and not label.text.contains("[U]"), [titles, switched, label.text])
	_check("    bozkir denemesinde adim tusu dugumu yok", not world.find_children("*", "", true, false).any(is_step_key))
	var room := (load("res://scenes/test_room.tscn") as PackedScene).instantiate()
	var room_tread := room.get_node_or_null(^"Player/StepSounds") as StepSounds
	_check("    test odasinda da tus ve yazisi yok, ayni dosyaya bakar (yalniz D)", room.get_node_or_null(^"HUDLayer/StepSwitch") == null and not room.find_children("*", "", true, false).any(is_step_key)
			and not room.find_children("*", "Label", true, false).any(func(one: Label) -> bool: return one.text.contains("Adım sesi")) and room_tread != null and room_tread.rules == rules, room_tread)
	room.free()
	rules.sets.append(shelved[0])                # yalnız bu denetimde: bugünkü takım oyunun listesinde yok
	var today := rules.sets.size() - 1
	tread.choose(today)
	await _frames(30)
	forget.call()
	Input.action_press(&"move_right")
	await _frames(110)
	var alternates := range(1, steps.size()).all(func(i: int) -> bool: return steps[i] % 2 != steps[i - 1] % 2)
	_check("  bugunku takim eski kuraliyla: iki ayak sirayla, 1. ve 3. ses bir ayagin, kisilmaz", steps.size() >= 5 and steps.size() <= 9 and alternates and steps.map(func(variant: int) -> int: return variant % 2) == Array(feet) and steps[0] % 2 == 0 and levels.all(func(db: float) -> bool: return absf(db) <= rules.volume_spread + 0.001), [steps, feet, levels])
	_let_go()
	tread.choose(rules.choice)
	var plank: GroundSteps.Step = null
	for index in world.loader.level_count():
		if plank == null and world.loader.level_id(index) != FLAT:
			world.load_room(index)
			await _frames(4)
			var found := _dust().crumbs.ground._steps.filter(func(step: GroundSteps.Step) -> bool: return step.is_plank)
			if not found.is_empty():
				plank = found[0]
	if plank:
		player.place_at(Vector2((plank.cell.x + plank.count * 0.5) * LdtkLevelLoader.GRID, plank.cell.y * LdtkLevelLoader.GRID))
		await _frames(20)
	forget.call()
	for i in 12:
		_dust().stepped.emit(i % 2)
	_check("  tahta basamakta tahta sesi: dort ses, son ikisi donmez", plank != null and player.is_on_floor() and _dust().is_on_wood() and steps.size() == 12 and not woods.has(false) and is_fresh.call(steps, 2) and steps.max() == 3, [plank != null, steps, woods])
	tread.choose(today)
	forget.call()
	_dust().stepped.emit(0)
	_check("    tahta sesi olmayan takimda (bugunku) tahtada da topraginki", steps.size() == 1 and woods == ([false] as Array[bool]), [steps, woods])
	rules.sets.remove_at(today)
	tread.choose(rules.choice)
	_check("    denetimden sonra liste yine yalniz D, calan D", rules.sets.size() == 1 and tread.title() == "D", [rules.sets.size(), tread.title()])
	tread.earth.played.disconnect(note.bind(false))
	tread.wood.played.disconnect(note.bind(true))
	_dust().stepped.disconnect(count)


## Domuzun demir yüzü: çatlama ve dökülme birer kez, kısılmadan, hızı değişmeden
func _check_iron_sound() -> void:
	(await _duel(28.0)).free()
	var boar := (load("res://scenes/boar.tscn") as PackedScene).instantiate() as Boar
	boar.position = Vector2(520.0, FLOOR)
	world.fight._admit(boar)
	var broke: Array[Array] = []
	for part: String in ["Crack", "Debris"]:
		(boar.visual.get_node(part) as VariedSound).played.connect(func(_variant: int, pitch: float, db: float) -> void: broke.append([part, pitch, db]))
	await _until(func() -> bool: return boar.hit_in() <= 0.06, 400)
	await _tap(&"parry")
	var early := broke.size()
	await _frames(40)
	_check("  domuzun yuzu kirilinca catlama ve dokulme birer kez, carpmadan sonra", early == 0 and broke.size() == 2 and broke.all(func(one: Array) -> bool: return absf(one[1] - 1.0) <= 0.04 and one[2] == 0.0), broke)
	await _until(func() -> bool: return Engine.time_scale == 1.0 and player.state == Player.State.MOVE, 120)


# ---------------- Ana oyunun oyuncusu ----------------

## Denemesiz, duvara tutunmasız oyuncu, düz zeminde
func _check_plain_player() -> void:
	_let_go()
	world.free()
	await _frames(2)
	var ground := StaticBody2D.new()
	var box := CollisionShape2D.new()
	box.shape = RectangleShape2D.new()
	(box.shape as RectangleShape2D).size = Vector2(4000.0, 40.0)
	box.position.y = 20.0
	ground.add_child(box)
	add_child(ground)
	player = (load("res://scenes/player.tscn") as PackedScene).instantiate() as Player
	ground.collision_layer = player.collision_mask
	add_child(player)
	player.begin_run(5, 0)
	_check("ana oyunun oyuncusu: duvara tutunmasi yok", player.wall_hold == null)
	await _check_plain_run()
	var still := await _plain_strike(&"", false)
	var ahead := await _plain_strike(&"move_right", false)
	var back := await _plain_strike(&"move_left", false)
	_check("  yerinde ziplayip vuran: tussuz kaymaz, tusun yonune gider", absf(still.x) < 0.01 and ahead.x > 15.0 and absf(ahead.x + back.x) < 0.5, [still.x, ahead.x, back.x])
	_check("  havada kosu hizini gecmez", absf(ahead.y - player.movement.max_speed) < 0.1, ahead.y)
	var quick := await _plain_strike(&"move_right", true)
	_check("  Yel Adimi surerken hizini kesmez", absf(quick.y - player.movement.max_speed * 1.25) < 0.1, quick.y)
	var stone := (load("res://scenes/leap_stone.tscn") as PackedScene).instantiate() as LeapStone
	add_child(stone)
	var ways: Array[float] = []
	for key: StringName in [&"", &"move_left"]:
		player.place_at(Vector2(-6.0, 0.0))
		player.facing = 1.0
		await _frames(30)
		await _tap(&"dash")
		await _until(func() -> bool: return player.state == Player.State.LEAP, 6)
		if key != &"":
			Input.action_press(key)
		await _until(func() -> bool: return player.state != Player.State.LEAP, 60)
		ways.append(player.global_position.x + 6.0)
		_let_go()
	_check("  tas olsa geri tusu onda da frenler", ways[1] < ways[0] - 30.0 and ways[1] > 60.0, ways)
	player.free()
	stone.free()
	ground.free()


## Ana oyunda da fren, adım ve kenar tozu; yerin rengi bilinmediğinden toz toprak rengi. Koşu bozkırdakiyle aynı
func _check_plain_run() -> void:
	player.place_at(Vector2.ZERO)
	await _frames(20)
	var crumbs := _dust().crumbs
	var soil := _dust().rules.plain_soil
	crumbs.clear()
	Input.action_press(&"move_right")
	await _until(func() -> bool: return player.visual.clip.clip_name == &"run_v3", 60)
	var steps := 0
	var was := false
	for i in 78:
		await _frames(1)
		var fresh := crumbs._grains.filter(func(grain: Crumbs.Grain) -> bool: return grain.age < 0.017).size()
		steps += int(fresh >= 5 and not was)
		was = fresh >= 5
	_check("  kosarken her adimda ince toz, toprak renginde", player.visual.plant != null and steps >= 3 and steps <= 5 and crumbs._grains.all(func(grain: Crumbs.Grain) -> bool: return grain.color in soil), steps)
	_let_go()
	var clips: Array[StringName] = []
	var most := 0
	for i in 12:
		await _frames(1)
		clips.append(player.visual.clip.clip_name)
		most = maxi(most, crumbs._grains.filter(func(grain: Crumbs.Grain) -> bool: return grain.age < 0.04).size())
	_check("  durunca frenler, ayaginin onunden toz kalkar", clips.count(&"jump_land") >= 5 and most >= 60, [clips.count(&"jump_land"), most])
	await _frames(60)
	crumbs.clear()
	await _tap(&"move_right")
	var few := 0
	for i in 10:
		await _frames(1)
		few = maxi(few, crumbs.count())
	_check("    tusa bir an dokunan fren tozu kaldirmaz", few < 60, few)
	await _frames(60)
	crumbs.clear()
	player.climb.grabbed.emit(Vector2(10.0, -30.0))
	_check("  kenara tutununca toz", crumbs.count() > 0 and (player.get_node(^"Effects") as PlayerEffects).dust._grains.is_empty(), crumbs.count())
	_check("  isaretler onda da var", _signs() != null and _signs().rules.resource_path == "res://data/key_signs.tres")


## Yerinde zıplar, havada vurur, vuruş başlayınca key'e basar. Dönen: vuruş boyunca gidilen yol ve en yüksek hız
func _plain_strike(key: StringName, is_quick: bool) -> Vector2:
	_let_go()
	player.place_at(Vector2.ZERO)
	player.facing = 1.0
	await _frames(40)
	await _tap(&"jump")
	await _frames(4)
	await _tap(&"attack")
	await _until(func() -> bool: return player.state == Player.State.ATTACK, 6)
	if key != &"":
		Input.action_press(key)
	if is_quick:
		player._speed_buff_timer = 0.4
	var from := player.global_position.x
	var fastest := 0.0
	while player.state == Player.State.ATTACK and not player.is_on_floor():
		await _frames(1)
		fastest = maxf(fastest, absf(player.velocity.x))
	var gone := player.global_position.x - from
	_let_go()
	return Vector2(gone, fastest)
