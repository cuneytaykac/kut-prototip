extends Node
## Ana oyunu menüden başlatıp karakterle baştan sona yürütür (pencere açmaz).
## Kullanıcının kaydına yazmasın diye AYRI bir kullanıcı klasörüyle çalıştırılır (APPDATA başka yere gösterilir);
## kayıt dosyası bulursa hiçbir şeye dokunmadan çıkar.
## godot --headless --fixed-fps 60 --path . res://tools/check_main_game.tscn [-- önizleme.png]

const Snapshot := preload("res://tools/player_snapshot.gd")
const SwordCheck := preload("res://tools/check_sword_sounds.gd")
const ZOOM := 4                          ## 1080p ekrandaki gerçek boy
const VIEW := Vector2(320, 180)          ## Önizlemede görünen alan (birim)
const COLUMNS := 2

class Late extends Node:
	signal done
	func _process(_delta: float) -> void:
		done.emit()

var game: GameWorld
var player: Player
var late := Late.new()
var panels: Array[Image] = []
var seen: Dictionary[StringName, bool] = {}
var failed := 0
var passed := 0


func _ready() -> void:
	if FileAccess.file_exists(Meta.PATH):
		print("DURDU: burada bir kayıt var (", OS.get_user_data_dir(), "). Ayrı kullanıcı klasörüyle çalıştır.")
		get_tree().quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	seed(7)
	late.process_priority = 1000
	late.process_mode = Node.PROCESS_MODE_ALWAYS
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().root.add_child(late)
	reparent(get_tree().root)           # sahne değişince betik silinmesin
	get_tree().current_scene = null
	await _start_from_menu("ilk giris")
	await _check_dialog()
	_check_look()
	await _check_moves()
	await _check_chain_and_hold()
	await _check_rebind()
	await _check_room_exit()
	_check_placement()
	await _check_blocked()
	await _check_sword_sounds()
	await _check_fight()
	await _check_hurt()
	await _check_parry()
	await _check_shade()
	await _check_paused_parry()
	await _check_detour()
	_check_boar_places()
	await _check_draw_order()
	await _check_boars()
	await _check_fire_damga()
	await _check_fire_combo()
	await _check_soothe()
	await _check_death()
	await _check_hearth()
	await _check_all_rooms()
	await _check_menu_and_back()
	var args := OS.get_cmdline_user_args()
	if args:
		_save_preview(args[0])
	print("gorulen hareketler: ", seen.keys())
	print("SONUC: %d gecti, %d kaldi" % [passed, failed])
	get_tree().quit(1 if failed else 0)


# ---------------- Yardımcılar ----------------

func _check(label: String, ok: bool, value: Variant = "") -> void:
	passed += int(ok)
	failed += int(not ok)
	print("%s  %s  %s" % ["ok   " if ok else "KALDI", label, value])


func _frames(count: int) -> void:
	for i in count:
		await late.done
		if is_instance_valid(player) and player.visual:
			seen[player.visual.clip.clip_name] = true


func _until(condition: Callable, limit: int) -> bool:
	for i in limit:
		if condition.call():
			return true
		await _frames(1)
	return condition.call()


func _release() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_down", &"jump", &"dash", &"attack", &"soothe"]:
		Input.action_release(action)


func _tap(action: StringName, frames: int = 2) -> void:
	Input.action_press(action)
	await _frames(frames)
	Input.action_release(action)


func _key(code: Key) -> void:
	for down: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await _frames(2)


func _clip() -> StringName:
	return player.visual.clip.clip_name


func _overlay() -> float:
	var value: Variant = ((player.visual.get_node("Body") as Sprite2D).material as ShaderMaterial).get_shader_parameter(&"overlay_amount")
	return 0.0 if value == null else value


func _effects() -> PlayerEffects:
	return player.get_node("Effects") as PlayerEffects


func _enemies() -> Array[Enemy]:
	var alive: Array[Enemy] = []
	for item: Variant in game._room_enemies:
		if is_instance_valid(item) and not (item as Enemy).dead:
			alive.append(item as Enemy)
	return alive


func _kormos() -> Kormos:
	for enemy: Enemy in _enemies():
		if enemy is Kormos:
			return enemy as Kormos
	return null


func _go_to_room(index: int) -> void:
	while game.current_index != index:
		game._go_next()
		await _frames(5)
	await _until(func() -> bool: return not get_tree().paused, 5)
	await _frames(30)


## Diyalog ve seçim ekranlarını tuşla geçer
func _skip_menus() -> void:
	for i in 60:
		if not get_tree().paused:
			return
		await _key(KEY_ENTER)
		await _frames(4)


# ---------------- Adımlar ----------------

func _start_from_menu(label: String) -> void:
	if get_tree().current_scene == null:
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	await _until(func() -> bool: return get_tree().current_scene is MainMenu, 30)
	(get_tree().current_scene as MainMenu).game_scene = "res://scenes/game.tscn"   # menü Kül Bozkırı'nı açar; bu denetim eski bölümündür
	await _key(KEY_ENTER)
	await _until(func() -> bool: return get_tree().current_scene is GameWorld, 60)
	game = get_tree().current_scene as GameWorld
	_check("%s: menuden oyuna girilir" % label, game != null)
	player = game.player
	await _frames(5)
	_check("%s: karakter gorunur, kutu gizli" % label, player.visual != null and player.visual.is_visible_in_tree()
			and not player._body.visible and not player._eye.visible)


func _check_dialog() -> void:
	_check("acilis diyalogu oyunu durdurur, karakter ekranda kalir", get_tree().paused and player.visible)
	await _skip_menus()
	_check("diyalog kapaninca oyun surer", not get_tree().paused)
	await _frames(30)


## Boy, ayak ve kutuların görsele göre yeri (birim)
func _check_look() -> void:
	var used := Snapshot.body_image(player).get_used_rect()
	@warning_ignore("integer_division")
	var foot := Snapshot.CANVAS / 2
	var scale := player.visual.global_scale.y * player.visual.pixel_scale
	var height := used.size.y * scale
	var sole := (used.end.y - foot) * scale
	_check("boy: 1080p ekranda ~147 piksel (beklemede nefesle 148-152)", absf(height * 4.0 - 149.5) < 3.0, "%.1f birim, %.0f piksel" % [height, height * 4.0])
	_check("ayak tabani zeminde", absf(sole) <= 0.5, "%.2f birim" % sole)
	_check("kamera yaklastirilmamis, oda olcegi 1", player.camera.zoom == Vector2.ONE and game._level_root.global_scale == Vector2.ONE)
	print("       duran karakter x %.1f..%.1f, y %.1f..%.1f; govde kutusu 14x30, hasar kutusu 12x28" % [(used.position.x - foot) * scale,
			(used.end.x - foot) * scale, (used.position.y - foot) * scale, sole])
	_snap()


## Koşarken her basışta ayağın dünyada gezindiği yol (ekran pikseli): tablodan ve gölgelendiriciye giden kaymadan
func _foot_slips(ticks: int) -> Array[float]:
	var visual := player.visual
	var spans: Array[float] = []
	var step: Array[float] = []
	for i in ticks:
		await late.done
		var plant := visual.plant
		if plant == null or visual.clip.clip_name != plant.clip or not plant.is_down(plant.clip, visual.frame):
			if step.size() > 2:
				spans.append(snappedf((float(step.max()) - float(step.min())) * ZOOM, 0.01))
			step.clear()
			continue
		var shift: float = visual._material.get_shader_parameter(&"foot_shift")
		step.append(player.global_position.x + plant.x_of(plant.clip, visual.frame) + shift * visual.pixel_scale)
	return spans


