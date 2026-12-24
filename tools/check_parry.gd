extends "res://tools/check_kormos.gd"
## Parry denetimi ve robot ölçümü (pencere açmaz). Çalıştırma koşulu check_kormos.gd ile aynı.
## godot --headless --fixed-fps 60 --path . res://tools/check_parry.tscn [-- robot | ezen 1 | ezen 2]   (yalnız ölçüm)

const IMPACT := 0.6                  ## Hamlenin başından baltanın indiği ana
const ROBOT_SWINGS := 30
const NAMES: Array[String] = ["normal", "sert"]
const FEELS: Array[ParrySettings] = [preload("res://data/player_parry.tres"), preload("res://data/player_parry_hard.tres")]    ## NAMES ile aynı sırada
const HARD := 1                      ## Oyunun kullandığı his; normali yalnız düşman isterse

var parry: PlayerParry
var rules: ParrySettings


func _play() -> void:
	room = (load(ROOM) as PackedScene).instantiate()
	for node: Node in room.get_children():
		if (node is Enemy and node.name != &"Kormos") or node is TrainingDummy or node.name == &"StepLow":
			room.remove_child(node)
			node.free()
	player = room.get_node("Player") as Player
	kormos = room.get_node("Kormos") as Kormos
	add_child(room)
	kormos.visual.parry_reel = false     # eski tepki: burada çarpmanın kendi ayarı denenir; oyunun kullandığını check_parry_reel dener
	kormos.parry_stagger = 0.0           # ParrySettings'in süresi (1,9); domuz onu kullanır
	parry = player.parry
	_check("test odasi sert acilir", parry.feel_for(kormos) == FEELS[HARD], parry.feel_for(kormos).resource_path)
	_choose(HARD)
	kormos.state_changed.connect(func(s: Kormos.State) -> void: entered[s] = clock)
	await _frames(5)
	var arguments := OS.get_cmdline_user_args()
	if not arguments.is_empty():
		if arguments[0] == "ezen":
			await _measure_mashers([arguments[1].to_int()])
		else:
			await _measure_robots()
		print("SONUC: %d gecti, %d kaldi" % [passed, failed])
		get_tree().quit(1 if failed else 0)
		return
	await _check_off()
	await _check_keys()
	_check_old_save()
	await _check_window()
	await _check_narrowing()
	await _check_sides()
	await _check_pair_hits()
	await _check_freeze_keys()
	await _check_miss()
	await _check_cancels()
	await _check_second_try()
	await _check_trail()
	await _check_feels()
	await _check_enemy_feel()
	for i in FEELS.size():
		_choose(i)
		print("--- %s ---" % NAMES[i])
		await _check_clash()
		await _check_riposte()
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


## Robot ölçümü uzun: süre sınırı demo_gameplay.gd'dekinden geniş
func _process(_delta: float) -> void:
	_elapsed += 1
	if _elapsed > 4000 * FPS:
		print("TAKILDI: süre doldu")
		get_tree().quit(1)


func _fresh(gap: float) -> void:
	_release(&"parry")
	await _reset(gap)
	parry._window = 0.0
	parry._buffer = 0.0
	parry._lock = 0.0
	parry._parry_lock = 0.0
	parry._protect = 0.0
	parry._release = 0.0
	parry._riposte = 0.0
	parry._misses = 0
	parry._since_press = INF


## Baltanın inişine göre `at` saniyede parry'ye basar; karşılandıysa true
func _meet(at: float, gap: float = -32.0) -> bool:
	await _fresh(gap)
	await _until(func() -> bool: return kormos.state == Kormos.State.RAISE)
	await _until(func() -> bool: return clock - entered[Kormos.State.RAISE] >= IMPACT + at - 0.001)
	_press(&"parry")
	await _frames(2)
	_release(&"parry")
	await _until(func() -> bool: return kormos.state == Kormos.State.STAGGER or kormos.state == Kormos.State.PULL or player.health.hp < 5)
	return kormos.state == Kormos.State.STAGGER and player.health.hp == 5


func _thaw() -> void:
	await _until(func() -> bool: return not parry.frozen)


