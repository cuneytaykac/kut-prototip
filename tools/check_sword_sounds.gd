extends "res://tools/check_chain.gd"
## Kılıç sesleri (pencere açmaz): her ses doğru karede, doğru sayıda; ses anahtarı (hiçbir sahnede durmaz, burada kurulur).
## Sesin güzelliğini ölçmez. İsabet sesinin çeşidi (son vuruş, öldüren, kalkmış balta) ve düşmanın sesi: check_feel.
## Oyunun kendi sesleriyle ve kendi ürettiği dosyalarla sınar, art_src/audio/setler dolu olmasa da çalışır. Ana oyundaki sınama: check_main_game.
## godot --headless --fixed-fps 60 --path . res://tools/check_sword_sounds.tscn   (APPDATA yolunda kut_demo olmalı)

const SETS := "user://ses_sinama"
const LAST_DELAY := 2                ## 33 ms
const COUNTS := {&"savurma": 3, &"isabet": 3, &"hazirlik": 1, &"inis": 2, &"cakis": 2}


## Oyuncudan ve seslerden sonra bakar: hareketin karelerini seslerden bağımsız yazar
class Probe extends Node:
	var player: Player
	var tick := 0
	var strikes: Array[int] = []             ## Kombo ya da hava vuruşunun ilk karesi
	var charges: Array[int] = []             ## Hazırlığın ilk karesi
	var grounded: Array[int] = []            ## Ağır vuruşta kılıcın yere değdiği kare
	var slams: Array[int] = []               ## Aşağı vuruşta ayağın yere değdiği kare
	var _phase := PlayerCombat.Phase.NONE
	var _charging := false
	var _state := Player.State.MOVE

	func _init() -> void:
		process_physics_priority = 2

	func clear() -> void:
		for list: Array[int] in [strikes, charges, grounded, slams]:
			list.clear()

	func _physics_process(_delta: float) -> void:
		tick += 1
		var combat := player.combat
		if combat.phase == PlayerCombat.Phase.STARTUP and _phase != PlayerCombat.Phase.STARTUP and combat.move != PlayerCombat.Move.HEAVY:
			strikes.append(tick)
		if combat.phase == PlayerCombat.Phase.ACTIVE and _phase != PlayerCombat.Phase.ACTIVE and combat.move == PlayerCombat.Move.HEAVY:
			grounded.append(tick)
		if combat.is_charging() and not _charging:
			charges.append(tick)
		if _state == Player.State.PLUNGE and player.state != Player.State.PLUNGE and player.is_on_floor():
			slams.append(tick)
		_phase = combat.phase
		_charging = combat.is_charging()
		_state = player.state


var sounds: SwordSounds
var picker: SwordSoundSwitch
var probe := Probe.new()
var heard: Dictionary[StringName, Array] = {}        ## Ses → {tick, variant, pitch, db}
var hurt_ticks: Array[int] = []                      ## Düşmana hasar işlenen kareler (her düşman ayrı)


func _play() -> void:
	_make_sets()
	await _open_room()
	probe.player = player
	add_child(probe)
	sounds = player.get_node("SwordSounds") as SwordSounds
	_check("odada ses anahtari yok", room.find_children("*", "", true, false).all(func(node: Node) -> bool: return node is not SwordSoundSwitch))
	picker = SwordSoundSwitch.new()
	picker.player = player
	add_child(picker)
	for kind: StringName in SwordSounds.KINDS:
		heard[kind] = []
		sounds.sounds[kind].played.connect(func(variant: int, pitch: float, db: float) -> void:
			heard[kind].append({"tick": probe.tick + 1, "variant": variant, "pitch": pitch, "db": db}))   # sonda bu kareyi birazdan sayar
	for kind: StringName in SwordSounds.STRUCK:
		if kind != SwordSounds.HIT:
			sounds.sounds[kind].played.connect(func(variant: int, pitch: float, db: float) -> void:
				heard[SwordSounds.HIT].append({"tick": probe.tick + 1, "variant": variant, "pitch": pitch, "db": db}))
	player.combat.hit_landed.connect(func(_step: AttackStep) -> void: hurt_ticks.append(probe.tick + 1))
	await _check_key()
	for title: String in [SwordSoundSwitch.GAME, "set_0", SwordSoundSwitch.SILENT]:
		picker.choose(title)
		print("--- %s ---" % picker.text)
		await _check_moves(title != SwordSoundSwitch.SILENT)
	picker.choose("set_0")
	await _check_swing_cases()
	await _check_landing_cut()
	await _check_breaks()
	await _check_late_release()
	await _check_hitstop()
	await _check_helpless()
	await _check_pause()
	_check_volume()
	_check_variety()
	_check_missing()
	_check_main_game()
	_check_real_sets()
	_finish()