func _check_moves() -> void:
	_check("dururken bekleme", _clip() == &"idle", _clip())
	Input.action_press(&"move_right")
	await _frames(25)
	_check("kosu", _clip() == &"run_v3" and player.visual.plant.resource_path == "res://data/player_run_plant.tres", _clip())
	var slips := await _foot_slips(40)
	_check("  basan ayak yerinde: en cok 1 ekran pikseli", slips.size() >= 2 and slips.max() <= 1.0, slips)
	_check("kosunun ince tozu", (player.get_node(^"GroundDust") as GroundDust).crumbs.count() > 0 and _effects().dust._grains.is_empty())
	await _tap(&"jump", 12)
	_check("kosarken ziplama", _clip() == &"jump_rise", _clip())
	Input.action_release(&"move_right")
	await _until(func() -> bool: return _clip() == &"jump_fall", 60)
	_check("dusme", _clip() == &"jump_fall", _clip())
	await _frames(60)
	await _tap(&"jump", 25)                          # yerinde tam zıplama (basamağa kısa düşüşte çömelme yok)
	await _until(func() -> bool: return _clip() == &"jump_land", 60)
	_check("inis ve tozu", _clip() == &"jump_land" and _effects().dust._grains.size() > 0, _clip())
	await _frames(40)
	_tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH, 10)
	await _frames(5)
	_check("dash durusu, cizgileri", _clip() == &"dash" and _effects().speed_lines.is_playing(), _clip())
	await _frames(60)
	Input.action_press(&"attack")
	await _until(func() -> bool: return _clip() == &"heavy_windup", 40)
	var charged := _clip() == &"heavy_windup"
	await _until(func() -> bool: return _clip() == &"heavy" and player.combat.phase == PlayerCombat.Phase.ACTIVE, 40)
	Input.action_release(&"attack")
	_check("basili tutunca agir vurus ve izi", charged and _clip() == &"heavy" and _effects().trail._index == PlayerEffects.HEAVY_ARC, _clip())
	await _frames(60)
	await _tap(&"jump", 14)
	await _tap(&"attack", 3)
	_check("havada vurus", _clip() == &"air_attack", _clip())
	await _frames(60)
	await _tap(&"jump", 18)
	Input.action_press(&"move_down")
	await _tap(&"attack", 3)
	Input.action_release(&"move_down")
	_check("asagi vurus", _clip() == &"plunge" and player.state == Player.State.PLUNGE, _clip())
	await _until(player.is_on_floor, 60)
	await _frames(1)
	_check("yere carpis ve tozu", _clip() == &"plunge_land" and _effects().dust._grains.size() > 0, _clip())
	await _frames(60)


## Ana oyunda açık iki kural: dash kombonun sırasını silmez; ağır vuruş ilk vuruş bitince toplanır, yürürken koşu sürer
func _check_chain_and_hold() -> void:
	var combat := player.combat
	player.place_at(Vector2(90, 238))
	player.facing = 1.0
	await _frames(20)
	for i in 2:
		_tap(&"attack")
		await _until(func() -> bool: return combat.is_attacking() and combat._index == i, 20)
		await _until(func() -> bool: return combat.in_recovery(), 20)
	_tap(&"dash")
	await _until(func() -> bool: return player.state == Player.State.DASH, 10)
	await _frames(4)
	_tap(&"attack")
	await _until(func() -> bool: return player.state == Player.State.ATTACK, 20)
	_check("zincir ana oyunda acik: iki vurus, dash, siradaki 3. vurus", combat.move == PlayerCombat.Move.COMBO and combat._index == 2, combat._index + 1)
	await _frames(60)
	player.place_at(Vector2(60, 238))
	await _frames(20)
	Input.action_press(&"move_right")
	await _frames(5)
	Input.action_press(&"attack")
	await _until(func() -> bool: return combat.is_attacking(), 10)
	await _until(func() -> bool: return not combat.is_attacking(), 40)
	var waited := 0
	var shown := {}
	while not combat.is_attacking() and waited < 40:
		await _frames(1)
		waited += 1
		if not combat.is_attacking():
			shown[_clip()] = shown.get(_clip(), 0) + 1
	_release()
	_check("yeni agir vurus ana oyunda: ilk vurus bittikten ~350 ms sonra", combat.move == PlayerCombat.Move.HEAVY and absf(waited / 60.0 - 0.35) <= 0.035, waited)
	_check("  yururken kosu surer, durus yalniz sonda", shown.get(&"run_v3", 0) >= 12 and shown.get(&"heavy_windup", 0) in [2, 3, 4], shown)
	await _frames(60)


## Ayarlar ekranındaki "Aşağı" satırı: yeni tuş çalışır, eskisi bırakılır, varsayılana dönülür
func _check_rebind() -> void:
	var panel := SettingsPanel.new()
	panel.tab = SettingsPanel.TABS.find("Kontroller")
	panel.visible = false                            # başsız kipte tuş adı okunamaz, çizmesin
	game.add_child(panel)
	var rows := panel._rows()
	var index := -1
	for i in rows.size():
		if rows[i].id == &"move_down":
			index = i
	_check("ayarlarda Asagi satiri var", index >= 0 and Settings.primary_key(&"move_down") == KEY_S, index)
	_check("satirlar ipucu yazisina binmez", SettingsPanel.ROW_Y + (rows.size() - 1) * panel._row_height(rows.size()) <= 226.0, rows.size())
	panel._activate(rows[index])
	await _key(KEY_X)
	_check("Asagi yeni tusa atanir", Settings.primary_key(&"move_down") == KEY_X and panel._capturing == &"")
	panel.queue_free()
	await _frames(30)
	_check("yeni tusla asagi vurus", await _plunges_with(KEY_X))
	_check("eski tus artik asagi degil", not await _plunges_with(KEY_S))
	_check("ok tusu yedek kalir", await _plunges_with(KEY_DOWN))
	Settings.reset_keys()
	_check("varsayilana donulur", await _plunges_with(KEY_S))


func _plunges_with(code: Key) -> bool:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	await _tap(&"jump", 18)
	Input.parse_input_event(event)
	await _tap(&"attack", 3)
	var plunged := player.state == Player.State.PLUNGE
	event = event.duplicate() as InputEventKey
	event.pressed = false
	Input.parse_input_event(event)
	await _frames(70)
	return plunged


## Koşarak çıkışa girer: yeni odada eski efekt ya da sahte "duruş" tozu kalmamalı
func _check_room_exit() -> void:
	var exit: RoomExit = null
	for node: Node in game._level_root.get_children():
		if node is RoomExit:
			exit = node as RoomExit
	var before := game.current_index
	player.global_position = exit.global_position + Vector2(-70, 0)
	await _frames(10)
	Input.action_press(&"move_right")
	await _until(func() -> bool: return game.current_index != before, 120)
	Input.action_release(&"move_right")
	_check("cikistan sonraki odaya gecilir", game.current_index != before, game.loader.level_id(game.current_index))
	var leftovers := 0
	for i in 12:
		leftovers += _effects().dust._grains.size() + (player.get_node(^"GroundDust") as GroundDust).crumbs.count() + int(_effects().speed_lines.is_playing()) + int(_effects().trail.is_playing())
		await _frames(1)
	_check("yeni odada eski oda efekti ya da sahte toz yok", leftovers == 0, leftovers)
	_check("yeni odada karakter cizilir", player.visual.is_visible_in_tree() and game.get_child(0) == game._level_root)
	await _frames(20)