func _check_off() -> void:
	var plain := (load("res://scenes/player.tscn") as PackedScene).instantiate() as Player
	_check("oyuncuda acik gelir", (plain.get_node("Parry") as PlayerParry).enabled and parry.enabled)
	plain.free()
	parry.set_physics_process(false)     # enabled kapalıyken
	_check("kapaliyken karsilamaz, hasar gelir", not await _meet(-0.1) and player.health.hp == 4, player.health.hp)
	_check("kapaliyken hicbir seyi bekletmez", not parry.blocks_attack() and not parry.frozen and parry.pose() == PlayerParry.Pose.NONE)
	parry.set_physics_process(true)
	_check("tus: Q, yedek L, sag fare, LB; ayar listesinde", Settings.primary_key(&"parry") == KEY_Q and InputMap.action_get_events(&"parry").size() == 4 and GameSettings.REBINDABLE.any(func(e: Dictionary) -> bool: return e["action"] == &"parry"))


## Eylemin atamasına bakmadan tuşun kendisini gönderir
func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _check_keys() -> void:
	for code: Key in [KEY_Q, KEY_L, KEY_R]:
		await _fresh(-200.0)
		player.corruption.set_value(50)
		player.wallet.set_amount(10)
		_key(code, true)
		await _frames(2)
		var soothed := player.state == Player.State.SOOTHE or player.corruption.value < 50
		_check("%s: %s" % [OS.get_keycode_string(code), "yatistirir, parry yok" if code == KEY_R else "parry, yatistirma yok"], parry.is_open() == (code != KEY_R) and soothed == (code == KEY_R), [parry.is_open(), soothed])
		_key(code, false)
		await _wait(0.5)
	player.corruption.set_value(0)
	# A'yı bırakıp aynı parmakla Q: son yöne
	for pause: float in [0.0, 0.1]:
		await _fresh(-200.0)
		player.facing = 1.0
		_press(&"move_left")
		await _wait(0.2)
		_release(&"move_left")
		await _wait(pause)
		_key(KEY_Q, true)
		await _frames(2)
		_key(KEY_Q, false)
		_check("A birakildiktan %d ms sonra Q: sola parry" % int(pause * 1000.0), parry.is_open() and player.facing == -1.0, player.facing)
		await _wait(0.4)


## Kayıt dosyası bu koşunun ayrı klasöründedir (SAFE_MARK). [kayıttaki tuşlar, beklenen tuşlar]
func _check_old_save() -> void:
	for item: Array in [
		["eski kayit: Yatistir Q'da", {"soothe": KEY_Q, "move_right": KEY_D}, {"soothe": KEY_R, "parry": KEY_Q, "move_right": KEY_D}],
		["Yatistir baska tusta", {"soothe": KEY_T}, {"soothe": KEY_T, "parry": KEY_Q}],
		["Karsila tasinmis, Yatistir bilerek Q'da", {"soothe": KEY_Q, "parry": KEY_X}, {"soothe": KEY_Q, "parry": KEY_X}],
		["kullanicinin baska tusu Q'da", {"dash": KEY_Q}, {"dash": KEY_Q, "parry": KEY_Q, "soothe": KEY_R}],
	]:
		Settings.reset_keys()
		var cfg := ConfigFile.new()
		for action: String in item[1]:
			cfg.set_value("input", action, item[1][action])
		cfg.save(GameSettings.PATH)
		var before := FileAccess.get_file_as_string(GameSettings.PATH)
		var opened := GameSettings.new()         # açılış: varsayılanları okur, kaydı yükler
		add_child(opened)
		var right := true
		for action: String in item[2]:
			right = right and opened.primary_key(StringName(action)) == item[2][action]
		_check("%s: dogru yuklenir, dosyaya yazmaz" % item[0], right and FileAccess.get_file_as_string(GameSettings.PATH) == before)
		opened.free()
	Settings.reset_keys()


