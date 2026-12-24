extends "res://tools/check_steppe_fight.gd"
## Havada yön (oyuncunun kendi davranışı; ana oyunun yalın oyuncusunda da) ve Kül Bozkırı denemesinin 2-4 tuşları (tuş işareti,
## fren ve toz, hızlı karşılık) ile beş ağır anın sesi, dövüş seslerinin U anahtarı. Pencere açmaz.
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
	await _check_edge_dust()
	await _check_answer()
	await _check_axe_sound()
	await _check_other_sounds()
	await _check_sides()
	await _check_sound_key()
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


func _turn(tweak: TrialTweaks.Tweak, on: bool) -> void:
	if world.tweaks.is_on(tweak) != on:
		world.toggle(tweak)


func _let_go() -> void:
	for action: StringName in [&"move_left", &"move_right", &"jump", &"attack", &"dash", &"parry"]:
		Input.action_release(action)


# ---------------- Tuşlar ----------------

func _check_keys() -> void:
	var label := world.get_node(^"HUDLayer/TrialSwitch") as TrialSwitch
	var states := func() -> Array: return TrialTweaks.TITLES.keys().map(func(tweak: TrialTweaks.Tweak) -> bool: return world.tweaks.is_on(tweak))
	_check("aciklik: isaret ve fren acik; hizli karsilik kapali", states.call() == [true, true, false], states.call())
	_check("  adlari ve durumlari sol altta, numaralari 2-4", label.text.get_slice("\n", 2) == "[2]  Tuş işareti: açık      [3]  Fren ve toz: açık      [4]  Hızlı karşılık: kapalı", label.text.get_slice("\n", 2))
	var room := world._room
	_press_number(label, KEY_1)
	_check("  1 bosta: havada yon kalici, yazisi yok", states.call() == [true, true, false] and not label.text.contains("[1]") and not label.text.contains("Havada"), states.call())
	for number: Key in [KEY_2, KEY_3, KEY_4]:
		_press_number(label, number)
	_check("  2-4 her birini cevirir, oda surer", states.call() == [false, false, true] and world._room == room and label.text.contains("Tuş işareti: kapalı"), states.call())
	_check("  3 kapaliyken oyuncunun frenleme kareleri yok, ana oyundaki gibi", (player.get_node(^"Animator") as PlayerAnimator).brake == null)
	for tweak: TrialTweaks.Tweak in TrialTweaks.TITLES:
		world.toggle(tweak)
	var hud := world.get_node(^"HUDLayer/HUD") as Hud
	_check("  ustteki siyah cubuk denemede yok, ana oyunda durur", not hud.shows_corruption and Hud.new().shows_corruption)
	for kind: StringName in HEAVY:
		var sound := world.tweaks.sounds.sounds.get(kind) as VariedSound
		_check("  %s: %d cesit yuklu" % [kind, HEAVY[kind]], sound != null and sound.variants.size() == HEAVY[kind])


func _press_number(label: TrialSwitch, number: Key) -> void:
	var key := InputEventKey.new()
	key.physical_keycode = number
	key.pressed = true
	label._unhandled_key_input(key)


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

func _texts() -> Array:
	return world.tweaks.signs.shown().map(func(one: KeySigns.Sign) -> Array: return [one.text, one.is_bright])