## Kılıcın beş sesi ana oyunda: sonda oyuncunun hareketini seslerden bağımsız yazar, sesler o karelerde birer kez çalmalı
func _check_sword_sounds() -> void:
	await _until(func() -> bool: return _kormos() != null, 5)
	var kormos := _kormos()
	var kept := [kormos.max_hp, kormos.hp, player.global_position]
	kormos.max_hp = 999
	kormos.hp = 999
	kormos.set_physics_process(false)                # yalnız ses sınanır
	player.place_at(kormos.global_position + Vector2(-24.0, 0.0))
	player.facing = 1.0
	await _frames(30)
	var sounds := player.get_node("SwordSounds") as SwordSounds
	var probe := SwordCheck.Probe.new()
	probe.player = player
	add_child(probe)
	var heard: Dictionary[StringName, Array] = {}
	var hits: Array[int] = []
	var note := func(_variant: int, _pitch: float, _db: float, kind: StringName) -> void: heard[kind].append(probe.tick + 1)
	var note_hit := func(_step: AttackStep) -> void:
		if player.combat.is_first_target():          # aynı savuruşta ikinci düşman yeni ses çıkarmaz
			hits.append(probe.tick + 1)
	for kind: StringName in SwordSounds.KINDS:
		heard[kind] = []
		sounds.sounds[kind].played.connect(note.bind(kind))
	for kind: StringName in SwordSounds.STRUCK.slice(1):       # onlar da isabettir
		sounds.sounds[kind].played.connect(note.bind(SwordSounds.HIT))
	var others: Dictionary[StringName, Array] = {}
	var note_other := func(_variant: int, _pitch: float, _db: float, kind: StringName) -> void: others[kind].append(probe.tick + 1)
	for kind: StringName in SwordSounds.EXTRAS:
		others[kind] = []
		sounds.sounds[kind].played.connect(note_other.bind(kind))
	player.combat.hit_landed.connect(note_hit)
	for i in 3:                                      # kombo
		_tap(&"attack")
		await _until(func() -> bool: return probe.strikes.size() == i + 1, 20)
		await _until(func() -> bool: return player.combat.in_recovery(), 40)
	await _frames(40)
	Input.action_press(&"attack")                    # ilk vuruş, sonra ağır vuruş
	await _until(func() -> bool: return probe.grounded.size() == 1, 90)
	Input.action_release(&"attack")
	await _frames(50)
	Input.action_press(&"jump")
	await _frames(15)
	Input.action_press(&"move_down")
	_tap(&"attack")
	await _until(func() -> bool: return probe.slams.size() == 1, 60)
	_release()
	await _frames(40)
	var swings := probe.strikes.duplicate()
	if swings.size() > 2:
		swings[2] += 2                               # 3. vuruşun sesi 33 ms geç başlar
	var wanted := {SwordSounds.SWING: swings, SwordSounds.HIT: hits, SwordSounds.CHARGE: probe.charges, SwordSounds.LANDING: probe.grounded, SwordSounds.SLAM: probe.slams}
	var counts := {SwordSounds.SWING: 4, SwordSounds.HIT: 6, SwordSounds.CHARGE: 1, SwordSounds.LANDING: 1, SwordSounds.SLAM: 1}
	for kind: StringName in SwordSounds.KINDS:
		_check("kilic sesi %s: %d kez, tam karesinde" % [kind, counts[kind]], heard[kind].size() == counts[kind] and heard[kind] == Array(wanted[kind]), [heard[kind], wanted[kind]])
		sounds.sounds[kind].played.disconnect(note.bind(kind))
	player.combat.hit_landed.disconnect(note_hit)
	_check("  komboyu bitiren vurusun sesi ayri, Kormos'un sesi her isabette", others[SwordSounds.FINISH] == [hits[2]] and others[SwordSounds.BONE] == hits, others)
	_check("  olen, kalkmis balta, domuz ve sicrayis sesi yok", [SwordSounds.KILL, SwordSounds.HELD, SwordSounds.HIDE, SwordSounds.LEAP].all(func(kind: StringName) -> bool: return others[kind].is_empty()), others)
	others[SwordSounds.DASH].clear()
	_tap(&"dash")
	await _frames(20)
	_check("dash'in sesi ana oyunda da: bir kez", others[SwordSounds.DASH].size() == 1, others[SwordSounds.DASH])
	for kind: StringName in SwordSounds.EXTRAS:
		sounds.sounds[kind].played.disconnect(note_other.bind(kind))
	for kind: StringName in SwordSounds.STRUCK.slice(1):
		sounds.sounds[kind].played.disconnect(note.bind(SwordSounds.HIT))
	Input.action_press(&"attack")                    # hazırlık sürerken duraklatma
	await _until(player.combat.is_charging, 40)
	await _frames(12)
	var voice := sounds._charge_voice
	var rang := voice.playing
	await _key(KEY_ESCAPE)
	var held := get_tree().paused and voice.stream_paused
	Input.action_release(&"attack")
	await _key(KEY_ESCAPE)
	await _frames(8)
	_check("duraklatinca hazirlik sesi durur, donuste susar", rang and held and not get_tree().paused and not voice.playing, [rang, held, voice.playing])
	_check("test odasinin ses anahtari ana oyunda yok", game.find_children("*", "", true, false).all(func(node: Node) -> bool: return node is not SwordSoundSwitch))
	probe.queue_free()
	kormos.max_hp = kept[0]
	kormos.hp = kept[1]
	kormos.set_physics_process(true)
	player.place_at(kept[2])
	await _frames(20)


func _check_fight() -> void:
	await _until(func() -> bool: return _kormos() != null, 5)
	var kormos := _kormos()
	var id := kormos.entity_iid
	var landed := [0]
	var count := func(_step: AttackStep) -> void: landed[0] += 1
	player.combat.hit_landed.connect(count)
	var trails := {}
	var snapped := false
	for frame in 600:
		if not is_instance_valid(kormos) or kormos.dead:
			break
		player._iframe_timer = 0.05                 # dövüş sınaması hasarla bölünmesin
		var gap := kormos.global_position.x - player.global_position.x
		if absf(gap) > 26.0 and player.state == Player.State.MOVE:
			player.global_position.x = kormos.global_position.x - 22.0 * signf(gap)
			player.facing = signf(gap)
		if frame % 10 == 0:
			_tap(&"attack")
		if _effects().trail.is_playing():
			trails[_effects().trail._index] = true
			if _effects().trail._index > 0 and landed[0] > 0 and not snapped and absf(kormos.global_position.x - player.global_position.x) < 60.0:
				snapped = true
				player.visible = true
				_snap()
		await _frames(1)
	_release()
	player.combat.hit_landed.disconnect(count)
	_check("Kormos kombo ile oldurulur", game.killed_iids.has(id), "%d isabet" % landed[0])
	_check("uc vurusun izi de cikar", trails.size() == 3, trails.keys())
	await _frames(60)


func _check_hurt() -> void:
	game.load_level(game.current_index)
	if _kormos() == null:
		await _go_to_room(game.main_order[2])
	await _frames(10)
	var kormos := _kormos()
	player._iframe_timer = 0.0
	player.global_position = kormos.global_position + Vector2(-70, -2)
	var hp := player.health.hp
	await _until(func() -> bool: return player.health.hp < hp, 240)
	_check("Kormos balta vurur: can azalir, hasar durumu", player.health.hp == hp - 1 and player.state == Player.State.HURT, player.health.hp)
	_check("karakter kizarir", _overlay() > 0.3, _overlay())
	await _frames(4)
	_snap()
	var clips := {}
	var blinks := 0
	var stunned_hidden := 0
	var last := player.visible
	for i in 60:
		if player.state == Player.State.HURT:
			clips[_clip()] = true
			stunned_hidden += int(not player.visible)
		blinks += int(player.visible != last)
		last = player.visible
		await _frames(1)
	_check("sersemlerken karakter hep gorunur", stunned_hidden == 0, stunned_hidden)
	_check("hasar sirasinda yalniz darbe hareketi", clips.keys() == [&"hurt"], clips.keys())
	_check("yanip soner, sonra gorunur kalir", blinks >= 6 and player.visible, blinks)
	_check("kizarma soner", _overlay() == 0.0, _overlay())


func _check_soothe() -> void:
	game._defeat_room_enemies()
	player.state = Player.State.MOVE
	player.add_sparks(10)
	player.corruption.set_value(90)
	await _frames(40)
	var tint: Color = ((player.visual.get_node("Body") as Sprite2D).material as ShaderMaterial).get_shader_parameter(&"tint")
	_check("yogun Kara Iz'de karakter morarir", tint == Player.DENSE_TINT, tint)
	var before := player.corruption.value
	_tap(&"soothe")
	await _until(func() -> bool: return player.state == Player.State.SOOTHE, 10)
	await _frames(5)
	_check("yatistirma: Kara Iz duser, bekleme durusu", player.corruption.value < before and _clip() == &"idle", [before, player.corruption.value, _clip()])
	_snap()
	await _frames(40)
	_check("yatistirmadan sonra oyun surer", player.state == Player.State.MOVE)
	player.corruption.set_value(0)
	await _frames(2)


func _check_death() -> void:
	for i in 3:
		await _key(KEY_Q)
		await _until(func() -> bool: return player.parry._parry_lock <= 0.0 and not player.parry.is_open(), 60)
	var misses := player.parry._misses
	var run := Meta.run_count
	player._iframe_timer = 0.0
	player.take_damage(player.health.hp, player.global_position.x + 20.0)
	_check("olum durumu", player.state == Player.State.DEAD)
	var clips := {}
	await _until(func() -> bool:
		clips[_clip()] = true
		return _clip() == &"death" and player.visual.frame == player.visual.clip.frame_count() - 1, 100)
	_check("olum hareketi yeni kosudan once biter", _clip() == &"death" and player.visual.frame == player.visual.clip.frame_count() - 1 and Meta.run_count == run, clips.keys())
	_snap()
	await _until(func() -> bool:
		clips[_clip()] = true
		return Meta.run_count > run, 120)
	_check("olunce kosu bastan baslar", Meta.run_count == run + 1 and game.current_index == game.main_order[0], Meta.run_count)
	_check("parry cezasi yeni kosuya tasinmaz", misses == 3 and player.parry._misses == 0 and player.parry._parry_lock <= 0.0 and not player.parry.is_open() and Engine.time_scale == 1.0, misses)
	await _frames(70)
	_check("yeniden dogan karakter saglam: can dolu, renk temiz, bekleme", player.health.is_full() and _overlay() == 0.0
			and player.visible and player.state == Player.State.MOVE and _clip() == &"idle", [player.health.hp, _overlay(), _clip()])