func _check_window() -> void:
	for item: Array in [[-0.25, false], [-0.18, true], [-0.1, true], [-0.05, true], [0.0, true], [0.05, false]]:
		var met: bool = await _meet(item[0])
		_check("inise gore %d ms: %s" % [int(item[0] * 1000.0), "karsilar" if item[1] else "karsilamaz"], met == item[1] and player.health.hp == (5 if item[1] else 4), player.health.hp)
		await _thaw()


## Pencerenin açık kaldığı kare sayısı
func _open_frames() -> int:
	_press(&"parry")
	var count := 0
	await _until(func() -> bool: return parry.is_open())
	while parry.is_open():
		count += 1
		await _frames(1)
	_release(&"parry")
	return count


func _check_narrowing() -> void:
	await _fresh(-200.0)
	var counts: Array[int] = []
	var waits: Array[int] = []                       # parry'nin beklemesi (kare); vuruşunki hep 6
	var attack_free := true
	for i in 4:
		counts.append(await _open_frames())
		var wait := 0
		while parry._parry_lock > 0.0005:
			attack_free = attack_free and parry.blocks_attack() == (wait < 6)
			if wait == 10:
				await _tap(&"parry")                 # beklemede basmak açmaz, cezayı da sildirmez
				wait += 3
				continue
			wait += 1
			await _frames(1)
		waits.append(wait)
	_check("bosa basinca pencere 200, 100, 60, 60 ms", counts == [12, 6, 4, 4], counts)
	_check("parry beklemesi 100, 300, 450, 450 ms; vurusunki hep 100", waits == [6, 18, 27, 27] and attack_free, [waits, attack_free])
	await _wait(0.5)
	_check("500 ms bekleyince yine 200 ms", await _open_frames() == 12)
	await _fresh(-32.0)
	parry._misses = 2
	parry._since_press = 0.1
	await _until(func() -> bool: return kormos.state == Kormos.State.HOLD and kormos._timer < 0.04)
	_press(&"parry")
	await _until(func() -> bool: return parry.frozen)
	_release(&"parry")
	_check("dar pencerede de karsilar, basari sifirlar", parry._misses == 0 and player.health.hp == 5)
	await _thaw()


func _check_sides() -> void:
	await _fresh(-32.0)
	player.facing = -1.0
	await _until(func() -> bool: return kormos.state == Kormos.State.HOLD and kormos._timer < 0.08)
	_press(&"parry")
	await _until(func() -> bool: return kormos.state == Kormos.State.STUCK or parry.frozen)
	_release(&"parry")
	_check("arkadan gelen vurur", player.health.hp == 4, player.health.hp)
	await _fresh(-32.0)
	player.facing = -1.0
	await _until(func() -> bool: return kormos.state == Kormos.State.HOLD and kormos._timer < 0.08)
	_press(&"move_right")
	_press(&"parry")
	await _until(func() -> bool: return kormos.state == Kormos.State.STUCK or parry.frozen)
	_release_all()
	_release(&"parry")
	_check("yon tusuyla once doner, karsilar", player.health.hp == 5 and player.facing == 1.0, player.health.hp)
	await _thaw()
	await _fresh(-200.0)
	_press(&"jump")
	await _until(func() -> bool: return not player.is_on_floor())
	_press(&"parry")
	await _frames(3)
	_check("havada acilmaz", not parry.is_open() and not parry.blocks_attack())
	_release(&"parry")
	_release(&"jump")
	await _until(player.is_on_floor)


## Bir kez erken basıp düzelten: ilk basıştan 300–400 ms sonraki basış tutar
func _check_second_try() -> void:
	for item: Array in [[-0.4, -0.1], [-0.4, -0.05], [-0.35, -0.02], [-0.5, -0.1], [-0.33, 0.0]]:
		await _fresh(-32.0)
		await _until(func() -> bool: return kormos.state == Kormos.State.RAISE)
		for at: float in item:
			await _until(func() -> bool: return clock - entered[Kormos.State.RAISE] >= IMPACT + at - 0.001)
			await _tap(&"parry")
		await _until(func() -> bool: return kormos.state == Kormos.State.STAGGER or kormos.state == Kormos.State.STUCK or player.health.hp < 5)
		_check("%d ms erken basip %d ms'de duzelten tutar" % [int(-item[0] * 1000.0), int(-item[1] * 1000.0)], kormos.state == Kormos.State.STAGGER and player.health.hp == 5)
		await _thaw()