func _write(path: String, seconds: float) -> void:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 44100
	var data := PackedByteArray()
	data.resize(int(seconds * 44100.0) * 2)
	wav.data = data
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	wav.save_to_wav(path)


func _make_sets() -> void:
	for title: String in ["set_0", "set_1"]:
		for kind: StringName in COUNTS:
			for i in COUNTS[kind]:
				_write("%s/%s/%s.wav" % [SETS, title, kind if COUNTS[kind] == 1 else "%s_%d" % [kind, i + 1]], 0.48 if kind == &"hazirlik" else 0.4)
	_write(SETS + "/set_2/savurma_1.wav", 0.2)
	DirAccess.make_dir_recursive_absolute(SETS + "/set_3")


func _reset_log() -> void:
	for kind: StringName in heard:
		heard[kind].clear()
	probe.clear()
	hurt_ticks.clear()


func _ticks_of(kind: StringName) -> Array:
	return heard[kind].map(func(entry: Dictionary) -> int: return entry["tick"])


## Beklenen kareler; verilmeyen ses hiç çalmamalı
func _expect(label: String, on: bool, expected: Dictionary) -> void:
	var swings: Array = expected.get(&"savurma", [])
	if swings.size() == 3:                   # 3. vuruşun sesi iki kare geç başlar, 90 ms'lik kalkışa denk gelsin
		expected[&"savurma"] = [swings[0], swings[1], swings[2] + LAST_DELAY]
	for kind: StringName in SwordSounds.KINDS:
		var wanted: Array = expected.get(kind, []) if on else []
		var got := _ticks_of(kind)
		_check("%s: %s %d kez, tam karesinde" % [label, kind, wanted.size()], got == Array(wanted), "beklenen %s, calan %s" % [wanted, got])


func _check_key() -> void:
	_check("oda oyunun sesiyle acilir", picker.text == "Kılıç sesi: oyundaki  [T]" and _loaded() == [5, 6, 1, 2, 2], [picker.text, _loaded()])
	_check("odada tek ses duzeni", room.find_children("*", "", true, false).filter(func(node: Node) -> bool: return node is SwordSounds).size() == 1)
	await _key(KEY_K)
	_check("K artik yalniz dash", picker.current == SwordSoundSwitch.GAME)
	await _idle()
	picker.folder = SETS
	var seen: Array[String] = []
	for i in 6:
		await _key(KEY_T)
		seen.append(picker.text)
	var wanted: Array[String] = ["Kılıç sesi: set_0  [T]", "Kılıç sesi: set_1  [T]", "Kılıç sesi: set_2 (eksik: isabet, hazirlik, inis, cakis)  [T]", "Kılıç sesi: set_3 (boş)  [T]", "Kılıç sesi: sessiz  [T]", "Kılıç sesi: oyundaki  [T]"]
	_check("T: set_0, 1, 2, 3, sessiz, oyundaki", seen == wanted, seen)
	_check("zincir ve agir vurus oyundaki kuralla", player.chain.rules.resource_path == "res://data/player_chain.tres" and player.combat.hold.resource_path == "res://data/player_hold.tres")