func _check_hearth() -> void:
	var hearth := game._level_root.find_children("*", "Hearth", false, false)[0] as Hearth
	player.global_position = hearth.global_position + Vector2(-12, 0)
	player.health.set_hp(2)
	await _frames(10)
	await _key(KEY_E)
	_check("Ocak: can dolar, karakter isinir", player.health.is_full() and hearth.is_lit, player.health.hp)
	await _skip_menus()
	await _frames(40)
	_check("Totem seciminden sonra renk temiz", _overlay() == 0.0 and not get_tree().paused, _overlay())


func _check_all_rooms() -> void:
	for index: int in game.main_order:
		await _go_to_room(index)
		await _skip_menus()
		if index == game.main_order[1] or index == game.main_order[2]:
			_check("yeni kosuda domuz geri gelir, demiri saglam", _boar() != null and _boar().hp == 8 and not _boar()._iron_broken)
		if game.loader.level_id(index) == "Room3_SealStone":
			await _check_climb()
		_check("oda %s: karakter cizilir, yerde durur" % game.loader.level_id(index), player.visual.is_visible_in_tree() and player.is_on_floor(), _clip())
	var boss := game._room_boss
	player._iframe_timer = 1.0
	player.global_position = boss.global_position + Vector2(-70, 0)
	await _frames(20)
	await _skip_menus()
	await _frames(20)
	player.facing = 1.0
	player.visible = true
	_snap()
	_check("boss odasi: diyalog gecilir, oyun surer", not get_tree().paused and is_instance_valid(boss))
	# Bölümün sonu: katman kısayolla kırılır, arındırma gerçek tuşla
	player.add_sparks(50)
	await _key(KEY_6)
	await _until(func() -> bool: return boss.state == ForestSpirit.State.PURIFY_WINDOW, 200)
	player._iframe_timer = 9.0
	player.global_position = boss.global_position + Vector2(-20, 0)
	await _frames(10)
	await _key(KEY_E)
	await _until(func() -> bool: return boss.state == ForestSpirit.State.PURIFIED, 400)
	_check("bolum biter: boss arindirilir", boss.state == ForestSpirit.State.PURIFIED, boss.state)
	await _check_chapter_end()


## Odanın 32 birimlik bloğuna (sol yüzü x 432, üstü y 208) zıplanır, asılınmaz. Odalarda daha yüksek duvar yok:
## asılma, geçici bir duvarla sınanır
func _check_climb() -> void:
	game._defeat_room_enemies()
	player._iframe_timer = 8.0
	var hung := await _leap_right(424.0)
	_check("odadaki alcak bloga ziplanir, asilinmaz", not hung and player.is_on_floor() and absf(player.global_position.y - 208.0) < 0.2, player.global_position)
	var wall := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(48, 90)
	shape.shape = box
	wall.add_child(shape)
	wall.position = Vector2(384, 195)
	game.add_child(wall)
	hung = await _leap_right(352.0)
	_check("yuksek duvara asilip cikar", hung and player.is_on_floor() and absf(player.global_position.y - 150.0) < 0.2, player.global_position)
	wall.free()
	player._iframe_timer = 0.0
	await _frames(60)


## Duvara dayalı tam zıplar; yolda asıldıysa true
func _leap_right(x: float) -> bool:
	player.global_position = Vector2(x, 240)
	player.velocity = Vector2.ZERO
	await _frames(10)
	Input.action_press(&"move_right")
	Input.action_press(&"jump")
	var hung := await _until(func() -> bool: return player.state == Player.State.CLIMB, 30)
	if hung:
		await _frames(5)
		player.visible = true
		_snap()
	Input.action_release(&"jump")
	Input.action_release(&"move_right")
	await _until(func() -> bool: return player.state != Player.State.CLIMB, 30)
	await _frames(20)
	return hung


func _check_menu_and_back() -> void:
	await _until(func() -> bool: return not get_tree().paused, 5)
	await _key(KEY_ESCAPE)
	_check("duraklatma", get_tree().paused)
	await _key(KEY_S)
	await _key(KEY_S)
	await _key(KEY_ENTER)
	await _key(KEY_W)
	await _key(KEY_ENTER)
	await _until(func() -> bool: return get_tree().current_scene is MainMenu, 60)
	_check("ana menuye donulur", get_tree().current_scene is MainMenu)
	player = null
	await _start_from_menu("ikinci giris")


# ---------------- Körmös ve parry ----------------

## Bütün odalar: kurt yok, Körmös'ler yerinde, engele binmiyor, girişte oyuncuyu görmüyor
func _check_placement() -> void:
	var expected := {"Room2_FirstMistLine": [4], "Room3_SealStone": [6, 6], "Room3b_Detour": [6, 6]}
	var wolves := 0
	for level: Dictionary in game.loader.levels:
		var name := String(level["identifier"])
		var solid: Dictionary = {}
		var boxes: Array[Rect2] = []              # kapı, sunak, çıkış, Ocak
		var foots: Array[Vector2] = []
		var hps: Array[int] = []
		var start := Vector2.ZERO
		for layer: Dictionary in level["layerInstances"]:
			if layer["__identifier"] == "Collision":
				for i in (layer["intGridCsv"] as Array).size():
					if int(layer["intGridCsv"][i]) == 1:
						solid[Vector2i(i % int(layer["__cWid"]), floori(i / float(layer["__cWid"])))] = true
			for entity: Dictionary in layer["entityInstances"]:
				var at := Vector2(entity["px"][0], entity["px"][1])
				match String(entity["__identifier"]):
					"MistWolf":
						wolves += 1
					"PlayerStart":
						start = at
					"Kormos":
						foots.append(at)
						hps.append(int(game.loader._field(entity, "Hp", 6)))
					"DetourDoor", "DetourAltar", "Exit", "Hearth":
						boxes.append(Rect2(at.x - float(entity["width"]) / 2.0, at.y - float(entity["height"]), entity["width"], entity["height"]))
		_check("%s: Kormos sayisi ve canlari" % name, hps == Array(expected.get(name, []), TYPE_INT, &"", null), hps)
		for foot: Vector2 in foots:
			var body := Rect2(foot.x - 9.0, foot.y - 38.0, 18.0, 37.9)
			var clear := not boxes.any(func(box: Rect2) -> bool: return box.intersects(body))
			for x in range(floori(body.position.x / 16.0), floori(body.end.x / 16.0) + 1):
				for y in range(floori(body.position.y / 16.0), floori(body.end.y / 16.0) + 1):
					clear = clear and not solid.has(Vector2i(x, y))
			_check("  x %d: bos yerde, zeminde, giristen gormez" % int(foot.x), clear and solid.has(Vector2i((foot / 16.0).floor())) and foot.x - start.x > 150.0 + 7.0, foot.x - start.x)
	_check("hicbir odada kurt yok", wolves == 0, wolves)


## Baltanın inişinden `early` sn önce gerçek Q tuşuyla karşılar
func _meet(kormos: Kormos, early: float = 0.08) -> bool:
	player._iframe_timer = 0.0
	player.state = Player.State.MOVE
	player.global_position = kormos.global_position + Vector2(-30, 0)
	player.velocity = Vector2.ZERO
	player.facing = 1.0
	var clashes := player.parry.get_node("Audio") as ParryAudio
	var before := clashes.clash_count
	kormos._cooldown = 0.0
	kormos._enter(Kormos.State.IDLE)
	await _until(func() -> bool: return kormos.state == Kormos.State.HOLD and kormos._timer <= early, 200)
	_key(KEY_Q)
	await _until(func() -> bool: return clashes.clash_count > before or kormos.state == Kormos.State.STUCK, 30)
	return clashes.clash_count > before