## İz, balta başın arkasındayken görünmez; karşılanınca hiç görünmez
func _check_trail() -> void:
	for met: bool in [false, true]:
		await _fresh(-32.0)
		await _until(func() -> bool: return kormos.state == Kormos.State.RAISE)
		var early := false
		var seen := false
		while kormos.state != Kormos.State.STUCK and kormos.state != Kormos.State.STAGGER:
			if met and clock - entered[Kormos.State.RAISE] > 0.5:
				_press(&"parry")
			var playing := kormos.visual.axe_trail.is_playing()
			seen = seen or playing
			early = early or (playing and _frame_of(kormos.visual.attack_figure) < kormos.visual.strike_frame)
			await _frames(1)
		_release(&"parry")
		for i in 12:
			seen = seen or (met and kormos.visual.axe_trail.is_playing())
			await _frames(1)
		_check("balta izi: %s" % ("karsilaninca yok" if met else "erken belirmez, inince gorunur"), not early and seen != met, [early, seen])
		await _thaw()


func _choose(index: int) -> void:
	kormos.stats.parry_feel = null if index == HARD else FEELS[index]
	rules = parry.feel_for(kormos)


## Sert his yalnız çarpmanın ağırlığı: zorluğu belirleyen sayılar iki ayarda da aynı
func _check_feels() -> void:
	var same := true
	for value: StringName in [&"windows", &"forgive_time", &"miss_lock", &"parry_locks", &"buffer_time", &"protect_time", &"stagger_time", &"release_time", &"raise_time"]:
		same = same and FEELS[0].get(value) == FEELS[1].get(value)
	_check("pencere, ceza, sersemlik ve serbest kalma iki ayarda ayni", same)
	_key(KEY_F2, true)
	_key(KEY_F2, false)
	await _frames(2)
	_check("F2 bos: his sert kalir", parry.feel_for(kormos) == FEELS[HARD])
	_check("  kosede parry hissi yazmaz", room.find_children("*", "Label", true, false).all(func(label: Label) -> bool: return not label.text.contains("[F2]")))


## Çarpmanın ağırlığını düşmanın verisi seçer; boşsa sert (kullanıcı, 20 Aralık 2026)
func _check_enemy_feel() -> void:
	var normal := FEELS[1 - HARD]
	var hard := FEELS[HARD]
	_check("Kormos'un verisi bos", kormos.stats.parry_feel == null and parry.settings == hard and hard.resource_path.ends_with("player_parry_hard.tres"))
	for item: Array in [["dusman bos: sert", null, hard], ["dusman normal ister: normal", normal, normal], ["dusman sert ister: sert", hard, hard], ["yine bos: sert", null, hard]]:
		var used: Array[ParrySettings] = []
		var on_clash := func(_at: Vector2, _facing: float, its: ParrySettings) -> void: used.append(its)
		parry.clashed.connect(on_clash)
		kormos.stats.parry_feel = item[1]
		await _meet(-0.05)
		var frames := 0
		while parry.frozen:
			frames += 1
			await _frames(1)
		var sounds: Array = (item[2] as ParrySettings).clash_sounds
		_check(item[0], used == [item[2]] and kormos._parry == item[2] and (parry.get_node("Sparks") as ParrySparks)._clashes[-1].feel == item[2] and (parry.get_node("Audio/Clash") as AudioStreamPlayer).stream in sounds and (frames >= 9) == (item[2] == hard), frames)
		parry.clashed.disconnect(on_clash)
	kormos.stats.parry_feel = null
	_choose(HARD)


func _second(x: float, side: float) -> Kormos:
	var other := (load("res://scenes/kormos.tscn") as PackedScene).instantiate() as Kormos
	other.position = Vector2(x, FLOOR_Y)
	room.add_child(other)
	other.facing = side
	return other