func _check_signs() -> void:
	_let_go()
	_turn(TrialTweaks.Tweak.KEY_SIGNS, false)
	await _quiet_room(STONE_ROOM)
	var stone := _stone().global_position
	player.place_at(stone + Vector2(-60.0, 0.0))
	await _frames(6)
	_check("isaret kapaliyken yok", _texts().is_empty(), _texts())
	_turn(TrialTweaks.Tweak.KEY_SIGNS, true)
	player.place_at(stone + Vector2(-150.0, 0.0))
	await _frames(4)
	_check("  uzakta yok", _texts().is_empty(), _texts())
	player.place_at(stone + Vector2(-60.0, 0.0))
	await _frames(4)
	_check("  tasa yaklasinca Shift, silik", _texts() == [["Shift", false]], _texts())
	var visitor := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
	visitor.position = stone + Vector2(40.0, 0.0)
	world.fight._admit(visitor, false)
	await _frames(2)
	_check("    yaninda dusman varken cikmaz", _texts().is_empty(), _texts())
	visitor.free()
	player.place_at(stone + Vector2(-6.0, 0.0))
	await _frames(4)
	_check("  firlatacagi yerde parlar", _texts() == [["Shift", true]], _texts())
	await _tap(&"dash")
	await _frames(4)
	_check("  sicrayinca kaybolur", player.state == Player.State.LEAP and _texts().is_empty(), _texts())
	await _frames(60)
	player.place_at(stone + Vector2(-6.0, 0.0))
	await _frames(4)
	_check("    bir daha cikmaz", _texts().is_empty(), _texts())
	var kormos := await _duel(28.0)
	kormos._enter(Kormos.State.RAISE)
	await _frames(1)
	var dim := _texts()
	var lit_at := INF
	while kormos.hit_in() > 0.1:
		await _frames(1)
		if lit_at == INF and _texts() == [["Q", true]]:
			lit_at = kormos.hit_in()
	_check("  balta kalkinca Q silik, inmesine 0,4 sn kala parlar", dim == [["Q", false]] and absf(lit_at - world.tweaks.rules.axe_bright) < 0.034, [dim, lit_at])
	await _tap(&"parry")
	await _until(func() -> bool: return kormos.state == Kormos.State.STAGGER, 20)
	await _frames(2)
	_check("  karsilayinca kaybolur", kormos.state == Kormos.State.STAGGER and _texts().is_empty(), _texts())
	kormos = await _duel(28.0)
	kormos._enter(Kormos.State.RAISE)
	await _frames(3)
	_check("    bir daha cikmaz, oda degisse de", _texts().is_empty(), _texts())
	_turn(TrialTweaks.Tweak.KEY_SIGNS, false)
	_turn(TrialTweaks.Tweak.KEY_SIGNS, true)
	await _frames(2)
	_check("  kapatip acinca yeniden ogretir", _texts().size() >= 1 and _texts()[-1][0] == "Q", _texts())


## Düz odada oyuncu ve gap birim sağında, ona bakan tek Körmös
func _duel(gap: float, hp: int = 99) -> Kormos:
	_let_go()
	await _flat_room()
	for enemy: Enemy in _living():
		enemy.free()
	player.health.fill()
	player._iframe_timer = 0.0
	player.place_at(Vector2(400.0, FLOOR))
	player.facing = 1.0
	var kormos := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
	kormos.max_hp = hp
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
		seen.append([player.velocity.x, player.visual.clip.clip_name, player.visual.frame, signf(player.visual._body.scale.x)])
	_let_go()
	return seen


func _check_run() -> void:
	_turn(TrialTweaks.Tweak.BRAKE, false)
	var before := await _run_about()
	_turn(TrialTweaks.Tweak.BRAKE, true)
	var puffs: Array[int] = [0]
	var crumbs := world.tweaks.dust.crumbs
	var late: Array[int] = [0, 0]
	var watcher := func() -> void:
		var braking := world.tweaks.dust._brakes
		if braking and late[0] == 0:
			puffs[0] += int(crumbs._grains.filter(func(grain: Crumbs.Grain) -> bool: return grain.age < 0.04).size() >= 60)
		late[0] = int(braking)
	get_tree().process_frame.connect(watcher)
	var after := await _run_about()
	get_tree().process_frame.disconnect(watcher)
	var speeds := func(run: Array[Array]) -> Array: return run.map(func(one: Array) -> float: return snappedf(one[0], 0.01))
	_check("fren: hiz her karede ayni, kontrol gecikmez", speeds.call(before) == speeds.call(after))
	_check("  frene basar basmaz gittigi yone toz kalkar", puffs[0] == 2, puffs)
	var skid := after.slice(58, 75).filter(func(one: Array) -> bool: return one[1] == &"jump_land")
	_check("  donerken eski yone bakarak kayar", skid.size() >= 3 and skid.all(func(one: Array) -> bool: return one[3] > 0.0 and one[2] == 3), skid.size())
	_check("    kapaliyken bu kareler yok", before.all(func(one: Array) -> bool: return one[1] != &"jump_land"))
	var stop := after.slice(120).map(func(one: Array) -> StringName: return one[1])
	_check("  durunca comelip dogrulur, 0,2 sn'de bekleyise doner", stop.count(&"jump_land") >= 6 and stop.count(&"jump_land") <= 10 and stop[-1] == &"idle", stop.count(&"jump_land"))
	crumbs = world.tweaks.dust.crumbs
	Input.action_press(&"move_right")
	await _until(func() -> bool: return player.visual.clip.clip_name == &"run", 30)
	var steps := 0
	var was := false
	for i in 79:                                    # klibin bir turu 1,306 sn
		await _frames(1)
		var fresh := crumbs._grains.filter(func(grain: Crumbs.Grain) -> bool: return grain.age < 0.017).size()
		steps += int(fresh >= 5 and not was)
		was = fresh >= 5
	_let_go()
	_check("  her adimda ince toz: bir turda 6 (kosu ortadan baslar, 5-7)", steps >= 5 and steps <= 7, steps)
	var grains := crumbs._grains
	_check("    ince (en cok 0,5 birim), yerin renginde", grains.all(func(grain: Crumbs.Grain) -> bool: return grain.size <= 0.5 and grain.color in world.smash.watch.soil), grains.size())
	_check("    eski gri toz kalkmaz", (player.get_node(^"Effects") as PlayerEffects).dust._grains.is_empty())