func _check_parry() -> void:
	var parry := player.parry
	var audio := parry.get_node("Audio") as ParryAudio
	_check("parry acik ve sert", parry.enabled and parry.is_physics_processing() and parry.settings.resource_path.ends_with("player_parry_hard.tres"))
	await _key(KEY_F2)
	_check("F2 hissi degistirmez, kose yazisi yok", parry.feel_for(_kormos()) == parry.settings and get_tree().root.find_children("*", "Label", true, false).all(func(label: Label) -> bool: return not label.text.contains("[F2]")))
	game.load_level(game.current_index)
	await _frames(10)
	var kormos := _kormos()
	var id := kormos.entity_iid
	var hp := player.health.hp
	var signs := player.get_node(^"KeySigns") as KeySigns
	signs.start_over()
	var told: Array[String] = []
	var watcher := func() -> void:
		for mark: KeySigns.Sign in signs.shown():
			if not told.has(mark.text):
				told.append(mark.text)
	get_tree().physics_frame.connect(watcher)
	var met := await _meet(kormos)
	get_tree().physics_frame.disconnect(watcher)
	_check("ana oyunda da balta kalkinca Q isareti; karsilama sayilir", told == ["Q"] and signs._met[KeySigns.Lesson.AXE] == 1, [told, signs._met])
	_check("Q: balta karsilanir, can gitmez, Kormos sersemler", met and player.health.hp == hp and kormos.state == Kormos.State.STAGGER, kormos.state)
	_check("  carpmada oyun donar", parry.frozen and Engine.time_scale == 0.0)
	await _until(func() -> bool: return not parry.frozen, 30)
	_check("  donma biter", Engine.time_scale == 1.0 and not parry.frozen)
	await _frames(12)
	_check("  yeni tepki: savrulup coker, 0,8 sn", kormos.visual.parry_reel and kormos.visual.reel_figure.visible and not kormos.visual.hurt_figure.visible and is_equal_approx(kormos.parry_stagger, 0.8), kormos.parry_stagger)
	var sparks := _level_sparks()
	await _until(func() -> bool:
		if player.state == Player.State.MOVE and not kormos.dead:
			_tap(&"attack")
		return kormos.dead, 300)
	_release()
	_check("  karsilik vuruslariyla olur", kormos.dead and game.killed_iids.has(id))
	await _frames(2)
	_check("  3 kivilcim duser", _level_sparks() == sparks + 3, _level_sparks() - sparks)
	await _frames(60)
	game.load_level(game.current_index)
	await _frames(5)
	_check("odaya donunce dirilmez, oteki durur", _enemies().filter(func(e: Enemy) -> bool: return e is Kormos).size() == 1 and _enemies().all(func(e: Enemy) -> bool: return e.entity_iid != id))
	# Çarpma donmuşken oda değişir: hiçbir şey taşınmaz, yeni odadaki parry de yarım kalmaz
	met = await _meet(_kormos())
	await _frames(2)
	var was_frozen := parry.frozen
	game.load_level(game.current_index)
	var view := parry.get_node("Sparks") as ParrySparks
	var clean := Engine.time_scale == 1.0 and not parry.frozen and player.camera.offset == Vector2.ZERO and not view.is_playing() and not (audio.get_node("Clash") as AudioStreamPlayer).playing and parry.pose() == PlayerParry.Pose.NONE
	_check("donmusken oda degisir: saat, kamera, kivilcim, ses temiz", met and was_frozen and clean, [met, was_frozen, clean])
	var leftovers := 0
	for i in 24:
		await _frames(1)
		leftovers += int(Engine.time_scale != 1.0 or player.camera.offset != Vector2.ZERO or view.is_playing() or parry.frozen or _effects().dust._grains.size() > 0)
	_check("  sonraki karelerde de artik yok", leftovers == 0, leftovers)
	_check("  eski odanin kulu ve izi silindi", game.get_children().filter(func(n: Node) -> bool: return String(n.name).begins_with("Level_") or n.name.contains("@Node2D")).size() == 1)
	await _meet(_kormos())
	await _frames(1)
	game.load_level(game.current_index)           # eski donmanın zamanlayıcısı hâlâ sürerken yeni çarpma
	await _frames(1)
	var fresh := _kormos()
	player.global_position = fresh.global_position + Vector2(-30, 0)
	player.facing = 1.0
	parry.try_parry(_axe_hit(fresh))              # pencere kapalı: karşılamaz
	_check("  kapali pencere karsilamaz", not parry.frozen)
	_key(KEY_Q)
	await _until(parry.is_open, 5)
	player.hurtbox.receive_hit(_axe_hit(fresh))
	var frozen := 0
	while parry.frozen and frozen < 60:
		frozen += 1
		await _frames(1)
	_check("  yeni odadaki carpma tam surer", frozen >= 9 and frozen <= 13 and Engine.time_scale == 1.0, frozen)
	await _frames(40)
	# Karşılanamayan vuruş (gölge, ruh, boss) açık pencerede de işler
	player._iframe_timer = 0.0
	parry.reset()
	hp = player.health.hp
	_key(KEY_Q)
	await _until(parry.is_open, 5)
	var opened := parry.is_open()
	player.hurtbox.receive_hit(HitData.create(1, -1.0, 0.0, player.global_position.x + 20.0))
	_check("golge, ruh ve boss vurusu karsilanmaz, hasar isler", opened and player.health.hp == hp - 1 and not parry.frozen, player.health.hp)
	await _frames(60)
	player.health.fill()


func _axe_hit(kormos: Kormos) -> HitData:
	var hit := HitData.create(1, -1.0, 0.0, kormos.global_position.x)
	hit.attacker = kormos
	return hit


func _level_sparks() -> int:
	return game._level_root.get_children().filter(func(n: Node) -> bool: return n is KutSpark).size()


## Gerçek gölgenin dokunuşu: pencere açıkken de yakar
func _check_shade() -> void:
	var shade: CorruptionShade = null
	for enemy: Enemy in _enemies():
		if enemy is CorruptionShade:
			shade = enemy as CorruptionShade
	player.health.fill()
	player.parry.reset()
	player._iframe_timer = 1.0
	player.global_position = shade.global_position + Vector2(-34, -2)
	player.facing = 1.0
	await _frames(20)
	player._iframe_timer = 0.0
	_key(KEY_Q)
	await _until(player.parry.is_open, 5)
	player.global_position.x = shade.global_position.x - 10.0
	await _until(func() -> bool: return player.state == Player.State.HURT, 8)
	_check("golge dokununca Q ise yaramaz", player.health.hp == player.health.max_hp - 1 and player.state == Player.State.HURT, player.health.hp)
	await _frames(60)
	player.health.fill()
	player.corruption.set_value(0)


## Duraklatma ve diyalogda Q: ne o an ne kapanınca parry çıkar
func _check_paused_parry() -> void:
	game._defeat_room_enemies()
	var audio := player.parry.get_node("Audio") as ParryAudio
	await _frames(40)
	for dialog: bool in [false, true]:
		var swings := audio.swing_count
		if dialog:
			Events.dialog_requested.emit(game.intro_dialog)
			await _frames(3)
		else:
			await _key(KEY_ESCAPE)
		var paused := get_tree().paused
		await _key(KEY_Q)
		if dialog:
			await _skip_menus()
		else:
			await _key(KEY_ESCAPE)
		var opened := false
		for i in 15:
			opened = opened or player.parry.is_open()
			await _frames(1)
		_check("%s sirasinda Q is yapmaz" % ("diyalog" if dialog else "duraklatma"), paused and not get_tree().paused and not opened and audio.swing_count == swings)


## Alçak platforma dayanan Körmös adımının ortasında donmaz
func _check_blocked() -> void:
	var kormos := _kormos()
	player._iframe_timer = 8.0
	player.global_position = Vector2(258, 240)    # platformun altı
	player.velocity = Vector2.ZERO
	await _until(func() -> bool: return kormos.target() != null and kormos.state == Kormos.State.IDLE, 200)
	await _frames(40)
	var states := {}
	kormos.state_changed.connect(func(s: Kormos.State) -> void: states[s] = true)
	await _frames(30)
	_check("platforma dayanan Kormos durur", kormos.global_position.x > 304.0 and kormos.global_position.x < 318.0 and states.is_empty() and kormos.visual.stance.visible, [kormos.global_position.x, states.keys()])
	game.load_level(game.current_index)
	await _frames(10)


## Sapma Odası: sayaç Körmös ölümleriyle iner; geliştirme kısayolu (6) hepsini yener
func _check_detour() -> void:
	var back := game.current_index
	game.load_level(game.detour.detour_index)
	await _frames(20)
	var altar := game.detour._altar
	_check("sapma odasi: sayac 3", game.detour._remaining == 3, game.detour._remaining)
	for enemy: Enemy in _enemies():
		_check("  %s yerinde durur, oyuncuyu gormez" % enemy.name, not enemy is Kormos or (enemy.is_on_floor() and enemy.target() == null and absf(enemy.global_position.x - enemy.spawn_position.x) < 1.0), enemy.global_position)
	var kormos := _kormos()
	kormos.take_hit(HitData.create(99, 1.0, 0.0, kormos.global_position.x - 10.0))
	_check("  Kormos olunce sayac iner", game.detour._remaining == 2, game.detour._remaining)
	await _key(KEY_6)
	_check("  6 tusu kalanlari yener", game.detour._remaining == 0 and _enemies().is_empty() and altar != null, game.detour._remaining)
	await _frames(60)
	game.load_level(back)
	await _frames(10)


# ---------------- Kül Domuzu ----------------

const FIELD := Vector2(688, 960)         ## İki karşılaşmanın düzlüğü: 2. ve 3. odanın sonu

func _boar() -> Boar:
	for enemy: Enemy in _enemies():
		if enemy is Boar:
			return enemy as Boar
	return null