## İkincinin baltası ilkinden `delay` saniye sonra iner
func _check_pair_hits() -> void:
	for item: Array in [["onden, ayni anda", 1.0, 0.0, true], ["onden, 50 ms sonra", 1.0, 0.05, true], ["arkadan, 80 ms sonra", -1.0, 0.08, false]]:
		await _fresh(-32.0)
		var other := _second(player.global_position.x + 24.0 * item[1], -item[1])
		await _frames(2)
		for one: Kormos in [kormos, other]:
			one._enter(Kormos.State.IDLE)
			one._cooldown = 0.0
			one._face(signf(player.global_position.x - one.global_position.x))
			one._enter(Kormos.State.RAISE)
		other._timer += item[2]
		await _until(func() -> bool: return kormos.state == Kormos.State.HOLD and kormos._timer < 0.06)
		_press(&"parry")
		await _until(func() -> bool: return parry.frozen)
		_release(&"parry")
		await _wait(0.5)
		_check("cift balta, %s: can tam, %s" % [item[0], "o da sersemler" if item[3] else "korunur"], player.health.hp == 5 and (other.state == Kormos.State.STAGGER) == item[3], [player.health.hp, other.state])
		other.free()


## Duraksamada basılan tuş, duraksama bitince çıkar
func _check_freeze_keys() -> void:
	for action: StringName in [&"attack", &"dash", &"jump", &"move_left", &"parry"]:
		await _meet(-0.05)
		await _frames(2)
		var began := parry.frozen
		_press(action)
		await _frames(2)
		if action != &"move_left":
			_release(action)
		var still := parry.frozen and player.state == Player.State.MOVE and player.is_on_floor()
		await _thaw()
		await _frames(2)
		var out := false
		match action:
			&"attack":
				out = player.state == Player.State.ATTACK
			&"dash":
				out = player.state == Player.State.DASH
			&"jump":
				out = player.velocity.y < 0.0
			&"move_left":
				out = player.velocity.x < -20.0 and player.facing == -1.0
			&"parry":
				out = parry._since_press < 0.1 and parry.is_open()
		_check("duraksamada %s: donuk bekler, 2 karede cikar" % action, began and still and out, [began, still, out])
		_release(action)
		await _wait(0.3)


func _check_miss() -> void:
	await _fresh(-200.0)
	_press(&"move_left")
	await _wait(0.3)
	var speed := player.velocity.x
	_press(&"parry")
	var slowest := INF
	for i in 20:
		await _frames(1)
		slowest = minf(slowest, absf(player.velocity.x))
	_check("basarken yuruyus kesilmez", slowest >= absf(speed) - 0.5, "%.0f / %.0f" % [slowest, speed])
	_release(&"parry")
	_release(&"move_left")
	for item: Array in [[&"dash", 0.05], [&"jump", 0.05], [&"dash", 0.22], [&"jump", 0.22]]:
		await _fresh(-200.0)
		await _wait(0.6)
		_press(&"parry")
		await _wait(item[1])
		_press(item[0])
		await _frames(2)
		_check("%d ms sonra %s hemen cikar" % [int(item[1] * 1000.0), item[0]], player.state == Player.State.DASH if item[0] == &"dash" else player.velocity.y < 0.0)
		_release(item[0])
		_release(&"parry")
		await _wait(0.5)
	for at: float in [0.03, 0.22]:
		await _fresh(-200.0)
		_press(&"parry")
		await _frames(1)
		var began := clock
		await _wait(at)
		await _tap(&"attack")
		await _until(func() -> bool: return player.combat.is_attacking() or clock - began > 1.0)
		_release(&"parry")
		_check("%d ms'de basilan vurus iska bitince cikar" % int(at * 1000.0), absf(clock - began - 0.3) < 0.04, "%.3f" % (clock - began))
		await _wait(0.4)