func _check_edge_dust() -> void:
	await _quiet_room(STONE_ROOM)
	var effects := player.get_node(^"Effects") as PlayerEffects
	effects.dust.clear()
	world.tweaks.dust.crumbs.clear()
	for on: bool in [true, false]:
		_turn(TrialTweaks.Tweak.BRAKE, on)
		world.tweaks.dust.crumbs.clear()
		player.climb.grabbed.emit(Vector2(192.0, 208.0))
		var grab := world.tweaks.dust.crumbs.count()
		player.climb.arrived.emit(Vector2(180.0, 208.0))
		_check("kenar tozu yerin renginde, fren %s" % ("acik" if on else "kapali"), grab > 0 and world.tweaks.dust.crumbs.count() > grab and effects.dust._grains.is_empty(), [grab, world.tweaks.dust.crumbs.count()])
	_turn(TrialTweaks.Tweak.BRAKE, true)


# ---------------- Hızlı karşılık ----------------

func _hit(kormos: Kormos, knockback: float) -> void:
	kormos.take_hit(HitData.create(1, 1.0, knockback, player.global_position.x))


func _check_answer() -> void:
	var strong := 0.0
	for on: bool in [false, true]:
		_turn(TrialTweaks.Tweak.ANSWER, on)
		var kormos := await _duel(60.0)
		strong = kormos._data.stagger_knockback
		var drops: Array[int] = [0]
		kormos.axe_dropped.connect(func() -> void: drops[0] += 1)
		await _until(func() -> bool: return kormos.state < Kormos.State.RAISE, 30)
		kormos._cooldown = 9.0
		_hit(kormos, 10.0)
		var first := kormos.state
		var title := "hizli karsilik %s: " % ("acik" if on else "kapali")
		_check(title + ("ilk vurusta balta hemen kalkar" if on else "ilk vurusta hamle yok"), (first == Kormos.State.RAISE) == on, Kormos.State.keys()[first])
		if not on:
			kormos._enter(Kormos.State.RAISE)
		await _frames(4)
		_check("  balta resmi hemen gorunur" if on else "  balta kaldirilir", kormos.visual.attack_figure.visible)
		_hit(kormos, strong)
		_check("  sert vurus dusurur%s" % (", kivilcim ve ses" if on else ", isaretsiz"), kormos.state == Kormos.State.STAGGER and drops[0] == int(on) and world.tweaks.axe_drop._sparks.is_playing() == on, [drops[0], world.tweaks.axe_drop._sparks.is_playing()])
		await _frames(40)
		if on:
			await _until(func() -> bool: return kormos.state < Kormos.State.RAISE, 90)
			kormos._cooldown = 9.0
			_hit(kormos, 10.0)
			_check("  dusman basina bir kez", kormos.state != Kormos.State.RAISE, Kormos.State.keys()[kormos.state])
	_turn(TrialTweaks.Tweak.ANSWER, false)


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
		var more := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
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


# ---------------- Dövüş sesinin anahtarı ----------------

const NEW_SET := "set_6"

var sword: SwordSounds
var rung: Array[StringName] = []                     ## Kılıcın çalan sesleri, sırayla (savurma sayılmaz)