func _entities(level: String, kind: String) -> Array[Vector2]:
	var found: Array[Vector2] = []
	for room: Dictionary in game.loader.levels:
		for layer: Dictionary in room["layerInstances"] if room["identifier"] == level else []:
			for entity: Dictionary in layer["entityInstances"]:
				if entity["__identifier"] == kind:
					found.append(Vector2(entity["px"][0], entity["px"][1]))
	return found


## İki karşılaşma: önce tek domuz, sonraki odada domuz ve Körmös; ikisi de kesintisiz düzlükte
func _check_boar_places() -> void:
	var counts := {}
	for room: Dictionary in game.loader.levels:
		var name := String(room["identifier"])
		var boars := _entities(name, "Boar")
		if boars.is_empty():
			continue
		counts[name] = boars.size()
		var flat := true
		for layer: Dictionary in room["layerInstances"]:
			if layer["__identifier"] == "Collision":
				var wide := int(layer["__cWid"])
				for x in range(int(FIELD.x / 16.0), int(FIELD.y / 16.0)):
					flat = flat and int(layer["intGridCsv"][15 * wide + x]) == 1 and int(layer["intGridCsv"][14 * wide + x]) != 1 and int(layer["intGridCsv"][13 * wide + x]) != 1
		_check("%s: domuzun duzlugu %d birim, kesintisiz, basamaksiz" % [name, int(FIELD.y - FIELD.x)], flat)
		var gates: Array[Vector2] = []
		gates.assign(_entities(name, "PlayerStart") + _entities(name, "DetourDoor"))
		_check("  giristen ve kapidan gormez", gates.all(func(at: Vector2) -> bool: return absf(at.x - boars[0].x) > 180.0 + 7.0), boars[0].x)
	_check("iki karsilasma: once 2. oda, sonra 3. oda", counts == {"Room2_FirstMistLine": 1, "Room3_SealStone": 1} and game.loader.level_id(game.main_order[1]) == "Room2_FirstMistLine", counts)
	var others := func(level: String) -> Array: return (_entities(level, "Kormos") + _entities(level, "CorruptionShade")).filter(func(at: Vector2) -> bool: return at.x > FIELD.x)
	_check("  ilki tek domuz, ikincisi domuz ve bir Kormos", (others.call("Room2_FirstMistLine") as Array).is_empty() and (others.call("Room3_SealStone") as Array).size() == 1 and _entities("Room3_SealStone", "Kormos")[1].x > FIELD.x)
	var shared := true
	for path: String in ResourceLoader.get_dependencies("res://scenes/boar.tscn"):
		shared = shared and not path.contains("scripts/trial") and not path.contains("scenes/trial") and not path.contains("test_room")
	_check("  sahnesi test odasina bagli degil", shared)


## Domuza `gap` kala, düzlükte durur; domuz fark edip koşana dek bekler
func _await_charge(boar: Boar, x: float) -> bool:
	player.global_position = Vector2(x, 238)
	player.velocity = Vector2.ZERO
	player.state = Player.State.MOVE
	player.facing = 1.0
	return await _until(func() -> bool: return boar.state == Boar.State.RUN, 200)


func _rings(sound: VariedSound) -> bool:
	return sound._voices.any(func(voice: AudioStreamPlayer) -> bool: return voice.playing)


## Koşan domuzu gerçek Q ile karşılar
func _meet_boar(boar: Boar, x: float) -> bool:
	player._iframe_timer = 0.0
	player.parry.reset()
	if not await _await_charge(boar, x):
		return false
	await _until(func() -> bool: return absf(boar.global_position.x - player.global_position.x) < 60.0, 60)
	_key(KEY_Q)
	return await _until(func() -> bool: return player.parry.frozen, 20)


## Oda sonuna gerçek çıkıştan girer
func _enter_by_exit(index: int) -> void:
	while game.current_index != index:
		var exit := (game._level_root.get_children().filter(func(n: Node) -> bool: return n is RoomExit)[0] as RoomExit).global_position
		game._defeat_room_enemies()
		player.state = Player.State.MOVE
		player.global_position = exit + Vector2(-40, 0)
		await _frames(5)
		var before := game.current_index
		Input.action_press(&"move_right")
		await _until(func() -> bool: return game.current_index != before, 120)
		Input.action_release(&"move_right")
	await _frames(30)


func _check_boars() -> void:
	game.killed_iids.clear()
	game.load_level(game.main_order[0])
	await _frames(5)
	await _enter_by_exit(game.main_order[1])
	var boar := _boar()
	var body := ((boar._body_shape.shape as RectangleShape2D).size.x / 2.0)
	_check("2. odaya girince domuz yerinde, sakin, demiri saglam", boar.state == Boar.State.IDLE and boar.target() == null and boar.is_on_floor() and boar.hp == 8 and not boar._iron_broken, [boar.state, boar.hp])
	# Oyuncu koşmadan önce onu ekranda görür
	var shown := 0
	var paw := 0
	player.global_position = Vector2(650, 208)
	await _frames(2)
	player.camera.reset_smoothing()
	Input.action_press(&"move_right")
	while boar.state != Boar.State.RUN and shown < 400:
		shown += int(absf(boar.global_position.x - 28.0 - player.camera.get_screen_center_position().x) < 230.0)
		paw += int(boar.state == Boar.State.PAW or boar.state == Boar.State.HOLD)
		if boar.state == Boar.State.PAW:
			Input.action_release(&"move_right")
		await _frames(1)
	_release()
	_check("  kosmadan once ekranda gorunur, hazirligi izlenir", shown >= 60 and paw >= 40, "%.2f sn gorunur, %.2f sn hazirlik" % [shown / 60.0, paw / 60.0])
	# Kaçılınca oda ucuna ve duvara koşar: çıkmaz, düşmez, takılmaz
	var low := INF
	var high := -INF
	var feet := 0.0
	var crashes := [0]
	var runs := [0]
	boar.state_changed.connect(func(s: Boar.State) -> void:
		runs[0] += int(s == Boar.State.RUN)
		crashes[0] += int(s == Boar.State.PANT and boar._crashed))
	for i in 1500:
		player._iframe_timer = 0.1
		var toward := -1.0 if boar.global_position.x > 820.0 else 1.0
		if boar.state == Boar.State.RUN:             # hep ucta durur: domuz oraya dek kovalar
			player.global_position = Vector2(936.0 if boar.facing > 0.0 else 696.0, 238)
		elif boar.state != Boar.State.HOLD:
			player.global_position = Vector2(boar.global_position.x + toward * 150.0, 238)
		player.velocity = Vector2.ZERO
		low = minf(low, boar.global_position.x - body)
		high = maxf(high, boar.global_position.x + body)
		feet = maxf(feet, boar.global_position.y)
		await _frames(1)
		if game.current_index != game.main_order[1]:
			break
	_check("  25 sn iki uca kosar: odadan cikmaz, dusmez, takilmaz", game.current_index == game.main_order[1] and low >= FIELD.x - 0.5 and high <= FIELD.y + 0.5 and feet < 240.5 and runs[0] >= 6, "x %.1f..%.1f, y %.1f, %d kosu" % [low, high, feet, runs[0]])
	# Tek Q
	game.load_level(game.main_order[1])
	await _frames(10)
	boar = _boar()
	player.health.fill()
	var met := await _meet_boar(boar, 760.0)
	var hot: float = boar.visual._material.get_shader_parameter(&"heat")
	_check("tek Q: karsilanir, demir akkor, oyun donar", met and hot == 1.0 and Engine.time_scale == 0.0 and player.health.is_full(), hot)
	await _until(func() -> bool: return not player.parry.frozen, 30)
	var shaken := false
	for i in 4:
		await _frames(1)
		shaken = shaken or player.camera.offset != Vector2.ZERO
	_check("  donma bitince demir kirilir: parcalar, iki ses, sarsinti", boar._iron_broken and boar.visual.shards.shown() == 14 and _rings(boar.visual._crack) and _rings(boar.visual._debris) and shaken and Engine.time_scale == 1.0, [boar.visual.shards.shown(), shaken])
	# Odadan çıkıp dönmek: ölmeyen yeniden kurulur, demiri sağlam
	game.load_level(game.main_order[1])
	await _frames(10)
	boar = _boar()
	_check("  odaya donunce yerinde, cani ve demiri tam", boar.global_position.x == 884.0 and boar.hp == 8 and not boar._iron_broken and Engine.time_scale == 1.0)
	met = await _meet_boar(boar, 760.0)
	await _until(func() -> bool: return not player.parry.frozen, 30)
	var id := boar.entity_iid
	var sparks := _level_sparks()
	var strikes := [0]
	var count := func(_step: AttackStep) -> void: strikes[0] += 1
	player.combat.hit_landed.connect(count)
	await _until(func() -> bool:
		if player.state == Player.State.MOVE and not boar.dead:
			_tap(&"attack")
		return boar.dead, 300)
	_release()
	player.combat.hit_landed.disconnect(count)
	await _frames(3)
	_check("  bir kombo ve yanmasiyla (4 + 1) olur, kul dagilir, 5 kivilcim", boar.dead and game.killed_iids.has(id) and strikes[0] == 3 and boar.visual.ash_dissolve.is_playing() and _level_sparks() == sparks + 5, strikes[0])
	await _frames(120)
	_check("  olusu silinir", not is_instance_valid(boar))
	game.load_level(game.main_order[1])
	await _frames(5)
	_check("  odaya donunce dirilmez", _boar() == null)
	await _enter_by_exit(game.main_order[2])
	boar = _boar()
	var kormos: Kormos = null
	for enemy: Enemy in _enemies():
		if enemy is Kormos and enemy.global_position.x > FIELD.x:
			kormos = enemy as Kormos
	_check("3. odaya girince ikisi de sakin, yerinde", boar.state == Boar.State.IDLE and boar.global_position.x == 912.0 and kormos.state == Kormos.State.IDLE and kormos.global_position.x == 885.0, [boar.state, kormos.state])
	player.health.fill()
	met = await _meet_boar(boar, 750.0)
	await _until(func() -> bool: return not player.parry.frozen, 30)
	await _frames(3)
	_check("  parry: parcalar yaklasan Kormos'u sersemletir, 1 can alir", met and kormos.hp == 5 and kormos.state == Kormos.State.STAGGER, [kormos.hp, kormos.state, kormos.global_position.x - boar.global_position.x])
	player.health.fill()
	player.parry.reset()