func _check_moves(on: bool) -> void:
	# Boşa kombo
	await _fresh()
	_reset_log()
	for i in 3:
		await _strike_once()
	await _idle()
	_check("bosa kombo uc vurus", probe.strikes.size() == 3, probe.strikes)
	_expect("bosa kombo", on, {&"savurma": probe.strikes})
	if on:
		_check_swing_order("bosa kombo")
	# Tuşa bir kez basılıp zincirlenen kombo: vuruşlar araya boş kare girmeden bağlanır
	await _fresh()
	_stand(SPOT + 26.0)
	_stand(SPOT + 30.0)
	_reset_log()
	for i in 12:
		await _tap(&"attack")
		await _frames(3)
		if probe.strikes.size() == 3:
			break
	await _idle()
	var landed: Array[int] = []
	for tick: int in hurt_ticks:
		if tick not in landed:
			landed.append(tick)
	_check("iki dusmana kombo: alti hasar, uc isabet karesi", hurt_ticks.size() == 6 and landed.size() == 3, hurt_ticks)
	_expect("iki dusmana kombo", on, {&"savurma": probe.strikes, &"isabet": landed})
	if on:
		_check_swing_order("iki dusmana kombo")
		_check_hit_level("iki dusmana kombo", [0.0, 0.0, 0.0])
	# Havada
	await _fresh()
	_reset_log()
	_press(&"jump")
	await _wait(0.2)
	await _tap(&"attack")
	_release(&"jump")
	await _until(player.is_on_floor)
	await _idle()
	_expect("havada vurus", on and probe.strikes.size() == 1, {&"savurma": probe.strikes})
	_check("  havada tek vurus", probe.strikes.size() == 1, probe.strikes)
	# Ağır vuruş, boşa ve düşmana
	for enemy: bool in [false, true]:
		await _fresh()
		if enemy:
			_stand(SPOT + 30.0)
		_reset_log()
		await _heavy()
		await _idle()
		var label := "agir vurus dusmana" if enemy else "agir vurus bosa"
		_check("%s: bir hazirlik, bir inis" % label, probe.charges.size() == 1 and probe.grounded.size() == 1, [probe.charges, probe.grounded])
		_check("%s: isabet sayisi" % label, hurt_ticks.size() == (2 if enemy else 0), hurt_ticks)
		_expect(label, on, {&"savurma": probe.strikes, &"hazirlik": probe.charges, &"inis": probe.grounded, &"isabet": hurt_ticks})
		if on and enemy:
			_check_hit_level(label, [0.0, -6.0])
	# Yere çakış, boşa ve düşmana
	for enemy: bool in [false, true]:
		await _fresh()
		if enemy:
			_stand(SPOT + 12.0)
		_reset_log()
		_press(&"jump")
		await _wait(0.25)
		_press(&"move_down")
		await _tap(&"attack")
		_release(&"jump")
		await _until(func() -> bool: return player.state == Player.State.ATTACK)
		_release(&"move_down")
		await _idle()
		var label := "yere cakis dusmana" if enemy else "yere cakis bosa"
		_check("%s: bir cakis" % label, probe.slams.size() == 1 and hurt_ticks.size() == int(enemy), [probe.slams, hurt_ticks])
		_expect(label, on, {&"cakis": probe.slams, &"isabet": hurt_ticks})
		if on and enemy:
			_check_hit_level(label, [-6.0])


## Her isabetin gürlüğü, beklenenin ±1 dB yakınında
func _check_hit_level(label: String, wanted: Array) -> void:
	var levels := heard[&"isabet"].map(func(entry: Dictionary) -> float: return snappedf(entry["db"], 0.01))
	var fits := levels.size() == wanted.size()
	for i in mini(levels.size(), wanted.size()):
		fits = fits and absf(levels[i] - wanted[i]) <= 1.01
	_check("  %s: isabet gurlugu %s dB" % [label, wanted], fits, levels)