func _press_u() -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_U
	key.pressed = true
	world.sound_switch._unhandled_key_input(key)


func _listen() -> void:
	for kind: StringName in sword.sounds:
		var sound := sword.sounds[kind]
		if kind != SwordSounds.SWING and sound.played.get_connections().is_empty():
			sound.played.connect(func(_variant: int, _pitch: float, _db: float) -> void: rung.append(kind))


## Duran, karşılık vermeyen Körmös
func _dummy(gap: float, hp: int) -> Kormos:
	var kormos := (load("res://scenes/trial/steppe_kormos.tscn") as PackedScene).instantiate() as Kormos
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


func _check_game_sounds(title: String) -> void:
	_listen()
	var combo := await _ring_combo([99], 3)
	_check("%s: uc vurusta uc isabet, ayri ses yok" % title, combo == [&"isabet", &"isabet", &"isabet"], combo)
	var kill := await _ring_combo([1], 1)
	_check("  olduren vurusta da isabet", kill == [&"isabet"], kill)
	var dash := await _ring_dash()
	_check("  dash sessiz", dash.is_empty(), dash)
	var clash := await _ring_parry()
	_check("  parry'de oyunun carpmasi, -4 dB", clash[0] == 1 and clash[1].begins_with("parry_hard") and is_equal_approx(clash[2], -4.0), clash)


func _check_sound_key() -> void:
	sword = player.get_node(^"SwordSounds") as SwordSounds
	var label := world.sound_switch
	_check("acilista oyunun dovus sesi, sol altta yazar", label.text == "Dövüş sesi: oyundaki  [U]" and sword.sounds.size() == SwordSounds.KINDS.size(), label.text)
	await _check_game_sounds("oyundaki")
	_press_u()
	_check("U: yeni takim, yazisi degisir", label.text == "Dövüş sesi: %s  [U]" % NEW_SET, label.text)
	var counts := SwordSounds.KINDS.map(func(kind: StringName) -> int: return sword.sounds[kind].variants.size()) + SwordSounds.EXTRAS.map(func(kind: StringName) -> int: return sword.sounds[kind].variants.size())
	_check("  yirmi dort kilic ve dash sesi, uc parry", counts == [5, 6, 1, 2, 2, 3, 2, 3] and (player.get_node(^"Parry/Audio") as ParryAudio).trial_clashes.size() == 3, counts)
	_listen()
	var combo := await _ring_combo([99], 3)
	_check("  3. vurusta yalniz isabet_son", combo == [&"isabet", &"isabet", &"isabet_son"], combo)
	var kill := await _ring_combo([1], 1)
	_check("  olduren vurusta yalniz olum", kill == [&"olum"], kill)
	var step := player.combat.combo.steps
	var last := await _ring_combo([step[0].damage + step[1].damage + 1], 3)
	_check("  olduren 3. vurusta da yalniz olum", last == [&"isabet", &"isabet", &"olum"], last)
	for lives: Array in [[99, 1], [1, 99], [1, 1]]:
		var both := await _ring_combo(Array(lives, TYPE_INT, &"", null), 1)
		_check("  ayni savurusta iki dusman, canlari %s: tek ses, olum" % [lives], both == [&"olum"], both)
	var late := await _ring_late_kill()
	_check("  savurus surerken sonradan degdigi olurse o da duyulur", late == [&"isabet", &"olum"], late)
	var dash := await _ring_dash()
	_check("  dash'te bir dash", dash == [&"dash"], dash)
	var clash := await _ring_parry()
	_check("  parry'de takimin carpmasi, kisilmadan", clash[0] == 1 and clash[1] in ["parry_1", "parry_2", "parry_3"] and is_zero_approx(clash[2]), clash)
	world.restart()
	await _frames(5)
	_check("  R secimi degistirmez", label.current == NEW_SET and label.text.contains(NEW_SET) and sword.sounds[SwordSounds.DASH].variants.size() == 3, label.text)
	_press_u()
	_check("yine U: oyundaki; ucuncu hal yok", label.text == "Dövüş sesi: oyundaki  [U]", label.text)
	await _check_game_sounds("geri donunce")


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
	_check("ana oyunun oyuncusu: duvara tutunmasi ve frenleme karesi yok", player.wall_hold == null and (player.get_node(^"Animator") as PlayerAnimator).brake == null)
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