## Çizim sırası: oda ve eşya < domuz < Körmös < oyuncu ve efektler; odadaki sıraya bağlı değil
## Ateş Damgası baştan takılı: dash iz bırakır, düşman tutuşur, duman yelenin arkasında, oda değişince toplanır
func _check_fire_damga() -> void:
	game.killed_iids.clear()
	game.load_level(game.main_order[1])
	await _frames(5)
	_check("Ates Damgasi takili, kilicta isareti var", game.damga_slots.damga_in(Damga.Slot.DASH) != null and player.visual.layer_node(&"blade").material != null)
	var boar := _boar()
	boar.set_physics_process(false)
	var hp := boar.hp
	player.state = Player.State.MOVE
	player.velocity = Vector2.ZERO
	player.global_position = boar.global_position + Vector2(-34.0, 0.0)
	player.facing = 1.0
	await _frames(40)
	await _tap(&"dash")
	await _frames(20)
	var trails := game.get_children().filter(func(node: Node) -> bool: return node is LivingTrail)
	var marks := game.find_children("*", "Node2D", true, false).filter(func(node: Node) -> bool: return node is GroundMark)
	_check("  dash iz birakir, zeminde yanik", trails.size() == 1 and marks.size() == 1, [trails.size(), marks.size()])
	_check("  yanik ve duman domuzun arkasinda", marks.size() == 1 and marks[0].get_parent() == boar.get_parent() and marks[0].get_index() < boar.get_index() and marks[0].z_index < boar.z_index)
	await _frames(130)
	_check("  domuz yanar: 3 hasar", boar.hp == hp - 3, [hp, boar.hp])
	await _frames(30)
	await _tap(&"dash")
	await _frames(20)
	game.load_level(game.main_order[1])
	await _frames(3)
	var left := game.find_children("*", "Node", true, false).filter(func(node: Node) -> bool: return node is LivingTrail or node is GroundMark or node is HeatHaze or node is BurningBody)
	_check("  oda degisince hicbiri kalmaz", left.is_empty(), left)
	await _frames(20)


func _check_draw_order() -> void:
	game.killed_iids.clear()
	game.load_level(game.main_order[2])
	await _frames(5)
	var boar := _boar()
	var kormos := _enemies().filter(func(enemy: Enemy) -> bool: return enemy is Kormos)[0] as Kormos
	var scenery := game._level_root.get_children().filter(func(n: Node) -> bool: return not n is Enemy).map(func(n: Node) -> int: return (n as CanvasItem).z_index)
	_check("cizim sirasi: oda < domuz < Kormos < oyuncu", scenery.max() < boar.z_index and boar.z_index < kormos.z_index and kormos.z_index < player.z_index, [scenery.max(), boar.z_index, kormos.z_index, player.z_index])
	var front := [player.parry.get_node("Sparks"), boar.visual.shards, boar.visual.sparks, boar.visual.ash, kormos.visual.ash]
	_check("  kivilcim, parca ve kul dusmanlarin onunde", front.all(func(n: CanvasItem) -> bool: return n.top_level and n.z_index > kormos.z_index))
	var room := (load("res://scenes/test_room.tscn") as PackedScene).instantiate()
	var behind := room.get_children().filter(func(n: Node) -> bool: return n is ColorRect or n is StaticBody2D)
	_check("  test odasinin zemini de arkada", behind.size() == 30 and behind.all(func(n: CanvasItem) -> bool: return n.z_index < boar.z_index), behind.size())
	room.free()
	# Küçük İye: ikisinin de arkasında, etkileşimi aynı
	game.load_level(game.main_order[1])
	await _frames(5)
	var spirit := game._level_root.find_children("*", "LesserSpirit", false, false)[0] as LesserSpirit
	_check("Kucuk Iye domuzun ve Kormos'un arkasinda, yazisi onlarin onunde", spirit.z_index < _boar().z_index and spirit.z_index < _kormos().z_index and spirit.z_index + spirit.prompt.z_index >= 0, spirit.z_index)
	game._defeat_room_enemies()
	await _frames(60)
	player.health.fill()
	player.health.damage(3)
	player.corruption.set_value(0)
	player.state = Player.State.MOVE
	player.global_position = spirit.global_position
	await _frames(10)
	var hp := player.health.hp
	var asked := spirit.prompt.visible and spirit.body.is_visible_in_tree()
	await _key(KEY_E)
	_check("  E ile kutsar: 2 can", asked and spirit.used and player.health.hp == hp + 2, [asked, hp, player.health.hp])
	player.health.fill()


## Yanan kılıç: savuruşların bıraktığı her şey
func _sword_flames() -> Array[Node]:
	return game.find_children("*", "Node2D", true, false).filter(func(node: Node) -> bool:
		return not node.is_queued_for_deletion() and (node is FlameFan or node is FlameCrescent or node is BurningBody or node is EnemyBurn or node is FlameSurge or node.get_parent() == game and node is WindEmbers))


## Düşmanın solunda durup tam kombo; her vuruştan sonra düşmanın yanıp yanmadığı
func _full_combo(target: Node2D, gap: float) -> Array[bool]:
	var lit: Array[bool] = []
	player.combat.end(false)
	player.combat._grace_timer = 0.0
	player.state = Player.State.MOVE
	player.velocity = Vector2.ZERO
	player.global_position = target.global_position + Vector2(-gap, 0.0)
	player.facing = 1.0
	await _frames(20)
	for i in 3:
		player._iframe_timer = 1.0
		_tap(&"attack")
		await _until(func() -> bool: return player.combat.phase == PlayerCombat.Phase.ACTIVE and player.combat._index == i, 40)
		await _until(func() -> bool: return player.combat.in_recovery(), 40)
		lit.append(target.has_node(EnemyBurn.NODE_NAME))
	return lit