func _check_cancels() -> void:
	for phase: PlayerCombat.Phase in [PlayerCombat.Phase.STARTUP, PlayerCombat.Phase.ACTIVE, PlayerCombat.Phase.RECOVERY]:
		await _fresh(-200.0)
		_press(&"attack")
		await _until(func() -> bool: return player.combat.phase == phase)
		_release(&"attack")
		_press(&"parry")
		await _frames(2)
		var name: String = PlayerCombat.Phase.keys()[phase]
		if phase == PlayerCombat.Phase.ACTIVE:
			_check("isabet karelerini kesmez", player.combat.phase == phase and not parry.is_open())
			await _until(func() -> bool: return player.combat.phase != phase)
			await _frames(2)
		_check("%s: parry keser" % name, parry.is_open() and not player.combat.is_attacking(), player.combat.phase)
		_release(&"parry")
		await _wait(0.4)
	await _fresh(-200.0)
	await _wait(0.5)
	await _tap(&"dash")
	await _until(func() -> bool: return player.state != Player.State.DASH or player.dash._timer < 0.07)
	_press(&"parry")
	await _until(func() -> bool: return player.state != Player.State.DASH)
	await _frames(2)
	_release(&"parry")
	_check("dash biterken basilan hemen ardindan acilir", parry.is_open())
	await _wait(0.4)


func _check_clash() -> void:
	for gap: float in [-18.0, -32.0, -42.0]:
		await _fresh(-32.0)
		kormos.visual.ash.clear()
		await _until(func() -> bool: return kormos.state == Kormos.State.RAISE)
		player.global_position.x = kormos.global_position.x + gap
		await _until(func() -> bool: return kormos.state == Kormos.State.HOLD and kormos._timer < 0.1)
		_press(&"parry")
		await _frames(3)
		var visual := player.visual
		var name := "ara %d" % int(-gap)
		_check("%s: 2 karede durus" % name, visual.clip.clip_name == &"attack_2_rec" and visual.frame == 2, [visual.clip.clip_name, visual.frame])
		var grounded := false
		while not parry.frozen:
			grounded = grounded or (_shown() == "Attack" and _frame_of(kormos.visual.attack_figure) >= kormos.visual.strike_frame)
			await _frames(1)
		_release(&"parry")
		await _frames(1)
		var pose := kormos.visual
		var at := kormos.global_position.x - player.global_position.x
		_check("  carpma karesi: balta onde, goz sonuk, iz yok", _shown() == "Attack" and _frame_of(pose.attack_figure) == pose.clash_frame and not pose.eyes_lit() and not pose.axe_trail.is_playing() and visual.frame == 2, _shown())
		_check("  balta carpmadan once yerde gorunmez, toprak sicramaz", not grounded and pose.ash._grains.is_empty())
		_check("  silahlar deger", at > 26.0 and at < 34.5, "%.1f" % at)
		var sparks := parry.get_node("Sparks") as ParrySparks
		_check("  kivilcim ve ses ayni anda", sparks.is_playing() and (parry.get_node("Audio/Clash") as AudioStreamPlayer).playing)
		var from := kormos.global_position.x
		var stood := player.global_position.x
		var frames := 1
		var moved := false
		var first_age := sparks._clashes[0].age
		while parry.frozen:
			frames += 1
			moved = moved or _shown() != "Attack" or visual.frame != 2
			await _frames(1)
		_check("  duraksama ayardaki kadar, resim donuk, kivilcim akar", absi(frames - roundi(rules.hitstop * 60.0)) <= 1 and not moved and first_age < 0.05, "%d kare" % frames)
		await _frames(2)
		_check("  sonra darbe", _shown() == "Hurt", _shown())
		var dusty := false
		var ran := false
		var raised := false                          # darbe karelerinde balta göğüs hizasının üstüne çıkmaz, göz ışığı yoktur
		for i in 24:
			dusty = dusty or not pose.ash._grains.is_empty()
			raised = raised or _shown() != "Hurt" or pose.eyes_lit()
			ran = ran or player.visual.clip.clip_name in [&"run", &"run_v3", &"run_start", &"run_stop"]
			await _frames(1)
		_check("  balta bas ustune cikmaz, goz yanmaz", not raised)
		_check("  ayak tozu yalniz sertte", dusty == (rules.push_dust != null))
		_check("  geri kayarken kosu karesi yok", not ran)
		_check("  dusman ve cirak ayardaki kadar kayar", absf(kormos.global_position.x - from - rules.push + 2.2) < 1.2 and absf(stood - player.global_position.x - rules.slide) < 0.5, "%.1f / %.1f" % [kormos.global_position.x - from, stood - player.global_position.x])
		_check("  en acik kare tutulur, sonra bekleme", _frame_of(pose.hurt_figure) == 1 and player.visual.clip.clip_name == &"idle", player.visual.clip.clip_name)