## 480 ms'lik hazırlık sesi, kılıç yere değince kısılıp susar: kendi sonuna varmaz
func _check_landing_cut() -> void:
	await _fresh()
	_reset_log()
	_press(&"attack")
	await _until(func() -> bool: return probe.grounded.size() == 1)
	var voice := sounds._charge_voice
	var ringing := voice.playing and sounds._charging == false
	await _until(func() -> bool: return not voice.playing)
	_release(&"attack")
	var after := (probe.tick - probe.grounded[0]) / float(FPS)
	var total := (probe.tick - probe.charges[0]) / float(FPS)
	_check("inis: 480 ms'lik hazirlik inerken kisilir, 0,1 sn icinde susar", ringing and after <= 0.1 and total < 0.48 and is_equal_approx(voice.stream.get_length(), 0.48), "inisten %.3f, baslangictan %.3f sn sonra" % [after, total])


func _check_swing_order(label: String) -> void:
	var order := heard[&"savurma"].map(func(entry: Dictionary) -> String: return _title_of(sounds.sounds[&"savurma"].variants[entry["variant"]]))
	var pitches := heard[&"savurma"].map(func(entry: Dictionary) -> float: return entry["pitch"])
	_check("  %s: savurma_1, 2, 3 sirayla, hicbiri pes degil" % label, order == ["savurma_1", "savurma_2", "savurma_3"] and pitches.min() >= 0.95 and pitches.max() <= 1.05, [order, pitches])


## Sıra dash'le bölünse de vuruşun sırası neyse o ses; sesi başlamadan kesilen 3. vuruş susar; dosyası olmayan vuruş susar
func _check_swing_cases() -> void:
	await _fresh()
	_reset_log()
	await _strike_once()
	await _dash_through()
	await _strike_once()
	await _strike_once()
	await _idle()
	_check_swing_order("dash'le bolunen kombo")
	await _fresh()
	await _strike_once()
	await _strike_once()
	_reset_log()
	await _tap(&"attack")
	await _until(func() -> bool: return probe.strikes.size() == 1)
	player.take_damage(1, player.global_position.x + 10.0)
	await _wait(0.5)
	_check("3. vurus sesi baslamadan darbeyle kesilir: savurma calmaz", heard[&"savurma"].is_empty(), heard[&"savurma"])
	picker.choose("set_2")
	await _fresh()
	_reset_log()
	for i in 3:
		await _strike_once()
	await _idle()
	_check("yalniz savurma_1 varsa 2. ve 3. vurus susar", _ticks_of(&"savurma") == [probe.strikes[0]], heard[&"savurma"])
	picker.choose("set_0")


## Hazırlık bozulunca ses kısılıp durur, iniş çalmaz
func _check_breaks() -> void:
	for how: StringName in [&"birakmak", &"move_left", &"dash", &"parry", &"jump", &"darbe"]:
		await _fresh()
		_reset_log()
		_press(&"attack")
		await _until(player.combat.is_charging)
		await _wait(0.2)
		var voice := sounds._charge_voice
		var full := voice.playing and voice.volume_db > -3.0
		match how:
			&"birakmak":
				_release(&"attack")
			&"darbe":
				player.take_damage(1, player.global_position.x + 10.0)
			_:
				_press(how)
		await _until(func() -> bool: return not player.combat.is_charging())
		var at := probe.tick
		await _until(func() -> bool: return not voice.playing)
		var took := (probe.tick - at) / float(FPS)
		await _wait(0.6)
		_check("hazirlik bozulur (%s): ses 0,1 sn icinde susar, inis calmaz" % how, full and took <= 0.1 and heard[&"hazirlik"].size() == 1 and heard[&"inis"].is_empty(), "%.3f sn" % took)