## Kombonun ateşi baştan takılı: 3. vuruş tutuşturur, tek kombo Körmös'ü öldürmez; oda değişince, ölünce, bölüm bitince alev kalmaz
func _check_fire_combo() -> void:
	_check("kombo atesi takili, agir vurus yuvasi bos", game.damga_slots.damga_in(Damga.Slot.COMBO) != null and game.damga_slots.damga_in(Damga.Slot.HEAVY) == null)
	game.killed_iids.clear()
	game.load_level(game.main_order[2])          # 2. odadakinin canı 4: kombo onu ateşsiz de öldürür
	await _frames(5)
	var kormos := _enemies().filter(func(enemy: Enemy) -> bool: return enemy is Kormos and enemy.hp == 6)[0] as Kormos
	kormos.set_physics_process(false)
	var lit := await _full_combo(kormos, 26.0)
	_check("  yalniz 3. vurus tutusturur", lit == [false, false, true], lit)
	var fans := _sword_flames().filter(func(node: Node) -> bool: return node is FlameFan)
	_check("  yelpaze ve patlama butun dusmanlarin arkasinda", fans.size() == 2 and fans.all(func(fan: Node2D) -> bool: return fan.z_index < _boar().z_index and fan.get_index() > game._level_root.get_index()), fans.size())
	await _frames(150)
	_check("  tam kombo 4 + yanma 1: Kormos 1 canla kalir", is_instance_valid(kormos) and not kormos.dead and kormos.hp == 1, kormos.hp)
	kormos.hp = 6
	# Ağır vuruşta kılıç yanar, duvar çıkmaz
	player.combat.start_heavy(1.0)
	player.state = Player.State.ATTACK
	await _until(func() -> bool: return player.combat.in_recovery(), 60)
	var walls := _sword_flames().filter(func(node: Node) -> bool: return node is FlameSurge or node is FlameCrescent)
	_check("  agir vurus: duvar ve alev hilali yok", walls.is_empty() and kormos.hp == 3, [walls, kormos.hp])
	await _frames(60)
	# Resimsiz gölge: tutuşur, alev kutusunun üstünde
	game.load_level(game.main_order[1])
	await _frames(5)
	var shade := _enemies().filter(func(enemy: Enemy) -> bool: return enemy is CorruptionShade)[0] as CorruptionShade
	shade.set_physics_process(false)
	shade.hp = 20
	lit = await _full_combo(shade, 24.0)
	_check("  resimsiz golge de 3. vurusta tutusur", lit == [false, false, true], lit)
	var blade := game.find_children("*", "BladeFire", true, false)
	var boss := (load("res://scenes/forest_spirit.tscn") as PackedScene).instantiate() as Node2D
	_check("  yanan namlu golgenin ve boss'un onunde", blade.size() == 1 and blade[0].z_index >= shade.z_index and blade[0].z_index >= boss.z_index and boss.z_index > FlameFan.BACK_Z, [shade.z_index, boss.z_index])
	boss.free()
	game.load_level(game.main_order[1])
	await _frames(3)
	_check("  oda degisince alev kalmaz", _sword_flames().is_empty(), _sword_flames())
	# Kombonun ortasında ölüm
	kormos = _kormos()
	kormos.set_physics_process(false)
	await _full_combo(kormos, 26.0)
	var run := Meta.run_count
	var before := _sword_flames().size()
	player._iframe_timer = 0.0
	player.take_damage(player.health.hp, player.global_position.x + 20.0)
	await _until(func() -> bool: return Meta.run_count > run, 200)
	await _frames(3)
	_check("  olunce alev kalmaz", before > 0 and Meta.run_count == run + 1 and _sword_flames().is_empty(), [before, _sword_flames()])
	# Vuruş sürerken bölüm biterse: ekran örter, yeni koşu temiz başlar
	await _frames(70)
	var end := game.find_children("*", "ChapterEndScreen", true, false)[0] as ChapterEndScreen
	game.load_level(game.main_order[1])
	await _frames(5)
	kormos = _kormos()
	kormos.set_physics_process(false)
	await _full_combo(kormos, 26.0)
	before = _sword_flames().size()
	Events.chapter_completed.emit(0)
	await _frames(5)
	_check("  bolum sonu ekrani alevlerin ustunu orter", before > 0 and end._screen.visible and end.layer > 0 and ChapterEndScreen.BG.a == 1.0, before)
	await _key(KEY_E)
	await _frames(20)
	_check("  yeni kosuda alev kalmaz", not end._screen.visible and _sword_flames().is_empty(), _sword_flames())


## Kapanış diyaloğu biter bitmez bölüm sonu ekranı: oyun arkada durur, tuşları çalışır, takılı kalmaz
func _check_chapter_end() -> void:
	var end := game.find_children("*", "ChapterEndScreen", true, false)[0] as ChapterEndScreen
	var pause := game.find_children("*", "PauseMenu", true, false)[0] as PauseMenu
	var shown := func() -> bool: return end._screen.visible
	for i in 60:
		if shown.call():
			break
		await _key(KEY_ENTER)
		await _frames(4)
	var tree := get_tree()
	for code: Key in [KEY_E, KEY_ENTER, KEY_SPACE]:
		var name := OS.get_keycode_string(code)
		if code != KEY_E:                            # aynı yol: diyalog kapanır, aynı karede bölüm biter
			Events.dialog_finished.connect(func(_d: DialogData) -> void: Events.chapter_completed.emit(0), CONNECT_ONE_SHOT)
			Events.dialog_requested.emit(game.intro_dialog)
			await _frames(3)
			for i in 60:
				if shown.call():
					break
				await _key(KEY_ENTER)
				await _frames(4)
		var ticks := Engine.get_physics_frames()
		var at := player.global_position
		var spent := [0]
		var tick := func() -> void: spent[0] += 1
		player.get_tree().physics_frame.connect(tick)
		Input.action_press(&"move_right")
		await _frames(30)
		Input.action_release(&"move_right")
		player.get_tree().physics_frame.disconnect(tick)
		_check("bolum sonu ekrani (%s): oyun arkada durur" % name, shown.call() and tree.paused and not player.can_process() and player.global_position == at and spent[0] >= 25, [tree.paused, spent[0]])
		await _key(KEY_ESCAPE)
		await _key(KEY_Q)
		await _frames(3)
		_check("  Esc duraklatma menusunu acmaz, ekran kalir", shown.call() and tree.paused and not pause._open)
		var run := Meta.run_count
		await _key(code)
		await _frames(20)
		_check("  %s yeni kosu baslatir, oyun yurur" % name, not shown.call() and not tree.paused and Engine.time_scale == 1.0 and Meta.run_count == run + 1 and game.current_index == game.main_order[0], [tree.paused, Meta.run_count - run])
		at = player.global_position
		Input.action_press(&"move_right")
		await _frames(20)
		Input.action_release(&"move_right")
		_check("  yeni kosuda yurunur", player.global_position.x > at.x + 10.0, player.global_position.x - at.x)
	# Duraklatma menüsü kapanırken bölüm biterse
	await _key(KEY_ESCAPE)
	_check("duraklatma menusu yeni kosuda acilir", pause._open and tree.paused)
	pause._set_open(false)
	Events.chapter_completed.emit(0)
	await _frames(5)
	_check("  kapanirken bolum biterse oyun yine durur", shown.call() and tree.paused and not pause._open)
	await _key(KEY_E)
	await _frames(20)
	_check("  E ile cikilir", not shown.call() and not tree.paused)


# ---------------- Önizleme ----------------

## Kameranın gördüğü yerden, oyuncuyu içine alan bir kesit (renkli kutular + karakter; yazılar ve HUD çizilmez)
func _snap() -> void:
	var camera := player.camera.get_screen_center_position() - Vector2(240, 135)
	var corner := Vector2(clampf(player.global_position.x - VIEW.x / 2.0, camera.x, camera.x + 480.0 - VIEW.x), camera.y + 270.0 - VIEW.y)
	var panel := Image.create_empty(int(VIEW.x) * ZOOM, int(VIEW.y) * ZOOM, false, Image.FORMAT_RGBA8)
	_paint_boxes(panel, game._level_root, corner, 1.0)
	Snapshot.paint(panel, player, (player.global_position - corner) * ZOOM, ZOOM)
	for node: Node in game.get_children():
		if node is ColorRect:                        # can ve yatıştırma zerreleri
			_paint_boxes(panel, node, corner, 1.0)
	panels.append(panel)


func _paint_boxes(panel: Image, node: Node, corner: Vector2, alpha: float) -> void:
	var item := node as CanvasItem
	if item:
		if not item.visible:
			return
		alpha *= item.modulate.a
		var rect := item as ColorRect
		if rect:
			var area := rect.get_global_rect()
			var color := rect.color * Color(rect.modulate, 1.0)
			Snapshot.blend(panel, Rect2((area.position - corner) * ZOOM, area.size * ZOOM), Color(color, rect.color.a * alpha))
	for child: Node in node.get_children():
		_paint_boxes(panel, child, corner, alpha)


func _save_preview(path: String) -> void:
	var size := panels[0].get_size() + Vector2i(8, 8)
	@warning_ignore("integer_division")
	var sheet := Image.create_empty(size.x * COLUMNS, size.y * ((panels.size() + COLUMNS - 1) / COLUMNS), false, Image.FORMAT_RGBA8)
	for i in panels.size():
		@warning_ignore("integer_division")
		sheet.blit_rect(panels[i], Rect2i(Vector2i.ZERO, panels[i].get_size()), Vector2i(i % COLUMNS, i / COLUMNS) * size)
	sheet.save_png(path)
	print("onizleme: ", path, " ", sheet.get_size(), " ", panels.size(), " kare")