## Sersem düşmana tam kombo ve ağır vuruş: `reaction` sn sonra başlar. held: 3. vuruşun tuşu bırakılmaz, ağır vuruş ondan çıkar;
## değilse yeniden basılır, araya bir vuruş daha girer. Geriye sürelerini yazar
func _riposte(reaction: float, held: bool) -> Dictionary:
	await _meet(-0.05)
	kormos.hp = 20
	await _thaw()
	var began := clock
	await _wait(reaction)
	var gaps: Array[int] = []
	for i in 3:
		if held and i == 2:
			await _until(func() -> bool: return player.combat.in_recovery() or not player.combat.is_attacking())
			_press(&"attack")
			await _until(func() -> bool: return player.combat._index == 2 and player.combat.in_recovery())
		else:
			await _strike()
		gaps.append(int(kormos.global_position.x - player.global_position.x))
	var combo_hp := kormos.hp
	if not held:
		_press(&"attack")
	await _until(func() -> bool: return player.combat.move == PlayerCombat.Move.HEAVY and player.combat.phase == PlayerCombat.Phase.STARTUP)
	var left := 0.0                                  # ağır vuruş değmeden hemen önce sersemlikten kalan
	while player.combat.phase != PlayerCombat.Phase.RECOVERY:
		if player.combat.phase == PlayerCombat.Phase.STARTUP:
			left = kormos._timer if kormos._parry else 0.0
		await _frames(1)
	var result := {"sure": clock - began - player.combat.heavy_step.active, "kombo": 20 - combo_hp, "toplam": 20 - kormos.hp, "sersem": left > 0.0, "kalan": left, "ara": gaps}
	_release(&"attack")
	await _wait(0.5)
	return result


func _check_riposte() -> void:
	for reaction: float in [0.0, 0.05, 0.1, 0.15, 0.25, 0.35]:
		var result := await _riposte(reaction, true)
		_check("%d ms tepkiyle kombo, 3. vurusun tusu birakilmadan agir vurus: sersemlige sigar" % int(reaction * 1000.0), result["kombo"] == 4 and result["toplam"] == 7 and result["sersem"], result)
		result = await _riposte(reaction, false)
		var fits := reaction <= 0.1
		_check("  yeniden basinca araya bir vurus girer: %s" % ("sigar" if fits else "kombo sigar, agir vurus gec kalir"), result["kombo"] == 4 and result["toplam"] == 8 and result["sersem"] == fits, result)
	await _meet(-0.05)
	await _thaw()
	var began := clock
	for i in 3:
		await _strike()
	await _until(func() -> bool: return kormos.state != Kormos.State.STAGGER)
	_check("yedigi vuruslar sersemligi kisaltmaz", absf(clock - began - rules.stagger_time) < 0.04, "%.2f" % (clock - began))
	await _wait(0.1)
	_check("sonra siradan sersemleme yine 300 ms", kormos._parry == null)


# ---------------- Robotlar ----------------

func _measure_robots() -> void:
	print("--- robot, %d hamle ---" % ROBOT_SWINGS)
	for item: Array in [["tam aninda", 0.0], ["50 ms erken", -0.05], ["100 ms erken", -0.1], ["50 ms gec", 0.05]]:
		var met := 0
		for i in ROBOT_SWINGS:
			met += int(await _meet(item[1]))
			await _thaw()
		print("robot %s: %d / %d" % [item[0], met, ROBOT_SWINGS])
	for spread: float in [0.04, 0.07]:
		var met := 0
		for i in ROBOT_SWINGS:
			met += int(await _meet(randfn(-0.08, spread)))
			await _thaw()
		print("robot insan gibi (80 ms erken, sapma %d ms): %d / %d" % [int(spread * 1000.0), met, ROBOT_SWINGS])
	for every: int in [4, 6, 8, 10, 12, 15, 18, 21, 24, 32]:
		var met := 0
		for i in ROBOT_SWINGS * 3:
			met += int(await _mash(every, float(i) / (ROBOT_SWINGS * 3)))
		print("robot surekli basan, %d ms'de bir: %d / %d" % [roundi(every * 1000.0 / 60.0), met, ROBOT_SWINGS * 3])
		if every <= 24:
			_check("  ezen en cok %25", met <= ROBOT_SWINGS * 3 / 4)