## Kombo tuşunu geç bırakan: hazırlık bir an başlar, sesi duyulmayacak kadar alçak kalır
func _check_late_release() -> void:
	for late: float in [0.034, 0.05, 0.067]:
		await _fresh()
		_reset_log()
		_press(&"attack")
		await _until(player.combat.is_charging)
		var voice := sounds._charge_voice
		var loudest := -100.0
		var from := probe.tick
		while voice.playing:
			if probe.tick - from >= roundi(late * FPS):
				_release(&"attack")
			loudest = maxf(loudest, voice.volume_db)
			await _frames(1)
		var below := linear_to_db(sounds._charge_level) - loudest
		_check("tus vurustan %d ms sonra birakilir: hazirlik tam gurlugunden en az 6 dB alcak" % roundi(late * 1000.0), below >= 6.0, "%.1f dB" % below)


## Duraksama ses kanalına dokunmaz; kısılma da duraksamada uzamaz
func _check_hitstop() -> void:
	await _fresh()
	_stand(SPOT + 26.0)
	_reset_log()
	_press(&"attack")
	await _until(func() -> bool: return heard[&"isabet"].size() == 1)
	_release(&"attack")
	await _frames(1)
	var slowed := Engine.time_scale
	var playing := sounds.sounds[&"isabet"].get_children().any(func(voice: AudioStreamPlayer) -> bool: return voice.playing and not voice.stream_paused and voice.pitch_scale > 0.9)
	_check("isabet duraksamasinda ses surer, perdesi degismez", slowed < 0.2 and playing, slowed)
	await _fresh()
	_press(&"attack")
	await _until(player.combat.is_charging)
	await _wait(0.2)
	_release(&"attack")
	await _until(func() -> bool: return not player.combat.is_charging())
	Engine.time_scale = 0.05
	var frames := 0
	while sounds._charge_voice.playing and frames < 60:
		await get_tree().process_frame
		frames += 1
	Engine.time_scale = 1.0
	_check("duraksamada da kisilir", frames <= 6, "%d kare" % frames)


func _check_variety() -> void:
	for kind: StringName in [&"savurma", &"isabet", &"inis"]:
		heard[kind].clear()
		for i in 200:
			sounds.sounds[kind].play()
		var list: Array = heard[kind]
		var repeats := 0
		var used := {}
		var low := 9.0
		var high := 0.0
		var quiet := 99.0
		var loud := -99.0
		for i in list.size():
			repeats += int(i > 0 and list[i]["variant"] == list[i - 1]["variant"])
			used[list[i]["variant"]] = true
			low = minf(low, list[i]["pitch"])
			high = maxf(high, list[i]["pitch"])
			quiet = minf(quiet, list[i]["db"])
			loud = maxf(loud, list[i]["db"])
		_check("%s 200 kez: art arda ayni cesit yok, hepsi kullanilir" % kind, repeats == 0 and used.size() == COUNTS[kind], [repeats, used.size()])
		var spread := 0.015 if kind == &"isabet" else 0.05
		_check("  perde ±%%%.1f, gurluk ±1 dB icinde oynar" % (spread * 100.0), low >= 1.0 - spread and high <= 1.0 + spread and high - low > spread and quiet >= -1.0 and loud <= 1.0 and loud - quiet > 1.0, "%.3f-%.3f, %.1f/%.1f dB" % [low, high, quiet, loud])
	picker.choose(SwordSoundSwitch.SILENT)


func _check_missing() -> void:
	picker.choose("set_9")
	_check("olmayan takim: bos, hata yok", picker.text == "Kılıç sesi: set_9 (boş)  [T]", picker.text)
	picker.folder = "user://olmayan_klasor"
	_check("olmayan ana klasor: yalniz oyundaki ve sessiz", picker.set_names() == PackedStringArray(["oyundaki", "sessiz"]), picker.set_names())
	picker.folder = SETS
	_write(SETS + "/set_4/isabet_1.wav", 0.2)
	picker.choose("set_4")
	_check("oyun acikken gelen takim gorulur", "set_4" in picker.set_names() and sounds.sounds[&"isabet"].variants.size() == 1, picker.text)
	DirAccess.remove_absolute(SETS + "/set_4/isabet_1.wav")
	DirAccess.remove_absolute(SETS + "/set_4")
	picker.choose(SwordSoundSwitch.SILENT)