## Uzun sürer; "-- ezen 1" ve "-- ezen 2" ayrı koşular olarak aynı anda çalıştırılabilir
func _measure_mashers(counts: Array[int]) -> void:
	for count: int in counts:
		for every: int in [4, 8, 12, 18, 24]:
			var result := await _mash_on(every, count)
			print("robot hic birakmadan ezen, %d Kormos, %d ms'de bir: %d / %d" % [count, roundi(every * 1000.0 / 60.0), result.x, result.x + result.y])
			_check("  ezen en cok %25", result.x <= (result.x + result.y) / 4.0)


## Düzenli aralıkla, hamleye bakmadan basar
func _mash(every: int, share: float) -> bool:
	await _fresh(-32.0)
	kormos._enter(Kormos.State.IDLE)
	kormos._cooldown = 0.5 + share * 1.1
	kormos.visual.stand()
	entered.erase(Kormos.State.STRIKE)
	var frame := 0
	while kormos.state != Kormos.State.STAGGER and kormos.state != Kormos.State.PULL and player.health.hp == 5:
		if frame % every == 0:
			_press(&"parry")
		elif frame % every == 2:
			_release(&"parry")
		frame += 1
		await _frames(1)
	var met := kormos.state == Kormos.State.STAGGER and player.health.hp == 5
	_release(&"parry")
	await _thaw()
	return met


## Başarıdan ve darbeden sonra da ezmeyi sürdürür; (karşılanan, yenen) balta sayısı
func _mash_on(every: int, count: int) -> Vector2i:
	await _fresh(-32.0)
	var tally := [0, 0]
	var on_clash := func(_at: Vector2, _facing: float, _feel: ParrySettings) -> void: tally[0] += 1
	var on_health := func(hp: int, max_hp: int) -> void: tally[1] += int(hp < max_hp)
	parry.clashed.connect(on_clash)
	player.health.changed.connect(on_health)
	var other := _second(SPOT + 26.0, -1.0) if count == 2 else null
	# Baltanın ritmi ezenin ritmine kilitlenirse ölçüm yanıltır: her vuruştan sonra bekleme rastgele uzar
	var vary := func(s: Kormos.State, who: Kormos) -> void:
		if s == Kormos.State.IDLE or s == Kormos.State.WALK:
			who._cooldown += randf() * 0.6
	var first := vary.bind(kormos)
	kormos.state_changed.connect(first)
	if other:
		other.state_changed.connect(vary.bind(other))
	var frame := 0
	var next := 0                                    # insan eli: aralık bir kare oynar, hamleyle kilitlenmez
	while tally[0] + tally[1] < 60 and frame < 600 * FPS:
		if frame == next:
			_press(&"parry")
			next += every + randi_range(-1, 1)
		elif frame == next - 2:
			_release(&"parry")
		if player.health.hp < 3:
			player.health.fill()
		if player.state == Player.State.MOVE:
			player.facing = signf(kormos.global_position.x - player.global_position.x)
		if absf(player.global_position.x - SPOT) > 60.0 and not parry.frozen:   # dövüş basamaklara taşmasın
			var shift := SPOT - player.global_position.x
			for who: Node2D in [player, kormos, other]:
				if who:
					who.global_position.x += shift
		frame += 1
		await _frames(1)
	kormos.state_changed.disconnect(first)
	parry.clashed.disconnect(on_clash)
	player.health.changed.disconnect(on_health)
	_release(&"parry")
	await _thaw()
	if other:
		other.free()
	return Vector2i(tally[0], tally[1])