func _title_of(stream: AudioStream) -> String:
	return stream.resource_name if stream.resource_name else stream.resource_path.get_file().get_basename()


func _loaded() -> Array:
	return SwordSounds.KINDS.map(func(kind: StringName) -> int: return sounds.sounds[kind].variants.size())


## Süren her ses döngüsüzdür, kendi sonunda biter: başsız kipte oyun sesten hızlı aktığı için kuyruklar burada beklenmez
func _ringing() -> bool:
	return sounds.find_children("*", "AudioStreamPlayer", true, false).any(func(voice: AudioStreamPlayer) -> bool: return voice.playing and not voice.stream_paused)


## Sersemken ve ölüyken basılı tutulan tuş hazırlık sesi çıkarmaz; ölümde süren ses kesilir
func _check_helpless() -> void:
	await _fresh()
	_reset_log()
	player.take_damage(1, player.global_position.x + 10.0)
	_press(&"attack")
	await _until(func() -> bool: return player.state != Player.State.HURT)
	_check("sersemken basili tus: hazirlik sesi yok", heard[&"hazirlik"].is_empty(), heard[&"hazirlik"].size())
	await _fresh()
	_press(&"attack")
	await _until(player.combat.is_charging)
	await _wait(0.2)
	_reset_log()
	player.take_damage(player.health.hp, player.global_position.x + 10.0)
	await _wait(0.1)
	var quiet := not sounds._charge_voice.playing
	_release(&"attack")
	await _frames(2)
	_press(&"attack")
	await _wait(0.8)
	_check("olurken: hazirlik 0,1 sn icinde susar, basili tus yenisini baslatmaz", player.state == Player.State.DEAD and quiet and not sounds._charge_voice.playing and heard[&"hazirlik"].is_empty(), [quiet, heard[&"hazirlik"].size()])
	_release(&"attack")
	await _until(func() -> bool: return player.state == Player.State.MOVE)


## Duraklatınca ses durur; duraklatmada bırakılan tuşun sesi dönüşte susar
func _check_pause() -> void:
	await _fresh()
	_reset_log()
	_press(&"attack")
	await _until(player.combat.is_charging)
	await _wait(0.2)
	var before := _ringing()
	get_tree().paused = true
	await get_tree().process_frame
	var held := not _ringing()
	_release(&"attack")
	for i in 30:
		await get_tree().process_frame
	held = held and not _ringing()
	get_tree().paused = false
	await _wait(0.1)
	var quiet := not sounds._charge_voice.playing
	_check("duraklatmada ses durur, donuste asili kalmaz", before and held and quiet and heard[&"inis"].is_empty() and heard[&"hazirlik"].size() == 1, [before, held, quiet])


## Ayarlardaki Efektler düğmesi
func _check_volume() -> void:
	var bus := AudioServer.get_bus_index("SFX")
	var voices := sounds.find_children("*", "AudioStreamPlayer", true, false)
	var treads := sounds.player.get_node(^"StepSounds").find_children("*", "AudioStreamPlayer", true, false)
	_check("butun kanallar Efektler hattinda (kilic 36, adim 6)", bus > 0 and voices.size() == 36 and treads.size() == 6 and (voices + treads).all(func(voice: AudioStreamPlayer) -> bool: return voice.bus == &"SFX"), [voices.size(), treads.size()])
	var old: float = Settings.volumes["SFX"]
	Settings.set_volume("SFX", 0.3)
	var low := AudioServer.get_bus_volume_db(bus)
	Settings.set_volume("SFX", 0.0)
	var muted := AudioServer.is_bus_mute(bus)
	Settings.set_volume("SFX", old)
	_check("Efektler dugmesi kisar, 0'da kapatir", is_equal_approx(low, linear_to_db(0.3)) and muted and not AudioServer.is_bus_mute(bus), [low, muted])


## Seçilen sesler oyuncunun ayar dosyasında, assets altında
func _check_main_game() -> void:
	var scene := (load("res://scenes/player.tscn") as PackedScene).instantiate()
	var found := scene.find_children("*", "", true, false).filter(func(node: Node) -> bool: return node is SwordSounds)
	_check("oyuncuda tek kilic sesi duzeni", found.size() == 1, found.size())
	var streams := (found[0] as SwordSounds).rules.streams()
	var paths: Array[String] = []
	for kind: StringName in streams:
		for stream: AudioStreamWAV in streams[kind]:
			paths.append(stream.resource_path)
			_check("  %s: assets'te, sikistirmasiz, dongusuz" % _title_of(stream), stream.resource_path.get_base_dir() in ["res://assets/audio/sword", "res://assets/audio/fight"] and _title_of(stream).begins_with(kind)
					and stream.format == AudioStreamWAV.FORMAT_16_BITS and stream.loop_mode == AudioStreamWAV.LOOP_DISABLED, stream.resource_path)
	_check("on iki turde otuz dokuz ayri ses (adim ayri: StepSounds)", streams.size() == 12 and paths.size() == 39 and paths.all(func(path: String) -> bool: return paths.count(path) == 1), paths.size())
	var treads := scene.find_children("*", "", true, false).filter(func(node: Node) -> bool: return node is StepSounds)
	_check("oyuncuda tek adim sesi duzeni", treads.size() == 1, treads.size())
	var steps: Array[String] = []
	var in_game := (treads[0] as StepSounds).rules.sets
	_check("adim: oyunda tek takim (D), onunla acilir", in_game.map(func(one: StepSet) -> String: return one.title) == ["D"] and (treads[0] as StepSounds).rules.choice == 0, in_game.size())
	# Oyundan kalkan takımlar (bugünkü, A, B, C) çalmaz ama diskte durur: onlar da aynı sıkılıkta
	var shelved: Array[StepSet] = []
	for path: String in ["res://data/steps/step_today.tres", "res://data/steps/step_a.tres", "res://data/steps/step_b.tres", "res://data/steps/step_c.tres"]:
		shelved.append(load(path) as StepSet)
	_check("adim: oyundan kalkan dort takim diskte, oyunun listesinde yok", shelved.size() == 4 and shelved.all(func(one: StepSet) -> bool: return one != null and one not in in_game), shelved.size())
	for one: StepSet in in_game + shelved:
		for stream: AudioStreamWAV in one.earth + one.wood:
			steps.append(stream.resource_path)
			_check("  adim %s, %s: assets'te, sikistirmasiz, dongusuz" % [one.title, _title_of(stream)], stream.resource_path.get_base_dir() in ["res://assets/audio/fight", "res://assets/audio/steps/adim_%s" % one.title.to_lower()] and _title_of(stream).begins_with("adim")
					and stream.format == AudioStreamWAV.FORMAT_16_BITS and stream.loop_mode == AudioStreamWAV.LOOP_DISABLED, stream.resource_path)
	_check("adim: bes takimda elli iki ayri ses (oyunda 12, diskte 40)", steps.size() == 52 and steps.all(func(path: String) -> bool: return steps.count(path) == 1), steps.size())
	scene.free()


## Bilgi: gerçek takımların durumu; eksik olması hata değildir
func _check_real_sets() -> void:
	picker.folder = "res://art_src/audio/setler"
	for title: String in picker.set_names():
		picker.choose(title)
		print("bilgi  %s  %s" % [picker.text, SwordSounds.KINDS.map(func(kind: StringName) -> int: return sounds.sounds[kind].variants.size())])
	picker.choose(SwordSoundSwitch.SILENT)
